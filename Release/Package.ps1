#requires -Version 7.6
[CmdletBinding(DefaultParameterSetName='Player')]
param(
    [Parameter(ParameterSetName='Verify')][switch]$VerifyOnly,
    [Parameter(ParameterSetName='Delta')][switch]$Delta,
    [Parameter(ParameterSetName='Player')][switch]$Launcher
)
$ErrorActionPreference='Stop'
$repo=Split-Path $PSScriptRoot
. "$repo/Tools/Project.ps1"
if (Get-Process OutriderMako -ErrorAction SilentlyContinue){throw 'Close the game first'}
$save="$env:LOCALAPPDATA/OutriderMakoRogueMod"
if ((Test-Path -LiteralPath $save) -and (Get-Item -LiteralPath $save).LinkType){throw 'Linked save folder'}
$umt="$repo/ThirdPartyTools/UndertaleModTool_v0.9.2.0-Windows"
if ((Get-Item "$umt/UndertaleModLib.dll").VersionInfo.FileVersion -ne '0.9.2.0'){throw 'Unexpected UMT version'}
foreach ($lib in 'Underanalyzer','UndertaleModLib'){[void][Reflection.Assembly]::LoadFrom("$umt/$lib.dll")}
. "$repo/Tools/GameData.ps1"

$inputs=Get-SharedInputs $game
$work=Join-Path "$repo/Build" ([guid]::NewGuid())
$fixture=New-Item -ItemType Directory -Path "$work/Game"
foreach ($file in $inputs){Copy-Item -LiteralPath $file.FullName -Destination $fixture.FullName}
$null=Get-SharedInputs $fixture.FullName
$original="$work/Game/data.win"
$target="$work/release.win"
$dll=& "$repo/Tools/Compiler.ps1"
$compiler=[Reflection.Assembly]::Load([IO.File]::ReadAllBytes($dll))
$data=Read-GameData $original
$ctx=[UndertaleModLib.Decompiler.GlobalDecompileContext]::new($data)
$module=[Activator]::CreateInstance($compiler.GetType('Rogue.Module',$true),@($repo.PSObject.BaseObject,$data,$ctx))
$module.BuildRelease($target,$release.Version)
$hash=(Get-FileHash $target).Hash
if ($hash -cne $release.Target){throw "Unverified release $target SHA256 $hash"}
Write-Host "PASS release $($release.Version) readback and SHA256 $hash"
Write-Host "Work: $work"
if ($VerifyOnly){return}

. "$PSScriptRoot/Delta.ps1"
$export=(New-Item -Type Directory "$work/Delta").FullName
$patch=New-VerifiedDelta $original $target "$export/release.omd" "$work/reference.win"
if ($patch.sha256 -cne $release.Delta){throw "Unverified patch $export SHA256 $($patch.sha256)"}
if ((Get-FileHash $original).Hash -cne $expected -or (Get-FileHash $target).Hash -cne $hash){throw 'Fixture changed'}
[ordered]@{version=$release.Version;original=$expected;target=$hash;patches=@($patch)} |
    ConvertTo-Json -Depth 4 | Set-Content "$export/manifest.json"
if ($Delta){return}
& "$PSScriptRoot/BuildLauncher.ps1" -Work $work
& "$PSScriptRoot/PlayerZip.ps1" -LauncherDir "$work/Launcher" -OutputDir $work
