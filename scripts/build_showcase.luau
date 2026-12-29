-- Build a standalone Studio camera stage from the four models in an exported place.
local r = require("@lune/roblox")
local fs = require("@lune/fs")
local args = require("@lune/process").args
local input, output = assert(args[1], "Pass the full place"), assert(args[2], "Pass a new .rbxl file")
assert(input ~= output and not fs.isFile(output), "Choose an unused output path")
local original = r.deserializePlace(fs.readFile(input))
local pets = original:GetService("ReplicatedStorage").Assets.Pets
local out = r.Instance.new("DataModel")
local function add(class, parent, name)
	local obj = r.Instance.new(class)
	obj.Name = name or class
	obj.Parent = parent
	return obj
end
local copies = add("Folder", out:GetService("ReplicatedStorage"), "ShowcasePets")
local ids = { "Desert_5", "Volcano_5", "Jungle_6", "Celestial_6" }
local function geometry(model)
	local parts = 0
	local mesh = {}
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			parts += 1
		end
		if item:IsA("MeshPart") or item:IsA("SpecialMesh") then
			table.insert(mesh, tostring(item.MeshId))
		end
	end
	table.sort(mesh)
	return parts, table.concat(mesh, "|")
end
for _, id in ids do
	local model = pets[id]:Clone()
	for _, item in model:GetDescendants() do
		if item:IsA("LuaSourceContainer") or item:IsA("Sound") then
			item:Destroy()
		end
	end
	model.Parent = copies
end
local starters = add("StarterPlayerScripts", out:GetService("StarterPlayer"))
local camera = add("LocalScript", starters, "PetShowcase")
camera.Source = fs.readFile("scripts/studio_showcase.client.luau")
local spawn = add("SpawnLocation", out:GetService("Workspace"))
spawn.Anchored = true
spawn.Size = r.Vector3.new(32, 1, 32)
spawn.Duration = 0
local data = r.serializePlace(out)
local check = r.deserializePlace(data)
local count = 0
for _, item in check:GetDescendants() do
	if item:IsA("LuaSourceContainer") then
		count += 1
		assert(item.Source == camera.Source and item:IsA("LocalScript"))
	end
end
assert(count == 1)
for _, id in ids do
	local parts, meshes = geometry(pets[id])
	local clone = check:GetService("ReplicatedStorage").ShowcasePets[id]
	local newParts, newMeshes = geometry(clone)
	assert(parts == newParts and parts > 0 and meshes == newMeshes, id)
	print(id, parts, "parts, verified mesh references")
end
fs.writeFile(output, data)
print("Standalone showcase", #data, "bytes")
