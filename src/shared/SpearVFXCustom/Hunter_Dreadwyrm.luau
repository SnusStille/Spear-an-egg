local _CorruptEngine2 = require(script.Parent:WaitForChild("_CorruptEngine2"))
local Kit, H, Tex = _CorruptEngine2.Kit, _CorruptEngine2.H, _CorruptEngine2.Tex
local rgb, ns, cs, newNumberRange = Kit.rgb, Kit.ns, Kit.cs, NumberRange.new
local SigA, SigB, Back = _CorruptEngine2.SigA, _CorruptEngine2.SigB, Enum.NormalId.Back
local core = H(1, 2.6)
local result = H(-0.05, 2.45)
local result2 = H(0.6, 2.6)

local function life(state, callback)
	local groups, s, model = state.groups, state.s, state.model
	local enabled = model:GetAttribute("WyrmAwake") ~= false
	local lastValue = -9
	local lastValue2 = 0
	local lastValue3 = 0
	local lastValue4 = -1
	local lastValue5 = 0
	local lastEmissiveStrength = -1
	local surfaceAppearances = {}
	for _, surfaceAppearance in model:GetDescendants() do
		if surfaceAppearance:IsA("SurfaceAppearance") then
			table.insert(surfaceAppearances, surfaceAppearance)
		end
	end
	local emissiveStrengths = {}
	for _, surfaceAppearance in surfaceAppearances do
		emissiveStrengths[surfaceAppearance] = surfaceAppearance.EmissiveStrength
	end
	state.bag:add(function()
		for k, emissiveStrength in emissiveStrengths do
			if k.Parent then k.EmissiveStrength = emissiveStrength end
		end
		for _, key in { "Axe", "Eye" } do
			for _, v in groups[key] or {} do
				v.part.Transparency = 0
				v.part.Size = v.size
			end
		end
	end)
	local function gate()
		for _, v in callback() do
			v.Enabled = enabled
		end
	end
	local function axe(x)
		for _, v in groups.Axe or {} do
			v.part.Transparency = if x < 0.04 then 1 else 0
			v.part.Size = v.size * math.max(x, 0.02)
			v.w.C0 = CFrame.new(result2 * s + (v.rest.Position - result2 * s) * x) * v.rest.Rotation
		end
	end
	local cframe = CFrame.new(result * s)
	local inverse = cframe:Inverse()
	local flag = true
	table.insert(state.movers, function(p, p2)
		local wyrmAwake = model:GetAttribute("WyrmAwake") ~= false
		if wyrmAwake ~= enabled or flag then
			if not flag then lastValue = p end
			enabled = wyrmAwake
			gate()
			flag = false
			if enabled and lastValue == p then
				state.wake = 1
				for _, v in state.burst or {} do
					v[1]:Emit(v[2])
				end
			end
		elseif p - lastValue2 > 0.6 then
			lastValue2 = p
			gate()
		end

		local clamped = math.clamp((p - lastValue) / (enabled and 0.24 or 0.3), 0, 1)
		local v = if enabled then (clamped - 1) ^ 3 * 2.7 + 1 + (clamped - 1) ^ 2 * 1.7 else (1 - clamped) ^ 2
		if v ~= lastValue4 then
			lastValue4 = v
			axe(v)
		end
		state.wake = (state.wake or 0) * math.exp(-p2 * 4.5)
		if clamped >= 1 and state.wake < 0.04 then
			if p - lastValue5 < 0.03125 then return end
			lastValue5 = p
		end
		local v2 = if enabled then math.min(1, clamped * 2.2) else math.clamp(1 - (clamped - 0.55) / 0.45, 0, 1)
		v2 = v2 * v2 * (3 - v2 * 2)
		local sum = (1 - v2) * math.rad(39)
			+ v2 * (math.sin(p * 1.9) * 0.022 - 0.1 * state.wake + 0.02 * state.wake * math.sin(p * 60))
		for _, v3 in groups.Jaw or {} do
			v3.w.C0 = cframe * CFrame.Angles(0, -sum, 0) * inverse * v3.rest
		end
		for i, v3 in { { -0.08, -0.2 }, { 0.1, -0.42 }, { -0.07, -0.7 } } do
			for _, v4 in groups["Frag" .. i] or {} do
				local position = H(v3[1], v3[2]) * (1 - v2) * s
					+ H(
						math.sin(p * 1.3 + i * 2) * 0.03,
						(0.05 + 0.03 * i) * math.sin(p * 1.7 - i * 0.9) + 0.1 * i * state.g * v2
					)
						* v2
						* s
				v4.w.C0 = CFrame.new(position)
					* CFrame.new(v4.rest.Position)
					* CFrame.Angles(
						0,
						v2 * (0.05 + 0.02 * i) * math.sin(p * 1.1 + i),
						v2 * 0.1 * math.sin(p * 0.9 + i * 1.7)
					)
					* v4.rest.Rotation
			end
		end
		for _, v3 in groups.Eye or {} do
			v3.part.Transparency = 1 - v2 * 0.999
		end
		if p - lastValue3 > 0.12 or state.wake > 0.3 then
			lastValue3 = p
			local emissiveStrength = 0.25 + (1.9 + 1.5 * state.g) * v2 + 5 * state.wake
			if math.abs(emissiveStrength - lastEmissiveStrength) > 0.12 then
				lastEmissiveStrength = emissiveStrength

				for _, surfaceAppearance in surfaceAppearances do
					surfaceAppearance.EmissiveStrength = emissiveStrength
				end
			end
		end
	end)
