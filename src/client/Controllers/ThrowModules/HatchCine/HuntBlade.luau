local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local parent = script.Parent
local FxKit = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FxKit"))
require(parent:WaitForChild("HuntBody"))
local HuntClips = require(parent:WaitForChild("HuntClips"))
local newVector3, newCFrame = Vector3.new, CFrame.new
local _ = Color3.new(1, 1, 1)
local sin, cos = math.sin, math.cos
local max, min = math.max, math.min
local fromRGB = Color3.fromRGB
local result = fromRGB(255, 190, 64)
local backgroundColor = fromRGB(255, 240, 196)
local result2 = fromRGB(150, 82, 8)
local _ = Random.new()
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
local HuntBlade = {}

local function Calm(z0: number)
	local fL = { -0.66, z0 - 1.1, 8, 0, 0, 1 }
	local fR = { 0.7, z0 + 0.62, -26, 0, 0, 1 }
	local fL2 = { 0.55, z0 + 0.42, -186, 0, 0, 1 }
	local fR2 = { -0.55, z0 - 0.42, -208, 0, 0, 1 }
	return {
		len = 60, {
			t = 0, root = { 0, -1.46, z0, 6, -20, 0 }, W = { -10, 18, 0 }, N = { 20, -8, 0 }, RS = { 16, 0, 78 },
			RE = { 4, 0, 0 }, LS = { 70, 0, -14 }, LE = { 36, 0, 0 }, sp = { -68, -17, 0.2, 0, 0.62, 0 },
			fL = { -0.85, z0 - 1.3, 6, 0, 0, 1 }, fR = { 0.8, z0 + 1.7, -46, 0, 26, 1 },
		},
		{
			t = 0.62,
			e = "soft",
			root = { 0, -0.3, z0 - 0.3, 4, -3, 0 },
			W = { -2, 4, 0 },
			N = { 14, 0, 0 },
			RS = { 40, 0, 44 },
			RE = { 40, 0, 0 },
			LS = { 10, 0, -18 },
			LE = { 24, 0, 0 },
			sp = { -30, 52, 0.48, 0, 0.62, 0 },
			fL = fL,
			fR = fR,
		},
		{
			t = 1,
			e = "soft",
			root = { 0, -0.12, z0 - 0.3, 0, 1, 0 },
			W = { 1, 0, 0 },
			N = { 10, 0, 0 },
			RS = { 38, 0, 32 },
			RE = { 56, 0, 0 },
			LS = { 0, 0, -14 },
			LE = { 14, 0, 0 },
			sp = { -10, 86, 0.52, 0, 0.62, 0 },
			fL = fL,
			fR = fR,
		},
		{
			t = 1.5, root = { 0, -0.2, z0 - 0.15, -96, 0, 0 }, W = { 0, -16, 0 }, N = { 6, -26, 0 }, RS = { 40, 0, 32 },
			RE = { 56, 0, 0 }, LS = { 6, 0, -18 }, LE = { 18, 0, 0 }, sp = { -90, 84, 0.52, 0, 0.62, 0 },
			fL = { -0.1, z0 - 0.6, -96, 0.22, 8, 1 }, fR = { 0.1, z0 + 0.5, -110, 0.02, 14, 1 },
		},
		{
			t = 2.05,
			e = "soft",
			root = { 0, -0.1, z0, -180, 2, 0 },
			W = { 2, 0, 0 },
			N = { 14, 0, 0 },
			RS = { 40, 0, 30 },
			RE = { 60, 0, 0 },
			LS = { -2, 0, -13 },
			LE = { 12, 0, 0 },
			sp = { -180, 88, 0.52, 0, 0.62, 0 },
			fL = fL2,
			fR = fR2,
		},
		{
			t = 4.4,
			e = "soft",
			root = { 0, -0.13, z0, -180, 3, 0 },
			W = { 3, 0, 0 },
			N = { 26, 0, 0 },
			RS = { 40, 0, 30 },
			RE = { 60, 0, 0 },
			LS = { -2, 0, -13 },
			LE = { 13, 0, 0 },
			sp = { -180, 88, 0.52, 0, 0.62, 0 },
			fL = fL2,
			fR = fR2,
		},
	}
end

