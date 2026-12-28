local TextService = game:GetService("TextService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local parent = script.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")
local HuntNum = require(parent:WaitForChild("HuntNum"))
local FxKit = require(Shared:WaitForChild("FxKit"))
local FredokaOne = Enum.Font.FredokaOne
local color = Color3.fromRGB(18, 18, 22)
local white = Color3.new(1, 1, 1)
local sin, cos = math.sin, math.cos
local clamp, max, min = math.clamp, math.max, math.min
local function seg(p, p2, p3): number
	return (clamp((p - p2) / (p3 - p2), 0, 1))
end
local function outc(value: number): number
	return 1 - (1 - clamp(value, 0, 1)) ^ 3
end
local function lerp(a, b, t)
	return a + (b - a) * t
end
local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end

local list = {
	{ 4, Color3.fromRGB(96, 190, 255) },
	{ 15, Color3.fromRGB(104, 226, 84) },
	{ 50, Color3.fromRGB(190, 116, 255) },
	{ 150, Color3.fromRGB(255, 188, 52) },
}
local color2 = Color3.fromRGB(168, 84, 255)

local byLabel = { ["YOUR LUCK"] = "YOU", ["LUCKY ROLL"] = "ROLL" }

local class = {}
class.__index = class

local function line(p, root, color3: string, fontSize: number, yOffset: number)
	local line2 = { l = {}, w = 0 }
	for _, code in utf8.codes(color3) do
		local ch = utf8.char(code)
		local x = TextService:GetTextSize(ch, fontSize, FredokaOne, Vector2.new(4000, 4000)).X
		table.insert(line2.l, { ch = ch, w = x, x = line2.w + x / 2 })
		line2.w += x + fontSize * 0.035
	end
	for _, v in ipairs(line2.l) do
		local udim = UDim2.new(0.5, v.x - line2.w / 2, 0.5, yOffset)
		local props = {
			BackgroundTransparency = 1,
			Font = FredokaOne,
			Text = v.ch,
			TextSize = fontSize,
			Size = UDim2.fromOffset(v.w + fontSize, fontSize * 1.4),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = udim,
		}
		v.at = udim
		props.TextColor3, props.ZIndex = color, 2
		v.sh = new("TextLabel", props, root)
		v.shs = new(
			"UIStroke",
			{ Color = color, Thickness = max(1.5, fontSize * 0.07), LineJoinMode = Enum.LineJoinMode.Round },
			v.sh
		)
		props.TextColor3, props.ZIndex = white, 3
		v.t = new("TextLabel", props, root)
		v.s = new(
			"UIStroke",
			{ Color = color, Thickness = max(1.5, fontSize * 0.07), LineJoinMode = Enum.LineJoinMode.Round },
			v.t
		)
		v.g = new("UIGradient", { Rotation = 90 }, v.t)
	end
	line2.size = fontSize
	table.insert(p.lines, line2)
	return line2
end

