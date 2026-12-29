-- Only for the separate recording place. No publishing or data/commerce calls.
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end
local player = game:GetService("Players").LocalPlayer
local source = game:GetService("ReplicatedStorage"):WaitForChild("ShowcasePets")
local input = game:GetService("UserInputService")
local white = Color3.new(1, 1, 1)
local ink = Color3.fromHex("090923")
local function make(class, parent, props)
	local node = Instance.new(class)
	for key, value in props do
		node[key] = value
	end
	node.Parent = parent
	return node
end
local center = Vector2.new(0.5, 0.5)
local size = UDim2.fromScale
local gui = make("ScreenGui", player:WaitForChild("PlayerGui"), {
	Name = "StudioCamera",
	IgnoreGuiInset = true,
	ResetOnSpawn = false,
	DisplayOrder = 200,
	ZIndexBehavior = Enum.ZIndexBehavior.Global,
})
local matte = make("Frame", gui, { Size = size(1, 1), BorderSizePixel = 0, BackgroundColor3 = Color3.new() })
local frame = make(
	"Frame",
	matte,
	{
		AnchorPoint = center,
		Position = size(0.5, 0.5),
		Size = size(1, 1),
		ClipsDescendants = true,
		BackgroundColor3 = white,
		BorderSizePixel = 0,
	}
)
make("UIAspectRatioConstraint", frame, { AspectRatio = 9 / 16, AspectType = Enum.AspectType.FitWithinMaxSize })
local backdrop = make("UIGradient", frame, { Rotation = 80 })
local function title(y, w, h)
	local label = make("TextLabel", frame, {
		BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne,
		TextScaled = true,
		TextColor3 = white,
		AnchorPoint = center,
		Position = size(0.5, y),
		Size = size(w, h),
		ZIndex = 6,
		Text = "",
		Rotation = -3,
	})
	make("UIStroke", label, { Thickness = 2.5, Color = ink, LineJoinMode = Enum.LineJoinMode.Round })
	return label
end
local brand = title(0.128, 0.68, 0.054)
local tier = title(0.665, 0.55, 0.046)
local name = title(0.75, 0.85, 0.115)
local scale = make("UIScale", name, {})
brand.Text = "STILLEDEV"
tier.Text = "LOADING"
local function dot(parent, w, h, z)
	return make(
		"Frame",
		parent,
		{ Size = size(w, h), AnchorPoint = center, BorderSizePixel = 0, BackgroundColor3 = white, ZIndex = z }
	)
end
local marks = {}
for i = 1, 4 do
	local d = dot(frame, 0.024, 0.0135, 5)
	d.Rotation = 45
	d.Position = size(0.5 + (i - 2.5) * 0.056, 0.182)
	marks[i] = d
end
local rays = {}
for i = 1, 36 do
	local d = dot(frame, 0.005, 0.14, 2)
	local fade = make(
		"UIGradient",
		d,
		{
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.85, 0.53),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}
	)
	rays[i] = d
end
local stars = {}
local random = Random.new(2026)
for i = 1, 38 do
	local s = random:NextNumber(0.004, 0.016)
	local star = dot(frame, s, s * 0.5625, 3)
	star.Rotation = 45
	stars[i] = { star, random:NextNumber(), random:NextNumber(), random:NextNumber(0.03, 0.16) }
end
local view = make("ViewportFrame", frame, {
	Size = size(1, 0.536),
	AnchorPoint = center,
	Position = size(0.5, 0.431),
	ZIndex = 4,
	BackgroundTransparency = 1,
	Ambient = Color3.fromRGB(191, 194, 225),
	LightColor = Color3.fromRGB(255, 244, 227),
	LightDirection = Vector3.new(0.42, -0.75, 0.64),
})
local camera = make("Camera", view, { FieldOfView = 34 })
view.CurrentCamera = camera
local flash = dot(frame, 1, 1, 8)
flash.Position = size(0.5, 0.5)
flash.BackgroundTransparency = 1
local shots = {
	{ "Desert_5", "SKY DRAGON", "LEGENDARY", "1186e2", "ffdf46" },
	{ "Volcano_5", "INFERNO PHOENIX", "LEGENDARY", "df2b16", "ffdb29" },
	{ "Jungle_6", "VERDANT WORLD\nSERPENT", "MYTHIC", "008e76", "56ffd2" },
	{ "Celestial_6", "THE ASTRAL\nEMPEROR", "COSMIC", "8f23e6", "ffabff" },
}
local preload = {}
for _, shot in shots do
	local model = source:WaitForChild(shot[1]):Clone()
	for _, obj in model:GetDescendants() do
		if obj:IsA("BasePart") then
			obj.Anchored = true
			if obj:IsA("MeshPart") then
				table.insert(preload, obj)
			end
		end
	end
	local bounds, box = model:GetBoundingBox()
	model:PivotTo(model:GetPivot() - bounds.Position)
	shot.model = model
	shot.box = box