local function Still(z0: number)
	local fL = { 0.8, z0 + 1.5, -186, 0, 0, 1 }
	local fR = { -0.85, z0 - 1.55, -236, 0, 0, 1 }
	return {
		len = 60, {
			t = 0, e = "soft", root = { 0, -0.13, z0, -180, 3, 0 }, W = { 3, 0, 0 }, N = { 26, 0, 0 },
			RS = { 40, 0, 30 }, RE = { 60, 0, 0 }, LS = { -2, 0, -13 }, LE = { 13, 0, 0 },
			sp = { -180, 88, 0.52, 0, 0.62, 0 },
			fL = { 0.55, z0 + 0.42, -186, 0, 0, 1 }, fR = { -0.55, z0 - 0.42, -208, 0, 0, 1 },
		}, {
			t = 0.5, root = { 0, -0.62, z0 - 0.1, -198, -4, -1 }, W = { -3, -12, 0 }, N = { 10, 24, 0 },
			RS = { 48, 0, 16 }, RE = { 74, 0, 0 }, LS = { 46, 0, -20 }, LE = { 56, 0, 0 },
			sp = { -100, 34, 0.48, 0.5, 0.62, 0 },
			fL = { 0.72, z0 + 1.1, -186, 0.12, 0, 1 }, fR = { -0.8, z0 - 1.2, -228, 0, 10, 1 },
		},
		{
			t = 1,
			e = "soft",
			root = { 0, -1.22, z0 - 0.35, -214, -13, -3 },
			W = { -8, -22, 0 },
			N = { 12, 44, 0 },
			RS = { 34, 0, -8 },
			RE = { 78, 0, 0 },
			LS = { 40, 0, -16 },
			LE = { 74, 0, 0 },
			sp = { -16, -6, 0.5, 1, 0.66, 0 },
			fL = fL,
			fR = fR,
		},
		{
			t = 3.4,
			e = "soft",
			root = { 0, -1.34, z0 - 0.4, -216, -14, -3 },
			W = { -9, -24, 0 },
			N = { 13, 47, 0 },
			RS = { 34, 0, -10 },
			RE = { 80, 0, 0 },
			LS = { 40, 0, -16 },
			LE = { 76, 0, 0 },
			sp = { -14, -7, 0.5, 1, 0.66, 0 },
			fL = fL,
			fR = fR,
		},
	}
end

local function After(z1: number)
	local fL = { 0.55, z1 + 2.3, -182, 0, 0, 1 }
	local fR = { -0.55, z1 - 2.7, -208, 0, 40, 1 }
	return {
		len = 60,
		{
			t = 0,
			e = "soft",
			root = { 0, -1.55, z1, -190, -24, 0 },
			W = { -14, 20, 0 },
			N = { 24, -8, 0 },
			RS = { -8, 0, 74 },
			RE = { 5, 0, 0 },
			LS = { 58, 0, -34 },
			LE = { 58, 0, 0 },
			sp = { -300, 5, 0.14, 0, 0.62, 0 },
			fL = fL,
			fR = fR,
		},
		{
			t = 0.95,
			e = "soft",
			root = { 0, -1.6, z1 + 0.06, -190, -25, 0 },
			W = { -15, 21, 0 },
			N = { 22, -8, 0 },
			RS = { -8, 0, 75 },
			RE = { 5, 0, 0 },
			LS = { 58, 0, -34 },
			LE = { 58, 0, 0 },
			sp = { -300, 4, 0.14, 0, 0.62, 0 },
			fL = fL,
			fR = fR,
		},
		{
			t = 1.45, root = { 0, -0.5, z1 + 0.3, -184, -5, 0 }, W = { -4, 8, 0 }, N = { -10, -4, 0 },
			RS = { 60, 0, 70 }, RE = { 44, 0, 0 }, LS = { 8, 0, -26 }, LE = { 20, 0, 0 },
			sp = { -262, 56, 0.36, 0, 0.62, 0 },
			fL = { 0.55, z1 + 1, -184, 0.04, 4, 1 }, fR = { -0.55, z1 - 0.6, -206, 0.12, 12, 1 },
		}, {
			t = 1.78, e = "hit", root = { 0, -0.14, z1 + 0.3, -180, 1, 0 }, W = { 1, 0, 0 }, N = { -14, 0, 0 },
			RS = { 40, 0, 32 }, RE = { 58, 0, 0 }, LS = { -2, 0, -13 }, LE = { 12, 0, 0 },
			sp = { -180, 89, 0.52, 0, 0.62, 0 },
			fL = { 0.55, z1 + 0.75, -186, 0, 0, 1 }, fR = { -0.55, z1 - 0.1, -208, 0, 0, 1 },
		}, {
			t = 5, e = "soft", root = { 0, -0.16, z1 + 0.3, -180, 1, 0 }, W = { 1, 0, 0 }, N = { -10, 0, 0 },
			RS = { 40, 0, 32 }, RE = { 58, 0, 0 }, LS = { -2, 0, -13 }, LE = { 13, 0, 0 },
			sp = { -180, 89, 0.52, 0, 0.62, 0 },
			fL = { 0.55, z1 + 0.75, -186, 0, 0, 1 }, fR = { -0.55, z1 - 0.1, -208, 0, 0, 1 },
		},
	}
