param($data,$patch,$saveProfile,$target,[bool]$Smoke)
# The runner uses the game name for its LocalAppData folder.
$data.GeneralInfo.Name.Content=$saveProfile
$data.GeneralInfo.FileName.Content=$saveProfile
$init=(Get-ModScript Scripts/Core/Init).Replace('__ROOM__',$target).Replace('__TEST__',$Smoke.ToString().ToLowerInvariant())
$init+=(Get-ModScript Scripts/Debug/Monitor/Init)
$patch.QueueAppend('gml_Object_o_sys_Create_0',$init)
