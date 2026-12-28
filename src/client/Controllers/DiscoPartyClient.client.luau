local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local ContentProvider = game:GetService("ContentProvider")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local LiveEventConfig = require(Shared:WaitForChild("LiveEventConfig"))
local Disco = LiveEventConfig.Disco
if not Disco then return end
local v
local success, result = pcall(function() return require(Shared:WaitForChild("GraphicsTier", 10)) end)
if success then v = result end
local v2
local success2, result2 = pcall(function() return require(Shared:WaitForChild("UIKit", 10)) end)
if success2 then v2 = result2 end

local DiscoStage = require(script.Parent:WaitForChild("ThrowModules"):WaitForChild("DiscoStage"))
local OwnerShow = require(Shared:WaitForChild("OwnerShow"))
DiscoStage.Places(Disco)
local isCorruption = workspace:GetAttribute("Dimension") == "Corruption"

local function songLevel(): number
	local music = SoundService:FindFirstChild("Music")
	local musicSetting = music and music:FindFirstChild("MusicSetting")
	local product = (if music and music:IsA("SoundGroup") then music.Volume else 1)
		* (if musicSetting and musicSetting:IsA("SoundGroup") then musicSetting.Volume else 1)
	return if product < 0.05 then 0.4 else math.max(product, 0.2)
end
local function ownGroup(name: string)
	local soundGroup = Instance.new("SoundGroup")
	soundGroup.Name = name
	soundGroup:SetAttribute("OwnVolume", true)
	soundGroup.Volume = songLevel()
	soundGroup.Parent = SoundService
	return soundGroup
end
local v3 = 60 / Disco.BPM
local discoDropT = LiveEventConfig.DiscoDropT()
local difference = discoDropT - 16 * v3
local v4 = 8 * v3
local v5 = 8 * v3
local font = if v2 and v2.FONT then v2.FONT else Enum.Font.FredokaOne
local color = if v2 and v2.INK then v2.INK else Color3.fromRGB(18, 18, 22)

local budgets = {
	full = { beams = 10, spots = 4, tile = 1.6, burst = 60, glow = true },
	mobile = { beams = 8, spots = 0, tile = 1.6, burst = 24, glow = false },
	perf = { beams = 5, spots = 0, tile = 2.2, burst = 10, glow = false },
}

local function now(): number
	return workspace:GetServerTimeNow()
end
local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end
local function smooth(p: number)
	p = clamp01(p)
	return p * p * (3 - p * 2)
end
local function tierName()
	if v then
		local success, result = pcall(v.Tier)
		if success and budgets[result] then return result end
	end
	return "full"
end
local function reducedMotion()
	if RunService:IsStudio() and LocalPlayer:GetAttribute("DebugReducedMotion") == true then
		return true
	end
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end
local function rainbowSeq(p: number, value: number?): ColorSequence
	local colorSequenceKeypoints = {}
	for i = 0, 6 do
		local time = i / 6
		table.insert(
			colorSequenceKeypoints,
			ColorSequenceKeypoint.new(time, Color3.fromHSV((p + time * 0.85) % 1, value or 0.72, 1))
		)
	end
	return ColorSequence.new(colorSequenceKeypoints)
end
local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function ghost(part)
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
end

local animations = {}
for i, dance in ipairs(Disco.Dances) do
	local animation = Instance.new("Animation")
	animation.Name = "Disco_" .. i
	animation.AnimationId = dance.AnimationId
	animations[i] = animation
end

local list = {}
local text = "idle"
local function checkEmotes()
	if text ~= "idle" then return end
	text = "running"
	task.spawn(function()
		local dict = {}
		pcall(function()
			ContentProvider:PreloadAsync(animations, function(a, b)
				for i, animation in ipairs(animations) do
					if animation.AnimationId == a then
						dict[i] = b == Enum.AssetFetchStatus.Success
					end
				end
			end)
		end)
		local value = {}
		for i, dance in ipairs(Disco.Dances) do
			local ok = dict[i] ~= false
			list[i] = ok
			if not ok then
				warn(("[Disco] Marketplace emote %q (%d) could not be loaded: left out of the rotation, NOT replaced"):format(
					dance.Name,
					dance.EmoteId
				))
			end
			value[i] = { n = dance.Name, ok = ok }
		end
		pcall(function() LocalPlayer:SetAttribute("DiscoEmoteCheck", HttpService:JSONEncode(value)) end)
		text = "done"
	end)
end
local function availableDances()
	local result = {}
	for i = 1, #Disco.Dances do
		if list[i] ~= false then table.insert(result, i) end
	end
	return result
end

local function loadTracks(animator)
	local states = {}
	for i, animation in ipairs(animations) do
		local success, result = pcall(function() return animator:LoadAnimation(animation) end)
		if not success or not result then
			continue
		end
		result.Priority = Enum.AnimationPriority.Action4
		result.Looped = true
		local state = { track = result, speed = 1 }
		states[i] = state
		task.spawn(function()
			local startTime = os.clock()
			while result.Length <= 0 and os.clock() - startTime < 8 do
				task.wait(0.1)
			end
			if result.Length > 0 then
				local danceSpeed = Disco.DanceSpeed or 1
				local clamped = math.max(2, math.floor(result.Length / (v3 * danceSpeed) + 0.5))
				local ratio = result.Length / (clamped * v3)
				state.speed = if ratio > danceSpeed * 0.85 and ratio < danceSpeed * 1.15 then ratio else danceSpeed
				if result.IsPlaying and result.Speed > 0 then result:AdjustSpeed(state.speed) end
			end
		end)
	end

	return states
end
local function stopTracks(state, value: number?)
	if not state or not state.tracks then return end
	for _, track in pairs(state.tracks) do
		pcall(function() track.track:Stop(value or 0.3) end)
	end
	state.cur, state.frozen = nil, false
end
local function destroyTracks(state)
	if not state or not state.tracks then return end
	for _, track in pairs(state.tracks) do
		pcall(function()
			track.track:Stop(0)
			track.track:Destroy()
		end)
	end
	state.tracks, state.cur, state.frozen = nil, nil, false
end

