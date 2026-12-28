local RunService = game:GetService("RunService")
local MutationConfig = require(script.Parent:WaitForChild("MutationConfig"))
local RarityRatingConfig = require(script.Parent:WaitForChild("RarityRatingConfig"))

local AwakeningConfig = {}
AwakeningConfig.Version = 5

AwakeningConfig.StudioPreviewOnly = true
AwakeningConfig.Allowed = { Sizes = { Titan = true }, Visuals = { Astral = true } }

AwakeningConfig.ClearAir = { Enabled = false, Density = 0.3, Haze = 0.15, Glare = 1 }

AwakeningConfig.Palette = {
	Hot = Color3.fromRGB(255, 252, 240),
	Gold = Color3.fromRGB(255, 214, 90),
	Cyan = Color3.fromRGB(110, 228, 255),
	Pink = Color3.fromRGB(255, 120, 220),
	Violet = Color3.fromRGB(170, 120, 255),
	Ink = Color3.fromRGB(18, 12, 34),
}

AwakeningConfig.Stages = {
	Big = {
		Label = "BIG", Callout = "LUCKY!", Note = 0, Shot = "Shoulder", Lead = 0.7, React = 0.6, HitStop = 0.06, Grow = 0.42, Shake = 0.05, Punch = 6,
		Bolts = 1,
		Color = Color3.fromRGB(110, 255, 96), Light = Color3.fromRGB(226, 255, 214), Deep = Color3.fromRGB(16, 82, 10),
	},
	Huge = {
		Label = "HUGE", Callout = "SUPER LUCKY!", Note = 4, Shot = "Face", Lead = 0.5, React = 0.55, HitStop = 0.06, Grow = 0.48, Shake = 0.06,
		Punch = 7, Bolts = 2,
		Color = Color3.fromRGB(64, 196, 255), Light = Color3.fromRGB(214, 244, 255), Deep = Color3.fromRGB(0, 44, 110),
	},
	Giant = {
		Label = "GIANT", Callout = "ULTRA LUCKY!!", Note = 7, Shot = "Worm", Lead = 0.45, React = 0.5, HitStop = 0.07, Grow = 0.55, Shake = 0.08,
		Punch = 8, Bolts = 3,
		Color = Color3.fromRGB(255, 84, 214), Light = Color3.fromRGB(255, 220, 248), Deep = Color3.fromRGB(96, 0, 80),
	},
	Colossal = {
		Label = "COLOSSAL", Callout = "INSANE LUCK!!", Note = 12, Shot = "Scale", Lead = 0.42, React = 0.5, HitStop = 0.08, Grow = 0.62, Shake = 0.1,
		Punch = 9, Bolts = 4,
		Color = Color3.fromRGB(255, 150, 30), Light = Color3.fromRGB(255, 236, 200), Deep = Color3.fromRGB(110, 36, 0),
	},
	Titan = {
		Label = "TITAN", Callout = "IMPOSSIBLE LUCK!!!", Note = 16, Shot = "Tilt", Lead = 0.85, React = 1.45, HitStop = 0.12, Grow = 0.9, Shake = 0.14,
		Punch = 12, Bolts = 5,
		Color = Color3.fromRGB(255, 214, 40), Light = Color3.fromRGB(255, 250, 210), Deep = Color3.fromRGB(96, 40, 0),
		Signature = true,
		Rainbow = true,
	},
}
AwakeningConfig.Visuals = {
	Golden = {
		Label = "GOLDEN", Callout = "GOLDEN!", Fx = "gold",
		Colors = { Color3.fromRGB(255, 246, 190), Color3.fromRGB(255, 206, 60), Color3.fromRGB(255, 160, 20) },
		Glow = Color3.fromRGB(255, 200, 60), Deep = Color3.fromRGB(110, 60, 0),
	},
	Chrome = {
		Label = "CHROME", Callout = "CHROME!", Fx = "holo",
		Colors = {
			Color3.fromRGB(255, 255, 255),
			Color3.fromRGB(196, 210, 228),
			Color3.fromRGB(170, 236, 255),
			Color3.fromRGB(255, 190, 240),
		},
		Glow = Color3.fromRGB(220, 232, 248), Deep = Color3.fromRGB(40, 48, 66),
	},
	Void = {
		Label = "VOID", Callout = "VOID!!", Fx = "void",
		Colors = { Color3.fromRGB(226, 190, 255), Color3.fromRGB(150, 70, 255), Color3.fromRGB(90, 20, 180) },
		Glow = Color3.fromRGB(140, 50, 255), Deep = Color3.fromRGB(24, 0, 48),
	},
	Rainbow = {
		Label = "RAINBOW", Callout = "RAINBOW!!!", Fx = "rainbow", Rainbow = true,
		Colors = {
			Color3.fromRGB(255, 90, 140),
			Color3.fromRGB(255, 210, 50),
			Color3.fromRGB(110, 255, 120),
			Color3.fromRGB(90, 200, 255),
			Color3.fromRGB(200, 120, 255),
		},
		Glow = Color3.fromRGB(255, 255, 255), Deep = Color3.fromRGB(40, 10, 60),
	},
	Astral = {
		Label = "UNIVERSE", Callout = "UNIVERSE!!", Fx = "cosmic", Rainbow = true,
		Colors = {
			Color3.fromRGB(120, 210, 255),
			Color3.fromRGB(170, 130, 255),
			Color3.fromRGB(255, 130, 230),
			Color3.fromRGB(130, 245, 255),
		},
		Glow = Color3.fromRGB(150, 120, 255), Deep = Color3.fromRGB(30, 8, 70),
	},
}

