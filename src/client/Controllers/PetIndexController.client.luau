local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local IndexConfig = require(Shared:WaitForChild("IndexConfig"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))

local IndexClaim = Remotes:WaitForChild("IndexClaim")

local gui = Instance.new("ScreenGui")
gui.Name = "PetIndexGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Enabled = false
gui.DisplayOrder = 30
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = PlayerGui

local backdrop = Instance.new("TextButton")
backdrop.Text = ""
backdrop.AutoButtonColor = false
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.BackgroundColor3 = Color3.new(0, 0, 0)
backdrop.BackgroundTransparency = 0.5
backdrop.Parent = gui

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(780, 500)
panel.BackgroundColor3 = Color3.fromRGB(32, 30, 48)
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 18)
corner.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Thickness = 4
stroke.Color = Color3.fromRGB(16, 14, 24)
stroke.Parent = panel

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(24, 14)
title.Size = UDim2.new(1, -120, 0, 40)
title.Font = Enum.Font.FredokaOne
title.Text = "ANIMAL INDEX"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextScaled = true
title.Parent = panel

local closeBtn = Instance.new("TextButton")
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -16, 0, 14)
closeBtn.Size = UDim2.fromOffset(42, 42)
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 62, 72)
closeBtn.Font = Enum.Font.FredokaOne
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.TextScaled = true
closeBtn.Parent = panel
local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0, 10)
cc.Parent = closeBtn

local scroll = Instance.new("ScrollingFrame")
scroll.Position = UDim2.fromOffset(20, 68)
scroll.Size = UDim2.new(1, -40, 1, -88)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 8
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new()
scroll.Parent = panel

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 12)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

local function getClaimSet(attrName)
	local set = {}
	local raw = LocalPlayer:GetAttribute(attrName)
	if type(raw) == "string" then
		for part in raw:gmatch("[^,]+") do
			set[part] = true
		end
	end
	return set
end

