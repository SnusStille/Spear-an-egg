local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local AdminEventConfig = require(Shared:WaitForChild("AdminEventConfig"))
local global = AdminEventConfig.Global or {}

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.fromRGB(255, 255, 255)
local color = Color3.fromRGB(205, 205, 214)
local color2 = Color3.fromRGB(6, 6, 10)

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end

local function read()
	local eventPrep = ReplicatedStorage:GetAttribute("EventPrep")
	if type(eventPrep) ~= "string" or eventPrep == "" then return nil end
	local success, result = pcall(function() return HttpService:JSONDecode(eventPrep) end)
	return if success and type(result) == "table" then result else nil
end

local function clock(timeLeft: number): string
	timeLeft = math.max(0, math.ceil(timeLeft))
	return string.format("%02d:%02d", timeLeft // 60, timeLeft % 60)
end

local lastSid
local function preloadAudio(sid: string)
	if lastSid == sid then return end
	lastSid = sid
	task.spawn(function()
		local sounds = {}
		local soundIdSet = {}
		local function add(soundId)
			if type(soundId) ~= "string" or soundId == "" or soundIdSet[soundId] then return end
			soundIdSet[soundId] = true
			local sound = Instance.new("Sound")
			sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
			sound.SoundId = soundId
			table.insert(sounds, sound)
		end
		for _, v in pairs(AdminEventConfig.Sfx or {}) do
			for _, id in ipairs(v.Ids or {}) do
				add(id)
			end
			add(v.Fallback)
		end
		if AdminEventConfig.Music and AdminEventConfig.Music.SoundId then
			add(AdminEventConfig.Music.SoundId)
		end
		if AdminEventConfig.Soundtrack then
			add(AdminEventConfig.Soundtrack.Track1.Id)
			add(AdminEventConfig.Soundtrack.Track2.Id)
		end
		local assets = ReplicatedStorage:FindFirstChild("Assets")
		local assetsSounds = assets and assets:FindFirstChild("Sounds")
		for _, childName in ipairs(AdminEventConfig.PreloadSounds or {}) do
			local sound = assetsSounds and assetsSounds:FindFirstChild(childName)
			if sound and sound:IsA("Sound") then add(sound.SoundId) end
		end
		local failed = {}
		local ok = 0
		local startTime = os.clock()
		pcall(function()
			ContentProvider:PreloadAsync(sounds, function(p, assetFetchStatus)
				if assetFetchStatus == Enum.AssetFetchStatus.Success then
					ok += 1
				else
					table.insert(failed, p)
				end
			end)
		end)
		pcall(function()
			LocalPlayer:SetAttribute("AdminEventAudioPreload", HttpService:JSONEncode({
				sid = sid, n = #sounds, ok = ok, failed = failed,
				secs = math.floor((os.clock() - startTime) * 10) / 10,
			}))
		end)
		for _, sound in ipairs(sounds) do
			sound:Destroy()
		end
	end)
end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local surfaceGui = new("SurfaceGui", {
	Name = "EventBarrierFace",
	Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 14, LightInfluence = 0, Brightness = 1.2,
	AlwaysOnTop = false, ResetOnSpawn = false,

	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Enabled = false,
}, PlayerGui)
local frame = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, surfaceGui)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Vertical, HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0.01, 0), SortOrder = Enum.SortOrder.LayoutOrder,
}, frame)
local textLabel = new("TextLabel", {
	LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.fromScale(0.5, 0.1), Font = FredokaOne, TextScaled = true, Text = "LIVE EVENT BEGINS IN",
	TextColor3 = color,
}, frame)
local textLabel2 = new("TextLabel", {
	LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.fromScale(0.9, 0.5), Font = FredokaOne, TextScaled = true, Text = "00:00",
	TextColor3 = white,
}, frame)
new("UIStroke", { Thickness = 5, Color = color2, Transparency = 0.25 }, textLabel2)
local items = {}
local uiScale = new("UIScale", items, textLabel2)
new("TextLabel", {
	LayoutOrder = 3, BackgroundTransparency = 1, Size = UDim2.fromScale(0.62, 0.075), Font = FredokaOne, TextScaled = true,
	Text = global.BarrierClosed or "", TextColor3 = color,
	TextTransparency = 0.15,
}, frame)
local screenGui = new("ScreenGui", {
	Name = "EventPrepHud", ResetOnSpawn = false, IgnoreGuiInset = false, DisplayOrder = 30,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Enabled = false,
}, PlayerGui)
local canvasGroup = new("CanvasGroup", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 2),
	Size = UDim2.fromOffset(420, 92),
	BackgroundTransparency = 1,
	GroupTransparency = 1,
}, screenGui)
local uiScale2 = new("UIScale", {}, canvasGroup)
local textLabel3 = new("TextLabel", {
	BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 2),
	Size = UDim2.new(1, 0, 0, 22), Font = FredokaOne, TextSize = 19, Text = "LIVE EVENT BEGINS IN", TextColor3 = white,
}, canvasGroup)
new("UIStroke", { Thickness = 2, Color = color2, Transparency = 0.35 }, textLabel3)
local textLabel4 = new("TextLabel", {
	BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 22),
	Size = UDim2.new(1, 0, 0, 64), Font = FredokaOne, TextSize = 58, Text = "00:00", TextColor3 = white,
}, canvasGroup)
new("UIStroke", { Thickness = 3, Color = color2, Transparency = 0.2 }, textLabel4)
local uiScale3 = new("UIScale", {}, textLabel4)

