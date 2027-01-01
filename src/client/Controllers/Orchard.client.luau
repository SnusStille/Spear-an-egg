-- Orchard • world feedback and transport. Rewards always come from FarmService.
local RS = game:GetService("ReplicatedStorage")
local player = game:GetService("Players").LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local input = game:GetService("UserInputService")
local guiService = game:GetService("GuiService")
local run = game:GetService("RunService")
local Tween = game:GetService("TweenService")
local shared = RS:WaitForChild("Shared")
local Farm = require(shared:WaitForChild("Farm"))
local MenuMotion = require(shared:WaitForChild("MenuMotion"))
local Cache = require(shared:WaitForChild("ViewportModelCache"))
local Kit = require(shared:WaitForChild("UIKit"))
local Feedback = require(shared:WaitForChild("UIFeedback"))
local Notice = require(shared:WaitForChild("NoticeBanner"))
local Pets = require(shared:WaitForChild("PetConfig"))
local rpc = RS:WaitForChild("Remotes"):WaitForChild("Orchard")
local food = RS:WaitForChild("FruitModels")
local travel = Instance.new("BindableEvent")
travel.Name = "Travel"
travel.Parent = script
local feed = Instance.new("BindableEvent")
feed.Name = "Feed"
feed.Parent = script
local function call(...)
	local ok, r = pcall(rpc.InvokeServer, rpc, ...)
	if ok and r then
		return r
	end
	return { why = "Please try again." }
end
local new = Kit.new
local rgb, off, scale = Color3.fromRGB, UDim2.fromOffset, UDim2.fromScale
local white, ink, lime, gold = Kit.WHITE, Kit.INK, rgb(184, 255, 92), rgb(255, 222, 95)
local function box(parent, name, x, y, w, h, top, bottom, z)
	local frame = new(
		"Frame",
		{
			Name = name,
			Position = off(x, y),
			Size = off(w, h),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = z or 1,
		},
		parent
	)
	new("UICorner", { CornerRadius = UDim.new(0, 12) }, frame)
	new("UIStroke", { Thickness = 2.5, Color = ink }, frame)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(top, bottom) }, frame)
	return frame
end
local function label(parent, text, x, y, w, h, size, color, z)
	local l = Kit.Label(
		parent,
		text,
		size,
		{ Position = off(x, y), Size = off(w, h), TextScaled = true, TextColor3 = color or white, ZIndex = z or 4 }
	)
	new("UITextSizeConstraint", { MaxTextSize = size }, l)
	return l
end
local function button(parent, name, text, x, y, w, h, colors, onClick)
	return Kit.Button(parent, {
		name = name,
		text = text,
		textSize = math.min(24, h * 0.5),
		colors = colors,
		position = off(x, y),
		size = off(w, h),
		z = 8,
		onClick = onClick,
	})
end
local function burst(parent, txt, color)
	local l = label(parent, txt, 0, 0, 240, 54, 30, color, 15)
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = scale(0.5, 0.46)
	local motion = not guiService.ReducedMotionEnabled
	Tween
		:Create(l, TweenInfo.new(0.54, Enum.EasingStyle.Back), { Position = scale(0.5, if motion then 0.18 else 0.46) })
		:Play()
	game:GetService("Debris"):AddItem(l, 0.77)
end
local function modelView(parent, source, x, y, w, h, id)
	local vp = new(
		"ViewportFrame",
		{
			Position = off(x, y),
			Size = off(w, h),
			BackgroundTransparency = 1,
			Ambient = rgb(202, 204, 218),
			LightColor = white,
			ZIndex = 4,
		},
		parent
	)
	local cam = new("Camera", { FieldOfView = 35 }, vp)
	vp.CurrentCamera = cam
	source = source or Cache.Figurine(id, false)
	if source then
		local m = source:Clone()
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored = true
			elseif p:IsA("LuaSourceContainer") or p:IsA("LayerCollector") then
				p:Destroy()
			end
		end
		local cf, size = m:GetBoundingBox()
		m:PivotTo(m:GetPivot() - cf.Position)
		m.Parent = vp
		if id then
			Cache.Guard(vp, m, id, false, size.Magnitude)
		end
		local span = math.max(size.X, size.Y, size.Z)
		cam.CFrame = CFrame.lookAt(Vector3.new(-0.54, 0.21, -1).Unit * span * 2.08, Vector3.zero)
	end
	return vp
end