end

local function brush(x: number)
	return (0.55 + 0.45 * outc(x / 0.05)) * (sin(x * 7.3 + 0.6) * 0.28 + 0.72) * (1 - 0.72 * smooth((x - 0.7) / 0.3))
end
local function Enso(folder, cf: CFrame, r: number)
	local host = FxKit.Host(folder, cf)
	local v = r * 0.17

	local list = {}
	local function at(p: number, p2: number): Vector3
		local angle = p * math.rad(-338) + math.rad(-116)
		return (newVector3(cos(angle) * r * p2, sin(angle) * r * p2, 0))
	end

	local function on(p: number, p2: number): CFrame
		local angle = p * math.rad(-338) + math.rad(-116)
		local vector3 = newVector3(sin(angle), -cos(angle), 0)
		return CFrame.fromMatrix(at(p, p2), vector3, Vector3.zAxis:Cross(vector3))
	end
	local function strip(
		p: number,
		p2: number,
		p3: number,
		callback,
		callback2,
		color: Color3,
		lightEmission: number,
		p4: number,
		zOffset: number
	)
		for i = 0, p - 1 do
			local lerped = lerp(p2, p3, i / p)
			local z = lerp(p2, p3, (i + 1) / p)
			local attachment = Instance.new("Attachment")
			local attachment2 = Instance.new("Attachment")
			attachment.CFrame = on(lerped, callback(lerped))
			attachment.Parent, attachment2.Parent = host, host
			local beam = Instance.new("Beam")
			beam.Attachment0 = attachment
			beam.Attachment1 = attachment2
			beam.FaceCamera = false
			beam.Segments = 8
			beam.Color = ColorSequence.new(color)
			beam.LightEmission = lightEmission
			beam.LightInfluence = 0
			beam.Brightness = p4
			beam.ZOffset = zOffset
			beam.Transparency, beam.Enabled, beam.Width0 = NumberSequence.new(0), false, callback2(lerped)
			beam.Parent = host
			local v = { b = beam, c = attachment2, a = lerped, z = z, v = -1, base = p4 }
			function v.to(p: number)
				if v.v == p then return end
				v.v = p
				local curveSize = r * math.rad(338) * (p - lerped) / 3
				attachment2.CFrame = on(p, callback(p))
				local width1 = callback2(p)
				beam.CurveSize0 = curveSize
				beam.CurveSize1 = curveSize
				beam.Width1 = width1
			end
			table.insert(list, v)
		end
	end
	local function fn(): number
		return 1
	end
	local flag = FxKit.Q() > 0.6
	strip(if flag then 20 else 14, 0, 0.86, fn, function(p)
		return v * brush(p) * 1.3
	end, result2, 0, 1, -0.4)
	strip(if flag then 20 else 14, 0, 0.88, fn, function(p)
		return v * brush(p)
	end, result, 0.35, 2, 0)
	strip(
		if flag then 18 else 12,
		0.01,
		0.8,
		function(x) return sin(x * 19) * 0.006 + 1.012 end,
		function(p)
			return v * brush(p) * 0.34
		end,
		backgroundColor,
		0.8,
		3,
		0.3
	)

	for i = 1, if flag then 5 else 3 do
		local v2 = (i - 3) * 0.021
		strip(3, 0.8, i * 7 % 5 * 0.02 + 0.9, function(x)
			return 1 + v2 * (1 + 1.4 * smooth((x - 0.8) / 0.18))
		end, function(x)
			return v * 0.11 * (1 - smooth((x - 0.86) / 0.14) * 0.8)
		end, result, 0.4, 2, 0.1)
	end
	local v2 = { host = host, r = r, cf = cf }
	function v2.at(value: number)
		return cf * at(math.clamp(value, 0, 1), 1)
	end
	function v2.Set(value: number)
		for _, item in ipairs(list) do
			local enabled = item.a < value - 0.002
			if enabled then item.to((min(value, item.z))) end
			if item.b.Enabled ~= enabled then item.b.Enabled = enabled end
		end
	end
	function v2.Glow(x: number)
		for _, item in ipairs(list) do
			item.b.Brightness = item.base * x
		end
	end
	function v2.Destroy()
		host:Destroy()
	end
	v2.Set(0)
	return v2
