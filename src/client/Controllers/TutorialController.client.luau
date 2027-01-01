local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local SpearCatalog = require(Shared:WaitForChild("SpearCatalog"))
local TutorialGuideAssets = require(Shared:WaitForChild("TutorialGuideAssets"))
local PowerMeter = require(script.Parent:WaitForChild("ThrowModules"):WaitForChild("PowerMeter"))

local color = Color3.fromRGB(255, 206, 46)
local color2 = Color3.fromRGB(255, 240, 150)
local color3 = Color3.fromRGB(16, 14, 10)
local font = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Regular)

local list = {
	[1] = { text = 'Throw your <font color="#FFD23C">spear</font>!', target = "ThrowLine" },
	[2] = { text = nil, target = "ClaimReturn" },
	[3] = {
		text = 'Place your <font color="#FFD23C">animal</font> to earn <font color="#7CFF5A">Money</font>!',
		target = "Pen",
	},
	[4] = { text = 'Buy a <font color="#FFD23C">training machine</font>!', target = "MachineSign" },
	[5] = { text = '<font color="#FFD23C">Train</font> to get stronger!', target = "Machine" },

	[6] = {
		text = 'Buy a better <font color="#FFD23C">spear</font>!',
		target = "SpearShop",
		sub = 'Walk into the <font color="#6ED0FF">blue circle</font>!',
	},

	[7] = {
		text = 'Throw again with better <font color="#7CFF5A">Luck</font>!',
		target = "ThrowLine",
		sub = "The eggs you don't pick <font color=\"#FFD23C\">FUSE</font> into yours!",
	},
}

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function tween(instance, duration: number, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end
local function uiScale(): number
	return math.clamp(Workspace.CurrentCamera.ViewportSize.Y / 1000, 0.62, 1.1)
end
local function pg(): Instance?
	return LocalPlayer:FindFirstChildOfClass("PlayerGui")
end
local function popupY()
	local instance = pg()
	local globalRankHUD = instance and instance:FindFirstChild("GlobalRankHUD")

	local popupBaseY = globalRankHUD
		and (globalRankHUD:GetAttribute("PopupBaseY") or globalRankHUD:GetAttribute("PopupY"))
	return if type(popupBaseY) == "number" then popupBaseY else 40
end
local function stepNow(): number
	return tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0
end
local function aiming(): boolean
	return LocalPlayer:GetAttribute("ThrowMode") == "aiming"
end
local function throwWord(): string
	local v = PowerMeter.ThrowVerb and PowerMeter.ThrowVerb() or "TAP TO THROW!"
	if v:find("CLICK") then return "Click" end
	if v:find("R2") then return "Press R2" end
	return "Tap"
end

local screenGui = new("ScreenGui", {
	Name = "TutorialHUD", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 201,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Enabled = false,
}, LocalPlayer:WaitForChild("PlayerGui"))

local frame2 = new("Frame", {
	Name = "Holder", AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1,
	Size = UDim2.fromOffset(900, 100), Position = UDim2.new(0.5, 0, 0, 44),
}, screenGui)
local uiScale2 = new("UIScale", { Scale = 1 }, frame2)

local function slotAlpha(p, p2: number, duration: number)
	for _, guiObject in ipairs({ p.label, p.sub }) do
		local uiStroke = guiObject:FindFirstChildOfClass("UIStroke")
		if duration > 0 then
			tween(guiObject, duration, { TextTransparency = p2 })
			if uiStroke then
				tween(uiStroke, duration, { Transparency = p2 })
			end
		else
			guiObject.TextTransparency = p2
			if uiStroke then uiStroke.Transparency = p2 end
		end
	end
end
local function makeSlot(text: string, subText: string?)
	local slot = new("Frame", { Name = "Objective", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, frame2)
	local sc = new("UIScale", { Scale = 0.9 }, slot)

	local label = new("TextLabel", {
		Name = "Text", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 56), FontFace = font, RichText = true,
		Text = text, TextColor3 = Color3.new(1, 1, 1),
		TextSize = 47,
	}, slot)
	new("UIStroke", { Color = color3, Thickness = 4.4, LineJoinMode = Enum.LineJoinMode.Round }, label)
	local sub = new("TextLabel", {
		Name = "Sub", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 62), Size = UDim2.new(1, 0, 0, 32), FontFace = font, RichText = true,
		Text = subText or "", TextColor3 = Color3.fromRGB(246, 248, 255), TextSize = 27, Visible = subText ~= nil,
	}, slot)
	new("UIStroke", { Color = color3, Thickness = 3, LineJoinMode = Enum.LineJoinMode.Round }, sub)
	local slot2 = { slot = slot, sc = sc, label = label, sub = sub, text = text, subText = subText }
	slotAlpha(slot2, 1, 0)
	return slot2
end

local currentSlot
local function leave(currentSlot, flag: boolean)
	if not currentSlot then return end
	if flag then
		currentSlot.label.TextColor3 = Color3.fromRGB(150, 255, 120)
		tween(currentSlot.sc, 0.12, { Scale = 1.08 }, Enum.EasingStyle.Back)
		task.delay(0.16, function()
			slotAlpha(currentSlot, 1, 0.22)
			tween(currentSlot.slot, 0.22, { Position = UDim2.fromOffset(0, -18) })
			tween(currentSlot.sc, 0.22, { Scale = 0.94 })
		end)
		task.delay(0.42, function() currentSlot.slot:Destroy() end)
	else
		slotAlpha(currentSlot, 1, 0.14)
		tween(currentSlot.slot, 0.14, { Position = UDim2.fromOffset(0, -10) })
		task.delay(0.16, function() currentSlot.slot:Destroy() end)
	end
