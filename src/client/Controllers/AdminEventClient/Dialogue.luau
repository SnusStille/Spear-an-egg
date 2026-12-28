local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")

local LocalPlayer = Players.LocalPlayer
local AdminEventConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AdminEventConfig"))
local CineHud = require(script.Parent.Parent:WaitForChild("ThrowModules"):WaitForChild("CineHud"))
CineHud.KEEP.AdminDialogueGui = true

local FredokaOne = Enum.Font.FredokaOne

local color = Color3.fromHex("801C35")
local _color = Color3.fromHex("C43B50")

local Dialogue = {}
Dialogue.__index = Dialogue
Dialogue.BAND_H = 76
function Dialogue.Scale(viewportSize: Vector2): number
	return math.clamp(math.min(viewportSize.Y / 720, viewportSize.X / 1100), 0.6, 1.15)
end

function Dialogue.Top()
	local viewportSize = Workspace.CurrentCamera.ViewportSize

	if viewportSize.X < 1000 then return GuiService:GetGuiInset().Y + 10 end
	return 52
end

local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end

local function softFade(p: number, p2: number): NumberSequence
	local numberSequenceKeypoints = {}

	for i = 0, 8 do
		local time = i / 8 * p
		local fraction = i / 8
		local product = fraction * fraction * (3 - fraction * 2)
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(time, 1 - (1 - p2) * product))
	end
	for i = 8, 0, -1 do
		local time = 1 - i / 8 * p
		local v = i / 8
		local product = v * v * (3 - v * 2)
		if time > p + 0.001 then
			table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(time, 1 - (1 - p2) * product))
		end
	end
	return NumberSequence.new(numberSequenceKeypoints)
end

local colors = { Color3.fromHex("801C35"), Color3.fromHex("C43B50") }
local function pal(x: number)
	x %= 1
	local len = #colors
	local product = x * len
	local rounded = math.floor(product)
	local alpha: any = product - rounded
	alpha = 0.5 - math.cos(math.pi * alpha) * 0.5
	return colors[rounded % len + 1]:Lerp(colors[(rounded + 1) % len + 1], alpha)
end

function Dialogue.new()
	local self = setmetatable({}, Dialogue)
	local gui = new("ScreenGui", {
		Name = "AdminDialogueGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 62,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, LocalPlayer:WaitForChild("PlayerGui"))
	self.gui = gui
	local box = new("CanvasGroup", {
		Name = "Announce",
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(900, 76),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		Visible = false,
	}, gui)
	self.box = box
	self.scale = new("UIScale", {}, box)

	self.haze = new("CanvasGroup", {
		Name = "Haze",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(700, 120),
		BackgroundTransparency = 1,
		ZIndex = 1,
	}, box)

	new("UIGradient", { Rotation = 90, Transparency = softFade(0.45, 0) }, self.haze)
	local frame = new("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(4, 2, 6),
		BorderSizePixel = 0,
	}, self.haze)
	new("UIGradient", { Transparency = softFade(0.3, 0.12) }, frame)
	local row = new("Frame", {
		Name = "Row", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(600, 60),
		ZIndex = 2,
	}, box)
	self.row = row
	local pic = new("ImageLabel", {
		Name = "Portrait", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(52, 52),
		BackgroundColor3 = Color3.fromRGB(34, 10, 16),
		Image = "",
		ZIndex = 3,
	}, row)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, pic)
	self.picStroke = new("UIStroke", { Color = color, Thickness = 2, Transparency = 0.1 }, pic)
	self.pic = pic
	task.spawn(function()
		local success, result = pcall(function()
			return Players:GetUserThumbnailAsync(
				AdminEventConfig.OwnerUserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size150x150
			)
		end)
		if success and result and pic.Parent then pic.Image = result end
	end)
	local name = new("TextLabel", {
		Name = "Speaker", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Font = FredokaOne, TextSize = 38, Text = "[OWNER]",
		TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
	}, row)
	new(
		"UIStroke",
		{ Color = Color3.new(0, 0, 0), Thickness = 2.2, Transparency = 0.15, LineJoinMode = Enum.LineJoinMode.Round },
		name
	)
	self.nameGrad = new("UIGradient", {}, name)
	self.name = name
	local who = new("TextLabel", {
		Name = "SpeakerName", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Font = FredokaOne, TextSize = 38, Text = "Stille:",
		TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
	}, row)
	new(
		"UIStroke",
		{ Color = Color3.new(0, 0, 0), Thickness = 2.2, Transparency = 0.15, LineJoinMode = Enum.LineJoinMode.Round },
		who
	)
	self.who = who
	local msg = new("TextLabel", {
		Name = "Text", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Font = FredokaOne, TextSize = 38,
		TextColor3 = Color3.fromRGB(255, 255, 255), TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = "",
		ZIndex = 3,
	}, row)
	new(
		"UIStroke",
		{ Color = Color3.new(0, 0, 0), Thickness = 2.2, Transparency = 0.15, LineJoinMode = Enum.LineJoinMode.Round },
		msg
	)
	self.msg = msg

	local function fit()
		local viewportSize = Workspace.CurrentCamera.ViewportSize
		self.k = Dialogue.Scale(viewportSize)
		self.scale.Scale = self.k
		self.width = math.min(viewportSize.X * 1, 1600) / self.k
		local topbarInset = GuiService.TopbarInset
		local x = if viewportSize.X < 1000 then 12 else math.max(topbarInset.Min.X, 70)
		self.textMax = math.max(320, (viewportSize.X - x * 2) / self.k)
		self:_layout()
		self:_place()
	end
	fit()
	self.fitConn = Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	self.stepConn = RunService.RenderStepped:Connect(function()
		if not box.Visible then return end
		local v = os.clock() * 0.35
		local colorSequenceKeypoints = {}
		for i = 0, 6 do
			colorSequenceKeypoints[i + 1] = ColorSequenceKeypoint.new(i / 6, pal(v + i * 0.12))
		end
		self.nameGrad.Color = ColorSequence.new(colorSequenceKeypoints)
	end)
	return self
