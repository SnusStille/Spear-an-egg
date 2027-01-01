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
function ViewportModelCache.Figurine(id, grey)
	local spec = silhouettes[id]
	if not spec then
		return
	end
	local kind = spec[1]
	local body, glint = Color3.fromHex(spec[2]), Color3.fromHex(spec[3])
	local shadow, ice = body:Lerp(Color3.new(), 0.53), Color3.fromRGB(248, 250, 255)
	local rig = Instance.new("Model")
	rig.Name = id
	local function brick(x, y, z, w, h, d, c, roll, wedge)
		local part = Instance.new(if wedge then "WedgePart" else "Part")
		part.Size = Vector3.new(w, h, d)
		part.CFrame = CFrame.new(x, y, z) * CFrame.Angles(0, 0, roll or 0)
		local l = 0.23 + 0.64 * (0.22 * c.R + 0.68 * c.G + 0.1 * c.B)
		part.Color = if grey then Color3.new(l, l, l) else c
		part.Material = if c == glint and not grey then Enum.Material.Neon else Enum.Material.SmoothPlastic
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		part.Parent = rig
	end
	local beast = kind == "wolf" or kind == "wyvern" or kind == "fox" or kind == "stag"
	local mage = table.find({ "oracle", "regent", "watcher", "seraph", "reaper" }, kind)
	if kind == "tree" then
		brick(0, 0, 0, 1.3, 4, 1.3, shadow)
		for n = 1, 4 do
			local r = 4.8 - 0.84 * n
			brick(0, n - 2, 0, r, 1.23, r, body)
			for s = -1, 1, 2 do
				brick(s * r * 0.38, n - 2.25, -r * 0.51, 0.42, 0.42, 0.42, glint, 0.78)
			end
		end
		brick(0, 3, 0, 0.91, 0.91, 0.46, glint, 0.78)
		brick(0, 0.01, -1.7, 1.2, 0.37, 0.31, glint)
		return rig
	end
	local y, z = if beast then 1.15 else 2, if beast then -1.6 else -0.22
	brick(0, 0, 0, if beast then 1.85 else 2.4, 2, if beast then 3.2 else 1.45, body)
	brick(0, y, z, 2.1, 1.7, 1.7, body)
	brick(0, y - 0.26, z - 0.89, 1.91, 0.73, 0.2, shadow)
	brick(0, 0.09, if beast then -1.77 else -0.88, 0.77, 0.77, 0.28, glint, 0.785)
	if beast then
		brick(0, y - 0.45, z - 1.11, 1.1, 0.62, 0.86, ice)
		brick(0, y - 0.28, z - 1.57, 0.5, 0.36, 0.25, shadow)
		for n = 1, 5 do
			brick(0.14 * n, 0.21 * n, 1.32 + n * 0.5, 0.68, 0.74, 0.72, if n > 3 then glint else body, 0.22)
		end
	end
	for s = -1, 1, 2 do
		brick(s * 0.49, y - 0.16, z - 1.02, 0.36, 0.27, 0.12, glint, s * 0.23)
		brick(s * 0.74, y + 0.98, z, 0.55, 0.92, 0.6, glint, -s * 0.29, true)
		if kind == "stag" or kind == "horns" or kind == "golem" then
			brick(s * 1.24, y + 1.25, z, 0.29, 1.92, 0.28, glint, -s * 0.78)
			brick(s * 1.72, y + 2.03, z, 0.29, 0.9, 0.28, ice)
			brick(s * 1.19, y + 1.69, z, 0.27, 0.9, 0.25, ice, s * 0.22)
		end
		if beast then
			for r = -1, 1, 2 do
				brick(s * 0.63, -1.28, r * 1.18, 0.68, 1.36, 0.74, body)
				brick(s * 0.63, -1.85, r * 1.18 - 0.13, 0.75, 0.45, 0.96, shadow)
			end
		else
			brick(s * 1.55, 0.14, 0, 0.8, 2.3, 0.96, shadow, s * 0.14)
			brick(s * 1.47, 0.97, 0, 1.29, 0.82, 1.53, body, -s * 0.34)
			brick(s * 1.67, -0.74, 0, 0.87, 0.24, 1, glint)
			brick(s * 0.69, -1.75, 0, 1, 2, 1.16, shadow)
			brick(s * 0.69, -2.62, -0.13, 1.1, 0.5, 1.54, body)
		end
		if kind == "wyvern" or kind == "fox" or kind == "seraph" then
			for n = 0, 4 do
				brick(
					s * (1.55 + n * 0.5),
					0.3 + n * 0.39,
					0.51,
					0.73,
					1.67,
					1.7,
					if n % 2 == 1 then glint else body,
					-s * 0.56,
					true
				)
				brick(s * (1.54 + n * 0.5), 1 + n * 0.39, 0.51, 0.84, 0.21, 1.7, glint, s * 0.55)
			end
		end
	end
	if mage then
		for n = -2, 2 do
			brick(n * 0.57, 3.33 - 0.13 * math.abs(n), -0.1, 0.28, 1.14, 0.36, glint, -n * 0.24)
		end
		for n = 1, 16 do
			local a = n * math.pi / 8
			brick(
				math.cos(a) * 2.5,
				1.29 + math.sin(a) * 2.5,
				1.17,
				0.23,
				1,
				0.28,
				if n % 2 == 0 then glint else shadow,
				a
			)
		end
		if kind == "reaper" then
			brick(2.42, 0.4, -0.78, 0.21, 6, 0.24, glint, -0.16)
			brick(3.41, 3, -0.78, 2.2, 0.59, 0.65, ice, -0.2)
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
	local function ready()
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
		if not viewport.Parent or not host.Parent or clone.Parent ~= host then
			return
		end
		if ready() then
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
			fallback:PivotTo(fallback:GetPivot() - cf.Position)
			for _, part in clone:GetDescendants() do
				if part:IsA("BasePart") then
					hidden[part] = part.Transparency
					part.Transparency = 1
				end
			end
			fallback.Parent = host
		end
	end
	task.delay(0.25, check)
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ mesh })
		end)
		check()
	end)
