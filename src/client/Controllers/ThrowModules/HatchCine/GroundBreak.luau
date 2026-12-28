local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local GroundBreak = {}
GroundBreak.__index = GroundBreak

local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end

local function newPart(parent, items)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	for k, item in pairs(items) do
		part[k] = item
	end
	part.Parent = parent
	return part
end

local function floorFolders()
	local floors = {}
	local zones = Workspace:FindFirstChild("Zones")
	for _, instance in ipairs(zones and zones:GetChildren() or {}) do
		local floor = instance:FindFirstChild("Floor")
		if floor then table.insert(floors, floor) end
	end
	return floors
end

local function tileAt(vector: Vector3, filterDescendantsInstances)
	if #filterDescendantsInstances == 0 then return nil end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local raycastResult = Workspace:Raycast(vector + Vector3.new(0, 30, 0), -Vector3.new(0, 80, 0), raycastParams)
	return raycastResult and raycastResult.Instance or nil
end

local function copyLook(instance, parent, p: number, p2: number, alpha: number?)
	parent.Color = if alpha then instance.Color:Lerp(Color3.new(0, 0, 0), alpha) else instance.Color
	parent.Material = instance.Material
	pcall(function() parent.MaterialVariant = instance.MaterialVariant end)
	parent.Reflectance = instance.Reflectance
	parent.CastShadow = instance.CastShadow

	parent.TopSurface = instance.TopSurface
	parent.BottomSurface = instance.BottomSurface
	parent.FrontSurface = instance.FrontSurface
	parent.BackSurface = instance.BackSurface
	parent.LeftSurface = instance.LeftSurface
	parent.RightSurface = instance.RightSurface
	for _, child in ipairs(instance:GetChildren()) do
		if child:IsA("Texture") then
			local clone = child:Clone()
			if clone.Face == Enum.NormalId.Top or clone.Face == Enum.NormalId.Bottom then
				clone.OffsetStudsU = (child.OffsetStudsU - p) % math.max(clone.StudsPerTileU, 0.01)
				clone.OffsetStudsV = (child.OffsetStudsV - p2) % math.max(clone.StudsPerTileV, 0.01)
			end
			clone.Parent = parent
		elseif child:IsA("Decal") or child:IsA("SurfaceAppearance") then
			child:Clone().Parent = parent
		end
	end
end

local function setHidden(instance, hidden: boolean)
	instance.LocalTransparencyModifier = if hidden then 1 else 0
	for _, child in ipairs(instance:GetChildren()) do
		if child:IsA("Texture") or child:IsA("Decal") then
			child.LocalTransparencyModifier = if hidden then 1 else 0
		end
	end
end

