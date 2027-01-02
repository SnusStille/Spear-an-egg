local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local PlotConfig = require(Shared:WaitForChild("PlotConfig"))
local PlotSpot = require(Shared:WaitForChild("PlotSpot"))
local PlotRoam = require(Shared:WaitForChild("PlotRoam"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local MutationConfig = require(Shared:WaitForChild("MutationConfig"))

local DataService = require(script.Parent:WaitForChild("DataService"))

local PlotService = {}
PlotService.Assigned = {}
PlotService.OnTutorialEvent = nil
PlotService.OnQuestEvent = nil

local function getPetPlots()
	return Workspace:FindFirstChild("PetPlots")
end

function PlotService.GetPlot(player)
	return PlotService.Assigned[player]
end

local function resetPlot(plot, plotId)
	plot:SetAttribute("OwnerUserId", 0)
	plot:SetAttribute("OwnerName", "")
	plot:SetAttribute("PlotId", plotId)
	plot:SetAttribute("PlotLevel", 1)
	plot:SetAttribute("Capacity", PlotConfig.Tier(1).Slots)
	plot:SetAttribute("MaxCapacity", PlotConfig.Tier(1).Slots)
	plot:SetAttribute("Theme", PlotConfig.Tier(1).Theme)
	plot:SetAttribute("ExtraDepth", PlotConfig.Tier(1).ExtraDepth)
	local contents = plot:FindFirstChild("Contents")
	if contents then
		local ts = contents:FindFirstChild("TrainingStation")
		if ts then
			ts:SetAttribute("OwnerUserId", 0)
			ts:SetAttribute("PlotId", plotId)
			local model = ts:FindFirstChild("Visual") or ts:FindFirstChild("MachineModel")
			if model then model:Destroy() end
			ts:SetAttribute("Tier", "None")
		end
		local ms = contents:FindFirstChild("MachineUpgradeSign")
		if ms then
			ms:SetAttribute("OwnerUserId", 0)
			ms:SetAttribute("Level", 0)
			ms:SetAttribute("Cost", 25)
			ms:SetAttribute("Max", false)
		end
		local us = contents:FindFirstChild("UpgradeSign")
		if us then
			us:SetAttribute("OwnerUserId", 0)
			us:SetAttribute("Level", 1)
			us:SetAttribute("Slots", PlotConfig.Tier(1).Slots)
			us:SetAttribute("Max", false)
		end
		local placed = contents:FindFirstChild("PlacedPets")
		if not placed then
			placed = Instance.new("Folder")
			placed.Name = "PlacedPets"
			placed.Parent = contents
		else
			placed:ClearAllChildren()
		end
		placed:SetAttribute("GroundY", 8)
	end
end

function PlotService.ApplyPlotLevel(plot, level)
	local tier = PlotConfig.Tier(level)
	plot:SetAttribute("PlotLevel", tier.Level)
	plot:SetAttribute("Capacity", tier.Slots)
	plot:SetAttribute("MaxCapacity", tier.Slots)
	plot:SetAttribute("Theme", tier.Theme)
	plot:SetAttribute("ExtraDepth", tier.ExtraDepth)
end

local function createPlacedMarker(plot, uid, ownerUserId, pet, x, z, r, fresh)
	local contents = plot:FindFirstChild("Contents")
	if not contents then return end
	local placed = contents:FindFirstChild("PlacedPets")
	if not placed then
		placed = Instance.new("Folder")
		placed.Name = "PlacedPets"
		placed:SetAttribute("GroundY", 8)
		placed.Parent = contents
	end
	local existing = placed:FindFirstChild(uid)
	if existing then existing:Destroy() end
	local cfg = Instance.new("Configuration")
	cfg.Name = uid
	cfg:SetAttribute("OwnerUserId", ownerUserId)
	cfg:SetAttribute("PetId", pet.PetId)
	cfg:SetAttribute("Visual", pet.Visual or "Normal")
	cfg:SetAttribute("Starheart", pet.Starheart == true)
	cfg:SetAttribute("Sunbloom",pet.Sunbloom==true)
	cfg:SetAttribute("Income",pet.Income)
	cfg:SetAttribute("GrowthXP", pet.GrowthXP or 0)
	cfg:SetAttribute("Size", pet.Size or "Normal")
	cfg:SetAttribute("X", x)
	cfg:SetAttribute("Z", z)
	cfg:SetAttribute("R", r or 0)
	cfg:SetAttribute("PlacedAt", Workspace:GetServerTimeNow())
	cfg:SetAttribute("Fresh", fresh == true)
	cfg.Parent = placed
end

function PlotService.Assign(player)
	local petPlots = getPetPlots()
	if not petPlots then return nil end
	local chosen = nil
	for i = 1, PlotConfig.PlotCount do
		local p = petPlots:FindFirstChild("Plot" .. i)
		if p and p:IsA("Model") and (tonumber(p:GetAttribute("OwnerUserId")) or 0) == 0 then
			chosen = p
			break
		end
	end
	if not chosen then return nil end
	local data = DataService.Get(player)
	local plotId = tonumber(chosen:GetAttribute("PlotId")) or 1
	chosen:SetAttribute("OwnerUserId", player.UserId)
	chosen:SetAttribute("OwnerName", player.DisplayName or player.Name)
	PlotService.ApplyPlotLevel(chosen, data and data.PlotLevel or 1)
	local contents = chosen:FindFirstChild("Contents")
	if contents then
		local ts = contents:FindFirstChild("TrainingStation")
		if ts then
			ts:SetAttribute("OwnerUserId", player.UserId)
			ts:SetAttribute("PlotId", plotId)
		end
		local ms = contents:FindFirstChild("MachineUpgradeSign")
		if ms then
			ms:SetAttribute("OwnerUserId", player.UserId)
			ms:SetAttribute("Level", data and data.MachineLevel or 0)
		end
		local us = contents:FindFirstChild("UpgradeSign")
		if us then
			us:SetAttribute("OwnerUserId", player.UserId)
			us:SetAttribute("Level", data and data.PlotLevel or 1)
		end
		local placed = contents:FindFirstChild("PlacedPets")
		if not placed then
			placed = Instance.new("Folder")
			placed.Name = "PlacedPets"
			placed:SetAttribute("GroundY", 8)
			placed.Parent = contents
		else
			placed:ClearAllChildren()
		end
		if data then
			for uid, pos in pairs(data.PlacedPets) do
				local pet = data.Pets[uid]
				if pet then
					createPlacedMarker(chosen, uid, player.UserId, pet, pos.X or 0, pos.Z or 0, pos.R or 0, false)
				end
			end
		end
	end
	PlotService.Assigned[player] = chosen
	player:SetAttribute("PlotId", plotId)
	return chosen
end

function PlotService.Release(player)
	local plot = PlotService.Assigned[player]
	if plot then
		local plotId = tonumber(plot:GetAttribute("PlotId")) or 1
		resetPlot(plot, plotId)
		PlotService.Assigned[player] = nil
	end
end

function PlotService.ClearCarriedPet(player)
	local char = player.Character
	if char then
		local old = char:FindFirstChild("CarriedPet")
		if old then old:Destroy() end
		char:SetAttribute("CarriedPetId", nil)
		char:SetAttribute("CarriedPetUid", nil)
	end
	player:SetAttribute("CarriedPetUid", "")
	player:SetAttribute("CarryFreshCatch", false)
end

function PlotService.EquipCarriedPet(player, uid)
	local data = DataService.Get(player)
	local char = player.Character
	if not data or not char then return end
	local pet = data.Pets[uid]
	if not pet then
		PlotService.ClearCarriedPet(player)
		return
	end
	local old = char:FindFirstChild("CarriedPet")
	if old then old:Destroy() end

	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local petsFolder = assets and assets:FindFirstChild("Pets")
	local tpl = petsFolder and petsFolder:FindFirstChild(pet.PetId)
	if not tpl then return end

	local model = tpl:Clone()
	model.Name = "CarriedPet"
	model:SetAttribute("PetId", pet.PetId)
	model:SetAttribute("Visual", pet.Visual or "Normal")
	model:SetAttribute("Size", pet.Size or "Normal")
	model:SetAttribute("Uid", uid)
	model:SetAttribute("Sunbloom",pet.Sunbloom==true)

	local root = model:FindFirstChild("RootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	if not root then
		model:Destroy()
		return
	end
	model.PrimaryPart = root

	local sizeInfo = MutationConfig.GetSize(pet.Size)
	local rawScale = tonumber(sizeInfo and sizeInfo.Scale) or 1
	local growth = require(Shared.Farm).Scale(pet.GrowthXP)
	model:SetAttribute("GrowthXP",pet.GrowthXP or 0)
	local carryScale = math.clamp(rawScale * 0.5, 0.45, 1.35) * (1 + (growth-1)*0.55)
	pcall(function() model:ScaleTo(carryScale) end)

	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Anchored = false
			desc.CanCollide = false
			desc.CanQuery = false
			desc.CanTouch = false
			desc.Massless = true
			if desc ~= root then
				local hasJoint = false
				for _, ch in ipairs(desc:GetChildren()) do
					if ch:IsA("JointInstance") or ch:IsA("WeldConstraint") then
						hasJoint = true
						break
					end
				end
				if not hasJoint then
					local wc = Instance.new("WeldConstraint")
					wc.Part0 = root
					wc.Part1 = desc
					wc.Parent = desc
				end
			end
		end
	end

	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
	if not torso then
		model:Destroy()
		return
	end

	local weld = Instance.new("Weld")
	weld.Name = "CarryWeld"
	weld.Part0 = torso
	weld.Part1 = root
	weld.C0 = CFrame.new(0, 0.25, -2.2)
	weld.C1 = CFrame.new()
	weld.Parent = root

	char:SetAttribute("CarriedPetId", pet.PetId)
	char:SetAttribute("CarriedPetUid", uid)
	model.Parent = char
end

function PlotService.PlacePetAt(player, uid, worldX, worldZ, rot, batch)
	local data = DataService.Get(player)
	local plot = PlotService.Assigned[player]
	if not data or not plot then return false end
	-- SECURITY: neither replicated CFrames nor saved numbers may contain NaN/infinity.
	if type(uid) ~= "string" then return false end
	for _, v in pairs({ worldX, worldZ, rot }) do
		if type(v) ~= "number" or v ~= v or math.abs(v) > 1e7 then return false end
	end
	local pet = data.Pets[uid]
	if not pet then return false end
	local cap = PlotConfig.Tier(data.PlotLevel).Slots
	local count = 0
	for puid in pairs(data.PlacedPets) do
		if puid ~= uid and data.Pets[puid] then
			count += 1
		end
	end
	if count >= cap and not data.PlacedPets[uid] then
		return false, "full"
	end
	local lx, lz = 0, 0
	local area = PlotRoam.Area(plot)
	if area and type(worldX) == "number" and type(worldZ) == "number" then
		local localPos = area.cf:PointToObjectSpace(Vector3.new(worldX, area.groundY, worldZ))
		lx = math.clamp(localPos.X, -area.hx + 1.5, area.hx - 1.5)
		lz = math.clamp(localPos.Z, -area.hz + 1.5, area.hz - 1.5)
	else
		lx = (math.random() * 2 - 1) * 8
		lz = (math.random() * 2 - 1) * 8
	end
	local r = if type(rot) == "number" then rot else 0
	data.PlacedPets[uid] = { X = lx, Z = lz, R = r }
	pet.Fresh = false
	local inv = player:FindFirstChild("PetInventory")
	if inv then
		local sv = inv:FindFirstChild(uid)
		if sv then sv:SetAttribute("Fresh", false) end
	end
	createPlacedMarker(plot, uid, player.UserId, pet, lx, lz, r, true)
	if player:GetAttribute("CarriedPetUid") == uid then
		PlotService.ClearCarriedPet(player)
	end
	if not batch then DataService.SyncAttributes(player) end
	if data.TutorialStep == 2 or data.TutorialStep == 3 then
		data.TutorialStep = 4
		player:SetAttribute("TutorialStep", 4)
	end
	return true
end

function PlotService.PickupPet(player, uid, batch)
	local data = DataService.Get(player)
	local plot = PlotService.Assigned[player]
	if not data or not plot then return false end
	if not data.PlacedPets[uid] then return false end
	data.PlacedPets[uid] = nil
	local contents = plot:FindFirstChild("Contents")
	local placed = contents and contents:FindFirstChild("PlacedPets")
	if placed then
		local marker = placed:FindFirstChild(uid)
		if marker then marker:Destroy() end
	end
	if not batch then DataService.SyncAttributes(player) end
	return true
end

local function petSellValue(pet)
	local income = tonumber(pet.Income) or 0
	return math.max(10, math.floor(income * 25))
end

local function carry(player, data, uid)
	if type(uid) ~= "string" or not data.Pets[uid] or data.PlacedPets[uid] or not player.Character then return false end
	if player:GetAttribute("CarriedPetUid") == uid and player.Character:FindFirstChild("CarriedPet") then return true end
	if player.Character:FindFirstChild("Rift Pickaxe") then
		player.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
	end
	PlotService.EquipCarriedPet(player, uid)
	if not player.Character:FindFirstChild("CarriedPet") then
		PlotService.ClearCarriedPet(player)
		return false
	end
	player:SetAttribute("CarriedPetUid", uid)
	player:SetAttribute("CarryFreshCatch", data.Pets[uid].Fresh == true)
	if data.TutorialStep == 2 then
		data.TutorialStep = 3
		player:SetAttribute("TutorialStep", 3)
	end
	return true
end

-- SECURITY: rank only pets in this profile. Preserve current placements
-- on ties and never take a count or an income estimate from the client.
local function arrange(player, data, best)
	if not PlotService.Assigned[player] then return { ok = false, msg = "Your plot is still loading." } end
	local order, keep = {}, {}
	if best then
		for uid in pairs(data.Pets) do table.insert(order, uid) end
		table.sort(order, function(a, b)
			local left, right = data.Pets[a].Income or 0, data.Pets[b].Income or 0
			if left ~= right then return left > right end
			local x, y = data.PlacedPets[a] ~= nil, data.PlacedPets[b] ~= nil
			if x ~= y then return x end
			return a < b
		end)
		for i = 1, math.min(#order, PlotConfig.Tier(data.PlotLevel).Slots) do keep[order[i]] = true end
	end
	for uid in pairs(data.PlacedPets) do
		if not keep[uid] then PlotService.PickupPet(player, uid, true) end
	end
	local placed = 0
	for _, uid in ipairs(order) do
		if not keep[uid] then break end
		if not data.PlacedPets[uid] and PlotService.PlacePetAt(player, uid, nil, nil, 0, true) then placed += 1 end
	end
	DataService.SyncAttributes(player)
	local msg = if not best then "Animals returned to your backpack."
		elseif #order == 0 then "Hatch your first animal to fill your plot."
		elseif placed == 0 then "Your best animals are already on your plot."
		else ("Placed %d of your best animals."):format(placed)
	return { ok = true, placed = placed, msg = msg }
end

local function removeSold(player, ids)
	local carried = player:GetAttribute("CarriedPetUid")
	for _, uid in ipairs(ids) do
		if carried == uid then PlotService.ClearCarriedPet(player) end
		PlotService.PickupPet(player, uid, true)
	end
	DataService.RemovePets(player, ids)
end

function PlotService.RefreshGrowth(player, uid)
	local data, plot = DataService.Get(player), PlotService.GetPlot(player)
	local entry = data and data.PlacedPets[uid]
	if plot and entry then
		createPlacedMarker(plot, uid, player.UserId, data.Pets[uid], entry.X, entry.Z, entry.R, false)
	elseif player:GetAttribute("CarriedPetUid") == uid then
		PlotService.EquipCarriedPet(player, uid)
	end
end

-- Install on open grass beside the spear shop, clear of the board approach.
local FORGE_ENABLED = true
local forgeSocket
local function installForge()
	local storage = game:GetService("ServerStorage")
	local kit = storage and storage:FindFirstChild("Workshop")
	local source = kit and kit:FindFirstChild("FusionStation")
	if not source or not source.PrimaryPart or forgeSocket then
		return
	end
	local model = source:Clone()
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model:PivotTo(CFrame.new(55,8.03,22)*CFrame.Angles(0,math.pi+.34,0))
	local socket = Instance.new("Attachment")
	socket.Name = "ForgeSocket"
	socket.Position = Vector3.new(3.9, 3.1, -3)
	socket.Parent = model.PrimaryPart
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ObjectText, prompt.ActionText = "PrimalForge", "Fusion Station", "Fuse pets"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 11, false
	prompt.Parent = socket
	local sign = Instance.new("BillboardGui")
	sign.Name, sign.Size = "Fusion", UDim2.fromOffset(201, 47)
	sign.StudsOffsetWorldSpace = Vector3.new(-.7, 8.2, -2.95)
	sign.MaxDistance, sign.AlwaysOnTop = 90, true
	sign.Parent = model.PrimaryPart
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.fromScale(1, 1)
	title.Text, title.Font, title.TextSize = "FUSE PETS", Enum.Font.FredokaOne, 23
	title.TextColor3 = Color3.fromRGB(255, 209, 94)
	title.TextStrokeTransparency = 0
	title.Parent = sign
	model.Parent = Workspace
	forgeSocket = socket
end

local function forgeEligible(player, data, uid)
	local pet = data.Pets[uid]
	if
		not pet
		or data.PlacedPets[uid]
		or player:GetAttribute("CarriedPetUid") == uid
		or pet.Locked
		or (pet.GrowthXP or 0)>0
		or pet.Sunbloom
		or pet.Starheart
		or (pet.Bonus or 0) ~= 0
		or (pet.Size or "Normal") ~= "Normal"
		or (pet.Visual or "Normal") ~= "Normal"
	then
		return nil
	end
	local spec = PetConfig.Get(pet.PetId)
	if spec and spec.WorldId~="Rift" and not PetConfig.IsLimited(spec) and PetConfig.GetMoneyPerSecond(spec) > 0 then
		return pet.PetId
	end
	return nil
end

local function forgeRequest(player, data, action, id, ids)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if
		not forgeSocket
		or not forgeSocket:IsDescendantOf(Workspace)
		or not root
		or root.Anchored
		or not hum
		or hum.Health <= 0
		or (root.Position - forgeSocket.WorldPosition).Magnitude > 13
	then
		return { ok = false, msg = "Move closer to the machine." }
	end
	for _, state in { "RealmPreview", "RealmReturning", "GiantEggFight", "IsThrowing", "IsTraining", "InEncounter" } do
		if player:GetAttribute(state) then
			return { ok = false, msg = "Finish your current action first." }
		end
	end
	if not DataService.Allow(player, "forge", 2, 4) then
		return { ok = false, msg = "Please wait a moment." }
	end
	if action == "ForgeList" then
		local groups, choices, suggestion = {}, {}, nil
		for uid in pairs(data.Pets) do
			local key = forgeEligible(player, data, uid)
			if not key then
				continue
			end
			if not groups[key] then
				groups[key] = {}
			end
			table.insert(groups[key], uid)
		end
		for key, group in groups do
			if #group < 3 then
				if not suggestion or #group > suggestion.count or (#group == suggestion.count and key < suggestion.id) then
					suggestion = { id = key, count = #group }
				end
				continue
			end
			table.sort(group)
			local base = PetConfig.GetMoneyPerSecond(PetConfig.Get(key))
			-- Quote only the three specific inputs the player will confirm.
			local inputIncome = 0
			for i = 1, 3 do
				inputIncome += tonumber(data.Pets[group[i]].Income) or base
			end
			table.insert(
				choices,
				{
					id = key,
					ids = { group[1], group[2], group[3] },
					count = #group,
					inputIncome = inputIncome,
					income = MutationConfig.Apply(base, "Big", "Rainbow"),
				}
			)
		end
		table.sort(choices, function(a, b)
			if a.income == b.income then
				return a.id < b.id
			end
			return a.income < b.income
		end)
		return { ok = true, choices = choices, suggestion = if #choices == 0 then suggestion else nil }
	end

	-- SECURITY: an old confirmation may never substitute a different pet.
	-- Validate the exact three distinct UIDs against the current profile.
	if action ~= "Fuse" or type(id) ~= "string" or type(ids) ~= "table" or #ids ~= 3 then
		return { ok = false, msg = "Invalid recipe." }
	end
	local inputs, seen = {}, {}
	for i = 1, 3 do
		local uid = ids[i]
		if type(uid) ~= "string" or seen[uid] or forgeEligible(player, data, uid) ~= id then
			return { ok = false, msg = "Your inventory changed. Reopen the machine." }
		end
		inputs[i], seen[uid] = uid, true
	end
	-- Existing synchronous profile operations. A failed grant spends nothing.
	local made = DataService.AddPet(player, id, "Big", "Rainbow", { Locked = true })
	if not made then
		return { ok = false, msg = "Fusion unavailable. Your pets are safe." }
	end
	DataService.RemovePets(player, inputs)
	return { ok = true, id = id, income = made.Income }
end

function PlotService.Init()
	if FORGE_ENABLED then
		installForge()
		ReplicatedStorage:SetAttribute("PrimalForgeEnabled", forgeSocket~=nil)
	end
	Players.PlayerRemoving:Connect(function(player)
		PlotService.Release(player)
	end)

	local carryPet = Remotes:FindFirstChild("CarryPet")
	if carryPet and carryPet:IsA("RemoteEvent") then
		carryPet.OnServerEvent:Connect(function(player, uid)
			if not DataService.Allow(player, "carryPet", 6, 16) then return end
			local data = DataService.Get(player)
			if not data then return end
			if uid == nil or uid == "" then
				PlotService.ClearCarriedPet(player)
				return
			end
			carry(player, data, uid)
		end)
	end

	local placePet = Remotes:FindFirstChild("PlacePet")
	if placePet and placePet:IsA("RemoteEvent") then
		placePet.OnServerEvent:Connect(function(player, uid, wx, wz, rot)
			if not DataService.Allow(player, "placePet", 6, 16) then return end
			if type(uid) ~= "string" then return end
			PlotService.PlacePetAt(player, uid, wx, wz, rot)
		end)
	end

	local petPickup = Remotes:FindFirstChild("PetPickup")
	if petPickup and petPickup:IsA("RemoteEvent") then
		petPickup.OnServerEvent:Connect(function(player, uid)
			if not DataService.Allow(player, "petPickup", 6, 16) then return end
			if type(uid) ~= "string" then return end
			PlotService.PickupPet(player, uid)
		end)
	end

	local plotUpgrade = Remotes:FindFirstChild("PlotUpgrade")
	if plotUpgrade and plotUpgrade:IsA("RemoteEvent") then
		plotUpgrade.OnServerEvent:Connect(function(player, action)
			if not DataService.Allow(player, "plotUpgrade", 6, 16) then return end
			if action ~= "buy" then return end
			local data = DataService.Get(player)
			local plot = PlotService.Assigned[player]
			if not data or not plot then return end
			local nextLevel = data.PlotLevel + 1
			if nextLevel > PlotConfig.ReleasedMax() then
				plotUpgrade:FireClient(player, "fail", "max")
				return
			end
			local tier = PlotConfig.Tier(nextLevel)
			if not DataService.SpendMoney(player, tier.Cost) then
				plotUpgrade:FireClient(player, "fail", "money")
				return
			end
			data.PlotLevel = nextLevel
			PlotService.ApplyPlotLevel(plot, nextLevel)
			DataService.SyncAttributes(player)
			plotUpgrade:FireClient(player, "ok", nextLevel)
		end)
	end

	local petInv = Remotes:FindFirstChild("PetInventory")
	if petInv and petInv:IsA("RemoteFunction") then
		petInv.OnServerInvoke = function(player, action, a, b, c)
			if not DataService.Allow(player, "petInv", 12, 40) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
			local data = DataService.Get(player)
			if not data then return { ok = false, reason = "no_data" } end
			if type(a) == "string" and #a > 4096 then return { ok = false, reason = "invalid" } end
			if action == "ForgeList" or action == "Fuse" then
				if not FORGE_ENABLED then return {ok=false, msg="Altar closed."} end
				return forgeRequest(player, data, action, a, b)
			elseif action == "Base" then
				-- SECURITY: never accept a plot, position or destination from the client.
				for _, state in { "RealmPreview", "RealmReturning", "GiantEggFight", "IsThrowing", "IsTraining", "InEncounter" } do
					if player:GetAttribute(state) then return { ok = false, reason = "busy" } end
				end
				local plot = PlotService.GetPlot(player)
				local char = player.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if not plot or plot:GetAttribute("OwnerUserId") ~= player.UserId or not root or root.Anchored
					or not hum or hum.Health <= 0 or hum.SeatPart then return { ok = false, reason = "unavailable" } end
				local dest = PlotSpot.Return(plot)
				if not dest or not DataService.Allow(player, "base", 0.2, 1) then return { ok = false, reason = "wait" } end
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				char:PivotTo(dest)
				player:SetAttribute("InFarm", nil)
				return { ok = true }
			elseif action == "Lock" then
				local uid = a
				if type(uid) ~= "string" or not data.Pets[uid] then
					return { ok = false, reason = "missing" }
				end
				if type(b) ~= "boolean" then return { ok = false, msg = "Invalid lock state." } end
				local current = data.Pets[uid]
				local def = PetConfig.Get(current.PetId)
				if current.Locked and not b and c ~= true and def and def.Limited then
					return { ok = false, needConfirm = true }
				end
				data.Pets[uid].Locked = b
				local inv = player:FindFirstChild("PetInventory")
				local sv = inv and inv:FindFirstChild(uid)
				if sv then sv:SetAttribute("Locked", data.Pets[uid].Locked) end
				return { ok = true, locked = data.Pets[uid].Locked }
			elseif action == "SetHotbar" then
				-- Both forms are sanitized: only owned, de-duplicated uids
				-- may enter the hotbar (the string form was stored raw).
				local list, seen = {}, {}
				local function pushUid(uid)
					-- SECURITY: the reserved tool slot requires server-side ownership.
					local axe = uid == "@pickaxe" and data.VoidResearch.Pickaxe
     if type(uid) == "string" and (axe or data.Pets[uid]) and not seen[uid] and #list < 9 then
						seen[uid] = true
						table.insert(list, uid)
					end
				end
				if type(a) == "table" then
					for _, uid in ipairs(a) do
						pushUid(uid)
					end
				elseif type(a) == "string" then
					for uid in string.gmatch(a, "[^,]+") do
						pushUid(uid)
					end
				end
				data.Hotbar = table.concat(list, ",")
				player:SetAttribute("Hotbar", data.Hotbar)
				player:SetAttribute("HotbarCustom", data.Hotbar ~= "")
				return { ok = true }
			elseif action == "EquipBest" or action == "UnequipAll" then
				if not DataService.Allow(player, "arrange", 1, 3) then return { ok = false, msg = "Try again in a moment." } end
				return arrange(player, data, action == "EquipBest")
			elseif action == "Equip" then
				if not carry(player, data, a) then return { ok = false, msg = "Cannot carry this animal right now." } end
				return { ok = true }
			elseif action == "Place" then
				local ok, err = PlotService.PlacePetAt(player, a)
				return { ok = ok, reason = err, msg = if err == "full" then "Your plot is full." else nil }
			elseif action == "Pickup" or action == "PickUp" then
				local ok = PlotService.PickupPet(player, a)
				return { ok = ok }
			elseif action == "Sell" then
				local uid = a
				local pet = type(uid) == "string" and data.Pets[uid]
				if not pet then return { ok = false, reason = "missing" } end
				if pet.Locked then return { ok = false, reason = "locked" } end
				local val = petSellValue(pet)
				if b ~= true then return { ok = false, needConfirm = true, price = val } end
				removeSold(player, { uid })
				DataService.AddMoney(player, val)
				return { ok = true, total = val, price = val, count = 1 }
			elseif action == "SellMany" then
				local uids = if type(a) == "table" then a else {}
				local confirmed = b == true
				local protected = 0
				local sellable = {}
				local total = 0
				-- De-duplicate: a duplicated uid previously paid out twice.
				local seen = {}
				for _, uid in ipairs(uids) do
					if type(uid) == "string" and not seen[uid] then
						seen[uid] = true
						local pet = data.Pets[uid]
						if pet then
							if pet.Locked then
								protected += 1
							else
								table.insert(sellable, uid)
								total += petSellValue(pet)
							end
						end
					end
				end
				if not confirmed then
					local needConfirm = false
					for _, uid in ipairs(sellable) do
						local pet = data.Pets[uid]
						if MutationConfig.NeedsSellConfirm({ S = pet.Size, V = pet.Visual }) then
							needConfirm = true
							break
						end
					end
					if needConfirm then
						return { ok = false, needConfirm = true, count = #sellable, total = total, protected = protected }
					end
				end
				removeSold(player, sellable)
				if total > 0 then
					DataService.AddMoney(player, total)
				end
				return { ok = true, count = #sellable, total = total, protected = protected }
			elseif action == "SellAll" then
				local confirmed = a == true
				local sellable = {}
				local protected = 0
				local total = 0
				for uid, pet in pairs(data.Pets) do
					if not data.PlacedPets[uid] then
						if pet.Locked then
							protected += 1
						else
							table.insert(sellable, uid)
							total += petSellValue(pet)
						end
					end
				end
				if not confirmed and #sellable > 0 then
					return { ok = false, needConfirm = true, count = #sellable, total = total, protected = protected }
				end
				removeSold(player, sellable)
				if total > 0 then
					DataService.AddMoney(player, total)
				end
				return { ok = true, count = #sellable, total = total, protected = protected }
			end
			return { ok = false, reason = "unknown" }
		end
	end
end

return PlotService
