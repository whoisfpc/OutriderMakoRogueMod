# 开发与验收标准

## 改动流程

涉及具体关卡或 Boss 时，先按[录像索引](../Notes/VideoIndex.md#按需精查)回看与改动有关的片段，结合原版脚本核实触发条件。把新增证据和未决问题补到对应专题。

1. 在 Docs/Design.md 记录要验证的假设。先在 Reference 确认状态和事件顺序。优先新增完整 GML 或使用对象事件入口。反编译名称可能随版本变化。
2. 在 Patches 下相应的 C# 文件中注册模块。原版哈希、房间或替换目标不符时应停止，先调查版本。不要直接改编译产物。仅改目录时，比较前后各模式的 data.win 哈希。
3. 新增状态收在 global.rogue 下，注明创建、切房、死亡和重启时的行为。绘制调试面板后恢复字体、颜色、透明度和对齐方式。新增键位检查与游戏及 Steam 快捷键的冲突。
4. 数值配置写入 Config，注明类型、单位、边界和默认值。新字段先验证再应用，读取失败保留上次有效值。默认配置变更时记录已有 TestGame/rogue.json 的迁移方式。
5. 同步更新受影响的系统文档。命令或快捷键变化还要更新 README。测试前检查 git status，提交前检查暂存区内容和空白错误。

## 回归

在项目根目录关闭游戏后运行以下命令。保持 Steam 客户端运行。

```powershell
.\Tests\Regression.ps1
```

- Audit 验证原版读写一致，导出 4,519 个顶层条目。非法房间必须被拒绝，快速进房构建必须成功。
- 两个区域分别验证面板绘制、受击开关、恢复、配置热更新、房间重载和存档回读。菜单测试进入存档选择界面。自动测试覆盖 QA 槽位 1。
- Run.ps1 检查新回执、退出码及原版文件内容。Regression.ps1 最后重建菜单版并核对已有配置。每轮日志会覆盖 Build/game.log，排查时先保留失败那一轮。
- 失败时先定位构建、启动、游戏事件或退出阶段。若游戏进程未退出，先核对路径和 PID，避免误关原版。战斗场景直接退出曾出现访问冲突，保留返回标题路径。
- 输入手感、完整通关、真实键盘与手柄、云同步等单列人工验收。自动测试只对实际断言负责。

## Phase 1.5 验收记录

基线为 f6bda1d。菜单、快速进入 rm_rekishi03、两个战斗 QA 包和菜单 QA 包的 SHA-256 均与改造前一致。rm_rekishi03、rm_iwato01、rm_title 三次运行分别为 9.48、9.61、6.66 秒，均成功退出。默认菜单版已恢复。

## Phase 1.6 回归记录

Tests/Regression.ps1 通过。rm_rekishi03 检查 Idle → Jump → Landing，rm_iwato01 检查飞扑、附着、撒蜜窗口、回到附着及扣蜜。两个区域和标题测试分别耗时 9.78、9.70、6.80 秒。检查 F7/F8 绘制、F9 日志起止和三者独立关闭。QA 在玩家更新之前模拟输入计数，未强制切换状态。面键显示另行模拟，因此不覆盖真实设备映射。房间测试会更新 QA 目录下的 monitor.png，日志详见 [监视器](Monitor.md)。

## Phase 2 · C3 回归

死亡清理回归用例在 rm_iwato01 第二轮第 107、108 帧临时替换玩家瞄准引用，以 100% 概率调用 Gyokuro 使用的共用判定。检查未锁定和销毁后均返回 false，立即恢复真实引用。失败时不签发回执。此用例不模拟完整死亡动画和敌人状态切换。

rm_rekishi03 在空中按 Y 时清空 QA 锁定，要求正常落地。rm_iwato01 第一轮保留 A → A → Y，第二轮 QA 在空中 Y 的帧将附近 o_ene_kulala 放到角色前方并指定为当前目标，之后由游戏自行处理飞扑、附着和撒蜜。Tests/Room/AssertPour.ps1 校验两轮事件的顺序与总数，包括第二轮仅一次 Y、库存 9 → 8、随后 X 进入 AttackTenchu。该测试不覆盖自然选敌、实际泼溅命中范围或实体手柄手感。

## Phase 2.5A · 脚本调用与退出

Tests/ScriptProbe.gml 的函数创建一个含数值字段的结构体并返回该值加一。两个战斗 QA 在读档后用当前帧计数验证结果，菜单 QA 在存档选择对象出现后验证 41 → 42。失败不写回执。菜单 QA 等标题可操作累计 120 帧后才发确认输入，用于观察启动时序对退出的影响。所有场景仍检查进程退出码、回执时效和原版文件。此用例未覆盖带方法的构造器、完整死亡复活或长时间运行。

## Phase 2.5B · 带方法状态与重启

RogueQaState 通过 onEnter 写入种子、onStep 递增。QA 新增 4 个条目（包括两个匿名方法），合计 11,023。标题 QA 等待 120 帧仍曾在 Script_Free 后异常，现与战斗场景一致，先 game_restart() 再从标题退出。所有 QA 必须在重启后重新调用函数生成当轮 probe.txt，值为 restart|121，并保留原回执及退出码检查。

## Phase 2.5C · 动画与对象

两个战斗 Smoke 包通过 Patches/PreviewStrip.cs 在 Build 生成红绿菱形 32×16 PNG，注册 10 fps 精灵和 GUI 对象。第一轮从对象 image_index 取动画帧，在左下角绘制，并在临时表面读回中心像素。红、绿均正确才允许重进房间后的存档测试签发回执。正常构建、菜单 QA 和发布版不加载测试素材。

## 工具确认

按用户最新说明，按开发需要评估新工具。先说明用途、版本和来源并获得确认。默认用户下载安装，也可以由用户明确委托助手执行，不擅自下载或更新。

## Phase 2.5D · 迁移对照

2ba381d 与迁移后完整回归输出相同。以下是各 data.win 的 SHA-256 前 12 位，实际对照完整哈希。

| 构建 | 摘要 |
| --- | --- |
| 普通菜单 | D05B11F08139 |
| 快速进房 rm_rekishi03 | C709CDA0A121 |
| QA rm_rekishi03 | 2CF236284C85 |
| QA rm_iwato01 | A8B68D530195 |
| QA rm_title | 41DB601788A5 |

发布副本另用 Release/Package.ps1 -VerifyOnly 验证。保留 2.5B 前直接从菜单退出时的崩溃记录，重启后成功不代表该问题已解决。

## 手动资产预览

Regression.ps1 检查 -AssetTest 与 -Smoke 互斥并构建默认预览，不自动进入手动存档。手动用 .\Run.ps1 -AssetTest 验收。预览与 QA 共用 Patches/PreviewStrip.cs，手动模式只加载 Scripts/Debug/PreviewStep 和 PreviewDraw，不加载 Tests。查看左下角红绿两帧，手动操作、F6 重进房间后观察是否继续播放。日志 Asset preview: drew both frames at 4x 只证明提交两帧绘制调用，画面与手感需人工确认。

## Phase 2.6A · 共享运行器 QA

运行 `pwsh -File ./Tests/Regression.ps1 -SharedRunner` 会在普通回归之外先运行共享版标题和两个战斗场景。单项示例为 `./Run.ps1 -Smoke -SharedRunner -Room rm_iwato01`，只允许与 -Smoke 同用。共享版仅在 Build/Shared Runner 内启动，保留 QA 槽 1 和原有回执、战斗、动画、退出及哈希检查。复用固定测试副本约需 239 MiB。SharedRunner.ps1 通过 Tools/Project.ps1 逐项校验 28 个原版输入，校验不符时先检查版本和副本，不能仅修改摘要。验证细节见 Release.md。

## Phase 2.6B · 验证步骤

- `pwsh -File ./Tests/Delta/Check.ps1` 用人工生成的 FORM 样本验证插入 2 MiB 伪随机数据并复用后续 4 MiB 不变数据，检查重复构建、错误原版、错误补丁摘要、错误结果摘要、截断、拒绝覆盖和临时文件清理。
- `pwsh -File ./Tests/Regression.ps1 -SharedRunner` 先通过 OMD1 还原三个共享 QA 场景并实际运行，再运行原有三场景，最后恢复菜单。QA 仍只用槽 1。
- 可选对照在共享回归后运行 Check.ps1，传 -WindowsDelta 运行耗时较久的系统对照。可额外传 -ReleaseData 指向 Package.ps1 -Delta 在 Delta 目录上一级生成的 reference.win。完整副本仅作本机测试，禁止分发。

## Phase 2.6C · 生成与检查启动器

使用本机 .NET 10 SDK 10.0.405。经用户授权从微软 NuGet 取得 Microsoft.NETCore.App.Runtime.win-x64、Microsoft.WindowsDesktop.App.Runtime.win-x64、Microsoft.NET.ILLink.Tasks 三个 10.0.16 nupkg，已核验签名。放入 Build/LauncherFeed，构建只从该目录还原至 Build/LauncherPackages。更换或补充依赖需先确认。

关闭游戏后执行 `pwsh -File ./Release/Package.ps1`。记下输出的 Build/<GUID> 路径，用 `pwsh -File ./Tests/Launcher/Check.ps1 -Work '该路径'` 在新建的嵌套副本验证。可用 `./Release/BuildLauncher.ps1 -Work '该路径'` 仅重建启动器。界面截图在该路径的 launcher.png。测试覆盖多库定位、安装、两种启动参数、模拟旧版本升级、文件冲突、原版变更和卸载，不实际启动正式游戏。另跑差分测试和共享回归。

发布参数统一在 Release/Release.json。Version 用于游戏标题、启动器界面、项目版本、ZIP 名及玩家说明。GameVersion 是受支持的 Steam 版本，Originals 是逐文件摘要。Runtime 指定本地发布包版本。Previous 仅录入已确认可升级的旧版轻量数据摘要。更新时先审核正式版的脚本和资源，再复核 Target 和 Delta，禁止从未知外部清单自动接受新哈希。

## Phase 2.6D · 真实布局回归

工作目录必须在游戏目录之外。Tests/Launcher/Check.ps1 使用独立临时目录，验证游戏子目录布局被拒绝、首次启动前可卸载、外部目录冲突时拒绝启动、已识别目录卸载清理。修改运行器布局后需按 Release.md 在项目副本验证实际标题，单纯核对启动参数不能发现流式音频路径错误。真实部署仅限单独授权的范围。

## Phase 2.6E · 玩家 ZIP

关闭游戏后，`-VerifyOnly` 只编译并回读正式数据，`-Delta` 额外验证补丁及还原结果，不带参数完成全流程。保留 `-Launcher` 作为完整打包的兼容参数。每次都使用独立 Build/<GUID>，不会写入 Steam。正式数据与补丁哈希不匹配时停在对应阶段，在输出目录核对差异，不跳过检查。

`./Release/Package.ps1` 通过 Release/PlayerZip.ps1 在本轮 Build/<GUID> 下生成 OutriderMako-RogueMod-0.1.0-win-x64.zip。只收录指定的 EXE、PlayerGuide.txt（包内 README.txt）和本地运行时包自带的三份许可及告知文档，逐项回读并核对 SHA-256。对已验收的 EXE 可用 `./Release/PlayerZip.ps1 -LauncherDir ./Build/Release26D -OutputDir <已存在的空目录>` 另行打包。不会覆盖已有同名 ZIP。重建 EXE 后须重新验收。

## Phase 2.7 · 进房与教学

Tools/Compiler.ps1 在读取 dotnet build 管道期间按 UTF-8 解码，finally 恢复调用者的控制台输出编码。验证时可在单独的 PowerShell 7.6+ 会话设为代码页 936，再运行构建检查中文及返回后的编码。

普通回归新增 rm_test、rm_tuto00 和 rm_tuto04。Tests/Room/Practice.gml 检查目标房、玩家、HUD、可操作状态和对应敌人或教学对象，独立回执后重启。第 4 课在 QA 目录保存 practice.png，模拟起跳、指定训练敌人和交互输入，检查提示未换行和两项初始为空。验证飞扑撒蜜只勾第二项，同一目标上再手动撒蜜两项均已勾选，调用教程 init 清空后再手动撒蜜只勾第一项。每次消耗一份赤蜜，天诛攻击始终未勾选。截图 practice-quick.png 和 practice-manual.png 仅保留在 QA 目录。共享回归也检查第 4 课及教学音乐。原有战斗、存读档与菜单检查仍独立执行。

第 4 课 QA 先临时清空赤蜜，起跳并指定训练敌人按交互，检查库存仍为零、未进入飞扑或撒蜜、两项未勾选、原版消息列表恰有一条文本 2035。截图 practice-empty.png 留在 QA 目录。恢复库存后继续两种撒蜜的独立判定测试。
