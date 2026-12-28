local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local StrikeFx = {}
StrikeFx.__index = StrikeFx

StrikeFx.Tex = {
	DustPuff = "rbxassetid://80493750292314",
	DustSoft = "rbxassetid://86287416707281",
	Chips = "rbxassetid://123500490261335",
	Glint = "rbxassetid://74067789537595",
	Streak = "rbxassetid://121272436360680",
	Ring = "rbxassetid://80823465562548",
	AirArc = "rbxassetid://101774749003935",
}

local color = Color3.fromRGB(236, 226, 204)

local function NS(list): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], item[2], item[3] or 0))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
StrikeFx.NS = NS

local function quality()
	local v = 1
	pcall(function()
		local savedQualityLevel = UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
		if savedQualityLevel >= 1 and savedQualityLevel <= 3 then v = 0.5 end
	end)
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		v = math.min(v, 0.6)
	end
	return v
end

function StrikeFx.new(folder)
	local self = setmetatable({}, StrikeFx)
	self.folder = folder
	self.q = quality()
	local strikeFxAnchor = Instance.new("Part")
	strikeFxAnchor.Name = "StrikeFxAnchor"
	strikeFxAnchor.Anchored = true
	strikeFxAnchor.CanCollide = false
	strikeFxAnchor.CanQuery = false
	strikeFxAnchor.CanTouch = false
	strikeFxAnchor.CastShadow = false
	strikeFxAnchor.Transparency = 1
	strikeFxAnchor.Size = Vector3.new(0.2, 0.2, 0.2)
	strikeFxAnchor.CFrame = CFrame.new()
	strikeFxAnchor.Parent = folder
	self.anchor = strikeFxAnchor
	self.live = {}
	return self
end

function StrikeFx:emit(worldCFrame: CFrame, items, p: number, duration: number?)
	local function go()
		if not self.anchor.Parent then return end
		local attachment = Instance.new("Attachment")
		attachment.WorldCFrame = worldCFrame
		attachment.Parent = self.anchor
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Rate = 0
		particleEmitter.EmissionDirection = Enum.NormalId.Top
		particleEmitter.LockedToPart = false
		for k, item in pairs(items) do
			particleEmitter[k] = item
		end
		particleEmitter.Parent = attachment
		local count = math.max(1, math.floor(p * self.q + 0.5))
		particleEmitter:Emit(count)
		local max = particleEmitter.Lifetime.Max

		task.delay(max + 0.15, function()
			while StrikeFx.Hold and attachment.Parent do
				task.wait(0.25)
			end
			attachment:Destroy()
		end)
	end
	if duration and duration > 0 then
		task.delay(duration, go)
	else
		go()
	end
end

local function aim(vector3: Vector3, vector3_2: Vector3): CFrame
	vector3_2 = if vector3_2.Magnitude > 0.0001 then vector3_2.Unit else Vector3.yAxis
	local vector = if math.abs(vector3_2.Y) > 0.95 then Vector3.xAxis else Vector3.yAxis
	local unit = vector:Cross(vector3_2).Unit
	local cross = unit:Cross(vector3_2)
	local crossUnit = cross.Unit
	return CFrame.fromMatrix(vector3, unit, vector3_2, crossUnit)
end
StrikeFx.Aim = aim

local function dust(color: Color3, p: number, options)
	options = options or {}
	return {
		Texture = StrikeFx.Tex.DustPuff, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Color = ColorSequence.new(color), LightInfluence = options.li or 0.65, LightEmission = 0, Brightness = options.br
			or 1.1,
		Size = NS({
			{ 0, (options.s0 or 0.6) * p },
			{ 0.35, (options.s1 or 1.6) * p * 0.85 },
			{ 1, (options.s1 or 1.6) * p },
		}),
		Transparency = NS({ { 0, options.t0 or 0.35 }, { 0.12, options.tm or 0.12 }, { 0.6, 0.45 }, { 1, 1 } }),
		Lifetime = NumberRange.new(options.l0 or 0.7, options.l1 or 1), Speed = NumberRange.new(options.v0 or 4, options.v1 or 9),
		SpreadAngle = Vector2.new(options.spread or 35, options.spread or 35), Drag = options.drag or 5,
		Acceleration = options.acc or Vector3.new(0, 0.8, 0),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40),
		ZOffset = options.z or 0, TimeScale = options.ts or 0.9,
	}
end

