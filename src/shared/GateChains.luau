local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local newVector3 = Vector3.new
local newCFrame = CFrame.new
local Angles = CFrame.Angles
local noise = math.noise
local fromRGB = Color3.fromRGB
local sin, exp, clamp = math.sin, math.exp, math.clamp
local GateChains = { sets = {}, pull = 0, pullTo = 0, t = 0, broken = {} }
local function id(p)
	return "rbxassetid://" .. p
end
local images = {
	ring = id(71225309529710),
	star = id(71330619945850),
	lock = id(106441795482913),
	gem = id(123719618026044),
	chain = id(129992439960537),
	glow = "rbxassetid://112127736032554",
	flow = "rbxassetid://93008768696159",
}
local color = fromRGB(172, 84, 255)
local result = fromRGB(226, 178, 255)
local result2 = fromRGB(255, 196, 70)
local result3 = fromRGB(255, 242, 206)

local list = {
	{ "big", 6.5, 17.6, 1, 1.4, 11.4, 1.7, 0.25 }, { "big", -6.5, 17.6, 1, -1.4, 11.4, 1.7, 0.25 },
	{ "big", 6.6, 2, 1.2, 1.4, 8.4, 1.7, -0.2 }, { "big", -6.6, 2, 1.2, -1.4, 8.4, 1.7, -0.2 },
	{ "last", 7.2, 10.4, 1.5, 4.3, 9.9, 2.2, 0.3 }, { "last", -7.2, 10.4, 1.5, -4.3, 9.9, 2.2, 0.3 },
}
local success, result4 = pcall(function()
	return require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RealmGate"))
end)
local done = false
local function load()
	if done then return end
	done = true
	task.spawn(function()
		local imageLabels = {}
		for _, image in pairs(images) do
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.Image = image
			table.insert(imageLabels, imageLabel)
		end
		pcall(function() ContentProvider:PreloadAsync(imageLabels) end)
		for _, imageLabel in ipairs(imageLabels) do
			imageLabel:Destroy()
		end
	end)
end

local function card(parent, name, y, image, options)
	local part = Instance.new("Part")
	local size = newVector3(y * (options.half and 0.5 or 1), y, 0.05)
	part.Name = name
	part.Size = size
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	local surfaceGui = Instance.new("SurfaceGui")
	local front = Enum.NormalId.Front
	local b = options.b or 1.6
	local pixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud
	local z = options.z or 0
	surfaceGui.Face = front
	surfaceGui.LightInfluence = 0
	surfaceGui.Brightness = b
	surfaceGui.SizingMode = pixelsPerStud
	surfaceGui.PixelsPerStud = 56
	surfaceGui.ZOffset = z
	surfaceGui.MaxDistance = 260
	surfaceGui.Parent = part
	local imageLabel = Instance.new("ImageLabel")
	local udim = UDim2.fromScale(1, 1)
	local c = options.c or Color3.new(1, 1, 1)
	local a = options.a or 0
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = udim
	imageLabel.Image = image
	imageLabel.ImageColor3 = c
	imageLabel.ImageTransparency = a
	if options.half then
		imageLabel.ImageRectSize, imageLabel.ImageRectOffset = Vector2.new(512, 1024), Vector2.new(if options.half < 0 then 0 else 512, 0)
	end
	imageLabel.Parent = surfaceGui
	part.Parent = parent
	return { p = part, i = imageLabel, g = surfaceGui, a = options.a or 0 }
end

local function rope(parent, sags)
	local state = {
		from = newVector3(sags[2], sags[3], -sags[4]),
		to = newVector3(sags[5], sags[6], -sags[7]),
		sag = sags[8],
		a0 = Instance.new("Attachment"),
		a1 = Instance.new("Attachment"),
		id = #parent:GetChildren(),
	}
	local a0, a1 = state.a0, state.a1
	a0.Parent = parent
	a1.Parent = parent
	local function beam(texture, width0, width1, textureLength, textureSpeed, p, brightness, transparency, zOffset)
		local beam2 = Instance.new("Beam")
		local a0 = state.a0
		local a1 = state.a1
		local wrap = Enum.TextureMode.Wrap
		beam2.Attachment0 = a0
		beam2.Attachment1 = a1
		beam2.Texture = texture
		beam2.Width0 = width0
		beam2.Width1 = width1
		beam2.TextureMode = wrap
		beam2.TextureLength = textureLength
		beam2.TextureSpeed = textureSpeed
		local colorSequence = ColorSequence.new(p)
		beam2.FaceCamera = true
		beam2.Segments = 14
		beam2.LightEmission = 0.75
		beam2.LightInfluence = 0
		beam2.Brightness = brightness
		beam2.Color = colorSequence
		beam2.Transparency = transparency
		beam2.ZOffset = zOffset
		beam2.Parent = parent
		return beam2
	end
	state.glow = beam(images.flow, 1.5, 2.1, 5, 0.5, color, 1.5, NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.75),
		NumberSequenceKeypoint.new(0.2, 0.35),
		NumberSequenceKeypoint.new(0.8, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	}), 0)
	state.link = beam(images.chain, 0.95, 0.95, 3.8, 0.07, result, 2.6, NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(0.12, 0),
		NumberSequenceKeypoint.new(0.9, 0),
		NumberSequenceKeypoint.new(1, 0.5),
	}), 0.1)
	return state
