# Outrider Mako Rogue Mod

**[项目文档目录](Docs/README.md)** · [本地怪物图鉴](Docs/Atlas/Bestiary.html) · [敌人分布与图片说明](Docs/Atlas/Enemies.md) · [道具与机制](Docs/Atlas/Items.md)

**[项目路线图](Docs/Roadmap.md)** · 查看当前阶段、后续计划和已完成节点。

Phase 2.8 · [游戏资料库与录像索引](Docs/Notes/VideoIndex.md) · [本地录像目录](LocalMedia/FullGame/)

## 本地发布版 0.1.0

推荐使用 [轻量版启动器](Docs/Workflow/Release.md#launcher)。将 `OutriderMako-RogueMod-0.1.0-win-x64.zip` 完整解压到游戏目录之外，打开 RogueLauncher.exe，核对 Steam 目录，安装后点击“启动 Mod”。标题左下角显示 ROGUE MOD 0.1.0。Steam 库原条目仍启动原版。若之前用过旧版，两种 Mod 入口共用 `%LOCALAPPDATA%\OutriderMakoRogueMod`，请保留备份。

维护者执行 `./Release/Package.ps1` 生成 Windows x64 玩家 ZIP。仅取本次输出的 win-x64.zip，勿打包本机游戏目录或测试副本。版本及校验清单见 [Release.json](Release/Release.json)。

[开发进度与下次接续](Docs/Progress.md)

结束本轮开发时，在本项目的 Codex 聊天中发送 **阶段交接** 或 `$mako-handoff`。也可附上下一会话的重点，例如“阶段交接，下次先讨论固定地图的怪物配置”。[交接流程](.agents/skills/mako-handoff/SKILL.md) 会更新项目记录、保留聊天并给出下一会话提示词。

[游戏术语与脚本索引](Docs/Glossary.md) · [通关反馈与改造方向](Docs/Notes/Playthrough.md) · [画面取证索引](Docs/Notes/VisualChecks.md)

## Phase 2.7 · 开发版教学

运行 `.\Run.ps1 -Room rm_tuto04` 直达「赤蜜的基础」。飞扑撒蜜提示使用当前设备的按键图标。默认 Xbox 按 A → A 飞扑后再按 Y 完成“手动撒赤蜜”，按 A 跳起、空中锁定后按 Y 完成“飞扑撒蜜”。两项分别勾选，X 发动的天诛攻击另计。锁定有效敌人后若赤蜜用尽，空中按 Y 会提示“没有赤蜜”并保持跳跃。现有 0.1.0 玩家包不含这条教学提示。

## Phase 2 · C3 快捷撒蜜试玩

用 `.\Run.ps1 -Room rm_iwato01` 启动，找一只可附着的普通怪物。默认 Xbox 手柄按 A 起跳，**空中锁定怪物后点按 Y**，等真子自动飞扑并完成撒蜜，再按 X 攻击。建议松开方向摇杆再按 X，避免原版转向下个目标。Y 对应交互键，改键后跟随游戏绑定。

原版 A → A 后可继续停留，空中 X 攻击也保留。桩子等场景目标请用手动路线。详见 [角色操作](Docs/Systems/PlayerSystem.md)。

[项目架构](Docs/Architecture.md) · [设计思路与决策](Docs/Design.md) · [开发与验收标准](Docs/Workflow/Development.md) · [原版代码入口](Docs/Systems/GameArchitecture.md) · [协作约定](AGENTS.md)

开发需要 .NET 10 SDK（本机 10.0.405）。修改 C# 后请使用新的 PowerShell 进程。使用本机 PowerShell 7.7、Steam 客户端和 ThirdPartyTools 下的 UndertaleModTool 0.9.2.0。先关闭原版和测试版游戏，在项目根目录执行命令。

```powershell
# 构建并打开正常标题菜单
.\Run.ps1

# 直接进入开发测试房间
.\Run.ps1 -Room rm_rekishi03
.\Run.ps1 -Room rm_iwato01

# 教学入口、赤蜜第 4 课、原版测试房
.\Run.ps1 -Room rm_tuto00
.\Run.ps1 -Room rm_tuto04
.\Run.ps1 -Room rm_test

# 手动预览资产，默认 rm_iwato01，也可指定 -Room rm_rekishi03
.\Run.ps1 -AssetTest

# 只构建，不启动。可省略 -Audit 跳过往返校验和反编译导出
.\Build.ps1 -Audit
```

Run.ps1 等待游戏退出，并比较 Steam 原版 data.win 与原版存档目录内文件的内容哈希。运行日志位于 Build/game.log。每次构建都会更新 TestGame 下的测试包。直接双击 exe 会使用上次构建的模式，建议始终用脚本启动。

### 手动预览资产

`-AssetTest` 在可见窗口运行，左下角显示四倍放大的红绿菱形（两帧，10 fps）。可自由操作，不模拟输入、不自动退出，不能与 `-Smoke` 同用。使用独立的 OutriderMakoRoguePreview 存档目录。退出后重新运行不带此参数的 Run.ps1 即恢复普通构建。

### 操作

[战斗监视器验收指南](Docs/Workflow/Monitor.md) · 新增功能默认关闭，使用键盘控制监视器，手柄按原设置游玩。

| 快捷键 | 行为 |
| --- | --- |
| F1 | 显示或隐藏英文调试面板，显示房间名、无敌状态、冲刺倍率和消息 |
| F2 | 切换玩家免伤，影响常规受击判定，剧情或地形强制死亡另计 |
| F3 | 回满 HP 和 POW |
| F5 | 从 TestGame/rogue.json 读取配置，面板显示是否成功 |
| F6 | 快速进房模式下重新加载当前房间，返回开发出生点，保留局内进度。载具或缺少出生点时禁用 |
| F7 | 玩家状态、动作帧数、生命、能量、赤蜜和附着条件 |
| F8 | Xbox 面键、最近四次输入和五个动作的历史 |
| F9 | 开关事件日志。通过 Run.ps1 退出后导出到 Build/Logs |

F2、F3、F6 仅在可操作且未暂停、未切换场景时生效。配置文件首次构建时从 Config/rogue.json 复制，后续构建保留修改。用 UTF-8 保存以下内容，按 F5 后从下一次冲刺开始生效。dash_multiplier 范围为 0.5 到 2，默认 1。无效值保留上次生效的倍率。

```json
{"dash_multiplier":1.25}
```

### 隔离和限制

- 在 %LOCALAPPDATA% 下，原版使用 OutriderMako，菜单版使用 OutriderMakoRogue，快速进房版使用 OutriderMakoRogueQuick，自动测试使用 OutriderMakoRogueQA。自动测试会覆盖 QA 槽位 1。Steamworks 仍处于连接状态，已移除找到的成就写入调用，未验证账号与云同步完全隔离。
- 快速模式复用 scr_dev_setup、任务 1 及原版开发预设装备。九个主区域的编号房和 _boss 房使用区域最后一单。rm_test 和 rm_tuto00～rm_tuto10 使用开场订单 0。均须有 oDev_start_loc。脚本会拒绝不存在或格式不符的房间。剧情、载具和 Boss 的特殊前置条件尚未逐房验证。
- 由 C# 构建库调用 UndertaleModLib，按原始 data.win 哈希限定版本。修改 Scripts 下的 GML 后重新构建。保留脚本数量检查，新增函数需重新测试退出稳定性。

### 自动验证

运行 `.\Tests\Regression.ps1` 执行完整回归并恢复菜单版。单项检查可使用以下命令。

```powershell
.\Run.ps1 -Smoke -Room rm_title
.\Run.ps1 -Smoke
.\Run.ps1 -Smoke -Room rm_iwato01
```

标题测试向菜单传入确认输入，检查存档选择对象。房间测试默认进入 rm_rekishi03，执行面板绘制、免伤、HP 与 POW 恢复、QA 配置热读取和越界值回退、重进房间、保存与读取。读取前会改变内存里的重生坐标，确认读取后坐标还原。测试完成后回到标题再退出。未覆盖真实键盘输入、完整剧情流程或跨进程续玩。

战斗场景直接退出时曾在 Script_Free 附近间歇出现 0xC0000005。战斗 QA 改用 game_restart() 返回标题后退出。菜单 QA 也曾在写出回执后退出异常，原样重跑通过。手动游戏建议先返回标题再退出。脚本会如实报告非零退出码。正式版跨进程读档的实测记录见 [Release](Docs/Workflow/Release.md#测试记录)。

### 共享运行器实验

关闭游戏后执行 `pwsh -File ./Tests/Regression.ps1 -SharedRunner`，额外验证项目副本能否用原版程序和资源加载另一个 .win。仅使用 QA 槽 1，不更新玩家安装包或 Steam 安装。见 [Phase 2.6A 结果](Docs/Workflow/Release.md)。

### 维护者差分实验

`pwsh -File ./Release/Package.ps1 -Delta` 只生成并回读验证差分补丁。省略参数可生成 Windows x64 自包含图形启动器，内置 OMD1 补丁。真实安装及离线沙盒验证见 2.6D，尚未公开发布。详见 [发布验证](Docs/Workflow/Release.md)。
