param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

function New-RoundedRectanglePath {
    param([single]$X, [single]$Y, [single]$Width, [single]$Height, [single]$Radius)
    $d = 2 * $Radius
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddArc($X, $Y, $d, $d, 180, 90)
    $path.AddArc(($X + $Width - $d), $Y, $d, $d, 270, 90)
    $path.AddArc(($X + $Width - $d), ($Y + $Height - $d), $d, $d, 0, 90)
    $path.AddArc($X, ($Y + $Height - $d), $d, $d, 90, 90)
    $path.CloseFigure()
    return $path
}

function Get-Color {
    param([string]$Hex)
    return [System.Drawing.ColorTranslator]::FromHtml($Hex)
}

function Fill-Rectangle {
    param([System.Drawing.Graphics]$Graphics, [string]$Hex, [single]$X, [single]$Y, [single]$Width, [single]$Height)
    $brush = [System.Drawing.SolidBrush]::new((Get-Color $Hex))
    $Graphics.FillRectangle($brush, [System.Drawing.RectangleF]::new($X, $Y, $Width, $Height))
    $brush.Dispose()
}

function Fill-Ellipse {
    param([System.Drawing.Graphics]$Graphics, [string]$Hex, [single]$X, [single]$Y, [single]$Width, [single]$Height)
    $brush = [System.Drawing.SolidBrush]::new((Get-Color $Hex))
    $Graphics.FillEllipse($brush, [System.Drawing.RectangleF]::new($X, $Y, $Width, $Height))
    $brush.Dispose()
}

function Convert-CoordinatesToPoints {
    param([double[]]$Coordinates)
    $points = [System.Drawing.PointF[]]::new([int]($Coordinates.Count / 2))
    for ($i = 0; $i -lt $points.Length; $i++) {
        $points[$i] = [System.Drawing.PointF]::new($Coordinates[$i * 2], $Coordinates[($i * 2) + 1])
    }
    return ,$points
}

function Fill-Polygon {
    param([System.Drawing.Graphics]$Graphics, [string]$Hex, [double[]]$Coordinates)
    $brush = [System.Drawing.SolidBrush]::new((Get-Color $Hex))
    $points = Convert-CoordinatesToPoints $Coordinates
    $Graphics.FillPolygon($brush, $points)
    $brush.Dispose()
}

function Draw-FlagStar {
    param(
        [System.Drawing.Graphics]$Graphics,
        [single]$CenterX,
        [single]$CenterY,
        [single]$Radius,
        [single]$Rotation = 0,
        [string]$Hex = '#FFFFFF',
        [int]$PointCount = 5
    )

    $points = [System.Drawing.PointF[]]::new(2 * $PointCount)
    $inner = $Radius * $(if ($PointCount -eq 7) { 0.46 } else { 0.382 })
    for ($i = 0; $i -lt $points.Length; $i++) {
        $r = if (($i % 2) -eq 0) { $Radius } else { $inner }
        $angle = (-90 + $Rotation + (180 * $i / $PointCount)) * [Math]::PI / 180
        $points[$i] = [System.Drawing.PointF]::new(
            ($CenterX + [Math]::Cos($angle) * $r),
            ($CenterY + [Math]::Sin($angle) * $r)
        )
    }
    $brush = [System.Drawing.SolidBrush]::new((Get-Color $Hex))
    $Graphics.FillPolygon($brush, $points)
    $brush.Dispose()
}

function Draw-DiagonalBand {
    param(
        [System.Drawing.Graphics]$Graphics,
        [string]$Hex,
        [single]$X1,
        [single]$Y1,
        [single]$X2,
        [single]$Y2,
        [single]$Thickness
    )
    $dx = $X2 - $X1
    $dy = $Y2 - $Y1
    $length = [Math]::Sqrt(($dx * $dx) + ($dy * $dy))
    $nx = (-$dy / $length) * ($Thickness / 2)
    $ny = ($dx / $length) * ($Thickness / 2)
    Fill-Polygon $Graphics $Hex @(
        ($X1 + $nx), ($Y1 + $ny), ($X2 + $nx), ($Y2 + $ny),
        ($X2 - $nx), ($Y2 - $ny), ($X1 - $nx), ($Y1 - $ny)
    )
}

