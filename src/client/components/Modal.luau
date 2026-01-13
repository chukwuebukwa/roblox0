--[[
	Modal - Reusable popup/modal component with dark overlay

	Props:
		visible: boolean - Whether modal is shown
		onClose: (() -> ())? - Called when clicking overlay or close button
		title: string? - Optional title at top
		children: React.Node - Content to display
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

export type Props = {
	visible: boolean,
	onClose: (() -> ())?,
	title: string?,
	children: any?,
}

local function Modal(props: Props)
	if not props.visible then
		return nil
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		ZIndex = 100,
	}, {
		-- Click overlay to close
		CloseButton = React.createElement("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 100,
			[React.Event.Activated] = props.onClose,
		}),

		-- Content container (centered)
		Container = React.createElement("Frame", {
			Size = UDim2.new(0, 400, 0, 500),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(40, 40, 50),
			BorderSizePixel = 0,
			ZIndex = 101,
		}, {
			Corner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, 16),
			}),
			Stroke = React.createElement("UIStroke", {
				Color = Color3.fromRGB(20, 20, 20),
				Thickness = 4,
			}),

			-- Title bar
			Title = props.title and React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 50),
				Position = UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = 1,
				Text = props.title,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 28,
				Font = Enum.Font.FredokaOne,
				TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
				TextStrokeTransparency = 0,
				ZIndex = 102,
			}),

			-- Close X button
			CloseX = React.createElement("TextButton", {
				Size = UDim2.new(0, 40, 0, 40),
				Position = UDim2.new(1, -10, 0, 10),
				AnchorPoint = Vector2.new(1, 0),
				BackgroundColor3 = Color3.fromRGB(200, 60, 60),
				Text = "X",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 24,
				Font = Enum.Font.FredokaOne,
				ZIndex = 103,
				[React.Event.Activated] = props.onClose,
			}, {
				Corner = React.createElement("UICorner", {
					CornerRadius = UDim.new(0, 8),
				}),
			}),

			-- Content area
			Content = React.createElement("Frame", {
				Size = UDim2.new(1, -20, 1, -70),
				Position = UDim2.new(0, 10, 0, 60),
				BackgroundTransparency = 1,
				ZIndex = 102,
			}, props.children),
		}),
	})
end

return Modal
