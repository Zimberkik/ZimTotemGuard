Add-Type -AssemblyName System.Drawing

$S = 512
$bmp = New-Object System.Drawing.Bitmap($S, $S, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias
$g.Clear([System.Drawing.Color]::Transparent)

function New-RoundPath([double]$x, [double]$y, [double]$w, [double]$h, [double]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
    return $p
}

function New-LinGrad([double]$x1, [double]$y1, [double]$x2, [double]$y2, [string]$c1, [string]$c2) {
    $b = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.PointF($x1, $y1)),
        (New-Object System.Drawing.PointF($x2, $y2)),
        [System.Drawing.ColorTranslator]::FromHtml($c1),
        [System.Drawing.ColorTranslator]::FromHtml($c2))
    return $b
}

# ---------- background ----------
$bgPath = New-RoundPath 8 8 496 496 104
$bgBrush = New-LinGrad 8 8 504 504 '#2A3149' '#0C0F18'
$g.FillPath($bgBrush, $bgPath)

# soft glow behind the totem
$glow = New-Object System.Drawing.Drawing2D.GraphicsPath
$glow.AddEllipse(96, 60, 320, 400)
$glowBrush = New-Object System.Drawing.Drawing2D.PathGradientBrush($glow)
$glowBrush.CenterColor = [System.Drawing.Color]::FromArgb(70, 255, 200, 90)
$glowBrush.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 255, 200, 90))
$g.FillPath($glowBrush, $glow)

# inner border
$borderPath = New-RoundPath 20 20 472 472 92
$borderPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(90, 255, 214, 120), 3)
$g.DrawPath($borderPen, $borderPath)

# ---------- totem body ----------
$gold = New-LinGrad 148 96 364 400 '#FFE79A' '#B8770F'
$goldDark = New-LinGrad 148 96 364 400 '#E9B94E' '#8A5606'

# arms
foreach ($ax in 140, 316) {
    $p = New-RoundPath $ax 244 56 112 18
    $g.FillPath($goldDark, $p)
    $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(160, 90, 55, 8), 2)
    $g.DrawPath($pen, $p)
}

# torso
$torso = New-RoundPath 196 216 120 196 22
$g.FillPath($gold, $torso)
$g.DrawPath((New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(170, 120, 75, 10), 3)), $torso)

# torso stripes
$stripePen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(120, 120, 75, 10), 6)
$g.DrawLine($stripePen, 210, 300, 302, 300)
$g.DrawLine($stripePen, 210, 336, 302, 336)

# head
$head = New-RoundPath 168 92 176 124 26
$g.FillPath($gold, $head)
$g.DrawPath((New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(170, 120, 75, 10), 3)), $head)

# eyes glow
$eyeGlow = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(90, 124, 255, 178))
$g.FillEllipse($eyeGlow, 176, 128, 88, 72)
$g.FillEllipse($eyeGlow, 248, 128, 88, 72)

$eyeBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    (New-Object System.Drawing.PointF(0, 136)), (New-Object System.Drawing.PointF(0, 180)),
    [System.Drawing.ColorTranslator]::FromHtml('#C9FFDF'),
    [System.Drawing.ColorTranslator]::FromHtml('#25C46A'))
$g.FillRectangle($eyeBrush, 196, 136, 40, 44)
$g.FillRectangle($eyeBrush, 276, 136, 40, 44)

# ---------- lock ----------
# shadow
$lockShadow = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(110, 0, 0, 0))
$g.FillEllipse($lockShadow, 340, 440, 152, 40)

# shackle
$shacklePen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#FFE9A8'), 20)
$g.DrawArc($shacklePen, 366, 316, 104, 104, 180, 180)

# lock body
$lockBody = New-RoundPath 344 372 148 116 26
$lockBrush = New-LinGrad 344 372 492 488 '#FFD972' '#C48413'
$g.FillPath($lockBrush, $lockBody)
$g.DrawPath((New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(200, 90, 55, 8), 4)), $lockBody)

# keyhole
$keyBrush = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#3A2405'))
$g.FillEllipse($keyBrush, 406, 404, 24, 24)
$keyPath = New-Object System.Drawing.Drawing2D.GraphicsPath
$keyPath.AddPolygon(@(
    (New-Object System.Drawing.PointF(412, 422)),
    (New-Object System.Drawing.PointF(424, 422)),
    (New-Object System.Drawing.PointF(427, 458)),
    (New-Object System.Drawing.PointF(409, 458))
))
$g.FillPath($keyBrush, $keyPath)

$g.Dispose()

# ---------- downscale to 128 ----------
$out = New-Object System.Drawing.Bitmap(128, 128, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g2 = [System.Drawing.Graphics]::FromImage($out)
$g2.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g2.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g2.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g2.Clear([System.Drawing.Color]::Transparent)
$g2.DrawImage($bmp, 0, 0, 128, 128)
$g2.Dispose()

$target = Join-Path $PSScriptRoot '..\src\main\resources\assets\zimtotemguard\icon.png'
$target = [System.IO.Path]::GetFullPath($target)
New-Item -ItemType Directory -Path (Split-Path $target) -Force | Out-Null
$out.Save($target, [System.Drawing.Imaging.ImageFormat]::Png)
$out.Dispose()
$bmp.Dispose()

Write-Output "saved: $target"
