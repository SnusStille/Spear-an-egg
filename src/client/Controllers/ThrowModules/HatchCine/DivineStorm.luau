local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local DivineFx = require(script.Parent:WaitForChild("DivineFx"))

local DivineStorm = {}
DivineStorm.__index = DivineStorm

local newVector3 = Vector3.new
local fromRGB = Color3.fromRGB
local smooth, seg, lerp, nseq = DivineFx.smooth, DivineFx.seg, DivineFx.lerp, DivineFx.nseq
local white = Color3.new(1, 1, 1)
local v = fromRGB(196, 206, 236)
local v2 = fromRGB(255, 234, 200)
local v3 = fromRGB(50, 54, 70)
local result = fromRGB(240, 196, 128)
local color = fromRGB(236, 222, 200)
local v4 = fromRGB(196, 214, 255)
local v5 = fromRGB(110, 140, 255)
local color2 = fromRGB(255, 196, 70)
local color3 = fromRGB(255, 238, 176)
local result2 = fromRGB(99, 246, 238)
local v6 = fromRGB(56, 62, 84)
local v7 = fromRGB(28, 32, 46)
local v8 = fromRGB(44, 48, 62)
local v9 = fromRGB(22, 24, 32)
local v10 = fromRGB(236, 230, 216)
local v11 = fromRGB(228, 198, 156)
local v12 = fromRGB(158, 156, 162)
local v13 = fromRGB(126, 110, 96)
local v14 = fromRGB(150, 146, 144)

