local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TrainingConfig = require(Shared:WaitForChild("TrainingConfig"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local SpearAnimations = require(script.Parent:WaitForChild("ThrowModules"):WaitForChild("SpearAnimations"))

local TrainingSpecial = require(script.Parent:WaitForChild("ThrowModules"):WaitForChild("TrainingSpecial"))
local list = {}
local Assets = ReplicatedStorage:WaitForChild("Assets")
local Sounds = Assets:WaitForChild("Sounds")
local vfx = Assets:WaitForChild("VFX")
local TrainingThrow = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("TrainingThrow")

local LocalPlayer = Players.LocalPlayer
local Effects = Workspace:WaitForChild("Effects")
local random = Random.new()

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(22, 20, 32)
local color2 = Color3.fromRGB(255, 200, 70)

local function tween(instance, duration: number, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end

local function serverNow(): number
	return Workspace:GetServerTimeNow()
end

local fn

local function highFx(): boolean
	local success, result = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel
	end)
	return not success or result == Enum.SavedQualitySetting.Automatic or result.Value >= 4
end
local colorSequence = ColorSequence.new(Color3.fromRGB(255, 220, 110), Color3.fromRGB(190, 120, 255))

local counts = {}
local function sound2D(childName: string, value: number?, value2: number?)
	local sound = Sounds:FindFirstChild(childName)
	if not sound then return end
	if (counts[childName] or 0) >= 3 then return end
	counts[childName] = (counts[childName] or 0) + 1
	task.delay(0.35, function() counts[childName] = math.max(0, (counts[childName] or 1) - 1) end)
	local soundClone = sound:Clone()
	soundClone.PlaybackSpeed = sound.PlaybackSpeed * (value or 1)
	soundClone.Volume *= value2 or 1
	soundClone.Parent = SoundService
	soundClone:Play()

	local maxLen = tonumber(sound:GetAttribute("MaxLen"))
	if maxLen and maxLen > 0.08 then
		task.delay(math.max(0, maxLen / soundClone.PlaybackSpeed - 0.04), function()
			if soundClone.Parent then
				tween(soundClone, 0.04, { Volume = 0 }, Enum.EasingStyle.Linear)
			end
			task.delay(0.045, function()
				if soundClone.Parent then soundClone:Stop() end
			end)
		end)
	end
	Debris:AddItem(soundClone, math.max(2, soundClone.TimeLength / soundClone.PlaybackSpeed + 0.5))
end

local function v2(childName: string): boolean
	local sound = Sounds:FindFirstChild(childName)
	return sound ~= nil and sound:IsA("Sound") and sound.SoundId ~= ""
end
local function sfx(childName: string, childName2: string?, value: number?, value2: number?)
	if v2(childName) then
		sound2D(childName, value, value2)
	elseif childName2 then
		sound2D(childName2, value, value2)
	end
end

local function sound3D(childName: string, worldPosition: Vector3, value: number?, value2: number?)
	local sound = Sounds:FindFirstChild(childName)
	if not sound then return end
	local attachment = Instance.new("Attachment")
	attachment.WorldPosition = worldPosition
	attachment.Parent = Workspace.Terrain
	local soundClone = sound:Clone()
	soundClone.PlaybackSpeed = sound.PlaybackSpeed * (value or 1)
	soundClone.Volume *= value2 or 1
	soundClone.Parent = attachment
	soundClone:Play()
	Debris:AddItem(attachment, 3)
end

local count = 0
local function remoteImpact(worldPosition: Vector3)
	if count >= 2 then return end
	local currentCamera = Workspace.CurrentCamera
	if (currentCamera.CFrame.Position - worldPosition).Magnitude > 60 then return end

	local childName = v2("TrainFinal_Impact") and "TrainFinal_Impact" or "TrainHit"
	local sound = Sounds:FindFirstChild(childName)
	if not sound then return end
	count += 1
	task.delay(0.3, function() count -= 1 end)
	local attachment = Instance.new("Attachment")
	attachment.WorldPosition = worldPosition
	attachment.Parent = Workspace.Terrain
	local soundClone = sound:Clone()
	soundClone.RollOffMode = Enum.RollOffMode.InverseTapered
	soundClone.RollOffMinDistance = 8
	soundClone.RollOffMaxDistance = 55
	soundClone.Volume *= 0.55
	soundClone.PlaybackSpeed = sound.PlaybackSpeed * random:NextNumber(0.96, 1.04)
	soundClone.Parent = attachment
	soundClone:Play()
	local maxLen = tonumber(sound:GetAttribute("MaxLen"))
	if maxLen and maxLen > 0.08 then
		task.delay(maxLen / soundClone.PlaybackSpeed, function()
			if soundClone.Parent then soundClone:Stop() end
		end)
	end
	Debris:AddItem(attachment, 1.5)
end

local function stationFor(userId: number)
	for _, model in ipairs(CollectionService:GetTagged("TrainingStation")) do
		if model:IsA("Model") and model:GetAttribute("OwnerUserId") == userId and model:IsDescendantOf(Workspace) then
			return model
		end
	end
	return nil
end

local function setHeldHidden(character, heldHidden: boolean)
	for _, childName in ipairs({ "EquippedSpear", "EquippedSpearL" }) do
		local child = character:FindFirstChild(childName)
		if child then
			for _, part in ipairs(child:GetDescendants()) do
				if part:IsA("BasePart") then
					part.LocalTransparencyModifier = if heldHidden then 1 else 0
				end
			end
		end
	end
end

local WeaponStyle = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("WeaponStyle"))
local function isTwins(character): boolean
	return character ~= nil
		and WeaponStyle.DualSet(character:GetAttribute("SpearId")) ~= nil
		and character:FindFirstChild("EquippedSpearL") ~= nil
end

local function fadeModel(instance, value: number, value2: number, duration: number, callback)
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = value
	local parts = {}
	for _, part in ipairs(instance:GetDescendants()) do
		if part:IsA("BasePart") then table.insert(parts, part) end
	end
	numberValue.Changed:Connect(function(localTransparencyModifier)
		for _, part in ipairs(parts) do
			part.LocalTransparencyModifier = localTransparencyModifier
		end
	end)
	local tween2 = tween(numberValue, duration, { Value = value2 })
	tween2.Completed:Connect(function()
		numberValue:Destroy()
		if callback then callback() end
	end)
end

local particleEmitter = Instance.new("ParticleEmitter")
particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
particleEmitter.LightEmission = 1
particleEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 240, 170), Color3.fromRGB(255, 160, 50))
particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0) })
particleEmitter.Lifetime = NumberRange.new(0.25, 0.45)
particleEmitter.Speed = NumberRange.new(10, 22)
particleEmitter.SpreadAngle = Vector2.new(70, 70)
particleEmitter.Drag = 5
particleEmitter.Acceleration = Vector3.new(0, -26, 0)
particleEmitter.Rate = 0
particleEmitter.Enabled = false

local function burst(position: Vector3, vector3: Vector3, count: number, color)
	local attachment = Instance.new("Attachment")
	attachment.WorldCFrame = CFrame.lookAt(position, position + vector3) * CFrame.Angles(math.rad(-90), 0, 0)
	attachment.Parent = Workspace.Terrain
	local particleEmitterClone = particleEmitter:Clone()
	if color then particleEmitterClone.Color = color end
	particleEmitterClone.Parent = attachment
	particleEmitterClone:Emit(count)
	local impactDust = vfx:FindFirstChild("ImpactDust")
	if impactDust and count >= 10 then
		for _, emitter in ipairs(impactDust:GetChildren()) do
			if emitter:IsA("ParticleEmitter") then
				local emitterClone = emitter:Clone()
				emitterClone.Parent = attachment
				emitterClone:Emit(4)
			end
		end
	end
	Debris:AddItem(attachment, 1.5)
end

local function flashRing(position: Vector3, vector3: Vector3, color: Color3?)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Cylinder
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color or color2
	part.Transparency = 0.15
	part.Size = Vector3.new(0.08, 1.4, 1.4)
	part.CFrame = CFrame.lookAt(position, position + vector3) * CFrame.Angles(0, math.rad(90), 0)
	part.Parent = Effects
	tween(part, 0.3, { Size = Vector3.new(0.08, 8, 8), Transparency = 1 }, Enum.EasingStyle.Quad)
	Debris:AddItem(part, 0.35)
end

local nameSet = { TargetFace = true, Ring = true, TargetBoard = true }
local dict = {}
local function shakeTarget(instance, vector: Vector3, power: number?)
	local power2 = math.clamp(power or 1, 0.5, 2.2)
	local v = dict[instance]

	if v and v.tier ~= instance:GetAttribute("Tier") then
		if v.conn then v.conn:Disconnect() end
		v = nil
		dict[instance] = nil
	end
	if not v then
		v = { base = {}, conn = nil, tier = instance:GetAttribute("Tier") }
		for _, part in ipairs(instance:GetChildren()) do
			if part:IsA("BasePart") and nameSet[part.Name] then v.base[part] = part.CFrame end
		end

		for _, part in ipairs(instance:GetDescendants()) do
			if part:IsA("BasePart") and part:GetAttribute("TargetKick") == true then
				v.base[part] = part.CFrame
			end
		end
		dict[instance] = v
		instance.Destroying:Connect(function() dict[instance] = nil end)
	end
	if v.conn then v.conn:Disconnect() end
	local cross = vector:Cross(Vector3.yAxis)
	local unit = if cross.Magnitude > 0.01 then cross.Unit else Vector3.xAxis
	local startTime = os.clock()
	v.conn = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime
		local v3 = if elapsed < 0.4 then math.exp(-elapsed * 11) * math.cos(elapsed * 50) else 0
		local position = Vector3.zero
		local count = 0
		for _, v4 in pairs(v.base) do
			position += v4.Position
			count += 1
		end
		if count > 0 then position /= count end
		local cframe = CFrame.new(vector * 0.35 * power2 * v3)
			* CFrame.new(position)
			* CFrame.fromAxisAngle(unit, power2 * -0.09 * v3)
			* CFrame.new(-position)
		for k, v4 in pairs(v.base) do
			k.CFrame = cframe * v4
		end
		if elapsed >= 0.4 then
			for k, cframe2 in pairs(v.base) do
				k.CFrame = cframe2
			end
			if v.conn then
				v.conn:Disconnect()
				v.conn = nil
			end
		end
	end)
end

local trainingPopups = Instance.new("ScreenGui")
trainingPopups.Name = "TrainingPopups"
trainingPopups.ResetOnSpawn = false
trainingPopups.DisplayOrder = 6
trainingPopups.Parent = LocalPlayer:WaitForChild("PlayerGui")

local function hudScale(): number
	return math.clamp(Workspace.CurrentCamera.ViewportSize.Y / 1000, 0.6, 1.1)
end

local function powerChip(): Instance?
	local currencyHUD = LocalPlayer.PlayerGui:FindFirstChild("CurrencyHUD")
	return currencyHUD and currencyHUD:FindFirstChild("PowerChip", true)
end

local function levelChip(): Instance?
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	local levelHUD = playerGui and (playerGui:FindFirstChild("LevelHUD") or playerGui:FindFirstChild("CurrencyHUD"))

	local powerCounter = levelHUD and levelHUD:FindFirstChild("PowerCounter", true)
	if powerCounter and powerCounter.Visible then return powerCounter end
	return levelHUD and levelHUD:FindFirstChild("LevelSlot", true)
end

local directPower = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PowerConfig")).DirectPower == true

local states = {}
local function shakeChip(instance, amp: number)
	local state = states[instance]
	if state then
		state.t0, state.amp = os.clock(), math.max(amp, state.amp * 0.5)
		return
	end
	local state2 = {
		t0 = os.clock(),
		amp = amp,
		base = instance.Rotation,
		side = if random:NextNumber() < 0.5 then -1 else 1,
	}
	states[instance] = state2
	state2.conn = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - state2.t0
		if elapsed > 0.3 or not instance.Parent then
			state2.conn:Disconnect()
			states[instance] = nil
			if instance.Parent then instance.Rotation = state2.base end
			return
		end
		instance.Rotation = state2.base + state2.side * state2.amp * math.exp(-elapsed * 16) * math.sin(elapsed * 55)
	end)
