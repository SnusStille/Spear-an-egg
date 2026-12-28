local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local RealmGate = require(Shared:WaitForChild("RealmGate"))
local GateChains = require(Shared:WaitForChild("GateChains"))
local FxKit = require(Shared:WaitForChild("FxKit"))
local CardGlam = require(Shared:WaitForChild("CardGlam"))
local RealmMoments = require(Shared:WaitForChild("RealmMoments"))
local Zones = require(Shared:WaitForChild("ZoneConfig")).Zones
local Util = require(
	LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("DimensionCrossingClient"):WaitForChild("Util")
)
local newVector3, newVector2, newCFrame, fromRGB = Vector3.new, Vector2.new, CFrame.new, Color3.fromRGB
local fillColor = fromRGB(150, 66, 255)
local outlineColor = fromRGB(222, 180, 255)
local color = fromRGB(255, 200, 60)
local result = fromRGB(255, 244, 206)
local color2 = fromRGB(18, 14, 26)
local FredokaOne = Enum.Font.FredokaOne

local list = { 0.7, 1.9, 2.95, 3.8, 4.45, 4.95, 5.35, 5.65 }
local isStudio = RunService:IsStudio()

local timePositions = {
	heart = { 9043365727, 0.94 }, boom = { 103383806479203, 0.075 }, crash = { 119843846843336, 0.25 },
	blast = { 102274022296241, 0.21 }, rift = { 75944704766369, 0.66 }, strain = { 105617187235547, 0.16 },
	seal = { 130425949570015, 0.05 },
	wake = { 131937609084357, 0.04 }, land = { 104351743186900, 0.155 }, wind = { 100121769111081, 0 },
	tick = { 132630941842281, 0 }, num = { 132679558812886, 0 }, numEnd = { 77370555639858, 0 },
	steel = { 124331311505289, 0 },
}

local function calm(): boolean
	return GuiService.ReducedMotionEnabled == true
end
local function low(): boolean
	return FxKit.Q() < 0.6
end
local function now(): number
	return Workspace:GetServerTimeNow()
end
local function gateModel(): Instance?
	local map = Workspace:FindFirstChild("Map")
	local lobby = map and map:FindFirstChild("Lobby")
	return lobby and lobby:FindFirstChild("CorruptionPortal")
end
local function free()
	return RealmMoments.Free()
end
local function reads(): boolean
	local why = RealmMoments.Why()
	return why == nil or why == "tutorial"
end
local v
local function sfx()
	v = v or SoundService:FindFirstChild("SFX")
	return v
end
local function play(key: string, volume, playbackSpeed, value: number?)
	local timePositions2 = timePositions[key]
	local realmShow = Instance.new("Sound")
	realmShow.Name = "RealmShow"
	realmShow.SoundId = "rbxassetid://" .. timePositions2[1]
	local soundGroup = sfx()
	realmShow.Volume = volume
	realmShow.PlaybackSpeed = playbackSpeed or 1
	realmShow.SoundGroup = soundGroup
	if key == "heart" then
		realmShow.PlaybackRegionsEnabled, realmShow.PlaybackRegion = true, NumberRange.new(0.94, 1.5)
	end
	realmShow.Parent = SoundService
	realmShow.TimePosition = timePositions2[2]
	realmShow:Play()
	task.delay(value or 7, function()
		if realmShow.Parent then
			TweenService:Create(realmShow, TweenInfo.new(0.4), { Volume = 0 }):Play()
			task.delay(0.45, function() realmShow:Destroy() end)
		end
	end)
	return realmShow
end
local function preload()
	local sounds = {}
	for _, timePosition in pairs(timePositions) do
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://" .. timePosition[1]
		table.insert(sounds, sound)
	end
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://" .. 1837449610
	table.insert(sounds, sound)
	pcall(function() ContentProvider:PreloadAsync(sounds) end)
end

local function screen(name)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = name
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = 7000
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui:SetAttribute("CrossingGui", true)
	local root = Instance.new("Frame")
	root.Name = "Root"
	root.BackgroundTransparency = 1
	root.AnchorPoint = newVector2(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.Size = UDim2.fromOffset(1280, 720)
	root.Parent = screenGui
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = root
	local currentCamera = Workspace.CurrentCamera
	local function fit()
		local viewportSize = currentCamera.ViewportSize
		uiScale.Scale = math.clamp(math.min(viewportSize.X / 1280, viewportSize.Y / 720), 0.42, 1.5)
	end
	fit()
	local viewportSizeChangedConnection = currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	screenGui.Destroying:Connect(function() viewportSizeChangedConnection:Disconnect() end)
	screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	return screenGui, root
end
local function label(parent, text, textSize, textColor, yOffset, value: number?, zIndex)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Font = FredokaOne
	textLabel.Text = text
	textLabel.TextSize = textSize
	textLabel.TextColor3 = textColor
	textLabel.AnchorPoint = newVector2(0.5, 0.5)
	textLabel.Position = UDim2.new(0.5, 0, 0, yOffset)
	textLabel.Size = UDim2.fromOffset(value or 1100, textSize * 1.3)
	textLabel.ZIndex = zIndex or 10
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color2
	uiStroke.Thickness = math.max(2.5, textSize / 11)
	uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	uiStroke.Parent = textLabel
	textLabel.Parent = parent
	return textLabel, uiStroke
end
local function fadeOut(instance, duration)
	for _, descendant in ipairs(instance:GetDescendants()) do
		if descendant:IsA("TextLabel") then
			TweenService:Create(descendant, TweenInfo.new(duration), { TextTransparency = 1 }):Play()
		elseif descendant:IsA("ImageLabel") then
			TweenService:Create(descendant, TweenInfo.new(duration), { ImageTransparency = 1 }):Play()
		elseif descendant:IsA("UIStroke") then
			TweenService:Create(descendant, TweenInfo.new(duration), { Transparency = 1 }):Play()
		elseif descendant:IsA("Frame") and descendant.BackgroundTransparency < 1 then
			TweenService:Create(descendant, TweenInfo.new(duration), { BackgroundTransparency = 1 }):Play()
		end
	end
	task.delay(duration + 0.05, function() instance:Destroy() end)
end

local function title()
	local screenGui, root = screen("RealmShowTitle")
	local cardGlam = CardGlam.New(root)
	cardGlam:Rays(root, UDim2.fromOffset(640, 250), 980, fillColor, 2)
	local cardGlamTitle = cardGlam:Title(root, "REALM II", {
		width = 1200,
		x = 40,
		y = 120,
		size = 150,
		z = 8,
		ramp = { result, color },
		step = 0.035,
		wave = 2.6,
	})
	local title2 = cardGlam:Title(root, "IS NOW OPEN!", {
		width = 1100,
		x = 90,
		y = 292,
		size = 84,
		z = 8,
		ramp = { Color3.new(1, 1, 1), outlineColor },
		delay = 0.42,
		step = 0.03,
		wave = 2.6,
	})
	task.delay(0.12, function()
		if screenGui.Parent then
			cardGlam:Burst(root, UDim2.fromOffset(640, 230), { color, result, outlineColor, fillColor }, 26, 520, 6)
		end
	end)
	return screenGui, cardGlamTitle, title2
end

local byId = {
	Meadow = 129193968505387,
	Forest = 135082799408602,
	Desert = 121381916609115,
	Volcano = 135010781206843,
	Savanna = 73169751071550,
	Jungle = 76097873196404,
	Lagoon = 118322425962630,
	Frostpeak = 137403747306128,
	Primeval = 119768343955394,
	Abyss = 83790656722264,
	JadeRuins = 88486722280437,
	Paradise = 126399273902300,
	Umbral = 137635838827864,
	Wasteland = 133921406760540,
	Celestial = 72257451609008,
	ShatteredReality = 111742225510708,
}

local function grad(parent, color, color3, p)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, color),
		ColorSequenceKeypoint.new(0.5, color3),
		ColorSequenceKeypoint.new(1, p or color3),
	})
	uiGradient.Parent = parent
	return uiGradient