end
local function setObjective(text: string?, subText: string?, flag: boolean?)
	if currentSlot and currentSlot.text == text and currentSlot.subText == subText then return end
	if currentSlot and text and currentSlot.text == text then
		currentSlot.subText = subText
		currentSlot.sub.Text = subText or ""
		currentSlot.sub.Visible = subText ~= nil
		return
	end
	leave(currentSlot, flag == true)
	currentSlot = nil
	if not text then return end
	local slot = makeSlot(text, subText)
	currentSlot = slot
	local duration = if flag then 0.32 else 0.06
	slot.slot.Position = UDim2.fromOffset(0, 14)
	task.delay(duration, function()
		if currentSlot ~= slot then return end
		slotAlpha(slot, 0, 0.2)
		tween(slot.slot, 0.24, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint)
		tween(slot.sc, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	end)
end

local function setReserve(reserve: boolean)
	local instance = pg()
	local globalRankHUD = instance and instance:FindFirstChild("GlobalRankHUD")
	if not globalRankHUD then return end
	local tutorialReserve = if reserve then math.ceil(128 * uiScale2.Scale) else 0
	if globalRankHUD:GetAttribute("TutorialReserve") ~= tutorialReserve then
		globalRankHUD:SetAttribute("TutorialReserve", tutorialReserve)
	end
end
local v = 0
local function layoutHud(_: number?)
	uiScale2.Scale = uiScale()
	frame2.Position = UDim2.new(0.5, 0, 0, popupY() + 2)

	setReserve(v > 0)
end

local folder = new("Folder", { Name = "TutorialFx" }, Workspace)
local adornee = new(
	"Part",
	{
		Name = "MarkerAnchor",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
	},
	folder
)

local billboardGui = new("BillboardGui", {
	Name = "Marker", AlwaysOnTop = true, LightInfluence = 0, Size = UDim2.new(
		2.6 * TutorialGuideAssets.ArrowAspect,
		30,
		2.6,
		38
	),
	MaxDistance = 1500, Enabled = false,
	Adornee = adornee,
	ClipsDescendants = false,
}, adornee)
local imageLabel = new("ImageLabel", {
	Name = "Glow", BackgroundTransparency = 1, Image = TutorialGuideAssets.Glow, ImageColor3 = color, ImageTransparency = 0.45,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.55), Size = UDim2.fromScale(1.9, 1.6),
	ZIndex = 1,
}, billboardGui)
local uiScale3 = new("UIScale", { Scale = 1 }, new("ImageLabel", {
	Name = "Arrow", BackgroundTransparency = 1, Image = TutorialGuideAssets.Arrow, ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1),
	ZIndex = 2,
}, billboardGui))
local part = new("Part", {
	Name = "Ring",
	Anchored = true,
	CanCollide = false,
	CanQuery = false,
	CanTouch = false,
	CastShadow = false,
	Transparency = 1,
	Size = Vector3.new(7, 0.05, 7),
})

local decal = new("Decal", { Face = Enum.NormalId.Top, Texture = TutorialGuideAssets.Ring, Transparency = 0.25 }, part)
part.Parent = folder

local cframe = CFrame.new(0, -500, 0)
local list2 = {}
for i = 1, 46 do
	local part2 = new("Part", {
		Name = "Trail", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.new(2.6, 0.05, 2.6),
		CFrame = cframe,
	})
	local surfaceGui = new("SurfaceGui", {
		Face = Enum.NormalId.Top,
		SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
		CanvasSize = Vector2.new(128, 128),
		LightInfluence = 0,
		Brightness = 1.3,
		AlwaysOnTop = false,
	}, part2)
	local img = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = TutorialGuideAssets.Trail,
		Size = UDim2.fromScale(1, 1),
		Rotation = 90,
		ImageTransparency = 1,
	}, surfaceGui)
	part2.Parent = folder
	list2[i] = { part = part2, img = img }
end

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
local function groundAt0(x: number, z: number, p: number)
	local filterDescendantsInstances = { folder }
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then table.insert(filterDescendantsInstances, player.Character) end
	end
	for _, childName in ipairs({ "Effects", "PlacedPets", "Projectiles" }) do
		local child = Workspace:FindFirstChild(childName)
		if child then table.insert(filterDescendantsInstances, child) end
	end

	for _ = 1, 6 do
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances
		local raycastResult = Workspace:Raycast(Vector3.new(x, p + 6, z), Vector3.new(0, -16, 0), raycastParams)
		if not raycastResult then return nil end
		if raycastResult.Position.Y <= p + 1.2 then return raycastResult.Position.Y end
		table.insert(filterDescendantsInstances, raycastResult.Instance)
	end
	return nil
end

local dict = {}
local lastTime = 0
local function groundAt(x: number, z: number, y: number)
	if os.clock() - lastTime > 1.5 then
		lastTime = os.clock()
		table.clear(dict)
	end
	local text = math.round(x) .. "|" .. math.round(z) .. "|" .. math.round(y)
	local v = dict[text]
	if v == nil then
		v = groundAt0(x, z, y) or false
		dict[text] = v
	end
	return v or nil
end

local function myPlot()
	local petPlots = Workspace:FindFirstChild("PetPlots")
	if not petPlots then return nil end
	for _, child in ipairs(petPlots:GetChildren()) do
		if child:GetAttribute("OwnerUserId") == LocalPlayer.UserId then return child end
	end
	return nil
end

