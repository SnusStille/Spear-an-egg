local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local WorldAnnouncer = {}
WorldAnnouncer.Crossed = Instance.new("BindableEvent")

local FredokaOne = Enum.Font.FredokaOne

local flag = false

local sfx = {
	Beefy = "rbxassetid://9119228137",
	Beefy2 = "rbxassetid://9119227910",
	Grit = "rbxassetid://9114373678",
	Shimmer = "rbxassetid://9125646917",
	Mystic = "rbxassetid://9125647212",
	Deep = "rbxassetid://9126232192",
	Flame = "rbxassetid://9114463208",
	Boom = "rbxassetid://9114362615",
	Bubbles = "rbxassetid://9113604979",
	DeepBubbles = "rbxassetid://9120310564",
	Energy = "rbxassetid://9114340693",
	Ice = "rbxassetid://9114863539",
	Quake = "rbxassetid://9114221261",
	Chime = "rbxassetid://9116394876",
	Glow = "rbxassetid://9116395089",
	Hit = "rbxassetid://9120809783",
	Thump = "rbxassetid://1837830314",
}
WorldAnnouncer.SFX = sfx

local function L(id: string, vol: number, pitch: number, tp: number?, len: number?)
	return { id = id, vol = vol, pitch = pitch, tp = tp, len = len }
end
local dict = {
	Meadow = { L(sfx.Beefy, 1.5, 1.15, 0.05), L(sfx.Hit, 0.45, 1.3, 0, 0.6) },
	Forest = { L(sfx.Beefy, 1.7, 0.7), L(sfx.Shimmer, 1.4, 0.8, 1.15), L(sfx.Thump, 0.22, 0.9, 0, 1.2) },
	Desert = { L(sfx.Grit, 4.5, 0.85), L(sfx.Beefy2, 1.6, 0.75, 0.12), L(sfx.Hit, 0.4, 1, 0, 0.6) },
	Volcano = { L(sfx.Flame, 0.75, 0.9, 0.2), L(sfx.Thump, 0.2, 0.7, 0, 1.2), L(sfx.Boom, 0.6, 1, 0, 1) },
	Savanna = { L(sfx.Grit, 4, 0.7), L(sfx.Thump, 0.3, 1, 0, 1) },
	Jungle = { L(sfx.Mystic, 2.2, 0.75, 1.2), L(sfx.Hit, 0.5, 0.8, 0, 0.7) },
	Lagoon = { L(sfx.Bubbles, 0.8, 0.95), L(sfx.Thump, 0.25, 1.1, 0, 1) },
	Frostpeak = {
		L(sfx.Ice, 0.6, 1.3, 0.1, 1),
		L(sfx.Shimmer, 1.3, 1.4, 1.15),
		L(sfx.Chime, 2.5, 1.5),
		L(sfx.Hit, 0.55, 1.6, 0, 0.5),
	},
	Primeval = { L(sfx.Quake, 0.55, 1, 0.25, 1.3), L(sfx.Thump, 0.3, 0.8, 0, 1.2), L(sfx.Hit, 0.45, 0.75, 0, 0.7) },
	Abyss = { L(sfx.DeepBubbles, 0.35, 0.85), L(sfx.Energy, 0.55, 0.6, 0.45), L(sfx.Thump, 0.25, 0.7, 0, 1.2) },
	JadeRuins = { L(sfx.Shimmer, 1.3, 0.9, 1.15), L(sfx.Chime, 2.5, 0.8), L(sfx.Hit, 0.4, 0.9, 0, 0.6) },
	Paradise = {
		L(sfx.Chime, 3, 1.15),
		L(sfx.Shimmer, 1, 1.2, 1.15),
		L(sfx.Glow, 4, 1, 0, 1.6),
		L(sfx.Thump, 0.2, 1.2, 0, 0.9),
	},
	Umbral = { L(sfx.Energy, 0.7, 0.5, 0.45), L(sfx.Deep, 1.4, 0.65, 0.25), L(sfx.Thump, 0.3, 0.6, 0, 1.3) },
	Wasteland = { L(sfx.Grit, 4, 0.62), L(sfx.Energy, 0.45, 0.8, 0.45), L(sfx.Hit, 0.4, 0.85, 0, 0.6) },
	Celestial = {
		L(sfx.Chime, 3.5, 1, 0, 2.2),
		L(sfx.Shimmer, 1.3, 1.25, 1.15),
		L(sfx.Glow, 4.5, 1.1, 0, 2),
		L(sfx.Boom, 0.35, 1.4, 0, 0.7),
	},

	ShatteredReality = {
		L(sfx.Energy, 0.6, 0.55, 0.45),
		L(sfx.Mystic, 1.8, 0.6, 1.2),
		L(sfx.Boom, 0.4, 0.8, 0, 0.8),
		L(sfx.Thump, 0.28, 0.65, 0, 1.2),
	},
}

