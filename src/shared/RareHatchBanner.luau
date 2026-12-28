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
local success, result = pcall(function() return require(Shared:WaitForChild("ShopFxAssets")) end)

local LocalPlayer = Players.LocalPlayer
local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local fromRGB = Color3.fromRGB

local glow = success and result.Glow or "rbxassetid://112127736032554"
local rays = success and result.Rays or nil
local v = success and result.Sparkle or glow
local cloverCharm = HudAssets.Icons.CloverCharm or HudAssets.Icons.Luck
local cloverCharmBright = HudAssets.Icons.CloverCharmBright or HudAssets.Icons.CloverCharmGray or HudAssets.Icons.Luck

local function announceSound()
	local success, result = pcall(function() return require(Shared:WaitForChild("UIFeedback")) end)
	if success and result and result.Play then pcall(result.Play, "Open") end
end
local RareHatchBanner = {}

local styles = {
	Mythic = {
		base = fromRGB(255, 72, 128), light = fromRGB(255, 210, 228), dark = fromRGB(130, 12, 56),
		body = { fromRGB(96, 22, 56), fromRGB(42, 6, 26) },
		word = { fromRGB(255, 240, 246), fromRGB(255, 96, 150) }, ink = fromRGB(40, 0, 18), odds = fromRGB(255, 214, 120), charm = "green", count = 18,
		rays = false,
	},
	Secret = {
		base = fromRGB(236, 236, 246), light = white, dark = fromRGB(72, 72, 86),
		body = { fromRGB(44, 44, 54), fromRGB(10, 10, 14) },
		word = { white, fromRGB(160, 160, 178) }, ink = fromRGB(0, 0, 0), odds = fromRGB(230, 230, 240), charm = "silver", count = 20, rays = false,
	},
	Divine = {
		base = fromRGB(255, 214, 90), light = fromRGB(255, 250, 222), dark = fromRGB(176, 104, 10),
		body = { fromRGB(255, 200, 70), fromRGB(196, 112, 14) },
		word = { fromRGB(255, 255, 255), fromRGB(255, 236, 150) }, ink = fromRGB(92, 42, 0), odds = fromRGB(255, 255, 255), charm = "gold", count = 24,
		rays = true,
	},
	Cosmic = {
		base = fromRGB(110, 226, 255), light = fromRGB(222, 250, 255), dark = fromRGB(70, 36, 170),
		body = { fromRGB(40, 26, 100), fromRGB(10, 6, 38) },
		word = { fromRGB(255, 255, 255), fromRGB(150, 220, 255) }, ink = fromRGB(14, 6, 48), odds = fromRGB(214, 246, 255),
		charm = "prism",
		count = 28,
		rays = true,
		prism = true,
	},
}

RareHatchBanner.Styles = styles

local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function tween(instance, duration, goal, p, p2)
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

local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local function commas(p)
	return NumberFormat.Commas(p)
end
local function prism(p, limit): ColorSequence
	local colorSequenceKeypoints = {}
	for i = 0, limit do
		colorSequenceKeypoints[#colorSequenceKeypoints + 1] = ColorSequenceKeypoint.new(
			i / limit,
			Color3.fromHSV((p + i / limit) % 1, 0.55, 1)
		)
	end
	return ColorSequence.new(colorSequenceKeypoints)
end

local function sfx(childName, volume, playbackSpeed, value: number?)
	task.delay(value or 0, function()
		local sounds = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Sounds")
		local sound = sounds and sounds:FindFirstChild(childName)
		local instance

		if sound and sound:IsA("Sound") then
			instance = sound:Clone()
		elseif childName == "Chime" then
			instance = Instance.new("Sound")
			instance.SoundId = "rbxassetid://9126073001"
		else
			return
		end

		instance.Volume = volume
		instance.PlaybackSpeed = playbackSpeed or 1
		local soundServiceSfx = SoundService:FindFirstChild("SFX")
		if soundServiceSfx and soundServiceSfx:IsA("SoundGroup") then
			instance.SoundGroup = soundServiceSfx
		end
		instance.Parent = SoundService
		instance:Play()
		task.delay(3, function() instance:Destroy() end)
	end)
