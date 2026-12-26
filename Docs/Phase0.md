## Phase 0 记录（历史版本 3be8e18）
单独执行 `.\Build.ps1` 只构建。脚本固定读取 E:\SteamLibrary\steamapps\common\Outrider Mako，校验 data.win 的 SHA-256。Steam 更新导致校验失败时先重新检查兼容性。Build、TestGame 和 Reference 是可再生成的本地目录，构建会覆盖其中相应文件。请勿将游戏资源、反编译结果和测试包提交或分发。

### 本机验证结果

- 游戏 1.396.3.0，字节码版本 17。原始 data.win 读写往返逐字节一致。4,519 个顶层条目全部成功导出，包含子函数的代码条目共 12,772 个。未对全部代码执行重编译。
- 通过 PowerShell 直接调用 UndertaleModLib 的 CodeImportGroup。修改 o_sys 的启动计时器，从 10 帧改为 24 帧并读取实际值。替换标题菜单 Step 事件，调用 Probe.gml 中的局部函数写回房间、计时器值和工作目录。测试包仅用于自动验证，无法正常游玩。
- 在 Steam 客户端运行时，直接复制、单放 App ID 文件、只改外部配置均出现 Steam 启动原版的情况。最终同时启用测试包内嵌 Steamworks debug 选项和测试目录 options.ini 的 Enabled 设置。保留 Steam 集成，在测试包里移除已定位的成就写入调用。未验证云同步或账号级隔离。
- 测试包的 GeneralInfo.Name 和 FileName 使用 OutriderMakoRogueP0。确认 version_info.txt 与 phase0.txt 写入 %LOCALAPPDATA%\OutriderMakoRogueP0。Run.ps1 检查本轮回执时间、内容、退出码以及原版 data.win 和原版存档目录下文件的哈希。若超时，请检查脚本报告的进程。若回执缺失，请检查 Steam 是否重定向。
- 标题首帧退出曾出现 0xC0000005。等待 120 帧后正常退出，根因未确定。最终两轮总耗时 6.91 和 6.27 秒，测试包 SHA-256 均为 D30564A56235BA3F8CD3F6DA4876AAAC2C621FEC3AC7A6118B7EA88AD83DE3C7。