AwakeningConfig.FinalLabel = { Exceptional = "EXTRAORDINARY HATCH", Default = "INCREDIBLE HATCH" }

AwakeningConfig.Layout = { Distance = 175, EggHeight = 26, FallHeight = 640, RiftHeight = 660 }

AwakeningConfig.Opening = {
	JumpStart = 0.15, Land = 0.95, Reach = 1.45, Rumble = 1.75, Glance = 2.25, LookUp = 2.85, Rift = 2.85, StepBack = 3.2, EggShow = 3.4, FallStart = 4,
	Realize = 5, HandsUp = 5.45, TurnRun = 5.8, Impact = 6.3, LuckChip = 7.5,

	Beats = { 8, 8.5, 9 },
	Hatch = 9.6,
	Unfurl = 0.8,
	Admire = 0.4,
}

AwakeningConfig.Visual = {
	Compress = 1.6,
	Breath = 0.1,
	RevealHold = 6.65,
	HitStop = 0.12,
	Hero = 0.5,
	Card = 4.2,
	RiderAfter = 2.6,
	Raise = 1.4,
	Thrust = 0.45,
	Roar = 0.9,
}

AwakeningConfig.Weather = {
	Storm = {
		Clock = 17.4, Brightness = 1.7, Exposure = 0.05, Ambient = Color3.fromRGB(74, 66, 104), Outdoor = Color3.fromRGB(104, 96, 142),
		Atm = Color3.fromRGB(128, 118, 168), Decay = Color3.fromRGB(66, 48, 104), Density = 0.12, Haze = 0.5, CloudCover = 0.8, CloudDensity = 0.72,
		CloudColor = Color3.fromRGB(78, 70, 110), Tint = Color3.fromRGB(240, 236, 255),
	},
	Clear = {
		Clock = 16.2, Brightness = 2.6, Exposure = 0.12, Ambient = Color3.fromRGB(120, 108, 100), Outdoor = Color3.fromRGB(150, 138, 126),
		Atm = Color3.fromRGB(214, 196, 176), Decay = Color3.fromRGB(150, 120, 100), Density = 0.06, Haze = 0.3, CloudCover = 0.4, CloudDensity = 0.35,
		CloudColor = Color3.fromRGB(255, 244, 228), Tint = Color3.fromRGB(255, 248, 238),
	},
	Celestial = {
		Clock = 20.9, Brightness = 1.5, Exposure = 0.2, Ambient = Color3.fromRGB(100, 88, 156), Outdoor = Color3.fromRGB(146, 128, 214),
		Atm = Color3.fromRGB(176, 150, 255), Decay = Color3.fromRGB(76, 44, 150), Density = 0.05, Haze = 0.15, CloudCover = 0.45, CloudDensity = 0.4,
		CloudColor = Color3.fromRGB(160, 128, 230), Tint = Color3.fromRGB(244, 238, 255),
	},
}

