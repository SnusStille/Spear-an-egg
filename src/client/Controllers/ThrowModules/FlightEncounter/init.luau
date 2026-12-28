local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ThrowMath = require(Shared:WaitForChild("ThrowMath"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local FlightEncounterConfig = require(Shared:WaitForChild("FlightEncounterConfig"))
local EggMutationLooks = require(Shared:WaitForChild("EggMutationLooks"))
local EggStrikeProfiles = require(Shared:WaitForChild("EggStrikeProfiles"))
local EncounterOutcome = require(script:WaitForChild("EncounterOutcome"))
local EncounterTargeting = require(script:WaitForChild("EncounterTargeting"))
local EncounterAirflow = require(script:WaitForChild("EncounterAirflow"))
local StrikeEgg = require(script.Parent:WaitForChild("HatchCine"):WaitForChild("StrikeEgg"))

local HuntEncounterConfig = require(Shared:WaitForChild("HuntEncounterConfig"))
local RarityAura = require(script:WaitForChild("RarityAura"))
local AmbientEggs = require(script.Parent:WaitForChild("AmbientEggs"))
local EggFusionFx = require(script:WaitForChild("EggFusionFx"))

local LocalPlayer = Players.LocalPlayer

local FlightEncounter = {}
FlightEncounter.__index = FlightEncounter

local function encOf(state)
	if type(state) ~= "table" then return nil end
	local tutorialEncounter = state.TutorialEncounter or state.EggEncounter
	return if type(tutorialEncounter) == "table" then tutorialEncounter else nil
end
local function sendTutorialPick(state, key: number)
	local result = encOf(state)
	if not result or type(result.Token) ~= "string" or state.__tutSent or state.UserId ~= LocalPlayer.UserId then
		return
	end
	state.__tutSent = true
	local hatch = state.Hatch
	local option = type(result.Options) == "table" and result.Options[key]
	if type(hatch) == "table" and type(option) == "table" then
		for k in pairs(hatch) do
			hatch[k] = nil
		end
		for k, v in pairs(option) do
			hatch[k] = v
		end
	end
	task.spawn(function()
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		local remoteFunction = remotes and remotes:WaitForChild(result.Remote or "TutorialEggPick", 5)
		if not remoteFunction or not remoteFunction:IsA("RemoteFunction") then return end
		local success, result2 = pcall(function()
			return remoteFunction:InvokeServer(result.Token, key)
		end)
		if success and type(result2) == "table" and type(hatch) == "table" then
			for k, v in pairs(result2) do
				hatch[k] = v
			end
		end
		if RunService:IsStudio() then
			LocalPlayer:SetAttribute("TutorialEggPickResult", string.format(
				"%d %s %s",
				key,
				tostring(success and type(result2) == "table" and result2.Mutation and result2.Mutation.Visual),
				tostring(success and type(result2) == "table" and result2.InstanceId ~= nil)
			))
		end
	end)
end
FlightEncounter.SendTutorialPick = sendTutorialPick

local HatchCine
local function hatchCine()
	if HatchCine == nil then
		local success, HatchCine2 = pcall(require, script.Parent:WaitForChild("HatchCine"))
		HatchCine = if success then HatchCine2 else false
	end
	return HatchCine or nil
end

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
local function flat(vector: Vector3)
	local vector3 = Vector3.new(vector.X, 0, vector.Z)
	return if vector3.Magnitude > 0.0001 then vector3.Unit else Vector3.new(0, 0, -1)
end

local function ease(t: number): number
	return t * 0.15 + t * 0.85 * t
end
local function easeD(t: number): number
	return t * 1.7 + 0.15
end
local function bez(rel, p: number)
	local remaining = 1 - p
	return rel.P0 * (remaining * remaining * remaining)
		+ rel.P1 * (remaining * 3 * remaining * p)
		+ rel.P2 * (remaining * 3 * p * p)
		+ rel.P3 * (p * p * p)
end
local function bezD(rel, p: number)
	local remaining = 1 - p
	return (rel.P1 - rel.P0) * (remaining * 3 * remaining)
		+ (rel.P2 - rel.P1) * (remaining * 6 * p)
		+ (rel.P3 - rel.P2) * (p * 3 * p)
end

local sounds = {}
local function template(key: string)
	local entry = FlightEncounterConfig.Audio[key]
	if not entry or type(entry.id) ~= "string" or entry.id == "" then return nil end
	local sound = sounds[key]
	if sound and sound.SoundId == entry.id then return sound end
	local sound2 = Instance.new("Sound")
	sound2.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
	sound2.Name = "Enc_" .. key
	sound2.SoundId = entry.id
	sound2.Volume = 0
	sound2.Parent = SoundService
	sounds[key] = sound2
	task.spawn(function() pcall(function() ContentProvider:PreloadAsync({ sound2 }) end) end)
	return sound2
end
local function play(key: string, playbackSpeed: number?, value: number?)
	local entry = FlightEncounterConfig.Audio[key]
	local instance = template(key)
	if not instance then
		if RunService:IsStudio() then
			LocalPlayer:SetAttribute("FlightEncounterLastCue", key .. "@" .. string.format("%.2f", os.clock()))
		end
		return nil
	end
	local clone = instance:Clone()
	clone.Volume = entry.volume * (value or 1)
	clone.PlaybackSpeed = playbackSpeed or 1
	clone.Looped = entry.looped == true
	local sfx = SoundService:FindFirstChild("SFX")
	if sfx and sfx:IsA("SoundGroup") then clone.SoundGroup = sfx end
	clone.Parent = SoundService
	clone:Play()
	if not clone.Looped then clone.Ended:Connect(function() clone:Destroy() end) end
	return clone
end
function FlightEncounter.PreloadAudio()
	for k in pairs(FlightEncounterConfig.Audio) do
		template(k)
	end
end

local function buildEncounter(traj, payload, tipArg: number?)
	if not FlightEncounterConfig.Active() then return nil end
	if
		type(payload) ~= "table"
		or payload.Quick
		or payload.Auto
		or LocalPlayer and LocalPlayer:GetAttribute("AutoThrowing")
	then
		return nil
	end
	local duration = traj and traj.Duration
	if type(duration) ~= "number" or duration ~= duration or duration < FlightEncounterConfig.MinDuration then
		return nil
	end
	local self = setmetatable({}, FlightEncounter)
	self.traj = traj
	self.D = duration
	self.payload = payload
	self.tipArg = tipArg or 2
	local clientTarget = payload.ClientTarget or payload.Ground or traj.Ground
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
	self.fwd = flat(clientTarget - pos)
	self.right = self.fwd:Cross(Vector3.yAxis).Unit

	self.desc = EncounterOutcome.Describe(payload)
	self.window = FlightEncounterConfig.WindowFor(self.desc.kind)

	self.h7 = #self.desc.eggs > 3
	if self.desc.hunt7 and not self.desc.hunt then
		local mixed = HuntEncounterConfig.Windows[self.desc.hunt7.Kind] or HuntEncounterConfig.Windows.Mixed
		local flightEncounterWindowScale = ReplicatedStorage:GetAttribute("FlightEncounterWindowScale")
		self.window = mixed
			* (if type(flightEncounterWindowScale) == "number" and flightEncounterWindowScale > 0 then flightEncounterWindowScale else 1)
	end

	if FlightEncounterConfig.IsTouch() then
		self.window *= FlightEncounterConfig.Mobile.WindowMul
	end

	self.touchHint = FlightEncounterConfig.IsTouch()

	self.fusionTut = (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) == 7
		and #self.desc.eggs > 3
		and not self.desc.tutorial
		and type(HuntEncounterConfig.Fusion) == "table"
		and HuntEncounterConfig.Fusion.Enabled ~= false
	if self.touchHint then
		self.outlineAlpha = FlightEncounterConfig.Mobile.OutlineAlpha
	else
		self.outlineAlpha = FlightEncounterConfig.OutlineAlpha
	end
	local currentCamera = Workspace.CurrentCamera
	self.mobileK = FlightEncounterConfig.MobileK(if currentCamera then currentCamera.ViewportSize.Y else 720)

	local distance = (clientTarget - pos).Magnitude
	local maxDistance = math.min(FlightEncounterConfig.CrawlDistance, distance * FlightEncounterConfig.ShortFraction)
	local maxDistance2 = math.min(FlightEncounterConfig.StopDistance, maxDistance * 0.6)
	local function lastU(maxDistance: number)
		local currentDuration = duration
		while currentDuration > duration * 0.2 do
			if (self:Pos(currentDuration) - clientTarget).Magnitude >= maxDistance then
				return currentDuration
			end
			currentDuration -= 0.002
		end
		return nil
	end
	local u2 = lastU(maxDistance)
	local uStop = lastU(maxDistance2)
	if not u2 or not uStop or u2 >= uStop then return nil end
	local fastRate = math.clamp(FlightEncounterConfig.FastRate, 1, FlightEncounterConfig.MaxFastRate)
	local r = math.clamp(
		(uStop - u2) / (FlightEncounterConfig.Settle + self.window),
		FlightEncounterConfig.CrawlMinRate,
		FlightEncounterConfig.CrawlRate
	)
	local ei = FlightEncounterConfig.EaseIn
	local u1 = u2 - ei * (fastRate + r) / 2
	if u1 < duration * 0.2 then
		ei = math.max(0.15, (u2 - duration * 0.2) * 2 / (fastRate + r))
		u1 = u2 - ei * (fastRate + r) / 2
	end
	if u1 <= 0.05 then return nil end
	local state = { k = fastRate, r = r, Ei = ei, u1 = u1, u2 = u2, uStop = uStop }
	state.t1 = u1 / fastRate
	state.t2 = state.t1 + ei
	state.t3 = state.t2 + FlightEncounterConfig.Settle
	state.tW = state.t3 + self.window
	self.p = state
	self.hiddenProj = {}
	self.fadedDecor = {}
	local success, result = pcall(self._makeEggs, self, payload)
	if not success or not self.eggs or #self.eggs < 2 then
		warn("[FlightEncounter] eggs could not be placed, old flight:", result)
		self:Destroy()
		return nil
	end
	self:_makeFx()

	if FlightEncounterConfig.Airflow then
		local success2, result2 = pcall(EncounterAirflow.new, self.tipArg)
		if success2 then
			self.air = result2
		else
			warn("[FlightEncounter] airflow:", result2)
		end
	end
	self:_hideServerSpear()
	self.lastUpdate = os.clock()
	self.watch = RunService.Heartbeat:Connect(function()
		if os.clock() - (self.lastUpdate or 0) > 2.5 then self:Destroy() end
	end)
	return self
end

function FlightEncounter.Build(p, state, p2: number?)
	local success, result = pcall(buildEncounter, p, state, p2)
	if not success then
		warn("[FlightEncounter] build failed:", result)
		result = nil
	end
	local result2 = encOf(state)
	if not result and result2 then
		sendTutorialPick(state, result2.Fallback or result2.Default or 2)
	end
	return result
end

function FlightEncounter:_safeBottom()
	local mobile = FlightEncounterConfig.Mobile
	if self.desc and self.desc.tutorial then return mobile.SafeBottom + mobile.TutorialTextBand end
	if self.touchHint or self.fusionTut then return mobile.SafeBottom + mobile.HintBand end
	return mobile.SafeBottom
end

function FlightEncounter:Pos(value: number)
	local traj = self.traj
	value = math.clamp(value, 0, traj.Duration)
	local progress = math.clamp(ThrowMath.Progress(traj, value), 0, 1)
	local product = ss(progress / FlightEncounterConfig.RiseFraction) * ss((1 - progress) * self.flatLen / self.descLen)
	return ThrowMath.Position(traj, value) + Vector3.yAxis * (self.H * product)
end

function FlightEncounter:CFrameAt(pathU: number)
	local d = self.D
	local position = self:Pos(pathU)
	local value = math.max(0, pathU - 0.004)
	local value2 = math.min(d, pathU + 0.004)
	local offset = self:Pos(value2) - self:Pos(value)
	if offset.Magnitude < 0.0001 then return ThrowMath.CFrameAt(self.traj, pathU) end
	return CFrame.lookAt(position, position + offset, Vector3.yAxis)
end

function FlightEncounter:_pathU(p: number)
	local p2 = self.p
	if p <= 0 then return 0, p2.k end
	if p < p2.t1 then return p2.k * p, p2.k end
	if p < p2.t2 then
		local value = (p - p2.t1) / p2.Ei
		return p2.u1 + p2.Ei * (p2.k * value - (p2.k - p2.r) * smI(value)), p2.k + (p2.r - p2.k) * sm(value)
	end
	return math.min(p2.uStop, p2.u2 + p2.r * (p - p2.t2)), p2.r
end

function FlightEncounter:U(p: number)
	local rel = self.rel
	if rel and rel.t <= p then
		local clamped = math.clamp((p - rel.t) / rel.A, 0, 1)
		return rel.u + (self.D - rel.u) * ease(clamped), (self.D - rel.u) * easeD(clamped) / rel.A
	end
	return self:_pathU(p)
end

function FlightEncounter:GripCF(t: number)
	local rel = self.rel
	if rel and rel.t <= t then
		local clamped = math.clamp((t - rel.t) / rel.A, 0, 1)
		if clamped >= 1 then
			if rel.fall and rel.groundCF then
				local clamped2 = math.clamp((t - rel.t - rel.A) / rel.fall, 0, 1)
				return rel.finalCF:Lerp(rel.groundCF, clamped2 * clamped2)
			end
			return rel.finalCF
		end
		local ease2 = ease(clamped)
		local position = bez(rel, ease2)
		local v = bezD(rel, ease2)
		if v.Magnitude < 0.0001 then v = rel.finalCF.LookVector end
		return CFrame.lookAt(position, position + v.Unit, Vector3.yAxis)
	end
	return self:CFrameAt((self:_pathU(t)))
end

function FlightEncounter:Done(p: number): boolean
	local rel = self.rel
	return rel ~= nil and p >= rel.t + rel.A + (rel.fall or 0)
end

function FlightEncounter:Velocity(p: number)
	local rel = self.rel
	if rel and rel.t <= p then
		local clamped = math.clamp((p - rel.t) / rel.A, 0, 1)
		return bezD(rel, ease(clamped)) * (easeD(clamped) / rel.A)
	end
	local pathU, v = self:_pathU(p)
	local value = math.max(0, pathU - 0.01)
	local value2 = math.min(self.D, pathU + 0.01)
	if value2 - value < 0.001 then return Vector3.zero end
	return (self:Pos(value2) - self:Pos(value)) / (value2 - value) * v
end

local function excludeList(options)
	local result = {}
	for _, childName in ipairs({ "Effects", "Projectiles", "PlacedPetsLocal", "StreamFocus" }) do
		local child = Workspace:FindFirstChild(childName)
		if child then table.insert(result, child) end
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then table.insert(result, player.Character) end
	end
	for _, option in ipairs(options or {}) do
		table.insert(result, option)
	end
	return result
end

local function isDecor(instance): boolean
	local fullName = instance:GetFullName()
	return fullName:find("DecorEggs") ~= nil or fullName:find("FloorDecor") ~= nil
end

function FlightEncounter:_makeEggs(data)
	local instance = ReplicatedStorage:FindFirstChild(FlightEncounterConfig.EggTemplates)
		or ReplicatedStorage:FindFirstChild("WorldEggsV2")
	assert(instance, "no egg templates")
	local eggStrike = data.EggStrike
	local id = type(data.Hatch) == "table" and data.Hatch.WorldId or nil
	if not id then
		local zoneAtDistance = ZoneConfig.GetZoneAtDistance(data.Distance or 0)
		id = zoneAtDistance and zoneAtDistance.Id
	end
	local v = eggStrike and eggStrike.biome or id
	local model = instance:FindFirstChild(tostring(v) .. "_Egg")
		or instance:FindFirstChild(tostring(id) .. "_Egg")
		or instance:FindFirstChild("Meadow_Egg")
	assert(model and model:IsA("Model"), "no egg template")

	local scale = model:GetScale()
	local cframe, size = model:GetBoundingBox()
	local v2 = if tonumber(model:GetAttribute("SizeRefH")) then model:GetAttribute("SizeRefH") * scale else size.Y
	local v3 = math.max(size.X, size.Z) / 2
	local y = model:GetPivot().Position.Y - (cframe.Position.Y - size.Y / 2)

	local worldId = type(data.Hatch) == "table" and data.Hatch.WorldId or nil
	local worldScale = StrikeEgg.WorldScale(StrikeEgg.SizeScale.Normal, worldId)
	local v4
	if eggStrike and type(eggStrike.eggScale) == "number" and eggStrike.eggScale > 0 then
		v4 = eggStrike.Hs * worldScale / eggStrike.eggScale
	elseif eggStrike then
		v4 = eggStrike.Hs
	else
		v4 = StrikeEgg.BASE_H * worldScale
	end

	self.eggK = 1
	if self.h7 and type(HuntEncounterConfig.EggScale) == "table" then
		local eggScale = HuntEncounterConfig.EggScale
		self.eggK = math.clamp(
			(tonumber(eggScale.TargetNormalH) or 3.8) / math.max(0.1, v4),
			1,
			tonumber(eggScale.Max) or 2
		)
		v4 *= self.eggK
	end
	local eggStrikeProfile = EggStrikeProfiles[v]
	local v5 = if eggStrike then eggStrike.dh else self.fwd
	local target = if eggStrikeProfile then flat(eggStrikeProfile.Pc) else Vector3.new(0, 0, -1)
	local rotation = (CFrame.lookAt(Vector3.zero, -v5) * CFrame.lookAt(Vector3.zero, target):Inverse()).Rotation
	local ground = data.Ground
	local flightEncounterEggs = Instance.new("Folder")
	flightEncounterEggs.Name = "FlightEncounterEggs"
	flightEncounterEggs.Parent = Workspace:FindFirstChild("Effects") or Workspace
	self.folder = flightEncounterEggs
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = excludeList({ flightEncounterEggs })
	raycastParams.IgnoreWater = true
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	overlapParams.FilterDescendantsInstances = excludeList({ flightEncounterEggs })

	local sum = self:Pos(self.p.u2)
		- self.fwd * FlightEncounterConfig.CameraBack
		+ Vector3.yAxis * FlightEncounterConfig.CameraUp
	local cos = math.cos(math.rad(FlightEncounterConfig.EggMaxSlope))
	local function groundAt(vector: Vector3): RaycastResult?
		local raycastResult = Workspace:Raycast(
			Vector3.new(vector.X, ground.Y + 14, vector.Z),
			Vector3.new(0, -30, 0),
			raycastParams
		)

		if
			not raycastResult
			or raycastResult.Normal.Y < cos
			or math.abs(raycastResult.Position.Y - ground.Y) > (FlightEncounterConfig.EggMaxStep or 4.5)
			or isDecor(raycastResult.Instance)
		then
			return nil
		end
		return raycastResult
	end
	local function clear(vector3: Vector3, r: number, h: number, p)
		local eggClearance = FlightEncounterConfig.EggClearance
		local cframe = CFrame.new(vector3 + Vector3.yAxis * (h / 2 + 0.45))
		local parts = Workspace:GetPartBoundsInBox(
			cframe,
			Vector3.new(2 * (r + eggClearance), h - 0.3, 2 * (r + eggClearance)),
			overlapParams
		)
		local parts2 = {}
		for _, part in ipairs(parts) do
			if part ~= p and (part.Transparency < 0.9 or part.CanCollide) then
				table.insert(parts2, part)
			end
		end
		return #parts2 == 0, parts2
	end
	local function visible(position: Vector3, h: number, vector3: Vector3?): boolean
		local position2 = position + Vector3.yAxis * (h * 0.55)
		local origin = vector3 or sum
		local raycastResult = Workspace:Raycast(origin, position2 - origin, raycastParams)
		return raycastResult == nil or (raycastResult.Position - position2).Magnitude < 1.2
	end
	local eggs = self.desc.eggs
	for idx, egg in ipairs(eggs) do
		egg.idx = idx
		egg.mul = EggMutationLooks.ScaleOf(egg.look, egg.size)
		egg.H = v4 * egg.mul
		egg.R = v3 * egg.H / v2
	end
	local desc = eggs[self.desc.default or 2]

	local mainBoost = FlightEncounterConfig.MainBoost or 1
	if mainBoost ~= 1 then
		desc.H *= mainBoost
		desc.R *= mainBoost
		desc.mul *= mainBoost
	end
	for _, egg in ipairs(eggs) do
		local product = desc.H * (FlightEncounterConfig.SideMaxRel or 0.8)
		if egg ~= desc and product < egg.H then
			local ratio = product / egg.H
			egg.H *= ratio
			egg.R *= ratio
			egg.mul *= ratio
		end
	end
	local list = {}
	if self.h7 then
		local formation = HuntEncounterConfig.Formation
		local float = HuntEncounterConfig.Float
		local random = Random.new(
			(
				(tonumber(data.ThrowId) or 1) * 104729
				+ math.floor((tonumber(data.ReleaseAt) or os.clock()) % 100_000 * 1000)
			)
				% 2147483647
		)
		local eggs2 = {}
		for _, egg in ipairs(eggs) do
			if egg ~= desc then table.insert(eggs2, egg) end
		end
		local list2 = { eggs2[1], desc, eggs2[2] }
		local eggs3 = {}
		for i = 3, #eggs2 do
			table.insert(eggs3, eggs2[i])
		end

		local sum2, maxR = 0, 0
		for _, egg in ipairs(eggs) do
			sum2 += egg.R
			maxR = math.max(maxR, egg.R)
		end
		local ratio = sum2 / math.max(1, #eggs)
		local columnGap = formation.ColumnGap or 1.6
		local v6 = math.max(formation.Spacing, ratio * 2 + columnGap)
		v6 = math.min(v6, math.max(formation.Spacing, (2 * formation.MaxHalfWidth - maxR * 2) / 6))
		local function need(item, p)
			return item.R
				+ p.R
				+ columnGap
				+ (if EggMutationLooks.IsSpecial(item.look) or EggMutationLooks.IsSpecial(p.look) then FlightEncounterConfig.SpecialGap else 0)
		end
		local set = { -math.max(v6 * 2, need(list2[1], desc)), 0, math.max(v6 * 2, need(list2[3], desc)) }
		local set2 = {}
		local len = #eggs3
		for i = 1, len do
			set2[i] = (i - (len + 1) / 2) * 2 * v6
		end
		if len >= 2 then
			local v7 = len // 2
			local v8 = need(eggs3[v7], eggs3[v7 + 1]) / 2
			if len % 2 == 0 and v8 > set2[v7 + 1] then
				set2[v7] = -v8
				set2[v7 + 1] = v8
			end
			for i = v7 + 2, len do
				set2[i] = math.max(set2[i], set2[i - 1] + need(eggs3[i - 1], eggs3[i]))
			end
			for i = v7 - 1, 1, -1 do
				set2[i] = math.min(set2[i], set2[i + 1] - need(eggs3[i + 1], eggs3[i]))
			end
		end

		local list3 = {}
		for i, lat in ipairs(set) do
			table.insert(list3, { lat = lat, R = list2[i].R, set = set, k = i })
		end
		for i, lat in ipairs(set2) do
			table.insert(list3, { lat = lat, R = eggs3[i].R, set = set2, k = i })
		end
		table.sort(list3, function(a, b) return a.lat < b.lat end)
		local foundIndex = 1
		for i, item in ipairs(list3) do
			if item.set == set and item.k == 2 then foundIndex = i end
		end
		local columnSweep = formation.ColumnSweep or 0.6

		local backPerspective = formation.BackPerspective or 0.85
		local function sep(item, item2)
			local sum = item.R + item2.R + columnSweep
			return if item.set ~= item2.set then sum / backPerspective else sum
		end
		for i = foundIndex + 1, #list3 do
			local lat = list3[i - 1].lat + sep(list3[i - 1], list3[i])
			if lat > list3[i].lat then list3[i].lat = lat end
		end
		for i = foundIndex - 1, 1, -1 do
			local lat = list3[i + 1].lat - sep(list3[i + 1], list3[i])
			if lat < list3[i].lat then list3[i].lat = lat end
		end
		for _, item in ipairs(list3) do
			item.set[item.k] = item.lat
		end

		local maxR2, maxR3 = 0, 0
		for _, item in ipairs(list2) do
			maxR2 = math.max(maxR2, item.R)
		end
		for _, egg in ipairs(eggs3) do
			maxR3 = math.max(maxR3, egg.R)
		end
		local max = math.max(formation.BackDepth, maxR2 + maxR3 + 1.5)

		local minValue, maxValue = math.huge, -math.huge
		for i, v7 in ipairs(set) do
			minValue = math.min(minValue, v7 - list2[i].R)
			maxValue = math.max(maxValue, v7 + list2[i].R)
		end
		for i, v7 in ipairs(set2) do
			minValue = math.min(minValue, v7 - eggs3[i].R)
			maxValue = math.max(maxValue, v7 + eggs3[i].R)
		end
		local x = self.right.X
		local v7 = 0
		if math.abs(x) > 0.5 then
			local maxHalfWidth = formation.MaxHalfWidth
			local x2, x3 = ground.X + x * minValue, ground.X + x * maxValue
			local min = math.min(x2, x3)
			local max2 = math.max(x2, x3)
			if maxHalfWidth < max2 then
				v7 = -(max2 - maxHalfWidth) / x
			elseif min < -maxHalfWidth then
				v7 = (-maxHalfWidth - min) / x
			end
		end
		local _ = { flightEncounterEggs }
		local function place(desc, p: number, p2: number, back: boolean, main: boolean)
			local v = if main then 0 else random:NextNumber(-1, 1) * formation.JitterLat
			local v8 = if main then 0 else random:NextNumber(-0.5, 0.5) * formation.JitterDepth
			local v9
			for _, v10 in ipairs({
				{ 0, 0 },
				{ 0, 1.4 },
				{ 0, -1.2 },
				{ 0.9, 0 },
				{ -0.9, 0 },
				{ 0.9, 1.4 },
				{ -0.9, 1.4 },
			}) do
				local vector = ground
					+ self.right * (p + v7 + v + (main and 0 or v10[1]))
					+ self.fwd * (p2 + v8 + (main and 0 or v10[2]))
				local raycastResult = Workspace:Raycast(
					Vector3.new(vector.X, ground.Y + 14, vector.Z),
					Vector3.new(0, -30, 0),
					raycastParams
				)
				local ground2
				if raycastResult and math.abs(raycastResult.Position.Y - ground.Y) < 6 then
					ground2 = raycastResult.Position
				else
					ground2 = Vector3.new(vector.X, ground.Y, vector.Z)
				end
				local lift = random:NextNumber(float.Min, float.Max) * math.clamp(desc.H / v4, 0.8, 2.2)
					+ (if back then float.BackExtra else 0)
				local result = clear(
					ground2 + Vector3.yAxis * lift,
					desc.R,
					desc.H,
					if raycastResult then raycastResult.Instance else nil
				)
				local v11 = { ground = ground2, lift = lift, lateral = p + v7 + v + (main and 0 or v10[1]) }
				v9 = v9 or v11
				if result or main then
					v9 = v11
					break
				end
			end

			local v10
			if main then
				v10 = CFrame.identity
			else
				v10 = CFrame.Angles(0, math.rad(random:NextNumber(-1, 1) * formation.Yaw), 0)
			end
			local rotation2 = if main and eggStrike then eggStrike.pivot.Rotation else rotation
			local pivot = CFrame.new(v9.ground + Vector3.yAxis * (y * desc.H / v2)) * rotation2 * v10
			table.insert(list, {
				desc = desc, pivot = pivot, ground = v9.ground, lateral = v9.lateral, lift = v9.lift, back = back,
				isCenter = main and v7 == 0, main = main,
			})
			local _, parts = clear(v9.ground + Vector3.yAxis * v9.lift, desc.R, desc.H, nil)
			for _, part in ipairs(parts) do
				if isDecor(part) and not self.fadedDecor[part] then
					self.fadedDecor[part] = part.LocalTransparencyModifier
					part.LocalTransparencyModifier = 1
				end
			end
		end
		for i, desc2 in ipairs(list2) do
			if desc2 then place(desc2, set[i], 0, false, desc2 == desc) end
		end
		for i, egg in ipairs(eggs3) do
			place(egg, set2[i], max, true, false)
		end
	else
		local pivot
		if eggStrike then
			pivot = eggStrike.pivot
		else
			pivot = CFrame.new(ground - Vector3.yAxis * FlightEncounterConfig.EggSink) * rotation
		end
		if mainBoost ~= 1 then
			pivot = CFrame.new(
				ground
					+ Vector3.yAxis * (y * desc.H / v2)
					- Vector3.yAxis * FlightEncounterConfig.EggSink * (desc.H / v2)
			)
				* (if eggStrike then eggStrike.pivot.Rotation else rotation)
		end
		table.insert(list, { desc = desc, pivot = pivot, ground = ground, lateral = 0, isCenter = true })

		local list2 = {}
		for i, egg in ipairs(eggs) do
			if egg ~= desc then
				table.insert(list2, { d = egg, side = if i < (self.desc.default or 2) then -1 else 1 })
			end
		end
		local laterals = { 0 }

		local random = Random.new(
			(
				(tonumber(data.ThrowId) or 1) * 7919
				+ math.floor((tonumber(data.ReleaseAt) or os.clock()) % 100_000 * 1000)
			)
				% 2147483647
		)
		local product = (random:NextNumber() < 0.5 and -1 or 1)
			* random:NextNumber(FlightEncounterConfig.FormationStagger[1], FlightEncounterConfig.FormationStagger[2])
		local function tryPlace(item, p: number, p2: number): boolean
			local specialGap
			if EggMutationLooks.IsSpecial(item.d.look) or EggMutationLooks.IsSpecial(desc.look) then
				specialGap = FlightEncounterConfig.SpecialGap
			else
				specialGap = 0
			end
			local max = math.max(
				FlightEncounterConfig.EggMinSpacing,
				desc.R + item.d.R + FlightEncounterConfig.EggGap + specialGap
			)
			local product2 = product * p
			local v = 1 + random:NextNumber(0, FlightEncounterConfig.FormationSpread)
			local count = 0
			for _, v6 in ipairs({ p2 * v, p2 * 1.15, p2 * 0.95, p2 * 1.3, p2 * 1.45 }) do
				for _, v7 in ipairs({ product2, product2 * 0.55, 0, -product2 * 0.5 }) do
					count += 1
					if count > FlightEncounterConfig.EggProbeSteps * 3 then return false end
					local lateral = p * max * v6
					local flag = true
					for _, lateral2 in ipairs(laterals) do
						if math.abs(lateral2 - lateral) < item.d.R * 2 + FlightEncounterConfig.EggGap then
							flag = false
						end
					end
					local vector = ground + self.right * lateral + self.fwd * v7

					if flag and math.abs(vector.X) > (FlightEncounterConfig.RowHalfWidth or 99) - item.d.R then
						flag = false
					end
					if flag then
						local raycastResult = groundAt(vector)
						if raycastResult then
							local position = raycastResult.Position
							local result = clear(position, item.d.R, item.d.H, raycastResult.Instance)
							local raycastResult2 = Workspace:Raycast(
								ground + Vector3.yAxis * (item.d.H * 0.5),
								position
									+ Vector3.yAxis * (item.d.H * 0.5)
									- (ground + Vector3.yAxis * (item.d.H * 0.5)),
								raycastParams
							)
							if result and not raycastResult2 and visible(position, item.d.H) then
								table.insert(laterals, lateral)

								local cframe = CFrame.Angles(
									0,
									math.rad(random:NextNumber(-1, 1) * FlightEncounterConfig.FormationYaw),
									0
								)
								table.insert(list, {
									desc = item.d, ground = position, lateral = lateral,
									pivot = CFrame.new(
										position
											+ Vector3.yAxis * (y * item.d.H / v2)
											- Vector3.yAxis * FlightEncounterConfig.EggSink * (item.d.H / v2)
									)
										* rotation
										* cframe,
								})
								return true
							end
						end
					end
				end
			end
			return false
		end
		for _, item in ipairs(list2) do
			if not tryPlace(item, item.side, 1) and not tryPlace(item, -item.side, 2.1) then
				local max = math.max(
					FlightEncounterConfig.EggMinSpacing,
					desc.R + item.d.R + FlightEncounterConfig.EggGap
				)
				if math.abs((ground + self.right * (item.side * max)).X) > (FlightEncounterConfig.RowHalfWidth or 99) - item.d.R then
					item.side = -item.side
				end
				local vector = ground + self.right * (item.side * max)
				local raycastResult = Workspace:Raycast(
					Vector3.new(vector.X, ground.Y + 14, vector.Z),
					Vector3.new(0, -30, 0),
					raycastParams
				)
				if raycastResult and math.abs(raycastResult.Position.Y - ground.Y) < 6 then
					local _, parts = clear(raycastResult.Position, item.d.R, item.d.H, raycastResult.Instance)
					for _, part in ipairs(parts) do
						if isDecor(part) and not self.fadedDecor[part] then
							self.fadedDecor[part] = part.LocalTransparencyModifier
							part.LocalTransparencyModifier = 1
						end
					end
					table.insert(list, {
						desc = item.d, ground = raycastResult.Position, lateral = item.side * max,
						pivot = CFrame.new(raycastResult.Position - Vector3.yAxis * FlightEncounterConfig.EggSink)
							* rotation,
					})
				end
			end
		end
	end
	table.sort(list, function(a, b) return a.lateral < b.lateral end)

	local random = Random.new(((tonumber(data.ThrowId) or 1) * 7349 + 17) % 2147483647)
	self.eggs = {}
	for defaultIndex, item in ipairs(list) do
		local desc2 = item.desc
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
		clone:ScaleTo(scale * desc2.H / v2)
		clone:PivotTo(item.pivot * CFrame.new(0, item.lift or 0, 0))
		clone.Parent = flightEncounterEggs
		local parts = {}
		for _, part in ipairs(clone:GetDescendants()) do
			if part:IsA("BasePart") then table.insert(parts, part) end
		end
		local look = EggMutationLooks.Apply(clone, desc2.look, desc2.R, desc2.H)
		local shell = clone:FindFirstChild("Shell")

		local highlight
		if not EggMutationLooks.IsSpecial(desc2.look) then
			highlight = Instance.new("Highlight")
			highlight.DepthMode = Enum.HighlightDepthMode.Occluded
			highlight.FillTransparency = 1
			highlight.OutlineTransparency = 1
			highlight.OutlineColor = Color3.fromRGB(255, 190, 40)
			highlight.Adornee = clone
			highlight.Parent = clone
		end
		local egg = {
			model = clone, parts = parts, look = look, lookName = desc2.look, rarity = desc2.rarity, size = desc2.size, outline = highlight, pivot = item.pivot,
			descIndex = desc2.idx, hunt = desc2.hunt,
			ground = item.ground, isCenter = item.isCenter, H = desc2.H, R = desc2.R, mul = desc2.mul, shell = shell, phase = defaultIndex
				* 1.7,
			tint = EggMutationLooks.Defs[desc2.look]
				and EggMutationLooks.Defs[desc2.look].tint
				and EggMutationLooks.Defs[desc2.look].tint.Shell
				or nil,
			material = EggMutationLooks.Defs[desc2.look] and EggMutationLooks.Defs[desc2.look].material or nil,
		}
		table.insert(self.eggs, egg)
		if item.isCenter or item.main then self.defaultIndex = defaultIndex end
		if self.h7 then
			local float = HuntEncounterConfig.Float
			local dodge = HuntEncounterConfig.Dodge
			egg.lift = item.lift or 0
			egg.back = item.back
			egg.main = item.main
			egg.period = random:NextNumber(float.BobPeriod[1], float.BobPeriod[2])
			egg.phase = random:NextNumber(0, 2 * math.pi)
			egg.sway = math.rad(float.Sway) * random:NextNumber(0.6, 1)
			egg.spin = math.rad(float.Spin) * random:NextNumber(0.5, 1)
			egg.special, egg.top, egg.tier = desc2.special, desc2.top, desc2.tier
			egg.dodge = desc2.special == true
				or desc2.top == true
				or desc2.tier == "Legendary" and random:NextNumber() < dodge.SecondBestChance
			egg.dodgeAmp = dodge.Amp * HuntEncounterConfig.Formation.Spacing
			egg.dodgePh = random:NextNumber(0, 2 * math.pi)

			local v6
			if desc2.special then
				v6 = HuntEncounterConfig.SpecialAuraLevel
			else
				v6 = HuntEncounterConfig.AuraLevel[desc2.tier or ""] or 0
			end
			if shell and v6 > 0 then
				local _, v7 = EncounterOutcome.RarityStyle(desc2.rarity or "Common")
				local success, result = pcall(RarityAura.new, shell, desc2.H, desc2.R, v6, v7)
				if success then
					egg.aura = result
				else
					warn("[FlightEncounter] aura:", result)
				end
			end
		end
	end
	self.eggAlpha = -1
	if self.h7 then
		local list2 = AmbientEggs.Eggs(tostring(v))
		local foundItemSet = {}
		self.ambient = {}
		self.ambLTM = {}
		for _, egg in ipairs(self.eggs) do
			local foundItem
			local minDistance = math.huge
			for _, item in ipairs(list2) do
				if not foundItemSet[item] then
					local distance = (item.cframe.Position - egg.ground).Magnitude
					if distance < minDistance then
						foundItem = item
						minDistance = distance
					end
				end
			end
			if foundItem then
				foundItemSet[foundItem] = true
				egg.from = foundItem.cframe
				table.insert(self.ambient, foundItem)

				local height = foundItem.model:GetAttribute("Height")
				egg.fromH = if type(height) == "number" and height > 0 then height else nil
			end
		end
		local gather = HuntEncounterConfig.Gather
		self.gatherT0 = math.max(0.05, self.p.t1 - gather.Lead)
		self.gatherT = math.max(0.3, math.min(gather.Time, self.p.t2 - 0.05 - self.gatherT0))
	end

	if eggStrike then
		if HatchCine == nil then
			local success, HatchCine2 = pcall(require, script.Parent:WaitForChild("HatchCine"))
			HatchCine = if success then HatchCine2 else false
		end

		local HatchCine2 = HatchCine or nil
		if HatchCine2 then HatchCine2.SetStrikeHidden(data, true) end
		self.strikeHidden = true
	end

	self.decorFade = {}
	local zones = Workspace:FindFirstChild("Zones")

	local mobile = FlightEncounterConfig.Mobile

	local flag = (self.mobileK or 0) > 0

	local vector3 = Vector3.zero
	for _, item in ipairs(list) do
		vector3 += item.ground
	end
	vector3 /= math.max(1, #list)
	if zones then
		for _, child in ipairs(zones:GetChildren()) do
			local decorEggs = child:FindFirstChild("DecorEggs")
			if decorEggs then
				for _, child2 in ipairs(decorEggs:GetChildren()) do
					local success, result = pcall(function() return child2:GetPivot().Position end)

					if success and child2:GetAttribute("Role") ~= "Ambient" then
						if math.abs(result.Z - ground.Z) < 40 then
						end

						local flag2 = false
						for _, item in ipairs(list) do
							local dx, dz = result.X - item.ground.X, result.Z - item.ground.Z
							local sum2 = FlightEncounterConfig.DecorClearRadius
								+ (mobile.DecorClearRadius - FlightEncounterConfig.DecorClearRadius)
									* (self.mobileK or 0)
							if dx * dx + dz * dz < (item.desc.R + sum2) ^ 2 then
								flag2 = true
								break
							end
						end

						if not flag2 then
							local vector = result - vector3
							local dot = vector:Dot(self.fwd)
							flag2 = dot > -(mobile.DecorCorridorBack or 4)
								and dot < (if flag then mobile.DecorCorridorLength else 0)
								and math.abs(vector:Dot(self.right)) < mobile.DecorCorridorWidth + math.max(0, dot) * mobile.DecorCorridorSpread
						end
						if flag2 then
							for _, part in ipairs(child2:GetDescendants()) do
								if part:IsA("BasePart") and self.decorFade[part] == nil then
									self.decorFade[part] = part.LocalTransparencyModifier
								end
							end
						end
					end
				end
			end
		end
	end

	local sum2 = Vector3.zero
	local maxEggH = 0
	for _, egg in ipairs(self.eggs) do
		sum2 += egg.ground + Vector3.yAxis * ((egg.lift or 0) + egg.H * 0.45)
		maxEggH = math.max(maxEggH, egg.H)
	end
	self.rowCenter = sum2 / #self.eggs
	self.maxEggH = maxEggH
end

function FlightEncounter:_updateEggs7(p: number, elapsed: number)
	local float = HuntEncounterConfig.Float
	local dodge = HuntEncounterConfig.Dodge
	local gatherT0, gatherT = self.gatherT0 or 0, self.gatherT or 0.5
	local eggAlpha = sm((p - gatherT0) / gatherT)
	local flag = gatherT0 <= p
	if flag and not self.ambientHidden then
		self.ambientHidden = true
		for _, v in ipairs(self.ambient or {}) do
			AmbientEggs.Claim(v.model, self)
			for _, part in ipairs(v.parts) do
				if part.Parent then
					self.ambLTM[part] = part.LocalTransparencyModifier
					part.LocalTransparencyModifier = 1
				end
			end
		end
	end
	local result = sm((p - (gatherT0 + gatherT * 0.45)) / (gatherT * 0.55))
	local now = os.clock()
	local rel = self.rel
	local arc = HuntEncounterConfig.Gather.Arc
	for chosen, egg in ipairs(self.eggs) do
		local model = egg.model
		if model and model.Parent and not egg.gone then
			local lastLift, lastLat, lastTilt

			if egg.frozen then
				lastLift = egg.frozen.lift
				lastLat = egg.frozen.lat
				lastTilt = egg.frozen.tilt
			else
				local angle = 2 * math.pi / egg.period * now + egg.phase
				lastLift = egg.lift
					+ float.BobAmp
						* math.clamp(egg.H / 4.5, 0.8, 1.8)
						* (math.sin(angle) + math.sin(2.3 * angle + 1.1) * 0.18)
				if egg.dodge then
					lastLat = egg.dodgeAmp * math.sin(2 * math.pi / dodge.Period * now + egg.dodgePh)
				else
					lastLat = 0
				end
				lastTilt = CFrame.Angles(
					egg.sway * math.sin(angle * 0.71 + 0.6),
					egg.spin * math.sin(angle * 0.37 + 0.3),
					egg.sway * 0.8 * math.sin(angle * 0.53 + 2.1)
				)
				egg.lastLift = lastLift
				egg.lastLat = lastLat
				egg.lastTilt = lastTilt
			end

			if rel and chosen == self.chosen and self.fallT and self.fallT < p then
				local clamped = math.clamp((p - self.fallT) / HuntEncounterConfig.Fall.Time, 0, 1)
				lastLift *= 1 - clamped * clamped
			end

			local cframe = CFrame.new(0, egg.H * 0.45, 0)
			local product = CFrame.new(self.right * lastLat + Vector3.yAxis * lastLift)
				* egg.pivot
				* cframe
				* lastTilt
				* cframe:Inverse()
			local cframe2 = product
			if egg.fromH and egg.H > 0 and not self.fusion then
				egg.baseScale = egg.baseScale or model:GetScale()
				local ratio = egg.fromH / egg.H
				local scale = egg.baseScale * (if eggAlpha < 1 then ratio + (1 - ratio) * sm(eggAlpha) else 1)
				if math.abs(model:GetScale() - scale) > 0.0001 then model:ScaleTo(scale) end
				if eggAlpha >= 1 then egg.fromH = nil end
			end
			if eggAlpha < 1 then
				if egg.from then
					local distance = (egg.from.Position - product.Position).Magnitude
					local position = egg.from.Position:Lerp(product.Position, eggAlpha)
						+ Vector3.yAxis * (arc * math.sin(math.pi * eggAlpha) * math.min(1, distance / 30))
					cframe2 = CFrame.new(position) * egg.from.Rotation:Lerp(product.Rotation, eggAlpha)
				else
					cframe2 = product * CFrame.new(0, -(egg.H * 0.6 + lastLift) * (1 - eggAlpha), 0)
				end
			end

			local fusion = self.fusion
			if fusion and self.chosen then
				local v = 1
				if chosen ~= self.chosen then
					local donor, fusionA, v2 = fusion:Donor(chosen, cframe2, p)
					if donor then
						cframe2 = donor
						v = v2
						egg.fusionA = fusionA
					end
				else
					v = fusion:ChosenScale()
				end
				egg.fusionBase = egg.fusionBase or model:GetScale()
				local scale = egg.fusionBase * v
				if math.abs(model:GetScale() - scale) > 0.0001 then model:ScaleTo(scale) end
			end
			model:PivotTo(cframe2)
			local alphaNow = if flag then (if egg.from then 1 else eggAlpha) else 0
			if self.pickedAt and self.chosen and chosen ~= self.chosen then
				if egg.fusionA then
					alphaNow *= egg.fusionA
				else
					alphaNow *= 1 - sm((now - self.pickedAt) / 0.5)
				end
			end
			if alphaNow ~= (egg.alphaNow or -1) then
				egg.alphaNow = alphaNow
				for _, part in ipairs(egg.parts) do
					part.LocalTransparencyModifier = 1 - alphaNow
				end
			end
			local product2 = alphaNow * result

			local mutationFx = HuntEncounterConfig.MutationFx
			local default = if egg.special then 1 else mutationFx.ByTier[egg.tier or ""] or mutationFx.Default
			if self.targeting and self.targeting.index == chosen then
				default = math.max(default, mutationFx.Targeted)
			end
			egg.mfx = (egg.mfx or default) + (default - (egg.mfx or default)) * (1 - math.exp(-elapsed / 0.12))
			if egg.look then egg.look:Update(elapsed, product2 * egg.mfx) end
			if egg.aura then egg.aura:Update(elapsed, product2) end
			if egg.outline then
				local p2 = self.p
				local v
				if self.rel then
					v = 1 - math.clamp((p - (self.pickT or self.rel.t)) / 0.2, 0, 1)
				else
					v = math.clamp((p - p2.t2) / 0.25, 0, 1)
				end
				egg.outline.OutlineTransparency = 1
					- (self.outlineAlpha or FlightEncounterConfig.OutlineAlpha) * product2 * v
			end
		end
	end
	if eggAlpha ~= self.eggAlpha and self.decorFade then
		for k, localTransparencyModifier in pairs(self.decorFade) do
			if k.Parent then
				k.LocalTransparencyModifier = math.max(localTransparencyModifier, eggAlpha)
			end
		end
	end
	self.eggAlpha = eggAlpha
end

function FlightEncounter:_updateEggs(t: number, elapsed: number)
	if not self.eggs then return end
	if self.h7 then return self:_updateEggs7(t, elapsed) end
	local p = self.p
	local eggAlpha = sm((t - (p.t1 - FlightEncounterConfig.CameraLead - 0.45)) / FlightEncounterConfig.EggFadeIn)
	local now = os.clock()
	for chosen, egg in ipairs(self.eggs) do
		local model = egg.model
		if model and model.Parent and not egg.gone then
			local v = if egg.lookName ~= "Normal" then 0.035 else 0.018
			local cframe = CFrame.Angles(
				v * math.sin(now * 2.1 + egg.phase),
				0,
				v * 0.8 * math.sin(now * 1.7 + egg.phase * 1.3)
			)
			model:PivotTo(egg.pivot * cframe)

			local alphaNow = eggAlpha
			if self.pickedAt and self.chosen and chosen ~= self.chosen then
				alphaNow = eggAlpha * (1 - sm((now - self.pickedAt) / 0.5))
			end
			if alphaNow ~= (egg.alphaNow or -1) then
				egg.alphaNow = alphaNow
				for _, part in ipairs(egg.parts) do
					part.LocalTransparencyModifier = 1 - alphaNow
				end
			end
			if egg.look then egg.look:Update(elapsed, alphaNow) end
			if egg.outline then
				local v2
				if self.rel then
					v2 = 1 - math.clamp((t - self.rel.t) / 0.2, 0, 1)
				else
					v2 = math.clamp((t - p.t2) / 0.25, 0, 1)
				end
				egg.outline.OutlineTransparency = 1
					- (self.outlineAlpha or FlightEncounterConfig.OutlineAlpha) * alphaNow * v2
			end
		end
	end
	if eggAlpha ~= self.eggAlpha and self.decorFade then
		for k, localTransparencyModifier in pairs(self.decorFade) do
			if k.Parent then
				k.LocalTransparencyModifier = math.max(localTransparencyModifier, eggAlpha)
			end
		end
	end
	self.eggAlpha = eggAlpha
end

function FlightEncounter:_makeFx()
	local currentCamera = Workspace.CurrentCamera
	if currentCamera then
		local flightEncounterGrade = Instance.new("ColorCorrectionEffect")
		flightEncounterGrade.Name = "FlightEncounterGrade"
		flightEncounterGrade.Parent = currentCamera
		self.cc = flightEncounterGrade
	end
	local eggEncounterFocus = Instance.new("ScreenGui")
	eggEncounterFocus.Name = "EggEncounterFocus"
	eggEncounterFocus.ResetOnSpawn = false
	eggEncounterFocus.IgnoreGuiInset = true
	eggEncounterFocus.ScreenInsets = Enum.ScreenInsets.None
	eggEncounterFocus.DisplayOrder = 34
	local function edge(name: string, size: UDim2, position: UDim2, anchorPoint: Vector2, rotation: number)
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.BackgroundColor3 = Color3.new(0, 0, 0)
		frame.BorderSizePixel = 0
		frame.Size = size
		frame.Position = position
		frame.AnchorPoint = anchorPoint
		frame.BackgroundTransparency = 0
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = rotation
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		uiGradient.Parent = frame
		frame.Parent = eggEncounterFocus
		return uiGradient
	end
	self.vig = {
		edge("L", UDim2.fromScale(0.26, 1), UDim2.fromScale(0, 0), Vector2.new(0, 0), 0),
		edge("R", UDim2.fromScale(0.26, 1), UDim2.fromScale(1, 0), Vector2.new(1, 0), 180),
		edge("T", UDim2.fromScale(1, 0.22), UDim2.fromScale(0, 0), Vector2.new(0, 0), 90),
		edge("B", UDim2.fromScale(1, 0.22), UDim2.fromScale(0, 1), Vector2.new(0, 1), -90),
	}
	self.lines = {}
	local random = Random.new(self.payload.ThrowId or 1)
	for i = 1, FlightEncounterConfig.SpeedLines do
		local streak = Instance.new("Frame")
		streak.Name = "Streak"
		streak.BorderSizePixel = 0
		streak.BackgroundColor3 = Color3.new(1, 1, 1)
		streak.AnchorPoint = Vector2.new(0.5, 0.5)
		streak.BackgroundTransparency = 1
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.6, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		uiGradient.Parent = streak
		streak.Parent = eggEncounterFocus
		local ang = i / FlightEncounterConfig.SpeedLines * math.pi * 2 + random:NextNumber(-0.18, 0.18)
		table.insert(self.lines, {
			f = streak,
			ang = ang,
			r = random:NextNumber(0.3, 0.75),
			len = random:NextNumber(0.08, 0.16),
			w = random:NextNumber(1.5, 3),
		})
	end
	eggEncounterFocus.Parent = LocalPlayer:WaitForChild("PlayerGui")
	self.fxGui = eggEncounterFocus
end

function FlightEncounter:FocusWeight(p: number)
	local p2 = self.p
	local result = sm((p - p2.t1) / math.max(0.05, p2.t2 + FlightEncounterConfig.Settle * 0.5 - p2.t1))
	local rel = self.rel
	if rel then
		result *= 1 - sm((p - rel.t) / FlightEncounterConfig.RestoreTime)
	end
	return result
end

function FlightEncounter:_updateFx(t: number, elapsed: number)
	local result = self:FocusWeight(t)
	if self.cc then
		self.cc.Saturation = -FlightEncounterConfig.Desaturate * result
		self.cc.Contrast = FlightEncounterConfig.Contrast * result
		self.cc.Brightness = -FlightEncounterConfig.Darken * result
	end
	if self.vig then
		local product = FlightEncounterConfig.Vignette * result
		local numberSequence = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1 - product),
			NumberSequenceKeypoint.new(0.45, 1 - product * 0.35),
			NumberSequenceKeypoint.new(1, 1),
		})
		for _, v in ipairs(self.vig) do
			v.Transparency = numberSequence
		end
	end
	if self.lines and self.fxGui then
		local absoluteSize = self.fxGui.AbsoluteSize
		if absoluteSize.X < 2 then
			local currentCamera = Workspace.CurrentCamera
			absoluteSize = currentCamera and currentCamera.ViewportSize or Vector2.new(1280, 720)
		end
		local _, v = self:U(t)
		local p = self.p

		local clamped = math.clamp(v / p.k, 0, 2)
		local v2 = math.clamp((t - (p.t1 - 0.6)) / 0.4, 0, 1) * (1 - result * 0.85)
		if self.rel then
			v2 = math.max(v2, (1 - math.clamp((t - self.rel.t) / self.rel.A, 0, 1) ^ 2) * 0.8)
		end
		local halfMagnitude = absoluteSize.Magnitude * 0.5
		for _, line in ipairs(self.lines) do
			line.r += elapsed * (clamped * 1.6 + 0.25)
			if line.r > 0.95 then line.r = 0.3 end
			local product = line.r * halfMagnitude
			local xOffset = absoluteSize.X / 2 + math.cos(line.ang) * product
			local yOffset = absoluteSize.Y / 2 + math.sin(line.ang) * product
			line.f.Position = UDim2.fromOffset(xOffset, yOffset)
			line.f.Size = UDim2.fromOffset(line.len * halfMagnitude * (math.min(1, clamped) * 0.6 + 0.4), line.w)
			line.f.Rotation = math.deg(line.ang)
			local product2 = math.clamp((line.r - 0.3) / 0.15, 0, 1) * math.clamp((0.95 - line.r) / 0.2, 0, 1)
			line.f.BackgroundTransparency = 1 - FlightEncounterConfig.SpeedLineAlpha * v2 * product2
		end
	end
end

function FlightEncounter:Dof(p: number, vector3: Vector3)
	local result = self:FocusWeight(p)
	local distance = (self.rowCenter - vector3).Magnitude
	return math.clamp(distance, 1, 200), math.clamp(distance * 0.55 + 6, 10, 50), FlightEncounterConfig.DofFar, result
end

function FlightEncounter:CameraWeight(p: number)
	local p2 = self.p
	local clamped = math.max(0, p2.t1 - FlightEncounterConfig.CameraLead)
	return sm((p - clamped) / math.max(0.05, p2.t2 + FlightEncounterConfig.Settle * 0.6 - clamped))
end

function FlightEncounter:CameraShot(p: number, vector3: Vector3)
	local cameraWeight = self:CameraWeight(p)
	if cameraWeight <= 0 then return nil, 0, 0 end
	local currentVector3 = vector3
	local rowCenter = self.rowCenter
	local rel = self.rel
	if rel and rel.t <= p then
		currentVector3 = rel.P0:Lerp(vector3, 0.45)
		local egg = self.eggs[self.chosen]
		if egg then
			rowCenter = self.rowCenter:Lerp(
				egg.ground + Vector3.yAxis * egg.H * 0.45,
				math.clamp((p - rel.t) / rel.A, 0, 1)
			)
		end
	end

	local currentCamera = Workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	local mobileK = FlightEncounterConfig.MobileK(vector.Y)

	if self.h7 then mobileK = 1 end
	local mobile = FlightEncounterConfig.Mobile

	local weaponK = math.clamp(tonumber(self.weaponK) or 1, 1, 1.9)

	local clamped = math.max(0, (tonumber(self.maxEggH) or 0) - (FlightEncounterConfig.CameraSizeRef or 4))
	local position = currentVector3
		- self.fwd
			* (
				FlightEncounterConfig.CameraBack * weaponK * (1 - mobile.CameraBackCut * mobileK)
				+ clamped * (FlightEncounterConfig.CameraSizeBack or 0)
			)
		+ Vector3.yAxis
			* (
				FlightEncounterConfig.CameraUp * weaponK ^ 0.8 * (1 - mobile.CameraUpCut * mobileK)
				+ clamped * (FlightEncounterConfig.CameraSizeUp or 0)
			)
		+ self.right * (FlightEncounterConfig.CameraSide * weaponK * (1 - mobile.SideCut * mobileK))
	local result = self:FocusWeight(p)
	local v = FlightEncounterConfig.CameraFov * cameraWeight * (1 - result)
		+ FlightEncounterConfig.CameraFocusFov * result
	local cframe = CFrame.lookAt(position, currentVector3:Lerp(rowCenter, FlightEncounterConfig.CameraLookEggs))
	local fitFov
	if mobileK > 0 then
		local chosen = if rel and rel.t <= p then self.chosen else nil

		for _ = 1, 3 do
			local degrees, v2 = self:_fitFov(cframe, vector, chosen)
			if not degrees or not v2 then
				break
			end
			local v3 = math.tan(math.rad(degrees) / 2)
			local v4 = math.atan(v2)
			local v5 = math.atan((self:_safeBottom() - mobile.SafeTop) * v3)
			cframe *= CFrame.Angles((v4 - v5) * mobileK * result, 0, 0)
		end
		fitFov = self:_fitFov(cframe, vector, chosen)
	end

	local fusion = self.fusion
	if fusion and fusion.CameraKick then
		local success, result2, v2 = pcall(fusion.CameraKick, fusion)
		if success and result2 then
			cframe *= result2
			v += v2
			if type(fitFov) == "number" then fitFov += v2 end
		end
	end
	return cframe, v, cameraWeight, fitFov, mobileK * result
end

function FlightEncounter:_fitFov(cframe: CFrame, vector: Vector2, chosen: number?)
	if not self.eggs then return nil end
	local mobile = FlightEncounterConfig.Mobile
	local ratio = vector.X / math.max(1, vector.Y)
	local maxValue, minValue = 0, math.huge
	local maxValue2, minValue2 = -math.huge, math.huge
	for i, egg in ipairs(self.eggs) do
		if (chosen == nil or chosen == i) and egg.model and egg.model.Parent and not egg.gone then
			local localPoint = cframe:PointToObjectSpace(egg.ground + Vector3.yAxis * ((egg.lift or 0) + egg.H * 0.5))
			local v = -localPoint.Z
			if v > 0.5 then
				local product = egg.R * (egg.lookName ~= "Normal" and 1.6 or 1.15)
				local halfH = egg.H * 0.5

				maxValue = math.max(maxValue, (math.abs(localPoint.X) + product) / (v * ratio * (1 - 2 * mobile.SafeX)))

				local tutorial = self.desc and self.desc.tutorial
				local sum = mobile.LabelSpace
					+ (if tutorial and i == (tutorial.Arrow or 3) then mobile.TutorialArrowSpace else 0)
				maxValue2 = math.max(maxValue2, (localPoint.Y + halfH + egg.H * sum) / v)
				minValue2 = math.min(minValue2, (localPoint.Y - halfH) / v)

				minValue = math.min(minValue, 2 * halfH / v / (2 * mobile.EggScreenHeight))
			end
		end
	end
	if minValue == math.huge then return nil end

	maxValue = math.max(maxValue, (maxValue2 - minValue2) / (2 - 2 * mobile.SafeTop - 2 * self:_safeBottom()))
	local product = math.max(maxValue, minValue) * (mobile.FitMargin or 1)
	local clamped = math.clamp(math.deg(math.atan(product) * 2), mobile.MinFov, 110)
	if RunService:IsStudio() then
		LocalPlayer:SetAttribute("FlightEncounterFit", string.format(
			"fit %.1f (size %.1f, safe %.1f) aspect %.2f span %.2f..%.2f",
			clamped,
			math.deg(math.atan(minValue) * 2),
			math.deg(math.atan(math.max(maxValue, 0.001)) * 2),
			ratio,
			0.5 - 0.5 * maxValue2 / product,
			0.5 - 0.5 * minValue2 / product
		))
	end
	return clamped, (maxValue2 + minValue2) / 2
end

function FlightEncounter:_hideServerSpear()
	local projectiles = Workspace:FindFirstChild("Projectiles")
	if not projectiles then return end
	local throwId = self.payload.ThrowId
	local function hide(descendant)
		local instance = descendant
		while instance.Parent and instance.Parent ~= projectiles do
			instance = instance.Parent
		end
		if instance:GetAttribute("ThrowId") ~= throwId then return end
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			if self.hiddenProj[descendant] == nil then
				self.hiddenProj[descendant] = descendant.LocalTransparencyModifier
			end
			descendant.LocalTransparencyModifier = 1
		end
	end
	for _, descendant in ipairs(projectiles:GetDescendants()) do
		hide(descendant)
	end
	self.projConn = projectiles.DescendantAdded:Connect(hide)
end

function FlightEncounter:_showServerSpear()
	if self.projConn then
		self.projConn:Disconnect()
		self.projConn = nil
	end
	for k, localTransparencyModifier in pairs(self.hiddenProj) do
		if k.Parent then k.LocalTransparencyModifier = localTransparencyModifier end
	end
	self.hiddenProj = {}
end

function FlightEncounter:Update(t: number)
	if RunService:IsStudio() then
		local startTime = os.clock()
		self:_update(t)
		local elapsed = os.clock() - startTime
		self.profAcc = (self.profAcc or 0) + elapsed
		self.profN = (self.profN or 0) + 1
		self.profPeak = math.max(self.profPeak or 0, elapsed)
		if self.profN % 30 == 0 then
			local count, count2, count3, count4 = 0, 0, 0, 0
			if self.folder then
				for _, descendant in ipairs(self.folder:GetDescendants()) do
					if descendant:IsA("ParticleEmitter") then
						count += 1
					elseif descendant:IsA("Light") then
						count2 += 1
					elseif descendant:IsA("Beam") then
						count3 += 1
					elseif descendant:IsA("BasePart") then
						count4 += 1
					end
				end
			end
			LocalPlayer:SetAttribute("ProfHunt", string.format(
				"avg %.3f ms peak %.3f ms over %d frames | parts %d emitters %d lights %d beams %d",
				self.profAcc / self.profN * 1000,
				self.profPeak * 1000,
				self.profN,
				count4,
				count,
				count2,
				count3
			))
		end
		return
	end
	return self:_update(t)
end

function FlightEncounter:_update(t: number)
	local now = os.clock()
	local elapsed = math.min(0.1, now - (self.lastUpdate or now))
	self.lastUpdate = now
	self.lastT = t
	local p = self.p

	if self.fusion then
		local fusion = self.fusion
		local success, result = pcall(fusion.Update, fusion, t, elapsed)
		if not success then
			warn("[FlightEncounter] fusion:", result)
			fusion.skipped = true
		end
		local rel = self.rel
		local egg = self.chosen and self.eggs and self.eggs[self.chosen]
		if rel and egg and t < rel.t and fusion.skipped and not self.fusionSkipAimed then
			self.fusionSkipAimed = true
			self:_aim(egg, t, false)
			local _rel = self.rel
		end

		local rel2 = self.rel
		if
			rel2
			and egg
			and (not fusion:Answered() or fusion:Holding())
			and t >= rel2.t - 0.02
			and (fusion:Holding() or t < fusion.t0 + fusion.T + (tonumber(HuntEncounterConfig.Fusion.WaitMax) or 0.6))
		then
			self:_aim(egg, t + 0.05, false)
		end
	end
	self:_updateEggs(t, elapsed)
	if not self.entered and p.t1 <= t then
		self.entered = true
		self.timeline = { entry = t }
		play("SlowEntry")
		self.amb = play("Ambience")

		pcall(function() require(script.Parent:WaitForChild("FlightAudio", 1)).SlowmoFade() end)
	end
	if not self.targeting and p.t2 <= t and not self.rel then
		self.timeline.settle = t
		local list = {}
		for _, egg in ipairs(self.eggs) do
			table.insert(list, {
				model = egg.model,
				shell = egg.shell,
				rarity = egg.rarity,
				look = egg.lookName,
				size = egg.size,
				hunt = egg.hunt,
				special = egg.special,
			})
		end

		self.targeting = EncounterTargeting.new(
			list,
			self.defaultIndex or 1,
			function(chosen: number, p: string) self:Pick(chosen, p) end,
			{ allLabels = self.h7 }
		)
		function self.targeting.onSwitch(value: number)
			if RunService:IsStudio() then
				LocalPlayer:SetAttribute(
					"FlightEncounterSwitches",
					(LocalPlayer:GetAttribute("FlightEncounterSwitches") or 0) + 1
				)
			end
			local playbackSpeed = FlightEncounterConfig.Audio.Lock.pitch
				and FlightEncounterConfig.Audio.Lock.pitch[math.clamp(value, 1, 3)]
				or 1
			play("Lock", playbackSpeed, 0.55)
		end

		local success, result = pcall(function()
			return require((script.Parent:WaitForChild("WorldAnnouncer", 1)))
		end)
		if success and result and result.FadeForSelection then
			pcall(result.FadeForSelection, 0.35)
		end

		if self.desc.tutorial then
			self.targeting:SetTutorial(self.desc.tutorial.Arrow or 3)
		elseif self.fusionTut then
			self.targeting:SetHint(
				self.touchHint and "Tap an egg: the other 6 FUSE into it!" or "Pick an egg: the other 6 FUSE into it!"
			)
		elseif self.touchHint then
			self.targeting:SetHint("Swipe to browse • Tap an egg to pick")
		end
		if FlightEncounterConfig.InputGrace then self.targeting:SetActive(true) end
		if RunService:IsStudio() then
			local texts = {}
			for _, egg in ipairs(self.eggs) do
				table.insert(
					texts,
					string.format("%s:%s:%s", tostring(egg.rarity), tostring(egg.lookName), tostring(egg.size))
				)
			end
			LocalPlayer:SetAttribute("FlightEncounterRow", table.concat(texts, " | "))
		end
	end
	if self.targeting and not self.rel then
		if p.t3 <= t and not self.timerStarted and self.targeting.box then
			self.timerStarted = true
			self.timeline.windowStart = t
			self.winElapsed = 0
			self.targeting:SetActive(true)
		end

		if self.timerStarted then
			self.winElapsed = (self.winElapsed or 0) + math.min(elapsed, 0.05)
			if self.winElapsed >= self.window then
				if self.desc.tutorial and not self.targeting.confirmed then
					self.targeting:SetIndex(self.desc.tutorial.Arrow or 3, true)
				end
				self.targeting:Confirm("timeout")
			end

			if self.desc.autoBest and self.winElapsed >= 0.6 and self.targeting and not self.targeting.confirmed then
				self.targeting:SetIndex(self.defaultIndex or 2, true)
				self.targeting:Confirm("auto")
			end
		end
	end
	if self.targeting then
		local v
		if self.rel then
			v = 1 - math.clamp((t - (self.pickT or self.rel.t) - FlightEncounterConfig.PulseTime) / 0.12, 0, 1)
		else
			v = math.clamp((t - p.t2) / 0.15, 0, 1)
		end
		self.targeting:Update(elapsed, v)
	end
	self:_updateFx(t, elapsed)
	if self.air then
		local rel = self.rel
		local v = if rel and rel.t <= t then (t - rel.t) / rel.A else nil
		local ratio = (t - (p.t1 - 0.1)) / EncounterAirflow.Settings.FormTime

		local t2 = if rel then rel.t else t
		local clamped = math.clamp((t2 - p.t2) / math.max(0.2, p.tW - p.t2), 0, 1)

		local v2 = self:GripCF(t)
		local tipArg = self.tipArg
		if self.getTip then
			local success, result, v3 = pcall(self.getTip, t)
			if success and result then
				v2 = result
				tipArg = v3
			end
		end
		local success, result = pcall(self.Velocity, self, t)
		local success2, result2 = pcall(
			self.air.Update,
			self.air,
			v2,
			tipArg,
			ratio,
			v,
			elapsed,
			clamped,
			if success then result else nil
		)
		if not success2 then
			warn("[FlightEncounter] airflow update:", result2)
			self.air:Destroy()
			self.air = nil
		end
	end
end

function FlightEncounter:_aim(egg, t: number, flag: boolean, p: number?, p2: number?)
	p = p or (if egg.frozen then egg.frozen.lift else 0)
	local pathU = self:_pathU(t)
	local cframeAt = self:CFrameAt(pathU)

	local flag2 = not egg.isCenter
		or egg.lookName ~= "Normal"
		or math.abs((egg.mul or 1) - 1) > 0.001
		or math.abs((self.eggK or 1) - 1) > 0.001
	local v

	if flag2 then
		if flag or not self.aimCF then
			local hatchCine2 = hatchCine()
			local aimScale

			if self.payload.EggStrike then
				if self.aimScale and p2 then
					aimScale = self.aimScale * p2
				else
					local ratio = (egg.mul or 1) / (EggMutationLooks.SizeScale[egg.size or "Normal"] or 1)
					aimScale = (self.payload.EggStrike.eggScale or StrikeEgg.ScaleFor(self.payload))
						* ratio
						* (self.eggK or 1)
				end
				self.aimScale = aimScale
			end
			if hatchCine2 then
				hatchCine2.Retarget(self.payload, egg.ground, aimScale, egg.lookName)
			else
				self.payload.Ground = egg.ground
			end
			local clientTarget = self.payload.ClientTarget or egg.ground
			local result = ThrowMath.Build(
				self.payload.Start,
				clientTarget,
				self.payload.Apex,
				self.payload.Duration,
				self.tipArg
			)
			v = ThrowMath.FinalCFrame(result)
			self.aimCF = v
		else
			v = self.aimCF
		end
		self.offCenter = not egg.isCenter
	else
		v = ThrowMath.FinalCFrame(self.traj)
	end
	local finalCF = v
	if p > 0 then v += Vector3.yAxis * p end
	local position, position2 = cframeAt.Position, v.Position
	local distance = (position2 - position).Magnitude
	self.rel = {
		t = t, u = pathU, A = FlightEncounterConfig.AccelTime, P0 = position, P1 = position
			+ cframeAt.LookVector * distance * 0.35,
		P2 = position2 - v.LookVector * distance * 0.45 * (FlightEncounterConfig.AccelArrive / 1.9), P3 = position2, finalCF = v,
		groundCF = if p > 0 then finalCF else nil, fall = if p > 0 then HuntEncounterConfig.Fall.Time else nil,
	}
	self.fallT = if p > 0 then t + FlightEncounterConfig.AccelTime else nil
	self.finalCF = finalCF
end

function FlightEncounter:_fusionApply(lookName: string, size: string, p: number)
	local egg = self.chosen and self.eggs and self.eggs[self.chosen]
	if not egg then return end
	if lookName ~= egg.lookName then
		if egg.look then pcall(egg.look.Destroy, egg.look) end
		egg.look = EggMutationLooks.Apply(egg.model, lookName, egg.R * p, egg.H * p)
		egg.lookName = lookName
		local def = EggMutationLooks.Defs[lookName]
		egg.tint = def and def.tint and def.tint.Shell or egg.tint
		egg.material = def and def.material or egg.material

		if egg.outline and EggMutationLooks.IsSpecial(lookName) then
			egg.outline:Destroy()
			egg.outline = nil
		end
	end
	egg.size = size
	egg.H *= p
	egg.R *= p
	egg.mul = (egg.mul or 1) * p
	egg.fusionBase = (egg.fusionBase or egg.model:GetScale()) * p
	local rel = self.rel
	if rel and (self.lastT or 0) < rel.t then self:_aim(egg, rel.t, true, nil, p) end
	if RunService:IsStudio() then
		LocalPlayer:SetAttribute("FusionShown", size .. ":" .. lookName)
	end
end

function FlightEncounter:Pick(chosen: number, p: string)
	if self.rel or not self.eggs or not self.eggs[chosen] then return end
	local lastT = self.lastT or 0
	if self.getTime then lastT = math.max(lastT, self.getTime()) end
	local pathU = self:_pathU(lastT)
	self:CFrameAt(pathU)
	local egg = self.eggs[chosen]
	self.chosen = chosen
	self.pickHow = p
	self.pickedAt = os.clock()

	if self.desc and self.desc.enc then sendTutorialPick(self.payload, egg.descIndex or chosen) end

	local v = 0
	if self.h7 then
		local lastLift = egg.lastLift or egg.lift or 0
		local lastLat = egg.lastLat or 0
		egg.frozen = { lift = lastLift, lat = lastLat, tilt = egg.lastTilt or CFrame.identity }
		v = lastLift
		if math.abs(lastLat) > 0.05 then
			local position = egg.pivot.Position + self.right * lastLat
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = excludeList({ self.folder })
			local raycastResult = Workspace:Raycast(
				position + Vector3.new(0, 6, 0),
				Vector3.new(0, -14, 0),
				raycastParams
			)
			if raycastResult then
				egg.ground = raycastResult.Position
			else
				egg.ground = Vector3.new(position.X, egg.ground.Y, position.Z)
			end
			egg.isCenter = false
		end
	end

	local currentT = lastT
	if
		self.h7
		and HuntEncounterConfig.Fusion
		and HuntEncounterConfig.Fusion.Enabled ~= false
		and #self.eggs > 1
		and not self.fusion
	then
		local success, result = pcall(EggFusionFx.new, self, chosen, lastT)
		if success and result then
			self.fusion = result
			currentT = lastT + result.T
		else
			warn("[FlightEncounter] fusion fx:", result)
		end
	end
	self.pickT = lastT
	self:_aim(egg, currentT, true, v)
	if self.timeline then
		self.timeline.pick = lastT
		self.timeline.how = p
		self.timeline.reaction = if self.timeline.windowStart then lastT - self.timeline.windowStart else nil
	end
	local playbackSpeed = FlightEncounterConfig.Audio.Lock.pitch
		and FlightEncounterConfig.Audio.Lock.pitch[math.clamp(chosen, 1, 3)]
		or 1
	play("Lock", playbackSpeed)
	play("Accel")
	if self.amb then
		local amb = self.amb
		self.amb = nil
		task.spawn(function()
			local volume = amb.Volume
			local startTime = os.clock()
			local fadeOut = FlightEncounterConfig.Audio.Ambience.fadeOut or 0.25
			while amb.Parent and os.clock() - startTime < fadeOut do
				amb.Volume = volume * (1 - (os.clock() - startTime) / fadeOut)
				task.wait()
			end
			amb:Destroy()
		end)
	end
	if RunService:IsStudio() then
		LocalPlayer:SetAttribute("FlightEncounterPick", string.format("%d %s t=%.2f", chosen, p, lastT))
	end
end

function FlightEncounter:OnLanded()
	self.landed = true
	if self.fusion then
		self.fusion:Destroy()
		self.fusion = nil
	end
	if self.timeline then self.timeline.impact = self.lastT end
	if self.strikeHidden then
		local hatchCine2 = hatchCine()
		if hatchCine2 then hatchCine2.SetStrikeHidden(self.payload, false) end
		self.strikeHidden = false
	end
	local egg = self.chosen and self.eggs and self.eggs[self.chosen]
	if not self.payload.EggStrike and egg then
		egg.gone = true
		if egg.look then egg.look:Destroy() end
		egg.model:Destroy()
	elseif egg then
		egg.gone = true
		if egg.look then egg.look:Destroy() end
		egg.model:Destroy()
	end
	if not self.offCenter or self.payload.EggStrike then self:_showServerSpear() end
	if self.targeting then
		self.targeting:Destroy()
		self.targeting = nil
	end
	if self.air then
		self.air:Destroy()
		self.air = nil
	end
	local eggs = self.eggs
	local folder = self.folder
	self.folder = nil
	task.spawn(function()
		local startTime = os.clock()
		local scales = {}
		for _, egg in ipairs(eggs or {}) do
			if not egg.gone and egg.model.Parent then scales[egg] = egg.model:GetScale() end
		end
		while os.clock() - startTime < 0.24 do
			local remaining = 1 - sm((os.clock() - startTime) / 0.24)
			for k, scale in pairs(scales) do
				if k.model.Parent then k.model:ScaleTo(math.max(0.02, scale * remaining)) end
			end
			task.wait()
		end
		for _, egg in ipairs(eggs or {}) do
			if egg.look then egg.look:Destroy() end
		end
		if folder then folder:Destroy() end
	end)

	local cc, fxGui = self.cc, self.fxGui
	self.cc, self.fxGui, self.vig, self.lines = nil, nil, nil, nil
	task.spawn(function()
		local startTime = os.clock()
		local saturation = cc and cc.Saturation or 0
		local contrast = cc and cc.Contrast or 0
		local brightness = cc and cc.Brightness or 0
		while os.clock() - startTime < FlightEncounterConfig.RestoreTime do
			local remaining = 1 - (os.clock() - startTime) / FlightEncounterConfig.RestoreTime
			if cc then
				cc.Saturation, cc.Contrast, cc.Brightness = saturation * remaining, contrast * remaining, brightness * remaining
			end
			task.wait()
		end
		if cc then cc:Destroy() end
		if fxGui then fxGui:Destroy() end
	end)
	if self.watch then
		self.watch:Disconnect()
		self.watch = nil
	end
	if RunService:IsStudio() and self.timeline then
		local timeline = self.timeline
		LocalPlayer:SetAttribute("FlightEncounterTimeline", string.format(
			"entry %.2f settle %.2f window %.2f pick %.2f (%s, reaction %s) impact %.2f oldImpact %.2f",
			timeline.entry or -1,
			timeline.settle or -1,
			timeline.windowStart or -1,
			timeline.pick or -1,
			tostring(timeline.how),
			if timeline.reaction then string.format("%.2f", timeline.reaction) else "-",
			timeline.impact or -1,
			self.D
		))
	end
end

function FlightEncounter:Destroy()
	if self.destroyed then return end
	self.destroyed = true
	if self.fusion then
		pcall(self.fusion.Destroy, self.fusion)
		self.fusion = nil
	end

	if self.desc and self.desc.enc and not self.chosen then
		sendTutorialPick(self.payload, self.desc.enc.Fallback or self.desc.default or 2)
	end
	if self.watch then
		self.watch:Disconnect()
		self.watch = nil
	end
	if self.targeting then
		self.targeting:Destroy()
		self.targeting = nil
	end
	if self.amb then
		self.amb:Destroy()
		self.amb = nil
	end
	if self.air then
		self.air:Destroy()
		self.air = nil
	end
	if self.cc then
		self.cc:Destroy()
		self.cc = nil
	end
	if self.fxGui then
		self.fxGui:Destroy()
		self.fxGui = nil
	end
	for _, egg in ipairs(self.eggs or {}) do
		if egg.look then pcall(egg.look.Destroy, egg.look) end
	end
	if self.folder then
		self.folder:Destroy()
		self.folder = nil
	end

	local ambient, _ambLTM = self.ambient, self.ambLTM
	self.ambient, self.ambLTM = nil, nil
	if ambient and #ambient > 0 then
		local ambientHidden = self.ambientHidden
		task.spawn(function()
			if ambientHidden then
				local startTime = os.clock()
				task.wait(0.5)

				local function away(): boolean
					if LocalPlayer:GetAttribute("ThrowMeterActive") == true then return false end
					local currentCamera = Workspace.CurrentCamera
					return LocalPlayer:GetAttribute("InThrowCinematic") == true
						or currentCamera ~= nil and currentCamera.CameraType == Enum.CameraType.Scriptable
				end
				while away() and os.clock() - startTime < 65 do
					task.wait(0.25)
				end
			end
			local modelSet = {}
			for _, v in ipairs(ambient) do
				if AmbientEggs.Owner(v.model) == self then
					AmbientEggs.Release(v.model)
					modelSet[v.model] = true
				end
			end
			if not ambientHidden then return end
			local startTime = os.clock()
			while os.clock() - startTime < 0.7 do
				local localTransparencyModifier = 1 - sm((os.clock() - startTime) / 0.7)
				for _, v in ipairs(ambient) do
					if modelSet[v.model] and AmbientEggs.Owner(v.model) == nil then
						for _, part in ipairs(v.parts) do
							if part.Parent then
								part.LocalTransparencyModifier = localTransparencyModifier
							end
						end
					end
				end
				task.wait()
			end
			for _, v in ipairs(ambient) do
				if modelSet[v.model] and AmbientEggs.Owner(v.model) == nil then
					for _, part in ipairs(v.parts) do
						if part.Parent then part.LocalTransparencyModifier = 0 end
					end
				end
			end
		end)
	end
	for k, localTransparencyModifier in pairs(self.fadedDecor or {}) do
		if k.Parent then k.LocalTransparencyModifier = localTransparencyModifier end
	end
	self.fadedDecor = {}
	local decorFade = self.decorFade
	self.decorFade = nil
	if decorFade and next(decorFade) then
		task.spawn(function()
			local startTime = os.clock()
			while os.clock() - startTime < 0.6 do
				local remaining = 1 - (os.clock() - startTime) / 0.6
				for k, v in pairs(decorFade) do
					if k.Parent then k.LocalTransparencyModifier = v + (1 - v) * remaining end
				end
				task.wait()
			end
			for k, localTransparencyModifier in pairs(decorFade) do
				if k.Parent then k.LocalTransparencyModifier = localTransparencyModifier end
			end
		end)
	end
	if self.strikeHidden then
		local hatchCine2 = hatchCine()
		if hatchCine2 then pcall(hatchCine2.SetStrikeHidden, self.payload, false) end
		self.strikeHidden = false
	end

	if not self.landed or not self.offCenter or self.payload.EggStrike then
		self:_showServerSpear()
	end
	if self.projConn then
		self.projConn:Disconnect()
		self.projConn = nil
	end
end

return FlightEncounter