local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local HudStyle = require(Shared:WaitForChild("HudStyle"))
local UIKit = require(Shared:WaitForChild("UIKit"))
local GiantEggConfig = require(Shared:WaitForChild("GiantEggConfig"))
local Players = game:GetService("Players")
local color = Color3.fromRGB(18, 18, 22)
local white = Color3.new(1, 1, 1)
local function rgb(red, green, blue): Color3
	return Color3.fromRGB(red, green, blue)
end
local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end
local function tween(uiScale, duration, goal, p, p2)
	local uiScaleTween = TweenService:Create(
		uiScale,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	uiScaleTween:Play()
	return uiScaleTween
end
local function comma(total)
	local v = tostring(math.floor(total + 0.5))

	while true do
		local count
		v, count = v:gsub("^(%d+)(%d%d%d)", "%1,%2")
		if count == 0 then return v end
	end
end
local function clock(left): string
	left = math.max(0, math.ceil(left))
	return string.format("%d:%02d", left // 60, left % 60)
end
local function round(parent, offset)
	return new(
		"UICorner",
		{ CornerRadius = if type(offset) == "number" then UDim.new(0, offset) else UDim.new(1, 0) },
		parent
	)
end
local function edge(parent, thickness, color2)
	return new(
		"UIStroke",
		{ Color = color2 or color, Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		parent
	)
end
local function bar(parent, guiObject, p, p2, offset)
	guiObject.BackgroundColor3, guiObject.BorderSizePixel = rgb(30, 30, 40), 0
	local frame = new("Frame", guiObject, parent)
	round(frame, offset)
	local frame2 = new("Frame", {
		Name = "Ghost",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = rgb(255, 240, 205),
		BorderSizePixel = 0,
		ZIndex = guiObject.ZIndex or 1,
	}, frame)
	round(frame2, offset)
	local frame3 = new("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = (guiObject.ZIndex or 1) + 1,
	}, frame)
	round(frame3, offset)
	local uiGradient = new("UIGradient", { Rotation = 90, Color = ColorSequence.new(p, p2) }, frame3)
	return frame, frame3, frame2, uiGradient
end
local Hud = {}
Hud.__index = Hud

local dict = {}
function Hud.Paint(frame, drop)
	frame.BackgroundColor3 = white
	local g = new("UIGradient", {
		Name = "Drop",
		Color = GiantEggConfig.Colors(drop),
		Rotation = if drop.top then 0 else 90,
	}, frame)
	local index = table.find(GiantEggConfig.Drops, drop) or 1
	if index >= 3 then
		local frame2
		if index == 3 then
			frame2 = new("Frame", {
				Name = "Glint",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = white,
				BorderSizePixel = 0,
				ZIndex = frame.ZIndex,
			}, frame)
			local uiCorner = frame:FindFirstChildOfClass("UICorner")
			if uiCorner then uiCorner:Clone().Parent = frame2 end
			new("UIGradient", {
				Rotation = 20,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.4, 1),
					NumberSequenceKeypoint.new(0.5, 0.35),
					NumberSequenceKeypoint.new(0.6, 1),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}, frame2)
		end
		dict[frame] = { g = g, s = frame2 and frame2:FindFirstChildOfClass("UIGradient"), top = drop.top ~= nil }
	end
	return g
end
game:GetService("RunService").RenderStepped:Connect(function()
	if next(dict) == nil then return end
	local now = os.clock()
	for instance, v in pairs(dict) do
		if not instance:IsDescendantOf(game) then
			dict[instance] = nil
		elseif v.top then
			local g = GiantEggConfig.Drops[4].g
			local colorSequenceKeypoints = {}
			for i = 0, 8 do
				local product = (i / 8 + now * 0.28) % 1 * (#g - 1)
				local rounded = math.floor(product)
				colorSequenceKeypoints[i + 1] = ColorSequenceKeypoint.new(
					i / 8,
					g[rounded + 1]:Lerp(g[math.min(#g, rounded + 2)], product - rounded)
				)
			end
			v.g.Color = ColorSequence.new(colorSequenceKeypoints)
		else
			v.s.Offset = Vector2.new(now * 0.55 % 1.9 * 1.6 - 1.4, 0)
		end
	end
end)
function Hud.new(gui, image: string, cb)
	local self = setmetatable({
		gui = gui,
		share = 1,
		ghost = 1,
		combo = 0,
		total = 0,
		comboAt = -9,
		pulse = 0,
		out = 1,
		cb = cb,
	}, Hud)

	local pill = new("Frame", {
		Name = "Pill",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 320, 1, -176),
		Size = UDim2.fromOffset(262, 82),
		BackgroundColor3 = rgb(26, 27, 36),
		BackgroundTransparency = 0.14,
		BorderSizePixel = 0,
		Visible = false,
	}, gui)
	round(pill, 14)
	self.pillEdge = edge(pill, 2.5)
	self.pill = pill
	self.pillS = new("UIScale", {}, pill)
	self.icon = new("ImageLabel", {
		Name = "Egg",
		BackgroundTransparency = 1,
		Image = image,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(31, 30),
		Size = UDim2.fromOffset(50, 50),
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 3,
	}, pill)
	UIKit.Label(pill, "GIANT EGG", 17, {
		Name = "Title",
		Position = UDim2.fromOffset(60, 7),
		Size = UDim2.fromOffset(110, 20),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
		TextColor3 = rgb(255, 222, 110),
	})
	self.pillT = UIKit.Label(pill, "", 19, {
		Name = "Line",
		Position = UDim2.fromOffset(60, 28),
		Size = UDim2.fromOffset(116, 22),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
	})
	self.join = UIKit.Button(pill, {
		name = "Join",
		size = UDim2.fromOffset(74, 40),
		position = UDim2.new(1, -9, 0, 28),
		anchor = Vector2.new(1, 0.5),
		colors = UIKit.C.Green,
		text = "JOIN",
		textSize = 20,
		z = 4,
		onClick = cb.join,
	})
	local textButton = new("TextButton", {
		Name = "X",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.fromOffset(40, 40),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 7,
	}, pill)
	local frame = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = rgb(74, 76, 92),
		BorderSizePixel = 0,
		ZIndex = 7,
	}, textButton)
	round(frame)
	edge(frame, 2)
	UIKit.Label(frame, "x", 17, { Size = UDim2.new(1, 0, 1, -3), ZIndex = 8 })
	textButton.Activated:Connect(cb.close)

	for i, drop in ipairs(GiantEggConfig.Drops) do
		local frame2 = new("Frame", {
			Name = drop.id,
			Position = UDim2.new((i - 1) * 0.25, if i == 1 then 8 else 5, 0, 57),
			Size = UDim2.new(0.25, if i == 1 or i == 4 then -11 else -8, 0, 18),
			BackgroundColor3 = drop.c,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, pill)
		round(frame2)
		edge(frame2, 1.6)
		Hud.Paint(frame2, drop)
		UIKit.Label(frame2, GiantEggConfig.Percent(drop), 15, { Size = UDim2.fromScale(1, 1), ZIndex = 4 })
	end
	local tip = new("Frame", {
		Name = "Drops",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 0, 0, -10),
		Size = UDim2.fromOffset(292, 196),
		BackgroundColor3 = rgb(26, 27, 36),
		BackgroundTransparency = 0.06,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 8,
	}, pill)
	round(tip, 12)
	edge(tip, 2.5)
	for i, drop in ipairs(GiantEggConfig.Drops) do
		local yOffset = 8 + (i - 1) * 28
		local frame2 = new("Frame", {
			Position = UDim2.fromOffset(9, yOffset + 1),
			Size = UDim2.fromOffset(52, 22),
			BackgroundColor3 = drop.c,
			BorderSizePixel = 0,
			ZIndex = 9,
		}, tip)
		round(frame2)
		edge(frame2, 1.6)
		Hud.Paint(frame2, drop)
		UIKit.Label(frame2, GiantEggConfig.Percent(drop), 16, { Size = UDim2.fromScale(1, 1), ZIndex = 10 })
		UIKit.Label(tip, drop.what, 16, {
			Position = UDim2.fromOffset(70, yOffset),
			Size = UDim2.new(1, -74, 0, 24),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 9,
			TextColor3 = drop.c:Lerp(white, 0.6),
		})
	end
	local guiObject = UIKit.Label(tip, "", 14, {
		Position = UDim2.fromOffset(9, 121),
		Size = UDim2.new(1, -18, 0, 70),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 9,
		TextColor3 = rgb(255, 222, 110),
	})
	local textButton2 = new("TextButton", {
		Name = "Info",
		BackgroundTransparency = 1,
		Text = "",
		Size = UDim2.new(1, -92, 1, 0),
		ZIndex = 5,
	}, pill)
	textButton2:SetAttribute("NoUIFeedback", true)
	self.tip = tip
	textButton2.Activated:Connect(function()
		tip.Visible = not tip.Visible
		local wins = tonumber(Players.LocalPlayer:GetAttribute("GiantEggsBroken")) or 0
		local giantEggGoldIn = tonumber(Players.LocalPlayer:GetAttribute("GiantEggGoldIn")) or GiantEggConfig.GoldEvery
		guiObject.Text = "Hit the egg and stay close. Rewards from your best biome. "
			.. (
				giantEggGoldIn <= 1 and "Next rescue guarantees Gold or better!"
				or "Gold or better within " .. giantEggGoldIn .. " rescues."
			)
		if wins < 8 then
			guiObject.Text ..= if wins < 3 then " Cinder Kite " .. wins .. "/3" else " Aurora Fawn " .. wins .. "/8"
		end
	end)

	local top = new("Frame", {
		Name = "Top",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 4),
		Size = UDim2.fromOffset(330, 60),
		BackgroundTransparency = 1,
		Visible = false,
	}, gui)
	self.top = top
	self.topS = new("UIScale", {}, top)
	self.back, self.fillF, self.ghostF, self.fillG = bar(
		top,
		{ Name = "Bar", Size = UDim2.new(1, 0, 0, 22), ZIndex = 2 },
		rgb(255, 120, 110),
		rgb(222, 36, 60),
		8
	)
	edge(self.back, 3)
	self.hp = UIKit.Label(self.back, "", 17, { Size = UDim2.fromScale(1, 1), ZIndex = 5 })
	self.time = UIKit.Label(self.back, "", 16, {
		Size = UDim2.new(1, -9, 1, 0),
		ZIndex = 5,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	self.men = UIKit.Label(self.back, "", 15, {
		Position = UDim2.fromOffset(9, 0),
		Size = UDim2.new(1, -9, 1, 0),
		ZIndex = 5,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	self.rushBack, self.rush, self.rushGhost = bar(top, {
		Name = "Rush",
		Position = UDim2.fromOffset(52, 32),
		Size = UDim2.new(1, -136, 0, 11),
		ZIndex = 2,
	}, rgb(255, 236, 110), rgb(255, 150, 24), 5)
	self.rushGhost.Visible = false
	edge(self.rushBack, 2.5)
	self.rushL = UIKit.Label(top, "RUSH", 15, {
		Position = UDim2.fromOffset(2, 28),
		Size = UDim2.fromOffset(48, 18),
		ZIndex = 4,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = rgb(255, 214, 90),
	})
	self.leave = UIKit.Button(top, {
		name = "Leave",
		size = UDim2.fromOffset(72, 30),
		position = UDim2.new(1, 0, 0, 27),
		anchor = Vector2.new(1, 0),
		colors = UIKit.C.Grey,
		text = "LEAVE",
		textSize = 15,
		z = 6,
		onClick = cb.leave,
	})

	self.warn = UIKit.Label(top, "BREAK IT BEFORE THE TIME RUNS OUT!", 16, {
		Name = "Warn",
		Position = UDim2.fromOffset(0, 62),
		Size = UDim2.new(1, 0, 0, 20),
		ZIndex = 4,
		TextColor3 = rgb(255, 222, 110),
		Visible = false,
	})

	local comboF = new("Frame", {
		Name = "Combo",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0.5, 210, 0.36, 0),
		Size = UDim2.fromOffset(300, 84),
		BackgroundTransparency = 1,
		Visible = false,
	}, gui)
	self.comboF = comboF
	self.comboS = new("UIScale", {}, comboF)
	self.comboN = HudStyle.Text(comboF, {
		text = "",
		size = 21,
		ramp = HudStyle.Ramps.White,
		sizeU = UDim2.new(1, 0, 0, 24),
		align = Enum.TextXAlignment.Left,
		z = 3,
	})
	self.comboT = HudStyle.Text(comboF, {
		text = "",
		size = 38,
		ramp = HudStyle.Ramps.Gold,
		sizeU = UDim2.new(1, 0, 0, 42),
		position = UDim2.fromOffset(0, 22),
		align = Enum.TextXAlignment.Left,
		z = 3,
	})

	local stab = new("TextButton", {
		Name = "Stab",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -122, 1, -34),
		Size = UDim2.fromOffset(92, 92),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 5,
	}, gui)
	round(stab)
	edge(stab, 3.5)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 196, 80), rgb(242, 96, 30)) }, stab)
	UIKit.Label(stab, "STAB", 25, { Size = UDim2.fromScale(1, 1), ZIndex = 6 })
	local uiScale = new("UIScale", {}, stab)
	stab:SetAttribute("NoUIFeedback", true)
	self.stab = stab
	stab.InputBegan:Connect(function(input)
		if
			input.UserInputType ~= Enum.UserInputType.Touch
			and input.UserInputType ~= Enum.UserInputType.MouseButton1
		then
			return
		end
		tween(uiScale, 0.05, { Scale = 0.9 })
		cb.stab(true)
		local changedConnection
		changedConnection = input.Changed:Connect(function()
			if
				input.UserInputState == Enum.UserInputState.End
				or input.UserInputState == Enum.UserInputState.Cancel
			then
				changedConnection:Disconnect()
				cb.stab(false)
				tween(uiScale, 0.1, { Scale = 1 })
			end
		end)
	end)
	return self