function Draw-UnionJack {
    param([System.Drawing.Graphics]$Graphics, [single]$X, [single]$Y, [single]$Width, [single]$Height)
    Fill-Rectangle $Graphics '#012169' $X $Y $Width $Height
    $whiteDiagonal = $Height * 0.22
    $redDiagonal = $Height * 0.085
    Draw-DiagonalBand $Graphics '#FFFFFF' $X $Y ($X + $Width) ($Y + $Height) $whiteDiagonal
    Draw-DiagonalBand $Graphics '#FFFFFF' ($X + $Width) $Y $X ($Y + $Height) $whiteDiagonal
    Draw-DiagonalBand $Graphics '#C8102E' $X $Y ($X + $Width) ($Y + $Height) $redDiagonal
    Draw-DiagonalBand $Graphics '#C8102E' ($X + $Width) $Y $X ($Y + $Height) $redDiagonal
    Fill-Rectangle $Graphics '#FFFFFF' $X ($Y + ($Height * 0.36)) $Width ($Height * 0.28)
    Fill-Rectangle $Graphics '#FFFFFF' ($X + ($Width * 0.39)) $Y ($Width * 0.22) $Height
    Fill-Rectangle $Graphics '#C8102E' $X ($Y + ($Height * 0.43)) $Width ($Height * 0.14)
    Fill-Rectangle $Graphics '#C8102E' ($X + ($Width * 0.44)) $Y ($Width * 0.12) $Height
}

function Draw-HongKongFlower {
    param([System.Drawing.Graphics]$Graphics, [single]$X, [single]$Y, [single]$Width, [single]$Height)
    $cx = $X + ($Width / 2)
    $cy = $Y + ($Height / 2)
    $radius = $Height * 0.235
    $angles = @(-90, -18, 54, 126, 198)
    foreach ($degrees in $angles) {
        $theta = $degrees * [Math]::PI / 180
        $dx = [Math]::Cos($theta)
        $dy = [Math]::Sin($theta)
        $px = -$dy
        $py = $dx
        $p0 = Get-HongKongPetalPoint $cx $cy $dx $dy $px $py 0 ($radius * 0.02)
        $p1 = Get-HongKongPetalPoint $cx $cy $dx $dy $px $py (-$radius * 0.30) ($radius * 0.22)
        $p2 = Get-HongKongPetalPoint $cx $cy $dx $dy $px $py (-$radius * 0.47) ($radius * 0.78)
        $p3 = Get-HongKongPetalPoint $cx $cy $dx $dy $px $py 0 $radius
        $p4 = Get-HongKongPetalPoint $cx $cy $dx $dy $px $py ($radius * 0.47) ($radius * 0.78)
        $p5 = Get-HongKongPetalPoint $cx $cy $dx $dy $px $py ($radius * 0.30) ($radius * 0.22)
        $p6 = Get-HongKongPetalPoint $cx $cy $dx $dy $px $py 0 (-$radius * 0.02)
        $petalPath = [System.Drawing.Drawing2D.GraphicsPath]::new()
        $petalPath.StartFigure()
        $petalPath.AddBezier($p0, $p1, $p2, $p3)
        $petalPath.AddBezier($p3, $p4, $p5, $p6)
        $petalPath.CloseFigure()
        $petalBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
        $Graphics.FillPath($petalBrush, $petalPath)
        $petalBrush.Dispose(); $petalPath.Dispose()
        $starX = $cx + ($dx * $radius * 0.64)
        $starY = $cy + ($dy * $radius * 0.64)
        Draw-FlagStar $Graphics $starX $starY ($radius * 0.10) ($degrees + 270) '#DE2910'
    }
    Fill-Ellipse $Graphics '#DE2910' ($cx - 12) ($cy - 12) 24 24
}

function Get-HongKongPetalPoint {
    param([single]$CenterX, [single]$CenterY, [single]$Dx, [single]$Dy, [single]$Px, [single]$Py, [single]$U, [single]$V)
    return [System.Drawing.PointF]::new(
        ($CenterX + ($Dx * $V) + ($Px * $U)),
        ($CenterY + ($Dy * $V) + ($Py * $U))
    )
}

