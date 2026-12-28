local Common = require(script.Parent:WaitForChild("Common"))
local AvatarActor = require(script.Parent:WaitForChild("AvatarActor"))
local CineReveal = require(script.Parent:WaitForChild("CineReveal"))
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RarityRatingConfig = require(
	game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("RarityRatingConfig")
)
local RarityReveal = require(script.Parent.Parent:WaitForChild("RarityReveal"))

local Legendary = setmetatable({}, { __index = Common })
Legendary.__index = Legendary

local Euler = AvatarActor.Euler
local identity = CFrame.identity

local white = Color3.new(1, 1, 1)

local udim = UDim2.new(0.5, 0, 0.085, 30)
local font = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)

local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local function seg(p, p2, p3)
	return clamp01((p - p2) / (p3 - p2))
end
local function lerp(a, b, t)
	return a + (b - a) * t
end

local NumberFormat = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("NumberFormat"))
local function commas(p: number)
	return NumberFormat.Commas(p)
end

local v = {
	tuck = {
		Waist = Euler(-14), Neck = Euler(-8), RightShoulder = Euler(70, 0, 25), LeftShoulder = Euler(70, 0, -25), RightElbow = Euler(55), LeftElbow = Euler(55),
		RightHip = Euler(78), LeftHip = Euler(62), RightKnee = Euler(-100), LeftKnee = Euler(-88), RightAnkle = Euler(-15), LeftAnkle = Euler(-15),
	},
	reachAir = {
		Waist = Euler(-6), Neck = Euler(-12), RightShoulder = Euler(35, 0, 72), LeftShoulder = Euler(35, 0, -72), RightElbow = Euler(18), LeftElbow = Euler(18),
		RightHip = Euler(26), LeftHip = Euler(10), RightKnee = Euler(-28), LeftKnee = Euler(-18), RightAnkle = Euler(-10), LeftAnkle = Euler(-10),
	},
	landCrouch = {
		Root = Euler(-8),
		Waist = Euler(-24),
		Neck = Euler(16),
		RightShoulder = Euler(18, 0, 40),
		LeftShoulder = Euler(10, 0, -44),
		RightElbow = Euler(32),
		LeftElbow = Euler(30),
	},
	ready = {
		Waist = Euler(-6),
		Neck = Euler(-4),
		RightShoulder = Euler(10, 0, 12),
		LeftShoulder = Euler(10, 0, -12),
		RightElbow = Euler(22),
		LeftElbow = Euler(22),
	},
	reach = {
		Root = Euler(-12),
		Waist = Euler(-36),
		Neck = Euler(-8),
		RightShoulder = Euler(60, 0, 8),
		LeftShoulder = Euler(55, 0, -8),
		RightElbow = Euler(15),
		LeftElbow = Euler(15),
	},
	brace = { Root = Euler(-6), Waist = Euler(-16), Neck = Euler(-2) },
	tug = { Root = Euler(5), Waist = Euler(10), Neck = Euler(6) },
	recoil = { Root = Euler(-6), Waist = Euler(-16), Neck = Euler(-8) },
	plant = { Root = Euler(-10), Waist = Euler(-22), Neck = Euler(-6) },
	heaveAll = { Root = Euler(18), Waist = Euler(32), Neck = Euler(28) },
	startle = {
		Root = Euler(4),
		Waist = Euler(10),
		Neck = Euler(-30),
		LeftShoulder = Euler(30, 0, -50),
		LeftElbow = Euler(40),
	},
	braceLow = { Root = Euler(-10), Waist = Euler(-24), Neck = Euler(-10) },
	heave = { Root = Euler(9), Waist = Euler(22), Neck = Euler(16) },
	stare = { Root = Euler(-4), Waist = Euler(-14), Neck = Euler(-34) },
	blasted = {
		Waist = Euler(10), Neck = Euler(18), RightShoulder = Euler(52, 0, 22), RightElbow = Euler(70), LeftShoulder = Euler(40, 0, -30), LeftElbow = Euler(50),
		RightHip = Euler(48), LeftHip = Euler(30), RightKnee = Euler(-70), LeftKnee = Euler(-50), RightAnkle = Euler(-10), LeftAnkle = Euler(-10),
	},
	skid = {
		Root = Euler(-6),
		Waist = Euler(-22),
		Neck = Euler(12),
		RightShoulder = Euler(50, 0, 26),
		RightElbow = Euler(80),
		LeftShoulder = Euler(-10, 0, -60),
		LeftElbow = Euler(25),
	},
	leapCrouch = {
		Root = Euler(-12),
		Waist = Euler(-32),
		Neck = Euler(18),
		RightShoulder = Euler(-34, 0, 26),
		RightElbow = Euler(46),
		LeftShoulder = Euler(-38, 0, -24),
		LeftElbow = Euler(26),
	},
	leap = {
		Waist = Euler(8), Neck = Euler(10), RightShoulder = Euler(150, 0, 20), RightElbow = Euler(20), LeftShoulder = Euler(120, 0, -30), LeftElbow = Euler(30),
		RightHip = Euler(40), LeftHip = Euler(-10), RightKnee = Euler(-90), LeftKnee = Euler(-30), RightAnkle = Euler(-25), LeftAnkle = Euler(-10),
	},
}
local function blend(items, items2, alpha: number)
	local result = {}
	for k, item in pairs(items) do
		result[k] = item:Lerp(items2[k] or identity, alpha)
	end
	for k, item in pairs(items2) do
		if not items[k] then result[k] = identity:Lerp(item, alpha) end
	end
	return result
end

local function newPart(parent, items)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	for k, item in pairs(items) do
		part[k] = item
	end
	part.Parent = parent
	return part
end

local function newBolt(parent, segs: number, p: number, p2: number, color: Color3, gold: Color3, value: number?)
	local bolt = { atts = {}, core = {}, glow = {}, segs = segs, branches = {} }
	for i = 0, segs do
		local attachment = Instance.new("Attachment")
		attachment.Parent = parent
		bolt.atts[i] = attachment
	end
	for i = 1, segs do
		local ratio, fraction = (i - 1) / segs, i / segs
		local function beam(p: number, color: Color3, p3: number, zOffset: number)
			local beam2 = Instance.new("Beam")
			beam2.Attachment0 = bolt.atts[i - 1]
			beam2.Attachment1 = bolt.atts[i]
			beam2.FaceCamera = true
			beam2.Segments = 1
			beam2.LightEmission = 1
			beam2.LightInfluence = 0
			beam2.Width0 = p * (1 - ratio * 0.55)
			beam2.Width1 = p * (1 - fraction * 0.55)
			beam2.Color = ColorSequence.new(color)
			beam2.Transparency = NumberSequence.new(p3)
			beam2.ZOffset = zOffset
			beam2.Enabled = false
			beam2.Parent = parent
			return beam2
		end
		bolt.glow[i] = beam(p2, gold, 0.35, 0)
		bolt.core[i] = beam(p, color, 0, 0.1)
	end
	for i = 1, value or 0 do
		bolt.branches[i] = newBolt(parent, math.max(3, math.floor(segs / 2)), p * 0.55, p2 * 0.55, color, gold, 0)
	end
	function bolt:set(p0: Vector3, p1: Vector3, object: Random, p: number, p3: number)
		local difference = p1 - p0
		local magnitude = difference.Magnitude
		if magnitude < 0.05 then
			self:hide()
			return
		end
		local unit = difference.Unit
		local cross = unit:Cross(Vector3.yAxis)
		if cross.Magnitude < 0.1 then cross = unit:Cross(Vector3.xAxis) end
		cross = cross.Unit
		local unit2 = unit:Cross(cross).Unit
		local worldPositions = {}
		for i = 0, self.segs do
			local ratio = i / self.segs
			local worldPosition = p0 + difference * ratio
			if i > 0 and i < self.segs then
				local max = p * magnitude * math.sin(math.pi * ratio)
				worldPosition += cross * object:NextNumber(-max, max) + unit2 * object:NextNumber(-max, max)
			end
			worldPositions[i] = worldPosition
			self.atts[i].WorldPosition = worldPosition
		end
		local numberSequence = NumberSequence.new(1 - p3)
		local numberSequence2 = NumberSequence.new(1 - p3 * 0.65)
		for i = 1, self.segs do
			self.core[i].Transparency = numberSequence
			self.core[i].Enabled = true
			self.glow[i].Transparency = numberSequence2
			self.glow[i].Enabled = true
		end
		for _, branch in ipairs(self.branches) do
			if object:NextNumber() < 0.8 then
				local worldPosition = worldPositions[object:NextInteger(1, self.segs - 1)]
				local unit3 = (
					unit * object:NextNumber(0.2, 0.7)
					+ cross * object:NextNumber(-1, 1)
					+ unit2 * object:NextNumber(-1, 1)
				).Unit
				branch:set(
					worldPosition,
					worldPosition + unit3 * magnitude * object:NextNumber(0.18, 0.4),
					object,
					p * 1.2,
					p3 * 0.85
				)
			else
				branch:hide()
			end
		end
	end
	function bolt:hide()
		for i = 1, self.segs do
			self.core[i].Enabled = false
			self.glow[i].Enabled = false
		end
		for _, branch in ipairs(self.branches) do
			branch:hide()
		end
	end
	return bolt
end

