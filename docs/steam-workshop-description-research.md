# Steam 创意工坊说明与原作署名

## 原作和发布许可

- **原作是蜂巢老猫的《VGUI功能模组 + 自由手电筒》。** 原页面标题和创建者与仓库的 `addontitle`、`addonauthor` 一致，页面源代码中的作者账号也与 `addoninfo.txt` 的 Steam ID 对应。原作链接可作为署名链接。 [原作创意工坊页面](https://steamcommunity.com/sharedfiles/filedetails/?id=2877819670) · [原作者 Steam 资料](https://steamcommunity.com/id/xiaoliangzi) · [仓库署名](../flashlight-mod-sourcecode/addoninfo.txt#L4-L13)
- 原作者在「进化史」中批评此前有人拆包和改编而没有先询问，在「创作灵感」中鼓励玩家自行制作手电筒。该页提到两部作品，并分别说明对菜单调节和模式默认值的启发。原页面和本仓库均未查到允许再发布此改版的公开许可。 [原作说明](https://steamcommunity.com/sharedfiles/filedetails/?id=2877819670#highlightContent) · [Custom Menu in GAME [ING] 2021 update](https://steamcommunity.com/sharedfiles/filedetails/?id=412447017) · [FPS BOOST](https://steamcommunity.com/sharedfiles/filedetails/?id=2373891426) · [仓库文件](https://github.com/EstusFlask/oldcat-vgui-flashlight-fork)
- 这个改版的 VPK 会打包 `flashlight-mod-sourcecode/` 中的所有文件，包含初次提交已有的 `addoninfo.txt`、`addonimage.jpg` 和菜单、材质资源。原页面提及的灵感作品可按原作者的表述致谢，其素材是否进入当前 VPK 仍需看具体文件来源。 [打包脚本](../scripts/build-release.py#L32-L39) · [初次提交的资源目录](https://github.com/EstusFlask/oldcat-vgui-flashlight-fork/tree/d3ba86b08dd7018b86227018f11a19dede9af6b9/flashlight-mod-sourcecode) · [原作说明](https://steamcommunity.com/sharedfiles/filedetails/?id=2877819670#highlightContent)
- Steam 订户协议第 6.D 节要求投稿人有足够的权利授予第 6 节所述的许可。作品有其他贡献者时，投稿人还须有权代表他们提交。L4D2 团队的工坊上线公告也要求创作者提交自己的作品。说明可写「基于蜂巢老猫的原作修改」并附原页，发布前应确认再发布权限，授权或合作字样以实际沟通为准。 [Steam 订户协议第 6 节](https://store.steampowered.com/subscriber_agreement/#6) · [L4D2 团队工坊公告](https://www.l4d.com/blog/post.php?id=9756)

## 工坊里怎么写清楚

- 首段直接告诉玩家打开暂停菜单能调什么，以及这版增加的本机存档功能。网页阅读测试发现读者倾向先扫读关键词和小标题，简洁、易扫读、用事实表述的文字在该研究中更易使用。把功能、使用条件和致谢分成短段，用按钮上的「保存」「读取」「恢复默认」这些实际名称。 [Morkes 和 Nielsen 网页阅读研究](https://www.nngroup.com/articles/concise-scannable-and-objective-how-to-write-for-the-web/) · [GOV.UK 内容结构指南](https://guidance.publishing.service.gov.uk/writing-to-gov-uk-standards/writing-guidelines/clear-structure/) · [暂停菜单原始标签](../flashlight-mod-sourcecode/resource/ui/l4d360ui/ingamemainmenu.res#L1217-L1300)
- 安装写成两种可直接照做的方式。仅订阅时，在单人战役或自己开的本地房调好并点「保存」，进允许该菜单资源的专服后按 Esc 点「读取」，换图后可重读。需要进图和换图自动应用存档、联机保存时，另装 L4N，再把本项目的 `oldcat_flashlight_l4n.dll` 复制到游戏根目录的 `bin/neko/plugins/`。订阅会下载 VPK，插件安装需要手动复制。专服和当前模式须允许加载本模组的菜单资源。 [本仓库安装说明](../README.md#L3-L13) · [L4N 作者发布页](https://steamcommunity.com/sharedfiles/filedetails/?id=3558049615)
- Steam 文本格式帮助列出的常用标签有 `[h2]…[/h2]`、`[b]…[/b]`、`[list]` 与 `[*]`、`[olist]` 与 `[*]`，以及 `[url=链接]链接文字[/url]`。原作链接可显示为模组全名，安装步骤用有序列表。L4D2 的发布入口位于 Authoring Tools 的 Workshop Manager。 [Steam 文本格式帮助](https://steamcommunity.com/comment/Guide/formattinghelp) · [L4D2 团队工坊公告](https://www.l4d.com/blog/post.php?id=9756)