local function rebuild()
	for _, child in ipairs(scroll:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local disc = LocalPlayer:FindFirstChild("DiscoveredPets")
	local claimedWorlds = getClaimSet("IndexClaims")
	local claimedPets = getClaimSet("IndexPetClaims")

	for order, zone in ipairs(ZoneConfig.Zones) do
		if not PetConfig.WorldHasRealPets(zone.Id) then continue end
		local pets = PetConfig.GetWorldPets(zone.Id)
		local foundCount = 0
		for _, pet in ipairs(pets) do
			if disc and disc:FindFirstChild(pet.Id) then
				foundCount += 1
			end
		end

		local card = Instance.new("Frame")
		card.LayoutOrder = order
		card.Size = UDim2.new(1, -12, 0, 120)
		card.BackgroundColor3 = Color3.fromRGB(44, 42, 66)
		card.Parent = scroll
		local cr = Instance.new("UICorner")
		cr.CornerRadius = UDim.new(0, 12)
		cr.Parent = card

		local header = Instance.new("TextLabel")
		header.BackgroundTransparency = 1
		header.Position = UDim2.fromOffset(14, 8)
		header.Size = UDim2.new(0.6, 0, 0, 26)
		header.Font = Enum.Font.FredokaOne
		header.Text = string.format("%s (%d/%d)", zone.DisplayName, foundCount, #pets)
		header.TextColor3 = zone.Accent or Color3.new(1, 1, 1)
		header.TextXAlignment = Enum.TextXAlignment.Left
		header.TextScaled = true
		header.Parent = card

		local worldBtn = Instance.new("TextButton")
		worldBtn.AnchorPoint = Vector2.new(1, 0)
		worldBtn.Position = UDim2.new(1, -12, 0, 8)
		worldBtn.Size = UDim2.fromOffset(160, 28)
		worldBtn.Font = Enum.Font.FredokaOne
		worldBtn.TextScaled = true
		worldBtn.Parent = card
		local wbc = Instance.new("UICorner")
		wbc.CornerRadius = UDim.new(0, 8)
		wbc.Parent = worldBtn

		if claimedWorlds[zone.Id] then
			worldBtn.Text = "CLAIMED"
			worldBtn.BackgroundColor3 = Color3.fromRGB(70, 90, 80)
			worldBtn.TextColor3 = Color3.fromRGB(200, 220, 205)
		elseif foundCount >= #pets and #pets > 0 then
			worldBtn.Text = "CLAIM $" .. NumberFormat.Abbreviate(IndexConfig.CashFor(zone.Id))
			worldBtn.BackgroundColor3 = Color3.fromRGB(72, 198, 86)
			worldBtn.TextColor3 = Color3.new(1, 1, 1)
			worldBtn.Activated:Connect(function()
				local ok, res = pcall(function() return IndexClaim:InvokeServer("World", zone.Id) end)
				if ok and type(res) == "table" and res.ok then
					pcall(UIFeedback.Play, "Purchase")
					rebuild()
				end
			end)
		else
			worldBtn.Text = "LOCKED"
			worldBtn.BackgroundColor3 = Color3.fromRGB(64, 62, 82)
			worldBtn.TextColor3 = Color3.fromRGB(160, 160, 180)
		end

		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1
		row.Position = UDim2.fromOffset(12, 42)
		row.Size = UDim2.new(1, -24, 0, 68)
		row.Parent = card

		local rl = Instance.new("UIListLayout")
		rl.FillDirection = Enum.FillDirection.Horizontal
		rl.Padding = UDim.new(0, 8)
		rl.Parent = row

		for _, pet in ipairs(pets) do
			local discovered = disc and disc:FindFirstChild(pet.Id) ~= nil
			local pBtn = Instance.new("TextButton")
			pBtn.Size = UDim2.new(1 / math.max(1, #pets), -8, 1, 0)
			pBtn.BackgroundColor3 = if discovered then Color3.fromRGB(62, 58, 92) else Color3.fromRGB(28, 26, 40)
			pBtn.Font = Enum.Font.FredokaOne
			pBtn.TextColor3 = if discovered then Color3.new(1, 1, 1) else Color3.fromRGB(110, 110, 130)
			pBtn.TextScaled = true
			pBtn.TextWrapped = true
			if discovered and not claimedPets[pet.Id] then
				pBtn.Text = pet.Name .. "\nCLAIM"
				pBtn.BackgroundColor3 = Color3.fromRGB(56, 152, 88)
				pBtn.Activated:Connect(function()
					local ok, res = pcall(function() return IndexClaim:InvokeServer("Pet", pet.Id) end)
					if ok and type(res) == "table" and res.ok then
						pcall(UIFeedback.Play, "Purchase")
						rebuild()
					end
				end)
			elseif discovered then
				pBtn.Text = pet.Name
			else
				pBtn.Text = "???"
			end
			pBtn.Parent = row
			local pbc = Instance.new("UICorner")
			pbc.CornerRadius = UDim.new(0, 8)
			pbc.Parent = pBtn
		end
	end
end

local function close()
	gui.Enabled = false
	pcall(MenuMotion.Closed, "PetIndex")
	pcall(UIFeedback.Close)
end

local function open()
	rebuild()
	gui.Enabled = true
	pcall(MenuMotion.Opened, "PetIndex")
	pcall(UIFeedback.Open)
end

closeBtn.Activated:Connect(close)
backdrop.Activated:Connect(close)

local api = script:FindFirstChild("PetIndexApi")
if not api then
	api = Instance.new("BindableFunction")
	api.Name = "PetIndexApi"
	api.Parent = script
end

function api.OnInvoke(action)
	if action == "Open" then
		open()
	elseif action == "Close" then
		close()
	else
		if gui.Enabled then close() else open() end
	end
	return gui.Enabled
end

pcall(function()
	MenuMotion.Register("PetIndex", { gui = gui, close = close, dismissible = true, cascade = false })
end)
