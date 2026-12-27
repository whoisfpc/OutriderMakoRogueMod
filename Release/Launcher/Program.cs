using System.Diagnostics;
using System.Drawing.Drawing2D;

namespace Rogue.Launcher;

static class Program
{
    [STAThread]
    static void Main()
    {
        using var mutex = new Mutex(true, @"Local\OutriderMakoRogueLauncher", out bool owner);
        if (!owner) { MessageBox.Show("启动器已在运行。"); return; }
        ApplicationConfiguration.Initialize();
        Application.Run(new LauncherForm());
    }
}

sealed class LauncherForm : Form
{
    static readonly Color Ink = Color.FromArgb(30, 47, 52), Red = Color.FromArgb(187, 59, 39);
    readonly Label path, status, message;
    readonly Button primary, vanilla, remove, browse, refresh;
    Installation? game;
    State state;
    bool busy;

    public LauncherForm(string? initialRoot = null)
    {
        SuspendLayout();
        Text = "Outrider Mako  /  Rogue Mod";
        Font = new Font("Microsoft YaHei UI", 10);
        ForeColor = Ink;
        BackColor = Color.FromArgb(249, 246, 237);
        AutoScaleDimensions = new SizeF(96, 96);
        AutoScaleMode = AutoScaleMode.Dpi;
        FormBorderStyle = FormBorderStyle.FixedSingle;
        MaximizeBox = false;
        StartPosition = FormStartPosition.CenterScreen;
        ClientSize = new Size(640, 444);
        DoubleBuffered = true;

        Label Caption(string text, int x, int y, int width, int height, float size, bool bold = false)
        {
            var label = new Label { Text = text, Bounds = new(x,y,width,height), AutoEllipsis = true,
                UseMnemonic = false, Font = new Font(Font.FontFamily, size, bold ? FontStyle.Bold : FontStyle.Regular),
                TextAlign = ContentAlignment.MiddleLeft };
            Controls.Add(label);
            return label;
        }
        Button ActionButton(string text, int x, int y, int w, int h, EventHandler action)
        {
            var button = new Button { Text = text, Bounds = new(x,y,w,h), FlatStyle = FlatStyle.Flat,
                Cursor = Cursors.Hand, BackColor = BackColor };
            button.FlatAppearance.BorderColor = Color.FromArgb(181,185,176);
            button.Click += action;
            Controls.Add(button);
            return button;
        }

        Caption("游戏目录",32,156,110,26,10,true);
        path = Caption("正在查找 Steam 游戏…",32,184,452,35,10);
        browse = ActionButton("选择目录",500,181,108,38,async (_,_) => {
            using var dialog = new FolderBrowserDialog { Description = "选择含 OutriderMako.exe 的游戏目录", UseDescriptionForTitle = true };
            if (dialog.ShowDialog(this) == DialogResult.OK) await Check(dialog.SelectedPath);
        });
        status = Caption("",32,239,440,32,13,true);
        message = Caption("",32,274,576,58,10);
        refresh = ActionButton("重新检查",500,238,108,36,(_,_) => Recheck());
        primary = ActionButton("安装 Mod",32,350,252,52,async (_,_) => {
            if (state == State.Current) await Launch(true);
            else await Check(game!.Root, game.Install, "安装完成。请保持 Steam 在线，然后启动 Mod。");
        });
        primary.BackColor = Red;
        primary.ForeColor = Color.White;
        primary.FlatAppearance.BorderSize = 0;
        primary.Font = new Font(Font, FontStyle.Bold);
        vanilla = ActionButton("启动原版",296,350,178,52,async (_,_) => await Launch(false));
        remove = ActionButton("卸载 Mod",486,350,122,52,async (_,_) => {
            if (MessageBox.Show(this,"仅移除本启动器安装的 Mod。保留存档和旧版目录。","卸载 Mod",
                MessageBoxButtons.YesNo,MessageBoxIcon.Question,MessageBoxDefaultButton.Button2) == DialogResult.Yes)
                await Check(game!.Root,game.Uninstall,"已卸载，独立存档已保留。");
        });
        FormClosing += (_,e) => e.Cancel = busy;
        Shown += async (_,_) => await Check(initialRoot);
        EnableActions(false);
        ResumeLayout(true);
    }