end
local function hang(rope2, p, alpha)
	local from, to = rope2.from, rope2.to
	local distance = (to - from).Magnitude
	local pull = clamp(GateChains.pull, 0, 1)
	to += newVector3(
		noise(GateChains.t * 0.8, rope2.id, 1) * 0.1 + noise(GateChains.t * 21, rope2.id, 3) * p,
		noise(GateChains.t * 0.7, rope2.id, 6) * 0.12 + noise(GateChains.t * 24, rope2.id, 5) * p,
		0
	)
	local v = newVector3(0, -rope2.sag * 1.33 * (1 - pull * 0.85), 0)
		+ newVector3(0, noise(GateChains.t * 27, rope2.id, 8), noise(GateChains.t * 25, rope2.id, 9)) * p * 1.6
	if alpha > 0 then
		to = to:Lerp(from, alpha)
			+ newVector3(0, sin(alpha * 9 + rope2.id) * 1.6 * alpha * (1 - alpha) * 2, -3 * alpha * (1 - alpha))
		v += newVector3(0, sin(alpha * 14) * 1.5, -1.2) * (1 - alpha)
	end
	local v2 = (to - from) / 3
	local sum, sum2 = from + v2 + v, to - v2 + v
	local difference, difference2 = sum - from, to - sum2
	rope2.a0.CFrame = CFrame.fromMatrix(from, difference.Unit, difference.Unit:Cross(Vector3.zAxis).Unit)
	rope2.a1.CFrame = CFrame.fromMatrix(to, difference2.Unit, difference2.Unit:Cross(Vector3.zAxis).Unit)
	rope2.link.CurveSize0, rope2.link.CurveSize1, rope2.glow.CurveSize0, rope2.glow.CurveSize1 = difference.Magnitude, difference2.Magnitude, difference.Magnitude, difference2.Magnitude
	local width = (pull * 0.25 + 1) * 0.95 * (1 - alpha * 0.7)
	local link = rope2.link
	local ropeLink = rope2.link
	link.Width0 = width
	ropeLink.Width1 = width
	return distance
end
local function worlds(set)
	local count = 0
	for i, gem in ipairs(set.gems) do
		local has = success and result4.Has(i) or false
		if has then count += 1 end
		gem.on = has
		gem.i.Visible = has
	end
	set.n = count
