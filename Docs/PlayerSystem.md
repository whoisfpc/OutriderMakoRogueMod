# 角色操作

o_input Step 调用 detect_control_device 和 receive_input_method。o_player Create 将 Dash 注册为状态 74。o_player Step 更新组件后调用 sm.onStep()，StateMachine 处理当前状态及预定转换。修改冲刺应同时检查 Dash、player_dash_functions 和状态切换条件。

## 调试与验收

- F2 通过 Condition 和 Tmp_TD_Muteki_Time 的判定维持免伤。关闭时要重新计算原动作及受击无敌状态。
- F3 走 hp.all_recover 和 pow.add，以保留 HUD 和能力充满事件。
- Dash 的 fly_spd 在 dash_data.dir 赋值之前乘以 global.rogue.dash。修改倍率要一起检查箭头预留攻击、落点、碰撞和高度插值。测试数据见 [开发标准](Development.md)。
