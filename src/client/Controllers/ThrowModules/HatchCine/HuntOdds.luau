local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local HuntNum = require(script.Parent:WaitForChild("HuntNum"))
require(Shared:WaitForChild("NumberFormat"))
local FredokaOne = Enum.Font.FredokaOne
local color = Color3.fromRGB(18, 18, 22)
local white = Color3.new(1, 1, 1)

local ranks = { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Mythic = 5, Secret = 6, Divine = 7, Cosmic = 8 }
local fromRGB = Color3.fromRGB
local pals = {
	Common = { fromRGB(96, 214, 255), fromRGB(120, 255, 176), fromRGB(255, 246, 130), fromRGB(196, 170, 255) },
	Rare = { fromRGB(36, 146, 255), fromRGB(40, 255, 226), fromRGB(124, 104, 255), fromRGB(96, 226, 255) },
	Epic = { fromRGB(186, 66, 255), fromRGB(255, 78, 198), fromRGB(104, 92, 255), fromRGB(255, 150, 236) },
	Legendary = { fromRGB(255, 208, 36), fromRGB(255, 112, 20), fromRGB(255, 246, 140), fromRGB(255, 62, 62) },
	Mythic = { fromRGB(255, 30, 60), fromRGB(255, 34, 188), fromRGB(255, 140, 30), fromRGB(255, 222, 90) },
	Secret = {
		fromRGB(84, 234, 255),
		fromRGB(255, 255, 255),
		fromRGB(146, 88, 255),
		fromRGB(255, 92, 222),
		fromRGB(66, 130, 255),
	},
	Divine = {
		fromRGB(255, 214, 76),
		fromRGB(255, 255, 255),
		fromRGB(92, 210, 255),
		fromRGB(255, 150, 222),
		fromRGB(255, 178, 48),
	},
	Cosmic = {
		fromRGB(255, 70, 70),
		fromRGB(255, 190, 40),
		fromRGB(104, 255, 92),
		fromRGB(56, 220, 255),
		fromRGB(124, 92, 255),
		fromRGB(255, 78, 224),
	},
}

local roll = {
	Common = { 1, 1, 1 }, Rare = { 1.3, 2, 2 }, Epic = { 1.7, 2, 3 }, Legendary = { 2.2, 3, 4 }, Mythic = { 2.1, 3, 4 },
	Secret = { 2.5, 4, 5 }, Divine = { 2.65, 4, 5 }, Cosmic = { 2.95, 5, 5 },
}
local texts = { "%", "*", "@", "$", "#", "&", "?", "!" }
local function seg(p, p2, p3): number
	return math.clamp((p - p2) / (p3 - p2), 0, 1)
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
local dict = {}
local function wide(text: string)
	local v = dict[text]
	if not v then
		v = TextService:GetTextSize(text, 100, FredokaOne, Vector2.new(4000, 4000)).X / 100
		dict[text] = v
	end
	return v
end

local function text(p: number): string
	local text2 = string.format("%.0f", p)
	local text3 = text2:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return if text3:sub(1, 1) == "," then text3:sub(2) else text3
end

local HuntOdds = {}
HuntOdds.__index = HuntOdds
HuntOdds.ROLL = roll

