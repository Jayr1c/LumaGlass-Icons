param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'render_china.ps1') -ProjectRoot $ProjectRoot
& (Join-Path $PSScriptRoot 'render_common_regions.ps1') -ProjectRoot $ProjectRoot
& (Join-Path $PSScriptRoot 'make_contact_sheets.ps1') -ProjectRoot $ProjectRoot
& (Join-Path $PSScriptRoot 'make_144_icons.ps1') -ProjectRoot $ProjectRoot
