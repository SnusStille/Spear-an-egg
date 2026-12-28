local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ThrowMath = require(Shared:WaitForChild("ThrowMath"))
local SpearVFX = require(Shared:WaitForChild("SpearVFX"))
local ThrowCamera = require(script.Parent:WaitForChild("ThrowCamera"))

local WeaponStyle = require(Shared:WaitForChild("WeaponStyle"))

local TwinsThrow = {}
TwinsThrow.SpearId = "Elemental_Twins"
TwinsThrow.FIRE = "Elemental_Fire_Spear"
TwinsThrow.WATER = "Elemental_Water_Spear"
TwinsThrow.RELEASE = 2.1
TwinsThrow.CameraEnabled = true
TwinsThrow.EffectsEnabled = true

TwinsThrow.SND = {
	WindUp = "rbxassetid://77810860917249",
	Release = "rbxassetid://90811868765661",
	Fusion = "rbxassetid://80452419564792",
	Stomp = "rbxassetid://113018903742596",
}
local _ = { WindUp = 0, Release = 0.17, Fusion = 0.07, Stomp = 0.03 }
local volumes = { WindUp = 0.85, Release = 1, Fusion = 0.95, Stomp = 0.45 }

local _ = Color3.fromRGB(255, 120, 40)
local _ = Color3.fromRGB(235, 52, 24)
local _ = Color3.fromRGB(120, 225, 255)
local _ = Color3.fromRGB(30, 140, 255)
local _ = Color3.fromRGB(255, 250, 235)
local _ = Color3.new(1, 1, 1)
local function setOf(spearId)
	return WeaponStyle.DualSet(spearId) or WeaponStyle.DualSet("Elemental_Twins")
end

local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end
local function smooth(p: number)
	p = clamp01(p)
	return p * p * (3 - p * 2)
end
local function sineInOut(value: number): number
	return 0.5 - math.cos(math.pi * clamp01(value)) * 0.5
end
local function inOutCubic(p: number)
	p = clamp01(p)

	return if p < 0.5 then p * 4 * p * p else 1 - (p * -2 + 2) ^ 3 / 2
end

local function effectsFolder()
	return Workspace:FindFirstChild("Effects") or Workspace
end

local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local sounds = {}
task.spawn(function()
	local sounds2 = {}
	for k, soundId in pairs(TwinsThrow.SND) do
		if soundId ~= "" then
			local sound = Instance.new("Sound")
			sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
			sound.Name = "TwinsSfxTemplate_" .. k
			sound.SoundId = soundId
			sound.Volume = 0
			sound.Parent = SoundService
			sounds[k] = sound
			table.insert(sounds2, sound)
		end
	end
	if #sounds2 > 0 then
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(sounds2) end)
	end

	for _, sound in ipairs(sounds2) do
		sound:Play()
		task.delay(0.2, function() sound:Stop() end)
	end
end)

local function sfx(key: string, value: number?, parent, throwAudio)
	local soundId = TwinsThrow.SND[key]
	if not soundId or soundId == "" then return nil end
	local sound = sounds[key]
	local instance = if sound then sound:Clone() else Instance.new("Sound")
	instance.Name = "TwinsSfx_" .. key
	instance.SoundId = soundId
	instance.Looped = false
	instance.Volume = volumes[key] or 1
	if parent then
		instance.RollOffMode = Enum.RollOffMode.InverseTapered
		instance.RollOffMinDistance = 18
		instance.RollOffMaxDistance = 260
		instance.Volume *= 0.7
		instance.Parent = parent
	else
		local soundServiceSfx = SoundService:FindFirstChild("SFX")
		if soundServiceSfx and soundServiceSfx:IsA("SoundGroup") then
			instance.SoundGroup = soundServiceSfx
		end
		instance.Parent = SoundService
	end
	if throwAudio then
		instance.PlaybackSpeed = math.clamp(throwAudio.speed or 1, 0.85, 1.12)
		if throwAudio.high then
			local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
			local low = throwAudio.low or 0
			local high = throwAudio.high
			equalizerSoundEffect.LowGain = low
			equalizerSoundEffect.MidGain = 0
			equalizerSoundEffect.HighGain = high
			equalizerSoundEffect.Parent = instance
		end
	end
	instance.TimePosition = math.max(0, value or 0)
	instance:Play()
	instance.Ended:Once(function() instance:Destroy() end)
	task.delay(8, function()
		if instance.Parent then instance:Destroy() end
	end)
	return instance
end

