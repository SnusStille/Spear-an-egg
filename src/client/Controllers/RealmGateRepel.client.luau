local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local FxKit = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FxKit"))
local RealmGate = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RealmGate"))
local newVector3 = Vector3.new

local color = Color3.fromRGB(150, 70, 255)
local color2 = Color3.fromRGB(255, 110, 235)

local dict = {
	charge = 112961732182437,
	heart = 9043365727,
	boom = 103912794403228,
	strike = 132630941842281,
	launch = 116874005643857,
	wind = 100121769111081,
	land = 91572742039628,
	puff = 126365422933353,
}
local dict2 = { boom = { 12, 13.47 }, heart = { 0.94, 1.5 } }
local flag = false
local endTime = 0

local function sound(key: string, volume: number, playbackSpeed: number?)
	local gateRepel = Instance.new("Sound")
	gateRepel.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
	local soundId = "rbxassetid://" .. dict[key]
	gateRepel.Name = "GateRepel"
	gateRepel.SoundId = soundId
	gateRepel.Volume = volume
	gateRepel.PlaybackSpeed = playbackSpeed or 1
	if dict2[key] then
		gateRepel.PlaybackRegionsEnabled, gateRepel.PlaybackRegion = true, NumberRange.new(dict2[key][1], dict2[key][2])
	end
	gateRepel.Parent = SoundService
	if dict2[key] then gateRepel.TimePosition = dict2[key][1] end
	gateRepel:Play()
	task.delay(6, function() gateRepel:Destroy() end)
	return gateRepel
end
local function gate(): Instance?
	local map = workspace:FindFirstChild("Map")
	local lobby = map and map:FindFirstChild("Lobby")
	return lobby and lobby:FindFirstChild("CorruptionPortal")
end
local function body()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoidRootPart and humanoid.Health > 0 then
		return character, humanoid, humanoidRootPart
	end
	return nil
end
local function free(): boolean
	return LocalPlayer:GetAttribute("IsThrowing") ~= true
		and LocalPlayer:GetAttribute("IsTraining") ~= true
		and not RealmGate.CanEnter()
		and LocalPlayer:GetAttribute("InEncounter") ~= true
end
local function inMouth(p, p2: number): boolean
	local position = p.Position
	return position.X < p2 + -89.3 and position.X > -96 and math.abs(position.Z - 32.5) < p2 + 5.2 and position.Y < 24
end

