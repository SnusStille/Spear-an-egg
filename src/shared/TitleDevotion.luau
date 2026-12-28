local TitleDevotion = {}
local newVector3, newVector2, newCFrame, Angles = Vector3.new, Vector2.new, CFrame.new, CFrame.Angles
local sin, cos = math.sin, math.cos
local max, min, abs = math.max, math.min, math.abs
local white = Color3.new(1, 1, 1)
local _ = Color3.new()
local function C(red, green, blue): Color3
	return Color3.fromRGB(red, green, blue)
end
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
local function lerp(a, b, t)
	return a + (b - a) * t
end
local function mixA(list, list2, t)
	local result = {}
	for i = 1, 6 do
		result[i] = lerp(list[i] or 0, list2[i] or 0, t)
	end

	return result
end

local function rise(p)
	return win(p, 7.6, 1.7, 2.7, 6.2, 7.3)
end

local function beat(x): number
	local remainder = x % 1.3
	return max(0, 1 - remainder / 0.2) + max(0, 1 - abs(remainder - 0.3) / 0.16) * 0.7
end

local function align(p)
	return win(p, 7, 3.3, 4.2, 4.5, 5.6)
end

local function salute(p)
	return win(p, 7.4, 3, 3.7, 4.6, 5.6)
end

local function shine(p)
	return win(p, 5.2, 2.4, 2.9, 3.6, 4.4)
end

local function hurt(p)
	return win(p, 5.6, 0.6, 2.4, 2.9, 3)
end
local function free(p)
	return win(p, 5.6, 2.95, 3.1, 3.9, 4.9)
end

local function gather(p)
	return win(p, 7, 2.6, 3.9, 4.1, 4.22)
end
local function burstOut(p)
	return win(p, 7, 4.1, 4.26, 5.2, 6.4)
end

local function clk(p)
	return if p.src.preview and p.src.now then p.src.now else p.pt
end
local list = { C(150, 255, 70), C(150, 214, 255), C(255, 128, 48), C(70, 255, 160), C(170, 110, 255) }
local list2 = { C(255, 206, 60), C(206, 236, 255), C(170, 96, 255), C(255, 90, 150), C(110, 200, 255) }

function TitleDevotion.Poses(self)
	local list, float = self.List, self.Float
	function list.Kindled(p)
		local result = s(p, 3)
		return {
			W = { -5 + result, 4, 0 },
			N = { -17 + 1.6 * result, 3 * s(p, 7), 3 },
			RA = { 20 + result, -2, 34, 84, 14 },
			LA = { 20 + result, -2, 34, 84, 14 },
			RL = { -3, 6, 4, 12 },
			LL = { 11, 6, 15, 6 },
		}
	end
	float.Windborne = 0.5
	function list.Windborne(p)
		local result = s(p, 4.2)
		return {
			float = 0.5 + 0.12 * s(p, 3.1),
			root = { 0, 0, 0, 0, 0, 3 * result },
			W = { 7, 8 * result, -3 * result },
			N = { 10, 6 * s(p, 6.3), 0 },
			RA = { 6 + 8 * result, 48 + 6 * s(p, 3.1), -20, 18, 26 },
			LA = { 6 - 8 * result, 48 - 6 * s(p, 3.1), -20, 18, 26 },
			RL = { -8, 3, 18 + 6 * result },
			LL = { 14, 3, 44 - 8 * result },
		}
	end
	function list.Stoneheart(p)
		local beat2 = beat(p)
		return {
			W = { 4 + 2.4 * beat2, 4, 0 },
			N = { -5 - 2 * beat2, -6 + 4 * s(p, 7.8), 0 },
			RA = { 46, -16, 54, 106 },
			LA = { -6, 15, 0, 20 },
			RL = { 0, 12, 4, 16 },
			LL = { 0, 12, 4, 16 },
		}
	end
	float.Moonsworn, self.View.Moonsworn = 1.05, 1.5
	function list.Moonsworn(p)
		local result = win(p, 9, 4.8, 5.6, 7, 8)
		return {
			float = 1.05 + 0.12 * s(p, 5),
			seat = true,
			root = { 0, 0, 0, 0, 0, 2 * s(p, 5) },
			W = { 9 + s(p, 5), -8, -5 },
			N = { 4 + 12 * result, 16 - 20 * result, -8 },
			RA = { 24, 18, 0, 48 },
			LA = { -22, 26, 0, 26, 40 },
			RL = { 84, 4, 78 + 6 * s(p, 2.6) },
			LL = { 96, -8, 60 - 8 * s(p, 2.6) },
		}
	end
	float.Ashborn, self.View.Ashborn = 0.6, 1.2
	function list.Ashborn(p)
		local t = rise(p)
		local result = s(p, 2.4)
		return {
			float = if t > 0.02 then 1.15 * t + 0.08 * s(p, 3) * t else nil, root = { 0, 0, 0, 0, 0, 0 }, W = mixA({
				-30 + result,
				6,
				0,
			}, { 12, 0, 0 }, t),
			N = mixA({ -14, 0, 0 }, { 16, 0, 0 }, t), RA = mixA(
				{ 50, 6, 0, 26, -10 },
				{ 6, 66 + 6 * result, -20, 16, 24 },
				t
			),
			LA = mixA({ 30, 6, 30, 70 }, { 6, 66 + 6 * result, -20, 16, 24 }, t),
			RL = mixA({ 0, 8, 100 }, { -8, 3, 12 }, t), LL = mixA({ 84, 10, 88 }, { 14, 3, 40 }, t),
		}
	end
	self.View.Dragonsoul = 1.35
	function list.Dragonsoul(p)
		local angle = p * 0.9
		return {
			W = { 5, cos(angle) * 9, 0 },
			N = { 8 + 5 * s(p, 3.5), cos(angle) * 24, 0 },
			RA = { -8, 34, 24, 72 },
			LA = { sin(angle) * 16 + 84, cos(angle) * 20 + 30, 0, 22, 30 },
			RL = { -4, 10, 4, 16 },
			LL = { 10, 9, 14, 8 },
		}
	end
	float.Starforged, self.View.Starforged = 1.5, 1.45
	function list.Starforged(p)
		local t = align(p)
		local result = s(p, 5.2)
		return {
			float = 1.5 + 0.14 * s(p, 4.4) + 0.25 * t,
			W = { 6 + 6 * t, 0, 0 },
			N = { 4 + 14 * t, 8 * s(p, 7) * (1 - t), 0 },
			RA = mixA({ 34 + 6 * result, 38, 0, 40, 40 }, { 20, 84, -30, 10, 30 }, t),
			LA = mixA({ 34 - 6 * result, 38, 0, 40, 40 }, { 20, 84, -30, 10, 30 }, t),
			RL = { -6, 2, 14 },
			LL = { 22 - 10 * t, 2, 56 - 20 * t },
		}
	end
	float.LivingLegend, self.View.LivingLegend = 1.7, 1.75
	self.Up = self.Up or {}
	self.Up.LivingLegend = 0.5
	function list.LivingLegend(p)
		local t = salute(p)
		return {
			float = 1.7 + 0.14 * s(p, 5),
			W = { 8 + 3 * t, -4 * t, 0 },
			N = { 4 + 9 * t, 8 * s(p, 8) * (1 - t), 0 },
			RA = mixA({ 6, 30, 0, 30, 28 }, { 24, 60, -20, 16, 24 }, t),
			LA = mixA({ 6, 30, 0, 30, 28 }, { 166, 14, 0, 10, 0 }, t),
			RL = { -6, 3, 12 },
			LL = { 15, 3, 46 },
		}
	end
	float.Prismatic, self.View.Prismatic = 0.7, 1.3
	function list.Prismatic(p)
		local shine2 = shine(p)
		return {
			float = 0.7 + 0.1 * s(p, 3.8),
			W = { 5 + 5 * shine2, 8, 0 },
			N = { 6 + 14 * shine2, 14, 4 },
			RA = { -18, 12, 40, 64 },
			LA = { 66 + 30 * shine2, 16, 6, 74 - 34 * shine2, 52 },
			RL = { -8, 2, 14 },
			LL = { 14, 2, 42 },
		}
	end
	self.View.Riftwrought = 1.2
	function list.Riftwrought(p)
		local t = hurt(p)
		local t2 = free(p)
		local product = sin(p * 51) * 2.2 * t
		return {
			root = { 0, 0, 0 },
			W = { -10 - 12 * t + 24 * t2, 6 * (1 - t2), 5 * t + product * 0.5 },
			N = { -6 - 10 * t + 26 * t2, -8 * t, 8 * t },
			RA = mixA({ 20, 16, 20, 50 }, { 60 + product, -22, 50, 104 }, t),
			LA = mixA(mixA({ 26, 26, 0, 40, 30 }, { 36 + product, 16, 10, 58, 40 }, t), { 34, 84, -20, 14, 30 }, t2),
			RL = { 6, 12, 20 + 14 * t - 10 * t2, 14 },
			LL = { 6, 12, 20 + 14 * t - 10 * t2, 14 },
		}
	end
	float.Primordial, self.View.Primordial = 1.7, 1.75
	self.Up.Primordial = 0.4
	function list.Primordial(p)
		local t = gather(p)
		local t2 = burstOut(p)
		local result = s(p, 4.2)
		local result2 = mixA({ 14, 46 + 4 * result, -20, 24, 30 }, { 56, -14, 50, 108, 0 }, t)
		return {
			float = 1.7 + 0.16 * s(p, 5) - 0.2 * t + 0.35 * t2,
			W = { 8 - 18 * t + 8 * t2, 0, 0 },
			N = { 10 - 26 * t + 16 * t2, 0, 0 },
			RA = mixA(result2, { 10, 96, -30, 6, 20 }, t2),
			LA = mixA(result2, { 10, 96, -30, 6, 20 }, t2),
			RL = { -8 + 30 * t, 2, 14 + 44 * t },
			LL = { 14 + 22 * t, 2, 40 + 26 * t },
		}
	end
