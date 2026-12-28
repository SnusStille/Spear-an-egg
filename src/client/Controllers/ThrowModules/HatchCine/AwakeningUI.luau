local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local AwakeningConfig = require(Shared:WaitForChild("AwakeningConfig"))

local AwakeningUI = {}
AwakeningUI.__index = AwakeningUI

local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(16, 10, 30)
local font = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular)
local font2 = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Regular)
local font3 = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)

local color2 = Color3.fromRGB(120, 255, 92)

local colors = {
	Color3.fromRGB(255, 80, 120), Color3.fromRGB(255, 200, 40), Color3.fromRGB(80, 220, 255), Color3.fromRGB(120, 255, 100),
	Color3.fromRGB(190, 120, 255), Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 140, 40),
}
local function tween(instance, duration, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end

local function label(parent, name, text, fontFace, textSize, textColor, color, thickness)
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.BackgroundTransparency = 1
	textLabel.FontFace = fontFace
	textLabel.Text = text
	textLabel.TextSize = textSize
	textLabel.TextColor3 = textColor
	textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	textLabel.Size = UDim2.fromOffset(10, 10)
	textLabel.AutomaticSize = Enum.AutomaticSize.XY
	if color then
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color = color
		uiStroke.Thickness = thickness or 3
		uiStroke.LineJoinMode = Enum.LineJoinMode.Round
		uiStroke.Parent = textLabel
	end
	textLabel.Parent = parent
	return textLabel
end

local function gradient(parent, colors, rotation: number?)
	local uiGradient = Instance.new("UIGradient")
	local colorSequenceKeypoints = {}
	for i, color in ipairs(colors) do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new((i - 1) / math.max(#colors - 1, 1), color))
	end
	if #colorSequenceKeypoints == 1 then
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(1, colors[1]))
	end
	uiGradient.Color = ColorSequence.new(colorSequenceKeypoints)
	uiGradient.Rotation = rotation or 90
	uiGradient.Parent = parent
	return uiGradient
end

local function sweep(parent, duration: number)
	local shine = parent:Clone()
	for _, child in ipairs(shine:GetChildren()) do
		child:Destroy()
	end
	shine.Name = "Shine"
	shine.TextColor3 = white
	shine.ZIndex = parent.ZIndex + 1
	shine.AnchorPoint = Vector2.new(0, 0)
	shine.Position = UDim2.fromScale(0, 0)
	shine.Size = UDim2.fromScale(1, 1)
	shine.AutomaticSize = Enum.AutomaticSize.None
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 20
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0.1),
		NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1),
	})
	uiGradient.Offset = Vector2.new(-1, 0)
	uiGradient.Parent = shine
	shine.Parent = parent
	tween(uiGradient, duration, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	task.delay(duration + 0.05, function() shine:Destroy() end)
end
AwakeningUI.Sweep = sweep

function AwakeningUI.OneIn(p: number?)
	return AwakeningConfig.OneIn(p)
end

local function countText(p: number, p2: number, value: number)
	value = math.clamp(value, 0, 1)
	if value >= 1 then return AwakeningConfig.OneIn(p2) end
	local remaining = 1 - (1 - value) ^ 3
	local v = math.log10(math.max(p, 1))
	local v2 = math.log10(math.max(p2, 1))
	local v3 = 10 ^ (v + (v2 - v) * remaining)
	return AwakeningConfig.OneIn(math.min(math.floor(v3), math.floor(p2 + 0.5)))
end
AwakeningUI.CountText = countText

function AwakeningUI.new(gui, ui: number, options)
	local self = setmetatable({ gui = gui, ui = ui, o = options or {}, alive = true, conf = {}, fx = {} }, AwakeningUI)
	local awakening = Instance.new("Frame")
	awakening.Name = "Awakening"
	awakening.BackgroundTransparency = 1
	awakening.Size = UDim2.fromScale(1, 1)
	awakening.ZIndex = 20
	awakening.Parent = gui
	self.root = awakening

	local fx = Instance.new("Frame")
	fx.Name = "Fx"
	fx.BackgroundTransparency = 1
	fx.Size = UDim2.fromScale(1, 1)
	fx.ZIndex = 21
	fx.Parent = awakening
	self.fxl = fx

	local edgeTint = Instance.new("Frame")
	edgeTint.Name = "EdgeTint"
	edgeTint.BackgroundColor3 = white
	edgeTint.BackgroundTransparency = 1
	edgeTint.BorderSizePixel = 0
	edgeTint.Size = UDim2.fromScale(1, 1)
	edgeTint.ZIndex = 21
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.22, 0.75), NumberSequenceKeypoint.new(0.5, 1),
		NumberSequenceKeypoint.new(0.78, 0.75), NumberSequenceKeypoint.new(1, 0),
	})
	uiGradient.Parent = edgeTint
	edgeTint.Parent = fx
	self.edge = edgeTint

	local text = Instance.new("Frame")
	text.Name = "Text"
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.ZIndex = 30
	text.Parent = awakening
	self.txt = text

	self.loop = RunService.RenderStepped:Connect(function(dt) self:_step(dt) end)
	return self
end