local timePositions = {
	[sfx.Thump] = 0.6, [sfx.Grit] = 0.25, [sfx.Bubbles] = 0.1, [sfx.Quake] = 0.6, [sfx.Deep] = 0.35,
	[sfx.Beefy2] = 0.15, [sfx.Beefy] = 0.05, [sfx.Flame] = 0.2, [sfx.Energy] = 0.7, [sfx.Ice] = 0.15,
}

task.spawn(function()
	local sounds = {}
	for _, soundId in pairs(sfx) do
		local sound = Instance.new("Sound")
		sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
		sound.SoundId = soundId
		table.insert(sounds, sound)
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(sounds) end)
	for _, sound in ipairs(sounds) do
		sound:Destroy()
	end
	local set = {}
	for _, list in pairs(dict) do
		for _, item in ipairs(list) do
			local tp = timePositions[item.id] or item.tp or 0
			local text = item.id .. "@" .. tp
			if not set[text] then
				set[text] = true
				local sound = Instance.new("Sound")
				sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
				sound.SoundId = item.id
				sound.Volume = 0
				sound.Parent = SoundService
				sound.TimePosition = tp
				sound:Play()
				task.delay(0.6, function() sound:Destroy() end)
				task.wait(0.03)
			end
		end
	end
end)

local soundIds = {
	Tnn = "rbxassetid://9116713055",
	Ding = "rbxassetid://9116224196",
	Sparkle = sfx.Chime,
	Woosh = "rbxassetid://9113169562",
}
local timePositions2 = { [soundIds.Tnn] = 0.012, [soundIds.Ding] = 0.02, [soundIds.Woosh] = 0.02 }
local list = { 0, 2, 4, 7, 9, 12, 14, 16 }

local v = 0
local worldStingers = {}
local lastTime = -math.huge
WorldAnnouncer.StingerEnabled = true
WorldAnnouncer.StingerVolume = 1
task.spawn(function()
	local sounds = {}
	for _, soundId in pairs(soundIds) do
		local sound = Instance.new("Sound")
		sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
		sound.SoundId = soundId
		table.insert(sounds, sound)
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(sounds) end)
	for _, sound in ipairs(sounds) do
		sound.Volume = 0
		sound.Parent = SoundService
		sound.TimePosition = timePositions2[sound.SoundId] or 0
		sound:Play()
		task.delay(0.6, function() sound:Destroy() end)
	end
end)

local function stingLayer(soundId: string, p: number, playbackSpeed: number, duration: number)
	local worldStinger = Instance.new("Sound")
	worldStinger.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
	worldStinger.Name = "WorldStinger"
	worldStinger.SoundId = soundId
	worldStinger.Volume = p * 0.6
	worldStinger.PlaybackSpeed = playbackSpeed
	worldStinger.Parent = SoundService
	worldStinger.TimePosition = timePositions2[soundId] or 0
	worldStinger:Play()
	table.insert(worldStingers, worldStinger)
	worldStinger.Ended:Once(function() worldStinger:Destroy() end)
	task.delay(duration, function()
		if worldStinger.Parent then
			TweenService:Create(worldStinger, TweenInfo.new(0.3), { Volume = 0 }):Play()
			task.delay(0.32, function() worldStinger:Destroy() end)
		end
	end)
end

