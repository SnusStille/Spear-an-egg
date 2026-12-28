local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local parent = script.Parent
local FxKit = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FxKit"))
local HuntNum = require(parent:WaitForChild("HuntNum"))
local Word = require(parent:WaitForChild("HuntUI")).Word
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(255, 196, 70)
local color2 = Color3.fromRGB(255, 244, 206)
local newVector3, newCFrame = Vector3.new, CFrame.new
local sin, cos = math.sin, math.cos
local max, min, clamp, rad = math.max, math.min, math.clamp, math.rad

local function seg(p, p2, p3): number
	return (clamp((p - p2) / (p3 - p2), 0, 1))
end
local function smooth(value)
	value = clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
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

local HuntFate = {}
HuntFate.__index = HuntFate

HuntFate.DRAW = { 0.2, 0.3, 0.4 }
HuntFate.LOCK = { 0.62, 0.78, 0.94 }
HuntFate.BEND, HuntFate.TOTAL = 1.46, 1.76
HuntFate.OUT, HuntFate.IN, HuntFate.LEN = 2.5, 2.96, 3.12

local list = {
	{ { -0.46, 0.2, 1.6 }, { 0.14, 0.13, 1.2 } },
	{ { -0.12, 0.53, 0.3 }, { 0.12, 0.47, 0.2 } },
	{ { -0.2, 0.96, -0.8 }, { 0.2, 0.92, -0.6 } },
}
local list2 = { 0.46, 0.53, 0 }
local list3 = { { 0.66, 0.74, -0.6 }, { 0.98, 0.66, -2.2 }, { 1.34, 0.08, -4.2 } }
local list4 = { 0.56, 0.21 }

local function part(list, p: number, p2: number)
	local function cut(item, p, p3, p4, alpha)
		local lerped = item:Lerp(p, alpha)
		local lerped2 = p:Lerp(p3, alpha)
		local lerped3 = p3:Lerp(p4, alpha)
		local lerped4 = lerped:Lerp(lerped2, alpha)
		local lerped5 = lerped2:Lerp(lerped3, alpha)
		return lerped, lerped4, lerped4:Lerp(lerped5, alpha), lerped5, lerped3
	end
	local item, item2, item3, item4 = list[1], list[2], list[3], list[4]
	local lerped, lerped2, v = cut(item, item2, item3, item4, max(p2, 0.001))
	if p <= 0 then return item, lerped, lerped2, v end
	local _, _, v2, lerped3, lerped4 = cut(item, lerped, lerped2, v, clamp(p / max(p2, 0.001), 0, 0.999))
	return v2, lerped3, lerped4, v
end
local function on(list, p: number)
	local remaining = 1 - p
	return list[1] * (remaining * remaining * remaining)
		+ list[2] * (remaining * 3 * remaining * p)
		+ list[3] * (remaining * 3 * p * p)
		+ list[4] * (p * p * p)
end

local class = {}
class.__index = class
function class.new(folder, color: Color3, w: number)
	local h = FxKit.Host(folder, newCFrame(0, -500, 0))
	local self = setmetatable(
		{ h = h, w = w, a0 = new("Attachment", {}, h), a1 = new("Attachment", {}, h), l = {} },
		class
	)
	local function layer(texture, p, w, lightEmission, brightness, zOffset, p2, textureLength, textureSpeed)
		local b = new("Beam", {
			Attachment0 = self.a0, Attachment1 = self.a1, FaceCamera = true, Segments = 22, Texture = texture, TextureMode =
				if textureLength then Enum.TextureMode.Wrap else Enum.TextureMode.Stretch,
			TextureLength = textureLength or 1, TextureSpeed = textureSpeed or 0,
			LightEmission = lightEmission, LightInfluence = 0, Brightness = brightness, ZOffset = zOffset, Color = ColorSequence.new(p), Transparency = NumberSequence.new(1),
			Width0 = 0,
			Width1 = 0,
		}, h)
		table.insert(self.l, { b = b, w = w, a = p2 })
		return b
	end
	self.line = layer(FxKit.T.blade, color, 0.5, 0.35, 2, -0.05, 0.9)
	self.body = layer(FxKit.T.flow, color, 0.95, 0.55, 2.4, 0, 0.95, 6, 1.5)
	self.core = layer(FxKit.T.fine, color:Lerp(white, 0.6), 0.36, 1, 3.2, 0.2, 1)
	return self
