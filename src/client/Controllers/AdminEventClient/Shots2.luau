local Workspace = game:GetService("Workspace")
local Shots2 = {}
Shots2.__index = Shots2

local rad, deg, tan, atan = math.rad, math.deg, math.tan, math.atan
local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local function smoother(p)
	p = clamp01(p)
	return p * p * p * (p * (p * 6 - 15) + 10)
end
local function lerp(a, b, t)
	return a + (b - a) * t
end
local function bump(p, p2): number
	return if p <= 0 or p >= p2 then 0 else math.sin(math.pi * p / p2) ^ 2
end

function Shots2.new(ctx)
	local self = setmetatable({ ctx = ctx }, Shots2)
	self.list = self:_build()
	return self
end

function Shots2:camFov(degrees: number): number
	return deg((atan(tan(rad(degrees) / 2) / self.ctx.visFrac()))) * 2
end
function Shots2:hFov(degrees: number): number
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	return deg((atan(tan(rad((self:camFov(degrees))) / 2) * viewportSize.X / math.max(viewportSize.Y, 1)))) * 2
end
local function W(object, x, y, z): Vector3
	return object.ctx.S:PointToWorldSpace(Vector3.new(x, y, z))
end

local function frameOf(object, key: number, p: number)
	local spear = object.ctx.spears[key]
	local sample, vector = spear.sample(p)
	local cross = vector:Cross(Vector3.yAxis)
	local unit = if cross.Magnitude > 0.001 then cross.Unit else Vector3.xAxis
	local unit2 = unit:Cross(vector).Unit
	return sample - vector * (spear.len * 0.5), vector, unit, unit2
end

local function centroid(object, p: number)
	local sum, sum2 = Vector3.zero, Vector3.zero
	for i = 1, #object.ctx.spears do
		local v, vector = frameOf(object, i, p)
		sum += v
		sum2 += vector
	end
	local len = #object.ctx.spears
	local unit = if sum2.Magnitude > 0.001 then sum2.Unit else Vector3.new(0, 0, -1)
	local unit2 = unit:Cross(Vector3.yAxis).Unit
	return sum / len, unit, unit2, unit2:Cross(unit).Unit
end