function HuntOdds.new(show)
	local self = setmetatable({}, HuntOdds)
	local hatch = show.hatch
	local real = HuntNum.Rating(hatch)
	if not real then return nil end
	self.show = show
	self.real = real
	self.final = HuntNum.Full(real)
	self.tier = show:tierOf()
	self.rank = ranks[self.tier] or 1
	self.crazy = self.rank >= 6
	self.pal = pals[hatch.Rarity or ""] or pals[self.tier] or pals.Common
	self.cfg = roll[self.tier] or roll.Common
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	self.fs = math.clamp(viewportSize.Y * 0.1, 34, 108) * (self.crazy and 1.16 or self.rank == 5 and 1.08 or 1)
	local fs = self.fs
	local gui = show.ctx.gui
	self.gui = gui
	self.root = new("Frame", {
		Name = "HuntOdds",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(0, 0),
		Position = UDim2.fromScale(0.5, 0.2),
		ZIndex = 26,
		Visible = false,
	}, gui)
	self.scale = new("UIScale", { Scale = 1 }, self.root)
	self.glow = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = "rbxassetid://112127736032554",
		ImageTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(fs * 6, fs * 3),
		ZIndex = 24,
	}, self.root)
	self.ring = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = "rbxassetid://83509734554028",
		ImageTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		ZIndex = 25,
	}, self.root)
	local function letter(fs: number, zIndex: number)
		local frame = new("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(fs * 1.5, fs * 1.3),
			ZIndex = zIndex,
			Visible = false,
		}, self.root)
		local sh = new("TextLabel", {
			BackgroundTransparency = 1,
			Font = FredokaOne,
			Text = "",
			TextSize = fs,
			TextColor3 = color,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromOffset(0, fs / 12),
			ZIndex = zIndex,
		}, frame)
		local textLabel = new("TextLabel", {
			BackgroundTransparency = 1,
			Font = FredokaOne,
			Text = "",
			TextSize = fs,
			TextColor3 = white,
			Size = UDim2.fromScale(1, 1),
			ZIndex = zIndex + 1,
		}, frame)
		new(
			"UIStroke",
			{ Color = color, Thickness = math.max(2, fs / 11), LineJoinMode = Enum.LineJoinMode.Round },
			textLabel
		)
		local s2 = new(
			"UIStroke",
			{ Color = color, Thickness = math.max(2, fs / 11), LineJoinMode = Enum.LineJoinMode.Round },
			sh
		)
		return {
			f = frame,
			sh = sh,
			l = textLabel,
			s2 = s2,
			st = textLabel:FindFirstChildWhichIsA("UIStroke"),
			g = new("UIGradient", { Rotation = 78 }, textLabel),
			s = new("UIScale", { Scale = 1 }, frame),
			size = fs,
			x = 0,
			pop = 0,
			rot = 0,
			y = 0,
			text = "",
		}
	end

	self.bl, self.br, self.one, self.inn = letter(fs, 27), letter(fs, 27), letter(fs, 27), letter(fs, 27)
	self.maxc = math.max(9, #self.final)
	self.most = math.clamp(#self.final:gsub(",", ""), 7, 24)
	self.ch = {}
	for i = 1, self.maxc do
		self.ch[i] = letter(fs, 27)
	end
	self.gh = {}
	for i = 1, 14 do
		self.gh[i] = new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://128433187154364",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Visible = false,
			ZIndex = 26,
		}, self.root)
	end
	self.gt = {}
	for i = 1, 9 do
		self.gt[i] = new("TextLabel", {
			BackgroundTransparency = 1,
			Font = FredokaOne,
			TextSize = fs * 0.9,
			TextColor3 = white,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(fs, fs),
			Visible = false,
			ZIndex = 26,
		}, self.root)
		new("UIStroke", { Color = color, Thickness = math.max(2, fs / 14) }, self.gt[i])
	end
	self:_set(self.bl, "[")
	self:_set(self.br, "]")
	self:_set(self.one, "1")
	self:_set(self.inn, "IN")
	self.t, self.T = 0, 0
	self.alpha, self.want = 0, 1
	self.bo, self.bv = 0, 0
	self.heat, self.white, self.shake, self.big = 0, 0, 0, 0
	self.n, self.v, self.lo, self.slots = 0, 1, 1, 0
	self.str = ""
	self.mode = "open"
	self.next, self.runT = 0, 0
	self.to = nil
	self.rnd = Random.new()
	self.to = self:_mile(0.3)
	if self.crazy then self.slots = 1 end
	self:_paint()
	return self
end
function HuntOdds:_set(state, text2: string)
	if state.text ~= text2 then
		state.text = text2
		local l, sh = state.l, state.sh
		l.Text = text2
		sh.Text = text2
	end
end

