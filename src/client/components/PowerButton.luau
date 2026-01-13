--[[
	PowerButton - Reusable button component for power-ups/abilities

	Props:
		text: string - Button label
		icon: string - Emoji/icon to display
		backgroundColor: Color3 - Main button color (used if no gradient)
		gradient: GradientConfig? - Optional gradient colors
		badge: string? - Optional badge text (e.g., "OP!", "BEST!")
		badgeColor: Color3? - Badge background color
		onClick: (() -> ())? - Click handler
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

-- Preset gradients for easy use
local GRADIENTS = {
	rainbow = {
		colors = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 100, 100)),    -- Red
			ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 200, 100)),  -- Orange/Yellow
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(100, 255, 100)),  -- Green
			ColorSequenceKeypoint.new(0.6, Color3.fromRGB(100, 200, 255)),  -- Cyan
			ColorSequenceKeypoint.new(0.8, Color3.fromRGB(200, 100, 255)),  -- Purple
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 100, 200)),    -- Pink
		}),
		rotation = 0,
	},
	fire = {
		colors = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 80, 0)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 180, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 220, 100)),
		}),
		rotation = -90,
	},
	ice = {
		colors = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 180, 255)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200, 230, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
		}),
		rotation = -90,
	},
	gold = {
		colors = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 180, 0)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 220, 100)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 180, 0)),
		}),
		rotation = 0,
	},
}

export type GradientConfig = {
	colors: ColorSequence,
	rotation: number?,
}

export type Props = {
	text: string,
	icon: string,
	backgroundColor: Color3,
	gradient: (GradientConfig | string)?, -- Can be config or preset name like "rainbow"
	badge: string?,
	badgeColor: Color3?,
	onClick: (() -> ())?,
}

local function PowerButton(props: Props)
	local isHovered, setIsHovered = React.useState(false)

	-- Resolve gradient (can be string preset or config table)
	local gradientConfig = nil
	if props.gradient then
		if type(props.gradient) == "string" then
			gradientConfig = GRADIENTS[props.gradient]
		else
			gradientConfig = props.gradient
		end
	end

	return React.createElement("TextButton", {
		Size = UDim2.new(0, 160, 0, 50),
		BackgroundColor3 = props.backgroundColor,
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
		-- Rounded corners
		Corner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, 14),
		}),

		-- Thicker stroke/border for cartoon look
		Stroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(20, 20, 20),
			Thickness = 4,
		}),

		-- Gradient (optional)
		Gradient = gradientConfig and React.createElement("UIGradient", {
			Color = gradientConfig.colors,
			Rotation = gradientConfig.rotation or 0,
		}),

		-- Scale effect on hover
		Scale = React.createElement("UIScale", {
			Scale = isHovered and 1.05 or 1,
		}),

		-- Icon
		Icon = React.createElement("TextLabel", {
			Size = UDim2.new(0, 40, 0, 40),
			Position = UDim2.new(0, 8, 0.5, -20),
			BackgroundTransparency = 1,
			Text = props.icon,
			TextSize = 28,
		}),

		-- Main text - FredokaOne for cartoon/bubbly look
		Label = React.createElement("TextLabel", {
			Size = UDim2.new(1, -60, 1, 0),
			Position = UDim2.new(0, 50, 0, 0),
			BackgroundTransparency = 1,
			Text = props.text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 26,
			Font = Enum.Font.FredokaOne,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextStrokeTransparency = 0, -- Full black outline
		}),

		-- Badge (optional) - also cartoon style
		Badge = props.badge and React.createElement("TextLabel", {
			Size = UDim2.new(0, 55, 0, 24),
			Position = UDim2.new(1, -5, 0, -10),
			AnchorPoint = Vector2.new(1, 0),
			BackgroundColor3 = props.badgeColor or Color3.fromRGB(50, 205, 50),
			Text = props.badge,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 16,
			Font = Enum.Font.FredokaOne,
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextStrokeTransparency = 0,
			Rotation = 10, -- Slight tilt like in reference
		}, {
			Corner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, 6),
			}),
			Stroke = React.createElement("UIStroke", {
				Color = Color3.fromRGB(20, 20, 20),
				Thickness = 2,
			}),
		}),
	})
end

return PowerButton
