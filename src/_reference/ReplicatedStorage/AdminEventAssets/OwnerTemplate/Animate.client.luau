local parent = script.Parent
local humanoid = parent:WaitForChild("Humanoid")
local kind = "Standing"

local function getRigScale()
	return parent:GetScale()
end

local scaleDampeningPercent = script:FindFirstChild("ScaleDampeningPercent")

local perCharacterAnimationPacks = script:GetAttribute("PerCharacterAnimationPacks") == true

local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserAnimateRemoveEmoteChatHook")
end)
local v = success and result

local currentAnimName = ""

local flag = false
local lastAnimation
local track
local keyframeReachedConnection
local speed = 1

local animatorTrack

local anim
local keyframeReachedConnection2

local tracks = {}

local dict = {}
local byName = {
	idle = {
		{ id = "http://www.roblox.com/asset/?id=507766666", weight = 1 },
		{ id = "http://www.roblox.com/asset/?id=115994480432321", weight = 1 },
		{ id = "http://www.roblox.com/asset/?id=507766388", weight = 9 },
	},
	walk = {
		{ id = "http://www.roblox.com/asset/?id=105759198301808", weight = 10 },
	},
	run = {
		{ id = "http://www.roblox.com/asset/?id=134988766262787", weight = 10 },
	},
	swim = {
		{ id = "http://www.roblox.com/asset/?id=85791381745040", weight = 10 },
	},
	swimidle = {
		{ id = "http://www.roblox.com/asset/?id=87275819254659", weight = 10 },
	},
	jump = {
		{ id = "http://www.roblox.com/asset/?id=507765000", weight = 10 },
	},
	fall = {
		{ id = "http://www.roblox.com/asset/?id=507767968", weight = 10 },
	},
	climb = {
		{ id = "http://www.roblox.com/asset/?id=507765644", weight = 10 },
	},
	sit = {
		{ id = "http://www.roblox.com/asset/?id=2506281703", weight = 10 },
	},
	toolnone = {
		{ id = "http://www.roblox.com/asset/?id=507768375", weight = 10 },
	},
	toolslash = {
		{ id = "http://www.roblox.com/asset/?id=522635514", weight = 10 },
	},
	toollunge = {
		{ id = "http://www.roblox.com/asset/?id=522638767", weight = 10 },
	},
	wave = {
		{ id = "http://www.roblox.com/asset/?id=507770239", weight = 10 },
	},
	point = {
		{ id = "http://www.roblox.com/asset/?id=507770453", weight = 10 },
	},
	dance = {
		{ id = "http://www.roblox.com/asset/?id=507771019", weight = 10 },
		{ id = "http://www.roblox.com/asset/?id=507771955", weight = 10 },
		{ id = "http://www.roblox.com/asset/?id=507772104", weight = 10 },
	},
	dance2 = {
		{ id = "http://www.roblox.com/asset/?id=507776043", weight = 10 },
		{ id = "http://www.roblox.com/asset/?id=507776720", weight = 10 },
		{ id = "http://www.roblox.com/asset/?id=507776879", weight = 10 },
	},
	dance3 = {
		{ id = "http://www.roblox.com/asset/?id=507777268", weight = 10 },
		{ id = "http://www.roblox.com/asset/?id=507777451", weight = 10 },
		{ id = "http://www.roblox.com/asset/?id=507777623", weight = 10 },
	},
	laugh = {
		{ id = "http://www.roblox.com/asset/?id=507770818", weight = 10 },
	},
	cheer = {
		{ id = "http://www.roblox.com/asset/?id=507770677", weight = 10 },
	},
}
local dict2 = {
	wave = false,
	point = false,
	dance = true,
	dance2 = true,
	dance3 = true,
	laugh = false,
	cheer = false,
}

local groundSensorChangedConnection
local rootPartChangedConnection
local ancestryChangedConnection
local groundSensor
local v2

local success2, result2 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserAnimationAbilityManagerFixed")
end)
local v3 = success2 and result2

