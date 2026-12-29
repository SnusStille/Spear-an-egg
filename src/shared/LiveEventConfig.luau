local OwnerConfig = require(script.Parent:WaitForChild("OwnerConfig"))

local LiveEventConfig = {}

LiveEventConfig.ProductionEnabled = true

-- UI-gating only (which clients may SEE admin panels). Authorization is
-- enforced server-side by OwnerAuth. Resolves dynamically: Studio, the
-- configured owner, or the experience CreatorId. (Previously contained a
-- hardcoded former-owner UserId; removed in the Stilledev migration.)
LiveEventConfig.AdminUserIds = setmetatable({}, {
	__index = function(_, id)
		return OwnerConfig.IsOwnerUserId(id)
	end,
})

-- ServerMain sets the staff badge before loading the profile. Wait for
-- replication on a cold join. The server independently checks every action.
function LiveEventConfig.CanOpenAdmin(player)
	if OwnerConfig.IsOwnerUserId(player.UserId) then return true end
	while player:GetAttribute("DataLoaded") ~= true and not player:GetAttribute("StilleRole") do
		player:GetAttributeChangedSignal("DataLoaded"):Wait()
	end
	local role = player:GetAttribute("StilleRole")
	return role == "Owner" or role == "Admin"
end

LiveEventConfig.Caps = { Luck = 14000, Money = 4, XP = 4 }
LiveEventConfig.MaxBoostMinutes = 240
LiveEventConfig.MaxEventMinutes = 360
LiveEventConfig.MaxScheduleHours = 168
LiveEventConfig.MaxRewardSpins = 10
LiveEventConfig.MaxRewardCharges = 10
LiveEventConfig.AnnounceMaxLen = 200

LiveEventConfig.Presets = {
	CelestialAwakening = {
		Name = "THE CELESTIAL AWAKENING",
		Enabled = true,
		DefaultMinutes = 60,
		Phases = {
			{ Id = "CelestialNight", Name = "Celestial Night", share = 0.25 },
			{ Id = "SolarEclipse", Name = "Black Hole Awakening", share = 0.25 },
			{ Id = "AstralStorm", Name = "Astral Storm", share = 0.25 },
			{ Id = "DivineAwakening", Name = "Divine Awakening", share = 0.25 },
		},
	},
}

function LiveEventConfig.PhaseAt(data, p: number)
	if type(data) ~= "table" or not data.preset then return nil, nil, 0, 0 end
	local preset = LiveEventConfig.Presets[data.preset]
	if not preset then return nil, nil, 0, 0 end

	local difference = (data.endAt or p) - (data.startAt or p)
	if p < (data.startAt or 0) or p >= (data.endAt or 0) or difference <= 0 then
		return nil, nil, 0, 0
	end
	if data.stoppedAt and data.stoppedAt >= (data.startAt or 0) then return nil, nil, 0, 0 end
	if type(data.phase) == "number" and preset.Phases[data.phase] then
		return data.phase, preset.Phases[data.phase], p - (data.phaseAt or data.startAt or p), math.huge
	end
	local difference2 = p - data.startAt
	local sum = 0
	for i, phase in ipairs(preset.Phases) do
		local product = difference * phase.share
		if difference2 < sum + product or i == #preset.Phases then
			return i, phase, difference2 - sum, product
		end
		sum += product
	end
	return nil, nil, 0, 0
end

LiveEventConfig.Recurring = {
	Removed = true,
	ProductionEnabled = true,
	Name = "ASTRAL STORM",
	PhaseId = "AstralStorm",
	Period = 1800,
	Active = 900,
	Luck = 2,
	Music = "rbxassetid://126674861912878",
	MusicVolume = 0.3,
	WarnBefore = 30,
}

