local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local NumberFormat = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("NumberFormat"))
local LocalPlayer = Players.LocalPlayer

local FredokaOne = Enum.Font.FredokaOne
local color = Color3.fromRGB(14, 14, 22)

local plotOwnerDisplays = Instance.new("Folder")
plotOwnerDisplays.Name = "PlotOwnerDisplays"
plotOwnerDisplays.Parent = Workspace

local states = {}

local function label(parent, yOffset: number, yOffset2: number, textSize: number, textColor: Color3, thickness: number)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Font = FredokaOne
	textLabel.TextSize = textSize
	textLabel.TextColor3 = textColor
	textLabel.TextScaled = false
	textLabel.AnchorPoint = Vector2.new(0.5, 0)
	textLabel.Position = UDim2.new(0.5, 0, 0, yOffset)
	textLabel.Size = UDim2.new(1, 0, 0, yOffset2)
	textLabel.Text = ""
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = thickness
	uiStroke.Color = color
	uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	uiStroke.Parent = textLabel
	textLabel.Parent = parent
	return textLabel
end

local function build(plot)
	local part = Instance.new("Part")
	part.Name = plot.Name .. "_OwnerAnchor"
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Parent = plotOwnerDisplays
	local ownerDisplay = Instance.new("BillboardGui")
	ownerDisplay.Name = "OwnerDisplay"
	ownerDisplay.Size = UDim2.fromOffset(200, 124)
	ownerDisplay.LightInfluence = 0
	ownerDisplay.AlwaysOnTop = true
	ownerDisplay.SizeOffset = Vector2.new(0, 0.5)
	ownerDisplay.MaxDistance = 440
	ownerDisplay.ResetOnSpawn = false
	ownerDisplay.Adornee = part
	ownerDisplay.Enabled = false
	ownerDisplay.Parent = part

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromScale(1, 1)
	root.Parent = ownerDisplay

	local disc = Instance.new("Frame")
	disc.Name = "Disc"
	disc.AnchorPoint = Vector2.new(0.5, 0)
	disc.Position = UDim2.new(0.5, 0, 0, 6)
	disc.Size = UDim2.fromOffset(60, 60)
	disc.BackgroundColor3 = Color3.fromRGB(34, 36, 48)
	disc.Parent = root
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(1, 0)
	uiCorner.Parent = disc
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 3
	uiStroke.Color = Color3.new(1, 1, 1)
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = disc
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.new(1, 8, 1, 8)
	frame.BackgroundTransparency = 1
	frame.Parent = disc
	local uiCorner2 = Instance.new("UICorner")
	uiCorner2.CornerRadius = UDim.new(1, 0)
	uiCorner2.Parent = frame
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.Thickness = 2
	uiStroke2.Color = color
	uiStroke2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke2.Parent = frame
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.ScaleType = Enum.ScaleType.Crop
	imageLabel.Parent = disc
	local uiCorner3 = Instance.new("UICorner")
	uiCorner3.CornerRadius = UDim.new(1, 0)
	uiCorner3.Parent = imageLabel
	local name = label(root, 72, 24, 20, Color3.new(1, 1, 1), 2.4)
	local rate = label(root, 96, 22, 18, Color3.fromRGB(120, 255, 70), 2.2)
	return {
		plot = plot,
		anchor = part,
		gui = ownerDisplay,
		group = root,
		alpha = 0,
		head = imageLabel,
		name = name,
		rate = rate,
		conn = nil,
	}
end

local function place(state)
	local pivot = state.plot:GetPivot()
	local petRoamArea = state.plot:FindFirstChild("PetRoamArea")

	local position
	if petRoamArea then
		position = petRoamArea.Position
	else
		position = (pivot * CFrame.new(0, 0, (tonumber(state.plot:GetAttribute("ExtraDepth")) or 0) / 2)).Position
	end

	local vector3 = Vector3.new(position.X, pivot.Position.Y + 20, position.Z)
	if (state.anchor.Position - vector3).Magnitude > 0.05 then
		state.anchor.CFrame = CFrame.new(vector3)
	end
