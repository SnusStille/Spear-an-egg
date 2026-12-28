local HuntTimeline = {}
HuntTimeline.__index = HuntTimeline
local newVector3, newCFrame = Vector3.new, CFrame.new

local rad = math.rad
local sin = math.sin
local cos = math.cos
local exp = math.exp
local clamp = math.clamp
local max = math.max
local min = math.min
local currentA, currentB
function HuntTimeline.setup(a, b)
	currentA = a
	currentB = b
end

local function seg(p, p2, p3): number
	return clamp((p - p2) / (p3 - p2), 0, 1)
end
local function smooth(value)
	value = clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function smoother(value)
	value = clamp(value, 0, 1)
	return value * value * value * (value * (6 * value - 15) + 10)
end
local function outc(value: number)
	value = clamp(value, 0, 1)
	return 1 - (1 - value) ^ 3
end
local function inc(value: number)
	value = clamp(value, 0, 1)
	return value * value * value
end
local function lerp(a, b, t)
	return a + (b - a) * t
end
HuntTimeline.ease = { seg = seg, smooth = smooth, smoother = smoother, outc = outc, inc = inc, lerp = lerp }

function HuntTimeline.new(ctx)
	local self = setmetatable({}, HuntTimeline)
	local a, len = ctx.A, ctx.len
	self.ctx = ctx
	self.A = a
	self.L = len
	self.phase, self.pt, self.T = "throw", 0, 0
	self.hold = 0
	self.shake, self.shakeT = {}, 0
	self.fired = {}
	self.cam = { pos = newVector3(), look = newVector3(), fov = 50, roll = 0 }
	self.cut = true
	self.marks = { throw = 0 }
	self.zoff = 0
	self.out = { shaft = nil, free = false }
	currentA.compile(currentB.Throw)
	return self
end
function HuntTimeline:cue(p: string, options)
	if self.ctx.cue then self.ctx.cue(p, options or {}) end
end
function HuntTimeline:once(key: string, flag: boolean, callback)
	if flag and not self.fired[key] then
		self.fired[key] = true
		if callback then
			callback()
		else
			self:cue(key)
		end
	end
end
function HuntTimeline:go(key: string)
	self.phase = key
	self.pt = 0
	self.heldNow = false
	self.fired = {}
	self.cut = true
	if not self.marks[key] then self.marks[key] = self.T end
	self:cue("phase", { name = key })
end
function HuntTimeline:stop(p: number)
	self.hold = max(self.hold, p)
end
function HuntTimeline:kick(p: number, value: number?, dir: Vector3?)
	table.insert(self.shake, { a = p, d = value or 0.35, t = 0, dir = dir })
end

function HuntTimeline:fit(fov: number, value: number?): number
	local aspect = self.ctx.aspect or 1.78
	local v = value or 1.55
	if aspect >= v then return fov end
	return clamp(math.deg(math.atan(math.tan(rad(fov) / 2) * v / aspect) * 2), fov, 88)
end
function HuntTimeline:frame(pos: Vector3, look: Vector3, fov: number, roll: number?, value: number?, p: number)
	local cam = self.cam
	fov = self:fit(fov)
	if self.cut then
		cam.pos = pos
		cam.look = look
		cam.fov = fov
		cam.roll = roll or 0
		self.cut = false
	else
		local alpha = 1 - exp(-(value or 14) * p)
		cam.pos = cam.pos:Lerp(pos, alpha)
		cam.look = cam.look:Lerp(look, alpha)
		cam.fov += (fov - cam.fov) * alpha
		cam.roll += ((roll or 0) - cam.roll) * alpha
	end
end

