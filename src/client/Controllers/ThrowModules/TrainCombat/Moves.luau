local Moves = {}
Moves.N = 27
local function pose(options)
	local h = options.h
	local hr = options.hr
	local tr = options.tr
	local p = options.P or { 0, 0, 0 }
	local free = options.free or { -0.9, -0.3, 0.2 }
	local lp = options.LP or { 0, 0, 0 }
	return {
		h[1], h[2], h[3], hr[1], hr[2], hr[3], tr[1], tr[2], tr[3], p[1], p[2], p[3], options.dy or 0, options.dp or 0, options.lead
			or 0.42,
		options.hold or 0,
		free[1], free[2], free[3], options.high or 0, lp[1], lp[2], lp[3], options.Ldy or 0, options.Ldp or 0, options.roll
			or 0,
		options.Lroll or 0,
	}
end
Moves.pose = pose

Moves.Stance = {
	standard = {
		Left = { x = -0.5, z = 0.78, yaw = -10 },
		Right = { x = 0.42, z = -0.78, yaw = -58 },
		reach = 0.95,
		lead = 0.53,
		side = -0.45,
		maxBack = 1,
	},
	heavy = {
		Left = { x = -0.6, z = 0.78, yaw = -12 },
		Right = { x = 0.55, z = -0.7, yaw = -60 },
		reach = 0.2,
		lead = 0.76,
		side = -0.4,
		maxBack = 1.7,
		dip = 1.5,
	},
	dual = {
		Left = { x = -0.58, z = 0.55, yaw = 4 },
		Right = { x = 0.58, z = -0.55, yaw = -40 },
		reach = 0.75,
		lead = 0.8,
		side = 0,
		maxBack = 1.35,
		dip = 0.8,
	},
}
Moves.Guard = {
	standard = pose({
		h = { -0.05, -0.3, -0.1 },
		hr = { -2, -38, 0 },
		tr = { -3, -30, 0 },
		P = { 0.72, -0.02, -0.35 },
		dy = 5,
		dp = 5,
		lead = 0.45,
		hold = 1,
		free = { -0.4, 0, 0.9 },
	}),
}
Moves.Guard.heavy = pose({
	h = { 0.05, -0.34, -0.1 },
	hr = { -2, -46, 0 },
	tr = { -4, -38, 4 },
	P = { 0.9, -0.1, -0.35 },
	dy = -78,
	dp = 8,
	lead = 1,
	hold = 1,
})
Moves.Guard.dual = pose({
	h = { 0, -0.3, 0 },
	hr = { 0, -14, 0 },
	tr = { -4, -12, 0 },
	P = { 0.95, 0.05, -0.1 },
	dy = -58,
	dp = 14,
	lead = 1,
	LP = { -0.8, 0.1, 0.35 },
	Ldy = 46,
	Ldp = 16,
})

Moves.List = {}
local function add(name: string, state)
	state.name = name
	state.wind, state.contact, state.follow = pose(state.wind), pose(state.contact), pose(state.follow)
	Moves.List[name] = state
end

add("thrust", {
	tv = -0.1, tx = 0.1, k = 1, drive = 0.085, hs = 0.035, rec = 0.11, ease = 2.2,

	wind = {
		h = { 0, -0.24, -0.45 },
		hr = { 0, -46, 0 },
		tr = { 5, -34, 3 },
		P = { 0.86, 0.02, -0.9 },
		dy = 5,
		dp = 0,
		lead = 0.52,
		hold = 1,
	},
	contact = {
		h = { -0.26, -0.36, 0.78 },
		hr = { -6, -16, 0 },
		tr = { -10, -28, -1 },
		P = { 0, 0.12, 0 },
		dy = 4,
		lead = 0.53,
		hold = 1,
	},
	follow = {
		h = { -0.16, -0.28, 0.34 },
		hr = { -2, -28, 0 },
		tr = { -1, -34, 1 },
		dy = 9,
		dp = 6,
		lead = 0.5,
		hold = 1,
	},
	pull = 0.7,
	feet = { Left = { { -0.13, -0.005, 0.46, 0, 0.2 }, { 0.2, 0.36, 0, 0, 0.16 } } }, heel = 0.8,
	fx = { width = 1 },
})
add("sweepR", {
	tv = -0.35, tx = 0.35, k = 1.05, drive = 0.115, hs = 0.035, rec = 0.12, ease = 1.9,

	wind = {
		h = { 0.1, -0.3, -0.3 },
		hr = { -2, -42, 0 },
		tr = { -2, -34, 8 },
		P = { 0.86, -0.18, -1.24 },
		dy = -60,
		dp = -8,
		lead = 0.4,
		hold = 0,
		free = { -0.15, 0.4, 1.15 },
	},
	contact = {
		h = { -0.12, -0.36, 0.56 },
		hr = { -4, 10, 0 },
		tr = { -9, 14, -5 },
		P = { 0, 0.02, 0 },
		dy = 14,
		lead = 0.44,
		hold = 0,
		free = { -1.15, -0.1, -0.25 },
	},
	follow = {
		h = { -0.2, -0.26, 0.3 },
		hr = { 0, 20, 0 },
		tr = { 2, 28, -4 },
		P = { 0.55, 0.08, 1.4 },
		dy = 44,
		dp = 10,
		lead = 0.38,
		hold = 0,
		free = { -1.1, -0.2, -0.5 },
	},
	feet = { Left = { { -0.12, 0, 0.3, 0.05, 0.16 }, { 0.2, 0.36, 0, 0, 0.14 } } }, pivot = {
		Right = 26,
		Left = 10,
	}, heel = 0.9,
	fx = { width = 1, ghosts = { 0.5 }, arcs = { { side = -1, roll = -24, radius = 3.1, width = 0.85, span = 132 } } },
})