end

local function refresh(state)
	if state.conn then
		state.conn:Disconnect()
		state.conn = nil
	end
	local ownerUserId = tonumber(state.plot:GetAttribute("OwnerUserId")) or 0
	local ownerName = state.plot:GetAttribute("OwnerName")
	state.shownUid = ownerUserId
	state.shownName = ownerName
	if ownerUserId <= 0 then
		state.gui.Enabled = false
		return
	end
	local player = Players:GetPlayerByUserId(ownerUserId)
	local plotOwnerName = state.plot:GetAttribute("OwnerName")
	state.name.Text = if player then player.Name
		elseif type(plotOwnerName) == "string" and plotOwnerName ~= "" then plotOwnerName
		else ""
	state.head.Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(ownerUserId)
	local function setRate()
		local moneyPerSecond = player and tonumber(player:GetAttribute("MoneyPerSecond")) or 0
		state.rate.Text = "$" .. NumberFormat.Abbreviate(moneyPerSecond or 0) .. "/s"
	end
	setRate()
	if player then
		state.conn = player:GetAttributeChangedSignal("MoneyPerSecond"):Connect(setRate)
	end
	state.gui.Enabled = true
end

local function track(model)
	if not model:IsA("Model") or not model:WaitForChild("PetRoamArea", 30) then return end
	local state = build(model)
	table.insert(states, state)
	place(state)
	refresh(state)
	model:GetAttributeChangedSignal("OwnerUserId"):Connect(function() refresh(state) end)
	model:GetAttributeChangedSignal("OwnerName"):Connect(function() refresh(state) end)
	model:GetAttributeChangedSignal("ExtraDepth"):Connect(function() place(state) end)
end

local PetPlots = Workspace:WaitForChild("PetPlots")
for _, child in ipairs(PetPlots:GetChildren()) do
	task.spawn(track, child)
end
PetPlots.ChildAdded:Connect(function(child) task.spawn(track, child) end)

Players.PlayerAdded:Connect(function(player)
	for _, state in ipairs(states) do
		if state.plot:GetAttribute("OwnerUserId") == player.UserId then refresh(state) end
	end
end)
Players.PlayerRemoving:Connect(function(player)
	task.defer(function()
		for _, state in ipairs(states) do
			if state.plot:GetAttribute("OwnerUserId") == player.UserId then refresh(state) end
		end
	end)
end)

local function setAlpha(state, clamped: number)
	state.alpha = clamped
	for _, descendant in ipairs(state.group:GetDescendants()) do
		if descendant:IsA("TextLabel") then
			descendant.TextTransparency = clamped
		elseif descendant:IsA("ImageLabel") then
			descendant.ImageTransparency = clamped
		elseif descendant:IsA("UIStroke") then
			descendant.Transparency = clamped
		elseif descendant.Name == "Disc" and descendant:IsA("Frame") then
			descendant.BackgroundTransparency = clamped
		end
	end
end

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 0.2 then return end
	elapsed = 0
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	local position = currentCamera.CFrame.Position
	for _, state in ipairs(states) do
		local ownerUserId = tonumber(state.plot:GetAttribute("OwnerUserId")) or 0
		if ownerUserId ~= state.shownUid or state.plot:GetAttribute("OwnerName") ~= state.shownName then
			refresh(state)
		end
		if ownerUserId > 0 and Players:GetPlayerByUserId(ownerUserId) == nil then
			state.goneAt = state.goneAt or os.clock()
			if os.clock() - state.goneAt > 1 and state.gui.Enabled then
				state.gui.Enabled = false
			end
		elseif state.goneAt then
			state.goneAt = nil
			refresh(state)
		end
		place(state)
		if state.gui.Enabled then
			local distance = (state.anchor.Position - position).Magnitude
			local clamped = math.clamp((distance - 330) / 90, 0, 1)
			if math.abs(state.alpha - clamped) > 0.01 then setAlpha(state, clamped) end
		end
	end
end)