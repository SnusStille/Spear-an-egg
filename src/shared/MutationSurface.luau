local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")

local MutationSurface = {}
local textures = {
	astral = "rbxassetid://98758151335978",
	stars = "rbxassetid://110213666529007",
	void = "rbxassetid://128716215108073",
	veins = "rbxassetid://110462170428156",
	light = "rbxassetid://86964568685150",
	sparkle = "rbxassetid://72289778257416",
	oil = "rbxassetid://71799355501725",
	rainbow = "rbxassetid://111262702930958",
}

local white = Color3.new(1, 1, 1)

local looks = {
	Astral = {
		{ id = "astral", a = 0.74, k = 0.95, u = 0.012, v = 0.026 },
		{ id = "stars", a = 1, k = 0.7, u = -0.018, v = 0.045 },
	},
	Void = {
		{ id = "void", a = 0.72, k = 0.9, u = 0.01, v = -0.036 },
		{ id = "veins", a = 1, k = 0.75, u = -0.026, v = -0.07 },
	},
	Golden = {
		{ id = "light", a = 1, k = 0.85, u = 0.026, v = 0.045, c = Color3.fromRGB(255, 240, 176) },
		{ id = "sparkle", a = 1, k = 0.6, u = -0.013, v = 0.024, c = Color3.fromRGB(255, 250, 224) },
	},
	Chrome = {
		{ id = "oil", a = 0.72, k = 0.9, u = 0.017, v = 0.038 },
		{ id = "light", a = 0.62, k = 0.7, u = -0.026, v = -0.042 },
		{ id = "sparkle", a = 1, k = 0.6, u = 0.013, v = 0.024 },
	},
	Rainbow = {
		{ id = "rainbow", a = 0.8, k = 1, u = 0.01, v = 0.058, cap = 0.5 },
		{ id = "light", a = 0.42, k = 0.8, u = -0.026, v = 0.042 },
		{ id = "sparkle", a = 0.9, k = 0.6, u = 0.013, v = -0.024 },
	},
}
MutationSurface.Looks = looks
MutationSurface.VIS_CHECK = 0.25
function MutationSurface.Supports(key: string?): boolean
	return key ~= nil and looks[key] ~= nil
end

local set = {}
function MutationSurface.Warm(key: string)
	local look = looks[key]
	if not look or set[key] then return end
	set[key] = true
	local textures2 = {}
	for _, v in ipairs(look) do
		table.insert(textures2, textures[v.id])
	end
	task.spawn(function() pcall(function() ContentProvider:PreloadAsync(textures2) end) end)
end

local stateSet = {}
local connection
local dbg_Active = 0

local function gapOf(key): number
	local body = key.body
	local maxValue = 0
	for _, layer in ipairs(key.layers) do
		maxValue = math.max(maxValue, math.sqrt(layer.l.u * layer.l.u + layer.l.v * layer.l.v) * layer.s)
	end
	if maxValue <= 0 then return 1 end
	local ratio
	local viewportFrame = body:FindFirstAncestorWhichIsA("ViewportFrame")
	if viewportFrame then
		ratio = math.max(viewportFrame.AbsoluteSize.X, viewportFrame.AbsoluteSize.Y)
			/ math.max(1, key.size.X, key.size.Y, key.size.Z)
	else
		local currentCamera = workspace.CurrentCamera
		if not currentCamera then return 0.2 end
		local clamped = math.max(
			4,
			(body.Position - currentCamera.CFrame.Position).Magnitude - key.size.Magnitude * 0.35
		)
		ratio = currentCamera.ViewportSize.Y / 2 / math.tan(math.rad(currentCamera.FieldOfView) / 2) / clamped
	end
	return math.clamp(0.95 / (maxValue * ratio), 1 / 30, 0.5)
end
local function visible(body): boolean
	local viewportFrame = body:FindFirstAncestorWhichIsA("ViewportFrame")
	if viewportFrame then
		local guiObject = viewportFrame
		while guiObject and guiObject:IsA("GuiObject") do
			if not guiObject.Visible then return false end
			guiObject = guiObject.Parent
		end
		local layerCollector = viewportFrame:FindFirstAncestorWhichIsA("LayerCollector")
		return layerCollector == nil or layerCollector.Enabled ~= false
	end
	local currentCamera = workspace.CurrentCamera
	if not currentCamera or not body:IsDescendantOf(workspace) then return false end
	local viewportPoint, onScreen = currentCamera:WorldToViewportPoint(body.Position)
	if onScreen then return true end
	if viewportPoint.Z <= 0 then
		return (body.Position - currentCamera.CFrame.Position).Magnitude < body.Size.Magnitude
	end
	local viewportSize = currentCamera.ViewportSize
	local product = math.max(body.Size.X, body.Size.Y, body.Size.Z) / math.max(viewportPoint.Z, 1) * viewportSize.Y
	return viewportPoint.X > -product
		and viewportPoint.X < viewportSize.X + product
		and viewportPoint.Y > -product
		and viewportPoint.Y < viewportSize.Y + product
end
local function alphas(p)
	local remaining = 1 - p.bt
	for _, layer in ipairs(p.layers) do
		for _, v in ipairs(layer.t) do
			local face = v.Face
			local v2
			if layer.l.cap and (face == Enum.NormalId.Top or face == Enum.NormalId.Bottom) then
				v2 = layer.l.cap
			else
				v2 = layer.l.a
			end
			v.Transparency = 1 - v2 * remaining
		end
	end