function Draw-Sun {
    param([System.Drawing.Graphics]$Graphics, [single]$CenterX, [single]$CenterY, [single]$OuterRadius, [string]$Hex = '#FFFFFF', [string]$CenterHex = '#000095')
    $points = [System.Drawing.PointF[]]::new(24)
    for ($i = 0; $i -lt 24; $i++) {
        $radius = if (($i % 2) -eq 0) { $OuterRadius } else { $OuterRadius * 0.78 }
        $angle = (-90 + (15 * $i)) * [Math]::PI / 180
        $points[$i] = [System.Drawing.PointF]::new(
            ($CenterX + [Math]::Cos($angle) * $radius),
            ($CenterY + [Math]::Sin($angle) * $radius)
        )
    }
    $brush = [System.Drawing.SolidBrush]::new((Get-Color $Hex))
    $Graphics.FillPolygon($brush, $points)
    $brush.Dispose()
    Fill-Ellipse $Graphics $CenterHex ($CenterX - ($OuterRadius * 0.42)) ($CenterY - ($OuterRadius * 0.42)) ($OuterRadius * 0.84) ($OuterRadius * 0.84)
}

function Draw-Trigram {
    param([System.Drawing.Graphics]$Graphics, [single]$CenterX, [single]$CenterY, [string]$Pattern, [single]$BarWidth, [single]$BarHeight)
    $gap = $BarHeight * 0.72
    for ($i = 0; $i -lt 3; $i++) {
        $yy = $CenterY + (($i - 1) * ($BarHeight + $gap))
        if ($Pattern[$i] -eq '1') {
            Fill-Rectangle $Graphics '#111111' ($CenterX - ($BarWidth / 2)) ($yy - ($BarHeight / 2)) $BarWidth $BarHeight
        } else {
            $segment = ($BarWidth - ($BarHeight * 1.15)) / 2
            Fill-Rectangle $Graphics '#111111' ($CenterX - ($BarWidth / 2)) ($yy - ($BarHeight / 2)) $segment $BarHeight
            Fill-Rectangle $Graphics '#111111' ($CenterX + ($BarHeight * 0.575)) ($yy - ($BarHeight / 2)) $segment $BarHeight
        }
    }
}

function Draw-MapleLeaf {
    param([System.Drawing.Graphics]$Graphics, [single]$CenterX, [single]$CenterY, [single]$Scale)
    $shape = @(
        0,-1, .15,-.50, .36,-.73, .40,-.30, .76,-.43, .56,-.05, .94,.02,
        .57,.20, .65,.52, .25,.38, .20,.84, 0,.67, -.20,.84, -.25,.38,
        -.65,.52, -.57,.20, -.94,.02, -.56,-.05, -.76,-.43, -.40,-.30,
        -.36,-.73, -.15,-.50
    )
    $coords = [double[]]::new($shape.Count)
    for ($i = 0; $i -lt $shape.Count; $i += 2) {
        $coords[$i] = $CenterX + ($shape[$i] * $Scale)
        $coords[$i + 1] = $CenterY + ($shape[$i + 1] * $Scale)
    }
    Fill-Polygon $Graphics '#D80621' $coords
    Fill-Polygon $Graphics '#D80621' @(
        ($CenterX - ($Scale * 0.07)), ($CenterY + ($Scale * 0.50)),
        ($CenterX + ($Scale * 0.07)), ($CenterY + ($Scale * 0.50)),
        ($CenterX + ($Scale * 0.11)), ($CenterY + ($Scale * 1.05)),
        ($CenterX - ($Scale * 0.11)), ($CenterY + ($Scale * 1.05))
    )
}