function Shots2:_build()
	local ctx = self.ctx
	local tl2 = ctx.tl2
	local r = tl2.R
	local list = {}
	local function add(name, t0, t1, trans, fn)
		table.insert(list, { name = name, t0 = t0, t1 = t1, trans = trans, fn = fn })
	end
	local form = ctx.form
	local ownerX, ownerZ = ctx.ownerX, ctx.ownerZ
	local xMin = form.xMin
	local max = math.max(form.xMax, ownerX + 1.4)
	local midpoint = (xMin + max) / 2
	local chestY = ctx.chestY

	add("P2_A1", tl2.Start, tl2.Signal, 0, function(_, p)
		local x = lerp(xMin - 1.5, ownerX - 3, smoother(p))
		return W(self, x, chestY + 0.5, -8.6), W(self, x + 3.2, chestY - 0.1, 0), 40
	end)

	add("P2_A2", tl2.Signal, tl2.Stance - 0.1, 0, function(_, p)
		local t = smoother(p)
		local result = W(self, ownerX + lerp(2.9, 2.4, t), lerp(1, 0.85, t), ownerZ - lerp(6.6, 5.8, t))
		local result2 = W(self, ownerX - 0.3, ctx.ownerHeight * lerp(0.82, 0.9, smoother(p * 1.4)), ownerZ)
		return result, result2, 46
	end)

	add("P2_A3", tl2.Stance - 0.1, tl2.Charge, 0, function(_, p)
		local clamped = math.max(7, (max - xMin + 6) / 2 / tan(rad((self:hFov(48))) / 2) * 0.85)
		local result = W(self, midpoint, 1.5 + 0.2 * p, -clamped + 0.6 * smooth(p))
		return result, W(self, midpoint, 3.2, 0), 48
	end)

	local v = max - xMin + 5
	local function group(p, _)
		local clamped = math.max(10, v / 2 / tan(rad((self:hFov(46))) / 2) * 1.3)
		local ratio = (p - tl2.Charge) / (r + 0.6 - tl2.Charge)
		local t = smooth(ratio)
		local product = clamped * lerp(1.06, 0.97, t)
		local result = W(
			self,
			midpoint + 0.5877852522924731 * product,
			lerp(1.35, 1.15, t),
			-0.8090169943749475 * product
		)
		return result, W(self, midpoint + v * 0.16, 3.1, 0.4), 46
	end
	add("P2_B", tl2.Charge, r + 0.62, 0, group)

	add("P2_D0", r + 0.62, r + 1.35, 0.5, function(p, p2)
		local angle = rad(lerp(24, 31, smooth(p2)))
		local result = W(self, midpoint, 0.9, -24)
		local sum = result + ctx.S:VectorToWorldSpace(Vector3.new(0, math.sin(angle), -math.cos(angle))) * 100
		local centroid2 = centroid(self, p)
		local sum2 = result + (centroid2 - result).Unit * 100
		return result, sum:Lerp(sum2, 0.65), lerp(50, 40, smooth(p2))
	end)

	local focal, neighbour = ctx.focal, ctx.neighbour
	local v2 = ctx.spears[focal].len / 13
	add("P2_D1", r + 1.35, r + 2.9, 0, function(p, p2)
		local v, vector, unit, unit2 = frameOf(self, focal, p)
		local t = smoother(p2)
		local product = (unit * lerp(6.2, 5, t) + unit2 * lerp(1.3, 0.5, t) + vector * lerp(-4.5, 4.8, t)) * v2
		return v + product, v + vector * (lerp(2.5, -0.5, t) * v2), 40
	end)

	local function under(p, p2)
		local alpha = smoother(p2)
		local v, vector, unit, unit2 = frameOf(self, focal, p)
		local v3, vector_2, unit3, unit4 = frameOf(self, neighbour, p)
		local lerped = v:Lerp(v3, alpha)
		local lerpedVector = vector:Lerp(vector_2, alpha)
		local lerpedVectorUnit = lerpedVector.Unit
		local lerpedUnit = unit:Lerp(unit3, alpha)
		local unit5 = lerpedUnit.Unit
		local unitLerpedUnit = unit2:Lerp(unit4, alpha)
		local unit6 = unitLerpedUnit.Unit
		return
			lerped + (unit5 * 2.2 + unit6 * -4.8 + lerpedVectorUnit * -1.5) * v2,
			lerped + (lerpedVectorUnit * 3 + unit6 * 0.6) * v2,
			42
	end
	add("P2_D2", r + 2.9, r + 4.2, 1.1, under)

	add("P2_D3", r + 4.2, r + 5.4, 1.2, function(p, p2)
		local v, unit, unit2, unit3 = centroid(self, p)
		local t = smooth(p2)
		return
			v + unit2 * lerp(10, 14, t) + unit3 * lerp(30, 36, t) + unit * lerp(-52, -60, t),
			v + unit * 70 - unit3 * 4,
			44
	end)

	add("P2_D4", r + 5.4, r + 6.15, 1, function(p, _)
		local v, unit, unit2, unit3 = centroid(self, p)
		return v + unit2 * 6 + unit3 * 8 + unit * -42, v + unit * 220, 42
	end)

	local egg = ctx.egg
	add("P2_D5", r + 6.15, tl2.FirstHit - 0.3, 0.9, function(p, p2)
		local v, unit, unit2, unit3 = centroid(self, p)
		local lerped = (v + unit * 220):Lerp(egg.center, smoother(p2 * 1.3))
		return v + unit2 * 3 + unit3 * 3.5 + unit * -26, lerped, 46
	end)

	local y = egg.size.Y
	local difference = egg.center - Vector3.yAxis * (y * 0.47)
	add("P2_E1", tl2.FirstHit - 0.3, tl2.FinalHit - 0.55, 0, function(_, p)
		local t = smooth(p)
		local sum = difference + egg.fwd * (y * lerp(0.98, 0.9, t)) + egg.right * (y * 0.42) + Vector3.new(0, 3.2, 0)
		return sum, egg.center + Vector3.yAxis * (y * 0.16) - egg.right * (y * 0.05), 54
	end)

	local ownerHit = ctx.ownerHit
	add("P2_E2", tl2.FinalHit - 0.55, tl2.FinalHit + 0.9, 0, function(_, p)
		local sum = ownerHit + egg.fwd * 28 + egg.right * 16 + Vector3.new(0, 5, 0) + egg.fwd * (2 * smooth(p))
		return sum, ownerHit + Vector3.new(0, 0.5, 0), 42
	end)

	add("P2_E3", tl2.FinalHit + 0.9, math.huge, 2.1, function(p, _)
		local clamped = math.max(0, p - (tl2.FinalHit + 0.9))
		local product = egg.right * (-math.sin(clamped * 0.12) * 6)
		local sum = egg.center + egg.fwd * (y * 1.32) - egg.right * (y * 0.55) + Vector3.yAxis * (y * 0.02) + product
		return sum, egg.center + Vector3.yAxis * (y * 0.08), 42
	end)
	return list