end
local function card()
	local screenGui, root = screen("RealmShowCard")
	LocalPlayer:SetAttribute("RealmCardOn", true)
	screenGui.Destroying:Connect(function() LocalPlayer:SetAttribute("RealmCardOn", nil) end)
	local cardGlam = CardGlam.New(root)
	local white = Color3.new(1, 1, 1)
	local mine = RealmGate.Mine()
	local count = RealmGate.Count()
	cardGlam:Rays(root, UDim2.fromOffset(640, 236), 1050, if mine then color else fillColor, 2)
	local card2 = Instance.new("Frame")
	card2.Name = "Card"
	card2.BackgroundColor3 = fromRGB(40, 26, 72)
	card2.BorderSizePixel = 0
	card2.AnchorPoint = newVector2(0.5, 0)
	card2.Position = UDim2.fromOffset(640, 70)
	card2.Size = UDim2.fromOffset(900, 352)
	card2.ZIndex = 4
	card2.Parent = root
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 28)
	uiCorner.Parent = card2
	cardGlam:Plate(card2, if mine then {
		r = 28,
		top = fromRGB(255, 176, 66),
		mid = fromRGB(190, 52, 190),
		bot = fromRGB(58, 16, 120),
		blobs = { fromRGB(255, 226, 120), fromRGB(255, 90, 200), fromRGB(120, 90, 255) },
		blobAlpha = 0.4,
		motes = 18,
		every = 3.2,
	} else {
		r = 28,
		top = fromRGB(150, 84, 255),
		mid = fromRGB(88, 36, 190),
		bot = fromRGB(30, 14, 84),
		blobs = { fromRGB(236, 120, 255), fromRGB(80, 140, 255) },
		blobAlpha = 0.45,
		motes = 14,
		every = 4,
	})
	cardGlam:Rim(
		card2,
		28,
		5,
		if mine then result else fromRGB(236, 196, 255),
		if mine then fromRGB(255, 150, 40) else fromRGB(130, 70, 235),
		9
	)
	if mine then
		cardGlam:Title(card2, "REALM II UNLOCKED!", {
			width = 860,
			x = 20,
			y = 14,
			size = 70,
			z = 12,
			ramp = { white, fromRGB(255, 232, 120) },
			delay = 0.2,
			step = 0.025,
			wave = 2.6,
		})
	end
	local textLabel = label(
		card2,
		"0 / " .. RealmGate.Total,
		if mine then 44 else 74,
		white,
		if mine then 118 else 58,
		820,
		12
	)
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = textLabel
	grad(
		textLabel,
		white,
		if mine then result else fromRGB(240, 214, 255),
		if mine then fromRGB(255, 206, 80) else fromRGB(204, 150, 255)
	)
	if not mine then label(card2, "WORLDS", 30, fromRGB(236, 214, 255), 112, 820, 12) end
	local worlds = Instance.new("Frame")
	worlds.Name = "Worlds"
	worlds.BackgroundTransparency = 1
	worlds.Position = UDim2.fromOffset(42, 146)
	worlds.Size = UDim2.fromOffset(816, 124)
	worlds.ZIndex = 11
	worlds.Parent = card2
	local textLabel2 = label(
		card2,
		mine and "Walk into the portal!" or "Unlock all 16 worlds to enter Realm II!",
		38,
		white,
		312,
		840,
		12
	)
	grad(
		textLabel2,
		white,
		if mine then result else fromRGB(244, 226, 255),
		if mine then fromRGB(255, 214, 96) else fromRGB(214, 170, 255)
	)
	local list = {}
	for i, zone in ipairs(Zones) do
		local frame = Instance.new("Frame")
		frame.BorderSizePixel = 0
		frame.AnchorPoint = newVector2(0.5, 0.5)
		frame.Position = UDim2.fromOffset(51 + (i - 1) % 8 * 102, math.floor((i - 1) / 8) * 64 + 30)
		frame.Size = UDim2.fromOffset(92, 56)
		frame.BackgroundColor3 = fromRGB(26, 14, 54)
		frame.ZIndex = 12
		local uiCorner2 = Instance.new("UICorner")
		uiCorner2.CornerRadius = UDim.new(0, 14)
		uiCorner2.Parent = frame
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color = color2
		uiStroke.Thickness = 3
		uiStroke.Parent = frame
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = "rbxassetid://" .. tostring(byId[zone.Id] or 0)
		imageLabel.ScaleType = Enum.ScaleType.Fit
		imageLabel.AnchorPoint = newVector2(0.5, 0.5)
		imageLabel.Position = UDim2.fromScale(0.5, 0.5)
		imageLabel.Size = UDim2.fromOffset(58, 58)
		imageLabel.ImageColor3 = fromRGB(34, 22, 62)
		imageLabel.ZIndex = 13
		imageLabel.Parent = frame
		local uiScale2 = Instance.new("UIScale")
		uiScale2.Parent = frame
		frame.Parent = worlds
		list[i] = {
			p = frame,
			s = uiScale2,
			im = imageLabel,
			st = uiStroke,
			on = RealmGate.Has(i),
			c = zone.Accent,
			at = UDim2.fromOffset(42 + frame.Position.X.Offset, 146 + frame.Position.Y.Offset),
		}
	end
	cardGlam:Enter(card2, { dy = -300, from = 0.8, f = 13 })
	task.spawn(function()
		task.wait(0.55)
		local count2 = 0
		for _, item in ipairs(list) do
			if not screenGui.Parent then return end
			if item.on then
				count2 += 1
				item.p.BackgroundColor3 = white
				grad(item.p, item.c:Lerp(white, 0.45), item.c, item.c:Lerp(color2, 0.35))
				item.im.ImageColor3 = white
				item.st.Color = item.c:Lerp(white, 0.6)
				item.s.Scale = 1.45
				TweenService:Create(item.s, TweenInfo.new(0.32, Enum.EasingStyle.Back), { Scale = 1 }):Play()
				cardGlam:Burst(card2, item.at, { white, item.c:Lerp(white, 0.4) }, 5, 62, 15)
				textLabel.Text = count2 .. " / " .. RealmGate.Total
				uiScale.Scale = 1.22
				TweenService:Create(uiScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { Scale = 1 }):Play()
				play("num", 0.6, 2 ^ ((count2 - 1) / 12) * 0.85, 1.2)
				task.wait(if count > 8 then 0.1 else 0.13)
			end
		end
		if not screenGui.Parent then return end
		if mine then
			task.wait(0.12)
			play("numEnd", 0.7, 1, 4)
			play("wake", 0.7, 1.1)
			cardGlam:Burst(root, UDim2.fromOffset(640, 236), { color, result, white, outlineColor }, 34, 560, 14)
			textLabel.Text = "ALL " .. RealmGate.Total .. " WORLDS"
			uiScale.Scale = 1.4
			TweenService:Create(uiScale, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = 1 }):Play()
			local uiScale2 = Instance.new("UIScale")
			uiScale2.Parent = textLabel2
			cardGlam:Pulse(uiScale2, 0.07, 6)
		else
			local result2 = RealmGate.Next()
			for _, item in ipairs(list) do
				if not item.on then
					item.st.Color = color
					item.st.Thickness = 4
					item.im.ImageColor3 = fromRGB(150, 130, 190)
					cardGlam:Pulse(item.s, 0.16, 7)
					break
				end
			end

			task.wait(1.5)
			if screenGui.Parent and result2 then
				textLabel2.Text = "Next world: " .. result2 .. "!"
				play("tick", 0.6, 1.9, 0.6)
			end
		end
	end)

	return screenGui
