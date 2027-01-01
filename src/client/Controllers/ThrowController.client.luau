local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MapConfig = require(Shared:WaitForChild("MapConfig"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local ThrowConfig = require(Shared:WaitForChild("ThrowConfig"))
local MovementConfig = require(Shared:WaitForChild("MovementConfig"))
local WeaponStyle = require(Shared:WaitForChild("WeaponStyle"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local ThrowRequest = Remotes:WaitForChild("ThrowRequest")
local ThrowStarted = Remotes:WaitForChild("ThrowStarted")
local ThrowRejected = Remotes:WaitForChild("ThrowRejected")
local MeterStart = Remotes:WaitForChild("MeterStart")
local HatchSkip = Remotes:WaitForChild("HatchSkip")
local HatchCinematic = Remotes:WaitForChild("HatchCinematic")
local ThrowReturn = Remotes:WaitForChild("ThrowReturn")
local CarryPet = Remotes:WaitForChild("CarryPet")
local ThrowReturnSpot = require(Shared:WaitForChild("ThrowReturnSpot"))
local PlotSpot = require(Shared:WaitForChild("PlotSpot"))

local ThrowModules = script.Parent:WaitForChild("ThrowModules")
local SpearFlight = require(ThrowModules:WaitForChild("SpearFlight"))
local ThrowCamera = require(ThrowModules:WaitForChild("ThrowCamera"))
local ThrowUI = require(ThrowModules:WaitForChild("ThrowUI"))
local SpearAnimations = require(ThrowModules:WaitForChild("SpearAnimations"))
local PowerMeter = require(ThrowModules:WaitForChild("PowerMeter"))
local EggHatch = require(ThrowModules:WaitForChild("EggHatch"))
local HatchCinematic2 = require(ThrowModules:WaitForChild("HatchCinematic"))
local CinematicOverlay = require(ThrowModules:WaitForChild("CinematicOverlay"))
local FlightAudio = require(ThrowModules:WaitForChild("FlightAudio"))
local WorldAnnouncer = require(ThrowModules:WaitForChild("WorldAnnouncer"))
local ThrowIntro = require(ThrowModules:WaitForChild("ThrowIntro"))
local ThrowPrep = require(ThrowModules:WaitForChild("ThrowPrep"))

local SpearHandlingBridge = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SpearHandlingBridge"))
local ThrowSfx = require(ThrowModules:WaitForChild("ThrowSfx"))
local CelestialThrow = require(ThrowModules:WaitForChild("CelestialThrow"))
if math.abs(ThrowConfig.CelestialReleaseTime - CelestialThrow.RELEASE) > 0.001 then
	warn("[ThrowController] CelestialReleaseTime != CelestialThrow.RELEASE")
end
local SkyCycle = require(ThrowModules:WaitForChild("SkyCycle"))
local SplitFX = require(ThrowModules:WaitForChild("SplitFX"))
local EggShowcase = require(ThrowModules:WaitForChild("EggShowcase"))
local PerfectThrow = require(ThrowModules:WaitForChild("PerfectThrow"))
local ClaimPrompt = require(ThrowModules:WaitForChild("ClaimPrompt"))
local CineAudio = require(ThrowModules:WaitForChild("CineAudio"))
local HuntLive = require(ThrowModules:WaitForChild("HuntLive"))
local HatchCine = require(ThrowModules:WaitForChild("HatchCine"))
local CineHud = require(ThrowModules:WaitForChild("CineHud"))
local TwinsThrow = require(ThrowModules:WaitForChild("TwinsThrow"))

local LocalPlayer = Players.LocalPlayer
local CurrentCamera = Workspace.CurrentCamera

local NoticeBanner = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("NoticeBanner"))

local function backpackState()
	local backpackCap = LocalPlayer:GetAttribute("BackpackCap")
	local petInventory = LocalPlayer:FindFirstChild("PetInventory")
	local len = if petInventory then #petInventory:GetChildren() else 0
	local backpackCap2 = if type(backpackCap) == "number" then backpackCap else 0
	return backpackCap2 > 0 and backpackCap2 <= len, len, backpackCap2
end
local function warnBackpackFull()
	local _, len, backpackCap = backpackState()
	NoticeBanner.Show(
		("BACKPACK FULL  %d/%d"):format(len, backpackCap),
		"Sell pets in Inventory to keep throwing",
		"warn",
		3.5
	)
end

local dict = {
	NotAtLine = "Stand on the throw line to throw",
	EventLocked = "Throwing is closed - the live event is about to begin",
	BackpackFull = "Backpack full - sell animals to throw",
	Busy = "Wait for your spear to land",
	NoSpear = "No spear equipped",
	Loading = "Loading your data - try again in a moment",
	NoVoid = "Your Void Spear wasn't ready. It was not used, please try again",
}

local cframe = CFrame.lookAt(Vector3.new(2.2, 1.6, 6.4), Vector3.new(1, 1, -16))

local v = 0

local throwMode = "idle"
local character
local humanoid
local humanoidRootPart
local loaded = {}
local connections = {}

local count = 0
local debounce = false
local lastTime = 0
local spearHandleCFrame
local cframe2
local currentState
local debounce2 = false
local v2
local cframe3
local lastTime2 = 0
local v3
local v4

local debounce3 = false
local flag = true
local count2 = 0
local flag2 = false
local v5
local carriedPetUid

local endTime = 0

local endTime2 = 0

local function followCameraCFrame(distance: number, vector3: Vector3?): CFrame
	local position = humanoidRootPart.Position + Vector3.new(0, 1.5, 0)
	local v = vector3 or MapConfig.FieldDirection
	return CFrame.lookAt(position - v * distance + Vector3.new(0, distance * 0.3, 0), position + v * 6)
end

local function handBackCamera(distance: number, p: number, vector3: Vector3?)
	if not humanoidRootPart then
		CurrentCamera.CameraType = Enum.CameraType.Custom
		return
	end
	CurrentCamera.CFrame = followCameraCFrame(distance, vector3)
	CurrentCamera.CameraType = Enum.CameraType.Custom
	local count = 0

	RunService:UnbindFromRenderStep("SpearCameraHandBack")
	RunService:BindToRenderStep("SpearCameraHandBack", Enum.RenderPriority.Camera.Value + 3, function()
		count += 1
		if humanoidRootPart and CurrentCamera.CameraType == Enum.CameraType.Custom then
			CurrentCamera.CFrame = followCameraCFrame(distance, vector3)
			CurrentCamera.Focus = CFrame.new(humanoidRootPart.Position + Vector3.new(0, 1.5, 0))
		end
		if count >= p then RunService:UnbindFromRenderStep("SpearCameraHandBack") end
	end)
end

local function ease(progress: number)
	progress = math.clamp(progress, 0, 1)
	return if progress < 0.5 then progress * 4 * progress * progress else 1 - (progress * -2 + 2) ^ 3 / 2
end

local function heldSpear()
	return character and character:FindFirstChild("EquippedSpear")
end

local function setHeldVisible(heldVisible: boolean)
	for _, instance in ipairs({ heldSpear(), character and character:FindFirstChild("EquippedSpearL") }) do
		if instance then
			for _, part in ipairs(instance:GetDescendants()) do
				if part:IsA("BasePart") then
					part.LocalTransparencyModifier = if heldVisible then 0 else 1
				end
			end
		end
	end
end

local cframe4 = CFrame.new()

local SpearDraw = ReplicatedStorage.Assets.Animations:FindFirstChild("SpearDraw")
if SpearDraw then
	for _, keyframe in ipairs(SpearDraw:GetKeyframes()) do
		if #keyframe:GetMarkers() > 0 then
			local spearHandle = keyframe:FindFirstChild("SpearHandle", true)
			if spearHandle then cframe4 = spearHandle.CFrame end
		end
	end
end

local dict2 = {}

local function glideLeft(character, flag: boolean, p: number)
	if not character then return end
	local leftHand = character:FindFirstChild("LeftHand")
	local upperTorso = character:FindFirstChild("UpperTorso")
	local spearGripL = leftHand and leftHand:FindFirstChild("SpearGripL")
	if not (spearGripL and leftHand and upperTorso and spearGripL.Part1) then return end

	local part0 = if flag then leftHand else upperTorso
	if spearGripL.Part0 == part0 then return end
	if dict2[spearGripL] then
		dict2[spearGripL]:Disconnect()
		dict2[spearGripL] = nil
	end
	local c0 =
		if flag then ThrowConfig.HandOffsetL or ThrowConfig.HandOffset else ThrowConfig.BackC0(spearGripL.Part1.Parent)
	if p <= 0 then
		spearGripL.Part0 = part0
		spearGripL.C0 = c0
		return
	end
	local transform = if flag then SpearHandlingBridge.NextGrip(character, true) else nil
	local c0_2 = part0.CFrame:Inverse()
		* spearGripL.Part1.CFrame
		* spearGripL.C1
		* (transform or spearGripL.Transform):Inverse()
	spearGripL.Part0 = part0
	spearGripL.C0 = c0_2
	if transform then spearGripL.Transform = transform end
	local startTime = os.clock()
	dict2[spearGripL] = RunService.RenderStepped:Connect(function()
		local alpha = ease((os.clock() - startTime) / p)
		spearGripL.C0 = c0_2:Lerp(c0, alpha)
		if (alpha >= 1 or spearGripL.Part0 ~= part0) and dict2[spearGripL] then
			dict2[spearGripL]:Disconnect()
			dict2[spearGripL] = nil
		end
	end)
end

local function applyCarry(character, flag: boolean, flag3: boolean)
	if not character then return end

	if not flag and SpearHandlingBridge.WantsHand(character) then return end
	glideLeft(character, flag, if flag3 and flag then 0.24 else 0)
	local rightHand = character:FindFirstChild("RightHand")
	local upperTorso = character:FindFirstChild("UpperTorso")
	local spearGrip = rightHand and rightHand:FindFirstChild("SpearGrip")
	if not spearGrip or not rightHand or not upperTorso then return end

	local part0 = if flag then rightHand else upperTorso
	if spearGrip.Part0 == part0 then return end
	if dict2[spearGrip] then
		dict2[spearGrip]:Disconnect()
		dict2[spearGrip] = nil
	end
	if not flag then
		spearGrip.Part0 = upperTorso

		spearGrip.C0 = ThrowConfig.BackC0(spearGrip.Part1 and spearGrip.Part1.Parent)
		return
	end

	if flag3 and character:GetAttribute("SpearId") == CelestialThrow.SpearId and spearGrip.Part1 then
		if character:GetAttribute("CelestialCommand") == true then
			if CelestialThrow.IsCommanding(character) then return end
			if CelestialThrow.Command(character, spearGrip, os.clock() - ThrowConfig.CelestialGrabTime) then
				return
			end
		else
			local summon = CelestialThrow.Summon(
				character,
				spearGrip,
				rightHand,
				upperTorso,
				ThrowConfig.HandOffset,
				function() dict2[spearGrip] = nil end
			)
			if summon then
				dict2[spearGrip] = summon
				return
			end
		end
	end
	local part1 = spearGrip.Part1
	local c0 = ThrowConfig.HandOffset
	if flag3 and part1 then
		c0 = rightHand.CFrame:Inverse()
			* part1.CFrame
			* (SpearHandlingBridge.NextGrip(character, false) or cframe4):Inverse()
	end
	spearGrip.Part0 = rightHand
	spearGrip.C0 = c0
	if not flag3 then
		spearGrip.C0 = ThrowConfig.HandOffset
		return
	end
	local startTime = os.clock()
	dict2[spearGrip] = RunService.RenderStepped:Connect(function()
		local alpha = ease((os.clock() - startTime) / 0.15)
		spearGrip.C0 = c0:Lerp(ThrowConfig.HandOffset, alpha)
		if (alpha >= 1 or spearGrip.Part0 ~= rightHand) and dict2[spearGrip] then
			dict2[spearGrip]:Disconnect()
			dict2[spearGrip] = nil
		end
	end)
end

local function attachLocal(node: string)
	applyCarry(character, node == "Hand", true)
end

local debounce4 = false
local fn

local fn2
local function gripOf(character): (Instance?, Instance?, Instance?)
	if not character then return nil, nil, nil end
	local rightHand = character:FindFirstChild("RightHand")
	local upperTorso = character:FindFirstChild("UpperTorso")
	return rightHand and rightHand:FindFirstChild("SpearGrip"), rightHand, upperTorso
end

local function glideGrip(character, flag: boolean, p: number)
	glideLeft(character, flag, p)
	local joint, rightHand, upperTorso = gripOf(character)
	if not (joint and rightHand and upperTorso and joint.Part1) then return end

	local part0 = if flag then rightHand else upperTorso
	if joint.Part0 == part0 then return end
	if dict2[joint] then
		dict2[joint]:Disconnect()
		dict2[joint] = nil
	end

	local transform = if flag then SpearHandlingBridge.NextGrip(character, false) else nil
	local c0 = part0.CFrame:Inverse() * joint.Part1.CFrame * joint.C1 * (transform or joint.Transform):Inverse()
	local v = if flag then ThrowConfig.HandOffset else ThrowConfig.BackC0(joint.Part1.Parent)
	joint.Part0 = part0
	joint.C0 = c0
	if transform then joint.Transform = transform end
	local startTime = os.clock()
	dict2[joint] = RunService.RenderStepped:Connect(function()
		local alpha = ease((os.clock() - startTime) / p)
		joint.C0 = c0:Lerp(v, alpha)
		if (alpha >= 1 or joint.Part0 ~= part0) and dict2[joint] then
			dict2[joint]:Disconnect()
			dict2[joint] = nil
		end
	end)
end

local list = {}
local function dimCosmetics(flag: boolean)
	if not flag then
		for _, item in ipairs(list) do
			if item.inst.Parent then item.inst[item.prop] = item.val end
		end
		table.clear(list)
		return
	end
	if #list > 0 or not character then return end
	local currentCharacter = character
	local ancestor = heldSpear()
	local function off(inst)
		if
			(inst:IsA("ParticleEmitter") or inst:IsA("Beam") or inst:IsA("Trail") or inst:IsA("BillboardGui"))
			and inst.Enabled
		then
			table.insert(list, { inst = inst, prop = "Enabled", val = true })
			inst.Enabled = false
			if inst:IsA("ParticleEmitter") then inst:Clear() end
		end
	end
	for _, descendant in ipairs(currentCharacter:GetDescendants()) do
		if not ancestor or not descendant:IsDescendantOf(ancestor) then off(descendant) end
	end
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	for _, billboardGui in ipairs(playerGui and playerGui:GetDescendants() or {}) do
		if
			billboardGui:IsA("BillboardGui")
			and billboardGui.Adornee
			and billboardGui.Adornee:IsDescendantOf(currentCharacter)
		then
			off(billboardGui)
		end
	end
end

local function twinsEquipped()
	return TwinsThrow.Is(character) and loaded.TwinsReady ~= nil and loaded.TwinsThrow ~= nil
end
local function readyTrack()
	if twinsEquipped() then
		return loaded.TwinsReady
	end
	return loaded.Ready
end
local lastReadyTrack
local v6 = 0

local v7
local sum = 0

local lastTime3 = os.clock()
local kind = "other"

local flag3 = false
local lastTime4 = 0
local throwPrep
local connections2 = {}
local fn3

local models = {}
local function dimSpearFx(flag: boolean)
	local equippedSpear = character and character:FindFirstChild("EquippedSpear")

	if flag then return end
	if flag then
		if #models > 0 or not equippedSpear then return end
		equippedSpear:SetAttribute("FxDimmed", true)
		for _, descendant in ipairs(equippedSpear:GetDescendants()) do
			if
				(descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Light"))
				and descendant.Enabled
			then
				table.insert(models, descendant)
				descendant.Enabled = false
				if descendant:IsA("ParticleEmitter") then descendant:Clear() end
			end
		end
		if #models == 0 then table.insert(models, equippedSpear) end
	else
		for _, model in ipairs(models) do
			if model.Parent and not model:IsA("Model") then model.Enabled = true end
		end
		table.clear(models)
		if equippedSpear then equippedSpear:SetAttribute("FxDimmed", nil) end
	end
end

local list2 = {}
local result
local function stopWindupSfx(p: number)
	if result then ThrowSfx.Fade(result, p) end
	result = nil
end
local function stopSignatureStance(p: number)
	v7 = nil
	sum = 0
	for _, connection in ipairs(connections2) do
		connection:Disconnect()
	end
	table.clear(connections2)
	if flag3 then
		for _, item in ipairs(list2) do
			ThrowSfx.Fade(item, 0.12)
		end
		table.clear(list2)
		flag3 = false
		throwPrep = nil
		CurrentCamera.FieldOfView = 70
	end
	if loaded.Prep and loaded.Prep.IsPlaying then loaded.Prep:Stop(p) end
	if loaded.Flourish and loaded.Flourish.IsPlaying then loaded.Flourish:Stop(p) end
	if loaded.Charge and loaded.Charge.IsPlaying then loaded.Charge:Stop(p) end
end
local function readyUsable(): boolean
	if not character then return false end
	if twinsEquipped() then
		return heldSpear() ~= nil
	elseif not loaded.Ready or not loaded.ThrowReady then
		return false
	end
	local spearId = character:GetAttribute("SpearId")

	return spearId ~= CelestialThrow.SpearId and heldSpear() ~= nil
end
local function startReady()
	if debounce4 or not readyUsable() then
		return
	end
	debounce4 = true
	fn(true)
	glideGrip(character, true, 0.3)
	lastReadyTrack = readyTrack()
	if lastReadyTrack then lastReadyTrack:Play(0.3, 1, 1) end
	fn2(true)
	v6 = os.clock() + 5 + math.random() * 3

	sum = 0
	v7 = nil
end
local function stopReady(flag: boolean, value: number?)
	if not debounce4 then return end
	debounce4 = false
	fn(false)
	if lastReadyTrack then lastReadyTrack:Stop(value or 0.25) end
	if loaded.Ready and loaded.Ready ~= lastReadyTrack then loaded.Ready:Stop(value or 0.25) end
	if loaded.TwinsFlourish then loaded.TwinsFlourish:Stop(value or 0.25) end
	stopSignatureStance(value or 0.25)
	dimSpearFx(false)
	lastReadyTrack = nil
	if flag then glideGrip(character, false, value or 0.25) end
end

local function trackCarry(character)
	local function sync()
		applyCarry(character, character:GetAttribute("SpearInHand") == true, true)
	end
	character:GetAttributeChangedSignal("SpearInHand"):Connect(sync)
	character.DescendantAdded:Connect(function(descendant)
		if descendant.Name == "SpearGrip" then task.defer(sync) end
	end)
	task.defer(sync)

	if character ~= LocalPlayer.Character then
		task.spawn(function()
			local humanoid = character:WaitForChild("Humanoid", 10)
			local animator = humanoid and humanoid:WaitForChild("Animator", 10)
			if not animator then return end
			animator.AnimationPlayed:Connect(function(animationTrack)
				local id = SpearAnimations.IdOf("SpearReady")
				local id2 = SpearAnimations.IdOf("SpearReadyTwins")
				local animationId = animationTrack.Animation and animationTrack.Animation.AnimationId

				if animationId and animationId == SpearAnimations.IdOf("SpearDrawFlourish") then
					task.delay(ThrowPrep.GRAB_AT, function()
						if character.Parent and animationTrack.IsPlaying then
							applyCarry(character, true, true)
						end
					end)
					animationTrack.Stopped:Once(function()
						task.delay(0.4, function()
							if not character.Parent then return end
							for _, playingAnimationTrack in ipairs(animator:GetPlayingAnimationTracks()) do
								local animationId = playingAnimationTrack.Animation
									and playingAnimationTrack.Animation.AnimationId
								if animationId == id or animationId == id2 then return end
							end
							applyCarry(character, character:GetAttribute("SpearInHand") == true, true)
						end)
					end)
					return
				end
				if not animationId or animationId ~= id and animationId ~= id2 then return end
				applyCarry(character, true, true)
				animationTrack.Stopped:Once(function()
					task.delay(0.4, function()
						if character.Parent then
							applyCarry(character, character:GetAttribute("SpearInHand") == true, true)
						end
					end)
				end)
			end)
		end)
	end
end
local function trackPlayer(player)
	player.CharacterAdded:Connect(trackCarry)
	if player.Character then trackCarry(player.Character) end
end

local function ensureSwoosh()
	local instance = heldSpear()
	local spearHandle = instance and instance:FindFirstChild("SpearHandle")
	if not spearHandle then return end
	local swooshTrail = spearHandle:FindFirstChild("SwooshTrail")
	if swooshTrail then
		v4 = swooshTrail
		return
	end
	local swooshBackAtt = Instance.new("Attachment")
	swooshBackAtt.Name = "SwooshBack_Att"
	swooshBackAtt.Position = Vector3.new(0, 0, 1.2)
	swooshBackAtt.Parent = spearHandle
	local swooshTrailClone = ReplicatedStorage.Assets.VFX:FindFirstChild("SwooshTrail"):Clone()
	swooshTrailClone.Attachment0 = spearHandle:FindFirstChild("Tip_Att")
	swooshTrailClone.Attachment1 = swooshBackAtt
	swooshTrailClone.Enabled = false
	swooshTrailClone.Parent = spearHandle
	v4 = swooshTrailClone
end

fn2 = function(enabled: boolean)
	for i, instance in ipairs({ heldSpear(), character and character:FindFirstChild("EquippedSpearL") }) do
		local spearHandle = instance and instance:FindFirstChild("SpearHandle")
		if spearHandle then
			local motionAura = spearHandle:FindFirstChild("MotionAura")
			if enabled and not motionAura then
				local tip_Att = spearHandle:FindFirstChild("Tip_Att")
				if tip_Att then
					local motionAuraMidAtt = Instance.new("Attachment")
					motionAuraMidAtt.Name = "MotionAuraMid_Att"
					motionAuraMidAtt.Position = tip_Att.Position * 0.3
					motionAuraMidAtt.Parent = spearHandle
					local motionAura2 = Instance.new("Trail")
					motionAura2.Name = "MotionAura"
					motionAura2.Attachment0 = tip_Att
					motionAura2.Attachment1 = motionAuraMidAtt
					motionAura2.Lifetime = 0.17
					motionAura2.MinLength = 0.06
					motionAura2.FaceCamera = false
					motionAura2.LightEmission = 0.55
					motionAura2.LightInfluence = 0.15
					motionAura2.Brightness = 1.3
					local spearId = character and character:GetAttribute("SpearId")
					if WeaponStyle.Has(spearId) then
						motionAura2.Color = WeaponStyle.Trail(spearId, i == 2 and "L" or nil)
					else
						motionAura2.Color = ColorSequence.new(
							Color3.fromRGB(255, 255, 255),
							Color3.fromRGB(214, 220, 230)
						)
					end
					motionAura2.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0.5),
						NumberSequenceKeypoint.new(0.45, 0.78),
						NumberSequenceKeypoint.new(1, 1),
					})
					motionAura2.WidthScale = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(1, 0.25),
					})
					motionAura2.Parent = spearHandle
					motionAura = motionAura2
				end
			end
			if motionAura then motionAura.Enabled = enabled end
		end
	end
