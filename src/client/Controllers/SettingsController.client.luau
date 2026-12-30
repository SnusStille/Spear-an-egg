local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HudStyle = require(Shared:WaitForChild("HudStyle"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local new = HudStyle.new
local LocalPlayer = Players.LocalPlayer

local function group(name: string, parent): Instance?
	local soundGroup = parent:FindFirstChild(name)
	if soundGroup and soundGroup:IsA("SoundGroup") then return soundGroup end
	local soundGroup2 = Instance.new("SoundGroup")
	soundGroup2.Name = name
	soundGroup2.Parent = parent
	return soundGroup2
end

local instance = group("Music", SoundService)
local soundGroup = group("MusicSetting", instance)
local soundGroup2 = group("WorldMusic", soundGroup)
local soundGroup3 = group("SFX", SoundService)
local function route(descendant)
	if descendant:IsA("Sound") then
		if descendant.Name == "LiveEventMusic" then
			descendant.SoundGroup = soundGroup2
			descendant:GetPropertyChangedSignal("SoundGroup"):Connect(function()
				if descendant.SoundGroup ~= soundGroup2 then descendant.SoundGroup = soundGroup2 end
			end)
		elseif descendant.Name == "BackgroundMusic" then
			descendant.SoundGroup = soundGroup2
		elseif descendant.SoundGroup == nil then
			descendant.SoundGroup = soundGroup3
		end
	elseif
		descendant:IsA("SoundGroup")
		and descendant.Parent == SoundService
		and descendant ~= instance
		and descendant ~= soundGroup3
		and descendant.Name ~= "HuntScore"
		and descendant:GetAttribute("OwnVolume") ~= true
	then
		descendant.Parent = soundGroup3
	end
end
for _, instance2 in ipairs({ Workspace, SoundService, LocalPlayer:WaitForChild("PlayerGui") }) do
	for _, descendant in ipairs(instance2:GetDescendants()) do
		route(descendant)
	end
	instance2.DescendantAdded:Connect(route)
end

local config = {
	ClassicEaster = { id = "rbxassetid://1836009208", speed = 1, bassTrim = -3, vol = 0.22 },
	InAPickle = { id = "rbxassetid://9046513297", speed = 1, bassTrim = -4, vol = 0.2808 },
	MagicAndMayhem = { id = "rbxassetid://1841593987", speed = 0.92, bassTrim = -4, vol = 0.36 },
}
local classicEaster = config.ClassicEaster
local backgroundMusic = SoundService:FindFirstChild("BackgroundMusic")
if not backgroundMusic then
	local backgroundMusic2 = Instance.new("Sound")
	backgroundMusic2.Name = "BackgroundMusic"
	backgroundMusic2.SoundId = classicEaster.id
	backgroundMusic2.Looped = true
	backgroundMusic2.PlaybackSpeed = classicEaster.speed
	backgroundMusic2.Volume = 0
	backgroundMusic2.SoundGroup = soundGroup2
	local bassTrim = Instance.new("EqualizerSoundEffect")
	bassTrim.Name = "BassTrim"
	bassTrim.LowGain = classicEaster.bassTrim
	bassTrim.MidGain = 0
	bassTrim.HighGain = 0
	bassTrim.Parent = backgroundMusic2
	backgroundMusic2.Parent = SoundService
	backgroundMusic = backgroundMusic2
end
backgroundMusic.Volume = 0
if not backgroundMusic.IsPlaying then backgroundMusic:Play() end

local flag = false

local RunService = game:GetService("RunService")

local backgroundMusic2 = backgroundMusic

local classicEasterVol = classicEaster.vol

local v = 0

local throwAreaMusic = Instance.new("Sound")
throwAreaMusic.Name = "ThrowAreaMusic"
throwAreaMusic.SoundId = ""
throwAreaMusic.Looped = true
throwAreaMusic.Volume = 0
throwAreaMusic.SoundGroup = soundGroup
throwAreaMusic.Parent = SoundService
local function setRegion()
	local timeLength = throwAreaMusic.TimeLength
	if timeLength > 15 then
		throwAreaMusic.PlaybackRegionsEnabled = true
		throwAreaMusic.PlaybackRegion = NumberRange.new(10, timeLength)
		throwAreaMusic.LoopRegion = NumberRange.new(10, timeLength)
	end
end
if throwAreaMusic.IsLoaded then
	setRegion()
else
	throwAreaMusic.Loaded:Connect(setRegion)
end

local config2 = {
	MotivatingForcesA = { id = "rbxassetid://1847681727", vol = 0.22, start = 0 },
	RunningFasterA = { id = "rbxassetid://1847683499", vol = 0.34, start = 0 },
}
local runningFasterA = config2.RunningFasterA

local throwSequenceMusic = Instance.new("Sound")
throwSequenceMusic.Name = "ThrowSequenceMusic"
throwSequenceMusic.Looped = true
throwSequenceMusic.Volume = 0
throwSequenceMusic.SoundGroup = soundGroup

throwSequenceMusic.SoundId = runningFasterA.id
throwSequenceMusic.Parent = SoundService
task.spawn(function()
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({ throwSequenceMusic }) end)
end)
local v2 = 0
local v3 = 1
local function smooth(x: number): number
	return x * x * (3 - x * 2)
end
local function seqTrack()
	local throwMusicId = SoundService:GetAttribute("ThrowMusicId")
	if type(throwMusicId) == "number" then
		throwMusicId = "rbxassetid://" .. tostring(throwMusicId)
	end
	if type(throwMusicId) == "string" and throwMusicId ~= "" then
		if not throwMusicId:find("rbxassetid") then
			throwMusicId = "rbxassetid://" .. throwMusicId
		end
		return throwMusicId, runningFasterA.vol, 0
	end
	return runningFasterA.id, runningFasterA.vol, runningFasterA.start
end
local vol2 = runningFasterA.vol

local sum = 1
local elapsed = 0
local function stepThrowMusic(dt: number, inThrowCinematic: boolean, p: number, flag: boolean)
	local throwMusicOn = inThrowCinematic and LocalPlayer:GetAttribute("ThrowMusicOn") == true
	if throwMusicOn then
		elapsed = 0
	else
		elapsed += dt
	end
	local v
	if (tonumber(SoundService:GetAttribute("ThrowSfxDuckUntil")) or 0) > os.clock() then
		v = 0.5
	else
		v = 1
	end
	sum += (v - sum) * (1 - math.exp(-dt * (v < sum and 30 or 5)))
	if throwMusicOn then
		if not throwSequenceMusic.IsPlaying then
			local soundId, vol, timePosition = seqTrack()
			vol2 = vol
			if throwSequenceMusic.SoundId ~= soundId then throwSequenceMusic.SoundId = soundId end
			throwSequenceMusic.TimePosition = timePosition
			throwSequenceMusic:Play()

			if not throwSequenceMusic.IsLoaded then v2 = 0 end
		end
		if not throwSequenceMusic.IsLoaded then v2 = 0 end
		v2 = math.min(1, v2 + dt / 0.6)
	else
		v2 = math.max(0, v2 - dt / 1.3)
		if v2 <= 0 and throwSequenceMusic.IsPlaying then throwSequenceMusic:Stop() end
	end

	local v4 = not inThrowCinematic or elapsed > 3 and flag
	if throwMusicOn or inThrowCinematic and v3 < 1 and not v4 then
		v3 = math.max(0, v3 - dt / 0.45)
	elseif v4 then
		v3 = math.min(1, v3 + dt / 2.2)
	end
	throwSequenceMusic.Volume = vol2 * smooth(v2) * sum * p
	soundGroup2.Volume = smooth(v3)
end

local flag2 = false
local elapsed2 = 0
local lastTime = -100
local v4 = 1
local v5 = 0
local sum2 = 1
local volume = 0
local startTime
local elapsed3 = 0
local flag3 = false
local function ease(t: number): number
	return t * t * (3 - t * 2)
end

RunService.Heartbeat:Connect(function(dt: number)
	local now = os.clock()

	local inThrowCinematic = LocalPlayer:GetAttribute("InThrowCinematic") == true
		or LocalPlayer:GetAttribute("IsThrowing") == true

	if inThrowCinematic then
		elapsed3 = 0
	else
		elapsed3 += dt
	end
	if elapsed3 > 4 and volume > 0 and instance.Volume < volume * 0.98 and not flag3 then
		flag3 = true
		local tween = game:GetService("TweenService"):Create(instance, TweenInfo.new(1.5, Enum.EasingStyle.Sine), {
			Volume = volume,
		})
		tween.Completed:Connect(function() flag3 = false end)
		tween:Play()
	end

	if flag2 then
		elapsed2 += dt
		if elapsed2 >= 0.8 then
			flag2 = false
			lastTime = now
		end
	end

	local elapsed = now - lastTime

	local liveEventMusicOn = SoundService:GetAttribute("LiveEventMusicOn") == true

	local liveEventMusicFade = tonumber(SoundService:GetAttribute("LiveEventMusicFade"))
	if flag2 or liveEventMusicOn then
		v4 = math.max(0, v4 - dt / (if liveEventMusicOn and liveEventMusicFade then liveEventMusicFade else 0.55))
		if elapsed >= 0.15 then v5 = math.min(1, v5 + dt / 0.8) end
	else
		v5 = math.max(0, v5 - dt / 0.55)
		if elapsed >= 0.15 then v4 = math.min(1, v4 + dt / (liveEventMusicFade or 0.8)) end
	end

	volume = math.max(volume, instance.Volume)
	local v6 = if instance.Volume < volume * 0.9 then 0.35 else 1
	sum2 += (v6 - sum2) * (1 - math.exp(-dt * 4))

	if v5 > 0 and not throwAreaMusic.IsPlaying then
		if startTime and now - startTime < 60 and throwAreaMusic.TimePosition >= 10 then
			throwAreaMusic:Resume()
		else
			throwAreaMusic.TimePosition = 10
			throwAreaMusic:Play()
		end
	elseif v5 <= 0 and throwAreaMusic.IsPlaying then
		throwAreaMusic:Pause()
		startTime = now
	end
	if v4 > 0 and not backgroundMusic2.IsPlaying then
		backgroundMusic2:Resume()
	elseif v4 <= 0 and backgroundMusic2.IsPlaying then
		backgroundMusic2:Pause()
	end
	if v < 1 and flag then v = math.min(1, v + dt / 2.6) end
	local ease2 = ease(v)
	throwAreaMusic.Volume = ease(v5) * 0.09 * sum2 * ease2
	backgroundMusic2.Volume = classicEasterVol * ease(v4) * ease2
	stepThrowMusic(dt, inThrowCinematic, ease2, volume > 0 and instance.Volume >= volume * 0.95)
end)

local function vol(attributeName: string): number
	local attribute = LocalPlayer:GetAttribute(attributeName)
	return if type(attribute) == "number" then math.clamp(attribute, 0, 1) else 1
end

local UIKit = require(Shared:WaitForChild("UIKit"))
local TextService = game:GetService("TextService")
local fn
local uiKitNew = UIKit.new
local GuiService = game:GetService("GuiService")

local gui = new("ScreenGui", {
	Name = "SettingsPanel",
	ResetOnSpawn = false,
	DisplayOrder = 40,
	IgnoreGuiInset = true,
	Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local object = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(640, 502),
	BackgroundTransparency = 1,
}, gui)

local object2 = new("UIScale", { Name = "Fit" }, object)
local function fit()
	local viewportSize = gui.AbsoluteSize
	if viewportSize.X <= 24 or viewportSize.Y < 1 then return end
	local height = GuiService.TopbarInset.Height
	local x = viewportSize.X - 24
	local y = math.max(120, viewportSize.Y - height - 12)
	local scale = math.min(HudStyle.ScaleFactor(), x / 640, y / 502)
	scale = math.max(scale, math.min(0.7, x / 640))
	object2.Scale = scale
	object.Size = UDim2.fromOffset(640, math.min(502, y / scale))
	object.Position = UDim2.new(0.5, 0, 0, height + 6 + y / 2)
end
fit()
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit)
local object3 = new(
	"CanvasGroup",
	{ Name = "Window", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 },
	object
)
uiKitNew("UICorner", { CornerRadius = UDim.new(0, 18) }, object3)
local object4 = new("UIScale", { Name = "Pop" }, object3)
local object5 = uiKitNew("Frame", {
	Name = "Body",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = UIKit.WHITE,
	BackgroundTransparency = 0.1,
	BorderSizePixel = 0,
	Active = true,
}, object3)
uiKitNew("UICorner", { CornerRadius = UDim.new(0, 18) }, object5)
UIKit.grad(object5, Color3.fromRGB(46, 50, 64), Color3.fromRGB(22, 24, 33))
UIKit.studs(object5, 26, 0.94, 1)

