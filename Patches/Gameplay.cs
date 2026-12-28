namespace Rogue;

public sealed partial class Module
{
    // Keep the verified 0.1.0 build's inline inventory guard until the next release.
    string QuickAction(string action, bool feedback)
    {
        var source = Slot(Gml("Scripts/Player/" + action), "__STOCK_GUARD__",
            feedback ? "" : "&& global.inventory.get_item_num(37) > 0");
        return Slot(source, "__EMPTY_FEEDBACK__", feedback ? Gml("Scripts/Player/EmptyNectar") : "");
    }

    // Shared by development and release builds.
    void Gameplay(bool previewFeatures = false)
    {
        // Jump.jumping: follow the primary attack branch.
        Bind("gml_GlobalScript_Jump", "E4F7B8294E97D555F7B2E7BFB6F48D2E2FBFEA1A241F9676994C8FBDAA9BE13B",
            new Edit(138, Position.After, QuickAction("QuickDash", previewFeatures)));
        Bind("gml_GlobalScript_Cling", "DB890A20A9914A610291F22FE85E86EEB206266CE3126CFC2EA8BD3D8048E10E",
            new Edit(9, Position.After, Gml("Scripts/Player/Arrival")),
            new Edit(66, Position.Before, Slot(QuickAction("QuickPour", previewFeatures), "__TUTORIAL_TARGET__", previewFeatures ? ", clingobj" : "")));
        // Guard the first reticle access in should_return_to_patrol_if_player_aim_to_me.
        Bind("gml_GlobalScript_update_v2_functions", "E1FC8C7C391C77AC62A18432F487E0F0D67145ECBDE254B42BFE68361E350E3C",
            new Edit(868, Position.Before, Gml("Scripts/Fixes/EnemyAim")));

        var debug = data.Extensions[0].Options.Single(o => o.Name.Content == "debug");
        if (debug.Value.Content != "QXV0bw==") throw new InvalidDataException("Unexpected Steamworks debug option");
        debug.Value.Content = "RW5hYmxlZA==";
        Bind("gml_Object_o_steamworks_Create_0", "EE26B5A35C33B1E77222BC590B9B11BDB6837FF6993A2C8DCB9C5B6BC4EA9F40",
            new Edit(25, Position.Replace, "exit;"));
    }
}
