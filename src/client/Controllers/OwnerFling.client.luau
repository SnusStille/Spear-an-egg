local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local FxKit = require(Shared:WaitForChild("FxKit"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local newVector3 = Vector3.new

local color = Color3.fromRGB(255, 196, 70)
local color2 = Color3.fromRGB(255, 72, 60)

local dict = {
	boom = 103912794403228,
	strike = 132630941842281,
	launch = 116874005643857,
	wind = 100121769111081,
	land = 91572742039628,
	puff = 126365422933353,
}
local dict2 = { boom = { 12, 13.47 } }

local function sound(key: string, volume: number, playbackSpeed: number, parent)
	local ownerFling = Instance.new("Sound")
	ownerFling.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
	local soundId = "rbxassetid://" .. dict[key]
	ownerFling.Name = "OwnerFling"
	ownerFling.SoundId = soundId
	ownerFling.Volume = volume
	ownerFling.PlaybackSpeed = playbackSpeed
	ownerFling.RollOffMode, ownerFling.RollOffMinDistance, ownerFling.RollOffMaxDistance = Enum.RollOffMode.InverseTapered, 60, 420
	if dict2[key] then
		ownerFling.PlaybackRegionsEnabled, ownerFling.PlaybackRegion = true, NumberRange.new(dict2[key][1], dict2[key][2])
	end
	ownerFling.Parent = parent
	if dict2[key] then ownerFling.TimePosition = dict2[key][1] end
	ownerFling:Play()
	task.delay(6, function() ownerFling:Destroy() end)
	return ownerFling
end
local function fxFolder(duration: number)
	local ownerFlingFx = Instance.new("Folder")
	ownerFlingFx.Name = "OwnerFlingFx"
	ownerFlingFx.Parent = workspace:FindFirstChild("Effects") or workspace
	task.delay(duration, function() ownerFlingFx:Destroy() end)
	return ownerFlingFx
end
local function spot(parent, position: Vector3)
	local part = Instance.new("Part")
	local cframe = CFrame.new(position)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.one
	part.CFrame = cframe
	part.Parent = parent
	return part
end

local function blast(position: Vector3, vector: Vector3, vector_2: Vector3?)
	local ownerFlingFx = fxFolder(4)
	local part = spot(ownerFlingFx, position)
	sound("boom", 0.8, 0.95, part)
	sound("strike", 0.42, 0.7, part)
	sound("launch", 0.5, 0.9, part)

	if vector_2 and (vector_2 - position).Magnitude > 3 then
		pcall(function()
			local unit = newVector3(position.X - vector_2.X, 0, position.Z - vector_2.Z).Unit
			local cframe = CFrame.fromMatrix(vector_2 + unit * 2.2, unit:Cross(Vector3.yAxis).Unit, unit)
			FxKit.Shock(ownerFlingFx, cframe, { r0 = 0.6, r = 5, dur = 0.3, c = color, a = 1, b = 3 })
			FxKit.Shock(ownerFlingFx, cframe * CFrame.new(0, math.min(12, (vector_2 - position).Magnitude * 0.45), 0), {
				r0 = 1,
				r = 8,
				dur = 0.36,
				c = color2,
				a = 0.9,
				b = 3,
			})
		end)
	end
	pcall(function()
		local cframe = CFrame.fromMatrix(position - vector * 1.5, vector:Cross(Vector3.yAxis).Unit, vector)
		FxKit.Burst(ownerFlingFx, CFrame.new(position), {
			{ "hit", 1, { s = 1.3 } },
			{ "streak", 30, { s = 1.7, sp = 1.3, c = color } },
			{ "spark", 30, { s = 1.3, sp = 1.6, c = color } },
			{ "mist", 10, { s = 0.9, c = color2 } },
		}, { life = 2.5 })
		FxKit.Shock(ownerFlingFx, cframe, { r0 = 1.5, r = 17, dur = 0.5, c = color, a = 1, b = 3.2 })
		FxKit.Shock(ownerFlingFx, cframe * CFrame.new(0, 2.4, 0), {
			r0 = 1,
			r = 10,
			dur = 0.4,
			c = color2,
			a = 1,
			b = 3.4,
		})
		FxKit.Burst(ownerFlingFx, CFrame.new(position - Vector3.new(0, 2.8, 0)), {
			{ "puff", 12, { s = 1.1, sp = 1.8, c = Color3.fromRGB(214, 206, 190), spread = Vector2.new(85, 85) } },
			{ "rock", 9, { s = 0.7, c = Color3.fromRGB(96, 150, 74) } },
		}, { life = 2.5 })
	end)
end
local function touchdown(position: Vector3)
	local ownerFlingFx = fxFolder(3)
	local part = spot(ownerFlingFx, position)
	sound("land", 0.5, 0.86, part)
	sound("puff", 0.2, 0.8, part)
	pcall(function()
		local cframe = CFrame.new(position - Vector3.new(0, 2.7, 0))
		FxKit.Burst(ownerFlingFx, cframe, {
			{ "puff", 16, { s = 1.15, sp = 2, c = Color3.fromRGB(214, 206, 190), spread = Vector2.new(86, 86) } },
			{ "rock", 8, { s = 0.6, c = Color3.fromRGB(96, 150, 74) } },
		}, { life = 2.5 })
		FxKit.Shock(ownerFlingFx, cframe * CFrame.new(0, 0.15, 0), {
			r0 = 1,
			r = 11,
			dur = 0.45,
			c = Color3.fromRGB(255, 236, 200),
			a = 0.7,
			b = 2,
		})
	end)
end

local debounce = false
local function fly(position: Vector3)
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if
		debounce
		or not character
		or not humanoid
		or not humanoidRootPart
		or humanoid.Health <= 0
		or humanoidRootPart.Anchored
	then
		return
	end
	if LocalPlayer:GetAttribute("IsThrowing") == true or LocalPlayer:GetAttribute("IsTraining") == true then
		return
	end
	debounce = true
	local currentCamera = workspace.CurrentCamera
	local fieldOfView = currentCamera.FieldOfView
	local humanoidRootPartPosition = humanoidRootPart.Position
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { character, (workspace:FindFirstChild("Effects")) }
	raycastParams.RespectCanCollide = true
	local raycastResult = workspace:Raycast(
		newVector3(position.X, 30, position.Z),
		Vector3.new(0, -40, 0),
		raycastParams
	)
	if raycastResult then
		position = newVector3(
			position.X,
			raycastResult.Position.Y + humanoidRootPart.Size.Y / 2 + humanoid.HipHeight,
			position.Z
		)
	end
	local vector3 = newVector3(position.X - humanoidRootPartPosition.X, 0, position.Z - humanoidRootPartPosition.Z)
	local unit = if vector3.Magnitude > 0.1 then vector3.Unit else Vector3.xAxis

	local y = math.clamp(39 - (humanoidRootPartPosition.Y + position.Y) / 2, 6, 30)
	local currentTrack
	local success, result = pcall(function()
		if humanoid.Sit then
			humanoid.Sit = false
			task.wait()
		end
		humanoid.PlatformStand = true
		pcall(function()
			local animate = character:FindFirstChild("Animate")
			local fall = animate and animate:FindFirstChild("fall")
			local animation = fall and fall:FindFirstChildWhichIsA("Animation")
			local animator = humanoid:FindFirstChildOfClass("Animator")
			if animation and animator then
				local track = animator:LoadAnimation(animation)
				track.Priority = Enum.AnimationPriority.Action4
				track.Looped = true
				track:Play(0.05, 1, 3.4)
				currentTrack = track
			end
		end)
		local startTime = os.clock()
		local currentPosition = humanoidRootPartPosition
		repeat
			local dt = RunService.Heartbeat:Wait()
			if not humanoidRootPart.Parent or humanoid.Health <= 0 or LocalPlayer.Character ~= character then
				return
			end
			local clamped = math.min(1, (os.clock() - startTime) / 2)
			local remaining = 1 - (1 - clamped) ^ 1.25
			local position2 = newVector3(
				humanoidRootPartPosition.X + (position.X - humanoidRootPartPosition.X) * remaining,
				math.min(
					39,
					humanoidRootPartPosition.Y
						+ (position.Y - humanoidRootPartPosition.Y) * clamped
						+ y * 4 * clamped * (1 - clamped)
				),
				humanoidRootPartPosition.Z + (position.Z - humanoidRootPartPosition.Z) * remaining
			)
			humanoidRootPart.CFrame = CFrame.lookAt(position2, position2 - unit)
				* CFrame.Angles(
					6 * math.pi * (1 - (1 - clamped) ^ 1.6),
					0,
					math.sin(clamped * 9) * 0.25 * (1 - clamped)
				)
			humanoidRootPart.AssemblyLinearVelocity = (position2 - currentPosition) / math.max(dt, 1 / 240)
			humanoidRootPart.AssemblyAngularVelocity = Vector3.zero
			currentPosition = position2
			currentCamera.FieldOfView = fieldOfView + (1 - clamped) ^ 2 * 18 * math.min(1, clamped * 14)
			humanoid.CameraOffset = Vector3.zero:Lerp(
				newVector3(math.noise(os.clock() * 22, 1), math.noise(os.clock() * 22, 7), 0) * 2.2,
				math.max(0, 1 - clamped * 3.2)
			)
		until clamped >= 1

		humanoidRootPart.CFrame = CFrame.lookAt(position, position - unit)
		humanoidRootPart.AssemblyLinearVelocity = unit * 14
	end)
	if not success then warn("[OwnerFling] " .. tostring(result)) end
	currentCamera.FieldOfView = fieldOfView
	if currentTrack then currentTrack:Stop(0.15) end
	if humanoid.Parent then
		humanoid.CameraOffset = Vector3.zero
		humanoid.PlatformStand = false
		if humanoid.Health > 0 then humanoid:ChangeState(Enum.HumanoidStateType.Running) end
	end
	debounce = false
end

local ownerFling = Remotes:WaitForChild("OwnerFling", 60)
if not ownerFling then return end
ownerFling.OnClientEvent:Connect(function(userId: number, vector: Vector3, position: Vector3, vector3: Vector3?)
	if typeof(vector) ~= "Vector3" or typeof(position) ~= "Vector3" then return end
	local currentCamera = workspace.CurrentCamera
	local vector3_2 = newVector3(position.X - vector.X, 0, position.Z - vector.Z)
	local isUserId = userId == LocalPlayer.UserId
	if
		LocalPlayer:GetAttribute("IsThrowing") ~= true
		and currentCamera
		and (currentCamera.CFrame.Position - vector).Magnitude < 420
	then
		task.spawn(blast, vector, if vector3_2.Magnitude > 0.1 then vector3_2.Unit else Vector3.xAxis, vector3)
		if not isUserId then task.delay(2, touchdown, position) end
	end
	if isUserId then
		fly(position)
		local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if humanoidRootPart then touchdown(humanoidRootPart.Position) end
	end
end)

local LiveEventConfig = require(Shared:WaitForChild("LiveEventConfig"))
if not LiveEventConfig.AdminUserIds or not LiveEventConfig.AdminUserIds[LocalPlayer.UserId] then
	return
end
local UIKit = require(Shared:WaitForChild("UIKit"))
local OwnerAdmin = Remotes:WaitForChild("OwnerAdmin", 60)
if not OwnerAdmin then return end
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local currentPlayer
local endTime = 0

local ownerFlingMark = Instance.new("Highlight")
local Occluded = Enum.HighlightDepthMode.Occluded
ownerFlingMark.Name = "OwnerFlingMark"
ownerFlingMark.FillColor = color2
ownerFlingMark.FillTransparency = 0.75
ownerFlingMark.OutlineColor = color
ownerFlingMark.OutlineTransparency = 0.1
ownerFlingMark.DepthMode = Occluded
ownerFlingMark.Enabled = false
ownerFlingMark.Parent = PlayerGui

local isStudio = RunService:IsStudio()
local function everybody()
	local players = Players:GetPlayers()
	local studioFakePlayers = if isStudio then workspace:FindFirstChild("StudioFakePlayers") else nil
	if studioFakePlayers then
		for _, model in ipairs(studioFakePlayers:GetChildren()) do
			if model:IsA("Model") then table.insert(players, model) end
		end
	end
	return players
end
local function charOf(player)
	return if player:IsA("Player") then player.Character else player
end
local function free(instance): boolean
	return instance:GetAttribute("IsThrowing") ~= true
		and instance:GetAttribute("IsTraining") ~= true
		and instance:GetAttribute("InThrowCinematic") ~= true
end
local function rootOf(player)
	local instance = charOf(player)
	local humanoid = instance and instance:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = instance and instance:FindFirstChild("HumanoidRootPart")
	return if humanoid and humanoid.Health > 0 and humanoidRootPart then humanoidRootPart else nil
end
local function armed()
	local character = LocalPlayer.Character
	return character ~= nil and character:GetAttribute("SpearDrawn") == true and free(LocalPlayer) and not debounce
end
local function can(instance)
	if instance == LocalPlayer or not free(instance) or (tonumber(instance:GetAttribute("TutorialStep")) or 0) > 0 then
		return nil
	end
	local root = rootOf(instance)
	if not root or math.abs(root.Position.X) > 93 or root.Position.Z < -4 or root.Position.Z > 131 then
		return nil
	end
	return root
end

local function under(mouseLocation: Vector2)
	local currentCamera = workspace.CurrentCamera
	local root = rootOf(LocalPlayer)
	if not currentCamera or not root then return nil end
	local foundInstance
	local minMagnitude = 1_000_000_000
	for _, instance in ipairs(everybody()) do
		local result = can(instance)
		if result and (result.Position - root.Position).Magnitude < 70 then
			local viewportPoint, onScreen = currentCamera:WorldToViewportPoint(result.Position)
			if onScreen then
				local ratio = currentCamera.ViewportSize.Y
					/ 2
					/ math.tan(math.rad(currentCamera.FieldOfView) / 2)
					/ math.max(1, viewportPoint.Z)
				local magnitude = Vector2.new(
					viewportPoint.X - mouseLocation.X,
					(viewportPoint.Y - mouseLocation.Y) * 0.7
				).Magnitude
				if math.max(26, ratio * 2.6) > magnitude and magnitude < minMagnitude then
					foundInstance = instance
					minMagnitude = magnitude
				end
			end
		end
	end
	return foundInstance
end

local function near(p: number, flag: boolean)
	local root = rootOf(LocalPlayer)
	if not root then return nil end
	local foundInstance
	local maxDistance = p
	for _, instance in ipairs(everybody()) do
		local result = can(instance)
		if result then
			local offset = result.Position - root.Position
			if
				maxDistance > offset.Magnitude
				and (not flag or offset.Magnitude < 3 or offset.Unit:Dot(root.CFrame.LookVector) > 0.35)
			then
				foundInstance = instance
				maxDistance = offset.Magnitude
			end
		end
	end
	return foundInstance
end
local function show(player)
	currentPlayer = player
	ownerFlingMark.Adornee = if player then charOf(player) else nil
	ownerFlingMark.Enabled = player ~= nil
end
local function press(player)
	if not player or not armed() or os.clock() < endTime then
		return
	end
	endTime = os.clock() + 0.4
	show(nil)
	pcall(function()
		OwnerAdmin:InvokeServer(
			"fling",
			if player:IsA("Player") then { userId = player.UserId } else { dummy = player.Name }
		)
	end)
end
UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
	if gameProcessed or input.UserInputType ~= Enum.UserInputType.MouseButton1 or not armed() then
		return
	end
	press(under(UserInputService:GetMouseLocation()) or near(13, true))
end)

local v
if UserInputService.TouchEnabled then
	local ownerFlingTouch = Instance.new("ScreenGui")
	local deviceSafeInsets = Enum.ScreenInsets.DeviceSafeInsets
	ownerFlingTouch.Name = "OwnerFlingTouch"
	ownerFlingTouch.ResetOnSpawn = false
	ownerFlingTouch.DisplayOrder = 4
	ownerFlingTouch.Enabled = false
	ownerFlingTouch.ScreenInsets = deviceSafeInsets
	ownerFlingTouch.Parent = PlayerGui
	UIKit.Button(ownerFlingTouch, {
		name = "Throw",
		size = UDim2.fromOffset(84, 40),
		position = UDim2.new(1, -122, 1, -118),
		anchor = Vector2.new(1, 1),
		colors = UIKit.C.Red,
		text = "THROW",
		textSize = 18,
		onClick = function() press(currentPlayer) end,
	})
	v = ownerFlingTouch
end
while true do
	task.wait(0.1)
	local player
	if armed() and os.clock() >= endTime then
		player = if v then near(24, false) else under(UserInputService:GetMouseLocation()) or near(13, true)
	end
	if player ~= currentPlayer or player and ownerFlingMark.Adornee ~= charOf(player) then
		show(player)
	end

	if v then v.Enabled = player ~= nil end
end