end

local soundIds = {
	Mythic = "rbxassetid://93050495696318",
	Secret = "rbxassetid://125538990869801",
	Divine = "rbxassetid://101353254572467",
	Cosmic = "rbxassetid://117933405328333",
}
RareHatchBanner.FANFARE_VOLUME = 0.45
RareHatchBanner.CHORD_AT = 0.4
local function playFanfare(key)
	local rareHatchFanfare = Instance.new("Sound")
	rareHatchFanfare.Name = "RareHatchFanfare"
	rareHatchFanfare.SoundId = soundIds[key] or soundIds.Mythic
	rareHatchFanfare.Volume = RareHatchBanner.FANFARE_VOLUME
	local soundServiceSfx = SoundService:FindFirstChild("SFX")
	if soundServiceSfx and soundServiceSfx:IsA("SoundGroup") then
		rareHatchFanfare.SoundGroup = soundServiceSfx
	end
	rareHatchFanfare.Parent = SoundService
	rareHatchFanfare:Play()
	task.delay(4, function() rareHatchFanfare:Destroy() end)
end
task.spawn(function()
	local sounds = {}
	for _, soundId in pairs(soundIds) do
		local sound = Instance.new("Sound")
		sound.SoundId = soundId
		table.insert(sounds, sound)
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(sounds) end)
end)
local object = setmetatable({}, {
	__index = function(self, key) return function() playFanfare(key) end end,
})

