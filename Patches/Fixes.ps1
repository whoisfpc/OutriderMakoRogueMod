param($patch,$data,$ctx)
$entry=$data.Code | Where-Object {$_.Name.Content -eq 'gml_GlobalScript_update_v2_functions'}
$source=Get-SourceText $entry $ctx $data
$anchor='if (o_player.dash_aim.target == arg0)'
$start=$source.IndexOf('function should_return_to_patrol_if_player_aim_to_me(arg0, arg1)')
$index=$source.IndexOf($anchor)
if ($start -lt 0 -or $index -lt $start -or $index -ne $source.LastIndexOf($anchor) -or
    $source.Substring($start,$index-$start) -match '(?m)^}'){
    throw 'Unexpected enemy aim check'
}
$patch.QueueReplace($entry,$source.Insert($index,(Get-ModScript Scripts/Fixes/EnemyAim).TrimEnd()+"`n    "))
