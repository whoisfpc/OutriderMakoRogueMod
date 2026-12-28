#requires -Version 7.6
param([switch]$SharedRunner)
# This suite owns the QA profile only. Leave TestGame ready for normal play.
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$cfg="$root/TestGame/rogue.json"
$before=if(Test-Path $cfg){(Get-FileHash $cfg).Hash}
try {
    & "$root/Build.ps1" -Audit
    try {
        & "$root/Build.ps1" -Room rm_invalid
        throw 'Invalid room accepted'
    } catch {
        if ($_.Exception.Message -ne 'Unsupported room: rm_invalid'){throw}
    }
    & "$root/Build.ps1" -Room rm_rekishi03
    try {
        & "$root/Build.ps1" -AssetTest -Smoke
        throw 'Mixed preview and QA accepted'
    } catch {
        if ($_.Exception.Message -ne 'AssetTest and Smoke are mutually exclusive'){throw}
    }
    & "$root/Build.ps1" -AssetTest
    if ($SharedRunner) {
        foreach ($room in 'rm_title','rm_rekishi03','rm_iwato01','rm_tuto04') {
            & "$root/Run.ps1" -SharedRunner -Smoke -Room $room
        }
    }
    foreach ($room in 'rm_test','rm_tuto00','rm_tuto04','rm_rekishi03','rm_iwato01','rm_title') {
        & "$root/Run.ps1" -Smoke -Room $room
    }
} finally {
    & "$root/Build.ps1"
    if ($before -and (Get-FileHash $cfg).Hash -ne $before){throw 'Local configuration changed'}
}
Write-Host 'PASS regression suite'
