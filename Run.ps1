#requires -Version 7.6
$ErrorActionPreference='Stop'
$timer=[Diagnostics.Stopwatch]::StartNew()
$test=Join-Path $PSScriptRoot TestGame
$receipt=Join-Path $env:LOCALAPPDATA 'OutriderMakoRogueP0/phase0.txt'
function Get-OriginalState {
    $folder=Join-Path $env:LOCALAPPDATA OutriderMako
    if(Test-Path $folder){
        Get-ChildItem $folder -File -Recurse | Get-FileHash | ForEach-Object {"$($_.Path) $($_.Hash)"}
    }
    (Get-FileHash 'E:\SteamLibrary\steamapps\common\Outrider Mako\data.win').Hash
}
$before=@(Get-OriginalState)
& "$PSScriptRoot/Build.ps1"
$buildTime=$timer.Elapsed.TotalSeconds
$start=[DateTime]::UtcNow
try {
    $p=Start-Process -FilePath "$test/OutriderMako.exe" -WorkingDirectory $test -WindowStyle Hidden -PassThru
    if(!$p.WaitForExit(20000)){throw "Timeout. Inspect PID $($p.Id)."}
    if($p.ExitCode -ne 0){throw "Runner failed: $($p.ExitCode)"}
    if(!(Test-Path $receipt) -or (Get-Item $receipt).LastWriteTimeUtc -lt $start){throw 'No fresh receipt. Check Steam redirection.'}
    $line=Get-Content $receipt -Raw
    if($line -ne "rm_title|24|$test\"){throw "Unexpected receipt: $line"}
} finally {
    if(Compare-Object $before @(Get-OriginalState)){throw 'Original game data or save contents changed. Inspect before retrying.'}
}
Write-Host ("PASS {0}  Build {1:N2}s, total {2:N2}s" -f $line,$buildTime,$timer.Elapsed.TotalSeconds)