end

local function evalShot(data, p)
	local v = if data.t1 < math.huge then clamp01((p - data.t0) / (data.t1 - data.t0)) else 0
	return data.fn(p, v)
end

local function shake(object, p: number): CFrame
	local degrees, degrees2 = 0, 0
	for _, impulse in ipairs(object.ctx.impulses) do
		local difference = p - impulse.t
		if difference >= 0 and difference < impulse.dur then
			local v = (1 - difference / impulse.dur) ^ 2
			degrees += impulse.amp * v * math.sin(difference * 61 + impulse.t)
			degrees2 += impulse.amp * 0.7 * v * math.sin(difference * 47 + impulse.t * 1.7)
		end
	end
	return CFrame.Angles(rad(degrees), rad(degrees2), 0)
end

function Shots2:Eval(p: number)
	local list = self.list
	local foundIndex = 1
	for i, item in ipairs(list) do
		if item.t0 <= p then foundIndex = i end
	end
	local item = list[foundIndex]
	local position, target, v = evalShot(item, p)
	if item.trans > 0 and foundIndex > 1 and p < item.t0 + item.trans then
		local ratio = (p - item.t0) / item.trans
		local alpha = smoother(ratio)
		local v2, v3, v4 = evalShot(list[foundIndex - 1], p)
		position = v2:Lerp(position, alpha)
		target = v3:Lerp(target, alpha)
		v = lerp(v4, v, alpha)
	end

	local tl2 = self.ctx.tl2
	if p > tl2.R + 0.62 and p < tl2.FirstHit - 0.3 then
		local centroid2 = centroid(self, p)
		local vector = target - position
		local magnitude = vector.Magnitude
		if magnitude > 0.001 then
			vector /= magnitude
			local direction = (centroid2 - position).Unit
			local angle = math.acos(math.clamp(vector:Dot(direction), -1, 1))
			local v2 = rad((self:camFov(v))) * 0.5 * 0.55
			if angle > v2 then
				local ratio = (angle - v2) / v2
				local ratio2 = smooth(ratio) * (angle - v2) / angle
				local cross = vector:Cross(direction)
				if cross.Magnitude > 0.0001 then
					vector = (CFrame.fromAxisAngle(cross.Unit, angle * ratio2) * vector).Unit
					target = position + vector * magnitude
				end
			end
		end
	end

	local ctxTl2 = self.ctx.tl2
	v += 7 * bump(p - ctxTl2.R + 0.02, 0.42)

	v -= 6 * bump(p - ctxTl2.FinalHit + 0.01, 0.4)
	local cframe = CFrame.lookAt(position, target) * shake(self, p)
	return cframe, self:camFov(v), item.name
end

return Shots2