$game='E:\SteamLibrary\steamapps\common\Outrider Mako'
$expected='C2CD58C0638FA78F62CD6DFAECD73D2DFDA64679EFC2C45C43A2FDE80FAED3E8'
function Get-ModScript($name) {
    Get-Content "$PSScriptRoot/../$name.gml" -Raw
}