local mythics = {
	Mythic = { fromRGB(200, 0, 40), fromRGB(255, 50, 96) },
	Secret = { fromRGB(250, 252, 255), fromRGB(196, 206, 255) },
	Divine = { fromRGB(255, 214, 96), fromRGB(255, 250, 226) },
}
local parent, instance, uiScale, instance2
local function screenPulse(rarity, flag)
	if not parent then return nil end
	local frame = new(
		"Frame",
		{ Name = "Pulse", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0 },
		parent
	)
	local color

	if rarity == "Cosmic" then
		color = prism(math.random(), 6)
	else
		local mythic = mythics[rarity] or mythics.Mythic
		color = ColorSequence.new(mythic[1], mythic[2])
	end
	local numberSequence = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.35, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})

	local list = {
		{ UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.22), 90 },
		{ UDim2.fromScale(0, 0.78), UDim2.fromScale(1, 0.22), -90 },
		{ UDim2.fromScale(0, 0), UDim2.fromScale(0.15, 1), 0 },
		{ UDim2.fromScale(0.85, 0), UDim2.fromScale(0.15, 1), 180 },
	}

	local backgroundTransparency = if flag then 0.72 else 0.5
	local frames = {}
	for _, item in ipairs(list) do
		local frame2 = new("Frame", {
			Position = item[1],
			Size = item[2],
			BackgroundColor3 = white,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 0,
		}, frame)
		new("UIGradient", { Rotation = item[3], Color = color, Transparency = numberSequence }, frame2)
		table.insert(frames, frame2)
	end
	for _, frame2 in ipairs(frames) do
		tween(
			frame2,
			0.06,
			{ BackgroundTransparency = backgroundTransparency },
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.Out
		)
	end
	task.delay(0.06, function()
		for _, frame in ipairs(frames) do
			if frame.Parent then
				tween(frame, 0.36, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			end
		end
	end)
	task.delay(0.5, function() frame:Destroy() end)
	return frame
end
local function scaleNow(): number
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local v = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	return math.min(
		math.max(HudAssets.Scale(viewportSize.Y) * 0.95, if v then 0.78 else 0.72),
		1.1,
		viewportSize.X * 0.86 / 540
	)
end
local function targetY()
	local playerGui = LocalPlayer.PlayerGui
	local globalRankHUD = playerGui:FindFirstChild("GlobalRankHUD")
	local height = GuiService.TopbarInset.Height
	local v = globalRankHUD and tonumber(globalRankHUD:GetAttribute("PopupY")) or math.max(height, 36)
	return math.max(v, 8) + 8 * scaleNow()
end
local function ensureGui()
	if parent and parent.Parent then return end
	parent = new("ScreenGui", {
		Name = "RareHatchBanner",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 11,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = false,
	}, LocalPlayer.PlayerGui)
	instance = new("Frame", {
		Name = "Area",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 60),
		Size = UDim2.fromOffset(540, 162),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, parent)
	uiScale = new("UIScale", {}, instance)
	instance2 = new(
		"Frame",
		{ Name = "Charms", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1 },
		parent
	)
end

function RareHatchBanner.Show(data, callback)
	ensureGui()
	local mythic = styles[data.rarity] or styles.Mythic
	local reduced2 = reduced()
	local flag = type(data.announce) == "string" and data.announce ~= ""
	local v2 = if flag then 0.85 else 1
	local flag2 = true
	local connections = {}
	local list = {}
	parent.Enabled = true
	uiScale.Scale = scaleNow() * v2
	instance.Position = UDim2.new(0.5, 0, 0, targetY())

	local frame = new(
		"Frame",
		{ Name = "Banner", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Rotation = 0.01 },
		instance
	)
	local uiScale2 = new("UIScale", { Scale = if reduced2 then 1 else 0.35 }, frame)
	local frame2 = new("Frame", {
		Position = UDim2.fromOffset(0, 6),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = fromRGB(0, 0, 0),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, frame)
	new("UICorner", { CornerRadius = UDim.new(0, 22) }, frame2)

	local frame3 = new("Frame", {
		Name = "Border",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, frame)
	new("UICorner", { CornerRadius = UDim.new(0, 22) }, frame3)
	local uiGradient = new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, mythic.light),
			ColorSequenceKeypoint.new(0.45, mythic.base),
			ColorSequenceKeypoint.new(1, mythic.dark),
		}),
	}, frame3)
	new("UIStroke", { Thickness = 3.5, Color = mythic.ink, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame3)

	local frame4 = new("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(7, 7),
		Size = UDim2.new(1, -14, 1, -14),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 3,
		ClipsDescendants = true,
	}, frame)
	new("UICorner", { CornerRadius = UDim.new(0, 16) }, frame4)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(mythic.body[1], mythic.body[2]) }, frame4)
	new(
		"UIStroke",
		{ Thickness = 2, Color = mythic.ink, Transparency = 0.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		frame4
	)
	new("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = "rbxassetid://91886208165707",
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(24, 24),
		ImageTransparency = 0.9,
		ZIndex = 3,
	}, frame4)

	local frame5 = new("Frame", {
		Size = UDim2.new(1, 0, 0.46, 0),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, frame4)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.84, 1) }, frame5)

	new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.55, 0, 0.42, 0), Size = UDim2.fromOffset(420, 150), BackgroundTransparency = 1,
		Image = glow, ImageColor3 = mythic.base,
		ImageTransparency = 0.72,
		ZIndex = 4,
	}, frame4)

	local frame6 = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = mythic.light,
		BorderSizePixel = 0,
		ZIndex = 9,
		Visible = false,
	}, frame4)
	local uiGradient2 = new("UIGradient", {
		Rotation = 18, Offset = Vector2.new(-1.2, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.48, 0.55),
			NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(0.52, 0.55), NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1),
		}),
	}, frame6)
	local function txt(text, p, textColor, thickness, yOffset, yOffset2, zIndex)
		local textLabel = new("TextLabel", {
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 30, 0, yOffset), Size = UDim2.new(1, -150, 0, yOffset2),
			Font = FredokaOne, Text = text, TextSize = p, TextColor3 = textColor, ZIndex = zIndex or 6,
			TextScaled = true,
		}, frame4)
		new("UITextSizeConstraint", { MaxTextSize = p, MinTextSize = math.floor(p * 0.5) }, textLabel)
		new(
			"UIStroke",
			{ Thickness = thickness, Color = mythic.ink, LineJoinMode = Enum.LineJoinMode.Round },
			textLabel
		)
		return textLabel
	end
	txt(
		if flag then string.upper(tostring(data.announce)) .. " HATCHED A" else "YOU HATCHED A",
		20,
		mythic.light,
		2.6,
		6,
		22
	)
	local textLabel = txt(string.upper(data.rarity) .. "!", 58, white, 5.5, 26, 58, 7)
	local uiGradient3 = new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(mythic.word[1], mythic.word[2]) },
		textLabel
	)
	txt(tostring(data.name or "???"), 27, white, 2.8, 84, 30)
	local textLabel2 = txt("1 in 1", 24, mythic.odds, 2.6, 113, 26)

	local frame7 = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -6),
		Size = UDim2.new(1, -40, 0, 5),
		BackgroundColor3 = fromRGB(0, 0, 0),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, frame4)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, frame7)
	local frame8 = new(
		"Frame",
		{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 9 },
		frame7
	)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, frame8)
	local uiGradient4 = new("UIGradient", { Color = ColorSequence.new(mythic.light, mythic.base) }, frame8)
	local frame9 = new("Frame", {
		Name = "Charm",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(26, 26),
		Size = UDim2.fromOffset(124, 124),
		BackgroundTransparency = 1,
		ZIndex = 12,
	}, frame)
	local uiScale3 = new("UIScale", { Scale = if reduced2 then 1 else 0 }, frame9)
	local imageLabel = new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(2.1, 2.1), BackgroundTransparency = 1,
		Image = glow, ImageColor3 = mythic.base,
		ImageTransparency = 0.3,
		ZIndex = 12,
	}, frame9)
	local imageLabel2
	if mythic.rays and rays then
		imageLabel2 = new("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(2.2, 2.2), BackgroundTransparency = 1,
			Image = rays, ImageColor3 = mythic.light,
			ImageTransparency = 0.45,
			ZIndex = 12,
		}, frame9)
	end

	local imageLabel3 = new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.12, 1.12), BackgroundTransparency = 1,
		Image = cloverCharmBright, ImageColor3 = mythic.base,
		ZIndex = 13,
	}, frame9)
	local imageLabel4 = new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Image = if mythic.charm == "green" then cloverCharm else cloverCharmBright,
		ImageColor3 = if mythic.charm == "silver" then fromRGB(246, 248, 255)
			elseif mythic.charm == "gold" then fromRGB(255, 214, 72)
			else white,
		ZIndex = 14,
		Rotation = 0.01,
	}, frame9)
	local function burst()
		if not instance2 then return end
		local count = if reduced2 then math.floor(mythic.count / 3) else mythic.count
		local position = frame9.AbsolutePosition + frame9.AbsoluteSize / 2
		local position2 = frame.AbsolutePosition + frame.AbsoluteSize / 2
		local y = GuiService:GetGuiInset().Y
		local scale = uiScale.Scale
		for i = 1, count do
			local flag = i % 3 ~= 0
			local position3
			if flag then
				position3 = position
			else
				position3 = position2 + Vector2.new((math.random() - 0.5) * frame.AbsoluteSize.X * 0.8, 0)
			end
			local randomValue = math.random()

			local v3 = if mythic.charm == "green" then 0.5 else 0
			local v4 = if mythic.charm == "silver" then 0.45 else 0.25
			local image, imageColor, randomValue2

			if randomValue < v3 then
				image = cloverCharm
				imageColor = white
				randomValue2 = math.random(26, 44)
			elseif randomValue < 1 - v4 then
				image = cloverCharmBright
				imageColor = if mythic.charm == "silver" then fromRGB(246, 248, 255) else mythic.base
				randomValue2 = math.random(24, 42)
			else
				image = v
				imageColor = mythic.light
				randomValue2 = math.random(18, 30)
			end
			local ui = new("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(position3.X, position3.Y + y), Size = UDim2.fromOffset(randomValue2 * scale, randomValue2 * scale),
				BackgroundTransparency = 1,
				Image = image, ImageColor3 = imageColor, ZIndex = 20, Rotation = math.random(0, 360),
			}, instance2)
			local angle = math.rad(math.random(195, 345))
			local product = math.random(260, 620) * scale
			table.insert(list, {
				ui = ui, x = position3.X, y = position3.Y + y, vx = math.cos(angle) * product * (flag and 1.35 or 0.85), vy = math.sin(angle)
					* product
					* 0.55,
				w = math.random(-260, 260), age = 0, life = 1.7 + math.random() * 0.8, hue = math.random(), glowy = image == v,
			})
		end
	end

	local startTime = os.clock()
	table.insert(connections, RunService.RenderStepped:Connect(function(dt)
		if not flag2 then return end
		uiScale.Scale = scaleNow() * v2
		local offset = instance.Position.Y.Offset
		local targetY2 = targetY()
		local yOffset = offset + (targetY2 - offset) * (1 - math.exp(-dt * 14))
		if yOffset < targetY2 then yOffset = targetY2 end
		instance.Position = UDim2.new(0.5, 0, 0, yOffset)
		local elapsed = os.clock() - startTime
		if not reduced2 then
			imageLabel4.Rotation = math.sin(elapsed * 2.2) * 6 + 0.01
			imageLabel4.Position = UDim2.new(0.5, 0, 0.5, math.sin(elapsed * 2.9) * 3)
			imageLabel3.Rotation, imageLabel3.Position = imageLabel4.Rotation, imageLabel4.Position
			imageLabel.ImageTransparency = math.sin(elapsed * 3.1) * 0.12 + 0.3
			if imageLabel2 then imageLabel2.Rotation = elapsed * 40 % 360 end
		end
		if mythic.prism then
			local hue = elapsed * 0.25 % 1
			uiGradient.Color = prism(hue, 6)
			uiGradient.Rotation = (90 + elapsed * 30) % 360
			uiGradient3.Color = prism(hue + 0.15, 6)
			uiGradient3.Rotation = 0
			imageLabel3.ImageColor3 = Color3.fromHSV((hue + 0.5) % 1, 0.5, 1)
			imageLabel4.ImageColor3 = Color3.fromHSV(hue, 0.42, 1)
			uiGradient4.Color = prism(hue, 4)
		end
		for i = #list, 1, -1 do
			local item = list[i]
			item.age += dt
			item.vy += 1050 * uiScale.Scale * dt
			item.vx *= 1 - 0.6 * dt
			item.x += item.vx * dt
			item.y += item.vy * dt
			local ui = item.ui
			ui.Position = UDim2.fromOffset(item.x, item.y)
			ui.Rotation += item.w * dt
			local ratio = item.age / item.life
			if ratio < 0.55 then
				ui.ImageTransparency = if item.glowy then 0.15 else 0
			else
				ui.ImageTransparency = math.clamp((ratio - 0.55) / 0.45, 0, 1)
			end
			if mythic.prism and not item.glowy then
				ui.ImageColor3 = Color3.fromHSV((item.hue + elapsed * 0.4) % 1, 0.5, 1)
			end
			if item.age >= item.life then
				ui:Destroy()
				table.remove(list, i)
			end
		end
	end))

	local done = false
	local guiObject
	local functions = {}
	local function cleanup()
		flag2 = false
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		for _, item in ipairs(list) do
			item.ui:Destroy()
		end
		table.clear(list)
		if guiObject then guiObject:Destroy() end
		frame:Destroy()
		if parent and #instance:GetChildren() <= 1 and #instance2:GetChildren() == 0 then
			parent.Enabled = false
		end
	end
	function functions.Hide(flag)
		if done then return end
		done = true
		if flag then
			cleanup()
			if callback then callback(false) end
			return
		end
		tween(uiScale2, 0.28, { Scale = 0.86 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		for _, descendant in ipairs(frame:GetDescendants()) do
			if descendant:IsA("TextLabel") then
				tween(descendant, 0.28, { TextTransparency = 1 })
			elseif descendant:IsA("UIStroke") then
				tween(descendant, 0.28, { Transparency = 1 })
			elseif descendant:IsA("ImageLabel") then
				tween(descendant, 0.28, { ImageTransparency = 1 })
			elseif descendant:IsA("Frame") and descendant.BackgroundTransparency < 1 then
				tween(descendant, 0.28, { BackgroundTransparency = 1 })
			end
		end
		task.delay(0.3, function()
			cleanup()
			if callback then callback(false) end
		end)
	end

	function functions.SetVisible(visible: boolean)
		if done or not parent then return end
		parent.Enabled = visible
		if guiObject and guiObject:IsA("GuiObject") then guiObject.Visible = visible end
	end

	if not reduced2 then
		tween(uiScale2, 0.34, { Scale = 1 }, Enum.EasingStyle.Back)
		task.delay(0.08, function()
			if done then return end
			uiScale3.Scale = 0
			frame9.Rotation = -35
			tween(uiScale3, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
			tween(frame9, 0.55, { Rotation = 0 }, Enum.EasingStyle.Back)
		end)
		task.delay(0.14, function()
			if done then return end
			frame6.Visible = true
			tween(
				uiGradient2,
				0.65,
				{ Offset = Vector2.new(1.2, 0) },
				Enum.EasingStyle.Sine,
				Enum.EasingDirection.InOut
			)
		end)
		if mythic.prism or data.rarity == "Secret" then
			task.delay(1.4, function()
				if done then return end
				uiGradient2.Offset = Vector2.new(-1.2, 0)
				tween(
					uiGradient2,
					0.65,
					{ Offset = Vector2.new(1.2, 0) },
					Enum.EasingStyle.Sine,
					Enum.EasingDirection.InOut
				)
			end)
		end
	end
	if flag then
		announceSound()
	else
		(object[data.rarity] or object.Mythic)()
		task.delay(RareHatchBanner.CHORD_AT, function()
			if not done then guiObject = screenPulse(data.rarity, reduced2) end
		end)
		task.delay(if reduced2 then 0 else 0.12, function()
			if not done then burst() end
		end)
	end

	local oddsValue = NumberFormat.OddsValue(tonumber(data.oneIn) or 1)
	if flag then
		textLabel2.Text = NumberFormat.OddsShort(oddsValue)

		tween(frame8, 2.6, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
		task.delay(2.6, function() functions.Hide(false) end)
		return functions
	end
	task.spawn(function()
		local duration = if reduced2 then 0 else 0.8
		local startTime = os.clock()
		local lastScaledProgress = -1
		while not done and os.clock() - startTime < duration do
			local progress = (os.clock() - startTime) / duration
			local remaining = 1 - (1 - progress) ^ 3
			local clamped = math.max(1, math.floor(oddsValue ^ remaining))
			textLabel2.Text = "1 in " .. commas(clamped)
			local scaledProgress = math.floor(progress * 7)
			if scaledProgress ~= lastScaledProgress then
				lastScaledProgress = scaledProgress
				if not flag then
					sfx("CineTick", 0.25, 1 + progress * 0.6)
				end
			end
			RunService.RenderStepped:Wait()
		end
		if not done then
			textLabel2.Text = NumberFormat.OddsFull(oddsValue)
			local uiScale = new("UIScale", { Scale = 1.22 }, textLabel2)
			tween(uiScale, 0.26, { Scale = 1 }, Enum.EasingStyle.Back)
			if not reduced2 then
				sfx("CineTick", 0.5, 1.9)
			end
		end
	end)

	local duration = if flag then 2.6 else 5
	tween(frame8, duration, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
	task.delay(duration, function() functions.Hide(false) end)
	return functions
end

return RareHatchBanner