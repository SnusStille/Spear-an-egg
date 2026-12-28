local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TextService = game:GetService("TextService")
local NumberFormat = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("NumberFormat"))
local FredokaOne = Enum.Font.FredokaOne
local color = Color3.fromRGB(18, 18, 22)
local white = Color3.new(1, 1, 1)
local function seg(t, p, life): number
	return math.clamp((t - p) / (life - p), 0, 1)
end
local function smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function outc(value: number): number
	return 1 - (1 - math.clamp(value, 0, 1)) ^ 3
end
local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end

local HuntUI = {}
HuntUI.__index = HuntUI

local Word = {}
Word.__index = Word
HuntUI.Word = Word
function Word.new(folder, data)
	local self = setmetatable({ o = data, t = 0, scale = 1, alpha = 1 }, Word)
	local part = new("Part", {
		Name = "Word",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Transparency = 1,
		Size = Vector3.new(4, 1, 0.05),
	}, folder)
	local surfaceGui = new("SurfaceGui", {
		Face = Enum.NormalId.Front,
		SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
		CanvasSize = Vector2.new(2000, 500),
		LightInfluence = 0,
		Brightness = data.bright or 1.25,
		MaxDistance = 3000,
	}, part)
	local frame = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(400, 100),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
	}, surfaceGui)
	new("UIScale", { Scale = 5 }, frame)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1, Font = FredokaOne, Text = data.text, TextColor3 = white, TextSize = 60, Size = UDim2.fromScale(
			1,
			if data.small then data.split or 0.76 else 1
		),
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1),
	}, frame)
	local fontSize = if data.small then (if data.split then data.split * 100 + 2 else 78) else 100
	local x = TextService:GetTextSize(data.text, fontSize, FredokaOne, Vector2.new(5000, 5000)).X
	textLabel.TextSize = fontSize * math.min(1, 380 / math.max(1, x))

	local st = new("UIStroke", { Color = color, Thickness = 4, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, data.color:Lerp(white, 0.8)),
			ColorSequenceKeypoint.new(0.5, data.color:Lerp(white, 0.12)),
			ColorSequenceKeypoint.new(1, data.color:Lerp(color, 0.12)),
		}),
	}, textLabel)
	self.sh = textLabel:Clone()
	self.sh.ZIndex, self.sh.Position, self.sh.TextColor3 = textLabel.ZIndex - 1, textLabel.Position + UDim2.fromOffset(0, 3), color
	for _, uiGradient in ipairs(self.sh:GetChildren()) do
		if uiGradient:IsA("UIGradient") then uiGradient:Destroy() end
	end
	self.sh.Parent = frame
	self.p = part
	self.l = textLabel
	self.st = st
	if data.small then
		self.s = new("TextLabel", {
			BackgroundTransparency = 1,
			Font = FredokaOne,
			Text = data.small,
			TextColor3 = white,
			TextSize = data.smallSize or 19,
			Size = UDim2.fromScale(1, (data.smallSize or 19) / 86),
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.04),
		}, frame)
		self.ss = new("UIStroke", { Color = color, Thickness = 2.4, LineJoinMode = Enum.LineJoinMode.Round }, self.s)
	end
	self:step(0)
	return self
end
function Word:step(dt: number): boolean
	self.t += dt
	local o = self.o
	local currentCamera = Workspace.CurrentCamera
	local viewportSize = currentCamera.ViewportSize
	local ratio = viewportSize.X / math.max(1, viewportSize.Y)
	local depth = o.depth()
	local product = 2 * depth * math.tan(math.rad(currentCamera.FieldOfView) / 2)
	local y = math.min(product * o.h, product * ratio * (o.wmax or 0.92) / 4) * self.scale
	self.p.Size = Vector3.new(y * 4, y, 0.05)
	self.p.CFrame = currentCamera.CFrame
		* CFrame.new((o.x - 0.5) * product * ratio, (0.5 - o.y) * product, -depth)
		* CFrame.Angles(0, math.pi + math.rad(o.tilt or 0), 0)
		* CFrame.Angles(0, 0, math.rad(o.roll or 0))
	local remaining = 1 - self.alpha
	local l, st = self.l, self.st
	l.TextTransparency = remaining
	st.Transparency = remaining
	local sh, uiStroke = self.sh, self.sh.UIStroke
	sh.TextTransparency = remaining
	uiStroke.Transparency = remaining
	if self.s then
		local s, ss = self.s, self.ss
		s.TextTransparency = remaining
		ss.Transparency = remaining
	end
	if o.life then
		local t = self.t
		if t < 0.1 then
			self.scale = 1.9 - 0.98 * outc(t / 0.1)
		else
			self.scale = 0.92 + 0.08 * smooth(seg(t, 0.1, 0.2)) + 0.05 * seg(t, 0.2, o.life)
		end
		self.alpha = seg(t, 0, 0.04) * (1 - seg(t, o.life - 0.14, o.life))
		if t >= o.life then
			self:destroy()
			return false
		end
	end
	return true
