param([int]$x,[int]$y,[int]$w,[int]$h,[int]$k=5,$in="comp.png")
Add-Type -AssemblyName System.Drawing
$i=[Drawing.Image]::FromFile("$PSScriptRoot/$in"); $b=[Drawing.Bitmap]::new($w*$k,$h*$k); $g=[Drawing.Graphics]::FromImage($b); $g.InterpolationMode="NearestNeighbor"; $g.PixelOffsetMode="Half"
$g.DrawImage($i,[Drawing.Rectangle]::new(0,0,$w*$k,$h*$k),[Drawing.Rectangle]::new($x,$y,$w,$h),[Drawing.GraphicsUnit]::Pixel); $b.Save("$PSScriptRoot/z.png"); $i.Dispose()
