local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local AdminEventConfig = require(Shared:WaitForChild("AdminEventConfig"))
local RaidTerraceLayout = require(Shared:WaitForChild("RaidTerraceLayout"))
local SpearVFXKit = require(Shared:WaitForChild("SpearVFXKit"))

local Raid = AdminEventConfig.Raid

local ns, cs = SpearVFXKit.ns, SpearVFXKit.cs
local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smoother(p)
	p = clamp01(p)
	return p * p * p * (p * (p * 6 - 15) + 10)
end
local function lerp(a, b, t)
	return a + (b - a) * t
end

local color = Color3.fromRGB(255, 222, 150)
local color2 = Color3.fromRGB(255, 251, 236)
local color3 = Color3.fromRGB(255, 168, 84)
local color4 = Color3.fromRGB(255, 232, 176)

local color5 = Color3.fromRGB(255, 196, 88)

local RaidArena = {}
RaidArena.__index = RaidArena

function RaidArena.new(raid)
	local self = setmetatable({}, RaidArena)
	self.raid = raid
	self.session = raid.session
	self.egg = raid.egg
	self.center = raid.center
	self.folder = Instance.new("Folder")
	self.folder.Name = "AdminRaidArenaFx"
	self.folder.Parent = raid.folder
	self.hidden = {}
	self.plates = {}
	self.active = {}
	self.lifted = {}
	self.stage = 0
	self.top = tonumber(self.session.state and self.session.state.RaidTop)
	self:_hideAmbient()
	self:_eggCollide(true)
	if self.egg and self.top then
		self:_buildPlates()
		self:_buildTrim()
		self:_buildAura()
		self:_buildRiseFx()
	end
	return self
end

local function hideTree(p, instance)
	local function one(instance)
		if instance:IsA("BasePart") or instance:IsA("Decal") or instance:IsA("Texture") then
			table.insert(p.hidden, { instance, "LocalTransparencyModifier", instance.LocalTransparencyModifier })
			instance.LocalTransparencyModifier = 1
		elseif
			instance:IsA("ParticleEmitter")
			or instance:IsA("Beam")
			or instance:IsA("Trail")
			or instance:IsA("Light")
			or instance:IsA("BillboardGui")
			or instance:IsA("SurfaceGui")
		then
			table.insert(p.hidden, { instance, "Enabled", instance.Enabled })
			instance.Enabled = false
		end
	end
	one(instance)
	for _, descendant in ipairs(instance:GetDescendants()) do
		one(descendant)
	end
end

function RaidArena:_hideAmbient()
	local center = self.center
	if not center then return end

	local zones = Workspace:FindFirstChild("Zones")
	if zones then
		for _, child in ipairs(zones:GetChildren()) do
			local decorEggs = child:FindFirstChild("DecorEggs")
			if decorEggs then
				for _, child2 in ipairs(decorEggs:GetChildren()) do
					local success, result = pcall(function() return child2:GetPivot() end)
					if success and (result.Position - center).Magnitude < 1600 then
						hideTree(self, child2)
					end
				end
			end
		end
	end

	if zones then
		for _, child in ipairs(zones:GetChildren()) do
			local scenery = child:FindFirstChild("Scenery")
			local floorDecor = scenery and scenery:FindFirstChild("FloorDecor")
			if floorDecor then
				for _, part in ipairs(floorDecor:GetDescendants()) do
					if
						part:IsA("BasePart")
						and part.Name ~= "FD_sectionLine"
						and Vector3.new(part.Position.X - center.X, 0, part.Position.Z - center.Z).Magnitude < 60
						and math.abs(part.Position.Y - center.Y) < 60
					then
						hideTree(self, part)
					end
				end
			end
		end
	end

	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui then
		for _, descendant in ipairs(playerGui:GetDescendants()) do
			if (descendant:IsA("SurfaceGui") or descendant:IsA("BillboardGui")) and descendant.Enabled then
				local adornee = descendant.Adornee
				if adornee and adornee:IsA("BasePart") and (adornee.Position - center).Magnitude < 260 then
					table.insert(self.hidden, { descendant, "Enabled", true })
					descendant.Enabled = false
				end
			end
		end
	end
	for _, child in ipairs(Workspace:GetChildren()) do
		if child.Name:find("Leaderboard") then
			local success, result = pcall(function() return child:GetPivot() end)
			if success and (result.Position - center).Magnitude < 260 then hideTree(self, child) end
		end
	end
	local celestial = zones and zones:FindFirstChild("Celestial")
	if celestial then
		for _, descendant in ipairs(celestial:GetDescendants()) do
			if descendant.Name:find("Leaderboard") and (descendant:IsA("Model") or descendant:IsA("BasePart")) then
				hideTree(self, descendant)
			end
		end
	end