end
function TitleDevotion.Stances(self, p, callback)
	local function up(value: number?)
		return { value or 0.72, -0.3, -0.85, 0.1, 1, 0.02, lead = 3.6, up = true }
	end
	local function back()
		return { 0.34, -1.4, 0.42, -0.36, 0.86, 0.32, lead = 3.7, pole = { 0.7, -0.2, 0.7 } }
	end
	local function plant(value: number?, value2: number?, value3: number?)
		return { value or 1.75, value2 or 3, value3 or -0.5, 0.05, 1, 0.05, floor = true }
	end
	function self.Kindled(_, p)
		p.LA = { 26, 4, 20, 88, 34 }
		return plant(nil, nil, -0.45)
	end
	function self.Windborne()
		return back()
	end
	function self.Stoneheart(_, p)
		p.LA = { 46, -16, 54, 106 }
		return plant(1.8, 3.1)
	end
	function self.Moonsworn()
		return { 1.5, -0.86, -1.05, 0.03, 1, 0.02, lead = 3.7, up = true, pole = { 0.9, -0.6, 0.3 } }
	end
	function self.Ashborn(p2)
		local result = rise(p2)
		return p.mix({ 0.62, 0.35, -0.95, 0.05, 1, -0.05, lead = 3.3, up = true }, {
			0.95,
			0,
			-0.5,
			0.5,
			0.84,
			-0.1,
			lead = 3.4,
			up = true,
		}, result)
	end
	function self.Dragonsoul()
		return plant(1.8, 3.1)
	end
	function self.Starforged(_)
		return up(0.9)
	end
	function self.LivingLegend(_)
		return up(1)
	end
	function self.Prismatic()
		return back()
	end
	function self.Riftwrought(_)
		return { 0.5, -1.3, -0.3, 0.28, -0.5, -0.8, lead = 3 }
	end
	function self.Primordial(_)
		return up(1.1)
	end
	local v = { RL = { -10, 4, 26 }, LL = { 20, 4, 58 } }
	local la = { 24, 72, -20, 18, 20 }
	local la2 = { 74, 30, 0, 22, 62 }
	local la3 = { 44, 40, 0, 58, 24 }
	local _ = { -8, 38, 24, 74 }
	callback({ "Kindled" }, { W = { 1, 0, 0 }, LA = la2, e = "rise", k = 1 })
	callback({ "Windborne" }, { f = 0.4, W = { 4, 0, 0 }, LA = la, RL = v.RL, LL = v.LL, e = "spin", k = 2 })
	callback({ "Stoneheart" }, { W = { -4, 0, 0 }, LA = la3, y = -0.15, e = "stomp", k = 1 })
	callback({ "Moonsworn", "Prismatic" }, {
		f = 0.6,
		W = { 5, 0, 0 },
		N = { 6, 0, 0 },
		LA = la,
		RL = v.RL,
		LL = v.LL,
		e = "drop",
		k = 2,
	})
	callback({ "Ashborn" }, {
		f = 0.6,
		W = { 4, 0, 0 },
		N = { 6, 0, 0 },
		LA = { 10, 66, -20, 16, 24 },
		RL = v.RL,
		LL = v.LL,
		e = "hop",
		k = 2,
	})
	callback({ "Dragonsoul" }, { W = { -3, 0, 0 }, LA = la2, e = "stomp", k = 2 })
	callback({ "Riftwrought" }, { W = { -8, 0, 0 }, N = { 6, 0, 0 }, LA = la3, y = -0.2, e = "stomp", k = 1 })
	callback({ "Starforged", "LivingLegend", "Primordial" }, {
		f = 0.8,
		W = { 6, 0, 0 },
		N = { 5, 0, 0 },
		LA = la,
		RL = v.RL,
		LL = v.LL,
		e = "drop",
		k = 3,
	})
end

function TitleDevotion.Walks(self)
	self.Windborne = {
		f = 0.7,
		fn = function(p, p2, p3)
			local result = s(p, 2.4)
			return {
				float = 0.7 + 0.12 * result,
				bank = 20 * p3,
				root = { 0, 0, 0, -20 * p2, 0, 0 },
				W = { 4, 0, 0 },
				N = { 16 * p2, 8 * p3, 0 },
				RA = { -14 * p2, 58 + 6 * result, -10, 14, 20 },
				LA = { -14 * p2, 58 - 6 * result, -10, 14, 20 },
				RL = { -8, 3, 16 },
				LL = { 8 - 12 * p2, 3, 40 },
			}
		end,
	}
	self.Moonsworn = {
		f = 0.95,
		fn = function(p, p2, p3)
			return {
				float = 0.95 + 0.1 * s(p, 4),
				bank = 9 * p3,
				root = { 0, 0, 0, -8 * p2, 0, 0 },
				W = { 6, 0, 0 },
				N = { 4 + 4 * p2, 8 * p3, 0 },
				RA = { -8 - 8 * p2, 26, 0, 24, 26 },
				LA = { -8 - 8 * p2, 26, 0, 24, 26 },
				RL = { -6 - 6 * p2, 3, 12 },
				LL = { 12 - 10 * p2, 3, 42 },
			}
		end,
	}
	self.Ashborn = {
		f = 1.3,
		fn = function(p, p2, p3)
			local result = s(p, 1.5)
			return {
				float = 1.3 + 0.16 * result,
				bank = 22 * p3,
				root = { 0, 0.1, 0, -36 * p2, 0, 0 },
				W = { 4, 0, 0 },
				N = { 30 * p2, 8 * p3, 0 },
				RA = { -10 - 16 * p2, 46 + 8 * result, 0, 12, 16 },
				LA = { -10 - 16 * p2, 46 + 8 * result, 0, 12, 16 },
				RL = { -8, 4, 12 },
				LL = { 2, 4, 28 },
			}
		end,
	}
	self.Dragonsoul = {
		f = 1.95,
		fn = function(p, p2, p3)
			local result = s(p, 1.9)
			return {
				bank = 14 * p3,
				root = { 0, 1.95 + 0.1 * result, 0, 0, 0, 0 },
				W = { -14 - 8 * p2, 10, 0 },
				N = { 16 + 6 * p2, -6 + 8 * p3, 0 },
				RA = { -20, 54 + 6 * result, 0, 26 },
				LA = { 58, 22 - 5 * result, 0, 34, 10 },
				RL = { -14, 12, 38, 24 },
				LL = { 50, 8, 62, 0 },
			}
		end,
	}
	self.Starforged = {
		ground = true,
		stride = 3,
		f = 1,
		fn = function(_, p, p2, angle)
			local clamped = min(p, 1.2)
			local sin2 = sin(angle)
			local cos2 = cos(angle)
			return {
				bank = 6 * p2,
				root = { 0, 1, 0, -3 * p, 0, 0 },
				W = { 5, sin2 * 5 * clamped, 0 },
				N = { 4, sin2 * -4 * clamped + 8 * p2, 0 },
				RA = { -4 - clamped * 16 * sin2, 24, 0, 24, 14 },
				LA = { clamped * 16 * sin2 + -4, 24, 0, 24, 14 },
				RL = { clamped * 30 * sin2 + 6, 3, clamped * 44 * max(0, cos2) + 6, 2 },
				LL = { 6 - clamped * 30 * sin2, 3, clamped * 44 * max(0, -cos2) + 6, 2 },
			}
		end,
		step = true,
		high = true,
	}
	self.LivingLegend = {
		f = 1.35,
		fn = function(p, p2, p3)
			local result = s(p, 3)
			return {
				float = 1.35 + 0.12 * result,
				bank = 13 * p3,
				root = { 0, 0, 0, -15 * p2, 0, 0 },
				W = { 7, 0, 0 },
				N = { 4 + 10 * p2, 9 * p3, 0 },
				RA = { -12 - 10 * p2, 34 + 3 * result, 0, 20, 22 },
				LA = { -12 - 10 * p2, 34 + 3 * result, 0, 20, 22 },
				RL = { -7 - 6 * p2, 3, 12 },
				LL = { 14 - 14 * p2, 3, 42 },
			}
		end,
	}
	self.Prismatic = {
		f = 0.8,
		fn = function(p, p2, p3)
			return {
				float = 0.8 + 0.1 * s(p, 3),
				bank = 12 * p3,
				root = { 0, 0, 0, -10 * p2, 0, 0 },
				W = { 5, 6, 0 },
				N = { 6 + 4 * p2, 4 + 8 * p3, 0 },
				RA = { -22, 12, 40, 64 },
				LA = { 62, 18, 6, 70, 52 },
				RL = { -8 - 4 * p2, 2, 14 },
				LL = { 12 - 8 * p2, 2, 40 },
			}
		end,
	}
	self.Primordial = {
		f = 1.4,
		fn = function(p, p2, p3)
			local result = s(p, 3.4)
			return {
				float = 1.4 + 0.14 * result,
				bank = 12 * p3,
				root = { 0, 0, 0, -13 * p2, 0, 0 },
				W = { 8, 0, 0 },
				N = { 6 + 8 * p2, 8 * p3, 0 },
				RA = { 2 - 10 * p2, 56 + 4 * result, -20, 18, 26 },
				LA = { 2 - 10 * p2, 56 + 4 * result, -20, 18, 26 },
				RL = { -8 - 4 * p2, 2, 12 },
				LL = { 12 - 12 * p2, 2, 38 },
			}
		end,
	}
