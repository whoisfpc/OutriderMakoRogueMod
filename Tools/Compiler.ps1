$project="$PSScriptRoot/Compiler/RogueCompiler.csproj"
$out="$PSScriptRoot/../Build/Compiler/sdk"
dotnet build $project --artifacts-path $out --configuration Release --verbosity quiet --nologo | Out-Host
if ($LASTEXITCODE){throw 'RogueCompiler build failed'}
$dll=(Get-Item "$out/bin/RogueCompiler/release/RogueCompiler.dll").FullName
return $dll