end

function RaidArena:_eggCollide(flag: boolean)
	if not self.egg then return end
	for _, part in ipairs(self.egg:GetDescendants()) do
		if part:IsA("BasePart") and part.Transparency < 0.5 and flag and part.CanCollide == false then
			self.collided = self.collided or {}
			table.insert(self.collided, part)
			part.CanCollide = true
		end
	end

	if not flag then
		for _, part in ipairs(self.collided or {}) do
			pcall(function() part.CanCollide = false end)
		end
		self.collided = nil
	end
end

function RaidArena:_buildPlates()
	local egg = self.egg
	local center = self.center
	local shell = egg:FindFirstChild("Shell", true)
	if not shell then return end
	local filterDescendantsInstances = {}
	for _, part in ipairs(egg:GetDescendants()) do
		if part:IsA("BasePart") and part.Transparency < 1 then
			table.insert(filterDescendantsInstances, part)
		end
	end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local fwd = self.session.p2 and self.session.p2.eggInfo and self.session.p2.eggInfo.fwd or Vector3.zAxis

	local list = {}
	local v = Raid.BandLow + 0.81
	while v <= Raid.BandHigh - 0.81 + 0.01 do
		table.insert(list, v)
		v += 1.7000000000000002
	end

	local plates = {}
	for row, item in ipairs(list) do
		for i = 0, 48 do
			local v2 = (i + row % 2 * 0.5) / 49 * math.pi * 2
			local cframe = CFrame.fromAxisAngle(Vector3.yAxis, v2) * fwd
			local origin = Vector3.new(center.X, self.top + item, center.Z) + cframe * 32
			local raycastResult = Workspace:Raycast(origin, -cframe * 32, raycastParams)
			if raycastResult and raycastResult.Instance == shell then
				local vector = raycastResult.Normal
				if math.abs(vector.Y) > 0.55 then vector = cframe end
				vector = Vector3.new(vector.X, vector.Y * 0.4, vector.Z).Unit
				local pos = raycastResult.Position + vector * 0.07
				local shellPlate = Instance.new("Part")
				shellPlate.Name = "ShellPlate"
				shellPlate.Anchored = true
				shellPlate.CanCollide = false
				shellPlate.CanQuery = false
				shellPlate.CanTouch = false
				shellPlate.CastShadow = false
				shellPlate.Material = Enum.Material.Neon
				shellPlate.Color = color
				shellPlate.Size = Vector3.new(2.3, 1.62, 0.06)
				shellPlate.CFrame = CFrame.lookAt(pos, pos + vector)
				shellPlate.Transparency = 1

				local hex = Instance.new("Texture")
				hex.Name = "Hex"
				hex.Texture = "rbxassetid://73680798765879"
				hex.Face = Enum.NormalId.Front
				hex.StudsPerTileU = 2.4
				hex.StudsPerTileV = 2.4
				hex.OffsetStudsU = i * 0.7 % 2.4
				hex.Color3 = color5
				hex.Transparency = 1
				hex.Parent = shellPlate
				shellPlate.Parent = self.folder
				local flag = row == 1 or row == #list
				local difference = math.abs((v2 + math.pi) % (2 * math.pi) - math.pi)
				table.insert(plates, {
					part = shellPlate, hex = hex, pos = pos, n = vector, row = row, baseT = if flag then 0.74 else 0.62, dmg = 0, pulse = 0, pAmp = 0,
					pAt = 0,
					wake = Raid.AwakenAt + difference / math.pi * (Raid.AwakenDur * 0.75), shown = false, flick = math.random()
						* 10,
				})
			end
		end
	end
	self.plates = plates
end

