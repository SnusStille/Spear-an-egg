-- Orchard • world feedback and transport. Rewards always come from FarmService.
local RS = game:GetService("ReplicatedStorage")
local player = game:GetService("Players").LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local input = game:GetService("UserInputService")
local guiService = game:GetService("GuiService")
local run = game:GetService("RunService")
local Tween = game:GetService("TweenService")
local shared = RS:WaitForChild("Shared")
local Num = require(shared:WaitForChild("NumberFormat"))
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
local function mastery(i)
	return (player:GetAttribute("Harvests" .. i) or 0) >= Farm.Need(i)
end

local function power(i)
	return Num.Abbreviate(Farm.Crops[i].Power) .. " Power"
end

-- Adapted from MealFx.elastic, MealFx.sparkles and the Gold leaf emitters
-- in the supplied tree place. Only short local effects, no replicated debris.
local function elastic(t)
	if t <= 0 or t >= 1 then
		return math.clamp(t, 0, 1)
	end
	return 2 ^ (-10 * t) * math.sin((10 * t - 0.75) * 2.0943951023931953) + 1
end
local function scatter(at, tint, count, leaves)
	if guiService.ReducedMotionEnabled then
		return
	end
	local a = Instance.new("Attachment")
	a.Position = at
	a.Parent = workspace.Terrain
	game:GetService("Debris"):AddItem(a, 1.8)
	local fx = Instance.new("ParticleEmitter")
	fx.Texture = if leaves then "rbxassetid://104213452980531" else "rbxasset://textures/particles/sparkles_main.dds"
	fx.Color = ColorSequence.new(tint, if leaves then rgb(251, 187, 78) else white)
	fx.LightEmission = if leaves then 0.35 else 0.75
	fx.Size = if leaves
		then NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, 1.02),
			NumberSequenceKeypoint.new(0.55, 0.49),
			NumberSequenceKeypoint.new(1, 0),
		})
		else NumberSequence.new(0.86, 0)
	fx.Speed = NumberRange.new(5, 11)
	fx.SpreadAngle = Vector2.new(180, 180)
	fx.Lifetime = if leaves then NumberRange.new(0.85, 1.5) else NumberRange.new(0.4, 0.8)
	fx.Acceleration = Vector3.new(0, if leaves then -10 else 1, 0)
	fx.RotSpeed = NumberRange.new(-136, 136)
	fx.Rate = 0
	fx.Parent = a
	fx:Emit(count)
end
local function box(parent, name, x, y, w, h, top, bottom, z)
	local frame = new("Frame", {
		Name = name,
		Position = off(x, y),
		Size = off(w, h),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = z or 1,
	}, parent)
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
	local vp = new("ViewportFrame", {
		Position = off(x, y),
		Size = off(w, h),
		BackgroundTransparency = 1,
		Ambient = rgb(202, 204, 218),
		LightColor = white,
		ZIndex = 4,
	}, parent)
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
-- Keep the actual inventory entry, not a species name. A duplicate or a
-- replacement after a sale must never inherit someone else's feeding route.
local route, basketReady
local function routeReady()
	if not route then
		return false
	end
	if not route.item.Parent or route.item.Parent ~= player:FindFirstChild("PetInventory") then
		route = nil
		return false
	end
	return (player:GetAttribute("Fruit" .. route.index) or 0) > 0
