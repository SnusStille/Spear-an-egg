local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local SpearVFXProfiles = require(script.Parent.SpearVFXProfiles)
local SpearVFX = {}

local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local v2 = if v then 0.65 else 1
local count = 0
local count2 = 0
local v3 = if v then 5 else 10
local v4 = if v then 4 else 8
local maxDistance = if v then 140 else 230
local maxDistance2 = if v then 120 else 180
SpearVFX.IdleRange = if v then 46 else 68
SpearVFX.IdleLimit = if v then 4 else 8

local function parentForEffects()
	return Workspace:FindFirstChild("Effects") or Workspace
end

local function profileFor(instance)
	local spearVFXProfile = instance:GetAttribute("SpearVFXProfile")
	return if type(spearVFXProfile) == "string" then SpearVFXProfiles[spearVFXProfile] else nil
end

local customFor

local result
local function overlay()
	if result == nil then
		local auraOverlay = script.Parent:FindFirstChild("SpearVFXCustom")
			and script.Parent.SpearVFXCustom:FindFirstChild("_AuraOverlay")
		local success, result2 = pcall(function() return auraOverlay and require(auraOverlay) end)
		result = if success and result2 then result2 else false
		if not success then warn("[SpearVFX] aura overlay failed:", result2) end
	end
	return result or nil
end
function SpearVFX.IsSupported(instance): boolean
	local overlay2 = overlay()
	if overlay2 and overlay2.Has(instance) then return true end
	local profile = profileFor(instance)
	if profile and profile.Module then return customFor(profile) ~= nil end
	return profile ~= nil
end

local function near(position, maxDistance): boolean
	local currentCamera = Workspace.CurrentCamera
	return currentCamera ~= nil and (currentCamera.CFrame.Position - position).Magnitude <= maxDistance
end

local SpearVFXCustom = script.Parent:FindFirstChild("SpearVFXCustom")
local byModule = {}
function customFor(p)
	if not p or type(p.Module) ~= "string" or not SpearVFXCustom then return nil end
	local v = byModule[p.Module]
	if v == nil then
		local child = SpearVFXCustom:FindFirstChild(p.Module)
		local success = false
		local result
		if child then success, result = pcall(require, child) end
		if not success then warn("[SpearVFX] custom module failed:", p.Module, result) end

		v = if success then result else false
		byModule[p.Module] = v
	end
	return v or nil
end

local function customIdle(p, instance)
	local success, result = pcall(p.StartIdle, instance)
	if not success then
		warn("[SpearVFX] idle:", result)
		return nil
	end
	if not result then return nil end
	local functions = {}
	function functions:Update(p)
		if result.Update then
			local success, result2 = pcall(result.Update, result, p)
			if not success then warn("[SpearVFX] idle:", result2) end
		end
	end
	function functions:Destroy()
		pcall(result.Destroy, result)
	end
	return functions
end

local function customFlight(p, instance, p2)
	local spearHandle = instance:FindFirstChild("SpearHandle")
	if not spearHandle or not spearHandle:IsA("BasePart") then return nil end
	local class = {}
	local v
	local endTime = 0
	local flag = false
	local done = false
	local function release()
		if not v then return end
		pcall(v.Stop, v)
		v = nil
		count -= 1
	end
	function class:Update()
		if flag or done then return end
		local now = os.clock()
		if now >= endTime then
			endTime = now + 0.15
			if not near(spearHandle.Position, maxDistance) then
				release()
			elseif not v and count < v3 then
				local success, result = pcall(p.StartFlight, instance, p2)
				if success and result then
					v = result
					count += 1
				elseif not success then
					done = true
					warn("[SpearVFX] flight:", result)
				end
			end
		end
		if v then
			local success, result = pcall(v.Update, v, now)
			if not success then
				done = true
				warn("[SpearVFX] flight:", result)
				release()
			end
		end
	end
	function class:Stop()
		if flag then return end
		flag = true
		release()
	end
	class:Update()
	return class
end

local function attach(parent, name, position)
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.Position = position
	attachment.Parent = parent
	return attachment
end

