local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local CineAudio = require(script.Parent:WaitForChild("CineAudio"))

local ThrowIntro = {}
ThrowIntro.CameraEnabled = true
ThrowIntro.ShakeEnabled = true
ThrowIntro.EffectsEnabled = true

local v = { Grab = 0.2, Extract = 0.41, Twist = 0.55, Stomp = 0.8, Coil = 0.85, Release = 1.36 }

local v2 = { Twist = 0.28, Coil = 0.55, Hop = 0.66, Stomp = 0.94, Release = 1.36 }

local v3 = {
	T = { 0.16, 0.6, 0.96, 1.12, 1.33 },
	K1 = { 150, 7.2, -0.15, -2, 0 },
	K2 = { 144, 6, -0.05, -8, 1.2 },
	K3 = { 126, 6.6, 0.35, -5, -0.6 },
	K4 = { 112, 5.5, 0.5, -11, 0.6 },
	Burst = 12,
}

local v4 = { Gather = 0.1, Draw = 0.22, Coil = 0.32, Launch = 0.58, Air = 0.7, Stomp = 1.04, Release = 1.36 }

local v5 = {
	T = { 0.14, 0.5, 1.04, 1.2, 1.34 },
	K1 = { 108, 8.4, 0.3, -2, 0 },
	K2 = { 102, 7.4, -0.2, -8, 1.2 },
	K3 = { 134, 10.6, 1.3, 2, -1.5 },
	K4 = { 116, 6.8, -0.45, -11, 0.8 },
	Burst = 16,
}
local cframe = CFrame.new(0.2, -1.1, 0.6) * CFrame.Angles(math.rad(7), 0, 0)

local soundIds = {
	Shing = "rbxassetid://9119747270",
	AirSlide = "rbxassetid://9125497221",
	Cloth = "rbxassetid://9114369930",
	Stomp = "rbxassetid://113018903742596",
	Release = "rbxassetid://107983924181802",
}

local timePositions = {
	[soundIds.Shing] = 0.08,
	[soundIds.AirSlide] = 0.04,
	[soundIds.Cloth] = 0,
	[soundIds.Stomp] = 0.03,
	[soundIds.Release] = 0.17,
}

task.spawn(function()
	local sounds = {}
	for _, soundId in pairs(soundIds) do
		local sound = Instance.new("Sound")
		sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
		sound.SoundId = soundId
		table.insert(sounds, sound)
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(sounds) end)
	for _, sound in ipairs(sounds) do
		sound.Volume = 0
		sound.Parent = SoundService
		sound.TimePosition = timePositions[sound.SoundId] or 0
		sound:Play()
		task.delay(0.5, function() sound:Destroy() end)
	end
end)

local signature = false
local function sfx(soundId: string, volume: number, playbackSpeed: number, duration: number)
	if signature then return end
	local throwIntroSfx = Instance.new("Sound")
	throwIntroSfx.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
	throwIntroSfx.Name = "ThrowIntroSfx"
	throwIntroSfx.SoundId = soundId
	throwIntroSfx.Volume = volume
	throwIntroSfx.PlaybackSpeed = playbackSpeed
	throwIntroSfx.Parent = SoundService
	throwIntroSfx.TimePosition = timePositions[soundId] or 0
	throwIntroSfx:Play()
	throwIntroSfx.Ended:Once(function() throwIntroSfx:Destroy() end)
	task.delay(duration, function()
		if throwIntroSfx.Parent then
			TweenService:Create(throwIntroSfx, TweenInfo.new(0.12), { Volume = 0 }):Play()
			task.delay(0.14, function() throwIntroSfx:Destroy() end)
		end
	end)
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

local count = 0
local list = {}
local lastTime = -math.huge
local v6 = 0

local function effectsFolder()
	return Workspace:FindFirstChild("Effects") or Workspace
end

local function fxPart(cframe: CFrame, name: string)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.CFrame = cframe
	part.Parent = effectsFolder()
	return part
end