end

function TitleDevotion.Looks(_, callback, data)
	local k = data.K
	local t = data.K.T
	local face = data.FACE
	local neon, smoothPlastic = Enum.Material.Neon, Enum.Material.SmoothPlastic
	local function torso(p)
		return p.src.cf("UpperTorso").Position
	end
	local function mid(p, value: number?)
		return p.feetCF.Position + newVector3(0, (value or 2.7) + p.lift * 0.6, 0)
	end
	local function ww(p)
		return sm(p.ww or 0)
	end

	local function chestRing(object, p, c, p2, p3)
		object:flat(p, { tex = t.ring, size = 1, c = c, b = 2.6 }, function(p, spin)
			local ratio = spin % p2 / p2
			return {
				cf = p.src.cf("UpperTorso") * newCFrame(0, 0.1, -0.75) * face,
				size = 0.8 + p3 * k.outc(ratio),
				spin = spin,
				a = 0.8 * (1 - ratio) ^ 1.5,
			}
		end)
	end

	callback("Kindled", C(255, 150, 54), C(255, 232, 170), { "flame", 0.16 }, function(object)
		local ball = object:ball(0.34, C(255, 176, 70), neon, Vector3.new(0.9, 1.25, 0.9))
		local host = k.Host(object.folder, newCFrame(0, -500, 0), Vector3.new(0.2, 0.1, 0.2))
		local emitter = k.Emit(host, "fire", {
			c = C(255, 116, 24),
			l = C(255, 214, 110),
			s = 0.23,
			shape = "Box",
			spread = newVector2(8, 8),
			sp = 0.34,
		})
		local emitter2 = k.Emit(host, "spark", {
			c = object.c,
			l = object.l,
			s = 0.32,
			spread = newVector2(24, 24),
			sp = 0.14,
			life = 1.6,
			set = { Acceleration = Vector3.new(0, 2, 0) },
		})
		object:tick(function(object, p)
			local result = object:W("idle")
			local result2 = object.src.cf("LeftHand")
			local position = result2.Position
			local position2 = object.src.cf("RightHand").Position
			local remaining = 1 - math.clamp(((position - position2).Magnitude - 1.1) / 1.2, 0, 1)
			local position3 = position:Lerp(position2, remaining * 0.5) + Vector3.new(0, 0.34, 0)
			object:alpha({ ball }, result)
			if result > 0.01 then
				ball.CFrame = newCFrame(position3 + newVector3(0, sin(p * 7) * 0.03, 0))
				ball.Color = C(255, 150, 50):Lerp(C(255, 224, 140), sin(p * 9) * 0.5 + 0.5)
			end
			host.CFrame = newCFrame(position3)
			emitter.Rate, emitter2.Rate = 24 * result * k.Q(), 7 * result * k.Q()
		end)
		object:layer("base", "body", "mote", 3, { s = 0.6, shape = "Box", sp = 0.4 })
		object:light("idle", "chest", object.c, 0.8, 8)
		data.floorGlow(object, "idle", 3.6, object.c, 0.34)
	end, { trail = { "spark", 0.4 } })

	callback("Windborne", C(110, 236, 196), C(226, 255, 244), { "feather", 0.4 }, function(object)
		for i = 0, 2 do
			object:flat(
				"idle",
				{ tex = t.swirl, size = i * 0.5 + 4.6, c = if i == 1 then object.l else object.c, b = 1.5 },
				function(p, p2)
					return {
						cf = newCFrame(mid(p, i * 1.7 + 0.7))
							* Angles(sin(p2 * 0.7 + i * 2) * 0.28, 0, cos(p2 * 0.6 + i * 2) * 0.28),
						spin = p2 * (1.5 - i * 0.35),
						a = 0.42,
					}
				end
			)
		end
		object:layer("idle", "floorw", "streak", 12, {
			s = 0.32,
			shape = "Box",
			dir = Enum.NormalId.Top,
			spread = newVector2(8, 8),
			sp = 0.16,
			life = 2.2,
		})
		object:layer("aura", "round", "feather", 4, { s = 0.5, shape = "Box", sp = 1.2, life = 0.7 })
		data.floorGlow(object, "idle", 4.4, object.c, 0.3)
	end, { trail = { "feather", 0.45 } })

	callback("Stoneheart", C(255, 168, 66), C(255, 232, 180), { "rock", 0.36 }, function(object)
		local ball = object:ball(0.62, C(255, 170, 60), neon, Vector3.new(1, 1.1, 0.6))
		object:tick(function(object, _)
			local result = object:W("idle")
			object:alpha({ ball }, 0.94 * result)
			if result < 0.01 then return end
			local value = beat(clk(object))
			ball.CFrame = object.src.cf("UpperTorso") * newCFrame(0.26, 0.22, -0.46) * Angles(0, 0, 0.5)
			ball.Color = C(214, 96, 24):Lerp(C(255, 226, 150), math.clamp(value, 0, 1))
		end)
		object:stones(9, 2.7, 2.7, 0.5, {
			spin = 0.34,
			c = C(150, 112, 78),
			u = function(_, p, p2): number
				return math.clamp(beat(p - p2 * 0.02), 0, 1) * 0.18 + 0.82
			end,
		})
		data.cracks(object, "idle", 5, object.c, function(p)
			return math.clamp(beat(p), 0, 1) * 0.6 + 0.3
		end)
		chestRing(object, "idle", object.c, 1.3, 2.6)
		object:light("idle", "chest", object.c, 0.9, 9)
	end, { heavy = true, trail = { "rock", 0.3 } })

	callback("Moonsworn", C(166, 196, 255), white, { "mote", 0.9 }, function(object)
		local boxes = {}
		local cframes = {}
		local count = if object.low then 14 else 22
		local foundAngle, foundAngle2
		for i = 0, 720 do
			local angle = i / 720 * 2 * math.pi
			local sum = cos(angle) * 0.6 + sin(angle) * 0.5
			if sum + math.sqrt(sum * sum + 4.679999999999999) < 2.7 then
				if not foundAngle and i > 60 then foundAngle = angle end
				if i > 60 then foundAngle2 = angle end
			end
		end
		for i = 1, count do
			local angle = lerp(foundAngle, foundAngle2, (i - 0.5) / count)
			local sum = cos(angle) * 0.6 + sin(angle) * 0.5
			local sum2 = sum + math.sqrt(sum * sum + 4.679999999999999)
			local y = 2.75 - sum2
			local x = 2.75 * (foundAngle2 - foundAngle) / count * 1.12
			local box = object:box(
				newVector3(x, y, min(1, y) * 0.34 + 0.34),
				C(222, 230, 255):Lerp(C(176, 192, 236), i % 2 * 0.35),
				smoothPlastic,
				{ Reflectance = 0.06 }
			)
			local box2 = object:box(newVector3(x, 0.09, min(1, y) * 0.36 + 0.2), C(190, 214, 255), neon)
			local midpoint = (sum2 + 2.75) / 2
			table.insert(boxes, box)
			table.insert(
				cframes,
				newCFrame(cos(angle) * midpoint, sin(angle) * midpoint, 0) * Angles(0, 0, angle + math.pi / 2)
			)
			table.insert(boxes, box2)
			table.insert(
				cframes,
				newCFrame(cos(angle) * (sum2 - 0.03), sin(angle) * (sum2 - 0.03), 0) * Angles(0, 0, angle + math.pi / 2)
			)
		end

		object:tick(function(object, p)
			local result = object:W("idle")
			object:alpha(boxes, result)
			if result < 0.01 then return end
			local iw = if object.src.preview then 1 else object.iw
			local position = object.src.cf("LowerTorso").Position
			local cframe = newCFrame(torso(object)) * object.feetCF.Rotation * newCFrame(0, 0.35, 1.25)
			local cframe2 = newCFrame(position - Vector3.new(0, -1.2003603, 0))
				* object.feetCF.Rotation
				* newCFrame(0, 0, 0.12)
			local cframe3 = cframe:Lerp(cframe2, iw) * Angles(0, 0, sin(p * 0.9) * 0.05)
			for i, box in ipairs(boxes) do
				box.CFrame = cframe3 * cframes[i]
			end
		end)
		object:flat(
			"idle",
			{ tex = t.glow, size = 9, c = C(120, 150, 255), b = 0.9 },
			function(p, angle)
				return {
					cf = newCFrame(torso(p)) * p.feetCF.Rotation * newCFrame(0, 0.4, 1.8) * face,
					a = sin(angle) * 0.05 + 0.34,
				}
			end
		)
		object:layer("aura", "round", "mote", 9, { s = 0.9, shape = "Box", sp = 0.3 })
		object:light("idle", "over", C(170, 196, 255), 1, 11)
	end, { trail = { "mote", 1 } })

	callback("Ashborn", C(255, 104, 26), C(255, 220, 120), { "flame", 0.34 }, function(object)
		local function openness(p)
			local result = ww(p)
			local v = max(rise(clk(p)) * (1 - result), 0.92 * result)
			if p.iw < 0.5 and result < 0.5 then v = max(v, 0.6) end
			return v, result
		end
		local list = {
			{ 7.6, C(214, 34, 10), 1.5, 0.25, 0 },
			{ 6.7, C(255, 116, 24), 1.7, 0.45, 0.05 },
			{ 5.2, C(255, 214, 110), 1.7, 0.6, 0.1 },
		}
		for i = 1, if object.low then 2 else 3 do
			local item = list[i]
			for _, v in ipairs({ 1, -1 }) do
				object:flat(
					"idle",
					{ tex = t.wing, size = item[1], c = item[2], b = item[3], le = item[4] },
					function(p, p2)
						local v2, v3 = openness(p)
						local size = item[1] * (v2 * 0.38 + 0.62)
						local sum = (1 - v2) * 1
							+ 0.3
							+ 0.55 * v3
							+ (0.13 + 0.12 * v3) * sin(p2 * (v3 > 0.5 and 5 or 2.4) - i * 0.25)
						local cframe = newCFrame(torso(p))
							* p.src.cf("UpperTorso").Rotation:Lerp(p.feetCF.Rotation, 0.5)
							* newCFrame(0, 0.3, 0.72 - item[5])
						if v == -1 then cframe *= Angles(0, math.pi, 0) end
						return {
							cf = cframe
								* Angles(0, -v * sum, 0)
								* Angles(0, 0, v2 * 0.1 - (1 - v2) * 0.5)
								* newCFrame(size * 0.42, -size * 0.045, 0)
								* face,
							size = size,
							a = (v2 * 0.6 + 0.35) * (sin(p2 * 9 + i) * 0.1 + 0.9),
						}
					end
				)
			end
		end
		local list3 = {}
		for i = -1, 1, 2 do
			local h = k.Host(object.folder, newCFrame(0, -500, 0), Vector3.new(2.2, 0.5, 0.4))
			list3[#list3 + 1] = {
				h = h,
				k = i,
				e = k.Emit(h, "fire", {
					c = C(255, 84, 16),
					l = C(255, 190, 80),
					s = 0.42,
					shape = "Box",
					spread = newVector2(30, 30),
					sp = 0.5,
					set = { Brightness = 1.4, LightEmission = 0.2 },
				}),
			}
		end
		object:tick(function(object, _)
			local result = object:W("idle")
			local v, v2 = openness(object)

			for _, item in ipairs(list3) do
				item.h.CFrame = object.src.cf("UpperTorso")
					* newCFrame(item.k * 2.1, v * 1.3, 1.1 + 1.2 * v2)
					* Angles(0, 0, item.k * 0.5)
				item.e.Rate = 16 * result * v * k.Q()
			end
		end)
		data.mist(object, "idle", "floorw", 5, 0.4, {
			c = C(40, 30, 30),
			b = 0.7,
			shape = "Box",
			spread = newVector2(60, 60),
			sp = 0.6,
		})
		object:layer("idle", "floorw", "fire", 9, {
			s = 0.36,
			shape = "Box",
			spread = newVector2(16, 16),
			c = C(255, 96, 22),
			l = C(255, 220, 130),
		})
		object:layer("base", "body", "spark", 5, {
			s = 0.5,
			shape = "Box",
			sp = 0.16,
			life = 1.8,
			set = { Acceleration = Vector3.new(0, 3, 0) },
		})
		data.cracks(object, "idle", 5.6, C(255, 84, 20), function(p)
			return 0.45 + 0.4 * (1 - rise(p))
		end)
		object:cyc(7.6, 2.1, function()
			data.shock(object, 6.4, object.l, 0.8)
			data.burst(object, object.feetCF * newCFrame(0, 0.4, 0), {
				{ "flame", 26, { s = 0.62, spread = newVector2(80, 80), sp = 2.2 } },
				{ "spark", 26, { s = 0.9, spread = newVector2(70, 70) } },
				{ "smoke", 5, { s = 0.16, c = C(44, 32, 32), spread = newVector2(86, 86) } },
			})
		end)
		object:light("idle", "over", object.c, 1.2, 12)
	end, { heavy = true, trail = { "flame", 0.4 } })

	callback("Dragonsoul", C(54, 224, 186), C(214, 255, 238), { "shard", 0.42 }, function(object)
		local count = if object.low then 15 else 26

		local list = {}
		local list3 = {}
		local function add(p)
			table.insert(list, p)
			return p
		end
		for i = 1, count do
			local remaining = 1 - ((i - 1) / count) ^ 1.6 * 0.82
			if i <= 3 then remaining *= i * 0.06 + 0.82 end
			local lerped = C(10, 74, 72):Lerp(C(20, 118, 104), i % 2 * 0.7)
			local b = object:box(newVector3(remaining * 0.64, remaining * 0.6, 0.62) * 1.34, lerped, smoothPlastic, {
				Reflectance = 0.08,
			})
			add(b)

			local box = object:box(newVector3(remaining * 0.42, 0.12, 0.6) * 1.34, C(238, 206, 128), smoothPlastic)
			add(box)

			local box2 = object:box(newVector3(0.1, remaining * 0.52, remaining * 0.5) * 1.34, C(70, 240, 196), neon, {
				Shape = Enum.PartType.Wedge,
			})
			add(box2)

			list3[i] = {
				b = b, u = box, k = remaining,
				f = box2,
			}
		end
		local list4 = {
			{ add(object:box(Vector3.new(0.86, 0.66, 0.8), C(14, 92, 86), smoothPlastic)), newCFrame(0, 0.06, 0) },
			{
				add(object:box(Vector3.new(0.62, 0.34, 0.86), C(20, 116, 102), smoothPlastic)),
				newCFrame(0, 0.02, -0.76),
			},
			{
				add(object:box(Vector3.new(0.5, 0.14, 0.74), C(238, 206, 128), smoothPlastic)),
				newCFrame(0, -0.27, -0.62) * Angles(-0.22, 0, 0),
			},
			{ add(object:box(Vector3.new(0.5, 0.2, 0.3), C(10, 70, 66), smoothPlastic)), newCFrame(0, 0.24, -0.98) },
			{
				add(object:box(Vector3.new(0.14, 0.2, 0.9), C(255, 232, 170), smoothPlastic, {
					Shape = Enum.PartType.Wedge,
				})),
				newCFrame(0.3, 0.5, 0.42) * Angles(0.5, 0.24, 0) * Angles(0, math.pi, 0),
			},
			{
				add(object:box(Vector3.new(0.14, 0.2, 0.9), C(255, 232, 170), smoothPlastic, {
					Shape = Enum.PartType.Wedge,
				})),
				newCFrame(-0.3, 0.5, 0.42) * Angles(0.5, -0.24, 0) * Angles(0, math.pi, 0),
			},
			{
				add(object:box(Vector3.new(0.12, 0.16, 0.26), C(255, 244, 150), neon)),
				newCFrame(0.4, 0.17, -0.3) * Angles(0, 0, -0.3),
			},
			{
				add(object:box(Vector3.new(0.12, 0.16, 0.26), C(255, 244, 150), neon)),
				newCFrame(-0.4, 0.17, -0.3) * Angles(0, 0, 0.3),
			},
			{
				add(object:box(Vector3.new(0.1, 0.5, 0.5), C(70, 240, 196), neon, { Shape = Enum.PartType.Wedge })),
				newCFrame(0.46, 0.12, 0.34) * Angles(0, 0.5, -0.7),
			},
			{
				add(object:box(Vector3.new(0.1, 0.5, 0.5), C(70, 240, 196), neon, { Shape = Enum.PartType.Wedge })),
				newCFrame(-0.46, 0.12, 0.34) * Angles(0, -0.5, 0.7),
			},
		}
		for _, item in ipairs(list4) do
			item[1].Size *= 1.5008000000000001
			item[2] = newCFrame(item[2].Position * 1.34 * 1.12) * item[2].Rotation
		end
		local strands = {
			data.strand(object, 0.16, object.l, "flow", 2.4),
			data.strand(object, 0.16, object.l, "flow", 2.4),
		}
		local positions = {}
		object:tick(function(object, p)
			local result = object:W("idle")
			object:alpha(list, result)
			if result < 0.01 then
				for _, strand in ipairs(strands) do
					strand.set(Vector3.new(0, -500, 0), Vector3.new(0, -499, 0), 0)
				end
				return
			end
			local alpha = ww(object)
			local feetCF = object.feetCF
			local v = if object.src.preview then clk(object) else p
			for i = 0, count do
				local angle = v * 0.9 - i * 0.225
				local sum = sin(angle * 1.5) * 0.24 + 3 + i * 0.02
				local position = feetCF.Position
					+ newVector3(0, object.lift * 0.5, 0)
					+ feetCF:VectorToWorldSpace((newVector3(
						-sin(angle) * sum,
						sin(angle * 0.5 + 0.7) * 1.9 + 2.7,
						-cos(angle) * sum
					)))
				if alpha > 0.01 then
					local z = i * 0.42 + -3.1
					local product = feetCF
						* newVector3(
							(i / count * 0.3 + 0.05 + (i < 4 and 0.14 or 0)) * sin(v * 5.2 - i * 0.5),
							sin(v * 3.4 - i * 0.42) * 0.1
								+ 1.5
								+ (if i < 6 then (6 - i) ^ 1.3 * 0.13 else 0)
								- max(0, i - 12) * 0.02,
							z
						)
					position = position:Lerp(product, alpha)
				end
				positions[i] = position
			end
			for i = 1, count do
				local position, position2 = positions[i - 1], positions[i]
				local cframe = CFrame.lookAt((position + position2) / 2, position)
				local distance = (position - position2).Magnitude
				local item = list3[i]
				if abs(item.b.Size.Z - distance * 1.18) > 0.03 then
					item.b.Size = newVector3(item.b.Size.X, item.b.Size.Y, distance * 1.18)
					item.u.Size = newVector3(item.u.Size.X, 0.1608, distance * 1.12)
				end
				local b = item.b
				local u = item.u
				local f = item.f
				local cframe2 = cframe * newCFrame(0, -0.29 * item.k * 1.34, 0)
				local cframe3 = cframe * newCFrame(0, 0.5 * item.k * 1.34, 0.04)
				b.CFrame = cframe
				u.CFrame = cframe2
				f.CFrame = cframe3
			end
			local cframe = CFrame.lookAt(positions[0], positions[0] + (positions[0] - positions[1]))
				* newCFrame(0, 0.05, -0.1)
				* Angles(0, 0, sin(v * 1.3) * 0.12)
			for _, item in ipairs(list4) do
				item[1].CFrame = cframe * item[2]
			end
			for i, strand in ipairs(strands) do
				local sign = if i == 1 then 1 else -1
				strand.set(
					cframe * newVector3(sign * 0.36, 0, -1.7),
					cframe * newVector3((sin(v * 3 + i) * 0.3 + 1.3) * sign, sin(v * 2.3 + i) * 0.4 + 0.5, 1.4),
					0.85 * result,
					sign * 0.8,
					sign * 0.4
				)
			end
		end)
		object:layer("base", "body", "mote", 6, { s = 0.8, shape = "Box", sp = 0.5 })
		data.floorSpin(object, "idle", t.swirl, 6.2, object.c, 0.8, 0.4, 1.4)
		data.floorGlow(object, "idle", 7, object.c, 0.34)
		object:light("idle", "over", object.c, 1.2, 12)
	end, {
		heavy = true,
		trail = { "shard", 0.35 },
		on = {
			land = function(p)
				data.shock(p, 6.4, p.l, 0.8)
				data.burst(p, p.feetCF * newCFrame(0, 0.3, 0), {
					{ "shard", 12, { s = 0.6, spread = newVector2(80, 80) } },
					{ "spark", 16, { s = 0.8, spread = newVector2(80, 80) } },
				})
			end,
		},
	})

	callback("Starforged", C(130, 170, 255), C(236, 242, 255), { "glint", 0.6 }, function(object)
		local list = { { 0.5, 0, 0.62 }, { -0.42, 1.1, -0.5 }, { 1.35, 2.2, 0.38 } }
		local list3 = { C(255, 214, 130), C(150, 196, 255), C(200, 150, 255) }
		for i = 1, 3 do
			for j = 0, 1 do
				object:flat("idle", {
					tex = t.ring,
					size = i * 0.85 + 5.4,
					c = if j == 0 then list3[i] else white,
					b = if j == 0 then 2.6 else 1.2,
				}, function(p, p2)
					local product = align(p.pt) * (1 - ww(p))
					local item = list[i]
					local angles = Angles(
						(item[1] + sin(p2 * 0.5 + i) * 0.3) * (1 - product),
						p2 * item[3] * 0.7,
						(item[2] - 1.1 + cos(p2 * 0.43 + i) * 0.3) * (1 - product)
					)
					return {
						cf = newCFrame(mid(p, 2.9)) * angles,
						size = (i * 0.85 + 5.4 - j * 0.12) * (1 + 0.16 * product),
						spin = p2 * item[3],
						a = if j == 0 then 0.92 else 0.5,
					}
				end)
			end
		end
		local balls = {}
		for i = 1, if object.low then 4 else 7 do
			balls[i] = object:ball(i % 3 * 0.05 + 0.2, if i % 3 == 0 then C(255, 226, 160) else C(214, 228, 255), neon)
		end
		local strands = {}
		for i = 1, #balls - 1 do
			strands[i] = data.strand(object, 0.09, C(190, 212, 255), "fine", 1.6)
		end
		object:tick(function(object, p)
			local result = object:W("idle")
			object:alpha(balls, result)
			local cframes = {}
			for i, ball in ipairs(balls) do
				local angle = p * 0.34 + i * 2.4
				cframes[i] = newCFrame(mid(object, 3))
					* newVector3(
						cos(angle) * (sin(i * 1.7) * 0.5 + 2.5),
						sin(i * 2.1 + p * 0.2) * 1.9,
						sin(angle) * (sin(i * 1.7) * 0.5 + 2.5)
					)
				if result > 0.01 then ball.CFrame = newCFrame(cframes[i]) end
			end
			for i, strand in ipairs(strands) do
				if result > 0.01 then
					strand.set(cframes[i], cframes[i + 1], 0.42 * result)
				else
					strand.set(Vector3.new(0, -500, 0), Vector3.new(0, -499, 0), 0)
				end
			end
		end)
		data.behind(object, "idle", t.galaxy, 6.4, C(120, 130, 255), 0.14, 0.42, 1.3, 1.7, 0.4)
		object:layer("aura", "round", "glint", 6, { s = 0.7, shape = "Box", l = white })
		object:layer("base", "body", "mote", 7, { s = 0.9, shape = "Box", sp = 0.4 })
		data.floorSpin(object, "idle", t.sigil, 7, object.c, 0.24, 0.5, 1.8)
		data.floorGlow(object, "idle", 8, C(90, 110, 255), 0.4)
		object:cyc(7, 4.3, function()
			for i = 1, 3 do
				k.Shock(object.folder, newCFrame(mid(object, 2.9)), {
					r0 = 2.6,
					r = i + 5,
					dur = i * 0.12 + 0.45,
					c = list3[i],
					a = 0.85,
					b = 2.6,
				})
			end
			data.burst(object, newCFrame(mid(object, 2.9)), {
				{ "glint", 14, { s = 1, l = white } },
				{ "spark", 26, { s = 1, spread = newVector2(180, 180) } },
			}, { size = Vector3.new(6, 4, 6), life = 1.8 })
		end)
		object:light("idle", "over", object.c, 1.4, 13)
	end, {
		heavy = true,
		trail = { "glint", 0.6 },
		step = function(p, position)
			k.Shock(p.folder, newCFrame(position), {
				r0 = 0.3,
				r = 1.7,
				dur = 0.55,
				c = C(255, 226, 160),
				a = 0.95,
				b = 2.6,
			})
			k.Shock(p.folder, newCFrame(position), {
				r0 = 0.2,
				r = 1.1,
				dur = 0.7,
				c = C(190, 212, 255),
				a = 0.8,
				b = 2,
				tex = t.sigil,
			})
			data.burst(p, newCFrame(position), {
				{ "glint", 2, { s = 0.7, l = white } },
				{ "spark", 3, { s = 0.4, spread = newVector2(80, 80), sp = 0.4 } },
			}, { life = 1.2 })
		end,
	})

	callback("LivingLegend", C(255, 206, 96), C(255, 252, 232), { "glint", 0.8 }, function(object)
		local count = if object.low then 6 elseif object.src.preview then 9 else 11
		local spears = {}
		local parts = {}
		for i = 1, count do
			local midpoint = (count + 1) / 2
			spears[i] = object:spear(
				4.9 - abs(i - midpoint) * 0.16,
				if i % 2 == 0 then C(255, 190, 60) else C(255, 236, 170)
			)
			for _, part in ipairs(spears[i].parts) do
				table.insert(parts, part)
			end
		end
		local list = {}
		for i = 1, 8 do
			list[i] = object:box(Vector3.new(0.6, 0.26, 0.12), C(255, 196, 56), smoothPlastic, { Reflectance = 0.16 })
			list[i + 8] = object:box(
				newVector3(0.12, if i % 2 == 0 then 0.84 else 0.52, 0.3),
				C(255, 214, 90),
				smoothPlastic,
				{ Shape = Enum.PartType.Wedge, Reflectance = 0.16 }
			)
			list[i + 16] = object:box(
				newVector3(0.12, if i % 2 == 0 then 0.84 else 0.52, 0.3),
				C(255, 214, 90),
				smoothPlastic,
				{ Shape = Enum.PartType.Wedge, Reflectance = 0.16 }
			)
			list[i + 24] = object:ball(0.16, if i % 2 == 0 then C(255, 250, 220) else C(120, 200, 255), neon)
		end
		object:tick(function(object, p)
			local result = object:W("idle")
			object:alpha(parts, result)
			object:alpha(list, result)
			if result < 0.01 then return end
			local alpha = ww(object)
			local result2 = clk(object)
			local product = salute(result2) * (1 - alpha)
			local remainder = result2 % 7.4
			local product2 = 2 * math.pi * sm((remainder - 3) / 1.5) * (remainder < 5.4 and 1 or 0) * (1 - alpha)
			local cframe = newCFrame(torso(object)) * object.feetCF.Rotation * newCFrame(0, 0.5, 1.35)
			for i, spear in ipairs(spears) do
				local ratio = (i - (count + 1) / 2) / ((count - 1) / 2)
				local sum = ratio * 1.92 + sin(p * 1.4 + i) * 0.02
				local cframe2 = cframe
					* Angles(0, 0, -sum - product2)
					* newCFrame(0, sin(p * 1.7 + i * 1.3) * 0.1 + 3.95 + 0.9 * product, 0)
					* Angles(math.rad(90), 0, 0)
				if alpha > 0.01 then
					local sign = if ratio >= 0 then 1 else -1
					local v = abs(ratio)
					local cframe3 = cframe
						* newCFrame(sign * 0.5, 0.15, 0.2)
						* Angles(0, 0, -sign * (v * 1 + 0.5))
						* Angles(0.75, 0, 0)
						* newCFrame(0, 2.6, 0)
						* Angles(math.rad(90), 0, 0)
					cframe2 = cframe2:Lerp(cframe3, alpha)
				end
				spear.set(cframe2)
			end
			local cframe2 = newCFrame(object.src.cf("Head").Position + newVector3(0, sin(p * 1.8) * 0.08 + 1.62, 0))
				* object.feetCF.Rotation
				* Angles(0, p * 0.5, 0)
			for i = 1, 8 do
				local cframe3 = cframe2 * Angles(0, i / 8 * 2 * math.pi, 0)
				list[i].CFrame = cframe3 * newCFrame(0, 0, -0.72)
				local y = if i % 2 == 0 then 0.54 else 0.38
				list[i + 8].CFrame, list[i + 16].CFrame = cframe3 * newCFrame(0.15, y, -0.72) * Angles(0, math.rad(90), 0), cframe3 * newCFrame(-0.15, y, -0.72) * Angles(0, math.rad(-90), 0)
				list[i + 24].CFrame = cframe3 * newCFrame(0, y * 2 + 0.02, -0.72)
			end
		end)
		data.behind(object, "idle", t.rays, 13, C(255, 214, 120), 0.07, 0.5, 1.3, 2.1, 0.5)
		data.behind(object, "idle", t.mandala, 5.6, C(255, 224, 150), -0.16, 0.8, 2, 1.55, 0.5)
		object:flat(
			"idle",
			{ tex = t.ring, size = 7.4, c = object.l, b = 1.8 },
			function(p, p2)
				return {
					cf = newCFrame(torso(p)) * p.feetCF.Rotation * newCFrame(0, 0.5, 1.5) * face,
					spin = p2 * 0.3,
					a = 0.6,
					c = Color3.fromHSV((sin(p2 * 0.4) * 0.05 + 0.09) % 1, 0.4, 1),
				}
			end
		)
		data.floorSpin(object, "idle", t.mandala, 9, C(255, 206, 100), 0.18, 0.6, 1.8)
		data.floorSpin(object, "idle", t.sigil, 6, white, -0.3, 0.45, 1.5)
		data.floorGlow(object, "idle", 11, C(255, 190, 80), 0.45)
		object:stones(10, 4, 3.2, 0.46, { spin = 0.26, c = C(255, 214, 130) })
		object:layer("base", "body", "mote", 10, { s = 1, shape = "Box", sp = 0.6 })
		object:layer("aura", "round", "glint", 5, { s = 0.8, shape = "Box", l = white })
		object:layer("idle", "floorw", "streak", 14, {
			s = 0.4,
			shape = "Box",
			dir = Enum.NormalId.Top,
			spread = newVector2(4, 4),
			sp = 0.12,
			life = 3,
		})
		object:cyc(7.4, 3.75, function()
			data.shock(object, 11, object.l, 0.95)
			data.shock(object, 7.5, object.c, 0.85)
			k.Shock(object.folder, newCFrame(torso(object)) * object.feetCF.Rotation * newCFrame(0, 0.5, 1.3) * face, {
				r0 = 3,
				r = 8.5,
				dur = 0.6,
				c = object.l,
				a = 0.9,
				b = 2.6,
			})
			data.burst(object, newCFrame(torso(object)), {
				{ "glint", 16, { s = 1.2, l = white } },
				{ "spark", 40, { s = 1.2, spread = newVector2(180, 180) } },
				{ "feather", 8, { s = 0.7, spread = newVector2(180, 180), sp = 0.8 } },
			}, { size = Vector3.new(6, 5, 2), life = 2.4 })
		end)
		object:light("idle", "over", object.c, 1.9, 16)
	end, {
		heavy = true,
		tag = 0.8,
		trail = { "glint", 0.8 },
		on = {
			ready = function(data2)
				data.shock(data2, 9, data2.l, 0.95)
				data.shock(data2, 6, data2.c, 0.8)
				k.Crack(data2.folder, data2.feetCF, { r = 5, c = data2.c, hold = 1.6 })
				data.burst(data2, data2.feetCF * newCFrame(0, 0.5, 0), {
					{ "glint", 8, { s = 1, l = white } },
					{ "spark", 34, { s = 1.1, spread = newVector2(80, 80) } },
				})
			end,
			land = function(p)
				data.shock(p, 7.5, p.l, 0.9)
				data.burst(p, p.feetCF * newCFrame(0, 0.3, 0), {
					{ "spark", 26, { s = 1, spread = newVector2(82, 82) } },
					{ "glint", 5, { s = 0.9, l = white } },
				})
			end,
		},
	})

	local function gem(object, p, p2, p3)
		local parts = {}
		for i = 1, 8 do
			parts[i] = object:box(
				newVector3(p / 2, if i <= 4 then p2 * 0.44 else p2 * 0.56, p / 2),
				p3,
				Enum.Material.Glass,
				{ Shape = Enum.PartType.CornerWedge, Transparency = 0.12, Reflectance = 0.2 }
			)
		end
		parts[9] = object:ball(p * 0.42, white, neon)
		return {
			parts = parts,
			set = function(cframe)
				for i = 0, 3 do
					local angles = Angles(0, i * math.pi / 2, 0)
					parts[i + 1].CFrame = cframe * angles * newCFrame(-p / 4, p2 * 0.22, p / 4)
					parts[i + 5].CFrame = cframe * Angles(math.pi, 0, 0) * angles * newCFrame(-p / 4, p2 * 0.28, p / 4)
				end
				parts[9].CFrame = cframe
			end,
		}
	end
	callback("Prismatic", C(196, 214, 255), white, { "shard", 0.45 }, function(object)
		local result = gem(object, 1.15, 2.1, C(190, 214, 255))
		local balls = ({})
		local strands = ({})
		for i = 1, 5 do
			balls[i] = object:ball(0.52, list2[i], neon)
			strands[i] = data.strand(object, 0.3, list2[i], "flow", 2.4)
		end
		object:tick(function(object, p)
			local result2 = object:W("idle")
			object:alpha(result.parts, result2)
			object:alpha(balls, result2)
			if result2 < 0.01 then
				for _, strand in ipairs(strands) do
					strand.set(Vector3.new(0, -500, 0), Vector3.new(0, -499, 0), 0)
				end
				return
			end
			local result3 = clk(object)
			local alpha = shine(result3) * (1 - ww(object))

			local position = object.src.cf("LeftHand").Position + newVector3(0, sin(p * 2) * 0.08 + 1.6, 0)
			result.set(newCFrame(position) * Angles(0.12, p * 1.3, 0.1))
			for i = 1, 8 do
				result.parts[i].Color = list2[i * 2 % 5 + 1]:Lerp(white, sin(p * 1.6 + i * 1.1) * 0.16 + 0.16)
			end
			local cframe = newCFrame(mid(object, 3)) * object.feetCF.Rotation
			for i, ball in ipairs(balls) do
				local angle = p * 0.8 + i / 5 * 2 * math.pi
				local product = cframe * newVector3(cos(angle) * 2.5, sin(angle * 2) * 0.5, sin(angle) * 2.5)
				local v = (i - 3) / 2
				local product2 = cframe * newVector3(sin(v * 1.25) * 4.1, cos(v * 1.25) * 2.5 + 1.5, 0.6)
				local position2 = product:Lerp(product2, alpha)
				ball.CFrame = newCFrame(position2)
				if i == 4 then ball.Color = Color3.fromHSV(p * 0.3 % 1, 0.75, 1) end
				strands[i].set(position, position2, result2 * (0.28 + 0.62 * alpha), 0, 0)
			end
		end)
		for i = 1, 5 do
			object:flat(
				"idle",
				{ tex = t.ring, size = i * 0.16 + 5, c = list2[i], b = 1.5 },
				function(p, p2)
					return {
						cf = newCFrame(mid(p, 2.6)) * Angles(i * 0.05 + 0.2, 0, i * 0.16 - 0.5),
						spin = p2 * (i * 0.1 + 0.3),
						a = 0.3,
					}
				end
			)
		end
		data.behind(object, "idle", t.rays, 7, white, 0.1, 0.3, 1.2, 1.6, 0.6)
		object:layer("base", "body", "mote", 7, { s = 0.9, shape = "Box", sp = 0.4 })
		data.floorGlow(object, "idle", 6.4, C(180, 200, 255), 0.4)
		object:cyc(5.2, 2.9, function()
			for i = 1, 5 do
				data.burst(object, newCFrame(mid(object, 5)), {
					{
						"spark",
						6,
						{ s = 0.8, c = list2[i], l = list2[i]:Lerp(white, 0.5), spread = newVector2(180, 180) },
					},
				}, { life = 1.6 })
			end

			data.shock(object, 6, white, 0.6)
		end)
		object:light("idle", "over", white, 1, 12)
	end, { trail = { "shard", 0.35 } })

	callback("Riftwrought", C(170, 96, 255), C(214, 255, 190), { "shard", 0.5 }, function(object)
		local list3 = {}
		for i = 1, 5 do
			local h = k.Host(object.folder, newCFrame(0, -500, 0), Vector3.new(0.2, 0.2, 0.2))
			list3[i] = {
				h = h,
				core = object:ball(0.56, list[i], neon, Vector3.new(1, 1.2, 1)),
				e = k.Emit(h, "fire", {
					c = list[i],
					l = list[i]:Lerp(white, 0.12),
					s = 0.38,
					spread = newVector2(14, 14),
					sp = 0.6,
					set = { Brightness = 1.15, LightEmission = 0.1 },
				}),
				s = data.strand(object, 0.2, list[i], "flow", 2.2),
			}
		end
		local cores = {}
		for i, item in ipairs(list3) do
			cores[i] = item.core
		end
		object:tick(function(object, p)
			local result = object:W("idle")
			object:alpha(cores, result)
			local result2 = clk(object)
			local result3 = ww(object)
			local product = hurt(result2) * (1 - result3)
			local product2 = free(result2) * (1 - result3)
			local cframe = newCFrame(mid(object, 2.6)) * object.feetCF.Rotation
			for i, item in ipairs(list3) do
				local angle = p * (0.9 + 1.6 * product) + i / 5 * 2 * math.pi
				local sum = 2.4 - 1.25 * product + 1.5 * product2
				local position = cframe
					* newVector3(cos(angle) * sum, sin(angle * 2 + i) * 0.9 - 0.3 + 1.1 * product2, sin(angle) * sum)
				if result > 0.01 then
					item.core.CFrame = newCFrame(position)
					item.h.CFrame = newCFrame(position)
					item.s.set(position, torso(object), result * (0.2 + 0.7 * product), sin(p * 3 + i) * 0.8, 0.5)
				else
					item.s.set(Vector3.new(0, -500, 0), Vector3.new(0, -499, 0), 0)
				end
				item.e.Rate = 15 * result * k.Q()
			end
		end)
		data.behind(object, "idle", t.fract, 6.6, C(150, 80, 255), 0.05, 0.75, 1.7, 1.5, 0.6)
		data.cracks(object, "idle", 6.6, object.c, function(p)
			return 0.4 + 0.5 * hurt(p)
		end)
		object:stones(7, 3.1, 2.6, 0.44, { spin = -0.4, c = C(150, 90, 230) })
		data.mist(object, "base", "body", 5, 0.18, { c = C(120, 50, 220), shape = "Box", sp = 0.5 })
		object:cyc(5.6, 3.02, function()
			data.shock(object, 7.5, object.c, 0.9)
			k.Crack(object.folder, object.feetCF, { r = 4.4, c = object.c, hold = 1.2 })
			for i = 1, 5 do
				data.burst(object, newCFrame(torso(object)), {
					{
						"spark",
						9,
						{ s = 0.9, c = list[i], l = list[i]:Lerp(white, 0.5), spread = newVector2(180, 180) },
					},
					{ "shard", 2, { s = 0.5, c = list[i], spread = newVector2(180, 180) } },
				}, { life = 1.8 })
			end
		end)
		object:light("idle", "over", object.c, 1.2, 12)
	end, { heavy = true, trail = { "shard", 0.4 } })

	callback("Primordial", C(140, 255, 214), C(255, 244, 255), { "glint", 0.8 }, function(object)
		local count = if object.low then 6 else 10
		local list3 = { list2[1], list[1], list2[2], list[2], list2[3], list[3], list2[4], list[4], list2[5], list[5] }
		local balls = {}
		local strands = {}
		local strands2 = {}
		for i = 1, 2 do
			for j = 1, count do
				balls[(i - 1) * count + j] = object:ball(0.56, list3[((j - 1) * 2 + i - 1) % 10 + 1], neon)
				if j < count then
					strands[(i - 1) * count + j] = data.strand(
						object,
						0.9,
						list3[((j - 1) * 2 + i - 1) % 10 + 1],
						"flow",
						3.4
					)
				end
			end
		end

		for i = 1, count do
			strands2[i] = data.strand(object, 0.34, list3[i * 2 % 10 + 1]:Lerp(white, 0.4), "flow", 2.4)
		end
		object:tick(function(object, lastT)
			local result = object:W("idle")
			object:alpha(balls, result)
			if result < 0.01 then
				for _, v in ipairs({ strands, strands2 }) do
					for _, v2 in pairs(v) do
						v2.set(Vector3.new(0, -500, 0), Vector3.new(0, -499, 0), 0)
					end
				end
				return
			end
			local result2 = clk(object)
			local result3 = ww(object)
			local product = gather(result2) * (1 - result3)
			local product2 = burstOut(result2) * (1 - result3)
			object.spin = (object.spin or 0) + (lastT - (object.lastT or lastT)) * (0.85 + 5 * product)
			object.lastT = lastT
			local cframe = newCFrame(mid(object, 2.9)) * object.feetCF.Rotation * Angles(-0.5 * result3, 0, 0)
			local product3 = (2.6 - 1.75 * product + 1 * product2) * (1 - 0.18 * result3)
			local product4 = 6.6 * (1 - 0.35 * product) * (1 + 0.12 * product2)
			local positions = {}
			for i = 1, 2 do
				for j = 1, count do
					local angle = object.spin + j * math.rad(45) + (i - 1) * math.pi
					local position = cframe
						* newVector3(
							cos(angle) * product3,
							((j - 1) / (count - 1) - 0.5) * product4,
							sin(angle) * product3
						)
					positions[(i - 1) * count + j] = position
					balls[(i - 1) * count + j].CFrame = newCFrame(position)
				end
			end

			for i = 1, 2 do
				for j = 1, count - 1 do
					local sum = (i - 1) * count + j
					strands[sum].set(positions[sum], positions[sum + 1], 0.85 * result)
				end
			end
			for i = 1, count do
				local product5 = ((i - 1) / (count - 1) - 0.5) * product4
				strands2[i].set(
					positions[i],
					positions[count + i],
					result * (abs(product5) > 1.9 and 0.6 or 0) * (1 - product)
				)
			end
		end)
		data.behind(object, "idle", t.mandala, 8, C(180, 255, 230), 0.12, 0.55, 1.6, 2, 0.5)
		data.behind(object, "idle", t.rays, 11, C(255, 214, 250), -0.06, 0.34, 1.2, 2.3, 0.5)
		data.floorSpin(object, "idle", t.sigil, 8.6, C(150, 255, 220), 0.26, 0.6, 1.9)
		data.floorSpin(object, "idle", t.swirl, 10, C(190, 130, 255), -0.5, 0.4, 1.4)
		data.floorGlow(object, "idle", 11, C(120, 200, 255), 0.4)
		object:layer("base", "body", "mote", 10, { s = 1, shape = "Box", sp = 0.6 })
		object:layer("aura", "round", "glint", 6, { s = 0.8, shape = "Box", l = white })
		object:layer("idle", "floorw", "streak", 16, {
			s = 0.4,
			shape = "Box",
			dir = Enum.NormalId.Top,
			spread = newVector2(4, 4),
			sp = 0.12,
			life = 3,
		})
		object:cyc(7, 4.18, function()
			data.shock(object, 12, white, 0.95)
			data.shock(object, 8.5, object.c, 0.85)
			for i = 1, 10 do
				data.burst(object, newCFrame(torso(object)), {
					{
						"spark",
						7,
						{
							s = 1.1,
							c = list3[i],
							l = list3[i]:Lerp(white, 0.5),
							spread = newVector2(180, 180),
							sp = 1.3,
						},
					},
				}, { life = 2 })
			end
			data.burst(object, newCFrame(torso(object)), {
				{ "glint", 12, { s = 1.2, l = white } },
				{ "flash", 1, { s = 0.7, c = object.c } },
			}, { size = Vector3.new(5, 5, 5), life = 1.8 })
		end)
		object:light("idle", "over", C(200, 255, 240), 1.8, 16)
	end, {
		heavy = true,
		tag = 0.8,
		trail = { "glint", 0.8 },
		on = {
			ready = function(data2)
				data.shock(data2, 9, white, 0.95)

				for i = 1, 5 do
					data.burst(data2, data2.feetCF * newCFrame(0, 0.5, 0), {
						{ "spark", 9, { s = 1, c = list2[i], spread = newVector2(80, 80) } },
						{ "spark", 9, { s = 1, c = list[i], spread = newVector2(80, 80) } },
					})
				end

				k.Crack(data2.folder, data2.feetCF, { r = 5, c = data2.c, hold = 1.6 })
			end,
		},
	})
