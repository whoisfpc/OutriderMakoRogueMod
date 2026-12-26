#requires -Version 7.6
param([string]$Room,[switch]$Smoke,[switch]$Audit)
$ErrorActionPreference='Stop'
$timer=[Diagnostics.Stopwatch]::StartNew()
$test=Join-Path $PSScriptRoot TestGame
$qa=Join-Path $env:LOCALAPPDATA OutriderMakoRogueQA
function Get-OriginalState {
    $folder=Join-Path $env:LOCALAPPDATA OutriderMako
    if(Test-Path $folder){
        Get-ChildItem $folder -File -Recurse | Get-FileHash | ForEach-Object {"$($_.Path) $($_.Hash)"}
    }
    (Get-FileHash 'E:\SteamLibrary\steamapps\common\Outrider Mako\data.win').Hash
}
if ($Smoke -and !$Room){$Room='rm_rekishi03'}
$before=@(Get-OriginalState)
& "$PSScriptRoot/Build.ps1" -Room $Room -Smoke:$Smoke -Audit:$Audit
$buildTime=$timer.Elapsed.TotalSeconds
$line=$Room
$start=[DateTime]::UtcNow
$log="$PSScriptRoot/Build/game.log"
try {
    $style=if ($Smoke){'Hidden'}else{'Normal'}
    $p=Start-Process -FilePath "$test/OutriderMako.exe" -WorkingDirectory $test -ArgumentList "-output `"$log`"" -WindowStyle $style -PassThru
    if ($Smoke){
        if(!$p.WaitForExit(25000)){
            [void]$p.CloseMainWindow()
            throw "Timeout. Inspect PID $($p.Id) and $log"
        }
    } else {
        Write-Host "Game running. F1 panel, F2 god, F3 HP/POW, F5 reload. Log: $log"
        $p.WaitForExit()
    }
    if($p.ExitCode -ne 0){throw "Runner failed: $($p.ExitCode). See $log"}
    if ($Smoke){
        $files=@('phase1.txt')
        $expected="rm_title|menu|$test\"
        if ($Room -ne 'rm_title'){
            $files+='outridermako_save1.dat'
            $expected="$Room|1.25|$test\"
        }
        foreach ($file in $files){
            if(!(Test-Path "$qa/$file") -or (Get-Item "$qa/$file").LastWriteTimeUtc -lt $start){throw "Missing fresh $file"}
        }
        $line=Get-Content "$qa/phase1.txt" -Raw
        if($line -ne $expected){throw "Unexpected receipt: $line"}
    }
} finally {
    if(Compare-Object $before @(Get-OriginalState)){throw 'Original game data or save contents changed. Inspect before retrying.'}
}
Write-Host ("PASS {0}  Build {1:N2}s, total {2:N2}s" -f $line,$buildTime,$timer.Elapsed.TotalSeconds)