end
local function bumpPowerChip(shownPower: number?)
	local instance = powerChip()
	if not instance then return end

	if shownPower then instance:SetAttribute("ShownPower", shownPower) end
	local uiScale = instance:FindFirstChildOfClass("UIScale")
	if uiScale then
		uiScale.Scale = 1.14
		tween(uiScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
	end
end

local gain
task.spawn(function()
	local levelBarHUD = script.Parent:WaitForChild("LevelBarHUD", 10)
	gain = levelBarHUD and levelBarHUD:WaitForChild("Gain", 10)
end)

local function textLabel(parent, text: string, textSize: number, textColor: Color3, thickness: number)
	local textLabel2 = Instance.new("TextLabel")
	textLabel2.BackgroundTransparency = 1
	textLabel2.Font = FredokaOne
	textLabel2.Text = text
	textLabel2.TextSize = textSize
	textLabel2.TextColor3 = textColor
	textLabel2.Parent = parent
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = thickness
	uiStroke.Color = color
	uiStroke.Parent = textLabel2
	return textLabel2
end

local lastTime = 0

local currentValue

local function popup(instance, data)
	local head = instance:FindFirstChild("Head")
	local currentCamera = Workspace.CurrentCamera
	if not head then return end
	if directPower then
		local xp = tonumber(data.XP) or 0
		if xp <= 0 then return end
		local currentValue2 = currentValue
		if
			currentValue2
			and not currentValue2.flying
			and currentValue2.f.Parent
			and os.clock() - currentValue2.t < (if data.Half == 2 then 0.45 else 0.2)
			and not data.Big
			and not currentValue2.big
		then
			currentValue2.amount += xp
			currentValue2.main.Text = "+" .. NumberFormat.Abbreviate(currentValue2.amount)
			if data.Sub and currentValue2.sub then currentValue2.sub.Text = data.Sub end
			currentValue2.sc.Scale = 1.22
			tween(currentValue2.sc, 0.16, { Scale = 1 }, Enum.EasingStyle.Back)
			return
		end
	end
	local screenPoint, onScreen = currentCamera:WorldToScreenPoint(
		head.Position + Vector3.new(0, if directPower then 0.4 else 2.6, 0)
	)
	if not onScreen then return end
	local product = hudScale() * (if directPower then data.Big and 2.25 or 1.3 else data.Big and 1.2 or 1.08)
	local vector2

	if directPower then
		local sign = -1
		local model = stationFor(LocalPlayer.UserId)
		local targetFace = model and model:FindFirstChild("TargetFace", true)
		if targetFace then
			local currentCameraScreenPoint = currentCamera:WorldToScreenPoint(targetFace.Position)
			sign = if currentCameraScreenPoint.X > screenPoint.X then -1 else 1
		end
		vector2 = Vector2.new(
			screenPoint.X + sign * 130 * product + random:NextNumber(-8, 8) * product,
			screenPoint.Y - product * 10 + random:NextNumber(-6, 6) * product
		)
		if data.Big then
			local viewportSize = currentCamera.ViewportSize
			local absoluteSize = trainingPopups.AbsoluteSize
			local x = if absoluteSize.X > 10 then absoluteSize.X else viewportSize.X
			local y = if absoluteSize.Y > 10 then absoluteSize.Y else viewportSize.Y
			vector2 = Vector2.new(
				x * 0.5 + random:NextNumber(-0.09, 0.09) * x,
				y * 0.4 + random:NextNumber(-0.06, 0.05) * y
			)
		end
	else
		vector2 = Vector2.new(
			screenPoint.X + random:NextNumber(-70, 70) * product,
			screenPoint.Y + random:NextNumber(-20, 12) * product
		)
	end

	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromOffset(vector2.X, vector2.Y)
	frame.Size = UDim2.fromOffset(product * 150, product * 52)
	frame.BackgroundTransparency = 1

	local product2 = (random:NextNumber() < 0.5 and -1 or 1)
		* (if data.Big then random:NextNumber(3, 7) else random:NextNumber(4, 11))
	frame.Rotation = if directPower then product2 * 1.6 else random:NextNumber(-9, 9)
	frame.Parent = trainingPopups
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0.2
	uiScale.Parent = frame

	local v = directPower or type(data.Power) == "number" and data.Power > 0
	local amount = if directPower then tonumber(data.XP) or 0 else tonumber(data.Power) or 0
	if directPower and amount <= 0 then return end
	if v then
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = HudAssets.Icons.Power
		imageLabel.ScaleType = Enum.ScaleType.Fit
		imageLabel.Size = UDim2.fromOffset(product * 36, product * 36)
		imageLabel.Position = UDim2.fromOffset(product * -1, 0)
		imageLabel.Parent = frame
	else
		local frame2 = Instance.new("Frame")
		frame2.Size = UDim2.fromOffset(product * 34, product * 24)
		frame2.Position = UDim2.fromOffset(0, product * 5)
		frame2.BackgroundColor3 = white
		frame2.BorderSizePixel = 0
		frame2.Parent = frame
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0, product * 7)
		uiCorner.Parent = frame2
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = 90
		uiGradient.Color = ColorSequence.new(Color3.fromRGB(150, 236, 255), Color3.fromRGB(40, 130, 240))
		uiGradient.Parent = frame2
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Thickness = product * 2.2
		uiStroke.Color = color
		uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		uiStroke.Parent = frame2
		textLabel(frame2, "XP", product * 17, white, product * 1.8).Size = UDim2.fromScale(1, 1)
	end
	local main = textLabel(
		frame,
		if directPower then (tonumber(amount) or 0) <= 0 and "MAX" or "+" .. NumberFormat.Abbreviate(amount) elseif v then "+" .. NumberFormat.Abbreviate(data.Power) .. " Power" else "+" .. NumberFormat.Abbreviate(data.XP or 1) .. " XP",
		product * 27,
		if v then Color3.fromRGB(255, 226, 120) else Color3.fromRGB(150, 232, 255),
		product * 2.6
	)
	main.TextXAlignment = Enum.TextXAlignment.Left
	main.Position = UDim2.fromOffset(product * 40, 0)
	main.Size = UDim2.fromOffset(product * 110, product * 30)

	local sub = textLabel(
		frame,
		if directPower then data.Sub or "" else v and "LEVEL UP!" or data.Sub or "",
		product * 17,
		if typeof(data.Tint) == "Color3" and (directPower or not v) then data.Tint elseif directPower then Color3.fromRGB(255, 226, 120) else Color3.fromRGB(150, 232, 255),
		product * 2
	)
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.Position = UDim2.fromOffset(product * 42, product * 28)
	sub.Size = UDim2.fromOffset(product * 100, product * 20)
	local v3 = if directPower
		then {
			f = frame,
			main = main,
			sub = sub,
			sc = uiScale,
			amount = amount,
			t = os.clock(),
			flying = false,
			big = data.Big == true,
		}
		else nil
	if v3 then currentValue = v3 end

	if directPower and data.Big and typeof(data.Top) == "Color3" then
		local colors = {
			Color3.fromRGB(255, 70, 96), Color3.fromRGB(255, 146, 44), Color3.fromRGB(255, 220, 60), Color3.fromRGB(80, 222, 110),
			Color3.fromRGB(48, 204, 255), Color3.fromRGB(86, 116, 255), Color3.fromRGB(184, 84, 255), Color3.fromRGB(255, 84, 200),
		}

		local v4

		if (tonumber(data.Mult) or 0) >= 50 then
			v4 = colors
		else
			v4 = { data.Top, data.Top:Lerp(white, 0.6), data.Bot or data.Top, data.Top:Lerp(data.Bot or data.Top, 0.5) }
		end
		local function at(x: number)
			local len = #v4
			local product = x % 1 * len
			local rounded = math.floor(product)
			local alpha = product - rounded
			alpha = alpha * alpha * (3 - alpha * 2)
			return v4[rounded % len + 1]:Lerp(v4[(rounded + 1) % len + 1], alpha)
		end
		main.TextColor3 = white
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = 20
		uiGradient.Parent = main
		local startTime = os.clock()
		local renderSteppedConnection
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if not main.Parent or not frame.Parent then
				renderSteppedConnection:Disconnect()
				return
			end
			local v = (os.clock() - startTime) * 0.9
			local colorSequenceKeypoints = {}
			for i = 0, 8 do
				table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(i / 8, at(v + i / 8 * 0.7)))
			end
			uiGradient.Color = ColorSequence.new(colorSequenceKeypoints)
		end)
	end

	tween(uiScale, 0.16, { Scale = 1.18 }, Enum.EasingStyle.Back)
	task.delay(0.16, function()
		tween(uiScale, 0.1, { Scale = 1 })
	end)
	local v4 = if directPower and data.Big then 0.3 else 0
	tween(frame, (directPower and 0.3 or 0.32) + v4, {
		Position = UDim2.fromOffset(vector2.X, vector2.Y - (directPower and 22 or 30) * product),
		Rotation = if directPower then product2 else 0,
	}, Enum.EasingStyle.Quad)
	task.delay((directPower and 0.34 or 0.36) + v4, function()
		if v3 then
			v3.flying = true
			if currentValue == v3 then currentValue = nil end
		end
		local guiObject = if directPower then levelChip() elseif v then powerChip() else levelChip()
		if not guiObject or not frame.Parent then
			tween(frame, 0.25, { Position = frame.Position - UDim2.fromOffset(0, 20) })
			tween(uiScale, 0.25, { Scale = 0 })
			Debris:AddItem(frame, 0.3)
			return
		end
		local position = guiObject.AbsolutePosition + guiObject.AbsoluteSize / 2
		tween(
			frame,
			0.34,
			{ Position = UDim2.fromOffset(position.X, position.Y) },
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.In
		)
		tween(uiScale, 0.34, { Scale = 0.35 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.34, function()
			frame:Destroy()
			if directPower and guiObject.Parent then
				shakeChip(guiObject, if data.Big then 3.2 else 1.6)
			end
			if v and not directPower then bumpPowerChip(data.PowerTotal) end

			local _ = ((data.Streak or 1) - 1) % 12

			lastTime = os.clock()
		end)
	end)
end

local MachineTierFx = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("MachineTierFx"))

local lastTime2 = 0
local function levelRing(instance)
	if os.clock() - lastTime2 < 0.35 then return end
	lastTime2 = os.clock()
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	if not humanoidRootPart or not humanoid then return end
	local y = humanoidRootPart.Position.Y - humanoidRootPart.Size.Y / 2 - humanoid.HipHeight + 0.12
	local levelWave = Instance.new("Part")
	levelWave.Name = "LevelWave"
	levelWave.Shape = Enum.PartType.Cylinder
	levelWave.Anchored = true
	levelWave.CanCollide = false
	levelWave.CanQuery = false
	levelWave.CanTouch = false
	levelWave.CastShadow = false
	levelWave.Material = Enum.Material.Neon
	levelWave.Color = Color3.fromRGB(255, 214, 96)
	levelWave.Transparency = 0.35
	levelWave.Size = Vector3.new(0.05, 2.5, 2.5)
	levelWave.CFrame = CFrame.new(humanoidRootPart.Position.X, y, humanoidRootPart.Position.Z)
		* CFrame.Angles(0, 0, math.rad(90))
	levelWave.Parent = Effects
	tween(levelWave, 0.5, { Size = Vector3.new(0.05, 10, 10), Transparency = 1 }, Enum.EasingStyle.Quart)
	Debris:AddItem(levelWave, 0.55)
	if highFx() then
		burst(
			Vector3.new(humanoidRootPart.Position.X, y + 0.3, humanoidRootPart.Position.Z),
			Vector3.yAxis,
			10,
			colorSequence
		)
	end
end