LiveEventConfig.Snowfall = {
	ProductionEnabled = true,
	Name = "BLIZZARD",
	PhaseId = "LuckySnowfall",
	Active = 1200,
	Cooldown = 1200,
	Luck = 2,
	AutoStart = true,
	AutoVersion = "awakening-2026-12-03",
	FirstDelay = 900,
	Icon = "rbxassetid://74401077505339",
	Particle = "rbxassetid://104499231386831",
}

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
function LiveEventConfig.SnowCycle()
	local snowfall = LiveEventConfig.Snowfall
	if RunService:IsStudio() then
		local snowStudioCycle = tonumber(ReplicatedStorage:GetAttribute("SnowStudioCycle"))
		if snowStudioCycle and snowStudioCycle >= 10 then
			return snowStudioCycle + snowStudioCycle / 3, snowStudioCycle
		end
	end
	return snowfall.Active + snowfall.Cooldown, snowfall.Active
end

function LiveEventConfig.SnowAt(data, p: number)
	local snow = if type(data) == "table" and type(data.snow) == "table" then data.snow else nil
	local epoch = snow and tonumber(snow.epoch)
	if not snow or snow.enabled ~= true or not epoch then
		return { active = false, left = nil, reason = "disabled", enabled = false }
	end
	if ReplicatedStorage:GetAttribute("SnowGate") ~= true then
		return { active = false, left = nil, reason = "off", enabled = true }
	end
	if LiveEventConfig.ManualActive(data, p) then
		return { active = false, left = data.endAt - p, reason = "manual", enabled = true }
	end
	local snowCycle, v = LiveEventConfig.SnowCycle()

	if epoch > p then
		return { active = false, left = epoch - p, reason = "cooldown", enabled = true }
	end
	local remainder = (p - epoch) % snowCycle
	if v > remainder then
		return { active = true, left = v - remainder, reason = "snow", enabled = true }
	end
	return { active = false, left = snowCycle - remainder, reason = "cooldown", enabled = true }
end
function LiveEventConfig.ManualActive(data, p: number): boolean
	return type(data) == "table"
		and data.preset ~= nil
		and type(data.startAt) == "number"
		and type(data.endAt) == "number"
		and p >= data.startAt
		and p < data.endAt
		and not (data.stoppedAt and data.stoppedAt >= data.startAt)
end
function LiveEventConfig.AutoCycle()
	local recurring = LiveEventConfig.Recurring
	if RunService:IsStudio() then
		local astralStudioCycle = tonumber(ReplicatedStorage:GetAttribute("AstralStudioCycle"))
		if astralStudioCycle and astralStudioCycle >= 10 then
			return astralStudioCycle, astralStudioCycle / 2
		end
	end
	return recurring.Period, recurring.Active
end

function LiveEventConfig.AutoPhase(x: number)
	local autoCycle, v = LiveEventConfig.AutoCycle()
	local astralEpoch = tonumber(ReplicatedStorage:GetAttribute("AstralEpoch"))
	if not astralEpoch then return nil, autoCycle, v end
	return (x - astralEpoch) % autoCycle, autoCycle, v
end

function LiveEventConfig.AutoAt(data, p: number)
	if LiveEventConfig.Recurring.Removed then
		return { active = false, left = nil, reason = "removed", luck = 1, schedActive = false }
	end
	local auto = if type(data) == "table" and type(data.auto) == "table" then data.auto else {}
	local luck = math.clamp(tonumber(auto.luck) or LiveEventConfig.Recurring.Luck, 1, LiveEventConfig.Caps.Luck)
	local autoPhase, autoCycle, v = LiveEventConfig.AutoPhase(p)
	if not autoPhase then
		return { active = false, left = nil, reason = "off", luck = luck, schedActive = false }
	end
	local flag = autoPhase < v
	local left = if flag then v - autoPhase else autoCycle - autoPhase
	if ReplicatedStorage:GetAttribute("AstralAutoGate") ~= true then
		return { active = false, left = nil, reason = "off", luck = luck, schedActive = flag }
	end
	if auto.disabled then
		return { active = false, left = nil, reason = "disabled", luck = luck, schedActive = flag }
	end
	if LiveEventConfig.ManualActive(data, p) then
		return { active = false, left = data.endAt - p, reason = "manual", luck = luck, schedActive = flag }
	end

	local snowAt = LiveEventConfig.SnowAt(data, p)
	if snowAt.active then
		return { active = false, left = snowAt.left, reason = "snow", luck = luck, schedActive = flag }
	end
	local untilAt = tonumber(auto.untilAt)
	if untilAt and untilAt > p then
		if auto.force == "start" then
			return { active = true, left = untilAt - p, reason = "forced", luck = luck, schedActive = flag }
		end
		if auto.force == "stop" then
			local remainder = (autoPhase + (untilAt - p)) % autoCycle
			local left2 = if v > remainder then untilAt - p else untilAt - p + (autoCycle - remainder)
			return { active = false, left = left2, reason = "stopped", luck = luck, schedActive = flag }
		end
	end
	return { active = flag, left = left, reason = "schedule", luck = luck, schedActive = flag }
