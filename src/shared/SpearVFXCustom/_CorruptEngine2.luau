local RunService = game:GetService("RunService")
local FxClock = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("FxClock"))
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local _Batch3Engine = require(script.Parent:WaitForChild("_Batch3Engine"))
local ns, cs, newNumberRange, newVector3 = SpearVFXKit.ns, SpearVFXKit.cs, NumberRange.new, Vector3.new
local CorruptEngine2 = { E = _Batch3Engine, Kit = SpearVFXKit }
CorruptEngine2.SigA = "rbxassetid://103220365574334"
CorruptEngine2.SigB = "rbxassetid://124875173925258"
CorruptEngine2.Feather = "rbxassetid://104336349837041"
local tex = {
	Flame = "rbxassetid://81578126038290", Wisp = "rbxassetid://97722481719629", Smoke = "rbxassetid://136320211898215", Ember = "rbxassetid://105421136078343",
	Line = "rbxassetid://91620203345093", Sheet = "rbxassetid://140443864957096", Current = "rbxassetid://115331282253382", Body = "rbxassetid://120629113565938",
	Aura = "rbxassetid://100692561203711", Ring = "rbxassetid://127723997863676",

	Glow = SpearVFXKit.Tex.GlowSoft, Star = SpearVFXKit.Tex.Star4,
}
CorruptEngine2.Tex = tex
local Grid4x4, OneShot, VelocityParallel, FacingCameraWorldUp = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot, Enum.ParticleOrientation.VelocityParallel, Enum.ParticleOrientation.FacingCameraWorldUp
local rotation = newNumberRange(-98, -82)
local flag = false
task.spawn(function()
	local list = {}
	for _, v in tex do
		table.insert(list, v)
	end
	for _ = 1, 4 do
		local flag2 = true
		pcall(function()
			ContentProvider:PreloadAsync(list, function(_, assetFetchStatus)
				if assetFetchStatus ~= Enum.AssetFetchStatus.Success then flag2 = false end
			end)
		end)
		if flag2 then
			break
		end
		task.wait(4)
	end
	flag = true
end)
local function sm(p, p2, p3): number
	local clamped = math.clamp((p3 - p) / (p2 - p), 0, 1)
	return clamped * clamped * (3 - clamped * 2)
end
CorruptEngine2.sm = sm
local function H(p, p2, value: number?): Vector3
	return (newVector3(-p, value or 0, -p2))
end
CorruptEngine2.H = H

local function put(data, name, cframe, key)
	local group = key and data.groups[key]
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.Archivable = false
	if group then
		attachment.CFrame = group[1].rest:Inverse() * cframe
		attachment.Parent = group[1].part
	else
		attachment.CFrame = cframe
		attachment.Parent = data.handle
	end
	return data.bag:add(attachment)