function HuntTimeline:camera(amount: number)
	local cam = self.cam
	self.shakeT += amount
	local shakeT = self.shakeT
	local distance = (cam.look - cam.pos).Magnitude
	local direction = (cam.look - cam.pos).Unit
	local unit = direction:Cross(Vector3.yAxis).Unit
	local cross = unit:Cross(direction)
	local v = newVector3()
	local degrees = sin(shakeT * 1.7) * 0.12 + sin(shakeT * 3.1 + 1) * 0.07
	local degrees2 = sin(shakeT * 1.3 + 2) * 0.12 + sin(shakeT * 2.7) * 0.07
	local sum = 0
	for i = #self.shake, 1, -1 do
		local entry = self.shake[i]
		entry.t += amount
		local remaining = 1 - entry.t / entry.d
		if remaining <= 0 then
			table.remove(self.shake, i)
		else
			remaining *= remaining
			local v2 = entry.t * 46
			v += (unit * sin(v2 * 1.1 + i) + cross * cos(v2 * 0.93 + i * 2)) * (0.16 * entry.a * remaining)
			if entry.dir then
				v += entry.dir * (0.5 * entry.a * sin(min(1, entry.t / entry.d * 2.2) * math.pi) * remaining)
			end
			degrees += sin(v2 * 0.9) * 0.55 * entry.a * remaining
			sum += cos(v2 * 0.8 + 1) * 0.8 * entry.a * remaining
		end
	end
	v *= clamp(distance / 12, 0.5, 2.5) * (self.ctx.shakeMul or 1)
	return
		cam.pos + v,
		cam.look + (unit * math.tan(rad(degrees2)) + cross * math.tan(rad(degrees))) * distance + v,
		cam.fov,
		cam.roll + sum
end
local function P(cframe: CFrame, x, y, z): Vector3
	return cframe * newVector3(x, y, z)
end

function HuntTimeline:_throw(p: number)
	if self.ctx.open == "leap" then return self:_leap(p) end
	local a = self.A
	local s0 = self.ctx.S0
	local throw = currentB.Throw
	local pt = self.pt
	local sample = currentA.sample(throw, pt)
	local flag = pt < throw.release

	if flag and pt > 0.7 then
		local product = 0.6 * seg(pt, 0.7, 1.24) * (1 - seg(pt, 1.24, 1.4))
		sample.RS[1] += sin(self.T * 61) * product
		sample.W[3] += sin(self.T * 53 + 1) * 0.5 * product
		sample.root[2] += sin(self.T * 57) * 0.006 * product
	end
	local shaft = currentA.pose(a, s0, sample, { len = self.L, free = not flag })
	if flag then
		self.out.shaft = shaft
	else
		if not self.flyFrom then
			self.flyFrom = currentA.pose(a, s0, currentA.sample(throw, throw.release - 0.001), { len = self.L })
			currentA.pose(a, s0, sample, { free = true })
		end
		local difference = pt - throw.release
		self.out.shaft = newCFrame(
			s0:VectorToWorldSpace(currentA.dirOf(0, 6)) * (175 * difference + 240 * difference * difference)
		)
			* self.flyFrom
			* CFrame.Angles(0, 0, difference * 9)
	end
	self.out.free = not flag
	local localPoint = s0:PointToObjectSpace(a.cf.UpperTorso.Position)
	self:once("draw", pt > 0.3)
	self:once("tension", pt > 0.72)
	self:once("drive", pt > 1.24)
	self:once("plant", pt >= throw.plant, function()
		self:cue("plant", { at = s0 * Vector3.new(-0.3, 0, -3.2) })
		self:kick(0.7, 0.3, -Vector3.yAxis)
	end)
	self:once("release", pt >= throw.release, function()
		self:cue("release", { shaft = self.flyFrom, dir = s0.LookVector })
		self:kick(1.1, 0.5, s0.LookVector)
		self:stop(0.05)
	end)
	self:once("crouch", pt > 2.8)
	self:once("launch", pt > 3.18, function()
		self:cue("launch", { at = s0 * Vector3.new(0, 0, -4.8) })
		self:kick(1.2, 0.4, Vector3.yAxis)
	end)
	if pt < 1.24 then
		local t = smooth(seg(pt, 0, 1.24))

		self:frame(
			P(s0, lerp(8.2, 7.1, t), lerp(1.7, 1, t), lerp(-4.2, -1.7, t)),
			P(s0, 0, lerp(3, 3.25, t), lerp(-0.1, 0.35, t)),
			lerp(50, 46, t),
			lerp(0, -5, t),
			30,
			p
		)
	elseif pt < 2 then
		if not self.shotB then
			self.shotB = true
			self.cut = true
		end
		local product = seg(pt, 1.7, 1.78) * (1 - seg(pt, 1.8, 2))

		self:frame(P(s0, 9.4, 2.3, localPoint.Z - 1.9), P(s0, 0, 2.9, localPoint.Z - 1.1), 50 + 12 * product, 0, 16, p)
	else
		if not self.shotC then
			self.shotC = true
			self.cut = true
		end

		local t = smooth(seg(pt, 2, 3.3))

		self:frame(
			P(s0, 3, lerp(1.9, 1.2, t), -4.9 + lerp(7.4, 6.2, t)),
			P(s0, lerp(0.9, 0.5, t), lerp(3.3, 3.5, t), -12),
			lerp(56, 62, t) + 14 * inc(seg(pt, 3.16, 3.32)),
			0,
			18,
			p
		)
	end
	if pt >= throw.len then
		self.k = 1
		self:go("relay")
	end
