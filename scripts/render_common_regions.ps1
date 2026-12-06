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
        [int]$PointCount = 5,
        [single]$InnerRatio = 0
    )

    $points = [System.Drawing.PointF[]]::new(2 * $PointCount)
    $resolvedInnerRatio = if ($InnerRatio -gt 0) { $InnerRatio } elseif ($PointCount -eq 14) { 0.84 } elseif ($PointCount -eq 7) { (4.0 / 9.0) } else { 0.382 }
    $inner = $Radius * $resolvedInnerRatio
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

function Draw-MacaoFlag {
    param([System.Drawing.Graphics]$Graphics, [single]$X, [single]$Y, [single]$Width, [single]$Height)

    Fill-Rectangle $Graphics '#00785E' $X $Y $Width $Height
    $cx = $X + ($Width / 2)
    $gold = '#FFDE00'

    # Five gold stars in a shallow arc, with the large star above the lotus.
    Draw-FlagStar $Graphics $cx ($Y + ($Height * 0.255)) ($Height * 0.065) 0 $gold
    Draw-FlagStar $Graphics ($X + ($Width * 0.435)) ($Y + ($Height * 0.305)) ($Height * 0.045) -45 $gold
    Draw-FlagStar $Graphics ($X + ($Width * 0.565)) ($Y + ($Height * 0.305)) ($Height * 0.045) 45 $gold
    Draw-FlagStar $Graphics ($X + ($Width * 0.365)) ($Y + ($Height * 0.385)) ($Height * 0.040) -62 $gold
    Draw-FlagStar $Graphics ($X + ($Width * 0.635)) ($Y + ($Height * 0.385)) ($Height * 0.040) 62 $gold

    # Three white lotus petals.
    $whiteBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
    $baseY = $Y + ($Height * 0.615)
    $topY = $Y + ($Height * 0.405)
    $flower = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $flower.StartFigure()
    $flower.AddBezier(($cx - ($Width * 0.070)), $baseY,
        ($cx - ($Width * 0.095)), ($Y + ($Height * 0.535)),
        ($cx - ($Width * 0.047)), ($Y + ($Height * 0.425)),
        $cx, $topY)
    $flower.AddBezier($cx, $topY,
        ($cx + ($Width * 0.047)), ($Y + ($Height * 0.425)),
        ($cx + ($Width * 0.095)), ($Y + ($Height * 0.535)),
        ($cx + ($Width * 0.070)), $baseY)
    $flower.AddBezier(($cx + ($Width * 0.070)), $baseY,
        ($cx + ($Width * 0.025)), ($Y + ($Height * 0.638)),
        ($cx - ($Width * 0.025)), ($Y + ($Height * 0.638)),
        ($cx - ($Width * 0.070)), $baseY)
    $flower.CloseFigure()
    $Graphics.FillPath($whiteBrush, $flower)
    $flower.Dispose()

    foreach ($side in @(-1, 1)) {
        $petal = [System.Drawing.Drawing2D.GraphicsPath]::new()
        $petal.StartFigure()
        $innerBaseX = $cx + ($side * $Width * 0.035)
        $outerBaseX = $cx + ($side * $Width * 0.175)
        $outerTipX = $cx + ($side * $Width * 0.125)
        $innerTipX = $cx + ($side * $Width * 0.065)
        $petal.AddBezier($innerBaseX, $baseY,
            ($cx + ($side * $Width * 0.105)), ($Y + ($Height * 0.605)),
            $outerBaseX, ($Y + ($Height * 0.525)),
            $outerTipX, ($Y + ($Height * 0.455)))
        $petal.AddBezier($outerTipX, ($Y + ($Height * 0.455)),
            ($cx + ($side * $Width * 0.085)), ($Y + ($Height * 0.465)),
            ($cx + ($side * $Width * 0.045)), ($Y + ($Height * 0.515)),
            $innerTipX, ($Y + ($Height * 0.555)))
        $petal.AddBezier($innerTipX, ($Y + ($Height * 0.555)),
            ($cx + ($side * $Width * 0.050)), ($Y + ($Height * 0.585)),
            ($cx + ($side * $Width * 0.050)), ($Y + ($Height * 0.605)),
            $innerBaseX, $baseY)
        $petal.CloseFigure()
        $Graphics.FillPath($whiteBrush, $petal)
        $petal.Dispose()
    }
    $whiteBrush.Dispose()

    # One arched bridge line and four water lines that grow thicker downward.
    $bridgePen = [System.Drawing.Pen]::new([System.Drawing.Color]::White, ($Height * 0.016))
    $bridgePen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $bridgePen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $bridge = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $bridge.AddBezier(($X + ($Width * 0.315)), ($Y + ($Height * 0.650)),
        ($X + ($Width * 0.405)), ($Y + ($Height * 0.625)),
        ($X + ($Width * 0.595)), ($Y + ($Height * 0.625)),
        ($X + ($Width * 0.685)), ($Y + ($Height * 0.650)))
    $Graphics.DrawPath($bridgePen, $bridge)
    $bridge.Dispose(); $bridgePen.Dispose()

    for ($i = 0; $i -lt 4; $i++) {
        $span = $Width * (0.35 + (0.025 * $i))
        $waveY = $Y + ($Height * (0.690 + (0.043 * $i)))
        $wavePen = [System.Drawing.Pen]::new([System.Drawing.Color]::White, ($Height * (0.006 + (0.002 * $i))))
        $wavePen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
        $wavePen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
        $wave = [System.Drawing.Drawing2D.GraphicsPath]::new()
        $wave.AddBezier(($cx - ($span / 2)), $waveY,
            ($cx - ($span / 6)), ($waveY - ($Height * 0.012)),
            ($cx + ($span / 6)), ($waveY + ($Height * 0.012)),
            ($cx + ($span / 2)), $waveY)
        $Graphics.DrawPath($wavePen, $wave)
        $wave.Dispose(); $wavePen.Dispose()
    }
}

