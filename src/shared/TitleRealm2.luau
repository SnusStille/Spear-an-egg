local TitleRealm2 = {}
local newVector3, newVector2, newCFrame = Vector3.new, Vector2.new, CFrame.new
local sin, cos = math.sin, math.cos
local max = math.max
local white = Color3.new(1, 1, 1)
local black = Color3.new()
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
	for i = 1, 5 do
		result[i] = lerp(list[i] or 0, list2[i] or 0, t)
	end

	return result
end

local function lbUp(p)
	return win(p, 6.4, 2.9, 3.6, 4.5, 5.4)
end

local function toss(x)
	local v = x % 2.4 / 2.4
	v = math.clamp((v - 0.18) / 0.62, 0, 1)
	return 4 * v * (1 - v)
end

local function imHit(p): number
	return max(
		win(p, 8.4, 2.56, 2.62, 2.66, 2.86),
		max(win(p, 8.4, 2.86, 2.92, 2.96, 3.16), win(p, 8.4, 3.16, 3.22, 3.28, 3.7))
	)
end
local function imOpen(p)
	return win(p, 8.4, 5, 5.22, 6.6, 7.8)
end

local function ovUp(p)
	return win(p, 9, 4.1, 4.9, 5.35, 5.5)
end
local function ovDown(p)
	return win(p, 9, 5.36, 5.52, 6.1, 7.2)
end

local function kgUp(p)
	return win(p, 7, 3.1, 3.8, 5.2, 6)
end

function TitleRealm2.Poses(data)
	local list = data.List
	function list.Lightbearer(p)
		local lbUp2 = lbUp(p)
		return {
			W = { 3 + 6 * lbUp2, 10 - 6 * lbUp2, 0 },
			N = { -6 + 26 * lbUp2, 12 - 8 * lbUp2, 0 },
			RA = { -8, 34, 24, 70 },
			LA = { 62 + 86 * lbUp2, 8 + 6 * lbUp2, 10 - 10 * lbUp2, 74 - 56 * lbUp2, 46 },
			RL = { -2, 8, 3, 14 },
			LL = { 10, 7, 14, 6 },
		}
	end
	function list.Shadowbound(p)
		local result = win(p, 7.4, 3.4, 4.1, 5.2, 6.2)
		return {
			W = { -7 + 1.4 * s(p, 4.2), 8 - 18 * result, 4 },
			N = { -12 + 14 * result, -10 + 34 * result, 9 - 6 * result },
			RA = { 10, 18, 0, 26, 20 },
			LA = { 22 + 42 * result, 20 + 14 * result, 8, 44 + 22 * result, 30 },
			RL = { -8, 9, 8, 14 },
			LL = { 16, 9, 24, 4 },
		}
	end
	function list.Watcher(p)
		return {
			W = { 3 + s(p, 5), 0, 0 },
			N = { -3, 20 * s(p, 10), 0 },
			RA = { 44, -12, 40, 66 },
			LA = { 44, -12, 40, 66 },
			RL = { 0, 13, 4, 16 },
			LL = { 0, 13, 4, 16 },
		}
	end
	function list.EclipseHunter(p)
		local toss2 = toss(p)
		return {
			W = { 4, 8, 0 },
			N = { -14 + 24 * toss2, 14, 0 },
			RA = { -8, 36, 24, 74 },
			LA = { 54 + 8 * toss2, 6, 12, 76 - 14 * toss2, 52 },
			RL = { -4, 8, 3, 14 },
			LL = { 14, 8, 20, 4 },
		}
	end
	function list.EclipseMaster(x)
		local angle = x * 2 * math.pi / 6
		return {
			W = { 6, sin(angle) * 6, 0 },
			N = { 6, sin(angle) * 26, 0 },
			RA = { 46, -14, 52, 104 },
			LA = { 52, -12, 50, 98 },
			RL = { 0, 12, 4, 14 },
			LL = { 0, 12, 4, 14 },
		}
	end
	function list.EclipseLord(p)
		local result = s(p, 5)
		return {
			W = { 10 + result, -8, 0 },
			N = { 22 + 3 * result, 6, 0 },
			RA = { -8, 38, 26, 76 },
			LA = { 164 + 3 * result, 10, 0, 16, 34 },
			RL = { -8, 10, 4, 16 },
			LL = { 14, 9, 18, 6 },
		}
	end
	function list.BlackSun(p)
		local t = kgUp(p)
		return {
			W = { 6 + 4 * t, -4 * t, 0 },
			N = { 4 + 4 * t, 12 * s(p, 10.5) * (1 - t), 0 },
			RA = { 34, -8, 34, 58 },
			LA = mixA({ 34, -8, 34, 58, 0 }, { 96, 26, 0, 10, -20 }, t),
			RL = { -4, 11, 4, 16 },
			LL = { 8, 11, 12, 12 },
		}
	end
	data.Float.Eternal = 1.15
	function list.Eternal(p)
		local imHit2 = imHit(p)
		local result = imOpen(p)
		return {
			float = 1.05 + 0.14 * s(p, 5) + 0.35 * result - 0.18 * imHit2,
			W = { 4 - 13 * imHit2 + 14 * result, 0, 3 * imHit2 },
			N = { 8 - 24 * imHit2 + 16 * result, 0, 0 },
			RA = { 12 + 8 * result, 22 + 50 * result - 8 * imHit2, -10, 32 - 14 * result + 20 * imHit2, 24 },
			LA = { 12 + 8 * result, 22 + 50 * result - 8 * imHit2, -10, 32 - 14 * result + 20 * imHit2, 24 },
			RL = { -10, 3, 26 },
			LL = { 16, 3, 50 },
		}
	end
	data.Float.Overlord = 1.5
	data.View.Overlord = 1.5
	data.View.BlackSun = 1.25
	data.View.Watcher = 1.3
	function list.Overlord(p)
		local t = ovUp(p)
		local t2 = ovDown(p)
		local list = { 52, -12, 50, 98, 0 }
		return {
			float = 1.45 + 0.13 * s(p, 5.6) - 0.35 * t2,
			W = { 7 + 8 * t - 22 * t2, -6 * t, 0 },
			N = { -5 + 10 * t - 6 * t2, 9 * s(p, 11) * (1 - max(t, t2)), 0 },
			RA = { 46, -14, 52, 104 },
			LA = mixA(mixA(list, { 172, 16, 0, 14, 0 }, t), { 40, 8, 0, 8, 0 }, t2),
			RL = { -8, 5, 22 },
			LL = { 20, 5, 54 },
		}
	end