function resetManagerListeners()
	if groundSensorChangedConnection then
		groundSensorChangedConnection:Disconnect()
		groundSensorChangedConnection = nil
	end
	if rootPartChangedConnection then
		rootPartChangedConnection:Disconnect()
		rootPartChangedConnection = nil
	end
	if ancestryChangedConnection then
		ancestryChangedConnection:Disconnect()
		ancestryChangedConnection = nil
	end
end

function teardownManager()
	resetManagerListeners()
	groundSensor = nil
	v2 = nil
end

function processIfManagerBelongsToCharacter(controllerManager): boolean
	if controllerManager.RootPart == parent.PrimaryPart then
		if v2 ~= controllerManager then
			resetManagerListeners()
			groundSensor = controllerManager.GroundSensor
			groundSensorChangedConnection = controllerManager:GetPropertyChangedSignal("GroundSensor")
				:Connect(function()
					if processIfManagerBelongsToCharacter(controllerManager) then
						groundSensorChangedConnection:Disconnect()
						groundSensorChangedConnection = nil
					end
				end)
			rootPartChangedConnection = controllerManager:GetPropertyChangedSignal("RootPart"):Connect(function()
				if processIfManagerBelongsToCharacter(controllerManager) then
					rootPartChangedConnection:Disconnect()
					rootPartChangedConnection = nil
				end
			end)
			ancestryChangedConnection = controllerManager.AncestryChanged:Connect(function(_, parent)
				if parent == nil then
					resetManagerListeners()
					lookForControllerManager()
				end
			end)
			v2 = controllerManager
		end
		return true
	end
	return false
end

function setupManager(controllerManager)
	v2 = controllerManager
	groundSensor = controllerManager.GroundSensor

	groundSensorChangedConnection = controllerManager:GetPropertyChangedSignal("GroundSensor"):Connect(function()
		groundSensor = v2.GroundSensor
	end)

	rootPartChangedConnection = controllerManager:GetPropertyChangedSignal("RootPart"):Connect(function()
		if controllerManager.RootPart ~= parent.PrimaryPart then
			teardownManager()
			lookForControllerManager()
		end
	end)

	ancestryChangedConnection = controllerManager.AncestryChanged:Connect(function(_, parent)
		if parent == nil then
			teardownManager()
			lookForControllerManager()
		end
	end)
end

function lookForControllerManager()
	if v3 then
		local controllerManager = parent:FindFirstChildOfClass("ControllerManager")
		if controllerManager then
			if controllerManager.RootPart == parent.PrimaryPart then
				setupManager(controllerManager)
			else
				local rootPartChangedConnection
				rootPartChangedConnection = controllerManager:GetPropertyChangedSignal("RootPart"):Connect(function()
					if controllerManager.RootPart == parent.PrimaryPart then
						rootPartChangedConnection:Disconnect()
						setupManager(controllerManager)
					end
				end)
			end

			return
		end

		local childAddedConnection
		childAddedConnection = parent.ChildAdded:Connect(function(controllerManager)
			if controllerManager:IsA("ControllerManager") then
				childAddedConnection:Disconnect()
				lookForControllerManager()
			end
		end)

		return
	end

	groundSensor = nil
	v2 = nil

	local controllerManager = parent:FindFirstChildOfClass("ControllerManager")
	if controllerManager then
		processIfManagerBelongsToCharacter(controllerManager)
	end

	if v2 == nil then
		local childAddedConnection
		childAddedConnection = parent.ChildAdded:Connect(function(controllerManager)
			if controllerManager:IsA("ControllerManager") and processIfManagerBelongsToCharacter(controllerManager) then
				childAddedConnection:Disconnect()
				childAddedConnection = nil
			end
		end)
	end
end
lookForControllerManager()

math.randomseed(tick())

function findExistingAnimationInSet(set, animation): number
	if set == nil or animation == nil then
		return 0
	end

	for i = 1, set.count do
		if set[i].anim.AnimationId == animation.AnimationId then
			return i
		end
	end

	return 0
