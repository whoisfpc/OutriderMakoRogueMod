#requires -Version 7.6
param([switch]$VerifyOnly,[switch]$Delta,[switch]$Launcher)
if ($Launcher){$Delta=$true}
$ErrorActionPreference='Stop'
$repo=Split-Path $PSScriptRoot
. "$repo/Tools/Project.ps1"
if((Get-FileHash "$game/data.win").Hash -ne $expected){throw 'Wrong game version'}
$version='RogueMod-0.1.0'
$work=Join-Path "$repo/Build" ([guid]::NewGuid())
$pkg=Join-Path $work $version
$fixture=Join-Path $work Game
New-Item -ItemType Directory -Path $fixture,$pkg | Out-Null
function Write-Manifest($dir,$path){
    $hashes=[ordered]@{}
    foreach($file in Get-ChildItem -LiteralPath $dir -File){$hashes[$file.Name]=(Get-FileHash -LiteralPath $file.FullName).Hash}
    $hashes | ConvertTo-Json | Set-Content $path
}
foreach($file in Get-ChildItem -LiteralPath $game -File){
    if($file.Name -match '^(audiogroup1\.dat|(?:bgm|jingle)_[a-z_]+\.ogg|data\.win|options\.ini|OutriderMako\.exe|steam_api64\.dll|Steamworks_x64\.dll|text_(sentences|sys)\.csv)$'){
        Copy-Item -LiteralPath $file.FullName -Destination $fixture
    }
}
if(@(Get-ChildItem $fixture -File).Count -ne 28){throw 'Unexpected game file count'}
Write-Manifest $fixture "$pkg/base.json"
foreach($name in 'Tools/GameData.ps1','Scripts/Player/QuickDash.gml','Scripts/Player/Arrival.gml','Scripts/Player/QuickPour.gml','Scripts/Fixes/EnemyAim.gml','Scripts/Release/Title.gml'){
    New-Item -ItemType Directory -Path (Split-Path "$pkg/$name") -Force | Out-Null
    Copy-Item "$repo/$name" "$pkg/$name"
}
$dll=& "$repo/Tools/Compiler.ps1"
Copy-Item -LiteralPath $dll -Destination "$pkg/Tools/RogueCompiler.dll"
Copy-Item "$PSScriptRoot/Install.ps1","$PSScriptRoot/README.txt" $pkg
git -C $repo rev-parse HEAD | Set-Content "$pkg/revision.txt"
& "$pkg/Install.ps1" -GameDir $fixture -ToolDir "$repo/ThirdPartyTools/UndertaleModTool_v0.9.2.0-Windows"
Write-Manifest "$fixture/RogueMod" "$pkg/installed.json"
if ($Delta) {
    . "$repo/Release/Delta.ps1"
    $original="$fixture/data.win"
    $target="$fixture/RogueMod/data.win"
    $targetHash=(Get-FileHash $target).Hash
    if ($targetHash -ne 'D0B9DD523706C9A0D01136600E6F3112B6D331CF8E611E3CD0656C685324063C'){
        throw 'Not the verified 0.1.0 release'
    }
    $export=(New-Item -Type Directory "$work/Delta").FullName
    $patches=@(New-VerifiedDelta $original $target "$export/$version.omd" "$work/reference.win")
    if ((Get-FileHash $original).Hash -ne $expected -or (Get-FileHash $target).Hash -ne $targetHash){throw 'Fixture changed'}
    [ordered]@{version=$version;original=$expected;target=$targetHash;patches=$patches} |
        ConvertTo-Json -Depth 4 | Set-Content "$export/manifest.json"
}
& "$pkg/Install.ps1" -GameDir $fixture -Uninstall
if ($Delta){
    Write-Host "Verified experimental patches: $export"
    if ($Launcher){
        & "$PSScriptRoot/BuildLauncher.ps1" -Work $work
        & "$PSScriptRoot/PlayerZip.ps1" -LauncherDir "$work/Launcher" -OutputDir $work
    }
    return
}
if ($VerifyOnly) {
    $installed=Get-Content "$pkg/installed.json" -Raw | ConvertFrom-Json -AsHashtable
    if ($installed['data.win'] -ne 'D0B9DD523706C9A0D01136600E6F3112B6D331CF8E611E3CD0656C685324063C'){
        throw 'Release data differs from verified 0.1.0'
    }
    Write-Host 'PASS 0.1.0 install, data hash and uninstall on fixture'
    return
}
Compress-Archive "$pkg/*" "$repo/Build/$version.zip" -Force
Write-Host "Packed Build/$version.zip"
