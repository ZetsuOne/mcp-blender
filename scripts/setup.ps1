#Requires -Version 5.1
<#
.SYNOPSIS
  Full local setup for MCP for Blender + Cursor on Windows.
#>
$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

Write-Host "==> Refresh PATH"
$env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
    [System.Environment]::GetEnvironmentVariable("Path", "User")

Write-Host "==> Check uv"
if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
    Write-Host "uv not found. Installing via winget..."
    winget install --id=astral-sh.uv -e --accept-package-agreements --accept-source-agreements
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
        [System.Environment]::GetEnvironmentVariable("Path", "User")
}
uv --version

Write-Host "==> Install Blender addon"
& "$PSScriptRoot\install-addon.ps1"

Write-Host "==> Ensure project Cursor MCP config"
$cursorDir = Join-Path $ProjectRoot ".cursor"
New-Item -ItemType Directory -Force -Path $cursorDir | Out-Null
$mcpJson = Join-Path $cursorDir "mcp.json"
@"
{
  "mcpServers": {
    "blender": {
      "command": "cmd",
      "args": ["/c", "uvx", "mcp-for-blender"]
    }
  }
}
"@ | Set-Content -Encoding UTF8 -Path $mcpJson
Write-Host "Wrote $mcpJson"

Write-Host "==> Merge into global Cursor MCP config (~/.cursor/mcp.json)"
$globalMcp = Join-Path $env:USERPROFILE ".cursor\mcp.json"
New-Item -ItemType Directory -Force -Path (Split-Path $globalMcp) | Out-Null

$blenderEntry = @{
    command = "cmd"
    args    = @("/c", "uvx", "mcp-for-blender")
}

if (Test-Path $globalMcp) {
    Copy-Item -Force $globalMcp "$globalMcp.bak"
    $cfg = Get-Content -Raw $globalMcp | ConvertFrom-Json
    if (-not $cfg.mcpServers) {
        $cfg | Add-Member -NotePropertyName mcpServers -NotePropertyValue ([pscustomobject]@{}) -Force
    }
    $cfg.mcpServers | Add-Member -NotePropertyName blender -NotePropertyValue ([pscustomobject]$blenderEntry) -Force
    $cfg | ConvertTo-Json -Depth 10 | Set-Content -Encoding UTF8 -Path $globalMcp
    Write-Host "Updated $globalMcp (backup: $globalMcp.bak)"
}
else {
    @{
        mcpServers = @{
            blender = $blenderEntry
        }
    } | ConvertTo-Json -Depth 10 | Set-Content -Encoding UTF8 -Path $globalMcp
    Write-Host "Created $globalMcp"
}

Write-Host "==> Prefetch MCP server package (uvx)"
uvx mcp-for-blender --help 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Prefetch note: first Cursor connect will download mcp-for-blender automatically."
}

Write-Host ""
Write-Host "Done."
Write-Host "1. Fully quit Cursor (including tray) and reopen."
Write-Host "2. Open Blender 5.3 -> Preferences -> Add-ons -> enable MCP for Blender."
Write-Host "3. Press N in 3D View -> MCP for Blender -> Start MCP Server."
Write-Host "4. In Cursor chat ask: create a red metal sphere in Blender."
