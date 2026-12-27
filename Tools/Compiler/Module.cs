using UndertaleModLib;
using UndertaleModLib.Compiler;
using UndertaleModLib.Decompiler;

namespace Rogue;

public sealed partial class Module
{
    readonly GlobalDecompileContext context;
    readonly string root;
    readonly UndertaleData data;
    readonly List<string> scripts;
    readonly List<string> globals;
    public CodeImportGroup Patch { get; }

    public Module(string root, UndertaleData data, GlobalDecompileContext context)
    {
        this.root = root;
        this.context = context;
        this.data = data;
        if (data.Scripts.Count != 11019) throw new InvalidDataException("Unexpected original script count");
        scripts = data.Scripts.Select(s => s.Name.Content).ToList();
        globals = data.GlobalInitScripts.Select(s => s.Code.Name.Content).ToList();
        Patch = new(data, context, data.ToolInfo.DecompilerSettings) { AutoCreateAssets = false };
    }

    string Gml(string path) => File.ReadAllText(Path.Combine(root, path + ".gml"));

    public void AddScript(string path, string name, string[] functions)
    {
        string entry = "gml_GlobalScript_" + name;
        if (globals.Contains(entry) || data.Code.Any(c => c.Name.Content == entry))
            throw new InvalidDataException("Duplicate entry " + entry);
        globals.Add(entry);
        foreach (string function in functions)
        {
            string id = "gml_Script_" + function;
            if (scripts.Contains(id)) throw new InvalidDataException("Duplicate function " + id);
            scripts.Add(id);
        }
        Patch.AutoCreateAssets = true;
        try { Patch.QueueReplace(entry, Gml(path)); }
        finally { Patch.AutoCreateAssets = false; }
    }

    public void Verify(UndertaleData output)
    {
        foreach (var check in assetChecks) check(output);
        if (!scripts.SequenceEqual(output.Scripts.Select(s => s.Name.Content)))
            throw new InvalidDataException("Script count, name or order mismatch");
        if (!globals.SequenceEqual(output.GlobalInitScripts.Select(s => s.Code.Name.Content)))
            throw new InvalidDataException("Global initializer mismatch");
    }
}
