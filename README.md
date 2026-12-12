# Oldcat Flashlight

## L4N 自动读取和联机保存

1. 安装 L4N，然后订阅工坊版或将 [oldcat-flashlight.vpk](dist/oldcat-flashlight.vpk) 放入 `left4dead2/addons/`。使用一个 VPK 即可。
2. 退出游戏，将 [oldcat_flashlight_l4n.dll](dist/oldcat_flashlight_l4n.dll) 复制到游戏根目录下的 `bin/neko/plugins/`。工坊版也内含同一个 DLL，可以从 `left4dead2/addons/workshop/` 下对应的 VPK 中解包 `bin/neko/plugins/oldcat_flashlight_l4n.dll`。订阅后需要手动复制一次。
3. 通过 Steam 启动游戏。进图和换图后自动应用本机存档。调好滑块后点暂停菜单的「保存」，联机时也可更新本机档案。

存档路径为 `left4dead2/ems/oldcat_flashlight.cfg`，兼容已有存档。第一次载入时，如果没有存档，插件会创建一份默认设置。「读取」可以随时重新应用存档，「恢复默认」应用原模组的默认值。专服和当前游戏模式需要允许客户端加载此 VPK 的菜单资源。

## 只安装 VPK

先在单人战役或自己开的本地房调好参数，点「保存」。进入专服后，按 Esc 点「读取」应用同一份本机存档，切图后可以再读一次。「恢复默认」在专服也可使用。若滑块还显示旧位置，返回游戏后重开暂停菜单即可刷新。

## 构建发布包

使用 Visual Studio 的 **x86 Native Tools Command Prompt** 和 Python 3。`--source-sdk` 指向 AlliedModders HL2SDK 的 `l4d2` 分支，`--l4n-sdk` 指向 L4N 中含 `l4n_plugin.h` 的目录。 [HL2SDK 源码](https://github.com/alliedmodders/hl2sdk/tree/l4d2)

```powershell
py -3 scripts/build-release.py --source-sdk C:\path\to\hl2sdk-l4d2 --l4n-sdk "C:\path\to\Left 4 Dead 2\bin\neko\plugins"
```

脚本会重新生成 `dist/oldcat_flashlight_l4n.dll` 和包含同一 DLL 的 `dist/oldcat-flashlight.vpk`。

[专服加载时序和原版实测](docs/dedicated-client-config-research.md)
