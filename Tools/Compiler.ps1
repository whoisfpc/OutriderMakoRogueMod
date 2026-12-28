$project="$PSScriptRoot/Compiler/RogueCompiler.csproj"
$out="$PSScriptRoot/../Build/Compiler/sdk"
# The SDK writes UTF-8 into the pipe even on a GBK console.
$previousEncoding=[Console]::OutputEncoding
try {
    [Console]::OutputEncoding=[Text.UTF8Encoding]::new($false)
    dotnet build $project --artifacts-path $out --configuration Release --verbosity quiet --nologo | Out-Host
} finally {
    [Console]::OutputEncoding=$previousEncoding
}
if ($LASTEXITCODE){throw 'RogueCompiler build failed'}
$dll=(Get-Item "$out/bin/RogueCompiler/release/RogueCompiler.dll").FullName
return $dll