local function part(cframe: CFrame, name: string)
	local part2 = Instance.new("Part")
	part2.Name = name
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.CastShadow = false
	part2.Transparency = 1
	part2.Size = Vector3.new(0.2, 0.2, 0.2)
	part2.CFrame = cframe
	part2.Parent = effectsFolder()
	return part2
end

local function emitter(parent, items)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Rate = 0
	particleEmitter.Rotation = NumberRange.new(0, 360)
	for k, item in pairs(items) do
		particleEmitter[k] = item
	end
	particleEmitter.Parent = parent
	return particleEmitter
end

local function ns(a: number, b: number): NumberSequence
	return NumberSequence.new(a, b)
end
local function nsk(list): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], item[2]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end

local function tipOf(instance)
	local spearHandle = instance and instance:FindFirstChild("SpearHandle")
	if not spearHandle then return nil end
	local tip_Att = spearHandle:FindFirstChild("Tip_Att")
	return if tip_Att then tip_Att.WorldPosition else spearHandle.Position
end

local count = 0
local list = {}

function TwinsThrow.Cancel()
	count += 1
	RunService:UnbindFromRenderStep("TwinsThrowCam")
	for _, callback in ipairs(list) do
		pcall(callback)
	end
	table.clear(list)
end

function TwinsThrow.PlayCamera(data)
	TwinsThrow.Cancel()
	local thisCount = count
	local currentCamera = Workspace.CurrentCamera
	local root, character = data.root, data.character
	local t0 = data.t0 or os.clock()
	local result = setOf(character:GetAttribute("SpearId"))
	local rHot = result.rHot
	local rDeep = result.rDeep
	local lHot = result.lHot
	local lDeep = result.lDeep
	local rLight = result.rLight
	local lLight = result.lLight
	local throwAudio = result.throwAudio
	local vector3 = Vector3.new(data.fieldDirection.X, 0, data.fieldDirection.Z)
	local unit = if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, -1)
	local unit2 = unit:Cross(Vector3.yAxis).Unit
	local fieldOfView = currentCamera.FieldOfView
	local cframe = currentCamera.CFrame
	local function live(): boolean
		return count == thisCount and character.Parent ~= nil and root.Parent ~= nil
	end
	local lastTime = -math.huge
	local v2 = 0
	local flag = false

	sfx("WindUp", 0, nil, throwAudio)
	task.delay(
		math.max(0, TwinsThrow.RELEASE - 0.17 / (if throwAudio and throwAudio.speed then throwAudio.speed else 1)),
		function()
			if live() then
				sfx("Release", 0, nil, throwAudio)
			end
		end
	)

	if TwinsThrow.CameraEnabled then
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		local function orbitOf(cframe: CFrame, vector3: Vector3): (number, number, number)
			local vector = cframe.Position - vector3
			local dot = vector:Dot(-unit)
			local vectorDot = vector:Dot(unit2)
			return math.deg(math.atan2(vectorDot, dot)), math.sqrt(dot * dot + vectorDot * vectorDot), vector.Y
		end
		local head = character:FindFirstChild("Head")
		local leftFoot = character:FindFirstChild("LeftFoot")
		local y, clamped = -0.4, 1
		if head and leftFoot then
			local y2 = head.Position.Y + head.Size.Y / 2
			local y3 = leftFoot.Position.Y - leftFoot.Size.Y / 2
			y = (y2 + y3) / 2 - root.Position.Y + 0.3
			clamped = math.clamp((y2 - y3) / 5.2, 0.75, 2)
		end
		local vector3_2 = Vector3.new(0, y, 0)
		local v3, v4, y2 = orbitOf(cframe, root.Position + vector3_2)

		local list2 = {
			{ 0.55, 194, clamped * 9.6, clamped * 0.9, -2, 0 },
			{ 1.46, 201, clamped * 7, clamped * 1.15, -9, 1.4 },
			{ 1.64, 202, clamped * 6.7, clamped * 1.2, -10, 1.6 },
			{ 1.84, 196, clamped * 7.4, clamped * 1, -6, 0.4 },
		}
		local release = TwinsThrow.RELEASE

		currentCamera.CameraType = Enum.CameraType.Scriptable
		local x = math.random() * 100
		RunService:BindToRenderStep("TwinsThrowCam", Enum.RenderPriority.Camera.Value + 4, function()
			if not live() then
				RunService:UnbindFromRenderStep("TwinsThrowCam")
			elseif data.isHandedOff() then
				RunService:UnbindFromRenderStep("TwinsThrowCam")

				if not flag then
					flag = true
					pcall(ThrowCamera.Kick, 9, 0.35, 5)
				end
			else
				local elapsed = os.clock() - t0
				local origin = root.Position + vector3_2
				local aimCFrame = data.aimCFrame()
				local v, v5, y = orbitOf(aimCFrame, origin)
				local degrees, sum, y3, v6, degrees2
				local alpha, v7 = 0, 0
				if elapsed < list2[1][1] then
					local result = sineInOut(elapsed / list2[1][1])
					degrees = v3 + (list2[1][2] - v3) * result
					sum = v4 + (list2[1][3] - v4) * result
					y3 = y2 + (list2[1][4] - y2) * result
					v6 = list2[1][5] * result
					degrees2 = 0
					local progress = elapsed / (list2[1][1] * 0.8)
					alpha = 1 - smooth(progress)
				elseif elapsed < list2[4][1] then
					local i = 1
					while elapsed > list2[i + 1][1] do
						i += 1
					end
					local item, item2 = list2[i], list2[i + 1]
					local v8
					if i == 3 then
						v8 = inOutCubic((elapsed - item[1]) / (item2[1] - item[1]))
					else
						v8 = sineInOut((elapsed - item[1]) / (item2[1] - item[1]))
					end
					degrees = item[2] + (item2[2] - item[2]) * v8
					sum = item[3] + (item2[3] - item[3]) * v8
					y3 = item[4] + (item2[4] - item[4]) * v8
					v6 = item[5] + (item2[5] - item[5]) * v8
					degrees2 = item[6] + (item2[6] - item[6]) * v8
				else
					local item = list2[4]
					local ratio = (elapsed - item[1]) / (release - item[1])
					local result = inOutCubic(ratio)
					local v8 = v
					while v8 - item[2] > 180 do
						v8 -= 360
					end
					while v8 - item[2] < -180 do
						v8 += 360
					end
					degrees = item[2] + (v8 - item[2]) * result
					sum = item[3] + (v5 - item[3]) * result + math.sin(result * math.pi) * 0.9
					y3 = item[4] + (y - item[4]) * result + math.sin(result * math.pi) * 0.45
					v6 = item[5] * (1 - result) + math.sin(result * math.pi) * 12
					degrees2 = item[6] * (1 - result)
					local v9 = (result - 0.2) / 0.8
					alpha = smooth(v9)

					local v10 = (result - 0.55) / 0.45
					v7 = smooth(v10) * 1.6
				end
				local angle = math.rad(degrees)
				local position = origin
					+ (-unit * math.cos(angle) + unit2 * math.sin(angle)) * sum
					+ Vector3.new(0, y3, 0)
				local filterDescendantsInstances = { character, effectsFolder() }
				for _ = 1, 4 do
					raycastParams.FilterDescendantsInstances = filterDescendantsInstances
					local raycastResult = Workspace:Raycast(origin, position - origin, raycastParams)
					if not raycastResult then
						break
					end
					local instance = raycastResult.Instance
					if instance:IsA("BasePart") and instance.Transparency >= 0.9 then
						table.insert(filterDescendantsInstances, instance)
					else
						position = raycastResult.Position + (origin - position).Unit * 0.4
						break
					end
				end
				local direction = (origin + unit * 0.4 - position).Unit
				local v8 = direction:Lerp(aimCFrame.LookVector, alpha)
				if v8.Magnitude < 0.001 then v8 = aimCFrame.LookVector end
				local cframe = CFrame.lookAt(position, position + v8.Unit) * CFrame.Angles(0, 0, math.rad(degrees2))
				if elapsed >= release then
					cframe = aimCFrame
					v6 = 0
				end
				cframe += cframe.LookVector * v7
				local elapsed2 = os.clock() - lastTime
				if elapsed2 < 0.16 and not ThrowCamera.ReducedMotion() then
					local product = v2 * (1 - elapsed2 / 0.16) ^ 2
					cframe *= CFrame.new(
						math.noise(x, elapsed2 * 60) * product * 0.18,
						math.noise(x + 3, elapsed2 * 60) * product * 0.22,
						0
					)
						* CFrame.Angles(
							math.noise(x + 7, elapsed2 * 55) * product * 0.012,
							math.noise(x + 9, elapsed2 * 55) * product * 0.012,
							0
						)
				end
				currentCamera.CFrame = cframe
				currentCamera.FieldOfView = fieldOfView + v6
			end
		end)
		table.insert(list, function()
			RunService:UnbindFromRenderStep("TwinsThrowCam")
			if not data.isHandedOff() then currentCamera.FieldOfView = fieldOfView end
		end)
	end
	task.delay(3.2, function()
		if count == thisCount and data.isHandedOff() then TwinsThrow.Cancel() end
	end)

	if not TwinsThrow.EffectsEnabled then return end
	local equippedSpear = character:FindFirstChild("EquippedSpear")
	local equippedSpearL = character:FindFirstChild("EquippedSpearL")
	local function tipAtt(instance)
		local spearHandle = instance and instance:FindFirstChild("SpearHandle")
		return spearHandle and spearHandle:FindFirstChild("Tip_Att")
	end

	local parent = tipAtt(equippedSpear)
	local parent2 = tipAtt(equippedSpearL)
	local emitter2 = parent and emitter(parent, {
		Name = "TwinsChargeEmbers",
		Color = ColorSequence.new(rLight, rHot),
		Size = nsk({ { 0, 0.22 }, { 1, 0 } }), Transparency = ns(0.1, 1),
		Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(1.5, 4),
		SpreadAngle = Vector2.new(180, 180),
		Acceleration = Vector3.new(0, 6, 0),
		Drag = 2,
	})
	local emitter3 = parent2 and emitter(parent2, {
		Name = "TwinsChargeDrops",
		Color = ColorSequence.new(lLight, lHot),
		Size = nsk({ { 0, 0.16 }, { 1, 0.04 } }), Transparency = ns(0.15, 1),
		Lifetime = NumberRange.new(0.35, 0.55), Speed = NumberRange.new(1, 3),
		SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, result.lGrav * 0.47, 0),
	})
	local v3 = if v then 18 else 34
	local heartbeatConnection = RunService.Heartbeat:Connect(function()
		local elapsed = os.clock() - t0
		local v = (elapsed - 0.6) / 0.86
		local product = smooth(v) * (1 - smooth((elapsed - 2.02) / 0.08))
		if emitter2 then emitter2.Rate = v3 * product end
		if emitter3 then emitter3.Rate = v3 * 0.8 * product end
	end)
	table.insert(list, function()
		heartbeatConnection:Disconnect()
		for _, instance in ipairs({ emitter2, emitter3 }) do
			if instance then
				instance.Enabled = false
				task.delay(0.7, function() instance:Destroy() end)
			end
		end
	end)
	task.delay(2.4, function()
		if count ~= thisCount then return end
		heartbeatConnection:Disconnect()
		if emitter2 then emitter2.Enabled = false end
		if emitter3 then emitter3.Enabled = false end
	end)

	local function slashTrail(instance, light: Color3, deep: Color3, lifetime: number): Instance?
		local spearHandle = instance and instance:FindFirstChild("SpearHandle")
		local tip_Att = spearHandle and spearHandle:FindFirstChild("Tip_Att")
		if not spearHandle or not tip_Att then return nil end
		local twinsSlashBase = Instance.new("Attachment")
		twinsSlashBase.Name = "TwinsSlashBase"
		twinsSlashBase.Position = tip_Att.Position * 0.35
		twinsSlashBase.Parent = spearHandle
		local twinsSlashTrail = Instance.new("Trail")
		twinsSlashTrail.Name = "TwinsSlashTrail"
		twinsSlashTrail.Attachment0 = tip_Att
		twinsSlashTrail.Attachment1 = twinsSlashBase
		twinsSlashTrail.Color = ColorSequence.new(light, deep)
		twinsSlashTrail.LightEmission = 1
		twinsSlashTrail.LightInfluence = 0
		twinsSlashTrail.Lifetime = lifetime
		twinsSlashTrail.MinLength = 0.05
		twinsSlashTrail.Transparency = nsk({ { 0, 0.25 }, { 0.6, 0.6 }, { 1, 1 } })
		twinsSlashTrail.Enabled = false
		twinsSlashTrail.Parent = spearHandle
		table.insert(list, function()
			twinsSlashTrail:Destroy()
			twinsSlashBase:Destroy()
		end)
		return twinsSlashTrail
	end
	local twinsSlashTrail = slashTrail(equippedSpear, rLight, rDeep, 0.16)
	local twinsSlashTrail2 = slashTrail(equippedSpearL, lLight, lDeep, 0.24)
	task.delay(1.6, function()
		if not live() then
			return
		end
		if twinsSlashTrail then twinsSlashTrail.Enabled = true end
		if twinsSlashTrail2 then twinsSlashTrail2.Enabled = true end
	end)
	task.delay(TwinsThrow.RELEASE + 0.02, function()
		if twinsSlashTrail then twinsSlashTrail.Enabled = false end
		if twinsSlashTrail2 then twinsSlashTrail2.Enabled = false end
		task.delay(0.4, function()
			if twinsSlashTrail then twinsSlashTrail:Destroy() end
			if twinsSlashTrail2 then twinsSlashTrail2:Destroy() end
		end)
	end)

	task.delay(1.82, function()
		if not live() then
			return
		end
		lastTime, v2 = os.clock(), 1
		sfx("Stomp", 0.03, nil, throwAudio)
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = { character, effectsFolder() }
		local leftFoot = character:FindFirstChild("LeftFoot")
		local origin = (leftFoot and leftFoot.Position or root.Position) + Vector3.yAxis
		local raycastResult = Workspace:Raycast(origin, Vector3.new(0, -8, 0), raycastParams)
		if not raycastResult then return end
		local part2 = part(CFrame.new(raycastResult.Position + Vector3.new(0, 0.15, 0)), "TwinsStompDust")
		local particleEmitter = emitter(part2, {
			Texture = "rbxasset://textures/particles/smoke_main.dds", LightEmission = 0, LightInfluence = 1,

			Color = ColorSequence.new(Color3.fromRGB(210, 200, 180)),
			Size = nsk({ { 0, 0.8 }, { 1, 2.6 } }), Transparency = nsk({ { 0, 0.55 }, { 1, 1 } }),
			Lifetime = NumberRange.new(0.45, 0.75), Speed = NumberRange.new(7, 11), Drag = 6,
			SpreadAngle = Vector2.new(5, 180), EmissionDirection = Enum.NormalId.Top,
		})
		particleEmitter:Emit(if v then 8 else 14)
		task.delay(1.2, function() part2:Destroy() end)
	end)

	task.delay(TwinsThrow.RELEASE - 0.02, function()
		if not live() then
			return
		end
		local position = tipOf(equippedSpear)
		local position2 = tipOf(equippedSpearL)
		local function burst(position: Vector3?, light: Color3, deep: Color3, y: number)
			if not position then return end
			local part2 = part(CFrame.new(position), "TwinsReleaseBurst")
			local particleEmitter = emitter(part2, {
				Color = ColorSequence.new(light, deep), Size = nsk({ { 0, 0.35 }, { 1, 0 } }), Transparency = ns(0, 1),
				Lifetime = NumberRange.new(0.25, 0.45), Speed = NumberRange.new(10, 20), Drag = 4,
				SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, y, 0),
			})
			particleEmitter:Emit(if v then 10 else 18)
			task.delay(0.8, function() part2:Destroy() end)
		end
		burst(position, rLight, rDeep, result.rGrav)
		burst(position2, lLight, lDeep, result.lGrav)
	end)
