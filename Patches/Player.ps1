param($patch)
$patch.QueueFindReplace('gml_GlobalScript_Dash','dir = dash_data.dir;', 'fly_spd *= global.rogue.dash; dir = dash_data.dir;', $false)
