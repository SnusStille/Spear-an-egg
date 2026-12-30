local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local IndexConfig = require(Shared:WaitForChild("IndexConfig"))
local IndexArt = require(Shared:WaitForChild("IndexArt"))
local ViewportModelCache = require(Shared:WaitForChild("ViewportModelCache"))
local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local IndexClaim = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("IndexClaim")

local rgb = Color3.fromRGB
local white = rgb(255, 255, 255)
local muted = rgb(171, 183, 213)
local ink = rgb(19, 21, 40)
local mint = rgb(92, 238, 174)
local gold = rgb(255, 215, 97)

local function new(kind, parent, props)
	local item = Instance.new(kind)
	for key, value in pairs(props) do
		item[key] = value
	end
	item.Parent = parent
	return item
end

local function round(item, radius)
	new("UICorner", item, { CornerRadius = UDim.new(0, radius) })
end

local function box(parent, name, position, size, color, radius, button)
	local item = new(if button then "TextButton" else "Frame", parent, {
		Name = name,
		Position = position,
		Size = size,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
	})
	if button then
		item.Text = ""
	end
	round(item, radius)
	return item
end

local function label(parent, text, position, size, color, maxSize, left)
	local item = new("TextLabel", parent, {
		BackgroundTransparency = 1,
		Position = position,
		Size = size,
		Font = Enum.Font.FredokaOne,
		Text = text,
		TextColor3 = color,
		TextScaled = true,
		TextXAlignment = if left then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center,
	})
	new("UITextSizeConstraint", item, { MaxTextSize = maxSize })
	return item
end

local function gradient(item, top, bottom)
	new("UIGradient", item, { Color = ColorSequence.new(top, bottom), Rotation = 90 })
end

