$project="$PSScriptRoot/Compiler/RogueCompiler.csproj"
$out="$PSScriptRoot/../Build/Compiler"
dotnet build $project --artifacts-path $out --configuration Release --verbosity quiet --nologo | Out-Host
if ($LASTEXITCODE){throw 'RogueCompiler build failed'}
$dll=(Get-Item "$out/bin/RogueCompiler/release/RogueCompiler.dll").FullName
if ('Rogue.Module' -as [type] -and [Rogue.Module].Assembly.Location -ne $dll){throw 'Start a fresh PowerShell process for this compiler'}
[void][Reflection.Assembly]::LoadFrom($dll)
return $dll