local function env(t: number, list)
	if t <= list[1] then return list[2] end
	for i = 3, #list, 2 do
		if t <= list[i] then
			local ratio = (t - list[i - 2]) / math.max(list[i] - list[i - 2], 0.0001)
			return list[i - 1] + (list[i + 1] - list[i - 1]) * ratio * ratio * (3 - ratio * 2)
		end
	end
	return list[#list]
end

local function recolor(data, white: Color3, color: Color3)
	local colorSequence = ColorSequence.new(white)
	local colorSequence2 = ColorSequence.new(color)
	for i = 1, data.segs do
		data.coreB[i].Color = colorSequence
		data.glowB[i].Color = colorSequence2
	end
end

local list = {
	v, v2, v3, color, v4, v5, v6, v7, v8, v9,
	v10, v11, v12, v13, v14,
}
local list2 = {
	fromRGB(240, 230, 255), fromRGB(255, 236, 210), fromRGB(62, 40, 104), fromRGB(232, 218, 255), fromRGB(214, 236, 255), fromRGB(150, 120, 255),
	fromRGB(178, 140, 236), fromRGB(74, 44, 132), fromRGB(134, 104, 186), fromRGB(52, 34, 104), fromRGB(206, 178, 255), fromRGB(126, 90, 196),
	fromRGB(166, 142, 214), fromRGB(80, 58, 140), fromRGB(128, 106, 180),
}
local function palette(list)
	v, v2, v3, color, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14 = table.unpack(list)
end

function DivineStorm.new(scene)
	local self = setmetatable({}, DivineStorm)
	local ctx = scene.ctx
	local cfg = ctx.cfg
	self.scene = scene
	self.ctx = ctx
	self.c = cfg
	self.lite, self.reduced = scene.lite, scene.reduced
	self.cel = scene.celestial == true
	palette(if self.cel then list2 else list)
	self.rng = Random.new(4242)
	self.G, self.gy = scene.eggGround, scene.gy
	local divineStorm = Instance.new("Folder")
	divineStorm.Name = "DivineStorm"
	divineStorm.Parent = ctx.folder
	self.folder = divineStorm
	local divineStormGrade = Instance.new("ColorCorrectionEffect")
	divineStormGrade.Name = "DivineStormGrade"
	divineStormGrade.Parent = Lighting
	self.cc = divineStormGrade
	self.ccLast = {}
	self.flashK, self.flashGold, self.pulseK, self.shockK = 0, false, 0, 0
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		self.atm = {
			inst = atmosphere,
			d = atmosphere.Density,
			h = atmosphere.Haze,
			g = atmosphere.Glare,
			col = atmosphere.Color,
			dec = atmosphere.Decay,
		}
	end
	self:_buildClouds()
	self:_buildSea()
	self:_buildWeather()
	self:_buildBolts()
	self.bigSeal = self:_buildSeal(26, if self.lite then 14 else 24, if self.lite then 10 else 16)
	self.groundSeal = self:_buildSeal(12.5, if self.lite then 12 else 20, if self.lite then 8 else 14)
	self:_buildRocks()
	self:_buildBeads()
	self:_buildRelease()
	self:_boneTrails()
	self.sealRot, self.gsealRot, self.sealPulse = 0, 0, 0
	self.t = 0
	return self
end

function DivineStorm:_buildClouds()
	local rng, lite = self.rng, self.lite
	self.clouds, self.cparts, self.ccfs = {}, {}, {}
	local count = if lite then 16 else 28
	for i = 1, count do
		local v = if i % 2 == 0 then 1 else 2
		local cloud = {
			ang = i / count * (2 * math.pi) + rng:NextNumber(-0.12, 0.12), r =
				if v == 1 then rng:NextNumber(72, 118) else rng:NextNumber(122, 190),
			y = rng:NextNumber(46, 74) + (v - 1) * 12, sp = if v == 1 then 1 else 0.7, offs = {}, parts = {},
		}
		local number = rng:NextNumber(26, 46)
		for _ = 1, if lite then 2 else 3 do
			local part = DivineFx.part(self.folder, {
				Name = "StormCloud", Material = Enum.Material.SmoothPlastic, Color = v3,
				Size = newVector3(
					number * rng:NextNumber(0.55, 1),
					rng:NextNumber(7, 13),
					number * rng:NextNumber(0.45, 0.8)
				),
				CFrame = CFrame.new(self.G - Vector3.new(0, 500, 0)),
			})
			table.insert(cloud.parts, part)
			table.insert(
				cloud.offs,
				CFrame.new(
					rng:NextNumber(-number * 0.4, number * 0.4),
					rng:NextNumber(-3, 4),
					rng:NextNumber(-number * 0.25, number * 0.25)
				)
			)
			table.insert(self.cparts, part)
		end
		table.insert(self.clouds, cloud)
	end
	self.spin, self.tick, self.cloudCol, self.cloudsAway = 0, 0, v3, true
	if self.cel then self:_buildDust() end
end

function DivineStorm:_buildDust()
	local success, StrikeFx = pcall(require, script.Parent:WaitForChild("StrikeFx"))
	local dustSoft = success and StrikeFx.Tex and StrikeFx.Tex.DustSoft or "rbxassetid://94678041714919"
	local lite = self.lite
	local function host(name, p, p2)
		return DivineFx.part(self.folder, {
			Name = name,
			Transparency = 1,
			Size = newVector3(p * 2, 0.4, p * 2),
			CFrame = CFrame.new(self.G + Vector3.yAxis * p2),
		})
	end
	local function em(parent, shapePartial, items)
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Texture = dustSoft
		particleEmitter.Shape = Enum.ParticleEmitterShape.Disc
		particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		particleEmitter.ShapePartial = shapePartial
		particleEmitter.EmissionDirection = Enum.NormalId.Top
		particleEmitter.LockedToPart = true
		particleEmitter.Rate = 0
		particleEmitter.Rotation = NumberRange.new(0, 360)
		particleEmitter.RotSpeed = NumberRange.new(-5, 5)
		for k, item in pairs(items) do
			particleEmitter[k] = item
		end
		particleEmitter.Parent = parent
		return particleEmitter
	end

	local h = DivineFx.part(self.folder, {
		Name = "CelestialCeiling",
		Transparency = 1,
		Size = Vector3.new(380, 0.4, 380),
		CFrame = CFrame.new(self.G + Vector3.new(0, 64, 0)),
	})
	local h2 = DivineFx.part(self.folder, {
		Name = "CelestialCeilingLit",
		Transparency = 1,
		Size = Vector3.new(190, 0.4, 190),
		CFrame = CFrame.new(self.G + Vector3.new(0, 74, 0)),
	})
	local h3 = DivineFx.part(self.folder, {
		Name = "CelestialSea",
		Transparency = 1,
		Size = Vector3.new(200, 0.4, 200),
		CFrame = CFrame.new(self.G + Vector3.new(0, 1.5, 0)),
	})

	self.dustC = {
		ceil = {
			h = h,
			y = 64,
			sp = 1,
			rate = if lite then 4 else 9,
			e = em(h, 0.38, {
				Color = ColorSequence.new(v3, fromRGB(96, 70, 156)), LightEmission = 0.12, LightInfluence = 0.55, Brightness = 1,
				Size = nseq({ 0, 46, 1, 80 }), Transparency = nseq({ 0, 1, 0.25, 0.4, 0.75, 0.5, 1, 1 }), Lifetime = NumberRange.new(7, 10), Speed = NumberRange.new(0.2, 1.5),
			}),
		},
		lit = {
			h = h2,
			y = 74,
			sp = -1.4,
			rate = if lite then 3 else 7,
			e = em(h2, 0.62, {
				Color = ColorSequence.new(fromRGB(255, 222, 170), fromRGB(196, 160, 255)), LightEmission = 0.55, LightInfluence = 0.25, Brightness = 1.3,
				Size = nseq({ 0, 26, 1, 44 }), Transparency = nseq({ 0, 1, 0.3, 0.5, 0.75, 0.6, 1, 1 }), Lifetime = NumberRange.new(5, 7), Speed = NumberRange.new(0.2, 1.2),
			}),
		},
		sea = {
			h = h3,
			y = 1.5,
			sp = 0.5,
			rate = if lite then 5 else 12,
			e = em(h3, 0.18, {
				Color = ColorSequence.new(fromRGB(236, 224, 255), fromRGB(255, 220, 160)), LightEmission = 0.3, LightInfluence = 0.45, Brightness = 1.2,
				Size = nseq({ 0, 14, 1, 30 }), Transparency = nseq({ 0, 1, 0.3, 0.5, 0.7, 0.6, 1, 1 }), Lifetime = NumberRange.new(5, 8), Speed = NumberRange.new(0.3, 1),
				Acceleration = Vector3.new(0, 0.3, 0),
			}),
		},
	}
	self.dustSpin = 0
end

function DivineStorm:_stepDust(t: number, p: number, p2: number, alpha: number)
	local dustC = self.dustC
	if not dustC then return end
	local c = self.c
	local smoothed = if self.skipped then 1 else smooth(seg(t, c.SkySwirl - 0.4, c.SkyOpenEnd - 0.4))
	local smoothed2 = if self.skipped then 1 else smooth(seg(t, c.Hatch + 0.2, c.Sovereign + 1))
	self.dustSpin += p * (p2 * 0.1 + 0.05)
	local sea = if self.skipped or t >= c.Hatch + 0.4 then 1 - 0.5 * (self.settle or 0) else 0
	local dict = { ceil = smoothed * (1 - 0.45 * smoothed2), lit = smoothed * (alpha * 0.5 + 0.5), sea = sea }
	for k, child in pairs(dustC) do
		child.h.CFrame = CFrame.new(self.G + Vector3.yAxis * child.y) * CFrame.Angles(0, self.dustSpin * child.sp, 0)
		local lastRate = math.floor(child.rate * dict[k] + 0.5)
		if lastRate ~= child.lastRate then
			if (child.lastRate or 0) == 0 and lastRate > 0 then
				child.e:Emit(math.floor(child.rate * 3))
			end
			child.lastRate = lastRate
			child.e.Rate = lastRate
		end
	end
	local dustCol = v3:Lerp(fromRGB(150, 120, 190), alpha * 0.35)
	if dustCol ~= self.dustCol then
		self.dustCol = dustCol
		dustC.ceil.e.Color = ColorSequence.new(dustCol, fromRGB(96, 70, 156):Lerp(fromRGB(200, 170, 140), alpha * 0.3))
	end
end

function DivineStorm:_buildSea()
	local rng, lite = self.rng, self.lite
	self.sea, self.sparts, self.scfs = {}, {}, {}
	local count = if lite then 24 else 46
	local v = if lite then 7 else 13

	for i = 1, count do
		local flag = i <= v
		local size
		if flag then
			size = newVector3(rng:NextNumber(10, 16), rng:NextNumber(4, 7), rng:NextNumber(9, 14))
		else
			size = newVector3(rng:NextNumber(26, 46), rng:NextNumber(8, 15), rng:NextNumber(20, 34))
		end
		local spart = DivineFx.part(self.folder, {
			Name = "HeavenCloud",
			Material = Enum.Material.SmoothPlastic,
			Color = color,
			Size = size,
			CFrame = CFrame.new(self.G - Vector3.new(0, 500, 0)),
		})

		local v15
		if flag then
			v15 = rng:NextNumber(0, 2 * math.pi)
		else
			v15 = (i - v) / (count - v) * (2 * math.pi) * 2 + rng:NextNumber(-0.15, 0.15)
		end
		table.insert(self.sea, {
			p = spart, a = v15, r = if flag then rng:NextNumber(17, 30)
				elseif (i - v) % 2 == 0 then rng:NextNumber(32, 62)
				else rng:NextNumber(60, 100),
			y = if flag then rng:NextNumber(0.4, 2.5) else rng:NextNumber(2, 7), ph = rng:NextNumber(0, 2 * math.pi), half = math.max(size.X, size.Z)
				* 0.5,
			yaw = rng:NextNumber(0, 2 * math.pi), delay = rng:NextNumber(0, 0.9), fade = 0,
		})
		table.insert(self.sparts, spart)
	end
	self.seaShown, self.seaCol = false, nil
end

function DivineStorm:_buildWeather()
	local rainHost = DivineFx.part(self.folder, {
		Name = "StormRain",
		Transparency = 1,
		Size = Vector3.new(120, 1, 120),
		CFrame = CFrame.new(self.G + Vector3.new(0, 40, 0)),
	})
	self.rainHost = rainHost
	self.rain = DivineFx.emitter(rainHost, {
		Texture = DivineFx.SMOKE, Color = ColorSequence.new(fromRGB(200, 212, 238)), LightEmission = 0.15, LightInfluence = 0.7,
		Size = nseq({ 0, 0.1, 1, 0.1 }), Transparency = nseq({ 0, 1, 0.1, 0.5, 0.85, 0.55, 1, 1 }), Lifetime = NumberRange.new(0.7, 0.95),
		Speed = NumberRange.new(80, 100), EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(3, 3),
		Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-2.8),
	})
	local windHost = DivineFx.part(self.folder, {
		Name = "StormWind",
		Transparency = 1,
		Size = Vector3.new(80, 36, 6),
		CFrame = CFrame.new(self.G + Vector3.new(0, 15, 0)),
	})
	self.windHost = windHost
	self.wind = DivineFx.emitter(windHost, {
		Texture = DivineFx.SMOKE, Color = ColorSequence.new(fromRGB(214, 220, 240)), LightEmission = 0.1, LightInfluence = 0.75,
		Size = nseq({ 0, 0.35, 1, 0.7 }), Transparency = nseq({ 0, 1, 0.25, 0.8, 0.7, 0.84, 1, 1 }), Lifetime = NumberRange.new(0.9, 1.4),
		Speed = NumberRange.new(48, 72), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(7, 7),
		Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-2.4),
	})
	self.rainRate, self.windRate, self.frozen = -1, -1, false
end

function DivineStorm:_buildBolts()
	self.boltHost = DivineFx.part(self.folder, {
		Name = "StormBolts",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(self.G),
	})
	self.strikes = {}
	for _ = 1, if self.lite then 2 else 4 do
		local strike = {
			main = DivineFx.bolt(self.boltHost, 12, 0.75, 3.6, white, v5),
			br = {},
			untilT = -1,
			col = "b",
		}
		for i = 1, if self.lite then 1 else 3 do
			strike.br[i] = DivineFx.bolt(self.boltHost, 6, 0.38, 1.7, white, v5)
		end
		table.insert(self.strikes, strike)
	end
	local flashHost = DivineFx.part(self.folder, {
		Name = "StormFlash",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(self.G + Vector3.new(0, 30, 0)),
	})
	local pointLight = Instance.new("PointLight")
	local color = v4
	pointLight.Range = 60
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Color = color
	pointLight.Parent = flashHost
	self.flashHost = flashHost
	self.flashLight = pointLight