local hud = new("ScreenGui", {
	Name = "FarmHUD",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 5,
	Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, gui)
local bar = box(hud, "Grove", 0, 0, 428, 75, rgb(37, 56, 52), rgb(19, 22, 39))
bar.AnchorPoint = Vector2.new(0.5, 0)
local sizeUI = new("UIScale", {}, bar)
local title = label(bar, "APPLE ORCHARD", 8, 5, 233, 26, 22, lime)
local message = label(bar, "Aim at a tree and throw!", 9, 32, 231, 21, 17, white)
local base = box(bar, "Progress", 16, 57, 218, 10, ink, ink, 2)
local progress = box(base, "Fill", 0, 0, 1, 10, lime, rgb(70, 199, 62), 3)
local function bag()
	local ctrl = script.Parent:FindFirstChild("AnimalsInventoryController")
	local api = ctrl and ctrl:FindFirstChild("AnimalsApi")
	if api then
		api:Invoke("Fruit")
	end
end
button(bar, "Basket", "FRUIT", 333, 10, 84, 36, Kit.C.Green, bag)
local counter = label(bar, "", 250, 48, 167, 22, 16, gold)
local function layout()
	local w = hud.AbsoluteSize.X
	sizeUI.Scale = math.clamp(math.min((w - 105) / 428, hud.AbsoluteSize.Y / 620), 0.63, 1)
	bar.Position = UDim2.new(0.5, 0, 0, if w < 1320 then math.max(56, guiService.TopbarInset.Height) + 57 else 62)
end
hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()
local screen = new("ScreenGui", {
	Name = "FeedPet",
	ResetOnSpawn = false,
	DisplayOrder = 70,
	Enabled = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, gui)
local function root()
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end
-- Six destinations per page keeps the live 3D previews bounded, even with 29 unlocked.
local atlas = new(
	"ScreenGui",
	{
		Name = "GroveMap",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 68,
		Enabled = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	},
	gui
)
local shade = new(
	"TextButton",
	{ Text = "", Size = scale(1, 1), BackgroundColor3 = ink, BackgroundTransparency = 0.32, AutoButtonColor = false },
	atlas
)
local book = box(atlas, "OrchardGuide", 0, 0, 792, 465, rgb(34, 54, 71), rgb(18, 19, 37), 2)
book.AnchorPoint = Vector2.new(0.5, 0.5)
book.Position = scale(0.5, 0.5)
book.Active = true
local bookScale = new("UIScale", {}, book)
local cover = box(book, "Cover", 0, 0, 792, 62, rgb(127, 239, 100), rgb(20, 144, 104), 3)
local pattern = new(
	"ImageLabel",
	{
		Image = Kit.STUDS,
		Size = scale(1, 1),
		BackgroundTransparency = 1,
		ImageTransparency = 0.84,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = off(94, 94),
		ZIndex = 4,
	},
	cover
)
new("UICorner", { CornerRadius = UDim.new(0, 12) }, pattern)
label(cover, "GROVE MAP", 16, 7, 230, 46, 34, white, 5)
local unlockedCount = label(cover, "", 0, 10, 188, 42, 21, gold, 5)
unlockedCount.AnchorPoint = Vector2.new(1, 0)
unlockedCount.Position = UDim2.new(1, -72, 0, 10)
local function closeBook()
	if not atlas.Enabled then
		return
	end
	atlas.Enabled = false
	Feedback.Close()
end
Kit.Close(cover, { position = UDim2.new(1, -12, 0, 28), px = 44, z = 9, onClick = closeBook })
shade.Activated:Connect(closeBook)
local page = 1
local pages = math.ceil(#Farm.Crops / 6)
local cards = {}
local paging = new(
	"Frame",
	{ Name = "Pages", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 52), Position = UDim2.new(0, 0, 1, -57), ZIndex = 5 },
	book
)
local stepText = label(paging, "", 0, 0, 302, 24, 18, white)
stepText.AnchorPoint = Vector2.new(0.5, 0)
stepText.Position = UDim2.new(0.5, 0, 0, 0)
local tip = label(paging, "", 0, 0, 330, 21, 15, gold)
tip.AnchorPoint = Vector2.new(0.5, 0)
tip.Position = UDim2.new(0.5, 0, 0, 25)
local function fitBook()
	local size = atlas.AbsoluteSize
	local cols = if size.X < size.Y then 2 else 3
	local width, height = cols * 256 + 16, (6 / cols) * 169 + 136
	book.Size = off(width, height)
	bookScale.Scale = math.clamp(math.min((size.X - 24) / width, (size.Y - 54) / height), 0.36, 1.14)
	cover.Size = off(width, 62)
	for k, card in cards do
		card.Position = off(12 + ((k - 1) % cols) * 256, 72 + math.floor((k - 1) / cols) * 169)
	end
end
atlas:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitBook)
local visit
local function drawBook()
	for _, v in cards do
		v:Destroy()
	end
	table.clear(cards)
	local top = player:GetAttribute("FarmZone") or 1
	local current = if root() then Farm.Zone(root().Position.X) else top
	local n = player:GetAttribute("FarmProgress") or 0
	unlockedCount.Text = string.format("%d / %d OPEN", top, #Farm.Crops)
	stepText.Text = string.format(
		"GROVES   %02d – %02d     •     %d / %d",
		page * 6 - 5,
		math.min(page * 6, #Farm.Crops),
		page,
		pages
	)
	tip.Text = if top == #Farm.Crops
		then "★  Harvest King   •   Unlocked"
		else "★  Double fruit moves every minute"
	for k = 1, 6 do
		local i = (page - 1) * 6 + k
		local row = Farm.Crops[i]
		if not row then
			local panel = box(book, "Finale", 0, 0, 248, 158, rgb(114, 72, 148), rgb(51, 26, 97), 4)
			cards[k] = panel
			label(panel, "★", 0, 6, 248, 53, 46, gold)
			label(panel, "Harvest King", 8, 61, 232, 34, 25, white)
			label(
				panel,
				if top == #Farm.Crops then "Equip in Titles" else "Unlock all 29 groves",
				6,
				105,
				236,
				30,
				18,
				gold
			)
			continue
		end
		local open = i <= top
		local theme = if open then Color3.fromHSV((i * 0.103 + 0.22) % 1, 0.62, 0.86) else rgb(91, 96, 123)
		local panel = box(book, "Grove" .. i, 0, 0, 248, 158, theme:Lerp(ink, 0.20), theme:Lerp(ink, 0.86), 4)
		cards[k] = panel
		label(panel, string.format("%02d   %s", i, row.Name), 7, 3, 234, 30, 21, white, 6)
		local src = food:FindFirstChild(row.Fruit)
		if src then
			local picture = modelView(panel, src, 6, 30, 90, 81, nil)
			if not open then
				picture.ImageColor3 = rgb(141, 150, 179)
			end
		end
		label(panel, row.Fruit, 94, 34, 145, 26, 19, if open then gold else white, 6)
		label(panel, "+" .. row.Feed .. " XP", 94, 61, 145, 22, 18, lime, 6)
		local owned = player:GetAttribute("Fruit" .. i) or 0
		label(panel, if open then owned .. " in bag" else "Locked", 94, 84, 145, 20, 15, white, 6)
		if open then
			button(
				panel,
				"Travel" .. i,
				if i == current then "HERE" else "TRAVEL",
				10,
				109,
				228,
				39,
				if i == current then Kit.C.Blue else Kit.C.Green,
				function()
					if i == current then
						closeBook()
					elseif visit(i) then
						closeBook()
					end
				end
			)
		else
			local plate = box(panel, "Lock", 9, 109, 230, 39, rgb(82, 88, 117), rgb(44, 49, 74), 6)
			local requirement = if i == top + 1
				then string.format("%s   %d/%d", Farm.Crops[top].Fruit, n, Farm.Need(top))
				else string.format("Unlock grove %02d", i - 1)
			label(plate, "🔒  " .. requirement, 6, 2, 218, 34, 16, white, 7)
		end
	end
	fitBook()
end
button(paging, "Previous", "<", 12, 0, 72, 42, Kit.C.Blue, function()
	page = if page == 1 then pages else page - 1
	drawBook()
end)
local right = new(
	"Frame",
	{ Position = UDim2.new(1, -84, 0, 0), Size = off(72, 42), BackgroundTransparency = 1, ZIndex = 6 },
	paging
)
button(right, "Next", ">", 0, 0, 72, 42, Kit.C.Blue, function()
	page = page % pages + 1
	drawBook()
end)
local function openBook()
	if atlas.Enabled then
		closeBook()
		return
	end
	if screen.Enabled or not player:GetAttribute("InFarm") or MenuMotion.AnyOpen() then
		return
	end
	page = math.ceil((player:GetAttribute("FarmZone") or 1) / 6)
	atlas.Enabled = true
	drawBook()
	Feedback.Open()
end
button(bar, "Map", "MAP", 250, 10, 76, 36, Kit.C.Blue, openBook)

local function blocked()
	local animals = gui:FindFirstChild("AnimalsGui")
	return screen.Enabled
		or atlas.Enabled
		or MenuMotion.AnyOpen()
		or guiService.MenuIsOpen
		or input:GetFocusedTextBox()
		or (animals and animals.Enabled)
		or gui:FindFirstChild("CreatureViewer")
		or gui:FindFirstChild("ShopHatch")
end

local visible, nodes = {}, {}
local function now()
	return workspace:GetServerTimeNow()
end
local function spawnFruit(i, at)
	local src = food:FindFirstChild(Farm.Crops[i].Fruit)
	if not src or not src.PrimaryPart then
		return
	end
	local f = src:Clone()
	local _, s = f:GetBoundingBox()
	f:ScaleTo(f:GetScale() * 4.8 / math.max(s.X, s.Y, s.Z, 0.1))
	local bounds = f:GetBoundingBox()
	f:PivotTo(f:GetPivot() + at - bounds.Position)
	f.Parent = workspace
	return f
end
-- Keep a readable silhouette on devices where a canopy mesh cannot load.
local function watchCanopy(v)
	local tree = v.tree
	local canopy = tree:FindFirstChild("Canopy")
	if not canopy or not canopy:IsA("MeshPart") then
		return
	end
	local provider = game:GetService("ContentProvider")
	local function loaded()
		local ok, state = pcall(provider.GetAssetFetchStatus, provider, canopy.MeshId)
		return ok and state == Enum.AssetFetchStatus.Success
	end
	if loaded() then
		return
	end
	local function refreshCanopy()
		if visible[v.id] ~= v or not tree.Parent then
			return
		end
		if loaded() then
			if v.backup then
				v.backup:Destroy()
				v.backup = nil
			end
		elseif not v.backup then
			v.backup = new("Folder", { Name = "Leaves" }, tree)
			for n = -1, 1 do
				local c = tree:FindFirstChild(if n == -1 then "CanopyDark" else "CanopyLight") or canopy
				new("Part", {
					Size = Vector3.new(12, 11, 16),
					CFrame = CFrame.new(v.center + Vector3.new(6 * n, if n == 0 then 13 else 9, n * 2))
						* CFrame.Angles(0, n * 0.3, 0),
					Anchored = true,
					CanCollide = false,
					CanTouch = false,
					CanQuery = true,
					Color = if n == 0 then canopy.Color else c.Color,
					Material = Enum.Material.Grass,
				}, v.backup)
			end
		end
	end
	task.delay(0.8, refreshCanopy)
	task.spawn(function()
		pcall(function()
			provider:PreloadAsync({ canopy })
		end)
		refreshCanopy()
	end)
end
local function create(tree, id)
	local i = math.ceil(id / Farm.PerZone)
	local center = tree.PrimaryPart.Position + Vector3.new(0, 8, 0)
	local at = Farm.FruitPoint(center)
	local ui = new("BillboardGui", {
		Name = "Harvest",
		Size = off(126, 46),
		Adornee = tree.PrimaryPart,
		StudsOffsetWorldSpace = at - tree.PrimaryPart.Position + Vector3.yAxis * 4,
		AlwaysOnTop = true,
		MaxDistance = 67,
		LightInfluence = 0,
	}, tree.PrimaryPart)
	local tag = label(ui, "", 2, 4, 122, 22, 17, white)
	local track = box(ui, "Health", 13, 29, 100, 8, ink, ink, 2)
	local fill = box(track, "Fill", 0, 0, 100, 8, lime, rgb(43, 182, 70), 3)
	local v = { tree = tree, id = id, i = i, center = center, at = at, ui = ui, tag = tag, track = track, fill = fill }
	visible[id] = v
	watchCanopy(v)
	return v
end
local function clearSun(v)
	if v.sun then
		v.sun:Destroy()
		v.sun = nil
	end
end
local function destroy(v)
	clearSun(v)
	if v.fruit then
		v.fruit:Destroy()
	end
	if v.backup then
		v.backup:Destroy()
	end
	v.ui:Destroy()
	visible[v.id] = nil
end
local function refresh(v, zone)
	v.ui.Enabled = hud.Enabled
	local node = nodes[v.id]
	local remain = node and node.ready - now() or -1
	local row = Farm.Crops[v.i]
	local hp = if node and node.hp > 0 then node.hp else row.HP
	local locked = v.i > zone
	local sunny = not locked and remain <= 0 and Farm.SunTree(v.i, now()) == v.id
	if sunny then
		if not v.sun then
			v.sun = new("Highlight", {
				Name = "DoubleHarvest",
				Adornee = v.tree,
				DepthMode = Enum.HighlightDepthMode.Occluded,
				FillColor = rgb(255, 168, 26),
				FillTransparency = 0.69,
				OutlineColor = gold,
				OutlineTransparency = 0.09,
			}, v.tree)
		end
	else
		clearSun(v)
	end
	v.tag.Text = if locked
		then "🔒  " .. row.Fruit
		elseif remain > 0 then "↻  " .. math.ceil(remain) .. "s"
		elseif sunny then "★  2×  " .. row.Fruit
		else row.Fruit
	v.tag.TextColor3 = if locked then rgb(220, 215, 220) elseif remain > 0 or sunny then gold else white
	v.track.Visible = not locked and remain <= 0
	v.fill.Size = scale(hp / row.HP, 1)
	if v.aimed and not locked and remain <= 0 then
		v.tag.Text = (if sunny then "★ 2×   " else "") .. row.Fruit .. "   " .. hp .. "/" .. row.HP
		v.tag.TextColor3 = if sunny then gold else lime
	end
	if remain > 0 then
		if v.fruit then
			v.fruit:Destroy()
			v.fruit = nil
		end
	elseif not v.fruit then
		v.fruit = spawnFruit(v.i, v.at)
	end
end

local function update()
	local hrp = root()
	local enabled = player:GetAttribute("InFarm") and hrp ~= nil
	hud.Enabled = enabled == true and not blocked()
	if not enabled then
		closeBook()
		for _, v in visible do
			destroy(v)
		end
		return
	end
	local where = hrp.Position
	local zone = player:GetAttribute("FarmZone") or 1
	local i = Farm.Zone(where.X)
	local n = player:GetAttribute("FarmProgress") or 0
	title.Text = string.upper(Farm.Crops[i].Name)
	counter.Text = string.format(
		"%d/%d    ★ 2×  %02ds",
		player:GetAttribute("FarmCount") or 0,
		Farm.Capacity,
		60 - math.floor(now()) % 60
	)
	message.Text = if player:GetAttribute("SpearHandlingState") == "Holstered"
			or (player:GetAttribute("CarriedPetUid") or "") ~= ""
		then "Select your spear   •   Slot 1"
		elseif (player:GetAttribute("FarmCount") or 0) >= Farm.Capacity then "Bag full! Feed a pet →"
		elseif i > zone then "← Return to " .. Farm.Crops[zone].Name
		elseif i < zone then "Next grove →   " .. Farm.Crops[i + 1].Name
		elseif i == #Farm.Crops then "All 29 groves unlocked!"
		else string.format("Harvest   %d/%d   •   Next: %s", n, Farm.Need(zone), Farm.Crops[zone + 1].Fruit)
	progress.Size = scale(if i < zone or zone == #Farm.Crops then 1 else n / Farm.Need(zone), 1)
	local map = workspace:FindFirstChild("Orchard")
	for _, v in visible do
		if not v.tree:IsDescendantOf(workspace) or (where - v.center).Magnitude > 100 then
			destroy(v)
		end
	end
	if not map then
		return
	end
	for j = math.max(1, i - 2), math.min(#Farm.Crops, i + 2) do
		local grove = map:FindFirstChild("Grove" .. j)
		if not grove then
			continue
		end
		for k = 1, 5 do
			local tree = grove:FindFirstChild("Tree" .. k)
			if tree and tree.PrimaryPart and (tree.PrimaryPart.Position - where).Magnitude < 95 then
				local id = tree:GetAttribute("TreeId")
				if id then
					refresh(visible[id] or create(tree, id), zone)
				end
			end
		end
	end
end
local moving = false
visit = function(via)
	if moving or screen.Enabled then
		return false
	end
	moving = true
	local reply = call("Travel", via)
	if reply.ok then
		Feedback.Play("Popup")
		local cam = workspace.CurrentCamera
		if cam then
			cam.CFrame = CFrame.lookAt(reply.at + Vector3.new(-5, 5, 0), reply.at + Vector3.new(14, 3, 0))
		end
		Notice.Show(Farm.Crops[reply.zone].Name, "Throw at the gold tree for double fruit!", "info", 3)
	else
		Notice.Show("FARM", reply.why, "warn", 2)
	end
	moving = false
	return reply.ok
end
travel.Event:Connect(function()
	if player:GetAttribute("InFarm") then
		openBook()
	else
		visit("Latest")
	end
end)
local function sync()
	if not player:GetAttribute("InFarm") then
		return
	end
	local data = call("Status")
	if data.ok then
		for key, value in data.nodes do
			nodes[tonumber(key)] = value
		end
	end
end
player:GetAttributeChangedSignal("InFarm"):Connect(sync)
task.spawn(sync)
task.spawn(function()
	while task.wait(0.2) do
		update()
	end
end)

-- Pick the visible crop closest to the tap. A trunk, its canopy and
-- the hanging fruit all count, including on small screens.
local function aim(point)
	local cam = workspace.CurrentCamera
	local hrp = root()
	if not cam or not hrp then
		return
	end
	local best, score
	local filter = {}
	for _, v in visible do
		if v.tree.Parent then
			table.insert(filter, v.tree)
		end
		if (v.center - hrp.Position).Magnitude > Farm.Reach then
			continue
		end
		for _, pos in { v.at, v.center, v.at + Vector3.yAxis * 4 } do
			local px, visibleOnScreen = cam:WorldToViewportPoint(pos)
			if not visibleOnScreen then
				continue
			end
			local dist = (point - Vector2.new(px.X, px.Y)).Magnitude
			local radius = math.clamp(cam.ViewportSize.Y * 3.5 / math.max(px.Z, 1), 30, 96)
			if dist < radius and (not score or dist < score) then
				score, best = dist, v
			end
		end
	end
	if best then
		return best
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = filter
	local ray = cam:ViewportPointToRay(point.X, point.Y)
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 120, params)
	local tree = hit and hit.Instance:FindFirstAncestorOfClass("Model")
	return tree and visible[tree:GetAttribute("TreeId")]
end
-- A single focus outline follows the same targeting logic as the throw.
local focus
local function setFocus(nextTarget)
	if focus == nextTarget then
		return
	end
	if focus then
		focus.aimed = false
		if focus.outline then
			focus.outline:Destroy()
			focus.outline = nil
		end
	end
	focus = nextTarget
	if focus and focus.fruit then
		focus.aimed = true
		focus.outline = new("Highlight", {
			Name = "Aim",
			Adornee = focus.fruit,
			FillColor = white,
			FillTransparency = 0.81,
			DepthMode = Enum.HighlightDepthMode.Occluded,
			OutlineColor = white,
			OutlineTransparency = 0,
		}, focus.fruit)
	end
end
task.spawn(function()
	while task.wait(if hud.Enabled then 0.075 else 0.32) do
		local chosen
		local camera = workspace.CurrentCamera
		if hud.Enabled and camera and not blocked() then
			if input:GetLastInputType() == Enum.UserInputType.Gamepad1 then
				chosen = aim(camera.ViewportSize / 2)
			elseif input.MouseEnabled and input:GetLastInputType() ~= Enum.UserInputType.Touch then
				chosen = aim(input:GetMouseLocation())
			end
		end
		if chosen and (not chosen.fruit or chosen.i > (player:GetAttribute("FarmZone") or 1)) then
			chosen = nil
		end
		setFocus(chosen)
	end
end)
local throwTrack
local function animate()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	if not throwTrack then
		local anim = require(script.Parent.ThrowModules.SpearAnimations)
		throwTrack = anim.LoadOne(hum, "SpearThrow", Enum.AnimationPriority.Action3, false)
	end
	if throwTrack then
		throwTrack:Play(0.05, 1, 1.45)
	end
end
player.CharacterAdded:Connect(function()
	throwTrack = nil
end)
local function fly(target)
	local char = player.Character
	local hand = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or root())
	if not hand then
		return
	end
	local from = hand.Position
	local spears = RS.Assets:FindFirstChild("Spears")
	local src = spears
		and (
			spears:FindFirstChild(player:GetAttribute("EquippedSpearId") or "") or spears:FindFirstChild("Master_Spear")
		)
	local model = if src then src:Clone() else Instance.new("Model")
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = true
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
		elseif p:IsA("BaseScript") then
			p:Destroy()
		end
	end
	local handle = model:FindFirstChild("SpearHandle")
	if not handle then
		handle = new("Part", {
			Size = Vector3.new(0.23, 0.23, 5),
			Material = Enum.Material.Neon,
			Color = gold,
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
		}, model)
	end
	model.PrimaryPart = handle
	if not guiService.ReducedMotionEnabled then
		local a = new("Attachment", { Position = Vector3.new(0.3, 0, 1.6) }, handle)
		local b = new("Attachment", { Position = Vector3.new(-0.3, 0, 1.6) }, handle)
		new("Trail", {
			Attachment0 = a,
			Attachment1 = b,
			FaceCamera = true,
			LightEmission = 1,
			Lifetime = 0.13,
			Color = ColorSequence.new(white, gold),
			Transparency = NumberSequence.new(0, 1),
		}, handle)
	end
	model:PivotTo(CFrame.lookAt(from, target))
	model.Parent = workspace
	game:GetService("Debris"):AddItem(model, 1)
	local t0 = os.clock()
	local duration = math.clamp((target - from).Magnitude / 164, 0.13, 0.36)
	repeat
		local t = math.clamp((os.clock() - t0) / duration, 0, 1)
		local at = from:Lerp(target, t) + Vector3.yAxis * 10 * t * (1 - t)
		model:PivotTo(CFrame.lookAt(at, at + target - from + Vector3.yAxis * 10 * (1 - 2 * t)))
		run.RenderStepped:Wait()
	until os.clock() - t0 >= duration
	model:Destroy()
end
local function impact(v, result)
	if not v.tree.Parent or not root() then
		return
	end
	local cap = v.tree:FindFirstChild("Canopy")
	if cap and not guiService.ReducedMotionEnabled then
		local hit = new("Highlight", {
			FillColor = if result.critical then gold else lime,
			FillTransparency = 0.36,
			OutlineTransparency = 0.1,
			OutlineColor = white,
			Adornee = v.tree,
		}, v.tree)
		Tween:Create(hit, TweenInfo.new(0.24), { FillTransparency = 1, OutlineTransparency = 1 }):Play()
		game:GetService("Debris"):AddItem(hit, 0.3)
	end
	local at = new("BillboardGui", {
		Size = off(230, 110),
		Adornee = v.tree.PrimaryPart,
		StudsOffsetWorldSpace = v.at - v.tree.PrimaryPart.Position,
		AlwaysOnTop = true,
	}, v.tree.PrimaryPart)
	burst(
		at,
		if result.ready
			then (if result.amount == 2 then "★ +2 " else "+1 ") .. Farm.Crops[v.i].Fruit
			else (if result.critical then "CRIT! " else "") .. "-" .. result.damage,
		if result.ready or result.critical then gold else white
	)
	game:GetService("Debris"):AddItem(at, 0.9)
	Feedback.Play("FruitHit", if result.critical then 1.24 else 1)
	if result.critical or result.amount == 2 then
		Feedback.Play("FruitBonus")
	end
	if result.unlocked then
		Notice.Show("GROVE UNLOCKED", Farm.Crops[result.unlocked].Name .. "   →", "ok", 3)
	end
	if not result.ready or not v.fruit then
		return
	end
	local fruit = v.fruit
	if focus == v then
		setFocus(nil)
	end
	clearSun(v)
	v.fruit = nil
	game:GetService("Debris"):AddItem(fruit, 1.6)
	local from = fruit:GetPivot()
	local t0 = os.clock()
	if not guiService.ReducedMotionEnabled then
		local landing = Vector3.new(from.X, Farm.Y + 2, from.Z)
		repeat
			local t = math.min(1, (os.clock() - t0) / 0.72)
			local pos = from.Position:Lerp(landing, math.min(1, (t / 0.55) ^ 2))
			if t > 0.55 then
				local n = (t - 0.55) / 0.45
				pos = landing:Lerp(root().Position, n) + Vector3.yAxis * math.sin(n * math.pi) * 4
			end
			fruit:PivotTo(CFrame.new(pos) * CFrame.Angles(0, t * 6, 0) * from.Rotation)
			run.RenderStepped:Wait()
		until not root() or os.clock() - t0 >= 0.72
	end
	fruit:Destroy()
	Feedback.Play("FruitPop", if result.amount == 2 then 1.18 else 1)
end
local nextShot, busy = 0, false
local function shoot(point)
	if not player:GetAttribute("InFarm") or not hud.Enabled or blocked() or busy or os.clock() < nextShot then
		return
	end
	local v = aim(point)
	if not v then
		return
	end
	local node = nodes[v.id]
	if node and node.ready > now() then
		return
	end
	busy = true
	local start = os.clock()
	-- Start the wind-up on press. The server still owns every hit and reward.
	if
		v.i <= (player:GetAttribute("FarmZone") or 1)
		and (player:GetAttribute("CarriedPetUid") or "") == ""
		and player:GetAttribute("SpearHandlingState") ~= "Holstered"
	then
		task.spawn(animate)
	end
	local result = call("Throw", v.id)
	busy = false
	if not result.ok then
		if result.why ~= "Cooldown" and result.why ~= "Regrowing" then
			nextShot = os.clock() + 0.55
			Notice.Show("FARM", result.why, "warn", 1.7)
		end
		return
	end
	nextShot = math.max(start + Farm.Cooldown, os.clock() + 0.47)
	if os.clock() - start < 0.09 then
		task.wait(0.09 - (os.clock() - start))
	end
	if visible[v.id] == v and player:GetAttribute("InFarm") then
		local ok, err = pcall(fly, v.at)
		if not ok then
			warn("[Farm] visual", err)
		end
	end
	nodes[v.id] = { ready = result.ready or 0, hp = result.hp }
	if visible[v.id] == v and player:GetAttribute("InFarm") then
		if not result.ready then
			refresh(v, player:GetAttribute("FarmZone") or 1)
		end
		impact(v, result)
	end
end
input.InputBegan:Connect(function(key, used)
	if used then
		return
	end
	if key.UserInputType == Enum.UserInputType.MouseButton1 then
		shoot(input:GetMouseLocation())
	elseif key.KeyCode == Enum.KeyCode.ButtonR2 then
		shoot(workspace.CurrentCamera.ViewportSize / 2)
	end
end)
input.TouchTap:Connect(function(points, used)
	if not used and #points == 1 then
		shoot(points[1])
	end
end)

-- Select one exact pet UID. Never automatically feed a different copy.
local veil = new(
	"TextButton",
	{ Text = "", BackgroundColor3 = ink, BackgroundTransparency = 0.36, Size = scale(1, 1), AutoButtonColor = false },
	screen
)
local panel = box(screen, "Feeding", 0, 0, 710, 448, rgb(51, 46, 76), rgb(23, 23, 43), 3)
panel.Position = scale(0.5, 0.5)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Active = true
local pop = new("UIScale", {}, panel)
local header = box(panel, "Header", 0, 0, 710, 64, lime, rgb(32, 169, 84), 4)
local studs = new("ImageLabel", {
	Image = Kit.STUDS,
	BackgroundTransparency = 1,
	ImageTransparency = 0.84,
	Size = scale(1, 1),
	ScaleType = Enum.ScaleType.Tile,
	TileSize = off(94, 94),
	ZIndex = 4,
}, header)
new("UICorner", { CornerRadius = UDim.new(0, 12) }, studs)
local panelTitle = label(header, "FEED A PET", 14, 8, 232, 46, 34, white, 6)
local stock = label(header, "", 308, 11, 255, 40, 22, gold, 6)
local stage = box(panel, "Showcase", 17, 82, 315, 346, rgb(100, 77, 175), rgb(35, 31, 76), 4)
local petName = label(stage, "", 9, 6, 297, 36, 25, gold, 6)
local detail = label(stage, "", 10, 154, 295, 23, 17, white, 6)
local meter = box(stage, "Meter", 15, 181, 285, 30, ink, rgb(40, 40, 64), 5)
local preview = box(meter, "Next", 0, 0, 0, 30, gold, rgb(227, 135, 56), 5)
local projection = label(stage, "", 9, 215, 297, 21, 17, gold, 6)
local meterFill = box(meter, "Growth", 0, 0, 0, 30, lime, rgb(60, 186, 60), 6)
local stat = label(meter, "", 0, 0, 285, 30, 17, white, 7)
local list = new("ScrollingFrame", {
	Name = "Companions",
	Position = off(346, 85),
	Size = off(351, 337),
	CanvasSize = off(0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 6,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 5,
}, panel)
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, list)
local art
local function fit()
	local size = screen.AbsoluteSize
	local portrait = size.X < size.Y
	local width, height = if portrait then 356 else 710, if portrait then 676 else 448
	panel.Size = off(width, height)
	header.Size = off(width, 64)
	panelTitle.Size = off(if portrait then 60 else 232, 46)
	panelTitle.Text = if portrait then "FEED" else "FEED A PET"
	stock.Position = off(if portrait then 120 else 308, 11)
	stock.Size = off(if portrait then 96 else 255, 40)
	if art then
		art.Position = off(stock.Position.X.Offset - 53, 4)
	end
	stage.Position = off(if portrait then 20 else 17, 82)
	list.Position = if portrait then off(14, 439) else off(346, 85)
	list.Size = if portrait then off(330, 226) else off(351, 337)
	pop.Scale = math.clamp(math.min((size.X - 26) / width, (size.Y - 54) / height), 0.35, 1.15)
end
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
local selected, foodIndex, showPet, submit
local pending = false
local function close()
	if pending then
		return
	end
	screen.Enabled = false
	Feedback.Close()
end
Kit.Close(header, { position = UDim2.new(1, -12, 0, 29), px = 44, z = 9, onClick = close })
veil.Activated:Connect(close)
local amount, activeXP, availableFruit = 1, 0, 0
local portions = {}
local function syncButton(count, xp)
	local row = Farm.Crops[foodIndex]
	stock.Text = row.Fruit .. "   ×" .. count
	local used, gain = Farm.Portion(foodIndex, xp, count, amount)
	local can = used > 0 and selected ~= nil
	for qty, control in portions do
		control.setColors(if qty == amount then Kit.C.Blue else Kit.C.Grey)
	end
	submit.setColors(if can then Kit.C.Green elseif count == 0 then Kit.C.Blue else Kit.C.Grey)
	submit.setText(
		if not selected
			then "NO PETS"
			elseif xp >= Farm.MaxXP then "FULLY GROWN"
			elseif count <= 0 then "MORE FRUIT"
			else string.format("FEED   ×%d    +%d XP", used, gain)
	)
	projection.Text = if xp >= Farm.MaxXP
		then "★  Maximum size"
		elseif not can then "Pick another fruit"
		else string.format("Size   %.3f×  →  %.3f×", Farm.Scale(xp), Farm.Scale(xp + gain))
	preview.Size = scale((xp + gain) / Farm.MaxXP, 1)
end
local function stats(xp, count)
	activeXP, availableFruit = xp, count
	local n = Farm.Scale(xp)
	stat.Text = string.format("%d / %d XP   •   %.3f×", xp, Farm.MaxXP, n)
	Tween:Create(meterFill, TweenInfo.new(0.24), { Size = scale(xp / Farm.MaxXP, 1) }):Play()
	syncButton(count, xp)
	if showPet then
		local side = math.floor(93 + 31 * (n - 1))
		Tween:Create(showPet, TweenInfo.new(0.22, Enum.EasingStyle.Back), { Size = off(side, side) }):Play()
	end
end
for n, qty in { 1, 5, 10 } do
	portions[qty] = button(stage, "Portion" .. qty, "×" .. qty, 17 + (n - 1) * 96, 242, 88, 34, Kit.C.Grey, function()
		if pending or not selected then
			return
		end
		amount = qty
		syncButton(availableFruit, activeXP)
	end)
end
local function updateFruit()
	if art then
		art:Destroy()
		art = nil
	end
	local src = food:FindFirstChild(Farm.Crops[foodIndex].Fruit)
	if src then
		art = modelView(header, src, 0, 0, 56, 56, nil)
		art.Position = UDim2.new(0, stock.Position.X.Offset - 53, 0, 4)
		art.ZIndex = 7
	end
end
local swapBox = new(
	"Frame",
	{ Position = UDim2.new(1, -131, 0, 11), Size = off(58, 38), BackgroundTransparency = 1, ZIndex = 7 },
	header
)
button(swapBox, "SwitchFruit", ">", 0, 0, 58, 38, Kit.C.Blue, function()
	if pending or not selected then
		return
	end
	for offset = 1, #Farm.Crops - 1 do
		local index = (foodIndex - 1 + offset) % #Farm.Crops + 1
		local count = player:GetAttribute("Fruit" .. index) or 0
		if count > 0 then
			foodIndex = index
			amount = 1
			updateFruit()
			stats(activeXP, count)
			return
		end
	end
	close()
	bag()
end)
submit = button(stage, "Give", "FEED", 17, 285, 281, 45, Kit.C.Green, function()
	if pending or not selected then
		return
	end
	if availableFruit <= 0 then
		close()
		bag()
		return
	end
	if not selected.Parent then
		close()
		return
	end
	if activeXP >= Farm.MaxXP then
		return
	end
	pending = true
	local requested = Farm.Portion(foodIndex, activeXP, availableFruit, amount)
	if requested == 0 then
		pending = false
		return
	end
	local result = call("Feed", selected.Name, foodIndex, amount, requested)
	if result.ok then
		stats(result.xp, result.left)
		Feedback.Play("FruitPop", 1 + result.xp / Farm.MaxXP * 0.28)
		if result.xp == Farm.MaxXP then
			Feedback.Play("FruitBonus")
			burst(stage, "★ FULLY GROWN", gold)
		else
			burst(stage, "+" .. result.gain .. " XP", lime)
		end
		local line = list:FindFirstChild(selected.Name)
		if line then
			line.Growth.Text = string.format("%.3f×", Farm.Scale(result.xp))
		end
	else
		stats(selected:GetAttribute("GrowthXP") or activeXP, player:GetAttribute("Fruit" .. foodIndex) or 0)
		Notice.Show("FRUIT", result.why, "warn", 2)
	end
	task.wait(0.22)
	pending = false
end)
local function choose(item)
	if pending or not item.Parent then
		return
	end
	local spec = Pets.Get(item.Value)
	if not spec then
		return
	end
	if showPet then
		showPet:Destroy()
	end
	local last = selected and list:FindFirstChild(selected.Name)
	if last then
		last.BackgroundColor3 = rgb(61, 56, 94)
	end
	selected = item
	local line = list:FindFirstChild(item.Name)
	if line then
		line.BackgroundColor3 = rgb(56, 131, 110)
	end
	petName.Text = spec.DisplayName
	detail.Text = spec.Rarity
		.. "   •   "
		.. (item:GetAttribute("Size") or "Normal")
		.. "   •   "
		.. (item:GetAttribute("Visual") or "Normal")
	local src = RS.Assets.Pets:FindFirstChild(item.Value)
	showPet = modelView(stage, src, 157, 95, 98, 98, item.Value)
	showPet.AnchorPoint = Vector2.new(0.5, 0.5)
	stats(item:GetAttribute("GrowthXP") or 0, player:GetAttribute("Fruit" .. foodIndex) or 0)
end
feed.Event:Connect(function(i, preferred)
	if pending or not Farm.Crops[i] then
		return
	end
	local inv = player:FindFirstChild("PetInventory")
	if not inv then
		return
	end
	local available = {}
	for _, item in inv:GetChildren() do
		if item:IsA("StringValue") and Pets.Get(item.Value) then
			table.insert(available, item)
		end
	end
	if #available == 0 then
		Notice.Show("FRUIT", "Hatch a pet before feeding.", "info", 3)
		return
	end
	local held = player:GetAttribute("CarriedPetUid")
	local first = preferred or held
	table.sort(available, function(a, b)
		if a == b then
			return false
		end
		if a.Name == first then
			return true
		end
		if b.Name == first then
			return false
		end
		local ai, bi = a:GetAttribute("Income") or 0, b:GetAttribute("Income") or 0
		return if ai == bi then a.Name < b.Name else ai > bi
	end)
	foodIndex = i
	amount = 1
	closeBook()
	local placed = string.split(player:GetAttribute("PlacedPets") or "", ",")
	for _, o in list:GetChildren() do
		if o:IsA("GuiObject") then
			o:Destroy()
		end
	end
	for n, item in available do
		local spec = Pets.Get(item.Value)
		local loc = if item.Name == held then "Held" elseif table.find(placed, item.Name) then "Base" else "Bag"
		local line = new("TextButton", {
			Name = item.Name,
			Size = UDim2.new(1, -10, 0, 64),
			Text = "",
			LayoutOrder = n,
			BackgroundColor3 = rgb(61, 56, 94),
			BorderSizePixel = 0,
			ZIndex = 5,
		}, list)
		new("UICorner", { CornerRadius = UDim.new(0, 10) }, line)
		label(line, spec.DisplayName, 7, 5, 220, 27, 21, white, 6)
		label(
			line,
			loc .. "   •   " .. spec.Rarity .. "   •   #" .. string.sub(item.Name, 1, 5),
			9,
			34,
			215,
			22,
			15,
			gold,
			6
		)
		local value = label(
			line,
			string.format("%.3f×", Farm.Scale(item:GetAttribute("GrowthXP"))),
			228,
			11,
			104,
			42,
			20,
			lime,
			6
		)
		value.Name = "Growth"
		line.Activated:Connect(function()
			choose(item)
		end)
	end
	list.CanvasPosition = Vector2.zero
	screen.Enabled = true
	fit()
	updateFruit()
	choose(available[1])
	Feedback.Open()
end)
input.InputBegan:Connect(function(key)
	if key.KeyCode == Enum.KeyCode.Escape or key.KeyCode == Enum.KeyCode.ButtonB then
		if atlas.Enabled then
			closeBook()
		elseif screen.Enabled then
			close()
		end
	end
end)
player.CharacterRemoving:Connect(function()
	screen.Enabled = false
end)
