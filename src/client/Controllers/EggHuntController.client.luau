local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local EggHuntConfig = require(Shared:WaitForChild("EggHuntConfig"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local MapConfig = require(Shared:WaitForChild("MapConfig"))
local MutationConfig = require(Shared:WaitForChild("MutationConfig"))
local EggMutationLooks = require(Shared:WaitForChild("EggMutationLooks"))
local EncounterVfxAssets = require(Shared:WaitForChild("EncounterVfxAssets"))
local success, result = pcall(function() return require(Shared:WaitForChild("UIFeedback")) end)

local color = Color3.fromRGB(18, 18, 22)
local white = Color3.new(1, 1, 1)
local fromRGB = Color3.fromRGB

local goldens = {
	Golden = { fromRGB(255, 246, 200), fromRGB(255, 205, 60), fromRGB(255, 150, 24), fromRGB(255, 228, 120) },
	Chrome = { fromRGB(255, 255, 255), fromRGB(190, 202, 220), fromRGB(240, 246, 255), fromRGB(150, 166, 190) },
	Void = { fromRGB(214, 170, 255), fromRGB(140, 70, 230), fromRGB(70, 24, 140), fromRGB(180, 120, 255) },
	Rainbow = {
		fromRGB(255, 90, 90),
		fromRGB(255, 200, 60),
		fromRGB(110, 240, 120),
		fromRGB(90, 180, 255),
		fromRGB(200, 120, 255),
	},
	Astral = { fromRGB(120, 190, 255), fromRGB(170, 120, 255), fromRGB(255, 255, 255), fromRGB(110, 150, 255) },
}
local function seqOf(colors): ColorSequence
	local colorSequenceKeypoints = {}
	for i, color in ipairs(colors) do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new((i - 1) / math.max(1, #colors - 1), color))
	end
	return ColorSequence.new(colorSequenceKeypoints)
end

local currentState
local idSet = {}
local function readState()
	local eggHunt = ReplicatedStorage:GetAttribute("EggHunt")
	if type(eggHunt) ~= "string" or eggHunt == "" then return nil end
	local success, result = pcall(function() return HttpService:JSONDecode(eggHunt) end)
	return if success and type(result) == "table" then result else nil
end
local function isLive(state): boolean
	return state ~= nil and (state.State == "Active" or state.State == "Reserved")
end

local eggHuntAnnounce = Instance.new("ScreenGui")
eggHuntAnnounce.Name = "EggHuntAnnounce"
eggHuntAnnounce.ResetOnSpawn = false
eggHuntAnnounce.IgnoreGuiInset = true
eggHuntAnnounce.DisplayOrder = 940
eggHuntAnnounce.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
eggHuntAnnounce.Parent = LocalPlayer:WaitForChild("PlayerGui")

local holder = Instance.new("Frame")
holder.Name = "Holder"
holder.BackgroundTransparency = 1
holder.AnchorPoint = Vector2.new(0.5, 0.5)
holder.Position = UDim2.fromScale(0.5, 0.24)
holder.Size = UDim2.fromOffset(1000, 150)
holder.Visible = false
holder.Parent = eggHuntAnnounce
local uiScale = Instance.new("UIScale")
uiScale.Parent = holder

local group = Instance.new("Frame")
group.Name = "Group"
group.BackgroundTransparency = 1
group.Size = UDim2.fromScale(1, 1)
group.Parent = holder
local uiScale2 = Instance.new("UIScale")
uiScale2.Parent = group
local uiListLayout = Instance.new("UIListLayout")
uiListLayout.FillDirection = Enum.FillDirection.Vertical
uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
uiListLayout.Padding = UDim.new(0, 2)
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.Parent = group

local function row(layoutOrder: number)
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.AutomaticSize = Enum.AutomaticSize.X
	frame.Size = UDim2.fromOffset(0, 60)
	frame.LayoutOrder = layoutOrder
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Padding = UDim.new(0, 14)
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = frame
	frame.Parent = group
	return frame
end
local function word(parent, layoutOrder: number)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.AutomaticSize = Enum.AutomaticSize.X
	textLabel.Size = UDim2.fromOffset(0, 60)
	textLabel.Font = Enum.Font.FredokaOne
	textLabel.TextSize = 52
	textLabel.TextColor3 = white
	textLabel.LayoutOrder = layoutOrder

	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.Thickness = 3.6
	uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	uiStroke.Parent = textLabel
	textLabel.Parent = parent
	return textLabel
end

local frame2 = row(1)
local frame3 = row(2)

local textLabel = word(frame2, 1)
local textLabel2 = word(frame2, 2)
local textLabel3 = word(frame2, 3)
local textLabel4 = word(frame2, 4)
local textLabel5 = word(frame3, 1)
local textLabel6 = word(frame3, 2)

local function emojiSlot(layoutOrder: number)
	local frame = Instance.new("Frame")
	frame.Name = "Emoji" .. layoutOrder
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(58, 60)
	frame.LayoutOrder = layoutOrder
	frame.Parent = frame2
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	textLabel.Position = UDim2.fromScale(0.5, 0.5)
	textLabel.Size = UDim2.fromScale(1.3, 1.3)
	textLabel.Font = Enum.Font.BuilderSans
	textLabel.TextSize = 50
	textLabel.TextColor3 = white
	textLabel.Text = ""
	textLabel.Parent = frame
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0
	uiScale.Parent = textLabel
	return textLabel, uiScale
end
local textLabel7, uiScale3 = emojiSlot(0)
local textLabel8, uiScale4 = emojiSlot(5)
local uiGradient = Instance.new("UIGradient")
uiGradient.Parent = textLabel3
local uiGradient2 = Instance.new("UIGradient")
uiGradient2.Rotation = 90
uiGradient2.Parent = textLabel2
local function rarityStyle(rarity: string)
	local success, result, v = pcall(function()
		local playerScripts = LocalPlayer:WaitForChild("PlayerScripts")
		local throwModules = playerScripts:FindFirstChild("Controllers")
			and playerScripts.Controllers:FindFirstChild("ThrowModules")
		local flightEncounter = throwModules and throwModules:FindFirstChild("FlightEncounter")
		local module = require(flightEncounter and flightEncounter:FindFirstChild("EncounterOutcome"))
		local _, v, v2 = module.RarityStyle(rarity)
		return v, v2
	end)
	if success and typeof(result) == "Color3" and typeof(v) == "Color3" then return result, v end
	local v2 = ({
		Mythic = fromRGB(255, 92, 170),
		Secret = fromRGB(190, 200, 220),
		Divine = fromRGB(255, 214, 90),
		Cosmic = fromRGB(130, 220, 255),
	})[rarity] or fromRGB(255, 255, 255)
	return v2, v2:Lerp(white, 0.55)
end
local uiGradient3 = Instance.new("UIGradient")
uiGradient3.Rotation = 90
uiGradient3.Parent = textLabel6

local notice = Instance.new("TextLabel")
notice.Name = "Notice"
notice.BackgroundTransparency = 1
notice.AnchorPoint = Vector2.new(0.5, 0)
notice.Position = UDim2.fromScale(0.5, 0.12)
notice.Size = UDim2.fromOffset(700, 30)
notice.Font = Enum.Font.FredokaOne
notice.TextSize = 26
notice.TextColor3 = fromRGB(255, 226, 150)
notice.TextTransparency = 1
notice.Visible = false
notice.Parent = eggHuntAnnounce
local uiStroke = Instance.new("UIStroke")
uiStroke.Color = color
uiStroke.Thickness = 3
uiStroke.Transparency = 1
uiStroke.Parent = notice

local function fitToScreen()
	local currentCamera = Workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	local ratio = math.max(frame2.AbsoluteSize.X, frame3.AbsoluteSize.X)
		/ math.max(0.01, uiScale.Scale * uiScale2.Scale)

	local scale = math.clamp(vector.Y / 1080 * 1.05 * 0.82, 0.34, 0.95)
	if game:GetService("UserInputService").TouchEnabled and not game:GetService("UserInputService").KeyboardEnabled then
		scale *= 0.85
	end
	local v = if ratio > 0 then vector.X * 0.92 / ratio else scale
	uiScale.Scale = math.min(scale, v)
end

local function homeY()
	local currentCamera = Workspace.CurrentCamera
	local y = if currentCamera then currentCamera.ViewportSize.Y else 720
	local y2 = 58
	pcall(function() y2 = game:GetService("GuiService").TopbarInset.Max.Y end)
	local v = 122 * uiScale.Scale / 2

	return (y2 + 10 + v) / math.max(1, y) + 0.035
end

local eggHuntSfxesBySound = {}
local function makeSfx(sound)
	local eggHuntSfx = Instance.new("Sound")
	eggHuntSfx.Name = "EggHuntSfx"
	eggHuntSfx.SoundId = sound.id
	eggHuntSfx.PlaybackSpeed = sound.speed or 1
	eggHuntSfx.Parent = eggHuntAnnounce
	local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
	pcall(function()
		equalizerSoundEffect.HighGain = sound.highGain or 0
		equalizerSoundEffect.MidGain = sound.midGain or 0
		equalizerSoundEffect.LowGain = sound.lowGain or 0
	end)
	equalizerSoundEffect.Parent = eggHuntSfx
	local sfx = SoundService:FindFirstChild("SFX")
	if sfx and sfx:IsA("SoundGroup") then eggHuntSfx.SoundGroup = sfx end
	eggHuntSfxesBySound[sound] = eggHuntSfx
	return eggHuntSfx
end

local sfxes = { makeSfx(EggHuntConfig.Sound) }
for _, tierSound in pairs(EggHuntConfig.TierSounds or {}) do
	table.insert(sfxes, makeSfx(tierSound))
end
task.spawn(function() pcall(function() ContentProvider:PreloadAsync(sfxes) end) end)

local lastTime = -math.huge
local function soundDef(size: string?, visual: string?)
	return if EggHuntConfig.SoundFor then EggHuntConfig.SoundFor(size, visual) else EggHuntConfig.Sound
end
local function playSfx(p)
	if os.clock() - lastTime < 3 then return end
	lastTime = os.clock()
	local volume = success and result and tonumber(result.Volume) or 1
	if success and result and result.Enabled == false then return end
	if volume <= 0 then return end
	local eggHuntSfx = eggHuntSfxesBySound[p] or eggHuntSfxesBySound[EggHuntConfig.Sound]
	eggHuntSfx.Volume = p.volume * volume
	eggHuntSfx.TimePosition = 0
	eggHuntSfx:Play()
end

local function throwModule(childName: string)
	local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
	local controllers = playerScripts and playerScripts:FindFirstChild("Controllers")
	local throwModules = controllers and controllers:FindFirstChild("ThrowModules")
	local throwModule2 = throwModules and throwModules:FindFirstChild(childName)
	if not throwModule2 then return nil end
	local success, result = pcall(require, throwModule2)
	return if success then result else nil
end
local function inImportantCinematic(): boolean
	for _, childName in ipairs({ "HatchCine", "HatchCinematic" }) do
		local result = throwModule(childName)
		if result and type(result.IsPlaying) == "function" then
			local success, result2 = pcall(result.IsPlaying)
			if success and result2 then return true end
		end
	end
	return false
end

local renderSteppedConnection
local running = false
local function tw(instance, duration: number, goal, p, p2)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween:Play()
	return tween
end

local function playAnnouncement(state)
	local result = ZoneConfig.Get(state.World)
	local text = string.upper(tostring(MutationConfig.VisualName(state.Visual) or state.Visual))
	local rarity = if type(state.Rarity) == "string" then state.Rarity else nil
	local v = if rarity then string.upper(rarity) else text
	textLabel.Text = v:sub(1, 1):match("[AEIOU]") and "AN" or "A"
	textLabel2.Text = if rarity then string.upper(rarity) else ""
	textLabel2.Visible = rarity ~= nil
	if rarity then
		local v2, v3 = rarityStyle(rarity)
		uiGradient2.Color = ColorSequence.new(v3, v2)
	end
	textLabel3.Text = text
	textLabel4.Text = "EGG"
	textLabel5.Text = "HAS APPEARED IN"
	textLabel6.Text = string.upper(result and result.DisplayName or state.World) .. "!"
	local accent = result and result.Accent or fromRGB(255, 200, 90)
	uiGradient3.Color = ColorSequence.new(accent:Lerp(white, 0.45), accent:Lerp(white, 0.1))
	uiGradient.Color = seqOf(goldens[state.Visual] or goldens.Golden)
	uiGradient.Rotation = 0
	local text2 = (EggHuntConfig.Announce.Emoji or {})[state.Visual] or "✨"
	textLabel7.Text = text2
	textLabel8.Text = text2
	uiScale3.Scale, uiScale4.Scale = 0, 0
	running = true
	pcall(function() LocalPlayer.PlayerGui:SetAttribute("EggHuntAnnouncing", true) end)
	uiScale.Scale = 1
	local textLabels = { textLabel, textLabel2, textLabel3, textLabel4, textLabel5, textLabel6 }
	local uiStrokes = {}
	for i, textLabel9 in ipairs(textLabels) do
		uiStrokes[i] = textLabel9:FindFirstChildOfClass("UIStroke")
	end
	local function setAlpha(alpha: number)
		local textTransparency = 1 - alpha
		for i, textLabel in ipairs(textLabels) do
			textLabel.TextTransparency = textTransparency
			local uiStroke = uiStrokes[i]
			if uiStroke then uiStroke.Transparency = 1 - alpha * 0.88 end
		end
		textLabel7.TextTransparency = textTransparency
		textLabel8.TextTransparency = textTransparency
	end
	setAlpha(0)
	holder.Position = UDim2.fromScale(0.5, -0.2)
	holder.Visible = true
	task.defer(fitToScreen)

	local function c01(value: number): number
		return math.clamp(value, 0, 1)
	end
	local function outQuad(p: number)
		p = c01(p)
		return 1 - (1 - p) * (1 - p)
	end
	local function inQuad(p: number)
		p = c01(p)
		return p * p
	end
	local function inCubic(p: number)
		p = c01(p)

		return p * p * p
	end
	local function outBackK(p: number, p2: number)
		p = c01(p)

		return (p2 + 1) * (p - 1) ^ 3 + 1 + p2 * (p - 1) ^ 2
	end
	local function sine(p: number): number
		p = c01(p)

		return 0.5 - math.cos(p * math.pi) * 0.5
	end
	local homeY2 = homeY()
	local drop = tonumber(EggHuntConfig.Announce.Drop) or 0.6
	local sum = drop + EggHuntConfig.Announce.Hold

	local function frame(x: number): boolean
		local yScale
		local scale = 1
		local v
		local rotation = 0
		if x < 0 then
			yScale = -0.16
			v = 0
		elseif x < drop then
			local ratio = x / drop
			yScale = (homeY2 - -0.16) * inCubic(ratio) + -0.16
			scale = 0.92 + 0.08 * ratio
			local v2 = ratio / 0.35
			v = outQuad(v2)
		elseif x < sum then
			local difference = x - drop

			local v2 = math.exp(-5.5 * difference)
			local v3 = v2 * 0.075 * math.cos(15 * difference) + 1
			local sum2 = homeY2 + v2 * 0.012 * math.sin(15 * difference)
			v = 1
			local v4 = difference / 0.9
			local sine2 = sine(v4)
			yScale = sum2 + sine2 * 0.0055 * math.sin(2.638937829015426 * difference)
			scale = v3 + sine2 * 0.014 * math.sin(1.9477874452256718 * difference + 0.8)
			rotation = sine2 * 0.75 * math.sin(1.4451326206513049 * difference)
		else
			local v2 = (x - sum) / 0.55
			local difference = x - drop
			yScale = homeY2 + math.sin(2.638937829015426 * difference) * 0.0055 - inQuad(v2) * 0.2
			scale = 1 + 0.03 * v2
			rotation = math.sin(1.4451326206513049 * difference) * 0.75 * (1 - v2)
			local v3 = v2 / 0.8
			v = 1 - outQuad(v3)
		end
		holder.Position = UDim2.fromScale(0.5, yScale)
		holder.Rotation = rotation
		uiScale2.Scale = scale
		setAlpha(v)

		for i, v2 in ipairs({ { textLabel7, uiScale3, -1 }, { textLabel8, uiScale4, 1 } }) do
			local difference = x - (drop - 0.05) - (i - 1) * 0.07
			local v3, rotation2

			if difference <= 0 then
				v3 = 0
				rotation2 = v2[3] * 30
			else
				local v4 = difference / 0.42
				local result = outBackK(v4, 3.2)
				local product = v2[3] * 30 * (1 - outBackK(v4, 1.6))
				local v5 = (difference - 0.42) / 0.6
				local sine2 = sine(v5)
				v3 = result + sine2 * 0.06 * math.sin(3.455751918948773 * difference + i * 1.3)
				rotation2 = product + sine2 * 7 * math.sin(math.rad(144) * difference + i * 2.1) * v2[3]
			end
			if x >= sum then
				local v4 = (x - sum) / 0.44000000000000006
				v3 *= 1 - inQuad(v4)
			end
			v2[2].Scale = math.max(0, v3)
			v2[1].Rotation = rotation2
		end
		return x >= sum + 0.55
	end

	local soundDef2 = soundDef(state.Size, state.Visual)
	local hit = tonumber(soundDef2.hit) or 0
	local clamped = math.max(0, hit - drop)
	local duration = math.max(0, drop - hit)
	frame(-1)
	if duration <= 0 then
		playSfx(soundDef2)
	else
		task.delay(duration, function()
			if running then playSfx(soundDef2) end
		end)
	end
	if renderSteppedConnection then renderSteppedConnection:Disconnect() end
	local endTime = os.clock() + clamped
	local lastElapsed = -1
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - endTime

		uiGradient.Offset = Vector2.new(math.sin(elapsed * 1.6) * 0.45, 0)
		if state.Visual == "Rainbow" and elapsed - lastElapsed > 1 / 60 then
			lastElapsed = elapsed
			local colorSequenceKeypoints = {}
			for i = 0, 4 do
				table.insert(
					colorSequenceKeypoints,
					ColorSequenceKeypoint.new(i / 4, Color3.fromHSV((elapsed * 0.18 + i * 0.2) % 1, 0.62, 1))
				)
			end
			uiGradient.Color = ColorSequence.new(colorSequenceKeypoints)
		end
		if frame(elapsed) then
			holder.Visible = false
			holder.Rotation = 0
			running = false
			pcall(function() LocalPlayer.PlayerGui:SetAttribute("EggHuntAnnouncing", false) end)
			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
			end
		end
	end)
end

local function chatLine(state)
	pcall(function()
		local TextChatService = game:GetService("TextChatService")
		local rbxSystem = TextChatService:FindFirstChild("TextChannels")
			and TextChatService.TextChannels:FindFirstChild("RBXSystem")
		if not rbxSystem then return end
		local result = ZoneConfig.Get(state.World)
		local function col(color: Color3, p: string): string
			return ('<font color="#%s">%s</font>'):format(color:ToHex(), p)
		end

		local function sweep(text: string, list): string
			local list2 = {}
			local len = #text
			for i = 1, len do
				local v = if len > 1 then (i - 1) / (len - 1) else 0
				local product = v * (#list - 1)
				local clamped = math.clamp(math.floor(product) + 1, 1, #list)
				local index = math.min(clamped + 1, #list)
				table.insert(list2, col(list[clamped]:Lerp(list[index], product - (clamped - 1)), text:sub(i, i)))
			end
			return table.concat(list2)
		end
		local byVisual = {
			Golden = { fromRGB(255, 240, 120), fromRGB(255, 196, 0), fromRGB(255, 140, 0), fromRGB(255, 210, 40) },
			Chrome = { fromRGB(255, 255, 255), fromRGB(170, 205, 255), fromRGB(110, 150, 220), fromRGB(225, 240, 255) },
			Void = { fromRGB(215, 140, 255), fromRGB(150, 60, 255), fromRGB(100, 30, 210), fromRGB(190, 110, 255) },
			Rainbow = {
				fromRGB(255, 60, 60),
				fromRGB(255, 160, 20),
				fromRGB(255, 235, 40),
				fromRGB(60, 230, 90),
				fromRGB(50, 160, 255),
				fromRGB(190, 90, 255),
			},
			Astral = { fromRGB(80, 230, 255), fromRGB(170, 110, 255), fromRGB(255, 90, 210), fromRGB(130, 90, 255) },
		}
		local golden = goldens[state.Visual] or goldens.Golden
		local children = type(golden) == "table" and typeof(golden[1]) == "Color3" and golden[1]
			or fromRGB(255, 210, 90)
		local list = {}
		if type(state.Rarity) == "string" then
			local children2 = rarityStyle(state.Rarity)
			table.insert(list, col(children2, string.upper(state.Rarity)))
		end
		if type(state.Size) == "string" and state.Size ~= "Normal" then
			table.insert(list, col(fromRGB(255, 255, 255), string.upper(state.Size)))
		end
		local text = string.upper(tostring(MutationConfig.VisualName(state.Visual) or state.Visual))
		table.insert(list, if byVisual[state.Visual] then sweep(text, byVisual[state.Visual]) else col(children, text))
		local text2 = string.upper(result and result.DisplayName or tostring(state.World))
		local accent = result and result.Accent or fromRGB(255, 200, 90)
		rbxSystem:DisplaySystemMessage(("<b>%s %s EGG %s %s</b>"):format(
			col(fromRGB(255, 214, 70), "[EGG HUNT]"),
			table.concat(list, " "),
			col(fromRGB(235, 235, 245), "appeared in"),
			col(accent:Lerp(white, 0.2), text2 .. "!")
		))
	end)
end
local function announce(state)
	if not isLive(state) or idSet[state.Id] then
		return
	end
	idSet[state.Id] = true
	chatLine(state)
	local id = state.Id
	task.spawn(function()
		local startTime = os.clock()

		while (inImportantCinematic() or running) and os.clock() - startTime < EggHuntConfig.Announce.DeferMax do
			task.wait(0.25)
		end
		local state = readState()
		if not state or state.Id ~= id or not isLive(state) then
			return
		end
		if inImportantCinematic() then return end
		playAnnouncement(state)
	end)
end

local count = 0
local function showNote(text: string)
	count += 1
	local thisCount = count
	notice.Text = text
	notice.Visible = true
	tw(notice, 0.2, { TextTransparency = 0 })
	tw(uiStroke, 0.2, { Transparency = 0 })
	task.delay(2.6, function()
		if thisCount ~= count then return end
		tw(notice, 0.4, { TextTransparency = 1 })
		tw(uiStroke, 0.4, { Transparency = 1 })
		task.delay(0.45, function()
			if thisCount == count then notice.Visible = false end
		end)
	end)
end

local v
local renderSteppedConnection2

local function zoneBox(world: string)
	local result = ZoneConfig.Get(world)
	if not result then return nil end
	local z = MapConfig.DistanceToZ(result.EndDistance)
	local z2 = MapConfig.DistanceToZ(result.StartDistance)
	local groundHeight = MapConfig.GroundHeight(result.StartDistance)
	local groundHeight2 = MapConfig.GroundHeight(result.EndDistance)
	local x = MapConfig.FieldHalfWidth + 25
	return
		Vector3.new(-x, math.min(groundHeight, groundHeight2) - 10, z),
		Vector3.new(x, math.max(groundHeight, groundHeight2) + 70, z2)
end
local function distToBox(position: Vector3, vector: Vector3, vector_2: Vector3): number
	local vector3 = Vector3.new(
		math.clamp(position.X, vector.X, vector_2.X),
		math.clamp(position.Y, vector.Y, vector_2.Y),
		math.clamp(position.Z, vector.Z, vector_2.Z)
	)
	return (position - vector3).Magnitude
end

local goldens2 = {
	Golden = {
		mote = { fromRGB(255, 236, 150), fromRGB(255, 190, 50) },
		moteTex = EncounterVfxAssets.Glow,
		mist = fromRGB(255, 210, 120),
		accent = "rays",
		accentCol = fromRGB(255, 220, 130),
	},
	Chrome = {
		mote = { fromRGB(255, 255, 255), fromRGB(200, 215, 235) },
		moteTex = EncounterVfxAssets.Star,
		mist = fromRGB(210, 225, 245),
		accent = "glints",
		accentCol = fromRGB(255, 255, 255),
	},
	Void = {
		mote = { fromRGB(190, 130, 255), fromRGB(90, 30, 170) },
		moteTex = EncounterVfxAssets.Glow,
		mist = fromRGB(70, 30, 120),
		accent = "arcs",
		accentCol = fromRGB(200, 150, 255),
		darkMist = true,
	},
	Rainbow = {
		mote = {
			fromRGB(255, 120, 120),
			fromRGB(255, 220, 90),
			fromRGB(120, 240, 140),
			fromRGB(110, 190, 255),
			fromRGB(210, 140, 255),
		},
		moteTex = EncounterVfxAssets.Glow,
		mist = fromRGB(220, 200, 255),
		accent = "aurora",
		accentCol = white,
	},
	Astral = {
		mote = { fromRGB(150, 200, 255), fromRGB(170, 130, 255), fromRGB(255, 255, 255) },
		moteTex = EncounterVfxAssets.Star,
		mist = fromRGB(90, 90, 200),
		accent = "stars",
		accentCol = fromRGB(200, 210, 255),
	},
}

local function emitter(parent, items)
	local particleEmitter = Instance.new("ParticleEmitter")
	for k, item in pairs(items) do
		particleEmitter[k] = item
	end
	particleEmitter.Parent = parent
	return particleEmitter
end

local function buildScene(data)
	local result = ZoneConfig.Get(data.World)
	if not result or type(data.Pos) ~= "table" then return nil end
	local eggHuntScene = Instance.new("Folder")
	eggHuntScene.Name = "EggHuntScene"
	eggHuntScene.Parent = Workspace
	local vector3 = Vector3.new(data.Pos[1], data.Pos[2], data.Pos[3])
	local h = EggHuntConfig.Showcase.BaseEggHeight * (EggHuntConfig.Showcase.Scale[data.Size] or 2.2)
	local state = {
		id = data.Id,
		folder = eggHuntScene,
		weather = {},
		rates = {},
		H = h,
		alpha = 0,
		target = 1,
		beamT = 0,
	}

	local worldEggsV2 = ReplicatedStorage:FindFirstChild("WorldEggsV2")
	local model = worldEggsV2
		and (worldEggsV2:FindFirstChild(data.World .. "_Egg") or worldEggsV2:FindFirstChild("Meadow_Egg"))
	if model and model:IsA("Model") then
		local eggHuntShowcase = model:Clone()
		for _, descendant in ipairs(eggHuntShowcase:GetDescendants()) do
			if descendant:IsA("LuaSourceContainer") then
				descendant:Destroy()
			elseif descendant:IsA("BasePart") then
				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.CanQuery = false
				descendant.CanTouch = false
				descendant.CastShadow = false
				descendant.LocalTransparencyModifier = 1
			end
		end
		local _, size = eggHuntShowcase:GetBoundingBox()

		local v
		if tonumber(eggHuntShowcase:GetAttribute("SizeRefH")) then
			v = eggHuntShowcase:GetAttribute("SizeRefH") * eggHuntShowcase:GetScale()
		else
			v = size.Y
		end
		eggHuntShowcase:ScaleTo(eggHuntShowcase:GetScale() * h / math.max(0.1, v))
		local cframe, size2 = eggHuntShowcase:GetBoundingBox()
		local offset = eggHuntShowcase:GetPivot().Position - cframe.Position
		local random = Random.new(tonumber(data.Seed) or 1)
		state.base = CFrame.new(vector3 + offset) * CFrame.Angles(0, math.rad(random:NextNumber(-25, 25)), 0)
		eggHuntShowcase:PivotTo(state.base)
		eggHuntShowcase.Name = "EggHuntShowcase"
		eggHuntShowcase.Parent = eggHuntScene
		state.egg = eggHuntShowcase
		local success, result2 = pcall(
			EggMutationLooks.Apply,
			eggHuntShowcase,
			data.Visual,
			math.max(size2.X, size2.Z) / 2,
			size2.Y
		)
		if success then state.look = result2 end

		local attachment = Instance.new("Attachment")
		attachment.WorldPosition = vector3 + Vector3.new(0, h * 0.3, 0)
		local attachment2 = Instance.new("Attachment")
		attachment2.WorldPosition = vector3 + Vector3.new(0, h * 0.3 + 70, 0)
		local beamAnchor = Instance.new("Part")
		beamAnchor.Name = "BeamAnchor"
		beamAnchor.Transparency = 1
		beamAnchor.Anchored = true
		beamAnchor.CanCollide = false
		beamAnchor.CanQuery = false
		beamAnchor.CanTouch = false
		beamAnchor.Size = Vector3.one
		beamAnchor.CFrame = CFrame.new(vector3)
		beamAnchor.Parent = eggHuntScene
		attachment.Parent = beamAnchor
		attachment2.Parent = beamAnchor
		attachment.WorldPosition = vector3 + Vector3.new(0, h * 0.3, 0)
		attachment2.WorldPosition = vector3 + Vector3.new(0, h * 0.3 + 70, 0)
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.Texture = EncounterVfxAssets.Glow
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Width0, beam.Width1 = h * 0.55, h * 0.15
		beam.FaceCamera = true
		beam.Segments = 12
		local golden = goldens[data.Visual] or goldens.Golden
		beam.Color = ColorSequence.new(golden[1], golden[2])
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.08, 0.72),
			NumberSequenceKeypoint.new(0.6, 0.88),
			NumberSequenceKeypoint.new(1, 1),
		})
		beam.Parent = beamAnchor
		state.beam = beam
	end

	local golden = goldens2[data.Visual] or goldens2.Golden
	local distanceDifference = math.abs(result.EndDistance - result.StartDistance)
	local midpoint = (result.StartDistance + result.EndDistance) / 2
	local eggHuntWeather = Instance.new("Part")
	eggHuntWeather.Name = "EggHuntWeather"
	eggHuntWeather.Transparency = 1
	eggHuntWeather.Anchored = true
	eggHuntWeather.CanCollide = false
	eggHuntWeather.CanQuery = false
	eggHuntWeather.CanTouch = false
	eggHuntWeather.Size = Vector3.new(MapConfig.FieldHalfWidth * 2 + 20, 34, math.min(distanceDifference, 340))
	eggHuntWeather.CFrame = CFrame.new(0, MapConfig.GroundHeight(midpoint) + 20, MapConfig.DistanceToZ(midpoint))
		* CFrame.Angles(math.atan(MapConfig.RisePerStud), 0, 0)
	eggHuntWeather.Parent = eggHuntScene
	local colorSequenceKeypoints = {}
	for i, color in ipairs(golden.mote) do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new((i - 1) / math.max(1, #golden.mote - 1), color))
	end
	local function add(emitter2, rate: number)
		state.rates[emitter2] = rate
		emitter2.Rate = 0
		table.insert(state.weather, emitter2)
	end

	add(emitter(eggHuntWeather, {
		Texture = golden.moteTex, Color = ColorSequence.new(colorSequenceKeypoints), LightEmission = 1, LightInfluence = 0,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.2, 0.55),
			NumberSequenceKeypoint.new(0.8, 0.45),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.15),
			NumberSequenceKeypoint.new(0.8, 0.3),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(4.5, 7), Speed = NumberRange.new(0.6, 1.6), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, 0.35, 0),
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		RotSpeed = NumberRange.new(-30, 30), Rotation = NumberRange.new(0, 360),
	}), 20)
	add(emitter(eggHuntWeather, {
		Texture = EncounterVfxAssets.Aura3 or EncounterVfxAssets.Nebula, Color = ColorSequence.new(golden.mist), LightEmission =
			if golden.darkMist then 0 else 0.35,
		LightInfluence = if golden.darkMist then 0.6 else 0,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 14), NumberSequenceKeypoint.new(1, 24) }),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.35, if golden.darkMist then 0.82 else 0.88),
			NumberSequenceKeypoint.new(0.7, 0.9),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(8, 11), Speed = NumberRange.new(0.2, 0.6), SpreadAngle = Vector2.new(180, 20),
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, ZOffset = -2,
		RotSpeed = NumberRange.new(-6, 6), Rotation = NumberRange.new(0, 360),
	}), 2.2)
	if golden.accent == "arcs" then
		add(emitter(eggHuntWeather, {
			Texture = EncounterVfxAssets.Line, Color = ColorSequence.new(golden.accentCol), LightEmission = 1, LightInfluence = 0,
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 6) }),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }),
			Lifetime = NumberRange.new(0.12, 0.22), Speed = NumberRange.new(0, 0), Rotation = NumberRange.new(0, 360),
			Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		}), 0.7)
		return state
	elseif golden.accent == "glints" or golden.accent == "stars" then
		add(emitter(eggHuntWeather, {
			Texture = EncounterVfxAssets.Star, Color = ColorSequence.new(golden.accentCol), LightEmission = 1, LightInfluence = 0,
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, if golden.accent == "stars" then 1.4 else 1),
				NumberSequenceKeypoint.new(1, 0),
			}),
			Transparency = NumberSequence.new(0.1), Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(0, 0.2),
			RotSpeed = NumberRange.new(-60, 60), Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		}), if golden.accent == "stars" then 5 else 4)
		return state
	elseif golden.accent == "rays" or golden.accent == "aurora" then
		local cframe = eggHuntWeather.CFrame * CFrame.new(0, eggHuntWeather.Size.Y / 2 + 14, 0)
		local attachment = Instance.new("Attachment")
		attachment.Parent = eggHuntWeather
		local attachment2 = Instance.new("Attachment")
		attachment2.Parent = eggHuntWeather
		attachment.WorldPosition = (
			cframe
			* CFrame.new(-eggHuntWeather.Size.X * 0.45, 0, eggHuntWeather.Size.Z * 0.35)
		).Position
		attachment2.WorldPosition = (
			cframe
			* CFrame.new(eggHuntWeather.Size.X * 0.45, 6, -eggHuntWeather.Size.Z * 0.35)
		).Position
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.Texture = EncounterVfxAssets.Ribbon
		beam.TextureSpeed = 0.08
		beam.TextureLength = 60
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.FaceCamera = true
		beam.Segments = 24
		beam.Width0, beam.Width1 = 26, 18
		beam.CurveSize0, beam.CurveSize1 = 30, -24
		if golden.accent == "aurora" then
			beam.Color = seqOf(goldens.Rainbow)
		else
			beam.Color = ColorSequence.new(fromRGB(255, 236, 170), fromRGB(255, 196, 80))
		end
		beam.Transparency = NumberSequence.new(1)
		beam.Parent = eggHuntWeather
		state.sky = beam
	end
	return state