end
local basket = button(bar, "Basket", "FRUIT", 333, 10, 84, 36, Kit.C.Green, function()
	if routeReady() then
		local target = route
		route = nil
		feed:Fire(target.index, target.item.Name)
	else
		bag()
	end
end)
local counter = label(bar, "", 250, 48, 167, 22, 16, gold)
local function layout()
	local w = hud.AbsoluteSize.X
	sizeUI.Scale = math.clamp(math.min((w - 105) / 428, hud.AbsoluteSize.Y / 620), 0.63, 1)
	bar.Position = UDim2.new(0.5, 0, 0, if w < 1320 then math.max(56, guiService.TopbarInset.Height) + 69 else 74)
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
local atlas = new("ScreenGui", {
	Name = "GroveMap",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 68,
	Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, gui)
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
local pattern = new("ImageLabel", {
	Image = Kit.STUDS,
	Size = scale(1, 1),
	BackgroundTransparency = 1,
	ImageTransparency = 0.84,
	ScaleType = Enum.ScaleType.Tile,
	TileSize = off(94, 94),
	ZIndex = 4,
}, cover)
new("UICorner", { CornerRadius = UDim.new(0, 12) }, pattern)
local coverTitle = label(cover, "GROVES", 9, 7, 119, 46, 25, white, 5)
local unlockedCount = label(cover, "", 0, 10, 222, 42, 21, gold, 5)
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
local album = false
local page = 1
local albumTab, trialTab
local pages = math.ceil(#Farm.Crops / 6)
local cards = {}
local paging = new("Frame", {
	Name = "Pages",
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 52),
	Position = UDim2.new(0, 0, 1, -57),
	ZIndex = 5,
}, book)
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
	unlockedCount.Visible = width >= 700
	for k, card in cards do
		card.Position = off(12 + ((k - 1) % cols) * 256, 72 + math.floor((k - 1) / cols) * 169)
	end
end
atlas:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitBook)
local visit
local function drawBook()
	pages = math.ceil((if album then #Farm.Shells else #Farm.Crops) / 6)
	for _, v in cards do
		v:Destroy()
	end
	table.clear(cards)
	local top = player:GetAttribute("FarmZone") or 1
	local current = if root() then Farm.Zone(root().Position.X) else top
	local n = player:GetAttribute("BloomDry") or 0
	local completed = 0
	for i in Farm.Crops do
		if mastery(i) then
			completed += 1
		end
	end
	coverTitle.Text = if album then "SHELLS" else "GROVES"
	albumTab.setText(if album then "MAP" else "SHELLS")
	trialTab.setText(if player:GetAttribute("Circuit") then "STOP" else "CIRCUIT")
	if album then
		local kit = RS:FindFirstChild("Shells")
		local key = player:GetAttribute("OrchardShell")
		unlockedCount.Text = completed .. "/29 mastered"
		stepText.Text = "A companion for your shoulder"
		tip.Text = "Purely cosmetic   •   Tap again to remove"
		for k = 1, 6 do
			local i = (page - 1) * 6 + k
			local skin = Farm.Shells[i]
			if not skin then
				break
			end
			local on = key == skin.Key
			local can = completed >= skin.Need
			local panel = box(
				book,
				skin.Key,
				0,
				0,
				248,
				158,
				if on then rgb(35, 149, 139) else Color3.fromHSV((0.56 + i * 0.105) % 1, 0.62, 0.65),
				rgb(25, 19, 49),
				4
			)
			cards[k] = panel
			local source = kit and kit:FindFirstChild(skin.Key)
			if source then
				modelView(panel, source, 3, 7, 111, 98)
			end
			label(panel, skin.Name, 105, 14, 137, 37, 19, white, 6)
			label(panel, math.min(completed, skin.Need) .. " / " .. skin.Need, 110, 52, 124, 23, 20, gold, 6)
			label(panel, "MASTERY", 110, 76, 124, 19, 14, white, 6)
			if can then
				button(
					panel,
					"Wear" .. i,
					if on then "REMOVE" else "EQUIP",
					9,
					109,
					230,
					39,
					if on then Kit.C.Grey else Kit.C.Green,
					function()
						local keyToWear = if on then "" else skin.Key
						local result = call("Shell", keyToWear)
						if result.ok then
							closeBook()
							Feedback.Play("Upgrade")
							Notice.Show("SHELLS", if on then "Companion removed" else skin.Name .. " equipped", "ok", 2)
						else
							Notice.Show("SHELLS", result.why, "warn", 3)
						end
					end
				)
			else
				label(panel, "Master " .. (skin.Need - completed) .. " more", 6, 107, 236, 38, 19, white, 6)
			end
		end
		fitBook()
		return
	end
	local stamps = player:GetAttribute("BasketCount") or 0
	local mask = player:GetAttribute("BasketMask") or 0
	unlockedCount.Text =
		string.format("%s Power   •   %d/%d", Num.Abbreviate(player:GetAttribute("Power") or 0), top, #Farm.Crops)
	stepText.Text = if stamps >= 5
		then "✓ Daily basket   •   Sunbloom earned"
		else string.format("Daily basket   •   %d/5 fruits → ✿", stamps)
	local record = player:GetAttribute("LapBest" .. current) or 0
	tip.Text = string.format("★ 2%% bloom   •   guaranteed in %d", Farm.BloomGuarantee - n)
		.. (if record > 0 then string.format("  •  Best %.2fs", record / 1000) else "")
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
		label(
			panel,
			(if bit32.btest(mask, bit32.lshift(1, i - 1)) then "✓ " else "")
				.. string.format("%02d   %s", i, row.Name),
			7,
			3,
			234,
			30,
			21,
			white,
			6
		)
		local src = food:FindFirstChild(row.Fruit)
		if src then
			local picture = modelView(panel, src, 6, 30, 90, 81, nil)
			if not open then
				picture.ImageColor3 = rgb(141, 150, 179)
			end
		end
		local best = player:GetAttribute("LapBest" .. i)
		local medal = Farm.Medal(best)
		if medal then
			local tint = if medal == "GOLD"
				then gold
				elseif medal == "SILVER" then rgb(199, 226, 255)
				else rgb(255, 176, 120)
			local badge = box(panel, "Medal" .. i, 6, 82, 87, 21, ink, rgb(29, 22, 53), 6)
			label(badge, ("%s  %.2fs"):format(medal, best / 1000), 2, 0, 83, 21, 14, tint, 7)
		end
		label(panel, row.Fruit, 94, 34, 145, 26, 19, if open then gold else white, 6)
		label(
			panel,
			(if mastery(i) then "★ " else "") .. "+" .. Farm.Yield(i, nil, mastery(i)) .. " XP",
			94,
			61,
			145,
			22,
			18,
			lime,
			6
		)
		local owned = player:GetAttribute("Fruit" .. i) or 0
		label(
			panel,
			if open
				then owned
					.. " in bag  •  "
					.. math.min(player:GetAttribute("Harvests" .. i) or 0, Farm.Need(i))
					.. "/"
					.. Farm.Need(i)
				else "Train at Base",
			94,
			84,
			145,
			20,
			15,
			white,
			6
		)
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
			local requirement = power(i)
			label(plate, "🔒  " .. requirement, 6, 2, 218, 34, 16, white, 7)
		end
	end
	fitBook()
end
albumTab = button(cover, "Shells", "SHELLS", 130, 10, 104, 41, Kit.C.Blue, function()
	album = not album
	page = 1
	drawBook()
end)
trialTab = button(cover, "Circuit", "CIRCUIT", 240, 10, 114, 41, Kit.C.Green, function()
	local result = call("Circuit")
	if not result.ok then
		Notice.Show("CIRCUIT", result.why, "warn", 3)
		return
	end
	closeBook()
	if not result.stopped then
		local best = player:GetAttribute("LapBest" .. result.zone) or 0
		Notice.Show(
			"SPEAR CIRCUIT",
			"Hit all five   •   Gold ≤6s   •   Silver ≤10s"
				.. (if best > 0 then string.format("   •   Best %.2fs", best / 1000) else ""),
			"info",
			3
		)
	end
end)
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
	album = false
	page = math.ceil((if root() then Farm.Zone(root().Position.X) else (player:GetAttribute("FarmZone") or 1)) / 6)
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
local function spawnFruit(i, at, giant, regrowing)
	local src = food:FindFirstChild(Farm.Crops[i].Fruit)
	if not src or not src.PrimaryPart then
		return
	end
	local f = src:Clone()
	local _, s = f:GetBoundingBox()
	local full = f:GetScale() * (if giant then 7.5 else 4.8) / math.max(s.X, s.Y, s.Z, 0.1)
	f:ScaleTo(full)
	local bounds = f:GetBoundingBox()
	f:PivotTo(f:GetPivot() + at - bounds.Position)
	f.Parent = workspace
	if giant then
		new("Highlight", {
			Adornee = f,
			FillColor = rgb(59, 223, 255),
			FillTransparency = 0.72,
			OutlineColor = rgb(131, 253, 255),
			DepthMode = Enum.HighlightDepthMode.Occluded,
		}, f)
	end
	if regrowing and not guiService.ReducedMotionEnabled then
		task.spawn(function()
			local start = os.clock()
			repeat
				if not f.Parent or f:GetAttribute("Harvested") then
					return
				end
				local t = math.clamp((os.clock() - start) / 0.68, 0, 1)
				f:ScaleTo(math.max(0.01, full * (0.15 + 0.85 * elastic(t))))
				local pivot = f:GetBoundingBox()
				f:PivotTo(f:GetPivot() + at - pivot.Position)
				if t >= 1 then
					break
				end
				run.RenderStepped:Wait()
			until false
		end)
	end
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
	local giant = not locked and remain <= 0 and Farm.GiantTree(v.i, now()) == v.id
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
		then "🔒  " .. power(v.i)
		elseif remain > 0 then "↻  " .. math.ceil(remain) .. "s"
		elseif giant then "GIANT  •  2× XP"
		elseif sunny then "★  2×  " .. row.Fruit
		else row.Fruit
	v.tag.TextColor3 = if locked
		then rgb(220, 215, 220)
		elseif giant then rgb(117, 251, 255)
		elseif remain > 0 or sunny then gold
		else white
	v.track.Visible = not locked and remain <= 0
	v.fill.Size = scale(hp / row.HP, 1)
	if v.aimed and not locked and remain <= 0 then
		v.tag.Text = (if sunny then "★ 2×   " elseif giant then "GIANT  " else "")
			.. row.Fruit
			.. "   "
			.. hp
			.. "/"
			.. row.HP
		v.tag.TextColor3 = if sunny then gold else lime
	end
	if player:GetAttribute("Circuit") == v.i then
		local marked = bit32.btest(player:GetAttribute("CircuitHits") or 0, bit32.lshift(1, (v.id - 1) % 5))
		v.tag.Text = if marked then "✓  HIT" else "◎  " .. row.Fruit
		v.tag.TextColor3 = if marked then lime else gold
	end
	if remain > 0 then
		if v.fruit then
			v.fruit:Destroy()
			v.fruit = nil
		end
		v.regrowing = true
	elseif not v.fruit or v.giant ~= giant then
		if v.fruit then
			v.fruit:Destroy()
		end
		v.fruit = spawnFruit(v.i, v.at, giant, v.regrowing or giant)
		v.giant = giant
		v.regrowing = false
	end
end

local chain, chainUntil = 0, 0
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
	local n = player:GetAttribute("Harvests" .. i) or 0
	local ready = routeReady()
	if ready ~= basketReady then
		basketReady = ready
		basket.setText(if ready then "FEED" else "FRUIT")
	end
	title.Text = string.upper(Farm.Crops[i].Name)
	counter.Text = string.format(
		"%d/%d    ★ 2×  %02ds",
		player:GetAttribute("FarmCount") or 0,
		Farm.Capacity,
		60 - math.floor(now()) % 60
	)
	message.Text = if ready
		then "♥  Favorite ready   →"
		elseif
			player:GetAttribute("SpearHandlingState") == "Holstered"
			or (player:GetAttribute("CarriedPetUid") or "") ~= ""
		then "Select your spear   •   Slot 1"
		elseif (player:GetAttribute("FarmCount") or 0) >= Farm.Capacity then "Bag full! Feed a pet →"
		elseif i > zone then "Train to " .. power(i)
		elseif route and route.index == i then "♥  Harvest " .. Farm.Crops[i].Fruit
		elseif os.clock() < chainUntil and chain > 0 then string.format(
			"Streak %d   •   %s",
			chain,
			if chain % 4 == 3
				then "Next hit critical!"
				elseif chain % 4 == 0 then "Critical!"
				else (4 - chain % 4) .. " to critical"
		)
		elseif Farm.GiantTree(i, now()) and math.floor(now()) % 6 < 3 then "GIANT   •   2× XP   •   "
			.. (45 - math.floor(now()) % 180)
			.. "s"
		elseif n < Farm.Need(i) then string.format("Mastery %d/%d   •   +25%% XP", n, Farm.Need(i))
		elseif zone < #Farm.Crops then "★ Mastered   •   Next: " .. power(zone + 1)
		else "★ Mastered   •   +25% XP"
	progress.Size = scale(math.min(n / Farm.Need(i), 1), 1)
	if player:GetAttribute("Circuit") == i then
		local count = 0
		local mask = player:GetAttribute("CircuitHits") or 0
		for bit = 0, 4 do
			if bit32.btest(mask, bit32.lshift(1, bit)) then
				count += 1
			end
		end
		title.Text = ("CIRCUIT    %.1fs"):format(math.max(0, now() - (player:GetAttribute("CircuitStart") or now())))
		message.Text = ("Hit each tree   •   %d/5"):format(count)
		progress.Size = scale(count / 5, 1)
	end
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
		route = nil
		Feedback.Play("Popup")
		local cam = workspace.CurrentCamera
		if cam then
			cam.CFrame = CFrame.lookAt(reply.at + Vector3.new(-5, 5, 0), reply.at + Vector3.new(14, 3, 0))
		end
		Notice.Show(Farm.Crops[reply.zone].Name, "★ Double fruit   •   2% chance of Sunbloom", "info", 3)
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
player:GetAttributeChangedSignal("BasketMask"):Connect(function()
	if atlas.Enabled then
		drawBook()
	end
end)
local lastZone = player:GetAttribute("FarmZone")
player:GetAttributeChangedSignal("FarmZone"):Connect(function()
	local current = player:GetAttribute("FarmZone") or 1
	if lastZone and current > lastZone then
		Notice.Show("NEW FRUIT", Farm.Crops[current].Fruit .. "   •   Visit Farm", "ok", 3)
		Feedback.Play("FruitBonus")
	end
	lastZone = current
	if atlas.Enabled then
		drawBook()
	end
end)
local function sync()
	if not player:GetAttribute("InFarm") then
		route = nil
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
	chain, chainUntil = result.chain or 0, os.clock() + Farm.ChainTime
	if result.lap then
		Feedback.Play("LevelUp")
		Notice.Show(
			Farm.Medal(result.lap) .. (if result.record then "   •   PERSONAL BEST" else "   •   CIRCUIT COMPLETE"),
			("5/5   •   %.2fs   •   Best %.2fs"):format(result.lap / 1000, result.best / 1000),
			"ok",
			4
		)
	end
	if not v.tree.Parent or not root() then
		return
	end
	scatter(v.at, if result.critical then gold else lime, if result.ready then 14 else 6, true)
	if result.ready then
		scatter(v.at, if result.giant then rgb(110, 235, 255) else gold, 12, false)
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
			then (if result.amount == 2 then "★ +2 " elseif result.giant then "GIANT +1 " else "+1 ")
				.. Farm.Crops[v.i].Fruit
			else (if result.critical then "CRIT! " else "") .. "-" .. result.damage,
		if result.ready or result.critical then gold else white
	)
	game:GetService("Debris"):AddItem(at, 0.9)
	Feedback.Play("FruitHit", if result.critical then 1.24 else 1)
	if result.critical or result.amount == 2 then
		Feedback.Play("FruitBonus")
	end
	if result.basket then
		Feedback.Play("FruitBonus")
		Notice.Show(
			"DAILY BASKET",
			if result.bloom
				then "Double win!  +2 Sunblooms   •   Inventory → Items"
				else "5 different fruits!   +1 Sunbloom   •   Inventory → Items",
			"ok",
			5
		)
	elseif result.bloom then
		Feedback.Play("FruitBonus")
		Notice.Show("✿ SUNBLOOM", "Inventory → Items   •   1.35× pet income", "ok", 5)
	elseif result.mastered then
		Notice.Show("★ GROVE MASTERED", Farm.Crops[v.i].Fruit .. " now grants +25% XP!", "ok", 3)
	elseif result.giant then
		Notice.Show("GIANT FRUIT", "Double growth XP   •   Served first", "info", 2)
	elseif result.stamps then
		Notice.Show("DAILY BASKET", result.stamps .. "/5 different fruits   •   Earn a Sunbloom", "info", 2.4)
	end
	if not result.ready or not v.fruit then
		return
	end
	local fruit = v.fruit
	fruit:SetAttribute("Harvested", true)
	if focus == v then
		setFocus(nil)
	end
	clearSun(v)
	v.fruit = nil
	game:GetService("Debris"):AddItem(fruit, 1.6)
	-- Adapt TreeDrops' rotating flight, bounce and magnet pickup to a spear.
	-- The reward has already been granted, independent of this animation.
	local function drop(model, side)
		local from = model:GetPivot()
		local landing = Vector3.new(from.X + side * 2.7, Farm.Y + 2, from.Z + side * 2)
		local start = os.clock()
		local landed = false
		while model.Parent and root() and not guiService.ReducedMotionEnabled do
			local t = math.clamp((os.clock() - start) / 0.92, 0, 1)
			local pos
			if t < 0.51 then
				local f = t / 0.51
				pos = from.Position:Lerp(landing, f * f) + Vector3.yAxis * math.sin(math.pi * f) * 1.6
			elseif t < 0.64 then
				if not landed then
					landed = true
					Feedback.Play("FruitThud")
				end
				pos = landing + Vector3.yAxis * math.sin(math.pi * (t - 0.51) / 0.13) * 1.2
			else
				local q = (t - 0.64) / 0.36
				pos = landing:Lerp(root().Position, q * q) + Vector3.yAxis * math.sin(q * math.pi) * 4
			end
			model:PivotTo(CFrame.new(pos) * CFrame.Angles(0, t * 2.2 + side * t * 2, 0) * from.Rotation)
			if t >= 1 then
				break
			end
			run.RenderStepped:Wait()
		end
		model:Destroy()
		if root() then
			scatter(root().Position, gold, 8, false)
		end
		Feedback.Play("FruitPop", if result.amount == 2 then 1.18 else 1)
	end
	if result.amount == 2 and not guiService.ReducedMotionEnabled then
		local extra = fruit:Clone()
		extra.Parent = workspace
		game:GetService("Debris"):AddItem(extra, 1.6)
		task.spawn(drop, extra, -1)
	end
	task.spawn(drop, fruit, if result.amount == 2 then 1 else 0)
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
	if v.i > (player:GetAttribute("FarmZone") or 1) then
		nextShot = os.clock() + 1
		Notice.Show("SPEAR TRAINING", Farm.Crops[v.i].Fruit .. " needs " .. power(v.i) .. ". Train at Base.", "warn", 2)
		return
	end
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
local blooming, confirmUid = false, nil
local bloomText = label(stage, "", 9, 241, 297, 34, 17, gold, 7)
bloomText.Visible = false
local flavor = label(stage, "", 9, 39, 297, 18, 14, lime, 7)
local function fit()
	local size = screen.AbsoluteSize
	local portrait = size.X < size.Y
	local width, height = if portrait then 356 else 710, if portrait then 676 else 448
	panel.Size = off(width, height)
	header.Size = off(width, 64)
	panelTitle.Size = off(if portrait then 60 else 232, 46)
	panelTitle.Text = if blooming
		then (if portrait then "✿" else "SUNBLOOM")
		elseif portrait then "FEED"
		else "FEED A PET"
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
local quoted, quotedXP = 0, 0
local function routeOption()
	if foodIndex > (player:GetAttribute("FarmZone") or 1) then
		return "LOCKED", "Train to " .. power(foodIndex)
	end
	if (player:GetAttribute("FarmCount") or 0) >= Farm.Capacity then
		return "OPEN BAG", "Bag full   •   Use another fruit"
	end
	if player:GetAttribute("Circuit") then
		return "IN CIRCUIT", "Finish or stop your circuit first"
	end
	return "VISIT GROVE", Farm.Crops[foodIndex].Name .. "   •   +25% XP"
end
local function syncButton(count, xp)
	if blooming then
		local n = player:GetAttribute("Sunblooms") or 0
		local owned = selected:GetAttribute("Sunbloom")
		local income = selected:GetAttribute("Income") or 0
		stock.Text = "×" .. n
		flavor.Text = "SUNBLOOM    •    Permanent"
		bloomText.Text = if owned then "This pet is already in bloom" else "Consumes 1   •   Locks this pet"
		projection.Text = if owned
			then "1.35× income active"
			else "$"
				.. Num.Abbreviate(income)
				.. "/s   →   $"
				.. Num.Abbreviate(income * Farm.BloomMultiplier)
				.. "/s"
		submit.setText(
			if owned
				then "APPLIED"
				elseif n < 1 then "NO SUNBLOOMS"
				elseif confirmUid == selected.Name then "CONFIRM   •   USE 1"
				else "APPLY   1.35×"
		)
		submit.setColors(if owned or n < 1 then Kit.C.Grey elseif confirmUid then Kit.C.Green else Kit.C.Blue)
		preview.Size = scale(xp / Farm.MaxXP, 1)
		return
	end
	local row = Farm.Crops[foodIndex]
	stock.Text = row.Fruit .. "   ×" .. count
	local fav = Farm.Favorite(selected.Value)
	local giant = player:GetAttribute("GiantFruit" .. foodIndex) or 0
	local used, gain, large =
		Farm.Portion(foodIndex, xp, count, amount, giant, Farm.Yield(foodIndex, selected.Value, mastery(foodIndex)))
	quoted, quotedXP = used, gain
	flavor.Text = if fav == foodIndex
		then "♥  Favorite food   +25% XP"
		else "♥  " .. Farm.Crops[fav].Fruit .. "   ›   Tap for favorite"
	if giant > 0 then
		stock.Text = row.Fruit .. " ×" .. count .. "   •   " .. giant .. " giant"
	end
	local can = used > 0 and selected ~= nil
	for qty, control in portions do
		control.setColors(if qty == amount then Kit.C.Blue else Kit.C.Grey)
	end
	if fav == foodIndex and count == 0 and xp < Farm.MaxXP then
		local action, hint = routeOption()
		submit.setText(action)
		submit.setColors(if action == "VISIT GROVE" or action == "OPEN BAG" then Kit.C.Blue else Kit.C.Grey)
		projection.Text = hint
		preview.Size = scale(xp / Farm.MaxXP, 1)
		return
	end
	submit.setColors(if can then Kit.C.Green elseif count == 0 and xp < Farm.MaxXP then Kit.C.Blue else Kit.C.Grey)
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
		else string.format(
			"%s   %.3f×  →  %.3f×",
			if large > 0 then "GIANT" else Farm.Stage(xp + gain),
			Farm.Scale(xp),
			Farm.Scale(xp + gain)
		)
	preview.Size = scale((xp + gain) / Farm.MaxXP, 1)
end
local function stats(xp, count)
	activeXP, availableFruit = xp, count
	local n = Farm.Scale(xp)
	local gate = if xp < 400 then 400 elseif xp < 1500 then 1500 elseif xp < 4000 then 4000 else 8000
	stat.Text = if xp >= Farm.MaxXP
		then "LEGEND   •   1.900×"
		else string.format("%s   •   %d XP to %s", Farm.Stage(xp), gate - xp, Farm.Stage(gate))
	Tween:Create(meterFill, TweenInfo.new(0.24), { Size = scale(xp / Farm.MaxXP, 1) }):Play()
	syncButton(count, xp)
	if showPet then
		local side = math.floor(76 + 24 * (n - 1))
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
	local src = if blooming then RS:FindFirstChild("Sunbloom") else food:FindFirstChild(Farm.Crops[foodIndex].Fruit)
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
-- Tap the preference line to select that species' favourite portion.
local shortcut = new(
	"TextButton",
	{
		Name = "ServeFavorite",
		Position = flavor.Position,
		Size = flavor.Size,
		Text = "",
		BackgroundTransparency = 1,
		ZIndex = 9,
	},
	stage
)
shortcut.Activated:Connect(function()
	if pending or blooming or not selected then
		return
	end
	local index = Farm.Favorite(selected.Value)
	local count = player:GetAttribute("Fruit" .. index) or 0
	foodIndex, amount = index, 1
	updateFruit()
	stats(activeXP, count)
	Feedback.Play("Popup")
end)
submit = button(stage, "Give", "FEED", 17, 285, 281, 45, Kit.C.Green, function()
	if pending or not selected then
		return
	end
	if blooming then
		if not selected.Parent or selected:GetAttribute("Sunbloom") or (player:GetAttribute("Sunblooms") or 0) < 1 then
			return
		end
		if confirmUid ~= selected.Name then
			confirmUid = selected.Name
			syncButton(availableFruit, activeXP)
			return
		end
		pending = true
		local reply = call("Bloom", selected.Name, "Apply")
		pending = false
		confirmUid = nil
		if reply.ok then
			close()
			Feedback.Play("FruitBonus")
			if root() then
				scatter(root().Position, gold, 32, true)
			end
			Notice.Show(
				"✿ SUNBLOOM",
				petName.Text .. "   •   1.35×   •   $" .. Num.Abbreviate(reply.income) .. "/s",
				"ok",
				4
			)
		else
			syncButton(availableFruit, activeXP)
			Notice.Show("SUNBLOOM", reply.why, "warn", 2)
		end
		return
	end
	if not selected.Parent then
		close()
		return
	end
	if activeXP >= Farm.MaxXP then
		return
	end
	if availableFruit <= 0 then
		if foodIndex == Farm.Favorite(selected.Value) then
			local i, target, character = foodIndex, selected, player.Character
			local action = routeOption()
			if (player:GetAttribute("Fruit" .. i) or 0) > 0 or action == "LOCKED" or action == "IN CIRCUIT" then
				stats(activeXP, player:GetAttribute("Fruit" .. i) or 0)
				return
			end
			if action == "VISIT GROVE" then
				close()
				pending = true
				local ok = visit(i)
				pending = false
				if target.Parent and character == player.Character then
					if ok then
						route = { item = target, index = i }
					else
						feed:Fire(i, target.Name)
					end
				end
				return
			end
		end
		close()
		bag()
		return
	end
	pending = true
	local requested = quoted
	if requested == 0 then
		pending = false
		return
	end
	local result = call("Feed", selected.Name, foodIndex, amount, requested, quotedXP)
	if result.ok then
		local before = Farm.Stage(activeXP)
		stats(result.xp, result.left)
		Feedback.Play("FruitPop", 1 + result.xp / Farm.MaxXP * 0.28)
		if result.xp == Farm.MaxXP then
			Feedback.Play("FruitBonus")
			burst(stage, "★ FULLY GROWN", gold)
		elseif before ~= Farm.Stage(result.xp) then
			Feedback.Play("FruitBonus")
			burst(stage, "★ " .. string.upper(Farm.Stage(result.xp)), gold)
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
	confirmUid = nil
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
	showPet = modelView(stage, src, 157, 105, 78, 78, item.Value)
	showPet.AnchorPoint = Vector2.new(0.5, 0.5)
	stats(item:GetAttribute("GrowthXP") or 0, player:GetAttribute("Fruit" .. foodIndex) or 0)
end
feed.Event:Connect(function(i, preferred)
	if pending or (i ~= "Bloom" and not Farm.Crops[i]) then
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
	blooming = i == "Bloom"
	confirmUid = nil
	bloomText.Visible = blooming
	swapBox.Visible = not blooming
	for _, control in portions do
		control.holder.Visible = not blooming
	end
	foodIndex = if blooming then 1 else i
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
			if blooming
				then (if item:GetAttribute("Sunbloom")
					then "✿"
					else "$" .. Num.Abbreviate(item:GetAttribute("Income") or 0) .. "/s")
				else string.format("%.3f×", Farm.Scale(item:GetAttribute("GrowthXP"))),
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
	route = nil
	screen.Enabled = false
end)

-- The egg familiar is a lightweight local model. It has no physics, no hitbox
-- and never changes drops. Hide it in first person and during encounters.
task.spawn(function()
	local shells = RS:WaitForChild("Shells", 20)
	if not shells then
		return
	end
	local model, key, offset
	local elapsed = 0
	run.RenderStepped:Connect(function(dt)
		elapsed += dt
		if elapsed < 1 / 45 then
			return
		end
		local tick = elapsed
		elapsed = 0
		local id = player:GetAttribute("OrchardShell")
		local hrp = root()
		local camera = workspace.CurrentCamera
		local show = hrp
			and camera
			and id
			and id ~= ""
			and not player:GetAttribute("GiantEggFight")
			and not player:GetAttribute("RealmPreview")
			and not player:GetAttribute("IsThrowing")
			and not player:GetAttribute("InEncounter")
			and not player:GetAttribute("IsTraining")
			and (camera.CFrame.Position - hrp.Position).Magnitude > 3.5
		if key ~= id then
			if model then
				model:Destroy()
			end
			model, key = nil, nil
		end
		if not show then
			if model then
				model.Parent = nil
			end
			return
		end
		if not model then
			local template = shells:FindFirstChild(id)
			if not template or not template.PrimaryPart then
				return
			end
			model = template:Clone()
			key = id
			local _, span = model:GetBoundingBox()
			model:ScaleTo(model:GetScale() * 2.2 / math.max(span.X, span.Y, span.Z, 0.1))
			local cf = model:GetBoundingBox()
			offset = CFrame.new(model:GetPivot().Position - cf.Position)
		end
		local t = if guiService.ReducedMotionEnabled then 0 else os.clock()
		local target = hrp.CFrame
			* CFrame.new(-2.2, 1.35 + 0.17 * math.sin(2 * t), 1.85)
			* CFrame.Angles(0, 0.27 * math.sin(t), 0)
			* offset
		local current = model:GetPivot()
		local snap = not model.Parent
			or (current.Position - target.Position).Magnitude > 12
			or guiService.ReducedMotionEnabled
		model:PivotTo(if snap then target else current:Lerp(target, 1 - math.exp(-11 * tick)))
		model.Parent = workspace
	end)
end)