end

local ThrowSlotSpot = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ThrowSlotSpot"))
local v8
local computed
local function slotRemote(): Instance?
	return (Remotes:FindFirstChild("ThrowSlot"))
end
local function claimSlot(x: number?)
	local slotRemote2 = slotRemote()
	local v
	if slotRemote2 then
		local success, result = pcall(function() return slotRemote2:InvokeServer("Claim", x) end)
		if success and type(result) == "number" then v = result end
	end
	if not v then return nil end
	v8 = v
	computed = ThrowSlotSpot.Compute(v, character)
	return computed
end
local function releaseSlot()
	if not v8 then return end
	v8, computed = nil, nil
	local slotRemote2 = slotRemote()
	if slotRemote2 then
		task.spawn(function() pcall(function() slotRemote2:InvokeServer("Release") end) end)
	end
end

local function throwZone(): Instance?
	local field = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Field")
	local throwLine = field and field:FindFirstChild("ThrowLine")
	return throwLine and throwLine:FindFirstChild("ThrowZone")
end

local function inThrowZone(position: Vector3, p: number): boolean
	local result = throwZone()
	if not result then return false end
	local localPoint = result.CFrame:PointToObjectSpace(position)
	local vector = result.Size / 2 + Vector3.one * p
	return math.abs(localPoint.X) <= vector.X
		and math.abs(localPoint.Y) <= vector.Y
		and math.abs(localPoint.Z) <= vector.Z
end

local function facedRoot(): CFrame
	local position = humanoidRootPart.Position
	return CFrame.lookAt(position, position + MapConfig.FieldDirection)
end

local function aimCFrame()
	return facedRoot() * cframe
end

local function alive(): boolean
	return humanoid ~= nil
		and humanoid.Health > 0
		and humanoidRootPart ~= nil
		and character ~= nil
		and character.Parent ~= nil
end

