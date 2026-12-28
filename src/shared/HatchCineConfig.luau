local HatchCineConfig = {}
local DivineCineConfig = require(script.Parent:WaitForChild("DivineCineConfig"))
local AwakeningConfig = require(script.Parent:WaitForChild("AwakeningConfig"))

HatchCineConfig.Enabled = {
	Common = true,
	Rare = true,
	Epic = true,
	Legendary = true,
	Mythic = true,
	Secret = true,
	Divine = true,
	Cosmic = true,
	Awakening = true,
	EggStrike = true,
	EggStrikeCosmic = true,
	EggStrikeLegendary = true,
	EggStrikeMythic = true,
	EggStrikeSecret = true,
}

HatchCineConfig.EggStrikeGate = {
	Live = true, Studio = true,
	Worlds = {
		Meadow = true,
		Forest = true,
		Desert = true,
		Volcano = true,
		Savanna = true,
		Jungle = true,
		Lagoon = true,
		Frostpeak = true,
		Primeval = true,
		Abyss = true,
		JadeRuins = true,
		Paradise = true,
		Umbral = true,
		Wasteland = true,
		Celestial = true,
		ShatteredReality = true,
	},

	Labels = { Common = true, Uncommon = true, Rare = true, Epic = true },
}

HatchCineConfig.EggStrikeFallbackWorld = "Meadow"
function HatchCineConfig.StrikeWorld(world)
	local eggStrikeAssets = game:GetService("ReplicatedStorage"):FindFirstChild("EggStrikeAssets")
	if not eggStrikeAssets then return nil end
	local worldId = type(world) == "table" and world.WorldId or nil
	if
		type(worldId) == "string"
		and HatchCineConfig.EggStrikeGate.Worlds[worldId]
		and eggStrikeAssets:FindFirstChild(worldId)
	then
		return worldId
	end
	if eggStrikeAssets:FindFirstChild(HatchCineConfig.EggStrikeFallbackWorld) then
		return HatchCineConfig.EggStrikeFallbackWorld
	end
	return nil
end
function HatchCineConfig.EggStrikeApplies(p): boolean
	if type(p) ~= "table" then return false end
	local eggStrikeGate = HatchCineConfig.EggStrikeGate
	local isStudio = game:GetService("RunService"):IsStudio()
	if not (eggStrikeGate.Live or eggStrikeGate.Studio and isStudio) then return false end
	if not eggStrikeGate.Labels[p.Rarity] then return false end
	return HatchCineConfig.StrikeWorld(p) ~= nil
end

HatchCineConfig.EggStrikeTierLive = true
HatchCineConfig.EggStrikeTiers = {
	Legendary = "EggStrikeLegendary",
	Mythic = "EggStrikeMythic",
	Secret = "EggStrikeSecret",
	Cosmic = "EggStrikeCosmic",
}
function HatchCineConfig.EggStrikeTierScene(p)
	if type(p) ~= "table" then return nil end
	local eggStrikeTier = HatchCineConfig.EggStrikeTiers[p.Rarity]
	if not eggStrikeTier then return nil end
	local eggStrikeGate = HatchCineConfig.EggStrikeGate
	local isStudio = game:GetService("RunService"):IsStudio()
	if not (HatchCineConfig.EggStrikeTierLive or eggStrikeGate.Studio and isStudio) then
		return nil
	end
	if HatchCineConfig.StrikeWorld(p) == nil then return nil end
	return eggStrikeTier
end
function HatchCineConfig.IsEggStrikeScene(kind: string?): boolean
	return kind == "EggStrike"
		or kind == "EggStrikeLegendary"
		or kind == "EggStrikeMythic"
		or kind == "EggStrikeSecret"
		or kind == "EggStrikeCosmic"
