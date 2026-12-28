local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local LuckySpinConfig = require(Shared:WaitForChild("LuckySpinConfig"))
local success, result = pcall(function() return require(Shared:WaitForChild("ShopFxAssets")) end)
local result2 = if success then result else {}
local glow = result2.Glow or "rbxassetid://90975140206299"
local rays = result2.Rays or "rbxassetid://123060663233106"
local sparkle = result2.Sparkle or "rbxassetid://94725589269146"

local PurchaseFx = {}
PurchaseFx.PREMIUM_ROBUX = 99

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(18, 18, 22)
local fromRGB = Color3.fromRGB
local list = {
	fromRGB(255, 214, 70),
	fromRGB(255, 92, 140),
	fromRGB(90, 210, 255),
	fromRGB(140, 255, 110),
	fromRGB(190, 120, 255),
	fromRGB(255, 150, 60),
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
	TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	):Play()
end
local function reduced()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end
local function sound(soundId: string, volume: number, playbackSpeed: number, at: number?)
	task.delay(at or 0, function()
		local sound2 = new("Sound", { SoundId = soundId, Volume = volume, PlaybackSpeed = playbackSpeed })
		local sfx = SoundService:FindFirstChild("SFX")
		if sfx and sfx:IsA("SoundGroup") then sound2.SoundGroup = sfx end
		sound2.Parent = SoundService
		sound2:Play()
		task.delay(6, function() sound2:Destroy() end)
	end)
end

local function layer(name: string, displayOrder: number)
	local screenGui = new("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = displayOrder,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	return screenGui
end

PurchaseFx.FIREWORKS = {
	{ id = "rbxassetid://9114447104", vol = 0.55, pitch = 1, at = 0 },
	{ id = "rbxassetid://83996729056576", vol = 0.45, pitch = 1, at = 0.55 },
}
local function premium()
	for _, firework in ipairs(PurchaseFx.FIREWORKS) do
		sound(firework.id, firework.vol, firework.pitch, firework.at)
	end
	local screenGui = layer("PurchaseCelebrationGui", 70)
	local currentCamera = workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	local clamped = math.clamp(math.min(vector.X / 1280, vector.Y / 720), 0.6, 1.4)

	local frame = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = fromRGB(255, 230, 150),
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
	}, screenGui)
	tween(frame, 0.45, { BackgroundTransparency = 1 })
	if not reduced() then
		tween(new("ImageLabel", {
			BackgroundTransparency = 1, Image = rays, ImageColor3 = fromRGB(255, 214, 110), ImageTransparency = 0.55, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(clamped * 900, clamped * 900),
		}, screenGui), 1.6, { ImageTransparency = 1, Rotation = 40 })
	end

	local list2 = {}
	local count = if reduced() then 24 else 70
	for i = 1, count do
		local flag = i % 2 == 0
		local xOffset = math.random(8, 15) * clamped
		local frame2 = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(xOffset, xOffset * 0.55),
			BackgroundColor3 = list[i % #list + 1],
			BorderSizePixel = 0,
			ZIndex = 3,
		}, screenGui)
		local angle = math.rad(if flag then math.random(52, 78) else math.random(102, 128))
		local product = math.random(900, 1500) * clamped
		table.insert(list2, {
			f = frame2,
			x = if flag then 0 else vector.X,
			y = vector.Y,
			vx = math.cos(angle) * product,
			vy = -math.sin(angle) * product,
			r = math.random(0, 360),
			vr = math.random(-540, 540),
			delay = math.random() * 0.25,
		})
	end
	local list3 = {}
	for i = 1, 3 do
		local cx = vector.X * ((i - 1) * 0.25 + 0.25) + math.random(-60, 60)
		local cy = vector.Y * (0.2 + math.random() * 0.15)
		for j = 1, 12 do
			local angle = j / 12 * math.pi * 2
			local imageLabel = new("ImageLabel", {
				BackgroundTransparency = 1, Image = sparkle, ImageColor3 = list[(i + j) % #list + 1], AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(clamped * 26, clamped * 26), Position = UDim2.fromOffset(cx, cy),
				ImageTransparency = 1,
				ZIndex = 4,
			}, screenGui)
			table.insert(list3, {
				s = imageLabel,
				cx = cx,
				cy = cy,
				dx = math.cos(angle),
				dy = math.sin(angle),
				t0 = (i - 1) * 0.45 + 0.38,
			})
		end
	end
	local startTime = os.clock()
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		local elapsed = os.clock() - startTime
		for _, item in ipairs(list2) do
			if elapsed > item.delay then
				item.vy += clamped * 1600 * dt
				item.vx *= 1 - 0.9 * dt
				item.x += item.vx * dt
				item.y += item.vy * dt
				item.r += item.vr * dt
				item.f.Position = UDim2.fromOffset(item.x, item.y)
				item.f.Rotation = item.r
				item.f.BackgroundTransparency = math.clamp((elapsed - 1.6) / 0.8, 0, 1)
			end
		end
		for _, item in ipairs(list3) do
			local v = (elapsed - item.t0) / 0.9
			if v >= 0 and v <= 1 then
				local product = (1 - (1 - v) ^ 3) * 130 * clamped
				item.s.Position = UDim2.fromOffset(
					item.cx + item.dx * product,
					item.cy + item.dy * product + v * v * 40 * clamped
				)
				item.s.ImageTransparency = v * v
			end
		end
		if elapsed > 2.5 then
			renderSteppedConnection:Disconnect()
			screenGui:Destroy()
		end
	end)