function Legendary.new(node)
	local common = Common.new(node)
	setmetatable(common, Legendary)
	local cfg = node.cfg
	common.gold = cfg.Bolt or Color3.fromRGB(255, 196, 52)
	common.hot = cfg.BoltHot or Color3.fromRGB(255, 120, 30)
	common.rng = Random.new()
	common.away = Vector3.new(-common.faceIn.X, 0, -common.faceIn.Z).Unit
	common.Pk = common.Pg + common.away * 5.2
	common.Pskid = common.Pk + common.away * 1.1
	common.leapDir = (common.away * 0.8 - node.fwd * 0.35).Unit

	common.boltHost = newPart(node.folder, {
		Name = "LegendBolts",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(node.G),
	})
	local color = Color3.fromRGB(255, 252, 232)
	common.bolts = {}
	for i = 1, 5 do
		common.bolts[i] = {
			b = newBolt(common.boltHost, 8, 0.16, 0.75, color, common.gold, 2),
			untilT = 0,
			nextJag = 0,
		}
	end
	common.strikes = {}
	for i = 1, 2 do
		common.strikes[i] = {
			b = newBolt(common.boltHost, 12, 0.42, 1.8, color, common.gold, 4),
			untilT = 0,
			nextJag = 0,
		}
	end
	common.flashPart = newPart(node.folder, {
		Name = "LegendFlash",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(node.G),
	})
	common.flashLight = Instance.new("PointLight")
	common.flashLight.Color = common.gold
	common.flashLight.Range = 18
	common.flashLight.Brightness = 0
	common.flashLight.Shadows = false
	common.flashLight.Parent = common.flashPart
	common.nextArc, common.nextPulse = 0, 0
	common.rocks, common.debris, common.frags = {}, {}, {}

	local ground = node.ground
	if ground then
		for _, chunk in ipairs(ground.chunks or {}) do
			chunk.wradial = ground.frame:VectorToWorldSpace(chunk.radial)
			local flag = chunk.wradial:Dot(Vector3.new(common.away.X, 0, common.away.Z)) > 0.35
			if chunk.core then
				chunk.rise *= 1.7
				chunk.tilt *= 1.45
				chunk.slide = (chunk.slide or 0) * (flag and 0.6 or 2.4)
			else
				chunk.rise *= 1.6
				chunk.tilt *= 2.2
				chunk.slide = (chunk.slide or 0) * (flag and 0.5 or 2)
			end
		end

		common.seams = {}
		local color2 = Color3.fromRGB(26, 16, 10)
		local function addPath(
			p: number,
			p2: number,
			p3: number,
			p4: number,
			p5: number,
			count: number,
			delay: number,
			p6: number,
			p7: number
		)
			local x0, z0 = p, p2
			local angle = p3
			for i = 1, count do
				angle += common.rng:NextNumber(-0.42, 0.42)
				local product = p4 / count * common.rng:NextNumber(0.75, 1.25)
				local x1 = x0 + math.cos(angle) * product
				local z1 = z0 + math.sin(angle) * product
				local w = p5 * (1 - (i - 1) * 0.6 / count) * common.rng:NextNumber(0.8, 1.2)
				local gap = newPart(node.folder, {
					Name = "SeamGap",
					Color = color2,
					Material = Enum.Material.Slate,
					Transparency = 1,
					Size = Vector3.new(w + 0.16, 0.035, 0.01),
				})
				local core = newPart(node.folder, {
					Name = "Seam",
					Color = common.gold,
					Material = Enum.Material.Neon,
					Transparency = 1,
					Size = Vector3.new(w, 0.045, 0.01),
				})
				table.insert(common.seams, {
					gap = gap, core = core, x0 = x0, z0 = z0, x1 = x1, z1 = z1, w = w,
					a0 = p6 + (i - 1) / count * p7, a1 = p6 + i / count * p7, delay = delay, ph = common.rng:NextNumber(0, 2 * math.pi),
				})
				x0 = x1
				z0 = z1
			end
			return x0, z0
		end
		for _, crack in ipairs(ground.cracks or {}) do
			crack.part.Transparency = 1
			local v = crack.len * 1.75
			local v2 = math.cos(crack.ang) * 0.3
			local v3 = math.sin(crack.ang) * 0.3
			addPath(v2, v3, crack.ang, v, 0.2, 5, crack.delay, 0, 1)

			for _ = 1, common.rng:NextInteger(1, 2) do
				local number = common.rng:NextNumber(0.2, 0.55)
				local sum = v2 + math.cos(crack.ang) * v * number
				local sum2 = v3 + math.sin(crack.ang) * v * number
				addPath(
					sum,
					sum2,
					crack.ang + (common.rng:NextNumber() < 0.5 and -1 or 1) * common.rng:NextNumber(0.55, 1.05),
					v * common.rng:NextNumber(0.3, 0.5),
					0.11,
					3,
					crack.delay,
					number,
					1 - number
				)
			end
		end

		if ground.tile then
			local frame = ground.frame
			local cavityDepth = cfg.CavityDepth
			if ground.glowPlate then ground.glowPlate.Color = Color3.fromRGB(150, 46, 8) end
			for i = 1, 12 do
				local depth = common.rng:NextNumber(0.12, 0.7)
				local product = cfg.HoleHalf * common.rng:NextNumber(0.1, 0.85)
				local angle = common.rng:NextNumber(0, 2 * math.pi)
				local heat = newPart(node.folder, {
					Name = "CavityHeat", Color = if i % 3 == 0 then common.gold else common.hot, Material = Enum.Material.Neon, Transparency = 1,
					Size = Vector3.new(
						common.rng:NextNumber(0.25, 0.7),
						common.rng:NextNumber(0.12, 0.3),
						common.rng:NextNumber(0.25, 0.8)
					),
					CFrame = frame
						* CFrame.new(math.cos(angle) * product, -cavityDepth * depth, math.sin(angle) * product)
						* CFrame.Angles(common.rng:NextNumber(-0.6, 0.6), angle, common.rng:NextNumber(-0.6, 0.6)),
				})
				local pointLight
				if i <= 2 then
					pointLight = Instance.new("PointLight")
					pointLight.Color = common.hot
					pointLight.Range = 16
					pointLight.Brightness = 0
					pointLight.Shadows = false
					pointLight.Parent = heat
				end
				table.insert(common.frags, {
					heat = heat,
					light = pointLight,
					depth = depth,
					ph = common.rng:NextNumber(0, 2 * math.pi),
				})
			end
			local part = newPart(node.folder, {
				Name = "CavityEmbers",
				Transparency = 1,
				Size = Vector3.new(cfg.HoleHalf * 1.6, 0.2, cfg.HoleHalf * 1.6),
				CFrame = frame * CFrame.new(0, -1.5, 0),
			})
			local particleEmitter = Instance.new("ParticleEmitter")
			particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			particleEmitter.Color = ColorSequence.new(common.gold, common.hot)
			particleEmitter.LightEmission = 1
			particleEmitter.LightInfluence = 0
			particleEmitter.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.22),
				NumberSequenceKeypoint.new(1, 0),
			})
			particleEmitter.Lifetime = NumberRange.new(0.8, 1.5)
			particleEmitter.Speed = NumberRange.new(2, 5)
			particleEmitter.SpreadAngle = Vector2.new(20, 20)
			particleEmitter.EmissionDirection = Enum.NormalId.Top
			particleEmitter.Rate = 0
			particleEmitter.Parent = part
			common.embers = particleEmitter
		end

		local color3 = if ground.tile then ground.tile.Color else Color3.fromRGB(150, 130, 110)
		for _ = 1, 14 do
			local angle = common.rng:NextNumber(0, 2 * math.pi)
			local number = common.rng:NextNumber(0.6, cfg.RingHalf * 0.95)
			local number2 = common.rng:NextNumber(0.22, 0.45)
			local vector3 = Vector3.new(
				common.mouth.X + math.cos(angle) * number,
				common.gy + number2 / 2 + 0.02,
				common.mouth.Z + math.sin(angle) * number
			)
			local part = newPart(node.folder, {
				Name = "Fragment", Color = color3:Lerp(Color3.new(0, 0, 0), common.rng:NextNumber(0, 0.2)), Material = Enum.Material.Slate,
				Size = Vector3.new(number2, number2 * 0.8, number2), CFrame = CFrame.new(vector3)
					* CFrame.Angles(0, angle, 0),
				Transparency = 1,
			})
			table.insert(common.frags, {
				part = part,
				base = vector3,
				a = angle,
				ph = common.rng:NextNumber(0, 2 * math.pi),
			})
		end
	end

	common.spearFx = {}
	local spear = node.spear
	if spear and spear.model then
		for _, descendant in ipairs(spear.model:GetDescendants()) do
			if descendant:IsA("ParticleEmitter") then
				table.insert(common.spearFx, {
					obj = descendant,
					kind = "pe",
					col = descendant.Color,
					rate = descendant.Rate,
					le = descendant.LightEmission,
				})
			elseif descendant:IsA("Beam") or descendant:IsA("Trail") then
				table.insert(common.spearFx, { obj = descendant, kind = "bm", col = descendant.Color })
			elseif descendant:IsA("Light") then
				table.insert(common.spearFx, {
					obj = descendant,
					kind = "lt",
					col = descendant.Color,
					b = descendant.Brightness,
				})
			end
		end

		local vector3 = Vector3.new(common.H0.Position.X, common.gy, common.H0.Position.Z)
		local shaftLen = 0
		for _, part in ipairs(spear.model:GetDescendants()) do
			if part:IsA("BasePart") and part.Transparency < 1 then
				local halfSize = part.Size / 2
				for _, v in ipairs({ -1, 1 }) do
					for _, v2 in ipairs({ -1, 1 }) do
						for _, v3 in ipairs({ -1, 1 }) do
							shaftLen = math.max(
								shaftLen,
								(
									part.CFrame * Vector3.new(halfSize.X * v, halfSize.Y * v2, halfSize.Z * v3)
									- vector3
								):Dot(common.outAxis)
							)
						end
					end
				end
			end
		end

		common.shaftLen = math.max(shaftLen, 2)
		common.motes = {}
		for i = 1, 6 do
			local part = newPart(node.folder, {
				Name = "SpearEnergy", Shape = Enum.PartType.Ball, Color = common.gold, Material = Enum.Material.Neon, Transparency = 1,
				Size = Vector3.one * (i % 3 * 0.05 + 0.16),
			})
			table.insert(common.motes, { part = part, ph = (i - 1) / 6 })
		end
		local pointLight = Instance.new("PointLight")
		pointLight.Color = common.gold
		pointLight.Range = 8
		pointLight.Brightness = 0
		pointLight.Shadows = false
		pointLight.Parent = common.motes[1].part
		common.moteLight = pointLight
	end

	common.glyphs = {}
	local effects = workspace:FindFirstChild("Effects")
	for _, obj in ipairs(effects and effects:GetDescendants() or {}) do
		if not obj:IsDescendantOf(node.folder) then
			local basePart = obj:FindFirstAncestorWhichIsA("BasePart")
			local v = basePart and (basePart.Position - node.G).Magnitude < 18
			if v then
				if obj:IsA("ImageLabel") and obj.Parent and obj.Parent:IsA("SurfaceGui") then
					local legendFade = Instance.new("CanvasGroup")
					legendFade.Name = "LegendFade"
					legendFade.BackgroundTransparency = 1
					legendFade.Size = UDim2.fromScale(1, 1)
					legendFade.Parent = obj.Parent
					obj.Parent = legendFade
					table.insert(common.glyphs, { obj = legendFade, fade = true, size = basePart.Size.X })
					if not common.glyphAt then
						common.glyphAt = { pos = basePart.Position, size = basePart.Size.X }
					end
				elseif obj:IsA("Decal") or obj:IsA("Texture") then
					table.insert(common.glyphs, { obj = obj, prop = "Color3", col = obj.Color3 })
				elseif obj:IsA("ParticleEmitter") then
					table.insert(common.glyphs, { obj = obj, prop = "Color", seq = obj.Color })
				elseif obj:IsA("Light") then
					table.insert(common.glyphs, { obj = obj, prop = "Color", col = obj.Color })
				end
			end
		end
	end

	local oddsTease = Instance.new("Frame")
	oddsTease.Name = "OddsTease"
	oddsTease.AnchorPoint = Vector2.new(0.5, 0.5)
	oddsTease.Position = udim
	oddsTease.Size = UDim2.fromOffset(560, 110)
	oddsTease.BackgroundTransparency = 1
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = (node.uiScale or 1) * 0.9
	uiScale.Parent = oddsTease
	local function lbl(text, textSize, yOffset, textColor, thickness)
		local textLabel = Instance.new("TextLabel")
		textLabel.BackgroundTransparency = 1
		textLabel.AnchorPoint = Vector2.new(0.5, 0)
		textLabel.Position = UDim2.new(0.5, 0, 0, yOffset)
		textLabel.Size = UDim2.new(1, 0, 0, textSize + 8)
		textLabel.Font = Enum.Font.FredokaOne
		textLabel.Text = text
		textLabel.TextSize = textSize
		textLabel.TextColor3 = textColor
		textLabel.TextTransparency = 1
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Thickness = thickness
		uiStroke.Color = Color3.fromRGB(80, 36, 0)
		uiStroke.Transparency = 1
		uiStroke.Parent = textLabel
		textLabel.Parent = oddsTease
		return textLabel, uiStroke
	end
	local num, numS = lbl("1 IN 1", 56, 0, common.gold, 5)
	num.FontFace = font

	local uiGradient = Instance.new("UIGradient")
	uiGradient.Parent = num
	local style = RarityReveal.Style(node.hatch and node.hatch.Rarity)
	local gpal
	if style.Secret then
		gpal = {
			Color3.fromRGB(255, 255, 255),
			Color3.fromRGB(150, 154, 166),
			Color3.fromRGB(225, 228, 236),
			Color3.fromRGB(120, 124, 136),
		}
	else
		gpal = { style.Color, style.Light, style.Color, style.Color:Lerp(style.Dark, 0.35) }
	end
	local cap, capS = lbl("CALCULATING...", 22, 66, Color3.fromRGB(255, 236, 190), 3)
	oddsTease.Parent = node.gui

	local rating = node.hatch and RarityRatingConfig.ForHatch(node.hatch)

	if type(rating) == "number" then rating = NumberFormat.OddsExact(rating) end
	local plain = if type(rating) == "number" and rating >= 1 then NumberFormat.DigitsExact(rating) else nil

	if plain then
		local currentCamera = workspace.CurrentCamera
		local x = if currentCamera then currentCamera.ViewportSize.X else 1000
		local product = #("1 IN " .. commas(tonumber(plain) or 1)) * 56 * 0.66 * uiScale.Scale
		local clamped = math.clamp(x * 0.92 / math.max(1, product), 0.55, 1)
		if clamped < 1 then
			num.TextSize = math.floor(56 * clamped)
			numS.Thickness = math.max(3, 5 * clamped)
		end
	end
	local lockAt = cfg.Hatch + (cfg.OddsLockDelay or 0.6)
	local reveals = {}
	if plain then
		local len = #plain
		local v, v2 = cfg.OddsTease + 0.8, cfg.Hatch + 0.3
		for i = 1, len - 1 do
			reveals[i] = lerp(v, v2, i / len)
		end
	end
	num.RichText = true
	common.odds = {
		root = oddsTease, num = num, numS = numS, cap = cap, capS = capS, scale = uiScale, next = 0, plain = plain, reveals = reveals, revealed = 0,
		lockAt = lockAt, rating = rating, str = if plain then commas(tonumber(plain)) else nil, pop = -10,
		tier = RarityReveal.Style(node.hatch and node.hatch.Rarity).Tier,
		countUp = true,

		startT = cfg.Land or cfg.OddsTease, N = if plain then tonumber(plain) else nil, baseCol = common.gold,
		grad = uiGradient, gpal = gpal,
	}
	return common
