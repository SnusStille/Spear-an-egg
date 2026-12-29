local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local SoundService = game:GetService("SoundService")
local GuiService = game:GetService("GuiService")
local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local GraphicsTier = require(Shared:WaitForChild("GraphicsTier"))
local OwnerConfig = require(Shared:WaitForChild("OwnerConfig"))

local OwnerShow = {}

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(14, 9, 24)
local fromRGB = Color3.fromRGB
OwnerShow.S = {
	riser = 136240696542270,
	boom = 135343493604697,
	stamp = 132257858773006,
	confetti = 121701745440615,
	fly = 81548875985908,
	jackpot = 72575593264731,
	nightopen = 105086971652669,
	holeopen = 92530719887237,
	stormopen = 126524842952102,
	divineopen = 140432762260737,
	gust = 128364654930653,
	voidslam = 80679761896039,
	message = 111152116717450,
}

OwnerShow.T = {
	Focus = "rbxassetid://133639087150378",
	Ring = "rbxassetid://83509734554028",
	Star = "rbxassetid://74510864437337",
	Glow = ShopFxAssets.Glow,
	Rays = ShopFxAssets.Rays,
	Sparkle = ShopFxAssets.Sparkle,
}

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function calm()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end
local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end
local function outBack(p: number, value: number?)
	local v = value or 1.7
	p = clamp01(p) - 1
	return 1 + (v + 1) * p ^ 3 + v * p ^ 2
end
local function outCubic(value: number)
	return 1 - (1 - clamp01(value)) ^ 3
end
local function smooth(p: number)
	p = clamp01(p)

	return p * p * (3 - p * 2)
end
function OwnerShow.Sound(key: string, volume: number, playbackSpeed: number?): Instance?
	local entry = OwnerShow.S[key]
	if not entry then return nil end
	local sound = Instance.new("Sound")
	sound.Name = "Show_" .. key
	sound.SoundId = "rbxassetid://" .. entry
	sound.Volume = volume
	sound.PlaybackSpeed = playbackSpeed or 1
	local sfx = SoundService:FindFirstChild("SFX")
	if sfx and sfx:IsA("SoundGroup") then sound.SoundGroup = sfx end
	sound.Parent = SoundService
	sound:Play()
	Debris:AddItem(sound, 8)
	return sound
end
local function tickSound(p: number, playbackSpeed: number, flag: boolean?)
	local showTick = Instance.new("Sound")
	showTick.Name = "Show_tick"
	showTick.SoundId = flag and "rbxassetid://123905354466913" or "rbxassetid://97969853138225"
	showTick.Volume = math.min(1, p * 2.4)
	showTick.PlaybackSpeed = playbackSpeed
	local sfx = SoundService:FindFirstChild("SFX")
	if sfx and sfx:IsA("SoundGroup") then showTick.SoundGroup = sfx end
	showTick.Parent = SoundService
	showTick:Play()
	Debris:AddItem(showTick, if flag then 5 else 1.5)
end
task.spawn(function()
	local sounds = {}
	for _, v in { 132679558812886, 77370555639858 } do
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://" .. v
		table.insert(sounds, sound)
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(sounds) end)
end)

local currentThrowModules
local function scenePlaying(): boolean
	local throwModules = currentThrowModules
	if not throwModules then
		local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
		local controllers = playerScripts and playerScripts:FindFirstChild("Controllers")
		throwModules = controllers and controllers:FindFirstChild("ThrowModules")
	end

	currentThrowModules = throwModules

	if currentThrowModules then
		for _, childName in ipairs({ "HatchCine", "EggShowcase", "HatchCinematic" }) do
			local child = currentThrowModules:FindFirstChild(childName)
			if child then
				local success, result = pcall(require, child)
				if success and type(result) == "table" and result.IsPlaying and result.IsPlaying() then
					return true
				end
			end
		end
	end
	return false
end
local attributeNames = {
	"IsThrowing", "InEncounter", "EncounterFirst", "CrossingArrival", "R2WelcomePending", "RewardCardOpen",
	"WelcomeBackBusy",
}
local childNames = { "RiftOpeningGui", "RiftResultsGui", "WorldOpen" }
local v
function OwnerShow.Why(kind: string)
	if LocalPlayer:GetAttribute("DataLoaded") ~= true then return "loading" end
	for _, attributeName in ipairs(attributeNames) do
		local attribute = LocalPlayer:GetAttribute(attributeName)
		if attribute ~= nil and attribute ~= false then return attributeName end
	end
	local throwMode = LocalPlayer:GetAttribute("ThrowMode")
	local isAiming = throwMode == "aiming" or throwMode == "entering"
	if throwMode ~= nil and throwMode ~= "idle" and not isAiming then
		return "throw " .. tostring(throwMode)
	end
	if LocalPlayer:GetAttribute("InThrowCinematic") == true and not isAiming then
		return "InThrowCinematic"
	end
	if scenePlaying() then return "hatch" end
	if kind == "stage" then
		if LocalPlayer:GetAttribute("CatchBannerBusy") == true then return "catch banner" end
		local adminEvent = ReplicatedStorage:GetAttribute("AdminEvent")
		if adminEvent ~= nil and adminEvent ~= "" and adminEvent ~= false then return "raid" end
	end
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui then
		for _, screenGui in ipairs(playerGui:GetChildren()) do
			if screenGui:IsA("ScreenGui") and screenGui.Enabled and screenGui:GetAttribute("CrossingGui") == true then
				return "crossing"
			end
		end
		for _, childName in ipairs(childNames) do
			local screenGui = playerGui:FindFirstChild(childName)
			if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then
				return childName
			end
		end
	end

	local currentCamera = workspace.CurrentCamera
	if
		currentCamera
		and currentCamera.CameraType == Enum.CameraType.Scriptable
		and not isAiming
		and LocalPlayer:GetAttribute("IsTraining") ~= true
	then
		v = v or os.clock()
		if os.clock() - v < 45 then return "camera" end
	else
		v = nil
	end
	return nil
end
function OwnerShow.Blocked(value: string?): boolean
	return OwnerShow.Why(value or "text") ~= nil
end

local statesByName = {}

local function lane(name: string)
	local state = { name = name, queue = {}, cur = nil, handle = nil, t0 = 0, freeSince = nil, endedAt = -math.huge }
	statesByName[name] = state
	local function done()
		state.cur, state.handle = nil, nil
		state.endedAt = os.clock()
		LocalPlayer:SetAttribute(name == "stage" and "OwnerShowUp" or "OwnerTextUp", nil)
	end
	local function step()
		local blocked = OwnerShow.Blocked(name)
		if state.cur then
			if blocked then
				local cur = state.cur
				local handle = state.handle
				local elapsed = os.clock() - state.t0
				state.token += 1
				if handle and handle.Hide then pcall(handle.Hide, true) end
				done()
				if elapsed < cur.need then table.insert(state.queue, 1, cur) end
			end
			return
		end
		if #state.queue == 0 or blocked then
			state.freeSince = nil
		else
			state.freeSince = state.freeSince or os.clock()
			if os.clock() - state.freeSince < 0.35 or os.clock() - state.endedAt < 0.25 then
				return
			end
			local cur = table.remove(state.queue, 1)
			if os.clock() - cur.at > 600 then return end
			local now = os.clock()
			state.cur = cur
			state.t0 = now
			state.token += 1
			local token = state.token
			LocalPlayer:SetAttribute(name == "stage" and "OwnerShowUp" or "OwnerTextUp", true)
			local success, result = pcall(cur.start, cur, function()
				if state.token == token then
					done()
				end
			end)
			if success then
				if state.token == token then state.handle = result end
			else
				warn("[OwnerShow]", result)
				done()
			end
		end
	end
	state.token = 0
	state.step = step
	task.spawn(function()
		while true do
			local success, result = pcall(step)
			if not success then warn("[OwnerShow]", result) end
			task.wait(0.1)
		end
	end)
	return state
end
local function push(data, data2)
	if data.cur and data.cur.key == data2.key and data.handle and data.handle.Bump and data.handle.Bump(data2.d) then
		return
	end
	for _, v in ipairs(data.queue) do
		if v.key == data2.key and data2.merge then
			data2.merge(v)
			return
		end
	end
	table.insert(data.queue, data2)
end
for _, attributeName in ipairs({ "ThrowMode", "IsThrowing", "InThrowCinematic", "InEncounter", "CrossingArrival" }) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(function()
		task.defer(function()
			for _, state in pairs(statesByName) do
				pcall(state.step)
			end
		end)
	end)
end
local state = lane("text")
local state2 = lane("stage")
function OwnerShow.State()
	return {
		text = #state.queue + (state.cur and 1 or 0),
		stage = #state2.queue + (state2.cur and 1 or 0),
		showing = state2.cur and state2.cur.key,
	}
end

