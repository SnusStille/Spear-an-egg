local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SpearVFXKit = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SpearVFXKit"))

local CelestialThrow = {}
CelestialThrow.SpearId = "Celestial_Spear"
CelestialThrow.RELEASE = 2.05

local color = Color3.fromRGB(255, 184, 18)
local color2 = Color3.fromRGB(255, 222, 70)
local color3 = Color3.fromRGB(255, 246, 205)

local soundIds = {
	Summon = "rbxassetid://9125635650",
	Whoosh = "rbxassetid://9120711836",
	Bell = "rbxassetid://9126073001",
	Glow = "rbxassetid://9116394876",
	Burst = "rbxassetid://9116385087",
}
task.spawn(function()
	local sounds = {}
	for _, soundId in soundIds do
		local sound = Instance.new("Sound")
		sound.SoundId = soundId
		table.insert(sounds, sound)
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(sounds) end)
end)

local celestialSfxes = {}
local connections = {}
local connections2 = {}

local function sfxGroup(): Instance?
	local sfx = SoundService:FindFirstChild("SFX")
	return if sfx and sfx:IsA("SoundGroup") then sfx else nil
end
local function play(soundId: string, volume: number, playbackSpeed: number)
	local celestialSfx = Instance.new("Sound")
	celestialSfx.Name = "CelestialSfx"
	celestialSfx.SoundId = soundId
	celestialSfx.Volume = volume
	celestialSfx.PlaybackSpeed = playbackSpeed
	celestialSfx.SoundGroup = sfxGroup()
	celestialSfx.Parent = SoundService
	celestialSfx:Play()
	table.insert(celestialSfxes, celestialSfx)
	celestialSfx.Ended:Once(function() celestialSfx:Destroy() end)
	task.delay(6, function()
		if celestialSfx.Parent then celestialSfx:Destroy() end
	end)
	return celestialSfx
end

local function swell(sound, p: number, p2: number, p3: number, p4: number, p5: number)
	local startTime = os.clock()
	local heartbeatConnection
	heartbeatConnection = RunService.Heartbeat:Connect(function()
		local progress = math.clamp((os.clock() - startTime) / p5, 0, 1)
		if not sound.Parent or progress >= 1 then
			heartbeatConnection:Disconnect()
			connections2[sound] = nil
			return
		end
		local product = progress * progress * (3 - progress * 2)
		sound.Volume = p + (p2 - p) * product
		sound.PlaybackSpeed = p3 + (p4 - p3) * product
	end)
	connections2[sound] = heartbeatConnection
end
local function fadeOut(currentCelestialSfx, p: number)
	local connection = connections2[currentCelestialSfx]
	if connection then
		connection:Disconnect()
		connections2[currentCelestialSfx] = nil
	end
	local volume = currentCelestialSfx.Volume
	local startTime = os.clock()
	local heartbeatConnection
	heartbeatConnection = RunService.Heartbeat:Connect(function()
		local progress = (os.clock() - startTime) / p
		if progress >= 1 or not currentCelestialSfx.Parent then
			heartbeatConnection:Disconnect()
			if currentCelestialSfx.Parent then currentCelestialSfx:Destroy() end
			return
		end
		currentCelestialSfx.Volume = volume * (1 - progress)
	end)
end

local currentCelestialSfx
local currentCelestialSfx2
function CelestialThrow.CancelSfx()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	for _, connection in connections2 do
		connection:Disconnect()
	end
	table.clear(connections2)
	for _, celestialSfx in celestialSfxes do
		if celestialSfx.Parent then celestialSfx:Destroy() end
	end
	table.clear(celestialSfxes)
	currentCelestialSfx, currentCelestialSfx2 = nil, nil
