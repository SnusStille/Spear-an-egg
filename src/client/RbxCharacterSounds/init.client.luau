local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local AtomicBinding = require(script:WaitForChild("AtomicBinding"))

local function loadFlag(p: string)
	local success, result = pcall(function()
		return UserSettings():IsUserFeatureEnabled(p)
	end)
	return success and result
end

local flag = loadFlag("UserSoundsUseRelativeVelocity2")
local flag2 = loadFlag("UserNewCharacterSoundsApi3")
local flag3 = loadFlag("UserFixCharSoundsEmitters")
local flag4 = loadFlag("UserFixCharSoundsEmitterRootPart")

local v = {
	Climbing = {
		SoundId = "rbxasset://sounds/action_footsteps_plastic.mp3",
		Looped = true,
	},
	Died = { SoundId = "rbxasset://sounds/uuhhh.mp3" },
	FreeFalling = {
		SoundId = "rbxasset://sounds/action_falling.ogg",
		Looped = true,
	},
	GettingUp = { SoundId = "rbxasset://sounds/action_get_up.mp3" },
	Jumping = { SoundId = "rbxasset://sounds/action_jump.mp3" },
	Landing = { SoundId = "rbxasset://sounds/action_jump_land.mp3" },
	Running = {
		SoundId = "rbxasset://sounds/action_footsteps_plastic.mp3",
		Looped = true,
		Pitch = 1.85,
	},
	Splash = { SoundId = "rbxasset://sounds/impact_water.mp3" },
	Swimming = {
		SoundId = "rbxasset://sounds/action_swim.mp3",
		Looped = true,
		Pitch = 1.6,
	},
}

local v2 = {
	Climbing = {
		AssetId = "rbxasset://sounds/action_footsteps_plastic.mp3",
		Looping = true,
	},
	Died = { AssetId = "rbxasset://sounds/uuhhh.mp3" },
	FreeFalling = {
		AssetId = "rbxasset://sounds/action_falling.ogg",
		Looping = true,
	},
	GettingUp = { AssetId = "rbxasset://sounds/action_get_up.mp3" },
	Jumping = { AssetId = "rbxasset://sounds/action_jump.mp3" },
	Landing = { AssetId = "rbxasset://sounds/action_jump_land.mp3" },
	Running = {
		AssetId = "rbxasset://sounds/action_footsteps_plastic.mp3",
		Looping = true,
		PlaybackSpeed = 1.85,
	},
	Splash = { AssetId = "rbxasset://sounds/impact_water.mp3" },
	Swimming = {
		AssetId = "rbxasset://sounds/action_swim.mp3",
		Looping = true,
		PlaybackSpeed = 1.6,
	},
}

local function map(y: number, y2: number, y3: number, p: number, p2: number): number
	return (y - y2) * (p2 - p) / (y3 - y2) + p
end

local function getRelativeVelocity(controllerManager, velocity)
	if not controllerManager then
		return velocity
	end
	local sensor = controllerManager.ActiveController
		and (
			controllerManager.ActiveController:IsA("GroundController") and controllerManager.GroundSensor
			or controllerManager.ActiveController:IsA("ClimbController") and controllerManager.ClimbSensor
		)

	if sensor and sensor.SensedPart then
		local velocityAtPosition = sensor.SensedPart:GetVelocityAtPosition(controllerManager.RootPart.Position)
		return velocity - velocityAtPosition
	end
	return velocity
end

local function playSound(audioPlayer, flag: boolean?)
	if not flag then
		audioPlayer.TimePosition = 0
	end
	if flag2 and audioPlayer:IsA("AudioPlayer") then
		audioPlayer:Play()
	else
		audioPlayer.Playing = true
	end
end

local function stopSound(audioPlayer)
	if flag2 and audioPlayer:IsA("AudioPlayer") then
		audioPlayer:Stop()
	else
		audioPlayer.Playing = false
	end
end

local function playSoundIf(audioPlayer, playing: boolean)
	if flag2 and audioPlayer:IsA("AudioPlayer") then
		if audioPlayer.IsPlaying and not playing then
			audioPlayer:Stop()
		elseif not audioPlayer.IsPlaying and playing then
			audioPlayer:Play()
		end
	else
		audioPlayer.Playing = playing
	end
end

