local fs, roblox, luau = require("@lune/fs"), require("@lune/roblox"), require("@lune/luau")
local path = require("@lune/process").args[1] or "releases/TEST-24/Spear-an-Egg-Stilledev-TEST-24.rbxl"
local place = roblox.deserializePlace(fs.readFile(path))
local rs = place:GetService("ReplicatedStorage")
local expected = require("@lune/serde").decode("json", fs.readFile("releases/TEST-10-SHOP/Stilledev-IDs-10.json"))
local santa = require("@lune/serde").decode("json", fs.readFile("releases/TEST-24/Santa-IDs.json"))
for key, id in santa do expected[key] = id end
assert(rs:GetAttribute("StilleCheckout") == true)
assert((rs:GetAttribute("StilleCommunityId") or 0) == 0)
local pad = place:GetService("Workspace").Map.Lobby.CommunityVault.ChestPad
assert(pad:IsA("BasePart"))
print("PASS FREE pad, independent of community membership")
assert(rs.Shared.ShopBindings.Source == fs.readFile("src/shared/ShopBindings.luau"))
local owner = luau.load(
	rs.Shared.OwnerConfig.Source,
	{ environment = { game = {
		GetService = function()
			return {}
		end,
	} } }
)()
local function execute(isStudio, universe, creator)
	local game =
		{ GameId = universe, CreatorType = roblox.Enum.CreatorType.User, CreatorId = creator or owner.GetOwnerUserId() }
	function game:GetService(key)
		if key == "RunService" then
			return {
				IsStudio = function()
					return isStudio
				end,
			}
		end
		assert(key == "ReplicatedStorage")
		return rs
	end
	local env = {
		Enum = roblox.Enum,
		game = game,
		script = { Parent = {
			WaitForChild = function()
				return "OwnerConfig"
			end,
		} },
		require = function(s)
			assert(s == "OwnerConfig")
			return owner
		end,
	}
	return luau.load(rs.Shared.ShopBindings.Source, { environment = env })()
end
local v = execute(false, 10796398333)
local wrong = execute(false, 1)
local studio = execute(true, 10796398333)
assert(not execute(false, 10796398333, 1).PassCheckout)
assert(v.PassCheckout and not studio.PassCheckout and not wrong.PassCheckout)
-- AutoTrain was formerly a developer product. The permanent pass has
-- the same key, but only the pass is allowed to have a nonzero ID.
local isPass = { x2Cash = true, x2Power = true, AutoSkip = true, AutoTrain = true }
local count = 0
for key, id in expected do
	local catalog = if isPass[key] then v.Passes else v.Products
	assert(catalog[key] == id, key)
	count += 1
end
assert(count == 20)
for key, id in v.Passes do
	assert(id == (if isPass[key] then expected[key] else 0), key)
	assert(wrong.Passes[key] == 0, key)
end
for key, id in v.Products do
	assert(id == (if isPass[key] then 0 else expected[key] or 0), key)
	assert(wrong.Products[key] == 0, key)
end
assert(v.Products.AutoTrain == 0)
local controllers = place:GetService("StarterPlayer").StarterPlayerScripts.Controllers
for _, name in { "LevelBarHUD", "RobuxShopController", "PurchaseController", "SettingsController" } do
	local filename = if name == "PurchaseController" then name .. "/init" else name
	assert(controllers[name].Source == fs.readFile("src/client/Controllers/" .. filename .. ".client.luau"), name)
	assert(not controllers[name].Disabled, name)
end
assert(rs.Shared.OwnerConfig.Source == fs.readFile("src/shared/OwnerConfig.luau"))
assert(rs.Shared.ProductCatalog.Source == fs.readFile("src/shared/ProductCatalog.luau"))
assert(
	place:GetService("ServerScriptService").Modules.ShopService.Source
		== fs.readFile("src/server/Modules/ShopService.luau")
)
assert(
	place:GetService("ServerScriptService").Modules.DataService.Source
		== fs.readFile("src/server/Modules/DataService.luau")
)
print("PASS", count, "links from full place, Studio checkout off, foreign universe checkout off")
for _, name in {"LivePrice", "CodeReward", "CreatureViewer", "RobuxShopConfig"} do
	assert(rs.Shared[name].Source == fs.readFile("src/shared/" .. name .. ".luau"), name)
end
for _, name in {"Purchase", "RedeemCode", "IndexClaim", "SpearShop"} do
	assert(rs.Remotes[name]:IsA("RemoteFunction"), name)
end
assert(rs.Remotes.PurchaseResult:IsA("RemoteEvent"))
for i = 3, 6 do
	local pet = rs.Assets.Pets:FindFirstChild("Rift_" .. i)
	assert(pet and pet.Archivable and pet:FindFirstChildWhichIsA("MeshPart"))
