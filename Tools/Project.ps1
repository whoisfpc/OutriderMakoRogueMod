$game='E:\SteamLibrary\steamapps\common\Outrider Mako'
$release=Get-Content "$PSScriptRoot/../Release/Release.json" -Raw | ConvertFrom-Json -AsHashtable
$expected=$release.Originals['data.win']
if ($release.Version -cnotmatch '^\d+\.\d+\.\d+$' -or $release.Runtime -cnotmatch '^\d+\.\d+\.\d+$' -or
    $release.Originals.Count -ne 28 -or !$expected){throw 'Invalid release manifest'}
foreach ($digest in @($release.Target,$release.Delta)+@($release.Previous)+@($release.Originals.Values)){
    if ($digest -cnotmatch '^[0-9A-F]{64}$'){throw "Invalid release digest: $digest"}
}

function Get-SharedInputs([string]$folder) {
    $files=@(Get-ChildItem -LiteralPath $folder -File | Where-Object {
        $_.Name -match '^(audiogroup1\.dat|(?:bgm|jingle)_[a-z_]+\.ogg|data\.win|options\.ini|OutriderMako\.exe|steam_api64\.dll|Steamworks_x64\.dll|text_(sentences|sys)\.csv)$'
    })
    if ($files.Count -ne $release.Originals.Count){throw "Unexpected game file count: $folder"}
    foreach ($file in $files){
        if ($file.LinkType -or (Get-FileHash -LiteralPath $file.FullName).Hash -cne $release.Originals[$file.Name]){
            throw "Unverified game input: $($file.FullName)"
        }
    }
    return $files
}