end
function CelestialThrow.StartThrowSfx(track)
	CelestialThrow.CancelSfx()
	local function on(p: string, fn)
		table.insert(connections, track:GetMarkerReachedSignal(p):Connect(fn))
	end
	on("Summon", function()
		play(soundIds.Summon, 0.5, 1.05)
		swell(play(soundIds.Whoosh, 0.08, 0.85), 0.08, 0.34, 0.85, 1.25, 0.45)
	end)
	on("Ascend", function()
		local celestialSfx = play(soundIds.Glow, 0, 0.78)
		currentCelestialSfx = celestialSfx
		swell(celestialSfx, 0, 0.3, 0.78, 0.98, 1)
	end)
	on("Charge", function()
		if currentCelestialSfx then
			fadeOut(currentCelestialSfx, 0.25)
			currentCelestialSfx = nil
		end
		local celestialSfx = play(soundIds.Glow, 0.12, 1)
		currentCelestialSfx2 = celestialSfx
		swell(celestialSfx, 0.12, 0.48, 1, 1.45, 0.33)
		play(soundIds.Bell, 0.18, 0.72)
	end)
	on("Release", function()
		if currentCelestialSfx2 then
			fadeOut(currentCelestialSfx2, 0.06)
			currentCelestialSfx2 = nil
		end
		if currentCelestialSfx then
			fadeOut(currentCelestialSfx, 0.06)
			currentCelestialSfx = nil
		end
		play(soundIds.Burst, 0.78, 1)
		play(soundIds.Whoosh, 0.62, 0.82)
		play(soundIds.Bell, 0.26, 1.5)
	end)
end

