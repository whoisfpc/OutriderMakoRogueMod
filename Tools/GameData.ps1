function Read-GameData($path){
    $stream=[IO.File]::OpenRead($path)
    try {return [UndertaleModLib.UndertaleIO]::Read($stream)} finally {$stream.Dispose()}
}
function Write-GameData($path,$data){
    $stream=[IO.File]::Create($path)
    try{[UndertaleModLib.UndertaleIO]::Write($stream,$data)}finally{$stream.Dispose()}
}
function Get-SourceText($entry,$ctx,$data){
    [Underanalyzer.Decompiler.DecompileContext]::new($ctx,$entry,$data.ToolInfo.DecompilerSettings).DecompileToString()
}