    async void Recheck() => await Check(game?.Root);

    void EnableActions(bool valid)
    {
        browse.Enabled = refresh.Enabled = !busy;
        vanilla.Enabled = !busy && valid;
        primary.Enabled = vanilla.Enabled && state != State.Conflict;
        remove.Enabled = !busy && game != null && state is State.Current or State.Older;
    }

    async Task Launch(bool mod)
    {
        await Check(game!.Root, () => {
            var info = game.StartInfo(mod);
            if (mod)
            {
                var clients = Process.GetProcessesByName("steam");
                foreach (var client in clients) client.Dispose();
                if (clients.Length == 0) throw new IOException("请先打开 Steam 并登录。");
            }
            using var process = Process.Start(info);
        }, "已发送启动请求。");
    }

    async Task Check(string? root, Action? operation = null, string? success = null)
    {
        busy = true;
        EnableActions(false);
        status.Text = "正在处理，请稍候…";
        message.Text = "正在校验游戏文件。";
        bool valid = false;
        state = State.Conflict;
        try
        {
            root ??= await Task.Run(() => Steam.Detect());
            path.Text = root ?? "未找到游戏，请手动选择目录。";
            if (root == null) throw new IOException("请选择包含 OutriderMako.exe 的目录。");
            game = new(root);
            string? error = null;
            if (operation != null)
                try { await Task.Run(operation); }
                catch (Exception e) { error = e.Message; }
            state = await Task.Run(game.Inspect);
            await Task.Run(game.Verify);
            valid = true;
            (status.Text, primary.Text, string hint) = state switch {
                State.Current => ($"已安装  ·  {Installation.Release.Version}", "启动 Mod", "请保持 Steam 在线。Mod 使用独立存档，测试版不写入成就。"),
                State.Older => ("有可用更新", "更新 Mod", "使用内置补丁升级，保留独立存档。"),
                State.Missing => ("尚未安装", "安装 Mod", "需要约 95 MiB 空间。保留原版文件，Mod 使用独立存档。"),
                _ => ("文件冲突", "安装 Mod", "请检查 OutriderMakoRogue.win，未知文件不会被覆盖。")
            };
            status.ForeColor = error != null || state == State.Conflict ? Red : Ink;
            message.Text = (error ?? success ?? hint) + (game.Legacy ? "\n检测到旧版 RogueMod 目录，将原样保留。" : "");
        }
        catch (Exception e) { status.Text = "无法完成检查"; status.ForeColor = Red; message.Text = e.Message; }
        finally { busy = false; EnableActions(valid); }
    }

    protected override void OnPaint(PaintEventArgs e)
    {
        base.OnPaint(e);
        var g = e.Graphics;
        g.ScaleTransform(DeviceDpi / 96f, DeviceDpi / 96f);
        g.SmoothingMode = SmoothingMode.AntiAlias;
        using var dark = new SolidBrush(Ink);
        using var ridge = new SolidBrush(Color.FromArgb(54,82,84));
        using var sun = new SolidBrush(Color.FromArgb(248,109,70));
        using var paper = new SolidBrush(BackColor);
        g.FillRectangle(dark,0,0,640,138);
        g.FillEllipse(sun,454,18,92,92);
        g.FillPolygon(ridge,[new Point(305,138),new(431,67),new(475,89),new(567,47),new(640,78),new(640,138)]);
        g.FillPolygon(dark,[new Point(394,138),new(515,84),new(556,99),new(640,67),new(640,138)]);
        using var title = new Font("Segoe UI",28,FontStyle.Bold);
        using var small = new Font("Segoe UI",10,FontStyle.Bold);
        g.DrawString("OUTRIDER  /  MAKO",small,paper,31,20);
        g.DrawString("Rogue Mod",title,paper,26,39);
        g.DrawString($"v{Installation.Release.Version}     /     Steam   {Installation.Release.GameVersion}",small,paper,31,100);
    }
}
