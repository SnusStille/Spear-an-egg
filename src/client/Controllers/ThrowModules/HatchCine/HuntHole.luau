local newVector3 = Vector3.new
local sin, cos, sqrt = math.sin, math.cos, math.sqrt
local clamp = math.clamp

local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)

local HuntHole = {}
HuntHole.__index = HuntHole

HuntHole.Ready = false
task.spawn(function()
	local imageLabels = {}
	for _, image in ipairs({
		"rbxassetid://131076502117666",
		"rbxassetid://88177860526250",
		"rbxassetid://112127736032554",
	}) do
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Image = image
		table.insert(imageLabels, imageLabel)
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(imageLabels) end)
	HuntHole.Ready = true
	for _, imageLabel in ipairs(imageLabels) do
		imageLabel:Destroy()
	end
end)

HuntHole.RIBBONS = {
	{
		rin = 0.95,
		rout = 3.1,
		tex = "rbxassetid://112127736032554",
		row = true,
		spd = 0,
		tint = 0,
		br = 0.55,
		tr = 0.35,
	},
	{ rin = 1.35, rout = 3.5, tex = "rbxassetid://131076502117666", rep = 2, spd = 0.05, tint = 0.2, br = 1.7, tr = 0 },
	{
		rin = 1,
		rout = 3.2,
		tex = "rbxassetid://88177860526250",
		rep = 3,
		spd = 0.075,
		tint = 0.4,
		br = 1.9,
		tr = 0,
		flip = true,
	},
	{
		rin = 1.15,
		rout = 2.4,
		tex = "rbxassetid://131076502117666",
		rep = 3,
		spd = 0.12,
		tint = 0.55,
		br = 1.8,
		tr = 0,
		flip = true,
	},
	{
		rin = 1.05,
		rout = 1.95,
		tex = "rbxassetid://88177860526250",
		rep = 4,
		spd = 0.19,
		tint = 0.85,
		br = 2.4,
		tr = 0,
	},
}
HuntHole.LOW = { 1, 2, 4 }
HuntHole.SIGN = 1

local function part(parent, size, options)
	local part2 = Instance.new("Part")
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.CastShadow = false
	local smooth, surfaceTypeSmooth = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part2.TopSurface = smooth
	part2.BottomSurface = surfaceTypeSmooth
	part2.Size = size
	for k, option in pairs(options or {}) do
		part2[k] = option
	end
	part2.Parent = parent
	return part2
end

function HuntHole.new(parent, flag: boolean?)
	local self = setmetatable({}, HuntHole)
	self.t = 0
	local blackHole = Instance.new("Folder")
	blackHole.Name = "BlackHole"
	blackHole.Parent = parent
	self.root = blackHole
	local host = part(blackHole, Vector3.new(0.1, 0.1, 0.1), {
		Transparency = 1,
		CFrame = CFrame.identity,
		Name = "Host",
	})
	self.host = host
	local count = if flag then 26 else 18

	local function band(count: number, r, zOffset: number)
		local v = { at = {}, bm = {}, count = count, r = r, ph = zOffset * 3.7 }
		for i = 1, count do
			local attachment = Instance.new("Attachment")
			attachment.Parent = host
			v.at[i] = attachment
		end
		for i = 1, count do
			local beam = Instance.new("Beam")
			beam.Attachment0, beam.Attachment1 = v.at[i], v.at[i % count + 1]
			beam.FaceCamera = false
			beam.LightEmission = 1
			beam.LightInfluence = 0
			beam.Segments = if flag then 6 else 4
			local stretch = Enum.TextureMode.Stretch
			local textureLength = if r.row then 0.01 else r.rep / count
			beam.TextureMode = stretch
			beam.TextureLength = textureLength
			beam.TextureSpeed = 0
			beam.Texture = r.tex
			beam.ZOffset = zOffset
			beam.Parent = host
			v.bm[i] = beam
		end
		return v
	end
	self.bands = {}
	for i, ribbon in ipairs(HuntHole.RIBBONS) do
		if flag or table.find(HuntHole.LOW, i) then
			table.insert(self.bands, band(count, ribbon, i * 0.05))
		end
	end

	self.rings = {
		band(
			if flag then 32 else 20,
			{
				tex = "rbxassetid://112127736032554",
				row = true,
				mid = 1.05,
				wd = 0.17,
				br = 4,
				tint = 0.85,
				tr = 0,
			},
			0.3
		),
		band(
			if flag then 24 else 16,
			{
				tex = "rbxassetid://112127736032554",
				row = true,
				mid = 1.12,
				wd = 0.8,
				br = 1.3,
				tint = 0.3,
				tr = 0.2,
			},
			0.28
		),
	}
	self.rocks = {}
	local random = Random.new(7)
	for i = 1, if flag then 18 else 8 do
		self.rocks[i] = {
			p = part(blackHole, Vector3.one, { Color = Color3.fromRGB(34, 26, 54), Material = Enum.Material.Slate }), r = random:NextNumber(1.9, 3.9),
			a = random:NextNumber(0, 2 * math.pi), h = random:NextNumber(-0.22, 0.22), s = random:NextNumber(0.03, 0.11),
			f = newVector3(random:NextNumber(0.6, 1.2), random:NextNumber(0.5, 0.9), random:NextNumber(0.7, 1.5)), sp = CFrame.Angles(
				random:NextNumber(0, 6),
				random:NextNumber(0, 6),
				0
			),
			w = random:NextNumber(0.3, 1.2),
		}
	end
	return self
