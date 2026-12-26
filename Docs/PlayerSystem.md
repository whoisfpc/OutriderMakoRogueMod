# 角色操作

o_input Step 调用 detect_control_device 和 receive_input_method。o_player Create 将 Dash 注册为状态 74。o_player Step 更新组件后调用 sm.onStep()，StateMachine 处理当前状态及预定转换。修改冲刺应同时检查 Dash、player_dash_functions 和状态切换条件。

## 附着后的选择

玩家确认，普通飞扑到怪物头顶后可以先停留，再选择飞扑离开、直接攻击或撒赤蜜。对应 [Cling](../Reference/gml_GlobalScript_Cling.gml) 状态 80。参见 [V03-001](VisualChecks.md)。

若实现 C3 快捷撒蜜，建议只在玩家明确输入快捷指令时自动撒蜜。回归时用普通飞扑附着，先不输入，确认不会自动扣蜜，再分别验证上述三条路径。测量撒蜜前摇时单独记录 Y 输入、状态 112 开始和扣蜜的帧号。

## 调试与验收

- F2 通过 Condition 和 Tmp_TD_Muteki_Time 的判定维持免伤。关闭时要重新计算原动作及受击无敌状态。
- F3 走 hp.all_recover 和 pow.add，以保留 HUD 和能力充满事件。
- Dash 的 fly_spd 在 dash_data.dir 赋值之前乘以 global.rogue.dash。修改倍率要一起检查箭头预留攻击、落点、碰撞和高度插值。测试数据见 [开发标准](Development.md)。

## Phase 1.6 实测

[监视器与 Xbox 验收](Monitor.md) 区分了目标的 is_pourable 和玩家可发动撒蜜的窗口。窗口依据 Cling.onStep 的条件在玩家更新结束时估算，瞬间转换和提前缓存的输入需结合 STATE 事件判断。

本轮 rm_iwato01 的模拟输入锁定 o_ene_kulala，第 32 帧进入 Cling，第 38 帧观察到 OPEN，第 42 帧收到模拟 Y 并进入 AttackPourSyrup，第 52 帧回到 Cling，赤蜜从 10 变为 9。时间来自 QA 的逻辑计数，冲刺倍率为 1.25，不能直接套用到 V03 或推算真实手柄延迟。
