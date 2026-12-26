#requires -Version 7.6
param([switch]$Audit)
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
$data.GeneralInfo.Name.Content='OutriderMakoRogueP0'
$data.GeneralInfo.FileName.Content='OutriderMakoRogueP0'
$debug=$data.Extensions[0].Options | Where-Object {$_.Name.Content -eq 'debug'}
if ($debug.Value.Content -ne 'QXV0bw=='){throw 'Unexpected Steamworks debug option'}
$debug.Value.Content=[Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("Enabled"))
$patch=[UndertaleModLib.Compiler.CodeImportGroup]::new($data,$ctx,$data.ToolInfo.DecompilerSettings)
$patch.QueueFindReplace('gml_Object_o_sys_Create_0','alarm[1] = 10;', 'alarm[1] = 24; global.rogue_boot_delay = alarm[1];', $false)
$patch.QueueReplace('gml_Object_o_title_menu_Step_0',(Get-Content "$PSScriptRoot/Probe.gml" -Raw))
$patch.QueueFindReplace('gml_Object_o_steamworks_Create_0','steam_set_achievement(arg0);','exit;', $false)
$result=$patch.Import()
if(!$result.Successful){throw ($result.Errors | Out-String)}
Write-GameData "$PSScriptRoot/Build/probe.win"
$data=Read-GameData "$PSScriptRoot/Build/probe.win"
$ctx=[UndertaleModLib.Decompiler.GlobalDecompileContext]::new($data)
if ($data.GeneralInfo.Name.Content -ne 'OutriderMakoRogueP0' -or $data.Extensions[0].Options[2].Value.Content -ne 'RW5hYmxlZA=='){throw 'Isolation check failed'}
foreach($name in 'o_title_menu_Step_0','o_sys_Create_0','o_steamworks_Create_0'){
    $code=Get-SourceText ($data.Code | Where-Object {$_.Name.Content -eq "gml_Object_$name"})
    if($code -match '(?m)^\s*steam_set_achievement\('){throw 'Achievement call still active'}
    if($name -like 'o_title*' -and $code -notmatch 'phase0.txt'){throw 'Missing probe'}
    if($name -like 'o_sys*' -and $code -notmatch 'alarm\[1\] = 24;'){throw 'Missing delay patch'}
}
$test="$PSScriptRoot/TestGame"
Get-ChildItem -LiteralPath $game -File | Where-Object {$_.Name -notin 'data.win','options.ini'} | Copy-Item -Destination $test -Force
(Get-Content "$game/options.ini" -Raw).Replace('debug=Auto','debug=Enabled') | Set-Content "$test/options.ini" -NoNewline -Encoding ascii
Copy-Item "$PSScriptRoot/Build/probe.win" "$test/data.win" -Force
Write-Host "Built $test/data.win $((Get-FileHash "$test/data.win").Hash)"
