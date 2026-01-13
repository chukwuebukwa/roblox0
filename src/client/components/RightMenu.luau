--[[
	RightMenu - Right side UI elements
	Contains: Free Item timer, Gears button
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

export type Props = {
	onFreeItemClick: (() -> ())?,
	onGearsClick: (() -> ())?,
}

local function FreeItemButton(props: { timeRemaining: number, onClick: (() -> ())? })
	local isHovered, setIsHovered = React.useState(false)

	return React.createElement("TextButton", {
		Size = UDim2.new(0, 100, 0, 100),
		BackgroundColor3 = Color3.fromRGB(230, 170, 50), -- Gold/orange
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		[React.Event.Activated] = props.onClick,
		[React.Event.MouseEnter] = function()
			setIsHovered(true)
		end,
		[React.Event.MouseLeave] = function()
			setIsHovered(false)
		end,
	}, {
		Corner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, 14),
		}),
		Stroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(20, 20, 20),
			Thickness = 4,
		}),
		Scale = React.createElement("UIScale", {
			Scale = isHovered and 1.05 or 1,
		}),

		-- Star icon
		Icon = React.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 0, 50),
			Position = UDim2.new(0, 0, 0, 5),
			BackgroundTransparency = 1,
			Text = "⭐",
			TextSize = 36,
		}),

		-- "Free Item!" text
		Label = React.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 0, 20),
			Position = UDim2.new(0, 0, 0, 45),
			BackgroundTransparency = 1,
			Text = "Free Item!",
			TextColor3 = Color3.fromRGB(50, 220, 50),
			TextSize = 15,
			Font = Enum.Font.FredokaOne,
			TextStrokeTransparency = 0,
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
		}),

		-- Timer
		Timer = React.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 0, 25),
			Position = UDim2.new(0, 0, 1, -30),
			BackgroundTransparency = 1,
			Text = string.format("(%ds)", props.timeRemaining),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 20,
			Font = Enum.Font.FredokaOne,
			TextStrokeTransparency = 0,
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
		}),
	})
end

local function GearsButton(props: { onClick: (() -> ())? })
	local isHovered, setIsHovered = React.useState(false)

	return React.createElement("TextButton", {
		Size = UDim2.new(0, 80, 0, 80),
		BackgroundColor3 = Color3.fromRGB(230, 170, 50), -- Gold/orange
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		[React.Event.Activated] = props.onClick,
		[React.Event.MouseEnter] = function()
			setIsHovered(true)
		end,
		[React.Event.MouseLeave] = function()
			setIsHovered(false)
		end,
	}, {
		Corner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, 14),
		}),
		Stroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(20, 20, 20),
			Thickness = 4,
		}),
		Scale = React.createElement("UIScale", {
			Scale = isHovered and 1.05 or 1,
		}),

		-- Gear icon
		Icon = React.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 0, 45),
			Position = UDim2.new(0, 0, 0, 5),
			BackgroundTransparency = 1,
			Text = "🌀",
			TextSize = 32,
		}),

		-- Label
		Label = React.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 0, 20),
			Position = UDim2.new(0, 0, 1, -25),
			BackgroundTransparency = 1,
			Text = "Gears",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 16,
			Font = Enum.Font.FredokaOne,
			TextStrokeTransparency = 0,
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
		}),
	})
end

local function RightMenu(props: Props)
	-- Timer state (starts at 508 as shown in screenshot)
	local timeRemaining, setTimeRemaining = React.useState(508)

	-- Countdown effect
	React.useEffect(function()
		local running = true
		task.spawn(function()
			while running and timeRemaining > 0 do
				task.wait(1)
				if running then
					setTimeRemaining(function(prev)
						return math.max(0, prev - 1)
					end)
				end
			end
		end)
		return function()
			running = false
		end
	end, {})

	return React.createElement("Frame", {
		Size = UDim2.new(0, 120, 0, 220),
		Position = UDim2.new(1, -20, 0, 80),
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
	}, {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 15),
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
		}),

		FreeItem = React.createElement(FreeItemButton, {
			timeRemaining = timeRemaining,
			onClick = props.onFreeItemClick,
		}),

		Gears = React.createElement(GearsButton, {
			onClick = props.onGearsClick,
		}),
	})
end

return RightMenu
