local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PlotSpot = require(Shared:WaitForChild("PlotSpot"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))

local Modules = ServerScriptService:WaitForChild("Modules")
local OwnerAuth = require(Modules:WaitForChild("OwnerAuth"))
local RescuePets = require(Modules:WaitForChild("RescuePets"))
local AchievementService = require(Modules:WaitForChild("AchievementService"))
local DataService = require(Modules:WaitForChild("DataService"))
local PlotService = require(Modules:WaitForChild("PlotService"))
local TrainingService = require(Modules:WaitForChild("TrainingService"))
local ThrowService = require(Modules:WaitForChild("ThrowService"))
local ShopService = require(Modules:WaitForChild("ShopService"))
local ProgressionService = require(Modules:WaitForChild("ProgressionService"))
local EventsAndWorldService = require(Modules:WaitForChild("EventsAndWorldService"))
local SpawnAvatars = require(Modules:WaitForChild("SpawnAvatars"))
local AdminService = require(Modules:WaitForChild("AdminService"))

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
if RunService:IsStudio() then
	local ssAnims = ServerStorage:FindFirstChild("Animations")
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local rsAnims = assets and assets:FindFirstChild("Animations")
	if ssAnims and rsAnims then
		for _, clip in ipairs(ssAnims:GetChildren()) do
			if (clip:IsA("KeyframeSequence") or clip:IsA("CurveAnimation")) and clip.Name:sub(1, 13) == "AnimationIds_" then
				local shortName = clip.Name:gsub("^AnimationIds_", "")
				if not rsAnims:FindFirstChild(shortName) then
					local clone = clip:Clone()
					clone.Name = shortName
					clone.Parent = rsAnims
				end
			end
		end
	end
end

-- Bake display dimensions into a scale-1 template. Inventory and plots
-- call ScaleTo independently of the original artist's scale.
local function mountWinterPets()
	local kit = ServerStorage:FindFirstChild("WinterRelics")
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local pets = assets and assets:FindFirstChild("Pets")
	if not kit or not pets then return end
	local function mount(id, length)
		local source = kit:FindFirstChild(id)
		-- Native facets keep the Divine visible even when the original
		-- external mesh and its shop portrait are both unavailable.
		if id == "SantaCrystalDragon" then
			local relics = ServerStorage:FindFirstChild("ForgeRelics")
			source = (relics and relics:FindFirstChild("Crystal")) or source
		end
		if not source or not source.PrimaryPart then return false end
		local copy = source:Clone()
		local _, size = copy:GetBoundingBox()
		copy:ScaleTo(copy:GetScale() * length / math.max(size.X, size.Y, size.Z))
		copy:PivotTo(CFrame.identity)
		local model = Instance.new("Model")
		model.Name = id
		local root = copy.PrimaryPart
		for _, child in copy:GetChildren() do child.Parent = model end
		model.PrimaryPart = root
		model:SetAttribute("Portrait", source:GetAttribute("Portrait"))
		model:SetAttribute("WinterRelic", true)
		model.Parent = pets
		copy:Destroy()
		return true
	end
	local lengths = { 15, 17, 19, 23, 28, 38 }
	local ready = true
	for i, pet in PetConfig.WinterPets do
		if not mount(pet.Id, lengths[i]) then ready = false end
	end
	ReplicatedStorage:SetAttribute("WinterEggArt", kit:GetAttribute("EggImage"))
	ReplicatedStorage:SetAttribute("WinterReady", ready)
	-- The Void service retains its existing fallback if either rig is absent.
	mount("GlacierWing", 42)
	mount("EclipseFox", 46)
end
-- Data-only imported models. Resolve the fruit before FarmService publishes it.
local workshop=ServerStorage:FindFirstChild("Workshop")
if workshop then
 local orchard=ServerStorage:FindFirstChild("Orchard")
 local fruit=orchard and orchard:FindFirstChild("FruitModels")
 local papaya=workshop:FindFirstChild("Gravity Papaya")
 if fruit and papaya and papaya.PrimaryPart then
  local previous=fruit:FindFirstChild(papaya.Name)
  if previous then previous:Destroy() end
  papaya.Parent=fruit
 end
 local bloom=workshop:FindFirstChild("Sunbloom")
 if bloom then bloom.Parent=ReplicatedStorage end
 local shells=workshop:FindFirstChild("Shells")
 if shells then
  shells.Parent=ReplicatedStorage
  local relics=ServerStorage:FindFirstChild("VoidRelics")
  if relics and shells:FindFirstChild("Demon") then
   local replacement=shells.Demon:Clone()
   replacement.Name="VoidEgg"
   local old=relics:FindFirstChild("VoidEgg")
   if old then old:Destroy() end
   replacement.Parent=relics
  end
 end
