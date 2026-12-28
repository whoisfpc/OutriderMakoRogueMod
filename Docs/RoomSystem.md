# 房间流程

o_sys Alarm 1 通过 scr_room_change 进入 rm_title。transition_functions 创建 o_room_transition，第七个参数控制切换前的 scr_memory_save，默认开启。o_room_transition Step 调用 room_goto。o_init_room 分帧初始化，包含 RoomData、访问记录和 Boss 状态。后续指定房间测试应保留初始化流程，逐房核对出生点、任务和移动能力要求。

## 快速进房与重置

标题 Step 在过渡结束后调用 scr_dev_setup。Patches/Room.cs 校验区域与 oDev_start_loc，主区域再从 Orders 选取区域最后一单。任务固定为 1，背包与出生方式走开发预设，不能据此判断正式进度是否可通关。

快速模式 F6 使用 CarryOverSet_Dev，关闭切换前记忆保存，保留全局进度。暂停、正在切房、缺少出生点或处于载具场景时不可用。已验证 rm_rekishi03、rm_iwato01 各自重进。

## Phase 2.7 · 特殊房间

- 仅额外接受 rm_test（区域 1000）和 rm_tuto00～rm_tuto10（区域 100）。已核实这 12 个房间均放置玩家和 oDev_start_loc。仍检查精确房间名与开发出生点。rm_test2 等其他房间没有放开。
- 采用订单 0、任务 1 和开发背包。订单 2 会触发 scr_is_on_way_to_boss，覆盖房间音乐。订单 0 下共享 QA 确认第 4 课播放 bgm_tutorial。
- rm_tuto00 是入口，Tuto00 的绘制为空。rm_tuto04 有两只 o_ene_tuto，练习撒赤蜜和天诛攻击。直达只用于练习，不等同于从新档按剧情进入。
