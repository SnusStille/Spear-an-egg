local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SpearHandlingConfig = require(Shared:WaitForChild("SpearHandlingConfig"))
local SpearHandlingClips = require(Shared:WaitForChild("SpearHandlingClips"))
local SpearHandlingBridge = require(Shared:WaitForChild("SpearHandlingBridge"))
local ThrowConfig = require(Shared:WaitForChild("ThrowConfig"))
local WeaponStyle = require(Shared:WaitForChild("WeaponStyle"))
local SpearHandling = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SpearHandling")
local Sounds = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Sounds")

local LocalPlayer = Players.LocalPlayer
local HandOffset = ThrowConfig.HandOffset

local childNames = {
	UpperTorso = "Waist",
	Head = "Neck",
	RightUpperArm = "RightShoulder",
	RightLowerArm = "RightElbow",
	RightHand = "RightWrist",
	LeftUpperArm = "LeftShoulder",
	LeftLowerArm = "LeftElbow",
	LeftHand = "LeftWrist",
	LowerTorso = "Root",
	RightUpperLeg = "RightHip",
	RightLowerLeg = "RightKnee",
	RightFoot = "RightAnkle",
	LeftUpperLeg = "LeftHip",
	LeftLowerLeg = "LeftKnee",
	LeftFoot = "LeftAnkle",
}

local list = { "RightUpperArm", "RightLowerArm", "RightHand" }
local list2 = { "LeftUpperArm", "LeftLowerArm", "LeftHand" }

local list3 = {
	"LowerTorso", "UpperTorso", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand",
	"RightUpperLeg", "RightLowerLeg", "RightFoot", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
}
local list4 = {
	"LowerTorso", "UpperTorso", "Head", "RightUpperLeg", "RightLowerLeg", "RightFoot", "LeftUpperLeg", "LeftLowerLeg",
	"LeftFoot",
}

local function decode(data)
	local v = {
		length = data.length, n = data.frames, fps = data.fps or 60, loop = data.loop == true, markers = data.markers
			or {},
		tw = data.tw, kBal = data.kBal, kHold = data.kHold, J = {},
		kR = data.kR, kL = data.kL, twR = data.twR, twL = data.twL, bR = data.bR, bL = data.bL,
	}
	for k, joint in pairs(data.joints) do
		local cframes = table.create(data.frames)
		for i = 0, data.frames - 1 do
			local v2 = i * 7
			cframes[i + 1] = CFrame.new(
				joint[v2 + 1],
				joint[v2 + 2],
				joint[v2 + 3],
				joint[v2 + 4],
				joint[v2 + 5],
				joint[v2 + 6],
				joint[v2 + 7]
			)
		end
		v.J[k] = cframes
	end
	return v
end
local draw = decode(SpearHandlingClips.draw)
local holster = decode(SpearHandlingClips.holster)

local idle = decode(SpearHandlingClips.idle)
local walk = decode(SpearHandlingClips.walk)
local run = decode(SpearHandlingClips.run)
local keys = {}
for key in pairs(idle.J) do
	table.insert(keys, key)
end
local grab = draw.markers.Grab
local spin = draw.markers.Spin
local catch = draw.markers.Catch
local secure = holster.markers.Secure

local v = {
	dual = false, DRAW = draw, HOLSTER = holster, IDLE = idle, WALK = walk, RUN = run,
	GRAB = grab, SPIN = spin, CATCH = catch, SECURE = secure, CLEAR = draw.markers.Clear,
}
local DualHandlingClips = require(Shared:WaitForChild("DualHandlingClips"))
local state = {
	dual = true, DRAW = decode(DualHandlingClips.draw), HOLSTER = decode(DualHandlingClips.holster), IDLE = decode(DualHandlingClips.idle),
	WALK = decode(DualHandlingClips.walk), RUN = decode(DualHandlingClips.run),
}
state.GRAB, state.SPIN, state.CATCH = state.DRAW.markers.Grab, state.DRAW.markers.Spin, state.DRAW.markers.Catch
state.SECURE, state.CLEAR = state.HOLSTER.markers.Secure, 0.4
local handOffsetL = ThrowConfig.HandOffsetL or HandOffset

local HeavyHandlingClips = require(Shared:WaitForChild("HeavyHandlingClips"))
local state2 = {
	dual = false, heavy = true, DRAW = decode(HeavyHandlingClips.draw), HOLSTER = decode(HeavyHandlingClips.holster), IDLE = decode(HeavyHandlingClips.idle),
	WALK = decode(HeavyHandlingClips.walk), RUN = decode(HeavyHandlingClips.run),
}
state2.GRAB, state2.SPIN, state2.CATCH = state2.DRAW.markers.Grab, state2.DRAW.markers.Spin, state2.DRAW.markers.Catch
state2.IMPACT, state2.SECURE, state2.CLEAR = state2.DRAW.markers.Impact, state2.HOLSTER.markers.Secure, 0.45

local HeavyLineClips = require(Shared:WaitForChild("HeavyLineClips"))
local line = {
	READY = decode(HeavyLineClips.ready),
	THROW = decode(HeavyLineClips.throw),
	TRAIN = decode(HeavyLineClips.train),
}
state2.LINE = line

local currentState
local function wyrmClass()
	if currentState then return currentState end
	local WyrmClips = require(Shared:WaitForChild("WyrmClips"))
	local WyrmLineClips = require(Shared:WaitForChild("WyrmLineClips"))
	local state = {
		dual = false, heavy = true, wyrm = true, DRAW = decode(WyrmClips.draw), HOLSTER = decode(WyrmClips.holster), IDLE = decode(WyrmClips.idle),
		WALK = decode(WyrmClips.walk), RUN = decode(WyrmClips.run),
		LINE = {
			READY = decode(WyrmLineClips.ready),
			THROW = decode(WyrmLineClips.throw),
			TRAIN = decode(WyrmLineClips.train),
		},
	}
	state.GRAB, state.SPIN, state.CATCH, state.IMPACT = state.DRAW.markers.Grab, state.DRAW.markers.Spin, state.DRAW.markers.Catch, state.DRAW.markers.Impact
	state.SECURE, state.CLEAR = state.HOLSTER.markers.Secure, 0.45
	currentState = state
	return state
end
local SpearAnimations = require(script.Parent:WaitForChild("ThrowModules"):WaitForChild("SpearAnimations"))
local TrainingConfig = require(Shared:WaitForChild("TrainingConfig"))

local function idx(data, p: number)
	if data.loop then
		local remainder = p * data.fps % data.n
		local rounded = math.floor(remainder)
		return rounded + 1, (rounded + 1) % data.n + 1, remainder - rounded
	end
	local clamped = math.clamp(p * data.fps, 0, data.n - 1)
	local rounded = math.floor(clamped)
	return rounded + 1, math.min(rounded + 1, data.n - 1) + 1, clamped - rounded
end
local function jointAt(data, key: string, y: number)
	local key2, key3, alpha = idx(data, y)
	local entry = data.J[key]
	return entry[key2]:Lerp(entry[key3], alpha)
end
local function chanAt(data, x, y: number)
	local key, key2, v = idx(data, y)
	return x[key] + (x[key2] - x[key]) * v
end
local function ramp(p: number, p2: number, p3: number): number
	local clamped = math.clamp((p - p2) / (p3 - p2), 0, 1)
	return clamped * clamped * (3 - clamped * 2)
end

local recsByChar = {}
local fn

local function spearDims(state3)
	local equippedSpear = state3.char:FindFirstChild("EquippedSpear")
	local equippedSpearL = state3.char:FindFirstChild("EquippedSpearL")
	if equippedSpear == state3.dimsFor and equippedSpearL == state3.dimsForL then return end
	state3.dimsFor = equippedSpear
	state3.dimsForL = equippedSpearL
	local tipOffset = equippedSpear and equippedSpear:GetAttribute("TipOffset")
	local buttOffset = equippedSpear and equippedSpear:GetAttribute("ButtOffset")
	if type(tipOffset) ~= "number" then tipOffset = 2.5 end
	if type(buttOffset) ~= "number" then buttOffset = 4.6 end
	local spearId = state3.char:GetAttribute("SpearId")
	local v2 = type(spearId) == "string" and SpearHandlingConfig.Grip[spearId] or {}
	local clamped = math.max(0, (buttOffset - tipOffset) / 2)
	state3.tip = tipOffset
	state3.butt = buttOffset
	state3.spinSlide = v2.spinSlide or clamped

	state3.holdSlide = v2.holdSlide or math.max(0, buttOffset - SpearHandlingConfig.HoldButtReach)
	state3.leanCfg = math.rad(v2.lean or 0)

	local charEquippedSpearL = state3.char:FindFirstChild("EquippedSpearL")
	if charEquippedSpearL and SpearHandlingConfig.IsDual(spearId) then
		state3.cls = state
	elseif SpearHandlingConfig.IsWyrm(spearId) then
		state3.cls = wyrmClass()
	elseif SpearHandlingConfig.IsHeavy(spearId) then
		state3.cls = state2
	else
		state3.cls = v
	end
	if state3.cls.wyrm then
		state3.holdSlide = 0.75
	elseif state3.cls.heavy then
		state3.holdSlide = math.max(0, buttOffset - SpearHandlingConfig.HeavyButtReach)
	end
	if state3.cls.dual then
		local buttOffset2 = charEquippedSpearL:GetAttribute("ButtOffset")
		if type(buttOffset2) ~= "number" then buttOffset2 = buttOffset end
		state3.holdSlide = math.max(0, buttOffset - SpearHandlingConfig.DualButtReach)
		state3.holdL = math.max(0, buttOffset2 - SpearHandlingConfig.DualButtReach)
		state3.tipL = charEquippedSpearL:GetAttribute("TipOffset") or tipOffset
	end
