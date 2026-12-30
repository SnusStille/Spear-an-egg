-- Read both original pet models from the game code, including rig part names.
local fs, roblox = require("@lune/fs"), require("@lune/roblox")
local source = fs.readFile("src/server/Modules/RescuePets.luau")
local models = require("@lune/luau").load(source, {environment=roblox})()
local out = {}
local function export(m)
	local items = {}
	for _, part in m:GetChildren() do
		local size, c = part.Size, part.Color
		table.insert(items, {part.Name, {part.CFrame:GetComponents()}, {size.X,size.Y,size.Z}, {c.R,c.G,c.B}, part.Material.Name})
	end
	out[m.Name] = items
	m:Destroy()
end
for _, name in {"CinderKite", "AuroraFawn"} do export(models.Build(name)) end
local vault = require("@lune/luau").load(fs.readFile("src/shared/RescueVault.luau"), {environment={Instance=roblox.Instance, CFrame=roblox.CFrame, Vector3=roblox.Vector3, Color3=roblox.Color3, Enum=roblox.Enum,
	game={GetService=function() return {ReducedMotionEnabled=true} end}
}})()
local holder=roblox.Instance.new("Folder")
vault.Build(holder,roblox.Vector3.zero,roblox.Color3.fromRGB(54,245,255),false)
export(holder.RescueVault)
fs.writeFile(require("@lune/process").args[1],require("@lune/serde").encode("json",out))
