local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HuntEncounterConfig = require(Shared:WaitForChild("HuntEncounterConfig"))
local FlightEncounterConfig = require(Shared:WaitForChild("FlightEncounterConfig"))
local EggMutationLooks = require(Shared:WaitForChild("EggMutationLooks"))
require(Shared:WaitForChild("HudStyle"))
local UIKit = require(Shared:WaitForChild("UIKit"))
local parent = script.Parent.Parent
local flightEncounter = parent:WaitForChild("FlightEncounter")
local RarityAura = require(flightEncounter:WaitForChild("RarityAura"))
local EncounterOutcome = require(flightEncounter:WaitForChild("EncounterOutcome"))
local StrikeEgg = require(script.Parent:WaitForChild("StrikeEgg"))
local HuntShine = require(script.Parent:WaitForChild("HuntShine"))
local success, result = pcall(function() return require(parent:WaitForChild("AmbientEggs", 2)) end)
if not success then result = nil end

local HuntScope = {}
HuntScope.__index = HuntScope

local newVector2 = Vector2.new
local color = Color3.fromRGB(18, 18, 22)
local white = Color3.new(1, 1, 1)

local clamp = math.clamp
local exp = math.exp
local max = math.max
local min = math.min
local abs = math.abs
local function smooth(alpha)
	alpha = clamp(alpha, 0, 1)
	return alpha * alpha * (3 - 2 * alpha)
end
local function outc(value: number): number
	return 1 - (1 - clamp(value, 0, 1)) ^ 3
end
local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end
local function flat(vector: Vector3)
	local vector3 = Vector3.new(vector.X, 0, vector.Z)
	return if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, -1)
end
local function rayDown(vector: Vector3, filterDescendantsInstances)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	raycastParams.IgnoreWater = true
	local raycastResult = Workspace:Raycast(vector + Vector3.new(0, 80, 0), -Vector3.new(0, 200, 0), raycastParams)
	return raycastResult and raycastResult.Position or nil
end

local commons = {
	Common = { 0.16, 0.5 },
	Rare = { 0.26, 0.6 },
	Epic = { 0.32, 0.65 },
	Legendary = { 0.4, 0.7 },
	Mythic = { 0.48, 0.75 },
	Secret = { 0.5, 0.8 },
	Divine = { 0.52, 0.85 },
	Cosmic = { 0.6, 0.95 },
}
local everies = { Epic = 3.2, Legendary = 2.4, Mythic = 2, Secret = 1.7, Divine = 1.5, Cosmic = 1.25 }
local colorSequences = {}
local function loopOf(text: string, p, p2: number)
	local colorSequence = colorSequences[text]
	if colorSequence then return colorSequence end
	local colorSequences2 = table.create(180)
	for i = 0, 179 do
		local colorSequenceKeypoints = table.create(7)
		for j = 0, 6 do
			colorSequenceKeypoints[j + 1] = ColorSequenceKeypoint.new(j / 6, HuntShine.col(p, j / 6 * p2 - i / 180))
		end
		colorSequences2[i + 1] = ColorSequence.new(colorSequenceKeypoints)
	end
	colorSequences[text] = colorSequences2
	return colorSequences2
end
local numberSequence = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.38, 1),
	NumberSequenceKeypoint.new(0.49, 0.05),
	NumberSequenceKeypoint.new(0.53, 0.05),
	NumberSequenceKeypoint.new(0.64, 1),
	NumberSequenceKeypoint.new(1, 1),
})

