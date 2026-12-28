local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local EconomyConfig = require(Shared:WaitForChild("EconomyConfig"))
local NoticeBanner = require(Shared:WaitForChild("NoticeBanner"))
require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MachineUpgrade = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("MachineUpgrade")
local UpgradeStationUI = require(Shared:WaitForChild("UpgradeStationUI"))
local ProductCatalog = require(Shared:WaitForChild("ProductCatalog"))
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(14, 14, 26)
local Abbreviate = NumberFormat.Abbreviate
local UpgradeNotice = require(Shared:WaitForChild("UpgradeNotice"))
local NotificationQueue = require(Shared:WaitForChild("NotificationQueue"))

local PurchaseBanner = require(Shared:WaitForChild("PurchaseBanner"))

local function money(machineCost: number)
	local success, result = pcall(NumberFormat.Money, machineCost)
	return if success and type(result) == "string" then result else "$" .. Abbreviate(machineCost)
end
local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function tw(instance, duration: number, goal, p, p2)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween:Play()
	return tween
end
local function corner(frame, offset: number)
	new("UICorner", { CornerRadius = UDim.new(0, offset) }, frame)
end
local function vgrad(frame, color: Color3, color2: Color3)
	return new("UIGradient", { Rotation = 90, Color = ColorSequence.new(color, color2) }, frame)
end
local function label(frame, text: string, textSize: number, textColor: Color3, thickness: number, items)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = text,
		TextSize = textSize,
		TextColor3 = textColor,
		ZIndex = 5,
	}, frame)
	if thickness > 0 then
		new("UIStroke", { Thickness = thickness, Color = color, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
	end
	if items then
		for k, item in pairs(items) do
			textLabel[k] = item
		end
	end
	return textLabel
end

local function machineLevel()
	return LocalPlayer:GetAttribute("MachineLevel") or 1
end
local function cash()
	return LocalPlayer:GetAttribute("Money") or 0
end
local function myStation()
	for _, model in ipairs(CollectionService:GetTagged("TrainingStation")) do
		if
			model:IsA("Model")
			and model:GetAttribute("OwnerUserId") == LocalPlayer.UserId
			and model:IsDescendantOf(Workspace)
		then
			return model
		end
	end
	return nil
end
local function mySign()
	local model = myStation()
	local machineUpgradeSign = model and model.Parent and model.Parent:FindFirstChild("MachineUpgradeSign")
	return if machineUpgradeSign and machineUpgradeSign:IsA("Model") then machineUpgradeSign else nil
end

local screenGui = new(
	"ScreenGui",
	{ Name = "MachineUpgrade", ResetOnSpawn = false, DisplayOrder = 8, IgnoreGuiInset = true },
	LocalPlayer:WaitForChild("PlayerGui")
)
local frame = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 44),
	Size = UDim2.fromOffset(540, 280),
	BackgroundTransparency = 1,
}, screenGui)
local uiScale = new("UIScale", {}, frame)
local function fit()
	uiScale.Scale = HudAssets.Scale(Workspace.CurrentCamera.ViewportSize.Y) * 0.72
	local globalRankHUD = LocalPlayer.PlayerGui:FindFirstChild("GlobalRankHUD")
	local popupY = globalRankHUD and tonumber(globalRankHUD:GetAttribute("PopupY")) or 44
	frame.Position = UDim2.new(0.5, 0, 0, popupY)
end
fit()
Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
task.delay(2, fit)

task.spawn(function()
	local globalRankHUD = LocalPlayer.PlayerGui:WaitForChild("GlobalRankHUD", 30)
	if globalRankHUD then
		globalRankHUD:GetAttributeChangedSignal("PopupY"):Connect(fit)
		fit()
	end
end)

local debounce = false
local v = 0
local endTime = 0

