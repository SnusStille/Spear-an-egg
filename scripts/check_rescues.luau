local fs, roblox = require("@lune/fs"), require("@lune/roblox")
local source = fs.readFile("src/server/Modules/RescuePets.luau")
local models = require("@lune/luau").load(source, {environment=roblox})()
local out = {}
for _, name in {"CinderKite", "AuroraFawn"} do
	local m = models.Build(name)
	local items = {}
	for _, part in m:GetChildren() do
		assert(part:IsA("Part") and part.Anchored and not part.CanTouch and not part.CanCollide and not part.CanQuery)
		local size, c = part.Size, part.Color
		assert(size.X > 0 and size.Y > 0 and size.Z > 0)
		table.insert(items, {{part.CFrame:GetComponents()}, {size.X,size.Y,size.Z}, {c.R,c.G,c.B}})
	end
	assert(#items >= 30 and #items < 60 and m:FindFirstChild("Body"))
	print(name, #items)
	out[name] = items
	m:Destroy()
end
local file = require("@lune/process").args[1]
if file then fs.writeFile(file,require("@lune/serde").encode("json",out)) end
