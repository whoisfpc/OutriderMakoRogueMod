using Microsoft.Win32;
using System.Text.RegularExpressions;

namespace Rogue.Launcher;

static class Steam
{
    static IEnumerable<string> Values(string file, string key)
    {
        if (!File.Exists(file)) yield break;
        foreach (string line in File.ReadLines(file))
        {
            var m = Regex.Match(line, "^\\s*\"" + key + "\"\\s+\"([^\"]+)\"", RegexOptions.IgnoreCase);
            if (m.Success) yield return m.Groups[1].Value.Replace(@"\\", @"\");
        }
    }

    public static string? Detect(string? steam = null)
    {
        steam ??= Registry.GetValue(@"HKEY_CURRENT_USER\Software\Valve\Steam", "SteamPath", null) as string
            ?? Registry.GetValue(@"HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\Valve\Steam", "InstallPath", null) as string
            ?? Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86), "Steam");
        var libraries = Values(Path.Combine(steam, "steamapps", "libraryfolders.vdf"), "path");
        foreach (string library in libraries.Prepend(steam))
        {
            string apps = Path.Combine(library, "steamapps");
            foreach (var name in Values(Path.Combine(apps, $"appmanifest_{Installation.AppId}.acf"), "installdir"))
            {
                if (name != Path.GetFileName(name) || name is "." or "..") continue;
                var root = Path.Combine(apps, "common", name);
                if (File.Exists(Path.Combine(root, Installation.Game))) return Path.GetFullPath(root);
            }
        }
        return null;
    }
}