local function impact(instance, trainingSpear, position: Vector3, vector: Vector3, flag: boolean, character, data)
	local flag2 = data.Half == 2
	if flag and not flag2 then
		pcall(function()
			require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PadKit")).Rumble("tick")
		end)
	end

	local combo = data.Combo
	local power
	if combo then
		power = if combo.final then combo.power else 1.15
	elseif flag2 then
		power = 0.5
	elseif data.Half then
		power = 0.8
	else
		power = 1
	end
	shakeTarget(instance, vector, power)
	pcall(MachineTierFx.Hit, instance, position, vector, power)
	flashRing(position - vector * 0.55, -vector)
	burst(position - vector * 0.5, -vector, math.floor(14 * power))
	if flag and combo then
		fn(instance, position, vector, character, data)
	elseif flag then
		if v2("TrainFinal_Impact") then
			sound2D(
				"TrainFinal_Impact",
				random:NextNumber(0.98, 1.02) * (flag2 and 1.07 or 1),
				if flag2 then 0.6 else nil
			)
		else
			sound2D("TrainHit", random:NextNumber(0.94, 1.08), if flag2 then 0.6 else nil)
			if not flag2 then sound2D("TrainThud", random:NextNumber(0.9, 1)) end
		end
		popup(character, data)
		if gain then gain:Fire(data) end

		if type(data.Power) == "number" and data.Power > 0 then
			if highFx() then
				burst(position - vector * 0.5, -vector, 18, colorSequence)
			end
			pcall(MachineTierFx.Pulse, instance)
			levelRing(character)
		end
	end

	for _, trail in ipairs(trainingSpear:GetDescendants()) do
		if trail:IsA("Trail") then trail.Enabled = false end
	end
	local pivot = trainingSpear:GetPivot()
	local cross = vector:Cross(Vector3.yAxis)
	local unit = if cross.Magnitude > 0.01 then cross.Unit else Vector3.xAxis
	local startTime = os.clock()
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime
		if not trainingSpear.Parent or elapsed > 0.42 then
			renderSteppedConnection:Disconnect()
			if trainingSpear.Parent then
				trainingSpear:PivotTo(pivot)
				fadeModel(trainingSpear, 0, 1, 0.2, function() trainingSpear:Destroy() end)
			end
			return
		end
		local product = math.exp(-elapsed * 8) * math.rad(10) * math.sin(elapsed * 52)
		trainingSpear:PivotTo(
			CFrame.new(position) * CFrame.fromAxisAngle(unit, product) * CFrame.new(-position) * pivot
		)
	end)
end

local function launch(character, instance, p: number, flag: boolean, data, flag2: boolean?, p2: number?): boolean
	local child = character:FindFirstChild(flag2 and "EquippedSpearL" or "EquippedSpear")
	local spearHandle = child and child:FindFirstChild("SpearHandle")
	local targetFace = instance:FindFirstChild("TargetFace")
	local aimPoint = targetFace and targetFace:FindFirstChild("AimPoint")
	if not child or not spearHandle or not aimPoint then return false end
	local trainingSpear = child:Clone()
	for _, descendant in ipairs(trainingSpear:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.LocalTransparencyModifier = 0
		elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") then
			descendant.Enabled = false
		elseif descendant:IsA("Sound") or descendant:IsA("Script") or descendant:IsA("LocalScript") then
			descendant:Destroy()
		end
	end
	trainingSpear.Name = "TrainingSpear"
	trainingSpear.Parent = Effects
	setHeldHidden(character, true)

	local tipOffset = child:GetAttribute("TipOffset") or 2.06
	local cframe = spearHandle.CFrame

	local seq = data.Seq or 0
	local vector3 = Vector3.new(math.sin(seq * 2.3) * 0.45, math.cos(seq * 1.7) * 0.4, 0)
	if flag2 then vector3 += Vector3.new(-0.7, -0.15, 0) end
	local position = aimPoint.WorldPosition + targetFace.CFrame:VectorToWorldSpace(Vector3.new(0, vector3.Y, vector3.X))
	local direction = (position - cframe.Position).Unit
	local position2 = position + direction * 0.4
	local position3 = position2 - direction * tipOffset
	local v = p2 or TrainingConfig.FlightTime / p
	local v3 = if p2 then 0.6 else 1.1
	local trainingSpearSpearHandle = trainingSpear:FindFirstChild("SpearHandle")
	local tip_Att = trainingSpearSpearHandle and trainingSpearSpearHandle:FindFirstChild("Tip_Att")
	local swooshTrail = vfx:FindFirstChild("SwooshTrail")
	if trainingSpearSpearHandle and tip_Att and swooshTrail then
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(0, 0, 1.2)
		attachment.Parent = trainingSpearSpearHandle
		local swooshTrailClone = swooshTrail:Clone()
		swooshTrailClone.Attachment0 = tip_Att
		swooshTrailClone.Attachment1 = attachment
		swooshTrailClone.Enabled = true

		if data.Combo and data.Combo.c and typeof(data.Combo.c.top) == "Color3" then
			swooshTrailClone.Color = ColorSequence.new(Color3.new(1, 1, 1), data.Combo.c.top)
			swooshTrailClone.LightEmission = 0.7
		end
		swooshTrailClone.Parent = trainingSpearSpearHandle
	end

	local difference = cframe - cframe.Position
	local startTime = os.clock()
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local alpha = math.clamp((os.clock() - startTime) / v, 0, 1)
		local position = cframe.Position:Lerp(position3, alpha) + Vector3.new(0, v3 * 4 * alpha * (1 - alpha), 0)
		local sum = position3 - cframe.Position + Vector3.new(0, v3 * 4 * (1 - alpha * 2), 0)
		local cframe2 = CFrame.lookAt(Vector3.zero, sum.Unit)
		local lerped = difference:Lerp(cframe2, math.min(1, alpha * 4))
		if not trainingSpear.Parent then
			renderSteppedConnection:Disconnect()
			return
		end
		trainingSpear:PivotTo(CFrame.new(position) * lerped)
		if alpha >= 1 then
			renderSteppedConnection:Disconnect()
			trainingSpear:PivotTo(CFrame.lookAt(position3, position3 + direction))
			if flag2 then
				burst(
					position2 - direction * 0.5,
					-direction,
					8,
					ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(60, 170, 255))
				)
				for _, trail in ipairs(trainingSpear:GetDescendants()) do
					if trail:IsA("Trail") then trail.Enabled = false end
				end
				local pivot = trainingSpear:GetPivot()
				local cross = direction:Cross(Vector3.yAxis)
				local unit = if cross.Magnitude > 0.01 then cross.Unit else Vector3.xAxis
				local startTime2 = os.clock()
				local renderSteppedConnection2
				renderSteppedConnection2 = RunService.RenderStepped:Connect(function()
					local elapsed = os.clock() - startTime2
					if not trainingSpear.Parent or elapsed > 0.42 then
						renderSteppedConnection2:Disconnect()
						if trainingSpear.Parent then
							trainingSpear:PivotTo(pivot)
							fadeModel(trainingSpear, 0, 1, 0.2, function() trainingSpear:Destroy() end)
						end
						return
					end
					local product = math.exp(-elapsed * 8) * math.rad(9) * math.sin(elapsed * 49)
					trainingSpear:PivotTo(
						CFrame.new(position2) * CFrame.fromAxisAngle(unit, product) * CFrame.new(-position2) * pivot
					)
				end)

				return
			end

			impact(instance, trainingSpear, position2, direction, flag, character, data)
		end
	end)
	if not flag2 and isTwins(character) then
		launch(character, instance, p, flag, data, true, p2)
	end
	return true
end

local function regrab(character, _: boolean)
	local equippedSpear = character:FindFirstChild("EquippedSpear")
	if not equippedSpear then return end
	fadeModel(equippedSpear, 1, 0, 0.14)
	local equippedSpearL = character:FindFirstChild("EquippedSpearL")
	if equippedSpearL then fadeModel(equippedSpearL, 1, 0, 0.14) end
	local rightHand = character:FindFirstChild("RightHand")
	if rightHand then
		burst(
			rightHand.Position,
			Vector3.yAxis,
			6,
			ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 220, 255))
		)
	end
end

local one

local v = { len = TrainingConfig.AnimLength, rel = TrainingConfig.ReleaseTime, regrab = TrainingConfig.RegrabTime }
local v3 = { len = 0.78, rel = 0.3, regrab = 0.52 }
local v4 = v
local one2
local one3
local one4
local one5
local currentData
local v5 = 1
local v6

local now = 0
local interval = 0.78
local function nextTickAt()
	local endTime = now + interval
	while endTime < os.clock() + 0.08 do
		endTime += interval
	end
	return endTime
end
local function stretchRecovery(track)
	if not track.IsPlaying or track.Length <= 0 then return end
	local difference = track.Length - track.TimePosition
	local timeLeft = nextTickAt() + 0.05 - os.clock()
	if difference > 0.01 and timeLeft > 0.02 then
		track:AdjustSpeed(math.clamp(difference / timeLeft, 0.1, 3))
	end
