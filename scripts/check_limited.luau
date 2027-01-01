local fs, r, luau = require("@lune/fs"), require("@lune/roblox"), require("@lune/luau")
local source = fs.readFile("src/shared/ViewportModelCache.luau")
local make = luau.load(
	"local ViewportModelCache={}\n"
		.. source:sub(
			source:find("local silhouettes =", 1, true),
			source:find("function ViewportModelCache.Guard", 1, true) - 1
		)
		.. "return ViewportModelCache.Figurine",
	{ environment = { Instance = r.Instance, Vector3 = r.Vector3, Color3 = r.Color3, CFrame = r.CFrame, Enum = r.Enum } }
)()
for _, id in
	{
		"SantaLobo",
		"SantaGolem",
		"SantaTree",
		"SantaCervoclop",
		"SantaKrampus",
		"SantaCrystalDragon",
		"GlacierWing",
		"EclipseFox",
		"VoidDragon",
		"Duskmaw",
		"PrismNautilus",
		"CrownedRift",
		"EmberFang",
		"JadeRex",
	}
do
	for _, grey in { false, true } do
		local rig = assert(make(id, grey))
		assert(#rig:GetChildren() > 10)
		local color = false
		for _, p in rig:GetChildren() do
			assert(p:IsA("BasePart") and p.Anchored and p.Transparency == 0 and p.Size.Magnitude > 0)
			if p.Color.R ~= p.Color.B or p.Color.R ~= p.Color.G then
				color = true
			end
		end
		assert(color ~= grey)
		rig:Destroy()
	end
end
assert(make("Missing", true) == nil)
print("PASS 14 limited 3D stand-ins in greyscale and colour")
