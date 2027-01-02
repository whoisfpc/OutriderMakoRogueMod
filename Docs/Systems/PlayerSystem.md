# 角色操作

o_input Step 调用 detect_control_device 和 receive_input_method。o_player Create 将 Dash 注册为状态 74。o_player Step 更新组件后调用 sm.onStep()，StateMachine 处理当前状态及预定转换。修改冲刺应同时检查 Dash、player_dash_functions 和状态切换条件。

## 附着后的选择

玩家确认，普通飞扑到怪物头顶后可以先停留，再选择飞扑离开、直接攻击或撒赤蜜。对应 [Cling](../../Reference/gml_GlobalScript_Cling.gml) 状态 80。参见 [V03-001](../Notes/VisualChecks.md)。

若实现 C3 快捷撒蜜，建议只在玩家明确输入快捷指令时自动撒蜜。回归时用普通飞扑附着，先不输入，确认不会自动扣蜜，再分别验证上述三条路径。测量撒蜜前摇时单独记录 Y 输入、状态 112 开始和扣蜜的帧号。

## 调试与验收

- F2 通过 Condition 和 Tmp_TD_Muteki_Time 的判定维持免伤。关闭时要重新计算原动作及受击无敌状态。
- F3 走 hp.all_recover 和 pow.add，以保留 HUD 和能力充满事件。
- Dash 的 fly_spd 在 dash_data.dir 赋值之前乘以 global.rogue.dash。修改倍率要一起检查箭头预留攻击、落点、碰撞和高度插值。测试数据见 [开发标准](../Workflow/Development.md)。

## Phase 1.6 实测

[监视器与 Xbox 验收](../Workflow/Monitor.md) 区分了目标的 is_pourable 和玩家可发动撒蜜的窗口。窗口依据 Cling.onStep 的条件在玩家更新结束时估算，瞬间转换和提前缓存的输入需结合 STATE 事件判断。

本轮 rm_iwato01 的模拟输入锁定 o_ene_kulala，第 32 帧进入 Cling，第 38 帧观察到 OPEN，第 42 帧收到模拟 Y 并进入 AttackPourSyrup，第 52 帧回到 Cling，赤蜜从 10 变为 9。时间来自 QA 的逻辑计数，冲刺倍率为 1.25，不能直接套用到 V03 或推算真实手柄延迟。

## Phase 2 · C3 快捷撒蜜

- [空中输入](../../Scripts/Player/QuickDash.gml) 在原版 Jump.jumping 的普通飞扑和主攻击分支之后读取交互计数（0 或 1）。仅对当前可飞扑、可撒蜜的 p_enemy 子类生效，排除标记为 Boss 的目标及原版受限武器。按键不提前预约未来的锁定。
- [附着](../../Scripts/Player/Arrival.gml) 每次进入 Cling 都重新初始化意图。只有从状态 74 直接到达同一实例时才消费 DashData 上的一次性标记。其他来源或受击后重进 Cling 均不会继承。
- [自动撒蜜](../../Scripts/Player/QuickPour.gml) 等待原版 _can_pour 条件，再检查目标、库存与武器，调用状态 112。库存只由原版 AttackPourSyrup 扣减。跳走仍可取消等待。X 沿用原版，瞄准其他目标时可能转为另一次飞扑。
- 手动验收时建议 F7、F8、F9 对照 A → A 停留、A → X 和 A → Y → X。额外检查空库存、飞扑途中目标死亡、受击、转向及场景桩。暂未改变天气、掉率或 Boss 机制。

## Phase 2.7 · 飞扑撒蜜教学（开发版）

o_tuto 创建文本 13140 时一并构造飞扑撒蜜提示。切换语言或输入设备沿用原版刷新逻辑，按键图标依次为跳跃、交互、主攻击。Draw GUI 只在 rm_tuto04 且没有对话条时绘制。提示随教学对象管理，不写存档。0.1.0 发布构建保持原样。

- A → A 附着后按 Y 或附着后再次按 Y，原版没有传入目标参数，成功扣蜜后通过 o_tuto.pour_syrup 和 Tuto04.pour_done 勾选“手动撒赤蜜”。
- A → Y 的快捷分支通过状态机把附着目标传给 AttackPourSyrup.onEnter。每次进入都重设 rogueQuickTarget，只有在原版扣蜜回调中仍是同一只 o_ene_tuto 时，才勾选“飞扑撒蜜”。未成功撒蜜不计，快捷路径不能同时完成手动项。
- 两项可以先后完成，Tuto04 重新创建或 init 时清空。天诛攻击由原版独立判定。手动验收对比两种操作、切换设备后的图标和任务完成特效。

### 空库存反馈

开发版 Jump 确认可飞扑且可撒蜜的普通敌人后检查库存。缺蜜时复用 scr_show_messagebox(scr_text_get(2035))，仅消耗本次交互缓存，避免第 0、1 帧重复提示。保留跳跃后续更新，不开始飞扑。若飞扑途中耗尽，在 Cling 自动撒蜜窗口提示，保留附着。已进入撒蜜动画后的空库存仍由原版 no_ame 处理。未改原版手动输入和任务判定。0.1.0 发布构建保留原库存检查。