end
local ok, err = pcall(function()
	game:GetService("ContentProvider"):PreloadAsync(preload, function(id, status)
		if status ~= Enum.AssetFetchStatus.Success then
			warn("Check access to", id, status)
		end
	end)
end)
if not ok then
	warn(err)
end
pcall(function()
	game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
end)
input.MouseIconEnabled = false
local started = os.clock()
local active = 0
local yaw = 0
local clean = false
local function reset()
	started = os.clock()
	active = 0
end
input.InputBegan:Connect(function(key, consumed)
	if consumed then
		return
	end
	if key.KeyCode == Enum.KeyCode.R then
		reset()
	elseif key.KeyCode == Enum.KeyCode.A then
		yaw -= math.pi / 12
	elseif key.KeyCode == Enum.KeyCode.D then
		yaw += math.pi / 12
	elseif key.KeyCode == Enum.KeyCode.H then
		clean = not clean
		for _, label in { brand, tier, name } do
			label.Visible = not clean
		end
		for _, mark in marks do
			mark.Visible = not clean
		end
	end
end)
RunService.RenderStepped:Connect(function()
	local t = (os.clock() - started) % 12
	local scene = math.floor(t / 2.4) + 1
	local s = t % 2.4
	local i = math.min(scene, 4)
	local shot = shots[i]
	if active ~= scene then
		active = scene
		for j, other in shots do
			other.model.Parent = if i == j then view else nil
		end
		local tint = Color3.fromHex(shot[4])
		local accent = Color3.fromHex(shot[5])
		backdrop.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, ink),
			ColorSequenceKeypoint.new(0.43, tint),
			ColorSequenceKeypoint.new(1, ink),
		})
		tier.TextColor3 = accent
		brand.Text = if scene == 5 then "STILLEDEV" else "SPEAR AN EGG!"
		tier.Text = if scene == 5 then "" else shot[3]
		name.Text = if scene == 5 then "SPEAR AN EGG!" else shot[2]
		for j, mark in marks do
			mark.BackgroundColor3 = if i == j or scene == 5 then accent else ink
		end
	end
	local beat = math.exp(-10 * (t % 0.4))
	local burst = math.exp(-8 * s)
	local a = yaw + (if i % 2 == 1 then 1 else -1) * (0.49 - 0.32 * s + 0.6 * burst)
	local b = shot.box
	local width = b.X * math.abs(math.cos(a)) + b.Z * math.abs(math.sin(a))
	local radius = 0.5 * math.max(width, b.Y + 0.12 * b.Z)
	local dist = (radius / 0.3057 + 0.32 * b.Z) * (1.05 - 0.23 * burst - 0.035 * beat - 0.06 * s)
	local focus = Vector3.new(0, b.Y * 0.045 * math.sin(3 * t), 0)
	camera.CFrame =
		CFrame.lookAt(focus + Vector3.new(math.sin(a), 0.12 + 0.085 * math.cos(3 * t), -math.cos(a)).Unit * dist, focus)
	flash.BackgroundTransparency = 1 - 0.60 * math.exp(-16 * s)
	scale.Scale = 1 - 0.47 * math.exp(-9 * s) * math.cos(16 * s) + 0.035 * beat
	for j, ray in rays do
		local angle = j * math.pi / 18 + 0.095 * t
		local r = 0.35 + ((j * 0.786 + t * 0.48) % 0.24) + 0.055 * beat
		ray.Position = size(0.5 + math.sin(angle) * r, 0.431 + math.cos(angle) * r * 0.5625)
		ray.Rotation = -math.deg(angle)
	end
	for _, p in stars do
		p[1].Position = size(p[2], (p[3] - t * p[4]) % 1)
		p[1].BackgroundTransparency = 0.42 + 0.39 * math.sin(p[3] * 24 + t * 5)
	end
end)