end

function configureAnimationSet(name, items)
	local anim2
	local animId
	if dict[name] ~= nil and currentAnimName ~= "" and dict2[currentAnimName] == nil and not flag then
		if name == currentAnimName then
			anim2 = lastAnimation
		elseif name == "run" and currentAnimName == "walk" then
			anim2 = anim
		end
		if anim2 ~= nil then
			for i = 1, dict[name].count do
				if dict[name][i].anim == anim2 then
					animId = dict[name][i].animId
					break
				end
			end
		end
	end

	if dict[name] ~= nil then
		for _, connection in pairs(dict[name].connections) do
			connection:disconnect()
		end
	end
	dict[name] = {}
	dict[name].count = 0
	dict[name].totalWeight = 0
	dict[name].connections = {}

	local allowCustomAnimations = true

	if perCharacterAnimationPacks then
		allowCustomAnimations = true
	else
		local success = pcall(function()
			allowCustomAnimations = game:GetService("StarterPlayer").AllowCustomAnimations
		end)
		if not success then
			allowCustomAnimations = true
		end
	end

	local child = script:FindFirstChild(name)
	if allowCustomAnimations and child ~= nil then
		table.insert(
			dict[name].connections,
			child.ChildAdded:connect(function(_) configureAnimationSet(name, items) end)
		)
		table.insert(
			dict[name].connections,
			child.ChildRemoved:connect(function(_) configureAnimationSet(name, items) end)
		)

		for _, animation in pairs(child:GetChildren()) do
			if animation:IsA("Animation") then
				local weight = 1
				local animationWeight = animation:FindFirstChild("Weight")
				if animationWeight ~= nil then
					weight = animationWeight.Value
				end
				dict[name].count = dict[name].count + 1
				local count = dict[name].count
				dict[name][count] = {}
				dict[name][count].anim = animation
				dict[name][count].animId = animation.AnimationId
				dict[name][count].weight = weight
				dict[name].totalWeight = dict[name].totalWeight + dict[name][count].weight
				table.insert(
					dict[name].connections,
					animation.Changed:connect(function(_) configureAnimationSet(name, items) end)
				)
				table.insert(
					dict[name].connections,
					animation.ChildAdded:connect(function(_) configureAnimationSet(name, items) end)
				)
				table.insert(
					dict[name].connections,
					animation.ChildRemoved:connect(function(_) configureAnimationSet(name, items) end)
				)
			end
		end
	end

	if dict[name].count <= 0 then
		for k, item in pairs(items) do
			dict[name][k] = {}
			dict[name][k].anim = Instance.new("Animation")
			dict[name][k].anim.Name = name
			dict[name][k].anim.AnimationId = item.id
			dict[name][k].animId = item.id
			dict[name][k].weight = item.weight
			dict[name].count = dict[name].count + 1
			dict[name].totalWeight = dict[name].totalWeight + item.weight
		end
	end

	local animationIdSet = {}
	for _, v in pairs(dict) do
		for i = 1, v.count do
			local animationId = v[i].anim.AnimationId
			animationIdSet[animationId] = true
			if tracks[animationId] == nil then
				tracks[animationId] = humanoid:LoadAnimation(v[i].anim)
			end
		end
	end
	for k, track in pairs(tracks) do
		if not animationIdSet[k] then
			track:Destroy()
			tracks[k] = nil
		end
	end

	if animId ~= nil then
		local animId2
		local flag2 = false
		for i = 1, dict[name].count do
			local entry = dict[name][i]
			if entry.anim == anim2 then
				animId2 = entry.animId
			end
			if entry.animId == animId then
				flag2 = true
			end
		end

		local v = if animId2 ~= nil then animId2 ~= animId else not flag2

		if v then
			local animationSpeed = speed
			lastAnimation = nil
			playAnimation(currentAnimName, 0.1, humanoid)
			setAnimationSpeed(animationSpeed)
		end
	end