local function ss(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * value * (value * (value * 6 - 15) + 10)
end
local function seg(elapsed: number, p: number, release: number): number
	return math.clamp((elapsed - p) / (release - p), 0, 1)
end
local function inRange(position: Vector3, maxDistance: number): boolean
	local currentCamera = Workspace.CurrentCamera
	return currentCamera ~= nil and (currentCamera.CFrame.Position - position).Magnitude <= maxDistance
end
local function effects()
	return Workspace:FindFirstChild("Effects") or Workspace
end

local cframe = CFrame.Angles(math.rad(90), 0, 0)
local cframe2 = CFrame.Angles(math.rad(5), 0, 0)
local cframe3 = CFrame.Angles(math.rad(11), 0, 0)
CelestialThrow.LaunchOffset = CFrame.new(Vector3.new(0, 6.5, -1.25)) * cframe2

local function bezier(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, t: number): Vector3
	local remaining = 1 - t
	return vector3 * remaining * remaining + vector3_2 * 2 * remaining * t + vector3_3 * t * t
end

local function pathAt(elapsed: number, cframe4: CFrame, vector3: Vector3?, vector3_2: Vector3?): CFrame
	local vector = vector3 or Vector3.new(2.2, 2.6, 0.1)
	local midpoint = (vector + (vector3_2 or Vector3.new(-2.2, 2.6, 0.1))) / 2
	local vector3_3 = Vector3.new(midpoint.X * 0.5, math.max(midpoint.Y, 4.2), midpoint.Z)
	if elapsed < 0.5 then
		local alpha = ss(elapsed / 0.5)
		local position, sum = cframe4.Position, vector + Vector3.new(1.35, 0.8, 0.45)
		local remaining = 1 - alpha
		local position2 = position * remaining * remaining
			+ Vector3.new(4, 8.4, 6) * remaining * alpha
			+ sum * alpha * alpha

		return CFrame.new(position2)
			* cframe4.Rotation:Lerp(cframe, alpha)
			* CFrame.Angles(0, 0, 2 * math.pi * alpha * 0.75)
	elseif elapsed < 1.1 then
		local alpha = ss(seg(elapsed, 0.5, 1.1))
		local position = vector
			+ Vector3.new(1.35, 0.8, 0.45):Lerp(Vector3.new(1.25, 1.1, 0.3), alpha)
			+ Vector3.new(0, math.sin(elapsed * 5) * 0.08, 0)
		return CFrame.new(position) * cframe * CFrame.Angles(0, 0, math.rad(270) + (elapsed - 0.5) * 1.6)
	elseif elapsed < 1.55 then
		local alpha = ss(seg(elapsed, 1.1, 1.55))
		local sum, sum2 = vector + Vector3.new(1.25, 1.1, 0.3), vector3_3 + Vector3.new(0, 2, -0.35)
		local position = bezier(sum, (sum + sum2) / 2 + Vector3.new(0.4, 2.2, 0.3), sum2, alpha)
		local rz = 5.67238898038469 * (1 - alpha)
		return CFrame.new(position) * cframe:Lerp(cframe2, alpha) * CFrame.Angles(0, 0, rz)
	elseif elapsed < 1.7 then
		local result = seg(elapsed, 1.55, 1.7)
		return CFrame.new(
			vector3_3
				+ Vector3.new(0, 2, -0.35)
				+ Vector3.new(math.sin(elapsed * 61) * 0.03, math.sin(elapsed * 47) * 0.03, 0)
		)
			* cframe2
			* CFrame.Angles(0, 0, math.sin(elapsed * 9) * 0.04 * result)
	elseif elapsed < 1.97 then
		local alpha = ss(seg(elapsed, 1.7, 1.97))
		local v = alpha * 0.06 + 0.02
		return CFrame.new(
			vector3_3
				+ Vector3.new(0, 2, -0.35)
				+ Vector3.new(0, 0.25, 0.9) * alpha
				+ Vector3.new(v * math.sin(elapsed * 71), v * math.sin(elapsed * 53), 0)
		)
			* cframe2:Lerp(cframe3, alpha)
	end
	local alpha = seg(elapsed, 1.97, CelestialThrow.RELEASE) ^ 3
	return CFrame.new((vector3_3 + Vector3.new(0, 2, -0.35) + Vector3.new(0, 0.25, 0.9)):Lerp(
		Vector3.new(0, 6.5, -1.25),
		alpha
	))
		* cframe3:Lerp(cframe2, alpha)
end

CelestialThrow.PathAt = pathAt

local function groundBelow(humanoidRootPart, instance)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { instance, effects() }
	local raycastResult = Workspace:Raycast(humanoidRootPart.Position, Vector3.new(0, -12, 0), raycastParams)
	return if raycastResult then raycastResult.Position else humanoidRootPart.Position - Vector3.new(0, 3, 0)
end

local function card(p: string, x: number, cframe: CFrame, p2, image: string, imageColor: Color3, p3)
	local part = SpearVFXKit.part(p, Vector3.new(x, 0.05, x), cframe, p2)
	local imageLabels = {}
	for _, face in p3 or { Enum.NormalId.Top } do
		local surfaceGui = Instance.new("SurfaceGui")
		surfaceGui.Face = face
		surfaceGui.LightInfluence = 0
		surfaceGui.Brightness = 2.3
		surfaceGui.CanvasSize = Vector2.new(256, 256)
		surfaceGui.Parent = part
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		imageLabel.Position = UDim2.fromScale(0.5, 0.5)
		imageLabel.Size = UDim2.fromScale(1, 1)
		imageLabel.Image = image
		imageLabel.ImageColor3 = imageColor
		imageLabel.ImageTransparency = 1
		imageLabel.Parent = surfaceGui
		table.insert(imageLabels, imageLabel)
	end
	return part, imageLabels
end

local function commandFX(instance, humanoidRootPart, part1, p: number)
	if not inRange(humanoidRootPart.Position, 160) then
		return function() end
	end
	local bag = SpearVFXKit.bag()
	local effects2 = effects()
	local vector = groundBelow(humanoidRootPart, instance)
	local part, imageLabels = card(
		"CelestialRing",
		5.2,
		CFrame.new(vector + Vector3.new(0, 0.06, 0)),
		effects2,
		"rbxassetid://101447873396964",
		color2
	)
	bag:add(part)
	local part2, imageLabels2 = card(
		"CelestialRingGlow",
		3.6,
		CFrame.new(vector + Vector3.new(0, 0.07, 0)),
		effects2,
		SpearVFXKit.Tex.GlowSoft,
		color
	)
	bag:add(part2)
	local imageLabel, imageLabel2 = imageLabels[1], imageLabels2[1]
	local att = bag:add(SpearVFXKit.att(part1, "CelCmdCore", Vector3.new(0, 0, -1.25)))
	local emitter = SpearVFXKit.emitter(att, {
		Name = "CelGather", Texture = SpearVFXKit.Tex.Star4, Color = ColorSequence.new(color3, color2),
		Size = SpearVFXKit.ns(0, 0, 0.25, 0.22, 1, 0.05), Transparency = SpearVFXKit.ns(0, 1, 0.25, 0.1, 1, 0.3), Lifetime = NumberRange.new(0.35, 0.5),
		Speed = NumberRange.new(5, 7), Rate = 0, Brightness = 3, RotSpeed = NumberRange.new(-90, 90),
	})
	emitter.Shape = Enum.ParticleEmitterShape.Sphere
	emitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
	emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	emitter.LockedToPart = true
	bag:add(emitter)
	local billboard = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 3.2, att, {
		Color = color,
		Transparency = 1,
		Brightness = 2.6,
	})
	bag:add(billboard.gui)
	local billboard2 = SpearVFXKit.billboard(SpearVFXKit.Tex.Star4, nil, 2.2, att, {
		Color = color3,
		Transparency = 1,
		Brightness = 3,
	})
	bag:add(billboard2.gui)
	local light = bag:add(SpearVFXKit.light(att, color, 10, 0))
	return SpearVFXKit.run(3.2, function()
		local elapsed = os.clock() - p
		local product = ss(seg(elapsed, 0.5, 0.78)) * (1 - ss(seg(elapsed, 1.95, 2.35)))
		imageLabel.ImageTransparency = 1 - product * 0.75
		imageLabel.Rotation = elapsed * 28
		local v = ss(seg(elapsed, 0.5, 0.9)) * 0.3 + 0.7
		imageLabel.Size = UDim2.fromScale(v, v)
		imageLabel2.ImageTransparency = 1 - product * 0.45 * (math.sin(elapsed * 6) * 0.15 + 0.85)
		local product2 = ss(seg(elapsed, 1.1, 1.4)) * (1 - seg(elapsed, 2, 2.05))

		emitter.Rate = product2 * 55 * SpearVFXKit.RateScale
		emitter.Enabled = product2 > 0.01
		local product3 = ss(seg(elapsed, 1.2, 2)) * (1 - seg(elapsed, 2.05, 2.2))

		billboard.img.ImageTransparency = 1 - product3 * 0.55
		billboard.img.Size = UDim2.fromScale(product3 * 0.45 + 0.55, product3 * 0.45 + 0.55)
		billboard2.img.ImageTransparency = 1 - ss(seg(elapsed, 1.75, 2)) * 0.9 * (1 - seg(elapsed, 2.05, 2.15))

		billboard2.img.Rotation = elapsed * 120
		light.Brightness = product3 * 2.2
	end, function() bag:destroy() end)
