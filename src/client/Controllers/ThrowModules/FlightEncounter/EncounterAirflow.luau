local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EncounterVfxAssets = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EncounterVfxAssets"))

local EncounterAirflow = {}
EncounterAirflow.__index = EncounterAirflow

local color = Color3.fromRGB(14, 24, 66)
local color2 = Color3.fromRGB(40, 62, 140)
local color3 = Color3.fromRGB(170, 204, 255)
local color4 = Color3.fromRGB(248, 251, 255)
local v = { FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot }
local list = {
	{ d = 0, s = 1, sheets = 4 },
	{ d = 0.28, s = 0.75, sheets = 2 },
	{ d = 0.56, s = 0.55 },
	{ d = 0.84, s = 0.35 },
}

local function sm(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * value * (value * (value * 6 - 15) + 10)
end
local function NS(list): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], math.clamp(item[2], 0, 1)))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function SZ(list): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], math.max(0, item[2])))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function CS(list): ColorSequence
	local colorSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(item[1], item[2]))
	end
	return ColorSequence.new(colorSequenceKeypoints)
end
local function nz(p: number, p2: number): number
	return math.sin(p * 2.3 + p2) * 0.5 + math.sin(p * 3.7 + p2 * 2.1) * 0.3 + math.sin(p * 6.1 + p2 * 3.3) * 0.2
end

local flag = false
task.spawn(function()
	local decals = {}
	for _, texture in ipairs({ EncounterVfxAssets.Aura3, EncounterVfxAssets.Flame3 }) do
		local decal = Instance.new("Decal")
		decal.Texture = texture
		table.insert(decals, decal)
	end
	for _ = 1, 25 do
		local flag2 = true
		pcall(function()
			game:GetService("ContentProvider"):PreloadAsync(decals, function(_, assetFetchStatus)
				if assetFetchStatus ~= Enum.AssetFetchStatus.Success then flag2 = false end
			end)
		end)
		if flag2 then
			flag = true
			return
		end
		task.wait(1.5)
	end
	warn("[EncounterAirflow] textures did not load: the airflow stays hidden")
end)

EncounterAirflow.Settings = {
	Radius = 1.6,
	ShaftK = 2,
	SheetRate = 3.2,
	BuildSpeed = 0.6,
	BuildSize = 0.35,
	BuildRate = 0.7,
	FormTime = 0.8,
	Tau = 0.035,
}
local build

function EncounterAirflow.new(p: number)
	local self = setmetatable({}, EncounterAirflow)
	local success, result = pcall(build, self, p)
	if not success then
		if self.folder then
			self.folder:Destroy()
			self.folder = nil
		end
		error(result)
	end
	return self
end

