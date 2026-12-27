using System.Diagnostics;
using System.Security.Cryptography;
using System.Text.Json;
using Rogue.Delta;

namespace Rogue.Launcher;

enum State { Missing, Current, Older, Conflict }

sealed class Installation
{
    public const string Game = "OutriderMako.exe";
    public const string AppId = "1072400";
    internal const string Target = "D0B9DD523706C9A0D01136600E6F3112B6D331CF8E611E3CD0656C685324063C";
    const string Delta = "7B2B59975C93FCF0E8371C8A15AA968EF078EB8478ADC1683A8C3C67D88C7369";
    static Stream Asset(string name) => typeof(Installation).Assembly.GetManifestResourceStream(name)!;
    static readonly Dictionary<string,string> Originals = JsonSerializer.Deserialize<Dictionary<string,string>>(Asset("base.json"))!;
    readonly IReadOnlySet<string> previous;
    public readonly string Root, Data, Work, IdFile;
    public bool Legacy => Directory.Exists(Path.Combine(Root, "RogueMod"));

    // Add only hashes of previously shipped lightweight builds here.
    public Installation(string root) : this(root, new HashSet<string>(),
        Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData)) { }

    internal Installation(string root, IReadOnlySet<string> previous, string local)
    {
        this.previous = previous;
        Root = Path.TrimEndingDirectorySeparator(Path.GetFullPath(root));
        Data = Path.Combine(Root, "OutriderMakoRogue.win");
        // A child working directory makes the runner look for streamed OGGs there.
        if (!Path.IsPathFullyQualified(local)) throw new IOException("无法定位本地应用数据目录。");
        var key = SHA256.HashData(System.Text.Encoding.UTF8.GetBytes(Root.ToUpperInvariant()));
        Work = Path.Combine(local, "OutriderMakoRogueLauncher-" + Convert.ToHexString(key.AsSpan(0, 8)));
        if (Work.StartsWith(Root + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase))
            throw new IOException("启动工作目录不能位于游戏目录内。");
        IdFile = Path.Combine(Work, "steam_appid.txt");
    }

    static string Digest(string path)
    {
        using var stream = File.OpenRead(path);
        return Convert.ToHexString(SHA256.HashData(stream));
    }

    static bool Link(string path) => File.GetAttributes(path).HasFlag(FileAttributes.ReparsePoint);

    public void Verify()
    {
        if (!Directory.Exists(Root) || Link(Root)) throw new IOException("请选择实际游戏文件夹。");
        foreach (var (name, hash) in Originals)
        {
            var file = Path.Combine(Root, name);
            if (!File.Exists(file) || Link(file) || Digest(file) != hash)
                throw new IOException($"原版文件不匹配，请检查游戏目录和版本。  {name}");
        }
    }

    public State Inspect()
    {
        if (!Directory.Exists(Root) || Link(Root)) return State.Conflict;
        if (!Path.Exists(Data)) return State.Missing;
        if (!File.Exists(Data) || Link(Data)) return State.Conflict;
        string hash = Digest(Data);
        return hash == Target ? State.Current : previous.Contains(hash) ? State.Older : State.Conflict;
    }

    public static void RequireClosed()
    {
        var games = Process.GetProcessesByName("OutriderMako");
        foreach (var game in games) game.Dispose();
        if (games.Length != 0) throw new IOException("请先关闭游戏，再重试。");
    }

    public void Install()
    {
        RequireClosed();
        Verify();
        State before = Inspect();
        if (before is not (State.Missing or State.Older)) throw new IOException("安装状态已变化，请重新检查。");
        var next = Data + "." + Guid.NewGuid().ToString("N") + ".tmp";
        try
        {
            using var patch = Asset("release.omd");
            PatchFile.Apply(Path.Combine(Root, "data.win"), patch, Delta, next);
            if (Digest(next) != Target || Inspect() != before) throw new IOException("文件校验失败。");
            RequireClosed();
            if (before == State.Older)
                File.Replace(next, Data, null);
            else File.Move(next, Data);
        }
        finally { File.Delete(next); }
    }

    void CheckWorkspace()
    {
        if (!Directory.Exists(Work) || Link(Work) || Directory.GetFileSystemEntries(Work).Length != 1
            || !File.Exists(IdFile) || Link(IdFile) || new FileInfo(IdFile).Length != AppId.Length
            || File.ReadAllText(IdFile) != AppId)
            throw new IOException($"启动工作目录存在冲突，请检查 {Work}");
    }

    public void Uninstall()
    {
        RequireClosed();
        if (Inspect() is not (State.Current or State.Older)) throw new IOException("无法确认文件归属，已停止卸载。");
        if (Path.Exists(Work))
        {
            CheckWorkspace();
            File.Delete(IdFile);
            Directory.Delete(Work);
        }
        File.Delete(Data);
    }

    public ProcessStartInfo StartInfo(bool mod)
    {
        RequireClosed();
        Verify();
        if (!mod) return new("steam://rungameid/" + AppId) { UseShellExecute = true };
        if (Inspect() != State.Current) throw new IOException("请先完成 Mod 安装或更新。");
        if (!Path.Exists(Work))
        {
            Directory.CreateDirectory(Work);
            if (Link(Work)) throw new IOException("工作目录不能是链接。");
            using var output = File.Open(IdFile, FileMode.CreateNew, FileAccess.Write);
            output.Write(System.Text.Encoding.ASCII.GetBytes(AppId));
        }
        CheckWorkspace();
        return new(Path.Combine(Root, Game)) {
            UseShellExecute = false, WorkingDirectory = Work, ArgumentList = { "-game", Data }
        };
    }
}
