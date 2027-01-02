# 敌人与遭遇

**[打开本地怪物图鉴](Bestiary.html)** · [精灵总览](../../LocalMedia/Bestiary/Overview.png)

浏览器直接打开 Docs/Atlas/Bestiary.html，可按地图、类型、内部名称和行为筛选。卡面循环播放首组精灵，展开「动作预览」优先显示攻击序列，可切换动作、慢放、暂停、逐帧查看。开启系统减少动态效果时默认暂停。26 个对象中 24 个有多帧素材，15 个有独立的多帧 attack 序列。单帧和拆分部件按素材展示。

中文标题为图鉴暂称。生命与伤害来自初始化和攻击脚本，未逐个实测。使用已有 UndertaleModLib 读取校验过的原版精灵，按 SourceX、SourceY、SourceWidth、SourceHeight 提取各帧。LocalMedia/Bestiary/layout.js 中的 window.spriteLayout 按精灵名保存每帧的 [TargetX, TargetY, TargetWidth, TargetHeight]，用于同序列对齐，缺失时改为底部居中。默认每秒 12 帧，部分序列按脚本速度折算。预览未还原变速、停帧、位移、部件合成或特效，不能用来量测攻击窗口。

页面与分析纳入 Git。LocalMedia/Bestiary 中的 235 帧及总览图、Reference 中的脚本仅保留在本地。换机后需重新提取，图片文件名为去掉 spr_ 前缀的精灵名加短横线、从零开始的帧序号和 .png。页面中 art 列出所选精灵名和帧数。V03 继续存放赤蜜操作录像。

[录像索引](../Notes/VideoIndex.md) · [地图](Maps.md) · [天气与赤蜜术语](../Glossary.md)

## Phase 3 · 七张候选地图的敌人分布

本地 1.396.3.0 原版 data.win 哈希与发布清单一致。统计七区编号房（rm_区域前缀加数字），排除 Boss 房、孤狼细道、道善的宵宫及其他房间。每格为 **直接摆放实例数 / 生成点数**，横线表示两者都没有。两列不能相加当作实战遭遇数。

- 直接摆放按 o_ene_ 前缀统计，629 个实例、24 种对象。另有 401 个 o_spawn_loc1～3 点位，按房间记录的 ImageIndex 对照 [p_spawn_loc](../../Reference/gml_Object_p_spawn_loc_Create_0.gml) 和 [get_enemy_obj](../../Reference/gml_GlobalScript_spawn_functions.gml) 的 0–22 映射，额外发现 gyoura、gyugyu。映射中的 goro 未在这批点位检出。
- 共 26 种对象标识，不能据此认定有 26 种独立打法或都能自由移植。行为线索取自 Create 注册状态，未验证触发概率、通行条件和实际频率。点击对象名查看入口，中文名待画面对照。额外查阅 [Chigumo](../../Reference/gml_GlobalScript_Chigumo_Attack.gml)、[Hou](../../Reference/gml_GlobalScript_Hou_Attack.gml)、[Kano](../../Reference/gml_GlobalScript_Kano_Attack.gml) 攻击脚本。
- [o_spawner](../../Reference/gml_Object_o_spawner_Create_0.gml) 另有动态生成逻辑，默认候选为 ameboushi、kulala、dorangon，权重 45、45、10。未统计运行时改写、刷怪次数、任务触发、召唤或复活。