end
function GateChains.Ensure(instance, items)
	if not instance or not instance.Parent then return end
	load()
	local pivot = instance:GetPivot()
	for k, item in pairs(items) do
		local set = GateChains.sets[k]
		if item and not set and not GateChains.broken[k] then
			local folder = Instance.new("Folder")
			folder.Name = "GateChain_" .. k
			local set2 = { folder = folder, ropes = {}, cards = {}, base = pivot }
			local hold = Instance.new("Part")
			hold.Name, hold.Size, hold.Transparency = "Hold", Vector3.one, 1
			hold.Anchored = true
			hold.CanCollide = false
			hold.CanQuery = false
			hold.CanTouch = false
			hold.CastShadow = false
			hold.CFrame = pivot
			hold.Parent = folder
			set2.host = hold
			for _, sags in ipairs(list) do
				if sags[1] == k then table.insert(set2.ropes, rope(hold, sags)) end
			end
			if k == "last" then
				set2.dark = card(folder, "Dark", 11, images.glow, { c = fromRGB(22, 4, 44), a = 0.12, b = 1 })
				set2.star = card(folder, "Star", 7.7, images.star, { a = 0.3, b = 1.5 })
				set2.ring = card(folder, "Ring", 9.9, images.ring, { a = 0, b = 1.55 })
				set2.lock = card(folder, "Lock", 6.3, images.lock, { a = 0, b = 1.8 })
				set2.gems = {}
				for i = 1, 16 do
					local v = math.rad(-90) + 2 * math.pi * (i - 1) / 16
					local imageLabel = Instance.new("ImageLabel")
					imageLabel.Name = "World" .. i
					local gem = images.gem
					local vector2 = Vector2.new(0.5, 0.5)
					local udim = UDim2.fromScale(0.135, 0.135)
					imageLabel.BackgroundTransparency = 1
					imageLabel.Image = gem
					imageLabel.AnchorPoint = vector2
					imageLabel.Size = udim
					imageLabel.ZIndex = 3
					imageLabel.Position, imageLabel.Rotation, imageLabel.Visible = UDim2.fromScale(
						math.cos(v) * 0.3836 + 0.5,
						sin(v) * 0.3836 + 0.5
					), math.deg(v) + 90, false
					imageLabel.ImageColor3 = fromRGB(255, 176, 44)
					imageLabel.Parent = set2.ring.g
					set2.gems[i] = { i = imageLabel, on = false }
				end
				local pointLight = Instance.new("PointLight")
				pointLight.Color, pointLight.Range, pointLight.Brightness, pointLight.Shadows = color, 14, 1.4, false
				pointLight.Parent = set2.lock.p
				set2.light = pointLight
				worlds(set2)
			end
			folder.Parent = Workspace:FindFirstChild("Effects") or Workspace
			GateChains.sets[k] = set2
		elseif not item and set and not set.flying then
			set.folder:Destroy()
			GateChains.sets[k] = nil
		end
	end
end
function GateChains.Pull(pullTo)
	GateChains.pullTo = pullTo
end
function GateChains.Clear()
	for k, set in pairs(GateChains.sets) do
		set.folder:Destroy()
		GateChains.sets[k] = nil
	end
end
function GateChains.Has(key): boolean
	return GateChains.sets[key] ~= nil and not GateChains.sets[key].flying
end
function GateChains.Reset()
	table.clear(GateChains.broken)
end
function GateChains.Break(key, hard)
	GateChains.broken[key] = true
	local set = GateChains.sets[key]
	if not set or set.flying then return end
	set.flying, set.hard = 0, hard or 1
	local success, result5 = pcall(function()
		return require(ReplicatedStorage.Shared:WaitForChild("FxKit", 1))
	end)
	if success and result5 then
		pcall(function()
			local position = set.base * Vector3.new(0, 9.9, -2.4)
			for _, rope2 in ipairs(set.ropes) do
				result5.Burst(set.folder.Parent, newCFrame(set.base * rope2.to), {
					{ "spark", 14, { s = 1.2 } },
					{ "streak", 8, { s = 1.2 } },
				}, { c = color, l = result })
			end
			if set.lock then
				result5.Burst(set.folder.Parent, newCFrame(position), {
					{ "glass", 34, { s = 1.5, sp = 1.3 } },
					{ "glint", 14, { s = 1.3, sp = 18, c = result2, l = result3 } },
					{ "spark", 40, { s = 1.2, c = result2, l = result3, sp = 1.4 } },
					{ "wisp", 5, { s = 1.2, sp = 1.6 } },
				}, { c = color, l = result }, { size = Vector3.new(3, 5, 5) })
			end
		end)
	end
	if set.lock then
		set.halves = {}
		for _, v in ipairs({ { "ring", 9.9, images.ring, 1.9 }, { "lock", 6.3, images.lock, 2.4 } }) do
			local entry = set[v[1]]
			local cframe = entry.p.CFrame
			entry.p:Destroy()
			for _, v2 in ipairs({ -1, 1 }) do
				local halve = card(set.folder, v[1] .. v2, v[2], v[3], { half = v2, b = v[4] })

				halve.cf = cframe * newCFrame(-v2 * v[2] / 4, 0, 0)
				halve.h = v2
				halve.z = if v[1] == "lock" then 1.25 else 0.85
				halve.p.CFrame = halve.cf
				table.insert(set.halves, halve)
			end
		end
	end
