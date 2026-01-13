# Tutorial Project

A fully managed Roblox project using Rojo, Wally, and Lune.

## Quick Start

```bash
git clone <repo-url>
cd tutorial
rokit install          # Install tools (rojo, wally, lune)
wally install          # Install packages (React, etc.)
rojo build -o game.rbxl  # Build the place file

# Open game.rbxl in Roblox Studio
```

## Project Structure

```
tutorial/
├── src/
│   ├── client/        # Client scripts (StarterPlayerScripts)
│   ├── server/        # Server scripts (ServerScriptService)
│   └── shared/        # Shared modules (ReplicatedStorage)
├── assets/            # Exported .rbxm files (terrain, models, etc.)
│   ├── Workspace.rbxm
│   └── Terrain.rbxm
├── .lune/
│   └── export-assets.luau  # Asset export script
├── Packages/          # Wally packages (gitignored)
├── default.project.json
├── rokit.toml         # Tool versions
├── wally.toml         # Package dependencies
└── wally.lock         # Lock file
```

## Tools

| Tool | Purpose |
|------|---------|
| [Rokit](https://github.com/rojo-rbx/rokit) | Toolchain manager |
| [Rojo](https://rojo.space/) | Sync files to Roblox Studio |
| [Wally](https://wally.run/) | Package manager |
| [Lune](https://lune-org.github.io/docs/) | Luau runtime for automation |

---

## Daily Workflow

### Working on Code

```bash
rojo serve
# Connect via Rojo plugin in Studio
# Edit code in VS Code - changes sync live
```

### After Changing Things in Studio

When you modify models, terrain, lighting, etc. in Studio:

```bash
# 1. Save your place
#    File > Save As > myplace.rbxlx

# 2. Export assets
lune run export-assets myplace.rbxlx

# 3. Commit
git add assets/
git commit -m "Update assets"
git push
```

### Building the Place from Scratch

```bash
rojo build -o game.rbxl
# Open game.rbxl in Studio
```

---

## Commands Reference

| Command | Description |
|---------|-------------|
| `rokit install` | Install/update tools |
| `wally install` | Install packages |
| `rojo serve` | Start live sync server |
| `rojo build -o game.rbxl` | Build place from project |
| `lune run export-assets <file>` | Export Studio assets to .rbxm |

---

## What Gets Committed

| Path | Committed | Notes |
|------|-----------|-------|
| `src/` | Yes | Scripts |
| `assets/` | Yes | Exported models/terrain |
| `.lune/` | Yes | Automation scripts |
| `default.project.json` | Yes | Build config |
| `rokit.toml` | Yes | Tool versions |
| `wally.toml` | Yes | Package deps |
| `wally.lock` | Yes | Reproducible builds |
| `Packages/` | No | Run `wally install` |
| `*.rbxl` / `*.rbxlx` | No | Run `rojo build` |

---

## How It Works

This is a **fully managed** Rojo setup:

1. **Scripts** live in `src/` - synced via Rojo
2. **Assets** (models, terrain) are exported from Studio as `.rbxm` files using Lune
3. **Packages** (React, etc.) are managed by Wally
4. **Place files** are generated from project config + assets

Anyone can clone and build the complete game:
```bash
rokit install && wally install && rojo build -o game.rbxl
```

---

## Adding/Updating Assets

1. Build or modify in Roblox Studio
2. Save the place as `.rbxlx`
3. Run `lune run export-assets <file.rbxlx>`
4. Commit the `assets/` folder

---

## Packages

Managed via [Wally](https://wally.run/). See `wally.toml`.

Current packages:
- `react` - React for Roblox
- `react-roblox` - React Roblox renderer
