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
    public Installation(string root) : this(root, new HashSet<string>()) { }

    internal Installation(string root, IReadOnlySet<string> previous)
    {
        this.previous = previous;
        Root = Path.GetFullPath(root);
        Data = Path.Combine(Root, "OutriderMakoRogue.win");
        Work = Path.Combine(Root, "RogueLauncher");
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
        if (!Path.Exists(Data) && !Path.Exists(Work)) return State.Missing;
        if (!File.Exists(Data) || Link(Data) || !Directory.Exists(Work) || Link(Work)
            || !File.Exists(IdFile) || Link(IdFile) || new FileInfo(IdFile).Length != AppId.Length
            || File.ReadAllText(IdFile) != AppId) return State.Conflict;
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
        var stage = Path.Combine(Root, ".rogue-" + Guid.NewGuid().ToString("N"));
        Directory.CreateDirectory(stage);
        var next = Path.Combine(stage, "new.win");
        var id = Path.Combine(stage, "steam_appid.txt");
        try
        {
            using var patch = Asset("release.omd");
            PatchFile.Apply(Path.Combine(Root, "data.win"), patch, Delta, next);
            if (Digest(next) != Target || Inspect() != before) throw new IOException("文件校验失败。");
            RequireClosed();
            if (before == State.Older)
                File.Replace(next, Data, null);
            else
            {
                File.WriteAllText(id, AppId);
                File.Move(next, Data);
                try { Directory.Move(stage, Work); }
                catch { File.Delete(Data); throw; }
            }
        }
        finally
        {
            if (Directory.Exists(stage))
            {
                File.Delete(next);
                File.Delete(id);
                Directory.Delete(stage);
            }
        }
    }

    public void Uninstall()
    {
        RequireClosed();
        if (Inspect() is not (State.Current or State.Older)) throw new IOException("无法确认文件归属，已停止卸载。");
        if (Directory.GetFileSystemEntries(Work).Length != 1) throw new IOException("RogueLauncher 中存在其他文件，请先移出。");
        // Keep the large file recoverable until the workspace is removed.
        string backup = Data + "." + Guid.NewGuid().ToString("N");
        File.Move(Data, backup);
        try
        {
            File.Delete(IdFile);
            Directory.Delete(Work);
            File.Delete(backup);
        }
        catch
        {
            File.Move(backup, Data);
            Directory.CreateDirectory(Work);
            if (!Path.Exists(IdFile) && !Link(Work)) File.WriteAllText(IdFile, AppId);
            throw;
        }
    }

    public ProcessStartInfo StartInfo(bool mod)
    {
        RequireClosed();
        Verify();
        if (!mod) return new("steam://rungameid/" + AppId) { UseShellExecute = true };
        if (Inspect() != State.Current) throw new IOException("请先完成 Mod 安装或更新。");
        return new(Path.Combine(Root, Game)) {
            UseShellExecute = false, WorkingDirectory = Work, ArgumentList = { "-game", Data }
        };
    }
}
