local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ThrowMath = require(Shared:WaitForChild("ThrowMath"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local FlightEncounterConfig = require(Shared:WaitForChild("FlightEncounterConfig"))

local FlightEncounter = {}
FlightEncounter.__index = FlightEncounter

local function sm(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * value * (value * (value * 6 - 15) + 10)
end
local function smI(value: number)
	value = math.clamp(value, 0, 1)
	return value ^ 4 * (value * (value - 3) + 2.5)
end

local function ss(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - value * 2)
end

function FlightEncounter.Build(traj, data)
	if not FlightEncounterConfig.Active() then return nil end
	local duration = traj and traj.Duration
	if type(duration) ~= "number" or duration ~= duration or duration < FlightEncounterConfig.MinDuration then
		return nil
	end
	local self = setmetatable({}, FlightEncounter)
	self.traj = traj
	self.D = duration
	local clientTarget = data.ClientTarget or data.Ground or traj.Ground
	self.center = clientTarget

	local position = ThrowMath.Position(traj, 0)
	local position2 = ThrowMath.Position(traj, duration)
	self.flatLen = math.max(1, Vector3.new(position2.X - position.X, 0, position2.Z - position.Z).Magnitude)
	self.descLen = math.max(
		4,
		math.min(FlightEncounterConfig.DescentLength, self.flatLen * FlightEncounterConfig.DescentMaxFraction)
	)
	self.H = math.clamp(
		math.min(
			self.descLen * FlightEncounterConfig.DescentSlope,
			(traj.Peak or 0) * FlightEncounterConfig.HeightBoost
		),
		FlightEncounterConfig.HeightBoostMin,
		FlightEncounterConfig.HeightBoostMax
	)
	local pos = self:Pos(0)
	local vector3 = Vector3.new(clientTarget.X - pos.X, 0, clientTarget.Z - pos.Z)
	self.fwd = if vector3.Magnitude > 1 then vector3.Unit else Vector3.new(0, 0, -1)
	self.right = self.fwd:Cross(Vector3.yAxis).Unit

	local maxDistance = math.min(
		FlightEncounterConfig.EncounterDistance,
		(clientTarget - pos).Magnitude * FlightEncounterConfig.EncounterFractionShort
	)
	local v = duration * 0.6
	local currentDuration = duration
	while currentDuration > duration * 0.25 do
		if (self:Pos(currentDuration) - clientTarget).Magnitude >= maxDistance then
			v = currentDuration
			break
		end

		currentDuration -= 0.003
	end

	local slowRate = FlightEncounterConfig.SlowRate
	local finalRate = FlightEncounterConfig.FinalRate
	local easeIn = FlightEncounterConfig.EaseIn
	local sum = duration + FlightEncounterConfig.ExtraTime
	local slowTime = FlightEncounterConfig.SlowTime()
	local state
	for _ = 1, 10 do
		local min = math.min(v + slowRate * slowTime, duration - 0.01)
		local difference = duration - min
		local eo = FlightEncounterConfig.EaseOut
		local v2 = (difference - (slowRate + finalRate) * 0.5 * eo) / finalRate
		if v2 < 0 then
			eo = 2 * difference / (slowRate + finalRate)
			v2 = 0
		end
		local t1 = sum - easeIn - slowTime - eo - v2
		if t1 > 0.05 then
			local ratio = (v - slowRate * easeIn * 0.5) / (t1 + easeIn * 0.5)
			if t1 >= 0.3 * sum and ratio <= FlightEncounterConfig.MaxFastRate and ratio >= 0.7 then
				state = { k = ratio, r = slowRate, kf = finalRate, Ei = easeIn, Eo = eo, S = slowTime, t1 = t1 }

				break
			end
		end
		slowTime *= 0.82
	end
	if not state then return nil end
	state.t2 = state.t1 + state.Ei
	state.t3 = state.t2 + state.S
	state.t4 = state.t3 + state.Eo
	state.u1 = state.k * state.t1
	state.u2 = state.u1 + state.Ei * (state.k + state.r) * 0.5
	state.u3 = state.u2 + state.r * state.S
	state.u4 = state.u3 + state.Eo * (state.r + state.kf) * 0.5
	self.p = state
	self.released = false
	self:_makeEggs(data, pos)
	local currentCamera = Workspace.CurrentCamera
	if currentCamera then
		local flightEncounterGrade = Instance.new("ColorCorrectionEffect")
		flightEncounterGrade.Name = "FlightEncounterGrade"
		flightEncounterGrade.Parent = currentCamera
		self.cc = flightEncounterGrade
	end
	return self
end

function FlightEncounter:Pos(value: number)
	local traj = self.traj
	value = math.clamp(value, 0, traj.Duration)
	local progress = math.clamp(ThrowMath.Progress(traj, value), 0, 1)
	local product = ss(progress / FlightEncounterConfig.RiseFraction) * ss((1 - progress) * self.flatLen / self.descLen)
	return ThrowMath.Position(traj, value) + Vector3.yAxis * (self.H * product)
end

function FlightEncounter:CFrameAt(value: number)
	local d = self.D
	local position = self:Pos(value)
	local value2 = math.max(0, value - 0.004)
	local value3 = math.min(d, value + 0.004)
	local offset = self:Pos(value3) - self:Pos(value2)
	if offset.Magnitude < 0.0001 then return ThrowMath.CFrameAt(self.traj, value) end
	return CFrame.lookAt(position, position + offset, Vector3.yAxis)
end

function FlightEncounter:U(p: number)
	local p2 = self.p
	if p <= 0 then return 0, p2.k end
	if p < p2.t1 then return p2.k * p, p2.k end
	if p < p2.t2 then
		local value = (p - p2.t1) / p2.Ei
		return p2.u1 + p2.Ei * (p2.k * value - (p2.k - p2.r) * smI(value)), p2.k + (p2.r - p2.k) * sm(value)
	elseif p < p2.t3 then
		return p2.u2 + p2.r * (p - p2.t2), p2.r
	end
	if p < p2.t4 then
		local value = (p - p2.t3) / p2.Eo
		return p2.u3 + p2.Eo * (p2.r * value + (p2.kf - p2.r) * smI(value)), p2.r + (p2.kf - p2.r) * sm(value)
	end
	return math.min(self.D, p2.u4 + p2.kf * (p - p2.t4)), p2.kf
end

function FlightEncounter:EndTime()
	local p = self.p
	return p.t4 + math.max(0, self.D - p.u4) / p.kf
end

function FlightEncounter:Release(t3: number)
	local p = self.p
	if self.released or t3 < p.t2 or t3 >= p.t3 then return end
	self.released = true
	p.u3 = p.u2 + p.r * (t3 - p.t2)
	p.t3 = t3
	p.t4 = t3 + p.Eo
	p.u4 = p.u3 + p.Eo * (p.r + p.kf) * 0.5
end

function FlightEncounter:CameraWeight(p: number)
	local p2 = self.p
	local clamped = math.max(0, p2.t1 - FlightEncounterConfig.CameraLead)
	return sm((p - clamped) / math.max(0.05, p2.t2 - clamped))
end

function FlightEncounter:SlowWeight(p: number): number
	local p2 = self.p
	local _, v = self:U(p)
	if p2.t3 <= p then return math.clamp((p2.kf - v) / math.max(0.01, p2.kf - p2.r), 0, 1) end
	return math.clamp((p2.k - v) / math.max(0.01, p2.k - p2.r), 0, 1)
end

function FlightEncounter:CameraShot(p: number, vector3: Vector3)
	local cameraWeight = self:CameraWeight(p)
	if cameraWeight <= 0 then return nil, 0, 0 end
	local sum = self.center + Vector3.new(0, 1.6, 0)
	local position = vector3
		- self.fwd * FlightEncounterConfig.CameraBack
		+ Vector3.yAxis * FlightEncounterConfig.CameraUp
		+ self.right * FlightEncounterConfig.CameraSide
	local target = vector3:Lerp(sum, FlightEncounterConfig.CameraLookEggs)
	return CFrame.lookAt(position, target), FlightEncounterConfig.CameraFov * cameraWeight, cameraWeight
end

function FlightEncounter:_makeEggs(data, _: Vector3)
	local worldEggsV2 = ReplicatedStorage:FindFirstChild("WorldEggsV2") or ReplicatedStorage:FindFirstChild("WorldEggs")
	if not worldEggsV2 then return end
	local id = type(data.Hatch) == "table" and data.Hatch.WorldId or nil
	if not id then
		local zoneAtDistance = ZoneConfig.GetZoneAtDistance(data.Distance or 0)
		id = zoneAtDistance and zoneAtDistance.Id
	end
	local model = worldEggsV2:FindFirstChild(tostring(id) .. "_Egg") or worldEggsV2:FindFirstChild("Meadow_Egg")
	if not model or not model:IsA("Model") then return end
	local flightEncounterEggs = Instance.new("Folder")
	flightEncounterEggs.Name = "FlightEncounterEggs"
	flightEncounterEggs.Parent = Workspace:FindFirstChild("Effects") or Workspace
	self.folder = flightEncounterEggs
	local y = (data.Ground or self.center).Y
	local eggStrike = data.EggStrike

	local slots = {}
	local vector3

	if type(eggStrike) == "table" and typeof(eggStrike.pivot) == "CFrame" then
		vector3 = Vector3.new(eggStrike.pivot.Position.X, y, eggStrike.pivot.Position.Z)
	else
		vector3 = Vector3.new(self.center.X, y, self.center.Z)
		table.insert(slots, { off = 0, hover = 0, bob = 0.12, centre = true })
	end
	local product = FlightEncounterConfig.EggSpacing * FlightEncounterConfig.EggScale
	for _, v in ipairs({ -1, 1 }) do
		table.insert(slots, {
			off = v * product,
			hover = FlightEncounterConfig.EggHover,
			bob = FlightEncounterConfig.EggBob,
		})
	end
	for i, slot in ipairs(slots) do
		local clone = model:Clone()
		for _, descendant in ipairs(clone:GetDescendants()) do
			if descendant:IsA("LuaSourceContainer") then
				descendant:Destroy()
			elseif descendant:IsA("BasePart") then
				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.CanQuery = false
				descendant.CanTouch = false
				descendant.LocalTransparencyModifier = 1
			end
		end
		clone:ScaleTo(clone:GetScale() * FlightEncounterConfig.EggScale)
		local cframe, size = clone:GetBoundingBox()
		slot.lift = clone:GetPivot().Position.Y - (cframe.Position.Y - size.Y / 2)
		slot.base = vector3 + self.right * slot.off
		slot.phase = i * 1.9
		slot.model = clone
		slot.parts = {}
		for _, part in ipairs(clone:GetDescendants()) do
			if part:IsA("BasePart") then table.insert(slot.parts, part) end
		end
		clone:PivotTo(CFrame.new(slot.base + Vector3.yAxis * (slot.lift - 2)))
		clone.Parent = flightEncounterEggs
	end
	self.slots = slots
	self.eggAlpha = 0
end

function FlightEncounter:Update(p: number)
	local p2 = self.p
	if self.cc then
		local slowWeight = self:SlowWeight(p)
		self.cc.Saturation = -FlightEncounterConfig.SlowDesaturate * slowWeight
		self.cc.Contrast = FlightEncounterConfig.SlowContrast * slowWeight
	end
	if not self.slots then return end
	local eggAlpha = sm((p - math.max(0, p2.t1 - FlightEncounterConfig.CameraLead)) / FlightEncounterConfig.EggFadeIn)
	local now = os.clock()
	for _, slot in ipairs(self.slots) do
		local model = slot.model
		if model and model.Parent then
			local difference = slot.lift
				+ slot.hover
				+ slot.bob * math.sin(now * 2.6 + slot.phase)
				- (1 - eggAlpha) * 2.2
			local v = math.sin(now * 0.9 + slot.phase) * 0.35
			local rz = (slot.centre and 0.02 or 0.07) * math.sin(now * 1.7 + slot.phase)
			model:PivotTo(
				CFrame.new(slot.base + Vector3.yAxis * difference)
					* CFrame.Angles(0, math.atan2(-self.fwd.X, -self.fwd.Z) + v, rz)
			)
			if eggAlpha ~= self.eggAlpha then
				for _, part in ipairs(slot.parts) do
					part.LocalTransparencyModifier = 1 - eggAlpha
				end
			end
		end
	end
	self.eggAlpha = eggAlpha
end

function FlightEncounter:OnLanded()
	if self.cc then
		self.cc:Destroy()
		self.cc = nil
	end
	local slots = self.slots
	self.slots = nil
	if not slots then return end
	local folder = self.folder
	task.spawn(function()
		local startTime = os.clock()
		local scales = {}
		for _, slot in ipairs(slots) do
			if slot.centre and slot.model then
				slot.model:Destroy()
				slot.model = nil
			end
			if slot.model then scales[slot] = slot.model:GetScale() end
		end
		while os.clock() - startTime < 0.22 do
			local remaining = 1 - sm((os.clock() - startTime) / 0.22)
			for k, scale in pairs(scales) do
				if k.model and k.model.Parent then
					k.model:ScaleTo(math.max(0.02, scale * remaining))
				end
			end
			task.wait()
		end
		if folder then folder:Destroy() end
	end)
	self.folder = nil
end

function FlightEncounter:Destroy()
	if self.cc then
		self.cc:Destroy()
		self.cc = nil
	end
	if self.folder then
		self.folder:Destroy()
		self.folder = nil
	end
	self.slots = nil
end

return FlightEncounter