end
function Word:destroy()
	if self.p then
		self.p:Destroy()
		self.p = nil
	end
end

local HudStyle = require(ReplicatedStorage.Shared:WaitForChild("HudStyle"))
HuntUI.HS = HudStyle
function HuntUI.ramp(color: Color3)
	return { color:Lerp(white, 0.72), color:Lerp(white, 0.08) }
end

function HuntUI.mutationRamp(key: string)
	local success, result = pcall(function()
		return require(ReplicatedStorage.Shared.AwakeningConfig).Visuals[key]
	end)
	local colors = success and result and result.Colors
	if type(colors) ~= "table" or #colors < 2 then return nil end
	return { colors[1], colors[2] }
end

function HuntUI.new(show)
	local self = setmetatable({}, HuntUI)
	self.show = show
	self.ui = show.ctx.uiScale
	self.words = {}
	return self
end

function HuntUI:luck(name: string, luck: number, color: Color3, h: number, life: number, y: number?, value: number?)
	local actor = self.show.ctx.actor
	table.insert(self.words, Word.new(self.show.ctx.folder, {
		text = "x" .. NumberFormat.Abbreviate(luck), small = string.upper(name) .. " LUCK", color = color, x = 0.5, y = y
			or 0.36,
		h = h, tilt = -9, roll = 4, life = life,
		depth = function()
			return (actor.cf.UpperTorso.Position - Workspace.CurrentCamera.CFrame.Position).Magnitude + (value or 14)
		end,
	}))
end
function HuntUI:smash(data)
	self:luck(data.world.name, data.world.luck, data.world.color, 0.44 + 0.06 * data.k, 0.72 + (data.stop or 0.1))
end
function HuntUI:arrive()
	self:skip()
end
function HuntUI:catch()
	local ctx = self.show.ctx
	self:luck(ctx.dest.name, ctx.data.WorldLuck, Color3.fromRGB(255, 206, 96), 0.66, 1.15, 0.4, 24)
end

function HuntUI:phase(p)
	if p.name == "aim" then
		self:_aim()
		return
	end
	if self.pick then
		self.pick:Destroy()
		self.pick = nil
	end
end
function HuntUI:_aim()
	local ui = self.ui

	local bar = self.show.scope and self.show.scope.bar
	local hasTutorial = self.show.ctx.data.Tutorial ~= nil
	local sum = (if bar then bar.Size.Y.Offset - bar.Position.Y.Offset + 4 else 44 * ui)
		+ (if hasTutorial then 56 * ui else 0)
	local pick = new("Frame", {
		Name = "Pick",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -sum),
		Size = UDim2.fromOffset(600 * ui, 70 * ui),
		ZIndex = 20,
	}, self.show.ctx.gui)
	if not hasTutorial then
		HudStyle.Text(pick, {
			text = "PICK YOUR EGG",
			size = 44 * ui,
			ramp = HudStyle.Ramps.White,
			position = UDim2.new(),
			sizeU = UDim2.new(1, 0, 0, 48 * ui),
			z = 21,
		})
	end
	local line = new("Frame", {
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 62 * ui),
		Size = UDim2.fromOffset(260 * ui, 5 * ui),
		ZIndex = 21,
	}, pick)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, line)
	new("UIStroke", { Color = color, Thickness = 2.5 * ui }, line)
	local pop = new("UIScale", { Scale = 0.6 }, pick)
	self.pick = pick
	self.line = line
	self.pop = pop
	self.pickT = 0
end
function HuntUI:skip()
	for _, word in ipairs(self.words) do
		word:destroy()
	end
	self.words = {}
end
function HuntUI:step(dt: number)
	for i = #self.words, 1, -1 do
		if not self.words[i]:step(dt) then table.remove(self.words, i) end
	end
	local scope = self.show.scope
	if self.pick and scope then
		self.pickT += dt
		local pickT = self.pickT
		self.pop.Scale = ((math.min(1, pickT / 0.28) - 1) ^ 3 * 2.7 + 1 + (math.min(1, pickT / 0.28) - 1) ^ 2 * 1.7)
			* 0.4
			+ 0.6
		local remaining = 1 - math.clamp((scope.elapsed or 0) / math.max(0.1, scope.window or 1), 0, 1)
		self.line.Size = UDim2.fromOffset(260 * self.ui * remaining, 5 * self.ui)
		self.line.BackgroundColor3 = if remaining < 0.28 then Color3.fromRGB(255, 120, 90) else white
	end
end
function HuntUI:destroy()
	for _, word in ipairs(self.words) do
		word:destroy()
	end
	if self.pick then self.pick:Destroy() end
end
return HuntUI