end

function DivineStorm:_buildSeal(r: number, count: number, count2: number)
	if self.cel then return self:_buildDustSeal(r) end
	local v = { parts = {}, offs = {}, base = {}, R = r, alpha = -1, glow = -1, cfs = {} }
	local function add(size: Vector3, off, color: Color3, material)
		local part = DivineFx.part(self.folder, {
			Name = "DivineSeal", Material = material or Enum.Material.Neon, Color = color, Size = size, Transparency = 1,
			CFrame = CFrame.new(self.G - Vector3.new(0, 500, 0)),
		})
		if material == Enum.Material.SmoothPlastic then part.TopSurface = Enum.SurfaceType.Studs end
		table.insert(v.parts, part)
		table.insert(v.offs, off)
		table.insert(v.base, color)
	end
	local y = math.max(0.5, r * 0.035)
	for i = 1, count do
		add(newVector3(r * (2 * math.pi) / count * 0.6, y, y * 1.8), {
			a = i / count * (2 * math.pi),
			r = 1,
			y = 0,
			ring = 1,
		}, color2)
	end
	for i = 1, count2 do
		add(newVector3(r * 0.7 * (2 * math.pi) / count2 * 0.5, y * 0.8, y * 1.4), {
			a = i / count2 * (2 * math.pi),
			r = 0.7,
			y = 0.06,
			ring = 2,
		}, if i % 2 == 0 then color3 else color2)
	end
	for i = 1, if self.lite then 4 else 8 do
		local v15 = (i + 0.5) / (self.lite and 4 or 8) * (2 * math.pi)
		add(
			newVector3(r * 0.075, 0.5, r * 0.075),
			{ a = v15, r = 0.86, y = 0.12, ring = 3 },
			fromRGB(255, 246, 226),
			Enum.Material.SmoothPlastic
		)
		add(newVector3(r * 0.035, 0.3, r * 0.13), { a = v15 + 0.06, r = 0.86, y = 0.12, ring = 3 }, color2)
	end
	local v15 = r * 0.6
	for i = 0, 1 do
		for j = 0, 2 do
			local angle = i * math.pi / 3 + j * (2 * math.pi) / 3
			local vector3 = newVector3(math.cos(angle) * v15, 0, math.sin(angle) * v15)
			local target = newVector3(math.cos(angle + math.rad(120)) * v15, 0, math.sin(angle + math.rad(120)) * v15)
			add(newVector3(y * 0.8, y * 0.5, (target - vector3).Magnitude), {
				cf = CFrame.lookAt((vector3 + target) / 2, target),
				ring = 4,
			}, color3)
		end
	end
	return v
end

function DivineStorm:_buildRocks()
	local rng = self.rng
	local groundCol = self.scene.groundCol or fromRGB(150, 132, 110)
	self.rocks = {}
	for _ = 1, if self.lite then 8 else 14 do
		local x = rng:NextNumber(0.7, 2.2)
		local part = DivineFx.part(self.folder, {
			Name = "LevitateRock", Material = Enum.Material.Slate, Color = groundCol:Lerp(Color3.new(), rng:NextNumber(0.1, 0.4)),
			Size = newVector3(x, x * rng:NextNumber(0.6, 1), x * rng:NextNumber(0.7, 1.2)), Transparency = 1, CFrame = CFrame.new(self.G - Vector3.new(0, 500, 0)),
		})
		local angle = rng:NextNumber(0, 2 * math.pi)
		local number = rng:NextNumber(10.5, 21)
		local vector = self.G + newVector3(math.cos(angle) * number, 0, math.sin(angle) * number)
		local gy = self.gy
		pcall(function() gy = self.scene:_groundY(vector) end)
		table.insert(self.rocks, {
			p = part, base = newVector3(vector.X, gy + x * 0.3, vector.Z), h = rng:NextNumber(1.2, 4.2), ph = rng:NextNumber(0, 2 * math.pi),
			spin = newVector3(rng:NextNumber(-0.6, 0.6), rng:NextNumber(-0.8, 0.8), rng:NextNumber(-0.6, 0.6)),
			kick = 0,
			vis = false,
		})
	end
end

function DivineStorm:_buildBeads()
	self.beads = {}
	local count = if self.lite then 3 else 6
	for i = 1, count do
		local flag = i % 2 == 1
		local part = DivineFx.part(self.folder, {
			Name = "BodyEnergy", Material = Enum.Material.Neon, Color = if flag then color3 else result2, Size = Vector3.new(0.6, 0.6, 0.6), Transparency = 1,
			CFrame = CFrame.new(self.G - Vector3.new(0, 500, 0)),
		})
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(0, 0.3, 0)
		attachment.Parent = part
		local attachment2 = Instance.new("Attachment")
		attachment2.Position = Vector3.new(0, -0.3, 0)
		attachment2.Parent = part
		local trail = Instance.new("Trail")
		trail.Attachment0 = attachment
		trail.Attachment1 = attachment2
		trail.FaceCamera, trail.Lifetime, trail.LightEmission, trail.LightInfluence = true, 0.4, 1, 0
		trail.Color = ColorSequence.new(
			if flag then color3 else fromRGB(200, 255, 250),
			if flag then color2 else result2
		)
		trail.Transparency = nseq({ 0, 0.05, 1, 1 })
		trail.WidthScale = nseq({ 0, 1, 1, 0 })
		trail.Enabled = false
		trail.Parent = part
		table.insert(self.beads, {
			p = part,
			tr = trail,
			ph = (i - 1) / count,
			th = (i - 1) * 2.1,
			on = false,
			last = 0,
		})
	end
	self.beadTravel = 0
end

function DivineStorm:_buildRelease()
	local boltHost = self.boltHost
	local attachment = Instance.new("Attachment")
	attachment.Parent = boltHost
	local attachment2 = Instance.new("Attachment")
	attachment2.Parent = boltHost
	local function beam(width0: number, color: Color3, zOffset: number)
		local beam2 = Instance.new("Beam")
		beam2.Attachment0, beam2.Attachment1 = attachment, attachment2
		beam2.FaceCamera, beam2.LightEmission, beam2.LightInfluence, beam2.Segments = true, 1, 0, 12
		local width1 = width0 * 1.6
		beam2.Width0 = width0
		beam2.Width1 = width1
		beam2.ZOffset = zOffset
		beam2.Color = ColorSequence.new(color)
		beam2.Enabled = false
		beam2.Parent = boltHost
		return beam2
	end
	self.relA0 = attachment
	self.relA1 = attachment2
	self.relCore, self.relGlow = beam(0.5, white, 0.1), beam(2.4, color2, 0)
	self.relOn = false
end

function DivineStorm:_boneTrails()
	self.boneTrails, self.trailRec = {}, {}
	local creature = self.scene.creature
	local cre = self.scene.cre
	if not creature or not creature.model or not cre or type(cre.Trails) ~= "table" then return end
	local bonesByName = {}
	for _, bone in ipairs(creature.model:GetDescendants()) do
		if bone:IsA("Bone") and not bonesByName[bone.Name] then bonesByName[bone.Name] = bone end
	end
	for _, trail in ipairs(cre.Trails) do
		local divineTrailA, divineTrailB = bonesByName[trail[1]], bonesByName[trail[2]]
		if trail.bone and bonesByName[trail.bone] then
			local y = (trail.w or 1.2) / 2
			divineTrailA = Instance.new("Attachment")
			divineTrailA.Name = "DivineTrailA"
			divineTrailA.Position = newVector3(0, y, 0)
			divineTrailA.Parent = bonesByName[trail.bone]
			divineTrailB = Instance.new("Attachment")
			divineTrailB.Name = "DivineTrailB"
			divineTrailB.Position = newVector3(0, -y, 0)
			divineTrailB.Parent = bonesByName[trail.bone]
		end
		if not divineTrailA or not divineTrailB then
			continue
		end
		local trail2 = Instance.new("Trail")
		trail2.Attachment0 = divineTrailA
		trail2.Attachment1 = divineTrailB
		trail2.FaceCamera, trail2.Lifetime, trail2.LightEmission, trail2.LightInfluence = false, trail.life or 0.8, 1, 0
		trail2.Color = ColorSequence.new(trail.c0 or color3, trail.c1 or color2)
		trail2.Transparency = nseq({ 0, 0.3, 0.5, 0.6, 1, 1 })
		trail2.WidthScale = nseq({ 0, 1, 1, 0.15 })
		trail2.MinLength = 0.05
		trail2.Enabled = false
		trail2.Parent = creature.model
		table.insert(self.boneTrails, trail2)
		table.insert(self.trailRec, { tr = trail2, from = trail.from, to = trail.to, on = false })
	end

	self.trailsOn = false