end

local function launchBurst(cframe: CFrame)
	if not inRange(cframe.Position, 220) then
		return
	end
	local effects2 = effects()
	local instance = SpearVFXKit.part("CelestialLaunch", Vector3.new(0.2, 0.2, 0.2), cframe, effects2)
	local att = SpearVFXKit.att(instance, "A")
	local billboard = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 6, att, {
		Color = color2,
		Transparency = 0.1,
		Brightness = 3,
	})
	local billboard2 = SpearVFXKit.billboard(SpearVFXKit.Tex.Star4, nil, 4.5, att, {
		Color = color3,
		Transparency = 0,
		Brightness = 3.2,
	})
	local instance2, imageLabels = card(
		"CelestialShock",
		1,
		cframe * CFrame.Angles(math.rad(90), 0, 0),
		effects2,
		"rbxassetid://101447873396964",
		color2,
		{ Enum.NormalId.Top, Enum.NormalId.Bottom }
	)
	SpearVFXKit.emitter(att, {
		Name = "CelLaunchStreaks", Texture = SpearVFXKit.Tex.Streak, Color = ColorSequence.new(color3, color),
		Size = SpearVFXKit.ns(0, 0.35, 1, 0), Squash = NumberSequence.new(-2), Lifetime = NumberRange.new(0.18, 0.32), Speed = NumberRange.new(26, 40),
		Direction = Enum.NormalId.Front, Spread = 22, Orientation = Enum.ParticleOrientation.VelocityParallel, Brightness = 3.4, Burst = 16,
	})
	SpearVFXKit.emitter(att, {
		Name = "CelLaunchSparks", Texture = SpearVFXKit.Tex.Star4, Color = ColorSequence.new(color3, color2),
		Size = SpearVFXKit.ns(0, 0.3, 1, 0), Lifetime = NumberRange.new(0.3, 0.55), Speed = NumberRange.new(6, 12), Spread = 180, Drag = 4,
		RotSpeed = NumberRange.new(-200, 200), Brightness = 3.2, Burst = 14,
	})
	local light = SpearVFXKit.light(att, color, 16, 5)
	SpearVFXKit.run(0.5, function(x)
		local v = x / 0.5
		billboard.img.ImageTransparency = 0.1 + 0.9 * SpearVFXKit.outQuad(v)
		local v2 = 0.6 + 0.6 * SpearVFXKit.outQuad(math.min(1, v * 3))
		billboard.img.Size = UDim2.fromScale(v2, v2)
		billboard2.img.ImageTransparency = SpearVFXKit.outQuad(math.min(1, v * 2.2))
		billboard2.img.Rotation = 90 * v
		local x2 = 1 + 6 * SpearVFXKit.outCubic(v)
		instance2.Size = Vector3.new(x2, 0.05, x2)
		for _, imageLabel in imageLabels do
			imageLabel.ImageTransparency = 0.05 + 0.95 * v
		end
		light.Brightness = 5 * (1 - v)
	end, function()
		instance:Destroy()
		instance2:Destroy()
	end)
