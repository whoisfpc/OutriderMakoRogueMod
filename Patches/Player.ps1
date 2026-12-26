param($patch,$data,$ctx,[switch]$Release)
if (!$Release){
    $patch.QueueFindReplace('gml_GlobalScript_Dash','dir = dash_data.dir;', 'fly_spd *= global.rogue.dash; dir = dash_data.dir;', $false)
}
# Insert after the last aerial dash branch. Fail if a new game version moves it.
$jump=$data.Code | Where-Object {$_.Name.Content -eq 'gml_GlobalScript_Jump'}
$source=Get-SourceText $jump $ctx $data
$anchor='(?m)^( +)else if \(o_input\.get_attack_main\(\)\)\r?\n\1\{[\s\S]*?^\1\}'
$match=[regex]::Matches($source,$anchor)
if ($match.Count -ne 1){throw 'Unexpected Jump attack branch'}
$patch.QueueReplace($jump,$source.Insert($match[0].Index+$match[0].Length,"`n"+(Get-ModScript Scripts/Player/QuickDash)))

$cling=$data.Code | Where-Object {$_.Name.Content -eq 'gml_GlobalScript_Cling'}
$source=Get-SourceText $cling $ctx $data
foreach ($part in @('Arrival','QuickPour')){
    $anchor=if($part -eq 'Arrival'){'onEnter = function(arg0, arg1)'}else{'if (o_input.get_interact(9)'}
    if ($source.IndexOf($anchor) -lt 0 -or $source.IndexOf($anchor) -ne $source.LastIndexOf($anchor)){throw "Unexpected Cling anchor: $part"}
    $at=$source.IndexOf($anchor)
    if ($part -eq 'Arrival'){$at=$source.IndexOf('{',$at)+1}
    $source=$source.Insert($at,"`n"+(Get-ModScript "Scripts/Player/$part")+"`n")
}
$patch.QueueReplace($cling,$source)