end

function DivineStorm:Strike(t0: number, p0: Vector3, p1: Vector3, flag: boolean?, dur: number?, value: number?)
	local foundStrike
	for _, strike in ipairs(self.strikes) do
		if strike.untilT <= t0 then
			foundStrike = strike
			break
		end
	end

	local v = foundStrike or self.strikes[1]
	local col = flag and "g" or "b"
	if v.col ~= col then
		v.col = col
		local v15 = if flag then color2 else v5
		recolor(v.main, white, v15)
		for _, data in ipairs(v.br) do
			recolor(data, white, v15)
		end
	end
	local rng = self.rng
	v.p0 = p0
	v.p1 = p1
	v.t0 = t0
	v.dur = dur or 0.34
	v.untilT, v.nextJag = t0 + v.dur, 0
	v.fork = {}
	local vector = p1 - p0
	local cross = vector:Cross(Vector3.yAxis)
	local unit = if cross.Magnitude > 0.1 then cross.Unit else Vector3.xAxis
	for i = 1, #v.br do
		local product = unit * (rng:NextNumber() < 0.5 and -1 or 1)
		v.fork[i] = {
			f = rng:NextNumber(0.22, 0.68),
			v = (vector.Unit * 0.55 + product * rng:NextNumber(0.5, 0.95)).Unit
				* vector.Magnitude
				* rng:NextNumber(0.16, 0.3),
		}
	end
	local v15 = value or 1
	if v15 >= self.flashK * 0.7 then self.flashGold = flag == true end
	self.flashK = math.max(self.flashK, v15)
	self.flashHost.CFrame = CFrame.new(p1:Lerp(p0, 0.3))
	self.flashLight.Color = if flag then color3 else v4
end