function class.new(show, data, from)
	local ctx = show.ctx
	local gui = ctx.gui
	local viewportSize = workspace.CurrentCamera.ViewportSize
	local uiScale = ctx.uiScale or 1
	local self = setmetatable(
		{ show = show, t = 0, pop = 0, lines = {}, ui = uiScale, from = from, vp = viewportSize },
		class
	)
	local roll = data.roll or 1
	local foundIndex = 5
	for i, item in ipairs(list) do
		if roll < item[1] then
			foundIndex = i
			break
		end
	end

	if data.void then foundIndex = 5 end
	self.rainbow = foundIndex == 5
	self.col = if self.rainbow then white else list[foundIndex][2]
	self.heat = foundIndex * 0.11 + 0.55
	local text = HuntNum.Text(data.total)
	local size = math.floor(84 * uiScale)
	local x = TextService:GetTextSize(text, size, FredokaOne, Vector2.new(4000, 4000)).X
	size = math.floor(size * min(1, viewportSize.X * 0.235 / max(1, x)))

	self.k = max(1, size / 100)
	size = min(100, size)
	local x2 = TextService:GetTextSize(text, size, FredokaOne, Vector2.new(4000, 4000)).X
	local fontSize = max(11, math.floor(26 * uiScale / self.k))
	self.size = size
	self.half = (max(x2, fontSize * 6.4) + size * 0.035 * utf8.len(text)) / 2
	local root = new("Frame", {
		Name = "Luck",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(4, 4),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 6,
	}, gui)
	self.root = root
	self.sc = new("UIScale", {}, root)

	self.shade = new("ImageLabel", {
		BackgroundTransparency = 1, Image = FxKit.T.glow, ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, if data.void then size * 0.16 else 0),
		Size = UDim2.fromOffset(self.half * 2 + size * 3.4, size * (data.void and 4.4 or 3.7)),
		ZIndex = 1,
	}, root)
	self.head = line(self, root, "TOTAL LUCK", fontSize, -size * 0.5 - fontSize * 0.72)
	self.num = line(self, root, text, size, 0)
	if data.void then
		self.voidL = line(
			self,
			root,
			"VOID " .. HuntNum.Text(data.void),
			math.floor(size * 0.46),
			size * 0.5 + size * 0.4
		)
	end

	if data.parts and #data.parts > 1 then
		local fontSize2 = max(16, math.floor(size * 0.42))
		local fontSize3 = max(11, math.floor(size * 0.21))
		local yOffset = size * (data.void and 1.46 or 0.9)
		local scaledSize = size * 0.26
		local list2 = {}
		local v = -scaledSize
		for _, part in ipairs(data.parts) do
			local line2 = line(self, root, HuntNum.Text(part.value), fontSize2, yOffset)
			local b = line(
				self,
				root,
				byLabel[part.label] or part.label,
				fontSize3,
				yOffset + fontSize2 * 0.5 + fontSize3 * 0.72
			)
			local w = max(line2.w, b.w)
			table.insert(list2, { a = line2, b = b, w = w, c = part.col })
			v += w + scaledSize
		end
		local v2 = -v / 2
		for _, item in ipairs(list2) do
			for _, v3 in ipairs({ item.a, item.b }) do
				v3.part = true
				local color3 = if v3 == item.a then item.c:Lerp(white, 0.3) else item.c:Lerp(white, 0.62)
				for _, v4 in ipairs(v3.l) do
					v4.at += UDim2.fromOffset(v2 + item.w / 2, 0)
					v4.g.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, color3:Lerp(white, 0.6)),
						ColorSequenceKeypoint.new(0.5, color3),
						ColorSequenceKeypoint.new(1, color3:Lerp(color, 0.1)),
					})
				end
			end
			v2 += item.w + scaledSize
		end
		self.half = max(self.half, v / 2)
		self.shade.Size += UDim2.fromOffset(0, size * 1.3)
		self.shade.Position += UDim2.fromOffset(0, size * 0.32)
	end

	self.stars = {}
	if self.rainbow then
		for i = 1, 7 do
			local frame = new("Frame", {
				BackgroundColor3 = white,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Rotation = 45,
				Size = UDim2.fromOffset(0, 0),
				ZIndex = 4,
			}, root)
			table.insert(self.stars, { f = frame, a = i * 0.9, r = i % 3 * 0.06 + 1, o = i * 1.37 })
		end
	end
	self:step(0)
	return self
end
function class:Pop(p: number)
	self.pop = max(self.pop, p)
end
function class:Out()
	if not self.out then self.out = self.t end
