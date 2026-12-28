return function(p2, p3)
	local newVector3, newCFrame = Vector3.new, CFrame.new
	local smooth = p2.smooth
	local sin = math.sin
	local clamp = math.clamp
	local FxKit = require(game:GetService("ReplicatedStorage").Shared:WaitForChild("FxKit"))
	local GateChains = require(game:GetService("ReplicatedStorage").Shared:WaitForChild("GateChains"))
	local Workspace = game:GetService("Workspace")
	local fromRGB = Color3.fromRGB
	local stances = p3.stances
	local stand = stances.STAND
	local proud = stances.PROUD
	local lunge = stances.LUNGE
	local guard = stances.GUARD
	local kneel = stances.KNEEL
	local color = fromRGB(150, 60, 255)
	local result = fromRGB(222, 176, 255)
	local result2 = fromRGB(255, 184, 50)
	local result3 = fromRGB(255, 240, 196)
	local v = {}
	v.LINES = {
		V12 = { "VEYROTH", "What have you done?", 2.93 },
	}
	v.VOICE = { V12 = 121723944247702 }
	v.LOUD = 1.7
	function v.real(warp, wave)
		local sum = 0
		for i, item in ipairs(warp) do
			local entry = item[1]
			local v = if warp[i + 1] then warp[i + 1][1] else math.huge
			if entry < wave then sum += (math.min(wave, v) - entry) / item[2] end
		end
		return sum
	end
	v.EGG = Vector3.new(0, 917, -40)

	local function scene(swE)
		local stage = newCFrame(0, 8, 0)
		local function W(x, p, z): Vector3
			return (newVector3(x, 8 + p, z))
		end

		local v2 = {
			throw = 2.15,
			hit = 2.62,
			quake = 3.3,
			leak = 4.2,
			wave = 5.35,
			rush = 5.75,
			gate = 7.95,
			dive = 9.15,
			void = 9.5,
			snap = 10.75,
			vey = 11.95,
			reach = 12.4,
			drawn = 13,
			v12 = 14.05,
			wind = 16.88,
			swing = 17.21,
			shut = 17.35,
			down = 18,
			gold = 19,
			land = 19.45,
			up = 20.1,
			f1 = 20.2,
			cut0 = 22.13,
			cut = 23.13,
			go = 24.03,
			gone = 25.03,
			title = 24.53,
			done = 27.13,
		}

		local v3 = if swE then v2.vey - 0.5 else 0
		for k, v4 in pairs(v2) do
			v2[k] = v4 - v3
		end
		local t = -v3
		local list = {}
		local list2 = {}
		local list3 = {}
		local function e(p)
			table.insert(list, p)
		end
		local function p(p4)
			table.insert(list2, p4)
		end
		local function f(p4)
			table.insert(list3, p4)
		end
		local v4 = { ls = { -4, 0, -27 }, le = { 20, 0, 0 }, rs = { -4, 0, 27 }, re = { 20, 0, 0 } }
		p({
			t = t, x = 0, z = 1.5, fy = 0, y = -0.05, yw = 0, st = stand, tl = { 0, 0 }, w = { 0, 0, 0 },
			n = { 4, 0, 0 }, bf = 0.3, bk = 0, ho = 0, fr = 0, a = 76, r = -54, ev = 0, g = 0, ar = 0, gl = 0, jt = 0, sp = 0, so = 0, dg = 0,
			lk = 1, h = { 0, 0, 0 },
			rs = { 26, 0, 20 }, re = { 70, 0, 0 }, ls = { 6, 0, -14 }, le = { 24, 0, 0 },
			al = { 20, -40, 45, -50, 0, 0 }, sw = { 0, 0 },
		})
		p({ t = t + 0.55, y = -0.1, rs = { 26, 0, 20 }, re = { 70, 0, 0 }, w = { 0, 0, 0 }, yw = 0, st = stand })
		p({
			t = v2.throw - 0.55,
			yw = 8,
			st = guard,
			y = -0.62,
			tl = { -14, 0 },
			w = { 16, -30, 0 },
			n = { 6, 18, 0 },
			rs = { 158, 0, 30 },
			re = { 62, 0, 0 },
			ls = { 82, 0, -14 },
			le = { 8, 0, 0 },
			e = "soft",
		})
		p({
			t = v2.throw - 0.12,
			yw = 10,
			y = -0.74,
			tl = { -19, 0 },
			w = { 20, -36, 0 },
			rs = { 172, 0, 28 },
			re = { 74, 0, 0 },
			ls = { 86, 0, -12 },
			jt = 0.25,
		})
		p({
			t = v2.throw + 0.02,
			yw = -4,
			st = lunge,
			y = -0.8,
			tl = { 18, 0 },
			w = { -18, 26, 0 },
			n = { 4, 0, 0 },
			rs = { 66, 0, -4 },
			re = { 4, 0, 0 },
			ls = { -30, 0, -46 },
			le = { 30, 0, 0 },
			z = -1.2,
			jt = 0,
			E = { rs = "slam", w = "slam", z = "stop" },
		})
		p({
			t = v2.hit + 0.5,
			yw = 0,
			y = -0.6,
			tl = { 14, 0 },
			w = { -10, 18, 0 },
			rs = { 26, 0, 10 },
			re = { 30, 0, 0 },
			ls = { -6, 0, -26 },
			z = -1.2,
			st = lunge,
		})
		p({
			t = v2.leak - 0.1,
			st = guard,
			y = -0.3,
			tl = { 4, 0 },
			w = { 0, 0, 0 },
			ls = { 8, 0, -14 },
			le = { 30, 0, 0 },
			rs = { 8, 0, 16 },
			re = { 30, 0, 0 },
			z = -1.2,
			n = { 0, 6, 8 },
			e = "soft",
		})
		p({
			t = v2.wave - 0.1,
			y = -0.4,
			tl = { -4, 0 },
			w = { 6, 0, 0 },
			ls = { 40, 0, -20 },
			le = { 60, 0, 0 },
			rs = { 40, 0, 20 },
			re = { 60, 0, 0 },
			n = { 0, 0, 0 },
		})
		p({
			t = v2.wave + 0.14,
			y = -1,
			tl = { 16, 0 },
			w = { -8, 0, 0 },
			ls = { 92, 0, 8 },
			le = { 92, 0, 0 },
			rs = { 92, 0, -8 },
			re = { 92, 0, 0 },
			gl = 1,
			z = -1.2,
			jt = 0.8,
		})
		p({ t = v2.wave + 0.4, z = 1.6, y = -1, E = { z = "stop" } })

		p({ t = v2.gate - 0.5, x = 0, z = 1.6, gl = 0, jt = 0 })
		p({
			t = v2.gate - 0.498,
			x = -75.5,
			z = 32.5,
			yw = 90,
			y = -0.3,
			st = guard,
			tl = { 4, 0 },
			w = { 0, 0, 0 },
			n = { 8, 0, 0 },
			ls = { 20, 0, -22 },
			le = { 46, 0, 0 },
			rs = { 20, 0, 22 },
			re = { 46, 0, 0 },
			lk = 0.8,
		})
		p({ t = v2.dive, y = -0.5, tl = { 9, 0 }, ls = { 86, 0, 6 }, le = { 80, 0, 0 }, n = { 4, 0, 0 }, e = "soft" })
		p({
			t = v2.shut - 0.05,
			x = -75.5,
			z = 32.5,
			yw = 90,
			y = -0.5,
			tl = { 6, 0 },
			st = guard,
			ls = { 60, 0, 0 },
			le = { 70, 0, 0 },
			rs = { 30, 0, 24 },
			re = { 50, 0, 0 },
			E = { x = "go" },
		})
		p({
			t = v2.shut + 0.1,
			ar = 1,
			fy = 1.6,
			x = -72,
			tl = { -24, 0 },
			w = { 14, 0, 0 },
			n = { 18, 0, 0 },
			ls = { 100, 0, -50 },
			le = { 20, 0, 0 },
			rs = { 100, 0, 50 },
			re = { 20, 0, 0 },
			al = { 50, -30, 70, -60, 0, 0 },
		})
		p({
			t = v2.shut + 0.42,
			ar = 0,
			fy = 0,
			x = -65.5,
			y = -1.35,
			st = lunge,
			tl = { 26, 0 },
			gl = 1,
			w = { -8, 0, 0 },
			n = { 10, 0, 0 },
			ls = { 40, 0, -50 },
			le = { 30, 0, 0 },
			rs = { 20, 0, 40 },
			re = { 40, 0, 0 },
		})
		p({
			t = v2.down + 0.25,
			gl = 0,
			x = -62.5,
			st = kneel,
			y = -1.72,
			tl = { 22, 0 },
			w = { -12, 0, 0 },
			n = { -16, 0, 0 },
			ls = { 44, 0, -10 },
			le = { 34, 0, 0 },
			rs = { 30, 0, 18 },
			re = { 70, 0, 0 },
			jt = 0.5,
			lk = 0.2,
			E = { x = "stop" },
		})
		p({ t = v2.gold + 0.1, n = { -8, 0, 0 }, lk = 0.4, jt = 0.3 })
		p({
			t = v2.land + 0.1,
			y = -1.62,
			n = { 8, 0, 0 },
			tl = { 16, 0 },
			w = { -4, 0, 0 },
			ls = { 88, 0, 6 },
			le = { 80, 0, 0 },
			lk = 1,
			jt = 0,
		})
		p({
			t = v2.f1 + 0.4,
			y = -1.55,
			tl = { 12, 0 },
			ls = { 34, 0, -14 },
			le = { 40, 0, 0 },
			n = { 12, 0, 0 },
			x = -62.5,
			st = kneel,
			e = "soft",
		})
		p({
			t = v2.f1 + 1.9,
			y = -0.1,
			tl = { 2, 0 },
			w = { 0, 0, 0 },
			n = { 6, 0, 0 },
			ls = { 4, 0, -10 },
			le = { 18, 0, 0 },
			rs = { 4, 0, 10 },
			re = { 18, 0, 0 },
			st = stand,
			e = "soft",
		})
		p({ t = v2.cut + 0.05, y = -0.1, st = stand, tl = { 2, 0 } })
		p({
			t = v2.cut + 0.22,
			y = -0.5,
			st = guard,
			tl = { 8, 0 },
			ls = { 90, 0, 6 },
			le = { 86, 0, 0 },
			w = { -4, 0, 0 },
		})
		p({
			t = v2.cut + 1.3,
			y = -0.05,
			st = stand,
			tl = { 0, 0 },
			ls = { 4, 0, -10 },
			le = { 18, 0, 0 },
			n = { 4, 0, 0 },
			w = { 2, 0, 0 },
			e = "soft",
		})
		p({ t = v2.done, x = -62.5, y = -0.05, n = { 4, 0, 0 } })

		e({
			t = t, x = 0, z = -9, fy = 900, y = -0.06, yw = 0, st = proud, tl = { 0, 0 }, w = { 4, 0, 0 },
			n = { 10, 0, 0 }, bf = 0, bk = 1, ho = 0, fr = 0, a = 90, r = 214, ev = 0, g = 0, ar = 0, gl = 0, jt = 0, sp = 0, so = 0, dg = 0,
			lk = 0,
			ls = v4.ls, le = v4.le, rs = v4.rs, re = v4.re, h = { 0, 0, 0 }, al = { 4, -8, -4, -14, -2, 2 },
			sw = { 0, 0 },
		})
		e({ t = v2.snap, n = { 14, 0, 0 }, w = { 4, 0, 0 }, yw = 0 })
		e({ t = v2.snap + 0.2, n = { 18, 0, 4 }, w = { 8, 0, 0 }, y = -0.12 })
		e({ t = v2.vey, n = { 2, 0, 0 }, w = { 4, 0, 0 }, yw = 0, lk = 0, y = -0.06 })
		e({ t = v2.vey + 0.45, n = { -4, 44, 0 }, w = { 2, 14, 0 }, yw = 20, lk = 0.4, e = "soft" })
		e({
			t = v2.reach,
			yw = 120,
			ho = 0,
			rs = { 70, 0, 40 },
			re = { 60, 0, 0 },
			w = { 2, 10, -4 },
			n = { -6, 10, 0 },
			lk = 0.8,
		})
		e({
			t = v2.reach + 0.32,
			yw = 172,
			ho = 1,
			w = { 0, -20, -8 },
			n = { -8, 4, 0 },
			ls = { 20, 0, -34 },
			le = { 50, 0, 0 },
			y = -0.16,
			bk = 1,
			lk = 1,
			E = { bk = "stop" },
		})
		e({
			t = v2.drawn,
			yw = 180,
			bk = 1,
			a = 92,
			r = 212,
			h = { 0, 0.5, 0.1 },
			w = { -8, -26, -12 },
			y = -0.24,
			E = { bk = "go" },
		})
		e({
			t = v2.drawn + 0.3,
			bk = 0,
			a = 104,
			r = 132,
			h = { 0.1, 0.7, 0 },
			w = { 6, -6, 0 },
			y = 0.02,
			E = { bk = "stop" },
		})
		e({
			t = v2.drawn + 0.72,
			a = 24,
			r = 12,
			h = { 0.1, 0.1, -0.3 },
			w = { -4, 10, 0 },
			n = { -8, 0, 0 },
			y = -0.18,
			st = guard,
			tl = { 6, 0 },
			ls = { 6, 0, -30 },
			le = { 40, 0, 0 },
			g = 0.2,
			bf = 0.5,
			e = "stop",
		})
		e({
			t = v2.v12 + 1.2,
			a = 20,
			r = 10,
			w = { -5, 12, 0 },
			n = { -10, 0, 3 },
			tl = { 8, 0 },
			z = -9,
			y = -0.2,
			E = { z = "go" },
			e = "soft",
		})
		e({ t = v2.wind - 0.35, a = 22, r = 10, z = -6.5, n = { -12, 0, 0 }, tl = { 9, 0 }, E = { z = "stop" } })
		e({
			t = v2.wind,
			a = 126,
			r = 62,
			h = { 0.1, 0.35, 0.2 },
			w = { 6, -30, 0 },
			y = -0.6,
			tl = { -4, 0 },
			g = 0.6,
			st = lunge,
			ls = { 60, 0, -40 },
			le = { 30, 0, 0 },
			e = "soft",
		})
		e({
			t = v2.swing,
			a = -48,
			r = 34,
			h = { 0, -0.1, -0.4 },
			w = { -10, 34, 0 },
			y = -1.1,
			tl = { 24, 0 },
			z = -2.5,
			g = 1,
			bf = 1,
			E = { a = "slam", w = "slam", z = "slam" },
		})
		e({ t = v2.swing + 0.5, a = -60, r = 34, y = -1.1 })
		e({ t = v2.done, y = -1.1 })

		f({
			t = t, x = -80.5, z = 32.5, fy = 60, yw = 90, y = -0.1, st = lunge, tl = { 20, 0 }, w = { 0, 0, 0 },
			n = { 0, 0, 0 }, bf = 0.8, bk = 0, ho = 1, fr = 0, a = 128, r = 90, ev = 0, g = 1, ar = 1, gl = 0, jt = 0, sp = 0, so = 0, dg = 0,
			lk = 0.3, h = { 0, 0.8, 0 },
			ls = { 20, 0, -40 }, le = { 40, 0, 0 }, rs = { 20, 0, 40 }, re = { 40, 0, 0 },
			al = { 46, -80, 10, -70, 0, 0 }, sw = { 0, 0 },
		})
		f({ t = v2.gold, fy = 60, a = 130, E = { fy = { 0, 1.7 } } })
		f({ t = v2.land - 0.02, ar = 1, fy = 1, a = 120 })
		f({
			t = v2.land,
			fy = 0,
			ar = 0,
			a = -26,
			r = 90,
			dg = 1.1,
			y = -1.6,
			tl = { 34, 0 },
			w = { -14, 0, 0 },
			h = { 0, -0.3, -0.35 },
			g = 1,
			st = lunge,
			E = { a = "slam", fy = { 1.7, 0 } },
		})
		f({
			t = v2.up - 0.15,
			a = -24,
			dg = 1.1,
			y = -1.55,
			tl = { 33, 0 },
			w = { -14, 0, 0 },
			h = { 0, -0.3, -0.35 },
			n = { -10, 0, 0 },
			g = 1,
			e = "soft",
		})
		f({
			t = v2.up + 0.5,
			dg = 0,
			a = 74,
			r = -34,
			y = -0.04,
			tl = { 0, 0 },
			w = { 2, 0, 0 },
			n = { 0, 0, 0 },
			h = { 0.3, -0.5, 0.1 },
			g = 0,
			bf = 0.3,
			st = stand,
			ls = { 4, 0, -10 },
			le = { 18, 0, 0 },
			e = "soft",
		})
		f({ t = v2.f1 + 0.6, n = { 0, 34, 0 }, w = { 1, 12, 0 }, lk = 0.6, a = 74, r = -34, e = "soft" })
		f({ t = v2.f1 + 1.4, n = { 0, 0, 0 }, w = { 2, 0, 0 }, lk = 0.1, e = "soft" })
		f({ t = v2.cut0, a = 74, r = -34, y = -0.06, x = -80.5, E = { x = "go" }, h = { 0.3, -0.5, 0.1 } })
		f({
			t = v2.cut - 0.16,
			x = -82.1,
			a = 132,
			r = 60,
			h = { 0, 0.82, 0.15 },
			w = { 12, -14, 0 },
			y = -0.35,
			tl = { -8, 0 },
			g = 1,
			st = lunge,
			ls = { 60, 0, -30 },
			le = { 40, 0, 0 },
			e = "soft",
		})
		f({
			t = v2.cut,
			x = -84.7,
			a = -34,
			r = 74,
			h = { 0, -0.2, -0.4 },
			w = { -14, 12, 0 },
			y = -1.2,
			tl = { 28, 0 },
			E = { a = "slam", x = "stop", w = "slam" },
		})
		f({ t = v2.cut + 0.45, a = -30, y = -1.1, tl = { 24, 0 } })
		f({
			t = v2.go - 0.05,
			x = -84.7,
			a = 74,
			r = -34,
			y = -0.05,
			tl = { 4, 0 },
			w = { 0, 0, 0 },
			h = { 0.3, -0.5, 0.1 },
			g = 0,
			bf = 0.3,
			st = stand,
			ls = { 6, 0, -10 },
			le = { 20, 0, 0 },
			E = { x = "go" },
			e = "soft",
		})

		f({ t = v2.go + 0.35, ls = { -14, 0, -10 }, tl = { 6, 0 } })

		f({ t = v2.go + 0.7, ls = { 16, 0, -10 } })
		f({ t = v2.gone, x = -93, ls = { -10, 0, -10 }, tl = { 6, 0 } })
		f({ t = v2.done, x = -95.8 })

		local warp = { { 0, 1 } }
		local function slow(p4: number, value: number?)
			if p4 > 0 then
				table.insert(warp, { p4, 0.07 })
				table.insert(warp, { p4 + 0.007, value or 1 })
			end
		end
		slow(v2.hit)
		slow(v2.shut)
		slow(v2.land)
		slow(v2.cut)

		local cues = {
			{ 0, "spearHold" }, { v2.throw - 0.75, "windup" }, { v2.throw, "loose" }, { v2.hit, "stuck" },
			{ v2.quake, "shiver", 0.6 }, { v2.leak, "leak" }, { v2.leak + 0.55, "shiver", 1.1 }, { v2.wave, "wave" },
			{ v2.rush, "rush", v2.gate - v2.rush }, { v2.gate, "gateBeat", 1 }, { v2.gate + 0.62, "gateBeat", 2 },
			{ v2.dive - 0.5, "gateBeat", 3 }, { v2.dive, "dive" }, { v2.void, "other" }, { v2.snap, "snapped" },
			{ v2.reach - 0.1, "omenE" }, { v2.drawn - 0.02, "steelE" }, { v2.drawn + 0.72, "pointE" },
			{ v2.v12, "say", "V12" }, { v2.wind, "gatherE" }, { v2.swing - 0.12, "swing", "E", 2 },
			{ v2.shut, "slamGate" }, { v2.down, "hollow" },
			{ v2.gold, "goldFall" }, { v2.land, "landF" }, { v2.cut0 + 0.1, "gatherF" },
			{ v2.cut - 0.1, "swing", "P", 2 }, { v2.cut, "cutChain" }, { v2.go + 0.55, "suckIn" }, { v2.gone, "goneF" },
			{ v2.title, "unlocked" },
			{ v2.void - 0.02, "vis", "E", true }, { v2.void - 0.01, "vis", "swE", true },
			{ v2.shut, "vis", "E", false }, { v2.shut + 0.001, "vis", "swE", false },
			{ v2.gold - 0.05, "vis", "F", true }, { v2.gold - 0.04, "vis", "swG", true },
			{ v2.gone + 0.05, "vis", "F", false }, { v2.gone + 0.051, "vis", "swG", false },
			{ v2.void - 0.03, "vis", "P", false }, { v2.shut - 0.02, "vis", "P", true },
		}
		table.sort(cues, function(a, b) return a[1] < b[1] end)
		if swE then
			for i = #cues, 1, -1 do
				if cues[i][1] < -0.45 and cues[i][2] ~= "vis" then table.remove(cues, i) end
			end
			for _, cue in ipairs(cues) do
				if cue[1] < 0 then cue[1] = 0 end
			end
			table.insert(cues, 1, { 0, "other" })
		end

		local functions = {}
		local fn

		function functions.spearHold(self)
			local m = self.m
			local character = game:GetService("Players").LocalPlayer.Character
			local equippedSpear = character and character:FindFirstChild("EquippedSpear")
			local spearHandle = equippedSpear
				and (equippedSpear:FindFirstChild("SpearHandle", true) or equippedSpear.PrimaryPart)
			if not spearHandle or not spearHandle:IsA("BasePart") then return end
			local lastSpear = equippedSpear:Clone()
			lastSpear.Name = "LastSpear"
			local child = lastSpear:FindFirstChild(spearHandle.Name, true)
			local tip_Att = child:FindFirstChild("Tip_Att", true)
			local butt_Att = child:FindFirstChild("Butt_Att", true)
			local midpointZ = if tip_Att and butt_Att then (tip_Att.Position.Z + butt_Att.Position.Z) / 2 else 0
			local half = if tip_Att and butt_Att then math.abs(tip_Att.Position.Z - butt_Att.Position.Z) / 2 else 3
			local list = {}
			for _, descendant in ipairs(lastSpear:GetDescendants()) do
				if
					descendant:IsA("LuaSourceContainer")
					or descendant:IsA("JointInstance")
					or descendant:IsA("Constraint")
					or descendant:IsA("WeldConstraint")
					or descendant:IsA("Sound")
				then
					descendant:Destroy()
				elseif descendant:IsA("BasePart") then
					descendant.Anchored = true
					descendant.CanCollide = false
					descendant.CanQuery = false
					descendant.CanTouch = false
					descendant.CastShadow = false
					descendant.LocalTransparencyModifier = 0
					table.insert(list, {
						descendant,
						newCFrame(0, 0, -midpointZ) * child.CFrame:ToObjectSpace(descendant.CFrame),
					})
				elseif descendant:IsA("Decal") then
					descendant.LocalTransparencyModifier = 0
				end
			end
			lastSpear.Parent = self.folder
			local spear = { half = half }
			function spear.set(cframe)
				for _, item in ipairs(list) do
					item[1].CFrame = cframe * item[2]
				end
			end
			function spear.vis(flag)
				for _, item in ipairs(list) do
					item[1].LocalTransparencyModifier = if flag then 0 else 1
				end
			end
			self.spear = spear
			local position, t
			self:each(function(_): boolean
				if m.t > v2.rush + 0.4 then
					spear.vis(false)
					return true
				end

				local vector3 = Vector3.new(0, 14.3, -43.6)

				if spear.fly then
					if not position then
						position = m.P.A.cf.RightHand.Position
						t = m.t
					end
					local alpha = clamp((m.t - t) / (v2.hit - t), 0, 1)
					local position2 = position:Lerp(vector3, alpha) + newVector3(0, alpha * 3.2 * (1 - alpha), 0)
					local target = position:Lerp(vector3, alpha + 0.02)
						+ newVector3(0, (alpha + 0.02) * 3.2 * (0.98 - alpha), 0)
					local cframe = CFrame.lookAt(position2, target)
					if alpha >= 1 then
						local shake = self.set.first and self.set.first.shake or 0
						spear.set(
							CFrame.lookAt(vector3, vector3 + Vector3.new(0, -0.12, -1))
								* newCFrame(0, 0, spear.half * 0.55)
								* CFrame.Angles(0.05 * shake * sin(m.t * 61), 0.05 * shake * sin(m.t * 53), 0)
						)
					else
						spear.set(cframe * CFrame.Angles(0, 0, alpha * 9))
						FxKit.Burst(self.folder, newCFrame(position2), {
							{ "streak", 2, { c = result, l = result3, s = 0.8, sp = 0.3 } },
							{ "spark", 2, { c = result2, l = result3, s = 0.7, sp = 0.4 } },
						}, { life = 1 })
					end
					return false
				end
				local rightHand = m.P.A.cf.RightHand
				local f2 = m.P.F
				local direction = (vector3 - rightHand.Position).Unit
				local unit = (f2.LookVector + Vector3.new(0, 0.55, 0)).Unit
				local smoothed = smooth((m.t - 0.45) / 0.7)
				spear.set(
					CFrame.lookAlong(rightHand.Position, unit:Lerp(direction, smoothed).Unit) * newCFrame(0, 0, 0.2)
				)
				return false
			end)
		end
		function functions.windup(p4)
			p4.snd:own("charge", 0.4, 1.35)
			p4.m.cam:punch(-0.05)
		end
		function functions.loose(self)
			if self.spear then self.spear.fly = true end
			self.fx:ringAir(self.m.P.A.cf.RightHand.Position, Vector3.new(0, 0, -1), 5, result3, 0.3, 2.6)
			self.snd:own("lunge", 1, 1.15)
			self.snd:own("swingBig", 1, 1.1)
			self.m.cam:shake(0.35)
		end
		local function first()
			return Vector3.new(0, 13.4, -47)
		end
		function functions.stuck(object)
			local sum = first() + Vector3.new(0, 0.9, 3.4)
			local setFirst = object.set.first
			if setFirst then setFirst.shake = 1.2 end
			object.fx:flash(0.7)
			object.fx:light(sum, result3, 30, 5, 0.5)
			object:burst(sum, {
				{ "spike", 2, { s = 1, l = result3 } },
				{ "streak", 20, { c = result2, l = result3, s = 1.1, sp = 1 } },
				{ "rock", 12, { c = fromRGB(60, 50, 84), s = 0.8 } },
				{ "spark", 26, { c = result2, l = result3 } },
			})
			object.fx:ringAir(sum, Vector3.zAxis, 9, result3, 0.35, 2.6)
			object.m.cam:shake(0.9)
			object.m.cam:punch(0.08)
			object.snd:own("heavy", 1, 0.85)
			object.snd:own("crash", 0.9, 1.15)
		end
		function functions.shiver(data, shake)
			local setFirst = data.set.first
			if setFirst then
				setFirst.shake = shake
				setFirst.hold = true
			end
			data.snd:own("strain", 0.7 * shake, 0.75)
			data.snd:own("land", 0.7 * shake, 0.6)
			data.m.cam:shake(0.35 * shake)
		end
		function functions.leak(object)
			local setFirst = object.set.first
			if setFirst then
				setFirst.leak = 0
				setFirst.shake = 1
			end
			local vector = first()
			object.snd:own("wakeE", 0.9, 0.7)
			object.snd:own("rift", 0.6, 0.8)
			object.fx:dim(0.16, 0.8)
			object.fx:light(vector + Vector3.new(0, 0, 4), color, 34, 5, 1.6)
			object:burst(vector, {
				{ "wisp", 16, { c = color, l = result, s = 1.2, sp = 0.9 } },
				{ "bolt", 5, { c = result, s = 1.1 } },
				{ "spark", 24, { c = color, l = result } },
			}, { size = Vector3.new(6, 8, 6) })
		end
		function functions.wave(object)
			local vector = first()
			local position = newVector3(vector.X, 8.3, vector.Z)
			local setFirst = object.set.first
			if setFirst then
				setFirst.shake = 2
				setFirst.burst = true
			end
			object.fx:flash(1)
			object.fx:light(vector, result, 60, 9, 1)
			for i = 0, 2 do
				task.delay(i * 0.1, function()
					if object.live then
						FxKit.Shock(object.folder, newCFrame(position), {
							c = if i == 1 then result else color,
							r0 = 3,
							r = 110 - i * 24,
							dur = 1.3,
							b = 4,
						})
					end
				end)
			end
			FxKit.Pillar(object.folder, position, { c = color, l = result, h = 130, w = 9, dur = 1.6 })
			object:burst(vector, {
				{ "hit", 1, { s = 2 } },
				{ "streak", 50, { c = color, l = result, s = 2, sp = 1.8 } },
				{ "shard", 24, { c = color, l = result, s = 1.4, sp = 1.4 } },
				{ "wisp", 18, { c = color, l = result, s = 1.8, sp = 1.4 } },
			})
			object.m.cam:shake(1.4)
			object.m.cam:punch(0.12 * (object.m.calm or 1))
			object.snd:own("blast", 1.3, 0.8)
			object.snd:own("boom", 1.2, 0.8)
		end

		function functions.rush(object, _)
			local instance = FxKit.Host(object.folder, newCFrame(fn(v2.rush)), Vector3.new(6, 6, 6))
			local result4 = FxKit.Emit(instance, "streak", { c = color, l = result, rate = 150, s = 3, sp = 1.2 })
			local result5 = FxKit.Emit(instance, "wisp", { c = color, l = result, rate = 60, s = 3, sp = 1 })
			local result6 = FxKit.Emit(instance, "bolt", { c = result, rate = 16, s = 3 })
			local pointLight = Instance.new("PointLight")
			pointLight.Color = color
			pointLight.Range = 60
			pointLight.Brightness = 6
			pointLight.Shadows = false
			pointLight.Parent = instance
			local positions = {}
			local zones = Workspace:FindFirstChild("Zones")
			for _, instance2 in ipairs(zones and zones:GetChildren() or {}) do
				local decorEggs = instance2:FindFirstChild("DecorEggs")
				for _, model in ipairs(decorEggs and decorEggs:GetChildren() or {}) do
					if model:IsA("Model") then
						local position = model:GetPivot().Position
						if position.Z > -1150 and position.Z < -20 then
							table.insert(positions, position)
						end
					end
				end
			end
			table.sort(positions, function(a, b) return a.Z < b.Z end)
			local i = 1
			local z = -1150
			object.snd:own("rift", 1, 0.7)
			object.snd:own("sweep", 1, 0.7)
			object.fx:dim(0.1, 0.4)
			object:each(function(): boolean
				local m = object.m
				local position = fn(m.t)
				instance.CFrame = newCFrame(position)
				if position.Z - z > 120 then
					z = position.Z
					FxKit.Shock(object.folder, newCFrame(position - Vector3.new(0, 11.4, 0)), {
						c = color,
						r0 = 4,
						r = 46,
						dur = 0.7,
						b = 3.4,
					})
				end
				local count = 0
				while positions[i] and positions[i].Z < position.Z and count < 3 do
					count += 1
					if i % 2 == 0 or #positions < 30 then
						FxKit.Burst(object.folder, newCFrame(positions[i] + Vector3.new(0, 3, 0)), {
							{ "bolt", 2, { c = result, s = 1.6 } },
							{ "wisp", 4, { c = color, l = result, s = 1.2 } },
						}, { life = 1.2 })
					end
					i += 1
				end
				if m.t >= v2.gate then
					result4.Enabled, result5.Enabled, result6.Enabled, pointLight.Enabled = false, false, false, false
					task.delay(1.2, function() instance:Destroy() end)
					return true
				end
				return false
			end)
		end
		local function portal(): Instance?
			local map = Workspace:FindFirstChild("Map")
			local lobby = map and map:FindFirstChild("Lobby")
			return lobby and lobby:FindFirstChild("CorruptionPortal")
		end
		function functions.gateBeat(object, p4)
			local instance = portal()
			if instance then instance:SetAttribute("Force", 0.45 + 0.25 * p4) end
			GateChains.Pull(0.4 * p4)

			FxKit.Shock(object.folder, newCFrame(Vector3.new(-86.8, 8.35, 32.5)), {
				c = color,
				r0 = 2,
				r = 22 + 8 * p4,
				dur = 0.8,
				b = 2 + 0.8 * p4,
			})
			object.snd:own("land", 1, 0.6 + 0.06 * p4)
			object.snd:own("strain", 0.4 * p4, 0.8)
			object.m.cam:shake(0.25 * p4)
			object:burst(Vector3.new(-89.8, 18, 32.5), {
				{ "bolt", 2 * p4, { c = result, s = 1.6 } },
				{ "wisp", 5 * p4, { c = color, l = result, s = 1.6 } },
			}, { size = Vector3.new(1, 12, 8) })
		end
		function functions.dive(self)
			self.snd:own("rift", 1.1, 0.95)
			self.snd:own("sweep", 1, 0.9)
			self.m.cam:shake(0.5)
			self.cover = 0
		end
		function functions.other(data)
			local egg = data.set.egg
			if egg then egg.on, egg.seen = true, 1 end
			data.fx:dim(0, 0.1)
			data.snd:own("strain", 0.45, 0.5)
			data.snd:own("sealE", 0.6, 0.5)
		end
		function functions.snapped(object)
			local egg = object.set.egg
			local vector = stage * v.EGG
			local sum = vector + Vector3.new(10.5, -2, 8)
			if egg then
				egg.shake = 1.1
				if egg.l then egg.l.Brightness = 2.4 end
			end
			object.fx:light(sum, result3, 50, 7, 0.9)
			object:burst(sum, {
				{ "spike", 2, { s = 1.6, l = result3 } },
				{ "streak", 26, { c = result2, l = result3, s = 1.5, sp = 1.4 } },
				{ "rock", 34, { c = fromRGB(74, 66, 96), s = 1.6, sp = 1.3 } },
				{ "spark", 40, { c = result2, l = result3, sp = 1.3 } },
			})
			object.fx:ringAir(sum, Vector3.new(0.6, 0, 1).Unit, 18, result3, 0.5, 2.8)
			object.m.cam:shake(1)
			object.m.cam:punch(0.06)
			object.snd:own("crash", 1.2, 0.85)
			object.snd:own("heavy", 1, 0.6)
			object.snd:own("boom", 0.7, 0.8)
			if object.set.whip then object.set.whip.t = 0 end
		end
		function functions.omenE(p4)
			p4.snd:own("strain", 0.35, 1)
		end
		function functions.steelE(p4)
			p4.snd:own("drawE", 1.2, 0.94)
		end
		function functions.pointE(data)
			data.fx:charge("E", 1)
			data.fx:aura("E", true)
			data.snd:own("wakeE", 1, 0.95)
			data.fx:light(data.m.E.sword.Position, color, 26, 4, 0.7)
			data.m.cam:shake(0.3)
		end
		function functions.gatherE(p4)
			p4.snd:own("charge", 0.5, 1.4)
		end
		function functions.slamGate(object)
			object.fx:flash(1.2)
			local instance = portal()
			if instance then
				instance:SetAttribute("Force", 0)
				instance:SetAttribute("Blast", os.clock())
			end
			GateChains.Pull(1)

			object:burst(Vector3.new(-88.8, 18, 32.5), {
				{ "hit", 1, { s = 2.6 } },
				{ "cut", 1, { s = 2, c = color, l = result } },
				{ "streak", 60, { c = color, l = result, s = 2.4, sp = 2 } },
				{ "shard", 30, { c = color, l = result, s = 1.6, sp = 1.7 } },
				{ "spark", 50, { c = color, l = result, sp = 1.8 } },
			})
			FxKit.Slash(object.folder, CFrame.fromMatrix(Vector3.new(-88.8, 18, 32.5), Vector3.zAxis, Vector3.xAxis), {
				r = 13,
				c = color,
				l = result,
				dur = 0.34,
			})
			object.fx:ringAir(Vector3.new(-88.8, 18, 32.5), Vector3.xAxis, 30, result, 0.7, 3.4)
			FxKit.Shock(object.folder, newCFrame(Vector3.new(-86.8, 8.35, 32.5)), {
				c = color,
				r0 = 3,
				r = 60,
				dur = 0.9,
				b = 4,
			})
			object.m.cam:shake(1.6)
			object.m.cam:punch(0.15 * (object.m.calm or 1))
			object.snd:own("blast", 1.4, 0.9)
			object.snd:own("slam", 1.2, 0.85)
			object.snd:own("first", 1, 0.8)
			object.snd:own("shut", 1, 0.9)
		end
		function functions.hollow(data)
			if data.music then data.music:cue("still", 0.4) end
			GateChains.Pull(0)
			data.fx:dim(0.14, 0.6)
			data.snd:own("land", 0.7, 0.7)
			data.fx:dust(data.m.P.F.Position - Vector3.new(0, 2.6, 0), 1, 10)
		end
		function functions.goldFall(data)
			data.fx:charge("G", 1)
			data.fx:aura("G", true)
			data.fx:dim(0, 0.5)

			FxKit.Pillar(data.folder, Vector3.new(-80.5, 8, 32.5), {
				c = result2,
				l = result3,
				h = 160,
				w = 7,
				dur = 0.9,
			})
			data.snd:own("lunge", 1.1, 0.9)
			data.snd:own("lift", 1, 1.05)
		end
		function functions.landF(object)
			local vector3 = Vector3.new(-82.5, 8.2, 32.5)

			object.fx:flash(0.55)
			object.fx:light(vector3 + Vector3.new(0, 4, 0), result2, 50, 7, 0.9)
			object:burst(vector3 + Vector3.new(0, 0.6, 0), {
				{ "hit", 1, { s = 1.7 } },
				{ "streak", 40, { c = result2, l = result3, s = 1.7, sp = 1.5 } },
				{ "rock", 24, { c = fromRGB(90, 66, 44), s = 1.1, sp = 1.1 } },
				{ "puff", 14, { s = 1.4, sp = 1.6 } },
				{ "spark", 40, { c = result2, l = result3, sp = 1.4 } },
			})
			FxKit.Crack(object.folder, newCFrame(vector3), { c = result2, r = 9, hold = 5, fade = 1.5, cool = 0.6 })
			FxKit.Shock(object.folder, newCFrame(vector3 + Vector3.new(0, 0.15, 0)), {
				c = result2,
				r0 = 2,
				r = 34,
				dur = 0.6,
				b = 3.4,
			})
			object.m.cam:shake(1.3)
			object.m.cam:punch(0.11 * (object.m.calm or 1))
			object.snd:own("slam", 1.3, 1)
			object.snd:own("boom", 1, 1)
			object.snd:own("wakeP", 1, 1)
			if object.music then object.music:cue("wall", 0.72) end
		end
		function functions.gatherF(object)
			object.snd:own("charge", 0.6, 1.25)
			local instance = FxKit.Host(object.folder, object.m.F.sword * newCFrame(0, 4, 0), Vector3.new(6, 8, 6))
			local result = FxKit.Emit(instance, "streak", {
				c = result2,
				l = result3,
				rate = 90,
				shape = "Sphere",
				inward = true,
				surface = true,
				sp = 0.5,
			})
			object:each(function(): boolean
				if instance.Parent then instance.CFrame = object.m.F.sword * newCFrame(0, 4, 0) end
				return object.m.t > v2.cut
			end)
			task.delay(0.62, function()
				result.Enabled = false
				task.delay(1, function() instance:Destroy() end)
			end)
		end
		function functions.cutChain(object)
			GateChains.Break("last", 1.25)
			Workspace:SetAttribute("GateHeld", nil)
			local instance = portal()
			if instance then instance:SetAttribute("Force", 0) end

			object.fx:flash(0.8)
			object.fx:light(Vector3.new(-87.8, 18, 32.5), result3, 46, 5, 1)
			FxKit.Slash(
				object.folder,
				CFrame.fromMatrix(Vector3.new(-86.8, 18, 32.5), Vector3.new(0, 0.55, 0.83), Vector3.xAxis),
				{ r = 14, c = result2, l = result3, dur = 0.36 }
			)
			object:burst(Vector3.new(-87.8, 18, 32.5), {
				{ "hit", 1, { s = 2 } },
				{ "streak", 70, { c = result2, l = result3, s = 2.4, sp = 2 } },
				{ "glass", 30, { c = color, l = result, s = 1.8, sp = 1.6 } },
				{ "spark", 60, { c = result2, l = result3, sp = 1.8 } },
				{ "wisp", 16, { c = color, l = result, s = 2, sp = 1.4 } },
			})
			object.fx:ringAir(Vector3.new(-87.8, 18, 32.5), Vector3.xAxis, 34, result3, 0.8, 3.6)
			FxKit.Shock(object.folder, newCFrame(Vector3.new(-86.8, 8.35, 32.5)), {
				c = result2,
				r0 = 3,
				r = 70,
				dur = 1,
				b = 4,
			})
			FxKit.Pillar(object.folder, Vector3.new(-93.8, 8, 32.5), {
				c = color,
				l = result,
				h = 220,
				w = 15,
				dur = 2.6,
			})
			object.m.cam:shake(1.6)
			object.m.cam:punch(0.15 * (object.m.calm or 1))
			object.snd:own("blast", 1.3, 1)
			object.snd:own("crash", 1.3, 0.95)
			object.snd:own("first", 1.1, 0.95)
			object.snd:own("boom", 1.1, 0.9)
			object.snd:own("rift", 0.9, 0.9)
		end
		function functions.suckIn(p4)
			p4.snd:own("sweep", 0.9, 0.9)
		end
		function functions.goneF(object)
			object:burst(Vector3.new(-90.3, 13, 32.5), {
				{ "wisp", 14, { c = color, l = result, s = 1.4 } },
				{ "spark", 24, { c = result2, l = result3 } },
				{ "glint", 5, { c = result3, s = 1.2 } },
			})
			object.fx:ringAir(Vector3.new(-90.3, 13, 32.5), Vector3.xAxis, 10, result, 0.5, 2.6)
			object.fx:light(Vector3.new(-90.3, 13, 32.5), result, 26, 4, 0.6)
			object.fx:aura("G", false)
			object.snd:own("shut", 0.8, 1.15)
		end
		function functions.unlocked()
			game:GetService("Players").LocalPlayer:SetAttribute("RealmCard", "unlocked")
		end

		local function way(x)
			if x <= 1156 then
				local z = -1150 + x
				local clamped = clamp((6 - z) / 90, 0, 1)
				return (newVector3(
					sin(z / 90) * 9 * clamped,
					math.max(8, -0.1634 * z) + 12 + sin(z / 130) * 3 * clamped,
					z
				))
			end
			local alpha = (x - 1156) / 88
			local v = math.max(0, alpha - 1) * 88
			alpha = math.min(1, alpha)

			return Vector3.new(0, 0, 6)
				:Lerp(Vector3.new(0, 0, 32.5), alpha)
				:Lerp(Vector3.new(0, 0, 32.5):Lerp(Vector3.new(-77.8, 0, 32.5), alpha), alpha)
				+ newVector3(-v, 20 - 2 * alpha, 0)
		end
		local function ran(x): number
			local clamped = clamp((x - v2.rush) / (v2.gate - v2.rush), 0, 1)
			local clamped2 = math.min(1, clamped / 0.74)
			return (clamped2 * 1.25 - clamped2 ^ 3 * 0.25) * 1156 + clamp((clamped - 0.74) / 0.26, 0, 1) * 88
		end
		fn = function(p4)
			return way(ran(p4))
		end
		return {
			name = "awakening", hub = true, title = nil,
			stage = stage, dur = v2.done, E = list, P = list2, F = list3, kE = 0.62, sE = 1.27, goldF = true, warp = warp,
			vis = { P = not swE, E = swE, swE = swE, swG = false, F = false }, q = functions,
			music = { from = if swE then 20.8 - v2.shut else 20.8 - v.real(warp, v2.wave), level = 0.72 }, stream = if swE
				then { Vector3.new(-70, 12, 32) }
				else {
					Vector3.new(0, 12, -20),
					Vector3.new(0, 80, -420),
					Vector3.new(0, 158, -900),
					Vector3.new(0, 196, -1150),
					Vector3.new(-70, 12, 32),
				},
			keys = { E = { fromRGB(196, 140, 255), 1.6, fromRGB(120, 60, 255), 1.4 } }, hits = {}, gates = {}, cues = cues,
			look = function(p4, p5)
				local position = p4.camOut and p4.camOut.Position
				if p5 < v2.gate - 0.5 then
					return position, first()
				end
				if p5 > v2.gold and p5 < v2.gone then
					return position, Vector3.new(-80.5, 13, 32.5)
				end

				return position, Vector3.new(-91.8, 17, 32.5)
			end,
			lookF = function(p4, p5)
				if p5 > v2.f1 + 0.3 and p5 < v2.f1 + 1.25 then return p4.chest(p4.P) end
				return Vector3.new(-91.8, 16, 32.5)
			end,
			build = function(parent, instance)
				local v5 = {}
				local egg = instance:FindFirstChild("Egg")
				local function solid(size, cframe, color, material)
					local part = Instance.new("Part")
					part.Anchored = true
					part.CanCollide = false
					part.CanQuery = false
					part.CanTouch = false
					part.CastShadow = false
					part.Size = size
					part.CFrame = cframe
					part.Color = color
					part.Material = material
					part.Parent = parent
					return part
				end

				local vector = stage * Vector3.new(0, 900, 0)
				for _, v6 in ipairs({
					{ Vector3.new(4, 240, 260), Vector3.new(-110, 40, 0) },
					{ Vector3.new(4, 240, 260), Vector3.new(110, 40, 0) },
					{ Vector3.new(260, 240, 4), Vector3.new(0, 40, -120) },
					{ Vector3.new(260, 240, 4), Vector3.new(0, 40, 90) },
					{ Vector3.new(260, 4, 260), Vector3.new(0, -60, 0) },
					{ Vector3.new(260, 4, 260), Vector3.new(0, 150, 0) },
				}) do
					solid(v6[1], newCFrame(vector + v6[2]), fromRGB(6, 3, 12), Enum.Material.Neon)
				end
				local function disc(p4, x, p5, color, material)
					solid(
						newVector3(x, p4 * 2, p4 * 2),
						newCFrame(vector + newVector3(0, p5 - x / 2, -14)) * CFrame.Angles(0, 0, math.rad(90)),
						color,
						material
					).Shape = Enum.PartType.Cylinder
				end
				local color2 = fromRGB(44, 38, 66)
				local slate = Enum.Material.Slate
				solid(
					Vector3.new(1.4, 48, 48),
					newCFrame(vector + Vector3.new(0, -0.7, -14)) * CFrame.Angles(0, 0, math.rad(90)),
					color2,
					slate
				).Shape = Enum.PartType.Cylinder
				local color3 = fromRGB(150, 108, 58)
				local metal = Enum.Material.Metal
				solid(
					Vector3.new(1, 50.4, 50.4),
					newCFrame(vector + Vector3.new(0, -0.85, -14)) * CFrame.Angles(0, 0, math.rad(90)),
					color3,
					metal
				).Shape = Enum.PartType.Cylinder
				local color4 = fromRGB(22, 18, 36)
				local materialSlate = Enum.Material.Slate
				solid(
					Vector3.new(5, 44, 44),
					newCFrame(vector + Vector3.new(0, -3.8, -14)) * CFrame.Angles(0, 0, math.rad(90)),
					color4,
					materialSlate
				).Shape = Enum.PartType.Cylinder
				local color5 = fromRGB(150, 108, 58)
				local materialMetal = Enum.Material.Metal
				solid(
					Vector3.new(0.12, 19.2, 19.2),
					newCFrame(vector + Vector3.new(0, -0.01, -14)) * CFrame.Angles(0, 0, math.rad(90)),
					color5,
					materialMetal
				).Shape = Enum.PartType.Cylinder
				local color6 = fromRGB(36, 30, 58)
				local slate2 = Enum.Material.Slate
				solid(
					Vector3.new(0.14, 18.2, 18.2),
					newCFrame(vector + Vector3.new(0, 0, -14)) * CFrame.Angles(0, 0, math.rad(90)),
					color6,
					slate2
				).Shape = Enum.PartType.Cylinder

				if egg then
					local eggClone = egg:Clone()
					local list = {}
					for _, part in ipairs(eggClone:GetChildren()) do
						if part:IsA("BasePart") then
							part.Anchored = true
							part.CanCollide = false
							part.CanQuery = false
							part.CanTouch = false
							part.CastShadow = false
							local rel = part:GetAttribute("Rel")
							list[part.Name] = { p = part, rel = if typeof(rel) == "CFrame" then rel else newCFrame() }
							part.LocalTransparencyModifier = 1
						end
					end
					eggClone.Parent = parent
					v5.egg = {
						model = eggClone,
						list = list,
						at = stage * v.EGG,
						shake = 0,
						t = 0,
						seen = 0,
						show = { Shell = true, Gold = true, Chain = true, Core = true },
					}
					local host = FxKit.Host(parent, newCFrame(stage * v.EGG), Vector3.new(22, 26, 22))
					FxKit.Emit(host, "mote", {
						c = result2,
						l = result3,
						rate = 18,
						shape = "Sphere",
						surface = true,
						s = 1.4,
					})
					local pointLight = Instance.new("PointLight")
					pointLight.Color = fromRGB(196, 140, 255)
					pointLight.Range = 56
					pointLight.Brightness = 1.5
					pointLight.Shadows = false
					pointLight.Parent = host
					v5.egg.l = pointLight
					local spotLight = Instance.new("SpotLight")
					local color7 = fromRGB(190, 140, 255)
					local back = Enum.NormalId.Back
					spotLight.Color = color7
					spotLight.Range = 60
					spotLight.Brightness = 5
					spotLight.Angle = 100
					spotLight.Face = back
					spotLight.Shadows = false
					spotLight.Parent = host
					local host2 = FxKit.Host(
						parent,
						CFrame.lookAt(vector + Vector3.new(9, 10, 14), vector + Vector3.new(0, 4, -9)),
						Vector3.one
					)
					local spotLight2 = Instance.new("SpotLight")
					spotLight2.Color = fromRGB(214, 196, 255)
					spotLight2.Range = 46
					spotLight2.Brightness = 6.5
					spotLight2.Angle = 60
					spotLight2.Shadows = false
					spotLight2.Parent = host2

					for i, x in ipairs({ -15, 15 }) do
						local host3 = FxKit.Host(
							parent,
							CFrame.lookAt(vector + newVector3(x, 9, -20), vector + Vector3.new(0, 4, -8)),
							Vector3.one
						)
						local spotLight3 = Instance.new("SpotLight")
						spotLight3.Color = if i == 1 then fromRGB(150, 84, 255) else fromRGB(208, 160, 255)
						spotLight3.Range = 34
						spotLight3.Brightness = 9
						spotLight3.Angle = 70
						spotLight3.Shadows = false
						spotLight3.Parent = host3
					end
					local part = solid(
						Vector3.new(230, 230, 0.4),
						newCFrame(vector + Vector3.new(0, 22, -112)),
						fromRGB(6, 3, 12),
						Enum.Material.Neon
					)
					part.Transparency = 1
					local dusk = Instance.new("SurfaceGui")
					dusk.Name = "Dusk"
					dusk.Face = Enum.NormalId.Back
					dusk.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
					dusk.CanvasSize = Vector2.new(512, 512)
					dusk.LightInfluence = 0
					dusk.Brightness = 1
					dusk.MaxDistance = 1000
					dusk.Parent = part
					local imageLabel = Instance.new("ImageLabel")
					imageLabel.BackgroundTransparency = 1
					imageLabel.Size = UDim2.fromScale(1, 1)
					imageLabel.Image = "rbxassetid://85920549675936"
					imageLabel.ImageColor3 = fromRGB(92, 40, 190)
					imageLabel.ImageTransparency = 0.25
					imageLabel.Parent = dusk
					v5.dusk = imageLabel
					if not swE then
						local eggClone2 = egg:Clone()
						local list4 = {}

						for _, part2 in ipairs(eggClone2:GetChildren()) do
							if part2:IsA("BasePart") then
								if part2.Name == "Chain" or part2.Name == "Eyes" or part2.Name == "Root" then
									part2:Destroy()
								else
									part2.Anchored, part2.CanCollide, part2.CanQuery, part2.CanTouch = true, false, false, false
									local rel = part2:GetAttribute("Rel")
									if typeof(rel) ~= "CFrame" then rel = newCFrame() end
									part2.Size *= 0.42
									list4[part2.Name] = {
										p = part2,
										rel = newCFrame(rel.Position * 0.42) * rel.Rotation,
									}
									if part2.Name:find("Crack") then
										part2.Color = color
										part2.LocalTransparencyModifier = 1
									end
								end
							end
						end
						eggClone2.Parent = parent
						v5.first = { model = eggClone2, list = list4, shake = 0, t = 0 }
					end
				end
				return v5
			end,
			frame = function(p4, p5, amount)
				local set = p4.set
				if not set then return end
				local egg = set.egg
				if egg then
					egg.t += amount
					egg.shake = math.max(0, egg.shake - amount * 0.9)
					local shake = egg.shake
					local cframe = newCFrame(
						egg.at
							+ newVector3(
								0.5 * shake * sin(egg.t * 61),
								sin(egg.t * 0.9) * 0.5,
								0.4 * shake * sin(egg.t * 53)
							)
					)
						* CFrame.Angles(
							sin(egg.t * 0.7) * 0.02 + 0.03 * shake * sin(egg.t * 47),
							math.pi,
							sin(egg.t * 0.5) * 0.02
						)
					for k, item in pairs(egg.list) do
						item.p.CFrame = cframe * item.rel
						item.p.LocalTransparencyModifier =
							if egg.show[k] and p5.t >= v2.void - 0.1 and p5.t < v2.shut + 0.05 then 0 else 1
					end
					egg.cf = cframe
				end
				if set.dusk and egg then
					set.dusk.ImageTransparency = clamp(0.36 - 0.75 * math.noise(egg.t * 2.6, 3.3), 0.08, 0.85)
				end
				local setFirst = set.first
				if setFirst then
					setFirst.t += amount
					if not setFirst.hold then
						setFirst.shake = math.max(0, setFirst.shake - amount * 1.6)
					end
					if setFirst.leak then
						setFirst.leak = math.min(1, setFirst.leak + amount / 0.9)
					end
					local shake = setFirst.shake
					local cframe = newCFrame(
						first()
							+ newVector3(
								0.16 * shake * sin(setFirst.t * 67),
								0.06 * shake * math.abs(sin(setFirst.t * 31)),
								0.12 * shake * sin(setFirst.t * 57)
							)
					)
						* CFrame.Angles(
							0.06 * shake * sin(setFirst.t * 43),
							math.pi + 0.05 * shake * sin(setFirst.t * 39),
							0.06 * shake * sin(setFirst.t * 51)
						)
					local flag = p5.t > v2.rush + 0.3
					for k, item in pairs(setFirst.list) do
						item.p.CFrame = cframe * item.rel
						local remaining = 0
						if k:find("Crack") then
							local match = tonumber(k:match("%d")) or 1
							remaining = 1 - clamp((setFirst.leak or 0) * 3 - (match - 1), 0, 1)
						end
						item.p.LocalTransparencyModifier = if flag then 1 else remaining
					end
				end
			end,
			shots = {
				{
					t,
					function(_, p4, _, _)
						return
							W(3.4 - 0.5 * p4, 3.4 - 0.25 * p4, 7.6 - 0.6 * p4),
							Vector3.new(-0.6, 12.3, -8),
							58 - 3 * p4,
							0
					end,
				},
				{
					v2.throw - 0.62,
					function(_, p4, _, p5)
						return W(4.6 + 0.5 * p4, 2, -6.6 - 0.6 * p4), p5.P + Vector3.new(-0.2, 0.9, 0), 46 - 5 * p4, -4
					end,
				},
				{
					v2.throw + 0.03,
					function(p4, _, _, _)
						local clamped = clamp((p4 - v2.throw) / (v2.hit - v2.throw), 0, 1)
						return W(5.5, 4.2, -4 - clamped * 30), W(0, 5.6, -20 - clamped * 27), 62, -3
					end,
				},
				{
					v2.hit + 0.02,
					function(_, p4, _, _)
						return
							W(9.5 - 0.7 * p4, 3.4 + 0.2 * p4, -35 + 0.5 * p4),
							Vector3.new(0, 14, -47),
							52 - 1.5 * p4,
							0
					end,
				},
				{
					v2.leak - 0.05,
					function(_, p4, _, _)
						return
							W(-1.6 + 0.5 * p4, 4.6, -36.5 - 1.6 * p4),
							Vector3.new(0, 14.3, -47),
							46 - 3 * p4,
							5 - 4 * p4
					end,
				},
				{
					v2.wave - 0.06,
					function(_, p4, _, _)
						return W(13 + 3 * p4, 7 + 3 * p4, -18 + 8 * p4), Vector3.new(0, 15, -44), 64 + 8 * p4, 0
					end,
				},
				{
					v2.rush,
					function(p4, _, _, _)
						local result = ran(p4)
						return way(result - 34) + Vector3.new(0, 7, 0), way(result + 26) - Vector3.yAxis, 78, 0
					end,
				},
				{
					v2.gate,
					function(_, p4, _, _)
						return W(-57.8 - 3 * p4, 5 + 0.4 * p4, 37.5), Vector3.new(-91.8, 18.5, 32.5), 50 - 3 * p4, 0
					end,
				},
				{
					v2.dive - 0.12,
					function(_, p4, _, _)
						local clamped = clamp(p4 / 0.5, 0, 1)
						clamped = clamped * clamped * clamped
						return
							W(-62.3 - clamped * 28.4, clamped * 5.5 + 6, (1 - clamped) * 5 + 32.5),
							Vector3.new(-97.8, 19.2, 32.5),
							clamped * 50 + 46,
							clamped * 30
					end,
					blend = 0,
				},
				{
					v2.void,
					function(_, p4, _, _)
						return
							stage * (Vector3.new(0, 900, 0) + newVector3(-7 + 0.6 * p4, 3 + 0.25 * p4, 27 - 1.5 * p4)),
							stage * (v.EGG + Vector3.new(0, -4.5, 0)),
							58 - 1.5 * p4,
							0
					end,
				},
				{
					v2.snap - 0.04,
					function(_, p4, _, _)
						return
							stage * (v.EGG + newVector3(20 - p4, -4, 24 - 1.4 * p4)),
							stage * (v.EGG + Vector3.new(6, -2, 4)),
							50,
							-4
					end,
				},
				{
					v2.vey,
					function(_, p4, _, _)
						return
							stage * (Vector3.new(0, 900, 0) + newVector3(2.6 - 0.5 * p4, 4.6, 1.6 + 0.3 * p4)),
							stage * Vector3.new(0, 906.2, -9),
							52,
							0
					end,
				},
				{
					v2.drawn + 0.55,
					function(_, p4, _, _)
						return
							stage * (Vector3.new(0, 900, 0) + newVector3(-2.8 + 0.25 * p4, 3.9, 2.6 - 0.3 * p4)),
							stage * Vector3.new(0.2, 906.3, -9),
							48 - 1.2 * p4,
							3
					end,
				},
				{
					v2.v12 + 1.15,
					function(_, p4, _, _)
						return
							stage * Vector3.new(1, 904.9, -0.2),
							stage * Vector3.new(0.05, 904.7, -8.2),
							38 - 1.5 * p4,
							0
					end,
				},
				{
					v2.wind - 0.12,
					function(_, _, _, _)
						return stage * Vector3.new(0.4, 903.6, 4.4), stage * Vector3.new(0, 905.6, -6), 62, -4
					end,
				},
				{
					v2.shut,
					function(_, p4, _, _)
						return W(-52 + 2.2 * p4, 4.2, 22), W(-74 + 5 * smooth(p4 / 0.7), 5.2, 32.5), 58, 3
					end,
				},
				{
					v2.down + 0.15,
					function(_, p4, _, p5)
						return
							p5.P + newVector3(-5.2 + 0.3 * p4, -0.4, -4.4),
							p5.P + Vector3.new(0.2, 0.1, 0),
							48 - 2 * p4,
							0
					end,
				},
				{
					v2.gold - 0.05,
					function(_, p4, _, _)
						return W(-55.5 + 0.3 * p4, 2.7, 37.1), W(-80.5, 7.5 - 2.4 * smooth(p4 / 0.5), 32.5), 58, 0
					end,
				},
				{
					v2.f1 + 0.25,
					function(_, p4, _, _)
						return
							W(-72.9 - 0.35 * p4, 3.4 + 0.1 * p4, 26.9),
							Vector3.new(-81.5, 13.6, 32.9),
							46 - 1.2 * p4,
							0
					end,
				},
				{
					v2.cut0 - 0.05,
					function(_, p4, _, _)
						return W(-69 - 1.2 * p4, 2.2, 42), Vector3.new(-87.8, 17, 32.5), 56, 5
					end,
				},
				{
					v2.cut + 0.03,
					function(_, p4, _, _)
						return W(-52 - 0.6 * p4, 4.6 + 0.5 * p4, 35), W(-91.8, 10 + 1.2 * p4, 32.5), 58 + 2 * p4, 0
					end,
				},
			},
		}
	end
	function v.awakening()
		return scene(false)
	end
	function v.awakening_short()
		return scene(true)
	end
	return v
end