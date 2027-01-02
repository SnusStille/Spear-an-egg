local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ViewportModelCache = {}

local classNameSet = {
	CFrameValue = true,
	Animation = true,
	AnimationController = true,
	Animator = true,
	PointLight = true,
	SpotLight = true,
	SurfaceLight = true,
	ParticleEmitter = true,
	Trail = true,
	Beam = true,
	Sound = true,
}

local object = setmetatable({}, { __mode = "k" })

local function lean(instance)
	local clone = instance:Clone()
	for _, descendant in ipairs(clone:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
		elseif descendant:IsA("BaseScript") or classNameSet[descendant.ClassName] then
			descendant:Destroy()
		end
	end
	for _, folder in ipairs(clone:GetDescendants()) do
		if folder:IsA("Folder") and #folder:GetChildren() == 0 then
			folder:Destroy()
		end
	end
	return clone
end

local ContentProvider = game:GetService("ContentProvider")
local function settle(instance)
	local parts = {}
	for _, part in ipairs(instance:GetDescendants()) do
		if part:IsA("MeshPart") and part.MeshId ~= "" then
			local success, assetFetchStatus = pcall(ContentProvider.GetAssetFetchStatus, ContentProvider, part.MeshId)
			if not success or assetFetchStatus ~= Enum.AssetFetchStatus.Success then
				table.insert(parts, part)
			end
		end
	end
	if #parts == 0 then
		return
	end
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(parts)
		end)
		for i = 1, 2 do
			task.wait(if i == 1 then 0.15 else 1.5)
			for _, part in ipairs(parts) do
				local parent = part.Parent
				if parent and parent:FindFirstAncestorWhichIsA("ViewportFrame") then
					part.Parent = nil
					part.Parent = parent
				end
			end
		end
	end)
end

function ViewportModelCache.Clone(instance)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if not assets or not instance:IsDescendantOf(assets) then
		return instance:Clone()
	end
	local instance2 = object[instance]
	if not instance2 then
		instance2 = lean(instance)
		-- An arriving model may be parented before its last meshes replicate.
		-- Never retain an incomplete template for the rest of the session.
		object[instance] = instance2
		local connection
		connection = instance.DescendantAdded:Connect(function(child)
			if child:IsA("BasePart") or child:IsA("SurfaceAppearance") then
				object[instance] = nil
				connection:Disconnect()
			end
		end)
	end
	local clone = instance2:Clone()
	settle(clone)
	return clone
end

-- Keep the camera and local 3D render until Roblox confirms the supplied
-- illustration is available. Silhouettes remain black on both paths.
local portraits = setmetatable({}, { __mode = "k" })
function ViewportModelCache.GetPortrait(viewport)
	return portraits[viewport]
end

