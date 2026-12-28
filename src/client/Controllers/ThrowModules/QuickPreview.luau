local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ViewportModelCache = require(Shared:WaitForChild("ViewportModelCache"))
local RewardCard = require(script.Parent:WaitForChild("RewardCard"))
local ClaimPrompt = require(script.Parent:WaitForChild("ClaimPrompt"))

local LocalPlayer = Players.LocalPlayer
local QuickPreview = {}

local function mountCreature(parent, p)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local pets = assets and assets:FindFirstChild("Pets")
	local model = pets and pets:FindFirstChild(tostring(p.PetId))
	if not model or not model:IsA("Model") then return nil end
	local clone = ViewportModelCache.Clone(model)
	local _, size = clone:GetBoundingBox()
	local max = math.max(size.X, size.Y, size.Z)
	if max > 0 and max < 4 then
		pcall(function() clone:ScaleTo(clone:GetScale() * (6 / max)) end)
	end
	local cframe, size2 = clone:GetBoundingBox()
	clone:PivotTo(clone:GetPivot() - cframe.Position)
	clone.Parent = parent
	local mutation = type(p.Mutation) == "table" and p.Mutation or nil
	if mutation and type(mutation.Visual) == "string" and mutation.Visual ~= "Normal" then
		local success, VisualMutation = pcall(require, Shared:WaitForChild("VisualMutation"))
		if success and VisualMutation and VisualMutation.ApplyAsync then
			pcall(VisualMutation.ApplyAsync, clone, p.PetId, mutation.Visual)
		end
	end
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	camera.Parent = parent
	parent.CurrentCamera = camera
	local halfMagnitude = size2.Magnitude / 2
	local v = halfMagnitude / math.tan(math.rad(camera.FieldOfView / 2)) * 0.75
	local lookVector = (CFrame.Angles(0, math.rad(200), 0) * CFrame.Angles(math.rad(-10), 0, 0)).LookVector
	camera.CFrame = CFrame.lookAt(-lookVector * v, Vector3.new(0, -size2.Y * 0.04, 0))
	return clone
end