end
local sky = ServerStorage:FindFirstChild("SkyRelics")
if sky then
	ReplicatedStorage:SetAttribute("VoidEggArt", sky:GetAttribute("VoidEggArt"))
	sky.Parent = ReplicatedStorage
end
local mounted, winterError = pcall(mountWinterPets)
if not mounted then warn("[WinterRelics]", winterError) end

-- Create the two rescue models before inventory and plot replication.
RescuePets.Init(ReplicatedStorage, PetConfig.Rescues)
DataService.Init(AchievementService)
PlotService.Init()
TrainingService.Init()
ThrowService.Init()
ShopService.Init()
ProgressionService.Init()
EventsAndWorldService.Init()
local VoidRealmService = require(Modules:WaitForChild("VoidRealmService"))
VoidRealmService.Init(EventsAndWorldService)
SpawnAvatars.Init()
require(Modules:WaitForChild("FeedbackService")).Init()
AdminService.Init(require(Modules:WaitForChild("AdminRewards")))
local farmOK, FarmService = pcall(function()
	local service = require(Modules:WaitForChild("FarmService", 5))
	service.Init()
	return service
end)
if not farmOK then warn("[Farm]", FarmService) end

local function setupPlayer(player)
	-- Never infer an OWNER badge from Studio edit rights or a client-selected title.
	if OwnerAuth.IsOwner(player) then
		player:SetAttribute("StilleRole", "Owner")
	elseif OwnerAuth.ADMIN_USER_IDS[player.UserId] then
		player:SetAttribute("StilleRole", "Admin")
	end
	local data = DataService.Load(player)
	local meta = DataService.Meta[player]
	if not data or not meta or not meta.loadedOK or meta.poisoned or player.Parent ~= Players then return end
	if farmOK then FarmService.Join(player, data) end
	-- A TEST 16 veteran may already have the required wins.
	VoidRealmService.DragonReward(player, data.VoidResearch)
	player:SetAttribute("Starhearts", data.VoidResearch.Starhearts or 0)
	player:SetAttribute("RiftPickaxe", data.VoidResearch.Pickaxe == true)
	AdminService.OnLoaded(player)
	local plot = PlotService.Assign(player)
	if plot then TrainingService.ApplyMachineModel(plot, data.MachineLevel) end
	task.defer(function()
		ProgressionService.PushInitial(player)
		EventsAndWorldService.UpdateLeaderboards()
	end)
	local function onChar(char)
		player:SetAttribute("InFarm", nil)
		task.defer(function()
			if player.Character ~= char or not DataService.Get(player) then return end
			local currentPlot = PlotService.GetPlot(player)
			if currentPlot then
				local cf = PlotSpot.Spawn(currentPlot)
				if cf then
					char:PivotTo(cf)
				end
			end
			ThrowService.EquipSpear(player)
			VoidRealmService.RestoreTool(player, data.VoidResearch)
		end)
	end
	player:GetAttributeChangedSignal("EquippedSpearId"):Connect(function()
		ThrowService.EquipSpear(player, player:GetAttribute("EquippedSpearId"))
	end)
	player.CharacterRemoving:Connect(function()
		if EventsAndWorldService.ClearCrossing then EventsAndWorldService.ClearCrossing(player) end
		if not DataService.Get(player) then return end
		ThrowService.Settle(player)
		PlotService.ClearCarriedPet(player)
		local egg = EventsAndWorldService.EggState
		egg.players[player] = nil
		player:SetAttribute("GiantEggFight", nil)
	end)
	player.CharacterAdded:Connect(onChar)
	if player.Character then
		onChar(player.Character)
	end
end

Players.PlayerAdded:Connect(setupPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayer, player)
end
