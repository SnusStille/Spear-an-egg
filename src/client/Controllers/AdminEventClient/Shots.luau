local Workspace = game:GetService("Workspace")
local Shots = {}
Shots.__index = Shots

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
local tan, atan, rad, deg = math.tan, math.atan, math.rad, math.deg

function Shots.new(ctx)
	return setmetatable({ ctx = ctx, list = ctx.list }, Shots)
end

function Shots:camFov(degrees: number): number
	local visFrac = self.ctx.visFrac()
	return deg((atan(tan(rad(degrees) / 2) / visFrac))) * 2
end

function Shots:hFov(degrees: number): number
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local ratio = viewportSize.X / math.max(viewportSize.Y, 1)
	return deg((atan(tan(rad((self:camFov(degrees))) / 2) * ratio))) * 2
end

function Shots:W(vector3: Vector3): Vector3
	return self.ctx.S:PointToWorldSpace(vector3)
end

function Shots:Eval(p: number)
	local item = self.list[1]
	for _, item2 in ipairs(self.list) do
		if item2.t0 <= p then item = item2 end
	end
	local v = if item.t1 < math.huge then clamp01((p - item.t0) / (item.t1 - item.t0)) else 0
	local v2, v3, degrees, v4 = item.fn(self, p, v, item.P)

	if not self.pull then
		self.pull = {
			[Shots.A] = 1.1,
			[Shots.F] = 1.1,
			[Shots.WALK] = 1.1,
			[Shots.INSPECT] = 1.12,
			[Shots.GEST] = 1,
			[Shots.CU] = 1.15,
			[Shots.TS] = 1,
			[Shots.MS] = 1,
			[Shots.LOW] = 1.05,
			[Shots.B] = 1,
		}
	end
	local v5 = self.pull[item.fn] or 1.25
	v2 = v3 + (v2 - v3) * v5
	if v4 then v4 *= v5 end
	return CFrame.lookAt(self:W(v2), self:W(v3)), self:camFov(degrees), v4, item.name
end

local function distFor(object, p: number, p2: number, min: number): number
	return math.clamp(p / 2 / tan(rad((object:hFov(p2))) / 2), min, 120)
end

local function wideDist(object, p: number, p2: number, min: number)
	local form = object.ctx.form
	return distFor(object, form.xMax - form.xMin + p, p2, min)
end

function Shots:A(p, className): (Vector3, Vector3, number)
	local t = self.ctx.T
	className = clamp01((p - t.Reveal) / (t.OwnerEnter - t.Reveal))
	local wideDist2 = wideDist(self, 22, 30, 22)
	local t2 = smoother(className)
	local product = wideDist2 * lerp(1.15, 1, t2)
	local vector3 = Vector3.new(0, lerp(4.5 + 0.3 * wideDist2, 3.2 + 0.2 * wideDist2, t2), -product)
	local vector3_2 = Vector3.new(0, lerp(3.4, 3, t2), 3)
	return vector3, vector3_2, 30
end

function Shots:B(p, p2)
	local ownerAt, vector = self.ctx.ownerAt(p)
	local owner = self.ctx.owner
	local v = -vector:Cross(Vector3.yAxis)
	local t = smoother(p2)
	local sum = ownerAt + vector * lerp(7.6, 6.2, t) + v * lerp(2.6, 2.1, t) + Vector3.yAxis * lerp(0.95, 1.25, t)
	local sum2 = ownerAt + Vector3.yAxis * lerp(owner.height * 0.66, owner.height * 0.78, t) + vector * 0.4
	return sum, sum2, 40
end

local function sideX(p): number
	local spacing = p.ctx.form and p.ctx.form.spacing or 5
	return math.clamp(spacing * 0.88, 3.2, 5.8)
end

function Shots:TS(_, p, data): (Vector3, Vector3, number)
	local owner = self.ctx.owner
	local maxChestY = math.max(owner.chestY, data.hunter.chestY)
	local midpoint = (data.oz + data.pz) / 2
	local t = smooth(p)
	local vector3 = Vector3.new(data.px + sideX(self) * lerp(1, 0.94, t), maxChestY + 1.5, midpoint - 2)
	local vector3_2 = Vector3.new(data.px - 0.2, maxChestY - 0.35, midpoint + 0.2)
	return vector3, vector3_2, 58
end

function Shots:CU(p, p2, data)
	local center = data.center
	local lerpedCenter = center:Lerp(data.spearAt(p) or center, 0.35)
	local lerped = lerp(6.3, 5.8, smooth(p2))

	local vector = Vector3.new(data.px, center.Y + 1.7, center.Z) + Vector3.new(0.8660254, 0, -0.5) * lerped
	local vector3 = Vector3.new(data.px + 0.05, lerpedCenter.Y + 0.1, lerp(center.Z, lerpedCenter.Z, 0.5))
	return vector, vector3, 31, (Vector3.new(data.px, center.Y, center.Z) - vector).Magnitude
end