end

local function tutorialBottom()
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	local tutorialHUD = playerGui and playerGui:FindFirstChild("TutorialHUD")
	local tutorialHUDHolder = tutorialHUD
		and tutorialHUD:IsA("ScreenGui")
		and tutorialHUD.Enabled
		and tutorialHUD:FindFirstChild("Holder")
	if not tutorialHUDHolder or not tutorialHUDHolder:IsA("GuiObject") or not tutorialHUDHolder.Visible then
		return nil
	end
	local max
	for _, label in ipairs(tutorialHUDHolder:GetDescendants()) do
		if label:IsA("TextLabel") and label.Text ~= "" and label.TextTransparency < 0.9 then
			local flag, guiObject = true, label
			while guiObject and guiObject ~= tutorialHUD do
				if guiObject:IsA("GuiObject") and not guiObject.Visible then
					flag = false
					break
				end

				guiObject = guiObject.Parent
			end
			if flag then
				max = math.max(max or -1_000_000_000, label.AbsolutePosition.Y + label.AbsoluteSize.Y)
			end
		end
	end
	return if max then max + GuiService:GetGuiInset().Y + 8 else nil
end

function Dialogue:_place()
	local top = Dialogue.Top()
	if self.key == "announce" then
		local tutorialBottom2 = tutorialBottom()
		if tutorialBottom2 then top = math.max(top, tutorialBottom2) end
	end
	self.restY = top - 26 * (self.k or 1)
	if not self.animating then self.box.Position = UDim2.new(0.5, 0, 0, self.restY) end
end

function Dialogue:_layout()
	local name, msg, pic = self.name, self.msg, self.pic
	local baseSize = self.baseSize or msg.TextSize
	local textSize = baseSize

	local x = TextService:GetTextSize(
		"[OWNER] Stille:" .. "   " .. (self.text or ""),
		baseSize,
		FredokaOne,
		Vector2.new(10000, 200)
	).X
		+ baseSize * 1.45
		+ 10
		+ 24
	local textMax = self.textMax or 900
	if x > textMax then
		textSize = math.max(math.floor(baseSize * 0.84), math.floor(baseSize * textMax / x))
	end

	msg.TextSize = textSize
	name.TextSize = textSize
	self.who.TextSize = textSize
	local scaledTextSize = math.floor(textSize * 1.45)
	pic.Size = UDim2.fromOffset(scaledTextSize, scaledTextSize)
	local xOffset = TextService:GetTextSize("[OWNER]", textSize, FredokaOne, Vector2.new(10000, 200)).X + 2
	local xOffset2 = TextService:GetTextSize("Stille:", textSize, FredokaOne, Vector2.new(10000, 200)).X + 2
	local scaledTextSize2 = math.floor(textSize * 0.3)
	local sum = xOffset + scaledTextSize2 + xOffset2
	local x2 = TextService:GetTextSize(self.text or "", textSize, FredokaOne, Vector2.new(10000, 200)).X + 6
	local v = (self.textMax or 900) - scaledTextSize - 10 - sum - 10
	local x3 = math.min(x2, math.max(160, v))
	local clamped = math.max(1, math.ceil(x2 / math.max(1, x3)))
	if clamped > 1 then
		x3 = math.clamp(x2 / clamped * 1.12, math.min(x3, 420), x3)
		clamped = math.max(
			2,
			math.floor(
				TextService:GetTextSize(self.text or "", textSize, FredokaOne, Vector2.new(x3, 2000)).Y / textSize + 0.5
			)
		)
	end
	local yOffset = math.max(scaledTextSize, clamped * (textSize + 6))
	local who = self.who
	name.Size = UDim2.fromOffset(xOffset, textSize + 6)
	who.Size = UDim2.fromOffset(xOffset2, textSize + 6)
	msg.Size = UDim2.fromOffset(x3, yOffset)
	pic.Position = UDim2.new(0, 0, 0.5, 0)
	local yOffset2 = if clamped > 1 then -(yOffset / 2) + (textSize + 6) / 2 else 0
	name.Position = UDim2.new(0, scaledTextSize + 10, 0.5, yOffset2)
	who.Position = UDim2.new(0, scaledTextSize + 10 + xOffset + scaledTextSize2, 0.5, yOffset2)
	msg.Position = UDim2.new(0, scaledTextSize + 10 + sum + 12, 0.5, 0)
	local xOffset3 = scaledTextSize + 10 + sum + 12 + x3
	self.row.Size = UDim2.fromOffset(xOffset3, yOffset)
	local bandH = math.max(76, yOffset + 24)

	self.box.Size = UDim2.fromOffset(self.width or 1200, bandH + 52)
	self.haze.Size = UDim2.fromOffset(xOffset3 + 260, bandH + 52)
	self.bandH = bandH