local currentAnimate
local function holdPose(flag: boolean)
	if flag then
		local currentCharacter, currentHumanoid = character, humanoid
		if currentAnimate or not currentCharacter or not currentHumanoid then return end
		local animate = currentCharacter:FindFirstChild("Animate")
		if animate and animate:IsA("LocalScript") and not animate.Disabled then
			animate.Disabled = true
			currentAnimate = animate
		end
		local animator = currentHumanoid:FindFirstChildOfClass("Animator")
		if animator then
			for _, playingAnimationTrack in ipairs(animator:GetPlayingAnimationTracks()) do
				playingAnimationTrack:Stop(0.12)
			end
		end
	else
		local previousAnimate = currentAnimate
		currentAnimate = nil
		if previousAnimate and previousAnimate.Parent and humanoid and humanoid.Health > 0 then
			previousAnimate.Disabled = false
		end
	end
end

local function freeze()
	local currentHumanoid = humanoid
	if not currentHumanoid then return end
	holdPose(true)
	if not v5 then
		v5 = {
			ws = if currentHumanoid.WalkSpeed > 0 then currentHumanoid.WalkSpeed else MovementConfig.WalkSpeed,
			jp = if currentHumanoid.JumpPower > 0 then currentHumanoid.JumpPower else 50,
			jh = if currentHumanoid.JumpHeight > 0 then currentHumanoid.JumpHeight else 7.2,
		}
	end
	currentHumanoid.WalkSpeed = 0
	currentHumanoid.JumpPower = 0
	currentHumanoid.JumpHeight = 0
	currentHumanoid.AutoRotate = false
end

local function unfreeze()
	local currentHumanoid = humanoid
	local v = v5
	v5 = nil
	holdPose(false)
	if not currentHumanoid or currentHumanoid.Health <= 0 then return end
	if LocalPlayer:GetAttribute("IsThrowing") ~= true then
		currentHumanoid.WalkSpeed = if v then v.ws else MovementConfig.WalkSpeed
		currentHumanoid.JumpPower = if v then v.jp else 50
		currentHumanoid.JumpHeight = if v then v.jh else 7.2
	end
	currentHumanoid.AutoRotate = true
end

local v9
local v10
local SpearHandling = Remotes:FindFirstChild("SpearHandling")
local function stowCarry()
	v9, v10 = nil, nil
	LocalPlayer:SetAttribute("CarryFreshCatch", nil)
	local localPlayerCarriedPetUid = LocalPlayer:GetAttribute("CarriedPetUid")
	if type(localPlayerCarriedPetUid) == "string" and localPlayerCarriedPetUid ~= "" then
		carriedPetUid = localPlayerCarriedPetUid
	else
		carriedPetUid = nil
	end
	if carriedPetUid then CarryPet:FireServer(nil) end
end

local function restoreCarry(p: string?, p2)
	carriedPetUid = nil
	local v = p or v9
	local v11 = p2 or v10
	v9, v10 = nil, nil

	task.spawn(function()
		local childName = v
		if not childName and type(v11) == "table" and type(v11.Hatch) == "table" and not v11.Hatch.Preview then
			local startTime = os.clock()
			while os.clock() - startTime < 4 and not v11.Hatch.InstanceId do
				task.wait(0.1)
			end
			childName = v11.Hatch.InstanceId
		end
		if type(childName) == "string" then
			local petInventory = LocalPlayer:FindFirstChild("PetInventory")
				or LocalPlayer:WaitForChild("PetInventory", 5)
			local v12 = petInventory
				and (petInventory:FindFirstChild(childName) or petInventory:WaitForChild(childName, 4))
			if v12 then
				LocalPlayer:SetAttribute("CarryFreshCatch", nil)
				if LocalPlayer:GetAttribute("IsThrowing") == true or throwMode ~= "idle" then
					return
				end
				if LocalPlayer:GetAttribute("CarriedPetUid") ~= childName then
					CarryPet:FireServer(childName)
				end
				return
			end
		end
		LocalPlayer:SetAttribute("CarryFreshCatch", nil)

		task.wait(0.4)
		local currentCharacter = character
		if throwMode ~= "idle" or not currentCharacter or not currentCharacter.Parent then
			return
		end
		if currentCharacter:GetAttribute("SpearDrawn") == true then return end
		local carriedPetUid = LocalPlayer:GetAttribute("CarriedPetUid")
		if type(carriedPetUid) == "string" and carriedPetUid ~= "" then
			CarryPet:FireServer(nil)
			task.wait(0.15)
		end
		if SpearHandling then SpearHandling:FireServer("Draw") end
	end)
end

local function enterAim(flag: boolean)
	if not alive() then
		return
	end
	throwMode = "aiming"

	humanoid.AutoRotate = false
	holdPose(true)
	startReady()
	if flag then
		cframe3 = nil
	else
		v3 = {
			look = CurrentCamera.CFrame.LookVector,
			distance = math.clamp((CurrentCamera.CFrame.Position - CurrentCamera.Focus.Position).Magnitude, 8, 30),
		}
		cframe3 = CurrentCamera.CFrame
		lastTime2 = os.clock()
	end

	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	PowerMeter.Show()
	MeterStart:FireServer()
end

local v11 = { asking = false, tap = false, flying = false, no = nil }
function v11.held(): boolean
	local currentCharacter = character
	return currentCharacter ~= nil
		and LocalPlayer:GetAttribute("VoidArmed") == true
		and currentCharacter:GetAttribute("SpearId") == "Void_Spear"
		and currentCharacter:FindFirstChild("EquippedSpear") ~= nil
end
function v11.wanted(): boolean
	return LocalPlayer:GetAttribute("VoidWanted") == true
		and (tonumber(LocalPlayer:GetAttribute("LuckCharges")) or 0) > 0
end
function v11.coming()
	return (LocalPlayer:GetAttribute("VoidArmed") == true or v11.wanted()) and not v11.held()
end
function v11.drop(p: string?)
	v11.tap, v11.no = false, nil
	if LocalPlayer:GetAttribute("VoidWanted") ~= nil then
		LocalPlayer:SetAttribute("VoidWanted", nil)
	end
	if p then NoticeBanner.Show("VOID SPEAR NOT USED", p, "warn", 2.8) end
end

function v11.take(count: number, seconds: number)
	local voidSpear = Remotes:FindFirstChild("VoidSpear")
	local endTime = os.clock() + seconds
	local endTime3 = 0
	while voidSpear and os.clock() < endTime and count == count2 and alive() do
		if v11.held() then return true end
		if v11.no then
			v11.drop(v11.no)
			return false
		end
		if not v11.coming() then return false end
		if LocalPlayer:GetAttribute("VoidArmed") ~= true and not v11.flying and endTime3 <= os.clock() then
			v11.flying = true
			endTime3 = os.clock() + 0.25
			task.spawn(function()
				local success, result = pcall(function() return voidSpear:InvokeServer("Use") end)
				v11.flying = false
				if success and type(result) == "table" and not result.ok and result.Final then
					v11.no = tostring(result.reason)
				end
			end)
		end
		task.wait()
	end
	return v11.held()
end
function v11.chase()
	if v11.asking or throwMode ~= "aiming" then return end
	v11.asking = true
	task.spawn(function()
		local thisCount = count2
		local result = v11.take(thisCount, 8)
		if result then task.wait(0.2) end
		v11.asking = false
		if thisCount ~= count2 or throwMode ~= "aiming" then
			v11.tap = false
		elseif result then
			if v11.tap then
				v11.tap = false
				v11.fire()
			end
		elseif v11.coming() then
			v11.drop("The server didn't answer in time. You still have it")
		end
	end)
end

local function exitAim()
	if throwMode ~= "aiming" then return end
	v11.drop()
	releaseSlot()
	fn2(false)
	LocalPlayer:SetAttribute("ThrowMusicOn", nil)
	HuntLive.Aim(false)

	if LocalPlayer:GetAttribute("VoidArmed") == true or v11.flying then
		local voidSpear = ReplicatedStorage:FindFirstChild("Remotes")
			and ReplicatedStorage.Remotes:FindFirstChild("VoidSpear")
		if voidSpear then
			task.spawn(function() pcall(function() voidSpear:InvokeServer("Disarm") end) end)
		end
	end
	PowerMeter.SetForced(TwinsThrow.ForcedPerfect(character))
	count2 += 1
	throwMode = "idle"
	v2 = nil
	PowerMeter.Hide()
	stopReady(true, 0.25)
	dimCosmetics(false)
	unfreeze()
	debounce3 = false
	CinematicOverlay.Fade(nil, 0, 0.15, true)
	CinematicOverlay.Bars(false, 0.25)
	CinematicOverlay.SetHudHidden(false)
	restoreCarry()
	endTime = os.clock() + 1
	if humanoid then humanoid.AutoRotate = true end

	local cframe = CurrentCamera.CFrame
	local sum = MapConfig.FieldDirection + Vector3.new(0, -0.3, 0)
	local distance = v3 and v3.distance or 12
	local startTime = os.clock()
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if throwMode == "aiming" or not humanoidRootPart then
			renderSteppedConnection:Disconnect()
			return
		end
		local alpha = ease((os.clock() - startTime) / 0.3)
		local target = humanoidRootPart.Position + Vector3.new(0, 1.5, 0)
		local cframe5 = CFrame.lookAt(target - sum * distance, target)
		CurrentCamera.CFrame = cframe:Lerp(cframe5, alpha)
		if alpha >= 1 then
			renderSteppedConnection:Disconnect()
			handBackCamera(distance, 3)
		end
	end)
end

local cancelAim = Instance.new("BindableFunction")
cancelAim.Name = "CancelAim"
function cancelAim.OnInvoke(): boolean
	if throwMode ~= "aiming" then return false end
	local result = throwZone()
	local currentHumanoidRootPart = humanoidRootPart
	if result and currentHumanoidRootPart and character then
		local localPoint = result.CFrame:PointToObjectSpace(currentHumanoidRootPart.Position)
		local localVector = result.CFrame:VectorToObjectSpace(-MapConfig.FieldDirection)
		local z = (localVector.Z >= 0 and 1 or -1) * (result.Size.Z / 2 + 4.5)
		local worldPoint = result.CFrame:PointToWorldSpace(Vector3.new(localPoint.X, localPoint.Y, z))
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = { character, result }
		local raycastResult = Workspace:Raycast(
			worldPoint + Vector3.new(0, 6, 0),
			Vector3.new(0, -20, 0),
			raycastParams
		)
		if raycastResult and humanoid then
			local vector3 = Vector3.new(
				worldPoint.X,
				raycastResult.Position.Y + humanoid.HipHeight + currentHumanoidRootPart.Size.Y / 2 + 0.05,
				worldPoint.Z
			)
			currentHumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
			character:PivotTo(CFrame.lookAt(vector3, vector3 + MapConfig.FieldDirection))
		end
	end
	exitAim()
	return true
end
cancelAim.Parent = script

local lastTime5 = 0
local function startEntry()
	if not alive() or throwMode ~= "idle" or debounce3 then
		return
	end

	if ReplicatedStorage:GetAttribute("EventThrowLock") == true then
		if os.clock() - lastTime5 > 3 then
			lastTime5 = os.clock()
			ThrowUI.FlashHint("Throwing is closed - the live event is about to begin")
		end
		return
	end
	endTime2 = 0
	count2 += 1
	local thisCount = count2
	flag = false
	debounce3 = true
	flag2 = false
	throwMode = "entering"

	pcall(function() require(ReplicatedStorage.Shared.MenuMotion).CloseAll() end)
	v2 = nil
	SpearHandlingBridge.ActivityStart("throw")
	freeze()
	local currentHumanoidRootPart = humanoidRootPart
	currentHumanoidRootPart.AssemblyLinearVelocity = Vector3.new(
		0,
		math.min(currentHumanoidRootPart.AssemblyLinearVelocity.Y, 0),
		0
	)
	v3 = {
		look = CurrentCamera.CFrame.LookVector,
		distance = math.clamp((CurrentCamera.CFrame.Position - CurrentCamera.Focus.Position).Magnitude, 8, 30),
	}
	ThrowUI.HideControls()
	stowCarry()
	local result = throwZone()
	local x = if result then result.CFrame:PointToObjectSpace(currentHumanoidRootPart.Position).X else nil
	local cframe
	local done = false
	task.spawn(function()
		cframe = claimSlot(x)
		done = true
	end)
	CinematicOverlay.Fade(nil, 1, 0.12)
	local endTime = os.clock() + 0.5
	while not done and os.clock() < endTime do
		task.wait()
	end
	if thisCount ~= count2 or not alive() then
		CinematicOverlay.Fade(nil, 0, 0.15, true)
		return
	end

	if not cframe then
		for _ = 1, 3 do
			task.wait(0.25)
			if thisCount ~= count2 or not alive() then
				CinematicOverlay.Fade(nil, 0, 0.15, true)
				return
			end
			local done2 = false
			local claimSlot2
			task.spawn(function()
				claimSlot2 = claimSlot(x)
				done2 = true
			end)
			local endTime3 = os.clock() + 0.7
			while not done2 and os.clock() < endTime3 do
				task.wait()
			end
			if thisCount ~= count2 then return end
			cframe = claimSlot2
			if cframe then
				break
			end
		end
	end

	if not cframe then
		CinematicOverlay.Fade(nil, 0, 0.15, true)
		throwMode = "aiming"
		exitAim()
		return
	end
	if cframe then
		character:PivotTo(cframe)
		currentHumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
		currentHumanoidRootPart.AssemblyAngularVelocity = Vector3.zero
	end

	if v11.wanted() then
		if v11.take(thisCount, 1.4) then task.wait(0.14) end
		if thisCount ~= count2 or not alive() then
			CinematicOverlay.Fade(nil, 0, 0.15, true)
			return
		end
	end
	CinematicOverlay.Fade(nil, 0, 0.22, true)

	currentHumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	CinematicOverlay.Bars(true, 0.35)
	CinematicOverlay.SetHudHidden(true)
	CineHud.HideAll()
	LocalPlayer:SetAttribute("ThrowMusicOn", true)
	HuntLive.Aim(true)
	throwMode = "aiming"
	if fn3(nil, thisCount) then return end

	cframe3 = CurrentCamera.CFrame
	lastTime2 = os.clock()
	startReady()
	task.wait(0.35)
	if thisCount ~= count2 or throwMode ~= "aiming" or not alive() then
		return
	end
	CinematicOverlay.Bars(false, 0.4)
	PowerMeter.Show()
	MeterStart:FireServer()
