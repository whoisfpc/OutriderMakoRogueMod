# 游戏术语与代码索引

适用版本 1.396.3.0。先搜中文名或别称，再沿入口追踪调用。文本号来自本地 [text_sys.csv](../TestGame/text_sys.csv)，物品编号见 [master_items](../Reference/gml_GlobalScript_master_items.gml)，状态编号见 [o_player Create](../Reference/gml_Object_o_player_Create_0.gml)。三者不能混用。源码链接需要先执行 `.\Build.ps1 -Audit`，不提交导出文件。

## 赤蜜与动作

飞扑瞄准实例为 `o_player.dash_aim`，其 `target` 才是锁定目标。死亡处理 `process_player_dead` 销毁前者。Gyokuro 等敌人通过 `should_return_to_patrol_if_player_aim_to_me` 判断是否被锁定，见 [敌人瞄准保护](../Scripts/Fixes/EnemyAim.gml)。

| 对话用词 | 文本号及标识 | 代码入口与判读 |
| --- | --- | --- |
| 赤蜜、红蜜、Red Nectar | 文本 8006，物品 37 | [掉落](../Reference/gml_GlobalScript_drop_functions.gml) 搜 `scr_get_drop_ame_chance`、`drop_ame`。库存和掉落常用 ame，涂抹效果常用 syrup。空库存提示 2035 |
| 赤蜜壶（容器） | 文本 4024，物品 22 | 与同名天惠分开。若讨论“赤蜜壶掉率”，优先看物品 98 |
| 跳跃、起跳 | 文本 771，状态 14 | [Jump](../Reference/gml_GlobalScript_Jump.gml) 检查 `is_dashable`、`dash_aim.target` 和目标的 `is_clingable` |
| 飞扑、冲刺、扑头 | 跳跃接飞扑 13221，状态 74 | [Dash](../Reference/gml_GlobalScript_Dash.gml) 的 `fly_spd` 控制速度。[Mod 倍率](../Patches/Development.cs) 影响这一段 |
| 附着、站上头顶 | 状态 80 | [Cling](../Reference/gml_GlobalScript_Cling.gml) 搜 `_can_pour`、`get_interact(9)`。附着成功与撒蜜成功分开验收 |
| 撒赤蜜、撒蜜、涂蜜 | 文本 13240，状态 112 | [AttackPourSyrup](../Reference/gml_GlobalScript_AttackPourSyrup.gml) 的 `pour` 检查库存，调用目标的 `poured(false)` 后扣 1。父对象 [p_object](../Reference/gml_Object_p_object_Create_0.gml) 更新 `poured_cnt` 和持续时间，特殊目标可能重写 |
| 赤蜜飞洒、泼溅、引爆 | 文本 13250、30004 | [AttackTenchu](../Reference/gml_GlobalScript_AttackTenchu.gml) 状态 113 有径向飞洒分支。[syrup_functions](../Reference/gml_GlobalScript_syrup_functions.gml) 还区分 directional 和 in_center，不能把所有泼溅都归为同一招 |
| 雨天、冲掉赤蜜 | `o_sys_weather.is_raining` | [地面效果 Step](../Reference/gml_Object_o_syrup_puddle_Step_0.gml) 的一个阶段额外扣减 `syrup_dur`。[箭桩](../Reference/gml_Object_o_pin_burst_arrow_Create_0.gml) 单独检查 `can_charge_syrup`。需按目标实测 |
| Boss 抓不住、挂不上蜜 | `is_clingable`、`is_pourable` | [Dozen 初始化](../Reference/gml_Object_o_boss_dozen_Create_0.gml) 将两项设为 false。父对象可把持续时间设为 1。初始化值不能证明整场免疫，另查状态切换和受击判定 |

## 天惠与经济

| 对话用词 | 文本号及标识 | 代码入口与判读 |
| --- | --- | --- |
| 天惠牌、天慧牌（别写）、天惠卡 | 天惠牌 422，天惠 300 | [背包页名](../Reference/gml_GlobalScript_InventoryMenu_Page.gml) 与 [Inventory](../Reference/gml_GlobalScript_Inventory.gml)。持有看 `slot_skill`，装备看 `equip.skill_ary`，图鉴另查 `global.book.skill_slot` |
| 发牌、抽牌、三选一 | `skill_get_kouho_array`、`kouho_ary` | [菜单分支](../Reference/gml_Object_o_skill_select_menu_Create_0.gml) 在发放者为 o_gago_skill 或阶段 9 时调用 setup_1card，其他分支调用 setup_3cards。[抽取和选择](../Reference/gml_GlobalScript_SkillMenu_CardController.gml) 从本轮候选中删掉已抽的牌 |
| 天惠消失、清牌 | 文本 2330，`skill_clear` | [调用处](../Reference/gml_Object_o_mozu_Create_0.gml) 和 [技能函数](../Reference/gml_GlobalScript_skill_functions.gml)。重建技能槽，恢复 85、86、87 三个原始天惠。不要把每次切房都视为清牌 |
| 赤蜜壶（掉率天惠） | 文本 12539，物品 98 | `skill_syrup_love_apply_to_drop_num` 修正掉率参数。函数名中的 num 不代表一定多掉一份 |
| 赤蜜防水、防水牌 | 文本 12548，物品 101 | [技能函数](../Reference/gml_GlobalScript_skill_functions.gml) 搜 `skill_anti_rain_applied_rain_detection`。需区分持有与装备 |
| 赤蜜病 | 文本 12560，物品 105 | 同文件搜 `skill_syrup_holic_apply_drop_chance` 和 `skill_syrup_holic_apply_enemy_ap`，同时检查掉落与代价 |
| 商店涨价、库存 | `zaiko`、`added_value` | [商店管理器](../Reference/gml_Object_o_sys_shop_zaiko_mgr_Create_0.gml) 搜 `increase_added_value`。存读档搜 `shop_added_value`，加价值不等于最终售价 |
| 道祖神、存档点 | 文本 116、27009 | [存档与重启](Systems/SaveSystem.md)，搜 `Dousojin`、`scr_save_game`。保存、读档复活、回血分开调查 |
| 箱子、掉落宝箱 | `o_itembox`、`o_hoko_itembox` | [箱子受击](../Reference/gml_GlobalScript_box_takedamage.gml) 和 [普通箱初始化](../Reference/gml_Object_o_itembox_Create_0.gml)。先确认具体对象，开箱条件待实测 |