end
local function setupCharacter(character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid then return end
	if SpearAnimations.IdOf("SpearTrainV2") then
		one = SpearAnimations.LoadOne(humanoid, "SpearTrainV2", Enum.AnimationPriority.Action2, false)
	else
		one = nil
	end
	if one then
		v4 = v3
	else
		one = SpearAnimations.LoadOne(humanoid, "SpearTrain", Enum.AnimationPriority.Action2, false)
		v4 = v
	end
	if SpearAnimations.IdOf("SpearTrainCombo") then
		one2 = SpearAnimations.LoadOne(humanoid, "SpearTrainCombo", Enum.AnimationPriority.Action3, false)
	else
		one2 = nil
	end
	one3 = SpearAnimations.LoadOne(humanoid, "SpearTrainTwins", Enum.AnimationPriority.Action2, false)
	one5 = SpearAnimations.LoadOne(humanoid, "SpearReadyTwins", Enum.AnimationPriority.Action, true)

	one4 = SpearAnimations.LoadOne(humanoid, "SpearReady", Enum.AnimationPriority.Action, true)
	for _, track in ipairs({ one, one3 }) do
		if not track then
			continue
		end

		track:GetMarkerReachedSignal("Swoosh"):Connect(function()
			if not v2("TrainFinal_Release") then
				sound2D("TrainSwing")
			end

			local rightHand = character:FindFirstChild("RightHand")
			if rightHand and highFx() then
				burst(
					rightHand.Position,
					Vector3.yAxis,
					4,
					ColorSequence.new(Color3.fromRGB(200, 240, 255), Color3.fromRGB(120, 190, 255))
				)
			end

			if track == one3 then
				local dualSet = WeaponStyle.DualSet(character:GetAttribute("SpearId"))
					or WeaponStyle.DualSet("Elemental_Twins")
				for _, lifetimes in ipairs({
					{ "EquippedSpear", dualSet.rLight, dualSet.rDeep, 0.12 },
					{ "EquippedSpearL", dualSet.lLight, dualSet.lDeep, 0.18 },
				}) do
					local child = character:FindFirstChild(lifetimes[1])
					local spearHandle = child and child:FindFirstChild("SpearHandle")
					local tip_Att = spearHandle and spearHandle:FindFirstChild("Tip_Att")
					if not spearHandle or not tip_Att then
						continue
					end
					local attachment = Instance.new("Attachment")
					attachment.Position = tip_Att.Position * 0.35
					attachment.Parent = spearHandle
					local twinsSlashTrail = Instance.new("Trail")
					twinsSlashTrail.Name = "TwinsSlashTrail"
					twinsSlashTrail.Attachment0 = tip_Att
					twinsSlashTrail.Attachment1 = attachment
					twinsSlashTrail.Color = ColorSequence.new(lifetimes[2], lifetimes[3])
					twinsSlashTrail.LightEmission, twinsSlashTrail.LightInfluence = 1, 0
					twinsSlashTrail.Lifetime = lifetimes[4]
					twinsSlashTrail.MinLength = 0.05
					twinsSlashTrail.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0.25),
						NumberSequenceKeypoint.new(0.6, 0.6),
						NumberSequenceKeypoint.new(1, 1),
					})
					twinsSlashTrail.Parent = spearHandle
					task.delay(0.11 / math.max(1, v5), function() twinsSlashTrail.Enabled = false end)
					Debris:AddItem(twinsSlashTrail, 0.6)
					Debris:AddItem(attachment, 0.6)
				end
			end
		end)
		if track == one3 then
			track:GetMarkerReachedSignal("Cross"):Connect(function()
				if not highFx() then
					return
				end
				local equippedSpear = character:FindFirstChild("EquippedSpear")
				local equippedSpearL = character:FindFirstChild("EquippedSpearL")
				local spearHandle = equippedSpear and equippedSpear:FindFirstChild("SpearHandle")
				local spearHandle2 = equippedSpearL and equippedSpearL:FindFirstChild("SpearHandle")
				if not spearHandle or not spearHandle2 then return end
				local tip_Att = spearHandle:FindFirstChild("Tip_Att")
				local spearHandleTip_Att = spearHandle2:FindFirstChild("Tip_Att")
				local v
				if tip_Att then
					v = tip_Att.WorldPosition:Lerp(spearHandle.Position, 0.35)
				else
					v = spearHandle.Position
				end
				local v7
				if spearHandleTip_Att then
					v7 = spearHandleTip_Att.WorldPosition:Lerp(spearHandle2.Position, 0.35)
				else
					v7 = spearHandle2.Position
				end
				local position = v:Lerp(v7, 0.5)
				burst(
					position,
					Vector3.yAxis,
					6,
					ColorSequence.new(Color3.fromRGB(255, 250, 235), Color3.fromRGB(255, 110, 40))
				)
				burst(position, -Vector3.yAxis, 6, ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(70, 180, 255)))
				local part = Instance.new("Part")
				part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
				part.Transparency = 1
				part.Size = Vector3.new(0.2, 0.2, 0.2)
				part.CFrame = CFrame.new(position)
				part.Parent = Effects
				local particleEmitter = Instance.new("ParticleEmitter")
				particleEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
				particleEmitter.Color = ColorSequence.new(Color3.fromRGB(245, 248, 255), Color3.fromRGB(205, 214, 226))
				particleEmitter.LightEmission, particleEmitter.LightInfluence = 0.1, 0.6
				particleEmitter.Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.5),
					NumberSequenceKeypoint.new(1, 2.2),
				})
				particleEmitter.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.5),
					NumberSequenceKeypoint.new(1, 1),
				})
				particleEmitter.Lifetime = NumberRange.new(0.45, 0.7)
				particleEmitter.Speed = NumberRange.new(2, 4)
				particleEmitter.SpreadAngle = Vector2.new(180, 180)
				particleEmitter.Acceleration = Vector3.new(0, 4, 0)
				particleEmitter.Rate = 0
				particleEmitter.Parent = part
				particleEmitter:Emit(5)
				Debris:AddItem(part, 1)
			end)
		end
		track:GetMarkerReachedSignal("Release"):Connect(function()
			if LocalPlayer.Character == character and v2("TrainFinal_Release") then
				sound2D("TrainFinal_Release", random:NextNumber(0.98, 1.02))
			end
			local currentData2 = currentData
			currentData = nil
			local instance = v6
			if currentData2 and instance and LocalPlayer.Character == character then
				launch(character, instance, v5, true, currentData2)
			end
		end)
		track:GetMarkerReachedSignal("Regrab"):Connect(function()
			if LocalPlayer.Character == character then regrab(character, true) end

			stretchRecovery(track)
		end)
	end
end

local function swingTrack(character)
	if isTwins(character) and one3 then
		return one3
	end
	return one
end
local function setTrainStance(trainStance: boolean)
	local currentOne = one4
	if not currentOne then return end
	if trainStance and not currentOne.IsPlaying then
		currentOne:Play(0.25, 1, 1)
	elseif not trainStance and currentOne.IsPlaying then
		currentOne:Stop(0.25)
	end
end
local function setTwinsStance(twinsStance: boolean)
	local currentOne = one5
	if not currentOne then return end
	if twinsStance and not currentOne.IsPlaying then
		currentOne:Play(0.3, 1, 1)
	elseif not twinsStance and currentOne.IsPlaying then
		currentOne:Stop(0.25)
	end
end
LocalPlayer.CharacterAdded:Connect(setupCharacter)
if LocalPlayer.Character then task.spawn(setupCharacter, LocalPlayer.Character) end

local function clamp01Speed(p, interval: number?): number
	local clamped = math.max(0.1, tonumber(interval) or 1)
	local clamped2 = math.clamp(p.len / clamped, 1, 3)
	if p ~= v3 then return clamped2 end
	return clamped2 * (clamped < p.len - 0.01 and 1.04 or 1.12)
end
local fn2
local function onLocalThrow(data)
	local character = LocalPlayer.Character
	local model = stationFor(LocalPlayer.UserId)
	if not character or not model then return end
	v6 = model
	now = os.clock()
	interval = math.clamp(tonumber(data.Interval) or 0.78, 0.2, 3)
	if TrainingSpecial.IsActive() then
		table.insert(list, data)
		return
	end
	if fn2(data) then return end

	local v7 = if isTwins(character) and one3 then v else v4
	local clamp01Speed2 = clamp01Speed(v7, data.Interval)
	v5 = clamp01Speed2
	if currentData then
		local currentData2 = currentData
		currentData = nil
		launch(character, model, clamp01Speed2, true, currentData2)
	end
	currentData = data
	local swingTrack2 = swingTrack(character)
	if isTwins(character) then
		setTwinsStance(true)
	else
		setTrainStance(true)
	end

	if swingTrack2 then
		swingTrack2:Play(0.06, 1, clamp01Speed2)
	else
		task.delay(v7.rel / clamp01Speed2, function()
			if currentData == data then
				currentData = nil
				launch(character, model, clamp01Speed2, true, data)
			end
		end)
	end

	task.delay((v7.regrab + 0.25) / clamp01Speed2, function()
		local equippedSpear = character:FindFirstChild("EquippedSpear")
		local basePart = equippedSpear and equippedSpear:FindFirstChildWhichIsA("BasePart", true)
		local swingTrack3 = swingTrack(character)
		if
			basePart
			and basePart.LocalTransparencyModifier > 0.5
			and (swingTrack3 == nil or not swingTrack3.IsPlaying)
		then
			regrab(character, true)
		end
	end)
end

local function onRemoteThrow(player)
	local player2 = Players:GetPlayerByUserId(player.UserId)
	local character = player2 and player2.Character
	local model = stationFor(player.UserId)
	if not character or not model then return end

	local v7 = if isTwins(character) then v elseif SpearAnimations.IdOf("SpearTrainV2") then v3 else v
	local clamp01Speed2 = clamp01Speed(v7, player.Interval)
	local function at(p: number, callback)
		task.delay(math.max(0, (player.StartAt or serverNow()) + p / clamp01Speed2 - serverNow()), callback)
	end
	local _humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

	at(v7.rel, function()
		if character.Parent then launch(character, model, clamp01Speed2, false, player) end
	end)
	at(v7.regrab, function()
		if character.Parent then regrab(character, false) end
	end)
end

local combo = Instance.new("BindableEvent")
combo.Name = "Combo"
combo.Parent = script
local comboHit = Instance.new("BindableEvent")
comboHit.Name = "ComboHit"
comboHit.Parent = script
local function hudEvent(childName: string): Instance?
	local levelBarHUD = script.Parent:FindFirstChild("LevelBarHUD")
	local bindableEvent = levelBarHUD and levelBarHUD:FindFirstChild(childName)
	return if bindableEvent and bindableEvent:IsA("BindableEvent") then bindableEvent else nil
end
local function hudCombo(p: string, ...)
	local combo = hudEvent("Combo")
	if combo then combo:Fire(p, ...) end
end

local dict2 = { [2] = 0.24, [3] = 0.2, [4] = 0.16 }
local powers = { [2] = 1.4, [3] = 1.7, [4] = 2, [50] = 2.3 }
local dict3 = { [2] = 2, [3] = 3, [4] = 3 }

local function handTrail(character, top: Color3, duration: number)
	local rightHand = character:FindFirstChild("RightHand")
	if not rightHand then return end
	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(0, 0.4, 0)
	attachment.Parent = rightHand
	local attachment2 = Instance.new("Attachment")
	attachment2.Position = Vector3.new(0, -0.4, 0)
	attachment2.Parent = rightHand
	local comboHandTrail = Instance.new("Trail")
	comboHandTrail.Name = "ComboHandTrail"
	comboHandTrail.Attachment0 = attachment
	comboHandTrail.Attachment1 = attachment2
	comboHandTrail.Color = ColorSequence.new(top:Lerp(white, 0.55), top)
	comboHandTrail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	comboHandTrail.LightEmission, comboHandTrail.LightInfluence = 0.6, 0.3
	comboHandTrail.Lifetime = 0.16
	comboHandTrail.MinLength = 0.05
	comboHandTrail.FaceCamera = true
	comboHandTrail.Parent = rightHand
	task.delay(duration, function() comboHandTrail.Enabled = false end)
	for _, v in ipairs({ comboHandTrail, attachment, attachment2 }) do
		Debris:AddItem(v, duration + 0.3)
	end
end
local function speedLines(position: Vector3, position2: Vector3, top: Color3, count: number, flag: boolean)
	local offset = position2 - position
	if offset.Magnitude < 1 or not highFx() then
		return
	end
	local unit = offset.Unit
	local cross = unit:Cross(Vector3.yAxis)
	local unit2 = if cross.Magnitude > 0.01 then cross.Unit else Vector3.xAxis
	local unitCross = unit2:Cross(unit)
	for _ = 1, count do
		local z = if flag then random:NextNumber(3, 4.2) else random:NextNumber(2, 3)
		local position3 = position
			+ unit * random:NextNumber(0.4, 1.6)
			+ unit2 * random:NextNumber(-0.9, 0.9)
			+ unitCross * random:NextNumber(-0.5, 0.9)
		local speedLine = Instance.new("Part")
		speedLine.Name = "SpeedLine"
		speedLine.Anchored = true
		speedLine.CanCollide = false
		speedLine.CanQuery = false
		speedLine.CanTouch = false
		speedLine.CastShadow = false
		speedLine.Material = Enum.Material.Neon
		speedLine.Color = top:Lerp(white, 0.5)
		speedLine.Transparency = 0.3
		speedLine.Size = Vector3.new(0.05, 0.05, z)
		speedLine.CFrame = CFrame.lookAt(position3, position3 + unit)
		speedLine.Parent = Effects
		local position4 = position3 + unit * math.min(offset.Magnitude * 0.6, 6)
		tween(speedLine, 0.14, {
			CFrame = CFrame.lookAt(position4, position4 + unit),
			Transparency = 1,
			Size = Vector3.new(0.02, 0.02, z * 1.3),
		}, Enum.EasingStyle.Linear)
		Debris:AddItem(speedLine, 0.18)
	end
end
local v7
local v8
local count2 = 0
local statesById = {}
local fn3

local function flushAbsorbed(p, instance)
	local absorbed = p.absorbed
	p.absorbed = {}
	local sum = 0
	for _, data in ipairs(absorbed) do
		if gain then gain:Fire(data) end
		if type(data.Power) == "number" and data.Power > 0 then
			if instance then
				popup(instance, data)
				levelRing(instance)
			end
			if v6 then pcall(MachineTierFx.Pulse, v6) end
		else
			sum += tonumber(data.XP) or 0
		end
	end
	return sum
end

local function finishCombo(state, status: string)
	if state.finished then return end
	state.finished = true
	state.status = status
	statesById[state.id] = state
	task.delay(6, function()
		if statesById[state.id] == state then statesById[state.id] = nil end
	end)
	if v7 == state then
		v7 = nil
		count2 += 1
	end
	local character = LocalPlayer.Character
	local xp = flushAbsorbed(state, character)
	if xp > 0 and character and status == "done" then
		popup(character, { XP = xp, Streak = state.n })
	end
	if status ~= "done" and one2 and one2.IsPlaying then one2:Stop(0.1) end
	hudCombo(status == "done" and "done" or "cancel")

	comboHit:Fire(state.id, if status == "done" then state.n else state.shown, state.n, true, status)
	local v = v8
	if v then
		v8 = nil

		if LocalPlayer:GetAttribute("IsTraining") == true then
			task.delay(0.08, function() fn3(v) end)
		else
			finishCombo(v, "cancelled")
		end
	end