end
function TitleRealm2.Stances(self, p, callback)
	local v = { 0.6, -0.5, -0.9, 0.06, 1, 0, lead = 3.6, up = true }
	local v2 = { 0.34, -1.4, 0.42, -0.36, 0.86, 0.32, lead = 3.7, pole = { 0.7, -0.2, 0.7 } }
	local v3 = { 0, -0.52, -0.98, 0.03, 0.74, 0.68, lead = 4.5, pole = { 0.8, -0.6, 0.1 } }
	function self.Lightbearer(_, _)
		return table.clone(v)
	end
	function self.Shadowbound(_, _)
		return { 0.82, -1.2, -0.2, 0.36, -0.36, -0.86, lead = 3.3 }
	end
	function self.Watcher(_, p)
		p.LA = nil
		return { 0.1, 3.15, -1.35, 0, 1, 0.1, floor = true, both = -0.5, pole = { 0.9, -0.5, 0.1 } }
	end
	function self.EclipseHunter(_, _)
		return table.clone(v3)
	end
	function self.EclipseMaster(_, _)
		return table.clone(v2)
	end
	function self.EclipseLord(_, _)
		return table.clone(v)
	end
	function self.BlackSun(p, p2)
		if kgUp(p) < 0.02 then
			p2.LA = nil
			return { 0.1, 3.15, -1.35, 0, 1, 0.1, floor = true, both = -0.5, pole = { 0.9, -0.5, 0.1 } }
		end
		return { 0.1, 3.15, -1.35, 0, 1, 0.1, floor = true, pole = { 0.9, -0.5, 0.1 } }
	end
	function self.Eternal(p2, _)
		local result = imOpen(p2)
		return p.mix(v, { 0.9, 0.3, -0.7, 0.42, 1, -0.05, lead = 3.6, up = true }, result)
	end
	function self.Overlord(_, _)
		return { 0.9, -0.7, -0.75, 0.16, 1, 0.02, lead = 3.7, up = true }
	end
	local la = { -8, 38, 24, 74 }
	local la2 = { 44, 40, 0, 58, 24 }
	local la3 = { 24, 72, -20, 18, 20 }
	local rl = { -10, 4, 26 }
	local ll = { 20, 4, 58 }
	callback({ "Lightbearer" }, { W = { 4, 0, 0 }, LA = { 150, 12, 0, 18, 46 }, e = "rise", k = 1 })
	callback({ "Shadowbound" }, { W = { -12, 0, 0 }, N = { 10, 0, 0 }, LA = la2, y = -0.24, e = "blink", k = 1 })
	callback({ "Watcher" }, { W = { 3, 0, 0 }, LA = { 62, -8, 28, 84, 0 }, e = "stomp", k = 1 })
	callback({ "EclipseHunter" }, { W = { 3, -6, 0 }, LA = la, e = "spin", k = 1 })
	callback({ "EclipseMaster" }, { W = { 4, 0, 0 }, LA = { 74, 30, 0, 22, 62 }, e = "spin", k = 2 })
	callback({ "EclipseLord" }, { W = { 8, 0, 0 }, N = { 6, 0, 0 }, LA = { 164, 10, 0, 16, 34 }, e = "stomp", k = 2 })
	callback({ "BlackSun" }, { W = { 6, 0, 0 }, N = { 3, 0, 0 }, LA = { 96, 26, 0, 10, -20 }, e = "stomp", k = 2 })
	callback({ "Eternal" }, {
		f = 0.6,
		W = { 6, 0, 0 },
		N = { 7, 0, 0 },
		LA = la3,
		RL = rl,
		LL = ll,
		e = "drop",
		k = 2,
	})
	callback({ "Overlord" }, {
		f = 0.8,
		W = { 6, 0, 0 },
		N = { -2, 0, 0 },
		LA = { 172, 16, 0, 14, 0 },
		RL = rl,
		LL = ll,
		e = "drop",
		k = 2,
	})
end