function Draw-MalaysiaFlag {
    param([System.Drawing.Graphics]$Graphics, [single]$X, [single]$Y, [single]$Width, [single]$Height)

    $stripeHeight = $Height / 14
    for ($i = 0; $i -lt 14; $i++) {
        $stripeColor = if (($i % 2) -eq 0) { '#CC0000' } else { '#FFFFFF' }
        Fill-Rectangle $Graphics $stripeColor $X ($Y + ($i * $stripeHeight)) $Width $stripeHeight
    }

    # The canton spans 14 of 28 width units by 8 of 14 height units.
    $cantonHeight = $Height * (8.0 / 14.0)
    Fill-Rectangle $Graphics '#010066' $X $Y ($Width / 2) $cantonHeight

    $centerY = $Y + ($Height * (4.0 / 14.0))
    $moonX = $X + ($Width * 0.205)
    $moonRadius = $Height * 0.158
    $moonInnerRadius = $Height * 0.133
    Fill-Ellipse $Graphics '#FFCC00' ($moonX - $moonRadius) ($centerY - $moonRadius) (2 * $moonRadius) (2 * $moonRadius)
    Fill-Ellipse $Graphics '#010066' ($moonX + ($Height * 0.052) - $moonInnerRadius) ($centerY - $moonInnerRadius) (2 * $moonInnerRadius) (2 * $moonInnerRadius)
    Draw-FlagStar $Graphics ($X + ($Width * 0.337)) $centerY ($Height * 0.132) 0 '#FFCC00' 14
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
    param(
        [System.Drawing.Graphics]$Graphics,
        [single]$CenterX,
        [single]$CenterY,
        [string]$Pattern,
        [single]$BarWidth,
        [single]$BarHeight,
        [single]$Rotation = -45
    )
    $gap = $BarHeight * 0.52
    $graphicsState = $Graphics.Save()
    try {
        $Graphics.TranslateTransform($CenterX, $CenterY)
        $Graphics.RotateTransform($Rotation)
        for ($i = 0; $i -lt 3; $i++) {
            $yy = (($i - 1) * ($BarHeight + $gap))
            if ($Pattern[$i] -eq '1') {
                Fill-Rectangle $Graphics '#111111' (-$BarWidth / 2) ($yy - ($BarHeight / 2)) $BarWidth $BarHeight
            } else {
                $segment = ($BarWidth - ($BarHeight * 1.15)) / 2
                Fill-Rectangle $Graphics '#111111' (-$BarWidth / 2) ($yy - ($BarHeight / 2)) $segment $BarHeight
                Fill-Rectangle $Graphics '#111111' ($BarHeight * 0.575) ($yy - ($BarHeight / 2)) $segment $BarHeight
            }
        }
    } finally {
        $Graphics.Restore($graphicsState)
    }
}

