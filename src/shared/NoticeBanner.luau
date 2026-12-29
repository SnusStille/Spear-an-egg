local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local NoticeBanner = {}

local infos = {
	warn = {
		edge = Color3.fromRGB(255, 84, 84),
		title = Color3.fromRGB(255, 226, 226),
		sound = "TrainThud",
		vol = 0.6,
		speed = 1.25,
		icon = "Warning",
	},
	ok = {
		edge = Color3.fromRGB(120, 240, 80),
		title = Color3.fromRGB(226, 255, 210),
		sound = "TrainLevelUp",
		vol = 0.45,
		speed = 1,
		icon = "Confirm",
	},
	info = {
		edge = Color3.fromRGB(255, 205, 60),
		title = Color3.fromRGB(255, 244, 214),
		sound = "TrainPop",
		vol = 0.4,
		speed = 1,
		icon = "Info",
	},

	income = {
		edge = Color3.fromRGB(120, 240, 80),
		title = Color3.fromRGB(255, 226, 96),
		sound = "TrainPop",
		vol = 0.4,
		speed = 1,
		icon = "Cash",
	},
}

local currentNoticeBanner
local frame, guiObject, state, uiStroke, uiScale
local count = 0
local v = 1
local lastWidth = 0

local currentKindIcon
local xOffset = 0

local list = {}
local tweens = {}
local function passThrough(state)
	state.Active = false
	pcall(function() state.Interactable = false end)
end
local Icons = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("HudAssets")).Icons

local function build()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local noticeBanner = Instance.new("ScreenGui")

	local currentCamera = workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.zero
	local v2 = UserInputService.TouchEnabled
		and not UserInputService.MouseEnabled
		and vector.X > 24
		and math.min(vector.X, vector.Y) < 600
	lastWidth = vector.X
	v = math.min(if v2 then 0.78 else 1, math.max(0.4, (vector.X - 24) / 470))
	local function px(x: number): number
		return math.round(x * v)
	end
	noticeBanner.Name = "NoticeBanner"
	noticeBanner.ResetOnSpawn = false
	noticeBanner.IgnoreGuiInset = true
	noticeBanner.DisplayOrder = 70
	frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, 86)
	frame.Size = UDim2.fromOffset(px(470), px(92))
	frame.BackgroundColor3 = Color3.fromRGB(24, 22, 38)
	frame.BackgroundTransparency = 0.08
	frame.Visible = false
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, px(18))
	uiCorner.Parent = frame
	uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = v * 3.5
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = frame
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(170, 170, 190))
	uiGradient.Parent = frame
	uiScale = Instance.new("UIScale")
	uiScale.Parent = frame
	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingLeft = UDim.new(0, px(18))
	uiPadding.PaddingRight = UDim.new(0, px(18))
	uiPadding.PaddingTop = UDim.new(0, px(10))
	uiPadding.PaddingBottom = UDim.new(0, px(10))
	uiPadding.Parent = frame
	local function text(yScale: number, yScale2: number, p: number)
		local textLabel = Instance.new("TextLabel")
		textLabel.BackgroundTransparency = 1
		textLabel.Font = Enum.Font.FredokaOne
		textLabel.TextScaled = true
		textLabel.Position = UDim2.fromScale(0, yScale)
		textLabel.Size = UDim2.fromScale(1, yScale2)
		textLabel.TextColor3 = Color3.new(1, 1, 1)
		local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
		uiTextSizeConstraint.MaxTextSize = px(p)
		uiTextSizeConstraint.Parent = textLabel
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Thickness = v * 2.4
		uiStroke.Color = Color3.fromRGB(12, 10, 20)
		uiStroke.Parent = textLabel
		textLabel.Parent = frame
		return textLabel
	end
	guiObject = text(0, 0.6, 34)
	state = text(0.6, 0.4, 20)
	state.TextColor3 = Color3.fromRGB(225, 228, 240)
	state.RichText = true
	if type(Icons.Info) == "string" and Icons.Info ~= "" then
		local kindIcon = Instance.new("ImageLabel")
		kindIcon.Name = "KindIcon"
		kindIcon.BackgroundTransparency = 1
		kindIcon.ScaleType = Enum.ScaleType.Fit
		kindIcon.AnchorPoint = Vector2.new(0, 0.5)
		kindIcon.Position = UDim2.new(0, px(-6), 0.5, 0)
		kindIcon.Size = UDim2.fromOffset(px(56), px(56))
		kindIcon.ZIndex = 3
		kindIcon.Parent = frame
		currentKindIcon = kindIcon
		xOffset = px(60)
	end
	guiObject.Position = UDim2.new(0, xOffset, 0, 0)
	state.Position = UDim2.new(0, xOffset, 0.6, 0)
	state.Size = UDim2.new(1, -xOffset, 0.4, 0)
	frame.Parent = noticeBanner
	passThrough(frame)
	passThrough(guiObject)
	passThrough(state)
	if currentKindIcon then
		passThrough(currentKindIcon)
	end
	list = {
		{ frame, "BackgroundTransparency", 0.08 },
		{ uiStroke, "Transparency", 0 },
		{ guiObject, "TextTransparency", 0 },
		{ state, "TextTransparency", 0 },
	}
	for _, instance in ipairs({ guiObject, state }) do
		local uiStroke2 = instance:FindFirstChildOfClass("UIStroke")
		if uiStroke2 then
			table.insert(list, { uiStroke2, "Transparency", uiStroke2.Transparency })
		end
	end
	if currentKindIcon then
		table.insert(list, { currentKindIcon, "ImageTransparency", currentKindIcon.ImageTransparency })
	end
	noticeBanner.Parent = playerGui
	currentNoticeBanner = noticeBanner