end

local relay = {
	{ clip = "KickA", len = 1.18, h = 9, stop = 0.13 },
	{ clip = "SpinB", len = 1.6, h = 10, stop = 0.1 },
	{ clip = "KickC", len = 1.26, h = 8, stop = 0.17 },
}
HuntTimeline.RELAY = relay
function HuntTimeline:_relay(p: number)
	local k = self.k
	local v = self.slots and self.slots[k] or k
	local entry = relay[v]
	local world = self.ctx.worlds[k]
	local compile = currentA.compile(currentB[entry.clip])
	local contact = compile.contact
	local a = self.A
	local pt = self.pt
	self:once("enter", true, function()
		self.zoff = 0
		self.contactP = nil
		self:cue("world", { k = k, world = world })
	end)

	local t = 1 - smooth(math.abs(pt - contact) / 0.42)
	self.zoff += lerp(if contact > pt then 88 else 60, 9, t) * p
	local cframe = world.cf * newCFrame(0, entry.h + (world.slope or 0) * self.zoff, -self.zoff)
	local sample = currentA.sample(compile, pt)
	local shaft

	if compile.limb then
		if not self.contactP then
			currentA.pose(a, CFrame.identity, currentA.sample(compile, contact), { free = true })
			local entry2 = a.cf[compile.limb]
			self.contactP = entry2.Position - entry2.UpVector * 0.16
			self.contactD = currentA.dirOf(compile.dir[1], compile.dir[2])
		end
		local contactP, contactD = self.contactP, self.contactD
		local sum

		if contact > pt then
			local value = pt / contact
			local v2
			if v == 3 then
				v2 = lerp(4, compile.dir[2], smooth(seg(pt, 0.05, 0.5)))
			else
				v2 = lerp(-9, 0, smooth(seg(pt, contact - 0.22, contact)))
			end
			local v3 = 3 * (1 - value)
			local dir = currentA.dirOf(v3 * sin(pt * 17), v2 + v3 * 0.6 * sin(pt * 13))

			local v4
			if v == 3 then
				v4 = Vector3.new(-2.2, 1.6, 0) * (1 - smooth(seg(pt, 0.1, 0.56)))
			else
				v4 = newVector3()
			end

			sum = currentA.look(dir) + (contactP + dir * (self.L / 2 + lerp(1.5, 0, smooth(value))) + v4)
		else
			local difference = pt - contact
			sum = currentA.look(contactD) * CFrame.Angles(0, 0, difference * 14)
				+ (contactP + contactD * (self.L / 2 + 130 * difference + 420 * difference * difference))
		end
		currentA.pose(a, cframe, sample, { free = true })
		shaft = cframe * sum
	else
		self.heldNow = pt >= compile.grab and pt < contact
		if self.heldNow then
			shaft = currentA.pose(a, cframe, sample, { len = self.L, frame = compile.frame })
		elseif pt < compile.grab then
			local pose = currentA.pose(a, cframe, currentA.sample(compile, compile.grab), {
				len = self.L,
				frame = compile.frame,
			})
			currentA.pose(a, cframe, sample, { free = true })
			shaft = newCFrame(cframe:VectorToWorldSpace(Vector3.new(-0.4, 0.5, -1.2) * (1 - pt / compile.grab))) * pose
		else
			local difference = pt - contact
			local pose = currentA.pose(a, cframe, currentA.sample(compile, contact - 0.001), {
				len = self.L,
				frame = compile.frame,
			})
			currentA.pose(a, cframe, sample, { free = true })
			shaft = newCFrame(
				cframe:VectorToWorldSpace(Vector3.new(0, 0.05, -1)) * (120 * difference + 420 * difference * difference)
			)
				* pose
		end
		self:once("grab", pt >= compile.grab, function()
			self:cue("grab", { at = a:GripPoint("Right") })
		end)
		self:once("whoosh1", pt > 0.42)
		self:once("whoosh2", pt > 0.8)
	end
	local out, out2 = self.out, self.out
	out.shaft = shaft
	out2.free = true
	self.stage = cframe
	local at = if compile.limb then cframe * self.contactP else cframe * Vector3.new(0, 3.6, -1.6)
	self:once("smash", contact <= pt, function()
		self:cue("smash", {
			k = k,
			world = world,
			at = at,
			dir = cframe:VectorToWorldSpace(if compile.limb then self.contactD else Vector3.new(0, 0, -1)),
			last = k == #self.ctx.worlds,
			stop = entry.stop,
		})
		self:stop(entry.stop)
		self:kick(1 + 0.35 * v, 0.5, cframe:VectorToWorldSpace(Vector3.new(0, 0, -1)))
	end)

	local result = seg(pt, contact, contact + 0.5)
	local t2 = smooth(seg(pt, 0, contact))
	if v == 1 then
		local v2 = inc(seg(pt, contact + 0.12, entry.len)) * 9
		self:frame(
			P(cframe, lerp(12.8, 10.2, t2), lerp(4.2, 2, t2), lerp(1.2, -2.6, t2) - v2 * 0.35),
			P(cframe, 0, 3, lerp(-1.6, -2.7, t2) - v2),
			self:w(lerp(54, 48, t2)) + 12 * result,
			lerp(3, -3, t2),
			26,
			p
		)
	elseif v == 2 then
		local angle = rad(lerp(-46, 34, smoother(seg(pt, 0, contact + 0.1))))
		local lerped = lerp(13.6, 11.2, t2)
		local v2 = inc(seg(pt, contact + 0.1, entry.len)) * 9
		self:frame(
			P(cframe, cos(angle) * lerped, lerp(6.6, 1.4, smooth(seg(pt, 0.1, contact))), sin(angle) * lerped),
			P(cframe, 0, 3.4, -1.4 - v2),
			self:w(lerp(56, 52, seg(pt, 0, contact))) + 12 * result,
			lerp(-6, 5, seg(pt, 0, contact)),
			24,
			p
		)
	else
		local result2 = inc(seg(pt, contact + 0.05, entry.len))
		self:frame(
			P(cframe, lerp(11.4, 9.4, t2), lerp(2.6, -1.8, t2), lerp(-2.4, -4.2, t2)),
			P(cframe, 0, lerp(3.2, 4.4, t2) + result2 * 13, lerp(-0.6, -0.9, t2) - result2 * 7),
			lerp(56, 58, t2) + 8 * result,
			lerp(0, 7, t2),
			26,
			p
		)
	end
	if pt >= entry.len then
		if k < #self.ctx.worlds then
			self.k = k + 1
			self:go("relay")
		else
			self:_startArrive()
		end
	end
