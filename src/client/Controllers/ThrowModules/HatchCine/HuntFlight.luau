local Workspace = game:GetService("Workspace")
local newVector3, newCFrame = Vector3.new, CFrame.new

local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
local sin = math.sin
local cos = math.cos
local clamp = math.clamp
local max = math.max
local min = math.min
local rad = math.rad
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
local function outc(value: number): number
	return 1 - (1 - clamp(value, 0, 1)) ^ 3
end
local function inc(value: number)
	value = clamp(value, 0, 1)
	return value * value * value
end
local function lerp(a, b, t)
	return a + (b - a) * t
end
local HuntFlight = {}

local list = { 0.84, 0.82, 1.12 }

local function track(callback)
	local sum = 0
	local sums = { 0 }
	for i = 1, 48 do
		sum += callback((i - 0.5) / 48)
		sums[i + 1] = sum
	end

	for i = 1, 49 do
		sums[i] /= sum
	end
	return function(x: number)
		if x >= 1 then return 1 + (x - 1) * (sums[49] - sums[48]) * 48 end
		local v = max(0, x) * 48
		local rounded = math.floor(v)
		return lerp(sums[rounded + 1], sums[min(48, rounded + 1) + 1], v - rounded)
	end
end
local list2 = {
	track(function(x) return 1.1 - sin(math.pi * x) * 0.2 end),
	track(function(x) return 1.1 - sin(math.pi * x) * 0.2 end),

	track(function(x)
		if x < 0.36 then return 1.25 end
		if x < 0.48 then
			return lerp(1.25, 0.12, smooth((x - 0.36) / 0.12))
		elseif x < 0.7 then
			return 0.12
		end

		return lerp(0.12, 2.1, inc((x - 0.7) / 0.14))
	end),
}