end

function Legendary:_ring(vector: Vector3, y: number, color: Color3, duration: number, flag: boolean?, p: number?)
	local part = newPart(self.ctx.folder, {
		Name = "LegendRing", Shape = Enum.PartType.Cylinder, Color = color,
		Material = if flag then Enum.Material.Neon else Enum.Material.SmoothPlastic, Transparency =
			if flag then 0.15 else 0.4,
		Size = Vector3.new(0.12, 1, 1),
		CFrame = CFrame.new(Vector3.new(vector.X, (p or self.gy) + 0.1, vector.Z)) * CFrame.Angles(0, 0, math.rad(90)),
	})
	TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.12, y, y),
		Transparency = 1,
	}):Play()
	task.delay(duration + 0.1, function() part:Destroy() end)
end

function Legendary:_sparks(position: Vector3, count: number, max: number, value: number)
	local part = newPart(self.ctx.folder, {
		Name = "LegendSparks",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(position),
	})
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 250, 220), self.gold)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, value), NumberSequenceKeypoint.new(1, 0) })
	particleEmitter.Lifetime = NumberRange.new(0.35, 0.8)
	particleEmitter.Speed = NumberRange.new(max * 0.5, max)
	particleEmitter.SpreadAngle = Vector2.new(70, 70)
	particleEmitter.EmissionDirection = Enum.NormalId.Top
	particleEmitter.Drag = 2.5
	particleEmitter.Acceleration = Vector3.new(0, -14, 0)
	particleEmitter.Rate = 0
	particleEmitter.Parent = part
	particleEmitter:Emit(count)
	task.delay(1.2, function() part:Destroy() end)
end

function Legendary:_screenFlash(p: number, duration: number)
	local frame = Instance.new("Frame")
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = self.gold:Lerp(white, 0.55)
	frame.BackgroundTransparency = 1 - (if self.ctx.cam.reduced then p * 0.35 else p)
	frame.ZIndex = 40
	frame.Parent = self.ctx.gui
	TweenService:Create(frame, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 1,
	}):Play()
	task.delay(duration + 0.05, function() frame:Destroy() end)
end