local function playStinger(flag: boolean)
	if not WorldAnnouncer.StingerEnabled or WorldAnnouncer.StingerVolume <= 0 then return end
	local now = os.clock()
	if now - lastTime < 0.06 then
		task.delay(0.06 - (now - lastTime), function() playStinger(true) end)
		return
	end
	local flag2 = now - lastTime < 0.4
	lastTime = now
	v += 1
	local item = list[math.min(v, #list)]
	local playbackSpeed = 0.85 * 2 ^ (item / 12)

	for _, worldStinger in ipairs(worldStingers) do
		if worldStinger.Parent then
			TweenService:Create(worldStinger, TweenInfo.new(0.08), { Volume = 0 }):Play()
			task.delay(0.1, function() worldStinger:Destroy() end)
		end
	end
	worldStingers = {}
	local product = WorldAnnouncer.StingerVolume * ((flag or flag2) and 0.7 or 1)
	stingLayer(soundIds.Tnn, 0.36 * product, 1.45 * (playbackSpeed / 0.85) ^ 0.5, 0.35)
	stingLayer(soundIds.Ding, 0.62 * product, playbackSpeed, if flag then 0.8 else 1.8)
	stingLayer(soundIds.Sparkle, 1.5 * product, playbackSpeed * 1.12, if flag then 0.6 else 1.3)
	if not flag2 then
		task.delay(0.05, function()
			stingLayer(soundIds.Woosh, 0.55 * product, 0.95 + 0.25 * (item / 16), 0.6)
		end)
	end
end

function WorldAnnouncer.PreviewStinger(value: number?, flag: boolean?)
	v = (value or 1) - 1
	lastTime = -math.huge
	playStinger(flag == true)
	return worldStingers
end

local list2 = { L(sfx.Beefy, 1.5, 1, 0.05), L(sfx.Hit, 0.4, 1, 0, 0.6) }
WorldAnnouncer.WORLD_CUES = dict

local currentWorldAnnouncer
local list3 = {}
local v2 = 0
local list4 = {}
local endTime = 0
local lastTime2 = -math.huge

local lastTime3 = -math.huge
local heartbeatConnection

local function brighten(accent: Color3, alpha: number): Color3
	return accent:Lerp(Color3.new(1, 1, 1), alpha)
end
local function darken(accent: Color3, alpha: number): Color3
	return accent:Lerp(Color3.new(0, 0, 0), alpha)
end

local function makeSlot(parent)
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, 0)
	frame.Size = UDim2.new(1, 0, 0, 50)
	frame.BackgroundTransparency = 1
	frame.Visible = false
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = frame
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.new(1, 0, 0, 18)
	textLabel.Font = FredokaOne
	textLabel.TextSize = 16
	textLabel.Text = "ENTERING"
	textLabel.Visible = false
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 1.6
	uiStroke.Color = Color3.fromRGB(25, 22, 34)
	uiStroke.Parent = textLabel
	textLabel.Parent = frame
	local function nameLabel(zIndex: number)
		local textLabel = Instance.new("TextLabel")
		textLabel.BackgroundTransparency = 1
		textLabel.Position = UDim2.fromOffset(0, 0)
		textLabel.Size = UDim2.new(1, 0, 1, 0)
		textLabel.Font = FredokaOne
		textLabel.TextSize = 34
		textLabel.TextColor3 = Color3.new(1, 1, 1)
		textLabel.ZIndex = zIndex
		local uiStroke = Instance.new("UIStroke")
		uiStroke.LineJoinMode = Enum.LineJoinMode.Round
		uiStroke.Parent = textLabel
		textLabel.Parent = frame
		return textLabel, uiStroke
	end
	local glow, glowStroke = nameLabel(1)
	glow.TextTransparency = 1
	glowStroke.Thickness = 4
	local name, stroke = nameLabel(2)
	stroke.Thickness = 3.2
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Parent = name
	local frame2 = Instance.new("Frame")
	frame2.AnchorPoint = Vector2.new(0.5, 0)
	frame2.Position = UDim2.new(0.5, 0, 0, 68)
	frame2.Size = UDim2.fromOffset(0, 4)
	frame2.Visible = false
	frame2.BorderSizePixel = 0
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(1, 0)
	uiCorner.Parent = frame2
	frame2.Parent = frame
	frame.Parent = parent
	return {
		root = frame, caption = textLabel, name = name, glow = glow, glowStroke = glowStroke, stroke = stroke,
		gradient = uiGradient, scale = uiScale, line = frame2, tweens = {},
	}
end
local function ensureGui()
	if currentWorldAnnouncer and currentWorldAnnouncer.Parent then return end
	local worldAnnouncer = Instance.new("ScreenGui")
	worldAnnouncer.Name = "WorldAnnouncer"
	worldAnnouncer.ResetOnSpawn = false
	worldAnnouncer.IgnoreGuiInset = true
	worldAnnouncer.DisplayOrder = 6

	local band = Instance.new("Frame")
	band.Name = "Band"
	band.Position = UDim2.new(0, 0, 0, 150)
	band.Size = UDim2.new(1, 0, 0, 50)
	band.BackgroundColor3 = Color3.fromRGB(14, 22, 34)
	band.BackgroundTransparency = 1
	band.BorderSizePixel = 0
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.18, 0.15),
		NumberSequenceKeypoint.new(0.82, 0.15), NumberSequenceKeypoint.new(1, 1),
	})
	uiGradient.Parent = band
	band.Parent = worldAnnouncer
	local holder = Instance.new("Frame")
	holder.Name = "Holder"
	holder.Position = UDim2.new(0, 0, 0, 150)
	holder.Size = UDim2.new(1, 0, 0, 50)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = true
	holder.Parent = worldAnnouncer
	list3 = { makeSlot(holder), makeSlot(holder) }

	local currentCamera = workspace.CurrentCamera
	local function rescale()
		local clamped = math.clamp(currentCamera.ViewportSize.Y / 820, 0.55, 1.15)
		for _, item in ipairs(list3) do
			item.name.TextSize = math.floor(clamped * 34)
			item.glow.TextSize = math.floor(clamped * 34)
		end
	end
	rescale()
	currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)

	local edgePulse = Instance.new("Frame")
	edgePulse.Name = "EdgePulse"
	edgePulse.Size = UDim2.fromScale(1, 1)
	edgePulse.BackgroundTransparency = 1
	edgePulse.ZIndex = 0
	for _, v in ipairs({ 0, 1 }) do
		local frame = Instance.new("Frame")
		frame.Name = v == 0 and "Left" or "Right"
		frame.AnchorPoint = Vector2.new(v, 0)
		frame.Position = UDim2.fromScale(v, 0)
		frame.Size = UDim2.fromScale(0.16, 1)
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = Color3.new(1, 1, 1)
		frame.BackgroundTransparency = 1
		local uiGradient2 = Instance.new("UIGradient")
		uiGradient2.Rotation = if v == 0 then 0 else 180
		uiGradient2.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.6, 0.85),
			NumberSequenceKeypoint.new(1, 1),
		})
		uiGradient2.Parent = frame
		frame.Parent = edgePulse
	end
	edgePulse.Parent = worldAnnouncer
	worldAnnouncer.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	currentWorldAnnouncer = worldAnnouncer