local function targetFor(kind: string, position: Vector3)
	if kind == "ThrowLine" then
		local map = Workspace:FindFirstChild("Map")
		local field = map and map:FindFirstChild("Field")
		local throwLine = field and field:FindFirstChild("ThrowLine")
		local throwZone = throwLine and throwLine:FindFirstChild("ThrowZone")
		if not throwZone then return nil, 0 end
		local x = throwZone.Size.X / 2 - 4
		local x2 = math.clamp(position.X, throwZone.Position.X - x, throwZone.Position.X + x)
		return Vector3.new(x2, throwZone.Position.Y - throwZone.Size.Y / 2, throwZone.Position.Z), 6
	end
	if kind == "SpearShop" then
		local map = Workspace:FindFirstChild("Map")
		local spearShop = map and map:FindFirstChild("SpearShop")
		local shopPad = spearShop and spearShop:FindFirstChild("ShopPad")
		return if shopPad then shopPad.Position else nil, 6
	end
	local child = myPlot()
	if kind == "Pen" then
		local petRoamArea = child and child:FindFirstChild("PetRoamArea")
		return
			if petRoamArea then Vector3.new(
				petRoamArea.Position.X,
				petRoamArea.Position.Y - petRoamArea.Size.Y / 2,
				petRoamArea.Position.Z
			) else nil,
			6
	elseif kind == "MachineSign" then
		local contents = child and child:FindFirstChild("Contents")
		local machineUpgradeSign = contents and contents:FindFirstChild("MachineUpgradeSign")
		if machineUpgradeSign and machineUpgradeSign:IsA("Model") then
			local cframe, size = machineUpgradeSign:GetBoundingBox()
			return Vector3.new(cframe.Position.X, cframe.Position.Y - size.Y / 2, cframe.Position.Z), size.Y + 2.5
		end
		local machineSignAnchor = child and child:FindFirstChild("MachineSignAnchor")
		return if machineSignAnchor then machineSignAnchor.Position else nil, 9
	elseif kind == "Machine" then
		local contents = child and child:FindFirstChild("Contents")
		local trainingStation = contents and contents:FindFirstChild("TrainingStation")
		local throwSpot = trainingStation and trainingStation:FindFirstChild("ThrowSpot")
		return if throwSpot then throwSpot.Position - Vector3.new(0, throwSpot.Size.Y / 2, 0) else nil, 7
	end
	return nil, 0
end

local screenGui2 = new("ScreenGui", {
	Name = "TutorialHudPointer", ResetOnSpawn = false, DisplayOrder = 200, IgnoreGuiInset = true, Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, LocalPlayer:WaitForChild("PlayerGui"))
local frame3 = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, screenGui2)
local frame4 = new("Frame", {
	Name = "Pointer",
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	Size = UDim2.fromOffset(64 * TutorialGuideAssets.ArrowAspect, 64),
}, frame3)
local imageLabel2 = new("ImageLabel", {
	BackgroundTransparency = 1, Image = TutorialGuideAssets.Glow, ImageColor3 = color, ImageTransparency = 0.5, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(2, 1.7),
	ZIndex = 1,
}, frame4)
local imageLabel3 = new("ImageLabel", {
	BackgroundTransparency = 1,
	Image = TutorialGuideAssets.Arrow,
	ScaleType = Enum.ScaleType.Fit,
	Size = UDim2.fromScale(1, 1),
	ZIndex = 2,
}, frame4)
local uiScale4 = new("UIScale", { Scale = 1 }, frame4)
frame4.ZIndex = 5

local guiObjects = {}
for i = 1, 4 do
	guiObjects[i] = new("Frame", {
		Name = "SpotDim",
		BackgroundColor3 = Color3.fromRGB(6, 8, 16),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 1,
		Visible = false,
	}, frame3)
end