function HuntScope.new(ctx)
	local self = setmetatable({}, HuntScope)
	self.ctx = ctx
	local data = ctx.data
	local eggs = data.Eggs
	local len = #eggs
	self.n = len
	self.default = data.Default or math.ceil(len / 2)
	self.calm = GuiService.ReducedMotionEnabled
	local fwd = flat(ctx.fwd)
	local unit = fwd:Cross(Vector3.yAxis).Unit
	self.fwd = fwd
	self.right = unit
	local instance = ReplicatedStorage:FindFirstChild(FlightEncounterConfig.EggTemplates or "WorldEggsV2")
		or ReplicatedStorage:FindFirstChild("WorldEggsV2")
	local model = instance
		and (instance:FindFirstChild(tostring(ctx.worldId) .. "_Egg") or instance:FindFirstChild("Meadow_Egg"))
	assert(model and model:IsA("Model"), "no egg template")
	local scale = model:GetScale()
	local _, size = model:GetBoundingBox()
	local v = if tonumber(model:GetAttribute("SizeRefH")) then model:GetAttribute("SizeRefH") * scale else size.Y
	local v2 = max(size.X, size.Z) / 2

	local baseH = StrikeEgg.BASE_H * StrikeEgg.WorldScale(StrikeEgg.SizeScale.Normal, ctx.worldId)
	local eggScale = HuntEncounterConfig.EggScale
	if type(eggScale) == "table" then
		baseH *= clamp((tonumber(eggScale.TargetNormalH) or 3.8) / max(0.1, baseH), 1, tonumber(eggScale.Max) or 2)
	end
	self.baseH = baseH
	local formation = HuntEncounterConfig.Formation
	local scaledBaseH = clamp(baseH / 3.8, 1, 1.8)
	local v3 = min(formation.Spacing * scaledBaseH, (formation.MaxHalfWidth or 22) / max(1, math.floor(len / 2)))
	local float = HuntEncounterConfig.Float
	local random = Random.new(os.clock() * 1000)
	local clone = table.clone(ctx.ignore or {})
	table.insert(clone, ctx.folder)
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then table.insert(clone, player.Character) end
	end
	local effects = Workspace:FindFirstChild("Effects")
	if effects then table.insert(clone, effects) end
	self.eggs = {}

	local hero = self.default
	if not data.Tutorial and not eggs[hero].hunt then
		local dict = {
			Common = 1,
			Uncommon = 2,
			Rare = 3,
			Epic = 4,
			Legendary = 5,
			Mythic = 6,
			Secret = 7,
			Divine = 8,
			Cosmic = 9,
			Eternal = 10,
		}
		local function score(egg)
			return (dict[egg.rarity or ""] or dict[egg.tier or ""] or 1) * 100 + (dict[egg.tier or ""] or 1)
		end
		for i, egg in ipairs(eggs) do
			if score(egg) > score(eggs[hero]) then
				hero = i
			end
		end
	end
	self.hero = hero
	local maxValue = 0
	for i, egg in ipairs(eggs) do
		if i ~= hero then
			maxValue = max(maxValue, baseH * EggMutationLooks.ScaleOf(egg.look, egg.size))
		end
	end
	local max2 = max(
		baseH * EggMutationLooks.ScaleOf(eggs[hero].look, eggs[hero].size) * (FlightEncounterConfig.MainBoost or 1.25),
		min(maxValue * 1.2, baseH * 3.2)
	)

	if len <= 3 then
		local maxValue2 = 0
		for i, egg in ipairs(eggs) do
			if i ~= hero then
				maxValue2 = max(maxValue2, min(baseH * EggMutationLooks.ScaleOf(egg.look, egg.size), max2 * 0.8))
			end
		end
		v3 = max(v3, (max2 + maxValue2) * v2 / v * 1.12)
	end
	for default, egg in ipairs(eggs) do
		local difference = (if default == hero then self.default elseif default == self.default then hero else default)
			- self.default
		local back = difference % 2 ~= 0 and len > 3
		local product = baseH * EggMutationLooks.ScaleOf(egg.look, egg.size)
		local h = if default == hero then max2 else min(product, max2 * 0.8)
		local r = v2 * h / v
		local v4
		if len > 3 and difference ~= 0 then
			v4 = math.sign(difference) * clamp(v2 * max2 / v + 1.6 - v3 * 0.8, 0, 4)
		else
			v4 = 0
		end
		local vector = ctx.G
			+ self.right * (difference * v3 + v4 + random:NextNumber(-formation.JitterLat, formation.JitterLat))
			+ fwd
				* (
					(if back then formation.BackDepth * scaledBaseH else 0)
					+ random:NextNumber(-formation.JitterDepth, formation.JitterDepth) * 0.5
				)
		local ground = rayDown(vector, clone) or Vector3.new(vector.X, ctx.G.Y, vector.Z)
		local modelClone = model:Clone()
		for _, descendant in ipairs(modelClone:GetDescendants()) do
			if descendant:IsA("LuaSourceContainer") then
				descendant:Destroy()
			elseif descendant:IsA("BasePart") then
				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.CanQuery = false
				descendant.CanTouch = false
				descendant.LocalTransparencyModifier = 1
			end
		end
		modelClone:ScaleTo(scale * h / v)
		local cframe = CFrame.Angles(0, math.rad(random:NextNumber(-formation.Yaw, formation.Yaw)), 0)
			* CFrame.lookAt(Vector3.zero, -fwd).Rotation
		modelClone:PivotTo(CFrame.new(ground) * cframe)
		local cframe2, size2 = modelClone:GetBoundingBox()
		local y = modelClone:GetPivot().Position.Y - (cframe2.Position.Y - size2.Y / 2)
		local cframe3 = CFrame.new(ground + Vector3.yAxis * y) * cframe
		modelClone:PivotTo(cframe3)
		modelClone.Parent = ctx.folder

		local mid = cframe3:PointToObjectSpace(modelClone:GetBoundingBox().Position)
		local parts = {}
		for _, part in ipairs(modelClone:GetDescendants()) do
			if part:IsA("BasePart") then table.insert(parts, part) end
		end
		local look = EggMutationLooks.Apply(modelClone, egg.look, r, h)
		local shell = modelClone:FindFirstChild("Shell")
		local egg2 = {
			i = default, d = egg, model = modelClone, parts = parts, look = look, shell = shell, H = h, R = r, ground = ground, pivot = cframe3,
			mid = mid, scale0 = modelClone:GetScale(),
			lift = (float.Min + (float.Max - float.Min) * random:NextNumber()) * clamp(h / 4.5, 0.8, 1.8)
				+ (if back then float.BackExtra else 0),
			back = back, period = random:NextNumber(float.BobPeriod[1], float.BobPeriod[2]), phase = random:NextNumber(0, 2 * math.pi),
			sway = math.rad(float.Sway) * random:NextNumber(0.6, 1), spin = math.rad(float.Spin)
				* random:NextNumber(0.5, 1),
			dodge = egg.special == true or egg.top == true, dodgeAmp = HuntEncounterConfig.Dodge.Amp * formation.Spacing, dodgePh = random:NextNumber(0, 2 * math.pi),
			alpha = 0,
			mfx = 0.6,
			labelOn = false,
		}

		local v5
		if egg.special then
			v5 = HuntEncounterConfig.SpecialAuraLevel
		else
			v5 = HuntEncounterConfig.AuraLevel[egg.tier or ""] or 0
		end
		local rarityStyle, color, v6 = EncounterOutcome.RarityStyle(egg.rarity or "Common")
		egg2.color = color
		if shell and v5 > 0 then
			local success, result2 = pcall(RarityAura.new, shell, h, r, v5, color)
			if success then egg2.aura = result2 end
		end
		self:_label(egg2, rarityStyle or egg.rarity or "Common", v6 or color)
		self.eggs[default] = egg2
	end

	self.hidden = {}
	if result and result.Eggs then
		local success, result2 = pcall(result.Eggs, tostring(ctx.worldId))
		if success and type(result2) == "table" then
			for _, v4 in ipairs(result2) do
				if v4.model and (v4.cframe.Position - ctx.G).Magnitude < 90 then
					pcall(result.Claim, v4.model, self)
					self.claimed = self.claimed or {}
					table.insert(self.claimed, v4.model)
					for _, part in ipairs(v4.parts or {}) do
						if part.Parent then
							self.hidden[part] = part.LocalTransparencyModifier
							part.LocalTransparencyModifier = 1
						end
					end
				end
			end
		end
	end
	self:_brackets()
	self.index = self.default
	self.alpha = 0
	return self
