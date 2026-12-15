# Ally Handheld — dessine ally-handheld.ico (un « A » blanc sur un cercle orange) en 256, 64, 48, 32 et 16 px.
# Comme les icônes de Windows : 256 px en PNG, les autres en bitmap 32 bits (lus par tous les programmes,
# y compris System.Drawing qu'utilise le lanceur).
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File outils\faire-icone.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$sortie = Join-Path (Split-Path -Parent $PSScriptRoot) 'ally-handheld.ico'
$orange = [System.Drawing.Color]::FromArgb(255, 106, 61)

function New-Dessin([int]$s) {
    $bmp = New-Object System.Drawing.Bitmap($s, $s, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'; $g.Clear([System.Drawing.Color]::Transparent)
    $m = [math]::Max(1, $s / 32)
    $g.FillEllipse((New-Object System.Drawing.SolidBrush($orange)), [float]($m / 2), [float]($m / 2), [float]($s - $m), [float]($s - $m))
    $police = New-Object System.Drawing.Font('Segoe UI Black', [float]($s * 0.5), [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
    $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
    $g.DrawString('A', $police, [System.Drawing.Brushes]::White, (New-Object System.Drawing.RectangleF(0, [float]($s * 0.03), $s, $s)), $sf)
    $g.Dispose()
    $bmp
}

# Bitmap d'icône : en-tête BITMAPINFOHEADER (hauteur doublée), pixels BGRA de bas en haut, masque AND vide.
function ConvertTo-Dib($bmp) {
    $s = $bmp.Width
    $zone = $bmp.LockBits((New-Object System.Drawing.Rectangle(0, 0, $s, $s)), 'ReadOnly', [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $pix = New-Object byte[] ($s * $s * 4)
    [System.Runtime.InteropServices.Marshal]::Copy($zone.Scan0, $pix, 0, $pix.Length)
    $bmp.UnlockBits($zone)
    $ligneMasque = [int][math]::Ceiling($s / 32) * 4
    $ms = New-Object System.IO.MemoryStream
    $w = New-Object System.IO.BinaryWriter($ms)
    $w.Write([uint32]40); $w.Write([int32]$s); $w.Write([int32]($s * 2)); $w.Write([uint16]1); $w.Write([uint16]32)
    $w.Write([uint32]0); $w.Write([uint32]($pix.Length + $ligneMasque * $s)); $w.Write([int32]0); $w.Write([int32]0); $w.Write([uint32]0); $w.Write([uint32]0)
    for ($y = $s - 1; $y -ge 0; $y--) { $w.Write($pix, $y * $s * 4, $s * 4) }
    $w.Write((New-Object byte[] ($ligneMasque * $s)))
    $w.Flush()
    # La virgule rend le tableau entier (sinon PowerShell le découpe octet par octet).
    return , $ms.ToArray()
}

$images = foreach ($s in 256, 64, 48, 32, 16) {
    $bmp = New-Dessin $s
    if ($s -eq 256) { $ms = New-Object System.IO.MemoryStream; $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png); $data = $ms.ToArray() }
    else { [byte[]]$data = ConvertTo-Dib $bmp }
    $bmp.Dispose()
    [pscustomobject]@{ Taille = $s; Data = $data }
}

# En-tête ICO, une entrée de 16 octets par taille, puis les images à la suite.
$f = New-Object System.IO.MemoryStream
$w = New-Object System.IO.BinaryWriter($f)
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$images.Count)
$position = 6 + 16 * $images.Count
foreach ($i in $images) {
    $c = if ($i.Taille -ge 256) { 0 } else { $i.Taille }   # 0 veut dire 256
    $w.Write([byte]$c); $w.Write([byte]$c); $w.Write([byte]0); $w.Write([byte]0)
    $w.Write([uint16]1); $w.Write([uint16]32); $w.Write([uint32]$i.Data.Length); $w.Write([uint32]$position)
    $position += $i.Data.Length
}
foreach ($i in $images) { $w.Write($i.Data) }
$w.Flush()
[IO.File]::WriteAllBytes($sortie, $f.ToArray())
Write-Host "icône : $sortie ($([math]::Round($f.Length / 1KB)) Ko, $($images.Count) tailles)"