end

return _CorruptEngine2.Make({
	Name = "Dreadwyrm",
	Colors = {
		deep = rgb(130, 0, 0),
		main = rgb(255, 40, 14),
		hot = rgb(255, 146, 66),
		white = rgb(255, 234, 212),
		sootA = rgb(26, 6, 8),
		sootB = rgb(6, 2, 3),
		sootC = rgb(74, 16, 16),
		bolt = rgb(255, 176, 110),
		le = 0.7,
	},
	Points = { Core = core, Root = H(0, 0.5), Tip = H(0, 9.7) },
	Idle = {
		Heart = { Beat = 1.5 }, Shaft = { W = 1.1, To = 0.3 }, Light = { Range = 18, Bright = 2 },
		Glows = {
			{ At = H(1.6, 2.7), G = "Axe", Size = 5.4, Alpha = 0.34, Back = -0.5 },
			{ At = H(0.1, 6), Size = 6, Alpha = 0.42, Color = rgb(255, 60, 24), Back = -0.8 },
			{ At = H(3.2, 3.2), G = "Axe", Size = 7.4, Alpha = 0.5, Color = rgb(255, 40, 14), Back = -1 },
		},
		Build = function(state, data)
			local parts = {}
			for _, key in { "Axe", "Eye" } do
				for _, v in state.groups[key] or {} do
					table.insert(parts, v.part)
				end
			end
			state.burst = {}
			local curve = data.curve({
				{ 2.1, -0.25 },
				{ 3.55, 0.66 },
				{ 4.2, 1.6 },
				{ 4.55, 2.8 },
				{ 4.48, 4.05 },
				{ 3.98, 5.3 },
				{ 3.1, 6.3 },
				{ 2.05, 6.95 },
				Out = 1,
				G = "Axe",
			})
			data.burn(state, curve, { Size = 1.6, Rate = 4.5, Soot = 2.8, Lean = 0.5, Step = 1 })
			data.flow(state, curve, { W = 0.46, W1 = 0.34, Speed = 2.6 })
			data.runner(state, curve, { Dur = 1.25, W = 0.5, Glow = 1.3, Len = 0.16 })
			data.runner(state, curve, { Dur = 1.25, Ph = 0.5, W = 0.5, Glow = 1.3, Len = 0.16 })
			for i, v in {
				{ { 1.4, 2.66 }, { 2.7, 3.7 }, { 3.95, 4.62 } },
				{ { 1.4, 2.62 }, { 2.8, 2.9 }, { 4.2, 3.2 } },
				{ { 1.4, 2.55 }, { 2.6, 1.9 }, { 3.9, 1.9 } },
			} do
				v.G = "Axe"
				data.runner(state, data.curve(v), { Dur = 1.05, Ph = i * 0.31, W = 0.34, Glow = 0.9, Len = 0.35 })
			end
			data.breath(state, H(0.8, 2.6), {
				Dir = H(1, 0.03),
				Size = 1.3,
				Speed = 5,
				Rate = 18,
				Every = 2.4,
				Spread = 14,
				Up = 1.2,
				G = "Axe",
			})
			data.flames(state, H(0.9, 2.5), { Size = 0.72, Rate = 0.7, G = "Axe" })
			local curve2 = data.curve({
				{ 0.56, 3.7 },
				{ 0.62, 5 },
				{ 0.74, 6.1 },
				{ 0.62, 7.4 },
				{ 0.1, 9.6 },
				Out = 1,
			})
			local curve3 = data.curve({
				{ -0.5, 3.7 },
				{ -0.58, 5 },
				{ -0.55, 6.35 },
				{ -0.42, 7.6 },
				{ 0, 9.6 },
				Out = -1,
			})
			local curve4 = data.curve({ { 0.04, 3.3 }, { 0.02, 6 }, { 0.05, 9.5 } })
			data.burn(state, curve3, { Size = 1.15, Rate = 3.2, Soot = 2, Lean = 0.75, Step = 1 })
			data.burn(state, curve2, { Size = 1.15, Rate = 3.2, Soot = 2, Lean = 0.75, Step = 1 })
			data.flow(state, curve4, { W = 0.6, W1 = 0.24, Speed = 2.6 })
			data.runner(state, curve4, { Dur = 1.1, W = 0.5, Glow = 1.2 })
			data.ribbons(state, curve4, 1.05, 1.35)
			data.haze(state, { H(0, 7.2), H(-1.7, 3.2), H(0.1, 1.4) }, { Size = 1.5, Rate = 5, Embers = 13 })
			data.flames(state, H(0, -5.2), { Size = 0.55, Rate = 0.55, Dark = false })
			data.bolts(state, {
				N = 2,
				Every = { 0.6, 1.7 },
				Jag = 0.17,
				Pick = function(object: Random)
					if state.model:GetAttribute("WyrmAwake") == false then
						local number = object:NextNumber(3.6, 7.5)
						return H(-0.4, number), H(0.5 + 0.5 * object:NextNumber(), number + object:NextNumber(0.5, 1.2))
					end
					local result = curve.at(object:NextNumber(0.1, 0.95))
					return H(1.7, object:NextNumber(2.3, 2.9)), result
				end,
			})
			for _, v in { -0.42, 0.42 } do
				local result = data.put(state, "WyrmEye", CFrame.new(H(0.74, 3.22, v) * state.s), "Eye")
				state.glow(result, Tex.Glow, 1.5, rgb(255, 60, 20), 0.12, 3, 0.05)
				state.glow(result, Tex.Star, 0.95, rgb(255, 214, 160), 0.05, 3, 0.1)
			end

			local result = data.put(
				state,
				"WyrmNose",
				CFrame.fromMatrix(H(2.2, 3.75) * state.s, H(0.75, 0.65):Cross(Vector3.yAxis).Unit, H(0.75, 0.65).Unit)
			)
			state.emit(result, "soot", {
				Name = "Nose",
				Texture = Tex.Smoke,
				Flipbook = Enum.ParticleFlipbookLayout.Grid4x4,
				FlipMode = Enum.ParticleFlipbookMode.OneShot,
				FlipRandom = false,
				Rate = 6,
				Lifetime = newNumberRange(0.6, 1.1),
				Speed = newNumberRange(1.2, 2.4),
				Spread = 14,
				LightEmission = 0,
				Free = true,
				Size = ns(0, 0.16, 0.5, 0.6, 1, 0.9),
				Color = cs(0, state.C.sootC, 1, state.C.sootB),
				Transparency = ns(0, 0.3, 0.6, 0.6, 1, 1),
			})
			local result3 = data.put(
				state,
				"WyrmWake",
				CFrame.fromMatrix(core * state.s, H(1, 0):Cross(Vector3.yAxis).Unit, H(1, 0).Unit)
			)
			local result4 = state.emit(result3, "wake", {
				Name = "WakeFire",
				Texture = Tex.Flame,
				Flipbook = Enum.ParticleFlipbookLayout.Grid4x4,
				FlipMode = Enum.ParticleFlipbookMode.OneShot,
				FlipRandom = false,
				Rate = 0,
				Lifetime = newNumberRange(0.35, 0.7),
				Speed = newNumberRange(9, 24),
				Spread = 26,
				Drag = 4,
				Acceleration = Vector3.new(0, 7, 0),
				LightEmission = 0.7,
				Brightness = 2.6,
				Free = true,
				Size = ns(0, 1.2, 0.4, 3.4, 1, 1.6),
				Color = cs(0, state.C.white, 0.25, state.C.hot, 0.6, state.C.main, 1, state.C.deep),
				Transparency = ns(0, 0.1, 0.6, 0.25, 1, 1),
			})
			local result5 = state.emit(result3, "wake", {
				Name = "WakeEmbers",
				Texture = Tex.Ember,
				Rate = 0,
				Lifetime = newNumberRange(0.7, 1.5),
				Speed = newNumberRange(12, 34),
				Spread = 60,
				Drag = 3,
				Acceleration = Vector3.new(0, -12, 0),
				Brightness = 4,
				Free = true,
				Size = ns(0, 0.34, 1, 0),
				Color = cs(0, state.C.hot, 1, state.C.main),
			})
			table.insert(state.burst, { result4.e, 26 })
			table.insert(state.burst, { result5.e, 34 })

			life(state, function()
				local descendants = {}
				for _, part in parts do
					for _, descendant in part:GetDescendants() do
						if
							descendant:IsA("Beam")
							or descendant:IsA("ParticleEmitter")
							or descendant:IsA("BillboardGui")
							or descendant:IsA("PointLight")
						then
							table.insert(descendants, descendant)
						end
					end
				end
				return descendants
			end)
		end,
	},
	Flight = {
		StreamW = 2.6, BodyW = 1.4, Length = 13, EdgeColor = rgb(255, 60, 20),
		Ribbons = {
			{
				Name = "Blood",
				Color = cs(0, rgb(255, 236, 214), 0.35, rgb(255, 60, 20), 1, rgb(120, 0, 0)),
				Width = 0.55,
				Period = 0.5,
				Spin = 7,
				Arc = 2.1,
				Radius = 1.05,
				Lag = 1.5,
			},
			{
				Name = "Coal",
				Color = cs(0, rgb(255, 150, 70), 0.3, rgb(150, 10, 6), 1, rgb(16, 2, 2)),
				Width = 0.55,
				Period = 0.5,
				Spin = 7,
				Arc = 2.1,
				Radius = 1.05,
				Phase = 0.5,
				Lag = 1.5,
			},
		},
		Emitters = {
			{
				Name = "Embers",
				Texture = Tex.Ember,
				Color = cs(0, rgb(255, 214, 160), 0.5, rgb(255, 60, 16), 1, rgb(140, 0, 0)),
				Size = ns(0, 0.5, 1, 0),
				Lifetime = newNumberRange(0.5, 1),
				Speed = newNumberRange(2, 7),
				Direction = Back,
				Spread = 38,
				Rate = 34,
				Brightness = 3,
			},
			{
				Name = "Night",
				Mobile = false,
				Texture = Kit.Tex.Smoke,
				Color = cs(rgb(20, 6, 8)),
				Size = ns(0, 1.2, 1, 3),
				Transparency = ns(0, 0.35, 1, 1),
				LightEmission = 0,
				Lifetime = newNumberRange(0.6, 1),
				Speed = newNumberRange(0.5, 2),
				Direction = Back,
				Spread = 22,
				Rate = 16,
				RotSpeed = newNumberRange(-80, 80),
			},
		},
		Extra = function(p, p2)
			p2.peel(p, {
				Atlas = SigA,
				Quad = 1,
				Size = 5,
				Color = rgb(255, 60, 24),
				Every = 0.15,
				Life = 0.5,
				Max = 6,
				Alpha = 0.15,
				Spin = 110,
			})
		end,
	},
	Impact = {
		Duration = 3.6, FlashSize = 10, StarSize = 8, Rings = 4, RingSize = 22,
		RingColors = { rgb(255, 234, 212), rgb(255, 50, 16), rgb(130, 0, 0), rgb(255, 146, 66) }, LightPeak = 6,
		Sigils = {
			{
				Atlas = SigA,
				Quad = 1,
				Size = 19,
				Color = rgb(255, 60, 20),
				Spin = 12,
				Draw = 0.3,
				From = 1.6,
				To = 1,
				Alpha = 0.03,
				Hold = 2,
				Out = 3.2,
			},
			{
				Atlas = SigB,
				Quad = 0,
				Size = 9,
				Color = rgb(255, 120, 50),
				Spin = 0,
				Draw = 0.4,
				From = 0.2,
				Alpha = 0.15,
				Hold = 1.8,
				Out = 2.9,
			},
		},
		Pillar = { Height = 28, Width = 2.4, Color = rgb(255, 60, 20) },
		Bursts = {
			{
				Name = "Embers",
				Texture = Tex.Ember,
				Color = cs(0, rgb(255, 230, 200), 0.4, rgb(255, 60, 16), 1, rgb(140, 0, 0)),
				Size = ns(0, 0.8, 1, 0),
				Lifetime = newNumberRange(0.9, 1.7),
				Speed = newNumberRange(14, 30),
				Spread = 78,
				Burst = 42,
				Drag = 1,
				Acceleration = Vector3.new(0, -14, 0),
				Brightness = 3.5,
			},
			{
				Name = "Night",
				Texture = Kit.Tex.Smoke,
				Color = cs(rgb(20, 6, 8)),
				Size = ns(0, 2.6, 1, 8.5),
				Transparency = ns(0, 0.25, 1, 1),
				LightEmission = 0,
				Lifetime = newNumberRange(1.1, 1.9),
				Speed = newNumberRange(4, 8),
				Spread = 86,
				Burst = 11,
				Drag = 1.5,
				RotSpeed = newNumberRange(-50, 50),
				Delay = 0.05,
			},
		},
		Extra = function(p, p2)
			p2.spikes(p, {
				N = 9,
				R = { 2.4, 4.2 },
				H = { 2.2, 4.2 },
				W = 0.75,
				Colors = { rgb(26, 20, 24), rgb(255, 60, 20), rgb(40, 30, 34) },
				Material = Enum.Material.SmoothPlastic,
				Lean = 0.5,
				Rise = 0.14,
				Hold = 1.7,
				Sink = 2.9,
			})
			p2.rays(p, { N = 12, Len = 11, Width = 0.7, Colors = { rgb(255, 146, 66), rgb(255, 30, 10) }, Tilt = 1 })
		end,
	},
})