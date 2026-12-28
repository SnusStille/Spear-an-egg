local TitleWalks = {}
local sin, cos, max, min = math.sin, math.cos, math.max, math.min
local function s(p, p2, value: number?): number
	return (sin(p * 2 * math.pi / p2 + (value or 0)))
end
local function lerp(a, b, t)
	return a + (b - a) * t
end
local function float(key: string, p: number, fn, titleWalk)
	titleWalk = titleWalk or {}
	titleWalk.f = p
	titleWalk.fn = fn
	TitleWalks[key] = titleWalk
end

local function steps(key: string, stride: number, p: number, p2: number, callback, titleWalk)
	titleWalk = titleWalk or {}
	titleWalk.ground = true
	titleWalk.stride = stride
	function titleWalk.fn(p3, p4: number, p5, angle)
		local result = callback(p3, p4, p5, angle)
		local clamped = min(p4, 1.25)
		local sin2 = sin(angle)
		local cos2 = cos(angle)
		local hip, out = result.hip or 0, result.out or 4
		result.RL = { hip + p * clamped * sin2, out, p2 * clamped * max(0, cos2) + 8, 4 }
		result.LL = { hip - p * clamped * sin2, out, p2 * clamped * max(0, -cos2) + 8, 4 }
		return result
	end
	TitleWalks[key] = titleWalk
end

TitleWalks.VIP = {
	f = 1.15,
	board = true,
	fn = function(p, p2, p3)
		local result = s(p, 1.7)
		return {
			bank = 16 * p3, root = { 0, 1.15 + 0.07 * s(p, 2.3), 0, 0, -68 - 10 * p3, 0 },
			W = { -9 - 5 * p2, 16 + 14 * p3, 0 }, N = { 6, 46 + 6 * p3, 0 },
			RA = { -8 + 8 * result, 62 + 8 * result, 0, 26, 10 }, LA = { 26 + 6 * result, 58 - 8 * result, 0, 34, 8 },
			RL = { 16, 21, 40 + 6 * p2, 6 }, LL = { 16, 21, 40 + 6 * p2, 6 },
		}
	end,
}
TitleWalks.VIPStand, TitleWalks.VIPShow = TitleWalks.VIP, TitleWalks.VIP