function build(state, p: number)
	local settings = EncounterAirflow.Settings
	local clamped = math.clamp(p / 2.9, 0.8, 1.8)
	local r = settings.Radius * math.sqrt(clamped)
	state.R = r
	state.shaft = p * settings.ShaftK
	local encounterAirflow = Instance.new("Folder")
	encounterAirflow.Name = "EncounterAirflow"
	encounterAirflow.Parent = Workspace:FindFirstChild("Effects") or Workspace
	state.folder = encounterAirflow
	local function part(name)
		local part2 = Instance.new("Part")
		part2.Name = name
		part2.Anchored = true
		part2.CanCollide = false
		part2.CanQuery = false
		part2.CanTouch = false
		part2.CastShadow = false
		part2.Transparency = 1
		part2.Size = Vector3.new(0.2, 0.2, 0.2)
		part2.CFrame = CFrame.identity
		part2.Parent = encounterAirflow
		return part2
	end
	local part2 = part("Root")
	state.em = {}
	local function emitter(parent, p, base, layer, size, st)
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Rate = 0
		particleEmitter.LightInfluence = 0
		if p.flip then
			p.flip = nil
			for k, v2 in pairs(v) do
				particleEmitter[k] = v2
			end
		end
		for k, v2 in pairs(p) do
			particleEmitter[k] = v2
		end
		particleEmitter.Size = SZ(size)
		particleEmitter.Parent = parent
		table.insert(state.em, { e = particleEmitter, base = base, layer = layer, size = size, st = st })
		return particleEmitter
	end
	state.st = {}
	for i, item in ipairs(list) do
		local s = item.s
		local st = { d = item.d, s = s, part = part("Station" .. i), sheets = {}, ph = (i - 1) * math.pi / 2 + 0.4 }

		local function aura(data)
			emitter(st.part, {
				Texture = EncounterVfxAssets.Aura3, LockedToPart = true, Speed = NumberRange.new(0), LightEmission = data.le,
				Brightness = data.bright, Color = data.color, ZOffset = -r * data.z * (0.6 + 0.4 * s),
				Transparency = NS({
					{ 0, 1 },
					{ 0.3, data.alpha },
					{ 0.7, data.alpha + (1 - data.alpha) * 0.25 },
					{ 1, 1 },
				}),
				Lifetime = NumberRange.new(data.life * 0.85, data.life * 1.15), Rotation = NumberRange.new(0, 360),
				RotSpeed = NumberRange.new(-data.spin, data.spin), Shape = Enum.ParticleEmitterShape.Box,
			}, 2.1 / data.life, data.layer, { { 0, r * data.size * s * 0.9 }, { 1, r * data.size * s * 1.08 } }, st)
		end
		aura({
			layer = "aura", size = 1.9, alpha = 0.3, life = 0.95, le = 0.3, bright = 1.15, z = 1, spin = 14,
			color = CS({ { 0, color4 }, { 0.45, color3 }, { 1, color2 } }),
		})
		if i <= 2 then
			aura({
				layer = "backing", size = 2.4, alpha = 0.3, life = 1.1, le = 0, bright = 1, z = 1.35, spin = 9,
				color = CS({ { 0, color2 }, { 0.5, color }, { 1, color } }),
			})
		end
		if i == 1 then
			aura({
				layer = "inner", size = 1.3, alpha = 0.38, life = 0.7, le = 0.4, bright = 1.2, z = 0, spin = 20,
				color = CS({ { 0, color4 }, { 0.6, color4:Lerp(color3, 0.5) }, { 1, color3 } }),
			})
		end
		local sheets = item.sheets or 0
		for j = 1, sheets do
			local attachment = Instance.new("Attachment")
			attachment.Parent = part2
			emitter(attachment, {
				flip = true, Texture = EncounterVfxAssets.Flame3, Orientation = Enum.ParticleOrientation.VelocityParallel, LightEmission = 0.2,
				Brightness = 1.2,
				EmissionDirection = Enum.NormalId.Top,
				Color = CS({ { 0, color4 }, { 0.5, color3 }, { 1, color2 } }),
				Transparency = NS({ { 0, 1 }, { 0.12, 0.1 }, { 0.6, 0.28 }, { 1, 1 } }),
				Lifetime = NumberRange.new(0.7, 0.9), Speed = NumberRange.new(2.6 * r, 3.4 * r), SpreadAngle = Vector2.new(14, 14), Drag = 0.9,
				Rotation = NumberRange.new(-8, 8),
				ZOffset = -0.35,
			}, settings.SheetRate * (0.4 + 0.6 * s), "sheet", {
				{ 0, r * 1.1 * s },
				{ 0.35, r * 1.9 * s },
				{ 1, r * 2.2 * s },
			}, st)
			table.insert(st.sheets, { a = attachment, side = (j - 1) / sheets * 2 * math.pi })
		end
		table.insert(state.st, st)
	end
	state.t = 0
end