end
function Dialogue:Height()
	if not self.box or not self.box.Visible then return 76 end
	return self.bandH or 76
end

function Dialogue:Show(text: string, key: string?, callback, p: number?)
	if callback and not callback() then return end
	if self.readyAt and self.box.Visible then
		local timeLeft = math.min(1.6, self.readyAt + 2.4 - os.clock())
		if timeLeft > 0.05 then
			self.pendingN = (self.pendingN or 0) + 1
			local pendingN = self.pendingN
			task.delay(timeLeft, function()
				if self.dead or self.pendingN ~= pendingN then return end
				if callback and not callback() then return end
				self.readyAt = nil
				self:Show(text, key, callback, p)
			end)
			return
		end
	end
	self.pendingN = (self.pendingN or 0) + 1
	self.token = (self.token or 0) + 1
	local token = self.token
	local box, msg = self.box, self.msg
	local flag = key == "m4"
	self.text = text
	self.key = key
	self.baseSize = if flag then 42 else 38
	msg.TextSize = self.baseSize
	msg.Text = text
	self:_layout()
	self:_place()
	local v = box.Visible and box.GroupTransparency < 0.5
	box.Visible = true
	self.animating = true
	local restY = self.restY
	if not v then box.Position = UDim2.new(0.5, 0, 0, restY - 10) end
	TweenService:Create(box, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		GroupTransparency = 0,
		Position = UDim2.new(0.5, 0, 0, restY),
	}):Play()
	task.delay(0.31, function()
		if self.token == token then self.animating = false end
	end)
	self.readyAt = os.clock()
	if flag then
		task.spawn(function()
			local startTime = os.clock()
			while self.token == token and not self.dead and os.clock() - startTime < 0.45 do
				local progress = (os.clock() - startTime) / 0.45
				self.scale.Scale = (self.k or 1) * (1 + math.sin(math.pi * progress) * 0.05 * (1 - progress))
				RunService.RenderStepped:Wait()
			end
			if not self.dead then self.scale.Scale = self.k or 1 end
		end)
	end
	local result = select(2, text:gsub("%S+", ""))

	local duration = p
		or (if key == "announce" then math.max(9, 4.5 + result * 0.62) else math.max(3, 1.2 + result * 0.3))
	task.delay(duration, function()
		if self.dead or self.token ~= token then return end
		self:Hide()
	end)
end

function Dialogue:Hide(flag: boolean?)
	if self.dead then return end
	self.token = (self.token or 0) + 1
	local token = self.token
	local box = self.box
	self.animating = true
	TweenService:Create(box, TweenInfo.new(if flag then 0.18 else 0.4, Enum.EasingStyle.Sine), {
		GroupTransparency = 1,
		Position = UDim2.new(0.5, 0, 0, (self.restY or 4) - 6),
	}):Play()
	task.delay(if flag then 0.19 else 0.41, function()
		if self.dead or self.token ~= token then return end
		box.Visible = false
		self.animating = false
	end)
end

function Dialogue:Destroy()
	self.dead = true
	if self.fitConn then self.fitConn:Disconnect() end
	if self.stepConn then self.stepConn:Disconnect() end
	if self.gui then self.gui:Destroy() end
end

return Dialogue