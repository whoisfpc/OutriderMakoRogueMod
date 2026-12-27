using System.Security.Cryptography;
using System.Text;
using Underanalyzer.Decompiler;

namespace Rogue;

public sealed partial class Module
{
    // Positions refer to the unmodified, 1-based audit listing. Never search
    // for a similar statement if the game or decompiler changes.
    void Bind(string entry, string sha256, params Edit[] edits)
    {
        var code = data.Code.Single(c => c.Name.Content == entry);
        var source = new DecompileContext(context, code, data.ToolInfo.DecompilerSettings)
            .DecompileToString().ReplaceLineEndings("\n");
        if (Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(source))) != sha256)
            throw new InvalidDataException($"Review bindings for {entry}: unexpected source");
        var lines = source.Split('\n');
        foreach (var edit in edits)
        {
            ref string line = ref lines[edit.Line - 1];
            line = edit.Mode switch {
                Position.Before => edit.Source + "\n" + line,
                Position.After => line + "\n" + edit.Source,
                Position.Replace => edit.Source,
                _ => throw new InvalidDataException(entry)
            };
        }
        Patch.QueueReplace(code, string.Join('\n', lines));
    }

    enum Position { Before, After, Replace }
    readonly record struct Edit(int Line, Position Mode, string Source);

    static string Slot(string source, string token, string value)
    {
        var pieces = source.Split(token);
        if (pieces.Length != 2) throw new InvalidDataException("Expected one template slot " + token);
        return pieces[0] + value + pieces[1];
    }
}
