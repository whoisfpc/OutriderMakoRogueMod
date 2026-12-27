# Maintainer-side tooling only. No UMT or game dependencies in the OMD decoder.
function Build-DeltaTool {
    $out="$PSScriptRoot/../Build/Delta"
    dotnet build "$PSScriptRoot/Delta/RogueDelta.csproj" --artifacts-path $out -c Release -v:q --nologo | Out-Host
    if ($LASTEXITCODE){throw 'Delta build failed'}
    (Get-Item "$out/bin/RogueDelta/release/RogueDelta.dll").FullName
}

function New-VerifiedDelta($basis,$target,$patch,$output,[string]$G3MTool) {
    if ((Test-Path -LiteralPath $patch) -or (Test-Path -LiteralPath $output)){throw 'Delta destinations must be new'}
    $expectedTarget=(Get-FileHash -LiteralPath $target).Hash
    if (!$G3MTool){$cli=Build-DeltaTool}
    $timer=[Diagnostics.Stopwatch]::StartNew()
    if ($G3MTool){
        # Suppress VCD_APPHEADER, which otherwise contains local absolute paths.
        & $G3MTool execute xdelta -- -e -9 -A -s $basis $target $patch | Out-Host
    } else {
        dotnet $cli create $basis $target $patch
    }
    if ($LASTEXITCODE){throw 'Delta encoding failed'}
    $encode=$timer.ElapsedMilliseconds
    $hash=(Get-FileHash -LiteralPath $patch).Hash
    if ($G3MTool){
        $header=Get-Content -LiteralPath $patch -AsByteStream -TotalCount 5
        if ($header.Count -ne 5 -or ($header[0..3] -join ',') -ne '214,195,196,0' -or ($header[4] -band 4)){
            throw 'Expected VCDIFF without application header'
        }
    }
    $timer.Restart()
    if ($G3MTool){
        & $G3MTool xpatch apply $basis $patch $output --json | Out-Host
    } else {
        dotnet $cli apply $basis $patch $hash $output
    }
    if ($LASTEXITCODE){throw 'Delta decoding failed'}
    $decode=$timer.ElapsedMilliseconds
    if ((Get-FileHash -LiteralPath $output).Hash -ne $expectedTarget){throw 'Restored file differs from target'}
    $bytes=(Get-Item -LiteralPath $patch).Length
    Write-Host "PASS $([IO.Path]::GetFileName($patch)) $bytes bytes, encode ${encode}ms, decode ${decode}ms"
    [ordered]@{file=[IO.Path]::GetFileName($patch);bytes=$bytes;sha256=$hash}
}