local gui = new("ScreenGui", player:WaitForChild("PlayerGui"), {
	Name = "PetIndexGui",
	ResetOnSpawn = false,
	Enabled = false,
	DisplayOrder = 30,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local backdrop = new("TextButton", gui, {
	Name = "Backdrop",
	Text = "",
	AutoButtonColor = false,
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = rgb(8, 8, 22),
	BackgroundTransparency = 0.35,
})
local panel = box(gui, "Index", UDim2.fromScale(0.5, 0.5), UDim2.new(1, -16, 1, -16), ink, 18)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Active = true
new("UISizeConstraint", panel, { MaxSize = Vector2.new(920, 660) })
new("UIStroke", panel, { Color = rgb(82, 89, 134), Thickness = 2 })
local closeBtn = box(panel, "Close", UDim2.new(1, -50, 0, 10), UDim2.fromOffset(40, 40), rgb(231, 71, 91), 12, true)
label(closeBtn, "X", UDim2.new(), UDim2.fromScale(1, 1), white, 23)
local title = label(panel, "ANIMAL INDEX", UDim2.fromOffset(16, 8), UDim2.new(1, -210, 0, 28), white, 25, true)
local total = label(panel, "", UDim2.fromOffset(16, 36), UDim2.new(1, -210, 0, 17), muted, 14, true)
local jump = box(panel, "Rewards", UDim2.new(1, -195, 0, 10), UDim2.fromOffset(135, 40), gold, 12, true)
local jumpLabel = label(jump, "", UDim2.fromOffset(6, 0), UDim2.new(1, -12, 1, 0), ink, 16)
local track = box(panel, "Progress", UDim2.fromOffset(14, 60), UDim2.new(1, -28, 0, 5), rgb(52, 56, 86), 4)
local fill = box(track, "Found", UDim2.new(), UDim2.fromScale(0, 1), mint, 4)
local function tab(name, caption, x)
	local b = box(panel, name, UDim2.new(x, 14, 0, 73), UDim2.new(0.5, -20, 0, 32), ink, 10, true)
	label(b, caption, UDim2.new(), UDim2.fromScale(1, 1), white, 16)
	return b
end
local allTab = tab("AllPets", "WORLD PETS", 0)
local limitedTab = tab("LimitedPets", "LIMITED PETS", 0.5)
local limited, limitedRow = false, nil
local worldScroll = Vector2.zero
local scroll = new("ScrollingFrame", panel, {
	Name = "Worlds",
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Position = UDim2.fromOffset(8, 113),
	Size = UDim2.new(1, -16, 1, -122),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = muted,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	CanvasSize = UDim2.new(),
})

local worlds = {}
for _, zone in ipairs(ZoneConfig.Zones) do
	if IndexConfig.IsClaimableWorld(zone.Id) then
		table.insert(worlds, { zone = zone, pets = PetConfig.GetWorldPets(zone.Id) })
	end
end

-- Use the same model keys as the inventory. IndexArt contains per-pet camera offsets.
local function portrait(parent, pet, found)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local pets = assets and assets:FindFirstChild("Pets")
	local model = pets and pets:FindFirstChild(pet.Id)
	if not model or not model:IsA("Model") then
		return false
	end
	local viewport = new("ViewportFrame", parent, {
		Name = "Portrait",
		-- Tint the rendered image, keeping alpha and the original model intact.
		ImageColor3 = if found then white else rgb(0, 0, 0),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Ambient = rgb(201, 205, 223),
		LightColor = rgb(255, 245, 219),
		LightDirection = Vector3.new(-0.6, -0.9, -0.7),
	})
	local ok, err = pcall(function()
		local clone = ViewportModelCache.Clone(model)
		clone.Parent = viewport
		local bounds, size = clone:GetBoundingBox()
		assert(size.Magnitude > 0, "Empty model")
		clone:PivotTo(clone:GetPivot() - bounds.Position)
		local camera = new("Camera", viewport, { FieldOfView = 36 })
		viewport.CurrentCamera = camera
		-- Default framing for new animals without an entry in IndexArt.
		camera.CFrame = CFrame.lookAt(Vector3.new(-0.45, 0.2, -1).Unit * size.Magnitude * 1.55, Vector3.zero)
		IndexArt.Fit(viewport, clone, pet, true)
	end)
	if not ok then
		viewport:Destroy()
		warn("[PetIndex] Portrait failed", pet.Id, err)
	end
	return ok
end

local function egg(parent)
	new("ImageLabel", parent, {
		Name = "Egg",
		Image = ShopFxAssets.Egg,
		ScaleType = Enum.ScaleType.Fit,
		ImageColor3 = rgb(117, 126, 171),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.1, 0.05),
		Size = UDim2.fromScale(0.8, 0.9),
	})
	label(parent, "?", UDim2.new(), UDim2.fromScale(1, 1), white, 32)
end

local function claimSet(key)
	local result = {}
	for id in string.gmatch(player:GetAttribute(key) or "", "[^,]+") do
		result[id] = true
	end
	return result
end

local pending = {}
local function connectClaim(button, caption, kind, id)
	button.Activated:Connect(function()
		if pending[id] or caption.Text == "CLAIMED" then
			return
		end
		pending[id] = true
		caption.Text = "..."
		local ok, result = pcall(function()
			return IndexClaim:InvokeServer(kind, id)
		end)
		pending[id] = nil
		if ok and type(result) == "table" and result.ok then
			pcall(UIFeedback.Play, "Purchase")
			-- The server replicates the updated claim sets. They can arrive after this reply.
			if caption.Parent then
				caption.Text = "CLAIMED"
			end
		elseif caption.Parent then
			caption.Text = "RETRY"
		end
	end)
end

local function petCard(parent, pet, x, y, w, h, found, ready)
	local rarity = PetConfig.GetRarity(pet.Rarity)
	local accent = rarity.Color:Lerp(white, 0.2)
	local card = box(parent, pet.Id, UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), white, 11, ready)
	gradient(card, if found then ink:Lerp(rarity.Color, 0.33) else rgb(40, 44, 71), ink)
	if found then
		new(
			"UIStroke",
			card,
			{ Color = accent, Thickness = 1, Transparency = 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
		)
	end
	label(
		card,
		if found then string.upper(rarity.Id) else "???",
		UDim2.fromOffset(4, 4),
		UDim2.new(1, -8, 0, 15),
		if found then accent else muted,
		12
	)
	local art = new("Frame", card, {
		Name = "Art",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(2, 20),
		Size = UDim2.new(1, -4, 1, -72),
	})
	if not portrait(art, pet, found) then
		egg(art)
	elseif not found then
		art.BackgroundTransparency = 0
		art.BackgroundColor3 = white
		art.BorderSizePixel = 0
		round(art, 9)
		gradient(art, rgb(142, 155, 188), rgb(84, 94, 126))
	end
	local name = label(
		card,
		if found then pet.DisplayName else "Unknown",
		UDim2.new(0, 3, 1, -52),
		UDim2.new(1, -6, 0, 24),
		if found then white else muted,
		16
	)
	name.TextWrapped = true
	if ready then
		local pill = box(card, "Reward", UDim2.new(0, 4, 1, -27), UDim2.new(1, -8, 0, 23), mint, 7)
		local caption = label(
			pill,
			"CLAIM $" .. NumberFormat.Abbreviate(IndexConfig.DiscoveryCashFor(pet.Id)),
			UDim2.fromOffset(3, 0),
			UDim2.new(1, -6, 1, 0),
			ink,
			14
		)
		connectClaim(card, caption, "Pet", pet.Id)
	else
		label(
			card,
			if found then "COLLECTED" else "LOCKED",
			UDim2.new(0, 4, 1, -25),
			UDim2.new(1, -8, 0, 20),
			if found then mint else rgb(136, 148, 185),
			12
		)
	end
end

local columns, cardWidth, cardHeight
local gap = 7
local function mount(world)
	local zone = world.zone
	local accent = IndexArt.Biome(IndexArt.Accent(zone))
	local row = box(scroll, zone.Id, UDim2.fromOffset(2, world.top), UDim2.new(1, -10, 0, world.height), white, 15)
	world.row = row
	gradient(row, ink:Lerp(accent, 0.20), rgb(35, 38, 61))
	local rightWidth = if columns == 3 then 112 else 164
	label(
		row,
		zone.DisplayName .. "   " .. world.count .. "/" .. #world.pets,
		UDim2.fromOffset(11, 6),
		UDim2.new(1, -rightWidth - 32, 0, 25),
		accent,
		20,
		true
	)
	local bar = box(row, "Progress", UDim2.fromOffset(11, 36), UDim2.new(1, -rightWidth - 32, 0, 4), ink, 3)
	box(bar, "Found", UDim2.new(), UDim2.fromScale(world.count / #world.pets, 1), accent, 3)
	local bonus = box(
		row,
		"WorldReward",
		UDim2.new(1, -rightWidth - 8, 0, 6),
		UDim2.fromOffset(rightWidth, 36),
		if world.ready then gold else ink,
		9,
		world.ready
	)
	local caption = if world.claimed
		then "CLAIMED"
		elseif world.ready then "CLAIM $" .. NumberFormat.Abbreviate(IndexConfig.CashFor(zone.Id))
		else "COMPLETE SET"
	local reward =
		label(bonus, caption, UDim2.fromOffset(5, 2), UDim2.new(1, -10, 0, 17), if world.ready then ink else white, 14)
	label(
		bonus,
		("+%d%% LUCK"):format(math.round(IndexConfig.LuckFor(zone.Id) * 100)),
		UDim2.fromOffset(5, 19),
		UDim2.new(1, -10, 0, 14),
		if world.ready then ink else gold,
		12
	)
	if world.ready then
		connectClaim(bonus, reward, "World", zone.Id)
	end
	for i, pet in ipairs(world.pets) do
		local x = 9 + ((i - 1) % columns) * (cardWidth + gap)
		local y = 49 + math.floor((i - 1) / columns) * (cardHeight + gap)
		petCard(row, pet, x, y, cardWidth, cardHeight, world.found[i], world.rewards[i])
	end
end

-- Keep only visible worlds mounted. Destroying a row also releases its cameras and models.
local function unmount(world)
	if world.row then
		world.row:Destroy()
		world.row = nil
	end
end
-- Event milestones have their own row. Never count them toward a biome,
-- discovery cash, or luck. Discovery persists even after selling the pet.
local rescue = { top = 0, height = 98 }
local function mountRescues()
	local row = box(scroll, "GiantEggRescues", UDim2.fromOffset(2, 0), UDim2.new(1, -10, 0, rescue.height), white, 15)
	rescue.row = row
	gradient(row, rgb(55, 45, 93), rgb(29, 33, 59))
	local wins = math.max(0, math.floor(tonumber(player:GetAttribute("GiantEggsBroken")) or 0))
	local disc = player:FindFirstChild("DiscoveredPets")
	label(row, "GIANT EGG RESCUES", UDim2.fromOffset(11, 4), UDim2.new(0.58, -13, 0, 20), white, 16, true)
	label(row, "AUTO REWARDS", UDim2.new(0.58, 0, 0, 4), UDim2.new(0.42, -8, 0, 20), mint, 13)
	local count = #PetConfig.Rescues
	for i, pet in ipairs(PetConfig.Rescues) do
		local discovered = disc ~= nil and disc:FindFirstChild(pet.Id) ~= nil
		local accent = if discovered then mint elseif i == 1 then gold else rgb(126, 212, 255)
		local card = box(row, pet.Id, UDim2.new((i - 1) / count, 6, 0, 28), UDim2.new(1 / count, -12, 0, 62), ink, 10)
		local artSize = if scroll.AbsoluteSize.X < 410 then 39 else 56
		local art = new("Frame", card, {
			Name = "Art",
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 2, 0.5, -artSize / 2),
			Size = UDim2.fromOffset(artSize, artSize),
		})
		-- The reward is guaranteed, so show the actual model before unlocking.
		if not portrait(art, pet, true) then
			egg(art)
		end
		local left = artSize + 4
		local size = UDim2.new(1, -left - 7, 0, 19)
		label(card, pet.DisplayName, UDim2.fromOffset(left, 6), size, white, 16, true)
		local progress = if discovered then pet.Goal else math.min(wins, pet.Goal)
		local text = if discovered then "UNLOCKED" else ("%d / %d wins"):format(progress, pet.Goal)
		label(card, text, UDim2.fromOffset(left, 25), size, accent, 14, true)
		local bar = box(card, "Track", UDim2.fromOffset(left, 48), UDim2.new(1, -left - 9, 0, 5), rgb(56, 61, 93), 3)
		box(bar, "Progress", UDim2.new(), UDim2.fromScale(progress / pet.Goal, 1), accent, 3)
	end
end

local function clearLimited()
	if limitedRow then
		limitedRow:Destroy()
		limitedRow = nil
	end
end
local function showLimited()
	clearLimited()
	local width = math.floor(scroll.AbsoluteSize.X)
	if width < 100 then
		return
	end
	local disc = player:FindFirstChild("DiscoveredPets")
	local cols = if width >= 586 then 4 else 2
	local w = math.floor((width - 28 - gap * (cols - 1)) / cols)
	local h = math.floor(math.clamp(w * 0.91, 102, 192)) + 76
	local height = 76 + math.ceil(#PetConfig.VoidCollection / cols) * (h + gap)
	local row = box(scroll, "VoidedForest", UDim2.fromOffset(2, 0), UDim2.new(1, -10, 0, height), white, 15)
	limitedRow = row
	gradient(row, rgb(62, 41, 97), rgb(29, 33, 59))
	label(row, "VOIDED FOREST", UDim2.fromOffset(11, 7), UDim2.new(1, -22, 0, 23), white, 19, true)
	label(
		row,
		"Hatch eggs at Mira’s forge. Win 30 dragon battles for a companion.",
		UDim2.fromOffset(11, 32),
		UDim2.new(1, -22, 0, 26),
		muted,
		15,
		true
	).TextWrapped =
		true
	local found = 0
	for i, pet in PetConfig.VoidCollection do
		local known = disc ~= nil and disc:FindFirstChild(pet.Id) ~= nil
		if known then
			found += 1
		end
		local x = 9 + ((i - 1) % cols) * (w + gap)
		local y = 65 + math.floor((i - 1) / cols) * (h + gap)
		petCard(row, pet, x, y, w, h - 26, known, false)
		local text = if PetConfig.VoidOdds[i]
			then "Void Egg   •   " .. PetConfig.VoidOdds[i] .. "%"
			else ("Dragon   •   %d / %d wins"):format(
				math.min(player:GetAttribute("VoidDragonWins") or 0, PetConfig.DragonGoal),
				PetConfig.DragonGoal
			)
		label(row, text, UDim2.fromOffset(x, y + h - 25), UDim2.fromOffset(w, 22), gold, 14)
	end
	total.Text = ("%d / %d discovered"):format(found, #PetConfig.VoidCollection)
	fill.Size = UDim2.fromScale(found / #PetConfig.VoidCollection, 1)
	scroll.CanvasSize = UDim2.fromOffset(0, height + 10)
end
local function updateVisible()
	if limited then
		return
	end
	if not gui.Enabled or not columns then
		return
	end
	local top = scroll.CanvasPosition.Y
	local bottom = top + scroll.AbsoluteSize.Y
	if top < rescue.height and bottom > 0 then
		if not rescue.row then
			mountRescues()
		end
	else
		unmount(rescue)
	end
	for _, world in ipairs(worlds) do
		if world.top + world.height > top and world.top < bottom then
			if not world.row then
				mount(world)
			end
		else
			unmount(world)
		end
	end
end

local function fit()
	if not gui.Enabled or not worlds[1] or not worlds[1].found then
		return
	end
	local width = math.floor(scroll.AbsoluteSize.X)
	if width < 100 then
		return
	end
	local narrow = width < 500
	jump.Visible = not limited
	jump.Size = UDim2.fromOffset(if narrow then 92 else 135, 40)
	jump.Position = UDim2.new(1, if narrow then -152 else -195, 0, 10)
	title.Size = UDim2.new(1, if narrow then -174 else -210, 0, 28)
	total.Size = UDim2.new(1, title.Size.X.Offset, 0, 17)
	if limited then
		title.Size = UDim2.new(1, -80, 0, 28)
		total.Size = UDim2.new(1, -80, 0, 17)
		showLimited()
		return
	end
	columns = if width >= 596 then 6 else 3
	cardWidth = math.floor((width - 28 - gap * (columns - 1)) / columns)
	cardHeight = 72 + math.clamp(math.floor(cardWidth * 0.83), 60, 114)
	unmount(rescue)
	local y = rescue.height + 12
	for _, world in ipairs(worlds) do
		unmount(world)
		world.top = y
		world.height = 51 + math.ceil(#world.pets / columns) * (cardHeight + gap)
		y += world.height + 12
	end
	scroll.CanvasSize = UDim2.fromOffset(0, y)
	updateVisible()
end

local function paintTabs()
	allTab.BackgroundColor3 = if limited then rgb(52, 56, 86) else rgb(69, 91, 173)
	limitedTab.BackgroundColor3 = if limited then rgb(133, 76, 206) else rgb(52, 56, 86)
end
local targets = {}
local function refresh()
	if not gui.Enabled then
		return
	end
	local disc = player:FindFirstChild("DiscoveredPets")
	paintTabs()
	if limited then
		showLimited()
		return
	end
	local claimedWorlds = claimSet("IndexClaims")
	local claimedPets = claimSet("IndexPetClaims")
	local foundCount, petCount, rewardCount = 0, 0, 0
	table.clear(targets)
	for _, world in ipairs(worlds) do
		local changed = world.claimed ~= claimedWorlds[world.zone.Id]
		world.claimed = claimedWorlds[world.zone.Id]
		world.count = 0
		world.found = world.found or {}
		world.rewards = world.rewards or {}
		local available = 0
		for i, pet in ipairs(world.pets) do
			local found = disc ~= nil and disc:FindFirstChild(pet.Id) ~= nil
			local ready = found and not claimedPets[pet.Id] and IndexConfig.DiscoveryCashFor(pet.Id) > 0
			if found ~= world.found[i] or ready ~= world.rewards[i] then
				changed = true
			end
			world.found[i], world.rewards[i] = found, ready
			if found then
				world.count += 1
			end
			if ready then
				available += 1
			end
		end
		world.ready = world.count == #world.pets and not world.claimed
		if world.ready then
			available += 1
		end
		if available > 0 then
			table.insert(targets, world)
		end
		foundCount += world.count
		petCount += #world.pets
		rewardCount += available
		if changed then
			unmount(world)
		end
	end
	total.Text = ("%d / %d discovered"):format(foundCount, petCount)
	fill.Size = UDim2.fromScale(foundCount / math.max(1, petCount), 1)
	jumpLabel.Text = if rewardCount > 0 then "Rewards (" .. rewardCount .. ")" else "Back to top"
	jump.BackgroundColor3 = if rewardCount > 0 then gold else muted
	updateVisible()
end

local function selectTab(value)
	if limited == value then
		return
	end
	if not limited then
		worldScroll = scroll.CanvasPosition
	end
	limited = value
	clearLimited()
	unmount(rescue)
	for _, world in worlds do
		unmount(world)
	end
	columns = nil
	UIFeedback.Play("Click")
	if limited then
		fit()
	else
		refresh()
		fit()
	end
	paintTabs()
	scroll.CanvasPosition = if limited then Vector2.zero else worldScroll
	updateVisible()
end
allTab.Activated:Connect(function()
	selectTab(false)
end)
limitedTab.Activated:Connect(function()
	selectTab(true)
end)
player:GetAttributeChangedSignal("VoidDragonWins"):Connect(function()
	if gui.Enabled and limited then
		showLimited()
	end
end)
jump.Activated:Connect(function()
	local y = scroll.CanvasPosition.Y
	local target = targets[1]
	for _, world in ipairs(targets) do
		if world.top > y + 2 then
			target = world
			break
		end
	end
	scroll.CanvasPosition = Vector2.new(0, if target then target.top else 0)
end)

local function close()
	if not gui.Enabled then
		return
	end
	gui.Enabled = false
	clearLimited()
	if limited then
		limited = false
		scroll.CanvasPosition = worldScroll
	end
	unmount(rescue)
	for _, world in ipairs(worlds) do
		unmount(world)
	end
	pcall(MenuMotion.Closed, "PetIndex")
	pcall(UIFeedback.Close)
end
local function open()
	if gui.Enabled then
		return
	end
	columns = nil
	gui.Enabled = true
	refresh()
	fit()
	pcall(MenuMotion.Opened, "PetIndex")
	pcall(UIFeedback.Open)
end

scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(updateVisible)
scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
for _, key in ipairs({ "IndexClaims", "IndexPetClaims" }) do
	player:GetAttributeChangedSignal(key):Connect(refresh)
end
local function refreshRescues()
	unmount(rescue)
	updateVisible()
end
player:GetAttributeChangedSignal("GiantEggsBroken"):Connect(refreshRescues)
task.spawn(function()
	local discovered = player:WaitForChild("DiscoveredPets")
	local function changed(child)
		local pet = PetConfig.Get(child.Name)
		if pet and pet.Goal then
			refreshRescues()
		else
			refresh()
		end
	end
	discovered.ChildAdded:Connect(changed)
	discovered.ChildRemoved:Connect(changed)
	refreshRescues()
	refresh()
end)
-- The screen can open before all of ReplicatedStorage has reached the client.
task.spawn(function()
	local assets = ReplicatedStorage:WaitForChild("Assets", 30)
	local models = assets and assets:WaitForChild("Pets", 30)
	if not models then
		return
	end
	models.ChildAdded:Connect(function(model)
		if not gui.Enabled then
			return
		end
		if limited then
			showLimited()
			return
		end
		local pet = PetConfig.Get(model.Name)
		if not pet then
			return
		end
		if pet.Goal then
			refreshRescues()
			return
		end
		for _, world in ipairs(worlds) do
			if world.row and world.zone.Id == pet.WorldId then
				unmount(world)
				updateVisible()
				break
			end
		end
	end)
	if gui.Enabled then
		fit()
	end
end)
closeBtn.Activated:Connect(close)
backdrop.Activated:Connect(close)
local api = script:FindFirstChild("PetIndexApi") or new("BindableFunction", script, { Name = "PetIndexApi" })
function api.OnInvoke(action)
	if action == "Open" then
		open()
	elseif action == "Close" then
		close()
	elseif gui.Enabled then
		close()
	else
		open()
	end
	return gui.Enabled
end
pcall(
	MenuMotion.Register,
	"PetIndex",
	{ gui = gui, window = panel, close = close, dismissible = true, cascade = false }
)
