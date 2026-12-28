local OwnerConfig = require(script.Parent:WaitForChild("OwnerConfig"))

local AdminEventConfig = {}

-- Resolved dynamically (configured owner or experience CreatorId).
-- Previously a hardcoded former-owner UserId; removed in the Stilledev
-- ownership migration. Server authorization uses OwnerAuth; this value is
-- for client ceremony/host presentation.
AdminEventConfig.OwnerUserId = OwnerConfig.GetOwnerUserId()
AdminEventConfig.OwnerName = "Stille"
AdminEventConfig.Title = "THE GRAND HUNT"
AdminEventConfig.Kicker = "ADMIN EVENT"
AdminEventConfig.HostRole = "MASTER OF THE HUNT"
AdminEventConfig.PropSpear = "Starpiercer_Spear"

AdminEventConfig.CrossServer = false
AdminEventConfig.Topic = "AdminEvent_v1"
AdminEventConfig.GlobalLead = 8

AdminEventConfig.LineCF = CFrame.new(0, 8, 27)
AdminEventConfig.HoldOffset = Vector3.new(0, -48, 0)
AdminEventConfig.Line = { Spacing = 4.6, Pad = 2.2, PerLine = 20, LineGap = 4.4, OwnerEntry = 18 }

AdminEventConfig.Fade = { Out = 0.85, In = 1.1, Exit = 0.6, ExitIn = 0.9 }
AdminEventConfig.Prep = { Min = 2, Max = 12 }
AdminEventConfig.Lead = 0.5

AdminEventConfig.Bars = {
	Target = 2.25,
	Min = 0.06,
	Max = 0.115,
	Slide = 1,
	Out = 0.8,
}

AdminEventConfig.T = {
	Reveal = 0,
	OwnerEnter = 2.79,
	FirstTransfer = 7.15,
}
AdminEventConfig.Pace = {
	EntryDist = 12,
	EntrySpeed = 3.6,
	Turn = 0.45,
	Present = 1.75,
	FirstLead = 0.6,
	FirstAfter = 1.7,
	ShotMin = 2.3,
	ShotMinCrowd = 1.6,
	ShotMax = 3,
	ShotTr = 1,
	MaxShown = 13,
	Stomp = 0.26,
	HeroLead = 0.8,
	Complete = 2.4,
}

AdminEventConfig.Ceremony = {
	Variants = { "present", "inspect", "push", "adjust", "tap" },
	FullMax = 4,
	WalkStep = 1.5,
	Leave = 0.35,
	Pre = { present = 0, inspect = 1, push = 0, adjust = 0, tap = 0 },
	Post = { present = 1.5, inspect = 1.5, push = 2.5, adjust = 2.55, tap = 2.5 },
	SnapWindow = 0.28,
}

