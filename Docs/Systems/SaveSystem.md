# 存档隔离

scr_memory_save 记录房间实例状态。scr_save_game 和 scr_load_game 使用 outridermako_save<槽位>.dat，scr_save_laps 另存周目数据。save_load_functions 处理 ini 和版本文件。QA 已实测同进程读写。[0.1.0 正式版](../Workflow/Release.md#测试记录) 已在夜垂岩户保存、退出并由新进程读档进房，起点为导入的测试进度。从空槽开局、死亡重开和跨区域连续传送尚未完整覆盖。

## 数据生命周期

| 用途 | LocalAppData 子目录 | 写入约定 |
| --- | --- | --- |
| 原版 | OutriderMako | 仅核对文件内容 |
| 0.1.0 正式版 | OutriderMakoRogueMod | 槽 1 已有进度，卸载保留。不得作为自动化目标 |
| 开发版菜单 | OutriderMakoRogue | 玩家自行管理槽位 |
| 手动资产预览 | OutriderMakoRoguePreview | 快速进房槽 1，与普通快速进房和 QA 目录分离 |
| 快速进房 | OutriderMakoRogueQuick | 默认选择 1，不继承菜单版进度 |
| 自动化 | OutriderMakoRogueQA | 战斗 QA 反复覆盖槽位 1 和 qa.json |

验证实际存档回读时先保存，再改写内存中的 restart_x，通过 scr_load_game 检查恢复值与房间。新增永久数据前需定义版本、缺省值、迁移办法及死亡重开时的清除规则。目录隔离不保证 Steam 账号隔离。