end

function HuntScope:_label(egg, p: string, color2: Color3)
	local uiScale = self.ctx.uiScale or 1
	local text = tostring(p)
	local fontSize = max(14, 33 * uiScale)
	local label = new("Frame", {
		Name = "EggLabel",
		BackgroundTransparency = 1,
		AnchorPoint = newVector2(0.5, 1),
		Size = UDim2.fromOffset(10, fontSize * 1.12),
		Visible = false,
		ZIndex = 12,
	}, self.ctx.gui)
	local function line(text: string, textSize: number, zIndex: number, thickness: number)
		local textLabel = new("TextLabel", {
			BackgroundTransparency = 1,
			Font = Enum.Font.FredokaOne,
			Text = text,
			TextSize = textSize,
			TextColor3 = white,
			AnchorPoint = newVector2(0.5, 1),
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromOffset(420 * uiScale, textSize * 1.12),
			ZIndex = zIndex,
		}, label)
		return
			textLabel,
			new("UIStroke", { Color = color, Thickness = thickness, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
	end

	egg.l1, egg.s1 = line(string.upper(text), fontSize, 13, max(1.8, 3.2 * uiScale))
	local common = commons[text] or commons.Common
	egg.loop = loopOf(text, HuntShine.Rarity[text] or HuntShine.of(color2), common[2])
	egg.turn, egg.ph = common[1], egg.i * 0.137 % 1
	egg.g1 = new("UIGradient", { Rotation = 12, Color = egg.loop[1] }, egg.l1)
	if everies[text] and not self.calm then
		local gl = new("TextLabel", {
			Name = "Glint",
			BackgroundTransparency = 1,
			Font = Enum.Font.FredokaOne,
			Text = egg.l1.Text,
			TextSize = fontSize,
			TextColor3 = white,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 14,
		}, egg.l1)
		local g2 = new("UIGradient", { Rotation = 20, Transparency = numberSequence, Offset = newVector2(-1.2, 0) }, gl)
		local every = everies[text]
		egg.gl = gl
		egg.g2 = g2
		egg.every = every
	end
	local text2 = EggMutationLooks.DisplayName(egg.d.look, egg.d.size)
	egg.l2, egg.s2 = line(if text2 then string.upper(text2) else "", max(11, 21 * uiScale), 13, max(1.6, 2.6 * uiScale))
	local labelColor = EggMutationLooks.LabelColor(egg.d.look) or white
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(labelColor:Lerp(white, 0.6), labelColor) }, egg.l2)
	egg.l2.TextTransparency, egg.s2.Transparency = 1, 1
	egg.off = clamp(15 / fontSize, 0.66, 0.92)
	local lsc = new("UIScale", { Scale = egg.off }, label)
	egg.label = label
	egg.lsc = lsc
	local small = max(11, 21 * uiScale)
	egg.big = fontSize
	egg.small = small
	egg.w = game:GetService("TextService")
		:GetTextSize(egg.l1.Text, fontSize, Enum.Font.FredokaOne, newVector2(4000, 4000)).X
	egg.a1, egg.a2, egg.up = 0, 0, 0
end