local childNames = {
	"UpperTorso", "LowerTorso", "Head", "LeftUpperArm", "LeftLowerArm",
	"LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg",
	"LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot",
}
function TitleRealm2.Looks(_, callback, data)
	local k = data.K
	local t = data.K.T
	local face2 = data.FACE
	local neon, smoothPlastic, _glass = Enum.Material.Neon, Enum.Material.SmoothPlastic, Enum.Material.Glass
	local localPlayer = game:GetService("Players").LocalPlayer

	local function face(p, position: Vector3)
		local lookVector = p.feetCF.LookVector
		if p.src.preview then return lookVector end
		if (workspace.CurrentCamera.CFrame.Position - position):Dot(lookVector) < 0 then
			return -lookVector
		end
		return lookVector
	end

	local function farSide()
		local v
		return function(p)
			if p.src.preview then return -p.feetCF.LookVector end
			if p.src.scene or localPlayer and p.src.player == localPlayer then
				local v2 = -p.feetCF.LookVector
				local lerped = (v or v2):Lerp(v2, 0.16)
				v = if lerped.Magnitude > 0.15 then lerped.Unit else p.feetCF.RightVector
				return v
			end
			local offset = p.feetCF.Position - workspace.CurrentCamera.CFrame.Position
			offset = newVector3(offset.X, 0, offset.Z)
			v = v or (if offset.Magnitude > 1 then offset.Unit else -p.feetCF.LookVector)
			if offset.Magnitude > 1 then
				local lerped = v:Lerp(offset.Unit, 0.12)
				v = if lerped.Magnitude > 0.15 then lerped.Unit else p.feetCF.RightVector
			end
			return v
		end
	end
	local function lookAt(position: Vector3, vector3: Vector3): CFrame
		return CFrame.lookAt(position, position + vector3)
	end

	local function double(object, amount: number, color: Color3, color2: Color3?, callback)
		local char = object.src.char or object.src.actor and object.src.actor.model
		local titlePropsByChildName = {}
		local titleProps = {}
		local dict = {}
		for _, childName in ipairs(childNames) do
			local part = char and char:FindFirstChild(childName)
			if part and part:IsA("BasePart") then
				local titleProp = part:Clone()
				for _, specialMesh in ipairs(titleProp:GetChildren()) do
					if not specialMesh:IsA("SpecialMesh") then specialMesh:Destroy() end
				end
				titleProp.Name = "TitleProp"
				titleProp.Anchored = true
				titleProp.CanCollide = false
				titleProp.CanQuery = false
				titleProp.CanTouch = false
				titleProp.CastShadow = false
				titleProp.Massless = true
				titleProp.Archivable = false
				if titleProp:IsA("MeshPart") then titleProp.TextureID = "" end
				titleProp.Material = smoothPlastic
				titleProp.Color = color
				titleProp.Transparency = 0
				titleProp.Reflectance = 0
				titleProp.LocalTransparencyModifier = 1
				titleProp.Size *= amount
				titleProp.CFrame, titleProp.Parent = newCFrame(0, -500, 0), object.folder
				table.insert(object.props, titleProp)
				titlePropsByChildName[childName] = titleProp
				table.insert(titleProps, titleProp)
			end
		end
		local balls = {}
		if color2 then
			balls[1] = object:ball(1, color2, neon, Vector3.new(0.34, 0.15, 0.1) * amount)
			balls[2] = object:ball(1, color2, neon, Vector3.new(0.34, 0.15, 0.1) * amount)
		end
		object:tick(function(object, p)
			local result = object:W("idle")
			if result < 0.01 then
				object:alpha(titleProps, 0)
				object:alpha(balls, 0)
				table.clear(dict)
				return
			end
			local v, v2, alpha = callback(object, p, result)
			local veil = object:Veil(v.Position, amount * 1.7, true)
			object:alpha(titleProps, v2 * result * veil)
			object:alpha(balls, result * veil)
			for k, titleProp in pairs(titlePropsByChildName) do
				local localCFrame = object.feetCF:ToObjectSpace(object.src.cf(k))
				local cframe = newCFrame(localCFrame.Position * amount) * localCFrame.Rotation
				dict[k] = if dict[k] then dict[k]:Lerp(cframe, alpha) else cframe
				titleProp.CFrame = v * dict[k]
			end
			local head = titlePropsByChildName.Head
			if head and balls[1] then
				for i = 1, 2 do
					balls[i].CFrame = head.CFrame
						* newCFrame((i * 2 - 3) * head.Size.X * 0.2, head.Size.Y * 0.08, -head.Size.Z * 0.5)
				end
			end
		end)
		return titlePropsByChildName
	end

	local function eclipse(object, p: number, callback, options)
		options = options or {}
		local ball = object:ball(p, C(10, 5, 16), smoothPlastic)
		local cframe = newCFrame(0, -500, 0)
		local v = 1
		local veil = 1
		object:tick(function(object, p2)
			local result = object:W("idle")
			object:alpha({ ball }, result * veil)
			if result < 0.01 then return end
			local position, v2 = callback(object, p2, result)
			v = v2 or 1
			cframe = lookAt(position, face(object, position))
			veil = object:Veil(position, p * v * 0.62)
			ball.Size = newVector3(p, p, p) * v
			ball.CFrame = cframe
		end)
		local function ring(tex, p2, p3, p4, p5, p6, z)
			object:flat(
				"idle",
				{ tex = tex, size = p * p2, c = p3, b = p4 },
				function(p7, p8)
					return {
						cf = cframe * newCFrame(0, 0, z) * face2,
						size = p * p2 * v,
						spin = p8 * p5,
						a = p6 * (if options.gain then options.gain(p7, p8) else 1),
					}
				end
			)
		end
		ring(t.ring, 1.5, C(255, 196, 92), 3.4, 0.3, 0.95, -p * 0.1)
		ring(t.rays, 3.1, C(255, 170, 70), 1.9, 0.16, 0.62, p * 0.3)
		if options.big then
			ring(t.swirl, 2.9, C(255, 96, 30), 1.7, -0.6, 0.6, p * 0.4)
			ring(t.ring, 2.3, C(160, 84, 255), 2, -0.4, 0.6, p * 0.34)
		end
		return function() return cframe, v, veil end
	end

	callback("Lightbearer", C(255, 200, 96), C(255, 246, 214), { "mote", 1 }, function(object)
		local ball = object:ball(0.62, C(255, 238, 186), neon)
		local position = newVector3()
		object:tick(function(object, p)
			local result = object:W("idle")
			object:alpha({ ball }, result)
			if result < 0.01 then return end
			local lbUp2 = lbUp(object.pt)
			position = object.src.cf("LeftHand").Position
				+ newVector3(0, 0.62 + 0.75 * lbUp2 + sin(p * 2.1) * 0.05, 0)
				+ object.feetCF.LookVector * 0.12
			local v = 0.62 + 0.5 * lbUp2
			ball.Size, ball.CFrame = newVector3(v, v, v), newCFrame(position)
		end)
		for i, v in ipairs({ { t.rays, 3.2, 1.9, 0.5, 0.75 }, { t.ring, 1.7, 2.6, -0.8, 0.9 } }) do
			object:flat(
				"idle",
				{ tex = v[1], size = v[2], c = if i == 1 then object.c else object.l, b = v[3] },
				function(p, p2)
					local lbUp2 = lbUp(p.pt)
					return {
						cf = lookAt(position, face(p, position)) * newCFrame(0, 0, 0.1) * face2,
						size = v[2] * (1 + 1.5 * lbUp2),
						spin = p2 * v[4],
						a = v[5],
					}
				end
			)
		end
		object:layer("idle", "LeftHand", "mote", 9, { s = 0.8, sp = 0.6, spread = newVector2(50, 50) })
		object:layer("base", "body", "mote", 7, { s = 0.85, shape = "Box", sp = 0.5, spread = newVector2(20, 20) })
		data.floorGlow(object, "idle", 7, nil, 0.45)
		object:light("idle", "LeftHand", object.c, 1.8, 12)
		object:cyc(6.4, 3.66, function()
			data.shock(object, 6, object.l, 0.6)
			data.burst(object, newCFrame(position), {
				{ "spark", 16, { s = 0.8, spread = newVector2(180, 180) } },
				{ "glint", 3, { s = 0.7 } },
				{ "mote", 14, { s = 1.2, spread = newVector2(180, 180), sp = 3 } },
			})
		end)
	end, {
		tag = function(p)
			return 0.9 * lbUp(p.pt)
		end,
		trail = { "mote", 1.1 },
		on = {
			swing = function(p)
				data.slash(p, {
					cf = p.src.cf("UpperTorso") * CFrame.Angles(0.3, 0, 0.4),
					r = 3.2,
					sweep = 3,
					dur = 0.24,
				})
				data.burst(p, p.src.cf("RightHand"), {
					{ "spark", 10, { s = 0.8 } },
					{ "mote", 8, { s = 1.2, sp = 2 } },
				})
			end,
			impact = function(p, p2)
				local cframe = newCFrame(p2 and p2.at or p.src.cf("RightHand").Position)
				data.burst(p, cframe, {
					{ "flash", 1, { s = 0.5 } },
					{ "spark", 18, { s = 0.9 } },
					{ "glint", 3, { s = 0.8 } },
				})
			end,
		},
	})

	callback("Shadowbound", C(84, 128, 255), C(176, 214, 255), { "wisp", 0.32 }, function(object)
		local fn = farSide()
		double(object, 1.42, C(7, 9, 22), C(150, 214, 255), function(p, _, _): (CFrame, number, number)
			local result = fn(p)
			local cframe = CFrame.lookAt(
				p.feetCF.Position + result * 1.55,
				p.feetCF.Position + result * 1.55 + p.feetCF.LookVector
			)
				* newCFrame(0.55, 0, 0)
			return cframe, 0.9, 0.055
		end)
		data.mist(object, "idle", "floor", 12, 0.36, {
			c = C(10, 14, 34),
			b = 0.7,
			shape = "Box",
			spread = newVector2(24, 24),
			sp = 0.8,
		})
		data.mist(object, "base", "body", 4, 0.17, { c = C(30, 48, 120), shape = "Box", sp = 0.5 })
		data.floorSpin(object, "idle", t.swirl, 7.6, C(40, 66, 170), 0.4, 0.55, 1.2)
		data.cracks(object, "idle", 5, C(96, 150, 255), function(x) return sin(x * 1.9) * 0.2 + 0.4 end)
		object:layer("idle", "body", "mote", 5, { s = 0.7, shape = "Box", c = C(150, 210, 255) })
		object:light("idle", "over", object.c, 1, 10)
		local snap = object:ghosts(2, 0.55, C(60, 92, 220), { a = 0.8 })
		object:cyc(7.4, 3.5, function() snap(newVector3(), nil, object.feetCF.RightVector * 3) end)
		object.snap = snap
	end, {
		tag = 1.4,
		trail = { "wisp", 0.36 },
		on = {
			jump = function(p) p.snap() end, swing = function(p)
				p.snap()
				data.slash(p, {
					cf = p.src.cf("UpperTorso") * CFrame.Angles(0.2, 0, -0.5),
					r = 3,
					c = C(30, 44, 130),
					l = C(150, 206, 255),
					dur = 0.24,
				})
			end,
			impact = function(p, p2)
				p.snap()
				data.burst(p, newCFrame(p2 and p2.at or p.src.cf("RightHand").Position), {
					{ "smoke", 6, { s = 0.16, c = C(10, 14, 40) } },
					{ "spark", 12, { s = 0.7 } },
				})
			end,
		},
	})

	callback("Watcher", C(255, 178, 70), C(255, 236, 186), { "shard", 0.35 }, function(object)
		local fn = farSide()
		local ball = object:ball(2.7, C(26, 9, 34), smoothPlastic)
		local balls = {
			object:ball(1, C(58, 26, 84), smoothPlastic, Vector3.new(2.97, 2.97, 2.97)),
			object:ball(1, C(58, 26, 84), smoothPlastic, Vector3.new(2.97, 2.97, 2.97)),
		}
		local instance = object:ball(1, black, neon, Vector3.new(0.34, 1.28, 0.2))
		instance.Color = Color3.new(0, 0, 0)
		local position = newVector3()
		local v
		local cframe = newCFrame(0, -500, 0)
		local v2 = 1
		object:tick(function(object, p)
			local result = object:W("idle")
			object:alpha({ ball, instance }, result)
			object:alpha(balls, 0)
			if result < 0.01 then
				v = nil
				return
			end
			position = object.feetCF.Position
				+ newVector3(0, (object.src.preview and 7.7 or 10.1) + sin(p * 1.1) * 0.22, 0)
				+ fn(object) * (object.src.preview and 2 or 1)
			local v3
			if object.src.preview then
				v3 = object.feetCF.LookVector
			else
				v3 = workspace.CurrentCamera.CFrame.Position - position
			end
			if not object.src.preview then
				local minDistance = 34
				for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
					local head = player.Character
						and player.Character ~= object.src.char
						and player.Character:FindFirstChild("Head")
					if head then
						local distance = (head.Position - position).Magnitude
						if distance < minDistance then
							minDistance = distance
							v3 = head.Position - position
						end
					end
				end
			end
			v3 = v3.Unit

			local v4 = newVector3(
				math.noise(math.floor(p * 1.7), 1.3),
				math.noise(math.floor(p * 1.7), 7.7),
				math.noise(math.floor(p * 1.7), 4.1)
			)
				* 0.22
			v = if v then v:Lerp((v3 + v4).Unit, 0.2).Unit else v3
			cframe = lookAt(position, v)
			ball.CFrame = cframe
			v2 = win(p, 5.2, 0, 0.12, 4.85, 5.05) * (p % 15.6 > 10.6 and p % 15.6 < 10.8 and 0.1 or 1)
			instance.CFrame = cframe * newCFrame(0, 0, -1.4040000000000001)
			local specialMesh = instance:FindFirstChildOfClass("SpecialMesh")
			if specialMesh then
				specialMesh.Scale = newVector3(sin(p * 0.9) * 0.12 + 0.34, max(0.06, v2) * 1.28, 0.2)
			end
		end)
		local function iris(tex, size, p, p2, p3, p4, p5)
			object:flat(
				"idle",
				{ tex = tex, size = size, c = p, b = p2 },
				function(_, p)
					return {
						cf = cframe * newCFrame(0, 0, -1.35 + p5) * face2,
						spin = p * p3,
						a = p4 * (v2 * 0.85 + 0.15),
					}
				end
			)
		end
		iris(t.glow, 2.6, C(255, 120, 24), 2.4, 0, 0.95, 0.02)
		iris(t.ring, 2.1, C(255, 196, 84), 3.4, 0.5, 1, -0.03)
		iris(t.rays, 2.1, C(255, 150, 40), 2.6, -0.4, 0.9, -0.01)
		object:flat(
			"idle",
			{ tex = t.mandala, size = 8.4, c = C(176, 104, 255), b = 1.7 },
			function(p, p2)
				return {
					cf = lookAt(position, face(p, position)) * newCFrame(0, 0, 1.6) * face2,
					spin = p2 * 0.12,
					a = 0.55,
				}
			end
		)
		object:flat(
			"idle",
			{ tex = t.glow, size = 11, c = C(98, 46, 190), b = 1.1 },
			function(p, _)
				return { cf = lookAt(position, face(p, position)) * newCFrame(0, 0, 1.8) * face2, a = 0.6 }
			end
		)

		local boxes = {}
		for i = 1, 12 do
			boxes[i] = object:box(
				Vector3.new(0.2, 0.52, 0.3),
				if i % 2 == 0 then C(92, 74, 110) else C(62, 48, 80),
				Enum.Material.Metal
			)
		end
		object:tick(function(object, p)
			local result = object:W("idle")
			object:alpha(boxes, result)
			if result < 0.01 then return end
			for i, box in ipairs(boxes) do
				local ry = i / 12 * 2 * math.pi + p * 0.35
				box.CFrame = newCFrame(position)
					* CFrame.Angles(0.42, 0, 0.2)
					* CFrame.Angles(0, ry, 0)
					* newCFrame(0, sin(p * 1.4 + i) * 0.1, -2.35)
					* CFrame.Angles(0, 0, math.pi / 2 + i % 2 * 0.8)
			end
		end)
		object:stones(6, 3.1, 2.4, 0.4, { spin = -0.3, c = object.c })
		data.cracks(object, "idle", 6, object.c, function(x) return sin(x * 1.3) * 0.25 + 0.5 end)
		data.mist(object, "base", "body", 4, 0.17, { c = C(120, 66, 220), shape = "Box", sp = 0.5 })
		object:light("idle", "over", object.c, 1.5, 13)
	end, {
		heavy = true,
		tag = 0.2,
		trail = { "spark", 0.9 },
		on = {
			ready = function(data2)
				data.shock(data2, 6, data2.l, 0.7)
				data.burst(data2, data2.feetCF * newCFrame(0, 0.3, 0), {
					{ "shard", 14, { s = 0.5, spread = newVector2(80, 80) } },
					{ "spark", 16, { s = 0.8, spread = newVector2(70, 70) } },
				})
				k.Crack(data2.folder, data2.feetCF, { r = 3.4, c = data2.c, hold = 1.4 })
			end,
		},
	})

	callback("EclipseHunter", C(255, 186, 84), C(255, 236, 190), { "spark", 0.7 }, function(object)
		eclipse(
			object,
			0.7,
			function(p, _)
				return p.src.cf("LeftHand").Position + newVector3(0, 0.45 + 1.7 * toss(p.pt), 0)
			end
		)
		object:layer("idle", "LeftHand", "spark", 6, { s = 0.5, sp = 0.3, spread = newVector2(60, 60) })
		object:layer("base", "body", "mote", 4, { s = 0.7, shape = "Box", sp = 0.4 })
		data.floorGlow(object, "idle", 4.6, C(150, 80, 240), 0.35)
		object:cyc(
			2.4,
			1.92,
			function()
				data.burst(object, newCFrame(object.src.cf("LeftHand").Position + Vector3.new(0, 0.3, 0)), {
					{ "spark", 5, { s = 0.5 } },
				})
			end
		)
	end, { trail = { "mote", 0.8 } })
	callback("EclipseMaster", C(255, 186, 84), C(255, 236, 190), { "spark", 0.8 }, function(object)
		local v = 0
		local function ang(pt)
			return pt * 2 * math.pi / 6
		end
		eclipse(object, 1.15, function(p, _)
			local angle = ang(p.pt)
			v = max(0, (cos(angle - math.pi))) ^ 6
			return p.feetCF * newVector3(sin(angle) * 2.5, sin(angle * 2) * 0.5 + 4.9, -cos(angle) * 2.5), v * 0.35 + 1
		end, { gain = function() return v * 0.6 + 0.75 end })
		data.behind(object, "idle", t.rays, 6.4, nil, 0.12, 0.3, 1.5, 1.7, 1.6)
		object:layer("idle", "body", "mote", 6, { s = 0.75, shape = "Box", c = C(255, 204, 120) })
		data.mist(object, "base", "body", 3, 0.15, { c = C(130, 66, 230), shape = "Box", sp = 0.5 })
		data.floorSpin(object, "idle", t.ring, 5.8, C(255, 180, 84), 0.4, 0.5, 1.7)
		data.floorGlow(object, "idle", 6, C(150, 80, 240), 0.4)
		object:cyc(6, 3, function()
			data.shock(object, 5, C(255, 196, 104), 0.5)
			data.burst(object, newCFrame(object.src.cf("Head").Position), {
				{ "spark", 12, { s = 0.7, spread = newVector2(180, 180) } },
			})
		end)
		object:light("idle", "over", object.c, 1.1, 10)
	end, { tag = 0.8, trail = { "spark", 0.7 } })
	callback("EclipseLord", C(255, 180, 76), C(255, 238, 196), { "shard", 0.35 }, function(object)
		local position = newVector3()
		eclipse(object, 2.1, function(p, p2)
			position = p.src.cf("LeftHand").Position + newVector3(0, sin(p2 * 1.6) * 0.08 + 1.75, 0)
			return position
		end, { big = true })
		local balls = {}
		for i = 1, 16 do
			balls[i] = object:ball(0.24, if i % 2 == 0 then C(255, 196, 92) else C(170, 96, 255), neon)
		end
		object:tick(function(object, p)
			local result = object:W("idle")
			object:alpha(balls, result)
			if result < 0.01 then return end
			for i, ball in ipairs(balls) do
				local angle = i / 16 * 2 * math.pi + p * 0.7
				ball.CFrame = newCFrame(
					position
						+ CFrame.Angles(0.35, 0, 0.18)
							* newVector3(cos(angle) * 2.5, sin(angle * 3 + p * 2) * 0.18, sin(angle) * 2.5)
				)
			end
		end)
		object:stones(6, 3.1, 2.4, 0.4, { spin = 0.3, c = C(255, 196, 110) })
		data.mist(object, "base", "body", 4, 0.17, { c = C(130, 66, 230), shape = "Box", sp = 0.5 })
		data.floorSpin(object, "idle", t.sigil, 7, C(255, 180, 84), 0.25, 0.55, 1.7)
		data.floorGlow(object, "idle", 8, C(150, 80, 240), 0.45)
		object:cyc(5, 1.4, function()
			data.shock(object, 6.5, C(255, 196, 104), 0.6)
			data.burst(object, newCFrame(position), {
				{ "spark", 18, { s = 0.9, spread = newVector2(180, 180) } },
				{ "shard", 8, { s = 0.5, spread = newVector2(180, 180) } },
			})
		end)
		object:light("idle", "over", object.c, 1.5, 12)
	end, { heavy = true, tag = 3.6, trail = { "spark", 0.9 } })

	callback("BlackSun", C(255, 150, 48), C(255, 236, 180), { "flame", 0.4 }, function(object)
		local fn = farSide()
		local fn2 = eclipse(object, 5.4, function(p, p2)
			local result = sm(p.pt / 1.1)
			return
				p.feetCF.Position + newVector3(0, 1.2 + 4.4 * result + sin(p2 * 0.9) * 0.14, 0) + fn(p) * 3.6,
				0.5 + 0.5 * result + 0.06 * kgUp(p.pt)
		end, {
			big = true,
			gain = function(p)
				return 0.85 + 0.45 * kgUp(p.pt)
			end,
		})

		local boxes = {}
		for i = 1, 12 do
			boxes[i] = object:box(
				Vector3.new(0.5, 1.5, 0.12),
				if i % 2 == 0 then C(255, 140, 30) else C(255, 84, 16),
				neon,
				{ Shape = Enum.PartType.Wedge }
			)
		end
		object:tick(function(object, p)
			local result = object:W("idle")
			local v, v2, v3 = fn2()
			object:alpha(boxes, result * v3)
			if result < 0.01 then return end
			for i, box in ipairs(boxes) do
				local rz = i / 12 * 2 * math.pi + p * 0.16
				local y = (sin(p * 3 + i * 2.1) * 0.5 + 1.25 + 0.9 * kgUp(object.pt)) * (i % 2 == 0 and 1.25 or 0.85)
				box.Size = newVector3(0.12, y, 0.62)
				box.CFrame = v
					* CFrame.Angles(0, 0, rz)
					* newCFrame(0, 2.62 * v2 + y * 0.42, 0.25)
					* CFrame.Angles(0, math.rad(90), 0)
					* CFrame.Angles(0.22, 0, 0)
			end
		end)

		local boxes2 = {}
		for i = 1, 8 do
			boxes2[i] = object:box(Vector3.new(0.5, 0.2, 0.09), C(255, 190, 66), Enum.Material.Metal, {
				Reflectance = 0.1,
			})
			boxes2[i + 8] = object:box(
				newVector3(0.09, if i % 2 == 0 then 0.62 else 0.4, 0.26),
				if i % 2 == 0 then C(255, 120, 24) else C(255, 206, 96),
				neon,
				{ Shape = Enum.PartType.Wedge }
			)
		end
		object:tick(function(object, p)
			local result = object:W("idle")
			object:alpha(boxes2, result)
			if result < 0.01 then return end
			local result2 = object.src.cf("Head")
			local cframe = newCFrame(result2.Position)
				* result2.Rotation
				* newCFrame(0, sin(p * 1.7) * 0.05 + 1.02, 0.05)
				* CFrame.Angles(0, p * 0.25, 0)
			for i = 1, 8 do
				local cframe2 = cframe * CFrame.Angles(0, i / 8 * 2 * math.pi, 0) * newCFrame(0, 0, -0.66)
				boxes2[i].CFrame = cframe2
				boxes2[i + 8].CFrame = cframe2
					* newCFrame(0, 0.1 + boxes2[i + 8].Size.Y / 2, 0)
					* CFrame.Angles(0, math.rad(90), 0)
			end
		end)

		local list = {}
		for i = 1, 5 do
			local strand = data.strand(object, 0.95, C(40, 14, 46))
			list[i] = {
				strand,
				data.cloth(strand, if i == 1 or i == 5 then C(232, 132, 36) else C(54, 16, 58)),
				(i - 3) / 2,
			}
		end
		object:tick(function(object, p)
			local result = object:W("idle")
			local result2 = object.src.cf("UpperTorso")
			local feetCF = object.feetCF
			for i, item in ipairs(list) do
				local v = sin(p * 1.6 + i * 0.9) * 0.22
				item[1].set(
					result2 * newVector3(item[3] * 0.8, 0.72, 0.56),
					feetCF * newVector3(item[3] * (sin(p + i) * 0.12 + 1.7), 0.3, v + 1.75 + 0.9 * kgUp(object.pt)),
					result
				)
				item[2](p, result, 2.4)
			end
		end)
		data.floorSpin(object, "idle", t.sigil, 9, C(255, 140, 50), 0.22, 0.6, 1.9)
		data.floorGlow(object, "idle", 10, C(255, 90, 24), 0.45)
		data.cracks(object, "idle", 8, C(255, 130, 40), function(p)
			return 0.45 + 0.2 * s(p, 3.1)
		end)
		object:stones(8, 3.7, 2.9, 0.44, { spin = -0.3, c = C(255, 160, 80) })
		object:layer("base", "body", "mote", 9, { s = 0.9, shape = "Box", sp = 0.5, c = C(255, 190, 110) })
		object:layer("idle", "floorw", "flame", 7, { s = 0.3, spread = newVector2(20, 20), sp = 0.4 })
		object:cyc(7, 3.7, function()
			data.shock(object, 9, C(255, 180, 90), 0.8)
			k.Crack(object.folder, object.feetCF, { r = 4.4, c = object.c, hold = 1.3 })
			local result = fn2()
			data.burst(object, result, {
				{ "flame", 16, { s = 0.9, spread = newVector2(180, 180), sp = 1.6 } },
				{ "spark", 26, { s = 1.1, spread = newVector2(180, 180) } },
			})
		end)
		object:light("idle", "over", C(255, 150, 60), 1.8, 15)
	end, {
		heavy = true,
		tag = 0.95,
		trail = { "flame", 0.24 },
		on = {
			ready = function(data2)
				data.shock(data2, 7, data2.l, 0.8)
				k.Crack(data2.folder, data2.feetCF, { r = 4.2, c = data2.c, hold = 1.5 })
				data.burst(data2, data2.feetCF * newCFrame(0, 0.3, 0), {
					{ "flame", 20, { s = 0.6, spread = newVector2(80, 80), sp = 1.8 } },
					{ "spark", 20, { s = 0.9, spread = newVector2(70, 70) } },
				})
			end,
			swing = function(p)
				data.slash(p, {
					cf = p.src.cf("UpperTorso") * CFrame.Angles(0.3, 0, 0.5),
					r = 3.6,
					c = C(255, 90, 20),
					l = C(255, 224, 140),
					sweep = 3.4,
					dur = 0.26,
				})
				data.burst(p, p.src.cf("RightHand"), { { "flame", 8, { s = 0.4 } }, { "spark", 10, { s = 0.8 } } })
			end,
			impact = function(p, p2)
				data.burst(p, newCFrame(p2 and p2.at or p.src.cf("RightHand").Position), {
					{ "flame", 14, { s = 0.6, sp = 1.6 } },
					{ "spark", 20, { s = 1 } },
					{ "shard", 8, { s = 0.5 } },
				})
			end,
		},
	})
	callback("Eternal", C(255, 140, 222), C(255, 240, 208), { "feather", 0.5 }, function(object)
		data.behind(object, "idle", t.galaxy, 8.6, C(196, 130, 255), 0.16, 0.75, 1.6, 1.9, 1.1)
		data.behind(object, "idle", t.rays, 10, C(255, 196, 120), -0.07, 0.34, 1.4, 2.1, 1.1)
		data.floorSpin(object, "idle", t.sigil, 8, C(255, 170, 232), 0.3, 0.6, 1.8)
		data.floorGlow(object, "idle", 10, C(180, 90, 255), 0.45)
		local vectors = { Vector3.new(0.55, 1, 0.5), Vector3.new(-0.7, 0.9, 0.25), Vector3.new(0.1, 1, -0.75) }
		local spears = ({})
		for i = 1, 3 do
			spears[i] = object:spear(4.4, if i == 2 then C(255, 214, 140) else C(255, 150, 230), 0)
		end
		object:tick(function(object, p)
			local result = object:W("seat")
			local remainder = object.pt % 8.4
			for i, spear in ipairs(spears) do
				local v = 2.32 + 0.3 * i
				local clamped = math.clamp((remainder - (v - 0.34)) / 0.34, 0, 1)
				local v2 = if remainder > v - 0.34 and remainder < 5.05 then result else 0
				object:alpha(spear.parts, v2)
				if v2 > 0.01 then
					local unit = vectors[i].Unit
					local position = object.src.cf("UpperTorso").Position + newVector3(0, 0.1 - 0.2 * i, 0)
					local product = unit * ((1 - clamped * clamped) * 16 + 0.75)
					local v3
					if clamped >= 1 then
						v3 = Vector3.new(0.03, 0, 0.03) * sin(p * 70) * max(0, 1 - (remainder - v) * 5)
					else
						v3 = newVector3()
					end
					spear.set(CFrame.lookAt(position + product + v3, position + v3))
				end
			end
		end)
		for i = 1, 3 do
			object:cyc(8.4, i * 0.3 + 2.32, function()
				data.burst(object, newCFrame(object.src.cf("UpperTorso").Position), {
					{ "spike", 1, { s = 0.16 } },
					{ "spark", 14, { s = 0.8, spread = newVector2(180, 180) } },
				})
				data.shock(object, 4, object.l, 0.5)
			end)
		end
		object:cyc(8.4, 5.06, function()
			data.shock(object, 9, C(255, 206, 236), 0.85)
			data.burst(object, newCFrame(object.src.cf("UpperTorso").Position), {
				{ "glass", 22, { s = 0.7, spread = newVector2(180, 180) } },
				{ "feather", 16, { s = 0.6, spread = newVector2(180, 180), sp = 1.6 } },
				{ "spark", 30, { s = 1, spread = newVector2(180, 180) } },
			})
		end)
		object:flat("idle", { tex = t.ring, size = 6.4, c = C(255, 226, 170), b = 2 }, function(data, p)
			local result = imOpen(data.pt)
			return {
				cf = newCFrame(data.src.cf("UpperTorso").Position)
					* data.feetCF.Rotation
					* newCFrame(0, 1.1, 1.7)
					* face2,
				size = 6.2 + 1.8 * result,
				spin = p * 0.25,
				a = 0.55 + 0.4 * result,
			}
		end)
		object:stones(9, 3.6, 3, 0.42, { spin = 0.32, c = C(255, 214, 140) })
		object:layer("base", "body", "mote", 10, { s = 0.9, shape = "Box", sp = 0.6, c = C(255, 214, 150) })
		data.mist(object, "base", "body", 5, 0.2, { c = C(190, 90, 255), shape = "Box", sp = 0.5 })
		object:light("idle", "over", object.c, 1.6, 13)
	end, {
		heavy = true,
		tag = 0.9,
		trail = { "feather", 0.6 },
		on = {
			ready = function(p)
				data.shock(p, 6.5, p.l, 0.8)
				data.burst(p, p.feetCF * newCFrame(0, 1, 0), {
					{ "feather", 14, { s = 0.6, spread = newVector2(180, 180), sp = 1.4 } },
					{ "spark", 20, { s = 0.9, spread = newVector2(90, 90) } },
				})
			end,
			impact = function(p, p2)
				data.burst(p, newCFrame(p2 and p2.at or p.src.cf("RightHand").Position), {
					{ "feather", 10, { s = 0.5, sp = 1.4 } },
					{ "glass", 10, { s = 0.5 } },
					{ "spark", 18, { s = 0.9 } },
				})
			end,
		},
	})
	callback("Overlord", C(255, 42, 52), C(255, 236, 232), { "bolt", 0.42 }, function(object)
		local fn = farSide()
		local amount = if object.src.preview then 2.1 else 3.3
		local cframe = newCFrame()
		double(object, amount, C(9, 6, 12), C(255, 38, 44), function(data, _, _)
			local result = fn(data)
			local result2 = sm(data.pt / 1.4)
			local position = data.feetCF.Position
				+ result * (data.src.preview and 3.4 or 6.6)
				- newVector3(0, 9 * (1 - result2) + 3.2, 0)
			cframe = CFrame.lookAt(position, position - result)
			return cframe, 1, 0.09
		end)
		data.mist(object, "idle", "floorw", 16, 0.62, {
			c = C(14, 6, 14),
			b = 0.7,
			shape = "Box",
			spread = newVector2(40, 40),
			sp = 1,
		})
		object:flat("idle", { tex = t.glow, size = 22, c = C(150, 8, 20), b = 1.2 }, function(data, _)
			local result = fn(data)
			return {
				cf = lookAt(
					data.feetCF.Position + result * (data.src.preview and 4.6 or 9) + Vector3.new(0, 7, 0),
					-result
				)
					* face2,
				a = 0.55 * sm(data.pt / 1.4),
			}
		end)
		data.floorSpin(object, "idle", t.sigil, 10, C(255, 40, 50), -0.3, 0.7, 2)
		data.floorSpin(object, "idle", t.ring, 7, C(255, 220, 214), 0.5, 0.6, 1.8)
		data.cracks(object, "idle", 9, C(255, 36, 44), function(x) return sin(x * 2.1) * 0.3 + 0.55 end)
		object:stones(12, 4, 3.6, 0.55, { spin = 0.4, c = C(120, 16, 26) })
		object:layer("base", "body", "mote", 7, { s = 0.8, shape = "Box", sp = 0.5, c = C(255, 90, 90) })
		data.mist(object, "base", "body", 5, 0.2, { c = C(120, 8, 20), shape = "Box", sp = 0.5 })
		object:every(
			"idle",
			0.8,
			1.1,
			function(p)
				data.burst(
					p,
					p.feetCF * newCFrame((math.random() - 0.5) * 8, 1 + 7 * math.random(), (math.random() - 0.5) * 5),
					{ { "bolt", 2, { s = 1, c = C(255, 70, 76) } }, { "spark", 6, { s = 0.7 } } }
				)
			end
		)
		object:cyc(9, 5.72, function()
			k.Crack(object.folder, object.feetCF, { r = 7, c = object.c, hold = 1.8 })
			data.shock(object, 13, object.l, 0.95)
			data.shock(object, 9, object.c, 0.8)
			data.burst(object, object.feetCF * newCFrame(0, 0.3, 0), {
				{ "rock", 16, { s = 0.7, spread = newVector2(80, 80), c = object:ground() } },
				{ "spark", 40, { s = 1.2, spread = newVector2(80, 80) } },
				{ "smoke", 8, { s = 0.22, c = C(20, 8, 12), spread = newVector2(88, 88), sp = 1.6 } },
			})
		end)
		object:light("idle", "over", object.c, 1.9, 16)
	end, {
		heavy = true,
		tag = 0.5,
		trail = { "spark", 1.2 },
		on = {
			ready = function(data2)
				data.shock(data2, 9, data2.l, 0.9)
				k.Crack(data2.folder, data2.feetCF, { r = 5.4, c = data2.c, hold = 1.8 })
				data.burst(data2, data2.feetCF * newCFrame(0, 0.5, 0), {
					{ "bolt", 5, { s = 1.2 } },
					{ "spark", 34, { s = 1.1, spread = newVector2(80, 80) } },
					{ "smoke", 6, { s = 0.18, c = C(20, 8, 12), spread = newVector2(88, 88) } },
				})
			end,
			land = function(data2)
				data.shock(data2, 7, data2.l, 0.8)
				k.Crack(data2.folder, data2.feetCF, { r = 4.4, c = data2.c, hold = 1.4 })
				data.burst(data2, data2.feetCF * newCFrame(0, 0.3, 0), {
					{ "bolt", 3, { s = 0.9 } },
					{ "spark", 18, { s = 0.9, spread = newVector2(80, 80) } },
				})
			end,
			swing = function(p)
				data.slash(p, {
					cf = p.src.cf("UpperTorso") * CFrame.Angles(0.3, 0, 0.5),
					r = 4.2,
					c = C(200, 10, 24),
					l = white,
					sweep = 3.6,
					dur = 0.26,
				})
				data.burst(p, p.src.cf("RightHand"), { { "bolt", 3, { s = 0.8 } }, { "spark", 12, { s = 0.9 } } })
			end,
			impact = function(p, p2)
				data.burst(p, newCFrame(p2 and p2.at or p.src.cf("RightHand").Position), {
					{ "bolt", 4, { s = 1.1 } },
					{ "spark", 26, { s = 1.1 } },
					{ "smoke", 4, { s = 0.14, c = C(20, 8, 12) } },
				})
			end,
		},
	})