function HuntFlight.Timeline(self, p, state)
	local flag = false
	local go = self.go
	local step = self.Step
	local arrive = self._arrive
	local leap = self._leap
	local relay = self._relay

	local entry = state.Celestial[#state.Celestial]
	local v = {
		W = { -6, 0, 0 }, N = { 46, 0, 0 }, RS = { -30, 0, 16 }, RE = { 12, 0, 0 }, LS = { -26, 0, -16 },
		LE = { 16, 0, 0 },
		RH = { -8, 0, 3 }, RK = { -10, 0, 0 }, RA = { -46, 0, 0 }, LH = { 4, 0, -3 }, LK = { -20, 0, 0 },
		LA = { -46, 0, 0 },
	}
	local function with(items)
		local clone = table.clone(v)
		for k, item in pairs(items) do
			clone[k] = item
		end
		return clone
	end
	local v2

	if entry then
		v2 = table.clone(entry)
		v2.t = 0
		v2.e = nil
		if v2 then
			flag = true
		end
	end

	if not flag then
		v2 = with({ t = 0, root = { 0, 23.6, 0, 0, 14, 0 } })
	end

	local pulled = {
		len = 60, v2,
		with({
			t = 0.17, e = "soft", root = { 0, 23.1, 0, -8, 30, 0 }, W = { 30, 0, 0 }, N = { 20, 0, 0 },
			RS = { 66, 0, 74 }, RE = { 40, 0, 0 }, LS = { 60, 0, -78 }, LE = { 36, 0, 0 },
			RH = { 36, 0, 8 }, RK = { -58, 0, 0 }, LH = { 14, 0, -8 }, LK = { -74, 0, 0 },
		}),
		with({ t = 0.4, root = { 0, 23.6, 0, 40, 10, 0 } }), with({ t = 0.95, root = { 0, 23.6, 0, 190, 8, 0 } }), with({
			t = 2,
			root = { 0, 23.6, 0, 420, 8, 0 },
		}),
	}

	state.Pulled = pulled

	function self:go(kind: string)
		if self.ctx.tier == 3 and kind == "relay" then kind = "enter" end
		go(self, kind)
	end
	function self:Step(dt: number)
		if self.hold <= 0 then self.iris = nil end
		step(self, dt)
	end
	function self:holeAt()
		return self.ctx.S0 * Vector3.new(0, 190, 30)
	end

	local function fix(object, p, p2, p3, p4)
		object.cut = true
		object:frame(p, p2, p3, p4, 0, 0)
	end

	local function fall(object, at: Vector3, r: number, p: number, col: Color3)
		object.iris = { kind = "in", at = at, r = r, u = p, col = col }
	end
	local function born(object, at: Vector3, p: number, col: Color3)
		if p < 1 then object.iris = { kind = "out", at = at, u = p, col = col } end
	end

	function self:_enter(_: number)
		local a = self.A
		local s0 = self.ctx.S0
		local pt = self.pt
		local at = self:holeAt()
		local sample = p.sample(state.Pulled, pt)
		local product = s0 * Vector3.new(0, 26.6, 0)
		local direction = (at - product).Unit
		local distance = (at - product).Magnitude
		self.ax = direction
		local sum = distance * seg(pt, 0.12, 0.8) ^ 2.3 + max(0, pt - 0.8) * 430
		local product2 = direction * sum
		p.pose(a, s0 + product2, sample, { free = true })
		local position = a.cf.UpperTorso.Position

		self.out.shaft, self.out.free = CFrame.lookAt(at + direction * 34, at + direction * 60, Vector3.zAxis), true
		self.stage = CFrame.lookAt(position, position + direction, Vector3.zAxis) * newCFrame(-0.8, -3.2, -0.5)
		self:once("suck", pt >= 0.12, function()
			self:cue("suck", { at = position, dir = direction })
			self:kick(1.2, 0.5, direction)
		end)
		self:once("swallow", pt >= 0.8, function()
			self:cue("swallow", { at = at, dir = direction })
		end)
		local alpha = smooth(seg(pt, 0.1, 0.52))
		local v = (distance - 6) * seg(pt, 0.2, 0.94) ^ 2.9 - 11
		local product3 = s0 * newVector3(4.6, state.Celestial.up - 2.2, -7.2)
		local product4 = s0.RightVector * 2.6 * (1 - seg(pt, 0.4, 0.8))
		fix(
			self,
			product3:Lerp(product + direction * v + product4, alpha),
			(position + Vector3.yAxis * lerp(46, 6, alpha)):Lerp(at, smooth(seg(pt, 0.12, 0.6))),
			lerp(60, 86, inc(seg(pt, 0.2, 0.94))),
			-4 + 74 * inc(seg(pt, 0.25, 0.94))
		)
		fall(self, at, 46, seg(pt, 0.8, 0.94), self.ctx.worlds[1].color)
		if pt >= 0.94 then self:go("void") end
	end

	function self:_void(_: number)
		local a, pt = self.A, self.pt
		local ax = self.ax or Vector3.yAxis
		local at = self:holeAt() + ax * 30
		local worlds = self.ctx.worlds
		self:once("voidIn", true, function()
			self:cue("voidIn", { at = at, dir = ax, len = 204, worlds = worlds })
		end)
		local v = 340 * pt
		local sample = p.sample(state.Pulled, 0.95 + pt)
		local cframe = newCFrame(at + ax * v) * self.ctx.S0.Rotation * newCFrame(0, -26.6, 0)
		p.pose(a, cframe, sample, { free = true })
		local position = a.cf.UpperTorso.Position
		self.stage = CFrame.lookAt(position, position + ax, Vector3.zAxis) * newCFrame(-0.8, -3.2, -0.5)
		local rightVector = self.ctx.S0.RightVector
		local cross = rightVector:Cross(ax)
		local unit = cross.Unit
		self.out.shaft, self.out.free = CFrame.lookAt(
			position + ax * 13 + rightVector * 1.6,
			position + ax * 40 + rightVector * 1.2,
			unit
		) * CFrame.Angles(0, 0, self.T * 11), true
		local v3 = pt / 0.6
		local difference = lerp(16, 8.4, outc(v3)) - 9 * inc(seg(v3, 0.72, 1))
		local angle = lerp(-0.7, 0.9, v3)
		fix(
			self,
			position - ax * difference + (rightVector * cos(angle) + unit * sin(angle)) * lerp(4.6, 2.2, v3),
			position + ax * lerp(9, 24, v3),
			lerp(84, 66, smooth(v3)) + 20 * inc(seg(v3, 0.75, 1)),
			70 - 150 * v3
		)
		if v3 < 0.3 then
			self.iris = { kind = "out", at = position, u = 0.35 + v3 * 2.2, col = worlds[1].color, soft = true }
		elseif v3 > 0.74 then
			self.iris = { kind = "light", at = position + ax * 60, u = seg(v3, 0.74, 0.98), col = worlds[1].color }
		else
			self.iris = nil
		end
		if pt >= 0.6 then self:go("comet") end
	end

	function self:_comet(_: number)
		local a, worlds = self.A, self.ctx.worlds
		local pt = self.pt
		local i = 1
		while i < 3 and pt >= list[i] do
			pt -= list[i]
			i += 1
		end
		local world = worlds[i]
		local value = pt / list[i]
		if self.cometK ~= i then
			self.cometK = i
			self:cue("world", { k = i, world = world, comet = true })
			self:kick(0.8, 0.4, -Vector3.zAxis)
		end
		local color = if i < 3 then worlds[i + 1].color else self.ctx.dest.color
		local slope = world.slope or 0

		local at = world.cf * newVector3(0, 21 + slope * 120, -120)
		local item = list2[i]
		local sign = if i == 2 then -1 else 1

		local v = if i == 3 then 0.8 else 0.64
		local function line(value: number)
			local sum = -85
				+ 205 * item(value)
				+ 30 * inc(seg(value, v, 0.92)) * (if value > 0.92 then (value - 0.92) * 6 + 1 else 1)
			local value2 = clamp(value, 0, 0.92) / 0.92
			local x = sign * (i == 3 and 5 or 9) * sin(math.pi * value2) * (1 - value2 * 0.3)
			local difference = lerp(if i == 1 then 30 else 24, 21, smooth(value2))
				- (i == 1 and 9 or i == 2 and 12 or 6) * sin(math.pi * value2) ^ 1.4
			return world.cf * newVector3(x, difference + slope * sum, -sum)
		end
		local at2 = line(value)
		local line2 = line(value + 0.03)
		local line3 = line(value + 0.06)
		local difference, difference2 = line2 - at2, line3 - line2
		local unit = if difference.Magnitude > 0.001 then difference.Unit else -Vector3.zAxis
		local unit2 = if difference2.Magnitude > 0.001 then difference2.Unit else unit
		local cframe = CFrame.lookAt(at2, at2 + unit) * newCFrame(0, -3, 0)
		self.stage = cframe
		local sample = p.sample(state.Arrow, 0)
		sample.root[6] = clamp(-unit:Cross(unit2).Y * 900, -48, 48)
			+ sin(self.T * 5) * 5
			+ (if i == 2 then sign * 360 * smoother(seg(value, 0.12, 0.5)) else 0)

		local t
		if i == 3 then
			t = smooth(seg(value, 0.34, 0.5)) * (1 - 0.4 * smooth(seg(value, 0.74, 0.86)))
		else
			t = 0
		end
		if t > 0 then
			sample.RS = { lerp(sample.RS[1], 168, t), 0, lerp(sample.RS[3], 10, t) }
			sample.RE = { lerp(sample.RE[1], 6, t), 0, 0 }
			sample.W = { sample.W[1], -16 * t, 0 }
		end
		p.pose(a, cframe, sample, { free = true })

		local v3 = if i == 3 then 0.7 else 0.3

		local v4
		if i == 1 then
			v4 = lerp(18, 92, inc(seg(value, 0.05, 0.36)))
		elseif i == 2 then
			v4 = lerp(12, 92, inc(seg(value, 0.05, 0.36)))
		else
			v4 = lerp(12, 5.6, smooth(seg(value, 0.1, 0.44)))
				+ sin(self.T * 9) * 0.25
				+ 46 * inc(seg(value, 0.68, 0.84))
		end
		local sum = at2 + unit * v4 + cframe.RightVector * lerp(0.9, 0.2, seg(v4, 5, 60)) + cframe.UpVector * 0.5
		local position

		if (at - sum):Dot(unit) < 0 or (sum - at).Magnitude < 9 or self.gone == i then
			self.gone = i
			position = at + unit * 12
		else
			position = sum:Lerp(at, 0.75 * seg(v4, 14, 80))
		end
		self.out.shaft, self.out.free = CFrame.lookAt(position, position + unit) * CFrame.Angles(0, 0, self.T * 11), true
		if i == 3 then
			self:once("stretch", value > 0.4)
			self:once("tear", value > v3)
		end
		self:once(
			"rift" .. i,
			value > v3,
			function()
				self:cue("rift", { k = i, at = at, r = 16, col = color, dir = -Vector3.zAxis, fast = i == 3 })
			end
		)
		self:once("cross" .. i, value > 0.12, function()
			self:cue("cross", { k = i, world = world, at = at2 })
		end)
		local result = seg(value, 0, 0.8)
		local t2 = sin(math.pi * result) ^ 1.2
		local line4 = line(min(value, 0.92))

		local v5 = -85 + 208 * item(value)
		local vector = world.cf
			* newVector3(
				world.cf:PointToObjectSpace(line4).X * (1 - seg(value, 0.72, 0.95)),
				world.cf:PointToObjectSpace(line4).Y - slope * -world.cf:PointToObjectSpace(line4).Z + slope * v5,
				-v5
			)

		local angle = rad(if i == 1 then 34 elseif i == 2 then -82 else 30) * t2
		local v6 = (i == 1 and 15 or i == 2 and 1.5 or -1.6) * t2 + 9.6
		local y = (i == 1 and 10 or i == 2 and -1.4 or -0.4) * t2 + 2.6
		local sum2 = vector + newVector3(sin(angle) * v6, y, cos(angle) * v6)
		local lerped = (at2 + unit * lerp(12, 3, t2)):Lerp(at, smooth(seg(value, 0.66, 0.9)))
		fix(
			self,
			sum2,
			lerped,
			lerp(74, if i == 1 then 58 else 62, smooth(seg(value, 0, 0.4))) + 22 * inc(seg(value, 0.7, 1)),
			sign * (lerp(-16, 0, outc(seg(value, 0, 0.3))) + t2 * 7 + 34 * inc(seg(value, 0.76, 1)))
		)
		if value < 0.3 then
			if i == 1 then
				self.iris = { kind = "lightOut", at = at2, u = value / 0.3, col = world.color }
			else
				born(self, at2, value / 0.3, world.color)
			end
		elseif value > 0.8 then
			fall(self, at, 16, seg(value, 0.9, 1), color)
		end

		if i == 3 and value >= 1 then self:_startArrive() end
	end

	function self:_arrive(p: number)
		arrive(self, p)
		local pt = self.pt
		if self.phase ~= "arrive" or not self.ctx.tier then return end
		local cf = self.ctx.dest.cf
		local h = self.H
		local a = self.A
		local vector3 = newVector3(h[1] + 7.6, h[2] - 7.4, h[3] - 9.4)
		local vector3_2 = newVector3(h[1] - 0.2, h[2] + 3.3, h[3])
		local product = cf * newVector3(h[1], h[2] + 3.2, h[3])
		local direction = (product - cf * vector3).Unit
		local grab = self.catch.grab
		if pt < grab then
			local v = (1 - seg(pt, 0.1, grab)) ^ 2.1
			local v3 = (1 - seg(pt, 0.06, grab - 0.04)) ^ 2.1
			local product2 = direction * (70 * v)
			for k, v4 in pairs(a.cf) do
				a.cf[k] = v4 + product2
			end

			local ratio = pt / grab
			self.out.shaft = self.out.shaft
				- cf:VectorToWorldSpace(Vector3.new(0.3, -26, 3) * (1 - ratio) ^ 2)
				+ direction * (70 * v3 - sin(math.pi * seg(pt, 0.1, grab)) * 5)
		end
		if pt < 0.74 then
			local t = smooth(seg(pt, 0, 1.3))

			local difference = lerp(6, -2, t) - 22 * (1 - outc(seg(pt, 0.14, 0.6)))
			self.cut = true
			self:frame(
				cf * newVector3(vector3.X - 0.8 * t, vector3.Y + 0.5 * t, vector3.Z + 0.9 * t),
				cf
					* newVector3(
						vector3_2.X,
						vector3_2.Y - 6.5 * (1 - outc(seg(pt, 0.08, 0.7))) * seg(pt, 0.5, 0.74),
						vector3_2.Z
					),
				lerp(56, 44, smooth(seg(pt, 0, 0.9))) + 14 * (1 - outc(seg(pt, 0.14, 0.55))),
				difference,
				20,
				0
			)
		end
		born(self, product + direction * 40, seg(pt, 0.14, 0.46), self.ctx.dest.color)
	end

	function self:_leap(y: number)
		leap(self, y)
		local len = state.Leap.len
		if self.phase == "leap" and self.ctx.tier == 2 and self.pt > len - 0.2 then
			local at = self.ctx.S0 * newVector3(0, state.Leap.up - 5.5, -46)
			self:once("riftLeap", true, function() self:cue("riftWipe", { at = at }) end)
			self.iris = {
				kind = "wipe",
				at = at,
				u = seg(self.pt, len - 0.2, len - 0.015),
				col = self.ctx.worlds[1].color,
			}
		end
	end
	function self._relay(object, p: number)
		local k = object.k
		local len = self.RELAY[object.slots and object.slots[k] or k].len

		if object.ctx.tier == 2 and object.pt > len - 0.2 then
			object.zoff += 190 * inc(seg(object.pt, len - 0.2, len)) * p
		end
		relay(object, p)
		if object.ctx.tier ~= 2 or object.phase ~= "relay" or object.k ~= k then return end
		local worlds = object.ctx.worlds
		local position = object.A.cf.UpperTorso.Position
		if object.pt < 0.3 then
			born(object, position, object.pt / 0.3, worlds[k].color)
			return
		end
		if object.pt > len - 0.2 then
			object:once(
				"riftOut",
				true,
				function() object:cue("riftWipe", { at = position + object.stage.LookVector * 12 }) end
			)
			object.iris = {
				kind = "wipe",
				at = position + object.stage.LookVector * 7,
				u = seg(object.pt, len - 0.2, len - 0.015),
				col = if worlds[k + 1] then worlds[k + 1].color else object.ctx.dest.color,
			}
		end
	end
end

local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end
local class = {}
class.__index = class
function class.new(gui, data)
	local self = setmetatable({ spin = 0 }, class)
	local root = new("Frame", {
		Name = "Rift",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = -20,
		Visible = false,
		ClipsDescendants = true,
	}, gui)
	local function round(name, zIndex)
		local frame = new("Frame", {
			Name = name,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = zIndex,
		}, root)
		new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame)
		return frame
	end
	self.root = root
	self.disc = round("Disc", 1)
	self.wall = round("Wall", 1)
	self.wallS = new("UIStroke", { Color = black, Thickness = 10, Transparency = 1 }, self.wall)
	self.swirl = new("ImageLabel", {
		Name = "Matter",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Image = data.T.ring,
		ImageTransparency = 1,
		ZIndex = 2,
	}, root)
	self.rim = round("Rim", 3)
	self.rimS = new("UIStroke", { Color = white, Thickness = 6, Transparency = 1 }, self.rim)
	self.rim2 = round("Rim2", 2)
	self.rim2S = new("UIStroke", { Color = white, Thickness = 26, Transparency = 1 }, self.rim2)
	self.full = new("Frame", {
		Name = "Full",
		BackgroundColor3 = black,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 4,
	}, root)
	return self
