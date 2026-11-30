$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

function New-EcoIconBitmap([int]$size) {
    $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.Clear([System.Drawing.Color]::Transparent)

    $s = $size / 256.0
    # Outer soft shadow circle
    $shadowBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(45, 16, 48, 36))
    $g.FillEllipse($shadowBrush, 16 * $s, 20 * $s, 224 * $s, 224 * $s)

    # Cream outer badge border
    $creamBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 249, 232))
    $g.FillEllipse($creamBrush, 12 * $s, 12 * $s, 232 * $s, 232 * $s)

    # Emerald sky/earth circle
    $emeraldBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 40, 135, 98))
    $g.FillEllipse($emeraldBrush, 24 * $s, 24 * $s, 208 * $s, 208 * $s)

    # Soft sky top highlight arc
    $skyBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 118, 198, 214))
    $g.FillPie($skyBrush, 24 * $s, 24 * $s, 208 * $s, 208 * $s, 180, 180)

    # Sunny circle in sky
    $sunBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 247, 206, 86))
    $g.FillEllipse($sunBrush, 152 * $s, 52 * $s, 38 * $s, 38 * $s)

    # Rolling green hill bottom
    $hillBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 76, 168, 108))
    $g.FillPie($hillBrush, 24 * $s, 24 * $s, 208 * $s, 208 * $s, 0, 180)

    # Cozy isometric-style house silhouette
    $wallBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 250, 238, 210))
    $g.FillRectangle($wallBrush, 88 * $s, 116 * $s, 80 * $s, 58 * $s)
    $roofBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 194, 102, 74))
    $roofPts = [System.Drawing.PointF[]]@(
        (New-Object System.Drawing.PointF((76 * $s), (120 * $s))),
        (New-Object System.Drawing.PointF((128 * $s), (76 * $s))),
        (New-Object System.Drawing.PointF((180 * $s), (120 * $s)))
    )
    $g.FillPolygon($roofBrush, $roofPts)
    # Door and windows
    $doorBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 138, 88, 56))
    $g.FillRectangle($doorBrush, 118 * $s, 142 * $s, 20 * $s, 32 * $s)
    $winBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 58, 126, 146))
    $g.FillRectangle($winBrush, 97 * $s, 128 * $s, 15 * $s, 15 * $s)
    $g.FillRectangle($winBrush, 144 * $s, 128 * $s, 15 * $s, 15 * $s)

    # Little tree on left
    $trunkBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 122, 82, 50))
    $g.FillRectangle($trunkBrush, 60 * $s, 146 * $s, 10 * $s, 28 * $s)
    $leafBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 52, 138, 82))
    $g.FillEllipse($leafBrush, 45 * $s, 116 * $s, 40 * $s, 40 * $s)

    # Golden outer ring stroke
    $ringPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 40, 135, 98), (7 * $s))
    $g.DrawEllipse($ringPen, 16 * $s, 16 * $s, 224 * $s, 224 * $s)

    $g.Dispose()
    return $bmp
}

$root = (Get-Location).Path
$pngPath = Join-Path $root 'game/assets/icon.png'
$icoPath = Join-Path $root 'tools/installer/EcoVille.ico'
New-Item -ItemType Directory -Force (Split-Path $icoPath) | Out-Null

$bmp256 = New-EcoIconBitmap 256
$bmp256.Save($pngPath, [System.Drawing.Imaging.ImageFormat]::Png)

# Build multi-resolution ICO with PNG-encoded frames (supported since Windows Vista)
$sizes = @(16, 32, 48, 256)
$frames = @()
foreach ($sz in $sizes) {
    $b = if ($sz -eq 256) { $bmp256 } else { New-EcoIconBitmap $sz }
    $ms = New-Object System.IO.MemoryStream
    $b.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    $frames += ,@($sz, $ms.ToArray())
    $ms.Dispose()
    if ($sz -ne 256) { $b.Dispose() }
}
$bmp256.Dispose()

$fs = [System.IO.File]::Create($icoPath)
$bw = New-Object System.IO.BinaryWriter($fs)
$bw.Write([UInt16]0) # reserved
$bw.Write([UInt16]1) # type = ICO
$bw.Write([UInt16]$frames.Count)
$offset = 6 + 16 * $frames.Count
foreach ($f in $frames) {
    $sz = $f[0]
    $bytes = $f[1]
    $dim = if ($sz -eq 256) { [Byte]0 } else { [Byte]$sz }
    $bw.Write($dim)
    $bw.Write($dim)
    $bw.Write([Byte]0)
    $bw.Write([Byte]0)
    $bw.Write([UInt16]1)
    $bw.Write([UInt16]32)
    $bw.Write([UInt32]$bytes.Length)
    $bw.Write([UInt32]$offset)
    $offset += $bytes.Length
}
foreach ($f in $frames) {
    $bw.Write([Byte[]]$f[1])
}
$bw.Dispose()
$fs.Dispose()
Write-Output 'ICON_GENERATED_OK'
