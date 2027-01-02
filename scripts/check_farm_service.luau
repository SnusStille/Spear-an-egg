-- Simulate the client RPC boundary against the server code and imported geometry.
local r, fs, luau = require("@lune/roblox"), require("@lune/fs"), require("@lune/luau")
local function ignore() end
local function child(parent, name, kind)
	local f = r.Instance.new(kind or "Folder")
	f.Name, f.Parent = name, parent
	return f
end
local world = r.Instance.new("Workspace")
local clock, obstruction, trunkOnly = 100, nil, false
r.implementMethod("Workspace", "GetServerTimeNow", function()
	return clock
end)
r.implementMethod("Workspace", "Raycast", function(_, origin, dir, params)
	assert(params.FilterDescendantsInstances[1] == world.Orchard and origin.Y > 8 and dir.Magnitude < 70)
	if
		obstruction
		and (not trunkOnly or (origin + dir).Y < world.Orchard.Grove1.Tree1.PrimaryPart.CFrame.Position.Y + 10)
	then
		return { Instance = obstruction }
	end
end)
r.implementMethod("Instance", "WaitForChild", function(self, n)
	return assert(self:FindFirstChild(n), n)
end)
local rs, store = child(nil, "ReplicatedStorage"), child(nil, "ServerStorage")
child(rs, "Remotes")
local f = child(child(rs, "Shared"), "Farm", "ModuleScript")
local source = r.deserializeModel(fs.readFile("src/assets/Orchard.rbxm"))[1]
source.Parent = store
local services = { ReplicatedStorage = rs, ServerStorage = store, Players = { PlayerRemoving = { Connect = ignore } } }
local player, root, hum = {}, { Position = r.Vector3.zero }, { Health = 100 }
local char = { HumanoidRootPart = root, EquippedSpear = true }
function char:FindFirstChild(k)
	return self[k]
end
function char:FindFirstChildOfClass(k)
	if k == "Humanoid" then
		return hum
	end
end
function char:PivotTo(cf)
	root.Position = cf.Position
end
player.Character = char
function player:SetAttribute(k, v)
	self[k] = v
end
function player:GetAttribute(k)
	return self[k]
end
player.FindFirstChild = char.FindFirstChild
local profile =
	{ Farm = { Zone = 1, Fruit = {}, Progress = 0 }, Pets = { myPet = { PetId = "VoidDragon" } }, Power = 0 }
local allowed, refreshed = true, false
local mods = {
	[f] = luau.load(fs.readFile("src/shared/Farm.luau"), { environment = { Vector3 = r.Vector3 } })(),
	DataService = {
		Callbacks = { OnPowerChanged = {} },
		Achievements = { Sync = ignore },
		Allow = function()
			return allowed
		end,
		Get = function()
			return profile
		end,
	},
	PlotService = {
		ClearCarriedPet = ignore,
		RefreshGrowth = function(p, id)
			refreshed = p == player and id == "myPet"
		end,
	},
}
local rpc = {}
local game = {
	GetService = function(_, k)
		return assert(services[k], k)
	end,
}
local env = {
	game = game,
	workspace = world,
	require = function(name)
		return assert(mods[name], tostring(name))
	end,
	script = { Parent = { DataService = "DataService", PlotService = "PlotService" } },
	Instance = {
		new = function(k)
			if k == "RemoteFunction" then
				return rpc
			end
			return r.Instance.new(k)
		end,
	},
	RaycastParams = {
		new = function()
			return {}
		end,
	},
	task = { spawn = ignore },
	warn = error,
}
for _, k in { "CFrame", "Color3", "Vector2", "Vector3", "Enum", "UDim2" } do
	env[k] = r[k]
end
-- Lune stores BasePart coordinates in CFrame without the engine Position accessor.
local code = fs.readFile("src/server/Modules/FarmService.luau")
for _, prop in { "post", "sign", "branch", "tree.PrimaryPart" } do
	code = code:gsub(prop .. "%.Position", prop .. ".CFrame.Position")
end
local service = luau.load(code, { environment = env })()
service.Init()
service.Join(player, profile)
assert(rpc.Name == "Orchard" and rpc.Parent == rs.Remotes and rs.FruitModels.Apple.PrimaryPart)
assert(world.Orchard.TravelFloor.Floor.CanCollide)
local function call(...)
	return rpc.OnServerInvoke(player, ...)