end

function scriptChildModified(child)
	local items = byName[child.Name]
	if items ~= nil then
		configureAnimationSet(child.Name, items)
	end
end

script.ChildAdded:connect(scriptChildModified)
script.ChildRemoved:connect(scriptChildModified)

local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
if animator then
	local playingAnimationTracks = animator:GetPlayingAnimationTracks()
	for _, playingAnimationTrack in ipairs(playingAnimationTracks) do
		playingAnimationTrack:Stop(0)
		playingAnimationTrack:Destroy()
	end
end

for k, items in pairs(byName) do
	configureAnimationSet(k, items)
end

local value = "None"
local endTime = 0

local v4 = 0

function stopAllAnimations()
	local currentAnimName2 = currentAnimName

	if dict2[currentAnimName2] ~= nil and dict2[currentAnimName2] == false then
		currentAnimName2 = "idle"
	end

	if flag then
		currentAnimName2 = "idle"
		flag = false
	end

	currentAnimName = ""
	lastAnimation = nil
	if keyframeReachedConnection ~= nil then
		keyframeReachedConnection:disconnect()
	end

	if track ~= nil then
		track:Stop()
		track:Destroy()
		track = nil
	end

	if keyframeReachedConnection2 ~= nil then
		keyframeReachedConnection2:disconnect()
	end

	if animatorTrack ~= nil then
		animatorTrack:Stop()
		animatorTrack:Destroy()
		animatorTrack = nil
		anim = nil
	end

	return currentAnimName2
end

local function rigAttachmentY(instance, childName)
	local attachment = instance and instance:FindFirstChild(childName)
	if attachment and attachment:IsA("Attachment") then
		return attachment.Position.Y
	end
	return 0
end

local function legChainBottomY(lowerTorso, p)
	local text = p .. "HipRigAttachment"
	local text2 = p .. "KneeRigAttachment"
	local text3 = p .. "AnkleRigAttachment"
	local sum = 0
	local part = parent:FindFirstChild(p .. "UpperLeg")
	if part and part:IsA("BasePart") then
		sum += rigAttachmentY(part, text) - rigAttachmentY(part, text2)
	end
	local part2 = parent:FindFirstChild(p .. "LowerLeg")
	if part2 and part2:IsA("BasePart") then
		sum += rigAttachmentY(part2, text2) - rigAttachmentY(part2, text3)
	end
	local part3 = parent:FindFirstChild(p .. "Foot")
	if part3 and part3:IsA("BasePart") then
		sum += rigAttachmentY(part3, text3) + part3.Size.Y / 2
	end
	return rigAttachmentY(lowerTorso, text) - sum
end

local function hasSingleCollider(): boolean
	local collisionPart = parent:FindFirstChild("CollisionPart")
	local weld = collisionPart and collisionPart:IsA("BasePart") and collisionPart:FindFirstChildOfClass("Weld")
	local humanoidRootPart = parent:FindFirstChild("HumanoidRootPart")
	return weld and humanoidRootPart ~= nil and weld.Part1 == humanoidRootPart or false
end

local function getAnimationHipHeight()
	local lowerTorso = parent:FindFirstChild("LowerTorso")
	if lowerTorso and hasSingleCollider() then
		local leftHipRigAttachment = lowerTorso:FindFirstChild("LeftHipRigAttachment")
		local rightHipRigAttachment = lowerTorso:FindFirstChild("RightHipRigAttachment")
		if not leftHipRigAttachment or not leftHipRigAttachment:IsA("Attachment") then
			leftHipRigAttachment = nil
		end
		if not rightHipRigAttachment or not rightHipRigAttachment:IsA("Attachment") then
			rightHipRigAttachment = nil
		end
		if leftHipRigAttachment or rightHipRigAttachment then
			local min = math.min(
				leftHipRigAttachment and leftHipRigAttachment.Position.Y or math.huge,
				rightHipRigAttachment and rightHipRigAttachment.Position.Y or math.huge
			)
			local difference = min - legChainBottomY(lowerTorso, "Left")
			local difference2 = min - legChainBottomY(lowerTorso, "Right")
			local max = math.max(difference, difference2)
			local v
			if math.abs(difference - difference2) < max * 0.05 then
				v = math.min(difference, difference2)
			else
				v = max
			end

			if v > 0 then
				return v
			end
		end
	end
	return humanoid.HipHeight
