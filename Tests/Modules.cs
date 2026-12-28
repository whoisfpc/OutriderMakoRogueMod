namespace Rogue;

public sealed partial class Module
{
    void RegisterTests(bool battle, bool shared)
    {
        AddScript("Tests/ScriptProbe", "rogue_qa_probe", [
            "RogueQaState",
            "anon@0@RogueQaState_rogue_qa_probe",
            "anon@1@RogueQaState_rogue_qa_probe",
            "rogue_qa_probe"
        ]);
        if (battle) PreviewStrip("Tests/Assets/Draw");
        if (!shared) return;
        Patch.QueuePrepend("gml_Object_o_sys_Create_0", Gml("Tests/SharedBoot"));
        Patch.QueueAppend("gml_Object_o_title_menu_Draw_64", Gml("Tests/SharedTitle"));
        Patch.QueuePrepend("gml_Object_o_sys_sound_Step_2", Gml("Tests/SharedResources"));
    }
}
