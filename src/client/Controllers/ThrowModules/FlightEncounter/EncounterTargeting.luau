local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FlightEncounterConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FlightEncounterConfig"))
local EncounterOutcome = require(script.Parent:WaitForChild("EncounterOutcome"))
local EggMutationLooks = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EggMutationLooks"))

local color = Color3.fromRGB(18, 18, 22)

local HuntEncounterConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("HuntEncounterConfig"))
local Labels = HuntEncounterConfig.Labels

local targeting = HuntEncounterConfig.Targeting or { Glide = 0.12, Dwell = 0.05, LabelFade = 0.09 }

local font = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Regular)
local color2 = Color3.fromRGB(16, 14, 10)

local result
local function assets()
	if result == nil then
		local success, result2 = pcall(function()
			return require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("TutorialGuideAssets", 3))
		end)
		result = if success and result2 then result2 else false
	end
	return result or nil
end
local function smooth(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - value * 2)
end

local EncounterTargeting = {}
EncounterTargeting.__index = EncounterTargeting

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end

function EncounterTargeting.new(eggs, index: number, onPick, p)
	local self = setmetatable({}, EncounterTargeting)
	self.allLabels = type(p) == "table" and p.allLabels == true
	self.eggs = eggs
	self.index = index
	self.onPick = onPick
	self.active = false
	self.alpha = 0
	self.box = nil
	self.pulseAt = -math.huge
	self.labelAt = os.clock()
	self.mouseStart = UserInputService:GetMouseLocation()
	self.mouseMoved = false
	self.mouseSeen = false
	self.moveConn = UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then self.mouseSeen = true end
	end)

	local gui = new("ScreenGui", {
		Name = "EggEncounterTargeting", ResetOnSpawn = false, IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, DisplayOrder = 35, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	self.gui = gui
	local root = new("Frame", {
		Name = "Box",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
	}, gui)
	self.root = root
	self.arms = {}

	for _, v in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
		for i = 1, 2 do
			for j = 1, 2 do
				local frame = new("Frame", {
					BackgroundColor3 = if i == 1 then color else Color3.new(1, 1, 1), BorderSizePixel = 0,
					AnchorPoint = Vector2.new(v[1], v[2]), Position = UDim2.fromScale(v[1], v[2]), ZIndex =
						if i == 1 then 2 else 3,
				}, root)
				new("UICorner", { CornerRadius = UDim.new(0, if i == 1 then 4 else 3) }, frame)
				table.insert(self.arms, { f = frame, axis = j, ink = i == 1, c = v })
			end
		end
	end
	local label = new("TextLabel", {
		Name = "Rarity", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(300, 40),
		Font = Enum.Font.FredokaOne, TextScaled = true, TextColor3 = Color3.new(1, 1, 1),
		Text = "",
		ZIndex = 4,
	}, gui)
	self.labelStroke = new("UIStroke", { Color = color, Thickness = 3, LineJoinMode = Enum.LineJoinMode.Round }, label)
	self.labelGrad = new("UIGradient", { Rotation = 90 }, label)
	self.labelScale = new("UIScale", { Scale = 1 }, label)
	self.label = label
	local mut = new("TextLabel", {
		Name = "Mutation", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(300, 26),
		Font = Enum.Font.FredokaOne, TextScaled = true, TextColor3 = Color3.new(1, 1, 1),
		Text = "",
		ZIndex = 4,
		Visible = false,
	}, gui)
	self.mutStroke = new("UIStroke", { Color = color, Thickness = 2.5, LineJoinMode = Enum.LineJoinMode.Round }, mut)
	self.mutGrad = new("UIGradient", { Rotation = 90 }, mut)
	self.mut = mut
	if self.allLabels then
		self.small = {}
		for i, egg in ipairs(eggs) do
			local text, v, v2, v3 = EncounterOutcome.RarityStyle(egg.rarity or "Common")
			local label2 = new("TextLabel", {
				Name = "Rarity" .. i, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(10, 10),
				Font = Enum.Font.FredokaOne, TextScaled = true, TextColor3 = Color3.new(1, 1, 1), TextTransparency = 1, ZIndex = 3,
				Text = (egg.special and "✦ " or "") .. string.upper(text) .. (egg.special and " ✦" or ""),
			}, gui)
			new("UIGradient", { Rotation = 90, Color = ColorSequence.new(v2, v) }, label2)
			local stroke = new("UIStroke", {
				Color = v3:Lerp(color, 0.55),
				Thickness = 2,
				LineJoinMode = Enum.LineJoinMode.Round,
				Transparency = 1,
			}, label2)
			self.small[i] = { label = label2, stroke = stroke, y = nil }
		end
	end
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	self:_setLabel()
	self:_render(0)
	return self
end

function EncounterTargeting:_setLabel()
	local egg = self.eggs[self.index]
	local text, v, v2, v3 = EncounterOutcome.RarityStyle(egg and egg.rarity or "Common")
	self.label.Text = string.upper(text)
	self.labelGrad.Color = ColorSequence.new(v2, v)
	self.labelStroke.Color = v3:Lerp(color, 0.55)
	local text2 = egg and EggMutationLooks.DisplayName(egg.look, egg.size)

	if egg and egg.special then
		self.mut.Text = "✦ SPECIAL ENCOUNTER" .. (if text2 then " • " .. string.upper(text2) else "") .. " ✦"
		self.mutGrad.Rotation = 90
		self.mutGrad.Color = ColorSequence.new(Color3.fromRGB(255, 249, 220), Color3.fromRGB(255, 200, 70))
		self.mutStroke.Color = Color3.fromRGB(70, 42, 6)
		self.mut.Visible = true
	elseif text2 then
		self.mut.Text = (egg.hunt and "★ " or "") .. string.upper(text2) .. (egg.hunt and " EGG ★" or "")
		local labelColor = EggMutationLooks.LabelColor(egg.look) or Color3.new(1, 1, 1)
		if egg.look == "Rainbow" then
			local colorSequenceKeypoints = {}
			for i = 0, 4 do
				table.insert(
					colorSequenceKeypoints,
					ColorSequenceKeypoint.new(i / 4, Color3.fromHSV(i / 4 * 0.8, 0.45, 1))
				)
			end
			self.mutGrad.Rotation = 0
			self.mutGrad.Color = ColorSequence.new(colorSequenceKeypoints)
		else
			self.mutGrad.Rotation = 90
			self.mutGrad.Color = ColorSequence.new(Color3.new(1, 1, 1):Lerp(labelColor, 0.35), labelColor)
		end
		local hue, saturation, value = labelColor:ToHSV()
		self.mutStroke.Color = Color3.fromHSV(hue, math.min(1, saturation + 0.2), value * 0.3):Lerp(color, 0.5)
		self.mut.Visible = true
	else
		self.mut.Visible = false
	end
	self.labelAt = os.clock()
end

function EncounterTargeting:SetHint(text: string)
	if self.hint or not self.gui then return end
	local label = new("TextLabel", {
		Name = "Hint", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), FontFace = font, TextScaled = true,
		TextColor3 = Color3.new(1, 1, 1), Text = text, TextTransparency = 1, ZIndex = 5, Size = UDim2.fromOffset(10, 10),
	}, self.gui)
	local stroke = new("UIStroke", {
		Color = color2,
		Thickness = 2.5,
		LineJoinMode = Enum.LineJoinMode.Round,
		Transparency = 1,
	}, label)
	self.hint = { label = label, stroke = stroke, t0 = os.clock() }
end

function EncounterTargeting:SetTutorial(arrowIndex: number)
	if self.tut or not self.gui then return end
	pcall(function() return UserInputService.PreferredInput end)
	local text
	if FlightEncounterConfig.IsTouch() then
		text = "Swipe to browse • Tap an egg to pick"
	elseif require(game:GetService("ReplicatedStorage").Shared.PadKit).On() then
		text = ("Pick it and press %s!"):format(require(game:GetService("ReplicatedStorage").Shared.PadKit).Name(Enum.KeyCode.ButtonA))
	else
		text = "Click the egg!"
	end
	local assets2 = assets()
	local arrow
	if assets2 and assets2.Arrow then
		arrow = new("ImageLabel", {
			Name = "TutorialArrow", BackgroundTransparency = 1, Image = assets2.Arrow, ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 1), ImageTransparency = 1, ZIndex = 6, Size = UDim2.fromOffset(10, 10),
		}, self.gui)
	end
	local title = new("TextLabel", {
		Name = "TutorialText", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), FontFace = font, RichText = true, TextScaled = true,
		TextColor3 = Color3.new(1, 1, 1), TextTransparency = 1, ZIndex = 6, Size = UDim2.fromOffset(10, 10),
		Text = '<font color="#FFD23C">Mutated</font> eggs are more valuable! Choose the <font color="#FFD23C">best</font> one!',
	}, self.gui)
	local tst = new(
		"UIStroke",
		{ Color = color2, Thickness = 3, LineJoinMode = Enum.LineJoinMode.Round, Transparency = 1 },
		title
	)
	local sub = new("TextLabel", {
		Name = "TutorialHint", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), FontFace = font, TextScaled = true,
		TextColor3 = Color3.fromRGB(246, 248, 255), TextTransparency = 1, ZIndex = 6, Size = UDim2.fromOffset(10, 10),
		Text = text,
	}, self.gui)
	local sst = new("UIStroke", {
		Color = color2,
		Thickness = 2.5,
		LineJoinMode = Enum.LineJoinMode.Round,
		Transparency = 1,
	}, sub)
	self.tut = {
		arrowIndex = arrowIndex,
		arrow = arrow,
		aspect = assets2 and assets2.ArrowAspect or 1,
		title = title,
		tst = tst,
		sub = sub,
		sst = sst,
		t0 = os.clock(),
	}