local list = {
	fromRGB(255, 214, 74),
	fromRGB(96, 226, 255),
	fromRGB(255, 104, 186),
	fromRGB(140, 255, 110),
	fromRGB(190, 128, 255),
	white,
}
local image
task.spawn(function()
	local ownerUserId = OwnerConfig.GetOwnerUserId()
	if ownerUserId == 0 then
		return
	end
	for _ = 1, 4 do
		local success, result = pcall(function()
			return Players:GetUserThumbnailAsync(
				ownerUserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size150x150
			)
		end)
		if success and result then
			image = result
			return
		end
		task.wait(3)
	end
end)
local function stage(dimTo: number, col: Color3)
	local currentCamera = workspace.CurrentCamera
	local viewportSize = currentCamera.ViewportSize
	local clamped = math.clamp(math.min(viewportSize.X / 1280, viewportSize.Y / 720), 0.5, 1.6)
	local tier = GraphicsTier.Tier()
	local still = calm()
	local liveEventAdmin = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
		and game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("LiveEventAdmin")
	local window = liveEventAdmin and liveEventAdmin:FindFirstChild("Window")
	local gui = new("ScreenGui", {
		Name = "OwnerShow",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = if window and window.Visible then 220 else 58,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local v = {
		gui = gui,
		k = clamped,
		vp = viewportSize,
		t = 0,
		col = col,
		still = still,
		tier = tier,
		steps = {},
		dead = false,
	}

	local shade = new("Frame", {
		Name = "Shade",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = col:Lerp(fromRGB(6, 3, 14), 0.93),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, gui)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.25, 0),
			NumberSequenceKeypoint.new(0.75, 0),
			NumberSequenceKeypoint.new(1, 0.35),
		}),
	}, shade)
	local lines = new("ImageLabel", {
		Name = "Lines", BackgroundTransparency = 1, Image = OwnerShow.T.Focus, ImageColor3 = col:Lerp(white, 0.6), ImageTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.fromOffset(viewportSize.X * 1.25, viewportSize.X * 1.25),
		ZIndex = 2,
	}, gui)
	local root = new("Frame", {
		Name = "Root",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.46),
		Size = UDim2.fromOffset(0, 0),
		ZIndex = 3,
	}, gui)
	local flash = new("Frame", {
		Name = "Flash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = col:Lerp(white, 0.72),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 20,
	}, gui)
	v.root = root
	v.shade = shade
	v.lines = lines
	v.flash = flash
	local function img(root, image: string, p: number, imageColor: Color3, imageTransparency: number, zIndex: number)
		return new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = image,
			ImageColor3 = imageColor,
			ImageTransparency = imageTransparency,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(p, p),
			ZIndex = zIndex,
		}, root)
	end
	v.img = img

	function v.word(text: string, p: number, p2: number, color2: Color3, color3: Color3, options)
		local options2 = options or {}
		local px = p * clamped
		local v = viewportSize.X * 0.92
		local v2 = TextService:GetTextSize(text, 100, FredokaOne, Vector2.new(100_000, 300)).X / 100
		if v < v2 * px then px = v / v2 end
		local list = {}
		local width = 0
		local scale = math.max(1, px / 100)
		local holder = new("Frame", {
			Name = "Word",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(0, p2 * clamped),
			Size = UDim2.fromOffset(0, 0),
			ZIndex = options2.z or 9,
		}, root)
		for _, code in utf8.codes(text) do
			local text2 = utf8.char(code)
			local product = TextService:GetTextSize(text2, 100, FredokaOne, Vector2.new(10000, 300)).X / 100 * px
			if text2 ~= " " then
				local textLabel = new("TextLabel", {
					BackgroundTransparency = 1,
					Font = FredokaOne,
					Text = text2,
					TextSize = math.floor(px / scale),
					TextColor3 = white,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset((product + 8) / scale, px * 1.2 / scale),
					ZIndex = options2.z or 9,
					TextTransparency = 1,
				}, holder)
				local st = new("UIStroke", {
					Thickness = math.max(2, px * 0.075) / scale,
					Color = options2.ink or color,
					LineJoinMode = Enum.LineJoinMode.Round,
					Transparency = 1,
				}, textLabel)
				new("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, color2),
						ColorSequenceKeypoint.new(0.45, color2:Lerp(color3, 0.25)),
						ColorSequenceKeypoint.new(1, color3),
					}),
				}, textLabel)
				table.insert(list, {
					l = textLabel,
					st = st,
					sc = new("UIScale", { Scale = scale }, textLabel),
					x = width + product / 2,
				})
			end
			width += product
		end
		for _, item in ipairs(list) do
			item.x -= width / 2
			item.l.Position = UDim2.fromOffset(item.x, 0)
		end
		local v3 = { holder = holder, width = width, px = px, list = list }
		function v3.At(x: number)
			for i, item in ipairs(list) do
				local value = (x - (i - 1) * (options2.gap or 0.022)) / 0.26
				local remaining = if value <= 0 then 1 else math.max(0, 1 - value * 3)
				local l, st = item.l, item.st
				l.TextTransparency = remaining
				st.Transparency = remaining
				if value > 0 then
					local clamp01_2 = clamp01(value)
					item.sc.Scale = scale * (still and 1 or 2.1 - outBack(clamp01_2, 2.2) * 1.1)

					local yOffset = if still or value < 1 then 0 else math.sin(x * 3.4 - i * 0.42) * px * 0.022
					item.l.Position = UDim2.fromOffset(item.x, yOffset)
					item.l.Rotation = if still then 0 else (1 - clamp01_2) * (i % 2 == 0 and 14 or -14)
				end
			end
		end
		function v3.Out(x: number)
			for _, item in ipairs(list) do
				item.l.TextTransparency, item.st.Transparency = clamp01(x * 1.3), clamp01(x * 1.3)
			end
			holder.Position = UDim2.fromOffset(0, p2 * clamped + clamped * 26 * x)
		end
		return v3
	end
	function v.line(text: string, p: number, p2: number, textColor: Color3, zIndex: number?)
		local textLabel = new("TextLabel", {
			BackgroundTransparency = 1, Font = FredokaOne, Text = text, TextSize = math.floor(p * clamped), TextColor3 = textColor, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(0, p2 * clamped),
			Size = UDim2.fromOffset(math.min(viewportSize.X * 0.9, clamped * 900), p * 1.3 * clamped), TextTruncate = Enum.TextTruncate.AtEnd,
			TextTransparency = 1, ZIndex = zIndex or 9,
		}, root)
		local st = new("UIStroke", {
			Thickness = math.max(1.6, p * 0.085 * clamped),
			Color = color,
			LineJoinMode = Enum.LineJoinMode.Round,
			Transparency = 1,
		}, textLabel)
		return {
			l = textLabel,
			st = st,
			Fade = function(x: number) textLabel.TextTransparency, st.Transparency = 1 - x, 1 - x end,
		}
	end

	function v.header(text: string, p: number)
		local frame = new("Frame", {
			Name = "Head",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(0, p * clamped),
			Size = UDim2.fromOffset(0, clamped * 48),
			AutomaticSize = Enum.AutomaticSize.X,
			ZIndex = 9,
		}, root)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, clamped * 12),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, frame)
		local imageLabel = new("ImageLabel", {
			BackgroundColor3 = fromRGB(60, 14, 28),
			Image = image or "",
			Size = UDim2.fromOffset(clamped * 60, clamped * 60),
			LayoutOrder = 1,
			ZIndex = 9,
			BackgroundTransparency = 1,
			ImageTransparency = 1,
		}, frame)
		new("UICorner", { CornerRadius = UDim.new(1, 0) }, imageLabel)
		local uiStroke = new(
			"UIStroke",
			{ Thickness = clamped * 3, Color = fromRGB(255, 214, 90), Transparency = 1 },
			imageLabel
		)
		local label = new("TextLabel", {
			BackgroundTransparency = 1,
			Font = FredokaOne,
			Text = text,
			TextSize = math.floor(clamped * 46),
			TextColor3 = white,
			Size = UDim2.fromOffset(0, clamped * 54),
			AutomaticSize = Enum.AutomaticSize.X,
			TextTransparency = 1,
			LayoutOrder = 2,
			ZIndex = 9,
		}, frame)
		local uiStroke2 = new("UIStroke", {
			Thickness = math.max(2, clamped * 3.4),
			Color = color,
			LineJoinMode = Enum.LineJoinMode.Round,
			Transparency = 1,
		}, label)
		local uiScale = new("UIScale", {}, frame)
		return {
			Set = function(p: number, scale: number)
				local imageTransparency = 1 - p
				local backgroundTransparency = 1 - p
				local transparency = 1 - p
				local textTransparency = 1 - p
				local transparency2 = 1 - p
				imageLabel.ImageTransparency = imageTransparency
				imageLabel.BackgroundTransparency = backgroundTransparency
				uiStroke.Transparency = transparency
				label.TextTransparency = textTransparency
				uiStroke2.Transparency = transparency2
				uiScale.Scale = scale
			end,
			label = label,
		}
	end

	local list2 = {}
	local count = if still then 0 elseif tier == "perf" then 18 elseif tier == "mobile" then 38 else 84
	local frame = new(
		"Frame",
		{ Name = "Confetti", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 12 },
		gui
	)
	local random = Random.new()
	for i = 1, count do
		local xOffset = random:NextNumber(7, 13) * clamped
		local frame2 = new("Frame", {
			BackgroundColor3 = if i % 3 == 0 then col:Lerp(white, 0.2) else list[i % #list + 1],
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(xOffset, xOffset * random:NextNumber(0.5, 1.5)),
			Visible = false,
			ZIndex = 12,
		}, frame)
		list2[i] = { f = frame2, on = false }
	end
	local v2 = 0
	function v.confetti(count2: number, x: number, y: number, p: number, max: number, p2: number)
		count2 = math.floor(count2 * count)
		for _ = 1, count2 do
			v2 = v2 % math.max(1, #list2) + 1
			local item = list2[v2]
			if not item then return end
			local angle = math.rad(p + random:NextNumber(-max, max))
			local product = p2 * random:NextNumber(0.45, 1.1) * viewportSize.Y
			local vx = math.cos(angle) * product
			local vy = math.sin(angle) * product
			local r = random:NextNumber(0, 360)
			local vr = random:NextNumber(-420, 420)
			local flip = random:NextNumber(5, 12)
			local life = random:NextNumber(1.7, 2.8)
			item.on = true
			item.x = x
			item.y = y
			item.vx = vx
			item.vy = vy
			item.r = r
			item.vr = vr
			item.flip = flip
			item.t = 0
			item.life = life
			item.f.Visible = true
		end
	end
	table.insert(v.steps, function(amount: number)
		local v = viewportSize.Y * 1.5
		for _, item in ipairs(list2) do
			if item.on then
				item.t += amount
				local v3 = math.exp(-amount * 1.9)
				item.vx *= v3
				item.vy = item.vy * v3 + v * amount * 0.55
				item.x += (item.vx + math.sin(item.t * 5 + item.r) * 26 * clamped) * amount
				item.y += item.vy * amount
				item.r += item.vr * amount
				if item.t > item.life or item.y > viewportSize.Y + 30 then
					item.on = false
					item.f.Visible = false
				else
					item.f.Position = UDim2.fromOffset(item.x, item.y)
					item.f.Rotation = item.r
					item.f.BackgroundTransparency = clamp01((item.t - item.life + 0.5) / 0.5) * 0.9
						+ (math.sin(item.t * item.flip) > 0.55 and 0.35 or 0)
				end
			end
		end
	end)

	function v.ring(imageColor: Color3, p: number, p2: number, p3: number, imageTransparency: number)
		if still then return end
		local guiObject = img(root, OwnerShow.T.Ring, p * clamped, imageColor, imageTransparency, 4)
		local t = v.t
		local function step(_: number)
			local value = (v.t - t) / p3
			if value >= 1 then
				guiObject:Destroy()
				local index = table.find(v.steps, step)
				if index then table.remove(v.steps, index) end
				return
			end

			local product = (p + (p2 - p) * outCubic(value)) * clamped
			guiObject.Size = UDim2.fromOffset(product, product)
			guiObject.ImageTransparency = imageTransparency + (1 - imageTransparency) * value ^ 1.5
		end
		table.insert(v.steps, step)
	end

	local function underBand(): number
		local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		local adminDialogueGui = playerGui and playerGui:FindFirstChild("AdminDialogueGui")
		local announce = adminDialogueGui
			and adminDialogueGui:IsA("ScreenGui")
			and adminDialogueGui.Enabled
			and adminDialogueGui:FindFirstChild("Announce")
		local row = announce
			and announce:IsA("CanvasGroup")
			and announce.Visible
			and announce.GroupTransparency < 0.7
			and announce:FindFirstChild("Row")
		if not row or not row:IsA("GuiObject") then return 0 end
		return math.max(
			0,
			row.AbsolutePosition.Y
				+ row.AbsoluteSize.Y
				+ GuiService:GetGuiInset().Y
				+ clamped * 10
				- (viewportSize.Y * 0.46 - clamped * 256)
		)
	end
	local result = underBand()
	local low = result
	local uiScale = new("UIScale", {}, root)
	local endTime = 0
	local v3 = 0
	local currentT = 0
	function v.shake(p: number)
		if not still then
			local t = v.t
			v3 = p
			currentT = t
		end
	end
	local v4 = 0
	local currentT2 = -10
	local v5 = 0.3
	function v.blink(p: number, p2: number)
		local v6 = if still then p * 0.35 else p
		local t = v.t
		v4 = v6
		currentT2 = t
		v5 = p2
	end
	v.dimTo = dimTo
	v.dimNow = 1
	local renderSteppedConnection
	local number = random:NextNumber(0, 100)
	v.conn = RunService.RenderStepped:Connect(function(dt: number)
		if v.dead then return end
		dt = math.min(dt, 0.1)
		v.t += dt
		v.dimNow += (v.dimTo - v.dimNow) * (1 - math.exp(-dt * 9))
		shade.BackgroundTransparency = v.dimNow
		flash.BackgroundTransparency = 1 - v4 * clamp01(1 - (v.t - currentT2) / v5) ^ 1.6
		local product = v3 * math.exp(-(v.t - currentT) * 8)
		if os.clock() > endTime then
			endTime = os.clock() + 0.25
			result = underBand()
		end
		low += (result - low) * (1 - math.exp(-dt * 8))
		v.low = low
		uiScale.Scale = 1 - math.min(0.24, low / viewportSize.Y * 1.1)
		root.Position = UDim2.new(
			0.5,
			math.noise(v.t * 34, number) * product * 2 * clamped,
			0.46,
			low * 0.62 + math.noise(number, v.t * 34) * product * 2 * clamped
		)
		for i = #v.steps, 1, -1 do
			local step = v.steps[i]
			if step then step(dt) end
		end
		if v.frame then
			local success, result2 = pcall(v.frame, v.t, dt)
			if not success then
				warn("[OwnerShow]", result2)
				v.close(true)
			end
		end
	end)

	function v.quake(p: number, p2: number)
		if still or LocalPlayer:GetAttribute("IsTraining") == true then return end
		local startTime = os.clock()
		if renderSteppedConnection then renderSteppedConnection:Disconnect() end
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local progress = (os.clock() - startTime) / p2
			local currentCamera = workspace.CurrentCamera
			if progress >= 1 or v.gone or not currentCamera or currentCamera.CameraType ~= Enum.CameraType.Custom then
				if renderSteppedConnection then
					renderSteppedConnection:Disconnect()
					renderSteppedConnection = nil
				end
				return
			end
			local product = p * (1 - progress) ^ 2
			currentCamera.CFrame *= CFrame.new(
				math.noise(os.clock() * 26, 1) * product,
				math.noise(2, os.clock() * 26) * product,
				0
			)
				* CFrame.Angles(0, 0, math.noise(os.clock() * 22, 5) * product * 0.02)
		end)
	end
	function v.close(flag: boolean?)
		if v.dead then return end
		v.dead = true
		if flag then v.gone = true end
		v.conn:Disconnect()
		gui:Destroy()
		if v.done then v.done() end
	end
	gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	return v
end

local function hex(color): Color3?
	return if type(color) == "string" and color:match("^%x%x%x%x%x%x$") then Color3.fromHex(color) else nil
end
local function plain(name: string)
	local match, match2 = name:match("^(.-)%s*%((.-)%)%s*$")
	return match or name, match2
end
local function assetModel(childName: string, childName2): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local asset = assets and assets:FindFirstChild(childName)
	return if asset and type(childName2) == "string" then asset:FindFirstChild(childName2) else nil
end
local function describe(d)
	local icons = HudAssets.Icons
	local qty = math.max(1, math.floor(tonumber(d.qty) or 1))
	local id = tostring(d.id or "")
	local v, match = plain(tostring(d.name or "a gift"))
	local state = {
		n = qty,
		title = v:upper(),
		sub = match and match:upper(),
		col = hex(d.color) or fromRGB(255, 224, 120),
		icon = icons.Gift,
		count = false,
		to = "right",
	}
	local kind = d.kind
	if kind == "Charges" then
		state.title = qty > 1 and "VOID SPEARS" or "VOID SPEAR"
		state.sub = "x100 LUCK ON YOUR NEXT THROW"
		state.icon = "rbxassetid://117669271733962"
		state.model = assetModel("Spears", "Void_Spear")
		state.pose = "spear"
		state.col = fromRGB(190, 118, 255)
		state.to = "void"
		state.slam = true
	elseif kind == "Tickets" then
		state.title = qty > 1 and "LUCKY SPINS" or "LUCKY SPIN"
		state.sub = "SPIN THE WHEEL FOR FREE"
		state.icon = ShopFxAssets.PassTicket
		state.col = fromRGB(130, 255, 100)
		state.to = "spin"
	elseif kind == "Cash" or kind == "Essence" or kind == "Power" or kind == "HeldPower" then
		state.count = true
		state.amount = tonumber(d.qty) or 0
		state.icon = if kind == "Cash" then icons.Cash else kind == "Essence" and "essence" or icons.Power
		state.title = kind == "Cash" and "MONEY" or kind == "Essence" and "ESSENCE" or "POWER"
		state.sub = nil
		state.to = kind
		if kind == "Cash" then
			state.col = fromRGB(130, 255, 90)
		elseif kind == "Essence" then
			state.col = fromRGB(206, 150, 255)
		else
			state.col = fromRGB(255, 184, 60)
		end
	elseif kind == "PassGift" then
		state.icon = if id == "pass:x2Power" then icons.Power elseif id == "pass:x2Cash" then icons.Cash else icons.Luck
		state.title = id == "pass:x2Power" and "x2 POWER" or id == "pass:x2Cash" and "x2 MONEY" or "x2 LUCK"
		state.sub = "YOURS FOREVER"
	elseif kind == "Pets" then
		local text = workspace:GetAttribute("Dimension") == "Corruption" and "pet2:" or "pet:"
		state.icon = icons.Paw
		state.to = "animals"
		if id:sub(1, #text) == text then
			state.model = assetModel("Pets", d.arg)
			state.pose = "pet"
		end
	elseif kind == "RiftEgg" then
		state.title = qty > 1 and "RIFT EGGS" or "RIFT EGG"
		state.sub = "YOUR NEW ANIMAL IS ALREADY WAITING"
		state.icon = ShopFxAssets.Egg
		state.to = "animals"
	elseif kind == "Spear" then
		state.icon = icons.Spear
		state.model = assetModel("Spears", d.arg)
		state.pose = "spear"
		state.sub = if match then match:upper() .. " SPEAR" else "NEW SPEAR"
		state.to = "spear"
	elseif kind == "Title" then
		state.title = v:gsub(" title$", ""):upper()
		state.sub = "NEW TITLE"
		state.icon = icons.Trophy
		state.to = "title"
	elseif kind == "Machine" or kind == "R2Progress" then
		state.icon = icons.UpgradeArrow
		if qty > 1 then state.sub = "+" .. qty end
	end
	if type(d.reason) == "string" and d.reason ~= "" then state.sub = d.reason end
	return state
end

local function picture(_, data, frame, p: number)
	if data.model then
		local success, result, v = pcall(function()
			local model = require(Shared:WaitForChild("ViewportModelCache")).Clone(data.model)
			if not model:IsA("Model") then
				local model2 = Instance.new("Model")
				model.Parent = model2
				model = model2
			end
			for _, descendant in ipairs(model:GetDescendants()) do
				if descendant:IsA("BillboardGui") or descendant:IsA("Highlight") then
					descendant:Destroy()
				end
			end
			local viewportFrame = new("ViewportFrame", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(p * 1.5, p * 1.5),
				Ambient = fromRGB(214, 206, 232),
				LightColor = fromRGB(255, 246, 232),
				LightDirection = Vector3.new(-0.5, -1, -0.7),
				ZIndex = 7,
			}, frame)
			local worldModel = new("WorldModel", {}, viewportFrame)
			local currentCamera = new("Camera", { FieldOfView = 24 }, viewportFrame)
			viewportFrame.CurrentCamera = currentCamera
			local cframe, v = require(Shared.ViewportModelCache).Box(model)
			local pivot = model:GetPivot()
			local localCFrame = cframe:ToObjectSpace(pivot)
			local clone
			if data.pose == "spear" then
				clone = model:Clone()
				for _, descendant in ipairs(clone:GetDescendants()) do
					if descendant:IsA("SurfaceAppearance") or descendant:IsA("Decal") then
						descendant:Destroy()
					elseif descendant:IsA("BasePart") then
						if descendant:IsA("MeshPart") then descendant.TextureID = "" end
						descendant.Material = Enum.Material.Neon
						descendant.Color = data.col:Lerp(white, 0.4)
						descendant.Size += Vector3.one * v.Magnitude * 0.017
					end
				end
				clone.Parent = worldModel
			end
			model.Parent = worldModel
			for _, part in ipairs(model:GetDescendants()) do
				if part:IsA("BasePart") and part.Transparency < 1 then
					local _, _, value = part.Color:ToHSV()
					if value < 0.5 then
						part.Color = part.Color:Lerp(data.col:Lerp(white, 0.25), 0.42)
					end
				end
			end
			local halfMagnitude = v.Magnitude / 2
			local z = halfMagnitude / 0.21255656167002213 * (data.pose == "spear" and 1.02 or 1.12)
			currentCamera.CFrame = CFrame.new(0, 0, z)
			local function set(value: number)
				if data.pose == "spear" then
					local cframe = CFrame.Angles(0, 0, math.rad(-42))
						* CFrame.Angles(math.rad(90), 0, 0)
						* CFrame.Angles(0, 0, value * 1.5)
						* localCFrame
					model:PivotTo(cframe)
					if clone then clone:PivotTo(CFrame.new(0, 0, -v.Magnitude * 0.12) * cframe) end
				else
					model:PivotTo(CFrame.Angles(math.rad(8), value * 0.9 + math.rad(200), 0) * localCFrame)
				end
			end
			set(0)
			return viewportFrame, set
		end)
		if success and result then return result, v end
	end
	if data.icon == "essence" then
		local frame2 = new("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(p, p),
			ZIndex = 7,
		}, frame)
		pcall(function()
			require(Shared:WaitForChild("EssenceUI", 2)).Icon(frame2, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 7,
			})
		end)
		return frame2, nil
	end
	return new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = data.icon,
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(p, p),
		ZIndex = 7,
	}, frame), nil