end

fn2 = function(p): boolean
	local v = v7
	if not v or v.finished then return false end
	table.insert(v.absorbed, p)
	return true
end

local list2 = {
	[2] = { v = 0.9, p = 1.03, low = 0, thud = 1.1 },
	[3] = { v = 1, p = 1, low = 1, thud = 1.3 },
	[4] = { v = 1.1, p = 0.97, low = 2, thud = 1.45 },
	[50] = { v = 1.25, p = 0.94, low = 3.5, thud = 1.6 },
}
local function ladder(n: number?)
	return list2[n or 2] or (if (n or 2) >= 50 then list2[50] else list2[4])
end
fn = function(instance, vector3: Vector3, vector3_2: Vector3, instance2, p)
	local combo = p.Combo
	local c = combo.c
	if c.finished then return end
	c.hits = math.max(c.hits, combo.i)
	local v = 0
	if c.total then
		v = math.floor(c.total * c.hits / c.n + 0.5) - math.floor(c.total * c.shown / c.n + 0.5)
		c.shown = c.hits
	end
	local sum = flushAbsorbed(c, instance2)
	if combo.final then
		local ladder2 = ladder(c.n)
		if v2("TrainFinal_Impact") then
			sound2D("TrainFinal_Impact", 0.96 * ladder2.p, 1.1 * ladder2.v)
		else
			sound2D("TrainHit", 0.92 * ladder2.p, ladder2.v)
			sound2D("TrainThud", 0.88 * ladder2.p, ladder2.thud)
		end
		pcall(MachineTierFx.Pulse, instance)
		flashRing(vector3 - vector3_2 * 0.5, -vector3_2, c.top)
		if highFx() then
			burst(
				vector3 - vector3_2 * 0.5,
				-vector3_2,
				10 + 3 * c.n,
				ColorSequence.new(c.top:Lerp(white, 0.45), c.bot)
			)
		end
	else
		sfx("TrainFinal_Impact", "TrainHit", 1 + (combo.i - 1) * 0.025)
	end
	local xp = v + sum
	if xp > 0 then
		popup(instance2, {
			XP = xp,
			Streak = combo.i,
			Tint = c.top:Lerp(white, 0.25),
			Big = combo.final,
			Top = c.top,
			Bot = c.bot,
			Mult = c.n,
		})
	end
	hudCombo("hit")
	if combo.final then finishCombo(c, "done") end
end

local intensities = { [2] = 1, [3] = 1.15, [4] = 1.3, [5] = 1.45, [50] = 1.6 }
local function flushSpecialHeld()
	local list3 = list
	list = {}
	local character = LocalPlayer.Character
	for _, item in ipairs(list3) do
		if gain then gain:Fire(item) end
		if character then popup(character, item) end
		if type(item.Power) == "number" and item.Power > 0 then
			if character then levelRing(character) end
			if v6 then pcall(MachineTierFx.Pulse, v6) end
		end
	end
end

local function specialSound(childName: string, value: number, value2: number)
	if v2(childName) then
		sound2D(childName)
	else
		sfx("TrainFinal_Release", "TrainSwing", value, value2)
	end
end

local TrainSpecial_Lunge = Sounds:FindFirstChild("TrainSpecial_Lunge")
if TrainSpecial_Lunge and TrainSpecial_Lunge.SoundId ~= "" then
	task.spawn(function()
		pcall(function() game:GetService("ContentProvider"):PreloadAsync({ TrainSpecial_Lunge }) end)
	end)
end
local function playLunge(n: number?): boolean
	if
		not TrainSpecial_Lunge
		or TrainSpecial_Lunge.SoundId == ""
		or not (TrainSpecial_Lunge.IsLoaded and TrainSpecial_Lunge.TimeLength > 0)
	then
		return false
	end
	local trainSpecialLungeClone = TrainSpecial_Lunge:Clone()
	local ladder2 = ladder(n)
	trainSpecialLungeClone.Volume *= ladder2.v
	trainSpecialLungeClone.PlaybackSpeed *= ladder2.p
	if ladder2.low > 0 then
		local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
		equalizerSoundEffect.LowGain = ladder2.low
		equalizerSoundEffect.MidGain = 0
		equalizerSoundEffect.HighGain = 0
		equalizerSoundEffect.Parent = trainSpecialLungeClone
	end
	trainSpecialLungeClone.Parent = SoundService
	trainSpecialLungeClone.TimePosition = tonumber(TrainSpecial_Lunge:GetAttribute("StartAt")) or 0
	trainSpecialLungeClone:Play()
	Debris:AddItem(trainSpecialLungeClone, math.max(2.5, trainSpecialLungeClone.TimeLength + 0.2))
	return true
end

local function resumeAfterSpecial()
	local item = list[#list]
	local interval2 = now + interval - os.clock()
	if item and interval2 > 0.12 and v8 == nil and LocalPlayer:GetAttribute("IsTraining") == true then
		list[#list] = nil
		flushSpecialHeld()
		local clone = table.clone(item)
		clone.Interval = interval2
		local currentTime, currentInterval = now, interval
		onLocalThrow(clone)
		now = currentTime
		interval = currentInterval
	else
		flushSpecialHeld()
	end
end

local textures = {
	Aura = "rbxassetid://100692561203711",
	Flame = "rbxassetid://81578126038290",
	Wisp = "rbxassetid://97722481719629",
}
local v9 = false
task.spawn(function()
	local decals = {}
	for _, texture in pairs(textures) do
		local decal = Instance.new("Decal")
		decal.Texture = texture
		table.insert(decals, decal)
	end
	local flag = true
	local success = pcall(function()
		game:GetService("ContentProvider"):PreloadAsync(decals, function(_, assetFetchStatus)
			if assetFetchStatus ~= Enum.AssetFetchStatus.Success then flag = false end
		end)
	end)
	v9 = success and flag
end)
local TrainingBubbleConfig = require(
	game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("TrainingBubbleConfig")
)
local colors = {
	Color3.fromRGB(255, 70, 96), Color3.fromRGB(255, 146, 44), Color3.fromRGB(255, 220, 60), Color3.fromRGB(80, 222, 110),
	Color3.fromRGB(48, 204, 255), Color3.fromRGB(86, 116, 255), Color3.fromRGB(184, 84, 255), Color3.fromRGB(255, 84, 200),
}
local function auraRainbow(progress: number)
	local len = #colors
	local product = progress % 1 * len
	local rounded = math.floor(product)
	local alpha = product - rounded
	alpha = alpha * alpha * (3 - alpha * 2)
	return colors[rounded % len + 1]:Lerp(colors[(rounded + 1) % len + 1], alpha)
end
local function auraTier(x: number): string
	return x >= 50 and "Rainbow" or x >= 4 and "X4" or x >= 3 and "X3" or "X2"
end
local function auraPalette(p: number)
	local v = TrainingBubbleConfig.Style and TrainingBubbleConfig.Style[auraTier(p)]
	if p >= 50 or not v then return colors[1], colors[5], colors[7] end
	return v.Top, v.Mid, v.Deep
end
local function auraLifeSeq(p: number): ColorSequence
	if p >= 50 then
		local colorSequenceKeypoints = {}
		for i = 0, 6 do
			table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(i / 6, colors[i % #colors + 1]))
		end
		return ColorSequence.new(colorSequenceKeypoints)
	end
	local color, color3, color4 = auraPalette(p)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, color),
		ColorSequenceKeypoint.new(0.35, color3),
		ColorSequenceKeypoint.new(1, color4),
	})
end
local function nseqA(list): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], item[2]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local childNames = {
	"UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
	"LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg",
}
local currentState
local function auraDestroy(state)
	if not state or state.dead then return end
	state.dead = true
	if state.conn then state.conn:Disconnect() end
	for _, obj in ipairs(state.objs) do
		if obj.Parent then obj:Destroy() end
	end
	if currentState == state then currentState = nil end
end
local function auraSetRates(state, p: number)
	for _, emitter in ipairs(state.emitters) do
		emitter.em.Rate = if v9 then emitter.base * p else 0
	end
end
local function auraRecolor(state, n: number)
	state.n = n
	local auraLifeSeq2 = auraLifeSeq(n)
	local _, v = auraPalette(n)
	for _, emitter in ipairs(state.emitters) do
		emitter.em.Color =
			if emitter.kind == "aura" then (if n >= 50 then auraLifeSeq2 else ColorSequence.new(v)) else auraLifeSeq2
	end
	if state.hl then
		local hl, hl2 = state.hl, state.hl
		hl.FillColor = v
		hl2.OutlineColor = v
	end
	if state.light then state.light.Color = v end
end
local function auraStart(character, n: number)
	local currentState2 = currentState
	if currentState2 and not currentState2.dead and currentState2.char == character then
		auraRecolor(currentState2, n)
		currentState2.target, currentState2.stopping, currentState2.t0 = 0.6, false, os.clock()
		auraSetRates(currentState2, 1)
		return currentState2
	end
	if currentState2 then auraDestroy(currentState2) end
	local state = {
		char = character,
		n = n,
		objs = {},
		emitters = {},
		level = 0,
		target = 0.6,
		stopping = false,
		t0 = os.clock(),
		dead = false,
	}
	currentState = state
	local _, v = auraPalette(n)
	local trainPowerAura = Instance.new("Highlight")
	trainPowerAura.Name = "TrainPowerAura"
	trainPowerAura.DepthMode = Enum.HighlightDepthMode.Occluded
	trainPowerAura.FillColor = v
	trainPowerAura.OutlineColor = v
	trainPowerAura.FillTransparency = 1
	trainPowerAura.OutlineTransparency = 1
	trainPowerAura.Adornee = character
	trainPowerAura.Parent = character
	state.hl = trainPowerAura
	table.insert(state.objs, trainPowerAura)
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart then
		local trainPowerAuraLight = Instance.new("PointLight")
		trainPowerAuraLight.Name = "TrainPowerAuraLight"
		trainPowerAuraLight.Color = v
		trainPowerAuraLight.Range = 9
		trainPowerAuraLight.Brightness = 0
		trainPowerAuraLight.Shadows = false
		trainPowerAuraLight.Parent = humanoidRootPart
		state.light = trainPowerAuraLight
		table.insert(state.objs, trainPowerAuraLight)
	end
	if highFx() then
		local function add(kind: string, parent, items, base: number)
			local particleEmitter = Instance.new("ParticleEmitter")
			particleEmitter.Name = "TrainPowerAura_" .. kind
			particleEmitter.Rate = 0
			particleEmitter.LightInfluence = 0
			for k, item in pairs(items) do
				particleEmitter[k] = item
			end
			particleEmitter.Parent = parent
			table.insert(state.objs, particleEmitter)
			table.insert(state.emitters, { em = particleEmitter, base = base, kind = kind })
		end
		local upperTorso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")

		if upperTorso then
			add("aura", upperTorso, {
				Texture = textures.Aura, Orientation = Enum.ParticleOrientation.FacingCamera, Speed = NumberRange.new(0), LockedToPart = true,
				Lifetime = NumberRange.new(0.55, 0.65), Size = nseqA({ { 0, 4.4 }, { 1, 5.6 } }),
				Transparency = nseqA({ { 0, 1 }, { 0.3, 0.58 }, { 0.7, 0.62 }, { 1, 1 } }), LightEmission = 0.4, Brightness = 1, ZOffset = -1.6,
				Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-20, 20),
			}, 3.5)

			add("wisp", upperTorso, {
				Texture = textures.Wisp, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
				Orientation = Enum.ParticleOrientation.FacingCameraWorldUp, Speed = NumberRange.new(3, 5), EmissionDirection = Enum.NormalId.Top,
				SpreadAngle = Vector2.new(20, 20), Lifetime = NumberRange.new(0.55, 0.75), Size = nseqA({
					{ 0, 1.1 },
					{ 1, 1.7 },
				}),
				Transparency = nseqA({ { 0, 1 }, { 0.2, 0.45 }, { 1, 1 } }),
				LightEmission = 0.35,
				Brightness = 1.2,
				ZOffset = -0.3,
				Acceleration = Vector3.new(0, 3, 0),
			}, 2.6)
		end

		for _, childName in ipairs(childNames) do
			local part = character:FindFirstChild(childName)
			if part and part:IsA("BasePart") then
				local flag = childName:find("Torso") ~= nil
				add("flame", part, {
					Texture = textures.Flame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
					Orientation = Enum.ParticleOrientation.FacingCameraWorldUp, Speed = NumberRange.new(1.5, 3), EmissionDirection = Enum.NormalId.Top,
					SpreadAngle = Vector2.new(15, 15), Acceleration = Vector3.new(0, 4, 0), Lifetime = NumberRange.new(0.35, 0.5),
					Size = if flag
						then nseqA({ { 0, 0.7 }, { 0.3, 1.8 }, { 1, 0.9 } })
						else nseqA({ { 0, 0.5 }, { 0.3, 1.25 }, { 1, 0.6 } }),
					Transparency = nseqA({ { 0, 1 }, { 0.15, 0.38 }, { 0.7, 0.55 }, { 1, 1 } }), LightEmission = 0.25, Brightness = 1.4, ZOffset = -0.6,
					Rotation = NumberRange.new(-10, 10),
				}, if flag then 6 else 4)
			end
		end
		auraRecolor(state, n)
		auraSetRates(state, 1)
	end
	state.conn = RunService.RenderStepped:Connect(function(dt: number)
		if state.dead then return end
		if not character.Parent then
			auraDestroy(state)
			return
		end

		local remaining = 1 - math.exp(-dt * (state.target > state.level and 14 or 6))
		state.level += (state.target - state.level) * remaining

		if not state.stopping and state.peakUntil and os.clock() > state.peakUntil then
			state.peakUntil = nil
			state.target = 0.75
		end
		local level = math.clamp(state.level, 0, 1)
		local v = if state.n >= 50 then auraRainbow((os.clock() - state.t0) / 5) else nil
		if state.hl then
			state.hl.OutlineTransparency = 1 - level * 0.92
			state.hl.FillTransparency = 1 - level * 0.2
			if v then
				state.hl.OutlineColor = v
				state.hl.FillColor = v
			end
		end
		if state.light then
			state.light.Brightness = level * 2.4
			if v then state.light.Color = v end
		end
		if state.stopping and state.level < 0.01 and os.clock() - (state.stopAt or 0) > 0.6 then
			auraDestroy(state)
		end
	end)
	return state