function AwakeningUI:LuckChip(p: number)
	if not self.alive or self.chip then return end
	local ui = self.ui
	local luckChip = Instance.new("Frame")
	luckChip.Name = "LuckChip"
	luckChip.AnchorPoint = Vector2.new(0, 0.5)
	luckChip.Position = UDim2.new(0.025, 0, 0.14, 0)
	luckChip.Size = UDim2.fromOffset(0, 46 * ui)
	luckChip.AutomaticSize = Enum.AutomaticSize.X
	luckChip.BackgroundColor3 = Color3.fromRGB(14, 46, 16)
	luckChip.BackgroundTransparency = 0.12
	luckChip.ZIndex = 31
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = luckChip
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color2
	uiStroke.Thickness = 2.5 * ui
	uiStroke.Parent = luckChip
	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingLeft = UDim.new(0, 8 * ui)
	uiPadding.PaddingRight = UDim.new(0, 16 * ui)
	uiPadding.Parent = luckChip
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Padding = UDim.new(0, 6 * ui)
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = luckChip
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxassetid://123943967318800"
	imageLabel.Size = UDim2.fromOffset(34 * ui, 34 * ui)
	imageLabel.LayoutOrder = 1
	imageLabel.ZIndex = 32
	imageLabel.Parent = luckChip
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.FontFace = font
	textLabel.TextSize = 28 * ui
	textLabel.TextColor3 = color2
	textLabel.AutomaticSize = Enum.AutomaticSize.X
	textLabel.Size = UDim2.fromOffset(0, 40 * ui)
	textLabel.LayoutOrder = 2
	textLabel.ZIndex = 32
	local v = math.floor(p * 100 + 0.5) / 100
	textLabel.Text = "LUCK ×" .. (if v == math.floor(v) then string.format("%d", v) else tostring(v))
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.Color = Color3.fromRGB(6, 30, 4)
	uiStroke2.Thickness = 2.5 * ui
	uiStroke2.Parent = textLabel
	textLabel.Parent = luckChip
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0.2
	uiScale.Parent = luckChip
	luckChip.Parent = self.txt
	tween(uiScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(0.3, function()
		if textLabel.Parent then sweep(textLabel, 0.6) end
	end)
	self.chip = luckChip
	self.chipScale = uiScale
	self.chipText = textLabel
end

function AwakeningUI:ChipPulse()
	if not self.chipScale then return end
	self.chipScale.Scale = 1.18
	tween(self.chipScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
end
function AwakeningUI:HideChip()
	if self.chip then
		local chip = self.chip
		self.chip = nil
		tween(self.chipScale, 0.25, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		task.delay(0.3, function() chip:Destroy() end)
	end
end

function AwakeningUI:Callout(data)
	if not self.alive then return end
	self:ClearCallout(0.12)
	local ui = self.ui
	local callout = Instance.new("Frame")
	callout.Name = "Callout"
	callout.AnchorPoint = Vector2.new(0.5, 0.5)
	callout.Position = UDim2.fromScale(0.5, data.y or 0.74)
	callout.Size = UDim2.fromScale(1, 0.3)
	callout.BackgroundTransparency = 1
	callout.ZIndex = 31
	callout.Parent = self.txt
	local textSize = (data.size or 74) * ui

	local textLabel = label(
		callout,
		"Word",
		data.word,
		font,
		textSize,
		white,
		data.stroke or color,
		math.max(3, textSize * 0.075)
	)
	textLabel.Position = UDim2.fromScale(0.5, 0.5)
	textLabel.ZIndex = 33
	local uiGradient = gradient(textLabel, if data.rainbow then {
		Color3.fromRGB(255, 90, 140),
		Color3.fromRGB(255, 210, 50),
		Color3.fromRGB(110, 255, 120),
		Color3.fromRGB(90, 200, 255),
		Color3.fromRGB(200, 120, 255),
	} else data.colors, if data.rainbow then 0 else 90)
	if data.rainbow then
		task.spawn(function()
			local startTime = os.clock()
			while textLabel.Parent do
				uiGradient.Offset = Vector2.new(math.sin((os.clock() - startTime) * 2.2) * 0.35, 0)
				task.wait()
			end
		end)
	end

	local textLabel2 = label(callout, "Shadow", data.word, font, textSize, color)
	textLabel2.Position = UDim2.new(0.5, 4 * ui, 0.5, 6 * ui)
	textLabel2.TextTransparency = 0.35
	textLabel2.ZIndex = 32

	local textLabel3
	if data.tag then
		textLabel3 = label(callout, "Tag", data.tag, font, 30 * ui, data.colors[2] or white, data.stroke or color, 3)
		textLabel3.Position = UDim2.new(0.5, 0, 0.5, -textSize * 0.78)
		textLabel3.ZIndex = 33
	end

	local textLabel4
	if data.to then
		textLabel4 = label(callout, "Odds", countText(data.from or 1, data.to, 0), font, 34 * ui, white, color, 3.2)
		textLabel4.Position = UDim2.new(0.5, 0, 0.5, textSize * 0.72)
		textLabel4.ZIndex = 33
	end

	local uiScale = Instance.new("UIScale")
	uiScale.Scale = if data.reduced then 1 else 2.6
	uiScale.Parent = callout
	callout.Rotation = if data.reduced then 0 elseif (data.i or 1) % 2 == 0 then 7 else -7
	tween(uiScale, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)
	tween(callout, 0.32, { Rotation = 0 }, Enum.EasingStyle.Back)
	textLabel.TextTransparency = 1
	tween(textLabel, 0.08, { TextTransparency = 0 })
	if textLabel3 then
		textLabel3.TextTransparency = 1
		task.delay(0.12, function()
			if textLabel3.Parent then
				tween(textLabel3, 0.2, { TextTransparency = 0 })
			end
		end)
	end
	task.delay(0.2, function()
		if textLabel.Parent then sweep(textLabel, 0.5) end
	end)

	local v = 0.025 + 0.008 * (data.i or 1)
	task.spawn(function()
		local startTime = os.clock()
		while callout.Parent and uiScale.Parent do
			local elapsed = os.clock() - startTime
			if elapsed > 0.32 then
				uiScale.Scale = 1 + v * math.sin(elapsed * 9) * math.exp(-(elapsed - 0.32) * 1.4)
			end
			task.wait()
		end
	end)
	if textLabel4 then
		task.spawn(function()
			local startTime = os.clock()
			local countDur = data.countDur or 0.5
			local lastText = ""
			task.wait(0.1)
			while textLabel4.Parent do
				local value = (os.clock() - startTime - 0.1) / countDur
				local text = countText(data.from or 1, data.to, value)
				if text ~= lastText then
					lastText = text
					textLabel4.Text = text
					if data.onTick then data.onTick(math.clamp(value, 0, 1)) end
				end
				if value >= 1 then
					local uiScale = Instance.new("UIScale")
					uiScale.Scale = 1.25
					uiScale.Parent = textLabel4
					tween(uiScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
					if not data.onLand then
						break
					end
					data.onLand()
					return
				end
				task.wait()
			end
		end)
	end
	self.callout = callout
	if data.hold then
		task.delay(data.hold, function()
			if self.callout == callout then self:ClearCallout(0.22) end
		end)
	end
	return callout
end

function AwakeningUI:ClearCallout(value: number?)
	local callout = self.callout
	if not callout then return end
	self.callout = nil
	local uiScale = callout:FindFirstChildOfClass("UIScale")
	if uiScale then
		tween(uiScale, value or 0.2, { Scale = 0.6 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	for _, descendant in ipairs(callout:GetDescendants()) do
		if descendant:IsA("TextLabel") then
			tween(descendant, value or 0.2, { TextTransparency = 1 })
		end
		if descendant:IsA("UIStroke") then
			tween(descendant, value or 0.2, { Transparency = 1 })
		end
	end
	task.delay((value or 0.2) + 0.05, function() callout:Destroy() end)
end

local function luckText(luck: number)
	local v = math.floor(luck * 100 + 0.5) / 100
	if v >= 1000 then return "×" .. AwakeningConfig.Commas(math.floor(v + 0.5)) .. " Luck" end
	if v == math.floor(v) then return string.format("×%d Luck", v) end
	local text = string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", "")
	return "×" .. text .. " Luck"
end
AwakeningUI.LuckText = luckText

local colors2 = {
	Color3.fromRGB(255, 90, 140),
	Color3.fromRGB(255, 210, 50),
	Color3.fromRGB(110, 255, 120),
	Color3.fromRGB(90, 200, 255),
	Color3.fromRGB(200, 120, 255),
}

local result
local function MTy()
	if result == nil then
		local success, result2 = pcall(function()
			return require(script.Parent.Parent:WaitForChild("MutationType"))
		end)
		result = if success then result2 else false
	end
	return result or nil
end

local colors3 = { Color3.fromRGB(214, 255, 190), Color3.fromRGB(120, 255, 92), Color3.fromRGB(60, 200, 60) }

local function shadowed(
	parent,
	name: string,
	fontFace,
	textSize: number,
	layoutOrder: number,
	color3: Color3,
	ui: number
)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.AutomaticSize = Enum.AutomaticSize.X
	frame.Size = UDim2.fromOffset(0, textSize * 1.2)
	frame.LayoutOrder = layoutOrder
	frame.ZIndex = 35
	local text = Instance.new("TextLabel")
	text.Name = "Text"
	text.BackgroundTransparency = 1
	text.FontFace = fontFace
	text.TextSize = textSize
	text.TextColor3 = white
	text.AutomaticSize = Enum.AutomaticSize.X
	text.Size = UDim2.fromOffset(0, textSize * 1.2)
	text.ZIndex = 37
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = math.max(2, textSize * 0.075)
	uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	uiStroke.Color = color3
	uiStroke.Parent = text
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Parent = text
	local shadow = Instance.new("TextLabel")
	shadow.Name = "Shadow"
	shadow.BackgroundTransparency = 1
	shadow.FontFace = fontFace
	shadow.TextSize = textSize
	shadow.TextColor3 = color
	shadow.TextTransparency = 0.45
	shadow.AnchorPoint = Vector2.new(0, 0)
	shadow.Position = UDim2.fromOffset(ui * 3, ui * 4)
	shadow.Size = UDim2.fromScale(1, 1)
	shadow.ZIndex = 36
	shadow.Parent = frame
	text.Parent = frame
	frame.Parent = parent
	return { holder = frame, l = text, stroke = uiStroke, grad = uiGradient, shadow = shadow }
end

function AwakeningUI:_bannerBuild(data)
	local ui = self.ui
	local _viewportSize = Workspace.CurrentCamera.ViewportSize
	local banner = {}
	local luckBanner = Instance.new("Frame")
	luckBanner.Name = "LuckBanner"
	luckBanner.AnchorPoint = Vector2.new(0.5, 0)
	luckBanner.BackgroundTransparency = 1
	luckBanner.Size = UDim2.new(1, 0, 0, 70 * ui)
	local y = 0
	pcall(function() y = GuiService:GetGuiInset().Y end)

	local top = 6 * ui
	luckBanner.Position = UDim2.new(0.5, 0, 0, top)
	luckBanner.ZIndex = 34
	banner.top = top
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = luckBanner
	banner.fit = uiScale

	local row = Instance.new("Frame")
	row.Name = "Row"
	row.AnchorPoint = Vector2.new(0.5, 0.5)
	row.Position = UDim2.fromScale(0.5, 0.5)
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 62 * ui)
	row.ZIndex = 35
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Padding = UDim.new(0, 16 * ui)
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = row
	row.Parent = luckBanner
	banner.row = row
	banner.ll = uiListLayout
	banner.wordT = shadowed(row, "Word", font, 50 * ui, 1, color, ui)
	banner.word, banner.wstroke, banner.wgrad = banner.wordT.l, banner.wordT.stroke, banner.wordT.grad
	banner.wscale = Instance.new("UIScale")
	banner.wscale.Parent = banner.wordT.holder

	if type(data.luck) == "number" and data.luck > 1.001 then
		local luckT = shadowed(row, "Luck", font, 36 * ui, 2, Color3.fromRGB(10, 46, 8), ui)
		luckT.l.Text = luckText(data.luck)
		luckT.shadow.Text = luckT.l.Text
		local colorSequenceKeypoints = {}
		for i, color3 in ipairs(colors3) do
			table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new((i - 1) / (#colors3 - 1), color3))
		end
		luckT.grad.Color = ColorSequence.new(colorSequenceKeypoints)
		local mTy = MTy()
		local v = mTy and mTy.Apply(luckT.l, "Luck", { noShine = true, noSpark = true, seed = 0.3 })
		if v then
			luckT.grad = v.grad
			luckT.flow = true
		end
		banner.luckT = luckT
		banner.chipScale = Instance.new("UIScale")
		banner.chipScale.Parent = luckT.holder
	end

	local sparkles = Instance.new("Frame")
	sparkles.Name = "Sparkles"
	sparkles.BackgroundTransparency = 1
	sparkles.Size = UDim2.fromScale(1, 1)
	sparkles.ZIndex = 38
	sparkles.Parent = luckBanner
	banner.sp = sparkles
	luckBanner.Parent = self.txt
	banner.root = luckBanner

	luckBanner.Position = UDim2.new(0.5, 0, 0, top - 16 * ui)
	tween(luckBanner, 0.3, { Position = UDim2.new(0.5, 0, 0, top) }, Enum.EasingStyle.Back)
	for _, guiObject in ipairs({
		banner.word,
		banner.wordT.shadow,
		banner.luckT and banner.luckT.l,
		banner.luckT and banner.luckT.shadow,
	}) do
		if guiObject then
			local textTransparency = guiObject.TextTransparency
			guiObject.TextTransparency = 1
			tween(guiObject, 0.2, { TextTransparency = textTransparency })
		end
	end

	banner.tier = 1
	local startTime = os.clock()
	local duration = 0
	local duration2 = 0.4
	banner.loop = RunService.RenderStepped:Connect(function(_)
		if not luckBanner.Parent or self.banner ~= banner then return end
		local elapsed = os.clock() - startTime
		local tier = banner.tier or 1

		row.Rotation = math.sin(elapsed * 1) * (0.3 + 0.07 * tier)

		if not banner.flow then
			banner.wgrad.Offset = Vector2.new(
				if banner.rainbow then math.sin(elapsed * 2.2) * 0.35 else 0,
				math.sin(elapsed * (1.2 + 0.25 * tier)) * (0.06 + 0.025 * tier)
			)
		end
		if banner.luckT and not banner.luckT.flow then
			banner.luckT.grad.Offset = Vector2.new(0, math.sin(elapsed * 1.4 + 1) * 0.08)
		end

		if elapsed >= duration2 then
			duration2 = elapsed + math.max(0.9, 3 - 0.38 * tier)
			sweep(banner.word, 0.55)
			if banner.luckT and tier >= 3 then
				task.delay(0.12, function()
					if banner.luckT.l.Parent then sweep(banner.luckT.l, 0.5) end
				end)
			end
		end

		if elapsed >= duration then
			duration = elapsed + 1 / (1.5 + 2.6 * tier)
			local _ = row.AbsoluteSize.X
			local product = banner.ll.AbsoluteContentSize.X * (banner.fit.Scale or 1)
			local halfX = luckBanner.AbsoluteSize.X * 0.5
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.BackgroundTransparency = 1
			imageLabel.Image = "rbxasset://textures/particles/sparkles_main.dds"
			imageLabel.ImageColor3 = (banner.sparkCols or { white })[math.random(1, #(banner.sparkCols or { white }))]
			imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
			local product2 = (10 + math.random() * (8 + 4 * tier)) * ui
			imageLabel.Size = UDim2.fromOffset(product2, product2)
			local xOffset = halfX + (math.random() - 0.5) * (product + 40 * ui)
			local yOffset = luckBanner.AbsoluteSize.Y * (0.5 + (math.random() - 0.5) * 0.95)
			imageLabel.Position = UDim2.fromOffset(xOffset, yOffset)
			imageLabel.ImageTransparency = 1
			imageLabel.ZIndex = 38
			imageLabel.Parent = banner.sp
			local v = 0.5 + math.random() * 0.4
			tween(imageLabel, v * 0.35, { ImageTransparency = 0.05, Rotation = 45 })
			task.delay(v * 0.35, function()
				if imageLabel.Parent then
					tween(imageLabel, v * 0.65, {
						ImageTransparency = 1,
						Size = UDim2.fromOffset(product2 * 0.3, product2 * 0.3),
						Rotation = 110,
					})
				end
			end)
			task.delay(v + 0.05, function() imageLabel:Destroy() end)
		end
	end)
	return banner
end

function AwakeningUI:_bannerFit()
	local banner = self.banner
	if not banner then return end
	task.defer(function()
		if self.banner ~= banner or not banner.root.Parent then return end
		local viewportSize = Workspace.CurrentCamera.ViewportSize
		local ratio = banner.ll.AbsoluteContentSize.X / math.max(banner.fit.Scale, 0.01)
		banner.fit.Scale = if ratio > 0 then math.min(1, viewportSize.X * 0.92 / ratio) else 1
	end)
end

function AwakeningUI:Banner(data)
	if not self.alive then return end
	local banner = self.banner
	local flag = banner == nil
	if flag then
		banner = self:_bannerBuild(data)
		self.banner = banner
	else
		local ghost = banner.word:Clone()
		for _, child in ipairs(ghost:GetChildren()) do
			if child:IsA("UIScale") or child:IsA("TextLabel") or child:IsA("ImageLabel") then
				child:Destroy()
			end
		end
		ghost.Name = "Ghost"
		ghost.AutomaticSize = Enum.AutomaticSize.None
		ghost.AnchorPoint = Vector2.new(0.5, 0.5)
		local offset = banner.word.AbsolutePosition - banner.root.AbsolutePosition
		local absoluteSize = banner.word.AbsoluteSize
		local scale = math.max(banner.fit.Scale, 0.01)
		ghost.Size = UDim2.fromOffset(absoluteSize.X / scale, absoluteSize.Y / scale)
		ghost.Position = UDim2.fromOffset(
			(offset.X + absoluteSize.X / 2) / scale,
			(offset.Y + absoluteSize.Y / 2) / scale
		)
		ghost.ZIndex = 36
		ghost.Parent = banner.root
		tween(ghost, 0.2, { TextTransparency = 1, Position = ghost.Position - UDim2.fromOffset(0, 24 * self.ui) })
		local uiStroke = ghost:FindFirstChildOfClass("UIStroke")
		if uiStroke then
			tween(uiStroke, 0.16, { Transparency = 1 })
		end
		task.delay(0.25, function() ghost:Destroy() end)
	end
	banner.tier = data.tier or 1
	banner.rainbow = data.rainbow == true
	local colors = if data.rainbow then colors2 else data.colors or { white }
	banner.sparkCols = data.sparks or colors
	banner.word.Text = data.word or ""
	banner.wordT.shadow.Text = banner.word.Text
	banner.wstroke.Color = data.stroke or color
	local colorSequenceKeypoints = {}
	for i, color3 in ipairs(colors) do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new((i - 1) / math.max(#colors - 1, 1), color3))
	end
	if #colorSequenceKeypoints == 1 then
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(1, colors[1]))
	end

	local mTy = data.style and MTy()
	local v = mTy and mTy.Style(data.style) and mTy.Apply(banner.word, data.style, {
		noShine = true,
		noSpark = true,
		seed = 0.6,
	})
	if v then
		banner.wgrad, banner.flow = v.grad, true
	else
		if banner.flow or not banner.wgrad.Parent then
			banner.wgrad = Instance.new("UIGradient")
			banner.wgrad.Parent = banner.word
			banner.wstroke.Color = data.stroke or color
		end
		banner.flow = false
		banner.wgrad.Color = ColorSequence.new(colorSequenceKeypoints)
		banner.wgrad.Rotation = if data.rainbow then 0 else 90
	end
	if not flag then
		banner.word.TextTransparency = 1
		tween(banner.word, 0.08, { TextTransparency = 0 })
	end
	banner.wscale.Scale = if data.reduced then 1 elseif flag then 1.25 else 1.4
	tween(banner.wscale, 0.26, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(0.18, function()
		if self.banner == banner and banner.word.Parent then sweep(banner.word, 0.5) end
	end)

	if banner.chipScale then
		banner.chipScale.Scale = if flag then 0.6 else 1.12
		tween(banner.chipScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	self:_bannerFit()
	return banner
end

function AwakeningUI:ClearBanner(value: number?)
	local banner = self.banner
	if not banner then return end
	self.banner = nil
	value = value or 0.22
	if banner.loop then banner.loop:Disconnect() end
	tween(
		banner.root,
		value,
		{ Position = UDim2.new(0.5, 0, 0, banner.top - 10 * self.ui) },
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.In
	)
	for _, descendant in ipairs(banner.root:GetDescendants()) do
		if descendant:IsA("TextLabel") then
			tween(descendant, value, { TextTransparency = 1 })
		end
		if descendant:IsA("UIStroke") then
			tween(descendant, value, { Transparency = 1 })
		end
		if descendant:IsA("ImageLabel") then
			tween(descendant, value, { ImageTransparency = 1 })
		end
	end
	task.delay(value + 0.05, function() banner.root:Destroy() end)
end

local result2
local function RR()
	if result2 == nil then
		local success, result = pcall(function()
			return require(script.Parent.Parent:WaitForChild("RarityReveal"))
		end)
		result2 = if success then result else false
	end
	return result2 or nil
end

function AwakeningUI:SizeTag(data)
	if not self.alive then return end
	local ui = self.ui
	local tag = self.tag
	if not tag then
		tag = {}
		local sizeTag = Instance.new("Frame")
		sizeTag.Name = "SizeTag"
		sizeTag.AnchorPoint = Vector2.new(0.5, 1)
		sizeTag.BackgroundTransparency = 1
		sizeTag.Size = UDim2.fromOffset(600 * ui, 74 * ui)
		sizeTag.ZIndex = 32
		local uiScale = Instance.new("UIScale")
		uiScale.Parent = sizeTag
		tag.sc = uiScale
		local function lab(name, fontFace, textSize, yOffset, color3)
			local textLabel = Instance.new("TextLabel")
			textLabel.Name = name
			textLabel.BackgroundTransparency = 1
			textLabel.FontFace = fontFace
			textLabel.TextSize = textSize
			textLabel.TextColor3 = white
			textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
			textLabel.Position = UDim2.new(0.5, 0, 0, yOffset)
			textLabel.Size = UDim2.new(1, 0, 0, textSize * 1.2)
			textLabel.ZIndex = 34
			local uiStroke = Instance.new("UIStroke")
			uiStroke.Thickness = math.max(2, textSize * 0.085)
			uiStroke.LineJoinMode = Enum.LineJoinMode.Round
			uiStroke.Color = color3 or color
			uiStroke.Parent = textLabel
			local shadow = Instance.new("TextLabel")
			shadow.Name = "Shadow"
			shadow.BackgroundTransparency = 1
			shadow.FontFace = fontFace
			shadow.TextSize = textSize
			shadow.TextColor3 = color
			shadow.TextTransparency = 0.5
			shadow.AnchorPoint = Vector2.new(0.5, 0.5)
			shadow.Position = UDim2.new(0.5, 3 * ui, 0, yOffset + 4 * ui)
			shadow.Size = textLabel.Size
			shadow.ZIndex = 33
			shadow.Parent = sizeTag
			textLabel.Parent = sizeTag
			return textLabel, uiStroke, shadow
		end
		tag.label, tag.lstroke, tag.lshadow = lab("Label", font, 40 * ui, 18 * ui)
		tag.lgrad = Instance.new("UIGradient")
		tag.lgrad.Rotation = 90
		tag.lgrad.Parent = tag.label
		tag.odds, tag.ostroke, tag.oshadow = lab("Odds", font, 30 * ui, 54 * ui)
		local mTy = MTy()
		if mTy then mTy.Apply(tag.odds, "Odds", { noSpark = true, seed = 0.55 }) end
		tag.cap, tag.cstroke, tag.cshadow = lab("Caption", font2, 15 * ui, 80 * ui)
		tag.cap.TextColor3 = Color3.fromRGB(235, 235, 245)
		tag.cshadow.Visible = false
		sizeTag.Parent = self.txt
		tag.root = sizeTag
		self.tag = tag
	end
	tag.gen = (tag.gen or 0) + 1
	local gen = tag.gen
	local colors = data.colors or { white }
	local colorSequenceKeypoints = {}
	for i, color3 in ipairs(colors) do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new((i - 1) / math.max(#colors - 1, 1), color3))
	end
	if #colorSequenceKeypoints == 1 then
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(1, colors[1]))
	end
	tag.label.Text = data.label or ""

	local mTy = data.style and MTy()
	local v = mTy and mTy.Style(data.style) and mTy.Apply(tag.label, data.style, { seed = 0.6 })
	if v then
		tag.lgrad, tag.flow = v.grad, true
	else
		if tag.flow then
			for _, uiGradient in ipairs(tag.label:GetChildren()) do
				if uiGradient.Name == "FlowShine" or uiGradient.Name == "Twinkle" or uiGradient:IsA("UIGradient") then
					uiGradient:Destroy()
				end
			end
			tag.lgrad = Instance.new("UIGradient")
			tag.lgrad.Rotation = 90
			tag.lgrad.Parent = tag.label
			tag.flow = false
		end
		tag.lgrad.Color = ColorSequence.new(colorSequenceKeypoints)
		tag.lstroke.Color = data.stroke or color
	end
	tag.lshadow.Text = tag.label.Text
	tag.cap.Text = data.caption or ""

	tag.sc.Scale = if data.reduced then 1 else 1.3
	tween(tag.sc, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
	for _, guiObject in ipairs({ tag.label, tag.odds, tag.cap }) do
		guiObject.TextTransparency = 0
	end
	for _, v2 in ipairs({ tag.lstroke, tag.ostroke, tag.cstroke }) do
		v2.Transparency = 0
	end
	tag.lshadow.TextTransparency, tag.oshadow.TextTransparency = 0.5, 0.5
	sweep(tag.label, 0.5)

	if data.oddsExternal then
		if tag.odds.Text == "" then
			tag.odds.Text = "1 IN 1"
			tag.oshadow.Text = tag.odds.Text
		end
		return tag
	end

	local odds = tonumber(data.odds)
	if not odds or odds < 1 then
		tag.odds.Text, tag.oshadow.Text = "", ""
		return tag
	end
	local result = RR()
	local v2 = if result and result.Schedule
		then result.Schedule(odds, data.duration or math.clamp(math.log10(math.max(odds, 1)) * 0.18 + 0.55, 0.6, 1.1))
		else { { at = 0, v = odds, kind = "final" } }
	local oneIn = AwakeningConfig.OneIn(odds)
	tag.odds.Text = "1 IN 1"
	tag.oshadow.Text = tag.odds.Text
	task.spawn(function()
		local startTime = os.clock()
		local i = 1
		while self.tag == tag and tag.gen == gen and tag.root.Parent do
			local elapsed = os.clock() - startTime
			while i <= #v2 and elapsed >= v2[i].at do
				local entry = v2[i]
				local text = if entry.kind == "final" then oneIn else "1 IN " .. AwakeningConfig.Commas(entry.v)
				tag.odds.Text = text
				tag.oshadow.Text = text
				if entry.kind == "final" then
					local uiScale = Instance.new("UIScale")
					uiScale.Scale = 1.25
					uiScale.Parent = tag.odds
					tween(uiScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
					task.delay(0.3, function() uiScale:Destroy() end)
					sweep(tag.odds, 0.45)
					if data.onFinal then data.onFinal() end
				elseif data.onTick then
					data.onTick(math.clamp(elapsed / math.max(v2[#v2].at, 0.01), 0, 1))
				end
				i += 1
			end
			if i > #v2 then
				break
			end
			task.wait()
		end
	end)
	return tag
end

function AwakeningUI:TagOdds(text: string, flag: boolean?)
	local tag = self.tag
	if not tag then return end
	tag.odds.Text = text
	tag.oshadow.Text = text
	if flag then
		local uiScale = Instance.new("UIScale")
		uiScale.Scale = 1.25
		uiScale.Parent = tag.odds
		tween(uiScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		task.delay(0.3, function() uiScale:Destroy() end)
		sweep(tag.odds, 0.45)
	end
end

function AwakeningUI:TagTrack(vector: Vector2?, value: number?)
	local tag = self.tag
	if not tag or not vector then return end
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local y = tag.root.AbsoluteSize.Y
	local y2 = math.clamp(vector.Y - 6 * self.ui, (value or 0) + y, viewportSize.Y * 0.62)
	local x = math.clamp(vector.X, tag.root.AbsoluteSize.X * 0.3, viewportSize.X - tag.root.AbsoluteSize.X * 0.3)
	if not tag.pos then tag.pos = Vector2.new(x, y2) end
	tag.pos = tag.pos:Lerp(Vector2.new(x, y2), 0.35)
	tag.root.Position = UDim2.fromOffset(tag.pos.X, tag.pos.Y)
end

function AwakeningUI:BannerBottom()
	local banner = self.banner
	if not banner or not banner.root.Parent then
		local y = 0
		pcall(function() y = GuiService:GetGuiInset().Y end)
		return y
	end

	local holder = banner.wordT and banner.wordT.holder
	local y
	if holder then
		y = holder.AbsolutePosition.Y + holder.AbsoluteSize.Y
	else
		y = banner.root.AbsolutePosition.Y + banner.root.AbsoluteSize.Y
	end
	return y + 6 * self.ui
end

function AwakeningUI:ClearTag(value: number?)
	local tag = self.tag
	if not tag then return end
	self.tag = nil
	local duration = value or 0.22
	for _, descendant in ipairs(tag.root:GetDescendants()) do
		if descendant:IsA("TextLabel") then
			tween(descendant, duration, { TextTransparency = 1 })
		end
		if descendant:IsA("UIStroke") then
			tween(descendant, duration, { Transparency = 1 })
		end
	end
	task.delay(duration + 0.05, function() tag.root:Destroy() end)
end

function AwakeningUI:EdgeTint(backgroundColor: Color3, p: number, duration: number)
	local edge = self.edge
	edge.BackgroundColor3 = backgroundColor
	edge.BackgroundTransparency = 1 - p
	tween(edge, duration, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
end

function AwakeningUI:Ring(vector: Vector2, color: Color3, p: number, duration: number, value: number?)
	if not self.alive then return end
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromOffset(vector.X, vector.Y)
	frame.Size = UDim2.fromOffset(p * 0.08, p * 0.08)
	frame.BackgroundTransparency = 1
	frame.ZIndex = 22
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.Thickness = (value or 14) * self.ui
	uiStroke.Transparency = 0
	uiStroke.Parent = frame
	local clone = frame:Clone()
	clone.UIStroke.Color = white
	clone.UIStroke.Thickness = (value or 14) * 0.35 * self.ui
	frame.Parent = self.fxl
	clone.Parent = self.fxl
	for _, instance in ipairs({ frame, clone }) do
		tween(instance, duration, { Size = UDim2.fromOffset(p, p) }, Enum.EasingStyle.Quart)
		tween(
			instance.UIStroke,
			duration,
			{ Transparency = 1, Thickness = 1 },
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.In
		)
		task.delay(duration + 0.05, function() instance:Destroy() end)
	end
end

function AwakeningUI:Confetti(count: number, p)
	if not self.alive then return end
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local random = Random.new()
	for _ = 1, count do
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		local w = random:NextNumber(8, 16) * self.ui
		frame.Size = UDim2.fromOffset(w, w * random:NextNumber(0.4, 0.7))
		frame.BackgroundColor3 = colors[random:NextInteger(1, #colors)]
		frame.BorderSizePixel = 0
		frame.ZIndex = 29
		local vector, v

		if typeof(p) == "Vector2" then
			vector = p
			local angle = random:NextNumber(0, 2 * math.pi)
			local product = random:NextNumber(300, 900) * self.ui
			v = Vector2.new(math.cos(angle) * product, math.sin(angle) * product - 350 * self.ui)
		else
			vector = Vector2.new(random:NextNumber(0, viewportSize.X), random:NextNumber(-viewportSize.Y * 0.3, -10))
			v = Vector2.new(random:NextNumber(-60, 60), random:NextNumber(60, 220)) * self.ui
		end
		frame.Position = UDim2.fromOffset(vector.X, vector.Y)
		frame.Parent = self.fxl
		table.insert(self.conf, {
			f = frame, p = vector, v = v, r = random:NextNumber(0, 360), vr = random:NextNumber(-540, 540), age = 0, life = random:NextNumber(2.2, 3.4),
			flip = random:NextNumber(4, 10), w = w,
			kind = "c",
		})
	end
end

function AwakeningUI:Clovers(count: number)
	if not self.alive then return end
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local random = Random.new()
	for _ = 1, count do
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = "rbxassetid://123943967318800"
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		local w = random:NextNumber(22, 40) * self.ui
		imageLabel.Size = UDim2.fromOffset(w, w)
		imageLabel.ZIndex = 28
		local vector2 = Vector2.new(
			random:NextNumber(viewportSize.X * 0.05, viewportSize.X * 0.95),
			viewportSize.Y + 20
		)
		imageLabel.Position = UDim2.fromOffset(vector2.X, vector2.Y)
		imageLabel.Parent = self.fxl
		table.insert(self.conf, {
			f = imageLabel, p = vector2, v = Vector2.new(random:NextNumber(-80, 80), -random:NextNumber(500, 900))
				* self.ui,
			r = random:NextNumber(-30, 30),
			vr = random:NextNumber(-200, 200), age = 0, life = random:NextNumber(1.6, 2.4), w = w,
			kind = "k",
		})
	end
end

function AwakeningUI:_step(dt: number)
	if #self.conf == 0 then return end
	local v = 520 * self.ui
	for i = #self.conf, 1, -1 do
		local entry = self.conf[i]
		entry.age += dt
		if entry.age >= entry.life or not entry.f.Parent then
			entry.f:Destroy()
			table.remove(self.conf, i)
		else
			local v2 = if entry.kind == "c" then 1.6 else 0.6
			entry.v = entry.v * math.exp(-v2 * dt) + Vector2.new(0, v * dt * (entry.kind == "c" and 0.55 or 1))
			entry.p += entry.v * dt
			entry.r += entry.vr * dt
			entry.f.Position = UDim2.fromOffset(entry.p.X, entry.p.Y)
			entry.f.Rotation = entry.r
			if entry.kind == "c" then
				local cos = math.abs(math.cos(entry.age * entry.flip))
				entry.f.Size = UDim2.fromOffset(entry.w, entry.w * 0.6 * math.max(0.15, cos))
			end
			local clamped = math.clamp((entry.age - (entry.life - 0.4)) / 0.4, 0, 1)
			if entry.kind == "c" then
				entry.f.BackgroundTransparency = clamped
			else
				entry.f.ImageTransparency = clamped
			end
		end
	end
end

function AwakeningUI:Compress(vector: Vector2?, p: number)
	if not self.alive then return end
	if not self.cring then
		local compressRing = Instance.new("Frame")
		compressRing.Name = "CompressRing"
		compressRing.AnchorPoint = Vector2.new(0.5, 0.5)
		compressRing.BackgroundTransparency = 1
		compressRing.ZIndex = 23
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.5, 0)
		uiCorner.Parent = compressRing
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color = white
		uiStroke.Thickness = 6
		uiStroke.Parent = compressRing
		gradient(
			uiStroke,
			{ Color3.fromRGB(120, 220, 255), Color3.fromRGB(255, 140, 230), Color3.fromRGB(255, 230, 120) },
			0
		)
		compressRing.Parent = self.fxl
		self.cring = compressRing
	end
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local cring = self.cring
	if p <= 0 or not vector then
		cring.Visible = false
		return
	end
	cring.Visible = true
	local sum = math.max(viewportSize.X, viewportSize.Y) * 1.3 * (1 - p) ^ 1.6 + 18 * self.ui
	cring.Position = UDim2.fromOffset(vector.X, vector.Y)
	cring.Size = UDim2.fromOffset(sum, sum)
	cring.UIStroke.Thickness = (p * 10 + 5) * self.ui
	cring.UIStroke.Transparency = 0.6 - p * 0.55
	cring.Rotation = p * 400
	self.edge.BackgroundColor3 = white
	self.edge.BackgroundTransparency = 1 - p * 0.55
end
function AwakeningUI:EndCompress()
	if self.cring then
		self.cring:Destroy()
		self.cring = nil
	end
	self.edge.BackgroundTransparency = 1
end

function AwakeningUI:Final(data)
	local ui = self.ui
	local layout = data.layout
	local finalCard = Instance.new("Frame")
	finalCard.Name = "FinalCard"
	finalCard.BackgroundTransparency = 1
	finalCard.Size = UDim2.fromScale(1, 1)
	finalCard.ZIndex = 40
	finalCard.Parent = self.txt
	local final = { done = false, root = finalCard }
	local running = true

	local textLabel = label(
		finalCard,
		"Label",
		data.label,
		font,
		26 * ui,
		Color3.fromRGB(255, 236, 160),
		Color3.fromRGB(90, 40, 0),
		2.6
	)
	textLabel.Position = UDim2.fromScale(0.5, 0.072)
	textLabel.ZIndex = 42
	textLabel.TextTransparency = 1
	local uiStroke = textLabel:FindFirstChildOfClass("UIStroke")
	if uiStroke then uiStroke.Transparency = 1 end

	local textSize = 92 * ui
	local word = Instance.new("Frame")
	word.Name = "Word"
	word.AnchorPoint = Vector2.new(0.5, 0.5)
	word.Position = UDim2.fromScale(0.5, 0.165)
	word.Size = UDim2.new(1, 0, 0, textSize * 1.1)
	word.BackgroundTransparency = 1
	word.ZIndex = 42
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0, -2 * ui)
	uiListLayout.Parent = word
	word.Parent = finalCard
	local list = {}
	local rarity = data.rarity
	local len = #rarity
	for i = 1, len do
		local text = rarity:sub(i, i)
		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.LayoutOrder = i
		frame.AutomaticSize = Enum.AutomaticSize.X
		frame.Size = UDim2.fromOffset(0, textSize)
		frame.ZIndex = 42
		local textLabel2 = Instance.new("TextLabel")
		textLabel2.BackgroundTransparency = 1
		textLabel2.FontFace = font
		textLabel2.TextSize = textSize
		textLabel2.Text = text
		textLabel2.AutomaticSize = Enum.AutomaticSize.X
		textLabel2.Size = UDim2.fromOffset(0, textSize)
		textLabel2.TextColor3 = white
		textLabel2.TextTransparency = 1
		textLabel2.ZIndex = 43
		local uiStroke2 = Instance.new("UIStroke")
		uiStroke2.Color = data.stroke
		uiStroke2.Thickness = textSize * 0.075
		uiStroke2.LineJoinMode = Enum.LineJoinMode.Round
		uiStroke2.Transparency = 1
		uiStroke2.Parent = textLabel2
		local g = gradient(textLabel2, data.rarityColors, 90)
		g.Offset = Vector2.new(0, 0)
		local uiScale = Instance.new("UIScale")
		uiScale.Scale = 1
		uiScale.Parent = textLabel2
		textLabel2.Parent = frame
		frame.Parent = word
		table.insert(list, { l = textLabel2, s = uiStroke2, sc = uiScale, g = g })
	end

	local textLabel2 = label(finalCard, "Odds", "", font, 46 * ui, white, color, 3.6)
	textLabel2.Position = UDim2.fromScale(0.5, 0.268)
	textLabel2.ZIndex = 42
	local uiGradient = gradient(textLabel2, { white, Color3.fromRGB(255, 236, 170) }, 90)

	local bottom = Instance.new("Frame")
	bottom.Name = "Bottom"
	bottom.AnchorPoint = Vector2.new(0.5, 1)
	bottom.Position = UDim2.fromScale(0.5, layout.cardY)
	bottom.Size = UDim2.fromOffset(900, 150)
	bottom.BackgroundTransparency = 1
	bottom.Visible = false
	bottom.ZIndex = 42
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = layout.ui
	uiScale.Parent = bottom
	bottom.Parent = finalCard

	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.55)
	frame.Size = UDim2.fromScale(0.95, 1.25)
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	frame.BackgroundTransparency = 0.5
	frame.BorderSizePixel = 0
	frame.ZIndex = 41
	local uiGradient2 = Instance.new("UIGradient")
	uiGradient2.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.28, 0.2),
		NumberSequenceKeypoint.new(0.72, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	uiGradient2.Parent = frame
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame
	frame.Parent = bottom
	local function chipRow(yOffset: number)
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.new(0.5, 0, 0, yOffset)
		frame.Size = UDim2.new(1, 0, 0, 40)
		frame.BackgroundTransparency = 1
		frame.ZIndex = 43
		local uiListLayout = Instance.new("UIListLayout")
		uiListLayout.FillDirection = Enum.FillDirection.Horizontal
		uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		uiListLayout.Padding = UDim.new(0, 10)
		uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		uiListLayout.Parent = frame
		frame.Parent = bottom
		return frame
	end
	local function newBadge(parent, layoutOrder)
		local textLabel = Instance.new("TextLabel")
		textLabel.LayoutOrder = layoutOrder
		textLabel.Size = UDim2.fromOffset(62, 24)
		textLabel.BackgroundColor3 = Color3.fromRGB(255, 60, 130)
		textLabel.FontFace = font3
		textLabel.Text = "NEW!"
		textLabel.TextSize = 15
		textLabel.TextColor3 = white
		textLabel.ZIndex = 45
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.5, 0)
		uiCorner.Parent = textLabel
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color = Color3.fromRGB(110, 10, 50)
		uiStroke.Thickness = 2
		uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		uiStroke.Parent = textLabel
		textLabel.Parent = parent
		return textLabel
	end
	local function tagPill(parent, layoutOrder, text, colors, color, new)
		local frame = Instance.new("Frame")
		frame.LayoutOrder = layoutOrder
		frame.AutomaticSize = Enum.AutomaticSize.X
		frame.Size = UDim2.fromOffset(0, 36)
		frame.BackgroundColor3 = Color3.fromRGB(20, 14, 34)
		frame.BackgroundTransparency = 0.1
		frame.ZIndex = 43
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.5, 0)
		uiCorner.Parent = frame
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Thickness = 2.5
		uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		uiStroke.Color = white
		uiStroke.Parent = frame
		gradient(uiStroke, colors, 0)
		local uiPadding = Instance.new("UIPadding")
		uiPadding.PaddingLeft = UDim.new(0, 14)
		uiPadding.PaddingRight = UDim.new(0, if new then 6 else 14)
		uiPadding.Parent = frame
		local uiListLayout = Instance.new("UIListLayout")
		uiListLayout.FillDirection = Enum.FillDirection.Horizontal
		uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		uiListLayout.Padding = UDim.new(0, 8)
		uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		uiListLayout.Parent = frame
		local textLabel = Instance.new("TextLabel")
		textLabel.BackgroundTransparency = 1
		textLabel.FontFace = font
		textLabel.TextSize = 24
		textLabel.Text = text
		textLabel.TextColor3 = white
		textLabel.AutomaticSize = Enum.AutomaticSize.X
		textLabel.Size = UDim2.fromOffset(0, 30)
		textLabel.LayoutOrder = 1
		textLabel.ZIndex = 44
		local uiStroke2 = Instance.new("UIStroke")
		uiStroke2.Color = color
		uiStroke2.Thickness = 2
		uiStroke2.Parent = textLabel
		gradient(textLabel, colors, 0)
		textLabel.Parent = frame
		if new then newBadge(frame, 2) end
		frame.Parent = parent
		return frame
	end
	local frame2 = chipRow(14)
	if data.sizeDef then
		tagPill(frame2, 1, data.sizeDef.text, data.sizeDef.colors, data.sizeDef.stroke, data.sizeDef.new)
	end
	if data.visualDef then
		tagPill(frame2, 2, data.visualDef.text, data.visualDef.colors, data.visualDef.stroke, data.visualDef.new)
	end
	local textLabel3 = label(bottom, "NameShadow", data.name, font2, 54, color)
	textLabel3.Position = UDim2.new(0.5, 3, 0, 63)
	textLabel3.TextTransparency = 0.4
	textLabel3.ZIndex = 43
	local textLabel4 = label(bottom, "Name", data.name, font2, 54, white, data.nameStroke or color, 4.5)
	textLabel4.Position = UDim2.new(0.5, 0, 0, 60)
	textLabel4.ZIndex = 44
	gradient(textLabel4, data.nameColors, 90)
	local frame3 = chipRow(114)
	local frame4 = Instance.new("Frame")
	frame4.LayoutOrder = 1
	frame4.AutomaticSize = Enum.AutomaticSize.X
	frame4.Size = UDim2.fromOffset(0, 42)
	frame4.BackgroundColor3 = Color3.fromRGB(12, 34, 14)
	frame4.BackgroundTransparency = 0.12
	frame4.ZIndex = 43
	local uiCorner2 = Instance.new("UICorner")
	uiCorner2.CornerRadius = UDim.new(0.5, 0)
	uiCorner2.Parent = frame4
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.Color = color2
	uiStroke2.Thickness = 2.5
	uiStroke2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke2.Parent = frame4
	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingLeft = UDim.new(0, 22)
	uiPadding.PaddingRight = UDim.new(0, 22)
	uiPadding.Parent = frame4
	local textLabel5 = Instance.new("TextLabel")
	textLabel5.BackgroundTransparency = 1
	textLabel5.FontFace = font2
	textLabel5.TextSize = 32
	textLabel5.TextColor3 = color2
	textLabel5.Text = data.incomeFinal or ""
	textLabel5.AutomaticSize = Enum.AutomaticSize.X
	textLabel5.Size = UDim2.fromScale(0, 1)
	textLabel5.ZIndex = 44
	local uiStroke3 = Instance.new("UIStroke")
	uiStroke3.Color = Color3.fromRGB(8, 40, 6)
	uiStroke3.Thickness = 2.5
	uiStroke3.Parent = textLabel5
	textLabel5.Parent = frame4
	frame4.Visible = (data.incomeFinal or "") ~= ""
	frame4.Parent = frame3
	if data.speciesNew then newBadge(frame3, 2) end

	if data.preview then
		local textLabel6 = label(
			finalCard,
			"PreviewTag",
			"TEST PREVIEW - NOT AWARDED",
			font3,
			14 * ui,
			Color3.fromRGB(255, 110, 110),
			Color3.fromRGB(60, 0, 0),
			1.5
		)
		textLabel6.AnchorPoint = Vector2.new(1, 0)
		textLabel6.Position = UDim2.fromScale(0.98, 0.075)
	end

	task.spawn(function()
		tween(textLabel, 0.3, { TextTransparency = 0 })
		if uiStroke then
			tween(uiStroke, 0.3, { Transparency = 0 })
		end
		local uiScale2 = Instance.new("UIScale")
		uiScale2.Scale = 0.6
		uiScale2.Parent = textLabel
		tween(uiScale2, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		task.wait(0.3)

		local duration = math.clamp(0.75 / math.max(len, 1), 0.07, 0.11)
		for i, item in ipairs(list) do
			if not running then return end
			item.l.TextTransparency = 0
			item.s.Transparency = 0
			item.sc.Scale = 1.9
			tween(item.sc, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
			if data.onLetter then data.onLetter(i, len) end
			task.wait(duration)
		end
		if not running then return end

		for i, item in ipairs(list) do
			item.sc.Scale = 1.22
			tween(item.sc, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
			task.delay(0.02 * i, function()
				if item.l.Parent then sweep(item.l, 0.45) end
			end)
		end
		if data.onWord then data.onWord() end

		task.spawn(function()
			local startTime = os.clock()
			while running and finalCard.Parent do
				local elapsed = os.clock() - startTime
				for i, item in ipairs(list) do
					item.l.Position = UDim2.fromOffset(0, math.sin(elapsed * 3.2 - i * 0.55) * 3 * ui)
					item.g.Offset = Vector2.new(0, math.sin(elapsed * 2 + i * 0.4) * 0.12)
				end
				task.wait()
			end
		end)
		task.wait(0.35)

		local odds = data.odds
		if type(odds) == "number" then
			local startTime = os.clock()
			local lastText = ""
			local uiScale3 = Instance.new("UIScale")
			uiScale3.Scale = 0.7
			uiScale3.Parent = textLabel2
			tween(uiScale3, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
			while running do
				local progress = (os.clock() - startTime) / 1.5
				local text = countText(1, odds, progress)
				if text ~= lastText then
					lastText = text
					textLabel2.Text = text
					if data.onTick then data.onTick(math.clamp(progress, 0, 1)) end
				end
				if progress >= 1 then
					break
				end
				task.wait()
			end
			if not running then return end
			textLabel2.Text = AwakeningConfig.OneIn(odds)
			uiScale3.Scale = 1.3
			tween(uiScale3, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
			uiGradient.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 214, 90))
			sweep(textLabel2, 0.55)
			if data.onOdds then data.onOdds() end
			task.wait(0.3)
		end
		if not running then return end

		bottom.Visible = true
		uiScale.Scale = layout.ui * 0.7
		tween(uiScale, 0.4, { Scale = layout.ui }, Enum.EasingStyle.Back)
		task.delay(0.15, function()
			if textLabel4.Parent then sweep(textLabel4, 0.6) end
		end)
		if
			frame4.Visible
			and type(data.incomeValue) == "number"
			and data.incomeValue > 0
			and data.incomeValue < math.huge
			and data.countText
		then
			if data.onIncome then data.onIncome() end
			local startTime = os.clock()

			while running do
				local progress = (os.clock() - startTime) / 0.8
				if progress >= 1 then
					break
				end
				textLabel5.Text = data.countText(data.incomeValue, progress)
				task.wait()
			end
			if not running then return end
			textLabel5.Text = data.incomeFinal
			local uiScale3 = Instance.new("UIScale")
			uiScale3.Scale = 1.15
			uiScale3.Parent = frame4
			tween(uiScale3, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
			sweep(textLabel5, 0.45)
			if data.onIncomeLand then data.onIncomeLand() end
		end
		final.done = true

		while running and finalCard.Parent do
			task.wait(2.6)
			if running and finalCard.Parent then
				sweep(textLabel4, 0.7)
				for i, item in ipairs(list) do
					task.delay(0.03 * i, function()
						if item.l.Parent then sweep(item.l, 0.5) end
					end)
				end
			end
		end
	end)
	function final.Busy(): boolean
		return not final.done
	end
	function final.Destroy()
		running = false
		finalCard:Destroy()
	end
	self.final = final
	return final
end

function AwakeningUI:Shrink()
	if not self.root then return end
	for _, descendant in ipairs(self.root:GetDescendants()) do
		if descendant:IsA("TextLabel") then
			tween(descendant, 0.25, { TextTransparency = 1 })
		end
		if descendant:IsA("UIStroke") then
			tween(descendant, 0.25, { Transparency = 1 })
		end
		if descendant:IsA("ImageLabel") then
			tween(descendant, 0.25, { ImageTransparency = 1 })
		end
	end
end

function AwakeningUI:Destroy()
	self.alive = false
	if self.loop then
		self.loop:Disconnect()
		self.loop = nil
	end
	if self.banner and self.banner.loop then self.banner.loop:Disconnect() end
	if self.final then pcall(self.final.Destroy) end
	if self.root then self.root:Destroy() end
end

return AwakeningUI