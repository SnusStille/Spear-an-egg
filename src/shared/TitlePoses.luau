local TitlePoses = { List = {}, Float = {} }
local List = TitlePoses.List
local rad, max = math.rad, math.max
local floor = math.floor
local function s(p, p2, value: number?): number
	return math.sin(p * 2 * math.pi / p2 + (value or 0))
end
local function sm(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function lerp(a, b, t)
	return a + (b - a) * t
end

local function win(p, p2, p3, p4, p5, p6)
	local remainder = p % p2
	return sm((remainder - p3) / (p4 - p3)) * (1 - sm((remainder - p5) / (p6 - p5)))
end
local function mix(items, dict, t)
	local result = {}
	for k, item in pairs(items) do
		local entry = dict[k]
		if type(item) == "table" then
			local list = {}
			for i = 1, max(#item, entry and #entry or 0) do
				list[i] = lerp(item[i] or 0, entry and entry[i] or 0, t)
			end
			result[k] = list
		elseif type(item) == "number" then
			result[k] = lerp(item, entry or 0, t)
		end
	end
	return result
end
TitlePoses.sm = sm
TitlePoses.win = win

function List.Thrower(p)
	local result = s(p, 0.72)
	local result2 = win(p, 3.4, 1.5, 2.05, 2.1, 2.3)
	local result3 = win(p, 3.4, 2.08, 2.24, 2.5, 3.1)
	return {
		root = { 0, 0.05 * result, 0 }, W = { 2 - 4 * result3, -10 - 26 * result2 + 38 * result3, 0 },
		N = { 0, 10 + 16 * result2 - 26 * result3, 0 },
		RA = { -8 - 48 * result2 + 118 * result3, 14 + 26 * result2, 0, 38 + 62 * result2 - 30 * result3 },
		LA = { 26 + 46 * result2 - 40 * result3, 12, 0, 40 - 18 * result2 },
		RL = { -16, 7, 14 + 3 * result, 18 }, LL = { 16, 6, 16 + 3 * result, 4 },
	}
end
function List.Skilled(p)
	local result = win(p, 4.2, 2.2, 2.5, 2.6, 3.3)
	return {
		W = { 1 + s(p, 3.6), -22 + 14 * result, 0 }, N = { -6, 20 - 10 * result, 0 }, RA = { -26, 6, 48, 74 },
		LA = { 72 + 16 * result, -4 + 40 * result, 20, 98 - 86 * result, 0 },
		RL = { -6, 5, 6, 24 }, LL = { 8, 4, 8, 0 },
	}
end
function List.Veteran(p)
	local result = s(p, 4.4)
	local result2 = win(p, 9, 5.4, 6.2, 6.6, 7.4)
	return {
		W = { 5 + 1.6 * result, 0, 0 }, N = { 4 - 8 * result2, 14 * s(p, 9), 5 * result2 },
		RA = { 46 + 1.5 * result, -14, 52, 104 }, LA = { 52 + 1.5 * result, -12, 50, 98 },
		RL = { 0, 12, 4, 14 }, LL = { 0, 12, 4, 14 },
	}
end
function List.SpearMaster(p, _)
	local result = s(p, 2.8)
	local result2 = win(p, 5.2, 2.6, 2.95, 3, 3.35)
	local result3 = win(p, 5.2, 3.15, 3.42, 3.9, 4.6)
	return {
		W = { -8 - 2 * result, 26 - 60 * result2 + 44 * result3, 0 }, N = { 6, -24 + 40 * result2 - 34 * result3, 0 },
		RA = { 24 + 118 * result2 + 40 * result3, 26 + 20 * result2, 0, 62 - 36 * result2 - 30 * result3 },
		LA = { 82 - 20 * result2, 14 + 50 * result2, 0, 14 + 20 * result2, -40 },
		RL = { -34 + 6 * result3, 12, 34, 30 }, LL = { 40 + 10 * result3, 8, 52 + 8 * result3, 0 },
	}
end
function List.Unstoppable(x)
	local v = x % 3.1 / 3.1
	local product = sm(v / 0.5) * (1 - sm((v - 0.5) / 0.22))
	local product2 = math.sin(x * 61) * 0.9 * (0.25 + product)
	return {
		W = { -20 + 26 * product, 0, product2 * 0.6 }, N = { 14 - 6 * product, 0, 0 },
		RA = { -14 - 12 * product + product2, 26 + 16 * product, 0, 52 + 10 * product },
		LA = { -14 - 12 * product - product2, 26 + 16 * product, 0, 52 + 10 * product },
		RL = { 8, 20, 30 - 10 * product, 24 }, LL = { 8, 20, 30 - 10 * product, 24 },
	}
end
TitlePoses.Float.Limitless = 0.9
function List.Limitless(p)
	local v = {
		W = { 12, 0, 0 },
		N = { 12, 0, 0 },
		RA = { 10, 74, 0, 14 },
		LA = { 10, 74, 0, 14 },
		RL = { 46, 4, 84 },
		LL = { -6, 2, 12 },
	}
	local v2 = {
		W = { 6, 26, 0 },
		N = { 18, -14, 0 },
		RA = { -30, 24, 0, 34 },
		LA = { 164, 12, 0, 8 },
		RL = { -22, 4, 36 },
		LL = { 16, 2, 20 },
	}
	local v3 = {
		W = { -10, -20, 0 },
		N = { -14, 14, 0 },
		RA = { 62, -10, 30, 96 },
		LA = { 58, -8, 30, 100 },
		RL = { 74, 10, 112 },
		LL = { 62, 10, 108 },
	}
	local list = { v, v2, v3 }
	local v4 = p / 2.4
	local rounded = floor(v4)
	local result = mix(list[rounded % 3 + 1], list[(rounded + 1) % 3 + 1], sm((v4 - rounded) * 1.5 - 0.25))
	result.float = 0.9 + 0.14 * s(p, 3.4)
	return result
end
function List.BlackDahlia(p)
	local result = win(p, 6.4, 4, 4.08, 4.5, 4.9)
	return {
		float = 0.35 + 0.08 * s(p, 4.6), W = { -5, 5 * s(p, 5.2), 7 * s(p, 4.6) - 6 * result },
		N = { -10 + 8 * result, 0, 20 + 5 * s(p, 5.2) - 44 * result }, RA = { -4, 16 + 3 * s(p, 3.8), 0, 16, 26 },
		LA = { 4 + 30 * result, 22 - 3 * s(p, 3.8), 0, 22 + 40 * result, 26 },
		RL = { 4, 2, 10 }, LL = { -8, 2, 22 },
	}
end
TitlePoses.Float.BlackDahlia = 0.35
TitlePoses.Float.Stormcaller = 0.55
function List.Stormcaller(p)
	local result = win(p, 5, 0.4, 1.3, 3, 3.7)
	local product = math.sin(p * 47) * 1.2 * result
	return {
		float = 0.15 + 0.4 * result + 0.05 * s(p, 2.6), W = { 6 + 8 * result, 10 * result, product * 0.4 },
		N = { 6 + 20 * result, -6 * result, 0 }, RA = { -12, 34 + 10 * result, 0, 30 },
		LA = { 38 + 132 * result + product, 24 - 12 * result, 0, 40 - 30 * result },
		RL = { -8 - 8 * result, 10, 14 + 20 * result }, LL = { 8 + 10 * result, 10, 14 + 30 * result },
	}
end
TitlePoses.Float.Timeless = 0.8
function List.Timeless(p: number)
	local rounded = floor(p)
	local v = (rounded + sm((p - rounded) * 5)) * 30 % 360
	if v > 180 then v = 360 - v end
	return {
		float = 0.8 + 0.1 * s(p, 4), W = { 4, 0, 0 }, N = { 6, 0, 0 }, RA = { 14, 22, 0, 24 },
		LA = { 0, 176 - v * 0.95, 0, 2 },
		RL = { -4, 2, 8 }, LL = { 24, 3, 52 },
	}
end

function List.Collector(p)
	return {
		W = { -4, 10, 0 },
		N = { -18 + 2 * s(p, 2.4), -12, 6 },
		RA = { -10, 36, 26, 74 },
		LA = { 54 + 2 * s(p, 2.4), 2, 8, 82, 30 },
		RL = { 0, 6, 2, 10 },
		LL = { 14, 9, 22, 20 },
	}
end
function List.Hunter(p)
	local v = 26 * s(p, 6.2)
	return {
		W = { -22 + 1.5 * s(p, 3.2), 8 + v * 0.2, 0 },
		N = { 16, v, 0 },
		RA = { 46, 14, 0, 12, -10 },
		LA = { 44, 6, 10, 62 },
		RL = { 6, 8, 104, 0 },
		LL = { 84, 10, 84, 6 },
	}
end
function List.BeastHunter(p)
	local result = s(p, 3.4)
	local result2 = win(p, 6.8, 4.2, 4.32, 4.9, 5.3)
	return {
		root = { 0.22 * result, 0, 0 },
		W = { -34, 8 * result + 16 * result2, 5 * result },
		N = { 34, 18 * s(p, 5.1) - 44 * result2, 0 },
		RA = { 46 - 8 * result, 26, 0, 42, 20 },
		LA = { 46 + 8 * result, 26, 0, 42, 20 },
		RL = { 58, 20, 82 + 6 * result, 26 },
		LL = { 58, 20, 82 - 6 * result, 26 },
	}
end
function List.BeastMaster(p)
	local result = s(p, 2.6)
	return {
		W = { 6, -8, 0 },
		N = { 2, 26 + 6 * s(p, 7), -6 },
		RA = { -8, 34, 24, 72 },
		LA = { 22 + 6 * result, 46 + 4 * result, 0, 24, 40 },
		RL = { 0, 8, 4, 16 },
		LL = { 8, 9, 10, 12 },
	}
end
function List.Lucky(p)
	local result = win(p, 2.2, 0.28, 0.36, 0.4, 0.7)
	local result2 = win(p, 2.2, 1.46, 1.56, 1.6, 1.95)
	return {
		W = { 8, 8, 0 },
		N = { -6 + 26 * win(p, 2.2, 0.34, 0.7, 1, 1.5), -10, 5 },
		RA = { 146, 34, 0, 118 },
		LA = { 50 + 26 * result - 10 * result2, 6, 6, 74 - 10 * result, 34 },
		RL = { 2, 7, 2, 12 },
		LL = { 16, -7, 20, 4 },
	}
end
TitlePoses.Float.TheChosen = 1.3
function List.TheChosen(p)
	return {
		float = 1.3 + 0.16 * s(p, 4.8),
		W = { 14 + 2 * s(p, 4.8), 0, 0 },
		N = { 22, 0, 0 },
		RA = { 14, 54 + 5 * s(p, 4.8), -30, 22, 30 },
		LA = { 14, 54 + 5 * s(p, 4.8), -30, 22, 30 },
		RL = { -8, 1, 12 },
		LL = { 10, 1, 40 },
	}
end
TitlePoses.Float.Blessed = 0.8
function List.Blessed(p)
	return {
		float = 0.8 + 0.12 * s(p, 4.2),
		W = { -3, 0, 0 },
		N = { -20 + 2 * s(p, 4.2), 0, 0 },
		RA = { 52, -8, 34, 102 },
		LA = { 52, -8, 34, 102 },
		RL = { 6, 2, 26 },
		LL = { -12, 2, 48 },
	}
end
TitlePoses.Float.Godlike = 1.7
function List.Godlike(p)
	return {
		float = 1.7 + 0.18 * s(p, 5.2),
		W = { 4 + s(p, 5.2), 0, 0 },
		N = { 2, 0, 0 },
		RA = { 30, 26, -10, 30, 24 },
		LA = { 30, 26, -10, 30, 24 },
		RL = { 76, 48, 112 },
		LL = { 76, 48, 112 },
	}
end
function List.Perfectionist(p)
	local result = win(p, 5, 3.2, 3.4, 3.5, 3.9)
	return {
		W = { 0, 6, 0 },
		N = { -4 - 8 * result, -6, 6 - 6 * result },
		RA = { 26, -16, 56, 84 },
		LA = { 58, -14, 18, 126, 10 },
		RL = { 0, 3, 0, 8 },
		LL = { 2, 3, 2, 8 },
	}
end
function List.RoseEmpress(p)
	local result = s(p, 4.4)
	return {
		root = { 0.08 * result, 0, 0, 0, 0, -3 * result },
		W = { 4, 8, 6 * result },
		N = { -4, -14, -8 - 3 * result },
		RA = { -12, 38, 26, 76 },
		LA = { 62, -2, 14, 112, 24 },
		RL = { 2, 5, 3, 14 },
		LL = { 14, 2, 22, 6 },
	}
end
function List.Corrupted(p)
	local sum = win(p, 3.7, 2.1, 2.14, 2.2, 2.3) + 0.8 * win(p, 3.7, 2.4, 2.44, 2.5, 2.62)
	return {
		W = { -20 + 2 * s(p, 3), 6, 10 - 14 * sum },
		N = { 4 + 14 * sum, -10 + 30 * sum, 26 - 50 * sum },
		RA = { 8, 20 + 10 * sum, 0, 26, 30 },
		LA = { 26 - 20 * sum, 30, 20, 60 + 30 * sum, 40 },
		RL = { 10, 10, 22, 8 },
		LL = { -4, 12, 12, 20 },
	}
end
TitlePoses.Float.Worldeater = 1.5
function List.Worldeater(p)
	local result = win(p, 6.4, 2.2, 3.1, 4.4, 5.2)
	return {
		float = 1.1 + 0.4 * result + 0.1 * s(p, 5),
		W = { -8 + 22 * result, 0, 0 },
		N = { -14 + 34 * result, 0, 0 },
		RA = { 30 - 34 * result, 16 + 52 * result, 10, 66 - 44 * result, 20 },
		LA = { 30 - 34 * result, 16 + 52 * result, 10, 66 - 44 * result, 20 },
		RL = { 24 - 30 * result, 4, 50 - 20 * result },
		LL = { 40 - 34 * result, 4, 70 - 20 * result },
	}
end

function List.Explorer(p)
	local v = 34 * s(p, 7)
	return {
		W = { -4, v * 0.35, 0 },
		N = { 4, v * 0.6, 0 },
		RA = { -10, 34, 24, 74 },
		LA = { 112, 20, 44, 100, -20 },
		RL = { -14, 6, 6, 14 },
		LL = { 30, 6, 38, 0 },
	}
end
function List.Adventurer(p)
	return {
		W = { 9 + 1.5 * s(p, 4), 0, 0 },
		N = { 6, 18 * s(p, 8), 0 },
		RA = { -10, 40, 30, 80 },
		LA = { -10, 40, 30, 80 },
		RL = { 0, 15, 2, 18 },
		LL = { 0, 15, 2, 18 },
	}
end
function List.Conqueror(p)
	return {
		W = { -6 + s(p, 4), 8, 0 },
		N = { 6, 12 * s(p, 8) - 6, 0 },
		RA = { -8, 36, 24, 74 },
		LA = { 50, 4, 14, 62 },
		RL = { -8, 10, 2, 18 },
		LL = { 74, 10, 72, 8 },
	}
end
function List.Powerhouse(p)
	local result = win(p, 2.6, 0.2, 0.9, 1.6, 2.2)
	local product = math.sin(p * 53) * 1.2 * result
	return {
		W = { 2 + 6 * result, 0, 0 },
		N = { 2 + 6 * result, 20 * s(p, 10.4), 0 },
		RA = { 8 + product, 40 + 44 * result, 0, 60 + 62 * result },
		LA = { 8 - product, 40 + 44 * result, 0, 60 + 62 * result },
		RL = { 6, 16, 14 - 6 * result, 20 },
		LL = { 6, 16, 14 - 6 * result, 20 },
	}
end
function List.Landlord(p)
	local result = win(p, 6, 2.6, 3.2, 4.4, 5)
	local tap = max(0, s(p, 0.5)) * (1 - result)
	return {
		W = { 4, 14 - 30 * result, 0 },
		N = { 4 + 6 * result, -10 - 22 * result, 4 },
		RA = { -10, 38, 28, 78 },
		LA = { 30 + 58 * result, 4 + 26 * result, 40 - 40 * result, 92 - 82 * result },
		RL = { 0, 6, 0, 8 },
		LL = { 12, 9, 16, 16 },
		tap = tap,
	}
end
function List.Arsenal(p)
	local result = win(p, 5.4, 2.4, 2.8, 3.8, 4.5)
	return {
		W = { 4, -8 + 12 * result, 0 },
		N = { 2, 8 - 8 * result, 0 },
		RA = { -14, 12, 40, 62 },
		LA = { -14 + 106 * result, 12 + 8 * result, 40 * (1 - result), 62 - 54 * result, -50 * result },
		RL = { -2, 9, 3, 14 },
		LL = { 4, 8, 6, 10 },
	}
end
TitlePoses.Float.Celestial = 1
function List.Celestial(p)
	local angle, angle2 = p * 2 * math.pi / 5.4, p * 2 * math.pi / 5.4 + math.rad(126)
	return {
		float = 1 + 0.14 * s(p, 4.4), W = { 6, math.sin(angle) * 10, math.sin(angle) * 4 },
		N = { math.sin(angle2) * 5 + 10, math.sin(angle) * 14, 0 },
		RA = { math.sin(angle2) * 40 + 66, math.cos(angle2) * 24 + 30, 0, math.cos(angle2) * 14 + 34, 24 },
		LA = { math.sin(angle) * 40 + 66, math.cos(angle) * 24 + 30, 0, math.cos(angle) * 14 + 34, 24 },
		RL = { -12, 2, 22 }, LL = { 14, 2, 44 },
	}
end
function List.Riftwalker(p)
	local result = win(p, 4.6, 1.2, 2, 3, 3.6)
	return {
		root = { 0, 0, -0.25 * result },
		W = { -8, -16 + 8 * result, 0 },
		N = { 6, 14 - 6 * result, 0 },
		RA = { -30, 14, 0, 34 },
		LA = { 34 + 56 * result, 6, 0, 46 - 40 * result, -36 * result },
		RL = { -26, 5, 22, 10 },
		LL = { 30, 4, 26, 0 },
	}
end
function List.Sealbreaker(p)
	local result = win(p, 4.4, 0.5, 2, 2.1, 2.2)
	local result2 = win(p, 4.4, 2.05, 2.2, 2.9, 3.8)
	local product = math.sin(p * 57) * 1.6 * result
	return {
		W = { -16 * result + 16 * result2 + 2, 0, product * 0.5 },
		N = { -10 * result + 18 * result2, 0, 0 },
		RA = {
			40 * (1 - result2) + product,
			20 + 18 * result + 46 * result2,
			20 * (1 - result2),
			74 - 6 * result - 56 * result2,
		},
		LA = {
			40 * (1 - result2) - product,
			20 + 18 * result + 46 * result2,
			20 * (1 - result2),
			74 - 6 * result - 56 * result2,
		},
		RL = { 8, 18, 28 - 12 * result2, 20 },
		LL = { 8, 18, 28 - 12 * result2, 20 },
	}
end
TitlePoses.Float.VoidSovereign = 0.5
function List.VoidSovereign(p)
	return {
		float = 0.55 + 0.1 * s(p, 5),
		seat = true,
		W = { 8, 0, 6 },
		N = { -4 + 2 * s(p, 5), 10 * s(p, 9), -10 },
		RA = { 30, 18, 0, 56, -10 },
		LA = { 46, 16, 14, 126, 10 },
		RL = { 84, 12, 82 },
		LL = { 92, -2, 64 },
	}
end
function List.Titanborn(p)
	local result = win(p, 5, 2.4, 2.9, 2.95, 3.06)
	return {
		root = { 0, 0, 0, 0, 0, 3 * result },
		W = { -6 + s(p, 3.6), 0, 4 * result },
		N = { 6, 12 * s(p, 7.2), 0 },
		RA = { 24, 36, 10, 74 },
		LA = { 24, 36, 10, 74 },
		RL = { 34, 32, 52, 34 },
		LL = { 34 + 34 * result, 32, 52 + 26 * result, 34 },
	}
end

function List.OG(p)
	return {
		seat = true,
		W = { 16 + s(p, 4.4), 0, 0 },
		N = { -4, 14 * s(p, 8.8), 5 },
		RA = { 18, 30, 0, 50 },
		LA = { 146, 36, 0, 122 },
		RL = { 84, 8, 80 },
		LL = { 98, -12, 36 + 4 * s(p, 1.4) },
	}
end
function List.Creator(p)
	local v = 10 * s(p, 5)
	return {
		W = { -2, v * 0.6, 0 },
		N = { 2, v, 8 },
		RA = { 84 + 4 * s(p, 5, 1), 4, 26, 74, 20 },
		LA = { 84 + 4 * s(p, 5, 1), 4, 26, 74, 20 },
		RL = { -16, 7, 14, 14 },
		LL = { 22, 7, 28, 4 },
	}
end
function List.Tester(p: number)
	local rounded = floor(p / 2.9)
	local remainder = p % 2.9
	if remainder > 2 and remainder < 2.42 then
		if rounded % 3 == 0 then
			return {
				W = { 0, 0, 0 },
				N = { 0, 0, 0 },
				RA = { 0, 90, 0, 0 },
				LA = { 0, 90, 0, 0 },
				RL = { 0, 0, 0 },
				LL = { 0, 0, 0 },
				glitch = true,
			}
		end
		if rounded % 3 == 1 then
			return {
				W = { -40, 60, 0 },
				N = { 30, floor(remainder * 30) * 47 % 360, 0 },
				RA = { 170, 20, 0, 0 },
				LA = { -50, 30, 0, 90 },
				RL = { 40, 0, 20 },
				LL = { -30, 0, 60 },
				glitch = true,
			}
		end
		return {
			root = { (floor(remainder * 24) % 2 * 2 - 1) * 0.6, 0, 0 },
			W = { 0, 0, 24 },
			N = { 0, 180, 0 },
			RA = { 90, 0, 0, 0 },
			LA = { 90, 0, 0, 0 },
			RL = { 0, 6, 0 },
			LL = { 0, 6, 0 },
			glitch = true,
		}
	end
	return {
		W = { -8, 4, 0 },
		N = { -10 + 2 * s(p, 1.8), 6, 6 },
		RA = { 34, 6, 20, 82 },
		LA = { 44, 0, 24, 96 },
		RL = { 0, 6, 4, 10 },
		LL = { 10, 8, 14, 12 },
	}
end
TitlePoses.Float.Developer = 0.3
function List.Developer(p)
	local product = math.sin(p * 23) * 5 * (0.5 + 0.5 * s(p, 1.7))
	local product2 = math.sin(p * 19 + 1) * 5 * (0.5 + 0.5 * s(p, 1.3))
	return {
		float = 0.3 + 0.06 * s(p, 3.6),
		W = { -6, 0, 0 },
		N = { 2, 16 * s(p, 5.4), 0 },
		RA = { 40, 8, 14, 60, product },
		LA = { 40, 8, 14, 60, product2 },
		RL = { 6, 3, 16 },
		LL = { -6, 3, 30 },
	}
end
function List.Champion(p)
	local result = win(p, 5.6, 0.2, 0.6, 3.4, 4)
	local v = result * max(0, s(p, 0.7)) * 10
	return {
		W = { 8 + 4 * result, -6 + 10 * result, 0 },
		N = { 8 + 10 * result, 10 * s(p, 6), 0 },
		RA = { -8, 38, 24, 74 },
		LA = { 30 + 140 * result - v, 6, 36 * (1 - result), 96 - 84 * result },
		RL = { -4, 11, 4, 16 },
		LL = { 8, 11, 12, 10 },
	}
end
TitlePoses.Float.Owner = 1.62
TitlePoses.Float.OwnerClassic = 0.9
TitlePoses.View = { Owner = 1.36 }
function List.OwnerClassic(p)
	local result = win(p, 6, 2.6, 3.3, 3.4, 4.2)
	return {
		float = 0.9 + 0.14 * s(p, 4.6),
		W = { 6, 0, 0 },
		N = { -8 + 10 * result, 0, 0 },
		RA = { 6, 34 + 4 * s(p, 4.6), 0, 34, 30 },
		LA = { 6 + 90 * result, 34 - 10 * result, 0, 34 + 30 * result, 30 },
		RL = { -6, 3, 14 },
		LL = { 14, 3, 46 },
	}
end
TitlePoses.Float.Admin = 0.5
function List.Admin(p)
	local ownerClassic = List.OwnerClassic(p)
	ownerClassic.float = 0.5 + 0.1 * s(p, 4.6)
	return ownerClassic
end
function List.Owner(p)
	local result = win(p, 6, 2.6, 3.3, 3.4, 4.2)
	return {
		float = 1.62 + 0.12 * s(p, 5.2), seat = true, W = { 10 - 6 * result + s(p, 5.2), -4, 0 },
		N = { -4 + 6 * result, 14 * s(p, 10.4) * (1 - result), 4 * (1 - result) }, RA = { 34, 24, 0, 48 },
		LA = { 34 + 76 * result, 24 + 6 * result, 0, 48 - 12 * result, 0 }, RL = { 88, 9, 84 }, LL = { 92, 7, 78 },
	}
end

local function arm(list, p): (CFrame, CFrame, CFrame)
	if not list then return CFrame.identity, CFrame.identity, CFrame.identity end
	return
		CFrame.Angles(rad(list[1] or 0), rad((list[3] or 0) * p), (rad((list[2] or 0) * p))),
		CFrame.Angles(rad(list[4] or 0), 0, 0),
		CFrame.Angles(rad(list[5] or 0), 0, (rad((list[6] or 0) * p)))
end

function TitlePoses.Joints(node, list)
	local result = {}
	if node.a and node.b then
		local result2, v = TitlePoses.Joints(node.a, list)
		local result3, v2 = TitlePoses.Joints(node.b, list)
		for k, joint in pairs(result2) do
			result[k] = joint:Lerp(result3[k], node.u)
		end
		result.Root = CFrame.new(0, node.hop or 0, 0) * result.Root
		return result, v + (v2 - v) * node.u + (node.hop or 0)
	end
	local w = node.W or {}
	local n = node.N or {}
	local root = node.root or {}
	result.Waist = CFrame.Angles(rad(w[1] or 0), rad(w[2] or 0), (rad(w[3] or 0)))
	result.Neck = CFrame.Angles(rad(n[1] or 0), rad(n[2] or 0), (rad(n[3] or 0)))
	result.RightShoulder, result.RightElbow, result.RightWrist = arm(node.RA, 1)
	result.LeftShoulder, result.LeftElbow, result.LeftWrist = arm(node.LA, -1)
	local item, item2 = list[1], list[2]
	local v = 0
	for _, degrees in ipairs({ { "Right", node.RL or {}, 1 }, { "Left", node.LL or {}, -1 } }) do
		local degree, degree2, degree3 = degrees[1], degrees[2], degrees[3]
		local degrees2, degrees3, degree4, degree5 = degree2[1] or 0, degree2[2] or 0, degree2[3] or 0, degree2[4] or 0
		result[degree .. "Hip"] = CFrame.Angles(rad(degrees2), rad(-degree5 * degree3), (rad(degrees3 * degree3)))
		result[degree .. "Knee"] = CFrame.Angles(rad(-degree4), 0, 0)
		local degrees4 = degrees2 - degree4
		result[degree .. "Ankle"] = if node.float
			then CFrame.Angles(math.rad(-24), 0, 0)
			else CFrame.Angles(
				rad(math.clamp(-degrees4, -50, 62)) + (if degree == "Left" and node.tap then rad(16 * node.tap) else 0),
				0,
				(rad(-degrees3 * degree3 * 0.8))
			)
		local cos = math.cos(rad(degrees3))
		local product = item * math.cos(rad(degrees2)) * cos
		v = max(v, product + item2 * math.cos(rad(degrees4)) * cos, product + 0.42)
	end
	local v2 = root[2] or 0
	local y = if node.float then v2 + node.float else v2 + (v - (item + item2))
	if node.seat and node.float then y -= item + item2 - max(item2, 0.8) end
	result.Root = CFrame.new(root[1] or 0, y, root[3] or 0)
		* CFrame.Angles(rad(root[4] or 0), rad(root[5] or 0), (rad(root[6] or 0)))
	return result, y
end
TitlePoses.JOINTS = {
	Root = "LowerTorso",
	Waist = "UpperTorso",
	Neck = "Head",
	RightShoulder = "RightUpperArm",
	RightElbow = "RightLowerArm",
	RightWrist = "RightHand",
	LeftShoulder = "LeftUpperArm",
	LeftElbow = "LeftLowerArm",
	LeftWrist = "LeftHand",
	RightHip = "RightUpperLeg",
	RightKnee = "RightLowerLeg",
	RightAnkle = "RightFoot",
	LeftHip = "LeftUpperLeg",
	LeftKnee = "LeftLowerLeg",
	LeftAnkle = "LeftFoot",
}

require(script.Parent:WaitForChild("TitleVip")).Poses(TitlePoses)
require(script.Parent:WaitForChild("TitleRealm2")).Poses(TitlePoses)
require(script.Parent:WaitForChild("TitleDevotion")).Poses(TitlePoses)
require(script.Parent:WaitForChild("TitleEggs")).Poses(TitlePoses)
return TitlePoses