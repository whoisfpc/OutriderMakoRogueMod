#requires -Version 7.6
param([Parameter(Mandatory)][string]$Work)
$ErrorActionPreference='Stop'
$build=(Get-Item "$PSScriptRoot/../../Build").FullName
$dir=Get-Item -LiteralPath $Work
if ($dir.Parent.FullName -ne $build -or $dir.LinkType -or $dir.Name -ne ([guid]$dir.Name).ToString()){throw 'Expected Build/<guid>'}
$Work=$dir.FullName
. "$PSScriptRoot/../../Tools/Project.ps1"
$out="$Work/TestArtifacts"
dotnet build "$PSScriptRoot/LauncherTests.csproj" --artifacts-path $out -c Release "-p:PayloadDir=$Work" "-p:Version=$($release.Version)"
if ($LASTEXITCODE){throw 'Launcher test build failed'}
dotnet "$out/bin/LauncherTests/release/LauncherTests.dll" $Work
if ($LASTEXITCODE){throw 'Launcher tests failed'}