end

function HuntBlade.Story(self)
	self._Chosen = self._Divine
	function self:_Blade(_: number, p: number)
		local fx = self.fx
		local tl = self.tl
		local s = self.S
		local h = self.H
		local m = self.M
		local rv = self.rv
		local show = self.show

		local v = (show.odds and 2.35 or 1.35) + 7.93
		local v2 = v + 2.5
		self.needAt = 7.83
		local z0 = self.z0
		if not self.k then
			local z1 = max(self.Rr + 7.5, self.cD + 8)
			local zr = self.Rr + 1.6
			local r = h * 0.86 + 2.6
			self.k = {
				calm = Calm(z0),
				still = Still(z0),
				after = After(z1),
				z1 = z1,
				zr = zr,
				r = r,
				ry = max(h * 0.78, r - 1.1),
			}
			self.k.ring = CFrame.fromMatrix(self:P(0, self.k.ry, zr), -s.RightVector, Vector3.yAxis)
		end
		local k = self.k

		if p < 4.35 then
			self:pose(k.calm, p, { blend = 0.3 })
		elseif p < 6.1 then
			self:pose(k.still, p - 4.35, { blend = 0.12 })
		elseif p < v + 0.32 then
			self:pose(k.after, p - 6.1, {
				blend = 0,
				tweak = function(data)
					local remaining = 1 - outc(seg(p, 6.1, 6.3))
					data.root[3] -= 5.5 * remaining
					if remaining > 0.02 then
						data.fL[2] -= 5.5 * remaining
						data.fR[2] -= 5.5 * remaining
					end
				end,
			})
		else
			if not self.bes then
				local v3 = -self.lx
				local lz = math.abs(self.lz)
				self.bes = HuntClips.Beside(v3, lz, self:yawTo(v3, lz, 0), false)
			end
			self:pose(self.bes, p - v - 0.32, { blend = 0, eye = true })
		end

		self:once("in", true, function()
			show:cue("riteStop", { soft = true })
			show:dark(0.72, 1.2)
			if show.odds then show.odds.want = 0 end
			if not fx then return end
			fx:aura(0)
			fx.tip.to = 0
			fx:grade(fromRGB(255, 246, 228), -0.34, 0.08, -0.03, 1.6)
			local keep = self:keep(FxKit.Host(
				fx.folder,
				newCFrame(self:floor(0, z0 * 0.4) + Vector3.new(0, 12, 0)),
				Vector3.new(40, 16, 40)
			))
			self.fe = FxKit.Emit(keep, "feather", { c = result, s = 1, shape = "Box", rate = 9 })
			self.fe:Emit(8)
			local keep2 = self:keep(FxKit.Host(
				fx.folder,
				newCFrame(self:floor(0, z0 * 0.4) + Vector3.yAxis),
				Vector3.new(34, 1, 34)
			))
			self.du = FxKit.Emit(keep2, "spark", {
				c = result,
				s = 0.7,
				shape = "Box",
				spread = Vector2.new(6, 6),
				sp = 0.26,
				life = 3.6,
				rate = 18,
			})
		end)
		tl.crackU = if p < 6.1 then lerp(0.6, 0.16, smooth(seg(p, 0, 2))) elseif p < 7.88 then 0.16 else 1

		self:once("ring", p >= 1.45, function()
			show:cue("bladeRing", {})
			if not fx then return end
			self.en = self:keep(Enso(fx.folder, k.ring, k.r))
			self.pen = self:keep(FxKit.Host(fx.folder, k.ring))
			self.penE = {
				FxKit.Emit(self.pen, "spark", {
					c = result,
					s = 1.1,
					sp = 0.5,
					spread = Vector2.new(180, 180),
					rate = 90,
					life = 1.3,
				}),
				FxKit.Emit(self.pen, "glint", { c = backgroundColor, s = 0.9, sp = 0.2, rate = 14 }),
			}
			self.penL = new("PointLight", { Color = result, Range = 26, Brightness = 2.6, Shadows = false }, self.pen)
		end)
		if self.en and p < 7.88 then
			local value = seg(p, 1.45, 3.35)
			local sum = smoother(value) * 0.7 + value * 0.3
			self.en.Set(sum)
			self.pen.CFrame = newCFrame(self.en.at(sum * 0.93))
			self:once("ringEnd", value >= 1, function()
				for _, v in ipairs(self.penE) do
					v.Enabled = false
				end
				self.penL.Brightness = 1.4
				self.pen.CFrame = k.ring
			end)
			local v3 = sin(p * 2.2) * 0.12 + 1
			self.en.Glow(if p < 6.1 then v3 * (math.exp(max(0, p - 3.4) * -4) * 0.5 * (p >= 3.4 and 1 or 0) + 1) else 1)
		end

		self:once("gold", p >= 3.4, function()
			show:cue("bladeGold", {})
			show:dark(0.8, 0.8)
			if not fx then return end
			local position = self:floor(0, 0) + Vector3.new(0, 0.35, 0)
			local cframe = CFrame.fromMatrix(position, s.RightVector, s.UpVector)
			for i = 1, 3 do
				task.delay((i - 1) * 0.16, function()
					if not self.done then
						FxKit.Shock(fx.folder, cframe, {
							r0 = self.Rr,
							r = i * 16 + 34,
							dur = 1.15,
							c = if i == 2 then backgroundColor else result,
							a = 0.95,
							b = 2.6,
						})
					end
				end)
			end
			FxKit.Burst(fx.folder, cframe, {
				{ "spark", 46, { s = 1.4, sp = 1.4, spread = Vector2.new(88, 88) } },
				{ "feather", 22, { s = 1.2, sp = 7 } },
			}, { c = result })
			fx:flash(self:center(), result, 60, 4, 1)
			fx:grade(fromRGB(255, 206, 112), -1, 0.08, 0.02, 2.6)
			fx.tip.to = 1.4
			self.hl = {}
			for _, v in ipairs({ show.ctx.spear, show.ctx.spear2 }) do
				local model = type(v) == "table" and v.model
				if model then
					table.insert(self.hl, self:keep(new("Highlight", {
						FillColor = result,
						OutlineColor = result,
						FillTransparency = 1,
						OutlineTransparency = 1,
						DepthMode = Enum.HighlightDepthMode.Occluded,
						Adornee = model,
					}, fx.folder)))
				end
			end
			tl:kick(0.6, 0.5, Vector3.yAxis)
		end)
		if self.hl then
			local product = smooth(seg(p, 3.5, 4.3)) * (1 - smooth(seg(p, 7.88, 8.18)))
			for _, v3 in ipairs(self.hl) do
				v3.FillTransparency, v3.OutlineTransparency = 1 - 0.72 * product, 1 - 0.7 * product
			end
		end

		self:once("sink", p >= 4.449999999999999, function()
			show:cue("bladeSink", {})
			if fx then self.face1 = self:lamp(15, fromRGB(255, 222, 160)) end
		end)
		if self.face1 then
			self.face1.p.CFrame = newCFrame(self:P(3.6, 4.6, z0 + 5.2))
			self.face1.l.Brightness = if p < 6.1 then 2.6 * smooth(seg(p, 4.449999999999999, 5.1499999999999995)) else 0
		end
		self:once("still", p >= 5.3, function()
			show:cue("bladeStill", {})
			if fx then
				FxKit.Freeze(fx.folder, 0.05)
				fx:grade(fromRGB(255, 200, 100), -1, 0.14, -0.02, 3)
			end
			show:dark(0.62, 0.6)
		end)

		self:once("cut", p >= 6.1, function()
			show:cue("bladeCut", {})
			if fx then
				FxKit.Freeze(fx.folder, 1)
				fx:ink(self:center(), 0.1, result)
				local target = self:P(0, 2.4, z0)
				local position = self:P(0, 2.4, k.z1 - 3)
				FxKit.Burst(fx.folder, CFrame.lookAt(position, target), {
					{ "streak", 40, { s = 1.6, sp = 2.4, spread = Vector2.new(5, 5), dir = Enum.NormalId.Back } },
				}, { c = result })

				local keep = self:keep(FxKit.Column(fx.folder, target, position, {
					c = result,
					l = backgroundColor,
					tile = 30,
				}))
				FxKit.Run(0.55, function(x)
					if not keep.part.Parent then return false end
					keep.Set(0.85 * (1 - x), 0.9 * (1 - x))
				end, keep.Destroy)
			end

			local gui = show.ctx.gui
			if gui then
				local guiObject = self:keep(new("Frame", {
					BackgroundColor3 = backgroundColor,
					BorderSizePixel = 0,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1.7, 0, 0, 5),
					Rotation = -17,
					ZIndex = 58,
				}, gui))
				new("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.3, 0),
						NumberSequenceKeypoint.new(0.7, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}, guiObject)
				FxKit.Run(0.34, function(x)
					if not guiObject.Parent then return false end
					guiObject.Size = UDim2.new(1.7, 0, 0, (max(1, 7 * (1 - x) ^ 1.5)))
					guiObject.BackgroundTransparency = smooth((x - 0.4) / 0.6)
				end, function() guiObject:Destroy() end)
			end
			tl:kick(0.5, 0.2, s.LookVector)
		end)
		self:once("hang", p >= 6.3999999999999995, function()
			if fx then
				FxKit.Freeze(fx.folder, 0.035)
				fx:grade(fromRGB(255, 206, 112), -1, 0.1, 0, 2)
				fx.tip.to = 0
			end
		end)

		self:once("line", p >= 7.1499999999999995, function()
			show:cue("bladeLine", {})
			if not fx then return end
			local parent = self:keep(FxKit.Host(fx.folder, newCFrame(self:center()), Vector3.one))
			parent.Transparency, parent.Material, parent.Color = 0, Enum.Material.Neon, fromRGB(255, 214, 120)
			new("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, parent)
			self.li = {
				p = parent,
				l = new("PointLight", { Color = result, Range = 18, Brightness = 0, Shadows = false }, parent),
			}
		end)
		if self.li and p < 7.88 then
			local result3 = seg(p, 7.1499999999999995, 7.88)
			local product = (self.Rr * 2 + 0.5) * outc(seg(p, 7.1499999999999995, 7.369999999999999))
			self.li.p.Size = newVector3(max(product, 0.1), 0.05 + 0.16 * result3 ^ 3, (max(product, 0.1)))
			self.li.p.CFrame = newCFrame(self:center()) * s.Rotation * CFrame.Angles(0, 0, math.rad(17))
			self.li.l.Brightness = 5 * result3 ^ 2
			if show.E then show.E.swell = 0.02 * h / 5 * sin(p * 44) * result3 ^ 2 end
		end

		self:once("tap", p >= 7.88, function()
			show:cue("shatter", {})
			if self.li then
				self.li.p:Destroy()
				self.li = nil
			end
			self:breakEgg(1.35)
			if fx then
				FxKit.Freeze(fx.folder, 1)
				local currentCamera = Workspace.CurrentCamera
				fx:ink(self:center(), 0.08, result)

				local instance = FxKit.Flat(fx.folder, {
					cf = currentCamera.CFrame * newCFrame(0, 0, -6) * CFrame.Angles(math.rad(90), 0, 0),
					tex = FxKit.T.fract,
					c = result,
					size = 13,
					a = 1,
					b = 3,
				})
				FxKit.Run(0.34, function(x)
					if not instance.part.Parent then return false end
					instance:Set({
						cf = currentCamera.CFrame * newCFrame(0, 0, -6) * CFrame.Angles(math.rad(90), 0, 0),
						a = 1 - x ^ 2,
						size = 13 + 5 * x,
					})
				end, function() instance:Destroy() end)
				local instance2 = FxKit.Host(
					fx.folder,
					currentCamera.CFrame * newCFrame(0, 0, -11) * CFrame.Angles(math.rad(90), 0, 0),
					Vector3.new(26, 0.4, 15)
				)
				FxKit.Emit(instance2, "glass", {
					c = result,
					l = backgroundColor,
					s = 2.3,
					shape = "Box",
					spread = Vector2.new(70, 70),
					sp = 0.7,
					life = 1.5,
					g = 0.7,
				}):Emit(math.floor(56 * FxKit.Q()))
				FxKit.Emit(instance2, "glass", {
					c = backgroundColor,
					s = 1.1,
					shape = "Box",
					spread = Vector2.new(80, 80),
					sp = 1,
					life = 1.3,
					g = 0.7,
				}):Emit(math.floor(44 * FxKit.Q()))
				task.delay(3, function() instance2:Destroy() end)

				if self.en then
					for i = 0, 11 do
						FxKit.Burst(fx.folder, newCFrame(self.en.at(i / 12.6)), {
							{ "glass", 7, { s = 1.2, sp = 0.8, g = 0.8 } },
							{ "spark", 5, { s = 1.2 } },
						}, { c = if i % 3 == 0 then backgroundColor else result })
					end
					self.en.Set(0)
				end
				FxKit.Burst(fx.folder, newCFrame(self:center()), {
					{ "hit", 1, { s = h * 0.26 } },
					{ "streak", 44, { s = 2.3, sp = 1.5 } },
					{ "glass", 30, { s = 1.6, sp = 1.3 } },
					{ "feather", 30, { s = 1.2, sp = 9 } },
					{ "spark", 36, { s = 1.6, sp = 1.6 } },
				}, { c = result })
				fx:groundHit(self.egg.ground, 2.2, result, {
					ripple = true,
					hold = 40,
					stay = true,
					up = s.UpVector,
					smoke = 0.35,
				})
				fx:flash(self:center(), result, 54, 6, 0.8)
				fx:pop(0.18)
				fx:grade(fromRGB(255, 244, 222), 0.12, 0.16, -0.03, 9)
				local keep = self:keep(FxKit.Host(
					fx.folder,
					newCFrame(self:floor(0, 0) + Vector3.new(0, 2.5, 0)),
					(newVector3(self.cW * 2 + 12, 4, 12))
				))
				self.mist = FxKit.Emit(keep, "mist", {
					c = result:Lerp(fromRGB(120, 90, 60), 0.3),
					s = 1.6,
					shape = "Box",
					rate = 14,
					life = 2,
					sp = 0.5,
				})
				self.mist:Emit(12)
				if self.fe then self.fe.Rate = 12 end
			end
			show:dark(0.62, 0.35)
			tl:kick(2.6, 0.8, s.LookVector)
			tl:stop(0.1)
		end)

		self:once("shape", p >= 7.93, function()
			show:cue("storySwing", {})
			show:cue("mystery", { v = 0.5, s = 0.8, oct = 1.08, cut = v - 7.93 - 0.15 })
			rv:Stand(self:floor(0, 0), -s.LookVector, 0)
			rv:HideEggs(90)
			m.hide, m.shape, m.line = false, 1, 0.35
			self:back(result, max(self.cH * 0.62, 7), self.cW + 16)
		end)
		self:once("roll", p >= 8.23, function() self:odds(v - 7.93 - 0.3) end)
		self:once("lit", v <= p, function()
			show:cue("divineLight", {})
			self:boom()
			rv:Special()
			show:dark(0.85, 0.3)
			if self.mist then self.mist.Rate = 0 end
			if fx then
				fx:flash(rv.ground + Vector3.yAxis * self.cH * 0.6, result, 50, 5, 0.7)
				fx:pop(0.14)
				fx:groundHit(rv.ground, 2.4, result, {
					ripple = true,
					hold = 40,
					stay = true,
					up = s.UpVector,
					smoke = 0.3,
				})
				FxKit.Burst(fx.folder, newCFrame(rv.ground + Vector3.yAxis * self.cH * 0.5), {
					{ "feather", 30, { s = 1.4, sp = 10 } },
					{ "spark", 40, { s = 1.7, sp = 1.7 } },
					{ "glint", 10, { s = 1.5, sp = 12 } },
				}, { c = result })
			end
			tl:kick(1.8, 0.7, Vector3.yAxis)
			tl:stop(0.07)
		end)
		if not m.hide then
			m.cf = CFrame.lookAt(rv.ground, rv.ground + rv.mface)
				- Vector3.yAxis * self.cH * 1.1 * (1 - smooth(seg(p, 7.9799999999999995, 9.43)))
			local smoothed = smooth(seg(p, v, v + 0.4))
			m.shape = 1 - smoothed
			m.key, m.fill, m.glow, m.embers = 0.85 * smoothed, 0.4 * smoothed, 0.5 + 0.3 * smoothed, 40 * smoothed
			if v <= p and fx and fx.ecl then
				fx.ecl.dark = 0.8 * smooth(seg(p, v + 0.1, v + 0.9))
			end
		end
		self:once("fin", v2 <= p, function()
			rv:Present(0, 1)
			self.ended = true
		end)

		if p < 1.3499999999999999 then
			self:cut("a")
			local t = smooth(p / 1.45)
			local v3 = 15 + 1.5 * self.Rr
			return
				self:P(lerp(v3 + 2, v3, t), lerp(2.2, 2.6, t), z0 * 0.62),
				self:P(0, max(2.8, h * 0.55), z0 * 0.42),
				46,
				0,
				16
		elseif p < 4.5 then
			self:cut("b")
			local t = smooth(seg(p, 1.3499999999999999, 4.35))
			local difference = z0 - lerp(7.6, 9 + k.r * 0.2, t)
			local lerped = lerp(7.4, 6.6, t)

			return
				self:P(lerped, lerp(1.2, 1.7, t), difference),
				self:P(lerped * 0.16, lerp(k.ry * 0.7, k.ry * 0.92, t), k.zr),
				lerp(54, 58, t),
				0,
				12
		elseif p < 6.1 then
			self:cut("c")
			local t = smooth(seg(p, 4.5, 6.1))
			local sum = self:chest() + Vector3.yAxis * lerp(0.1, 0.7, t)
			return
				self:P(lerp(6.2, 4.7, t), lerp(2.3, 2.5, t), z0 + lerp(6.6, 5.4, t)),
				sum,
				lerp(46, 40, t),
				lerp(0, -2, t),
				30
		end
		local t = smooth(seg(p, 8.03, 9.53))
		if v > p then
			self:cut("d")
			local t2 = seg(p, 6.1, 7.88)
			local max2 = max(self.cH, k.ry + k.r * 0.6)
			local sum = k.z1 + lerp(9.2, 8.4, t2) + t * max(0, self.cH - 9) * 0.55
			local result3 = self:P(
				lerp(1.4, 0.2, t),
				lerp(lerp(3, 3.3, t2), min(self.cH * 0.55, max2 * 0.6) + 0.6, t),
				lerp(k.z1 * 0.5, 0, t)
			)
			return
				self:P(lerp(6.4, 5.8, t2) - t * 0.4, lerp(1.7, 1.5, t2), sum),
				result3,
				lerp(54, 50, t2) + 8 * t + math.exp(max(0, p - 7.88) * -7) * 5 * (p >= 7.88 and 1 or 0),
				lerp(-3, 0, t2),
				22
		end
		self:glide("e", 0.55, rv.ground, 3)
		local portrait, v3 = self:portrait(-0.4, -0.42, 1.15 + 0.3 * outc(seg(p, v, v + 1)))
		return self:hero({ portrait, v3, 48, -4 }, v + 0.9, v2 - 0.15)
	end
	self._Divine = self._Blade
end

function HuntBlade.Sound(self)
	function self:bladeRing()
		self.quiet = false
		self:play("luckFlow2", 0.55, 0.62)
		self:play("wind", 0.16, 0.8, { cut = 2 })
	end
	function self.bladeGold(object)
		object:play("reveal", 0.6, 0.78)
		object:play("luckFinal", 0.4, 0.8)
		object:bed("divine", "slowBed", 0.3, 1.1)
	end
	function self.bladeSink(object)
		object:play("flip", 0.22, 0.7)
	end
	function self.bladeStill(object)
		object:off("divine", 0.5)
		object:hush(0.5)
		self.heartbeat(object)
	end
	function self:bladeCut()
		self.quiet = true
		self:hush(0.02)
		self:play("strike", 0.8, 1.45)
		self:play("flip", 0.75, 1.5)
		self:play("hitLight", 0.4, 1.5)
	end
	function self.bladeLine(object)
		object:play("hitIce", 0.3, 1.7)
	end
end
return HuntBlade