end
CorruptEngine2.put = put
function CorruptEngine2.curve(options)
	local list = {}
	local list2 = {}
	for k, option in options do
		if type(option) == "table" then list[k] = Vector2.new(option[1], option[2]) end
	end
	table.insert(list, 1, 2 * list[1] - list[2])
	table.insert(list, 2 * list[#list] - list[#list - 1])
	for i = 2, #list - 2 do
		for j = 0, 7 do
			local v = j / 8
			local item = list[i - 1]
			local item2 = list[i]
			local item3 = list[i + 1]
			local item4 = list[i + 2]
			table.insert(
				list2,
				0.5
					* (
						2 * item2
						+ (item3 - item) * v
						+ (2 * item - 5 * item2 + 4 * item3 - item4) * v * v
						+ (3 * item2 - item - 3 * item3 + item4) * v ^ 3
					)
			)
		end
	end
	table.insert(list2, list[#list - 1])
	local list3 = { 0 }
	for i = 2, #list2 do
		list3[i] = list3[i - 1] + (list2[i] - list2[i - 1]).Magnitude
	end
	local v = { len = list3[#list3], G = options.G, Y = options.Y or 0, side = options.Out or 1 }
	function v.at(value: number)
		local product = math.clamp(value, 0, 1) * v.len
		local i = 2
		while i < #list2 and product > list3[i] do
			i += 1
		end
		local alpha = (product - list3[i - 1]) / math.max(1e-6, list3[i] - list3[i - 1])
		local lerped = list2[i - 1]:Lerp(list2[i], alpha)
		local vector = (list2[i] - list2[i - 1]).Unit
		if i < #list2 then
			vector = vector:Lerp((list2[i + 1] - list2[i]).Unit, alpha * 0.5).Unit
		end
		return H(lerped.X, lerped.Y, v.Y), H(vector.X, vector.Y), H(vector.Y * v.side, -vector.X * v.side)
	end
	return v
end

function CorruptEngine2.burn(data, data2, props)
	local s = data.s
	local v = if props.C then setmetatable(props.C, { __index = data.C }) else data.C
	local count = math.max(2, math.floor(data2.len / ((props.Step or 0.7) * (SpearVFXKit.Mobile and 1.8 or 1)) + 0.5))
	for i = 1, count do
		local sum = (props.From or 0.06) + ((props.To or 0.94) - (props.From or 0.06)) * (i - 0.5) / count
		local v2, v3, v4 = data2.at(sum)
		local unit = (v4 * (1 - (props.Lean or 0.5)) + v3 * (props.Lean or 0.5)).Unit
		local r2Burn = put(
			data,
			"R2Burn",
			CFrame.fromMatrix((v2 + v4 * (props.Push or 0.05)) * s, unit:Cross(Vector3.yAxis), unit),
			data2.G
		)
		local product = (props.Size or 1) * s * (1 - 0.35 * (props.Taper == false and 0 or sum))
		if props.Soot and (i % 2 == 1 or not SpearVFXKit.Mobile) then
			data.emit(r2Burn, "soot", {
				Name = "Soot", Texture = tex.Smoke, Flipbook = Grid4x4, FlipMode = OneShot, FlipRandom = false, Rate = props.Soot, Lifetime = newNumberRange(0.6, 1),
				Speed = newNumberRange(0.9 * product, 2 * product), Spread = 22, RotSpeed = newNumberRange(-60, 60), LightEmission = 0, ZOffset = -0.45,
				Size = ns(0, 0.35 * product, 0.5, 1 * product, 1, 1.35 * product), Color = cs(0, v.sootA, 1, v.sootB), Transparency = ns(0, 1, 0.2, 0.22, 0.65, 0.5, 1, 1),
			})
		end
		data.emit(r2Burn, "flame", {
			Name = "Fire", Texture = tex.Flame, Flipbook = Grid4x4, FlipMode = OneShot, FlipRandom = false, Orientation = VelocityParallel, Rotation = rotation,
			Rate = props.Rate or 7, Lifetime = newNumberRange(0.38, 0.7), Speed = newNumberRange(1.2 * product, 2.7 * product), Spread = 16, LightEmission = v.le
				or 1,
			Brightness = props.Bright or 2.1, ZOffset = -0.18,
			Size = ns(0, 0.5 * product, 0.4, 1.18 * product, 1, 0.55 * product), Color = cs(0, v.hot, 0.3, v.main, 1, v.deep), Transparency = ns(0, 0.35, 0.25, 0.08, 0.75, 0.3, 1, 1),
		})
	end
end

function CorruptEngine2.flow(data, p, options)
	local s = data.s
	local v = if options.C then setmetatable(options.C, { __index = data.C }) else data.C
	local sum = 0
	local foundVector
	for i = 0, 16 do
		local _, vector = p.at(i / 16)
		if foundVector then sum += math.acos(math.clamp(vector:Dot(foundVector), -1, 1)) end
		foundVector = vector
	end
	local count = math.max(1, math.ceil(sum / 1.9))
	for i = 1, count do
		local clamped = math.max(0, (i - 1) / count - (i > 1 and 0.07 or 0))
		local clamped2 = math.min(1, i / count + (i < count and 0.07 or 0))
		local v2, vector = p.at(clamped)
		local v3, v4 = p.at(clamped2)
		local angle = math.acos(math.clamp(vector:Dot(v4), -1, 1))
		local curve = (v3 - v2).Magnitude
			* s
			* (angle < 0.05 and 0.33 or math.tan(angle / 4) * (4 / 3) / (math.sin(angle / 2) * 2))
		local r2FlowA = put(data, "R2FlowA", CFrame.fromMatrix(v2 * s, vector, Vector3.yAxis), p.G)
		local r2FlowB = put(data, "R2FlowB", CFrame.fromMatrix(v3 * s, v4, Vector3.yAxis), p.G)
		local function w(x)
			return ((options.W or 0.4) + ((options.W1 or (options.W or 0.4) * 0.4) - (options.W or 0.4)) * x) * s
		end
		local function beam(texture, p, color, p2, transparency, value: number?, p3, zOffset)
			local b = SpearVFXKit.beam(r2FlowA, r2FlowB, {
				Texture = texture,
				TextureMode = if value then Enum.TextureMode.Wrap else Enum.TextureMode.Stretch,
				TextureLength = (value or 1) * s,
				TextureSpeed = -p3,
				Width0 = w(clamped) * p,
				Width1 = w(clamped2) * p,
				Curve0 = curve,
				Curve1 = curve,
				Color = color,
				Brightness = p2,
				Segments = 22,
				ZOffset = zOffset,
				Transparency = transparency,
			})
			table.insert(data.beams, { b = b, br = p2, sp = -p3, ph = i })
			return b
		end
		if options.Glow ~= false and not (SpearVFXKit.Mobile and i > 1) then
			beam(tex.Glow, 1.9, cs(0, v.main, 1, v.deep), 2.1, ns(0, 1, 0.2, 0.36, 0.8, 0.36, 1, 1), nil, 0, -0.05)
		end
		beam(
			tex.Sheet,
			1,
			cs(0, v.hot, 0.5, v.main, 1, v.deep),
			options.Bright or 3.1,
			ns(0, 1, 0.15, 0.04, 0.85, 0.06, 1, 1),
			1.1,
			options.Speed or 2,
			0.02
		)
		beam(
			tex.Current,
			0.62,
			cs(0, v.white, 0.5, v.hot, 1, v.main),
			3.5,
			ns(0, 1, 0.15, 0, 0.85, 0.05, 1, 1),
			0.9,
			(options.Speed or 2) * 1.4,
			0.08
		)
	end
end

function CorruptEngine2.runner(data, p, options)
	local s = data.s
	local v = if options.C then setmetatable(options.C, { __index = data.C }) else data.C
	local r2RunA = put(data, "R2RunA", CFrame.new(), p.G)
	local r2RunB = put(data, "R2RunB", CFrame.new(), p.G)
	local v2 = if p.G and data.groups[p.G] then data.groups[p.G][1].rest:Inverse() else CFrame.new()
	local beam = SpearVFXKit.beam(r2RunA, r2RunB, {
		Texture = tex.Current,
		TextureMode = Enum.TextureMode.Wrap,
		TextureLength = 0.5 * s,
		TextureSpeed = -4,
		Width0 = 0.3,
		Width1 = 0.02,
		Color = cs(0, v.white, 0.35, v.hot, 1, v.main),
		Brightness = 4,
		Segments = 12,
		ZOffset = 0.14,
		Transparency = ns(0, 0, 0.6, 0.25, 1, 1),
	})
	local glow = data.glow(r2RunA, tex.Glow, options.Glow or 0.9, v.hot, 0.15, 3, 0.1)
	table.insert(data.updates, function(x)
		local remainder = (x / (options.Dur or 1.5) + (options.Ph or 0)) % 1
		local v = math.sin(math.pi * remainder) ^ 0.6
		local v3, v4 = p.at(remainder)
		local v5, v6 = p.at(remainder - (options.Len or 0.22))
		r2RunA.CFrame = v2 * CFrame.fromMatrix(v3 * s, -v4, Vector3.yAxis)
		r2RunB.CFrame = v2 * CFrame.fromMatrix(v5 * s, -v6, Vector3.yAxis)
		local curveSize = (v3 - v5).Magnitude * s / 3
		local width0 = (options.W or 0.36) * s * v
		beam.CurveSize0 = curveSize
		beam.CurveSize1 = curveSize
		beam.Width0 = width0
		glow.img.ImageTransparency = 1 - v * 0.85
	end)
end

function CorruptEngine2.flames(data, p, options)
	local c = data.C
	local product = (options.Size or 1) * 1.15 * data.s
	local product2 = (options.Rate or 1) * 1.7 * (SpearVFXKit.Mobile and 0.5 or 1)
	local r2Flames = put(data, "R2Flames", CFrame.new(p * data.s), options.G)
	local color = cs(0, c.hot, 0.45, c.main, 1, c.deep)
	local acceleration = newVector3(0, 4 * data.s, 0)
	if options.Dark ~= false then
		data.emit(r2Flames, "soot", {
			Name = "FlameDark",
			Texture = tex.Flame,
			Flipbook = Grid4x4,
			FlipMode = OneShot,
			FlipRandom = false,
			Orientation = FacingCameraWorldUp,
			Rotation = newNumberRange(-12, 12),
			Color = cs(c.sootA),
			Size = ns(0, 0.7 * product, 0.5, 1.3 * product, 1, 0.95 * product),
			Transparency = ns(0, 0.3, 0.6, 0.45, 1, 1),
			Lifetime = newNumberRange(0.7, 1.1),
			Speed = newNumberRange(0.4, 1),
			Spread = 60,
			Acceleration = acceleration * 0.8,
			Drag = 1,
			LightEmission = 0,
			Rate = 4 * product2,
			ZOffset = -1.1,
		})
	end
	data.emit(r2Flames, "flame", {
		Name = "FlameBody",
		Texture = tex.Flame,
		Flipbook = Grid4x4,
		FlipMode = OneShot,
		FlipRandom = false,
		Orientation = FacingCameraWorldUp,
		Rotation = newNumberRange(-10, 10),
		Color = color,
		Size = ns(0, 0.55 * product, 0.5, 1.08 * product, 1, 0.75 * product),
		Transparency = ns(0, 0.12, 0.7, 0.3, 1, 1),
		Lifetime = newNumberRange(0.55, 0.9),
		Speed = newNumberRange(0.5, 1.3),
		Spread = 50,
		Acceleration = acceleration,
		Drag = 1.2,
		LightEmission = 0.3,
		Brightness = 1.8,
		Rate = 7 * product2,
		ZOffset = -0.75,
	})
	data.emit(r2Flames, "front", {
		Name = "FlameFront",
		Texture = tex.Flame,
		Flipbook = Grid4x4,
		FlipMode = OneShot,
		FlipRandom = false,
		Orientation = FacingCameraWorldUp,
		Rotation = newNumberRange(-10, 10),
		Color = color,
		Size = ns(0, 0.45 * product, 0.5, 0.9 * product, 1, 0.65 * product),
		Transparency = ns(0, 1, 0.2, 0.55, 0.7, 0.65, 1, 1),
		Lifetime = newNumberRange(0.5, 0.85),
		Speed = newNumberRange(0.9, 2),
		Spread = 60,
		Acceleration = acceleration,
		Drag = 1.2,
		LightEmission = 0.4,
		Brightness = 1.8,
		Rate = 2.4 * product2,
		ZOffset = 0.4,
	})
	data.emit(r2Flames, "flame", {
		Name = "FlameCore",
		Texture = tex.Flame,
		Flipbook = Grid4x4,
		FlipMode = OneShot,
		FlipRandom = false,
		Orientation = FacingCameraWorldUp,
		Rotation = newNumberRange(-8, 8),
		Color = cs(0, c.white, 0.5, c.hot, 1, c.main),
		Size = ns(0, 0.3 * product, 0.5, 0.6 * product, 1, 0.35 * product),
		Transparency = ns(0, 0.1, 0.7, 0.35, 1, 1),
		Lifetime = newNumberRange(0.4, 0.65),
		Speed = newNumberRange(0.4, 1),
		Spread = 40,
		Acceleration = acceleration,
		Drag = 1.2,
		LightEmission = 0.6,
		Brightness = 2.2,
		Rate = 4 * product2,
		ZOffset = -0.6,
	})
end

function CorruptEngine2.breath(self, p, options)
	local c, product = self.C, (options.Size or 1) * self.s
	local unit = options.Dir.Unit
	local r2Breath = put(
		self,
		"R2Breath",
		CFrame.fromMatrix(
			p * self.s,
			unit:Cross(if math.abs(unit.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis).Unit,
			unit
		),
		options.G
	)
	local result = self.emit(r2Breath, "breath", {
		Name = "Breath", Texture = options.Tex or tex.Flame, Flipbook = Grid4x4, FlipMode = OneShot, FlipRandom = false, Orientation = VelocityParallel,
		Rotation = rotation, Color = options.Colors or cs(0, c.white, 0.25, c.hot, 0.6, c.main, 1, c.deep), Size = ns(0, 0.5 * product, 0.45, 1.2 * product, 1, 0.8 * product),
		Transparency = ns(0, 0.15, 0.7, 0.35, 1, 1),
		Lifetime = options.Life or newNumberRange(0.5, 0.8), Speed = newNumberRange(
			(options.Speed or 3) * 0.75 * self.s,
			(options.Speed or 3) * 1.25 * self.s
		),
		Spread = options.Spread or 18, Drag = 2, Acceleration = newVector3(0, (options.Up or 2.5) * self.s, 0), LightEmission = options.LE
			or 0.5,
		Brightness = 2.4, Rate = options.Rate or 16, ZOffset = 0.1,
	})
	local every = options.Every or 2.8
	table.insert(self.updates, function(x)
		local v = math.sin(math.pi * math.clamp(x % every / every / 0.55, 0, 1)) ^ 1.5
		self.breathing = math.max(self.breathing, v)
		result.swell = v * 1.1 + 0.45
	end)
end

function CorruptEngine2.ribbon(data, p, options)
	local n = if SpearVFXKit.Mobile then 4 else options.N or 6
	local s, c = data.s, data.C
	local v = if p.G and data.groups[p.G] then data.groups[p.G][1].rest:Inverse() else CFrame.new()
	local list = {}
	local list2 = {}
	local list3 = {}
	for i = 0, n do
		list[i] = put(data, "R2Rib", CFrame.new(), p.G)
	end
	local c2 = options.C or { c.deep, c.main, c.hot }
	local function fade(p, p2: number)
		return 1 - (1 - p2) * sm(0, 0.16, p) * (1 - sm(options.Tail or 0.74, 1, p))
	end
	local function col(x)
		return if x < 0.5 then c2[1]:Lerp(c2[2], x * 2) else c2[2]:Lerp(c2[3], x * 2 - 1)
	end
	for i = 1, n do
		local children = (i - 1) / n
		local fraction = i / n
		local v2 = ({})
		local function beam(faceCamera, texture, brightness, lightEmission, p)
			return SpearVFXKit.beam(list[i - 1], list[i], {
				FaceCamera = faceCamera,
				Segments = if faceCamera then 18 else 12,
				LightEmission = lightEmission,
				Brightness = brightness,
				Texture = texture,
				ZOffset = options.Z or 0,
				Color = ColorSequence.new(col(children), col(fraction)),
				Transparency = NumberSequence.new(fade(children, p), fade(fraction, p)),
			})
		end
		if options.Band then
			v2.band = beam(false, "", options.Bright or 1.7, options.LE or 1, options.Band)
		end
		if options.Glow then
			v2.glow = beam(true, tex.Line, options.GlowBright or 2.5, 1, options.Glow)
		end
		list2[i] = v2
	end
	local from, to, wild = options.From or 0, options.To or 1, options.Wild or 0.42
	local list4 = {}
	local list5 = {}
	local list6 = {}
	for i = 0, n do
		list4[i], list5[i], list6[i] = p.at(from + (to - from) * i / n)
	end
	table.insert(data.updates, function(x)
		for i = 0, n do
			local fraction = i / n
			local item, item2 = list4[i], list6[i]
			local v2 = (options.R or 0.5) * (0.4 + 0.6 * sm(-0.1, 0.2, fraction)) * (1 - 0.65 * sm(0.8, 1, fraction))
			local angle = (options.Phase or 0)
				+ (options.Turns or 1.5) * (2 * math.pi) * fraction
				- (options.Spin or 1.5) * x
			v2 *= 1 + wild * math.noise(fraction * 2.6 - x * 0.55, options.Seed or 1.7, x * 0.35) * 1.6
			angle += wild * 2.2 * math.noise(fraction * 1.9 + x * 0.4, (options.Seed or 1.7) + 7)
			list3[i] = item + item2 * math.cos(angle) * v2 + newVector3(0, math.sin(angle) * v2 * 0.8, 0)
		end
		local v2
		for i = 0, n do
			local fraction = i / n
			local direction = (list3[math.min(n, i + 1)] - list3[math.max(0, i - 1)]).Unit
			local item = list5[i]
			local difference = item - direction * direction:Dot(item)
			local unit = if difference.Magnitude > 0.001 then difference.Unit else direction:Cross(Vector3.yAxis).Unit
			list[i].CFrame = v * CFrame.fromMatrix(list3[i] * s, direction, unit)
			local product = (options.W or 0.22)
				* s
				* math.sin(math.pi * math.clamp(fraction * 0.94 + 0.04, 0, 1)) ^ 0.6
				* (1 + (options.Swell or 0.38) * math.sin(fraction * 9 - x * (options.Flow or 3.4)))
			if i > 0 then
				local curveSize = (list3[i] - list3[i - 1]).Magnitude * s / 3
				for k, beam in list2[i] do
					local glowW = if k == "glow" then options.GlowW or 3.4 else 1
					local width0, width1 = v2 * glowW, product * glowW
					beam.CurveSize0 = curveSize
					beam.CurveSize1 = curveSize
					beam.Width0 = width0
					beam.Width1 = width1
				end
			end
			v2 = product
		end
	end)
end

function CorruptEngine2.ribbons(data, p, r, p2)
	local c = data.C
	CorruptEngine2.ribbon(data, p, {
		R = r,
		W = 0.22 * p2,
		Band = 0.28,
		Glow = 0.2,
		Turns = 1.55,
		Spin = 1.5,
		Seed = 1.7,
		Flow = 4,
	})
	if not SpearVFXKit.Mobile then
		CorruptEngine2.ribbon(data, p, {
			R = r * 1.05,
			W = 0.18 * p2,
			Band = 0.36,
			Glow = 0.28,
			Turns = -1.3,
			Phase = 2.4,
			Spin = -1.15,
			Wild = 0.48,
			Seed = 5.2,
			C = { c.hot, c.main, c.deep },
		})
	end
	CorruptEngine2.ribbon(data, p, {
		R = r * 1.25,
		W = 0.32 * p2,
		Glow = 0.08,
		GlowW = 1,
		GlowBright = 3,
		Turns = 2.05,
		Phase = 4.2,
		Spin = 2.3,
		Wild = 0.5,
		Seed = 9.4,
		C = { c.main, c.hot, c.white },
	})
	if not SpearVFXKit.Mobile then
		CorruptEngine2.ribbon(data, p, {
			R = r * 1.2,
			W = 0.46 * p2,
			Band = 0.2,
			LE = 0,
			Bright = 1,
			Z = -0.35,
			Turns = 1.5,
			Phase = -0.65,
			Spin = 1.42,
			Wild = 0.5,
			Seed = 2.6,
			Swell = 0.45,
			Flow = 2.4,
			C = { c.sootB, c.sootA, c.sootB },
		})
	end
end

function CorruptEngine2.corona(data, p, data2)
	local v = if data2.C then setmetatable(data2.C, { __index = data.C }) else data.C
	local n = if SpearVFXKit.Mobile then 5 else data2.N or 9
	for i = 1, n do
		local angle = i / n * (2 * math.pi)
		local vector = newVector3(math.cos(angle), 0, math.sin(angle))
		local r2Corona = put(
			data,
			"R2Corona",
			CFrame.fromMatrix((p + vector * data2.R) * data.s, vector:Cross(Vector3.yAxis), vector),
			data2.G
		)
		local product = data2.Size * data.s
		data.emit(r2Corona, "flame", {
			Name = "Corona", Texture = tex.Flame, Flipbook = Grid4x4, FlipMode = OneShot, FlipRandom = false, Orientation = VelocityParallel,
			Rotation = rotation, Rate = data2.Rate or 5, Lifetime = newNumberRange(0.35, 0.65), Speed = newNumberRange(1.3 * product, 2.6 * product),
			Spread = 12, LightEmission = data.C.le or 1, Brightness = 2.3, ZOffset = -0.2,
			Size = ns(0, 0.5 * product, 0.4, 1.2 * product, 1, 0.5 * product), Color = cs(0, v.hot, 0.35, v.main, 1, v.deep), Transparency = ns(0, 0.3, 0.4, 0.1, 1, 1),
		})
	end
end

function CorruptEngine2.haze(data, items, options)
	local c, product = data.C, (options.Size or 1) * data.s
	for _, item in items do
		local r2Haze = put(data, "R2Haze", CFrame.new(item * data.s))
		data.emit(r2Haze, "soot", {
			Name = "Haze", Texture = tex.Smoke, Flipbook = Grid4x4, FlipMode = OneShot, FlipRandom = false, Rate = options.Rate
				or 5,
			Lifetime = newNumberRange(1.1, 1.9), Speed = newNumberRange(0.2, 0.8), Spread = 180, Acceleration = Vector3.new(0.2, 1.5, 0), Drag = 1,
			RotSpeed = newNumberRange(-45, 45), LightEmission = 0, ZOffset = -0.9, Free = true,
			Size = ns(0, 0.7 * product, 0.5, 1.9 * product, 1, 2.8 * product), Color = cs(0, c.sootC or c.sootA, 0.35, c.sootA, 1, c.sootB), Transparency = ns(0, 1, 0.2, 0.35, 0.6, 0.6, 1, 1),
		})
		data.emit(r2Haze, "spark", {
			Name = "Embers",
			Texture = tex.Ember,
			Rate = options.Embers or 6,
			Lifetime = newNumberRange(1, 2.1),
			Speed = newNumberRange(0.5, 2.2),
			Spread = 180,
			Acceleration = Vector3.new(0.3, 1.9, 0),
			Drag = 0.7,
			Brightness = 4,
			Free = true,
			Size = ns(0, 0.2 * product, 0.7, 0.12 * product, 1, 0),
			Color = cs(0, c.hot, 0.5, c.main, 1, c.deep),
			Transparency = ns(0, 0, 0.7, 0.1, 1, 1),
		})
	end
end

function CorruptEngine2.bolts(self, options)
	local random = Random.new(options.Seed or 4)
	local s = self.s
	local list = {}
	for i = 1, if SpearVFXKit.Mobile then 1 else options.N or 2 do
		local v = { on = 0, next = i * 0.4, re = 0, pts = {}, seg = {} }
		for j = 1, 7 do
			v.pts[j] = put(self, "R2Bolt", CFrame.new())
		end
		for j = 1, 6 do
			local product = (options.Width or 0.11) * s
			v.seg[j] = SpearVFXKit.beam(v.pts[j], v.pts[j + 1], {
				Texture = "",
				Segments = 1,
				Width0 = product * (1.1 - j * 0.12),
				Width1 = product * (0.98 - j * 0.12),
				Brightness = 5,
				Color = cs(options.Color or self.C.bolt or self.C.hot),
			})
			v.seg[j].Enabled = false
		end
		list[i] = v
	end
	table.insert(self.updates, function(x)
		for _, item in list do
			if item.next <= x then
				if options.Pick then
					item.a, item.z = options.Pick(random)
				else
					local curve = options.Curves[random:NextInteger(1, #options.Curves)]
					local number = random:NextNumber(0.05, 0.75)
					local result = curve.at(number)
					local v, _, v2 = curve.at(math.min(1, number + random:NextNumber(0.15, 0.4)))
					local z = v + v2 * random:NextNumber(0.3, 1) * (options.Reach or 0.7) + Vector3.new(0, 0.2, 0)
					item.a = result
					item.z = z
				end
				local every = options.Every or { 0.35, 1.1 }
				item.on, item.next, item.re = x + random:NextNumber(0.13, 0.22), x + random:NextNumber(every[1], every[2]), 0
			end
			local enabled = x < item.on
			if enabled then self.flash = 1 end
			if enabled and item.re <= x then
				item.re = x + 0.045
				for i = 1, 7 do
					local jag = if i == 1 or i == 7 then 0 else options.Jag or 0.2
					item.pts[i].Position = (
						item.a:Lerp(item.z, (i - 1) / 6)
						+ newVector3(
							random:NextNumber(-jag, jag),
							random:NextNumber(-jag, jag),
							random:NextNumber(-jag, jag)
						)
					)
						* s
				end
			end
			for _, v in item.seg do
				v.Enabled = enabled
			end
		end
	end)
end

local function clear(cframe, p)
	local currentCamera = Workspace.CurrentCamera
	if currentCamera then
		return sm(0.75 * p, 1.35 * p, (currentCamera.CFrame.Position - cframe.Position).Magnitude)
	end
	return 1
end
function CorruptEngine2.toll(data, p, data2)
	local glyph = SpearVFXKit.glyph(
		data2.Atlas or CorruptEngine2.SigA,
		data2.Quad,
		data2.To * data.s,
		Workspace:FindFirstChild("Effects") or Workspace,
		{ Brightness = data2.Bright or 2.2, Color = data2.Color or data.C.main, Transparency = 1, DoubleSided = true }
	)
	glyph.part.Name = "R2Toll"
	data.bag:add(glyph.part)
	local attachment = put(data, "R2TollAt", CFrame.new(p * data.s), data2.G)
	table.insert(data.updates, function(x)
		local ratio = (x + (data2.Ph or 0)) % data2.Period / (data2.Life or 0.9)
		glyph.part.CFrame = attachment.WorldCFrame
			* CFrame.new(0, 0, (data2.Drift or 0) * math.min(ratio, 1) * data.s)
			* (if data2.Axis then SpearVFXKit.FACE_AXIS else CFrame.new())
		SpearVFXKit.setGlyph(
			glyph,
			data2.From / data2.To + (1 - data2.From / data2.To) * SpearVFXKit.outQuad(math.min(ratio, 1)),
			if ratio >= 1 then 1 else 1 - (1 - (data2.Alpha or 0.3)) * (1 - ratio ^ 1.4) * clear(glyph.part.CFrame, data2.To * data.s),
			x * (data2.Turn or 14)
		)
	end)
end
function CorruptEngine2.sigil(data, vector, data2)
	local glyph = SpearVFXKit.glyph(
		data2.Atlas,
		data2.Quad,
		data2.Size * data.s,
		Workspace:FindFirstChild("Effects") or Workspace,
		{ Brightness = data2.Bright or 1.8, Color = data2.Color or data.C.main, Transparency = 1, DoubleSided = true }
	)
	glyph.part.Name = "R2Sigil"
	data.bag:add(glyph.part)
	table.insert(data.updates, function(x)
		glyph.part.CFrame = data.handle.CFrame * CFrame.new((vector + newVector3(0, data2.Y or 0, 0)) * data.s)
		SpearVFXKit.setGlyph(
			glyph,
			0.94 + 0.06 * data.g,
			1 - (1 - (data2.Alpha or 0.5) + 0.22 * data.g) * clear(glyph.part.CFrame, data2.Size * data.s),
			x * (data2.Spin or 12)
		)
	end)
end
function CorruptEngine2.orbit(data, p, props)
	for i = 1, if SpearVFXKit.Mobile then math.ceil(props.N / 2) else props.N do
		local r2OrbA = put(data, "R2OrbA", CFrame.new())
		local r2OrbB = put(data, "R2OrbB", CFrame.new())
		local c, s = data.C, data.s
		local arc = props.Arc or 1.7
		local beam = SpearVFXKit.beam(r2OrbA, r2OrbB, {
			Texture = tex.Current,
			TextureMode = Enum.TextureMode.Wrap,
			TextureLength = 0.8 * s,
			TextureSpeed = -3,
			Width0 = (props.W or 0.3) * s,
			Width1 = 0.02,
			Color = cs(0, c.white, 0.35, c.hot, 1, c.main),
			Brightness = 4,
			Segments = 18,
			ZOffset = 0.1,
			Transparency = ns(0, 0, 0.6, 0.25, 1, 1),
		})
		local glow = data.glow(r2OrbA, tex.Star, props.Star or 1.1, c.white, 0.05, 3.2, 0.1)
		local cframe = CFrame.Angles(
			(props.Tilt or 0.5) * math.cos(i * 2.1),
			0,
			(props.Tilt or 0.5) * math.sin(i * 2.1 + 0.6)
		)
		local product = (props.R + (props.Step or 0) * i) * s
		local product2 = (props.Speed or 2.4) * (i % 2 == 0 and -1 or 1) * (i * 0.13 + 1)
		local ratio = i * (2 * math.pi) / props.N
		local curveSize = math.tan(arc / 4) * (4 / 3) * product
		beam.CurveSize0 = curveSize
		beam.CurveSize1 = curveSize
		table.insert(data.updates, function(x)
			local angle = x * product2 + ratio
			local sign = math.sign(product2)
			local angle2 = angle - arc * sign
			local function F(angle): CFrame
				return CFrame.new(p * s)
					* cframe
					* CFrame.fromMatrix(
						newVector3(math.cos(angle) * product, 0, math.sin(angle) * product),
						newVector3(math.sin(angle), 0, -math.cos(angle)) * sign,
						Vector3.yAxis
					)
			end
			r2OrbA.CFrame, r2OrbB.CFrame = F(angle), F(angle2)
			glow.img.Rotation = x * 90
		end)
	end
end

function CorruptEngine2.move(state, move)
	local handle, s = state.handle, state.s
	for seed, item in move do
		local group = state.groups[item.G]
		if group then
			local cframe = CFrame.new((item.P or Vector3.zero) * s)
			local inverse = cframe:Inverse()
			local vector = Vector3.zAxis
			local sum = Vector3.zero
			local phase = item.Phase or seed * 1.3
			local vector2 = Vector2.zero
			local v = 0
			local random = Random.new(seed)
			table.insert(state.movers, function(toll, p)
				local cframe2
				if item.K == "spin" then
					cframe2 = CFrame.Angles(0, item.Rate * toll + (item.Beat or 0) * state.g, 0)
				elseif item.K == "disc" then
					cframe2 = CFrame.fromAxisAngle(item.Axis, item.Rate * toll)
				elseif item.K == "bite" then
					local ratio = toll % (item.Every or 3.4) / (item.Every or 3.4)
					local product = sm(0.42, 0.74, ratio) * (1 - sm(0.8, 0.835, ratio))
					local product2 = sm(0.8, 0.835, ratio) * (1 - sm(0.86, 1, ratio))
					state.bite = math.max(state.bite, product2)
					cframe2 = CFrame.Angles(
						0,
						item.S
							* (
								math.sin(toll * 1.8) * 0.03
								+ (item.Open or 0.16) * product
								- (item.Shut or 0.07) * product2
							),
						0
					)
				elseif item.K == "wing" then
					local v2 = math.max(0, math.sin(toll * 0.62 + 0.4)) ^ 14 * math.sin(toll * 13) * 0.5
					cframe2 = CFrame.Angles(0, item.S * ((item.Amp or 0.06) * math.sin(toll * 1.5) + v2 * 0.16), 0)
						* CFrame.Angles(0, 0, item.S * ((item.Sweep or 0.1) * math.sin(toll * 1.5 + 0.7) + v2 * 0.35))
				elseif item.K == "hang" then
					local localVector = handle.CFrame:VectorToObjectSpace(Vector3.new(0, -1, 0))
					local z = math.cos(item.Max or 0.7)
					if z > localVector.Z then
						local vector3 = newVector3(localVector.X, localVector.Y, 0)
						if vector3.Magnitude > 0.001 then
							localVector = vector3.Unit * math.sqrt(1 - z * z) + newVector3(0, 0, z)
						else
							localVector = Vector3.zAxis
						end
					end
					sum += ((localVector - vector) * (item.Stiff or 60) - sum * (item.Damp or 3.2)) * p
					if item.Ring and toll >= v then
						v = toll + item.Ring
						sum += newVector3(
							random:NextNumber(0.8, 1.3) * (random:NextNumber() < 0.5 and -1 or 1),
							random:NextNumber(-0.3, 0.3),
							0
						)
							* (item.Kick or 2.2)
						state.toll = toll
					end
					vector = (vector + sum * p).Unit
					local unit = Vector3.yAxis:Cross(vector).Unit
					cframe2 = CFrame.fromMatrix(Vector3.zero, unit, vector:Cross(unit), vector)
				elseif item.K == "float" then
					local sum2 = item.D
						* (
							math.sin(toll * (item.Rate or 1.6) + phase) * (item.Amp or 0.06)
							+ (item.Out or 0)
							- (item.Snap or 0) * state.g
						)
						+ newVector3(0, math.cos(toll * 1.3 + phase) * 0.04, 0)
					cframe2 = CFrame.new(sum2 * s)
						* CFrame.Angles(
							(item.Tilt or 0.12) * math.sin(toll * 1.1 + phase),
							(item.Tilt or 0.12) * math.cos(toll * 1.4 + phase) + (item.Roll or 0) * toll,
							(item.Tilt or 0.12) * math.sin(toll * 0.9 + phase * 2)
						)
				elseif item.K == "look" then
					if toll >= v then
						v = toll + random:NextNumber(0.5, 1.9)
						vector2 = Vector2.new(random:NextNumber(-1, 1) * 0.5, random:NextNumber(-1, 1) * 0.42)
					end
					local vector2_2 = Vector2.new(vector.X, vector.Y)
					if not item.on then
						item.on = true
						vector2_2 = Vector2.zero
					end
					vector2_2 = vector2_2:Lerp(vector2, 1 - math.exp(-p * 13))
					vector = newVector3(vector2_2.X, vector2_2.Y, 0)
					cframe2 = CFrame.new(newVector3(0, 0, math.sin(toll * 1.7) * 0.07) * s)
						* CFrame.Angles(vector2_2.Y, 0, vector2_2.X)
				elseif item.K == "swell" then
					local v2 = 1 + (item.Amp or 0.06) * (state.g - 0.3)
					for _, v3 in group do
						v3.part.Size = v3.size * v2
						v3.w.C0 = CFrame.new((v3.rest.Position - cframe.Position) * v2 + cframe.Position)
							* v3.rest.Rotation
					end
					return
				end
				local product = cframe * cframe2 * inverse
				for _, v2 in group do
					v2.w.C0 = product * v2.rest
				end
			end)
		end
	end
end

local byRole = { flame = 0.72, front = 0.3, soot = 0.75, spark = 0.75, breath = 0.7 }
local count = 0
local count2 = 0
local function idle(cfg, model)
	local geo = _Batch3Engine.geom(model)
	if not geo then return nil end
	local cfgIdle = cfg.Idle
	local colors = cfg.Colors
	local bag = SpearVFXKit.bag()
	local product = model:GetScale() * (cfg.K or model:GetAttribute("K") or 1)
	local handle = geo.handle
	colors.white = colors.white or colors.hot:Lerp(Color3.new(1, 1, 1), 0.55)
	local sootA = colors.sootA or Color3.fromRGB(26, 8, 48)
	local sootB = colors.sootB or Color3.fromRGB(8, 4, 14)
	colors.sootA = sootA
	colors.sootB = sootB
	local v = {
		g = 0,
		geo = geo,
		model = model,
		handle = handle,
		bag = bag,
		C = colors,
		s = product,
		updates = {},
		movers = {},
		beams = {},
		flash = 0,
		bite = 0,
		breathing = 0,
		toll = -9,
		cfg = cfg,
		groups = {},
		level = 0,
	}
	for _, part in model:GetDescendants() do
		local grp = part:IsA("BasePart") and part:GetAttribute("Grp")
		local weld = grp and part:FindFirstChildOfClass("Weld")
		if weld then
			v.groups[grp] = v.groups[grp] or {}
			table.insert(v.groups[grp], { w = weld, rest = weld.C0, part = part, size = part.Size })
		end
	end
	bag:add(function()
		for _, group in v.groups do
			for _, v2 in group do
				if v2.w.Parent then
					v2.w.C0 = v2.rest
					v2.part.Size = v2.size
				end
			end
		end
	end)
	local states = {}
	function v.emit(p, role, state)
		if not state.Free then state.Locked = true end
		state.Free = nil
		local emitter = bag:add(SpearVFXKit.emitter(p, state))
		emitter.Archivable = false
		local state2 = { e = emitter, role = role, rate = emitter.Rate, swell = 1 }
		if not flag then
			emitter.Enabled = false
			state2.gate = true
		end
		table.insert(states, state2)
		return state2
	end
	function v.glow(p, tex, size, color, transparency, brightness, back, quad)
		local billboard = SpearVFXKit.billboard(tex, quad, size * product, p, {
			Color = color,
			Transparency = transparency,
			Brightness = brightness,
			CamOffset = newVector3(0, 0, back or -0.4),
			MaxDistance = 160,
		})
		bag:add(billboard.gui)
		return billboard
	end

	local list = {}
	local heart = cfgIdle.Heart or {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Material == Enum.Material.Neon then
			table.insert(list, {
				part,
				part.Color,
				part.Color:Lerp(Color3.new(), heart.Low or 0.3),
				part.Color:Lerp(Color3.new(1, 1, 1), heart.High or 0.4),
			})
		end
	end
	bag:add(function()
		for _, colors in list do
			if colors[1].Parent then colors[1].Color = colors[2] end
		end
	end)

	local shaft = cfgIdle.Shaft or { W = 1 }
	local r2ShaftA = put(
		v,
		"R2ShaftA",
		CFrame.fromMatrix(newVector3(0, 0, geo.butt - 0.2), -Vector3.zAxis, Vector3.yAxis)
	)
	local r2ShaftB = put(
		v,
		"R2ShaftB",
		CFrame.fromMatrix(newVector3(0, 0, -(shaft.To or 1.6) * product), -Vector3.zAxis, Vector3.yAxis)
	)
	for _, v2 in {
		{ tex.Glow, 0.42, 1.2, cs(0, colors.deep, 0.6, colors.main, 1, colors.hot), 2.3, 0.3, nil, 0, -0.2 },
		{ tex.Sheet, 0.3, 0.92, cs(0, colors.deep, 0.5, colors.main, 1, colors.hot), 3, 0.06, 2.2, 1.7, 0 },
		{ tex.Current, 0.24, 0.72, cs(0, colors.main, 1, colors.hot), 3.2, 0.05, 1.7, 2.4, 0.06 },
		{ tex.Current, 0.1, 0.24, cs(0, colors.hot, 0.5, colors.white, 1, colors.hot), 3.7, 0.05, 1.3, 3, 0.14 },
	} do
		local b = SpearVFXKit.beam(r2ShaftA, r2ShaftB, {
			Texture = v2[1],
			TextureMode = if v2[7] then Enum.TextureMode.Wrap else Enum.TextureMode.Stretch,
			TextureLength = (v2[7] or 1) * product,
			TextureSpeed = -v2[8],
			Width0 = v2[2] * shaft.W * product,
			Width1 = v2[3] * shaft.W * product,
			Color = v2[4],
			Brightness = v2[5],
			ZOffset = v2[9],
			Segments = 16,
			Transparency = ns(0, 1, 0.18, v2[6], 0.78, v2[6], 1, 1),
		})
		table.insert(v.beams, { b = b, br = v2[5], sp = -v2[8], ph = 0 })
	end
	local list2 = {}
	for _, glow in cfgIdle.Glows or {} do
		local r2Glow = put(v, "R2Glow", CFrame.new((glow.At or cfg.Points.Core) * product), glow.G)
		table.insert(list2, {
			bb = v.glow(
				r2Glow,
				glow.Tex or tex.Glow,
				glow.Size,
				glow.Color or colors.main,
				glow.Alpha or 0.4,
				glow.Bright or 2,
				glow.Back,
				glow.Quad
			),
			q = glow,
			a = glow.Alpha or 0.4,
		})
	end
	local light = if SpearVFXKit.Mobile or not cfgIdle.Light
		then nil
		else SpearVFXKit.light(
			put(v, "R2Light", CFrame.new((cfg.Points.Core + Vector3.new(0, 0.7, 0)) * product)),
			cfgIdle.Light.Color or colors.main,
			cfgIdle.Light.Range or 11,
			1
		)
	cfgIdle.Build(v, CorruptEngine2)
	if cfgIdle.Move then CorruptEngine2.move(v, cfgIdle.Move) end
	local function wantFull(): number
		local parent = model.Parent
		if not parent or not parent:FindFirstChildOfClass("Humanoid") then return 1 end
		if
			model:GetAttribute("SpearFxBoost") == true
			or parent:GetAttribute("SpearFxBoost") == true
			or parent:GetAttribute("SpearInHand") == true
			or parent:GetAttribute("SpearDrawn") == true
		then
			return 1
		end
		local player = Players:GetPlayerFromCharacter(parent)
		return if player and player:GetAttribute("IsThrowing") == true then 1 else 0
	end
	count += 1
	count2 += 1
	bag:add(function() count -= 1 end)
	local _now = os.clock()
	local lastTime = os.clock()
	local v2 = count2
	local lastValue = false
	local enabled = true
	local sum = 0
	local endTime = 0
	local level = wantFull()
	local beat = heart.Beat or 1.7
	v.level = level
	local function step()
		v2 += 1
		local now = os.clock()
		local currentCamera = Workspace.CurrentCamera
		local distance = if currentCamera then (currentCamera.CFrame.Position - handle.Position).Magnitude else 0
		if (distance < 125) ~= enabled then
			enabled = distance < 125

			for _, state in states do
				state.e.Enabled = enabled and not state.gate
			end

			for _, beam in v.beams do
				beam.b.Enabled = enabled
			end
		end
		if
			not enabled
			or not FxClock.InTick and (distance > 42 and v2 % 3 ~= 0 or count > 3 and distance > 16 and v2 % 2 ~= 0)
		then
			return
		end
		local elapsed = math.min(now - lastTime, 0.07)
		lastTime = now
		if now >= endTime then
			endTime = now + 0.1
			level = wantFull()
			local flag2 = distance > 55
			for _, state in states do
				if state.gate and flag then
					state.gate = nil
					state.e.Enabled = enabled
				end
				if
					flag2 ~= lastValue
					and (state.role == "soot" or state.role == "spark" or state.role == "front")
					and not state.gate
				then
					state.e.Enabled = not flag2
				end
				local v3 = byRole[state.role] or 1
				state.e.Rate = state.rate * (v3 + (1 - v3) * v.level) * state.swell
			end
			lastValue = flag2
		end
		v.level += (level - v.level) * (1 - math.exp(-elapsed / (level > v.level and 0.22 or 0.9)))
		sum += elapsed * (1 + 0.4 * v.level)
		local currentSum = sum
		local ratio = currentSum % beat / beat
		local sum2 = math.exp(-((ratio - 0.08) / 0.05) ^ 2) + math.exp(-((ratio - 0.27) / 0.06) ^ 2) * 0.6
		v.g = math.clamp(
			sum2 * 0.8
				+ 0.2
				+ 0.16 * math.noise(currentSum * 3.1, 2.2)
				+ v.flash * 0.3
				+ v.breathing * 0.35
				+ v.bite * 0.5,
			0,
			1.15
		)
		v.flash, v.breathing, v.bite = 0, 0, 0
		for _, update in v.updates do
			update(currentSum)
		end
		v.mdt = (v.mdt or 0) + elapsed
		if v.level > 0.3 or v2 % 2 == 0 then
			for _, mover in v.movers do
				mover(currentSum, math.min(v.mdt, 0.1))
			end
			v.mdt = 0
		end
		for _, item in list do
			item[1].Color = item[3]:Lerp(item[4], math.min(1, v.g))
		end
		local v3 = 0.88 + 0.27 * v.level
		for _, beam in v.beams do
			beam.b.Brightness = beam.br * v3 * (0.86 + 0.28 * (if beam.ph % 2 == 0 then v.g else 1 - v.g))
			if v2 % 12 == 0 and beam.sp ~= 0 then
				beam.b.TextureSpeed = beam.sp * (0.8 + 0.5 * v.level)
			end
		end
		for _, item in list2 do
			local difference = item.a - (item.q.Beat or 0.22) * (v.g - 0.3)
			item.bb.img.ImageTransparency = if item.q.Quad
				then 1 - (1 - difference) * sm(0.75, 1.35, distance / (item.q.Size * product))
				else difference
			if item.q.Spin then item.bb.img.Rotation = item.q.Spin * currentSum end
			local v4 = 1 + (item.q.Swell or 0.18) * (v.g - 0.3)
			item.bb.img.Size = UDim2.fromScale(v4, v4)
		end
		if light then
			light.Brightness = (cfgIdle.Light.Bright or 1.3) * (0.18 + 0.42 * v.level) * (0.55 + 0.8 * v.g)
		end
	end
	bag:add(FxClock.Connect(function()
		local success, result = pcall(step)
		if not success then
			warn("[R2 spear] " .. tostring(cfg.Name), result)
			bag:destroy()
		end
	end))
	step()
	return { Update = function() end, Destroy = function() bag:destroy() end }
end

function CorruptEngine2.Make(cfg)
	local result = _Batch3Engine.Make(cfg)
	function result.StartIdle(model)
		return idle(cfg, model)
	end
	return result
end
return CorruptEngine2