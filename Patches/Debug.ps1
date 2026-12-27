param($patch,$Room,[bool]$Smoke)
$title=Get-ModScript Scripts/Debug/Title
if($Smoke){$title=(Get-ModScript Tests/AfterRestart)+$title}
if($Smoke -and $Room -eq 'rm_title'){$title+=Get-ModScript Tests/Menu/MenuTest}
$patch.QueuePrepend('gml_Object_o_title_menu_Step_0',$title)
$step=(Get-ModScript Scripts/Debug/Step).Replace('__RELOAD__',(Get-ModScript Scripts/Core/Reload))
if($Smoke -and $Room -ne 'rm_title'){$step+=(Get-ModScript Tests/Room/Checks)+(Get-ModScript Tests/Save/RoundTrip)}
$patch.QueueAppend('gml_Object_o_sys_messagebox_mgr_Step_0',$step)
$patch.QueueAppend('gml_Object_o_sys_messagebox_mgr_Draw_64',((Get-ModScript Scripts/Debug/Draw)+(Get-ModScript Scripts/Debug/Monitor/Draw)))
$patch.QueueFindReplace('gml_GlobalScript_Condition','var _dev_muteki = is_dev_muteki();','var _dev_muteki = global.rogue.god || is_dev_muteki();',$false)
$patch.QueueFindReplace('gml_GlobalScript_Tmp_TD_Muteki_Time','|| is_dev_muteki()', '|| global.rogue.god || is_dev_muteki()',$false)
