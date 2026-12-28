local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local parent = script.Parent
local AvatarActor = require(parent:WaitForChild("ThrowModules"):WaitForChild("HatchCine"):WaitForChild("AvatarActor"))
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Celestial_Spear = require(Shared:WaitForChild("SpearVFXCustom"):WaitForChild("Celestial_Spear"))

local rad = math.rad
local Euler = AvatarActor.Euler

local nameSet = {
	HumanoidRootPart = true,
	LowerTorso = true,
	UpperTorso = true,
	Head = true,
	LeftUpperArm = true,
	LeftLowerArm = true,
	LeftHand = true,
	RightUpperArm = true,
	RightLowerArm = true,
	RightHand = true,
	LeftUpperLeg = true,
	LeftLowerLeg = true,
	LeftFoot = true,
	RightUpperLeg = true,
	RightLowerLeg = true,
	RightFoot = true,
}

local Map = Workspace:WaitForChild("Map")
local LuckySpin = Map:WaitForChild("LuckySpin", 30)
local spinPad = LuckySpin and LuckySpin:WaitForChild("SpinPad", 30)
if not spinPad then return end
local y = spinPad.Position.Y - spinPad.Size.Y / 2

local x = spinPad.Position.X + 15.5
local z = spinPad.Position.Z + 0.9

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.FilterDescendantsInstances = { LuckySpin }
local raycastResult = Workspace:Raycast(
	Vector3.new(spinPad.Position.X + 8, y + 2, z),
	Vector3.new(14, 0, 0),
	raycastParams
)
if raycastResult and math.abs(raycastResult.Normal.X + 1) < 0.05 then
	x = raycastResult.Position.X
end

local unit = Vector3.new(-1, 0, 0.85).Unit
local cross = unit:Cross(Vector3.yAxis)
local vector = -cross

local cframe = CFrame.identity

local raycastParams2 = RaycastParams.new()
raycastParams2.FilterType = Enum.RaycastFilterType.Exclude
raycastParams2.FilterDescendantsInstances = { LuckySpin }
local x2 = spinPad.Position.X + 13.9
local raycastResult2 = Workspace:Raycast(
	Vector3.new(x2, y + 2.5, spinPad.Position.Z),
	Vector3.new(0, 0, -40),
	raycastParams2
)
if raycastResult2 and raycastResult2.Normal.Z > 0.95 then
	cframe = CFrame.new(x2, 0, raycastResult2.Position.Z) * CFrame.Angles(0, math.rad(90), 0) * CFrame.new(-x, 0, -z)
end

local product = cframe * Vector3.new(x, y, z)

local currentCelestialShowcase
local currentAvatarActor
local spear
local v
local v2
local label
local currentUiGradient
local v3
local lastShown = false
local flag = true
local count = 0
local lastTime = 0
local startTime = os.clock()
local endTime = 0

local function strip(character)
	local archivable = character.Archivable
	character.Archivable = true
	local success, result = pcall(function() return character:Clone() end)
	character.Archivable = archivable
	if not success or not result then return nil end
	for _, descendant in ipairs(result:GetDescendants()) do
		if descendant.Parent then
			local hasAccessory = descendant:FindFirstAncestorOfClass("Accessory") ~= nil
			if descendant:IsA("Model") and descendant.Parent == result then
				descendant:Destroy()
			elseif
				descendant:IsA("BasePart") and descendant.Parent == result and not nameSet[descendant.Name]
				or not hasAccessory
					and (
						descendant:IsA("ParticleEmitter")
						or descendant:IsA("Beam")
						or descendant:IsA("Trail")
						or descendant:IsA("Light")
						or descendant:IsA("Fire")
						or descendant:IsA("Smoke")
						or descendant:IsA("Sparkles")
						or descendant:IsA("Highlight")
					)
			then
				descendant:Destroy()
			end
		end
	end

	return result
end