end

function class:set(list, value: number, value2: number, p: number, value3: number?, value4: number?)
	if p <= 0.004 or value2 - value < 0.004 then
		if self.on then
			self.on = false
			for _, v in ipairs(self.l) do
				v.b.Enabled = false
			end
		end
		return
	end
	if not self.on then
		self.on = true
		for _, v in ipairs(self.l) do
			v.b.Enabled = true
		end
	end
	local position, v, v2, position2 = part(list, value, value2)
	local v3, v4 = v - position, position2 - v2
	local magnitude, magnitude2 = v3.Magnitude, v4.Magnitude
	if magnitude < 0.001 then v3 = position2 - position end
	if magnitude2 < 0.001 then v4 = position2 - position end
	self.h.CFrame = newCFrame(position)
	self.a0.WorldCFrame = CFrame.lookAt(position, position + v3) * CFrame.Angles(0, math.rad(90), 0)
	self.a1.WorldCFrame = CFrame.lookAt(position2, position2 + v4) * CFrame.Angles(0, math.rad(90), 0)
	for _, v5 in ipairs(self.l) do
		local b, b2 = v5.b, v5.b
		b.CurveSize0 = magnitude
		b2.CurveSize1 = magnitude2
		v5.b.Width0, v5.b.Width1 = v5.w * self.w * (value3 or 0.55), v5.w * self.w * (value4 or 1)
		local value5 = 1 - p * v5.a
		v5.b.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, lerp(value5, 1, 0.55)),
			NumberSequenceKeypoint.new(0.14, value5),
			NumberSequenceKeypoint.new(0.93, value5),
			NumberSequenceKeypoint.new(1, lerp(value5, 1, 0.35)),
		})
	end
end
function class:destroy()
	if self.h then
		self.h:Destroy()
		self.h = nil
	end
end

function HuntFate.Warm() end

function HuntFate.new(show, list, total: number)
	local ctx = show.ctx
	local self = setmetatable({
		show = show,
		t = 0,
		paths = {},
		gold = {},
		total = total,
		folder = ctx.folder,
		class = ctx.class or "standard",
	}, HuntFate)
	local isHeavy, isDual = self.class == "heavy", self.class == "dual"
	self.heavy = isHeavy
	self.dual = isDual
	self.w = if isHeavy then 1.7 elseif isDual then 0.78 else 1
	for i, item in ipairs(list) do
		local path = { value = item[2], col = FxKit.Vivid(item[3], 0.62), label = item[4], s = {} }
		path.hot = if item[4] == "LUCKY ROLL" then clamp(math.log10(max(1, item[2])) / 4, 0, 1) else 0
		for j = 1, if isDual then 2 else 1 do
			local col = path.col
			if isDual then
				local tint = if j == 1 then ctx.tint else ctx.tint2
				if tint then col = col:Lerp(FxKit.Vivid(tint, 0.6), 0.3) end
				if j == 2 then col = col:Lerp(white, 0.22) end
			end
			path.s[j] = class.new(self.folder, col, self.w * (1 + 0.5 * path.hot))
		end
		self.paths[i] = path
	end
	for i = 1, if isDual then 2 else 1 do
		local currentColor = color
		if isDual then
			local tint = if i == 1 then ctx.tint else ctx.tint2
			if tint then currentColor = color:Lerp(FxKit.Vivid(tint, 0.6), 0.45) end
		elseif ctx.tint then
			currentColor = color:Lerp(FxKit.Vivid(ctx.tint, 0.5), 0.16)
		end
		self.gold[i] = class.new(self.folder, currentColor, self.w * 1.55)
	end
	return self
end

function HuntFate:view()
	local currentCamera = Workspace.CurrentCamera
	local camOut = self.show.tl.camOut
	if camOut then
		currentCamera.CFrame = CFrame.lookAt(camOut[1], camOut[2]) * CFrame.Angles(0, 0, (rad(camOut[4])))
		currentCamera.FieldOfView = camOut[3]
	end
	local viewportSize = currentCamera.ViewportSize
	self.cam, self.a, self.tan = currentCamera.CFrame, viewportSize.X / max(1, viewportSize.Y), math.tan(rad(currentCamera.FieldOfView) / 2)
	self.tl0, self.tl1 = currentCamera.CFrame:PointToObjectSpace(self:tip(1)), currentCamera.CFrame:PointToObjectSpace(self:tip(2))
	self.d = clamp(-self.tl0.Z, 6.5, 15)
	self.H = 2 * self.d * self.tan
	self.fit = min(1, self.a / 1.42)
	self.hw = min(self.a, 2.1) / 2