-- Fallback figurines for slow or inaccessible mesh assets. Only used inside
-- a viewport. Keep colours and surface changes away from the original rig.
local silhouettes = {
	SantaLobo = { "wolf", "daeaff", "5fb2f5" },
	SantaGolem = { "golem", "dfefff", "48c492" },
	SantaTree = { "tree", "31704a", "ffbf35" },
	SantaCervoclop = { "stag", "547392", "71eafa" },
	SantaKrampus = { "horns", "493f66", "e45554" },
	SantaCrystalDragon = { "wyvern", "50bdef", "ffd76b" },
	GlacierWing = { "wyvern", "97dafe", "5673f6" },
	EclipseFox = { "fox", "603d85", "efbeff" },
	VoidDragon = { "wyvern", "4c2b85", "ed52ff" },
	Duskmaw = { "watcher", "3e2e68", "b781f8" },
	PrismNautilus = { "seraph", "35466c", "4bfff0" },
	CrownedRift = { "regent", "644391", "fdb642" },
	EmberFang = { "reaper", "532550", "ff7645" },
	JadeRex = { "oracle", "36505b", "49fadb" },
}
-- Self-contained display sculptures for unavailable meshes. Keep the original
-- silhouettes when desaturating. Every facet is a local Part or WedgePart.
function ViewportModelCache.Figurine(id, grey)
	local spec = silhouettes[id]
	if not spec then
		return
	end
	local rig = Instance.new("Model")
	rig.Name = id
	local vec, at, angles = Vector3.new, CFrame.new, CFrame.Angles
	local hue = Color3.fromHex
	local kind, main, hot = spec[1], hue(spec[2]), hue(spec[3])
	local dark = main:Lerp(hue("08091d"), 0.75)
	local cool = main:Lerp(hue("e8faff"), 0.4)
	local snow, trim = hue("fffbec"), hue("ffd779")
	local function part(name, size, cf, color, class)
		local p = Instance.new(if class == "w" then "WedgePart" else "Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Massless = true
		p.Size = size
		p.CFrame = cf
		if class == "s" then
			p.Shape = Enum.PartType.Ball
		end
		if grey then
			local y = 0.12 + 0.78 * (0.3 * color.R + 0.55 * color.G + 0.15 * color.B)
			color = Color3.new(y, y, y)
		end
		p.Color = color
		p.Material = if color == hot and not grey then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = rig
		return p
	end
	local function oval(x, y, z, w, h, d, c, rot)
		return part("Contour", vec(w, h, d), at(x, y, z) * angles(0, 0, rot or 0), c, "s")
	end
	local function gem(x, y, z, w, h, col)
		return part("Gem", vec(w, w, h), at(x, y, z) * angles(0, 0, math.pi / 4), col)
	end
	local function link(a, b, t, c, flat)
		local axis = b - a
		local up = if math.abs(axis.Unit.Y) > 0.98 then Vector3.zAxis else Vector3.yAxis
		part("Spine", vec(t, flat or t, axis.Magnitude + 0.032), CFrame.lookAt((a + b) * 0.5, b, up), c)
	end
	local function spike(a, b, t, c)
		local axis = b - a
		local up = if math.abs(axis.Unit.Y) > 0.98 then Vector3.zAxis else Vector3.yAxis
		local frame = CFrame.lookAt((a + b) * 0.5, b, up)
		for _, s in { -1, 1 } do
			part(
				"Shard",
				vec(t, 0.5 * t, axis.Magnitude),
				frame * angles(0, 0, if s == 1 then 0 else math.pi) * at(0, -t * 0.25, 0),
				c,
				"w"
			)
		end
	end
	local function veil(a, b, c, tint)
		local ab, ac, bc = b - a, c - a, c - b
		if ab.Magnitude > ac.Magnitude and ab.Magnitude > bc.Magnitude then
			a, c = c, a
		elseif ac.Magnitude > bc.Magnitude then
			a, b = b, a
		end
		ab, ac, bc = b - a, c - a, c - b
		local right = ac:Cross(ab).Unit
		local back = bc.Unit
		local up = back:Cross(right).Unit
		for _, k in { { a + b, right, back, ab }, { a + c, -right, -back, ac } } do
			local dz = math.abs(k[4]:Dot(back))
			if dz > 0.02 then
				part(
					"Facet",
					vec(0.09, math.abs(ab:Dot(up)), dz),
					CFrame.fromMatrix(k[1] * 0.5, k[2], up, k[3]),
					tint,
					"w"
				)
			end
		end
	end
	local function ring(y, z, r, lean, col)
		local last
		for i = 0, 20 do
			local a = i * math.pi / 10
			local p = vec(r * math.sin(a), y + math.cos(a) * r * math.cos(lean), z + math.cos(a) * r * math.sin(lean))
			if last then
				link(last, p, 0.094, col)
			end
			if i % 5 == 0 and i > 0 then
				gem(p.X, p.Y, p.Z, 0.245, 0.18, snow)
			end
			last = p
		end
	end
	local function face(y, z, w, eye)
		for _, s in { -1, 1 } do
			oval(0.265 * w * s, y, z, 0.42 * w, 0.19 * w, 0.16 * w, dark, 0.32 * s)
			oval(0.26 * w * s, y, z - 0.052 * w, 0.29 * w, 0.092 * w, 0.14 * w, eye, 0.32 * s)
			oval(0.22 * w * s, y + 0.013 * w, z - 0.117 * w, 0.055 * w, 0.064 * w, 0.045 * w, snow)
		end
	end
	local function wing(s, x, y, z, frost)
		local start = vec(x * s, y, z)
		local a, b = vec(2.42 * s, y + 1.93, z + 0.12), vec(4.37 * s, y + 2.6, z + 0.8)
		link(start, a, 0.31, dark)
		link(a, b, 0.2, main)
		spike(a, a + vec(0.16 * s, 0.72, 0), 0.35, hot)
		for n = 1, 4 do
			local f = (n - 1) / 4
			local near = b:Lerp(a, f)
			local tip = vec((4.8 - 0.84 * (n - 1)) * s, y + 0.24 - (n % 2) * 0.48 - 0.31 * n, z + 1.13)
			veil(near, tip, if n == 4 then start else a:Lerp(start, n / 4), if n % 2 == 0 then main else cool)
			spike(near, tip, 0.2, if frost then snow else dark)
			link(near, near:Lerp(tip, 0.7), 0.067, hot)
		end
	end
	if kind == "wyvern" or kind == "wolf" or kind == "fox" or kind == "stag" then
		local dragon = kind == "wyvern"
		local frost = id == "GlacierWing"
		if frost then
			main, hot, dark, cool = hue("417ebf"), hue("56fdff"), hue("15254f"), hue("a0e9fb")
		end
		oval(0, 1.35, 0.2, 2.1, 2.08, 3.54, main)
		oval(0, 1.39, -0.74, 1.93, 2.28, 1.68, cool)
		oval(0, 2.5, -1.26, 2.35, 1.96, 2, main)
		oval(0, 2.15, -2.16, 1.46, 0.86, 1.22, cool)
		oval(0, 2.26, -2.72, 0.68, 0.39, 0.32, dark)
		face(2.75, -2.1, 1.86, hot)
		gem(0, 3.13, -2.06, 0.36, 0.25, trim)
		for _, s in { -1, 1 } do
			for _, z in { -1, 1 } do
				oval(0.82 * s, 0.99, z, 0.85, 1.55, 1.04, main, -s * 0.2)
				oval(0.92 * s, 0.39, z - 0.18, 0.86, 0.63, 1.13, dark)
				for k = -1, 1 do
					spike(vec(0.9 * s + k * 0.21, 0.48, z - 0.6), vec(0.92 * s + k * 0.22, 0.24, z - 1.04), 0.19, snow)
				end
			end
			spike(vec(0.71 * s, 3, -1.24), vec(1.37 * s, 4.2, -0.54), 0.66, dark)
			spike(vec(0.76 * s, 3.24, -1.55), vec(1.25 * s, 4, -0.79), 0.39, hot)
			for n = 1, 3 do
				spike(
					vec(0.93 * s, 3 - 0.35 * n, -1.32),
					vec((1.94 - 0.16 * n) * s, 3.62 - 0.58 * n, -0.99),
					0.58,
					if n == 2 then hot else cool
				)
			end
			if dragon then
				wing(s, 0.7, 1.95, 0.42, frost)
			elseif kind == "stag" then
				link(vec(0.6 * s, 3, -1.2), vec(1.7 * s, 4.33, -0.77), 0.2, trim)
				for k = 1, 3 do
					spike(
						vec((0.67 + 0.29 * k) * s, 3 + 0.36 * k, -1),
						vec((0.58 + 0.33 * k) * s, 4.09 + 0.4 * k, -0.8),
						0.19,
						snow
					)
				end
			end
		end
		if dragon then
			for i = 0, 4 do
				spike(
					vec(0, 2.15, i * 0.52),
					vec(0, 3.23 - 0.13 * i, i * 0.52 + 0.38),
					0.49,
					if i % 2 == 0 then hot else trim
				)
			end
			link(vec(0, 1.2, 1.5), vec(1.09, 0.92, 3.12), 0.55, main)
			spike(vec(1.09, 0.92, 3.12), vec(2.51, 1.62, 3.54), 0.64, hot)
			if frost then
				ring(2.7, 0.95, 1.76, 0.11, trim)
			end
		else
			for n = 1, if kind == "fox" then 5 else 1 do
				local x = if kind == "fox" then n - 3 else 1
				local b = vec(x * 1.1, 3.64 - math.abs(x) * 0.29, 2.33)
				local a = vec(0, 1.58, 1.39)
				spike(a, b, 1.03, main)
				spike(a:Lerp(b, 0.6), b + vec(0, 0.27, 0.15), 0.62, hot)
			end
		end
	elseif kind == "tree" then
		for k = 0, 3 do
			for n = 0, 7 do
				local a = n * math.pi / 4 + k * 0.34
				local x, z = math.sin(a), math.cos(a)
				local d = 2.24 - 0.4 * k
				spike(
					vec(0.32 * x, 2.2 + k, 0.32 * z),
					vec(x * d, 0.48 + 1.14 * k, z * d),
					1.16 - 0.11 * k,
					if (n + k) % 2 == 0 then main else hue("125055")
				)
				if n % 2 == 0 then
					oval(x * d, 0.58 + 1.14 * k, z * d, 0.38, 0.38, 0.38, if k % 2 == 0 then hot else hue("ff3356"))
				end
			end
		end
		gem(0, 5.51, 0, 1.03, 0.6, hot)
		face(2.52, -1.49, 2.25, trim)
	elseif kind == "horns" or kind == "golem" then
		local demon = kind == "horns"
		if demon then
			main, dark, hot, cool = hue("522135"), hue("190f26"), hue("ff583e"), hue("a64952")
		end
		oval(0, 2.25, 0.04, 3.52, 3.75, 2.31, main)
		oval(0, 3.64, -0.39, 2.39, 2.15, 2, dark)
		oval(0, 3.19, -1.16, 1.64, 0.77, 0.91, cool)
		face(3.87, -1.34, 2, hot)
		for _, s in { -1, 1 } do
			oval(1.78 * s, 2.82, -0.24, 1.74, 1.97, 1.83, main, -s * 0.5)
			oval(2.47 * s, 1.81, -0.77, 1.35, 1.87, 1.44, dark, -s * 0.38)
			oval(0.81 * s, 0.59, 0.19, 1.43, 1.28, 1.84, dark)
			for k = 0, 2 do
				spike(vec((2.12 + k * 0.33) * s, 1.6, -1.26), vec((2.01 + k * 0.34) * s, 0.69, -1.83), 0.23, trim)
				spike(
					vec((1.48 + k * 0.38) * s, 3.38 - k * 0.28, -0.35),
					vec((1.81 + k * 0.53) * s, 4.49 - k * 0.43, -0.41),
					0.52,
					cool
				)
			end
			if demon then
				local from = vec(0.78 * s, 4, -0.52)
				for j = 1, 8 do
					local a = j * math.pi / 10
					local to =
						vec(s * (0.86 + 1.45 * math.sin(a)), 4.01 + 2.25 * (1 - math.cos(a)) * 0.57, -0.44 + j * 0.08)
					link(from, to, 0.78 - j * 0.077, if j % 3 == 0 then trim else dark)
					from = to
				end
				spike(from, from + vec(-0.63 * s, 0.33, -0.19), 0.26, trim)
				spike(vec(0.54 * s, 3.14, -1.46), vec(0.71 * s, 3.72, -1.78), 0.22, snow)
				for j = 0, 3 do
					spike(
						vec((0.75 + j * 0.24) * s, 3.19, -1),
						vec((0.6 + j * 0.4) * s, 2.03 + j * 0.21, -1.33),
						0.6,
						if j % 2 == 0 then snow else trim
					)
				end
			end
		end
		gem(0, 2.21, -1.2, 0.96, 0.29, trim)
		gem(0, 2.21, -1.43, 0.68, 0.29, hot)
		if demon then
			for k = -2, 2 do
				spike(vec(k * 0.22, 3.03, -1.38), vec(k * 0.16, if k == 0 then 1.98 else 2.43, -1.67), 0.39, dark)
			end
		end
	else
		local king = kind == "regent"
		local oracle = kind == "oracle"
		if king then
			main, dark, hot, cool = hue("6836c1"), hue("180e39"), hue("ffcb45"), hue("aa77f9")
		end
		if oracle then
			main, dark, hot, cool = hue("106567"), hue("061c32"), hue("3dfcd5"), hue("99fff3")
		end
		local y = 3.35
		ring(y + 0.62, 1.25, 2.4, 0, hot)
		if oracle then
			ring(y + 0.63, 1.07, 2.76, 0.95, trim)
		end
		oval(0, 3.05, 0, 1.99, 2.84, 1.27, dark)
		oval(0, 4.79, 0, 1.92, 1.99, 1.5, main)
		oval(0, 4.62, -0.52, 1.59, 1.35, 1, dark)
		if oracle then
			gem(0, 4.72, -1, 0.52, 0.3, hot)
			oval(0, 4.75, -1.2, 0.16, 0.53, 0.14, dark)
		else
			face(4.74, -0.99, 1.64, hot)
		end
		for _, s in { -1, 1 } do
			-- Folded shoulder plates, hanging silk, claw gauntlets.
			for i = 0, 3 do
				local x = 0.69 + i * 0.35
				veil(
					vec(0.08 * s, 3.89, -0.58),
					vec((x + 0.93) * s, 4.91 - i * 0.38, 0.44),
					vec(x * s, 2.76 - i * 0.29, -0.48),
					if i % 2 == 1 then main else cool
				)
				link(
					vec(0.14 * s, 3.89, -0.62),
					vec((x + 0.93) * s, 4.91 - i * 0.38, 0.39),
					0.064,
					if i % 2 == 1 then trim else hot
				)
				spike(
					vec(0.22 * s, 2.88, 0.18 + i * 0.06),
					vec((0.52 + 0.58 * i) * s, -0.28 + 0.5 * i, 0.11 + 0.3 * i),
					0.73,
					if i % 2 == 0 then dark else main
				)
			end
			spike(vec(0.83 * s, 3.09, 0), vec(2.13 * s, 1.51, -0.47), 0.65, main)
			oval(2.06 * s, 2.15, -0.86, 0.68, 0.91, 0.68, dark)
			for n = 0, 2 do
				spike(vec((1.87 + n * 0.23) * s, 2.17, -1), vec((1.7 + n * 0.34) * s, 2.74, -1.24), 0.146, trim)
			end
			gem(2.14 * s, 3.13, -0.94, 0.39, 0.44, hot)
			spike(vec(0.73 * s, 4.63, -0.49), vec(1.24 * s, 6.11, 0.22), 0.57, trim)
			spike(vec(0.61 * s, 4.96, -0.63), vec(0.3 * s, 4.04, -0.99), 0.22, main)
			if oracle or kind == "seraph" then
				wing(s, 1.28, 3.63, 0.92, true)
			end
		end
		if king then
			for k = -3, 3 do
				local x = k * 0.275
				local from = vec(x, 5.19 + math.abs(x) * 0.25, -0.87 + x * x * 0.51)
				local to = vec(x * 1.65, if k == 0 then 6.96 else 6.64 - math.abs(k) * 0.11, -0.72 + x * x * 0.61)
				spike(from, to, 0.39, hot)
				gem(to.X, to.Y, to.Z, 0.12, 0.17, snow)
			end
		else
			gem(0, 5.64, -0.33, 0.79, 0.19, trim)
			gem(0, 5.64, -0.48, 0.53, 0.25, hot)
		end
		spike(vec(0, 2.75, -0.13), vec(0, -0.55, 0.14), 0.94, main)
		gem(0, 3.23, -0.83, 1.1, 0.37, trim)
		gem(0, 3.23, -1.03, 0.88, 0.25, dark)
		gem(0, 3.23, -1.23, 0.57, 0.29, hot)
		gem(0, 3.23, -1.42, 0.235, 0.12, snow)
		for j = 1, 4 do
			gem(0, 2.24 - 0.59 * j, -0.58, 0.33 - 0.048 * j, 0.24, hot)
		end
		if kind == "reaper" then
			link(vec(2.3, 0.5, -1), vec(2.7, 6, -1), 0.18, trim)
			veil(vec(2.64, 5.36, -1), vec(2.73, 6.41, -1), vec(4.55, 4.51, -1), hot)
		end
	end
	return rig
end

-- Some Roblox meshes stream after a ViewportFrame's first render. Give
-- the body a native 3D stand-in until its largest visible mesh is ready.
function ViewportModelCache.Guard(viewport, clone, id, grey, width)
	if not silhouettes[id] or not clone or not clone.Parent then
		return
	end
	local main, volume = nil, 0
	for _, p in clone:GetDescendants() do
		if p:IsA("MeshPart") and p.Transparency < 0.95 and p.MeshId ~= "" then
			local size = p.Size
			if size.X * size.Y * size.Z > volume then
				main, volume = p, size.X * size.Y * size.Z
			end
		end
	end
	if not main then
		return
	end
	local mesh = main.MeshId
	local loaded, finished = false, false
	local function ready()
		if loaded then
			return true
		end
		local ok, status = pcall(ContentProvider.GetAssetFetchStatus, ContentProvider, mesh)
		return ok and status == Enum.AssetFetchStatus.Success
	end
	if ready() then
		return
	end
	local host = clone.Parent
	local fallback
	local hidden = {}
	local function check()
		if finished or not viewport.Parent or not host.Parent or clone.Parent ~= host then
			return
		end
		if ready() then
			finished = true
			if fallback then
				fallback:Destroy()
				fallback = nil
				for part, alpha in hidden do
					if part.Parent then
						part.Transparency = alpha
					end
				end
			end
			clone.Parent = nil
			clone.Parent = host
		elseif not fallback then
			fallback = ViewportModelCache.Figurine(id, grey)
			local _, size = fallback:GetBoundingBox()
			fallback:ScaleTo(width / math.max(size.Magnitude, 0.01))
			local cf = fallback:GetBoundingBox()
			local origin = clone:GetBoundingBox()
			fallback:PivotTo(fallback:GetPivot() + origin.Position - cf.Position)
			for _, part in clone:GetDescendants() do
				if part:IsA("BasePart") then
					hidden[part] = part.Transparency
					part.Transparency = 1
				end
			end
			fallback.Parent = host
		end
	end
	task.delay(2, check)
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ mesh }, function(_, status)
				loaded = status == Enum.AssetFetchStatus.Success
			end)
		end)
		if ready() then
			check()
			return
		end
		for _, seconds in { 2, 4, 8 } do
			if finished or not viewport.Parent or not host.Parent then
				return
			end
			task.wait(seconds)
			check()
		end
	end)