end

local function play(p, tweenInfo, goal, p2)
	local tween = TweenService:Create(p2 or p.root, tweenInfo, goal)
	table.insert(p.tweens, tween)
	tween:Play()
end

local function cancel(p)
	for _, tween in ipairs(p.tweens) do
		tween:Cancel()
	end
	table.clear(p.tweens)
end

local function setAlpha(data, alpha: number)
	data.caption.TextTransparency = alpha
	data.name.TextTransparency = alpha
	data.stroke.Transparency = alpha
	data.line.BackgroundTransparency = alpha
end

local function fadeSlot(data, duration: number)
	cancel(data)
	local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	for _, v in ipairs({ data.caption, data.name, data.glow }) do
		play(data, tweenInfo, { TextTransparency = 1 }, v)
	end
	play(data, tweenInfo, { Transparency = 1 }, data.stroke)
	play(data, tweenInfo, { Transparency = 1 }, data.glowStroke)
	play(data, tweenInfo, { BackgroundTransparency = 1 }, data.line)
	local root = data.root
	task.delay(duration + 0.02, function()
		if flag then root.Visible = false end
	end)
end

local function exitSlot(data, duration: number, flag: boolean?)
	cancel(data)
	local tweenInfo = TweenInfo.new(
		duration,
		Enum.EasingStyle.Quad,
		if flag then Enum.EasingDirection.InOut else Enum.EasingDirection.In
	)
	play(data, tweenInfo, { Position = UDim2.new(0.5, 0, 0, if flag then data.root.AbsoluteSize.Y else 24) })
	for _, v in ipairs({ data.caption, data.name }) do
		play(data, tweenInfo, { TextTransparency = 1 }, v)
	end
	play(data, tweenInfo, { Transparency = 1 }, data.stroke)
	play(data, tweenInfo, { BackgroundTransparency = 1 }, data.line)
	play(data, tweenInfo, { TextTransparency = 1 }, data.glow)
	play(data, tweenInfo, { Transparency = 1 }, data.glowStroke)
	local root = data.root
	task.delay(duration + 0.02, function()
		if list3[v2] ~= data then root.Visible = false end
	end)
