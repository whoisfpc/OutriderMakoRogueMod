param($patch,$Room,[bool]$Smoke)
$keys=''
$press=''
if ($Smoke -and $Room -ne 'rm_title'){
    $keys=Get-ModScript Tests/Room/Monitor
    $press='if (_mon.qaButton == _n) _hit = true;'
    $patch.QueuePrepend('gml_Object_o_player_Step_0',(Get-ModScript Tests/Room/Simulate))
}
$begin=(Get-ModScript Scripts/Debug/Monitor/Begin).Replace('__QA_KEYS__',$keys).Replace('__QA_PRESS__',$press)
$patch.QueueAppend('gml_Object_o_time_Step_1',$begin)
$patch.QueueAppend('gml_Object_o_player_Step_0',(Get-ModScript Scripts/Debug/Monitor/Sample))
$anchor='dev_execute_trap_alpha(obj);'
$patch.QueueFindReplace('gml_GlobalScript_StateMachine',$anchor,($anchor+"`n"+(Get-ModScript Scripts/Debug/Monitor/Transition)),$false)