local function danceTarget(p: number, f: number)
	local result = availableDances()
	if #result == 0 then return nil, 0 end
	local min = math.min(p, f)
	local clamped = math.max(0, (min - discoDropT) / v3)
	local rounded = math.floor(clamped / Disco.SegmentBeats)
	return result[rounded % #result + 1], (clamped - rounded * Disco.SegmentBeats) * v3
end
local function driveDance(state, p: number, f: number, value: number?)
	if not state.tracks then return end
	local cur, v = danceTarget(p, f)
	if not cur then
		stopTracks(state, 0.3)
	else
		local track = state.tracks[cur]
		if not track then return end
		local track2 = track.track
		local length = track2.Length
		local timePosition = if length > 0 then v * track.speed % length else 0
		if state.cur ~= cur then
			local hasCur = state.cur ~= nil
			if hasCur and state.tracks[state.cur] then state.tracks[state.cur].track:Stop(v3) end
			track2:Play(if hasCur then v3 else value or 0.3, 1, track.speed)
			track2.TimePosition = timePosition
			local now2 = os.clock()
			state.cur = cur
			state.lastSync = now2
			state.frozen = false
		end
		if p >= f then
			if not state.frozen then
				state.frozen = true
				track2.TimePosition = timePosition
				track2:AdjustSpeed(0)
			end
		elseif os.clock() - (state.lastSync or 0) > 1 and length > 0 then
			state.lastSync = os.clock()
			local offset = math.abs(track2.TimePosition - timePosition)
			offset = math.min(offset, length - offset)
			if offset > 0.12 then track2.TimePosition = timePosition end
		end
	end
end

local function attr(attributeName: string)
	return LocalPlayer:GetAttribute(attributeName)
end
local function busy(): boolean
	if attr("IsThrowing") == true or attr("ThrowMeterActive") == true or attr("InThrowCinematic") == true then
		return true
	elseif attr("IsTraining") == true or attr("AutoTrainActive") == true then
		return true
	end
	local throwMode = attr("ThrowMode")
	if throwMode ~= nil and throwMode ~= "idle" then return true end
	if
		(tonumber(attr("TutorialStep")) or 0) > 0
		and (not RunService:IsStudio() or attr("DiscoTestNoTutorial") ~= true)
	then
		return true
	end
	local carriedPetUid = attr("CarriedPetUid")
	if type(carriedPetUid) == "string" and carriedPetUid ~= "" then return true end
	for _, instance in ipairs({ LocalPlayer, workspace, ReplicatedStorage }) do
		if instance:GetAttribute("AdminEventActive") == true or instance:GetAttribute("AdminEventLocked") == true then
			return true
		end
	end
	local currentCamera = workspace.CurrentCamera
	if currentCamera and currentCamera.CameraType ~= Enum.CameraType.Custom then return true end
	return false
end
local state = {
	tracks = nil,
	char = nil,
	cur = nil,
	frozen = false,
	lastSync = 0,
	idleSince = nil,
	optOut = false,
	dancing = false,
	ever = false,
}
local function meStop(value: number)
	if state.dancing then stopTracks(state, value) end
	state.dancing = false
end
local function meReset()
	destroyTracks(state)
	state.char, state.dancing, state.idleSince = nil, false, nil
end
LocalPlayer.CharacterRemoving:Connect(meReset)

local state2 = { key = nil, track = nil, char = nil, lastSync = 0, cache = {} }
local force
local function forcedActive(): boolean
	return state2.track ~= nil
end
local state3
local function forceSongStop()
	local previousState = state3
	state3 = nil
	if not previousState then return end
	TweenService:Create(previousState.s, TweenInfo.new(0.6), { Volume = 0 }):Play()
	local duck = previousState.duck
	if duck then
		TweenService:Create(duck, TweenInfo.new(1.6, Enum.EasingStyle.Sine), {
			LowGain = 0,
			MidGain = 0,
			HighGain = 0,
		}):Play()
	end
	task.delay(1.8, function()
		previousState.s:Destroy()
		previousState.g:Destroy()
		if duck then duck:Destroy() end
	end)
end
local function forceSong(at: number, p: number, id: string, name: string?)
	if workspace:FindFirstChild("DiscoParty_Local") then
		forceSongStop()
		return
	end
	if not state3 then
		local soundGroup = ownGroup("ForcedDanceMusic")
		local sound = new(
			"Sound",
			{ Name = "ForcedDanceTrack", SoundId = Disco.SoundId, Volume = 0, SoundGroup = soundGroup },
			SoundService
		)
		local duck
		local music = SoundService:FindFirstChild("Music")
		if music and music:IsA("SoundGroup") then
			duck = new(
				"EqualizerSoundEffect",
				{ Name = "ForcedDanceDuck", Priority = 11, LowGain = 0, MidGain = 0, HighGain = 0 },
				music
			)
			TweenService:Create(duck, TweenInfo.new(0.5), { LowGain = -80, MidGain = -80, HighGain = -80 }):Play()
		end
		state3 = { s = sound, g = soundGroup, duck = duck, id = nil }
	end
	state3.g.Volume = songLevel()
	if state3.id ~= id then
		state3.id = id
		if p - at < 3 and not OwnerShow.Blocked("stage") then
			OwnerShow.Title({
				text = "DANCE!",
				sub = if name and not name:find("loop", 1, true)
					then "Stille picked: " .. name
					else "Stille makes everybody dance",
				a = Color3.fromRGB(255, 120, 220),
				b = Color3.fromRGB(110, 230, 255),
				top = "STILLE SAYS",
				sound = "confetti",
			})
		end
	end
	local s = state3.s
	if not s.IsLoaded then return end
	local timePosition = LiveEventConfig.DiscoSongPos(discoDropT + math.max(0, p - at))
	if not s.IsPlaying then
		s.TimePosition = timePosition
		s:Play()
		TweenService:Create(s, TweenInfo.new(0.35), { Volume = Disco.Volume * 0.85 }):Play()
		return
	end
	if math.abs(s.TimePosition - timePosition) > 0.2 then s.TimePosition = timePosition end
end
local function forceClear()
	for _, instance in pairs(state2.cache) do
		pcall(function() instance:Stop(0.3) end)
		task.delay(0.4, function() pcall(function() instance:Destroy() end) end)
	end
	state2.cache, state2.track, state2.key, state2.char = {}, nil, nil, nil
end
local function forceTick()
	local currentForce = force
	local result = now()
	local flag = type(currentForce) == "table"
		and not currentForce.stop
		and type(currentForce.anim) == "string"
		and (currentForce.uid == "all" or currentForce.uid == LocalPlayer.UserId)
		and result < (tonumber(currentForce.untilAt) or 0)
	if not flag then
		forceSongStop()
		if state2.track or state2.key then forceClear() end
		return
	end
	local at = tonumber(currentForce.at) or 0
	if result < at then return end
	forceSong(
		at,
		result,
		tostring(currentForce.id),
		if type(currentForce.name) == "string" then currentForce.name else nil
	)
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animator or humanoid.Health <= 0 then return end
	if state2.char ~= character then
		forceClear()
		state2.char = character
	end

	local animationId, currentAt, v = currentForce.anim, at, 0
	if type(currentForce.loop) == "table" and #currentForce.loop > 0 then
		local step = tonumber(currentForce.step) or 5
		local rounded = math.floor((result - at) / step)
		v = rounded % #currentForce.loop + 1
		animationId = currentForce.loop[v]
		currentAt = at + rounded * step
	end
	local key = tostring(currentForce.id) .. ":" .. tostring(v) .. ":" .. tostring(currentAt)
	local danceSpeed = Disco.DanceSpeed or 1
	if state2.key ~= key then
		local track = state2.cache[animationId]
		if not track then
			local animation = Instance.new("Animation")
			animation.AnimationId = animationId
			local success, result3 = pcall(function() return animator:LoadAnimation(animation) end)
			if not success or not result3 then return end
			result3.Priority = Enum.AnimationPriority.Action4
			result3.Looped = true
			state2.cache[animationId] = result3
			track = result3
		end
		if state2.track and state2.track ~= track then state2.track:Stop(0.25) end
		if state2.track ~= track or not track.IsPlaying then track:Play(0.25, 1, danceSpeed) end
		track.TimePosition = if track.Length > 0 then (result - currentAt) * danceSpeed % track.Length else 0
		local now2 = os.clock()
		state2.track = track
		state2.key = key
		state2.lastSync = now2
	end
	local track = state2.track
	if track and track.Length > 0 and os.clock() - state2.lastSync > 1 then
		state2.lastSync = os.clock()
		if not track.IsPlaying then track:Play(0.1, 1, danceSpeed) end
		local timePosition = (result - currentAt) * danceSpeed % track.Length
		local offset = math.abs(track.TimePosition - timePosition)
		if math.min(offset, track.Length - offset) > 0.15 then track.TimePosition = timePosition end
	end
end

local currentState

local function musicDuck(state)
	if state.duck and state.duck.Parent then return end
	local music = SoundService:FindFirstChild("Music")
	if not music or not music:IsA("SoundGroup") then return end
	local duck = new(
		"EqualizerSoundEffect",
		{ Name = "DiscoPartyDuck", Priority = 12, LowGain = 0, MidGain = 0, HighGain = 0 },
		music
	)
	TweenService:Create(duck, TweenInfo.new(3, Enum.EasingStyle.Sine), {
		LowGain = -80,
		MidGain = -80,
		HighGain = -80,
	}):Play()
	state.duck = duck
end
local function musicRestore(state, duration: number)
	local duck = state.duck
	state.duck = nil
	if not duck then return end
	local tween = TweenService:Create(duck, TweenInfo.new(duration, Enum.EasingStyle.Sine), {
		LowGain = 0,
		MidGain = 0,
		HighGain = 0,
	})
	tween:Play()
	task.delay(duration + 0.1, function()
		if duck.Parent then duck:Destroy() end
	end)
end

local function buildBall(state)
	local budget = state.budget
	local ballRadius = Disco.BallRadius
	local model = new("Model", { Name = "DiscoBall" }, state.folder)
	local part = new("Part", {
		Name = "Core", Shape = Enum.PartType.Ball, Size = Vector3.one * (ballRadius * 2 - 0.3), Anchored = true,
		Material = Enum.Material.Metal, Color = Color3.fromRGB(46, 46, 56), CFrame = CFrame.new(Disco.BallPos + Vector3.new(0, 60, 0)),
	}, model)
	ghost(part)
	local tile = budget.tile
	local clamped = math.max(6, math.floor(math.pi * ballRadius / tile))
	local glints = {}
	local count = 0
	for i = 0, clamped - 1 do
		local angle = math.rad(-90) + (i + 0.5) * math.pi / clamped
		local product = ballRadius * math.cos(angle)
		local clamped2 = math.max(3, math.floor(2 * math.pi * product / tile))
		for j = 0, clamped2 - 1 do
			count += 1
			local angle2 = 2 * math.pi * j / clamped2 + i % 2 * math.pi / clamped2
			local vector3 = Vector3.new(
				math.cos(angle) * math.cos(angle2),
				math.sin(angle),
				math.cos(angle) * math.sin(angle2)
			)
			local position = part.Position + vector3 * (ballRadius - 0.05)
			local flag = count % 7 == 0
			local v = count * 37 % 11 / 60 + 0.82
			local part2 = new("Part", {
				Name = "Tile", Size = Vector3.new(tile * 0.9, tile * 0.9, 0.3), Anchored = false, Massless = true,
				Material = if flag then Enum.Material.Neon else Enum.Material.SmoothPlastic, Reflectance =
					if flag then 0 else 0.3,
				Color = if flag then Color3.new(1, 1, 1) else Color3.new(v, v, v * 1.04),
				CFrame = CFrame.lookAt(position, position + vector3),
			}, model)
			ghost(part2)
			new("WeldConstraint", { Part0 = part, Part1 = part2 }, part2)
			if flag then table.insert(glints, { part = part2, h = count * 0.137 % 1 }) end
		end
	end
	model.PrimaryPart = part
	state.ball = part
	state.glints = glints
	state.ballAtt = new("Attachment", { Name = "Center" }, part)

	state.burst = new("ParticleEmitter", {
		Name = "Celebration", Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 0, Enabled = false, LightEmission = 1, LightInfluence = 0,
		Lifetime = NumberRange.new(1.6, 2.6), Speed = NumberRange.new(22, 40), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, -22, 0),
		Drag = 1.2,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 0) }),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.8, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = rainbowSeq(0, 0.8), RotSpeed = NumberRange.new(-180, 180), Rotation = NumberRange.new(0, 360),
	}, state.ballAtt)
	if budget.glow then
		state.glow = new("PointLight", { Brightness = 0, Range = 18, Shadows = false }, part)
	end
