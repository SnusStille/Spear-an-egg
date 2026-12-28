local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local LiveEventConfig = require(Shared:WaitForChild("LiveEventConfig"))
local UIKit = require(Shared:WaitForChild("UIKit"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local success, result = pcall(function() return require(Shared:WaitForChild("UIFeedback")) end)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local OwnerShow = require(Shared:WaitForChild("OwnerShow"))
local success2, result2 = pcall(function()
	return require(script.Parent:WaitForChild("ThrowModules"):WaitForChild("LiveEventVisuals", 5))
end)
if not success2 then result2 = nil end

local fromRGB = Color3.fromRGB
local _ = fromRGB(255, 205, 60)
local function sfx(sound, p)
	if success then pcall(function() result.Play(sound, p) end) end
end
local function fmtTime(seconds): string
	seconds = math.max(0, math.floor(seconds))
	local hours, minutes, seconds2 = seconds // 3600, seconds % 3600 // 60, seconds % 60
	if hours > 0 then
		return string.format("%d:%02d:%02d", hours, minutes, seconds2)
	end
	return string.format("%02d:%02d", minutes, seconds2)
end

local function clockOf(seconds)
	return if seconds >= 1 then fmtTime(seconds) else ""
end
local function isTouch()
	if game:GetService("RunService"):IsStudio() and LocalPlayer:GetAttribute("DebugTouchLayout") == true then
		return true
	end
	return UserInputService.TouchEnabled and not UserInputService.MouseEnabled
end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local liveEventHUD = Instance.new("ScreenGui")
liveEventHUD.Name = "LiveEventHUD"
liveEventHUD.ResetOnSpawn = false
liveEventHUD.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
liveEventHUD.DisplayOrder = 6
liveEventHUD.Parent = PlayerGui

local topText = Instance.new("Frame")
topText.Name = "TopText"
topText.BackgroundTransparency = 1
topText.AnchorPoint = Vector2.new(0.5, 0)
topText.Position = UDim2.new(0.5, 0, 0, 52)
topText.Size = UDim2.new(0.9, 0, 0, 200)
topText.Parent = liveEventHUD
local uiListLayout = Instance.new("UIListLayout")
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
uiListLayout.Padding = UDim.new(0, 2)
uiListLayout.Parent = topText
local uiScale = Instance.new("UIScale")
uiScale.Parent = topText
local layoutOrder = 0
local function floatLine(text: string, p: number, duration: number)
	layoutOrder += 1

	local labels = {}
	for _, label in ipairs(topText:GetChildren()) do
		if label:IsA("TextLabel") then table.insert(labels, label) end
	end
	table.sort(labels, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
	while #labels >= 3 do
		table.remove(labels, 1):Destroy()
	end
	local instance = UIKit.Label(topText, "", p, {
		Name = "Line",
		RichText = true,
		Text = text,
		Size = UDim2.new(1, 0, 0, p + 10),
		TextWrapped = true,
		LayoutOrder = layoutOrder,
		TextTransparency = 1,
	})
	local uiStroke = instance:FindFirstChildOfClass("UIStroke")
	if uiStroke then uiStroke.Transparency = 1 end
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0.75
	uiScale.Parent = instance
	TweenService:Create(uiScale, TweenInfo.new(0.22, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	TweenService:Create(instance, TweenInfo.new(0.15), { TextTransparency = 0 }):Play()
	if uiStroke then
		TweenService:Create(uiStroke, TweenInfo.new(0.15), { Transparency = 0 }):Play()
	end
	task.delay(duration, function()
		if not instance.Parent then return end
		TweenService:Create(instance, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
		if uiStroke then
			TweenService:Create(uiStroke, TweenInfo.new(0.35), { Transparency = 1 }):Play()
		end
		task.wait(0.4)
		instance:Destroy()
	end)
	return instance
end
local function esc(text: string): string
	return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local bottomRightStack = Instance.new("Frame")
bottomRightStack.Name = "BottomRightStack"
bottomRightStack.BackgroundTransparency = 1
bottomRightStack.AnchorPoint = Vector2.new(1, 1)
bottomRightStack.Size = UDim2.fromOffset(0, 0)
bottomRightStack.AutomaticSize = Enum.AutomaticSize.XY
bottomRightStack.Parent = liveEventHUD

local function inThrow(): boolean
	local throwMode = LocalPlayer:GetAttribute("ThrowMode")
	return LocalPlayer:GetAttribute("IsThrowing") == true
		or LocalPlayer:GetAttribute("InThrowCinematic") == true
		or type(throwMode) == "string" and throwMode ~= "idle"
end
local function sync()
	bottomRightStack.Visible = not inThrow()
end
for _, attributeName in ipairs({ "IsThrowing", "InThrowCinematic", "ThrowMode" }) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(sync)
end
sync()

local uiListLayout2 = Instance.new("UIListLayout")
uiListLayout2.FillDirection = Enum.FillDirection.Vertical
uiListLayout2.HorizontalAlignment = Enum.HorizontalAlignment.Right
uiListLayout2.VerticalAlignment = Enum.VerticalAlignment.Bottom
uiListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout2.Padding = UDim.new(0, 4)
uiListLayout2.Parent = bottomRightStack
local eventIcons = Instance.new("Frame")
eventIcons.Name = "EventIcons"
eventIcons.BackgroundTransparency = 1
eventIcons.Size = UDim2.fromOffset(0, 128)
eventIcons.AutomaticSize = Enum.AutomaticSize.X
eventIcons.LayoutOrder = 1
eventIcons.Visible = false
eventIcons.Parent = bottomRightStack
local uiListLayout3 = Instance.new("UIListLayout")
uiListLayout3.FillDirection = Enum.FillDirection.Horizontal
uiListLayout3.HorizontalAlignment = Enum.HorizontalAlignment.Right
uiListLayout3.VerticalAlignment = Enum.VerticalAlignment.Bottom
uiListLayout3.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout3.Padding = UDim.new(0, 14)
uiListLayout3.Parent = eventIcons
local uiScale2 = Instance.new("UIScale")
uiScale2.Parent = bottomRightStack
local currentScale = 1
local udim = UDim2.new(1, -16, 1, -14)

local function blockers()
	local holders = {}
	local quickInventory = PlayerGui:FindFirstChild("QuickInventory")
	local quickInventoryHolder = quickInventory
		and quickInventory:IsA("ScreenGui")
		and quickInventory.Enabled
		and quickInventory:FindFirstChild("Holder")
	if
		quickInventoryHolder
		and quickInventoryHolder:IsA("GuiObject")
		and quickInventoryHolder.Visible
		and isTouch()
	then
		table.insert(holders, quickInventoryHolder)
	end
	local levelHUD = PlayerGui:FindFirstChild("LevelHUD")
	local stopHolder = levelHUD
		and levelHUD:IsA("ScreenGui")
		and levelHUD.Enabled
		and (levelHUD:FindFirstChild("StopHolder") or levelHUD:FindFirstChild("Holder"))
	if
		stopHolder
		and stopHolder:IsA("GuiObject")
		and stopHolder.Visible
		and (not stopHolder:IsA("CanvasGroup") or stopHolder.GroupTransparency < 0.95)
	then
		table.insert(holders, stopHolder)
	end
	return holders
end

local position
local currentPosition
local function jumpButton()
	local touchGui = PlayerGui:FindFirstChild("TouchGui")
	local touchGuiJumpButton = touchGui
		and touchGui:IsA("ScreenGui")
		and touchGui.Enabled
		and touchGui:FindFirstChild("JumpButton", true)
	if
		touchGuiJumpButton
		and touchGuiJumpButton:IsA("GuiObject")
		and touchGuiJumpButton.Visible
		and touchGuiJumpButton.AbsoluteSize.X > 0
	then
		return touchGuiJumpButton
	end
	return nil
end
local function raiseJump(p: number, maxValue: number?)
	local jumpButton2 = jumpButton()
	if not jumpButton2 then return end
	if currentPosition == nil or jumpButton2.Position ~= currentPosition then
		position = jumpButton2.Position
	end
	local position2 = position
		- UDim2.fromOffset(math.max(0, math.floor((maxValue or 0) + 0.5)), math.max(0, math.floor(p + 0.5)))
	if jumpButton2.Position ~= position2 then jumpButton2.Position = position2 end
	currentPosition = position2
end

local lastMaxY = 0
local function avoid()
	local scale = uiScale2.Scale
	if bottomRightStack.AbsoluteSize.X < 2 or scale <= 0 or not bottomRightStack.Visible then
		if isTouch() then
			raiseJump(0)
		end

		return
	end
	local x = bottomRightStack.AbsolutePosition.X + bottomRightStack.AbsoluteSize.X
	local y = bottomRightStack.AbsolutePosition.Y + bottomRightStack.AbsoluteSize.Y + lastMaxY
	local product = bottomRightStack.AbsoluteSize.X / scale * currentScale
	local product2 = bottomRightStack.AbsoluteSize.Y / scale * currentScale
	local v, maxY = 1, 0

	local list = {}
	for _, guiObject in ipairs(blockers()) do
		table.insert(list, { guiObject.AbsolutePosition, guiObject.AbsolutePosition + guiObject.AbsoluteSize })
	end
	if not isTouch() then
		local quickInventory = PlayerGui:FindFirstChild("QuickInventory")
		local backpackWidth = quickInventory and quickInventory:GetAttribute("BackpackWidth")
		local backpackClearance = quickInventory and quickInventory:GetAttribute("BackpackClearance")
		local screenGui = bottomRightStack:FindFirstAncestorOfClass("ScreenGui")
		if type(backpackWidth) == "number" and type(backpackClearance) == "number" and screenGui then
			local x2 = screenGui.AbsolutePosition.X + screenGui.AbsoluteSize.X / 2
			local v2 = y + 14
			table.insert(list, {
				Vector2.new(x2 - backpackWidth / 2, v2 - backpackClearance + 8),
				Vector2.new(x2 + backpackWidth / 2, v2 - 8),
			})
		end
	end
	for _, item in ipairs(list) do
		local vector, vector_2 = item[1], item[2]
		local flag = y - product2 < vector_2.Y + 6 and y > vector.Y - 6
		if flag and x - product < vector_2.X + 12 and x > vector.X - 12 then
			local ratio = (x - (vector_2.X + 12)) / product
			if ratio >= 0.62 or isTouch() then
				v = math.min(v, if isTouch() then math.max(ratio, 0.7) else ratio)
			else
				maxY = math.max(maxY, math.ceil(y - vector.Y + 8))
			end
		end
	end
	if maxY > 0 then v = 1 end
	if isTouch() then
		local jumpButton2 = jumpButton()
		if jumpButton2 then
			local offsetDifference
			if currentPosition and position then
				offsetDifference = position.Y.Offset - currentPosition.Y.Offset
			else
				offsetDifference = 0
			end
			local y2 = jumpButton2.AbsolutePosition.Y + jumpButton2.AbsoluteSize.Y + offsetDifference
			local screenGui = bottomRightStack:FindFirstAncestorOfClass("ScreenGui")
			local y3 = screenGui.AbsoluteSize.Y
			local v2 = y3 * 0.15
			local difference = y - maxY - product2 * v
			local v3 = y2 - (difference - 6)
			if v3 > v2 then
				local v4 = y - maxY - (y2 - v2) - 6
				v = math.max(0.75, math.min(v, v4 / product2))
				local difference2 = y - maxY - product2 * v
				v3 = math.min(v2, y2 - (difference2 - 6))
			end
			v3 = math.min(v2, v3 * 0.55)

			local maxValue = 0
			local offsetDifference2
			if currentPosition and position then
				offsetDifference2 = position.X.Offset - currentPosition.X.Offset
			else
				offsetDifference2 = 0
			end
			local x2 = jumpButton2.AbsolutePosition.X + offsetDifference2
			local x3 = x2 + jumpButton2.AbsoluteSize.X
			local difference2 = y2 - math.max(0, v3)
			local y4 = difference2 - jumpButton2.AbsoluteSize.Y
			local mainHUD = PlayerGui:FindFirstChild("MainHUD")
			local rightRail = mainHUD and mainHUD:FindFirstChild("RightRail", true)
			if rightRail and v3 > 0 then
				for _, guiObject in ipairs(rightRail:GetChildren()) do
					if guiObject:IsA("GuiObject") and guiObject.Visible and guiObject.AbsoluteSize.X > 0 then
						local x4 = guiObject.AbsolutePosition.X
						local y5 = guiObject.AbsolutePosition.Y
						local x5 = x4 + guiObject.AbsoluteSize.X
						local y6 = y5 + guiObject.AbsoluteSize.Y
						if y4 < y6 + 4 and difference2 > y5 - 4 and x5 > x2 and x3 > x4 - 4 then
							maxValue = math.max(maxValue, x3 - x4 + 6)
						end
					end
				end
			end
			raiseJump(v3, maxValue)
		end
	end
	local scale2 = currentScale * v
	if math.abs(uiScale2.Scale - scale2) > 0.001 then uiScale2.Scale = scale2 end
	if maxY ~= lastMaxY then
		lastMaxY = maxY
		bottomRightStack.Position = udim - UDim2.fromOffset(0, lastMaxY)
	end
end
local function place()
	local currentCamera = workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	local scale = math.clamp(vector.Y / 820, 0.7, 1.1)
	currentScale = scale
	uiScale2.Scale = scale
	lastMaxY = 0
	uiScale.Scale = math.clamp(vector.X / 1100, 0.65, 1)

	local x = 10
	local mainHUD = PlayerGui:FindFirstChild("MainHUD")
	local rightRail = mainHUD and mainHUD:FindFirstChild("RightRail", true)
	if rightRail and rightRail:IsA("GuiObject") and rightRail.AbsoluteSize.X > 0 then
		x = math.floor(rightRail.AbsoluteSize.X + 14)
	end

	udim = if isTouch() then UDim2.new(1, -10, 1, -6) else UDim2.new(1, -16, 1, -14)
	bottomRightStack.Position = udim
	task.defer(avoid)
end
LocalPlayer:GetAttributeChangedSignal("DebugTouchLayout"):Connect(place)
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(place)
place()
task.spawn(function()
	local mainHUD = PlayerGui:WaitForChild("MainHUD", 30)
	local rightRail = mainHUD and mainHUD:FindFirstChild("RightRail", true)
	if rightRail and rightRail:IsA("GuiObject") then
		rightRail:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	end
	place()
end)

local byId = { CelestialNight = "🌌", SolarEclipse = "🕳️", AstralStorm = "☄️", DivineAwakening = "🌅" }

local function slot(name: string, layoutOrder: number, image: string?, text: string?)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(86, 128)
	frame.LayoutOrder = layoutOrder
	frame.Visible = false
	frame.Parent = eventIcons
	if image then
		local icon = Instance.new("ImageLabel")
		icon.Name = "Icon"
		icon.BackgroundTransparency = 1
		icon.Image = image
		icon.ScaleType = Enum.ScaleType.Fit
		icon.AnchorPoint = Vector2.new(0.5, 0)
		icon.Position = UDim2.new(0.5, 0, 0, 0)
		icon.Size = UDim2.fromOffset(72, 72)
		icon.Parent = frame
	else
		local icon = Instance.new("TextLabel")
		icon.Name = "Icon"
		icon.BackgroundTransparency = 1
		icon.Text = text or ""
		icon.TextScaled = true
		icon.AnchorPoint = Vector2.new(0.5, 0)
		icon.Position = UDim2.new(0.5, 0, 0, 0)
		icon.Size = UDim2.fromOffset(68, 68)
		icon.Parent = frame
	end

	local mult = UIKit.Label(frame, "", 22, {
		Name = "Mult",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 72),
		Size = UDim2.fromOffset(100, 26),
	})
	local time = UIKit.Label(frame, "", 20, {
		Name = "Time",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 98),
		Size = UDim2.fromOffset(100, 24),
	})
	return { frame = frame, mult = mult, time = time }
end
local slot2 = slot("Phase", 1, nil, "")

local byId2 = {
	CelestialNight = {
		{ "rbxassetid://112127736032554", fromRGB(60, 220, 190), 1.25 },
		{ "rbxassetid://74510864437337", fromRGB(214, 255, 244), 1 },
	},
	SolarEclipse = {
		{ "rbxassetid://95254481915242", fromRGB(150, 84, 255), 1.5, -30 },
		{ "rbxassetid://95254481915242", fromRGB(255, 150, 60), 1.2, -60 },
	},
	AstralStorm = {
		{ "rbxassetid://112127736032554", fromRGB(150, 84, 255), 1.3 },
		{ "rbxassetid://94725589269146", fromRGB(226, 200, 255), 1, 40 },
	},
	DivineAwakening = {
		{ "rbxassetid://109418379528414", fromRGB(255, 216, 120), 1.45 },
		{ "rbxassetid://74510864437337", fromRGB(255, 250, 224), 0.55 },
	},
}
local art = Instance.new("Frame")
art.Name = "Art"
art.BackgroundTransparency = 1
art.AnchorPoint = Vector2.new(0.5, 0.5)
art.Position = UDim2.new(0.5, 0, 0, 36)
art.Size = UDim2.fromOffset(64, 64)
art.Parent = slot2.frame
local lastId
local list = {}
local function phasePicture(id: string)
	if lastId == id then return end
	lastId = id
	art:ClearAllChildren()
	table.clear(list)
	for zIndex, v in ipairs(byId2[id] or {}) do
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = v[1]
		imageLabel.ImageColor3 = v[2]
		imageLabel.ScaleType = Enum.ScaleType.Fit
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		imageLabel.Position = UDim2.fromScale(0.5, 0.5)
		imageLabel.Size = UDim2.fromScale(v[3], v[3])
		imageLabel.ZIndex = zIndex
		imageLabel.Parent = art
		if v[4] then table.insert(list, { imageLabel, v[4] }) end
	end
end
task.spawn(function()
	while true do
		task.wait(0.05)
		if slot2.frame.Visible then
			for _, item in ipairs(list) do
				if item[1].Parent then
					item[1].Rotation = (item[1].Rotation + item[2] / 20) % 360
				end
			end
		end
	end
end)

local slot3 = slot("Luck", 2, "rbxassetid://129999605379344")
local money = slot("Money", 3, HudAssets.Icons.Cash)
local slot4 = slot("Training", 4, "rbxassetid://91888380548629")
slot3.mult.TextColor3 = fromRGB(140, 255, 110)
money.mult.TextColor3 = fromRGB(255, 222, 90)
slot4.mult.TextColor3 = fromRGB(255, 196, 70)

local v = { on = false, last = 1 }

local RunService = game:GetService("RunService")
local icon = slot3.frame:FindFirstChild("Icon")
local uiGradient = Instance.new("UIGradient")
uiGradient.Enabled = false
uiGradient.Rotation = 30
if icon then uiGradient.Parent = icon end
local uiGradient2 = Instance.new("UIGradient")
uiGradient2.Enabled = false
uiGradient2.Parent = slot3.mult
local luckPop = Instance.new("UIScale")
luckPop.Name = "LuckPop"
luckPop.Parent = slot3.frame
local renderSteppedConnection
local function rb(x: number): ColorSequence
	local colorSequenceKeypoints = {}
	for i = 0, 6 do
		table.insert(
			colorSequenceKeypoints,
			ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i / 6 * 0.9 + x) % 1, 0.62, 1))
		)
	end
	return ColorSequence.new(colorSequenceKeypoints)
end
local function bump()
	luckPop.Scale = 1.14
	TweenService:Create(luckPop, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1,
	}):Play()