function Draw-MapleLeaf {
    param([System.Drawing.Graphics]$Graphics, [single]$CenterX, [single]$CenterY, [single]$Scale, [string]$AssetPath)
    $leaf = [System.Drawing.Bitmap]::FromFile($AssetPath)
    $targetHeight = 2 * $Scale
    $targetWidth = $targetHeight * $leaf.Width / $leaf.Height
    $graphicsState = $Graphics.Save()
    try {
        $Graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $Graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $dest = [System.Drawing.Rectangle]::new(
            [int][Math]::Round($CenterX - ($targetWidth / 2)),
            [int][Math]::Round($CenterY - ($targetHeight / 2)),
            [int][Math]::Round($targetWidth), [int][Math]::Round($targetHeight)
        )
        $Graphics.DrawImage($leaf, $dest)
    } finally {
        $Graphics.Restore($graphicsState)
        $leaf.Dispose()
    }
}

function Draw-AshokaChakra {
    param([System.Drawing.Graphics]$Graphics, [single]$CenterX, [single]$CenterY, [single]$Radius)
    $navy = '#000080'
    $spokePen = [System.Drawing.Pen]::new((Get-Color $navy), [Math]::Max(2.0, ($Radius * 0.035)))
    $rimPen = [System.Drawing.Pen]::new((Get-Color $navy), [Math]::Max(3.0, ($Radius * 0.055)))
    for ($i = 0; $i -lt 24; $i++) {
        $angle = (-90 + ($i * 15)) * [Math]::PI / 180
        $inner = $Radius * 0.12
        $outer = $Radius * 0.91
        $Graphics.DrawLine($spokePen,
            ($CenterX + ([Math]::Cos($angle) * $inner)), ($CenterY + ([Math]::Sin($angle) * $inner)),
            ($CenterX + ([Math]::Cos($angle) * $outer)), ($CenterY + ([Math]::Sin($angle) * $outer)))
    }
    $Graphics.DrawEllipse($rimPen, ($CenterX - $Radius), ($CenterY - $Radius), (2 * $Radius), (2 * $Radius))
    Fill-Ellipse $Graphics $navy ($CenterX - ($Radius * 0.11)) ($CenterY - ($Radius * 0.11)) ($Radius * 0.22) ($Radius * 0.22)
    $spokePen.Dispose(); $rimPen.Dispose()
}