end

function WorldAnnouncer.LastCueClock()
	return lastTime3
end

local sounds = {}
local function playCue(key: string, flag: boolean)
	local now = os.clock()
	if now - lastTime3 < 0.05 then return end
	lastTime3 = now

	for _, sound in ipairs(sounds) do
		TweenService:Create(sound, TweenInfo.new(0.1), { Volume = 0 }):Play()
		task.delay(0.12, function() sound:Destroy() end)
	end
	sounds = {}
	local list = dict[key] or list2
	for i, item in ipairs(list) do
		if not flag or i == 1 or i == #list then
			local sound = Instance.new("Sound")
			sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
			sound.SoundId = item.id
			sound.Volume = item.vol * (flag and 0.8 or 1) * 0.6
			sound.PlaybackSpeed = item.pitch * (flag and 1.04 or 1)
			sound.Parent = SoundService
			sound.TimePosition = timePositions[item.id] or item.tp or 0
			sound:Play()
			table.insert(sounds, sound)
			local duration = math.min(item.len or 2.4, if flag then 0.9 else 2.4)
			task.delay(duration, function()
				if sound.Parent then
					TweenService:Create(sound, TweenInfo.new(0.25), { Volume = 0 }):Play()
					task.delay(0.27, function() sound:Destroy() end)
				end
			end)
		end
	end
end

function WorldAnnouncer.PreviewCue(p: string, flag: boolean?)
	lastTime3 = -math.huge
	playCue(p, flag == true)
	return sounds
end

local function placeBand()
	local currentWorldAnnouncer2 = currentWorldAnnouncer
	if not currentWorldAnnouncer2 then return end
	local playerGui = Players.LocalPlayer:FindFirstChild("PlayerGui")
	local throwHUD = playerGui and playerGui:FindFirstChild("ThrowHUD")
	local luckCounter = throwHUD and throwHUD:FindFirstChild("LuckCounter")
	local yOffset = 150

	local guiInset = game:GetService("GuiService"):GetGuiInset()
	if luckCounter and luckCounter.AbsoluteSize.Y > 0 then
		yOffset = luckCounter.AbsolutePosition.Y + guiInset.Y + luckCounter.AbsoluteSize.Y + 6
	end
	local yOffset2 = math.floor(math.clamp(workspace.CurrentCamera.ViewportSize.Y / 820, 0.55, 1.15) * 50)
	for _, childName in ipairs({ "Band", "Holder" }) do
		local child = currentWorldAnnouncer2:FindFirstChild(childName)
		if child then
			child.Position = UDim2.new(0, 0, 0, yOffset)
			child.Size = UDim2.new(1, 0, 0, yOffset2)
		end
	end
	for _, item in ipairs(list3) do
		item.root.Size = UDim2.new(1, 0, 0, yOffset2)
	end
end