local function setSoundLooped(audioPlayer, soundLooped: boolean)
	if flag2 and audioPlayer:IsA("AudioPlayer") then
		audioPlayer.Looping = soundLooped
	else
		audioPlayer.Looped = soundLooped
	end
end

local function shallowCopy(items)
	local result = {}
	for k, item in pairs(items) do
		result[k] = item
	end
	return result
end

local function initializeSoundSystem(p)
	local humanoid = p.humanoid
	local rootPart = p.rootPart
	local rbxCharacterSoundsEmitter
	local controllerManager
	if flag then
		local parent = humanoid.Parent
		controllerManager = parent:FindFirstChild("ControllerManager")
	end

	local instances = {}

	if flag2 and SoundService.CharacterSoundsUseNewApi == Enum.RolloutState.Enabled then
		local character
		local rootPart2
		if flag3 then
			rootPart2 = if flag4 then humanoid.RootPart or humanoid.Parent else humanoid.RootPart
		else
			local localPlayer = Players.LocalPlayer
			character = localPlayer.Character
		end
		local distanceAttenuation = {}
		local v3 = 5

		while v3 < 150 do
			distanceAttenuation[v3] = 5 / v3
			v3 *= 1.25
		end
		distanceAttenuation[150] = 0

		if flag3 then
			rbxCharacterSoundsEmitter = Instance.new("AudioEmitter", rootPart2)
		else
			rbxCharacterSoundsEmitter = Instance.new("AudioEmitter", character)
		end

		rbxCharacterSoundsEmitter.Name = "RbxCharacterSoundsEmitter"
		rbxCharacterSoundsEmitter:SetDistanceAttenuation(distanceAttenuation)

		for name, v4 in pairs(v2) do
			local audioPlayer = Instance.new("AudioPlayer")
			local wire = Instance.new("Wire")
			audioPlayer.Name = name
			wire.Name = name .. "Wire"

			audioPlayer.Archivable = false
			audioPlayer.Volume = 0.65
			for k, v5 in pairs(v4) do
				audioPlayer[k] = v5
			end
			audioPlayer.Parent = rootPart
			wire.Parent = audioPlayer
			wire.SourceInstance = audioPlayer
			wire.TargetInstance = rbxCharacterSoundsEmitter
			instances[name] = audioPlayer
		end
	else
		for name, v3 in pairs(v) do
			local sound = Instance.new("Sound")
			sound.Name = name

			sound.Archivable = false
			sound.RollOffMinDistance = 5
			sound.RollOffMaxDistance = 150
			sound.Volume = 0.65
			for k, v4 in pairs(v3) do
				sound[k] = v4
			end
			sound.Parent = rootPart
			instances[name] = sound
		end
	end

	local set = {}

	local function stopPlayingLoopedSounds(p)
		p = p or nil
		for k in pairs(shallowCopy(set)) do
			if k ~= p then
				stopSound(k)
				set[k] = nil
			end
		end
	end

	local functions = {
		[Enum.HumanoidStateType.FallingDown] = function()
			stopPlayingLoopedSounds()
		end,

		[Enum.HumanoidStateType.GettingUp] = function()
			stopPlayingLoopedSounds()
			playSound(instances.GettingUp)
		end,

		[Enum.HumanoidStateType.Jumping] = function()
			stopPlayingLoopedSounds()
			playSound(instances.Jumping)
		end,

		[Enum.HumanoidStateType.Swimming] = function()
			local y = math.abs(rootPart.AssemblyLinearVelocity.Y)
			if y > 0.1 then
				instances.Splash.Volume = math.clamp(map(y, 100, 350, 0.28, 1), 0, 1)
				playSound(instances.Splash)
			end
			stopPlayingLoopedSounds(instances.Swimming)
			playSound(instances.Swimming, true)
			set[instances.Swimming] = true
		end,

		[Enum.HumanoidStateType.Freefall] = function()
			instances.FreeFalling.Volume = 0
			stopPlayingLoopedSounds(instances.FreeFalling)

			setSoundLooped(instances.FreeFalling, true)
			if instances.FreeFalling:IsA("Sound") then
				instances.FreeFalling.PlaybackRegionsEnabled = true
			end
			instances.FreeFalling.LoopRegion = NumberRange.new(2, 9)
			playSound(instances.FreeFalling)

			set[instances.FreeFalling] = true
		end,

		[Enum.HumanoidStateType.Landed] = function()
			stopPlayingLoopedSounds()
			local y = math.abs(rootPart.AssemblyLinearVelocity.Y)
			if y > 75 then
				instances.Landing.Volume = math.clamp(map(y, 50, 100, 0, 1), 0, 1)
				playSound(instances.Landing)
			end
		end,

		[Enum.HumanoidStateType.Running] = function()
			stopPlayingLoopedSounds(instances.Running)
			playSound(instances.Running, true)
			set[instances.Running] = true
		end,

		[Enum.HumanoidStateType.Climbing] = function()
			local climbing = instances.Climbing
			local assemblyLinearVelocity = rootPart.AssemblyLinearVelocity
			local velocity
			if flag then
				velocity = getRelativeVelocity(controllerManager, assemblyLinearVelocity)
			else
				velocity = assemblyLinearVelocity
			end
			if math.abs(velocity.Y) > 0.1 then
				playSound(climbing, true)
				stopPlayingLoopedSounds(climbing)
			else
				stopPlayingLoopedSounds()
			end
			set[climbing] = true
		end,

		[Enum.HumanoidStateType.Seated] = function()
			stopPlayingLoopedSounds()
		end,

		[Enum.HumanoidStateType.Dead] = function()
			stopPlayingLoopedSounds()
			playSound(instances.Died)
		end,
	}

	local functions2 = {
		[instances.Climbing] = function(_: number, audioPlayer, vector3: Vector3)
			local v = if flag then getRelativeVelocity(controllerManager, vector3) else vector3
			playSoundIf(audioPlayer, v.Magnitude > 0.1)
		end,

		[instances.FreeFalling] = function(p: number, p2, vector3: Vector3)
			if vector3.Magnitude > 75 then
				p2.Volume = math.clamp(p2.Volume + p * 0.9, 0, 1)
			else
				p2.Volume = 0
			end
		end,

		[instances.Running] = function(_: number, audioPlayer, vector3: Vector3)
			playSoundIf(audioPlayer, vector3.Magnitude > 0.5 and humanoid.MoveDirection.Magnitude > 0.5)
		end,
	}

	local dict = { [Enum.HumanoidStateType.RunningNoPhysics] = Enum.HumanoidStateType.Running }

	local state = dict[humanoid:GetState()] or humanoid:GetState()

	local function transitionTo(key)
		local fn = functions[key]

		if fn then
			fn()
		end

		state = key
	end

	transitionTo(state)

	local stateChangedConnection = humanoid.StateChanged:Connect(function(_, newState)
		newState = dict[newState] or newState

		if newState ~= state then
			transitionTo(newState)
		end
	end)

	local steppedConnection = RunService.Stepped:Connect(function(_, dt: number)
		for k in pairs(set) do
			local fn = functions2[k]

			if fn then
				fn(dt, k, rootPart.AssemblyLinearVelocity)
			end
		end
	end)

	local function terminate()
		stateChangedConnection:Disconnect()
		steppedConnection:Disconnect()

		if flag4 and rbxCharacterSoundsEmitter then
			rbxCharacterSoundsEmitter:Destroy()
		end

		for _, instance in pairs(instances) do
			instance:Destroy()
		end
		table.clear(instances)
	end

	return terminate
end

local atomicBinding = AtomicBinding.new({
	humanoid = "Humanoid",
	rootPart = "HumanoidRootPart",
}, initializeSoundSystem)

local connections = {}

local function characterAdded(character)
	atomicBinding:bindRoot(character)
end

local function characterRemoving(character)
	atomicBinding:unbindRoot(character)
end

local function playerAdded(player)
	local connection = connections[player]
	if not connection then
		connection = {}
		connections[player] = connection
	end

	if player.Character then
		characterAdded(player.Character)
	end
	table.insert(connection, player.CharacterAdded:Connect(characterAdded))
	table.insert(connection, player.CharacterRemoving:Connect(characterRemoving))
end

local function playerRemoving(player)
	local connection = connections[player]
	if connection then
		for _, connection2 in ipairs(connection) do
			connection2:Disconnect()
		end
		connections[player] = nil
	end

	if player.Character then
		characterRemoving(player.Character)
	end
end

for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(playerAdded, player)
end
Players.PlayerAdded:Connect(playerAdded)
Players.PlayerRemoving:Connect(playerRemoving)