end

function HuntTimeline:_startArrive()
	self.H = { -2.4, self.ctx.dest.height or 14.5, 23 }
	self.catch = currentA.compile(currentB.Catch(self.H, -28))
	self:go("arrive")
	self.pt = 0.14
end
function HuntTimeline:_aimCam()
	local h = self.H

	local ratio = ((self.ctx.dest.half or 21) + 3) / (0.4663076581549986 * (self.ctx.aspect or 1.78))
	local clamped = clamp(ratio - 30, -7, 26)
	return newVector3(4.6, h[2] + 9.2 + clamped * 0.5, h[3] + 9.6 + clamped * 0.8), Vector3.new(0.6, 4.4, 0), 50
end
function HuntTimeline:_arrive(p: number)
	local a = self.A
	local cf = self.ctx.dest.cf
	local catch = self.catch
	local pt = self.pt
	local sample = currentA.sample(catch, pt)
	local flag = pt >= catch.grab
	local shaft

	if flag then
		shaft = currentA.pose(a, cf, sample, { len = self.L })
	else
		local pose = currentA.pose(a, cf, currentA.sample(catch, catch.grab), { len = self.L })
		currentA.pose(a, cf, sample, { free = true })
		local ratio = pt / catch.grab
		shaft = newCFrame(cf:VectorToWorldSpace(Vector3.new(0.3, -26, 3) * (1 - ratio) ^ 2))
			* pose
			* CFrame.Angles(0, 0, (1 - ratio) * 10)
	end
	local out, out2 = self.out, self.out
	out.shaft = shaft
	out2.free = not flag
	local h = self.H
	local vector3 = newVector3(h[1] + 7.6, h[2] - 7.4, h[3] - 9.4)
	local vector3_2 = newVector3(h[1] - 0.2, h[2] + 3.3, h[3])
	self:once(
		"arrive",
		true,
		function()
			self:cue("arrive", { hold = P(cf, h[1], h[2] + 3.2, h[3]), cam = cf * vector3 })
		end
	)
	self:once("catch", flag, function()
		self:cue("catch", { at = a:GripPoint("Right") })
		self:stop(0.07)
		self:kick(0.6, 0.35, Vector3.yAxis)
	end)
	self:once("slow", pt > catch.hold - 0.2)
	local aimCam, v, v2 = self:_aimCam()
	if pt < 1.3 then
		local t = smooth(seg(pt, 0, 1.3))
		self:frame(
			P(cf, vector3.X - 0.8 * t, vector3.Y + 0.5 * t, vector3.Z + 0.9 * t),
			P(cf, vector3_2.X, vector3_2.Y - 6.5 * (1 - outc(seg(pt, 0.08, 0.7))), vector3_2.Z),
			lerp(56, 44, smooth(seg(pt, 0, 0.9))),
			lerp(6, -2, t),
			20,
			p
		)
	else
		local t = smoother(seg(pt, 1.3, 2.35))
		local vector3_3 = newVector3(h[1], h[2] + 2.6, h[3])
		local v3 = math.atan2(vector3.Z - vector3_3.Z, vector3.X - vector3_3.X)
		local v4 = math.atan2(aimCam.Z - vector3_3.Z, aimCam.X - vector3_3.X)
		local vector3_4 = newVector3(vector3.X - vector3_3.X, 0, vector3.Z - vector3_3.Z)
		local magnitude = vector3_4.Magnitude
		local magnitude2 = newVector3(aimCam.X - vector3_3.X, 0, aimCam.Z - vector3_3.Z).Magnitude
		local angle = lerp(v3, v4, t)
		local sum = lerp(magnitude, magnitude2, t) + sin(math.pi * t) * 3.5
		self:frame(
			P(cf, vector3_3.X + cos(angle) * sum, lerp(vector3.Y + 0.5, aimCam.Y, t), vector3_3.Z + sin(angle) * sum),
			cf * vector3_2:Lerp(v, smoother(seg(pt, 1.6, 2.5))),
			lerp(44, v2, t),
			lerp(-2, 0, t),
			22,
			p
		)
	end
	if pt >= 2.5 then
		self.holdT = pt
		self.lastS = sample
		self:go("aim")
		self.cut = false
	end