end

local function onGlass(list, at: Vector3, viewportSize: Vector2): (Vector2, number)
	local position, target, degrees, item = list[1], list[2], list[3], list[4]
	local cframe = CFrame.lookAt(position, target) * CFrame.Angles(0, 0, rad(item or 0))
	local localPoint = cframe:PointToObjectSpace(at)
	local clamped = max(0.5, -localPoint.Z)
	local ratio = viewportSize.Y / 2 / math.tan(rad(degrees) / 2)
	return
		Vector2.new(
			viewportSize.X / 2 + clamp(localPoint.X / clamped * ratio, -viewportSize.X * 0.6, viewportSize.X * 0.6),
			viewportSize.Y / 2 - clamp(localPoint.Y / clamped * ratio, -viewportSize.Y * 0.6, viewportSize.Y * 0.6)
		),
		ratio / clamped
end
function class:step(dt: number, data, list)
	if not data or not list then
		if self.root.Visible then self.root.Visible = false end
		return
	end
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	self.root.Visible = true
	local vector, v = onGlass(list, data.at, viewportSize)

	local v2 = 0
	for _, v3 in ipairs({ Vector2.zero, Vector2.new(viewportSize.X, 0), Vector2.new(0, viewportSize.Y), viewportSize }) do
		v2 = max(v2, (v3 - vector).Magnitude)
	end
	v2 += 30
	local u = clamp(data.u or 0, 0, 1)
	local kind = data.kind
	local v3
	local remaining, backgroundTransparency, transparency, v4 = 0, 1, 1, 0
	local backgroundColor = black
	if kind == "in" then
		local clamped = max(data.r * v, 0)
		backgroundTransparency = if clamped > viewportSize.Y * 0.3 or u > 0 then 0 else 1
		v3 = lerp(clamped, max(clamped, v2), inc(u))
		v4 = if backgroundTransparency == 0 then 0.9 else 0
	elseif kind == "wipe" then
		v3 = lerp(viewportSize.Y * 0.02, v2, u ^ 2.1)
		backgroundTransparency = 0
		v4 = 1
	elseif kind == "light" then
		v3 = lerp(viewportSize.Y * 0.03, v2, u ^ 2.4)
		backgroundTransparency = 0
		backgroundColor = data.col:Lerp(white, 0.8)
		v4 = 1
	elseif kind == "lightOut" then
		backgroundTransparency = 1
		remaining = 1 - smooth(u)
		backgroundColor = data.col:Lerp(white, 0.8)
		v3 = v2
	else
		v3 = lerp(viewportSize.Y * 0.05, v2, if data.soft then u else u ^ 1.6)
		transparency = 0
		v4 = 1 - seg(u, 0.7, 1)
	end
	local udim = UDim2.fromOffset(vector.X, vector.Y)
	local udim_2 = UDim2.fromOffset(v3 * 2, v3 * 2)
	local disc, disc2, disc3, disc4 = self.disc, self.disc, self.disc, self.disc
	disc.Position = udim
	disc2.Size = udim_2
	disc3.BackgroundTransparency = backgroundTransparency
	disc4.BackgroundColor3 = backgroundColor
	self.wallS.Transparency = transparency
	if transparency < 1 then
		local wall = self.wall
		local wall2 = self.wall
		local wallS = self.wallS
		local magnitude = math.ceil(viewportSize.Magnitude)
		wall.Position = udim
		wall2.Size = udim_2
		wallS.Thickness = magnitude
	end
	local full, full2 = self.full, self.full
	full.BackgroundTransparency = 1 - remaining
	full2.BackgroundColor3 = backgroundColor
	local v5 = viewportSize.Y / 720
	self.rimS.Transparency, self.rimS.Thickness, self.rimS.Color = 1 - v4, max(2, (u * 5 + 3) * v5), data.col:Lerp(white, 0.72)
	self.rim2S.Transparency, self.rim2S.Thickness, self.rim2S.Color = 1 - v4 * 0.45, (u * 34 + 16) * v5, data.col
	local rim, rim2, rim2_2, rim2_3 = self.rim, self.rim, self.rim2, self.rim2
	rim.Position = udim
	rim2.Size = udim_2
	rim2_2.Position = udim
	rim2_3.Size = udim_2
	self.spin += dt * 260
	local swirl = self.swirl
	local swirl2 = self.swirl
	local udim_3 = UDim2.fromOffset(v3 * 2.5, v3 * 2.5)
	swirl.Position = udim
	swirl2.Size = udim_3
	self.swirl.ImageTransparency, self.swirl.ImageColor3, self.swirl.Rotation = 1 - v4 * 0.7, data.col:Lerp(white, 0.3), self.spin
