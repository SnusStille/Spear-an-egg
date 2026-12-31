local r, fs = require("@lune/roblox"), require("@lune/fs")
local game = r.deserializePlace(fs.readFile(assert(require("@lune/process").args[1], "Pass a full place export")))
local rs, w = game:GetService("ReplicatedStorage"), game:GetService("Workspace")
local sp = game:GetService("StarterPlayer").StarterPlayerScripts
for _, v in
	{
		sp.Controllers.MainHUD,
		sp.Controllers.LiveEventAdminPanel,
		sp.Controllers.RealmGateClient,
		sp.Controllers.RealmGateRepel,
		sp.DimensionCrossingClient,
		sp.Controllers.TutorialController,
		sp.Controllers.RobuxShopController,
		game:GetService("ServerScriptService").ServerMain,
	}
do
	print(v.Name, v.Disabled)
	assert(not v.Disabled)
end
local server = game:GetService("ServerScriptService")
for _, module in { "AdminService", "EventsAndWorldService", "OwnerAuth" } do
	assert(server.Modules[module].Source == fs.readFile("src/server/Modules/" .. module .. ".luau"), module)
end
for _, module in { "RealmGate", "HudAssets" } do
	assert(rs.Shared[module].Source == fs.readFile("src/shared/" .. module .. ".luau"), module)
end
for _, controller in { "MainHUD", "LiveEventAdminPanel", "RealmGateClient", "RealmGateRepel", "TutorialController" } do
	assert(
		sp.Controllers[controller].Source == fs.readFile("src/client/Controllers/" .. controller .. ".client.luau"),
		controller
	)
end
assert(server.ServerMain.Source == fs.readFile("src/server/ServerMain.server.luau"))
assert(sp.DimensionCrossingClient.Source == fs.readFile("src/client/DimensionCrossingClient/init.client.luau"))
local a = rs.Assets.WorldDioramas.ShatteredReality
assert(a.PrimaryPart == a.IslandBase and a.Archivable)
assert(a.IslandTop.Size.X >= 30 and a.IslandTop.Size.Z >= 30 and a.PortalCore.CFrame.Position.Z < 0)
assert(a.IslandTop.CFrame.Position.Y - a.IslandBase.CFrame.Position.Y + a.IslandTop.Size.Y / 2 == 8)
for _, n in a:GetDescendants() do
	assert(not n:IsA("LuaSourceContainer"))
