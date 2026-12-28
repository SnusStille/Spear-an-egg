local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SplitFX = require(script.Parent:WaitForChild("SplitFX"))
local CineAudio = require(script.Parent:WaitForChild("CineAudio"))
local StrikeBanner = require(script.Parent:WaitForChild("StrikeBanner"))
local ThrowCamera = require(script.Parent:WaitForChild("ThrowCamera"))
local CinematicOverlay = require(script.Parent:WaitForChild("CinematicOverlay"))
local ThrowConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ThrowConfig"))
local WeaponStyle = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WeaponStyle"))

local PerfectThrow = {}

local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(255, 205, 70)
local color2 = Color3.fromRGB(255, 226, 130)
local color3 = Color3.fromRGB(255, 246, 222)
local color4 = Color3.fromRGB(196, 140, 30)

local t = {
	Activate = 0,
	Liftoff = 0.3,
	Strike1 = 0.95,
	Strike2 = 1.55,
	Apex = 2.1,
	Draw = 2.25,
	Grab = 2.4,
	Charge = 2.75,
	Swoosh = 3.02,
	Release = 3.12,
	Complete = 3.52,
}

PerfectThrow.T = t
PerfectThrow.ReleaseAt = t.Release

local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local function inOutCubic(p)
	p = clamp01(p)
	return if p < 0.5 then 4 * p * p * p else 1 - (-2 * p + 2) ^ 3 / 2
end
local function outCubic(progress)
	progress = clamp01(progress)

	return 1 - (1 - progress) ^ 3
end

local function heightAt(x: number)
	local perfectLift = ThrowConfig.PerfectLift
	local v = perfectLift - 0.6
	if x <= t.Liftoff then return 0 end
	if x < t.Apex then
		local ratio = (x - t.Liftoff) / (t.Apex - t.Liftoff)
		return v * (1 - math.cos(math.pi * ratio)) / 2
	end
	if x <= t.Release then
		return v + 0.6 * smooth((x - t.Apex) / (t.Release - t.Apex))
	end
	local v2 = (x - t.Release) / 0.8
	if v2 >= 1 then return 0 end
	return perfectLift * (1 - v2 * v2)
end
PerfectThrow.HeightAt = heightAt

local function effectsFolder()
	return Workspace:FindFirstChild("Effects") or Workspace
end
local function newPart(parent, items)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	for k, item in pairs(items) do
		part[k] = item
	end
	part.Parent = parent
	return part
end
local function emitter(parent, options)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(white, color)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Rate = 0
	particleEmitter.Lifetime = NumberRange.new(0.25, 0.5)
	particleEmitter.Speed = NumberRange.new(0.5, 2)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.22), NumberSequenceKeypoint.new(1, 0) })
	particleEmitter.Transparency = NumberSequence.new(0.05, 1)
	for k, option in pairs(options or {}) do
		particleEmitter[k] = option
	end
	particleEmitter.Parent = parent
	return particleEmitter
end

local function newBolt(parent, segs: number, p: number, p2: number, value: number?)
	local bolt = { atts = {}, core = {}, glow = {}, branches = {}, segs = segs }
	for i = 0, segs do
		local attachment = Instance.new("Attachment")
		attachment.Parent = parent
		bolt.atts[i] = attachment
	end
	for i = 1, segs do
		local ratio, fraction = (i - 1) / segs, i / segs
		local function beam(p: number, color: Color3, p3: number, zOffset: number)
			local beam2 = Instance.new("Beam")
			beam2.Attachment0 = bolt.atts[i - 1]
			beam2.Attachment1 = bolt.atts[i]
			beam2.FaceCamera = true
			beam2.Segments = 1
			beam2.LightEmission = 1
			beam2.LightInfluence = 0
			beam2.Width0 = p * (1 - ratio * 0.55)
			beam2.Width1 = p * (1 - fraction * 0.55)
			beam2.Color = ColorSequence.new(color)
			beam2.Transparency = NumberSequence.new(p3)
			beam2.ZOffset = zOffset
			beam2.Enabled = false
			beam2.Parent = parent
			return beam2
		end
		bolt.glow[i] = beam(p2, color, 0.45, 0)
		bolt.core[i] = beam(p, white, 0, 0.1)
	end
	for i = 1, value or 0 do
		bolt.branches[i] = newBolt(parent, math.max(3, math.floor(segs / 3)), p * 0.6, p2 * 0.6, 0)
	end
	function bolt:set(vector3: Vector3, vector3_2: Vector3, object: Random, p: number, p3: number, flag: boolean?)
		local difference = vector3_2 - vector3
		local magnitude = difference.Magnitude
		if magnitude < 0.05 then
			self:hide()
			return
		end
		local unit = difference.Unit
		local cross = unit:Cross(Vector3.yAxis)
		if cross.Magnitude < 0.1 then cross = unit:Cross(Vector3.xAxis) end
		cross = cross.Unit
		local unit2 = unit:Cross(cross).Unit
		local worldPositions = {}
		for i = 0, self.segs do
			local ratio = i / self.segs
			local worldPosition = vector3 + difference * ratio
			if i > 0 and i < self.segs then
				local max = p * magnitude * math.sin(math.pi * ratio)
				worldPosition += cross * object:NextNumber(-max, max) + unit2 * object:NextNumber(-max, max)
			end
			worldPositions[i] = worldPosition
			self.atts[i].WorldPosition = worldPosition
		end
		local numberSequence = NumberSequence.new(1 - p3)
		local numberSequence2 = NumberSequence.new(1 - p3 * 0.55)
		local colorSequence = ColorSequence.new(if flag then color2 else white)
		for i = 1, self.segs do
			self.core[i].Transparency = numberSequence
			self.core[i].Color = colorSequence
			self.core[i].Enabled = true
			self.glow[i].Transparency = numberSequence2
			self.glow[i].Enabled = true
		end
		for _, branch in ipairs(self.branches) do
			if object:NextNumber() < 0.75 then
				local worldPosition = worldPositions[object:NextInteger(1, self.segs - 1)]
				local unit3 = (
					unit * object:NextNumber(0.1, 0.6)
					+ cross * object:NextNumber(-1, 1)
					+ unit2 * object:NextNumber(-1, 1)
				).Unit
				branch:set(
					worldPosition,
					worldPosition + unit3 * magnitude * object:NextNumber(0.12, 0.3),
					object,
					p * 1.2,
					p3 * 0.85,
					flag
				)
			else
				branch:hide()
			end
		end
	end
	function bolt:hide()
		for i = 1, self.segs do
			self.core[i].Enabled = false
			self.glow[i].Enabled = false
		end
		for _, branch in ipairs(self.branches) do
			branch:hide()
		end
	end
	return bolt
