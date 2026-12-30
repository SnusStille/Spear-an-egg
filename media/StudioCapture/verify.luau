-- Run from repository root with lune run media/StudioCapture/verify.luau
local r, fs, luau = require("@lune/roblox"), require("@lune/fs"), require("@lune/luau")
local base = "media/StudioCapture/"
local place = r.deserializePlace(fs.readFile(base .. "Spear-an-Egg-FILM-02.rbxl"))
local sp = place:GetService("StarterPlayer").StarterPlayerScripts
local rs = place:GetService("ReplicatedStorage")
local server = place:GetService("ServerScriptService")
local w = place:GetService("Workspace")
assert(not sp.DevBuildBadge.Disabled and not server.ServerMain.Disabled)
assert(sp.DevBuildBadge.Source == fs.readFile(base .. "director.client.luau"))
assert(sp.DevBuildBadge.Source:find("RunService", 1, true))
assert(
	server.ServerMain.Source:find("RunService:IsStudio() and DataService.IsStudio and not DataService.Store", 1, true)
)
assert(server.Modules.DataService.Source == fs.readFile("src/server/Modules/DataService.luau"))
assert(server.Modules.ThrowService.Source == fs.readFile("src/server/Modules/ThrowService.luau"))
assert(server.Modules.ShopService.Source == fs.readFile("src/server/Modules/ShopService.luau"))
assert(sp.Controllers.ThrowController.Source == fs.readFile("src/client/Controllers/ThrowController.client.luau"))
assert(not sp.Controllers.ThrowController.Disabled)
local director = sp.DevBuildBadge.Source
assert(not director:find("DebugThrowNow", 1, true) and not director:find("ThrowStarted", 1, true))
assert(not director:find(":FireServer(", 1, true) and not director:find(":InvokeServer(", 1, true))
local modules = sp.Controllers.ThrowModules
for _, id in { "PowerMeter", "SpearAnimations", "SpearFlight" } do
	assert(modules[id].Source == fs.readFile("src/client/Controllers/ThrowModules/" .. id .. ".luau"))
end
assert(director:find("spearFlight.new", 1, true) and director:find("FILM  02", 1, true))
assert(rs.Shared.ThrowMath.Source == fs.readFile("src/shared/ThrowMath.luau"))
assert(rs.Shared.MapConfig.Source == fs.readFile("src/shared/MapConfig.luau"))
assert(rs.Assets.Spears.Master_Spear.SpearHandle:IsA("BasePart"))
luau.compile(sp.DevBuildBadge.Source)
luau.compile(server.ServerMain.Source)
assert(w.Map.Field.ThrowLine.ThrowZone.CFrame.Position.Y > 10 and w.Map.Lobby.CorruptionPortal:IsA("Model"))
assert(rs.WorldEggs.Celestial_Egg:IsA("Model") and rs.WorldEggs.Celestial_Egg.Archivable)
for _, id in { "Frostpeak_6", "Abyss_6", "Celestial_6" } do
	local actor = rs.Assets.Pets[id]
	assert(actor.Archivable and actor.PrimaryPart and actor:GetAttribute("RevealSize").Y > 0)
	assert(actor.Animations.Special:IsA("Animation") and actor.Animations.Idle:IsA("Animation"))
	print(id, actor:GetAttribute("RevealSize"))
end
print(
	"PASS: actors, animations, local-only director, throw line, lobby gate, actual throw controller, DataService and shop"
)
