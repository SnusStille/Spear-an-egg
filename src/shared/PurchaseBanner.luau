local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HudAssets = require(Shared:WaitForChild("HudAssets"))

local LocalPlayer = Players.LocalPlayer
local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(18, 18, 26)

local function holdFor(object): number
	return if object.kind == "error" then 2.4 else 1.6
end

local function passThrough(state)
	state.Active = false
	pcall(function() state.Interactable = false end)
end

local colors = { Color3.fromRGB(150, 240, 84), Color3.fromRGB(104, 214, 58), Color3.fromRGB(64, 176, 40) }
local colors2 = { Color3.fromRGB(255, 108, 98), Color3.fromRGB(232, 62, 58), Color3.fromRGB(186, 28, 38) }

local PurchaseBanner = {}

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
local function reduced()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end

local lastTime = -10
local function errorSound()
	if os.clock() - lastTime < 0.8 then return end
	lastTime = os.clock()

	pcall(function()
		require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UIFeedback")).Error()
	end)
end

local parent
local guiObject
local uiScale
local function scaleNow(): number
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local v = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	return math.min(
		math.max(HudAssets.Scale(viewportSize.Y) * 0.95, if v then 0.8 else 0.74),
		1.1,
		viewportSize.X * 0.9 / 440
	)
end
local function ensureGui()
	if parent and parent.Parent then return end

	parent = new(
		"ScreenGui",
		{ Name = "PurchaseBanners", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 12 },
		LocalPlayer.PlayerGui
	)
	guiObject = new("Frame", {
		Name = "Stack",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.fromOffset(440, 10),
		BackgroundTransparency = 1,
	}, parent)
	uiScale = new("UIScale", {}, guiObject)
	passThrough(guiObject)
end

local function stackTopPx()
	local playerGui = LocalPlayer.PlayerGui
	local globalRankHUD = playerGui:FindFirstChild("GlobalRankHUD")

	local y = GuiService:GetGuiInset().Y
	local v = (globalRankHUD and tonumber(globalRankHUD:GetAttribute("PopupY")) or 44) + scaleNow() * 6 - y
	local levelUpPops = playerGui:FindFirstChild("LevelUpPops")
	local levelUpPopsFrame = levelUpPops and levelUpPops:FindFirstChildOfClass("Frame")
	local levelUp = levelUpPopsFrame and levelUpPopsFrame:FindFirstChild("LevelUp")
	if levelUp and levelUp:IsA("GuiObject") and levelUp.Visible then
		v = math.max(v, levelUp.AbsolutePosition.Y + levelUp.AbsoluteSize.Y + 4)
	end
	local upgradeNotice = playerGui:FindFirstChild("UpgradeNotice")
	local area = upgradeNotice and upgradeNotice:FindFirstChild("Area")
	if area and area:IsA("GuiObject") and area:FindFirstChild("Notice") then
		v = math.max(v, area.AbsolutePosition.Y + area.AbsoluteSize.Y + 6)
	end

	local titleUnlockToast = playerGui:FindFirstChild("TitleUnlockToast")
	local titleUnlockToastArea = titleUnlockToast
		and titleUnlockToast:IsA("ScreenGui")
		and titleUnlockToast.Enabled
		and titleUnlockToast:FindFirstChild("Area")
	if titleUnlockToastArea and titleUnlockToastArea:IsA("GuiObject") then
		v = math.max(v, titleUnlockToastArea.AbsolutePosition.Y + titleUnlockToastArea.AbsoluteSize.Y + 4)
	end

	local rareHatchBanner = playerGui:FindFirstChild("RareHatchBanner")
	local rareHatchBannerArea = rareHatchBanner
		and rareHatchBanner:IsA("ScreenGui")
		and rareHatchBanner.Enabled
		and rareHatchBanner:FindFirstChild("Area")
	if
		rareHatchBannerArea
		and rareHatchBannerArea:IsA("GuiObject")
		and rareHatchBannerArea:FindFirstChild("Banner")
	then
		v = math.max(v, rareHatchBannerArea.AbsolutePosition.Y + rareHatchBannerArea.AbsoluteSize.Y + 6)
	end
	return v
end

local list = {}

local function successText(object)
	local data = object.data

	local text
	if object.kind == "machine" then
		text = ("%s upgraded to Lv %d!"):format(
			workspace:GetAttribute("Dimension") == "Corruption" and "Trainer" or "Machine",
			tonumber(data.level) or 0
		)
	elseif object.kind == "plot" then
		text = ("Plot upgraded to %d slots!"):format(tonumber(data.slots) or 0)
	elseif object.kind:sub(1, 6) == "robux:" then
		text = tostring(data.text or "Purchase complete!")
	else
		text = ("Upgraded to %s!"):format(tostring(data.name or "a new spear"))
	end
	if object.count > 1 then
		text ..= ('  <font color="#FFF27A">x%d</font>'):format(object.count)
	end
	return text
end