end

local function aimSway(): CFrame
	local v = false
	pcall(function() v = UserSettings():GetService("UserGameSettings").ReducedMotion end)
	if not v then
		local success, result = pcall(function()
			return game:GetService("GuiService").ReducedMotionEnabled
		end)
		v = success and result == true
	end
	if v then return CFrame.new() end

	local now = os.clock()
	local x = math.sin(now * 0.61) * 0.1 + math.sin(now * 1.37 + 1.3) * 0.035
	local y = math.sin(now * 0.83 + 0.7) * 0.08 + math.sin(now * 1.71 + 2.1) * 0.025
	local v12 = math.rad(math.sin(now * 0.47 + 0.4) * 0.65 + math.sin(now * 1.13 + 1.9) * 0.15)
	local v13 = math.rad(math.sin(now * 0.71 + 2.6) * 0.45)
	return CFrame.new(x, y, 0) * CFrame.fromEulerAnglesYXZ(v13, v12, 0)
end

local v12 = false
fn = function(flag: boolean)
	v12 = flag
end

local aimWindAmbience = Instance.new("Sound")
aimWindAmbience.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
aimWindAmbience.Name = "AimWindAmbience"
aimWindAmbience.SoundId = "rbxassetid://9113286782"
aimWindAmbience.Looped = true
aimWindAmbience.Volume = 0
aimWindAmbience.PlaybackSpeed = 0.9
aimWindAmbience.Parent = game:GetService("SoundService")
local aimWindAmbience2 = aimWindAmbience
task.spawn(function()
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({ aimWindAmbience }) end)
end)

local function rewardOnScreen(): boolean
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local hatchCineGui = playerGui and playerGui:FindFirstChild("HatchCineGui")
	return hatchCineGui ~= nil and hatchCineGui:FindFirstChild("RevealCard") ~= nil
end
RunService.Heartbeat:Connect(function(dt)
	local v = v12 and debounce4 and throwMode == "aiming" and not rewardOnScreen()
	local aimWindAmbience = aimWindAmbience2
	if not v and not aimWindAmbience.IsPlaying then return end

	local v13 = if v then 0.22 else 0
	aimWindAmbience.Volume += (v13 - aimWindAmbience.Volume) * math.min(1, dt * (v and 7 or 5))
	if v and not aimWindAmbience.IsPlaying then
		aimWindAmbience.TimePosition = math.random() * 4
		aimWindAmbience:Play()
	end
	if not v and aimWindAmbience.IsPlaying and aimWindAmbience.Volume < 0.004 then
		aimWindAmbience.Volume = 0
		aimWindAmbience:Stop()
	end
end)

RunService:BindToRenderStep("SpearAimCamera", Enum.RenderPriority.Camera.Value + 2, function()
	if throwMode ~= "aiming" or not humanoidRootPart then return end

	if debounce4 and character then
		local currentReadyTrack = lastReadyTrack
		if currentReadyTrack and not currentReadyTrack.IsPlaying and not flag3 then
			currentReadyTrack:Play(0.25, 1, 1)
		end
		local v, rightHand = gripOf(character)
		if v and rightHand and v.Part0 ~= rightHand and not dict2[v] and not flag3 then
			glideGrip(character, true, 0.25)
		end

		local twinsFlourish = loaded.TwinsFlourish
		if
			twinsFlourish
			and currentReadyTrack == loaded.TwinsReady
			and not flag3
			and os.clock() >= v6
			and not twinsFlourish.IsPlaying
			and not rewardOnScreen()
		then
			v6 = os.clock() + 7 + math.random() * 5
			twinsFlourish:Play(0.3, 1, 1)
		end

		local now = os.clock()
		local elapsed = math.min(now - lastTime3, 0.1)
		if v7 and now >= v7 then
			v7 = nil
			local flourish = loaded.Flourish
			if flourish and currentReadyTrack == loaded.Ready and not rewardOnScreen() then
				flourish:Play(0.15, 1, 1)
			end
		end
		local charge = loaded.Charge
		if charge and currentReadyTrack == loaded.Ready and not flag3 then
			local isPlaying = loaded.Flourish ~= nil and loaded.Flourish.IsPlaying
			local clamped
			if PowerMeter.IsActive() then
				clamped = math.clamp(PowerMeter.Value() / ThrowConfig.MeterMax, 0, 1)
			else
				clamped = 0
			end
			local v13 = if isPlaying then 0 else clamped ^ 1.4 * 0.75
			sum += (v13 - sum) * math.min(1, elapsed * 6)
			if not charge.IsPlaying then charge:Play(0.2, 0.001, 1) end

			charge:AdjustWeight(math.max(0.001, sum / math.max(0.05, 1 - sum)), 0.05)
		end
		lastTime3 = now
	end
	local facedRoot2 = facedRoot()
	local cframe = humanoidRootPart.CFrame
	humanoidRootPart.CFrame = cframe:Lerp(CFrame.new(cframe.Position) * facedRoot2.Rotation, 0.25)
	if flag3 and throwPrep then
		local instance = heldSpear()
		local spearHandle = instance and instance:FindFirstChild("SpearHandle")
		local cframe5, v = throwPrep:Step(
			os.clock() - lastTime4,
			aimCFrame(),
			if spearHandle then spearHandle.Position else nil
		)
		CurrentCamera.CFrame = cframe5
		CurrentCamera.FieldOfView = 70 + v
		return
	end
	local cframe5 = aimCFrame() * aimSway()
	if cframe3 then
		local alpha = ease((os.clock() - lastTime2) / 0.5)
		CurrentCamera.CFrame = cframe3:Lerp(cframe5, alpha)
		if alpha >= 1 then cframe3 = nil end
	else
		CurrentCamera.CFrame = cframe5
	end
end)

fn3 = function(cframe: CFrame?, count: number): boolean
	if debounce4 or not (loaded.Prep and readyUsable() and humanoidRootPart and character) then
		return false
	end
	local prep = loaded.Prep
	debounce4 = true
	fn(true)
	lastReadyTrack = readyTrack()
	sum = 0
	flag3 = true
	v6 = os.clock() + ThrowPrep.DURATION + 5 + math.random() * 3
	lastTime4 = os.clock()
	throwPrep = ThrowPrep.new(cframe, humanoidRootPart, character, MapConfig.FieldDirection, aimCFrame())
	dimSpearFx(true)
	fn2(true)
	prep:Play(0.15, 1, 1)
	local done = false
	local done2 = false
	local done3 = false
	local function live()
		return count == count2 and throwMode == "aiming" and debounce4 and alive()
	end
	table.clear(list2)
	local function cue(p: string)
		if not live() or not flag3 then
			return
		end
		local result = ThrowSfx.Play(p)
		if result then table.insert(list2, result) end
	end
	local function grab()
		if done or not live() then
			return
		end
		done = true
		cue("Draw")
		glideGrip(character, true, 0.08)
	end

	local success, result = pcall(function()
		return require(ReplicatedStorage.Shared.SpearHandlingConfig).IsHeavy(character:GetAttribute("SpearId"))
	end)
	if not success or not result then
		table.insert(connections2, prep:GetMarkerReachedSignal("Twirl"):Connect(function()
			cue("Flourish")
		end))
		table.insert(connections2, prep:GetMarkerReachedSignal("Catch"):Connect(function()
			cue("Catch")
		end))
	end
	local function showMeter()
		if done2 or not live() then
			return
		end
		done2 = true
		CinematicOverlay.Bars(false, 0.45)
		CineHud.HideAll()
		PowerMeter.Show(true)
		MeterStart:FireServer()
		if endTime2 == math.huge then endTime2 = os.clock() + 0.8 end
	end
	local function finish()
		if done3 then return end
		done3 = true
		if not live() then
			return
		end
		grab()
		showMeter()
		flag3 = false
		throwPrep = nil
		CurrentCamera.FieldOfView = 70
		local readyTrack2 = readyTrack()
		if readyTrack2 and not readyTrack2.IsPlaying then readyTrack2:Play(0.15, 1, 1) end
		prep:Stop(0.18)
	end

	if twinsEquipped() then
		task.delay(1, function()
			local v = if live() and flag3 and not done3 then readyTrack() else nil
			if v then
				v:Play(0, 1, 1)
				prep:Stop(0)
			end
		end)
		task.delay(ThrowPrep.METER_AT, showMeter)
	end
	table.insert(connections2, prep:GetMarkerReachedSignal("Grab"):Connect(grab))
	table.insert(connections2, prep:GetMarkerReachedSignal("Set"):Connect(showMeter))
	table.insert(connections2, prep:GetMarkerReachedSignal("End"):Connect(finish))
	task.delay(ThrowPrep.GRAB_AT + 0.1, grab)
	task.delay(ThrowPrep.METER_AT + 0.12, showMeter)
	task.delay(ThrowPrep.DURATION + 0.06, finish)
	return true
end

local function lockMovement()
	if not humanoid then return end
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0
	humanoid.AutoRotate = false
end

local function unlockMovementLocal()
	if not humanoid then return end
	humanoid.WalkSpeed = MovementConfig.WalkSpeed
	humanoid.AutoRotate = true
end

local function streamAround(position: Vector3, seconds: number)
	if not Workspace.StreamingEnabled then return end
	local done = false
	task.spawn(function()
		pcall(function() LocalPlayer:RequestStreamAroundAsync(position, seconds) end)
		done = true
	end)
	local endTime = os.clock() + seconds
	while not done and os.clock() < endTime do
		task.wait()
	end
end

local function continueOnLine(instanceId: string?): boolean
	if not alive() or throwMode ~= "idle" or debounce3 or not heldSpear() then
		return false
	end
	if LocalPlayer:GetAttribute("IsThrowing") == true or LocalPlayer:GetAttribute("IsTraining") == true then
		return false
	end
	if backpackState() then
		return false
	end
	local result = throwZone()
	local currentHumanoidRootPart = humanoidRootPart
	if not result or currentHumanoidRootPart.Anchored then return false end

	local computed2 = (if v8 then ThrowSlotSpot.Compute(v8, character) else nil)
		or claimSlot(result.CFrame:PointToObjectSpace(currentHumanoidRootPart.Position).X)
	if not computed2 then return false end
	computed = computed2
	local position = computed2.Position
	if not inThrowZone(position, 0) then return false end
	count2 += 1
	flag = false
	endTime2 = math.huge
	debounce3 = true
	flag2 = false
	v2 = nil
	freeze()

	character:PivotTo(CFrame.lookAt(position, position + MapConfig.FieldDirection))
	currentHumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
	currentHumanoidRootPart.AssemblyAngularVelocity = Vector3.zero
	v9 = instanceId or v9
	ThrowUI.HideControls()
	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	CurrentCamera.CFrame = aimCFrame()
	cframe3 = nil
	CinematicOverlay.Bars(true, 0)
	CinematicOverlay.SetHudHidden(true)
	CineHud.HideAll()
	LocalPlayer:SetAttribute("ThrowMusicOn", true)
	throwMode = "aiming"
	HuntLive.Rearm()

	if not loaded.Prep or not readyUsable() then
		startReady()
	end
	return true
end