local function emitAt(parent, data, emissionDirection)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Name = data.Name
	particleEmitter.Texture = data.Texture
	particleEmitter.Color = data.Color
	particleEmitter.Size = data.Size
	particleEmitter.Transparency = data.Transparency
	particleEmitter.LightEmission = data.LightEmission
	particleEmitter.LightInfluence = 0.18
	particleEmitter.Lifetime = data.Lifetime
	particleEmitter.Speed = data.Speed
	particleEmitter.Drag = data.Drag or 2
	particleEmitter.Acceleration = data.Acceleration or Vector3.zero
	particleEmitter.EmissionDirection = emissionDirection
	particleEmitter.SpreadAngle = Vector2.new(data.Spread, data.Spread)
	particleEmitter.Rotation = NumberRange.new(-180, 180)
	particleEmitter.RotSpeed = NumberRange.new(-55, 55)
	particleEmitter.Rate = (data.Rate or 0) * v2
	particleEmitter.Enabled = data.Rate ~= nil
	particleEmitter.Parent = parent
	if data.Burst then
		local burstCount = math.max(1, math.floor(data.Burst * v2 + 0.5))
		particleEmitter:SetAttribute("BurstCount", burstCount)
		particleEmitter:Emit(burstCount)
	end
	return particleEmitter
end

local function sparkArc(parent, position, position2, position3, arc)
	local list = {
		attach(parent, "SpearArcStart", position),
		attach(parent, "SpearArcBend", position2),
		attach(parent, "SpearArcEnd", position3),
	}

	local spearElectricArcs = {}
	for i = 1, 2 do
		local spearElectricArc = Instance.new("Beam")
		spearElectricArc.Name = "SpearElectricArc"
		spearElectricArc.Attachment0 = list[i]
		spearElectricArc.Attachment1 = list[i + 1]
		spearElectricArc.Color = arc.Color
		spearElectricArc.FaceCamera = true
		spearElectricArc.Segments = 1
		spearElectricArc.Width0 = arc.Width
		spearElectricArc.Width1 = arc.Width * 0.6
		spearElectricArc.Transparency = NumberSequence.new(0.22)
		spearElectricArc.LightEmission = 0.9
		spearElectricArc.LightInfluence = 0
		spearElectricArc.Parent = list[i]
		spearElectricArcs[i] = spearElectricArc
	end
	return list, spearElectricArcs
end

local function leafFrom(spear_Head, p)
	local emeraldLeaf = spear_Head:Clone()
	for _, surfaceAppearance in emeraldLeaf:GetChildren() do
		if not surfaceAppearance:IsA("SurfaceAppearance") then surfaceAppearance:Destroy() end
	end
	emeraldLeaf.Name = "EmeraldLeaf"
	emeraldLeaf.Anchored = true
	emeraldLeaf.CanCollide = false
	emeraldLeaf.CanTouch = false
	emeraldLeaf.CanQuery = false
	emeraldLeaf.CastShadow = false
	emeraldLeaf.LocalTransparencyModifier = 0
	emeraldLeaf.Transparency = 0
	emeraldLeaf.Size = spear_Head.Size * p
	return emeraldLeaf
end