local function toast(text: string, flag: boolean)
	local frame2 = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(270, 0),
		Size = UDim2.fromOffset(520, 52),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, frame)
	corner(frame2, 12)
	if flag then
		vgrad(frame2, Color3.fromRGB(150, 240, 90), Color3.fromRGB(56, 172, 52))
	else
		vgrad(frame2, Color3.fromRGB(255, 120, 110), Color3.fromRGB(200, 40, 56))
	end
	new("UIStroke", { Thickness = 3.5, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame2)
	label(frame2, text, 28, white, 3, { Size = UDim2.fromScale(1, 1), ZIndex = 3 })
	local uiScale = new("UIScale", { Scale = 0.6 }, frame2)
	tw(uiScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(2.6, function()
		tw(uiScale, 0.2, { Scale = 0.8 })
		tw(frame2, 0.2, { BackgroundTransparency = 1 })
		for _, descendant in ipairs(frame2:GetDescendants()) do
			if descendant:IsA("TextLabel") then
				tw(descendant, 0.2, { TextTransparency = 1 })
			elseif descendant:IsA("UIStroke") then
				tw(descendant, 0.2, { Transparency = 1 })
			end
		end
		task.delay(0.22, function() frame2:Destroy() end)
	end)
end

local color2 = Color3.fromRGB(80, 225, 255)
local upgradeStationUI
local function ringBurst(cframe: CFrame, y: number, y2: number, color: Color3, duration: number)
	task.delay(duration, function()
		local part = new("Part", {
			Name = "UpgradeRing", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
			Material = Enum.Material.Neon, Color = color, Shape = Enum.PartType.Cylinder, Transparency = 0.15,
			Size = Vector3.new(0.12, y, y), CFrame = cframe * CFrame.Angles(0, 0, math.rad(90)),
		}, Workspace)
		tw(part, 0.55, { Size = Vector3.new(0.06, y2, y2), Transparency = 1 }, Enum.EasingStyle.Quart)
		Debris:AddItem(part, 0.7)
	end)
end
local function sparkle()
	local model = myStation()
	local instance = mySign()
	if model then
		local cframe, size = model:GetBoundingBox()
		local cframe2 = CFrame.new(cframe.Position.X, cframe.Position.Y - size.Y / 2 + 0.35, cframe.Position.Z)
		local max = math.max(size.X, size.Z)
		ringBurst(cframe2, max * 0.55, max * 1.15, color2, 0)
		ringBurst(cframe2 + Vector3.new(0, 1.6, 0), max * 0.35, max * 0.8, Color3.fromRGB(170, 245, 255), 0.08)
		local part = new("Part", {
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Transparency = 1,
			Size = Vector3.new(size.X * 0.6, 1, size.Z * 0.6),
			CFrame = cframe2 + Vector3.new(0, size.Y * 0.5, 0),
		}, Workspace)
		local particleEmitter = new("ParticleEmitter", {
			Shape = Enum.ParticleEmitterShape.Box, Rate = 0, Lifetime = NumberRange.new(0.5, 0.85), Speed = NumberRange.new(9, 15),
			SpreadAngle = Vector2.new(40, 40), EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -26, 0), Drag = 1.6, Texture = "rbxasset://textures/particles/sparkles_main.dds",
			LightEmission = 0.6,

			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0) }),
			Color = ColorSequence.new(Color3.fromRGB(210, 250, 255), color2),
		}, part)
		particleEmitter:Emit(28)
		Debris:AddItem(part, 1.4)
	end
	if instance then
		for _, part in ipairs(instance:GetDescendants()) do
			if part:IsA("BasePart") and part.Material == Enum.Material.Neon then
				local color = part.Color
				part.Color = Color3.new(1, 1, 1)
				tw(part, 0.45, { Color = color })
			end
		end
	end
	if upgradeStationUI then upgradeStationUI:celebrate() end
end