end
local sum = 0
function GateChains.Step(p, value: number?, value2: number?, value3: number?)
	GateChains.t += p
	local t = GateChains.t
	value = value or 0
	value2 = value2 or 0
	value3 = value3 or 0
	GateChains.pull += (math.max(GateChains.pullTo, value2) - GateChains.pull) * (1 - exp(-p * 9))
	sum += p
	for k, set in pairs(GateChains.sets) do
		if set.flying then
			set.flying += p
			local flying = set.flying
			for _, rope2 in ipairs(set.ropes) do
				local scaledFlying = clamp(flying / 0.34, 0, 1)
				hang(rope2, 0.3, 1 - (1 - scaledFlying) ^ 2)
				if scaledFlying >= 1 then rope2.link.Enabled, rope2.glow.Enabled = false, false end
			end
			if set.halves then
				local parts = {}
				local cframes = {}
				local remaining = 1 - exp(-4.2 * flying)
				for i, halve in ipairs(set.halves) do
					parts[i], cframes[i] = halve.p, halve.cf * newCFrame(
						-halve.h * 4.6 * remaining * halve.z * set.hard,
						(remaining * 0.9 - 3.2 * flying * flying) * halve.z,
						remaining * -5.5 * halve.z
					) * Angles(remaining * -0.5, halve.h * 1.5 * remaining, halve.h * 0.9 * remaining * halve.z)
					halve.i.ImageTransparency = clamp((flying - 0.55) / 0.55, 0, 1)
					halve.g.Brightness = exp(-flying * 9) * 5 + 1.6
				end
				Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
				set.star.p.Size = newVector3(remaining * 10 + 7.7, remaining * 10 + 7.7, 0.05)
				set.star.i.ImageTransparency = clamp(0.1 + flying / 0.4, 0, 1)
				set.dark.i.ImageTransparency = clamp(0.12 + flying / 0.25, 0, 1)
			end
			if flying > 1.15 then
				set.folder:Destroy()
				GateChains.sets[k] = nil
			end
		elseif sum > 1 / 45 then
			local sum2 = 0.02 + 0.07 * value + 0.2 * value3 + 0.05 * value2 + clamp(GateChains.pull, 0, 1) * 0.1
			for _, rope2 in ipairs(set.ropes) do
				hang(rope2, sum2, 0)
				rope2.link.Brightness = 2.2 + 1.6 * value + 1.8 * GateChains.pull + 2 * value3
				rope2.glow.Brightness = 1.1 + 1.2 * value + 1.3 * GateChains.pull
			end
			if set.lock then
				local clamped = math.min(1, value + 0.7 * GateChains.pull)
				local cframe = set.base * newCFrame(Vector3.new(0, 9.9, 0))
				local angles = Angles(
					noise(t * 0.5, 4) * 0.05 + noise(t * 23, 2) * sum2 * 0.25,
					noise(t * 0.45, 9) * 0.1 + noise(t * 21, 6) * sum2 * 0.25,
					0
				)
				local sum3 = -0.14 * value - 0.5 * value2 + 0.2 * value3
				local vector = newVector3(noise(t * 19, 1), noise(t * 20, 2), 0) * sum2
				Workspace:BulkMoveTo({ set.dark.p, set.star.p, set.ring.p, set.lock.p }, {
					cframe * newCFrame(0, 0, -1.55), cframe
						* angles
						* newCFrame(0, 0, -1.8 + sum3 * 0.4)
						* Angles(0, 0, t * 0.16),
					cframe * angles * newCFrame(vector + newVector3(0, 0, -2.15 + sum3 * 0.7)), cframe * angles * newCFrame(
						vector * 1.3 + newVector3(0, sin(t * 1.1) * 0.1 + 0.12, -2.95 + sum3)
					) * Angles(0, 0, noise(t * 0.6, 3) * 0.06),
				}, Enum.BulkMoveMode.FireCFrameChanged)
				set.light.Brightness = clamped * 2 + 0.8
				if t >= (set.nextLook or 0) then
					set.nextLook = t + 0.1
					if t >= (set.nextCount or 0) then
						set.nextCount = t + 0.6
						worlds(set)
					end
					set.lock.g.Brightness = clamped * 1.3 + 1.6
					set.ring.g.Brightness = clamped * 0.9 + 1.4 + (set.n >= 16 and 0.4 or 0)
					set.star.i.ImageTransparency = 0.36 - clamped * 0.26
					for i, gem in ipairs(set.gems) do
						if gem.on then
							gem.i.ImageTransparency = 0.16 - sin(t * 2.2 - i * 0.55) * 0.16
						end
					end
				end
			end
		end
	end
	if sum > 1 / 45 then sum = 0 end
end
return GateChains