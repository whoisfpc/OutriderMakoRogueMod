#requires -Version 7.6
param([Parameter(Mandatory)][string]$LauncherDir,[string]$OutputDir=$LauncherDir)
$ErrorActionPreference='Stop'
$dir=(Get-Item -LiteralPath $LauncherDir).FullName
. "$PSScriptRoot/../Tools/Project.ps1"
$packages=Join-Path (Split-Path $PSScriptRoot) 'Build/LauncherPackages'
$core="$packages/microsoft.netcore.app.runtime.win-x64/$($release.Runtime)"
$desktop="$packages/microsoft.windowsdesktop.app.runtime.win-x64/$($release.Runtime)"
$exe=Get-Item -LiteralPath "$dir/RogueLauncher.exe"
if ($exe.VersionInfo.ProductVersion.Split('+')[0] -cne $release.Version){throw 'Unexpected launcher version'}
$name="OutriderMako-RogueMod-$($release.Version)-win-x64"
$guide=Join-Path $OutputDir "$([guid]::NewGuid()).txt"
$files=[ordered]@{
    'RogueLauncher.exe'=$exe.FullName
    'README.txt'=$guide
    'Licenses/NETCore-LICENSE.txt'="$core/LICENSE.TXT"
    'Licenses/NETCore-THIRD-PARTY-NOTICES.txt'="$core/THIRD-PARTY-NOTICES.TXT"
    'Licenses/WindowsDesktop-LICENSE.txt'="$desktop/LICENSE"
}
# Explicit list only. The build tree also contains a complete copy of the game.
$dest=Join-Path (Get-Item -LiteralPath $OutputDir).FullName "$name.zip"
$temp="$dest.$([guid]::NewGuid()).tmp"
try {
    $text=Get-Content "$PSScriptRoot/PlayerGuide.txt" -Raw
    $text.Replace('__VERSION__',$release.Version).Replace('__GAME__',$release.GameVersion) |
        Set-Content -LiteralPath $guide -Encoding utf8BOM -NoNewline
    $zip=[IO.Compression.ZipFile]::Open($temp,'Create')
    try {
        foreach ($entry in $files.GetEnumerator()){
            $null=[IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,$entry.Value,"$name/$($entry.Key)")
        }
    } finally { $zip.Dispose() }
    $zip=[IO.Compression.ZipFile]::OpenRead($temp)
    try {
        if ($zip.Entries.Count -ne $files.Count){throw 'Unexpected ZIP contents'}
        foreach ($entry in $files.GetEnumerator()){
            $stream=$zip.GetEntry("$name/$($entry.Key)").Open()
            try { $hash=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($stream)) }
            finally { $stream.Dispose() }
            if ($hash -ne (Get-FileHash -LiteralPath $entry.Value).Hash){throw "ZIP mismatch: $($entry.Key)"}
        }
    } finally { $zip.Dispose() }
    [IO.File]::Move($temp,$dest)
} finally {
    [IO.File]::Delete($temp)
    [IO.File]::Delete($guide)
}
Get-FileHash -LiteralPath $dest | Format-List