end

local debounce = false
local function show(realmShowSeen, p, flag)
	if debounce then return end
	local instance = gateModel()
	if not instance then
		local startTime = os.clock()
		while not instance and os.clock() - startTime < 10 do
			task.wait(0.2)
			instance = gateModel()
		end
		if not instance then return end
	end
	debounce = true
	LocalPlayer:SetAttribute("RealmShowSeen", realmShowSeen)
	LocalPlayer:SetAttribute("RealmShowOn", true)
	local maid = Util.Maid.new()
	maid:Add(function() LocalPlayer:SetAttribute("RealmShowOn", nil) end)
	local realmStory = ReplicatedStorage.Remotes:FindFirstChild("RealmStory")
	if realmStory and not flag then realmStory:FireServer("show") end
	local pivot = instance:GetPivot()
	local lookVector = pivot.LookVector
	local position = pivot.Position
	local realmShowFx = Instance.new("Folder")
	realmShowFx.Name = "RealmShowFx"
	realmShowFx.Parent = Workspace:FindFirstChild("Effects") or Workspace
	maid:Add(realmShowFx)
	local realmShowGrade = Instance.new("ColorCorrectionEffect")
	realmShowGrade.Name = "RealmShowGrade"
	realmShowGrade.Parent = game:GetService("Lighting")
	maid:Add(realmShowGrade)
	local musicHold = Util.musicHold(0.8)
	maid:Add(function() musicHold(3) end)
	local realmShowMusic = Instance.new("Sound")
	realmShowMusic.Name = "RealmShowMusic"
	realmShowMusic.SoundId = "rbxassetid://" .. 1837449610
	realmShowMusic.Volume = 0
	realmShowMusic.SoundGroup = sfx()
	realmShowMusic.Parent = SoundService
	maid:Add(realmShowMusic)
	local music = SoundService:FindFirstChild("Music")
	local musicSetting = music and music:FindFirstChild("MusicSetting")
	realmShowMusic:SetAttribute("K", if musicSetting then musicSetting.Volume else 1)
	local v = realmShowMusic:GetAttribute("K") * 0.62
	local calm2 = calm()

	local currentCamera = Workspace.CurrentCamera
	local difference = now() - p
	local index = 1
	local set = ({})
	local function once(key, p): boolean
		if p <= difference and not set[key] then
			set[key] = true
			return difference - p < 1.6
		end
		return false
	end
	local v2 = 0
	local column, skyEgg, currentEyes, highlight, instance2, instance3, v3, maid2, realmShowBars
	local realmHandOver
	local v4 = free() and not calm2
	local position2 = position + lookVector * 6 + Vector3.new(0, 88, 0)

	local eggAnswers = {}
	task.spawn(function()
		local models = {}
		local zones = Workspace:FindFirstChild("Zones")
		for _, instance in ipairs(zones and zones:GetChildren() or {}) do
			local decorEggs = instance:FindFirstChild("DecorEggs")
			for _, model in ipairs(decorEggs and decorEggs:GetChildren() or {}) do
				if model:IsA("Model") then table.insert(models, model) end
			end
		end
		local position = currentCamera.CFrame.Position
		table.sort(
			models,
			function(a, b)
				return (a:GetPivot().Position - position).Magnitude < (b:GetPivot().Position - position).Magnitude
			end
		)
		for i = 1, math.min(#models, if low() then 5 else 10) do
			local eggAnswer = Instance.new("Highlight")
			eggAnswer.Name = "EggAnswer"
			eggAnswer.Adornee = models[i]
			local occluded = Enum.HighlightDepthMode.Occluded
			eggAnswer.FillColor = fillColor
			eggAnswer.OutlineColor = outlineColor
			eggAnswer.FillTransparency = 1
			eggAnswer.OutlineTransparency = 1
			eggAnswer.DepthMode = occluded
			eggAnswer.Parent = realmShowFx
			table.insert(eggAnswers, eggAnswer)
		end
	end)
	local v5 = 0
	local function wave(r, dur, p)
		FxKit.Shock(realmShowFx, newCFrame(position + lookVector * 4 + Vector3.new(0, 0.35, 0)), {
			c = fillColor,
			r0 = 3,
			r = r,
			dur = dur,
			b = p,
		})
	end
	local function skyWave()
		for i = 1, if low() then 1 else 2 do
			local instance = FxKit.Flat(realmShowFx, {
				cf = newCFrame(currentCamera.CFrame.Position + newVector3(0, i * 40 + 150, 0)),
				tex = FxKit.T.ring,
				c = if i == 1 then outlineColor else fillColor,
				b = 3,
				size = 40,
				a = 0,
			})
			FxKit.Run(i * 0.5 + 2.3, function(x)
				if not instance.part.Parent then return false end
				instance:Set({
					cf = newCFrame(currentCamera.CFrame.Position + newVector3(0, i * 40 + 150, 0)),
					size = 60 + 1500 * (1 - (1 - x) ^ 2),
					a = math.min(1, x * 8) * (1 - x) ^ 1.3,
				})
			end, function() instance:Destroy() end)
		end
	end
	local function erupt()
		GateChains.Break("big", 1.35)
		play("blast", 1.5, 0.82)
		play("boom", 1.5, 0.8)
		play("crash", 1.1, 0.8)
		play("steel", 1, 0.62)
		if not calm2 then v2 = 1 end
		wave(150, 1.5, 4)
		task.delay(0.18, function()
			if realmShowFx.Parent then
				wave(110, 1.2, 3)
			end
		end)
		skyWave()
		pcall(function()
			FxKit.Burst(realmShowFx, newCFrame(position + Vector3.new(0, 12, 0) + lookVector * 3), {
				{ "hit", 1, { s = 3 } },
				{ "streak", 60, { s = 3, sp = 2.2 } },
				{ "shard", 30, { s = 1.8, sp = 2 } },
				{ "spark", 50, { s = 2, sp = 2.4 } },
			}, { c = fillColor, l = outlineColor })
			FxKit.Crack(realmShowFx, newCFrame(position + lookVector * 9 + Vector3.new(0, 0.1, 0)), {
				c = fillColor,
				r = 15,
				hold = 6,
				fade = 2,
				cool = 0.5,
			})
		end)
		column = FxKit.Column(
			realmShowFx,
			position + Vector3.new(0, 4, 0) - lookVector * 2,
			position + Vector3.new(0, 640, 0) - lookVector * 2,
			{ c = fillColor, l = outlineColor, b = 1.25, tile = 60, w = 4 }
		)

		local storyEgg = ReplicatedStorage.DimensionCrossing:FindFirstChild("StoryEgg")
		if storyEgg then
			skyEgg = storyEgg:Clone()
			skyEgg.Name = "SkyEgg"
			for _, part in ipairs(skyEgg:GetChildren()) do
				if part:IsA("BasePart") then
					part.Anchored = true
					part.CanCollide = false
					part.CanQuery = false
					part.CanTouch = false
					part.CastShadow = false
					if part.Name:find("Crack") or part.Name == "Core" or part.Name == "Root" then
						part.Transparency = 1
					end
				end
			end
			skyEgg:ScaleTo(skyEgg:GetScale() * 2.5)
			skyEgg:PivotTo(CFrame.lookAlong(position2, lookVector))
			local eyes = skyEgg:FindFirstChild("Eyes")
			if eyes then
				currentEyes = eyes
				eyes.Parent = realmShowFx
				eyes.Material = Enum.Material.Neon
				eyes.Color = color
				eyes.Transparency = 1
				eyes.Size *= Vector3.new(1, 1.8, 1)
			end
			highlight = Instance.new("Highlight")
			highlight.FillColor, highlight.FillTransparency, highlight.OutlineColor, highlight.OutlineTransparency = fromRGB(150, 84, 255), 1, outlineColor, 1
			highlight.DepthMode = Enum.HighlightDepthMode.Occluded
			highlight.Adornee = skyEgg
			highlight.Parent = realmShowFx
			skyEgg.Parent = realmShowFx
		end
	end
	local function giveBack()
		if maid2 then
			local previousMaid = maid2
			maid2 = nil
			v3 = nil
			previousMaid:Clean()
		end
	end
	local function takeCam()
		if maid2 or not v4 or not free() then
			return
		end
		maid2 = Util.Maid.new()
		v3 = difference
		LocalPlayer:SetAttribute("InRealmShow", true)
		maid2:Add(function() LocalPlayer:SetAttribute("InRealmShow", nil) end)
		Util.lockPlayer(maid2)
		Util.takeCamera(maid2)
		local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then maid2:Add(humanoid.Died:Connect(function() task.defer(giveBack) end)) end
		maid2:Add(LocalPlayer.CharacterRemoving:Connect(function() task.defer(giveBack) end))
		maid2:Add(UserInputService.InputBegan:Connect(function(input)
			if difference - (v3 or difference) < 1.2 then return end
			local userInputType = input.UserInputType
			if
				userInputType == Enum.UserInputType.MouseButton1
				or userInputType == Enum.UserInputType.Touch
				or input.KeyCode == Enum.KeyCode.ButtonA
				or input.KeyCode == Enum.KeyCode.ButtonB
				or input.KeyCode == Enum.KeyCode.Space
			then
				task.defer(giveBack)
			end
		end))
		realmShowBars = Instance.new("ScreenGui")
		realmShowBars.Name = "RealmShowBars"
		realmShowBars.ScreenInsets = Enum.ScreenInsets.None
		realmShowBars.DisplayOrder = 6900
		realmShowBars:SetAttribute("CrossingGui", true)
		for i = 0, 1 do
			local frame = Instance.new("Frame")
			frame.BorderSizePixel = 0
			frame.BackgroundColor3 = Color3.new()
			frame.AnchorPoint = newVector2(0, i)
			frame.Position = UDim2.fromScale(0, i)
			frame.Size = UDim2.fromScale(1, 0)
			frame.Parent = realmShowBars
			TweenService:Create(frame, TweenInfo.new(0.35), { Size = UDim2.fromScale(1, 0.085) }):Play()
		end
		realmShowBars.Parent = LocalPlayer.PlayerGui
		maid2:Add(realmShowBars)
	end
	maid:Add(giveBack)
	local v6 = difference
	local done = false

	RunService:BindToRenderStep("RealmShow", Enum.RenderPriority.Camera.Value + 3, function(dt)
		difference = now() - p
		local success, result = pcall(function()
			if difference > 0 and not set.music then
				set.music = true
				realmShowMusic.TimePosition = math.max(0, 14.4 + difference)
				realmShowMusic:Play()
				if difference < 6.4 then
					play("rift", 0.8, 0.62, 5.5)
					play("wind", 0.35, 0.7, 5.5)
				end
			end
			realmShowMusic.Volume = v
				* (if difference < 5.95 then math.clamp(difference / 5, 0, 1) * 0.5 + 0.5 else difference < 6.4 and 0.06 or difference < 15 and 1 or math.clamp((17.5 - difference) / 2.5, 0, 1))

			if list[index] and difference >= list[index] then
				if difference - list[index] < 0.5 then
					local ratio = index / #list
					play("heart", ratio * 0.7 + 1.1, index * 0.03 + 0.72, 1.6)
					wave(ratio * 60 + 46, 1.15, ratio * 1.4 + 2)
					v5 = 1
					if index % 2 == 0 then play("strain", ratio * 0.35 + 0.3, 0.8, 1.4) end
					if not calm2 then v2 = math.max(v2, ratio * 0.13 + 0.08) end
				end
				index += 1
			end
			v5 *= math.exp(-dt * 3.4)
			GateChains.Pull(if difference < 6.4 then math.clamp(difference / 5.5, 0, 1) * (v5 * 0.6 + 0.55) else 0)
			for _, eggAnswer in ipairs(eggAnswers) do
				eggAnswer.FillTransparency = 1 - v5 * 0.62
				eggAnswer.OutlineTransparency = 1 - v5 * 0.9
			end

			local product = math.clamp(difference / 2.2, 0, 1) * (1 - math.clamp((difference - 13.5) / 3.5, 0, 1))
			local v7 = if difference >= 6.4 then math.exp(-(difference - 6.4) * 3.6) else 0
			local v8 = if difference > 5.9 and difference < 6.4 then 0.12 else 0
			realmShowGrade.Brightness = -((maid2 and difference > 6.4 and 1 or 0) * 0.06 + 0.2) * product
				- v8
				+ v7 * 0.34
				+ v5 * 0.05 * product
			realmShowGrade.Contrast = product * 0.16 + v7 * 0.1
			realmShowGrade.Saturation = product * -0.22 * (difference < 6.4 and 1 or 0.3)
			local smoothed = if maid2 and difference > 6.4 then FxKit.smooth((difference - 6.4 - 0.3) / 0.8) else 0
			realmShowGrade.TintColor = Color3.new(1, 1, 1):Lerp(
				fromRGB(206, 178, 255):Lerp(fromRGB(132, 88, 240), smoothed),
				(0.75 + 0.15 * smoothed) * product
			)
			if once("cut", 5.2) then
				takeCam()
			end
			if difference >= 6.4 and not set.erupt then
				set.erupt = true
				if difference - 6.4 < 4 then
					erupt()
				else
					GateChains.Break("big")
				end
			end
			if column then
				local v9 = difference - 6.4
				local v10
				if v9 < 0.16 then
					v10 = 60 * v9 / 0.16
				elseif v9 < 5 then
					v10 = 60 - 22 * FxKit.smooth((v9 - 0.16) / 1.2) + math.sin(difference * 7) * 3
				else
					v10 = math.max(0, 1 - (v9 - 5) / 2.2) * 38
				end
				column.Set(math.max(0.1, v10), math.clamp(1 - (v9 - 5.4) / 1.8, 0, 1), 1.6)
				if v9 > 7.4 then
					column.Destroy()
					column = nil
				end
			end
			if skyEgg then
				local v9 = difference - 6.4 - 0.35
				local product2 = FxKit.smooth(v9 / 0.7) * (1 - FxKit.smooth((v9 - 4.4) / 0.9))
				highlight.FillTransparency, highlight.OutlineTransparency = 1 - 0.42 * product2, 1 - product2
				for _, part in ipairs(skyEgg:GetChildren()) do
					if
						part:IsA("BasePart")
						and (part.Name == "Shell" or part.Name == "Gold" or part.Name == "Chain")
					then
						part.Transparency = 1 - product2
					end
				end
				local position3 = position2 + newVector3(0, math.sin(difference * 1.1) * 1.6, 0)
				skyEgg:PivotTo(
					CFrame.lookAlong(
						position3,
						lookVector:Lerp(
							(position + lookVector * 92 - position3).Unit,
							0.35 + 0.5 * FxKit.smooth((v9 - 0.9) / 1.1)
						).Unit
					)
						* CFrame.Angles(math.sin(difference * 0.9) * 0.03, 0, math.sin(difference * 0.7) * 0.03)
				)
				if currentEyes then
					local v10 = FxKit.smooth((v9 - 1.5) / 0.14) * (1 - FxKit.smooth((v9 - 3.9) / 0.25))
					if v9 > 2.5 and v9 < 2.68 then v10 *= 0.1 end
					currentEyes.Transparency = 1 - v10
					currentEyes.CFrame = skyEgg:GetPivot()
						* newCFrame(0, -2.6, -0.6)
						* CFrame.Angles(0, math.rad(-18), 0)
					if v9 > 1.5 and not set.eyes then
						set.eyes = true
						play("seal", 1, 0.6)
						play("heart", 1.6, 0.55, 2)
					end
				end
				if v9 > 5.6 then
					skyEgg:Destroy()
					if currentEyes then currentEyes:Destroy() end
					highlight:Destroy()
					skyEgg, currentEyes, highlight = nil, nil, nil
				end
			end

			v2 *= math.exp(-dt * 2.6)
			local x = math.noise(difference * 15, 1.3) * v2 * 1.6
			local y = math.noise(difference * 17, 7.1) * v2 * 1.6
			if maid2 then
				local position3 = position
					+ lookVector * (31 - math.clamp((difference - 5.2) / 1.2000000000000002, 0, 1) * 4)
					+ Vector3.new(0, 5, 0)
					+ pivot.RightVector * 3
				local target, fieldOfView = position + Vector3.new(0, 11, 0), 48
				local currentPosition = position3
				if difference >= 6.4 then
					local v9 = difference - 6.4
					local smoothed2 = FxKit.smooth((v9 - 0.45) / 1.15)
					currentPosition = (
						position
						+ lookVector * (27 + 16 * FxKit.outc(math.min(1, v9 / 0.5)))
						+ Vector3.new(0, 5, 0)
						+ pivot.RightVector * 3
					):Lerp(
						position + lookVector * 92 + Vector3.new(0, 5, 0) + pivot.RightVector * (9 - 1.2 * v9),
						smoothed2
					)
					target = (position + Vector3.new(0, 11, 0)):Lerp(position2 + Vector3.new(0, -22, 0), smoothed2)
					fieldOfView = 48 + 16 * smoothed2
				end
				local viewportSize = currentCamera.ViewportSize
				local ratio = viewportSize.X / math.max(1, viewportSize.Y)
				if ratio < 1.3 then
					fieldOfView = math.min(90, fieldOfView * (1 + 0.45 * (1.3 - ratio)))
				end
				currentCamera.CameraType = Enum.CameraType.Scriptable
				currentCamera.CFrame = CFrame.lookAt(currentPosition + newVector3(x, y, 0) * 1.2, target)
					* CFrame.Angles(0, 0, math.rad(x * 2))
				currentCamera.FieldOfView = fieldOfView
				if
					difference >= 12.6
					and not (
						realmHandOver
						or LocalPlayer:GetAttribute("RealmFinale") == "wait" and RealmGate.Mine() and difference < 17
					)
				then
					giveBack()
				end
			elseif v2 > 0.02 and currentCamera.CameraType ~= Enum.CameraType.Scriptable then
				currentCamera.CFrame *= CFrame.new(x * 0.35, y * 0.35, 0) * CFrame.Angles(0, 0, math.rad(x * 1.2))
			end

			if difference >= 10.2 and not set.title and (maid2 or reads()) then
				set.title = true
				set.titleAt = difference
				instance2 = title()
				play("land", 1.3, 0.8)
				play("boom", 0.9, 1.05)
				if not calm2 then v2 = math.max(v2, 0.35) end
			end
			if instance2 and difference > set.titleAt + 3 then
				fadeOut(instance2, 0.35)
				instance2 = nil
			end

			if
				set.title
				and not set.card
				and LocalPlayer:GetAttribute("RealmFinale") == "wait"
				and RealmGate.Mine()
				and difference > set.titleAt + 2.3
			then
				set.card = true
				if maid2 then
					realmHandOver = Instance.new("ScreenGui")
					realmHandOver.Name = "RealmHandOver"
					realmHandOver.ResetOnSpawn = false
					realmHandOver.ScreenInsets = Enum.ScreenInsets.None
					realmHandOver.DisplayOrder = 8450
					realmHandOver:SetAttribute("CrossingGui", true)
					local frame = Instance.new("Frame")
					frame.Size = UDim2.fromScale(1, 1)
					frame.BackgroundColor3 = fromRGB(5, 3, 10)
					frame.BorderSizePixel = 0
					frame.BackgroundTransparency = 1
					frame.Parent = realmHandOver
					realmHandOver.Parent = LocalPlayer.PlayerGui
					TweenService:Create(frame, TweenInfo.new(0.35), { BackgroundTransparency = 0 }):Play()
					local currentRealmHandOver = realmHandOver
					task.delay(0.42, function()
						giveBack()
						done = true
					end)
					task.spawn(function()
						local startTime = os.clock()
						while not LocalPlayer:GetAttribute("RealmStoryOn") and os.clock() - startTime < 5 do
							task.wait(0.05)
						end
						if LocalPlayer:GetAttribute("RealmStoryOn") then task.wait(0.8) end
						TweenService:Create(frame, TweenInfo.new(0.3), {
							BackgroundTransparency = 1,
						}):Play()
						task.wait(0.35)
						currentRealmHandOver:Destroy()
					end)
				else
					done = true
				end
			end
			if
				set.title
				and not set.card
				and difference > math.max(13.4, set.titleAt + 3.3)
				and not maid2
				and (reads() or difference > set.titleAt + 6)
			then
				set.card = true
				set.cardAt = difference
				instance3 = card()
			end
			if instance3 and difference > set.cardAt + 5.4 then
				fadeOut(instance3, 0.4)
				instance3 = nil
				done = true
			end
			if difference > 150 then done = true end
			v6 = difference
		end)
		if not success then
			warn("[RealmShow] " .. tostring(result))
			done = true
		end
		if difference > 17.5 and not set.quiet then
			set.quiet = true
			realmShowMusic:Stop()
			musicHold(3)
			realmShowGrade.Enabled = false
		end
	end)
	maid:Add(function() RunService:UnbindFromRenderStep("RealmShow") end)
	while not done do
		task.wait(0.1)
	end
	if instance2 then instance2:Destroy() end
	GateChains.Pull(0)
	maid:Clean()
	debounce = false
end

local function teaser()
	if debounce or calm() then
		return
	end
	local instance = gateModel()
	if not instance or not free() then
		return
	end
	debounce = true
	local maid = Util.Maid.new()
	local _pivot = instance:GetPivot()
	local pivot = instance:GetPivot()
	local position = pivot.Position
	local lookVector = instance:GetPivot().LookVector
	local realmShowFx = Instance.new("Folder")
	realmShowFx.Name = "RealmShowFx"
	realmShowFx.Parent = Workspace:FindFirstChild("Effects") or Workspace
	maid:Add(realmShowFx)
	local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
	colorCorrectionEffect.Parent = game:GetService("Lighting")
	maid:Add(colorCorrectionEffect)
	local success, result = pcall(function()
		Util.lockPlayer(maid)
		local result = Util.takeCamera(maid)
		local musicHold = Util.musicHold(0.4)
		maid:Add(function() musicHold(1.5) end)
		local screenGui, root = screen("RealmShowTitle")
		maid:Add(screenGui)
		local textLabel = label(root, "Something is awakening...", 54, outlineColor, 620, 1100)
		textLabel.TextTransparency = 1
		local uiStroke = textLabel:FindFirstChildOfClass("UIStroke")
		uiStroke.Transparency = 1
		local eyesClone
		local storyEgg = ReplicatedStorage.DimensionCrossing:FindFirstChild("StoryEgg")
		if storyEgg and storyEgg:FindFirstChild("Eyes") then
			eyesClone = storyEgg.Eyes:Clone()
			eyesClone.Anchored, eyesClone.CanCollide, eyesClone.CanQuery, eyesClone.CanTouch = true, false, false, false
			eyesClone.Material = Enum.Material.Neon
			eyesClone.Color = color
			eyesClone.Size *= 0.3
			eyesClone.Transparency = 1
			eyesClone.Parent = realmShowFx
		end
		local startTime = os.clock()
		local maxIndex = 0
		local v = 0
		play("rift", 0.7, 0.6, 5)
		local flag = false
		while true do
			local dt = RunService.RenderStepped:Wait()
			local elapsed = os.clock() - startTime
			if elapsed > 5.6 then
				break
			end
			for i, duration in ipairs({ 0.35, 1.35, 2.15, 2.75, 3.15 }) do
				if i > maxIndex and duration <= elapsed then
					maxIndex = i
					play("heart", 1 + 0.12 * i, 0.72 + 0.05 * i, 1.4)
					FxKit.Shock(realmShowFx, newCFrame(position + lookVector * 4 + Vector3.new(0, 0.3, 0)), {
						c = fillColor,
						r0 = 2,
						r = 24 + 6 * i,
						dur = 0.9,
						b = 2.4,
					})
					v = 0.1 + 0.07 * i
				end
			end
			v *= math.exp(-dt * 3)
			GateChains.Pull(if elapsed < 3.7 then math.clamp(elapsed / 3, 0, 1.1) else 0)
			instance:SetAttribute("Force", if elapsed < 3.7 then math.clamp((elapsed - 0.6) / 2.6, 0, 1) * 0.65 else 0)
			if elapsed > 3.7 and not flag then
				flag = true
				instance:SetAttribute("Blast", os.clock())
				play("land", 1, 0.8)
				v = 0.45
			end
			colorCorrectionEffect.Brightness, colorCorrectionEffect.TintColor = -0.16 * FxKit.smooth(elapsed / 0.8) * (1 - FxKit.smooth((elapsed - 4.6) / 0.9)), Color3.new(1, 1, 1):Lerp(
				fromRGB(206, 178, 255),
				0.7 * FxKit.smooth(elapsed / 0.8) * (1 - FxKit.smooth((elapsed - 4.6) / 0.9))
			)
			if eyesClone then
				local v2 = FxKit.smooth((elapsed - 2) / 0.2) * (1 - FxKit.smooth((elapsed - 3.55) / 0.12))
				if elapsed > 2.7 and elapsed < 2.85 then v2 = 0 end
				eyesClone.Transparency = 1 - v2
				eyesClone.CFrame = CFrame.lookAlong(position + Vector3.new(0, 11, 0) - lookVector * 0.8, lookVector)
					* CFrame.Angles(0, math.rad(-18), 0)
			end
			local product = FxKit.smooth((elapsed - 1.2) / 0.6) * (1 - FxKit.smooth((elapsed - 5) / 0.5))
			textLabel.TextTransparency, uiStroke.Transparency = 1 - product, 1 - product
			local x = math.noise(elapsed * 15, 2) * v
			local product2 = math.noise(elapsed * 17, 8) * v
			result.CFrame = CFrame.lookAt(
				position + lookVector * (33 - 2.4 * elapsed) + newVector3(x, 6 + product2, 0),
				position + Vector3.new(0, 11, 0)
			)
			result.FieldOfView = 50
		end
	end)
	if not success then warn("[RealmShow] teaser: " .. tostring(result)) end
	GateChains.Pull(0)
	instance:SetAttribute("Force", 0)
	maid:Clean()
	debounce = false
	if success then
		local screenGui = card()
		task.delay(4.6, function() fadeOut(screenGui, 0.4) end)
	end
end

local v2 = { on = false }
local function guideStep() end

local success, result2 = pcall(function()
	return require(Shared:WaitForChild("TutorialGuideAssets", 5))
end)
local realmGuide, column, list2, part, imageLabel
local function build()
	realmGuide = Instance.new("Folder")
	realmGuide.Name = "RealmGuide"
	realmGuide.Parent = Workspace:FindFirstChild("Effects") or Workspace
	list2 = {}
	for i = 1, 14 do
		local part2 = Instance.new("Part")
		local cframe = newCFrame(0, -500, 0)
		part2.Anchored = true
		part2.CanCollide = false
		part2.CanQuery = false
		part2.CanTouch = false
		part2.CastShadow = false
		part2.Transparency = 1
		part2.Size = Vector3.new(2.8, 0.05, 2.8)
		part2.CFrame = cframe
		local surfaceGui = Instance.new("SurfaceGui")
		surfaceGui.Face = Enum.NormalId.Top
		surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		surfaceGui.CanvasSize = newVector2(128, 128)
		surfaceGui.LightInfluence = 0
		surfaceGui.Brightness = 1.4
		surfaceGui.Parent = part2
		local imageLabel2 = Instance.new("ImageLabel")
		imageLabel2.BackgroundTransparency = 1
		imageLabel2.Image = result2.Trail
		imageLabel2.Size = UDim2.fromScale(1, 1)
		imageLabel2.Rotation = 90
		imageLabel2.ImageTransparency = 1
		imageLabel2.Parent = surfaceGui
		part2.Parent = realmGuide
		list2[i] = { p = part2, im = imageLabel2 }
	end
	part = Instance.new("Part")
	local currentPart = part
	local currentPart2 = part
	local currentPart3 = part
	local currentPart4 = part
	local currentPart5 = part
	local currentPart6 = part
	currentPart.Anchored = true
	currentPart2.CanCollide = false
	currentPart3.CanQuery = false
	currentPart4.CanTouch = false
	currentPart5.Transparency = 1
	currentPart6.Size = Vector3.new(0.2, 0.2, 0.2)
	part.Parent = realmGuide
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.AlwaysOnTop = true
	billboardGui.LightInfluence = 0
	billboardGui.Size = UDim2.new(3.4 * result2.ArrowAspect, 30, 3.4, 38)
	billboardGui.MaxDistance = 1500
	billboardGui.Adornee = part
	billboardGui.Parent = part
	imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = result2.Arrow
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.Parent = billboardGui
end
local function stop()
	if realmGuide then
		realmGuide:Destroy()
		realmGuide = nil
	end
	if column then
		column.Destroy()
		column = nil
	end
end
RunService.Heartbeat:Connect(function()
	local instance = v2.on and success and not debounce and gateModel()
	local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if
		not instance
		or not humanoidRootPart
		or LocalPlayer:GetAttribute("IsThrowing")
		or LocalPlayer:GetAttribute("InEncounter")
		or LocalPlayer:GetAttribute("IsTraining")
	then
		if realmGuide then
			stop()
		end
		return
	end
	if not realmGuide then
		build()
		column = FxKit.Column(
			realmGuide,
			instance:GetPivot().Position + Vector3.new(0, 26, 0),
			instance:GetPivot().Position + Vector3.new(0, 300, 0),
			{
				c = fillColor,
				l = outlineColor,
				b = 0.8,
				tile = 50,
				layers = { { "smokey", 1, 1, 1.2, 0.6 }, { "glow", 0.3, 0, 2.4, 0.4 } },
			}
		)
		column.Set(9, 0.75, 1.4)
	end
	local position = instance:GetPivot().Position + instance:GetPivot().LookVector * 6
	local vector3 = newVector3(position.X - humanoidRootPart.Position.X, 0, position.Z - humanoidRootPart.Position.Z)
	local magnitude = vector3.Magnitude
	local now2 = os.clock()
	part.CFrame = newCFrame(
		instance:GetPivot().Position
			+ instance:GetPivot().LookVector * 5
			+ newVector3(0, math.abs(math.sin(now2 * 3.1)) * 1.4 + 13, 0)
	)
	imageLabel.Visible = magnitude > 9
	local unit = if magnitude > 0.1 then vector3.Unit else Vector3.xAxis
	local y = instance:GetPivot().Position.Y + 0.14
	for i, item in ipairs(list2) do
		local sum = 3 + (i - 1) * 3.3 + now2 * 6 % 3.3
		if sum > magnitude - 3 or math.abs(humanoidRootPart.Position.Y - y) > 8 then
			item.p.CFrame = newCFrame(0, -500, 0)
		else
			local position2 = newVector3(humanoidRootPart.Position.X, y, humanoidRootPart.Position.Z) + unit * sum
			item.p.CFrame = CFrame.lookAt(position2, position2 + unit)
			item.im.ImageTransparency = 1
				- math.clamp(
					math.min((sum - 3) / 2.4, (magnitude - 3 - sum) / 2.4, (46.199999999999996 - sum) / 8),
					0,
					1
				)
					* 0.9
		end
	end
end)

local function guiding()
	v2.on = RealmGate.CanEnter()
		and LocalPlayer:GetAttribute("Realm2Visited") ~= true
		and Workspace:GetAttribute("GateHeld") ~= true
		and (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) == 0
end

task.spawn(preload)
local idSet = {}
local function check()
	local realm2Show = ReplicatedStorage:GetAttribute("Realm2Show")
	if type(realm2Show) ~= "string" then return end
	local success, result = pcall(function() return HttpService:JSONDecode(realm2Show) end)
	if not success or type(result) ~= "table" or type(result.t0) ~= "number" or idSet[result.id] then
		return
	end
	if now() - result.t0 > 14.5 then
		idSet[result.id] = true
		return
	end
	idSet[result.id] = true
	task.spawn(function()
		while now() < result.t0 - 0.05 do
			task.wait()
		end
		show(result.id, result.t0)
	end)
end
ReplicatedStorage:GetAttributeChangedSignal("Realm2Show"):Connect(check)
task.spawn(check)

local idSet2 = {}
local function called()
	local realm2Teaser = ReplicatedStorage:GetAttribute("Realm2Teaser")
	local success, result = pcall(function() return HttpService:JSONDecode(realm2Teaser) end)
	if not success or type(result) ~= "table" or type(result.at) ~= "number" or idSet2[result.id] then
		return
	end
	idSet2[result.id] = true
	if now() - result.at > 25 then
		return
	end
	task.spawn(function()
		while now() < result.at - 0.05 do
			task.wait()
		end
		while now() < result.at + 25 do
			if free() and not debounce then
				teaser()
				return
			end
			task.wait(0.4)
		end
	end)
end
ReplicatedStorage:GetAttributeChangedSignal("Realm2Teaser"):Connect(called)
task.spawn(called)
task.spawn(function()
	while true do
		task.wait(1.5)
		guiding()

		if
			LocalPlayer:GetAttribute("RealmTeaser") == true
			and RealmGate.State() == "open"
			and not RealmGate.Mine()
			and not debounce
			and free()
		then
			LocalPlayer:SetAttribute("RealmTeaser", nil)
			task.wait(1.5)
			if free() and not debounce then
				local realmStory = ReplicatedStorage.Remotes:FindFirstChild("RealmStory")
				if realmStory then realmStory:FireServer("teaser") end
				teaser()
			else
				LocalPlayer:SetAttribute("RealmTeaser", true)
			end
		end
	end
end)
LocalPlayer:GetAttributeChangedSignal("RealmCard"):Connect(function()
	if not LocalPlayer:GetAttribute("RealmCard") then return end
	LocalPlayer:SetAttribute("RealmCard", nil)
	local screenGui = card()
	task.delay(5, function()
		if screenGui.Parent then fadeOut(screenGui, 0.4) end
	end)
end)
if
	isStudio
	or require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("OwnerConfig")).IsOwnerUserId(LocalPlayer.UserId)
	or require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DevBuild")).IsDev()
then
	LocalPlayer:GetAttributeChangedSignal("RealmShowTest"):Connect(function()
		local realmShowTest = LocalPlayer:GetAttribute("RealmShowTest")
		if not realmShowTest then return end
		LocalPlayer:SetAttribute("RealmShowTest", nil)
		if realmShowTest == "show" then
			GateChains.Reset()
			show("test", now() + 0.5, true)
		elseif realmShowTest == "teaser" then
			task.spawn(function()
				for _ = 1, 50 do
					if free() and not debounce then
						teaser()
						break
					end

					task.wait(0.4)
				end
			end)
		elseif realmShowTest == "card" then
			local screenGui = card()
			task.delay(6, function() fadeOut(screenGui, 0.4) end)
		elseif realmShowTest == "title" then
			local screenGui = title()
			task.delay(5, function() fadeOut(screenGui, 0.4) end)
		elseif realmShowTest == "guide" then
			v2.on = not v2.on
		end
	end)
end