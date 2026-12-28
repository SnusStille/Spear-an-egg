local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local UIKit = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UIKit"))

local Cinema = {}
Cinema.__index = Cinema

local black = Color3.new(0, 0, 0)
local color = Color3.fromRGB(240, 196, 92)

local function frame(parent, name: string, zIndex: number)
	local frame2 = Instance.new("Frame")
	frame2.Name = name
	frame2.BorderSizePixel = 0
	frame2.BackgroundColor3 = black
	frame2.ZIndex = zIndex
	frame2.Parent = parent
	return frame2
end

local function text(parent, name: string, _, zIndex: number)
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.BackgroundTransparency = 1
	textLabel.Font = UIKit.FONT
	textLabel.TextColor3 = UIKit.WHITE
	textLabel.TextScaled = true
	textLabel.ZIndex = zIndex
	textLabel.TextTransparency = 1
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = UIKit.INK
	uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	uiStroke.Thickness = 2
	uiStroke.Transparency = 1
	uiStroke.Parent = textLabel
	textLabel.Parent = parent
	return textLabel
end

function Cinema.new(cfg)
	local self = setmetatable({}, Cinema)
	self.cfg = cfg
	local adminEventCinema = Instance.new("ScreenGui")
	adminEventCinema.Name = "AdminEventCinema"
	adminEventCinema.ResetOnSpawn = false
	adminEventCinema.IgnoreGuiInset = true
	pcall(function() adminEventCinema.ScreenInsets = Enum.ScreenInsets.None end)
	adminEventCinema.DisplayOrder = 1000
	adminEventCinema.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	self.gui = adminEventCinema
	self.top = frame(adminEventCinema, "BarTop", 5)
	self.bottom = frame(adminEventCinema, "BarBottom", 5)
	self.top.AnchorPoint = Vector2.new(0, 0)
	self.top.Position = UDim2.fromScale(0, 0)
	self.bottom.AnchorPoint = Vector2.new(0, 1)
	self.bottom.Position = UDim2.fromScale(0, 1)

	self.scrim = frame(adminEventCinema, "Scrim", 6)
	self.scrim.AnchorPoint = Vector2.new(0, 1)
	self.scrim.BackgroundTransparency = 1
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.55),
		NumberSequenceKeypoint.new(1, 0.1),
	})
	uiGradient.Parent = self.scrim
	self.scrimOn = {}
	self.fade = frame(adminEventCinema, "Fade", 20)
	self.fade.Size = UDim2.fromScale(1, 1)
	self.fade.BackgroundTransparency = 1

	self.title = text(adminEventCinema, "Title", nil, 8)
	self.title.AnchorPoint = Vector2.new(0.5, 1)
	self.kicker = text(adminEventCinema, "Kicker", nil, 8)
	self.kicker.AnchorPoint = Vector2.new(0.5, 1)
	self.kicker.TextColor3 = color

	self.lt = Instance.new("Frame")
	self.lt.Name = "LowerThird"
	self.lt.BackgroundTransparency = 1
	self.lt.ZIndex = 8
	self.lt.AnchorPoint = Vector2.new(0, 1)
	self.lt.Parent = adminEventCinema
	self.ltName = text(self.lt, "Name", nil, 8)
	self.ltName.TextXAlignment = Enum.TextXAlignment.Left
	self.ltName.Size = UDim2.fromScale(1, 0.58)
	self.ltName.Position = UDim2.fromScale(0, 0)
	self.ltLine = frame(self.lt, "Line", 8)
	self.ltLine.BackgroundColor3 = color
	self.ltLine.BackgroundTransparency = 1
	self.ltLine.Position = UDim2.fromScale(0, 0.62)
	self.ltLine.Size = UDim2.new(0, 0, 0, 2)
	self.ltRole = text(self.lt, "Role", nil, 8)
	self.ltRole.TextXAlignment = Enum.TextXAlignment.Left
	self.ltRole.TextColor3 = color
	self.ltRole.Size = UDim2.fromScale(1, 0.3)
	self.ltRole.Position = UDim2.fromScale(0, 0.7)

	self.credit = text(adminEventCinema, "Credit", nil, 8)
	self.credit.AnchorPoint = Vector2.new(1, 1)
	self.credit.TextXAlignment = Enum.TextXAlignment.Right
	self.barK = 0
	self.barTarget = 0
	adminEventCinema.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	self:_layout()
	self.conn = Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		self:_layout()
	end)
	return self
end

function Cinema:BarFrac(): number
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local ratio = viewportSize.X / math.max(viewportSize.Y, 1)
	local bars = self.cfg.Bars
	return math.clamp((1 - ratio / bars.Target) / 2, bars.Min, bars.Max)
end

function Cinema:VisFrac()
	return 1 - 2 * self:BarFrac()
end