local function corners(cframe: CFrame, size: Vector3)
	local halfSize = size / 2
	local result = table.create(8)
	for _, v in ipairs({ -1, 1 }) do
		for _, v4 in ipairs({ -1, 1 }) do
			for _, v5 in ipairs({ -1, 1 }) do
				table.insert(result, cframe * Vector3.new(halfSize.X * v, halfSize.Y * v4, halfSize.Z * v5))
			end
		end
	end

	return result
end

local function backX(data)
	local maxX = -math.huge
	for _, key in ipairs({ "UpperTorso", "LowerTorso", "Head" }) do
		local part = data.parts[key]
		for _, v in ipairs(corners(data.cf[key], part.Size)) do
			maxX = math.max(maxX, v.X)
		end
	end
	return maxX
end
local function accessoryX(data)
	local maxX = -math.huge
	for _, extra in ipairs(data.extras) do
		if extra.part.Parent and extra.part.Transparency < 1 then
			for _, v in ipairs(corners(data.cf[extra.body] * extra.off, extra.part.Size)) do
				maxX = math.max(maxX, v.X)
			end
		end
	end
	return maxX
end

local function basePose()
	return {
		Waist = Euler(-1, -4, 0),
		Neck = Euler(-6, 12, 10),
	}
end

local function rootCF(data): CFrame
	local vector3 = Vector3.new(data.x, y + data.h, z)
	return CFrame.lookAt(vector3, vector3 + unit) * CFrame.Angles(rad(data.lean), 0, 0)
end

local function standGround(p)
	local lowerTorso = p.cf.LowerTorso
	return Vector3.new(lowerTorso.Position.X, y, lowerTorso.Position.Z) + unit * 0.75 + vector * (p.hipWidth + 0.05)
end

local function solve(object, data)
	local basePose2 = basePose()
	basePose2.RightWrist = data.wrist
	basePose2.LeftWrist = Euler(0, 0, 0)
	object:SetPose(rootCF(data), basePose2)

	object:LegIK("Left", standGround(object), (unit + vector * 0.3).Unit, 1)
	local lowerTorso = object.cf.LowerTorso
	if data.grounded then
		local sum = Vector3.new(lowerTorso.Position.X, y, lowerTorso.Position.Z)
			+ unit * 0.55
			+ cross * (object.hipWidth + 0.05)
		object:LegIK("Right", sum, (unit + cross * 0.3).Unit, 1)
	else
		object:LegIK(
			"Right",
			data.footTarget - Vector3.yAxis * object.J.RightAnkle.height,
			(unit + cross * 0.15).Unit,
			1
		)
		object.T.RightAnkle = object.T.RightAnkle * data.flex
		object:_fk(object.root)
	end
	local upperTorso = object.cf.UpperTorso

	local position = (upperTorso * object.J.RightShoulder.C0).Position
	local sum = object.J.RightShoulder.len + object.J.RightElbow.len

	local position2 = position
		+ (unit * 0.75 + cross * 0.62 - Vector3.new(0, 0.72, 0)).Unit * (sum * 0.92 + object.J.RightWrist.gripDrop)
	object:ArmIK("Right", position2, (-Vector3.yAxis - unit * 0.35 + cross * 0.45).Unit, 1)

	local difference = upperTorso.Position
		+ unit * (object.parts.UpperTorso.Size.Z * 0.5 + 0.42)
		+ cross * 0.32
		- Vector3.new(0, 0.38, 0)
	object:ArmIK("Left", difference, (vector - Vector3.new(0, 0.6, 0)).Unit, 1)
end

local function palm(p)
	local rightHand = p.cf.RightHand
	local worldVector = rightHand:VectorToWorldSpace(-Vector3.xAxis)
	return rightHand.Position + worldVector * (p.parts.RightHand.Size.X * 0.5), worldVector
end

local function maxX(data, key: string)
	local maxX2 = -math.huge
	for _, v in ipairs(corners(data.cf[key], data.parts[key].Size)) do
		maxX2 = math.max(maxX2, v.X)
	end
	return maxX2
end