function QuickPreview.Show(p)
	if type(p) ~= "table" then return nil end
	local quickHatchPreview = Instance.new("ScreenGui")
	quickHatchPreview.Name = "QuickHatchPreview"
	quickHatchPreview.ResetOnSpawn = false
	quickHatchPreview.IgnoreGuiInset = true
	quickHatchPreview.DisplayOrder = 40
	quickHatchPreview.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	quickHatchPreview.Parent = LocalPlayer:WaitForChild("PlayerGui")
	local dim = Instance.new("Frame")
	dim.Name = "Dim"
	dim.Size = UDim2.fromScale(1, 1)
	dim.BackgroundColor3 = Color3.new(0, 0, 0)
	dim.BackgroundTransparency = 1
	dim.BorderSizePixel = 0
	dim.ZIndex = 1
	dim.Parent = quickHatchPreview
	TweenService:Create(dim, TweenInfo.new(0.2), { BackgroundTransparency = 0.45 }):Play()
	local descendants = {}
	pcall(function()
		local position = workspace.CurrentCamera.CFrame.Position
		local function take(instance)
			for _, descendant in ipairs(instance:GetDescendants()) do
				if descendant:IsA("BasePart") or descendant:IsA("Decal") then
					table.insert(descendants, descendant)
				end
			end
		end
		local effects = workspace:FindFirstChild("Effects")
		local hatchCine = effects and effects:FindFirstChild("HatchCine")
		local strikeEgg = hatchCine and hatchCine:FindFirstChild("StrikeEgg")
		if strikeEgg then take(strikeEgg) end
		local zones = workspace:FindFirstChild("Zones")
		for _, instance in ipairs(if zones then zones:GetChildren() else {}) do
			local decorEggs = instance:FindFirstChild("DecorEggs")
			for _, model in ipairs(if decorEggs then decorEggs:GetChildren() else {}) do
				if model:IsA("Model") and (model:GetPivot().Position - position).Magnitude < 60 then
					take(model)
				end
			end
		end
	end)
	local function hideEggs()
		for _, descendant in ipairs(descendants) do
			if descendant.LocalTransparencyModifier < 1 then
				descendant.LocalTransparencyModifier = 1
			end
		end
	end
	hideEggs()
	local heartbeatConnection = RunService.Heartbeat:Connect(hideEggs)

	local result = RewardCard.Band()
	local creature = Instance.new("ViewportFrame")
	creature.Name = "Creature"
	creature.BackgroundTransparency = 1
	creature.Ambient = Color3.fromRGB(190, 190, 200)
	creature.LightColor = Color3.fromRGB(255, 250, 240)
	creature.ZIndex = 3
	local isNumber = type(result) == "table" and type(result[1]) == "number" and type(result[2]) == "number"
	local yScale = if isNumber then result[1] else 0.22
	local v = if isNumber then result[2] else 0.62
	creature.AnchorPoint = Vector2.new(0.5, 0)
	creature.Position = UDim2.fromScale(0.5, yScale)
	creature.Size = UDim2.fromScale(0.6, math.max(0.2, v - yScale))
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.Parent = creature
	creature.Parent = quickHatchPreview
	local clone = mountCreature(creature, p)
	local renderSteppedConnection
	if clone then
		local pivot = clone:GetPivot()
		local ry = 0
		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			ry += dt * 0.6
			clone:PivotTo(pivot * CFrame.Angles(0, ry, 0))
		end)
	end

	local success, result2 = pcall(RewardCard.New, quickHatchPreview, p, { staticOdds = true, oddsDelay = 0.05 })
	if success and type(result2) == "table" and type(result2.ShowBottom) == "function" then
		pcall(result2.ShowBottom)
	end
	if not success then warn("[QuickPreview] card:", result2) end

	local result3 = ClaimPrompt.Show({ minDelay = 0.25 })
	local endTime = os.clock() + 0.3
	local function onReturnButton(vector2: Vector2): boolean
		local claimPrompt = LocalPlayer.PlayerGui:FindFirstChild("ClaimPrompt")
		local returnToLine = claimPrompt and claimPrompt:FindFirstChild("ReturnToLine", true)
		if not returnToLine or not returnToLine:IsA("GuiObject") then return false end
		local guiInset = GuiService:GetGuiInset()
		for _, vector in ipairs({ vector2, vector2 + guiInset }) do
			local absolutePosition, absoluteSize = returnToLine.AbsolutePosition, returnToLine.AbsoluteSize
			if
				vector.X >= absolutePosition.X
				and vector.X <= absolutePosition.X + absoluteSize.X
				and vector.Y >= absolutePosition.Y
				and vector.Y <= absolutePosition.Y + absoluteSize.Y
			then
				return true
			end
		end
		return false
	end
	local inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
		local userInputType = input.UserInputType
		if userInputType ~= Enum.UserInputType.MouseButton1 and userInputType ~= Enum.UserInputType.Touch then
			return
		end
		if os.clock() < endTime then return end
		if onReturnButton(Vector2.new(input.Position.X, input.Position.Y)) then return end
		pcall(result3.Claim, "continue")
	end)
	local success2 = pcall(function() result3.Wait() end)
	local choice = result3.Choice
	if not success2 then pcall(ClaimPrompt.ForceAll) end
	inputBeganConnection:Disconnect()
	heartbeatConnection:Disconnect()
	for _, descendant in ipairs(descendants) do
		if descendant.Parent then descendant.LocalTransparencyModifier = 0 end
	end
	if renderSteppedConnection then renderSteppedConnection:Disconnect() end
	if success and type(result2) == "table" and type(result2.Destroy) == "function" then
		pcall(result2.Destroy)
	end
	pcall(function() result3.Destroy() end)
	quickHatchPreview:Destroy()
	return choice
end

return QuickPreview