function Add-GlassSheen {
    param([System.Drawing.Graphics]$Graphics, [single]$X, [single]$Y, [single]$Width, [single]$Height, [single]$Corner, [System.Drawing.Drawing2D.GraphicsPath]$ClipPath)
    $reflectionPath = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $reflectionBounds = [System.Drawing.RectangleF]::new(
        ($X - ($Width * 0.15)), ($Y - ($Height * 0.35)), ($Width * 0.95), ($Height * 0.90)
    )
    $reflectionPath.AddEllipse($reflectionBounds)
    $reflectionBrush = [System.Drawing.Drawing2D.PathGradientBrush]::new($reflectionPath)
    $reflectionBrush.CenterColor = [System.Drawing.Color]::FromArgb(44, 255, 255, 255)
    $reflectionBrush.SurroundColors = [System.Drawing.Color[]]@([System.Drawing.Color]::FromArgb(0, 255, 255, 255))
    $Graphics.SetClip($ClipPath)
    $Graphics.FillPath($reflectionBrush, $reflectionPath)
    $Graphics.ResetClip()

    $glossPath = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $glossPath.AddArc($X, $Y, (2 * $Corner), (2 * $Corner), 180, 90)
    $glossPath.AddLine(($X + $Corner), $Y, ($X + ($Width * 0.28)), $Y)
    $glossPen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(82, 255, 255, 255), 3.0)
    $glossPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $Graphics.DrawPath($glossPen, $glossPath)

    $reflectionPath.Dispose()
    $reflectionBrush.Dispose()
    $glossPath.Dispose()
    $glossPen.Dispose()
}

