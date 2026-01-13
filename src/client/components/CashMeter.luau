--[[
	CashMeter - Big cash display at the top of the screen
	Cartoon style with bubbly text
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

export type Props = {
	cash: number,
}

-- Format number with commas: 1234567 -> "1,234,567"
local function formatCash(amount: number): string
	local formatted = tostring(math.floor(amount))
	local result = ""
	local count = 0

	for i = #formatted, 1, -1 do
		count = count + 1
		result = formatted:sub(i, i) .. result
		if count % 3 == 0 and i > 1 then
			result = "," .. result
		end
	end

	return result
end

local function CashMeter(props: Props)
	-- Main container - positioned slightly above screen so top corners are hidden
	return React.createElement("Frame", {
		Size = UDim2.new(0, 320, 0, 75),
		Position = UDim2.new(0.5, 0, 0, -15),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ClipsDescendants = false,
	}, {
		-- Rounded corners (top hidden off-screen, only bottom shows rounded)
		Corner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, 20),
		}),

		-- Green to white gradient
		Gradient = React.createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 220, 80)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(140, 240, 140)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
			}),
			Rotation = 90,
		}),

		-- Border stroke
		Stroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(40, 40, 40),
			Thickness = 4,
		}),

		-- Content container (offset down to account for hidden top)
		Content = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 60),
			Position = UDim2.new(0, 0, 1, -60),
			BackgroundTransparency = 1,
		}, {
			-- Cash icon $ with cartoon style
			Icon = React.createElement("TextLabel", {
				Size = UDim2.new(0, 60, 1, 0),
				Position = UDim2.new(0, 15, 0, 0),
				BackgroundTransparency = 1,
				Text = "$",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 48,
				Font = Enum.Font.FredokaOne,
				TextXAlignment = Enum.TextXAlignment.Center,
			}, {
				-- Black cartoon border on $
				TextStroke = React.createElement("UIStroke", {
					Color = Color3.fromRGB(30, 30, 30),
					Thickness = 3,
				}),
			}),

			-- Cash amount with cartoon style
			Amount = React.createElement("TextLabel", {
				Size = UDim2.new(1, -85, 1, 0),
				Position = UDim2.new(0, 70, 0, 0),
				BackgroundTransparency = 1,
				Text = formatCash(props.cash),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 44,
				Font = Enum.Font.FredokaOne,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
			}, {
				-- Black cartoon border on amount
				TextStroke = React.createElement("UIStroke", {
					Color = Color3.fromRGB(30, 30, 30),
					Thickness = 3,
				}),
			}),
		}),
	})
end

return CashMeter
