local fs, r, luau = require("@lune/fs"), require("@lune/roblox"), require("@lune/luau")
local source = fs.readFile("src/shared/ViewportModelCache.luau")
local make = luau.load(
	"local ViewportModelCache={}\n"
		.. source:sub(
			source:find("local silhouettes =", 1, true),
			source:find("function ViewportModelCache.Guard", 1, true) - 1
		)
		.. "return ViewportModelCache.Figurine",
	{
		environment = {
			Instance = r.Instance,
			Vector3 = r.Vector3,
			Color3 = r.Color3,
			CFrame = r.CFrame,
			Enum = r.Enum,
		},
	}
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
		assert(#rig:GetChildren() > 30)
		local color = false
		for _, p in rig:GetChildren() do
			assert(p:IsA("BasePart") and p.Anchored and p.Transparency == 0 and p.Size.Magnitude > 0)
			assert(p.CFrame.Position.Magnitude < 18 and p.Size.Magnitude < 18, id)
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

-- Simulate a delayed mesh on the actual guard. Offset matters in the shop:
-- a fixed origin would render the stand-in outside the camera.
local start = source:find("function ViewportModelCache.Guard", 1, true)
local stop = source:find("function ViewportModelCache.BindPortrait", start, true)
for _, mode in { "late", "cached", "closed", "failed" } do
	local ready = mode == "cached"
	local provider = {
		GetAssetFetchStatus = function()
			return if ready then "ready" else "waiting"
		end,
		PreloadAsync = function(_, _, cb)
			cb("mesh", if mode == "late" then "ready" else "bad")
		end,
	}
	local frame = { Parent = true }
	local mesh = {
		MeshId = "mesh",
		Size = r.Vector3.one,
		Transparency = 0.18,
		Parent = true,
		IsA = function()
			return true
		end,
	}
	local v = r.Vector3.new(134, 1, -57)
	local m = {
		Parent = frame,
		GetDescendants = function()
			return { mesh }
		end,
		GetBoundingBox = function()
			return r.CFrame.new(v)
		end,
	}
	local replacement = {
		GetPivot = function()
			return r.CFrame.identity
		end,
		GetBoundingBox = function()
			return r.CFrame.identity, r.Vector3.yAxis
		end,
		ScaleTo = function(_, scale)
			assert(scale == 2)
		end,
		PivotTo = function(_, cf)
			assert(cf.Position == v)
		end,
		Destroy = function(self)
			self.Parent = nil
		end,
	}
	local after, preload
	local api = {
		Figurine = function(id, grey)
			assert(id == "SantaKrampus" and grey)
			return replacement
		end,
	}
	luau.load(
		source:sub(start, stop - 1),
		{
			environment = {
				silhouettes = { SantaKrampus = true },
				ViewportModelCache = api,
				ContentProvider = provider,
				Enum = { AssetFetchStatus = { Success = "ready" } },
				task = {
					delay = function(s, f)
						assert(s >= 1.5)
						after = f
					end,
					spawn = function(f)
						preload = f
					end,
					wait = function() end,
				},
			},
		}
	)()
	api.Guard(frame, m, "SantaKrampus", true, 2)
	assert(mesh.Transparency == 0.18 and not replacement.Parent)
	if mode == "cached" then
		assert(not after)
	else
		if mode == "closed" then
			frame.Parent = nil
		end
		after()
		if mode ~= "closed" then
			assert(mesh.Transparency == 1 and replacement.Parent == frame)
		end
		preload()
		if mode == "failed" then
			assert(mesh.Transparency == 1 and replacement.Parent == frame)
		else
			assert(mesh.Transparency == 0.18 and not replacement.Parent)
		end
	end
end
print("PASS cached, late, closed and failed mesh loading, original alpha and off-origin framing")