function StrikeFx:groundPuffs(vector3: Vector3, radius: number, count: number, color: Color3, p: number, options)
	options = options or {}
	local v = math.random() * math.pi * 2
	for i = 1, count do
		local angle = v + (i - 1) / count * math.pi * 2 + (math.random() - 0.5) * 0.5
		local vector3_2 = Vector3.new(math.cos(angle), 0.12, math.sin(angle))
		local sum = vector3 + Vector3.new(math.cos(angle), 0, math.sin(angle)) * radius + Vector3.new(0, 0.15, 0) * p
		self:emit(aim(sum, vector3_2), dust(color, p, {
			s0 = options.s0 or 0.55, s1 = options.s1 or 1.7, v0 = options.v0 or 4, v1 = options.v1 or 7, l0 = options.l0
				or 0.75,
			l1 = options.l1 or 1.1, spread = 12,
			drag = options.drag or 4.5, t0 = 0.4, tm = options.tm or 0.25, acc = Vector3.new(0, 0.5, 0), li = 0.8,
		}), 1, (options.delay or 0) + math.random() * 0.03)
	end
end

function StrikeFx:Impact(
	vector3: Vector3,
	vector3_2: Vector3,
	vector3_3: Vector3,
	color2: Color3,
	vector3_4: Vector3,
	p: number
)
	local unit = (vector3_2 * 0.7 + vector3_3 * 0.3).Unit
	local lerped = color2:Lerp(color, 0.6)

	self:emit(aim(vector3 + unit * 0.25 * p, unit), {
		Texture = StrikeFx.Tex.Glint, LightEmission = 1, LightInfluence = 0, Brightness = 7,
		Color = ColorSequence.new(Color3.fromRGB(255, 248, 228)), Size = NS({
			{ 0, p * 0.6 },
			{ 0.3, p * 2.7 },
			{ 1, p * 0.4 },
		}),
		Transparency = NS({ { 0, 0 }, { 1, 1 } }), Lifetime = NumberRange.new(0.09), Speed = NumberRange.new(0.001),
		Rotation = NumberRange.new(-12, 12),
		ZOffset = 2,
	}, 1)

	self:emit(aim(vector3 + unit * 0.1, unit), {
		Texture = StrikeFx.Tex.Streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(-90), LightEmission = 0.4,
		LightInfluence = 0.3, Brightness = 2,
		Color = ColorSequence.new(Color3.fromRGB(255, 246, 222)),
		Size = NS({ { 0, p * 0.32 }, { 1, p * 0.08 } }), Squash = NS({ { 0, -1.6 }, { 1, -0.6 } }),
		Transparency = NS({ { 0, 0.1 }, { 1, 1 } }), Lifetime = NumberRange.new(0.14, 0.22), Speed = NumberRange.new(24, 38),
		SpreadAngle = Vector2.new(38, 38),
		Drag = 9,
		ZOffset = 1,
	}, 7, 0.02)

	self:emit(aim(vector3 + unit * 0.15 * p, unit), dust(lerped, p, {
		s0 = 0.5,
		s1 = 2.1,
		v0 = 5,
		v1 = 10,
		l0 = 0.75,
		l1 = 1.05,
		spread = 32,
		drag = 5.5,
		z = 0.5,
	}), 6, 0.03)
	self:emit(aim(vector3, vector3_3), dust(lerped, p, {
		s0 = 0.35,
		s1 = 1.2,
		v0 = 2,
		v1 = 4,
		l0 = 0.6,
		l1 = 0.85,
		spread = 60,
		drag = 4,
		t0 = 0.5,
	}), 3, 0.05)

	local state = {
		Texture = StrikeFx.Tex.Chips, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Random, LightInfluence = 1,
		Brightness = 1,
		Size = NS({ { 0, p * 0.26 }, { 1, p * 0.2 } }),
		Transparency = NS({ { 0, 0 }, { 0.8, 0 }, { 1, 1 } }), Lifetime = NumberRange.new(0.55, 0.85), Speed = NumberRange.new(9, 16),
		SpreadAngle = Vector2.new(48, 48), Drag = 1.2, Acceleration = Vector3.new(0, -42, 0),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-420, 420),
	}
	state.Color = ColorSequence.new(color2)
	self:emit(aim(vector3 + unit * 0.1, unit), state, 7, 0.02)
	local clone = table.clone(state)
	clone.Color = ColorSequence.new(color2:Lerp(Color3.new(1, 0.97, 0.88), 0.55))
	clone.Size = NS({ { 0, p * 0.18 }, { 1, p * 0.14 } })
	self:emit(aim(vector3 + unit * 0.1, unit), clone, 6, 0.03)

	self:groundPuffs(vector3_4, p * 0.9, 6, color, p * 0.8, {
		s0 = 0.5,
		s1 = 1.5,
		v0 = 2.5,
		v1 = 4.5,
		tm = 0.4,
		delay = 0.06,
	})
end