local function whiteReturn(data, _: boolean?)
	throwMode = "returning"

	if type(data) == "table" and type(data.Hatch) == "table" and not data.Hatch.Preview then
		v10 = data
		LocalPlayer:SetAttribute("CarryFreshCatch", true)
	end
	dimCosmetics(false)
	local lastCount = count2
	local startTime = os.clock()
	PowerMeter.Hide(0)
	ThrowUI.HideResult()
	ThrowUI.HideCounter()
	WorldAnnouncer.Clear(0)
	FlightAudio.Stop(0)
	SplitFX.Cleanup(false)
	EggShowcase.Cancel()
	HatchCine.Cancel()
	SkyCycle.Stop()

	local text = ClaimPrompt.PeekChoice() == "continue" and "line" or "plot"
	local plot = if text == "plot" then PlotSpot.PlotOf(LocalPlayer.UserId) else nil
	local v13 = plot and PlotSpot.Return(plot) or nil

	if ReplicatedStorage:GetAttribute("EventThrowLock") == true then
		local spawnLocation
		pcall(function()
			spawnLocation = Workspace.Map.Lobby:FindFirstChildWhichIsA("SpawnLocation")
		end)
		if spawnLocation then
			v13 = spawnLocation.CFrame * CFrame.new(0, spawnLocation.Size.Y / 2 + 3.2, 0)
			text = "plot"
		end
	end
	if not v13 then text = "line" end
	if alive() then
		local position = if v13 then v13.Position else humanoidRootPart.Position
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = { character }
		local hasRaycastResult = Workspace:Raycast(
			position + Vector3.new(0, 6, 0),
			Vector3.new(0, -40, 0),
			raycastParams
		) ~= nil
		if not hasRaycastResult then streamAround(position, 1.5) end
	end
	if lastCount ~= count2 then return end
	ThrowReturn:FireServer(text)
	if alive() then
		local cframe = v13 or ThrowReturnSpot.Compute(character)
		if cframe then
			character:PivotTo(cframe)
			local currentHumanoidRootPart = humanoidRootPart
			currentHumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
			currentHumanoidRootPart.AssemblyAngularVelocity = Vector3.zero
		end
	end

	handBackCamera(v3 and v3.distance or 14, 6, if v13 then v13.LookVector else nil)
	CinematicOverlay.Bars(false, 0)

	local sum = (data.ReleaseAt or 0) + (data.Duration or 0) + (data.HoldTime or 0) + (data.ReturnTime or 0)
	local endTime = os.clock() + 0.25
	while
		LocalPlayer:GetAttribute("IsThrowing") == true
		and (Workspace:GetServerTimeNow() < sum + 0.5 or os.clock() - startTime < 3)
		and lastCount == count2
		and os.clock() - startTime < 5
	do
		if endTime <= os.clock() then
			endTime = os.clock() + 0.25
			ThrowReturn:FireServer(text)
		end
		task.wait()
	end
	if lastCount ~= count2 then return end
	if LocalPlayer:GetAttribute("IsThrowing") == true then
		task.spawn(function()
			local startTime = os.clock()
			while LocalPlayer:GetAttribute("IsThrowing") == true and os.clock() - startTime < 70 do
				ThrowReturn:FireServer(text)
				task.wait(0.5)
			end
		end)
	end
	v = os.clock() + ThrowConfig.Cooldown + 0.05

	local currentHumanoidRootPart = humanoidRootPart
	local endTime3 = os.clock() + 0.6
	while
		currentHumanoidRootPart
		and currentHumanoidRootPart.Anchored
		and os.clock() < endTime3
		and lastCount == count2
	do
		task.wait()
	end
	if lastCount ~= count2 then return end

	if ClaimPrompt.PeekChoice() == "continue" then
		local endTime4 = os.clock() + 0.8
		while not heldSpear() and os.clock() < endTime4 and lastCount == count2 do
			task.wait()
		end
		if lastCount ~= count2 then return end
	end
	if currentHumanoidRootPart and humanoid and not currentHumanoidRootPart.Anchored and humanoid.Health > 0 then
		currentHumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
		currentHumanoidRootPart.AssemblyAngularVelocity = Vector3.zero
		humanoid:ChangeState(Enum.HumanoidStateType.Running)
	end
	debounce = false
	currentState = nil
	debounce2 = false
	spearHandleCFrame = nil
	unfreeze()
	CinematicOverlay.SetHudHidden(false)
	debounce3 = false
	throwMode = "idle"
	local instanceId = data.Hatch and data.Hatch.InstanceId or nil

	local result = ClaimPrompt.TakeChoice()

	LocalPlayer:SetAttribute("LastClaimChoice", result == "continue" and "continue" or "claim")
	LocalPlayer:SetAttribute("LastClaimAt", workspace:GetServerTimeNow())
	local v14 = result == "continue"
		and ReplicatedStorage:GetAttribute("EventThrowLock") ~= true
		and continueOnLine(instanceId)
	if v14 then
		lastCount = count2
	else
		restoreCarry(instanceId, data)
		releaseSlot()
	end

	if v14 and v11.wanted() and v11.take(lastCount, 1.4) then task.wait(0.14) end
	if data.VoidKept then
		task.delay(
			0.9,
			function()
				NoticeBanner.Show(
					"YOU STILL HAVE YOUR VOID SPEAR",
					"It isn't used up while the World Egg Hunt is in this world",
					"info",
					4
				)
			end
		)
	end
	task.wait(math.max(0, 0.12 - (os.clock() - startTime)))
	if lastCount ~= count2 then return end

	CinematicOverlay.Fade(nil, 0, 0.32, if v14 then true else nil)
	if v14 then
		if lastCount ~= count2 or throwMode ~= "aiming" or not alive() then
			endTime2 = 0
			return
		end

		if fn3(nil, lastCount) then return end
		if not debounce4 then startReady() end
		CinematicOverlay.Bars(false, 0.4)
		PowerMeter.Show()
		MeterStart:FireServer()
		endTime2 = os.clock() + 0.8
	end
end

local fn4
local function finishWhiteReturn(p, flag: boolean?)
	local success, result = pcall(whiteReturn, p, flag)
	if success then return end
	warn("[ThrowController] the way back failed:", result)
	if fn4 then
		fn4("return")
	else
		CinematicOverlay.Reset()
		throwMode = "idle"
		debounce3 = false
	end
end

for _, attributeName in ipairs({ "VoidWanted", "ThrowMeterActive" }) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(function()
		if LocalPlayer:GetAttribute("ThrowMeterActive") == true and v11.coming() then
			v11.chase()
		end
	end)
end
local v13

local function startOwnFlight()
	if debounce2 or not currentState or not debounce then return end
	debounce2 = true
	local currentState2 = currentState
	local zoneAtDistance = ZoneConfig.GetZoneAtDistance(currentState2.Distance)
	PowerMeter.Hide(0.3)

	local warp = SplitFX.NewWarp(lastTime)

	if not currentState2._prepared then
		currentState2._prepared = true
		local success, result = pcall(HatchCine.Prepare, currentState2)
		if not success then warn("[ThrowController] egg strike prepare failed:", result) end
	end

	local twins = currentState2.Twins == true
	local heldCFrame = spearHandleCFrame
	if twins and spearHandleCFrame and cframe2 then
		heldCFrame = spearHandleCFrame:Lerp(cframe2, 0.5)
	end
	local spearFlight = SpearFlight.new(currentState2, {
		getTime = function() return warp:get() end,
		heldCFrame = heldCFrame,
		showTrail = false,
		hideUntil = if twins then TwinsThrow.FusionTime(currentState2.Duration) else nil,

		encounter = not currentState2.Split and not currentState2.Quick,
	})
	if twins then
		local success, result = pcall(TwinsThrow.Attach, spearFlight, currentState2, {
			own = true,
			heldR = spearHandleCFrame,
			heldL = cframe2,
		})
		if not success then
			warn("[ThrowController] twins fusion failed:", result)
			spearFlight:Reveal()
		end
	end
	FlightAudio.Start(spearFlight)
	if currentState2.Split then SplitFX.Start(spearFlight, currentState2, warp) end
	SkyCycle.Begin()
	local lastZoneAtDistance

	local eventConnection = WorldAnnouncer.Crossed.Event:Connect(function(p)
		if spearFlight.landed then return end
		spearFlight:Pulse(p and p.Accent or nil)
	end)

	if Workspace.StreamingEnabled and currentState2.Ground then
		task.spawn(function()
			pcall(function() LocalPlayer:RequestStreamAroundAsync(currentState2.Ground, 8) end)
		end)
	end

	local done = false
	local function startWhite()
		if done then return end
		done = true
		CinematicOverlay.Fade(CinematicOverlay.WHITE, 1, 0.25, true)
	end
	ThrowUI.ShowCounter(0)
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if spearFlight.landed then return end
		local zToDistance = math.clamp(MapConfig.ZToDistance(spearFlight:GetTipPosition().Z), 0, currentState2.Distance)
		ThrowUI.ShowCounter(
			zToDistance,
			zToDistance / math.max(1, currentState2.Distance),
			(tonumber(currentState2.WorldLuck) or 1) * (tonumber(currentState2.Luck) or 1)
		)
		SkyCycle.Update(zToDistance)

		local zoneAtDistance = ZoneConfig.GetZoneAtDistance(zToDistance)

		if
			zoneAtDistance
			and zoneAtDistance ~= lastZoneAtDistance
			and (lastZoneAtDistance ~= nil or spearFlight:GetFlightTime() > 0.5)
		then
			lastZoneAtDistance = zoneAtDistance
			WorldAnnouncer.Enter(zoneAtDistance)
		end
	end)
	ThrowCamera.SnappyLaunch = kind == "signature"
	ThrowCamera.Play(spearFlight, currentState2, {
		getReturnCFrame = function()
			return CurrentCamera.CFrame
		end,
		keepScriptable = function(): boolean
			return false
		end,
		onLanded = function()
			renderSteppedConnection:Disconnect()
			eventConnection:Disconnect()
			SkyCycle.Update(currentState2.Distance)

			if not tonumber(currentState2.CosmicAir) then
				if kind == "signature" then
					ThrowSfx.Play("Impact")
				else
					FlightAudio.Impact(currentState2.Distance)
				end
			end
			LocalPlayer:SetAttribute("ThrowMusicOn", nil)
			HatchCine.Impact(currentState2)

			local currentHumanoidRootPart = humanoidRootPart
			if currentHumanoidRootPart and Workspace.StreamingEnabled then
				task.spawn(function()
					pcall(function()
						LocalPlayer:RequestStreamAroundAsync(currentHumanoidRootPart.Position, 6)
					end)
				end)
			end
			ThrowUI.ShowResult(
				currentState2.Distance,
				zoneAtDistance and zoneAtDistance.DisplayName or "",
				zoneAtDistance and zoneAtDistance.Accent or nil,
				currentState2.Luck,
				currentState2.WorldLuck,
				currentState2.RollLuck
			)
		end,
		runHold = function(baseFov: number)
			local hatch = currentState2.Hatch
			local split = currentState2.Split
			CineHud.Hide()

			local function hideSpears()
				local instances = {}
				local effects = Workspace:FindFirstChild("Effects")
				local effect = effects and effects:FindFirstChild("FlyingSpear_" .. tostring(currentState2.ThrowId))
				if effect then table.insert(instances, effect) end
				local projectiles = Workspace:FindFirstChild("Projectiles")
				for _, instance in ipairs(projectiles and projectiles:GetChildren() or {}) do
					if instance:GetAttribute("ThrowId") == currentState2.ThrowId then
						table.insert(instances, instance)
					end
				end
				for _, instance in ipairs(instances) do
					for _, descendant in ipairs(instance:GetDescendants()) do
						if descendant:IsA("BasePart") then
							descendant.LocalTransparencyModifier = 1
						elseif
							descendant:IsA("ParticleEmitter")
							or descendant:IsA("Trail")
							or descendant:IsA("Beam")
							or descendant:IsA("Light")
							or descendant:IsA("Highlight")
						then
							descendant.Enabled = false
						end
					end
				end
			end

			if currentState2.Quick == true and not split and type(hatch) == "table" then
				ThrowUI.HideResult()
				SplitFX.Cleanup(false)
				hideSpears()
				task.delay(0.4, hideSpears)
				pcall(function() HatchSkip:FireServer() end)
				local success, result = pcall(function()
					require(script.Parent:WaitForChild("ThrowModules"):WaitForChild("QuickPreview")).Show(hatch)
				end)
				if not success then
					warn("[ThrowController] quick preview:", result)
					ClaimPrompt.SetChoice("continue")
				end
				return
			end
			if HatchCine.Uses(currentState2) then
				ThrowUI.HideResult()

				local landed = if split and SplitFX.CloneLanded then SplitFX.CloneLanded() else nil
				SplitFX.Cleanup(false)
				HatchCine.Play(currentState2, {
					baseFov = baseFov,
					worldId = zoneAtDistance and zoneAtDistance.Id or nil,
					hideSpears = hideSpears,
					splitSpears = landed,
					onCover = startWhite, coverLead = 0.25,
					onSkip = function() HatchSkip:FireServer() end,
				})
			elseif split or not hatch or not hatch.Cinematic then
				EggShowcase.Play({
					hatches = if split then split.Hatches elseif hatch then { hatch } else {},
					tierId = split and split.Tier or nil,
					ground = currentState2.Ground, forward = currentState2.Facing, baseFov = baseFov,
					worldId = zoneAtDistance and zoneAtDistance.Id or nil,
					onCovered = function()
						ThrowUI.HideResult()
						SplitFX.Cleanup(false)
						hideSpears()
						task.delay(0.4, hideSpears)
						task.delay(1.2, hideSpears)
					end,
					onCover = startWhite, coverLead = 0.25,
					onSkip = function() HatchSkip:FireServer() end,
				})
			elseif hatch and hatch.Cinematic then
				ThrowUI.HideResult()
				HatchCinematic2.Play(hatch, {
					ground = currentState2.Ground,
					forward = currentState2.Facing,
					baseFov = baseFov,
					onSkip = function() HatchSkip:FireServer() end,
					coverOutro = startWhite,
					worldId = zoneAtDistance and zoneAtDistance.Id or nil,
					holdForClaim = true,
				})
			end
		end,
		coverReturn = function()
			startWhite()

			local v = os.clock() + 0.25 + 0.2
			while not CinematicOverlay.IsCovered() and os.clock() < v do
				task.wait()
			end
		end,
		onReturnStart = function()
			attachLocal(nil)

			setHeldVisible(true)
			ThrowUI.HideResult()
		end,
		onDone = function()
			finishWhiteReturn(currentState2)
		end,
	})

	if kind == "signature" then ThrowCamera.Kick(6, 0.06, 6) end
	ThrowCamera.SetImpactStrength(if kind == "perfect" then 1.6 else 1)