end

local function parts(state): boolean
	local char = state.char
	state.hand = char:FindFirstChild("RightHand")
	state.handL = char:FindFirstChild("LeftHand")
	state.torso = char:FindFirstChild("UpperTorso")
	state.hrp = char:FindFirstChild("HumanoidRootPart")
	state.hum = char:FindFirstChildOfClass("Humanoid")
	local nMotors = 0
	for childName, childName2 in pairs(childNames) do
		local child = char:FindFirstChild(childName)
		local child2 = child and child:FindFirstChild(childName2)
		if child2 and (child2:IsA("Motor6D") or child2:IsA("AnimationConstraint")) then
			state.motors[childName] = child2
			nMotors += 1
		end
	end
	local rightUpperLeg = char:FindFirstChild("RightUpperLeg")
	state.hip = rightUpperLeg and rightUpperLeg:FindFirstChild("RightHip")
	state.nMotors = nMotors
	return state.hand ~= nil and state.torso ~= nil and state.hrp ~= nil and nMotors >= 6
end

local function gripOf(p)
	local spearGrip = p.hand and p.hand:FindFirstChild("SpearGrip")
	return if spearGrip and spearGrip:IsA("Motor6D") and spearGrip.Part1 then spearGrip else nil
end

local function gripLOf(p)
	if not p.cls or not p.cls.dual then return nil end
	local spearGripL = p.handL and p.handL:FindFirstChild("SpearGripL")
	return if spearGripL and spearGripL:IsA("Motor6D") and spearGripL.Part1 then spearGripL else nil
end

local function transfer(data, flag: boolean, dur: number, cframe: CFrame, flag2: boolean?)
	local grip = if flag2 then gripLOf(data) else gripOf(data)
	if not grip then return end

	local key = flag2 and "glideL" or "glide"
	local part0 = if flag then (if flag2 then data.handL else data.hand) else data.torso
	local v = if flag then (if flag2 then handOffsetL else HandOffset) else ThrowConfig.BackC0(grip.Part1.Parent)
	if grip.Part0 == part0 and dur <= 0 then
		grip.C0 = v
		data[key] = nil
		return
	end
	local product = part0.CFrame:Inverse() * grip.Part1.CFrame * grip.C1 * cframe:Inverse()
	grip.Part0 = part0
	grip.C0 = product
	data[key] = { from = product, to = v, t0 = os.clock(), dur = math.max(dur, 0.001), grip = grip }
end

local function stepGlide(object)
	for _, key in ipairs({ "glide", "glideL" }) do
		local entry = object[key]
		if entry then
			if entry.grip.Parent == nil then
				object[key] = nil
			else
				local alpha = ramp(os.clock() - entry.t0, 0, entry.dur)
				entry.grip.C0 = entry.from:Lerp(entry.to, alpha)
				if alpha >= 1 then object[key] = nil end
			end
		end
	end
end

local function onBack(p): boolean
	local grip = gripOf(p)
	return grip == nil or grip.Part0 ~= p.hand
end

local function ensureBack(object)
	for _, v in ipairs({ false, true }) do
		local joint = if v then gripLOf(object) else gripOf(object)
		if joint then
			if joint.Part0 ~= object.torso and not object[v and "glideL" or "glide"] then
				joint.Part0 = object.torso
				joint.C0 = ThrowConfig.BackC0(joint.Part1.Parent)
			end
			joint.Transform = CFrame.new()
		end
	end
end

local function ensureHand(state)
	local joint = gripOf(state)
	if joint and joint.Part0 ~= state.hand then
		joint.Part0 = state.hand
		joint.C0 = HandOffset
		state.glide = nil
	end
	local joint2 = gripLOf(state)
	if joint2 and joint2.Part0 ~= state.handL then
		joint2.Part0 = state.handL
		joint2.C0 = handOffsetL
		state.glideL = nil
	end
end

local function camPos()
	local currentCamera = Workspace.CurrentCamera
	return if currentCamera then currentCamera.CFrame.Position else Vector3.zero
end

local soundsById = {}
local function playCue(data, data2)
	local sound = data2.name and Sounds:FindFirstChild(data2.name)
	if not sound and data2.id then
		local sound2 = soundsById[data2.id]
		if not sound2 then
			sound2 = Instance.new("Sound")
			sound2.SoundId = data2.id
			sound2.Volume = data2.volume or 0.6
			soundsById[data2.id] = sound2
			task.spawn(function()
				pcall(function() game:GetService("ContentProvider"):PreloadAsync({ sound2 }) end)
			end)
		end
		sound = sound2
	end
	if not sound or not data.hrp then return end
	if
		not data.isLocal
		and (
			data2 == SpearHandlingConfig.Sounds.Impact
			or (data.hrp.Position - camPos()).Magnitude > SpearHandlingConfig.SoundRange
		)
	then
		return
	end
	local key = data2.key or data2.name or data2.id
	local sound2 = data.sounds[key]
	if sound2 then sound2:Destroy() end
	local clone = sound:Clone()
	local sfx = SoundService:FindFirstChild("SFX")
	if sfx and sfx:IsA("SoundGroup") then clone.SoundGroup = sfx end

	WeaponStyle.ApplyAudio(data.char:GetAttribute("SpearId"), clone, data2.style)
	if not data.isLocal then clone.Volume *= 0.4 end
	clone.Parent = data.hrp
	clone:Play()
	data.sounds[key] = clone
	local duration = if sound.TimeLength > 0 then sound.TimeLength / math.max(0.5, clone.PlaybackSpeed) + 0.3 else 2.5
	task.delay(duration, function()
		if data.sounds[key] == clone then data.sounds[key] = nil end
		clone:Destroy()
	end)
end

local function fadeCue(object, key: string)
	local sound = object.sounds[key]
	if not sound then return end
	object.sounds[key] = nil
	TweenService:Create(sound, TweenInfo.new(0.12), { Volume = 0 }):Play()
	task.delay(0.14, function() sound:Destroy() end)
end

local function trailOff(object, flag: boolean)
	local trail = object.trail
	if not trail then return end
	object.trail = nil
	if flag then
		for _, instance in ipairs(trail) do
			instance:Destroy()
		end
	else
		for _, trail2 in ipairs(trail) do
			if trail2:IsA("Trail") then trail2.Enabled = false end
		end
		task.delay(0.35, function()
			for _, instance in ipairs(trail) do
				instance:Destroy()
			end
		end)
	end
end

local function trailOn(state)
	trailOff(state, true)
	if
		not state.isLocal
		and state.hrp
		and (state.hrp.Position - camPos()).Magnitude > SpearHandlingConfig.TrailRange
	then
		return
	end
	local _spearId = state.char:GetAttribute("SpearId")
	local trail = {}
	for i, childName in ipairs(if state.cls and state.cls.dual then { "EquippedSpear", "EquippedSpearL" } else { "EquippedSpear" }) do
		local child = state.char:FindFirstChild(childName)
		local spearHandle = child and child:FindFirstChild("SpearHandle")
		if spearHandle then
			local v = (if i == 2 then state.tipL else state.tip) or 2.5
			local handlingTrail0 = Instance.new("Attachment")
			handlingTrail0.Name = "HandlingTrail0"
			handlingTrail0.Position = Vector3.new(0, 0, -v * 0.97)
			local handlingTrail1 = Instance.new("Attachment")
			handlingTrail1.Name = "HandlingTrail1"
			handlingTrail1.Position = Vector3.new(0, 0, -v * 0.97 + 0.42)
			local handlingTrail = Instance.new("Trail")
			handlingTrail.Name = "HandlingTrail"
			handlingTrail.Attachment0 = handlingTrail0
			handlingTrail.Attachment1 = handlingTrail1
			handlingTrail.Lifetime = 0.17
			handlingTrail.MinLength = 0.02
			handlingTrail.LightEmission = 0.35
			handlingTrail.LightInfluence = 0
			local spearId = state.char:GetAttribute("SpearId")
			if WeaponStyle.Has(spearId) then
				handlingTrail.Color = WeaponStyle.Trail(spearId, i == 2 and "L" or nil)
			else
				handlingTrail.Color = ColorSequence.new(Color3.fromRGB(240, 248, 255))
			end
			handlingTrail.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.4),
				NumberSequenceKeypoint.new(1, 1),
			})
			handlingTrail.WidthScale = NumberSequence.new(1, 0.3)
			handlingTrail0.Parent = spearHandle
			handlingTrail1.Parent = spearHandle
			handlingTrail.Parent = spearHandle
			table.insert(trail, handlingTrail0)
			table.insert(trail, handlingTrail1)
			table.insert(trail, handlingTrail)
		end
	end
	if #trail > 0 then state.trail = trail end
end

local state3 = { applied = false, base = 0, mine = 0, lastBase = nil, lastMine = nil, hum = nil, setting = false }
local function speedApply(hum)
	if state3.applied and state3.hum == hum then return end
	local walkSpeed = hum.WalkSpeed
	if walkSpeed <= 0 then return end
	local v = walkSpeed
	if state3.lastMine and math.abs(walkSpeed - state3.lastMine) < 0.001 and state3.hum == hum then
		v = state3.lastBase
	end
	state3.hum = hum
	state3.applied = true
	state3.base = v
	state3.mult = SpearHandlingConfig.SpeedFor(hum.Parent and hum.Parent:GetAttribute("SpearId"))
	state3.mine = v * state3.mult
	local mine = state3.mine
	state3.lastBase = v
	state3.lastMine = mine
	state3.setting = true
	hum.WalkSpeed = state3.mine
	state3.setting = false