end

function LiveEventConfig.BoostsAt(data, p: number)
	local clampedBoosts = { Luck = 1, Money = 1, XP = 1 }
	local boosts = type(data) == "table" and data.boosts
	if type(boosts) == "table" and boosts.untilAt and p < boosts.untilAt and p >= (boosts.fromAt or 0) then
		for k in pairs(clampedBoosts) do
			local boost = tonumber(boosts[k])
			if boost and boost == boost then
				clampedBoosts[k] = math.clamp(boost, 1, LiveEventConfig.Caps[k])
			end
		end
	end
	local autoAt = LiveEventConfig.AutoAt(data, p)
	if autoAt.active then clampedBoosts.Luck = math.max(clampedBoosts.Luck, autoAt.luck) end

	local snowAt = LiveEventConfig.SnowAt(data, p)
	if snowAt.active then
		clampedBoosts.Luck = math.max(
			clampedBoosts.Luck,
			math.clamp(LiveEventConfig.Snowfall.Luck, 1, LiveEventConfig.Caps.Luck)
		)
	end
	return clampedBoosts
end

LiveEventConfig.PromoCountdown = {
	Title = "BIG EVENT IN",
	Times = { 1797517800, 1797541200 },
	ShowBefore = 86400,
	HoldAfter = 1200,

	Sign = {
		Title = "CELESTIAL RAID",
		Status = { "WAVE 1 BEGINS IN", "WAVE 2 BEGINS IN" },
		Tag = "Live Admin Event",
	},
}
function LiveEventConfig.PromoAt(x: number)
	local promoCountdown = LiveEventConfig.PromoCountdown
	if type(promoCountdown) ~= "table" or type(promoCountdown.Times) ~= "table" then
		return nil, false
	end
	local minTime
	for _, time in ipairs(promoCountdown.Times) do
		if
			type(time) == "number"
			and x < time + (promoCountdown.HoldAfter or 0)
			and x >= time - (promoCountdown.ShowBefore or 0)
			and (not minTime or time < minTime)
		then
			minTime = time
		end
	end
	if not minTime then return nil, false end
	return math.max(0, minTime - x), minTime <= x, table.find(promoCountdown.Times, minTime)
end

