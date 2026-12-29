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
	cfg:SetAttribute("Size", pet.Size or "Normal")
	cfg:SetAttribute("X", x)
	cfg:SetAttribute("Z", z)
	cfg:SetAttribute("R", r or 0)
	cfg:SetAttribute("PlacedAt", os.clock())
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

	local root = model:FindFirstChild("RootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	if not root then
		model:Destroy()
		return
	end
	model.PrimaryPart = root

	local sizeInfo = MutationConfig.GetSize(pet.Size)
	local rawScale = tonumber(sizeInfo and sizeInfo.Scale) or 1
	local carryScale = math.clamp(rawScale * 0.5, 0.45, 1.35)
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

function PlotService.PlacePetAt(player, uid, worldX, worldZ, rot)
	local data = DataService.Get(player)
	local plot = PlotService.Assigned[player]
	if not data or not plot then return false end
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
	DataService.SyncAttributes(player)
	if data.TutorialStep == 2 or data.TutorialStep == 3 then
		data.TutorialStep = 4
		player:SetAttribute("TutorialStep", 4)
	end
	return true
end

function PlotService.PickupPet(player, uid)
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
	DataService.SyncAttributes(player)
	return true
end

local function petSellValue(pet)
	local income = tonumber(pet.Income) or 0
	return math.max(10, math.floor(income * 25))
end

function PlotService.Init()
	Players.PlayerRemoving:Connect(function(player)
		PlotService.Release(player)
	end)

	local carryPet = Remotes:FindFirstChild("CarryPet")
	if carryPet and carryPet:IsA("RemoteEvent") then
		carryPet.OnServerEvent:Connect(function(player, uid)
			local data = DataService.Get(player)
			if not data then return end
			if uid == nil or uid == "" then
				PlotService.ClearCarriedPet(player)
				return
			end
			if type(uid) ~= "string" or not data.Pets[uid] then return end
			player:SetAttribute("CarriedPetUid", uid)
			local fresh = data.Pets[uid].Fresh == true
			player:SetAttribute("CarryFreshCatch", fresh)
			PlotService.EquipCarriedPet(player, uid)
			if data.TutorialStep == 2 then
				data.TutorialStep = 3
				player:SetAttribute("TutorialStep", 3)
			end
		end)
	end

	local placePet = Remotes:FindFirstChild("PlacePet")
	if placePet and placePet:IsA("RemoteEvent") then
		placePet.OnServerEvent:Connect(function(player, uid, wx, wz, rot)
			if type(uid) ~= "string" then return end
			PlotService.PlacePetAt(player, uid, wx, wz, rot)
		end)
	end

	local petPickup = Remotes:FindFirstChild("PetPickup")
	if petPickup and petPickup:IsA("RemoteEvent") then
		petPickup.OnServerEvent:Connect(function(player, uid)
			if type(uid) ~= "string" then return end
			PlotService.PickupPet(player, uid)
		end)
	end

	local plotUpgrade = Remotes:FindFirstChild("PlotUpgrade")
	if plotUpgrade and plotUpgrade:IsA("RemoteEvent") then
		plotUpgrade.OnServerEvent:Connect(function(player, action)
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
			local data = DataService.Get(player)
			if not data then return { ok = false, reason = "no_data" } end
			if action == "Lock" then
				local uid = a
				if type(uid) ~= "string" or not data.Pets[uid] then
					return { ok = false, reason = "missing" }
				end
				data.Pets[uid].Locked = b == true
				local inv = player:FindFirstChild("PetInventory")
				local sv = inv and inv:FindFirstChild(uid)
				if sv then sv:SetAttribute("Locked", data.Pets[uid].Locked) end
				return { ok = true, locked = data.Pets[uid].Locked }
			elseif action == "SetHotbar" then
				-- Both forms are sanitized: only owned, de-duplicated uids
				-- may enter the hotbar (the string form was stored raw).
				local list, seen = {}, {}
				local function pushUid(uid)
					if type(uid) == "string" and data.Pets[uid] and not seen[uid] then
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
				return { ok = true }
			elseif action == "Place" then
				local ok, err = PlotService.PlacePetAt(player, a)
				return { ok = ok, reason = err }
			elseif action == "Pickup" then
				local ok = PlotService.PickupPet(player, a)
				return { ok = ok }
			elseif action == "Sell" then
				local uid = a
				local pet = type(uid) == "string" and data.Pets[uid]
				if not pet then return { ok = false, reason = "missing" } end
				if pet.Locked then return { ok = false, reason = "locked" } end
				local val = petSellValue(pet)
				PlotService.PickupPet(player, uid)
				DataService.RemovePet(player, uid)
				DataService.AddMoney(player, val)
				return { ok = true, total = val, count = 1 }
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
				for _, uid in ipairs(sellable) do
					PlotService.PickupPet(player, uid)
					DataService.RemovePet(player, uid)
				end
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
				for _, uid in ipairs(sellable) do
					DataService.RemovePet(player, uid)
				end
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