local WeaponStyle = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("WeaponStyle"))

local function sparkEmitter(parent)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(205, 232, 255))
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Rate = 0
	particleEmitter.Lifetime = NumberRange.new(0.22, 0.4)
	particleEmitter.Speed = NumberRange.new(0.4, 1.4)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Rotation = NumberRange.new(0, 360)
	particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.32), NumberSequenceKeypoint.new(1, 0) })
	particleEmitter.Transparency = NumberSequence.new(0.1, 1)
	particleEmitter.Parent = parent
	return particleEmitter
end

local function groundUnder(character, origin: Vector3)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { character, effectsFolder() }
	local raycastResult = Workspace:Raycast(origin, Vector3.new(0, -12, 0), raycastParams)
	if not raycastResult then
		return origin - Vector3.new(0, 3, 0), Color3.fromRGB(196, 178, 140)
	end
	local v

	if raycastResult.Instance:IsA("Terrain") then
		local success, result = pcall(function()
			return Workspace.Terrain:GetMaterialColor(raycastResult.Material)
		end)
		v = if success then result else Color3.fromRGB(150, 140, 110)
	else
		v = raycastResult.Instance.Color
	end
	local hue, saturation, value = v:ToHSV()
	return raycastResult.Position, Color3.fromHSV(hue, saturation * 0.45, math.clamp(value * 0.9 + 0.25, 0, 0.95))
end

function ThrowIntro.Cancel()
	count += 1
	RunService:UnbindFromRenderStep("SpearThrowIntro")
	for _, callback in ipairs(list) do
		pcall(callback)
	end
	table.clear(list)
end

