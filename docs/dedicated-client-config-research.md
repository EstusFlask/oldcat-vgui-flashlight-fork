# L4D2 专用服务器进图后应用客户端手电筒设置

**应用时机是客户端进入本轮地图之后。** 原版 L4D2 2.2.4.3（build 10097）在首次进服、换章、跨战役切图和重载同名地图时都会把四项手电筒变量恢复为游戏初始值。加载画面能提前读取并应用存档，进图时实值仍会被重置。原生 GameUI 随后报告 `CL4DBasePanel::OnLevelLoadingFinished( No Error, )`。外部探针用这条日志安排应用，实测成功。只安装客户端 VPK 时，未找到可在这一时机注册监听、读取本机存档并写入四项变量的原版接口。

这些结果来自已有隔离实验。客户端使用 Steam 原版 Windows 游戏二进制，以 `-insecure` 连接允许探针资源的隔离战役专服，`sv_cheats 0`。实验使用客户端资源和外部测试探针，未在 Valve 运营的官方专服验证。

## 何时触发

五次成功的客户端日志依次记录 `OnLevelLoadingStarted`、实际服务器的 `Map:` 与会话信息、`Receiving uncompressed update from server`、`CL4DBasePanel::OnLevelLoadingFinished( No Error, )`、`OnGameUIHidden`。外部探针在这之后打开原生菜单，读取本机 KeyValues 配置。以下是从探针收到结束日志起算的结果，包含命令和 UI 调度时间。五次应用后的实值都是 `0.63 / 1804 / 39 / 1680`，关闭菜单两秒后仍然一致。

| 测试 | 探针配置延迟 | 实际菜单打开 |
| --- | ---: | ---: |
| 首次进服 | 0 ms | 49 ms |
| 同战役换章 | 250 ms | 278 ms |
| 跨战役切图 | 500 ms | 507 ms |
| 重载同一张图 | 1000 ms | 1027 ms |
| 同服切回另一张图 | 0 ms | 147 ms |