end

local list2 = { { 0, 0.4 }, { 0.2, 0.5 }, { 0.85, 0.8 }, { 1, 1 } }
local function beamTransparency(x: number): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list2) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], 1 - (1 - item[2]) * x))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function buildBeams(state)
	local budget = state.budget
	local part = new("Part", {
		Name = "BeamFloor", Size = Vector3.one, Transparency = 1, Anchored = true,
		CFrame = CFrame.new(Disco.BeamCenter),
	}, state.folder)
	ghost(part)
	state.beams = {}
	for i = 1, budget.beams do
		local attachment = new("Attachment", { Name = "End" .. i }, part)
		local beam = new("Beam", {
			Attachment0 = state.ballAtt, Attachment1 = attachment, Texture = "rbxassetid://112127736032554", TextureMode = Enum.TextureMode.Stretch,
			FaceCamera = true, Segments = 1, LightEmission = 1, LightInfluence = 0, Width0 = 1.2, Width1 = 8, Brightness = 1.6,

			Transparency = beamTransparency(0),
			Enabled = true,
		}, part)
		table.insert(state.beams, {
			att = attachment,
			beam = beam,
			a0 = (i - 1) / budget.beams * math.pi * 2,
			dir = if i % 2 == 0 then -1 else 1,
		})
	end
	state.beamAlpha = 0
	state.spots = {}
	for i = 1, budget.spots do
		local part2 = new("Part", {
			Name = "Spot" .. i,
			Size = Vector3.new(0.2, 0.2, 0.2),
			Transparency = 1,
			Anchored = true,
			CFrame = CFrame.new(Disco.BallPos),
		}, state.folder)
		ghost(part2)
		local light = new(
			"SpotLight",
			{ Face = Enum.NormalId.Front, Angle = 32, Range = 110, Brightness = 0, Shadows = false },
			part2
		)
		table.insert(state.spots, { part = part2, light = light, a0 = (i - 1) / budget.spots * math.pi * 2 })
	end

	local avatarGround = Disco.AvatarGround
	local direction = (Vector3.new(Disco.AvatarFace.X, avatarGround.Y, Disco.AvatarFace.Z) - avatarGround).Unit
	local part2 = new("Part", {
		Name = "RevealSky", Size = Vector3.new(0.2, 0.2, 0.2), Transparency = 1, Anchored = true,
		CFrame = CFrame.lookAt(
			avatarGround + Vector3.new(0, 95, 0) + direction * 22,
			avatarGround + Vector3.new(0, 22, 0)
		),
	}, state.folder)
	ghost(part2)
	local part3 = new("Part", {
		Name = "RevealBase",
		Size = Vector3.new(0.2, 0.2, 0.2),
		Transparency = 1,
		Anchored = true,
		CFrame = CFrame.new(avatarGround + Vector3.yAxis),
	}, state.folder)
	ghost(part3)
	local attachment0 = new("Attachment", {}, part2)
	local attachment1 = new("Attachment", {}, part3)
	state.revealBeam = new("Beam", {
		Attachment0 = attachment0, Attachment1 = attachment1, Texture = "rbxassetid://112127736032554", TextureMode = Enum.TextureMode.Stretch,
		FaceCamera = true, Segments = 1, LightEmission = 1, LightInfluence = 0, Width0 = 10, Width1 = 42, Brightness = 3,
		Color = ColorSequence.new(Color3.fromRGB(255, 246, 225)),
		Transparency = beamTransparency(0),
	}, part2)

	local stageCenter = Disco.StageCenter
	local stageSize = Disco.StageSize
	local cframe = CFrame.lookAt(stageCenter, Vector3.new(Disco.AvatarFace.X, stageCenter.Y, Disco.AvatarFace.Z))
	local stage = {
		Name = "Stage", Size = Vector3.new(stageSize.X, 1.2, stageSize.Y), Anchored = true, Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(30, 26, 40), CFrame = cframe + Vector3.new(0, 0.6, 0),
	}

	local folder = state.folder
	local part4 = new("Part", stage, folder)
	ghost(part4)

	state.tiles = {}

	local v, v6 = stageSize.X / 7, stageSize.Y / 5
	for i = 1, 7 do
		for j = 1, 5 do
			local part5 = new("Part", {
				Name = "Tile", Size = Vector3.new(v - 0.35, 0.4, v6 - 0.35), Anchored = true, Material = Enum.Material.Neon,
				Color = Color3.fromRGB(70, 70, 82), CFrame = cframe * CFrame.new((i - 4) * v, 1.4, (j - 3) * v6),
			}, state.folder)
			ghost(part5)
			table.insert(state.tiles, { part = part5, h = (i * 0.13 + j * 0.21) % 1 })
		end
	end
	state.pool = new("Part", {
		Name = "SpotPool", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.05, 20, 20), Anchored = true, Material = Enum.Material.Neon,
		Color = Color3.fromRGB(255, 246, 225), Transparency = 1, CFrame = CFrame.new(Disco.AvatarGround + Vector3.new(0, 0.06, 0))
			* CFrame.Angles(0, 0, math.rad(90)),
	}, state.folder)
	ghost(state.pool)
	state.revealAlpha = 0
	if budget.glow then
		state.revealLight = new("SpotLight", {
			Face = Enum.NormalId.Front, Angle = 24, Range = 140, Brightness = 0, Shadows = false,
			Color = Color3.fromRGB(255, 246, 225),
		}, part2)
	end
