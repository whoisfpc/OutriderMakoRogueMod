# Phase 2 后的首次 Release 测试

**0.1.0 已在本机部署，部分验收待完成。** 未公开上传。见 [安装说明](../Release/README.txt)。

## 验收清单

- [x] **打包**。从 Phase 2 的确定提交生成可交付包和安装说明。仅分发自制内容与补丁，使用玩家本机的原版资源。列明版本、依赖和不兼容版本的停止条件。排除 QA 模拟输入、调试快捷键和开发存档。
- [x] **安装前保护**。核对实际安装目录 `E:\SteamLibrary\steamapps\common\Outrider Mako`。记录原版文件与存档哈希、备份及恢复步骤。优先采用只新增文件、原版可直接启动的并存方案。若技术上需要替换原文件，先说明影响与回退方式，单独确认后再实施。
- [ ] **真实启动**。按玩家拿到发布包后的步骤安装，脱离项目目录、TestGame 和开发脚本运行。优先从 Steam 库启动，记录实际启动入口和加载路径。用同一场景对比原版和 Mod，确认 Phase 2 玩法确实生效。若只能独立启动，记录限制，不能将副本测试当作 Steam 启动通过。
- [ ] **独立游玩**。Mod 新建进度、保存、完全退出、重新启动并读档。切回原版验证原有进度仍可读取，且两个模式互不覆盖。复核原版文件、存档内容及 Steam Cloud 同步行为，列出任何变化和未验证项。
- [x] **禁用和卸载**。只撤销本次安装的改动，保留玩家的 Mod 存档。验证原版可正常启动和读取进度，检查文件差异，再验证重新安装。

## 测试记录

### 2026-12-26 · 0.1.0

- 基于 Steam Windows 1.396.3.0，玩法 ba5d6d9，死亡保护 b7a94b6，打包 28018b6，最终卸载器 50dce16。使用本机 PowerShell 7.7 和 UndertaleModTool 0.9.2.0。安装后不依赖工具或项目路径。
- 本次 Build/RogueMod-0.1.0.zip 的 SHA-256 为 5C7E9BEDCED624B317B065A1C87C3B5FFB2B85F015EEBAFF34AF0B87386DA0C2。包内 base.json 指定 28 个原版输入，installed.json 列出 29 个安装文件。除本机生成的 data.win、options.ini 和 RogueMod.txt 外，其他文件都是原版运行依赖的本地副本。Steamworks 首次启动另生成 steam_appid.txt，卸载只允许精确匹配 1072400 的文件。
- Steam 根目录为 E:\SteamLibrary\steamapps\common\Outrider Mako。原版 data.win 校验值见 Tools/Project.ps1。Mod data.win 的 SHA-256 为 D0B9DD523706C9A0D01136600E6F3112B6D331CF8E611E3CD0656C685324063C。卸载前后均核对原版 28 个文件和原版存档目录的 10 个文件，内容无变化。安装前本地备份在 Build/ReleaseBaseline/Game 和 Save。通常只需卸载，若发现原版差异，先关闭游戏、另存当前文件并核对差异，避免覆盖较新进度。
- 实测从 RogueMod\OutriderMako.exe 启动，标题有版本标记，首次存档菜单为空。卸载后只剩原版，Mod 用户目录保留。通过 Steam -applaunch 1072400 启动原版，确认槽 2 和 3 的进度摘要，未载入原版关卡。用最终 ZIP 重装后可再次独立启动。Steam 原条目未配置为启动 Mod。
- 原版目录 %LOCALAPPDATA%\OutriderMako。Steam AutoCloud 日志显示监视其中 5 个存档。没有验证跨设备同步。Mod 使用 %LOCALAPPDATA%\OutriderMakoRogueMod，限制已知成就调用，仍共享 Steam 账号。
- 经许可将刚生成的 QA 战斗存档复制到空白 Mod 槽 1，使用原版备份的设置初始化独立 ini，设为窗口化并选择槽 1。从标题成功读入，Build/ReleaseBaseline/play.log 记录 slot1 和 rm_iwato01 初始化完成。正式版进程 17028 的日志确认保存槽 1 并退出，文件从 9,495 增至 16,834 字节。新进程 8200 的 Build/ReleaseBaseline/reload.log 确认加载槽 1 并完成 rm_iwato01 初始化。重读前后该档 SHA-256 均为 A70A798B1C51B36035BE775BFDD925054E1603F41E8000611931FFF21253E9D5，原版 28 + 10 个文件仍一致。未从开场新游戏一路推进。新游戏请用空槽 0。勿将测试存档当作正常通关进度。
- 安装版 Jump、Cling、死亡保护脚本和存读档脚本回读与通过回归的开发版一致。仍需在正式版用手柄对照 A → A → Y → X 和 A → Y → X。完整回归首次菜单 QA 在已写出回执并记录 Script_Free 后以 -1073741819 退出，未见 GML 报错。失败日志保存在 Build/ReleaseBaseline/TitleExit.log。原样重跑三个场景全部通过，退出异常原因未确定。
