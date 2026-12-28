local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local ThrowConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ThrowConfig"))
local MapConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("MapConfig"))

local ThrowCamera = {}

local function weaponFactor(model): number
	if not model then return 1 end
	local success, result = pcall(function()
		local _, size = model:GetBoundingBox()
		return size
	end)
	if not success or typeof(result) ~= "Vector3" then return 1 end
	local list = { result.X, result.Y, result.Z }
	table.sort(list)
	local item, item2 = list[3], list[2]
	return math.clamp((item / 7.4) ^ 0.85 + math.max(0, item2 - 1.5) * 0.06, 1, 1.9)
end
ThrowCamera.WeaponFactor = weaponFactor

local function smooth(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - value * 2)
end
local function easeOutCubic(progress: number)
	progress = math.clamp(progress, 0, 1)
	return 1 - (1 - progress) ^ 3
end
local function easeInOutSine(progress: number): number
	progress = math.clamp(progress, 0, 1)
	return -(math.cos(math.pi * progress) - 1) / 2
end

local isActive = false
local fn
local lastTime = -math.huge
local v = 0

function ThrowCamera.Pulse(value: number?)
	lastTime = os.clock()
	v = value or 1
end

local clamped = 0
local sum = 0
local lastTime2 = -math.huge
local v2 = 0
local v3 = 0
local v4 = 6
local reducedMotion = false
pcall(function() reducedMotion = UserSettings():GetService("UserGameSettings").ReducedMotion end)
function ThrowCamera.SetFocus(value: number)
	clamped = math.clamp(value, -1, 1)
end

local vector3 = Vector3.zero
local sum2 = Vector3.zero
function ThrowCamera.SetFormationOffset(formationOffset: Vector3)
	vector3 = formationOffset
end
function ThrowCamera.Kick(p: number, p2: number, value: number?)
	lastTime2 = os.clock()
	v2 = p
	v3 = if reducedMotion then p2 * 0.25 else p2
	v4 = value or 6
end
function ThrowCamera.ReducedMotion()
	return reducedMotion
end

ThrowCamera.SnappyLaunch = false

local clamped2 = 1
function ThrowCamera.SetImpactStrength(value: number)
	clamped2 = math.clamp(value, 0, 3)
end

function ThrowCamera.IsActive()
	return isActive
end