local function calibrate(data)
	local state = {
		x = x - 1,
		h = data.standOffset - 0.15,
		lean = 9,
		grounded = false,
		wrist = CFrame.identity,
		flex = CFrame.identity,
	}
	state.footTarget = Vector3.new(x - 0.5, y + 1.45, z) + cross * 0.25
	local sum = data.J.LeftHip.len + data.J.LeftKnee.len
	for _ = 1, 4 do
		solve(data, state)

		state.x += x - 0.03 - backX(data)
		solve(data, state)

		local position = (data.cf.LowerTorso * data.J.LeftHip.C0).Position
		local vector = standGround(data) + Vector3.yAxis * data.J.LeftAnkle.height
		local magnitude = Vector3.new(position.X - vector.X, 0, position.Z - vector.Z).Magnitude
		local v = math.sqrt(math.max((sum * 0.96) ^ 2 - magnitude * magnitude, 0.25))
		state.h += vector.Y + v - position.Y
	end

	solve(data, state)
	local accOver = accessoryX(data) - x
	state.accOver = accOver
	if accOver > 0.95 then
		state.grounded = true
		state.lean = 3
		state.x -= accOver + 0.1
	end
	if not state.grounded then
		local flex, maxDot = CFrame.identity, -2
		for i = -80, 80, 10 do
			state.flex = Euler(i, 0, 0)
			solve(data, state)
			local worldVector = data.cf.RightFoot:VectorToWorldSpace(-Vector3.yAxis)
			local dot = worldVector:Dot(Vector3.xAxis)
			if dot > maxDot then
				flex = state.flex
				maxDot = dot
			end
		end
		state.flex = flex

		for _ = 1, 4 do
			solve(data, state)
			state.footTarget -= Vector3.new(maxX(data, "RightFoot") - (x - 0.01), 0, 0)
		end
		solve(data, state)
		state.footGap = x - maxX(data, "RightFoot")

		if state.footGap > 0.15 then
			state.grounded = true
			state.lean = 3
			state.flex = CFrame.identity
		end
	end

	local wrist, palmUp = CFrame.identity, -2
	for i = -180, 165, 15 do
		for _, v in ipairs({ -15, 0, 15 }) do
			state.wrist = Euler(v, i, 0)
			solve(data, state)
			local _, vector = palm(data)
			if palmUp < vector:Dot(Vector3.yAxis) then
				wrist = state.wrist
				palmUp = vector:Dot(Vector3.yAxis)
			end
		end
	end
	state.wrist = wrist
	state.palmUp = palmUp
	solve(data, state)
	return state
end

local function makeSpear()
	local spears = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Spears")
	local celestial_Spear = spears and spears:FindFirstChild("Celestial_Spear")
	if not celestial_Spear or not celestial_Spear:IsA("Model") then return nil end
	local celestialShowcaseSpear = celestial_Spear:Clone()
	for _, descendant in ipairs(celestialShowcaseSpear:GetDescendants()) do
		if descendant:IsA("LuaSourceContainer") or descendant:IsA("Sound") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.Massless = true
		end
	end
	celestialShowcaseSpear.Name = "CelestialShowcaseSpear"
	local pivot = celestialShowcaseSpear:GetPivot()
	local cframe, size = celestialShowcaseSpear:GetBoundingBox()
	local localPoint = pivot:PointToObjectSpace(cframe.Position)
	v = { off = CFrame.new(-localPoint.X, -localPoint.Y, -(localPoint.Z + size.Z / 2)) }
	return celestialShowcaseSpear
end

