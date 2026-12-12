import argparse
from collections import defaultdict
from pathlib import Path, PurePosixPath
import shutil
import struct
import subprocess
from tempfile import TemporaryDirectory
import zlib


ROOT = Path(__file__).resolve().parents[1]
DLL_NAME = "oldcat_flashlight_l4n.dll"
DLL_IN_VPK = f"bin/neko/plugins/{DLL_NAME}"


def build_dll(output, source_sdk, l4n_sdk):
    include = source_sdk / "public"
    source = ROOT / "l4n/oldcat_flashlight_l4n.cpp"
    include_dirs = [include, include / "tier0", include / "tier1", source_sdk / "common", l4n_sdk]
    subprocess.run(
        [
            "cl.exe", "/nologo", "/LD", "/MT", "/O2", "/EHsc", "/std:c++17", "/utf-8",
            "/DWIN32", "/DCOMPILER_MSVC", "/DNOMINMAX", "/D_CRT_SECURE_NO_WARNINGS",
            *(f"/I{directory}" for directory in include_dirs),
            str(source), "/link", f"/OUT:{output}", "/MACHINE:X86", "user32.lib",
        ],
        cwd=output.parent,
        check=True,
    )


def pack_vpk(output, dll):
    source = ROOT / "flashlight-mod-sourcecode"
    files = {
        path.relative_to(source).as_posix(): path.read_bytes()
        for path in source.rglob("*")
        if path.is_file()
    }
    files[DLL_IN_VPK] = dll.read_bytes()

    groups = defaultdict(lambda: defaultdict(list))
    for name, data in sorted(files.items()):
        path = PurePosixPath(name)
        directory = path.parent.as_posix() if len(path.parts) > 1 else " "
        groups[path.suffix[1:]][directory].append((path.stem, data))

    # Single-file VPK v1. The directory tree points to payloads in this archive.
    tree = bytearray()
    payload = bytearray()
    for extension, directories in sorted(groups.items()):
        tree.extend(extension.encode() + b"\0")
        for directory, entries in sorted(directories.items()):
            tree.extend(directory.encode() + b"\0")
            for stem, data in entries:
                tree.extend(stem.encode() + b"\0")
                tree.extend(struct.pack("<IHHIIH", zlib.crc32(data), 0, 0x7FFF, len(payload), len(data), 0xFFFF))
                payload.extend(data)
            tree.append(0)
        tree.append(0)
    tree.append(0)
    output.write_bytes(struct.pack("<III", 0x55AA1234, 1, len(tree)) + tree + payload)


def main():
    parser = argparse.ArgumentParser(description="Build the L4N x86 DLL and package the Oldcat Flashlight VPK.")
    parser.add_argument("--source-sdk", type=Path, required=True, help="AlliedModders hl2sdk checkout of the l4d2 branch")
    parser.add_argument("--l4n-sdk", type=Path, required=True, help="Directory containing l4n_plugin.h from L4N")
    args = parser.parse_args()

    if not shutil.which("cl.exe"):
        parser.error("Run this script in the Visual Studio x86 Native Tools Command Prompt.")
    if not (args.source_sdk / "public/cdll_int.h").is_file():
        parser.error("--source-sdk must point to the root of the l4d2 checkout.")
    if not (args.l4n_sdk / "l4n_plugin.h").is_file():
        parser.error("--l4n-sdk must point to the directory containing l4n_plugin.h.")

    with TemporaryDirectory(prefix="oldcat-flashlight-build-") as build:
        dll = Path(build) / DLL_NAME
        vpk = Path(build) / "oldcat-flashlight.vpk"
        build_dll(dll, args.source_sdk.resolve(), args.l4n_sdk.resolve())
        pack_vpk(vpk, dll)
        dist = ROOT / "dist"
        dist.mkdir(exist_ok=True)
        shutil.copy2(dll, dist / dll.name)
        shutil.copy2(vpk, dist / vpk.name)


if __name__ == "__main__":
    main()
