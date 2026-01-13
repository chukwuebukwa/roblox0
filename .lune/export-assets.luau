--[[
	Export Assets Script

	Reads a .rbxl place file and exports services to .rbxm files

	Usage: lune run export-assets <path-to-place.rbxl>
]]

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")

-- Get place file path from args
local placeFile = process.args[1]
if not placeFile then
	print("Usage: lune run export-assets <path-to-place.rbxl>")
	print("Example: lune run export-assets game.rbxl")
	process.exit(1)
end

-- Check file exists
if not fs.isFile(placeFile) then
	print("Error: File not found: " .. placeFile)
	process.exit(1)
end

print("Reading place file: " .. placeFile)
local placeContents = fs.readFile(placeFile)
local game = roblox.deserializePlace(placeContents)

-- Create assets folder if needed
if not fs.isDir("assets") then
	fs.writeDir("assets")
end

-- Export each service that has non-script content worth saving
local servicesToExport = {
	{ name = "Workspace", skip = { "Terrain", "Camera" } }, -- Terrain exported separately
	{ name = "Lighting" },
	{ name = "SoundService" },
	{ name = "StarterGui" },
	{ name = "StarterPack" },
}

for _, serviceConfig in servicesToExport do
	local serviceName = serviceConfig.name
	local service = game:FindFirstChild(serviceName)

	if service and #service:GetChildren() > 0 then
		print("Exporting " .. serviceName .. "...")

		-- Filter out skipped items if specified
		if serviceConfig.skip then
			local children = {}
			for _, child in service:GetChildren() do
				local shouldSkip = false
				for _, skipName in serviceConfig.skip do
					if child.Name == skipName then
						shouldSkip = true
						break
					end
				end
				if not shouldSkip then
					table.insert(children, child)
				end
			end

			if #children > 0 then
				-- Create a folder to hold filtered children
				local folder = roblox.Instance.new("Folder")
				folder.Name = serviceName
				for _, child in children do
					child.Parent = folder
				end
				fs.writeFile("assets/" .. serviceName .. ".rbxm", roblox.serializeModel({ folder }))
				print("  -> assets/" .. serviceName .. ".rbxm")
			end
		else
			fs.writeFile("assets/" .. serviceName .. ".rbxm", roblox.serializeModel({ service }))
			print("  -> assets/" .. serviceName .. ".rbxm")
		end
	else
		print("Skipping " .. serviceName .. " (empty or not found)")
	end
end

-- Export Terrain separately (binary data)
local terrain = game:FindFirstChild("Workspace") and game.Workspace:FindFirstChild("Terrain")
if terrain then
	print("Exporting Terrain...")
	fs.writeFile("assets/Terrain.rbxm", roblox.serializeModel({ terrain }))
	print("  -> assets/Terrain.rbxm")
end

print("\nDone! Assets exported to ./assets/")
print("Now update your default.project.json to reference these files.")