end

local function centreOf(guiObject)
	if not guiObject or not guiObject:IsA("GuiObject") or not guiObject.Visible or guiObject.AbsoluteSize.X < 4 then
		return nil
	end
	local screenGui = guiObject:FindFirstAncestorOfClass("ScreenGui")
	if not screenGui or not screenGui.Enabled then return nil end
	local parent = guiObject.Parent
	while parent and parent ~= screenGui do
		if parent:IsA("GuiObject") and not parent.Visible then return nil end
		parent = parent.Parent
	end
	return guiObject.AbsolutePosition + guiObject.AbsoluteSize / 2 + GuiService:GetGuiInset()
end
OwnerShow.Places = {
	void = { { "QuickInventory", "VoidSpearHud" }, { "VoidSpearHud", "Body" }, { "VoidSpearMeter", "Root" } },
	animals = { { "MainHUD", "Animals" } }, title = { { "MainHUD", "Trophy" } },
	spear = { { "QuickInventory", "Holder" } },
	Cash = { { "CurrencyHUD", "MoneyChip" } }, Essence = { { "CurrencyHUD", "MoneyChip" } },
	Power = { { "CurrencyHUD", "PowerChip" } }, HeldPower = { { "CurrencyHUD", "PowerChip" } },
}
local function place(to: string)
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	for _, v in ipairs(OwnerShow.Places[to] or {}) do
		local child = playerGui and playerGui:FindFirstChild(v[1])
		local v2 = child and centreOf(child:FindFirstChild(v[2], true))
		if v2 then return v2 end
	end
	return nil
