param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [ValidateSet(1024, 144)]
    [int]$Resolution = 1024
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$names = @('China','Hong_Kong','Macau','Taiwan','Japan','Singapore','South_Korea','United_States','United_Kingdom','Germany','France','Netherlands','Canada','Australia','Russia','Switzerland','Italy','Spain','Turkey','India','Malaysia','Thailand','Indonesia','Vietnam','Brazil')
$iconRelativeRoot = if ($Resolution -eq 144) { 'icons\144' } else { 'icons' }
$previewRelativeRoot = if ($Resolution -eq 144) { 'previews\144' } else { 'previews' }
$previewDir = Join-Path $ProjectRoot $previewRelativeRoot
New-Item -ItemType Directory -Path $previewDir -Force | Out-Null
$columns = 4
$cellHeight = 270
$rowCount = [Math]::Ceiling($names.Count / $columns)
$sheetHeight = $rowCount * $cellHeight

foreach ($variant in @('Color', 'BlackWhite')) {
    $sheet = [System.Drawing.Bitmap]::new(1024, $sheetHeight)
    $graphics = [System.Drawing.Graphics]::FromImage($sheet)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $graphics.Clear([System.Drawing.Color]::FromArgb(245, 246, 248))
    $font = [System.Drawing.Font]::new('Segoe UI', 13)
    $labelBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(50, 55, 63))

    for ($i = 0; $i -lt $names.Count; $i++) {
        $column = $i % $columns
        $row = [int][Math]::Floor($i / $columns)
        $cellX = $column * 256
        $cellY = $row * 270
        $imagePath = Join-Path $ProjectRoot (Join-Path $iconRelativeRoot (Join-Path $variant ($names[$i] + '.png')))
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

Write-Output "Updated $Resolution px preview sheets in: $previewDir"
