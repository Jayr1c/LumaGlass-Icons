param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

function New-RoundedRectanglePath {
    param(
        [single]$X,
        [single]$Y,
        [single]$Width,
        [single]$Height,
        [single]$Radius
    )

    $diameter = 2 * $Radius
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddArc($X, $Y, $diameter, $diameter, 180, 90)
    $path.AddArc($X + $Width - $diameter, $Y, $diameter, $diameter, 270, 90)
    $path.AddArc($X + $Width - $diameter, $Y + $Height - $diameter, $diameter, $diameter, 0, 90)
    $path.AddArc($X, $Y + $Height - $diameter, $diameter, $diameter, 90, 90)
    $path.CloseFigure()
    return $path
}

function Get-StarRotationToward {
    param(
        [single]$CenterX,
        [single]$CenterY,
        [single]$TargetX,
        [single]$TargetY
    )

    $direction = [Math]::Atan2(($TargetY - $CenterY), ($TargetX - $CenterX)) * 180 / [Math]::PI
    return $direction + 90
}

function Draw-Star {
    param(
        [System.Drawing.Graphics]$Graphics,
        [single]$CenterX,
        [single]$CenterY,
        [single]$OuterRadius,
        [single]$Rotation,
        [System.Drawing.Brush]$Brush
    )

    $points = [System.Drawing.PointF[]]::new(10)
    $innerRadius = $OuterRadius * 0.382
    for ($i = 0; $i -lt 10; $i++) {
        $radius = if (($i % 2) -eq 0) { $OuterRadius } else { $innerRadius }
        $angle = (-90 + $Rotation + (36 * $i)) * [Math]::PI / 180
        $points[$i] = [System.Drawing.PointF]::new(
            ($CenterX + [Math]::Cos($angle) * $radius),
            ($CenterY + [Math]::Sin($angle) * $radius)
        )
    }
    $Graphics.FillPolygon($Brush, $points)
}