end

local function floorAt(x: number, z: number)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	local map = workspace:FindFirstChild("Map")
	if map then raycastParams.FilterDescendantsInstances = { map } end
	local raycastResult = workspace:Raycast(Vector3.new(x, 60, z), Vector3.new(0, -90, 0), raycastParams)
	return if raycastResult then raycastResult.Position.Y else 8
end
local function nearSpawn(): boolean
	local currentCamera = workspace.CurrentCamera
	return currentCamera ~= nil and (currentCamera.CFrame.Position - Vector3.new(0, 20, 60)).Magnitude < 260
end
local function anchorPart(name: string, size: Vector3, cframe: CFrame, parent)
	return new("Part", {
		Name = name,
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Transparency = 1,
		Size = size,
		CFrame = cframe,
	}, parent)
end
local function burstEmitter(parent, data)
	return new("ParticleEmitter", {
		Texture = data.tex, Rate = 0, Lifetime = NumberRange.new(data.l0, data.l1), Speed = NumberRange.new(data.v0, data.v1), SpreadAngle = Vector2.new(180, 180),
		Drag = data.drag or 2.4, Acceleration = Vector3.new(0, data.g or -16, 0),
		Size = data.size, Color = data.color, LightEmission = 0.75, LightInfluence = 0, Brightness = data.bright or 2.4, RotSpeed = NumberRange.new(-120, 120),
		Rotation = NumberRange.new(0, 360),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.65, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, parent)
end
local function worldFolder()
	local ownerShowFx = workspace:FindFirstChild("OwnerShowFx")
	if not ownerShowFx then
		ownerShowFx = Instance.new("Folder")
		ownerShowFx.Name = "OwnerShowFx"
		ownerShowFx.Parent = workspace
	end
	return ownerShowFx
end
function OwnerShow.Fireworks(color: Color3, count: number)
	if calm() or not nearSpawn() then
		return
	end
	local tier = GraphicsTier.Tier()
	if tier == "perf" then
		count = 2
	elseif tier == "mobile" then
		count = math.ceil(count * 0.6)
	end
	local count2 = if tier == "full" then 70 else 34
	for i = 1, count do
		task.delay((i - 1) * 0.16, function()
			local random = Random.new()
			local x = random:NextNumber(-70, 70)
			local z = random:NextNumber(-90, 50)
			local y = random:NextNumber(46, 78)
			local instance = anchorPart("Rocket", Vector3.one, CFrame.new(x, 10, z), worldFolder())
			local attachment0 = new("Attachment", { Position = Vector3.new(0, 0.6, 0) }, instance)
			local attachment1 = new("Attachment", { Position = Vector3.new(0, -0.6, 0) }, instance)
			local v = if i % 2 == 0 then list[random:NextInteger(1, 5)] else color
			local trail = new("Trail", {
				Attachment0 = attachment0,
				Attachment1 = attachment1,
				Lifetime = 0.35,
				LightEmission = 1,
				LightInfluence = 0,
				Color = ColorSequence.new(white, v),
				FaceCamera = true,
				WidthScale = NumberSequence.new(1, 0),
				Transparency = NumberSequence.new(0.1, 1),
			}, instance)
			TweenService:Create(instance, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				CFrame = CFrame.new(x + random:NextNumber(-6, 6), y, z),
			}):Play()
			task.wait(0.42)
			trail.Enabled = false
			local numberSequence = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 2.6),
				NumberSequenceKeypoint.new(0.5, 1.7),
				NumberSequenceKeypoint.new(1, 0),
			})
			burstEmitter(instance, {
				tex = OwnerShow.T.Sparkle,
				l0 = 0.9,
				l1 = 1.6,
				v0 = 26,
				v1 = 44,
				size = numberSequence,
				color = ColorSequence.new(v:Lerp(white, 0.55), v),
				drag = 2.2,
				g = -14,
			}):Emit(count2)
			burstEmitter(instance, {
				tex = OwnerShow.T.Glow,
				l0 = 0.25,
				l1 = 0.3,
				v0 = 0,
				v1 = 0,
				size = NumberSequence.new(10, 34),
				color = ColorSequence.new(v:Lerp(white, 0.4)),
				g = 0,
			}):Emit(1)
			Debris:AddItem(instance, 2.2)
		end)
	end
end
OwnerShow.SlamAt = Vector3.new(-27, 0, -24)
function OwnerShow.SpearFalls(x: number)
	local void_Spear = assetModel("Spears", "Void_Spear")
	if not void_Spear or not nearSpawn() then
		return
	end
	local folder = new("Folder", { Name = "GiantSpear" }, worldFolder())
	local success, result = pcall(function()
		local clone = void_Spear:Clone()
		for _, descendant in ipairs(clone:GetDescendants()) do
			if
				descendant:IsA("LuaSourceContainer")
				or descendant:IsA("Sound")
				or descendant:IsA("BillboardGui")
				or descendant:IsA("JointInstance")
				or descendant:IsA("WeldConstraint")
			then
				descendant:Destroy()
			elseif descendant:IsA("BasePart") then
				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.CanQuery = false
				descendant.CanTouch = false
				descendant.CastShadow = false
				descendant.Massless = true
			end
		end
		clone:ScaleTo(clone:GetScale() * 5.6)
		local slamAt = OwnerShow.SlamAt
		local result = floorAt(slamAt.X, slamAt.Z)
		local cframe = CFrame.Angles(math.rad(-90), 0, 0) * CFrame.Angles(0, 0, math.rad(35))
		clone:PivotTo(cframe)
		local cframe2, size = clone:GetBoundingBox()
		local vector = cframe2:VectorToWorldSpace(size)
		vector = Vector3.new(math.abs(vector.X), math.abs(vector.Y), math.abs(vector.Z))
		local y = cframe2.Position.Y - math.max(vector.Y, size.Magnitude * 0.45) / 2
		local cframe3 = CFrame.Angles(math.rad(5), 0, math.rad(-7))
		local cframe4 = CFrame.new(slamAt.X, result - y - vector.Y * 0.14, slamAt.Z) * cframe3 * cframe
		clone:PivotTo(cframe4 + Vector3.new(0, 330, 0))
		clone.Parent = folder
		new("Highlight", {
			Adornee = clone,
			FillColor = fromRGB(120, 44, 220),
			FillTransparency = 0.62,
			OutlineColor = fromRGB(232, 190, 255),
			OutlineTransparency = 0.05,
			DepthMode = Enum.HighlightDepthMode.Occluded,
		}, folder)
		local parent = anchorPart(
			"Core",
			Vector3.new(6, vector.Y * 0.8, 6),
			CFrame.new(slamAt.X, result + vector.Y * 0.4, slamAt.Z),
			folder
		)
		local parent2 = anchorPart(
			"Ground",
			Vector3.new(1, 0.2, 1),
			CFrame.new(slamAt.X, result + 0.3, slamAt.Z),
			folder
		)
		local isFull = GraphicsTier.Tier() == "full"
		local startTime = os.clock()
		local renderStepped = false

		local renderSteppedConnection
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if not folder.Parent then
				renderSteppedConnection:Disconnect()
			else
				local difference = os.clock() - startTime - x
				if difference < 0 then
					local clamp01_2 = clamp01(1 + difference / 0.42)
					clone:PivotTo(cframe4 + Vector3.new(0, (1 - clamp01_2 ^ 1.6) * 330, 0))
				elseif not renderStepped then
					renderStepped = true
					clone:PivotTo(cframe4)
					local colorSequence = ColorSequence.new(fromRGB(236, 206, 255), fromRGB(128, 40, 230))
					burstEmitter(parent2, {
						tex = OwnerShow.T.Sparkle,
						l0 = 0.8,
						l1 = 1.7,
						v0 = 30,
						v1 = 74,
						size = NumberSequence.new(3.4, 0),
						color = colorSequence,
						drag = 2.6,
						g = -30,
						bright = 3,
					}):Emit(if isFull then 110 else 46)
					burstEmitter(parent2, {
						tex = OwnerShow.T.Glow,
						l0 = 0.35,
						l1 = 0.45,
						v0 = 0,
						v1 = 0,
						size = NumberSequence.new(20, 90),
						color = ColorSequence.new(fromRGB(196, 120, 255)),
						g = 0,
						bright = 2,
					}):Emit(1)
					local emitter = burstEmitter(parent, {
						tex = OwnerShow.T.Glow,
						l0 = 1.2,
						l1 = 2,
						v0 = 2,
						v1 = 6,
						size = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(0.3, 1.6),
							NumberSequenceKeypoint.new(1, 0),
						}),
						color = colorSequence,
						drag = 0.4,
						g = 8,
						bright = 3,
					})
					emitter.Shape = Enum.ParticleEmitterShape.Cylinder
					emitter.Rate = if isFull then 46 else 18
					local pointLight = new("PointLight", {
						Color = fromRGB(180, 90, 255),
						Brightness = 5,
						Range = 44,
						Shadows = false,
					}, parent2)
					TweenService:Create(pointLight, TweenInfo.new(1.4), { Brightness = 0.9 }):Play()
					local attachment0 = new("Attachment", { Position = Vector3.new(0, 150, 0) }, parent2)
					local attachment1 = new("Attachment", {}, parent2)
					for i = 1, 2 do
						local beam = new("Beam", {
							Attachment0 = attachment0, Attachment1 = attachment1, FaceCamera = true, LightEmission = 1, LightInfluence = 0, Segments = 12,
							Width0 = if i == 1 then 10 else 34, Width1 = if i == 1 then 22 else 60, Brightness =
								if i == 1 then 3 else 1.4,
							Color = ColorSequence.new(fromRGB(150, 70, 255), fromRGB(214, 150, 255)), Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 1),
								NumberSequenceKeypoint.new(0.6, 0.72),
								NumberSequenceKeypoint.new(1, 0.45),
							}),
						}, parent2)
						TweenService:Create(beam, TweenInfo.new(i * 0.5 + 1.6, Enum.EasingStyle.Quad), {
							Width0 = 1,
							Width1 = i + 1.5,
						}):Play()
					end
					for i = 0, 1 do
						local instance = anchorPart(
							"Ring",
							Vector3.new(8, 0.1, 8),
							CFrame.new(slamAt.X, result + 0.35 + i * 0.06, slamAt.Z),
							folder
						)
						local decal = new("Decal", {
							Texture = OwnerShow.T.Ring,
							Face = Enum.NormalId.Top,
							Color3 = if i == 0 then fromRGB(214, 150, 255) else white,
							Transparency = 0.05,
						}, instance)
						local x2 = 170 - i * 60
						TweenService:Create(
							instance,
							TweenInfo.new(i * 0.25 + 0.9, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
							{ Size = Vector3.new(x2, 0.1, x2) }
						):Play()
						TweenService:Create(
							decal,
							TweenInfo.new(i * 0.25 + 0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
							{ Transparency = 1 }
						):Play()
					end
				elseif difference < 0.7 then
					local rx = math.sin(difference * 46) * math.exp(-difference * 7) * 0.035
					clone:PivotTo(cframe4 * CFrame.Angles(rx, 0, rx * 0.6))
				elseif difference > 8.5 then
					renderSteppedConnection:Disconnect()
					for _, descendant in ipairs(folder:GetDescendants()) do
						if descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail") then
							descendant.Enabled = false
						elseif descendant:IsA("BasePart") and descendant.Transparency < 1 then
							TweenService:Create(
								descendant,
								TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
								{
									Transparency = 1,
									Position = descendant.Position + Vector3.new(0, 14, 0),
								}
							):Play()
						elseif descendant:IsA("Light") then
							TweenService:Create(descendant, TweenInfo.new(1), { Brightness = 0 }):Play()
						end
					end
					burstEmitter(parent, {
						tex = OwnerShow.T.Sparkle,
						l0 = 0.8,
						l1 = 1.4,
						v0 = 6,
						v1 = 20,
						size = NumberSequence.new(2.4, 0),
						color = ColorSequence.new(fromRGB(236, 206, 255), fromRGB(150, 70, 240)),
						g = 6,
					}):Emit(if isFull then 60 else 24)
				end
			end
		end)
	end)
	if not success then warn("[OwnerShow] spear", result) end
	Debris:AddItem(folder, x + 11)
