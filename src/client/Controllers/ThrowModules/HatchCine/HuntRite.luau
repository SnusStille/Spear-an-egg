local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local parent = script.Parent
local FxKit = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FxKit"))
local newVector3, newCFrame = Vector3.new, CFrame.new
local white = Color3.new(1, 1, 1)
local black = Color3.new()
local sin, cos = math.sin, math.cos
local rad, max = math.rad, math.max
local color = Color3.fromRGB(255, 208, 112)
local color2 = Color3.fromRGB(214, 244, 255)
local random = Random.new()
local function seg(p, p2, p3): number
	return math.clamp((p - p2) / (p3 - p2), 0, 1)
end
local function smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function smoother(value)
	value = math.clamp(value, 0, 1)
	return value * value * value * (value * (6 * value - 15) + 10)
end
local function outc(value: number): number
	return 1 - (1 - math.clamp(value, 0, 1)) ^ 3
end
local function inc(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * value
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

local HuntRite = {}
HuntRite.__index = HuntRite
function HuntRite.new(show, kind: string)
	local self = setmetatable({ show = show, kind = kind, t = 0, f = {}, junk = {} }, HuntRite)
	self.tl, self.S, self.egg = show.tl, show.tl.SS, show.tl.egg
	self.fx, self.col = show.fx, show:hint()
	self.H, self.Rr = self.egg.H, self.egg.R
	self.d = max(self.H * 1.62, 8.5)
	self.tl.crackU = max(self.tl.crackU or 0, 0.55)
	if self.fx and self.fx.G and not self.fx.G.gone then self.fx.G.gone = 0 end
	show:cue("riteStart", { kind = kind })
	return self
end
function HuntRite:once(key: string, flag: boolean, callback)
	if flag and not self.f[key] then
		self.f[key] = true
		callback()
	end
end
function HuntRite:P(x, y, z)
	return self.S * newVector3(x, y, z)
end
function HuntRite:center()
	return if self.show.E then self.show.E:EggCF().Position else self:P(0, self.H * 0.5, 0)
end
function HuntRite:face(vector3: Vector3, value: number?): CFrame
	local position = Workspace.CurrentCamera.CFrame.Position
	local direction = (vector3 - position).Unit
	local vector = -direction
	local unit = vector:Cross(if math.abs(vector.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis).Unit
	return CFrame.fromMatrix(vector3 + direction * (value or 0), unit, vector)
end
function HuntRite:keep(p)
	table.insert(self.junk, p)
	return p
end
function HuntRite:Step(dt: number)
	self.t += dt
	return self["_" .. self.kind](self, dt, self.t)
end
function HuntRite:finish()
	if self.done then return end
	self.done = true
	for _, v in ipairs(self.junk) do
		pcall(v.Destroy, v)
	end
	table.clear(self.junk)
end

function HuntRite:shade(p: number)
	local hatch = self.show.hatch
	local pets = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Pets")
	local pet = pets and hatch and type(hatch.Model) == "string" and pets:FindFirstChild(hatch.Model)
	if not pet then return nil end
	local petClone = pet:Clone()
	for _, descendant in ipairs(petClone:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.CastShadow = false
		elseif
			descendant:IsA("ParticleEmitter")
			or descendant:IsA("Light")
			or descendant:IsA("Beam")
			or descendant:IsA("Trail")
			or descendant:IsA("BillboardGui")
		then
			descendant:Destroy()
		end
	end
	local _, size = petClone:GetBoundingBox()
	petClone:ScaleTo(petClone:GetScale() * p / max(1, size.Y))
	petClone:PivotTo(newCFrame(0, -700, 0))
	new("Highlight", {
		DepthMode = Enum.HighlightDepthMode.Occluded,
		FillColor = Color3.fromRGB(6, 8, 14),
		FillTransparency = 0,
		OutlineColor = Color3.fromRGB(70, 120, 255),
		OutlineTransparency = 0.1,
		Adornee = petClone,
	}, petClone)
	petClone.Parent = self.show.ctx.folder
	return self:keep(petClone)
end

function HuntRite:_Mythic(_: number, p: number)
	local fx = self.fx
	local tl = self.tl
	local s = self.S
	local h = self.H
	local d = self.d

	local col = self.col
	self:once("in", true, function()
		if fx then
			fx:grade(Color3.fromRGB(255, 226, 222), -0.22, 0.34, -0.2, 9)
			fx:aura(0)
		end
	end)
	for i, v in ipairs({ 0.12, 0.38, 1, 1.22 }) do
		self:once("h" .. i, v <= p, function()
			self.show:cue("heartbeat", { i = i })
			self.beat = p
		end)
	end
	local difference = p - (self.beat or -9)
	if self.show.E then
		self.show.E.swell = 0.09 * h / 5 * math.exp(-9 * difference)
			+ (if self.hitAt then 0.34 * h / 5 * math.exp(-7 * (p - self.hitAt)) else 0)
	end
	local function fn()
		return self:P(0, h * 0.52, -self.Rr * 0.9)
	end
	self:once("one", p >= 0.62, function()
		self.hitAt = p
		tl.crackU = 0.72
		local at = fn()
		self.show:cue("riteHit", { n = 1, at = at })
		if fx then
			FxKit.Burst(fx.folder, newCFrame(self:center()), {
				{ "spike", 1, { s = h * 0.3 } },
				{ "streak", 30, { s = 1.6, sp = 1.3 } },
				{ "shard", 16, { s = 1, c = fx:shell() } },
				{ "spark", 20, { s = 1.2 } },
			}, { c = col })
			fx:groundHit(self.egg.ground, 1.3, col, {
				ripple = true,
				hold = 5,
				stay = true,
				up = s.UpVector,
				smoke = 0.35,
			})
			fx:flash(self:center(), col, 26, 3, 0.4)
			fx:pop(0.1)
		end
		tl:kick(1.9, 0.5, s.LookVector)
		tl:stop(0.13)
	end)
	self:once("still", p >= 0.78, function()
		if fx then
			FxKit.Freeze(fx.folder, 0.12)
			fx:grade(Color3.fromRGB(240, 206, 206), -0.62, 0.44, -0.27, 14)
		end
		self.show:cue("riteHush", {})
	end)
	self:once("two", p >= 1.52, function()
		self.hitAt = p
		tl.crackU = 1
		local at = fn()
		if fx then
			FxKit.Freeze(fx.folder, 1)
			fx:ink(self:center(), 0.13, col)
			FxKit.Burst(fx.folder, newCFrame(self:center()), {
				{ "spike", 1, { s = h * 0.62 } },
				{ "flash", 1, { s = h * 0.2 } },
				{ "streak", 60, { s = 2.6, sp = 1.8 } },
				{ "shard", 34, { s = 1.4, sp = 1.5, c = fx:shell() } },
				{ "spark", 40, { s = 1.6, sp = 1.8 } },
				{ "wisp", 10, { s = 0.7, sp = 6 } },
			}, { c = col })
			fx:groundHit(self.egg.ground, 2.6, col, {
				ripple = true,
				hold = 8,
				stay = true,
				up = s.UpVector,
				smoke = 0.5,
			})
			local endZ = tl.endZ or -9
			fx.noSlab = {
				self:P(-d * 0.78, 1, -d * 1.1),
				self:P(0, 1, 0),
				self:P(-6.4, 1, endZ - 7.6),
				self:P(-0.8, 1, endZ * 0.5),
				self:P(-6.4, 1, endZ - 7.6),
				self:P(0, 1, endZ),
			}
			fx:slabs(self.egg.ground, s.UpVector, if fx.high then 20 else 9, self.Rr + 2, self.Rr + 13, 4.6, 1.3, 1.5)
			fx.noSlab = nil
			FxKit.Pillar(fx.folder, self.egg.ground, { c = col, w = 9, h = 90, dur = 0.7 })
			fx:pop(0.16)
		end
		self.show:cue("riteHit", { n = 2, at = at })
		tl:kick(3.4, 0.9, s.LookVector)
		tl:stop(0.2)
	end)
	if p >= 1.62 then self:finish() end
	if p < 0.78 then
		local t = smooth(p / 0.62)
		return
			self:P(d * lerp(0.62, 0.5, t), h * lerp(0.36, 0.42, t), -d * lerp(0.92, 0.8, t)),
			self:P(0, h * 0.5, 0),
			lerp(48, 42, t) + 9 * seg(p, 0.62, 0.6799999999999999),
			lerp(-2, 2, t),
			16
	end
	if not self.cut1 then
		self.cut1 = true
		tl.cut = true
	end
	local t = seg(p, 0.78, 1.52)
	return
		self:P(-d * lerp(0.86, 0.72, t), h * 0.16 + 0.6, -d * lerp(1.2, 1.02, t)),
		self:P(0, h * 0.58, 0),
		lerp(46, 39, t) + 16 * seg(p, 1.52, 1.58),
		lerp(5, 8, t),
		20
end

function HuntRite:_Secret(_: number, p: number)
	local fx, tl, h, d = self.fx, self.tl, self.H, self.d

	self:once("in", true, function()
		self.show:cue("riteStop", {})
		if fx then
			FxKit.Freeze(fx.folder, 0.02)
			fx:grade(Color3.fromRGB(222, 232, 240), -1, 0.3, -0.12, 40)
			fx:aura(0)
			fx.tip.to = 0
		end
		self.sh = self:shade((max(h * 2.5, 15)))
	end)

	local list = {
		{ 0.42, 0.34, 0.2, 0.34 },
		{ 0.86, -0.42, 0.42, 0.44 },
		{ 1.24, 0.16, -0.24, 0.56 },
		{ 1.52, -0.3, -0.1, 0.62 },
		{ 1.7, 0.5, 0.46, 0.7 },
	}
	self.cr = self.cr or {}
	for i, item in ipairs(list) do
		self:once("c" .. i, item[1] <= p, function()
			if fx then
				self.cr[i] = {
					a = FxKit.Flat(fx.folder, {
						cf = newCFrame(0, -500, 0),
						tex = FxKit.T.crackglow,
						c = color2,
						size = 1,
						a = 1,
						b = 5,
						spin = i * 1.9,
					}),
					b = FxKit.Flat(fx.folder, {
						cf = newCFrame(0, -500, 0),
						tex = FxKit.T.crack,
						c = Color3.fromRGB(8, 10, 20),
						le = 0,
						size = 1,
						a = 1,
						b = 1,
						spin = i * 1.9,
					}),
					t = p,
				}
			end
			self.show:cue("fracture", { i = i })
			tl:kick(0.35 + 0.12 * i, 0.16)

			if i == 2 or i == 4 or i == 5 then
				self.look0 = p
				self.lookLen = if i == 5 then 0.16 else 0.09
			end
		end)
	end
	if self.sh then
		local shOn = self.look0 and p - self.look0 < self.lookLen
		if shOn ~= self.shOn then
			self.shOn = shOn
			local position = self:P(0, 0, self.Rr + 5)
			self.sh:PivotTo(if shOn then CFrame.lookAt(position, position + self.S.LookVector) else newCFrame(0, -700, 0))
			if fx then
				fx:grade(
					if shOn then Color3.fromRGB(150, 176, 200) else Color3.fromRGB(222, 232, 240),
					-1,
					if shOn then 0.7 else 0.3,
					if shOn then -0.28 else -0.12,
					60
				)
			end
		end
	end
	local currentCamera = Workspace.CurrentCamera
	local center = self:center()
	for k, v in pairs(self.cr) do
		local item = list[k]
		local v2 = (center - currentCamera.CFrame.Position).Magnitude * 0.62
		local product = 2 * v2 * math.tan(rad(currentCamera.FieldOfView) / 2)
		local cframe = currentCamera.CFrame * newCFrame(item[2] * product, item[3] * product * 0.9, -v2)
		local size = product * item[4] * 1.5 * (0.7 + 0.3 * outc((p - v.t) / 0.08))
		local cf = self:face(cframe.Position)
		v.a:Set({ cf = cf, size = size })
		v.b:Set({ cf = cf * newCFrame(0, -0.05, 0), size = size * 1.06 })
	end
	self:once("break", p >= 2, function()
		if fx then
			for _, v in pairs(self.cr) do
				v.a:Destroy()
				v.b:Destroy()
			end
			self.cr = {}
			FxKit.Freeze(fx.folder, 1)
			local cframe = currentCamera.CFrame
			local instance = FxKit.Host(
				fx.folder,
				cframe * newCFrame(0, 0, -11) * CFrame.Angles(math.rad(90), 0, 0),
				Vector3.new(24, 0.4, 14)
			)
			FxKit.Emit(instance, "shard", {
				c = Color3.fromRGB(170, 200, 216),
				l = white,
				s = 3.4,
				shape = "Box",
				spread = Vector2.new(70, 70),
				sp = 0.7,
				life = 1.5,
				g = 0.5,
			}):Emit(math.floor(70 * FxKit.Q()))
			FxKit.Emit(instance, "shard", {
				c = color2,
				s = 1.6,
				shape = "Box",
				spread = Vector2.new(80, 80),
				sp = 1,
				life = 1.3,
				g = 0.5,
			}):Emit(math.floor(50 * FxKit.Q()))
			task.delay(3, function() instance:Destroy() end)
			fx:ink(center, 0.12, color2)
			fx:grade(Color3.fromRGB(150, 160, 214), -0.35, 0.4, -0.2, 20)
		end
		self.show:dark(0.16, 0.05)
		tl.crackU = 1
		self.show:cue("shatter", {})
		tl:kick(2.4, 0.6)
		tl:stop(0.08)
	end)
	if p >= 2.5 then
		self.show:dark(1, 1.4)
		self:finish()
	end

	local t = smooth(p / 2)
	return
		self:P(d * lerp(0.5, 0.2, t), h * lerp(0.5, 0.42, t), -d * lerp(1.12, 0.94, t)),
		self:P(0, h * 0.52, 0),
		lerp(50, 43, t),
		lerp(-3, 2, t),
		14
end

function HuntRite:_Divine(_: number, p: number)
	local fx, tl, h, d = self.fx, self.tl, self.H, self.d

	local e = self.show.E
	local ground = self.egg.ground
	self:once("in", true, function()
		if fx then
			fx:grade(Color3.fromRGB(236, 232, 224), -0.3, 0.12, -0.1, 7)
			fx:aura(0)
			FxKit.Freeze(fx.folder, 0.3)
		end
		self.show:cue("riteStop", { soft = true })
	end)
	self:once("open", p >= 0.5, function()
		if not fx then return end
		FxKit.Freeze(fx.folder, 1)
		self.cl = self:keep(FxKit.Column(fx.folder, ground - Vector3.new(0, 2, 0), ground + Vector3.new(0, 130, 0), {
			c = color,
			l = Color3.fromRGB(255, 247, 224),
			tile = 24,
		}))
		self.rings = {}
		for i = 1, 3 do
			self.rings[i] = FxKit.Flat(fx.folder, {
				cf = newCFrame(0, -500, 0),
				tex = if i == 2 then FxKit.T.sigil else FxKit.T.ring,
				c = color:Lerp(white, 0.25),
				size = 1,
				a = 0,
				b = 2.2,
			})
			self:keep(self.rings[i])
		end
		self.ry = self:keep(FxKit.Flat(fx.folder, {
			cf = newCFrame(0, -500, 0),
			tex = FxKit.T.rays,
			c = color,
			size = 10,
			a = 0,
			b = 2,
		}))
		local keep = self:keep(FxKit.Host(fx.folder, newCFrame(ground + Vector3.new(0, 12, 0)), Vector3.new(24, 20, 24)))
		self.fe = FxKit.Emit(keep, "feather", { c = color, s = 1.15, shape = "Box", rate = 15 })
		self.fe:Emit(10)
		FxKit.Emit(
			self:keep(FxKit.Host(fx.folder, newCFrame(ground + Vector3.yAxis), Vector3.new(16, 1, 16))),
			"spark",
			{ c = color, s = 0.8, shape = "Box", spread = Vector2.new(5, 5), sp = 0.42, life = 3, rate = 24 }
		)
		fx:grade(Color3.fromRGB(255, 243, 216), 0.02, 0.1, -0.03, 2.4)
		self.show:cue("ascendEgg", {})
	end)

	local lift = 7.5 * smoother(seg(p, 0.6, 2.9)) + sin(p * 2.4) * 0.18 * seg(p, 1, 2)
	if e then
		e.lift = lift
		e.tilt = CFrame.Angles(0, 0.9 * smooth(seg(p, 0.6, 3.2)), 0)
	end

	tl.crackU = 0.55 + 0.35 * smooth(seg(p, 1.6, 3.2))

	self:once("quiet", p >= 2.75, function()
		self.show:cue("riteHush", { soft = true })
		if self.fe then self.fe.TimeScale = 0.25 end
	end)
	self:once("glow", p >= 3.2, function()
		tl.crackU = 1
		self.show:cue("divineLight", {})
	end)
	if self.cl then
		local sum = 3.2 * outc(seg(p, 0.5, 1.1)) + 3 * smooth(seg(p, 1.2, 2.8)) + 9 * inc(seg(p, 3.1, 3.7))
		self.cl.Set(sum, 0.78, 1.7)
		local center = self:center()
		for i, ring in ipairs(self.rings) do
			local smoothed = smooth(seg(p, 0.7 + 0.4 * i, 1.3 + 0.4 * i))
			ring:Set({
				cf = newCFrame(center + Vector3.yAxis * ((i - 2) * h * 0.55 + sin(p * 1.6 + i) * 0.3))
					* CFrame.Angles(sin(p + i) * 0.1, 0, cos(p * 0.8 + i) * 0.1),
				size = (self.Rr * 2 + 6 - math.abs(i - 2) * 1.6) * (0.6 + 0.4 * smoothed),
				a = 0.85 * smoothed,
				spin = p * (i == 2 and -0.5 or 0.4),
			})
		end

		self.ry:Set({
			cf = self:face(center, h * 0.8),
			size = h * (3.4 + 2.4 * smooth(seg(p, 2.9, 3.7))),
			a = 0.55 * smooth(seg(p, 1, 2.4)) + 0.4 * seg(p, 3.1, 3.7),
			spin = p * 0.22,
		})
	end
	if p >= 3.7 then
		if e then e.lift = lift end
		self:finish()
	end
	local t = smoother(seg(p, 0, 3.2))
	local center = self:center()

	return
		self:P(lerp(-d * 0.86, -d * 0.6, t), lerp(1.4, 2.6, t), lerp(-d * 1.05, -d * 1.75, t)),
		center + Vector3.yAxis * lerp(0.2, 1, t),
		lerp(50, 47, t),
		0,
		8
end

function HuntRite:_Cosmic(p: number, p2: number)
	local fx = self.fx
	local tl = self.tl
	local h = self.H
	local d = self.d
	local show = self.show

	local e = show.E
	self:once("in", true, function()
		if fx then
			fx:aura(0)
			fx:grade(Color3.fromRGB(216, 206, 255), -0.35, 0.2, -0.08, 8)
			if fx.ecl then fx.ecl.amt = 0.2 end
		end
		show:cue("riteStop", {})
	end)

	for i, v in ipairs({ 0.16, 0.3, 0.44, 0.52 }) do
		self:once("fl" .. i, v <= p2, function()
			show:dark(if i % 2 == 1 then 0.25 else 0.9, 0.01)
			show:cue("flicker", { i = i })
		end)
	end
	self:once("off", p2 >= 0.62, function()
		self.black = self:keep(new("Frame", {
			BackgroundColor3 = black,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(-300, -200),
			Size = UDim2.new(1, 600, 1, 400),
			ZIndex = 80,
		}, show.ctx.gui))
		show:dark(0, 0)
		show:cue("blackout", {})
		if e and e.lookFx then
			pcall(e.lookFx.Destroy, e.lookFx)
			e.lookFx = nil
		end
	end)

	if self.black and p2 > 0.78 and p2 < 1.62 then
		if not self.lbl then
			self.lbl = new("TextLabel", {
				BackgroundTransparency = 1,
				Font = Enum.Font.FredokaOne,
				Text = "",
				TextColor3 = Color3.fromRGB(226, 220, 240),
				TextSize = 46 * show.ctx.uiScale,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.fromOffset(700, 60),
				ZIndex = 81,
			}, self.black)
		end
		local rounded = math.floor(21 * seg(p2, 0.78, 1.44))
		if rounded ~= self.n then
			self.n = rounded
			self.lbl.Text = ("What have you done..."):sub(1, rounded)
			if rounded > 0 and ("What have you done..."):sub(rounded, rounded) ~= " " then
				show:cue("key", { i = rounded })
			end
		end
	end
	self:once("hole", p2 >= 1.5, function()
		if self.lbl then self.lbl:Destroy() end
		if fx then
			FxKit.Freeze(fx.folder, 1)
			fx.mode = "hole"
			self.rad = 0.4
			fx:void(150)
			fx:halo(function() return self:center() + Vector3.yAxis * h * 0.35 end, 0.3, self.col, 34)
			fx.eggHalo = true
			fx.ecl.t = 1
			local keep = self:keep(FxKit.Host(fx.folder, newCFrame(self:center()), Vector3.new(34, 34, 34)))
			self.suck = {
				FxKit.Emit(keep, "wisp", {
					c = self.col,
					s = 0.5,
					shape = "Sphere",
					surface = true,
					inward = true,
					sp = 2.4,
					life = 1.2,
				}),
				FxKit.Emit(keep, "rock", {
					c = fx:dust(),
					s = 1.1,
					shape = "Sphere",
					surface = true,
					inward = true,
					sp = 0.85,
					g = 0,
					life = 1,
				}),
				FxKit.Emit(keep, "streak", {
					c = self.col,
					s = 1.2,
					shape = "Sphere",
					surface = true,
					inward = true,
					sp = 0.5,
					life = 3,
				}),
			}
			fx:grade(Color3.fromRGB(206, 190, 255), 0.18, 0.26, 0, 30)
		end
		show:cue("holeOpens", {})
	end)
	if self.black and p2 >= 1.62 and p2 < 3.72 then
		local backgroundTransparency = seg(p2, 1.62, 2.12)
		self.black.BackgroundTransparency = backgroundTransparency
		if backgroundTransparency >= 1 then self.black.Visible = false end
	end
	local result = seg(p2, 1.62, 3.5)
	if self.suck then
		local v = if p2 < 3.5 then 1 else 0
		self.suck[1].Rate, self.suck[2].Rate, self.suck[3].Rate = (14 + 46 * result) * FxKit.Q() * v, (8 + 40 * result) * FxKit.Q() * v, (20 + 130 * result) * FxKit.Q() * v
		local ecl = fx.ecl
		if ecl then
			if p2 < 3.5 then
				ecl.r = lerp(0.3, max(h * 0.85, 4), outc(seg(p2, 1.52, 2.52))) * (1 + 0.3 * result)
			else
				ecl.r = lerp(ecl.r, 0.05, 1 - math.exp(-p * 26))
			end
			ecl.behind = lerp(34, 20, result)
		end
	end
	if e then
		e.lift = 2.6 * smoother(result) * (h / 5)
		local v = result * result * 0.09
		e.tilt = CFrame.Angles(sin(p2 * 47) * v, p2 * 0.4 * result, sin(p2 * 53 + 1) * v)
		if p2 > 1.62 then tl.crackU = 0.5 + 0.5 * result end
	end
	if p2 > 1.62 and p2 < 3.5 then
		self.q = (self.q or 0) - p
		if self.q <= 0 and fx then
			self.q = lerp(0.3, 0.07, result)
			tl:kick(0.25 + 0.6 * result, 0.2)
			local angle = random:NextNumber(0, 2 * math.pi)
			local center = self:center()
			fx:bolt(center + newVector3(cos(angle) * 15, random:NextNumber(-2, 13), sin(angle) * 6), center, {
				col = self.col,
				w = 0.2,
				n = 7,
				amp = 0.1,
				life = 0.13,
			})
		end
	end
	self:once("fall", p2 >= 3.5, function()
		show:cue("collapse", {})
		if fx then
			fx:pop(0.12)
			for _, v in ipairs(self.suck) do
				v.Enabled = false
			end
		end
	end)
	self:once("none", p2 >= 3.72, function()
		if self.black then self.black.Visible, self.black.BackgroundTransparency = true, 0 end
		show:cue("nothing", {})
		if fx then
			local pt = new("ImageLabel", {
				BackgroundTransparency = 1,
				Image = FxKit.T.glow,
				ImageColor3 = white,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(26, 26),
				ZIndex = 82,
			}, self.black)
			self.pt = pt
		end
	end)
	if self.pt then
		local result2 = seg(p2, 3.72, 4.2)
		self.pt.Size = UDim2.fromOffset(30 - 18 * result2, 30 - 18 * result2)
		self.pt.ImageTransparency = sin(p2 * 40) ^ 2 * 0.1
	end
	if p2 >= 4.2 then
		tl.crackU = 1
		show:dark(0.1, 0)
		show:dark(1, 3.4)
		if fx then fx:void(nil, 3.2) end
		self:finish()
	end

	local t = smooth(seg(p2, 1.52, 3.5))

	local result2 = inc(seg(p2, 3.5, 3.72))
	if p2 < 1.52 then
		return self:P(d * 0.55, h * 0.4, -d * 0.86), self:P(0, h * 0.5, 0), 46, sin(p2 * 9) * 6 * seg(p2, 0.1, 0.5), 14
	end
	if not self.cut1 then
		self.cut1 = true
		tl.cut = true
	end
	return
		self:P(lerp(-d * 0.62, -d * 0.42, t), lerp(1.3, 2.4, t), lerp(-d * 2.35, -d * 1.8, t) + 5 * result2),
		self:center() + Vector3.yAxis * lerp(1.8, 0.8, t),
		lerp(50, 62, t) - 24 * result2,
		lerp(-7, 9, t),
		12
end
return HuntRite