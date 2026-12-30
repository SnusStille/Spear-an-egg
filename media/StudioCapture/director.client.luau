if not game:GetService("RunService"):IsStudio() then
	return
end
-- This director exists only in FILM-02.rbxl. Stop Play to discard the set.
local player = game:GetService("Players").LocalPlayer
local run = game:GetService("RunService")
local store = game:GetService("ReplicatedStorage")
local input = game:GetService("UserInputService")
local starter = game:GetService("StarterGui")
local gui = player:WaitForChild("PlayerGui")
local v = Vector3.new
local UP = Vector3.yAxis
local gate = v(-92, 18.3, 32.5)
local beat = 60 / 128
local duration = beat * 32
local ready = false
local started = false
local track, flight, spearFlight, throwMath, mapConfig
local threw, released = false, false
local distance = 445
local function launch(root, clock)
	-- A local spectacle using the real flight renderer. No server throw, reward or receipt.
	local id = player:GetAttribute("EquippedSpearId") or "Master_Spear"
	local elapsed = (14 - 5.85) * beat
	local flightTime = throwMath.FlightTime(distance)
	local character = root.Parent
	local spear = character:FindFirstChild("EquippedSpear")
	local handle = spear and spear:FindFirstChild("SpearHandle")
	local state = {
		ThrowId = 12,
		SpearId = id,
		Start = root.Position + v(1.7, 1.8, -2.1),
		Ground = v(0, mapConfig.GroundHeight(distance), -distance),
		Apex = throwMath.ApexHeight(distance),
		Duration = flightTime,
		Distance = distance,
		Facing = mapConfig.FieldDirection,
	}
	local obj = spearFlight.new(state, {
		getTime = function()
			return math.clamp((os.clock() - clock) / elapsed, 0, 0.995) * flightTime
		end,
		heldCFrame = handle and handle.CFrame or nil,
	})
	if spear then
		for _, part in spear:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 1
			end
		end
	end
	return obj
end
local screen = Instance.new("ScreenGui")
screen.Name = "StilledevFilm"
screen.DisplayOrder = 100000
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.ScreenInsets = Enum.ScreenInsets.None
screen.Parent = gui

local mat = Instance.new("Frame")
mat.Size = UDim2.fromScale(1, 1)
mat.BackgroundColor3 = Color3.fromRGB(9, 12, 24)
mat.BorderSizePixel = 0
mat.Parent = screen

local slate = Instance.new("Frame")
slate.AnchorPoint = Vector2.new(0.5, 0.5)
slate.Position = UDim2.fromScale(0.5, 0.5)
slate.BackgroundColor3 = Color3.fromRGB(0, 255, 204)
slate.BorderSizePixel = 0
slate.Visible = false
slate.Parent = mat

local label = Instance.new("TextButton")
label.Size = UDim2.fromScale(0.9, 0.35)
label.Position = UDim2.fromScale(0.05, 0.325)
label.BackgroundTransparency = 1
label.AutoButtonColor = false
label.TextWrapped = true
label.TextScaled = true
label.TextColor3 = slate.BackgroundColor3
label.Font = Enum.Font.GothamBlack
label.Parent = mat
Instance.new("UITextSizeConstraint", label).MaxTextSize = 32
local function message(text)
	screen.Enabled, mat.Visible, slate.Visible, label.Visible = true, true, false, true
	label.Text = text
end

message("SPEAR AN EGG!   /   FILM  02\nLaddar karta och djur …")
local function waitFor(test, seconds)
	local deadline = os.clock() + seconds
	repeat
		if test() then
			return true
		end
		task.wait(0.05)
	until os.clock() > deadline
	return false
end

local function muteUi()
	screen.Enabled = true
	input.MouseIconEnabled = false
	for _, child in gui:GetChildren() do
		if child ~= screen and child:IsA("ScreenGui") and child.Enabled then
			child.Enabled = false
		end
	end
end