end
function HuntTimeline:_aim(p: number)
	local a, cf = self.A, self.ctx.dest.cf
	self.holdT += p * 0.8
	if self.holdT > 8.3 then self.holdT -= 5.2 end
	local sample = currentA.sample(self.catch, self.holdT)

	local target = self.ctx.target and self.ctx.target()
	if target then
		local localPoint = cf:PointToObjectSpace(target)
		local v = math.deg(math.atan2(-(localPoint.X - self.H[1]), self.H[3] - localPoint.Z))
		self.aimYaw = (self.aimYaw or 0) + (v - (self.aimYaw or 0)) * (1 - exp(p * -7))
		sample.root[4] += self.aimYaw * 0.8
		sample.sp[1] += self.aimYaw
	end
	self.lastS = sample
	self.out.shaft = currentA.pose(a, cf, sample, { len = self.L })
	self.out.free = false
	local aimCam, v, v2 = self:_aimCam()
	self:frame(
		P(cf, aimCam.X, aimCam.Y - min(1, self.pt * 0.12), aimCam.Z - min(1, self.pt * 0.1)),
		cf * v,
		v2 - min(3, self.pt * 0.6),
		0,
		10,
		p
	)
end

function HuntTimeline:Strike(egg)
	local cf = self.ctx.dest.cf
	local a = self.A
	local l = self.L
	self.egg = egg

	local lastS = self.lastS
	local product = cf * newVector3(lastS.root[1], lastS.root[2] + a.standOffset, lastS.root[3])
	local upVector = cf.UpVector
	local vector = egg.ground - product
	vector -= upVector * vector:Dot(upVector)
	local cframe = CFrame.fromMatrix(egg.ground, vector.Unit:Cross(upVector), upVector, -vector.Unit)
	self.SS = cframe
	local localPoint = cframe:PointToObjectSpace(product)
	local v = math.deg(math.atan2(cf.LookVector:Dot(cframe.RightVector), cf.LookVector:Dot(cframe.LookVector)))
	local list = {
		localPoint.X,
		localPoint.Y - a.standOffset,
		localPoint.Z,
		lastS.root[4] - v,
		lastS.root[5],
		lastS.root[6],
	}
	local cframeLocalPoint = cframe:PointToObjectSpace(egg.center)

	local ang = clamp(math.deg(math.atan2(localPoint.Y - cframeLocalPoint.Y, localPoint.Z)), 34, 58)
	local dir = currentA.dirOf(0, -ang)
	local difference = cframeLocalPoint - newVector3(dir.X * egg.R * 0.9, dir.Y * egg.H * 0.46, dir.Z * egg.R * 0.9)
	local dive = currentB.Dive(list, { 0, 0, 0 }, ang)
	local shaftAt = currentA.shaftAt(
		currentA.pose(a, CFrame.identity, currentA.sample(dive, dive.contact), { len = l }),
		l / 2
	)
	local vector_2 = difference + dir * min(1.1, egg.R * 0.4) - shaftAt
	local hitP = cframe * difference
	local hitD = cframe:VectorToWorldSpace(dir)
	self.hitP = hitP
	self.hitD = hitD
	self.ang = ang
	self.to = { vector_2.X, vector_2.Y, vector_2.Z }
	self.dive = currentA.compile(currentB.Dive(list, self.to, ang))
	self:go("dive")
	self:cue("commit", { egg = egg })
