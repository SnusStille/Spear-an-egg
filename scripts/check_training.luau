-- Run with Lune and a full place. Exercise local source against the exported plot assets.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local place = roblox.deserializePlace(fs.readFile(assert(process.args[1], "Pass a full place path")))
local storage = place:GetService("ReplicatedStorage")
local workspace = place:GetService("Workspace")
local controllers = place:GetService("StarterPlayer").StarterPlayerScripts.Controllers
for _, name in
	{
		"TitlesController",
		"LiveEventAdminPanel",
		"RobuxShopController",
		"PurchaseController",
		"TrainingController",
		"CommunityChestController",
	}
do
	assert(controllers[name] and not controllers[name].Disabled, name)
end
local economy = {}
local shared = {
	WaitForChild = function(_, k)
		return k
	end,
}
local function load(path)
	return luau.load(fs.readFile("src/" .. path .. ".luau"), {
		debugName = path,
		environment = {
			game = {
				GetService = function(_, name)
					return if name == "ReplicatedStorage" then storage else {}
				end,
			},
			workspace = workspace,
			script = { Parent = shared },
			require = function(m)
				if typeof(m) == "Instance" then
					m = m.Name
				end
				return if m == "EconomyConfig" then economy else {Zones = {}}
			end,
		},
	})()
end
roblox.implementMethod("Instance", "WaitForChild", function(self, name)
	return assert(self:FindFirstChild(name), name)
end)
-- Lune has no physics. Record the pivot argument, then inspect the real cloned parts.
roblox.implementMethod("Model", "PivotTo", function(self, cf)
	self:SetAttribute("TestPivot", cf)
end)
economy = load("shared/EconomyConfig")
local training = load("server/Modules/TrainingService")
local total = 0
for _, plot in workspace.PetPlots:GetChildren() do
	if not plot:FindFirstChild("Contents") then
		continue
	end
	local station = plot.Contents:FindFirstChild("TrainingStation")
	if not station then
		continue
	end
	local sign = plot.Contents.MachineUpgradeSign
	for level = 1, economy.Machine.MaxLevel do
		assert(training.ApplyMachineModel(plot, level))
		assert(station:GetAttribute("Tier") == economy.MachineName(level):gsub(" Trainer$", ""))
		assert(station.Visual:GetAttribute("TestPivot") == station.Root.CFrame)
		assert(sign:GetAttribute("Level") == level)
		assert(sign:GetAttribute("Max") == (level == economy.Machine.MaxLevel))
		local models, visible = 0, 0
		for _, model in station:GetChildren() do
			if model.Name == "Visual" then
				models += 1
			end
		end
		for _, part in station.Visual:GetDescendants() do
			if part:IsA("BasePart") and part.Transparency < 1 and part.Anchored then
				visible += 1
			end
		end
		assert(models == 1 and visible > 0)
		total += 1
	end
	assert(training.ApplyMachineModel(plot, 0) and not station:FindFirstChild("Visual"))
	assert(training.ApplyMachineModel(plot, 3) and station:GetAttribute("Tier") == "Iron")
end
assert(total > 0)
print("PASS", total, "machine restorations, plot reset and reassignment")
