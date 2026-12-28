namespace Rogue;

public sealed partial class Module
{
    public void Development(string room, bool smoke, bool shared, bool assetTest)
    {
        var (target, order) = ResolveRoom(room, smoke);
        bool menu = room == "rm_title";
        bool practice = smoke && (room == "rm_test" || room.StartsWith("rm_tuto"));
        bool battle = smoke && !menu && !practice;
        if (smoke) RegisterTests(battle, shared);
        if (assetTest) PreviewStrip("Scripts/Debug/PreviewDraw");
        if (target != "-1")
            Bind("gml_GlobalScript_scr_dev_setup", "3219E6F108772B40E3CB1B21B1C510C07AD6EFE5534DADBF59547AF13128D36C",
                new Edit(8, Position.Replace, $"var _dev_start_room = {target};"),
                new Edit(10, Position.Replace, $"var _cur_order = {order};"));

        var init = Slot(Gml("Scripts/Core/Init"), "__ROOM__", target);
        init = Slot(init, "__TEST__", smoke ? "true" : "false");
        Patch.QueueAppend("gml_Object_o_sys_Create_0", init + Gml("Scripts/Debug/Monitor/Init"));

        var title = Gml("Scripts/Debug/Title");
        if (smoke) title = Gml("Tests/AfterRestart") + title;
        if (smoke && menu) title += Gml("Tests/Menu/MenuTest");
        Patch.QueuePrepend("gml_Object_o_title_menu_Step_0", title);
        var step = Slot(Gml("Scripts/Debug/Step"), "__RELOAD__", Gml("Scripts/Core/Reload"));
        if (practice)
        {
            step = Gml("Tests/Room/Practice");
            if (room == "rm_tuto04")
                Patch.QueuePrepend("gml_Object_o_player_Step_0", Gml("Tests/Room/PracticeInput"));
        }
        if (assetTest) step += Gml("Scripts/Debug/PreviewStep");
        if (battle) step += Gml("Tests/Room/Checks") + Gml("Tests/Save/RoundTrip");
        Patch.QueueAppend("gml_Object_o_sys_messagebox_mgr_Step_0", step);
        Patch.QueueAppend("gml_Object_o_sys_messagebox_mgr_Draw_64",
            Gml("Scripts/Debug/Draw") + Gml("Scripts/Debug/Monitor/Draw"));

        Bind("gml_GlobalScript_Condition", "786B80BC61B053C9440EF7D5D4DE4327A15E968CA0DF336D3E614E6144140109",
            new Edit(36, Position.Replace, "var _dev_muteki = global.rogue.god || is_dev_muteki();"));
        Bind("gml_GlobalScript_Tmp_TD_Muteki_Time", "D7C483B55C656B261C4ACD7E0945DDA401317232E9D24190AA701C09C122140E",
            new Edit(47, Position.Replace, "is_damageable = !(is_muteki || is_td_muteki_time || global.rogue.god || is_dev_muteki());"));
        Bind("gml_GlobalScript_Dash", "FD3DE7F90AF967EE8AFDFDD2E920DF67760DBB9049DF40DD3545ACD47A6DC50A",
            new Edit(48, Position.Before, "fly_spd *= global.rogue.dash;"));
        Gameplay(previewFeatures: true);
        // Only the automatic Cling branch passes a target. Reset it on every pour.
        Bind("gml_GlobalScript_AttackPourSyrup", "FC1DF057C8F95C88DDB84402B4B37150DF3737C61956C2D0098086E882493C81",
            new Edit(7, Position.Replace, "onEnter = function(arg0, arg1 = undefined)"),
            new Edit(8, Position.After, "rogueQuickTarget = arg1;"),
            new Edit(65, Position.Replace, Gml("Scripts/Player/TutorialPour")));
        Bind("gml_GlobalScript_Tuto04", "D0A118AA3528C485A3235D99E0DA4B024F356B5384CBB87FB4160C7B6F9E2AA1",
            new Edit(17, Position.Replace, "check_y: 231"),
            new Edit(19, Position.Before, "rogueQuickDone = 0;"),
            new Edit(30, Position.After, "rogueQuickDone = 0;"),
            new Edit(89, Position.Replace, Gml("Scripts/Player/TutorialTasks")));
        Bind("gml_Object_o_tuto_Create_0", "83E1A5ED9E8804B019E779599A5E6C47B4C461A8648826BAA911DA6112794C6B",
            new Edit(104, Position.After, Gml("Scripts/Player/TutorialHint")));
        Patch.QueueAppend("gml_Object_o_tuto_Draw_64", Gml("Scripts/Player/TutorialDraw"));

        if (battle) Patch.QueuePrepend("gml_Object_o_player_Step_0", Gml("Tests/Room/Simulate"));
        var begin = Slot(Gml("Scripts/Debug/Monitor/Begin"), "__QA_KEYS__", battle ? Gml("Tests/Room/Monitor") : "");
        begin = Slot(begin, "__QA_PRESS__", battle ? Gml("Tests/Room/Press") : "");
        Patch.QueueAppend("gml_Object_o_time_Step_1", begin);
        Patch.QueueAppend("gml_Object_o_player_Step_0", Gml("Scripts/Debug/Monitor/Sample"));
        Bind("gml_GlobalScript_StateMachine", "7D53BD2D652D9924D125DD1365760852846CB283EF0DB1F579DB2371C2740BC7",
            new Edit(37, Position.After, Gml("Scripts/Debug/Monitor/Transition")));
    }
}