end

local count = 0
local list = {}
local function fn() end
local function fn2() end
local v

function PerfectThrow.Cancel()
	count += 1
	RunService:UnbindFromRenderStep("PerfectThrowCam")
	if v then
		local callback = v
		v = nil
		pcall(callback)
	end
	for _, callback in ipairs(list) do
		pcall(callback)
	end
	table.clear(list)
end

function PerfectThrow.Play(data)
	PerfectThrow.Cancel()
	local thisCount = count
	local currentCamera = Workspace.CurrentCamera
	local character = data.character
	local root = data.root
	local humanoid = data.humanoid or character:FindFirstChildOfClass("Humanoid")
	local startTime = os.clock()
	local vector3 = Vector3.new(data.fieldDirection.X, 0, data.fieldDirection.Z)
	local unit = if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, -1)
	local unit2 = unit:Cross(Vector3.yAxis).Unit
	local fieldOfView = currentCamera.FieldOfView
	local cframe = currentCamera.CFrame
	local random = Random.new()
	local reducedMotion = ThrowCamera.ReducedMotion()
	local function live(): boolean
		return count == thisCount and character.Parent ~= nil and root.Parent ~= nil
	end
	local function now()
		local track = data.track
		if track and track.IsPlaying and track.TimePosition > 0 then return track.TimePosition end
		return os.clock() - startTime
	end
	local perfectThrowFX = Instance.new("Folder")
	perfectThrowFX.Name = "PerfectThrowFX"
	perfectThrowFX.Parent = effectsFolder()
	table.insert(list, function() perfectThrowFX:Destroy() end)
	local part2 = newPart(perfectThrowFX, {
		Name = "BoltHolder",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(),
	})
	local function part(childName: string): Instance?
		return (character:FindFirstChild(childName))
	end
	local upperTorso = part("UpperTorso")
	local lowerTorso = part("LowerTorso")
	part("Head")
	local rightHand = part("RightHand")
	local leftHand = part("LeftHand")
	local rightUpperArm = part("RightUpperArm")
	local leftUpperArm = part("LeftUpperArm")
	local rightLowerArm = part("RightLowerArm")
	local leftLowerArm = part("LeftLowerArm")
	local rightFoot = part("RightFoot")
	local leftFoot = part("LeftFoot")
	local rightUpperLeg = part("RightUpperLeg")
	local leftUpperLeg = part("LeftUpperLeg")
	local rootCFrame = root.CFrame
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { character, effectsFolder() }
	local raycastResult = Workspace:Raycast(root.Position, Vector3.new(0, -12, 0), raycastParams)
	local y = if raycastResult then raycastResult.Position.Y else root.Position.Y - 3
	local vector3_2 = Vector3.new(root.Position.X, y, root.Position.Z)
	local flag = false
	local autoRotate = humanoid and humanoid.AutoRotate
	if humanoid then
		humanoid.AutoRotate = false
		humanoid:ChangeState(Enum.HumanoidStateType.Physics)
	end
	local done = false
	local preSimulationConnection
	local function land()
		if done then return end
		done = true
		if preSimulationConnection then preSimulationConnection:Disconnect() end
		if root.Parent then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.CFrame = rootCFrame
		end
		if humanoid and humanoid.Parent then
			humanoid.AutoRotate = autoRotate == nil or autoRotate
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end
	v = land
	preSimulationConnection = RunService.PreSimulation:Connect(function()
		if not root.Parent then
			land()
			return
		end
		local v = now()
		if data.track and not data.track.IsPlaying and v < t.Complete then
			v = os.clock() - startTime
		end
		local y = heightAt(v)
		if y > 0 then flag = true end
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.CFrame = rootCFrame + Vector3.new(0, y, 0)
		if flag and v > t.Release + 0.8 then
			land()

			local part3 = newPart(perfectThrowFX, {
				Name = "LandPuff",
				Transparency = 1,
				Size = Vector3.new(3, 0.2, 3),
				CFrame = CFrame.new(vector3_2),
			})
			emitter(part3, {
				Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(235, 225, 205)), LightEmission = 0,
				LightInfluence = 1,
				Speed = NumberRange.new(3, 6), SpreadAngle = Vector2.new(10, 80), Lifetime = NumberRange.new(0.4, 0.7),
				Size = NumberSequence.new(1, 2.5), Transparency = NumberSequence.new(0.5, 1), EmissionDirection = Enum.NormalId.Top,
			}):Emit(10)
			Debris:AddItem(part3, 1)
		end
	end)
	table.insert(list, function()
		if preSimulationConnection then preSimulationConnection:Disconnect() end
	end)

	local perfectAura = Instance.new("Highlight")
	perfectAura.Name = "PerfectAura"
	perfectAura.FillColor = color3
	perfectAura.FillTransparency = 1
	perfectAura.OutlineColor = color
	perfectAura.OutlineTransparency = 1
	perfectAura.DepthMode = Enum.HighlightDepthMode.Occluded
	perfectAura.Parent = character
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color2
	pointLight.Range = 14
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = upperTorso or root
	local attachment = Instance.new("Attachment")
	attachment.Parent = upperTorso or root
	local particleEmitter = emitter(attachment, {
		Shape = Enum.ParticleEmitterShape.Box, LockedToPart = false, Speed = NumberRange.new(0.6, 1.6),
		EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(25, 25), Lifetime = NumberRange.new(0.35, 0.7), Acceleration = Vector3.new(0, 4, 0),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.16), NumberSequenceKeypoint.new(1, 0) }),
	})
	local particleEmitter2 = emitter(attachment, {
		Speed = NumberRange.new(8, 16), Lifetime = NumberRange.new(0.25, 0.5), Drag = 6,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0) }),
	})
	local emitters = {}
	for _, parent in ipairs({ rightHand, leftHand, rightUpperArm, leftUpperArm }) do
		if parent then
			local attachment2 = Instance.new("Attachment")
			attachment2.Parent = parent
			emitters[#emitters + 1] = emitter(attachment2, {
				LockedToPart = true, Speed = NumberRange.new(0.3, 1.2), Lifetime = NumberRange.new(0.2, 0.4),
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.14), NumberSequenceKeypoint.new(1, 0) }),
			})
			table.insert(list, function() attachment2:Destroy() end)
		end
	end

	local trails = {}
	for _, parent in ipairs({ rightHand, leftHand, rightFoot, leftFoot }) do
		if parent then
			local attachment2 = Instance.new("Attachment")
			attachment2.Position = Vector3.new(0, 0.25, 0)
			attachment2.Parent = parent
			local attachment3 = Instance.new("Attachment")
			attachment3.Position = Vector3.new(0, -0.25, 0)
			attachment3.Parent = parent
			local trail = Instance.new("Trail")
			trail.Attachment0 = attachment2
			trail.Attachment1 = attachment3
			trail.Lifetime = 0.22
			trail.MinLength = 0.05
			trail.FaceCamera = true
			trail.LightEmission = 1
			trail.LightInfluence = 0
			trail.Color = ColorSequence.new(white, color)
			trail.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.25),
				NumberSequenceKeypoint.new(1, 1),
			})
			trail.WidthScale = NumberSequence.new(1, 0)
			trail.Enabled = false
			trail.Parent = parent
			trails[#trails + 1] = trail
			table.insert(list, function()
				trail:Destroy()
				attachment2:Destroy()
				attachment3:Destroy()
			end)
		end
	end
	local function setTrails(enabled: boolean)
		for _, trail in ipairs(trails) do
			trail.Enabled = enabled
		end
	end

	local dict = {}
	local v2 = {
		UpperTorso = 16,
		LowerTorso = 8,
		RightUpperArm = 7,
		LeftUpperArm = 7,
		RightLowerArm = 6,
		LeftLowerArm = 6,
		RightUpperLeg = 6,
		LeftUpperLeg = 6,
		RightLowerLeg = 5,
		LeftLowerLeg = 5,
		Head = 4,
	}

	for k, v3 in pairs(v2) do
		local parent = part(k)
		if parent then
			local particleEmitter3 = emitter(parent, {
				Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(white, color3), LightEmission = 0.75, LightInfluence = 0,
				EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(20, 20), Speed = NumberRange.new(0.6, 1.4), Acceleration = Vector3.new(0, 3.5, 0),
				Drag = 1.5,
				Lifetime = NumberRange.new(0.45, 0.8), Rotation = NumberRange.new(0, 360),
				RotSpeed = NumberRange.new(-40, 40), ZOffset = -0.2,
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.4),
					NumberSequenceKeypoint.new(0.5, 0.9),
					NumberSequenceKeypoint.new(1, 1.3),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0.55),
					NumberSequenceKeypoint.new(0.7, 0.8),
					NumberSequenceKeypoint.new(1, 1),
				}),
			})
			dict[particleEmitter3] = v3

			dict[emitter(parent, {
				Color = ColorSequence.new(white, color3), Speed = NumberRange.new(0.3, 0.9), Acceleration = Vector3.new(0, 2.5, 0),
				Lifetime = NumberRange.new(0.3, 0.6), Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.1),
					NumberSequenceKeypoint.new(1, 0),
				}),
			})] = v3 * 0.6
		end
	end
	table.insert(list, function()
		for instance in pairs(dict) do
			instance:Destroy()
		end
	end)
	local v3 = 0
	local function applyWisps()
		for emitter2, v in pairs(dict) do
			emitter2.Rate = v * v3
		end
	end
	function fn(flag: boolean)
		v3 = if flag then 1 else 0
		applyWisps()
	end
	function fn2(p: number)
		v3 = p
		applyWisps()
		if p > 1 then
			task.delay(0.6, function()
				if v3 == p then
					v3 = 1
					applyWisps()
				end
			end)
		end
	end
	table.insert(list, function()
		perfectAura:Destroy()
		pointLight:Destroy()
		attachment:Destroy()
	end)

	local function surface(instance, p: number)
		if not instance then return root.Position end
		local halfSize = instance.Size * 0.5
		return instance.CFrame
			* Vector3.new(
				random:NextNumber(-halfSize.X, halfSize.X) * p,
				random:NextNumber(-halfSize.Y, halfSize.Y),
				random:NextNumber(-halfSize.Z, halfSize.Z) * p
			)
	end

	local list2 = {
		{ rightUpperArm, rightHand }, { leftUpperArm, leftHand }, { upperTorso, rightUpperArm },
		{ upperTorso, leftUpperArm }, { upperTorso, lowerTorso },
		{ rightLowerArm, upperTorso }, { leftLowerArm, upperTorso }, { rightUpperLeg, rightFoot },
		{ leftUpperLeg, leftFoot },
	}
	local bolts = {}
	for i = 1, #list2 do
		bolts[i] = newBolt(part2, 6, 0.1, 0.42, if i <= 4 then 1 else 0)
	end
	local v4 = 0
	local endTime = 0
	local bolts2 = {}
	for i = 1, 4 do
		bolts2[i] = newBolt(part2, 6, 0.08, 0.34, 1)
	end
	local bolts3 = { newBolt(part2, 8, 0.07, 0.3, 1), newBolt(part2, 8, 0.07, 0.3, 0) }
	local v5 = 0
	local bolt = newBolt(part2, 18, 0.28, 1.25, 4)
	local bolts4 = {}
	for i = 1, 7 do
		bolts4[i] = newBolt(part2, 6, 0.09, 0.4, 1)
	end
	local lastTime = 0

	local function tipOf(instance)
		local tip_Att = instance:FindFirstChild("Tip_Att")
		if tip_Att then
			return tip_Att.WorldPosition
		end
		return (instance.CFrame * CFrame.new(0, 0, -(instance.Size.Z * 0.5))).Position
	end
	local rings = {}
	local currentTrail
	local currentPointLight
	local emitter2

	local v6 = 0
	local endTime2 = 0
	local currentSeconds = 0.2
	local v7 = 0
	local lastTime2 = 0
	local function kick(p: number, p2: number, seconds: number)
		local now2 = os.clock()
		v7 = p
		lastTime2 = now2
		v6 = if reducedMotion then p2 * 0.25 else p2
		currentSeconds = seconds
		endTime2 = now2 + seconds
	end
	local perfectFlash = Instance.new("ScreenGui")
	perfectFlash.Name = "PerfectFlash"
	perfectFlash.IgnoreGuiInset = true
	perfectFlash.DisplayOrder = 4
	perfectFlash.ResetOnSpawn = false
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = color3
	frame.BackgroundTransparency = 1
	frame.Parent = perfectFlash
	perfectFlash.Parent = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	table.insert(list, function() perfectFlash:Destroy() end)
	local function screenFlash(p: number, duration: number)
		frame.BackgroundTransparency = 1 - (if reducedMotion then p * 0.3 else p)
		TweenService:Create(frame, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()
	end
	local function pulseRing(position: Vector3, color: Color3, p: number, p2: number, p3: number, vector3: Vector3?)
		local ring = SplitFX.NewRing(perfectThrowFX, color, p3)
		local startTime = os.clock()
		local renderSteppedConnection
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local progress = (os.clock() - startTime) / p2
			if progress >= 1 or not ring.anchor.Parent then
				renderSteppedConnection:Disconnect()
				if ring.anchor.Parent then ring.anchor:Destroy() end
				return
			end
			local cframe
			if vector3 then
				cframe = CFrame.lookAt(position, position + vector3)
			else
				cframe = CFrame.lookAt(position, currentCamera.CFrame.Position)
			end

			ring:set(cframe, 0.3 + p * outCubic(progress), progress * progress, p3 * (1 - 0.7 * progress))
		end)
	end

	local set = {}
	local functions = {}
	local function fire(key: string)
		if set[key] or not live() then
			return
		end
		set[key] = true
		local callback = functions[key]
		if callback then task.spawn(callback) end
	end
	if data.track then
		for k in pairs(t) do
			local connection = data.track:GetMarkerReachedSignal(k):Connect(function()
				fire(k)
			end)
			table.insert(list, function() connection:Disconnect() end)
		end
	end
	for k, v8 in pairs(t) do
		task.delay(v8 + 0.08, function()
			if count == thisCount then
				fire(k)
			end
		end)
	end

	local sound
	function functions.Activate()
		StrikeBanner.Show({
			Id = "Perfect", Title = "PERFECT!", Intensity = 0.55,
			Primary = Color3.fromRGB(255, 214, 90), Secondary = color3, Glow = color4,
		}, reducedMotion)
		CineAudio.DuckMusic(0.45, 0.3)
		CineAudio.Play("TransitionBoom", { vol = 0.45, speed = 1.35, life = 0.8, fadeOut = 0.4 })
		CineAudio.Play("Zap", { vol = 0.3, speed = 1.3, life = 0.6 })
		sound = CineAudio.Play("EnergyHum", {
			vol = 0.5,
			speed = 0.8,
			fadeIn = 0.25,
			life = t.Apex + 0.2,
			fadeOut = 0.5,
		})
		CineAudio.Ramp(sound, { PlaybackSpeed = 1.35 }, t.Strike2)
		perfectAura.OutlineColor = color
		TweenService:Create(perfectAura, TweenInfo.new(0.5), {
			FillTransparency = 0.8,
			OutlineTransparency = 0.25,
		}):Play()
		fn(true)

		CinematicOverlay.BarsTo(0, 0.3)
		TweenService:Create(pointLight, TweenInfo.new(0.3), { Brightness = 1.2 }):Play()
		particleEmitter.Rate = 18
		for _, emitter3 in ipairs(emitters) do
			emitter3.Rate = 14
		end
		v4 = 1
		kick(4, 0.06, 0.15)
	end
	function functions.Liftoff()
		local sound = CineAudio.Play("Streak2", { vol = 1.1, speed = 0.62, life = 1.15, fadeOut = 0.45 })
		CineAudio.Ramp(sound, { PlaybackSpeed = 0.95 }, 0.9)
		local sound2 = CineAudio.Play("Charge", { vol = 0.4, speed = 0.85, fadeIn = 0.1, life = 1, fadeOut = 0.35 })
		CineAudio.Ramp(sound2, { PlaybackSpeed = 1.2 }, 0.9)
		CineAudio.Play("Crackle", { vol = 0.18, speed = 0.9, delay = 0.08, life = 0.9, fadeOut = 0.3 })
		setTrails(true)
		if not live() then
			return
		end
		pulseRing(vector3_2 + Vector3.new(0, 0.15, 0), color2, 9, 0.5, 0.45, Vector3.yAxis)
		local part3 = newPart(perfectThrowFX, {
			Name = "LiftoffBase",
			Transparency = 1,
			Size = Vector3.new(3, 0.2, 3),
			CFrame = CFrame.new(vector3_2 + Vector3.new(0, 0.2, 0)),
		})
		emitter(part3, {
			Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(240, 230, 210)), LightEmission = 0.1,
			LightInfluence = 1,
			Shape = Enum.ParticleEmitterShape.Disc, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, EmissionDirection = Enum.NormalId.Top,
			Speed = NumberRange.new(5, 9), SpreadAngle = Vector2.new(70, 70), Drag = 4, Lifetime = NumberRange.new(0.5, 0.9),
			Size = NumberSequence.new(1.2, 3), Transparency = NumberSequence.new(0.45, 1),
		}):Emit(16)
		local particleEmitter = emitter(part3, {
			Shape = Enum.ParticleEmitterShape.Disc, EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(5, 5),
			Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-2),
			Speed = NumberRange.new(14, 26), Lifetime = NumberRange.new(0.35, 0.6),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 0.04) }),
		})
		particleEmitter:Emit(30)
		particleEmitter.Rate = 40
		task.delay(0.9, function() particleEmitter.Rate = 0 end)
		Debris:AddItem(part3, 2)

		local attachment = Instance.new("Attachment")
		attachment.Parent = part2
		local attachment2 = Instance.new("Attachment")
		attachment2.Parent = part2
		local function colBeam(width0: number, color: Color3, value: number, curveSize0: number)
			local beam = Instance.new("Beam")
			beam.Attachment0 = attachment
			beam.Attachment1 = attachment2
			beam.FaceCamera = true
			beam.LightEmission = 1
			beam.LightInfluence = 0
			beam.Segments = 12
			beam.Width0 = width0
			beam.Width1 = width0 * 0.55
			beam.CurveSize0 = curveSize0
			beam.CurveSize1 = -curveSize0
			beam.Color = ColorSequence.new(color)
			beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.15, value),
				NumberSequenceKeypoint.new(0.8, value + 0.1),
				NumberSequenceKeypoint.new(1, 1),
			})
			beam.Parent = part2
			return beam
		end
		local list = {
			colBeam(3.2, color, 0.72, 0),
			colBeam(1, color3, 0.45, 0),
			colBeam(0.18, white, 0.2, 1.4),
			colBeam(0.18, color2, 0.25, -1.4),
		}
		local startTime = os.clock()
		local renderSteppedConnection
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if not live() or not attachment.Parent then
				renderSteppedConnection:Disconnect()
				return
			end
			local elapsed = os.clock() - startTime
			local clamp01_2 = clamp01((elapsed - 0.9) / 0.5)
			local position
			if lowerTorso then
				position = lowerTorso.Position - Vector3.new(0, 2.2, 0)
			else
				position = root.Position - Vector3.new(0, 3, 0)
			end
			local ry = elapsed * 6
			attachment.WorldCFrame = CFrame.new(vector3_2 + Vector3.new(0, 0.1, 0))
				* CFrame.Angles(0, ry, 0)
				* CFrame.Angles(0, 0, math.rad(90))
			attachment2.WorldCFrame = CFrame.new(position) * CFrame.Angles(0, ry, 0) * CFrame.Angles(0, 0, math.rad(90))
			for i, beam in ipairs(list) do
				beam.Enabled = (position - vector3_2).Magnitude > 0.6 and clamp01_2 < 1
				if i <= 2 then beam.Width0 = (i == 1 and 3.2 or 1) * (1 - clamp01_2) end
			end
			if clamp01_2 >= 1 then
				renderSteppedConnection:Disconnect()
				attachment:Destroy()
				attachment2:Destroy()
				for _, instance in ipairs(list) do
					instance:Destroy()
				end
			end
		end)
		kick(5, 0.12, 0.2)
	end

	local function strike(p: number)
		local flag = p == 2

		CineAudio.Play("Zap", { vol = if flag then 1 else 0.85, speed = if flag then 0.82 else 0.95, life = 1.2 })
		CineAudio.Play("Crackle", {
			vol = if flag then 0.6 else 0.5,
			speed = if flag then 1.1 else 1.3,
			life = 0.5,
			fadeOut = 0.2,
		})
		CineAudio.Play("TransitionBoom", {
			vol = if flag then 0.8 else 0.55,
			speed = if flag then 0.95 else 1.15,
			life = if flag then 1.6 else 1.25,
			fadeOut = 0.6,
		})
		CineAudio.Play("ThunderRoll", {
			vol = if flag then 0.55 else 0.35,
			speed = if flag then 0.9 else 1,
			life = if flag then 1.5 else 1.1,
			fadeOut = 0.6,
		})
		if flag then
			CineAudio.Play("SplitBlast", { vol = 0.3, speed = 0.8, life = 1.2, fadeOut = 0.5 })
		end
		if not live() then
			return
		end

		local v = if flag then upperTorso else rightUpperArm

		local function contact()
			return if v then v.Position + Vector3.new(0, v.Size.Y * 0.35, 0) else root.Position + Vector3.new(0, 2, 0)
		end

		local sign = if flag then -1 else 1
		local difference = contact()
			+ Vector3.new(0, 70, 0)
			+ unit2 * sign * random:NextNumber(10, 16)
			- unit * random:NextNumber(6, 10)
		local startTime = os.clock()
		local renderSteppedConnection
		local lastTime = 0
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local elapsed = os.clock() - startTime
			local duration = if flag then 0.3 else 0.22
			if not live() or elapsed > duration then
				renderSteppedConnection:Disconnect()
				bolt:hide()
			else
				local v = elapsed < 0.07
					or elapsed > 0.1 and elapsed < duration - 0.03
					or flag and elapsed > 0.17 and elapsed < 0.2
				if not v then
					bolt:hide()
				elseif os.clock() - lastTime > 0.035 then
					lastTime = os.clock()
					bolt:set(difference, contact(), random, 0.08, 1 - 0.6 * clamp01((elapsed - 0.1) / duration), false)
				end
			end
		end)

		v4 = if flag then 3 else 2
		endTime = os.clock() + (flag and 0.45 or 0.3)
		particleEmitter2:Emit(if flag then 34 else 22)

		pulseRing(
			contact(),
			if flag then white else color2,
			if flag then 4.5 else 3.2,
			if flag then 0.4 else 0.3,
			if flag then 0.3 else 0.22
		)
		pointLight.Brightness = if flag then 7 else 4.5
		TweenService:Create(pointLight, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Brightness = if flag then 2 else 1.5,
		}):Play()
		perfectAura.FillTransparency = if flag then 0.5 else 0.66
		perfectAura.OutlineTransparency = 0.05
		TweenService:Create(
			perfectAura,
			TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ FillTransparency = if flag then 0.74 else 0.78, OutlineTransparency = if flag then 0.15 else 0.22 }
		):Play()
		fn2(if flag then 1.6 else 1.3)
		particleEmitter.Rate = if flag then 45 else 30
		screenFlash(if flag then 0.34 else 0.2, if flag then 0.32 else 0.22)

		kick(if flag then -8 else -6, if flag then 0.3 else 0.22, if flag then 0.28 else 0.2)
	end
	function functions.Strike1()
		strike(1)
	end
	function functions.Strike2()
		strike(2)
	end

	function functions.Apex()
		CineAudio.Ramp(sound, { Volume = 0.22 }, 0.4)

		CineAudio.Play("EnergyHum", { vol = 0.28, speed = 1.5, fadeIn = 0.2, life = 1, fadeOut = 0.3 })
		particleEmitter.TimeScale = 0.35
		particleEmitter2.TimeScale = 0.35
		for _, emitter3 in ipairs(emitters) do
			emitter3.TimeScale = 0.35
		end
	end
	function functions.Draw()
		v5 = 1
		v4 = 2
		TweenService:Create(perfectAura, TweenInfo.new(0.4), {
			FillTransparency = 0.93,
			OutlineTransparency = 0.35,
		}):Play()
		fn2(0.55)
	end
	function functions.Grab()
		CineAudio.Play("SpearSlide", { vol = 0.3, speed = 0.95, life = 0.8 })
		CineAudio.Play("Charge", { vol = 0.32, speed = 1, fadeIn = 0.15, life = 0.7, fadeOut = 0.25 })
		task.delay(0.06, function()
			local heldHandle = data.heldHandle()
			if not heldHandle or not live() then
				return
			end

			local attachment = Instance.new("Attachment")
			attachment.Parent = heldHandle
			local attachment2 = Instance.new("Attachment")
			attachment2.WorldPosition = tipOf(heldHandle)
			attachment2.Parent = heldHandle
			local trail = Instance.new("Trail")
			trail.Attachment0 = attachment
			trail.Attachment1 = attachment2
			trail.Lifetime = 0.12
			trail.LightEmission = 1
			trail.LightInfluence = 0
			trail.FaceCamera = false

			local spearId = heldHandle.Parent and heldHandle.Parent:GetAttribute("SpearId")
			local v = if WeaponStyle.Has(spearId) then WeaponStyle.Get(spearId) else nil
			trail.Color = if v then WeaponStyle.Trail(spearId) else ColorSequence.new(color3, color)
			trail.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.55),
				NumberSequenceKeypoint.new(1, 1),
			})
			trail.Parent = heldHandle
			currentTrail = trail
			local pointLight = Instance.new("PointLight")
			pointLight.Color = if v and v.accent then v.accent else color2
			pointLight.Range = 8
			pointLight.Brightness = 0
			pointLight.Shadows = false
			pointLight.Parent = attachment2
			TweenService:Create(
				pointLight,
				TweenInfo.new(t.Release - t.Grab, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Brightness = 2.2 }
			):Play()
			currentPointLight = pointLight
			emitter2 = emitter(attachment2, {
				LockedToPart = true, Shape = Enum.ParticleEmitterShape.Sphere, ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
				ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, Speed = NumberRange.new(3, 5), Lifetime = NumberRange.new(0.15, 0.25),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.06),
					NumberSequenceKeypoint.new(0.7, 0.2),
					NumberSequenceKeypoint.new(1, 0),
				}),
				Rate = 30,
			})
			rings[1] = SplitFX.NewRing(perfectThrowFX, color2, 0.12)
			rings[2] = SplitFX.NewRing(perfectThrowFX, white, 0.12)
			rings[3] = SplitFX.NewRing(perfectThrowFX, color2, 0.12)
			table.insert(list, function()
				attachment:Destroy()
				attachment2:Destroy()
				trail:Destroy()
			end)
		end)
	end
	function functions.Charge()
		v5 = 2
		v4 = 1
		local difference = t.Release - t.Charge
		CineAudio.Play("Riser", {
			vol = 0.55,
			startAt = math.max(0, 4.05 - difference),
			life = difference + 0.04,
			fadeOut = 0.04,
		})
		CineAudio.Play("Crackle", { vol = 0.4, speed = 1.15, life = difference + 0.05, fadeOut = 0.08 })
		if emitter2 then emitter2.Rate = 80 end
		particleEmitter.TimeScale = 1
		particleEmitter2.TimeScale = 1
		for _, emitter3 in ipairs(emitters) do
			emitter3.TimeScale = 1
			emitter3.Rate = 6
		end
	end
	function functions.Swoosh() end
	function functions.Release()
		v5 = 0
		v4 = 0
		for _, bolt in ipairs(bolts2) do
			bolt:hide()
		end
		for _, bolt in ipairs(bolts3) do
			bolt:hide()
		end
		for _, bolt in ipairs(bolts) do
			bolt:hide()
		end
		for _, ring in ipairs(rings) do
			if ring.anchor.Parent then ring.anchor:Destroy() end
		end
		table.clear(rings)
		if emitter2 then emitter2.Rate = 0 end
		if currentTrail then currentTrail.Enabled = false end
		local split = data.isSplit and data.isSplit()

		CineAudio.Play("Zap", { vol = 0.55, speed = 1, life = 1.2 })
		CineAudio.Play("Streak2", { vol = 0.8, speed = 1.35, life = 0.8, fadeOut = 0.3 })
		CineAudio.Play("Streak", { vol = 0.55, speed = 1.15, life = 0.9, fadeOut = 0.35 })
		if split then
			CineAudio.Play("SplitBlast", { vol = 0.4, speed = 1.2, life = 1.4 })
		else
			CineAudio.Play("SplitBoom", { vol = 0.72, speed = 1.05, life = 2.4, fadeOut = 1.1 })
			CineAudio.Play("SplitBlast", { vol = 0.3, speed = 1, life = 1.3 })
		end
		CineAudio.DuckMusic(1, 1.5)
		setTrails(false)
		fn(false)
		CinematicOverlay.BarsTo(0, 0.7)
		if not live() then
			return
		end
		local position = if rightHand then rightHand.Position else root.Position + Vector3.new(0, 4, 0)
		for i, bolt in ipairs(bolts4) do
			local unit3 = (
				unit * random:NextNumber(0.3, 1)
				+ unit2 * random:NextNumber(-1, 1)
				+ Vector3.yAxis * random:NextNumber(-0.6, 1)
			).Unit
			bolt:set(position, position + unit3 * random:NextNumber(3, 6.5), random, 0.28, 1, i % 2 == 0)
		end
		task.delay(0.07, function()
			for i, bolt in ipairs(bolts4) do
				if i <= 3 and live() then
					local position2 = if rightHand then rightHand.Position else position
					bolt:set(
						position2,
						position2
							- unit * random:NextNumber(2, 4)
							+ Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1), random:NextNumber(-1, 1)),
						random,
						0.3,
						0.7,
						true
					)
				else
					bolt:hide()
				end
			end
		end)
		task.delay(0.16, function()
			for _, bolt in ipairs(bolts4) do
				bolt:hide()
			end
		end)
		pulseRing(position + unit * 1.5, color2, 4.5, 0.35, 0.28, unit)
		local part3 = newPart(perfectThrowFX, {
			Name = "ReleaseStreaks",
			Transparency = 1,
			Size = Vector3.new(0.5, 0.5, 0.5),
			CFrame = CFrame.lookAt(position, position + unit),
		})
		local particleEmitter3 = emitter(part3, {
			EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(14, 14),
			Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-3), Speed = NumberRange.new(40, 70),
			Lifetime = NumberRange.new(0.15, 0.3), Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.3),
				NumberSequenceKeypoint.new(1, 0.05),
			}),
		})
		particleEmitter3:Emit(26)
		emitter(part3, { Speed = NumberRange.new(10, 20), Drag = 5, Lifetime = NumberRange.new(0.2, 0.4) }):Emit(24)
		local pointLight2 = Instance.new("PointLight")
		pointLight2.Color = color2
		pointLight2.Range = 18
		pointLight2.Brightness = 6
		pointLight2.Shadows = false
		pointLight2.Parent = part3
		TweenService:Create(pointLight2, TweenInfo.new(0.35), { Brightness = 0 }):Play()
		Debris:AddItem(part3, 0.8)
		screenFlash(0.22, 0.25)
		ThrowCamera.Kick(if split then 5 else 8, if reducedMotion then 0.06 else 0.22, 6)
		TweenService:Create(perfectAura, TweenInfo.new(0.5), { FillTransparency = 1, OutlineTransparency = 1 }):Play()
		particleEmitter.Rate = 0
		for _, emitter3 in ipairs(emitters) do
			emitter3.Rate = 0
		end
		TweenService:Create(pointLight, TweenInfo.new(0.5), { Brightness = 0 }):Play()

		task.delay(1.2000000000000002, function()
			if count == thisCount then PerfectThrow.Cancel() end
		end)
	end

	currentCamera.CameraType = Enum.CameraType.Scriptable
	local function centre()
		return if upperTorso then upperTorso.Position else root.Position + Vector3.yAxis
	end
	local function orbitPos(origin: Vector3, degrees: number, p: number, y: number)
		local angle = math.rad(degrees)
		return origin + (-unit * math.cos(angle) + unit2 * math.sin(angle)) * p + Vector3.new(0, y, 0)
	end
	local offset = cframe.Position - root.Position
	local v8 = math.deg(math.atan2(offset:Dot(unit2), offset:Dot(-unit)))
	local length = math.max(4, math.sqrt(offset:Dot(unit) ^ 2 + offset:Dot(unit2) ^ 2))
	local y2 = offset.Y - 1
	local position = cframe.Position
	local target = centre()
	RunService:BindToRenderStep("PerfectThrowCam", Enum.RenderPriority.Camera.Value + 4, function()
		if not live() or data.isHandedOff() then
			RunService:UnbindFromRenderStep("PerfectThrowCam")
			return
		end
		local result = now()
		local origin = centre()
		local _ = origin.Y - (y + 4.5)
		local currentOrigin = origin
		local vector3 = Vector3.new(origin.X, y, origin.Z)
		local v, v9

		if result < t.Liftoff then
			local ratio = result / t.Liftoff
			local alpha = inOutCubic(ratio)
			v = orbitPos(origin, v8 + (142 - v8) * alpha, length + (12 - length) * alpha, y2 + (-1.6 - y2) * alpha)
			currentOrigin = origin:Lerp(vector3 + Vector3.new(0, 2.2, 0), alpha)
			v9 = 4 * alpha
		elseif result < t.Strike2 then
			local ratio = (result - t.Liftoff) / (t.Strike2 - t.Liftoff)
			local smoothed = smooth(ratio)
			local lerped = (vector3 + Vector3.new(0, 2.2, 0)):Lerp(origin, smooth(smoothed * 1.15))
			local y3 = vector3.Y + 2.4 + (origin.Y - vector3.Y - 2.4) * 0.8 * smoothed
			local degrees = 142 - 18 * smoothed
			local v10 = 12 - 4.2 * smoothed
			local angle = math.rad(degrees)
			local vector = lerped + (-unit * math.cos(angle) + unit2 * math.sin(angle)) * v10 + Vector3.zero

			v = Vector3.new(vector.X, y3, vector.Z)
			currentOrigin = lerped
			v9 = 4 - 5 * smoothed
		elseif result < t.Apex then
			local ratio = (result - t.Strike2) / (t.Apex - t.Strike2)
			local smoothed = smooth(ratio)
			v = orbitPos(origin, 124 - 12 * smoothed, 7.8 - 1.6 * smoothed, -1.2 - 0.3 * smoothed)
			v9 = -1 - 1.5 * smoothed
		elseif result < t.Grab then
			local ratio = (result - t.Apex) / (t.Grab - t.Apex)
			local smoothed = smooth(ratio)
			v = orbitPos(origin, 112 + 26 * smoothed, 6.2 + 5.8 * smoothed, -1.5 - 1.7 * smoothed)
			v9 = -2.5 + 4.5 * smoothed
		elseif result < t.Swoosh then
			local ratio = (result - t.Grab) / (t.Swoosh - t.Grab)
			local smoothed = smooth(ratio)
			local heldHandle = data.heldHandle()
			local v10 = if heldHandle then heldHandle.Position else origin
			local sum = origin
				+ (-unit * -0.743144825477394 + unit2 * 0.6691306063588583) * 12
				+ Vector3.new(0, -3.2, 0)

			local degrees = 118 - 8 * smoothed
			local v11 = 6.4 - 0.8 * smoothed
			local angle = math.rad(degrees)
			local sum2 = origin + (-unit * math.cos(angle) + unit2 * math.sin(angle)) * v11 + Vector3.new(0, 0.5, 0)
			local v12 = smoothed * 2.2
			local alpha = smooth(v12)
			v = sum:Lerp(sum2, alpha)
			currentOrigin = origin:Lerp(origin:Lerp(v10, 0.45), alpha)
			v9 = 2 - 8 * alpha
		else
			local ratio = (result - t.Swoosh) / (t.Release - t.Swoosh)
			local alpha = inOutCubic(ratio)
			local heldHandle = data.heldHandle()
			local v10 = if heldHandle then heldHandle.Position else origin
			local sum = origin
				+ (-unit * -0.3420201433256687 + unit2 * 0.9396926207859084) * 5.6
				+ Vector3.new(0, 0.5, 0)

			local sum2 = v10 - unit * 6.5 + Vector3.new(0, 1.4, 0) + unit2 * 1.1
			v = sum:Lerp(sum2, alpha)
			currentOrigin = origin:Lerp(v10 + unit * 24 + Vector3.new(0, 1.5, 0), alpha)
			v9 = -6 * (1 - alpha) + math.sin(alpha * math.pi) * 8
		end

		raycastParams.FilterDescendantsInstances = { character, effectsFolder() }
		local raycastResult = Workspace:Raycast(origin, v - origin, raycastParams)
		if raycastResult and raycastResult.Instance:IsA("BasePart") and raycastResult.Instance.Transparency < 0.9 then
			v = raycastResult.Position + (origin - v).Unit * 0.4
		end

		position = position:Lerp(v, 0.55)
		target = target:Lerp(currentOrigin, 0.6)
		local cframe = CFrame.lookAt(position, target)
		local now2 = os.clock()
		if now2 < endTime2 then
			local max = v6 * ((endTime2 - now2) / currentSeconds)
			cframe *= CFrame.new(random:NextNumber(-max, max), random:NextNumber(-max, max), 0)
		end
		local v10 = math.exp(-(now2 - lastTime2) * 9)
		currentCamera.CFrame = cframe
		currentCamera.FieldOfView = fieldOfView + v9 + v7 * v10

		local duration = if result > t.Apex and result < t.Charge then 0.085 else 0.045
		if duration > now2 - lastTime then return end
		lastTime = now2
		local flag = now2 < endTime
		for i, item in ipairs(list2) do
			local bolt = bolts[i]
			local flag2 = v4 >= 3 or v4 == 2 and i <= 7 or v4 == 1 and i <= 2 and random:NextNumber() < 0.35
			if flag then flag2 = i <= (if v4 >= 3 then 9 else 7) end
			if flag2 and item[1] and item[2] and random:NextNumber() < (if flag then 1 else 0.7) then
				bolt:set(
					surface(item[1], 1.1),
					surface(item[2], 1.1),
					random,
					if v4 == 1 then 0.35 else 0.28,
					if flag then 1 else 0.8,
					random:NextNumber() < 0.5
				)
			else
				bolt:hide()
			end
		end
		local heldHandle = data.heldHandle()
		if v5 > 0 and heldHandle and set.Grab then
			local result2 = tipOf(heldHandle)
			local difference = result2 - heldHandle.Position
			for i, bolt in ipairs(bolts2) do
				if i <= (if v5 == 2 then 4 else 2) and random:NextNumber() < 0.85 then
					local number = random:NextNumber(-0.5, 0.6)
					local position2 = heldHandle.Position + difference * number
					local position3 = heldHandle.Position
						+ difference * math.min(1, number + random:NextNumber(0.25, 0.6))
						+ Vector3.new(
							random:NextNumber(-0.3, 0.3),
							random:NextNumber(-0.3, 0.3),
							random:NextNumber(-0.3, 0.3)
						)
					bolt:set(position2, position3, random, 0.35, if v5 == 2 then 1 else 0.7, random:NextNumber() < 0.5)
				else
					bolt:hide()
				end
			end

			for i, bolt in ipairs(bolts3) do
				if v5 == 1 and upperTorso and random:NextNumber() < 0.8 then
					bolt:set(
						surface(if i == 1 then upperTorso else leftUpperArm, 1),
						heldHandle.Position + difference * random:NextNumber(0, 0.8),
						random,
						0.25,
						0.85,
						i == 2
					)
				else
					bolt:hide()
				end
			end

			for i, ring in ipairs(rings) do
				local remainder = (now2 * 1.6 + i / #rings) % 1
				local position2 = heldHandle.Position + difference * (-0.4 + 1.4 * remainder)
				ring:set(
					CFrame.lookAt(position2, position2 + difference),
					0.32 * (1 - 0.5 * remainder),
					0.15 + 0.8 * remainder,
					0.1
				)
			end
		elseif set.Grab == nil then
			for _, bolt in ipairs(bolts3) do
				bolt:hide()
			end
		end
	end)
	table.insert(list, function()
		RunService:UnbindFromRenderStep("PerfectThrowCam")
		if not data.isHandedOff() then currentCamera.FieldOfView = fieldOfView end
		CineAudio.DuckMusic(1, 0.6)
	end)
end

return PerfectThrow