local function setCamera(eye, focus, fov, roll)
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
	camera.FieldOfView = fov
	camera.Focus = CFrame.new(focus)
	camera.CFrame = CFrame.lookAt(eye, focus) * CFrame.Angles(0, 0, math.rad(roll or 0))
end

local cast = {}
local zone, meter
local function prepare(id, template, base, normal, scale)
	local model = template:Clone()
	for _, n in model:GetDescendants() do
		if n:IsA("BasePart") then
			n.CanTouch, n.CanCollide, n.CanQuery = false, false, false
			if id == "egg" or n == model.PrimaryPart or n.Name == "RootPart" then
				n.Anchored = true
			end
		elseif n:IsA("BillboardGui") or n:IsA("SurfaceGui") then
			n.Enabled = false
		elseif n:IsA("LuaSourceContainer") then
			n:Destroy()
		end
	end
	local size = model:GetAttribute("RevealSize")
	local center = model:GetAttribute("RevealCenter")
	if typeof(size) ~= "Vector3" or typeof(center) ~= "Vector3" then
		local box, bounds = model:GetBoundingBox()
		size, center = bounds, model:GetPivot():PointToObjectSpace(box.Position)
	end
	local ratio = scale / math.max(size.Y, size.X * 0.74, size.Z * 0.74, 0.1)
	model:ScaleTo(model:GetScale() * ratio)
	size, center = size * ratio, center * ratio
	local focus = base + UP * (size.Y * 0.5)
	local pose = CFrame.lookAt(focus, focus + normal) * CFrame.new(-center)
	local park = pose + UP * 2600
	model:PivotTo(park)
	model.Parent = workspace
	local actor = { model = model, pose = pose, park = park, center = focus, size = size, normal = normal }
	cast[id] = actor
	local anims = model:FindFirstChild("Animations")
	local ctrl = model:FindFirstChildWhichIsA("AnimationController", true)
	if ctrl and anims then
		local animator = ctrl:FindFirstChildOfClass("Animator") or Instance.new("Animator", ctrl)
		for _, name in { "Idle", "Special" } do
			local anim = anims:FindFirstChild(name)
			if anim and anim:IsA("Animation") then
				pcall(function()
					local track = animator:LoadAnimation(anim)
					actor[name] = track
					if name == "Idle" then
						track.Looped = true
						track:Play()
					end
				end)
			end
		end
	end
end

local current
local function switch(id)
	local actor = cast[id]
	if current ~= actor then
		if current then
			current.model:PivotTo(current.park)
		end
		current = actor
		if actor then
			actor.model:PivotTo(actor.pose)
			if actor.Special then
				pcall(function()
					actor.Special.Priority = Enum.AnimationPriority.Action
					actor.Special:Play(0.12, 1, 1.08)
				end)
			end
		end
	end
	return actor
end

local function hero(id, p, sign, zoom)
	local a = switch(id)
	local arc = (p - 0.5) * 0.81 * sign
	local normal = a.normal * math.cos(arc) + UP:Cross(a.normal) * math.sin(arc)
	local fov = 44
	local span = math.max(a.size.Y * 1.52, math.max(a.size.X, a.size.Z) * 1.78)
	local dist = span / (2 * math.tan(math.rad(fov * 0.5)))
	local focus = a.center + UP * a.size.Y * (0.05 + 0.035 * p)
	local eye = focus + normal * dist * zoom + UP * dist * (0.09 - 0.18 * p)
	setCamera(eye, focus, fov, sign * (p - 0.5) * 4)
end
local function ease(t)
	return t * t * (3 - 2 * t)