end
function HuntFate:at(list): Vector3
	local sum = self.d + (list[3] or 0)
	local ratio = sum / self.d
	return (newVector3(list[1] * self.hw * self.H * ratio, (0.5 - list[2]) * self.H * ratio, -sum))
end
function HuntFate:tip(p: number?)
	local tl = self.show.tl
	local shaft2 = p == 2 and tl.out.shaft2
	local v = shaft2 or tl.out.shaft
	if not v then return self.show.ctx.actor.cf.RightHand.Position end
	return v.Position + v.LookVector * (if shaft2 then self.show.ctx.twin or tl.L else tl.L) * 0.42
end
function HuntFate:label(_, vector: Vector3, p: number)
	local v = 0.5 + vector.X / (-vector.Z * 2 * self.tan * self.a)
	local v2 = 0.5 - vector.Y / (-vector.Z * 2 * self.tan)
	return v, v2 - p * self.fit
end
function HuntFate:step(dt: number): boolean
	local show, folder = self.show, self.folder
	local tl = show.tl
	if tl.phase == "charge" then dt = max(0, tl.pt - self.t) end
	self.t += dt
	local t = self.t
	self:view()
	local cam = self.cam
	local cframe = CFrame.fromMatrix(newVector3(), cam.RightVector, -cam.LookVector)
	local fx = show.fx
	local function world(list)
		list[1] = cam * list[1]
		list[2] = cam * list[2]
		list[3] = cam * list[3]
		list[4] = cam * list[4]
		return list
	end

	if t > 0.03 and not self.woke then
		self.woke = true
		show:cue("fateWake", {})
		if fx then
			fx:grade(Color3.fromRGB(206, 210, 238), -0.06, 0.16, -0.16, 5)
			fx.tip.to = 0.9
		end
		self.in0 = FxKit.Host(folder, newCFrame(self:tip()))
		self.inE = FxKit.Emit(self.in0, "spark", {
			c = color2,
			s = 0.42,
			shape = "Sphere",
			inward = true,
			sp = 0.5,
			rate = 60,
		})
		self.inE.Shape, self.in0.Size = Enum.ParticleEmitterShape.Sphere, Vector3.new(5, 5, 5)
	end
	if self.in0 then
		self.in0.CFrame = newCFrame(self:tip())
		if t > HuntFate.DRAW[3] then
			self.inE.Enabled = false
			local in0 = self.in0
			self.in0 = nil
			task.delay(0.8, function() in0:Destroy() end)
		end
	end
	local alpha = smooth(smooth(seg(t, HuntFate.OUT, HuntFate.IN)))
	local list5 = { self.tl0, self.tl1 }

	local lookVector = show.ctx.S0.LookVector
	local star = self:at(list2):Lerp(self.tl0, alpha)
	self.star = star

	for i, path in ipairs(self.paths) do
		local entry, entry2 = HuntFate.DRAW[i], HuntFate.LOCK[i]
		if entry > t then
			continue
		end
		if not path.out then
			path.out = true
			show:cue(i == 1 and "diceCast" or "diceOff", { i = i, at = cam * self.tl0, col = path.col })
			FxKit.Burst(folder, newCFrame(cam * self.tl0), {
				{ "flash", 1, { s = 0.16 * self.w } },
				{ "spark", 7, { s = 0.42, sp = 0.45 } },
			}, { c = path.col })
			path.head = FxKit.Host(folder, newCFrame(cam * self.tl0))
			path.he = {
				FxKit.Emit(path.head, "spark", { c = path.col, s = 0.34 * self.w, sp = 0.14, rate = 46 }),
				FxKit.Emit(path.head, "glint", { c = path.col:Lerp(white, 0.5), s = 0.2 * self.w, sp = 0.6, rate = 12 }),
			}
			if self.heavy then tl:kick(0.4, 0.18) end
		end
		local v
		if t < HuntFate.BEND then
			v = 0.5 * (1 - (1 - seg(t, entry, entry2)) ^ (self.heavy and 3.2 or 2.4))
				+ 0.035 * seg(t, entry2, HuntFate.BEND)
		else
			v = lerp(0.535, 1, seg(t, HuntFate.BEND, HuntFate.TOTAL) ^ 2.1)
		end
		local v2 = 0.012 * (1 - alpha)
		local entry3, entry4 = list[i][1], list[i][2]
		local product = (1 - seg(alpha, 0.35, 0.95)) * (t > HuntFate.TOTAL and 0.86 or 1)
		local list6
		for j, v3 in ipairs(path.s) do
			local sign = if self.dual then (if j == 1 then 1 else -1) else 0
			local list7 = {
				entry3[1] + v2 * sin(t * 2.1 + i),
				entry3[2] + v2 * cos(t * 1.7 + i * 2) + sign * 0.075,
				entry3[3],
			}
			local list8 = {
				entry4[1] + v2 * cos(t * 1.9 + i),
				entry4[2] + v2 * sin(t * 2.3 + i) - sign * 0.075,
				entry4[3],
			}
			local list9 = { list5[j], self:at(list7):Lerp(list5[j], alpha), self:at(list8):Lerp(list5[j], alpha), star }
			world(list9)
			list6 = list6 or list9
			v3:set(list9, 0, v, product, 0.5, if t < HuntFate.TOTAL then 1.05 else 0.9)
		end
		local position = on(list6, v)
		if path.head then
			path.head.CFrame = newCFrame(position)
			if t >= HuntFate.TOTAL then
				for _, v3 in ipairs(path.he) do
					v3.Enabled = false
				end
				local head = path.head
				path.head = nil
				task.delay(0.8, function() head:Destroy() end)
			end
		end

		if entry2 <= t then
			local position2 = list6[1] * 0.125 + list6[2] * 0.375 + list6[3] * 0.375 + list6[4] * 0.125

			if not path.word then
				if path.done then
					continue
				end
				show:cue("diceLock", { i = i, value = path.value })
				FxKit.Shock(folder, cframe + position2, {
					r0 = 0.3,
					r = (1.5 + 1.6 * path.hot) * self.w,
					dur = 0.34,
					c = path.col,
					a = 0.85,
					b = 1.8,
				})
				FxKit.Burst(folder, newCFrame(position2), {
					{ "glint", 1, { s = 0.4 + 0.3 * path.hot } },
					{ "spark", math.floor(16 * path.hot) + 8, { s = 0.4, sp = 0.35 * (1 + path.hot) } },
				}, { c = path.col })
				path.ring = FxKit.Flat(folder, {
					cf = cframe + position2,
					tex = FxKit.T.ring,
					c = path.col:Lerp(white, 0.12),
					size = 0.9 * self.w,
					a = 1,
					b = 2,
					z = 0.5,
				})
				path.word = Word.new(folder, {
					text = HuntNum.Text(path.value),
					small = path.label,
					color = path.col:Lerp(white, 0.22),
					x = 0.5,
					y = 0.5,
					h = 0.18 * (1 + 0.24 * path.hot),
					wmax = 0.5,
					bright = 1.9,
					depth = function() return self.d * 0.5 end,
					split = 0.62,
					smallSize = 33,
				})
				tl:kick(if self.heavy then 0.7 else 0.3, 0.16)
			end
			local difference = t - entry2
			local smoothed = smooth(seg(t, HuntFate.OUT - 0.16, HuntFate.OUT + 0.06))
			local x, y = self:label(path, cam:PointToObjectSpace(position2), 0.105 * (1 + 0.2 * path.hot))
			local o = path.word.o
			local wordO = path.word.o
			o.x = x
			wordO.y = y
			path.word.scale = self.fit
				* (if difference < 0.09 then 1.7 - 0.72 * outc(difference / 0.09) else 0.98 + 0.02 * smooth(seg(difference, 0.09, 0.18)))
			path.word.alpha = seg(difference, 0, 0.03) * (1 - smoothed)
			path.word:step(dt)
			path.ring:Set({
				cf = cframe + position2,
				size = (math.exp(-9 * difference) * 0.5 + 0.62 + sin(t * 5 + i) * 0.03) * self.w * (1 + 0.4 * path.hot),
				a = 1 - smoothed,
			})
			if smoothed >= 1 then
				path.done = true
				path.word:destroy()
				path.word = nil
				path.ring:Destroy()
				path.ring = nil
			end
		end
	end

	if t >= HuntFate.BEND and not self.bent then
		self.bent = true
		show:cue("fateBend", {})
		self.sh = FxKit.Host(folder, newCFrame(cam * star), Vector3.new(7, 7, 7))
		self.se = FxKit.Emit(self.sh, "spark", {
			c = color2,
			s = 0.5,
			shape = "Sphere",
			inward = true,
			sp = 1.1,
			rate = 90,
		})
	end
	if self.sh then
		self.sh.CFrame = newCFrame(cam * star)
		if t >= HuntFate.TOTAL then
			self.se.Enabled = false
			local sh = self.sh
			self.sh = nil
			task.delay(0.8, function() sh:Destroy() end)
		end
	end

	if t >= HuntFate.TOTAL then
		local difference = t - HuntFate.TOTAL
		if not self.one then
			self.one = true
			local position = cam * star
			show:cue("diceFuse", { value = self.total })
			FxKit.Shock(folder, cframe + position, {
				r0 = 0.5,
				r = 4.2 * self.w,
				dur = 0.46,
				c = color,
				a = 0.8,
				b = 1.9,
			})
			FxKit.Shock(folder, cframe + (position - cam.LookVector * -0.2), {
				r0 = 0.3,
				r = 2.4 * self.w,
				dur = 0.3,
				c = color2,
				a = 0.8,
				b = 2,
			})
			FxKit.Burst(folder, newCFrame(position), {
				{ "spike", 1, { s = 0.5 * self.w } },
				{ "spark", 26, { s = 0.7, sp = 0.9 } },
				{ "glint", 5, { s = 0.5, sp = 9 } },
				{ "wisp", 4, { s = 0.3 } },
			}, { c = color, l = color2 })
			if fx then
				fx:flash(position, color, 12, 1.3, 0.35)
				fx:grade(Color3.fromRGB(246, 236, 226), -0.04, 0.16, -0.1, 4)
			end
			tl:kick(if self.heavy then 1.6 else 0.8, 0.26)
			if self.heavy then
				local s0Position = show.ctx.S0.Position
				FxKit.Shock(folder, newCFrame(s0Position.X, s0Position.Y - 2.9, s0Position.Z), {
					r0 = 1.5,
					r = 13,
					dur = 0.55,
					c = color,
					a = 0.5,
					b = 1.4,
				})
				FxKit.Burst(folder, newCFrame(s0Position.X, s0Position.Y - 2.6, s0Position.Z), {
					{ "smoke", 9, { s = 0.6, c = Color3.fromRGB(150, 138, 120) } },
				}, { size = Vector3.new(8, 0.4, 8) })
			end
			self.flat = FxKit.Flat(folder, {
				cf = cframe + position,
				tex = FxKit.T.rays,
				c = color:Lerp(color2, 0.4),
				size = 2,
				a = 1,
				b = 2.6,
				z = 0.5,
			})
			self.sun = FxKit.Flat(folder, {
				cf = cframe + position,
				tex = FxKit.T.glow,
				c = color2,
				size = 1,
				a = 1,
				b = 3,
				z = 0.7,
			})
			self.word = Word.new(folder, {
				text = HuntNum.Text(self.total),
				small = "TOTAL LUCK",
				color = Color3.fromRGB(255, 186, 44),
				x = 0.5,
				y = list4[2],
				h = 0.26,
				wmax = 0.5,
				bright = 1.5,
				depth = function() return self.d * 0.48 end,
			})
			self.shine = 0
		end

		self.flat:Set({
			cf = cframe + cam * star,
			spin = t * 0.9,
			size = (math.exp(-6 * difference) * 4 + 3 + sin(t * 6) * 0.3) * self.w * (1 - 0.55 * alpha),
			a = 0.9 * (1 - seg(t, HuntFate.IN, HuntFate.LEN)),
		})
		self.sun:Set({
			cf = cframe + cam * star,
			size = (math.exp(-7 * difference) * 1.5 + 1.15 + sin(t * 9) * 0.1) * self.w * (1 - 0.4 * alpha),
			a = 1 - seg(t, HuntFate.IN, HuntFate.LEN),
		})

		local remaining = 1 - (1 - seg(t, HuntFate.TOTAL + 0.02, HuntFate.TOTAL + 0.5)) ^ 2.6
		for i, v in ipairs(self.gold) do
			local sign = if self.dual then (if i == 1 then 1 else -1) else 0
			local product = cam * star
			local tip = self:tip(i)
			local list6 = {
				tip,
				tip + lookVector * 7 + Vector3.new(0, 1.2, 0),
				tip + lookVector * 18 + Vector3.new(0, 4.6, 0),
				tip + lookVector * 38 + Vector3.new(0, 12, 0),
			}
			local item, item2, item3 = list3[1], list3[2], list3[3]
			local list7 = {
				product:Lerp(tip, alpha),
				(cam * self:at({ item[1], item[2] + 0.07 * sign, item[3] })):Lerp(list6[2], alpha),
				(cam * self:at({ item2[1], item2[2] - sign * 0.09, item2[3] })):Lerp(list6[3], alpha),
				(cam * self:at({ item3[1], item3[2] + 0.05 * sign, item3[3] })):Lerp(list6[4], alpha),
			}
			self.way = self.way or {}
			self.way[i] = list7
			v:set(list7, 0, remaining, 1, 0.7, 1.25)
		end

		self.wt = (self.wt or 0) + dt
		local wt = self.wt
		local result = seg(t, HuntFate.OUT, HuntFate.IN)
		local t2 = result * result * (1.9 * result - 0.9)
		local v = 0.5 + list4[1] * self.hw / self.a
		local label, v2 = self:label(nil, self.tl0, 0)
		self.word.o.x, self.word.o.y = lerp(v, label, t2), lerp(list4[2], v2, t2)
		self.word.scale = self.fit
			* (if wt < 0.1 then 1.55 - 0.6 * outc(wt / 0.1) else 0.95 + 0.05 * smooth(seg(wt, 0.1, 0.22)) + 0.04 * seg(wt, 0.22, 0.9))
			* (1 - max(0, t2) * 0.86)
		self.word.alpha = seg(wt, 0, 0.03) * (1 - seg(result, 0.86, 1))
		self.word:step(dt)
		if t >= HuntFate.IN and not self.sent then
			self.sent = true
			local tip = self:tip()
			show:cue("diceIn", { col = color, value = self.total })
			FxKit.Shock(folder, cframe + tip, { r0 = 0.3, r = 3 * self.w, dur = 0.36, c = color, a = 0.75, b = 1.8 })
			tl:kick(if self.heavy then 1.7 else 1.1, 0.3, Vector3.yAxis)
			if fx then fx:grade(white, 0, 0.04, 0, 6) end
		end
	end
	if t >= HuntFate.LEN then
		self:shatter()
		self:destroy()
		return false
	end
	return true
