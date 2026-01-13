--[[
	App - Main application component that composes all UI elements
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local LeftMenu = require(script.Parent.LeftMenu)
local RightMenu = require(script.Parent.RightMenu)
local BottomButtons = require(script.Parent.BottomButtons)
local ItemsHotbar = require(script.Parent.ItemsHotbar)
local Modal = require(script.Parent.Modal)
local SpinWheel = require(script.Parent.SpinWheel)

local function App()
	-- Selected hotbar slot state
	local selectedSlot, setSelectedSlot = React.useState(1)

	-- Modal states
	local showSpinWheel, setShowSpinWheel = React.useState(false)

	-- Handle button clicks - wire up your game logic here
	local function handleLeftMenuClick(buttonId: string)
		print("Left menu clicked:", buttonId)

		if buttonId == "spinWheel" then
			setShowSpinWheel(true)
		end
	end

	local function handleBottomButtonClick(buttonId: string)
		print("Bottom button clicked:", buttonId)
	end

	local function handleFreeItemClick()
		print("Free item clicked!")
	end

	local function handleGearsClick()
		print("Gears clicked!")
	end

	local function handleSlotClick(slotNumber: number)
		print("Slot selected:", slotNumber)
		setSelectedSlot(slotNumber)
	end

	local function handleBoostClick()
		print("Boost clicked!")
	end

	local function handleSpinComplete(prize)
		print("Won prize:", prize.name)
		-- TODO: Actually give the player the prize via server
	end

	return React.createElement("ScreenGui", {
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, {
		LeftMenu = React.createElement(LeftMenu, {
			onButtonClick = handleLeftMenuClick,
		}),

		RightMenu = React.createElement(RightMenu, {
			onFreeItemClick = handleFreeItemClick,
			onGearsClick = handleGearsClick,
		}),

		BottomButtons = React.createElement(BottomButtons, {
			onButtonClick = handleBottomButtonClick,
		}),

		ItemsHotbar = React.createElement(ItemsHotbar, {
			selectedSlot = selectedSlot,
			onSlotClick = handleSlotClick,
			onBoostClick = handleBoostClick,
		}),

		-- Spin Wheel Modal
		SpinWheelModal = React.createElement(Modal, {
			visible = showSpinWheel,
			title = "🎰 Lucky Spin!",
			onClose = function()
				setShowSpinWheel(false)
			end,
		}, {
			Wheel = React.createElement(SpinWheel, {
				onSpinComplete = handleSpinComplete,
			}),
		}),
	})
end

return App