function ThrowCamera.Play(object, data, data2)
	local currentCamera = Workspace.CurrentCamera
	isActive = true
	local facing = data.Facing

	local unit = facing:Cross(Vector3.yAxis).Unit

	local unit2 = (facing + Vector3.yAxis * MapConfig.RisePerStud).Unit
	local unit3 = unit:Cross(unit2).Unit

	local cframe = currentCamera.CFrame
	currentCamera.CameraType = Enum.CameraType.Scriptable

	local kind = "chase"
	local startTime = os.clock()
	local duration = object.traj and object.traj.Duration or 2
	local snappyLaunch = ThrowCamera.SnappyLaunch
	ThrowCamera.SnappyLaunch = false
	local min = math.min(if snappyLaunch then 0.85 else 1.25, duration * (snappyLaunch and 0.38 or 0.45))
	local min2 = math.min(if snappyLaunch then 0.08 else 0.2, min * 0.5)
	local v = if snappyLaunch then 0.18 else 0.3
	local cframe2 = object:GetCFrame()
	local position = cframe2.Position
	local weaponK = weaponFactor(object.model)
	if object.enc then object.enc.weaponK = weaponK end

	local spearFlightFocus = Instance.new("DepthOfFieldEffect")
	spearFlightFocus.Name = "SpearFlightFocus"
	spearFlightFocus.NearIntensity = 0
	spearFlightFocus.FarIntensity = 0
	spearFlightFocus.InFocusRadius = 7
	spearFlightFocus.FocusDistance = 10
	spearFlightFocus.Parent = currentCamera
	local farIntensity = 0
	local function releaseDof(duration: number)
		if not spearFlightFocus.Parent then return end
		local spearFlightFocus2 = spearFlightFocus
		if duration <= 0 then
			spearFlightFocus2:Destroy()
			return
		end
		TweenService:Create(spearFlightFocus2, TweenInfo.new(duration), { FarIntensity = 0 }):Play()
		task.delay(duration + 0.05, function() spearFlightFocus2:Destroy() end)
	end
	fn = function()
		releaseDof(0)
	end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local filterDescendantsInstances = {}
	for _, childName in ipairs({ "Effects", "Projectiles", "PlacedPetsLocal", "StreamFocus" }) do
		local child = Workspace:FindFirstChild(childName)
		if child then table.insert(filterDescendantsInstances, child) end
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then table.insert(filterDescendantsInstances, player.Character) end
	end
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances

	local function blocked(origin: Vector3, vector3: Vector3)
		local direction = vector3 - origin
		for _ = 1, 4 do
			local raycastResult = Workspace:Raycast(origin, direction, raycastParams)
			if not raycastResult then
				break
			end
			if raycastResult.Instance.Transparency < 0.95 and raycastResult.Instance.CanCollide then
				return raycastResult.Position - direction.Unit * 0.8
			end
			origin = raycastResult.Position + direction.Unit * 0.05
			direction = vector3 - origin
			if direction.Magnitude < 0.1 then
				break
			end
		end
		return vector3
	end
	local lastTime3 = startTime
	local cframe3 = cframe
	local fieldOfView = 70
	local random = Random.new()
	local clamped3 = math.clamp(data.Distance * 0.08, 6, 40)
	lastTime = -math.huge
	clamped, sum, lastTime2 = 0, 0, -math.huge
	clamped2 = 1
	vector3, sum2 = Vector3.zero, Vector3.zero
	local count = data.Split and data.Split.Count or 1

	local function finish()
		RunService:UnbindFromRenderStep("SpearThrowCamera")
		currentCamera.CFrame = data2.getReturnCFrame()
		currentCamera.FieldOfView = 70
		if not data2.keepScriptable or not data2.keepScriptable() then
			currentCamera.CameraType = Enum.CameraType.Custom
		end
		isActive = false
		if data2.onDone then data2.onDone() end
	end

	RunService:BindToRenderStep("SpearThrowCamera", Enum.RenderPriority.Camera.Value + 1, function(dt: number)
		local now = os.clock()
		if kind == "chase" then
			local position2 = (if object.GetLiveCFrame then object:GetLiveCFrame() else object:GetCFrame()).Position
			local v5 = if object.GetFlightTime then object:GetFlightTime() else now - startTime
			local speedFraction = if object.GetSpeedFraction then object:GetSpeedFraction() else 1
			local clamped4 = math.min(dt, 0.1)
			local remaining = 1 - math.exp(-clamped4 * 3.5)

			sum += (clamped - sum) * (1 - math.exp(-clamped4 * 5))
			local currentSum = sum
			local remaining2 = if currentSum >= 0 then 1 - currentSum * 0.45 else 1 - currentSum * 0.55
			local remaining3 = if currentSum >= 0 then 1 - currentSum * 0.3 else 1 - currentSum * 0.7

			sum2 += (vector3 - sum2) * (1 - math.exp(-clamped4 * 4))
			local position3 = position2 + sum2
			local sum3 = position3
				- unit2 * (remaining2 * 12 * weaponK)
				+ unit3 * (remaining3 * 4.2 * weaponK ^ 0.8)
				+ unit * (remaining2 * 3.2 * weaponK)
			local position4 = position3 + unit2 * (weaponK * 10) + unit3 * 0.6 + unit * (weaponK * 1.1199999999999999)
			local smoothed = smooth(v5 / 0.9)
			local sum4 = cframe.Position
				+ Vector3.yAxis * (smoothed * 2.2)
				- facing * (smoothed * 2.5)
				+ (position2 - position) * (smoothed * 0.35)
			local alpha = smooth((v5 - min2) / (min - min2))
			local position5 = sum4:Lerp(sum3, alpha)
			local cframe4 = CFrame.lookAt(position5, position2:Lerp(position4, alpha))
			local alpha2 = smooth((now - startTime) / v)
			if alpha2 < 1 then
				cframe4 = CFrame.new(position5) * cframe.Rotation:Lerp(cframe4.Rotation, alpha2)
			end

			local v6, v7 = 0, 0
			local v8
			local value = 0
			local enc = object.enc
			if enc and object.opts and object.opts.getTime then
				local success, result, v9, alpha3, v10, v11 = pcall(
					enc.CameraShot,
					enc,
					math.max(0, object.opts.getTime()),
					position2
				)
				if success and result and alpha3 > 0 then
					cframe4 = cframe4:Lerp(result, alpha3)
					v6 = v9
					v7 = alpha3
					if type(v10) == "number" and type(v11) == "number" then
						v8 = v10
						value = v11
					end
				end
			end

			local elapsed = now - lastTime2
			local product = v2 * math.exp(-elapsed * v4)
			local max = v3 * math.exp(-elapsed * v4 * 1.4)
			if max > 0.005 then
				cframe4 = cframe4
					* CFrame.new(random:NextNumber(-max, max), random:NextNumber(-max, max), 0)
					* CFrame.Angles(0, 0, random:NextNumber(-max, max) * 0.04)
			end
			currentCamera.CFrame = cframe4
			local fieldOfView2 = math.clamp(
				alpha * 3 + 70 - math.max(currentSum, 0) * 7 + math.max(-currentSum, 0) * 6 + product + v6,
				20,
				110
			)

			if v8 and value > 0 and v8 < fieldOfView2 then
				fieldOfView2 += (v8 - fieldOfView2) * math.clamp(value, 0, 1)
			end
			currentCamera.FieldOfView = fieldOfView2

			farIntensity += (
				((speedFraction * 0.18 + 0.04) * alpha + math.max(currentSum, 0) * 0.3) * (1 - v7)
				- farIntensity
			)
				* remaining
			spearFlightFocus.FocusDistance = (position2 - cframe4.Position).Magnitude
			spearFlightFocus.FarIntensity = farIntensity
			spearFlightFocus.InFocusRadius = 7

			if enc and enc.Dof and object.opts and object.opts.getTime then
				local success, result, v9, v10, v11 = pcall(
					enc.Dof,
					enc,
					math.max(0, object.opts.getTime()),
					cframe4.Position
				)
				if success and v11 and v11 > 0 then
					spearFlightFocus.FocusDistance += (result - spearFlightFocus.FocusDistance) * v11
					spearFlightFocus.InFocusRadius += (v9 - spearFlightFocus.InFocusRadius) * v11
					spearFlightFocus.FarIntensity += (v10 - spearFlightFocus.FarIntensity) * v11
				end
			end
			if object.landed then
				releaseDof(0.4)
				kind = "land"
				lastTime3 = now
				cframe3 = currentCamera.CFrame
				fieldOfView = currentCamera.FieldOfView
				if data2.onLanded then task.spawn(data2.onLanded) end
			end
		elseif kind == "land" then
			local elapsed = now - lastTime3
			local ground = data.Ground
			local v5 = object.finalCF and object.finalCF.Position - Vector3.new(0, 0.3, 0) or ground

			local clamped4 = math.min(count - 1, 9)

			local position2 = ground
				- unit2 * (clamped4 * 1.35 + 15)
				+ Vector3.yAxis * (clamped4 * 0.9 + 5.5)
				+ unit * (clamped4 * 0.25)
			local cframe4 = CFrame.lookAt(position2, v5 + unit2 * 4) * CFrame.new(0, 0, -math.min(elapsed, 2) * 0.6)
			local eggStrike = data.EggStrike
			if eggStrike then
				local clamped5 = math.clamp(eggStrike.Hs / 3.8, 0.85, 1.5)
				local target = eggStrike.P:Lerp(eggStrike.pivot.Position + Vector3.yAxis * eggStrike.Hs * 0.5, 0.35)
				local position3 = eggStrike.P
					- eggStrike.dh * 6.8 * clamped5
					- eggStrike.side * 4.4 * clamped5
					+ Vector3.new(0, 1.8, 0) * clamped5
				cframe4 = CFrame.lookAt(position3, target) * CFrame.new(0, 0, -math.min(elapsed, 2) * 0.2)
			end
			local cframe5 = cframe3:Lerp(cframe4, easeOutCubic(elapsed / 0.6))

			local product = (reducedMotion and 0.3 or 1) * clamped2
			local product2 = math.exp(-elapsed * 9) * math.cos(elapsed * 24) * product
			if math.abs(product2) > 0.002 then
				local localVector = cframe5:VectorToObjectSpace(unit2)
				cframe5 = cframe5
					* CFrame.new(localVector * (product2 * 0.45) + Vector3.new(0, product2 * -0.3, 0))
					* CFrame.Angles(product2 * -0.019198621771937627, 0, 0)
			end
			if elapsed < 0.38 then
				local max = 0.119 * (1 - elapsed / 0.38) * product
				cframe5 *= CFrame.new(random:NextNumber(-max, max), random:NextNumber(-max, max), 0)
			end
			local elapsed2 = now - lastTime2
			local max = v3 * math.exp(-elapsed2 * v4 * 1.4)
			if max > 0.005 then
				cframe5 *= CFrame.new(random:NextNumber(-max, max), random:NextNumber(-max, max), 0)
			end
			currentCamera.CFrame = cframe5
			currentCamera.FieldOfView = fieldOfView
				+ (70 - fieldOfView) * easeOutCubic(elapsed / 0.6)
				- clamped2 * 3.5 * math.exp(-elapsed * 8) * (reducedMotion and 0.3 or 1)
			if data2.runHold and elapsed >= (data.ImpactBeat or ThrowConfig.ImpactBeat) then
				kind = "external"
				task.spawn(function()
					local success, result = pcall(data2.runHold, 70)
					if not success then warn("[ThrowCamera] hold sequence failed:", result) end
					if not isActive then return end
					if data2.coverReturn then
						kind = "covered"
						local success2, result2 = pcall(data2.coverReturn)
						if not success2 then
							warn("[ThrowCamera] cover transition failed:", result2)
						end
						if not isActive then return end
						RunService:UnbindFromRenderStep("SpearThrowCamera")
						currentCamera.FieldOfView = 70
						isActive = false
						if data2.onReturnStart then data2.onReturnStart() end
						if data2.onDone then data2.onDone() end
						return
					end
					kind = "return"
					lastTime3 = os.clock()
					cframe3 = currentCamera.CFrame
					currentCamera.FieldOfView = 70
					if data2.onReturnStart then task.spawn(data2.onReturnStart) end
				end)
			elseif not data2.runHold and elapsed >= ThrowConfig.LandHoldTime then
				kind = "return"
				lastTime3 = now
				cframe3 = currentCamera.CFrame
				if data2.onReturnStart then task.spawn(data2.onReturnStart) end
			end
		elseif kind == "return" then
			local progress = (now - lastTime3) / (data.ReturnTime or ThrowConfig.CameraReturnTime)
			local returnCFrame = data2.getReturnCFrame()
			if progress >= 1 then
				finish()
				return
			end
			local alpha = easeInOutSine(progress)
			local position2 = cframe3.Position:Lerp(returnCFrame.Position, alpha)
				+ Vector3.yAxis * math.sin(math.pi * alpha) * clamped3
			local lerped = cframe3.LookVector:Lerp(returnCFrame.LookVector, alpha)
			currentCamera.CFrame = CFrame.lookAt(position2, position2 + lerped)
		end
	end)
end

task.spawn(function()
	local Players = game:GetService("Players")
	local localPlayer = Players.LocalPlayer
	local count = 0
	while true do
		task.wait(1)
		local currentCamera = Workspace.CurrentCamera
		local v = currentCamera
			and not isActive
			and currentCamera.CameraType == Enum.CameraType.Custom
			and localPlayer:GetAttribute("IsThrowing") ~= true
			and localPlayer:GetAttribute("IsTraining") ~= true
			and localPlayer:GetAttribute("AdminRaid") ~= true
		if v and math.abs(currentCamera.FieldOfView - 70) > 0.5 then
			count += 1
			if count >= 3 then
				currentCamera.FieldOfView = 70
				count = 0
			end
		else
			count = 0
		end
	end
end)

function ThrowCamera.Cancel()
	if not isActive then return end
	RunService:UnbindFromRenderStep("SpearThrowCamera")
	if fn then
		fn()
		fn = nil
	end
	local currentCamera = Workspace.CurrentCamera
	currentCamera.CameraType = Enum.CameraType.Custom
	currentCamera.FieldOfView = 70
	isActive = false
end

return ThrowCamera