end

local function setSceneAlpha(state, alpha: number)
	state.alpha = alpha
	for emitter2, rate in pairs(state.rates) do
		emitter2.Rate = rate * alpha
	end
	if state.egg then
		local hidden = state.hidden == true
		for _, part in ipairs(state.egg:GetDescendants()) do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = if hidden then 1 else 1 - alpha
			end
		end
	end
	if state.beam then
		local remaining = 1 - alpha * 0.28
		state.beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.08, math.max(remaining, 0.72)),
			NumberSequenceKeypoint.new(0.6, math.max(remaining, 0.88)),
			NumberSequenceKeypoint.new(1, 1),
		})
	end
	local sky = state.sky
	if sky then
		local value = 1 - alpha * 0.42
		sky.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.25, value),
			NumberSequenceKeypoint.new(0.75, value),
			NumberSequenceKeypoint.new(1, 1),
		})
	end
end

local function destroyScene()
	local v2 = v
	v = nil
	if renderSteppedConnection2 then
		renderSteppedConnection2:Disconnect()
		renderSteppedConnection2 = nil
	end
	if not v2 then return end
	if v2.look then pcall(v2.look.Destroy, v2.look) end
	v2.folder:Destroy()
end

local function fadeScene(dissolve: boolean)
	local v2 = v
	if not v2 then return end
	v2.target = 0
	v2.dissolve = dissolve
