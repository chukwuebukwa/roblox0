--[[
	ItemsHotbar - Bottom inventory bar with item slots and boost button
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

-- Item slot configuration
export type ItemSlot = {
	id: string,
	icon: string,
	slotNumber: number,
}

local DEFAULT_SLOTS: { ItemSlot } = {
	{ id = "item1", icon = "🎨", slotNumber = 1 },
	{ id = "item2", icon = "🌀", slotNumber = 2 },
	{ id = "item3", icon = "🌀", slotNumber = 3 },
	{ id = "item4", icon = "🏹", slotNumber = 4 },
}

export type Props = {
	items: { ItemSlot }?,
	selectedSlot: number?,
	onSlotClick: ((slotNumber: number) -> ())?,
	onBoostClick: (() -> ())?,
}

local function ItemSlotButton(props: {
	item: ItemSlot,
	isSelected: boolean,
	onClick: (() -> ())?,
})
	local isHovered, setIsHovered = React.useState(false)

	return React.createElement("TextButton", {
		Size = UDim2.new(0, 60, 0, 60),
		BackgroundColor3 = props.isSelected
			and Color3.fromRGB(100, 100, 110)
			or Color3.fromRGB(70, 70, 80),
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
			CornerRadius = UDim.new(0, 12),
		}),
		Stroke = React.createElement("UIStroke", {
			Color = props.isSelected
				and Color3.fromRGB(255, 255, 255)
				or Color3.fromRGB(20, 20, 20),
			Thickness = props.isSelected and 4 or 3,
		}),
		Scale = React.createElement("UIScale", {
			Scale = isHovered and 1.08 or 1,
		}),

		-- Slot number badge
		SlotNumber = React.createElement("TextLabel", {
			Size = UDim2.new(0, 20, 0, 20),
			Position = UDim2.new(0, 2, 0, 2),
			BackgroundColor3 = Color3.fromRGB(40, 40, 40),
			Text = tostring(props.item.slotNumber),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 14,
			Font = Enum.Font.FredokaOne,
			TextStrokeTransparency = 0,
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
		}, {
			Corner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, 5),
			}),
			Stroke = React.createElement("UIStroke", {
				Color = Color3.fromRGB(20, 20, 20),
				Thickness = 2,
			}),
		}),

		-- Item icon
		Icon = React.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 5),
			BackgroundTransparency = 1,
			Text = props.item.icon,
			TextSize = 28,
		}),
	})
end

local function BoostButton(props: { onClick: (() -> ())? })
	local isHovered, setIsHovered = React.useState(false)

	return React.createElement("TextButton", {
		Size = UDim2.new(0, 60, 0, 60),
		BackgroundColor3 = Color3.fromRGB(230, 170, 50), -- Gold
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
			CornerRadius = UDim.new(0, 12),
		}),
		Stroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(20, 20, 20),
			Thickness = 3,
		}),
		Scale = React.createElement("UIScale", {
			Scale = isHovered and 1.08 or 1,
		}),

		-- Icon
		Icon = React.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 0, 35),
			Position = UDim2.new(0, 0, 0, 5),
			BackgroundTransparency = 1,
			Text = "🤖",
			TextSize = 24,
		}),

		-- Label
		Label = React.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 0, 18),
			Position = UDim2.new(0, 0, 1, -20),
			BackgroundTransparency = 1,
			Text = "Boost?",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 12,
			Font = Enum.Font.FredokaOne,
			TextStrokeTransparency = 0,
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
		}),
	})
end

local function ItemsHotbar(props: Props)
	local items = props.items or DEFAULT_SLOTS
	local selectedSlot = props.selectedSlot or 1

	local children: { [string]: any } = {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
	}

	-- Add item slots
	for i, item in ipairs(items) do
		children[item.id] = React.createElement(ItemSlotButton, {
			item = item,
			isSelected = selectedSlot == item.slotNumber,
			onClick = function()
				if props.onSlotClick then
					props.onSlotClick(item.slotNumber)
				end
			end,
		})
	end

	return React.createElement("Frame", {
		Size = UDim2.new(0, 350, 0, 80),
		Position = UDim2.new(0.5, 0, 1, -20),
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
	}, {
		-- Main hotbar container
		Slots = React.createElement("Frame", {
			Size = UDim2.new(0, 280, 0, 70),
			Position = UDim2.new(0, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
		}, children),

		-- Boost button (right side)
		Boost = React.createElement("Frame", {
			Size = UDim2.new(0, 60, 0, 60),
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
		}, {
			Button = React.createElement(BoostButton, {
				onClick = props.onBoostClick,
			}),
		}),
	})
end

return ItemsHotbar