local object6 = uiKitNew("Frame", {
	Name = "BottomShade",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, 140),
	BackgroundColor3 = Color3.new(),
	BorderSizePixel = 0,
	ZIndex = 1,
	Active = false,
}, object5)
uiKitNew("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.55) }, object6)

local scrollingFrame = uiKitNew("ScrollingFrame", {
	Name = "List", Position = UDim2.fromOffset(0, 70), Size = UDim2.new(1, 0, 1, -70), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6,
	ScrollBarImageColor3 = Color3.fromRGB(200, 206, 226), ScrollBarImageTransparency = 0.35, ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(),
	ZIndex = 2,
}, object3)
UIKit.PremiumHeader(object3, {
	colors = { Color3.fromRGB(138, 148, 178), Color3.fromRGB(92, 100, 130), Color3.fromRGB(60, 66, 90) }, height = 70, title = "Settings", textSize = 44,
	titleX = 22,
	titleColors = { Color3.new(1, 1, 1), Color3.fromRGB(226, 232, 248) }, z = 3,
})
uiKitNew("Frame", {
	Name = "HeaderLine",
	Size = UDim2.new(1, 0, 0, 4),
	Position = UDim2.fromOffset(0, 68),
	BackgroundColor3 = UIKit.INK,
	BorderSizePixel = 0,
	ZIndex = 4,
}, object3)
UIKit.Close(object3, {
	position = UDim2.new(1, -16, 0, 33),
	z = 8,
	px = 50,
	onClick = function() fn() end,
})

-- The staff shortcut lives in Settings and is only mounted when the
-- authorized panel has finished loading. F8 remains available on desktop.
task.spawn(function()
	local panel = script.Parent:WaitForChild("LiveEventAdminPanel", 30)
	if not panel then return end
	local function mount(event)
		if event.Name ~= "OpenAdmin" or not event:IsA("BindableEvent") then return end
		if object3:FindFirstChild("StaffMenu") then return end
		UIKit.Button(object3, {
			name = "StaffMenu", text = "Admin", textSize = 19, colors = UIKit.C.Grey,
			size = UDim2.fromOffset(106, 40), anchor = Vector2.new(1, 0.5),
			position = UDim2.new(1, -86, 0, 34), z = 8,
			onClick = function()
				fn()
				event:Fire()
			end,
		})
	end
	panel.ChildAdded:Connect(mount)
	local event = panel:FindFirstChild("OpenAdmin")
	if event then mount(event) end
end)

local object7 = uiKitNew("Frame", {
	Name = "Outline",
	Position = UDim2.fromOffset(2, 2),
	Size = UDim2.new(1, -4, 1, -4),
	BackgroundTransparency = 1,
	ZIndex = 20,
	Active = false,
}, object3)
uiKitNew("UICorner", { CornerRadius = UDim.new(0, 16) }, object7)
UIKit.ink(object7, 4)

local dict = {}
local keys = {}
local debounce = false
local function queueSend(key: string, p: number)
	if dict[key] == nil then table.insert(keys, key) end
	dict[key] = p
	if debounce then return end
	debounce = true
	task.spawn(function()
		while #keys > 0 do
			local v = table.remove(keys, 1)
			local entry = dict[v]
			dict[v] = nil
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")

			local setSetting = remotes and remotes:FindFirstChild("SetSetting")
			if setSetting and entry ~= nil then setSetting:FireServer(v, entry) end
			task.wait(0.2)
		end
		debounce = false
	end)
end

local yOffset = 16
local function caption(text: string)
	local label = UIKit.Label(scrollingFrame, text, 20, {
		Name = "Caption_" .. text, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(255, 214, 90),
		Position = UDim2.fromOffset(22, yOffset), Size = UDim2.fromOffset(200, 24), ZIndex = 3,
	})
	local x = TextService:GetTextSize(text, 20, label.Font, Vector2.new(400, 40)).X
	local object = uiKitNew("Frame", {
		Name = "Rule", Position = UDim2.fromOffset(22 + x + 12, yOffset + 12 - 1), Size = UDim2.new(1, -(32 + x + 24), 0, 2),
		BackgroundColor3 = Color3.fromRGB(255, 214, 90), BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 3,
	}, scrollingFrame)
	uiKitNew("UIGradient", { Transparency = NumberSequence.new(0, 1) }, object)
	yOffset += 30
end
local function rowFrame(name: string, p: string, p2: string, p3: number)
	local object = uiKitNew(
		"Frame",
		{
			Name = name,
			Position = UDim2.fromOffset(16, yOffset),
			Size = UDim2.new(1, -32, 0, 76),
			BackgroundColor3 = UIKit.WHITE,
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			ZIndex = 2,
		},
		scrollingFrame
	)
	uiKitNew("UICorner", { CornerRadius = UDim.new(0, 12) }, object)
	UIKit.grad(object, Color3.fromRGB(40, 44, 58), Color3.fromRGB(26, 28, 38))
	uiKitNew(
		"UIStroke",
		{ Thickness = 2, Color = Color3.fromRGB(10, 11, 16), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		object
	)

	local object8 = uiKitNew("Frame", {
		Name = "Rim",
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Active = false,
	}, object)
	uiKitNew("UICorner", { CornerRadius = UDim.new(0, 10) }, object8)
	local object9 = uiKitNew(
		"UIStroke",
		{ Thickness = 1.5, Color = UIKit.WHITE, Transparency = 0.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		object8
	)
	uiKitNew("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.6),
			NumberSequenceKeypoint.new(0.45, 0.95),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, object9)

	local xOffset = 608 - p3 - 34
	local label = UIKit.Label(object, p, 27, {
		Name = "Title",
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(18, 10),
		Size = UDim2.fromOffset(xOffset, 32),
		ZIndex = 3,
	})
	local label2 = UIKit.Label(object, p2, 17, {
		Name = "Sub",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Color3.fromRGB(176, 184, 206),
		Position = UDim2.fromOffset(18, 44),
		Size = UDim2.fromOffset(xOffset, 22),
		ZIndex = 3,
	})

	for _, v in ipairs({ label, label2 }) do
		local v6 = if v.TextSize > 20 then 18 else 15
		while
			v6 < v.TextSize
			and xOffset < TextService:GetTextSize(v.Text, v.TextSize, v.Font, Vector2.new(4000, 100)).X
		do
			v.TextSize -= 1
		end
	end
	yOffset += 86
	return object
end

local function audioRow(name: string, p: string, attributeName: string, key: string)
	local rowFrame2 = rowFrame(name, name, p, 384)

	local v = 1
	local button
	local function commit(p: number, flag: boolean)
		if p > 0.01 then v = p end
		LocalPlayer:SetAttribute(attributeName, p)
		button.setColors(if p <= 0.001 then UIKit.C.Red else UIKit.C.Grey)
		button.setText(p <= 0.001 and "MUTED" or "MUTE")
		if flag then
			queueSend(key, p)
		end
	end
	local lastTime = 0
	local slider = UIKit.Slider(rowFrame2, {
		width = 268,
		z = 4,
		anchor = Vector2.new(1, 0.5),
		position = UDim2.new(1, -122, 0.5, 0),
		onChange = function(p: number, flag: boolean)
			local flag4 = not flag and os.clock() - lastTime > 0.25
			if flag4 then lastTime = os.clock() end
			commit(p, flag or flag4)
		end,
	})
	button = UIKit.Button(rowFrame2, {
		name = "Mute", size = UDim2.fromOffset(96, 44), anchor = Vector2.new(1, 0.5), position = UDim2.new(1, -14, 0.5, -3), colors = UIKit.C.Grey,
		text = "MUTE", textSize = 21, z = 4, tile = 16,
		onClick = function()
			local v6 = if slider.get() <= 0.001 then v else 0
			slider.set(v6)
			commit(v6, true)
		end,
	})
	return {
		set = function(value: number)
			slider.set(value)
			if value > 0.01 then v = value end
			button.setColors(if value <= 0.001 then UIKit.C.Red else UIKit.C.Grey)
			button.setText(value <= 0.001 and "MUTED" or "MUTE")
		end,
	}
end

local function toggleRow(p: string, p2: string, attributeName: string)
	local rowFrame2 = rowFrame(attributeName, p, p2, 130)
	local rail = uiKitNew("Frame", {
		Name = "State", Size = UDim2.fromOffset(4, 38), Position = UDim2.fromOffset(5, 19),
		BorderSizePixel = 0, ZIndex = 4,
	}, rowFrame2)
	uiKitNew("UICorner", { CornerRadius = UDim.new(1, 0) }, rail)
	local function repaint()
		local on = LocalPlayer:GetAttribute(attributeName) == true
		HudStyle.tween(rail, 0.15, { BackgroundColor3 = if on then Color3.fromRGB(90, 237, 191) else Color3.fromRGB(103, 113, 142) })
	end
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(repaint)
	repaint()
	return UIKit.Toggle(rowFrame2, {
		name = "Toggle", value = LocalPlayer:GetAttribute(attributeName) ~= false, size = Vector2.new(118, 48), z = 4, anchor = Vector2.new(1, 0.5),
		position = UDim2.new(1, -16, 0.5, 0),
		onChange = function(flag: boolean)
			LocalPlayer:SetAttribute(attributeName, flag)

			queueSend(attributeName, if flag then 1 else 0)
		end,
	})
end
caption("AUDIO")
local audioRow2 = audioRow("Music", "Background music volume", "MusicVolume", "Music")
local audioRow3 = audioRow("SFX", "Sound effects volume", "SfxVolume", "Sound")
yOffset += 6
caption("ANIMALS")
local result = toggleRow("View My Animals", "Only changes what you see", "ShowMyPets")
local result2 = toggleRow("View Other Players' Animals", "Only changes what you see", "ShowOtherPets")

local result3 = toggleRow(
	"Full Creature Sizes",
	"Turn off to show giant animals smaller (only for you)",
	"FullCreatureSize"
)

local result4 = toggleRow("Creature Gifts", "Turn off to block creature gift offers", "CreatureGifts")

yOffset += 6
caption("GRAPHICS")
local result5 = toggleRow("Performance Mode", "Reduces particles, lighting and shop effects", "PerformanceMode")
result5.set(LocalPlayer:GetAttribute("PerformanceMode") == true)

yOffset += 6
caption("TRAINING")

local instance2 = rowFrame(
	"AutoTrain",
	"Auto Train",
	"A see-through copy of you keeps training on your machine (pass)",
	150
)
local button
local result6 = UIKit.Toggle(instance2, {
	name = "Toggle", value = LocalPlayer:GetAttribute("AutoTrainOn") ~= false, size = Vector2.new(118, 48), z = 4, anchor = Vector2.new(1, 0.5),
	position = UDim2.new(1, -16, 0.5, 0),
	onChange = function(autoTrainOn: boolean)
		LocalPlayer:SetAttribute("AutoTrainOn", autoTrainOn)

		queueSend("AutoTrain", if autoTrainOn then 1 else 0)
	end,
})
local prices = require(Shared:WaitForChild("LivePrice"))
local function bindPass(control, key)
	prices.Bind(key, nil, function()
		local price = prices.Verified(key)
		control.setText(if not price then tostring(prices.Display(key)) elseif game:GetService("RunService"):IsStudio() then "TEST" else tostring(price) .. " R$")
		control.setColors(if price then UIKit.C.Green else UIKit.C.Grey)
		return true
	end)
end
local function buyPass(key)
	if not prices.Verified(key) then
		require(Shared:WaitForChild("NoticeBanner")).Show("PASS UNAVAILABLE", "Wait for a live price or check back later.", "info")
		return
	end
	local controller = script.Parent:FindFirstChild("PurchaseController")
	local api = controller and controller:FindFirstChild("PurchaseApi")
	if api then
		api:Invoke("Buy", key)
	else
		require(Shared:WaitForChild("NoticeBanner")).Show("SHOP LOADING", "Try again in a moment.", "info")
	end
end
button = UIKit.Button(instance2, {
	name = "GetPass", size = UDim2.fromOffset(130, 44), anchor = Vector2.new(1, 0.5), position = UDim2.new(1, -16, 0.5, -3), colors = UIKit.C.Green,
	text = "GET PASS", textSize = 20, z = 5, tile = 16,
	onClick = function()
		buyPass("AutoTrain")
	end,
})
bindPass(button, "AutoTrain")
local function sync()
	local pass_AutoTrain = LocalPlayer:GetAttribute("Pass_AutoTrain") == true
		or game:GetService("RunService"):IsStudio() and LocalPlayer:GetAttribute("DebugAutoTrainPass") == true
	local toggle = instance2:FindFirstChild("Toggle", true)
	if toggle and toggle:IsA("GuiObject") then toggle.Visible = pass_AutoTrain end
	button.holder.Visible = not pass_AutoTrain

end
sync()
LocalPlayer:GetAttributeChangedSignal("Pass_AutoTrain"):Connect(sync)
LocalPlayer:GetAttributeChangedSignal("DebugAutoTrainPass"):Connect(sync)

yOffset += 6
caption("HATCHES")

local instance3 = rowFrame(
	"AutoSkip",
	"Quick Hatch",
	"Skips to a quick result for hatches you could skip anyway (pass)",
	150
)
local button2
local result7 = UIKit.Toggle(instance3, {
	name = "Toggle", value = LocalPlayer:GetAttribute("AutoSkipOn") == true, size = Vector2.new(118, 48), z = 4, anchor = Vector2.new(1, 0.5),
	position = UDim2.new(1, -16, 0.5, 0),
	onChange = function(autoSkipOn: boolean)
		LocalPlayer:SetAttribute("AutoSkipOn", autoSkipOn)

		queueSend("AutoSkip", if autoSkipOn then 1 else 0)
	end,
})
button2 = UIKit.Button(instance3, {
	name = "GetPass", size = UDim2.fromOffset(130, 44), anchor = Vector2.new(1, 0.5), position = UDim2.new(1, -16, 0.5, -3), colors = UIKit.C.Green,
	text = "GET PASS", textSize = 20, z = 5, tile = 16,
	onClick = function()
		buyPass("AutoSkip")
	end,
})
bindPass(button2, "AutoSkip")
local function sync2()
	local pass_AutoSkip = LocalPlayer:GetAttribute("Pass_AutoSkip") == true
		or game:GetService("RunService"):IsStudio() and LocalPlayer:GetAttribute("DebugAutoSkipPass") == true
	local toggle = instance3:FindFirstChild("Toggle", true)
	if toggle and toggle:IsA("GuiObject") then toggle.Visible = pass_AutoSkip end
	button2.holder.Visible = not pass_AutoSkip
end
sync2()
LocalPlayer:GetAttributeChangedSignal("Pass_AutoSkip"):Connect(sync2)
LocalPlayer:GetAttributeChangedSignal("DebugAutoSkipPass"):Connect(sync2)

local dict2 = {}
local guiObjects = {}
local yOffset2 = yOffset
for _, v6 in ipairs({
	{ "Secret", "Always Show Secret", true },
	{ "Divine", "Always Show Divine", true },
	{ "Titan", "Always Show Titan", false },
	{ "Universe", "Always Show Universe", false },
}) do
	local entry, entry2, entry3 = v6[1], v6[2], v6[3]
	local attributeName = "QHKeep_" .. entry
	local function cur()
		local attribute = LocalPlayer:GetAttribute(attributeName)
		if type(attribute) == "boolean" then return attribute end
		return entry3
	end
	local guiObject = rowFrame(
		attributeName,
		entry2,
		"Quick Hatch keeps the full reveal for " .. entry .. " hatches",
		130
	)
	table.insert(guiObjects, guiObject)
	dict2[attributeName] = {
		cur = cur,
		row = UIKit.Toggle(guiObject, {
			name = "Toggle", value = cur(), size = Vector2.new(118, 48), z = 4, anchor = Vector2.new(1, 0.5), position = UDim2.new(1, -16, 0.5, 0),
			onChange = function(flag: boolean)
				LocalPlayer:SetAttribute(attributeName, flag)

				queueSend(attributeName, if flag then 1 else 0)
			end,
		}),
	}
end

local yOffset3 = yOffset
local function syncQH()
	local pass_AutoSkip = LocalPlayer:GetAttribute("Pass_AutoSkip") == true
		or game:GetService("RunService"):IsStudio() and LocalPlayer:GetAttribute("DebugAutoSkipPass") == true
	for _, guiObject in ipairs(guiObjects) do
		guiObject.Visible = pass_AutoSkip
	end
	scrollingFrame.CanvasSize = UDim2.fromOffset(0, (if pass_AutoSkip then yOffset3 else yOffset2) - 10 + 16)
end
syncQH()
LocalPlayer:GetAttributeChangedSignal("Pass_AutoSkip"):Connect(syncQH)
LocalPlayer:GetAttributeChangedSignal("DebugAutoSkipPass"):Connect(syncQH)

local startTime2 = os.clock()
local function apply()
	soundGroup.Volume = if LocalPlayer:GetAttribute("MusicVolume") ~= nil then vol("MusicVolume") else 0

	if LocalPlayer:GetAttribute("SfxVolume") ~= nil or os.clock() - startTime2 > 12 then
		soundGroup3.Volume = vol("SfxVolume")
	else
		soundGroup3.Volume = 0
	end

	if LocalPlayer:GetAttribute("MusicVolume") ~= nil then flag = true end
end
task.delay(12.2, function() apply() end)
local function syncRows()
	audioRow2.set(vol("MusicVolume"))
	audioRow3.set(vol("SfxVolume"))
	result.set(LocalPlayer:GetAttribute("ShowMyPets") ~= false)
	result2.set(LocalPlayer:GetAttribute("ShowOtherPets") ~= false)
	result3.set(LocalPlayer:GetAttribute("FullCreatureSize") ~= false)
	result4.set(LocalPlayer:GetAttribute("CreatureGifts") ~= false)
	result5.set(LocalPlayer:GetAttribute("PerformanceMode") == true)
	if result7 then result7.set(LocalPlayer:GetAttribute("AutoSkipOn") == true) end
	if result6 then result6.set(LocalPlayer:GetAttribute("AutoTrainOn") ~= false) end
	for _, v in pairs(dict2) do
		v.row.set(v.cur())
	end
end
LocalPlayer:GetAttributeChangedSignal("MusicVolume"):Connect(function()
	apply()
	if not gui.Enabled then syncRows() end
end)
LocalPlayer:GetAttributeChangedSignal("SfxVolume"):Connect(function()
	apply()
	if not gui.Enabled then syncRows() end
end)
LocalPlayer:GetAttributeChangedSignal("ShowMyPets"):Connect(function()
	if not gui.Enabled then syncRows() end
end)
LocalPlayer:GetAttributeChangedSignal("ShowOtherPets"):Connect(function()
	if not gui.Enabled then syncRows() end
end)
LocalPlayer:GetAttributeChangedSignal("FullCreatureSize"):Connect(function()
	if not gui.Enabled then syncRows() end
end)
LocalPlayer:GetAttributeChangedSignal("CreatureGifts"):Connect(function()
	if not gui.Enabled then syncRows() end
end)
LocalPlayer:GetAttributeChangedSignal("PerformanceMode"):Connect(function()
	if not gui.Enabled then syncRows() end
end)
LocalPlayer:GetAttributeChangedSignal("AutoTrainOn"):Connect(function()
	if not gui.Enabled then syncRows() end
end)
apply()
syncRows()

local debounce2 = false
local function open()
	if debounce2 then return end
	debounce2 = true
	MenuMotion.Opened("Settings")
	fit()
	syncRows()
	gui.Enabled = true
	MenuMotion.PlayOpen(object4, object3)
	pcall(function() UIFeedback.Open() end)
	pcall(function() UIFeedback.Focus(true) end)
	pcall(function() UIFeedback.PopText(gui, 0.32) end)
end
fn = function()
	if not debounce2 then return end
	debounce2 = false
	pcall(function() UIFeedback.Close() end)
	pcall(function() UIFeedback.Focus(false) end)
	MenuMotion.Closed("Settings")
	MenuMotion.PlayClose(object4, object3, function()
		if not debounce2 then gui.Enabled = false end
	end)
end
MenuMotion.Register("Settings", { gui = gui, close = function() fn() end })
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") == true then fn() end
end)

local settingsApi = Instance.new("BindableFunction")
settingsApi.Name = "SettingsApi"
function settingsApi.OnInvoke(kind: string)
	if kind == "Close" or (kind ~= "Open" and debounce2) then
		fn()
	else
		open()
	end
	return debounce2
end
settingsApi.Parent = script

gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Functions the bytecode holds but nothing creates:
do
	local v6, v7, v8, instance4 -- captured from code that is gone
	local function maxOption(): number
		local foundIndex = 0
		for i, zone in ipairs(v6.Zones) do
			if not v7.WorldHasRealPets(zone.Id) then
				break
			end
			foundIndex = i
		end
		local distanceForPower = v8.DistanceForPower(tonumber(instance4:GetAttribute("Power")) or 0)
		local foundIndex2 = 1
		for i, zone in ipairs(v6.Zones) do
			if distanceForPower >= zone.StartDistance then foundIndex2 = i end
		end
		return math.max(1, math.min(foundIndex, foundIndex2))
	end

	local instance5, v9, v10, v11 -- captured from code that is gone
	local function show()
		local throwWorld = math.floor(tonumber(instance5:GetAttribute("ThrowWorld")) or 0)
		local zone = v9.Zones[throwWorld]
		v10.Text = if throwWorld >= 1 and zone then string.upper(zone.DisplayName or zone.Id) else "AUTO"
		v10.TextSize = 22
		while v10.TextSize > 15 and v11:GetTextSize(v10.Text, v10.TextSize, v10.Font, Vector2.new(4000, 100)).X > 158 do
			v10.TextSize -= 1
		end
	end

	local fn2, instance6, fn3, v12, list, debounce3, instance7 -- captured from code that is gone
	local function step(dt: number)
		local result = fn2()
		local throwWorld = math.floor(tonumber(instance6:GetAttribute("ThrowWorld")) or 0) + dt
		if throwWorld < 0 then
			throwWorld = result
		elseif throwWorld > result then
			throwWorld = 0
		end
		instance6:SetAttribute("ThrowWorld", throwWorld)
		fn3()

		if v12.ThrowWorld == nil then table.insert(list, "ThrowWorld") end
		v12.ThrowWorld = throwWorld
		if debounce3 then return end
		debounce3 = true
		task.spawn(function()
			while #list > 0 do
				local v = table.remove(list, 1)
				local entry = v12[v]
				v12[v] = nil
				local remotes = instance7:FindFirstChild("Remotes")

				local setSetting = remotes and remotes:FindFirstChild("SetSetting")
				if setSetting and entry ~= nil then setSetting:FireServer(v, entry) end
				task.wait(0.2)
			end
			debounce3 = false
		end)
	end

	local fn4 -- captured from code that is gone
	local function onClick()
		fn4(-1)
	end

	local fn5 -- captured from code that is gone
	local function onClick2()
		fn5(1)
	end
end