end

local function sfx(childName: string, volume: number, playbackSpeed: number)
	local sound = ReplicatedStorage:FindFirstChild("Assets")
		and ReplicatedStorage.Assets:FindFirstChild("Sounds")
		and ReplicatedStorage.Assets.Sounds:FindFirstChild(childName)
	if not sound then return end
	local soundClone = sound:Clone()
	soundClone.Volume = volume
	soundClone.PlaybackSpeed = playbackSpeed
	soundClone.Parent = SoundService
	soundClone:Play()
	task.delay(4, function() soundClone:Destroy() end)
end

function NoticeBanner.Show(text: string, text2: string?, value: string?, value2: number?, flag: boolean?)
	local camera = workspace.CurrentCamera
	if currentNoticeBanner and camera and camera.ViewportSize.X ~= lastWidth then
		currentNoticeBanner:Destroy()
		currentNoticeBanner = nil
	end
	if not currentNoticeBanner or not currentNoticeBanner.Parent then build() end
	local reduced = game:GetService("GuiService").ReducedMotionEnabled
	local info = infos[value or "info"] or infos.info
	count += 1
	local thisCount = count

	for _, tween in ipairs(tweens) do
		tween:Cancel()
	end
	table.clear(tweens)
	for _, item in ipairs(list) do
		item[1][item[2]] = item[3]
	end
	guiObject.Text = text
	guiObject.TextColor3 = info.title
	state.Text = text2 or ""
	state.Visible = text2 ~= nil and text2 ~= ""
	local textWrapped = state.Visible and #string.gsub(text2, "<[^>]->", "") > 62
	if textWrapped then
		guiObject.Size = UDim2.new(1, -xOffset, 0.42, 0)
	elseif state.Visible then
		guiObject.Size = UDim2.new(1, -xOffset, 0.6, 0)
	else
		guiObject.Size = UDim2.new(1, -xOffset, 1, 0)
	end
	state.TextWrapped = textWrapped
	state.Position = UDim2.new(0, xOffset, if textWrapped then 0.44 else 0.6, 0)
	state.Size = UDim2.new(1, -xOffset, if textWrapped then 0.56 else 0.4, 0)
	if currentKindIcon then
		currentKindIcon.Image = Icons[info.icon] or ""
		currentKindIcon.Rotation = if reduced then 0 else -18
		TweenService:Create(currentKindIcon, TweenInfo.new(0.45, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
			Rotation = 0,
		}):Play()
	end
	frame.Size = UDim2.fromOffset(
		math.round(v * 470),
		math.round((textWrapped and 118 or state.Visible and 92 or 64) * v)
	)
	uiStroke.Color = info.edge
	frame.Visible = true
	uiScale.Scale = if reduced then 1 else 0.86
	frame.BackgroundTransparency = 0.08
	TweenService:Create(uiScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1,
	}):Play()
	if not flag then
		if info == infos.warn then
			pcall(function()
				require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UIFeedback")).Error()
			end)
		else
			sfx(info.sound, info.vol, info.speed)
		end
	end
	local duration = value2 or 2.6
	if not value2 and (value == "ok" or value == "income") and not textWrapped then duration = 2 end
	task.delay(duration, function()
		if count ~= thisCount then return end
		local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local tween = TweenService:Create(uiScale, tweenInfo, { Scale = if reduced then 1 else 0.85 })
		table.insert(tweens, tween)
		for _, item in ipairs(list) do
			local tween2 = TweenService:Create(item[1], tweenInfo, { [item[2]] = 1 })
			table.insert(tweens, tween2)
			tween2:Play()
		end
		tween:Play()
		tween.Completed:Wait()
		if count == thisCount then
			frame.Visible = false
			for _, item in ipairs(list) do
				item[1][item[2]] = item[3]
			end
		end
	end)
end

return NoticeBanner