end

function Hud:Sign(adornee, p: string?, _: Color3?)
	if self.sign then
		self.sign:Destroy()
		self.sign = nil
	end
	if not adornee then return end
	local sign = new("BillboardGui", {
		Name = "GiantEggSign",
		Adornee = adornee,
		Size = UDim2.fromScale(17, 3.4),
		StudsOffset = Vector3.new(0, 4.5, 0),
		LightInfluence = 0,
		MaxDistance = 420,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, self.gui.Parent)
	local instance = UIKit.Label(sign, p, 30, { Size = UDim2.fromScale(1, 0.5), TextScaled = true, ZIndex = 2 })
	local uiStroke = instance:FindFirstChildOfClass("UIStroke")
	if uiStroke then uiStroke.Thickness = 2.4 end
	new("UITextSizeConstraint", { MaxTextSize = 40 }, instance)
	local frame, signF = bar(
		sign,
		{ Position = UDim2.fromScale(0.08, 0.56), Size = UDim2.fromScale(0.84, 0.3) },
		rgb(255, 120, 110),
		rgb(222, 36, 60),
		6
	)
	edge(frame, 2)
	self.sign = sign
	self.signF = signF
end
function Hud:Hit(amount: number, flag: boolean)
	self.pulse = if flag then 1 else math.max(self.pulse, 0.45)
	if os.clock() - self.comboAt > 2.4 then self.combo, self.total = 0, 0 end
	self.combo += 1
	self.total += amount
	self.comboAt = os.clock()
	self.comboPop = if flag then 1.35 else 1.14
	self.comboN.Text = self.combo .. (self.combo == 1 and " HIT" or " HITS")
	self.comboT.Text = comma(self.total)
end
local function onPhone()
	if game:GetService("RunService"):IsStudio() and Players.LocalPlayer:GetAttribute("DebugTouchLayout") == true then
		return true
	end
	return UserInputService.TouchEnabled and not UserInputService.MouseEnabled
end

function Hud:Beside(_: number)
	if os.clock() - (self.sideAt or 0) < 0.25 then return self.side end
	self.sideAt = os.clock()
	local liveEventHUD = self.gui.Parent:FindFirstChild("LiveEventHUD")
	local bottomRightStack = liveEventHUD and liveEventHUD:FindFirstChild("BottomRightStack")
	local eventIcons = bottomRightStack and bottomRightStack:FindFirstChild("EventIcons")
	local minX = math.huge
	if eventIcons then
		for _, guiObject in ipairs(eventIcons:GetChildren()) do
			if guiObject:IsA("GuiObject") and guiObject.Visible then
				minX = math.min(minX, guiObject.AbsolutePosition.X)
			end
		end
	end
	local x = self.gui.AbsoluteSize.X
	self.side = if minX < math.huge then math.clamp(x - (minX - self.gui.AbsolutePosition.X) + 6, 20, x * 0.5) else 20
	return self.side
end

function Hud:Taken(): number
	local parent = self.gui.Parent
	local maxY = 0
	local function look(guiObject)
		if guiObject and guiObject:IsA("GuiObject") and guiObject.Visible then
			maxY = math.max(maxY, guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y - self.gui.AbsolutePosition.Y)
		end
	end
	local adminDialogueGui = parent:FindFirstChild("AdminDialogueGui")
	if adminDialogueGui and adminDialogueGui.Enabled then
		for _, child in ipairs(adminDialogueGui:GetChildren()) do
			look(child)
		end
	end
	local liveEventHUD = parent:FindFirstChild("LiveEventHUD")
	local topText = liveEventHUD and liveEventHUD.Enabled and liveEventHUD:FindFirstChild("TopText")
	if topText then
		for _, label in ipairs(topText:GetChildren()) do
			if label:IsA("TextLabel") and label.TextTransparency < 0.9 then
				look(label)
			end
		end
	end
	return math.min(maxY, 230)
end

function Hud:Update(p: number, data)
	local viewportSize = workspace.CurrentCamera.ViewportSize
	local scale = math.clamp(math.min(viewportSize.X / 1000, viewportSize.Y / 640), 0.72, 1.1)

	self.out += ((data.pill and 0 or 1) - self.out) * math.min(1, p * 11)
	local visible = self.out < 0.98
	self.pill.Visible = visible
	if not data.pill then self.tip.Visible = false end
	if visible then
		self.pillS.Scale = scale
		local result = onPhone()
		local tip, tip2 = self.tip, self.tip
		local vector2 = Vector2.new(1, if result then 0 else 1)
		local udim = if result then UDim2.new(1, 0, 1, 10) else UDim2.new(1, 0, 0, -10)
		tip.AnchorPoint = vector2
		tip2.Position = udim

		self.lift = (self.lift or 0)
			+ (
				(if game:GetService("Players").LocalPlayer:GetAttribute("IsTraining") == true then viewportSize.Y * 0.095 else 0)
				- (self.lift or 0)
			)
				* math.min(1, p * 11)
		self.pill.Position = if result
			then UDim2.new(1, -10 + 480 * self.out, 0, 30)
			else UDim2.new(1, -self:Beside(scale) + 480 * self.out, 1, -14 - self.lift)
		if self.pillT.Text ~= data.line then self.pillT.Text = data.line end
		self.pillT.TextColor3 = if data.urgent then rgb(255, 128, 96) else white
		self.pillEdge.Color = if data.joined then rgb(120, 236, 90) else color
		if self.wasJoined ~= data.joined then
			self.wasJoined = data.joined
			self.join.setText(data.joined and "READY" or "JOIN")
			self.join.setColors(if data.joined then UIKit.C.Grey else UIKit.C.Green)
		end
		local sin = if data.urgent then math.abs(math.sin(os.clock() * 7)) else 0
		self.icon.Rotation = math.sin(os.clock() * (data.urgent and 22 or 2.4)) * (data.urgent and 7 or 4)
		self.icon.Size = UDim2.fromOffset(sin * 4 + 50, sin * 4 + 50)
	end
	self.share += (data.share - self.share) * math.min(1, p * 18)
	if self.ghost < self.share then self.ghost = self.share end
	self.ghost += (self.share - self.ghost) * math.min(1, p * 2.4)
	if self.sign then
		self.sign.Enabled = not data.fighting and data.alive
		self.signF.Size = UDim2.fromScale(math.max(0.02, self.share), 1)
	end
	self.top.Visible = data.fighting and data.alive
	self.comboF.Position = UDim2.new(0.5, scale * 200, 0.36, 0)
	if self.top.Visible then
		if os.clock() - (self.lookAt or 0) > 0.2 then
			self.lookAt = os.clock()
			self.low = self:Taken()
		end
		self.y = (self.y or 4)
			+ ((if (self.low or 0) > 0 then self.low + 6 else 4) - (self.y or 4)) * math.min(1, p * 10)
		self.top.Position = UDim2.new(0.5, 0, 0, self.y)
	end
	self.stab.Visible = data.fighting and data.alive and (UserInputService.TouchEnabled or onPhone())
	if not data.fighting then
		self.comboF.Visible = false
		self.began = nil
		return
	end
	self.began = self.began or os.clock()
	local visible2 = data.alive and data.left < 10
	self.warn.Visible = visible2 or os.clock() - self.began < 5
	self.warn.TextColor3 = if visible2 then rgb(255, 128, 96) else rgb(255, 222, 110)
	self.time.TextColor3 = if visible2 then (if os.clock() % 0.5 < 0.25 then rgb(255, 236, 120) else white) else white
	self.pulse *= math.exp(-p / 0.09)
	self.topS.Scale = scale
	self.stab.Size = UDim2.fromOffset(scale * 92, scale * 92)
	self.fillF.Size, self.ghostF.Size = UDim2.fromScale(math.max(0.03, self.share), 1), UDim2.fromScale(math.max(0.03, self.ghost), 1)
	self.fillF.Visible = self.share > 0.004
	self.back.Position = UDim2.fromOffset(math.sin(os.clock() * 80) * 4 * self.pulse, 0)
	self.hp.Text = math.max(if data.share > 0 then 1 else 0, math.floor(data.share * 100 + 0.5)) .. "%"
	self.time.Text = if data.alive then clock(data.left) else ""
	self.men.Text = if data.men > 1 then data.men .. " HUNTERS" else ""
	self.rush.Size = UDim2.fromScale(math.clamp(data.charge, 0, 1), 1)
	self.rush.Visible = data.charge > 0.02
	self.rushL.TextColor3 = if data.charge >= 1 and os.clock() % 0.3 < 0.15 then white else rgb(255, 214, 90)
	local elapsed = os.clock() - self.comboAt
	local visible3 = elapsed < 2.4 and self.combo > 1
	self.comboF.Visible = visible3
	if visible3 then
		self.comboPop = 1 + ((self.comboPop or 1) - 1) * math.exp(-p / 0.07)
		self.comboS.Scale = scale * self.comboPop * (1 - math.clamp((elapsed - 2.15) / 0.25, 0, 1) * 0.3)
	end
end
Hud.Clock = clock
return Hud