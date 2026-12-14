English | [Русский](README_RU.md)

# mcp-blender

Local bridge between **Cursor** and **Blender 5.3** via [MCP for Blender](https://github.com/ahujasid/mcp-for-blender) (`mcp-for-blender` on PyPI).

Cursor talks to the MCP server (`uvx mcp-for-blender`). The server talks to a socket opened by the Blender addon. You control the scene from chat: create objects, materials, lights, run Python in Blender, and more.

## What is in this folder

| Path | Purpose |
| --- | --- |
| `addon/blender_mcp.py` | Blender addon (copy of upstream MCP for Blender) |
| `.cursor/mcp.json` | Project-scoped Cursor MCP config (Windows) |
| `config/cursor-mcp.windows.json` | Ready-to-paste Windows config |
| `config/cursor-mcp.unix.json` | Ready-to-paste macOS/Linux config |
| `scripts/setup.ps1` | One-shot Windows setup (uv + addon + Cursor config) |
| `scripts/install-addon.ps1` | Copy addon into Blender user addons |
| `scripts/merge-cursor-mcp.ps1` | Merge `blender` into `~/.cursor/mcp.json` |
| `scripts/create_oceanblue_sphere.py` | Demo script: creates an ocean-blue metallic sphere and starts the MCP server |

Detected Blender on this machine:

```text
C:\Program Files\Blender Foundation\Blender 5.3\blender.exe
```

Addon target folder:

```text
%APPDATA%\Blender Foundation\Blender\5.3\scripts\addons\blender_mcp.py
```

## Prerequisites

1. **Blender 5.3** (already installed)
2. **[uv](https://docs.astral.sh/uv/)** — runs the MCP server via `uvx`
3. **Cursor** with MCP enabled

Install uv if missing:

```powershell
winget install --id=astral-sh.uv -e
```

Close and reopen the terminal after installing uv.

## Quick setup (Windows)

From this folder:

```powershell
cd C:\Projects\mcp-blender
powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1
```

This will:

1. Ensure `uv` is available
2. Install `blender_mcp.py` into Blender 5.3 addons
3. Write project `.cursor/mcp.json`
4. Merge a `blender` entry into `%USERPROFILE%\.cursor\mcp.json`

Then:

1. **Fully quit Cursor** (system tray too) and open it again
2. Open **Blender 5.3 or older**
3. **Edit → Preferences → Add-ons** → enable **Interface: MCP for Blender**
4. In the 3D Viewport press **N** → tab **MCP for Blender** → **Start MCP Server** (if it is not already running)
5. In Cursor ask something like: *create a red metal sphere*

## Manual Cursor config

**Settings → MCP → Add new global MCP server**, or put this in `.cursor/mcp.json`:

```json
{
  "mcpServers": {
    "blender": {
      "command": "cmd",
      "args": ["/c", "uvx", "mcp-for-blender"]
    }
  }
}
```

Windows GUI apps often do not see `uvx` on `PATH`. The `cmd /c` wrapper avoids `spawn uvx ENOENT`. If it still fails, replace `uvx` with the full path from `where.exe uvx`.

## How it works

```text
Cursor  --stdio-->  uvx mcp-for-blender  --socket-->  Blender addon (MCP for Blender)
```

- Only run **one** MCP client against Blender at a time (do not connect Cursor and Claude Desktop together).
- Blender must be open with the addon server running.
- First `uvx` run downloads the PyPI package; later starts are faster.

## Demo script: ocean-blue sphere

`scripts/create_oceanblue_sphere.py` builds a demo scene and starts the MCP server, so you can test Cursor → Blender in one step.

What it does:

- Removes the default `Cube` if present
- Creates a UV sphere (64 × 32 segments, radius 1.0) named **OceanBlueSphere** with smooth shading
- Assigns the material **OceanBlueMetal**: Principled BSDF, base color `(0.0, 0.345, 0.655)` ≈ `#0077BE`, metallic = 1.0, roughness = 0.18
- Starts the MCP server via `bpy.ops.blendermcp.start_server()` in a timer (first interval 1.5 s) — requires the addon to be enabled

Run it from Blender's **Scripting** workspace (paste into the text editor and press `Alt+P`), or from the command line:

```powershell
"C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --python scripts/create_oceanblue_sphere.py
```

The script is idempotent: if **OceanBlueSphere** already exists, creation is skipped and the server is left running (or started).

## Useful commands

```powershell
# Reinstall / update addon from this repo copy
.\scripts\install-addon.ps1

# Only update global Cursor MCP entry
.\scripts\merge-cursor-mcp.ps1

# Refresh addon from GitHub
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/ahujasid/mcp-for-blender/main/addon.py" `
  -OutFile ".\addon\blender_mcp.py" -UseBasicParsing
.\scripts\install-addon.ps1

# Prefetch / update MCP server package
uvx mcp-for-blender --help
```

Official one-liner (optional alternative to this project):

```powershell
irm https://www.mcp-for-blender.com/install.ps1 | iex
# or
uvx mcp-for-blender setup
```

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| `spawn uvx ENOENT` | Use the Windows `cmd /c uvx ...` config; fully restart Cursor; confirm `where.exe uvx` |
| MCP tools missing in Cursor | Restart Cursor from tray; check Settings → MCP that `blender` is green |
| Cannot connect to Blender | Open Blender, enable addon, press **N** → **Start MCP Server** |
| Addon not listed | Run `.\scripts\install-addon.ps1`, restart Blender, search preferences for `MCP` |
| Port / connection busy | Close other MCP clients; restart Blender addon server |

## Upstream

- Repo: https://github.com/ahujasid/mcp-for-blender
- Docs: https://www.mcp-for-blender.com/
- PyPI: `mcp-for-blender` (legacy alias: `blender-mcp`)

Addon in this folder is a local copy for offline install and version pinning. Update it from upstream when you need newer features.