end
assert(not call("Throw", 1).ok)
player.GiantEggFight = true
assert(not call("Travel").ok)
player.GiantEggFight = nil
assert(call("Travel").ok and player.InFarm and root.Position.X == 1351)
assert(not call("Throw", -1).ok and not call("Throw", 0 / 0).ok and not call("Throw", {}).ok)
assert(not call("Throw", 145).ok)
char.EquippedSpear = nil
assert(not call("Throw", 1).ok)
char.EquippedSpear = true
obstruction = world.Orchard.Grove1.Tree2.Bark
assert(not call("Throw", 1).ok)
trunkOnly = true
local result = call("Throw", 1)
obstruction = nil
assert(result.ok and not call("Throw", 1).ok)
if result.hp > 0 then
	clock += 1
	assert(call("Throw", 1).ok)
end
assert(player.Fruit1 == 1 and player.FarmCount == 1)
clock += 1
assert(not call("Throw", 1).ok and call("Status").nodes["1"].ready > clock)
assert(not call("Feed", "somebodyElse", 1).ok and not call("Feed", "myPet", 0 / 0).ok)
allowed = false
assert(not call("Feed", "myPet", 1).ok)
allowed = true
assert(call("Feed", "myPet", 1).ok and refreshed and profile.Pets.myPet.GrowthXP == 12 and player.FarmCount == 0)
assert(not call("Feed", "myPet", 1).ok)
print("PASS FarmService mounted, travel, actions, range, blocked ray, spear, cooldown, profile and feed authority")
profile.Power = mods[f].Crops[12].Power
mods.DataService.Callbacks.OnPowerChanged[1](player)
assert(profile.Farm.Zone == 12 and player.FarmZone == 12)
for _, invalid in { 13, 29, 30, -1, 0, "1", 2.5, 0 / 0, math.huge, {} } do
	assert(not call("Travel", invalid).ok)
end
assert(call("Travel", 7).ok and root.Position.X == mods[f].Left(7) + 6)
assert(call("Travel", "Latest").zone == 12 and call("Travel", "Start").zone == 1)
profile.Farm.Fruit["1"] = 8
assert(not call("Feed", "myPet", 1, 0 / 0).ok and not call("Feed", "myPet", 1, true).ok)
assert(not call("Feed", "myPet", 1, 5, 3).ok and profile.Farm.Fruit["1"] == 8 and profile.Pets.myPet.GrowthXP == 12)
local bulk = call("Feed", "myPet", 1, 5, 5)
assert(bulk.used == 5 and bulk.gain == 60 and player.Fruit1 == 3 and player.FarmCount == 3)
print("PASS unlocked travel destinations and server-side portions")

profile.Pets.myPet.Income = 100
profile.Farm.Blooms = 1
assert(not call("Bloom", "myPet", true).ok and not call("Bloom", "foreign", "Apply").ok)
assert(call("Bloom", "myPet", "Apply").income == 135 and player.Sunblooms == 0)
assert(not call("Bloom", "myPet", "Apply").ok and profile.Pets.myPet.Income == 135)
clock += 35
for i = 1, 4 do
	clock += 1
	local response = call("Throw", i)
	assert(response.ok and response.chain == i and (i ~= 4 or response.critical))
end
clock += 6
assert(call("Throw", 5).chain == 1)
print("PASS server Sunbloom application and combo timeout")

clock += 121
profile.Farm.Harvests["1"] = 3
assert(not call("Shell", "BoneDragon").ok and not call("Shell", {}).ok)
assert(call("Shell", "Basic").ok and player.OrchardShell == "Basic")
assert(call("Shell", "").ok and player.OrchardShell == "")
assert(call("Circuit").ok and player.Circuit == 1)
assert(call("Circuit").stopped and player.Circuit == nil)
assert(call("Circuit").ok)
for id = 1, 5 do
	clock += 1
	local result = call("Throw", id)
	assert(result.ok, result.why)
	if id == 5 then
		assert(
			result.record
				and result.lap == 5000
				and result.best == 5000
				and player.LapBest1 == 5000
				and player.Circuit == nil
		)
	end
end
print("PASS server shell gates, equip, remove, circuit start, stop and finish")