end
function HuntTimeline:_dive(p: number)
	local a, ss, dive, egg = self.A, self.SS, self.dive, self.egg
	local pt = self.pt
	self.out.shaft = currentA.pose(a, ss, currentA.sample(dive, min(pt, dive.contact)), { len = self.L })
	self.out.free = false
	local h = egg.H
	self:once("wind", pt > 0.08)
	self:once("diveGo", pt >= dive.go, function()
		self:cue("diveGo", { at = a.cf.LowerTorso.Position })
		self:kick(0.5, 0.25)
	end)
	local localPoint = ss:PointToObjectSpace(a.cf.UpperTorso.Position)
	if pt < 0.86 then
		local t = smooth(seg(pt, 0, 0.62))
		self.diveFrom = self.diveFrom or localPoint
		local diveFrom = self.diveFrom
		local lerped = lerp(12.5, 10.2, t)
		self:once(
			"diveCam",
			true,
			function()
				self:cue("diveCam", {
					hold = ss * diveFrom,
					cam = P(ss, diveFrom.X + 5.04, diveFrom.Y - 4.32, diveFrom.Z - 10.08),
				})
			end
		)

		self:frame(
			P(ss, diveFrom.X + lerped * 0.42, diveFrom.Y - lerped * 0.36, diveFrom.Z - lerped * 0.84),
			P(ss, localPoint.X, localPoint.Y + 0.2, localPoint.Z),
			lerp(50, 44, t) + 16 * inc(seg(pt, 0.62, 0.86)),
			lerp(-3, -8, t),
			40,
			p
		)
	else
		if not self.shotE then
			self.shotE = true
			self.cut = true
			self:cue("contactShot")
		end
		self:frame(P(ss, egg.R + 13.5, h * 0.7 + 1.4, 1.2), P(ss, 0, h * 0.82 + 0.8, 2.4), 50, 0, 40, p)
	end
	if pt >= dive.contact then
		self:cue("impact", { at = self.hitP, dir = self.hitD, egg = egg })
		self:stop(0.2)
		self:kick(2, 0.65, self.hitD)
		self.landZ = -(egg.R + 4.2)
		self.endZ = self.landZ - 3.1
		self.vault = currentA.compile(currentB.Vault(self.to, self.ang, h + 0.4, self.landZ))
		self:go("vault")
		self.cut = false
	end