function HuntScope:_labels(p: number)
	local currentCamera = Workspace.CurrentCamera
	local viewportSize = currentCamera.ViewportSize
	local uiScale = self.ctx.uiScale or 1
	local now = os.clock()
	local eggs = {}
	for i, egg in ipairs(self.eggs) do
		local box, v = self:_box(i, currentCamera)
		local v2 = egg.labelOn and box ~= nil and not egg.gone and box.X > -60 and box.X < viewportSize.X + 60
		if v2 then
			local flag = i == self.index
			local v3 = flag and egg.l2.Text ~= ""
			local remaining = 1 - exp(-p / 0.07)
			egg.lsc.Scale += ((flag and 1 or egg.off) - egg.lsc.Scale) * remaining
			local v4 = if self.picked then (if flag then 1 else 0) elseif flag then 1 else 0.9
			egg.a1 += (v4 - egg.a1) * remaining
			egg.a2 += ((if v3 then v4 else 0) - egg.a2) * remaining
			local scale = egg.lsc.Scale

			egg.l1.Position = UDim2.new(0.5, 0, 1, -egg.small * 1.05 * egg.a2)
			egg.lx, egg.ly, egg.lw, egg.lh = box.X, box.Y - v.Y - ((flag and 9 or 2) + 6) * uiScale, egg.w * scale, (egg.big + (if v3 then egg.small else 0)) * scale
			table.insert(eggs, egg)
		else
			if egg.label.Visible then egg.label.Visible = false end
			egg.a1, egg.a2 = 0, 0
		end
	end

	local index = self.index
	table.sort(eggs, function(a, b)
		return if (a.i == index) ~= (b.i == index) then a.i == index else a.ly > b.ly
	end)
	for i, egg in ipairs(eggs) do
		local ly = egg.ly
		for _ = 1, 3 do
			local flag = false
			for j = 1, i - 1 do
				local egg2 = eggs[j]
				if
					abs(egg.lx - egg2.lx) < (egg.lw + egg2.lw) / 2 + 8 * uiScale
					and ly > egg2.yy - egg2.lh - 3 * uiScale
					and ly - egg.lh < egg2.yy + 3 * uiScale
				then
					ly = egg2.yy - egg2.lh - 4 * uiScale
					flag = true
				end
			end
			if not flag then
				break
			end
		end
		egg.yy = max(ly, egg.lh + 6)
		local difference = egg.yy - egg.ly
		egg.up = if egg.label.Visible then egg.up + (difference - egg.up) * (1 - exp(-p / 0.06)) else difference
		egg.label.Visible = true
		egg.label.Position = UDim2.fromOffset(
			clamp(egg.lx, egg.lw / 2 + 6, viewportSize.X - egg.lw / 2 - 6),
			egg.ly + egg.up
		)
		egg.l1.TextTransparency, egg.s1.Transparency = 1 - egg.a1, 1 - egg.a1
		egg.l2.TextTransparency, egg.s2.Transparency = 1 - egg.a2, 1 - egg.a2

		local st = if self.calm then 1 else math.floor((now * egg.turn + egg.ph) % 1 * 180) + 1
		if st ~= egg.st then
			egg.st = st
			egg.g1.Color = egg.loop[st]
		end
		if egg.gl then
			local v = (now + egg.ph * egg.every) % egg.every / 0.45
			egg.gl.TextTransparency = if v < 1 then 1 - egg.a1 else 1
			if v < 1 then egg.g2.Offset = newVector2(-0.75 + 1.5 * v, 0) end
		end
	end
end

function HuntScope:_brackets()
	local uiScale = self.ctx.uiScale or 1
	local root = new("Frame", {
		Name = "HuntScope",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 20,
	}, self.ctx.gui)
	self.ui = { root = root, brackets = {} }
	local v = 30 * uiScale
	local clamped = max(3.5, 6 * uiScale)
	for i = 1, 4 do
		local flag = i == 2 or i == 3
		local flag2 = i == 3 or i == 4
		local frame = new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(v, v),
			AnchorPoint = newVector2(if flag then 1 else 0, if flag2 then 1 else 0),
			ZIndex = 22,
		}, root)
		local h = new("Frame", {
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, clamped),
			Position = UDim2.fromScale(0, if flag2 then 1 else 0),
			AnchorPoint = newVector2(0, if flag2 then 1 else 0),
			ZIndex = 22,
		}, frame)
		local frame2 = new("Frame", {
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			Size = UDim2.new(0, clamped, 1, 0),
			Position = UDim2.fromScale(if flag then 1 else 0, 0),
			AnchorPoint = newVector2(if flag then 1 else 0, 0),
			ZIndex = 22,
		}, frame)
		for _, parent in ipairs({ h, frame2 }) do
			new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, parent)
			new("UIStroke", { Color = color, Thickness = max(1.6, 2.2 * uiScale) }, parent)
		end
		self.ui.brackets[i] = { frame = frame, h = h, v = frame2 }
	end
end

function HuntScope:_bar(): number
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local yOffset = clamp(viewportSize.Y * 0.135, 46, 64)
	local bar = new("Frame", {
		Name = "TouchBar",
		BackgroundTransparency = 1,
		AnchorPoint = newVector2(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -max(8, viewportSize.Y * 0.03)),
		Size = UDim2.fromOffset(yOffset * 6, yOffset),
		ZIndex = 30,
	}, self.ui.root)
	local function btn(text, xOffset, xOffset2, colors, callback)
		local button = UIKit.Button(bar, {
			size = UDim2.fromOffset(xOffset2, yOffset - 6),
			position = UDim2.fromOffset(xOffset, 0),
			colors = colors,
			text = text,
			textSize = yOffset * 0.42,
			z = 31,
			name = "Btn",
			noLip = false,
		})

		local lastTime = 0
		local function fire()
			if os.clock() - lastTime > 0.12 then
				lastTime = os.clock()
				callback()
			end
		end
		button.hit.InputBegan:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
			then
				fire()
			end
		end)
		table.insert(self.zones, { o = button.holder, fn = fire })
		return button
	end
	self.zones = {}
	btn("<", 0, yOffset * 1.25, UIKit.C.Grey, function() self:_step(-1) end)
	btn("STRIKE", yOffset * 1.45, yOffset * 3.1, UIKit.C.Green, function() self:Confirm("button") end)
	btn(">", yOffset * 4.75, yOffset * 1.25, UIKit.C.Grey, function() self:_step(1) end)
	self.bar = bar
	return yOffset