function GroundBreak.new(position: Vector3, _: Vector3, cfg, color: Color3, parent)
	local self = setmetatable({}, GroundBreak)
	self.folder = Instance.new("Folder")
	self.folder.Name = "GroundBreak"
	self.folder.Parent = parent
	self.cfg = cfg
	self.glow = color
	self.hidden = {}
	self.chunks = {}
	self.cracks = {}
	self.debris = {}
	self.rng = Random.new()
	local floors = floorFolders()
	local tile = tileAt(position, floors)
	self.surfaceY = position.Y
	local ringHalf, holeHalf = cfg.RingHalf, cfg.HoleHalf
	if tile then
		self.tile = tile
		local cframe = tile.CFrame
		local y = tile.Size.Y / 2
		self.surfaceY = (cframe * Vector3.new(0, y, 0)).Y

		local localPoint = cframe:PointToObjectSpace(position)
		local halfX, halfZ = tile.Size.X / 2, tile.Size.Z / 2
		local clamped = math.max(2, math.floor(2 * ringHalf + 0.5))
		local x = math.floor(localPoint.X + halfX - clamped / 2 + 0.5)
		local z = math.floor(localPoint.Z + halfZ - clamped / 2 + 0.5)
		local r = clamped / 2
		self.R = r
		local vector3 = Vector3.new(x + r - halfX, localPoint.Y, z + r - halfZ)
		self.frame = cframe * CFrame.new(vector3.X, y, vector3.Z)
		local set = { [tile] = true }
		local list = { tile }
		for _, v in ipairs({
			Vector3.new(-r, 0, -r),
			Vector3.new(r, 0, -r),
			Vector3.new(-r, 0, r),
			Vector3.new(r, 0, r),
		}) do
			local result = tileAt(self.frame * v, floors)

			if result and not set[result] then
				set[result] = true
				table.insert(list, result)
			end
		end

		for _, item in ipairs(list) do
			local halfX2, halfZ2 = item.Size.X / 2, item.Size.Z / 2
			local _ = item.Size.Y / 2
			local cframeLocalPoint = item.CFrame:PointToObjectSpace(self.frame.Position)

			local x2, x3 = cframeLocalPoint.X - r + halfX2, cframeLocalPoint.X + r + halfX2
			local z2, z3 = cframeLocalPoint.Z - r + halfZ2, cframeLocalPoint.Z + r + halfZ2
			local rounded = math.ceil(x2 - 0.001)
			local rounded2 = math.floor(x3 + 0.001)
			local rounded3 = math.ceil(z2 - 0.001)
			local rounded4 = math.floor(z3 + 0.001)
			local x4 = item.Size.X
			local sizeZ = item.Size.Z
			local list2 = {
				{ 0, math.min(rounded, x4), 0, sizeZ },
				{ math.max(rounded2, 0), x4, 0, sizeZ },
				{ math.max(rounded, 0), math.min(rounded2, x4), 0, math.min(rounded3, sizeZ) },
				{ math.max(rounded, 0), math.min(rounded2, x4), math.max(rounded4, 0), sizeZ },
			}
			for _, item2 in ipairs(list2) do
				local x5, z4 = item2[2] - item2[1], item2[4] - item2[3]
				if x5 > 0.02 and z4 > 0.02 then
					local part = newPart(self.folder, {
						Name = "TileRest", Size = Vector3.new(x5, item.Size.Y, z4),
						CFrame = item.CFrame
							* CFrame.new((item2[1] + item2[2]) / 2 - halfX2, -0.01, (item2[3] + item2[4]) / 2 - halfZ2),
					})
					copyLook(item, part, item2[1], item2[3])
				end
			end
			setHidden(item, true)
			table.insert(self.hidden, item)
		end

		local function fn()
			local result = { -r }
			local foundValue = 0
			for i = 1, 3 do
				local value = math.floor(clamped * i / 4 + 0.5) + self.rng:NextInteger(-1, 1)
				value = math.clamp(value, foundValue + 1, clamped - (4 - i))
				table.insert(result, -r + value)
				foundValue = value
			end
			table.insert(result, r)
			return result
		end
		local result = fn()
		local result2 = fn()

		for i = 1, #result - 1 do
			for j = 1, #result2 - 1 do
				local entry = result[i]
				local entry2 = result[i + 1]
				local entry3 = result2[j]
				local entry4 = result2[j + 1]
				local x2, z2 = (entry + entry2) / 2, (entry3 + entry4) / 2
				local core = math.abs(x2) < holeHalf and math.abs(z2) < holeHalf
				local cframe2 = CFrame.new(x2, -0.55, z2)
				local part = newPart(self.folder, {
					Name = core and "CoreChunk" or "RimChunk",
					Size = Vector3.new(entry2 - entry - 0.02, 1.1, entry4 - entry3 - 0.02), CFrame = self.frame
						* cframe2,
				})
				local x3 = vector3.X + entry + tile.Size.X / 2
				local z3 = vector3.Z + entry3 + tile.Size.Z / 2
				copyLook(tile, part, x3, z3)
				local vector3_2 = Vector3.new(x2, 0, z2)
				local unit = if vector3_2.Magnitude > 0.05 then vector3_2.Unit else Vector3.xAxis
				table.insert(self.chunks, {
					part = part, rest = cframe2, core = core, radial = unit,
					rise = if core then self.rng:NextNumber(0.45, 0.85) else self.rng:NextNumber(0.05, 0.16),
					tilt = math.rad(if core then self.rng:NextNumber(14, 26) else self.rng:NextNumber(3, 7)),
					slide = if core then self.rng:NextNumber(0.26, 0.42) else 0.06,
					phase = self.rng:NextNumber(0, 6.28),
				})
			end
		end

		local cavityDepth = cfg.CavityDepth
		local color2 = tile.Color:Lerp(Color3.new(0.02, 0.02, 0.03), 0.78)

		for _, v in ipairs({
			{ 0, -r + 0.15, 2 * r, 0.3 },
			{ 0, r - 0.15, 2 * r, 0.3 },
			{ -r + 0.15, 0, 0.3, 2 * r },
			{ r - 0.15, 0, 0.3, 2 * r },
		}) do
			newPart(self.folder, {
				Name = "CavityWall", Color = color2, Material = Enum.Material.Slate,
				Size = Vector3.new(v[3], cavityDepth, v[4]), CFrame = self.frame
					* CFrame.new(v[1], -1.1 - cavityDepth / 2 + 0.02, v[2]),
			})
		end
		self.bottom = newPart(self.folder, {
			Name = "CavityBottom", Color = color2, Material = Enum.Material.Slate,
			Size = Vector3.new(2 * r, 0.4, 2 * r), CFrame = self.frame * CFrame.new(0, -cavityDepth - 0.2, 0),
		})
		self.glowPlate = newPart(self.folder, {
			Name = "CavityGlow", Color = color, Material = Enum.Material.Neon, Transparency = 1,
			Size = Vector3.new(2 * holeHalf, 0.1, 2 * holeHalf), CFrame = self.frame
				* CFrame.new(0, -cavityDepth + 0.06, 0),
		})
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(0, 1.5, 0)
		attachment.Parent = self.glowPlate
		self.light = Instance.new("PointLight")
		self.light.Color = color
		self.light.Range = 14
		self.light.Brightness = 0
		self.light.Shadows = false
		self.light.Parent = attachment

		local part = newPart(self.folder, {
			Name = "GapDust",
			Transparency = 1,
			Size = Vector3.new(2 * holeHalf, 0.2, 2 * holeHalf),
			CFrame = self.frame * CFrame.new(0, -0.4, 0),
		})
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
		particleEmitter.Color = ColorSequence.new(tile.Color:Lerp(Color3.new(1, 1, 1), 0.35))
		particleEmitter.LightInfluence = 0.7
		particleEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.6),
			NumberSequenceKeypoint.new(1, 2.2),
		})
		particleEmitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		})
		particleEmitter.Lifetime = NumberRange.new(0.8, 1.4)
		particleEmitter.Speed = NumberRange.new(1.5, 3.5)
		particleEmitter.SpreadAngle = Vector2.new(25, 25)
		particleEmitter.EmissionDirection = Enum.NormalId.Top
		particleEmitter.Rate = 0
		particleEmitter.Parent = part
		self.gapDust = particleEmitter

		local color3 = tile.Color:Lerp(Color3.new(0, 0, 0), 0.82)
		for i = 1, 7 do
			local ang = (i - 1) / 7 * math.pi * 2 + self.rng:NextNumber(-0.3, 0.3)
			local len = self.rng:NextNumber(r * 0.7, r * 1.25)
			local part2 = newPart(self.folder, {
				Name = "Crack", Color = color3, Material = Enum.Material.SmoothPlastic, Size = Vector3.new(0.14, 0.04, 0.01),
				CFrame = self.frame,
			})
			table.insert(self.cracks, { part = part2, ang = ang, len = len, delay = self.rng:NextNumber(0, 0.25) })
		end
	else
		self.frame = CFrame.new(position)
	end
	return self
