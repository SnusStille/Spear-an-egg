local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local DivineFx = require(script.Parent:WaitForChild("DivineFx"))
local DivineCineConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DivineCineConfig"))

local DivineCreature = {}

local newVector3 = Vector3.new
local rad = math.rad
local color = Color3.fromRGB(246, 244, 236)
local color2 = Color3.fromRGB(236, 198, 112)
local color3 = Color3.fromRGB(238, 178, 54)
local color4 = Color3.fromRGB(255, 214, 96)
local color5 = Color3.fromRGB(255, 250, 226)
local color6 = Color3.fromRGB(120, 90, 34)
local color7 = Color3.fromRGB(255, 222, 110)
local color8 = Color3.fromRGB(46, 34, 14)

local class = {}
class.__index = class

local function catmull(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3, p: number): Vector3
	local product, product2 = p * p, p * p * p
	return (
		vector3_2 * 2
		+ (vector3_3 - vector3) * p
		+ (vector3 * 2 - vector3_2 * 5 + vector3_3 * 4 - vector3_4) * product
		+ (vector3_2 * 3 - vector3 - vector3_3 * 3 + vector3_4) * product2
	)
		* 0.5
end

function class.new(cfg, data)
	local self = setmetatable({}, class)
	local lite = data.lite == true
	self.cfg = cfg
	self.lite = lite
	self.isStandIn = true
	local unit = newVector3(data.toCam.X, 0, data.toCam.Z).Unit

	self.F = CFrame.fromMatrix(data.origin, Vector3.yAxis:Cross(unit), Vector3.yAxis, unit)
	self.origin = data.origin

	local emergence = cfg.Emergence
	local vectors = { Vector3.new(0, -16, 0), Vector3.new(0, -8, 0) }
	local difference = (emergence.HeadAngle or 1.047) - emergence.HeadOut[#emergence.HeadOut - 2]
	local difference2 = difference - 2 * math.pi * emergence.Turns
	for i = 0, 10 do
		local fraction = i / 10
		local angle = difference2 + (difference - difference2) * fraction
		local sum = emergence.CoilRadius[1] + (emergence.CoilRadius[2] - emergence.CoilRadius[1]) * fraction ^ 0.8
		table.insert(
			vectors,
			newVector3(math.cos(angle) * sum, 1 + emergence.CoilHeight * fraction, math.sin(angle) * sum)
		)
	end
	for i = 1, #emergence.HeadOut, 3 do
		local angle = difference + emergence.HeadOut[i]
		table.insert(
			vectors,
			newVector3(
				math.cos(angle) * emergence.HeadOut[i + 1],
				emergence.HeadOut[i + 2],
				math.sin(angle) * emergence.HeadOut[i + 1]
			)
		)
	end
	local ppos = {}
	local plen = {}
	local sum = 0
	local lastPpo
	for i = 1, #vectors - 1 do
		local vector = vectors[math.max(i - 1, 1)]
		local vector_2 = vectors[i]
		local vector_3 = vectors[i + 1]
		local vector_4 = vectors[math.min(i + 2, #vectors)]
		for j = 0, 15 do
			local ppo = catmull(vector, vector_2, vector_3, vector_4, j / 16)
			if lastPpo then sum += (ppo - lastPpo).Magnitude end
			table.insert(ppos, ppo)
			table.insert(plen, sum)
			lastPpo = ppo
		end
	end
	sum += (vectors[#vectors] - lastPpo).Magnitude
	table.insert(ppos, vectors[#vectors])
	table.insert(plen, sum)
	self.ppos = ppos
	self.plen = plen
	self.U = sum
	self.u0 = 0
	for i, ppo in ipairs(ppos) do
		if ppo.Y >= 0.5 then
			self.u0 = plen[i]
			break
		end
	end
	local divineStandInTEMP = Instance.new("Model")
	divineStandInTEMP.Name = "DivineStandIn_TEMP"
	divineStandInTEMP:SetAttribute("TemporaryStandIn", true)
	self.model = divineStandInTEMP
	self.parts, self.cfs, self.base, self.vis = {}, {}, {}, {}
	local function add(name: string, size: Vector3, color: Color3, material, flag: boolean?)
		local part = DivineFx.part(nil, {
			Name = name,
			Size = size,
			Color = color,
			Material = material or Enum.Material.Plastic,
		})
		if flag then part.TopSurface = Enum.SurfaceType.Studs end
		part.LocalTransparencyModifier = 1
		part.Parent = divineStandInTEMP
		table.insert(self.parts, part)
		self.base[#self.parts] = color
		self.vis[#self.parts] = false
		self.cfs[#self.parts] = CFrame.new(data.origin - Vector3.new(0, 40, 0))
		return #self.parts
	end
	local count = if self.lite then 22 else 30

	local length = cfg.Dimensions.Length
	local sp = (length - 6) / count
	self.n = count
	self.sp = sp
	self.headLen = 6
	self.L = length
	local kSeat = math.clamp(math.floor((cfg.Ride.At - 6) / sp + 0.5), 2, count - 2)
	self.kSeat = kSeat
	self.seg = {}
	for i = 1, count do
		local fraction = i / count
		local v = if fraction < 0.3 then fraction / 0.3 * 0.18 + 0.82 else 1 - ((fraction - 0.3) / 0.7) ^ 1.6 * 0.8
		local w = cfg.Dimensions.Girth * v
		local h = w * 0.9
		local state = { s = 6 + (i - 0.5) * sp, w = w, h = h, q = fraction }
		state.body = add("Body", newVector3(w, h, sp * 1.18), color, Enum.Material.Plastic, true)
		if not self.lite then
			state.belly = add("Belly", newVector3(w * 0.62, h * 0.22, sp * 1.1), color2, Enum.Material.SmoothPlastic)
		end
		local finH = 0
		if i <= kSeat - 1 then
			finH = 2.5 - i * 0.3
		elseif i <= kSeat + 1 then
			finH = 0
		elseif i % 2 == 0 then
			finH = math.max(0.5, (1 - fraction) * 1.9 + 0.3)
		end
		if finH > 0 then
			state.fin = add("Fin", newVector3(0.55, finH, sp * 0.8), color3, Enum.Material.SmoothPlastic)
			state.finH = finH
			state.lit = false
		end
		self.seg[i] = state
	end
	self.legs = {}
	for _, seg in ipairs({ math.floor(count * 0.27), math.floor(count * 0.63) }) do
		for _, side in ipairs({ -1, 1 }) do
			table.insert(self.legs, {
				seg = seg, side = side, ph = seg * 0.7 + side,
				upper = add("Leg", Vector3.new(1.4, 3.2, 1.5), color, Enum.Material.Plastic), claw = add(
					"Claw",
					Vector3.new(2, 0.8, 2.6),
					color3,
					Enum.Material.SmoothPlastic
				),
			})
		end
	end
	self.head, self.eyes, self.whisk = {}, {}, {}
	local function hp(name: string, size: Vector3, color: Color3, off: CFrame, plastic, flag: boolean?)
		local idx = add(name, size, color, plastic, flag)
		table.insert(self.head, { idx = idx, off = off })
		return idx
	end
	hp("Skull", Vector3.new(6.2, 4.6, 6.8), color, CFrame.new(0, 0.3, 0), Enum.Material.Plastic, true)
	hp("Snout", Vector3.new(4.4, 3, 4.6), color, CFrame.new(0, -0.3, -5.2), Enum.Material.Plastic, true)
	hp("Nose", Vector3.new(3.4, 2.2, 1.6), color2, CFrame.new(0, -0.5, -8.1), Enum.Material.SmoothPlastic)
	hp("Brow", Vector3.new(6.6, 0.9, 2.4), color3, CFrame.new(0, 2.5, -2.2), Enum.Material.SmoothPlastic)
	for _, side in ipairs({ -1, 1 }) do
		local cframe = CFrame.new(side * 2.2, 2.6, 1)
			* CFrame.Angles(0, side * math.rad(14), 0)
			* CFrame.Angles(math.rad(-38), 0, 0)
		hp("Horn", Vector3.new(1.1, 1.1, 7.5), color3, cframe * CFrame.new(0, 0, 3.75), Enum.Material.SmoothPlastic)
		hp("HornTip", Vector3.new(0.7, 0.7, 2.4), color4, cframe * CFrame.new(0, 0, 8.5), Enum.Material.SmoothPlastic)
		hp(
			"HornSmall",
			Vector3.new(0.8, 0.8, 3.4),
			color3,
			CFrame.new(side * 2.9, 1.4, 1.6)
				* CFrame.Angles(0, side * math.rad(38), 0)
				* CFrame.Angles(math.rad(-18), 0, 0)
				* CFrame.new(0, 0, 1.7),
			Enum.Material.SmoothPlastic
		)
		table.insert(
			self.eyes,
			hp(
				"Eye",
				Vector3.new(0.5, 1, 1.4),
				color6,
				CFrame.new(side * 3.12, 0.95, -2.3),
				Enum.Material.SmoothPlastic
			)
		)
		local v = { side = side, links = {} }
		for i = 1, if self.lite then 2 else 3 do
			v.links[i] = add("Whisker", Vector3.new(0.35, 0.35, 2.8), color4, Enum.Material.SmoothPlastic)
		end
		table.insert(self.whisk, v)
	end
	self.jaw = add("Jaw", Vector3.new(4, 1.1, 8), color, Enum.Material.Plastic)
	self.isEye = {}
	for _, eye in ipairs(self.eyes) do
		self.isEye[eye] = true
	end
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color7
	pointLight.Range = 7
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = self.parts[self.eyes[1]]
	self.eyeLight = pointLight
	self.C, self.W = {}, {}
	local u0 = self.u0
	self.shade = -1
	self.eyeK = -1
	self.tau = 0
	self.uHead = u0
	self.bob = 0
	self.headCF = CFrame.new(data.origin)
	self.seatCF = CFrame.new(data.origin)
	self.gripP = data.origin
	divineStandInTEMP.Parent = data.parent
	return self
end

function class:_path(y: number)
	local ppos, plen = self.ppos, self.plen
	if y <= 0 then return ppos[1] + newVector3(0, y, 0), Vector3.yAxis end
	if self.U <= y then
		local direction = (ppos[#ppos] - ppos[#ppos - 1]).Unit
		return ppos[#ppos] + direction * (y - self.U), direction
	end
	local v, v2 = 1, #plen
	while v2 - v > 1 do
		local v3 = (v + v2) // 2
		if plen[v3] <= y then
			v = v3
		else
			v2 = v3
		end
	end
	local difference = plen[v2] - plen[v]
	local alpha = if difference > 1e-6 then (y - plen[v]) / difference else 0
	local difference2 = ppos[v2] - ppos[v]
	return ppos[v]:Lerp(ppos[v2], alpha), if difference2.Magnitude > 1e-6 then difference2.Unit else Vector3.yAxis
end

function class:_center(p: number)
	local ascension = self.cfg.Ascension
	local path, vector = self:_path(self.uHead - p)
	local clamped = math.clamp(p / self.L, 0, 1)
	local smoothed = DivineFx.smooth((path.Y - 1) / 6)
	local product = (ascension.WaveAmp[1] + (ascension.WaveAmp[2] - ascension.WaveAmp[1]) * clamped) * smoothed
	local angle = 2 * math.pi * (p / ascension.WaveLength - self.tau * ascension.WaveSpeed)
	local cross = vector:Cross(Vector3.yAxis)
	local unit = if cross.Magnitude > 0.1 then cross.Unit else Vector3.xAxis
	local unit2 = unit:Cross(vector).Unit
	return path
		+ unit * (product * math.sin(angle))
		+ unit2 * (product * 0.4 * math.cos(angle))
		+ Vector3.yAxis * (self.bob * (1 - clamped) * smoothed)
end

function class:Step(tau: number, _: number, options)
	options = options or {}
	local cfg = self.cfg
	local emergence = cfg.Emergence
	local clamp01 = DivineFx.clamp01((tau - emergence.Start) / emergence.Duration)
	self.tau = tau
	self.uHead = self.u0 + (self.U - self.u0) * (1 - (1 - clamp01) ^ 2.4)
	if clamp01 >= 1 then
		self.bob = cfg.Ascension.Bob * math.sin((tau - emergence.Start - emergence.Duration) * 1.1)
	else
		self.bob = 0
	end
	local f = self.F
	local n = self.n
	local c = self.C
	local w = self.W
	local cfs = self.cfs
	c[0] = self:_center(3.2)
	for i = 1, n do
		c[i] = self:_center(self.seg[i].s)
	end
	c[n + 1] = self:_center(self.L + self.sp)
	local function show(key: number, flag: boolean)
		if self.vis[key] ~= flag then
			self.vis[key] = flag
			self.parts[key].LocalTransparencyModifier = if flag then 0 else 1
		end
	end
	for i = 1, n do
		local entry = self.seg[i]
		local position = c[i]
		local difference = c[i - 1] - c[i + 1]
		local unit = if difference.Magnitude > 0.0001 then difference.Unit else Vector3.yAxis
		local vector3 = newVector3(position.X, 0, position.Z)
		local sum = Vector3.new(0, 0.8, 0) + (if vector3.Magnitude > 0.5 then vector3.Unit * 0.6 else Vector3.zero)
		local cframe = f * CFrame.lookAt(position, position + unit, sum)
		w[i] = cframe
		local flag = position.Y > 0.4
		cfs[entry.body] = cframe
		show(entry.body, flag)
		if entry.belly then
			cfs[entry.belly] = cframe * CFrame.new(0, -entry.h * 0.42, 0)
			show(entry.belly, flag)
		end
		if entry.fin then
			cfs[entry.fin] = cframe * CFrame.new(0, entry.h / 2 + entry.finH / 2 - 0.1, 0)
			show(entry.fin, flag)
		end
	end

	local position = c[0]
	local difference = c[0] - c[1]
	local unit = if difference.Magnitude > 0.0001 then difference.Unit else Vector3.yAxis
	local vector3 = newVector3(position.X, 0, position.Z)
	local cframe = f
		* CFrame.lookAt(
			position,
			position + unit,
			Vector3.new(0, 0.8, 0) + (if vector3.Magnitude > 0.5 then vector3.Unit * 0.4 else Vector3.zero)
		)
	if options.look and (options.lookW or 0) > 0.001 and (options.look - cframe.Position).Magnitude > 1 then
		cframe = cframe:Lerp(CFrame.lookAt(cframe.Position, options.look), math.min(options.lookW * 0.7, 0.75))
	end
	if (options.lift or 0) > 0.001 then
		cframe *= CFrame.Angles(math.rad(16) * options.lift, 0, 0)
	end
	self.headCF = cframe
	local flag = position.Y > 0.4
	for _, v in ipairs(self.head) do
		cfs[v.idx] = cframe * v.off
		show(v.idx, flag)
	end
	cfs[self.jaw] = cframe
		* CFrame.new(0, -2.3, 1.2)
		* CFrame.Angles(math.rad(-26) * (options.jaw or 0), 0, 0)
		* CFrame.new(0, -0.3, -5)
	show(self.jaw, flag)
	for _, v in ipairs(self.whisk) do
		local v2 = cframe * newVector3(v.side * 2.3, -0.9, -6.4)
		local worldVector = cframe:VectorToWorldSpace(newVector3(v.side * 0.75, -0.25, 0.6).Unit)
		for i, link in ipairs(v.links) do
			local unit2 = (
				worldVector
				+ Vector3.yAxis * (math.sin(tau * 2.2 - i * 0.9 + v.side) * 0.28)
				+ cframe:VectorToWorldSpace(newVector3(0, 0, 0.3 * i))
			).Unit
			local position2 = v2 + unit2 * 1.4
			cfs[link] = CFrame.lookAt(position2, position2 + unit2)
			show(link, flag)
			v2 += unit2 * 2.7
			worldVector = unit2
		end
	end

	for _, leg in ipairs(self.legs) do
		local entry, entry2 = self.seg[leg.seg], w[leg.seg]
		local cframe2 = entry2
			* CFrame.new(leg.side * (entry.w / 2 + 0.2), -entry.h * 0.2, 0)
			* CFrame.Angles(math.sin(tau * 1.6 + leg.ph) * math.rad(18), 0, leg.side * math.rad(28))
			* CFrame.new(0, -1.6, 0)
		cfs[leg.upper] = cframe2
		cfs[leg.claw] = cframe2 * CFrame.new(0, -1.8, -0.6)
		local flag2 = c[leg.seg].Y > 3
		show(leg.upper, flag2)
		show(leg.claw, flag2)
	end

	local kSeat = self.kSeat
	self.seatCF = w[kSeat] * CFrame.new(0, self.seg[kSeat].h / 2, 0) * (cfg.Ride.Offset or CFrame.new())
	local entry = self.seg[kSeat - 1]
	self.gripP = w[kSeat - 1] * newVector3(-0.05, entry.h / 2 + (entry.finH or 1) - 0.2, 0)
	Workspace:BulkMoveTo(self.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)

	local shade = options.shade or 0
	if math.abs(shade - self.shade) > 0.03 or shade == 0 and self.shade ~= 0 then
		self.shade = shade
		for i, part in ipairs(self.parts) do
			if not self.isEye[i] then part.Color = self.base[i]:Lerp(color8, shade) end
		end
	end
	local eyes = options.eyes or 0
	if math.abs(eyes - self.eyeK) > 0.03 then
		self.eyeK = eyes
		for _, eye in ipairs(self.eyes) do
			local part = self.parts[eye]
			part.Color = color6:Lerp(color7, eyes)
			part.Material = if eyes > 0.1 then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
		self.eyeLight.Brightness = 2.2 * eyes
	end
	local energy = options.energy
	for i = 1, n do
		local entry2 = self.seg[i]
		if entry2.fin then
			local lit = energy ~= nil and math.abs(entry2.q - (1 - energy)) < 0.09
			if lit ~= entry2.lit then
				entry2.lit = lit
				local part = self.parts[entry2.fin]
				part.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
				part.Color = if lit then color5 else self.base[entry2.fin]:Lerp(color8, math.max(self.shade, 0))
			end
		end
	end
end

function class:SeatCF()
	return self.seatCF
end
function class:HeadCF()
	return self.headCF
end
function class:GripPoint()
	return self.gripP
end
function class:FootPoint(kind: string)
	local ride = self.cfg.Ride
	local sign = if kind == "Left" then -1 else 1
	return self.seatCF * newVector3(sign * (ride.FootSpread or 0.95), 0, sign * (ride.FootStagger or 0.45))
end

function class:BodyPoint(p: number)
	return self.F * self:_center(p)
end

function class:PathFrame(p: number): CFrame
	local position = self.F * self:_center(p)
	local target = self.F * self:_center(math.max(p - 1.5, 0))
	if (target - position).Magnitude < 0.01 then return CFrame.new(position) end
	return CFrame.lookAt(position, target)
end
function class:Girth()
	return self.cfg.Dimensions.Girth
end
function class:Length()
	return self.L
end

function class:HeroPoints(value: number?)
	local headCF = self.headCF
	local positions = {
		headCF * Vector3.new(0, -0.5, -9),
		headCF * Vector3.new(3.7, 7.6, 7),
		headCF * Vector3.new(-3.7, 7.6, 7),
		headCF * Vector3.new(0, -3, 0),
	}

	for i = 2, math.max(2, math.floor(self.n * (value or 1))), 3 do
		if self.C[i] and self.C[i].Y > 0.4 and self.W[i] then
			table.insert(positions, self.W[i].Position)
		end
	end
	return positions
end

function class:Occluded(vector3: Vector3, vector3_2: Vector3): boolean
	local parts, cfs = self.parts, self.cfs
	for _, v in ipairs(self.head) do
		if DivineFx.segHitsBox(cfs[v.idx], parts[v.idx].Size, vector3, vector3_2, 0.92) then
			return true
		end
	end
	for i = 1, math.min(9, self.n) do
		local entry = self.seg[i]
		if
			i ~= self.kSeat
			and i ~= self.kSeat + 1
			and DivineFx.segHitsBox(cfs[entry.body], parts[entry.body].Size, vector3, vector3_2, 0.92)
		then
			return true
		end
		if entry.fin and DivineFx.segHitsBox(cfs[entry.fin], parts[entry.fin].Size, vector3, vector3_2, 0.95) then
			return true
		end
	end
	return false
end

function class:Trigger(_: string) end

function class:Destroy()
	if self.model then
		self.model:Destroy()
		self.model = nil
	end
end

local class2 = {}
class2.__index = class2

local function findNamed(divineCreature, childName: string?): Instance?
	if type(childName) ~= "string" or childName == "" then return nil end
	return divineCreature:FindFirstChild(childName, true)
end
local function worldCF(instance)
	if not instance then return nil end
	if instance:IsA("Bone") then return instance.TransformedWorldCFrame end
	if instance:IsA("Attachment") then return instance.WorldCFrame end
	if instance:IsA("BasePart") then return instance.CFrame end
	return nil
end

function class2.new(cfg, data)
	local pets = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Pets")
	local model = cfg.Model or data.hatch and data.hatch.Model
	local petsModel = pets and type(model) == "string" and pets:FindFirstChild(model)
	if not petsModel or not petsModel:IsA("Model") then
		error("no creature model for " .. tostring(model))
	end
	local self = setmetatable({}, class2)
	self.cfg = cfg
	self.isStandIn = false
	local divineCreature = petsModel:Clone()
	divineCreature.Name = "DivineCreature"
	self.model = divineCreature
	self.partsList = {}
	for _, descendant in ipairs(divineCreature:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			if descendant.Transparency < 0.5 then table.insert(self.partsList, descendant) end
		elseif descendant:IsA("LuaSourceContainer") or descendant:IsA("Sound") then
			descendant:Destroy()
		end
	end
	if divineCreature.PrimaryPart then divineCreature.PrimaryPart.Anchored = true end
	if cfg.Scale and cfg.Scale ~= 1 then
		pcall(function() divineCreature:ScaleTo(divineCreature:GetScale() * cfg.Scale) end)
	end
	local unit = newVector3(data.toCam.X, 0, data.toCam.Z).Unit
	self.F = CFrame.fromMatrix(data.origin, Vector3.yAxis:Cross(unit), Vector3.yAxis, unit)
	divineCreature:PivotTo(self.F * (cfg.Placement or CFrame.new()))

	local highlight = Instance.new("Highlight")
	highlight.FillColor = color8
	highlight.FillTransparency = 0
	highlight.OutlineTransparency = 1
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Parent = divineCreature
	self.hl = highlight
	divineCreature.Parent = data.parent

	local animationController = divineCreature:FindFirstChildWhichIsA("AnimationController", true)
		or divineCreature:FindFirstChildWhichIsA("Humanoid", true)
	if not animationController then
		animationController = Instance.new("AnimationController")
		animationController.Parent = divineCreature
	end
	local animator = animationController:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = animationController
	end
	self.tracks = {}
	self.animator = animator
	self.editStep = not game:GetService("RunService"):IsRunning()
	for k, animation in pairs(cfg.Animations or {}) do
		if type(animation) == "number" and animation > 0 then
			local animation2 = Instance.new("Animation")
			animation2.AnimationId = "rbxassetid://" .. string.format("%.0f", animation)
			local success, result = pcall(function() return animator:LoadAnimation(animation2) end)
			if success and result then
				self.tracks[k] = result
			else
				warn("[DivineCreature] clip failed to load:", k)
			end
		end
	end
	self.seat = findNamed(divineCreature, cfg.Ride and cfg.Ride.Attachment)
	self.headInst = findNamed(divineCreature, cfg.Head)
	self.grip = findNamed(divineCreature, cfg.Ride and cfg.Ride.Grip)
	self.eyeParts = {}
	for _, eye in ipairs(cfg.Eyes or {}) do
		local named = findNamed(divineCreature, eye)
		if named and named:IsA("BasePart") then
			table.insert(self.eyeParts, { part = named, color = named.Color, material = named.Material })
		end
	end
	self.phase, self.eyeK = "", -1
	self.base = self.F * (cfg.Placement or CFrame.new())

	self.visible = true
	self:_setVisible(false)
	self.travel = 0
	self.bones = {}
	for _, bone in ipairs(divineCreature:GetDescendants()) do
		if bone:IsA("Bone") and not self.bones[bone.Name] then self.bones[bone.Name] = bone end
	end

	self.eyeBills = {}
	for _, key in ipairs(cfg.EyeGlow or {}) do
		local bone = self.bones[key]
		local billboardGui = bone and bone:FindFirstChildWhichIsA("BillboardGui")
		if billboardGui then
			table.insert(self.eyeBills, { g = billboardGui, b = billboardGui.Brightness, s = billboardGui.Size })
		end
	end

	self.glowK = -1
	self.glowParts, self.glowLights = {}, {}
	local glow = cfg.Glow
	if type(glow) == "table" then
		for _, part in ipairs(glow.Parts or {}) do
			local named = findNamed(divineCreature, part)
			if named and named:IsA("BasePart") then
				table.insert(self.glowParts, { part = named, color = named.Color })
			end
		end
		for _, light in ipairs(glow.Lights or {}) do
			local bone = self.bones[light.bone]
			if bone then
				local pointLight = Instance.new("PointLight")
				local color = light.color or color4
				local range = light.range or 14
				pointLight.Color = color
				pointLight.Range = range
				pointLight.Brightness = 0
				pointLight.Shadows = false
				pointLight.Parent = bone
				table.insert(self.glowLights, { light = pointLight, max = light.bright or 2 })
			end
		end
	end
	return self
end

function class2:_setVisible(visible: boolean)
	if visible == self.visible then return end
	self.visible = visible
	for _, descendant in ipairs(self.model:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.LocalTransparencyModifier = if visible then 0 else 1
		elseif descendant:IsA("BillboardGui") or descendant:IsA("Highlight") then
			if visible then
				if descendant:GetAttribute("DvWasOn") ~= nil then
					descendant.Enabled = descendant:GetAttribute("DvWasOn")
					descendant:SetAttribute("DvWasOn", nil)
				end
			else
				descendant:SetAttribute("DvWasOn", descendant.Enabled)
				descendant.Enabled = false
			end
		end
	end
end

function class2:Step(p: number, _: number, options)
	options = options or {}
	local emergence = self.cfg.Emergence or { Start = 0.15, Duration = 4.1 }
	self:_setVisible(p >= emergence.Start - 0.05)
	local tracksEmergence = self.tracks.Emergence
	local ascension = self.tracks.Ascension
	local heroLoop = self.tracks.HeroLoop
	local timePosition = p - emergence.Start
	if
		tracksEmergence
		and timePosition >= 0
		and (tracksEmergence.Length == 0 or timePosition < tracksEmergence.Length)
	then
		if self.phase ~= "em" then
			self.phase = "em"
			tracksEmergence:Play(0, 1, 0)
		end
		tracksEmergence.TimePosition = math.min(timePosition, math.max(tracksEmergence.Length - 0.02, 0))
	elseif timePosition >= 0 then
		local phase = options.hero and heroLoop and "hero" or "asc"
		if self.phase ~= phase then
			self.phase = phase
			if tracksEmergence then tracksEmergence:Stop(0.3) end
			local v = if phase == "hero" then heroLoop else ascension or heroLoop
			if v then
				v.Looped = true
				v:Play(0.4)
			end
			if phase == "hero" and ascension and ascension ~= v then ascension:Stop(0.4) end
		end
	end
	if self.hl then
		local shade = options.shade or 0
		self.hl.FillTransparency = 1 - shade
		self.hl.Enabled = shade > 0.02 and self.visible

		local eyesTop = shade > 0.15 and (options.eyes or 0) > 0.05
		if eyesTop ~= self.eyesTop then
			self.eyesTop = eyesTop
			for _, eyeBill in ipairs(self.eyeBills) do
				eyeBill.g.AlwaysOnTop = eyesTop
			end
		end
	end

	if self.cfg.Travel then
		local travel = 0
		for _, v in ipairs(self.cfg.Travel) do
			local clamped = math.clamp((p - v[1]) / math.max(v[2] - v[1], 0.001), 0, 1)
			travel += v[3] * (clamped * clamped * (3 - clamped * 2))
		end
		if math.abs(travel - self.travel) > 0.001 then
			self.travel = travel
			self.model:PivotTo(self.base * CFrame.new(0, 0, -travel))
		end
	end
	local eyes = options.eyes or 0
	if math.abs(eyes - self.eyeK) > 0.03 then
		self.eyeK = eyes
		local eyeColor = self.cfg.EyeColor or color7
		for _, eyePart in ipairs(self.eyeParts) do
			eyePart.part.Color = eyePart.color:Lerp(eyeColor, eyes)
			eyePart.part.Material = if eyes > 0.1 then Enum.Material.Neon else eyePart.material
		end
		for _, eyeBill in ipairs(self.eyeBills) do
			eyeBill.g.Brightness = eyeBill.b * (1 + 1.6 * eyes)
			eyeBill.g.Size = UDim2.new(
				eyeBill.s.X.Scale * (1 + 0.5 * eyes),
				eyeBill.s.X.Offset,
				eyeBill.s.Y.Scale * (1 + 0.5 * eyes),
				eyeBill.s.Y.Offset
			)
		end
	end
	if self.editStep and self.animator then
		pcall(function() self.animator:StepAnimations(0) end)
	end
	local glow = options.glow or 0
	if math.abs(glow - self.glowK) > 0.02 then
		self.glowK = glow
		local cfgGlow = self.cfg.Glow or {}
		for _, glowPart in ipairs(self.glowParts) do
			glowPart.part.Color = glowPart.color:Lerp(cfgGlow.Color or color5, 0.5 * glow)
		end
		for _, glowLight in ipairs(self.glowLights) do
			glowLight.light.Brightness = glowLight.max * glow
		end
	end
end

function class2:BonePoint(key: string)
	local bone = self.bones and self.bones[key]
	return if bone then bone.TransformedWorldCFrame.Position else nil
end
function class2:Heading()
	local lookVector = self.model:GetPivot().LookVector
	local vector3 = newVector3(lookVector.X, 0, lookVector.Z)
	return if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, -1)
end

function class2:SeatCF()
	local ride = self.cfg.Ride or {}
	local v = worldCF(self.seat) or self.model:GetPivot() * CFrame.new(0, 4, 0)
	return v * (ride.Offset or CFrame.new())
end
function class2:HeadCF()
	return worldCF(self.headInst) or self:SeatCF() * CFrame.new(0, 1, -6)
end
function class2:GripPoint()
	local worldCF2 = worldCF(self.grip)
	if worldCF2 then return worldCF2.Position end
	local ride = self.cfg.Ride or {}
	return (self:SeatCF() * (ride.GripOffset or CFrame.new(-0.4, 1.6, -2.4))).Position
end
function class2:FootPoint(kind: string)
	local ride = self.cfg.Ride or {}
	local sign = if kind == "Left" then -1 else 1
	return self:SeatCF() * newVector3(sign * (ride.FootSpread or 0.95), 0, sign * (ride.FootStagger or 0.45))
end
function class2:BodyPoint(p: number)
	local cframe, size = self.model:GetBoundingBox()
	return cframe.Position:Lerp(self:HeadCF().Position, math.clamp(1 - p / math.max(size.Magnitude, 1), 0, 1))
end
function class2:PathFrame(p: number): CFrame
	local position = self:BodyPoint(p)
	local position2 = self:HeadCF().Position
	if (position2 - position).Magnitude < 0.5 then return CFrame.new(position) end
	return CFrame.lookAt(position, position2)
end
function class2:Girth()
	local dimensions = self.cfg.Dimensions
	if dimensions and dimensions.Girth then return dimensions.Girth end
	local _, size = self.model:GetBoundingBox()
	return math.min(size.X, size.Y, size.Z) * 0.5
end
function class2:Length()
	local dimensions = self.cfg.Dimensions
	if dimensions and dimensions.Length then return dimensions.Length end
	local _, size = self.model:GetBoundingBox()
	return math.max(size.X, size.Y, size.Z)
end
function class2:HeroPoints(_: number?)
	local cframe, size = self.model:GetBoundingBox()
	local halfSize = size / 2
	local result = {}
	for _, v in ipairs({ -1, 1 }) do
		for _, v2 in ipairs({ -1, 1 }) do
			for _, v3 in ipairs({ -1, 1 }) do
				table.insert(result, cframe * newVector3(halfSize.X * v, halfSize.Y * v2, halfSize.Z * v3))
			end
		end
	end

	return result
end
function class2:Occluded(vector3: Vector3, vector3_2: Vector3): boolean
	for _, part in ipairs(self.partsList) do
		if part.Parent and DivineFx.segHitsBox(part.CFrame, part.Size, vector3, vector3_2, 0.7) then
			return true
		end
	end
	return false
end
function class2:Trigger(key: string)
	local track = self.tracks[key]
	if track then
		track.Priority = Enum.AnimationPriority.Action4
		track:Play(0.1)
	end
end
function class2:Destroy()
	for _, track in pairs(self.tracks or {}) do
		pcall(function()
			track:Stop(0)
			track:Destroy()
		end)
	end
	self.tracks = {}
	if self.model then
		self.model:Destroy()
		self.model = nil
	end
end

local class3 = {}
class3.__index = class3
class3._center = class._center
class3.BodyPoint = class.BodyPoint
class3.PathFrame = class.PathFrame
class3.Girth = class.Girth
class3.Length = class.Length
local color9 = Color3.fromRGB(64, 50, 30)

local function buildPath(state, cfg)
	local emergence = cfg.Emergence
	local below = emergence.Below or { -16, -8 }
	local vectors = { newVector3(0, below[1], 0), newVector3(0, below[2], 0) }
	local difference = (emergence.HeadAngle or 1.047) - emergence.HeadOut[#emergence.HeadOut - 2]
	local difference2 = difference - 2 * math.pi * emergence.Turns
	for i = 0, 10 do
		local fraction = i / 10
		local angle = difference2 + (difference - difference2) * fraction
		local sum = emergence.CoilRadius[1] + (emergence.CoilRadius[2] - emergence.CoilRadius[1]) * fraction ^ 0.8
		table.insert(
			vectors,
			newVector3(math.cos(angle) * sum, 1 + emergence.CoilHeight * fraction, math.sin(angle) * sum)
		)
	end
	for i = 1, #emergence.HeadOut, 3 do
		local angle = difference + emergence.HeadOut[i]
		table.insert(
			vectors,
			newVector3(
				math.cos(angle) * emergence.HeadOut[i + 1],
				emergence.HeadOut[i + 2],
				math.sin(angle) * emergence.HeadOut[i + 1]
			)
		)
	end
	local ppos = {}
	local plen = {}
	local sum = 0
	local lastPpo
	for i = 1, #vectors - 1 do
		local vector = vectors[math.max(i - 1, 1)]
		local vector_2 = vectors[i]
		local vector_3 = vectors[i + 1]
		local vector_4 = vectors[math.min(i + 2, #vectors)]
		for j = 0, 15 do
			local ppo = catmull(vector, vector_2, vector_3, vector_4, j / 16)
			if lastPpo then sum += (ppo - lastPpo).Magnitude end
			table.insert(ppos, ppo)
			table.insert(plen, sum)
			lastPpo = ppo
		end
	end
	sum += (vectors[#vectors] - lastPpo).Magnitude
	table.insert(ppos, vectors[#vectors])
	table.insert(plen, sum)
	state.ppos = ppos
	state.plen = plen
	state.U = sum
	state.u0 = 0
	for i, ppo in ipairs(ppos) do
		if ppo.Y >= 0.5 then
			state.u0 = plen[i]
			return
		end
	end
end

function class3._path(data, y: number)
	if y <= 0 then
		local angle = -y / 2
		return
			data.ppos[1] + newVector3(math.sin(angle) * 2, 0, (1 - math.cos(angle)) * 2),
			newVector3(-math.cos(angle), 0, -math.sin(angle))
	end
	return class._path(data, y)
end

local function secFrame(vector: Vector3, vector_2: Vector3, vector_3: Vector3)
	local vector_4 = vector_2 - vector * vector_2:Dot(vector)
	if vector_4.Magnitude < 0.15 then vector_4 = vector_3 - vector * vector_3:Dot(vector) end
	if vector_4.Magnitude < 0.05 then
		vector_4 = Vector3.xAxis - vector * vector.X
		if vector_4.Magnitude < 0.05 then vector_4 = Vector3.zAxis - vector * vector.Z end
	end
	vector_4 = vector_4.Unit
	return CFrame.fromMatrix(Vector3.zero, vector_4:Cross(vector), vector_4, vector), vector_4
end

function class3.new(cfg, data)
	local pets = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Pets")
	local model = cfg.Model or data.hatch and data.hatch.Model
	local petsModel = pets and type(model) == "string" and pets:FindFirstChild(model)
	if not petsModel or not petsModel:IsA("Model") then
		error("no creature model for " .. tostring(model))
	end
	local rig = cfg.Rig
	if type(rig) ~= "table" or type(rig.Sections) ~= "table" then
		error("Spine driver: no rig data")
	end
	local self = setmetatable({}, class3)
	local lite = data.lite == true
	self.cfg = cfg
	self.rig = rig
	self.isStandIn = false
	self.lite = lite
	local scale = cfg.Scale or 1
	self.S = scale
	local unit = newVector3(data.toCam.X, 0, data.toCam.Z).Unit
	self.F = CFrame.fromMatrix(data.origin, Vector3.yAxis:Cross(unit), Vector3.yAxis, unit)
	self.origin = data.origin
	buildPath(self, cfg)

	local divineCreature = petsModel:Clone()
	divineCreature.Name = "DivineCreature"
	self.model = divineCreature
	self.meshes = {}
	for _, descendant in ipairs(divineCreature:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			if descendant.Transparency < 0.5 then
				descendant.LocalTransparencyModifier = 1
				table.insert(self.meshes, descendant)
			end
		elseif
			descendant:IsA("LuaSourceContainer")
			or descendant:IsA("Sound")
			or descendant:IsA("AnimationController")
			or descendant:IsA("Humanoid")
		then
			descendant:Destroy()
		end
	end
	pcall(function() divineCreature:ScaleTo(scale) end)
	divineCreature:PivotTo(CFrame.new(data.origin))

	local bonesByName = {}
	for _, bone in ipairs(divineCreature:GetDescendants()) do
		if bone:IsA("Bone") and not bonesByName[bone.Name] then bonesByName[bone.Name] = bone end
	end
	local function need(key: string)
		local bone = bonesByName[key]
		if not bone then error("Spine driver: bone missing: " .. tostring(key)) end
		return bone
	end
	local bone = need(rig.Root)
	local chestB = need(rig.Chest)
	local headB = need(rig.Head.Bone)
	self.rootW = bone.WorldCFrame
	local cframe = chestB.CFrame
	local rotation = chestB.WorldCFrame.Rotation
	self.chestB = chestB
	self.chestC = cframe
	self.chestRot = rotation
	local len = #rig.Sections
	local neckFrom = rig.NeckFrom
	self.n = len
	self.neck = neckFrom
	local headLen = rig.Head.Length * scale
	self.headLen = headLen
	self.secs, self.cum = {}, { [0] = 0 }
	local ascension = cfg.Ascension
	local bankFrom = ascension.BankFrom or { 14, 30 }
	local sum = 0
	for i, section in ipairs(rig.Sections) do
		local bone2 = need(section[1])
		local cframe2 = secFrame(
			newVector3(section[8], section[9], section[10]).Unit,
			newVector3(section[5], section[6], section[7]),
			Vector3.yAxis
		)
		local len2 = section[2] * scale
		sum += len2
		self.cum[i] = sum
		local v
		if i <= rig.NeckFrom then
			v = if i == 1 then headB else need(rig.Sections[i - 1][1])
		elseif i < len then
			v = need(rig.Sections[i + 1][1])
		end
		local difference = headLen + sum - len2 / 2
		self.secs[i] = {
			bone = bone2, C = bone2.CFrame, M = cframe2:Inverse() * bone2.WorldCFrame.Rotation, len = len2,
			size = newVector3(section[3] * 2 * scale, section[4] * 2 * scale, len2 * 1.1), childPos =
				if v then v.CFrame.Position else nil,
			bank = (ascension.Bank or 0.6) * DivineFx.smooth((difference - bankFrom[1]) / (bankFrom[2] - bankFrom[1])),
		}
	end
	self.L = cfg.Dimensions and cfg.Dimensions.Length or headLen + sum

	local head = rig.Head
	local headBCFrame = headB.CFrame
	self.headB = headB
	self.headC = headBCFrame
	self.headM = CFrame.lookAt(Vector3.zero, head.Facing, head.Up).Rotation:Inverse() * headB.WorldCFrame.Rotation
	self.jawB = bonesByName[head.Jaw]
	self.headBox, self.antler = head.Box * scale, head.AntlerTip * scale

	local ride = cfg.Ride or {}
	local function mount(childName: string?)
		local attachment = if type(childName) == "string" then divineCreature:FindFirstChild(childName, true) else nil
		if attachment and attachment:IsA("Attachment") then
			for i, sec in ipairs(self.secs) do
				if sec.bone == attachment.Parent then return i, attachment.CFrame end
			end
		end
		return nil, nil
	end
	self.seatK, self.seatC = mount(ride.Attachment)
	if not self.seatK then error("Spine driver: no ride attachment on a section bone") end
	self.gripK, self.gripC = mount(ride.Grip)

	self.fold, self.foldK = {}, -1
	if ride.Fold then
		for _, bone2 in ipairs(ride.Fold.Bones) do
			local bone3 = bonesByName[bone2]
			if bone3 then
				for i, sec in ipairs(self.secs) do
					if sec.bone == bone3.Parent then
						local section = rig.Sections[i]
						local cross = newVector3(section[5], section[6], section[7]):Cross(newVector3(section[8], section[9], section[10]))
						local crossUnit = cross.Unit
						table.insert(self.fold, {
							bone = bone3,
							axis = bone3.WorldCFrame.Rotation:Inverse() * crossUnit,
						})
					end
				end
			end
		end
	end

	self.eyeParts, self.eyeGlows = {}, {}
	local eyes = cfg.Eyes or {}
	for _, childName in ipairs(eyes.Parts or {}) do
		local part = divineCreature:FindFirstChild(childName, true)
		if part and part:IsA("BasePart") then
			table.insert(self.eyeParts, { part = part, color = part.Color })
		end
	end
	for _, key in ipairs(eyes.Glow or {}) do
		local billboardGui = bonesByName[key] and bonesByName[key]:FindFirstChildWhichIsA("BillboardGui")
		if billboardGui then
			billboardGui.Enabled = false
			table.insert(self.eyeGlows, billboardGui)
		end
	end
	local bone2 = if type(eyes.Light) == "string" then bonesByName[eyes.Light] else nil
	self.eyeLight = bone2 and bone2:FindFirstChildWhichIsA("PointLight")
	if self.eyeLight then
		self.eyeLightB = self.eyeLight.Brightness
		self.eyeLight.Brightness = 0
	end

	local highlight = Instance.new("Highlight")
	highlight.FillColor = color8
	highlight.FillTransparency = 1
	highlight.OutlineTransparency = 1
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Enabled = false
	highlight.Parent = divineCreature
	self.hl = highlight

	self.T, self.W, self.box, self.hint = {}, {}, {}, {}
	local u0 = self.u0
	self.tau = 0
	self.uHead = u0
	self.bob = 0
	self.eyeK = -1
	self.shade = -1
	self.visible = false
	self.headJoint = CFrame.new(data.origin)
	self.headCF, self.seatCF, self.gripP = self.headJoint, self.headJoint, data.origin
	divineCreature.Parent = data.parent

	self.g = 1
	local secs = {}
	for i, sec in ipairs(self.secs) do
		secs[i] = { C = sec.C, childPos = sec.childPos, len = sec.len, size = sec.size }
	end
	self.base0 = {
		secs = secs, chestC = self.chestC, headC = self.headC, rootW = self.rootW, headBox = self.headBox, antler = self.antler,
		seatC = self.seatC, gripC = self.gripC, S = scale,
	}
	self:Step(-1, 0, {})
	return self
end

local function scaleCF(cframe: CFrame?, g: number)
	if not cframe then return nil end
	return CFrame.new(cframe.Position * g) * cframe.Rotation
end
function class3:SetGrow(g: number)
	g = math.max(g, 0.05)
	if math.abs(g - (self.g or 1)) < 0.0001 then return end
	self.g = g
	local base0 = self.base0
	pcall(function() self.model:ScaleTo(base0.S * g) end)
	for i, sec in ipairs(self.secs) do
		local sec2 = base0.secs[i]
		sec.C = scaleCF(sec2.C, g)
		sec.childPos = if sec2.childPos then sec2.childPos * g else nil
		sec.len = sec2.len * g
		sec.size = sec2.size * g
	end
	self.chestC = scaleCF(base0.chestC, g)
	self.headC = scaleCF(base0.headC, g)
	self.rootW = CFrame.new(self.origin + (base0.rootW.Position - self.origin) * g) * base0.rootW.Rotation
	self.headBox, self.antler = base0.headBox * g, base0.antler * g
	self.seatC = scaleCF(base0.seatC, g)
	self.gripC = scaleCF(base0.gripC, g)
end
function class3:Grow()
	return self.g or 1
end
function class3:BodyPoint(p: number)
	return self.F * (self:_center(p) * (self.g or 1))
end
function class3:PathFrame(p: number): CFrame
	local position = self:BodyPoint(p)
	local target = self:BodyPoint(math.max(p - 1.5, 0))
	if (target - position).Magnitude < 0.01 then return CFrame.new(position) end
	return CFrame.lookAt(position, target)
end
function class3:Girth()
	return self.cfg.Dimensions.Girth * (self.g or 1)
end

function class3:Bounds()
	local v = Vector3.one * math.huge
	local v2 = Vector3.new(-1, -1, -1) * math.huge
	local function add(position: Vector3, p: number)
		v = v:Min(position - Vector3.one * p)
		v2 = v2:Max(position + Vector3.one * p)
	end
	for i, sec in ipairs(self.secs) do
		local entry = self.box[i]
		if entry then
			add(entry.Position, math.max(sec.size.X, sec.size.Y) * 0.5)
		end
	end
	if self.headCF then
		add(self.headCF.Position, self.headBox.Magnitude * 0.5)
	end
	if v.X == math.huge then return CFrame.new(self.origin), Vector3.one end
	return CFrame.new((v + v2) / 2), v2 - v
end

function class3:Step(tau: number, _: number, options)
	options = options or {}
	local cfg = self.cfg
	local f = self.F
	local secs = self.secs
	local n = self.n
	local t = self.T
	local w = self.W
	local box = self.box
	local hint = self.hint
	local emergence = cfg.Emergence
	local clamp01 = DivineFx.clamp01((tau - emergence.Start) / emergence.Duration)
	self.tau = tau
	self.uHead = self.u0 + (self.U - self.u0) * (1 - (1 - clamp01) ^ 2.4)
	if clamp01 >= 1 then
		self.bob = cfg.Ascension.Bob * math.sin((tau - emergence.Start - emergence.Duration) * 1.1)
	else
		self.bob = 0
	end
	local visible = tau >= emergence.Start - 0.05
	if visible ~= self.visible then
		self.visible = visible
		self.shade, self.eyeK = -1, -1
		for _, mesh in ipairs(self.meshes) do
			mesh.LocalTransparencyModifier = if visible then 0 else 1
		end
	end

	local headLen = self.headLen
	local rotation = f.Rotation
	for i = 0, n do
		local center = self:_center(headLen + self.cum[i])
		t[i] = f * (center * self.g)
		local sec = secs[i]
		if sec then
			local vector3 = newVector3(center.X, 0, center.Z)
			hint[i] = if vector3.Magnitude > 0.5 and sec.bank > 0.001
				then Vector3.yAxis + rotation * vector3.Unit * sec.bank
				else Vector3.yAxis
		end
	end

	local entry = t[self.neck]
	local sum = self.chestRot + entry
	self.chestB.Transform = (self.rootW * self.chestC):Inverse() * sum
	local position = entry
	local v = sum
	local xVector = f.XVector
	local v2
	for i = self.neck, 1, -1 do
		local sec = secs[i]
		local difference = t[i - 1] - position
		local unit = if difference.Magnitude > 0.0001 then difference.Unit else Vector3.yAxis
		local v3, vector = secFrame(-unit, hint[i], xVector)
		xVector = vector
		v2 = v2 or vector
		local sum2 = v3 * sec.M + position
		w[i] = sum2
		sec.bone.Transform = (v * sec.C):Inverse() * sum2
		box[i] = v3 + (position + unit * (sec.len * 0.5))
		position = sum2 * sec.childPos
		v = sum2
	end

	local difference = f * (self:_center(0) * self.g) - position
	local v3 = if difference.Magnitude > 0.001 then difference.Unit else -xVector
	local cframe = CFrame.lookAt(position, position + v3, xVector)
	if options.look and (options.lookW or 0) > 0.001 and (options.look - position).Magnitude > 1 then
		local cframe2 = CFrame.lookAt(position, options.look, xVector)
		local angle = math.acos(math.clamp(cframe.LookVector:Dot(cframe2.LookVector), -1, 1))
		local lookMax = cfg.Head and cfg.Head.LookMax or 0.5
		cframe = cframe:Lerp(cframe2, math.min(options.lookW * 0.7, if angle > 0.001 then lookMax / angle else 1, 1))
	end
	if (options.lift or 0) > 0.001 then
		cframe *= CFrame.Angles(math.rad(12) * options.lift, 0, 0)
	end
	self.headB.Transform = (v * self.headC):Inverse() * (cframe.Rotation * self.headM + position)
	self.headJoint = cframe
	self.headCF = cframe * CFrame.new(0, 0, -headLen * self.g * 0.5)
	if self.jawB then
		local head = cfg.Head or {}
		local jaw = options.jaw or 0
		self.jawB.Transform = CFrame.Angles(rad(head.JawRest or 0) * (1 - jaw) - rad(head.JawOpen or 22) * jaw, 0, 0)
	end

	local v4, v5 = entry, sum
	local v6 = v2 or f.XVector
	for i = self.neck + 1, n do
		local sec = secs[i]
		local difference2 = t[i] - v4
		local unit = if difference2.Magnitude > 0.0001 then difference2.Unit else -Vector3.yAxis
		local v7, vector = secFrame(unit, hint[i], v6)
		v6 = vector
		local sum2 = v7 * sec.M + v4
		w[i] = sum2
		sec.bone.Transform = (v5 * sec.C):Inverse() * sum2
		box[i] = v7 + (v4 + unit * (sec.len * 0.5))
		v4 = if sec.childPos then sum2 * sec.childPos else v4 + unit * sec.len
		v5 = sum2
	end

	local ride = cfg.Ride or {}
	self.seatCF = w[self.seatK] * self.seatC * (ride.Offset or CFrame.new())
	if self.gripK then
		self.gripP = (w[self.gripK] * self.gripC).Position
	else
		self.gripP = (self.seatCF * CFrame.new(-0.4, 1.6, -2.4)).Position
	end
	local fold = ride.Fold
	if fold and #self.fold > 0 then
		local smoothed = DivineFx.smooth((tau - fold.From) / (fold.To - fold.From))
		if math.abs(smoothed - self.foldK) > 0.004 then
			self.foldK = smoothed
			for _, v7 in ipairs(self.fold) do
				v7.bone.Transform = CFrame.fromAxisAngle(v7.axis, rad(fold.Angle) * smoothed)
			end
		end
	end

	local shade = visible and options.shade or 0
	if math.abs(shade - self.shade) > 0.02 or shade == 0 and self.shade ~= 0 then
		self.shade = shade
		self.hl.FillTransparency = 1 - shade
		self.hl.Enabled = shade > 0.02
	end
	local eyes = visible and options.eyes or 0
	if math.abs(eyes - self.eyeK) > 0.03 or eyes == 0 and self.eyeK ~= 0 then
		self.eyeK = eyes
		for _, eyePart in ipairs(self.eyeParts) do
			eyePart.part.Color = color9:Lerp(eyePart.color, eyes)
		end
		for _, eyeGlow in ipairs(self.eyeGlows) do
			eyeGlow.Enabled = eyes > 0.45
		end
		if self.eyeLight then self.eyeLight.Brightness = self.eyeLightB * eyes end
	end
end

function class3:SeatCF()
	return self.seatCF
end
function class3:HeadCF()
	return self.headCF
end
function class3:GripPoint()
	return self.gripP
end
function class3:FootPoint(kind: string)
	local ride = self.cfg.Ride or {}
	local sign = if kind == "Left" then -1 else 1
	return self.seatCF
		* (newVector3(sign * (ride.FootSpread or 0.95), 0, sign * (ride.FootStagger or 0.45)) * (self.g or 1))
end
function class3:HeroPoints(value: number?)
	local headJoint = self.headJoint
	local product = self.headLen * (self.g or 1)
	local antler = self.antler
	local positions = {
		headJoint * newVector3(0, -0.12 * product, -product),
		headJoint * newVector3(antler.X, antler.Y, antler.Z),
		headJoint * newVector3(-antler.X, antler.Y, antler.Z),
		headJoint * newVector3(0, -0.4 * product, -0.3 * product),
	}
	local y = self.origin.Y + 0.4
	for i = 2, math.max(2, math.floor(self.n * (value or 1))), 3 do
		local entry = self.box[i]
		if entry and y < entry.Position.Y then table.insert(positions, entry.Position) end
	end
	return positions
end

function class3:Occluded(vector3: Vector3, vector3_2: Vector3): boolean
	local headBox = self.headBox
	if DivineFx.segHitsBox(
		self.headJoint * CFrame.new(0, 0.1 * headBox.Y, -headBox.Z * 0.5),
		headBox,
		vector3,
		vector3_2,
		0.9
	) then
		return true
	end
	for i = 1, math.min(14, self.n) do
		if
			i ~= self.seatK
			and i ~= self.seatK + 1
			and self.box[i]
			and DivineFx.segHitsBox(self.box[i], self.secs[i].size, vector3, vector3_2, 0.9)
		then
			return true
		end
	end
	return false
end
function class3:Trigger(_: string) end
function class3:Destroy()
	if self.model then
		self.model:Destroy()
		self.model = nil
	end
end

function DivineCreature.new(p, data)
	if p and p.Driver == "Spine" then
		local success, result = pcall(class3.new, p, data)
		if success and result then return result end
		warn("[DivineCreature] spine creature unavailable, using the temporary stand-in:", result)
	end
	if p and p.Driver == "Rigged" then
		local success, result = pcall(class2.new, p, data)
		if success and result then return result end
		warn("[DivineCreature] rigged creature unavailable, using the temporary stand-in:", result)
	end
	return class.new(if p and p.Driver == "StandIn" then p else DivineCineConfig.StandIn, data)
end

return DivineCreature