end

function EncounterTargeting:_hideHelp()
	if self.hint then
		local hint = self.hint
		pcall(function()
			local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			game:GetService("TweenService"):Create(hint.label, tweenInfo, { TextTransparency = 1 }):Play()
			game:GetService("TweenService"):Create(hint.stroke, tweenInfo, { Transparency = 1 }):Play()
		end)
		task.delay(0.16, function()
			if hint.label then hint.label.Visible = false end
		end)
	end
	if self.tut then
		if self.tut.arrow then self.tut.arrow.Visible = false end
		self.tut.title.Visible = false
		self.tut.sub.Visible = false
	end
end

function EncounterTargeting:_renderHelp(
	options,
	x: number,
	y: number,
	clamped: number,
	yOffset: number,
	p: number,
	value: number?
)
	if self.confirmed or not self.hint and not self.tut then return end

	local maxValue
	local sum = 0
	local count = 0
	for _, option in pairs(options or {}) do
		local sum2 = option[2] + option[4] / 2
		if not maxValue or sum2 > maxValue then maxValue = sum2 end
		sum += option[1]
		count += 1
	end
	local v = maxValue or y * 0.72
	local xOffset = if count > 0 then math.clamp(sum / count, x * 0.3, x * 0.7) else x / 2
	local now = os.clock()
	if self.hint then
		local hint = self.hint
		local clamped2 = math.clamp(y * 0.05, 16, 34)
		local product = smooth((now - hint.t0 - 0.35) / 0.3) * self.alpha
		local yOffset2 = math.min(v + clamped * 8, y - clamped2 - y * 0.03)
			+ (1 - product) * 6 * clamped
			+ math.sin(now * 3.2) * 1.6 * clamped
		hint.label.Size = UDim2.fromOffset(clamped2 * 15, clamped2 * 0.85)
		hint.label.Position = UDim2.fromOffset(xOffset, yOffset2)
		hint.label.TextTransparency = 1 - 0.95 * product
		hint.stroke.Transparency = 1 - 0.9 * product
		hint.stroke.Thickness = math.max(1.8, clamped2 * 0.09)
	end
	local tut = self.tut
	if tut then
		local product = smooth((now - tut.t0 - 0.25) / 0.35) * self.alpha

		local yOffset2 = math.clamp(y * 0.045, 16, 40)
		local yOffset3 = yOffset2 * 0.8
		local yOffset4 = math.min(v + clamped * 8, y - (yOffset2 + yOffset3 + 2) - y * 0.025)
			+ (1 - product) * 8 * clamped
		local xOffset2 = math.min(x * 0.94, yOffset2 * 26)
		tut.title.Size = UDim2.fromOffset(xOffset2, yOffset2)
		tut.title.Position = UDim2.fromOffset(x / 2, yOffset4)
		tut.title.TextTransparency = 1 - product
		tut.tst.Transparency = 1 - product
		tut.tst.Thickness = math.max(2, yOffset2 * 0.095)
		local product2 = smooth((now - tut.t0 - 0.55) / 0.35) * self.alpha
		tut.sub.Size = UDim2.fromOffset(yOffset3 * 8, yOffset3)
		tut.sub.Position = UDim2.fromOffset(x / 2, yOffset4 + yOffset2 + 2 + math.sin(now * 3.2) * 1.4 * clamped)
		tut.sub.TextTransparency = 1 - product2
		tut.sst.Transparency = 1 - product2
		tut.sst.Thickness = math.max(1.8, yOffset3 * 0.1)

		local option = options and options[tut.arrowIndex]
		if tut.arrow and option then
			local clamped2 = math.clamp(yOffset * 1.9, 40, 92)
			local difference = option[2] - option[4] / 2
			local v2 = difference - option[4] * 0.42 - clamped * 2
			if self.index == tut.arrowIndex then
				local difference2 = option[2] - option[4] * (0.5 + FlightEncounterConfig.BracketPad) - clamped * 4 - p
				v2 = math.min(
					v2,
					difference2
						- clamped * 5
						- yOffset
						- (if self.mut.Visible then yOffset * 0.62 + clamped else 0)
						- clamped * 3
				)
			end
			if tut.bottom then
				tut.bottom = tut.bottom + (v2 - tut.bottom) * (1 - math.exp(-(value or 0.016) / 0.07))
			else
				tut.bottom = v2
			end
			local product3 = math.abs(math.sin(now * 3.6)) * 5 * clamped
			local yOffset5 = math.max(tut.bottom - product3, clamped2 + y * 0.04)
			local v3 = math.sin(now * 3.6 * 2) * 0.05 + 1
			tut.arrow.Size = UDim2.fromOffset(clamped2 * tut.aspect * v3, clamped2 * v3)
			tut.arrow.Position = UDim2.fromOffset(option[1], yOffset5)
			tut.arrow.ImageTransparency = 1 - product
		elseif tut.arrow then
			tut.arrow.ImageTransparency = 1
		end
	end