function ThrowIntro.Play(data)
	ThrowIntro.Cancel()
	signature = data.signature == true
	local thisCount = count
	local currentCamera = Workspace.CurrentCamera
	local root = data.root
	local character = data.character
	local startTime = os.clock()

	local spearId = character and character:GetAttribute("SpearId")
	local v7 = if WeaponStyle.Has(spearId) then WeaponStyle.Get(spearId) else nil
	local colorSequence = if v7 then ColorSequence.new(v7.trail[1], v7.trail[2]) else nil
	local vector3 = Vector3.new(data.fieldDirection.X, 0, data.fieldDirection.Z)
	local unit = if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, -1)
	local unit2 = unit:Cross(Vector3.yAxis).Unit
	local fieldOfView = currentCamera.FieldOfView
	local currentCameraCFrame = currentCamera.CFrame
	local function live(): boolean
		return count == thisCount and character.Parent ~= nil and root.Parent ~= nil
	end

	local lastEvents = {}
	local dict = {}
	local function fire(key: string)
		if lastEvents[key] or not live() then
			return
		end
		lastEvents[key] = os.clock() - startTime
		local callback = dict[key]
		if callback then task.spawn(callback) end
	end
	local function on(key: string, fn)
		dict[key] = fn
	end
	local tracks = data.tracks
	local v8 = if data.signature then v4 elseif data.ready then v2 else v
	if tracks then
		for _, track in ipairs({ tracks.Draw, tracks.Throw }) do
			if track then
				for k in pairs(v8) do
					local connection = track:GetMarkerReachedSignal(k):Connect(function()
						fire(k)
					end)
					table.insert(list, function() connection:Disconnect() end)
				end
			end
		end
	end
	for k, v9 in pairs(v8) do
		task.delay(v9 + 0.12, function()
			if count == thisCount then
				fire(k)
			end
		end)
	end
	ThrowIntro.LastEvents = lastEvents

	if ThrowIntro.CameraEnabled then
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
			y = (y2 + y3) / 2 - root.Position.Y + 0.15
			clamped = math.clamp((y2 - y3) / 5.2, 0.75, 2)
		end
		local vector3_2 = Vector3.new(0, y, 0)
		local position = root.Position + vector3_2
		local v9, v10, y2 = orbitOf(currentCameraCFrame, position)

		local v11 = math.max(140, v9 + 60)
		local v12 = clamped * 7.6
		local v13 = clamped * 0.9
		local v14 = -2
		local v15 = 136
		local v16 = clamped * 7
		local v17 = clamped * 1.05
		local v18 = -6
		local v19 = 112
		local v20 = clamped * 7.3
		local v21 = clamped * 0.8
		local v22 = -4
		local v23 = 100
		local v24 = clamped * 6.2
		local v25 = clamped * 1
		local v26 = -10
		local v27 = 0
		local v28 = 0
		local v29 = 0
		local v30 = 0
		local duration = 0.22
		local duration2 = 0.45
		local duration3 = 0.85
		local duration4 = 1.1
		local duration5 = 1.33
		local burst = 7
		if data.ready then
			local v31 = if data.signature then v5 else v3
			duration = v31.T[1]
			duration2 = v31.T[2]
			duration3 = v31.T[3]
			duration4 = v31.T[4]
			duration5 = v31.T[5]
			burst = v31.Burst
			v11 = math.max(v31.K1[1], v9 + 60)
			v12 = v31.K1[2] * clamped
			v13 = v31.K1[3] * clamped
			v14 = v31.K1[4]
			v27 = v31.K1[5]
			v15 = v31.K2[1]
			v16 = v31.K2[2] * clamped
			v17 = v31.K2[3] * clamped
			v18 = v31.K2[4]
			v28 = v31.K2[5]
			v19 = v31.K3[1]
			v20 = v31.K3[2] * clamped
			v21 = v31.K3[3] * clamped
			v22 = v31.K3[4]
			v29 = v31.K3[5]
			v23 = v31.K4[1]
			v24 = v31.K4[2] * clamped
			v25 = v31.K4[3] * clamped
			v26 = v31.K4[4]
			v30 = v31.K4[5]
		end
		currentCamera.CameraType = Enum.CameraType.Scriptable
		local x = math.random() * 100

		local lowerTorso = character:FindFirstChild("LowerTorso")
		local offset = if lowerTorso then lowerTorso.Position - root.Position else Vector3.zero
		local sum = Vector3.zero
		local lastElapsed = 0
		RunService:BindToRenderStep("SpearThrowIntro", Enum.RenderPriority.Camera.Value + 4, function()
			if not live() or data.isHandedOff() then
				RunService:UnbindFromRenderStep("SpearThrowIntro")
				return
			end
			local elapsed = os.clock() - startTime
			local origin = root.Position + vector3_2
			if data.signature and lowerTorso then
				local clamped = math.clamp(elapsed - lastElapsed, 0, 0.1)
				local product = (lowerTorso.Position - root.Position - offset)
					* 0.7
					* (1 - smooth((elapsed - duration4) / (duration5 - duration4)))
				sum += (product - sum) * (1 - math.exp(-clamped * 10))
				origin += sum
			end
			lastElapsed = elapsed
			local aimCFrame = data.aimCFrame()
			if data.signature then aimCFrame *= cframe end
			local v, v31, y = orbitOf(aimCFrame, origin)
			local degrees, sum2, y3, v32
			local alpha = 0
			local v33 = 0
			local degrees2

			if duration > elapsed then
				local result = sineInOut(elapsed / duration)
				degrees = v9 + (v11 - v9) * result
				sum2 = v10 + (v12 - v10) * result
				y3 = y2 + (v13 - y2) * result
				v32 = v14 * result
				degrees2 = v27 * result
				local progress = elapsed / (duration * 0.85)
				alpha = 1 - smooth(progress)
			elseif duration2 > elapsed then
				local result = sineInOut((elapsed - duration) / (duration2 - duration))
				degrees = v11 + (v15 - v11) * result
				sum2 = v12 + (v16 - v12) * result
				y3 = v13 + (v17 - v13) * result
				v32 = v14 + (v18 - v14) * result
				degrees2 = v27 + (v28 - v27) * result
			elseif duration3 > elapsed then
				local ratio = (elapsed - duration2) / (duration3 - duration2)
				local result = inOutCubic(ratio)
				degrees = v15 + (v19 - v15) * result
				sum2 = v16 + (v20 - v16) * result
				y3 = v17 + (v21 - v17) * result
				v32 = v18 + (v22 - v18) * result
				degrees2 = v28 + (v29 - v28) * result
			elseif duration4 > elapsed then
				local result = sineInOut((elapsed - duration3) / (duration4 - duration3))
				degrees = v19 + (v23 - v19) * result
				sum2 = v20 + (v24 - v20) * result
				y3 = v21 + (v25 - v21) * result
				v32 = v22 + (v26 - v22) * result
				degrees2 = v29 + (v30 - v29) * result
			else
				local ratio = (elapsed - duration4) / (duration5 - duration4)
				local result = inOutCubic(ratio)
				degrees = v23 + (v - v23) * result
				sum2 = v24 + (v31 - v24) * result + math.sin(result * math.pi) * 0.8
				y3 = v25 + (y - v25) * result + math.sin(result * math.pi) * 0.4
				v32 = v26 * (1 - result) + math.sin(result * math.pi) * burst
				degrees2 = v30 * (1 - result)
				local v34 = (result - 0.2) / 0.8
				alpha = smooth(v34)

				local v35 = (result - 0.55) / 0.45
				v33 = smooth(v35) * (data.ready and 1.6 or 1.1)
			end
			local angle = math.rad(degrees)
			local position = origin + (-unit * math.cos(angle) + unit2 * math.sin(angle)) * sum2 + Vector3.new(0, y3, 0)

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
			local direction = (origin + unit * 0.6 - position).Unit
			local v34 = direction:Lerp(aimCFrame.LookVector, alpha)
			if v34.Magnitude < 0.001 then v34 = aimCFrame.LookVector end
			local cframe2 = CFrame.lookAt(position, position + v34.Unit) * CFrame.Angles(0, 0, math.rad(degrees2))
			if duration5 <= elapsed then cframe2 = aimCFrame end
			cframe2 += cframe2.LookVector * v33

			local elapsed2 = os.clock() - lastTime
			if elapsed2 < 0.14 then
				local product = v6 * (1 - elapsed2 / 0.14) ^ 2
				cframe2 *= CFrame.new(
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
			currentCamera.CFrame = cframe2
			currentCamera.FieldOfView = fieldOfView + v32
		end)
		table.insert(list, function()
			RunService:UnbindFromRenderStep("SpearThrowIntro")
			if not data.isHandedOff() then currentCamera.FieldOfView = fieldOfView end
		end)
	end

	task.delay(2.4, function()
		if count == thisCount and data.isHandedOff() then ThrowIntro.Cancel() end
	end)

	local effectsEnabled = ThrowIntro.EffectsEnabled
	local v9, color = groundUnder(character, root.Position)
	local function tipOf(instance)
		local tip_Att = instance:FindFirstChild("Tip_Att")
		return if tip_Att then tip_Att.WorldPosition else instance.Position
	end

	on("Grab", function()
		sfx(soundIds.Shing, 0.22, 1, 0.75)
	end)
	on("Extract", function()
		if not signature then
			CineAudio.Play("Charge", {
				vol = 0.16,
				speed = 1.1,
				fadeIn = 0.1,
				life = 0.5,
				fadeOut = 0.25,
			})
		end
		if not effectsEnabled then return end
		local heldHandle = data.heldHandle()
		if not heldHandle then return end
		local part = fxPart(CFrame.new(tipOf(heldHandle)), "ThrowGlint")
		local particleEmitter = sparkEmitter(part)
		particleEmitter.Speed = NumberRange.new(0, 0)
		particleEmitter.Lifetime = NumberRange.new(0.18, 0.24)
		particleEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.3, 2.2),
			NumberSequenceKeypoint.new(1, 0),
		})
		particleEmitter.Rotation = NumberRange.new(0, 0)
		particleEmitter.RotSpeed = NumberRange.new(260, 260)
		particleEmitter:Emit(1)
		local particleEmitter2 = sparkEmitter(part)
		particleEmitter2.Speed = NumberRange.new(1, 3)
		particleEmitter2:Emit(5)
		local pointLight = Instance.new("PointLight")
		pointLight.Color = Color3.new(1, 1, 1)
		pointLight.Range = 5
		pointLight.Brightness = 2.5
		pointLight.Shadows = false
		pointLight.Parent = part
		TweenService:Create(pointLight, TweenInfo.new(0.22), { Brightness = 0 }):Play()
		task.delay(0.6, function() part:Destroy() end)
	end)
	on("Twist", function()
		sfx(soundIds.Cloth, 0.24, 1.06, 0.3)
		if data.ready and effectsEnabled then
			for _, childName in ipairs({ "LeftFoot", "RightFoot" }) do
				local child = character:FindFirstChild(childName)
				if child then
					local part = fxPart(CFrame.new(child.Position.X, v9.Y + 0.1, child.Position.Z), "ThrowScuff")
					local particleEmitter = Instance.new("ParticleEmitter")
					particleEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
					particleEmitter.Color = ColorSequence.new(color)
					particleEmitter.LightInfluence = 1
					particleEmitter.Rate = 0
					particleEmitter.EmissionDirection = Enum.NormalId.Top
					particleEmitter.SpreadAngle = Vector2.new(70, 70)
					particleEmitter.Speed = NumberRange.new(2, 4)
					particleEmitter.Drag = 6
					particleEmitter.Lifetime = NumberRange.new(0.35, 0.6)
					particleEmitter.Rotation = NumberRange.new(0, 360)
					particleEmitter.Size = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0.4),
						NumberSequenceKeypoint.new(1, 1.3),
					})
					particleEmitter.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0.62),
						NumberSequenceKeypoint.new(1, 1),
					})
					particleEmitter.Parent = part
					particleEmitter:Emit(5)
					task.delay(0.8, function() part:Destroy() end)
				end
			end
		end
	end)
	on("Hop", function()
		sfx(soundIds.Cloth, 0.2, 1.3, 0.25)
		if not signature then
			CineAudio.Play("Streak2", { vol = 0.25, speed = 1.35, life = 0.35, fadeOut = 0.15 })
		end
	end)
	on("Stomp", function()
		sfx(soundIds.Stomp, 0.2, 1, 1.2)
		if ThrowIntro.ShakeEnabled then lastTime, v6 = os.clock(), 1 end
		if not effectsEnabled then return end
		local leftFoot = character:FindFirstChild("LeftFoot")
		local position = if leftFoot then Vector3.new(leftFoot.Position.X, v9.Y + 0.12, leftFoot.Position.Z) else v9
		local part = fxPart(CFrame.new(position), "ThrowStompBurst")
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
		particleEmitter.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.25), color)
		particleEmitter.LightInfluence = 1
		particleEmitter.Rate = 0
		particleEmitter.EmissionDirection = Enum.NormalId.Top
		particleEmitter.SpreadAngle = Vector2.new(84, 84)
		particleEmitter.Speed = NumberRange.new(7, 12)
		particleEmitter.Drag = 9
		particleEmitter.Acceleration = Vector3.new(0, 1.2, 0)
		particleEmitter.Lifetime = NumberRange.new(0.3, 0.55)
		particleEmitter.Rotation = NumberRange.new(0, 360)
		particleEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.6),
			NumberSequenceKeypoint.new(1, 2.2),
		})
		particleEmitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.45),
			NumberSequenceKeypoint.new(1, 1),
		})
		particleEmitter.Parent = part
		particleEmitter:Emit(18)
		local part2 = Instance.new("Part")
		part2.Shape = Enum.PartType.Cylinder
		part2.Anchored = true
		part2.CanCollide = false
		part2.CanQuery = false
		part2.CanTouch = false
		part2.CastShadow = false
		part2.Material = Enum.Material.SmoothPlastic
		part2.Color = color
		part2.Transparency = 0.4
		part2.Size = Vector3.new(0.1, 0.8, 0.8)
		part2.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
		part2.Parent = effectsFolder()
		TweenService:Create(part2, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = Vector3.new(0.04, 6.5, 6.5),
			Transparency = 1,
		}):Play()
		task.delay(0.9, function()
			part:Destroy()
			part2:Destroy()
		end)
	end)

	local currentThrowIntroEnergy
	local currentThrowIntroLight
	on("Coil", function()
		if not signature then
			CineAudio.Play("Crackle", { vol = 0.12, speed = 1.2, life = 0.5, fadeOut = 0.08 })
			local sound = CineAudio.Play("EnergyHum", {
				vol = 0.22,
				speed = 0.95,
				fadeIn = 0.1,
				life = 0.5,
				fadeOut = 0.08,
			})
			CineAudio.Ramp(sound, { PlaybackSpeed = 1.35 }, 0.5)
		end
		if not effectsEnabled then return end
		local parent = data.heldHandle()
		if not parent then return end
		local throwIntroEnergy = sparkEmitter(parent)
		throwIntroEnergy.Name = "ThrowIntroEnergy"
		if colorSequence then throwIntroEnergy.Color = colorSequence end
		throwIntroEnergy.Shape = Enum.ParticleEmitterShape.Sphere
		throwIntroEnergy.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
		throwIntroEnergy.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		throwIntroEnergy.Speed = NumberRange.new(2.5, 4)
		throwIntroEnergy.Lifetime = NumberRange.new(0.18, 0.28)
		throwIntroEnergy.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.12),
			NumberSequenceKeypoint.new(1, 0.3),
		})
		throwIntroEnergy.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.8),
			NumberSequenceKeypoint.new(1, 0.2),
		})
		currentThrowIntroEnergy = throwIntroEnergy
		TweenService:Create(throwIntroEnergy, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Rate = 60,
		}):Play()
		local throwIntroLight = Instance.new("PointLight")
		throwIntroLight.Name = "ThrowIntroLight"
		throwIntroLight.Color = if v7 and v7.accent then v7.accent else Color3.fromRGB(225, 240, 255)
		throwIntroLight.Range = 6
		throwIntroLight.Brightness = 0
		throwIntroLight.Shadows = false
		throwIntroLight.Parent = parent
		currentThrowIntroLight = throwIntroLight
		TweenService:Create(throwIntroLight, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Brightness = 1.8,
		}):Play()
	end)
	table.insert(list, function()
		if currentThrowIntroEnergy then
			currentThrowIntroEnergy:Destroy()
			currentThrowIntroEnergy = nil
		end
		if currentThrowIntroLight then
			currentThrowIntroLight:Destroy()
			currentThrowIntroLight = nil
		end
	end)

	on("Release", function()
		sfx(soundIds.Release, 0.3, 1, 0.7)
		local heldHandle = data.heldHandle()
		local rightHand = character:FindFirstChild("RightHand")
		local position
		if rightHand then
			position = rightHand.Position
		elseif heldHandle then
			position = heldHandle.Position
		else
			position = root.Position + Vector3.new(0, 2, 0)
		end
		if currentThrowIntroEnergy then
			currentThrowIntroEnergy:Destroy()
			currentThrowIntroEnergy = nil
		end
		if currentThrowIntroLight then
			currentThrowIntroLight:Destroy()
			currentThrowIntroLight = nil
		end
		if not effectsEnabled then return end
		local part = fxPart(CFrame.lookAt(position, position + unit), "ThrowReleaseBurst")
		local particleEmitter = sparkEmitter(part)
		if colorSequence then particleEmitter.Color = colorSequence end
		particleEmitter.Speed = NumberRange.new(12, 24)
		particleEmitter.Drag = 7
		particleEmitter.SpreadAngle = Vector2.new(55, 55)
		particleEmitter.EmissionDirection = Enum.NormalId.Front
		particleEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.45),
			NumberSequenceKeypoint.new(1, 0),
		})
		particleEmitter:Emit(24)
		if data.ready then
			local particleEmitter2 = Instance.new("ParticleEmitter")
			particleEmitter2.Texture = "rbxasset://textures/particles/smoke_main.dds"
			particleEmitter2.Color = ColorSequence.new(Color3.fromRGB(245, 250, 255))
			particleEmitter2.LightEmission = 0.4
			particleEmitter2.LightInfluence = 0.3
			particleEmitter2.Rate = 0
			particleEmitter2.Orientation = Enum.ParticleOrientation.VelocityParallel
			particleEmitter2.Squash = NumberSequence.new(2.6)
			particleEmitter2.EmissionDirection = Enum.NormalId.Front
			particleEmitter2.SpreadAngle = Vector2.new(14, 14)
			particleEmitter2.Speed = NumberRange.new(38, 62)
			particleEmitter2.Drag = 3
			particleEmitter2.Lifetime = NumberRange.new(0.18, 0.3)
			particleEmitter2.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.5),
				NumberSequenceKeypoint.new(1, 0.15),
			})
			particleEmitter2.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.55),
				NumberSequenceKeypoint.new(1, 1),
			})
			particleEmitter2.Parent = part
			particleEmitter2:Emit(14)
		end
		if data.signature then
			local throwReleaseRipple = Instance.new("Part")
			throwReleaseRipple.Name = "ThrowReleaseRipple"
			throwReleaseRipple.Shape = Enum.PartType.Ball
			throwReleaseRipple.Anchored = true
			throwReleaseRipple.CanCollide = false
			throwReleaseRipple.CanQuery = false
			throwReleaseRipple.CanTouch = false
			throwReleaseRipple.CastShadow = false
			throwReleaseRipple.Material = Enum.Material.ForceField
			throwReleaseRipple.Color = Color3.fromRGB(215, 235, 255)
			throwReleaseRipple.Transparency = 0.1
			throwReleaseRipple.Size = Vector3.new(1.2, 1.2, 2)
			throwReleaseRipple.CFrame = CFrame.lookAt(position + unit * 0.8, position + unit * 2)
			throwReleaseRipple.Parent = effectsFolder()
			TweenService:Create(
				throwReleaseRipple,
				TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{
					Size = Vector3.new(3.6, 3.6, 9),
					CFrame = CFrame.lookAt(position + unit * 5.5, position + unit * 7),
					Transparency = 1,
				}
			):Play()
			task.delay(0.3, function() throwReleaseRipple:Destroy() end)
			if ThrowIntro.ShakeEnabled then lastTime, v6 = os.clock(), 0.6 end
		end
		local part2 = Instance.new("Part")
		part2.Shape = Enum.PartType.Ball
		part2.Anchored = true
		part2.CanCollide = false
		part2.CanQuery = false
		part2.CanTouch = false
		part2.CastShadow = false
		part2.Material = Enum.Material.Neon
		part2.Color = if v7 then v7.trail[1] else Color3.fromRGB(240, 248, 255)
		part2.Transparency = 0.3
		part2.Size = Vector3.new(0.5, 0.5, 0.5)
		part2.CFrame = CFrame.new(position)
		part2.Parent = effectsFolder()
		TweenService:Create(part2, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(3.4, 3.4, 3.4),
			Transparency = 1,
		}):Play()
		local pointLight = Instance.new("PointLight")
		pointLight.Color = if v7 and v7.accent then v7.accent else Color3.fromRGB(230, 242, 255)
		pointLight.Range = 12
		pointLight.Brightness = 3.5
		pointLight.Parent = part
		TweenService:Create(pointLight, TweenInfo.new(0.25), { Brightness = 0 }):Play()
		task.delay(0.8, function()
			part:Destroy()
			part2:Destroy()
		end)
	end)
	if data.signature then
		dict.Draw = dict.Twist
		dict.Launch = dict.Hop
	end
end

return ThrowIntro