end

function GroundBreak.Impact(vector: Vector3, color: Color3?, parent)
	local v = color or Color3.fromRGB(150, 130, 110)
	local impactFx = Instance.new("Folder")
	impactFx.Name = "ImpactFx"
	impactFx.Parent = parent
	local part = newPart(impactFx, {
		Name = "Shockwave", Shape = Enum.PartType.Cylinder, Color = v:Lerp(Color3.new(1, 1, 1), 0.4),
		Material = Enum.Material.SmoothPlastic, Transparency = 0.55, Size = Vector3.new(0.12, 1, 1),
		CFrame = CFrame.new(vector + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, 0, math.rad(90)),
	})
	TweenService:Create(part, TweenInfo.new(0.38, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.12, 5.5, 5.5),
		Transparency = 1,
	}):Play()
	local part2 = newPart(impactFx, {
		Name = "Dust",
		Transparency = 1,
		Size = Vector3.new(5, 0.3, 5),
		CFrame = CFrame.new(vector + Vector3.new(0, 0.2, 0)),
	})
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	particleEmitter.Color = ColorSequence.new(v:Lerp(Color3.new(1, 1, 1), 0.3))
	particleEmitter.LightInfluence = 0.7
	particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 2.2) })
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.6),
		NumberSequenceKeypoint.new(1, 1),
	})
	particleEmitter.Lifetime = NumberRange.new(0.45, 0.75)
	particleEmitter.Speed = NumberRange.new(3, 6)
	particleEmitter.SpreadAngle = Vector2.new(80, 80)
	particleEmitter.EmissionDirection = Enum.NormalId.Top
	particleEmitter.Shape = Enum.ParticleEmitterShape.Disc
	particleEmitter.Drag = 3
	particleEmitter.Acceleration = Vector3.new(0, -2, 0)
	particleEmitter.Rate = 0
	particleEmitter.Parent = part2
	particleEmitter:Emit(7)

	local random = Random.new()
	local list = {}
	for _ = 1, 4 do
		local number = random:NextNumber(0.18, 0.35)
		local part3 = newPart(impactFx, {
			Name = "Debris", Color = v:Lerp(Color3.new(0, 0, 0), random:NextNumber(0, 0.25)), Material = Enum.Material.Slate,
			Size = Vector3.new(number, number, number), CFrame = CFrame.new(vector + Vector3.new(0, 0.3, 0)),
		})
		local angle = random:NextNumber(0, 2 * math.pi)
		table.insert(list, {
			p = part3, v = Vector3.new(
				math.cos(angle) * random:NextNumber(3, 7),
				random:NextNumber(6, 11),
				math.sin(angle) * random:NextNumber(3, 7)
			),
			spin = Vector3.new(random:NextNumber(-9, 9), random:NextNumber(-9, 9), random:NextNumber(-9, 9)),
		})
	end
	local startTime = os.clock()
	local lastTime = startTime
	local heartbeatConnection
	heartbeatConnection = game:GetService("RunService").Heartbeat:Connect(function()
		local now = os.clock()
		local elapsed = math.min(now - lastTime, 0.05)
		lastTime = now
		local elapsed2 = now - startTime
		for _, item in ipairs(list) do
			if item.p.Parent then
				item.v += Vector3.new(0, -55, 0) * elapsed
				local position = item.p.Position + item.v * elapsed
				if position.Y < vector.Y + item.p.Size.Y / 2 then
					position = Vector3.new(position.X, vector.Y + item.p.Size.Y / 2, position.Z)
					item.v = Vector3.new(item.v.X * 0.45, math.abs(item.v.Y) * 0.25, item.v.Z * 0.45)
				end
				item.p.CFrame = CFrame.new(position)
					* item.p.CFrame.Rotation
					* CFrame.Angles(item.spin.X * elapsed, item.spin.Y * elapsed, item.spin.Z * elapsed)
				local p = item.p
				local v = (elapsed2 - 0.6) / 0.3
				p.Transparency = smooth(v)
			end
		end
		if elapsed2 > 1 then
			heartbeatConnection:Disconnect()
			impactFx:Destroy()
		end
	end)
	task.delay(2.5, function()
		if impactFx.Parent then impactFx:Destroy() end
	end)
	return impactFx