function New-IconStarBrush {
    param(
        [ValidateSet('Color', 'BlackWhite')]
        [string]$Variant,
        [single]$CenterX,
        [single]$CenterY,
        [single]$Radius
    )

    if ($Variant -eq 'Color') {
        $bounds = [System.Drawing.RectangleF]::new(
            ($CenterX - $Radius),
            ($CenterY - $Radius),
            (2 * $Radius),
            (2 * $Radius)
        )
        $highlightGold = [System.Drawing.Color]::FromArgb(255, 255, 244, 166)
        $flagGold = [System.Drawing.Color]::FromArgb(255, 255, 222, 0)
        return [System.Drawing.Drawing2D.LinearGradientBrush]::new(
            $bounds,
            $highlightGold,
            $flagGold,
            [System.Drawing.Drawing2D.LinearGradientMode]::ForwardDiagonal
        )
    }

    return [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
}

function Write-FlagIcon {
    param(
        [string]$OutputPath,
        [ValidateSet('Color', 'BlackWhite')]
        [string]$Variant
    )

    $size = 1024
    $flagX = 20.0
    $flagY = 184.0
    $flagW = 984.0
    $flagH = 656.0
    $corner = 76.0
    $largeStarX = $flagX + ($flagW / 6)
    $largeStarY = $flagY + ($flagH / 4)
    $flagPath = New-RoundedRectanglePath -X $flagX -Y $flagY -Width $flagW -Height $flagH -Radius $corner

    $bitmap = [System.Drawing.Bitmap]::new($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $graphics.Clear([System.Drawing.Color]::Transparent)

    if ($Variant -eq 'Color') {
        $topColor = [System.Drawing.Color]::FromArgb(255, 237, 59, 42)
        $bottomColor = [System.Drawing.Color]::FromArgb(255, 213, 29, 16)
    } else {
        $topColor = [System.Drawing.Color]::FromArgb(255, 126, 126, 126)
        $bottomColor = [System.Drawing.Color]::FromArgb(255, 91, 91, 91)
        $starColor = [System.Drawing.Color]::FromArgb(255, 250, 250, 250)
    }

    $flagBounds = [System.Drawing.RectangleF]::new($flagX, $flagY, $flagW, $flagH)
    $flagBrush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        $flagBounds,
        $topColor,
        $bottomColor,
        [System.Drawing.Drawing2D.LinearGradientMode]::Vertical
    )
    $graphics.FillPath($flagBrush, $flagPath)

    if ($Variant -eq 'Color') {
        # Diffuse light fades across the flag, with a short specular edge along the upper-left corner.
        $reflectionPath = [System.Drawing.Drawing2D.GraphicsPath]::new()
        $reflectionBounds = [System.Drawing.RectangleF]::new(
            ($flagX - ($flagW * 0.15)),
            ($flagY - ($flagH * 0.35)),
            ($flagW * 0.95),
            ($flagH * 0.90)
        )
        $reflectionPath.AddEllipse($reflectionBounds)
        $reflectionBrush = [System.Drawing.Drawing2D.PathGradientBrush]::new($reflectionPath)
        $reflectionBrush.CenterColor = [System.Drawing.Color]::FromArgb(48, 255, 255, 255)
        $reflectionBrush.SurroundColors = [System.Drawing.Color[]]@([System.Drawing.Color]::FromArgb(0, 255, 255, 255))
        $graphics.SetClip($flagPath)
        $graphics.FillPath($reflectionBrush, $reflectionPath)
        $graphics.ResetClip()

        $glossPath = [System.Drawing.Drawing2D.GraphicsPath]::new()
        $glossPath.AddArc($flagX, $flagY, (2 * $corner), (2 * $corner), 180, 90)
        $glossPath.AddLine(($flagX + $corner), $flagY, ($flagX + ($flagW * 0.28)), $flagY)
        $glossPen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(92, 255, 255, 255), 3.2)
        $glossPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
        $graphics.DrawPath($glossPen, $glossPath)

        $reflectionPath.Dispose()
        $reflectionBrush.Dispose()
        $glossPath.Dispose()
        $glossPen.Dispose()
    }

    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half

    $starCenters = @(
        [System.Drawing.PointF]::new(($flagX + $flagW / 3), ($flagY + $flagH / 10)),
        [System.Drawing.PointF]::new(($flagX + $flagW * 0.40), ($flagY + $flagH / 5)),
        [System.Drawing.PointF]::new(($flagX + $flagW * 0.40), ($flagY + $flagH * 0.35)),
        [System.Drawing.PointF]::new(($flagX + $flagW / 3), ($flagY + $flagH * 0.45))
    )

    $largeStarRadius = $flagH * 0.15
    $largeStarBrush = New-IconStarBrush -Variant $Variant -CenterX $largeStarX -CenterY $largeStarY -Radius $largeStarRadius
    Draw-Star -Graphics $graphics -CenterX $largeStarX -CenterY $largeStarY -OuterRadius $largeStarRadius -Rotation 0 -Brush $largeStarBrush
    $largeStarBrush.Dispose()

    foreach ($center in $starCenters) {
        $rotation = Get-StarRotationToward -CenterX $center.X -CenterY $center.Y -TargetX $largeStarX -TargetY $largeStarY
        $smallStarRadius = $flagH * 0.05
        $smallStarBrush = New-IconStarBrush -Variant $Variant -CenterX $center.X -CenterY $center.Y -Radius $smallStarRadius
        Draw-Star -Graphics $graphics -CenterX $center.X -CenterY $center.Y -OuterRadius $smallStarRadius -Rotation $rotation -Brush $smallStarBrush
        $smallStarBrush.Dispose()
    }

    $edgePen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(64, 255, 255, 255), 2.2)
    $edgePen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $graphics.DrawPath($edgePen, $flagPath)
    $bitmap.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)

    $graphics.Dispose()
    $bitmap.Dispose()
    $flagPath.Dispose()
    $flagBrush.Dispose()
    $edgePen.Dispose()
}

$colorDir = Join-Path $ProjectRoot 'icons\Color'
$monoDir = Join-Path $ProjectRoot 'icons\BlackWhite'
New-Item -ItemType Directory -Path $colorDir, $monoDir -Force | Out-Null

Write-FlagIcon -OutputPath (Join-Path $colorDir 'China.png') -Variant Color
Write-FlagIcon -OutputPath (Join-Path $monoDir 'China.png') -Variant BlackWhite

Write-Output "Created 1024x1024 PNG icons in: $colorDir and $monoDir"