function StrikeFx:Landing(vector: Vector3, color2: Color3, p: number)
	local lerped = color2:Lerp(color, 0.7)
	self:groundPuffs(vector, 0.35, 8, lerped, p, {
		s0 = 0.5,
		s1 = 1.8,
		v0 = 4.5,
		v1 = 7.5,
		l0 = 0.7,
		l1 = 1.05,
		tm = 0.22,
	})
	self:emit(aim(vector + Vector3.new(0, 0.2, 0), Vector3.yAxis), dust(lerped, p, {
		s0 = 0.6,
		s1 = 1.6,
		v0 = 1,
		v1 = 2.5,
		l0 = 0.5,
		l1 = 0.8,
		spread = 50,
		t0 = 0.55,
		tm = 0.4,
	}), 2, 0.02)
end

function StrikeFx:Extract(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, color2: Color3, p: number)
	local lerped = color2:Lerp(color, 0.5)

	for i = 0, 1 do
		self:emit(aim(vector3_3:Lerp(vector3, i * 0.3 + 0.35), vector3_2), {
			Texture = StrikeFx.Tex.AirArc, Orientation = Enum.ParticleOrientation.VelocityPerpendicular, LightEmission = 0.35, LightInfluence = 0.4,
			Brightness = 2,
			Color = ColorSequence.new(Color3.new(1, 1, 1)),
			Size = NS({ { 0, p * 0.9 }, { 1, p * 2.6 } }), Transparency = NS({ { 0, 0.45 }, { 0.3, 0.35 }, { 1, 1 } }),
			Lifetime = NumberRange.new(0.26, 0.32), Speed = NumberRange.new(9, 11), Drag = 6,
			Rotation = NumberRange.new(i * 140 - 30, i * 140 + 30), RotSpeed = NumberRange.new(-60, 60),
			ZOffset = 1,
		}, 1, i * 0.03)
	end
	self:emit(aim(vector3_3, vector3_2), {
		Texture = StrikeFx.Tex.Streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(-90), LightEmission = 0.3,
		LightInfluence = 0.4, Brightness = 1.6,
		Color = ColorSequence.new(Color3.new(1, 1, 1)),
		Size = NS({ { 0, p * 0.26 }, { 1, p * 0.06 } }), Squash = NS({ { 0, -1.4 }, { 1, -0.5 } }),
		Transparency = NS({ { 0, 0.25 }, { 1, 1 } }), Lifetime = NumberRange.new(0.16, 0.24), Speed = NumberRange.new(16, 26),
		SpreadAngle = Vector2.new(16, 16),
		Drag = 8,
	}, 5, 0.01)

	self:emit(aim(vector3, vector3_2), dust(lerped, p, {
		s0 = 0.3,
		s1 = 1.35,
		v0 = 5,
		v1 = 9,
		l0 = 0.55,
		l1 = 0.85,
		spread = 26,
		drag = 6,
		z = 0.4,
	}), 6)
	local items = {
		Texture = StrikeFx.Tex.Chips, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Random,
		Color = ColorSequence.new(color2), LightInfluence = 1, Size = NS({ { 0, p * 0.2 }, { 1, p * 0.16 } }),
		Transparency = NS({ { 0, 0 }, { 0.8, 0 }, { 1, 1 } }), Lifetime = NumberRange.new(0.5, 0.8), Speed = NumberRange.new(6, 11),
		SpreadAngle = Vector2.new(34, 34), Drag = 1, Acceleration = Vector3.new(0, -40, 0),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-380, 380),
	}
	self:emit(aim(vector3, vector3_2), items, 6, 0.02)
end

function StrikeFx:Leak(vector3: Vector3, vector3_2: Vector3, color2: Color3, p: number, value: number?)
	local v = value or 1
	self:emit(
		aim(vector3 + vector3_2 * 0.05, vector3_2),
		dust(color2:Lerp(color, 0.65), p, {
			s0 = 0.18 * v,
			s1 = 0.75 * v,
			v0 = 1.2,
			v1 = 2.6 * v,
			l0 = 0.55,
			l1 = 0.8,
			spread = 22,
			drag = 3,
			t0 = 0.45,
			tm = 0.3,
			acc = Vector3.new(0, 1.2, 0),
		}),
		1
	)
end