end

function HuntHole:_paint(color: Color3, p: number, lit: number)
	local text = ("%d/%d/%d/%d/%d"):format(color.R * 255, color.G * 255, color.B * 255, p * 60, lit * 30)
	if text == self.key then return end
	self.key = text
	for _, band in ipairs(self.bands) do
		local r = band.r
		local lerpedColor = color:Lerp(white, r.tint)
		for i, v in ipairs(band.bm) do
			if r.row then v:SetTextureOffset(0.5) end

			local cos2 = cos((i - 1) / band.count * (2 * math.pi))
			local cos3 = cos(i / band.count * (2 * math.pi))
			local function hue(x: number): Color3
				return black:Lerp(lerpedColor:Lerp(white, math.max(0, x) * 0.25), x * 0.38 + 0.62)
			end
			local function thin(x: number): number
				return clamp(r.tr + (1 - x) * 0.1 + lit * 0.35, 0, 0.95)
			end
			v.Brightness = r.br * 1.75 * p
			v.Color = ColorSequence.new(hue(cos2), hue(cos3))
			v.Transparency = NumberSequence.new(thin(cos2), thin(cos3))
		end
	end
	for _, ring in ipairs(self.rings) do
		local r = ring.r
		for i, v in ipairs(ring.bm) do
			v:SetTextureOffset(0.5)
			local cos2 = cos((i - 1) / ring.count * (2 * math.pi))
			local cos3 = cos(i / ring.count * (2 * math.pi))
			local lerpedColor = color:Lerp(white, r.tint)
			v.Brightness = r.br * 1.3 * p
			v.Color = ColorSequence.new(
				black:Lerp(lerpedColor, cos2 * 0.24 + 0.76),
				black:Lerp(lerpedColor, cos3 * 0.24 + 0.76)
			)
			v.Transparency = NumberSequence.new(r.tr)
		end
	end
end