AwakeningConfig.Cues = {
	Opening = { "dvGround", "dvStormWind" },
	Descent = { "aEggShow", "dvFallRise" },
	Impact = { "dvImpactSlam", "dvImpactDeep", "dvImpactLow", "dvImpactSub", "dvImpactRumble", "dvDebris" },
	Shell = { "aShell1", "aShell2", "aShell3" },
	Hatch = { "dvHatchBoom", "dvHatchGong" },
	Strike = { "aGrow", "dvSkyBolt", "aThunder", "aChime" },
	Transform = { "aSwell", "dvSurge" },
	Reveal = { "aBoom", "aChime", "roar", "aPad" },
	Final = { "dvThrust", "dvDropBoom", "aChime" },
	Odds = { "aTick", "aChime" },
}

local function stagesOf(mutation)
	local stages = {}
	if type(mutation) == "table" and type(mutation.Stages) == "table" then
		for _, stage in ipairs(mutation.Stages) do
			if MutationConfig.IsSize(stage) and stage ~= "Normal" then
				table.insert(stages, stage)
			end
		end
	end
	return stages
end
AwakeningConfig.StagesOf = stagesOf

function AwakeningConfig.Timeline(prototypeMutation)
	local opening = AwakeningConfig.Opening
	local result = {}
	for k, v in pairs(opening) do
		result[k] = v
	end
	result.Beats = table.clone(opening.Beats)
	local stageList = stagesOf(prototypeMutation)
	result.StageList = stageList
	result.Stage = {}
	result.HitStops = {}
	local v = opening.Hatch + opening.Unfurl + opening.Admire
	for i, id in ipairs(stageList) do
		local stage = AwakeningConfig.Stages[id] or {}
		v += stage.Lead or 0.9
		result.Stage[i] = { id = id, at = v, lead = stage.Lead or 0.9 }
		table.insert(result.HitStops, { at = v, dur = stage.HitStop or 0.06 })
		v += stage.React or 0.9
	end
	if #stageList == 0 then v = opening.Hatch + 1.6 end
	local visual = if type(prototypeMutation) == "table" then prototypeMutation.Visual else "Normal"

	result.Compress = v
	result.Breath = result.Compress
		+ (if visual == "Astral" then AwakeningConfig.Visual.Compress else AwakeningConfig.Visuals[visual] and 1.2 or 0.9)
	result.Reveal = result.Breath + AwakeningConfig.Visual.Breath
	table.insert(result.HitStops, { at = result.Reveal, dur = AwakeningConfig.Visual.HitStop })
	result.Hero = result.Reveal + AwakeningConfig.Visual.RevealHold
	result.RiderOn = result.Reveal + AwakeningConfig.Visual.RiderAfter
	result.SpearRaise = result.RiderOn + AwakeningConfig.Visual.Raise
	result.Drop = result.SpearRaise + AwakeningConfig.Visual.Thrust
	result.Card = result.Hero + AwakeningConfig.Visual.Hero

	local stopTotal = 0
	for _, hitStop in ipairs(result.HitStops) do
		stopTotal += hitStop.dur
	end
	result.StopTotal = stopTotal

	result.Claim = result.Card + AwakeningConfig.Visual.Card + stopTotal
	result.SkipFrom, result.SkipFromNew, result.AlwaysSkippable = 0.25, 1.5, true
	result.SkipUntil = result.Hero + stopTotal
	result.BarsUntil = result.Card - 0.25 + stopTotal
	result.MusicFade = 0.6
	result.NoGround, result.NoEgg, result.Prewarm = true, true, true
	result.RingHalf, result.HoleHalf, result.CavityDepth, result.EggScale = 3.5, 2.6, 7.5, 1
	result.Glow = AwakeningConfig.Palette.Gold
	return result
end