end
function TitleDevotion.Motifs(self, callback, data)
	function self.Kindled(p)
		callback(p, "fire", "motifLoop", 0.5, { c = C(255, 116, 30), l = C(255, 226, 140), g = -2, le = 0.7 })
	end
	function self.Windborne(p)
		callback(p, "leaf", "motifLoop", 0.5, { c = C(80, 214, 170), l = C(226, 255, 240) })
		data.fall(p, "leaf", 6, 0.46, { c = C(84, 210, 170), l = C(220, 255, 238) })
	end
	function self.Stoneheart(p)
		callback(p, "crystal", "motif", 0.6, { c = C(236, 150, 60), l = C(255, 236, 190), g = 5 })
		data.rise(p, "crystal", 2.4, 0.5, { c = C(236, 150, 60), l = C(255, 236, 190) })
	end
	function self.Moonsworn(p)
		callback(p, "constell", "motif", 0.6, { c = C(160, 190, 255), l = white, le = 0.7 })
		data.drift(p, "glint", 3, 0.5, { mode = "motifOnce", c = C(200, 216, 255), l = white })
	end
	function self.Ashborn(p)
		callback(p, "fire", "motifLoop", 0.8, { c = C(255, 88, 20), l = C(255, 220, 120), g = -2, le = 0.7 })
		data.rise(p, "feather", 3, 0.5, { mode = "motifLoop", c = C(255, 110, 30), l = C(255, 220, 130), le = 0.7 })
	end
	function self.Dragonsoul(p)
		callback(p, "crystal", "motif", 0.6, { c = C(40, 210, 170), l = C(220, 255, 240), le = 0.4 })
		data.rise(p, "runes", 2.6, 0.42, { c = C(70, 236, 196), l = white, le = 0.8 })
	end
	function self.Starforged(p)
		callback(p, "constell", "motif", 0.7, { c = C(140, 176, 255), l = white, le = 0.8 })
		data.orbit(p, "planets", { 0, 5, 10, 3 }, 3.1, 2.9, 0.86, { c = white, sp = 0.5, wave = 0.5 })
	end
	function self.LivingLegend(p)
		callback(p, "crowns", "motif", 0.8, { c = C(255, 196, 70), l = C(255, 250, 226) })
		data.rise(p, "crowns", 2, 0.55, { c = C(255, 196, 70), l = C(255, 250, 226), k = "idle" })
		data.rise(p, "weapons", 2, 0.6, { c = C(255, 206, 96), l = C(255, 250, 226), k = "idle", second = true })
	end
	function self.Prismatic(p)
		callback(p, "crystal", "motif", 0.6, { c = C(190, 214, 255), l = white, le = 0.5 })
		data.drift(p, "crystal", 3, 0.4, { c = C(200, 220, 255), l = white, le = 0.5 })
	end
	function self.Riftwrought(p)
		callback(p, "tear", "motifOnce", 0.7, { c = C(170, 96, 255), l = C(220, 255, 200), le = 0.6 })
		data.bloom(p, "tear", 0.9, 0.6, { c = C(170, 96, 255), l = C(214, 255, 190) })
	end
	function self.Primordial(p)
		callback(p, "butterfly", "motifLoop", 0.7, { c = C(140, 255, 214), l = white, g = -1, le = 0.6 })
		data.rise(p, "butterfly", 3.4, 0.56, {
			mode = "motifLoop",
			c = C(150, 255, 220),
			l = white,
			le = 0.6,
			k = "idle",
		})
	end
