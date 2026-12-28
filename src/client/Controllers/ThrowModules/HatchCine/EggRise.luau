local TweenService = game:GetService("TweenService")

local EggRise = {}
EggRise.__index = EggRise

local function newPart(parent, items)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	for k, item in pairs(items) do
		part[k] = item
	end
	part.Parent = parent
	return part
end

function EggRise.new(data, p: string?, p2: number, color: Color3, folder)
	local instance = data.BuildForWorld and data.BuildForWorld(p) or data.Build()
	if not instance then return nil end
	local hatchCineEgg = instance:Clone()
	hatchCineEgg.Name = "HatchCineEgg"
	for _, part in ipairs(hatchCineEgg:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
		end
	end
	pcall(function() hatchCineEgg:ScaleTo(hatchCineEgg:GetScale() * p2) end)
	local self = setmetatable({}, EggRise)
	self.model = hatchCineEgg
	self.h = data.Height * p2
	local cframe, size = hatchCineEgg:GetBoundingBox()
	self.h = math.max(self.h, size.Y * 0.9)
	self.w = math.max(size.X, size.Z)
	self.centerOff = cframe:ToObjectSpace(hatchCineEgg:GetPivot())
	self.glow = color
	self.folder = folder

	local core = newPart(folder, { Name = "EggCore", Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2) })
	self.core = core
	self.light = Instance.new("PointLight")
	self.light.Color = color
	self.light.Range = 12
	self.light.Brightness = 0
	self.light.Shadows = false
	self.light.Parent = core

	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
	particleEmitter.Lifetime = NumberRange.new(0.4, 0.8)
	particleEmitter.Speed = NumberRange.new(0.5, 2)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Rate = 0
	particleEmitter.Parent = core
	self.trail = particleEmitter
	self.cracks = {}
	hatchCineEgg.Parent = folder
	return self
end

function EggRise:Place(center: CFrame)
	self.center = center
	self.model:PivotTo(center * self.centerOff)
	self.core.CFrame = CFrame.new(center.Position)
	for _, crack in ipairs(self.cracks) do
		crack.part.CFrame = center * crack.rel
	end
end

function EggRise:SetGlow(brightness: number)
	self.light.Brightness = brightness
end
function EggRise:SetTrail(rate: number)
	self.trail.Rate = rate
end

function EggRise:Crack(p: number, vector3: Vector3)
	if not self.center then return end
	local center = self.center
	local localVector = center:VectorToObjectSpace((vector3 - center.Position) * Vector3.new(1, 0, 1))
	local unit = if localVector.Magnitude > 0.01 then localVector.Unit else Vector3.new(0, 0, -1)
	local v = self.w * 0.47
	local v2 = (p - 2) * self.h * 0.12
	local vectors = {}
	local random = Random.new(p * 7)
	for i = 0, 3 do
		table.insert(
			vectors,
			Vector3.new(random:NextNumber(-0.35, 0.35) + i % 2 * 0.3 - 0.15, v2 + (i - 1.5) * self.h * 0.09, 0)
		)
	end
	local unit2 = Vector3.yAxis:Cross(unit).Unit
	for i = 1, #vectors - 1 do
		local sum = unit * v + unit2 * vectors[i].X + Vector3.yAxis * vectors[i].Y
		local target = unit * v + unit2 * vectors[i + 1].X + Vector3.yAxis * vectors[i + 1].Y
		local position = (sum + target) / 2
		local distance = (target - sum).Magnitude
		local part = newPart(self.folder, {
			Name = "EggCrack", Color = self.glow:Lerp(Color3.new(1, 1, 1), 0.5), Material = Enum.Material.Neon,
			Size = Vector3.new(0.09, 0.09, distance),
		})
		local cframe = CFrame.lookAt(position, target)
		table.insert(self.cracks, { part = part, rel = cframe })
		part.CFrame = center * cframe
	end

	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(Color3.new(1, 1, 1), self.glow)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0) })
	particleEmitter.Lifetime = NumberRange.new(0.3, 0.6)
	particleEmitter.Speed = NumberRange.new(3, 7)
	particleEmitter.SpreadAngle = Vector2.new(60, 60)
	particleEmitter.Rate = 0
	particleEmitter.Parent = self.core
	particleEmitter:Emit(p * 4 + 8)
	task.delay(1, function() particleEmitter:Destroy() end)