end

function ViewportModelCache.BindPortrait(viewport, source, override)
	if typeof(viewport) == "Instance" and silhouettes[source.Name] then
		local m = viewport:FindFirstChildWhichIsA("Model")
		if m then
			local _, size = m:GetBoundingBox()
			ViewportModelCache.Guard(viewport, m, source.Name, false, size.Magnitude)
		end
	end
	-- The catalogue painting is a fallback. Show the real winter rig
	-- when its body loads so the counter, reveal and backpack match.
	local winterBody
	if not override and source:GetAttribute("WinterRelic") == true then
		local largest = 0
		for _, part in source:GetDescendants() do
			if part:IsA("MeshPart") and part.Transparency < .95 and part.MeshId ~= "" then
				local size = part.Size
				local volume = size.X * size.Y * size.Z
				if volume > largest then largest, winterBody = volume, part.MeshId end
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
		if winterBody and viewport:FindFirstChildWhichIsA("Model") then
			local ok, status = pcall(ContentProvider.GetAssetFetchStatus, ContentProvider, winterBody)
			if ok and status == Enum.AssetFetchStatus.Success then useArt = false end
		end
		image.ImageTransparency = if useArt then 0 else 1
		viewport.ImageTransparency = if useArt then 1 else 0
	end
	if winterBody then
		task.spawn(function()
			pcall(function() ContentProvider:PreloadAsync({ winterBody }) end)
			if viewport.Parent and image.Parent then refresh() end
		end)
	end
	image:GetPropertyChangedSignal("IsLoaded"):Connect(refresh)
	refresh()
end

return ViewportModelCache
