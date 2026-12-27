# Phase 2 后的首次 Release 测试

**旧版 ZIP 0.1.0 已在本机部署。新版 [图形启动器](#launcher) 已在本机 Steam 实测并保留安装。** 未公开上传。见 [安装说明](../Release/README.txt)。

## 验收清单

- [x] **打包**。从 Phase 2 的确定提交生成可交付包和安装说明。仅分发自制内容与补丁，使用玩家本机的原版资源。列明版本、依赖和不兼容版本的停止条件。排除 QA 模拟输入、调试快捷键和开发存档。
- [x] **安装前保护**。核对实际安装目录 `E:\SteamLibrary\steamapps\common\Outrider Mako`。记录原版文件与存档哈希、备份及恢复步骤。优先采用只新增文件、原版可直接启动的并存方案。若技术上需要替换原文件，先说明影响与回退方式，单独确认后再实施。
- [ ] **真实启动**。按玩家拿到发布包后的步骤安装，脱离项目目录、TestGame 和开发脚本运行。优先从 Steam 库启动，记录实际启动入口和加载路径。用同一场景对比原版和 Mod，确认 Phase 2 玩法确实生效。若只能独立启动，记录限制，不能将副本测试当作 Steam 启动通过。
- [ ] **独立游玩**。Mod 新建进度、保存、完全退出、重新启动并读档。切回原版验证原有进度仍可读取，且两个模式互不覆盖。复核原版文件、存档内容及 Steam Cloud 同步行为，列出任何变化和未验证项。
- [x] **禁用和卸载**。只撤销本次安装的改动，保留玩家的 Mod 存档。验证原版可正常启动和读取进度，检查文件差异，再验证重新安装。

## 后续发布优化计划

用户已亲测 0.1.0 安装和卸载可行，但当前方案不适合普通玩家。安装和卸载都依赖 PowerShell 7.6+，安装还需要指定 UndertaleModTool 目录。虽然 ZIP 只有约 10 KB，安装后仍会复制 26 个原版文件，另生成完整 data.win 和 options.ini。以下是后续目标与候选方案，本轮未引入依赖或决定迁移。

### 玩家验收目标

- 在只装有 Steam 和游戏的 Windows 环境下，解压或双击即可安装、启动及卸载，无需命令行、PowerShell 7.6 或单独安装 UndertaleModTool。维护者仍可用现有工具构建。
- Steam 原条目保持原版。另一个入口启动 Mod，按需加载自制脚本、补丁、配置及新增资产。共用原版程序和资源，不在 Mod 目录常驻另一套游戏。记录额外运行组件、缓存路径和首次启动后实际磁盘占用，避免把整份副本移到别处。
- 沿用 OutriderMakoRogueMod 存档，旧版 Mod 进度可续玩。原版存档、成就写入限制、版本校验和卸载保档要求不变。游戏更新不匹配或加载失败时应提示并停止，防止误用原版存档。

### 候选方案初查

| 方案 | 可借鉴部分 | 尚需验证 |
| --- | --- | --- |
| [GMSL](https://github.com/GMSLoader/gmsl) | GameMaker Studio 2 运行时加载器，在游戏根目录放置 version.dll，通过 gmsl/mods 加载 C# 程序集，运行时处理游戏数据 | 优先研究。默认布局可能影响 Steam 原版启动。验证能否只在 Mod 入口生效、在首次文件访问前隔离存档、复用 Jump 和 Cling 的 GML 修改。核对 Windows 运行依赖、发布包及 GPL-3.0 分发要求 |
| [G3M](https://github.com/y114git/G3M) | 桌面管理器，支持自定义游戏、配置切换、Steam 启动及 .g3mpatch / .xdelta 补丁 | 可选分发渠道和界面参考。《先驱者真子》未列为内置支持游戏。需实测自定义游戏是否改写原文件、如何恢复和隔离存档。引入单独管理器也会增加玩家操作 |
| 独立启动器与预生成差分补丁 | 开发端继续用现有工具，玩家端只处理本机对应版本的差分 | 若加载器无法保持双入口，评估原版运行器能否直接复用外部资源并加载单独数据。若必须生成完整缓存，列明空间与清理成本，另行讨论 |

### 下次验证顺序

1. 先核对候选版本、来源、许可与依赖，任何下载均先征得用户同意并由用户下载。只在项目副本针对 Windows x64、运行时 2023.11.1.160、字节码 17 验证。
2. 先做标题标记与存档路径验证。原版启动应不加载 Mod，Mod 启动应不被 Steam 重定向，首次写入即进入隔离目录。任一失败先解决启动与存档问题，再考虑迁移玩法。
3. 复用 A → Y → X、死亡保护及读写档回归，验证加载器能否支持后续新增资产。比较玩家操作步骤、安装体积、启动耗时、版本不匹配和卸载恢复结果，再决定方案。

## 测试记录

### 2026-12-26 · 0.1.0

- 基于 Steam Windows 1.396.3.0，玩法 ba5d6d9，死亡保护 b7a94b6，打包 28018b6，最终卸载器 50dce16。使用本机 PowerShell 7.7 和 UndertaleModTool 0.9.2.0。安装后不依赖工具或项目路径。
- 本次 Build/RogueMod-0.1.0.zip 的 SHA-256 为 5C7E9BEDCED624B317B065A1C87C3B5FFB2B85F015EEBAFF34AF0B87386DA0C2。包内 base.json 指定 28 个原版输入，installed.json 列出 29 个安装文件。除本机生成的 data.win、options.ini 和 RogueMod.txt 外，其他文件都是原版运行依赖的本地副本。Steamworks 首次启动另生成 steam_appid.txt，卸载只允许精确匹配 1072400 的文件。
- Steam 根目录为 E:\SteamLibrary\steamapps\common\Outrider Mako。原版 data.win 校验值见 Tools/Project.ps1。Mod data.win 的 SHA-256 为 D0B9DD523706C9A0D01136600E6F3112B6D331CF8E611E3CD0656C685324063C。卸载前后均核对原版 28 个文件和原版存档目录的 10 个文件，内容无变化。安装前本地备份在 Build/ReleaseBaseline/Game 和 Save。通常只需卸载，若发现原版差异，先关闭游戏、另存当前文件并核对差异，避免覆盖较新进度。
- 实测从 RogueMod\OutriderMako.exe 启动，标题有版本标记，首次存档菜单为空。卸载后只剩原版，Mod 用户目录保留。通过 Steam -applaunch 1072400 启动原版，确认槽 2 和 3 的进度摘要，未载入原版关卡。用最终 ZIP 重装后可再次独立启动。Steam 原条目未配置为启动 Mod。
- 原版目录 %LOCALAPPDATA%\OutriderMako。Steam AutoCloud 日志显示监视其中 5 个存档。没有验证跨设备同步。Mod 使用 %LOCALAPPDATA%\OutriderMakoRogueMod，限制已知成就调用，仍共享 Steam 账号。
- 经许可将刚生成的 QA 战斗存档复制到空白 Mod 槽 1，使用原版备份的设置初始化独立 ini，设为窗口化并选择槽 1。从标题成功读入，Build/ReleaseBaseline/play.log 记录 slot1 和 rm_iwato01 初始化完成。正式版进程 17028 的日志确认保存槽 1 并退出，文件从 9,495 增至 16,834 字节。新进程 8200 的 Build/ReleaseBaseline/reload.log 确认加载槽 1 并完成 rm_iwato01 初始化。重读前后该档 SHA-256 均为 A70A798B1C51B36035BE775BFDD925054E1603F41E8000611931FFF21253E9D5，原版 28 + 10 个文件仍一致。未从开场新游戏一路推进。新游戏请用空槽 0。勿将测试存档当作正常通关进度。
- 安装版 Jump、Cling、死亡保护脚本和存读档脚本回读与通过回归的开发版一致。仍需在正式版用手柄对照 A → A → Y → X 和 A → Y → X。完整回归首次菜单 QA 在已写出回执并记录 Script_Free 后以 -1073741819 退出，未见 GML 报错。失败日志保存在 Build/ReleaseBaseline/TitleExit.log。原样重跑三个场景全部通过，退出异常原因未确定。

## Phase 2.5D · 维护者构建

维护者使用 .NET 10 SDK。新打包流程将项目编译的 RogueCompiler.dll 放入包内 Tools，玩家端仍需原有 PowerShell 和 UMT，无需 SDK。运行 `pwsh -File ./Release/Package.ps1 -VerifyOnly` 在 Build 独立副本试装、卸载，并对照已验证的 0.1.0 data.win 哈希，不覆盖现有 ZIP，不部署到 Steam。旧版 ZIP 及其安装记录保持不变。

## Phase 2.6A · 共享原版程序和资源（仅项目副本）

Windows x64、Steam 1.396.3.0、运行时 2023.11.1.160、字节码 17。验证入口是 `pwsh -File ./Tests/Regression.ps1 -SharedRunner`。运行器参数采用本机实测结果，不假定其他游戏版本行为相同。

- Build/Shared Runner/Game 内 28 个文件来自原版，先核对文件名和哈希，保留原版 data.win、options.ini（debug=Auto）及 DLL。新增同目录 Rogue QA.win，保留数据内嵌 Steamworks debug=Enabled、成就写入限制和隔离名称。调用同一份 OutriderMako.exe，以 -game 指定该文件的绝对路径。游戏报告 working_directory 是 Game。
- 进程工作目录设为同级 Launcher，内含与原版 App ID 对应的 7 字节 steam_appid.txt。预实验确认工作目录设为 Game 时 Steamworks 在 Game 生成该文件，改为独立目录后文件位于 Launcher。验证布局未测试省略 App ID 文件时的原版 Auto 行为。
- 标题和两个战斗房间均运行成功。控制台日志显示 Steam 可用，首次进入 o_sys 和重启时的 game_save_id 均指向 OutriderMakoRogueQA，版本文件和回执时间有效。两张 CSV 对应数组长度 1292 和 1206，两音频组报告已加载，标题与战斗曲目报告播放中。未通过听音验证。运行前后核对副本和真实安装、原版及正式版存档内容哈希。
- 失败布局：单独将 .win 放在资源目录之外，分别尝试指定 -dir 和不指定，两次均返回 -1073741819，未产生当轮日志或新回执。这两次预实验保留 debug=Enabled 的外部配置，省略默认 data.win，不能推断所有外置方案都失败。共享目录测试首次只记录到标题曲目，因标记只允许记录一次，改为跟踪当前曲目切换后通过。
- 0.1.0 现有安装额外占用 151,156,733 字节。按旧版 Mod 数据 99,372,532 字节估算，复用原版程序及资源可省约 49.4 MiB（约 34%）。仍需一份完整 Mod 数据，未计启动器、清单、补丁及安装临时空间。QA 的 Game 目录是测试用原版副本，不是玩家安装目录结构中的第二份游戏。

尚未在真实安装中新增文件、设置 Steam 启动参数或验证无参数原版入口。下一步可将差分还原目标定为与 data.win 并列且不重名的文件，启动器使用独立工作目录。未来部署需确认 Steam 更新、版本不符时拒绝启动、卸载只删除自有文件、正式版存档兼容和双入口实测。

## Phase 2.6B · 差分补丁实验

**选型结论**。2.6C 仅保留 OMD1 + Brotli。xdelta 仅作历史对照。OMD1 的代价是项目负责维护格式、解码器和旧版本兼容；它不能用 G3M 直接打开。.xdelta 能由 G3MTool 处理，本轮未测试 G3M 图形界面、Mod 合并或管理器的实际部署行为。现有 0.1.0 ZIP 约 10 KB，依靠用户本机的 UMT 重新编译。下表的二进制差分更大，但可把编译工作全部留在开发端。

| Windows x64 本机样本 | 0.1.0 字节 | 战斗 QA 字节 | 0.1.0 生成 / 还原 |
| --- | ---: | ---: | ---: |
| OMD1，按数据段对齐、4 KiB 块残差、Brotli | 133953 | 411197 | 392 / 409 ms |
| G3MTool 调用 xdelta3 -9 -A | 421838 | 535401 | 1708 / 267 ms |
| Windows MSDelta，RAW | 327035 | 446189 | 99105 / 117 ms |

原版 99,370,996 字节，正式版 99,372,532 字节。战斗样本为 rm_iwato01 共享 QA，含两帧图、对象、监视器及测试脚本，目标哈希前缀 53C94B5ED3F0。表中每次均比对原版和目标哈希。时间为单机单轮观察，OMD 与 G3MTool 包含命令行启动，MSDelta 为进程内调用；OMD 还原计时包含完整性检查，另两者的独立 SHA-256 检查在计时外。系统 MSDelta 默认大小限制拒绝该样本，测试仅对已知副本使用 SDK 的大文件标志。固定位置逐字节相减再压缩的早期对照约 84.8 MB，无法有效处理大块资源移位。

**生成**。在干净提交执行 `pwsh -File ./Release/Package.ps1 -Delta`，先在 Build 的副本生成并核对正式版，然后生成、还原、比对补丁并试卸载。命令输出 Build 下本轮独立的 Delta 目录，内含 .omd 和 manifest.json。流程不需要 G3M，不替换现有 ZIP。新版本需要重新确定正式版目标哈希。玩家端打包见下节。

**来源与兼容性**。本轮用用户提供的 G3M Windows x64 3.4.8 单文件内置的 [G3MTool](https://github.com/y114git/G3MTool) 1.3.10 和 xdelta3 3.1.0。按本机命令实测，默认 xpatch create 会把完整路径放进应用头。改用 execute xdelta -- -e -9 -A -s，检查 VCDIFF 文件头无应用头，再通过 xpatch apply 核验。仅使用工具生成数据，未打包第三方程序。补丁文件本身不指定启动方式，若交给第三方管理器，必须另验原版隔离和存档路径。

**限制**。两种差分均须读取完全一致的原版，仍需约 94.8 MiB 的还原文件。清单 SHA-256 仅用于核对内容；未来启动器应从可信发布信息取得期望摘要，不能把可同时替换的清单当成身份验证。暂未做签名、升级或真实安装。

<a id="launcher"></a>

## Phase 2.6C/D · Windows x64 单文件启动器

**适用版本** 使用 2.6D 修正版，停用 2.6C 候选。玩家包 `OutriderMako-RogueMod-0.1.0-win-x64.zip` 含单文件启动器、中文 README.txt 和 Licenses。完整解压到游戏目录外再启动。EXE 约 49.4 MiB。内含 .NET 10 Windows 桌面运行时、28 个原版文件的摘要和 133953 字节的 OMD1。无需玩家安装 .NET、PowerShell、UMT 或 G3M。禁止分发同级测试目录、游戏数据和开发工具。

1. 关闭游戏，登录 Steam。双击启动器，核对自动识别的游戏目录，必要时手选包含 OutriderMako.exe 的文件夹。启动器自身建议放在游戏外。
2. “安装 Mod”只支持已验证的 Steam 1.396.3.0。在游戏目录新增 `OutriderMakoRogue.win`（99,372,532 字节）。首次启动 Mod 会在 `%LOCALAPPDATA%\OutriderMakoRogueLauncher-<路径摘要>\` 写入 7 字节的 steam_appid.txt。本机仅打开和关闭窗口时未观察到指定 .NET 解压目录中生成文件，实际总占用仍需计入启动器及可能产生的缓存，不能把资源复用的节省量直接当成净节省。
3. “启动 Mod”使用原版程序加载额外数据。存档仍用 `%LOCALAPPDATA%\OutriderMakoRogueMod`，与旧版 0.1.0 共用。Steamworks 联网，测试版限制成就写入。启动器仅确认发出启动请求，游戏内读档和 Steam Cloud 行为待实测。“启动原版”调用 Steam 的 1072400 条目，沿用用户的 Steam 启动参数。
4. 后续更新用新版本启动器识别旧数据摘要，再由原版重建并替换。没有在线更新服务。首版没有实际前序轻量版，仅用模拟旧版本验证。旧 ZIP 安装的 `RogueMod/` 原样保留，须按旧说明单独管理。
5. “卸载 Mod”只处理摘要已知的轻量版及对应 App ID 文件，保留存档。原版更新导致校验失败时仍可卸载已识别的 Mod。文件冲突、安装中断或目录混有额外文件时，先备份并检查，切勿删除原版 data.win。

### 2026-12-27 · 2.6D 真实安装记录

- **修复** 2.6C 在真实 Steam 目录首次启动出现 Code Error。项目副本复现，运行器在游戏子目录 RogueLauncher 查找 bgm_ui_book.ogg。加 -dir 仍报错；将工作目录移到游戏外可进入主循环。直接用游戏根目录并设置 SteamAppId 和 SteamGameId 仍生成 steam_appid.txt。已用旧候选卸载其两个新增文件，随后测试修正版。
- **双入口** 实际使用修正版单文件的按钮完成安装、启动 Mod、启动原版、卸载、重装及再次启动 Mod。两次 Mod 进程均为原版 OutriderMako.exe 加 -game 和完整的 OutriderMakoRogue.win 路径。Steam 原版进程无此参数。三个进程均进入标题，退出码 0。重装后左下角显示 ROGUE MOD 0.1.0。仅在本机 Build/Acceptance26D 保留 D01 ModTitle.png（报错）、D02 SteamOriginal.png（全屏标题局部）和 D03 ReinstalledMod.png（重装后标题）。
- **内容保护** 安装前逐文件备份原版和正式 Mod 用户目录至 Build/Acceptance26D 下的同名子目录。卸载后回到 71 个文件，含原版 28、旧版安装 30、原版用户文件 10、正式 Mod 用户文件 3。重装及回归后游戏与用户目录共 72 个文件，原有 71 个 SHA-256 均未变，新增数据与旧版 Mod 的 data.win 完全一致。另核对工作目录 App ID，已验证卸载时清理。未进入任何正式槽位。Steam 日志在原版启动时监视 5 个原版 .dat，未验证跨设备同步或 Mod 云存档。
- **干净环境** Windows 沙盒关闭网络，未检测到标准位置的 .NET 10 核心及桌面运行时。仅映射只读 EXE、测试脚本、28 个原版文件和独立的结果目录。沙盒内用临时 Steam 注册表和 ACF 模拟游戏定位，单文件启动、安装哈希、卸载和正常退出通过。结果在 Clean/Result/report.txt。未在沙盒内安装 Steam 或运行游戏。
- **占用** 本机 Build/Release26D/RogueLauncher.exe 为 51,830,087 字节，SHA-256 为 5E9E81C07C8A22E906FD6555854CBDB6855C03625EF7E2BB2935F6A065F8AA46。加数据和 App ID 共 151,202,626 字节，较旧安装目录 151,156,733 字节多 45,893 字节，未计文件系统开销、可能的运行时缓存和旧 ZIP。主要改进是玩家无需自行装工具，游戏目录减少重复文件。此次保留了旧安装，未回收其空间。
- **边界** 尚未通过轻量版实际读写正式进度、实测跨版本升级、验证启动后错误的自动识别或签名。游戏内错误仍可能由运行器弹出。已附运行时包自带的许可及第三方告知，公开发布前仍需确认可信分发。