end

function HuntTimeline:_vault(p: number)
	local a, ss, vault, egg = self.A, self.SS, self.vault, self.egg
	local pt = self.pt
	self.out.shaft = currentA.pose(a, ss, currentA.sample(vault, pt), { len = self.L })
	local h = egg.H
	self:once("drop", pt > 0.03)
	self:once("rip", pt >= vault.rip, function()
		self:cue("rip", { at = self.hitP, dir = self.hitD })
	end)
	self:once("land", pt >= vault.land, function()
		self:cue("land", { at = P(ss, 0.1, 0, self.landZ), to = P(ss, 0.1, 0, self.endZ) })
		self:kick(0.9, 0.35, -Vector3.yAxis)
	end)
	if pt < 0.56 then
		local smoothed = smooth(seg(pt, 0.06, 0.56))
		self:frame(
			P(ss, egg.R + 13.5 + 1.5 * smoothed, h * 0.7 + 1.4 + 1.5 * smoothed, 1.2 - 3.5 * smoothed),
			P(ss, 0, h * 0.82 + 0.8 + 3.2 * smoothed, 2.4 - 3.4 * smoothed),
			50 + 5 * smoothed,
			0,
			12,
			p
		)
	else
		if not self.shotF then
			self.shotF = true
			self.cut = true
			self:cue("groundShot")
		end
		self:_groundCam(p, 0)
	end
	if pt >= vault.len then
		self.stomp = currentA.compile(currentB.Stomp(self.endZ))
		self:go("stomp")
		self.cut = false
	end
end

function HuntTimeline:_groundCam(p: number, t: number)
	local pos, look, fov = self:_groundAt(t)
	self:frame(pos, look, fov, 0, 16, p)
end
function HuntTimeline:_groundAt(t: number)
	local ss, egg = self.SS, self.egg
	local endZ = self.endZ
	local clamped = max(0, egg.H - 6)
	local vector3 = newVector3(lerp(-6.6, -6, t), lerp(1.3, 1.6, t), endZ - lerp(8, 7, t))

	local y = ss:PointToObjectSpace(self.A.cf.UpperTorso.Position).Y
	local vector3_2 = newVector3(lerp(-0.9, -0.8, t), clamped * 0.25 + 3.1 + clamp((y - 4.2) * 0.62, 0, 9), endZ * 0.5)
	return ss * vector3, ss * vector3_2, lerp(56, 51, t) + clamped * 1.2 + clamp((y - 4.2) * 1.3, 0, 10)
end
function HuntTimeline:_stompPose(p, p2: number)
	local a, ss = self.A, self.SS
	local sample = currentA.sample(p, p2)
	local shaft

	if p.stomp <= p2 then
		if not self.planted then
			local localPoint = ss:PointToObjectSpace(currentA.pose(a, ss, currentA.sample(p, p.stomp), { len = self.L }).Position)
			self.planted = ss
				* newCFrame(localPoint.X, self.L / 2 - 0.25, localPoint.Z)
				* CFrame.Angles(math.rad(90), 0, 0)
		end
		shaft = self.planted
		currentA.pose(a, ss, sample, { free = true })
	else
		shaft = currentA.pose(a, ss, sample, { len = self.L })
		local min2 = min(
			ss:PointToObjectSpace(currentA.shaftAt(shaft, -self.L / 2)).Y,
			ss:PointToObjectSpace(currentA.shaftAt(shaft, self.L / 2)).Y
		)
		if min2 < 0.05 then shaft = newCFrame(Vector3.yAxis * (0.05 - min2)) * shaft end
	end
	local function hand(p, p3)
		local localPoint = shaft:PointToObjectSpace(a:GripPoint(p))
		a:ArmIK(
			p,
			currentA.shaftAt(shaft, clamp(-localPoint.Z, -self.L * 0.42, self.L * 0.42)),
			a.cf.UpperTorso.RightVector * p3 * 0.8 - Vector3.new(0, 0.4, 0),
			1
		)
	end
	hand("Right", 1)
	if sample.sp[4] > 0.5 then hand("Left", -1) end
	local out, out2 = self.out, self.out
	out.shaft = shaft
	out2.free = false
end
function HuntTimeline:_stompAt()
	local localPoint = self.SS:PointToObjectSpace(self.planted.Position)
	return P(self.SS, localPoint.X, 0, localPoint.Z)