end

local values = {}

function CelestialThrow.IsCommanding(key): boolean
	return values[key] ~= nil
end

function CelestialThrow.StopCommand(key)
	local value = values[key]
	if value then value() end
end

function CelestialThrow.Command(instance, joint, p: number): boolean
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	local part1 = joint.Part1
	if not humanoidRootPart or not part1 then return false end
	CelestialThrow.StopCommand(instance)
	local cframe = humanoidRootPart.CFrame:Inverse() * part1.CFrame
	joint.Part0 = humanoidRootPart
	joint.C0 = cframe * joint.Transform:Inverse()
	local fn = commandFX(instance, humanoidRootPart, part1, p)
	local renderStepped = false
	local rightHand = instance:FindFirstChild("RightHand")
	local leftHand = instance:FindFirstChild("LeftHand")
	local v, v2
	local currentTime
	local renderSteppedConnection
	local done = false
	local function finish()
		if done then return end
		done = true
		if renderSteppedConnection then renderSteppedConnection:Disconnect() end
		fn()
		if values[instance] == finish then values[instance] = nil end
	end
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if joint.Part0 ~= humanoidRootPart or not joint.Parent or not humanoidRootPart.Parent then
			finish()
			return
		end
		local elapsed = os.clock() - p
		if elapsed >= CelestialThrow.RELEASE then
			joint.C0 = CelestialThrow.LaunchOffset * joint.Transform:Inverse()
			if not renderStepped then
				renderStepped = true
				launchBurst(humanoidRootPart.CFrame * CelestialThrow.LaunchOffset)
			end
			if elapsed > CelestialThrow.RELEASE + 1.2 then
				finish()
			end

			return
		end
		local now = os.clock()
		local elapsed2 = math.min(now - (currentTime or now), 0.1)
		currentTime = now
		local alpha = 1 - math.exp(-elapsed2 * 16)
		if rightHand and leftHand then
			local localPoint = humanoidRootPart.CFrame:PointToObjectSpace(rightHand.Position)
			local cframeLocalPoint = humanoidRootPart.CFrame:PointToObjectSpace(leftHand.Position)
			v = if v then v:Lerp(localPoint, alpha) else localPoint
			v2 = if v2 then v2:Lerp(cframeLocalPoint, alpha) else cframeLocalPoint
		end
		joint.C0 = pathAt(elapsed, cframe, v, v2) * joint.Transform:Inverse()
	end)
	values[instance] = finish
	return true
