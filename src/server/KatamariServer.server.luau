--[[
	KatamariServer - Simple Katamari

	Ball is ANCHORED (no physics)
	Ball positioned in front of player every frame
	Rotation faked based on movement
	Collection via spatial query
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Config
local INITIAL_BALL_SIZE = 3
local BALL_OFFSET = 4           -- Base studs in front of player
local BALL_OFFSET_SCALE = 0.5   -- Additional offset per ball size unit
local SPEED_OFFSET_SCALE = 0.15 -- Extra offset based on player speed
local BALL_SMOOTHING = 0.4      -- How fast ball catches up (0-1)
local MIN_SIZE_RATIO = 0.8      -- Can pick up objects up to 80% of ball's size

-- Store player data
local playerData = {}

-- Create RemoteEvents
local function setupRemotes()
	local remotes = Instance.new("Folder")
	remotes.Name = "KatamariRemotes"
	remotes.Parent = ReplicatedStorage

	local ballSpawned = Instance.new("RemoteEvent")
	ballSpawned.Name = "BallSpawned"
	ballSpawned.Parent = remotes

	local objectCollected = Instance.new("RemoteEvent")
	objectCollected.Name = "ObjectCollected"
	objectCollected.Parent = remotes

	return remotes
end

local remotes = setupRemotes()

-- Calculate the "size" of a model or part
local function getObjectSize(object: Instance): number
	if object:IsA("BasePart") then
		local size = object.Size
		return (size.X + size.Y + size.Z) / 3
	elseif object:IsA("Model") then
		local _, size = object:GetBoundingBox()
		return (size.X + size.Y + size.Z) / 3
	end
	return 0
end

-- Check if object is collectible
local function isCollectible(object: Instance): boolean
	if object.Name == "Baseplate" then return false end
	if object:IsA("Terrain") then return false end
	if object:HasTag("KatamariBall") then return false end
	if object:HasTag("Collected") then return false end

	local player = Players:GetPlayerFromCharacter(object) or Players:GetPlayerFromCharacter(object.Parent)
	if player then return false end

	if object:IsA("BasePart") then return true end
	if object:IsA("Model") and object.PrimaryPart then return true end

	return false
end

-- Weld collected object to the ball
local function collectObject(ball: BasePart, object: Instance)
	if object:HasTag("Collected") then return end

	object:AddTag("Collected")

	if object:IsA("BasePart") then
		object.Anchored = false
		object.CanCollide = false

		local weld = Instance.new("WeldConstraint")
		weld.Part0 = ball
		weld.Part1 = object
		weld.Parent = object
	elseif object:IsA("Model") then
		for _, part in object:GetDescendants() do
			if part:IsA("BasePart") then
				part.Anchored = false
				part.CanCollide = false
			end
		end

		if object.PrimaryPart then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = ball
			weld.Part1 = object.PrimaryPart
			weld.Parent = object.PrimaryPart
		end
	end

	-- Grow the ball
	local objectSize = getObjectSize(object)
	local growthAmount = objectSize * 0.1
	ball.Size = ball.Size + Vector3.new(growthAmount, growthAmount, growthAmount)

	print("[Katamari] Collected:", object.Name)
	remotes.ObjectCollected:FireAllClients(ball, object, ball.Size.X)
end

-- Create the ball for a player
local function createBall(player: Player, character: Model)
	local rootPart = character:WaitForChild("HumanoidRootPart", 5)
	if not rootPart then return end

	-- Create simple ball - ANCHORED, no physics
	local ball = Instance.new("Part")
	ball.Name = player.Name .. "_Katamari"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(INITIAL_BALL_SIZE, INITIAL_BALL_SIZE, INITIAL_BALL_SIZE)
	ball.BrickColor = BrickColor.new("Bright green")
	ball.Material = Enum.Material.SmoothPlastic
	ball.Anchored = true        -- NO PHYSICS - we position it manually
	ball.CanCollide = false     -- No collisions
	ball:AddTag("KatamariBall")
	ball.Parent = workspace

	-- Store data
	playerData[player] = {
		ball = ball,
		totalDistance = 0,
	}

	remotes.BallSpawned:FireClient(player, ball)
	print("[Katamari] Ball created for", player.Name)
	return ball
end

-- Update everything every frame
RunService.Heartbeat:Connect(function(dt)
	for player, data in playerData do
		local character = player.Character
		if not character then continue end

		local rootPart = character:FindFirstChild("HumanoidRootPart")
		if not rootPart then continue end

		local ball = data.ball
		if not ball or not ball.Parent then continue end

		local ballSize = ball.Size.X
		local ballRadius = ballSize / 2

		-- Calculate player speed for dynamic offset
		local velocity = rootPart.AssemblyLinearVelocity
		local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude

		-- Offset increases when running so you don't catch up to ball
		local baseOffset = BALL_OFFSET + (ballSize - INITIAL_BALL_SIZE) * BALL_OFFSET_SCALE
		local speedOffset = speed * SPEED_OFFSET_SCALE
		local totalOffset = baseOffset + speedOffset

		-- Target position: IN FRONT of player, ON THE GROUND
		local forward = rootPart.CFrame.LookVector
		local targetPos = rootPart.Position + forward * totalOffset
		targetPos = Vector3.new(targetPos.X, ballRadius, targetPos.Z)

		-- Smooth lerp to target (prevents jerky movement)
		local currentPos = ball.Position
		local smoothPos = currentPos:Lerp(targetPos, BALL_SMOOTHING)
		smoothPos = Vector3.new(smoothPos.X, ballRadius, smoothPos.Z)  -- Keep Y exact

		-- Calculate movement for fake rolling
		local movement = Vector3.new(smoothPos.X - currentPos.X, 0, smoothPos.Z - currentPos.Z)
		local distance = movement.Magnitude

		-- Fake rolling rotation
		if distance > 0.01 then
			data.totalDistance = data.totalDistance + distance
			local rotationAngle = data.totalDistance / ballRadius

			-- Roll axis is perpendicular to movement direction
			local moveDir = movement.Unit
			local rollAxis = moveDir:Cross(Vector3.yAxis)
			if rollAxis.Magnitude > 0.01 then
				rollAxis = rollAxis.Unit
				local rollCFrame = CFrame.fromAxisAngle(rollAxis, rotationAngle)
				ball.CFrame = CFrame.new(smoothPos) * rollCFrame
			else
				ball.Position = smoothPos
			end
		else
			ball.Position = smoothPos
		end

		-- COLLECTION via spatial query
		local overlapParams = OverlapParams.new()
		overlapParams.FilterType = Enum.RaycastFilterType.Exclude
		overlapParams.FilterDescendantsInstances = {ball, character}

		local nearbyParts = workspace:GetPartBoundsInRadius(smoothPos, ballRadius + 1, overlapParams)

		for _, part in nearbyParts do
			local objectToCollect = part
			local parent = part.Parent

			if parent and parent:IsA("Model") and parent.Parent ~= nil then
				if not Players:GetPlayerFromCharacter(parent) then
					objectToCollect = parent
				end
			end

			if not isCollectible(objectToCollect) then continue end

			local objectSize = getObjectSize(objectToCollect)
			if objectSize <= ballSize * MIN_SIZE_RATIO then
				collectObject(ball, objectToCollect)
			end
		end
	end
end)

-- Player events
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		task.wait(0.5)
		createBall(player, character)
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	local data = playerData[player]
	if data and data.ball then
		data.ball:Destroy()
	end
	playerData[player] = nil
end)

-- Handle existing players
for _, player in Players:GetPlayers() do
	if player.Character then
		task.spawn(function()
			createBall(player, player.Character)
		end)
	end
end

print("[Katamari] Loaded!")