local frame5 = new(
	"Frame",
	{ Name = "SpotRing", BackgroundTransparency = 1, Active = false, ZIndex = 2, Visible = false },
	frame3
)
local uiCorner = new("UICorner", { CornerRadius = UDim.new(0, 12) }, frame5)
local uiStroke = new(
	"UIStroke",
	{ Color = color, Thickness = 4, Transparency = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	frame5
)
local frame6 = new("Frame", {
	Name = "SpotGlow",
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 6, 1, 6),
	Position = UDim2.fromOffset(-3, -3),
	ZIndex = 2,
}, frame5)
local uiCorner2 = new("UICorner", { CornerRadius = UDim.new(0, 14) }, frame6)
local uiStroke2 = new(
	"UIStroke",
	{ Color = color2, Thickness = 8, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	frame6
)
local v2 = 0
local function spotlightOff()
	if v2 == 0 and not frame5.Visible then return end
	v2 = 0
	for _, guiObject in ipairs(guiObjects) do
		guiObject.Visible = false
		guiObject.BackgroundTransparency = 1
	end
	frame5.Visible = false
end
local function spotlight(
	absolutePosition: Vector2,
	absoluteSize: Vector2,
	absolutePosition2: Vector2,
	elapsed: number,
	dt: number
)
	v2 = math.min(1, v2 + (dt or 0.016) / 0.22)
	local frameAbsoluteSize = frame3.AbsoluteSize

	local xOffset = math.floor(absolutePosition.X - absolutePosition2.X - 7)
	local yOffset = math.floor(absolutePosition.Y - absolutePosition2.Y - 7)
	local x = math.ceil(absolutePosition.X - absolutePosition2.X + absoluteSize.X + 7)
	local y = math.ceil(absolutePosition.Y - absolutePosition2.Y + absoluteSize.Y + 7)
	local v = math.ceil(frameAbsoluteSize.X) + 40
	local v3 = math.ceil(frameAbsoluteSize.Y) + 40
	local list = {
		{ -20, -20, v, math.max(0, yOffset + 20) },
		{ -20, y, v, math.max(0, v3 - 20 - y) },
		{ -20, yOffset, math.max(0, xOffset + 20), y - yOffset },
		{ x, yOffset, math.max(0, v - 20 - x), y - yOffset },
	}
	local backgroundTransparency = 1 - v2 * 0
	for i, item in ipairs(list) do
		local guiObject = guiObjects[i]
		guiObject.Position = UDim2.fromOffset(item[1], item[2])
		guiObject.Size = UDim2.fromOffset(item[3], item[4])
		guiObject.BackgroundTransparency = backgroundTransparency
		guiObject.Visible = true
	end
	frame5.Position = UDim2.fromOffset(xOffset, yOffset)
	frame5.Size = UDim2.fromOffset(x - xOffset, y - yOffset)
	local offset = math.clamp(math.floor(math.min(absoluteSize.X, absoluteSize.Y) * 0.22), 8, 16)
	uiCorner.CornerRadius = UDim.new(0, offset)
	uiCorner2.CornerRadius = UDim.new(0, offset + 3)
	local v4 = math.sin(elapsed * 4) * 0.5 + 0.5
	uiStroke.Thickness = v4 * 1.6 + 3
	uiStroke.Transparency = 1 - v2 * (v4 * 0.3 + 0.7)
	uiStroke2.Transparency = 1 - v2 * (v4 * 0.2 + 0.12)
	frame5.Visible = true
end

local function guiVisible(instance): boolean
	local screenGui = instance:FindFirstAncestorOfClass("ScreenGui")
	if not screenGui or not screenGui.Enabled then return false end
	local guiObject = instance
	while guiObject and guiObject ~= screenGui do
		if guiObject:IsA("GuiObject") and not guiObject.Visible then return false end
		guiObject = guiObject.Parent
	end
	return instance.AbsoluteSize.X > 0
end
local function wantedSpear()
	local ownedSpears = LocalPlayer:FindFirstChild("OwnedSpears")
	local foundItem
	for _, item in ipairs(SpearCatalog.List) do
		local price = item.Price
		if
			type(price) == "number"
			and price > 0
			and not item.Limited
			and (not ownedSpears or not ownedSpears:FindFirstChild(item.Id))
			and (not foundItem or price < foundItem.Price)
		then
			foundItem = item
		end
	end
	return foundItem
end
local function shopApi(): Instance?
	local spearShopController = script.Parent:FindFirstChild("SpearShopController")
	return spearShopController and spearShopController:FindFirstChild("SpearShopApi")
end
local lastTime2 = 0
local button

local function guiTarget(kind: string)
	local instance = pg()
	if not instance then return nil, "" end
	if kind == "ClaimReturn" then
		local claimPrompt = instance:FindFirstChild("ClaimPrompt")
		if claimPrompt and claimPrompt:GetAttribute("ReturnOnly") then
			local returnToLine = claimPrompt:FindFirstChild("ReturnToLine", true)

			if returnToLine and returnToLine:IsA("GuiObject") then return returnToLine, "left" end
		end
		return nil, ""
	elseif kind == "StopButton" then
		local levelHUD = instance:FindFirstChild("LevelHUD")
		local stop = levelHUD and levelHUD:FindFirstChild("Stop", true)
		if stop and stop:IsA("GuiObject") then return stop, "top" end
		return nil, ""
	elseif kind == "ShopClose" then
		local spearShopGui = instance:FindFirstChild("SpearShopGui")
		local close = spearShopGui
			and spearShopGui:IsA("ScreenGui")
			and spearShopGui.Enabled
			and spearShopGui:FindFirstChild("Close", true)
		if close and close:IsA("GuiObject") then return close, "top" end
		return nil, ""
	elseif kind == "SpearsButton" then
		local spearShopGui = instance:FindFirstChild("SpearShopGui")
		if spearShopGui and spearShopGui:IsA("ScreenGui") and spearShopGui.Enabled then
			local foundItem = wantedSpear()
			local shopApi2 = shopApi()
			if foundItem and shopApi2 and os.clock() - lastTime2 > 0.6 then
				lastTime2 = os.clock()
				local success, result = pcall(function()
					return shopApi2:Invoke("Locate", foundItem.Id)
				end)
				button = if success and type(result) == "table" then result.button else nil
			end

			if button and button.Parent then return button, "bottom" end
			return nil, ""
		end
		button = nil
	end
	return nil, ""
end

v = 0
local startTime = os.clock()
local lastTime3 = os.clock()
local lastTime4 = os.clock()
local position
local lastValue = false
local connection

local function hideWorld()
	billboardGui.Enabled = false
	part.CFrame = cframe
	for _, item in ipairs(list2) do
		item.part.CFrame = cframe
	end
end

local function shopOpen()
	local instance = pg()
	local spearShopGui = instance and instance:FindFirstChild("SpearShopGui")
	return spearShopGui ~= nil and spearShopGui:IsA("ScreenGui") and spearShopGui.Enabled
end

local function unrelatedMenuOpen(p: number): boolean
	if ReplicatedStorage:GetAttribute("EventQuiet") == true then return true end
	if
		LocalPlayer:GetAttribute("OwnerShowUp") == true
		or LocalPlayer:GetAttribute("OwnerTextUp") == true
		or LocalPlayer:GetAttribute("OwnerRushUp") == true
		or LocalPlayer:GetAttribute("RewardCardOpen") == true
	then
		return true
	end
	local instance = pg()
	if not instance then return false end
	for _, childName in ipairs({
		"UpdateLogGui", "AnimalsGui", "PetIndexGui", "RobuxShopGui", "SettingsPanel", "LuckySpinGui",
		"TitlesGui", "TitleTryOn", "QuestsGui", "SellGui", "OfflineCashGui", "ThrowPowerGui",
		"DailyRewardsGui", "HunterGuildGui", "PadControls", "FeedbackGui", "StarterPackGui", "GiftGui",
	}) do
		local screenGui = instance:FindFirstChild(childName)
		if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then return true end
	end

	if shopOpen() and p ~= 6 and p ~= 7 then
		return true
	end
	return false
end
local function trainedEnough(): boolean
	return (tonumber(LocalPlayer:GetAttribute("Level")) or 1) >= 4
end

local function objectiveFor(key: number)
	local item = list[key]
	if not item then return nil, nil, nil, nil end
	local text = throwWord() == "Click" and "Click" or "Tap"

	if (key == 1 or key == 7) and aiming() then
		return nil, nil, nil, nil
	end
	if key == 2 then
		return nil, nil, nil, "ClaimReturn"
	elseif key == 5 then
		if LocalPlayer:GetAttribute("IsTraining") == true then
			if trainedEnough() then
				return
					"Great! " .. text .. " " .. '<font color="#FF6A5A">' .. "STOP" .. "</font>" .. "!",
					nil,
					nil,
					"StopButton"
			end

			return
				'Train to gain <font color="#6ED0FF">Power</font>!',
				'More <font color="#6ED0FF">Power</font> = farther throws!',
				nil,
				nil
		end
		return item.text, 'More <font color="#6ED0FF">Power</font> = farther throws!', "Machine", nil
	elseif key == 6 then
		if LocalPlayer:GetAttribute("IsTraining") == true then
			return
				"Great! " .. text .. " " .. '<font color="#FF6A5A">' .. "STOP" .. "</font>" .. " to continue!",
				'Or keep training for more <font color="#6ED0FF">Power</font>!',
				nil,
				"StopButton"
		end

		local ownedSpears = LocalPlayer:FindFirstChild("OwnedSpears")
		if ownedSpears and #ownedSpears:GetChildren() >= 2 then
			if shopOpen() then
				return 'Close the <font color="#FFD23C">shop</font>!', nil, nil, "ShopClose"
			end
			return list[7].text, nil, "ThrowLine", nil
		end
		local foundItem = wantedSpear()
		if shopOpen() and foundItem then
			return
				"Buy the " .. '<font color="#FFD23C">' .. tostring(foundItem.DisplayName or foundItem.Id) .. "</font>" .. "!",
				nil,
				nil,
				"SpearsButton"
		end

		return
			item.text,
			lastValue and 'Follow the <font color="#FFD23C">golden arrow</font>!' or item.sub,
			"SpearShop",
			nil
	elseif key == 7 then
		if shopOpen() then
			return 'Close the <font color="#FFD23C">shop</font>!', nil, nil, "ShopClose"
		end
		return item.text, nil, "ThrowLine", nil
	end
	local sub = item.sub
	if lastValue then sub = 'Follow the <font color="#FFD23C">golden arrow</font>!' end
	return item.text, sub, item.target, nil
end

local function frame(dt: number)
	if v <= 0 then return end
	layoutHud()
	local item = list[v]
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local isThrowing = LocalPlayer:GetAttribute("IsThrowing") == true
	local isTraining = LocalPlayer:GetAttribute("IsTraining") == true
	local throwMode = LocalPlayer:GetAttribute("ThrowMode")
	local v3 = isThrowing or isTraining or throwMode ~= nil and throwMode ~= "idle"
	local elapsed = os.clock() - startTime

	if humanoidRootPart then
		if position and (humanoidRootPart.Position - position).Magnitude > 1.5 then
			lastTime4 = os.clock()
		end
		position = humanoidRootPart.Position
	end
	local flag = not v3 and os.clock() - lastTime3 > 14 and os.clock() - lastTime4 > 6
	if flag ~= lastValue then lastValue = flag end

	local text, subText, v4, kind = objectiveFor(v)
	local result = unrelatedMenuOpen(v)
	if ReplicatedStorage:GetAttribute("EventQuiet") == true then
		v4 = nil
		kind = nil
		lastTime3 = os.clock()
	end
	if isThrowing or LocalPlayer:GetAttribute("InThrowCinematic") == true or result then
		text = nil
	end
	setObjective(text, subText)
	screenGui.Enabled = true

	local guiObject
	local kind2 = ""
	if kind and not result then guiObject, kind2 = guiTarget(kind) end
	if guiObject and guiVisible(guiObject) and (kind == "StopButton" or not isTraining) then
		local absolutePosition, absoluteSize = guiObject.AbsolutePosition, guiObject.AbsoluteSize

		local v5 = math.abs(math.sin(elapsed * 4.2)) * 12
		local scale = math.clamp(absoluteSize.Y / 64, 0.75, 1.3)
			* (if lastValue then math.sin(elapsed * 8) * 0.08 + 1 else 1)
		uiScale4.Scale = scale
		local frameAbsolutePosition = frame3.AbsolutePosition
		if kind2 == "left" then
			imageLabel3.Rotation = 90
			imageLabel2.Rotation = 90
			frame4.Position = UDim2.fromOffset(
				absolutePosition.X - frameAbsolutePosition.X + absoluteSize.X + scale * 38 + v5,
				absolutePosition.Y + 0 - frameAbsolutePosition.Y + absoluteSize.Y / 2
			)
		elseif kind2 == "bottom" then
			imageLabel3.Rotation = 180
			imageLabel2.Rotation = 180
			frame4.Position = UDim2.fromOffset(
				absolutePosition.X - frameAbsolutePosition.X + absoluteSize.X / 2,
				absolutePosition.Y + 0 - frameAbsolutePosition.Y + absoluteSize.Y + scale * 38 + v5
			)
		else
			imageLabel3.Rotation = 0
			imageLabel2.Rotation = 0
			frame4.Position = UDim2.fromOffset(
				absolutePosition.X - frameAbsolutePosition.X + absoluteSize.X / 2,
				absolutePosition.Y + 0 - frameAbsolutePosition.Y - scale * 38 - v5
			)
		end
		imageLabel2.ImageTransparency = math.sin(elapsed * 3) * 0.2 + 0.45
		if kind == "SpearsButton" or kind == "ShopClose" then
			spotlight(absolutePosition, absoluteSize, frameAbsolutePosition, elapsed, dt)
		else
			spotlightOff()
		end

		screenGui2.Enabled = true
	else
		spotlightOff()

		screenGui2.Enabled = false
	end

	if not item or not humanoidRootPart or not v4 or v3 or result then
		hideWorld()
		return
	end
	local humanoidRootPartPosition = humanoidRootPart.Position
	local vector, v5 = targetFor(v4, humanoidRootPartPosition)
	if not vector then
		hideWorld()
		return
	end
	local vector3 = Vector3.new(vector.X - humanoidRootPartPosition.X, 0, vector.Z - humanoidRootPartPosition.Z)
	local magnitude = vector3.Magnitude
	if magnitude < 6.5 then
		hideWorld()
		return
	end

	adornee.Position = vector + Vector3.new(0, v5 + math.abs(math.sin(elapsed * 3.1)) * 1, 0)
	uiScale3.Scale = if lastValue then math.sin(elapsed * 8) * 0.08 + 1.1 else 1
	imageLabel.ImageTransparency = math.sin(elapsed * 2.6) * 0.18 + 0.42
	billboardGui.Enabled = true

	local v6 = groundAt(vector.X, vector.Z, vector.Y + 1) or vector.Y
	local x = math.sin(elapsed * 2.4) * 0.5 + 6.5
	part.Size = Vector3.new(x, 0.05, x)
	part.CFrame = CFrame.new(vector.X, v6 + 0.08, vector.Z) * CFrame.Angles(0, elapsed * 0.6, 0)
	decal.Transparency = (math.sin(elapsed * 2.4) * 0.5 + 0.5) * 0.2 + 0.2

	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local y = humanoidRootPartPosition.Y - (if humanoid then humanoid.HipHeight else 2) - humanoidRootPart.Size.Y / 2

	if magnitude < 7.5 then
		for _, item2 in ipairs(list2) do
			item2.part.CFrame = cframe
		end
		return
	end
	local unit = vector3.Unit
	local remainder = elapsed * 6 % 3.3
	local v7 = magnitude - 2.8 - 4.2
	local v8 = y
	for i, item2 in ipairs(list2) do
		local sum = (i - 1) * 3.3 + remainder
		if sum > v7 then
			item2.part.CFrame = cframe
		else
			local v9 = 2.8 + sum
			local x2 = humanoidRootPartPosition.X + unit.X * v9
			local z = humanoidRootPartPosition.Z + unit.Z * v9
			local v10 = groundAt(x2, z, v8) or v8
			v8 = v10
			local vector3_2 = Vector3.new(x2, v10 + 0.12, z)
			item2.part.CFrame = CFrame.lookAt(vector3_2, vector3_2 + unit)

			local clamped = math.clamp(math.min(sum / 2.4, (v7 - sum) / 2.4, 1), 0, 1)
			local v11 = (math.sin(elapsed * 5 - v9 * 0.45) * 0.5 + 0.5) * 0.12
			item2.img.ImageTransparency = 1 - clamped * (v11 + 0.78)
		end
	end
end

local valuesByKey = {}

local function remember(instance, propertyName: string, p)
	local value = valuesByKey[instance]
	if not value then
		value = {}
		valuesByKey[instance] = value
	end
	if value[propertyName] == nil then
		local list = { instance[propertyName] }
		value[propertyName] = list
		local success, result = pcall(function()
			return instance:GetPropertyChangedSignal(propertyName)
		end)
		if success and result then
			list[2] = result:Connect(function()
				local entry = instance[propertyName]
				if entry ~= p and valuesByKey[instance] and valuesByKey[instance][propertyName] == list then
					list[1] = entry
					pcall(function() instance[propertyName] = p end)
				end
			end)
		end
	end
	if instance[propertyName] ~= p then pcall(function() instance[propertyName] = p end) end
end

local function ownerScreenOn(adornee): boolean
	local instance = pg()
	if not instance or not adornee then return false end
	for _, surfaceGui in ipairs(instance:GetChildren()) do
		if surfaceGui:IsA("SurfaceGui") and surfaceGui.Adornee == adornee then return true end
	end
	return false
end
local function release(surfaceGui)
	local value = valuesByKey[surfaceGui]
	if not value then return end
	valuesByKey[surfaceGui] = nil
	for k, v in pairs(value) do
		if v[2] then v[2]:Disconnect() end
		local v3 = v[1]
		if k == "Enabled" and surfaceGui.Name == "IdleScreen" and surfaceGui:IsA("SurfaceGui") then
			v3 = not ownerScreenOn(surfaceGui.Parent)
		end
		if (k == "Scale" or k == "LocalTransparencyModifier") and type(v3) == "number" then
			pcall(function()
				tween(surfaceGui, 0.25, { [k] = v3 })
			end)
		else
			pcall(function() surfaceGui[k] = v3 end)
		end
	end
end
local function releaseUnder(ancestor)
	for instance in pairs(valuesByKey) do
		if instance == ancestor or instance:IsDescendantOf(ancestor) then release(instance) end
	end
end
local function restoreAll()
	for k in pairs(valuesByKey) do
		release(k)
	end
end
local function hideModel(upgradeSign)
	for _, descendant in ipairs(upgradeSign:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			remember(descendant, "LocalTransparencyModifier", 1)
		elseif descendant:IsA("SurfaceGui") or descendant:IsA("BillboardGui") or descendant:IsA("ProximityPrompt") then
			remember(descendant, "Enabled", false)
		elseif descendant:IsA("ClickDetector") then
			remember(descendant, "MaxActivationDistance", 0)
		end
	end
end
local function applyDistractions(p: number)
	local instance = pg()
	if not instance then return end
	local child = myPlot()

	local globalRankHUD = instance:FindFirstChild("GlobalRankHUD")
	if globalRankHUD and globalRankHUD:IsA("ScreenGui") then
		remember(globalRankHUD, "Enabled", false)
	end

	local mainHUD = instance:FindFirstChild("MainHUD")
	if mainHUD then
		-- Keep Shop accessible. The tutorial already pauses while RobuxShopGui is open.
		for _, guiObject in ipairs(mainHUD:GetDescendants()) do
			if
				guiObject:IsA("GuiObject")
				and (
					guiObject.Name == "RewardBadge"
					or guiObject.Name == "NewBadge"
					or guiObject:GetAttribute("AttentionBadge") == true
				)
			then
				local bounce = guiObject:FindFirstChild("Bounce")
					or new("UIScale", { Name = "Bounce", Scale = 1 }, guiObject)
				remember(bounce, "Scale", 0)
			end
		end
	end

	local upgradeSign = child and child:FindFirstChild("UpgradeSign", true)
	if upgradeSign then hideModel(upgradeSign) end
	local upgradeScreen_Plot = instance:FindFirstChild("UpgradeScreen_Plot")
	if upgradeScreen_Plot then remember(upgradeScreen_Plot, "Enabled", false) end

	local machineUpgradeSign = child and child:FindFirstChild("MachineUpgradeSign", true)
	local upgradeScreen_Machine = instance:FindFirstChild("UpgradeScreen_Machine")
	if p == 4 then
		if machineUpgradeSign then releaseUnder(machineUpgradeSign) end
		if upgradeScreen_Machine then
			release(upgradeScreen_Machine)
			local robux = upgradeScreen_Machine:FindFirstChild("Robux", true)
			if robux and robux:IsA("GuiObject") then remember(robux, "Visible", false) end
		end
	else
		if machineUpgradeSign then hideModel(machineUpgradeSign) end
		if upgradeScreen_Machine then remember(upgradeScreen_Machine, "Enabled", false) end
	end
end
local thread
local function startDistractions()
	if thread then return end
	thread = task.spawn(function()
		while v > 0 do
			pcall(applyDistractions, v)
			task.wait(0.3)
		end
		thread = nil
	end)
end

local done = false
local function preloadShop()
	if done then return end
	done = true
	task.delay(2.5, function()
		local instance = pg()
		local spearShopGui = instance and instance:WaitForChild("SpearShopGui", 120)
		if not spearShopGui then return end
		local idSet = {}
		for i, item in ipairs(SpearCatalog.List) do
			if i > 4 then
				break
			end
			idSet[item.Id] = true
		end
		local guiObjects = {}
		for _, guiObject in ipairs(spearShopGui:GetDescendants()) do
			if (guiObject:IsA("ImageLabel") or guiObject:IsA("ImageButton")) and guiObject.Image ~= "" then
				local scrollingFrame = guiObject:FindFirstAncestorOfClass("ScrollingFrame")
				if scrollingFrame then
					local currentGuiObject = guiObject
					while currentGuiObject and currentGuiObject.Parent ~= scrollingFrame do
						currentGuiObject = currentGuiObject.Parent
					end
					if currentGuiObject and idSet[currentGuiObject.Name] then
						table.insert(guiObjects, guiObject)
					end
				else
					table.insert(guiObjects, guiObject)
				end
			end
		end

		pcall(function() game:GetService("ContentProvider"):PreloadAsync(guiObjects) end)
	end)
end

local function raidOn(): boolean
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	for _, attributeName in ipairs({ "EventPrep", "AdminEvent" }) do
		local attribute = ReplicatedStorage:GetAttribute(attributeName)
		if attribute ~= nil and attribute ~= false and attribute ~= "" then return true end
	end
	return false
end
local function showStep(key: number)
	if key > 0 and (raidOn() or LocalPlayer:GetAttribute("InFarm") or LocalPlayer:GetAttribute("RealmPreview")) then
		screenGui.Enabled = false
		pcall(function() screenGui2.Enabled = false end)
		pcall(hideWorld)
		if connection then
			connection:Disconnect()
			connection = nil
		end
		return
	end
	local v3 = v
	v = key
	lastTime3 = os.clock()
	lastValue = false
	if key <= 0 or not list[key] then
		setObjective(nil, nil, v3 > 0)
		hideWorld()
		screenGui2.Enabled = false
		task.delay(0.5, function()
			if v <= 0 then screenGui.Enabled = false end
		end)
		if connection then
			connection:Disconnect()
			connection = nil
		end
		setReserve(false)

		if v3 > 0 then
			task.delay(12, function()
				if v <= 0 then
					restoreAll()
				end
			end)
			return
		end
		restoreAll()
		return
	end
	screenGui.Enabled = true
	layoutHud()
	pcall(applyDistractions, key)
	startDistractions()
	preloadShop()

	if v3 > 0 and v3 < key then
		pcall(UIFeedback.Play, "Popup", 1.15)
		local text, subText = objectiveFor(key)
		setObjective(text, subText, true)
	end
	connection = connection or RunService.RenderStepped:Connect(frame)
end

LocalPlayer:GetAttributeChangedSignal("InFarm"):Connect(function() showStep(stepNow()) end)
LocalPlayer:GetAttributeChangedSignal("RealmPreview"):Connect(function()
	showStep(stepNow())
end)
LocalPlayer:GetAttributeChangedSignal("TutorialStep"):Connect(function()
	showStep(stepNow())
end)
for _, attributeName in ipairs({ "EventPrep", "AdminEvent" }) do
	game:GetService("ReplicatedStorage")
		:GetAttributeChangedSignal(attributeName)
		:Connect(function()
			showStep(stepNow())
		end)
end
showStep(stepNow())
Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	layoutHud()
end)

LocalPlayer:GetAttributeChangedSignal("TutorialGift"):Connect(function()
	local tutorialGift = LocalPlayer:GetAttribute("TutorialGift")
	if type(tutorialGift) ~= "number" or tutorialGift <= 0 then return end
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 86), Size = UDim2.new(1, 0, 0, 30), FontFace = font,
		Text = "+" .. NumberFormat.Money(tutorialGift), TextColor3 = Color3.fromRGB(110, 255, 120),
		TextSize = 30,
	}, frame2)
	new("UIStroke", { Color = Color3.fromRGB(16, 60, 20), Thickness = 2.6 }, textLabel)
	local uiScale5 = new("UIScale", { Scale = 0.5 }, textLabel)
	tween(uiScale5, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	pcall(UIFeedback.Play, "Purchase")
	task.delay(2.4, function()
		tween(textLabel, 0.4, { TextTransparency = 1, Position = UDim2.fromOffset(0, 70) })
		local uiStroke = textLabel:FindFirstChildOfClass("UIStroke")
		if uiStroke then
			tween(uiStroke, 0.4, { Transparency = 1 })
		end
		task.delay(0.45, function() textLabel:Destroy() end)
	end)
end)