end

function CelestialThrow.Summon(instance, joint, part0, instance2, c0: CFrame, callback)
	local part1 = joint.Part1
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	if not part1 or not humanoidRootPart then return nil end
	local cframe = instance2.CFrame:Inverse() * part1.CFrame
	joint.Part0 = part0
	joint.C0 = part0.CFrame:Inverse() * part1.CFrame * joint.Transform:Inverse()
	local startTime = os.clock()
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if joint.Part0 ~= part0 or not joint.Parent or not instance2.Parent or not part0.Parent then
			renderSteppedConnection:Disconnect()
			callback()
		else
			local progress = math.clamp((os.clock() - startTime) / 0.32, 0, 1)
			local alpha = ss(progress)
			local sin = math.sin(math.pi * alpha)
			local cframe4 = (
				(instance2.CFrame * cframe):Lerp(part0.CFrame * c0 * joint.Transform, alpha)
				+ humanoidRootPart.CFrame.UpVector * 1.15 * sin
				+ humanoidRootPart.CFrame.RightVector * 0.55 * sin
			)
				* CFrame.Angles(0, 0, 2 * math.pi * alpha)
			joint.C0 = part0.CFrame:Inverse() * cframe4 * joint.Transform:Inverse()
			if progress >= 1 then
				joint.C0 = c0
				renderSteppedConnection:Disconnect()
				callback()
			end
		end
	end)
	return renderSteppedConnection
end

local count = 0
local fieldOfView
function CelestialThrow.StopCamera(flag: boolean?)
	count += 1
	RunService:UnbindFromRenderStep("CelestialCommandCam")
	local currentCamera = Workspace.CurrentCamera
	if flag ~= false and fieldOfView and currentCamera then
		currentCamera.FieldOfView = fieldOfView
	end
	fieldOfView = nil