function StrikeFx:Burst(position: Vector3, vector: Vector3, _: number, color2: Color3, color3: Color3, p: number)
	local lerped = color2:Lerp(color, 0.62)

	self:emit(CFrame.new(position), {
		Texture = StrikeFx.Tex.Glint, LightEmission = 1, LightInfluence = 0, Brightness = 8, Color = ColorSequence.new(Color3.fromRGB(255, 246, 226)),
		Size = NS({ { 0, p * 1 }, { 0.35, p * 5.2 }, { 1, p * 1.2 } }), Transparency = NS({ { 0, 0 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.11), Speed = NumberRange.new(0.001), Rotation = NumberRange.new(-8, 8),
		ZOffset = 3,
	}, 1)
	self:emit(CFrame.new(position), {
		Texture = StrikeFx.Tex.DustSoft, LightEmission = 0.45, LightInfluence = 0.2, Brightness = 2, Color = ColorSequence.new(Color3.fromRGB(255, 250, 236)),
		Size = NS({ { 0, p * 1.5 }, { 1, p * 4.6 } }), Transparency = NS({ { 0, 0.25 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.22), Speed = NumberRange.new(0.001), Rotation = NumberRange.new(0, 360),
		ZOffset = 1,
	}, 1)

	self:emit(
		CFrame.new(position),
		dust(lerped, p, {
			s0 = 0.9,
			s1 = 3.4,
			v0 = 8,
			v1 = 15,
			l0 = 0.95,
			l1 = 1.35,
			spread = 180,
			drag = 4.2,
			t0 = 0.3,
			tm = 0.1,
			acc = Vector3.new(0, 1.6, 0),
			z = 0.5,
		}),
		12,
		0.02
	)

	self:emit(
		CFrame.new(position),
		dust(lerped:Lerp(Color3.new(1, 1, 1), 0.3), p, {
			s0 = 0.25,
			s1 = 0.9,
			v0 = 15,
			v1 = 24,
			l0 = 0.42,
			l1 = 0.6,
			spread = 180,
			drag = 7,
			t0 = 0.2,
			tm = 0.1,
		}),
		10,
		0.01
	)

	local items = {
		Texture = StrikeFx.Tex.Chips, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Random,
		Color = ColorSequence.new(color2), LightInfluence = 1, Size = NS({ { 0, p * 0.3 }, { 1, p * 0.24 } }),
		Transparency = NS({ { 0, 0 }, { 0.82, 0 }, { 1, 1 } }), Lifetime = NumberRange.new(0.7, 1.1), Speed = NumberRange.new(12, 22),
		SpreadAngle = Vector2.new(180, 180), Drag = 1.2, Acceleration = Vector3.new(0, -46, 0),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-460, 460),
	}
	self:emit(CFrame.new(position), items, 16, 0.01)

	self:emit(aim(vector + Vector3.new(0, 0.12, 0), Vector3.yAxis), {
		Texture = StrikeFx.Tex.Ring, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular, LightEmission = 0.25, LightInfluence = 0.5, Brightness = 1.6,
		Color = ColorSequence.new(Color3.fromRGB(255, 250, 236)), Size = NS({ { 0, p * 10 }, { 1, p * 11 } }),
		Transparency = NS({ { 0, 0.2 }, { 1, 0.75 } }), Lifetime = NumberRange.new(0.5), Speed = NumberRange.new(0.001),
		Rotation = NumberRange.new(0, 360),
	}, 1, 0.03)
	self:emit(CFrame.new(position), {
		Texture = StrikeFx.Tex.Ring, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, LightEmission = 0.35,
		LightInfluence = 0.3, Brightness = 1.6,
		Color = ColorSequence.new(Color3.fromRGB(255, 250, 236)),
		Size = NS({ { 0, p * 7.5 }, { 1, p * 8.5 } }), Transparency = NS({ { 0, 0.45 }, { 1, 0.9 } }),
		Lifetime = NumberRange.new(0.38), Speed = NumberRange.new(0.001), Rotation = NumberRange.new(0, 360),
		ZOffset = 1,
	}, 1, 0.02)

	self:groundPuffs(vector, p * 1.1, 10, color3:Lerp(color, 0.75), p, {
		s0 = 0.9,
		s1 = 2.8,
		v0 = 8,
		v1 = 12,
		l0 = 0.95,
		l1 = 1.35,
		drag = 4,
		tm = 0.2,
		delay = 0.03,
	})

	local pointLight = Instance.new("PointLight")
	pointLight.Color = Color3.fromRGB(255, 236, 196)
	pointLight.Range = p * 10
	pointLight.Brightness = 3.2
	pointLight.Shadows = false
	local attachment = Instance.new("Attachment")
	attachment.WorldCFrame = CFrame.new(position)
	attachment.Parent = self.anchor
	pointLight.Parent = attachment
	TweenService:Create(pointLight, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Brightness = 0,
	}):Play()
	task.delay(0.5, function() attachment:Destroy() end)
end

function StrikeFx:Destroy()
	if self.anchor then self.anchor:Destroy() end
end

return StrikeFx