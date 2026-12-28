local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SpearVFX = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SpearVFX"))

local GraphicsTier = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GraphicsTier"))
local FxClock = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FxClock"))
local BoardZone = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BoardZone"))
local instances = {}
local endTime = 0
local endTime2 = 0

local object = setmetatable({}, { __mode = "k" })
local function inView(currentCamera, model, now): boolean
	local position = model:GetPivot().Position
	local viewportPoint = currentCamera:WorldToViewportPoint(position)
	local viewportSize = currentCamera.ViewportSize
	local v, v2 = viewportSize.X * 0.3, viewportSize.Y * 0.3
	if
		viewportPoint.Z > -6
		and viewportPoint.X > -v
		and viewportPoint.X < viewportSize.X + v
		and viewportPoint.Y > -v2
		and viewportPoint.Y < viewportSize.Y + v2
	then
		object[model] = now
		return true
	end
	return now - (object[model] or -1_000_000_000) < 1.5
end

local function visibleHead(instance): boolean?
	local spear_Head = instance:FindFirstChild("Spear_Head", true)
	return spear_Head
		and spear_Head:IsA("BasePart")
		and spear_Head.Transparency < 1
		and spear_Head.LocalTransparencyModifier < 1
end

local function scan()
	local currentCamera = Workspace.CurrentCamera
	local list = {}
	if currentCamera then
		local position = currentCamera.CFrame.Position
		local now = os.clock()
		local localPlayer = Players.LocalPlayer
		for _, player in Players:GetPlayers() do
			local character = player.Character

			for _, childName in { "EquippedSpear", "EquippedSpearL" } do
				local model = character and character:FindFirstChild(childName)

				if
					model
					and model:IsA("Model")
					and model:GetAttribute("FxDimmed") ~= true
					and SpearVFX.IsSupported(model)
					and not BoardZone.Covers(model:GetPivot().Position)
				then
					local distance = (model:GetPivot().Position - position).Magnitude
					if
						distance < SpearVFX.IdleRange
						and visibleHead(model)
						and (player == localPlayer or distance < 22 or inView(currentCamera, model, now))
					then
						table.insert(list, { model = model, distance = if player == localPlayer then -1 else distance })
					end
				end
			end
		end

		for _, childName in { "Projectiles", "Effects" } do
			local child = Workspace:FindFirstChild(childName)
			for _, model in if child then child:GetChildren() else {} do
				if
					model:IsA("Model")
					and (
						model:GetAttribute("TwinsLanded") == true
						or model:GetAttribute("SpearLanded") == true
						or model:GetAttribute("IdleInFlight") == true
						or child.Name == "Projectiles"
							and (
								model:GetAttribute("SpearId") == "Elemental_Twins"
								or model:GetAttribute("SpearId") == "Genesis_Twins"
								or model.Name:sub(1, 12) == "LandedSpear_"
							)
					)
					and SpearVFX.IsSupported(model)
					and visibleHead(model)
				then
					local distance = (model:GetPivot().Position - position).Magnitude
					if distance < SpearVFX.IdleRange * 1.5 and (distance < 22 or inView(currentCamera, model, now)) then
						table.insert(list, { model = model, distance = distance })
					end
				end
			end
		end

		local effects = Workspace:FindFirstChild("Effects")
		local huntCine = effects and effects:FindFirstChild("HuntCine")
		local huntDouble = huntCine and huntCine:FindFirstChild("HuntDouble")
		for _, childName in { "EquippedSpear", "EquippedSpearL" } do
			local child = huntDouble and huntDouble:FindFirstChild(childName)
			if child and SpearVFX.IsSupported(child) and visibleHead(child) then
				table.insert(list, { model = child, distance = -2 })
			end
		end
		table.sort(list, function(a, b) return a.distance < b.distance end)
	end

	local modelSet = {}
	for i = 1, math.min(#list, GraphicsTier.Get().idleSpears or SpearVFX.IdleLimit, SpearVFX.IdleLimit) do
		local model = list[i].model
		modelSet[model] = true
		if not instances[model] then
			instances[model] = FxClock.With(model, SpearVFX.StartIdle, model)
		end
	end
	for k, instance in instances do
		if not modelSet[k] then
			instance:Destroy()
			instances[k] = nil
		end
	end
end

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	if now >= endTime then
		endTime = now + 0.18
		scan()
	end
	if now < endTime2 then return end
	endTime2 = now + 0.04
	for k, instance in instances do
		if k.Parent and visibleHead(k) then
			instance:Update(now)
		else
			instance:Destroy()
			instances[k] = nil
		end
	end
end)