end

function GroundBreak:Update(p: number, data)
	if not self.tile then return end
	local _rng = self.rng
	local clamp01_2 = clamp01((p - data.CrackStart) / (data.CrackEnd - data.CrackStart))
	for _, crack in ipairs(self.cracks) do
		local ratio = (clamp01_2 - crack.delay) / (1 - crack.delay)
		local smoothed = smooth(ratio)
		local product = crack.len * smoothed
		local vector3 = Vector3.new(math.cos(crack.ang), 0, math.sin(crack.ang))
		crack.part.Size = Vector3.new(0.14, 0.04, math.max(product, 0.01))
		crack.part.CFrame = self.frame
			* CFrame.lookAt(
				vector3 * (0.3 + product / 2) + Vector3.new(0, 0.025, 0),
				vector3 * 10 + Vector3.new(0, 0.025, 0)
			)
		crack.part.Transparency = if product < 0.05 or self.burst then 1 else 0
	end

	local ratio = (p - data.ShiftStart) / (data.ShiftEnd - data.ShiftStart)
	local smoothed = smooth(ratio)
	local ratio2 = (p - data.EggPeek) / (data.EggBurst - data.EggPeek)
	local smoothed2 = smooth(ratio2)
	local product = (clamp01((p - data.CrackStart) / 0.4) * 0.025 + smoothed * 0.03 + smoothed2 * 0.05)
		* (self.burst and 0 or 1)
	if not self.burst then
		for _, chunk in ipairs(self.chunks) do
			local sum = chunk.rise * smoothed + (if chunk.core then 0.5 * smoothed2 else 0.08 * smoothed2)
			local product2 = chunk.tilt * (smoothed + (chunk.core and 0.4 or 0.2) * smoothed2)
			local cross = Vector3.yAxis:Cross(chunk.radial)
			local product3 = Vector3.new(
				math.sin(p * 41 + chunk.phase),
				math.sin(p * 37 + chunk.phase * 2),
				math.cos(p * 43 + chunk.phase)
			)
				* product
			local product4 = chunk.radial * (chunk.slide or 0) * (smoothed + 1.7 * smoothed2)
			chunk.part.CFrame = self.frame
				* chunk.rest
				* CFrame.new(product3 + Vector3.yAxis * sum + product4)
				* CFrame.fromAxisAngle(cross, product2)
		end
	end

	local ratio3 = (p - data.GlowStart) / (data.EggBurst - data.GlowStart)
	local smoothed3 = smooth(ratio3)
	if self.light then
		local remaining = if self.burst then math.max(0, 1 - (p - self.burstT) / 1.5) else 1
		self.light.Brightness = (0.6 + 4.5 * smoothed3) * remaining
		self.glowPlate.Transparency = 1 - 0.85 * smoothed3 * remaining
	end
	if self.gapDust then
		self.gapDust.Rate = if self.burst then 0 else smoothed * 10 + smoothed2 * 16
	end

	if self.burst then
		local now = os.clock()
		local elapsed = math.min(now - (self.lastStep or now), 0.05)
		self.lastStep = now
		local difference = p - self.burstT
		for _, v in ipairs(self.debris) do
			if v.part.Parent then
				v.v += Vector3.new(0, -48, 0) * elapsed
				v.part.CFrame = (v.part.CFrame + v.v * elapsed)
					* CFrame.Angles(v.spin.X * elapsed, v.spin.Y * elapsed, v.spin.Z * elapsed)
				local y = v.part.Position.Y
				if y < self.surfaceY + 0.3 and v.v.Y < 0 then
					v.v = Vector3.new(v.v.X * 0.4, math.abs(v.v.Y) * 0.2, v.v.Z * 0.4)
					v.part.CFrame = v.part.CFrame + Vector3.new(0, self.surfaceY + 0.3 - y, 0)
				end
				local part = v.part
				local v2 = (difference - 1.1) / 0.6
				part.Transparency = smooth(v2)
			end
		end

		local sum = math.sin(math.pi * clamp01(difference / 0.35)) * (1 - clamp01(difference / 0.35))
			+ clamp01(difference / 0.35)
		for _, chunk in ipairs(self.chunks) do
			if not chunk.core then
				local cross = Vector3.yAxis:Cross(chunk.radial)
				chunk.part.CFrame = self.frame
					* chunk.rest
					* CFrame.new(Vector3.yAxis * (chunk.rise + 0.12 * sum))
					* CFrame.fromAxisAngle(cross, chunk.tilt * 1.4 + math.rad(6) * sum)
			end
		end
	end