end
HatchCineConfig.EggStrike = {
	JumpStart = 0.05,
	Land = 0.62,
	RecoverEnd = 0.85,
	ReachStart = 0.85,
	Grab = 1.3,
	Brace = 1.38,
	Reset = 2,
	Heave = 2.22,
	Yank = 2.55,
	Free = 2.92,
	CrackStart = 3,
	CrackEnd = 4,
	ShakeStart = 3.25,
	Notice = 3.25,
	RetreatCrouch = 3.45,
	RetreatJump = 3.6,
	RetreatLand = 4.1,
	Hatch = 4.16,
	Claim = 5.41,
	SkipFrom = 0.25,
	BarsUntil = 4.06,
	NoGround = true,
	NoEgg = true,
	RingHalf = 3.5,
	HoleHalf = 2.6,
	CavityDepth = 7.5,
	EggScale = 1,
}

HatchCineConfig.Awakening = AwakeningConfig.Cfg

HatchCineConfig.EggStrikeLegendary = {
	Tier = "Legendary",
	JumpStart = 0.05,
	Land = 0.62,
	RecoverEnd = 0.85,
	ReachStart = 0.85,
	Grab = 1.3,
	Brace = 1.38,
	Reset = 2.12,
	Heave = 2.36,
	Yank = 3.24,
	Free = 3.46,
	CrackStart = 3.52,
	CrackEnd = 4.3,
	ShakeStart = 3.7,
	Notice = 3.7,
	RetreatCrouch = 3.86,
	RetreatJump = 3.98,
	RetreatLand = 4.46,
	Hatch = 5.55,
	Claim = 6.8,
	SkipFrom = 0.25,
	BarsUntil = 5.45,
	PullK = 1.35,
	PushIn = 0.2,
	NoGround = true,
	NoEgg = true,
	RingHalf = 3.5,
	HoleHalf = 2.6,
	CavityDepth = 7.5,
	EggScale = 1,
}

HatchCineConfig.EggStrikeMythic = {
	Tier = "Mythic",
	JumpStart = 0.05, Land = 0.62, RecoverEnd = 0.85, ReachStart = 0.85, Grab = 1.3,
	Brace = 1.38, Reset = 2.08, Heave = 2.32, Yank = 3.12, Free = 3.36,

	ShakeStart = 1.85, Notice = 1.85, CrackStart = 2.15, CrackEnd = 3.7,

	RetreatCrouch = 3.36, RetreatJump = 3.44, RetreatLand = 4.3,
	InhaleStart = 5.25, Hatch = 6.4, Claim = 7.65, SkipFrom = 0.25, BarsUntil = 6.3,
	PullK = 1.25, LeapHeight = 2.6, LeapFlip = 2 * math.pi, LeapExtra = 3.2,
	NoGround = true, NoEgg = true, RingHalf = 3.5, HoleHalf = 2.6, CavityDepth = 7.5, EggScale = 1,
}

HatchCineConfig.EggStrikeSecret = {
	Tier = "Secret",
	JumpStart = 0.05, Land = 0.62, RecoverEnd = 0.85, ReachStart = 1.7, Grab = 2.15,
	Brace = 2.23, Reset = 3.1, Heave = 3.4, Yank = 4.7, Free = 4.86,
	ShakeStart = 3.4, Notice = 5, CrackStart = 3.45, CrackEnd = 8,
	RetreatCrouch = 4.86, RetreatJump = 4.94, RetreatLand = 5.85,
	LevStart = 5.95, LevTop = 7.3, FragStart = 6.35, InhaleStart = 7.25, SilenceAt = 8.3,
	Hatch = 8.65, PreUnveil = 1.5, Claim = 11.4, SkipFrom = 0.25, BarsUntil = 8.55,
	PullK = 1.5, LeapHeight = 2.8, LeapFlip = 2 * math.pi, LeapExtra = 3.6, LevHeight = 0.75,
	NoGround = true, NoEgg = true, RingHalf = 3.5, HoleHalf = 2.6, CavityDepth = 7.5, EggScale = 1,
}