float("Overlord", 1.05, function(p, p2, p3)
	local result = s(p, 3.4)
	return {
		float = 1.05 + 0.1 * result, bank = 9 * p3, root = { 0, 0, 0, -9 * p2, 0, 0 }, W = { 5 - 3 * p2, 5 * p3, 0 },
		N = { 4 + 5 * p2, 12 * p3, 0 }, RA = { -10 - 14 * p2, 28 + 3 * result, 0, 26, 26 },
		LA = { -10 - 14 * p2, 28 + 3 * result, 0, 26, 26 },
		RL = { -5 - 9 * p2, 4, 12 + 10 * p2 }, LL = { 13 - 12 * p2, 4, 44 },
	}
end)
float("BlackSun", 0.95, function(p, p2, p3)
	local result = s(p, 3.8)
	return {
		float = 0.95 + 0.08 * result, bank = 8 * p3, root = { 0, 0, 0, -7 * p2, 0, 0 },
		W = { 6 - 2 * p2, -6 + 5 * p3, 0 }, N = { 4 + 3 * p2, 6 + 10 * p3, 0 }, RA = { -14 - 8 * p2, 24, 0, 28, 22 },
		LA = { 58 + 5 * result, 20, 8, 72, 44 },
		RL = { -4 - 10 * p2, 3, 14 }, LL = { 10 - 10 * p2, 3, 34 },
	}
end)
float("Eternal", 1.25, function(p, p2, p3)
	local result = s(p, 3)
	return {
		float = 1.25 + 0.12 * result, bank = 18 * p3, root = { 0, 0, 0, -27 * p2, 0, 0 }, W = { 4, 5 * p3, 0 },
		N = { 4 + 22 * p2, 10 * p3, 0 }, RA = { -16 - 22 * p2, 36 + 4 * result, 0, 14, 14 },
		LA = { -16 - 22 * p2, 36 + 4 * result, 0, 14, 14 },
		RL = { -8, 3, 14 }, LL = { 26 - 24 * p2, 3, 62 - 20 * p2 },
	}
end)
float("Godlike", 1.5, function(p, p2, p3)
	return {
		float = 1.5 + 0.12 * s(p, 4),
		bank = 12 * p3,
		root = { 0, 0, 0, -8 * p2, 0, 0 },
		W = { 4, 4 * p3, 0 },
		N = { 2 + 6 * p2, 8 * p3, 0 },
		RA = { 32, 26, -10, 34, 24 },
		LA = { 32, 26, -10, 34, 24 },
		RL = { 76, 48, 112 },
		LL = { 76, 48, 112 },
	}
end)
float("Limitless", 1.35, function(p, p2, p3)
	local result = s(p, 2.2)
	local t = min(p2, 1.2)
	return {
		float = 1.35 + 0.1 * result, bank = 26 * p3, root = { 0, t * 0.25, 0, t * -56, 0, 0 }, W = { t * 6, 0, 0 },
		N = { t * 34, 10 * p3, 0 }, RA = { -12 - t * 8, 18 + 3 * result, 0, 10, 10 },
		LA = { lerp(10, 158, t), 12, 0, 12, -10 },
		RL = { -6, 3, 10 + 4 * result }, LL = { -2, 3, 22 - 4 * result },
	}
end)
float("Celestial", 0.55, function(p, p2, p3, p4)
	local sin2 = sin(p4 * 0.42)
	local clamped = max(0, sin2)
	local clamped2 = max(0, -sin2)
	return {
		float = 0.55 + 0.05 * s(p, 2.6), bank = 10 * p3 + sin2 * 7 * p2,
		root = { sin2 * 0.14 * p2, 0, 0, -10 * p2, 0, 0 }, W = { 6, sin2 * -10 * p2, 0 },
		N = { 8, sin2 * 8 * p2 + 8 * p3, 0 }, RA = { 20 - sin2 * 44 * p2, 52, 0, 18, 24 },
		LA = { 20 + sin2 * 44 * p2, 52, 0, 18, 24 },
		RL = { 12 - clamped * 46 * p2, clamped * 12 + 4, clamped * 14 + 22 },
		LL = { 12 - clamped2 * 46 * p2, clamped2 * 12 + 4, clamped2 * 14 + 22 },
	}
end)
float("TheChosen", 1.2, function(p, p2, p3)
	local result = s(p, 4)
	return {
		float = 1.2 + 0.12 * result,
		bank = 8 * p3,
		root = { 0, 0, 0, 5 - 10 * p2, 0, 0 },
		W = { 10, 0, 0 },
		N = { 16, 8 * p3, 0 },
		RA = { 8 - 10 * p2, 58 + 4 * result, -30, 20, 30 },
		LA = { 8 - 10 * p2, 58 + 4 * result, -30, 20, 30 },
		RL = { -8 - 6 * p2, 1, 12 },
		LL = { 8 - 8 * p2, 1, 40 },
	}
end)
float("Blessed", 0.85, function(p, p2, p3)
	return {
		float = 0.85 + 0.1 * s(p, 3.6),
		bank = 10 * p3,
		root = { 0, 0, 0, -12 * p2, 0, 0 },
		W = { -2, 0, 0 },
		N = { -12 + 12 * p2, 8 * p3, 0 },
		RA = { 52, -8, 34, 102 },
		LA = { 52, -8, 34, 102 },
		RL = { -6 - 6 * p2, 2, 26 },
		LL = { -14, 2, 48 },
	}
end)
float("VoidSovereign", 0.95, function(p, p2, p3)
	return {
		float = 0.95 + 0.1 * s(p, 4.4),
		bank = 9 * p3,
		root = { 0, 0, 0, 9 * p2, 0, 0 },
		W = { 4, 0, 5 },
		N = { -10 - 4 * p2, 8 * p3, -8 },
		RA = { 26 - 6 * p2, 30, 0, 56, -6 },
		LA = { 44, 16, 14, 118, 10 },
		RL = { 34, 8, 44 },
		LL = { 52, -4, 62 },
	}
end)
float("BlackDahlia", 0.5, function(p, p2, p3)
	return {
		float = 0.5 + 0.1 * s(p, 2.7),
		bank = 10 * p3 + 5 * s(p, 3.1),
		root = { 0, 0, 0, 7 * p2, 0, 0 },
		W = { -6, 6 * s(p, 3.7), 6 * s(p, 3.1) },
		N = { -14, 0, 18 + 8 * s(p, 3.7) },
		RA = { 14 * p2, 16, 0, 16, 28 },
		LA = { -10 + 18 * p2, 20, 0, 22, 28 },
		RL = { 10 * p2, 2, 14 },
		LL = { 2, 2, 28 },
	}
end)
float("Worldeater", 1.25, function(p, p2, p3)
	local result = s(p, 2.8)
	return {
		float = 1.25 + 0.12 * result,
		bank = 16 * p3,
		root = { 0, 0, 0, -34 * p2, 0, 0 },
		W = { -6, 0, 0 },
		N = { 26 * p2, 10 * p3, 0 },
		RA = { 28 + 10 * result, 30, 10, 60, 24 },
		LA = { 28 - 10 * result, 30, 10, 60, 24 },
		RL = { -4, 6, 30 + 6 * result },
		LL = { 4, 6, 48 - 6 * result },
	}
end)
float("EclipseLord", 0.9, function(p, p2, p3)
	return {
		float = 0.9 + 0.08 * s(p, 3.4),
		bank = 9 * p3,
		root = { 0, 0, 0, -8 * p2, 0, 0 },
		W = { 5, 6, 0 },
		N = { 4 + 3 * p2, -4 + 10 * p3, 0 },
		RA = { -20, 14, 40, 66 },
		LA = { -20, 14, 40, 66 },
		RL = { -8 * p2, 3, 12 },
		LL = { 8 - 8 * p2, 3, 34 },
	}
end)
float("Owner", 0.95, function(p, p2, p3)
	local result = s(p, 3.8)
	return {
		float = 0.95 + 0.09 * result,
		bank = 8 * p3,
		root = { 0, 0, 0, -6 * p2, 0, 0 },
		W = { 7, 5 * p3, 0 },
		N = { 2 + 3 * p2, 12 * p3, 0 },
		RA = { -26, 8, 46, 74 },
		LA = { -8 - 8 * p2, 24 + 3 * result, 0, 26, 26 },
		RL = { -5 - 6 * p2, 3, 12 },
		LL = { 10 - 9 * p2, 3, 38 },
	}
end)
TitleWalks.OwnerClassic, TitleWalks.Admin = TitleWalks.Owner, TitleWalks.Owner
TitleWalks.Developer = {
	f = 0.35,
	fn = function(p: number, _, p2)
		local v = if p % 3.1 > 2.9 then 1 else 0
		return {
			float = 0.35,
			bank = 14 * p2,
			root = { v * 0.2, 0, 0, 0, 0, 0 },
			W = { 0, v * 40, 0 },
			N = { 0, 0, 0 },
			RA = { 0, 90, 0, 0 },
			LA = { 0, 90, 0, 0 },
			RL = { 0, 3, 0 },
			LL = { 0, 3, 0 },
			glitch = v == 1 or nil,
		}
	end,
}