function Draw-FlagPattern {
    param([System.Drawing.Graphics]$Graphics, [string]$Name, [single]$X, [single]$Y, [single]$Width, [single]$Height)
    $midX = $X + ($Width / 2)
    $midY = $Y + ($Height / 2)

    switch ($Name) {
        'Hong_Kong' {
            Fill-Rectangle $Graphics '#DE2910' $X $Y $Width $Height
            Draw-HongKongFlower $Graphics $X $Y $Width $Height
        }
        'Taiwan' {
            Fill-Rectangle $Graphics '#FE0000' $X $Y $Width $Height
            Fill-Rectangle $Graphics '#000095' $X $Y ($Width * 0.50) ($Height * 0.50)
            Draw-Sun $Graphics ($X + ($Width * 0.25)) ($Y + ($Height * 0.25)) ($Height * 0.145) '#FFFFFF' '#000095'
        }
        'Japan' {
            Fill-Rectangle $Graphics '#FFFFFF' $X $Y $Width $Height
            Fill-Ellipse $Graphics '#BC002D' ($midX - ($Height * 0.30)) ($midY - ($Height * 0.30)) ($Height * 0.60) ($Height * 0.60)
        }
        'Singapore' {
            Fill-Rectangle $Graphics '#FFFFFF' $X $Y $Width $Height
            Fill-Rectangle $Graphics '#EF3340' $X $Y $Width ($Height * 0.50)
            $cx = $X + ($Width * 0.25)
            $cy = $Y + ($Height * 0.25)
            $crescentR = $Height * 0.13
            Fill-Ellipse $Graphics '#FFFFFF' ($cx - $crescentR) ($cy - $crescentR) (2 * $crescentR) (2 * $crescentR)
            Fill-Ellipse $Graphics '#EF3340' ($cx - ($crescentR * 0.38)) ($cy - ($crescentR * 1.02)) (2 * $crescentR) (2 * $crescentR)
            for ($i = 0; $i -lt 5; $i++) {
                $angle = (-90 + ($i * 72)) * [Math]::PI / 180
                $starX = $X + ($Width * 0.39) + ([Math]::Cos($angle) * $Height * 0.09)
                $starY = $Y + ($Height * 0.25) + ([Math]::Sin($angle) * $Height * 0.09)
                Draw-FlagStar $Graphics $starX $starY ($Height * 0.028) 0 '#FFFFFF'
            }
        }
        'South_Korea' {
            Fill-Rectangle $Graphics '#FFFFFF' $X $Y $Width $Height
            $r = $Height * 0.235
            Fill-Ellipse $Graphics '#0047A0' ($midX - $r) ($midY - $r) (2 * $r) (2 * $r)
            $redPath = [System.Drawing.Drawing2D.GraphicsPath]::new()
            $redPath.StartFigure()
            $redPath.AddArc(($midX - $r), ($midY - $r), (2 * $r), (2 * $r), 180, 180)
            $redPath.AddBezier(($midX + $r), $midY, ($midX + ($r * 0.55)), ($midY + ($r * 0.80)), ($midX - ($r * 0.55)), ($midY - ($r * 0.80)), ($midX - $r), $midY)
            $redPath.CloseFigure()
            $redBrush = [System.Drawing.SolidBrush]::new((Get-Color '#CD2E3A'))
            $Graphics.FillPath($redBrush, $redPath)
            $redBrush.Dispose()
            $redPath.Dispose()

            $barWidth = $Width * 0.135
            $barHeight = $Height * 0.020
            Draw-Trigram $Graphics ($X + ($Width * 0.24)) ($Y + ($Height * 0.27)) '111' $barWidth $barHeight
            Draw-Trigram $Graphics ($X + ($Width * 0.76)) ($Y + ($Height * 0.27)) '101' $barWidth $barHeight
            Draw-Trigram $Graphics ($X + ($Width * 0.24)) ($Y + ($Height * 0.73)) '101' $barWidth $barHeight
            Draw-Trigram $Graphics ($X + ($Width * 0.76)) ($Y + ($Height * 0.73)) '000' $barWidth $barHeight
        }
        'United_States' {
            $stripeH = $Height / 13
            for ($i = 0; $i -lt 13; $i++) {
                $color = if (($i % 2) -eq 0) { '#B31942' } else { '#FFFFFF' }
                Fill-Rectangle $Graphics $color $X ($Y + ($i * $stripeH)) $Width $stripeH
            }
            $cantonW = $Width * 0.40
            $cantonH = $stripeH * 7
            Fill-Rectangle $Graphics '#0A3161' $X $Y $cantonW $cantonH
            $rows = @(6,5,6,5,6,5,6,5,6)
            $starR = $stripeH * 0.27
            for ($row = 0; $row -lt $rows.Count; $row++) {
                $count = $rows[$row]
                $stepX = $cantonW / $count
                for ($col = 0; $col -lt $count; $col++) {
                    $starX = $X + (($col + 0.5) * $stepX)
                    $starY = $Y + (($row + 0.5) * ($cantonH / 9))
                    Draw-FlagStar $Graphics $starX $starY $starR 0 '#FFFFFF'
                }
            }
        }
        'United_Kingdom' {
            Draw-UnionJack $Graphics $X $Y $Width $Height
        }
        'Germany' {
            Fill-Rectangle $Graphics '#000000' $X $Y $Width ($Height / 3)
            Fill-Rectangle $Graphics '#DD0000' $X ($Y + ($Height / 3)) $Width ($Height / 3)
            Fill-Rectangle $Graphics '#FFCE00' $X ($Y + (2 * $Height / 3)) $Width ($Height / 3)
        }
        'France' {
            Fill-Rectangle $Graphics '#0055A4' $X $Y ($Width / 3) $Height
            Fill-Rectangle $Graphics '#FFFFFF' ($X + ($Width / 3)) $Y ($Width / 3) $Height
            Fill-Rectangle $Graphics '#EF4135' ($X + (2 * $Width / 3)) $Y ($Width / 3) $Height
        }
        'Netherlands' {
            Fill-Rectangle $Graphics '#AE1C28' $X $Y $Width ($Height / 3)
            Fill-Rectangle $Graphics '#FFFFFF' $X ($Y + ($Height / 3)) $Width ($Height / 3)
            Fill-Rectangle $Graphics '#21468B' $X ($Y + (2 * $Height / 3)) $Width ($Height / 3)
        }
        'Canada' {
            Fill-Rectangle $Graphics '#D80621' $X $Y $Width $Height
            Fill-Rectangle $Graphics '#FFFFFF' ($X + ($Width * 0.25)) $Y ($Width * 0.50) $Height
            Draw-MapleLeaf $Graphics $midX $midY ($Height * 0.28)
        }
        'Australia' {
            Fill-Rectangle $Graphics '#012169' $X $Y $Width $Height
            Draw-UnionJack $Graphics $X $Y ($Width * 0.50) ($Height * 0.50)
            Draw-FlagStar $Graphics ($X + ($Width * 0.25)) ($Y + ($Height * 0.74)) ($Height * 0.075) 0 '#FFFFFF' 7
            Draw-FlagStar $Graphics ($X + ($Width * 0.73)) ($Y + ($Height * 0.20)) ($Height * 0.050) 0 '#FFFFFF'
            Draw-FlagStar $Graphics ($X + ($Width * 0.86)) ($Y + ($Height * 0.43)) ($Height * 0.045) 0 '#FFFFFF'
            Draw-FlagStar $Graphics ($X + ($Width * 0.72)) ($Y + ($Height * 0.65)) ($Height * 0.045) 0 '#FFFFFF'
            Draw-FlagStar $Graphics ($X + ($Width * 0.62)) ($Y + ($Height * 0.45)) ($Height * 0.040) 0 '#FFFFFF'
            Draw-FlagStar $Graphics ($X + ($Width * 0.93)) ($Y + ($Height * 0.79)) ($Height * 0.030) 0 '#FFFFFF'
        }
        default { throw "Unsupported region: $Name" }
    }
}

