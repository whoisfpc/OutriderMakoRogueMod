# Phase 2.6A: only run a copy of the Windows runner, never Steam's executable.
function Get-SharedInputs([string]$folder) {
    $files = @(Get-ChildItem -LiteralPath $folder -File | Where-Object {
        $_.Name -match '^(audiogroup1\.dat|(?:bgm|jingle)_[a-z_]+\.ogg|data\.win|options\.ini|OutriderMako\.exe|steam_api64\.dll|Steamworks_x64\.dll|text_(sentences|sys)\.csv)$'
    } | Sort-Object Name -CaseSensitive -Culture en-US)
    # SHA-256 of the 28 verified 1.396.3.0 manifest rows, LF separated, no final LF.
    $rows = foreach ($file in $files) {
        if ($file.LinkType) {throw "Linked input: $file"}
        "$($file.Name) $((Get-FileHash -LiteralPath $file.FullName).Hash)"
    }
    $hash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes(($rows -join "`n"))))
    if ($files.Count -ne 28 -or $hash -ne '532067FF8895F44785F30854AF478F301ECA69525DBC9550DD5145D57C7401C4') {
        throw "Unverified shared runner inputs: $folder"
    }
    return $files
}

function Test-SharedLayout($layout) {
    $null = Get-SharedInputs $layout.Base
    if (@(Get-ChildItem -LiteralPath $layout.Base -Force).Count -ne 29 -or
        @(Get-ChildItem -LiteralPath $layout.Cwd -Force).Count -ne 1 -or
        (Get-FileHash -LiteralPath $layout.Win).Hash -ne $layout.Hash -or
        (Get-FileHash -LiteralPath "$($layout.Cwd)/steam_appid.txt").Hash -ne '10EC9B18E5ACB409E314FF552025CF7FB38E379B92170AEA35D716287CE63A51') {
        throw 'Shared runner layout changed'
    }
}

function New-SharedLayout($game,$qaData) {
    $inputs = Get-SharedInputs $game
    $work = [IO.Path]::GetFullPath("$PSScriptRoot/../Build/Shared Runner")
    $base = Join-Path $work 'Game'
    $cwd = Join-Path $work 'Launcher'
    foreach ($dir in $work,$base,$cwd) {
        $item = New-Item -ItemType Directory -Path $dir -Force
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {throw "Linked directory: $dir"}
    }
    foreach ($file in $inputs) {
        $dest = Join-Path $base $file.Name
        if (!(Test-Path -LiteralPath $dest)) {[IO.File]::Copy($file.FullName,$dest)}
    }
    $appId = Join-Path $cwd 'steam_appid.txt'
    if (!(Test-Path -LiteralPath $appId)) {[IO.File]::WriteAllText($appId,'1072400')}
    $win = Join-Path $base 'Rogue QA.win'
    $temp = Join-Path $work ([guid]::NewGuid())
    # Launch the recovered file, not the compiler output. Never use the installed game as a destination.
    . "$PSScriptRoot/../Release/Delta.ps1"
    $null=New-VerifiedDelta "$base/data.win" $qaData "$temp.omd" $temp
    [IO.File]::Move($temp,$win,$true)
    $layout = [pscustomobject]@{Base=$base; Cwd=$cwd; Win=$win; Hash=(Get-FileHash $qaData).Hash}
    Test-SharedLayout $layout
    return $layout
}

function Assert-SharedRun($layout,$room,$qa,$log,$offset) {
    $reader = [IO.StreamReader]::new($log)
    try {
        $reader.BaseStream.Position = $offset
        $lines = $reader.ReadToEnd() -split '\r?\n'
    } finally { $reader.Dispose() }
    $boots = @($lines -match '^QA boot \|')
    if ($boots.Count -lt 2 -or ($boots -ne "QA boot | $qa\")) {throw "Unexpected initial or restart save root: $boots"}
    $marker = "QA title marker | $($layout.Base)\ | $qa\"
    if ($lines -notcontains $marker) {throw "Missing QA title or wrong save path: $marker"}
    if (!($lines -match 'is_steam_api_available = 1')) {throw 'Steam integration not ready'}
    $tracks = @($lines -match '^QA resources \| 1292 \| 1206 \| bgm_')
    if (!($tracks -match 'bgm_title_menu$') -or ($room -ne 'rm_title' -and !($tracks -match 'bgm_field_theme_'))) {
        throw "Unexpected resource evidence: $tracks"
    }
    Write-Host "Shared runner: $tracks"
}