local function buy()
	if debounce then return end
	local machineLevel2 = machineLevel()
	if machineLevel2 >= EconomyConfig.Machine.MaxLevel then
		PurchaseBanner.Error("Machine fully upgraded!")
		return
	end
	debounce = true
	local success, result = pcall(function() return MachineUpgrade:InvokeServer("Buy") end)
	debounce = false
	if success and type(result) == "table" and result.ok then
		local level = tonumber(result.level) or machineLevel2 + 1
		UIFeedback.PlayUpgrade()
		pcall(UIFeedback.Play, "Purchase")
		sparkle()
		v = math.max(v, level)
		endTime = os.clock() + 4

		PurchaseBanner.Success("machine", { level = level })
	else
		local reason
		if success and type(result) == "table" and type(result.reason) == "string" then
			reason = result.reason
		else
			reason = "Try again"
		end
		if upgradeStationUI then upgradeStationUI:fail() end
		if reason:lower():find("money") then
			PurchaseBanner.Error("Not enough money!")
		else
			PurchaseBanner.Error(reason:lower():find("max") and "Machine fully upgraded!" or "Can't upgrade right now!")
		end
	end
end

local function machinePicture(guiObject, p: number?)
	local viewportFrame = new("ViewportFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(150, 150, 166),
		LightColor = Color3.fromRGB(255, 252, 244),
		LightDirection = Vector3.new(-0.45, -1, -0.75),
		ZIndex = 4,
	}, guiObject)
	local visual
	if p then
		local success, result = pcall(function()
			return (EconomyConfig.MachineName(p):gsub(" Trainer$", ""))
		end)
		local machineTiers = ReplicatedStorage:FindFirstChild("Assets")
			and ReplicatedStorage.Assets:FindFirstChild("MachineTiers")
		visual = success and machineTiers and machineTiers:FindFirstChild(result) or nil
	end
	if not visual then
		local model = myStation()
		visual = model and (model:FindFirstChild("Visual") or model:FindFirstChildWhichIsA("Model"))
	end
	if not visual then return end
	local visualClone = visual:Clone()
	for _, descendant in ipairs(visualClone:GetDescendants()) do
		if
			descendant:IsA("Script")
			or descendant:IsA("LocalScript")
			or descendant:IsA("Sound")
			or descendant:IsA("ParticleEmitter")
			or descendant:IsA("BillboardGui")
		then
			descendant:Destroy()
		end
	end

	for _, part in ipairs(visualClone:GetDescendants()) do
		if part:IsA("BasePart") and part.Transparency >= 0.99 then part:Destroy() end
	end
	visualClone:PivotTo(CFrame.new())
	visualClone.Parent = viewportFrame
	local currentCamera = new("Camera", { FieldOfView = 30 }, viewportFrame)
	local cframe, size = visualClone:GetBoundingBox()
	local target = cframe.Position + Vector3.new(0, size.Y * 0.04, 0)
	local unit = Vector3.new(0.62, 0.34, 1).Unit
	local cframe2 = CFrame.lookAt(target + unit, target)

	local clamped = 1
	local success, result = pcall(function() return guiObject.AbsoluteSize end)
	if success and result and result.Y > 0 then
		clamped = math.clamp(result.X / result.Y, 0.6, 2.4)
	end
	local v = 0
	for _, v2 in ipairs({ -0.5, 0.5 }) do
		for _, v3 in ipairs({ -0.5, 0.5 }) do
			for _, v4 in ipairs({ -0.5, 0.5 }) do
				local worldPoint = cframe:PointToWorldSpace(Vector3.new(size.X * v2, size.Y * v3, size.Z * v4))
				local localPoint = cframe2:PointToObjectSpace(worldPoint)

				v = math.max(
					v,
					math.abs(localPoint.Y) / 0.2679491924311227 + localPoint.Z + 1,
					math.abs(localPoint.X) / (clamped * 0.2679491924311227) + localPoint.Z + 1
				)
			end
		end
	end
	currentCamera.CFrame = CFrame.lookAt(target + unit * (v * 0.97), target)
	viewportFrame.CurrentCamera = currentCamera
end

local PowerConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("PowerConfig"))
local directPower = PowerConfig.DirectPower == true
local TrainingConfig = require(
	game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("TrainingConfig")
)

local function machineGain(p: number)
	if not directPower then return EconomyConfig.MachineXP(p) end
	local machine = TrainingConfig.GetMachine(p)
	local clamped
	if machine and machine.Interval and machine.Interval > 0 then
		clamped = math.clamp((machine.ThrowInterval or machine.Interval) / machine.Interval, 0.05, 1)
	else
		clamped = 1
	end
	local trainPowerMult = tonumber(game:GetService("Players").LocalPlayer:GetAttribute("TrainPowerMult")) or 1
	return math.max(1, math.floor(PowerConfig.PerHitAt(p) * clamped * trainPowerMult + 0.5))
