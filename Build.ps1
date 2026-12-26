#requires -Version 7.6
param([switch]$Audit,[string]$Room,[switch]$Smoke)
if ($Smoke -and !$Room){$Room='rm_rekishi03'}
$saveProfile=if ($Smoke){'OutriderMakoRogueQA'} elseif ($Room){'OutriderMakoRogueQuick'} else {'OutriderMakoRogue'}
$ErrorActionPreference='Stop'
$u=(Get-Item "$PSScriptRoot/ThirdPartyTools/UndertaleModTool_v0.9.2.0-Windows").FullName
foreach($lib in 'Underanalyzer','UndertaleModLib'){[void][Reflection.Assembly]::LoadFrom("$u/$lib.dll")}
function Read-GameData($path){
    $stream=[IO.File]::OpenRead($path)
    try {return [UndertaleModLib.UndertaleIO]::Read($stream)} finally {$stream.Dispose()}
}
$game='E:\SteamLibrary\steamapps\common\Outrider Mako'
$expected='C2CD58C0638FA78F62CD6DFAECD73D2DFDA64679EFC2C45C43A2FDE80FAED3E8'
if ((Get-FileHash "$game/data.win").Hash -ne $expected){throw 'Unexpected game version. Revalidate patches first.'}
if (Get-Process OutriderMako -ErrorAction SilentlyContinue){throw 'Close Outrider Mako before testing.'}
foreach ($dir in 'Build','TestGame','Reference'){
    $folder=New-Item -ItemType Directory -Path "$PSScriptRoot/$dir" -Force
    if ($folder.Attributes -band [IO.FileAttributes]::ReparsePoint){throw "Unexpected link: $dir"}
}
$data=Read-GameData "$game/data.win"
function Write-GameData($path){
    $stream=[IO.File]::Create($path)
    try{[UndertaleModLib.UndertaleIO]::Write($stream,$data)}finally{$stream.Dispose()}
}
$ctx=[UndertaleModLib.Decompiler.GlobalDecompileContext]::new($data)
function Get-SourceText($entry){
    [Underanalyzer.Decompiler.DecompileContext]::new($ctx,$entry,$data.ToolInfo.DecompilerSettings).DecompileToString()
}
if ($Audit){
    Write-GameData "$PSScriptRoot/Build/roundtrip.win"
    if ((Get-FileHash "$PSScriptRoot/Build/roundtrip.win").Hash -ne $expected){throw 'Round trip mismatch'}
    $count=0
    foreach($entry in $data.Code){
        if ($entry.ParentEntry){continue}
        $name=$entry.Name.Content
        if($name -match '[\\/:*?"<>|]'){throw "Invalid entry: $name"}
        [IO.File]::WriteAllText("$PSScriptRoot/Reference/$name.gml",(Get-SourceText $entry))
        $count++
    }
    Write-Host "Byte-identical round trip. Decompiled $count entries."
}
# The runner uses the game name for its LocalAppData folder.
$data.GeneralInfo.Name.Content=$saveProfile
$data.GeneralInfo.FileName.Content=$saveProfile
$debug=$data.Extensions[0].Options | Where-Object {$_.Name.Content -eq 'debug'}
if ($debug.Value.Content -ne 'QXV0bw=='){throw 'Unexpected Steamworks debug option'}
$debug.Value.Content=[Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("Enabled"))
$patch=[UndertaleModLib.Compiler.CodeImportGroup]::new($data,$ctx,$data.ToolInfo.DecompilerSettings)
function Get-ModScript($name){Get-Content "$PSScriptRoot/Scripts/$name.gml" -Raw}
$target='-1'
if($Room -and !($Smoke -and $Room -eq 'rm_title')){
    $orders=@{rekishi=2;iwato=5;korou=6;yama=9;yamino=11;kaede=14;haka=17;numa=20;miya=21}
    $level=$data.Rooms | Where-Object {$_.Name.Content -ceq $Room}
    if (!$level -or $Room -cnotmatch '^rm_([a-z]+)([0-9]{2}|_boss)$' -or !$orders.ContainsKey($Matches[1]) -or $level.GameObjects.ObjectDefinition.Name.Content -notcontains 'oDev_start_loc'){throw "Unsupported room: $Room"}
    $order=$orders[$Matches[1]]
    $target=$Room
    $dev=$data.Code | Where-Object {$_.Name.Content -eq 'gml_GlobalScript_scr_dev_setup'}
    $source=(Get-SourceText $dev).Replace('rm_rekishi03',$Room).Replace('var _cur_order = 2;', "var _cur_order = $order;")
    $patch.QueueReplace($dev,$source)
}
$init=(Get-ModScript Init).Replace('__ROOM__',$target).Replace('__TEST__',$Smoke.IsPresent.ToString().ToLowerInvariant())
$patch.QueueAppend('gml_Object_o_sys_Create_0',$init)
$title=Get-ModScript Title
if($Smoke -and $Room -eq 'rm_title'){$title+=Get-ModScript MenuTest}
$patch.QueuePrepend('gml_Object_o_title_menu_Step_0',$title)
$step=(Get-ModScript Step).Replace('__RELOAD__',(Get-ModScript Reload))
if($Smoke -and $Room -ne 'rm_title'){$step+=Get-ModScript Test}
$patch.QueueAppend('gml_Object_o_sys_messagebox_mgr_Step_0',$step)
$patch.QueueAppend('gml_Object_o_sys_messagebox_mgr_Draw_64',(Get-ModScript Draw))
$patch.QueueFindReplace('gml_GlobalScript_Condition','var _dev_muteki = is_dev_muteki();','var _dev_muteki = global.rogue.god || is_dev_muteki();',$false)
$patch.QueueFindReplace('gml_GlobalScript_Tmp_TD_Muteki_Time','|| is_dev_muteki()', '|| global.rogue.god || is_dev_muteki()',$false)
$patch.QueueFindReplace('gml_GlobalScript_Dash','dir = dash_data.dir;', 'fly_spd *= global.rogue.dash; dir = dash_data.dir;', $false)
$patch.QueueFindReplace('gml_Object_o_steamworks_Create_0','steam_set_achievement(arg0);','exit;', $false)
$result=$patch.Import()
if(!$result.Successful){throw ($result.Errors | Out-String)}
Write-GameData "$PSScriptRoot/Build/rogue.win"
$data=Read-GameData "$PSScriptRoot/Build/rogue.win"
$ctx=[UndertaleModLib.Decompiler.GlobalDecompileContext]::new($data)
if ($data.Scripts.Count -ne 11019){throw "Unexpected script count. Check for added anonymous functions."}
if ($data.GeneralInfo.FileName.Content -ne $saveProfile -or $data.GeneralInfo.Name.Content -ne $saveProfile -or $data.Extensions[0].Options[2].Value.Content -ne 'RW5hYmxlZA=='){throw 'Isolation check failed'}
foreach($name in 'o_title_menu_Step_0','o_sys_Create_0','o_steamworks_Create_0'){
    $code=Get-SourceText ($data.Code | Where-Object {$_.Name.Content -eq "gml_Object_$name"})
    if($code -match '(?m)^\s*steam_set_achievement\('){throw 'Achievement call still active'}
    if($name -like 'o_title*' -and $code -notmatch 'scr_dev_setup'){throw 'Missing quick launch'}
    if($name -like 'o_sys*' -and $code -notmatch 'rogue'){throw 'Missing mod init'}
}
$test="$PSScriptRoot/TestGame"
Get-ChildItem -LiteralPath $game -File | Where-Object {$_.Name -notin 'data.win','options.ini'} | Copy-Item -Destination $test -Force
(Get-Content "$game/options.ini" -Raw).Replace('debug=Auto','debug=Enabled') | Set-Content "$test/options.ini" -NoNewline -Encoding ascii
Copy-Item "$PSScriptRoot/Build/rogue.win" "$test/data.win" -Force
if (!(Test-Path "$test/rogue.json")){
    Copy-Item "$PSScriptRoot/rogue.default.json" "$test/rogue.json"
}
Write-Host "Built $test/data.win $((Get-FileHash "$test/data.win").Hash)"