AwakeningConfig.Universal = true
AwakeningConfig.Beat = {
	Start = 0.45,

	Stage = {
		Big = { Lead = 0.5, React = 0.3 },
		Huge = { Lead = 0.5, React = 0.3 },
		Giant = { Lead = 0.55, React = 0.32 },
		Colossal = { Lead = 0.55, React = 0.34 },
		Titan = { Lead = 0.7, React = 0.75, Signature = true },
	},
	Accel = 0.9,

	Visual = {
		Golden = { Charge = 0.45, Hold = 0.65 },
		Chrome = { Charge = 0.55, Hold = 0.7 },
		Void = { Charge = 0.85, Hold = 0.85 },
		Rainbow = { Charge = 0.8, Hold = 0.85 },
		Astral = { Charge = 1.3, Breath = 0.15, Hold = 1.3 },
	},
	Gap = 0.25,
	End = 0.3,
	Compact = 0.75,
}

AwakeningConfig.V2 = {
	Common = true,
	Rare = true,
	Epic = true,
	Legendary = true,
	Mythic = true,
	Secret = true,
	Divine = true,
}
function AwakeningConfig.UsesV2(data): boolean
	return type(data) == "table" and AwakeningConfig.V2[data.Rarity] == true
end

AwakeningConfig.Beat2 = {
	Start = 0.3,
	Stage = {
		Big = { Lead = 0.34, React = 0.6 },
		Huge = { Lead = 0.34, React = 0.6 },
		Giant = { Lead = 0.36, React = 0.62 },
		Colossal = { Lead = 0.38, React = 0.66 },
		Titan = { Lead = 0.55, React = 0.92, Signature = true },
	},
	Accel = 0.9,
	Visual = {
		Golden = { Charge = 0.75, Hold = 0.85 },
		Chrome = { Charge = 0.8, Hold = 0.85 },
		Void = { Charge = 1, Hold = 0.9 },
		Rainbow = { Charge = 1, Hold = 0.95 },
		Astral = { Charge = 1.3, Breath = 0.12, Hold = 1.2 },
	},
	Gap = 0.15,
	End = 0.25,
	Compact = 0.75,
	Pace = 0.7,
}

function AwakeningConfig.HasMutation(data)
	local mutation = type(data) == "table" and data.Mutation
	if type(mutation) ~= "table" then return false end
	return MutationConfig.IsSize(mutation.Size) and mutation.Size ~= "Normal"
		or MutationConfig.IsVisual(mutation.Visual) and mutation.Visual ~= "Normal"
end

function AwakeningConfig.IsRepeat(mutation): boolean
	return type(mutation) == "table" and mutation.NewSize ~= true and mutation.NewVisual ~= true
end

AwakeningConfig.ExceptionalSize = "Colossal"
AwakeningConfig.ExceptionalVisual = "Rainbow"
function AwakeningConfig.IsExceptional(mutation): boolean
	if type(mutation) ~= "table" then return false end
	return MutationConfig.GetSize(mutation.Size).Order >= MutationConfig.GetSize(AwakeningConfig.ExceptionalSize).Order
		or MutationConfig.GetVisual(mutation.Visual).Order >= MutationConfig.GetVisual(AwakeningConfig.ExceptionalVisual).Order
end