end
local function speedRemove()
	local hum = state3.hum
	if not state3.applied or not hum then
		state3.applied = false
		return
	end
	state3.applied = false
	if math.abs(hum.WalkSpeed - state3.mine) < 0.001 then
		state3.setting = true
		hum.WalkSpeed = state3.base
		state3.setting = false
	end
end
local function watchSpeed(humanoid)
	humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
		if state3.setting or not state3.applied or state3.hum ~= humanoid then return end
		local walkSpeed = humanoid.WalkSpeed
		if math.abs(walkSpeed - state3.mine) < 0.001 then return end
		if walkSpeed <= 0 then
			state3.applied = false
			return
		end

		state3.base = walkSpeed
		state3.mine = walkSpeed * (state3.mult or SpearHandlingConfig.SpeedMultiplier)
		state3.lastBase, state3.lastMine = state3.base, state3.mine
		state3.setting = true
		humanoid.WalkSpeed = state3.mine
		state3.setting = false
	end)
end

local lastFov = 0
local function setFov(fov: number)
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	if math.abs(fov - lastFov) < 0.0001 then return end
	currentCamera.FieldOfView += fov - lastFov
	lastFov = fov
end
local function reduced()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end

local endTime = 0
local flag = false
local function activity(): boolean
	if
		LocalPlayer:GetAttribute("IsThrowing") == true
		or LocalPlayer:GetAttribute("IsTraining") == true
		or LocalPlayer:GetAttribute("GiantEggFight") ~= nil
	then
		return true
	end
	local inThrowCinematic = LocalPlayer:GetAttribute("InThrowCinematic") == true
	if inThrowCinematic then flag = true end
	if endTime > 0 then
		if inThrowCinematic or os.clock() < endTime then return true end
		if flag or os.clock() >= endTime then
			endTime = 0
			flag = false
		end
	end
	return inThrowCinematic
end

local byState = {
	stowed = "Holstered",
	draw = "Drawing",
	held = "Held",
	snapIn = "Held",
	holster = "Holstering",
	snapOut = "Interrupted",
	abort = "Interrupted",
}
local currentRec
local currentActivity = false

local endTime2 = 0

local function publish(p)
	if not p.isLocal then return end
	local spearHandlingState = currentActivity and "ActivityControlled" or byState[p.state] or p.state
	if LocalPlayer:GetAttribute("SpearHandlingState") ~= spearHandlingState then
		LocalPlayer:SetAttribute("SpearHandlingState", spearHandlingState)
		SpearHandlingBridge._fire(spearHandlingState)
	end
end

local function capture(state)
	state.xfrom = state.last and table.clone(state.last) or nil
	state.xT0 = os.clock()
	local grip = gripOf(state)
	state.xGrip = if grip and grip.Part0 == state.hand then grip.Transform else nil
	local gripL = gripLOf(state)
	state.xGripL = if gripL and gripL.Part0 == state.handL then gripL.Transform else nil
end

local function setState(object, state: string, value: number?)
	if state ~= "held" and state ~= "snapIn" and object.drag then fn(object) end
	if state ~= "held" then object.hpitch = 0 end
	if object.state == "draw" and state ~= "held" then
		fadeCue(object, "SpearFlourish")
		trailOff(object, true)
	end

	if object.state == "draw" or object.state == "holster" or object.state == "held" or object.state == "snapIn" then
		capture(object)
	end
	object.state = state
	object.t0 = os.clock() - (value or 0)
	object.fired = {}
	publish(object)
end

local function startDraw(data)
	spearDims(data)
	if data.state == "holster" and not onBack(data) then
		setState(data, "draw", (data.cls or v).CLEAR)
		data.fired.Equip, data.fired.grab = true, true
	else
		setState(data, "draw", 0)
	end
end

local function startHolster(p)
	spearDims(p)
	if onBack(p) then
		setState(p, "abort")
	else
		setState(p, "holster", 0)
	end
end

local function startSnapOut(data)
	if data.state == "stowed" then return end
	setState(data, "snapOut")
	local grip = gripOf(data)
	if grip and grip.Part0 == data.hand and data.char:GetAttribute("SpearInHand") ~= true then
		transfer(data, false, 0.14, CFrame.new())
		grip.Transform = CFrame.new()
	end
	local gripL = gripLOf(data)
	if gripL and gripL.Part0 == data.handL and data.char:GetAttribute("SpearInHand") ~= true then
		transfer(data, false, 0.14, CFrame.new(), true)
		gripL.Transform = CFrame.new()
	end
end

local function startSnapIn(p)
	spearDims(p)
	setState(p, "snapIn")
	local grip = gripOf(p)
	if grip then
		local cframe = CFrame.new(0, 0, -p.holdSlide)
		transfer(p, true, 0.3, cframe)
		grip.Transform = cframe
	end
	local gripL = gripLOf(p)
	if gripL then
		local cframe = CFrame.new(0, 0, -(p.holdL or 0))
		transfer(p, true, 0.3, cframe, true)
		gripL.Transform = cframe
	end
end

local function onServer(rec)
	local spearDrawn = rec.char:GetAttribute("SpearDrawn") == true
	local spearDrawMode = rec.char:GetAttribute("SpearDrawMode")
	if rec.isLocal and rec.expect ~= nil and rec.expect.on == spearDrawn then
		rec.expect = nil
	else
		rec.expect = nil
		if rec.isLocal and activity() and spearDrawn then return end
		if spearDrawn then
			if rec.state == "draw" or rec.state == "held" or rec.state == "snapIn" then return end
			if spearDrawMode == "snap" then
				startSnapIn(rec)
			else
				startDraw(rec)
			end
		else
			if rec.state == "stowed" or rec.state == "holster" or rec.state == "snapOut" or rec.state == "abort" then
				return
			end
			if spearDrawMode == "snap" then
				startSnapOut(rec)
			else
				startHolster(rec)
			end
		end
	end
end

local function newRec(char, player)
	local rec = {
		char = char, player = player, isLocal = player == LocalPlayer, state = "stowed", t0 = 0, motors = {},
		sounds = {}, fired = {}, last = nil, lean = 0, follow = 0, prevHv = 0,
		conns = {},
	}
	recsByChar[char] = rec
	table.insert(rec.conns, char:GetAttributeChangedSignal("SpearDrawSeq"):Connect(function()
		onServer(rec)
	end))
	table.insert(rec.conns, char:GetAttributeChangedSignal("SpearDrawn"):Connect(function()
		onServer(rec)
	end))
	table.insert(rec.conns, char.AncestryChanged:Connect(function()
		if char.Parent then return end
		for _, conn in ipairs(rec.conns) do
			conn:Disconnect()
		end
		trailOff(rec, true)
		if rec.drag then
			rec.drag.part:Destroy()
			rec.drag = nil
		end
		for _, sound in pairs(rec.sounds) do
			sound:Destroy()
		end
		recsByChar[char] = nil
		if currentRec == rec then
			currentRec = nil
			speedRemove()
			setFov(0)
		end
	end))
	if rec.isLocal then
		currentRec = rec
		publish(rec)
		task.spawn(function()
			local humanoid = char:WaitForChild("Humanoid", 10)
			if not humanoid or recsByChar[char] ~= rec then return end
			state3.applied = false
			state3.hum = humanoid
			state3.lastMine = nil
			state3.lastBase = nil
			watchSpeed(humanoid)
			humanoid.Died:Connect(function()
				speedRemove()
				setFov(0)
				if recsByChar[char] == rec then startSnapOut(rec) end
			end)
		end)
	end

	task.defer(function()
		if
			recsByChar[char] == rec
			and char:GetAttribute("SpearDrawn") == true
			and rec.state == "stowed"
			and (not rec.isLocal or not activity())
		then
			startSnapIn(rec)
		end
	end)
	return rec
end

local function trackPlayer(player)
	player.CharacterAdded:Connect(function(character) newRec(character, player) end)
	if player.Character then newRec(player.Character, player) end