end
local function shot(b, root, start)
	if b < 1.6 then
		local p = b / 1.6
		hero("egg", p, 1, 1.07 - 0.43 * p * p)
	elseif b < 3.25 then
		switch(nil)
		local p = (b - 1.6) / 1.65
		setCamera(gate + v(68 - 38 * p, 13 - 10 * p, -26 + 27 * p), gate, 64 - 9 * p, 5 * (1 - p))
	elseif b < 5.85 then
		local p = (b - 3.25) / 2.6
		local pos = root.Position
		setCamera(pos + v(5.5 - 3 * p, 2.1 - 0.85 * p, 9 - 1.8 * p), pos + v(0.4, 1, -1.7), 54 + 7 * p, -3 * p)
	elseif b < 14 then
		local p = (b - 5.85) / (14 - 5.85)
		if not released then
			released = true
			local ok, result = pcall(launch, root, start + beat * 5.85)
			if ok then
				flight = result
			else
				warn("[FILM 02] SpearFlight", result)
			end
		end
		if flight and flight.handle and flight.handle.Parent then
			local at = flight:GetCFrame().Position
			local angle = 0.58 * math.cos(p * math.pi * 1.52)
			local d = 9.8 + 3 * math.sin(math.pi * p)
			setCamera(
				at + v(math.sin(angle) * d, 2.4 + 1.6 * math.sin(p * math.pi), math.cos(angle) * d),
				at + v(0, 0.35, -1),
				58 + 10 * math.sin(math.pi * p),
				-7 * angle
			)
		else
			-- A continuous camera sweep over the same map even if a mesh is unavailable.
			local z = 16 + p * distance
			local pos = v(13 * math.sin(p * 5), 27 + 0.163 * z, -z)
			setCamera(pos, pos + v(-pos.X * 0.8, -6, -64), 65, -3 + 6 * p)
		end
	elseif b < 16 then
		if flight then
			pcall(function()
				flight:Destroy()
			end)
			flight = nil
		end
		local p = (b - 14) / 2
		hero("egg", p, -1, 1.06 - 0.65 * p ^ 3)
	elseif b < 20 then
		local p = (b - 16) / 4
		hero("ice", p, 1, 0.75 + 0.29 * ease(p))
	elseif b < 24 then
		local p = (b - 20) / 4
		hero("deep", p, -1, 1.04 - 0.30 * ease(p))
	elseif b < 28 then
		local p = (b - 24) / 4
		hero("sky", p, 1, 0.66 + 0.37 * ease(math.min(1, p * 1.5)))
	else
		switch(nil)
		local p = (b - 28) / 4
		setCamera(gate + v(52 - 36 * p * p, 6 - 6 * p, 6 - 6 * p), gate, 56 - 10 * p, 3 * p)
	end
end

local function finish(note)
	run:UnbindFromRenderStep("StilleFilm")
	if flight then
		pcall(function()
			flight:Destroy()
		end)
		flight = nil
	end
	input.MouseIconEnabled = true
	if current then
		current.model:PivotTo(current.park)
	end
	message(note .. "\nStoppa Play i Studio. Publicera aldrig filmkopian.")
end

local function record()
	local char = player.Character
	local root = assert(char and char:FindFirstChild("HumanoidRootPart"), "Avatar saknas")
	message("Kameran förbereds …")
	pcall(function()
		starter:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	end)
	local function move(pos)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		char:PivotTo(CFrame.lookAt(pos, pos - Vector3.zAxis))
	end
	move(zone.Position + v(0, 0, 15))
	task.wait(0.5)
	move(zone.Position)
	waitFor(function()
		return meter.IsActive() and player:GetAttribute("ThrowMode") == "aiming"
	end, 5)
	mat.Visible = true
	screen.Enabled = true
	muteUi()
	label.Visible = false
	slate.Visible = true
	local start = os.clock() + 1.65
	run:BindToRenderStep("StilleFilm", Enum.RenderPriority.Last.Value + 50, function()
		local ok, err = pcall(function()
			local elapsed = os.clock() - start
			muteUi()
			if elapsed < 0 then
				local viewport = mat.AbsoluteSize
				local h = math.floor(math.min(viewport.Y, viewport.X * 16 / 9))
				slate.Size = UDim2.fromOffset(math.floor(h * 9 / 16), h)
				return
			end
			if elapsed > duration + 0.25 then
				finish("KLAR   /   15 s    •    Gå tillbaka till Chrome")
				return
			end
			mat.Visible = false
			local b = math.min(32, elapsed / beat)
			if b >= 4 and not threw then
				threw = true
				if track then
					pcall(function()
						track:Play(0.08, 1, 1)
					end)
				end
			end
			shot(b, root, start)
		end)
		if not ok then
			warn(err)
			finish("Filmningen avbröts. Se Output i Studio.")
		end
	end)