end
local function auraPulse(target: number, flag: boolean?)
	local currentState2 = currentState
	if not currentState2 or currentState2.dead or currentState2.stopping then return end
	currentState2.target = target
	currentState2.peakUntil = if flag then os.clock() + 0.22 else nil
	auraSetRates(currentState2, target * 0.9 + 0.6)
end
local function auraFade()
	local currentState2 = currentState
	if not currentState2 or currentState2.dead or currentState2.stopping then return end
	currentState2.stopping, currentState2.stopAt, currentState2.target = true, os.clock(), 0
	auraSetRates(currentState2, 0)
end
local function auraStopNow()
	if currentState then auraDestroy(currentState) end
end

local state = { w = 0, active = nil }
local function spReduced()
	local reducedMotionEnabled = false
	pcall(function() reducedMotionEnabled = game:GetService("GuiService").ReducedMotionEnabled end)
	if RunService:IsStudio() and LocalPlayer:GetAttribute("DebugReducedMotion") == true then
		reducedMotionEnabled = true
	end
	return reducedMotionEnabled
end
local function specialCamStart(n: number)
	if spReduced() then
		return
	end
	state.active = {
		t0 = os.clock(), dur = TrainingSpecial.Duration(1), hitAt = nil, endAt = nil,
		amp = if n >= 50 then 0.55 elseif n >= 4 then 0.45 elseif n >= 3 then 0.4 else 0.35,
	}
end
local function specialCamHit()
	if state.active then state.active.hitAt = os.clock() end
end
local function specialCamEnd()
	local active = state.active
	if active and not active.endAt then active.endAt = os.clock() end
end
local function specialCamReset()
	state.active = nil
	state.w = 0
end
local function specialCam(cframe: CFrame, value: number)
	local active = state.active
	local now = os.clock()
	local v, v10 = 0, 0
	if active then
		local endAt = active.endAt or active.t0 + active.dur
		if now < endAt then
			local progress = math.clamp((now - active.t0) / 0.16, 0, 1)
			v = progress * progress * (3 - progress * 2)
		elseif now - endAt > 0.9 then
			state.active = nil
		end
		if active.hitAt then
			local elapsed = now - active.hitAt
			if elapsed >= 0 and elapsed < 0.7 then
				v10 = active.amp * (elapsed / 0.07) * math.exp(1 - elapsed / 0.07)
			end
		end
	end
	local remaining = 1 - math.exp(-(value or 1 / 60) * (v > state.w and 9 or 4.5))
	state.w += (v - state.w) * remaining
	if state.w < 0.001 then state.w = 0 end
	if state.w == 0 and v10 < 0.001 then return cframe end
	local currentCFrame = cframe
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart and state.w > 0 then
		local target = humanoidRootPart.Position + Vector3.new(0, 1.2, 0)
		local difference = target - cframe.Position
		if difference.Magnitude > 1 then
			local lerpedCFrame = cframe:Lerp(CFrame.lookAt(cframe.Position, target), 0.14 * state.w)
			currentCFrame = lerpedCFrame + difference.Unit * (0.7 * state.w)
		end
	end
	if v10 > 0 then currentCFrame *= CFrame.new(0, 0, -v10) end
	return currentCFrame
end

local function runSpecial(state, character, instance): boolean
	local result = false
	local result2 = TrainingSpecial.Play(character, instance, {
		intensity = intensities[state.n] or 1,
		camera = false,
		onLaunch = function()
			if not result then
				specialSound("TrainSpecial_Launch", 0.8, 1.25)
			end
			auraPulse(0.85)
		end,
		onPush = function()
			if not result then
				specialSound("TrainSpecial_Rebound", 0.92, 0.75)
			end
			auraPulse(0.7)
		end,
		onLand = function()
			auraFade()
			specialCamEnd()
		end,
		stabs = 1,
		onImpact = function(vector3: Vector3, vector: Vector3, _: number?, _: number?)
			if state.finished then return end
			auraPulse(1, true)
			specialCamHit()
			local n = state.n

			local power = powers[state.n] or math.min(2.6, math.max(0, state.n - 2) * 0.15 + 1.4)
			shakeTarget(instance, vector, power)
			pcall(MachineTierFx.Hit, instance, vector3, vector, power)

			fn(instance, vector3, vector, character, {
				Seq = 990 + n * 3 + state.n,
				Streak = n,
				Combo = { c = state, i = n, final = true, power = power },
			})
		end,
		onDone = function(kind: string)
			auraFade()
			specialCamEnd()
			if not state.finished then
				finishCombo(state, kind == "done" and "done" or "cancelled")
			end
			if kind == "done" then
				resumeAfterSpecial()
			else
				flushSpecialHeld()
			end

			local v = v8
			if v and (not v7 or v7.finished) then
				v8 = nil
				if LocalPlayer:GetAttribute("IsTraining") == true then
					task.delay(0.05, function() fn3(v) end)
				else
					finishCombo(v, "cancelled")
				end
			end
		end,
	})
	if not result2 then return false end
	auraStart(character, state.n)
	specialCamStart(state.n)
	result = playLunge(state.n)

	local currentData2 = currentData
	currentData = nil
	if currentData2 then table.insert(list, currentData2) end
	setHeldHidden(character, false)

	local targetFace = instance:FindFirstChild("TargetFace")
	for _, model in ipairs(Effects:GetChildren()) do
		if
			model.Name == "TrainingSpear"
			and model:IsA("Model")
			and targetFace
			and (model:GetPivot().Position - targetFace.Position).Magnitude < 9
		then
			local trail = model:FindFirstChildWhichIsA("Trail", true)
			if trail == nil or trail.Enabled == false then
				fadeModel(model, 0, 1, 0.1, function() model:Destroy() end)
			end
		end
	end

	v7 = state
	count2 += 1

	for _, v in ipairs({ one, one3, one2 }) do
		if v and v.IsPlaying then v:Stop(0.08) end
	end
	hudCombo("start", state.n, state.top, state.bot, state.at)

	task.delay(TrainingSpecial.Duration(1) + 1, function()
		if not state.finished then finishCombo(state, "cancelled") end
	end)
	return true
end

fn3 = function(data)
	local character = LocalPlayer.Character
	local instance = v6 or stationFor(LocalPlayer.UserId)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if
		not character
		or not instance
		or not humanoid
		or not (humanoid.Health > 0)
		or LocalPlayer:GetAttribute("IsTraining") ~= true
	then
		finishCombo(data, "skipped")
		return
	end

	v6 = instance

	if TrainingSpecial.IsActive() then
		if v8 == nil then
			v8 = data
		else
			finishCombo(data, "skipped")
		end
		return
	end
	if runSpecial(data, character, instance) then return end

	if data.n > 4 then
		finishCombo(data, "skipped")
		return
	end
	v7 = data
	count2 += 1
	local thisCount = count2

	if currentData then
		local currentData2 = currentData
		currentData = nil
		launch(character, instance, v5, true, currentData2)
	end
	if not isTwins(character) then
		setTrainStance(true)
	end

	hudCombo("start", data.n, data.top, data.bot, data.at)
	local v = dict2[data.n] or 0.2

	local rightHand = character:FindFirstChild("RightHand")
	if rightHand then
		burst(
			rightHand.Position,
			Vector3.yAxis,
			if data.n >= 4 then 12 else 8,
			ColorSequence.new(data.top:Lerp(white, 0.5), data.top)
		)
	end
	handTrail(character, data.top, data.n * v + 0.1)

	local currentOne = one2
	local len, rel = 0.26, 0.1
	if not currentOne then
		len = v4.len
		rel = v4.rel
	end
	local clamped = math.clamp(len / v, 1, 4)
	local function throwAnim()
		local v = currentOne or swingTrack(character)
		if v then v:Play(if v.IsPlaying then 0.04 else 0.08, 1, clamped) end
		if currentOne then
			for _, v10 in ipairs({ one, one3 }) do
				if v10 and v10.IsPlaying then v10:Stop(0.12) end
			end
		end
	end
	for i = 1, data.n do
		local duration = (i - 1) * v
		if i == 1 then
			throwAnim()
		else
			task.delay(duration, function()
				if count2 ~= thisCount or LocalPlayer.Character ~= character then return end
				throwAnim()
			end)
		end
		task.delay(duration + rel / clamped, function()
			if count2 ~= thisCount or LocalPlayer.Character ~= character then return end
			local final = i == data.n

			sfx("TrainFinal_Release", "TrainSwing", (i - 1) * 0.03 + 1)

			local rightHand = character:FindFirstChild("RightHand")
			local targetFace = instance:FindFirstChild("TargetFace")
			if rightHand and targetFace then
				speedLines(rightHand.Position, targetFace.Position, data.top, dict3[data.n] or 2, data.n >= 4)
			end

			local data2 = {
				Seq = i * 3 + 900 + data.n,
				Streak = i,
				Combo = { c = data, i = i, final = final, power = powers[data.n] or 1.4 },
			}
			if not launch(character, instance, clamped, true, data2, nil, if final then 0.16 else 0.12) then
				local targetFace2 = instance:FindFirstChild("TargetFace")
				local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
				if targetFace2 and humanoidRootPart then
					local offset = targetFace2.Position - humanoidRootPart.Position
					fn(
						instance,
						targetFace2.Position,
						if offset.Magnitude > 0.1 then offset.Unit else Vector3.zAxis,
						character,
						data2
					)
				end
			end
			task.delay(0.05, function()
				if LocalPlayer.Character == character and (count2 == thisCount or final) then
					regrab(character, true)
				end

				if final and LocalPlayer.Character == character then
					local track = currentOne or swingTrack(character)
					if track then stretchRecovery(track) end
				end
			end)
		end)
	end

	task.delay(data.n * v + 1.2, function()
		if not data.finished then finishCombo(data, "cancelled") end
	end)