end
function CelestialThrow.PlayCamera(data)
	CelestialThrow.StopCamera(false)
	local thisCount = count
	local currentCamera = Workspace.CurrentCamera
	local root = data.root
	local t0 = data.t0 or os.clock()
	local vector3 = Vector3.new(data.fieldDirection.X, 0, data.fieldDirection.Z)
	local unit = if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, -1)
	local unit2 = unit:Cross(Vector3.yAxis).Unit
	fieldOfView = currentCamera.FieldOfView
	local currentCameraFieldOfView = currentCamera.FieldOfView

	local function orbitOf(cframe: CFrame, vector3: Vector3): (number, number, number)
		local vector = cframe.Position - vector3
		local dot = vector:Dot(-unit)
		local vectorDot = vector:Dot(unit2)
		return math.deg(math.atan2(vectorDot, dot)), math.sqrt(dot * dot + vectorDot * vectorDot), vector.Y
	end
	local v, v2, y = orbitOf(currentCamera.CFrame, root.Position + Vector3.new(0, 0.2, 0))

	local list = {
		{ 0.45, math.max(138, v + 60), 9.6, 0.9, 1.1, -2 },
		{ 1.1, 158, 11.2, 0.4, 2.8, -3 },
		{ 1.55, 154, 10.4, 0.3, 3.7, -6 },
		{ 1.8, 146, 9.4, 0.7, 3.8, -9 },
	}
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	currentCamera.CameraType = Enum.CameraType.Scriptable
	RunService:BindToRenderStep("CelestialCommandCam", Enum.RenderPriority.Camera.Value + 4, function()
		if count ~= thisCount or not root.Parent or data.isHandedOff() then
			RunService:UnbindFromRenderStep("CelestialCommandCam")
			return
		end
		local elapsed = os.clock() - t0
		local origin = root.Position + Vector3.new(0, 0.2, 0)
		local cframe = data.aimCFrame()
		if elapsed >= list[4][1] then
			local result = ss((elapsed - list[4][1]) / (CelestialThrow.RELEASE - 0.02 - list[4][1]))
			if result >= 1 then
				currentCamera.CFrame = cframe
				currentCamera.FieldOfView = currentCameraFieldOfView
				return
			end
			local v3, v4, y2 = orbitOf(cframe, origin)
			local item = list[4]
			local angle = math.rad(item[2] + (v3 - item[2]) * result)
			local sum = item[3] + (v4 - item[3]) * result + math.sin(result * math.pi) * 0.8
			local y3 = item[4] + (y2 - item[4]) * result + math.sin(result * math.pi) * 0.4
			local position = origin + (-unit * math.cos(angle) + unit2 * math.sin(angle)) * sum + Vector3.new(0, y3, 0)
			local direction = (origin + Vector3.new(0, item[5] * (1 - result), 0) + unit * 0.6 - position).Unit
			local lerpedDirection = direction:Lerp(cframe.LookVector, ss((result - 0.2) / 0.8))
			currentCamera.CFrame = CFrame.lookAt(position, position + lerpedDirection.Unit)
			currentCamera.FieldOfView = currentCameraFieldOfView
				+ item[6] * (1 - result)
				+ math.sin(result * math.pi) * 6
			return
		end

		local degrees, sum, y2, y3, v3

		if elapsed < list[1][1] then
			local result = ss(elapsed / list[1][1])
			degrees = v + (list[1][2] - v) * result
			sum = v2 + (list[1][3] - v2) * result
			y2 = y + (list[1][4] - y) * result
			y3 = list[1][5] * result
			v3 = list[1][6] * result
		else
			local v4 = if elapsed < list[2][1] then 1 elseif elapsed < list[3][1] then 2 else 3
			local item, item2 = list[v4], list[v4 + 1]
			local result = ss((elapsed - item[1]) / (item2[1] - item[1]))
			degrees = item[2] + (item2[2] - item[2]) * result
			sum = item[3] + (item2[3] - item[3]) * result
			y2 = item[4] + (item2[4] - item[4]) * result
			y3 = item[5] + (item2[5] - item[5]) * result
			v3 = item[6] + (item2[6] - item[6]) * result
		end
		local angle = math.rad(degrees)
		local position = origin + (-unit * math.cos(angle) + unit2 * math.sin(angle)) * sum + Vector3.new(0, y2, 0)
		local filterDescendantsInstances = { data.character, effects() }
		for _ = 1, 4 do
			raycastParams.FilterDescendantsInstances = filterDescendantsInstances
			local raycastResult = Workspace:Raycast(origin, position - origin, raycastParams)
			if not raycastResult then
				break
			end
			if raycastResult.Instance:IsA("BasePart") and raycastResult.Instance.Transparency >= 0.9 then
				table.insert(filterDescendantsInstances, raycastResult.Instance)
			else
				position = raycastResult.Position + (origin - position).Unit * 0.4
				break
			end
		end
		currentCamera.CFrame = CFrame.lookAt(position, origin + Vector3.new(0, y3, 0))
		currentCamera.FieldOfView = currentCameraFieldOfView + v3
	end)
end

function CelestialThrow.Cancel(p)
	CelestialThrow.CancelSfx()
	CelestialThrow.StopCamera(true)
	if p then CelestialThrow.StopCommand(p) end
end

return CelestialThrow