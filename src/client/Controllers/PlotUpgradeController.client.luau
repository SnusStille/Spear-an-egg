local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
require(Shared:WaitForChild("NoticeBanner"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local PlotUpgrade = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("PlotUpgrade")
local PlotConfig = require(Shared:WaitForChild("PlotConfig"))
local UpgradeStationUI = require(Shared:WaitForChild("UpgradeStationUI"))
local PurchaseBanner = require(Shared:WaitForChild("PurchaseBanner"))

local LocalPlayer = Players.LocalPlayer
local PetPlots = Workspace:WaitForChild("PetPlots")

local function money(cost: number)
	local success, result = pcall(NumberFormat.Money, cost)
	return if success and type(result) == "string" then result else "$" .. tostring(cost)
end

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local _ = Color3.fromRGB(90, 225, 255)
local _ = Color3.fromRGB(12, 14, 30)

local function tw(instance, duration: number, goal, p)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		goal
	)
	tween:Play()
	return tween
end

local upgradeStationUI
local currentModel
local function plotLevel(): number
	local plotLevel2 = tonumber(LocalPlayer:GetAttribute("PlotLevel"))
		or currentModel and tonumber(currentModel:GetAttribute("Level"))
		or 1
	return math.clamp(math.floor(plotLevel2), 1, PlotConfig.MaxLevel())
end
local function cash()
	return LocalPlayer:GetAttribute("Money") or 0
end
local function plotState()
	local level = plotLevel()
	local soon = PlotConfig.ReleasedMax() <= level and PlotConfig.MaxLevel() > level
	local max = PlotConfig.MaxLevel() <= level or soon
	local tier = PlotConfig.Tier(level)
	local state = { label = "ANIMAL SLOTS", cur = tostring(tier.Slots) }
	local cost = 0
	if not max then
		local tier2 = PlotConfig.Tier(level + 1)
		cost = tier2.Cost
		state.nxt, state.delta = tostring(tier2.Slots), ("+%d SLOTS"):format(tier2.Slots - tier.Slots)
	end
	return {
		level = level,
		nextLevel = level + 1,
		max = max,
		soon = soon,
		cost = money(cost),
		afford = not max and cost <= cash(),
		rows = { state },
	}
end
local function refreshScreen()
	if upgradeStationUI then upgradeStationUI:set(plotState()) end
end

local lastTime = 0
local function buy()
	local currentModel2 = currentModel
	if not currentModel2 or not currentModel2.Parent then return end
	if os.clock() - lastTime < 0.3 then return end
	lastTime = os.clock()
	if plotLevel() >= PlotConfig.ReleasedMax() and plotLevel() < PlotConfig.MaxLevel() then
		PurchaseBanner.Error("Next plot upgrade coming soon!")
		return
	end
	if currentModel2:GetAttribute("Max") == true or plotLevel() >= PlotConfig.MaxLevel() then
		PurchaseBanner.Error("Plot fully upgraded!")
		return
	end
	local face = currentModel2:FindFirstChild("Face")
	local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if face and humanoidRootPart then
		local offset = humanoidRootPart.Position - face.Position
		if Vector3.new(offset.X, 0, offset.Z).Magnitude > 48 then
			PurchaseBanner.Error("Walk to your plot to upgrade!")
			return
		end
	end
	PlotUpgrade:FireServer("buy", plotLevel())
end
local function unbind()
	if upgradeStationUI then upgradeStationUI:destroy() end
	upgradeStationUI = nil
	currentModel = nil
end
local function bindSign(model)
	if model.Name ~= "UpgradeSign" or not model:IsA("Model") then return end
	task.defer(function()
		local model2 = model
		if model2:GetAttribute("OwnerUserId") ~= LocalPlayer.UserId then return end
		local face = model2:WaitForChild("Face", 5)
		if not face or not model2.Parent then return end
		if model2:GetAttribute("OwnerUserId") ~= LocalPlayer.UserId then return end
		unbind()

		local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if playerGui then
			for _, surfaceGui in ipairs(playerGui:GetChildren()) do
				if surfaceGui:IsA("SurfaceGui") and surfaceGui.Adornee == face then
					surfaceGui:Destroy()
				end
			end
		end
		currentModel = model2
		local idleScreen = face:FindFirstChild("IdleScreen")
		if idleScreen then idleScreen.Enabled = false end
		upgradeStationUI = UpgradeStationUI.new(face, "Plot", buy)
		refreshScreen()
		model2.AncestryChanged:Connect(function(_, parent)
			if not parent and currentModel == model2 then
				unbind()
			end
		end)
	end)
end
for _, descendant in ipairs(PetPlots:GetDescendants()) do
	bindSign(descendant)
end
PetPlots.DescendantAdded:Connect(bindSign)
LocalPlayer:GetAttributeChangedSignal("Money"):Connect(refreshScreen)
LocalPlayer:GetAttributeChangedSignal("PlotLevel"):Connect(refreshScreen)
RunService.RenderStepped:Connect(function()
	if not upgradeStationUI or not currentModel then return end
	local face = currentModel:FindFirstChild("Face")
	if not face or (face.Position - Workspace.CurrentCamera.CFrame.Position).Magnitude > 140 then
		return
	end
	upgradeStationUI:step(os.clock())
end)

local function stationFx()
	local currentModel2 = currentModel
	if not currentModel2 or not currentModel2.Parent then return end
	local cframe, size = currentModel2:GetBoundingBox()
	local cframe2 = CFrame.new(cframe.Position.X, cframe.Position.Y - size.Y / 2 + 0.3, cframe.Position.Z)
	for i, colors in ipairs({ { Color3.fromRGB(255, 214, 70), 0 }, { Color3.fromRGB(130, 245, 90), 0.08 } }) do
		task.delay(colors[2], function()
			local upgradeRing = Instance.new("Part")
			upgradeRing.Name = "UpgradeRing"
			upgradeRing.Anchored = true
			upgradeRing.CanCollide = false
			upgradeRing.CanQuery = false
			upgradeRing.CanTouch = false
			upgradeRing.CastShadow = false
			upgradeRing.Material = Enum.Material.Neon
			upgradeRing.Color = colors[1]
			upgradeRing.Shape = Enum.PartType.Cylinder
			upgradeRing.Transparency = 0.15
			local product = size.X * (i == 1 and 0.8 or 0.6)
			upgradeRing.Size = Vector3.new(0.12, product, product)
			upgradeRing.CFrame = (cframe2 + Vector3.new(0, (i - 1) * 1.4, 0)) * CFrame.Angles(0, 0, math.rad(90))
			upgradeRing.Parent = Workspace
			tw(
				upgradeRing,
				0.55,
				{ Size = Vector3.new(0.06, product * 1.9, product * 1.9), Transparency = 1 },
				Enum.EasingStyle.Quart
			)
			Debris:AddItem(upgradeRing, 0.7)
		end)
	end
	local badge = currentModel2:FindFirstChild("Badge")
	if badge then
		local badgeCFrame = badge.CFrame
		local numberValue = Instance.new("NumberValue")
		numberValue.Changed:Connect(function(degrees)
			if badge.Parent then
				badge.CFrame = badgeCFrame * CFrame.Angles(0, math.rad(degrees), 0)
			end
		end)
		tw(numberValue, 0.55, { Value = 360 }, Enum.EasingStyle.Back)
		task.delay(0.6, function()
			numberValue:Destroy()
			if badge.Parent then badge.CFrame = badgeCFrame end
		end)
	end
	for _, part in ipairs(currentModel2:GetDescendants()) do
		if part:IsA("BasePart") and part.Material == Enum.Material.Neon then
			local color = part.Color
			part.Color = Color3.new(1, 1, 1)
			tw(part, 0.45, { Color = color })
		end
	end
	if upgradeStationUI then upgradeStationUI:celebrate() end
end

local function ownPlot()
	for _, child in ipairs(PetPlots:GetChildren()) do
		if child:GetAttribute("OwnerUserId") == LocalPlayer.UserId then return child end
	end
	return nil
end

local function celebrate()
	local child = ownPlot()
	local petRoamArea = child and child:FindFirstChild("PetRoamArea")
	if not petRoamArea then return end
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.new(petRoamArea.Size.X, 1, petRoamArea.Size.Z)
	part.CFrame = petRoamArea.CFrame * CFrame.new(0, 2, 0)
	part.Parent = Workspace
	local function emitter(colors, count: number, value: number, max: number)
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Shape = Enum.ParticleEmitterShape.Box
		particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		particleEmitter.Rate = 0
		particleEmitter.Lifetime = NumberRange.new(1.2, 2)
		particleEmitter.Speed = NumberRange.new(max * 0.6, max)
		particleEmitter.SpreadAngle = Vector2.new(30, 30)
		particleEmitter.EmissionDirection = Enum.NormalId.Top
		particleEmitter.Acceleration = Vector3.new(0, -22, 0)
		particleEmitter.Drag = 1.5
		particleEmitter.RotSpeed = NumberRange.new(-200, 200)
		particleEmitter.Rotation = NumberRange.new(0, 360)
		particleEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, value),
			NumberSequenceKeypoint.new(1, value * 0.5),
		})
		particleEmitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.8, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		local colorSequenceKeypoints = {}
		for i, color in ipairs(colors) do
			table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new((i - 1) / math.max(1, #colors - 1), color))
		end
		particleEmitter.Color = ColorSequence.new(colorSequenceKeypoints)
		particleEmitter.LightEmission = 0.4
		particleEmitter.Parent = part
		particleEmitter:Emit(count)
	end
	emitter({ Color3.fromRGB(120, 255, 90), Color3.fromRGB(255, 230, 80), Color3.fromRGB(90, 200, 255) }, 140, 0.7, 26)
	emitter({ Color3.new(1, 1, 1), Color3.fromRGB(200, 255, 170) }, 60, 1.3, 18)
	Debris:AddItem(part, 3)
end

PlotUpgrade.OnClientEvent:Connect(function(kind: string, p, p2)
	if kind == "ok" then
		celebrate()
		stationFx()
		UIFeedback.PlayUpgrade()

		local v = tonumber(p) or plotLevel()
		PurchaseBanner.Success("plot", { slots = tonumber(p2) or PlotConfig.Tier(v).Slots })
	elseif kind == "fail" then
		local text = tostring(p)
		if upgradeStationUI and text ~= "Already upgraded" then upgradeStationUI:fail() end
		if text == "Not enough Money" then
			PurchaseBanner.Error("Not enough money!")
		elseif text == "Max level" then
			PurchaseBanner.Error("Plot fully upgraded!")
		elseif text == "Coming soon" then
			PurchaseBanner.Error("Next plot upgrade coming soon!")
		elseif text ~= "Already upgraded" then
			PurchaseBanner.Error("Can't upgrade right now!")
		end
	end
end)

local UpgradeNotice = require(Shared:WaitForChild("UpgradeNotice"))
local NotificationQueue = require(Shared:WaitForChild("NotificationQueue"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local v = 0
local v2
local endTime = 0

local function nextAffordable(p: number): boolean
	return plotLevel() + 1 == p and PlotConfig.ReleasedMax() >= p and cash() >= PlotConfig.Tier(p).Cost
end

local function buyFromNotice()
	if plotLevel() >= PlotConfig.ReleasedMax() then
		PurchaseBanner.Error(
			plotLevel() < PlotConfig.MaxLevel() and "Next plot upgrade coming soon!" or "Plot fully upgraded!"
		)
		return
	end
	PlotUpgrade:FireServer("buy", plotLevel(), "notice")
end

local function slotsText(p: number): string
	return ("%d → %d Animal Slots"):format(PlotConfig.Tier(p - 1).Slots, PlotConfig.Tier(p).Slots)
end
local function queueNotice(p: number, flag: boolean?)
	NotificationQueue.Push({
		key = if flag then "plotpreview:" .. os.clock() else "plot:" .. p,
		isValid = function()
			return flag == true or nextAffordable(p) and LocalPlayer:GetAttribute("IsTraining") ~= true
		end,
		show = function(onDone)
			return UpgradeNotice.Show({
				text = "Upgrade your Plot!",
				stat = slotsText(p),
				picture = function(parent)
					local egg = Instance.new("ImageLabel")
					egg.Name = "Egg"
					egg.AnchorPoint = Vector2.new(0.5, 0.5)
					egg.Position = UDim2.fromScale(0.5, 0.5)
					egg.Size = UDim2.fromScale(0.82, 0.82)
					egg.BackgroundTransparency = 1
					egg.Image = HudAssets.Icons.Paw or ""
					egg.ScaleType = Enum.ScaleType.Fit
					egg.ZIndex = 4
					egg.Parent = parent
				end,
				duration = 5,
				onDone = onDone,
				onAction = buyFromNotice,
				smoothExit = true,
			})
		end,
	})
end

local function check()
	if LocalPlayer:GetAttribute("DataLoaded") ~= true then return end
	v2 = v2 or os.clock()
	local v3 = plotLevel() + 1
	if PlotConfig.ReleasedMax() < v3 then return end
	local flag = cash() >= PlotConfig.Tier(v3).Cost
	if os.clock() - v2 < 4 or os.clock() < endTime then
		if flag then v = math.max(v, v3) end
		return
	end
	if v3 <= v then return end
	if flag then
		v = v3
		queueNotice(v3)
	end
end
LocalPlayer:GetAttributeChangedSignal("Money"):Connect(check)
LocalPlayer:GetAttributeChangedSignal("DataLoaded"):Connect(check)
LocalPlayer:GetAttributeChangedSignal("PlotLevel"):Connect(function()
	endTime = os.clock() + 4
	check()
end)
check()

if RunService:IsStudio() then
	LocalPlayer:GetAttributeChangedSignal("DebugPlotNotice"):Connect(function()
		if LocalPlayer:GetAttribute("DebugPlotNotice") ~= true then return end
		LocalPlayer:SetAttribute("DebugPlotNotice", nil)
		queueNotice(math.min(plotLevel() + 1, PlotConfig.MaxLevel()), true)
	end)
end