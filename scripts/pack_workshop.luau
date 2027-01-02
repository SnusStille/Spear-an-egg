-- lune run scripts/pack_workshop.luau <machine.rbxm> <eggs.rbxm>
-- Build a data-only pack. No imported UI, code, ObjectValues, spawners or constraints.
local fs, r, pr = require("@lune/fs"), require("@lune/roblox"), require("@lune/process")
local f = r.deserializeModel(fs.readFile(pr.args[1]))[1]
local e = r.deserializeModel(fs.readFile(pr.args[2]))[1].Eggs
local v, cf, c = r.Vector3.new, r.CFrame.new, r.Color3.fromHex
local function new(kind, name, parent)
	local o = r.Instance.new(kind)
	o.Name = name
	o.Parent = parent
	return o
end
local workshop = new("Folder", "Workshop")
local shells = new("Folder", "Shells", workshop)
local function part(m, name, at, size, color, shape)
	local p = new("Part", name, m)
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.Size = size
	p.CFrame = at
	p.Color = color
	p.TopSurface = r.Enum.SurfaceType.Smooth
	p.BottomSurface = r.Enum.SurfaceType.Smooth
	p.Shape = shape or r.Enum.PartType.Block
	return p
end
local function anchor(m)
	m.PrimaryPart = part(m, "Origin", cf(), v(0.1, 0.1, 0.1), c("ffffff"))
	m.PrimaryPart.Transparency = 1
end
local function take(m, p, offset, s)
	local a = p.CFrame
	local k = part(m, p.Name, cf((a.Position - offset) * s) * a.Rotation, p.Size * s, p.Color, p.Shape)
	k.Material = p.Material
	k.Transparency = p.Transparency
	k.TopSurface = p.TopSurface
	k.BottomSurface = p.BottomSurface
	return k
end
local machine = new("Model", "FusionStation", workshop)
anchor(machine)
for _, group in { f.Pad, f.Model } do
	for _, p in group:GetChildren() do
		assert(p:IsA("Part"))
		local k = take(machine, p, v(-441, -10.22, 108), 0.63)
		if group == f.Model and k.Transparency < 0.5 then
			k.CanCollide = true
			k.CanQuery = true
		end
	end
end
for _, key in { "Basic", "Rare", "SuperRare", "Epic", "Prismatic", "Hyper", "Demon", "BoneDragon" } do
	local original = e["Eggs/" .. key .. "Egg"]
	local m = new("Model", key, shells)
	local center = original:FindFirstChild("RootPart", true).CFrame.Position
	for _, p in original:GetDescendants() do
		if p:IsA("Part") and p.Transparency < 0.98 then
			local k = take(m, p, center, 1)
			if k.Name == "E3" or not m.PrimaryPart then
				m.PrimaryPart = k
			end
		end
	end
	assert(m.PrimaryPart and #m:GetChildren() >= 5)
end
-- Replace the last crop's three remote meshes with local lobes and a ring of seeds.
local fruit = new("Model", "Gravity Papaya", workshop)
anchor(fruit)
local roll = r.CFrame.Angles
local function bead(x, y, z, w, h, d, color, angle)
	return part(fruit, "Papaya", cf(x, y, z) * roll(0, 0, angle or 0), v(w, h, d), c(color), r.Enum.PartType.Ball)
end
for k = 0, 9 do
	local a = k * math.pi / 5
	bead(0.41 * math.cos(a), -0.19, 0.41 * math.sin(a), 1.01, 2.1, 1.01, if k % 2 == 0 then "6230af" else "7635bd")
end
bead(0, 0.35, 0, 1.41, 1.95, 1.42, "8243e4")
for k = 0, 5 do
	local a = k * math.pi / 3
	part(
		fruit,
		"Leaf",
		cf(0, 1.23, 0) * roll(0, a, 0) * cf(0.29, 0, 0) * roll(0, 0, 0.49),
		v(0.99, 0.31, 0.52),
		c(if k % 2 == 0 then "10ad99" else "5bfdbb"),
		r.Enum.PartType.Ball
	)
end
for _, dir in { -1, 1 } do
	bead(0, -0.04, 0.63 * dir, 1.36, 2.09, 0.68, "ffd657")
	bead(0, -0.1, 0.71 * dir, 1.17, 1.82, 0.64, "ff6a42")
	bead(0, -0.16, 0.85 * dir, 0.73, 1.17, 0.48, "38134b")
	for k = 1, 7 do
		local a = k * math.pi * 2 / 7
		bead(0.21 * math.cos(a), -0.16 + 0.36 * math.sin(a), 1.044 * dir, 0.15, 0.18, 0.13, "ebb9ff")
	end
end
for k = 0, 15 do
	local a = k * math.pi / 8
	local p =
		part(fruit, "Orbit", roll(0.68, 0, 0.41) * roll(0, a, 0) * cf(1.34, 0, 0), v(0.054, 0.055, 0.55), c("58fffa"))
	p.Material = r.Enum.Material.Neon
end
-- Frame the borrowed winged egg with an amethyst setting visible from either side.
local egg = shells.Demon
for _, sign in { -1, 1 } do
	for _, spec in
		{ { 2.18, 2.4, "45146e" }, { 1.91, 2.51, "ffe49b" }, { 1.53, 2.63, "19204c" }, { 1.14, 2.75, "34cdeb" }, {
			0.69,
			2.89,
			"b4ffff",
		} }
	do
		local jewel =
			part(egg, "Rift", cf(0, 0, spec[2] * sign) * roll(0, 0, math.pi / 4), v(spec[1], spec[1], 0.21), c(spec[3]))
		if spec[1] < 0.8 then
			jewel.Material = r.Enum.Material.Neon
		end
	end
	for _, dir in { -1, 1 } do
		part(egg, "Band", cf(dir * 1.83, 0, sign * 2.235), v(0.78, 0.32, 0.13), c("ffe29c"))
		for _, step in { -1, 1 } do
			part(
				egg,
				"Star",
				cf(dir * 1.76, step * 0.95, sign * 2.23) * roll(0, 0, math.pi / 4),
				v(0.3, 0.3, 0.1),
				c("90faff")
			)
		end
	end
end
local flower = new("Model", "Sunbloom", workshop)
anchor(flower)
for k = 0, 15 do
	local a = k * math.pi / 8
	local tip = k % 2 == 0
	part(
		flower,
		"Petal",
		roll(0, 0, a) * cf(0.64, 0, if tip then 0 else 0.19),
		v(1.09, 0.45, 0.29),
		c(if tip then "fff056" else "ff951b"),
		r.Enum.PartType.Ball
	)
end
for _, dir in { -1, 1 } do
	part(flower, "Disk", cf(0, 0, 0.19 * dir), v(1.15, 1.15, 0.42), c("763139"), r.Enum.PartType.Ball)
	part(flower, "Core", cf(0, 0, 0.35 * dir) * roll(0, 0, math.pi / 4), v(0.58, 0.58, 0.21), c("ffbf30"))
	part(flower, "Light", cf(0, 0, 0.45 * dir) * roll(0, 0, math.pi / 4), v(0.31, 0.31, 0.16), c("fffcdc"))
end
fs.writeFile("src/assets/Workshop.rbxm", r.serializeModel({ workshop }))