function Cinema:_layout()
	local yScale = self:BarFrac() * self.barK
	self.top.Size = UDim2.fromScale(1, yScale)
	self.bottom.Size = UDim2.fromScale(1, yScale)
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local barFrac = self:BarFrac()
	local product = viewportSize.Y * (1 - 2 * barFrac)

	local yScale2 = 1 - yScale
	local yOffset = math.clamp(product * 0.085, 20, 70)
	self.title.Size = UDim2.new(0.8, 0, 0, yOffset)
	self.title.Position = UDim2.new(0.5, 0, yScale2, -product * 0.075)
	self.kicker.Size = UDim2.new(0.6, 0, 0, math.clamp(yOffset * 0.34, 11, 22))
	self.kicker.Position = UDim2.new(0.5, 0, yScale2, -product * 0.075 - yOffset - 4)

	local yOffset2 = math.clamp(product * 0.11, 34, 86)
	self.lt.Size = UDim2.new(0, math.clamp(viewportSize.X * 0.42, 220, 620), 0, yOffset2)
	self.lt.Position = UDim2.new(0.065, 0, yScale2, -product * 0.07)

	self.scrim.Size = UDim2.new(1, 0, 0, viewportSize.Y * yScale + product * 0.42)
	self.scrim.Position = UDim2.fromScale(0, 1)
	self.credit.Size = UDim2.new(0.4, 0, 0, math.clamp(product * 0.03, 10, 18))

	local function ink(instance, p: number)
		local uiStroke = instance:FindFirstChildOfClass("UIStroke")
		if uiStroke then uiStroke.Thickness = math.max(1.5, p / 9) end
	end
	ink(self.title, yOffset)
	ink(self.kicker, math.clamp(yOffset * 0.32, 10, 22))
	ink(self.ltName, yOffset2 * 0.58)
	ink(self.ltRole, yOffset2 * 0.3)
	ink(self.credit, math.clamp(product * 0.03, 10, 18))
	self.credit.Position = UDim2.new(0.965, 0, yScale2, -product * 0.04)
end

function Cinema:SetBars(barTarget: number, duration: number)
	self.barTarget = barTarget
	if self.barTween then self.barTween:Cancel() end
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = self.barK
	numberValue.Changed:Connect(function(barK)
		self.barK = barK
		self:_layout()
	end)
	self.barTween = TweenService:Create(
		numberValue,
		TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut),
		{ Value = barTarget }
	)
	self.barTween.Completed:Once(function() numberValue:Destroy() end)
	self.barTween:Play()
end

function Cinema:Fade(p: number, duration: number)
	if self.fadeTween then self.fadeTween:Cancel() end
	if duration <= 0 then
		self.fade.BackgroundTransparency = 1 - p
		return
	end
	self.fadeTween = TweenService:Create(
		self.fade,
		TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		{ BackgroundTransparency = 1 - p }
	)
	self.fadeTween:Play()
end

function Cinema:IsBlack(): boolean
	return self.fade.BackgroundTransparency < 0.02
end

local function show(instance, flag: boolean, duration: number)
	local uiStroke = instance:FindFirstChildOfClass("UIStroke")
	TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Sine), {
		TextTransparency = if flag then 0 else 1,
	}):Play()
	if uiStroke then
		TweenService:Create(uiStroke, TweenInfo.new(duration, Enum.EasingStyle.Sine), {
			Transparency = if flag then 0 else 1,
		}):Play()
	end
end

function Cinema:_scrim(key: string, flag: boolean)
	self.scrimOn[key] = flag or nil
	local hasKey = next(self.scrimOn) ~= nil
	TweenService:Create(self.scrim, TweenInfo.new(if hasKey then 0.7 else 0.6, Enum.EasingStyle.Sine), {
		BackgroundTransparency = if hasKey then 0.25 else 1,
	}):Play()
end

function Cinema:Title(flag: boolean, text2: string?, text3: string?)
	if text2 then self.title.Text = text2 end
	if text3 then self.kicker.Text = text3 end
	self:_scrim("title", flag)
	show(self.title, flag, if flag then 0.9 else 0.6)
	show(self.kicker, flag, if flag then 1.1 else 0.5)
end

function Cinema:LowerThird(flag: boolean, text2: string?, text3: string?)
	if text2 then self.ltName.Text = text2 end
	if text3 then self.ltRole.Text = text3 end
	self:_scrim("lt", flag)
	show(self.ltName, flag, if flag then 0.5 else 0.45)
	show(self.ltRole, flag, if flag then 0.8 else 0.4)
	TweenService:Create(
		self.ltLine,
		TweenInfo.new(if flag then 0.7 else 0.4, Enum.EasingStyle.Quart),
		{
			Size = if flag then UDim2.new(0.55, 0, 0, 2) else UDim2.new(0, 0, 0, 2),
			BackgroundTransparency = if flag then 0 else 1,
		}
	):Play()
end

function Cinema:Credit(flag: boolean, text2: string?)
	if text2 then self.credit.Text = text2 end
	show(self.credit, flag, 0.6)
end

function Cinema:Destroy()
	if self.conn then self.conn:Disconnect() end
	if self.gui then self.gui:Destroy() end
	self.gui = nil
end

return Cinema