function Legendary:_arcPoint()
	local _ground = self.ctx.ground
	local number = self.rng:NextNumber()
	if number < 0.25 and self.ctx.spear and self.ctx.spear.model and not self.spearGone then
		return self:_spearTop()
	elseif number < 0.5 and #self.rocks > 0 then
		return self.rocks[self.rng:NextInteger(1, #self.rocks)].part.Position
	elseif self.seams and #self.seams > 0 then
		for _ = 1, 6 do
			local seam = self.seams[self.rng:NextInteger(1, #self.seams)]
			if seam.core.Transparency < 0.9 then
				return seam.core.Position + Vector3.new(0, 0.05, 0)
			end
		end
	end
	return self.mouth
end

function Legendary:_spearTop()
	local spear = self.ctx.spear
	if not spear or not spear.model then return self.mouth end
	local spearNow = self.spearNow or self.H0
	local vector3 = Vector3.new(self.H0.Position.X, self.gy, self.H0.Position.Z)
	return vector3
		+ (spearNow.Position - self.H0.Position)
		+ (spearNow.Rotation * self.H0.Rotation:Inverse()):VectorToWorldSpace(self.outAxis) * (self.shaftLen or 3)
end

function Legendary:_arc(flashT: number)
	local foundBolt
	for _, bolt in ipairs(self.bolts) do
		if bolt.untilT <= flashT then
			foundBolt = bolt
			break
		end
	end

	if not foundBolt then return end
	local p0 = self:_arcPoint()
	local p1 = self:_arcPoint()

	if not ((p1 - p0).Magnitude > 1.5) then
		p1 = self:_arcPoint()
		if not ((p1 - p0).Magnitude > 1.5) then
			p1 = self:_arcPoint()
			if not ((p1 - p0).Magnitude > 1.5) then
				p1 = self:_arcPoint()
			end
		end
	end

	if (p1 - p0).Magnitude < 1 then
		p1 = p0 + Vector3.new(self.rng:NextNumber(-3, 3), self.rng:NextNumber(1, 2.5), self.rng:NextNumber(-3, 3))
	end
	foundBolt.p0 = p0
	foundBolt.p1 = p1
	foundBolt.big = false
	foundBolt.untilT = flashT + self.rng:NextNumber(0.1, 0.18)
	foundBolt.nextJag = 0
	self.flashPart.CFrame = CFrame.new(p0:Lerp(p1, 0.5))
	self.flashT = flashT
	self.ctx.sfx:Play(self.rng:NextNumber() < 0.5 and "zap" or "crackle")
end

function Legendary:_stepBolts(p: number)
	for _, list in ipairs({ self.bolts, self.strikes }) do
		for _, item in ipairs(list) do
			if p < item.untilT and item.p0 then
				if item.nextJag <= p then
					item.nextJag = p + 0.04
					local clamp01_2 = clamp01((item.untilT - p) / 0.14)
					item.b:set(item.p0, item.p1, self.rng, if item.big then 0.09 else 0.2, 0.45 + 0.55 * clamp01_2)
				end
			else
				item.b:hide()
			end
		end
	end
	local v = if self.flashT then math.exp(-(p - self.flashT) * 14) else 0
	self.flashLight.Brightness = v * 6
end

function Legendary:_spawnRocks()
	local color
	if self.ctx.ground and self.ctx.ground.tile then
		color = self.ctx.ground.tile.Color
	else
		color = Color3.fromRGB(150, 130, 110)
	end
	local ringHalf = self.ctx.cfg.RingHalf
	for i = 1, 8 do
		local angle = i / 8 * (2 * math.pi) + self.rng:NextNumber(-0.3, 0.3)
		local number = self.rng:NextNumber(ringHalf * 0.8, ringHalf * 1.3)
		local number2 = self.rng:NextNumber(0.35, 0.7)
		local vector3 = Vector3.new(
			self.mouth.X + math.cos(angle) * number,
			self.gy + number2 / 2,
			self.mouth.Z + math.sin(angle) * number
		)
		if (Vector3.new(vector3.X, 0, vector3.Z) - Vector3.new(self.Pg.X, 0, self.Pg.Z)).Magnitude > 1.6 then
			local part = newPart(self.ctx.folder, {
				Name = "FloatRock", Color = color:Lerp(Color3.new(0, 0, 0), self.rng:NextNumber(0.05, 0.25)),
				Material = Enum.Material.Slate, Size = Vector3.new(
					number2,
					number2 * self.rng:NextNumber(0.7, 1),
					number2
				),
				CFrame = CFrame.new(vector3),
			})
			table.insert(self.rocks, {
				part = part, base = vector3, h = self.rng:NextNumber(0.8, 2.2), ph = self.rng:NextNumber(0, 2 * math.pi),
				spin = Vector3.new(self.rng:NextNumber(-1, 1), self.rng:NextNumber(-1, 1), self.rng:NextNumber(-1, 1)),
				t0 = 0,
			})
		end
	end
end

function Legendary:_fling(part, vector3: Vector3)
	table.insert(self.debris, {
		part = part,
		v = vector3,
		spin = Vector3.new(self.rng:NextNumber(-9, 9), self.rng:NextNumber(-9, 9), self.rng:NextNumber(-9, 9)),
		age = 0,
	})
end

function Legendary:_stepDebris(dt: number)
	for i = #self.debris, 1, -1 do
		local entry = self.debris[i]
		if not entry.part.Parent then
			table.remove(self.debris, i)
		else
			entry.age += dt
			entry.v += Vector3.new(0, -52, 0) * dt
			local cframe = (entry.part.CFrame + entry.v * dt)
				* CFrame.Angles(entry.spin.X * dt, entry.spin.Y * dt, entry.spin.Z * dt)
			if cframe.Position.Y < self.gy + entry.part.Size.Y / 2 and entry.v.Y < 0 then
				entry.v = Vector3.new(entry.v.X * 0.4, -entry.v.Y * 0.25, entry.v.Z * 0.4)
				cframe += Vector3.new(0, self.gy + entry.part.Size.Y / 2 - cframe.Position.Y, 0)
			end
			entry.part.CFrame = cframe
			local part = entry.part
			local v = (entry.age - 1.4) / 0.5
			part.Transparency = smooth(v)
			if entry.age > 2.1 then
				entry.part:Destroy()
				table.remove(self.debris, i)
			end
		end
	end
end

function Legendary:_atmosphere(p: number)
	local cfg = self.ctx.cfg
	if cfg.Pull2Slip <= p and not self.cc then
		local legendaryAwakening = Instance.new("ColorCorrectionEffect")
		legendaryAwakening.Name = "LegendaryAwakening"
		legendaryAwakening.Parent = Lighting
		self.cc = legendaryAwakening
		TweenService:Create(legendaryAwakening, TweenInfo.new(1.4, Enum.EasingStyle.Sine), {
			Brightness = -0.13,
			Contrast = 0.14,
			Saturation = -0.08,
			TintColor = Color3.fromRGB(255, 222, 172),
		}):Play()
	end
	if self.cc and p >= cfg.Hatch + 0.5 and not self.ccOut then
		self.ccOut = true
		TweenService:Create(self.cc, TweenInfo.new(1.6, Enum.EasingStyle.Sine), {
			Brightness = 0,
			Contrast = 0,
			Saturation = 0,
			TintColor = white,
		}):Play()
	end
end

function Legendary:_spearAwake(p: number, cam: number)
	local cfg = self.ctx.cfg
	local result = seg(p, cfg.Pull1, cfg.Pull3)
	local alpha = smooth(result)
	if cfg.EggBurst <= p then alpha = 1 end
	for _, v in ipairs(self.spearFx) do
		local obj = v.obj
		if obj.Parent then
			if v.kind == "pe" then
				obj.Color = ColorSequence.new(
					v.col.Keypoints[1].Value:Lerp(self.gold, alpha),
					v.col.Keypoints[#v.col.Keypoints].Value:Lerp(self.hot, alpha)
				)
				obj.Rate = v.rate * (1 + 2.5 * alpha)
			elseif v.kind == "bm" then
				obj.Color = ColorSequence.new(
					v.col.Keypoints[1].Value:Lerp(self.gold, alpha),
					v.col.Keypoints[#v.col.Keypoints].Value:Lerp(self.gold, alpha)
				)
			elseif v.kind == "lt" then
				obj.Color = v.col:Lerp(self.gold, alpha)
				obj.Brightness = v.b * (1 + 2 * alpha)
			end
		end
	end

	if self.motes then
		local flag = p >= cfg.Pull1 + 0.25 and p < cfg.EggBurst and not self.silent
		local vector3 = Vector3.new(self.H0.Position.X, self.gy, self.H0.Position.Z)
		local spearNow = self.spearNow or self.H0
		local worldVector = (spearNow.Rotation * self.H0.Rotation:Inverse()):VectorToWorldSpace(self.outAxis)
		local v = 0.7 + 1.6 * alpha
		for _, mote in ipairs(self.motes) do
			mote.ph = (mote.ph + cam * v) % 1
			local sum = vector3 + (spearNow.Position - self.H0.Position) + worldVector * (self.shaftLen * mote.ph)
			mote.part.CFrame = CFrame.new(
				sum + Vector3.new(math.sin(p * 9 + mote.ph * 20), 0, math.cos(p * 7 + mote.ph * 20)) * 0.08
			)
			mote.part.Transparency =
				if flag then 0.1 + (1 - math.sin(math.pi * mote.ph)) * 0.8 * (1 - 0.6 * alpha) else 1
		end
		self.moteLight.Brightness = if flag then 1 + 3 * alpha else 0
	end
end

function Legendary:_glyphsToGold(p: number)
	local cfg = self.ctx.cfg
	local result = seg(p, cfg.Pull1, cfg.CrackStart + 0.4)
	local groupTransparency = smooth(result)
	if groupTransparency <= 0 or self.glyphDone then return end

	if self.glyphAt and not self.glyphRing then
		self.glyphRing = {}
		local v = math.max(self.glyphAt.size, 3) * 0.45
		local vector3 = Vector3.new(self.glyphAt.pos.X, self.gy + 0.04, self.glyphAt.pos.Z)
		for i = 1, 9 do
			local angle = i / 9 * (2 * math.pi) + self.rng:NextNumber(-0.25, 0.25)
			local sum = vector3 + Vector3.new(math.cos(angle), 0, math.sin(angle)) * v * self.rng:NextNumber(0.1, 0.3)
			local angle2 = angle + self.rng:NextNumber(-0.35, 0.35)
			local target = sum + Vector3.new(math.cos(angle2), 0, math.sin(angle2)) * v * self.rng:NextNumber(0.5, 0.8)
			table.insert(self.glyphRing, newPart(self.ctx.folder, {
				Name = "GoldAwaken", Color = self.gold, Material = Enum.Material.Neon, Transparency = 1,
				Size = Vector3.new(self.rng:NextNumber(0.06, 0.12), 0.03, (target - sum).Magnitude), CFrame = CFrame.lookAt((sum + target) / 2, target),
			}))
		end
	end
	if self.glyphRing then
		local result2 = seg(p, cfg.CrackStart + 0.2, cfg.CrackStart + 1.2)
		local smoothed = smooth(result2)
		for _, v in ipairs(self.glyphRing) do
			if smoothed >= 1 then
				v.Transparency = 1
			else
				v.Transparency = 1 - 0.75 * groupTransparency * (1 - smoothed) * (math.sin(p * 9) * 0.2 + 0.8)
			end
		end
	end
	for _, glyph in ipairs(self.glyphs) do
		local obj = glyph.obj
		if obj.Parent then
			if glyph.fade then
				obj.GroupTransparency = groupTransparency
				obj.GroupColor3 = white:Lerp(self.gold, groupTransparency)
			elseif glyph.seq then
				obj.Color = ColorSequence.new(
					glyph.seq.Keypoints[1].Value:Lerp(self.gold, groupTransparency),
					glyph.seq.Keypoints[#glyph.seq.Keypoints].Value:Lerp(self.hot, groupTransparency)
				)
			else
				obj[glyph.prop] = glyph.col:Lerp(self.gold, groupTransparency)
			end
		end
	end
	if groupTransparency >= 1 and p >= cfg.CrackStart + 1.3 then self.glyphDone = true end
end

function Legendary:_ground(p: number, _: number, p2: number?)
	local ctx, cfg = self.ctx, self.ctx.cfg
	local ground = ctx.ground
	if not ground or not ground.tile then return end
	local result = seg(p, cfg.CrackStart, cfg.EggBurst)

	if p2 and not ground.burst then
		for _, chunk in ipairs(ground.chunks) do
			if chunk.core then
				local difference = p2 - (self.gy - 1.3)
				if difference > 0 then
					local product = (chunk.part.Position - self.mouth) * Vector3.new(1, 0, 1)
					local clamp01_2 = clamp01(1 - product.Magnitude / (cfg.HoleHalf * 1.6))
					local wradial = chunk.wradial or chunk.radial
					local localVector = chunk.part.CFrame:VectorToObjectSpace(Vector3.yAxis:Cross(wradial))
					chunk.part.CFrame = (
						chunk.part.CFrame
						+ Vector3.yAxis * difference * 0.7 * clamp01_2
						+ wradial * difference * 0.35 * clamp01_2
					)
						* CFrame.fromAxisAngle(localVector, math.min(difference, 1.5) * math.rad(18) * clamp01_2)
				end
			end
		end
	end

	for _, frag in ipairs(self.frags) do
		if frag.heat then
			local result2 = seg(p, cfg.GlowStart, cfg.EggBurst - 0.38)
			local smoothed = smooth(result2)
			local v = if self.pulseT then math.exp(-(p - self.pulseT) * 5) else 0
			local remaining = if ground.burst then math.max(0, 1 - (p - cfg.EggBurst) / 1.2) else 1
			local v2 = math.sin(p * 11 + (frag.ph or 0)) * 0.2 + 0.8
			frag.heat.Transparency = 1 - math.min(1, (0.85 * smoothed + v * 0.15) * v2) * remaining
			if frag.light then frag.light.Brightness = (4 * smoothed + v * 4) * remaining end
		end
	end

	if self.seams then
		local clamp01_2 = clamp01((p - cfg.CrackStart) / (cfg.CrackEnd - cfg.CrackStart))
		local result2 = seg(p, cfg.CrackStart, cfg.EggBurst - 0.38)
		local smoothed = smooth(result2)
		local v = if self.pulseT then math.exp(-(p - self.pulseT) * 6) else 0
		local frame = ground.frame
		for _, seam in ipairs(self.seams) do
			local ratio = (clamp01_2 - seam.delay) / (1 - seam.delay)
			local smoothed2 = smooth(ratio)
			local t = clamp01((smoothed2 - seam.a0) / math.max(seam.a1 - seam.a0, 0.001))
			local midpointX, midpointZ = (seam.x0 + seam.x1) / 2, (seam.z0 + seam.z1) / 2
			local flag = midpointX * midpointX + midpointZ * midpointZ < (cfg.HoleHalf * 0.9) ^ 2
				and p >= cfg.ShiftStart + 0.4
			if t <= 0.02 or ground.burst or flag then
				seam.gap.Transparency, seam.core.Transparency = 1, 1
			else
				local x = lerp(seam.x0, seam.x1, t)
				local z = lerp(seam.z0, seam.z1, t)
				local z2 = math.sqrt((x - seam.x0) ^ 2 + (z - seam.z0) ^ 2)
				local cframe = frame
					* CFrame.lookAt(
						Vector3.new((seam.x0 + x) / 2, 0.02, (seam.z0 + z) / 2),
						Vector3.new(x, 0.02, z) + Vector3.new(0, 0, 0.0001)
					)
				seam.gap.Size = Vector3.new(seam.w + 0.16 + 0.1 * smoothed, 0.035, z2 + 0.08)
				seam.gap.CFrame = cframe
				seam.gap.Transparency = 0.05
				seam.core.Size = Vector3.new(seam.w * (0.55 + 0.45 * smoothed), 0.045, z2)
				seam.core.CFrame = cframe + frame.UpVector * 0.012
				local v2 = (t - 0.15) / 0.6
				local product = smooth(v2) * (0.35 + 0.65 * smoothed)
				seam.core.Transparency = 1 - product * (math.sin(p * 13 + seam.ph) * 0.15 + 0.85)
				seam.core.Color = self.gold:Lerp(Color3.fromRGB(255, 244, 205), 0.5 * smoothed * v + 0.25 * smoothed)
			end
		end
	end
	if self.embers then
		self.embers.Rate = if ground.burst or self.silent then 0 else 22 * smooth(seg(p, cfg.ShiftStart, cfg.EggBurst))
	end

	if not self.fragsThrown then
		for _, frag in ipairs(self.frags) do
			if frag.part then
				local result2 = seg(p, cfg.CrackStart, cfg.CrackStart + 0.6)
				local smoothed = smooth(result2)
				frag.part.Transparency = 1 - smoothed
				local v = if self.silent then 0.01 else 0.02 + 0.09 * result * result
				local product = Vector3.new(
					math.sin(p * 47 + frag.ph),
					math.abs(math.sin(p * 39 + frag.ph * 2)) * 1.5,
					math.cos(p * 43 + frag.ph)
				)
					* v
				frag.part.CFrame = CFrame.new(frag.base + product)
					* CFrame.Angles(math.sin(p * 31 + frag.ph) * v * 3, frag.a, math.cos(p * 29 + frag.ph) * v * 3)
			end
		end
	end
end

function Legendary:_erupt(flashT: number)
	local ctx = self.ctx
	local mouth = self.mouth
	local sfx = ctx.sfx

	sfx:Play("rupture")
	sfx:Play("ruptureBoom")
	sfx:Play("thunder", { vol = 0.75 })
	sfx:Play("slam")
	sfx:Play("burst")
	task.delay(0.08, function()
		sfx:Play("rubble")
		sfx:Play("fly")
	end)
	if ctx.ground then ctx.ground:Burst(flashT) end
	ctx.cam:Shake(0.5, 0.8)

	for i, strike in ipairs(self.strikes) do
		local sign = if i == 1 then 1 else -1
		local vector = mouth
			+ ctx.right * sign * self.rng:NextNumber(1.2, 2.4)
			+ ctx.fwd * self.rng:NextNumber(-1.5, 1.5)
		strike.p0 = vector
			+ Vector3.new(0, 70, 0)
			+ Vector3.new(self.rng:NextNumber(-8, 8), 0, self.rng:NextNumber(-8, 8))
		strike.p1 = Vector3.new(vector.X, self.gy + 0.05, vector.Z)
		strike.untilT, strike.nextJag, strike.big = flashT + 0.3 + 0.06 * i, 0, true
	end
	self.flashPart.CFrame = CFrame.new(mouth + Vector3.new(0, 3, 0))
	self.flashT = flashT

	local part = newPart(ctx.folder, {
		Name = "LegendPillar", Shape = Enum.PartType.Cylinder, Color = self.gold, Material = Enum.Material.Neon, Transparency = 0.05, Size = Vector3.new(40, 2.6, 2.6),
		CFrame = CFrame.new(mouth + Vector3.new(0, 20, 0)) * CFrame.Angles(0, 0, math.rad(90)),
	})
	TweenService:Create(part, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(40, 8, 8),
		Transparency = 1,
	}):Play()
	task.delay(0.85, function() part:Destroy() end)
	self:_ring(mouth, 34, self.gold, 0.6, true)
	task.delay(0.1, function()
		if self.boltHost.Parent then self:_ring(mouth, 46, white, 0.85, false) end
	end)
	self:_dustAt(mouth, 30, 3)
	self:_sparks(mouth + Vector3.new(0, 0.5, 0), 70, 28, 0.55)
	self:_screenFlash(0.6, 0.55)

	for _, rock in ipairs(self.rocks) do
		local product = (rock.part.Position - mouth) * Vector3.new(1, 0, 1)
		local unit = if product.Magnitude > 0.1 then product.Unit else Vector3.xAxis
		self:_fling(rock.part, unit * self.rng:NextNumber(10, 18) + Vector3.yAxis * self.rng:NextNumber(16, 26))
	end
	self.rocks = {}
	self.fragsThrown = true
	for _, frag in ipairs(self.frags) do
		if frag.part then
			local product = (frag.part.Position - mouth) * Vector3.new(1, 0, 1)
			local unit = if product.Magnitude > 0.1 then product.Unit else Vector3.zAxis
			self:_fling(frag.part, unit * self.rng:NextNumber(8, 16) + Vector3.yAxis * self.rng:NextNumber(18, 30))
		end
	end
	local color = if ctx.ground and ctx.ground.tile then ctx.ground.tile.Color else Color3.fromRGB(150, 130, 110)
	for _ = 1, 10 do
		local number = self.rng:NextNumber(0.4, 0.95)
		local angle = self.rng:NextNumber(0, 2 * math.pi)
		local part2 = newPart(ctx.folder, {
			Name = "EruptRock", Color = color:Lerp(Color3.new(0, 0, 0), self.rng:NextNumber(0, 0.3)), Material = Enum.Material.Slate,
			Size = Vector3.new(number, number, number), CFrame = CFrame.new(
				mouth + Vector3.new(math.cos(angle), 0.5, math.sin(angle)) * 1.2
			),
		})
		self:_fling(
			part2,
			Vector3.new(math.cos(angle), 0, math.sin(angle)) * self.rng:NextNumber(6, 15)
				+ Vector3.yAxis * self.rng:NextNumber(24, 38)
		)
	end
end

function Legendary:_warning(pulseT: number, amount: number)
	local ctx, cfg = self.ctx, self.ctx.cfg
	local sfx = ctx.sfx
	if pulseT < cfg.RumbleStart or pulseT >= cfg.EggBurst then return end
	local t = seg(pulseT, cfg.RumbleStart, cfg.EggBurst - 0.38)

	if pulseT >= cfg.EggBurst - 0.38 then
		if not self.silent then
			self.silent = true
			for _, v in ipairs({ self.rumble, self.hum, self.spearHum }) do
				sfx:Fade(v, 0.06)
			end
			self.rumble, self.hum, self.spearHum = nil, nil, nil
			for _, v in ipairs(sfx.live) do
				if v.Parent then sfx:Fade(v, 0.08) end
			end
		end
		return
	end
	self:_once("rumble", true, function()
		self.rumble = sfx:Play("rumble", { loop = true, vol = 0.15 })
	end)
	if self.rumble then self.rumble.Volume = 0.15 + 0.55 * t end
	self:_once("hum", cfg.GlowStart <= pulseT, function()
		self.hum = sfx:Play("hum", { loop = true, vol = 0.05 })
		sfx:Ramp(self.hum, 0.36, 2.5)
	end)
	self:_once("charge", cfg.Pull3 <= pulseT, function()
		sfx:Play("charge")
		sfx:Play("stingRise")
	end)
	ctx.cam:Shake(0.015 + 0.1 * t * t, 0.2)
	if cfg.GlowStart <= pulseT and self.nextPulse <= pulseT then
		self.nextPulse = pulseT + lerp(0.95, 0.34, t)
		self.pulseT = pulseT
		self:_ring(self.mouth, lerp(5, 11, t), self.gold, 0.45, true)
		if t > 0.25 then sfx:Play("pulse", { vol = 0.12 + 0.18 * t }) end
	end
	local ground = ctx.ground
	if ground and ground.light then
		local v = if self.pulseT then math.exp(-(pulseT - self.pulseT) * 6) else 0
		ground.light.Brightness = ground.light.Brightness * (v * 1.6 + 1) + 3 * t
		ground.light.Range = 14 + 10 * t
		if ground.glowPlate then
			ground.glowPlate.Transparency = math.max(0, ground.glowPlate.Transparency - v * 0.35)
		end
	end

	if pulseT >= cfg.GlowStart + 0.3 and self.nextArc <= pulseT then
		self.nextArc = pulseT + lerp(0.75, 0.22, t) * self.rng:NextNumber(0.7, 1.3)
		self:_arc(pulseT)
	end
	self:_once(
		"dust1",
		pulseT >= cfg.CrackStart + 0.2,
		function() self:_dustAt(self.mouth + Vector3.new(1.5, 0, 0.8), 8, 1.3) end
	)
	self:_once(
		"dust2",
		pulseT >= cfg.Notice + 0.3,
		function() self:_dustAt(self.mouth - Vector3.new(1.2, 0, 1.6), 10, 1.5) end
	)
	self:_once("dust3", pulseT >= cfg.Pull3 + 0.3, function() self:_dustAt(self.mouth, 14, 2) end)
	self:_once("rocks", pulseT >= cfg.Notice + 0.3, function() self:_spawnRocks() end)
	for _, rock in ipairs(self.rocks) do
		rock.t0 += amount
		local v = rock.t0 / 0.9
		local product = smooth(v) * rock.h
		rock.part.CFrame = CFrame.new(rock.base + Vector3.yAxis * (product + math.sin(pulseT * 3 + rock.ph) * 0.12))
			* CFrame.Angles(rock.spin.X * pulseT, rock.spin.Y * pulseT, rock.spin.Z * pulseT)
	end
end

local list = { "?", "#", "@", "$", "%", "?", "#" }

local function oddsGlide(odds, gT: number)
	local grad, gpal = odds.grad, odds.gpal
	if not grad or not gpal then return end
	if gT - (odds.gT or -1) < 1 / 30 then return end
	odds.gT = gT
	local len = #gpal
	local colorSequenceKeypoints = {}
	for i = 0, 10 do
		local time = i / 10
		local product = (time * 1.5 - gT * 0.55) % 1 * len
		local rounded = math.floor(product)
		local entry = gpal[rounded % len + 1]
		local entry2 = gpal[(rounded + 1) % len + 1]
		local alpha = product - rounded
		alpha = alpha * alpha * (3 - alpha * 2)
		colorSequenceKeypoints[i + 1] = ColorSequenceKeypoint.new(time, entry:Lerp(entry2, alpha))
	end
	grad.Color = ColorSequence.new(colorSequenceKeypoints)
end
Legendary._oddsGlide = oddsGlide

function Legendary:_countOdds(p: number)
	local odds = self.odds
	local startT = odds.startT
	local v = (p - startT) / 0.2
	local smoothed = smooth(v)
	odds.num.TextTransparency, odds.numS.Transparency = 1 - smoothed, 1 - smoothed
	odds.cap.TextTransparency, odds.capS.Transparency = 1 - smoothed * 0.15, 1 - smoothed * 0.15
	if smoothed <= 0 then return end
	odds.cap.Text = ""
	odds.root.Rotation = math.sin(p * 1.7) * 2
	if not odds.N then
		odds.num.Text = "1 IN ???"
	elseif odds.lockAt <= p then
		self:_lockOdds(p)
	else
		local silent = self.silent or self:_tickInterval(p) == nil
		if not silent and (odds.next or 0) <= p then
			local clamp01_2 = clamp01((p - startT) / math.max(0.1, odds.lockAt - startT))
			local lerped = lerp(0.38, 0.045, math.min(1, clamp01_2 * 3.2) ^ 0.7)
			local v2 = math.log(math.max(1, odds.shown or 1))
			local v3 = (math.log(math.max(1, odds.N)) - v2) * lerped / math.max(0.2, odds.lockAt - p) * 1.15
			local value = if odds.shown then math.max(odds.shown + 1, math.floor(math.exp(v2 + v3))) else 1
			local shown = if odds.N > 1 then math.clamp(value, 1, math.max(1, math.floor(odds.N) - 1)) else 1
			odds.next = p + lerped
			if shown ~= odds.shown then
				odds.shown = shown
				odds.num.Text = "1 IN " .. commas(shown)
				odds.pop = p
				if p - (odds.lastTick or -1) >= 0.06 then
					RarityReveal.Sfx("CineTick", 0.3 + 0.2 * clamp01_2, 0.85 + 0.85 * clamp01_2)
					odds.lastTick = p
				end
			end
		end
		local v2 = math.exp(-(p - (odds.pop or -10)) * 10)
		odds.scale.Scale = (self.ctx.uiScale or 1) * (v2 * 0.1 + 0.9)
		if odds.grad then
			odds.num.TextColor3 = white
			oddsGlide(odds, p)
		else
			odds.num.TextColor3 = (odds.baseCol or self.gold):Lerp(white, v2 * 0.55)
		end
	end
end

function Legendary:_tickInterval(p: number)
	local cfg = self.ctx.cfg
	local odds = self.odds
	local v, v2 = cfg.EggBurst - 0.38, cfg.EggBurst + 0.3
	if v <= p and v2 > p then return nil end
	if v > p then
		local result = seg(p, cfg.OddsTease, v)
		return lerp(0.26, 0.05, result ^ 1.25)
	end
	local result = seg(p, v2, odds.lockAt)
	return lerp(0.07, 0.2, result ^ 1.4)
end

function Legendary:_oddsString(): string
	local odds = self.odds
	local texts = {}
	for i = 1, #odds.plain do
		if i <= odds.revealed then
			table.insert(texts, '<font color="' .. "#FFE7A0" .. '">' .. odds.plain:sub(i, i) .. "</font>")
		else
			local v
			if i < #odds.plain and self.rng:NextNumber() < 0.38 then
				v = tostring(self.rng:NextInteger(if i == 1 then 1 else 0, 9))
			else
				v = list[self.rng:NextInteger(1, #list)]
			end
			table.insert(texts, '<font color="' .. "#E0902C" .. '">' .. v .. "</font>")
		end
	end
	return table.concat(texts)
end

function Legendary:_oddsTease(p: number)
	local cfg = self.ctx.cfg
	local odds = self.odds
	if not odds or not odds.root.Parent then return end
	if odds.locked then
		if odds.root:GetAttribute("Claimed") then return end
		local difference = p - odds.lockT
		local remaining
		if self.reveal and self.reveal.cardHandle then
			remaining = 1
		else
			remaining = 1 - smooth((difference - 1.8) / 0.4)
		end
		odds.num.TextTransparency, odds.numS.Transparency = 1 - remaining, 1 - remaining
		odds.cap.TextTransparency, odds.capS.Transparency = 1 - remaining, 1 - remaining
		if odds.grad then
			odds.num.TextColor3 = white
			oddsGlide(odds, p)
			odds.root.Rotation = math.sin(p * 1.7) * 2
		else
			odds.num.TextColor3 = white:Lerp(self.gold, smooth(difference / 0.35))
		end
		odds.scale.Scale = (self.ctx.uiScale or 1)
			* ((self.reveal and self.reveal.cardHandle and 0.8 or 0.9) + math.exp(-difference * 7) * 0.4)
		if remaining <= 0 then odds.root.Visible = false end
		return
	end
	if odds.countUp then return self:_countOdds(p) end
	local v = (p - cfg.OddsTease) / 0.3
	local smoothed = smooth(v)
	odds.num.TextTransparency, odds.numS.Transparency = 1 - smoothed, 1 - smoothed
	odds.cap.TextTransparency, odds.capS.Transparency = 1 - smoothed * 0.15, 1 - smoothed * 0.15
	if smoothed <= 0 then return end
	odds.cap.Text = "CALCULATING" .. string.rep(".", math.floor(p * 3) % 3 + 1)
	if not odds.plain then
		odds.num.Text = "1 IN ???"
		return
	end
	if odds.lockAt <= p then
		self:_lockOdds(p)
		return
	end
	local result = self:_tickInterval(p)
	if result and odds.next <= p then
		odds.next = p + result

		local flag = false
		if
			odds.revealed < #odds.plain - 1
			and odds.reveals[odds.revealed + 1]
			and odds.reveals[odds.revealed + 1] <= p
		then
			odds.revealed += 1
			flag = true
			odds.pop = p
		end
		odds.num.Text = "1 IN " .. self:_oddsString()
		local clamp01_2 = clamp01((p - cfg.OddsTease) / (odds.lockAt - cfg.OddsTease))
		if flag then
			RarityReveal.Sfx("CineTick", 0.55 + 0.15 * clamp01_2, 1.1 + 0.6 * clamp01_2)
		elseif p - (odds.lastTick or -1) >= 0.028 then
			RarityReveal.Sfx("CineTick", 0.3 + 0.16 * clamp01_2, 0.9 + 0.75 * clamp01_2)
		end
		odds.lastTick = p
	end
	local v2 = math.exp(-(p - odds.pop) * 9)
	odds.scale.Scale = (self.ctx.uiScale or 1) * (v2 * 0.14 + 0.9)
	odds.num.TextColor3 = self.gold:Lerp(white, v2 * 0.6)
end

function Legendary:_lockOdds(lockT: number)
	local odds = self.odds
	if not odds or odds.locked then return end
	odds.locked = true
	odds.lockT = lockT
	if odds.str then
		odds.num.Text = "1 IN " .. odds.str
		odds.cap.Text = RarityRatingConfig.CaptionFor(self.ctx and self.ctx.hatch)
		odds.cap.TextColor3 = self.gold

		RarityReveal.Sfx(
			odds.tier >= 5 and "CineExplosionHeavy" or odds.tier >= 3 and "CineExplosion" or "TrainHit",
			0.42,
			1.05
		)
		RarityReveal.Sfx("CineTick", 0.6, 1.9)
		task.delay(0.08, function()
			if odds.num.Parent then RarityReveal.Sweep(odds.num, nil, 0.45) end
		end)
		self:_screenFlash(0.28, 0.4)
	else
		odds.root.Visible = false
	end
	odds.num.TextColor3 = white
end

function Legendary:_floorGuard()
	local actor = self.ctx.actor
	local minValue = math.huge
	for _, v in ipairs({ "Left", "Right" }) do
		local entry = actor.cf[v .. "Foot"]
		local part = actor.parts[v .. "Foot"]
		if not entry or not part then
			continue
		end
		local halfSize = part.Size / 2
		local v2 = math.huge
		for _, v3 in ipairs({ -1, 1 }) do
			for _, v4 in ipairs({ -1, 1 }) do
				v2 = math.min(
					v2,
					(entry * Vector3.new(halfSize.X * v3, -halfSize.Y, halfSize.Z * v4)).Y,
					(entry * Vector3.new(halfSize.X * v3, halfSize.Y, halfSize.Z * v4)).Y
				)
			end
		end
		minValue = math.min(minValue, v2 - self:_groundY(entry.Position))
	end

	if minValue < 0 and minValue > -4 then actor:Lift(-minValue) end
end

function Legendary:_stuckSpear(p: number, degrees: number, p2: number, p3: number)
	local vector3 = Vector3.new(self.H0.Position.X, self.gy, self.H0.Position.Z)
	local cross = Vector3.yAxis:Cross(self.away)
	local unit = Vector3.yAxis:Cross(cross).Unit
	local product = Vector3.new(math.sin(p2 * 63), math.sin(p2 * 51) * 0.4, math.cos(p2 * 57)) * p3
	local sum = math.rad(degrees) + p3 * 1.4 * math.sin(p2 * 58)
	local cframe = CFrame.new(vector3)
		* CFrame.fromAxisAngle(cross, sum)
		* CFrame.fromAxisAngle(unit, p3 * 1.1 * math.cos(p2 * 47))
		* CFrame.new(-vector3)
	return cframe * (self.H0 + self.outAxis * p + product)
end

function Legendary:_actor(p: number)
	local ctx = self.ctx
	local actor, spear, cfg, sfx = ctx.actor, ctx.spear, ctx.cfg, ctx.sfx
	local faceIn, sideR = self.faceIn, self.sideR
	local difference = -faceIn * 0.5 + sideR * 0.85 - Vector3.new(0, 0.25, 0)
	local difference2 = -faceIn * 0.5 - sideR * 0.85 - Vector3.new(0, 0.25, 0)
	local h0 = self.H0
	local flag = false
	local flag2 = false
	local clamped = math.clamp(p - (self.lastT or p), 0, 0.1)
	self.lastT = p
	local position = self.H0.Position + self.gripOff
	local sum = self.mouth + Vector3.new(0, 0.3, 0)

	if p < cfg.JumpStart then
		return
	elseif p < cfg.Land then
		if actor.hidden then actor:Show() end
		self:_once("jump", true, function() sfx:Play("jump") end)
		self:_once("cloth1", p >= cfg.JumpStart + 0.3, function() sfx:Play("cloth") end)
		local alpha = seg(p, cfg.JumpStart, cfg.Land)
		local position2 = self:_rootAt(self.Pl, faceIn, 0).Position
		local vector3 = Vector3.new(self.Ps.X, position2.Y + 5, self.Ps.Z)
		local position3 = vector3:Lerp(position2, alpha) + Vector3.yAxis * (19.2 * alpha * (1 - alpha))
		actor:SetPose(
			CFrame.lookAt(position3, position3 + faceIn) * CFrame.Angles(math.rad(-10 * (1 - alpha)), 0, 0),
			blend(v.tuck, v.reachAir, smooth((alpha - 0.4) / 0.55))
		)
		self:_look(position, 0.4 + 0.6 * smooth(alpha), clamped)
	elseif p < cfg.StepStart then
		local result = seg(p, cfg.Land, cfg.RecoverEnd)
		local v2
		if result < 0.25 then
			v2 = 0.95 * smooth(result / 0.25)
		else
			v2 = 0.95 - 0.8 * smooth((result - 0.25) / 0.75)
		end
		actor:SetPose(self:_rootAt(self.Pl, faceIn, v2), blend(v.landCrouch, v.ready, smooth((result - 0.3) / 0.7)))
		self:_look(position, 1, clamped)
		local stance, v3 = self:_stance(self.Pl, faceIn, 1.35, 0.25)
		local v4 = (p - cfg.Land) / 0.06
		self:_feet(stance, v3, faceIn, smooth(v4))
		self:_once("land", true, function()
			sfx:Play("land")
			sfx:Play("landThud")
			self:_dustAt(self.Pl, 16, 1.8)
			self:_ringAt(self.Pl, 6)
			ctx.cam:Shake(0.13, 0.3)
		end)
	elseif p < cfg.ReachStart then
		local result = seg(p, cfg.StepStart, cfg.StepEnd)
		actor:SetPose(
			self:_rootAt(self.Pl:Lerp(self.Pg, smooth(result)), faceIn, math.sin(2 * math.pi * result) * 0.05 + 0.15),
			v.ready
		)
		self:_look(position, 1, clamped)
		local stance, v2 = self:_stance(self.Pl, faceIn, 1.35, 0.25)
		local stance2, v3 = self:_stance(self.Pg, faceIn, 1.5, 0.45)
		self:_feet(
			self._stepFoot(stance, stance2, result * 2, 0.35),
			self._stepFoot(v2, v3, result * 2 - 1, 0.35),
			faceIn,
			1
		)
		self:_once("step1", result > 0.2, function() sfx:Play("step") end)
		self:_once("step2", result > 0.7, function() sfx:Play("step") end)
	elseif p < cfg.EggBurst then
		local result, result2 = 1.5, 0.45
		local _reach = v.reach
		local v2
		local _cg = self.cg
		local v3
		local v4 = 0
		local v5 = 0
		local v6 = 0
		local v7 = 1
		local result3 = 1
		local currentPosition, z = position, 0
		if p < cfg.Pull1 then
			local result4 = seg(p, cfg.ReachStart, cfg.Grab)
			v2 = blend(v.ready, v.reach, smooth(result4))
			v3 = lerp(0.15, self.cg, smooth(result4))
			local v8 = result4 * 1.25
			result3 = smooth(v8)

			local v9 = (result4 - 0.15) / 0.85
			v7 = smooth(v9)

			self:_once("cloth2", result4 > 0.1, function() sfx:Play("cloth") end)
			self:_once("grip", cfg.Grab <= p, function() sfx:Play("grip") end)
		elseif p < cfg.Pull1Fail then
			local result4 = seg(p, cfg.Pull1, cfg.Pull1Peak)
			v2 = blend(v.reach, v.tug, smooth(result4))
			v3 = self.cg + 0.05 * smooth(result4)
			v4 = 0.06 * smooth(result4)
			v5 = 2 * smooth(result4)
			v6 = 0.008 * smooth(result4)
			z = 0.08 * smooth(result4)
			self:_once("creak1", true, function() sfx:Play("creak") end)
		elseif p < cfg.Regrip then
			local result4 = seg(p, cfg.Pull1Fail, cfg.Regrip)
			local product = math.exp(-result4 * 7) * math.sin(result4 * 26)
			v2 = blend(v.recoil, v.brace, smooth(result4))
			v3 = self.cg + 0.06 - 0.04 * result4
			v4 = 0.06 * (1 - smooth(result4 * 4)) + product * 0.02
			v5 = 2 * (1 - smooth(result4 * 3)) - product * 2
			z = math.exp(-result4 * 6) * -0.22
			self:_once("snap1", true, function()
				sfx:Play("snapBack")
				sfx:Play("clunk")
				self:_dustAt(self.ctx.G, 6, 0.9)
				ctx.cam:Shake(0.08, 0.22)
			end)
		elseif p < cfg.Pull2Slip then
			local result4 = seg(p, cfg.Pull2, cfg.Pull2 + 0.22)
			local smoothed = smooth(result4)
			local result5 = seg(p, cfg.Pull2 + 0.15, cfg.Pull2Peak)
			result = lerp(1.5, 2.15, smoothed)
			result2 = lerp(0.45, 0.95, smoothed)
			v2 = blend(blend(v.brace, v.plant, smoothed), v.heaveAll, smooth(result5))
			local smoothed2 = smooth(result5)
			v2.Waist = (v2.Waist or identity) * Euler(math.sin(p * 47) * 3.5 * smoothed2)
			v2.Root = (v2.Root or identity) * Euler(math.sin(p * 39) * 1.6 * smoothed2)
			v2.Neck = (v2.Neck or identity) * Euler(math.sin(p * 43) * 2 * smoothed2)
			v3 = self.cg + 0.12 * smoothed + 0.28 * smooth(result5) + math.sin(p * 31) * 0.04 * smoothed2
			v4 = 0.04 + math.abs(math.sin(p * 13)) * 0.04 * smoothed2
			v5 = 3 * smooth(result5)
			v6 = 0.01 + 0.085 * smoothed2
			z = 0.3 * smooth(result5)
			self:_once("plant2", true, function()
				sfx:Play("stomp")
				self:_dustAt(self.Pg, 6, 1)
			end)
			self:_once("grind2", p >= cfg.Pull2 + 0.2, function() sfx:Play("grind") end)
			if smoothed2 > 0.3 and (self.nextRattle or 0) <= p then
				self.nextRattle = p + self.rng:NextNumber(0.09, 0.15)
				sfx:Play("rattle", { vol = 0.18 + 0.22 * smoothed2 })
			end
		elseif p < cfg.Pull3 then
			local result4 = seg(p, cfg.Pull2Slip, cfg.Notice)
			local result5 = seg(p, cfg.Notice, cfg.Notice + 0.35)
			result = 2.15
			result2 = 0.95
			v2 = blend(v.heaveAll, v.brace, smooth(result4))
			if cfg.Notice <= p then
				v2 = blend(v.brace, v.startle, smooth(result5))
			end

			v3 = self.cg + 0.4 - 0.25 * smooth(result4) - 0.15 * smooth(result5)
			v4 = lerp(0.06, 0.02, smooth(result4))

			v6 = 0.012
			z = lerp(0.3, -0.05, smooth(result4)) - 0.12 * smooth(result5)
			v7 = 1 - smooth(result5)
			local sum2 = self.mouth + self.ctx.right * 2.5 * math.sin((p - cfg.Notice) * 2.4) + Vector3.new(0, 0.2, 0)
			currentPosition = if p < cfg.Notice then position elseif p < cfg.Notice + 0.55 then sum else sum2
			self:_once("slip2", true, function()
				sfx:Play("slip")
				sfx:Play("clunk", { speed = 0.7 })
				ctx.cam:Shake(0.07, 0.25)
			end)
			self:_once("notice", cfg.Notice <= p, function()
				sfx:Play("crackBig", { speed = 0.75 })
				sfx:Play("debrisRoll")
				ctx.cam:Shake(0.1, 0.35)
			end)
		elseif p < cfg.EggBurst - 0.38 then
			local result4 = seg(p, cfg.Pull3, cfg.Pull3Peak)
			result = 2
			result2 = 0.8
			v2 = blend(v.braceLow, v.heave, smooth(result4))
			v2.Waist = (v2.Waist or identity) * Euler(math.sin(p * 53) * 3)
			v3 = self.cg + 0.25 * smooth(result4)
			v4 = 0.04 + 0.1 * smooth(result4)
			v5 = 2 + 4 * smooth(result4)
			v6 = 0.03 + 0.05 * smooth(result4)
			z = 0.25 * smooth(result4)
			local result5 = seg(p, cfg.Pull3, cfg.Pull3 + 0.25)
			v7 = smooth(result5)

			currentPosition = if math.sin(p * 6) > 0.3 then sum else position
			self:_once("strain3", true, function() sfx:Play("grind", { speed = 0.7, vol = 0.5 }) end)
		else
			result = 2
			result2 = 0.8
			v2 = v.stare
			v3 = self.cg + 0.15
			v4 = 0.1
			v5 = 4
			v6 = 0
			v7 = 1
			currentPosition = sum
		end
		h0 = self:_stuckSpear(v4, v5, p, v6)
		self.spearNow = h0
		local stance, v8 = self:_stance(self.Pg, faceIn, result, result2)
		local position2 = h0.Position
			+ h0.Rotation:VectorToWorldSpace(self.H0.Rotation:VectorToObjectSpace(self.gripOff))
		local difference3 = position2
			- (h0.Rotation * self.H0.Rotation:Inverse()):VectorToWorldSpace(self.outAxis) * 0.62
		self:_solveGrab(
			self:_rootAt(self.Pg, faceIn, v3) * CFrame.new(0, 0, z),
			v2,
			stance,
			v8,
			position2,
			difference3,
			difference,
			difference2,
			result3,
			v7,
			self:_lookStep(currentPosition, 1, clamped)
		)
		flag2 = true
	elseif p < cfg.KnockLand then
		flag = true
		self.spearGone = true
		local result = seg(p, cfg.EggBurst, cfg.KnockLand)
		local position2 = self:_rootAt(self.Pg, faceIn, self.cg).Position
		local position3 = self:_rootAt(self.Pk, faceIn, 0.75).Position
		local position4 = position2:Lerp(position3, 1 - (1 - result) ^ 2)
			+ Vector3.yAxis * (math.sin(math.pi * result) * 2.6)
		local v2 = math.sin(math.pi * math.min(result * 1.2, 1)) * math.rad(42)
		local cframe = CFrame.lookAt(Vector3.zero, faceIn)
		local rotation = cframe.Rotation
		actor:SetPose(CFrame.new(position4) * CFrame.fromAxisAngle(sideR, v2) * rotation, v.blasted)
		self:_look(self.mouth + Vector3.new(0, 4, 0), 0.7, clamped)
		self:_once("blast", true, function()
			sfx:Play("blast")
			sfx:Play("cloth")
		end)
	elseif p < cfg.SkidEnd then
		flag = true
		local t = seg(p, cfg.KnockLand, cfg.SkidEnd)
		local lerped = self.Pk:Lerp(self.Pskid, 1 - (1 - t) ^ 2)
		actor:SetPose(self:_rootAt(lerped, faceIn, lerp(0.95, 0.7, t)), v.skid)
		self:_look(self.mouth + Vector3.new(0, 6, 0), 1, clamped)
		local stance, v2 = self:_stance(lerped, faceIn, 1.6, 0.55)
		self:_feet(stance, v2, faceIn, 1)
		self:_once("skid", true, function()
			sfx:Play("skid")
			sfx:Play("landThud")
			self:_dustAt(self.Pk, 14, 1.6)
			ctx.cam:Shake(0.1, 0.25)
		end)
		self:_once("skidDust", t > 0.5, function() self:_dustAt(lerped, 8, 1.2) end)
	elseif p < cfg.LeapStart then
		flag = true
		local result = seg(p, cfg.SkidEnd, cfg.LeapStart)
		actor:SetPose(
			self:_rootAt(self.Pskid, faceIn, lerp(0.7, 1.05, smooth(result))),
			blend(v.skid, v.leapCrouch, smooth(result))
		)
		self:_look(self.mouth + Vector3.new(0, 7, 0), 1, clamped)
		local stance, v2 = self:_stance(self.Pskid, faceIn, 1.6, 0.55)
		self:_feet(stance, v2, faceIn, 1)
	elseif self.exited then
		if not actor.hidden then actor:Hide() end
		if spear then spear:SetVisible(false) end
		return
	else
		flag = true
		local ratio = (p - cfg.LeapStart) / cfg.LeapDur
		local position2 = self:_rootAt(self.Pskid, faceIn, 1.05).Position
		local v2 = if ratio <= 1 then 22 * ratio * (1 - 0.3 * ratio) else 15.399999999999999 + 12 * (ratio - 1)
		local position3 = position2 + self.leapDir * (11 * ratio) + Vector3.yAxis * v2
		local ry = math.rad(200) * smooth(ratio / 0.9)
		local cframe = CFrame.lookAt(Vector3.zero, faceIn)
		local rotation = cframe.Rotation
		actor:SetPose(
			CFrame.new(position3)
				* CFrame.Angles(0, ry, 0)
				* CFrame.fromAxisAngle(sideR, math.rad(-20) * smooth(ratio / 0.3))
				* rotation,
			blend(v.leapCrouch, v.leap, smooth(ratio / 0.25))
		)
		local v3 = ratio / 0.18
		local remaining = 1 - smooth(v3)
		if remaining > 0 then
			local stance, v4 = self:_stance(self.Pskid, faceIn, 1.6, 0.55)
			self:_feet(stance, v4, faceIn, remaining)
		end
		self:_once("leap", true, function()
			sfx:Play("leap")
			sfx:Play("crackle", { vol = 0.45 })
			sfx:Play("flip")
			self:_dustAt(self.Pskid, 14, 1.6)
			self:_ring(self.Pskid, 8, self.gold, 0.4, true)
			self:_sparks(self.Pskid + Vector3.new(0, 0.3, 0), 30, 14, 0.35)
			ctx.cam:Shake(0.1, 0.25)
			for _, bolt in ipairs(self.bolts) do
				if p >= bolt.untilT then
					bolt.p0 = Vector3.new(self.Pskid.X, self.gy + 0.1, self.Pskid.Z)
					bolt.p1 = bolt.p0 + Vector3.new(0, 5, 0) + self.leapDir * 2
					bolt.untilT, bolt.nextJag, bolt.big = p + 0.2, 0, false
					return
				end
			end
		end)
		if ratio > 1 and (self:_offScreen() or p > cfg.LeapStart + 3) then self.exited = true end
	end

	self:_floorGuard()
	actor:Commit()
	if spear then
		if flag2 then
			self.contact = actor:PartCF("RightHand"):Inverse() * h0
			self.pullCF = h0
		end
		if flag then
			local cframe = actor:PartCF("RightHand")
			if not self.contact then
				self.contact = cframe:Inverse() * (self.pullCF or spear:HandleCF())
			end
			if not self.contactT then self.contactT = p end
			local v2 = (p - self.contactT) / 0.5
			local alpha = smooth(v2)
			spear:SetHandle(cframe * self.contact:Lerp(self.grip, alpha))
		else
			spear:SetHandle(h0)
		end
	end
end

function Legendary._stepFoot(vector3: Vector3, vector3_2: Vector3, value: number, dt: number)
	return vector3:Lerp(vector3_2, smooth(value)) + Vector3.yAxis * math.sin(math.pi * clamp01(value)) * dt
end

function Legendary:_egg(flashT: number, _: number)
	local egg = self.ctx.egg
	local cfg = self.ctx.cfg
	local sfx = self.ctx.sfx
	if not egg or egg.broken then return self.eggPos, nil end
	local h = egg.h
	local sum = self.bottom + Vector3.yAxis * (h / 2 + 0.1)
	local sum2 = self.mouth + Vector3.yAxis * (h * 0.5 - h * 0.42)
	local sum3 = self.mouth + Vector3.new(0, 14, 0)
	local sum4 = self.mouth + Vector3.new(0, 7.4, 0)
	local position, cframe

	if flashT < cfg.EggPeek then
		position = sum
		cframe = CFrame.identity
	elseif flashT < cfg.EggBurst then
		local result = seg(flashT, cfg.EggPeek, cfg.EggBurst - 0.38)
		local v = if self.silent then 0 else math.max(0, math.sin(result * math.pi * 4)) ^ 3
		position = sum:Lerp(sum2, smooth(result)) + Vector3.new(0, 0.25, 0) * v
		local v2 = if self.silent then 0.3 else 1
		cframe = CFrame.Angles(
			math.sin(flashT * 27) * math.rad(5) * result * v2,
			0,
			math.sin(flashT * 21) * math.rad(7) * result * v2
		)
		local rounded = math.floor(result * 4)
		self:_once("surge" .. rounded, not self.silent, function()
			self.ctx.cam:Shake(rounded * 0.035 + 0.06, 0.25)
			if rounded >= 1 then
				sfx:Play("clunk", { speed = rounded * 0.05 + 0.55, vol = rounded * 0.06 + 0.35 })
			end
		end)
		egg:SetGlow(4 + 5 * result)
	elseif flashT < cfg.EggApex then
		local result = seg(flashT, cfg.EggBurst, cfg.EggApex)
		local alpha = 1 - (1 - result) ^ 4
		position = sum2:Lerp(sum3, alpha)
		cframe = CFrame.Angles(
			math.sin(math.pi * result) * math.rad(18),
			6 * math.pi * alpha,
			math.sin(2 * math.pi * result) * math.rad(8)
		)
		self:_once("erupt", true, function()
			self:_erupt(flashT)
			egg:SetTrail(60)
			egg:SetGlow(9)
		end)
	elseif flashT < cfg.Hatch then
		local result = seg(flashT, cfg.EggApex, cfg.EggHover)
		local alpha = 1 + 2.2 * (result - 1) ^ 3 + 1.2 * (result - 1) ^ 2
		position = sum3:Lerp(sum4, alpha)
			+ Vector3.new(0, 0.16, 0) * math.sin((flashT - cfg.EggApex) * 2.2) * smooth(result)
		local maxValue = 0
		for i, crack in ipairs(cfg.Cracks) do
			if crack <= flashT then
				maxValue = math.max(maxValue, math.exp(-(flashT - crack) * 7) * (0.7 + i * 0.3))
			end
			self:_once("crack" .. i, crack <= flashT, function()
				sfx:Play("eggCrack" .. i)
				sfx:Play("zap", { vol = 0.3 })
				egg:Crack(i, self.ctx.cam.cam.CFrame.Position)
				egg:SetGlow(5 + 1.5 * i)
				self.ctx.cam:Shake(0.05 + 0.03 * i, 0.25)
				self:_eggArc(flashT, position, 0.18)
				self:_eggArc(flashT, position, 0.18)
			end)
		end
		if (self.nextEggArc or 0) <= flashT then
			self.nextEggArc = flashT + self.rng:NextNumber(0.2, 0.45)
			self:_eggArc(flashT, position, 0.13)
		end
		cframe = CFrame.Angles(
			maxValue * math.rad(10) * math.sin(flashT * 40),
			6 * math.pi + (flashT - cfg.EggApex) * 0.9,
			maxValue * math.rad(8) * math.cos(flashT * 37)
		)
		egg:SetTrail(if flashT < cfg.EggHover then 26 else 6)
	else
		self:_once("hatch", true, function()
			self.eggPos = egg.center and egg.center.Position or sum4
			egg:Break()
			self.ctx.cam:Shake(0.14, 0.4)
			self:_ring(self.eggPos, 16, self.gold, 0.5, true, self.eggPos.Y - 0.1)
			self:_eggArc(flashT, self.eggPos, 0.2)
			self:_eggArc(flashT, self.eggPos, 0.2)
			self:_eggArc(flashT, self.eggPos, 0.2)
			self:_startReveal(false)
		end)
		return self.eggPos, nil
	end
	egg:Place(CFrame.new(position) * cframe)
	return position, position.Y + h / 2
end

function Legendary:_eggArc(flashT: number, vector3: Vector3, p: number)
	for _, bolt in ipairs(self.bolts) do
		if bolt.untilT <= flashT then
			local v = (self.ctx.egg and self.ctx.egg.w or 3) * 0.55
			local unit = Vector3.new(
				self.rng:NextNumber(-1, 1),
				self.rng:NextNumber(-0.6, 1),
				self.rng:NextNumber(-1, 1)
			).Unit
			bolt.p0 = vector3 + unit * v
			bolt.p1 = vector3
				+ (
					unit
					+ Vector3.new(self.rng:NextNumber(-1, 1), self.rng:NextNumber(-1, 1), self.rng:NextNumber(-1, 1))
						* 0.8
				).Unit
					* v
					* self.rng:NextNumber(1.4, 2.4)
			bolt.untilT, bolt.nextJag, bolt.big = flashT + p, 0, false
			return
		end
	end
end

function Legendary:_startReveal(instant: boolean)
	if self.reveal then return end
	local ctx = self.ctx
	self.reveal = CineReveal.new({
		hatch = ctx.hatch, from = self.eggPos or self.mouth + Vector3.new(0, 6.3, 0), stand = self.stand, fwd = ctx.fwd,
		folder = ctx.folder, gui = ctx.gui, sfx = ctx.sfx, style = ctx.style, instant = instant, uiScale = ctx.uiScale, staticOdds = true,
		oddsDelay = (ctx.cfg.OddsLockDelay or 0.6) + 0.15,

		oddsExternal = not instant and self.odds ~= nil and self.odds.plain ~= nil,
	})
	if not instant and self.odds and self.odds.root and self.odds.root.Parent then
		local uiScale = ctx.uiScale or 1
		TweenService:Create(self.odds.root, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, 0, 0.09, math.floor(82 * uiScale)),
		}):Play()
	end
end

function Legendary:_shots(p: number, egg: Vector3?)
	local ctx = self.ctx
	local cfg, g, fwd, right = ctx.cfg, ctx.G, ctx.fwd, ctx.right
	local actor = ctx.actor
	local v = actor and actor.cf and actor.cf.UpperTorso and not actor.hidden
	local v2 = if v then actor.cf.UpperTorso.Position else Vector3.new(self.Pl.X, self.gy + 3, self.Pl.Z)
	local v3 = if v and actor.cf.RightHand
		then actor.cf.RightHand.Position:Lerp(actor.cf.LeftHand.Position, 0.5)
		else self.H0.Position
	local lerped = self.H0.Position:Lerp(g, 0.35)
	local v4 = egg or self.mouth + Vector3.new(0, 2, 0)
	local mouth = self.mouth
	local function around(vector3: Vector3, p: number, p2: number, p3: number)
		return vector3 + CFrame.fromAxisAngle(Vector3.yAxis, p) * -fwd * p2 + Vector3.yAxis * p3
	end
	local function u(a, b)
		local result = seg(p, a, b)
		return smooth(result)
	end
	local list = {
		{
			at = 0,
			blend = 0.5,
			fn = function()
				local t = u(0, cfg.JumpStart + 0.35)
				local lerped2 = lerped:Lerp(lerped + right * 2.5, t * 0.6)
				return around(lerped2, lerp(-0.45, -0.05, t), lerp(7.4, 6.2, t), lerp(2.4, 1.8, t)), lerped2, 62
			end,
		},
		{
			at = cfg.JumpStart + 0.1,
			blend = 0.4,
			fn = function()
				local t = u(cfg.JumpStart, cfg.StepStart)
				local lerped = Vector3.new(self.Pl.X, self.gy + 2.4, self.Pl.Z):Lerp(v2, 0.4)
				return around(lerped, lerp(-0.5, -0.38, t), lerp(13.5, 11, t), lerp(0.9, 1.3, t)), lerped, 62
			end,
		},
		{
			at = cfg.StepStart,
			blend = 0.55,
			fn = function()
				local t = u(cfg.StepStart, cfg.Pull2)
				local lerped = v3:Lerp(v2, 0.35)
				return around(lerped, lerp(-0.32, -0.18, t), lerp(7.2, 6.4, t), lerp(0.75, 0.55, t)), lerped, 50
			end,
		},
		{
			at = cfg.Pull2,
			blend = 0.45,
			fn = function()
				local t = u(cfg.Pull2, cfg.Pull2Slip)
				local difference = v2:Lerp(v3, 0.5) - Vector3.new(0, 0.3, 0)
				return around(difference, lerp(-0.2, -0.05, t), lerp(8.6, 7.6, t), lerp(0.2, 0.1, t)), difference, 52
			end,
		},
		{
			at = cfg.Notice - 0.05,
			blend = 0.55,
			fn = function()
				local t = u(cfg.Notice, cfg.Pull3)
				local lerpedMouth = mouth:Lerp(v2, 0.25)
				return around(lerpedMouth, lerp(-0.4, -0.15, t), lerp(10, 11.5, t), lerp(5.5, 7, t)), lerpedMouth, 58
			end,
		},
		{
			at = cfg.Pull3,
			blend = 0.5,
			fn = function()
				local t = u(cfg.Pull3, cfg.EggBurst)
				local vector = mouth:Lerp(v2, 0.4) + Vector3.new(0, 0.5, 0)
				return
					around(
						Vector3.new(vector.X, self.gy, vector.Z),
						lerp(-0.25, -0.12, t),
						lerp(12, 10.5, t),
						lerp(1.4, 1.1, t)
					),
					vector,
					56
			end,
		},
		{
			at = cfg.EggBurst - 0.02,
			blend = 0.25,
			fn = function()
				local t = u(cfg.EggBurst, cfg.EggHover)
				local alpha = if v and p < cfg.LeapStart + 0.2 then 0.1 * (1 - t) else 0
				local sum = v4:Lerp(mouth + Vector3.new(0, 1.2, 0), 0.22 * (1 - t)):Lerp(v2, alpha)
					+ Vector3.new(0, 0.6, 0) * t
				local sum2 = Vector3.new(mouth.X, self.gy, mouth.Z) + right * 1 + self.away * 1.2 * (1 - t)
				return around(sum2, lerp(-0.22, -0.1, t), lerp(16.5, 14, t), lerp(0.9, 2, t)), sum, 78 - 13 * t
			end,
		},
		{
			at = cfg.EggHover,
			blend = 0.8,
			fn = function()
				local t = u(cfg.EggHover, cfg.Hatch)
				return around(v4, lerp(-0.45, 0.35, t), lerp(10.5, 8, t), lerp(0.5, 1.2, t)), v4, 58
			end,
		},
	}
	local foundIndex = 1
	for i, item in ipairs(list) do
		if item.at <= p then foundIndex = i end
	end
	local item = list[foundIndex]
	local v5, v6, v7 = item.fn()
	local ratio = (p - item.at) / item.blend
	local alpha = smooth(ratio)
	if alpha < 1 then
		local v8, v9, v10

		if foundIndex > 1 then
			v8, v9, v10 = list[foundIndex - 1].fn()
		else
			v8 = self.entryPos
			v9 = self.entryLook
			v10 = self.entryFov
		end
		if v8 then
			v5 = v8:Lerp(v5, alpha)
			v6 = v9:Lerp(v6, alpha)
			v7 = lerp(v10, v7, alpha)
		end
	end
	return v5, v6, v7
end

function Legendary:Step(hsT: number, cam: number)
	local ctx = self.ctx
	local cfg = ctx.cfg
	if not self.entryPos then
		local cframe = ctx.cam.cam.CFrame
		self.entryPos, self.entryLook, self.entryFov = cframe.Position, cframe.Position + cframe.LookVector * 12, ctx.cam.cam.FieldOfView
	end

	local currentHsT = hsT
	if cfg.EggBurst <= hsT and not self.skipped then
		if not self.hsT then self.hsT = hsT end
		if hsT < self.hsT + 0.12 then
			self:_stepBolts(cfg.EggBurst - 0.001)
			return
		end
		currentHsT = hsT - 0.12
	end
	self:_stepDebris(cam)
	if self.skipped then
		self:_stepBolts(currentHsT)
		if not self.reveal then return end
		local v, v2 = self.reveal:Step(cam, ctx.cam.cam)
		if v and v2 then ctx.cam:Apply(v, v2, nil, cam, 12, self.gy + 0.8) end
		return
	end
	if ctx.actor then
		self:_actor(currentHsT)
	else
		self:_spearAlone(currentHsT)
	end
	self:_spearAwake(currentHsT, cam)
	self:_glyphsToGold(currentHsT)
	self:_atmosphere(currentHsT)
	self:_once("spearHum", currentHsT >= cfg.Pull1 + 0.1, function()
		self.spearHum = ctx.sfx:Play("spearHum", { loop = true, vol = 0.04 })
		ctx.sfx:Ramp(self.spearHum, 0.3, 3.5)
	end)
	if ctx.ground then
		ctx.ground:Update(currentHsT, cfg)
		if self.seams then
			for _, crack in ipairs(ctx.ground.cracks or {}) do
				crack.part.Transparency = 1
			end
		end
		self:_once("crack", currentHsT >= cfg.CrackStart, function()
			ctx.sfx:Play("crack")
			ctx.cam:Shake(0.06, 0.35)
		end)
		self:_once("shift", currentHsT >= cfg.ShiftStart, function()
			ctx.sfx:Play("shift")
			ctx.sfx:Play("debrisRoll")
		end)
	end
	self:_warning(currentHsT, cam)
	self:_oddsTease(currentHsT)
	local egg, v = self:_egg(currentHsT, cam)
	self:_ground(currentHsT, cam, v)
	self:_stepBolts(currentHsT)
	if ctx.egg then ctx.egg:StepShards(cam, self.gy) end
	if self.reveal then
		local v2, v3 = self.reveal:Step(cam, ctx.cam.cam)
		if v2 then ctx.cam:Apply(v2, v3, nil, cam, 5, self.gy + 0.8) end
		return
	end
	local shots, v2, v3 = self:_shots(currentHsT, egg)
	ctx.cam:Apply(shots, v2, v3, cam, 8, self.gy + 0.9)
end

function Legendary:Skip()
	if self.skipped then return end
	for _, list in ipairs({ self.bolts, self.strikes }) do
		for _, item in ipairs(list) do
			item.untilT = 0
			item.b:hide()
		end
	end
	for _, rock in ipairs(self.rocks) do
		rock.part:Destroy()
	end
	self.rocks = {}
	if self.odds then self.odds.root.Visible = false end
	self.rumble, self.hum, self.spearHum = nil, nil, nil
	if self.cc then
		TweenService:Create(self.cc, TweenInfo.new(0.4), {
			Brightness = 0,
			Contrast = 0,
			Saturation = 0,
			TintColor = white,
		}):Play()
	end
	Common.Skip(self)
end

function Legendary:Destroy()
	if self.boltHost then self.boltHost:Destroy() end
	if self.flashPart then self.flashPart:Destroy() end
	for _, rock in ipairs(self.rocks) do
		pcall(function() rock.part:Destroy() end)
	end
	for _, v in ipairs(self.debris) do
		pcall(function() v.part:Destroy() end)
	end
	for _, frag in ipairs(self.frags) do
		pcall(function() (frag.part or frag.heat):Destroy() end)
	end
	for _, mote in ipairs(self.motes or {}) do
		pcall(function() mote.part:Destroy() end)
	end
	if self.odds then pcall(function() self.odds.root:Destroy() end) end
	if self.cc then pcall(function() self.cc:Destroy() end) end
	Common.Destroy(self)
end

return Legendary