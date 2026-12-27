#requires -Version 7.6
param([Parameter(Mandatory)][string]$GameDir,[string]$ToolDir,[switch]$Uninstall)
$ErrorActionPreference='Stop'
$root=(Get-Item -LiteralPath $GameDir).FullName
$dest=Join-Path $root RogueMod
$manifest=Get-Content "$PSScriptRoot/base.json" -Raw | ConvertFrom-Json -AsHashtable
if(Get-Process OutriderMako -ErrorAction SilentlyContinue){throw 'Close the game first'}
function Test-FileSet($folder,$hashes){
    foreach($name in $hashes.Keys){
        if($name -notmatch '^[A-Za-z0-9_]+[.](exe|dll|win|ogg|csv|dat|ini|txt)$'){throw "Invalid file: $name"}
        $file=Get-Item -LiteralPath (Join-Path $folder $name)
        if($file.LinkType -or (Get-FileHash -LiteralPath $file.FullName).Hash -ne $hashes[$name]){throw "File mismatch: $name"}
    }
}
if($Uninstall){
    $dir=Get-Item -LiteralPath $dest
    if(!$dir.PSIsContainer -or $dir.LinkType -or $dir.Parent.FullName -ne $root){throw 'Invalid mod folder'}
    $installed=Get-Content "$PSScriptRoot/installed.json" -Raw | ConvertFrom-Json -AsHashtable
    # Steamworks creates this exact ASCII App ID on first launch.
    if(Test-Path -LiteralPath "$dest/steam_appid.txt"){
        $installed['steam_appid.txt']='10EC9B18E5ACB409E314FF552025CF7FB38E379B92170AEA35D716287CE63A51'
    }
    Test-FileSet $dest $installed
    if(@(Get-ChildItem -LiteralPath $dest -Force).Count -ne $installed.Count){throw 'Extra files present. Inspect RogueMod first.'}
    foreach($name in $installed.Keys){Remove-Item -LiteralPath (Join-Path $dest $name)}
    [IO.Directory]::Delete($dest,$false)
    Write-Host 'Removed RogueMod. Saves kept.'
    return
}
if(Test-Path -LiteralPath $dest){throw 'RogueMod already exists. No overwrite.'}
Test-FileSet $root $manifest
if(!$ToolDir -or (Get-Item -LiteralPath "$ToolDir/UndertaleModLib.dll").VersionInfo.FileVersion -ne '0.9.2.0'){throw 'Specify UndertaleModTool 0.9.2.0 with -ToolDir'}
foreach($lib in 'Underanalyzer','UndertaleModLib'){[void][Reflection.Assembly]::LoadFrom("$ToolDir/$lib.dll")}
. "$PSScriptRoot/Tools/GameData.ps1"
[void][Reflection.Assembly]::LoadFrom("$PSScriptRoot/Tools/RogueCompiler.dll")
$data=Read-GameData "$root/data.win"
$ctx=[UndertaleModLib.Decompiler.GlobalDecompileContext]::new($data)
$module=[Rogue.Module]::new($PSScriptRoot,$data,$ctx)
$profile='OutriderMakoRogueMod'
$save=Join-Path $env:LOCALAPPDATA $profile
if((Test-Path -LiteralPath $save) -and (Get-Item -LiteralPath $save).LinkType){throw 'Linked save folder'}
$data.GeneralInfo.Name.Content=$profile
$data.GeneralInfo.FileName.Content=$profile
$module.Release()
$result=$module.Patch.Import()
if(!$result.Successful){throw ($result.Errors | Out-String)}
$stage=Join-Path $root ("RogueMod-stage-"+[guid]::NewGuid())
New-Item -Type Directory -Path $stage | Out-Null
Write-GameData "$stage/data.win" $data
$data=Read-GameData "$stage/data.win"
$ctx=[UndertaleModLib.Decompiler.GlobalDecompileContext]::new($data)
$module.Verify($data)
if($data.Scripts.Count -ne 11019 -or $data.GeneralInfo.Name.Content -ne $profile -or $data.GeneralInfo.FileName.Content -ne $profile -or $data.Extensions[0].Options[2].Value.Content -ne 'RW5hYmxlZA=='){throw 'Isolation check failed'}
$checks=@{
    GlobalScript_Jump='roguePour = true'
    GlobalScript_Cling='roguePending && _can_pour'
    GlobalScript_update_v2_functions='!instance_exists\(o_player\.dash_aim\)'
    Object_o_title_menu_Draw_64='ROGUE MOD 0\.1\.0'
    Object_o_steamworks_Create_0='exit;'
}
foreach($key in @($checks.Keys)+@('Object_o_title_menu_Step_0','Object_o_player_Step_0','Object_o_time_Step_1','Object_o_sys_Create_0','GlobalScript_Dash','Object_o_sys_messagebox_mgr_Step_0','GlobalScript_StateMachine')){
    $code=Get-SourceText ($data.Code | Where-Object {$_.Name.Content -eq "gml_$key"}) $ctx $data
    if(($checks.ContainsKey($key) -and $code -notmatch $checks[$key]) -or $code -match '(?m)^\s*steam_set_achievement\(|global\.rogue\b|qaButton|phase1\.txt'){throw "Release check failed: $key"}
}
foreach($name in $manifest.Keys){
    if($name -notin 'data.win','options.ini'){Copy-Item -LiteralPath "$root/$name" -Destination $stage}
}
(Get-Content "$root/options.ini" -Raw).Replace('debug=Auto','debug=Enabled') | Set-Content "$stage/options.ini" -Encoding ascii -NoNewline
'ROGUE MOD 0.1.0' | Set-Content "$stage/RogueMod.txt" -Encoding ascii
if(Test-Path "$PSScriptRoot/installed.json"){
    Test-FileSet $stage (Get-Content "$PSScriptRoot/installed.json" -Raw | ConvertFrom-Json -AsHashtable)
}
[IO.Directory]::Move($stage,$dest)
Write-Host "Installed $dest\OutriderMako.exe"