add("sweepL", {
	tv = 0.25, tx = -0.3, k = 1.05, drive = 0.115, hs = 0.035, rec = 0.12, ease = 1.9,

	wind = {
		h = { -0.2, -0.3, -0.12 },
		hr = { -2, 22, 0 },
		tr = { 2, 32, -7 },
		P = { -0.72, 0.16, 0.72 },
		dy = 112,
		dp = 6,
		lead = 0.4,
		hold = 0,
		free = { -1, -0.25, -0.6 },
	},
	contact = {
		h = { -0.6, -0.36, 0.7 },
		hr = { -4, -8, 0 },
		tr = { -9, -12, 5 },
		P = { 0, 0.24, 0 },
		dy = -5,
		lead = 0.44,
		hold = 0,
		free = { -1.35, 0.1, 0.1 },
	},
	follow = {
		h = { -0.25, -0.26, 0.22 },
		hr = { 0, -24, 0 },
		tr = { 3, -26, 6 },
		P = { 0.82, 0.2, 0.05 },
		dy = -40,
		dp = 14,
		lead = 0.36,
		hold = 0,
		free = { -1, 0.1, 0.55 },
	},
	feet = { Left = { { -0.12, 0, 0.36, -0.12, 0.16 }, { 0.18, 0.32, 0, 0, 0.14 } } },
	pivot = { Right = -8, Left = -12 }, heel = 0.8,
	fx = { width = 1, ghosts = { 0.5 }, arcs = { { side = 1, roll = 30, radius = 3.1, width = 0.85, span = 132 } } },
})

add("pierce", {
	tv = 0.3, tx = 0, k = 1.5, accent = true, drive = 0.1, hs = 0.06, rec = 0.15, ease = 2.4,

	wind = {
		h = { 0.05, -0.12, -0.62 },
		hr = { 5, -38, 0 },
		tr = { 9, -32, 4 },
		P = { 0.86, 0.82, -1.35 },
		dy = 5,
		dp = -7,
		lead = 0.36,
		hold = 0,
		free = { -0.2, 0.55, 0.85 },
		high = 1,
	},
	contact = {
		h = { -0.32, -0.5, 1.1 },
		hr = { -10, 12, 0 },
		tr = { -18, 20, -2 },
		P = { 0, 0.55, 0 },
		dy = 5,
		lead = 0.4,
		hold = 0,
		free = { -1.1, -0.05, 0.05 },
		high = 0.4,
	},
	follow = {
		h = { -0.24, -0.38, 0.75 },
		hr = { -4, -4, 0 },
		tr = { -5, 0, 1 },
		dy = 7,
		dp = 0,
		lead = 0.36,
		hold = 0.2,
		free = { -0.9, 0, 0.6 },
		high = 0.2,
	},
	pull = 0.55,
	feet = {
		Left = { { -0.3, 0, 0.86, 0, 0.42 }, { 0.2, 0.4, 0, 0, 0.2 } },
		Right = { { -0.09, 0.01, 0.34, 0, 0.12 }, { 0.24, 0.42, 0, 0, 0.12 } },
	},
	heel = 1,
	fx = { width = 1.45, lines = 4, ghosts = { 0.5, 0.78 }, fade = 0.2 },
})