end
Players.PlayerAdded:Connect(trackPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	trackPlayer(player)
end

local flag2 = false
local list5 = {}

local function supported()
	local character = LocalPlayer.Character
	local spearId = character and character:GetAttribute("SpearId")
	return character ~= nil
		and character:FindFirstChild("EquippedSpear") ~= nil
		and (character:FindFirstChild("EquippedSpearL") == nil or SpearHandlingConfig.IsDual(spearId))
		and SpearHandlingConfig.Supported(spearId)
end

local function alive(): boolean
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

local function isOut(currentRec): boolean
	return currentRec ~= nil
		and (currentRec.state == "draw" or currentRec.state == "held" or currentRec.state == "snapIn")
end

local function toggle(): boolean
	-- Cancel pending pet selections when switching back before the holster animation ends.
	table.clear(list5)
	if (LocalPlayer:GetAttribute("CarriedPetUid") or "") ~= "" then
		ReplicatedStorage.Remotes.CarryPet:FireServer(nil)
		if isOut(currentRec) then return true end
	end
	local currentRec2 = currentRec
	if not currentRec2 or not alive() or activity() then
		return false
	end
	if currentRec2.state == "stowed" then
		if not supported() then return false end
		if not parts(currentRec2) then return false end
		startDraw(currentRec2)
		currentRec2.expect = { on = true, at = os.clock() + 1 }
		SpearHandling:FireServer("Draw")
		return true
	elseif currentRec2.state == "held" then
		startHolster(currentRec2)
		currentRec2.expect = { on = false, at = os.clock() + 1 }
		SpearHandling:FireServer("Holster")
		return true
	end
	flag2 = not flag2
	return true
end

local flag3 = false
SpearHandlingBridge._set("Toggle", function()
	flag3 = true
	return toggle()
end)
SpearHandlingBridge._set("IsOut", function()
	return isOut(currentRec)
end)
SpearHandlingBridge._set("State", function()
	return LocalPlayer:GetAttribute("SpearHandlingState") or "Holstered"
end)
SpearHandlingBridge._set("Supported", supported)
SpearHandlingBridge._set("BeforeCarry", function(callback)
	local currentRec2 = currentRec
	if currentRec2 and (isOut(currentRec2) or currentRec2.state == "holster") then
		table.insert(list5, callback)
		flag2 = false
		if currentRec2.state == "held" or currentRec2.state == "snapIn" then
			startHolster(currentRec2)
			currentRec2.expect = { on = false, at = os.clock() + 1 }
			SpearHandling:FireServer("Holster")
		elseif currentRec2.state == "draw" then
			flag2 = true
		end
	else
		callback()
	end
end)
SpearHandlingBridge._set("RegisterExtension", function(key: string, extension)
	SpearHandlingConfig.Extensions[key] = extension
end)
SpearHandlingBridge._set("ActivityStart", function(_: string)
	endTime = os.clock() + 3
	flag = false
	flag2 = false
	speedRemove()
	setFov(0)
	local currentRec2 = currentRec
	if currentRec2 and currentRec2.state ~= "stowed" then startSnapOut(currentRec2) end
	SpearHandling:FireServer("Suspend")
end)

local function flushAfterSecure()
	if #list5 == 0 then return end
	local list = list5
	list5 = {}
	for _, callback in ipairs(list) do
		task.spawn(callback)
	end
end

local function applyClip(state, data, elapsed: number, alpha: number, alpha2: number, alpha3: number, alpha4: number)
	local last = state.last or {}
	state.last = last
	local xfrom = state.xfrom
	local alpha5 = if xfrom then ramp(os.clock() - state.xT0, 0, 0.2) else 1
	if xfrom and alpha5 >= 1 then
		state.xfrom = nil
		xfrom = nil
	end
	local function put(key: string, alpha: number)
		local motor = state.motors[key]
		if not motor then return end
		local result = jointAt(data, key, elapsed)
		if xfrom and xfrom[key] then result = xfrom[key]:Lerp(result, alpha5) end
		last[key] = result
		if alpha > 0.001 then motor.Transform = motor.Transform:Lerp(result, alpha) end
	end
	put("UpperTorso", alpha)
	put("Head", alpha2)
	for _, item in ipairs(list) do
		put(item, alpha3)
	end
	for _, item in ipairs(list2) do
		put(item, alpha4)
	end
end

local function gripTransform(object, data, elapsed: number): CFrame
	local degrees = chanAt(data, data.tw, elapsed)
	local sum = chanAt(data, data.kBal, elapsed) * object.spinSlide
		+ chanAt(data, data.kHold, elapsed) * object.holdSlide
	return CFrame.Angles(math.rad(degrees), 0, 0) * CFrame.new(0, 0, -sum)
end

local function gripDual(p, data, p2: number, flag: boolean): CFrame
	local degrees = chanAt(data, if flag then data.twL else data.twR, p2)
	local result = chanAt(data, if flag then data.kL else data.kR, p2)
	local result2 = chanAt(data, if flag then data.bL else data.bR, p2)
	local v = if flag then p.holdL or 0 else p.holdSlide
	return CFrame.Angles(math.rad(degrees), 0, 0) * CFrame.new(0, 0, -(result * v + result2))
end

local v2 = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
local function effectsFolder()
	return Workspace:FindFirstChild("Effects") or Workspace
end
local function groundBelow(p, position: Vector3): RaycastResult?
	raycastParams.FilterDescendantsInstances = { p.char, effectsFolder() }
	return Workspace:Raycast(position + Vector3.new(0, 3, 0), Vector3.new(0, -9, 0), raycastParams)
end
fn = function(p)
	local drag = p.drag
	if not drag then return end
	p.drag = nil
	for _, v in ipairs(drag.emit) do
		v.Enabled = false
	end
	drag.trail.Enabled = false
	task.delay(0.8, function() drag.part:Destroy() end)
end
local function heavyDragOn(state)
	if state.drag then return state.drag end
	local godslayerDrag = Instance.new("Part")
	godslayerDrag.Name = "GodslayerDrag"
	godslayerDrag.Anchored = true
	godslayerDrag.CanCollide = false
	godslayerDrag.CanQuery = false
	godslayerDrag.CanTouch = false
	godslayerDrag.CastShadow = false
	godslayerDrag.Transparency = 1
	godslayerDrag.Size = Vector3.new(0.2, 0.2, 0.2)
	godslayerDrag.Parent = effectsFolder()
	local attachment = Instance.new("Attachment")
	attachment.Parent = godslayerDrag
	local function em(items)
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		particleEmitter.LightInfluence = 0
		particleEmitter.Rate = 0
		particleEmitter.Rotation = NumberRange.new(0, 360)
		for k, item in pairs(items) do
			particleEmitter[k] = item
		end
		particleEmitter.Parent = attachment
		return particleEmitter
	end
	local sparks = em({
		Color = ColorSequence.new(Color3.fromRGB(255, 246, 210), Color3.fromRGB(255, 170, 30)), LightEmission = 1,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.16), NumberSequenceKeypoint.new(1, 0) }), Transparency = NumberSequence.new(0.05, 1),
		Lifetime = NumberRange.new(0.18, 0.38), Speed = NumberRange.new(4, 9), SpreadAngle = Vector2.new(35, 35),
		EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -30, 0), Drag = 2,
	})
	local frags = em({
		Color = ColorSequence.new(Color3.fromRGB(255, 236, 160), Color3.fromRGB(255, 200, 70)), LightEmission = 0.8,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(0.5, 0.18),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }),
		Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(0.6, 1.6), SpreadAngle = Vector2.new(60, 60),
		EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, 2.5, 0), Drag = 1.5,
	})
	local dust = em({
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(205, 192, 168)), LightEmission = 0,
		LightInfluence = 1,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1.3) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 1) }),
		Lifetime = NumberRange.new(0.5, 0.8), Speed = NumberRange.new(0.5, 1.5), SpreadAngle = Vector2.new(70, 70), EmissionDirection = Enum.NormalId.Top,
		Drag = 2,
	})
	local attachment2 = Instance.new("Attachment")
	attachment2.Position = Vector3.new(-0.25, 0.05, 0)
	attachment2.Parent = godslayerDrag
	local attachment3 = Instance.new("Attachment")
	attachment3.Position = Vector3.new(0.25, 0.05, 0)
	attachment3.Parent = godslayerDrag
	local trail = Instance.new("Trail")
	trail.Attachment0 = attachment2
	trail.Attachment1 = attachment3
	trail.Color = ColorSequence.new(Color3.fromRGB(255, 240, 190), Color3.fromRGB(255, 170, 40))
	trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1) })
	trail.LightEmission, trail.LightInfluence = 0.7, 0
	trail.Lifetime = 0.3
	trail.MinLength = 0.05
	trail.FaceCamera = false
	trail.Enabled = false
	trail.Parent = godslayerDrag
	state.drag = {
		part = godslayerDrag,
		emit = { sparks, frags, dust },
		sparks = sparks,
		frags = frags,
		dust = dust,
		trail = trail,
	}
	return state.drag
end

local function heavyFollow(state, gripObj, p: number, _: number)
	local part1 = gripObj.Part1
	local tip = state.tip or 6.7
	local position = (part1.CFrame * CFrame.new(0, 0, -(tip - 2.2))).Position
	local distance = math.max(4, (position - state.hand.Position).Magnitude)
	local result = groundBelow(state, position)

	local flag = (state.air or 0) > 0.4
	local clamped = 0
	local flag4 = false
	if result and not flag then
		local y = position.Y - result.Position.Y - SpearHandlingConfig.HeavyHeadDrop

		local v = part1.CFrame.UpVector.Y
		if math.abs(v) < 0.3 then v = if v < 0 then -0.3 else 0.3 end
		clamped = math.clamp((state.hpitch or 0) - y / (distance * v), math.rad(-16), math.rad(16))
		flag4 = y < 0.7
	end
	state.hpitch = (state.hpitch or 0) + (clamped - (state.hpitch or 0)) * (1 - math.exp(-p * 20))

	local hrp = state.hrp
	local assemblyLinearVelocity = hrp.AssemblyLinearVelocity
	local vector3 = Vector3.new(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z)
	local magnitude = vector3.Magnitude
	local flag5 = (hrp.Position - camPos()).Magnitude < SpearHandlingConfig.HeavyDragRange
	if flag4 and flag5 and result and magnitude > 2.5 then
		local drag = heavyDragOn(state)
		drag.part.CFrame = CFrame.lookAt(
			result.Position + result.Normal * 0.06,
			result.Position + result.Normal * 0.06 + hrp.CFrame.LookVector
		)
		local product = math.clamp(magnitude / 20, 0.3, 1) * (v2 and 0.5 or 1)
		drag.sparks.Rate = product * 26
		drag.frags.Rate = product * 6
		drag.dust.Rate = if result.Material == Enum.Material.Grass or result.Material == Enum.Material.Ground or result.Material == Enum.Material.Sand or result.Material == Enum.Material.Snow or result.Material == Enum.Material.LeafyGrass
			then product * 4
			else product * 1.2
		for _, v in ipairs(drag.emit) do
			v.Enabled = true
		end
		drag.trail.Enabled = true
	elseif state.drag then
		fn(state)
	end
	return state.hpitch