function DivineStorm:_cloudPoint(maxDistance: number?)
	local rng = self.rng
	for _ = 1, 6 do
		local cloud = self.clouds[rng:NextInteger(1, #self.clouds)]
		if cloud.pos and (not maxDistance or (cloud.pos - self.G).Magnitude > maxDistance) then
			return cloud.pos
		end
	end
	local angle = rng:NextNumber(0, 2 * math.pi)
	return self.G + newVector3(math.cos(angle) * 120, 60, math.sin(angle) * 120)
end

function DivineStorm:FarStrike(t0: number, value: number?)
	local p0 = self:_cloudPoint(70)
	local vector3 = newVector3(p0.X - self.G.X, 0, p0.Z - self.G.Z)
	local unit = if vector3.Magnitude > 1 then vector3.Unit else Vector3.xAxis
	local p1 = newVector3(p0.X, self.gy, p0.Z) + unit * self.rng:NextNumber(5, 25)
	self:Strike(t0, p0, p1, false, 0.36, value or 0.8)
end

function DivineStorm:CloudFlash(value: number?)
	self.flashGold = false
	self.flashK = math.max(self.flashK, value or 0.35)
end

function DivineStorm:HeavenBolt(t0: number)
	local sky = self.scene.sky
	local p0 = if sky then sky:RimPoint(self.rng:NextNumber(0, 2 * math.pi), 1.05) else self.G + Vector3.new(0, 100, 0)
	local fwd = self.ctx.fwd
	local p1 = newVector3(self.G.X, self.gy, self.G.Z)
		+ fwd * self.rng:NextNumber(55, 75)
		+ self.ctx.right * self.rng:NextNumber(-30, 30)
	self:Strike(t0, p0, p1, true, 0.5, 1)
end

function DivineStorm:EggStrike(t0: number, vector3: Vector3)
	local cloudPoint = self:_cloudPoint(60)
	local difference = cloudPoint - vector3
	self:Strike(t0, vector3 + difference.Unit * 6, vector3 + difference * 0.55, true, 0.3, 0.55)
end

function DivineStorm:Impact(cloudShockT: number)
	self.frameT = if self.scene.ownFrames then nil else cloudShockT
	self.shockK = 1
	self.cloudShockT = cloudShockT
	self.flashGold = false
	self.flashK = 0
end

function DivineStorm:Beat(p: number, _: number)
	self.pulseK = math.max(self.pulseK, p * 0.08 + 0.45)
	self.sealPulse = 1
	for _, rock in ipairs(self.rocks) do
		rock.kick += p * 0.12 + 0.6
	end
end

function DivineStorm:Silence(_: number)
	self.frozen = true
	self.rain.TimeScale, self.wind.TimeScale = 0, 0
	self.rain.Rate, self.wind.Rate = 0, 0
	self.rainRate, self.windRate = 0, 0
end

function DivineStorm:Hatch(_: number)
	self.frozen = false
	self.rain.TimeScale, self.wind.TimeScale = 1, 1
	self.rain:Clear()
	self.wind:Clear()
	self.flashGold, self.flashK = true, math.max(self.flashK, 0.85)
	local debris = self.scene.debris
	for _, rock in ipairs(self.rocks) do
		if rock.vis and debris then
			local v = rock.p.Position - self.G
			v = newVector3(v.X, 0, v.Z)
			local unit = if v.Magnitude > 0.1 then v.Unit else Vector3.xAxis
			debris:add(rock.p, unit * self.rng:NextNumber(26, 46) + Vector3.yAxis * self.rng:NextNumber(8, 20), 2.2)
		else
			rock.p:Destroy()
		end
	end
	self.rocks = {}
end

function DivineStorm:Raise(raiseT: number)
	self.raiseT = raiseT
end

function DivineStorm:Release(releaseT: number, vector: Vector3)
	self.releaseT = releaseT
	self.flashGold, self.flashK = true, math.max(self.flashK, 0.7)
	local sky = self.scene.sky
	for i = 1, if self.lite then 1 else 2 do
		local p1
		if sky then
			p1 = sky:RimPoint(self.rng:NextNumber(0, 2 * math.pi), 0.7)
		else
			p1 = vector + Vector3.new(0, 80, 0)
		end
		self:Strike(releaseT + (i - 1) * 0.06, vector + Vector3.new(0, 1.5, 0), p1, true, 0.55, 0.5)
	end
end

function DivineStorm:Skip()
	self.skipped = true
	self.frozen = false
	self.rain.TimeScale, self.wind.TimeScale = 1, 1
	self.rain.Rate, self.wind.Rate = 0, 0
	self.rain:Clear()
	self.wind:Clear()
	self.rainRate, self.windRate = 0, 0
	for _, strike in ipairs(self.strikes) do
		strike.untilT = -1
		strike.main:hide()
		for _, v in ipairs(strike.br) do
			v:hide()
		end
	end
	for _, rock in ipairs(self.rocks) do
		rock.p:Destroy()
	end
	self.rocks = {}
	self.frameT, self.flashK, self.pulseK, self.shockK = nil, 0, 0, 0
	self.raiseT, self.releaseT = nil, nil
	self:_seal(self.bigSeal, nil, 1, 0, 0, 0)
	self:_seal(self.groundSeal, nil, 1, 0, 0, 0)
end

function DivineStorm:Step(t: number, dt: number)
	local c = self.c
	local beats = c.Beats
	self.t = t
	local result = env(t, { c.SkySwirl - 0.3, 0, c.SkyOpen + 0.6, 1, c.Hatch, 1, c.Hatch + 1.6, 0 })
	local result3 = env(t, {
		c.Impact,
		0,
		c.Impact + 0.8,
		1,
		beats[1],
		1,
		c.Silence,
		0.85,
		c.Hatch,
		0.85,
		c.Hatch + 1.2,
		0,
	})
	local result4 = env(t, { c.Hatch, 0, c.Hatch + 1.5, 0.6, c.Sovereign + 0.5, 1 })
	if self.skipped then
		result = 0
		result3 = 0
		result4 = 1
	end
	self.settle = if self.skipped then 1 else env(t, { c.Chosen, 0, c.HeroStart + 1, 1 })
	self.flashK *= math.exp(-dt * 9)
	self.pulseK *= math.exp(-dt * 5)
	self.shockK *= math.exp(-dt * 1.4)
	self:_grade(t, result, result3, result4)
	self:_atmos(result, result3, result4)
	self:_stepClouds(t, dt, result, result4)
	self:_stepSea(t)
	self:_stepWeather(t, result, result3)
	self:_stepStrikes(t)
	self:_stepSeals(t, dt)
	self:_stepRocks(t, dt)
	self:_stepBeads(t, dt)
	self:_stepRelease(t)
	local trailsOn = t >= c.Hatch + 0.6 and not self.skipped
	local difference = t - c.Hatch
	for _, v in ipairs(self.trailRec or {}) do
		local on = trailsOn and (v.from == nil or difference >= v.from) and (v.to == nil or difference < v.to)
		if on ~= v.on then
			v.on = on
			v.tr.Enabled = on
		end
	end
	self.trailsOn = trailsOn
end

local function setIf(cc, key: string, value, ccLast, p: number)
	local entry = ccLast[key]
	if entry == nil or (if type(value) == "number" then math.abs(value - entry) > p else value ~= entry) then
		cc[key] = value
		ccLast[key] = value
	end
end

function DivineStorm:_grade(t: number, p: number, p2: number, p3: number)
	local c = self.c
	local alpha = math.max(p, p2)
	local result = env(t, { c.Silence - 0.02, 0, c.Silence, 1, c.Hatch - 0.01, 1, c.Hatch, 0 })

	local v15
	if self.cel then
		v15 = alpha * -0.04 - p2 * 0.03 + p3 * 0.05 - result * 0.13
	else
		v15 = alpha * -0.14 - p2 * 0.06 + p3 * 0.05 - result * 0.13
	end
	local v16 = alpha * 0.17 + p3 * 0.09 + result * 0.06
	local v17
	if self.cel then
		v17 = alpha * -0.1 - p2 * 0.06 + p3 * 0.08 - result * 0.2
	else
		v17 = alpha * -0.42 - p2 * 0.14 + p3 * 0.14 - result * 0.2
	end
	local v18 = white:Lerp(v, alpha):Lerp(v2, p3 * 0.3)

	local settle = self.settle or 0
	if settle > 0 then
		v15 -= 0.07 * settle
		v16 += 0.12 * settle
		v17 -= 0.04 * settle
		v18 = v18:Lerp(white, 0.6 * settle)
	end
	local flashK = self.flashK
	if flashK > 0.005 then
		v15 += 0.2 * flashK
		v17 -= 0.25 * flashK
		v18 = v18:Lerp(if self.flashGold then color3 else v4, 0.5 * flashK)
	end
	local pulseK = self.pulseK
	if pulseK > 0.005 then
		v15 += 0.12 * pulseK
		v18 = v18:Lerp(color2, 0.32 * pulseK)
	end
	if self.frameT then
		local difference = t - self.frameT
		if difference < 0.06 then
			v15 = if self.reduced then 0.12 else 0.42
			v16 = 0.9
			v17 = -1
			v18 = white
		elseif difference < 0.12 then
			v15 = if self.reduced then -0.15 else -0.4
			v16 = 0.75
			v17 = -1
			v18 = white
		elseif difference < 0.6 then
			local smoothed = smooth((difference - 0.12) / 0.48)
			v15 = lerp(-0.34, v15, smoothed)
			v16 = lerp(0.6, v16, smoothed)
			v17 = lerp(-0.9, v17, smoothed)
		else
			self.frameT = nil
		end
	end
	local cc, ccLast = self.cc, self.ccLast
	setIf(cc, "Brightness", v15, ccLast, 0.003)
	setIf(cc, "Contrast", v16, ccLast, 0.003)
	setIf(cc, "Saturation", v17, ccLast, 0.003)
	setIf(cc, "TintColor", v18, ccLast, 0)
	local scaledFlashK = 9 * flashK
	if math.abs(scaledFlashK - (self.flashLB or -1)) > 0.05 then
		self.flashLB = scaledFlashK
		self.flashLight.Brightness = scaledFlashK
	end
end

function DivineStorm:_atmos(alpha: number, alpha2: number, alpha3: number)
	local atm = self.atm
	if not atm or not atm.inst.Parent then return end
	local inst, atmLast = atm.inst, self.atmLast
	if atmLast then
		if inst.Density ~= atmLast.d then atm.d = inst.Density end
		if inst.Haze ~= atmLast.h then atm.h = inst.Haze end
		if inst.Glare ~= atmLast.g then atm.g = inst.Glare end
		if inst.Color ~= atmLast.col then atm.col = inst.Color end
		if inst.Decay ~= atmLast.dec then atm.dec = inst.Decay end
	end
	local maxAlpha = math.max(alpha, alpha2)
	local value
	if self.cel then
		value = lerp(lerp(lerp(atm.d, 0.26, alpha), 0.34, alpha2), 0.24, alpha3) + 0.18 * self.shockK
	else
		value = lerp(lerp(lerp(atm.d, 0.42, alpha), 0.5, alpha2), 0.4, alpha3) + 0.22 * self.shockK
	end
	local value2
	if self.cel then
		value2 = lerp(lerp(lerp(atm.h, 1.6, alpha), 2.2, alpha2), 1.1, alpha3) + 1.2 * self.shockK
	else
		value2 = lerp(lerp(lerp(atm.h, 2.6, alpha), 3.1, alpha2), 1.6, alpha3) + 1.6 * self.shockK
	end
	local lerped = lerp(lerp(atm.g, 0, maxAlpha), 0.12, alpha3)
	local lerped2 = atm.col:Lerp(v6, alpha):Lerp(v8, alpha2):Lerp(v10, alpha3)
	local lerped3 = atm.dec:Lerp(v7, alpha):Lerp(v9, alpha2):Lerp(v11, alpha3)
	local alpha4 = (self.settle or 0) * alpha3
	if alpha4 > 0 then
		value = lerp(value, 0.3, alpha4)
		value2 = lerp(value2, 0.55, alpha4)
		lerped = lerp(lerped, 0, alpha4)
		lerped2 = lerped2:Lerp(v12, alpha4)
		lerped3 = lerped3:Lerp(v13, alpha4)
	end
	if self.flashK > 0.01 then
		local v = if self.flashGold then color3 else v4
		lerped2 = lerped2:Lerp(v, 0.5 * self.flashK)
		lerped3 = lerped3:Lerp(v, 0.3 * self.flashK)
	end
	if self.pulseK > 0.01 then
		lerped2 = lerped2:Lerp(color2, 0.35 * self.pulseK)
		lerped3 = lerped3:Lerp(color2, 0.25 * self.pulseK)
	end
	if self.shockK > 0.01 then lerped2 = lerped2:Lerp(fromRGB(120, 104, 84), 0.5 * self.shockK) end
	pcall(function()
		local density = math.clamp(value, 0, 1)
		local haze = math.clamp(value2, 0, 10)
		local glare = math.clamp(lerped, 0, 10)
		local color = lerped2
		local decay = lerped3
		inst.Density = density
		inst.Haze = haze
		inst.Glare = glare
		inst.Color = color
		inst.Decay = decay
	end)
	self.atmLast = { d = inst.Density, h = inst.Haze, g = inst.Glare, col = inst.Color, dec = inst.Decay }
end

function DivineStorm:_stepClouds(t: number, dt: number, p: number, alpha: number)
	if self.cel then return self:_stepDust(t, dt, p, alpha) end
	local c = self.c
	local smoothed = smooth(seg(t, c.SkySwirl - 0.4, c.SkyOpenEnd - 0.4))
	if self.skipped then smoothed = 1 end
	local smoothed2 = smooth(seg(t, c.Hatch + 0.2, c.Sovereign + 1))
	if self.skipped then smoothed2 = 1 end
	if smoothed <= 0.001 then
		if not self.cloudsAway then
			self.cloudsAway = true
			for i, _ in ipairs(self.cparts) do
				self.ccfs[i] = CFrame.new(self.G - Vector3.new(0, 500, 0))
			end
			Workspace:BulkMoveTo(self.cparts, self.ccfs, Enum.BulkMoveMode.FireCFrameChanged)
		end
		return
	end
	self.cloudsAway = false
	self.spin += dt * ((p * 0.06 + 0.04) * (1 - alpha * 0.6) + 0.01)

	local v = 0
	if self.cloudShockT then
		local difference = t - self.cloudShockT
		v = math.exp(-difference * 1.4) * 0.32 * math.cos(difference * 3.2)
		if difference > 4 then self.cloudShockT = nil end
	end

	local product = lerp(2.6, 1, smoothed) * lerp(1, 0.95, smoothed2) * (v + 1)
	local lerped = lerp(1, 0.7, smoothed2)
	local difference = -6 * (1 - smoothed) - 4 * smoothed2

	if smoothed2 > 0.01 and not self.cumulus then
		self.cumulus = true
		for _, cpart in ipairs(self.cparts) do
			cpart.Size = newVector3(cpart.Size.X * 1.15, cpart.Size.Y * 2.6, cpart.Size.Z * 1.2)
		end
	end
	self.tick += 1
	if self.tick % 2 == 0 or v ~= 0 then
		local i = 0
		local currentCamera = Workspace.CurrentCamera
		local vector = if currentCamera then currentCamera.CFrame.Position else self.G + Vector3.new(0, 1000, 0)
		local vector3 = newVector3(vector.X - self.G.X, 0, vector.Z - self.G.Z)
		local vector_2 = if vector3.Magnitude > 1 then vector3.Unit else -self.ctx.fwd
		for _, cloud in ipairs(self.clouds) do
			local angle = cloud.ang + self.spin * cloud.sp

			local v15 = -(math.cos(angle) * vector_2.X + math.sin(angle) * vector_2.Z)
			local product2 = smoothed2 * smooth((v15 - 0.15) / 0.55)
			cloud.pull = (cloud.pull or 0) + (product2 - (cloud.pull or 0)) * 0.1
			local max = math.max(cloud.r * product * (1 - 0.5 * cloud.pull), lerp(cloud.r * product, 44, cloud.pull))
			local pos = self.G + newVector3(math.cos(angle) * max, cloud.y * lerped + difference, math.sin(angle) * max)
			cloud.pos = pos
			local cframe = CFrame.new(pos) * CFrame.Angles(0, -angle - math.pi / 2, 0)
			for _, off in ipairs(cloud.offs) do
				i += 1
				self.ccfs[i] = cframe * off
			end

			local remaining = math.clamp(1 - ((pos - vector).Magnitude - 24) / 14, 0, 1)
			if math.abs(remaining - (cloud.fade or 0)) > 0.04 or remaining == 0 and (cloud.fade or 0) ~= 0 then
				cloud.fade = remaining
				for _, part in ipairs(cloud.parts) do
					part.LocalTransparencyModifier = remaining
				end
			end
		end
		Workspace:BulkMoveTo(self.cparts, self.ccfs, Enum.BulkMoveMode.FireCFrameChanged)
	end

	local settle = self.settle or 0
	local color4 = v3:Lerp(color:Lerp(result, 0.45 - 0.25 * settle):Lerp(v14, 0.35 * settle), alpha)
	if self.flashK > 0.02 then
		color4 = color4:Lerp(if self.flashGold then color3 else v4, 0.55 * self.flashK)
	end
	if self.pulseK > 0.02 then color4 = color4:Lerp(color2, 0.25 * self.pulseK) end
	local cloudCol = self.cloudCol
	if math.abs(color4.R - cloudCol.R) + math.abs(color4.G - cloudCol.G) + math.abs(color4.B - cloudCol.B) > 0.012 then
		self.cloudCol = color4
		for _, cpart in ipairs(self.cparts) do
			cpart.Color = color4
		end
	end
end

function DivineStorm:_stepSea(t: number)
	if self.cel then return end
	local c = self.c
	local skipped = self.skipped or t >= c.Hatch + 0.4
	if not skipped then
		if self.seaShown then
			self.seaShown = false
			for i in ipairs(self.sparts) do
				self.scfs[i] = CFrame.new(self.G - Vector3.new(0, 500, 0))
			end
			Workspace:BulkMoveTo(self.sparts, self.scfs, Enum.BulkMoveMode.FireCFrameChanged)
		end
		return
	end
	self.seaShown = true
	local currentCamera = Workspace.CurrentCamera
	local v = if currentCamera then currentCamera.CFrame.Position else self.G + Vector3.new(0, 1000, 0)
	for i, v15 in ipairs(self.sea) do
		local smoothed
		if self.skipped then
			smoothed = 1
		else
			smoothed = smooth(seg(t, c.Hatch + 0.4 + v15.delay, c.Sovereign + 0.8 + v15.delay))
		end
		local angle = v15.a + t * 0.012
		local position = newVector3(
			self.G.X + math.cos(angle) * v15.r,
			self.gy - 14 + (14 + v15.y) * smoothed + math.sin(t * 0.7 + v15.ph) * 0.35,
			self.G.Z + math.sin(angle) * v15.r
		)
		self.scfs[i] = CFrame.new(position) * CFrame.Angles(0, v15.yaw + t * 0.02, 0)

		local difference = (position - v).Magnitude - v15.half
		local remaining = math.clamp(1 - (difference - 3) / 9, 0, 1)
		if math.abs(remaining - v15.fade) > 0.04 or remaining == 0 and v15.fade ~= 0 then
			v15.fade = remaining
			v15.p.LocalTransparencyModifier = remaining
		end
	end
	Workspace:BulkMoveTo(self.sparts, self.scfs, Enum.BulkMoveMode.FireCFrameChanged)
	local settle = self.settle or 0
	local seaCol = color:Lerp(result, 0.35 - 0.2 * settle + 0.25 * self.flashK):Lerp(v14, 0.3 * settle)
	if seaCol ~= self.seaCol then
		self.seaCol = seaCol
		for _, spart in ipairs(self.sparts) do
			spart.Color = seaCol
		end
	end
end

function DivineStorm:_stepWeather(t: number, _: number, dt: number)
	local c = self.c
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	local cframe = currentCamera.CFrame
	if not self.frozen then
		local v
		if self.skipped then
			v = 0
		else
			v = env(t, { c.SkySwirl, 0, c.SkyOpen, 1, c.Impact, 1, c.Impact + 0.6, 0.55, c.Silence, 0.45, c.Hatch, 0 })
		end
		local rainRate = if self.cel then 0 else math.floor((self.lite and 140 or 380) * v + 0.5)
		if rainRate ~= self.rainRate then
			self.rainRate = rainRate
			self.rain.Rate = rainRate
		end
		if rainRate > 0 then
			self.rainHost.CFrame = CFrame.new(cframe.Position + cframe.LookVector * 22 + Vector3.new(0, 34, 0))
		end

		local v15
		if self.skipped then
			v15 = 0
		else
			v15 = math.max(
				env(t, { c.SkySwirl, 0, c.Distort, 0.6, c.EggAccel, 0.7, c.Impact - 0.3, 1, c.Impact, 0 }),
				dt * 0.35 * (1 - seg(t, c.Silence - 0.6, c.Silence))
			)
		end
		local windRate = math.floor((self.lite and 16 or 46) * v15 + 0.5)
		if windRate ~= self.windRate then
			self.windRate = windRate
			self.wind.Rate = windRate
		end
		if windRate > 0 then
			local position = cframe.Position + cframe.LookVector * 26
			local vector3 = newVector3(position.X - self.G.X, 0, position.Z - self.G.Z)
			local v16 = if vector3.Magnitude > 0.5 then vector3.Unit else self.ctx.right
			local cross = Vector3.yAxis:Cross(v16)
			local seg2 = seg(t, c.EggAccel, c.Impact)
			local direction = (cross * (1 - 0.5 * seg2) + v16 * 0.5 * seg2 - Vector3.yAxis * (0.12 + 0.45 * seg2)).Unit
			self.windHost.CFrame = CFrame.lookAt(position - direction * 30, position - direction * 31)
		end
	end
end

function DivineStorm:_stepStrikes(t: number)
	local rng = self.rng
	for _, strike in ipairs(self.strikes) do
		if strike.p0 and t >= strike.t0 and t < strike.untilT then
			if strike.nextJag <= t then
				strike.nextJag = t + 0.045
				local difference = t - strike.t0
				local remaining
				if difference < 0.05 then
					remaining = 1
				elseif difference < 0.09 then
					remaining = 0.3
				elseif difference < 0.15 then
					remaining = 1
				else
					remaining = math.max(0, 1 - (difference - 0.15) / math.max(strike.dur - 0.15, 0.05))
				end
				strike.main:set(strike.p0, strike.p1, rng, 0.09, remaining)
				for i, v in ipairs(strike.br) do
					local entry = strike.fork[i]
					local clamped = math.clamp(math.floor(entry.f * strike.main.segs + 0.5), 1, strike.main.segs - 1)
					local worldPosition = strike.main.atts[clamped].WorldPosition
					v:set(worldPosition, worldPosition + entry.v, rng, 0.16, remaining * 0.75)
				end
			end
		elseif strike.p0 then
			strike.p0 = nil
			strike.main:hide()
			for _, v in ipairs(strike.br) do
				v:hide()
			end
		end
	end
end

function DivineStorm:_buildDustSeal(r: number)
	local success, StrikeFx = pcall(require, script.Parent:WaitForChild("StrikeFx"))
	local tex = success and StrikeFx.Tex or {}
	local host = DivineFx.part(self.folder, {
		Name = "DivineDustSeal",
		Transparency = 1,
		Size = newVector3(r * 2, 0.2, r * 2),
		CFrame = CFrame.new(self.G - Vector3.new(0, 500, 0)),
	})
	local function em(p)
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Shape = Enum.ParticleEmitterShape.Disc
		particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		particleEmitter.ShapePartial = p.partial or 0.72
		particleEmitter.EmissionDirection = Enum.NormalId.Top
		particleEmitter.LockedToPart = true
		particleEmitter.Rate = 0
		particleEmitter.LightInfluence = 0
		particleEmitter.Rotation = NumberRange.new(0, 360)
		for k, v in pairs(p) do
			if k ~= "partial" then particleEmitter[k] = v end
		end
		particleEmitter.Parent = host
		return particleEmitter
	end
	local lite = self.lite
	local soft = em({
		Texture = tex.DustSoft or "rbxassetid://94678041714919", Color = ColorSequence.new(
			fromRGB(255, 236, 196),
			fromRGB(196, 170, 255)
		),
		LightEmission = 0.9, Brightness = 1.6,
		Size = nseq({ 0, r * 0.16, 0.5, r * 0.3, 1, r * 0.38 }), Transparency = nseq({
			0, 1, 0.25, 0.62, 0.7, 0.75, 1, 1,
		}),
		Lifetime = NumberRange.new(1.6, 2.6), Speed = NumberRange.new(0.2, 1.2), RotSpeed = NumberRange.new(-14, 14), partial = 0.7,
	})
	local fine = em({
		Texture = tex.DustSoft or "rbxassetid://94678041714919", Color = ColorSequence.new(
			fromRGB(255, 250, 236),
			fromRGB(255, 210, 130)
		),
		LightEmission = 1, Brightness = 2.4,
		Size = nseq({ 0, r * 0.05, 0.5, r * 0.1, 1, 0 }), Transparency = nseq({ 0, 1, 0.2, 0.35, 1, 1 }),
		Lifetime = NumberRange.new(0.9, 1.5), Speed = NumberRange.new(0.1, 0.6), RotSpeed = NumberRange.new(-30, 30), partial = 0.86,
	})
	local motes = em({
		Texture = tex.Glint or "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(
			fromRGB(255, 246, 220),
			fromRGB(150, 220, 255)
		),
		LightEmission = 1, Brightness = 3,
		Size = nseq({ 0, 0, 0.3, math.max(0.25, r * 0.025), 1, 0 }), Transparency = nseq({ 0, 0.1, 1, 1 }),
		Lifetime = NumberRange.new(0.8, 1.6), Speed = NumberRange.new(0.5, 2.5), SpreadAngle = Vector2.new(25, 25), partial = 0.5,
	})
	return {
		dust = true, host = host, soft = soft, fine = fine, motes = motes, R = r, alpha = -1, glow = -1, k = -1,
		rates = { if lite then 26 else 60, if lite then 30 else 80, if lite then 14 else 36 },
	}
end
function DivineStorm:_dustSeal(seal, cframe: CFrame?, p: number, ry: number, alpha: number, glow: number)
	if alpha <= 0.005 or not cframe then
		if seal.alpha ~= 0 then
			seal.alpha = 0
			seal.soft.Rate, seal.fine.Rate, seal.motes.Rate = 0, 0, 0
		end
		return
	end
	local product = seal.R * p
	seal.host.Size = newVector3(product * 2, 0.2, product * 2)
	seal.host.CFrame = cframe * CFrame.Angles(0, ry, 0)
	if math.abs(p - seal.k) > 0.04 then
		seal.k = p

		seal.soft.Size = nseq({ 0, product * 0.16, 0.5, product * 0.3, 1, product * 0.38 })
		seal.fine.Size = nseq({ 0, product * 0.05, 0.5, product * 0.1, 1, 0 })
	end
	if math.abs(alpha - seal.alpha) > 0.02 then
		seal.alpha = alpha
		seal.soft.Rate = seal.rates[1] * alpha
		seal.fine.Rate = seal.rates[2] * alpha
		seal.motes.Rate = seal.rates[3] * alpha
	end
	if math.abs(glow - seal.glow) > 0.04 then
		seal.glow = glow
		seal.fine.Brightness = glow * 3 + 2.4
		seal.soft.Brightness = glow * 1.6 + 1.6
	end
end

function DivineStorm:_seal(seal, cframe: CFrame?, p: number, ry: number, alpha: number, glow: number, flag: boolean?)
	if seal.dust then return self:_dustSeal(seal, cframe, p, ry, alpha, glow) end
	if alpha <= 0.005 or not cframe then
		if seal.alpha ~= 0 then
			seal.alpha = 0
			for _, part in ipairs(seal.parts) do
				part.Transparency = 1
			end
		end
		return
	end
	if (flag == true) ~= (seal.noBars == true) then
		seal.noBars = flag == true
		seal.alpha = -1
	end
	local product = seal.R * p
	local list = { ry, ry * -1.6, ry * 0.6, ry * -0.4 }
	for i, off in ipairs(seal.offs) do
		local ry2 = list[off.ring]
		if off.cf then
			seal.cfs[i] = cframe * CFrame.Angles(0, ry2, 0) * (CFrame.new(off.cf.Position * p) * off.cf.Rotation)
		else
			local angle = off.a + ry2
			seal.cfs[i] = cframe
				* CFrame.new(math.cos(angle) * off.r * product, off.y, math.sin(angle) * off.r * product)
				* CFrame.Angles(0, -angle - math.pi / 2, 0)
		end
	end
	Workspace:BulkMoveTo(seal.parts, seal.cfs, Enum.BulkMoveMode.FireCFrameChanged)
	if math.abs(alpha - seal.alpha) > 0.02 then
		seal.alpha = alpha
		local remaining = 1 - alpha * 0.92
		for i, part in ipairs(seal.parts) do
			part.Transparency = if seal.noBars and seal.offs[i].ring == 4 then 1 else remaining
		end
	end
	if math.abs(glow - seal.glow) > 0.04 then
		seal.glow = glow
		for i, part in ipairs(seal.parts) do
			part.Color = seal.base[i]:Lerp(white, glow * 0.6)
		end
	end
end

function DivineStorm:_stepSeals(t: number, dt: number)
	local c = self.c
	if self.skipped then return end
	local beats = c.Beats

	local alpha = env(t, { c.SkyOpen - 0.1, 0, c.SkyOpen + 0.9, 1, c.EggAccel, 1, c.Impact - 0.4, 0.6, c.Impact, 0 })

	local smoothed = 0
	if self.raiseT then
		local difference = t - self.raiseT
		smoothed = smooth(difference / 0.3)
		if self.releaseT then smoothed *= 1 - smooth((t - self.releaseT - 0.2) / 1) end
	end
	if smoothed > 0.005 then
		local spearTip = self.scene.spearTip
			or self.scene.creature and self.scene.creature:SeatCF().Position + Vector3.new(0, 8, 0)
			or self.G
		local currentCamera = Workspace.CurrentCamera
		local vector = if currentCamera then currentCamera.CFrame.Position - spearTip else -self.ctx.fwd

		local v = if self.releaseT then 0.12 else 0.4
		local unit = (Vector3.yAxis + newVector3(vector.X, 0, vector.Z).Unit * v).Unit
		local cross = unit:Cross(Vector3.zAxis)
		local unit2 = if cross.Magnitude > 0.1 then cross.Unit else Vector3.xAxis
		local cframe = CFrame.fromMatrix(spearTip + Vector3.yAxis * (self.releaseT and 5 or 3.5), unit2, unit)
		local v15 = 0.28 + 0.08 * smooth((t - self.raiseT) / 0.45)
		if self.releaseT then v15 += (1 - math.exp(-(t - self.releaseT) * 3.2)) * 1.25 end
		self.sealRot += dt * (self.releaseT and 1.2 or 3.4)
		self:_seal(
			self.bigSeal,
			cframe,
			v15,
			self.sealRot,
			smoothed * 0.8,
			if self.releaseT then math.exp(-(t - self.releaseT) * 3) else 0.25,
			self.releaseT ~= nil
		)
	elseif alpha > 0.005 then
		self.sealRot += dt * 0.35
		local v = 1 + 0.25 * smooth(seg(t, c.EggReveal, c.EggAccel))
		self:_seal(
			self.bigSeal,
			CFrame.new(self.G + Vector3.yAxis * (c.SkyHeight - 14)),
			v,
			self.sealRot,
			alpha,
			0.35 * self.flashK
		)
	else
		self:_seal(self.bigSeal, nil, 1, 0, 0, 0)
	end

	local result = env(t, { beats[1] - 0.3, 0, beats[1] + 0.4, 1, c.Hatch, 1, c.Hatch + 0.35, 0 })
	if result > 0.005 then
		if not self.frozen then
			self.gsealRot += dt * (0.25 + 1.3 * smooth(seg(t, beats[1], c.Silence)))
		end
		self.sealPulse *= math.exp(-dt * 6)
		local sum = 1 + 0.06 * self.sealPulse + 2.2 * smooth(seg(t, c.Hatch, c.Hatch + 0.35))
		self:_seal(
			self.groundSeal,
			CFrame.new(newVector3(self.G.X, self.gy + 0.12, self.G.Z)),
			sum,
			self.gsealRot,
			result * (0.55 + 0.45 * self.sealPulse),
			self.sealPulse
		)
	else
		self:_seal(self.groundSeal, nil, 1, 0, 0, 0)
	end
end

function DivineStorm:_stepRocks(t: number, dt: number)
	local c = self.c
	if #self.rocks == 0 or t < c.Peek then return end
	if self.frozen then return end
	local beats = c.Beats
	local product = smooth(seg(t, beats[1] - 0.2, beats[1] + 1.2)) * (0.6 + 0.4 * smooth(seg(t, beats[3], c.Silence)))
	for _, rock in ipairs(self.rocks) do
		if not rock.vis then
			rock.vis = true
			rock.p.Transparency = 0
		end
		rock.kick *= math.exp(-dt * 4)
		local sum = rock.h * product + rock.kick + 0.18 * product * math.sin(t * 1.9 + rock.ph)
		rock.p.CFrame = CFrame.new(rock.base + Vector3.yAxis * sum)
			* CFrame.Angles(rock.spin.X * t * product, rock.spin.Y * t * product, rock.spin.Z * t * product)
	end
end

function DivineStorm:_stepBeads(t: number, dt: number)
	local c = self.c
	local creature = self.scene.creature
	local flag = creature ~= nil and t >= c.Sovereign - 0.4 and not (self.scene.cre and self.scene.cre.Beads == false)
	if not flag then return end
	local length = creature:Length()
	local girth = creature:Girth()
	local v = if t >= c.Drop and t < c.Drop + 1.2 then 1.3 else 0.24
	self.beadTravel += dt * v
	for _, bead in ipairs(self.beads) do
		local last = (bead.ph + self.beadTravel) % 1
		local flag2 = last < bead.last
		bead.last = last
		local product = length * (0.97 - 0.92 * last)
		local success, result = pcall(creature.PathFrame, creature, product)
		if not success or not result then
			continue
		end
		local cframe = result * CFrame.Angles(0, 0, bead.th + t * 2.6) * CFrame.new(0, girth * 0.62, 0)
		if not bead.on then
			bead.on = true
			bead.p.Transparency = 0
		end
		if flag2 then bead.tr.Enabled = false end
		bead.p.CFrame = cframe
		if flag2 then bead.tr:Clear() end
		bead.tr.Enabled = true
	end
end

function DivineStorm:_stepRelease(t: number)
	if self.raiseT == nil or self.skipped then
		if self.relOn then
			self.relOn = false
			self.relCore.Enabled, self.relGlow.Enabled = false, false
		end
		return
	end
	local spearTip = self.scene.spearTip
	if not spearTip then return end
	local difference = t - self.raiseT
	local smoothed = smooth(difference / 0.35)
	local width0 = 0.35 + 0.5 * smooth(difference / 0.45)
	if self.releaseT then
		local difference2 = t - self.releaseT
		width0 += math.exp(-difference2 * 3.5) * 5
		smoothed *= math.exp(-difference2 * 0.9) * 0.6 + 0.4
	end
	self.relA0.WorldPosition = spearTip + Vector3.new(0, 0.6, 0)
	self.relA1.WorldPosition = newVector3(spearTip.X, self.G.Y + self.c.SkyHeight, spearTip.Z)
	self.relCore.Width0, self.relCore.Width1 = width0 * 0.3, width0 * 0.5
	local relGlow, relGlow2, width1 = self.relGlow, self.relGlow, width0 * 1.8
	relGlow.Width0 = width0
	relGlow2.Width1 = width1
	self.relCore.Transparency = nseq({ 0, 1 - smoothed, 0.7, 1 - smoothed * 0.6, 1, 1 })
	self.relGlow.Transparency = nseq({ 0, 1 - smoothed * 0.45, 0.7, 1 - smoothed * 0.25, 1, 1 })
	if not self.relOn then
		self.relOn = true
		self.relCore.Enabled, self.relGlow.Enabled = true, true
	end
end

function DivineStorm:Destroy()
	if self.dead then return end
	self.dead = true
	local atm, atmLast = self.atm, self.atmLast
	if atm and atmLast and atm.inst.Parent then
		pcall(function()
			local inst = atm.inst
			if inst.Density == atmLast.d then inst.Density = atm.d end
			if inst.Haze == atmLast.h then inst.Haze = atm.h end
			if inst.Glare == atmLast.g then inst.Glare = atm.g end
			if inst.Color == atmLast.col then inst.Color = atm.col end
			if inst.Decay == atmLast.dec then inst.Decay = atm.dec end
		end)
	end
	for _, boneTrail in ipairs(self.boneTrails or {}) do
		boneTrail:Destroy()
	end
	if self.cc then self.cc:Destroy() end
	if self.folder then self.folder:Destroy() end
end

return DivineStorm