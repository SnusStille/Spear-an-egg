local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local FxKit = require(ReplicatedStorage.Shared:WaitForChild("FxKit"))
local newVector3, newCFrame = Vector3.new, CFrame.new
local fromRGB = Color3.fromRGB
local v = { c = fromRGB(142, 50, 255), l = fromRGB(214, 160, 255), k = fromRGB(12, 5, 24) }
local v2 = { c = fromRGB(255, 172, 32), l = fromRGB(255, 238, 186) }
local v3 = { c = fromRGB(70, 130, 255), l = fromRGB(190, 220, 255) }
local v4 = { c = fromRGB(255, 214, 120), l = fromRGB(255, 248, 226) }
local function up(position): CFrame
	return newCFrame(position)
end
local StoryFx = {}
StoryFx.__index = StoryFx

function StoryFx.new(data)
	local self = setmetatable(data, StoryFx)
	self.live, self.steps, self.voice, self.spoken = true, {}, {}, {}
	for _, cue in ipairs(data.m.scene.cues) do
		if cue[2] == "say" and not self.voice[cue[3]] then
			local sound = Instance.new("Sound")
			sound.Name = "Voice_" .. cue[3]
			sound.SoundId = "rbxassetid://" .. data.scenes.VOICE[cue[3]]
			sound.Volume = data.scenes.LOUD
			sound.SoundGroup = data.group
			sound.Parent = data.folder
			self.voice[cue[3]] = sound
		end
	end
	return self
end
function StoryFx:sounds()
	local result = {}
	for _, v in pairs(self.voice) do
		table.insert(result, v)
	end
	return result
end
function StoryFx:burst(position, p, p2)
	return FxKit.Burst(self.folder, if typeof(position) == "CFrame" then position else newCFrame(position), p, p2)
end
function StoryFx:each(step)
	table.insert(self.steps, step)
end
local function hand(p, p2)
	return p.A.cf[p2 .. "Hand"].Position
end
local function bez(p, p2, p3, alpha)
	return p:Lerp(p2, alpha):Lerp(p2:Lerp(p3, alpha), alpha)
end

