# Project Checkpoint

## What This Project Is
A fresh Roblox game project set up with professional tooling (Rojo, Wally, Git). Previously was working on an "eggroll" game with stages, items (grapple hook, jetpack), and a skin system. Starting fresh here with proper tooling.

## Current Setup Status
- **Rokit**: Installed with Rojo + Wally + wally-package-types
- **Wally packages**: React and ReactRoblox installed
- **Git**: Initialized
- **Linting**: selene.toml configured

## How to Run

### 1. Start Rojo Server
```bash
cd /Users/jimmyjiggler/Documents/robloxprojects/tutorial
~/.rokit/bin/rojo serve
```

### 2. Connect in Roblox Studio
- Open new Baseplate in Studio
- Click Rojo plugin → Connect
- Save the place file

## Project Structure
```
tutorial/
├── src/
│   ├── client/          # LocalScripts (StarterPlayerScripts)
│   ├── server/          # Scripts (ServerScriptService)
│   └── shared/          # ModuleScripts (ReplicatedStorage)
├── Packages/            # Wally packages (React, ReactRoblox)
├── default.project.json # Rojo config
├── wally.toml           # Package dependencies
├── rokit.toml           # Tool versions
└── selene.toml          # Linter config
```

## Installed Packages
- `React` - UI component library (jsdotlua/react@17.1.0)
- `ReactRoblox` - Roblox renderer for React

## Using React
```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)

-- Example component
local function HelloWorld()
    return React.createElement("TextLabel", {
        Text = "Hello from React!",
        Size = UDim2.new(0, 200, 0, 50),
        Position = UDim2.new(0.5, -100, 0.5, -25),
        BackgroundColor3 = Color3.fromRGB(50, 50, 50),
        TextColor3 = Color3.fromRGB(255, 255, 255),
    })
end

-- Mount to PlayerGui
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Parent = playerGui

local root = ReactRoblox.createRoot(screenGui)
root:render(React.createElement(HelloWorld))
```

## Next Steps (TODO)
1. [ ] Create new Roblox place and connect Rojo
2. [ ] Build a simple React component to test setup
3. [ ] Create SkinSelector UI with React
4. [ ] Build out game features (stages, items, etc.)

## Reference Docs
- React Luau docs: https://react-luau.dev/
- Local reference: /Users/jimmyjiggler/Documents/mcp/robloxstudio-mcp/docs/react-luau-reference.md

## Previous Eggroll Game Features (to potentially rebuild)
- Stage system (Stage1, Stage2, Stage3, Stage4)
- Boost system (cooldown-based and consumable modes)
- Items: Grapple Hook, Jetpack (modular, reusable)
- Item UI hotbar
- Skin system (planned but not fully implemented)
- ChargedJump death effects

## Commands Reference
```bash
# Start Rojo
~/.rokit/bin/rojo serve

# Install new packages after editing wally.toml
~/.rokit/bin/wally install

# Generate package types (for IntelliSense)
~/.rokit/bin/wally-package-types --sourcemap sourcemap.json Packages/
```