end

function getHeightScale()
	if humanoid then
		if not humanoid.AutomaticScalingEnabled then
			return getRigScale()
		end

		local animationHipHeight = getAnimationHipHeight()
		local v = animationHipHeight / 2
		if scaleDampeningPercent == nil then
			scaleDampeningPercent = script:FindFirstChild("ScaleDampeningPercent")
		end
		if scaleDampeningPercent ~= nil then
			v = 1 + (animationHipHeight - 2) * scaleDampeningPercent.Value / 2
		end
		return v
	end
	return getRigScale()
end

local function rootMotionCompensation(runSpeed)
	local v = runSpeed * 1.25
	local heightScale = getHeightScale()
	return v / heightScale
end

local function setRunSpeed(runSpeed)
	local rootMotionCompensation2 = rootMotionCompensation(runSpeed)
	local weight = 0.0001
	local weight2 = 0.0001
	local speed2 = 1

	if rootMotionCompensation2 <= 0.5 then
		weight = 1
		speed2 = rootMotionCompensation2 / 0.5
	elseif rootMotionCompensation2 < 1 then
		local v = (rootMotionCompensation2 - 0.5) / 0.5
		weight = 1 - v
		weight2 = v
	else
		speed2 = rootMotionCompensation2 / 1
		weight2 = 1
	end
	track:AdjustWeight(weight)
	animatorTrack:AdjustWeight(weight2)
	track:AdjustSpeed(speed2)
	animatorTrack:AdjustSpeed(speed2)

	speed = runSpeed
end

function setAnimationSpeed(animationSpeed)
	if currentAnimName == "walk" then
		setRunSpeed(animationSpeed)
	elseif animationSpeed ~= speed then
		speed = animationSpeed
		track:AdjustSpeed(speed)
	end
end

function keyFrameReachedFunc(keyframeName)
	if keyframeName == "End" then
		if currentAnimName == "walk" then
			if animatorTrack.Looped ~= true then
				animatorTrack.TimePosition = 0
			end
			if track.Looped ~= true then
				track.TimePosition = 0
			end
		else
			local currentAnimName2 = currentAnimName

			if dict2[currentAnimName2] ~= nil and dict2[currentAnimName2] == false then
				currentAnimName2 = "idle"
			end

			if flag then
				if track.Looped then
					return
				end

				currentAnimName2 = "idle"
				flag = false
			end

			local animationSpeed = speed
			playAnimation(currentAnimName2, 0.15, humanoid)
			setAnimationSpeed(animationSpeed)
		end
	end
end

function rollAnimation(key)
	local randomValue = math.random(1, dict[key].totalWeight)

	local i = 1
	while randomValue > dict[key][i].weight do
		randomValue -= dict[key][i].weight
		i += 1
	end
	return i
end

local function switchToAnim(animation, animName, transitionTime, animator)
	if animation ~= lastAnimation then
		if track ~= nil then
			track:Stop(transitionTime)
			track:Destroy()
		end

		if animatorTrack ~= nil then
			animatorTrack:Stop(transitionTime)
			animatorTrack:Destroy()
			animatorTrack = nil
			anim = nil
		end

		speed = 1

		track = animator:LoadAnimation(animation)
		track.Priority = Enum.AnimationPriority.Core

		track:Play(transitionTime)
		currentAnimName = animName
		lastAnimation = animation

		if keyframeReachedConnection ~= nil then
			keyframeReachedConnection:disconnect()
		end
		keyframeReachedConnection = track.KeyframeReached:connect(keyFrameReachedFunc)

		if animName == "walk" then
			local i = rollAnimation("run")

			anim = dict.run[i].anim
			animatorTrack = animator:LoadAnimation(anim)
			animatorTrack.Priority = Enum.AnimationPriority.Core
			animatorTrack:Play(transitionTime)

			if keyframeReachedConnection2 ~= nil then
				keyframeReachedConnection2:disconnect()
			end
			keyframeReachedConnection2 = animatorTrack.KeyframeReached:connect(keyFrameReachedFunc)
		end
	end
