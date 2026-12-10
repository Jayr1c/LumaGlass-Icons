param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$size = 144
foreach ($variant in @('Color', 'BlackWhite')) {
    $sourceDir = Join-Path $ProjectRoot (Join-Path 'icons' $variant)
    $targetDir = Join-Path $ProjectRoot (Join-Path 'icons\144' $variant)
    New-Item -ItemType Directory -Path $targetDir -Force | Out-Null

    foreach ($file in Get-ChildItem -Path $sourceDir -Filter '*.png' -File | Sort-Object Name) {
        $source = [System.Drawing.Bitmap]::FromFile($file.FullName)
        $target = [System.Drawing.Bitmap]::new($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $graphics = [System.Drawing.Graphics]::FromImage($target)
        try {
            $graphics.Clear([System.Drawing.Color]::Transparent)
            $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
            $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
            $destination = [System.Drawing.Rectangle]::new(0, 0, $size, $size)
            $graphics.DrawImage($source, $destination)
            $target.Save((Join-Path $targetDir $file.Name), [System.Drawing.Imaging.ImageFormat]::Png)
        } finally {
            $graphics.Dispose()
            $source.Dispose()
            $target.Dispose()
        }
    }
}

& (Join-Path $PSScriptRoot 'make_contact_sheets.ps1') -ProjectRoot $ProjectRoot -Resolution $size
Write-Output "Created 144×144 PNG icon variants in: $(Join-Path $ProjectRoot 'icons\144')"