end

local lastTime = -100
local function giftShow(p, callback)
	local d = p.d
	local data = describe(d)
	local flag = os.clock() - lastTime < 3 or LocalPlayer:GetAttribute("ThrowMode") == "aiming"
	local stage2 = stage(0.34, data.col)
	function stage2.done()
		lastTime = os.clock()
		callback()
	end
	local k = stage2.k
	local v = if flag or stage2.still then 0.16 else 0.86
	local guiObject = stage2.img(stage2.root, OwnerShow.T.Glow, 760 * k, data.col, 1, 3)
	local guiObject2 = stage2.img(stage2.root, OwnerShow.T.Rays, 1040 * k, data.col, 1, 4)
	local guiObject3 = stage2.img(stage2.root, OwnerShow.T.Rays, 760 * k, data.col:Lerp(white, 0.5), 1, 5)
	local frame = new("Frame", {
		Name = "Thing",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(0, -14 * k),
		Size = UDim2.fromOffset(300 * k, 300 * k),
		ZIndex = 7,
	}, stage2.root)
	local uiScale = new("UIScale", { Scale = 0.001 }, frame)
	local instance, fn = picture(stage2, data, frame, 290 * k)
	local header = stage2.header(d.all and "STILLE GAVE EVERYONE" or "STILLE GAVE YOU", -222)
	local v2 = if data.count then "+" .. NumberFormat.Abbreviate(data.amount) .. " " .. data.title else data.title
	local word = stage2.word(v2, 92, 178, data.col:Lerp(white, 0.82), data.col, nil)
	local line = if data.sub and data.sub ~= "" then stage2.line(data.sub, 32, 244, fromRGB(255, 244, 222)) else nil

	local guiObject4, guiObject5, uiScale2
	local n = data.n
	local v3 = if n > 1 and not data.count then v + 0.62 else math.huge
	local function setBadge()
		if not guiObject4 then
			local v = 116 * k
			local scale = math.max(1, v / 100)
			guiObject4 = new("Frame", {
				Name = "Times",
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(176 * k, 84 * k),
				Size = UDim2.fromOffset(0, 0),
				ZIndex = 11,
				Visible = false,
			}, stage2.root)
			guiObject5 = new("TextLabel", {
				BackgroundTransparency = 1,
				Font = FredokaOne,
				TextColor3 = white,
				TextSize = math.floor(v / scale),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(340 * k / scale, 130 * k / scale),
				Rotation = -9,
				ZIndex = 11,
			}, guiObject4)
			new("UIScale", { Scale = scale }, guiObject5)
			new(
				"UIStroke",
				{ Thickness = math.max(3, 8 * k) / scale, Color = color, LineJoinMode = Enum.LineJoinMode.Round },
				guiObject5
			)
			new(
				"UIGradient",
				{ Rotation = 90, Color = ColorSequence.new(fromRGB(255, 250, 190), fromRGB(255, 176, 30)) },
				guiObject5
			)
			uiScale2 = new("UIScale", {}, guiObject4)
		end
		guiObject5.Text = "x" .. (if n >= 1000 then NumberFormat.Abbreviate(n) else tostring(n))
	end
	if v3 < math.huge then setBadge() end
	local list = {}
	if not stage2.still and stage2.tier ~= "perf" then
		for i = 1, if stage2.tier == "mobile" then 6 else 11 do
			local img = stage2.img(stage2.root, OwnerShow.T.Sparkle, 40 * k, white, 1, 10)
			list[i] = { s = img, a = i * 2.399, r = i * 53 % 150 + 130, p = i * 0.37 }
		end
	end
	if not flag and not stage2.still then OwnerShow.Sound("riser", 0.5) end
	if data.slam then OwnerShow.SpearFalls(v) end
	local v4 = v + (flag and 2.7 or 3.5) + (line and 0.3 or 0) + (n > 1 and 0.3 or 0)

	local flag2 = false
	local flag3 = false
	local flag4 = false
	local vector2, vector
	local lastValue = -10
	local count = 0
	local lastValue2 = -1
	function stage2.frame(p: number, p2: number)
		header.Set(clamp01(p / 0.18), (1 - outCubic(p / 0.25)) * 0.25 + 1)
		if p < v then
			local ratio = p / v
			stage2.lines.ImageTransparency = 1 - smooth(ratio) * 0.55

			stage2.lines.Rotation = math.floor(p * 18) * 37 % 360
			guiObject.ImageTransparency = 1 - ratio * 0.55
			local product = (ratio * 0.8 + 0.2) * 760 * k
			guiObject.Size = UDim2.fromOffset(product, product)
			uiScale.Scale = math.max(0.001, outBack(ratio * 1.6) * 0.34)
			frame.Rotation = math.sin(p * 40) * 5 * ratio
			if fn then fn(p * (ratio * 9 + 1)) end
			if not instance:IsA("Frame") then instance.ImageColor3 = Color3.new(0.1, 0.07, 0.14) end
			return
		end

		if not flag2 then
			flag2 = true
			OwnerShow.Sound("boom", 0.62, if flag then 1.05 else 1)
			OwnerShow.Sound("confetti", 0.42)
			if data.slam then OwnerShow.Sound("voidslam", 0.55) end
			if instance:IsA("ImageLabel") or instance:IsA("ViewportFrame") then
				instance.ImageColor3 = white
			end
			stage2.blink(0.8, 0.34)
			stage2.shake(16)
			stage2.ring(data.col:Lerp(white, 0.4), 160, 1500, 0.6, 0.05)
			stage2.ring(white, 90, 900, 0.42, 0.2)
			stage2.confetti(0.45, stage2.vp.X * 0.5, stage2.vp.Y * 0.46, -90, 180, 1.15)
			stage2.quake(if data.slam then 1.5 else 0.7, 0.5)
			if d.all then OwnerShow.Fireworks(data.col, if data.slam then 9 else 6) end
		end
		local difference = p - v
		if difference > 0.2 and not stage2.side then
			stage2.side = true
			stage2.confetti(0.28, 0, stage2.vp.Y * 0.86, -58, 16, 2.3)
			stage2.confetti(0.27, stage2.vp.X, stage2.vp.Y * 0.86, -122, 16, 2.3)
		end
		local clamp01_2 = clamp01((p - v4) / 0.55)
		stage2.lines.ImageTransparency = 1 - clamp01(1 - difference / 0.45) * 0.75
		stage2.lines.Rotation = math.floor(p * 20) * 53 % 360
		guiObject.ImageTransparency = math.sin(difference * 4) * 0.06 + 0.38 + clamp01_2 * 0.62
		guiObject.Size = UDim2.fromOffset(860 * k, 860 * k)
		guiObject3.Rotation += p2 * 26
		guiObject2.Rotation -= p2 * 15
		local result = outCubic(difference / 0.3)
		guiObject3.ImageTransparency = 1 - result * 0.5 * (1 - clamp01_2)
		guiObject2.ImageTransparency = 1 - result * 0.3 * (1 - clamp01_2)
		local v5 = 1.35 - outBack(difference / 0.42, 2.4) * 0.35
		local v6 = math.exp(-(p - lastValue) * 9) * 0.16
		if fn then fn(p * 1 + (1 - math.exp(-difference * 2)) * 6) end
		word.At(difference - 0.1)
		if data.count and difference > 0.1 then
			local clamp01_3 = clamp01((difference - 0.1) / 0.8)
			local rounded = math.floor(clamp01_3 * 14)
			if rounded ~= lastValue2 and clamp01_3 < 1 then
				lastValue2 = rounded
				tickSound(0.14, clamp01_3 * 0.7 + 0.9)
			elseif clamp01_3 >= 1 and lastValue2 < 99 then
				lastValue2 = 99
				tickSound(0.22, 1, true)
			end
		end
		if line then
			line.Fade(clamp01((difference - 0.42) / 0.2) * (1 - clamp01_2))
		end
		if p >= v3 and guiObject4 then
			if not flag3 then
				flag3 = true
				guiObject4.Visible = true
				OwnerShow.Sound("stamp", 0.6)
				stage2.shake(9)
				stage2.ring(fromRGB(255, 220, 110), 120, 700, 0.4, 0.25)
				stage2.confetti(0.2, stage2.vp.X * 0.5 + 176 * k, stage2.vp.Y * 0.46 + 84 * k, -90, 180, 0.8)
				lastValue = p
			end

			uiScale2.Scale = (stage2.still and 1 or 2.6 - outBack((p - v3) / 0.2, 1.2) * 1.6) * (v6 * 2.2 + 1)
			guiObject5.TextTransparency = clamp01_2
			guiObject5:FindFirstChildOfClass("UIStroke").Transparency = clamp01_2
		end
		for _, item in ipairs(list) do
			local remainder = (difference * 0.9 + item.p) % 1
			item.s.ImageTransparency = 1 - math.sin(remainder * math.pi) * (1 - clamp01_2)
			item.s.Position = UDim2.fromOffset(
				math.cos(item.a) * item.r * k * 1.25,
				math.sin(item.a) * item.r * k - 14 * k
			)
			local product = (math.sin(remainder * math.pi) * 34 + 18) * k
			item.s.Size = UDim2.fromOffset(product, product)
			item.s.Rotation = difference * 60
		end
		if clamp01_2 <= 0 then
			uiScale.Scale = math.max(0.001, v5 + v6)
			frame.Position = UDim2.fromOffset(0, (math.sin(difference * 2.4) * 7 + -14) * k)
			frame.Rotation = if fn then 0 else math.sin(difference * 1.9) * 4
			return
		end

		if not vector2 then
			vector2 = Vector2.new(0, -14 * k)
			local vector_2 = place(data.to) or Vector2.new(stage2.vp.X + 60 * k, stage2.vp.Y * 0.42)
			vector = (vector_2 - Vector2.new(stage2.vp.X * 0.5, stage2.vp.Y * 0.46 + (stage2.low or 0) * 0.62))
				/ (1 - math.min(0.24, (stage2.low or 0) / stage2.vp.Y * 1.1))
			stage2.dimTo = 1
			OwnerShow.Sound("fly", 0.5)
		end
		local product = clamp01_2 * clamp01_2 * (3 - clamp01_2 * 2)
		local vector2_2 = Vector2.new((vector2.X + vector.X) / 2, math.min(vector2.Y, vector.Y) - 170 * k)
		local vector_2 = vector2 * (1 - product) ^ 2
			+ vector2_2 * (product * 2 * (1 - product))
			+ vector * product * product
		frame.Position = UDim2.fromOffset(vector_2.X, vector_2.Y)
		uiScale.Scale = math.max(0.001, 1 - product * 0.8)
		header.Set(1 - clamp01(clamp01_2 * 2), 1)
		word.Out(clamp01_2)
		if clamp01_2 >= 1 and not flag4 then
			flag4 = true
			stage2.close()
		end
	end
	return {
		Hide = function() stage2.close(true) end,
		Bump = function(p): boolean
			if stage2.dead or vector2 then return false end
			local qty = math.max(1, math.floor(tonumber(p.qty) or 1))
			if data.count then return false end
			n += qty
			count += 1
			setBadge()
			if v3 == math.huge or not flag3 then
				v3 = math.max(stage2.t, v + 0.5)
			else
				OwnerShow.Sound("stamp", 0.6, math.min(1.5, count * 0.07 + 1))
				lastValue = stage2.t
				stage2.shake(8)
				stage2.ring(fromRGB(255, 220, 110), 120, 700, 0.4, 0.3)
				stage2.confetti(0.22, stage2.vp.X * 0.5, stage2.vp.Y * 0.46, -90, 180, 1)
			end
			v4 = math.min(math.max(v4, stage2.t + 1.7), v + 11)
			return true
		end,
	}