end

local function heavyImpactFx(data, p)
	if not p or not p.Part1 then return end
	local part1 = p.Part1
	local wyrm = data.cls and data.cls.wyrm == true
	local position = (
		part1.CFrame
		* CFrame.new(0, 0, if wyrm then data.butt or 4.9 else -((data.tip or 6.7) - 2.2))
	).Position
	if wyrm and data.isLocal then playCue(data, SpearHandlingConfig.Sounds.WyrmWake) end
	local result = groundBelow(data, position)
	local v = if result then result.Position else position - Vector3.new(0, SpearHandlingConfig.HeavyHeadDrop, 0)
	local normal = if result then result.Normal else Vector3.yAxis
	local v3 = if v2 then 0.55 else 1
	local godslayerImpact = Instance.new("Part")
	godslayerImpact.Name = "GodslayerImpact"
	godslayerImpact.Anchored = true
	godslayerImpact.CanCollide = false
	godslayerImpact.CanQuery = false
	godslayerImpact.CanTouch = false
	godslayerImpact.CastShadow = false
	godslayerImpact.Transparency = 1
	godslayerImpact.Size = Vector3.new(0.2, 0.2, 0.2)
	godslayerImpact.CFrame = CFrame.new(v + normal * 0.1)
	godslayerImpact.Parent = effectsFolder()
	local function em(items)
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		particleEmitter.LightInfluence = 0
		particleEmitter.Rate = 0
		particleEmitter.Rotation = NumberRange.new(0, 360)
		for k, item in pairs(items) do
			particleEmitter[k] = item
		end
		particleEmitter.Parent = godslayerImpact
		return particleEmitter
	end
	em({
		Color = if wyrm
			then ColorSequence.new(Color3.fromRGB(255, 190, 120), Color3.fromRGB(255, 40, 10))
			else ColorSequence.new(Color3.fromRGB(255, 250, 225), Color3.fromRGB(255, 176, 30)),
		LightEmission = 1,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0) }), Transparency = NumberSequence.new(0, 1),
		Lifetime = NumberRange.new(0.3, 0.55), Speed = NumberRange.new(10, 22), SpreadAngle = Vector2.new(70, 70), EmissionDirection = Enum.NormalId.Top,
		Acceleration = Vector3.new(0, -34, 0),
		Drag = 3,
	}):Emit(math.floor(v3 * 26))
	em({
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(if wyrm then Color3.fromRGB(52, 26, 28) else Color3.fromRGB(214, 200, 172)),
		LightEmission = 0, LightInfluence = 1,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 2.8) }), Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(0.5, 0.85), Speed = NumberRange.new(6, 11), SpreadAngle = Vector2.new(8, 180), EmissionDirection = Enum.NormalId.Top,
		Drag = 6,
	}):Emit(math.floor(v3 * 12))
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = if wyrm then Color3.fromRGB(255, 90, 40) else Color3.fromRGB(255, 226, 140)
	part.Transparency = 0.25
	part.Size = Vector3.new(0.6, 0.6, 0.6)
	part.CFrame = CFrame.new(v + normal * 0.4)
	part.Parent = effectsFolder()
	TweenService:Create(part, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(3.6, 3.6, 3.6),
		Transparency = 1,
	}):Play()
	local part2 = Instance.new("Part")
	part2.Shape = Enum.PartType.Cylinder
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.CastShadow = false
	part2.Material = Enum.Material.Neon
	part2.Color = if wyrm then Color3.fromRGB(255, 40, 14) else Color3.fromRGB(255, 200, 70)
	part2.Transparency = 0.35
	part2.Size = Vector3.new(0.05, 1, 1)
	part2.CFrame = CFrame.lookAt(v + normal * 0.06, v + normal * 0.06 + normal) * CFrame.Angles(0, math.rad(90), 0)
	part2.Parent = effectsFolder()
	TweenService:Create(part2, TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.05, 9, 9),
		Transparency = 1,
	}):Play()
	local pointLight = Instance.new("PointLight")
	pointLight.Color = if wyrm then Color3.fromRGB(255, 70, 30) else Color3.fromRGB(255, 214, 120)
	pointLight.Range = 12
	pointLight.Brightness = 3
	pointLight.Shadows = false
	pointLight.Parent = godslayerImpact
	TweenService:Create(pointLight, TweenInfo.new(0.35), { Brightness = 0 }):Play()
	task.delay(1.2, function()
		godslayerImpact:Destroy()
		part:Destroy()
		part2:Destroy()
	end)
end

local function smooth01(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - value * 2)
end

local byState2 = {
	[Enum.HumanoidStateType.Jumping] = true, [Enum.HumanoidStateType.Freefall] = true, [Enum.HumanoidStateType.Climbing] = true,
	[Enum.HumanoidStateType.Swimming] = true, [Enum.HumanoidStateType.Seated] = true, [Enum.HumanoidStateType.FallingDown] = true,
	[Enum.HumanoidStateType.Ragdoll] = true, [Enum.HumanoidStateType.Landed] = false,
}
local function locoPose(state, p: number)
	local assemblyLinearVelocity = state.hrp.AssemblyLinearVelocity
	local magnitude = Vector3.new(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z).Magnitude
	local remaining = 1 - math.exp(-p * 10)
	state.hvS = (state.hvS or 0) + (magnitude - (state.hvS or 0)) * remaining
	local hvS = state.hvS
	local smooth01_2 = smooth01((hvS - 0.6) / 3.4)
	local smooth01_3 = smooth01(
		(hvS - SpearHandlingConfig.RunFrom) / (SpearHandlingConfig.RunFull - SpearHandlingConfig.RunFrom)
	)
	state.mW = (state.mW or 0) + (smooth01_2 - (state.mW or 0)) * (1 - math.exp(-p * 9))
	state.kR = (state.kR or 0) + (smooth01_3 - (state.kR or 0)) * (1 - math.exp(-p * 6))
	local cls = state.cls or v
	local idle, walk, run = cls.IDLE, cls.WALK, cls.RUN
	local product = 1 / walk.length * math.clamp(hvS / SpearHandlingConfig.WalkRefSpeed, 0.75, 1.5)
	local product2 = 1 / run.length * math.clamp(hvS / SpearHandlingConfig.RunRefSpeed, 0.85, 1.45)
	local sum = product + (product2 - product) * state.kR
	if state.mW > 0.01 then
		state.phase = ((state.phase or 0) + p * sum) % 1
	else
		state.phase = 0
	end
	state.idleT = (state.idleT or 0) + p
	local humState = state.hum and state.hum:GetState()
	local v3 = if humState and byState2[humState] then 1 else 0
	state.air = (state.air or 0) + (v3 - (state.air or 0)) * (1 - math.exp(-p * (v3 > (state.air or 0) and 14 or 9)))
	local pose = state.pose or {}
	state.pose = pose
	local phase = state.phase
	for _, key in ipairs(keys) do
		local result = jointAt(idle, key, state.idleT)
		if state.mW > 0.001 then
			local result2 = jointAt(walk, key, phase * walk.length)
			if state.kR > 0.001 then
				result2 = result2:Lerp(jointAt(run, key, phase * run.length), state.kR)
			end
			result = result:Lerp(result2, state.mW)
		end
		pose[key] = result
	end
	return pose
end

local function idleLife(state, now: number, p: number)
	local glance = state.glance
	if not glance then
		state.rng = state.rng or Random.new(state.player.UserId % 100_000 + 7)
		glance = {
			at = now + 2 + state.rng:NextNumber() * 1.5,
			dir = if state.rng:NextNumber() < 0.5 then -1 else 1,
			amp = 0,
		}
		state.glance = glance
	end
	local product = (1 - (state.mW or 0)) * (1 - (state.air or 0)) * p
	local v, v3 = 0, 0
	if glance.at <= now then
		local elapsed = now - glance.at
		local dur = glance.dur or 2.1
		if elapsed >= dur then
			glance.dir = -glance.dir
			glance.at = now + 1.7 + state.rng:NextNumber() * 0.9
			glance.dur = 1.9 + state.rng:NextNumber() * 0.5
			glance.amp = 24 + state.rng:NextNumber() * 10
		else
			local product2 = smooth01(elapsed / 0.5) * (1 - smooth01((elapsed - (dur - 0.7)) / 0.7))
			v = math.rad((glance.amp > 0 and glance.amp or 28) * glance.dir) * product2
			v3 = product2 * math.rad(-1.5)
		end
	end
	local head = state.motors.Head
	if head then head.Transform *= CFrame.Angles(-v3 * product, v * product, 0) end
	local upperTorso = state.motors.UpperTorso
	local sin = math.sin(now * (2 * math.pi) / 7.3 + state.player.UserId % 13)
	if upperTorso then
		upperTorso.Transform *= CFrame.Angles(0, v * 0.26 * product, sin * -0.012217304763960306 * product)
	end
	local lowerTorso = state.motors.LowerTorso
	if lowerTorso then
		lowerTorso.Transform *= CFrame.Angles(0, 0, sin * 0.019198621771937627 * product)
	end
