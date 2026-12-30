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