end
function v.set(last: number)
	local on = last > 4
	if on and v.on and last > v.last + 1e-6 then bump() end
	v.last = last
	if on == v.on then return end
	v.on = on
	uiGradient.Enabled = on
	uiGradient2.Enabled = on
	slot3.mult.TextColor3 = if on then Color3.new(1, 1, 1) else fromRGB(140, 255, 110)
	if on then
		bump()
		local startTime = os.clock()
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local color = rb((os.clock() - startTime) * 0.22 % 1)
			uiGradient.Color = color
			uiGradient2.Color = color
		end)
	elseif renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
		luckPop.Scale = 1
	end
end

local success3, result3 = pcall(function()
	return require(Shared:WaitForChild("DailyRewardConfig", 10))
end)
local state = { Luck = 2, Power = 2, Money = 2 }
if success3 and type(result3) == "table" and type(result3.BoostMult) == "table" then
	state.Luck = result3.BoostMult.Luck or 2
	state.Power = result3.BoostMult.Power or 2
	state.Money = result3.BoostMult.Money or 2
end

local slot5 = slot("PotionLuck", 5, "rbxassetid://129999605379344")
local slot6 = slot("PotionMoney", 6, "rbxassetid://125841856699565")
local slot7 = slot("PotionXP", 7, "rbxassetid://91888380548629")
slot5.mult.TextColor3 = fromRGB(140, 255, 110)
slot6.mult.TextColor3 = fromRGB(255, 222, 90)
slot7.mult.TextColor3 = fromRGB(255, 196, 70)