HatchCineConfig.EggStrikeCosmic = {
	Tier = "Cosmic",

	Glitch = 0.12, Blackout = 0.5, BlackAt = 0.5, TextStart = 4.1, Return = 7.4, Contact = 7.85, BaseStart = 8.3,
	PullIn = 10.3, VoidCut = 11.25, FallEnd = 14.75, EyesAt = 15.85, SilAt = 16.65, Summon = 17.55, Catch = 18.2,
	Hush = 19.9, Lunge = 20.3, Hit1 = 20.6, Hit2 = 20.85, Hush2 = 20.97, Hit3 = 21.4, Shatter = 21.8, Back = 22.2,
	Land = 23.2, Takeover = 23.35, Hatch = 27.75, Claim = 29, SkipFrom = 0.6, BarsUntil = 27.65, MusicFade = 0.2,
	NoGround = true, NoEgg = true, RingHalf = 3.5, HoleHalf = 2.6, CavityDepth = 7.5, EggScale = 1,
	Base = {
		Tier = "Mythic",
		JumpStart = 0.05, Land = 0.62, RecoverEnd = 0.85, ReachStart = 1.3, Grab = 1.8,
		Brace = 1.88, Reset = 2.5, Heave = 2.7, Yank = 3.12, Free = 3.36,
		ShakeStart = 1.85, Notice = 1.85, CrackStart = 2.15, CrackEnd = 3.7,
		RetreatCrouch = 3.36, RetreatJump = 3.44, RetreatLand = 4.3,
		InhaleStart = 7.6, Hatch = 8.85, Claim = 10.1, SkipFrom = 0.25, BarsUntil = 8.75,
		PullK = 1.25, LeapHeight = 2.6, LeapFlip = 2 * math.pi, LeapExtra = 3.2,
		NoGround = true, NoEgg = true, RingHalf = 3.5, HoleHalf = 2.6, CavityDepth = 7.5, EggScale = 1,
	},
}

HatchCineConfig.RevealStyle = "classic"

HatchCineConfig.Common = {
	JumpStart = 0.15, Land = 1.1, RecoverEnd = 1.4,
	StepStart = 1.4, StepEnd = 1.8,
	ReachStart = 1.8, Grab = 2.15,
	Brace = 2.15, Yank = 2.6, Free = 2.8, LiftEnd = 3.1,
	RetreatStart = 3.1, RetreatEnd = 3.6,
	ExitCrouch = 4.4, ExitJump = 4.55, ExitGone = 5.35,

	CrackStart = 2.7, CrackEnd = 3.45, ShiftStart = 3.3, ShiftEnd = 4.2, GlowStart = 3.4,

	EggPeek = 4.15, EggBurst = 4.85, EggApex = 5.55, EggHover = 6.15,
	Cracks = { 6.45, 6.95, 7.45 },
	Hatch = 7.95,
	Claim = 9.2,
	SkipFrom = 0.25,

	HoleHalf = 2.6,
	RingHalf = 3.5,
	CavityDepth = 7.5,
	EggScale = 0.72,
}

local function commonWith(items)
	local clone = table.clone(HatchCineConfig.Common)
	clone.Cracks = table.clone(HatchCineConfig.Common.Cracks)
	for k, item in pairs(items) do
		clone[k] = item
	end
	return clone
end
HatchCineConfig.Rare = commonWith({
	Flare = Color3.fromRGB(70, 160, 255),
	Glow = Color3.fromRGB(70, 160, 255),
	FlareSfxSpeed = 1.25,
})

HatchCineConfig.IntroScale = 0.8
HatchCineConfig.IntroImpactBeat = 1 * HatchCineConfig.IntroScale
local list = {
	"JumpStart", "Land", "RecoverEnd", "StepStart", "StepEnd", "ReachStart", "Grab", "Brace", "Yank", "Free",
	"LiftEnd", "RetreatStart", "RetreatEnd", "ExitCrouch", "ExitJump", "ExitGone", "CrackStart", "CrackEnd", "ShiftStart",
	"ShiftEnd", "GlowStart", "EggPeek", "EggBurst", "EggApex", "EggHover", "Hatch", "Claim",
}
HatchCineConfig.CommonIntro = commonWith({})
for _, item in ipairs(list) do
	HatchCineConfig.CommonIntro[item] = HatchCineConfig.Common[item] * HatchCineConfig.IntroScale
