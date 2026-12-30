-- Run from the repository root with Lune 0.11.2 or newer.
-- lune run scripts/check_index.luau path/to/full-place.rbxl
-- Read only. Load the local catalog, never execute scripts from the place.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local path = assert(process.args[1], "Pass a full place export including Assets/Pets")
local game = roblox.deserializePlace(fs.readFile(path))
local storage = game:GetService("ReplicatedStorage")
local pets = storage.Assets.Pets
local controller = game:GetService("StarterPlayer").StarterPlayerScripts.Controllers.PetIndexController
assert(controller:IsA("LocalScript") and not controller.Disabled, "PetIndexController must be enabled")
local function matches(instance, file)
	local source = fs.readFile(file):gsub("\r\n", "\n")
	assert(source == instance.Source:gsub("\r\n", "\n"), "Different source in export: " .. file)
end
matches(controller, "src/client/Controllers/PetIndexController.client.luau")
for _, name in { "IndexArt", "ViewportModelCache", "ShopFxAssets" } do
	matches(storage.Shared[name], "src/shared/" .. name .. ".luau")
end

local catalog = {}
local shared = {
	WaitForChild = function(_, name)
		return name
	end,
}
local function loadConfig(name)
	if not catalog[name] then
		local file = "src/shared/" .. name .. ".luau"
		matches(storage.Shared[name], file)
		catalog[name] = luau.load(fs.readFile(file), {
			debugName = file,
			environment = {
				Color3 = roblox.Color3,
				Vector3 = roblox.Vector3,
				workspace = game:GetService("Workspace"),
				script = { Parent = shared },
				require = loadConfig,
			},
		})()
	end
	return catalog[name]
end

local config = loadConfig("PetConfig")
local index = loadConfig("IndexConfig")
local seen = {}
local count, worldCount = 0, 0
for _, world in config.Worlds do
	if not index.IsClaimableWorld(world.WorldId) then
		continue
	end
	worldCount += 1
	for _, pet in world.Pets do
		assert(not seen[pet.Id], "Duplicate pet ID " .. pet.Id)
		seen[pet.Id] = true
		local model = pets:FindFirstChild(pet.Id)
		assert(model and model:IsA("Model") and model.Archivable, "Missing or non-cloneable " .. pet.Id)
		local visible = false
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") and part.Transparency < 1 then
				visible = true
				break
			end
		end
		assert(visible, "No visible geometry in " .. pet.Id)
		count += 1
	end
end
assert(count > 0, "Empty index")
print(("Verified index sources and %d pet models across %d worlds"):format(count, worldCount))

-- The models are generated when the server starts, not saved in Assets.
-- Run the checked-in builder against the exported pet folder. Lune has no
-- yielding WaitForChild, so resolve the two existing folders synchronously.
local server = game:GetService("ServerScriptService")
matches(server.ServerMain, "src/server/ServerMain.server.luau")
matches(server.Modules.RescuePets, "src/server/Modules/RescuePets.luau")
local main = server.ServerMain.Source
local init = assert(main:find("RescuePets.Init(ReplicatedStorage, PetConfig.Rescues)", 1, true))
assert(init < assert(main:find("DataService.Init(", 1, true)))
assert(#config.Rescues == 2 and count == 96 and worldCount == 16)
local builder = luau.load(server.Modules.RescuePets.Source, { environment = roblox })()
local folders = { WaitForChild = function(_, name)
	assert(name == "Assets")
	return { WaitForChild = function(_, folder)
		assert(folder == "Pets")
		return pets
	end }
end }
local before = #pets:GetChildren()
builder.Init(folders, config.Rescues)
local created = #pets:GetChildren()
assert(created == before + 2)
builder.Init(folders, config.Rescues)
assert(#pets:GetChildren() == created)
for i, pet in ipairs(config.Rescues) do
	local model = pets:FindFirstChild(pet.Id)
	assert(pet.Goal == (if i == 1 then 3 else 8))
	assert(model and model:FindFirstChild("Body") and #model:GetChildren() >= 30)
	assert(not seen[pet.Id] and index.DiscoveryCashFor(pet.Id) == 0)
end
print("PASS rescue startup, both models, idempotent init and separate progress")