function AdminEventConfig.Timeline(x: number)
	local pace = AdminEventConfig.Pace
	local music = AdminEventConfig.Music
	local ceremony = AdminEventConfig.Ceremony
	local items = {}
	if x <= 0 then
		local hero = AdminEventConfig.T.OwnerEnter + 3
		return {
			items = items,
			Hero = hero,
			Ready = hero + pace.HeroLead,
			Complete = hero + pace.HeroLead + pace.Complete,
		}
	end
	local function snap(p: number, p2: number)
		local rounded = math.floor((p - music.BeatOffset) / music.Beat + 0.5)
		local sum = music.BeatOffset + rounded * music.Beat
		return if math.abs(sum - p) <= p2 then sum else p
	end
	local count = math.min(x, ceremony.FullMax)
	for i = 1, count do
		local variant = ceremony.Variants[(i - 1) % #ceremony.Variants + 1]
		local item = { kind = "full", variant = variant }
		if i == 1 then
			item.tr = AdminEventConfig.T.FirstTransfer
			item.arrive = item.tr - pace.Present - pace.Turn
			item.start = item.arrive - pace.FirstLead
			item.walkStart = item.arrive - pace.EntryDist / pace.EntrySpeed
		else
			local item2 = items[i - 1]
			item.walkStart = item2.stop - ceremony.Leave
			local sum = item.walkStart + ceremony.WalkStep + pace.Turn + ceremony.Pre[variant] + pace.Present
			local tr = music.BeatOffset + math.ceil((sum - 0.08 - music.BeatOffset) / music.Beat) * music.Beat
			item.tr = tr
			item.arrive = tr - pace.Present - ceremony.Pre[variant] - pace.Turn
			item.start = item.walkStart
		end
		item.stop = item.tr + ceremony.Post[variant]
		table.insert(items, item)
	end
	local start = items[#items].stop

	local count2 = x - count
	local sum = pace.HeroLead + pace.Stomp
	local sum2 = start + count2 * pace.ShotMinCrowd + sum
	local stomp
	for _, accent in ipairs(music.Accents) do
		if accent >= sum2 - 0.05 and accent <= sum2 + 2.5 then
			stomp = accent
			break
		end
	end

	stomp = stomp or sum2
	local v = if count2 > 0 then math.min(pace.ShotMax, (stomp - sum - start) / count2) else 0
	local start2 = start
	for i = 1, count2 do
		local stop = if i == count2 then start2 + count2 * v else snap(start2 + i * v, 0.2)
		table.insert(items, {
			kind = "quick",
			start = start,
			tr = start + math.min(pace.ShotTr, (stop - start) * 0.45),
			stop = stop,
		})
		start = stop
	end
	local ready = stomp - pace.Stomp
	local hero = math.min(start + 0.2, ready - 0.6)
	return { items = items, Hero = hero, Ready = ready, Stomp = stomp, Complete = ready + pace.Complete }
end

AdminEventConfig.Music = {
	SoundId = "", Start = 28.5, Volume = 0.17600000000000002, FadeIn = 1.6, Intro = 0.4, SwellFrom = 2.79, SwellTo = 7.15, FadeOut = 0.6, ResyncAbove = 0.12,
	DuckDb = -60, DuckIn = 1.2, DuckOut = 2, Credit = "Music: Ross Bugden - Fall", Beat = 0.5457, BeatOffset = 0.05,

	Accents = {
		7.15, 9.34, 11.52, 13.7, 15.9, 18.06, 20.25, 25.68, 26.51, 28.02, 28.7, 30.08, 30.88, 32.39, 33.49, 35.4, 36.77, 38.23, 41.14,
		47.02, 48.26, 51.66, 54.79, 59.3, 62.75, 64.4, 66.74, 70.18, 72.62,
	},
	Silence = { 22.4, 25.6 },
	Drop = 25.68,
}

AdminEventConfig.Soundtrack = {
	Enabled = true,
	FadeIn = 1,
	Track1 = { Id = "rbxassetid://1839961091", Volume = 0.666, PhraseEnd = 48.55, Phrase = 6, Lead = 1.6 },

	Track2 = { Id = "rbxassetid://9043586295", Volume = 0.908, From = 98, FadeIn = 1.2 },
	BattleOut = 2.5,
	Silence = { Depth = 0.3, In = 0.3, Out = 0.12 },
	EndFade = 3.5,
	ResyncAbove = 0.15,
}

AdminEventConfig.MusicCues = { Phase1Reveal = 28.5, Phase2Throw = 0, Phase3Raid = 0, Phase4Ceremony = 0 }

AdminEventConfig.Sfx = {
	Step = {
		Ids = { "rbxassetid://106739518638082", "rbxassetid://91416631108921" },
		Volume = 0.55,
		Onset = 0.01,
		Min = 8,
		Max = 70,
	},
	Cloth = { Ids = { "rbxassetid://99182926095675" }, Volume = 0.4, Onset = 0.03, Min = 6, Max = 40 },
	SpearHandle = { Ids = { "rbxassetid://101652760931126" }, Volume = 0.5, Onset = 0.01, Min = 6, Max = 50 },
	SpearGround = { Ids = { "rbxassetid://73980167806469" }, Volume = 0.55, Onset = 0.01, Min = 6, Max = 50 },
	Handoff = { Ids = { "rbxassetid://112644964579590" }, Volume = 0.75, Onset = 0.02 },
	Resonance = { Ids = { "rbxassetid://109232174036365" }, Volume = 0.5, Onset = 0.02 },
	ArmedStance = { Ids = { "rbxassetid://70997963899455" }, Volume = 0.9, Onset = 0.23 },

	Charge = { Ids = { "rbxassetid://138984525529805" }, Volume = 0.6, Onset = 0.43 },
	Release = { Ids = { "rbxassetid://83403790059824" }, Volume = 0.95, Onset = 0.37 },
	Flight = { Ids = { "rbxassetid://140561992180732" }, Volume = 0.65, Onset = 0.4 },
	ImpactA = { Ids = { "rbxassetid://122745856583076" }, Volume = 0.8, Onset = 0.01 },
	ImpactB = { Ids = { "rbxassetid://81735538441947" }, Volume = 0.8, Onset = 0.04 },
	Crack = { Ids = { "rbxassetid://132096041539449" }, Volume = 0.5, Onset = 0.05 },

	FinalImpact = { Ids = { "rbxassetid://88830888811302" }, Volume = 0.9, Onset = 0.06 },
}
AdminEventConfig.Mix = {
	SfxVolume = 1,
	DuckThreshold = -26,
	DuckRatio = 3.5,
}

AdminEventConfig.AutoPhase2 = true
AdminEventConfig.P2 = {
	PrepMin = 5.4,
	PrepMax = 7.8,
	Signal = 3.9,
	Point = 2.95,
	Stance = 2.4,
	Charge = 1.45,
	Drive = 0.3,
	Flight = 6.8,
	GapMin = 0.14,
	GapMax = 0.24,
	GapTotal = 1.4,
	OwnerExtra = 0.5,
	Reveal = 3.2,
	EggTemplate = "CelestialEgg_Precise",
	EggFolder = "AdminEventAssets",
	EggScale = 10,
	EggDistance = 8040,
	EggYaw = 180,
	FlightSpearScale = 3,
	EmbedDepth = 4.6,
	Cruise = 52,
	CruiseStep = 5,
	Spread = 4.6,
}

function AdminEventConfig.Phase2(p, count: number)
	local p2 = AdminEventConfig.P2
	local music = AdminEventConfig.Music
	local complete = p.Complete
	local foundAccent
	for _, accent in ipairs(music.Accents) do
		if accent >= complete + p2.PrepMin - 0.02 and accent <= complete + p2.PrepMax then
			foundAccent = accent
			break
		end
	end

	local r = foundAccent or complete + p2.PrepMin

	local gap = if count <= 1 then 0 else math.clamp(p2.GapTotal / (count - 1), p2.GapMin, p2.GapMax)
	local firstHit = r + p2.Flight
	local arrivals = {}
	for i = 1, count do
		arrivals[i] = firstHit + (i - 1) * gap
	end
	local finalHit = if count > 0 then arrivals[count] + p2.OwnerExtra else firstHit
	arrivals[count + 1] = finalHit
	return {
		Start = complete, R = r, Signal = r - p2.Signal, Point = r - p2.Point, Stance = r - p2.Stance, Charge = r
			- p2.Charge,
		Drive = r - p2.Drive, FirstHit = firstHit, FinalHit = finalHit, Arrivals = arrivals, Gap = gap,
		Complete = finalHit + p2.Reveal,
	}
end

AdminEventConfig.AutoPhase3 = true
AdminEventConfig.Raid = {
	RetrieveDelay = 1.6,
	Retrieve = 3.8,
	Interval = 0.5,
	ContactAt = 0.19,
	ContactAt2 = 0.2,
	Damage = 25,
	Participation = 0.9,
	TargetSeconds = 36,
	TerraceHeight = 12,
	TerraceInner = 22.6,
	TerraceOuter = 34,
	TerraceCell = 2,
	RiseStart = 0.15,
	RiseDur = 2.2,
	AwakenAt = 2.45,
	AwakenDur = 0.9,
	BandLow = 1.6,
	BandHigh = 8.4,
	Reach = 7.6,
	MaxStrike = 9,
	RingRadius = 24.6,
	Bound = 33.6,
	ColliderRadius = 22.6,
	MinGap = 0.4,
	Inactive = 8,
	Assist = 0.7,

	Stages = { 0.75, 0.5, 0.25 },
}
function AdminEventConfig.RaidMaxHP(x: number): number
	local raid = AdminEventConfig.Raid
	local product = math.max(1, x) * raid.Damage * (1 / raid.Interval) * raid.Participation * raid.TargetSeconds
	return math.max(raid.Damage * 10, math.floor(product / 50 + 0.5) * 50)
end

AdminEventConfig.Raid.PlayerSeconds = 28
AdminEventConfig.Raid.MinHP = 600
AdminEventConfig.Raid.Milestones = { 0.75, 0.5, 0.25, 0.1 }

AdminEventConfig.Raid.Drain = { { 0, 1 }, { 14, 0.75 }, { 22.4, 0.5 }, { 29.4, 0.25 }, { 34.3, 0.1 }, { 38.5, 0 } }

AdminEventConfig.Raid.Earliest = { 8.4, 14, 19.6, 23.1, 26.6 }
AdminEventConfig.Raid.GateGap = { 0, 4.5, 4.5, 3.9, 3.9 }
AdminEventConfig.Raid.SoftBand = 0.06

AdminEventConfig.Raid.OwnerFirst = 1.6
AdminEventConfig.Raid.OwnerEvery = 1.05
AdminEventConfig.Raid.OwnerContact = 0.36
AdminEventConfig.Raid.OwnerDamage = 10

AdminEventConfig.Raid.Lines = {
	open = "Hunters! Together, we can break this thing!",
	push = "Don't stop! The shell is starting to weaken!",
	m1 = "Look! It's cracking!",
	m2 = "Wait... something's happening inside.",
	m3 = "We're almost there! Give it everything you've got!",
	m4 = "EVERYONE, KEEP GOING!",
	stop = "Wait... stop.",
}
AdminEventConfig.Raid.OpenAt = 1.3
AdminEventConfig.Raid.PushAt = 4.6
AdminEventConfig.Raid.StopDelay = 1.1

function AdminEventConfig.RaidMaxHP(x: number): number
	local raid = AdminEventConfig.Raid
	local product = math.max(1, x) * raid.Damage * (1 / raid.Interval) * raid.Participation * raid.PlayerSeconds
	return math.max(raid.MinHP, math.floor(product / 50 + 0.5) * 50)
end

AdminEventConfig.Finale = {
	Delay = 3.4, TurnAt = 0.35, TurnLen = 1.5, RiseAt = 1, Break = 10.4, RiseHeight = 15, RiseSpin = 22, ShockAt = 2.9, SlipAt = 3.9, Silence = 9.55,

	Shots = { Low = 3.3, React = 5.7, React2 = 6.9, Close = 8, Wide = 10.55, Reveal = 11.9 }, RevealAt = 10.65, LabelsAt = 12.3, Black = 17.4,

	Messages = {
		"Thank you everyone for attending! ❤️",
		"Seeing all of you here means more than you know.",
		"Thank you for being part of Spear an Egg!",
		"This is only the beginning.",
	},
	MsgAt = 18.8, MsgGap = 1.75, MsgOut = 27.2, FinalLine = "Now the admin abuse begins. 😈", FinalAt = 28.3, FinalOut = 31.6, Length = 32.6, ReturnToSpawn = true,

	Reveal = {
		SpearModel = "Starpiercer_Spear",
		CreatureModel = "Rift/Astral_Regent",
		SpearLabel = "NEW EXCLUSIVE SPEAR",
		CreatureLabel = "NEW EXCLUSIVE CREATURE",

		Glow = {
			Fill = Color3.fromRGB(190, 140, 255), Outline = Color3.fromRGB(232, 205, 255), Light = Color3.fromRGB(190, 130, 255),
			Aura1 = Color3.fromRGB(236, 220, 255), Aura2 = Color3.fromRGB(150, 80, 255),
		},
	},

	Rewards = {
		Enabled = true,
		Key = "CelestialRaid1",
		SpearId = "Starpiercer_Spear",
		PetId = "Rift_7",
		EquipSpear = true,
		HoldPet = true,
	},
}

AdminEventConfig.P2.PrepMin, AdminEventConfig.P2.PrepMax = 4.2, 5.6
AdminEventConfig.P2.Reveal = 1.7
AdminEventConfig.Raid.RetrieveDelay = 0.6

AdminEventConfig.Raid.Damage = 25000
AdminEventConfig.Raid.MinHP = 840_000
AdminEventConfig.Raid.OwnerDamage = 10000

AdminEventConfig.Raid.Reach = 10.5
AdminEventConfig.Raid.MaxStrike = 12.5

AdminEventConfig.Raid.LateJoinFight = false

AdminEventConfig.Finale.Delay = 2.9
AdminEventConfig.Finale.MsgAt, AdminEventConfig.Finale.MsgGap, AdminEventConfig.Finale.MsgOut = 18.4, 1.45, 25.4
AdminEventConfig.Finale.FinalLine = "Now the Admin Abuse begins. 😈"
AdminEventConfig.Finale.FinalAt, AdminEventConfig.Finale.FinalOut, AdminEventConfig.Finale.Length = 26.2, 29.7, 30.9
AdminEventConfig.Finale.Rewards.LateJoinEligible = false

AdminEventConfig.Raid.Lines = {
	open = "Alright everyone, let's see what's inside this thing!",
	push = "Keep going, we're actually breaking through!",
	m1 = "WAIT, do you guys see that crack?",
	m2 = "Something's moving inside the egg…",
	m3 = "We're so close now, keep hitting!",
	m4 = "EVERYONE KEEP GOING!!",
	stop = "Wait… something doesn't feel right.",
}

AdminEventConfig.OwnerName = "Stille"
AdminEventConfig.HostRole = "OWNER"

AdminEventConfig.Global = {
	JoinWindow = 25,
	BarrierTitle = "THE CELESTIAL RAID",
	BarrierSub = "THE LIVE EVENT IS ABOUT TO BEGIN",
	BarrierClosed = "THROWING IS CLOSED UNTIL THE EVENT",
	BarrierReady = "STARTING SOON",
	BarrierReadySub = "STAY IN THE SERVER - THE RAID BEGINS ANY MOMENT",
}

local function fb(key: string, fallback: string, flag: boolean?)
	local entry = AdminEventConfig.Sfx[key]
	if not entry then return end
	entry.Fallback = fallback
	if flag then entry.Critical = true end
end

fb("Handoff", "rbxassetid://9116394876", true)
fb("ArmedStance", "rbxassetid://9120809783", true)
fb("Charge", "rbxassetid://9114344093", true)
fb("Release", "rbxassetid://9119228137", true)
fb("Flight", "rbxassetid://9114373678")
fb("FinalImpact", "rbxassetid://9114362114", true)
fb("ImpactA", "rbxassetid://9120951616")
fb("ImpactB", "rbxassetid://9118598722")
fb("Crack", "rbxassetid://9113959343")
fb("Resonance", "rbxassetid://1842481960")
fb("SpearGround", "rbxassetid://9116713055")
fb("SpearHandle", "rbxassetid://9119747270")
fb("Cloth", "rbxassetid://9114369930")

local function cue(key: string, p: string, volume: number, critical: boolean?, min: number?, max: number?)
	AdminEventConfig.Sfx[key] = { Ids = { p }, Volume = volume, Onset = 0, Critical = critical, Min = min, Max = max }
end
cue("OpenWhoosh", "rbxassetid://9126232192", 0.5, true)
cue("Quake", "rbxassetid://9114221261", 0.55, true)
cue("DeepBoom", "rbxassetid://9125484367", 0.8, true)
cue("Shatter", "rbxassetid://9114604477", 0.7, true)
cue("Debris", "rbxassetid://9118588165", 0.5, false, 22, 240)
cue("Rubble", "rbxassetid://9118691819", 0.32, false, 22, 240)
cue("Crackle", "rbxassetid://9116274992", 0.3, false, 24, 260)
cue("Thump", "rbxassetid://1837830314", 0.6, true)
cue("Pulse", "rbxassetid://9113202345", 0.34, false, 24, 260)
cue("MetalDrop", "rbxassetid://9116713055", 0.42, false, 10, 90)
cue("Choir", "rbxassetid://1842131508", 0.55, true)
cue("Shimmer", "rbxassetid://9125646918", 0.5, true)
cue("Chimes", "rbxassetid://9116395089", 0.38, true)
cue("ToBlack", "rbxassetid://9125646917", 0.4, true)
cue("FinalHit", "rbxassetid://9114362615", 0.45, true)
cue("EnergyBed", "rbxassetid://9114343925", 0.5, true)

AdminEventConfig.PreloadSounds = {
	"TrainV2_Impact", "TrainHit", "TrainThud", "EggCrack1", "EggCrack2", "EggCrack3", "CineRumble",
}

AdminEventConfig.Prep.Min = 1.2

AdminEventConfig.Bars.Target, AdminEventConfig.Bars.Min, AdminEventConfig.Bars.Max = 2.6, 0.09, 0.15

AdminEventConfig.Finale.SlipAt = 4.35
AdminEventConfig.Finale.Shots.Drop = 4.2
AdminEventConfig.Finale.Shots.React = 6.4
AdminEventConfig.Finale.Shots.React2 = 7.2

return AdminEventConfig