end

function EncounterTargeting:SetIndex(index: number, flag: boolean?)
	if index == self.index or not self.eggs[index] then return end
	self.index = index
	self:_setLabel()
	if not flag and self.onSwitch then self.onSwitch(index) end
end

local function project(model, shell, allLabels: boolean?)
	if not model or not model.Parent then return nil end
	local currentCamera = Workspace.CurrentCamera
	local cframe, vector

	if shell and shell.Parent then
		cframe = shell.CFrame
		vector = shell.Size
	else
		cframe, vector = model:GetBoundingBox()
	end

	if allLabels then
		local x = math.max(vector.X, vector.Z)
		cframe = CFrame.new(cframe.Position)
		vector = Vector3.new(x, vector.Y, x)
	end
	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	local flag = false
	for _, v in ipairs({ -0.5, 0.5 }) do
		for _, v2 in ipairs({ -0.5, 0.5 }) do
			for _, v3 in ipairs({ -0.5, 0.5 }) do
				local viewportPoint = currentCamera:WorldToViewportPoint((
					cframe
					* CFrame.new(vector.X * v, vector.Y * v2, vector.Z * v3)
				).Position)
				if viewportPoint.Z > 0 then
					flag = true
					minX = math.min(minX, viewportPoint.X)
					maxX = math.max(maxX, viewportPoint.X)
					minY = math.min(minY, viewportPoint.Y)
					maxY = math.max(maxY, viewportPoint.Y)
				end
			end
		end
	end
	if not flag then return nil end
	return { (minX + maxX) / 2, (minY + maxY) / 2, maxX - minX, maxY - minY }