end

local function buildGiant(state)
	task.wait(0.6)
	local discoParty = ReplicatedStorage:WaitForChild("DiscoParty", 20)
	local avatar = discoParty and discoParty:WaitForChild("Avatar", 20)
	if not avatar or not state.alive then
		if state.alive then warn("[Disco] the giant avatar did not arrive") end
		return
	end

	for _, childName in ipairs({
		"HumanoidRootPart", "Humanoid", "Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm",
		"RightLowerArm", "LeftHand", "RightHand", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot",
	}) do
		if not avatar:WaitForChild(childName, 15) then
			warn("[Disco] the giant avatar is missing", childName)
			return
		end
	end
	task.wait(0.2)
	if not state.alive then return end
	local giantAvatar = avatar:Clone()
	for _, luaSourceContainer in ipairs(giantAvatar:GetDescendants()) do
		if luaSourceContainer:IsA("LuaSourceContainer") then luaSourceContainer:Destroy() end
	end
	local humanoid = giantAvatar:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = giantAvatar:FindFirstChild("HumanoidRootPart")
	for _, childName in ipairs({ "Head", "UpperTorso", "LowerTorso", "LeftFoot", "RightFoot", "LeftHand", "RightHand" }) do
		if not giantAvatar:FindFirstChild(childName) then
			warn("[Disco] the giant avatar arrived incomplete:", childName)
			giantAvatar:Destroy()
			return
		end
	end
	if not humanoid or not humanoidRootPart then
		giantAvatar:Destroy()
	else
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoid.BreakJointsOnDeath = false
		pcall(function() humanoid.EvaluateStateMachine = false end)

		for _, descendant in ipairs(giantAvatar:GetDescendants()) do
			if descendant:IsA("AnimationConstraint") or descendant:IsA("RigidConstraint") then
				local attachment0, attachment1 = descendant.Attachment0, descendant.Attachment1
				if attachment0 and attachment1 and attachment0.Parent and attachment1.Parent then
					local instance = Instance.new(descendant:IsA("AnimationConstraint") and "Motor6D" or "Weld")
					instance.Name = descendant.Name
					instance.Part0 = attachment0.Parent
					instance.Part1 = attachment1.Parent
					instance.C0 = attachment0.CFrame
					instance.C1 = attachment1.CFrame
					instance.Parent = descendant.Parent
				end
				descendant:Destroy()
			elseif descendant:IsA("BallSocketConstraint") or descendant:IsA("NoCollisionConstraint") then
				descendant:Destroy()
			end
		end
		for _, part in ipairs(giantAvatar:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false
				part.Anchored = part == humanoidRootPart
				if part ~= humanoidRootPart then part.Massless = true end
			end
		end
		giantAvatar:ScaleTo(Disco.AvatarScale)

		local avatarGround = Disco.AvatarGround
		local vector3 = Vector3.new(avatarGround.X, avatarGround.Y - 120, avatarGround.Z)
		humanoidRootPart.CFrame = CFrame.lookAt(vector3, Vector3.new(Disco.AvatarFace.X, vector3.Y, Disco.AvatarFace.Z))
		giantAvatar.Name = "GiantStille"
		giantAvatar.Parent = state.folder
		task.wait()
		if not state.alive then
			giantAvatar:Destroy()
		else
			local minY = math.huge
			for _, childName in ipairs({ "LeftFoot", "RightFoot", "LeftLowerLeg", "RightLowerLeg" }) do
				local part = giantAvatar:FindFirstChild(childName)
				if part and part:IsA("BasePart") then
					minY = math.min(minY, part.Position.Y - part.Size.Y / 2)
				end
			end
			local y
			if minY < math.huge then
				y = humanoidRootPart.Position.Y - minY
			else
				y = humanoid.HipHeight + humanoidRootPart.Size.Y / 2
			end
			local y2 = avatarGround.Y + y
			state.giantBase = CFrame.lookAt(
				Vector3.new(avatarGround.X, y2, avatarGround.Z),
				Vector3.new(Disco.AvatarFace.X, y2, Disco.AvatarFace.Z)
			)
			state.giantDepth = y + 60
			humanoidRootPart.CFrame = state.giantBase - Vector3.new(0, state.giantDepth, 0)
			if not state.alive then
				giantAvatar:Destroy()
			else
				local animator = humanoid:FindFirstChildOfClass("Animator") or new("Animator", {}, humanoid)

				local fade = {}
				for _, part in ipairs(giantAvatar:GetDescendants()) do
					if part:IsA("BasePart") and part ~= humanoidRootPart then
						table.insert(fade, part)
					end
				end
				local leftFoot = giantAvatar:FindFirstChild("LeftFoot")
				local rightFoot = giantAvatar:FindFirstChild("RightFoot")

				local hl = new("Highlight", {
					Name = "Spotlit", Adornee = giantAvatar, DepthMode = Enum.HighlightDepthMode.Occluded, FillColor = Color3.fromRGB(255, 244, 214),
					OutlineColor = Color3.fromRGB(255, 250, 235),
					FillTransparency = 1,
					OutlineTransparency = 1,
					Enabled = false,
				}, giantAvatar)
				state.giant = {
					model = giantAvatar, root = humanoidRootPart, tracks = loadTracks(animator), cur = nil, frozen = false, lastSync = 0, lastY = nil,
					hl = hl, hlK = -1,
					fade = fade, fadeK = -1, lf = leftFoot, rf = rightFoot, lift = 0,
				}
				for _, v in ipairs(fade) do
					v.LocalTransparencyModifier = 1
				end
				humanoidRootPart.CFrame = state.giantBase
			end
		end
	end
end

local function buildUI(state)
	local gui = new("ScreenGui", {
		Name = "DiscoPartyUI", ResetOnSpawn = false, IgnoreGuiInset = false, DisplayOrder = 6,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, LocalPlayer:WaitForChild("PlayerGui"))
	local uiScale = new("UIScale", {}, gui)
	local function fit()
		local currentCamera = workspace.CurrentCamera
		local vector = currentCamera and currentCamera.ViewportSize or Vector2.new(1280, 720)
		uiScale.Scale = math.clamp(math.min(vector.X / 900, vector.Y / 520), 0.55, 1)
	end
	fit()
	table.insert(state.conns, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit))
	local function label(parent, text, textSize, options)
		local textLabel = new("TextLabel", {
			BackgroundTransparency = 1,
			Font = font,
			Text = text,
			TextSize = textSize,
			TextColor3 = Color3.new(1, 1, 1),
			Active = false,
		}, parent)
		new(
			"UIStroke",
			{ Color = color, Thickness = math.max(2, textSize / 9), LineJoinMode = Enum.LineJoinMode.Round },
			textLabel
		)
		for k, option in pairs(options or {}) do
			textLabel[k] = option
		end
		return textLabel
	end

	local pill = new("Frame", {
		Name = "Timer", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(236, 40),
		BackgroundColor3 = Color3.fromRGB(26, 18, 44),
		BackgroundTransparency = 0.15,
		Active = false,
	}, gui)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, pill)
	local pillStroke = new(
		"UIStroke",
		{ Color = color, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		pill
	)
	local pillScale = new("UIScale", {}, pill)
	local title = label(pill, "DISCO PARTY", 21, {
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(0, 150, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local tGrad = new("UIGradient", {}, title)
	local clock = label(pill, "2:00", 21, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 0),
		Size = UDim2.new(0, 60, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
	})

	local hero = label(gui, Disco.Name, 64, {
		Name = "Hero",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.2),
		Size = UDim2.fromOffset(900, 80),
		TextTransparency = 1,
		Visible = false,
	})

	local heroGrad = new("UIGradient", {}, hero)
	local heroScale = new("UIScale", {}, hero)
	local thanks = label(gui, "THANKS FOR PARTYING!", 46, {
		Name = "Thanks",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.2),
		Size = UDim2.fromOffset(900, 60),
		TextTransparency = 1,
		Visible = false,
	})

	local thanksGrad = new("UIGradient", {}, thanks)
	local thanksScale = new("UIScale", {}, thanks)
	local count = label(gui, "3", 100, {
		Name = "Count",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.3),
		Size = UDim2.fromOffset(300, 140),
		Visible = false,
	})
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 196, 64)),
	}, count)
	local countScale = new("UIScale", {}, count)
	state.ui = {
		gui = gui, count = count, countScale = countScale, pill = pill, pillStroke = pillStroke, pillScale = pillScale, title = title, tGrad = tGrad,
		clock = clock,
		hero = hero, heroGrad = heroGrad, heroScale = heroScale, thanks = thanks, thanksGrad = thanksGrad, thanksScale = thanksScale,
	}
