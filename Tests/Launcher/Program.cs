using System.Security.Cryptography;
using Rogue.Launcher;

static class Tests
{
    static void Assert(bool ok, string test)
    {
        if (!ok) throw new Exception(test);
        Console.WriteLine("PASS " + test);
    }
    static void Reject(Action action)
    {
        try { action(); }
        catch (IOException) { return; }
        throw new Exception("Expected refusal");
    }

    [STAThread]
    static void Main(string[] args)
    {
        Application.SetHighDpiMode(HighDpiMode.PerMonitorV2);
        Application.EnableVisualStyles();
        string dir = Path.Combine(args.Single(), Guid.NewGuid().ToString("N"));
        string steam = Path.Combine(dir, "Steam"), library = Path.Combine(dir, "Library");
        string apps = Path.Combine(library, "steamapps");
        string root = Path.Combine(apps, "common", "Outrider Mako");
        Directory.CreateDirectory(root);
        Directory.CreateDirectory(Path.Combine(steam, "steamapps"));
        File.WriteAllText(Path.Combine(steam, "steamapps", "libraryfolders.vdf"),
            "\"path\" \"" + library.Replace(@"\", @"\\") + "\"");
        File.WriteAllText(Path.Combine(apps, "appmanifest_1072400.acf"), "\"installdir\" \"Outrider Mako\"");
        foreach (var file in Directory.GetFiles(Path.Combine(args[0], "Game")))
            File.Copy(file, Path.Combine(root, Path.GetFileName(file)));
        Assert(Steam.Detect(steam) == root, "secondary Steam library");
        Console.WriteLine("Local Steam detection (read only): " + Steam.Detect());
        Reject(() => new Installation(root, new HashSet<string>(), root));
        var game = new Installation(root, new HashSet<string>(), dir);
        game.Verify();
        Assert(game.Inspect() == State.Missing, "clean");
        Reject(() => game.StartInfo(true));
        string legacy = Path.Combine(Directory.CreateDirectory(Path.Combine(root, "RogueMod")).FullName, "keep");
        File.WriteAllText(legacy, "legacy");
        game.Install();
        Assert(game.Inspect() == State.Current, "install and digest");
        Reject(game.Install);
        Assert(!Directory.Exists(game.Work), "install without workspace");
        game.Uninstall();
        game.Install();
        var info = game.StartInfo(true);
        Assert(Path.GetDirectoryName(game.Work) == dir, "external working directory");
        Assert(info.FileName == Path.Combine(root, Installation.Game) && info.WorkingDirectory == game.Work
            && !info.UseShellExecute && info.ArgumentList.SequenceEqual(["-game",game.Data])
            && File.ReadAllBytes(game.IdFile).SequenceEqual("1072400"u8.ToArray()), "Mod command");
        Assert(game.StartInfo(false).FileName == "steam://rungameid/1072400", "Steam command");
        using (var form = new LauncherForm(root) { StartPosition = FormStartPosition.Manual, Location = new Point(-5000,-5000), ShowInTaskbar = false })
        {
            form.Show();
            var deadline = Environment.TickCount64 + 10000;
            while (!form.Controls.OfType<Button>().Any(b => b.Text == "启动 Mod" && b.Enabled) && Environment.TickCount64 < deadline)
            {
                Application.DoEvents();
                Thread.Sleep(10);
            }
            Assert(form.Controls.OfType<Button>().Any(b => b.Text == "启动 Mod" && b.Enabled), "UI ready");
            using var bitmap = new Bitmap(form.Width, form.Height);
            form.DrawToBitmap(bitmap, form.Bounds with { X = 0, Y = 0 });
            bitmap.Save(Path.Combine(args[0], "launcher.png"));
        }
        string other = Path.Combine(game.Work, "extra");
        File.WriteAllText(other, "keep");
        Reject(game.Uninstall);
        Reject(() => game.StartInfo(true));
        Assert(File.Exists(other), "extra file retained");
        File.Delete(other);
        File.WriteAllText(game.Data, "old");
        Reject(game.Uninstall);
        Reject(game.Install);
        Reject(() => game.StartInfo(true));
        Assert(File.ReadAllText(game.Data) == "old", "unrecognized data protected");
        var update = new Installation(root, new HashSet<string>{ Convert.ToHexString(SHA256.HashData("old"u8)) }, dir);
        Assert(update.Inspect() == State.Older, "recognized simulated prior version");
        update.Install();
        Assert(game.Inspect() == State.Current, "update");
        string config = Path.Combine(root,"options.ini");
        var bytes = File.ReadAllBytes(config);
        File.AppendAllText(config, "changed");
        Reject(() => game.StartInfo(true));
        game.Uninstall();
        Reject(game.Install);
        File.WriteAllBytes(config, bytes);
        game.Verify();
        Assert(game.Inspect() == State.Missing && File.ReadAllText(legacy) == "legacy"
            && !Path.Exists(game.Work) && Directory.GetFiles(root).Length == 28, "uninstall after base change, originals and legacy intact");
    }
}