end
EncounterTargeting.Project = project

function EncounterTargeting:Rects()
	local result = {}
	for i, egg in ipairs(self.eggs) do
		result[i] = project(egg.model, egg.shell, self.allLabels)
	end
	return result
end

function EncounterTargeting:_pick(vector: Vector2, items, flag: boolean)
	local v, minValue = self.index, math.huge
	local sum = 0
	local count = 0
	for i, item in pairs(items) do
		local sum2 = math.abs(vector.X - item[1]) + math.abs(vector.Y - item[2]) * 0.35
		if sum2 < minValue then
			v = i
			minValue = sum2
		end
		if items[i + 1] then
			sum += math.abs(items[i + 1][1] - item[1])
			count += 1
		end
	end
	if not flag or v == self.index or not items[self.index] then return v end
	local item = items[self.index]
	local sum2 = math.abs(vector.X - item[1]) + math.abs(vector.Y - item[2]) * 0.35
	local product = FlightEncounterConfig.Hysteresis * (if count > 0 then sum / count else 100)
	return if minValue < sum2 - product then v else self.index
end

function EncounterTargeting:_screenOrder(items)
	local keys = {}
	for key in pairs(items) do
		table.insert(keys, key)
	end
	table.sort(keys, function(a, b) return items[a][1] < items[b][1] end)
	local list = {}
	for i = 2, #keys do
		table.insert(list, math.abs(items[keys[i]][1] - items[keys[i - 1]][1]))
	end
	table.sort(list)
	local item = if #list > 0 then list[math.ceil(#list / 2)] else 120
	return keys, math.clamp(item * 0.55, 26, 90)