local function kaboom(instance, instance2, humanoid, part, fieldOfView: number)
	local currentCamera = workspace.CurrentCamera
	local gateRepelFx = Instance.new("Folder")
	gateRepelFx.Name = "GateRepelFx"
	gateRepelFx.Parent = workspace:FindFirstChild("Effects") or workspace
	instance:SetAttribute("Force", 0)
	instance:SetAttribute("Blast", os.clock())
	sound("boom", 1.7, 0.9)
	sound("strike", 0.9, 0.62)
	sound("launch", 1, 0.86)
	local gateRepel = sound("wind", 0, 1.1)
	TweenService:Create(gateRepel, TweenInfo.new(0.5), { Volume = 0.5 }):Play()

	local cframe = CFrame.fromMatrix(Vector3.new(-91.1, 16, 32.5), Vector3.zAxis, Vector3.xAxis)
	pcall(function()
		FxKit.Burst(gateRepelFx, CFrame.new(Vector3.new(-90.700005, 15, 32.5)), {
			{ "hit", 1, { s = 1.7 } },
			{ "streak", 46, { s = 2.2, sp = 1.5 } },
			{ "spark", 40, { s = 1.6, sp = 1.8 } },
			{ "shard", 20, { s = 1.2, sp = 1.4 } },
			{ "mist", 14, { s = 1.1, sp = 2.6 } },
		}, { c = color, l = color2, life = 3 })
		FxKit.Shock(gateRepelFx, cframe, { r0 = 2, r = 26, dur = 0.55, c = color2, a = 1, b = 3.4 })
		FxKit.Shock(gateRepelFx, cframe * CFrame.new(0, 3, 0), {
			r0 = 1,
			r = 15,
			dur = 0.42,
			c = color,
			a = 1,
			b = 3.6,
		})
		FxKit.Burst(gateRepelFx, CFrame.new(newVector3(part.Position.X, part.Position.Y - 2.8, part.Position.Z)), {
			{ "puff", 12, { s = 1.1, sp = 1.8, c = Color3.fromRGB(196, 180, 214), spread = Vector2.new(85, 85) } },
			{ "rock", 9, { s = 0.7, c = Color3.fromRGB(120, 104, 140) } },
		}, { life = 2.5 })
	end)

	local instance3
	pcall(function()
		instance3 = FxKit.Emit(part, "mist", { c = color, l = color2, s = 0.55, rate = 42, sp = 0.25 })
	end)

	humanoid.PlatformStand = true
	local track
	pcall(function()
		local animate = instance2:FindFirstChild("Animate")
		local fall = animate and animate:FindFirstChild("fall")
		local animation = fall and fall:FindFirstChildWhichIsA("Animation")
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if animation and animator then
			track = animator:LoadAnimation(animation)
			track.Priority = Enum.AnimationPriority.Action4
			track.Looped = true
			track:Play(0.05, 1, 3.4)
		end
	end)
	local position = part.Position
	local y = position.Y
	local position2 = newVector3(78, y, math.clamp(position.Z - 32.5, -2, 2) + 32.5)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { instance2, gateRepelFx }
	local raycastResult = workspace:Raycast(position2 + Vector3.new(0, 30, 0), Vector3.new(0, -60, 0), raycastParams)
	if raycastResult then
		position2 = newVector3(
			position2.X,
			raycastResult.Position.Y + (part.Size.Y / 2 + humanoid.HipHeight),
			position2.Z
		)
	end
	local startTime = os.clock()
	local currentPosition = position
	local flag = true
	repeat
		local dt = RunService.Heartbeat:Wait()
		if not part.Parent or humanoid.Health <= 0 or LocalPlayer.Character ~= instance2 then
			flag = false
			break
		end

		local progress = math.min(1, (os.clock() - startTime) / 2.3)
		local position3 = newVector3(
			position.X + (position2.X - position.X) * (1 - (1 - progress) ^ 1.25),
			position.Y + (position2.Y - position.Y) * progress + progress * 184 * (1 - progress),
			position.Z + (position2.Z - position.Z) * progress
		)
		part.CFrame = CFrame.lookAt(position3, position3 - Vector3.xAxis)
			* CFrame.Angles(6 * math.pi * (1 - (1 - progress) ^ 1.6), 0, math.sin(progress * 9) * 0.25 * (1 - progress))
		part.AssemblyLinearVelocity = (position3 - currentPosition) / math.max(dt, 1 / 240)
		part.AssemblyAngularVelocity = Vector3.zero
		currentPosition = position3
		currentCamera.FieldOfView = fieldOfView + (1 - progress) ^ 2 * 20 * math.min(1, progress * 14)
		humanoid.CameraOffset = Vector3.zero:Lerp(
			newVector3(math.noise(os.clock() * 22, 1), math.noise(os.clock() * 22, 7), 0) * 2.4,
			math.max(0, 1 - progress * 3.2)
		)
	until progress >= 1

	currentCamera.FieldOfView = fieldOfView
	humanoid.CameraOffset = Vector3.zero
	if track then track:Stop(0.15) end
	if instance3 then
		instance3.Enabled = false
		task.delay(2, function() instance3:Destroy() end)
	end
	TweenService:Create(gateRepel, TweenInfo.new(0.2), { Volume = 0 }):Play()
	if flag then
		humanoid.PlatformStand = false
		part.CFrame = CFrame.lookAt(position2, position2 - Vector3.xAxis)
		part.AssemblyLinearVelocity = Vector3.new(26, 0, 0)
		humanoid:ChangeState(Enum.HumanoidStateType.Running)
		sound("land", 1, 0.86)
		sound("puff", 0.35, 0.8)
		pcall(function()
			local cframe = CFrame.new(position2 - Vector3.new(0, 2.7, 0))
			FxKit.Burst(gateRepelFx, cframe, {
				{ "puff", 16, { s = 1.15, sp = 2, c = Color3.fromRGB(214, 206, 190), spread = Vector2.new(86, 86) } },
				{ "rock", 8, { s = 0.6, c = Color3.fromRGB(96, 150, 74) } },
			}, { life = 2.5 })
			FxKit.Shock(gateRepelFx, cframe * CFrame.new(0, 0.15, 0), {
				r0 = 1,
				r = 11,
				dur = 0.45,
				c = Color3.fromRGB(236, 224, 255),
				a = 0.7,
				b = 2,
			})
		end)
	elseif humanoid.Parent then
		humanoid.PlatformStand = false
	end
	task.delay(3.5, function() gateRepelFx:Destroy() end)
