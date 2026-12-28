local TitleStances = {}
local sin, cos, floor = math.sin, math.cos, math.floor
local function s(p, p2, value: number?): number
	return (sin(p * 2 * math.pi / p2 + (value or 0)))
end
local function sm(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function win(p, p2, p3, p4, p5, p6)
	local remainder = p % p2
	return sm((remainder - p3) / (p4 - p3)) * (1 - sm((remainder - p5) / (p6 - p5)))
end
local function mix(p, list, p2: number)
	local result = {}
	for i = 1, 6 do
		result[i] = p[i] + (list[i] - p[i]) * p2
	end
	for _, key in ipairs({ "lead", "both" }) do
		if p[key] and list[key] then
			result[key] = p[key] + (list[key] - p[key]) * p2
		else
			result[key] = if p2 < 0.5 then p[key] else list[key]
		end
	end
	result.up, result.floor, result.pole = p.up, p.floor, p.pole
	return result
end
TitleStances.mix = mix

local function plant(value: number?, value2: number?, value3: number?, value4: number?, value5: number?)
	return { value or 1.75, value2 or 3, value3 or -0.5, value4 or 0.05, 1, value5 or 0.05, floor = true }
end
local function shoulder()
	return { 0, -0.52, -0.98, 0.03, 0.74, 0.68, lead = 4.5, pole = { 0.8, -0.6, 0.1 } }
end
local function back()
	return { 0.34, -1.4, 0.42, -0.36, 0.86, 0.32, lead = 3.7, pole = { 0.7, -0.2, 0.7 } }
end
local function yoke()
	return { 1.05, 0.44, 0.46, 1, 0.03, 0, lead = 1.9, both = -4.2, pole = { 0.4, -1, 0.1 } }
end
local v = {
	Thrower = function(p, _)
		local result = win(p, 3.4, 1.5, 2.05, 2.1, 2.3)
		local result2 = win(p, 3.4, 2.08, 2.24, 2.5, 3.1)
		return mix(mix({ 0.42, -0.05, -0.25, -0.05, 0.1, -1, lead = 3.3, pole = { 0.8, -0.6, 0.4 } }, {
			0.42,
			0.42,
			0.7,
			-0.12,
			0.08,
			-1,
			lead = 3.3,
		}, result), { 0.1, 0.25, -1.45, -0.02, -0.06, -1, lead = 3.3 }, result2)
	end,
	Skilled = function(_, _) return back() end,
	Veteran = function(p, state)
		local result = win(p, 9, 5.4, 6.2, 6.6, 7.4)
		state.W, state.N = { -9 + 1.4 * s(p, 4.4), 0, 0 }, { 2 + 8 * result, 14 * s(p, 9), 4 * result }

		local v = { 0.1, 3.15, -1.35, 0, 1, 0.1, floor = true }

		v.both = -0.5
		v.pole = { 0.9, -0.5, 0.1 }
		return v
	end,
	SpearMaster = function(p: number, p2)
		local remainder = p % 5.2
		local angle = 4 * math.pi * sm((remainder - 2.65) / 1.5)
		p2.LA = { 82, 14, 0, 14, -40 }
		local v = { -0.05, -0.85, -0.6, -0.3, 0.14, -1, lead = 3.6, pole = { 0.9, -0.5, 0.3 } }
		if remainder > 2.65 and remainder < 4.15 then
			local sin2 = sin(math.pi * sm((remainder - 2.65) / 1.5))
			local sum = v[1] + sin2 * 0.5
			local sum2 = v[2] + sin2 * 0.9
			local difference = v[3] - sin2 * 0.45
			v[1] = sum
			v[2] = sum2
			v[3] = difference
			v[4], v[5], v[6] = cos(angle) * -0.3, cos(angle) * 0.14 + sin(angle), -cos(angle) + sin(angle) * 0.14
		else
			v.both = 1.75
		end
		return v
	end,
	Unstoppable = function(_, _) return yoke() end,
	Limitless = function(p, _)
		local back2 = back()
		back2[4] += 0.3 * s(p, 7.2)
		back2[1] += 0.2 * s(p, 4.8)
		return back2
	end,
	BlackDahlia = function(p, _)
		local result = win(p, 6.4, 4, 4.08, 4.5, 4.9)
		return {
			0.28 + 0.06 * s(p, 3.8),
			-1.72,
			-0.12,
			0.12 + 0.12 * s(p, 5.2) - 0.5 * result,
			-0.96,
			-0.22,
			lead = 2.3,
			up = true,
		}
	end,
	Stormcaller = function(p, _)
		return { 0.75, -1.2, -0.3, 0.34, -0.42 - 0.1 * s(p, 2.6), -0.84, lead = 3.1 }
	end,
	Timeless = function(p: number, p2)
		local rounded = floor(p)
		local angle = (rounded + sm((p - rounded) * 5)) * math.pi / 6
		p2.LA = { -26, 8, 48, 74 }
		return { -0.25, -0.1, -1.5, sin(angle), cos(angle), 0.02, lead = 3.55, up = true, pole = { 0.8, -0.8, 0 } }
	end,
	Collector = function(_, _)
		return { 1.8, 2.8, -0.35, 0.05, 1, 0.05, floor = true }
	end,
	Hunter = function(_, _)
		return { 1.62, 2.75, -0.75, 0.06, 1, 0.04, floor = true }
	end,
	BeastHunter = function(p, _)
		local result = s(p, 3.4)
		return { 0.3, -0.95 + 0.05 * result, -0.85, -0.2, -0.05, -1, lead = 3.1, pole = { 1, 0.1, 0.4 } }
	end,
	BeastMaster = function(_, _)
		return { 1.9, 3.2, -0.35, 0.1, 1, 0.05, floor = true }
	end,
	Lucky = function(_, _) return shoulder() end,
	TheChosen = function(_, _) return { 0.72, -0.3, -0.85, 0.1, 1, 0.02, lead = 3.6, up = true } end,
	Blessed = function(_, _)
		return { -1.02, -0.6, -1.12, 0, 1, 0.05, lead = 3.6, both = -0.55, up = true, pole = { 0.7, -0.8, 0.2 } }
	end,
	Godlike = function(p, _)
		return { 0.1, -1.42, -1.2, -1, 0.04 + 0.02 * s(p, 5.2), 0, lead = 4.7, both = 2.4, pole = { 0.8, -0.3, 0.5 } }
	end,
	Perfectionist = function(p, p2)
		local result = win(p, 5, 3.2, 3.4, 3.5, 3.9)
		p2.N = { -2 - 7 * result, -8, 9 - 9 * result }
		return {
			-0.05,
			0.12,
			-1.4,
			-1,
			0.03 * (1 - result) + 0.015 * s(p, 2.4),
			-0.05,
			lead = 4.6,
			both = 1.9,
			pole = { 0.6, -0.9, 0 },
		}
	end,
	RoseEmpress = function(_, _)
		return { 2.05, 3, -0.6, 0.12, 1, 0.02, floor = true }
	end,
	Corrupted = function(p, _)
		local result = win(p, 3.7, 2.1, 2.14, 2.2, 2.3)
		return {
			0.35 + 0.3 * result,
			-1.6 + 0.5 * result,
			-0.3,
			0.22 - 0.7 * result,
			-0.62 + 0.8 * result,
			-0.8,
			lead = 3,
		}
	end,
	Worldeater = function(p, _)
		local result = win(p, 6.4, 2.2, 3.1, 4.4, 5.2)
		return {
			0.6 + 0.4 * result,
			-0.6 + 0.9 * result,
			-0.9 + 0.3 * result,
			0.12 + 0.3 * result,
			1,
			-0.05,
			lead = 3.6,
			up = true,
		}
	end,
	Explorer = function(_, _)
		return { 1.8, 3.2, -0.6, 0.06, 1, 0.05, floor = true }
	end,
	Adventurer = function(_, _) return shoulder() end,
	Conqueror = function(_, _)
		return { 1.85, 3.7, -0.85, 0.05, 1, 0, floor = true }
	end,
	Powerhouse = function(p, _)
		local result = win(p, 2.6, 0.2, 0.9, 1.6, 2.2)
		return {
			0.3,
			0.02 + 1.55 * result,
			-0.72 + 0.3 * result,
			-1,
			sin(p * 53) * 0.012 * result,
			0,
			lead = 4.9,
			both = 2.6,
			pole = { 0.8, -0.9, -0.2 },
		}
	end,
	Landlord = function(_, _) return shoulder() end,
	Arsenal = function(_, _) return back() end,
	Celestial = function(p, _)
		local _, angle = p * 2 * math.pi / 5.4, p * 2 * math.pi / 5.4 + math.rad(126)
		return {
			cos(angle) * 0.35 + 0.45,
			sin(angle) * 0.75 + 0.15,
			-1.05,
			cos(angle) * 0.55 + -0.2,
			0.8,
			sin(angle) * 0.35 + -0.6,
			lead = 2.9,
			up = true,
		}
	end,
	Riftwalker = function(_, _)
		return { 0.5, -1.2, 0.4, 0.05, 0.12, -1, lead = 2.4, pole = { 0.5, 0, 1 } }
	end,
	Sealbreaker = function(p, _)
		local result = win(p, 4.4, 0.5, 2, 2.1, 2.2)
		local result2 = win(p, 4.4, 2.05, 2.2, 2.9, 3.8)
		return {
			0.12 + 0.1 * result,
			-0.5 + 1.85 * result2,
			-1.12 + 0.5 * result2,
			-1,
			sin(p * 57) * 0.03 * result,
			0,
			lead = 4.8,
			both = 2.35 + 0.25 * result,
			pole = { 0.9, -0.5, 0.2 },
		}
	end,
	VoidSovereign = function(_, _) return { 0.62, 0, -1.1, 0.1, 1, 0.02, lead = 3.4, up = true } end,
	Titanborn = function(_, _) return yoke() end,
	OG = function(_, _) return shoulder() end,
	Creator = function(p, p2)
		p2.LA = { 60, 10, 14, 72, -44 }
		local result = s(p, 3.2)
		local result2 = s(p, 1.6, 0.6)
		return {
			0.15 + 0.3 * result,
			-0.1 + 0.28 * result2,
			-1.3,
			-0.12 + 0.35 * result,
			0.3 + 0.3 * result2,
			-1,
			lead = 2.7,
		}
	end,
	Tester = function(p: number, p2)
		if p2.glitch then
			local angle = floor(p % 2.9 * 26)
			return {
				0.5,
				angle % 3 * 0.6 + -0.6,
				-0.9,
				sin(angle * 2.4),
				cos(angle * 1.7),
				sin(angle),
				lead = angle % 4 + 1.5,
			}
		end
		return plant(nil, nil, -0.55, 0.08)
	end,
	Developer = function(_, _) return back() end,
	Champion = function(p, p2)
		local result = win(p, 5.6, 0.2, 0.6, 3.4, 4)
		local v = result * math.max(0, s(p, 0.7)) * 0.32
		p2.LA = { -8, 38, 24, 74 }
		return mix({ 0.6, -0.5, -0.9, 0.06, 1, 0, lead = 3.6, up = true }, {
			0.22,
			1.62 - v,
			-0.3,
			0.06,
			1,
			-0.04,
			lead = 3.4,
		}, result)
	end,
	Owner = function(_, _)
		return { 1.32, -0.86, -0.95, 0.02, 1, 0.02, lead = 3.7, up = true, pole = { 0.9, -0.6, 0.3 } }
	end,
	OwnerClassic = function(p, _)
		return { 0.82, -1.2, -0.2, 0.36, -0.36 - 0.05 * s(p, 4.6), -0.86, lead = 3.3 }
	end,
}
local set = { Unstoppable = true, Titanborn = true, Powerhouse = true, Veteran = true }
function TitleStances.Armed(key: string, p: number, p2, kind: string)
	local fn = v[key]
	if not fn then return p2, nil end
	local v2 = fn(p, p2)
	if kind == "heavy" and not v2.floor then
		if set[key] then
			v2 = yoke()
			v2.lead, v2.both = 5, -4.2
		else
			local float = p2.float or 0
			local v3 = 3.1 + float * 0.75
			v2 = { 1.95, v3 or 3, -0.75, 0.05, 1, 0.02, floor = true }
		end
	elseif kind == "heavy" then
		v2.both = nil
		v2[1] = math.max(v2[1], 1.9)
	end
	if kind == "dual" and v2.both then
		v2.both = nil
		if v2[1] < 0.2 and not v2.floor then v2[1] = 0.35 end
		if math.abs(v2[4]) > 0.8 then v2[4], v2[5], v2[6] = math.sign(v2[4]) * 0.35, 0.2, -1 end
	end
	return p2, v2
end

local la = { -26, 8, 48, 74 }
local la2 = { -8, 38, 24, 74 }
local la3 = { 74, 30, 0, 22, 62 }
local la4 = { 44, 40, 0, 58, 24 }
local la5 = { 24, 72, -20, 18, 20 }
local la6 = { 62, -8, 28, 84, 0 }
local v2 = { RL = { -10, 4, 26 }, LL = { 20, 4, 58 } }
local ready = {}
TitleStances.Ready = ready
local function def(list, p)
	for _, item in ipairs(list) do
		local clone = table.clone(p)
		ready[item] = clone
	end
end
def({ "Thrower" }, { W = { -3, 0, 0 }, e = "hop", k = 1 })
def({ "Skilled" }, { W = { 3, -6, 0 }, LA = la, e = "spin", k = 1 })
def({ "Collector", "Explorer", "Landlord" }, { W = { 1, 0, 0 }, e = "rise", k = 1 })
def({ "Adventurer" }, { W = { 4, 0, 0 }, LA = la2, e = "hop", k = 2 })
def({ "Hunter", "BeastHunter" }, { W = { -13, 0, 0 }, N = { 11, 0, 0 }, LA = la4, y = -0.28, e = "rise", k = 1 })
def({ "Riftwalker" }, { W = { -4, 0, 0 }, LA = la3, e = "blink", k = 1 })
def({ "Veteran" }, { W = { -2, 0, 0 }, e = "rise", k = 0 })
def({ "Powerhouse", "Unstoppable", "Titanborn", "Worldeater" }, {
	W = { -8, 0, 0 },
	N = { 6, 0, 0 },
	LA = la4,
	y = -0.2,
	e = "stomp",
	k = 1,
})
def({ "Tester" }, { W = { 0, 0, 0 }, e = "blink", k = 3 })
def({ "Corrupted" }, { W = { -7, 4, 7 }, N = { 4, -6, 16 }, LA = la4, e = "rise", k = 1 })
def({ "SpearMaster", "Arsenal" }, { W = { -4, 0, 0 }, e = "spin", k = 3 })
def({ "BeastMaster" }, { W = { 0, 0, 0 }, LA = la3, e = "rise", k = 1 })
def({ "Conqueror", "Champion" }, { W = { 5, 0, 0 }, N = { 4, 0, 0 }, LA = la2, e = "hop", k = 2 })
def({ "Sealbreaker" }, { W = { -6, 0, 0 }, LA = la4, e = "stomp", k = 1 })
def({ "OG" }, { W = { 6, 0, 0 }, LA = la2, e = "rise", k = 2 })
def({ "Lucky" }, { W = { 3, 0, 0 }, LA = la3, e = "hop", k = 2 })
def({ "RoseEmpress" }, { W = { 5, 0, 4 }, N = { 2, 0, -6 }, LA = la, e = "spin", k = 1 })
def({ "Perfectionist" }, { W = { 5, 0, 0 }, LA = la, e = "rise", k = 1 })
def({ "Creator" }, { W = { 2, 0, 3 }, LA = la3, e = "spin", k = 2 })
def({ "BlackDahlia" }, {
	f = 0.32,
	W = { 3, 0, 5 },
	N = { 0, 0, 14 },
	LA = { 4, 22, 0, 26, 26 },
	RL = v2.RL,
	LL = v2.LL,
	e = "drop",
	k = 1,
})
def({ "Celestial", "Limitless", "TheChosen" }, {
	f = 0.6,
	W = { 5, 0, 0 },
	N = { 6, 0, 0 },
	LA = la5,
	RL = v2.RL,
	LL = v2.LL,
	e = "drop",
	k = 2,
})
def({ "Timeless" }, { f = 0.5, W = { 3, 0, 0 }, LA = la3, RL = v2.RL, LL = v2.LL, e = "drop", k = 1 })
def({ "Stormcaller" }, {
	f = 0.4,
	W = { 2, 0, 0 },
	LA = { 120, 34, 0, 20, 0 },
	RL = v2.RL,
	LL = v2.LL,
	e = "drop",
	k = 1,
})
def({ "Blessed" }, {
	f = 0.55,
	W = { 3, 0, 0 },
	N = { -4, 0, 0 },
	LA = la6,
	RL = v2.RL,
	LL = { 8, 2, 40 },
	e = "drop",
	k = 1,
})
def({ "Godlike" }, {
	f = 0.75,
	W = { 5, 0, 0 },
	N = { 4, 0, 0 },
	LA = la3,
	RL = { 58, 30, 104 },
	LL = { -6, 4, 20 },
	e = "drop",
	k = 2,
})
v.Admin = v.OwnerClassic
def({ "VoidSovereign", "Owner", "OwnerClassic", "Admin" }, {
	f = 0.5,
	W = { 5, 0, 0 },
	N = { 2, 0, 0 },
	LA = { 20, 34, 0, 34, 30 },
	RL = v2.RL,
	LL = v2.LL,
	e = "drop",
	k = 2,
})
def({ "Developer" }, {
	f = 0.25,
	W = { 0, 0, 0 },
	LA = { 48, 8, 14, 60, 0 },
	RL = { 4, 3, 16 },
	LL = { -6, 3, 30 },
	e = "blink",
	k = 1,
})
require(script.Parent:WaitForChild("TitleVip")).Stances(v, TitleStances, def)
require(script.Parent:WaitForChild("TitleRealm2")).Stances(v, TitleStances, def)
require(script.Parent:WaitForChild("TitleDevotion")).Stances(v, TitleStances, def)
require(script.Parent:WaitForChild("TitleEggs")).Stances(v, TitleStances, def)
return TitleStances