end

function HuntScope:_teach(tutorial)
	local uiScale = max(0.75, self.ctx.uiScale or 1)
	local TutorialGuideAssets
	pcall(function() TutorialGuideAssets = require(Shared:WaitForChild("TutorialGuideAssets")) end)

	local isTouch = FlightEncounterConfig.IsTouch()
	pcall(function() return UserInputService.PreferredInput end)
	local text
	if isTouch and not require(game:GetService("ReplicatedStorage").Shared.PadKit).On() then
		text = "Tap the egg!"
	elseif require(game:GetService("ReplicatedStorage").Shared.PadKit).On() then
		text = ("Pick it and press %s!"):format(require(game:GetService("ReplicatedStorage").Shared.PadKit).Name(Enum.KeyCode.ButtonA))
	else
		text = "Click the egg!"
	end
	local tut = { i = tutorial.Arrow, t = 0 }
	if TutorialGuideAssets and TutorialGuideAssets.Arrow then
		tut.arrow = new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = TutorialGuideAssets.Arrow,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = newVector2(0.5, 1),
			ZIndex = 26,
		}, self.ui.root)
		tut.asp = TutorialGuideAssets.ArrowAspect or 0.8
	end
	local v = if self.bar then self.bar.Position.Y.Offset - self.bar.Size.Y.Offset - 6 else uiScale * -22
	local function say(text, p, p2, thickness)
		local textLabel = new("TextLabel", {
			BackgroundTransparency = 1,
			RichText = true,
			Font = Enum.Font.FredokaOne,
			Text = text,
			TextSize = p,
			TextColor3 = white,
			AnchorPoint = newVector2(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, v + p2),
			Size = UDim2.new(1, -20, 0, p * 1.15),
			ZIndex = 26,
		}, self.ui.root)
		new("UIStroke", { Color = color, Thickness = thickness, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
		new("UITextSizeConstraint", { MaxTextSize = p }, textLabel)
		return textLabel
	end
	tut.a = say(
		'<font color="#FFD23C">Mutated</font> eggs are more valuable! Choose the <font color="#FFD23C">best</font> one!',
		uiScale * 31,
		uiScale * -30,
		3
	)
	tut.b = say(text, uiScale * 24, 0, 2.6)
	self.tut = tut
end

function HuntScope:Center(key: number): Vector3
	local egg = self.eggs[key]
	local ratio = egg.model:GetScale() / egg.scale0
	return (egg.model:GetPivot() * CFrame.new(egg.mid * ratio)).Position
end

function HuntScope:Contact(key: number, vector3: Vector3)
	local egg = self.eggs[key]
	local position = self:Center(key)
	local v = vector3 - position
	if v.Magnitude < 0.001 then return position end
	v = v.Unit
	local v2, v3 = egg.R * 0.92, egg.H * 0.48
	local v4 = 1 / math.sqrt((v.X * v.X + v.Z * v.Z) / (v2 * v2) + v.Y * v.Y / (v3 * v3))
	return position + v * v4
end

function HuntScope:_box(key: number, currentCamera): (Vector2?, Vector2)
	local egg = self.eggs[key]
	local viewportPoint = currentCamera:WorldToViewportPoint(self:Center(key))
	if viewportPoint.Z <= 0.5 then return nil, newVector2() end
	local ratio = currentCamera.ViewportSize.Y
		/ (math.tan(math.rad(currentCamera.FieldOfView / 2)) * 2)
		/ viewportPoint.Z
	return newVector2(viewportPoint.X, viewportPoint.Y), newVector2(egg.R * ratio, egg.H * 0.5 * ratio)
end

function HuntScope:_clear(p: number)
	self.front = self.front or {}
	self.lookIn = (self.lookIn or 0) - p
	if self.lookIn <= 0 then
		self.lookIn = 0.4
		local zones = workspace:FindFirstChild("Zones")
		for _, instance in ipairs(zones and zones:GetChildren() or {}) do
			local decorEggs = instance:FindFirstChild("DecorEggs")
			for _, model in ipairs(decorEggs and decorEggs:GetChildren() or {}) do
				if not self.front[model] and model:IsA("Model") then
					local vector = model:GetPivot().Position - self.ctx.G
					if not (vector.Magnitude > 150 or vector:Dot(self.fwd) > 4) then
						local parts = {}
						for _, part in ipairs(model:GetDescendants()) do
							if part:IsA("BasePart") and not self.hidden[part] then
								table.insert(parts, part)
							end
						end
						self.front[model] = { a = 0, parts = parts }
					end
				end
			end
		end
	end

	for _, v in pairs(self.front) do
		if v.a < 1 then
			v.a = math.min(1, v.a + p / 0.2)
			for _, part in ipairs(v.parts) do
				if part.Parent then part.LocalTransparencyModifier = v.a end
			end
		end
	end
end

function HuntScope:Update(p: number, alpha: number?)
	if self.dead then return end
	if alpha then self.alpha = alpha end
	if self.alpha > 0.02 then self:_clear(p) end
	local float = HuntEncounterConfig.Float
	local dodge = HuntEncounterConfig.Dodge
	local now = os.clock()
	for i, egg in ipairs(self.eggs) do
		if not egg.gone and egg.model.Parent then
			local lift, lat, tilt

			if egg.frozen then
				lift = egg.frozen.lift
				lat = egg.frozen.lat
				tilt = egg.frozen.tilt
			else
				local angle = 2 * math.pi / egg.period * now + egg.phase
				lift = egg.lift
					+ float.BobAmp
						* clamp(egg.H / 4.5, 0.8, 1.8)
						* (math.sin(angle) + math.sin(2.3 * angle + 1.1) * 0.18)
				lat = if egg.dodge then egg.dodgeAmp * math.sin(2 * math.pi / dodge.Period * now + egg.dodgePh) else 0
				tilt = CFrame.Angles(
					egg.sway * math.sin(angle * 0.71 + 0.6),
					egg.spin * math.sin(angle * 0.37 + 0.3),
					egg.sway * 0.8 * math.sin(angle * 0.53 + 2.1)
				)
				egg.cur = { lift = lift, lat = lat, tilt = tilt }
			end
			if egg.liftMul then lift *= egg.liftMul end

			local product = (1 - smooth(self.alpha)) * (egg.H * 0.6 + lift)
			local cframe = CFrame.new(0, egg.H * 0.45, 0)
			local cframe2 = CFrame.new(self.right * lat + Vector3.yAxis * (lift - product))
				* egg.pivot
				* cframe
				* tilt
				* cframe:Inverse()
			if egg.push then cframe2 = CFrame.new(egg.push) * cframe2 end
			if egg.override then cframe2 = egg.override end
			egg.model:PivotTo(cframe2)
			local alpha2 = self.alpha * (egg.fade or 1)
			if abs(alpha2 - egg.alpha) > 0.001 then
				egg.alpha = alpha2
				for _, part in ipairs(egg.parts) do
					part.LocalTransparencyModifier = 1 - alpha2
				end
			end
			local mutationFx = HuntEncounterConfig.MutationFx
			local default = if egg.d.special then 1 else mutationFx.ByTier[egg.d.tier or ""] or mutationFx.Default
			if self.active and self.index == i then default = max(default, mutationFx.Targeted) end
			egg.mfx += (default - egg.mfx) * (1 - exp(-p / 0.12))
			if egg.look then pcall(egg.look.Update, egg.look, p, alpha2 * egg.mfx) end
			if egg.aura then pcall(egg.aura.Update, egg.aura, p, alpha2) end
		end
	end
	if not self.active and not self.picked then self:_labels(p) end
end

local valuesByKey = {}
for _, key in ipairs({ "DPadLeft", "Left", "A", "Q", "ButtonL1" }) do
	valuesByKey[Enum.KeyCode[key]] = -1
end
for _, key in ipairs({ "DPadRight", "Right", "D", "E", "ButtonR1" }) do
	valuesByKey[Enum.KeyCode[key]] = 1
end
for _, key in ipairs({ "ButtonA", "ButtonR2", "Space", "Return" }) do
	valuesByKey[Enum.KeyCode[key]] = 0
end

function HuntScope:Begin(window: number)
	if self.active or self.picked then return end
	self.active = true
	self.window = window
	self.elapsed = 0
	self.ui.root.Visible = true
	for _, egg in ipairs(self.eggs) do
		egg.labelOn = true
	end
	if FlightEncounterConfig.IsTouch() then self:_bar() end
	local tutorial = self.ctx.data.Tutorial
	if tutorial and tutorial.Arrow and self.eggs[tutorial.Arrow] then self:_teach(tutorial) end
	self.mouse0 = UserInputService:GetMouseLocation()
	local keys = {}
	for key in pairs(valuesByKey) do
		table.insert(keys, key)
	end
	ContextActionService:BindActionAtPriority(
		"HuntScopeInput",
		function(_, userInputState, input) return self:_onInput(userInputState, input) end,
		false,
		Enum.ContextActionPriority.High.Value + 50,
		Enum.UserInputType.MouseButton1,
		Enum.UserInputType.Touch,
		Enum.KeyCode.Thumbstick1,
		table.unpack(keys)
	)
	self.bound = true
	self:_lock(self.index, true)
end
function HuntScope:_lock(lockShown: number, flag: boolean?)
	if lockShown == self.lockShown then return end
	self.from = if self.bA then { self.bA, self.bB } else nil
	self.lockShown = lockShown
	self.index = lockShown
	self.lockT = 0

	if not flag and self.ctx.sfx then
		pcall(self.ctx.sfx, "lock", (lockShown - 1) / max(1, self.n - 1))
	end
end

function HuntScope:_step(dt: number)
	if not self.active or self.picked then return end
	local currentCamera = Workspace.CurrentCamera
	local list = {}
	for i = 1, self.n do
		local box = self:_box(i, currentCamera)
		if box then table.insert(list, { i = i, x = box.X }) end
	end
	table.sort(list, function(a, b) return a.x < b.x end)
	for i, item in ipairs(list) do
		if item.i == self.index then
			self:_lock(list[(i - 1 + dt) % #list + 1].i)
			break
		end
	end
end

function HuntScope:_at(vector: Vector2, p: number)
	local currentCamera = Workspace.CurrentCamera
	local foundIndex
	local v = p
	local foundMagnitude = math.huge
	for i = 1, self.n do
		local box, vector_2 = self:_box(i, currentCamera)
		if box then
			local ratio = (FlightEncounterConfig.HitMinPx or 64) / 2 / p
			local magnitude = newVector2(
				(vector.X - box.X) / max(vector_2.X, ratio),
				(vector.Y - box.Y) / max(vector_2.Y, ratio)
			).Magnitude
			if i == self.index then foundMagnitude = magnitude end
			if magnitude < v then
				foundIndex = i
				v = magnitude
			end
		end
	end

	if foundIndex and foundIndex ~= self.index and foundMagnitude < p and v > foundMagnitude * 0.8 then
		return self.index, foundMagnitude
	end
	return foundIndex, v
end
local function inside(o, at: Vector2): boolean
	local guiInset = GuiService:GetGuiInset()
	local position = o.AbsolutePosition + guiInset
	local absoluteSize = o.AbsoluteSize
	return at.X >= position.X - 8
		and at.X <= position.X + absoluteSize.X + 8
		and at.Y >= position.Y - 8
		and at.Y <= position.Y + absoluteSize.Y + 12
end
function HuntScope:_onInput(userInputState, input)
	if not self.active or self.picked then return Enum.ContextActionResult.Pass end
	local sink = Enum.ContextActionResult.Sink
	if input.UserInputType == Enum.UserInputType.Touch then
		local at = newVector2(input.Position.X, input.Position.Y) + GuiService:GetGuiInset()
		if userInputState == Enum.UserInputState.Begin then
			for _, zone in ipairs(self.zones or {}) do
				if inside(zone.o, at) then
					self.tp = nil
					zone.fn()
					return sink
				end
			end
			self.tp = { io = input, at = at, x = at.X }
		elseif self.tp and self.tp.io == input then
			local tp = self.tp
			local viewportSize = Workspace.CurrentCamera.ViewportSize
			local clamped = max(44, viewportSize.X * 0.075)
			if userInputState == Enum.UserInputState.Change then
				if abs(at.X - tp.x) > clamped then
					self:_step(if at.X > tp.x then 1 else -1)
					tp.x = at.X
					tp.swiped = true
				end
			else
				self.tp = nil
				if userInputState == Enum.UserInputState.End and not tp.swiped and (at - tp.at).Magnitude < 24 then
					local lockShown, v = self:_at(
						at,
						(FlightEncounterConfig.HitPadding or 1.25) * (FlightEncounterConfig.TouchRadiusMul or 1.35)
					)
					if lockShown then
						self:_lock(lockShown)
						if v <= 1.15 then self:Confirm("tap") end
					end
				end
			end
		end
		return sink
	end
	if input.KeyCode == Enum.KeyCode.Thumbstick1 then
		local x = input.Position.X
		if abs(x) < 0.35 then
			self.stick = nil
		elseif abs(x) > 0.6 and not self.stick then
			self.stick = true
			self:_step(if x > 0 then 1 else -1)
		end
		return sink
	end
	if userInputState ~= Enum.UserInputState.Begin then return sink end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		local lockShown = self:_at(UserInputService:GetMouseLocation(), FlightEncounterConfig.HitPadding or 1.25)
		if lockShown then self:_lock(lockShown) end
		self:Confirm("click")
		return sink
	end
	local value = valuesByKey[input.KeyCode]
	if value == 0 then
		self:Confirm("click")
	elseif value then
		self:_step(value)
		self.mouse0 = UserInputService:GetMouseLocation()
	end
	return sink
end
function HuntScope:Confirm(pickHow: string)
	if self.picked or not self.active then return end

	if pickHow == "timeout" and self.tut then
		self:_lock(self.tut.i, true)
	elseif pickHow == "timeout" and self.ctx.data and self.ctx.data.Void and self.index ~= self.default then
		self:_lock(self.default, true)
	end
	self.picked = self.index
	self.pickHow = pickHow
	self.active = false
	self.pickedAt = os.clock()
	if self.bound then
		ContextActionService:UnbindAction("HuntScopeInput")
		self.bound = false
	end
	if self.bar then
		self.bar:Destroy()
		self.bar = nil
	end
	if self.tut then
		for _, key in ipairs({ "arrow", "a", "b" }) do
			if self.tut[key] then self.tut[key]:Destroy() end
		end
		self.tut = nil
	end
	if self.ctx.sfx then pcall(self.ctx.sfx, "confirm", pickHow) end
end

function HuntScope:Step(dt: number)
	if self.dead then return nil end
	local currentCamera = Workspace.CurrentCamera
	local ui, uiScale = self.ui, self.ctx.uiScale or 1
	if self.active then
		self.elapsed += dt
		if FlightEncounterConfig.IsMouse() or UserInputService.MouseEnabled and not UserInputService.TouchEnabled then
			local mouseLocation = UserInputService:GetMouseLocation()
			if (mouseLocation - self.mouse0).Magnitude > (if self.moved then 0.5 else 4) then
				self.moved = true
				self.mouse0 = mouseLocation
				local lockShown = self:_at(mouseLocation, FlightEncounterConfig.HitPadding or 1.25)
				if lockShown then self:_lock(lockShown) end
			end
		end
		if self.elapsed >= self.window then self:Confirm("timeout") end
	end
	local box, v = self:_box(self.index, currentCamera)
	if box then
		local sum = v * 0.12 + newVector2(7, 7) * uiScale
		local bA, bB = box - v - sum, box + v + sum
		self.lockT = (self.lockT or 1) + dt
		local alpha = outc(self.lockT / 0.09)
		if self.from and alpha < 1 then
			bA = self.from[1]:Lerp(bA, alpha)
			bB = self.from[2]:Lerp(bB, alpha)
		end
		self.bA = bA
		self.bB = bB
		local product = 9 * uiScale * (1 - outc(self.lockT / 0.22))
		local vectors = {
			newVector2(bA.X - product, bA.Y - product),
			newVector2(bB.X + product, bA.Y - product),
			newVector2(bB.X + product, bB.Y + product),
			newVector2(bA.X - product, bB.Y + product),
		}
		local backgroundColor = self.eggs[self.index].color:Lerp(white, 0.35)
		for i, bracket in ipairs(ui.brackets) do
			bracket.frame.Position = UDim2.fromOffset(vectors[i].X, vectors[i].Y)
			if self.colI ~= self.index then
				local h, v2 = bracket.h, bracket.v
				h.BackgroundColor3 = backgroundColor
				v2.BackgroundColor3 = backgroundColor
			end
		end
		self.colI = self.index
	end
	self:_labels(dt)
	local tut = self.tut
	if tut and tut.arrow then
		tut.t += dt
		local egg = self.eggs[tut.i]
		local box2, v2 = self:_box(tut.i, currentCamera)
		if box2 then
			local yOffset = clamp(currentCamera.ViewportSize.Y * 0.13, 44, 92)
			local y = box2.Y
				- v2.Y
				- (egg.label.Visible and egg.lh or 0)
				- 14 * uiScale
				- abs(math.sin(tut.t * 3.6)) * 6 * uiScale
			tut.y = if tut.y then tut.y + (y - tut.y) * (1 - exp(-dt / 0.05)) else y
			tut.arrow.Size, tut.arrow.Position = UDim2.fromOffset(yOffset * tut.asp, yOffset), UDim2.fromOffset(box2.X, max(tut.y, yOffset + 4))
		end
	end
	if self.picked then
		local progress = clamp((os.clock() - self.pickedAt) / 0.16, 0, 1)
		for _, bracket in ipairs(ui.brackets) do
			for _, v2 in ipairs({ bracket.h, bracket.v }) do
				v2.BackgroundTransparency = progress
				v2.UIStroke.Transparency = progress
			end
		end
		if progress >= 1 then ui.root.Visible = false end
		if not self.reported then
			self.reported = true
			return self.picked
		end
	end
	return nil
end

function HuntScope:Scatter(vector3: Vector3)
	for picked, egg in ipairs(self.eggs) do
		if picked ~= self.picked and not egg.gone and not egg.scatter then
			egg.scatter = { t0 = os.clock(), dir = flat(self:Center(picked) - vector3) }
		end
	end
end
function HuntScope:StepScatter()
	for _, egg in ipairs(self.eggs) do
		if egg.scatter and not egg.gone then
			local progress = clamp((os.clock() - egg.scatter.t0) / 0.55, 0, 1)
			egg.push = egg.scatter.dir * ((1 - (1 - progress) ^ 3) * 6)
				+ Vector3.yAxis * (math.sin(progress * math.pi) * 1.5)
			egg.fade = 1 - progress
			egg.labelOn = false
			if progress >= 1 then
				egg.gone = true
				egg.model.Parent = nil
			end
		end
	end
end
function HuntScope:HideEgg(key: number)
	local egg = self.eggs[key]
	if egg then
		egg.gone = true
		egg.labelOn = false
		egg.model.Parent = nil
		egg.label.Visible = false
	end
end
function HuntScope:Destroy()
	self.dead = true
	if self.bound then
		pcall(function() ContextActionService:UnbindAction("HuntScopeInput") end)
		self.bound = false
	end
	for _, egg in ipairs(self.eggs or {}) do
		if egg.look then pcall(egg.look.Destroy, egg.look) end
		if egg.aura then pcall(egg.aura.Destroy, egg.aura) end
		if egg.model then egg.model:Destroy() end
		if egg.label then egg.label:Destroy() end
	end
	for k, localTransparencyModifier in pairs(self.hidden or {}) do
		if k.Parent then k.LocalTransparencyModifier = localTransparencyModifier end
	end
	local front = self.front
	if front then
		task.defer(function()
			for _, v in pairs(front) do
				for _, part in ipairs(v.parts) do
					if part.Parent then part.LocalTransparencyModifier = 0 end
				end
			end
		end)
	end
	if result and result.Release then
		for _, v in ipairs(self.claimed or {}) do
			pcall(function()
				if result.Owner(v) == self then result.Release(v) end
			end)
		end
	end
	if self.ui and self.ui.root then self.ui.root:Destroy() end
end
return HuntScope