function Draw-SpainShield {
    param([System.Drawing.Graphics]$Graphics, [single]$CenterX, [single]$CenterY, [single]$ShieldHeight)
    $shieldWidth = $ShieldHeight * 0.72
    $x = $CenterX - ($shieldWidth / 2)
    $y = $CenterY - ($ShieldHeight * 0.50)
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.StartFigure()
    $path.AddLine($x, $y, ($x + $shieldWidth), $y)
    $path.AddLine(($x + $shieldWidth), $y, ($x + $shieldWidth), ($y + ($ShieldHeight * 0.58)))
    $path.AddBezier(($x + $shieldWidth), ($y + ($ShieldHeight * 0.58)),
        ($x + ($shieldWidth * 0.91)), ($y + ($ShieldHeight * 0.82)),
        ($x + ($shieldWidth * 0.64)), ($y + ($ShieldHeight * 0.97)),
        ($x + ($shieldWidth * 0.50)), ($y + $ShieldHeight))
    $path.AddBezier(($x + ($shieldWidth * 0.50)), ($y + $ShieldHeight),
        ($x + ($shieldWidth * 0.36)), ($y + ($ShieldHeight * 0.97)),
        ($x + ($shieldWidth * 0.09)), ($y + ($ShieldHeight * 0.82)),
        $x, ($y + ($ShieldHeight * 0.58)))
    $path.AddLine($x, ($y + ($ShieldHeight * 0.58)), $x, $y)
    $path.CloseFigure()

    $shieldClipState = $Graphics.Save()
    $Graphics.SetClip($path)
    Fill-Rectangle $Graphics '#F1BF00' $x $y ($shieldWidth / 2) ($ShieldHeight / 2)
    Fill-Rectangle $Graphics '#F1BF00' ($x + ($shieldWidth / 2)) $y ($shieldWidth / 2) ($ShieldHeight / 2)
    Fill-Rectangle $Graphics '#F1BF00' $x ($y + ($ShieldHeight / 2)) ($shieldWidth / 2) ($ShieldHeight / 2)
    Fill-Rectangle $Graphics '#F1BF00' ($x + ($shieldWidth / 2)) ($y + ($ShieldHeight / 2)) ($shieldWidth / 2) ($ShieldHeight / 2)
    Fill-Rectangle $Graphics '#AA151B' $x $y ($shieldWidth / 2) ($ShieldHeight / 2)
    Fill-Rectangle $Graphics '#F5E6C8' ($x + ($shieldWidth / 2)) $y ($shieldWidth / 2) ($ShieldHeight / 2)
    Fill-Rectangle $Graphics '#F5E6C8' $x ($y + ($ShieldHeight / 2)) ($shieldWidth / 2) ($ShieldHeight / 2)
    Fill-Rectangle $Graphics '#AA151B' ($x + ($shieldWidth / 2)) ($y + ($ShieldHeight / 2)) ($shieldWidth / 2) ($ShieldHeight / 2)
    $Graphics.Restore($shieldClipState)

    $dividerPen = [System.Drawing.Pen]::new((Get-Color '#6B1720'), [Math]::Max(2.0, ($ShieldHeight * 0.018)))
    $Graphics.DrawLine($dividerPen, ($x + ($shieldWidth / 2)), $y, ($x + ($shieldWidth / 2)), ($y + ($ShieldHeight * 0.76)))
    $Graphics.DrawLine($dividerPen, $x, ($y + ($ShieldHeight / 2)), ($x + $shieldWidth), ($y + ($ShieldHeight / 2)))
    $dividerPen.Dispose()

    # Simplified castle, stripes and chain keep the coat of arms readable at icon size.
    $gold = '#F1BF00'
    Fill-Rectangle $Graphics $gold ($x + ($shieldWidth * 0.10)) ($y + ($ShieldHeight * 0.15)) ($shieldWidth * 0.30) ($ShieldHeight * 0.22)
    Fill-Rectangle $Graphics $gold ($x + ($shieldWidth * 0.08)) ($y + ($ShieldHeight * 0.12)) ($shieldWidth * 0.08) ($ShieldHeight * 0.10)
    Fill-Rectangle $Graphics $gold ($x + ($shieldWidth * 0.21)) ($y + ($ShieldHeight * 0.12)) ($shieldWidth * 0.08) ($ShieldHeight * 0.10)
    for ($i = 0; $i -lt 3; $i++) {
        Fill-Rectangle $Graphics '#AA151B' ($x + ($shieldWidth * (0.08 + ($i * 0.10)))) ($y + ($ShieldHeight * 0.60)) ($shieldWidth * 0.045) ($ShieldHeight * 0.25)
    }
    for ($i = 0; $i -lt 4; $i++) {
        Fill-Ellipse $Graphics $gold ($x + ($shieldWidth * (0.60 + (($i % 2) * 0.14)))) ($y + ($ShieldHeight * (0.61 + ([Math]::Floor($i / 2) * 0.14)))) ($ShieldHeight * 0.065) ($ShieldHeight * 0.065)
    }
    $outlinePen = [System.Drawing.Pen]::new((Get-Color $gold), [Math]::Max(4.0, ($ShieldHeight * 0.045)))
    $Graphics.DrawPath($outlinePen, $path)
    $outlinePen.Dispose()
    Fill-Rectangle $Graphics $gold ($CenterX - ($shieldWidth * 0.28)) ($y - ($ShieldHeight * 0.08)) ($shieldWidth * 0.56) ($ShieldHeight * 0.07)
    Fill-Polygon $Graphics $gold @(
        ($CenterX - ($shieldWidth * 0.24)), ($y - ($ShieldHeight * 0.08)),
        ($CenterX - ($shieldWidth * 0.18)), ($y - ($ShieldHeight * 0.16)),
        ($CenterX - ($shieldWidth * 0.07)), ($y - ($ShieldHeight * 0.08)),
        $CenterX, ($y - ($ShieldHeight * 0.18)),
        ($CenterX + ($shieldWidth * 0.08)), ($y - ($ShieldHeight * 0.08)),
        ($CenterX + ($shieldWidth * 0.20)), ($y - ($ShieldHeight * 0.15)),
        ($CenterX + ($shieldWidth * 0.25)), ($y - ($ShieldHeight * 0.08))
    )
    $path.Dispose()
}