local function startIdleBase(instance)
	local profile = profileFor(instance)
	local custom = customFor(profile)
	if custom then return customIdle(custom, instance) end
	if profile and profile.Module then return nil end
	local spearHandle = instance:FindFirstChild("SpearHandle")
	local spear_Head = instance:FindFirstChild("Spear_Head", true)
	if not (profile and spearHandle and spearHandle:IsA("BasePart") and spear_Head and spear_Head:IsA("MeshPart")) then
		return nil
	end

	local localPoint = spearHandle.CFrame:PointToObjectSpace(spear_Head.Position)
	local attachment = attach(spearHandle, "SpearIdleVFX", localPoint)
	emitAt(attachment, profile.Idle, Enum.NormalId.Top)
	local emeraldLeafs = {}
	if profile.FloatingLeaves then
		for i = 1, if v then 2 else 3 do
			local emeraldLeaf = leafFrom(spear_Head, i * 0.027 + 0.2)
			emeraldLeaf.CFrame = spear_Head.CFrame
			emeraldLeaf.Parent = parentForEffects()
			emeraldLeafs[i] = emeraldLeaf
		end
	end

	local instances, spearElectricArcs
	if profile.Arc then
		instances, spearElectricArcs = sparkArc(spearHandle, localPoint, localPoint, localPoint, profile.Arc)
		for _, spearElectricArc in spearElectricArcs do
			spearElectricArc.Enabled = false
		end
	end
	local now = os.clock()
	local functions = {}
	function functions:Update(p)
		local timeLeft = p - now
		for i, emeraldLeaf in emeraldLeafs do
			local sum = timeLeft * 2.2 + i * math.pi * 2 / #emeraldLeafs
			local position = localPoint + Vector3.new(
				math.cos(sum) * 0.55,
				math.sin(sum) * 0.46,
				math.sin(timeLeft * 2.8 + i) * 0.52
			)
			emeraldLeaf.CFrame = spearHandle.CFrame * CFrame.new(position) * CFrame.Angles(0.5 + sum * 0.7, sum, 0.8)
		end
		if instances then
			local enabled = timeLeft % 0.72 < 0.15
			if enabled then
				local sign = if math.floor(timeLeft / 0.72) % 2 == 0 then 1 else -1
				instances[1].Position = localPoint + Vector3.new(sign * 0.31, 0.13, 0.36)
				instances[2].Position = localPoint + Vector3.new(sign * 0.53, -0.15, -0.06)
				instances[3].Position = localPoint + Vector3.new(sign * 0.19, 0.1, -0.46)
			end
			for _, spearElectricArc in spearElectricArcs do
				spearElectricArc.Enabled = enabled
			end
		end
	end
	function functions:Destroy()
		attachment:Destroy()
		for _, emeraldLeaf in emeraldLeafs do
			emeraldLeaf:Destroy()
		end
		if instances then
			for _, instance in instances do
				instance:Destroy()
			end
		end
	end
	return functions
end

function SpearVFX.StartIdle(instance)
	if typeof(instance) == "Instance" and instance:GetAttribute("VfxBase") ~= true then
		instance:SetAttribute("VfxBase", true)
		for _, descendant in ipairs(instance:GetDescendants()) do
			descendant:SetAttribute("Base", true)
		end
	end
	local success, result = pcall(startIdleBase, instance)
	if not success then
		warn("[SpearVFX] idle failed:", result)
		result = nil
	end
	local overlay2 = overlay()
	local v = if overlay2 then overlay2.Start(instance) else nil
	if not v then return result end
	local functions = {}
	function functions:Update(p)
		if result then result:Update(p) end
	end
	function functions:Destroy()
		if result then result:Destroy() end
		v.Destroy()
	end
	return functions
end

function SpearVFX.StartFlight(instance, p)
	local profile = profileFor(instance)
	local custom = customFor(profile)
	if custom then return customFlight(custom, instance, p) end
	if profile and profile.Module then return nil end
	local spearHandle = instance:FindFirstChild("SpearHandle")
	if not profile or not spearHandle or not spearHandle:IsA("BasePart") then return nil end

	local class = {}
	local endTime = 0
	local instances
	local flag = false
	local function detach()
		if not instances then return end
		for _, instance in instances do
			instance:Destroy()
		end
		instances = nil
		count -= 1
	end
	function class:Update()
		if flag then return end
		local now = os.clock()
		if now < endTime then return end
		endTime = now + 0.15
		if not near(spearHandle.Position, maxDistance) then
			detach()
			return
		end
		if instances or count >= v3 then return end
		local spear_Head = instance:FindFirstChild("Spear_Head", true)
		local localPoint
		if spear_Head and spear_Head:IsA("BasePart") then
			localPoint = spearHandle.CFrame:PointToObjectSpace(spear_Head.Position)
		else
			localPoint = Vector3.new(0, 0, -1)
		end
		local attachment = attach(spearHandle, "SpearFlightVFX", localPoint)
		emitAt(attachment, profile.Flight, Enum.NormalId.Back)
		instances = { attachment }
		count += 1

		local trailBottom_Att = spearHandle:FindFirstChild("TrailBottom_Att")
		local position
		if trailBottom_Att and trailBottom_Att:IsA("Attachment") then
			position = trailBottom_Att.Position
		else
			position = Vector3.new(0, 0, 0.6)
		end

		if not p then position *= 0.5 end
		local product = Vector3.xAxis * profile.Trail.Width * (p and 0.5 or 0.37)
		local attachment0 = attach(spearHandle, "SpearTrailLeft", position - product)
		local attachment1 = attach(spearHandle, "SpearTrailRight", position + product)
		local spearVariantTrail = Instance.new("Trail")
		spearVariantTrail.Name = "SpearVariantTrail"
		spearVariantTrail.Attachment0 = attachment0
		spearVariantTrail.Attachment1 = attachment1
		spearVariantTrail.Color = profile.Trail.Color
		spearVariantTrail.Lifetime = if p then profile.Trail.Lifetime else 0.12
		spearVariantTrail.LightEmission = profile.Trail.LightEmission
		spearVariantTrail.LightInfluence = 0.08
		spearVariantTrail.FaceCamera = true
		spearVariantTrail.MinLength = 0.12
		spearVariantTrail.MaxLength = if p then (if v then 19 else 30) else 5
		spearVariantTrail.WidthScale = NumberSequence.new(1, 0.04)
		spearVariantTrail.Transparency = NumberSequence.new(if p then 0.17 else 0.43, 1)
		spearVariantTrail.Parent = spearHandle
		table.insert(instances, spearVariantTrail)
		table.insert(instances, attachment0)
		table.insert(instances, attachment1)
	end
	function class:Stop()
		if flag then return end
		flag = true
		detach()
	end
	class:Update()
	return class
