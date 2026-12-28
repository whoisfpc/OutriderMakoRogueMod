#requires -Version 7.6
param([string]$Room,[switch]$Smoke,[switch]$Audit,[switch]$AssetTest,[switch]$SharedRunner)
if ($SharedRunner -and !$Smoke){throw 'SharedRunner requires -Smoke'}
$ErrorActionPreference='Stop'
. "$PSScriptRoot/Tools/Project.ps1"
. "$PSScriptRoot/Tools/Monitor.ps1"
$timer=[Diagnostics.Stopwatch]::StartNew()
$test=Join-Path $PSScriptRoot TestGame
$qa=Join-Path $env:LOCALAPPDATA OutriderMakoRogueQA
function Get-OriginalState {
    if ($SharedRunner) {
        foreach ($path in $game,"$env:LOCALAPPDATA/OutriderMakoRogueMod") {
            if (Test-Path -LiteralPath $path) {
                Get-ChildItem -LiteralPath $path -File -Recurse -Force | Get-FileHash | ForEach-Object {"$($_.Path) $($_.Hash)"}
            }
        }
    }
    $folder=Join-Path $env:LOCALAPPDATA OutriderMako
    if(Test-Path $folder){
        Get-ChildItem $folder -File -Recurse | Get-FileHash | ForEach-Object {"$($_.Path) $($_.Hash)"}
    }
    (Get-FileHash "$game/data.win").Hash
}
if ($AssetTest -and !$Room){$Room='rm_iwato01'}
if ($Smoke -and !$Room){$Room='rm_rekishi03'}
$before=@(Get-OriginalState)
& "$PSScriptRoot/Build.ps1" -Room $Room -Smoke:$Smoke -Audit:$Audit -AssetTest:$AssetTest -SharedRunner:$SharedRunner
$cwd=$test
$prefix=''
if ($SharedRunner) {
    . "$PSScriptRoot/Tests/SharedRunner.ps1"
    $layout=New-SharedLayout $game "$test/data.win"
    $test=$layout.Base
    $cwd=$layout.Cwd
    $prefix="-game `"$($layout.Win)`" "
}
$buildTime=$timer.Elapsed.TotalSeconds
$line=$Room
$start=[DateTime]::UtcNow
$log="$PSScriptRoot/Build/game.log"
$offset=if(Test-Path $log){(Get-Item $log).Length}else{0}
$session=if($Smoke){"qa-$Room"}else{"combat-"+(Get-Date -Format 'yyyyMMdd-HHmmss-fff')}
try {
    $style=if ($Smoke){'Hidden'}else{'Normal'}
    $p=Start-Process -FilePath "$test/OutriderMako.exe" -WorkingDirectory $cwd -ArgumentList "${prefix}-output `"$log`"" -WindowStyle $style -PassThru
    if ($Smoke){
        if(!$p.WaitForExit(25000)){
            [void]$p.CloseMainWindow()
            throw "Timeout. Inspect PID $($p.Id) and $log"
        }
    } else {
        Write-Host "Game running. F1 panel, F2 god, F3 HP/POW, F5 reload, F7 player, F8 pad, F9 log. Log: $log"
        $p.WaitForExit()
    }
    $events=@(Export-MonitorEvents $log $offset "$PSScriptRoot/Build/Logs" $session)
    if($p.ExitCode -ne 0){throw "Runner failed: $($p.ExitCode). See $log"}
    if ($Smoke){
        if ($SharedRunner) {
            Assert-SharedRun $layout $Room $qa $log $offset
        }
        $files=@('phase1.txt','probe.txt')
        $expected="rm_title|menu|$test\"
        if ($Room -match '^rm_(test|tuto\d\d)$'){
            $expected="$Room|practice|$test\"
        } elseif ($Room -ne 'rm_title'){
            $files+='outridermako_save1.dat'
            $patterns=@('\|START$','\|STATE\|Idle\|Jump\|','\|PRESS\|A$','\|NECTAR\|','\|TARGET\|','\|STOP$')
            if ($Room -eq 'rm_iwato01'){
                $patterns+=@('\|Jump\|Dash\|','\|Dash\|Cling\|','\|Cling\|AttackPourSyrup\|','\|NECTAR\|9$','\|WINDOW\|WAIT$','\|WINDOW\|OPEN$','\|PRESS\|Y$','\|AttackPourSyrup\|Cling\|')
                & "$PSScriptRoot/Tests/Room/AssertPour.ps1" -Events $events
            } elseif ($Room -eq 'rm_rekishi03'){
                $patterns+='\|PRESS\|Y$'
                if ($events -match '\|STATE\|Jump\|Dash\||\|STATE\|Cling\|AttackPourSyrup\|'){throw 'Unexpected shortcut without a target'}
                $patterns+='\|STATE\|Jump\|Landing\|'
            }
            foreach ($pattern in $patterns){
                if (!($events -match $pattern)){throw "Missing QA event: $pattern"}
            }
            if (($events -match '\|START$').Count -ne 1 -or $events[-1] -notmatch '\|STOP$'){throw 'Unexpected log interval'}
            $expected="$Room|1.25|$test\"
        }
        if ($SharedRunner){$files+='version_info.txt'}
        foreach ($file in $files){
            if(!(Test-Path "$qa/$file") -or (Get-Item "$qa/$file").LastWriteTimeUtc -lt $start){throw "Missing fresh $file"}
        }
        if ((Get-Content "$qa/probe.txt" -Raw) -cne 'restart|121'){throw 'Post-restart call failed'}
        $line=Get-Content "$qa/phase1.txt" -Raw
        if($line -ne $expected){throw "Unexpected receipt: $line"}
    }
} finally {
    if(Compare-Object $before @(Get-OriginalState)){throw 'Original game data or save contents changed. Inspect before retrying.'}
    if ($SharedRunner){Test-SharedLayout $layout}
}
Write-Host ("PASS {0}  Build {1:N2}s, total {2:N2}s" -f $line,$buildTime,$timer.Elapsed.TotalSeconds)