end

function TitleDevotion.Style(self, callback, data)
	local fromRGB = Color3.fromRGB
	local re, bo, he = data.Re, data.Bo, data.He
	self.Kindled = {
		font = callback("Kalam", bo),
		ink = fromRGB(66, 18, 0),
		static = { fromRGB(255, 246, 190), fromRGB(255, 176, 66), fromRGB(224, 84, 16) },
		gloss = 0.5,
		shade = 0.6,
	}
	self.Windborne = {
		font = callback("Nunito", he, true),
		ink = fromRGB(2, 48, 42),
		static = { fromRGB(240, 255, 250), fromRGB(122, 240, 204), fromRGB(28, 158, 140) },
		gloss = 0.5,
		shade = 0.6,
	}
	self.Stoneheart = {
		font = callback("Sarpanch", he),
		ink = fromRGB(38, 22, 8),
		static = { fromRGB(255, 236, 196), fromRGB(222, 158, 88), fromRGB(120, 74, 38) },
		gloss = 0.4,
		shade = 0.5,
		sheen = { color = fromRGB(255, 214, 120), peak = 0.1, width = 0.08, period = 2.6, glide = 0.9 },
	}
	self.Moonsworn = {
		font = callback("JosefinSans", bo),
		ink = fromRGB(22, 28, 70),
		outlineK = 0.7,
		rim = fromRGB(255, 255, 255),
		rimK = 0.2,
		flow = { fromRGB(255, 255, 255), fromRGB(176, 200, 255), fromRGB(226, 236, 255), fromRGB(120, 150, 236) },
		speed = 0.06,
		span = 0.8,
		rot = 10,
		gloss = 0.45,
		shade = 0.62,
		glow = { { k = 3, color = fromRGB(150, 180, 255), t = 0.84 } },
	}
	self.Ashborn = {
		font = callback("GrenzeGotisch", he),
		ink = fromRGB(44, 6, 0),
		outlineK = 0.8,
		flow = { fromRGB(255, 236, 140), fromRGB(255, 130, 30), fromRGB(206, 30, 10), fromRGB(255, 170, 60) },
		speed = 0.16,
		span = 0.8,
		rot = 90,
		gloss = 0.45,
		shade = 0.55,
		glow = { { k = 3.2, color = fromRGB(255, 90, 20), t = 0.82 } },
	}
	self.Dragonsoul = {
		font = callback("GrenzeGotisch", he),
		ink = fromRGB(0, 40, 36),
		outlineK = 0.75,
		rim = fromRGB(226, 255, 244),
		rimK = 0.24,
		flow = { fromRGB(214, 255, 240), fromRGB(50, 226, 184), fromRGB(10, 128, 116), fromRGB(130, 255, 214) },
		speed = 0.1,
		span = 0.8,
		rot = 10,
		gloss = 0.5,
		shade = 0.55,
		glow = { { k = 3.2, color = fromRGB(40, 220, 180), t = 0.82 } },
		sheen = { color = fromRGB(255, 255, 230), peak = 0.05, width = 0.06, period = 3, glide = 1 },
	}
	self.Starforged = {
		font = callback("Michroma", re),
		ink = fromRGB(8, 8, 40),
		outlineK = 0.65,
		rim = fromRGB(255, 232, 170),
		rimK = 0.28,
		flow = {
			fromRGB(255, 255, 255),
			fromRGB(140, 176, 255),
			fromRGB(90, 90, 230),
			fromRGB(255, 226, 160),
			fromRGB(160, 200, 255),
		},
		speed = 0.09,
		span = 0.75,
		rot = 8,
		gloss = 0.5,
		shade = 0.62,
		glow = { { k = 3.3, color = fromRGB(110, 140, 255), t = 0.8 } },
		sheen = { color = fromRGB(255, 255, 255), peak = 0, width = 0.05, period = 2.8, glide = 0.9 },
	}
	self.LivingLegend = {
		font = callback("AccanthisADFStd", bo), ink = fromRGB(70, 34, 0), outlineK = 0.75, rim = fromRGB(255, 255, 240), rimK = 0.3,
		flow = {
			fromRGB(255, 255, 255),
			fromRGB(255, 222, 110),
			fromRGB(255, 170, 40),
			fromRGB(255, 244, 190),
			fromRGB(255, 200, 70),
		},
		speed = 0.12, span = 0.75, rot = 12, gloss = 0.42, shade = 0.66,
		glow = {
			{ k = 3.6, color = fromRGB(255, 196, 70), t = 0.74 },
			{ k = 2.2, color = fromRGB(255, 240, 190), t = 0.7 },
		},
		sheen = { color = fromRGB(255, 255, 255), peak = 0, width = 0.08, period = 2.2, glide = 0.9 },
		sheen2 = { color = fromRGB(170, 230, 255), peak = 0.15, width = 0.18, period = 3.4, glide = 2, phase = 0.5 },
	}
	self.Prismatic = {
		font = callback("JosefinSans", bo),
		ink = fromRGB(30, 30, 66),
		outlineK = 0.65,
		rim = fromRGB(255, 255, 255),
		rimK = 0.3,
		flow = {
			fromRGB(255, 214, 90),
			fromRGB(220, 240, 255),
			fromRGB(190, 120, 255),
			fromRGB(255, 120, 180),
			fromRGB(120, 210, 255),
		},
		speed = 0.1,
		span = 0.9,
		rot = 8,
		gloss = 0.5,
		shade = 0.66,
		glow = { { k = 3.2, color = fromRGB(210, 224, 255), t = 0.8 } },
	}
	self.Riftwrought = {
		font = callback("GrenzeGotisch", he),
		ink = fromRGB(20, 0, 40),
		outlineK = 0.75,
		rim = fromRGB(200, 255, 150),
		rimK = 0.26,
		flow = {
			fromRGB(170, 255, 90),
			fromRGB(120, 60, 230),
			fromRGB(255, 140, 60),
			fromRGB(90, 255, 170),
			fromRGB(170, 100, 255),
		},
		speed = 0.1,
		span = 0.9,
		rot = 14,
		gloss = 0.45,
		shade = 0.55,
		glow = { { k = 3.2, color = fromRGB(150, 70, 255), t = 0.8 } },
	}
	self.Primordial = {
		font = callback("Michroma", re), ink = fromRGB(4, 24, 40), outlineK = 0.7, rim = fromRGB(255, 255, 255), rimK = 0.32, rainbow = true,
		sat = 0.5, speed = 0.14, span = 0.9, rot = 10, gloss = 0.5, shade = 0.68,
		glow = {
			{ k = 3.6, color = fromRGB(150, 255, 224), t = 0.76 },
			{ k = 2.2, color = fromRGB(230, 200, 255), t = 0.74 },
		},
		sheen = { color = fromRGB(255, 255, 255), peak = 0, width = 0.07, period = 2.2, glide = 0.9 },
	}
end
return TitleDevotion