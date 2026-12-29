local fs, roblox, luau = require("@lune/fs"), require("@lune/roblox"), require("@lune/luau")
local path = assert(require("@lune/process").args[1])
local place = roblox.deserializePlace(fs.readFile(path))
local rs = place:GetService("ReplicatedStorage")
local function load(name)
	local file = fs.readFile("src/shared/" .. name .. ".luau")
	assert(rs.Shared[name].Source == file)
	return luau.load(file, {environment = roblox})()
end
local profiles = load("EggStrikeProfiles")
local config = load("GiantEggConfig")
for _, id in config.Worlds do
	local shell = rs.EggStrikeAssets:FindFirstChild(id)
	local egg = rs.WorldEggsV3:FindFirstChild(id .. "_Egg")
	assert(profiles[id] and profiles[id].H > 0, id)
	assert(shell and shell:IsA("Model") and shell.Archivable and shell:FindFirstChildWhichIsA("BasePart"), id)
	assert(egg and egg:IsA("Model") and egg.Archivable, id)
end
for n = 3, 6 do
	local m = rs.Assets.Pets:FindFirstChild("Rift_" .. n)
	assert(m and m:IsA("Model") and m.Archivable)
end
local found = 0
for _, id in {"CineRumble", "TrainPop", "Egg_Break", "CineExplosion", "TrainLevelUp", "CineRiser"} do
	if rs.Assets.Sounds:FindFirstChild(id) then found += 1 else print("Missing sound", id) end
end
print("PASS", #config.Worlds, "giant egg profiles, shells and eggs. Four Rift pets.", found, "sound templates")