end

local v14 = 0
local function onRelease(count3: number)
	if count3 ~= count or debounce or throwMode ~= "throwing" then return end
	dimSpearFx(false)
	fn2(false)
	if kind == "signature" then
		ThrowSfx.Play("Release")
		stopWindupSfx(0.16)
	end
	debounce = true
	lastTime = os.clock()
	local instance = heldSpear()
	local spearHandle = instance and instance:FindFirstChild("SpearHandle")
	spearHandleCFrame = spearHandle and spearHandle.CFrame or nil
	local equippedSpearL = character and character:FindFirstChild("EquippedSpearL")
	local spearHandle2 = equippedSpearL and equippedSpearL:FindFirstChild("SpearHandle")
	cframe2 = spearHandle2 and spearHandle2.CFrame or nil
	setHeldVisible(false)
	if v4 then
		local v = v4
		task.delay(0.06, function() v.Enabled = false end)
	end
	startOwnFlight()
end

local function fn5(options)
	local v = v13
	v13 = nil
	local thisCount = count
	if not v or not HuntLive.Can(options) or not alive() then
		if (options.ReleaseAt or 0) - Workspace:GetServerTimeNow() > 0.3 then
			stopWindupSfx(0.05)
			result = ThrowSfx.StartWindup(options.ReleaseAt - Workspace:GetServerTimeNow())
		end
		task.delay(
			math.max(0, (options.ReleaseAt or 0) - Workspace:GetServerTimeNow()),
			function() onRelease(thisCount) end
		)
		return
	end
	debounce2, debounce = true, true
	lastTime = os.clock()
	fn2(false)
	stopReady(true, 0.1)
	stopWindupSfx(0.05)
	PowerMeter.Hide(0.05)
	local currentHumanoidRootPart = humanoidRootPart
	local y = (humanoid and humanoid.HipHeight or 2) + currentHumanoidRootPart.Size.Y / 2
	LocalPlayer:SetAttribute("ThrowMusicOn", nil)
	pcall(function() require(ReplicatedStorage.Shared:WaitForChild("Sightings")).Landing(options) end)
	task.spawn(function()
		local choice = HuntLive.Play(options, {
			character = character,
			perfect = v.perfect,
			S0 = CFrame.new(
				currentHumanoidRootPart.Position.X,
				currentHumanoidRootPart.Position.Y - y,
				currentHumanoidRootPart.Position.Z
			),
		})
		if choice == nil or thisCount ~= count or not alive() then
			return
		end
		CinematicOverlay.Fade(CinematicOverlay.WHITE, 1, 0.02, true)
		task.wait(0.04)
		pcall(HuntLive.Finish)
		ClaimPrompt.SetChoice(choice)
		attachLocal(nil)
		setHeldVisible(true)
		finishWhiteReturn(options)
		if LocalPlayer:GetAttribute("HuntSceneFailed") == true then
			LocalPlayer:SetAttribute("HuntSceneFailed", nil)
			local hatch = type(options) == "table" and options.Hatch or nil
			if type(hatch) == "table" and type(hatch.Name) == "string" and not hatch.Preview then
				task.delay(
					0.8,
					function()
						NoticeBanner.Show("YOUR ANIMAL IS SAFE!", hatch.Name .. " is yours", "ok", 3)
					end
				)
			end
		end
	end)
end
local function stopMeterAndThrow()
	if LocalPlayer:GetAttribute("RealmPreview") or LocalPlayer:GetAttribute("InFarm") then return end
	if throwMode ~= "aiming" or not PowerMeter.IsActive() then return end
	if os.clock() < v then return end
	if not alive() or ThrowCamera.IsActive() then
		return
	end
	if not v8 and not inThrowZone(humanoidRootPart.Position, 0.5) then
		exitAim()
		ThrowUI.FlashHint("Stand on the throw line to throw")
		return
	end
	if v11.coming() then
		v11.tap = true
		v11.chase()
		return
	end
	local v15 = PowerMeter.Stop()

	if RunService:IsStudio() and LocalPlayer:GetAttribute("DebugPerfect") == true then
		v15 = ThrowConfig.MeterMax
	end

	local flag = character ~= nil and character:GetAttribute("SpearId") == "Void_Spear"
	local twinsEquipped2 = twinsEquipped()
	local autoPerfect = character ~= nil and WeaponStyle.AutoPerfect(character:GetAttribute("SpearId"))
	local perfect = v15 >= ThrowConfig.MeterMax
		and ThrowConfig.PerfectEnabled()
		and loaded.Perfect ~= nil
		and not flag
		and not twinsEquipped2
		and not autoPerfect
	local releaseTime = if perfect then ThrowConfig.PerfectReleaseTime else ThrowConfig.ReleaseTime

	local flag4 = not twinsEquipped2
		and not perfect
		and loaded.Void ~= nil
		and character ~= nil
		and character:GetAttribute("SpearId") == "Void_Spear"
		and not (debounce4 and loaded.ThrowReady ~= nil)
	local v16 = if flag4 then loaded.Void else loaded.Throw

	local isSpearId = not twinsEquipped2
		and not perfect
		and not flag4
		and character ~= nil
		and character:GetAttribute("SpearId") == CelestialThrow.SpearId
	local tracks = loaded
	if flag4 then
		tracks = table.clone(loaded)
		tracks.Throw = loaded.Void
	end

	local wants = HuntLive.Wants(character)
	local ready = not twinsEquipped2
		and debounce4
		and (not perfect or wants)
		and not flag4
		and not isSpearId
		and loaded.ThrowReady ~= nil

	local signature = if ready then loaded.Signature else nil
	kind = perfect and "perfect" or signature and "signature" or "other"
	if ready then
		tracks = { Throw = signature or loaded.ThrowReady }
	elseif debounce4 and not twinsEquipped2 then
		stopReady(true, 0.22)
	end
	throwMode = "throwing"
	count += 1
	local thisCount = count

	CineHud.Hide()
	dimCosmetics(true)
	debounce = false
	debounce2 = false
	currentState = nil
	ThrowUI.HideControls()
	lockMovement()
	ThrowRequest:FireServer(v15, if flag then true else nil)
	if flag then v11.drop() end

	task.delay(0.08, function()
		if thisCount == count and throwMode == "throwing" and PowerMeter.IsVisible() then
			PowerMeter.Hide(0.08)
		end
	end)
	if wants then
		v13 = { perfect = perfect }
		HuntLive.Press()

		ensureSwoosh()
		v14 = os.clock() + ThrowConfig.PreThrowTime + ThrowConfig.ReleaseTime
		if ready then
			debounce4 = false
			fn(false)
			if loaded.Ready then loaded.Ready:Stop(0.12) end
			stopSignatureStance(0.14);
			(signature or loaded.ThrowReady):Play(0.12, 1, 1)
		elseif twinsEquipped2 and loaded.TwinsThrow then
			debounce4 = false
			fn(false)
			if lastReadyTrack then lastReadyTrack:Stop(0.12) end
			lastReadyTrack = nil
			if loaded.TwinsFlourish then loaded.TwinsFlourish:Stop(0.12) end
			glideGrip(character, true, 0.12)
			loaded.TwinsThrow:Play(0.12, 1, 1)
		elseif v16 then
			v16:Play(0.12, 1, 1)
		end
		return
	end
	v13 = nil
	ensureSwoosh()
	local function heldHandle()
		local instance = heldSpear()
		return instance and instance:FindFirstChild("SpearHandle")
	end
	local function isHandedOff()
		return ThrowCamera.IsActive() or throwMode ~= "throwing" or thisCount ~= count
	end
	if perfect then
		PerfectThrow.Play({
			character = character,
			humanoid = humanoid,
			root = humanoidRootPart,
			fieldDirection = MapConfig.FieldDirection,
			aimCFrame = aimCFrame,
			heldHandle = heldHandle,
			isHandedOff = isHandedOff,
			track = loaded.Perfect,
			isSplit = function(): boolean return currentState ~= nil and currentState.Split ~= nil end,
		})

		task.delay(0.5, function()
			if thisCount == count and throwMode == "throwing" then PowerMeter.Hide(0.25) end
		end)
	elseif twinsEquipped2 then
		TwinsThrow.PlayCamera({
			character = character,
			root = humanoidRootPart,
			fieldDirection = MapConfig.FieldDirection,
			aimCFrame = aimCFrame,
			isHandedOff = isHandedOff,
			track = loaded.TwinsThrow,
			t0 = os.clock(),
		})
		task.delay(0.5, function()
			if thisCount == count and throwMode == "throwing" then PowerMeter.Hide(0.25) end
		end)
	elseif isSpearId then
		CelestialThrow.PlayCamera({
			character = character,
			root = humanoidRootPart,
			fieldDirection = MapConfig.FieldDirection,
			aimCFrame = aimCFrame,
			isHandedOff = isHandedOff,
			t0 = os.clock(),
		})
	else
		ThrowIntro.Play({
			character = character,
			root = humanoidRootPart,
			fieldDirection = MapConfig.FieldDirection,
			aimCFrame = aimCFrame,
			heldHandle = heldHandle,
			isHandedOff = isHandedOff,
			tracks = tracks,
			ready = ready,
			signature = signature ~= nil,
		})
	end
	local v17
	if twinsEquipped2 then
		v17 = ThrowConfig.TwinsReleaseTime
	elseif isSpearId then
		v17 = ThrowConfig.CelestialReleaseTime
	else
		v17 = ThrowConfig.PreThrowTime + releaseTime
	end
	v14 = os.clock() + v17

	if signature then
		stopWindupSfx(0.05)

		result = ThrowSfx.StartWindup(v17)

		local connections = {}
		local function cue(p: string)
			if thisCount == count and throwMode == "throwing" and not debounce then
				ThrowSfx.Play(p)
			end
		end
		table.insert(connections, signature:GetMarkerReachedSignal("Launch"):Connect(function()
			cue("Rotation")
		end))
		table.insert(connections, signature:GetMarkerReachedSignal("Air"):Connect(function()
			cue("Footplant")
		end))
		task.delay(v17 + 0.3, function()
			for _, connection in ipairs(connections) do
				connection:Disconnect()
			end
		end)
	elseif not twinsEquipped2 then
		local LAUNCH_PEAK = FlightAudio.LAUNCH_PEAK or 0.42
		local clamped = math.max(0, LAUNCH_PEAK - v17)
		task.delay(math.max(0, v17 - LAUNCH_PEAK), function()
			if thisCount == count and throwMode == "throwing" then
				pcall(FlightAudio.PlayLaunchMagic, clamped)
			end
		end)
	end

	if perfect and loaded.Perfect then
		loaded.Perfect:Play(0.08, 1, 1)
		task.delay(ThrowConfig.PerfectGrabTime + 0.05, function()
			if thisCount == count and throwMode == "throwing" and not debounce then
				attachLocal("Hand")
			end
		end)
	elseif isSpearId then
		if loaded.Celestial then
			loaded.Celestial:Play(0.1, 1, 1)
			CelestialThrow.StartThrowSfx(loaded.Celestial)
		end
		local rightHand = character:FindFirstChild("RightHand")
		local spearGrip = rightHand and rightHand:FindFirstChild("SpearGrip")
		if spearGrip then CelestialThrow.Command(character, spearGrip, os.clock()) end
	elseif twinsEquipped2 and loaded.TwinsThrow then
		debounce4 = false
		fn(false)
		if lastReadyTrack then lastReadyTrack:Stop(0.12) end
		lastReadyTrack = nil
		if loaded.TwinsFlourish then loaded.TwinsFlourish:Stop(0.12) end
		glideGrip(character, true, 0.12)
		loaded.TwinsThrow:Play(0.12, 1, 1)
	elseif ready and loaded.ThrowReady then
		debounce4 = false
		fn(false)
		if loaded.Ready then loaded.Ready:Stop(0.12) end
		stopSignatureStance(0.14);
		(signature or loaded.ThrowReady):Play(0.12, 1, 1)
	elseif flag4 and v16 then
		v16:Play(0.06, 1, 1)
		task.delay(ThrowConfig.GrabTime + 0.03, function()
			if thisCount == count and throwMode == "throwing" and not debounce then
				attachLocal("Hand")
			end
		end)
	else
		task.delay(ThrowConfig.DrawDelay, function()
			if thisCount ~= count or throwMode ~= "throwing" then return end
			if loaded.Draw then loaded.Draw:Play(0.05, 1, 1) end
		end)
		task.delay(ThrowConfig.GrabTime + 0.03, function()
			if thisCount == count and throwMode == "throwing" and not debounce then
				attachLocal("Hand")
			end
		end)
		task.delay(ThrowConfig.PreThrowTime, function()
			if thisCount ~= count or throwMode ~= "throwing" then return end
			if v16 then v16:Play(0.06, 1, 1) end
		end)
	end
	task.delay(v17 + 0.05, function()
		onRelease(thisCount)
	end)
