#requires -Version 7.6
param([switch]$Audit,[string]$Room,[switch]$Smoke,[switch]$AssetTest,[switch]$SharedRunner)
if ($SharedRunner -and !$Smoke){throw 'SharedRunner requires -Smoke'}
if ($AssetTest -and $Smoke){throw 'AssetTest and Smoke are mutually exclusive'}
if ($AssetTest -and !$Room){$Room='rm_iwato01'}
if ($Smoke -and !$Room){$Room='rm_rekishi03'}
$saveProfile=if ($AssetTest){'OutriderMakoRoguePreview'} elseif ($Smoke){'OutriderMakoRogueQA'} elseif ($Room){'OutriderMakoRogueQuick'} else {'OutriderMakoRogue'}
$ErrorActionPreference='Stop'
$u=(Get-Item "$PSScriptRoot/ThirdPartyTools/UndertaleModTool_v0.9.2.0-Windows").FullName
foreach($lib in 'Underanalyzer','UndertaleModLib'){[void][Reflection.Assembly]::LoadFrom("$u/$lib.dll")}
. "$PSScriptRoot/Tools/Project.ps1"
. "$PSScriptRoot/Tools/GameData.ps1"
if ((Get-FileHash "$game/data.win").Hash -ne $expected){throw 'Unexpected game version. Revalidate patches first.'}
if (Get-Process OutriderMako -ErrorAction SilentlyContinue){throw 'Close Outrider Mako before testing.'}
foreach ($dir in 'Build','TestGame','Reference'){
    $folder=New-Item -ItemType Directory -Path "$PSScriptRoot/$dir" -Force
    if ($folder.Attributes -band [IO.FileAttributes]::ReparsePoint){throw "Unexpected link: $dir"}
}
$data=Read-GameData "$game/data.win"
$ctx=[UndertaleModLib.Decompiler.GlobalDecompileContext]::new($data)
if ($Audit){
    Write-GameData "$PSScriptRoot/Build/roundtrip.win" $data
    if ((Get-FileHash "$PSScriptRoot/Build/roundtrip.win").Hash -ne $expected){throw 'Round trip mismatch'}
    $count=0
    foreach($entry in $data.Code){
        if ($entry.ParentEntry){continue}
        $name=$entry.Name.Content
        if($name -match '[\\/:*?"<>|]'){throw "Invalid entry: $name"}
        [IO.File]::WriteAllText("$PSScriptRoot/Reference/$name.gml",(Get-SourceText $entry $ctx $data))
        $count++
    }
    Write-Host "Byte-identical round trip. Decompiled $count entries."
}
$dll=& "$PSScriptRoot/Tools/Compiler.ps1"
# Load this build by value so interactive shells neither lock nor reuse an old DLL.
$compiler=[Reflection.Assembly]::Load([IO.File]::ReadAllBytes($dll))
$module=[Activator]::CreateInstance($compiler.GetType('Rogue.Module',$true),@($PSScriptRoot,$data,$ctx))
$patch=$module.Patch
$data.GeneralInfo.Name.Content=$saveProfile
$data.GeneralInfo.FileName.Content=$saveProfile
try { $module.Development($Room,$Smoke.IsPresent,$SharedRunner.IsPresent,$AssetTest.IsPresent) }
catch { throw $_.Exception.GetBaseException() }
$result=$patch.Import()
if(!$result.Successful){throw ($result.Errors | Out-String)}
Write-GameData "$PSScriptRoot/Build/rogue.win" $data
$data=Read-GameData "$PSScriptRoot/Build/rogue.win"
$ctx=[UndertaleModLib.Decompiler.GlobalDecompileContext]::new($data)
$module.Verify($data)
if ($data.GeneralInfo.FileName.Content -ne $saveProfile -or $data.GeneralInfo.Name.Content -ne $saveProfile -or $data.Extensions[0].Options[2].Value.Content -ne 'RW5hYmxlZA=='){throw 'Isolation check failed'}
$qaRoom=$Smoke -and $Room -notmatch '^rm_(title|test|tuto\d\d)$'
$hasStrip=$qaRoom -or $AssetTest
if (($data.Sprites.Name.Content -contains 'spr_rogue_qa') -ne $hasStrip -or
    ($data.GameObjects.Name.Content -contains 'o_rogue_qa') -ne $hasStrip){
    throw 'QA asset isolation mismatch'
}
foreach ($event in 'Create_0','Draw_64'){
    $hint=Get-SourceText ($data.Code | Where-Object {$_.Name.Content -eq "gml_Object_o_tuto_$event"}) $ctx $data
    if ($hint -notmatch 'rogueHint' -or $hint -notmatch '13140'){throw "Missing tutorial hint in $event"}
}
$aimSource=Get-SourceText ($data.Code | Where-Object {$_.Name.Content -eq 'gml_GlobalScript_update_v2_functions'}) $ctx $data
if ($aimSource -notmatch 'if \(!instance_exists\(o_player\.dash_aim\)\)\s*\{\s*return false;\s*\}\s*if \(o_player\.dash_aim\.target == arg0\)'){
    throw 'Missing enemy aim guard'
}
foreach($name in 'o_title_menu_Step_0','o_sys_Create_0','o_steamworks_Create_0','o_player_Step_0','o_time_Step_1'){
    $code=Get-SourceText ($data.Code | Where-Object {$_.Name.Content -eq "gml_Object_$name"}) $ctx $data
    if($code -match '(?m)^\s*steam_set_achievement\('){throw 'Achievement call still active'}
    if ($name -in 'o_player_Step_0','o_time_Step_1'){
        if (($code -match 'qaButton') -ne $qaRoom){throw "QA input isolation mismatch in $name"}
        if ($code -notmatch 'global\.rogue\.mon'){throw "Missing monitor in $name"}
    }
    if($name -like 'o_title*' -and $code -notmatch 'scr_dev_setup'){throw 'Missing quick launch'}
    if($name -like 'o_sys*' -and $code -notmatch 'rogue'){throw 'Missing mod init'}
}
$test="$PSScriptRoot/TestGame"
Get-ChildItem -LiteralPath $game -File | Where-Object {$_.Name -notin 'data.win','options.ini'} | Copy-Item -Destination $test -Force
(Get-Content "$game/options.ini" -Raw).Replace('debug=Auto','debug=Enabled') | Set-Content "$test/options.ini" -NoNewline -Encoding ascii
Copy-Item "$PSScriptRoot/Build/rogue.win" "$test/data.win" -Force
if (!(Test-Path "$test/rogue.json")){
    Copy-Item "$PSScriptRoot/Config/rogue.json" "$test/rogue.json"
}
Write-Host "Built $test/data.win $((Get-FileHash "$test/data.win").Hash)"