steps("Stormcaller", 3.1, 52, 84, function(p, p2, p3, angle)
	return {
		hip = 16,
		bank = 16 * p3,
		root = { 0, 0, 0, -16 * p2, 0, 0 },
		W = { -24 * p2, sin(angle) * 5, 0 },
		N = { 26 * p2, 8 * p3, 0 },
		RA = { -58 * p2, 16 + 4 * s(p, 0.31), 0, 6, 12 },
		LA = { -58 * p2, 16 - 4 * s(p, 0.31), 0, 6, 12 },
	}
end)
steps("Unstoppable", 3.2, 44, 78, function(_, p, p2, angle)
	return {
		hip = 14,
		bank = 12 * p2,
		root = { 0, 0, 0, -14 * p, 0, 0 },
		W = { -18 * p, -24 * p + sin(angle) * 6, 0 },
		N = { 14 * p, 22 * p, 0 },
		RA = { 34 - 40 * p * sin(angle), 22, 0, 84 },
		LA = { 62, 20, 46, 112 },
	}
end)
steps("Titanborn", 4.2, 34, 62, function(_, p, p2, angle)
	return {
		hip = 10,
		out = 14,
		bank = 6 * p2,
		root = { cos(angle) * 0.12, 0, 0, -6 * p, 0, 0 },
		W = { -8, sin(angle) * 10 * p, cos(angle) * 5 * p },
		N = { 10, sin(angle) * -6 * p, 0 },
		RA = { 18 - 30 * p * sin(angle), 34, 8, 46 },
		LA = { 18 + 30 * p * sin(angle), 34, 8, 46 },
	}
end, { quake = true })
steps("Champion", 2.7, 34, 66, function(p, p2, p3, angle)
	local v = 0.5 + 0.5 * s(p, 5.2)
	return {
		hip = 8,
		bank = 8 * p3,
		W = { 8, sin(angle) * 8 * p2, 0 },
		N = { 6, 34 * s(p, 5.2), 0 },
		RA = { lerp(-6 - 30 * p2 * sin(angle), 160, v * v), 14, 0, lerp(40, 18, v * v) },
		LA = { lerp(160, -6 + 30 * p2 * sin(angle), min(1, v * 1.6)), 14, 0, lerp(18, 40, min(1, v * 1.6)) },
	}
end)
require(script.Parent:WaitForChild("TitleDevotion")).Walks(TitleWalks)
return TitleWalks