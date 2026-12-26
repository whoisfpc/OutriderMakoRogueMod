# 房间流程

o_sys Alarm 1 通过 scr_room_change 进入 rm_title。transition_functions 创建 o_room_transition，第七个参数控制切换前的 scr_memory_save，默认开启。o_room_transition Step 调用 room_goto。o_init_room 分帧初始化，包含 RoomData、访问记录和 Boss 状态。后续指定房间测试应保留初始化流程，逐房核对出生点、任务和移动能力要求。

## 快速进房与重置

标题 Step 在过渡结束后调用 scr_dev_setup。Patches/Room.ps1 校验区域与 oDev_start_loc，再从 orders 选取区域最后一单。任务固定为 1，背包与出生方式走开发预设，不能据此判断正式进度是否可通关。

快速模式 F6 使用 CarryOverSet_Dev，关闭切换前记忆保存，保留全局进度。暂停、正在切房、缺少出生点或处于载具场景时不可用。已验证 rm_rekishi03、rm_iwato01 各自重进。