end

function HuntFate:shatter()
	if self.broken or not self.way then return end
	self.broken = true
	local show, folder = self.show, self.folder
	show:cue("fateBreak", { at = self.way[1][1] })
	for i, v in ipairs(self.gold) do
		local list = self.way[i]
		self.gold[i] = nil
		for j = 1, 6 do
			local v2 = j / 6.4
			task.delay(j * 0.03, function()
				if show.dead or not folder.Parent then return end
				FxKit.Burst(folder, newCFrame(on(list, v2)), {
					{ "spark", 7, { s = 0.7, sp = 0.6 } },
					{ "shard", 2, { s = 0.35, sp = 0.5 } },
					{ "wisp", 1, { s = 0.3 } },
				}, { c = color, l = color2 })
			end)
		end
		FxKit.Run(0.42, function(x)
			if not v.h or not v.h.Parent then return false end
			v:set(list, x * 0.85, 1, (1 - x) ^ 1.5, 0.7 + 0.6 * x, 1.3 + 0.9 * x)
		end, function() v:destroy() end)
	end
	table.clear(self.gold)
end
function HuntFate:destroy()
	for _, path in ipairs(self.paths) do
		for _, v in ipairs(path.s) do
			v:destroy()
		end
		if path.word then
			path.word:destroy()
			path.word = nil
		end
		if path.ring then
			path.ring:Destroy()
			path.ring = nil
		end
		if path.head then
			path.head:Destroy()
			path.head = nil
		end
	end
	for _, v in pairs(self.gold) do
		v:destroy()
	end
	for _, key in ipairs({ "in0", "sh" }) do
		if self[key] then
			self[key]:Destroy()
			self[key] = nil
		end
	end
	for _, key in ipairs({ "flat", "sun" }) do
		if self[key] then
			self[key]:Destroy()
			self[key] = nil
		end
	end
	if self.word then
		self.word:destroy()
		self.word = nil
	end
end
return HuntFate