end

local function try()
	local character, humanoid, v = body()
	local instance = gate()
	if not (character and humanoid and v and instance) then return end
	flag = true
	RealmGate.Say()
	local currentCamera = workspace.CurrentCamera
	local fieldOfView = currentCamera.FieldOfView
	local gateRepel = sound("charge", 0.2, 0.8)
	local list = { 0, 0.34, 0.62, 0.84, 1, 1.12 }
	local i = 1
	local startTime = os.clock()
	local v2 = 0
	local found = false
	while true do
		local dt = RunService.Heartbeat:Wait()
		if LocalPlayer.Character ~= character or humanoid.Health <= 0 or not free() or not v.Parent then
			break
		end
		local progress = (os.clock() - startTime) / 1.25

		v2 = if not inMouth(v, 1.5) or humanoid.MoveDirection.X > -0.2 then v2 + dt else 0
		if v2 > 0.18 then
			break
		end
		if progress >= 1 then
			found = true
			break
		end

		if list[i] and progress * 1.25 >= list[i] then
			i += 1
			sound("heart", 0.75, i * 0.07 + 0.95)
		end
		gateRepel.Volume, gateRepel.PlaybackSpeed = 0.25 + 0.75 * progress, 0.8 + 0.75 * progress * progress
		instance:SetAttribute("Force", progress ^ 0.7)

		local v3 = 0.05 + 0.1 * progress
		v.CFrame += newVector3(3.2 * progress * dt, 0, (math.random() - 0.5) * v3)
		humanoid.CameraOffset = newVector3((math.random() - 0.5) * 0.3, (math.random() - 0.5) * 0.3, 0) * progress
		currentCamera.FieldOfView = fieldOfView - 7 * progress
	end
	gateRepel:Stop()
	humanoid.CameraOffset = Vector3.zero
	currentCamera.FieldOfView = fieldOfView
	instance:SetAttribute("Force", 0)
	if found then
		local success, result = pcall(kaboom, instance, character, humanoid, v, fieldOfView)
		if not success then
			warn("[RealmGateRepel] " .. tostring(result))
			if humanoid.Parent then
				humanoid.PlatformStand = false
				humanoid.CameraOffset = Vector3.zero
			end
			currentCamera.FieldOfView = fieldOfView
		end
	end
	endTime = os.clock() + (found and 0.8 or 0.4)
	flag = false
end

local lastTime = 0
while true do
	task.wait(if lastTime > 0 then 0 else 0.12)
	if not flag and os.clock() > endTime then
		local _, humanoid, v = body()
		if humanoid and v and inMouth(v, 0) and humanoid.MoveDirection.X < -0.35 and free() and not humanoid.Sit then
			if lastTime == 0 then
				lastTime = os.clock()
			elseif os.clock() - lastTime > 0.12 then
				lastTime = 0
				task.spawn(try)
			end
		else
			lastTime = 0
		end
	end
end