function AwakeningConfig.BeatPlan(mutation, flag: boolean?, usesV2: boolean?)
	local beat = if usesV2 then AwakeningConfig.Beat2 else AwakeningConfig.Beat
	local pace = tonumber(beat.Pace) or 1
	local product = (if flag then beat.Compact else 1) * pace
	local v = beat.Start * pace
	local state = { stages = {}, v2 = usesV2 == true }
	local stages = stagesOf(mutation)

	for i, id in ipairs(stages) do
		local v2 = beat.Stage[id] or { Lead = 0.5, React = 0.3 }
		local v3 = beat.Accel ^ (i - 1)
		local lead = v2.Lead * v3 * product
		v += lead
		state.stages[i] = { id = id, at = v, lead = lead }
		if usesV2 then
			v += v2.React * pace + (i == 1 and 0 or 0)
		else
			v += (if v2.Signature then v2.React else v2.React * v3) * product
		end
	end
	local visual = if type(mutation) == "table" then mutation.Visual else nil
	local v2 = visual and beat.Visual[visual]
	if v2 then
		if #stages > 0 then v += beat.Gap * product end
		state.chargeAt = v
		v += v2.Charge * product + (v2.Breath or 0) * pace
		state.revealAt = v
		v += if usesV2 then v2.Hold * pace + (#stages == 0 and 0 or 0) else v2.Hold * product
	end
	v += beat.End * pace
	state.total = v
	return state
end

function AwakeningConfig.BeatsLength(data)
	if not AwakeningConfig.Universal or not AwakeningConfig.HasMutation(data) or AwakeningConfig.Uses(data) then
		return 0
	end
	local mutation = data.Mutation
	return AwakeningConfig.BeatPlan(
		mutation,
		AwakeningConfig.IsRepeat(mutation) and not AwakeningConfig.IsExceptional(mutation),
		AwakeningConfig.UsesV2(data)
	).total
end

AwakeningConfig.PrototypeMutation = {
	Size = "Titan",
	Visual = "Astral",
	Stages = { "Big", "Huge", "Giant", "Colossal", "Titan" },
}
AwakeningConfig.Cfg = AwakeningConfig.Timeline(AwakeningConfig.PrototypeMutation)

AwakeningConfig.DivineScene = {
	Paradise_6 = { Ready = true, Rider = true },
	Abyss_6 = { Ready = false, Rider = true },
	JadeRuins_6 = {
		Ready = false,
		Rider = false,
	},
}

AwakeningConfig.DivineCelestial = true
function AwakeningConfig.Uses(data): boolean
	if AwakeningConfig.DivineCelestial then return false end
	if type(data) ~= "table" or not AwakeningConfig.HasMutation(data) then return false end
	if (data.Tier or data.Rarity) ~= "Divine" then return false end
	local entry = AwakeningConfig.DivineScene[data.PetId]
	if not entry then return false end
	if entry.Ready == true then return true end
	return RunService:IsStudio() and data.Preview == true
end
function AwakeningConfig.DivineEntry(entry)
	return type(entry) == "table" and AwakeningConfig.DivineScene[entry.PetId] or nil
end

function AwakeningConfig:Odds(p)
	local luck = if type(self) == "table" and type(self.Luck) == "number" and self.Luck >= 1 then self.Luck else 1
	local sizeChances = MutationConfig.SizeChances(1)
	local visualChances = MutationConfig.VisualChances(1)
	local growthChain = MutationConfig.GrowthChain(1)
	local size = if type(self) == "table" then self.Size else "Normal"
	local visual = if type(self) == "table" then self.Visual else "Normal"
	local sizeChance, visualChance = sizeChances[size] or 0, visualChances[visual] or 0
	local reach = {}
	local v = 1
	for i = 2, #MutationConfig.Sizes do
		v *= growthChain[i - 1] or 0
		reach[MutationConfig.Sizes[i].Id] = if v > 0 then 1 / v else nil
	end
	local species = if p then RarityRatingConfig.ForHatch(p) else nil
	local combined
	if type(species) == "number" and species >= 1 then
		local v2 = 1 / species
		if size ~= "Normal" then v2 *= sizeChance end
		if visual ~= "Normal" then v2 *= visualChance end
		if v2 > 0 then combined = 1 / v2 end
	end
	return {
		luck = luck,
		size = if sizeChance > 0 then 1 / sizeChance else nil,
		visual = if visualChance > 0 then 1 / visualChance else nil,
		species = species,
		combined = combined,
		reach = reach,
	}
end

function AwakeningConfig.Commas(value: number)
	local text

	if value < 1000000000000000 then
		text = string.format("%.0f", math.floor(value + 0.5))
	else
		local match, match2 = string.format("%.14e", value):match("^(%d%.%d+)e%+?(%d+)$")
		local text2 = (match or ""):gsub("%.", "")
		text = text2 .. string.rep("0", math.max(0, (tonumber(match2) or 0) - (#text2 - 1)))
	end
	local text2 = text:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if text2:sub(1, 1) == "," then text2 = text2:sub(2) end
	return text2
end
function AwakeningConfig.OneIn(value: number?)
	if type(value) ~= "number" or value ~= value or value < 1 or value == math.huge then
		return ""
	end
	if value >= 1e30 then
		local NumberFormat = require(script.Parent:WaitForChild("NumberFormat"))
		return "1 IN " .. NumberFormat.Abbreviate(value)
	end

	return "1 IN " .. (value >= 1000000000000000 and "~" or "") .. AwakeningConfig.Commas(value)
end

return AwakeningConfig