end
assert(rs.DimensionCrossing:GetAttribute("TravelOpen") == true)
assert(rs.DimensionCrossing:GetAttribute("Here") == "DimensionI")
local re = rs.DimensionCrossing.Remotes
assert(re.Request:IsA("RemoteFunction") and re.Commit:IsA("RemoteFunction") and re.Cancel:IsA("RemoteEvent"))
assert(rs.Remotes.RealmLaunchAdmin:IsA("RemoteFunction"))
assert(not sp.DimensionCrossingClient.Source:find("TeleportService"))
local pivot = w.Map.Lobby.CorruptionPortal.WorldPivotData
print("Gate", pivot, "Base", a.IslandBase.CFrame, "Floor", a.IslandTop.CFrame, "Ring", a.PortalCore.CFrame)
assert(pivot.LookVector.X > 0.99 and (pivot.Position - r.Vector3.new(-91.756, 8.06, 32.5)).Magnitude < 0.05)
print("PASS portal, preview, admin and shop controllers enabled in file")
local forest = assert(game:GetService("ServerStorage"):FindFirstChild("VoidedForest"))
local original = r.deserializeModel(fs.readFile("src/assets/VoidedForest.rbxm"))[1]
local function signature(model)
	local parts = {}
	local meshes, lights = 0, 0
	for _, obj in model:GetDescendants() do
		assert(not obj:IsA("LuaSourceContainer"))
		if obj:IsA("BasePart") then
			assert(obj.Anchored and not obj.CanTouch)
			local identity = obj.ClassName
				.. obj.Name
				.. tostring(obj.CFrame)
				.. tostring(obj.Size)
				.. tostring(obj.Color)
			if obj:IsA("MeshPart") then
				identity ..= obj.MeshId .. obj.TextureID
				meshes += 1
			end
			table.insert(parts, identity)
		elseif obj:IsA("PointLight") then
			lights += 1
		end
	end
	table.sort(parts)
	assert(#parts == 3204 and meshes == 2893 and lights == 1044)
	assert(model.PrimaryPart == model["Voided Forest Map"].Baseplate)
	assert(model.VoidSky.Galaxy:IsA("Sky") and model.VoidSky.Atmosphere:IsA("Atmosphere"))
	local entry = assert(model:FindFirstChild("VoidEntry", true))
	local base = model.PrimaryPart
	local delta = base.CFrame:PointToObjectSpace(entry.CFrame.Position)
	assert(base.CanCollide and math.abs(delta.X) < base.Size.X / 2 - 10 and math.abs(delta.Z) < base.Size.Z / 2 - 10)
	assert(math.abs(delta.Y - base.Size.Y / 2) < 0.1)
	return table.concat(parts, "\n")
end
assert(signature(forest) == signature(original))
print("PASS Voided Forest, 3204 anchored parts, 2893 meshes, 1044 point lights, entry, sky and no map scripts")
assert(server.Modules.VoidRealmService.Source == fs.readFile("src/server/Modules/VoidRealmService.luau"))
assert(
	sp.Controllers.VoidRealmController.Source == fs.readFile("src/client/Controllers/VoidRealmController.client.luau")
)
assert(not sp.Controllers.VoidRealmController.Disabled)
assert(rs.Shared.PetConfig.Source == fs.readFile("src/shared/PetConfig.luau"))
assert(server.Modules.ThrowService.Source == fs.readFile("src/server/Modules/ThrowService.luau"))
local usedMeshes = {}
for _, pet in rs.Assets.Pets:GetChildren() do
	if not pet.Name:match("^Rift_") then
		for _, node in pet:GetDescendants() do
			if node:IsA("MeshPart") and node.MeshId ~= "" then
				usedMeshes[node.MeshId] = true
			end
		end
	end
end
for i = 1, 7 do
	local originalPet = rs.Assets.Pets["Rift_" .. i]
	assert(originalPet.Archivable and originalPet:IsA("Model") and originalPet.PrimaryPart)
	local distinct = false
	for _, node in originalPet:GetDescendants() do
		assert(not node:IsA("LuaSourceContainer"))
		if node:IsA("MeshPart") and node.MeshId ~= "" and not usedMeshes[node.MeshId] then
			distinct = true
			usedMeshes[node.MeshId] = true
		end
	end
	assert(distinct, originalPet.Name)
end
for _,name in {"OfflineIncome","LuckySpin","DailyReward"} do assert(rs.Remotes[name]:IsA("RemoteFunction")) end
assert(rs.Remotes.OfflineIncomeEvent:IsA("RemoteEvent"))
for _,name in {"OfflineIncomeController","LuckySpinUIController","DailyRewardsController","AnimalsInventoryController","QuickInventory"} do
 local controller=sp.Controllers[name]
 assert(not controller.Disabled and controller.Source==fs.readFile("src/client/Controllers/"..name..".client.luau"),name)
end
print("PASS active controllers, spin, daily, offline remotes, and all seven creature sources")
assert(forest:FindFirstChild("VoidEntry", true).Transparency == 1)
for _, node in forest:GetDescendants() do
	if node:IsA("MeshPart") then
		assert(not node.MeshId:find("12229789511"))
	end
	if node:IsA("BasePart") and node.Parent.Name == "Tower Spawns" then
		assert(node.Transparency == 1)
	end
end
local kit = game:GetService("ServerStorage").VoidRelics
local dragon = kit.Void_Dragon
assert(dragon.PrimaryPart.Name == "RootPart" and #kit.Idle:GetChildren() == 9)
local bones, meshes = 0, 0
for _, o in kit:GetDescendants() do
	assert(not o:IsA("LuaSourceContainer"))
	if o:IsA("Bone") then
		bones += 1
	elseif o:IsA("MeshPart") then
		meshes += 1
	end
end
assert(bones == 84 and meshes == 29)
assert(
	kit.Mira.Tunic and kit.Mira.Face and kit.Mira.PrimaryPart and kit.Pickaxe.PrimaryPart and kit.VoidEgg.PrimaryPart
)
assert(#kit.Runes:GetChildren() == 4 and #kit.Shards:GetChildren() == 4)
for _, name in { "SpearHandlingController", "ThrowController", "PetIndexController" } do
	assert(sp.Controllers[name].Source == fs.readFile("src/client/Controllers/" .. name .. ".client.luau"))
end
print("PASS merchant, pickaxe, egg, dragon, 84 bones, 29 meshes, 8 effects and repaired map")

-- Verify the same lookup used in Pets on each real forest mesh. Restrict
-- execution to the lookup helper, with the actual shipping instance tree.
local lua = require("@lune/luau")
local visual = rs.Shared.VisualMutation
assert(visual.Source == fs.readFile("src/shared/VisualMutation.luau"))
local lookup = visual.Source:sub(
	assert(visual.Source:find("local function skinsFor", 1, true)),
	assert(visual.Source:find("VisualMutation.SkinsFor =", 1, true)) - 1
)
local specs = {Duskmaw={SourceId="Rift_1"},PrismNautilus={SourceId="Rift_2"},CrownedRift={SourceId="Rift_7"},GlacierWing={SourceId="Rift_4"},JadeRex={SourceId="Rift_6"}}
local skin = lua.load(lookup .. "\nreturn skinsFor", {
	environment = {
		ReplicatedStorage = rs,
		script = visual,
		require = function(m)
			assert(m == rs.Shared.PetConfig)
			return {
				Get = function(id)
					return specs[id]
				end,
			}
		end,
	},
})()
local start = assert(visual.Source:find("function VisualMutation.Apply(", 1, true))
local stop = assert(
	visual.Source:find('local part = instance:FindFirstChild(instance2:GetAttribute("Part"), true)', start, true)
)
local apply = lua.load(
	"local VisualMutation={}\n" .. visual.Source:sub(start, stop - 1) .. "return false end\nreturn VisualMutation.Apply",
	{
		environment = { Color3 = r.Color3, skinsFor = skin, restore = function() end },
	}
)()
for id, spec in specs do
	for _, finish in { "Golden", "Chrome", "Void", "Rainbow", "Astral" } do
		local test = rs.Assets.Pets[spec.SourceId]:Clone()
		test:SetAttribute("ForestRelic", true)
		assert(apply(test, id, finish))
		assert(test:GetAttribute("VisualApplied") == finish)
		test:Destroy()
	end
end
assert(skin("Frostpeak_1", "Golden") == rs.MutationSkins.Frostpeak_1.Golden)
assert(skin("Missing", "Void") == nil)
print("PASS all 25 forest finishes, original skins and missing pet fallback")
assert(server.ServerMain.Source == fs.readFile("src/server/ServerMain.server.luau"))
assert(server.Modules.DataService.Source == fs.readFile("src/server/Modules/DataService.luau"))
assert(kit.Void_Dragon:FindFirstChild("Void_Core", true))
local spearCount = 0
for _, spear in rs.Assets.Spears:GetChildren() do
	assert(spear:IsA("Model") and spear:FindFirstChild("SpearHandle"), spear.Name)
	spearCount += 1
end
print("PASS", spearCount, "spear templates with handles and dragon target")
