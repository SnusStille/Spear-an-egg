local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local parent = script.Parent
local FxKit = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FxKit"))
local HuntBody = require(parent:WaitForChild("HuntBody"))
local HuntClips = require(parent:WaitForChild("HuntClips"))
local newVector3, newCFrame = Vector3.new, CFrame.new
local white = Color3.new(1, 1, 1)
local black = Color3.new()
local sin, cos = math.sin, math.cos
local rad, deg, max, min = math.rad, math.deg, math.max, math.min
local _ = Color3.fromRGB(255, 208, 112)
local color = Color3.fromRGB(214, 244, 255)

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

local HuntStory = {}
HuntStory.__index = HuntStory
function HuntStory.new(show, kind: string)
	local self = setmetatable({ show = show, kind = kind, story = true, t = 0, f = {}, junk = {} }, HuntStory)
	local tl = show.tl
	local ss = tl.SS
	local egg = tl.egg
	local actor = show.ctx.actor
	local l = tl.L
	self.tl = tl
	self.S = ss
	self.egg = egg
	self.A = actor
	self.L = l
	self.fx, self.col = show.fx, show:hint()
	self.H, self.Rr = self.egg.H, self.egg.R
	self.d = max(self.H * 1.62, 8.5)
	self.z0 = tl.endZ or -(self.Rr + 6.8)
	if tl.stomp and not tl.past then self.z0 = tl.endZ end
	local fx = self.fx
	if fx and fx.G and not fx.G.gone then fx.G.gone = 0 end

	local huntReveal = require(parent:WaitForChild("HuntReveal")).new(show, {}, kind)
	local man = huntReveal.man
	self.rv = huntReveal
	self.M = man
	show.reveal = huntReveal
	huntReveal:Idle()
	function tl.hero()
		return huntReveal:Hero()
	end
	self.cH, self.cW, self.cD = huntReveal.H, max(-huntReveal.lo.X, huntReveal.hi.X, 2), max(0, -huntReveal.lo.Z)
	self.lx, self.lz = self.cW + 3.3, -max(2.6, self.cD * 0.62)
	if kind == "Mythic" or kind == "Sky" then
		local success, result = pcall(huntReveal.Spot, huntReveal)
		if success and typeof(result) == "Vector3" then
			local localPoint = self.S:PointToObjectSpace(result)
			self.lx, self.lz = localPoint.X, localPoint.Z
		end
	end
	if show.title then pcall(show.title.SetGain, show.title, 0) end
	show.rimK = 0.3
	show:cue("riteStart", { kind = kind })
	return self
end
function HuntStory:once(key: string, flag: boolean, callback)
	if flag and not self.f[key] then
		self.f[key] = true
		callback()
	end
end
function HuntStory:P(x, y, z)
	return self.S * newVector3(x, y, z)
end
function HuntStory:floor(x, z)
	local result = self:P(x, 0, z)
	return if self.fx then self.fx:floor(result) else result
end
function HuntStory:center()
	return if self.show.E then self.show.E:EggCF() * newVector3(0, self.H * 0.48, 0) else self:P(0, self.H * 0.5, 0)
end
function HuntStory:keep(p)
	table.insert(self.junk, p)
	return p
end

