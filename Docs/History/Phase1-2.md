# Phase 1 至 2.8 · 开发交接与验证记录

[当前进度](../Progress.md) · [路线图](../Roadmap.md) · [Phase 0](Phase0.md)

以下保留各次交接时的现场情况、待办和验证范围。当前安排以进度页为准。

## Phase 2.8 · 全流程录像初查完成

- **阶段成果**　[录像索引](../Notes/VideoIndex.md)覆盖 FG01（`42c94d5`）和依次初查的 FG02–FG09（`9d9b862`），直至通关证书。九集均在本地，来源及分集概述见 `d4de99c`。最近玩法提交仍为 `b441da5`。本阶段未改游戏代码，未启动开发副本、运行 QA 回归、部署或新增玩家验收。
- **后续按需精查**　按 `70fbb4b` 的约定，FG01 的时间线和选牌记录较细，FG02–FG09 以关键节点为主。暂不统一重看。改到具体关卡、Boss 或相关天惠时，按[录像索引](../Notes/VideoIndex.md#按需精查)核对相关片段并补入专题文档。
- [流程速查](../Atlas/Walkthrough.md)对照 1.396.3.0 的订单、任务和物品表，覆盖 22 单与九次区域决战。已补地图、敌人、Boss、天惠和术语记录。
- 抽帧可确认关键目标与场景，未验证所有房间、角色动作窗口、天气数值及死亡保留。证书显示重试 0 次，不能作为死亡流程的证据。偶发退出崩溃和玩家包验收仍单独跟进。
- **交接只读核对**　游戏与启动器进程均未检出。Steam 原版 28 个文件通过清单校验，根目录仅见 data.win 这一份 .win，未见 RogueMod 目录。原版 10 个、正式 Mod 3 个用户文件的内容哈希分别与 Acceptance26D 备份一致，Release26D 玩家 ZIP 摘要与既有记录一致。
- **保护边界**　后续测试仅在项目副本进行，自动化仅用 QA 槽 1。保护正式存档、原版、玩家包、备份和 TestGame/rogue.json。既往一次性授权不延续，真实部署须重新授权。Steamworks 仍联网。
- **下次切入点**　只讨论 Phase 3 的开局、推进、结束与死亡保留。建议先用历史之丘举例，比较决战胜利、交货或封印、返厅三个时点分别适合触发什么，再检查山鉾、钓鱼和乘船等特殊流程。优先复用固定地图，尚未确定规则或授权实施。Phase 4 起均为提案。下方历史计划以本节和路线图为准。

## Phase 2.7 · 用户确认教学全部完成

- 用户验收 `dc84419` 教学通过。最近功能提交 `b441da5` 补齐缺蜜提示。开发版有效目标空中交互缺蜜时提示一次，仍不飞扑。飞扑后库存耗尽时也在自动窗口提示。
- 普通六场景通过并恢复菜单。第 4 课模拟输入、指定训练目标，零库存记录一条 2035，截图确认右侧“没有赤蜜”，未飞扑、未撒蜜、两项未勾选。恢复库存后独立判定通过。0.1.0 -VerifyOnly 发布数据摘要一致，未更新玩家包。未实测新提示的实体手柄输入、飞扑途中失去赤蜜或共享运行器。
- **原交接计划**　结合[设计记录](../Design.md)、[通关反馈](../Notes/Playthrough.md)和[术语表](../Glossary.md)讨论 Phase 3 的开局、推进、结束和死亡保留。现已先安排 Phase 2.8。
- **交接核对**　Steam 原版 28 文件通过清单校验，未见额外 .win 或 RogueMod 目录，游戏和启动器均未运行。原版 10 个、正式 Mod 3 个用户文件的内容哈希与 Acceptance26D 备份一致，正式槽 1 和 Release26D 玩家 ZIP 摘要符合验收记录。Acceptance26D 的 backup.txt 中 41 项在该目录核对一致，另 30 项为旧版 RogueMod 安装文件，未在该目录找到。本次未重跑游戏或部署。
- **保护与遗留**　保留 Build/Acceptance26D、Build/ReleaseBaseline、Build/Release26D 和 TestGame/rogue.json。自动化仅用 QA 槽 1，不覆盖原版和正式 Mod 存档，既往部署与下载授权不延续。教学和缺蜜提示仅在开发版，留待新版发布时集成。轻量版续玩、偶发退出崩溃和死亡复活完整时序仍待跟进。

## Phase 2.7 · 手动撒赤蜜与飞扑撒蜜分开判定

- 功能提交见 Git 主题 `Track manual and quick nectar as separate training objectives`。玩家确认原提示可见，要求独立判定。第 4 课已将共用勾选改为两项，天诛攻击仍独立。下一步用手柄在 rm_tuto04 对比 A → A → Y 与 A → Y，检查自然锁定、勾选和提示。
- 普通六场景回归通过，已恢复开发菜单。QA 指定训练目标，先快捷、再原地手动、重置教学后再原地手动。两项分别为 0/1、1/1、1/0，每次扣蜜一份，天诛均为 0。已查看中文键盘画面。未复测共享运行器、实体手柄、完整串关或其他语言。0.1.0 发布数据 -VerifyOnly 回读及摘要一致，未更新玩家包。

## Phase 2.7 · 首版教学记录（共用勾选已替换）

- `0c76872` 修复编译消息解码。单独模拟代码页 936 确认中文及编码恢复。模拟后在同一终端串接另一进程出现输出编码错配，独立启动的完整回归中文正常。
- `f786207` 支持 rm_test 和 rm_tuto00～10 快速进入，第 4 课增加飞扑撒蜜提示。首轮共享 QA 因订单 2 触发 Boss 路线音乐失败，游戏退出码 0、进房及重启回执正常、原版哈希一致。改为订单 0 后确认教学音乐，完整 -SharedRunner 回归通过（共享 4、普通 6），已恢复开发菜单。
- 实测 rm_test、rm_tuto00、rm_tuto04 进房。第 4 课中文键盘截图正常，指定训练目标并模拟跳跃及交互，赤蜜 10 → 9，原任务由未完成变为勾选。其他教学房只核实数据。未测全程串关、实体手柄、自然选敌或其他语言画面。0.1.0 玩家 ZIP 摘要一致，未部署或重打包。
- 下一步用 `.\Run.ps1 -Room rm_tuto04` 试玩 A → Y → X，确认设备切换、提示和手动路线。教学目前只接入开发版，下次发布前需纳入新版发布构建并重新验收。Phase 3 仍待讨论。

## Phase 3 · 单局规则讨论（后续）

进入 Phase 3 后先讨论单局起止、推进和死亡保留规则。原 3A～3F 草案已拆为独立阶段，后续提案见路线图。固定地图上的怪物与掉落随机化仍是优先方向，另需评估线性剧情与 Boss 战适配，尤其是赤蜜在 Boss 战中的作用。

## Phase 2.6E 交接 · 2026-12-27

**Phase 2.6E 已完成，最近功能提交 `d180cf4`。** 先读 [AGENTS.md](../../AGENTS.md)、[README](../../README.md) 和 [架构](../Architecture.md)，再看本页相关记录。核对 Git 状态、近期提交和现场情况。本节为历史交接，当前安排见页首。

- **开发与发布**　Phase 2.5 已迁移到 C# + GML，PowerShell 负责编排。开发用 `./Run.ps1`，发布用 `./Release/Package.ps1`。2.6E 已通过六场景回归、差分和启动器副本测试。详见 [发布记录](../Workflow/Release.md#launcher)。
- **验收范围**　2.6D 启动器已实测 Steam 双入口及卸载重装，使用它的玩家 ZIP 保存在 `Build/Release26D`，待用户反馈。2.6E 重构后正式数据与补丁一致，未重新部署新版 EXE。原有旧版读档记录不能代替轻量版续玩验证。未公开发布。
- **现场核对**　本次只读确认原版 28 文件通过校验，游戏目录未见轻量版数据或旧版 RogueMod 目录，游戏和启动器均已关闭。玩家 ZIP 与正式 Mod 槽 1 哈希符合验收记录。保留 Build/Acceptance26D 和 Build/ReleaseBaseline 下的备份。现场状态后续可能变化。
- **保护范围**　正式 Mod 槽 1 已有进度。自动化只用 [QA 槽 1](../Systems/SaveSystem.md)。此前真实部署、存档测试和下载授权不延续，不得覆盖原版或正式 Mod 存档。
- **下次切入点**　若用户继续玩法设计，先讨论 Phase 3 的固定地图、怪物配置和掉落规则。随机地图可选。先看 [设计记录](../Design.md)、[通关反馈](../Notes/Playthrough.md) 和[术语表](../Glossary.md)。阶段范围尚未确认，勿自动实施。若有玩家包反馈，优先按实际反馈处理。

## Phase 2.6E · Compile releases directly and retire the legacy installer

- 基线 e78925a。房间订单、预览图和 QA 注册迁至 C#。Patches/Release.cs 直接编译并回读正式数据。Release/Release.json 统一管理版本、原版清单、补丁、还原目标及允许更新的旧摘要。默认执行 `./Release/Package.ps1`。已删除旧版玩家安装脚本、旧说明和旧 ZIP 分支。
- 清理 Build 下 23 项旧发布目录、历史试验和临时残留，历史截图及日志留在 Build/Logs/Historical26。两处验收备份、当前 Release26D 包和 EXE、原版及正式存档、本地配置共 138 文件，逐项核对 SHA-256 未变。未更改 Steam 安装。
- 共享及普通共六场景、差分异常及样本、启动器副本安装更新卸载测试通过，已恢复菜单。正式数据和 133953 字节 OMD1 与 2.6D 摘要完全一致。新包位于 Build/9ccf5372-38ed-4e77-a452-6d9d078ed448，ZIP 五项回读、解压启动器退出码 0、同名包拒绝覆盖、单独 -VerifyOnly 通过。
- 重构后的 EXE 未重新部署到 Steam 或干净沙盒，当前人工验收包仍为下节 Release26D 版本。下一步可收集人工反馈或讨论 Phase 3。未验证的新玩法和正式槽位操作不在本轮范围内。

## 玩家安装测试 · Package verified launcher and player guide for Windows x64

- 基线 5c219d9。人工体验使用 Build/Release26D/OutriderMako-RogueMod-0.1.0-win-x64.zip，46,383,236 字节，SHA-256 为 9425B4F1AB3EC73A457DCC0F79EE005040D6E28A404C7B8862940581A9CC995A。未签名，未公开发布。
- 已验证完整 -Launcher 流程另行产包。人工体验包直接取 2.6D 实测 EXE，逐项核对五个归档文件，中文带空格路径解压后 EXE 摘要与实测版一致。未重新安装或操作玩家存档。下一步收集玩家首次解压、安装、启动和卸载体验。

## Phase 2.6D · Keep launcher workspace outside game to restore streamed audio

- 基线 f2e0433。用户授权本轮 Steam 实际安装测试，要求保留两套存档。停用 2.6C 候选。修正版 Build/Release26D/RogueLauncher.exe 将工作目录移至 LocalAppData，修复运行器找不到 bgm_ui_book.ogg。见 [实机记录](../Workflow/Release.md#launcher)。
- 通过新启动器在 Steam 安装、两次启动 Mod、一次启动原版、卸载及重装。三个标题进程均退出 0。轻量版仍安装，旧 RogueMod 目录保留。Build/Acceptance26D 下有两套用户目录备份及哈希清单。最终核对全部 71 个既有文件不变，游戏与启动器已关闭。正式存档未选槽。
- 启动器副本测试、离线 Windows 沙盒模拟 Steam 库安装及卸载、共享及普通六场景回归通过，已恢复开发菜单。待验证轻量版实际续玩、跨设备云同步和跨版本更新。总占用计入自包含 EXE 与旧方案相近。下一步讨论玩家验收或后续玩法范围，未授权自动使用正式槽位或公开发布。

## Phase 2.6C · Publish self-contained Windows launcher with verified OMD installs

- 基线 a8d4204。按用户决定仅保留 OMD1 + Brotli，移除 xdelta 生成参数。经授权将微软的三个 10.0.16 发布包缓存至 Build 并验证签名。维护命令见 [开发流程](../Workflow/Development.md)，玩家操作见 [启动器](../Workflow/Release.md#launcher)。
- 本轮候选 Build/1b02847b-0967-4e57-a1ac-5fa52c851a44/Launcher/RogueLauncher.exe，51829575 字节，SHA-256 为 6FA9CD418E800D7BEED75A332BD4488EE42251A731BF49CD0F97675902C8E424。单文件隐藏窗口启动、按标题关闭和退出码 0 已确认。旧 ZIP 摘要不变。
- 本机只读识别 Steam 路径。副本安装、模拟前序摘要更新、卸载、原版和未知文件保护、启动参数、125% 缩放界面通过。差分异常测试、共享及普通共六个 QA 场景通过，已恢复菜单。游戏运行期间打包被拦截，退出后重跑通过。未向正式安装写入。
- 下一步 2.6D 需先确认真实部署范围。尚未用新启动器实测原版或正式 Mod 启动、真实跨版本升级、正式存档与云同步、干净机器和签名。旧 ZIP 安装不自动迁移，两个 0.1.0 入口共用正式 Mod 存档。

## Phase 2.6B · Generate verified GameMaker deltas and optional G3M xdelta exports

- 2.6A 基线 fb74bb9。自有 OMD1 用于独立启动器验证，.xdelta 为可选兼容输出。0.1.0 分别为 133953 和 421838 字节。见 [发布对照](../Workflow/Release.md)。使用用户已有 G3M 3.4.8 内置工具，无新增下载，未修改旧版 ZIP。
- 两种输出均重复生成一致，MSDelta 对照亦复原相同数据。错误输入及大块新增数据测试、共享还原三场景与普通三场景通过，已恢复菜单。尚未实测 G3M GUI、正式安装和签名。下一步讨论 2.6C 独立安装器、可信摘要和双入口。

## Phase 2.6A · Validate alternate game data with a shared runner and original resources

- 见 [发布验证](../Workflow/Release.md#phase-26a--共享原版程序和资源仅项目副本)。项目副本内 28 个原版文件保持不变。-game 加载同目录另一份 .win，进程工作目录独立。约可节省 49.4 MiB，仍需约 94.8 MiB 完整数据文件。分离 .win 和资源目录的两次早期实验在启动时异常，未采用。
- Tests/Regression.ps1 -SharedRunner 通过，共享版和普通版各三个场景。QA 槽 1，核对存档、标题、文本、音频、战斗、动画与重启。普通菜单已恢复。未验证真实安装双入口、完整剧情、音频听感或云同步隔离。历史退出问题仍需跟踪。
- 下一步可讨论 2.6B 差分生成与还原校验，尚未选定工具或实施。不得用 QA 数据覆盖正式版。

## 手动资产预览 · Add interactive four-times asset preview

- 2.5D 提交 7119c36。使用 .\Run.ps1 -AssetTest，默认 rm_iwato01，独立目录 OutriderMakoRoguePreview。旧 PowerShell 锁住编译输出导致首次构建失败，改为新输出路径并按字节加载程序集，完整回归通过。
- 已启动 TestGame 预览，日志确认两帧均调用四倍绘制。用户已确认游戏中可见测试图案，手柄及 F6 重进尚未确认。预览提交 39aad0a。当时的 Tools/PreviewStrip.ps1（现为 Patches/PreviewStrip.cs）构建时生成 Build/qa-strip.png，PNG 不受 Git 跟踪。后续重建前先确认游戏已关闭。未改正式版。

## 阶段记录

| 阶段 | 交付与验证 | 功能提交 |
| --- | --- | --- |
| 0 | 原版数据往返一致，独立副本启动成功 | `3be8e18` |
| 1 | 菜单、快速进房、存读档和热更新通过测试 | `f6bda1d` |
| 1.5 | 拆分补丁和测试，五种构建与重构前一致 | `8423d79` |
| 1.6 | F7 玩家状态、F8 Xbox 面键与动作历史、F9 事件日志。自动回归通过，用户已试玩 | `be2401e` |
| 2 · C3 | A → Y → X 试玩版，已验证手动及快捷流程 | `ba5d6d9` |
| 死亡保护 | 敌人读取飞扑瞄准实例前检查有效性，覆盖销毁后的判断 | `b7a94b6` |
| 0.1.0 | Steam 目录并存安装与卸载、标题标识、分离存档 | `28018b6`、`50dce16` |
| 发布优化调研 | 用户反馈及候选方案，未引入新依赖 | `17ead36` |
| 2.5 | 独立 GML 模块、动画资产、C# 注入和手动预览 | `63f5c00`、`cde4ad6`、`2ba381d`、`7119c36`、`39aad0a` |
| 2.6A–C | 共享运行器、OMD1 差分、独立启动器 | `fb74bb9`、`a8d4204`、`f2e0433` |
| 2.6D–E | 修复音频路径、实际安装、玩家 ZIP、移除旧发布链路 | `5c219d9`、`e78925a`、`d180cf4` |

## Phase 2.5B · Import standalone GML modules and verify state methods across restart

- 2.5A 提交 63f5c00。已确认 SDK 10.0.405。首次菜单再次在 Script_Free 后以 -1073741819 退出，回执和原版哈希正常，保留 Build/Phase25BTitleExit.log。改为重启后调用状态方法再退出，完整回归通过。未定位退出根因。下一步只在 QA 验证原创 PNG 和对象。

## Phase 2.5C · Import animated PNG strips and verify GUI objects in battle QA

- 2.5B 提交 cde4ad6。完整回归通过，两战斗 QA 均检测到红、绿两帧。仅验证等宽横排 PNG、默认纹理组和 GUI 对象，未验证精确碰撞或房间编辑。下一步迁移旧补丁，对比 5 种模式和发布版数据。

## Phase 2.5D · Migrate gameplay and development hooks to the shared C# compiler

- 2.5C 提交 2ba381d。D 将原版内部接入点改为整段哈希校验后按审核行定位，保留事件入口和 GML 作用域。原版或反编译器变动时仍需重新审查。详见 [架构](../Architecture.md)。
- 2.5C → D 五种 data.win 的 SHA-256 全部一致。完整回归和发布副本试装、卸载通过，0.1.0 data.win 与已验证版一致。未更换 ZIP 或写入 Steam。已恢复普通菜单，未改变本地配置。
- B 至 D 改用重启后退出，仍无法排除历史退出崩溃。未做手柄、完整死亡复活或全部 Boss 验收。下一步讨论固定地图下的怪物与掉落，未实施新玩法。

## Phase 2.5A · 2026-12-27

- 功能提交见本次 Git 主题「Verify standalone GML function and constructor in smoke builds」。仅 QA 新增两个脚本条目，普通开发版仍为 11,019。见 [构建](../Architecture.md) 和 [验证](../Workflow/Development.md)。
- 首轮两战斗通过，菜单回执正确但退出码 -1073741819，日志 Build/Phase25TitleExit.log 末行 Script_Free 11021 / global 1021，原版哈希未变。菜单确认推迟至可操作累计 120 帧后完整回归通过，另两次菜单通过，已恢复菜单开发版。不能据此认定退出异常已解决。未测完整死亡复活。
- 下一步先验证带方法的状态构造器与重启，再抽取源码导入逻辑。当前无需升级 SDK。尚未迁移玩法或引入新工具。随机地图仅作可选项。

## 后续候选事项（待讨论）

1. 若继续 [0.1.0 验收](../Workflow/Release.md)，待确认正式版实体手柄 A → Y → X、从空槽正常开局，以及 Gyokuro 准备射击时玩家死亡并复活的完整流程。开发版试玩结论不能代替正式版实战。
2. 继续核对自然选敌、空库存、受击及机关目标处理。QA 已验证无目标、指定怪物、扣蜜和攻击状态，实际飞洒命中需实机判断。参见[角色操作](../Systems/PlayerSystem.md)。
3. 若继续玩法设计，先读 [通关反馈](../Notes/Playthrough.md)、[术语表](../Glossary.md) 和 [设计记录](../Design.md)。C1 赤蜜资源、C2 天气及固定地图上的随机怪物和掉落尚未实施。随机地图与房间顺序不是前置要求。用户主要用 Xbox 手柄，V03 的头顶停留是主动选择，保留手动分支。
4. [轻量版发布流程](../Workflow/Release.md#launcher) 已实现。仍待玩家安装反馈、实际续玩、跨版本升级、跨设备云同步和签名验证。

## 试玩崩溃调查

- 本次 `Build/game.log` 第 5326–5342 行，`rm_iwato01` 死亡计数输出后，`Gyokuro_Shot` 调用 `should_return_to_patrol_if_player_aim_to_me` 时找不到实例 108666。后一次死亡正常离房。
- Steam 与 TestGame 回读对比中，敌人 Step、Gyokuro 移动与射击、判定所在脚本和死亡处理源码一致。共享状态机有 Phase 1.6 玩家监视逻辑。
- 用户确认崩溃时角色刚死亡。原版 `process_player_dead` 在死亡计数前销毁 `o_dash_aim`，敌人判定直接读取 `o_player.dash_aim.target`。日志未直接标明 108666 的类型。
- 修复 `b7a94b6` 在共用判定中将失效瞄准实例视为未锁定。完整回归通过，日志记录 `QA destroyed aim check 1`。已覆盖销毁后的判定，未重现原始死亡与射击的完整时序。

## 保留事项

- 轻量版使用 RogueLauncher.exe 的“卸载 Mod”，保留存档。旧版 PowerShell 安装包和历史解压目录已清理，轻量版不会移除旧版目录。

- 战斗场景直接退出曾间歇崩溃，测试优先返回标题再退出。菜单 QA 也曾在 Script_Free 后出现一次 0xC0000005，原样重跑全套通过，原因未定。与上述死亡报错分开追踪。全部 Boss 和 Steam 云同步隔离仍未完整验证。
- 接续时核对 Git 工作区和最近提交。阶段结束、用户验收或中途暂停时更新本页，区分已验证内容和待讨论方案。具体设计与测试证据留在对应文档。