end
for i, crack in ipairs(HatchCineConfig.Common.Cracks) do
	HatchCineConfig.CommonIntro.Cracks[i] = crack * HatchCineConfig.IntroScale
end
HatchCineConfig.RareIntro = table.clone(HatchCineConfig.CommonIntro)
HatchCineConfig.RareIntro.Cracks = table.clone(HatchCineConfig.CommonIntro.Cracks)
for k, v in pairs({ Flare = Color3.fromRGB(70, 160, 255), Glow = Color3.fromRGB(70, 160, 255), FlareSfxSpeed = 1.25 }) do
	HatchCineConfig.RareIntro[k] = v
end
HatchCineConfig.Epic = commonWith({
	Flare = Color3.fromRGB(176, 92, 255),
	Glow = Color3.fromRGB(176, 92, 255),
	FlareSfxSpeed = 1.05,
})

HatchCineConfig.Legendary = {
	JumpStart = 0.15, Land = 1.1, RecoverEnd = 1.4,
	StepStart = 1.4, StepEnd = 1.8,
	ReachStart = 1.8, Grab = 2.15,

	Pull1 = 2.2, Pull1Peak = 2.55, Pull1Fail = 2.7, Regrip = 3.05,
	Pull2 = 3.15, Pull2Peak = 3.85, Pull2Slip = 4.55,
	Notice = 4.8, LookDown = 4.8,
	Pull3 = 5.6, Pull3Peak = 6.5,

	RumbleStart = 3.5,
	CrackStart = 4.55, CrackEnd = 5.9, ShiftStart = 5.5, ShiftEnd = 7.2, GlowStart = 4.6,

	EggPeek = 6.3, EggBurst = 7.55, EggApex = 8.45, EggHover = 9.1,
	Cracks = { 9.45, 9.95, 10.45 },
	Hatch = 11,

	KnockLand = 8.15, SkidEnd = 8.45, LeapStart = 8.75, LeapDur = 0.75,

	OddsTease = 4.8,
	OddsLockDelay = 1.8,
	Yank = 7.55, ExitGone = 9.75,
	Claim = 12.3,
	SkipFrom = 0.25,

	HoleHalf = 2.2, RingHalf = 4.5, CavityDepth = 9, EggScale = 0.85,
	CraterOffset = -1.6,
	Glow = Color3.fromRGB(255, 170, 40),
	Bolt = Color3.fromRGB(255, 196, 52),
	BoltHot = Color3.fromRGB(255, 120, 30),
}

HatchCineConfig.Mythic = {
	JumpStart = 0.15, Land = 1.1, RecoverEnd = 1.4,
	StepStart = 1.4, StepEnd = 1.8,
	ReachStart = 1.8, Grab = 2.15,
	Pull1 = 2.2, Pull1Peak = 2.62, Pull1Fail = 2.75,
	HeartStart = 3,
	Pull2 = 3.75, Pull2Peak = 4.55,
	Pull2Fail = 5.5,
	Pull3 = 7.85, Pull3Peak = 9.2,
	HeartStop = 9.6, BreakFree = 10.05,
	EyesOn = 9.66, EyesOff = 9.99, EyeDepth = 2.2,
	KnockEnd = 10.45, LeapStart = 10.45, LeapDur = 0.8,
	KeepImpactFx = true,
	HeartSlow = 1.3, HeartFast = 0.3, AfterBeat = 0.8,
	RumbleStart = 3,
	CrackStart = 4.3, CrackEnd = 7.3, ShiftStart = 6.6, ShiftEnd = 9.6, GlowStart = 4.4,
	EggPeek = 9.95, EggBurst = 10.4, EggApex = 11.3, EggHover = 11.95,
	Cracks = { 12.3, 12.75, 13.2 },
	Hatch = 13.7,
	OddsTease = 5.5, OddsLockDelay = 1.8,
	Notice = 5.5, Pull2Slip = 5.5,
	Yank = 10.05, ExitGone = 11.5,
	Claim = 15,
	SkipFrom = 0.25,
	HoleHalf = 2.3, RingHalf = 4.8, CavityDepth = 10, EggScale = 0.9,
	CraterOffset = -1.6,
	Glow = Color3.fromRGB(220, 20, 40),
	Bolt = Color3.fromRGB(232, 28, 48),
	BoltHot = Color3.fromRGB(150, 0, 20),
}