end

function PurchaseFx.Tier(p: number)
	UIFeedback.Play("Purchase")
	if (tonumber(p) or 0) >= PurchaseFx.PREMIUM_ROBUX then premium() end
end

function PurchaseFx.Spins(p: number, p2: number)
	p = math.max(1, math.floor(tonumber(p) or 1))
	local screenGui = layer("SpinRewardGui", 69)
	local currentCamera = workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	local options = {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.56),
		Size = UDim2.fromOffset(520, 300),
	}
	local frame = new("Frame", options, screenGui)
	new("UIScale", { Scale = math.clamp(math.min(vector.X / 1280, vector.Y / 720), 0.55, 1.2) }, frame)
	local uiScale = new("UIScale", { Scale = 0.3 }, new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}, frame))
	local parent = uiScale.Parent
	new("ImageLabel", {
		BackgroundTransparency = 1, Image = glow, ImageColor3 = fromRGB(200, 120, 255), ImageTransparency = 0.35, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(460, 460),
	}, parent)
	local imageLabel = new("ImageLabel", {
		BackgroundTransparency = 1, Image = rays, ImageColor3 = fromRGB(230, 170, 255), ImageTransparency = 0.5, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(420, 420),
	}, parent)
	local count = math.min(p, 5)
	local imageLabels = {}
	for i = 1, count do
		local difference = i - (count + 1) / 2
		local imageLabel2 = new("ImageLabel", {
			BackgroundTransparency = 1, Image = LuckySpinConfig.Icons.Ticket, AnchorPoint = Vector2.new(0.5, 0.5), Rotation = difference
				* 12,
			Position = UDim2.new(0.5, difference * 46, 0.42, math.abs(difference) * 8), Size = UDim2.fromOffset(150, 150),
			ImageTransparency = 1,
			ZIndex = 3,
		}, parent)
		table.insert(imageLabels, imageLabel2)
	end
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1, Font = FredokaOne, Text = "+0 LUCKY SPINS!", TextSize = 54, TextColor3 = white, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.72, 0), Size = UDim2.new(1, 0, 0, 64),
		ZIndex = 5,
	}, parent)
	new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(fromRGB(255, 246, 160), fromRGB(255, 170, 40)) },
		textLabel
	)
	new("UIStroke", { Thickness = 4, Color = color }, textLabel)
	tween(uiScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	for i, imageLabel2 in ipairs(imageLabels) do
		task.delay(0.08 * i, function()
			tween(imageLabel2, 0.18, { ImageTransparency = 0 })
		end)
	end
	local startTime = os.clock()
	local lastValue = -1
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime
		imageLabel.Rotation = elapsed * 30
		local min = math.min(p, math.floor(p * math.clamp((elapsed - 0.25) / 0.6, 0, 1) + 0.5))
		if min ~= lastValue then
			lastValue = min
			textLabel.Text = ("+%d LUCKY SPIN%s!"):format(min, min == 1 and "" or "S")
			if min > 0 then UIFeedback.Play("Click", min * 0.06 + 1) end
		end
		if elapsed > 2.3 then
			renderSteppedConnection:Disconnect()
			screenGui:Destroy()
		end
	end)
	PurchaseFx.Tier(p2)
	task.delay(1.7, function()
		if not parent.Parent then return end
		tween(uiScale, 0.5, { Scale = 0.6 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		tween(frame, 0.5, { Position = UDim2.fromScale(0.5, 0.2) })
		for _, descendant in ipairs(parent:GetDescendants()) do
			if descendant:IsA("ImageLabel") then
				tween(descendant, 0.45, { ImageTransparency = 1 })
			elseif descendant:IsA("TextLabel") then
				tween(descendant, 0.45, { TextTransparency = 1 })
			elseif descendant:IsA("UIStroke") then
				tween(descendant, 0.45, { Transparency = 1 })
			end
		end
	end)
end

return PurchaseFx