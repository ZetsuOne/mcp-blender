#Requires -Version 5.1
<#
.SYNOPSIS
  Copies MCP for Blender addon into the local Blender 5.3 addons folder.
#>
$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$SourceAddon = Join-Path $ProjectRoot "addon\blender_mcp.py"

if (-not (Test-Path $SourceAddon)) {
    throw "Addon not found: $SourceAddon"
}

$BlenderVersions = @("5.3", "5.2", "5.1", "5.0", "4.5", "4.4", "4.3", "4.2")
$Installed = @()

foreach ($ver in $BlenderVersions) {
    $addonsDir = Join-Path $env:APPDATA "Blender Foundation\Blender\$ver\scripts\addons"
    $userConfig = Join-Path $env:APPDATA "Blender Foundation\Blender\$ver\config"
    if (-not (Test-Path $userConfig) -and $ver -ne "5.3") {
        continue
    }
    New-Item -ItemType Directory -Force -Path $addonsDir | Out-Null
    $dest = Join-Path $addonsDir "blender_mcp.py"
    if (Test-Path $dest) {
        Copy-Item -Force $dest "$dest.bak"
    }
    Copy-Item -Force $SourceAddon $dest
    $Installed += $dest
    Write-Host "Installed: $dest"
}

if ($Installed.Count -eq 0) {
    $fallback = Join-Path $env:APPDATA "Blender Foundation\Blender\5.3\scripts\addons"
    New-Item -ItemType Directory -Force -Path $fallback | Out-Null
    $dest = Join-Path $fallback "blender_mcp.py"
    Copy-Item -Force $SourceAddon $dest
    Write-Host "Installed (fallback 5.3): $dest"
}

Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Open Blender"
Write-Host "  2. Edit -> Preferences -> Add-ons"
Write-Host "  3. Enable: Interface: MCP for Blender"
Write-Host "  4. In 3D View press N -> MCP for Blender -> Start MCP Server"