end

function SpearVFX.Impact(instance, position, seed): boolean
	local profile = profileFor(instance)
	if not profile then return false end
	local custom = customFor(profile)
	if custom then
		if count2 >= v4 or not near(position, maxDistance2) then
			return true
		end
		local success, result = pcall(custom.Impact, instance, position, seed or 0)
		if not success then
			warn("[SpearVFX] impact:", result)
			return false
		end
		count2 += 1
		task.delay(if type(result) == "number" then result else 3, function() count2 -= 1 end)
		return true
	end
	if profile.Module then return false end
	if count2 >= v4 or not near(position, maxDistance2) then
		return true
	end

	local part = Instance.new("Part")
	part.Name = "SpearImpact_" .. instance:GetAttribute("SpearVFXProfile")
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.CFrame = CFrame.new(position)
		* CFrame.Angles(if position.Z < 0 and math.abs(position.X) <= 70 then 0.16183743123842292 else 0, 0, 0)
		* CFrame.new(0, 0.15, 0)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Parent = parentForEffects()
	count2 += 1
	part.Destroying:Once(function() count2 -= 1 end)
	Debris:AddItem(part, 0.8)
	local attachment = attach(part, "SpearImpactVFX", Vector3.zero)
	for _, data in profile.Impact do
		emitAt(attachment, data, Enum.NormalId.Top)
	end
	local random = Random.new(seed)
	local spear_Head = instance:FindFirstChild("Spear_Head", true)
	if profile.FloatingLeaves and spear_Head and spear_Head:IsA("MeshPart") then
		for i = 1, if v then 2 else 3 do
			local sum = i * 2.4 + random:NextNumber(-0.35, 0.35)
			local vector3 = Vector3.new(math.cos(sum), 0, math.sin(sum))
			local emeraldLeaf = leafFrom(spear_Head, random:NextNumber(0.24, 0.34))
			emeraldLeaf.CFrame = part.CFrame * CFrame.Angles(0.5, sum, 0.4)
			emeraldLeaf.Parent = part
			local cframe = emeraldLeaf.CFrame + vector3 * 0.75 + Vector3.new(0, 0.65, 0)
			local cframe2 = CFrame.new(position + vector3 * 2 + Vector3.new(0, 0.25, 0))
				* CFrame.Angles(1.3, sum + 0.9, 1.1)
			local tween = TweenService:Create(
				emeraldLeaf,
				TweenInfo.new(0.17, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ CFrame = cframe }
			)
			tween.Completed:Once(function()
				if emeraldLeaf.Parent then
					TweenService:Create(emeraldLeaf, TweenInfo.new(0.37), { CFrame = cframe2, Transparency = 1 }):Play()
				end
			end)
			tween:Play()
		end
	elseif profile.Arc then
		for i = 1, if v then 1 else 2 do
			local angle = random:NextNumber(0, 2 * math.pi)
			local vector3 = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local instances = sparkArc(
				part,
				Vector3.new(0, 0.28, 0),
				vector3 * 0.68 + Vector3.new(0, 0.8, 0),
				vector3 * 1.65 + Vector3.new(0, 0.22, 0),
				profile.Arc
			)
			task.delay(i * 0.02 + 0.14, function()
				for _, instance in instances do
					instance:Destroy()
				end
			end)
		end
	end
	return true
end

return SpearVFX