# Maintainer-side tooling only. No UMT or game dependencies in the OMD decoder.
function Build-DeltaTool {
    $out="$PSScriptRoot/../Build/Delta"
    dotnet build "$PSScriptRoot/Delta/RogueDelta.csproj" --artifacts-path $out -c Release -v:q --nologo | Out-Host
    if ($LASTEXITCODE){throw 'Delta build failed'}
    (Get-Item "$out/bin/RogueDelta/release/RogueDelta.dll").FullName
}

function New-VerifiedDelta($basis,$target,$patch,$output) {
    if ((Test-Path -LiteralPath $patch) -or (Test-Path -LiteralPath $output)){throw 'Delta destinations must be new'}
    $expectedTarget=(Get-FileHash -LiteralPath $target).Hash
    $cli=Build-DeltaTool
    $timer=[Diagnostics.Stopwatch]::StartNew()
    dotnet $cli create $basis $target $patch
    if ($LASTEXITCODE){throw 'Delta encoding failed'}
    $encode=$timer.ElapsedMilliseconds
    $hash=(Get-FileHash -LiteralPath $patch).Hash
    $timer.Restart()
    dotnet $cli apply $basis $patch $hash $output
    if ($LASTEXITCODE){throw 'Delta decoding failed'}
    $decode=$timer.ElapsedMilliseconds
    if ((Get-FileHash -LiteralPath $output).Hash -ne $expectedTarget){throw 'Restored file differs from target'}
    $bytes=(Get-Item -LiteralPath $patch).Length
    Write-Host "PASS $([IO.Path]::GetFileName($patch)) $bytes bytes, encode ${encode}ms, decode ${decode}ms"
    [ordered]@{file=[IO.Path]::GetFileName($patch);bytes=$bytes;sha256=$hash}
}
