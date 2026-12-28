local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local function tween(instance, duration: number, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end

local currentShopPad
local currentShopZone
local fill
local flow
local uiStroke
local pointLight

local function bind(): boolean
	local map = Workspace:FindFirstChild("Map")
	local spearShop = map and map:FindFirstChild("SpearShop")
	local shopPad = spearShop and spearShop:FindFirstChild("ShopPad", true)
	local shopZone = spearShop and spearShop:FindFirstChild("ShopZone", true)
	local padGui = shopPad and shopPad:FindFirstChild("PadGui")
	if not shopPad or not shopZone or not padGui then return false end
	currentShopPad = shopPad
	currentShopZone = shopZone
	fill = padGui:FindFirstChild("Fill")
	local edge = padGui:FindFirstChild("Edge")
	uiStroke = edge and edge:FindFirstChildOfClass("UIStroke")
	flow = uiStroke and uiStroke:FindFirstChild("Flow")
	pointLight = shopPad:FindFirstChildOfClass("PointLight")
	return true
end
task.spawn(function()
	while not bind() do
		task.wait(1)
	end
end)

local elapsed = 0
local lastValue = false
RunService.Heartbeat:Connect(function(dt)
	local currentShopPad2, currentShopZone2 = currentShopPad, currentShopZone
	if not currentShopPad2 or not currentShopZone2 or not currentShopPad2.Parent then return end
	elapsed += dt
	local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local flag = false
	if humanoidRootPart then
		local localPoint = currentShopZone2.CFrame:PointToObjectSpace(humanoidRootPart.Position)
		local halfSize = currentShopZone2.Size / 2
		if currentShopZone2:GetAttribute("Round") == true then
			flag = math.abs(localPoint.Y) <= halfSize.Y
				and Vector2.new(localPoint.X, localPoint.Z).Magnitude <= halfSize.X
		else
			flag = math.abs(localPoint.X) <= halfSize.X
				and math.abs(localPoint.Y) <= halfSize.Y
				and math.abs(localPoint.Z) <= halfSize.Z
		end
	end
	if flag ~= lastValue then
		lastValue = flag
		if fill then
			tween(fill, 0.25, { BackgroundTransparency = if flag then 0.38 else 0.55 })
		end
		if uiStroke then
			tween(uiStroke, 0.25, { Thickness = if flag then 9 else 7 })
		end
		if pointLight then
			tween(pointLight, 0.25, { Brightness = if flag then 1.8 else 1.1 })
		end
	end
	if flow then flow.Rotation = elapsed * 70 % 360 end
	if fill and not lastValue then
		fill.BackgroundTransparency = math.sin(elapsed * 2.2) * 0.04 + 0.55
	end
end)

local list = {}
local lastHudHidden = false

local function collect()
	local guiObjects = {}
	local mainHUD = PlayerGui:FindFirstChild("MainHUD")
	if mainHUD then
		for _, guiObject in ipairs(mainHUD:GetChildren()) do
			if guiObject:IsA("GuiObject") and guiObject.Visible then
				table.insert(guiObjects, guiObject)
			end
		end
	end

	local currencyHUD = PlayerGui:FindFirstChild("CurrencyHUD")
	if currencyHUD then
		for _, guiObject in ipairs(currencyHUD:GetChildren()) do
			if guiObject:IsA("GuiObject") and guiObject.Visible then
				table.insert(guiObjects, guiObject)
			end
		end
	end
	local quickInventory = PlayerGui:FindFirstChild("QuickInventory")
	if quickInventory then
		for _, guiObject in ipairs(quickInventory:GetChildren()) do
			if guiObject:IsA("GuiObject") and guiObject.Visible then
				table.insert(guiObjects, guiObject)
			end
		end
	end
	return guiObjects
end

local function setHudHidden(hudHidden: boolean)
	if hudHidden == lastHudHidden then return end
	lastHudHidden = hudHidden
	if hudHidden then
		table.clear(list)
		for _, obj in ipairs(collect()) do
			local position = obj.Position
			table.insert(list, { obj = obj, home = position })
			local screenGui = obj:FindFirstAncestorOfClass("ScreenGui")

			local udim
			if screenGui and screenGui.Name == "QuickInventory" then
				udim = UDim2.fromOffset(0, obj.AbsoluteSize.Y + 60)
			elseif obj.AnchorPoint.X >= 0.5 and obj.Position.X.Scale >= 0.5 then
				udim = UDim2.fromOffset(obj.AbsoluteSize.X + 60, 0)
			else
				udim = UDim2.fromOffset(-(obj.AbsoluteSize.X + 60), 0)
			end

			tween(obj, 0.3, { Position = position + udim }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end
	else
		for _, item in ipairs(list) do
			if item.obj.Parent then
				tween(item.obj, 0.35, { Position = item.home }, Enum.EasingStyle.Back)
			end
		end
		table.clear(list)
	end
end