| 对象后缀 | 行为线索 | 历史之丘 | 夜垂岩户 | 星落山 | 弥美乃之园 | 枫之村 | 假面墓地 | 悲奴子的悲奴门 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| [ameboushi](../../Reference/gml_Object_o_ene_ameboushi_Create_0.gml) | 巡逻、冲锋、射击 | 22/3 | 45/4 | 15/0 | 14/0 | 3/0 | 24/7 | 32/6 |
| [ameda](../../Reference/gml_Object_o_ene_ameda_Create_0.gml) | 潜藏、现身、钻地 | — | — | — | — | — | — | 13/0 |
| [bofuri](../../Reference/gml_Object_o_ene_bofuri_Create_0.gml) | 巡逻、攻击、后撤 | — | — | 2/0 | 2/0 | — | — | 3/5 |
| [chigumo](../../Reference/gml_Object_o_ene_chigumo_Create_0.gml) | 圆形标记、爆炸判定 | — | — | — | — | — | 2/3 | 2/0 |
| [daifuku](../../Reference/gml_Object_o_ene_daifuku_Create_0.gml) | 保持距离、跳跃、冲锋、投掷 | — | — | 1/1 | — | 1/0 | — | 0/1 |
| [dento](../../Reference/gml_Object_o_ene_dento_Create_0.gml) | 追击、隐现、突进应对 | — | — | 4/0 | 0/4 | 8/0 | 1/0 | 1/2 |
| [dorangon](../../Reference/gml_Object_o_ene_dorangon_Create_0.gml) | 沿路径追击、攻击 | 8/2 | 14/11 | 10/0 | 11/6 | — | 13/0 | 11/10 |
| [gyokuro](../../Reference/gml_Object_o_ene_gyokuro_Create_0.gml) | 移动到射击位置、射击 | 0/3 | 9/6 | 15/0 | 5/14 | 3/0 | 7/21 | 9/22 |
| [gyoura](../../Reference/gml_Object_o_ene_gyoura_Create_0.gml) | 射击、三向射击、后撤 | — | — | 0/2 | 0/3 | — | 0/1 | 0/2 |
| [gyugyu](../../Reference/gml_Object_o_ene_gyugyu_Create_0.gml) | 巡逻、后撤，攻击方式待查 | — | 0/1 | — | 0/1 | — | — | 0/3 |
| [honekaburi](../../Reference/gml_Object_o_ene_honekaburi_Create_0.gml) | 追击、攻击、突进应对 | — | — | — | 0/4 | — | 1/16 | — |
| [hou](../../Reference/gml_Object_o_ene_hou_Create_0.gml) | 待机、发射绿弹 | 1/0 | 18/0 | 8/0 | 7/4 | 1/0 | 4/7 | 2/20 |
| [houtobi](../../Reference/gml_Object_o_ene_houtobi_Create_0.gml) | 跳跃、共用 Hou_Attack | — | 5/0 | 4/0 | 2/0 | 4/0 | 0/6 | 2/19 |
| [kageusu](../../Reference/gml_Object_o_ene_kageusu_Create_0.gml) | 追击、瞬移、攻击 | — | — | — | — | — | 14/11 | — |
| [kano](../../Reference/gml_Object_o_ene_kano_Create_0.gml) | 蓄力、定向发射绿弹 | — | — | — | — | — | 6/0 | 6/0 |
| [koromi](../../Reference/gml_Object_o_ene_koromi_Create_0.gml) | 守卫、追击、攻击 | 2/0 | 1/2 | 14/4 | 9/5 | 4/0 | 3/3 | 2/10 |
| [kulala](../../Reference/gml_Object_o_ene_kulala_Create_0.gml) | 直线或路径追击 | 13/3 | 10/4 | 13/3 | 17/2 | 7/0 | 18/8 | 14/0 |
| [mari](../../Reference/gml_Object_o_ene_mari_Create_0.gml) | 翻滚、拉开距离、攻击 | — | 7/3 | 4/0 | 1/4 | 4/0 | 0/2 | 3/7 |
| [morizaru](../../Reference/gml_Object_o_ene_morizaru_Create_0.gml) | 保持距离、追击、翻滚 | 1/0 | — | 5/3 | 2/6 | 8/0 | 2/0 | 1/3 |
| [okemori](../../Reference/gml_Object_o_ene_okemori_Create_0.gml) | 拟态、巡逻、激光 | — | — | — | 0/4 | — | 0/2 | 1/10 |
| [ponge](../../Reference/gml_Object_o_ene_ponge_Create_0.gml) | 飞行，伤害方式待查 | — | 3/0 | 8/14 | 0/10 | — | 0/7 | 9/16 |
| [pongyo](../../Reference/gml_Object_o_ene_pongyo_Create_0.gml) | 巡逻、跳跃攻击 | — | — | — | — | — | — | 22/0 |
| [rokume](../../Reference/gml_Object_o_ene_rokume_Create_0.gml) | 单发、放射射击 | — | — | 2/1 | 0/2 | — | 0/2 | 0/5 |
| [tetsu](../../Reference/gml_Object_o_ene_tetsu_Create_0.gml) | 读取重叠路径、绕行 | — | — | 4/0 | 12/0 | — | — | 5/0 |
| [yora](../../Reference/gml_Object_o_ene_yora_Create_0.gml) | 沿路径追击、攻击 | — | — | — | — | — | 0/2 | 1/7 |
| [zato](../../Reference/gml_Object_o_ene_zato_Create_0.gml) | 奔跑、跳跃、剑矛攻击 | — | — | 0/5 | — | — | 1/8 | 1/3 |
| 两种来源去重 | 对象种数 | 7 | 10 | 17 | 18 | 10 | 20 | 24 |