end

function ViewportModelCache.BindPortrait(viewport, source, override)
	if typeof(viewport) == "Instance" and silhouettes[source.Name] then
		local m = viewport:FindFirstChildWhichIsA("Model")
		if m then
			local _, size = m:GetBoundingBox()
			ViewportModelCache.Guard(viewport, m, source.Name, false, size.Magnitude)
			if not override then
				return
			end
		end
	end
	local asset = override or source:GetAttribute("Portrait")
	if not asset or asset == "" then
		return
	end
	local image = Instance.new("ImageLabel")
	image.Name = "PortraitArt"
	image.BackgroundTransparency = 1
	image.ScaleType = Enum.ScaleType.Fit
	image.Image = asset
	-- A separate layer works even on devices where a viewport only draws
	-- its 3D contents. Mirror the reel's position, tint and visibility.
	for _, key in { "Size", "Position", "AnchorPoint", "Rotation", "Visible", "ZIndex", "ImageColor3" } do
		image[key] = viewport[key]
		viewport:GetPropertyChangedSignal(key):Connect(function()
			image[key] = viewport[key]
		end)
	end
	portraits[viewport] = image
	image.Parent = viewport.Parent
	viewport.Destroying:Connect(function()
		portraits[viewport] = nil
		image:Destroy()
	end)
	local function refresh()
		local useArt = image.IsLoaded
		image.ImageTransparency = if useArt then 0 else 1
		viewport.ImageTransparency = if useArt then 1 else 0
	end
	image:GetPropertyChangedSignal("IsLoaded"):Connect(refresh)
	refresh()
end

return ViewportModelCache