end

function EggRise:Break()
	if self.broken or not self.center then return end
	self.broken = true
	local center = self.center
	local color = Color3.new(1, 1, 1)
	local basePart = self.model:FindFirstChildWhichIsA("BasePart", true)
	if basePart then color = basePart.Color end
	local random = Random.new()
	self.shards = {}
	for _ = 1, 10 do
		local x = random:NextNumber(0.35, 0.7) * (self.w / 3)
		local part = newPart(self.folder, {
			Name = "Shell", Color = color, Material = Enum.Material.SmoothPlastic, Size = Vector3.new(x, x * 0.35, x * 0.8),
			CFrame = center
				* CFrame.new(
					random:NextNumber(-0.5, 0.5) * self.w,
					random:NextNumber(-0.4, 0.4) * self.h,
					random:NextNumber(-0.5, 0.5) * self.w
				),
		})
		local offset = part.Position - center.Position
		local unit = if offset.Magnitude > 0.05 then offset.Unit else Vector3.yAxis
		table.insert(self.shards, {
			part = part, v = unit * random:NextNumber(8, 14) + Vector3.yAxis * random:NextNumber(2, 6),
			spin = Vector3.new(random:NextNumber(-8, 8), random:NextNumber(-8, 8), random:NextNumber(-8, 8)),
		})
	end
	local part = newPart(self.folder, {
		Name = "HatchFlash", Shape = Enum.PartType.Ball, Color = Color3.new(1, 1, 1), Material = Enum.Material.Neon, Transparency = 0.1,
		Size = Vector3.one * self.w * 0.8, CFrame = CFrame.new(center.Position),
	})
	TweenService:Create(part, TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = Vector3.one * self.w * 3,
		Transparency = 1,
	}):Play()
	self.light.Brightness = 6
	TweenService:Create(self.light, TweenInfo.new(0.8), { Brightness = 0 }):Play()
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(Color3.new(1, 1, 1), self.glow)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) })
	particleEmitter.Lifetime = NumberRange.new(0.5, 1)
	particleEmitter.Speed = NumberRange.new(8, 16)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Drag = 2.5
	particleEmitter.Rate = 0
	particleEmitter.Parent = self.core
	particleEmitter:Emit(36)
	self.trail.Rate = 0
	self.model:Destroy()
	for _, crack in ipairs(self.cracks) do
		crack.part:Destroy()
	end
	self.cracks = {}
	self.breakT = os.clock()
end

function EggRise:StepShards(p: number, p2: number)
	if not self.shards then return end
	local elapsed = os.clock() - (self.breakT or 0)
	for _, shard in ipairs(self.shards) do
		if shard.part.Parent then
			shard.v += Vector3.new(0, -40, 0) * p
			shard.part.CFrame = (shard.part.CFrame + shard.v * p)
				* CFrame.Angles(shard.spin.X * p, shard.spin.Y * p, shard.spin.Z * p)
			if shard.part.Position.Y < p2 + 0.15 and shard.v.Y < 0 then
				shard.v = Vector3.new(shard.v.X * 0.4, math.abs(shard.v.Y) * 0.2, shard.v.Z * 0.4)
			end
			shard.part.Transparency = math.clamp((elapsed - 0.9) / 0.5, 0, 1)
		end
	end
end

function EggRise:Destroy()
	if self.model then self.model:Destroy() end
	for _, crack in ipairs(self.cracks) do
		crack.part:Destroy()
	end
	for _, shard in ipairs(self.shards or {}) do
		shard.part:Destroy()
	end
	if self.core then self.core:Destroy() end
end

return EggRise