end
function HuntTimeline:_stomp(p: number)
	local stomp = self.stomp
	local pt = self.pt
	self:_stompPose(stomp, pt)
	self:once("twirl", pt > 0.28)
	self:once("stomp", pt >= stomp.stomp, function()
		self:cue("stomp", { n = 1, at = self:_stompAt(), final = self.ctx.stomps == 1 })
		self:stop(0.1)
		self:kick(1.1, 0.4, -Vector3.yAxis)
	end)
	self:_groundCam(p, smooth(seg(pt, 0, 1.2)))
	if pt >= stomp.stomp + 0.42 then self:go("crack") end
end

function HuntTimeline:_crackCam(p: number, t: number)
	local ss, egg = self.SS, self.egg
	local clamped = max(egg.H * 1.62, 8.5)
	self:frame(
		P(ss, clamped * lerp(0.62, 0.42, t), egg.H * lerp(0.34, 0.42, t), -clamped * lerp(0.86, 0.74, t)),
		P(ss, 0, egg.H * 0.52, 0),
		lerp(52, 46, t),
		lerp(-2, 3, t),
		16,
		p
	)
end
function HuntTimeline:_crack(p: number)
	local pt = self.pt
	local more = self.ctx.stomps > 1
	self:_stompPose(self.stomp, min(self.stomp.stomp + 0.42 + pt, 2.2))
	self:once("crackStart", true, function() self:cue("crackStart", { more = more }) end)

	local v = if more then 1.5 else 2.3
	if more or pt < v - 0.5 then
		self:_crackCam(p, smooth(pt / v))
	else
		self:_backCam(p)
	end
	self.crackU = seg(pt, 0, v)
	self:once("breath", pt > v - 0.5 and not more)
	if pt >= v then
		if more then
			self:cue("refuse")
			self:go("refuse")
		else
			self:_break()
		end
	end
end
function HuntTimeline:_refuse(p: number)
	local pt = self.pt

	if pt < 0.95 then
		self:_stompPose(self.stomp, lerp(1.6, 2.2, smooth(pt / 0.7)))
		self:_groundCam(p, 1 + 0.5 * (pt / 0.95))
	else
		if not self.s2 then
			self.s2 = currentA.compile(currentB.Stomp2(self.endZ))
			self.planted = nil
		end
		local v = pt - 0.95
		self:_stompPose(self.s2, v)
		self:once("raise", v > 0.3)
		self:once("stomp2", v >= self.s2.stomp, function()
			self:cue("stomp", { n = 2, at = self:_stompAt(), final = true })
			self:stop(0.16)
			self:kick(1.9, 0.6, -Vector3.yAxis)
		end)
		local t = smooth(seg(v, 0, 0.92))
		local ss, endZ = self.SS, self.endZ
		self:frame(
			P(ss, lerp(-6, -5.6, t), lerp(1.6, 0.8, t), endZ - lerp(7, 7.6, t)),
			P(ss, lerp(-0.8, -0.5, t), lerp(3.4, 4.3, t) - 1.4 * seg(v, 0.95, 1.15), endZ * lerp(0.5, 0.62, t)),
			lerp(51, 55, t),
			lerp(0, -5, t),
			18,
			p
		)
		if v >= self.s2.stomp + 0.4 then self:go("crack2") end
	end
end
function HuntTimeline:_crack2(p: number)
	local pt = self.pt
	self:_stompPose(self.s2, min(self.s2.stomp + 0.4 + pt, 1.6))

	self:once("crackStart2", true, function() self:cue("crackStart", { more = false, last = true }) end)
	if pt < 1.9000000000000001 then
		self:_crackCam(p, smooth(pt / 2.6))
	else
		self:_backCam(p)
	end
	self.crackU = seg(pt, 0, 2.6)
	self:once("breath", pt > 1.9000000000000001)
	if pt >= 2.6 then self:_break() end
end

function HuntTimeline:Step(amount: number)
	if self.hold > 0 then
		self.hold -= amount
		self.camOut = { self:camera(amount) }
		return
	end
	self.T += amount
	self.pt += amount
	local fn = self["_" .. self.phase]
	if fn then fn(self, amount) end
	self.camOut = { self:camera(amount) }
end

return HuntTimeline