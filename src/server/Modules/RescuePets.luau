-- Original low-poly animals. Construct once, then use the same templates in
-- inventory, placement and viewport cards. Local forward is negative Z.
local RescuePets = {}
local rgb, vec, rad = Color3.fromRGB, Vector3.new, math.rad
local ink, cream = rgb(24, 19, 52), rgb(255, 242, 210)

function RescuePets.Build(id)
	assert(id == "CinderKite" or id == "AuroraFawn")
	local bird = id == "CinderKite"
	local body = if bird then rgb(162, 34, 62) else rgb(43, 74, 160)
	local fur = if bird then rgb(251, 93, 35) else rgb(88, 175, 233)
	local light = if bird then rgb(255, 192, 44) else rgb(91, 255, 222)
	local trim = if bird then rgb(255, 128, 24) else rgb(177, 127, 255)
	local model = Instance.new("Model")
	model.Name = id
	local function piece(name, c, pos, size, angle, glow)
		local part = Instance.new("Part")
		part.Name, part.Color, part.Size = name, c, size
		part.CFrame = CFrame.new(pos) * (angle or CFrame.new())
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		part.CastShadow = false
		part.Material = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.Parent = model
		return part
	end
	local function roll(a) return CFrame.Angles(0, 0, rad(a)) end
	local function pitch(a) return CFrame.Angles(rad(a), 0, 0) end
	piece("Body", body, vec(0, 1.22, 0.32), vec(1.62, 1.39, 1.95))
	piece("Bib", cream, vec(0, 1.28, -0.56), vec(1.36, 1.18, 0.46))
	piece("Head", fur, vec(0, 2.1, -0.52), vec(2.12, 1.68, 1.63))
	piece("Mask", cream, vec(0, 1.79, -1.32), vec(1.94, 0.8, 0.16))
	piece("Crown", light, vec(0, 2.58, -1.36), vec(0.27, 0.27, 0.08), roll(45), true)
	for _, side in { -1, 1 } do
		local x = side * 0.59
		piece("Eye", ink, vec(x, 2.04, -1.414), vec(0.43, 0.56, 0.14))
		piece("Iris", body, vec(x, 1.87, -1.49), vec(0.30, 0.12, 0.025))
		piece("Catchlight", cream, vec(x - 0.07, 2.18, -1.498), vec(0.15, 0.15, 0.032), nil, true)
		piece("Brow", body, vec(x, 2.45, -1.365), vec(0.65, 0.13, 0.11), roll(side * (bird and 17 or 7)))
		piece("Cheek", trim, vec(side * 0.82, 1.66, -1.41), vec(0.28, 0.10, 0.045))
		if bird then
			piece("Crest", body, vec(x * 0.9, 3.11, -0.32), vec(0.4, 0.68, 0.51), roll(-side * 32) * pitch(23))
			piece("Talon", light, vec(x, 0.36, -0.06), vec(0.52, 0.38, 0.74))
			piece("Wing", body, vec(side * 1.31, 1.48, 0.38), vec(1.38, 0.68, 0.72), roll(side * 21))
			for i = 0, 2 do
				local turn = roll(side * (33 - i * 18))
				local at = vec(side * (2.03 - 0.10 * i), 1.97 - i * 0.46, 0.33 + i * 0.15)
				piece("Plume", if i == 0 then light else fur, at, vec(1.26, 0.34, 0.50), turn)
				piece("Ember", light, at + turn.RightVector * (0.66 * side), vec(0.23, 0.24, 0.35), turn, true)
			end
			piece("Tail", trim, vec(x * 0.64, 1.38, 1.7), vec(0.59, 0.44, 1.4), pitch(-27))
		else
			piece("Ear", body, vec(side * 1.12, 2.88, -0.51), vec(0.46, 0.92, 0.49), roll(-side * 48))
			piece("InnerEar", trim, vec(side * 1.15, 2.9, -0.765), vec(0.25, 0.55, 0.035), roll(-side * 48))
			piece("Antler", light, vec(side * 0.62, 3.38, -0.32), vec(0.2, 1.25, 0.22), roll(-side * 14), true)
			piece("Prong", light, vec(side * 0.94, 3.65, -0.32), vec(0.16, 0.71, 0.16), roll(-side * 52), true)
			piece("Crystal", trim, vec(side * 0.79, 4.12, -0.32), vec(0.3, 0.3, 0.3), roll(45))
			for _, z in { -0.26, 0.96 } do
				piece("Leg", body, vec(x, 0.48, z), vec(0.43, 0.82, 0.48))
				piece("Hoof", ink, vec(x, 0.14, z), vec(0.46, 0.26, 0.52))
			end
			for i = 0, 2 do
				piece("Star", light, vec(side * 0.82, 1.47 - i % 2 * 0.24, 0.23 + 0.37 * i), vec(0.05, 0.2, 0.2), roll(0) * pitch(45), true)
			end
		end
	end
	if bird then
		piece("Beak", light, vec(0, 1.77, -1.55), vec(0.43, 0.4, 0.4), roll(45))
		piece("Flame", trim, vec(0, 3.23, -0.2), vec(0.43, 1.02, 0.46), pitch(35))
	else
		piece("Muzzle", cream, vec(0, 1.68, -1.48), vec(0.73, 0.39, 0.34))
		piece("Nose", ink, vec(0, 1.79, -1.65), vec(0.32, 0.21, 0.16))
		piece("Tail", cream, vec(0, 1.61, 1.41), vec(0.61, 0.82, 0.52), pitch(30))
	end
	return model
end

function RescuePets.Init(storage, pets)
	local folder = storage:WaitForChild("Assets"):WaitForChild("Pets")
	for _, pet in ipairs(pets) do
		if not folder:FindFirstChild(pet.Id) then RescuePets.Build(pet.Id).Parent = folder end
	end
end

return RescuePets
