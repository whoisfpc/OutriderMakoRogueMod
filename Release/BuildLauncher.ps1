#requires -Version 7.6
param([Parameter(Mandatory)][string]$Work)
$ErrorActionPreference='Stop'
$build=Join-Path (Split-Path $PSScriptRoot) Build
$Work=(Get-Item -LiteralPath $Work).FullName
if ((Get-FileHash "$Work/RogueMod-0.1.0/base.json").Hash -ne '1E3EC1A7635A42D80BF9DB590067887B01BF12123D94AAD07BB9EDDA1C3D3E05' -or
    (Get-FileHash "$Work/Delta/RogueMod-0.1.0.omd").Hash -ne '7B2B59975C93FCF0E8371C8A15AA968EF078EB8478ADC1683A8C3C67D88C7369'){
    throw 'Unrecognized base or patch'
}
$publish="$Work/Launcher"
dotnet publish "$PSScriptRoot/Launcher/RogueLauncher.csproj" --artifacts-path "$Work/Artifacts" -o $publish -c Release -r win-x64 --self-contained true `
    "-p:PayloadDir=$Work" "-p:RestoreSources=$build/LauncherFeed" "-p:RestorePackagesPath=$build/LauncherPackages" `
    -p:DisableTransitiveFrameworkReferenceDownloads=true -p:RuntimeFrameworkVersion=10.0.16 -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true `
    -p:EnableCompressionInSingleFile=true -p:DebugType=None -p:NuGetAudit=false
if ($LASTEXITCODE -or @(Get-ChildItem $publish -Force).Count -ne 1){throw 'Single-file publish failed'}
Get-FileHash "$publish/RogueLauncher.exe" | Format-List
