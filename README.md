# OutriderMakoRogueMod
先驱者真子（Outrider Mako）mod

## Phase 0 技术验证

使用本机 PowerShell 7.7 和 ThirdPartyTools 下的 UndertaleModTool 0.9.2.0。关闭正在运行的游戏，在项目根目录执行以下命令。

```powershell
# 全量检查，导出本地参考代码并构建测试包
.\Build.ps1 -Audit

# 日常复测，自动构建、启动、检查回执和原版文件、退出
.\Run.ps1
```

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

下一步建议先保留标题菜单交互，使用空白测试槽实测新游戏、保存、重载及房间往返，再接入玩法改动。