local result4 = fromRGB(96, 255, 84)
local textColor = fromRGB(150, 176, 150)
local friendBoost = Instance.new("TextButton")
friendBoost.Name = "FriendBoost"
friendBoost.Text = ""
friendBoost.AutoButtonColor = false
friendBoost.BackgroundTransparency = 1
friendBoost.Size = UDim2.fromOffset(0, 46)
friendBoost.AutomaticSize = Enum.AutomaticSize.X
friendBoost.LayoutOrder = 2
friendBoost.Selectable = true
friendBoost.Parent = bottomRightStack

local uiListLayout4 = Instance.new("UIListLayout")
uiListLayout4.FillDirection = Enum.FillDirection.Horizontal
uiListLayout4.HorizontalAlignment = Enum.HorizontalAlignment.Right
uiListLayout4.VerticalAlignment = Enum.VerticalAlignment.Center
uiListLayout4.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout4.Padding = UDim.new(0, 6)
uiListLayout4.Parent = friendBoost

local uiScale3 = Instance.new("UIScale")
uiScale3.Parent = friendBoost
local icon2 = Instance.new("ImageLabel")
icon2.Name = "Icon"
icon2.BackgroundTransparency = 1
icon2.Image = "rbxassetid://88039920310408"
icon2.ScaleType = Enum.ScaleType.Fit
icon2.Size = UDim2.fromOffset(44, 44)
icon2.LayoutOrder = 1
icon2.Parent = friendBoost
local guiObject = UIKit.Label(friendBoost, "Friend Boost:", 24, {
	Name = "Label",
	Size = UDim2.fromOffset(0, 30),
	AutomaticSize = Enum.AutomaticSize.X,
	LayoutOrder = 2,
})

