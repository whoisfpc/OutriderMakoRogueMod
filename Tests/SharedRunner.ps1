# Phase 2.6A: only run a copy of the Windows runner, never Steam's executable.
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
    $music=if ($room -like 'rm_tuto*'){'bgm_tutorial$'}elseif ($room -eq 'rm_test'){'bgm_field_theme_mayoi$'}else{'bgm_field_theme_'}
    if (!($tracks -match 'bgm_title_menu$') -or ($room -ne 'rm_title' -and !($tracks -match $music))) {
        throw "Unexpected resource evidence: $tracks"
    }
    Write-Host "Shared runner: $tracks"
}