end

local function applyLoco(data, p: number, p2: number, alpha: number)
	if p2 <= 0.001 and alpha <= 0.001 then return end
	local pose = locoPose(data, p)
	local alpha2 = p2 * (1 - data.air)
	local dual = data.cls and data.cls.dual
	for _, key in ipairs(if dual then list4 else list3) do
		local motor = data.motors[key]
		local entry = pose[key]
		if motor and entry and alpha2 > 0.001 then
			motor.Transform = motor.Transform:Lerp(entry, alpha2)
		end
	end

	for _, list6 in ipairs(if dual then { list, list2 } else { list }) do
		for _, item in ipairs(list6) do
			local motor = data.motors[item]
			local entry = pose[item]
			if motor and entry and alpha > 0.001 then
				motor.Transform = motor.Transform:Lerp(entry, alpha)
			end
		end
	end
	if alpha2 > 0.001 then idleLife(data, os.clock(), p2) end
end

local function keepFinal(state)
	local last = state.last or {}
	state.last = last
	for _, key in ipairs(keys) do
		local motor = state.motors[key]
		if motor then last[key] = motor.Transform end
	end
end

local function holdProcedural(state, p: number, p2: number)
	local now = os.clock()
	local assemblyLinearVelocity = state.hrp.AssemblyLinearVelocity
	local magnitude = Vector3.new(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z).Magnitude
	local scaledMagnitude = math.clamp(magnitude / 16, 0, 1)
	local clampedEulerAnglesXYZ = 0
	if state.hip and scaledMagnitude > 0.05 then
		local eulerAnglesXYZ = state.hip.Transform:ToEulerAnglesXYZ()
		clampedEulerAnglesXYZ = math.clamp(eulerAnglesXYZ, -0.9, 0.9)
	end
	local product = math.sin(now * (2 * math.pi) / 3.4) * (1 - scaledMagnitude)
	local upperTorso = state.motors.UpperTorso
	if upperTorso then
		upperTorso.Transform *= CFrame.Angles(
			product * 0.013962634015954637 * p2,
			-clampedEulerAnglesXYZ * 0.07 * scaledMagnitude * p2,
			0
		)
	end
	local rightUpperArm = state.motors.RightUpperArm
	if rightUpperArm then
		rightUpperArm.Transform *= CFrame.Angles(
			(product * 0.020943951023931952 + clampedEulerAnglesXYZ * 0.06 * scaledMagnitude) * p2,
			0,
			0
		)
	end

	local ratio = (magnitude - state.prevHv) / math.max(p, 1 / 240)
	state.prevHv = magnitude
	local humState = state.hum and state.hum:GetState()
	local isFreefall = humState == Enum.HumanoidStateType.Freefall or humState == Enum.HumanoidStateType.Jumping
	local sum = math.clamp((magnitude - 14) / 12, 0, 1) * math.rad(6)
		+ (isFreefall and math.rad(4) or 0)
		+ state.leanCfg
	local clamped = math.clamp(-ratio * 0.0035, -0.08, 0.08)
	local remaining = 1 - math.exp(-p * 7)
	state.lean += (sum - state.lean) * remaining
	state.follow += (clamped - state.follow) * (1 - math.exp(-p * 10))
	return state.lean + state.follow
end

local function step(object, p: number)
	if object.state == "stowed" then return end
	if
		(object.nMotors == nil or object.nMotors < 6 or not object.hrp or not object.hrp.Parent)
		and not parts(object)
	then
		return
	end
	spearDims(object)
	local now = os.clock()
	local elapsed = now - object.t0
	local flag = not object.isLocal and (object.hrp.Position - camPos()).Magnitude > SpearHandlingConfig.AnimRange
	local gripObj = gripOf(object)
	if gripObj ~= object.gripObj then
		object.gripObj = gripObj
		object.glide = nil
		trailOff(object, true)
	end
	stepGlide(object)
	local state = object.state
	local cls = object.cls or v
	local dual = cls.dual
	local gripL = gripLOf(object)
	if state == "draw" then
		local draw = cls.DRAW
		if elapsed >= draw.length then
			setState(object, "held")
			object.armW = 1
			return step(object, p)
		end
		if not object.fired.Equip then
			object.fired.Equip = true
			playCue(object, SpearHandlingConfig.Sounds.Equip)
		end
		if elapsed >= cls.SPIN and not object.fired.Flourish then
			object.fired.Flourish = true
			playCue(object, SpearHandlingConfig.Sounds.Flourish)
			if not flag then trailOn(object) end
		end

		if
			dual
			and SpearHandlingConfig.Sounds.FlourishL
			and elapsed >= cls.SPIN + SpearHandlingConfig.Sounds.FlourishL.after
			and not object.fired.FlourishL
		then
			object.fired.FlourishL = true
			playCue(object, SpearHandlingConfig.Sounds.FlourishL)
		end
		if elapsed >= cls.CATCH and not object.fired.catch then
			object.fired.catch = true
			trailOff(object, false)
		end

		if cls.heavy and cls.IMPACT then
			if elapsed >= cls.IMPACT + (SpearHandlingConfig.Sounds.Impact.at or 0) and not object.fired.Impact then
				object.fired.Impact = true
				playCue(object, SpearHandlingConfig.Sounds.Impact)
			end
			if elapsed >= cls.IMPACT and not object.fired.ImpactFx then
				object.fired.ImpactFx = true
				if
					not flag
					and (
						object.isLocal
						or (object.hrp.Position - camPos()).Magnitude < SpearHandlingConfig.HeavyDragRange
					)
				then
					heavyImpactFx(object, gripObj)
				end
			end
		end

		local alpha = ramp(elapsed, 0, 0.12) * (1 - ramp(elapsed, 1.1, 1.3))

		if not flag then
			local alpha2 = ramp(elapsed, 0, 0.35)
			applyLoco(object, p, alpha2, alpha2)
			local alpha3 = ramp(elapsed, 0, 0.1) * (1 - ramp(elapsed, 1.15, 1.3))
			local alpha4
			if dual or cls.heavy then
				alpha4 = alpha3
			else
				alpha4 = ramp(elapsed, 0, 0.15) * 0.35 * (1 - ramp(elapsed, 1, 1.3))
			end
			applyClip(object, draw, elapsed, alpha, alpha * 0.75, alpha3, alpha4)
			keepFinal(object)
		end
		if elapsed < cls.GRAB then
			if not object.glide then ensureBack(object) end
		else
			local transform
			if dual or cls.heavy then
				transform = gripDual(object, draw, elapsed, false)
			else
				transform = gripTransform(object, draw, elapsed)
			end
			if not object.fired.grab then
				object.fired.grab = true
				transfer(object, true, 0.1, transform)
				if gripL then
					transfer(object, true, 0.1, gripDual(object, draw, elapsed, true), true)
				end
			elseif gripObj and gripObj.Part0 ~= object.hand or gripL and gripL.Part0 ~= object.handL then
				ensureHand(object)
			end
			if gripObj then gripObj.Transform = transform end
			if gripL then gripL.Transform = gripDual(object, draw, elapsed, true) end
		end
		if object.isLocal then
			local v3 = 0

			if
				not reduced()
				and not currentActivity
				and os.clock() > endTime2
				and Workspace.CurrentCamera
				and Workspace.CurrentCamera.CameraType == Enum.CameraType.Custom
			then
				local product = SpearHandlingConfig.FovDraw
					* math.sin(math.pi * math.clamp((elapsed - 0.16) / 0.84, 0, 1))
				v3 = product
					+ SpearHandlingConfig.FovCatch
						* math.sin(math.pi * math.clamp((elapsed - (cls.CATCH - 0.02)) / 0.28, 0, 1))
			end
			setFov(v3)
		end
	elseif state == "held" or state == "snapIn" then
		local result = 1
		if state == "snapIn" then
			result = ramp(elapsed, 0, 0.3)
			if elapsed >= 0.3 then setState(object, "held") end
		end
		if object.isLocal then
			setFov(0)
		end

		if flag then
			if gripObj and gripObj.Part0 ~= object.hand or gripL and gripL.Part0 ~= object.handL then
				ensureHand(object)
			end

			if gripObj then gripObj.Transform = CFrame.new(0, 0, -object.holdSlide) end
			if gripL then gripL.Transform = CFrame.new(0, 0, -(object.holdL or 0)) end
		else
			applyLoco(object, p, result, result)
			keepFinal(object)
			if gripObj and gripObj.Part0 ~= object.hand or gripL and gripL.Part0 ~= object.handL then
				ensureHand(object)
			end
			local product = (object.mW or 0) * (1 - (object.air or 0)) * result
			local v3 = 0
			if product > 0.001 then
				local degrees = 1.2 + 1 * (object.kR or 0)
				v3 = math.rad(degrees) * product * math.cos(4 * math.pi * ((object.phase or 0) - 0.04))
			end
			if gripObj then
				local v4
				if cls.heavy and not cls.wyrm and gripObj.Part0 == object.hand then
					v4 = heavyFollow(object, gripObj, p, product)
				else
					v4 = 0
				end
				gripObj.Transform = CFrame.Angles(v3 + v4, 0, 0) * CFrame.new(0, 0, -object.holdSlide)
			end
			if gripL then
				local rx = 0
				if product > 0.001 then
					rx = math.rad(1.6 + 1.2 * (object.kR or 0))
						* product
						* math.cos(4 * math.pi * ((object.phase or 0) - 0.1))
				end
				gripL.Transform = CFrame.Angles(rx, 0, 0) * CFrame.new(0, 0, -(object.holdL or 0))
			end
		end
	elseif state == "holster" then
		local holster = cls.HOLSTER
		local secure = cls.SECURE
		if elapsed >= holster.length then
			setState(object, "stowed")
			object.last, object.xfrom = nil, nil
			if object.isLocal then flushAfterSecure() end
			return
		end
		local duration = SpearHandlingConfig.Sounds.Holster.at - (dual and 0.13 or cls.heavy and -0.1 or 0)
		if elapsed >= duration and not object.fired.Holster then
			object.fired.Holster = true
			playCue(object, SpearHandlingConfig.Sounds.Holster)
		end
		local length = holster.length
		local product = ramp(elapsed, 0, 0.15) * (1 - ramp(elapsed, length - 0.25, length))

		local remaining = 1
		if elapsed >= secure and object.char:GetAttribute("CarriedPetId") ~= nil then
			object.petAt = object.petAt or now
			remaining = 1 - ramp(now - object.petAt, 0, 0.15)
		else
			object.petAt = nil
		end
		if not flag then
			local remaining2 = 1 - ramp(elapsed, length - 0.3, length)
			applyLoco(object, p, remaining2, remaining2 * remaining)
			local alpha = ramp(elapsed, 0, 0.15) * (1 - ramp(elapsed, length - 0.22, length)) * remaining
			local alpha2
			if dual or cls.heavy then
				alpha2 = alpha
			else
				alpha2 = ramp(elapsed, 0, 0.15) * 0.35 * (1 - ramp(elapsed, 0.9, 1.2)) * remaining
			end
			applyClip(object, holster, elapsed, product * remaining, product * 0.75 * remaining, alpha, alpha2)
			keepFinal(object)
		end
		if elapsed < secure then
			if gripObj and gripObj.Part0 ~= object.hand or gripL and gripL.Part0 ~= object.handL then
				ensureHand(object)
			end

			if gripObj then
				local transform
				if dual or cls.heavy then
					transform = gripDual(object, holster, elapsed, false)
				else
					transform = gripTransform(object, holster, elapsed)
				end
				if object.xfrom and object.xGrip then
					transform = object.xGrip:Lerp(transform, ramp(now - object.xT0, 0, 0.2))
				end
				gripObj.Transform = transform
			end
			if gripL then
				local transform = gripDual(object, holster, elapsed, true)
				if object.xfrom and object.xGripL then
					transform = object.xGripL:Lerp(transform, ramp(now - object.xT0, 0, 0.2))
				end
				gripL.Transform = transform
			end
		elseif not object.fired.secure then
			object.fired.secure = true
			transfer(object, false, 0.08, CFrame.new())
			if gripObj then gripObj.Transform = CFrame.new() end
			if gripL then
				transfer(object, false, 0.08, CFrame.new(), true)
				gripL.Transform = CFrame.new()
			end
			if object.isLocal then flushAfterSecure() end
		elseif not object.glide and not object.glideL then
			ensureBack(object)
		end
	elseif state == "snapOut" or state == "abort" then
		local alpha = 1 - ramp(elapsed, 0, 0.18)
		if not flag and object.last then
			for k, v3 in pairs(object.last) do
				local motor = object.motors[k]
				if motor and alpha > 0.001 then
					motor.Transform = motor.Transform:Lerp(v3, alpha)
				end
			end
		end
		if object.isLocal then
			setFov(0)
		end

		if elapsed >= 0.18 then
			if
				gripObj
				and object.char:GetAttribute("SpearInHand") ~= true
				and not object.glide
				and gripObj.Part0 == object.hand
			then
				ensureBack(object)
			end
			setState(object, "stowed")
			object.last, object.xfrom = nil, nil
			if object.isLocal then flushAfterSecure() end
		end
	end