local function friendCompact()
	guiObject.Visible = not isTouch()
end
friendCompact()
LocalPlayer:GetAttributeChangedSignal("DebugTouchLayout"):Connect(friendCompact)

friendBoost.Visible = false
local guiObject2 = UIKit.Label(friendBoost, "+0% Luck", 26, {
	Name = "Percent",
	Size = UDim2.fromOffset(0, 30),
	AutomaticSize = Enum.AutomaticSize.X,
	TextXAlignment = Enum.TextXAlignment.Left,
	LayoutOrder = 3,
	TextColor3 = textColor,
})
local uiScale4 = Instance.new("UIScale")
uiScale4.Parent = guiObject2
local lastValue = -1
local tween
local function paintFriend(flag: boolean)
	local friendBoostCount = math.max(0, math.floor(tonumber(LocalPlayer:GetAttribute("FriendBoostCount")) or 0))
	local value = friendBoostCount * 10
	if value == lastValue then return end
	local value2 = if lastValue < 0 then value else lastValue
	lastValue = value
	local visible = value > 0
	icon2.ImageTransparency = if visible then 0 else 0.18
	guiObject.TextTransparency = if visible then 0 else 0.12

	if friendBoost.Visible ~= visible then
		friendBoost.Visible = visible
		if visible and flag then
			uiScale3.Scale = 0.6
			TweenService:Create(uiScale3, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end
	end

	if not flag or value2 == value then
		guiObject2.Text = "+" .. value .. "% Luck"
		guiObject2.TextColor3 = if visible then result4 else textColor
		return
	end

	if tween then tween:Cancel() end
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = value2
	numberValue.Changed:Connect(function(x)
		guiObject2.Text = "+" .. math.floor(x + 0.5) .. "% Luck"
	end)
	tween = TweenService:Create(numberValue, TweenInfo.new(0.45, Enum.EasingStyle.Quad), { Value = value })
	tween.Completed:Connect(function() numberValue:Destroy() end)
	tween:Play()
	TweenService:Create(guiObject2, TweenInfo.new(0.3), { TextColor3 = if visible then result4 else textColor }):Play()
	uiScale4.Scale = 1.22
	TweenService:Create(uiScale4, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end
paintFriend(false)
LocalPlayer:GetAttributeChangedSignal("FriendBoostCount"):Connect(function()
	paintFriend(true)
	task.defer(avoid)
end)

friendBoost.MouseEnter:Connect(function()
	if UIKit.mouseHover() then
		TweenService:Create(uiScale3, TweenInfo.new(0.12), { Scale = 1.05 }):Play()
		sfx("Hover")
	end
end)
friendBoost.MouseLeave:Connect(function()
	TweenService:Create(uiScale3, TweenInfo.new(0.12), { Scale = 1 }):Play()
end)
local activated = false
friendBoost.Activated:Connect(function()
	if activated then return end
	activated = true
	sfx("Click")
	uiScale3.Scale = 0.95
	TweenService:Create(uiScale3, TweenInfo.new(0.15, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	task.spawn(function()
		local SocialService = game:GetService("SocialService")
		local success, result = pcall(function()
			return SocialService:CanSendGameInviteAsync(LocalPlayer)
		end)
		if success and result then
			local success4 = pcall(function() SocialService:PromptGameInvite(LocalPlayer) end)
			if not success4 then
				floatLine("<font color=\"#D8D8D8\">Invites aren't available right now.</font>", 24, 3)
			end
		else
			floatLine("<font color=\"#D8D8D8\">Invites aren't available on this account or device.</font>", 24, 3)
		end
		task.wait(1)
		activated = false
	end)
end)

local result5
local liveEventEnabled = false
local function readState()
	liveEventEnabled = ReplicatedStorage:GetAttribute("LiveEventEnabled") == true
	local liveEventState = ReplicatedStorage:GetAttribute("LiveEventState")
	local success, result = pcall(function()
		return if type(liveEventState) == "string" then HttpService:JSONDecode(liveEventState) else nil
	end)
	result5 = if success then result else nil
end
local function multText(value: number)
	if value >= 1000 then
		local success, result = pcall(function()
			return require(Shared:WaitForChild("NumberFormat"))
		end)
		if success and result and result.Abbreviate then return "x" .. result.Abbreviate(value) end
	end
	return "x" .. (if value == math.floor(value) then tostring(value) else string.format("%.1f", value))
end

local slot8 = slot("NextStorm", 0, nil, "☄️")

local snowfall = slot("Snowfall", -1, LiveEventConfig.Snowfall and LiveEventConfig.Snowfall.Icon or nil)

snowfall.frame.Size = UDim2.fromOffset(130, 128)
snowfall.mult.TextSize = 17
snowfall.mult.Size = UDim2.fromOffset(126, 24)

local active

local success4, result6 = pcall(function()
	return require(Shared:WaitForChild("GiantEggConfig", 10))
end)
if not success4 then result6 = nil end
local giantEgg = slot(
	"GiantEgg",
	-1,
	if result6 and result6.Icon ~= "" then result6.Icon else "rbxassetid://94725589269146"
)
giantEgg.frame.Size = UDim2.fromOffset(130, 128)
giantEgg.mult.TextSize = 17
giantEgg.mult.Size = UDim2.fromOffset(126, 24)
giantEgg.mult.TextColor3 = fromRGB(255, 214, 90)

local slot9 = slot("BigEvent", -2, nil, "⚔️")

local frameIcon = slot9.frame:FindFirstChild("Icon")
frameIcon.Size = UDim2.fromOffset(50, 50)
frameIcon.Position = UDim2.new(0.5, 0, 0, 14)
slot9.frame.Size = UDim2.fromOffset(130, 128)
slot9.mult.TextSize = 17
slot9.mult.TextColor3 = fromRGB(255, 214, 90)
slot9.mult.Position = UDim2.new(0.5, 0, 0, 70)
slot9.mult.Size = UDim2.fromOffset(126, 24)

local icon3 = slot8.frame:FindFirstChild("Icon")
icon3.Size = UDim2.fromOffset(50, 50)
icon3.Position = UDim2.new(0.5, 0, 0, 14)
slot8.mult.TextSize = 17
slot8.mult.Text = "NEXT STORM"
slot8.mult.TextColor3 = fromRGB(205, 170, 255)
slot8.mult.Position = UDim2.new(0.5, 0, 0, 70)
slot8.mult.Size = UDim2.fromOffset(110, 24)

local v2
local foundInstance

local function elsewhere()
	return OwnerShow.Blocked("text")
		or LocalPlayer:GetAttribute("OwnerShowUp") == true
		or LocalPlayer:GetAttribute("IsThrowing") == true
		or LocalPlayer:GetAttribute("InEncounter") ~= nil
		or LocalPlayer:GetAttribute("EncounterFirst") ~= nil
		or LocalPlayer:GetAttribute("CrossingArrival") ~= nil
end
local function queueLine(text: string, sound: string?)
	v2 = { text = text, at = os.clock(), sound = sound }
end
task.spawn(function()
	while true do
		task.wait(0.25)
		local v = v2
		if v and not elsewhere() then
			v2 = nil
			if os.clock() - v.at < 20 then
				if foundInstance and foundInstance.Parent then foundInstance:Destroy() end
				local flag = v.text:find("\n") ~= nil
				local instance = floatLine(v.text, 32, if flag then 5 else 4)
				if flag then instance.Size = UDim2.new(1, 0, 0, 84) end
				foundInstance = instance
				if v.sound then
					sfx(v.sound)
				end
			end
		end
	end
end)

local Lighting = game:GetService("Lighting")
local astralPulse
local function stormPulse()
	if elsewhere() then return end
	if not astralPulse or not astralPulse.Parent then
		astralPulse = Instance.new("ColorCorrectionEffect")
		astralPulse.Name = "AstralPulse"
		astralPulse.Parent = Lighting
	end
	local currentAstralPulse = astralPulse
	currentAstralPulse.TintColor = Color3.new(1, 1, 1)
	currentAstralPulse.Brightness = 0
	currentAstralPulse.Saturation = 0
	currentAstralPulse.Enabled = true
	TweenService:Create(currentAstralPulse, TweenInfo.new(0.45, Enum.EasingStyle.Sine), {
		TintColor = fromRGB(218, 196, 255),
		Brightness = 0.035,
		Saturation = 0.08,
	}):Play()
	task.delay(0.5, function()
		local tween = TweenService:Create(currentAstralPulse, TweenInfo.new(1.6, Enum.EasingStyle.Sine), {
			TintColor = Color3.new(1, 1, 1),
			Brightness = 0,
			Saturation = 0,
		})
		tween:Play()
		tween.Completed:Wait()
		currentAstralPulse.Enabled = false
	end)
end
local active2
local lastValue2 = -1

local idSet = {}

local now = workspace:GetServerTimeNow()

local lastFromAt
local lastFromAt2 = -1
local from = { Luck = 1, Money = 1, XP = 1 }
local dict = {
	CelestialNight = {
		text = "CELESTIAL NIGHT",
		sub = "MAKE A WISH WHEN A STAR FALLS",
		a = fromRGB(214, 255, 244),
		b = fromRGB(60, 220, 190),
		sound = "nightopen",
	},
	SolarEclipse = {
		text = "BLACK HOLE",
		sub = "IT PULLS EVERYTHING IN",
		a = fromRGB(255, 238, 196),
		b = fromRGB(255, 128, 36),
		sound = "holeopen",
	},
	AstralStorm = {
		text = "ASTRAL STORM",
		sub = "METEORS INCOMING",
		a = fromRGB(240, 226, 255),
		b = fromRGB(150, 84, 255),
		sound = "stormopen",
	},
	DivineAwakening = {
		text = "DIVINE AWAKENING",
		sub = "THE SKY OPENS ITS WINGS",
		a = fromRGB(255, 251, 226),
		b = fromRGB(255, 184, 48),
		sound = "divineopen",
	},
}
local lastValue3
local lastMusic
local function tick()
	local now2 = workspace:GetServerTimeNow()
	local preset = liveEventEnabled and result5 and result5.preset and LiveEventConfig.Presets[result5.preset]
	local v3
	local v4 = 0
	local v5 = 0
	if preset then
		local _, v6, v7, v8 = LiveEventConfig.PhaseAt(result5, now2)
		v3 = v6
		v4 = v7
		v5 = v8
	end
	local autoAt
	if liveEventEnabled then
		autoAt = LiveEventConfig.AutoAt(result5, now2)
	else
		autoAt = { active = false, reason = "off", luck = 1 }
	end

	if v3 then
		slot2.frame.Visible = true
		slot2.frame:FindFirstChild("Icon").Text = byId2[v3.Id] and "" or byId[v3.Id] or "✨"
		phasePicture(v3.Id)
		slot2.mult.Text = ""
		local seconds = if v5 == math.huge then (result5.endAt or now2) - now2 else v5 - v4
		slot2.time.Text = clockOf(seconds)
	elseif autoAt.active then
		slot2.frame.Visible = true
		slot2.frame:FindFirstChild("Icon").Text = "☄️"
		slot2.mult.Text = ""
		slot2.time.Text = clockOf(autoAt.left or 0)
	else
		slot2.frame.Visible = false
	end
	local isSchedule = not v3
		and not autoAt.active
		and autoAt.left ~= nil
		and (autoAt.reason == "schedule" or autoAt.reason == "stopped")
	slot8.frame.Visible = isSchedule
	if isSchedule then slot8.time.Text = fmtTime(autoAt.left) end

	local eventPrep = ReplicatedStorage:GetAttribute("EventPrep") or ReplicatedStorage:GetAttribute("AdminEvent")
	local seconds
	local v6 = false
	if LiveEventConfig.PromoAt and (not eventPrep or eventPrep == "" or eventPrep == false) then
		seconds, v6 = LiveEventConfig.PromoAt(workspace:GetServerTimeNow())
	end
	slot9.frame.Visible = seconds ~= nil
	if seconds then
		slot9.mult.Text = v6 and "BIG EVENT" or LiveEventConfig.PromoCountdown.Title or "BIG EVENT IN"
		slot9.time.Text = v6 and "STARTING SOON" or fmtTime(seconds)
	end

	local boostsAt
	if liveEventEnabled then
		boostsAt = LiveEventConfig.BoostsAt(result5 or {}, now2)
	else
		boostsAt = { Luck = 1, Money = 1, XP = 1 }
	end

	local snowAt
	if liveEventEnabled and LiveEventConfig.SnowAt then
		snowAt = LiveEventConfig.SnowAt(result5 or {}, now2)
	else
		snowAt = { active = false, reason = "off", enabled = false }
	end
	local boostsAt2 = boostsAt
	if liveEventEnabled and type(result5) == "table" and result5.snow then
		local clone = table.clone(result5)
		clone.snow = nil
		boostsAt2 = LiveEventConfig.BoostsAt(clone, now2)
	end
	local visible = snowAt.enabled and (snowAt.reason == "snow" or snowAt.reason == "cooldown") and snowAt.left ~= nil

	local visible2 = result6 ~= nil and ReplicatedStorage:GetAttribute("GiantEgg") ~= nil
	local seconds2 = if result6 and not visible2 then result6.Coming(result5, workspace:GetServerTimeNow()) else nil
	local eventPrep2 = ReplicatedStorage:GetAttribute("EventPrep") or ReplicatedStorage:GetAttribute("AdminEvent")
	if eventPrep2 and eventPrep2 ~= "" and eventPrep2 ~= false then seconds2 = nil end
	local v7 = seconds2 ~= nil and (not visible or snowAt.active or seconds2 <= (snowAt.left or 0))
	giantEgg.frame.Visible = visible2 or v7
	if visible2 then
		giantEgg.mult.Text, giantEgg.time.Text = "GIANT EGG", "NOW!"
	elseif v7 then
		giantEgg.mult.Text, giantEgg.time.Text = "NEXT GIANT EGG", clockOf(seconds2)
	end
	if (visible2 or v7) and not snowAt.active then visible = false end

	snowfall.frame.Visible = visible
	if visible then
		snowfall.mult.Text = snowAt.active and "x2 SERVER LUCK" or "NEXT BLIZZARD"
		snowfall.mult.TextColor3 = if snowAt.active then fromRGB(140, 255, 110) else fromRGB(170, 226, 255)
		snowfall.time.Text = clockOf(snowAt.left)
	end
	local timeLeft
	if liveEventEnabled and result5 and result5.boosts and result5.boosts.untilAt then
		timeLeft = result5.boosts.untilAt - now2
	else
		timeLeft = 0
	end
	local luck = timeLeft > 0 and tonumber(result5.boosts.Luck) or 1

	local maxLuck = math.max(luck, if autoAt.active then autoAt.luck else 1)
	pcall(v.set, maxLuck)
	for _, v8 in ipairs({
		{ slot3, maxLuck, "LUCK", "Luck" },
		{ money, boostsAt.Money, workspace:GetAttribute("Dimension") == "Corruption" and "ESSENCE" or "CASH", "Money" },
		{ slot4, boostsAt.XP, "POWER", "Power" },
	}) do
		local entry, entry2 = v8[1], v8[2]
		entry.frame.Visible = entry2 > 1
		if entry2 > 1 then
			local flag = now2 < (tonumber(LocalPlayer:GetAttribute("BoostEnd_" .. v8[4])) or 0)
			entry.mult.Text = multText(entry2) .. (flag and " SERVER " or " ") .. v8[3]
			entry.frame.Size = UDim2.fromOffset(if flag then 130 else 86, 128)
			entry.mult.Size = if flag then UDim2.fromOffset(126, 24) else UDim2.fromOffset(100, 26)
			entry.mult.TextSize = if flag then 16 else 22

			local left = if entry == slot3 and autoAt.active and luck <= autoAt.luck then autoAt.left or 0 else timeLeft
			entry.time.Text = clockOf(left)
		end
	end

	for _, v8 in ipairs({
		{ slot5, "Luck", "LUCK" },
		{ slot6, "Money", workspace:GetAttribute("Dimension") == "Corruption" and "ESSENCE" or "CASH" },
		{ slot7, "Power", "POWER" },
	}) do
		local entry = v8[1]
		local attribute = tonumber(LocalPlayer:GetAttribute("BoostEnd_" .. v8[2]))
		local timeLeft2 = if attribute then attribute - now2 else 0
		entry.frame.Visible = timeLeft2 > 0
		if timeLeft2 > 0 then
			entry.mult.Text = multText(state[v8[2]]) .. " " .. v8[3]
			entry.time.Text = clockOf(timeLeft2)
		end
	end

	local visible3 = false
	for _, guiObject in ipairs(eventIcons:GetChildren()) do
		if guiObject:IsA("GuiObject") and guiObject.Visible then
			visible3 = true
			break
		end
	end

	if eventIcons.Visible ~= visible3 then eventIcons.Visible = visible3 end
	task.defer(avoid)

	local v8
	if v3 then
		v8 = v3.Id
	elseif snowAt.active then
		v8 = LiveEventConfig.Snowfall.PhaseId
	elseif autoAt.active then
		v8 = LiveEventConfig.Recurring.PhaseId
	else
		v8 = LocalPlayer:GetAttribute("DiscoNight") == true and "PartyNight" or nil
	end
	local music = if not v3 and not snowAt.active and autoAt.active then LiveEventConfig.Recurring.Music else nil
	if active ~= nil and snowAt.active ~= active then
		if snowAt.active then
			queueLine(
				'<font color="#BDEBFF">A BLIZZARD HAS BEGUN!</font>\n<font color="#8CFF6E">x2 SERVER LUCK ACTIVATED!</font>',
				"Upgrade"
			)
		elseif snowAt.reason == "cooldown" then
			queueLine('<font color="#D6F0FF">THE BLIZZARD HAS ENDED</font>')
		end
	end
	active = snowAt.active
	if v8 ~= lastValue3 or music ~= lastMusic then
		lastValue3 = v8
		lastMusic = music
		if result2 then
			pcall(
				result2.SetPhase,
				v8,
				if music then { music = { id = music, vol = LiveEventConfig.Recurring.MusicVolume } } else nil
			)
		end
		if lastFromAt ~= nil and v8 and dict[v8] then OwnerShow.Title(table.clone(dict[v8])) end
	end

	local boosts
	if liveEventEnabled and type(result5) == "table" and type(result5.boosts) == "table" then
		boosts = result5.boosts
	end
	local fromAt = boosts and tonumber(boosts.fromAt) or 0
	local seconds3 = boosts and (tonumber(boosts.untilAt) or 0) - now2 or 0
	if lastFromAt == nil then
		lastFromAt = fromAt
	elseif fromAt ~= lastFromAt then
		lastFromAt = fromAt
		if fromAt > now2 + 0.5 and seconds3 > 0 then
			OwnerShow.Rush({
				Luck = tonumber(boosts.Luck) or 1,
				fromAt = fromAt,
				untilAt = tonumber(boosts.untilAt) or 0,
			})
		elseif
			seconds3 > 5
			and math.max(tonumber(boosts.Luck) or 1, tonumber(boosts.Money) or 1, tonumber(boosts.XP) or 1) > 1
			and (boostsAt.Luck > from.Luck or boostsAt.Money > from.Money or boostsAt.XP > from.XP)
		then
			OwnerShow.Boost({
				Luck = boostsAt.Luck,
				Money = boostsAt.Money,
				XP = boostsAt.XP,
				seconds = seconds3,
				from = from,
			})
		end
	end
	from = {
		Luck =
			if snowAt.active then math.max(1, tonumber(boosts and seconds3 > 0 and boosts.Luck) or 1) else boostsAt.Luck,
		Money = boostsAt.Money,
		XP = boostsAt.XP,
	}
	if
		boosts
		and seconds3 <= 60
		and seconds3 > 50
		and lastFromAt2 ~= fromAt
		and (tonumber(boosts.untilAt) or 0) - fromAt > 150
	then
		lastFromAt2 = fromAt
		local luck2 = tonumber(boosts.Luck) or 1
		queueLine(
			('<font color="#FFE27A">%s ENDS IN 1 MINUTE!</font>'):format(if luck2 > 1 then multText(luck2) .. " LUCK" else "THE BOOST"),
			"Popup"
		)
	end

	if active2 ~= nil and autoAt.active ~= active2 then
		if autoAt.active then
			queueLine(
				('<font color="#C79BFF">ASTRAL STORM HAS BEGUN!</font>\n<font color="#8CFF6E">%s SERVER LUCK ACTIVATED!</font>'):format(multText(autoAt.luck)),
				"Upgrade"
			)
			stormPulse()
		elseif autoAt.reason ~= "manual" then
			queueLine('<font color="#D8CCFF">THE ASTRAL STORM HAS ENDED</font>')
		end
	end
	active2 = autoAt.active
	if
		not autoAt.active
		and autoAt.reason == "schedule"
		and autoAt.left
		and autoAt.left <= LiveEventConfig.Recurring.WarnBefore
		and autoAt.left > LiveEventConfig.Recurring.WarnBefore - 5
	then
		local rounded = math.floor((now2 + autoAt.left) / 10)
		if rounded ~= lastValue2 then
			lastValue2 = rounded
			queueLine('<font color="#C79BFF">ASTRAL STORM IS APPROACHING!</font>', "Popup")
		end
	end
	local announces = liveEventEnabled
		and result5
		and (if type(result5.announces) == "table" then result5.announces elseif result5.announce then { result5.announce } else nil)
	if type(announces) == "table" then
		for _, announce in ipairs(announces) do
			if type(announce) == "table" and announce.id and not idSet[announce.id] then
				idSet[announce.id] = true
				if (announce.at or 0) >= now - 2 and now2 - (announce.at or 0) < 90 then
					OwnerShow.Message(tostring(announce.text or ""))
				end
			end
		end
	end
end

local RunService2 = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local success5, result7 = pcall(function() return require(Shared:WaitForChild("ShopFxAssets")) end)
local dict2 = {
	charges = {
		icon = "rbxassetid://117669271733962",
		one = "VOID SPEAR",
		many = "VOID SPEARS",
		col = fromRGB(199, 155, 255),
	},
	spins = {
		icon = if success5 and result7 and result7.PassTicket then result7.PassTicket else HudAssets.Icons.Luck,
		one = "LUCKY SPIN",
		many = "LUCKY SPINS",
		col = fromRGB(140, 255, 110),
	},
}
local giftFly = Instance.new("ScreenGui")
giftFly.Name = "GiftFly"
giftFly.ResetOnSpawn = false
giftFly.IgnoreGuiInset = true
giftFly.DisplayOrder = 40
giftFly.Parent = PlayerGui
local function shownCentre(voidSpearMeterRoot)
	if
		not voidSpearMeterRoot
		or not voidSpearMeterRoot.Parent
		or not voidSpearMeterRoot.Visible
		or voidSpearMeterRoot.AbsoluteSize.X < 4
	then
		return nil
	end
	local screenGui = voidSpearMeterRoot:FindFirstAncestorOfClass("ScreenGui")
	if not screenGui or not screenGui.Enabled then return nil end
	local parent = voidSpearMeterRoot.Parent
	while parent and parent ~= screenGui do
		if parent:IsA("GuiObject") and not parent.Visible then return nil end
		parent = parent.Parent
	end
	local position = voidSpearMeterRoot.AbsolutePosition + voidSpearMeterRoot.AbsoluteSize / 2
	if not screenGui.IgnoreGuiInset then position += GuiService:GetGuiInset() end
	return position
end
local function destFor(key: string)
	if key == "charges" then
		local voidSpearMeter = PlayerGui:FindFirstChild("VoidSpearMeter")
		local voidSpearMeterRoot = voidSpearMeter and voidSpearMeter:FindFirstChild("Root")
		local position = shownCentre(voidSpearMeterRoot)
		if position then return voidSpearMeterRoot, position end
	end
	return nil, nil
end
local function bounce(parent)
	local giftPop = parent:FindFirstChild("GiftPop")
	if not giftPop then
		if parent:FindFirstChildOfClass("UIScale") then return end
		giftPop = Instance.new("UIScale")
		giftPop.Name = "GiftPop"
		giftPop.Parent = parent
	end
	giftPop.Scale = 1.12
	TweenService:Create(giftPop, TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1,
	}):Play()
end
local function playGift(key: string, p: number): number
	local entry = dict2[key]
	if not entry then return 0 end
	local viewportSize = workspace.CurrentCamera.ViewportSize
	local clamped = math.clamp(math.min(viewportSize.X / 1280, viewportSize.Y / 720), 0.62, 1.25)
	local vector2 = Vector2.new(viewportSize.X * 0.5, viewportSize.Y * 0.34)
	local gift = Instance.new("Frame")
	gift.Name = "Gift"
	gift.BackgroundTransparency = 1
	gift.AnchorPoint = Vector2.new(0.5, 0.5)
	gift.Size = UDim2.fromOffset(0, 0)
	gift.Position = UDim2.fromOffset(vector2.X, vector2.Y)
	gift.Parent = giftFly
	local v = clamped * 116
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = entry.icon
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Size = UDim2.fromOffset(v, v)
	imageLabel.Position = UDim2.fromOffset(clamped * -58, 0)
	imageLabel.Parent = gift
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0
	uiScale.Parent = imageLabel
	local guiObject = UIKit.Label(gift, "+" .. tostring(p), math.floor(clamped * 60), {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(clamped * 6, clamped * -14),
		Size = UDim2.fromOffset(clamped * 220, clamped * 64), TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1,
	})
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), entry.col)
	uiGradient.Parent = guiObject
	local guiObject3 = UIKit.Label(gift, if p == 1 then entry.one else entry.many, math.floor(clamped * 28), {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(clamped * 10, clamped * 30),
		Size = UDim2.fromOffset(clamped * 320, clamped * 32), TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, TextColor3 = entry.col,
	})
	local uiStrokes = {}
	for _, instance in ipairs({ guiObject, guiObject3 }) do
		local uiStroke = instance:FindFirstChildOfClass("UIStroke")
		if uiStroke then
			uiStroke.Transparency = 1
			table.insert(uiStrokes, uiStroke)
		end
	end
	local uiScale5 = Instance.new("UIScale")
	uiScale5.Scale = 0.8
	uiScale5.Parent = guiObject
	sfx("Popup", 1.05)
	local function textAlpha(x: number)
		guiObject.TextTransparency, guiObject3.TextTransparency = 1 - x, 1 - x
		for _, uiStroke in ipairs(uiStrokes) do
			uiStroke.Transparency = 1 - x
		end
	end

	local startTime = os.clock()
	local vector2_2, vector2_3, vector
	local parent
	local renderSteppedConnection
	renderSteppedConnection = RunService2.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime
		if elapsed < 0.42 then
			local progress = elapsed / 0.42

			uiScale.Scale = 1 + 2.9 * (progress - 1) ^ 3 + 1.9 * (progress - 1) ^ 2
			imageLabel.Rotation = (1 - progress) * -16
			uiScale5.Scale = math.min(1, progress * 1.4) * 0.2 + 0.8
			textAlpha(math.min(1, progress * 1.6))
			return
		elseif elapsed < 1.27 then
			local v = (elapsed - 0.42) / 0.85
			uiScale.Scale = 1 + math.sin(v * math.pi * 2) * 0.05 * (1 - v)
			imageLabel.Rotation = 0
			uiScale5.Scale = 1
			textAlpha(1)
			return
		elseif not vector2_2 then
			parent, vector = destFor(key)
			vector2_2 = Vector2.new(vector2.X - clamped * 58, vector2.Y)
			vector = vector or Vector2.new(viewportSize.X - clamped * 64, viewportSize.Y * 0.46)
			vector2_3 = Vector2.new(
				(vector2_2.X + vector.X) / 2 + clamped * 60,
				math.min(vector2_2.Y, vector.Y) - clamped * 150
			)
			imageLabel.Position = UDim2.new()
			gift.Position = UDim2.fromOffset(vector2_2.X, vector2_2.Y)
		end
		local clamped2 = math.clamp((elapsed - 0.42 - 0.85) / 0.72, 0, 1)
		local product = clamped2 * clamped2 * clamped2 * (clamped2 * (clamped2 * 6 - 15) + 10)
		local currentVector2, currentVector2_2, currentVector = vector2_2, vector2_3, vector
		local vector_2 = currentVector2 * (1 - product) ^ 2
			+ currentVector2_2 * ((1 - product) * 2 * product)
			+ currentVector * (product * product)
		gift.Position = UDim2.fromOffset(vector_2.X, vector_2.Y)
		uiScale.Scale = 1 - product * 0.58
		imageLabel.Rotation = math.sin(product * math.pi) * 10
		textAlpha(math.max(0, 1 - clamped2 * 4))
		if not parent then
			imageLabel.ImageTransparency = math.clamp((product - 0.55) / 0.45, 0, 1)
		end
		if clamped2 >= 1 then
			if renderSteppedConnection then renderSteppedConnection:Disconnect() end
			if parent then bounce(parent) end
			sfx("Purchase")
			gift:Destroy()
		end
	end)
	return 1.99