function Draw-BrazilFlag {
    param([System.Drawing.Graphics]$Graphics, [single]$X, [single]$Y, [single]$Width, [single]$Height)
    Fill-Rectangle $Graphics '#009739' $X $Y $Width $Height
    Fill-Polygon $Graphics '#FFDF00' @(
        ($X + ($Width * 0.50)), ($Y + ($Height * 0.12)),
        ($X + ($Width * 0.90)), ($Y + ($Height * 0.50)),
        ($X + ($Width * 0.50)), ($Y + ($Height * 0.88)),
        ($X + ($Width * 0.10)), ($Y + ($Height * 0.50))
    )
    $cx = $X + ($Width / 2)
    $cy = $Y + ($Height / 2)
    $radius = $Height * 0.255
    Fill-Ellipse $Graphics '#002776' ($cx - $radius) ($cy - $radius) (2 * $radius) (2 * $radius)
    $circlePath = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $circlePath.AddEllipse(($cx - $radius), ($cy - $radius), (2 * $radius), (2 * $radius))
    $circleClipState = $Graphics.Save()
    $Graphics.SetClip($circlePath)
    $band = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $band.AddBezier(($cx - $radius), ($cy + ($radius * 0.22)),
        ($cx - ($radius * 0.40)), ($cy + ($radius * 0.16)),
        ($cx + ($radius * 0.42)), ($cy - ($radius * 0.42)),
        ($cx + $radius), ($cy - ($radius * 0.22)))
    $bandPen = [System.Drawing.Pen]::new([System.Drawing.Color]::White, ($Height * 0.072))
    $bandPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $starPoints = @(
        @(-0.66,-0.08,0.026), @(-0.54,-0.47,0.027), @(-0.38,-0.69,0.026),
        @(-0.12,-0.77,0.030), @(0.16,-0.70,0.027), @(0.42,-0.56,0.027),
        @(0.63,-0.36,0.026), @(0.78,-0.04,0.027), @(0.61,0.19,0.024),
        @(0.77,0.44,0.027), @(0.50,0.58,0.028), @(0.29,0.78,0.027),
        @(-0.04,0.70,0.030), @(-0.32,0.62,0.026), @(-0.59,0.46,0.027),
        @(-0.76,0.21,0.026), @(-0.43,0.11,0.024), @(-0.18,0.32,0.025),
        @(0.08,0.42,0.026), @(0.38,0.36,0.024), @(0.47,0.08,0.024),
        @(0.20,-0.12,0.025), @(-0.06,-0.32,0.026), @(-0.34,-0.28,0.024),
        @(-0.17,-0.52,0.024), @(0.10,-0.43,0.024), @(0.35,-0.24,0.024)
    )
    foreach ($star in $starPoints) {
        Draw-FlagStar $Graphics ($cx + ($radius * $star[0])) ($cy + ($radius * $star[1])) ($radius * $star[2]) 0 '#FFFFFF'
    }
    $Graphics.DrawPath($bandPen, $band)
    $Graphics.Restore($circleClipState)
    $circlePath.Dispose(); $band.Dispose(); $bandPen.Dispose()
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
        'Macau' {
            Draw-MacaoFlag $Graphics $X $Y $Width $Height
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

            $barWidth = $Width * 0.18
            $barHeight = $Height * 0.030
            Draw-Trigram $Graphics ($X + ($Width * 0.24)) ($Y + ($Height * 0.27)) '111' $barWidth $barHeight -45
            Draw-Trigram $Graphics ($X + ($Width * 0.76)) ($Y + ($Height * 0.27)) '010' $barWidth $barHeight 45
            Draw-Trigram $Graphics ($X + ($Width * 0.24)) ($Y + ($Height * 0.73)) '101' $barWidth $barHeight 45
            Draw-Trigram $Graphics ($X + ($Width * 0.76)) ($Y + ($Height * 0.73)) '000' $barWidth $barHeight -45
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
            $starR = $stripeH * 0.39
            $starPitch = $cantonW / 6
            for ($row = 0; $row -lt $rows.Count; $row++) {
                $count = $rows[$row]
                for ($col = 0; $col -lt $count; $col++) {
                    $starX = if ($count -eq 6) {
                        $X + (($col + 0.5) * $starPitch)
                    } else {
                        $X + (($col + 1.0) * $starPitch)
                    }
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
            Draw-MapleLeaf $Graphics $midX $midY ($Height * 0.245) (Join-Path $PSScriptRoot 'assets\canada_maple_leaf.png')
        }
        'Australia' {
            Fill-Rectangle $Graphics '#012169' $X $Y $Width $Height
            Draw-UnionJack $Graphics $X $Y ($Width * 0.50) ($Height * 0.50)
            Draw-FlagStar $Graphics ($X + ($Width * 0.25)) ($Y + ($Height * 0.75)) ($Height * 0.15) 0 '#FFFFFF' 7
            Draw-FlagStar $Graphics ($X + ($Width * 0.75)) ($Y + ($Height * (5.0 / 6.0))) ($Height / 14) 0 '#FFFFFF' 7
            Draw-FlagStar $Graphics ($X + ($Width * 0.625)) ($Y + ($Height * 0.4375)) ($Height / 14) 0 '#FFFFFF' 7
            Draw-FlagStar $Graphics ($X + ($Width * 0.75)) ($Y + ($Height / 6)) ($Height / 14) 0 '#FFFFFF' 7
            Draw-FlagStar $Graphics ($X + ($Width * (31.0 / 36.0))) ($Y + ($Height * (89.0 / 240.0))) ($Height / 14) 0 '#FFFFFF' 7
            Draw-FlagStar $Graphics ($X + ($Width * 0.80)) ($Y + ($Height * (13.0 / 24.0))) ($Height / 24) 0 '#FFFFFF'
        }
        'Russia' {
            Fill-Rectangle $Graphics '#FFFFFF' $X $Y $Width ($Height / 3)
            Fill-Rectangle $Graphics '#0039A6' $X ($Y + ($Height / 3)) $Width ($Height / 3)
            Fill-Rectangle $Graphics '#D52B1E' $X ($Y + (2 * $Height / 3)) $Width ($Height / 3)
        }
        'Switzerland' {
            Fill-Rectangle $Graphics '#D52B1E' $X $Y $Width $Height
            $arm = $Height * 0.36
            $bar = $Height * 0.12
            Fill-Rectangle $Graphics '#FFFFFF' ($midX - ($bar / 2)) ($midY - ($arm / 2)) $bar $arm
            Fill-Rectangle $Graphics '#FFFFFF' ($midX - ($arm / 2)) ($midY - ($bar / 2)) $arm $bar
        }
        'Italy' {
            Fill-Rectangle $Graphics '#009246' $X $Y ($Width / 3) $Height
            Fill-Rectangle $Graphics '#FFFFFF' ($X + ($Width / 3)) $Y ($Width / 3) $Height
            Fill-Rectangle $Graphics '#CE2B37' ($X + (2 * $Width / 3)) $Y ($Width / 3) $Height
        }
        'Spain' {
            Fill-Rectangle $Graphics '#AA151B' $X $Y $Width ($Height * 0.25)
            Fill-Rectangle $Graphics '#F1BF00' $X ($Y + ($Height * 0.25)) $Width ($Height * 0.50)
            Fill-Rectangle $Graphics '#AA151B' $X ($Y + ($Height * 0.75)) $Width ($Height * 0.25)
            Draw-SpainShield $Graphics ($X + ($Width / 3)) $midY ($Height * 0.36)
        }
        'Turkey' {
            Fill-Rectangle $Graphics '#E30A17' $X $Y $Width $Height
            $crescentX = $X + ($Width * 0.37)
            $crescentY = $Y + ($Height * 0.60)
            $crescentOuterR = $Height * 0.40
            $crescentInnerR = $Height * 0.295
            Fill-Ellipse $Graphics '#FFFFFF' ($crescentX - $crescentOuterR) ($crescentY - $crescentOuterR) (2 * $crescentOuterR) (2 * $crescentOuterR)
            Fill-Ellipse $Graphics '#E30A17' ($crescentX + ($Height * 0.16) - $crescentInnerR) ($crescentY - $crescentInnerR) (2 * $crescentInnerR) (2 * $crescentInnerR)
            Draw-FlagStar $Graphics ($X + ($Width * 0.686)) ($Y + ($Height * 0.625)) ($Height * 0.185) -90 '#FFFFFF'
        }
        'India' {
            Fill-Rectangle $Graphics '#FF9933' $X $Y $Width ($Height / 3)
            Fill-Rectangle $Graphics '#FFFFFF' $X ($Y + ($Height / 3)) $Width ($Height / 3)
            Fill-Rectangle $Graphics '#138808' $X ($Y + (2 * $Height / 3)) $Width ($Height / 3)
            Draw-AshokaChakra $Graphics $midX $midY ($Height / 6)
        }
        'Malaysia' {
            Draw-MalaysiaFlag $Graphics $X $Y $Width $Height
        }
        'Thailand' {
            $unit = $Height / 6
            Fill-Rectangle $Graphics '#A51931' $X $Y $Width $unit
            Fill-Rectangle $Graphics '#FFFFFF' $X ($Y + $unit) $Width $unit
            Fill-Rectangle $Graphics '#2D2A4A' $X ($Y + (2 * $unit)) $Width (2 * $unit)
            Fill-Rectangle $Graphics '#FFFFFF' $X ($Y + (4 * $unit)) $Width $unit
            Fill-Rectangle $Graphics '#A51931' $X ($Y + (5 * $unit)) $Width $unit
        }
        'Indonesia' {
            Fill-Rectangle $Graphics '#CE1126' $X $Y $Width ($Height / 2)
            Fill-Rectangle $Graphics '#FFFFFF' $X ($Y + ($Height / 2)) $Width ($Height / 2)
        }
        'Vietnam' {
            Fill-Rectangle $Graphics '#DA251D' $X $Y $Width $Height
            Draw-FlagStar $Graphics $midX $midY ($Height * 0.24) 0 '#FFDE00'
        }
        'Brazil' {
            Draw-BrazilFlag $Graphics $X $Y $Width $Height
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
    Macau = 1.5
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
    Russia = 1.5
    Switzerland = 1.0
    Italy = 1.5
    Spain = 1.5
    Turkey = 1.5
    India = 1.5
    Malaysia = 2.0
    Thailand = 1.5
    Indonesia = 1.5
    Vietnam = 1.5
    Brazil = 1.428571
}

foreach ($entry in $regions.GetEnumerator()) {
    Write-RegionIcon -Name $entry.Key -AspectRatio $entry.Value
}

Write-Output ("Created {0} region icons (color + monochrome), 1024×1024 PNG." -f $regions.Count)