end

local v3
local function lineIdTable()
	if v3 then return v3 end
	local function id(p)
		return SpearAnimations.IdOf(p)
	end
	v3 = {
		ready = { [id("SpearReady") or "-"] = true, [id("SpearChargeTension") or "-"] = true },
		train = {},
		prep = id("SpearDrawFlourish"),
	}

	local key = id("SpearTrainV2")
	local key2 = id("SpearTrain")
	local key3 = id("SpearTrainCombo")
	if key then v3.train[key] = 0.3 end
	if key2 then v3.train[key2] = TrainingConfig.ReleaseTime or 0.3 end
	if key3 then v3.train[key3] = 0.1 end
	return v3
end

local function ovJoint(state, p, key: string, p2: number)
	return jointAt(if p.J[key] then p else state.cls.IDLE, key, p2)
end

local function onFloor(data, joint, cframe: CFrame)
	if not data.hrp or not data.hum or not data.hand then return cframe end
	local cframe2 = data.hand.CFrame * joint.C0
	local product = cframe2 * cframe
	local lookVector = product.LookVector
	local sum = (product.Position - cframe2.Position):Dot(lookVector) + (data.tip or 3)
	local ratio = (data.hrp.Position.Y - data.hrp.Size.Y / 2 - data.hum.HipHeight + 0.2 - cframe2.Position.Y)
		/ math.max(1, sum)
	local vector3 = Vector3.new(lookVector.X, 0, lookVector.Z)
	if ratio <= lookVector.Y or vector3.Magnitude < 0.05 or math.abs(ratio) > 0.95 then
		return cframe
	end
	local sum2 = vector3.Unit * math.sqrt(1 - ratio * ratio) + Vector3.yAxis * ratio
	local cross = lookVector:Cross(sum2)
	if cross.Magnitude < 0.0001 then return cframe end
	local cframe3 = CFrame.fromAxisAngle(cross.Unit, math.acos(math.clamp(lookVector:Dot(sum2), -1, 1)))
	return cframe2:Inverse() * (CFrame.new(cframe2.Position) * cframe3 * CFrame.new(-cframe2.Position) * product)
end
local function wyrmLife(rec)
	local equippedSpear = rec.char:FindFirstChild("EquippedSpear")
	if not equippedSpear then return end
	local grip = gripOf(rec)
	local wyrmAwake = grip ~= nil and grip.Part0 == rec.hand and rec.state ~= "holster"
	if wyrmAwake then
		local v = rec.cls.IMPACT - 0.02
		if
			rec.state == "draw" and not rec.fired.ImpactFx and os.clock() - rec.t0 < v
			or rec.ovPrep and rec.ovNow == rec.cls.DRAW and v > (rec.ovT or 0)
		then
			wyrmAwake = false
		end
	end

	if equippedSpear:GetAttribute("WyrmAwake") ~= wyrmAwake then
		equippedSpear:SetAttribute("WyrmAwake", wyrmAwake)
	end
end
local function overlayStep(state, p: number)
	local clsLine = state.cls.LINE or line

	if state.char:GetAttribute("TrainSpecial") == true then
		state.ovW = 0
		return
	end
	local now = Workspace:GetServerTimeNow()
	local cls = state.cls
	local heavy = cls.heavy == true
	local v
	local ovT = 0
	local ovPrep = false
	local heavyThrowAt = state.char:GetAttribute("HeavyThrowAt")
	if
		heavy
		and type(heavyThrowAt) == "number"
		and now - heavyThrowAt >= 0
		and now - heavyThrowAt < clsLine.THROW.length
	then
		v = clsLine.THROW
		ovT = now - heavyThrowAt
	else
		local animator = state.hum and state.hum:FindFirstChildOfClass("Animator")
		if animator then
			local lineIdTable2 = lineIdTable()
			local isTraining = state.player:GetAttribute("IsTraining") == true
			for _, playingAnimationTrack in ipairs(animator:GetPlayingAnimationTracks()) do
				local animationId = playingAnimationTrack.Animation and playingAnimationTrack.Animation.AnimationId
				local v4 = animationId and lineIdTable2.train[animationId]
				if animationId and animationId == lineIdTable2.prep and playingAnimationTrack.WeightTarget > 0.05 then
					ovPrep = true
					v = cls.DRAW
					ovT = math.max(0, playingAnimationTrack.TimePosition - (0.22 - cls.GRAB))
					if not (heavy and ovT >= 1.04) then
						break
					end
					state.readyT = (state.readyT or 0) + p
					v = clsLine.READY
					ovT = state.readyT
					break
				elseif heavy then
					if v4 and playingAnimationTrack.WeightCurrent > 0.05 then
						local max = math.max(playingAnimationTrack.Length, v4 + 0.05)
						local timePosition = playingAnimationTrack.TimePosition
						v = clsLine.TRAIN
						if timePosition < v4 then
							ovT = timePosition / v4 * 0.3
						else
							ovT = 0.3 + (timePosition - v4) / (max - v4) * (clsLine.TRAIN.length - 0.3)
						end

						break
					elseif
						animationId
						and lineIdTable2.ready[animationId]
						and (playingAnimationTrack.WeightCurrent > 0.05 or playingAnimationTrack.WeightTarget > 0.05)
					then
						if isTraining then
							v = clsLine.TRAIN
							ovT = 0
						else
							state.readyT = (state.readyT or 0) + p
							v = clsLine.READY
							ovT = state.readyT
						end
					end
				end
			end
		end
	end
	state.ovPrep = ovPrep
	if ovPrep and heavy then
		if v == cls.DRAW and ovT < 0.12 then state.prepHit = false end
		if v == cls.DRAW and ovT >= cls.IMPACT - 0.03 and state.prepHit == false then
			state.prepHit = true
			playCue(state, SpearHandlingConfig.Sounds.Impact)
			if
				state.isLocal
				or state.hrp and (state.hrp.Position - camPos()).Magnitude < SpearHandlingConfig.HeavyDragRange
			then
				heavyImpactFx(state, gripOf(state))
			end
		end
	end
	if v ~= state.ovNow then
		if v and state.ovNow == cls.DRAW then
			state.ovFrom, state.ovFromT, state.ovMix = state.ovClip, state.ovT, 0
		else
			state.ovFrom = nil
		end
		state.ovNow = v
	end

	local v4 = if v then 1 else 0
	state.ovW = (state.ovW or 0)
		+ (v4 - (state.ovW or 0)) * (1 - math.exp(-p * (ovPrep and 22 or cls.dual and 11 or 9)))
	if v then
		state.ovClip = v
		state.ovT = ovT
	end
	local ovW = state.ovW
	if ovW < 0.01 or not state.ovClip then return end
	local ovClip, ovT2 = state.ovClip, state.ovT
	local ovFrom = state.ovFrom
	local alpha = 1
	if ovFrom then
		state.ovMix += p / 0.4
		if state.ovMix >= 1 then
			ovFrom = nil
			state.ovFrom = nil
		else
			alpha = ramp(state.ovMix, 0, 1)
		end
	end
	for _, key in ipairs(keys) do
		local motor = state.motors[key]
		if motor then
			local result = ovJoint(state, ovClip, key, ovT2)
			if ovFrom then
				result = ovJoint(state, ovFrom, key, state.ovFromT):Lerp(result, alpha)
			end
			motor.Transform = motor.Transform:Lerp(result, ovW)
		end
	end
	local function held(flag: boolean)
		local gripDual2 = gripDual(state, ovClip, ovT2, flag)
		return if ovFrom then gripDual(state, ovFrom, state.ovFromT, flag):Lerp(gripDual2, alpha) else gripDual2
	end
	local joint = gripOf(state)
	if joint and joint.Part0 == state.hand and (ovClip ~= clsLine.THROW or not (ovT2 > 1.4)) then
		local result = held(false)
		if heavy and (ovPrep or ovFrom) then result = onFloor(state, joint, result) end
		joint.Transform = joint.Transform:Lerp(result, ovW)
	end
	local gripL = gripLOf(state)
	if gripL and gripL.Part0 == state.handL then
		gripL.Transform = gripL.Transform:Lerp(held(true), ovW)
	end