如果另有客户端执行入口，可用加载结束日志启动检查，先从 **250 ms** 试起。两组配置为 0 ms 的探针也成功，实际操作分别发生在 49 ms 和 147 ms，所以无法确认引擎同一帧即安全。日志也可能出现在主菜单或失败流程。一次 Game Instructor 探针在服务器初始更新后打印了 `No Error`，随即因 `Bad CRC for scripts/instructor_lessons.txt` 断开。因此应用前要确认客户端仍在目标专服、已进入本轮地图，断开或新的加载取消未完成的应用。`OnGameUIHidden` 也会因关闭暂停菜单触发，仅作为上述实验的后续观测。Valve 的公开 Source SDK 区分 `IsConnected()` 和 `IsInGame()`，可作为独立客户端程序的设计参考。L4D2 的 VPK 没有这套 C++ 接口。 [Valve Source SDK 客户端接口](https://github.com/ValveSoftware/source-sdk-2013/blob/80092f45d567dd680e798f1f9245e719f5fe2155/src/public/cdll_int.h)

每次实际加载最多应用一次，新加载即重新启用，同名地图重载也算一次。五次日志的 `Server Number` 从 1 递增到 5，同名地图重载对应第 3 和第 4 次，可用于对照这一批诊断日志。应用状态应由执行端按每次加载独立维护。探针另试过让首次打开暂停菜单与 1000 ms 的备用计时器共用状态。菜单约在 162 ms 应用，计时器到点跳过。随后把亮度调至 `0.841270`，两次重开菜单都保留了这个值。

## 部署条件

| 环境 | 可实现的行为 |
| --- | --- |
| 单人或玩家自己开的本地房 | 现有 VScript 在玩家本机开图时读档，并在 `round_start_post_nav` 重读。 |
| 社区专服，只有玩家安装 VPK | 允许此 VPK 的菜单覆盖时，隔离实测可在玩家主动打开独立窗口后读取本机存档。尚无原版自动入口。 |
| 社区专服，管理员也部署服务端插件 | 服务端可检测玩家入服，做自己的服务器侧逻辑。读取每位玩家电脑的旧档和应用四项客户端渲染变量，仍需独立且经验证的客户端入口。 |
| Valve 官方专服 | 玩家只能使用服务器和模式允许的客户端内容。官方竞争模式限制客户端自定义内容。 |

Valve 允许服务器运营方通过 `cfg/addonconfig.cfg` 按模式控制自定义内容。2.2.4.3 的原版文件为默认模式设置 `0`，为 `versus`、`scavenge` 和 `mutation15`（Versus Survival）设置 `1`。文件注释说明此策略控制模型、皮肤、声音等客户端替换资源，自定义战役另行处理。Valve 2018 年亦明确修复了官方专服在竞争模式允许客户端加载自定义内容的问题。某个社区服能挂载菜单资源，只能证明该服和该模式允许所测试的覆盖。 [Valve 2013 年专服配置公告](https://store.steampowered.com/oldnews/10995) · [Valve 2018 年官方竞争模式公告](https://www.l4d.com/blog/post.php?id=45465)

Valve 的 The Last Stand 更新让游戏主机在基础地图脚本之后运行已启用附加组件的 `mapspawn_addon.nut`。本仓库入口明确以 `!IsDedicatedServer()` 排除专服，读取和保存的主体又限定为单人玩家或 listen server 本地主机。移除守卫只会使安装了该 VPK 的专服进程运行脚本，`FileToString` 和 `StringToFile` 处理的是脚本运行端的 `left4dead2/ems/oldcat_flashlight.cfg`。现有设置代码调用的 `Convars.SetValue` 也在运行脚本的进程执行。 [Valve EMS 介绍](https://www.l4d.com/blog/post.php?id=9915) · [Valve The Last Stand 更新](https://store.steampowered.com/oldnews/75849) · [地图脚本入口](../flashlight-mod-sourcecode/scripts/vscripts/mapspawn_addon.nut#L1-L2) · [配置读写](../flashlight-mod-sourcecode/scripts/vscripts/oldcat_flashlight_settings.nut#L36-L110) · [本地宿主选择](../flashlight-mod-sourcecode/scripts/vscripts/oldcat_flashlight_settings.nut#L140-L143) · [加载和回合回调](../flashlight-mod-sourcecode/scripts/vscripts/oldcat_flashlight_settings.nut#L186-L194)

自行运营的社区专服可用 SourceMod 的 `OnClientPutInServer` 检测服务端玩家进入游戏。它没有给客户端资源注册回调，也不能证明该玩家的本地 GameUI 已完成进图。Valve 对服务器执行客户端受限命令有明确限制，隔离客户端日志中观察到了 `FCVAR_SERVER_CAN_EXECUTE` 的拒绝。SourceMod 的 `FakeClientCommand` 仅在服务器执行命令。Valve 另有客户端插件接口，未签名插件要求以 `-insecure` 启动，无法进入安全服务器。 [SourceMod 入服回调](https://www.sourcemod.net/new-api/clients/OnClientPutInServer) · [SourceMod FakeClientCommand](https://www.sourcemod.net/new-api/console/FakeClientCommand) · [Valve 对服务器下发受限命令的更新](https://store.steampowered.com/oldnews/4805) · [Valve 客户端插件公告](https://store.steampowered.com/oldnews/4672)

在 L4D2 2.2.4.3 原版客户端上，SourceMod 1.12 的 `QueryClientConVar` 成功读回亮度、阴影、角度和射程的实际值。用 `SendConVarValue` 设置 `r_flashlightfov` 时，客户端报告该变量缺少 `FCVAR_REPLICATED`，角度保持 `53`。服务端发送 `gameui_activate`、`condump` 和 `host_writeconfig` 时，客户端报告 `FCVAR_SERVER_CAN_EXECUTE` 阻止了这三条命令。存档目标是玩家本机的 `left4dead2/ems/oldcat_flashlight.cfg`，尚未找到服务端插件能调用的本机写回入口。 [QueryClientConVar](https://sm.alliedmods.net/new-api/convars/QueryClientConVar) · [SendConVarValue](https://sm.alliedmods.net/new-api/convars/SendConVarValue)

事件定义可从原版 `left4dead2/pak01_dir.vpk` 复查。其 `resource/serverevents.res` 将 `player_connect_full` 描述为玩家发送连接流程的最后一条消息，参数是 `userid` 和 `index`。`resource/modevents.res` 将 `player_first_spawn` 描述为玩家在本任务首次出生，参数是 `userid`、`map_name` 和 `isbot`，并且 `round_start_post_nav` 没有玩家参数。原版客户端的 `net_dumpeventstats` 有前两个事件的入站计数。事件定义和计数都没有提供 VPK 的客户端代码入口。

### L4N 的地图加载时机

L4N 2.58.0 的 VPK Overlay 在 `MapLoad` 或 `MissionChange` 时更新挂载。配置 `l4n_output_loading_time 1` 后，L4N 会在加载末尾输出 `Finished loading in … seconds`。实测首次进专服和重载同一张图时，这行都排列在游戏的 `OnLevelLoadingFinished( No Error, )` 前一行。在同名地图重载中，文件系统打开 Overlay 包的时间比 L4N 的加载结束日志早约 3.7 秒。加载画面读取本机手电筒资源还要更早，两次进图后的四项实值都是 `0 / 3000 / 53 / 750`。

另一次隔离测试中，外部探针从玩家本机的 `oldcat_flashlight.cfg` 取值，在 L4N 和 GameUI 都报告加载结束后等待 250 毫秒，再向本机控制台提交四条 `l4n_cvar`。首次进服和重载同一张图都先测得游戏默认值，随后四项实值恢复为存档的 `0.55 / 35 / 135 / 1650`。整个过程无需打开暂停菜单。

原版 L4D2 2.2.4.3 客户端加载 L4N 后，`exec` 仍找不到 VPK 内的测试 `.cfg`。L4N 的 SDK 示例从 `bin/neko/plugins/` 加载 DLL，公开接口未提供地图加载完成回调。现有文档和实测中，尚未找到能让 VPK 在该信号后调用 `l4n_cvar` 或写回本机存档的接口。 [L4N 作者发布页](https://steamcommunity.com/sharedfiles/filedetails/?id=3558049615) · [2.58.0 文档和 SDK 存档](https://github.com/STC214/l4n-releases/releases/tag/L4N_v2.58.0)

随当前 VPK 分发的可选 `oldcat_flashlight_l4n.dll` 由 L4N 加载。它在客户端游戏线程监听地图事件，并等到客户端完成进图后应用本机存档。暂停菜单的「保存」会更新原有 `.cfg` 和手动「读取」使用的 `.res`。VPK 内的 DLL 供解包安装，实际的加载路径为游戏根目录下的 `bin/neko/plugins/`。 [安装说明](../README.md#l4n-自动读取和联机保存)

在 Windows 上用 L4N 2.58.0 连接 `sv_cheats 0` 的隔离专服，验证了首次进服、重载同名地图、同战役换章和跨战役切图。一次暂停菜单「保存」写入四项实际值 `0.75 / 2250 / 111 / 2480`，之后的未保存调整只在当前地图生效。每次加载完成后重新应用当时的本机存档。

## 已核实的行为

- **VPK 里的 `.cfg`**。Valve 在 2017 年 2 月 21 日停止从附加组件 VPK 加载控制台配置，因为其改动可能在卸载后留在用户设置里。原版客户端测试中，`exec` 找不到包内 `.cfg`，也拒绝用 `../ems` 访问文件。改名为 `autoexec.cfg` 或移入包内的 `cfg/` 无法恢复这条路径。 [Valve 更新公告](https://www.l4d.com/blog/post.php?id=27710)
- **四项客户端变量**。原版控制台查询显示 `r_flashlightconstant`、`cl_max_shadow_renderable_dist`、`r_flashlightfov` 和 `r_flashlightfar` 均带客户端和 cheat 标志，均无 `FCVAR_ARCHIVE`。实测在 `sv_cheats 0` 的专服上，控制台直接设置亮度被拒绝，暂停菜单的 `SliderControl` 可以修改实际值，`host_writeconfig` 的输出没有这四项。Valve 的 L4D2 更新公告也记录了客户端菜单可以执行受限客户端命令。 [Valve 2012 年 GameUI 更新](https://store.steampowered.com/oldnews/9115) · [Valve Source SDK 的 ConVar 标志](https://github.com/ValveSoftware/source-sdk-2013/blob/80092f45d567dd680e798f1f9245e719f5fe2155/src/public/tier1/iconvar.h#L42-L53) · [现有滑块资源](../flashlight-mod-sourcecode/resource/ui/l4d360ui/ingamemainmenu.res#L973)
- **VGUI 自带的用户配置**。公开 Source SDK 中，`Frame` 保存窗体的位置和尺寸，通用 `Slider` 没有用户配置序列化方法。旧版多人高级选项采用独立的 `.scr` 描述和序列化路径。实测原版 L4D2 未能通过 `gamemenucommand` 打开这个旧入口。 [Valve SDK 的 Frame](https://github.com/ValveSoftware/source-sdk-2013/blob/80092f45d567dd680e798f1f9245e719f5fe2155/src/vgui2/vgui_controls/Frame.cpp#L1539-L1565) · [Valve SDK 的 Slider](https://github.com/ValveSoftware/source-sdk-2013/blob/80092f45d567dd680e798f1f9245e719f5fe2155/src/vgui2/vgui_controls/Slider.cpp) · [Valve SDK 的选项脚本](https://github.com/ValveSoftware/source-sdk-2013/blob/80092f45d567dd680e798f1f9245e719f5fe2155/src/common/GameUI/scriptobject.cpp#L950-L1018)

## 已验证的本地导出

调好滑块后，在**客户端**开发者控制台逐行输入下面的命令。前四行只查询当前值，最后一行把控制台内容保存到本机。原版 2.2.4.3 连接 `sv_cheats 0` 的专用服务器时，实测得到 `left4dead2/condump000.txt`，其中包含四项当前值和原有小数精度。

```text
r_flashlightconstant
cl_max_shadow_renderable_dist
r_flashlightfov
r_flashlightfar
condump
```

测试中 `cvarlist log` 可以写 CSV，但输出被截成整数，例如 `r_flashlightconstant` 从 `0.634921` 变成了 `0`。`condump` 会一并保存其他控制台内容。可在查询前先用 `clear` 清空控制台，再从新生成的 `condumpNNN.txt` 取这四个值。

## 旧配置读回验证

隔离测试在客户端调节四个滑块，用 `condump` 导出，再按原有格式写入客户端的 `left4dead2/ems/oldcat_flashlight.cfg`。下面是实测格式和数值，使用时应替换为自己的导出值。每行写变量名和数值，中间用空格分隔。

```text
r_flashlightconstant 0.634921
cl_max_shadow_renderable_dist 1904.761963
r_flashlightfov 114.015877
r_flashlightfar 2178.571533
```

随后用同一个原版客户端开本地战役，检查到现有 VPK 读出了完全一致的四个值。这个流程可以把专服里的手动调节结果保存到旧档，旧档的自动读入仍发生在本地开图时。[旧配置解析逻辑](../flashlight-mod-sourcecode/scripts/vscripts/oldcat_flashlight_settings.nut#L73-L91)

## 改用 KeyValues 资源文件

在原版客户端连接 `sv_cheats 0` 的隔离专服时，暂停菜单通过 `#base` 导入了本机 `.res`、`.txt`、一份采用 KeyValues 格式的 `.cfg`，以及 VPK 内的 `.txt`。把本机 `.res` 的探针值从 `0.314159` 改成 `0.739123` 后，同一次专服会话执行 `ui_reloadscheme` 即可看到新值。此处由菜单按 KeyValues 格式读取资源。 [Valve SDK 的 KeyValues 解析](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/tier1/KeyValues.cpp#L2109-L2155)

同一份资源也可放在本机 `ems` 目录。原型在本地开图时用 `StringToFile` 把 `0.995533` 写入 `left4dead2/ems/oc_profile_ems.res`。再连回专服，测试菜单从 `resource/ui/l4d360ui/` 引用该文件，菜单标签显示了写入的值。

写入端仍需要运行环境。在专服会话中，`condump` 能导出原精度的当前值，但会生成自己的 `condumpNNN.txt`，指定 `.res` 路径也不会改变这一点。公开 SDK 的 VGUI 布局编辑器支持保存控件资源，通用滑块的 `GetSettings` 没有保存绑定变量的当前值，实测也未在原版暂停菜单打开该编辑器。当前验证结果是专服客户端能读本机资源，以及本地开图端能写同一份资源。专服会话中自动把四个当前值写回该资源仍缺少可用入口。[Valve SDK 的布局编辑器](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/vgui2/vgui_controls/BuildModeDialog.cpp#L828-L842) · [Valve SDK 的通用滑块序列化](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/vgui2/vgui_controls/Slider.cpp#L280-L299)

## 只在进服时应用一次的验证

原版 2.2.4.3 客户端连接隔离专服时，暂停菜单原型能将本机 KeyValues 中的 `0.63 / 1804 / 39 / 1680` 写入四个实际渲染变量。把亮度临时调到 `0.841270` 后关闭再打开菜单，亮度又回到 `0.63`。把相同的资源放进菜单的下拉面板也会在暂停菜单打开时预加载。发布包没有接入这两个入口，以保留专服中的临时调节。

在加载画面初始化时应用配置，亮度会先变成 `0.63`。连接完成后再查询，四项均回到游戏初始值 `0 / 3000 / 53 / 750`。加载海报预设、客户端开场面板和 HUD 布局的测试也没有让配置在连接完成后生效。仅靠 VPK 时还缺少一个在连接完成后执行一次的客户端入口。

## 外部监听原型

隔离测试用外部脚本监听原版客户端日志，收到 `OnLevelLoadingFinished( No Error )` 后才短暂打开暂停菜单、应用本机配置并关闭菜单。关闭前撤掉本次写入所用的资源数据，后续打开菜单时便可以正常调节。连续两次连接隔离专服都把实值从 `0 / 3000 / 53 / 750` 改为 `0.63 / 1804 / 39 / 1680`。两次测试手动将亮度调到 `0.84127` 后，重开菜单都保留了这个值。

第三次连接在加载完成后直接读取旧 `ems/oldcat_flashlight.cfg`，并从中生成临时菜单资源。游戏读出的四个实际值为 `0.55 / 35 / 135 / 1650`，与旧存档一致。重开菜单同样保留了临时亮度 `0.84127`，旧存档也没有被改写。

原型验证了加载完成后的触发时机和一次性应用。它依赖监听客户端日志的外部进程，会短暂打开游戏菜单。原型测试未找到从 VPK 内注册该监听的方式。

## 进服完成后的原生资源读取

- **Game Instructor 事件。** 游戏指导资源支持按游戏事件开启教学提示，原版事件表声明了 `player_connect_full` 和 `player_first_spawn`。在只给客户端安装探针 VPK 的实测中，隔离专服连接完成时报告 `Bad CRC for scripts/instructor_lessons.txt`。这一资源未能作为仅安装在玩家端的监听入口。
- **读取时序。** 在原版客户端接入隔离战役专服时，对 508 个 `.res` 资源加入只读标记，记录实际文件打开顺序。加载画面与海报都在 `OnLevelLoadingFinished` 之前读取。完成后五秒内，首次打开暂停菜单前，读取了 `localplayerpanel.res`、`localplayerpanel_incap.res`、`teamdisplayhud.res`、`teammatepanel.res` 和 `teammatepanel_incap.res`。加载完成后读取的是 HUD 资源，已知能写入四项参数的原生控件此前只在 L4D360 菜单中实测成功。
- **晚加载 HUD 的控件。** 从 `teamdisplayhud.res` 导入同一份本机配置后，客户端创建了诊断 `Label` 和 `CvarToggleCheckButton`，证明该资源确实加载了。但面板树里没有出现 `SliderControl` 或 `CCvarSlider`，连接完成后的四项实际值仍为 `0 / 3000 / 53 / 750`。在 HUD 中读取资源这一阶段成立，现有 L4D360 滑块写入方式未能移到这个阶段。

## 加载画面关闭与 GameUIHidden

原版 L4D2 日志在加载画面收起时记录 `OnLevelLoadingFinished` 和 `OnGameUIHidden`。公开 Alien Swarm SDK 的同系代码也有类似回调。以下结论来自 L4D2 实测。 [Alien Swarm SDK 的 GameUI 生命周期](https://github.com/Nican/swarm-sdk/blob/master/src/game/client/swarm/gameui/swarm/basemodpanel.cpp#L993)

用单 VPK 在加载画面导入本机资源，实值先变为 `0.63 / 1804 / 39 / 1680`。加载过程中将同一文件改成 `0.77 / 2100 / 105 / 2300`。从改文件到 `GameUIHidden` 为止，原版客户端没有重新打开该资源，游戏内实值为初始的 `0 / 3000 / 53 / 750`。作为对照，随后打开暂停菜单，日志记录了资源读取，四项立即变成新文件中的值。这排除了关闭流程会重新应用加载画面资源的设想，也确认改写后的文件本身仍然可读。

## HUD 动画的 LevelInit

原版客户端包含名为 `LevelInit` 的 HUD 动画调用。我先在 VPK 中覆盖默认动画脚本，再单独用 VPK 提供 `scripts/hudanimations_manifest.txt` 来引用探针脚本。日志确认客户端在 `OnLevelLoadingFinished` 之前读到了清单。探针要求在关卡初始化时把聊天框移到屏幕中部，首次连接和手动重载 HUD 后再连接均未观察到预期移动。两次都在打开任何菜单前检查了手电筒实值，结果仍为 `0 / 3000 / 53 / 750`。

原版 2.2.4.3 的 HUD 动画解析器支持调整面板属性、调度其他动画，以及设置字体、纹理和控件字符串。公开 Source SDK 2013 中另有 `FireCommand`，L4D2 的被测解析器没有这项指令。即使读到动画清单，现有 HUD 指令也没有接到这四个渲染变量的写入接口。[Valve SDK 的 HUD 动画指令](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/vgui2/vgui_controls/AnimationController.cpp#L487)

## 首次移动与切图

客户端原生输入代码在生成用户命令时处理方向输入。客户端单 VPK 未找到可订阅此处理过程的资源接口。事件表里的 `player_footstep` 只带玩家 ID，不能表达首次方向输入。可用于订阅事件的 Game Instructor 资源在此前的单客户端测试中未通过专服校验。隔离专服里调用正常的前进输入，首次短按造成了实际位移，四项手电筒实值没有从游戏初始值改变。[Valve SDK 的客户端输入处理](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/client/in_main.cpp#L1052)

在 `sv_cheats 0` 的隔离专服上，每次切图前手动用菜单原型把四项实值设为 `0.63 / 1804 / 39 / 1680`，随后撤掉菜单导入数据。服务器执行 `changelevel` 后，原版客户端完成新地图加载，从未打开暂停菜单，也未手动断开重连。死亡中心第 2 章到第 3 章、死亡中心切到黑色狂欢节，以及重载黑色狂欢节同一张图，三次均回到 `0 / 3000 / 53 / 750`。

在同版本隔离专服的死亡中心第 1 章（`c1m1_hotel`），保持 `sv_cheats 0` 并应用同一组测试值。通过游戏内 `RestartGame` 投票后，服务端日志确认 `Vote succeeded`、`L4D_Scenario_Restart`、`Round_End` 和 `Round_Start`。客户端没有经历新的关卡加载，四项实值仍是 `0.63 / 1804 / 39 / 1680`。同一章重开回合与重新加载同名地图需要分别处理。团灭自动重试和对抗模式换边尚未验证。

在同一张已加载的地图上，把测试服的 `sv_cheats` 从 `0` 改到 `1`，确认客户端收到 `1` 后再改回 `0`。四项实值从 `0.63 / 1804 / 39 / 1680` 变回 `0 / 3000 / 53 / 750`，期间没有切图。

一次性移动监听需要按每次成功的关卡加载重新启用。判断依据应是一次新的加载过程，重载同名地图也会清除已应用的数值。只有成功应用后才停用本关的移动监听，关卡加载的监听继续保留。

## 专服手动应用存档的单 VPK 原型

| 原版触发点 | 仅玩家端安装 VPK 可接入的内容 |
| --- | --- |
| 暂停菜单或独立 VGUI 窗口打开 | 读入 `.res` 和本机 KeyValues。L4D360 窗口中的 `SliderControl` 可写四项实际值。 |
| VGUI 按钮点击和滑块拖动 | 按钮能调用现有窗口命令，绑定的滑块能实时写值。 |
| 加载画面与 HUD 初始化 | 可替换游戏此时读取的资源。加载画面写入会被进图重置，HUD 未找到可写这四项数值的滑块。 |
| 地图脚本、回合事件 | VScript 由游戏主机执行。玩家本地开图时可使用，只有客户端安装时无法让现有专服执行。 |

原型在暂停菜单加入 `Apply saved flashlight`，用原版 PC 菜单平时不显示的独立 `AudioVideo` 窗口读取本机档案。打开普通暂停菜单时不读取该文件。档案在本地开图时由 VScript 从旧 `ems/oldcat_flashlight.cfg` 生成，旧档保持原样。专服会话里应用存档无需 L4N、外部程序或服务器插件。

在原版 2.2.4.3 客户端连接 `sv_cheats 0` 的隔离专服时，从旧档成功应用了 `0.55 / 35 / 135 / 1650`。按 Esc 返回后将亮度改为 `0.841270`，关闭再打开暂停菜单时保留了该亮度。服务器由死亡中心第 2 章切到第 3 章后，打开菜单时仍是游戏初始值，再点原型按钮便恢复同一份本机存档。在专服里调节后直接写回存档，以及进图后自动应用，仍需另找入口。

## 从加载画面资源首次读取开始计时

四次原版客户端与隔离专服的试验中，`loadingprogress.res` 都在加载开始时通过 `#base` 读取了一次探针文件。外部探针从首次读取日志量到 `OnLevelLoadingFinished`，首次连接为 15.789 秒，同战役换章为 12.971 秒，跨战役切图为 12.923 秒，重载同一张图为 17.030 秒。四次进图后检查到的实际值均为游戏初始值。

从这个起点固定等 20 秒会晚于这四次加载完成。这个数值只覆盖这组观测，加载超过 20 秒时仍会提前写入。加载画面读取资源时可以借原生滑块当场写值，目前未找到单 VPK 能从该资源安排一个延迟动作并让它在加载窗口关闭后继续运行的接口。

## 复查实际生效时机

1. 在隔离战役专服设定 `sv_cheats 0`，确认客户端资源覆盖可用。以 `-condebug` 启动同版本客户端，在连接前通过客户端控制台设置 `ui_l4d_debug 1`，再从 `left4dead2/console.log` 观察本轮 `Map:` 与 GameUI 日志。
2. 分别首次连接、同战役换章、跨战役切图和重载同一地图。每次等到游戏画面可操作，在打开暂停菜单之前从客户端控制台查询上述四项变量。原测试这一刻显示 `0 / 3000 / 53 / 750`。
3. 使用带测试用本机 KeyValues 档案的原型手动打开应用窗口，或让外部探针在进图后打开窗口。在窗口关闭后重新查询四项实际值。随后手动改动亮度并重开普通暂停菜单，验证本轮的手动改动是否保留。重复同名地图重载，检查每次加载均重新应用一次。
4. 测试取消连接或连接失败。确认加载结束日志即使包含 `No Error`，也不会在主菜单或下一轮地图应用上一轮配置。

## 公开模组的先例

作者的发布页、公开源码和发布的 VPK 提供了进图后自动动作的实例。搜索范围内，仍未找到仅给原版玩家客户端安装 VPK、无需专服配合，就能在进图后自动执行一次控制台命令、读取玩家的自定义档案或写入客户端 ConVar 的公开先例。本次对 Laz 和 MANACAT 的 VPK 直接检查了 Steam 发布包的目录和相关文本，第三方模组的实际进服行为依据作者说明。

- **客户端 VPK，自动播放音乐。** Laz 的 *Map Specific Saferoom Themes* 用 `level_sounds.txt` 更换各地图的安全屋曲目，作者称可在线使用，并注明该包不包含 `stmusic`（战役开场音乐）。发布 VPK 中的 `maps/c1m2_streets_level_sounds.txt` 为 `Event.MissionStart_BaseLoop_Mall` 和 `Event.CheckPointBaseLoop_Mall` 指定自定义音频。游戏原来的播放逻辑负责触发。该 VPK 的 76 个文件都是音频、声音缓存和文本，无 VScript。Nicky Grimes 的 *Tijuana Music Pack* 更换了章节开始时播放的音乐，发布说明称首章后的各关安全屋也会播放。作者说明未给出中途加入专服后的具体触发时序。 [Laz 发布页](https://steamcommunity.com/sharedfiles/filedetails/?id=3038875698) · [Nicky Grimes 发布页](https://steamcommunity.com/sharedfiles/filedetails/?id=2857736280)
- **外部客户端，自动读取本机日志。** *DiscordGameDetector* 为 Linux 下运行的 L4D2 从 `left4dead2/console.log` 尾部找最后一个 `Loading map`、`Map:` 或 `Host_NewGame on map` 记录，将地图识别为战役与章节并更新 Discord 状态。这证实了原版客户端的本机游戏日志可供外部工具使用。它的匹配包含加载开始阶段，且没有判断连接类型或成功完成加载，直接采用这套匹配无法保证手电筒的应用时机。 [作者的安装和运行说明](https://github.com/Kxinha/DiscordGameDetector/blob/e20a90b2fde2b69f3cde5d3c216143b909e77a43/README.md) · [L4D2 日志识别源码](https://github.com/Kxinha/DiscordGameDetector/blob/e20a90b2fde2b69f3cde5d3c216143b909e77a43/discord-game-presence.py#L2401-L2435)
- **专服 SourceMod，进图后自动发消息。** ball2hi 的 *pcsWelcome Message* 监听服务端 `player_team`，等玩家分到幸存者或感染者后，向该玩家显示欢迎消息。作者提供按每张地图或每次连接的首次进图显示的选项，并说明 `OnClientPutInServer` 可能早于客户端加载完成。该插件由专服部署。 [ball2hi 发布页](https://forums.alliedmods.net/showthread.php?t=348160)
- **专服 SourceMod，保存并恢复插件自己的手电筒设置。** Silvers 的 *Flashlight* 使用 SourceMod Client Preferences cookie 保存和读取玩家的颜色与开关状态，另可配置出生时自动开灯。它由服务器部署并挂载自己的灯光，偏好数据保存在服务端。 [Silvers 发布页与更新记录](https://forums.alliedmods.net/showthread.php?mode=threaded&p=1606588)
- **本地开房时自动重置 ConVar。** MANACAT 的 *Setting Lock (ConVar Reset)* 处理从社区专服退出后部分设置影响随后开设的本地房这一问题。发布 VPK 的 `mapspawn_addon.nut` 加载 `resettings.nut`，后者用 `Convars.SetValue` 写入默认值。作者将写入点定义为玩家随后启动本地服务器时。 [MANACAT 发布页](https://steamcommunity.com/sharedfiles/filedetails/?id=2663026432)