## 维护

新条目记录正式名、玩家别称、文本与代码编号的类别、稳定搜索词、调用入口和证据范围。版本变更时按文本和调用关系重核。若存在同名或动作歧义，附上[画面取证索引](Notes/VisualChecks.md)中的编号。不要仅凭 UnknownEnum.Value_101 判断防水，其他枚举也可能使用 101。

## Xbox 手柄与状态对照

项目对话中的 A、B、X、Y 默认指 Xbox 面键。原版 [o_input Create](../Reference/gml_Object_o_input_Create_0.gml) 默认依次绑定跳跃／飞扑、副攻击、主攻击、交互／撒蜜。个性化配置见 [Option_Gamepad](../Reference/gml_GlobalScript_Option_Gamepad.gml)。[F8](Workflow/Monitor.md) 显示实际面键，F7 显示生效的角色动作。

## 历史之丘委托与奖励

见 [FG01 流程](Atlas/Walkthrough.md) 和[天惠画面](Atlas/Blessings.md)。按[任务表](../Reference/gml_GlobalScript_master_tasks.gml)查物品编号，再由物品表查名称文本。

| 名称 | 物品编号 | 名称文本号 | 说明 |
| --- | --- | --- | --- |
| 霞结晶 | 68 | 5000 | 能见内委托 |
| 雀结晶、椛结晶、花梨结晶 | 69、70、71 | 5003、5006、5018 | 阿美尔委托。工作记录 22010 漏列雀结晶，FG01 06:33 订单和任务表均有三项 |
| 古今通鉴 | 59 | 6000 | 户衣子的历史书 |
| 赤蜜精炼 | 90 | 12515 | FG01 17:02 高亮，延长赤蜜阻碍行动的时间 |
| 金运 | 97 | 12536 | FG01 05:26 高亮，提升真宵钱掉率 |
| 武器引诱 | 99 | 12542 | FG01 16:09 再拜受界面 |
| 莱拉之眼 | 100 | 12545 | FG04 42:47 获得提示 |
| 穷鼠的秘剑 | 102 | 12551 | FG04 38:16 获得提示 |

## 实习室

实习室 4「赤蜜的基础」（文本 13304）对应 rm_tuto04，说明文本为 13140。原版“撒赤蜜”（13240）在开发版显示为“手动撒赤蜜”（pouring.checkmark），另加“飞扑撒蜜”（rogueQuickDone）。“天诛攻击”（13241）仍独立判定。rm_tuto00 为实习室入口。详见[飞扑撒蜜教学](Systems/PlayerSystem.md)。

## FG02 · 夜垂岩户

夜毘吹灭了蜡烛（文本 2014）对应夜毘的灭烛行为。54:00 背包装备页的自转剑（9018）属于道具。

## FG03 · 孤狼细道

山鉾为武门拉的载具，银铃是时化的委托物时宇银铃（物品 61）（工作记录 22060、说明 6008）。FG02 的韦驮天为天惠，名称文本 12524，物品 93。

## FG04 · 星落山

雪姬委托为沙罗树的木炭（6009）。常守对话 107082 称真子为宿赤龙者，指出从赤龙桩跃起可唤醒赤龙。需结合后续动作辨识，不能将所有跳跃归为赤龙。

## FG05 · 弥美乃之园

龙蛋即双子龙的蛋（物品 63），见工作记录 22110。印章说明 28111 称带脸圆盘为防壁实体，不能仅按画面把它们计作独立小怪。

## FG06 · 枫之村

灵鱼狭尊对应 3126，14:35 可见钓点网格。生命之茶名称见 4003。莫耶迦弥为 17014，送出咒符为 3143。

## FG07 · 假面墓地

念术精炼（文本 12512，物品 89）与赤蜜精炼（12515，物品 90）不同。黑咒符为 5045，封印盆座为任务提示 3173。

## FG08 · 悲奴子的悲奴门

片段概述写“悲奴子的悲奴子门”，区域文本 638 为“悲奴子的悲奴门”，工作记录 22200 称水域为赤沼、大门为悲奴门。物理装甲（12518，物品 91）和念力装甲（12521，物品 92）分开查。

## FG09 · 道善的宵宫

道善（17021）在片尾称道善平安德堂（150065）。弥美乃登场标题 FG05 32:08 写“誓言之神”，片尾 FG09 13:04 与文本 150052 写“驭龙之神”。保留两处原文用于检索。