local function show(data, flag2: boolean)
	ensureGui()
	placeBand()

	if flag then return end

	local duration = if flag2 then 0.15 else 0.34
	local item = list3[v2]
	local visible = item ~= nil and item.root.Visible
	v2 = if v2 == 1 then 2 else 1
	local item2 = list3[v2]
	if visible then exitSlot(item, duration, true) end
	cancel(item2)
	local accent = data.Accent or Color3.fromRGB(255, 214, 64)
	item2.name.Text = data.DisplayName or data.Id or ""
	item2.glow.Text = item2.name.Text
	item2.gradient.Color = ColorSequence.new(brighten(accent, 0.72), brighten(accent, 0.12))
	item2.stroke.Color = darken(accent, 0.72)
	item2.glowStroke.Color = brighten(accent, 0.25)
	item2.line.BackgroundColor3 = brighten(accent, 0.2)

	item2.root.Position = UDim2.new(0.5, 0, 0, -item2.root.AbsoluteSize.Y)
	item2.root.Visible = true

	setAlpha(item2, if visible then 0 else 1)
	item2.glow.TextColor3 = brighten(accent, 0.25)
	item2.glow.TextTransparency = 0.25
	item2.glowStroke.Transparency = 0.2
	item2.scale.Scale = if visible then 1 else 1.08
	item2.line.Size = UDim2.fromOffset(0, 4)

	local tweenInfo
	if visible then
		tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	else
		tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end
	local tweenInfo2 = TweenInfo.new(duration * 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	play(item2, tweenInfo, { Position = UDim2.new(0.5, 0, 0, 0) })
	play(item2, tweenInfo, { Scale = 1 }, item2.scale)
	for _, v in ipairs({ item2.caption, item2.name }) do
		play(item2, tweenInfo2, { TextTransparency = 0 }, v)
	end
	play(item2, tweenInfo2, { Transparency = 0 }, item2.stroke)
	play(item2, tweenInfo2, { BackgroundTransparency = 0.1 }, item2.line)

	local tweenInfo3 = TweenInfo.new(duration + 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	play(item2, tweenInfo3, { Transparency = 1 }, item2.glowStroke)
	play(item2, tweenInfo3, { TextTransparency = 1 }, item2.glow)
	play(item2, TweenInfo.new(duration + 0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(math.min(380, #item2.name.Text * 26 + 40), 4),
	}, item2.line)
	playCue(data.Id or "", flag2)
	playStinger(flag2)
	WorldAnnouncer.Crossed:Fire(data)

	local edgePulse = currentWorldAnnouncer and currentWorldAnnouncer:FindFirstChild("EdgePulse")
	if edgePulse then
		for _, frame in ipairs(edgePulse:GetChildren()) do
			if frame:IsA("Frame") then
				frame.BackgroundColor3 = brighten(accent, 0.35)
				frame.BackgroundTransparency = if flag2 then 0.74 else 0.62
				TweenService:Create(
					frame,
					TweenInfo.new(if flag2 then 0.3 else 0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ BackgroundTransparency = 1 }
				):Play()
			end
		end
	end
end

function WorldAnnouncer.Enter(p)
	if not p then return end
	table.insert(list4, p)
	while #list4 > 2 do
		local v = table.remove(list4, 1)
		if v then
			playCue(v.Id or "", true)
			playStinger(true)
			WorldAnnouncer.Crossed:Fire(v)
		end
	end
	if heartbeatConnection then return end
	heartbeatConnection = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if #list4 == 0 or now < endTime then return end
		local data = table.remove(list4, 1)
		local flag = #list4 > 0 or now - lastTime2 < 0.75
		lastTime2 = now
		show(data, flag)
		endTime = now + (#list4 > 0 and 0.15 or flag and 0.2 or 0.4)
	end)
end

function WorldAnnouncer.FadeForSelection(value: number?)
	flag = true
	table.clear(list4)
	for _, item in ipairs(list3) do
		if item.root.Visible then fadeSlot(item, value or 0.35) end
	end
end

function WorldAnnouncer.Clear(value: number?)
	flag = false
	table.clear(list4)
	v = 0
	lastTime = -math.huge
	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
	endTime = 0
	lastTime2 = -math.huge
	local duration = value or 0.3
	local band = currentWorldAnnouncer and currentWorldAnnouncer:FindFirstChild("Band")
	if band then
		if duration <= 0 then
			band.BackgroundTransparency = 1
		else
			TweenService:Create(band, TweenInfo.new(duration), { BackgroundTransparency = 1 }):Play()
		end
	end
	for i, item in ipairs(list3) do
		if duration <= 0 then
			cancel(item)
			item.root.Visible = false
		elseif item.root.Visible then
			if i == v2 then v2 = 0 end
			exitSlot(item, duration)
		end
	end
	v2 = 0
	if duration <= 0 then
		for _, sound in ipairs(sounds) do
			sound:Destroy()
		end
		sounds = {}
		for _, worldStinger in ipairs(worldStingers) do
			worldStinger:Destroy()
		end
		worldStingers = {}
	end
end

return WorldAnnouncer