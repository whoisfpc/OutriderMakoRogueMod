# 项目架构

## 数据流

Run.ps1 记录原版文件哈希，调用 Build.ps1，启动 TestGame 中的程序，退出后复核原版。直接执行 Build.ps1 只构建。两个入口可以从任意工作目录调用。

1. Tools/Project.ps1 管理 Steam 路径，从 Release/Release.json 读取受支持的原版 SHA-256。Tools/GameData.ps1 封装 UndertaleModLib 读写与反编译。
2. Build.ps1 读取原版到内存。-Audit 额外验证无修改往返哈希，并把顶层条目导出到 Reference。正式构建不依赖导出结果。
3. Tools/Compiler.ps1 编译项目 C# 库。Patches/Room.cs 只验证房间并提供房间名与订单，Patches/Development.cs 和 Gameplay.cs 按下表职责向同一个 CodeImportGroup 注册修改。一次 Import 后写入 Build/rogue.win，重新读取并检查脚本数、隔离配置、菜单、初始化和成就调用。
4. 检查通过后更新 TestGame/data.win 与运行依赖。仅当本地 rogue.json 不存在时从 Config/rogue.json 初始化。每次构建覆盖前一次模式，不可并行运行。
5. Run.ps1 的 -Smoke 路径检查回执、目录、保存时间及退出码。QA 逻辑与正常玩法共用调试事件，只有自动测试构建拼接 Tests 下的 GML。

| 补丁 | 原版入口与职责 |
| --- | --- |
| Room | 检查房间、区域订单、开发出生点，调整 scr_dev_setup，返回目标房间或 -1 |
| Core | 设置两个游戏名称字段，在 o_sys Create 末尾初始化 global.rogue |
| Debug | 在标题 Step 之前安排快速进房，在消息管理器 Step 和 Draw GUI 末尾接入快捷键与显示，扩展 Condition 和临时免伤结束时的受击判断 |
| Player | Jump 处理空中交互，Cling 判断到达目标并执行一次撒蜜。仅开发构建额外调整 Dash 速度倍率 |
| Fixes | 在 update_v2_functions 的敌人瞄准判定中处理死亡时失效的飞扑瞄准实例 |
| Steam | 为测试副本启用内嵌调试配置，移除已知成就写入调用 |
| Monitor | o_time Begin Step 读取按钮，StateMachine.change_state 记录玩家转换，o_player Step 末尾采样资源及目标。Core 负责初始化，Debug 负责 GUI 拼接 |

## 模块边界

发布构建由 Release/Package.ps1 校验原版输入，在独立副本上调用 Patches/Release.cs 的 BuildRelease。它使用与开发构建相同的 Gameplay() 处理玩家、死亡保护和成就限制，设置独立存档及标题。写入 release.win 后重新读取并校验脚本、初始化顺序、存档名称、Steamworks 选项及调试逻辑隔离。通过目标摘要校验后才生成 OMD1、验证还原、编译启动器和打包。原版 options.ini 不改动。细节见 [Release](Workflow/Release.md)。

Scripts/Core 管理初始化与配置加载，Scripts/Debug 管理标题、输入和面板。脚本片段共享所在事件的作用域。Init 中的 __ROOM__ 和 __TEST__ 由 Core 替换，Step 中的 __RELOAD__ 由 Debug 拼入。Tests/Room 和 Tests/Save 依赖该 Step 内的 _r 及其阶段计数。

新系统有实际逻辑后再建立 Scripts/Combat、Scripts/Enemies、Scripts/Rogue 或 Assets 等目录。小型单行改动可留在对应补丁，复杂行为拆成 GML。涉及同一事件的修改由一个补丁负责组合并注明顺序。

## 关键取舍

PowerShell 编排构建、测试与发布，C# 处理 GML 导入和原版接入，玩法仍用 GML。每次从已校验的原版重新构建，防止多次注入。独立目录减少测试污染，但仍需检查 Steam 重定向和退出状态。历史验证见 [Phase 0](History/Phase0.md)。

## Phase 2.5A · 独立 GML 脚本验证（历史）

仅 -Smoke 构建用 CodeImportGroup.QueueReplace 注册 Tests/ScriptProbe.gml，使用独立全局脚本名。自动创建仅在登记该脚本时开启。回读逐项核对原版 11,019 个脚本名称与顺序，QA 只允许额外的 RogueQaState 和 rogue_qa_probe 两项，并检查其全局初始化入口只在 QA 出现。菜单与战斗分别从不同事件调用新增函数。现有构建直接加载本机 UndertaleModLib 0.9.2.0，无需 dotnet SDK。独立 C# 工具尚未实施。