function EncounterAirflow:Place(
	tip: Vector3,
	vector3: Vector3?,
	lookVector: Vector3,
	value: number,
	value2: number?,
	amount: number,
	value3: number?
)
	if not self.folder or not self.folder.Parent then return end
	local settings = EncounterAirflow.Settings
	self.t += amount
	local t = self.t

	local unit = if vector3 and vector3.Magnitude > 0.05 then vector3.Unit else lookVector.Unit
	if self.f then
		local lerped = self.f:Lerp(unit, 1 - math.exp(-amount / settings.Tau))
		self.f = if lerped.Magnitude > 0.001 then lerped.Unit else unit
	else
		self.f = unit
	end
	local f = self.f
	local lookVectorUnit = lookVector.Unit
	local cross = lookVectorUnit:Cross(Vector3.yAxis)
	local vector = if cross.Magnitude > 0.001 then cross.Unit else self.a or Vector3.xAxis
	self.a = vector
	local unit2 = vector:Cross(lookVectorUnit).Unit
	local r = self.R

	local clamped = math.clamp(value, 0, 1)
	local clamped2 = math.clamp(value3 or 0, 0, 1)
	local v = if value < 0 then 0 else 1
	local product = v * (sm(clamped) ^ 1.3 * 0.75 + 0.25)
	local sizeK = (product * 0.4 + 0.6) * (1 + settings.BuildSize * clamped2)
	local v2 = v * product * (1 + settings.BuildRate * clamped2)
	local v3 = (product * 0.3 + 0.7) * (1 + settings.BuildSpeed * clamped2)
	local v4, remaining = 0.5, 1
	if value2 then
		local clamped3 = math.clamp(value2, 0, 1.6)
		local product2 = sm(clamped3 / 0.08) * (1 - sm((clamped3 - 0.08) / 0.2))
		sizeK *= product2 * 0.15 + 1
		remaining = 1 - sm((clamped3 - 0.08) / 0.2)
		v4 = 0.5 - sm(clamped3 / 0.3) * 0.35
		v2 = math.max(v2, 1)
		v3 *= sm(clamped3 / 0.25) * 0.6 + 1
	end

	local gate = if flag then 1 else 0

	for i, v5 in ipairs(self.st) do
		local position = tip - lookVectorUnit * (v5.d * self.shaft)
		v5.part.CFrame = CFrame.new(position)
		for _, sheet in ipairs(v5.sheets) do
			local angle = v5.ph + sheet.side + nz(t * 0.7, i * 1.9 + sheet.side) * 0.25
			local sum = vector * math.cos(angle) + unit2 * math.sin(angle)
			local unitCross = lookVectorUnit:Cross(sum)
			local position2 = position + sum * (0.3 * r * v5.s)
			local unit3 = (-f * 0.85 + unitCross * v4 + sum * 0.18).Unit
			local cross2 = unit3:Cross(f)
			local v6 = if cross2.Magnitude > 0.001 then cross2.Unit else vector
			sheet.a.CFrame = CFrame.fromMatrix(position2, v6, unit3)
		end
	end

	local v5 = math.floor(sizeK * 40 + 0.5) / 40
	if v5 ~= self.q then
		self.q = v5
		for _, v6 in ipairs(self.em) do
			local list = {}
			for _, v7 in ipairs(v6.size) do
				table.insert(list, { v7[1], v7[2] * v5 })
			end
			v6.e.Size = SZ(list)
		end
	end

	local qs = math.floor(v3 * 20 + 0.5) / 20
	if qs ~= self.qs then
		self.qs = qs
		local numberRange = NumberRange.new(2.6 * r * qs, 3.4 * r * qs)
		for _, v6 in ipairs(self.em) do
			if v6.layer == "sheet" then v6.e.Speed = numberRange end
		end
	end

	local currentCamera = Workspace.CurrentCamera
	if currentCamera then
		local dot = math.abs(f:Dot((tip - currentCamera.CFrame.Position).Unit))
		local rot = (1 - sm((dot - 0.35) / 0.5)) * 90
		if not self.rot or math.abs(rot - self.rot) > 3 then
			self.rot = rot
			local numberRange = NumberRange.new(rot - 8, rot + 8)
			for _, v6 in ipairs(self.em) do
				if v6.layer == "sheet" then v6.e.Rotation = numberRange end
			end
		end
	end
	local v6 = nz(t * 1.2, 0.6) * 0.1 + 1
	for _, v7 in ipairs(self.em) do
		local v8 = if v7.layer == "sheet" then v2 * v6 elseif v7.layer == "inner" then v else v * (product * 0.5 + 0.5)
		v7.e.Rate = gate * v7.base * v8 * remaining
	end
	self.last = { tip = tip, I = product, sizeK = sizeK, gate = gate }
end

function EncounterAirflow:Update(
	cframe: CFrame,
	p: number,
	value: number,
	value2: number?,
	amount: number,
	value3: number?,
	vector3: Vector3?
)
	local lookVector = cframe.LookVector
	self:Place(cframe.Position + lookVector * p, vector3, lookVector, value, value2, amount, value3)
end

function EncounterAirflow:Destroy()
	if self.folder then
		self.folder:Destroy()
		self.folder = nil
	end
end

return EncounterAirflow