end

function playAnimation(key, transitionTime, humanoid)
	local i = rollAnimation(key)
	local anim = dict[key][i].anim

	switchToAnim(anim, key, transitionTime, humanoid)
	flag = false
end

function playEmote(animation, transitionTime, humanoid)
	switchToAnim(animation, animation.Name, transitionTime, humanoid)
	flag = true
end

local v5 = ""
local track2
local lastAnim
local keyframeReachedConnection3

function toolKeyFrameReachedFunc(keyframeName)
	if keyframeName == "End" then
		playToolAnimation(v5, 0, humanoid)
	end
end

function playToolAnimation(key, transitionTime, animator, priority)
	local i = rollAnimation(key)
	local anim = dict[key][i].anim

	if lastAnim ~= anim then
		if track2 ~= nil then
			track2:Stop()
			track2:Destroy()
			transitionTime = 0
		end

		track2 = animator:LoadAnimation(anim)
		if priority then
			track2.Priority = priority
		end

		track2:Play(transitionTime)
		v5 = key
		lastAnim = anim

		keyframeReachedConnection3 = track2.KeyframeReached:connect(toolKeyFrameReachedFunc)
	end
end

function stopToolAnimations()
	local v = v5

	if keyframeReachedConnection3 ~= nil then
		keyframeReachedConnection3:disconnect()
	end

	v5 = ""
	lastAnim = nil
	if track2 ~= nil then
		track2:Stop()
		track2:Destroy()
		track2 = nil
	end

	return v
end

function onRunning(speed)
	local heightScale = getHeightScale()

	if groundSensor ~= nil and humanoid.EvaluateStateMachine == false then
		local rootPart = humanoid.RootPart
		local sensedPart = groundSensor.SensedPart
		if sensedPart then
			local position = groundSensor.HitFrame.Position
			local velocityAtPosition = sensedPart:GetVelocityAtPosition(position)
			local assemblyLinearVelocity = rootPart.AssemblyLinearVelocity

			local vector3 = Vector3.new(
				assemblyLinearVelocity.X - velocityAtPosition.X,
				0,
				assemblyLinearVelocity.Z - velocityAtPosition.Z
			)
			local magnitude = vector3.Magnitude
			local magnitude2 = v2.MovingDirection.Magnitude
			if magnitude2 < 0.1 then
				magnitude = 0
				magnitude2 = 0
			elseif magnitude2 > 1 then
				magnitude2 = 1
			end
			speed = magnitude * magnitude2
		end
	end

	local v = flag and humanoid.MoveDirection == Vector3.zero and humanoid.WalkSpeed / heightScale or 0.75
	if speed > v * heightScale then
		playAnimation("walk", 0.2, humanoid)
		setAnimationSpeed(speed / 16)
		kind = "Running"
	elseif dict2[currentAnimName] == nil and not flag then
		playAnimation("idle", 0.2, humanoid)
		kind = "Standing"
	end
end

function onDied()
	kind = "Dead"
end

function onJumping()
	playAnimation("jump", 0.1, humanoid)
	v4 = 0.31
	kind = "Jumping"
end

function onClimbing(speed)
	speed /= getHeightScale()

	playAnimation("climb", 0.1, humanoid)
	setAnimationSpeed(speed / 5)
	kind = "Climbing"
end

function onGettingUp()
	kind = "GettingUp"
end