HatchCineConfig.Secret = {
	JumpStart = 0.15, Land = 1.1, RecoverEnd = 1.4,
	StepStart = 1.4, StepEnd = 1.8,
	ReachStart = 1.8, Grab = 2.15,
	Touch = 2.2,
	Pull1 = 2.45, Pull1Peak = 3.05, Pull1End = 3.25,
	LookDown = 4.1, Hesitate = 5,
	Pull2 = 5.4, Pull2Peak = 6.6,
	VoidPull = 7.2,
	Notice = 9.2, EggGlint = 9.3,
	Inward = 10,
	FreezeStart = 10.8, FreezeEnd = 11.4,
	EggBurst = 11.4,
	KnockEnd = 11.85, LeapStart = 11.85, LeapDur = 0.8,
	RumbleStart = 4,
	CrackStart = 4, CrackEnd = 9.6, ShiftStart = 6.4, ShiftEnd = 10.8, GlowStart = 5,
	PushStart = 9,
	EggPeek = 11.9, EggHang = 14.4, EggLaunch = 14.85, EggApex = 15.5, EggHover = 15.5,
	Cracks = { 15.95, 16.45, 16.95 },
	Hatch = 17.5,
	OddsTease = 5.6, OddsLockDelay = 1.8,
	ScoreStart = 12.78, ScoreVol = 0.68, BuildLen = 3.4,
	MusicDuck = 0.06,

	Pull1Fail = 3.25, Regrip = 5.4, Pull2Slip = 5.4, Pull3 = 7.2, Pull3Peak = 9.2, KnockLand = 11.85, SkidEnd = 11.85,
	Yank = 11.4, ExitGone = 13,
	Claim = 19.1,
	SkipFrom = 0.25,
	KeepImpactFx = true,
	HoleHalf = 5.6, RingHalf = 6, CavityDepth = 22, EggScale = 2.375,
	CraterOffset = -6.3,
	Glow = Color3.fromRGB(236, 240, 255),
	Bolt = Color3.fromRGB(240, 242, 255),
	BoltHot = Color3.fromRGB(150, 156, 172),
}

HatchCineConfig.Divine = {
	JumpStart = 0.15, Land = 1.1, RecoverEnd = 1.45,
	StepStart = 1.45, StepEnd = 2.05, ReachStart = 2.05,
	Rumble = 2.5,
	Withdraw = 2.85, WithdrawEnd = 3.5,
	GlanceLeft = 3.5, GlanceSpear = 4.15, LookUp = 4.75, StepBack = 5.3, StepBackEnd = 5.95,
	SkySwirl = 3.5, SkyGold = 3.9, Levitate = 4.2, Distort = 5.2,
	SkyOpen = 6.5, SkyOpenEnd = 8,
	EggReveal = 7.9, EggAccel = 9.5,

	Realize = 9.5, LookEscape = 10, PanicStep = 10.3, HandsUp = 10.75, TurnRun = 11.35,
	Impact = 12,

	Peek = 14.5,
	Beats = { 16.5, 17.4, 18.2, 18.95, 19.6, 20.05, 20.35 },
	Silence = 20.5,
	Hatch = 21,

	MutStart = 25.3, Gather = 1.6,
	Sovereign = 25.3, Reveal = 26.9, RiderOn = 27, CloseUp = 28.3, Chosen = 28.3, Sweep = 30.3, SpearRaise = 31.3,
	Drop = 26.9,
	Thrust = 31.75, Pullback = 33.1,
	HeroStart = 35.3,
	Claim = 37.8,

	AlwaysSkippable = true, SkipFrom = 0.25, SkipFromNew = 2, SkipUntil = 35.1,
	BarsUntil = 35.15,
	MusicFade = 3,
	NoGround = true, NoEgg = true, Prewarm = true,

	EggHeight = 22, SkyHeight = 105, PortalRadius = 24,
	RingHalf = 3.5, HoleHalf = 2.6, CavityDepth = 7.5, EggScale = 1,
	Glow = Color3.fromRGB(255, 214, 110), Gold = Color3.fromRGB(255, 198, 76),
}

