using System.Text.RegularExpressions;
using UndertaleModLib;
using UndertaleModLib.Decompiler;
using Underanalyzer.Decompiler;

namespace Rogue;

public sealed partial class Module
{
    public void BuildRelease(string destination, string version)
    {
        const string profile = "OutriderMakoRogueMod";
        data.GeneralInfo.Name.Content = profile;
        data.GeneralInfo.FileName.Content = profile;
        Gameplay();
        string title = "ROGUE MOD " + version;
        Patch.QueueAppend("gml_Object_o_title_menu_Draw_64", Slot(Gml("Scripts/Release/Title"), "__TITLE__", title));
        var result = Patch.Import();
        if (!result.Successful) throw new InvalidDataException(string.Join(Environment.NewLine, result.Errors));

        using (var output = File.Open(destination, FileMode.CreateNew, FileAccess.Write))
            UndertaleIO.Write(output, data);
        using var input = File.OpenRead(destination);
        var restored = UndertaleIO.Read(input);
        Verify(restored);
        if (restored.GeneralInfo.Name.Content != profile || restored.GeneralInfo.FileName.Content != profile
            || restored.Extensions[0].Options.Single(o => o.Name.Content == "debug").Value.Content != "RW5hYmxlZA==")
            throw new InvalidDataException("Release isolation check failed");

        var checks = new Dictionary<string, string>
        {
            ["GlobalScript_Jump"] = "roguePour = true",
            ["GlobalScript_Cling"] = "roguePending && _can_pour",
            ["GlobalScript_update_v2_functions"] = "!instance_exists(o_player.dash_aim)",
            ["Object_o_title_menu_Draw_64"] = title,
            ["Object_o_steamworks_Create_0"] = "exit;"
        };
        string[] isolated = ["Object_o_title_menu_Step_0", "Object_o_player_Step_0", "Object_o_time_Step_1",
            "Object_o_sys_Create_0", "GlobalScript_Dash", "Object_o_sys_messagebox_mgr_Step_0", "GlobalScript_StateMachine"];
        var ctx = new GlobalDecompileContext(restored);
        foreach (var key in checks.Keys.Concat(isolated))
        {
            var entry = restored.Code.Single(c => c.Name.Content == "gml_" + key);
            var code = new DecompileContext(ctx, entry, restored.ToolInfo.DecompilerSettings).DecompileToString();
            if ((checks.TryGetValue(key, out var required) && !code.Contains(required)) ||
                Regex.IsMatch(code, @"(?m)^\s*steam_set_achievement\(|global\.rogue\b|qaButton|phase1\.txt"))
                throw new InvalidDataException("Release check failed: " + key);
        }
    }
}