function Shots:MS(_, p, data): (Vector3, Vector3, number)
	local owner = self.ctx.owner
	local maxChestY = math.max(owner.chestY, data.hunter.chestY)
	local midpoint = (data.oz + data.pz) / 2
	local vector3 = Vector3.new(data.px + sideX(self) * lerp(1, 0.94, smooth(p)), maxChestY + 1.3, midpoint - 1.8)
	local vector3_2 = Vector3.new(data.px, maxChestY - 0.45, midpoint + 0.1)
	return vector3, vector3_2, 58
end

function Shots:REV(_, p, data): (Vector3, Vector3, number)
	local owner = self.ctx.owner
	local vector3 = Vector3.new(data.px + 1.55 - 0.15 * smooth(p), data.hunter.shoulderY + 0.85, data.pz + 2.9)
	local vector3_2 = Vector3.new(data.ox - 0.15, owner.chestY + 0.55, data.oz)
	return vector3, vector3_2, 40
end

function Shots.LOW(p, _, p2, data): (Vector3, Vector3, number)
	local hunter = data.hunter
	local vector3 = Vector3.new(data.px + math.min(2.8, sideX(p) * 0.6), hunter.hipY * 0.95, data.pz - 3.6)
	local vector3_2 = Vector3.new(
		data.px + 0.1,
		lerp(hunter.chestY - 0.3, hunter.headY - 0.1, smoother(p2)),
		data.pz - 0.3
	)
	return vector3, vector3_2, 44
end

function Shots:WALK(p, p2, _)
	local ownerAt = self.ctx.ownerAt(p)
	local owner = self.ctx.owner
	local t = smooth(p2)

	local sum = ownerAt + Vector3.new(lerp(4.2, 3, t), owner.chestY + 0.9, -lerp(10.5, 9.4, t))
	local sum2 = ownerAt + Vector3.new(1, owner.chestY - 0.2, 1.4)
	return sum, sum2, 36
end

function Shots:INSPECT(_, p, data): (Vector3, Vector3, number)
	local owner = self.ctx.owner
	local hunter = data.hunter
	local t = smooth(p)
	local vector3 = Vector3.new(
		data.ox + owner.halfWidth + lerp(2.3, 1.9, t),
		owner.shoulderY + 1,
		data.oz - lerp(5, 4.3, t)
	)
	local vector3_2 = Vector3.new(
		data.px - 0.2,
		lerp(hunter.hipY + 0.4, hunter.headY - 0.1, smoother(p * 1.4)),
		data.pz
	)
	return vector3, vector3_2, 34
end

function Shots:GEST(_, p, data): (Vector3, Vector3, number)
	local owner = self.ctx.owner
	local hunter = data.hunter
	local maxChestY = math.max(owner.chestY, hunter.chestY)
	local sum = data.oz + (data.stepIn or 0)
	local midpoint = (sum + data.pz) / 2
	local t = smooth(p)
	local vector3 = Vector3.new(data.px + sideX(self) * lerp(1, 0.95, t), maxChestY + 1.5, midpoint - lerp(2, 1.7, t))
	local vector3_2 = Vector3.new(data.px - 0.3, maxChestY - 0.3, midpoint + 0.4)
	return vector3, vector3_2, if data.variant == "push" then 62 else 58
end

function Shots:F(p, _)
	local tl = self.ctx.tl
	local owner = self.ctx.owner
	local form = self.ctx.form
	local ownerFrontX = self.ctx.ownerFrontX or 0
	local ownerFrontZ = self.ctx.ownerFrontZ or -1.8

	local xMin = form.xMin
	local max = math.max(form.xMax, ownerFrontX + 1.4)
	local x = (xMin + max) / 2
	local dist = distFor(self, max - xMin + 9, 32, 15)
	local ratio = (p - tl.Hero) / (tl.Ready - tl.Hero + 0.4)
	local smoothed = smooth(ratio)
	local vector3 = Vector3.new(ownerFrontX - 1.4, 1.05, ownerFrontZ - 6.2 + 0.6 * smoothed)
	local vector3_2 = Vector3.new(ownerFrontX - 0.9, owner.height * 0.7, ownerFrontZ + 0.5)
	local vector3_3 = Vector3.new(x, 3.2 + 0.2 * dist, ownerFrontZ - dist * 0.95)
	local vector3_4 = Vector3.new(x, 3, 0.2)
	local ratio2 = (p - (tl.Ready + 0.35)) / (tl.Complete - tl.Ready - 0.1)
	local alpha = smoother(ratio2)
	local v = vector3:Lerp(vector3_3, alpha) + Vector3.yAxis * (math.sin(math.pi * alpha) * 1.2)
	local scaledAlpha = alpha * 1.08
	local lerpedVector3 = vector3_2:Lerp(vector3_4, smoother(scaledAlpha))
	local clamped = math.max(0, p - tl.Complete)
	if clamped > 0 then
		v += Vector3.new(math.sin(clamped * 0.25) * 0.5, math.sin(clamped * 0.17) * 0.2, 0)
	end
	return v, lerpedVector3, lerp(40, 32, alpha)
end

return Shots