add("dashR", {
	tv = 0, tx = 0.2, k = 1.15, drive = 0.08, hs = 0.03, rec = 0.1, ease = 1.7,

	wind = {
		h = { 0.1, -0.34, -0.25 },
		hr = { -6, -40, 0 },
		tr = { -6, -30, 10 },
		P = { 0.9, -0.1, -1.1 },
		dy = -70,
		dp = -4,
		lead = 0.44,
		free = { -0.3, 0.3, 0.9 },
	},
	contact = {
		h = { -0.1, -0.4, 0.55 },
		hr = { -8, 16, 0 },
		tr = { -12, 20, -6 },
		P = { 0, 0.05, 0 },
		dy = 16,
		lead = 0.44,
		free = { -1.15, 0.1, -0.4 },
	},
	follow = {
		h = { -0.2, -0.3, 0.3 },
		hr = { 0, 26, 0 },
		tr = { 0, 30, -4 },
		P = { 0.5, 0.1, 1.35 },
		dy = 55,
		dp = 10,
		lead = 0.42,
		free = { -1.1, 0, -0.5 },
	},
	fx = { width = 1.2, arcs = { { side = -1, roll = -34, radius = 3.7, width = 1.35, span = 150 } } },
})
add("dashL", {
	tv = 0.1, tx = -0.2, k = 1.15, drive = 0.08, hs = 0.03, rec = 0.1, ease = 1.7,

	wind = {
		h = { -0.2, -0.34, -0.1 },
		hr = { -6, 26, 0 },
		tr = { -4, 34, -9 },
		P = { -0.72, 0.18, 0.72 },
		dy = 116,
		dp = 6,
		lead = 0.44,
		free = { -1, -0.2, -0.6 },
	},
	contact = {
		h = { -0.6, -0.4, 0.68 },
		hr = { -8, -12, 0 },
		tr = { -12, -16, 6 },
		P = { 0, 0.25, 0 },
		dy = -6,
		lead = 0.44,
		free = { -1.3, 0.2, 0.1 },
	},
	follow = {
		h = { -0.25, -0.3, 0.25 },
		hr = { 0, -28, 0 },
		tr = { 2, -30, 6 },
		P = { 0.82, 0.2, 0.05 },
		dy = -50,
		dp = 12,
		lead = 0.42,
		free = { -1, 0.1, 0.5 },
	},
	fx = { width = 1.2, arcs = { { side = 1, roll = 38, radius = 3.7, width = 1.35, span = 150 } } },
})
add("surgeEnd", {
	tv = 0.3, tx = 0, k = 2, accent = true, drive = 0.11, hs = 0.11, rec = 0.2, ease = 2.6,

	wind = {
		h = { 0.05, 0.05, -0.75 },
		hr = { 8, -44, 0 },
		tr = { 12, -36, 4 },
		P = { 0.9, 0.95, -1.45 },
		dy = 5,
		dp = -9,
		lead = 0.4,
		free = { -0.2, 0.6, 0.9 },
		high = 1,
	},
	contact = {
		h = { -0.32, -0.55, 1.25 },
		hr = { -12, 14, 0 },
		tr = { -20, 24, -2 },
		P = { 0, 0.5, 0 },
		dy = 5,
		lead = 0.42,
		free = { -1.15, 0.1, -0.2 },
		high = 0.4,
	},
	follow = {
		h = { -0.24, -0.4, 0.8 },
		hr = { -4, -4, 0 },
		tr = { -5, 0, 1 },
		dy = 7,
		dp = 0,
		lead = 0.42,
		hold = 0.2,
		free = { -0.9, 0, 0.6 },
		high = 0.2,
	},
	pull = 0.7,
	feet = {
		Left = { { -0.2, 0, 0.9, 0, 0.4 }, { 0.26, 0.46, 0, 0, 0.2 } },
		Right = { { -0.09, 0.01, 0.4, 0, 0.12 }, { 0.3, 0.48, 0, 0, 0.12 } },
	},
	heel = 1,
	fx = {
		width = 2.3,
		lines = 6,
		ghosts = { 0.4, 0.62, 0.82 },
		fade = 0.26,
		arcs = {
			{ side = 1, roll = 46, radius = 4.6, width = 2, span = 150, fade = 0.26 },
			{ side = -1, roll = -46, radius = 4.6, width = 2, span = 150, fade = 0.26, delay = 0.035 },
		},
	},
})

Moves.Roam = { 0, 0, 0, -45, 0, 0, 0, 45 }

Moves.Surge = {
	[2] = { hits = 4, t = 0.19, t1 = 0.16, turns = { 180 }, fin = { t = 0.33, turn = 180, hop = 1.7 } },
	[3] = { hits = 6, t = 0.17, t1 = 0.135, turns = { 120 }, fin = { t = 0.36, turn = 120, hop = 2.8 } },
	[4] = { hits = 9, t = 0.15, t1 = 0.1, turns = { 180, -60 }, fin = { t = 0.4, turn = 180, hop = 3.6 } },
	[50] = {
		hits = 17,
		t = 0.09,
		t1 = 0.042,
		turns = { 180, 120, -60, 180, -120, 60 },
		fin = { t = 0.38, turn = 540, hop = 3.2 },
	},
}