end

local list2 = {}
local function busy(): boolean
	return LocalPlayer:GetAttribute("IsThrowing") == true
		or LocalPlayer:GetAttribute("IsTraining") == true
		or LocalPlayer:GetAttribute("InThrowCinematic") == true
end
local function queueGift(kind: string, p: number)
	if p <= 0 then return end
	for _, item in ipairs(list2) do
		if item.kind == kind then
			item.n += p
			return
		end
	end
	table.insert(list2, { kind = kind, n = p })
end
task.spawn(function()
	while true do
		task.wait(0.25)
		if #list2 > 0 and not busy() then
			local v = table.remove(list2, 1)
			local success, result = pcall(playGift, v.kind, v.n)
			if not success then
				floatLine(
					('<font color="#C79BFF">You received +%d %s!</font>'):format(
						v.n,
						dict2[v.kind] and (if v.n == 1 then dict2[v.kind].one else dict2[v.kind].many) or "gift"
					),
					30,
					4
				)
				result = 1
			end
			task.wait((tonumber(result) or 1) + 0.2)
		end
	end
end)
local LiveEventNotice = Remotes:WaitForChild("LiveEventNotice", 30)
if LiveEventNotice then
	LiveEventNotice.OnClientEvent:Connect(function(kind, p)
		if kind ~= "Reward" or type(p) ~= "table" then return end

		local charges = math.floor(tonumber(p.charges) or 0)
		local spins = math.floor(tonumber(p.spins) or 0)
		if charges > 0 then
			OwnerShow.Gift({
				id = "void",
				kind = "Charges",
				name = "Void Spears",
				qty = charges,
				color = "B97BFF",
				all = true,
			})
		end
		if spins > 0 then
			OwnerShow.Gift({
				id = "spins",
				kind = "Tickets",
				name = "Lucky Spins",
				qty = spins,
				color = "6CFF5C",
				all = true,
			})
		end
	end)