end

local text = directPower and "Power per hit" or "XP per throw"
local unit = directPower and "Power / hit" or "XP / throw"

local function xpGainText(p: number): string
	local v = if p - 1 >= 1 then machineGain(p - 1) else 0
	local machineGain2 = machineGain(p)
	if v > 0 then
		local ratio = machineGain2 / v
		if ratio >= 1.05 then
			local v2 = if ratio >= 10 then Abbreviate(math.floor(ratio)) else (("%.1f"):format(ratio)):gsub("%.0$", "")
			return ("x%s " .. text):format(v2)
		end
	end
	return ("+%s " .. text):format(Abbreviate(math.max(0, machineGain2 - v)))
end
local function stillAffordable(p: number): boolean
	return machineLevel() + 1 == p and p <= EconomyConfig.Machine.MaxLevel and cash() >= EconomyConfig.MachineCost(p)
end
local function queueNotice(p: number)
	NotificationQueue.Push({
		key = "machine:" .. p,
		isValid = function()
			return stillAffordable(p)
		end,
		show = function(onDone)
			return UpgradeNotice.Show({
				text = "Upgrade your Machine!",
				stat = xpGainText(p),
				picture = function(guiObject) machinePicture(guiObject, p) end,
				duration = 5,
				onDone = onDone,
				onAction = buy,
				smoothExit = true,
			})
		end,
	})
end

local v2

local function checkAffordable()
	if LocalPlayer:GetAttribute("DataLoaded") ~= true then return end
	v2 = v2 or os.clock()
	local v3 = machineLevel() + 1
	if v3 > EconomyConfig.Machine.MaxLevel then return end
	local flag = cash() >= EconomyConfig.MachineCost(v3)
	if os.clock() - v2 < 4 or os.clock() < endTime then
		if flag then v = math.max(v, v3) end
		return
	end
	if v3 <= v then return end
	if flag then
		v = v3
	end
end
LocalPlayer:GetAttributeChangedSignal("Money"):Connect(checkAffordable)
LocalPlayer:GetAttributeChangedSignal("DataLoaded"):Connect(checkAffordable)
LocalPlayer:GetAttributeChangedSignal("MachineLevel"):Connect(checkAffordable)
checkAffordable()

local lastInstance
local function machineState()
	local level = machineLevel()
	local maxLevel = EconomyConfig.Machine.MaxLevel
	local max = level >= maxLevel
	local v = if level < 1 then 0 else machineGain(level)
	local state = { label = directPower and "POWER PER HIT" or "XP PER THROW", cur = Abbreviate(v), unit = unit }
	local machineCost = 0
	if not max then
		local machineGain2 = machineGain(level + 1)
		machineCost = EconomyConfig.MachineCost(level + 1)
		state.nxt = Abbreviate(machineGain2)
		state.delta = ("+%s more " .. unit):format(Abbreviate(machineGain2 - v))
	end

	local robux = level + 1 <= (ProductCatalog.MachineRobuxMaxLevel or 13)
	return {
		level = level,
		nextLevel = level + 1,
		max = max,
		cost = money(machineCost),
		afford = not max and machineCost <= cash(),
		rows = { state },
		robux = robux,
	}
end
local function refreshScreen()
	if upgradeStationUI then upgradeStationUI:set(machineState()) end
end
game:GetService("Players").LocalPlayer
	:GetAttributeChangedSignal("TrainPowerMult")
	:Connect(function()
		refreshScreen()
	end)
local function unbind()
	if upgradeStationUI then upgradeStationUI:destroy() end
	upgradeStationUI = nil
	lastInstance = nil
end

local function purgeScreens(face)
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end
	for _, surfaceGui in ipairs(playerGui:GetChildren()) do
		if surfaceGui:IsA("SurfaceGui") and surfaceGui.Adornee == face then surfaceGui:Destroy() end
	end
