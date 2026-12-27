#requires -Version 7.6
param([switch]$Audit,[string]$Room,[switch]$Smoke)
if ($Smoke -and !$Room){$Room='rm_rekishi03'}
$saveProfile=if ($Smoke){'OutriderMakoRogueQA'} elseif ($Room){'OutriderMakoRogueQuick'} else {'OutriderMakoRogue'}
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
$patch=[UndertaleModLib.Compiler.CodeImportGroup]::new($data,$ctx,$data.ToolInfo.DecompilerSettings)
if ($data.Scripts.Count -ne 11019){throw 'Unexpected original script count'}
$expectedScripts = @($data.Scripts | ForEach-Object { $_.Name.Content })
if ($Smoke){
    $expectedScripts += 'gml_Script_RogueQaState','gml_Script_rogue_qa_probe'
    $patch.AutoCreateAssets=$true
    $patch.QueueReplace('gml_GlobalScript_rogue_qa_probe',(Get-ModScript Tests/ScriptProbe))
    $patch.AutoCreateAssets=$false
}
# Queue patches in a stable order, then import once.
$target=& "$PSScriptRoot/Patches/Room.ps1" $data $ctx $patch $Room $Smoke.IsPresent
& "$PSScriptRoot/Patches/Core.ps1" $data $patch $saveProfile $target $Smoke.IsPresent
& "$PSScriptRoot/Patches/Debug.ps1" $patch $Room $Smoke.IsPresent
& "$PSScriptRoot/Patches/Player.ps1" $patch $data $ctx
& "$PSScriptRoot/Patches/Fixes.ps1" $patch $data $ctx
& "$PSScriptRoot/Patches/Steam.ps1" $data $patch
& "$PSScriptRoot/Patches/Monitor.ps1" $patch $Room $Smoke.IsPresent
$result=$patch.Import()
if(!$result.Successful){throw ($result.Errors | Out-String)}
Write-GameData "$PSScriptRoot/Build/rogue.win" $data
$data=Read-GameData "$PSScriptRoot/Build/rogue.win"
$ctx=[UndertaleModLib.Decompiler.GlobalDecompileContext]::new($data)
if ($data.Scripts.Count -ne $expectedScripts.Count){throw 'Unexpected script count'}
for ($i=0; $i -lt $expectedScripts.Count; $i++){
    if ($data.Scripts[$i].Name.Content -cne $expectedScripts[$i]){throw "Unexpected script at index $i"}
}
$probeEntries=@($data.GlobalInitScripts | Where-Object {$_.Code.Name.Content -eq 'gml_GlobalScript_rogue_qa_probe'})
if ($probeEntries.Count -ne [int]$Smoke.IsPresent){throw 'QA global script isolation mismatch'}
if ($data.GeneralInfo.FileName.Content -ne $saveProfile -or $data.GeneralInfo.Name.Content -ne $saveProfile -or $data.Extensions[0].Options[2].Value.Content -ne 'RW5hYmxlZA=='){throw 'Isolation check failed'}
$qaRoom=$Smoke -and $Room -ne 'rm_title'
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