function RaidArena:_buildTrim()
	local center, top = self.center, self.top
	local result = RaidTerraceLayout.Build(center, {
		Inner = Raid.TerraceInner,
		Outer = Raid.TerraceOuter,
		Cell = Raid.TerraceCell,
	})
	local merged = RaidTerraceLayout.Merge(result.inner)
	self.trim = {}
	for _, v in ipairs(merged) do
		local distance = (v.b - v.a).Magnitude
		local vector = (v.a + v.b) / 2 - v.n * 0.1
		local terraceTrim = Instance.new("Part")
		terraceTrim.Name = "TerraceTrim"
		terraceTrim.Anchored = true
		terraceTrim.CanCollide = false
		terraceTrim.CanQuery = false
		terraceTrim.CanTouch = false
		terraceTrim.CastShadow = false
		terraceTrim.Material = Enum.Material.Neon
		terraceTrim.Color = color4
		terraceTrim.Size = Vector3.new(distance + 0.16, 0.14, 0.18)
		terraceTrim.CFrame = CFrame.lookAt(
			Vector3.new(vector.X, top + 0.05, vector.Z),
			Vector3.new(vector.X, top + 0.05, vector.Z) + v.n
		)
			* CFrame.Angles(0, math.rad(90), 0)
		terraceTrim.Transparency = 1
		terraceTrim.Parent = self.folder
		local vector3 = Vector3.new(vector.X - center.X, 0, vector.Z - center.Z)
		local fwd = self.session.p2 and self.session.p2.eggInfo and self.session.p2.eggInfo.fwd or Vector3.zAxis
		local angle = math.acos(math.clamp(vector3.Unit:Dot(fwd), -1, 1))
		table.insert(self.trim, {
			part = terraceTrim,
			wake = Raid.AwakenAt - 0.1 + angle / math.pi * (Raid.AwakenDur * 0.75),
		})
	end
end

function RaidArena:_buildAura()
	local center, top = self.center, self.top
	local y = top + (Raid.BandLow + Raid.BandHigh) / 2
	local part = SpearVFXKit.part(
		"AE_RaidAura",
		Vector3.new(39.5, Raid.BandHigh - Raid.BandLow, 39.5),
		CFrame.new(center.X, y, center.Z),
		self.folder
	)
	local aura = SpearVFXKit.emitter(part, {
		Name = "Aura", Texture = SpearVFXKit.Tex.GlowSoft, Color = ColorSequence.new(
			Color3.fromRGB(255, 246, 214),
			Color3.fromRGB(255, 206, 120)
		),
		Size = ns(0, 0.34, 0.5, 0.26, 1, 0), Transparency = ns(0, 1, 0.25, 0.35, 1, 1), Lifetime = NumberRange.new(1.4, 2.4),
		Speed = NumberRange.new(0.3, 0.9), Acceleration = Vector3.new(0, 0.7, 0), Brightness = 1.6, Rate = 0,
	})
	aura.Shape = Enum.ParticleEmitterShape.Cylinder
	aura.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	aura.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	self.aura = aura

	self.coreHost = SpearVFXKit.part(
		"AE_RaidCore",
		Vector3.new(0.2, 0.2, 0.2),
		CFrame.new(center.X, center.Y, center.Z),
		self.folder
	)
end

function RaidArena:_buildRiseFx()
	local center = self.center
	local difference = self.top - Raid.TerraceHeight
	self.dust = {}
	for i = 1, 14 do
		local angle = i / 14 * math.pi * 2
		local vector3 = Vector3.new(
			center.X + math.cos(angle) * (Raid.TerraceOuter + 0.5),
			difference + 0.4,
			center.Z + math.sin(angle) * (Raid.TerraceOuter + 0.5)
		)
		local part = SpearVFXKit.part(
			"AE_RiseDust",
			Vector3.new(0.2, 0.2, 0.2),
			CFrame.lookAt(vector3, Vector3.new(center.X, difference + 0.4, center.Z)),
			self.folder
		)
		local att = SpearVFXKit.att(part, "A")
		att.CFrame = CFrame.Angles(math.rad(35), 0, 0)
		local dust = SpearVFXKit.emitter(att, {
			Name = "Dust", Texture = SpearVFXKit.Tex.Smoke, Color = cs(Color3.fromRGB(240, 236, 248)),
			Size = ns(0, 2.2, 1, 6.5), Transparency = ns(0, 0.55, 0.6, 0.75, 1, 1), Lifetime = NumberRange.new(1, 1.8),
			Speed = NumberRange.new(6, 13), Spread = 55, Drag = 2.4, Acceleration = Vector3.new(0, -2, 0), LightEmission = 0, LightInfluence = 1,
			RotSpeed = NumberRange.new(-30, 30), Rate = 0,
		})
		local chips = SpearVFXKit.emitter(att, {
			Name = "Chips", Texture = SpearVFXKit.Tex.Shard, Color = cs(Color3.fromRGB(246, 242, 255)),
			Size = ns(0, 0.45, 1, 0.3), Transparency = ns(0, 0, 0.8, 0.2, 1, 1), Lifetime = NumberRange.new(0.6, 1.1),
			Speed = NumberRange.new(10, 20), Spread = 40, Acceleration = Vector3.new(0, -60, 0), LightEmission = 0, LightInfluence = 1,
			RotSpeed = NumberRange.new(-200, 200), Rate = 0,
		})
		table.insert(self.dust, { dust = dust, chips = chips })
	end
