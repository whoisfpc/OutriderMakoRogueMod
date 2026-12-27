# Small deterministic pixel fixture, no source game assets.
param($module)
$file=Join-Path $PSScriptRoot '../../Build/qa-strip.png'
$bitmap=[Drawing.Bitmap]::new(32,16)
try {
    for ($y=0;$y -lt 16;$y++){
        for ($x=0;$x -lt 16;$x++){
            $d=[Math]::Abs($x-8)+[Math]::Abs($y-8)
            if ($d -le 7){$bitmap.SetPixel($x,$y,[Drawing.Color]::Red)}
            if ($d -le 5){$bitmap.SetPixel($x+16,$y,[Drawing.Color]::Lime)}
        }
    }
    $bitmap.Save($file,[Drawing.Imaging.ImageFormat]::Png)
} finally { $bitmap.Dispose() }
$module.AddStrip($file,'spr_rogue_qa',2,10)
$module.AddGuiObject('o_rogue_qa','spr_rogue_qa','Tests/Assets/Draw')
