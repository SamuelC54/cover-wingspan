# Re-exports the printable STLs and preview images from cad/wingspan_spinner_cover.scad.
# Usage (from anywhere):  powershell -File scripts\export.ps1
$ErrorActionPreference = 'Stop'
$openscad = 'C:\Program Files\OpenSCAD\openscad.com'
$root = Split-Path -Parent $PSScriptRoot
$scad = Join-Path $root 'cad\wingspan_spinner_cover.scad'
$out  = Join-Path $root 'models\generated'
$img  = Join-Path $root 'previews'

foreach ($part in 'cover', 'handle', 'test_ring') {
    Write-Host "Exporting $part.stl"
    & $openscad -o (Join-Path $out "$part.stl") -D "part=\`"$part\`"" $scad
}

Write-Host 'Rendering previews'
& $openscad -o (Join-Path $img 'assembled.png') --imgsize=1200,900 --colorscheme=Tomorrow -D 'print_orientation=false' --camera=0,0,25,60,0,30,520 $scad
& $openscad -o (Join-Path $img 'print_layout.png') --imgsize=1200,900 --colorscheme=Tomorrow --camera=20,0,25,55,0,25,620 $scad
& $openscad -o (Join-Path $img 'test_ring.png') --imgsize=1000,700 --colorscheme=Tomorrow -D 'part=\"test_ring\"' --camera=0,0,3,55,0,25,520 $scad