end
function TitleRealm2.Motifs(self, callback, data)
	function self.Lightbearer(p)
		callback(p, "glint", "motifOnce", 0.7, { c = C(255, 206, 110), l = white })
		data.drift(p, "glint", 2.4, 0.5, { mode = "motifOnce", c = C(255, 224, 150), l = white })
	end
	function self.Shadowbound(p)
		callback(p, "crystal", "motif", 0.5, { c = C(40, 66, 190), l = C(160, 210, 255), le = 0.4 })
	end
	function self.Watcher(p)
		callback(p, "runes", "motif", 0.56, { c = C(255, 170, 60), l = C(255, 240, 200), le = 0.8 })
		data.rise(p, "runes", 3.2, 0.44, { c = C(255, 170, 60), l = C(255, 240, 200), le = 0.8 })
	end
	function self.EclipseHunter(p)
		callback(p, "burst", "motif", 0.45, { c = C(255, 186, 84), l = C(255, 240, 200) })
	end
	function self.EclipseMaster(p)
		callback(p, "burst", "motif", 0.5, { c = C(255, 176, 74), l = C(255, 240, 200) })
		data.rise(p, "runes", 2, 0.4, { c = C(255, 176, 74), l = C(255, 240, 200), le = 0.8, k = "idle" })
	end
	function self.EclipseLord(p)
		callback(p, "crystal", "motif", 0.6, { c = C(170, 90, 255), l = C(255, 226, 170), le = 0.5 })
		data.rise(p, "runes", 3, 0.44, { c = C(255, 176, 74), l = C(255, 240, 200), le = 0.8 })
	end
	function self.BlackSun(p)
		callback(p, "crowns", "motif", 0.72, { c = C(255, 150, 40), l = C(255, 240, 200) })
		data.rise(p, "fire", 4, 0.5, { mode = "motifLoop", c = C(255, 110, 24), l = C(255, 220, 130), k = "idle" })
		data.rise(p, "crowns", 1.8, 0.55, { c = C(255, 170, 60), l = C(255, 244, 206), k = "idle", second = true })
	end
	function self.Eternal(p)
		callback(p, "feather", "feather", 0.7, { c = C(255, 180, 236), l = white })
		data.wings(p, 5.6, C(255, 206, 240), 0.95)
		data.rise(p, "runes", 2.6, 0.42, { c = C(255, 170, 232), l = white, le = 0.8, k = "idle" })
	end
	function self.Overlord(p)
		callback(p, "crowns", "motif", 0.78, { c = C(255, 30, 44), l = C(255, 226, 220) })
		data.rise(p, "runes", 4.4, 0.56, { c = C(255, 40, 50), l = C(255, 210, 200), le = 0.9 })
	end
end
return TitleRealm2