### 重复感与复查顺序

历史之丘 47 个直接摆放实例中，ameboushi 与 kulala 占 35 个。七区这两种共 247 个，连同 dorangon 为 314/629。先核对高频组合和生成器是否在同一段路线重复出现。另一端，okemori 仅直接摆放 1 个，却有 16 个生成点，不能仅凭摆放量判断稀有程度。

1. FG01 10:02、15:15、15:43 对照红柱空地与工作台，确认同一地标折返时目标是否重生。FG02 的现有敌人记录集中在决战，另找普通房间与 FG01 对照。
2. FG07 18:40、34:25 和 FG08 03:40、29:10 作为复查起点，寻找瞬移、拟态、跳跃等行为的可辨画面。尚未把这些时间点与具体对象绑定。
3. 后续每种记录外观、攻击预警、玩家应对、能否附着或撒蜜、天气变化、掉落及地形依赖。优先区分同一招的变体与迫使玩家改变打法的敌人。

## FG01 · 历史之丘

| 时间 | 可复查画面 | 待核实 |
| --- | --- | --- |
| 02:12 | 实习室 4 画面同时显示撒赤蜜与天诛成功、伤害 30。 | 训练目标伤害不能直接套用野外。 |
| 10:02 | 雨中红柱空地有浅色直立和绿色小型目标，近身攻击可见多个 10。 | 右下已有防水牌图标，不能直接当作无防水样本。 |
| 15:15 | 再访红柱空地，北侧有大型带甲目标，前方有细长物体。 | 需核实对象名、攻击来源及刷新条件。 |
| 15:43 | 工作台附近绿色目标上方出现感叹号，旁边有挥击和伤害数字。 | 待核实警戒触发距离。 |

工作记录 22010 提到部分怪物雨天变强。FG01 缺少同一敌人、相同装备下的晴雨对照。后续按 [V04](../Notes/VisualChecks.md) 核对天气、附着时长和防水状态，再补敌人对象名、组合与掉落。

## FG02 · 夜垂岩户

48:30 佛像下方有多个黑色小目标，左侧可见紫色弹体。53:15 狭窄楼梯上方出现黑色身影。黑影与夜毘的关系需逐个核实。

## FG03 · 孤狼细道

01:14 道路上多处出现 50。02:31 石台外围有绿色目标及弹体，07:18 桥边有灰色小型目标，右下发光物旁可见绿色弹体。尚不能从数字反推伤害来源。

## FG04 · 星落山

35:00 石道近战可见大片紫色效果和多个绿弹。49:40 方砖地有多只绿色尖耳小目标，散在发光圆盘周围。雪地视野变化与怪物能力需分开核验。

## FG05 · 弥美乃之园

06:00 左侧褐色目标头顶有叹号，11:30 近身目标旁出现 10 与紫色效果。29:00 雪砖广场同时出现黑色球体、绿色弹体和小型敌人。悬崖笑脸暂不认作可攻击目标。

## FG06 · 枫之村

06:51 道路上近战出现 30。09:30 紫色效果旁有冒烟的炉状物和带脸目标。决战场也有多座炉状物，尚未验证它们是伤害来源还是场景物件。

## FG07 · 假面墓地

18:40 墓碑间有蓝色目标及绿弹，34:25 巨大带角雕像下方出现多个绿弹。37:20 右侧提示黑咒符，无法确定由哪个目标掉落。

## FG08 · 悲奴子的悲奴门

03:40 近身目标围绕石阶和黑色装置。29:10 木栅边可见暗色人形和绿色小目标。35:45 红桥北侧多次小额伤害，55:50 狭窄岸边有绿色弹体。换岛是否重置敌人待核实。

## FG09 · 道善的宵宫

00:38 沿路有多个小型目标与连续 10。03:06 光圈内有成列蓝火，09:43 多个金色轮状图案横跨移动路线。后两处归入道善战，未计为独立敌种。