end

function GroundBreak:Burst(burstT: number)
	if self.burst or not self.tile then return end
	self.burst = true
	self.burstT = burstT
	self.lastStep = os.clock()
	for _, chunk in ipairs(self.chunks) do
		if chunk.core then
			table.insert(self.debris, {
				part = chunk.part,
				v = chunk.radial * self.rng:NextNumber(5, 10) + Vector3.yAxis * self.rng:NextNumber(10, 16),
				spin = Vector3.new(self.rng:NextNumber(-6, 6), self.rng:NextNumber(-6, 6), self.rng:NextNumber(-6, 6)),
			})
		end
	end
	local part = newPart(self.folder, {
		Name = "BurstDust",
		Transparency = 1,
		Size = Vector3.new(6, 0.3, 6),
		CFrame = self.frame * CFrame.new(0, 0.2, 0),
	})
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	particleEmitter.Color = ColorSequence.new(self.tile.Color:Lerp(Color3.new(1, 1, 1), 0.35))
	particleEmitter.LightInfluence = 0.7
	particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.4), NumberSequenceKeypoint.new(1, 4.5) })
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	particleEmitter.Lifetime = NumberRange.new(0.9, 1.6)
	particleEmitter.Speed = NumberRange.new(6, 12)
	particleEmitter.SpreadAngle = Vector2.new(60, 60)
	particleEmitter.EmissionDirection = Enum.NormalId.Top
	particleEmitter.Shape = Enum.ParticleEmitterShape.Disc
	particleEmitter.Drag = 2.5
	particleEmitter.Rate = 0
	particleEmitter.Parent = part
	particleEmitter:Emit(22)
	local particleEmitter2 = Instance.new("ParticleEmitter")
	particleEmitter2.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter2.Color = ColorSequence.new(Color3.new(1, 1, 1), self.glow)
	particleEmitter2.LightEmission = 1
	particleEmitter2.LightInfluence = 0
	particleEmitter2.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
	particleEmitter2.Lifetime = NumberRange.new(0.5, 0.9)
	particleEmitter2.Speed = NumberRange.new(8, 16)
	particleEmitter2.SpreadAngle = Vector2.new(50, 50)
	particleEmitter2.EmissionDirection = Enum.NormalId.Top
	particleEmitter2.Drag = 2
	particleEmitter2.Rate = 0
	particleEmitter2.Parent = part
	particleEmitter2:Emit(26)
	local part2 = newPart(self.folder, {
		Name = "BurstRing", Shape = Enum.PartType.Cylinder, Color = self.glow, Material = Enum.Material.Neon, Transparency = 0.25, Size = Vector3.new(0.12, 2, 2),
		CFrame = CFrame.new(self.frame.Position + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, math.rad(90)),
	})
	TweenService:Create(part2, TweenInfo.new(0.55, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.12, 14, 14),
		Transparency = 1,
	}):Play()
end

function GroundBreak:Mouth()
	return self.frame.Position
end
function GroundBreak:Bottom()
	return (self.frame * CFrame.new(0, -self.cfg.CavityDepth, 0)).Position
end

function GroundBreak:Destroy()
	for _, v in ipairs(self.hidden) do
		pcall(setHidden, v, false)
	end
	self.hidden = {}
	if self.folder then self.folder:Destroy() end
end

return GroundBreak