local function build(state)
	ensureGui()
	local holder = new("Frame", {
		Name = "Banner",
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(440, 50),
		BackgroundTransparency = 1,
		Rotation = 0.01,
	}, guiObject)
	local pop = new("UIScale", {}, holder)
	local group = new(
		"CanvasGroup",
		{ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1 },
		holder
	)
	local frame = new("Frame", {
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
	}, group)
	new("UICorner", { CornerRadius = UDim.new(0, 10) }, frame)
	local colors3 = if state.kind == "error" then colors2 else colors
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, colors3[1]),
			ColorSequenceKeypoint.new(0.5, colors3[2]),
			ColorSequenceKeypoint.new(1, colors3[3]),
		}),
	}, frame)
	new("UIStroke", { Thickness = 3, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame)
	local label = new("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.new(1, -24, 1, -6), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Font = FredokaOne, TextColor3 = white, TextSize = 28, TextScaled = true, RichText = true, Text = state.text,
		ZIndex = 2,
	}, frame)
	new("UITextSizeConstraint", { MaxTextSize = 28, MinTextSize = 14 }, label)
	new("UIStroke", { Thickness = 2.6, Color = color, LineJoinMode = Enum.LineJoinMode.Round }, label)
	state.holder = holder
	state.group = group
	state.pop = pop
	state.label = label
	passThrough(holder)
	passThrough(group)
	passThrough(frame)
	passThrough(label)
end

local function visibleCount()
	local count = 0
	for _, item in ipairs(list) do
		if item.state == "showing" or item.state == "leaving" then count += 1 end
	end
	return count
end

local function show(object)
	object.state = "showing"
	build(object)
	object.expireAt = os.clock() + holdFor(object)
	tween(object.group, 0.1, { GroupTransparency = 0 })
	local pop = object.pop
	if reduced() then
		pop.Scale = 1
	else
		pop.Scale = 0.6
		tween(pop, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	if object.kind == "error" then
		errorSound()
	end
end

local function pump()
	for _, item in ipairs(list) do
		if visibleCount() >= 2 then return end
		if item.state == "queued" then show(item) end
	end
end

local function leave(object)
	object.state = "leaving"
	if object.group then
		tween(object.group, 0.2, { GroupTransparency = 1 })
	end
	if object.pop and not reduced() then
		tween(object.pop, 0.2, { Scale = 0.9 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	task.delay(0.22, function()
		if object.holder then object.holder:Destroy() end
		local index = table.find(list, object)
		if index then table.remove(list, index) end
		pump()
	end)
end

local function bump(object)
	if object.state ~= "showing" then return end
	object.expireAt = os.clock() + holdFor(object)
	if object.label then object.label.Text = object.text end
	if object.pop and not reduced() then
		object.pop.Scale = math.max(object.pop.Scale, 1.07)
		tween(object.pop, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
	end
end

local function add(p)
	local count = 0
	for _, item in ipairs(list) do
		if item.state == "queued" then count += 1 end
	end
	if count >= 3 then
		for index, item in ipairs(list) do
			if item.state == "queued" and item.kind == "error" then
				table.remove(list, index)
				count -= 1
				break
			end
		end

		if count >= 3 then return end
	end
	table.insert(list, p)
	pump()
end

function PurchaseBanner.Success(kind: string, data)
	for _, item in ipairs(list) do
		if item.kind == kind and (item.state == "showing" or item.state == "queued") then
			item.count += 1
			for k, v in pairs(data) do
				item.data[k] = v
			end
			item.text = successText(item)
			bump(item)
			return
		end
	end
	local state = {
		key = kind,
		kind = kind,
		text = "",
		count = 1,
		data = table.clone(data),
		state = "queued",
		expireAt = 0,
	}
	state.text = successText(state)
	add(state)
end

function PurchaseBanner.Error(text: string)
	for _, item in ipairs(list) do
		if item.kind == "error" and item.text == text and (item.state == "showing" or item.state == "queued") then
			if item.state == "showing" and item.holder and not reduced() then
				local holder = item.holder
				task.spawn(function()
					for _, xOffset in ipairs({ 6, -5, 3, 0 }) do
						holder.Position = UDim2.new(0.5, xOffset, holder.Position.Y.Scale, holder.Position.Y.Offset)
						task.wait(0.03)
					end
				end)
			end
			bump(item)
			return
		end
	end
	add({ key = "error:" .. text, kind = "error", text = text, count = 1, data = {}, state = "queued", expireAt = 0 })
end

RunService.RenderStepped:Connect(function(dt: number)
	if #list == 0 then return end
	if uiScale then
		uiScale.Scale = scaleNow()
	end
	local now = os.clock()
	for _, item in ipairs(list) do
		if item.state == "showing" and now >= item.expireAt then leave(item) end
	end
	if not guiObject or not uiScale then return end
	local scale = uiScale.Scale
	local v = (stackTopPx() - guiObject.AbsolutePosition.Y) / scale
	local remaining = 1 - math.exp(-dt * 16)
	for _, item in ipairs(list) do
		local holder = item.holder
		if holder and (item.state == "showing" or item.state == "leaving") then
			local y = item.y or v + 10
			if item.state ~= "leaving" then
				y += (v - y) * remaining

				if y < v then y = v end
			end
			item.y = y
			holder.Position = UDim2.new(0.5, holder.Position.X.Offset, 0, y)
			v += 56
		end
	end
end)

if RunService:IsStudio() then
	LocalPlayer:GetAttributeChangedSignal("DebugPurchaseBanner"):Connect(function()
		local debugPurchaseBanner = LocalPlayer:GetAttribute("DebugPurchaseBanner")
		if type(debugPurchaseBanner) ~= "string" or debugPurchaseBanner == "" then return end
		LocalPlayer:SetAttribute("DebugPurchaseBanner", nil)
		if debugPurchaseBanner == "machine" then
			PurchaseBanner.Success("machine", { level = 5 })
		elseif debugPurchaseBanner == "plot" then
			PurchaseBanner.Success("plot", { slots = 12 })
		elseif debugPurchaseBanner == "spear" then
			PurchaseBanner.Success("spear", { name = "Venomthorn" })
		else
			PurchaseBanner.Error(debugPurchaseBanner)
		end
	end)
end

return PurchaseBanner