function HuntOdds:_show(text2: string)
	local len = #self.str
	local min = math.min(#text2, self.maxc)
	for i = 1, self.maxc do
		local state = self.ch[i]
		if i <= min then
			local char = text2:sub(i, i)

			if state.text ~= char then
				self:_set(state, char)
				state.y = -0.1
			end
			if i > len then
				state.pop = 1
				state.fresh = true
			end
			if not state.v0 then
				state.v0 = true
				state.f.Visible = true
			end
		elseif state.v0 ~= false then
			state.v0 = false
			state.f.Visible = false
			self:_set(state, "")
		end
	end
	self.str = text2:sub(1, min)
end
function HuntOdds:_txt(p: number)
	return if self.real < 20 then string.format("%.2f", math.max(1, p)) else text(math.max(1, p))
end
function HuntOdds:_symbols(count: number): string
	local list = {}
	for i = 1, count do
		local text2
		repeat
			text2 = texts[self.rnd:NextInteger(1, #texts)]
		until text2 ~= list[i - 1]
		list[i] = text2
	end
	return table.concat(list)
end

function HuntOdds:_mile(p: number): number
	local value = self.real ^ (p * 0.8 + 0.12)
	if self.real < 20 then return math.clamp(value, 1, math.max(1, self.real * 0.93)) end
	local v = 10 ^ math.max(0, math.floor(math.log10(math.max(value, 1))) - 1)
	return math.clamp(math.floor(value / v) * v, 1, math.max(1, math.floor(self.real * 0.92)))
end
function HuntOdds:_paint()
	if self.crazy then
		self:_show(self:_symbols(math.max(1, self.slots)))
	else
		self:_show(self:_txt(self.v))
	end
end

function HuntOdds:_flow(p: number, p2: number)
	if self.crazy then
		local slots = math.max(1, self.slots)
		if slots ~= #self.str then self:_show(self.str .. self:_symbols(slots - #self.str)) end
		self.turn = math.min((self.turn or 0) + p * (slots * 3.2 + 14) * (self.still and 0.45 or 1), slots)
		while self.turn >= 1 do
			self.turn -= 1
			local integer = self.rnd:NextInteger(1, slots)
			local text2
			repeat
				text2 = texts[self.rnd:NextInteger(1, #texts)]
			until text2 ~= self.ch[integer].text
			self:_set(self.ch[integer], text2)
			self.ch[integer].y = -0.07
			self.str = self.str:sub(1, integer - 1) .. text2 .. self.str:sub(integer + 1)
		end
		return
	end
	local to = self.to or self:_mile(1)
	self.v = math.max(self.v, self.lo * (to / math.max(self.lo, 1)) ^ (p2 * 0.97))
	local str = self:_txt(self.v)
	if self.rank == 5 and #str > 2 then
		self.mt = (self.mt or 0) - p
		if self.mt <= 0 then
			self.mt = 0.05
			self.mi, self.ms = self.rnd:NextInteger(1, #str), texts[self.rnd:NextInteger(1, 6)]
		end
		local mi = self.mi
		if mi <= #str and str:sub(mi, mi) ~= "," and str:sub(mi, mi) ~= "." then
			str = str:sub(1, mi - 1) .. self.ms .. str:sub(mi + 1)
		end
	end
	if str ~= self.str then self:_show(str) end
end
function HuntOdds:_snd(key: string, p)
	local snd = self.show.snd
	if snd and snd[key] then
		local success, result = pcall(snd[key], snd, p)
		if not success then warn("[HuntOdds]", result) end
	end
end

function HuntOdds:_tick(p: number, base: number, p2: number, flag: boolean?)
	if self.crazy then
		self.pile = (self.pile or 0) + 1
		local v = if flag then self.cap or self.most else math.ceil(self.most * 0.45)
		if self.pile % (flag and 2 or 6) == 0 and v > self.slots and not self.still then
			self.slots += 1
		end
	end
	local integer = self.rnd:NextInteger(1, math.max(1, #self.str))
	self.ch[integer].pop = math.max(self.ch[integer].pop, 0.3)
	self.ch[integer].rot = (self.rnd:NextNumber() - 0.5) * (self.crazy and 14 or 5)
	self.bv += (flag and 0.7 or 0.4) * (p * 0.5 + 0.5)
	self:_snd("oddsTick", { u = p, base = base, v = p2, crazy = self.crazy })
end

function HuntOdds:_lock(quiet: boolean?, p: number?, p2: number?)
	self.n += 1
	if self.crazy then
		self.slots = math.min(if quiet then math.ceil(self.most * 0.55) else self.cap or self.most, self.slots + 1)
		self:_paint()
	else
		self.v = math.max(self.v, self.to or self.v)
		self.lo = self.v
		self:_show(self:_txt(self.v))
	end
	for _, v in ipairs(self.ch) do
		v.pop = math.max(v.pop, if quiet then 0.35 else 0.6)
		v.rot = 0
	end
	self.bo = -0.05
	self.white = if quiet then 0.6 else 1
	self.big = math.max(self.big, if quiet then 0.08 else 0.16)
	self.heat = math.min(1, self.heat + (quiet and 0.09 or 0.16))
	self.shake = if self.crazy then (if quiet then 0.15 else 0.35) else 0
	self:_snd("oddsLock", {
		quiet = quiet,
		i = p,
		n = p2,
		k = self.n,
		size = self.cfg[3],
		crazy = self.crazy,
		rank = self.rank,
	})

	local tl = self.show.tl
	if quiet then
		tl:kick(0.3, 0.16, -Vector3.yAxis)
		return
	end

	local ratio = p / math.max(1, p2)
	tl:kick(math.min(1.7, 0.5 + (0.25 + 0.16 * self.rank) * ratio), 0.2 + 0.1 * ratio, -Vector3.yAxis)
	if self.show.fx then
		pcall(self.show.fx.pop, self.show.fx, 0.008 + 0.004 * self.rank * ratio)
	end
end

function HuntOdds:fuseHit(p)
	if self.mode ~= "open" then return end

	if self.crazy then
		self.slots = math.min(4, math.floor(p.n / 2) + 1)
		self:_paint()
	else
		self.v = math.max(self.v, self:_mile(0.06 * p.n))
		self.lo = self.v
		self:_show(self:_txt(self.v))
	end
	for _, v in ipairs(self.ch) do
		v.pop = math.max(v.pop, 0.4)
	end
	self.bv += 0.6
	self.white = math.max(self.white, 0.45)
	self.big = math.max(self.big, 0.08)
	self.heat = math.min(0.35, self.heat + 0.05)
end
function HuntOdds:fused()
	if self.mode == "open" then
		self.mode = "run"
		self.runT = 0
		self.lo = math.max(self.lo, self.v)
		self.to = self:_mile(0.45)
	end
end
function HuntOdds:blow()
	if self.mode == "open" then self:fused() end
	if self.mode ~= "run" then return end
	if os.clock() - (self.blowT or 0) < 0.13 then return end
	self.blowT = os.clock()
	self.hits = (self.hits or 0) + 1
	self:_lock(true)
	self.pause, self.runT, self.next = 0.2, 0, 0
	self.to = self:_mile(math.min(0.86, 0.45 + 0.09 * self.hits))
end
function HuntOdds:comboHit()
	self:blow()
end
function HuntOdds:impact()
	self:blow()
end
function HuntOdds:stomp()
	self:blow()
end

function HuntOdds:skyLaunch()
	if self.mode ~= "roll" and self.mode ~= "boom" then
		self.want, self.suck, self.far = 0, true, true
	end
end
function HuntOdds:riteHit()
	if self.far then return end
	if self.mode == "ice" then
		self.mode = "run"
		self.pause = 0
	end
	self.want = 1
	self:blow()
end
function HuntOdds:storyBarrier()
	self:blow()
end
function HuntOdds:crackStart()
	self:blow()
end
function HuntOdds:past()
	if self.mode == "run" then self.hurry = true end
end
function HuntOdds:burst(p)
	if p and p.skip then return end
	if self.mode == "run" or self.mode == "open" then
		self.mode = "wait"
		self.white = 1
		self.big = math.max(self.big, 0.16)
	end
end

function HuntOdds:riteStart()
	self.still = true
end
function HuntOdds:riteStop(p)
	if self.mode ~= "run" then return end
	if p and p.soft then
		self.still = true
	else
		self.mode = "ice"
		self.iceT = 0
		self.white = 0.8
	end
end
function HuntOdds:fracture()
	if self.mode == "ice" then
		self.slots = math.min(self.most, self.slots + 1)
		self:_paint()
		self.white, self.shake = 0.8, 0.3
		self.heat = math.min(1, self.heat + 0.08)
		self:_snd("oddsLock", { quiet = true, ice = true, k = self.n })
		self.n += 1
	end
end
function HuntOdds:riteHush()
	if self.mode ~= "roll" and self.mode ~= "boom" then self.want = 0 end
end
function HuntOdds:collapse()
	if self.mode ~= "roll" and self.mode ~= "boom" then
		self.want = 0
		self.suck = true
	end
end
function HuntOdds:blackout()
	if self.mode ~= "boom" then
		self.want = 0
		self.alpha = 0
	end
end
function HuntOdds:flicker(p)
	if self.mode ~= "boom" then self.alpha = if p.i % 2 == 1 then 0.15 else 0.9 end
end

function HuntOdds:RollLen()
	return self.cfg[1]
end

function HuntOdds:Roll(p: number, at)
	if self.mode == "boom" or self.mode == "gone" then return end
	self.at = at
	self.want = 1
	self.suck = nil
	self.still = nil
	self.hurry = nil
	self.snap = true
	self.mode = "roll"
	local limit = self.cfg[2]
	local v = if self.rank >= 5 then 0.17 else 0.1
	local clamped = math.clamp(0.2 - 0.012 * limit, 0.13, 0.2)
	local max = math.max(0.2 * (limit + 1), p - v - limit * clamped)
	local list = {}
	local sum = 0
	for i = 0, limit do
		local v2 = if i == limit then 1.25 else 1 - i * 0.1 / math.max(1, limit) + (i == 0 and 0.15 or 0)
		list[i] = v2
		sum += v2
	end
	self.plan = {}
	local sum2 = 0
	for i = 0, limit do
		local ratio = max * list[i] / sum
		table.insert(self.plan, { a = sum2, b = sum2 + ratio, run = i })
		sum2 += ratio
		if i < limit then
			table.insert(self.plan, { a = sum2, b = sum2 + clamped, lock = i + 1 })
			sum2 += clamped
		end
	end
	self.N = limit
	self.rt = 0
	self.pi = 1
	self.next = 0
	self.v0 = math.max(self.v, 1)
	self.lo = self.v0
	if self.crazy then
		self.slots = math.clamp(self.slots, 3, math.max(3, math.floor(self.most * 0.5)))
	end
	self.s0 = self.slots
	self.cap = self.s0
	self.to = self:_stage(1)
end
function HuntOdds:_stage(p: number)
	if self.crazy then return 1 end
	local max = math.max(self.v0, self:_mile(1))
	local product = self.v0 * (max / self.v0) ^ math.clamp(p / (self.N + 0.6), 0, 1)
	if self.real < 20 then return product end
	local v = 10 ^ math.max(0, math.floor(math.log10(math.max(product, 1))) - 1)
	return math.max(self.v0, math.floor(product / v) * v)
end
function HuntOdds:Boom()
	if self.mode == "boom" or self.mode == "gone" then return end
	local str = self.str
	self.mode, self.bt, self.want, self.alpha = "boom", 0, 1, 1
	self:_show("")
	self:_show(self.final)
	for _, v in ipairs(self.ch) do
		local tx = v.tx or v.x
		v.pop = 0.5
		v.rot = 0
		v.x = tx
	end
	self.white, self.heat, self.bo, self.bv = 1.5, 1, 0.08, 0
	self.shake = 0.12 + 0.05 * self.rank
	local w = self.w or self.fs * 5

	for i, guiObject in ipairs(self.gt) do
		if self.rank >= 5 and i <= #str then
			local angle = self.rnd:NextNumber(-2.8, -0.35)
			guiObject.Text, guiObject.Visible, guiObject.TextTransparency = str:sub(i, i), true, 0
			local product = self.fs * self.rnd:NextNumber(7, 15)
			self.fly = self.fly or {}
			self.fly[i] = {
				x = (i - #str / 2) * self.fs * 0.6,
				y = 0,
				vx = math.cos(angle) * product,
				vy = math.sin(angle) * product,
				r = 0,
				w = self.rnd:NextNumber(-500, 500),
			}
		end
	end
	self.spark = {}
	for i, guiObject in ipairs(self.gh) do
		if i <= 5 + 2 * self.rank then
			local sum = i / math.min(14, 5 + 2 * self.rank) * math.pi * 2 + self.rnd:NextNumber(-0.2, 0.2)
			self.spark[i] = {
				c = math.cos(sum),
				s = math.sin(sum) * 0.55,
				d = self.rnd:NextNumber(0.7, 1.25),
				z = self.rnd:NextNumber(0.5, 1.15),
			}
			guiObject.Visible = true
			guiObject.ImageColor3 = self:_col(i / 7)
			guiObject.Rotation = math.deg(sum)
		end
	end
	self.ringW = w
	self:_snd("oddsBoom", { rank = self.rank, tier = self.tier })
	local tl = self.show.tl
	local fx = self.show.fx
	tl:kick(0.35 + 0.32 * self.rank, 0.3 + 0.05 * self.rank, -Vector3.yAxis)
	if fx then pcall(fx.pop, fx, 0.03 + 0.017 * self.rank) end
	if self.rank >= 6 then self.second = 0.17 end
end

function HuntOdds:Leave(outTo: Vector2?)
	if self.mode ~= "gone" and not self.out then
		self.out = 0
		self.outTo = outTo
	end
end

function HuntOdds:Skip()
	if self.mode == "gone" or self.mode == "boom" then return end
	self:_show(self.final)
	self.mode = "boom"
	self.bt = 9
	self.want = 1
	self.heat = 1
	self.held = nil
	self.snap = true
	self.white = 0
	self.shake = 0
	self.bo = 0
	self.bv = 0
	self.big = 0
	self.spark = {}
	self.fly = nil
	self.ringW = 1
end
function HuntOdds:Hide(flag: boolean)
	if self.mode == "boom" then
		self.want = if flag then 0 else 1
		if not flag then self.snap = true end
	end
end

function HuntOdds:Room()
	return self.room or 0
end

function HuntOdds:_col(p: number)
	local pal = self.pal
	p = p % 1 * #pal
	local rounded = math.floor(p)
	return pal[rounded + 1]:Lerp(pal[(rounded + 1) % #pal + 1], smooth(p - rounded))
end
function HuntOdds:_anchor()
	if self.at then return self.at() end
	local show = self.show
	local egg = show.scope and show.picked and show.scope.eggs[show.picked]
	if not egg then return nil end
	if show.E and not show.burstT then
		return (show.E:EggCF() * CFrame.new(0, egg.H * 1 + 1.1, 0)).Position
	end
	if show.burstT then return self.lastA end
	return show.scope:Center(show.picked) + Vector3.yAxis * (egg.H * 0.5 + 1.1)
end
function HuntOdds:step(dt: number)
	if self.mode == "gone" then return end
	self.T += dt
	local mode = self.mode
	if mode == "run" or mode == "open" then
		if self.pause and self.pause > 0 then
			self.pause -= dt
		elseif self.want > 0 then
			self.runT += dt
			local remaining = 1 - math.exp(-self.runT / (self.hurry and 0.45 or 0.8))
			self.next -= dt
			if self.next <= 0 then
				self.next = if self.still then 0.16 else 0.092 - remaining * 0.04 - (self.hurry and 0.012 or 0)
				self:_tick(
					remaining,
					math.min(self.n, 6),
					if self.still then 0.14 elseif self.hurry then 0.34 else 0.27
				)
			end
			self:_flow(dt, remaining)
		end
	elseif mode == "wait" then
		self.next = (self.next or 0) - dt
		if self.next <= 0 then
			self.next = 0.075
			self:_tick(0.8, math.min(self.n, 6), 0.26)
		end
		self:_flow(dt, 1)
	elseif mode == "ice" then
		self.iceT += dt
	elseif mode == "roll" then
		self.rt += dt
		local entry = self.plan[self.pi]
		while entry and self.rt >= entry.b do
			self.pi += 1
			entry = self.plan[self.pi]
			if entry and entry.lock then
				self:_lock(false, entry.lock, self.N)
				self.to = self:_stage(entry.lock + 1)
			end
			if entry and entry.run then
				self.next = 0
				self.cap = math.ceil(self.s0 + (self.most - self.s0) * (entry.run + 1) / (self.N + 1))
			end
			if not entry then
				self.shake = if self.crazy then 0.25 else 0
				self.held = true
				for _, v in ipairs(self.ch) do
					v.rot = 0
				end
			end
		end
		if entry and entry.run then
			local result = seg(self.rt, entry.a, entry.b)
			self.next -= dt
			if self.next <= 0 then
				self.next = (0.088 - 0.007 * entry.run) * (1 - 0.52 * result)
				self:_tick(result, entry.run, 0.24 + 0.05 * entry.run + 0.1 * result, true)
				if self.crazy then
					self.shake = math.max(self.shake, 0.06 + 0.05 * entry.run + 0.1 * result)
				end
			end
			self:_flow(dt, result)
		end
	elseif mode == "boom" then
		self.bt += dt
		if self.second then
			self.second -= dt
			if self.second <= 0 then
				self.second = nil
				self.white, self.big = 1.2, self.big + 0.24
				self.shake = 0.5
				self.ring2 = self.bt
				self.show.tl:kick(1.6, 0.4, Vector3.yAxis)
				self:_snd("oddsBoom2", { rank = self.rank })
			end
		end
	end

	self.bv += (-self.bo * 420 - self.bv * 17) * dt
	self.bo += self.bv * dt
	self.big *= math.exp(-dt / 0.11)
	self.white *= math.exp(-dt / (mode == "boom" and 0.13 or 0.09))
	self.shake *= math.exp(-dt / (mode == "ice" and 0.3 or 0.2))
	self.alpha += (self.want - self.alpha) * (1 - math.exp(-dt / (self.want > 0 and 0.05 or 0.09)))
	local alpha = self.alpha
	local fs = self.fs
	local bt = self.bt or 0
	if self.out then
		self.out += dt
		alpha *= 1 - smooth(seg(self.out, 0.12, 0.34))
		if self.out > 0.36 then
			self.mode = "gone"
			self.root.Visible = false
			self.room = 0
			return
		end
	end
	self.room = (self.room or 0)
		+ (((mode == "roll" or mode == "boom") and not self.out and 1 or 0) - (self.room or 0))
			* (1 - math.exp(-dt / 0.22))

	local currentCamera = Workspace.CurrentCamera
	local absoluteSize = self.gui.AbsoluteSize
	local lastA = self:_anchor()
	if lastA then self.lastA = lastA end
	local px, py = absoluteSize.X * 0.5, absoluteSize.Y * 0.17
	if lastA then
		local viewportPoint = currentCamera:WorldToViewportPoint(lastA)
		local absolutePosition = self.gui.AbsolutePosition
		if viewportPoint.Z > 0.5 then
			px = viewportPoint.X - absolutePosition.X
			py = viewportPoint.Y - absolutePosition.Y - GuiService:GetGuiInset().Y - fs * 0.55
		end
	end
	local w = self.w or fs * 4
	local sum = w * 0.5 + fs * 0.9
	px = math.clamp(px, math.min(sum, absoluteSize.X * 0.5), math.max(absoluteSize.X - sum, absoluteSize.X * 0.5))

	local min = math.max(absoluteSize.Y * 0.105, fs * 0.95)
	if absoluteSize.Y < 560 then min = math.max(min, GuiService:GetGuiInset().Y + fs * 0.62) end
	py = math.clamp(py, min, absoluteSize.Y * 0.6)

	local cframe = currentCamera.CFrame
	if
		not self.px
		or self.snap
		or self.cf0
			and (
				(cframe.Position - self.cf0.Position).Magnitude > 5
				or cframe.LookVector:Dot(self.cf0.LookVector) < 0.92
			)
	then
		self.px = px
		self.py = py
		self.snap = nil
	else
		local max = math.max(math.abs(px - self.px), math.abs(py - self.py))
		if self.fix and max > 26 then self.fix, self.fixT = nil, 0 end
		if not self.fix then
			local remaining = 1 - math.exp(-dt / 0.06)
			self.px += (px - self.px) * remaining
			self.py += (py - self.py) * remaining
			if mode == "boom" and bt > 0.9 and max < 5 then
				self.fixT = (self.fixT or 0) + dt
				if self.fixT > 0.12 then
					self.fix = true
					self.px, self.py = math.floor(self.px + 0.5), math.floor(self.py + 0.5)
				end
			else
				self.fixT = 0
			end
		end
	end
	self.cf0 = cframe
	local v, v2 = 0, 0
	if self.shake > 0.01 then
		v = (self.rnd:NextNumber() - 0.5) * self.shake * fs * 0.3
		v2 = (self.rnd:NextNumber() - 0.5) * self.shake * fs * 0.3
	end
	local xOffset, yOffset = self.px + v, self.py + v2
	local v3 = ((mode == "roll" or mode == "boom") and 0.92 or 0.8) * (1 + self.big)
	if mode == "boom" then
		v3 *= math.min(self.rank, 6) * 0.02 + 1.12
		v3 *= if bt < 0.075
			then 1.9 - 0.98 * outc(bt / 0.075)
			else (1 - math.exp(-(bt - 0.075) / 0.07) * math.cos((bt - 0.075) * 26)) * 0.08 + 0.92
		v3 *= 1 - 0.16 * smooth(seg(bt, 1, 1.6))
	elseif self.held then
		v3 *= 0.95
	end
	if self.suck then v3 *= math.max(0.05, alpha) end
	if self.out then
		local smoothed = smooth(self.out / 0.34)
		v3 *= 1 - 0.5 * smoothed
		if self.outTo then
			xOffset += (self.outTo.X - xOffset) * smoothed * smoothed
			yOffset += (self.outTo.Y - yOffset) * smoothed
		else
			yOffset -= fs * 0.8 * smoothed
		end
	end
	self.sc = if self.sc and mode ~= "boom" then self.sc + (v3 - self.sc) * (1 - math.exp(-dt / 0.05)) else v3

	self.scale.Scale = math.max(0.02, math.min(self.sc, absoluteSize.X * 0.94 / math.max(w + fs, 1)))
	self.root.Position = UDim2.fromOffset(xOffset, yOffset)
	self.root.Visible = alpha > 0.02
	if alpha <= 0.02 then return end

	local v4 = fs * 0.28
	local product = wide("1") * fs
	local product2 = wide("IN") * fs

	local wT = 0
	local v5 = {}
	v5.one = wT + product / 2
	wT += product + v4
	v5.inn = wT + product2 / 2
	wT += product2 + v4
	local len = #self.str
	for i = 1, len do
		local text2 = self.ch[i].text
		local v6 = math.max(
			wide(text2) + ((text2 == "." or text2 == ",") and 0.14 or 0),
			if self.crazy and mode ~= "boom" then 0.62 else 0
		)
			* fs
			* 1.04
		v5[i] = wT + v6 / 2
		wT += v6
	end
	self.wT = wT
	self.w = (self.w or wT) + (wT - (self.w or wT)) * (1 - math.exp(-dt / 0.045))
	local v6 = -self.w / 2
	local _t, white2 = self.T, self.white
	local v7 = 0.82 + 0.18 * self.heat
	local isIce = mode == "ice"
	local v8 = if isIce then 0.03 else 0.42 + 0.3 * self.heat + (mode == "roll" and 0.3 or 0)
	self.ph = ((self.ph or 0) + dt * v8) % 1
	local sum2
	if mode == "boom" and bt > 0.35 then
		local v9 = self.w / fs / 2 + 1.4
		local v10 = (bt - 0.35) % 1.45 / 0.5
		if v10 < 1 then sum2 = -v9 + 2 * v9 * v10 end
	end
	local function draw(state, x: number, p: number, p2: number)
		state.tx = x
		if state.fresh then
			state.x = x
			state.fresh = nil
		else
			state.x += (x - state.x) * (1 - math.exp(-dt / 0.035))
		end
		state.pop *= math.exp(-dt / 0.085)
		state.rot *= math.exp(-dt / 0.1)
		state.y *= math.exp(-dt / 0.06)

		local difference = self.ph - state.x / fs * 0.1
		local lerpedWhite = white:Lerp(self:_col(difference), v7 * p2)
		local lerpedWhite2 = white:Lerp(self:_col(difference + 0.2), v7 * p2)
		if isIce then
			local color2 = Color3.fromRGB(196, 214, 232)
			lerpedWhite = lerpedWhite:Lerp(color2, 0.65)
			lerpedWhite2 = lerpedWhite2:Lerp(color2, 0.45)
		end
		local alpha2 = math.clamp(white2, 0, 1)

		if sum2 then
			local v = (state.x / fs - sum2) / 0.42
			alpha2 = math.max(alpha2, math.exp(-v * v) * 0.92)
		end
		state.g.Color = ColorSequence.new(
			lerpedWhite:Lerp(white, alpha2),
			lerpedWhite2:Lerp(white, math.max(alpha2 * 0.8, math.clamp(white2, 0, 1)))
		)
		state.f.Position = UDim2.fromOffset(state.x, p + (state.y - 0.1 * state.pop) * fs)
		if math.abs(state.rot) > 0.05 then
			state.f.Rotation = state.rot
			state.r0 = true
		elseif state.r0 then
			state.f.Rotation = 0
			state.r0 = nil
		end
		if state.pop > 0.004 then
			state.s.Scale = 1 + 0.26 * state.pop
			state.p0 = true
		elseif state.p0 then
			state.s.Scale = 1
			state.p0 = nil
		end
		local a0 = if alpha > 0.995 then 0 else 1 - alpha
		if state.a0 ~= a0 then
			state.a0 = a0
			local l, sh, st, s2 = state.l, state.sh, state.st, state.s2
			l.TextTransparency = a0
			sh.TextTransparency = a0
			st.Transparency = a0
			s2.Transparency = a0
		end

		if self.crazy and mode ~= "boom" then
			local product = (math.min(1, self.shake + self.heat * 0.5) * 0.07 + 0.03) * state.size
			state.sh.TextColor3 = self:_col(difference + 0.5)
			state.sh.Position = UDim2.fromOffset(
				(self.rnd:NextNumber() - 0.5) * 2 * product,
				state.size / 14 + (self.rnd:NextNumber() - 0.5) * product
			)
		elseif state.sh.TextColor3 ~= color then
			state.sh.TextColor3 = color
			state.sh.Position = UDim2.fromOffset(0, state.size / 12)
		end
		if not state.v0 then
			state.v0 = true
			state.f.Visible = true
		end
	end
	draw(self.one, v6 + v5.one, 0, 1)
	draw(self.inn, v6 + v5.inn, 0, 1)
	for i = 1, len do
		draw(self.ch[i], v6 + v5[i], 0, 1)
	end
	local x = self.w / 2 + fs * (math.clamp(self.bo, -0.06, 0.1) + 0.3)

	local bl, br = self.bl, self.br
	bl.x = -x
	br.x = x
	draw(self.bl, -x, 0, 1)
	draw(self.br, x, 0, 1)

	local value = 0.3 + 0.5 * self.heat + math.clamp(white2, 0, 1.4) * 0.5
	self.glow.Size = UDim2.fromOffset((self.w + fs * 4.4) * (1 + 0.1 * white2), fs * (3.4 + 1.6 * white2))
	self.glow.ImageColor3 = self:_col(self.ph):Lerp(white, math.clamp(white2, 0, 1) * 0.3)
	self.glow.ImageTransparency = 1 - alpha * math.clamp(value, 0, 1) * 0.62

	if mode == "boom" then
		local result = outc(seg(bt, 0, 0.42))
		local xOffset2 = self.ringW * (0.5 + (1.5 + 0.12 * self.rank) * result)
		if self.ring2 then
			result = outc(seg(bt, self.ring2, self.ring2 + 0.5))
			xOffset2 = self.ringW * (0.6 + 2.6 * result)
		end
		self.ring.Size = UDim2.fromOffset(xOffset2, xOffset2 * 0.62)
		self.ring.ImageColor3 = self:_col(self.ph + 0.3):Lerp(white, 0.4)
		self.ring.ImageTransparency = math.clamp(0.1 + 0.95 * result, 0, 1)
		for k, v9 in pairs(self.spark) do
			local guiObject = self.gh[k]
			local product3 = self.ringW * (0.35 + 0.72 * v9.d * outc(bt / 0.55))
			local product4 = fs * v9.z * (1 - seg(bt, 0.12, 0.62))
			guiObject.Position = UDim2.fromOffset(v9.c * product3, v9.s * product3 + fs * 0.9 * bt * bt)
			guiObject.Size = UDim2.fromOffset(product4, product4)
			guiObject.Rotation += dt * 300
			guiObject.ImageTransparency = seg(bt, 0.25, 0.62)
			if bt > 0.64 then guiObject.Visible = false end
		end
		for i, v9 in pairs(self.fly or {}) do
			local guiObject = self.gt[i]
			v9.vy += fs * 34 * dt
			v9.x += v9.vx * dt
			v9.y += v9.vy * dt
			v9.r += v9.w * dt
			guiObject.Position, guiObject.Rotation, guiObject.TextTransparency = UDim2.fromOffset(v9.x, v9.y), v9.r, seg(bt, 0.3, 0.8)
			guiObject.TextColor3 = self:_col(self.ph + i * 0.13)
			local uiStroke = guiObject:FindFirstChildWhichIsA("UIStroke")
			if uiStroke then uiStroke.Transparency = guiObject.TextTransparency end
			if bt > 0.82 then guiObject.Visible = false end
		end
	end
end
function HuntOdds:destroy()
	self.mode = "gone"
	if self.root then self.root:Destroy() end
end
return HuntOdds