end

local function findCombo(id)
	if v7 and v7.id == id then return v7 end
	if v8 and v8.id == id then return v8 end
	return statesById[id]
end

combo.Event:Connect(function(kind, id, p, p2, p3, p4)
	if type(id) ~= "string" then return end
	if kind == "start" then
		local value = math.floor(tonumber(p) or 2)
		local v = {
			id = id, n = if value >= 50 then 50 else math.clamp(value, 2, 4), top =
				if typeof(p2) == "Color3" then p2 else color2,
			bot = if typeof(p3) == "Color3" then p3 else color2, absorbed = {}, hits = 0, shown = 0, finished = false,
			at = if typeof(p4) == "Vector2" then p4 else nil,
		}
		if v7 and not v7.finished then
			if v8 then
				finishCombo(v, "skipped")
			else
				v8 = v
			end
		else
			fn3(v)
		end
	elseif kind == "reward" then
		local combo = findCombo(id)
		if not combo then return end
		combo.total = math.max(0, math.floor(tonumber(p) or 0))

		if combo.finished and combo.status == "done" and combo.shown < combo.n then
			local xp = combo.total - math.floor(combo.total * combo.shown / combo.n + 0.5)
			combo.shown = combo.n
			local character = LocalPlayer.Character
			if xp > 0 and character and LocalPlayer:GetAttribute("IsTraining") == true then
				popup(character, { XP = xp, Streak = combo.n, Tint = combo.top:Lerp(white, 0.25), Big = true })
			end
		end
	elseif kind == "cancel" then
		local combo = findCombo(id)
		if not combo or combo.finished then return end
		if v8 == combo then v8 = nil end
		finishCombo(combo, "cancelled")
	end
end)

local function cancelCombos()
	auraStopNow()
	specialCamReset()
	TrainingSpecial.CancelAll()
	local state = v8
	v8 = nil
	if v7 then finishCombo(v7, "cancelled") end
	if state then finishCombo(state, "cancelled") end
end
local function hookDeath(instance)
	local humanoid = instance:WaitForChild("Humanoid", 10)
	if humanoid and humanoid:IsA("Humanoid") then humanoid.Died:Connect(cancelCombos) end
end
LocalPlayer.CharacterAdded:Connect(function(character)
	cancelCombos()
	task.spawn(hookDeath, character)
end)
if LocalPlayer.Character then task.spawn(hookDeath, LocalPlayer.Character) end

TrainingThrow.OnClientEvent:Connect(function(player)
	if type(player) ~= "table" then return end
	if player.Second then
		local interval = math.max(0.1, (tonumber(player.Interval) or 0.5) / 2)
		local isUserId = player.UserId == LocalPlayer.UserId
		if not isUserId then
			local model = stationFor(player.UserId)
			local currentCamera = Workspace.CurrentCamera
			if
				not model
				or not currentCamera
				or LocalPlayer:GetAttribute("PerformanceMode") == true
				or (model:GetPivot().Position - currentCamera.CFrame.Position).Magnitude > 60
			then
				onRemoteThrow(player)
				return
			end
		end
		local clone = table.clone(player)
		local clone2 = table.clone(player)
		clone.Interval = interval
		clone2.Interval = interval
		clone.Half = 1
		clone2.Half = 2
		clone.Seq, clone2.StartAt = (tonumber(player.Seq) or 2) - 1, (tonumber(player.StartAt) or 0) + interval
		clone2.XP = player.Second
		if type(player.PowerTotal) == "number" then
			clone.PowerTotal = player.PowerTotal - player.Second
		end
		if not isUserId then
			onRemoteThrow(clone)
			onRemoteThrow(clone2)
			return
		end
		onLocalThrow(clone)
		task.delay(interval, function()
			if LocalPlayer:GetAttribute("IsTraining") == true then
				onLocalThrow(clone2)
			elseif gain then
				gain:Fire(clone2)
			end
		end)
		return
	end
	if player.UserId == LocalPlayer.UserId then
		onLocalThrow(player)
	else
		onRemoteThrow(player)
	end
end)