end
print("PASS shop sources, purchase, codes, index and spear remotes, four Rift models")

for _, id in { "Frostpeak_1", "Frostpeak_2", "Frostpeak_3", "Frostpeak_4", "Frostpeak_5", "Abyss_6" } do
	local pet = rs.Assets.Pets:FindFirstChild(id)
	assert(pet and pet.Archivable and pet:IsA("Model") and pet:FindFirstChildWhichIsA("BasePart", true), id)
	for _, child in pet:GetDescendants() do assert(not child:IsA("LuaSourceContainer"), id) end
end
print("PASS six legacy Santa rewards")

local winter = place:GetService("ServerStorage").WinterRelics
assert(#winter:GetChildren() == 8 and winter:GetAttribute("EggImage"))
local allowed = { MeshPart=true, Part=true, Motor6D=true, Bone=true, SurfaceAppearance=true }
for _, model in winter:GetChildren() do
	assert(model:IsA("Model") and model.PrimaryPart and model.PrimaryPart:IsDescendantOf(model))
	assert(model:GetAttribute("Portrait") and model:FindFirstChildWhichIsA("MeshPart", true))
	for _, o in model:GetDescendants() do
		assert(allowed[o.ClassName], o.ClassName)
		if o:IsA("Motor6D") then assert(o.Part0:IsDescendantOf(model) and o.Part1:IsDescendantOf(model)) end
	end
end
print("PASS eight winter rigs, local joints, no imported scripts")

local sp = place:GetService("StarterPlayer").StarterPlayerScripts
assert(sp.Controllers.GiantEggClient.Reward.Source == fs.readFile("src/client/Controllers/GiantEggClient/Reward.luau"))
assert(rs.Shared.ViewportModelCache.Source == fs.readFile("src/shared/ViewportModelCache.luau"))
for _, name in { "EggWhoosh", "Strike_Dash1", "CineRumble", "CineClaim" } do
	local sound = rs.Assets.Sounds:FindFirstChild(name)
	assert(sound and sound:IsA("Sound") and sound.SoundId ~= "", name)
end
local sky = place:GetService("ServerStorage").SkyRelics
assert(sky:GetAttribute("VoidEggArt") and sky.Nightwing.PrimaryPart)
for _, member in sky:GetDescendants() do
	assert(member:IsA("Model") or allowed[member.ClassName], member.ClassName)
end
for _, id in { 30, 31, 33, 34, 16, 17 } do
	assert(sky.Nightwing:FindFirstChild("joint" .. id, true):IsA("Bone"))
end
print("PASS Nightwing, wing and tail bones, egg illustration, four portal cues, no third-party scripts")
local count = 0
local function visible(model)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 and part.Size.Magnitude > 0
			and (not part:IsA("MeshPart") or part.MeshId ~= "") then return true end
	end
	return false
end
for _, folder in { rs.Assets.Pets, winter } do
	for _, model in folder:GetChildren() do
		if model:IsA("Model") then
			assert(model.Archivable and visible(model), model.Name)
			count += 1
		end
	end
end
assert(count >= 111)
print("PASS", count, "pet templates have visible geometry")

local relics = place:GetService("ServerStorage").ForgeRelics
local server = place:GetService("ServerScriptService")
for _, id in { "Crystal", "PrimalAltar", "VoidPavilion" } do
	local model = relics:FindFirstChild(id)
	assert(model and model.PrimaryPart and model.PrimaryPart.Parent == model and visible(model),id)
	local pieces = 0
	for _, obj in model:GetDescendants() do
		assert(not obj:IsA("LuaSourceContainer") and not obj:IsA("LayerCollector"))
		if obj:IsA("BasePart") then
			if obj.Transparency < 1 then pieces += 1 end
			assert(obj.Anchored and not obj.CanCollide and not obj.CanTouch and not obj.CanQuery)
		end
		if id == "Crystal" then assert(obj:IsA("Part") or obj:IsA("WedgePart")) end
	end
	assert(pieces > 100)
	print("PASS",id,pieces,"visible parts")
end
assert(not relics.Crystal:GetAttribute("Portrait"))
assert(server.ServerMain.Source:find('relics:FindFirstChild("Crystal")',1,true))
assert(server.Modules.PlotService.Source == fs.readFile("src/server/Modules/PlotService.luau"))
assert(server.Modules.VoidRealmService.Source == fs.readFile("src/server/Modules/VoidRealmService.luau"))
for _,id in { "AnimalsInventoryController","PetIndexController","VoidRealmController","RobuxShopController" } do
	local source = sp.Controllers[id].Source
	assert(source == fs.readFile("src/client/Controllers/"..id..".client.luau"))
	assert(source:find("CreatureViewer",1,true) and not source:find("fledgling",1,true))
end
print("PASS shop, index, forge and inventory scripts from full place")