end

function HuntFlight.Fx(self, data)
	local step = self.step
	local destroy = self.destroy
	local arrive = self.arrive
	local world = self.world
	local random = Random.new()
	function self.suck(object, p)
		object.wakeOn = false
		object.cometOn = true
		for _, v in ipairs(object.comet.t) do
			v.t:Clear()
			v.t.Attachment0.Position = newVector3(0, v.w * 0.16, 0)
			v.t.Attachment1.Position = -v.t.Attachment0.Position
			v.t.Color = ColorSequence.new(object.col)
		end
		object:aura(1.6, 1.4)
		data.Burst(object.folder, self.across(p.at - Vector3.new(0, 3, 0), p.dir), {
			{ "streak", 26, { s = 2, spread = Vector2.new(12, 12), sp = 1.8 } },
			{
				"wisp",
				8,
				{ s = 0.7, sp = 2.4, spread = Vector2.new(40, 40), set = { EmissionDirection = Enum.NormalId.Bottom } },
			},
		}, { c = object.col })
		data.Shock(object.folder, self.across(p.at - Vector3.new(0, 3, 0), p.dir), {
			r0 = 2,
			r = 15,
			dur = 0.45,
			c = object.col:Lerp(white, 0.4),
			a = 0.8,
			b = 2.4,
		})

		local target = object.show.tl:holeAt()
		for _ = 1, if object.high then 14 else 7 do
			local angle = random:NextNumber(0, 2 * math.pi)
			local number = random:NextNumber(9, 40)
			local position = p.at + newVector3(cos(angle) * number, random:NextNumber(-16, 30), sin(angle) * number)
			local instance = data.Host(
				object.folder,
				newCFrame(position),
				(newVector3(0.16, 0.16, random:NextNumber(7, 20)))
			)
			instance.Transparency, instance.Material, instance.Color = 0.25, Enum.Material.Neon, object.col:Lerp(white, random:NextNumber(0.2, 0.8))
			data.Run(random:NextNumber(0.5, 0.8), function(x)
				local position2 = position:Lerp(target, x ^ 2.6)
				instance.CFrame = CFrame.lookAt(position2, target)
				instance.Transparency = 1 - min(1, x * 6) * 0.75
			end, function() instance:Destroy() end)
		end
		object:grade(white:Lerp(object.col, 0.2), -0.1, 0.2, -0.05, 6)
	end
	function self.swallow(object, p)
		object.cometOn = false
		data.Shock(object.folder, self.across(p.at - p.dir * 2, -p.dir), {
			r0 = 6,
			r = 80,
			dur = 0.5,
			c = object.col:Lerp(white, 0.5),
			a = 0.9,
			b = 3,
		})
		object:aura(0)
	end

	function self.voidIn(object, data2)
		object:voidOut()
		if object.ecl then
			object.ecl.p:Destroy()
			object.ecl = nil
		end
		local cframe = CFrame.lookAt(data2.at, data2.at + data2.dir, Vector3.zAxis)
		local gulf = { parts = {}, flats = {}, cf = cframe, len = data2.len }
		local void = data.Host(object.folder, cframe, Vector3.new(1900, 1900, 1))
		local neon = Enum.Material.Neon
		void.Transparency = 0
		void.Material = neon
		void.Color = black
		void.Name = "Void"
		gulf.back = void
		local vivids = {}
		for _, world in ipairs(data2.worlds) do
			table.insert(vivids, data.Vivid(world.color, 0.6))
		end
		table.insert(vivids, data.Vivid(object.ctx.dest.color, 0.6))
		for _ = 1, if object.high then 44 else 22 do
			local rz = random:NextNumber(0, 2 * math.pi)
			local x = random:NextNumber(7, 40)
			local number = random:NextNumber(-10, data2.len + 150)
			local vivid = vivids[clamp(math.ceil(number / (data2.len + 150) * #vivids), 1, #vivids)]
			local v = 0.05 + x * 0.008
			local part = data.Host(
				object.folder,
				cframe * CFrame.Angles(0, 0, rz) * newCFrame(x, 0, -number),
				(newVector3(v, v, random:NextNumber(14, 44)))
			)
			part.Transparency, part.Material, part.Color = 0, Enum.Material.Neon, vivid:Lerp(white, random:NextNumber(0, 0.7))
			table.insert(gulf.parts, part)
		end
		for i = 1, 6 do
			local v = 26 + i * (data2.len + 60) / 6.6
			local flat = data.Flat(object.folder, {
				cf = self.across(cframe * newVector3(0, 0, -v), -data2.dir),
				tex = if i % 2 == 0 then data.T.ring else data.T.swirl,
				c = vivids[(i - 1) % #vivids + 1]:Lerp(white, 0.15),
				size = i * 5 + 58,
				a = 0.85,
				b = 2.2,
				spin = i,
			})
			table.insert(gulf.flats, flat)
		end
		gulf.sun = data.Flat(object.folder, {
			cf = cframe,
			tex = data.T.glow,
			c = vivids[1]:Lerp(white, 0.55),
			size = 6,
			a = 1,
			b = 3,
		})
		object.gulf = gulf
		object.cometOn = true
		for _, v in ipairs(object.comet.t) do
			v.t:Clear()
		end
		object:aura(1.5, 1)
		object:grade(white, 0.1, 0.1, 0, 30)
	end
	function self:voidOut()
		local gulf = self.gulf
		if not gulf then return end
		self.gulf = nil
		gulf.back:Destroy()
		gulf.sun:Destroy()
		for _, part in ipairs(gulf.parts) do
			part:Destroy()
		end
		for _, flat in ipairs(gulf.flats) do
			flat:Destroy()
		end
	end

	function self.rift(object, data2)
		object.riftOn = true
		object:eclipse(data2.at, Workspace.CurrentCamera.CFrame.Position, data2.r, data.Vivid(data2.col, 0.55), 0)
		object.ecl.t = 0
		object.ecl.k = if data2.fast then 3.4 else 1.7
		object.riftOn = nil
		local across = self.across(data2.at, -data2.dir)
		data.Burst(object.folder, across, {
			{ "flash", 1, { s = if data2.fast then 1.1 else 2 } },
			{ "spike", 1, { s = if data2.fast then 1.7 else 3.4 } },
			{ "streak", 24, { s = 2.6, spread = Vector2.new(60, 60), sp = 1.5 } },
		}, { c = data2.col })
		data.Shock(object.folder, across, {
			r0 = 3,
			r = 54,
			dur = 0.6,
			c = data2.col:Lerp(white, 0.35),
			a = 0.85,
			b = 2.4,
		})
		object:pop(0.06)
	end
	function self.riftWipe(data2, p)
		data.Shock(
			data2.folder,
			self.across(p.at, data2.show.tl.stage and data2.show.tl.stage.LookVector or -Vector3.zAxis),
			{ r0 = 2, r = 18, dur = 0.3, c = data2.col:Lerp(white, 0.4), a = 0.8, b = 2.4 }
		)
	end
	function self:world(world2)
		self:voidOut()
		world(self, world2)
	end
	function self:arrive(p)
		self:voidOut()

		if self.mode ~= "hole" and self.hole then
			self.hole:Destroy()
			self.hole = nil
		end
		if self.ecl then
			self.ecl.p:Destroy()
			self.ecl = nil
		end
		arrive(self, p)
		if self.ecl then self.ecl.t = 0.7 end
	end
	function self.step(object, dt: number)
		if object.ecl and object.ecl.k then object.ecl.t += dt * (object.ecl.k - 1) end

		if object.ecl and object.show.tl.phase == "enter" then
			object.ecl.amt = lerp(1, 0.32, smooth(seg(object.show.tl.pt, 0.3, 0.72)))
		end
		step(object, dt)
		local tl = object.show.tl
		local gulf = object.gulf
		if gulf then
			if tl.phase ~= "void" then
				object:voidOut()
			elseif tl.camOut then
				local target, entry = tl.camOut[1], tl.camOut[2]
				local direction = (entry - target).Unit
				gulf.back.CFrame = CFrame.lookAt(target + direction * 270, target)
				gulf.sun:Set({
					cf = self.across(target + gulf.cf.LookVector * 230, -gulf.cf.LookVector),
					size = 8 + 150 * inc(tl.pt / 0.6),
				})
				for i, flat in ipairs(gulf.flats) do
					flat:Set({ spin = flat.spin + dt * (i % 2 == 0 and 2.4 or -3) })
				end
			end
		end
		if object.cometOn and tl.phase ~= "comet" and tl.phase ~= "enter" and tl.phase ~= "void" then
			object.cometOn = false
			for _, v in ipairs(object.comet.t) do
				v.t.Enabled = false
			end
		end
		if tl.iris or object.irisO then
			object.irisO = object.irisO or class.new(object.ctx.gui, data)
			object.irisO:step(dt, tl.iris, tl.camOut)
		end
	end
	function self:destroy()
		self:voidOut()
		if self.irisO then
			self.irisO.root:Destroy()
			self.irisO = nil
		end
		destroy(self)
	end
end

function HuntFlight.Sound(self)
	function self.suck(object)
		object:off("hole", 0.5)
		object:play("dive", 0.8, 0.82)
		object:play("riftOpen", 0.5, 0.75)
		object:play("wind", 0.4, 1.2, { cut = 1.4 })
	end
	function self.swallow(object)
		object:play("riftExit", 0.55, 0.7)
	end
	function self.voidIn(object)
		object:play("warp", 0.6, 0.72, { cut = 1.1 })
	end
	function self.rift(object, p)
		object:play("riftOpen", 0.42 + 0.06 * p.k, 1.02 + 0.07 * p.k)
	end
	function self.riftWipe(object)
		object:play("riftOpen", 0.32, 1.2)
	end
end
return HuntFlight