end
SpearHandlingBridge._set("NextGrip", function(key, flag: boolean)
	local rec = recsByChar[key]
	if not (rec and rec.cls and rec.ovPrep and rec.ovT) then return nil end
	return gripDual(rec, rec.cls.DRAW, rec.ovT, flag)
end)

local lastActivity = false
RunService.Stepped:Connect(function(_, dt)
	local activity2 = activity()
	if activity2 ~= lastActivity then
		lastActivity = activity2
		currentActivity = activity2
		local currentRec2 = currentRec
		if activity2 then
			flag2 = false
			speedRemove()
			setFov(0)
			if currentRec2 and currentRec2.state ~= "stowed" then startSnapOut(currentRec2) end
		else
			local tutorialStep = tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0
			if tutorialStep ~= 2 and tutorialStep ~= 3 and LocalPlayer:GetAttribute("CarryFreshCatch") ~= true then
				SpearHandling:FireServer("Resume")
			end
			if
				currentRec2
				and currentRec2.char:GetAttribute("SpearDrawn") == true
				and currentRec2.state == "stowed"
			then
				startSnapIn(currentRec2)
			end
		end
		if currentRec2 then
			publish(currentRec2)
		end
	end

	for _, rec in pairs(recsByChar) do
		local success, result = pcall(step, rec, dt)
		if not success then
			warn("[SpearHandling]", result)
			setState(rec, "stowed")
		end
		if rec.cls and rec.cls.wyrm then wyrmLife(rec) end

		if (rec.state == "stowed" or rec.state == "snapOut") and ((rec.nMotors or 0) >= 6 or parts(rec)) then
			spearDims(rec)
			if
				rec.cls
				and (rec.cls.heavy or rec.cls.dual)
				and (
					rec.isLocal
					or not (rec.hrp and (rec.hrp.Position - camPos()).Magnitude > SpearHandlingConfig.AnimRange)
				)
			then
				local success2, result2 = pcall(overlayStep, rec, dt)
				if not success2 then warn("[SpearHandling heavy]", result2) end
			elseif rec.ovW then
				rec.ovW = nil
			end
		end
	end

	local currentRec2 = currentRec
	if currentRec2 then
		if currentRec2.expect and os.clock() > currentRec2.expect.at then
			local spearDrawn = currentRec2.char:GetAttribute("SpearDrawn") == true
			local on = currentRec2.expect.on
			currentRec2.expect = nil
			if spearDrawn ~= on then
				if spearDrawn then
					startSnapIn(currentRec2)
				else
					startSnapOut(currentRec2)
				end
			end
		end
		local hum = currentRec2.hum or currentRec2.char:FindFirstChildOfClass("Humanoid")
		local isDraw = currentRec2.state == "draw"
			or currentRec2.state == "held"
			or currentRec2.state == "snapIn"
			or currentRec2.state == "holster" and os.clock() - currentRec2.t0 < secure
		if hum and isDraw and not activity2 and hum.Health > 0 then
			local speedFor = SpearHandlingConfig.SpeedFor(currentRec2.char:GetAttribute("SpearId"))
			if state3.applied and state3.hum == hum and state3.mult and math.abs(speedFor - state3.mult) > 0.0001 then
				speedRemove()
			end

			speedApply(hum)
		else
			speedRemove()

			if
				hum
				and not activity2
				and not isDraw
				and not state3.applied
				and state3.lastMine
				and state3.lastBase
				and hum.Health > 0
				and math.abs(hum.WalkSpeed - state3.lastMine) < 0.001
			then
				state3.setting = true
				hum.WalkSpeed = state3.lastBase
				state3.setting = false
			end
		end
		if flag2 and (currentRec2.state == "held" or currentRec2.state == "stowed") then
			flag2 = false
			toggle()
		end
	end
end)

LocalPlayer:SetAttribute("SpearHandlingState", "Holstered")

task.spawn(function()
	if not game:IsLoaded() then game.Loaded:Wait() end
	local ContentProvider = game:GetService("ContentProvider")
	local sounds = {}
	for _, sound in pairs(SpearHandlingConfig.Sounds) do
		local sound2 = sound.name and Sounds:FindFirstChild(sound.name)
		if sound2 then table.insert(sounds, sound2) end
	end
	task.spawn(function() pcall(function() ContentProvider:PreloadAsync(sounds) end) end)
	local function soundsReady(): boolean
		for _, sound in ipairs(sounds) do
			if not sound.IsLoaded then return false end
		end
		return true
	end
	local function ready(): boolean
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if
			not character
			or not humanoid
			or humanoid.Health <= 0
			or not character:FindFirstChild("HumanoidRootPart")
			or not character:FindFirstChild("EquippedSpear")
		then
			return false
		end
		if LocalPlayer:GetAttribute("DataLoaded") ~= true then return false end
		local equippedSpearId = LocalPlayer:GetAttribute("EquippedSpearId")
		if
			type(equippedSpearId) == "string"
			and character:GetAttribute("SpearId") ~= equippedSpearId
			and LocalPlayer:GetAttribute("DebugSpearId") == nil
		then
			return false
		end
		local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not playerGui or not playerGui:FindFirstChild("QuickInventory") then return false end
		local currentCamera = Workspace.CurrentCamera
		if
			not currentCamera
			or currentCamera.CameraType ~= Enum.CameraType.Custom
			or currentCamera.CameraSubject ~= humanoid
		then
			return false
		end
		if activity() then return false end

		local carriedPetUid = LocalPlayer:GetAttribute("CarriedPetUid")
		if type(carriedPetUid) == "string" and carriedPetUid ~= "" then return false end
		local tutorialStep = tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0
		if tutorialStep == 2 or tutorialStep == 3 then return false end
		local currentRec2 = currentRec
		return currentRec2 ~= nil
			and currentRec2.char == character
			and currentRec2.state == "stowed"
			and character:GetAttribute("SpearDrawn") ~= true
	end
	local v = 0
	local startTime = os.clock()
	while os.clock() - startTime < 180 do
		if flag3 then return end
		local v4 = ready() and (soundsReady() or os.clock() - startTime > 20)
		v = if v4 then v + 0.1 else 0
		if v >= 0.5 then
			break
		end
		task.wait(0.1)
	end
	if flag3 or not ready() then return end
	if not supported() then return end
	LocalPlayer:SetAttribute("SpearAutoEquipped", true)
	endTime2 = os.clock() + 2.5
	toggle()
end)

if RunService:IsStudio() then
	LocalPlayer:GetAttributeChangedSignal("SpearHandlingTest"):Connect(function()
		local spearHandlingTest = LocalPlayer:GetAttribute("SpearHandlingTest")
		LocalPlayer:SetAttribute("SpearHandlingTest", nil)
		if spearHandlingTest == "toggle" then
			LocalPlayer:SetAttribute("SpearHandlingTestResult", toggle())
		elseif type(spearHandlingTest) == "string" and spearHandlingTest:sub(1, 6) == "carry:" then
			local text = spearHandlingTest:sub(7)
			SpearHandlingBridge.BeforeCarry(function()
				ReplicatedStorage.Remotes.CarryPet:FireServer(text)
			end)
		end
	end)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.ButtonY then toggle() end
end)