end
function OwnerShow.Gift(data)
	if type(data) ~= "table" then return end
	push(state2, {
		key = "gift:" .. tostring(data.id or data.kind) .. (data.all and ":all" or ""), at = os.clock(), need = 1.7, d = data, start = giftShow,
		merge = function(p)
			p.d = table.clone(p.d)
			p.d.qty = (tonumber(p.d.qty) or 1) + (tonumber(data.qty) or 1)
		end,
	})
end

local function mult(value: number)
	return "x"
		.. (if value >= 1000 then NumberFormat.Abbreviate(value) elseif value == math.floor(value) then tostring(math.floor(value)) else string.format("%.1f", value))
end
local images = {
	Luck = { "LUCK", fromRGB(120, 255, 90), "rbxassetid://129999605379344" },
	Money = { "MONEY", fromRGB(255, 214, 70), "rbxassetid://125841856699565" },
	XP = { "TRAINING POWER", fromRGB(255, 160, 50), "rbxassetid://91888380548629" },
}
local function boostShow(p, done)
	local d = p.d

	local from = if type(d.from) == "table" then d.from else {}
	local list = {}
	for _, key in ipairs({ "Luck", "Money", "XP" }) do
		local v = tonumber(d[key]) or 1
		local w = tonumber(from[key]) or 1
		if v > 1 then table.insert(list, { key = key, v = v, w = w, up = v / math.max(1, w) }) end
	end
	table.sort(list, function(a, b) return if a.up ~= b.up then a.up > b.up else a.v > b.v end)
	local item = list[1]
	if not item then
		task.defer(done)
		return nil
	end
	local images2 = images[item.key]
	local v = item.v > 4
	local lastValue = math.max(1, item.w)
	local v2 = item.v
	local stage2 = stage(0.3, images2[2])
	stage2.done = done
	local k = stage2.k
	local guiObject = stage2.img(stage2.root, OwnerShow.T.Glow, 900 * k, images2[2], 1, 3)
	local guiObject2 = stage2.img(stage2.root, OwnerShow.T.Rays, 1180 * k, images2[2], 1, 4)
	local guiObject3 = stage2.img(stage2.root, OwnerShow.T.Rays, 860 * k, white, 1, 5)
	local flag = item.key == "Luck" and v2 >= 1000
	local header = stage2.header(
		flag and "STILLE WENT INSANE" or lastValue > 1 and "STILLE MADE IT EVEN MORE" or "STILLE TURNED ON",
		-230
	)
	local imageLabel = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = images2[3],
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(0, -118 * k),
		Size = UDim2.fromOffset(160 * k, 160 * k),
		ZIndex = 7,
		ImageTransparency = 1,
	}, stage2.root)
	local v3 = 178 * k
	local scale = math.max(1, v3 / 100)
	local frame = new("Frame", {
		Name = "Number",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(0, 40 * k),
		Size = UDim2.fromOffset(0, 0),
		ZIndex = 10,
	}, stage2.root)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = mult(lastValue),
		TextColor3 = white,
		TextSize = math.floor(v3 / scale),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(700 * k / scale, 200 * k / scale),
		ZIndex = 10,
	}, frame)
	new("UIScale", { Scale = scale }, textLabel)
	new(
		"UIStroke",
		{ Thickness = math.max(4, 12 * k) / scale, Color = color, LineJoinMode = Enum.LineJoinMode.Round },
		textLabel
	)
	local uiGradient = new("UIGradient", { Rotation = 18 }, textLabel)
	local uiScale = new("UIScale", {}, frame)
	local word = stage2.word(images2[1], 96, 176, images2[2]:Lerp(white, 0.82), images2[2], nil)
	local seconds = tonumber(d.seconds) or 60
	local text
	if seconds < 90 then
		text = math.max(1, math.floor(seconds + 0.5)) .. " SEC"
	else
		text = math.max(1, math.floor(seconds / 60 + 0.5)) .. " MIN"
	end
	local texts = {}
	for i = 2, #list do
		table.insert(texts, mult(list[i].v) .. " " .. images[list[i].key][1])
	end
	local line = stage2.line(
		(if #texts > 0 then "+ " .. table.concat(texts, "  + ") .. "   " else "") .. "FOR EVERYONE  •  " .. text,
		34,
		246,
		fromRGB(255, 246, 220)
	)

	local function climbTime(a: number, b: number): number
		return if stage2.still then 0.2 else math.clamp(math.log10(math.max(1.01, b / a)) * 0.38 + 0.6, 0.65, 2.1)
	end
	local v4 = climbTime(lastValue, v2)
	local t = 0.2
	local sum = t + v4
	local count = 0
	local lastText = ""
	local flag2 = false
	local lastValue2 = -1
	local v5 = sum + 2.9
	if not stage2.still then OwnerShow.Sound("riser", 0.42, 0.75 / math.max(0.75, v4)) end
	local function rainbow(x: number): ColorSequence
		local colorSequenceKeypoints = {}
		for i = 0, 6 do
			colorSequenceKeypoints[i + 1] = ColorSequenceKeypoint.new(
				i / 6,
				Color3.fromHSV((i / 6 * 0.9 + x) % 1, 0.55, 1)
			)
		end
		return ColorSequence.new(colorSequenceKeypoints)
	end
	function stage2.frame(p: number, p2: number)
		header.Set(clamp01(p / 0.16), (1 - outCubic(p / 0.25)) * 0.25 + 1)
		imageLabel.ImageTransparency = 1 - clamp01(p / 0.2)
		guiObject3.Rotation += p2 * (clamp01(p / sum) * 90 + 20)
		guiObject2.Rotation -= p2 * 18
		local clamp01_2 = clamp01((p - t) / v4)
		if v then
			uiGradient.Color = rainbow(p * (clamp01_2 * 0.9 + 0.25))
		else
			uiGradient.Color = ColorSequence.new(images2[2]:Lerp(white, 0.75), images2[2])
		end
		if not flag2 then
			local v6 = clamp01_2 ^ 1.35
			local v7
			if v2 - lastValue <= 4 then
				v7 = lastValue + (v2 - lastValue) * v6
			else
				v7 = lastValue * (v2 / lastValue) ^ v6
			end
			local text = if v2 <= 5 then string.format("x%.1f", v7) else mult(math.max(1, math.floor(v7)))
			if text ~= lastText then
				lastText = text
				textLabel.Text = text
			end
			local rounded = math.floor(clamp01_2 * 26)
			if rounded ~= lastValue2 then
				lastValue2 = rounded
				tickSound(clamp01_2 * 0.14 + 0.16, clamp01_2 * 1.1 + 0.8)
				uiScale.Scale = clamp01_2 * 0.3 + 0.62 + 0.05
			end
			uiScale.Scale += (clamp01_2 * 0.3 + 0.6 - uiScale.Scale) * (1 - math.exp(-p2 * 22))
			textLabel.Rotation = math.noise(p * 22, 3) * 9 * clamp01_2
			imageLabel.Rotation = math.sin(p * 38) * 9 * clamp01_2
			stage2.lines.ImageTransparency = 1 - clamp01_2 * 0.6
			stage2.lines.Rotation = math.floor(p * 18) * 37 % 360
			guiObject.ImageTransparency = 1 - clamp01_2 * 0.55
			guiObject3.ImageTransparency = 1 - clamp01_2 * 0.35
			if p < sum then return end
			flag2 = true
			textLabel.Text = mult(v2)
			textLabel.Rotation = 0
			imageLabel.Rotation = 0
			if count == 0 then OwnerShow.Sound("jackpot", 0.6) end
			OwnerShow.Sound("boom", 0.5, math.min(1.4, count * 0.06 + 1))
			if count > 0 then OwnerShow.Sound("stamp", 0.5, math.min(1.5, count * 0.07 + 1)) end
			stage2.blink(0.85, 0.36)
			stage2.shake(20)
			stage2.quake(0.9, 0.5)
			stage2.ring(images2[2]:Lerp(white, 0.4), 200, 1700, 0.65, 0.05)
			stage2.ring(white, 120, 1000, 0.45, 0.2)
			stage2.confetti(0.5, stage2.vp.X * 0.5, stage2.vp.Y * 0.5, -90, 180, 1.25)
			stage2.confetti(0.25, 0, stage2.vp.Y * 0.86, -58, 16, 2.4)
			stage2.confetti(0.25, stage2.vp.X, stage2.vp.Y * 0.86, -122, 16, 2.4)
			OwnerShow.Fireworks(images2[2], if flag then 14 elseif count == 0 then 7 else 3)
			if flag then
				OwnerShow.Sound("voidslam", 0.5)
				for i = 1, 4 do
					task.delay(i * 0.16, function()
						if not stage2.dead then
							stage2.ring(Color3.fromHSV(i / 5, 0.6, 1), 160, 2300, 0.7, 0.05)
							stage2.shake(16)
							if i % 2 == 0 then
								stage2.confetti(
									0.35,
									stage2.vp.X * (i == 2 and 0.25 or 0.75),
									stage2.vp.Y * 0.5,
									-90,
									180,
									1.4
								)
							end
						end
					end)
				end
				v5 += 1.4
			end
		end
		local difference = p - sum
		local clamp01_3 = clamp01((p - v5) / 0.45)
		stage2.lines.ImageTransparency = 1 - clamp01(1 - difference / 0.5) * 0.8
		guiObject.ImageTransparency = clamp01_3 * 0.6 + 0.4
		guiObject3.ImageTransparency = clamp01_3 * 0.5 + 0.5
		guiObject2.ImageTransparency = clamp01_3 * 0.3 + 0.7
		uiScale.Scale = (stage2.still and 1 or 1.5 - outBack(difference / 0.4, 2.6) * 0.5)
			* (math.sin(difference * 7) * 0.025 + 1)
			* (if flag then math.sin(difference * 13) * 0.05 + 1.22 else 1)
		if flag and not stage2.still and clamp01_3 <= 0 then
			textLabel.Rotation = math.sin(difference * 9) * 2.2
			stage2.lines.ImageTransparency = 0.72
			stage2.lines.Rotation = math.floor(p * 18) * 37 % 360
		end
		if count == 0 then
			word.At(difference - 0.08)
			line.Fade(clamp01((difference - 0.4) / 0.2) * (1 - clamp01_3))
		else
			line.Fade(1 - clamp01_3)
		end
		if clamp01_3 > 0 then
			stage2.dimTo = 1
			if not stage2.flew then
				stage2.flew = true
				OwnerShow.Sound("fly", 0.5)
			end
			local imageTransparency = smooth(clamp01_3)
			frame.Position = UDim2.fromOffset(
				stage2.vp.X * 0.42 * imageTransparency,
				40 * k + stage2.vp.Y * 0.42 * imageTransparency
			)
			uiScale.Scale *= 1 - imageTransparency * 0.85
			imageLabel.Position = UDim2.fromOffset(
				stage2.vp.X * 0.42 * imageTransparency,
				-118 * k + (stage2.vp.Y * 0.5 + 60 * k) * imageTransparency
			)
			imageLabel.ImageTransparency = imageTransparency
			header.Set(1 - clamp01(clamp01_3 * 2), 1)
			word.Out(clamp01_3)
			if clamp01_3 >= 1 then stage2.close() end
		end
	end
	return {
		Hide = function() stage2.close(true) end,

		Bump = function(dict): boolean
			local v6 = tonumber(dict[item.key]) or 1
			if stage2.dead or stage2.flew or stage2.t > v5 - 0.05 or v6 <= v2 then return false end
			if not flag2 then
				v2 = v6
				v = v or v6 > 4
				v4 = math.max(v4, stage2.t - t + 0.35)
				sum = t + v4
				v5 = sum + 2.9
				return true
			end
			lastValue = v2
			v2 = v6
			v = v or v6 > 4
			count += 1
			t, flag2, lastValue2 = stage2.t, false, -1
			v4 = math.min(0.8, climbTime(lastValue, v2))
			sum = t + v4
			v5 = sum + 2.4
			return true
		end,
	}
end

local function clockNow(): number
	return workspace:GetServerTimeNow()
end
local currentScreenGui
local function rushClock(data)
	if currentScreenGui then
		currentScreenGui:Destroy()
		currentScreenGui = nil
	end
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end
	local viewportSize = workspace.CurrentCamera.ViewportSize
	local clamped = math.clamp(math.min(viewportSize.X / 1280, viewportSize.Y / 720), 0.55, 1.5)
	local screenGui = new("ScreenGui", {
		Name = "OwnerRush",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 57,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = false,
	}, playerGui)
	currentScreenGui = screenGui
	local frame = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, clamped * 62),
		Size = UDim2.fromOffset(clamped * 400, clamped * 92),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
	}, screenGui)
	new("UICorner", { CornerRadius = UDim.new(0, clamped * 24) }, frame)
	new("UIStroke", { Color = color, Thickness = clamped * 5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame)
	local uiGradient = new("UIGradient", { Rotation = 20 }, frame)
	local uiScale = new("UIScale", {}, frame)
	local function lab(text, p, position, size, textXAlignment)
		local textLabel = new("TextLabel", {
			BackgroundTransparency = 1,
			Font = FredokaOne,
			Text = text,
			TextSize = math.min(100, p * clamped),
			TextColor3 = white,
			Position = position,
			Size = size,
			TextXAlignment = textXAlignment,
			ZIndex = 3,
		}, frame)
		new(
			"UIStroke",
			{ Color = color, Thickness = math.max(2.5, clamped * 5), LineJoinMode = Enum.LineJoinMode.Round },
			textLabel
		)
		return textLabel
	end
	lab(
		mult(tonumber(data.Luck) or 1) .. " LUCK",
		40,
		UDim2.new(0, clamped * 22, 0, clamped * 4),
		UDim2.new(0.66, 0, 0, clamped * 56),
		Enum.TextXAlignment.Left
	)
	local textLabel = lab(
		"10",
		58,
		UDim2.new(0.6, 0, 0, 0),
		UDim2.new(0.4, clamped * -18, 0, clamped * 62),
		Enum.TextXAlignment.Right
	)
	local frame2 = new("Frame", {
		Position = UDim2.new(0, clamped * 18, 1, clamped * -26),
		Size = UDim2.new(1, clamped * -36, 0, clamped * 14),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, frame)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, frame2)
	local frame3 = new(
		"Frame",
		{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 3 },
		frame2
	)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, frame3)
	local clamped2 = math.max(1, data.untilAt - data.fromAt)
	local lastValue
	local endTime = 0
	local enabled = false
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local clockNow2 = clockNow()
		local difference = data.untilAt - clockNow2
		if difference <= -0.6 or screenGui.Parent == nil then
			renderSteppedConnection:Disconnect()
			screenGui:Destroy()
			LocalPlayer:SetAttribute("OwnerRushUp", nil)
			if currentScreenGui == screenGui then currentScreenGui = nil end
			return
		end
		if os.clock() > endTime then
			endTime = os.clock() + 0.2
			enabled = clockNow2 >= data.fromAt and not OwnerShow.Blocked("text")
		end
		if screenGui.Enabled ~= enabled then
			screenGui.Enabled = enabled
			LocalPlayer:SetAttribute("OwnerRushUp", if enabled then true else nil)
		end
		local flag = difference < 3.5
		local product = os.clock() * (flag and 0.9 or 0.35)
		if flag then
			uiGradient.Color = ColorSequence.new(fromRGB(255, 120, 84), fromRGB(236, 30, 66))
		else
			uiGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHSV(product % 1, 0.62, 1)),
				ColorSequenceKeypoint.new(0.5, Color3.fromHSV((product + 0.18) % 1, 0.62, 1)),
				ColorSequenceKeypoint.new(1, Color3.fromHSV((product + 0.36) % 1, 0.62, 1)),
			})
		end
		if difference <= 0 then
			textLabel.Text = "OVER"
		elseif difference < 10 then
			textLabel.Text = string.format("%.1f", difference)
		else
			textLabel.Text = tostring(math.ceil(difference))
		end
		frame3.Size = UDim2.fromScale(clamp01(difference / clamped2), 1)
		local rounded = math.ceil(difference)
		if rounded ~= lastValue and enabled and difference > 0 then
			lastValue = rounded
			if rounded <= 3 then
				OwnerShow.Sound("stamp", 0.3, 1.1)
			else
				tickSound(0.12, 1)
			end
		end
		uiScale.Scale = (flag and 0.08 or 0.03) * math.max(0, 1 - (1 - difference % 1) * 4) + 1
	end)
