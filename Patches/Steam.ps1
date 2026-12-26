param($data,$patch)
$debug=$data.Extensions[0].Options | Where-Object {$_.Name.Content -eq 'debug'}
if ($debug.Value.Content -ne 'QXV0bw=='){throw 'Unexpected Steamworks debug option'}
$debug.Value.Content=[Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("Enabled"))

$patch.QueueFindReplace('gml_Object_o_steamworks_Create_0','steam_set_achievement(arg0);','exit;', $false)
