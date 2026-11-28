#Requires -Version 5.1
<#
.SYNOPSIS
  Adds/updates the blender MCP server entry in ~/.cursor/mcp.json
#>
$ErrorActionPreference = "Stop"

$globalMcp = Join-Path $env:USERPROFILE ".cursor\mcp.json"
New-Item -ItemType Directory -Force -Path (Split-Path $globalMcp) | Out-Null

$blenderEntry = [ordered]@{
    command = "cmd"
    args    = @("/c", "uvx", "mcp-for-blender")
}

if (Test-Path $globalMcp) {
    Copy-Item -Force $globalMcp "$globalMcp.bak"
    $raw = Get-Content -Raw $globalMcp
    $cfg = if ([string]::IsNullOrWhiteSpace($raw)) { [pscustomobject]@{} } else { $raw | ConvertFrom-Json }
}
else {
    $cfg = [pscustomobject]@{}
}

if (-not ($cfg.PSObject.Properties.Name -contains "mcpServers") -or $null -eq $cfg.mcpServers) {
    $cfg | Add-Member -NotePropertyName mcpServers -NotePropertyValue ([pscustomobject]@{}) -Force
}

$cfg.mcpServers | Add-Member -NotePropertyName blender -NotePropertyValue ([pscustomobject]$blenderEntry) -Force
($cfg | ConvertTo-Json -Depth 10) | Set-Content -Encoding UTF8 -Path $globalMcp
Write-Host "blender MCP entry written to $globalMcp"