end

local function ensureLoop()
	if renderSteppedConnection2 then return end
	local lastTime = 0
	renderSteppedConnection2 = RunService.RenderStepped:Connect(function(dt)
		local state = v
		if not state then return end
		local ratio = dt
			/ (if state.target > state.alpha then EggHuntConfig.Weather.FadeIn else EggHuntConfig.Weather.FadeOut)
		local alpha
		if state.target > state.alpha then
			alpha = math.min(state.target, state.alpha + ratio)
		else
			alpha = math.max(state.target, state.alpha - ratio)
		end
		local now = os.clock()

		local flightEncounterEggs = Workspace:FindFirstChild("Effects")
			and Workspace.Effects:FindFirstChild("FlightEncounterEggs")

		local hidden = false

		if state.egg then
			if flightEncounterEggs and flightEncounterEggs:FindFirstChildWhichIsA("Model") then
				hidden = true
			end
			if not hidden and now - (state.cineCheckAt or 0) > 0.25 then
				state.cineCheckAt = now
				state.cineOn = inImportantCinematic()
			end
			if state.cineOn then hidden = true end
		end
		state.hidden = hidden
		if now - lastTime > 1 / 60 or alpha ~= state.alpha then
			lastTime = now
			setSceneAlpha(state, alpha)
		end
		if state.egg then
			local v2 = if state.dissolve then (1 - alpha) * 0.6 else 0
			state.egg:PivotTo(
				state.base
					* CFrame.new(0, math.sin(now * 1.3) * 0.45 + v2 * state.H, 0)
					* CFrame.Angles(0, now * 0.25, 0)
			)
			if state.look then
				pcall(state.look.Update, state.look, dt, if hidden then 0 else alpha)
			end
		end
		if state.target == 0 and alpha <= 0 then
			destroyScene()
		end
	end)