end

if RunService:IsStudio() then
	LocalPlayer:GetAttributeChangedSignal("DebugThrowNow"):Connect(function()
		if LocalPlayer:GetAttribute("DebugThrowNow") == nil then return end
		LocalPlayer:SetAttribute("DebugThrowNow", nil)
		stopMeterAndThrow()
	end)
end

local done = false

LocalPlayer:GetAttributeChangedSignal("MaxWorldReachedAt"):Connect(function()
	if done or LocalPlayer:GetAttribute("MaxWorldReachedAt") == nil then return end
	done = true
	task.spawn(function()
		local startTime = os.clock()
		while
			os.clock() - startTime < 90
			and (LocalPlayer:GetAttribute("IsThrowing") == true or LocalPlayer:GetAttribute("IsTraining") == true)
		do
			task.wait(0.5)
		end
		NoticeBanner.Show(
			"MAX WORLD REACHED",
			"Train to MAX POWER to throw to the very end. New worlds are coming soon!",
			"info",
			4.5
		)
	end)
end)
ThrowStarted.OnClientEvent:Connect(function(state)
	if state.UserId == LocalPlayer.UserId and throwMode == "throwing" then
		if not currentState then
			currentState = state
			if v13 then
				fn5(state)
				return
			end

			if not debounce and not state._prepared then
				state._prepared = true
				local success, result = pcall(HatchCine.Prepare, state)
				if not success then warn("[ThrowController] egg strike prepare failed:", result) end
			end
			startOwnFlight()
		end
		return
	end

	local timeLeft = state.ReleaseAt - Workspace:GetServerTimeNow()
	task.delay(math.max(0, timeLeft), function()
		local player = Players:GetPlayerByUserId(state.UserId)
		local equippedSpear = player and player.Character and player.Character:FindFirstChild("EquippedSpear")
		local spearHandle = equippedSpear and equippedSpear:FindFirstChild("SpearHandle")

		local equippedSpearL = if state.Twins
			then player and player.Character and player.Character:FindFirstChild("EquippedSpearL")
			else nil
		local spearHandle2 = equippedSpearL and equippedSpearL:FindFirstChild("SpearHandle")
		local cframe = spearHandle and spearHandle.CFrame or nil
		local spearHandleCFrame = spearHandle2 and spearHandle2.CFrame or nil
		for _, instance in ipairs({ equippedSpear, equippedSpearL }) do
			if instance then
				for _, part in ipairs(instance:GetDescendants()) do
					if part:IsA("BasePart") then part.LocalTransparencyModifier = 1 end
				end
			end
		end
		local spearFlight = SpearFlight.new(state, {
			getTime = function() return Workspace:GetServerTimeNow() - state.ReleaseAt end,
			heldCFrame =
				if state.Twins and cframe and spearHandleCFrame then cframe:Lerp(spearHandleCFrame, 0.5) else cframe,
			hideUntil = if state.Twins then TwinsThrow.FusionTime(state.Duration) else nil,
		})
		if state.Twins then
			local success, result = pcall(TwinsThrow.Attach, spearFlight, state, {
				own = false,
				heldR = cframe,
				heldL = spearHandleCFrame,
			})
			if not success then
				warn("[ThrowController] twins fusion failed:", result)
				spearFlight:Reveal()
			end
		end
		task.delay(state.Duration + (state.HoldTime or ThrowConfig.LandHoldTime), function()
			for _, instance in ipairs({ equippedSpear, equippedSpearL }) do
				if instance and instance.Parent then
					for _, part in ipairs(instance:GetDescendants()) do
						if part:IsA("BasePart") then part.LocalTransparencyModifier = 0 end
					end
				end
			end
		end)
	end)
end)

ThrowRejected.OnClientEvent:Connect(function(key: string)
	if throwMode ~= "throwing" or debounce2 then return end
	ThrowIntro.Cancel()
	PerfectThrow.Cancel()
	TwinsThrow.Cancel()
	if loaded.TwinsThrow then loaded.TwinsThrow:Stop(0.15) end
	if loaded.TwinsFlourish then loaded.TwinsFlourish:Stop(0.15) end
	if loaded.TwinsReady then loaded.TwinsReady:Stop(0.15) end
	lastReadyTrack = nil
	count += 1
	if loaded.Draw then loaded.Draw:Stop(0.15) end
	if loaded.Throw then loaded.Throw:Stop(0.15) end
	if loaded.Void then loaded.Void:Stop(0.15) end
	if loaded.Celestial then loaded.Celestial:Stop(0.15) end
	CelestialThrow.Cancel(character)
	if loaded.Perfect then loaded.Perfect:Stop(0.15) end
	if loaded.ThrowReady then loaded.ThrowReady:Stop(0.15) end
	if loaded.Signature then loaded.Signature:Stop(0.15) end
	stopSignatureStance(0.15)
	stopWindupSfx(0.15)
	dimSpearFx(false)
	debounce4 = false
	fn(false)
	if loaded.Ready then loaded.Ready:Stop(0.15) end
	attachLocal(nil)
	setHeldVisible(true)
	if key == "BackpackFull" then
		warnBackpackFull()
	end

	if humanoid then
		humanoid.WalkSpeed = MovementConfig.WalkSpeed
		humanoid.JumpPower = 50
		humanoid.JumpHeight = 7.2
	end
	throwMode = "aiming"
	exitAim()
	ThrowUI.FlashHint(dict[key] or "Can't throw right now")
end)

local Projectiles = Workspace:WaitForChild("Projectiles")
Projectiles.ChildAdded:Connect(function(child)
	local throwId = child:GetAttribute("ThrowId")
	local effects = Workspace:FindFirstChild("Effects")
	local effect = effects and effects:FindFirstChild("FlyingSpear_" .. tostring(throwId))
	if not effect then return end
	for _, part in ipairs(child:GetDescendants()) do
		if part:IsA("BasePart") then part.LocalTransparencyModifier = 1 end
	end

	if effect:GetAttribute("EggStrike") then return end
	effect.AncestryChanged:Wait()
	for _, part in ipairs(child:GetDescendants()) do
		if part:IsA("BasePart") then part.LocalTransparencyModifier = 0 end
	end
end)

local function pointerOnButton(input): boolean
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return false end
	local success, result = pcall(function()
		return playerGui:GetGuiObjectsAtPosition(input.Position.X, input.Position.Y)
	end)
	if not success then return false end
	for _, button in ipairs(result) do
		if button:IsA("GuiButton") and button.Active then
			local layerCollector = button:FindFirstAncestorWhichIsA("LayerCollector")
			if layerCollector and layerCollector.Enabled then return true end
		end
	end
	return false
end

local lastTime6 = -1_000_000_000
LocalPlayer:GetAttributeChangedSignal("EngagementPromptOpen"):Connect(function()
	if LocalPlayer:GetAttribute("EngagementPromptOpen") ~= true then lastTime6 = os.clock() end
end)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if LocalPlayer:GetAttribute("EngagementPromptOpen") == true or os.clock() - lastTime6 < 0.75 then
		return
	end

	if input.KeyCode == Enum.KeyCode.Space and throwMode == "aiming" and not UserInputService:GetFocusedTextBox() then
		task.defer(stopMeterAndThrow)
		return
	end
	if gameProcessed then return end
	local userInputType = input.UserInputType
	local isMouseButton1 = userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch
	if isMouseButton1 and pointerOnButton(input) then return end
	if isMouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 or input.KeyCode == Enum.KeyCode.ButtonX then
		task.defer(function()
			local throwUiPressAt = LocalPlayer:GetAttribute("ThrowUiPressAt")
			if isMouseButton1 and type(throwUiPressAt) == "number" and os.clock() - throwUiPressAt < 0.25 then
				return
			end
			stopMeterAndThrow()
		end)
	end
end)

local function bindMarkers()
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
	if loaded.Draw then
		table.insert(connections, loaded.Draw:GetMarkerReachedSignal("Grab"):Connect(function()
			if throwMode == "throwing" and not debounce then
				attachLocal("Hand")
			end
		end))
	end
	if loaded.Throw then
		table.insert(connections, loaded.Throw:GetMarkerReachedSignal("Swoosh"):Connect(function()
			if v4 then v4.Enabled = true end
		end))
		table.insert(connections, loaded.Throw:GetMarkerReachedSignal("Release"):Connect(function()
			if os.clock() < v14 - 0.12 then return end
			onRelease(count)
		end))
	end
	if loaded.Signature then
		table.insert(connections, loaded.Signature:GetMarkerReachedSignal("Swoosh"):Connect(function()
			if v4 then v4.Enabled = true end
		end))
		table.insert(connections, loaded.Signature:GetMarkerReachedSignal("Release"):Connect(function()
			if os.clock() < v14 - 0.12 then return end
			onRelease(count)
		end))
	end
	if loaded.ThrowReady then
		table.insert(connections, loaded.ThrowReady:GetMarkerReachedSignal("Swoosh"):Connect(function()
			if v4 then v4.Enabled = true end
		end))
		table.insert(connections, loaded.ThrowReady:GetMarkerReachedSignal("Release"):Connect(function()
			if os.clock() < v14 - 0.12 then return end
			onRelease(count)
		end))
	end
	if loaded.Void then
		table.insert(connections, loaded.Void:GetMarkerReachedSignal("Grab"):Connect(function()
			if throwMode == "throwing" and not debounce then
				attachLocal("Hand")
			end
		end))
		table.insert(connections, loaded.Void:GetMarkerReachedSignal("Swoosh"):Connect(function()
			if v4 then v4.Enabled = true end
		end))
		table.insert(connections, loaded.Void:GetMarkerReachedSignal("Release"):Connect(function()
			if os.clock() < v14 - 0.12 then return end
			onRelease(count)
		end))
	end
	if loaded.TwinsThrow then
		table.insert(connections, loaded.TwinsThrow:GetMarkerReachedSignal("Release"):Connect(function()
			if os.clock() < v14 - 0.12 then return end
			onRelease(count)
		end))
	end
	if loaded.Celestial then
		table.insert(connections, loaded.Celestial:GetMarkerReachedSignal("Release"):Connect(function()
			if os.clock() < v14 - 0.12 then return end
			onRelease(count)
		end))
	end
	if loaded.Perfect then
		table.insert(connections, loaded.Perfect:GetMarkerReachedSignal("Grab"):Connect(function()
			if throwMode == "throwing" and not debounce then
				attachLocal("Hand")
			end
		end))
		table.insert(connections, loaded.Perfect:GetMarkerReachedSignal("Swoosh"):Connect(function()
			if v4 then v4.Enabled = true end
		end))
		table.insert(connections, loaded.Perfect:GetMarkerReachedSignal("Release"):Connect(function()
			if os.clock() < v14 - 0.12 then return end
			onRelease(count)
		end))
	end