function Convert-ToMonochrome {
    param([string]$SourcePath, [string]$OutputPath)
    $source = [System.Drawing.Bitmap]::FromFile($SourcePath)
    $target = [System.Drawing.Bitmap]::new($source.Width, $source.Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [System.Drawing.Graphics]::FromImage($target)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $matrix = [System.Drawing.Imaging.ColorMatrix]::new()
    $matrix.Matrix00 = 0.299; $matrix.Matrix01 = 0.299; $matrix.Matrix02 = 0.299
    $matrix.Matrix10 = 0.587; $matrix.Matrix11 = 0.587; $matrix.Matrix12 = 0.587
    $matrix.Matrix20 = 0.114; $matrix.Matrix21 = 0.114; $matrix.Matrix22 = 0.114
    $matrix.Matrix33 = 1.0; $matrix.Matrix44 = 1.0
    $attributes = [System.Drawing.Imaging.ImageAttributes]::new()
    $attributes.SetColorMatrix($matrix)
    $destination = [System.Drawing.Rectangle]::new(0, 0, $source.Width, $source.Height)
    $graphics.DrawImage($source, $destination, 0, 0, $source.Width, $source.Height, [System.Drawing.GraphicsUnit]::Pixel, $attributes)
    $target.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $graphics.Dispose(); $source.Dispose(); $target.Dispose(); $attributes.Dispose()
}

function Write-RegionIcon {
    param([string]$Name, [single]$AspectRatio)
    $size = 1024
    $x = 20.0
    $width = 984.0
    $height = $width / $AspectRatio
    $y = ($size - $height) / 2
    $corner = $height * 0.12
    $flagPath = New-RoundedRectanglePath $x $y $width $height $corner
    $bitmap = [System.Drawing.Bitmap]::new($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $graphics.Clear([System.Drawing.Color]::White)
    $graphics.SetClip($flagPath)
    Draw-FlagPattern $graphics $Name $x $y $width $height
    Add-GlassSheen $graphics $x $y $width $height $corner $flagPath
    $graphics.ResetClip()

    $borderPen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(92, 20, 28, 40), 1.8)
    $borderPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $graphics.DrawPath($borderPen, $flagPath)
    $colorPath = Join-Path $ProjectRoot ("icons\Color\{0}.png" -f $Name)
    $monoPath = Join-Path $ProjectRoot ("icons\BlackWhite\{0}.png" -f $Name)
    $bitmap.Save($colorPath, [System.Drawing.Imaging.ImageFormat]::Png)

    $graphics.Dispose(); $bitmap.Dispose(); $flagPath.Dispose(); $borderPen.Dispose()
    Convert-ToMonochrome $colorPath $monoPath
}

$colorDir = Join-Path $ProjectRoot 'icons\Color'
$monoDir = Join-Path $ProjectRoot 'icons\BlackWhite'
New-Item -ItemType Directory -Path $colorDir, $monoDir -Force | Out-Null

$regions = [ordered]@{
    Hong_Kong = 1.5
    Taiwan = 1.5
    Japan = 1.5
    Singapore = 2.0
    South_Korea = 1.5
    United_States = 1.9
    United_Kingdom = 2.0
    Germany = 1.667
    France = 1.5
    Netherlands = 1.5
    Canada = 2.0
    Australia = 2.0
}

foreach ($entry in $regions.GetEnumerator()) {
    Write-RegionIcon -Name $entry.Key -AspectRatio $entry.Value
}

Write-Output ("Created {0} region icons (color + monochrome), 1024×1024 PNG." -f $regions.Count)
