--[[
	SpinWheel - Card/box layout style (reliable approach)
	Prize cards arranged in a circle around the wheel
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

export type Prize = {
	id: string,
	name: string,
	color: Color3,
	icon: string,
}

local PRIZES: { Prize } = {
	{ id = "coins100", name = "100", color = Color3.fromRGB(255, 215, 0), icon = "🪙" },
	{ id = "speed", name = "Speed", color = Color3.fromRGB(220, 60, 60), icon = "⚡" },
	{ id = "coins500", name = "500", color = Color3.fromRGB(100, 200, 100), icon = "💰" },
	{ id = "fly", name = "Fly", color = Color3.fromRGB(150, 100, 255), icon = "🪁" },
	{ id = "coins1000", name = "1000", color = Color3.fromRGB(100, 180, 255), icon = "💎" },
	{ id = "grapple", name = "Grapple", color = Color3.fromRGB(255, 150, 50), icon = "🪝" },
	{ id = "jackpot", name = "JACKPOT", color = Color3.fromRGB(255, 50, 150), icon = "🎉" },
	{ id = "mystery", name = "Mystery", color = Color3.fromRGB(180, 100, 255), icon = "🎁" },
}

local SEGMENT_COUNT = #PRIZES
local SEGMENT_ANGLE = 360 / SEGMENT_COUNT -- 45 degrees

export type Props = {
	onSpinComplete: ((prize: Prize) -> ())?,
}

local function SpinWheel(props: Props)
	local wheelRotation, setWheelRotation = React.useState(0)
	local isSpinning, setIsSpinning = React.useState(false)
	local wonPrize, setWonPrize = React.useState(nil :: Prize?)

	local function spin()
		if isSpinning then return end
		setIsSpinning(true)
		setWonPrize(nil)

		local prizeIndex = math.random(1, SEGMENT_COUNT)
		local prize = PRIZES[prizeIndex]

		local fullSpins = math.random(4, 6) * 360
		local prizeAngle = (prizeIndex - 1) * SEGMENT_ANGLE + SEGMENT_ANGLE / 2
		local finalRotation = wheelRotation + fullSpins + (360 - prizeAngle)

		local startRotation = wheelRotation
		local startTime = tick()

		task.spawn(function()
			while true do
				local elapsed = tick() - startTime
				local progress = math.min(elapsed / 4, 1)
				local eased = 1 - math.pow(1 - progress, 3)
				setWheelRotation(startRotation + (finalRotation - startRotation) * eased)
				if progress >= 1 then break end
				task.wait()
			end
			setIsSpinning(false)
			setWonPrize(prize)
			if props.onSpinComplete then props.onSpinComplete(prize) end
		end)
	end

	-- Build prize cards arranged in a circle
	local prizeCards: { [string]: any } = {}

	for i, prize in ipairs(PRIZES) do
		local angle = (i - 1) * SEGMENT_ANGLE
		local angleRad = math.rad(angle - 90) -- -90 to start from top

		-- Position cards in a circle (radius ~100 from center)
		local radius = 100
		local x = math.cos(angleRad) * radius
		local y = math.sin(angleRad) * radius

		prizeCards["prize" .. i] = React.createElement("Frame", {
			Size = UDim2.new(0, 55, 0, 55),
			Position = UDim2.new(0.5, x, 0.5, y),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = prize.color,
			Rotation = angle, -- Rotate card to face outward
			BorderSizePixel = 0,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			Stroke = React.createElement("UIStroke", {
				Color = Color3.fromRGB(20, 20, 20),
				Thickness = 3
			}),
			Icon = React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 28),
				Position = UDim2.new(0, 0, 0, 2),
				BackgroundTransparency = 1,
				Text = prize.icon,
				TextSize = 22,
			}),
			Label = React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 20),
				Position = UDim2.new(0, 0, 1, -22),
				BackgroundTransparency = 1,
				Text = prize.name,
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 11,
				Font = Enum.Font.FredokaOne,
				TextStrokeColor3 = Color3.new(0, 0, 0),
				TextStrokeTransparency = 0,
			}),
		})
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		-- The spinning wheel container
		WheelContainer = React.createElement("Frame", {
			Size = UDim2.new(0, 280, 0, 280),
			Position = UDim2.new(0.5, 0, 0, 140),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Rotation = wheelRotation,
		}, {
			-- Center circle background
			CenterBg = React.createElement("Frame", {
				Size = UDim2.new(0, 120, 0, 120),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(50, 50, 60),
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
				Stroke = React.createElement("UIStroke", {
					Color = Color3.fromRGB(20, 20, 20),
					Thickness = 4
				}),
			}),

			-- Center hub
			Hub = React.createElement("Frame", {
				Size = UDim2.new(0, 50, 0, 50),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 200, 50),
				ZIndex = 10,
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
				Stroke = React.createElement("UIStroke", {
					Color = Color3.fromRGB(20, 20, 20),
					Thickness = 3
				}),
				Icon = React.createElement("TextLabel", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					Text = "🎰",
					TextSize = 24,
					ZIndex = 11,
				}),
			}),

			-- Prize cards (added to wheel so they spin)
			Cards = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, prizeCards),
		}),

		-- Pointer (stationary - doesn't spin)
		Pointer = React.createElement("Frame", {
			Size = UDim2.new(0, 30, 0, 40),
			Position = UDim2.new(0.5, 0, 0, 10),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 70, 70),
			ZIndex = 50,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
			Stroke = React.createElement("UIStroke", {
				Color = Color3.fromRGB(20, 20, 20),
				Thickness = 3
			}),
			Arrow = React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "▼",
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 18,
				ZIndex = 51,
			}),
		}),

		-- Spin button
		SpinBtn = React.createElement("TextButton", {
			Size = UDim2.new(0, 170, 0, 50),
			Position = UDim2.new(0.5, 0, 1, -70),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = isSpinning and Color3.fromRGB(100, 100, 100) or Color3.fromRGB(50, 200, 50),
			Text = isSpinning and "Spinning..." or "🎰 SPIN!",
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 24,
			Font = Enum.Font.FredokaOne,
			AutoButtonColor = not isSpinning,
			[React.Event.Activated] = spin,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 12) }),
			Stroke = React.createElement("UIStroke", {
				Color = Color3.fromRGB(20, 20, 20),
				Thickness = 4
			}),
		}),

		-- Result display
		Result = wonPrize and React.createElement("Frame", {
			Size = UDim2.new(0, 190, 0, 42),
			Position = UDim2.new(0.5, 0, 1, -20),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = wonPrize.color,
			ZIndex = 50,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 10) }),
			Stroke = React.createElement("UIStroke", {
				Color = Color3.fromRGB(20, 20, 20),
				Thickness = 3
			}),
			Label = React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "Won: " .. wonPrize.icon .. " " .. wonPrize.name .. "!",
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 16,
				Font = Enum.Font.FredokaOne,
				TextStrokeColor3 = Color3.new(0, 0, 0),
				TextStrokeTransparency = 0,
			}),
		}),
	})
end

return SpinWheel