end
local function rushShow(p, done)
	local d = p.d
	if clockNow() > d.untilAt - 2 then
		task.defer(done)
		return nil
	end
	local col = fromRGB(255, 206, 60)
	local stage2 = stage(0.36, col)
	stage2.done = done
	local k = stage2.k
	local guiObject = stage2.img(stage2.root, OwnerShow.T.Glow, 1000 * k, col, 1, 3)
	local guiObject2 = stage2.img(stage2.root, OwnerShow.T.Rays, 1300 * k, fromRGB(255, 120, 220), 1, 4)
	local guiObject3 = stage2.img(stage2.root, OwnerShow.T.Rays, 940 * k, white, 1, 5)
	local rounded = math.floor(d.untilAt - d.fromAt + 0.5)
	local header = stage2.header("GET TO THE THROW LINE!", -238)
	local function big(text, p, p2, zIndex)
		local scale = math.max(1, p * k / 100)
		local box = new("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(0, p2 * k),
			Size = UDim2.fromOffset(0, 0),
			ZIndex = zIndex,
		}, stage2.root)
		local textLabel = new("TextLabel", {
			BackgroundTransparency = 1,
			Font = FredokaOne,
			Text = text,
			TextColor3 = white,
			TextSize = math.floor(p * k / scale),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(1100 * k / scale, p * 1.2 * k / scale),
			ZIndex = zIndex,
		}, box)
		new("UIScale", { Scale = scale }, textLabel)
		new(
			"UIStroke",
			{ Thickness = math.max(4, p * 0.07 * k) / scale, Color = color, LineJoinMode = Enum.LineJoinMode.Round },
			textLabel
		)
		return {
			box = box,
			l = textLabel,
			g = new("UIGradient", { Rotation = 18 }, textLabel),
			sc = new("UIScale", {}, box),
		}
	end
	local result = big(mult(tonumber(d.Luck) or 1) .. " LUCK", 128, -112, 10)
	local line = stage2.line(
		if rounded <= 15 then "FOR ONE THROW  •  " .. rounded .. " SECONDS" else "FOR " .. rounded .. " SECONDS",
		38,
		-12,
		fromRGB(255, 246, 220)
	)
	local result2 = big("", 210, 128, 11)
	local lastValue
	local flag = false
	local lastValue2 = 0
	if not stage2.still then OwnerShow.Sound("riser", 0.4, 0.75) end
	function stage2.frame(p: number, p2: number)
		local clockNow2 = clockNow()
		local difference = d.fromAt - clockNow2
		header.Set(if flag then 0 else clamp01(p / 0.16), (1 - outCubic(p / 0.25)) * 0.25 + 1)
		guiObject3.Rotation += p2 * 70
		guiObject2.Rotation -= p2 * 40
		local v = p * 0.5
		local colorSequence = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHSV(v % 1, 0.5, 1)),
			ColorSequenceKeypoint.new(0.5, Color3.fromHSV((v + 0.25) % 1, 0.45, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromHSV((v + 0.5) % 1, 0.5, 1)),
		})
		result.g.Color = colorSequence
		result2.g.Color = if flag then colorSequence else ColorSequence.new(white, col)
		if not flag then
			local clamp01_2 = clamp01(p / 0.3)
			guiObject.ImageTransparency = 1 - clamp01_2 * 0.5
			guiObject3.ImageTransparency = 1 - clamp01_2 * 0.4
			guiObject2.ImageTransparency = 1 - clamp01_2 * 0.3
			result.sc.Scale = (outBack(p / 0.4, 2) * 0.6 + 0.4) * (math.sin(p * 9) * 0.02 + 1)
			result.l.Rotation = math.sin(p * 5) * 1.6
			line.Fade(clamp01((p - 0.3) / 0.2))
			local rounded = math.ceil(difference)
			result2.l.Text = if rounded >= 1 and rounded <= 5 then tostring(rounded) else ""
			if rounded ~= lastValue then
				lastValue = rounded
				if rounded >= 1 and rounded <= 5 then
					OwnerShow.Sound("stamp", 0.45, (5 - rounded) * 0.1 + 0.8)
					stage2.shake(7)
					stage2.ring(col, 120, 900, 0.4, 0.3)
				end
			end

			result2.sc.Scale = 1.5 - outBack((1 - difference % 1) / 0.3, 2) * 0.5
			if difference > 0 then return end
			flag = true
			lastValue2 = p
			result2.l.Text = "THROW NOW!"
			result2.l.TextSize = math.floor(result2.l.TextSize * 0.72)
			line.Fade(0)
			OwnerShow.Sound("boom", 0.6)
			OwnerShow.Sound("jackpot", 0.55)
			OwnerShow.Sound("voidslam", 0.4)
			stage2.blink(0.8, 0.35)
			stage2.shake(24)
			stage2.quake(1, 0.5)
			stage2.ring(col, 200, 2200, 0.6, 0.05)
			stage2.ring(white, 120, 1300, 0.45, 0.2)
			stage2.confetti(0.6, stage2.vp.X * 0.5, stage2.vp.Y * 0.5, -90, 180, 1.35)
			OwnerShow.Fireworks(col, 10)
		end
		local difference2 = p - lastValue2
		local clamp01_2 = clamp01((difference2 - 0.95) / 0.35)
		stage2.dimTo = 1
		result2.sc.Scale = (1.7 - outBack(difference2 / 0.28, 2.6) * 0.7) * (1 - smooth(clamp01_2) * 0.5)
		result2.l.Rotation = math.sin(difference2 * 30) * 2.5 * (1 - clamp01(difference2 / 0.5))
		result.sc.Scale = (math.exp(-difference2 * 6) * 0.12 + 1) * (1 - smooth(clamp01_2) * 0.5)
		result.box.Position = UDim2.fromOffset(0, (-112 - smooth(clamp01_2) * 160) * k)
		result.l.TextTransparency = clamp01_2
		result2.l.TextTransparency = clamp01_2
		for _, instance in ipairs({ result.l, result2.l }) do
			local uiStroke = instance:FindFirstChildOfClass("UIStroke")
			if uiStroke then uiStroke.Transparency = clamp01_2 end
		end
		guiObject.ImageTransparency = clamp01_2 * 0.5 + 0.5
		guiObject3.ImageTransparency = clamp01_2 * 0.4 + 0.6
		guiObject2.ImageTransparency = clamp01_2 * 0.3 + 0.7
		if clamp01_2 >= 1 then stage2.close() end
	end
	return { Hide = function() stage2.close(true) end }
