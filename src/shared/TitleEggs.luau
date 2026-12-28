local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TitleEggs = {}
local newVector3, newCFrame = Vector3.new, CFrame.new
local sin = math.sin
local rad, max = math.rad, math.max
local _ = Color3.new(1, 1, 1)
local function C(red, green, blue): Color3
	return Color3.fromRGB(red, green, blue)
end
local function s(p, p2, value: number?): number
	return sin(p * 2 * math.pi / p2 + (value or 0))
end
local function sm(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function win(p, p2, p3, p4, p5, p6)
	local remainder = p % p2
	return sm((remainder - p3) / (p4 - p3)) * (1 - sm((remainder - p5) / (p6 - p5)))
end
TitleEggs.TOP2 = 3.05
TitleEggs.BASE4 = 2.75
local function hover4(p)
	return TitleEggs.BASE4 + 0.16 * s(p, 5)
end
local function flex(p)
	return win(p, 7, 0.7, 1.15, 3.1, 3.5), win(p, 7, 3.7, 4.1, 6, 6.5)
end

function TitleEggs.Poses(data)
	local list = data.List
	function list.Egg1(p)
		local result = win(p, 8, 5, 5.6, 6.6, 7.2)
		return {
			W = { -12 + 1.6 * s(p, 4), 10, 0 },
			N = { 12 + 6 * result, -8 + 20 * result, 0 },
			RA = { -8, 38, 24, 74 },
			LA = { 46, 6, 10, 66, 10 },
			RL = { -8, 9, 6, 12 },
			LL = { 72, 5, 76, 0 },
		}
	end
	data.Float.Egg2 = TitleEggs.TOP2
	function list.Egg2(p)
		local result = s(p, 3.1)
		return {
			float = TitleEggs.TOP2 + 0.03 * s(p, 1.55),
			root = { 0, 0, 0, 0, 0, 2.2 * result },
			W = { 6, 0, -2.6 * result },
			N = { -7, 16 * s(p, 9), 1.4 * result },
			RA = { 50, -10, 58, 92 },
			LA = { 44, -8, 62, 96 },
			RL = { 2, 13, 5, 12 },
			LL = { 2, 13, 5, 12 },
		}
	end
	data.Float.Egg3 = 1.72
	data.View.Egg3 = 1.64
	function list.Egg3(p)
		local result = win(p, 9, 5.4, 6.1, 7.2, 8)
		return {
			float = 1.72,
			seat = true,
			W = { 2 + s(p, 4.6), 0, -7 },
			N = { -8 + 10 * result, 10 - 22 * result, 9 * (1 - result) },
			RA = { 34, 22, 0, 52 },
			LA = { 58, 30, 26, 112 - 34 * result, 0 },
			RL = { 92, -13, 66 },
			LL = { 88, 13, 84 },
		}
	end
	data.Float.Egg4 = TitleEggs.BASE4
	data.View.Egg4 = 1.62
	function list.Egg4(p)
		local v, v2 = flex(p)
		local remaining = 1 - max(v, v2)
		local product = 2.2 * s(p, 0.16) * max(v, v2)
		return {
			float = hover4(p), W = { 7 + 3 * v - 12 * v2, 12 * v2, 0 },
			N = { 5 * v - 6 * v2, 8 * s(p, 7) * remaining + 20 * v2, 0 },
			RA = {
				remaining * -6 + 4 * v + 48 * v2,
				remaining * 30 + 88 * v + 24 * v2,
				remaining * 0 - 86 * v + 60 * v2,
				remaining * 40 + (112 + product) * v + (74 + product) * v2,
			},
			LA = {
				remaining * -6 + 4 * v - 30 * v2,
				remaining * 30 + 88 * v + 34 * v2,
				remaining * 0 - 86 * v + 20 * v2,
				remaining * 40 + (112 + product) * v + 60 * v2,
			},
			RL = { 3, 12, 6, 14 }, LL = { 3 + 9 * v2, 12, 6 + 12 * v2, 14 },
		}
	end
end
function TitleEggs.Stances(self, p, callback)
	function self.Egg1(_, _)
		return { 0, -0.52, -0.98, 0.03, 0.74, 0.68, lead = 4.5, pole = { 0.8, -0.6, 0.1 } }
	end
	function self.Egg2(_, p)
		p.LA = { 44, 2, 58, 100 }
		return { 0, -0.52, -0.98, 0.03, 0.74, 0.68, lead = 4.5, pole = { 0.8, -0.6, 0.1 } }
	end
	function self.Egg3(_, _)
		return { 1.5, -0.86, -1.05, 0.03, 1, 0.02, lead = 3.7, up = true, pole = { 0.9, -0.6, 0.3 } }
	end
	function self.Egg4(p2, _)
		local v, v2 = flex(p2)
		local max2 = max(v, v2)
		return p.mix(
			{ 0.6, -0.5, -0.9, 0.06, 1, 0, lead = 3.6, up = true },
			{ 0.34, 1.6, -0.25, 0.08, 1, -0.05, lead = 3.4 },
			max2
		)
	end
	callback({ "Egg1" }, { W = { 3, 0, 0 }, LA = { -8, 38, 24, 74 }, e = "hop", k = 1 })
	callback({ "Egg2" }, { W = { 5, 0, 0 }, LA = { 44, 2, 58, 100 }, e = "stomp", k = 2 })
	callback({ "Egg3" }, {
		f = 0.45,
		W = { 5, 0, 0 },
		N = { 3, 0, 0 },
		LA = { 20, 34, 0, 34, 30 },
		RL = { -10, 4, 26 },
		LL = { 20, 4, 58 },
		e = "drop",
		k = 1,
	})
	callback({ "Egg4" }, {
		f = 0.7,
		W = { 6, 0, 0 },
		N = { 4, 0, 0 },
		LA = { 74, 30, 0, 22, 62 },
		RL = { 58, 30, 104 },
		LL = { -6, 4, 20 },
		e = "drop",
		k = 2,
	})
end

local function shell(data, childName: string, h: number, callback, options)
	options = options or {}
	local eggStrikeAssets = ReplicatedStorage:FindFirstChild("EggStrikeAssets")
	local eggStrikeAsset = eggStrikeAssets and eggStrikeAssets:FindFirstChild(childName)
	local entry = require(script.Parent:WaitForChild("EggStrikeProfiles"))[childName]
	local v = { parts = {}, at = {}, H = h }
	if not eggStrikeAsset or not entry then
		function v.set() end
		return v
	end
	local ratio = h / entry.H
	local target = newVector3(entry.Pc.X, 0, entry.Pc.Z)
	local rotation = (
		CFrame.lookAt(Vector3.zero, Vector3.new(0, 0, -1))
		* CFrame.lookAt(Vector3.zero, target):Inverse()
	).Rotation
	local function take(part)
		local titleProp = part:Clone()
		titleProp:ClearAllChildren()
		titleProp.Name, titleProp.LocalTransparencyModifier = "TitleProp", 1
		titleProp.Size *= ratio
		titleProp.Anchored = true
		titleProp.CanCollide = false
		titleProp.CanQuery = false
		titleProp.CanTouch = false
		titleProp.CastShadow = false
		titleProp.Archivable = false
		titleProp.CFrame, titleProp.Parent = newCFrame(0, -500, 0), data.folder
		table.insert(data.props, titleProp)
		table.insert(v.parts, titleProp)
		table.insert(v.at, rotation * (part.CFrame.Rotation + part.Position * ratio))
	end
	for _, part in ipairs(eggStrikeAsset:GetChildren()) do
		if part:IsA("BasePart") and part.Name ~= "Core" and callback(part.Name, part.Position.Y / entry.H) then
			take(part)
			if options.kids ~= false then
				for _, part2 in ipairs(part:GetDescendants()) do
					if part2:IsA("BasePart") and (not data.low or not part2.Name:find("_D")) then
						take(part2)
					end
				end
			end
		end
	end
	function v.set(value, value2: number?)
		for i, part in ipairs(v.parts) do
			local vector = v.at[i]
			part.CFrame = value
				* (if value2 and value2 ~= 0 then vector + newVector3(vector.X, 0, vector.Z) * value2 else vector)
		end
	end
	return v
end
TitleEggs.Shell = shell

function TitleEggs.Looks(_, callback, data)
	local k = data.K
	local t = data.K.T
	local face = data.FACE
	local materialNeon, smoothPlastic = Enum.Material.Neon, Enum.Material.SmoothPlastic
	local function neon(color, p): Color3
		return Color3.new((color.R ^ 2.2 * p) ^ 0.4545, (color.G ^ 2.2 * p) ^ 0.4545, (color.B ^ 2.2 * p) ^ 0.4545)
	end
	local function place(object, p, callback, p2)
		object:tick(function(object, p3)
			local result = object:W("idle")
			object:alpha(p.parts, result)
			if p2 then object:alpha(p2, result) end
			if result > 0.01 then callback(object, p3, result) end
		end)
	end

	callback("Egg1", C(150, 226, 92), C(246, 240, 190), { "shard", 0.6 }, function(object)
		local meadow = shell(object, "Meadow", 3.3, function(_, p) return p < 0.24 end)
		place(
			object,
			meadow,
			function(p, _)
				meadow.set(
					p.feetCF
						* newCFrame(-0.62, 0.98, -1.12)
						* CFrame.Angles(math.pi, 0.5, 0)
						* CFrame.Angles(0.05, 0, -0.06)
				)
			end
		)
		local boxes = {}
		for i = 1, 6 do
			boxes[i] = object:box(
				Vector3.new(0.34, 0.1, 0.26) * (i * 0.1 + 0.7),
				if i % 2 == 0 then C(240, 223, 169) else C(150, 200, 96),
				smoothPlastic
			)
		end
		object:tick(function(object)
			local result = object:W("idle")
			object:alpha(boxes, result)
			if result > 0.01 then
				for ry, box in ipairs(boxes) do
					box.CFrame = object.feetCF
						* CFrame.Angles(0, ry * 1.1 + 0.4, 0)
						* newCFrame(0, 0.06, -1.5 - 0.22 * (ry % 3))
						* CFrame.Angles(0.12 * ry, ry, 0.1)
				end
			end
		end)
		object:layer("base", "body", "mote", 5, { s = 0.7, shape = "Box", sp = 0.4 })
		data.floorGlow(object, "idle", 5, object.c, 0.35)
	end, { trail = { "wisp", 0.18 } })

	callback("Egg2", C(255, 112, 30), C(255, 214, 120), { "flame", 0.42 }, function(object)
		local volcano = shell(
			object,
			"Volcano",
			3.35,
			function(kind, p)
				return kind ~= "Chip" and kind ~= "Ring3" and kind ~= "Ring4" and p < 0.72
			end
		)
		local ball = object:ball(2.05, neon(object.c, 0.5), materialNeon, Vector3.new(1, 1.2, 1))
		place(object, volcano, function(p, p2)
			local result = s(p.pt, 3.1)
			local cframe = p.feetCF * CFrame.Angles(0, 0, (rad(2.2 * result)))
			local v = max(0, s(p2, 1.4)) * 0.02 + 0.02
			volcano.set(cframe, v)
			ball.CFrame = cframe * newCFrame(0, 1.407, 0)
			ball.Color = neon(object.c, 0.42 + 0.16 * s(p2, 1.4))
		end, { ball })
		data.cracks(object, "idle", 6.4, object.c, function(p)
			return 0.55 + 0.25 * s(p, 1.4)
		end)
		object:light("idle", "feet", object.c, 1.6, 10)
		object:layer("idle", "feet", "spark", 9, { s = 0.7, sp = 0.35, spread = Vector2.new(30, 30) })
		object:layer("idle", "feet", "flame", 7, { s = 0.42, spread = Vector2.new(70, 70), sp = 0.4 })
		object:cyc(7, 3.4, function()
			data.shock(object, 5, object.c)
			data.burst(object, object.feetCF * newCFrame(0, 0.3, 0), {
				{ "flame", 16, { s = 0.6, spread = Vector2.new(80, 80), sp = 1.6 } },
				{ "spark", 14, { s = 0.7 } },
			})
		end)
	end, { trail = { "flame", 0.2 } })

	callback("Egg3", C(196, 70, 255), C(240, 196, 255), { "shard", 0.7 }, function(object)
		local broodThrone = ReplicatedStorage.Assets:WaitForChild("BroodThrone", 10)
		local parts = {}
		local cframes = {}
		if broodThrone then
			for _, child in ipairs(broodThrone:GetChildren()) do
				local titleProp = child:Clone()
				titleProp.Name, titleProp.LocalTransparencyModifier, titleProp.Archivable = "TitleProp", 1, false
				titleProp.CFrame, titleProp.Parent = newCFrame(0, -500, 0), object.folder
				table.insert(object.props, titleProp)
				table.insert(parts, titleProp)
				table.insert(cframes, newCFrame(child:GetAttribute("C")) * CFrame.Angles(0, math.pi, 0))
				if child.Name == "Glow" then parts.glow = titleProp end
			end
		end
		place(object, { parts = parts }, function(p, p2, _)
			local cframe = p.feetCF * newCFrame(0, 1.72 - 6 * (1 - sm(p.pt / 0.6)), 0)
			for i, part in ipairs(parts) do
				part.CFrame = cframe * cframes[i]
			end
			if parts.glow then
				parts.glow.Color = neon(object.c, 0.62 + 0.24 * s(p2, 2.6))
			end
		end)
		object:flat(
			"idle",
			{ tex = t.sigil, size = 10, c = object.c, b = 2.6, le = 0.3 },
			function(p, p2)
				return { cf = p.feetCF * newCFrame(0, 0.16, 0), spin = p2 * 0.24, a = 0.55 }
			end
		)
		object:flat(
			"idle",
			{ tex = t.rays, size = 13, c = object.c, b = 1.6, le = 0.5 },
			function(p, p2)
				return { cf = p.feetCF * newCFrame(0, 5, 4.4) * face, spin = p2 * 0.14, a = 0.4 }
			end
		)
		data.cracks(object, "idle", 8, object.c, function(p)
			return 0.45 + 0.2 * s(p, 2.6)
		end)
		object:light("idle", "chest", object.c, 1.2, 9)
		object:layer("idle", "body", "mote", 14, { s = 1, shape = "Box", sp = 0.7 })
		object:layer("idle", "feet", "wispUp", 5, { s = 0.5, spread = Vector2.new(75, 75), sp = 0.5 })
		object:every(
			"idle",
			1.6,
			1.6,
			function()
				data.burst(object, object.feetCF * newCFrame((math.random() - 0.5) * 6, 3 + 3 * math.random(), 1.6), {
					{ "bolt", 2, { s = 0.7 } },
					{ "spark", 7, { s = 0.7 } },
				})
			end
		)
	end, { tag = 3.2, trail = { "wisp", 0.24 } })

	callback("Egg4", C(255, 196, 62), C(255, 246, 206), { "spark", 1.1 }, function(object)
		local celestial = shell(
			object,
			"Celestial",
			9.4,
			function(kind, p)
				return p < 0.42 and kind ~= "Ring1" and kind ~= "Ring2" and kind ~= "Chip"
			end
		)
		local celestial2 = shell(object, "Celestial", 7.708, function(_, p) return p > 0.7 end)
		local ball = object:ball(1, neon(C(255, 190, 70), 0.6), materialNeon, Vector3.new(3, 0.5, 3))
		local list = {}
		local list2 = { "Meadow", "Volcano", "Frostpeak", "Umbral", "Lagoon", "Paradise", "JadeRuins", "Abyss" }
		for i, item in ipairs(list2) do
			if not object.low or i % 2 == 0 then
				local child = ReplicatedStorage:FindFirstChild("WorldEggsV3")
					and ReplicatedStorage.WorldEggsV3:FindFirstChild(item .. "_Egg")
				local parts = {}
				if child then
					local clone = child:Clone()
					clone:PivotTo(CFrame.identity)
					local y = clone:GetExtentsSize().Y
					clone:ScaleTo(clone:GetScale() * 1.25 / y)
					clone:PivotTo(CFrame.identity)
					for _, part in ipairs(clone:GetDescendants()) do
						if part:IsA("BasePart") and part.Transparency < 0.95 then
							table.insert(parts, part)
						end
					end
					for _, part in ipairs(parts) do
						local cframe = part.CFrame
						part:ClearAllChildren()
						part.Name = "TitleProp"
						part.LocalTransparencyModifier = 1
						part.Anchored = true
						part.CanCollide = false
						part.CanQuery = false
						part.CanTouch = false
						part.CastShadow = false
						part.Archivable = false
						part:SetAttribute("At", cframe)
						part.CFrame, part.Parent = newCFrame(0, -500, 0), object.folder
						table.insert(object.props, part)
					end
					clone:Destroy()
				end
				list[#list + 1] = { parts = parts, a = (i - 1) / #list2 * 2 * math.pi }
			end
		end
		local sum = 0
		place(object, celestial, function(object, p, p2)
			local v, v2 = flex(object.pt)
			local max2 = max(v, v2)
			sum += (max2 - sum) * 0.12
			local result = sm(object.pt / 0.7)
			local cframe = object.feetCF * newCFrame(0, hover4(object.pt) - 2.45 - 6 * (1 - result), 0)
			celestial.set(cframe * CFrame.Angles(0, 0.03 * s(p, 6), 0), sum * 0.05 + 0.03)
			ball.CFrame = cframe * newCFrame(0, 2.2, 0)
			ball.Color = neon(C(255, 190, 70), sum * 0.3 + 0.5)
			object:alpha(celestial2.parts, p2)
			celestial2.set(
				object.feetCF
					* newCFrame(0, hover4(object.pt) + 0.5 + sum * 0.5 + 0.14 * s(p, 3.8) + 5 * (1 - result), 0)
					* CFrame.Angles(0, p * 0.5, 0),
				sum * 0.06
			)
			for _, item in ipairs(list) do
				object:alpha(item.parts, p2)
				local v3 = sum * 0.7 + 4.5
				local cframe2 = object.feetCF
					* CFrame.Angles(0, item.a + p * 0.42, 0)
					* newCFrame(0, hover4(object.pt) + 1.4 + sin(item.a * 2 + p * 0.9) * 0.8, -v3 * result)
					* CFrame.Angles(0.15, p * 1.1 + item.a, 0)
				for _, part in ipairs(item.parts) do
					part.CFrame = cframe2 * part:GetAttribute("At")
				end
			end
		end, { ball })
		local function peak(x)
			data.shock(object, 8 * x, object.l, 0.7)
			data.shock(object, 6 * x, object.c, 0.6)
			k.Crack(object.folder, object.feetCF, { r = 4.4 * x, c = object.c, hold = 1.2 })
			data.burst(object, object.feetCF * newCFrame(0, TitleEggs.BASE4 + 2, 0), {
				{ "spark", 34, { s = 1, sp = 1.4 } },
				{ "glint", 7, { s = 0.8, sp = 9 } },
				{ "shard", 14, { s = 0.5, c = C(255, 214, 110), sp = 1.1 } },
			})
		end
		object:cyc(7, 1.12, function() peak(1) end)
		object:cyc(7, 4.08, function() peak(0.8) end)

		object:flat(
			"idle",
			{ tex = t.mandala, size = 11, c = object.c, b = 2, le = 0.4 },
			function(p, p2)
				return {
					cf = p.feetCF * newCFrame(0, TitleEggs.BASE4 + 2.4, 3.2) * face,
					spin = -p2 * 0.2,
					a = sum * 0.3 + 0.16,
				}
			end
		)
		object:flat(
			"idle",
			{ tex = t.rays, size = 17, c = C(255, 176, 50), b = 2, le = 0.5 },
			function(p, p2)
				return {
					cf = p.feetCF * newCFrame(0, TitleEggs.BASE4 + 2.4, 3.4) * face,
					spin = p2 * 0.16,
					a = sum * 0.32 + 0.2,
				}
			end
		)
		object:flat(
			"idle",
			{ tex = t.sigil, size = 11, c = object.c, b = 2.6, le = 0.4 },
			function(p, p2)
				return { cf = p.feetCF * newCFrame(0, 0.16, 0), spin = -p2 * 0.3, a = 0.6 }
			end
		)
		object:light("idle", "chest", C(255, 214, 130), 1.4, 11)
		object:layer("idle", "body", "mote", 20, { s = 1.1, shape = "Box", sp = 0.8 })
		object:layer("idle", "feet", "spark", 12, { s = 0.8, sp = 0.4, spread = Vector2.new(40, 40) })
	end, { tag = 2.2, trail = { "spark", 0.5 } })
end
function TitleEggs.Motifs(self, callback, p)
	function self.Egg1(p)
		callback(p, "burst", "motif", 0.5, { c = C(170, 232, 110), l = C(250, 246, 210) })
	end
	function self.Egg2(p2)
		callback(p2, "fire", "motifLoop", 0.8, { c = C(255, 96, 28), l = C(255, 220, 120), g = -2, le = 0.7 })
		p.rise(p2, "fire", 4, 0.5, { mode = "motifLoop", c = C(255, 96, 28), l = C(255, 214, 110), k = "idle" })
	end
	function self.Egg3(p2)
		callback(p2, "crystal", "motif", 0.6, { c = C(196, 80, 255), l = C(240, 206, 255), le = 0.4 })
		p.rise(p2, "crystal", 3, 0.5, { c = C(190, 74, 255), l = C(236, 200, 255), k = "idle" })
	end
	function self.Egg4(p2)
		callback(p2, "crowns", "motif", 0.7, { c = C(255, 196, 60), l = C(255, 252, 226) })
		p.rise(p2, "crowns", 2.4, 0.55, { c = C(255, 192, 56), l = C(255, 250, 220), k = "idle" })
	end
end
return TitleEggs