param($module,$room,[bool]$shared)
$module.AddScript('Tests/ScriptProbe','rogue_qa_probe',@(
    'RogueQaState',
    'anon@0@RogueQaState_rogue_qa_probe',
    'anon@1@RogueQaState_rogue_qa_probe',
    'rogue_qa_probe'
))
if ($room -ne 'rm_title'){& "$PSScriptRoot/../Tools/PreviewStrip.ps1" $module 'Tests/Assets/Draw'}
if ($shared) {
    $module.Patch.QueuePrepend('gml_Object_o_sys_Create_0',(Get-Content "$PSScriptRoot/SharedBoot.gml" -Raw))
    $module.Patch.QueueAppend('gml_Object_o_title_menu_Draw_64',(Get-Content "$PSScriptRoot/SharedTitle.gml" -Raw))
    $module.Patch.QueuePrepend('gml_Object_o_sys_sound_Step_2',(Get-Content "$PSScriptRoot/SharedResources.gml" -Raw))
}
