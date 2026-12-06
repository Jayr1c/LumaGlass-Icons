param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$names = @('China','Hong_Kong','Taiwan','Japan','Singapore','South_Korea','United_States','United_Kingdom','Germany','France','Netherlands','Canada','Australia','Russia','Switzerland','Italy','Spain','Turkey','India','Thailand','Indonesia','Vietnam','Brazil')
$previewDir = Join-Path $ProjectRoot 'previews'
New-Item -ItemType Directory -Path $previewDir -Force | Out-Null

foreach ($variant in @('Color', 'BlackWhite')) {
    $sheet = [System.Drawing.Bitmap]::new(1024, 1620)
    $graphics = [System.Drawing.Graphics]::FromImage($sheet)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $graphics.Clear([System.Drawing.Color]::FromArgb(245, 246, 248))
    $font = [System.Drawing.Font]::new('Segoe UI', 13)
    $labelBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(50, 55, 63))

    for ($i = 0; $i -lt $names.Count; $i++) {
        $column = $i % 4
        $row = [int][Math]::Floor($i / 4)
        $cellX = $column * 256
        $cellY = $row * 270
        $imagePath = Join-Path $ProjectRoot (Join-Path 'icons' (Join-Path $variant ($names[$i] + '.png')))
        $source = [System.Drawing.Image]::FromFile($imagePath)
        $destination = [System.Drawing.Rectangle]::new(($cellX + 24), ($cellY + 8), 208, 208)
        $graphics.DrawImage($source, $destination)
        $graphics.DrawString($names[$i], $font, $labelBrush, ($cellX + 18), ($cellY + 224))
        $source.Dispose()
    }

    $outputPath = Join-Path $previewDir ($variant + '.png')
    $sheet.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $graphics.Dispose(); $sheet.Dispose(); $font.Dispose(); $labelBrush.Dispose()
}

Write-Output "Updated preview sheets in: $previewDir"