local function makeLabel(parent)
	local celestialShowcaseLabel = Instance.new("Part")
	celestialShowcaseLabel.Name = "CelestialShowcaseLabel"
	celestialShowcaseLabel.Anchored = true
	celestialShowcaseLabel.CanCollide = false
	celestialShowcaseLabel.CanQuery = false
	celestialShowcaseLabel.CanTouch = false
	celestialShowcaseLabel.Transparency = 1
	celestialShowcaseLabel.Size = Vector3.new(0.2, 0.2, 0.2)
	celestialShowcaseLabel.Position = cframe * (Vector3.new(x - 2.6, y + 0.5, z) + unit * 1.9 + vector * 0.6)
	celestialShowcaseLabel.Parent = parent
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Size = UDim2.new(4.6, 0, 1.25, 0)
	billboardGui.LightInfluence = 0
	billboardGui.MaxDistance = 135
	billboardGui.ResetOnSpawn = false
	billboardGui.Adornee = celestialShowcaseLabel
	billboardGui.Parent = celestialShowcaseLabel
	local function line(text: string, yScale: number, yScale2: number, textColor: Color3, thickness: number)
		local textLabel = Instance.new("TextLabel")
		textLabel.BackgroundTransparency = 1
		textLabel.Position = UDim2.fromScale(0, yScale)
		textLabel.Size = UDim2.fromScale(1, yScale2)
		textLabel.Font = Enum.Font.FredokaOne
		textLabel.TextScaled = true
		textLabel.Text = text
		textLabel.TextColor3 = textColor
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color = Color3.fromRGB(40, 20, 4)
		uiStroke.Thickness = thickness
		uiStroke.Parent = textLabel
		textLabel.Parent = billboardGui
		return textLabel
	end
	local textLabel = line("Celestial Spear", 0, 0.6, Color3.new(1, 1, 1), 2.5)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 200, 56)), ColorSequenceKeypoint.new(
			0.35,
			Color3.fromRGB(255, 150, 40)
		),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255, 248, 222)), ColorSequenceKeypoint.new(
			0.75,
			Color3.fromRGB(255, 222, 128)
		),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 200, 56)),
	})
	uiGradient.Parent = textLabel
	currentUiGradient = uiGradient
	line("Exclusive Animations", 0.6, 0.36, Color3.fromRGB(255, 242, 196), 2)
	return celestialShowcaseLabel
end

local function stopFx()
	if v2 then pcall(function() v2.Destroy() end) end
	v2 = nil
end

local function destroyAll()
	count += 1
	stopFx()
	if currentAvatarActor then pcall(function() currentAvatarActor:Destroy() end) end
	currentAvatarActor = nil
	v3 = nil
	spear = nil
	label = nil
	currentUiGradient = nil
	if currentCelestialShowcase then currentCelestialShowcase:Destroy() end
	currentCelestialShowcase = nil
	lastShown = false
end

local function setShown(shown: boolean)
	if not currentAvatarActor or lastShown == shown then return end
	lastShown = shown
	if currentCelestialShowcase then
		currentCelestialShowcase.Parent = if shown then Workspace else nil
	end
	if shown then
		if spear and not v2 then
			local success, result = pcall(Celestial_Spear.StartIdle, spear)
			if success then v2 = result end
		end
	else
		stopFx()
	end
end

local function build()
	destroyAll()
	local thisCount = count
	local character = LocalPlayer.Character
	if
		not character
		or not character:FindFirstChildOfClass("Humanoid")
		or not character:FindFirstChild("HumanoidRootPart")
	then
		return
	end
	local result = strip(character)
	if not result then return end
	local celestialShowcase = Instance.new("Folder")
	celestialShowcase.Name = "CelestialShowcase"
	local avatarActor, v = AvatarActor.new(result, celestialShowcase)
	result:Destroy()
	if thisCount ~= count then
		if avatarActor then avatarActor:Destroy() end
		celestialShowcase:Destroy()
		return
	end
	if not avatarActor then
		celestialShowcase:Destroy()
		warn("[CelestialShowcase] avatar not built: " .. tostring(v))
		return
	end
	avatarActor.model.Name = "CelestialShowcaseAvatar"
	currentCelestialShowcase = celestialShowcase
	currentAvatarActor = avatarActor
	local success, result2 = pcall(calibrate, avatarActor)
	if not success then
		warn("[CelestialShowcase] pose failed: " .. tostring(result2))
		destroyAll()
		return
	end
	v3 = result2
	celestialShowcase:SetAttribute("Mode", result2.grounded and "grounded" or "wall")
	celestialShowcase:SetAttribute("AccessoryOverWall", result2.accOver)
	celestialShowcase:SetAttribute("FootGap", result2.footGap)
	celestialShowcase:SetAttribute("PalmUp", result2.palmUp)
	spear = makeSpear()
	if spear then spear.Parent = celestialShowcase end
	label = makeLabel(celestialShowcase)
	flag = false
	avatarActor:Show()
	avatarActor:Commit()
	avatarActor.model:PivotTo(cframe * avatarActor.model:GetPivot())