end

local function setTextAlpha(instance, textAlpha: number)
	instance.TextTransparency = 1 - textAlpha
	local uiStroke = instance:FindFirstChildOfClass("UIStroke")
	if uiStroke then uiStroke.Transparency = 1 - textAlpha end
	instance.Visible = textAlpha > 0.01
end

local function atSpawn(): boolean
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return false end
	local position = humanoidRootPart.Position
	return position.Z > -4 and math.abs(position.X) < 220 and position.Y < 80
end
local function beatZoom(data)
	if not data.alive or data.stopT or data.rm then return end
	local currentCamera = workspace.CurrentCamera
	if not currentCamera or currentCamera.CameraType ~= Enum.CameraType.Custom or not atSpawn() then
		return
	end
	local v = now() - data.startAt
	if RunService:IsStudio() then
		local discoDebugT = LocalPlayer:GetAttribute("DiscoDebugT")
		if type(discoDebugT) == "number" then v = discoDebugT end
	end
	if v < discoDropT or v >= data.F then return end
	local discoBeat = LiveEventConfig.DiscoBeat(LiveEventConfig.DiscoSongPos(v))
	local remainder = discoBeat % 1
	local flag = false
	for _, v6 in ipairs(Disco.Energy) do
		if discoBeat >= v6[1] and discoBeat < v6[2] then flag = true end
	end

	local product = (flag and 0.06 or 0.04) * math.exp(-remainder * 6) * smooth((v - discoDropT) / 1)
	local cframe = currentCamera.CFrame
	local distance = (currentCamera.Focus.Position - cframe.Position).Magnitude
	if distance < 2.5 or product < 0.0001 then return end
	currentCamera.CFrame = cframe + cframe.LookVector * (distance * product)
