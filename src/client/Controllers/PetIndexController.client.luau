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
panel.BackgroundColor3 = white
gradient(panel, rgb(36, 30, 51), rgb(14, 13, 22))
new("UISizeConstraint", panel, { MaxSize = Vector2.new(920, 660) })
new("UIStroke", panel, { Color = rgb(199, 157, 88), Thickness = 2 })
local closeBtn = box(panel, "Close", UDim2.new(1, -50, 0, 10), UDim2.fromOffset(40, 40), rgb(231, 71, 91), 12, true)
closeBtn.BackgroundColor3 = white
gradient(closeBtn, rgb(255, 132, 137), rgb(197, 34, 52))
new("UIStroke", closeBtn, { Color = rgb(66, 11, 26), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
local closeMark = label(closeBtn, "×", UDim2.fromOffset(0, -2), UDim2.fromScale(1, 1), white, 34)
new("UIStroke", closeMark, { Color = ink, Thickness = 1.6 })
local title = label(panel, "ANIMAL INDEX", UDim2.fromOffset(16, 8), UDim2.new(1, -210, 0, 28), white, 25, true)
gradient(title, rgb(255, 247, 216), gold)
new("UIStroke", title, { Color = rgb(12, 10, 20), Thickness = 2 })
local total = label(panel, "", UDim2.fromOffset(16, 36), UDim2.new(1, -210, 0, 17), muted, 14, true)
local jump = box(panel, "Rewards", UDim2.new(1, -195, 0, 10), UDim2.fromOffset(135, 40), gold, 12, true)
local jumpLabel = label(jump, "", UDim2.fromOffset(6, 0), UDim2.new(1, -12, 1, 0), ink, 16)
local track = box(panel, "Progress", UDim2.fromOffset(14, 60), UDim2.new(1, -28, 0, 5), rgb(61, 58, 81), 4)
local fill = box(track, "Found", UDim2.new(), UDim2.fromScale(0, 1), mint, 4)
local function tab(name, caption, x)
	local b = box(panel, name, UDim2.new(x, 14, 0, 73), UDim2.new(0.5, -20, 0, 32), ink, 10, true)
	gradient(b, white, rgb(160, 166, 205))
	local t = label(b, caption, UDim2.fromScale(0.02, 0.07), UDim2.fromScale(0.96, 0.86), white, 18)
	new("UIStroke", t, { Color = ink, Thickness = 1.45 })
	new(
		"UIStroke",
		b,
		{ Color = rgb(161, 140, 231), Thickness = 1, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
	)
	return b
end
local allTab = tab("AllPets", "PERMANENT", 0)
local limitedTab = tab("LimitedPets", "LIMITED", 0.5)
local limited, limitedRows = false, {}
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
		pcall(IndexArt.Fit, viewport, clone, pet, true)
		ViewportModelCache.BindPortrait(viewport, model)
	end)
	if not ok then
		viewport:Destroy()
		warn("[PetIndex] Portrait failed", pet.Id, err)
	end
	return ok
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
	local card = box(parent, pet.Id, UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), white, 11)
	local inspect = new("TextButton", card, {
		Name = "Inspect", Text = "", BackgroundTransparency = 1,
		Size = UDim2.new(1,0,1,if ready then -31 else 0), ZIndex = 5,
	})
	inspect.Activated:Connect(function()
		require(Shared:WaitForChild("CreatureViewer")).Open({
			preview = true, petId = pet.Id, name = pet.DisplayName, rarity = pet.Rarity,
			look = { edge = accent }, backLabel = "BACK TO INDEX", nowTitle = "COLLECTION",
			now = if found then "Discovered" else "Undiscovered",
			withTitle = "BASE INCOME", with = PetConfig.GetDisplayIncomeText(pet),
			note = "Drag to rotate. Scroll or pinch to zoom.",
		})
	end)
	gradient(card, if found then ink:Lerp(rarity.Color,0.64) else ink:Lerp(accent,.31), rgb(23,21,39))
	if found then
		new(
			"UIStroke",
			card,
			{ Color = if ready then gold else accent, Thickness = 1.6, Transparency = 0.1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
		)
	end
	label(
		card,
		if found then string.upper(rarity.Id) else "???",
		UDim2.fromOffset(4, 4),
		UDim2.new(1, -8, 0, 15),
		if found then white else muted,
		13
	)
	local art = new("Frame", card, {
		Name = "Art",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(2, 20),
		Size = UDim2.new(1, -4, 1, -72),
	})
 if found then
		new(
			"ImageLabel",
			art,
			{
				Name = "Rays",
				Image = ShopFxAssets.Rays,
				ImageColor3 = accent,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ImageTransparency = 0.68,
			}
		)
 else
		art.BackgroundTransparency = 0
		art.BackgroundColor3 = white
		art.BorderSizePixel = 0
		round(art, 9)
		gradient(art, accent:Lerp(white,.51), accent:Lerp(ink,.55))
	end
	if not portrait(art, pet, found) then
		label(art, "?", UDim2.new(), UDim2.fromScale(1, 1), white, 33)
	end
 local name = label(
		card,
		if found then pet.DisplayName else "Undiscovered",
		UDim2.new(0, 3, 1, -52),
		UDim2.new(1, -6, 0, 24),
		if found then white else muted,
		16
	)
	name.TextWrapped = true
	if ready then
		local pill = box(card, "Reward", UDim2.new(0, 4, 1, -27), UDim2.new(1, -8, 0, 23), mint, 7, true)
		local caption = label(
			pill,
			"CLAIM $" .. NumberFormat.Abbreviate(IndexConfig.DiscoveryCashFor(pet.Id)),
			UDim2.fromOffset(3, 0),
			UDim2.new(1, -6, 1, 0),
			ink,
			14
		)
		connectClaim(pill, caption, "Pet", pet.Id)
	else
		label(
			card,
			if found then "✓  COLLECTED" else string.upper(rarity.Id),
			UDim2.new(0, 4, 1, -25),
			UDim2.new(1, -8, 0, 20),
			if found then mint else accent,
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
local function clearLimited()
	for _, row in limitedRows do row:Destroy() end
	table.clear(limitedRows)
end
local function showLimited()
	clearLimited()
	local width = math.floor(scroll.AbsoluteSize.X)
	if width < 100 then return end
	local disc = player:FindFirstChild("DiscoveredPets")
	local cols = if width >= 596 then 6 else 3
	local w = math.floor((width - 28 - gap * (cols - 1)) / cols)
	local h = 72 + math.clamp(math.floor(w * 0.83), 60, 114)
	local y, count, discovered = 0, 0, 0
	local function group(key, title, list, accent)
		local height = 51 + math.ceil(#list / cols) * (h + gap)
		local row = box(scroll, key, UDim2.fromOffset(2, y), UDim2.new(1, -10, 0, height), white, 15)
		table.insert(limitedRows, row)
		gradient(row, ink:Lerp(accent, 0.2), rgb(35, 38, 61))
		local found = 0
		for i, pet in list do
			local known = disc ~= nil and disc:FindFirstChild(pet.Id) ~= nil
			if known then found += 1 end
			local x = 9 + ((i - 1) % cols) * (w + gap)
			petCard(row, pet, x, 49 + math.floor((i - 1) / cols) * (h + gap), w, h, known, false)
		end
		label(row, title .. "   " .. found .. "/" .. #list, UDim2.fromOffset(11, 6), UDim2.new(1, -32, 0, 25), accent, 20, true)
		local bar = box(row, "Progress", UDim2.fromOffset(11, 36), UDim2.new(1, -32, 0, 4), ink, 3)
		box(bar, "Found", UDim2.new(), UDim2.fromScale(found / #list, 1), accent, 3)
		count += #list
		discovered += found
		y += height + 10
	end
	group("Winter", "Santa Shop", PetConfig.WinterPets, rgb(136, 233, 255))
	group("VoidedForest", "Voided Forest", PetConfig.VoidCollection, rgb(189, 146, 255))
	total.Text = ("%d / %d discovered"):format(discovered, count)
	fill.Size = UDim2.fromScale(discovered / count, 1)
	scroll.CanvasSize = UDim2.fromOffset(0, y)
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
	local y = 0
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
	allTab.BackgroundColor3 = if limited then rgb(61, 58, 81) else rgb(138, 91, 242)
	limitedTab.BackgroundColor3 = if limited then rgb(138, 91, 242) else rgb(61, 58, 81)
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
task.spawn(function()
	local discovered = player:WaitForChild("DiscoveredPets")
	discovered.ChildAdded:Connect(refresh)
	discovered.ChildRemoved:Connect(refresh)
	refresh()
end)
-- The screen can open before all of ReplicatedStorage has reached the client.
task.spawn(function()
	local assets = ReplicatedStorage:WaitForChild("Assets", 30)
	local models = assets and assets:WaitForChild("Pets", 30)
	if not models then
		return
	end
	local pendingRows = {}
	local function redraw(model)
		if not gui.Enabled then return end
		local pet = PetConfig.Get(model.Name)
		if not pet then return end
		local key = if pet.Limited then "Limited" else pet.WorldId
		if not key or pendingRows[key] then return end
		pendingRows[key] = true
		task.defer(function()
			pendingRows[key] = nil
			if not gui.Enabled then return end
			if limited then
				if pet.Limited then showLimited() end
				return
			end
			if pet.Limited then return end
			for _, world in ipairs(worlds) do
				if world.row and world.zone.Id == pet.WorldId then
					unmount(world)
					updateVisible()
					break
				end
			end
		end)
	end
	models.ChildAdded:Connect(redraw)
	models.DescendantAdded:Connect(function(part)
		if not part:IsA("BasePart") then return end
		local model = part.Parent
		while model and model.Parent ~= models do model = model.Parent end
		if model then redraw(model) end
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

-- Bind once even when the station finishes replicating after the UI.
do
	local kit = require(Shared:WaitForChild("UIKit"))
	local viewer = require(Shared:WaitForChild("CreatureViewer"))
	local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("PetInventory")
	local prompts = game:GetService("ProximityPromptService")
	local pos = UDim2.fromOffset
	local layer = new("ScreenGui", player:WaitForChild("PlayerGui"), {
		Name = "PrimalFusion",
		DisplayOrder = 94,
		Enabled = false,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local dim = box(layer, "Shade", UDim2.new(), UDim2.fromScale(1, 1), ink, 0, true)
	dim.BackgroundTransparency, dim.AutoButtonColor = 0.22, false
	local body = box(layer, "Altar", UDim2.fromScale(0.5, 0.5), pos(690, 434), white, 22)
	body.AnchorPoint, body.Active, body.ZIndex = Vector2.new(0.5, 0.5), true, 2
	gradient(body, rgb(53, 34, 93), rgb(18, 15, 37))
	new("UIStroke", body, { Color = gold, Thickness = 3 })
	local scale = new("UIScale", body, {})
	local function resize()
		local size = dim.AbsoluteSize
		scale.Scale = math.clamp(math.min((size.X - 26) / 690, (size.Y - 38) / 434), 0.25, 1.22)
	end
	dim:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	local title = box(body, "Header", pos(10, 10), pos(670, 66), white, 15)
	gradient(title, rgb(178, 92, 255), rgb(96, 42, 199))
	local heading = label(title, "FUSE PETS", pos(18, 5), pos(380, 56), white, 34, true)
	new("UIStroke", heading, { Color = ink, Thickness = 3 })
	local counter = label(title, "", pos(420, 8), pos(170, 50), gold, 20)
	local stage = new(
		"Frame",
		body,
		{ Name = "Recipe", Position = pos(95, 87), Size = pos(500, 199), BackgroundTransparency = 1 }
	)
	local subtitle = label(body, "", pos(26, 286), pos(638, 59), white, 20)
	subtitle.TextWrapped = true
	local choices, selected, status, sequence = {}, 1, "idle", 0
	local suggestion
	local function dismiss()
		sequence += 1
		layer.Enabled = false
		stage:ClearAllChildren()
		status = "idle"
		UIFeedback.Play("Close")
	end
	kit.Close(title, { position = pos(633, 33), px = 49, z = 10, onClick = dismiss })
	dim.Activated:Connect(dismiss)
	local proceed, cancel, prev, nextButton
	local function token(pet, x, y, size, prismatic)
		local border = box(stage, "Gem", pos(x, y), pos(size, size), white, 17)
		local rarity = PetConfig.GetRarity(pet.Rarity)
		gradient(border, if prismatic then rgb(236, 107, 225) else rarity.Color, rgb(29, 23, 63))
		new("UIStroke", border, { Color = if prismatic then gold else rarity.Color, Thickness = 2 })
		new(
			"ImageLabel",
			border,
			{ Image = ShopFxAssets.Rays, ImageTransparency = 0.57, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }
		)
		portrait(border, pet, true)
		if prismatic then
			local viewport = border:FindFirstChild("Portrait")
			local model = viewport and viewport:FindFirstChildOfClass("Model")
			if model then
				require(Shared:WaitForChild("VisualMutation")).ApplyAsync(model, pet.Id, "Rainbow")
			end
		end
		local hit = new(
			"TextButton",
			border,
			{ Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 4 }
		)
		hit.Activated:Connect(function()
			if status == "working" or status == "confirm" then
				return
			end
			viewer.Open({
				preview = true,
				petId = pet.Id,
				rarity = pet.Rarity,
				name = pet.DisplayName,
				backLabel = "BACK TO FUSION",
				visual = if prismatic then "Rainbow" else "Normal",
				nowTitle = "FUSION STATION",
				now = if prismatic then "Big Rainbow" else "Normal",
				withTitle = "INCOME",
				with = "$" .. NumberFormat.Abbreviate(
					if prismatic then choices[selected].income else PetConfig.GetMoneyPerSecond(pet)
				) .. "/s",
				note = "Drag to rotate. Scroll or pinch to zoom.",
			})
		end)
		return border
	end
	local function notice(message)
		stage:ClearAllChildren()
		status = "empty"
		counter.Text = ""
		local closest = not message and suggestion and PetConfig.Get(suggestion.id)
		if closest then
			local have = suggestion.count
			counter.Text = ("%d / 3 READY"):format(have)
			token(closest, 12, 31, 130, false)
			label(stage, closest.DisplayName, pos(158, 23), pos(334, 44), gold, 27)
			for i = 1, 3 do
				local tick = box(stage, "Slot" .. i, pos(164 + 110 * (i - 1), 81), pos(100, 14), if i <= have then rgb(105, 240, 158) else rgb(80, 65, 110), 6)
				new("UIStroke", tick, { Color = ink, Thickness = 2 })
			end
			local hint = label(stage, ("Bring %d more with normal size and finish."):format(3 - have), pos(160, 108), pos(330, 66), white, 21)
			hint.TextWrapped = true
		else
			label(stage, "THREE OF A KIND", pos(0, 22), pos(500, 60), gold, 34)
			local hint = label(stage, "Bring 3 identical, unlocked pets from a regular biome. Use normal size and finish, with no growth XP.", pos(14, 86), pos(472, 94), white, 23)
			hint.TextWrapped = true
		end
		subtitle.Text = message or "Only unlocked pets in your bag count. Held, fed and enhanced pets are protected."
		proceed.setText("GOT IT")
		proceed.setColors(kit.C.Purple)
		for _, b in { prev, nextButton, cancel } do
			b.holder.Visible = false
		end
		proceed.holder.Position = pos(145, 355)
	end
	local function comparison(choice)
		local before = choice.inputIncome
		local change = if choice.income < before then "Lower total" elseif choice.income > before then "Higher total" else "Same total"
		return ("3 slots  $%s/s   →   1 slot  $%s/s    •    %s"):format(
			NumberFormat.Abbreviate(before), NumberFormat.Abbreviate(choice.income), change
		)
	end
	local inputs
	local function draw()
		status = "choose"
		stage:ClearAllChildren()
		local choice = choices[selected]
		if not choice then
			notice()
			return
		end
		local pet = PetConfig.Get(choice.id)
		if not pet then
			notice("Please reopen the machine.")
			return
		end
		inputs = {}
		counter.Text = ("RECIPE  %d / %d"):format(selected, #choices)
		label(stage, pet.DisplayName .. "   ×" .. choice.count, pos(0, 0), pos(500, 34), white, 25)
		for i = 1, 3 do
			inputs[i] = token(pet, 8 + (i - 1) * 90, 65, 78, false)
            local code=label(stage,"#"..string.sub(choice.ids[i],1,5),pos(8+(i-1)*90,41),pos(78,21),muted,15)
            code.TextScaled=true
		end
		label(stage, "➜", pos(268, 71), pos(68, 62), gold, 41)
		token(pet, 346, 39, 136, true)
		label(stage, "3 NORMAL", pos(4, 146), pos(261, 36), muted, 18)
		label(stage, "BIG RAINBOW", pos(323, 174), pos(180, 25), gold, 18)
		prev.holder.Visible, nextButton.holder.Visible = #choices > 1, #choices > 1
		subtitle.Text = comparison(choice) .. "\nSave two plot slots with one locked Big Rainbow pet."
		proceed.setColors(kit.C.Green)
		proceed.setText("REVIEW FUSION")
		proceed.holder.Position = pos(145, 355)
		cancel.holder.Visible = false
	end
	local function step(delta)
		if status ~= "choose" or #choices < 2 then
			return
		end
		selected = (selected - 1 + delta) % #choices + 1
		draw()
	end
	local function finish(seq, pet)
		UIFeedback.Play("Upgrade")
		if not game:GetService("GuiService").ReducedMotionEnabled then
			-- Adapt the altar's converge, hang and reveal beats.
			local start = os.clock()
			repeat
				game:GetService("RunService").RenderStepped:Wait()
				if sequence ~= seq then
					return
				end
				local t = math.clamp((os.clock() - start) / 0.52, 0, 1)
				local eased = 1 - (1 - t) ^ 3
				for i, card in inputs do
					local x = 8 + (i - 1) * 90
					card.Position = pos(x + (378 - x) * eased, 65 - 42 * math.sin(math.pi * t))
					card.Rotation = t * 135
				end
			until t >= 1
			task.wait(0.12)
		end
		if sequence ~= seq then
			return
		end
		stage:ClearAllChildren()
		status = "done"
		counter.Text = "FUSED!"
		local card = token(pet, 162, 10, 176, true)
		local pop = new("UIScale", card, { Scale = 1 })
		if not game:GetService("GuiService").ReducedMotionEnabled then
			pop.Scale = 0.65
			game:GetService("TweenService"):Create(pop, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end
		subtitle.Text = "Big Rainbow " .. pet.DisplayName .. "   •   Locked in your inventory"
		proceed.setText("DONE")
		proceed.setColors(kit.C.Green)
		UIFeedback.Play("LevelUp")
	end
	local function act()
		if status == "empty" or status == "done" then
			dismiss()
			return
		end
		if status ~= "choose" and status ~= "confirm" then
			return
		end
		local choice = choices[selected]
		local pet = PetConfig.Get(choice.id)
		if status == "choose" then
			status = "confirm"
			prev.holder.Visible, nextButton.holder.Visible, cancel.holder.Visible = false, false, true
			subtitle.Text = comparison(choice) .. "\nPermanently replace these 3 pets with 1 locked Big Rainbow?"
			proceed.holder.Position = pos(261, 355)
			proceed.setText("CONFIRM  3 → 1")
			proceed.setColors(kit.C.Yellow)
			return
		end
		local seq = sequence
		status = "working"
		cancel.holder.Visible = false
		proceed.holder.Position = pos(145, 355)
		proceed.setText("FUSING…")
		local ok, reply = pcall(remote.InvokeServer, remote, "Fuse", choice.id, choice.ids)
		if sequence ~= seq then
			return
		end
		if not ok or not reply or not reply.ok then
			notice(if ok and reply then reply.msg or "Please try again." else "Check your bag before trying again.")
			return
		end
		finish(seq, pet)
	end
	local function control(name, x, y, width, colors, fn)
		return kit.Button(
			body,
			{ name = name, text = name, textSize = 24, position = pos(x, y), size = pos(width, 56), colors = colors, z = 7, onClick = fn }
		)
	end
	prev = control("‹", 18, 157, 60, kit.C.Purple, function()
		step(-1)
	end)
	nextButton = control("›", 612, 157, 60, kit.C.Purple, function()
		step(1)
	end)
	cancel = control("CANCEL", 29, 355, 210, kit.C.Grey, function()
		if status == "confirm" then
			draw()
		end
	end)
	proceed = control("FUSE", 145, 355, 400, kit.C.Green, act)
	prompts.PromptTriggered:Connect(function(prompt, who)
		if prompt.Name ~= "PrimalForge" or (who and who ~= player) or viewer.IsOpen() or status ~= "idle" then
			return
		end
		status = "loading"
		sequence += 1
		local seq = sequence
		local ok, reply = pcall(remote.InvokeServer, remote, "ForgeList")
		if sequence ~= seq then
			return
		end
		close()
		layer.Enabled = true
		resize()
		UIFeedback.Play("ShopOpen")
		if not ok or not reply or not reply.ok then
			notice(if ok and reply then reply.msg or "Try again shortly." else "Could not reach the server.")
			return
		end
		choices, selected, suggestion = reply.choices, 1, reply.suggestion
		draw()
	end)
	player.CharacterAdded:Connect(function()
		if status ~= "idle" then
			dismiss()
		end
	end)
end