end

local function refresh()
	local currentState2 = currentState
	if not isLive(currentState2) then
		if v then
			fadeScene(currentState2 ~= nil and currentState2.State == "Claimed")
		end
		return
	end
	local vector, vector_2 = zoneBox(currentState2.World)
	if not vector or not vector_2 then return end
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	local magnitude: Vector3 = distToBox(currentCamera.CFrame.Position, vector, vector_2)
	if v and v.id ~= currentState2.Id then
		destroyScene()
	end

	if magnitude <= EggHuntConfig.Weather.ShowDistance then
		if not v then
			local success, result = pcall(buildScene, currentState2)
			if success and result then
				v = result
				ensureLoop()
			elseif not success then
				warn("[EggHunt] scene:", result)
			end
		end
		if v then
			v.target = 1
			v.dissolve = false
		end
	elseif magnitude > EggHuntConfig.Weather.HideDistance and v then
		fadeScene(false)
	end
end

local function onState()
	local state = readState()

	currentState = state
	if isLive(state) then
		announce(state)
	elseif v then
		fadeScene(state ~= nil and state.State == "Claimed")
	end

	refresh()
end
ReplicatedStorage:GetAttributeChangedSignal("EggHunt"):Connect(onState)
task.spawn(onState)
task.spawn(function()
	while true do
		task.wait(0.25)
		if currentState ~= nil or v ~= nil then pcall(refresh) end
	end
end)

task.spawn(function()
	local eggHuntNotice = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("EggHuntNotice", 60)
	if eggHuntNotice and eggHuntNotice:IsA("RemoteEvent") then
		eggHuntNotice.OnClientEvent:Connect(function(kind)
			if kind == "Beaten" then showNote("ANOTHER HUNTER REACHED THE EGG FIRST!") end
		end)
	end
end)