end

local flag = false
local flag2 = false
local function bindTerminal()
	if flag then
		flag2 = true
		return
	end
	flag = true
	local success, result = pcall(function()
		local instance = mySign()
		if instance == lastInstance and upgradeStationUI then return end
		if not instance then
			unbind()
			return
		end
		local face = instance:WaitForChild("Face", 5)
		if not face or not instance.Parent or mySign() ~= instance then
			return
		end
		if instance == lastInstance and upgradeStationUI then return end
		unbind()
		purgeScreens(face)
		lastInstance = instance
		local idleScreen = face:FindFirstChild("IdleScreen")
		if idleScreen then idleScreen.Enabled = false end
		upgradeStationUI = UpgradeStationUI.new(face, "Machine", buy, nil, function()
			local purchaseController = script.Parent:FindFirstChild("PurchaseController")
			local purchaseApi = purchaseController and purchaseController:FindFirstChild("PurchaseApi")
			if machineLevel() >= (ProductCatalog.MachineRobuxMaxLevel or 13) then
				return
			end
			if purchaseApi then
				task.spawn(function()
					pcall(function() purchaseApi:Invoke("Buy", "MachineLevel") end)
				end)
			else
				NoticeBanner.Show("COMING SOON", "Robux machine upgrades are coming soon", "info")
			end
		end)
		refreshScreen()
		instance.AncestryChanged:Connect(function(_, parent)
			if not parent and lastInstance == instance then
				unbind()
			end
		end)
	end)
	if not success then warn("[MachineUpgradeController] bind failed:", result) end
	flag = false
	if flag2 then
		flag2 = false
		task.defer(bindTerminal)
	end
end
LocalPlayer:GetAttributeChangedSignal("Money"):Connect(refreshScreen)
LocalPlayer:GetAttributeChangedSignal("MachineLevel"):Connect(refreshScreen)

RunService.RenderStepped:Connect(function()
	if not upgradeStationUI or not lastInstance then return end
	local face = lastInstance:FindFirstChild("Face")
	if not face or (face.Position - Workspace.CurrentCamera.CFrame.Position).Magnitude > 140 then
		return
	end
	upgradeStationUI:step(os.clock())
end)
local PetPlots = Workspace:WaitForChild("PetPlots")
PetPlots.DescendantAdded:Connect(function(descendant)
	if descendant.Name == "MachineUpgradeSign" then task.defer(bindTerminal) end
end)
local function watchStation(model)
	model:GetAttributeChangedSignal("OwnerUserId"):Connect(function()
		task.defer(bindTerminal)
	end)
end
for _, model in ipairs(CollectionService:GetTagged("TrainingStation")) do
	watchStation(model)
end
CollectionService:GetInstanceAddedSignal("TrainingStation"):Connect(watchStation)
LocalPlayer:GetAttributeChangedSignal("PlotId"):Connect(function()
	task.defer(bindTerminal)
end)
task.defer(bindTerminal)

if RunService:IsStudio() then
	local count = 0
	LocalPlayer:GetAttributeChangedSignal("DebugUpgradeNotice"):Connect(function()
		if LocalPlayer:GetAttribute("DebugUpgradeNotice") ~= true then return end
		LocalPlayer:SetAttribute("DebugUpgradeNotice", nil)
		local min = math.min(machineLevel() + 1, EconomyConfig.Machine.MaxLevel)
		count += 1
		NotificationQueue.Push({
			key = "preview:" .. count,
			isValid = function(): boolean return true end,
			show = function(onDone)
				return UpgradeNotice.Show({
					text = "Upgrade your Machine!", stat = xpGainText(min),
					picture = function(guiObject) machinePicture(guiObject, min) end, duration = 5, onDone = onDone,
				})
			end,
		})
	end)
end

if RunService:IsStudio() then
	LocalPlayer:GetAttributeChangedSignal("DebugMachineBuy"):Connect(function()
		if LocalPlayer:GetAttribute("DebugMachineBuy") ~= true then return end
		LocalPlayer:SetAttribute("DebugMachineBuy", nil)
		task.spawn(buy)
	end)
end