local TutorialDone = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("TutorialDone", 30)
local function completePopup()
	pcall(restoreAll)
	setReserve(false)
	local screenGui = new(
		"ScreenGui",
		{
			Name = "TutorialComplete",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			DisplayOrder = 40,
		},
		LocalPlayer:WaitForChild("PlayerGui")
	)
	local frame7 = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.3),
		Size = UDim2.fromOffset(820, 96),
		BackgroundTransparency = 1,
	}, screenGui)
	new("UIScale", { Scale = math.min(uiScale(), Workspace.CurrentCamera.ViewportSize.X * 0.92 / 820) }, frame7)
	local frame8 = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, frame7)
	local uiScale5 = new("UIScale", { Scale = 0.45 }, frame8)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), FontFace = font, Text = "TUTORIAL COMPLETED!",
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 74,
		TextTransparency = 1,
		ZIndex = 3,
	}, frame8)
	local uiGradient = new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromRGB(255, 251, 160), Color3.fromRGB(255, 190, 24)),
	}, textLabel)
	local uiStroke = new("UIStroke", {
		Color = color3,
		Thickness = 6.5,
		LineJoinMode = Enum.LineJoinMode.Round,
		Transparency = 1,
	}, textLabel)
	tween(textLabel, 0.12, { TextTransparency = 0 })
	tween(uiStroke, 0.12, { Transparency = 0 })
	tween(uiScale5, 0.42, { Scale = 1 }, Enum.EasingStyle.Back)
	frame8.Rotation = -4
	tween(frame8, 0.5, { Rotation = 0 }, Enum.EasingStyle.Back)
	local textLabel2
	local uiStroke3

	local foundItem = wantedSpear()
	if foundItem and type(foundItem.Price) == "number" then
		textLabel2 = new("TextLabel", {
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 6), Size = UDim2.new(1, 0, 0, 40),
			FontFace = font, RichText = true, TextSize = 34, TextColor3 = Color3.new(1, 1, 1), TextTransparency = 1, ZIndex = 3,
			Text = "Next goal: earn "
				.. '<font color="#7CFF5A">' .. NumberFormat.Money(foundItem.Price) .. "</font>"
				.. " for the "
				.. '<font color="#FFD23C">' .. tostring(foundItem.DisplayName or foundItem.Id) .. "</font>"
				.. "!",
		}, frame8)
		uiStroke3 = new("UIStroke", {
			Color = color3,
			Thickness = 3.4,
			LineJoinMode = Enum.LineJoinMode.Round,
			Transparency = 1,
		}, textLabel2)
		task.delay(0.35, function()
			if textLabel2 and textLabel2.Parent then
				tween(textLabel2, 0.25, { TextTransparency = 0 })
			end
			if uiStroke3 and uiStroke3.Parent then
				tween(uiStroke3, 0.25, { Transparency = 0 })
			end
		end)
	end

	uiGradient.Offset = Vector2.new(0, -0.15)
	tween(uiGradient, 0.9, { Offset = Vector2.new(0, 0.1) }, Enum.EasingStyle.Sine)
	pcall(UIFeedback.Play, "LevelUp")

	local colors = { color, color2, Color3.fromRGB(255, 226, 110), Color3.fromRGB(255, 250, 220) }
	for i = 1, 14 do
		local randomValue = math.random(8, 14)
		local frame9 = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, BackgroundColor3 = colors[i % #colors + 1], Rotation = 45,
			Size = UDim2.fromOffset(randomValue, randomValue), Position = UDim2.new(
				0.5,
				math.random(-300, 300),
				0.5,
				math.random(-16, 16)
			),
			ZIndex = 2,
		}, frame7)
		new("UICorner", { CornerRadius = UDim.new(0, 2) }, frame9)
		local angle = math.rad(i / 14 * 360 + math.random(-12, 12))
		local randomValue2 = math.random(40, 95)
		task.delay(i % 4 * 0.03 + 0.08, function()
			tween(frame9, 0.75, {
				Position = frame9.Position
					+ UDim2.fromOffset(math.cos(angle) * randomValue2 * 1.6, math.sin(angle) * randomValue2),
				Rotation = 45 + math.random(120, 260),
			}, Enum.EasingStyle.Quad)
			task.delay(
				0.35,
				function()
					tween(frame9, 0.4, { BackgroundTransparency = 1, Size = UDim2.fromOffset(3, 3) })
				end
			)
		end)
		task.delay(1.3, function() frame9:Destroy() end)
	end

	task.delay(if textLabel2 then 3.6 else 2.3, function()
		tween(frame7, 0.35, { Position = UDim2.new(0.5, 0, 0.3, -22) })
		tween(uiScale5, 0.35, { Scale = 0.92 })
		tween(textLabel, 0.32, { TextTransparency = 1 })
		tween(uiStroke, 0.32, { Transparency = 1 })
		if textLabel2 then
			tween(textLabel2, 0.32, { TextTransparency = 1 })
		end
		if uiStroke3 then
			tween(uiStroke3, 0.32, { Transparency = 1 })
		end
		task.delay(0.4, function() screenGui:Destroy() end)
	end)
end
if TutorialDone then
	TutorialDone.OnClientEvent:Connect(function()
		local elapsed = 0
		while LocalPlayer:GetAttribute("IsThrowing") == true and elapsed < 30 do
			elapsed += task.wait(0.2)
		end
		task.wait(0.9)
		local elapsed2 = 0
		while LocalPlayer:GetAttribute("CatchBannerBusy") == true and elapsed2 < 12 do
			elapsed2 += task.wait(0.2)
		end
		completePopup()
	end)
end