end

local function teardown(state4)
	if not state4.alive then return end
	state4.alive = false
	pcall(function() RunService:UnbindFromRenderStep("DiscoBeatZoom") end)
	for _, conn in ipairs(state4.conns) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(state4.conns)
	if state4.giant then destroyTracks(state4.giant) end
	meStop(0.35)
	destroyTracks(state)
	state.char, state.idleSince, state.optOut, state.ever = nil, nil, false, false
	musicRestore(state4, 2.5)
	if state4.cc then state4.cc:Destroy() end
	LocalPlayer:SetAttribute("DiscoNight", nil)
	if state4.ui then state4.ui.gui:Destroy() end
	if state4.sound then state4.sound:Destroy() end
	if state4.group then state4.group:Destroy() end
	if state4.folder then state4.folder:Destroy() end
	if currentState == state4 then currentState = nil end
end

local function frame(state4)
	if not state4.alive then return end
	local v = now() - state4.startAt

	local flag = false
	if RunService:IsStudio() then
		local discoDebugT = LocalPlayer:GetAttribute("DiscoDebugT")
		if type(discoDebugT) == "number" then
			v = discoDebugT
			flag = true
		end
	end
	local endT = state4.endT

	local v6 = state4.F + 2
	local v7 = math.max(0.8, endT - (state4.F + 2))
	if state4.stopT then
		v6 = math.min(v6, state4.stopT)
		v7 = 0.8
	end
	if v >= v6 + v7 + 0.05 then
		teardown(state4)
		return
	end
	local ratio = (v - v6) / v7
	local remaining = 1 - smooth(ratio)
	local rm = state4.rm
	local timePosition = LiveEventConfig.DiscoSongPos(v)
	local discoBeat = LiveEventConfig.DiscoBeat(timePosition)
	local remainder = discoBeat % 1
	local ratio2 = v / v3
	local product = (if v < discoDropT then smooth(v / v4) else 1 - smooth((v - discoDropT) / 0.45)) * remaining
	local alpha = if v < discoDropT then 0 else smooth((v - discoDropT) / 0.6) * remaining
	local flag2 = false
	for _, v8 in ipairs(Disco.Energy) do
		if discoBeat >= v8[1] and discoBeat < v8[2] then flag2 = true end
	end
	local v8 = if rm then 0 else (flag2 and 0.035 or 0.012) * math.exp(-remainder * 5) * alpha
	local hue = v / (rm and 20 or 10) % 1
	if v >= state4.F and not state4.stopT then
		local v9 = (v - state4.F) / 2
		hue = (hue + smooth(v9)) % 1
	end
	local sound = state4.sound
	if v > -0.5 and v < v6 then musicDuck(state4) end
	if v >= v6 and state4.duck then musicRestore(state4, if state4.stopT then 2.5 else 3) end
	state4.group.Volume = songLevel()

	local remaining2
	if state4.stopT then
		remaining2 = remaining
	else
		remaining2 = 1 - smooth((v - (state4.F + 1.5)) / math.max(0.5, endT - (state4.F + 1.5)))
	end
	if flag then remaining2 = 0 end
	if sound.IsLoaded and v >= 0 and remaining2 > 0 then
		if not sound.IsPlaying then
			sound.TimePosition = timePosition
			sound:Play()
			state4.lastSync = os.clock()
		elseif os.clock() - state4.lastSync > 1 then
			state4.lastSync = os.clock()
			if math.abs(sound.TimePosition - timePosition) > 0.12 then
				sound.TimePosition = timePosition
			end
		end

		sound.Volume = Disco.Volume * smooth(v / 1.5) * remaining2
	elseif sound.IsPlaying and remaining2 <= 0 then
		sound:Stop()
	end

	local ratio3 = v / v4
	local product2 = smooth(ratio3) * remaining
	local cc = state4.cc
	local v9 = if isCorruption then 0 else product2
	local tintColor = Color3.new(1, 1, 1)
		:Lerp(Color3.fromRGB(160, 168, 240), v9 * 0.26)
		:Lerp(Color3.fromRGB(190, 198, 255), product * 0.18)
		:Lerp(
			Color3.fromHSV(hue, 0.7, 1),
			(isCorruption and 0.1 or 0.18) * alpha
		)
	cc.TintColor = tintColor
	cc.Brightness = (if isCorruption then product2 * 0.05 else v9 * -0.06) - product * 0.03 + v8 * alpha
	cc.Contrast = product2 * 0.05
	cc.Saturation = product * -0.12 + alpha * 0.2

	if state4.stage2 then
		local now2 = os.clock()
		state4.stage2.Fade(smooth(v / 2) * remaining, math.min(0.1, now2 - (state4.fadeAt or now2)))
		state4.fadeAt = now2
		state4.stage2.Update(
			v,
			discoDropT,
			v3,
			discoBeat,
			remainder,
			hue,
			alpha,
			math.max(product, product2 * 0.8) * remaining,
			flag2,
			rm
		)
		local ui = state4.ui
		if ui and ui.count then
			local count, v10 = state4.stage2.Count(v, discoDropT, v3)
			ui.count.Visible = count ~= nil and not state4.stopT
			if count then
				ui.count.Text = count
				ui.countScale.Scale = if rm then 1 else 1.55 - math.min(1, v10 * 4) * 0.55 + 0.12 * v10
				local uiCount = ui.count
				local v11 = (v10 - 0.7) / 0.3
				uiCount.TextTransparency = smooth(v11)
				local uiStroke = ui.count:FindFirstChildOfClass("UIStroke")
				if uiStroke then uiStroke.Transparency = ui.count.TextTransparency end
				if state4.lastCount ~= count then
					state4.lastCount = count
					OwnerShow.Sound("stamp", 0.4, 0.85 + 0.15 * (3 - (tonumber(count) or 3)))
				end
			end
		end
		if v >= discoDropT and not state4.boomed then
			state4.boomed = true
			if v < discoDropT + 1 then OwnerShow.Sound("boom", 0.45) end
		end
	end

	local y = Disco.BallPos.Y + (1 - smooth(v / (discoDropT * 0.9))) * 60 + (1 - remaining) * 60
	local ry = ratio2 * (2 * math.pi) / (rm and 64 or 16)
	local vector3 = Vector3.new(Disco.BallPos.X, y, Disco.BallPos.Z)
	state4.ball.CFrame = CFrame.new(vector3) * CFrame.Angles(0, ry, 0)
	local flag3 = os.clock() - (state4.lastSlow or 0) > 0.05
	if flag3 then
		state4.lastSlow = os.clock()
		for _, glint in ipairs(state4.glints) do
			glint.part.Color = Color3.new(1, 1, 1):Lerp(
				Color3.fromHSV((glint.h + hue) % 1, 0.75, 1),
				alpha * 0.75 + 0.25
			)
		end
		if state4.glow then
			state4.glow.Brightness = (v8 * 4 + 0.8) * alpha
			state4.glow.Color = Color3.fromHSV(hue, 0.5, 1)
		end
		for i, beam in ipairs(state4.beams) do
			beam.beam.Color = ColorSequence.new(Color3.fromHSV((hue + i / #state4.beams) % 1, 0.9, 1))
		end
		local color = Color3.fromRGB(70, 70, 82)
		for _, tile in ipairs(state4.tiles) do
			tile.part.Color = color:Lerp(Color3.fromHSV((tile.h + hue * 1.5) % 1, 0.85, 1), alpha * 0.85 + 0.15)
		end
		local giant = state4.giant
		if giant and giant.hl and alpha > 0 then
			giant.hl.OutlineColor = Color3.fromRGB(255, 250, 235):Lerp(Color3.fromHSV(hue, 0.8, 1), alpha)
		end
		state4.revealBeam.Color = ColorSequence.new(Color3.fromRGB(255, 246, 225):Lerp(
			Color3.fromHSV(hue, 0.55, 1),
			alpha
		))
		if state4.ui then
			state4.ui.tGrad.Color = rainbowSeq(hue * 2, 0.6)
			state4.ui.heroGrad.Color = rainbowSeq(hue * 2)
			state4.ui.thanksGrad.Color = rainbowSeq(hue * 2)
		end
	end

	local beamAlpha = alpha * ((rm and 0 or v8 * 6) + 0.75)
	if math.abs(beamAlpha - state4.beamAlpha) > 0.02 or (beamAlpha == 0) ~= (state4.beamAlpha == 0) then
		state4.beamAlpha = beamAlpha
		local transparency = beamTransparency(beamAlpha)
		for _, beam in ipairs(state4.beams) do
			beam.beam.Transparency = transparency
			beam.beam.Enabled = beamAlpha > 0.001
		end
	end
	if beamAlpha > 0.001 then
		local ratio4 = ratio2 * (2 * math.pi) / (rm and 96 or 32)
		for i, beam in ipairs(state4.beams) do
			local angle = beam.a0 + beam.dir * ratio4
			local product3 = Disco.BeamRadius * ((math.sin(ratio2 * math.pi / 8 + i * 1.7) * 0.5 + 0.5) * 0.4 + 0.6)
			beam.att.Position = Vector3.new(math.cos(angle) * product3, 0, math.sin(angle) * product3)
		end
		for i, spot in ipairs(state4.spots) do
			local angle = spot.a0 - ratio4 * 1.3
			local target = Disco.BeamCenter + Vector3.new(math.cos(angle) * 24, 0, math.sin(angle) * 24)
			spot.part.CFrame = CFrame.lookAt(vector3, target)
			spot.light.Brightness = alpha * 2.2
			if flag3 then spot.light.Color = Color3.fromHSV((hue + i / 4) % 1, 0.7, 1) end
		end
	else
		for _, spot in ipairs(state4.spots) do
			spot.light.Brightness = 0
		end
	end

	local v10 = (v - difference) / 0.6
	local product3 = smooth(v10) * (1 - smooth((v - discoDropT - 1.5) / 1.5) * 0.55) * remaining
	state4.pool.Transparency = 1 - product3 * 0.45
	if math.abs(product3 - state4.revealAlpha) > 0.02 or product3 == 0 and state4.revealAlpha ~= 0 then
		state4.revealAlpha = product3
		state4.revealBeam.Transparency = beamTransparency(product3 * 0.9)
		state4.revealBeam.Enabled = product3 > 0.001
	end

	if state4.revealLight then state4.revealLight.Brightness = product3 * 3 end
	local giant = state4.giant
	if giant and giant.hl and math.abs(product3 - giant.hlK) > 0.02 then
		giant.hlK = product3
		giant.hl.Enabled = product3 > 0.01
		giant.hl.FillTransparency = 1
		giant.hl.OutlineTransparency = 1 - product3 * 0.7
	end

	local giant2 = state4.giant
	if giant2 then
		local ratio4 = (v - difference - 0.2) / (rm and 1.5 or v5 * 0.6)
		local fadeK = smooth(ratio4)
		if state4.stopT or v >= v6 then
			local ratio5 = (v - v6) / v7
			fadeK = math.min(fadeK, 1 - smooth(ratio5))
		end
		if state4.stage2 then fadeK *= 1 - state4.stage2.Hidden() end
		if math.abs(fadeK - giant2.fadeK) > 0.01 or (fadeK == 0) ~= (giant2.fadeK == 0) then
			giant2.fadeK = fadeK
			for _, v11 in ipairs(giant2.fade) do
				v11.LocalTransparencyModifier = 1 - fadeK
			end
		end
		if state4.stage2 then
			local now2 = os.clock()
			state4.stage2.DJ(
				giant2,
				state4.giantBase,
				v,
				discoDropT,
				state4.F,
				discoBeat,
				remainder,
				flag2,
				rm,
				math.min(0.1, now2 - (state4.djAt or now2))
			)
			state4.djAt = now2
		end
	end

	local flag4 = v >= discoDropT and v < state4.F + 2 and not state4.stopT
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not flag4 or state.optOut or not humanoid or humanoid.Health <= 0 or forcedActive() then
		meStop(if state4.stopT then 0.3 else 0.5)
		state.idleSince = nil
	else
		if state.char ~= character then
			destroyTracks(state)
			local animator = humanoid:FindFirstChildOfClass("Animator")
			if animator then
				state.tracks = loadTracks(animator)
				state.char = character
			end
		end

		if busy() or humanoid.Sit then
			if state.dancing then
				meStop(0.15)
			end

			state.idleSince = nil
		else
			state.idleSince = state.idleSince or os.clock()
			if not state.dancing and v < state4.F and os.clock() - state.idleSince >= 0.2 then
				state.dancing, state.ever = true, true
				state.cur = nil
			end
			if state.dancing then driveDance(state, v, state4.F, 0.3) end
		end
	end

	if v >= state4.F and not state4.burstDone and not state4.stopT then
		state4.burstDone = true
		if v < state4.F + 1 then state4.burst:Emit(state4.budget.burst) end
	end

	local ui = state4.ui
	if ui then
		local v11 = v / 0.5
		local textAlpha = smooth(v11) * remaining
		ui.pill.BackgroundTransparency = 1 - textAlpha * 0.85
		ui.pillStroke.Transparency = 1 - textAlpha
		setTextAlpha(ui.title, textAlpha)
		setTextAlpha(ui.clock, textAlpha)
		ui.pill.Visible = textAlpha > 0.01 and LocalPlayer.UserId ~= Disco.OwnerUserId

		local flag5 = (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) > 0
			and not (RunService:IsStudio() and LocalPlayer:GetAttribute("DiscoTestNoTutorial") == true)
		ui.pill.Position = UDim2.new(0.5, 0, 0, if flag5 then 128 else 8)
		local yScale = if flag5 then 0.34 else 0.2
		ui.hero.Position = UDim2.fromScale(0.5, yScale)
		ui.thanks.Position = UDim2.fromScale(0.5, yScale)
		local v12 = math.max(0, endT - math.max(v, 0))
		if state4.stopT then v12 = 0 end
		ui.clock.Text = ("%d:%02d"):format(math.floor(v12 / 60), math.floor(v12 % 60))
		ui.pillScale.Scale = if rm then 1 else math.exp(-remainder * 6) * 0.04 * alpha + 1

		local v13 = (v - discoDropT) / 0.25
		local smoothed = smooth(v13)
		local v14 = (v - discoDropT - 3.4) / 0.6
		local remaining3 = 1 - smooth(v14)
		local textAlpha2 = if v < discoDropT then 0 else smoothed * remaining3 * remaining
		setTextAlpha(ui.hero, textAlpha2)
		if textAlpha2 > 0 then
			if rm then
				ui.heroScale.Scale = 1
			else
				local value = TweenService:GetValue(
					clamp01((v - discoDropT) / 0.45),
					Enum.EasingStyle.Back,
					Enum.EasingDirection.Out
				)
				ui.heroScale.Scale = (0.4 + 0.6 * value)
					* (math.exp(-remainder * 6) * 0.05 + 1)
					* (1 - (1 - remaining3) * 0.15)
			end
			ui.hero.Rotation = if rm then 0 else math.sin(ratio2 * math.pi / 2) * 2.5
		end

		local textAlpha3
		if state4.stopT or v < state4.F then
			textAlpha3 = 0
		else
			textAlpha3 = smooth((v - state4.F) / 0.3) * (1 - smooth((v - state4.F - 2.1) / 0.6))
		end
		setTextAlpha(ui.thanks, textAlpha3)
		if textAlpha3 > 0 then
			ui.thanksScale.Scale = if rm
				then 1
				else 0.6 + 0.4 * TweenService:GetValue(
					clamp01((v - state4.F) / 0.45),
					Enum.EasingStyle.Back,
					Enum.EasingDirection.Out
				)
		end
	end
end

local function startParty(data, preview: boolean)
	checkEmotes()
	local tier = tierName()
	local endT = math.max(Disco.MinSeconds, (tonumber(data.endAt) or 0) - (tonumber(data.startAt) or 0))
	local state = {
		id = data.id, startAt = data.startAt, endT = endT, F = LiveEventConfig.DiscoFinaleT(endT), stopT = nil, preview = preview,
		conns = {}, alive = true, tier = tier, budget = budgets[tier], rm = reducedMotion(), lastSync = 0,
	}
	state.folder = new("Folder", { Name = "DiscoParty_Local" }, workspace)
	state.group = ownGroup("DiscoPartyMusic")
	state.sound = new("Sound", {
		Name = "DiscoPartyTrack",
		SoundId = Disco.SoundId,
		Volume = 0,
		Looped = false,
		SoundGroup = state.group,
	}, SoundService)
	state.cc = new("ColorCorrectionEffect", { Name = "DiscoPartyGrade" }, Lighting)
	if not isCorruption then LocalPlayer:SetAttribute("DiscoNight", true) end
	buildBall(state)
	buildBeams(state)
	buildUI(state)
	local success, result = pcall(DiscoStage.Build, state, Disco)
	if success then
		state.stage2 = result
	else
		warn("[Disco] stage:", result)
	end
	currentState = state
	task.spawn(buildGiant, state)
	table.insert(state.conns, RunService.RenderStepped:Connect(function()
		local success, result = pcall(frame, state)
		if not success then
			warn("[Disco] frame error:", result)
			teardown(state)
		end
	end))
	pcall(function() RunService:UnbindFromRenderStep("DiscoBeatZoom") end)
	RunService:BindToRenderStep("DiscoBeatZoom", Enum.RenderPriority.Camera.Value + 1, function()
		pcall(beatZoom, state)
	end)

	pcall(function()
		table.insert(
			state.conns,
			GuiService:GetPropertyChangedSignal("ReducedMotionEnabled")
				:Connect(function() state.rm = reducedMotion() end)
		)
	end)
end

local lastLiveEventState, result3
local function globalRec()
	local liveEventState = ReplicatedStorage:GetAttribute("LiveEventState")
	if liveEventState ~= lastLiveEventState then
		lastLiveEventState = liveEventState
		local success, result = pcall(function() return HttpService:JSONDecode(liveEventState) end)
		result3 = if success and type(result) == "table" then result else nil
	end
	force = result3 and type(result3.force) == "table" and result3.force or nil
	return result3 and type(result3.disco) == "table" and result3.disco or nil
end
local function previewRec()
	local discoPreview = LocalPlayer:GetAttribute("DiscoPreview")
	if type(discoPreview) ~= "string" or discoPreview == "" then return nil end
	local success, result = pcall(function() return HttpService:JSONDecode(discoPreview) end)
	return if success and type(result) == "table" then result else nil
end
local function live(data, p: number): boolean
	return data ~= nil
		and type(data.startAt) == "number"
		and type(data.endAt) == "number"
		and not data.stoppedAt
		and p < data.endAt - 0.3
end
local function evaluate()
	local result = now()
	local data = globalRec()
	local data2 = previewRec()
	local v
	local flag = false
	if live(data, result) then
		v = data
	elseif live(data2, result) then
		v = data2
		flag = true
	end
	if currentState then
		local v6 = v and v.id == currentState.id
		if not v6 and not currentState.stopT then
			currentState.stopT = result - currentState.startAt
		end
		return
	end
	if v then startParty(v, flag) end
end
ReplicatedStorage:GetAttributeChangedSignal("LiveEventState"):Connect(evaluate)
LocalPlayer:GetAttributeChangedSignal("DiscoPreview"):Connect(evaluate)
task.spawn(function()
	while true do
		pcall(evaluate)
		task.wait(0.5)
	end
end)

if LocalPlayer.UserId == Disco.OwnerUserId then task.delay(6, checkEmotes) end
task.spawn(function()
	while true do
		pcall(globalRec)
		local success, result = pcall(forceTick)
		if not success then warn("[Disco] forced dance:", result) end
		task.wait(0.1)
	end
end)
LocalPlayer.CharacterRemoving:Connect(function() state2.track, state2.char = nil, nil end)