# The runner appends to game.log. Extract only the bytes from this launch.
function Export-MonitorEvents($path, $offset, $directory, $session) {
    if (!(Test-Path -LiteralPath $path)) {return}
    $reader=[IO.StreamReader]::new($path)
    try {
        if ($reader.BaseStream.Length -ge $offset) {$reader.BaseStream.Position=$offset}
        $events=while ($null -ne ($line=$reader.ReadLine())) {
            if ($line.StartsWith('MAKO_EVT|')) {$line}
        }
    } finally {$reader.Dispose()}
    if ($events) {
        New-Item -ItemType Directory -Path $directory -Force | Out-Null
        $out=Join-Path $directory "$session.log"
        Set-Content -LiteralPath $out -Value $events -Encoding utf8
        Write-Host "F9 events: $out"
        return $events
    }
}
