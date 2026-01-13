--[[
	KatamariController - Client-side feedback for Katamari game

	Player moves normally with default Roblox controls.
	This script just handles UI feedback when collecting objects.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

-- State
local ball: BasePart? = nil

-- Wait for remotes
local function waitForRemotes()
	local remotes = ReplicatedStorage:WaitForChild("KatamariRemotes", 10)
	if not remotes then
		warn("[KatamariController] Remotes not found!")
		return nil
	end
	return remotes
end

local remotes = waitForRemotes()
if not remotes then return end

-- Ball spawned handler
remotes.BallSpawned.OnClientEvent:Connect(function(spawnedBall: BasePart)
	ball = spawnedBall
	print("[KatamariController] Ball spawned! Walk around to push it into objects.")
end)

-- Object collected handler
remotes.ObjectCollected.OnClientEvent:Connect(function(collectedBall, object, newSize)
	if collectedBall == ball then
		print("[KatamariController] Collected:", object.Name, "- Ball size:", string.format("%.1f", newSize))
		-- TODO: Add UI feedback (sound, particles, etc.)
	end
end)

print("[KatamariController] Loaded! Waiting for ball...")
