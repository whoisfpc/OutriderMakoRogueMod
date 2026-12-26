Outrider Mako Rogue Mod 0.1.0 · Windows Steam 1.396.3.0
包含空中 Y 飞扑撒蜜和死亡瞄准修复。需要自己的原版游戏。请先备份 %LOCALAPPDATA%\OutriderMako。
关闭游戏，解压到游戏目录以外的空文件夹。打开 PowerShell 7.6+，在解压目录执行以下命令，按实际位置修改两个路径。安装使用 UndertaleModTool 0.9.2.0 Windows 目录中的库，无需打开工具。
.\Install.ps1 -GameDir 'E:\SteamLibrary\steamapps\common\Outrider Mako' -ToolDir 'E:\OutriderMakoRogueMod\ThirdPartyTools\UndertaleModTool_v0.9.2.0-Windows'

保持 Steam 运行。双击游戏目录下 RogueMod\OutriderMako.exe，标题左下应显示 ROGUE MOD 0.1.0，存档在 %LOCALAPPDATA%\OutriderMakoRogueMod。可在 Steam 中添加为非 Steam 游戏。原版从 Steam 库原条目启动。不要同时运行。Mod 限制已知成就写入，仍连接 Steam，不保证云同步或账号隔离。请自行备份 Mod 存档。
Xbox 默认按 A 跳跃，锁定可附着普通怪且有赤蜜时点 Y，完成撒蜜后按 X。原版 A A Y X 也保留。
关闭游戏，使用同版本包卸载，保留存档。
.\Install.ps1 -GameDir 'E:\SteamLibrary\steamapps\common\Outrider Mako' -Uninstall
安装、卸载遇文件不符会停止。若存在 RogueMod-stage- 开头的未完成目录，请先检查。游戏更新后请等待匹配版本重新安装。仅分享补丁 ZIP，勿分享生成的游戏目录。