## Phase 2.5B · 源码导入

开发构建使用 .NET 10 SDK 编译 Tools/Compiler（本机 10.0.405），引用已有 UMT 0.9.2.0 的两个程序集，输出仅放 Build/Compiler。Module.AddScript 读取完整 GML 文件，显式登记函数和匿名方法的预期顺序。Module.Verify 对回读结果检查全部脚本和全局初始化入口。Tests/Modules.cs 只在 -Smoke 注册测试模块。开发构建读取 Build/Compiler/sdk 中的 DLL 字节并从该程序集创建模块，避免交互式 PowerShell 锁住构建文件或复用旧类型。

## Phase 2.5C · 图像与对象

Module.AddStrip 将等宽横排 PNG 追加到 Default 纹理组，每张图独占一页，原点为左上角。AddGuiObject 绑定精灵并注册 Draw GUI。回读检查像素文件、帧切片、纹理组引用、速度与对象事件。未实现图集优化、精确碰撞或通用房间编辑。

## Phase 2.5D · 接入规则

- 完整 GML 用 Module.AddScript 声明入口和函数，依赖事件上下文的代码保留为 GML 片段。对象事件用 QueuePrepend / QueueAppend。开发专用逻辑见 Patches/Development.cs（含 2.7 的教学提示），C3、死亡保护和 Steam 成就限制共用 Patches/Gameplay.cs。
- 仅必须深入原版函数的修改用 Bind。对内存反编译结果统一 LF，核对整段 UTF-8 文本 SHA-256，再按原始行号（从 1 开始）插入或替换。行号对应当前原版和反编译器，升级须重新审核，不依赖 Reference 参与构建。Slot 只处理自有模板的唯一占位符。
- 先登记 QA 模块，再按房间、核心、调试、玩家、死亡保护、Steam 和监视器顺序导入。发布版只调用 BuildRelease()，不登记 QA 或开发入口。

## Phase 2.6B · 差分层

Release/Delta 是独立 net10.0 项目，不引用 UMT。OMD1 文件头为 4 字节 ASCII 标记、原版与目标各 32 字节 SHA-256、8 字节小端目标长度。后续 Brotli 流记录块长度（小端 int16，负为复制，正为残差）、相对当前目标位置的原版偏移（int32）及必要的残差。每块至多 4096 字节，残差按小端 uint32 做模加减，尾部按字节处理。编码器按 FORM 段重置位置并在附近 256 KiB 内寻找匹配，解码器只读块指令，不依赖游戏格式。仅支持当前小于等于 512 MiB 的文件范围。

PatchFile.Apply 先检查传入的补丁摘要和原版摘要，严格限制记录边界，写入同目录唯一临时文件，检查长度及最终摘要后无覆盖地改名。运行器只收到已验证的输出。共享 QA 用同一还原流程；普通 TestGame 仍直接加载编译结果。

## Phase 2.6C/D · 启动器

Release/Launcher 为 net10.0-windows WinForms 项目，编译复用 PatchFile 和 Residual。Steam.cs 从注册表、libraryfolders.vdf 和 appmanifest_1072400.acf 查找游戏。Program.cs 负责界面与进程启动，Installation.cs 负责原版和安装状态校验、安装、更新、卸载及启动参数。原版用 Steam URI，Mod 用原版 EXE 和两个独立参数 `-game`、Mod 数据绝对路径，进程工作目录为 LocalAppData 下独立目录 OutriderMakoRogueLauncher-<路径摘要>，按游戏目录绝对路径区分，首次启动 Mod 时创建。工作目录若位于游戏目录内，运行器会从子目录查找流式音频并报错。

Release/Release.json 同时用于构建校验和启动器内嵌清单，含原版文件、目标、旧版及补丁摘要。启动时不读取外置清单。安装先在游戏目录内用临时文件还原并复核，首次安装拒绝覆盖，更新仅允许已知旧摘要并用 File.Replace 替换。卸载只删除已确认的文件，不递归删除目录。工作目录需要恰好包含预期的 steam_appid.txt，若含未知文件则拒绝启动 Mod 和清理。断电后不自动接管残留文件。
