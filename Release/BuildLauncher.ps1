#requires -Version 7.6
param([Parameter(Mandatory)][string]$Work)
$ErrorActionPreference='Stop'
$build=Join-Path (Split-Path $PSScriptRoot) Build
$Work=(Get-Item -LiteralPath $Work).FullName
. "$PSScriptRoot/../Tools/Project.ps1"
$null=Get-SharedInputs "$Work/Game"
if ((Get-FileHash "$Work/Delta/release.omd").Hash -cne $release.Delta -or
    (Get-FileHash "$Work/release.win").Hash -cne $release.Target){throw 'Unrecognized payload'}
$publish="$Work/Launcher"
dotnet publish "$PSScriptRoot/Launcher/RogueLauncher.csproj" --artifacts-path "$Work/Artifacts" -o $publish -c Release -r win-x64 --self-contained true `
    "-p:PayloadDir=$Work" "-p:RestoreSources=$build/LauncherFeed" "-p:RestorePackagesPath=$build/LauncherPackages" `
    -p:DisableTransitiveFrameworkReferenceDownloads=true "-p:RuntimeFrameworkVersion=$($release.Runtime)" "-p:Version=$($release.Version)" -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true `
    -p:EnableCompressionInSingleFile=true -p:DebugType=None -p:NuGetAudit=false
if ($LASTEXITCODE -or @(Get-ChildItem $publish -Force).Count -ne 1){throw 'Single-file publish failed'}
Get-FileHash "$publish/RogueLauncher.exe" | Format-List