LiveEventConfig.Disco = {
	Name = "STILLE'S DISCO PARTY!", OwnerUserId = OwnerConfig.GetOwnerUserId(), DefaultSeconds = 120, MinSeconds = 30, MaxSeconds = 3600, ForceDefaultSeconds = 10,
	ForceMaxSeconds = 600, DanceSpeed = 1.2, ForceLoopStep = 5, Lead = 3, PreviewPlaceId = 119256503895137, SoundId = "rbxassetid://5410086218",
	Volume = 0.55, BPM = 125, Beat0 = 0.04, StartBeat = 64, DropBeat = 96, LoopStartBeat = 64, LoopBeat = 320,

	Energy = { { 96, 160 }, { 228, 288 } },
	SegmentBeats = 16,
	FinaleSeconds = 5,

	Dances = {
		{ Name = "Crab Rave Dance", EmoteId = 113562420001370, AnimationId = "rbxassetid://117232419806929" },
		{ Name = "Hakari Dance", EmoteId = 122147154162464, AnimationId = "rbxassetid://76433312581986" },
		{ Name = "Nervy Dance", EmoteId = 125328720114284, AnimationId = "rbxassetid://109528970531337" },
		{ Name = "Popular", EmoteId = 71302743123422, AnimationId = "rbxassetid://136499518233769" },
		{ Name = "Harley Dance", EmoteId = 119258520125004, AnimationId = "rbxassetid://71142093608036" },
		{ Name = "Summer Flow", EmoteId = 94992117850165, AnimationId = "rbxassetid://116898333122352" },
		{ Name = "Rat Dance", EmoteId = 83606297144428, AnimationId = "rbxassetid://121134497756269" },
		{ Name = "Floss Dance", EmoteId = 5917570207, AnimationId = "rbxassetid://88322951217933" },
		{ Name = "Fry Dance", EmoteId = 124799741487022, AnimationId = "rbxassetid://138690704891701" },
		{ Name = "Break Dance", EmoteId = 5915773992, AnimationId = "rbxassetid://107052151839425" },
		{ Name = "Zero Two Dance", EmoteId = 95385842020103, AnimationId = "rbxassetid://131045984906577" },
		{ Name = "Jumpstyle", EmoteId = 133248139921782, AnimationId = "rbxassetid://106538919185097" },
		{ Name = "Sturdy Dance", EmoteId = 122687759897103, AnimationId = "rbxassetid://85162284357439" },
		{ Name = "Baby Dance", EmoteId = 4272484885, AnimationId = "rbxassetid://102162055838362" },
	},
	AvatarScale = 10,
	AvatarGround = Vector3.new(-70, 44.6, -14),
	StageCenter = Vector3.new(-71, 43, -14),

	StageSize = Vector2.new(28, 20),
	AvatarFace = Vector3.new(0, 43, 34),
	BallPos = Vector3.new(0, 47, 10),
	BallRadius = 5.5,
	FloorY = 8.6,
	BeamRadius = 32,
}
function LiveEventConfig.DiscoBeat(x: number)
	local disco = LiveEventConfig.Disco
	return (x - disco.Beat0) / (60 / disco.BPM)
end

function LiveEventConfig.DiscoSongPos(position: number)
	local disco = LiveEventConfig.Disco
	local v = 60 / disco.BPM
	position = math.max(0, position)
	local product = (disco.LoopBeat - disco.StartBeat) * v
	if position < product then return disco.Beat0 + disco.StartBeat * v + position end
	local product2 = (disco.LoopBeat - disco.LoopStartBeat) * v
	return disco.Beat0 + disco.LoopStartBeat * v + (position - product) % product2
end

function LiveEventConfig.DiscoDropT()
	local disco = LiveEventConfig.Disco
	return (disco.DropBeat - disco.StartBeat) * (60 / disco.BPM)
end
function LiveEventConfig.DiscoFinaleT(x: number)
	local disco = LiveEventConfig.Disco
	local v = 60 / disco.BPM
	local discoDropT = LiveEventConfig.DiscoDropT()
	return discoDropT + math.max(0, math.floor((x - disco.FinaleSeconds - discoDropT) / v)) * v
end

function LiveEventConfig.DiscoAt(p, p2: number)
	local disco = if type(p) == "table" and type(p.disco) == "table" then p.disco else nil
	if not disco or type(disco.startAt) ~= "number" or type(disco.endAt) ~= "number" then
		return false, 0, 0, disco
	end
	if disco.stoppedAt then return false, 0, 0, disco end
	if disco.endAt <= p2 then return false, 0, 0, disco end
	return disco.startAt <= p2, p2 - disco.startAt, disco.endAt - p2, disco
end

return LiveEventConfig