end
function class:step(dt: number): boolean
	self.t += dt
	local t, ui = self.t, self.ui
	local v = if self.out then t - self.out else nil
	if v and v > 0.62 then
		self:destroy()
		return false
	end
	self.pop *= math.exp(-dt / 0.13)
	local viewportSize = workspace.CurrentCamera.ViewportSize

	local clamped = max(18, viewportSize.X * 0.022)

	local phase = self.show.tl and self.show.tl.phase
	self.up = (self.up or 0)
		+ (((phase == "aim" or phase == "sight") and 1 or 0) - (self.up or 0)) * (1 - math.exp(-dt / 0.16))
	local remaining = 1 - (viewportSize.Y < 500 and 0.2 or 0.36) * self.up
	local x = viewportSize.X - clamped - self.half * self.k * remaining - 6 * ui
	local product = viewportSize.Y * lerp(0.32, 0.125, self.up)
	local value = seg(t, 0, 0.52)
	local xOffset, yOffset = x, product
	local result

	if self.from then
		local t2 = 1 + 2.4 * (value - 1) ^ 3 + 1.4 * (value - 1) ^ 2
		local product2, product3 = self.from.X * viewportSize.X, self.from.Y * viewportSize.Y
		xOffset = lerp(product2, x, t2)
		yOffset = lerp(product3, product, t2) + sin(math.pi * value) * viewportSize.Y * 0.05
		result = lerp(1.25, 1, outc(value))
	else
		result = lerp(0.4, 1, 1 + 2.7 * (value - 1) ^ 3 + 1.7 * (value - 1) ^ 2)
	end
	local product2 = seg(t, 0.4, 1.1) * self.heat
	xOffset += 1.5 * ui * sin(t * 0.9) * product2
	yOffset += 3.5 * ui * sin(t * 1.5 + 0.7) * product2
	self.root.Position = UDim2.fromOffset(xOffset, yOffset)
	self.root.Rotation = sin(t * 1.25) * 1.7 * product2 - 5 * (1 - value) * (self.from and 1 or 0)
	self.sc.Scale = self.k * result * remaining * (1 + 0.11 * self.pop) * (if v then 1 + 0.12 * outc(v / 0.5) else 1)
	local result2 = seg(t, 0, 0.06)
	self.shade.ImageTransparency = 1 - 0.5 * seg(t, 0.2, 0.6) * (if v then 1 - seg(v, 0, 0.3) else 1)
	for i, line2 in ipairs(self.lines) do
		local len = #line2.l
		local flag = line2 == self.voidL
		local v2 = if line2 == self.num then line2.size * 0.032 * product2 else 0
		for j, v3 in ipairs(line2.l) do
			local angle = t * 3 - j * 0.55
			local yOffset2 = -v2 * sin(angle)
			local xOffset2, v4, rotation = 0, result2, 0
			if line2.part then
				v4 = seg(t, 0.3, 0.55) * (1 - self.up)
			end
			if v then
				local result3 = seg(v, 0.022 * j, 0.3 + 0.022 * j)
				yOffset2 -= line2.size * 1.1 * result3 * result3
				xOffset2 = (j - (len + 1) / 2) * line2.size * 0.16 * result3
				rotation += 26 * result3 * sin(j * 2.4)
				v4 *= 1 - result3
			end

			local v5
			if flag then
				v5 = color2:Lerp(Color3.fromRGB(255, 120, 240), sin(t * 3.1 - j * 0.5) * 0.5 + 0.5)
			elseif i == 1 or line2.part then
				v5 = nil
			elseif self.rainbow then
				v5 = Color3.fromHSV((j * 0.075 - t * 0.38) % 1, 0.78, 1)
			else
				v5 = self.col:Lerp(white, max(0, (sin(t * 3.2 - j * 0.55))) ^ 3 * 0.42)
			end
			if v then
				local result3 = seg(v, 0, 0.1)
				if v5 then v5 = v5:Lerp(white, 1 - result3 * 0.4) end
			end
			v3.t.Position, v3.sh.Position = v3.at + UDim2.fromOffset(xOffset2, yOffset2), v3.at + UDim2.fromOffset(xOffset2, yOffset2 + line2.size * 0.055)
			local t2, sh = v3.t, v3.sh
			t2.Rotation = rotation
			sh.Rotation = rotation
			local tr = 1 - v4
			if v3.tr ~= tr then
				v3.tr = tr
				local t3, sh2, s, shs = v3.t, v3.sh, v3.s, v3.shs
				t3.TextTransparency = tr
				sh2.TextTransparency = tr
				s.Transparency = tr
				shs.Transparency = tr
			end
			if v5 then
				v3.g.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, v5:Lerp(white, 0.72)),
					ColorSequenceKeypoint.new(0.5, v5:Lerp(white, 0.1)),
					ColorSequenceKeypoint.new(1, v5:Lerp(color, 0.12)),
				})
			end
		end
	end
	for _, star in ipairs(self.stars) do
		local remainder = (t * 0.62 + star.o) % 1
		local angle = star.a + math.floor(t * 0.62 + star.o) * 2.4
		local product3 = sin(math.pi * remainder) ^ 2
			* self.size
			* 0.11
			* seg(t, 0.5, 0.8)
			* (if v then 1 - seg(v, 0, 0.2) else 1)
		star.f.Size = UDim2.fromOffset(product3, product3)
		star.f.Position = UDim2.new(
			0.5,
			cos(angle) * (self.half + self.size * 0.34) * star.r,
			0.5,
			(if self.voidL then self.size * 0.2 else 0)
				+ sin(angle) * self.size * (self.voidL and 1.5 or 1.25) * star.r
				- remainder * self.size * 0.16
		)
		star.f.Rotation = 45 + 90 * remainder
		star.f.BackgroundColor3 = Color3.fromHSV((angle * 0.16 + t * 0.2) % 1, 0.25, 1)
	end
	return true
