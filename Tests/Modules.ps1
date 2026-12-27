param($module,$room)
$module.AddScript('Tests/ScriptProbe','rogue_qa_probe',@(
    'RogueQaState',
    'anon@0@RogueQaState_rogue_qa_probe',
    'anon@1@RogueQaState_rogue_qa_probe',
    'rogue_qa_probe'
))
if ($room -ne 'rm_title'){& "$PSScriptRoot/../Tools/PreviewStrip.ps1" $module 'Tests/Assets/Draw'}
