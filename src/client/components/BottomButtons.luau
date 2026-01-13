--[[
	BottomButtons - Horizontal row of power buttons at the bottom center
	Contains: Auto Climb, x2 Speed Boost
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local PowerButton = require(script.Parent.PowerButton)

-- Button configurations
local BUTTONS = {
	{
		id = "autoClimb",
		text = "Auto\nClimb!",
		icon = "🧗",
		backgroundColor = Color3.fromRGB(80, 180, 80), -- Green
		badge = "WOW!",
		badgeColor = Color3.fromRGB(255, 200, 50), -- Yellow/gold
	},
	{
		id = "speedBoost",
		text = "x2 Speed\nBoost",
		icon = "🌀",
		backgroundColor = Color3.fromRGB(180, 50, 50), -- Dark red
	},
}

export type Props = {
	onButtonClick: ((buttonId: string) -> ())?,
}

local function BottomButtons(props: Props)
	local children: { [string]: any } = {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 12),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
	}

	for i, buttonConfig in ipairs(BUTTONS) do
		children[buttonConfig.id] = React.createElement(PowerButton, {
			text = buttonConfig.text,
			icon = buttonConfig.icon,
			backgroundColor = buttonConfig.backgroundColor,
			badge = buttonConfig.badge,
			badgeColor = buttonConfig.badgeColor,
			onClick = function()
				if props.onButtonClick then
					props.onButtonClick(buttonConfig.id)
				end
			end,
		})
	end

	return React.createElement("Frame", {
		Size = UDim2.new(0, 400, 0, 70),
		Position = UDim2.new(0.5, 0, 1, -120),
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
	}, children)
end

return BottomButtons
