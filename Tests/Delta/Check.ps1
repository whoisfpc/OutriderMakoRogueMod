#requires -Version 7.6
param([string]$G3MTool,[switch]$WindowsDelta,[string]$ReleaseData)
$ErrorActionPreference='Stop'
$repo=Split-Path (Split-Path $PSScriptRoot)
. "$repo/Release/Delta.ps1"
$cli=Build-DeltaTool
$dir=(New-Item -Type Directory "$repo/Build/Delta/$([guid]::NewGuid())").FullName

function Write-Sample($path,$pixels) {
    $file=[IO.BinaryWriter]::new([IO.File]::Open($path,[IO.FileMode]::CreateNew))
    try {
        $file.Write([Text.Encoding]::ASCII.GetBytes('FORM'))
        $file.Write([int](16+$pixels.Length+$audio.Length))
        foreach ($tag in 'TXTR','AUDO'){
            $file.Write([Text.Encoding]::ASCII.GetBytes($tag))
            if ($tag -eq 'TXTR'){$file.Write($pixels.Length); $file.Write($pixels)}
            else {$file.Write($audio.Length); $file.Write($audio)}
        }
    } finally {$file.Dispose()}
}
function Assert-Refused($source,$patch,$hash,$message) {
    $result=dotnet $cli apply $source $patch $hash "$dir/rejected.win" 2>&1
    if ($LASTEXITCODE -ne 1 -or "$result" -notlike "*$message*" -or
        (Test-Path "$dir/rejected.win") -or (Get-ChildItem $dir -Filter '*.tmp')){throw "Failure check: $result"}
    Write-Host "PASS rejected $message"
}
$random=[Random]::new(26)
$audio=[byte[]]::new(4MB)
$pixels=[byte[]]::new(2MB+3)
$random.NextBytes($audio)
$random.NextBytes($pixels)
$src="$dir/base.win"
$mod="$dir/target.win"
Write-Sample $src ([byte[]]@(1,2,3))
Write-Sample $mod $pixels
$omd="$dir/test.omd"
$info=New-VerifiedDelta $src $mod $omd "$dir/roundtrip.win"
if ($info.bytes -gt 2200000){throw 'Unchanged AUDO was not reused'}
$again=New-VerifiedDelta $src $mod "$dir/again.omd" "$dir/again.win"
if ($again.sha256 -ne $info.sha256){throw 'Non-deterministic encoding'}
Assert-Refused $mod $omd $info.sha256 'Wrong original data'
$bytes=[IO.File]::ReadAllBytes($omd)
$bytes[36]=$bytes[36] -bxor 1
$bad="$dir/bad.omd"
[IO.File]::WriteAllBytes($bad,$bytes)
Assert-Refused $src $bad $info.sha256 'Wrong patch hash'
Assert-Refused $src $bad (Get-FileHash $bad).Hash 'Wrong restored data'
$before=(Get-FileHash $src).Hash
$failure=dotnet $cli apply $src $omd $info.sha256 $src 2>&1
if ($LASTEXITCODE -ne 1 -or "$failure" -notlike '*already exists*' -or (Get-FileHash $src).Hash -ne $before){throw 'Overwrite guard failed'}
Write-Host 'PASS no overwrite'

# Truncation with a recalculated transport hash still must fail in the decoder.
[IO.File]::WriteAllBytes($bad,$bytes[0..120])
$failure=dotnet $cli apply $src $bad (Get-FileHash $bad).Hash "$dir/truncated.win" 2>&1
if ($LASTEXITCODE -ne 1 -or (Test-Path "$dir/truncated.win") -or (Get-ChildItem $dir -Filter '*.tmp')){
    throw "Truncation check failed: $failure"
}
Write-Host 'PASS truncated data'

if ($G3MTool -or $WindowsDelta){
    # Use only fixtures from a verified build, never installed game data.
    if ($WindowsDelta){Add-Type -Path "$PSScriptRoot/WindowsDelta.cs"}
    $basis="$repo/Build/Shared Runner/Game/data.win"
    . "$repo/Tools/Project.ps1"
    if ((Get-FileHash $basis).Hash -ne $expected){throw 'Wrong base fixture'}
    foreach ($sample in 'release','battle'){
        if ($sample -eq 'release' -and !$ReleaseData){continue}
        $target=if ($sample -eq 'release'){$ReleaseData}else{"$repo/Build/Shared Runner/Game/Rogue QA.win"}
        if ($sample -eq 'release' -and (Get-FileHash $target).Hash -ne 'D0B9DD523706C9A0D01136600E6F3112B6D331CF8E611E3CD0656C685324063C'){throw 'Wrong release fixture'}
        $path="$dir/$sample"
        $null=New-VerifiedDelta $basis $target "$path.omd" "$path.omd.win"
        if ($G3MTool){$null=New-VerifiedDelta $basis $target "$path.xdelta" "$path.xdelta.win" $G3MTool}
        if ($WindowsDelta){
            $timer=[Diagnostics.Stopwatch]::StartNew()
            [Rogue.Delta.WindowsDelta]::Create($basis,$target,"$path.pa")
            $encode=$timer.ElapsedMilliseconds
            $timer.Restart()
            [Rogue.Delta.WindowsDelta]::Apply($basis,"$path.pa","$path.pa.win")
            $decode=$timer.ElapsedMilliseconds
            if ((Get-FileHash "$path.pa.win").Hash -ne (Get-FileHash $target).Hash){throw 'MSDelta mismatch'}
            Write-Host "PASS $sample MSDelta $((Get-Item "$path.pa").Length) bytes, encode ${encode}ms, decode ${decode}ms"
        }
    }
}