end
function OwnerShow.Rush(data)
	rushClock(data)
	push(state2, {
		key = "rush",
		at = os.clock(),
		need = 0,
		d = data,
		start = rushShow,
		merge = function(state)
			state.d = data
			state.at = os.clock()
		end,
	})
end
function OwnerShow.Boost(p)
	push(state2, {
		key = "boost",
		at = os.clock(),
		need = 2.2,
		d = p,
		start = boostShow,
		merge = function(state)
			state.d = p
			state.at = os.clock()
		end,
	})
end

local function titleShow(p, done)
	local d = p.d
	local stage2 = stage(0.62, d.b)
	stage2.done = done
	local guiObject = stage2.img(stage2.root, OwnerShow.T.Glow, 1200 * stage2.k, d.b, 1, 3)
	guiObject.Size = UDim2.fromOffset(1300 * stage2.k, 520 * stage2.k)
	local line = stage2.line(d.top or "EVENT", 34, -74, fromRGB(255, 246, 226))
	local word = stage2.word(d.text, 118, 4, d.a, d.b, { gap = 0.03 })
	local frame = new("Frame", {
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(0, 74 * stage2.k),
		Size = UDim2.fromOffset(0, 5 * stage2.k),
		ZIndex = 8,
	}, stage2.root)
	new("UIGradient", {
		Color = ColorSequence.new(d.b, d.a),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, frame)
	local line2 = if d.sub then stage2.line(d.sub, 32, 108, d.a) else nil
	local flag = false
	function stage2.frame(p: number, _: number)
		if not flag then
			flag = true
			OwnerShow.Sound("boom", 0.4, 0.86)
			if d.sound then OwnerShow.Sound(d.sound, 0.5) end
			stage2.blink(0.4, 0.5)
			stage2.shake(12)
			stage2.quake(0.8, 0.7)
			stage2.ring(d.a, 200, 1800, 0.8, 0.2)
		end
		local clamp01_2 = clamp01((p - 3) / 0.5)
		stage2.lines.ImageTransparency = 1 - clamp01(1 - p / 0.6) * 0.6
		stage2.lines.Rotation = math.floor(p * 18) * 37 % 360
		guiObject.ImageTransparency = 1 - clamp01(p / 0.25) * 0.42 * (1 - clamp01_2)
		word.At(p - 0.05)
		line.Fade(clamp01((p - 0.35) / 0.25) * (1 - clamp01_2))
		if line2 then
			line2.Fade(clamp01((p - 0.6) / 0.25) * (1 - clamp01_2))
		end

		frame.Size = UDim2.fromOffset(word.width * 0.9 * outCubic((p - 0.25) / 0.5) * (1 - clamp01_2), 5 * stage2.k)
		if clamp01_2 > 0 then
			stage2.dimTo = 1
			word.Out(clamp01_2)
		end
		if clamp01_2 >= 1 then stage2.close() end
	end
	return { Hide = function() stage2.close(true) end }
end
function OwnerShow.Title(p)
	push(state2, {
		key = "title",
		at = os.clock(),
		need = 0,
		d = p,
		start = function(p, callback)
			if os.clock() - p.at > 40 then
				task.defer(callback)
				return nil
			end
			return titleShow(p, callback)
		end,
		merge = function(state)
			state.d = p
			state.at = os.clock()
		end,
	})
end

local dialogue
function OwnerShow.HoldFor(text: string): number
	local result = select(2, text:gsub("%S+", ""))
	return math.clamp(4.5 + result * 0.62, 9, 26)
end
function OwnerShow.Message(text: string)
	local holdFor = OwnerShow.HoldFor(text)
	push(state, {
		key = "msg:" .. os.clock(),
		at = os.clock(),
		need = holdFor * 0.6,
		d = text,
		start = function(_, callback)
			local playerScripts = LocalPlayer:WaitForChild("PlayerScripts")
			local Dialogue = require(
				playerScripts:WaitForChild("Controllers"):WaitForChild("AdminEventClient"):WaitForChild("Dialogue")
			)
			if not dialogue or dialogue.dead then dialogue = Dialogue.new() end
			dialogue:Show(text, "announce", nil, holdFor)
			OwnerShow.Sound("message", 0.42)
			local flag = false
			task.delay(holdFor + 0.5, function()
				if not flag then
					flag = true
					callback()
				end
			end)
			return {
				Hide = function()
					flag = true
					dialogue:Hide(true)
				end,
			}
		end,
	})
end

task.spawn(function()
	local list = {}
	for _, v in pairs(OwnerShow.S) do
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://" .. v
		table.insert(list, sound)
	end
	for _, texture in pairs(OwnerShow.T) do
		local decal = Instance.new("Decal")
		decal.Texture = texture
		table.insert(list, decal)
	end
	pcall(function() ContentProvider:PreloadAsync(list) end)
end)
return OwnerShow