end

local function start()
	if not ready or started then
		return
	end
	started = true
	task.spawn(function()
		local ok, err = pcall(record)
		if not ok then
			warn(err)
			finish("Filmningen avbröts. Se Output i Studio.")
		end
	end)
end
label.Activated:Connect(start)
input.InputBegan:Connect(function(key)
	if key.KeyCode == Enum.KeyCode.R and not input:GetFocusedTextBox() then
		start()
	end
end)
local function init()
	assert(
		waitFor(function()
			return player:GetAttribute("FilmSession") == true
				and player:GetAttribute("DataSaving") == "studio"
				and player.Character
				and player.Character:FindFirstChild("EquippedSpear")
				and workspace.CurrentCamera
		end, 45),
		"Ingen Studio-profil. Öppna FILM-ONLY lokalt med Play utan Rojo."
	)
	local playerScripts = player:WaitForChild("PlayerScripts")
	meter = require(playerScripts:WaitForChild("Controllers"):WaitForChild("ThrowModules"):WaitForChild("PowerMeter"))
	zone = workspace:WaitForChild("Map"):WaitForChild("Field"):WaitForChild("ThrowLine"):WaitForChild("ThrowZone", 15)
	assert(zone, "Kastplatsen laddades inte")
	local modules = playerScripts.Controllers.ThrowModules
	spearFlight = require(modules.SpearFlight)
	throwMath = require(store.Shared.ThrowMath)
	mapConfig = require(store.Shared.MapConfig)
	pcall(function()
		local animations = require(modules.SpearAnimations).Load(player.Character:WaitForChild("Humanoid", 5))
		track = animations.ThrowReady or animations.Throw
		if track then
			track.Priority = Enum.AnimationPriority.Action4
		end
	end)
	task.spawn(function()
		pcall(function()
			player:RequestStreamAroundAsync(v(0, 55, -350), 8)
		end)
	end)
	local pets = store:WaitForChild("Assets"):WaitForChild("Pets")
	local egg = store:WaitForChild("WorldEggs"):WaitForChild("Celestial_Egg", 12)
	local ice = pets:WaitForChild("Frostpeak_6", 12)
	local deep = pets:WaitForChild("Abyss_6", 12)
	local sky = pets:WaitForChild("Celestial_6", 12)
	assert(egg and ice and deep and sky, "Ett djur eller ägg laddades inte")
	local loaded = false
	task.spawn(function()
		pcall(function()
			game:GetService("ContentProvider"):PreloadAsync({ egg, ice, deep, sky })
		end)
		loaded = true
	end)
	waitFor(function()
		return loaded
	end, 15)
	prepare("egg", egg, v(-77, 12, 32.5), Vector3.xAxis, 8)
	prepare("ice", ice, v(-73, 9, 32.5), Vector3.xAxis, 16)
	prepare("deep", deep, v(0, 13, -56), Vector3.zAxis, 17)
	prepare("sky", sky, v(-73, 9, 32.5), Vector3.xAxis, 18)
	task.wait(1)
	message("SPEAR AN EGG!   /   FILM  02\nStarta inspelningen. Tryck sedan R eller klicka här.")
	ready = true
end
local ok, err = pcall(init)
if not ok then
	warn(err)
	finish("Filmningen avbröts. Se Output i Studio.")
end