end

function EncounterTargeting:_hit(vector: Vector2, items, p: number)
	local foundKey
	local minValue = math.huge
	for k, item in pairs(items) do
		local v = math.max(item[3] * FlightEncounterConfig.HitPadding * p, FlightEncounterConfig.HitMinPx * p) / 2
		local v2 = math.max(item[4] * FlightEncounterConfig.HitPadding * p, FlightEncounterConfig.HitMinPx * p) / 2
		local x = math.abs(vector.X - item[1])
		local y = math.abs(vector.Y - item[2])
		if v >= x and v2 >= y then
			local sum = x / v + y / v2
			if sum < minValue then
				foundKey = k
				minValue = sum
			end
		end
	end
	return foundKey
end

function EncounterTargeting:SetActive(active: boolean)
	if active == self.active then return end
	self.active = active
	if active then
		ContextActionService:BindActionAtPriority(
			"EggEncounterTarget",
			function(_, userInputState, input)
				return self:_onInput(userInputState, input)
			end,
			false,
			Enum.ContextActionPriority.High.Value + 100,
			Enum.UserInputType.MouseButton1,
			Enum.UserInputType.Touch,
			Enum.KeyCode.ButtonA,
			Enum.KeyCode.ButtonR2,
			Enum.KeyCode.DPadLeft,
			Enum.KeyCode.DPadRight,
			Enum.KeyCode.Left,
			Enum.KeyCode.Right,
			Enum.KeyCode.A,
			Enum.KeyCode.D
		)
	else
		ContextActionService:UnbindAction("EggEncounterTarget")
	end
end