function onFreeFall()
	if v4 <= 0 then
		playAnimation("fall", 0.2, humanoid)
	end
	kind = "FreeFall"
end

function onFallingDown()
	kind = "FallingDown"
end

function onSeated()
	kind = "Seated"
end

function onPlatformStanding()
	kind = "PlatformStanding"
end

function onSwimming(speed)
	speed /= getHeightScale()
	if speed > 1 then
		playAnimation("swim", 0.4, humanoid)
		setAnimationSpeed(speed / 10)
		kind = "Swimming"
	else
		playAnimation("swimidle", 0.4, humanoid)
		kind = "Standing"
	end
end

function animateTool()
	if value == "None" then
		playToolAnimation("toolnone", 0.1, humanoid, Enum.AnimationPriority.Idle)
		return
	end

	if value == "Slash" then
		playToolAnimation("toolslash", 0, humanoid, Enum.AnimationPriority.Action)
		return
	end

	if value == "Lunge" then
		playToolAnimation("toollunge", 0, humanoid, Enum.AnimationPriority.Action)
	end
end

function getToolAnim(tool)
	for _, child in ipairs(tool:GetChildren()) do
		if child.Name == "toolanim" and child.className == "StringValue" then
			return child
		end
	end
	return nil
end

local lastTime = 0

function stepAnimate(now)
	local elapsed = now - lastTime
	lastTime = now

	if v4 > 0 then
		v4 -= elapsed
	end

	if kind == "FreeFall" and v4 <= 0 then
		playAnimation("fall", 0.2, humanoid)
	elseif kind == "Seated" then
		playAnimation("sit", 0.5, humanoid)
		return
	elseif kind == "Running" then
		playAnimation("walk", 0.2, humanoid)
	elseif
		kind == "Dead"
		or kind == "GettingUp"
		or kind == "FallingDown"
		or kind == "Seated"
		or kind == "PlatformStanding"
	then
		stopAllAnimations()
	end

	local tool = parent:FindFirstChildOfClass("Tool")
	if tool and tool:FindFirstChild("Handle") then
		local toolAnim = getToolAnim(tool)

		if toolAnim then
			value = toolAnim.Value

			toolAnim.Parent = nil
			endTime = now + 0.3
		end

		if now > endTime then
			endTime = 0
			value = "None"
		end

		animateTool()
	else
		stopToolAnimations()
		value = "None"
		lastAnim = nil
		endTime = 0
	end
end

humanoid.Died:connect(onDied)
humanoid.Running:connect(onRunning)
humanoid.Jumping:connect(onJumping)
humanoid.Climbing:connect(onClimbing)
humanoid.GettingUp:connect(onGettingUp)
humanoid.FreeFalling:connect(onFreeFall)
humanoid.FallingDown:connect(onFallingDown)
humanoid.Seated:connect(onSeated)
humanoid.PlatformStanding:connect(onPlatformStanding)
humanoid.Swimming:connect(onSwimming)

if not v then
	game:GetService("Players").LocalPlayer.Chatted:connect(function(message)
		local text = ""
		if string.sub(message, 1, 3) == "/e " then
			text = string.sub(message, 4)
		elseif string.sub(message, 1, 7) == "/emote " then
			text = string.sub(message, 8)
		end

		if kind == "Standing" and dict2[text] ~= nil then
			playAnimation(text, 0.1, humanoid)
		end
	end)
end

script:WaitForChild("PlayEmote").OnInvoke = function(animation)
	if kind ~= "Standing" then
		return
	end

	if dict2[animation] ~= nil then
		playAnimation(animation, 0.1, humanoid)

		return true, track
	elseif typeof(animation) == "Instance" and animation:IsA("Animation") then
		playEmote(animation, 0.1, humanoid)

		return true, track
	end

	return false
end

if parent.Parent ~= nil then
	playAnimation("idle", 0.1, humanoid)
	kind = "Standing"
end

while parent.Parent ~= nil do
	local _, now = wait(0.1)
	stepAnimate(now)
end