# Outrider Mako Rogue Mod

## Phase 1 可交互开发版

使用本机 PowerShell 7.7、Steam 客户端和 ThirdPartyTools 下的 UndertaleModTool 0.9.2.0。先关闭原版和测试版游戏，在项目根目录执行命令。

```powershell
# 构建并打开正常标题菜单
.\Run.ps1

# 直接进入开发测试房间
.\Run.ps1 -Room rm_rekishi03
.\Run.ps1 -Room rm_iwato01

# 只构建，不启动。可省略 -Audit 跳过往返校验和反编译导出
.\Build.ps1 -Audit
```

Run.ps1 等待游戏退出，并比较 Steam 原版 data.win 与原版存档目录内文件的内容哈希。运行日志位于 Build/game.log。每次构建都会更新 TestGame 下的测试包。直接双击 exe 会使用上次构建的模式，建议始终用脚本启动。

### 操作

| 快捷键 | 行为 |
| --- | --- |
| F1 | 显示或隐藏英文调试面板，显示房间名、无敌状态、冲刺倍率和消息 |
| F2 | 切换玩家免伤，影响常规受击判定，剧情或地形强制死亡另计 |
| F3 | 回满 HP 和 POW |
| F5 | 从 TestGame/rogue.json 读取配置，面板显示是否成功 |
| F6 | 快速进房模式下重新加载当前房间，返回开发出生点，保留局内进度。载具或缺少出生点时禁用 |

F2、F3、F6 仅在可操作且未暂停、未切换场景时生效。配置文件首次构建时从 rogue.default.json 复制，后续构建保留修改。用 UTF-8 保存以下内容，按 F5 后从下一次冲刺开始生效。dash_multiplier 范围为 0.5 到 2，默认 1。无效值保留上次生效的倍率。

```json
{"dash_multiplier":1.25}
```

### 隔离和限制

- 在 %LOCALAPPDATA% 下，原版使用 OutriderMako，菜单版使用 OutriderMakoRogue，快速进房版使用 OutriderMakoRogueQuick，自动测试使用 OutriderMakoRogueQA。自动测试会覆盖 QA 槽位 1。Steamworks 仍处于连接状态，已移除找到的成就写入调用，未验证账号与云同步完全隔离。
- 快速模式复用 scr_dev_setup，选用所在区域的最后一单、任务 1 及原版开发预设装备。支持有 oDev_start_loc 的九个主区域编号房间和 _boss 房间。脚本会拒绝不存在或格式不符的房间。剧情、载具和 Boss 的特殊前置条件尚未逐房验证。
- 底层通过 PowerShell 调用 UndertaleModLib，按原始 data.win 哈希限定版本。修改 Scripts 下的 GML 后重新构建。保留脚本数量检查，新增函数需重新测试退出稳定性。

### 自动验证

```powershell
.\Run.ps1 -Smoke -Room rm_title
.\Run.ps1 -Smoke
.\Run.ps1 -Smoke -Room rm_iwato01
```

标题测试向菜单传入确认输入，检查存档选择对象。房间测试默认进入 rm_rekishi03，执行面板绘制、免伤、HP 与 POW 恢复、QA 配置热读取和越界值回退、重进房间、保存与读取。读取前会改变内存里的重生坐标，确认读取后坐标还原。测试完成后回到标题再退出。未覆盖真实键盘输入、完整剧情流程或跨进程续玩。

战斗场景直接退出时曾在 Script_Free 附近间歇出现 0xC0000005。QA 流程改用 game_restart() 返回标题后退出，两个战斗房间和标题测试均正常结束。手动游戏建议先返回标题再退出。脚本会如实报告非零退出码。

## Phase 0 记录（历史版本 3be8e18）
单独执行 `.\Build.ps1` 只构建。脚本固定读取 E:\SteamLibrary\steamapps\common\Outrider Mako，校验 data.win 的 SHA-256。Steam 更新导致校验失败时先重新检查兼容性。Build、TestGame 和 Reference 是可再生成的本地目录，构建会覆盖其中相应文件。请勿将游戏资源、反编译结果和测试包提交或分发。

### 本机验证结果

- 游戏 1.396.3.0，字节码版本 17。原始 data.win 读写往返逐字节一致。4,519 个顶层条目全部成功导出，包含子函数的代码条目共 12,772 个。未对全部代码执行重编译。
- 通过 PowerShell 直接调用 UndertaleModLib 的 CodeImportGroup。修改 o_sys 的启动计时器，从 10 帧改为 24 帧并读取实际值。替换标题菜单 Step 事件，调用 Probe.gml 中的局部函数写回房间、计时器值和工作目录。测试包仅用于自动验证，无法正常游玩。
- 在 Steam 客户端运行时，直接复制、单放 App ID 文件、只改外部配置均出现 Steam 启动原版的情况。最终同时启用测试包内嵌 Steamworks debug 选项和测试目录 options.ini 的 Enabled 设置。保留 Steam 集成，在测试包里移除已定位的成就写入调用。未验证云同步或账号级隔离。
- 测试包的 GeneralInfo.Name 和 FileName 使用 OutriderMakoRogueP0。确认 version_info.txt 与 phase0.txt 写入 %LOCALAPPDATA%\OutriderMakoRogueP0。Run.ps1 检查本轮回执时间、内容、退出码以及原版 data.win 和原版存档目录下文件的哈希。若超时，请检查脚本报告的进程。若回执缺失，请检查 Steam 是否重定向。
- 标题首帧退出曾出现 0xC0000005。等待 120 帧后正常退出，根因未确定。最终两轮总耗时 6.91 和 6.27 秒，测试包 SHA-256 均为 D30564A56235BA3F8CD3F6DA4876AAAC2C621FEC3AC7A6118B7EA88AD83DE3C7。

### 代码入口

在 Reference 下按下列名称查找。反编译器生成的 UnknownEnum 名称需结合对应脚本中的数值验证。

- 输入和动作：o_input Step 调用 detect_control_device 和 receive_input_method。o_player Create 将 Dash 注册为状态 74。o_player Step 更新组件后调用 sm.onStep()，StateMachine 处理当前状态及预定转换。修改冲刺应同时检查 Dash、player_dash_functions 和状态切换条件。
- 房间：o_sys Alarm 1 通过 scr_room_change 进入 rm_title。transition_functions 创建 o_room_transition，第七个参数控制切换前的 scr_memory_save，默认开启。o_room_transition Step 调用 room_goto。o_init_room 分帧初始化，包含 RoomData、访问记录和 Boss 状态。后续指定房间测试应保留初始化流程，逐房核对出生点、任务和移动能力要求。
- 存档：scr_memory_save 记录房间实例状态。scr_save_game 和 scr_load_game 使用 outridermako_save<槽位>.dat，scr_save_laps 另存周目数据。save_load_functions 处理 ini 和版本文件。尚未在副本内实测正式存档写入、重载、死亡重开或跨区域传送。