local functions = {
	title = function(data)
		local title = data.m.scene.title
		if title then data.ui.title(title[1], title[2]) end
		data.snd:own("sealE", 0.4, 0.8)
	end,
	say = function(data, key)
		local line = data.scenes.LINES[key]
		data.ui.say(line[1], line[2], line[3])
		local entry = data.voice[key]
		if entry then
			entry.TimePosition = 0
			entry:Play()
		end
		table.insert(data.spoken, key)
		if data.music then data.music:say(line[3]) end
	end,

	armed = function(p, p2)
		p.fx:charge(p2, 1)
		p.fx:aura(p2, true)
	end,

	pulse = function(object, p)
		local position = object.m.E.A.cf.LeftLowerArm.Position
		object.fx:light(position, v.c, 18, 5 * p, 0.45)
		object:burst(position, {
			{ "wisp", 8, { c = v.c, l = v.l, s = 0.55, sp = 1 } },
			{ "spark", 12, { c = v.c, l = v.l, s = 0.8, sp = 0.8 } },
			{ "bolt", 2, { c = v.l, s = 0.6 } },
		})
		FxKit.Shock(object.folder, up(newVector3(position.X, object.fx.floor + 0.12, position.Z)), {
			c = v.c,
			r0 = 1,
			r = 9 * p,
			dur = 0.5,
			b = 1.8,
		})
		object.m.cam:shake(0.3 * p)
		object.snd:own("land", 0.95 * p, 0.62)
		object.snd:own("strain", 0.35 * p)
	end,

	mark = function(object, vector, p)
		local y = object.fx.floor + 0.12
		vector = object.m.stage * vector
		local position = newVector3(vector.X, y, vector.Z)
		local instance = FxKit.Host(object.folder, newCFrame(position))
		local attachment = Instance.new("Attachment")
		local attachment2 = Instance.new("Attachment")
		attachment.Parent = instance
		attachment2.Parent = instance
		local unit = Vector3.zAxis:Cross(Vector3.yAxis).Unit
		local beams = {}
		for i, v5 in ipairs({ { 2.4, fromRGB(8, 6, 16), 0, 1 }, { 1.3, v.c, 1, 3 }, { 0.42, v.l, 1, 4 } }) do
			local beam = Instance.new("Beam")
			beam.Attachment0 = attachment
			beam.Attachment1 = attachment2
			beam.FaceCamera = false
			beam.Segments = 10
			beam.Width0, beam.Width1 = v5[1], v5[1]
			beam.Color = ColorSequence.new(v5[2])
			beam.LightEmission, beam.LightInfluence, beam.Brightness = v5[3], 0, v5[4]
			beam.ZOffset = 0.03 * i
			beam.Parent = instance
			beams[i] = beam
		end
		local function fadeTo(x)
			for i, beam in ipairs(beams) do
				beam.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.12, math.max(x, if i == 1 then 0.1 else 0)),
					NumberSequenceKeypoint.new(0.88, math.max(x, if i == 1 then 0.1 else 0)),
					NumberSequenceKeypoint.new(1, 1),
				})
			end
		end
		fadeTo(0)
		FxKit.Run(0.16, function(p2)
			local z = p * FxKit.outc(p2)
			attachment.CFrame = CFrame.fromMatrix(newVector3(0, 0, -z), Vector3.zAxis, unit)
			attachment2.CFrame = CFrame.fromMatrix(newVector3(0, 0, z), Vector3.zAxis, unit)
		end)
		for i = -4, 4 do
			object:burst(position + newVector3(0, 0.3, i * p / 4.4), {
				{ "spark", 9, { c = v.c, l = v.l, sp = 1.1 } },
				{ "rock", 4, { c = fromRGB(40, 37, 58), s = 0.8 } },
				{ "wisp", 3, { c = v.c, l = v.l, s = 0.6, sp = 0.7 } },
			}, { size = Vector3.new(0.6, 0.2, 5), life = 2 })
		end
		object.fx:chunks(position, { n = 14, speed = 34, size = 0.8, spread = 8 })
		local instance2 = FxKit.Host(
			object.folder,
			newCFrame(position + Vector3.new(0, 0.3, 0)),
			(newVector3(0.8, 0.2, p * 1.7))
		)
		local result = FxKit.Emit(instance2, "wispUp", { c = v.c, l = v.l, rate = 20, s = 0.34, shape = "Box" })
		function object.line()
			object.line = nil
			result.Enabled = false
			FxKit.Run(1.6, fadeTo, function()
				instance:Destroy()
				instance2:Destroy()
			end)
		end
		object.fx:flash(0.5)
		object.m.cam:shake(0.8)
		object.snd:own("carve", 0.95, 0.9)
		object.snd:layer("crash", 0.9, 1.05, { skip = 0.005, eq = { -8, 2, 4 } })
	end,

	wave = function(object, p)
		local m = object.m
		local y = object.fx.floor + 3.6
		local x, z = m.E.F.Position.X + 5, m.E.F.Position.Z
		local max = math.max(y, m.chest(m.E).Y - 0.6)
		local y2 = max - y
		local flats = {
			FxKit.Flat(object.folder, {
				cf = newCFrame(x, y, z),
				tex = FxKit.T.slash,
				c = v.l,
				b = 4,
				size = 11,
				a = 0,
			}),
			FxKit.Flat(object.folder, {
				cf = newCFrame(x, y, z),
				tex = FxKit.T.slash,
				c = v.c,
				b = 3,
				size = 14,
				a = 0,
			}),
		}
		local t = m.t
		local wv = { on = true }
		object.wv = wv
		object:each(function(): boolean
			if not wv.on then
				for _, flat in ipairs(flats) do
					flat:Destroy()
				end
				return true
			end
			local clamped = math.clamp((m.t - t) / p, 0, 1)
			local x2 = m.P.F.Position.X - 3.4
			local x3 = x + (x2 - x) * clamped
			local y3 = y + y2 * (1 - clamped)
			local rz = 0.16 - math.atan2(y2, math.max(1, x2 - x))
			for i, flat in ipairs(flats) do
				flat:Set({
					cf = newCFrame(x3 - 0.8 * i, y3 + 0.05 * i, z) * CFrame.Angles(0, 0, rz),
					a = math.min(1, clamped * 9),
					spin = object.scenes.SLASH_SPIN or 0,
				})
			end
			wv.x = x3
			object:burst(newVector3(x3, y3, z), {
				{ "streak", 2, { c = v.c, l = v.l, s = 1, sp = 0.3 } },
				{ "wisp", 1, { c = v.c, l = v.l, s = 0.6, sp = 0.4 } },
			}, { size = Vector3.new(1, 0.6, 9), life = 1 })
			return clamped >= 1 and not m.gate
		end)
		object.snd:own("swingBig", 0.8, 0.85)
		object.snd:own("sweep", 0.7, 0.9)
	end,
	deflect = function(object)
		if object.wv then
			object.wv.on = false
			object.wv = nil
		end
		local m = object.m
		local position = m.P.sword * newVector3(0, 7 * m.P.k, 0)
		object.fx:flash(0.7)
		object.fx:light(position, v2.l, 30, 5, 0.4)
		object.fx:sparks(position, 2, true)
		object:burst(position, {
			{ "streak", 26, { c = v.c, l = v.l, s = 1.3, sp = 1.3 } },
			{ "streak", 16, { c = v2.c, l = v2.l, s = 1.2, sp = 1.2 } },
			{ "spike", 2, { s = 0.9, l = v2.l } },
		})
		object.fx:ringAir(position, Vector3.xAxis, 11, v2.l, 0.35, 2.6)

		for _, v5 in ipairs({ -1, 1 }) do
			local instance = FxKit.Flat(object.folder, {
				cf = newCFrame(position),
				tex = FxKit.T.slash,
				c = v.l,
				b = 4,
				size = 8,
				a = 1,
			})
			FxKit.Run(
				0.5,
				function(x)
					instance:Set({
						cf = newCFrame(position + newVector3(26 * x, 12 * x, v5 * 14 * x))
							* CFrame.Angles(v5 * 3 * x, 0, 0.6),
						a = 1 - x ^ 2,
						spin = x * 5,
					})
				end,
				function() instance:Destroy() end
			)
		end
		FxKit.Shock(object.folder, up(newVector3(position.X, object.fx.floor + 0.12, position.Z)), {
			c = v2.c,
			r0 = 1,
			r = 20,
			dur = 0.45,
		})
		m.cam:shake(0.9)
		m.cam:punch(0.08 * (m.calm or 1))
		object.snd:blade("heavy", 1.05, 1.04)
		object.snd:own("stop", 0.95, 1.1)
	end,
	gather = function(data)
		local m = data.m
		local instance = FxKit.Host(data.folder, m.E.sword * newCFrame(0, 7 * m.E.k, 0), Vector3.new(8, 10, 8))
		local result = FxKit.Emit(instance, "streak", {
			c = v.c,
			l = v.l,
			rate = 80,
			shape = "Sphere",
			inward = true,
			surface = true,
			sp = 0.45,
		})
		local result2 = FxKit.Emit(instance, "wisp", {
			c = v.c,
			l = v.l,
			rate = 16,
			shape = "Sphere",
			inward = true,
			surface = true,
			s = 0.7,
			sp = 0.7,
		})
		task.delay(0.9, function() result.Enabled, result2.Enabled = false, false end)
		task.delay(2.4, function() instance:Destroy() end)
		data.snd:own("charge", 0.5, 1.05)
	end,

	spearIn = function(object)
		local m = object.m
		local lightSpear, list, instance

		local character = game:GetService("Players").LocalPlayer.Character
		local equippedSpear = character and character:FindFirstChild("EquippedSpear")
		local spearHandle = equippedSpear
			and (equippedSpear:FindFirstChild("SpearHandle", true) or equippedSpear.PrimaryPart)
		if spearHandle and spearHandle:IsA("BasePart") then
			lightSpear = equippedSpear:Clone()
			lightSpear.Name = "LightSpear"
			list = {}
			instance = lightSpear:FindFirstChild(spearHandle.Name, true)
			local tip_Att = instance:FindFirstChild("Tip_Att", true)
			local butt_Att = instance:FindFirstChild("Butt_Att", true)
			local midpointZ = if tip_Att and butt_Att then (tip_Att.Position.Z + butt_Att.Position.Z) / 2 else 0
			for _, descendant in ipairs(lightSpear:GetDescendants()) do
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
						newCFrame(0, 0, -midpointZ) * instance.CFrame:ToObjectSpace(descendant.CFrame),
					})
				elseif descendant:IsA("Decal") then
					descendant.LocalTransparencyModifier = 0
				end
			end
			local highlight = Instance.new("Highlight")
			local c = v2.c
			local l = v2.l
			local occluded = Enum.HighlightDepthMode.Occluded
			highlight.FillColor = c
			highlight.OutlineColor = l
			highlight.FillTransparency = 0.35
			highlight.OutlineTransparency = 0
			highlight.DepthMode = occluded
			highlight.Parent = lightSpear
		end
		if not list or #list == 0 then
			lightSpear = Instance.new("Model")
			lightSpear.Name = "LightSpear"
			local function part(size, color, transparency)
				local part2 = Instance.new("Part")
				part2.Anchored = true
				part2.CanCollide = false
				part2.CanQuery = false
				part2.CanTouch = false
				part2.CastShadow = false
				part2.Material = Enum.Material.Neon
				part2.Color = color
				part2.Size = size
				part2.Transparency = transparency or 0
				part2.Parent = lightSpear
				return part2
			end
			list = { { part(Vector3.new(0.2, 0.2, 7), v2.l), newCFrame() } }
			instance = list[1][1]
		end
		lightSpear.Parent = object.folder
		local attachment = Instance.new("Attachment")
		attachment.Parent = instance
		local result = FxKit.Emit(attachment, "spark", { c = v2.c, l = v2.l, rate = 60, s = 0.8, sp = 0.4 })
		local result2 = FxKit.Emit(attachment, "mist", { c = v2.c, l = v2.l, rate = 16, s = 0.3, sp = 0.4 })
		local pointLight = Instance.new("PointLight")
		pointLight.Color = v2.c
		pointLight.Range = 14
		pointLight.Brightness = 3
		pointLight.Parent = instance
		local spear = {
			grow = 0,
			set = function(cframe, p)
				for _, item in ipairs(list) do
					item[1].CFrame = cframe * newCFrame(item[2].Position * p) * item[2].Rotation
				end
			end,
		}
		object:burst(hand(m.P, "Left"), {
			{ "spark", 22, { c = v2.c, l = v2.l, s = 0.8, sp = 0.7 } },
			{ "glint", 4, { c = Color3.new(1, 1, 1), s = 0.8 } },
			{ "wisp", 6, { c = v2.c, l = v2.l, s = 0.5 } },
		})
		object.spear = spear
		function spear.gone()
			result.Enabled, result2.Enabled = false, false
			pointLight.Enabled = false
			for _, descendant in ipairs(lightSpear:GetDescendants()) do
				if descendant:IsA("BasePart") or descendant:IsA("Decal") then
					descendant.Transparency = 1
				elseif
					descendant:IsA("ParticleEmitter")
					or descendant:IsA("Beam")
					or descendant:IsA("Trail")
					or descendant:IsA("Highlight")
					or descendant:IsA("Light")
				then
					descendant.Enabled = false
				end
			end
			task.delay(1.5, function() lightSpear:Destroy() end)
		end
		object:each(function(x): boolean
			if spear.done then return true end
			spear.grow = math.min(1, spear.grow + x / 0.28)
			local target = m.chest(m.E) + Vector3.new(0, 1.1, 0)
			if spear.fly then
				spear.fly = math.min(1, spear.fly + x / spear.dur)
				local position = bez(
					spear.from,
					spear.from:Lerp(target, 0.5) + Vector3.new(0, 1.4, 0),
					target,
					spear.fly
				)
				local result = bez(
					spear.from,
					spear.from:Lerp(target, 0.5) + Vector3.new(0, 1.4, 0),
					target,
					math.min(1.02, spear.fly + 0.03)
				)
				spear.set(
					CFrame.lookAt(
						position,
						if (result - position).Magnitude > 0.01 then result else target + (target - spear.from)
					),
					1
				)
				object:burst(position, {
					{ "streak", 3, { c = v2.c, l = v2.l, s = 0.9, sp = 0.3 } },
					{ "spark", 3, { c = v2.c, l = v2.l, s = 0.8, sp = 0.4 } },
				}, { life = 1.2 })
				return false
			end
			local position = hand(m.P, "Left")
			spear.set(CFrame.lookAt(position, target), spear.grow)
			return false
		end)
		object.snd:own("sealP", 0.6, 1.25)
	end,
	throw = function(data)
		local spear = data.spear
		if not spear then return end
		spear.from, spear.fly = hand(data.m.P, "Left"), 0
		spear.dur = math.max(0.12, data.throwLen or 0.45)
		data.fx:ringAir(spear.from, (data.m.chest(data.m.E) - spear.from).Unit, 5, v2.l, 0.3, 2.6)
		data.snd:own("lunge", 0.95, 1.2)
		data.snd:own("swingBig", 0.9, 1.12)
	end,
	spearHit = function(object)
		local m = object.m
		local spear = object.spear
		local sum = m.chest(m.E) + Vector3.new(0, 1.1, 0)
		if spear then
			spear.done = true
			spear.gone()
			object.spear = nil
		end
		object.fx:flash(0.9)
		object.fx:light(sum, v2.l, 40, 6, 0.6)
		object.fx:sparks(sum, 2.4, false)
		object:burst(sum, {
			{ "spike", 3, { s = 1.2, l = v2.l } },
			{ "streak", 30, { c = v2.c, l = v2.l, s = 1.4, sp = 1.3 } },
			{ "glass", 26, { c = v.c, l = v.l, s = 1.1, sp = 1.1 } },
			{ "shard", 20, { c = v.c, l = v.l, s = 1.1 } },
			{ "wisp", 14, { c = v.c, l = v.l, s = 1, sp = 2 } },
			{ "smoke", 8, { c = v.k, s = 0.9 } },
		})
		object.fx:ringAir(sum, Vector3.xAxis, 13, v2.l, 0.4, 2.6)
		object.fx:chunks(sum, {
			n = 16,
			speed = 40,
			size = 0.7,
			color = fromRGB(150, 70, 255),
			dir = Vector3.new(-0.5, 0.6, 0).Unit,
			wide = 0.7,
		})

		for _, part in ipairs(m.E.A.model:GetDescendants()) do
			if
				part:IsA("BasePart")
				and (part.Name:find("^F2_LeftUpperArm_") or part.Name:find("^F4_LeftUpperArm_"))
			then
				part.Transparency = 1
			end
		end
		m.cam:shake(1.1)
		m.cam:punch(0.1 * (m.calm or 1))
		object.snd:own("boom", 1, 1.05)
		object.snd:layer("crash", 1, 1.15, { skip = 0.005, eq = { -10, 2, 6 } })
		object.snd:play("shatter2", 0.55, 1.1)
	end,
	calm = function(p)
		if p.line then p.line() end
	end,

	smokeIn = function(object, p)
		local vector = object.m.stage * p
		object:burst(vector + Vector3.new(0, 2.6, 0), {
			{ "smoke", 14, { c = fromRGB(14, 16, 34), s = 0.8, sp = 0.6 } },
			{ "wisp", 12, { c = v3.c, l = v3.l, s = 0.8, sp = 0.6 } },
			{ "mote", 14, { c = v3.c, l = v3.l, s = 1.2 } },
		}, { size = Vector3.new(3, 5, 3) })
		FxKit.Shock(object.folder, up(vector + Vector3.new(0, 0.12, 0)), {
			c = v3.c,
			r0 = 1,
			r = 12,
			dur = 0.8,
			b = 1.8,
		})
		object.snd:play("smokeBreath", 0.5, 0.7)
		object.snd:own("sealE", 0.45, 0.72)
	end,
	smokeOut = function(object)
		local chest = object.m.chest(object.m.F)
		object:burst(chest, {
			{ "smoke", 18, { c = fromRGB(14, 16, 34), s = 1, sp = 0.8 } },
			{ "wisp", 16, { c = v3.c, l = v3.l, s = 1, sp = 0.9 } },
			{ "mote", 26, { c = v3.c, l = v3.l, s = 1.3, sp = 2 } },
		}, { size = Vector3.new(3, 6, 3) })
		object.snd:play("smokeBreath", 0.55, 0.62)
	end,

	gift = function(object, key: string)
		local m = object.m
		local v = if key == "F" then v3 else v4
		local entry = m[key]
		local instance = FxKit.Host(object.folder, newCFrame(entry.A.cf.RightHand.Position))
		instance.Shape = Enum.PartType.Ball
		instance.Material = Enum.Material.Neon
		instance.Color = v.l
		instance.Size = Vector3.new(0.1, 0.1, 0.1)
		instance.Transparency = 0
		local attachment = Instance.new("Attachment")
		attachment.Parent = instance
		local list = {
			FxKit.Emit(attachment, "wisp", { c = v.c, l = v.l, rate = 26, s = 0.42, sp = 0.35 }),
			FxKit.Emit(attachment, "mote", { c = v.c, l = v.l, rate = 24, s = 1.1 }),
			FxKit.Emit(attachment, "halo", { c = v.c, rate = 3, s = 0.42 }),
		}
		local pointLight = Instance.new("PointLight")
		pointLight.Color = v.c
		pointLight.Range = 16
		pointLight.Brightness = 3
		pointLight.Parent = instance
		local sum = 0
		object:each(function(p): boolean
			sum += p
			local sum2 = (entry.A.cf.RightHand.Position + entry.A.cf.LeftHand.Position) / 2 + Vector3.new(0, 0.55, 0)
			local sum3 = hand(m.P, "Left") + Vector3.new(0, 0.75, 0)
			local smoothed = FxKit.smooth((sum - 0.5) / 1.1)
			local smoothed2 = FxKit.smooth((sum - 2.1) / 0.8)
			local lerped = bez(sum2, sum2:Lerp(sum3, 0.5) + Vector3.new(0, 1.8, 0), sum3, smoothed):Lerp(
				m.chest(m.P),
				smoothed2
			)
			instance.CFrame = newCFrame(lerped + newVector3(0, math.sin(sum * 3) * 0.12, 0))
			local product = 0.75 * FxKit.outc(math.min(1, sum / 0.45)) * (1 - 0.92 * smoothed2)
			instance.Size = newVector3(product, product, product)
			if smoothed2 >= 1 then
				for _, item in ipairs(list) do
					item.Enabled = false
				end
				pointLight.Enabled = false
				instance.Transparency = 1
				task.delay(3, function() instance:Destroy() end)
				object:burst(lerped, {
					{ "spark", 26, { c = v.c, l = v.l, s = 0.9, sp = 0.8 } },
					{ "wispUp", 10, { c = v.c, l = v.l, s = 0.7 } },
				})
				FxKit.Shock(object.folder, up(newVector3(lerped.X, object.fx.floor + 0.12, lerped.Z)), {
					c = v.c,
					r0 = 1,
					r = 14,
					dur = 0.6,
				})
				object.fx:light(lerped, v.c, 22, 4, 0.7)
				object.snd:own("wakeP", 0.6, 1.2)
				return true
			end
			return false
		end)
		object.snd:own("sealP", 0.6, 0.9)
	end,
	vis = function(p, kind: string, flag)
		if kind == "swE" and not flag then p.fx:aura("E", false) end
	end,
	fadeOut = function(p, dark)
		p.m.dark = dark or 1
		if p.music then p.music:cue("still", (dark or 1) * 2.5) end
	end,

	beacon = function(object, p)
		local vector = object.m.stage * p
		local column = FxKit.Column(object.folder, vector, vector + Vector3.new(0, 90, 0), {
			c = v4.c,
			l = v4.l,
			w = 7,
			b = 1.1,
			layers = { { "smokey", 1, 1, 1.6, 0.5 }, { "smokey", 0.5, 2.2, 2.4, 0.35 }, { "glow", 0.3, 0, 3, 0.35 } },
		})
		local beam = { a = 0, to = 1 }
		object.beam = beam
		object:each(function(x): boolean
			beam.a += (beam.to - beam.a) * (1 - math.exp(-x * 2.5))
			column.Set(math.sin(object.m.time * 1.6) * 0.7 + 6.5, 0.55 * beam.a, 1.5)
			if beam.to == 0 and beam.a < 0.02 then
				column.Destroy()
				return true
			end
			return false
		end)
		local host = FxKit.Host(object.folder, newCFrame(vector + Vector3.new(0, 5, 0)), Vector3.new(7, 9, 7))
		beam.e = FxKit.Emit(host, "mote", { c = v4.c, l = v4.l, rate = 16, shape = "Box", s = 1.2 })
		beam.host = host

		local sig = FxKit.Sigil(object.folder, newCFrame(object.m.stage * Vector3.new(0, 0.02, -4)), {
			c = v.c,
			r = 5.5,
			b = 2.6,
		})
		object.sig = sig
		local sum = 0
		object:each(function(p): boolean
			sum += p
			if object.sig ~= sig then
				sig.Destroy()
				return true
			end
			sig.Set(math.min(1, sum), sum * 0.25, math.sin(sum * 2) * 0.15 + 0.75)
			return false
		end)
	end,
	rattle = function(data, p)
		if data.set then data.set.pull = 0.9 * p end
		data.m.cam:shake(0.25 * p)
		data.snd:own("edge", 0.2 * p, 0.55)
		task.delay(0.13, function()
			if data.live then data.snd:own("edge", 0.16 * p, 0.62) end
		end)
		task.delay(0.29, function()
			if data.live then data.snd:own("edge", 0.13 * p, 0.5) end
		end)
		data.snd:own("strain", 0.4 * p)
	end,
	gatherP = function(data)
		local m = data.m
		local instance = FxKit.Host(data.folder, newCFrame(m.chest(m.P) + Vector3.new(0, 4, 0)), Vector3.new(8, 10, 8))
		local result = FxKit.Emit(instance, "streak", {
			c = v2.c,
			l = v2.l,
			rate = 70,
			shape = "Sphere",
			inward = true,
			surface = true,
			sp = 0.45,
		})
		task.delay(0.8, function() result.Enabled = false end)
		task.delay(2, function() instance:Destroy() end)
		data.snd:own("charge", 0.45, 1.15)
	end,
	pin = function(data, p)
		local vector = data.m.stage * p
		data.fx:flash(0.6)
		data.fx:light(vector + Vector3.new(0, 2, 0), v2.c, 26, 5, 0.5)
		FxKit.Crack(data.folder, up(vector + Vector3.new(0, 0.06, 0)), {
			c = v2.c,
			r = 7,
			hold = 6,
			fade = 1,
			stay = true,
		})
		FxKit.Shock(data.folder, up(vector + Vector3.new(0, 0.14, 0)), { c = v.c, r0 = 1, r = 13, dur = 0.5, b = 2.6 })
		data.fx:sparks(vector + Vector3.new(0, 0.4, 0), 2, true)
		data.m.cam:shake(0.8)
		data.m.cam:punch(0.07 * (data.m.calm or 1))
		data.snd:own("stop", 1.1, 0.95)
		data.snd:own("land", 0.8, 0.9)
	end,
	unchain = function(object, p)
		local vector = object.m.stage * p
		if object.set then object.set.broken = true end
		object.sig = nil
		if object.beam then
			object.beam.to = 0
			object.beam.e.Enabled = false
		end
		object.fx:flash(1)
		object.fx:light(vector + Vector3.new(0, 3, 0), v4.c, 46, 7, 0.9)
		object:burst(vector + Vector3.yAxis, {
			{ "spike", 3, { s = 1.2, l = v4.l } },
			{ "streak", 34, { c = v4.c, l = v4.l, s = 1.4, sp = 1.3 } },
			{ "spark", 40, { c = v4.c, l = v4.l, sp = 1.6 } },
			{ "glass", 22, { c = v.c, l = v.l, s = 1, sp = 1 } },
		})
		FxKit.Shock(object.folder, up(vector + Vector3.new(0, 0.14, 0)), { c = v4.c, r0 = 1, r = 30, dur = 0.8, b = 3 })
		FxKit.Shock(object.folder, up(vector + Vector3.new(0, 0.24, 0)), {
			c = v4.l,
			r0 = 1,
			r = 18,
			dur = 0.5,
			b = 2.6,
		})
		FxKit.Pillar(object.folder, object.m.stage * Vector3.new(0, 0, -10), {
			c = v4.c,
			l = v4.l,
			h = 80,
			w = 10,
			dur = 1.2,
		})
		object.m.cam:shake(1.3)
		object.m.cam:punch(0.12 * (object.m.calm or 1))
		object.snd:own("boom", 1.1, 1)
		object.snd:own("wakeP", 1)

		for i = 0, 3 do
			task.delay(i * 0.09 + 0.05, function()
				if object.live then object.snd:own("edge", 0.4, i * 0.07 + 0.6) end
			end)
		end
	end,

	ascend = function(object)
		local e = object.m.E
		local isWatch = object.m.scene.name == "watch"
		local v5 = if isWatch then v2 else v4
		local v6 = if isWatch then v else v4
		local chest = object.m.chest(e)
		local vector3 = newVector3(chest.X, object.fx.floor, chest.Z)
		FxKit.Pillar(object.folder, vector3, { c = v5.c, l = v5.l, h = 110, w = 8, dur = 1.8 })
		for i = 0, 5 do
			task.delay(i * 0.12, function()
				if object.live then
					object:burst(chest + newVector3(0, i * 1.6, 0), {
						{ "mote", 14, { c = v5.c, l = v5.l, s = 1.4, sp = 2 } },
						{
							"spark",
							10,
							{ c = v6.c, l = v6.l, s = 1, sp = 0.7, set = { Acceleration = Vector3.new(0, 22, 0) } },
						},
						{ "wispUp", 5, { c = v5.c, l = v5.l, s = 0.9 } },
					}, { size = Vector3.new(4, 5, 4) })
				end
			end)
		end
		FxKit.Shock(object.folder, up(vector3 + Vector3.new(0, 0.12, 0)), {
			c = v5.c,
			r0 = 1,
			r = 20,
			dur = 0.8,
			b = 2,
		})
		object.fx:light(chest, v5.l, 34, 5, 1.2)
		object.snd:own("wakeP", 0.8, 0.8)
		object.snd:own("sealP", 0.6, 0.8)
	end,

	seat = function(object)
		local stage = object.m.stage
		local list = {}
		for i, v5 in ipairs({ { "mandala", 40, v.c, 0.55, 0.06 }, { "sigil", 17, v2.c, 0.6, -0.12 } }) do
			list[i] = {
				FxKit.Flat(object.folder, {
					cf = stage * newCFrame(0, 0.2 + 0.03 * i, 0),
					tex = FxKit.T[v5[1]],
					c = v5[3],
					b = 2,
					size = v5[2],
					a = 0,
				}),
				v5[4],
				v5[5],
			}
		end
		local sum = 0
		object:each(function(p): boolean
			sum += p
			for _, item in ipairs(list) do
				item[1]:Set({
					a = item[2] * math.min(1, sum / 1.5) * (math.sin(sum * 1.4) * 0.15 + 0.85),
					spin = sum * item[3],
				})
			end
			return false
		end)
		local host = FxKit.Host(object.folder, stage * newCFrame(0, 6, 0), Vector3.new(50, 12, 50))
		FxKit.Emit(host, "mote", { c = v2.c, l = v2.l, rate = 14, shape = "Box", s = 1.1 })
		FxKit.Emit(host, "mote", { c = v.c, l = v.l, rate = 10, shape = "Box", s = 1.1 })
	end,
	omen = function(data, p)
		local vector = data.m.stage * p
		FxKit.Pillar(data.folder, vector, { c = v2.c, l = v2.l, h = 90, w = 7, dur = 1.6 })
		FxKit.Shock(data.folder, up(vector + Vector3.new(0, 0.25, 0)), { c = v2.c, r0 = 1, r = 16, dur = 0.9, b = 2.2 })
		data.fx:light(vector + Vector3.new(0, 8, 0), v2.c, 40, 4, 1.6)
		data.snd:own("sealE", 0.7, 0.8)
		data.snd:own("wakeE", 0.6, 0.8)
	end,
	touch = function(object)
		local position = object.m.E.F.Position
		local vector3 = newVector3(position.X, object.fx.floor + 0.2, position.Z)
		FxKit.Shock(object.folder, up(vector3), { c = v2.c, r0 = 1, r = 22, dur = 0.7, b = 2.6 })
		FxKit.Shock(object.folder, up(vector3 + Vector3.new(0, 0.1, 0)), {
			c = v.c,
			r0 = 1,
			r = 14,
			dur = 0.5,
			b = 2.4,
		})
		object:burst(vector3, {
			{ "wisp", 12, { c = v.c, l = v.l, s = 0.9, sp = 1.6 } },
			{ "spark", 22, { c = v2.c, l = v2.l, sp = 1.2 } },
		}, { size = Vector3.new(5, 0.4, 5) })
		object.m.cam:shake(0.7)
		object.snd:own("land", 1.1, 0.8)
	end,
	ring = function(object, kind: string)
		local entry = object.m[kind]
		local product = (if kind == "P" then object.m.gold else entry.sword) * newVector3(0, 9 * entry.k, 0)
		local v5 = if kind == "P" then v2 else v
		object.fx:light(product, v5.c, 20, 4, 0.7)
		object:burst(product, {
			{ "glint", 4, { c = Color3.new(1, 1, 1), s = 0.9 } },
			{ "spark", 14, { c = v5.c, l = v5.l, s = 0.7, sp = 0.6 } },
		}, { size = Vector3.new(1, 4, 1) })
		object.snd:own("edge", 0.22, if kind == "P" then 1.5 else 0.8)
		object.snd:own("sealP", 0.25, if kind == "P" then 1.2 else 0.8)
	end,
	eggShow = function(data)
		local egg = data.set and data.set.egg
		if not egg then return end
		egg.on = true
		local position = data.m.stage * data.scenes.EGG
		FxKit.Pillar(data.folder, newVector3(position.X, data.fx.floor, position.Z), {
			c = v.c,
			l = v.l,
			h = 120,
			w = 14,
			dur = 2.6,
		})
		data.fx:light(position, v2.c, 50, 3, 2.5)
		local host = FxKit.Host(data.folder, newCFrame(position), Vector3.new(22, 26, 22))
		egg.e = {
			FxKit.Emit(host, "mote", { c = v2.c, l = v2.l, rate = 22, shape = "Sphere", surface = true, s = 1.4 }),
			FxKit.Emit(host, "smoke", { c = v.k, rate = 5, shape = "Sphere", surface = true, s = 1, sp = 0.4 }),
		}
		local pointLight = Instance.new("PointLight")
		pointLight.Color = fromRGB(196, 150, 255)
		pointLight.Range = 44
		pointLight.Brightness = 0.7
		pointLight.Parent = host
		egg.l = pointLight
		data.snd:own("rift", 0.45, 0.7)
		data.snd:own("strain", 0.5, 0.7)
		data.m.cam:shake(0.4)
	end,
	tremble = function(data)
		local egg = data.set and data.set.egg
		if egg then egg.shake = 0.7 end
		data.m.cam:shake(0.5)
		data.snd:own("strain", 0.7, 0.6)
		data.snd:own("land", 0.7, 0.55)
	end,
	eggCrack = function(object)
		local egg = object.set and object.set.egg
		local vector = object.m.stage * object.scenes.EGG
		if egg then
			egg.shake = 1.4
			egg.show.Crack1 = true
			if egg.l then
				egg.l.Color = fromRGB(255, 196, 110)
				egg.l.Brightness = 2.6
			end
		end
		local sum = vector + Vector3.new(0, 8.7, 6)
		object.fx:flash(1)
		object.fx:light(sum, v2.l, 60, 8, 1.2)
		object:burst(sum, {
			{ "spike", 3, { s = 1.8, l = v2.l } },
			{ "streak", 40, { c = v2.c, l = v2.l, s = 1.7, sp = 1.6 } },
			{ "glass", 26, { c = v2.c, l = v2.l, s = 1.6, sp = 1.2 } },
			{ "rock", 26, { c = fromRGB(40, 36, 58), s = 1.8, sp = 1.1 } },
			{ "wisp", 16, { c = v2.c, l = v2.l, s = 1.6, sp = 2 } },
		}, { size = Vector3.new(4, 4, 1) })
		object.fx:ringAir(sum, Vector3.zAxis, 34, v2.l, 0.8, 3)
		FxKit.Shock(object.folder, up(newVector3(vector.X, object.fx.floor + 0.3, vector.Z)), {
			c = v2.c,
			r0 = 4,
			r = 60,
			dur = 1.1,
			b = 3,
		})
		object.m.cam:shake(1.6)
		object.m.cam:punch(0.14 * (object.m.calm or 1))
		object.snd:layer("crash", 1.7, 0.8, { skip = 0.005, eq = { -6, 2, 4 } })
		object.snd:layer("slam", 0.8, 0.85, { skip = 0.01 })
		object.snd:own("stop", 1, 0.7)

		object.heart = true
		task.spawn(function()
			task.wait(0.8)
			while object.heart and object.live do
				object.snd:own("land", 1, 0.55)
				if egg then
					egg.shake = math.max(egg.shake, 0.18)
					if egg.l then egg.l.Brightness = 3.4 end
				end
				task.wait(0.26)
				if not object.heart then
					break
				end
				object.snd:own("land", 0.65, 0.5)
				if egg and egg.l then egg.l.Brightness = 1.4 end
				task.wait(0.8)
			end
		end)
	end,

	eggThere = function(data)
		local egg = data.set and data.set.egg
		if not egg then return end
		local position = data.m.stage * data.scenes.EGG
		local host = FxKit.Host(data.folder, newCFrame(position), Vector3.new(22, 26, 22))
		egg.e = {
			FxKit.Emit(host, "mote", { c = v2.c, l = v2.l, rate = 26, shape = "Sphere", surface = true, s = 1.4 }),
			FxKit.Emit(host, "smoke", { c = v.k, rate = 5, shape = "Sphere", surface = true, s = 1, sp = 0.4 }),
		}
		local pointLight = Instance.new("PointLight")
		pointLight.Color = fromRGB(226, 170, 255)
		pointLight.Range = 48
		pointLight.Brightness = 1.3
		pointLight.Parent = host
		egg.l = pointLight
		data.snd:own("strain", 0.35, 0.6)
	end,
	chains = function(object)
		local egg = object.set and object.set.egg
		local vector = object.m.stage * object.scenes.EGG
		local sum = vector + Vector3.new(0, 0, 10)
		if egg then
			egg.shake = 1.6
			egg.show.Chain = false
			egg.show.Crack2 = true
			if egg.l then
				egg.l.Color = fromRGB(255, 200, 150)
				egg.l.Brightness = 3
			end
		end
		object.fx:flash(1)
		object.fx:light(sum, v2.l, 64, 8, 1.2)
		local color = fromRGB(58, 50, 74)
		object:burst(sum, {
			{ "spike", 4, { s = 1.9, l = v2.l } },
			{ "streak", 46, { c = v2.c, l = v2.l, s = 1.7, sp = 1.7 } },
			{ "rock", 46, { c = color, s = 1.7, sp = 1.4 } },
			{ "glass", 24, { c = v.c, l = v.l, s = 1.5, sp = 1.3 } },
			{ "spark", 50, { c = v2.c, l = v2.l, sp = 1.8 } },
		}, { size = Vector3.new(14, 14, 3) })
		for i = 0, 4 do
			task.delay(i * 0.06, function()
				if object.live then
					local angle = i / 5 * 2 * math.pi
					object:burst(vector + newVector3(math.cos(angle) * 9, math.sin(angle) * 9, 6), {
						{ "rock", 9, { c = color, s = 1.5, sp = 1.1 } },
						{ "spark", 12, { c = v2.c, l = v2.l, sp = 1.2 } },
					})
					object.snd:own("edge", 0.5, i * 0.08 + 0.5)
				end
			end)
		end
		object.fx:chunks(newVector3(vector.X, object.fx.floor + 12, vector.Z + 9), {
			n = 24,
			speed = 46,
			size = 1.3,
			dir = Vector3.new(0, 0.6, 1).Unit,
			wide = 0.8,
			spread = 8,
			color = color,
		})
		object.fx:ringAir(vector + Vector3.new(0, 0, 8), Vector3.zAxis, 40, v2.l, 0.8, 3)
		FxKit.Shock(object.folder, up(newVector3(vector.X, object.fx.floor + 0.3, vector.Z)), {
			c = v2.c,
			r0 = 4,
			r = 64,
			dur = 1.1,
			b = 3,
		})
		object.m.cam:shake(1.7)
		object.m.cam:punch(0.14 * (object.m.calm or 1))
		object.snd:layer("crash", 1.7, 0.85, { skip = 0.005, eq = { -6, 2, 4 } })
		object.snd:layer("slam", 0.9, 0.8, { skip = 0.01 })
		object.snd:own("boom", 1, 0.8)
	end,

	bond = function(object, value: number?)
		local m = object.m
		local position = m.stage * object.scenes.EGG + Vector3.new(0, -0.6, 11.5)
		local color = fromRGB(255, 130, 214)
		local color2 = fromRGB(255, 232, 196)
		local instance = FxKit.Host(object.folder, newCFrame(position))
		instance.Shape = Enum.PartType.Ball
		instance.Material = Enum.Material.Neon
		instance.Color = color2
		instance.Size = Vector3.new(0.1, 0.1, 0.1)
		instance.Transparency = 0
		local attachment = Instance.new("Attachment")
		attachment.Parent = instance
		local list = {
			FxKit.Emit(attachment, "wisp", { c = color, l = color2, rate = 46, s = 0.9, sp = 0.5 }),
			FxKit.Emit(attachment, "mote", { c = v2.c, l = v2.l, rate = 40, s = 1.6 }),
			FxKit.Emit(attachment, "halo", { c = color, rate = 5, s = 0.9 }),
		}
		local pointLight = Instance.new("PointLight")
		pointLight.Color = color
		pointLight.Range = 30
		pointLight.Brightness = 5
		pointLight.Parent = instance
		object.fx:light(position, color2, 40, 6, 0.6)
		object:burst(position, {
			{ "spark", 30, { c = color, l = color2, s = 1.2 } },
			{ "wisp", 12, { c = color, l = color2, s = 1.2 } },
		})
		object.snd:own("wakeE", 0.8, 1.1)
		local sum = 0
		object:each(function(p): boolean
			sum += p
			local sum2 = hand(m.P, "Left") + Vector3.new(0, 0.6, 0)
			local v = math.clamp(sum / (value or 1.6), 0, 1)
			v = v * v * (1.6 - v * 0.6)
			local position2 = bez(position, newVector3(position.X - 7, position.Y + 3, position.Z + 9), sum2, v)
			instance.CFrame = newCFrame(position2)
			local product = (math.min(1, sum / 0.5) * 1.9 + 0.6) * (1 - v * 0.6)
			instance.Size = newVector3(product, product, product)
			if v >= 1 then
				for _, item in ipairs(list) do
					item.Enabled = false
				end
				pointLight.Enabled = false
				instance.Transparency = 1
				task.delay(3, function() instance:Destroy() end)
				local vector3 = newVector3(position2.X, object.fx.floor, position2.Z)
				object.fx:flash(1)
				object.fx:light(position2, color2, 44, 8, 0.9)
				FxKit.Pillar(object.folder, vector3, { c = color, l = color2, h = 110, w = 9, dur = 1.6 })
				object:burst(position2, {
					{ "spike", 3, { s = 1.3, l = color2 } },
					{ "spark", 44, { c = color, l = color2, sp = 1.8 } },
					{ "wispUp", 18, { c = color, l = color2, s = 1.1 } },
					{ "feather", 14, { c = color2, s = 0.9, sp = 0.9 } },
				})
				FxKit.Shock(object.folder, up(vector3 + Vector3.new(0, 0.14, 0)), {
					c = color,
					r0 = 1,
					r = 34,
					dur = 0.9,
					b = 3,
				})
				FxKit.Shock(object.folder, up(vector3 + Vector3.new(0, 0.24, 0)), {
					c = color2,
					r0 = 1,
					r = 20,
					dur = 0.6,
					b = 2.6,
				})
				m.cam:shake(1.1)
				m.cam:punch(0.12 * (m.calm or 1))
				object.snd:own("wakeP", 1.1, 1)
				object.snd:own("boom", 0.8, 1.15)
				object.snd:own("sealP", 0.7, 0.9)

				local host = FxKit.Host(object.folder, newCFrame(position2))
				local attachment = Instance.new("Attachment")
				attachment.Parent = host
				FxKit.Emit(attachment, "wisp", { c = color, l = color2, rate = 10, s = 0.24, sp = 0.3 })
				FxKit.Emit(attachment, "mote", { c = v2.c, l = v2.l, rate = 8, s = 0.5 })
				local pointLight2 = Instance.new("PointLight")
				pointLight2.Color = color
				pointLight2.Range = 11
				pointLight2.Brightness = 0.8
				pointLight2.Parent = host
				object:each(function(): boolean
					if object.live then
						host.CFrame = newCFrame(hand(m.P, "Left") + Vector3.new(0, 0.45, 0))
						return false
					end
					return true
				end)
				return true
			end
			return false
		end)
	end,
	eggEye = function(object)
		local egg = object.set and object.set.egg
		local position = object.m.stage * object.scenes.EGG
		if egg then egg.show.Eyes = true end
		object.fx:light(position + Vector3.new(0, 0, 9), v2.l, 46, 6, 1.4)
		object.fx:dim(0.1, 0.7)
		object:burst(position + Vector3.new(0, -1, 9), {
			{ "wisp", 14, { c = v2.c, l = v2.l, s = 1.5, sp = 0.8 } },
			{ "spark", 24, { c = v2.c, l = v2.l, s = 1.2 } },
		}, { size = Vector3.new(12, 3, 1) })
		object.snd:own("wakeE", 0.9, 0.62)
		object.snd:own("strain", 0.6, 0.55)

		local eyeW = { a = 0, to = 1 }
		object.eyeW = eyeW
		local flats = {
			FxKit.Flat(object.folder, {
				cf = newCFrame(position),
				tex = FxKit.T.glow,
				c = fromRGB(12, 4, 22),
				le = 0,
				b = 1,
				size = 13,
				a = 0,
			}),
			FxKit.Flat(object.folder, {
				cf = newCFrame(position),
				tex = FxKit.T.glow,
				c = v2.c,
				b = 1.6,
				size = 15,
				a = 0,
			}),
			FxKit.Flat(object.folder, {
				cf = newCFrame(position),
				tex = "rbxassetid://78735097559927",
				c = Color3.new(1, 1, 1),
				le = 0.12,
				b = 2.1,
				size = 12,
				a = 0,
			}),
		}
		object:each(function(x): boolean
			eyeW.a += (eyeW.to - eyeW.a) * (1 - math.exp(-x * (eyeW.to > 0 and 3.4 or 6)))
			local cframePosition = workspace.CurrentCamera.CFrame.Position
			local position2 = (egg and egg.cf and egg.cf.Position or position) + Vector3.new(0, -0.6, 0)
			local direction = (cframePosition - position2).Unit
			local cross = Vector3.yAxis:Cross(direction)
			local unit = cross.Unit
			for i, flat in ipairs(flats) do
				flat:Set({
					cf = CFrame.fromMatrix(position2 + direction * (10.9 + 0.25 * i), direction:Cross(unit), direction),
					size = ({ 19, 24, 15 })[i] * (0.7 + 0.3 * eyeW.a),
					a = ({ 0.95, 0.22, 1 })[i] * eyeW.a,
				})
			end
			if eyeW.to == 0 and eyeW.a < 0.02 then
				for _, flat in ipairs(flats) do
					flat:Destroy()
				end
				return true
			end
			return false
		end)
	end,
	eggSleep = function(data)
		local egg = data.set and data.set.egg
		data.fx:dim(0, 0.6)
		if egg then
			egg.show.Eyes = 0.25
			if egg.l then egg.l.Brightness = 1 end
		end
		local eyeW = data.eyeW
		if eyeW then eyeW.to = 0 end
	end,
	planted = function(data)
		local vector = data.m.E.sword * newVector3(0, 12 * data.m.E.k, 0)
		local vector3 = newVector3(vector.X, data.fx.floor + 0.12, vector.Z)
		FxKit.Crack(data.folder, up(vector3), { c = v2.c, r = 6, hold = 7, fade = 1, stay = true })
		FxKit.Shock(data.folder, up(vector3 + Vector3.new(0, 0.1, 0)), { c = v.c, r0 = 1, r = 16, dur = 0.6 })
		data.fx:sparks(vector3 + Vector3.new(0, 0.4, 0), 1.4, false)
		data.m.cam:shake(0.7)
		data.snd:own("stop", 0.9, 0.85)
		data.snd:own("land", 0.7, 0.9)
	end,
	leaveSword = function(p) p.m.looseE = p.m.E.sword end,

	last = function(object)
		local m = object.m
		object.fx:dim(0, 0.12)
		local point = m.point or m.chest(m.E)
		local offset = m.E.F.Position - m.P.F.Position
		offset = newVector3(offset.X, 0, offset.Z).Unit
		local vector3 = newVector3(point.X, object.fx.floor, point.Z)
		object.fx:flash(1)
		object.fx:light(point, v2.l, 52, 8, 0.7)
		object.fx:sparks(point, 3, false)
		object:burst(point, {
			{ "hit", 1, { s = 0.5, l = v2.l } },
			{ "spike", 3, { s = 1.5, l = v2.l } },
			{ "streak", 40, { c = v2.c, l = v2.l, s = 1.6, sp = 1.6 } },
			{ "spark", 46, { c = v2.c, l = v2.l, sp = 2 } },
			{ "wisp", 16, { c = v.c, l = v.l, sp = 2.2 } },
		})
		FxKit.Shock(object.folder, up(vector3 + Vector3.new(0, 0.25, 0)), {
			c = v2.c,
			r0 = 2,
			r = 46,
			dur = 0.75,
			b = 3.2,
		})
		FxKit.Shock(object.folder, up(vector3 + Vector3.new(0, 0.35, 0)), {
			c = v2.l,
			r0 = 1,
			r = 28,
			dur = 0.5,
			b = 2.8,
		})
		for i = 0, 5 do
			task.delay(i * 0.07, function()
				if object.live then
					object.fx:ringAir(
						point + offset * (i * 7 + 5) + newVector3(0, i * 0.4, 0),
						offset,
						i * 2.6 + 9,
						if i % 2 == 0 then v2.c else v2.l,
						0.45,
						3
					)
				end
			end)
		end
		object.fx:chunks(vector3 + offset * 7, {
			n = 18,
			dir = (offset + Vector3.new(0, 0.45, 0)).Unit,
			speed = 58,
			size = 1.2,
		})
		object.fx:ghost("E", 0.6)
		m.cam:shake(1.5)
		m.cam:punch(0.15 * (m.calm or 1))
		object.snd:cue("final")
	end,
	gate = function(state, kind)
		state.ui.gate(kind)
		if kind == "hold" then state.grindS = state.snd:blade("lock", 0.9) or nil end
	end,
	gateEnd = function(state, kind: string)
		state.ui.gate(nil)
		if kind == "hold" and state.grindS and state.grindS.Parent then
			TweenService:Create(state.grindS, TweenInfo.new(0.2), { Volume = 0 }):Play()
			state.grindS = nil
		end
	end,
	judge = function(text, text2)
		text.ui.judge(text2)
		text.snd:own("edge", if text2:find("PERFECT") then 0.4 else 0.25, if text2:find("PERFECT") then 1.5 else 1.3)
	end,
}
StoryFx.Q = functions

function StoryFx:cue(kind: string, kind2: string, p, p2): boolean
	if kind == "tap" or kind == "hit" then self.ui.beat() end
	if kind == "gate" and kind2 == "throw" then self.throwLen = self.m.scene.throwLen or 0.45 end
	local callback = self.m.scene.q and self.m.scene.q[kind] or functions[kind]
	if not callback or not self.live then return false end
	local success, result = pcall(callback, self, kind2, p, p2)
	if not success then warn("[Story] " .. kind .. ": " .. tostring(result)) end
	return true
end
function StoryFx:step(_, p)
	for i = #self.steps, 1, -1 do
		local success, result = pcall(self.steps[i], p)
		if not success then warn("[Story] " .. tostring(result)) end
		if result or not success then table.remove(self.steps, i) end
	end
end
function StoryFx:destroy()
	self.live = false
	self.heart = false
end
return StoryFx