function EncounterTargeting:_onInput(userInputState, input)
	if not self.active then return Enum.ContextActionResult.Pass end

	if input.UserInputType == Enum.UserInputType.Touch then
		local guiInset = GuiService:GetGuiInset()
		local touch0 = Vector2.new(input.Position.X, input.Position.Y) + guiInset
		if userInputState == Enum.UserInputState.Begin then
			if self.touchIo then return Enum.ContextActionResult.Sink end
			self.touchIo = input
			local x = touch0.X
			self.touch0 = touch0
			self.touchLastX = x
			self.touchAcc = 0
			self.touchMoved = false
			local foundKey = self:_hit(touch0, self:Rects(), FlightEncounterConfig.TouchRadiusMul)
			if foundKey then self:SetIndex(foundKey) end
		elseif input == self.touchIo then
			if userInputState == Enum.UserInputState.Change then
				if not self.touchMoved and (touch0 - self.touch0).Magnitude > 10 then
					self.touchMoved = true
				end
				if self.touchMoved then
					local result = self:Rects()
					local result2, v = self:_screenOrder(result)
					self.touchAcc += touch0.X - self.touchLastX
					local index = table.find(result2, self.index)
					if index then
						while v <= self.touchAcc and result2[index + 1] do
							self.touchAcc -= v
							index += 1
							self:SetIndex(result2[index])
						end
						while self.touchAcc <= -v and result2[index - 1] do
							self.touchAcc += v
							index -= 1
							self:SetIndex(result2[index])
						end
						if
							not result2[index + 1] and self.touchAcc > 0
							or not result2[index - 1] and self.touchAcc < 0
						then
							self.touchAcc = 0
						end
					else
						local index2 = self:_pick(touch0, result, false)
						if index2 then self:SetIndex(index2) end
						self.touchAcc = 0
					end
				end
				self.touchLastX = touch0.X
			else
				local touchMoved = self.touchMoved
				self.touchIo = nil
				if userInputState == Enum.UserInputState.End and not touchMoved then
					local foundKey = self:_hit(touch0, self:Rects(), FlightEncounterConfig.TouchRadiusMul)
					if foundKey then
						self:SetIndex(foundKey, true)
						self:Confirm("tap")
					end
				end
			end
		end
		return Enum.ContextActionResult.Sink
	end
	if userInputState ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Sink end
	local keyCode = input.KeyCode
	if keyCode == Enum.KeyCode.DPadLeft or keyCode == Enum.KeyCode.Left or keyCode == Enum.KeyCode.A then
		self:SetIndex(math.max(1, self.index - 1))
		return Enum.ContextActionResult.Sink
	elseif keyCode == Enum.KeyCode.DPadRight or keyCode == Enum.KeyCode.Right or keyCode == Enum.KeyCode.D then
		self:SetIndex(math.min(#self.eggs, self.index + 1))
		return Enum.ContextActionResult.Sink
	end
	local result = self:Rects()
	if input.UserInputType == Enum.UserInputType.Touch then
		local guiInset = GuiService:GetGuiInset()
		local vector = Vector2.new(input.Position.X, input.Position.Y) + guiInset
		local index = self:_hit(vector, result, FlightEncounterConfig.TouchRadiusMul)
			or self:_pick(vector, result, false)
		self:SetIndex(index, true)
		self:Confirm("tap")
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		local mouseLocation = UserInputService:GetMouseLocation()
		local foundKey = self:_hit(mouseLocation, result, 1)
		if foundKey then self:SetIndex(foundKey, true) end
		self:Confirm("click")
	else
		self:Confirm("gamepad")
	end
	return Enum.ContextActionResult.Sink
end

function EncounterTargeting:Confirm(p: string)
	if self.confirmed then return end
	self.confirmed = true
	self:_hideHelp()
	self:SetActive(false)
	self.pulseAt = os.clock()
	if self.onPick then task.spawn(self.onPick, self.index, p) end
end

function EncounterTargeting:Update(value: number, p: number)
	if not self.gui then return end
	local result = self:Rects()

	if self.active and not self.confirmed and self.mouseSeen and FlightEncounterConfig.IsMouse() then
		local mouseLocation = UserInputService:GetMouseLocation()
		if not self.mouseMoved and (mouseLocation - self.mouseStart).Magnitude > 4 then
			self.mouseMoved = true
		end

		local flag = self.lastHover == nil or (mouseLocation - self.lastHover).Magnitude > 1.5
		if flag then self.lastHover = mouseLocation end
		if self.mouseMoved and (flag or self.pendingIdx ~= nil) then
			self.pendingIdx = nil
			self:SetIndex(self:_pick(mouseLocation, result, true))
		end
	end

	self.alpha += (p - self.alpha) * (1 - math.exp(-value / 0.06))
	self:_render(value, result)
end

function EncounterTargeting:_render(value: number, options)
	local option = options and options[self.index]
	local currentCamera = Workspace.CurrentCamera
	local y = currentCamera and currentCamera.ViewportSize.Y or 720
	local clamped = math.clamp(y / 900, 0.7, 1.35)
	if option then
		local v = 1 + FlightEncounterConfig.BracketPad * 2
		local box = { option[1], option[2], option[3] * v + clamped * 8, option[4] * v + clamped * 8 }
		if self.box then
			local remaining = 1 - math.exp(-value / (FlightEncounterConfig.GlideTime / 3))
			local remaining2 = if self.allLabels then 1 - math.exp(-value / (targeting.Glide / 2)) else remaining
			self.box[1] += (box[1] - self.box[1]) * remaining
			self.box[2] += (box[2] - self.box[2]) * remaining
			self.box[3] += (box[3] - self.box[3]) * remaining2
			self.box[4] += (box[4] - self.box[4]) * remaining2
		else
			self.box = box
		end
	end

	local box = self.box
	if not box then
		self.gui.Enabled = false
		return
	end
	self.gui.Enabled = self.alpha > 0.01

	local progress = (os.clock() - self.pulseAt) / FlightEncounterConfig.PulseTime
	local remaining = if progress >= 0 and progress < 1 then 1 - math.sin(progress * math.pi) * 0.16 else 1
	local v = (1 - math.clamp(self.alpha, 0, 1)) * 0.18 + 1
	local xOffset, yOffset = box[3] * remaining * v, box[4] * remaining * v
	self.root.Position = UDim2.fromOffset(box[1], box[2])
	self.root.Size = UDim2.fromOffset(xOffset, yOffset)
	local clamped2 = math.max(14, math.min(xOffset, yOffset) * FlightEncounterConfig.BracketLen)
	local clamped3 = math.max(
		4,
		FlightEncounterConfig.BracketThick * clamped * (progress >= 0 and progress < 1 and 1.25 or 1)
	)
	local clamped4 = math.max(2, FlightEncounterConfig.BracketInk * clamped)
	local backgroundTransparency = 1 - self.alpha
	for _, arm in ipairs(self.arms) do
		if arm.ink then
			arm.f.Size = if arm.axis == 1
				then UDim2.fromOffset(clamped2 + clamped4 * 2, clamped3 + clamped4 * 2)
				else UDim2.fromOffset(clamped3 + clamped4 * 2, clamped2 + clamped4 * 2)
			arm.f.Position = UDim2.new(arm.c[1], (arm.c[1] * 2 - 1) * clamped4, arm.c[2], (arm.c[2] * 2 - 1) * clamped4)
			arm.f.BackgroundTransparency = 1 - (1 - backgroundTransparency) * 0.92
		else
			arm.f.Size =
				if arm.axis == 1 then UDim2.fromOffset(clamped2, clamped3) else UDim2.fromOffset(clamped3, clamped2)
			arm.f.BackgroundTransparency = backgroundTransparency
		end
	end

	local yOffset2 = math.clamp(y * 0.052, 26, 54)
	local progress2 = math.clamp((os.clock() - self.labelAt) / FlightEncounterConfig.LabelFadeIn, 0, 1)
	local yOffset3 = box[2] - yOffset / 2 - clamped4 - clamped * 5
	if self.mut.Visible then
		local yOffset4 = yOffset2 * 0.62
		self.mut.Size = UDim2.fromOffset(yOffset4 * 9, yOffset4)
		self.mut.Position = UDim2.fromOffset(box[1], yOffset3)
		self.mut.TextTransparency = 1 - self.alpha * progress2
		self.mutStroke.Transparency = 1 - self.alpha * progress2
		yOffset3 -= yOffset4 + clamped * 1
	end
	self.label.Size = UDim2.fromOffset(yOffset2 * 7, yOffset2)
	self.label.Position = UDim2.fromOffset(box[1], yOffset3)
	self.label.TextTransparency = 1 - self.alpha * progress2
	self.labelStroke.Transparency = 1 - self.alpha * progress2
	self.labelStroke.Thickness = math.max(2.5, clamped * 3.2)

	local v2 = (1 - (1 - progress2) ^ 3) * 0.15 + 0.85
	self.labelScale.Scale = v2 + (if progress >= 0 and progress < 1 then math.sin(progress * math.pi) * 0.12 else 0)
	if options then
		self:_renderHelp(
			options,
			currentCamera and currentCamera.ViewportSize.X or 1280,
			y,
			clamped,
			yOffset2,
			clamped4,
			value
		)
	end
	if self.small and options then
		self:_renderAll(options, y, clamped, yOffset3, yOffset2, value)
	end
end

function EncounterTargeting:_renderAll(
	options,
	y: number,
	clamped: number,
	yOffset: number,
	yOffset2: number,
	value: number?
)
	local yOffset3 = math.clamp(y * Labels.Size, Labels.Min, Labels.Max)
	local list = {}
	local remaining = 1 - math.exp(-(value or 0.016) / (targeting.LabelFade / 3))
	for k, v in pairs(self.small) do
		local option = options[k]

		v.a = (v.a or 0) + ((k == self.index and 0 or 1) - (v.a or 0)) * remaining
		if option then
			local w = yOffset3 * math.max(4.2, utf8.len(v.label.Text) or 6) * 0.56
			table.insert(list, {
				i = k,
				s = v,
				x = option[1],
				y = option[2] - option[4] / 2 - clamped * 3,
				w = w,
				sel = k == self.index,
			})
		else
			v.label.TextTransparency = 1
			v.stroke.Transparency = 1
			v.y = nil
		end
	end

	local box = self.box
	local v

	if box then
		v = {
			x = box[1],
			w = yOffset2 * 5.5,
			y0 = yOffset - yOffset2 * (self.mut.Visible and 1.7 or 1),
			y1 = box[2] - box[4] / 2,
		}
	else
		v = nil
	end
	table.sort(list, function(a, b) return a.y > b.y end)
	local list2 = {}
	for _, item in ipairs(list) do
		local v2 = item.y
		for _ = 1, if item.sel then 0 else 8 do
			local flag = false
			local clone = table.clone(list2)
			if v then table.insert(clone, { x = v.x, w = v.w, y0 = v.y0, y1 = v.y1 }) end
			for _, v3 in ipairs(clone) do
				if math.abs(v3.x - item.x) < (v3.w + item.w) / 2 and v2 > v3.y0 - Labels.Gap then
					local difference = v2 - yOffset3
					if difference < v3.y1 + Labels.Gap then
						v2 = v3.y0 - Labels.Gap
						flag = true
					end
				end
			end
			if not flag then
				break
			end
		end
		local s = item.s
		s.y = if s.y then s.y + (v2 - s.y) * (1 - math.exp(-(value or 0.016) / 0.05)) else v2
		if not item.sel then
			table.insert(list2, { x = item.x, w = item.w, y0 = s.y - yOffset3, y1 = s.y })
		end
		s.label.Size = UDim2.fromOffset(item.w, yOffset3)
		s.label.Position = UDim2.fromOffset(item.x, s.y)
		local product = self.alpha * Labels.DimAlpha * s.a
		s.label.TextTransparency = 1 - product
		s.stroke.Transparency = 1 - product
		s.stroke.Thickness = math.max(1.8, yOffset3 * 0.1)
	end
end

function EncounterTargeting:Destroy()
	self:SetActive(false)
	if self.moveConn then
		self.moveConn:Disconnect()
		self.moveConn = nil
	end
	if self.gui then
		self.gui:Destroy()
		self.gui = nil
	end
end

return EncounterTargeting