local function fitHud()
	local currentCamera = Workspace.CurrentCamera
	local vector = currentCamera and currentCamera.ViewportSize or Vector2.new(1000, 700)

	uiScale2.Scale = math.clamp(math.min(vector.Y / 720, vector.X / 1100), 0.68, 1.1)
end
fitHud()
Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitHud)

local lastShown = false
local lastRoundedTimeLeft = -1
local v = false
local function setShown(shown: boolean)
	if shown == lastShown then return end
	lastShown = shown
	screenGui.Enabled = true
	TweenService:Create(canvasGroup, TweenInfo.new(0.4, Enum.EasingStyle.Sine), {
		GroupTransparency = if shown then 0 else 1,
	}):Play()
	if not shown then
		task.delay(0.45, function()
			if not lastShown then screenGui.Enabled = false end
		end)
	end
end

local function eventOnScreen(): boolean
	local adminEvent = ReplicatedStorage:GetAttribute("AdminEvent")
	return type(adminEvent) == "string" and adminEvent ~= ""
end

local function pulse(uiScale, scale: number)
	uiScale.Scale = scale
	TweenService:Create(uiScale, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Scale = 1,
	}):Play()
end

local function tick()
	local result = read()
	local eventBarrier = Workspace:FindFirstChild("EventBarrier")
	local face = eventBarrier and eventBarrier:FindFirstChild("Face")
	if not result or result.stage ~= "prep" and result.stage ~= "raid" then
		surfaceGui.Enabled = false
		setShown(false)
		v = false
		return
	end
	if type(result.sid) == "string" then
		preloadAudio(result.sid)
	end
	local now = Workspace:GetServerTimeNow()
	local isRaid = result.stage == "raid"
	local timeLeft = (tonumber(if isRaid then result.startAt else result.deadline) or now) - now
	local flag = not isRaid and timeLeft <= 0
	if face then
		if surfaceGui.Adornee ~= face then surfaceGui.Adornee = face end
		surfaceGui.Enabled = true
	else
		surfaceGui.Enabled = false
	end
	if isRaid then
		textLabel.Text = "THE RAID BEGINS IN"
		textLabel2.Text = if timeLeft > 0 then tostring(math.ceil(timeLeft)) else "NOW"
	elseif flag then
		textLabel.Text = "LIVE EVENT"
		textLabel2.Text = global.BarrierReady or "STARTING SOON"
	else
		textLabel.Text = "LIVE EVENT BEGINS IN"
		textLabel2.Text = clock(timeLeft)
	end
	local roundedTimeLeft = math.ceil(timeLeft)
	if roundedTimeLeft ~= lastRoundedTimeLeft then
		lastRoundedTimeLeft = roundedTimeLeft
		if roundedTimeLeft <= 10 and roundedTimeLeft >= 0 or flag and not v then
			pulse(uiScale, 1.07)
			if lastShown then pulse(uiScale3, 1.08) end
		end
	end
	v = flag
	textLabel3.Text = isRaid and "THE RAID BEGINS IN" or flag and "LIVE EVENT" or "LIVE EVENT BEGINS IN"
	if isRaid then
		textLabel4.Text = if timeLeft > 0 then tostring(math.ceil(timeLeft)) else "NOW"
	else
		textLabel4.Text = flag and "STARTING SOON" or clock(timeLeft)
	end
	textLabel4.TextSize = if flag then 40 else 58

	local v2 = false
	if face then
		local currentCamera = Workspace.CurrentCamera
		local viewportPoint, onScreen = currentCamera:WorldToViewportPoint(face.Position)
		v2 = onScreen and viewportPoint.Z > 0 and (currentCamera.CFrame.Position - face.Position).Magnitude < 75
	end
	setShown(not eventOnScreen() and not v2)
end

task.spawn(function()
	while true do
		local success, result = pcall(tick)
		if not success then warn("[EventPrep]", result) end
		task.wait(0.1)
	end
end)