function HuntStory:worldLights(p: number)
	local zones = Workspace:FindFirstChild("Zones")
	local position = self.S.Position
	local list = {}
	for _, instance in ipairs(zones and zones:GetChildren() or {}) do
		local basePart = instance:FindFirstChildWhichIsA("BasePart", true)
		if basePart and math.abs(basePart.Position.Z - position.Z) < 900 then
			for _, part in ipairs(instance:GetDescendants()) do
				if
					part:IsA("BasePart")
					and part.Material == Enum.Material.Neon
					and part.Transparency < 1
					and (part.Position - position).Magnitude < 620
				then
					table.insert(list, { part, (part.Position - position).Magnitude })
				end
			end
		end
	end
	table.sort(list, function(a, b) return a[2] > b[2] end)
	local list2 = {}
	for i, item in ipairs(list) do
		local index = math.min(p, math.floor((i - 1) * p / #list) + 1)
		list2[index] = list2[index] or {}
		table.insert(list2[index], item[1])
	end
	self:keep({
		Destroy = function()
			for _, item in ipairs(list) do
				if item[1].Parent then item[1].LocalTransparencyModifier = 0 end
			end
		end,
	})
	return function(key: number, flag: boolean?)
		for _, v in ipairs(list2[key] or {}) do
			v.LocalTransparencyModifier = if flag then 0 else 1
		end
	end
end
function HuntStory:chest()
	return self.A.cf.UpperTorso.Position
end
function HuntStory:cut(p: string)
	if not self.f["cut" .. p] then
		self.f["cut" .. p] = true
		self.tl.cut = true
		self.gl = nil
	end
end

function HuntStory:glide(p: string, p2: number, piv: Vector3?, wide: number?)
	if self.f["cut" .. p] then return end
	self.f["cut" .. p] = true
	local cam = self.tl.cam
	local aspect = self.tl.ctx.aspect or 1.78
	local v = if aspect >= 1.55 then cam.fov else deg(math.atan(math.tan(rad(cam.fov) / 2) * aspect / 1.55) * 2)
	self.gl = { t = self.t, D = p2, p = cam.pos, l = cam.look, f = v, r = cam.roll or 0, piv = piv, wide = wide or 0 }
end
function HuntStory:face(vector3: Vector3, value: number?): CFrame
	local position = Workspace.CurrentCamera.CFrame.Position
	local direction = (vector3 - position).Unit
	local vector = -direction
	local unit = vector:Cross(if math.abs(vector.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis).Unit
	return CFrame.fromMatrix(vector3 + direction * (value or 0), unit, vector)
end
function HuntStory:finish()
	if self.done then return end
	self.done = true
	for _, v in ipairs(self.junk) do
		pcall(v.Destroy, v)
	end
	table.clear(self.junk)
end

local dict = { root = 4, sp = 1, fL = 3, fR = 3 }

function HuntStory:pose(clip, p: number, options)
	options = options or {}
	local lastS = HuntBody.sample(clip, p)
	if self.clip ~= clip then
		if self.lastS and (options.blend or 0.16) > 0 then
			self.mixS, self.mixT, self.mixD = self.lastS, 0, options.blend or 0.16
		end
		self.clip = clip
	end
	if self.mixS then
		self.mixT += self.dt or 0
		local t = smooth(self.mixT / self.mixD)
		if t >= 1 then
			self.mixS = nil
		else
			for k, v in pairs(self.mixS) do
				local entry = lastS[k]
				if entry then
					local entry2 = dict[k]
					local list = {}
					for i = 1, #entry do
						local v2 = entry[i]
						if i == entry2 or k == "root" and i == 5 then
							v2 = v[i] + (v2 - v[i] + 180) % 360 - 180
						end
						list[i] = lerp(v[i] or v2, v2, t)
					end
					lastS[k] = list
				end
			end
		end
	end
	if options.tweak then options.tweak(lastS) end
	self.lastS = lastS
	if p > clip.len - 0.2 then
		lastS = HuntBody.breathe(table.clone(lastS), self.t or p, smooth((p - clip.len + 0.2) / 0.9))
	end
	local shaft = HuntBody.pose(self.A, options.stage or self.S, lastS, { len = self.L, free = options.free })
	if options.eye and self.rv then
		local success, result = pcall(self.rv.Head, self.rv)
		if success and result then
			self.A:Look(result, smooth((p - 0.7) / 0.7), 0)
		end
	end
	if not options.free and shaft then
		if not options.stage then
			local min2 = min(
				self.S:PointToObjectSpace(HuntBody.shaftAt(shaft, -self.L / 2)).Y,
				self.S:PointToObjectSpace(HuntBody.shaftAt(shaft, self.L / 2)).Y
			)
			if min2 < 0.05 then shaft = newCFrame(Vector3.yAxis * (0.05 - min2)) * shaft end
		end
		local out = self.tl.out
		local tlOut = self.tl.out
		out.shaft = shaft
		tlOut.free = false
	end
	return shaft
end
function HuntStory:spear(shaft: CFrame, flag: boolean?)
	local out = self.tl.out
	local tlOut = self.tl.out
	out.shaft = shaft
	tlOut.free = flag == true
end
function HuntStory:stand(x: number, z: number, value: number?): CFrame
	local floor = self:floor(x, z)
	return newCFrame(floor + Vector3.yAxis * (self.L / 2 - 0.55))
		* CFrame.Angles(0, 0, (rad(value or 0)))
		* CFrame.Angles(math.rad(90), 0, 0)
end
function HuntStory:hand(kind: string, cframe: CFrame, p: number)
	self.A:ArmIK(
		kind,
		HuntBody.shaftAt(cframe, p),
		self.A.cf.UpperTorso.RightVector * (kind == "Right" and 0.8 or -0.8) - Vector3.new(0, 0.4, 0),
		1
	)
end

function HuntStory:reach(callback, p: number, p2: number)
	local pose = HuntBody.pose(self.A, CFrame.identity, HuntBody.sample(callback(0), p), { len = self.L })
	return p2 - HuntBody.shaftAt(pose, self.L / 2).Z
end
function HuntStory:yawTo(y: number, p: number, value: number?): number
	return deg(math.atan2(y, p - (value or 0))) - 360
end

function HuntStory:breakEgg(value: number?)
	local show, tl = self.show, self.tl
	local e = show.E
	if e and not show.burstT then
		e:Burst()
		for _, body in ipairs(e.bodies or {}) do
			body.vel *= value or 1.7
			body.fadeAt = 0.8
		end
		show.burstT = 0.3
	end
	local fx = self.fx
	if fx and fx.leak then
		fx.leak.p:Destroy()
		fx.leak = nil
	end
	tl.crackU = 1
end
function HuntStory:noEgg()
	local show = self.show
	if show.E then
		pcall(show.E.Destroy, show.E)
		show.E = nil
	end
	show.eggDrop = nil
	show.burstT = 1
	local fx = self.fx
	if fx and fx.leak then
		fx.leak.p:Destroy()
		fx.leak = nil
	end
end

function HuntStory:back(col: Color3, r: number, behind: number, value: number?, litTo: number?)
	local fx = self.fx
	if not fx then return end
	local rv = self.rv
	local function track()
		return rv.ground + Vector3.yAxis * self.cH * (value or 0.56)
	end
	if not fx.ecl then
		fx.eggHalo = true
		fx:halo(track, r, col, behind)
	end
	local ecl = fx.ecl
	fx.eggHalo = true
	ecl.track = track
	ecl.r = r
	ecl.behind = behind
	ecl.col = col
	ecl.litTo = litTo or 1
	ecl.litK = 5
	ecl.room = 9
	return ecl
end
function HuntStory:wipe(backgroundColor: Color3, p: number, p2: number)
	local guiObject = self:keep(new("Frame", {
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(-300, -200),
		Size = UDim2.new(1, 600, 1, 400),
		ZIndex = 60,
	}, self.show.ctx.gui))
	local sum = p + p2
	FxKit.Run(sum, function(x)
		if not guiObject.Parent then return false end
		local product = x * sum
		guiObject.BackgroundTransparency = if product < p then 1 - product / p else smooth((product - p) / p2)
	end, function() guiObject:Destroy() end)
end
function HuntStory:lamp(range: number, color: Color3)
	local parent = self:keep(FxKit.Host(self.show.ctx.folder, newCFrame(0, -500, 0)))
	local pointLight = new("PointLight", { Color = color, Range = range, Brightness = 0, Shadows = false }, parent)
	return { p = parent, l = pointLight }
end

function HuntStory:hero(list, p: number, p2: number, value: number?)
	local v, v2, v3 = self.rv:Hero()
	local alpha = smoother(seg(self.t, p, p2))
	v = v2 + (v - v2) * (value or 1)
	return list[1]:Lerp(v, alpha), list[2]:Lerp(v2, alpha), lerp(list[3], v3, alpha), lerp(list[4] or 0, 0, alpha), 60
end

function HuntStory:portrait(angle: number, p: number, value: number?)
	local rv = self.rv
	local head = rv:Head()
	local clamped = math.clamp(self.cH * 0.3, 2.6, 9)
	local mface = rv.mface or rv.face
	local unit = (mface * cos(angle) + mface:Cross(Vector3.yAxis) * sin(angle)).Unit
	local vector = head + unit * (clamped * 1.7 + 2.4) * (value or 1) + Vector3.yAxis * clamped * p
	return newVector3(vector.X, max(vector.Y, rv.ground.Y + 1.2), vector.Z), head, clamped
end

function HuntStory:faceSide(p: number)
	local rv = self.rv
	local head = rv:Head()
	local mface = rv.mface or rv.face
	local vector = self:P(self.lx, 0, self.lz) - head
	local v = math.atan2(vector:Dot(mface:Cross(Vector3.yAxis)), vector:Dot(mface))
	if math.abs(v - p) < 0.8 and newVector3(vector.X, 0, vector.Z).Magnitude < 16 then
		p = math.max(v - 0.85, -1.35)
	end
	return p
end

function HuntStory:over(vector: Vector3, p: number, p2: number, p3: number, value: number?, vector3: Vector3?)
	local vector_2 = vector3 or self.rv:Head()
	local vector_3 = newVector3(vector_2.X - vector.X, 0, vector_2.Z - vector.Z)
	local magnitude = max(vector_3.Magnitude, 4)
	vector_3 = vector_3.Unit
	if p2 == 0 then p = max(p, self.cH * 1.4 - magnitude) end
	local cross = vector_3:Cross(Vector3.yAxis)
	if p2 == 0 then
		local spotCam = self.rv.spotCam
		p2 = if spotCam and cross:Dot(spotCam - vector) < 0 then -1 else 1
	end
	local ratio = (value or 0.3) / (1 / p - 1 / (p + magnitude))
	local vector_4 = vector - vector_3 * p + cross * p2 * ratio
	local v = self.fx and self.fx:floor(vector_4) or vector_4
	vector_4 = newVector3(vector_4.X, max(v.Y, vector.Y - 3.4) + p3, vector_4.Z)
	local direction = (vector + Vector3.new(0, 0.6, 0) - vector_4).Unit
	local direction2 = (vector_2 - vector_4).Unit
	return vector_4, vector_4 + direction:Lerp(direction2, 0.6).Unit * (p + magnitude * 0.6)
end

function HuntStory:Step(dt: number)
	if self.needAt and self.t + dt >= self.needAt and not self.rv:Loaded() then dt = 0 end
	self.dt = dt
	self.t += dt
	local vector, v, v2, v3, v4 = self["_" .. self.kind](self, dt, self.t)
	local gl = self.gl
	if gl and vector then
		local value = (self.t - gl.t) / gl.D
		if value >= 1 then
			self.gl = nil
			v4 = 60
		else
			local t = smoother(value)
			local piv = gl.piv or v
			local vector_2, vector_3 = gl.p - piv, vector - piv
			local v5 = math.atan2(vector_2.X, vector_2.Z)
			local v6 = (math.atan2(vector_3.X, vector_3.Z) - v5 + math.pi) % (2 * math.pi) - math.pi
			local sum = lerp(
				newVector3(vector_2.X, 0, vector_2.Z).Magnitude,
				newVector3(vector_3.X, 0, vector_3.Z).Magnitude,
				t
			)
				+ gl.wide * sin(math.pi * t)
			vector = newVector3(
				piv.X + sin(v5 + v6 * t) * sum,
				lerp(gl.p.Y, vector.Y, t),
				piv.Z + cos(v5 + v6 * t) * sum
			)
			v = gl.l:Lerp(v, smoother(min(1, value * 1.12)))
			v2 = lerp(gl.f, v2, t) + sin(math.pi * t) * 4
			v3 = lerp(gl.r, v3 or 0, t)
			v4 = 400
		end
	end

	if vector and self.fx then
		local floor = self.fx:floor(vector)
		if floor ~= vector and vector.Y < floor.Y + 0.75 then
			vector = newVector3(vector.X, floor.Y + 0.75, vector.Z)
		end
	end
	return vector, v, v2, v3, v4
end

function HuntStory:_Mythic(_: number, p: number)
	local fx = self.fx
	local tl = self.tl
	local s = self.S
	local h = self.H
	local d = self.d
	local m = self.M
	local rv = self.rv
	local col = self.col
	local show = self.show

	local v = 6.13
	local v2 = (show.odds and 2.8 or 1.85) + 5.41
	local v3 = v2 + 2.75
	self.needAt = 5.8100000000000005
	local z0 = self.z0
	local z = z0 - 7.6
	if not self.k then
		local to = { 0, h * 0.74 + 0.9, -(self.Rr * 0.72 + 2.4) }
		self.k = {
			cocky = HuntClips.Cocky(z0),
			blown = HuntClips.Blown(z0, z),
			gather = HuntClips.Gather(z),
			smite = HuntClips.Smite(z, to),
			to = to,
			beside = HuntClips.Beside(self.lx, self.lz, self.yaw0 or self:yawTo(self.lx, self.lz), true),
		}
	end
	local k = self.k

	if p < 2.3 then
		self:pose(k.cocky, p, { blend = 0.2 })
	elseif p < 3.45 then
		self:pose(k.blown, p - 2.3, { blend = 0.06 })
	elseif p < 4.75 then
		self:pose(k.gather, p - 3.45, {
			tweak = function(p2)
				local v = 0.5 * seg(p, 4.15, 4.75)
				p2.root[1] += sin(p * 61) * 0.03 * v
				p2.RS[1] += sin(p * 57) * 1.6 * v
			end,
		})
	elseif p < 5.47 then
		self:pose(k.smite, p - 4.75, { blend = 0.05 })
	else
		self:pose(k.beside, max(0, p - 5.41 - 0.75), {
			blend = 0.5,
			eye = true,
			tweak = function(data)
				local result = seg(p, 5.47, 5.970000000000001)
				data.root[2] += sin(math.pi * result) * 3.2 * (1 - result * 0.4)
				data.root[5] += sin(math.pi * result) * 16
				if result < 0.94 then data.fL[6], data.fR[6] = 0, 0 end
			end,
		})
	end

	self:once("in", true, function()
		show:cue("riteStop", { soft = true })
		if fx then
			fx:grade(Color3.fromRGB(236, 236, 246), -0.12, 0.1, -0.02, 3)
			fx:aura(0)
			fx.tip.to = 0.2
		end
		show:dark(0.66, 0.5)
	end)
	for i, v4 in ipairs({ 1.62, 2.02, 3.5, 3.95, 4.3, 4.550000000000001 }) do
		self:once("h" .. i, v4 <= p, function()
			self.beat = p
			show:cue("heartbeat", { i = i })
			if fx then
				FxKit.Burst(fx.folder, newCFrame(self:center()), {
					{ "flash", 1, { s = h * 0.16 } },
					{ "wispUp", 4, { s = 0.8 } },
				}, { c = col })
				FxKit.Shock(fx.folder, newCFrame(self:floor(0, 0) + Vector3.new(0, 0.3, 0)), {
					r0 = self.Rr,
					r = self.Rr + 5 + i,
					dur = 0.5,
					c = col,
					a = 0.5,
				})
				if i == 1 then fx:grade(Color3.fromRGB(255, 214, 210), 0.06, 0.22, -0.1, 6) end
				fx:flash(self:center(), col, 24, 1.6, 0.35)
			end
		end)
	end
	local difference = p - (self.beat or -9)
	if show.E and p < 5.41 then
		show.E.swell = 0.1 * h / 5 * math.exp(-8 * difference)
			+ (if self.hitAt then 0.36 * h / 5 * math.exp(-7 * (p - self.hitAt)) else 0)
	end
	if p < 5.41 then
		if p < 1.5 then
			tl.crackU = lerp(0.62, 0.4, smooth(seg(p, 0.2, 1.4)))
		elseif p < 2.3 then
			tl.crackU = math.exp(-5 * difference) * 0.1 + 0.44
		else
			tl.crackU = 0.62 + 0.24 * smooth(seg(p, 2.3, 4.75)) + math.exp(-6 * difference) * 0.08
		end
	end
	self:once("blow", p >= 2.3, function()
		self.hitAt = p
		show:cue("riteHit", { n = 1 })
		if fx then
			local position = self:P(0, h * 0.5, -self.Rr * 0.9)
			FxKit.Burst(fx.folder, newCFrame(position), {
				{ "hit", 1, { s = h * 0.16 } },
				{ "streak", 34, { s = 2, sp = 1.6 } },
				{ "shard", 18, { s = 1.1, c = fx:shell() } },
				{ "fire", 14, { s = 1.2, sp = 4 } },
				{ "spark", 24, { s = 1.3 } },
			}, { c = col })
			FxKit.Shock(fx.folder, CFrame.fromMatrix(position, s.RightVector, s.LookVector), {
				r0 = 2,
				r = 15,
				dur = 0.45,
				c = col,
				a = 0.9,
				b = 3,
			})
			fx:groundHit(self.egg.ground, 1.6, col, {
				ripple = true,
				hold = 5,
				stay = true,
				up = s.UpVector,
				smoke = 0.4,
			})
			fx:flash(self:center(), col, 34, 4, 0.45)
			fx:pop(0.12)
		end
		tl:kick(2.4, 0.6, s.LookVector)
		tl:stop(0.09)
	end)
	self:once("land", p >= 2.92, function()
		show:cue("land", { at = self:floor(0, z + 1.9), to = self:floor(0, z) })
		tl:kick(1.1, 0.35, -Vector3.yAxis)
	end)

	self:once("gather", p >= 3.7, function()
		show:cue("storyGather", {})
		if fx then
			fx:aura(1.7, 99, col)
			fx.tip.to = 2.2
			fx:grade(Color3.fromRGB(255, 206, 200), 0.14, 0.26, -0.13, 4)
			local keep = self:keep(FxKit.Host(
				fx.folder,
				newCFrame(self:floor(0, z) + Vector3.new(0, 3, 0)),
				Vector3.new(17, 7, 17)
			))
			self.sk = {
				FxKit.Emit(keep, "wisp", {
					c = col,
					s = 0.4,
					shape = "Sphere",
					surface = true,
					inward = true,
					sp = 2,
					rate = 46,
				}),
				FxKit.Emit(keep, "rock", {
					c = fx:dust(),
					s = 0.7,
					shape = "Box",
					sp = 0.1,
					g = -0.12,
					life = 1.6,
					rate = 26,
				}),
				FxKit.Emit(keep, "streak", {
					c = col,
					s = 0.9,
					shape = "Sphere",
					surface = true,
					inward = true,
					sp = 0.25,
					life = 2,
					rate = 50,
				}),
			}
			local position = fx:floor(self:P(0, 0, z))
			FxKit.Crack(fx.folder, newCFrame(position) * CFrame.fromMatrix(newVector3(), s.RightVector, s.UpVector), {
				r = 5,
				c = col,
				hold = 1.6,
				stay = true,
			})
		end
	end)
	self:once("go", p >= 4.75, function()
		if self.sk then
			for _, v in ipairs(self.sk) do
				v.Enabled = false
			end
		end
		show:cue("rushGo", { at = self:chest(), dir = Vector3.yAxis })
		if fx then fx.bladeOn = true end
		tl:kick(1, 0.3, Vector3.yAxis)
	end)
	self:once("smite", p >= 5.41, function()
		self.hitAt = p
		local at = self:P(0, h * 0.82, -self.Rr * 0.3)
		show:cue("riteHit", { n = 2, at = at })
		self:breakEgg(1.8)
		if fx then
			fx.bladeOn = false
			fx.tip.to = 0
			fx:aura(0)
			fx:ink(self:center(), 0.15, col)
			FxKit.Burst(fx.folder, newCFrame(self:center()), {
				{ "hit", 1, { s = h * 0.34 } },
				{ "streak", 60, { s = 2.6, sp = 1.8 } },
				{ "shard", 30, { s = 1.4, sp = 1.5, c = fx:shell() } },
				{ "fire", 18, { s = 1.3, sp = 6 } },
				{ "smoke", 12, { s = 1.3, sp = 2, c = col:Lerp(black, 0.6) }, 0.05 },
			}, { c = col })
			FxKit.Burst(
				fx.folder,
				CFrame.fromMatrix(self:floor(0, 0) + Vector3.new(0, 0.4, 0), s.RightVector, s.UpVector),
				{ { "dust", 1, { s = 1.5, c = fx:dust() } } },
				{ c = col }
			)
			FxKit.Cut(
				fx.folder,
				CFrame.fromMatrix(self:center() + Vector3.yAxis * h * 0.3, s.LookVector, s.RightVector),
				{ r = 9, c = col }
			)
			fx:groundHit(self.egg.ground, 2.7, col, {
				ripple = true,
				hold = 12,
				stay = true,
				up = s.UpVector,
				smoke = 0.5,
			})
			local over = self:over(
				self:P(self.lx, 3.2, self.lz),
				8.8,
				0,
				1.1,
				0.5,
				rv.ground + Vector3.yAxis * self.cH * 0.55
			)
			fx.noSlab = {
				self:P(self.lx + 4, 1, self.lz - 6),
				self:P(0, 2, 0),
				self:P(-d, 1, -d * 1.6),
				self:P(0, 1, 0),
				over,
				self:P(0, 2, 0),
				over,
				self:P(self.lx, 2, self.lz),
			}
			fx:slabs(self.egg.ground, s.UpVector, if fx.high then 18 else 8, self.Rr + 3, self.Rr + 12, 4, 1.6, 1.4)
			fx.noSlab = nil
			FxKit.Pillar(fx.folder, self.egg.ground, { c = col, w = 9, h = 90, dur = 0.7 })
			fx:pop(0.18)
			fx:flash(self:center(), col, 44, 6, 0.6)

			local keep = self:keep(FxKit.Host(
				fx.folder,
				newCFrame(self:floor(0, 1) + Vector3.yAxis * self.cH * 0.25),
				(newVector3(self.cW * 2 + 8, self.cH * 0.4, 9))
			))
			local lerpedCol = col:Lerp(black, 0.8)
			keep.CFrame = newCFrame(self:floor(0, self.cD * 0.5 + 9) + Vector3.yAxis * self.cH * 0.3)
			local keep2 = self:keep(FxKit.Host(
				fx.folder,
				newCFrame(self:floor(0, -self.cD * 0.4 - 3) + Vector3.new(0, 1.5, 0)),
				(newVector3(self.cW * 2 + 14, 2, 7))
			))
			self.wall = {
				FxKit.Emit(keep, "smoke", {
					c = lerpedCol,
					s = 1.7,
					shape = "Box",
					rate = 22,
					sp = 0.4,
					life = 2.1,
					spread = Vector2.new(40, 40),
				}),
				FxKit.Emit(keep2, "smoke", { c = lerpedCol, s = 0.8, shape = "Box", rate = 12, sp = 0.35, life = 1.3 }),
				FxKit.Emit(keep2, "spark", {
					c = col,
					s = 0.6,
					shape = "Box",
					rate = 26,
					sp = 0.3,
					life = 2,
					spread = Vector2.new(20, 20),
				}),
			}
			for _, v in ipairs(self.wall) do
				v:Emit(8)
			end
		end
		tl:kick(3.6, 1, s.LookVector)
		tl:stop(0.2)
	end)
	self:once("quiet", p >= 5.75, function()
		show:cue("riteHush", {})
		show:cue("storySwing", {})
		show:dark(0.42, 0.5)
		if fx then fx:grade(Color3.fromRGB(255, 200, 194), -0.1, 0.26, -0.1, 5) end
		self:back(col, max(self.cH * 0.55, 6), self.cW + 16)
		m.hide = false
		rv:HideEggs(70)
		self.putOut = self:worldLights(1)
		self.putOut(1)
	end)

	m.shape = 1 - smooth(seg(p, v2 + 0.02, v2 + 0.4))
	m.eyes = smooth(seg(p, 6.13, 6.31)) * (1 - smooth(seg(p, v2 + 0.5, v2 + 1.3)))
	self:once("eyes", p >= v, function() show:cue("storyEyes", {}) end)

	self:once("roll", p >= 6.07, function() self:odds(v2 - 5.41 - 0.66) end)
	self:once("out", v2 <= p, function()
		rv:Hatch(0.15)
		show:cue("storyOut", { big = true, dragon = rv.roars })
		self:boom()
		show:dark(0.86, 0.35)
		if self.putOut then self.putOut(1, true) end
		if self.wall then
			for i, emitter in ipairs(self.wall) do
				emitter.Rate = if i == 3 then 12 else 0
				if i < 3 then emitter.TimeScale = 3.2 end
			end
		end
		if fx then
			local floor = self:floor(0, -self.cD * 0.4)
			fx:groundHit(floor, 2.6, col, { ripple = true, hold = 40, stay = true, up = s.UpVector, smoke = 0.6 })
			FxKit.Burst(fx.folder, newCFrame(floor + Vector3.yAxis * self.cH * 0.4), {
				{ "hit", 1, { s = self.cH * 0.09, set = { ZOffset = -6 } } },
				{ "streak", 50, { s = 2.4, sp = 1.8 } },
				{ "spark", 40, { s = 1.6, sp = 1.8 } },
			}, { c = col })
			local cframe = CFrame.fromMatrix(floor + Vector3.new(0, 0.5, 0), s.RightVector, s.UpVector)
			FxKit.Burst(fx.folder, cframe, {
				{ "puff", 9, { s = 0.5, sp = 3, c = fx:dust():Lerp(white, 0.2), spread = Vector2.new(88, 88) } },
				{ "fire", 14, { s = 1.1, sp = 5, spread = Vector2.new(80, 80) } },
				{ "rock", 18, { s = 1.2, sp = 1.4, c = fx:dust(), spread = Vector2.new(50, 50) } },
			}, { c = col, size = newVector3(self.cW * 2, 0.4, 4) })
			fx:pop(0.13)
			fx:grade(white:Lerp(col, 0.07), 0.12, 0.14, 0, 5)
			fx:crater(rv.ground, self.cW * 1.6)
		end
		tl:kick(3, 0.9, s.LookVector)
		tl:stop(0.1)
	end)
	if not m.hide then
		local outc2 = outc(seg(p, v2 - 0.02, v2 + 0.22))
		local outc3 = outc(seg(p, 5.7700000000000005, 6.71))
		m.cf = CFrame.lookAt(rv.ground, rv.ground + rv.mface)
			* newCFrame(0, -self.cH * 0.95 * (1 - outc3), 5.5 * (1 - outc2))
			* CFrame.Angles(0, 0, sin(p * 9) * math.rad(5) * (1 - outc3))
		m.key, m.fill, m.glow, m.embers = 1.15 * smooth(seg(p, v2, v2 + 0.4)), 0.6 * smooth(seg(p, v2, v2 + 0.4)), lerp(3.2, 1, seg(p, v2, v2 + 1)), 40
	end
	self:once("fin", v3 <= p, function()
		rv:Present(0, 0.95)
		self.ended = true
	end)

	if p < 2.4 then
		local t = smooth(p / 2.3)
		return
			self:P(-lerp(5.4, 4.6, t), lerp(1.4, 1.8, t), z0 - lerp(10.4, 8.8, t)),
			self:P(lerp(0.9, 1.1, t), lerp(2.7, 3.1, t), z0 + 3),
			lerp(43, 40, t) + 14 * seg(p, 2.3, 2.36),
			lerp(0, 3, t),
			22
	elseif p < 3.45 then
		self:cut("b")
		local position = self:chest()
		return self:P(7.2, 1.1, z - 2.4), position:Lerp(self:center(), 0.16) + Vector3.new(0, 0.2, 0), 52, -4, 16
	elseif p < 4.85 then
		self:cut("c")
		local t = smooth(seg(p, 3.45, 4.75))
		return
			self:P(lerp(6.6, 5.4, t), lerp(2.3, 1.5, t), z - lerp(8.6, 7, t)),
			self:P(0.4, lerp(2.4, 2.9, t), z * lerp(0.6, 0.72, t)),
			lerp(48, 41, t) + 14 * seg(p, 4.75, 4.85),
			lerp(-3, -7, t),
			20
	elseif p < 5.71 then
		self:cut("d")
		local result = seg(p, 4.85, 5.41)
		return
			self:P(-(d + 9), h * 0.35 + 1.4, lerp(z * 0.9, -d * 0.85, result)),
			self:P(0, h * 1 + 1.6, lerp(z * 0.5, -2, smooth(result))),
			54 + 9 * seg(p, 5.41, 5.47),
			lerp(4, -3, result),
			26
	elseif p < v2 + 0.06 then
		self:glide("e", 1.15, self:P(0, 2, 0), 5)
		local t = smooth(seg(p, 5.71, v2))
		local over, v4 = self:over(
			self:P(self.lx, 3.2, self.lz),
			lerp(9.2, 8.2, t),
			0,
			1.1,
			0.5,
			rv.ground + Vector3.yAxis * self.cH * 0.55
		)
		return over, v4, lerp(58, 52, t), lerp(-2, -5, t), 14
	end
	self:glide("f", 0.42, rv.ground)
	local portrait, head = self:portrait(self:faceSide(-0.45), -0.45, 1 + 0.25 * outc(seg(p, v2, v2 + 0.9)))
	return self:hero({ portrait, head, 50, 6 }, v2 + 0.85, v3 - 0.15)
end

function HuntStory:odds(p: number)
	local odds = self.show.odds
	local rv = self.rv
	if odds then odds:Roll(p, function() return rv:Over() end) end
end
function HuntStory:boom()
	local odds = self.show.odds
	local rv = self.rv
	if odds then
		odds.at = odds.at or function() return rv:Over() end
		odds:Boom()
	end
end

function HuntStory:_Secret(_: number, t: number)
	local fx = self.fx
	local tl = self.tl
	local s = self.S
	local h = self.H
	local d = self.d
	local m = self.M
	local rv = self.rv
	local show = self.show

	local v = (show.odds and 2.9 or 2.1) + 6.1
	local v2 = v + 2.7
	self.needAt = 6.05
	if not self.k then
		local reach = self:reach(function(p) return HuntClips.Lunge(self.z0 - 0.6, p, 1.7) end, 0.4, -self.Rr * 0.94)
		local zn = reach + 2.6
		local gz = zn - (max(rv.hi.Z, self.cD) + 7.5)
		self.k = {
			past = HuntClips.Past(self.z0),
			turn = HuntClips.Turn(self.z0, true),
			lunge = HuntClips.Lunge(self.z0 - 0.6, reach, 1.7),
			none = HuntClips.Nothing(zn),
			zn = zn,
			gz = gz,
		}
	end
	local k = self.k
	if t < 0.6 then
		self:pose(k.past, 1.6)
	elseif t < 1.25 then
		self:pose(k.turn, (t - 0.6) * 1.25, { free = true })
		local gripPoint = self.A:GripPoint("Right")
		self:spear(HuntBody.shaftFrom(
			gripPoint,
			s:VectorToWorldSpace(HuntBody.dirOf(-68 - 112 * smooth(seg(t, 0.6, 1.25)), lerp(-17, 4, seg(t, 0.6, 1.25)))),
			0,
			Vector3.yAxis
		))
	elseif t < 4.35 then
		self:pose(k.lunge, min(t - 1.25, 0.4), { blend = 0.12 })
	elseif v > t then
		self:pose(k.none, t - 4.35, { blend = 0.1 })
	else
		if not self.bes then
			local y = -self.lx
			local sum = k.gz + math.abs(self.lz)
			self.bes = HuntClips.Beside(y, sum, self:yawTo(y, sum, k.gz), true)
		end
		self:pose(self.bes, max(0, t - v - 0.5), { blend = 0, eye = true })
	end
	self:once("in", true, function()
		show:cue("riteStop", { soft = true })
		if fx then
			fx:aura(0)
			fx.tip.to = 0

			FxKit.Burst(fx.folder, newCFrame(self:center()), {
				{ "shard", 16, { s = 1.2, c = fx:shell(), sp = 0.5, life = 5 } },
				{ "glass", 14, { s = 0.8, sp = 0.4, life = 5 } },
			}, { c = color, life = 9 })
			task.delay(0.16, function()
				if fx.folder.Parent and not self.done then FxKit.Freeze(fx.folder, 0.04) end
			end)
			fx:grade(Color3.fromRGB(226, 234, 242), -0.45, 0.16, -0.05, 2)
		end
	end)
	tl.crackU = if t < 1.65 then 0.62 else 0.62 + 0.3 * seg(t, 1.65, 4)
	self:once("lunge", t >= 1.41, function()
		show:cue("rushGo", { at = self:chest(), dir = -s.LookVector })
	end)
	self:once("touch", t >= 1.65, function()
		show:cue("riteStop", {})
		if fx then
			local position = self:P(0, h * 0.5, -self.Rr)
			FxKit.Freeze(fx.folder, 1)
			FxKit.Shock(fx.folder, CFrame.fromMatrix(position, s.RightVector, s.LookVector), {
				r0 = 0.6,
				r = 7,
				dur = 0.24,
				c = color,
				a = 0.8,
				b = 2.2,
			})
			FxKit.Burst(fx.folder, newCFrame(position), {
				{ "hit", 1, { s = 0.8 } },
				{ "glass", 18, { s = 0.7, sp = 0.6 } },
				{ "spark", 20, { s = 0.9 } },
			}, { c = color })
			task.delay(0.12, function()
				if fx.folder.Parent and not self.done then FxKit.Freeze(fx.folder, 0.015) end
			end)
			fx:grade(Color3.fromRGB(216, 228, 238), -1, 0.32, -0.12, 9)
		end
		tl:kick(0.8, 0.3)
		tl:stop(0.05)
	end)

	local list = {
		{ 0.55, 0.9, 0.62, -0.7, 1 },
		{ 0.98, -1, 0.3, -0.5, 1.3 },
		{ 1.36, 0.15, 1.05, -0.9, 1.6 },
		{ 1.68, -0.55, 0.8, -1.2, 1.9 },
		{ 1.9, 0.7, 0.2, -1.3, 2.2 },
	}
	self.cr = self.cr or {}
	for i, item in ipairs(list) do
		self:once("c" .. i, t >= 1.65 + item[1], function()
			show:cue("fracture", { i = i })
			tl:kick(0.3 + 0.12 * i, 0.16)
			if not fx then return end
			self.cr[i] = {
				a = FxKit.Flat(fx.folder, {
					cf = newCFrame(0, -500, 0),
					tex = FxKit.T.fract,
					c = color,
					size = 1,
					a = 1,
					b = 3.4,
					spin = i * 1.9,
				}),
				b = FxKit.Flat(fx.folder, {
					cf = newCFrame(0, -500, 0),
					tex = FxKit.T.crack,
					c = Color3.fromRGB(8, 10, 20),
					le = 0,
					size = 1,
					a = 0.9,
					b = 1,
					spin = i * 1.9,
				}),
				t = t,
				p = self:P(item[2] * (self.Rr + 1.6), item[3] * h, item[4] * (self.Rr + 0.6)),
				s = item[5] * h * 0.62,
			}
			if i == 3 and rv.EYES_ON then
				local adornee = self:keep(FxKit.Host(fx.folder, newCFrame(self.cr[i].p)))
				local g = new("BillboardGui", {
					Adornee = adornee,
					Size = UDim2.fromScale(h * 0.72, 0),
					LightInfluence = 0,
					Brightness = 1.6,
					StudsOffset = Vector3.new(0, 0, 0.6),
					MaxDistance = 500,
				}, show.ctx.folder)
				self:keep(g)
				new("ImageLabel", {
					BackgroundTransparency = 1,
					Image = FxKit.T.eye,
					Size = UDim2.fromScale(1, 1),
					ImageColor3 = self.col:Lerp(white, 0.5),
				}, g)
				self.eye = { g = g, t = t }
			end
		end)
	end
	if self.eye then
		local difference = t - self.eye.t
		local product = smooth(seg(difference, 0.05, 0.2)) * (1 - smooth(seg(difference, 0.62, 0.74)))
		self.eye.g.Size = UDim2.fromScale(h * 0.72, h * 0.72 * product)
		self.eye.g.Enabled = product > 0.02
	end
	for _, v3 in pairs(self.cr) do
		local product = v3.s * (0.6 + 0.4 * outc((t - v3.t) / 0.07)) * (1 + 0.05 * (t - v3.t)) * (1 - seg(t, 3.9, 4.12))
		v3.a:Set({ cf = self:face(v3.p), size = max(product, 0.05) })
		v3.b:Set({ cf = self:face(v3.p, 0.1), size = max(product * 0.8, 0.05) })
	end

	self:once("suck", t >= 3.68, function()
		show:cue("collapse", {})
		if fx then
			FxKit.Freeze(fx.folder, 1)
			local keep = self:keep(FxKit.Host(fx.folder, newCFrame(self:center()), Vector3.new(26, 26, 26)))
			FxKit.Emit(keep, "glass", {
				c = color,
				s = 1,
				shape = "Sphere",
				surface = true,
				inward = true,
				sp = 1.6,
				g = 0,
				life = 0.5,
			}):Emit(math.floor(60 * FxKit.Q()))
			FxKit.Emit(keep, "streak", {
				c = color,
				s = 1.6,
				shape = "Sphere",
				surface = true,
				inward = true,
				sp = 0.9,
				life = 1.2,
			}):Emit(math.floor(80 * FxKit.Q()))
			local host = FxKit.Host(show.ctx.folder, newCFrame(self:center()), Vector3.new(0.1, 0.1, 0.1))
			host.Shape, host.Transparency, host.Color, host.Material = Enum.PartType.Ball, 0, black, Enum.Material.Neon
			self.ball = self:keep(host)
		end
	end)
	if self.ball and self.ball.Parent then
		local value = seg(t, 3.68, 4)
		local value2 = seg(t, 4, 4.14)
		self.ball.Size = Vector3.one * max(0.05, h * 1.5 * outc(value) * (1 - inc(value2)))
		if value2 >= 1 then self.ball:Destroy() end
	end
	self:once("gone", t >= 4, function()
		self:noEgg()
		if fx then
			for _, v in pairs(self.cr) do
				v.a:Destroy()
				v.b:Destroy()
			end
			self.cr = {}
			if fx.ecl then
				fx.ecl.p:Destroy()
				fx.ecl = nil
				if fx.hole then
					fx.hole:Destroy()
					fx.hole = nil
				end
			end
			FxKit.Shock(fx.folder, self:face(self:P(0, h * 0.5, 0)), {
				r0 = 1,
				r = 12,
				dur = 0.3,
				c = color,
				a = 0.9,
				b = 3,
			})
		end
		show:cue("riteHush", {})
	end)
	self:once("empty", t >= 4.35, function()
		if fx then fx:grade(Color3.fromRGB(222, 230, 242), -0.72, 0.06, 0.05, 6) end
		show:dark(1.5, 0.3)
		rv:HideEggs(110)
	end)

	self:once("behind", t >= 6.1, function()
		show:cue("storyBehind", {})
		show:cue("mystery", { v = 0.4, s = 0.76, oct = 0.86, cut = v - 6.1 - 0.08 })
		rv:Stand(self:floor(0, k.gz), -s.LookVector, 0)
		self.k.ground = rv.ground
		m.hide, m.shape, m.line = false, 1, 0.55
		show:dark(0.75, 0.05)
		if fx then fx:grade(Color3.fromRGB(206, 218, 234), -0.8, 0.2, -0.03, 30) end
	end)

	m.eyes = smooth(seg(t, 6.85, 7.069999999999999)) * (1 - smooth(seg(t, v + 0.6, v + 1.4)))
	self:once("eyes", t >= 6.85, function() show:cue("storyEyes", {}) end)
	self:once("roll", t >= 6.5, function() self:odds(v - 6.1 - 0.4) end)
	self:once("break", v <= t, function()
		local currentCamera = Workspace.CurrentCamera
		show:cue("shatter", {})
		self:boom()
		rv:Special()
		if fx then
			local cframe = currentCamera.CFrame
			local instance = FxKit.Flat(fx.folder, {
				cf = cframe * newCFrame(0, 0, -6) * CFrame.Angles(math.rad(90), 0, 0),
				tex = FxKit.T.fract,
				c = color,
				size = 13,
				a = 1,
				b = 4,
			})
			FxKit.Run(0.3, function(x)
				if not instance.part.Parent then return false end
				instance:Set({
					cf = currentCamera.CFrame * newCFrame(0, 0, -6) * CFrame.Angles(math.rad(90), 0, 0),
					a = 1 - x ^ 2,
					size = 13 + 5 * x,
				})
			end, function() instance:Destroy() end)
			local instance2 = FxKit.Host(
				fx.folder,
				cframe * newCFrame(0, 0, -10) * CFrame.Angles(math.rad(90), 0, 0),
				Vector3.new(24, 0.4, 14)
			)
			FxKit.Emit(instance2, "glass", {
				c = Color3.fromRGB(190, 220, 236),
				l = white,
				s = 2.6,
				shape = "Box",
				spread = Vector2.new(70, 70),
				sp = 0.7,
				life = 1.5,
				g = 0.7,
			}):Emit(math.floor(60 * FxKit.Q()))
			FxKit.Emit(instance2, "glass", {
				c = color,
				s = 1.2,
				shape = "Box",
				spread = Vector2.new(80, 80),
				sp = 1,
				life = 1.3,
				g = 0.7,
			}):Emit(math.floor(50 * FxKit.Q()))
			task.delay(3, function() instance2:Destroy() end)
			fx:ink(rv.ground + Vector3.yAxis * self.cH * 0.5, 0.12, color)
			fx:grade(Color3.fromRGB(240, 246, 255), 0.1, 0.18, -0.02, 14)
			fx:groundHit(rv.ground, 2.4, self.col, {
				ripple = true,
				hold = 40,
				stay = true,
				up = s.UpVector,
				smoke = 0.4,
			})
		end
		self:back(Color3.fromRGB(126, 156, 226), max(self.cH * 0.55, 6), self.cW + 16)
		show:dark(0.8, 0.3)
		tl:kick(2.6, 0.7)
		tl:stop(0.09)
	end)
	if not m.hide then
		m.cf = CFrame.lookAt(rv.ground, rv.ground + rv.mface)
			- Vector3.yAxis * self.cH * 1.15 * (1 - smooth(seg(t, 6.1, 7.449999999999999)))
		local smoothed = smooth(seg(t, v, v + 0.3))
		m.shape = 1 - smoothed
		m.key, m.fill, m.glow, m.embers = 1.15 * smoothed, 0.6 * smoothed, 0.5 + 1 * smoothed, 30 * smoothed

		if v <= t and fx and fx.ecl then
			fx.ecl.dark = 0.78 * smooth(seg(t, v + 0.06, v + 0.55))
		end
	end
	self:once("fin", v2 <= t, function()
		rv:Present(0, 1)
		self.ended = true
	end)
	if t < 1.63 then
		self:cut("a")
		local t2 = smooth(t / 1.65)
		return
			self:P(lerp(-4.2, -5.4, t2), lerp(1.4, 1.9, t2), self.z0 - lerp(6.6, 5.2, t2)),
			self:P(0, lerp(2.4, 3.4, t2), lerp(self.z0 + 2, self.z0 * 0.45, t2)),
			lerp(47, 50, t2),
			lerp(2, -2, t2),
			16
	elseif t < 4.35 then
		self:cut("b")
		local t2 = smooth(seg(t, 1.65, 4))

		local angle = rad(lerp(-168, -28, t2))
		local sum = d + lerp(6.6, 4.2, t2)
		local result = self:P(0, h * 0.5 + 0.4, lerp(-(self.Rr + 1.4), -self.Rr * 0.5, t2))
		return
			self:P(cos(angle) * sum, lerp(1.3, h * 0.66, t2), -self.Rr * 0.6 + sin(angle) * sum),
			result,
			lerp(48, 42, t2) - 6 * seg(t, 3.7, 4),
			lerp(-5, 4, t2),
			40
	elseif t < 6.1 then
		self:cut("c")
		local t2 = seg(t, 4.35, 6.1)

		return
			self:P(lerp(13, 11.5, t2), lerp(8.5, 7.6, t2), k.zn - lerp(15, 13.6, t2)),
			self:P(0, 1.6, k.zn),
			44,
			0,
			20
	elseif v > t then
		self:glide("d", 1.25, self:P(0, 2.4, k.zn), 0)
		local t2 = smooth(seg(t, 6.1, v))
		local over, v3 = self:over(self:P(0, 3.4, k.zn), lerp(8.6, 7.4, t2), 1, lerp(1.5, 1.1, t2), lerp(0.26, 0.3, t2))
		return over, self:P(-0.6, 3.6, k.zn):Lerp(v3, smooth(seg(t, 6.35, 7.05))), lerp(46, 54, t2), lerp(0, -4, t2), 30
	end
	self:glide("e", 0.4, rv.ground)
	local portrait, head = self:portrait(-0.42, -0.42, 1 + 0.3 * outc(seg(t, v, v + 1)))
	return self:hero({ portrait, head, 48, -6 }, v + 0.95, v2 - 0.15)
end
require(parent:WaitForChild("HuntStory2"))(HuntStory)
require(parent:WaitForChild("HuntSky")).Story(HuntStory)
require(parent:WaitForChild("HuntBlade")).Story(HuntStory)
return HuntStory