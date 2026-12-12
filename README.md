# Oldcat Flashlight

1. 将 [oldcat-flashlight.vpk](dist/oldcat-flashlight.vpk) 放进游戏的 `left4dead2/addons/`，替换旧版，然后从 Steam 正常启动游戏。
2. 开一次单人战役或自己开的本地房。Mod 会把旧的 `left4dead2/ems/oldcat_flashlight.cfg` 转成专服菜单可读取的本机资源。没有旧档时使用 Mod 默认值。在本地房调好参数后点「保存」，两份文件都会更新。
3. 进专服后按 Esc，点「读取」。客户端会应用本机的 `oldcat_flashlight_profile.res`，提示页会列出新生成的存档数值，或在未读取到存档时提示先开一次本地游戏。按 Esc 返回。若滑块仍显示原来的位置，回到游戏再打开暂停菜单即可刷新显示。换章之后可以再点一次「读取」。
4. 单人战役、本地房和专服都可以点「恢复默认」应用原模组的默认值，再按 Esc 返回。要保存这组值，请在本地游戏中再点「保存」。

专服和当前游戏模式需要允许客户端 UI 资源覆盖。在专服的手动调整只在当前游戏中生效。要更新本机存档，请在单人战役或自己开的本地房保存。

[专服加载时序和原版实测](docs/dedicated-client-config-research.md)
