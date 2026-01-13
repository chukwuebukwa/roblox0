--[[
	LeftMenu - Vertical stack of power buttons on the left side
	Contains: Fly, Speed, Grapple, Gravity
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local PowerButton = require(script.Parent.PowerButton)

-- Button configurations
local BUTTONS = {
	{
		id = "fly",
		text = "Fly!",
		icon = "🪁",
		backgroundColor = Color3.fromRGB(255, 255, 255), -- Base (gradient overlays)
		gradient = "rainbow",
		badge = "OP!",
		badgeColor = Color3.fromRGB(50, 205, 50),
	},
	{
		id = "speed",
		text = "Speed!",
		icon = "🌀",
		backgroundColor = Color3.fromRGB(220, 60, 60), -- Red
	},
	{
		id = "grapple",
		text = "Grapple!",
		icon = "🏹",
		backgroundColor = Color3.fromRGB(180, 180, 190), -- Gray
	},
	{
		id = "gravity",
		text = "Gravity!",
		icon = "🌀",
		backgroundColor = Color3.fromRGB(70, 130, 200), -- Blue
		badge = "BEST!",
		badgeColor = Color3.fromRGB(50, 205, 50),
	},
	{
		id = "spinWheel",
		text = "Spin!",
		icon = "🎰",
		backgroundColor = Color3.fromRGB(255, 180, 0), -- Gold
		gradient = "gold",
		badge = "FREE",
		badgeColor = Color3.fromRGB(50, 200, 255),
	},
}

export type Props = {
	onButtonClick: ((buttonId: string) -> ())?,
}

local function LeftMenu(props: Props)
	local children: { [string]: any } = {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
		}),
	}

	for i, buttonConfig in ipairs(BUTTONS) do
		children[buttonConfig.id] = React.createElement(PowerButton, {
			text = buttonConfig.text,
			icon = buttonConfig.icon,
			backgroundColor = buttonConfig.backgroundColor,
			gradient = buttonConfig.gradient,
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
		Size = UDim2.new(0, 180, 0, 310),
		Position = UDim2.new(0, 20, 0.5, -155),
		BackgroundTransparency = 1,
	}, children)
end

return LeftMenu
