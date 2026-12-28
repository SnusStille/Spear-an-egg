local EventFx = {}
EventFx.__index = EventFx

local color = Color3.fromRGB(255, 206, 110)
local color2 = Color3.fromRGB(255, 244, 214)

local function emitter(
	parent,
	texture: string,
	color: Color3,
	size,
	lifetime: NumberRange,
	speed: NumberRange,
	transparency
)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = texture
	particleEmitter.Color = ColorSequence.new(color)
	particleEmitter.Size = size
	particleEmitter.Lifetime = lifetime
	particleEmitter.Speed = speed
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Rate = 0
	particleEmitter.Enabled = true
	particleEmitter.LockedToPart = false
	particleEmitter.Transparency = transparency or NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Parent = parent
	return particleEmitter
end

function EventFx.new(parent)
	local self = setmetatable({ active = {} }, EventFx)
	local adminEventFx = Instance.new("Part")
	adminEventFx.Name = "AdminEventFx"
	adminEventFx.Anchored = true
	adminEventFx.CanCollide = false
	adminEventFx.CanQuery = false
	adminEventFx.CanTouch = false
	adminEventFx.Transparency = 1
	adminEventFx.Size = Vector3.new(0.2, 0.2, 0.2)
	adminEventFx.CFrame = CFrame.new(0, -4000, 0)
	adminEventFx.Parent = parent
	self.host = adminEventFx
	local attachment = Instance.new("Attachment")
	attachment.Parent = adminEventFx
	self.att = attachment
	self.flash = emitter(
		attachment,
		"rbxassetid://112127736032554",
		color2,
		NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.6),
			NumberSequenceKeypoint.new(0.3, 1.6),
			NumberSequenceKeypoint.new(1, 0),
		}),
		NumberRange.new(0.22, 0.28),
		NumberRange.new(0, 0)
	)
	self.spark = emitter(
		attachment,
		"rbxasset://textures/particles/sparkles_main.dds",
		color,
		NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.16), NumberSequenceKeypoint.new(1, 0) }),
		NumberRange.new(0.35, 0.6),
		NumberRange.new(0.6, 1.8)
	)
	self.glint = emitter(
		attachment,
		"rbxassetid://74067789537595",
		color2,
		NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.25, 1.4),
			NumberSequenceKeypoint.new(1, 0),
		}),
		NumberRange.new(0.38, 0.42),
		NumberRange.new(0, 0)
	)
	self.glint.RotSpeed = NumberRange.new(90, 120)
	self.mote = emitter(
		attachment,
		"rbxassetid://112127736032554",
		color,
		NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.3, 0.12),
			NumberSequenceKeypoint.new(1, 0),
		}),
		NumberRange.new(1, 1.6),
		NumberRange.new(0.4, 1)
	)
	self.mote.Acceleration = Vector3.new(0, 1.2, 0)
	self.dust = emitter(
		attachment,
		"rbxassetid://112127736032554",
		Color3.fromRGB(196, 214, 150),
		NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1.4) }),
		NumberRange.new(0.5, 0.8),
		NumberRange.new(1.5, 3),
		NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
	)
	self.dust.LightEmission = 0
	self.dust.LightInfluence = 1
	self.dust.SpreadAngle = Vector2.new(80, 10)
	self.dust.Acceleration = Vector3.new(0, -2, 0)
	local adminEventFxLight = Instance.new("Part")
	adminEventFxLight.Name = "AdminEventFxLight"
	adminEventFxLight.Anchored = true
	adminEventFxLight.CanCollide = false
	adminEventFxLight.CanQuery = false
	adminEventFxLight.CanTouch = false
	adminEventFxLight.Transparency = 1
	adminEventFxLight.Size = Vector3.new(0.2, 0.2, 0.2)
	adminEventFxLight.CFrame = CFrame.new(0, -4000, 0)
	adminEventFxLight.Parent = parent
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Range = 7
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = adminEventFxLight
	self.lightPart = adminEventFxLight
	self.light = pointLight
	return self
end

function EventFx:_emitAt(object, worldPosition: Vector3, count: number)
	self.att.WorldPosition = worldPosition
	object:Emit(count)
end

function EventFx:Resonance(t0: number, p, gripD: number, headD: number, p2: number)
	table.insert(self.active, { kind = "res", t0 = t0, f = p, gripD = gripD, headD = headD, k = p2, fired = {} })
end

function EventFx:StanceWave(t0: number, items)
	table.insert(self.active, { kind = "wave", t0 = t0, items = items, fired = {} })
end

function EventFx:Update(p: number)
	local flag = false
	for i = #self.active, 1, -1 do
		local entry = self.active[i]
		local difference = p - entry.t0
		if entry.kind == "res" then
			if difference >= 0 and difference < 1.2 then
				local result = entry.f(p)
				if result then
					if not entry.fired.flash then
						entry.fired.flash = true
						self:_emitAt(self.flash, result.Position + result.UpVector * entry.gripD, 1)
						self:_emitAt(
							self.spark,
							result.Position + result.UpVector * entry.gripD,
							math.floor(6 * entry.k)
						)
					end
					local clamped = math.clamp(difference / 0.5, 0, 1)
					local sum = entry.gripD + (entry.headD - entry.gripD) * (clamped * clamped * (3 - clamped * 2))
					if difference < 0.62 then
						flag = true
						self.lightPart.CFrame = CFrame.new(result.Position + result.UpVector * sum)
						self.light.Brightness = 3.2 * entry.k * math.sin(math.pi * math.clamp(difference / 0.62, 0, 1))
						if math.floor(difference * 40) ~= entry.fired.lastSpark then
							entry.fired.lastSpark = math.floor(difference * 40)
							if difference < 0.5 then
								self:_emitAt(self.spark, result.Position + result.UpVector * sum, 1)
							end
						end
					end
					if difference >= 0.5 and not entry.fired.glint then
						entry.fired.glint = true
						self:_emitAt(self.glint, result.Position + result.UpVector * entry.headD, 1)
						self:_emitAt(
							self.mote,
							result.Position + result.UpVector * entry.headD,
							math.floor(5 * entry.k)
						)
					end
				end
			elseif difference >= 1.2 then
				table.remove(self.active, i)
			end
		elseif entry.kind == "wave" then
			local flag2 = false
			for j, item in ipairs(entry.items) do
				if entry.fired[j] then
					continue
				end
				flag2 = true
				if difference >= item.delay then
					entry.fired[j] = true
					if difference < item.delay + 0.3 then
						local result = item.f(p)
						if result and item.glint then
							self:_emitAt(self.glint, result.Position + result.UpVector * item.headD, 1)
						end
						if item.feet then self:_emitAt(self.dust, item.feet, 3) end
					end
				end
			end

			if not flag2 then table.remove(self.active, i) end
		end
	end
	if not flag then self.light.Brightness = 0 end
end

function EventFx:Destroy()
	if self.host then self.host:Destroy() end
	if self.lightPart then self.lightPart:Destroy() end
end

return EventFx