local dict = {
	heavy = { dashL = { "cleaveL" }, dashR = { "cleave" }, surgeEnd = { "overhead" } },
	dual = { dashL = { "slashL", "twinCleave" }, dashR = { "slashR", "cross" }, surgeEnd = { "twinEnd" } },
}
function Moves.SurgeSteps(key: number, p: number, value: string?)
	local v = Moves.Surge[key] or Moves.Surge[4]
	local result = {}
	local v2 = p
	for i = 1, v.hits - 1 do
		local turn = v.turns[(i - 1) % #v.turns + 1]
		v2 += turn
		table.insert(result, {
			a = v2,
			t = v.t + (v.t1 - v.t) * ((i - 1) / math.max(1, v.hits - 2)),
			move = (turn > 0) == (i % 2 == 1) and "dashL" or "dashR",
			hop = 0.3,
		})
	end
	v2 += v.fin.turn
	local remainder = v2 % 360
	if remainder > 185 and remainder < 270 then
		v2 += 180 - remainder
	elseif remainder >= 270 and remainder < 355 then
		v2 += 360 - remainder
	end
	table.insert(result, { a = v2, t = v.fin.t, move = "surgeEnd", hop = v.fin.hop })
	local moves = dict[value or ""]
	if moves then
		for i, v3 in ipairs(result) do
			local moves2 = moves[v3.move]
			v3.move = moves2[(i - 1) % #moves2 + 1]
		end
	end
	return result
end

add("cleave", {
	tv = 0, tx = 0.1, k = 1.35, drive = 0.15, hs = 0.065, rec = 0.17, ease = 2.1, slash = true,

	wind = {
		h = { 0.12, -0.42, -0.2 },
		hr = { -4, -50, 0 },
		tr = { -8, -46, 9 },
		P = { 0.95, -0.25, -0.5 },
		dy = -104,
		dp = -9,
		lead = 1,
		hold = 1,
	},
	contact = {
		h = { -0.05, -0.44, 0.3 },
		hr = { -5, 6, 0 },
		tr = { -10, 14, -5 },
		P = { 0, 0, 0.95 },
		dy = -5,
		dp = 7,
		lead = 0.96,
		hold = 1,
	},
	follow = {
		h = { -0.18, -0.26, 0.05 },
		hr = { 0, 34, 0 },
		tr = { 3, 42, -8 },
		P = { -0.35, 0.55, 0.7 },
		dy = 92,
		dp = 24,
		lead = 0.96,
		hold = 1,
	},
	feet = { Left = { { -0.16, 0, 0.3, 0.05, 0.2 }, { 0.26, 0.44, 0, 0, 0.16 } } }, pivot = {
		Right = 36,
		Left = 14,
	}, heel = 1,
	fx = {
		width = 1.2,
		ghosts = { 0.4, 0.62, 0.84 },
		arcs = { { side = -1, roll = -14, radius = 5.2, width = 1.5, span = 158, fade = 0.24 } },
	},
})
add("cleaveL", {
	tv = 0.25, tx = -0.2, k = 1.35, drive = 0.15, hs = 0.065, rec = 0.17, ease = 2.1, slash = true,

	wind = {
		h = { -0.2, -0.24, -0.1 },
		hr = { -2, 34, 0 },
		tr = { 3, 46, -9 },
		P = { -0.4, 0.75, 0.55 },
		dy = 112,
		dp = 24,
		lead = 1,
		hold = 1,
	},
	contact = {
		h = { -0.2, -0.44, 0.3 },
		hr = { -5, -4, 0 },
		tr = { -11, -8, 5 },
		P = { 0, 0, 0.95 },
		dy = 5,
		dp = 1,
		lead = 0.96,
		hold = 1,
	},
	follow = {
		h = { 0.02, -0.4, 0.02 },
		hr = { -2, -40, 0 },
		tr = { -4, -40, 8 },
		P = { 0.95, -0.15, 0.1 },
		dy = -86,
		dp = -8,
		lead = 0.96,
		hold = 1,
	},
	feet = { Left = { { -0.16, 0, 0.3, -0.08, 0.2 }, { 0.24, 0.42, 0, 0, 0.16 } } },
	pivot = { Right = -16, Left = -18 }, heel = 0.9,
	fx = {
		width = 1.2,
		ghosts = { 0.4, 0.62, 0.84 },
		arcs = { { side = 1, roll = 18, radius = 5.2, width = 1.5, span = 158, fade = 0.24 } },
	},
})
add("overhead", {
	tv = 0.55, tx = 0, k = 1.7, drive = 0.15, hs = 0.085, rec = 0.18, ease = 2.6, slash = true,

	wind = {
		h = { 0, 0.05, -0.35 },
		hr = { 8, -16, 0 },
		tr = { 18, -12, 0 },
		P = { 0.35, 1.35, -0.25 },
		dy = -6,
		dp = 112,
		lead = 1,
		hold = 1,
		high = 1,
		roll = 90,
	},
	contact = {
		h = { -0.12, -0.55, 0.42 },
		hr = { -12, 2, 0 },
		tr = { -24, 4, 0 },
		P = { 0, 0, 1 },
		dy = 0,
		dp = 8,
		lead = 0.94,
		hold = 1,
		high = 0.2,
		roll = 90,
	},
	follow = {
		h = { -0.1, -0.6, 0.2 },
		hr = { -10, -2, 0 },
		tr = { -22, -2, 0 },
		P = { 0.2, -0.25, 0.75 },
		dy = 2,
		dp = -17,
		lead = 0.92,
		hold = 1,
		roll = 90,
	},
	feet = { Left = { { -0.22, 0, 0.5, 0, 0.4 }, { 0.3, 0.5, 0, 0, 0.18 } } }, heel = 1,
	fx = {
		width = 1.6,
		lines = 3,
		ghosts = { 0.35, 0.6, 0.82 },
		fade = 0.24,
		arcs = { { side = 1, roll = -88, radius = 5, width = 1.7, span = 140, fade = 0.26 } },
	},
})
add("whirl", {
	tv = 0.05, tx = -0.15, k = 2, accent = true, drive = 0.15, hs = 0.09, rec = 0.2, ease = 2.2, slash = true, spin = 360,

	wind = {
		h = { -0.1, -0.5, -0.05 },
		hr = { -4, 36, 0 },
		tr = { -4, 44, -5 },
		P = { -0.3, 0.1, 0.75 },
		dy = 108,
		dp = 3,
		lead = 1,
		hold = 1,
	},
	contact = {
		h = { -0.2, -0.56, 0.4 },
		hr = { -7, -4, 0 },
		tr = { -14, -8, 5 },
		P = { 0, 0, 1 },
		dy = 5,
		dp = 5,
		lead = 0.96,
		hold = 1,
	},
	follow = {
		h = { 0.02, -0.42, 0.02 },
		hr = { -2, -42, 0 },
		tr = { -4, -42, 8 },
		P = { 0.95, 0, 0.1 },
		dy = -90,
		dp = 4,
		lead = 0.96,
		hold = 1,
	},
	feet = { Left = { { -0.16, 0, 0.42, -0.08, 0.26 }, { 0.26, 0.46, 0, 0, 0.18 } } },
	pivot = { Right = -20, Left = -20 }, heel = 1,
	fx = {
		width = 1.7,
		lines = 3,
		ghosts = { 0.3, 0.55, 0.8 },
		fade = 0.26,
		arcs = { { side = 1, roll = 5, radius = 5.4, width = 2, span = 215, fade = 0.3 } },
	},
})

add("slashR", {
	tv = 0.15, tx = 0.2, k = 1, drive = 0.105, hs = 0.03, rec = 0.1, ease = 2, hand = "R", chain = "slashL", slash = true,

	wind = {
		h = { 0.05, -0.34, -0.15 },
		hr = { -2, -38, 0 },
		tr = { -4, -38, 6 },
		P = { 1.05, 0.3, -0.4 },
		dy = -100,
		dp = 10,
		lead = 1,
		high = 0.4,
		LP = { -0.75, 0.05, 0.4 },
		Ldy = 46,
		Ldp = 16,
	},
	contact = {
		h = { -0.05, -0.38, 0.3 },
		hr = { -5, 8, 0 },
		tr = { -10, 18, -4 },
		P = { 0, 0, 0.95 },
		dy = 7,
		dp = 4,
		lead = 0.97,
		LP = { -0.98, 0.25, -0.3 },
		Ldy = 92,
		Ldp = 14,
	},
	follow = {
		h = { -0.12, -0.32, 0.12 },
		hr = { 0, 20, 0 },
		tr = { 0, 34, -5 },
		P = { -0.35, -0.05, 0.78 },
		dy = 86,
		dp = -4,
		lead = 0.97,
		LP = { -1.02, 0.55, -0.45 },
		Ldy = 106,
		Ldp = 20,
	},
	feet = { Left = { { -0.12, 0, 0.3, 0.04, 0.16 }, { 0.4, 0.54, 0, 0, 0.14 } } }, pivot = {
		Right = 26,
		Left = 10,
	}, heel = 0.9,
	fx = {
		width = 1.05,
		ghosts = { 0.5 },
		arcs = { { side = -1, roll = -10, radius = 4.3, width = 1.1, span = 150 } },
	},
})
add("slashL", {
	tv = -0.1, tx = -0.2, k = 1, drive = 0.1, hs = 0.03, rec = 0.1, ease = 2, hand = "L", slash = true,

	wind = {
		h = { -0.05, -0.34, -0.05 },
		hr = { -2, 28, 0 },
		tr = { -2, 38, -6 },
		P = { -0.3, 0.1, 0.78 },
		dy = 88,
		dp = 4,
		lead = 1,
		LP = { -1.05, 0.3, -0.45 },
		Ldy = 104,
		Ldp = 10,
	},
	contact = {
		h = { 0.05, -0.4, 0.3 },
		hr = { -5, -8, 0 },
		tr = { -10, -18, 4 },
		P = { 0.7, 0.55, 0.5 },
		dy = -28,
		dp = 18,
		lead = 0.97,
		LP = { 0, 0, 0.95 },
		Ldy = -7,
		Ldp = -2,
	},
	follow = {
		h = { 0.12, -0.36, 0.1 },
		hr = { 0, -24, 0 },
		tr = { -2, -36, 6 },
		P = { 1.02, 0.5, -0.25 },
		dy = -92,
		dp = 14,
		lead = 0.97,
		LP = { 0.3, -0.2, 0.78 },
		Ldy = -80,
		Ldp = -5,
	},
	pivot = { Right = -14, Left = -14 }, heel = 0.7,
	fx = {
		width = 1.05,
		ghosts = { 0.5 },
		arcs = { { hand = "L", side = 1, roll = 12, radius = 4.3, width = 1.1, span = 150 } },
	},
})
add("twinCleave", {
	tv = 0.2, tx = 0.35,
	tip2 = { -0.35, -0.62 }, k = 1.35, drive = 0.12, hs = 0.045, rec = 0.12, ease = 2.1, slash = true,
	wind = {
		h = { 0.1, -0.4, -0.15 },
		hr = { -4, -46, 0 },
		tr = { -6, -42, 8 },
		P = { 1, 0.5, -0.4 },
		dy = -100,
		dp = 8,
		lead = 1,
		high = 0.4,
		LP = { 0.28, -0.25, 0.72 },
		Ldy = -84,
		Ldp = -6,
	},
	contact = {
		h = { -0.05, -0.44, 0.32 },
		hr = { -6, 6, 0 },
		tr = { -12, 14, -5 },
		P = { 0, 0, 0.95 },
		dy = 6,
		dp = 7,
		lead = 0.97,
		LP = { 0, 0, 0.95 },
		Ldy = -6,
		Ldp = -5,
	},
	follow = {
		h = { -0.15, -0.34, 0.08 },
		hr = { 0, 28, 0 },
		tr = { 0, 38, -7 },
		P = { -0.25, 0.5, 0.76 },
		dy = 88,
		dp = 10,
		lead = 0.97,
		LP = { -0.98, -0.2, 0.02 },
		Ldy = 98,
		Ldp = -5,
	},
	feet = { Left = { { -0.14, 0, 0.36, 0.05, 0.2 }, { 0.24, 0.42, 0, 0, 0.16 } } }, pivot = {
		Right = 32,
		Left = 12,
	}, heel = 1,
	fx = {
		width = 1.15,
		ghosts = { 0.45, 0.75 },
		arcs = {
			{ side = -1, roll = -12, radius = 4.5, width = 1.15, span = 156 },
			{
				hand = "L",
				side = -1,
				roll = -4,
				radius = 4.3,
				width = 1.05,
				span = 156,
				delay = 0.02,
			},
		},
	},
})
add("cyclone", {
	tv = 0.15, tx = 0.35,
	tip2 = { -0.35, -0.62 }, k = 1.9, accent = true, drive = 0.125, hs = 0.065, rec = 0.15, ease = 2.1, slash = true, spin = 360,
	wind = {
		h = { -0.1, -0.48, 0 },
		hr = { -4, 34, 0 },
		tr = { -4, 42, -5 },
		P = { -0.25, 0.5, 0.76 },
		dy = 94,
		dp = 7,
		lead = 1,
		LP = { -1, -0.15, 0 },
		Ldy = 104,
		Ldp = -4,
	},
	contact = {
		h = { 0, -0.52, 0.4 },
		hr = { -7, -4, 0 },
		tr = { -14, -8, 5 },
		P = { 0, 0, 0.98 },
		dy = 6,
		dp = 7,
		lead = 0.97,
		LP = { 0, 0, 0.98 },
		Ldy = -6,
		Ldp = -5,
	},
	follow = {
		h = { 0.12, -0.4, 0.05 },
		hr = { -2, -38, 0 },
		tr = { -3, -40, 7 },
		P = { 1, 0.5, -0.1 },
		dy = -92,
		dp = 8,
		lead = 0.97,
		LP = { 0.3, -0.2, 0.74 },
		Ldy = -82,
		Ldp = -5,
	},
	feet = { Left = { { -0.16, 0, 0.42, -0.06, 0.24 }, { 0.24, 0.42, 0, 0, 0.18 } } },
	pivot = { Right = -18, Left = -20 }, heel = 1,
	fx = {
		width = 1.5,
		ghosts = { 0.35, 0.7 },
		fade = 0.24,
		arcs = {
			{ side = 1, roll = 6, radius = 4.8, width = 1.5, span = 210, fade = 0.28 },
			{
				hand = "L",
				side = 1,
				roll = -2,
				radius = 4.5,
				width = 1.3,
				span = 210,
				fade = 0.28,
				delay = 0.02,
			},
		},
	},
})
add("cross", {
	tv = 0.15, tx = 0.3,
	tip2 = { -0.25, 0 }, k = 1.45, drive = 0.115, hs = 0.05, rec = 0.13, ease = 2.2, slash = true,
	wind = {
		h = { 0, -0.12, -0.25 },
		hr = { 4, -4, 0 },
		tr = { 12, -3, 0 },
		P = { 1.15, 0.85, -0.3 },
		dy = -66,
		dp = 50,
		lead = 1,
		high = 0.8,
		roll = -42,
		LP = { -1.15, 0.85, -0.3 },
		Ldy = 66,
		Ldp = 50,
		Lroll = 42,
	},
	contact = {
		h = { 0, -0.48, 0.38 },
		hr = { -8, 3, 0 },
		tr = { -18, 2, 0 },
		P = { 0, 0, 0.98 },
		dy = 9,
		dp = 6,
		lead = 0.97,
		roll = -42,
		LP = { 0, 0, 0.98 },
		Ldy = -9,
		Ldp = 6,
		Lroll = 42,
	},
	follow = {
		h = { 0, -0.5, 0.2 },
		hr = { -4, 4, 0 },
		tr = { -14, 2, 0 },
		P = { -0.25, -0.2, 0.85 },
		dy = 66,
		dp = -22,
		lead = 0.97,
		roll = -38,
		LP = { 0.25, 0, 0.98 },
		Ldy = -66,
		Ldp = -22,
		Lroll = 38,
	},
	feet = { Left = { { -0.16, 0, 0.42, 0, 0.24 }, { 0.24, 0.42, 0, 0, 0.16 } } }, heel = 1,
	fx = {
		width = 1.1,
		ghosts = { 0.5 },
		arcs = {
			{ side = -1, roll = 42, radius = 4.3, width = 1.2, span = 145 },
			{
				hand = "L",
				side = 1,
				roll = -42,
				radius = 4.3,
				width = 1.2,
				span = 145,
				delay = 0.02,
			},
		},
	},
})
add("twinEnd", {
	tv = 0.35, tx = 0.3,
	tip2 = { -0.25, 0 }, k = 2, accent = true, drive = 0.12, hs = 0.1, rec = 0.2, ease = 2.5, slash = true,
	wind = {
		h = { 0, 0.05, -0.45 },
		hr = { 10, 0, 0 },
		tr = { 18, 0, 0 },
		P = { 0.85, 1.3, -0.3 },
		dy = -34,
		dp = 104,
		lead = 1,
		high = 1,
		roll = -66,
		LP = { -0.85, 1.3, -0.3 },
		Ldy = 34,
		Ldp = 104,
		Lroll = 66,
	},
	contact = {
		h = { 0, -0.55, 0.5 },
		hr = { -12, 0, 0 },
		tr = { -24, 0, 0 },
		P = { 0, 0, 1 },
		dy = 8,
		dp = 9,
		lead = 0.96,
		roll = -66,
		LP = { 0, 0, 1 },
		Ldy = -8,
		Ldp = 9,
		Lroll = 66,
	},
	follow = {
		h = { 0, -0.58, 0.28 },
		hr = { -8, 0, 0 },
		tr = { -20, 0, 0 },
		P = { -0.1, -0.3, 0.9 },
		dy = 40,
		dp = -20,
		lead = 0.96,
		roll = -60,
		LP = { 0.1, -0.1, 1 },
		Ldy = -40,
		Ldp = -20,
		Lroll = 60,
	},
	feet = {
		Left = { { -0.2, 0, 0.6, 0, 0.4 }, { 0.26, 0.46, 0, 0, 0.2 } },
		Right = { { -0.09, 0.01, 0.3, 0, 0.12 }, { 0.3, 0.48, 0, 0, 0.12 } },
	},
	heel = 1,
	fx = {
		width = 1.9,
		lines = 4,
		ghosts = { 0.4, 0.7 },
		fade = 0.26,
		arcs = {
			{ side = -1, roll = 60, radius = 4.8, width = 1.8, span = 150, fade = 0.26 },
			{ hand = "L", side = 1, roll = -60, radius = 4.8, width = 1.8, span = 150, fade = 0.26, delay = 0.03 },
		},
	},
})

Moves.Guard.wyrm = pose({
	h = { 0.05, -0.36, -0.12 },
	hr = { -2, -48, 0 },
	tr = { -4, -40, 5 },
	P = { 0.95, 0.2, -0.45 },
	dy = -140,
	dp = 34,
	lead = 1,
	hold = 1,
	roll = 20,
})
add("wyrmRip", {
	tv = -0.2, tx = 0.15, k = 1.45, drive = 0.15, hs = 0.075, rec = 0.17, ease = 2.3, slash = true,

	wind = {
		h = { 0.16, -0.62, -0.2 },
		hr = { -8, -54, 0 },
		tr = { -16, -48, 14 },
		P = { 0.95, -0.7, -0.45 },
		dy = -124,
		dp = -22,
		lead = 1,
		hold = 1,
		roll = 40,
	},
	contact = {
		h = { -0.05, -0.36, 0.34 },
		hr = { -3, 8, 0 },
		tr = { -4, 16, -9 },
		P = { 0, 0, 0.95 },
		dy = -4,
		dp = 16,
		lead = 0.96,
		hold = 1,
		roll = 46,
	},
	follow = {
		h = { -0.18, -0.08, 0.05 },
		hr = { 4, 36, 0 },
		tr = { 12, 44, -12 },
		P = { -0.4, 1.15, 0.45 },
		dy = 96,
		dp = 58,
		lead = 0.96,
		hold = 1,
		high = 0.8,
		roll = 40,
	},
	feet = { Left = { { -0.18, 0, 0.36, 0.05, 0.22 }, { 0.26, 0.46, 0, 0, 0.16 } } }, pivot = {
		Right = 38,
		Left = 16,
	}, heel = 1,
	fx = {
		width = 1.3,
		ghosts = { 0.35, 0.58, 0.82 },
		arcs = { { side = -1, roll = -48, radius = 5.4, width = 1.8, span = 165, fade = 0.26 } },
	},
})
add("wyrmCleave", {
	tv = 0.35, tx = -0.2, k = 1.5, drive = 0.14, hs = 0.085, rec = 0.17, ease = 2.5, slash = true,

	wind = {
		h = { -0.2, 0, -0.25 },
		hr = { 6, 36, 0 },
		tr = { 14, 48, -12 },
		P = { -0.35, 1.3, 0.2 },
		dy = 130,
		dp = 62,
		lead = 1,
		hold = 1,
		high = 1,
		roll = -128,
	},
	contact = {
		h = { -0.2, -0.52, 0.36 },
		hr = { -9, -4, 0 },
		tr = { -18, -8, 8 },
		P = { 0, 0, 0.98 },
		dy = 6,
		dp = 2,
		lead = 0.95,
		hold = 1,
		high = 0.2,
		roll = -134,
	},
	follow = {
		h = { 0.04, -0.56, 0.05 },
		hr = { -6, -44, 0 },
		tr = { -14, -42, 12 },
		P = { 0.95, -0.6, 0.05 },
		dy = -92,
		dp = -24,
		lead = 0.95,
		hold = 1,
		roll = -138,
	},
	feet = { Left = { { -0.18, 0, 0.36, -0.08, 0.24 }, { 0.26, 0.46, 0, 0, 0.18 } } },
	pivot = { Right = -18, Left = -20 }, heel = 1,
	fx = {
		width = 1.35,
		lines = 2,
		ghosts = { 0.35, 0.58, 0.82 },
		arcs = { { side = 1, roll = 52, radius = 5.4, width = 1.8, span = 165, fade = 0.26 } },
	},
})
add("wyrmReel", {
	tv = 0, tx = -0.1, k = 1.8, drive = 0.15, hs = 0.085, rec = 0.18, ease = 2.2, slash = true, spin = 360,

	wind = {
		h = { -0.08, -0.6, -0.05 },
		hr = { -6, 38, 0 },
		tr = { -8, 46, -7 },
		P = { -0.35, 0, 0.72 },
		dy = 116,
		dp = -4,
		lead = 1,
		hold = 1,
		roll = -176,
	},
	contact = {
		h = { -0.2, -0.62, 0.42 },
		hr = { -8, -4, 0 },
		tr = { -16, -8, 6 },
		P = { 0, 0, 1.02 },
		dy = 5,
		dp = 3,
		lead = 0.97,
		hold = 1,
		roll = -180,
	},
	follow = {
		h = { 0.02, -0.44, 0.02 },
		hr = { -2, -44, 0 },
		tr = { -3, -44, 9 },
		P = { 0.95, 0.15, 0.05 },
		dy = -100,
		dp = 14,
		lead = 0.97,
		hold = 1,
		roll = -176,
	},
	feet = { Left = { { -0.18, 0, 0.46, -0.08, 0.28 }, { 0.28, 0.48, 0, 0, 0.18 } } },
	pivot = { Right = -20, Left = -22 }, heel = 1,
	fx = {
		width = 1.8,
		lines = 3,
		ghosts = { 0.25, 0.5, 0.75 },
		fade = 0.28,
		arcs = { { side = 1, roll = 3, radius = 5.7, width = 2.2, span = 235, fade = 0.32 } },
	},
})
add("wyrmFall", {
	tv = 0.55, tx = 0, k = 2.2, accent = true, drive = 0.16, hs = 0.12, rec = 0.22, ease = 3, slash = true,

	wind = {
		h = { 0.02, 0.16, -0.5 },
		hr = { 12, -14, 0 },
		tr = { 26, -10, 0 },
		P = { 0.3, 1.5, -0.8 },
		dy = -4,
		dp = 86,
		lead = 1,
		hold = 1,
		high = 1,
		roll = -90,
	},
	contact = {
		h = { -0.12, -0.66, 0.5 },
		hr = { -14, 2, 0 },
		tr = { -28, 4, 0 },
		P = { 0, 0, 1.02 },
		dy = 0,
		dp = 4,
		lead = 0.94,
		hold = 1,
		high = 0.2,
		roll = -90,
	},
	follow = {
		h = { -0.1, -0.74, 0.28 },
		hr = { -14, -2, 0 },
		tr = { -28, -2, 0 },
		P = { 0.15, -0.4, 0.8 },
		dy = 2,
		dp = -28,
		lead = 0.92,
		hold = 1,
		roll = -90,
	},
	feet = { Left = { { -0.24, 0, 0.6, 0, 0.5 }, { 0.32, 0.54, 0, 0, 0.18 } } }, heel = 1,
	fx = {
		width = 2,
		lines = 5,
		ghosts = { 0.3, 0.52, 0.76 },
		fade = 0.28,
		arcs = { { side = 1, roll = -88, radius = 5.5, width = 2.3, span = 165, fade = 0.32 } },
	},
})

Moves.Sequence = {
	wyrm = { "wyrmRip", "wyrmCleave", "wyrmReel", "wyrmFall" },
	standard = { "thrust", "sweepR", "sweepL", "pierce" },
	heavy = { "cleave", "cleaveL", "overhead", "whirl" },
	dual = { "slashR", "twinCleave", "cyclone", "cross" },
}
-- Both encounters use identical arcs, strides and six impact poses.
local dict = { wyrm = "wyrmFall", standard = "surgeEnd", heavy = "overhead", dual = "twinEnd" }
local v8 = {
	standard = { "dashR", "dashL", "sweepR", "pierce", "sweepL" },
	heavy = { "cleave", "cleaveL" },
	wyrm = { "wyrmRip", "wyrmCleave" },
	dual = { "slashR", "slashL", "cross", "twinCleave" },
}

function Moves.EggRush(state,rushHits)
	local moves = state.weapon and v8[state.weapon.set] or v8[state.class] or v8.standard
	local function plan()
		local result = {}
		for i = 1, rushHits - 1 do
			table.insert(result, {
				a = (i % 2 == 1 and 1 or -1) * (i * 14 + 30),
				t = (i == 1 and 0.26 or 0.2) * (state.class == "heavy" and 1.4 or 1),
				move = moves[(i - 1) % #moves + 1],
				hop = i * 0.3 + 0.5,
			})
		end
		table.insert(result, {
			a = 0,
			t = (state.class == "heavy" and 1.25 or 1) * 0.58,
			move = state.weapon and dict[state.weapon.set] or dict[state.class] or "surgeEnd",
			hop = 6.5,
		})
		return result
	end
	return plan()
end
return Moves