end

local function placeSpear(elapsed: number)
	if not spear or not v or not v3 then return end
	if not v3.spearBase then
		local palm2 = palm(currentAvatarActor)

		v3.spearBase = cframe
			* (
				CFrame.new(palm2 + cross * 0.3)
				* CFrame.fromAxisAngle(Vector3.yAxis:Cross(cross).Unit, math.rad(8))
				* CFrame.fromAxisAngle(Vector3.yAxis:Cross(unit).Unit, math.rad(4))
				* CFrame.Angles(math.rad(90), 0, 0)
			)
	end
	local v4 = (0.5 - math.cos(elapsed * 2 * math.pi / 3.2) * 0.5) * 0.16 + 0.55
	spear:PivotTo(CFrame.new(Vector3.yAxis * v4) * v3.spearBase * v.off)
end

local function step()
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	local distance = (currentCamera.CFrame.Position - product).Magnitude
	if distance > 135 then
		setShown(false)
		return
	end
	if distance > 120 and not lastShown then return end
	if flag or not currentAvatarActor then
		local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if not humanoid or not (humanoid.Health > 0) or os.clock() < endTime then return end
		endTime = os.clock() + 3
		build()
		if not currentAvatarActor then return end
	end
	setShown(true)
	local now = os.clock()
	if distance > 70 and now - lastTime < 0.05 then return end
	lastTime = now
	local elapsed = now - startTime
	placeSpear(elapsed)
	if currentUiGradient then currentUiGradient.Offset = Vector2.new(elapsed / 2.6 % 2 - 1, 0) end
end

RunService:BindToRenderStep("CelestialShowcase", Enum.RenderPriority.Camera.Value + 2, function()
	local success, result = pcall(step)
	if not success then
		warn("[CelestialShowcase] " .. tostring(result))
		destroyAll()
		flag = true
	end
end)

local classNameSet = {
	Accessory = true,
	Shirt = true,
	Pants = true,
	ShirtGraphic = true,
	BodyColors = true,
	CharacterMesh = true,
}
local connections = {}
local changed = false
local function markDirty()
	if changed then return end
	changed = true
	task.delay(1.2, function()
		changed = false
		destroyAll()
		flag = true
		endTime = 0
	end)
end
local function watch(character)
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
	destroyAll()
	flag = true
	endTime = 0
	local function relevant(part)
		return classNameSet[part.ClassName] or part:IsA("BasePart") and nameSet[part.Name] and part.Parent == character
	end
	table.insert(connections, character.ChildAdded:Connect(function(child)
		if relevant(child) then
			markDirty()
		end
	end))
	table.insert(connections, character.ChildRemoved:Connect(function(child)
		if relevant(child) and character.Parent then
			markDirty()
		end
	end))
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid then
		for _, numberValue in ipairs(humanoid:GetChildren()) do
			if numberValue:IsA("NumberValue") then
				table.insert(connections, numberValue.Changed:Connect(markDirty))
			end
		end
		table.insert(connections, humanoid.Died:Connect(function()
			destroyAll()
			flag = true
		end))
	end
end
if LocalPlayer.Character then task.spawn(watch, LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(function(character)
	task.spawn(function()
		if not LocalPlayer:HasAppearanceLoaded() then
			local characterAppearanceLoaded = false
			local characterAppearanceLoadedConnection = LocalPlayer.CharacterAppearanceLoaded:Connect(function()
				characterAppearanceLoaded = true
			end)
			local startTime = os.clock()
			while not characterAppearanceLoaded and os.clock() - startTime < 4 do
				task.wait(0.1)
			end
			characterAppearanceLoadedConnection:Disconnect()
		end
		if LocalPlayer.Character == character then watch(character) end
	end)
end)
LocalPlayer.CharacterRemoving:Connect(function()
	destroyAll()
	flag = true
end)