end
function class:destroy()
	if self.root then
		self.root:Destroy()
		self.root = nil
	end
end

local HuntLuck = {}
HuntLuck.New = class.new

local dict = { world = 0.7, smash = 1, catch = 0.8, cross = 0.45, stab = 1, sight = 1 }
function HuntLuck.Bind(self)
	local on_charge = self.on_charge
	local step = self.Step
	local cue = self.cue
	local destroy = self.Destroy
	local success, result = pcall(function() return require(Shared:WaitForChild("VoidSpearConfig")) end)
	function self:on_charge(p)
		on_charge(self, p)
		local dice = self.dice
		if not dice or not dice.total then return end
		local roll = 1
		for _, path in ipairs(dice.paths or {}) do
			if path.label == "LUCKY ROLL" then roll = path.value end
		end
		local parts = {}
		for _, path in ipairs(dice.paths or {}) do
			if type(path.value) == "number" and path.col and path.label then
				table.insert(parts, { label = path.label, value = path.value, col = path.col })
			end
		end
		self.luckI = {
			total = dice.total,
			roll = roll,
			parts = parts,
			void = if self.ctx.data.Void then success and tonumber(result.Multiplier) or 100 else nil,
		}
	end
	function self:cue(key: string, p)
		cue(self, key, p)
		local luckB = self.luckB
		if luckB and dict[key] then luckB:Pop(dict[key]) end
	end
	function self:Step(dt: number)
		local result = step(self, dt)
		if self.dead then return result end
		if self.luckI and not self.luckB and not self.picked then
			local dice = self.dice
			if not dice or (dice.t or 0) >= 2.54 then
				local vector2
				if dice and dice.word and dice.word.o then
					vector2 = Vector2.new(dice.word.o.x, dice.word.o.y)
				end
				local success, result2 = pcall(class.new, self, self.luckI, vector2)
				self.luckI = nil
				if success then
					self.luckB = result2
					if self.snd and self.snd.play then
						pcall(self.snd.play, self.snd, "lock", 0.3, 1.12)
					end
				else
					warn("[HuntLuck]", result2)
				end
			end
		end
		local luckB = self.luckB
		if luckB then
			if self.picked then luckB:Out() end
			local success, result2 = pcall(luckB.step, luckB, dt)
			if not success then
				warn("[HuntLuck]", result2)
				pcall(luckB.destroy, luckB)
			end
			if not success or not result2 then self.luckB = nil end
		end
		return result
	end
	function self:Destroy()
		if self.luckB then
			pcall(self.luckB.destroy, self.luckB)
			self.luckB = nil
		end
		destroy(self)
	end
end
return HuntLuck