end

function RaidArena:_findTerrace(): boolean
	if self.tParts then return true end
	local adminRaidArena = Workspace:FindFirstChild("AdminRaidArena")
	local terrace = adminRaidArena and adminRaidArena:FindFirstChild("Terrace")
	if not terrace or not terrace:IsA("Model") then return false end
	local rise = tonumber(terrace:GetAttribute("Rise"))
	if not rise then return false end
	local tParts = {}
	local tBase = {}
	for _, part in ipairs(terrace:GetDescendants()) do
		if part:IsA("BasePart") then
			table.insert(tParts, part)
			table.insert(tBase, part.CFrame)
		end
	end
	if #tParts == 0 then return false end
	self.tModel = terrace
	self.tParts = tParts
	self.tBase = tBase
	self.rise = rise
	self.risenAlready = terrace:GetAttribute("Raised") == true
	return true
end

function RaidArena:_riseAt(p: number): number
	local clamp01_2 = clamp01((p - Raid.RiseStart) / Raid.RiseDur)
	local v = math.sin(math.pi * clamp01((clamp01_2 - 0.86) / 0.14)) * 0.3
	return math.clamp(smoother(clamp01_2) * self.rise - v, 0, self.rise)
end

function RaidArena:UpdateRise(p: number, list)
	if not self:_findTerrace() then return end
	if self.risenAlready or self.riseDone then return end
	local riseAt = self:_riseAt(p)
	local tParts = self.tParts
	local cframes = {}
	for i, v in ipairs(self.tBase) do
		cframes[i] = v + Vector3.yAxis * riseAt
	end
	Workspace:BulkMoveTo(tParts, cframes, Enum.BulkMoveMode.FireCFrameChanged)

	local clamped = math.max(0, Raid.TerraceHeight - riseAt * Raid.TerraceHeight / self.rise)
	for _, instance in ipairs(list) do
		local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
		if humanoidRootPart and humanoidRootPart.Anchored then
			local v = self.lifted[instance]
			if not v then
				v = { cf = humanoidRootPart.CFrame }
				self.lifted[instance] = v
			end
			humanoidRootPart.CFrame = v.cf - Vector3.yAxis * clamped
		end
	end

	if Raid.RiseStart <= p and not self.riseStarted then
		self.riseStarted = true
		self.raid:_snd("CineRumble", nil, 1, 0.92, true)
		self.raid:_snd("CineRumble", self.center, 0.8, 0.78, true)
		for _, v in ipairs(self.dust or {}) do
			v.dust:Emit(4)
			v.chips:Emit(5)
			v.dust.Rate = 5 * SpearVFXKit.RateScale
			v.dust.Enabled = true
		end
	end
	if p >= Raid.RiseStart + Raid.RiseDur * 0.86 and not self.riseLand then
		self.riseLand = true
		for _, v in ipairs(self.dust or {}) do
			v.dust.Enabled = false
			v.dust:Emit(3)
		end
		if self.raid.audio then self.raid.audio:Play("ImpactB", self.center, 0.45) end
		self.raid:_snd("TrainThud", nil, 0.7, 0.75, true)
	end
	if p >= Raid.RiseStart + Raid.RiseDur then
		self.riseDone = true
		for i, v in ipairs(self.tBase) do
			cframes[i] = v + Vector3.yAxis * self.rise
		end
		Workspace:BulkMoveTo(tParts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
		for instance, v in pairs(self.lifted) do
			local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
			if humanoidRootPart and humanoidRootPart.Anchored then
				humanoidRootPart.CFrame = v.cf
			end
		end
	end
end

function RaidArena:Awake(p: number)
	for _, plate in ipairs(self.plates) do
		if not plate.shown then
			local v = (p - plate.wake) / 0.35
			if v >= 0 then
				plate.part.Transparency = lerp(0.35, plate.baseT, smoother(v))
				plate.part.Color = color2:Lerp(color, smoother(v))
				plate.hex.Transparency = lerp(0, plate.baseT * 0.5, smoother(v))
				if v >= 1 then plate.shown = true end
			end
		end
	end
	for _, v in ipairs(self.trim or {}) do
		local v2 = (p - v.wake) / 0.3
		if v2 >= 0 and v2 <= 1.2 then
			v.part.Transparency = lerp(0, 0.32, smoother(v2))
		end
	end
	if p >= Raid.AwakenAt + 0.35 and not self.seeded then
		self.seeded = true
		pcall(function() self.raid:_seedFractures(self.plates) end)
	end
	if Raid.AwakenAt <= p and not self.awoke then
		self.awoke = true
		if self.raid.audio then
			self.raid.audio:Play("Resonance", self.center + Vector3.new(0, 16, 0), 0.75)
		end
		if self.aura then
			self.aura.Rate = 16 * SpearVFXKit.RateScale
			self.aura.Enabled = true
		end
	end
end

function RaidArena:Impact(vector3: Vector3, p: number)
	local now = os.clock()
	for _, plate in ipairs(self.plates) do
		local distance = (plate.pos - vector3).Magnitude
		if distance < 7.5 then
			local pAmp = p * (1 - distance / 7.5) ^ 1.4
			local pAt = now + distance / 24
			if plate.pAmp * math.exp(-(pAt - plate.pAt) * 8) < pAmp then
				plate.pAmp = pAmp
				plate.pAt = pAt
			end
			if distance < 2.6 then plate.dmg = math.min(1, plate.dmg + p * 0.07) end
			self.active[plate] = true
		end
	end
end

function RaidArena:Stage(stage: number)
	self.stage = stage
	if stage >= 2 and not self.core then
		self.core = SpearVFXKit.light(self.coreHost, Color3.fromRGB(255, 214, 140), 26, 0)
	end
	for _, plate in ipairs(self.plates) do
		plate.baseT = math.min(0.9, plate.baseT + (stage == 1 and 0.015 or stage == 2 and 0.025 or 0.02))
		self.active[plate] = true
	end
	if self.aura then self.aura.Rate = (stage * 7 + 16) * SpearVFXKit.RateScale end
end

function RaidArena:Update(p: number, _: number, dt: number)
	local flag = self.stage >= 3
	self.frameN = (self.frameN or 0) + 1
	if flag and self.frameN % 2 == 0 then
		for _, plate in ipairs(self.plates) do
			self.active[plate] = true
		end
	end
	for k in pairs(self.active) do
		if k.shown then
			local v = 0
			if k.pAt <= p then v = k.pAmp * math.exp(-(p - k.pAt) * 8) end
			local v2 = 0
			if k.dmg > 0.6 then
				v2 = (math.noise(k.flick, p * 9) * 0.5 + 0.5) * (k.dmg - 0.6) * 0.9
			end
			local v3 = if flag then dt * 0.35 else 0
			local transparency = math.clamp(k.baseT - k.dmg * 0.12 + v2 * 0.14 - v * 0.32 - v3 * 0.15, 0.38, 0.95)
			local color6 = color:Lerp(color3, k.dmg * 0.8):Lerp(color2, math.clamp(v + v3 * 0.5, 0, 1))
			k.part.Transparency = transparency
			k.part.Color = color6
			k.hex.Transparency = math.clamp(k.baseT * 0.5 - v * 0.3 + v2 * 0.2, 0, 0.9)
			k.hex.Color3 = color5:Lerp(color3, k.dmg * 0.7)
			if v < 0.01 and v2 == 0 and not flag then self.active[k] = nil end
		end
	end
	if self.core then
		local flag2 = self.stage >= 3
		self.core.Brightness = (flag2 and 0.8 or 0.45) + (flag2 and 1.1 or 0.35) * dt
		self.core.Range = dt * 4 + 26
	end
end

function RaidArena:HotSpot()
	local sum, sum2, sum3 = Vector3.zero, Vector3.zero, 0
	for _, plate in ipairs(self.plates) do
		if plate.dmg > 0.05 then
			sum += plate.pos * plate.dmg
			sum2 += plate.n * plate.dmg
			sum3 += plate.dmg
		end
	end
	if sum3 <= 0 then return nil end
	return sum / sum3, (sum2 / sum3).Unit
end

function RaidArena:Destroy()
	for _, keys in ipairs(self.hidden) do
		local key, key2, key3 = keys[1], keys[2], keys[3]
		pcall(function() key[key2] = key3 end)
	end
	self.hidden = {}
	self:_eggCollide(false)

	if self.tParts and not self.riseDone and not self.risenAlready then
		pcall(function()
			Workspace:BulkMoveTo(self.tParts, self.tBase, Enum.BulkMoveMode.FireCFrameChanged)
		end)
		for instance, v in pairs(self.lifted) do
			local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
			if humanoidRootPart and humanoidRootPart.Anchored then
				pcall(function() humanoidRootPart.CFrame = v.cf end)
			end
		end
	end
	if self.folder then self.folder:Destroy() end
end

return RaidArena