local UserInputService = game:GetService("UserInputService")
local TrainingStop = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("TrainingStop")
local trainingFade = Instance.new("ScreenGui")
trainingFade.Name = "TrainingFade"
trainingFade.IgnoreGuiInset = true
trainingFade.ResetOnSpawn = false
trainingFade.DisplayOrder = 50
trainingFade.Parent = LocalPlayer:WaitForChild("PlayerGui")
local frame = Instance.new("Frame")
frame.Size = UDim2.fromScale(1, 1)
frame.BackgroundColor3 = Color3.new(0, 0, 0)
frame.BackgroundTransparency = 1
frame.BorderSizePixel = 0
frame.Parent = trainingFade
local count3 = 0
local function fadeThrough(callback)
	count3 += 1
	local thisCount = count3
	task.delay(2.6, function()
		if count3 == thisCount and frame.BackgroundTransparency < 0.95 then
			tween(frame, 0.2, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine)
		end
	end)

	tween(frame, 0.15, { BackgroundTransparency = 0.06 }, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
	task.delay(0.16, function()
		if count3 ~= thisCount then return end
		pcall(callback)
		if count3 ~= thisCount then return end
		tween(frame, 0.3, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine)
	end)
end

local walkSpeed
local function lockMovement(flag: boolean)
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		walkSpeed = nil
	elseif flag then
		if walkSpeed == nil then walkSpeed = humanoid.WalkSpeed end
		humanoid.WalkSpeed = 0
		humanoid.AutoRotate = false
	else
		if walkSpeed ~= nil then humanoid.WalkSpeed = walkSpeed end
		walkSpeed = nil
		humanoid.AutoRotate = true
	end
end
LocalPlayer.CharacterAdded:Connect(function() walkSpeed = nil end)

local nameSet2 = { Pad = true, PadTop = true, PadBase = true }
local parts = {}
local function padParts(instance)
	local parts = {}
	local visual = instance and instance:FindFirstChild("Visual")
	if visual then
		for _, part in ipairs(visual:GetDescendants()) do
			if part:IsA("BasePart") and nameSet2[part.Name] then table.insert(parts, part) end
		end
	end
	return parts
end
local function topOf(part)
	local cframe, halfSize = part.CFrame, part.Size / 2
	return part.Position.Y
		+ math.abs(cframe.RightVector.Y) * halfSize.X
		+ math.abs(cframe.UpVector.Y) * halfSize.Y
		+ math.abs(cframe.LookVector.Y) * halfSize.Z
end
local function setPadSolid(instance, padSolid: boolean)
	for _, part in ipairs(parts) do
		part.CanCollide = false
	end
	table.clear(parts)
	if not padSolid then return end
	for _, part in ipairs(padParts(instance)) do
		part.CanCollide = true
		table.insert(parts, part)
	end
end

local lastTime3 = 0
local function padsGone(): boolean
	if #parts == 0 then return true end
	for _, part in ipairs(parts) do
		if not part:IsDescendantOf(Workspace) then return true end
	end
	return false
end
local function keepOnPad(instance)
	setPadSolid(instance, true)
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoidRootPart or not humanoid or #parts == 0 then return end
	local maxValue = -math.huge
	for _, part in ipairs(parts) do
		maxValue = math.max(maxValue, topOf(part))
	end
	local y = maxValue + humanoid.HipHeight + humanoidRootPart.Size.Y / 2 + 0.05
	if humanoidRootPart.Position.Y < y - 0.25 then
		humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
		humanoidRootPart.CFrame += Vector3.new(0, y - humanoidRootPart.Position.Y, 0)
	end
end

local cameraMaxZoomDistance
local currentVector3
local flag = false
local cframe
local framing2
local lastTime4 = 0

local function lineOfSight(origin: Vector3, vector3: Vector3, ancestor): number
	local filterDescendantsInstances = { Effects }
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then table.insert(filterDescendantsInstances, player.Character) end
	end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local direction = vector3 - origin
	for _ = 1, 6 do
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances
		local raycastResult = Workspace:Raycast(origin, direction, raycastParams)
		if not raycastResult then return direction.Magnitude end
		local instance = raycastResult.Instance

		if
			instance:IsA("BasePart")
			and (
				instance.Transparency > 0.6
				or not (instance.CanCollide or ancestor and instance:IsDescendantOf(ancestor))
			)
		then
			table.insert(filterDescendantsInstances, instance)
		else
			return math.max(0, (raycastResult.Position - origin).Magnitude - 0.8)
		end
	end
	return direction.Magnitude
end
local function framing(vector3: Vector3, vector: Vector3, distance: number, ancestor)
	local target = vector3 + vector * math.clamp(distance * 0.42, 3, 7) + Vector3.new(0, -1.3, 0)
	local cframe
	local maxLineOfSight = -1
	for _, v in ipairs({ 1, -1 }) do
		local product = vector:Cross(Vector3.yAxis).Unit * v
		local sum = vector3 - vector * 6 + product * 9 + Vector3.new(0, 5.2, 0)
		local distance2 = (sum - target).Magnitude
		local lineOfSight2 = lineOfSight(target, sum, ancestor)
		if lineOfSight2 > maxLineOfSight then
			maxLineOfSight = lineOfSight2
			local position = target + (sum - target).Unit * math.max(math.min(lineOfSight2, distance2), 6)
			cframe = CFrame.lookAt(position, target)
		end
		if lineOfSight2 >= distance2 - 0.01 then
			break
		end
	end
	return cframe
end
local function ease(progress: number): number
	return progress * progress * (3 - progress * 2)
end
local v10 = 0
local lastTime5 = 0

local currentCFrame
local function _(p: number)
	local success, result = pcall(function()
		return game:GetService("GuiService").ReducedMotionEnabled
	end)
	if success and result then return end
	local now = os.clock()
	v10 = p
	lastTime5 = now
end
local function fn4(vector3: Vector3, vector: Vector3, distance: number, instance)
	local currentCamera = Workspace.CurrentCamera
	currentVector3 = vector3
	cframe = currentCamera.CFrame
	framing2 = framing(vector3, vector, distance, instance)
	lastTime4 = os.clock()
	flag = true
	currentCamera.CameraType = Enum.CameraType.Scriptable
	RunService:UnbindFromRenderStep("TrainingCam")
	specialCamReset()
	RunService:BindToRenderStep("TrainingCam", Enum.RenderPriority.Camera.Value + 1, function(value: number)
		if not flag or not framing2 then return end
		local progress = math.clamp((os.clock() - lastTime4) / 0.6, 0, 1)
		local currentCamera = Workspace.CurrentCamera
		if currentCamera.CameraType ~= Enum.CameraType.Scriptable then
			currentCamera.CameraType = Enum.CameraType.Scriptable
		end
		local cframe2 = if cframe and progress < 1 then cframe:Lerp(framing2, ease(progress)) else framing2

		local elapsed = os.clock() - lastTime5
		if v10 > 0 and elapsed < 0.5 then
			local product = v10 * math.exp(-elapsed * 7) * math.sin(elapsed * 26)
			cframe2 *= CFrame.new(0, -product * 0.15, -product)
		elseif v10 > 0 then
			v10 = 0
		end
		cframe2 = specialCam(cframe2, value)
		currentCamera.CFrame = cframe2
		currentCFrame = cframe2
	end)
end
local function callback(flag2: boolean)
	specialCamReset()
	auraStopNow()
	if not flag and Workspace.CurrentCamera.CameraType ~= Enum.CameraType.Scriptable then return end
	flag = false
	RunService:UnbindFromRenderStep("TrainingCam")
	local currentCamera = Workspace.CurrentCamera
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if flag2 and humanoidRootPart then
		local lookVector = humanoidRootPart.CFrame.LookVector
		currentCamera.CFrame = CFrame.lookAt(
			humanoidRootPart.Position - lookVector * 12 + Vector3.new(0, 5, 0),
			humanoidRootPart.Position + Vector3.new(0, 1.5, 0)
		)
	end
	if humanoid then currentCamera.CameraSubject = humanoid end
	currentCamera.CameraType = Enum.CameraType.Custom
	currentVector3 = nil
end

LocalPlayer.CharacterAdded:Connect(function(character)
	auraStopNow()
	specialCamReset()
	if flag then
		flag = false
		RunService:UnbindFromRenderStep("TrainingCam")
		local currentCamera = Workspace.CurrentCamera
		local humanoid = character:WaitForChild("Humanoid", 5)
		if humanoid then currentCamera.CameraSubject = humanoid end
		currentCamera.CameraType = Enum.CameraType.Custom
	end
end)
local function enterSession()
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local instance = v6 or stationFor(LocalPlayer.UserId)
	local targetFace = instance and instance:FindFirstChild("TargetFace")
	local throwSpot = instance and instance:FindFirstChild("ThrowSpot")
	if not humanoidRootPart or not targetFace or not throwSpot then return end
	lockMovement(true)

	setPadSolid(instance, true)
	local y = humanoidRootPart.Position.Y
	local paddedParts = padParts(instance)
	if #paddedParts > 0 and humanoid then
		local maxValue = -math.huge
		for _, paddedPart in ipairs(paddedParts) do
			maxValue = math.max(maxValue, topOf(paddedPart))
		end
		y = maxValue + humanoid.HipHeight + humanoidRootPart.Size.Y / 2 + 0.05
	end
	local vector3 = Vector3.new(throwSpot.Position.X, y, throwSpot.Position.Z)
	local vector3_2 = Vector3.new(targetFace.Position.X - vector3.X, 0, targetFace.Position.Z - vector3.Z)
	local vector = if vector3_2.Magnitude > 0.1 then vector3_2.Unit else humanoidRootPart.CFrame.LookVector
	humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
	humanoidRootPart.CFrame = CFrame.lookAt(vector3, vector3 + vector)

	fn4(vector3, vector, (targetFace.Position - vector3).Magnitude, instance)
end

local function leaveSession()
	lockMovement(false)
	setPadSolid()
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then humanoid.CameraOffset = Vector3.zero end
	if cameraMaxZoomDistance ~= nil then
		LocalPlayer.CameraMaxZoomDistance = cameraMaxZoomDistance
		cameraMaxZoomDistance = nil
	end

	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart and currentVector3 then
		local startTime = os.clock()

		while os.clock() - startTime < 0.9 and (humanoidRootPart.Position - currentVector3).Magnitude < 4 do
			task.wait()
		end
	end
	callback(true)
end

local lastTime6 = 0

local lastTime7 = -1_000_000_000
LocalPlayer:GetAttributeChangedSignal("EngagementPromptOpen"):Connect(function()
	if LocalPlayer:GetAttribute("EngagementPromptOpen") ~= true then lastTime7 = os.clock() end
end)
UserInputService.JumpRequest:Connect(function()
	if LocalPlayer:GetAttribute("IsTraining") ~= true then return end
	if LocalPlayer:GetAttribute("EngagementPromptOpen") == true or os.clock() - lastTime7 < 0.75 then
		return
	end
	if os.clock() - lastTime6 < 0.5 then return end
	lastTime6 = os.clock()
	TrainingStop:FireServer()
end)

RunService.RenderStepped:Connect(function(dt)
	if LocalPlayer:GetAttribute("IsTraining") ~= true then return end
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local instance = v6 or stationFor(LocalPlayer.UserId)
	v6 = instance
	if not humanoid or not humanoidRootPart or not instance then return end
	local targetFace = instance:FindFirstChild("TargetFace")
	if not targetFace then return end

	if padsGone() and os.clock() - lastTime3 > (if #parts == 0 then 0.2 else 0) then
		lastTime3 = os.clock()
		keepOnPad(instance)
	end
	if humanoid.WalkSpeed ~= 0 and walkSpeed ~= nil then humanoid.WalkSpeed = 0 end
	humanoid.AutoRotate = false
	local position = humanoidRootPart.Position

	if currentVector3 then
		local currentVector3_2 = currentVector3
		if Vector3.new(position.X - currentVector3_2.X, 0, position.Z - currentVector3_2.Z).Magnitude > 0.02 then
			position = Vector3.new(currentVector3_2.X, position.Y, currentVector3_2.Z)
		end
		local assemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity
		if assemblyLinearVelocity.X ~= 0 or assemblyLinearVelocity.Z ~= 0 then
			humanoidRootPart.AssemblyLinearVelocity = Vector3.new(0, assemblyLinearVelocity.Y, 0)
		end
	end
	local vector3 = Vector3.new(targetFace.Position.X - position.X, 0, targetFace.Position.Z - position.Z)
	if vector3.Magnitude < 0.1 then return end
	local cframe = CFrame.lookAt(position, position + vector3.Unit)
	local alpha = 1 - math.exp(-dt * 14)
	humanoidRootPart.CFrame = CFrame.new(position) * (humanoidRootPart.CFrame - position):Lerp(cframe - position, alpha)
end)

LocalPlayer:GetAttributeChangedSignal("IsTraining"):Connect(function()
	if LocalPlayer:GetAttribute("IsTraining") == true then
		v6 = stationFor(LocalPlayer.UserId)
		lockMovement(true)
		task.defer(enterSession)
		if isTwins(LocalPlayer.Character) then
			setTwinsStance(true)
		else
			setTrainStance(true)
		end

		return
	end
	cancelCombos()

	if one2 and one2.IsPlaying then one2:Stop(0.15) end
	setTwinsStance(false)
	setTrainStance(false)
	if one3 and one3.IsPlaying then one3:Stop(0.2) end
	lockMovement(false)
	fadeThrough(leaveSession)

	task.delay(1.4, function()
		if LocalPlayer:GetAttribute("IsTraining") == true then return end
		local currentCamera = Workspace.CurrentCamera
		local flag2 = currentCamera.CameraType == Enum.CameraType.Scriptable
			and currentCFrame ~= nil
			and (currentCamera.CFrame.Position - currentCFrame.Position).Magnitude < 0.05
		if flag or flag2 then
			pcall(callback, true)
			local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if humanoid and currentCamera.CameraSubject ~= humanoid then
				currentCamera.CameraSubject = humanoid
			end
			if currentCamera.CameraType == Enum.CameraType.Scriptable then
				currentCamera.CameraType = Enum.CameraType.Custom
			end
		end
		currentCFrame = nil
	end)
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then humanoid.AutoRotate = true end
	if one and one.IsPlaying then one:Stop(0.2) end
	if currentData and character and v6 then
		local currentData2 = currentData
		currentData = nil
		launch(character, v6, v5, true, currentData2)
	end
	task.delay(0.6, function()
		if character and LocalPlayer:GetAttribute("IsTraining") ~= true then
			setHeldHidden(character, false)
		end
	end)
end)

local function gaugeNums()
	if directPower then
		local PowerConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PowerConfig"))
		local power = tonumber(LocalPlayer:GetAttribute("Power")) or 0
		local world, v = PowerConfig.NextWorld(math.max(power, tonumber(LocalPlayer:GetAttribute("ReachFloor")) or 0))
		if not world then return 1, 1 end
		return power, v
	end
	return LocalPlayer:GetAttribute("XP") or 0, LocalPlayer:GetAttribute("XPNext") or 10
end
local function updateGauge(model, p: number, p2: number)
	local gaugeFrame = model:FindFirstChild("GaugeFrame")
	local powerFill = model:FindFirstChild("PowerFill")
	if not gaugeFrame or not powerFill then return end
	local clamped = if p2 > 0 then math.clamp(p / p2, 0, 1) else 0
	local y = 0.25 + clamped * (gaugeFrame.Size.Y - 0.6)
	local cframe = gaugeFrame.CFrame * CFrame.new(0, -gaugeFrame.Size.Y / 2 + 0.3 + y / 2, 0)
	tween(
		powerFill,
		0.25,
		{ Size = Vector3.new(powerFill.Size.X, y, powerFill.Size.Z), CFrame = cframe },
		Enum.EasingStyle.Quint
	)
end

local function trackStation(model)
	if not model:IsA("Model") then return end
	local parts = {}
	for _, part in ipairs(model:GetChildren()) do
		if part:IsA("BasePart") and (part.Name == "PadBracket" or part.Name == "PadCross") then
			table.insert(parts, part)
		end
	end

	local parts2 = {}
	local function collectGlows()
		table.clear(parts2)
		for _, part in ipairs(model:GetDescendants()) do
			if part:IsA("BasePart") and part:GetAttribute("ActiveGlow") == true then
				table.insert(parts2, part)
			end
		end
	end
	collectGlows()
	local throwSpot = model:FindFirstChild("ThrowSpot")
	local padLight = throwSpot and throwSpot:FindFirstChild("PadLight")
	local trainZone = model:FindFirstChild("TrainZone")
	local padHint = trainZone and trainZone:FindFirstChild("PadHint")
	local count = 0
	local function refresh()
		local active = model:GetAttribute("Active") == true
		local _isUserId = model:GetAttribute("OwnerUserId") == LocalPlayer.UserId
		if padLight then
			padLight.Enabled = active
			if padLight:GetAttribute("BaseBrightness") == nil then
				padLight:SetAttribute("BaseBrightness", padLight.Brightness)
			end
			padLight.Brightness = padLight:GetAttribute("BaseBrightness") * 0.7
		end
		if padHint then padHint.Enabled = false end
		for _, part in ipairs(parts2) do
			local surfaceAppearance = part:FindFirstChildOfClass("SurfaceAppearance")

			if surfaceAppearance then
				pcall(function() surfaceAppearance.EmissiveStrength = if active then 5 else 3 end)
			end
			local pointLight = part:FindFirstChildOfClass("PointLight")
			if pointLight then
				tween(pointLight, 0.25, { Brightness = if active then 1.5 else 0.7 })
			end
		end
		count += 1
		local thisCount = count
		if active then
			task.spawn(function()
				while count == thisCount and model.Parent do
					for _, part in ipairs(parts) do
						tween(part, 0.45, { Transparency = 0.45 }, Enum.EasingStyle.Sine)
					end
					task.wait(0.45)
					for _, part in ipairs(parts) do
						tween(part, 0.45, { Transparency = 0 }, Enum.EasingStyle.Sine)
					end
					task.wait(0.45)
				end
			end)
		else
			for _, part in ipairs(parts) do
				part.Transparency = 0
			end
		end
	end
	model:GetAttributeChangedSignal("Active"):Connect(refresh)
	model:GetAttributeChangedSignal("OwnerUserId"):Connect(refresh)

	model:GetAttributeChangedSignal("Tier"):Connect(function()
		task.wait(0.3)
		collectGlows()
		refresh()
	end)
	refresh()
	if model:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
		updateGauge(model, gaugeNums())
	end
end
CollectionService:GetInstanceAddedSignal("TrainingStation"):Connect(trackStation)
for _, trainingStation in ipairs(CollectionService:GetTagged("TrainingStation")) do
	task.spawn(trackStation, trainingStation)
end

local function gaugeFromAttributes()
	local model = stationFor(LocalPlayer.UserId)
	if model then updateGauge(model, gaugeNums()) end
end
LocalPlayer:GetAttributeChangedSignal(directPower and "Power" or "XP"):Connect(function()
	if LocalPlayer:GetAttribute("IsTraining") == true then
		task.delay(TrainingConfig.ReleaseTime + TrainingConfig.FlightTime, gaugeFromAttributes)
	else
		gaugeFromAttributes()
	end
end)