function HuntHole:Step(amount: number, options)
	self.t += amount
	if self.hidden then
		self.hidden = false
		self.host.CFrame = CFrame.identity
	end
	local t = self.t
	local at = options.at
	local position = options.cam.Position
	local col = options.col
	local open = options.open or 1
	local clamped = math.max(0.02, options.r * open)
	local distance = (at - position).Magnitude
	local vector = (at - position) / distance

	local vector_2 = options.cam.UpVector
	vector_2 = (vector_2 - vector * vector_2:Dot(vector)).Unit
	self.age = (self.age or 0) + amount
	if not self.N or self.age < 0.07 then
		local inc = math.rad(options.inc or 14)
		local roll = math.rad(options.roll or -16)
		self.N = ((vector_2 * cos(roll) + vector:Cross(vector_2) * sin(roll)) * cos(inc) - vector * sin(inc)).Unit
	end
	local vector_3 = self.N
	local value = -vector_3:Dot(vector)
	local clamped2 = clamp(value, 0.16, 0.36)
	if value ~= clamped2 then
		local sum = vector_3 + vector * value
		local v = if sum.Magnitude > 0.001 then sum.Unit else vector_2
		vector_3 = (v * sqrt(1 - clamped2 * clamped2) - vector * clamped2).Unit
		self.N = vector_3
	end
	local unit = vector_3:Cross(vector).Unit
	local unit2 = vector_3:Cross(unit).Unit
	if unit2:Dot(vector) < 0 then unit2 = -unit2 end
	local clamped3 = clamp((options.room or 20) / (clamped * 3.5), 0.02, 0.35)

	local function see(p: number, angle: number, p2: number?)
		local vector_4 = unit * (cos(angle) * p)
			+ unit2 * (sin(angle) * p)
			+ (if p2 then vector_3 * p2 else Vector3.zero)
		local dot = vector_4:Dot(vector)
		local difference = vector_4 - vector * dot
		local magnitude = difference.Magnitude
		local v = if dot > 0 then (magnitude + sqrt(magnitude * magnitude + clamped * 3.2 * dot)) / 2 else magnitude
		local product = dot * clamped3
		return at
			+ vector * product
			+ (if magnitude > 0.0001 then difference / magnitude else vector_2)
				* (v * (distance + product) / (distance + dot))
	end
	self.fade = (self.fade or 0) + (if HuntHole.Ready then amount / 0.35 else 0)
	self:_paint(col, open * math.min(1, self.fade) * (options.amt or 1), options.lit or 0)
	for _, band in ipairs(self.bands) do
		local r = band.r
		local count = band.count
		local midpoints = {}
		local magnitudes = {}
		local list = {}
		for i = 1, count do
			local angle = (i - 1) / count * (2 * math.pi)
			local result = see(r.rin * clamped, angle)
			local result2 = see(r.rout * clamped, angle)
			local difference = result2 - result
			local magnitude = difference.Magnitude
			local v = if magnitude > 0.0001 then difference / magnitude else vector_2
			local midpoint = (result + result2) / 2
			magnitudes[i] = magnitude
			list[i] = v
			midpoints[i] = midpoint
		end
		for i = 1, count do
			local vector_4 = midpoints[i % count + 1] - midpoints[(i - 2) % count + 1]
			local item = list[i]
			vector_4 -= item * vector_4:Dot(item)
			local unit3 = if vector_4.Magnitude > 0.0001 then vector_4.Unit else vector:Cross(item).Unit
			band.at[i].CFrame = CFrame.fromMatrix(midpoints[i], unit3, if r.flip then -item else item)
		end
		for i = 1, count do
			local entry = band.bm[i]
			local index = i % count + 1
			local curveSize = (midpoints[index] - midpoints[i]).Magnitude * 0.34
			local width0, width1 = magnitudes[i], magnitudes[index]
			entry.Width0 = width0
			entry.Width1 = width1
			entry.CurveSize0 = curveSize
			entry.CurveSize1 = curveSize
			if not r.row then
				entry:SetTextureOffset((HuntHole.SIGN * (i - 1) / count * r.rep + t * r.spd * r.rep + band.ph) % 1)
			end
		end
	end
	for _, ring in ipairs(self.rings) do
		local count = ring.count
		local product, width = clamped * ring.r.mid, clamped * ring.r.wd
		local curveSize = 2 * math.pi * product / count * 0.34
		local cross = vector:Cross(unit)
		for i = 1, count do
			local angle = (i - 1) / count * (2 * math.pi)
			local sum = unit * cos(angle) + cross * sin(angle)
			ring.at[i].CFrame = CFrame.fromMatrix(at + sum * product - vector * 0.2, vector:Cross(sum).Unit, sum)
			local beam = ring.bm[i]
			beam.Width0 = width
			beam.Width1 = width
			beam.CurveSize0 = curveSize
			beam.CurveSize1 = curveSize
		end
	end
	for _, rock in ipairs(self.rocks) do
		rock.a += amount * 1.1 / rock.r ^ 1.5
		rock.p.Size = rock.f * math.max(0.05, rock.s * clamped)
		rock.p.CFrame = CFrame.new(see(rock.r * clamped, -rock.a, rock.h * clamped))
			* rock.sp
			* CFrame.Angles(t * rock.w, t * rock.w * 0.6, 0)
	end
end

local cframe = CFrame.new(0, -9000, 0)
function HuntHole:Hide()
	if self.hidden then return end
	self.hidden = true
	self.host.CFrame = cframe
	for _, rock in ipairs(self.rocks) do
		rock.p.CFrame = cframe
	end
end
function HuntHole:Destroy()
	self.root:Destroy()
end
return HuntHole