end

local function onCharacter(character2)
	stopWindupSfx(0.05)
	LocalPlayer:SetAttribute("ThrowMusicOn", nil)
	v8, computed = nil, nil
	HuntLive.Cancel()
	HatchCine.Cancel()
	ThrowIntro.Cancel()
	TwinsThrow.Cancel()
	lastReadyTrack = nil
	PerfectThrow.Cancel()
	CelestialThrow.Cancel()
	ThrowCamera.Cancel()
	PowerMeter.Hide(0)
	count += 1
	throwMode = "idle"
	debounce = false
	currentState = nil
	debounce2 = false
	v2 = nil
	CurrentCamera.CameraType = Enum.CameraType.Custom

	count2 += 1
	debounce3 = false
	flag = true
	endTime2 = 0
	v5 = nil
	currentAnimate = nil
	table.clear(list)
	stopSignatureStance(0)
	table.clear(models)
	debounce4 = false
	fn(false)
	carriedPetUid = nil
	CinematicOverlay.Reset()
	WorldAnnouncer.Clear(0)
	FlightAudio.Stop(0)
	character = character2
	humanoid = character2:WaitForChild("Humanoid", 10)
	humanoidRootPart = character2:WaitForChild("HumanoidRootPart", 10)
	if not humanoid then return end

	character2:WaitForChild("Animate", 5)
	task.wait(0.5)
	if character ~= character2 then return end
	loaded = SpearAnimations.Load(humanoid)
	bindMarkers()
	v4 = nil
	character2.ChildAdded:Connect(function(child)
		if child.Name == "EquippedSpear" then
			v4 = nil

			task.delay(0.1, function()
				if character ~= character2 or throwMode ~= "aiming" then return end
				if debounce4 and not readyUsable() then
					debounce4 = false
					if lastReadyTrack then lastReadyTrack:Stop(0.2) end
					if loaded.TwinsFlourish then loaded.TwinsFlourish:Stop(0.2) end
					stopSignatureStance(0.2)
					lastReadyTrack = nil
				elseif debounce4 then
					local readyTrack2 = readyTrack()
					if readyTrack2 ~= lastReadyTrack then
						if lastReadyTrack then lastReadyTrack:Stop(0.25) end
						if loaded.TwinsFlourish then loaded.TwinsFlourish:Stop(0.2) end
						stopSignatureStance(0.2)
						lastReadyTrack = readyTrack2
						if readyTrack2 then readyTrack2:Play(0.25, 1, 1) end
					end
					glideGrip(character2, true, 0.2)
				else
					startReady()
				end
			end)
		end
	end)
	humanoid.Died:Connect(function()
		SplitFX.Cancel()
		EggShowcase.Cancel()
		PerfectThrow.Cancel()
		TwinsThrow.Cancel()
		CelestialThrow.Cancel()
		EggHatch.Cancel()
		HatchCinematic2.Cancel()
		HuntLive.Cancel()
		HatchCine.Cancel()
		ThrowIntro.Cancel()
		ThrowCamera.Cancel()
		PowerMeter.Hide(0)
		WorldAnnouncer.Clear(0)
		FlightAudio.Stop(0)
		SkyCycle.Stop()
		count2 += 1
		debounce3 = false
		v5 = nil
		CinematicOverlay.Reset()
		throwMode = "idle"
		CurrentCamera.CameraType = Enum.CameraType.Custom
	end)
end

LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") ~= true and ClaimPrompt.IsOpen() then
		ClaimPrompt.ForceAll()
	end
end)

ThrowUI.Create(function() end)
PowerMeter.Init()

local function syncForcedMeter()
	local character = LocalPlayer.Character
	PowerMeter.SetForced(
		LocalPlayer:GetAttribute("VoidArmed") == true
			or v11.wanted()
			or character ~= nil and TwinsThrow.ForcedPerfect(character)
	)
end
syncForcedMeter()
LocalPlayer:GetAttributeChangedSignal("VoidArmed"):Connect(syncForcedMeter)
LocalPlayer:GetAttributeChangedSignal("VoidWanted"):Connect(syncForcedMeter)
v11.fire = stopMeterAndThrow
local function watchSpearId(character)
	character:GetAttributeChangedSignal("SpearId"):Connect(syncForcedMeter)
	syncForcedMeter()
end
LocalPlayer.CharacterAdded:Connect(watchSpearId)
if LocalPlayer.Character then watchSpearId(LocalPlayer.Character) end
CinematicOverlay.Init()
EggHatch.Preload()
HatchCinematic2.Preload()
CineAudio.Preload()

HatchCinematic.OnClientEvent:Connect(function(p)
	if type(p) ~= "table" or HatchCinematic2.IsPlaying() then return end
	if throwMode ~= "idle" or not humanoidRootPart or not humanoid or humanoid.Health <= 0 then
		warn("[HatchCinematic] reveal skipped (busy) - the pet was still awarded:", p.PetId)
		return
	end
	local lookVector = CurrentCamera.CFrame.LookVector
	task.spawn(HatchCinematic2.Play, p, {
		ground = humanoidRootPart.Position - Vector3.new(0, 3, 0),
		forward = Vector3.new(lookVector.X, 0, lookVector.Z),
		baseFov = CurrentCamera.FieldOfView,
		standalone = true,
	})
end)
for _, player in ipairs(Players:GetPlayers()) do
	trackPlayer(player)
end
Players.PlayerAdded:Connect(trackPlayer)
LocalPlayer.CharacterAdded:Connect(onCharacter)
if LocalPlayer.Character then task.spawn(onCharacter, LocalPlayer.Character) end

RunService.Heartbeat:Connect(function()
	if not humanoidRootPart or not humanoid then return end
	local result = inThrowZone(humanoidRootPart.Position, 0)
	if not debounce3 and not inThrowZone(humanoidRootPart.Position, 3) and os.clock() >= endTime then
		flag = true
	end
	local v = humanoid.MoveDirection.Magnitude > 0.1 or humanoid.Jump

	if
		debounce3
		and v5
		and (throwMode == "entering" or throwMode == "aiming")
		and (humanoid.WalkSpeed ~= 0 or humanoid.JumpPower ~= 0 or humanoid.JumpHeight ~= 0)
	then
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0
		humanoid.JumpHeight = 0
	end
	if throwMode == "aiming" then
		if not v then flag2 = true end
		humanoid.Jump = false
		if humanoid.Health <= 0 then exitAim() end
		local v15 = computed
		if v15 and not humanoidRootPart.Anchored then
			local offset = humanoidRootPart.Position - v15.Position
			if Vector3.new(offset.X, 0, offset.Z).Magnitude > 0.5 or math.abs(offset.Y) > 2.5 then
				humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
				character:PivotTo(CFrame.new(v15.Position) * humanoidRootPart.CFrame.Rotation)
			end
		elseif not v15 and not inThrowZone(humanoidRootPart.Position, 1.5) then
			exitAim()
		end
		ThrowUI.HideControls()
		return
	end
	if throwMode ~= "idle" or debounce3 or ThrowCamera.IsActive() then
		ThrowUI.HideControls()
		return
	end
	local flag4 = math.abs(humanoidRootPart.Position.Z - MapConfig.ThrowLineZ) < 30
		and math.abs(humanoidRootPart.Position.X) < 60
	ThrowUI.SetReady(result, flag4)
	if
		result
		and flag
		and heldSpear()
		and humanoid.Health > 0
		and LocalPlayer:GetAttribute("GiantEggFight") == nil
		and LocalPlayer:GetAttribute("IsThrowing") ~= true
		and LocalPlayer:GetAttribute("IsTraining") ~= true
	then
		if backpackState() then
			flag = false
			warnBackpackFull()
		else
			task.spawn(function()
				local success, result = pcall(startEntry)
				if not success then
					warn("[ThrowController] entry failed:", result)
					if fn4 then
						fn4("entry error")
					else
						CinematicOverlay.Reset()
					end
				end
			end)
		end
	end
end)

local lastThrowMode
local lastThrowMeterActive
game:GetService("RunService").Heartbeat:Connect(function()
	if throwMode ~= lastThrowMode then
		lastThrowMode = throwMode
		LocalPlayer:SetAttribute("ThrowMode", throwMode)
	end

	local throwMeterActive = throwMode == "aiming" and PowerMeter.IsActive()
	if throwMeterActive ~= lastThrowMeterActive then
		lastThrowMeterActive = throwMeterActive
		LocalPlayer:SetAttribute("ThrowMeterActive", throwMeterActive)
	end
end)

local function recover(currentThrowMode: string)
	warn("[ThrowController] watchdog: let go of a stuck throw (" .. currentThrowMode .. ")")
	count2 += 1
	count += 1
	for _, callback in ipairs({
		HuntLive.Cancel, HatchCine.Cancel, HatchCinematic2.Cancel, EggShowcase.Cancel, EggHatch.Cancel, SplitFX.Cancel, PerfectThrow.Cancel, TwinsThrow.Cancel,
		CelestialThrow.Cancel,
		ThrowIntro.Cancel, ThrowCamera.Cancel, SkyCycle.Stop, releaseSlot,
		function() PowerMeter.Hide(0) end, function() WorldAnnouncer.Clear(0) end, function()
			FlightAudio.Stop(0)
		end,
		function() ThrowUI.HideResult() end, function() ThrowUI.HideCounter() end, function()
			stopReady(true, 0.2)
		end,
		function() fn2(false) end, function()
			dimCosmetics(false)
		end,
		function()
			dimSpearFx(false)
		end,
		function()
			attachLocal(nil)
			setHeldVisible(true)
		end,
	}) do
		pcall(callback)
	end
	debounce, currentState, debounce2, spearHandleCFrame = false, nil, false, nil
	throwMode = "idle"
	debounce3 = false
	LocalPlayer:SetAttribute("ThrowMusicOn", nil)
	pcall(unfreeze)
	pcall(CinematicOverlay.Reset)
	pcall(CinematicOverlay.SetHudHidden, false)
	CurrentCamera.CameraType = Enum.CameraType.Custom
	pcall(handBackCamera, 14, 3)
	endTime = os.clock() + 1
	pcall(function() ThrowReturn:FireServer("line") end)
end
fn4 = recover
local lastThrowMode2
local lastTime7 = 0
local lastTime8 = 0
task.spawn(function()
	while true do
		task.wait(1)
		local currentThrowMode
		if
			alive()
			and LocalPlayer:GetAttribute("IsThrowing") ~= true
			and not HuntLive.Active()
			and not ClaimPrompt.IsOpen()
			and not ThrowCamera.IsActive()
		then
			if throwMode == "throwing" or throwMode == "returning" or throwMode == "entering" then
				currentThrowMode = throwMode
			elseif throwMode == "idle" and debounce3 then
				currentThrowMode = "cinematic"
			elseif throwMode == "idle" and v5 then
				currentThrowMode = "frozen"
			end

			if
				throwMode == "idle"
				and not debounce3
				and humanoidRootPart
				and inThrowZone(humanoidRootPart.Position, 0)
				and not heldSpear()
				and LocalPlayer:GetAttribute("IsTraining") ~= true
				and os.clock() - lastTime8 > 4
			then
				lastTime8 = os.clock()
				pcall(ThrowUI.FlashHint, "Getting your spear...")
			end
		end
		if currentThrowMode ~= lastThrowMode2 then
			local now = os.clock()
			lastThrowMode2 = currentThrowMode
			lastTime7 = now
		end
		if currentThrowMode and os.clock() - lastTime7 > (if currentThrowMode == "entering" then 4 else 7) then
			lastThrowMode2 = nil
			recover(currentThrowMode)
		end
	end
end)

local StarterGui = game:GetService("StarterGui")
local count3 = 0
local function allow(flag: boolean)
	count3 += 1
	local thisCount = count3
	task.spawn(function()
		for _ = 1, 20 do
			if thisCount ~= count3 then return end
			if pcall(function() StarterGui:SetCore("ResetButtonCallback", flag) end) then return end
			task.wait(0.5)
		end
	end)
end
local function sync()
	local isThrowing = LocalPlayer:GetAttribute("IsThrowing") == true
	allow(not isThrowing)
	if isThrowing then
		local thisCount = count3
		task.delay(90, function()
			if thisCount == count3 then
				allow(true)
			end
		end)
	end
end
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(sync)
if LocalPlayer:GetAttribute("IsThrowing") == true then sync() end