function HatchCineConfig.Get(key: string?)
	return key and HatchCineConfig[key] or nil
end

local raritySet = { Common = true, Rare = true, Epic = true, Legendary = true, Mythic = true }
local kindSet = { Secret = true, Divine = true, Cosmic = true }
function HatchCineConfig.Scene(p, p2: string?)
	if p == nil then return nil end

	if AwakeningConfig.Uses(p) then return "Awakening" end
	local kind = p2 or p.Tier or p.Rarity

	if (not kind or not kindSet[kind]) and HatchCineConfig.EggStrikeApplies(p) then
		return "EggStrike"
	end
	if not kind or not kindSet[kind] or kind == "Secret" or kind == "Cosmic" and HatchCineConfig.Enabled.Cosmic then
		local eggStrikeTier = HatchCineConfig.EggStrikeTierScene(p)
		if eggStrikeTier then return eggStrikeTier end
	end

	if kind == "Divine" or kind == "Cosmic" then
		if DivineCineConfig.Allowed(p) then return "Divine" end
		if HatchCineConfig.StrikeWorld(p) ~= nil then return "EggStrikeSecret" end
		return "Divine"
	end
	if kind and kindSet[kind] then return kind end
	local rarity = p.Rarity
	if rarity and raritySet[rarity] then return rarity end
	return kind
end

function HatchCineConfig.Uses(p, p2): boolean
	if p == nil then return false end
	if p2 ~= nil then
		return p2.Tier == "Jackpot"
			and (p.Tier or p.Rarity) == "Secret"
			and HatchCineConfig.Enabled.Secret == true
			and HatchCineConfig.Secret ~= nil
	end

	local scene = HatchCineConfig.Scene(p)

	if scene == "Divine" and not DivineCineConfig.Allowed(p) then return false end
	return HatchCineConfig.Enabled[scene] == true and HatchCineConfig.Get(scene) ~= nil
end

function HatchCineConfig.HoldTime(p: number, kind: string, p2)
	local v = HatchCineConfig.Get(kind)

	if kind == "Awakening" and type(p2) == "table" and type(p2.Mutation) == "table" then
		local success, result = pcall(AwakeningConfig.Timeline, p2.Mutation)
		if success and result then v = result end
	end
	if not v then return p + 8.5 + HatchCineConfig.BeatsExtra(p2) end

	local sceneSpeed = HatchCineConfig.SceneSpeed(kind, p2)
	local hatch = v.Hatch or v.Claim or 0
	return p + hatch / sceneSpeed + ((v.Claim or 8.5) - hatch) + HatchCineConfig.BeatsExtra(p2)
end

HatchCineConfig.Speed = { Common = 1.15, Rare = 1.15, Epic = 1.15, Legendary = 1.1, Mythic = 1.1 }
function HatchCineConfig.SceneSpeed(key: string?, p)
	if type(p) == "table" and p.Intro == true then return 1 end
	return key and HatchCineConfig.Speed[key] or 1
end
function HatchCineConfig.BeatsExtra(p)
	if p == nil then return 0 end
	local success, result = pcall(AwakeningConfig.BeatsLength, p)
	return if success and type(result) == "number" then result else 0
end

HatchCineConfig.Pacing = {
	QuickRepeat = { Common = true, Rare = true, Epic = true },
	QuickAt = 0.1,
}
function HatchCineConfig.IsQuick(p): boolean
	if type(p) ~= "table" or p.IsNew ~= false or p.Intro == true then return false end
	local scene = HatchCineConfig.Scene(p)
	return scene ~= nil and HatchCineConfig.Pacing.QuickRepeat[scene] == true
end

return HatchCineConfig