end

LocalPlayer:GetAttributeChangedSignal("BoostEnd_Luck"):Connect(function() pcall(tick) end)
LocalPlayer:GetAttributeChangedSignal("BoostEnd_Power"):Connect(function() pcall(tick) end)
LocalPlayer:GetAttributeChangedSignal("BoostEnd_Money"):Connect(function() pcall(tick) end)
ReplicatedStorage:GetAttributeChangedSignal("LiveEventState"):Connect(function()
	readState()
	tick()
end)
ReplicatedStorage:GetAttributeChangedSignal("LiveEventEnabled"):Connect(function()
	readState()
	tick()
end)
readState()

task.spawn(function()
	while true do
		pcall(tick)
		task.wait(1 - workspace:GetServerTimeNow() % 1 + 0.02)
	end
end)

-- Functions the bytecode holds but nothing creates:
do
	local v3, v4, v5, instance, fn, v6 -- captured from code that is gone
	local function unused()
		local object

		local success, result = pcall(function()
			return require(script.Parent:WaitForChild("AdminEventClient", 5):WaitForChild("Dialogue", 5))
		end)
		if success and result and result.new then
			if not object or object.dead then object = result.new() end
			object:Show(tostring(v3.text or ""), "announce")

			if v4 then
				local text, v = "Popup", 0.85
				pcall(function() v5.Play(text, v) end)
			end

			return
		end

		local success6, result8 = pcall(function()
			return require(instance:WaitForChild("Shared"):WaitForChild("OwnerBanner", 5))
		end)
		if success6 and result8 then
			result8.Show({
				maroon = tostring(v3.by or "Owner"),
				size = 40,
				sub = tostring(v3.text or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"),
				subSize = 32,
				life = 7,
				verified = v3.vb == true,
			})
		else
			fn(('<font color="#%s">%s</font>%s: <b>%s</b>'):format(v6:ToHex(), tostring(v3.by or "Owner"):gsub(
				"&",
				"&amp;"
			):gsub("<", "&lt;"):gsub(">", "&gt;"), if v3.vb == true then " " .. utf8.char(57344) else "", (tostring(v3.text or ""):gsub(
				"&",
				"&amp;"
			):gsub("<", "&lt;"):gsub(">", "&gt;"))), 30, 7)
		end

		if v4 then
			local text, v = "Popup", 0.85
			pcall(function() v5.Play(text, v) end)
		end
	end
end