end

local list2 = {}

local function spearCopy(childName: string)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local spears = assets and assets:FindFirstChild("Spears")
	local spear = spears and spears:FindFirstChild(childName)
	if not spear then return nil, 1 end
	local spearClone = spear:Clone()
	for _, descendant in ipairs(spearClone:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = descendant.Name == "SpearHandle"
			descendant.CanCollide, descendant.CanQuery, descendant.CanTouch = false, false, false
			descendant.LocalTransparencyModifier = 0
		elseif descendant:IsA("Sound") or descendant:IsA("Script") or descendant:IsA("LocalScript") then
			descendant:Destroy()
		end
	end
	return spearClone, spearClone:GetScale()
end

function TwinsThrow.FusionTime(duration: number): number
	return math.min(duration * 0.38, 0.62)
end

function TwinsThrow.Attach(object, _, data)
	local traj = object.traj
	if not traj then return end
	local duration = traj.Duration
	local fusionTime = TwinsThrow.FusionTime(duration)
	local result = setOf(object.model and object.model:GetAttribute("SpearId"))
	local rHot = result.rHot
	local rDeep = result.rDeep
	local lHot = result.lHot
	local lDeep = result.lDeep
	local core = result.core
	local lLight = result.lLight
	local throwAudio = result.throwAudio
	local twinsFlyingFire, v2 = spearCopy(result.R)
	local twinsFlyingWater, v3 = spearCopy(result.L)
	if not twinsFlyingFire or not twinsFlyingWater then
		object:Reveal()
		return
	end
	local spearHandle = twinsFlyingFire:FindFirstChild("SpearHandle")
	local spearHandle2 = twinsFlyingWater:FindFirstChild("SpearHandle")
	local heldScale = twinsFlyingFire:GetAttribute("HeldScale") or 1
	local own = data.own == true
	local instances = {}

	local done = false

	local cframeAt = ThrowMath.CFrameAt(traj, 0)
	twinsFlyingFire:PivotTo(data.heldR or cframeAt * CFrame.new(0.6, 0, 0))
	twinsFlyingWater:PivotTo(data.heldL or cframeAt * CFrame.new(-0.6, 0, 0))
	twinsFlyingFire.Name, twinsFlyingWater.Name = "TwinsFlyingFire", "TwinsFlyingWater"
	twinsFlyingFire.Parent, twinsFlyingWater.Parent = effectsFolder(), effectsFolder()
	table.insert(instances, twinsFlyingFire)
	table.insert(instances, twinsFlyingWater)
	if heldScale ~= 1 then
		twinsFlyingFire:ScaleTo(v2 * heldScale)
		twinsFlyingWater:ScaleTo(v3 * heldScale)
	end
	local success, result2 = pcall(SpearVFX.StartFlight, twinsFlyingFire, not own)
	local success2, result3 = pcall(SpearVFX.StartFlight, twinsFlyingWater, not own)
	local result4 = if success then result2 else nil
	local result5 = if success2 then result3 else nil

	local function streak(parent, color: Color3, deep: Color3)
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(-0.12, 0, 0.4)
		attachment.Parent = parent
		local attachment2 = Instance.new("Attachment")
		attachment2.Position = Vector3.new(0.12, 0, 0.4)
		attachment2.Parent = parent
		local twinsHelixTrail = Instance.new("Trail")
		twinsHelixTrail.Name = "TwinsHelixTrail"
		twinsHelixTrail.Attachment0 = attachment
		twinsHelixTrail.Attachment1 = attachment2
		twinsHelixTrail.Color = ColorSequence.new(color, deep)
		twinsHelixTrail.LightEmission = 1
		twinsHelixTrail.LightInfluence = 0
		twinsHelixTrail.FaceCamera = true
		twinsHelixTrail.Lifetime = if own then 0.22 else 0.4
		twinsHelixTrail.MinLength = 0.1
		twinsHelixTrail.WidthScale = nsk({ { 0, 1 }, { 1, 0.05 } })
		twinsHelixTrail.Transparency = nsk({ { 0, 0.15 }, { 1, 1 } })
		twinsHelixTrail.Parent = parent
		return twinsHelixTrail
	end
	streak(spearHandle, core, rDeep)
	streak(spearHandle2, lLight, lDeep)

	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(0, 0, -result.coreZ)
	attachment.Parent = spearHandle
	local attachment2 = Instance.new("Attachment")
	attachment2.Position = Vector3.new(0, 0, -result.coreZ)
	attachment2.Parent = spearHandle2
	local twinsEnergyBridge = Instance.new("Beam")
	twinsEnergyBridge.Name = "TwinsEnergyBridge"
	twinsEnergyBridge.Attachment0 = attachment
	twinsEnergyBridge.Attachment1 = attachment2
	twinsEnergyBridge.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rHot), ColorSequenceKeypoint.new(0.5, core), ColorSequenceKeypoint.new(1, lHot),
	})
	twinsEnergyBridge.LightEmission = 1
	twinsEnergyBridge.LightInfluence = 0
	twinsEnergyBridge.FaceCamera = true
	twinsEnergyBridge.Segments = 12
	twinsEnergyBridge.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	twinsEnergyBridge.TextureSpeed = 3
	twinsEnergyBridge.TextureLength = 1.5
	twinsEnergyBridge.Width0, twinsEnergyBridge.Width1 = 0, 0
	twinsEnergyBridge.Transparency = nsk({ { 0, 1 }, { 0.15, 0.3 }, { 0.5, 0.1 }, { 0.85, 0.3 }, { 1, 1 } })
	twinsEnergyBridge.Enabled = false
	twinsEnergyBridge.Parent = spearHandle

	local function cleanup()
		if done then return end
		done = true
		if result4 then pcall(function() result4:Stop() end) end
		if result5 then pcall(function() result5:Stop() end) end
		for _, instance in ipairs(instances) do
			if instance.Parent then instance:Destroy() end
		end
	end
	local v4 = { stop = cleanup }
	table.insert(list2, v4)

	local flag = false
	local renderSteppedConnection

	local function fuse(cframe: CFrame)
		flag = true
		cleanup()
		object:Reveal()

		task.spawn(function()
			local model = object.model
			while model and model.Parent and not object.landed do
				task.wait(0.05)
			end
			if model and model.Parent then model:SetAttribute("TwinsLanded", true) end
		end)

		local handle = object.handle
		local vizScale = object.vizScale or 1
		local twinsFusionFx = Instance.new("Attachment")
		twinsFusionFx.Name = "TwinsFusionFx"
		twinsFusionFx.Position = Vector3.new(0, 0, -1.9 * vizScale)
		twinsFusionFx.Parent = handle
		local twinsFusionFlash = Instance.new("BillboardGui")
		twinsFusionFlash.Name = "TwinsFusionFlash"
		twinsFusionFlash.Adornee = twinsFusionFx
		twinsFusionFlash.AlwaysOnTop = false
		twinsFusionFlash.LightInfluence = 0
		twinsFusionFlash.Size = UDim2.fromScale(10 * vizScale, 10 * vizScale)
		twinsFusionFlash.Parent = twinsFusionFx
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.Size = UDim2.fromScale(1, 1)
		imageLabel.Image = "rbxasset://textures/particles/sparkles_main.dds"
		imageLabel.ImageColor3 = core
		imageLabel.Parent = twinsFusionFlash
		local pointLight = Instance.new("PointLight")
		pointLight.Color = core
		pointLight.Brightness = 5
		pointLight.Range = 16
		pointLight.Shadows = false
		pointLight.Parent = twinsFusionFx
		local particleEmitter = emitter(twinsFusionFx, {
			Name = "TwinsFusionRing",
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, core),
				ColorSequenceKeypoint.new(0.5, rHot),
				ColorSequenceKeypoint.new(1, lHot),
			}),
			Size = nsk({ { 0, 0.5 }, { 1, 0 } }), Transparency = ns(0, 1),
			Lifetime = NumberRange.new(0.25, 0.4), Speed = NumberRange.new(22, 30), Drag = 7,
			SpreadAngle = Vector2.new(0, 180), EmissionDirection = Enum.NormalId.Right,
			LockedToPart = true,
		})
		particleEmitter:Emit(if v then 26 else 44)
		TweenService:Create(imageLabel, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			ImageTransparency = 1,
		}):Play()
		TweenService:Create(twinsFusionFlash, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromScale(2 * vizScale, 2 * vizScale),
		}):Play()
		TweenService:Create(pointLight, TweenInfo.new(0.55), { Brightness = 0 }):Play()
		task.delay(0.9, function() twinsFusionFx:Destroy() end)
		local part2 = part(cframe, "TwinsFusionWake")
		local v5 = if v then 0.55 else 1

		local particleEmitter2 = emitter(part2, {
			Name = "TwinsSteam", Texture = "rbxasset://textures/particles/smoke_main.dds", LightEmission = 0.15, LightInfluence = 0.6,

			Color = ColorSequence.new(result.mistA, result.mistB),
			Size = nsk({ { 0, 1.2 }, { 1, 5 } }), Transparency = nsk({ { 0, 0.45 }, { 1, 1 } }),
			Lifetime = NumberRange.new(0.8, 1.3), Speed = NumberRange.new(4, 9), Drag = 3,
			SpreadAngle = Vector2.new(180, 180),
			Acceleration = Vector3.new(0, 3, 0),
		})
		local particleEmitter3 = emitter(part2, {
			Name = "TwinsEmbers",
			Color = ColorSequence.new(core, rDeep),
			Size = nsk({ { 0, 0.3 }, { 1, 0 } }), Transparency = ns(0, 1),
			Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(14, 26), Drag = 3,
			SpreadAngle = Vector2.new(180, 180),
			Acceleration = Vector3.new(0, -18, 0),
		})
		local particleEmitter4 = emitter(part2, {
			Name = "TwinsDroplets",
			Color = ColorSequence.new(lLight, lHot),
			Size = nsk({ { 0, 0.22 }, { 1, 0.06 } }), Transparency = ns(0.05, 1),
			Lifetime = NumberRange.new(0.5, 0.8), Speed = NumberRange.new(12, 22), Drag = 2,
			SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, result.lGrav * 1.4, 0),
		})
		particleEmitter2:Emit(math.floor(v5 * 14))
		particleEmitter3:Emit(math.floor(v5 * 26))
		particleEmitter4:Emit(math.floor(v5 * 24))
		particleEmitter2.Rate, particleEmitter3.Rate, particleEmitter4.Rate = v5 * 30, v5 * 60, v5 * 50
		local startTime = os.clock()
		local renderSteppedConnection
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local elapsed = os.clock() - startTime
			if elapsed > 0.28 or not handle.Parent then
				renderSteppedConnection:Disconnect()
				particleEmitter2.Enabled, particleEmitter3.Enabled, particleEmitter4.Enabled = false, false, false
				task.delay(1.4, function() part2:Destroy() end)
				return
			end
			part2.CFrame = handle.CFrame * CFrame.new(0, 0, -1.9 * vizScale)
			local remaining = 1 - elapsed / 0.28
			particleEmitter2.Rate, particleEmitter3.Rate, particleEmitter4.Rate = v5 * 30 * remaining, v5 * 60 * remaining, v5 * 50 * remaining
		end)

		if own then
			sfx("Fusion", 0.07, nil, throwAudio)
			pcall(ThrowCamera.Kick, 4, 0.25, 6)
		end
	end

	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if done or flag then
			renderSteppedConnection:Disconnect()
			return
		end
		if object.landed or not object.handle or not object.handle.Parent then
			renderSteppedConnection:Disconnect()
			if not flag then
				cleanup()
				object:Reveal()
			end
			return
		end
		local time = object.opts.getTime()
		if time < 0 then return end
		local cframe = ThrowMath.CFrameAt(traj, math.min(time, duration))
		if time >= fusionTime then
			fuse(cframe)
			renderSteppedConnection:Disconnect()
			return
		end
		local ratio = time / fusionTime
		local vizScale = object.vizScale or heldScale
		local product = 1.55 * vizScale * (1 - smooth((ratio - 0.18) / 0.82)) ^ 1.15
		local v = math.rad(630) * ratio ^ 1.85
		local function lane(p: number, p2: number)
			local angle = v + p
			local v5 = math.rad(7) * (product / (1.55 * vizScale))
			return cframe
				* CFrame.new(math.cos(angle) * product, math.sin(angle) * product, 0)
				* CFrame.fromAxisAngle(Vector3.new(-math.sin(angle), math.cos(angle), 0), v5)
				* CFrame.Angles(0, 0, p2 * time)
		end
		local cframe2 = lane(0, 5)
		local cframe3 = lane(math.pi, -5)
		if time < 0.2 then
			local scaledTime = time / 0.2
			local alpha = smooth(scaledTime)
			if data.heldR then cframe2 = data.heldR:Lerp(cframe2, alpha) end
			if data.heldL then cframe3 = data.heldL:Lerp(cframe3, alpha) end
		end

		if math.abs(vizScale - (twinsFlyingFire:GetAttribute("_twSc") or heldScale)) > 0.004 then
			twinsFlyingFire:ScaleTo(v2 * vizScale)
			twinsFlyingWater:ScaleTo(v3 * vizScale)
			twinsFlyingFire:SetAttribute("_twSc", vizScale)
		end
		spearHandle.CFrame = cframe2
		spearHandle2.CFrame = cframe3
		if result4 then pcall(function() result4:Update() end) end
		if result5 then pcall(function() result5:Update() end) end

		local v5 = (ratio - 0.55) / 0.45
		local smoothed = smooth(v5)
		twinsEnergyBridge.Enabled = smoothed > 0.01
		if twinsEnergyBridge.Enabled then
			local width = (smoothed * 0.9 + 0.25) * vizScale
			twinsEnergyBridge.Width0 = width
			twinsEnergyBridge.Width1 = width
			twinsEnergyBridge.CurveSize0 = math.sin(time * 40) * 0.6 * (1 - smoothed)
			twinsEnergyBridge.CurveSize1 = -math.sin(time * 37) * 0.6 * (1 - smoothed)
		end
	end)
	table.insert(instances, attachment)
end

function TwinsThrow.CancelFusions()
	for _, item in ipairs(list2) do
		pcall(item.stop)
	end
	table.clear(list2)
end

function TwinsThrow.HeldPair(instance): (Instance?, Instance?)
	if not instance then return nil, nil end
	return instance:FindFirstChild("EquippedSpear"), (instance:FindFirstChild("EquippedSpearL"))
end

function TwinsThrow.Is(instance): boolean
	return instance ~= nil and WeaponStyle.DualSet(instance:GetAttribute("SpearId")) ~= nil
end

function TwinsThrow.ForcedPerfect(instance)
	return instance ~= nil and WeaponStyle.AutoPerfect(instance:GetAttribute("SpearId"))
end

return TwinsThrow