end
local function resize(state)
	state.size = state.body.Size
	local max = math.max(state.size.X, state.size.Y, state.size.Z)
	for _, layer in ipairs(state.layers) do
		layer.s = math.max(0.5, max * layer.l.k)
		for _, v in ipairs(layer.t) do
			v.StudsPerTileU, v.StudsPerTileV = layer.s, layer.s
		end
	end
end
local function stop(state)
	if not state.alive then return end
	state.alive = false
	stateSet[state] = nil
	dbg_Active -= 1
	script:SetAttribute("Dbg_Active", dbg_Active)
	for _, layer in ipairs(state.layers) do
		for _, instance in ipairs(layer.t) do
			instance:Destroy()
		end
	end
end
local keys = {}

local currentFoundKey
local endTime = 0
local sum = 1 / 60
local flag = false
local function distance(p)
	local currentCamera = workspace.CurrentCamera
	return if currentCamera then (p.body.Position - currentCamera.CFrame.Position).Magnitude else 1_000_000_000
end
local function pick()
	local foundKey
	local minValue = 42
	for k in pairs(stateSet) do
		if k.light and k.shown and k.body.Parent then
			local difference = distance(k) - (k == currentFoundKey and 6 or 0)
			if difference < minValue then
				foundKey = k
				minValue = difference
			end
		end
	end
	currentFoundKey = foundKey
end
local function step(dt: number)
	local now = os.clock()
	local renderStepped = false
	sum += (math.min(dt, 0.1) - sum) * 0.03
	if flag then
		flag = sum > 1 / 36
	else
		flag = sum > 1 / 28
	end
	if now >= endTime then
		endTime = now + 0.3
		pick()
	end
	table.clear(keys)
	for key in pairs(stateSet) do
		local body = key.body
		if not body.Parent then
			stop(key)
		else
			renderStepped = true
			if now >= key.next then
				key.next = now + MutationSurface.VIS_CHECK
				key.shown = visible(body)
				if key.shown then key.gap = gapOf(key) end
			end
			if key.shown then
				if body.Size ~= key.size then resize(key) end
				local bt = math.max(body.Transparency, body.LocalTransparencyModifier)
				if bt ~= key.bt then
					key.bt = bt
					alphas(key)
				end
				if flag or key.light and key ~= currentFoundKey then
					key.last = now
				elseif now - key.last >= key.gap - 0.004 then
					table.insert(keys, key)
				end
			end
		end
	end
	if #keys > 2 then
		table.sort(keys, function(a, b) return (now - a.last) / a.gap > (now - b.last) / b.gap end)
	end
	for i = 1, math.min(2, #keys) do
		local key = keys[i]
		key.clock += math.min(now - key.last, 0.6)
		key.last = now
		for _, layer in ipairs(key.layers) do
			local offsetStudsU = key.clock * layer.l.u % 1 * layer.s
			local offsetStudsV = key.clock * layer.l.v % 1 * layer.s
			for _, v in ipairs(layer.t) do
				v.OffsetStudsU = offsetStudsU
				v.OffsetStudsV = offsetStudsV
			end
		end
	end
	if not renderStepped and connection then
		connection:Disconnect()
		connection = nil
	end
end

function MutationSurface.Start(body, key: string, flag: boolean?)
	local look = looks[key]
	local v = { alive = false, Stop = function() end }
	if not look then return v end
	MutationSurface.Warm(key)
	local state = {
		body = body,
		layers = {},
		size = Vector3.zero,
		bt = -1,
		next = 0,
		shown = true,
		alive = true,
		light = flag == true,
		last = os.clock(),
		gap = 1 / 30,
		clock = os.clock() % 600,
	}
	for zIndex, v2 in ipairs(look) do
		if flag and zIndex > 2 then
			break
		end
		local layer = { l = v2, t = {}, s = 1 }
		for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
			local mutationSurface = Instance.new("Texture")
			mutationSurface.Name = "MutationSurface"
			local texture = textures[v2.id]
			local c = v2.c or white
			mutationSurface.Face = face
			mutationSurface.Texture = texture
			mutationSurface.Color3 = c
			mutationSurface.ZIndex = zIndex
			mutationSurface.Transparency = 1
			mutationSurface:SetAttribute("VMShell", true)
			table.insert(layer.t, mutationSurface)
		end
		table.insert(state.layers, layer)
	end
	resize(state)
	for _, layer in ipairs(state.layers) do
		for _, v2 in ipairs(layer.t) do
			v2.OffsetStudsU = state.clock * layer.l.u % 1 * layer.s
			v2.OffsetStudsV = state.clock * layer.l.v % 1 * layer.s
		end
	end
	state.bt = math.max(body.Transparency, body.LocalTransparencyModifier)
	alphas(state)
	for _, layer in ipairs(state.layers) do
		for _, v2 in ipairs(layer.t) do
			v2.Parent = body
		end
	end
	stateSet[state] = true
	dbg_Active += 1
	script:SetAttribute("Dbg_Active", dbg_Active)
	connection = connection or RunService.RenderStepped:Connect(step)
	v.alive = true
	function v.Stop()
		v.alive = false
		stop(state)
	end
	return v
end
function MutationSurface.Count()
	return dbg_Active
end

return MutationSurface