-- Only active in Realm II. Server owns travel, encounter timing, drops and progress.
local Players = game:GetService("Players")
local Storage = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Gui = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local me = Players.LocalPlayer
local remote = Storage:WaitForChild("Remotes"):WaitForChild("VoidRealm")
local assets = Storage:WaitForChild("Assets")
local notice = require(Storage.Shared:WaitForChild("NoticeBanner"))
local rgb, pos = Color3.fromRGB, UDim2.fromOffset
local white, violet, mint, gold = rgb(255, 255, 255), rgb(167, 125, 255), rgb(93, 247, 234), rgb(255, 210, 82)
local function new(kind, parent, props)
	local obj = Instance.new(kind)
	for k, v in props do
		obj[k] = v
	end
	obj.Parent = parent
	return obj
end
local gui = new("ScreenGui", me:WaitForChild("PlayerGui"), {
	Name = "VoidedForest",
	Enabled = false,
	ResetOnSpawn = false,
	DisplayOrder = 12,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local function panel(parent, x, y, w, h, tint, clickable)
	local f = new(if clickable then "TextButton" else "Frame", parent, {
		Position = pos(x, y),
		Size = pos(w, h),
		BackgroundColor3 = rgb(24, 16, 50),
		BorderSizePixel = 0,
	})
	if clickable then
		f.Text = ""
	end
	new("UICorner", f, { CornerRadius = UDim.new(0, 12) })
	new("UIStroke", f, { Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = tint })
	return f
end
local function label(parent, x, y, w, h, size, tint, words)
	local t = new("TextLabel", parent, {
		Size = pos(w, h),
		Position = pos(x, y),
		Font = Enum.Font.FredokaOne,
		TextScaled = true,
		TextColor3 = tint,
		BackgroundTransparency = 1,
		Text = words,
		TextWrapped = true,
	})
	new("UITextSizeConstraint", t, { MaxTextSize = size })
	new("UIStroke", t, { Thickness = 1.6, Color = rgb(13, 9, 30) })
	return t
end
local UIKit = require(Storage.Shared:WaitForChild("UIKit"))
local Pets = require(Storage.Shared:WaitForChild("PetConfig"))
local ShopFx = require(Storage.Shared:WaitForChild("ShopFxAssets"))
local feedback = require(Storage.Shared:WaitForChild("UIFeedback"))
local function button(parent, x, y, w, h, tint, words)
	local style = if tint == gold
		then UIKit.C.Yellow
		elseif tint == mint then UIKit.C.Green
		elseif tint == violet then UIKit.C.Purple
		else UIKit.C.Blue
	local b = UIKit.Button(
		parent,
		{ size = pos(w, h), position = pos(x, y), colors = style, text = words, textSize = 19, z = 4, plain = true }
	)
	b.label.TextScaled = true
	new("UITextSizeConstraint", b.label, { MaxTextSize = 19 })
	b.hit.Activated:Connect(function()
		feedback.Play("Click")
	end)
	return b.hit, b.label, b
end
local Motion = require(Storage.Shared:WaitForChild("MenuMotion"))
local guides = require(Storage.Shared:WaitForChild("TutorialGuideAssets"))
local Http = game:GetService("HttpService")
local Visuals = require(Storage.Shared:WaitForChild("VisualMutation"))
local Numbers = require(Storage.Shared:WaitForChild("NumberFormat"))
local promptService = game:GetService("ProximityPromptService")
local ticket, book, page, pending = nil, {}, nil, false
local seenPrompts = setmetatable({}, { __mode = "k" })
local progress, fx, king, ring, render, guide, kit
local nextThrow, stunned, nextBuy, openedAt, pulseAt = 0, 0, 0, 0, 0
local function now()
	return workspace:GetServerTimeNow()
end
local function tell(h, t)
	notice.Show(h, t, "info", 3)
end
local function centerPanel(w, h, tint)
	local f = panel(gui, 0, 0, w, h, tint)
	f.AnchorPoint = Vector2.one / 2
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.BackgroundColor3 = rgb(21, 19, 32)
	f.ZIndex = 6
	f.Visible = false
	return f, new("UIScale", f, {})
end
local shade = new("TextButton", gui, {
	Size = UDim2.fromScale(1, 1),
	Text = "",
	Visible = false,
	ZIndex = 5,
	BackgroundColor3 = rgb(6, 4, 18),
	BackgroundTransparency = 0.42,
})
local shell = new(
	"Frame",
	gui,
	{ Size = pos(884, 524), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.one / 2, BackgroundTransparency = 1, ZIndex = 6 }
)
local shopScale = new("UIScale", shell, {})
local shop = panel(shell, 0, 0, 884, 524, rgb(222, 181, 101))
shop.AnchorPoint = Vector2.one / 2
shop.Position = UDim2.fromScale(0.5, 0.5)
shop.Visible = false
local pop = new("UIScale", shop, {})
shell.Visible = true
local journal, pageScale = centerPanel(455, 284, gold)
local reveal, revealScale = centerPanel(430, 426, violet)
local rewardArt
local pageTitle = label(journal, 18, 9, 419, 34, 24, gold, "RESEARCH LOG")
local body = label(journal, 23, 50, 409, 165, 18, white, "")
body.Font = Enum.Font.GothamMedium
local close, closeText = button(journal, 143, 229, 169, 40, violet, "CLOSE")
local prev = button(journal, 18, 229, 109, 40, violet, "‹ PREV")
local nextLog = button(journal, 328, 229, 109, 40, violet, "NEXT ›")
local function clearPreview()
	if rewardArt then
		rewardArt:Destroy()
		rewardArt = nil
	end
end
local function dismiss()
	if ticket then
		remote:FireServer("Close", ticket)
	end
	ticket, book, page, pending = nil, {}, nil, false
	clearPreview()
	reveal.Visible = false
	if shade.Visible then
		Motion.Closed("VoidShop")
		feedback.Focus(false)
		feedback.Close()
	end
	shop.Visible = false
	journal.Visible = false
	shade.Visible = false
end
Motion.Register("VoidShop", { gui = gui, window = shop, dismissible = false, close = dismiss })
local function open(f)
	if not shade.Visible then
		Motion.Opened("VoidShop")
		feedback.Open()
		feedback.Focus(true)
	end
	shop.Visible = f == shop
	if shop.Visible then
		Motion.PlayOpen(pop)
	end
	journal.Visible = f == journal
	reveal.Visible = f == reveal
	shade.Visible = true
end
local function readPage(index)
	page = index
	local item = book[index]
	pageTitle.Text = ("DAY %s    •    %d / %d"):format(item.day, index, #book)
	body.Text = item.text
	closeText.Text = "BACK TO MIRA"
	prev.Visible = index > 1
	nextLog.Visible = index < #book
	open(journal)
end
prev.Activated:Connect(function()
	if page and page > 1 then
		readPage(page - 1)
	end
end)
nextLog.Activated:Connect(function()
	if page and page < #book then
		readPage(page + 1)
	end
end)
close.Activated:Connect(function()
	if page and ticket then
		page = nil
		open(shop)
	else
		dismiss()
	end
end)
shade.Activated:Connect(dismiss)
shop.Active = true
journal.Active = true
UIKit.Close(
	shop,
	{ px = 46, anchor = Vector2.new(1, 0.5), position = UDim2.new(1, -19, 0, 44), z = 30, onClick = dismiss }
)
local function gradient(f, top, base)
	f.BackgroundColor3 = white
	new("UIGradient", f, { Rotation = 90, Color = ColorSequence.new(top, base) })
end
local function rule(f, y, w)
	new("Frame", f, {
		BorderSizePixel = 0,
		Position = pos(20, y),
		Size = pos(w, 2),
		BackgroundColor3 = gold,
		BackgroundTransparency = 0.5,
	})
end
local function left(t)
	t.TextXAlignment = Enum.TextXAlignment.Left
	return t
end
local function art(parent, source, x, y, w, h, look)
	if not source then
		return
	end
	local frame = new("ViewportFrame", parent, {
		BackgroundTransparency = 1,
		Position = pos(x, y),
		Size = pos(w, h),
		Ambient = rgb(186, 176, 224),
		LightColor = rgb(255, 244, 227),
		LightDirection = Vector3.new(-0.6, -1, -0.5),
	})
	local camera = new("Camera", frame, { FieldOfView = 35 })
	frame.CurrentCamera = camera
	local model = source:Clone()
	model.Parent = frame
	local bounds, size = model:GetBoundingBox()
	local distance = math.max(size.X * h / w, size.Y, size.Z * 0.8) * 1.96
	camera.CFrame = CFrame.lookAt(bounds.Position + look.Unit * distance, bounds.Position)
	return frame, model
end
-- The hatch reveal uses the server-granted model and the same skin renderer as Pets.
local accents = {
	Normal = mint,
	Golden = gold,
	Chrome = rgb(174, 217, 255),
	Void = violet,
	Rainbow = rgb(255, 144, 211),
	Astral = rgb(106, 212, 255),
}
gradient(reveal, rgb(53, 30, 85), rgb(16, 12, 34))
reveal.Active = true
local badge = label(reveal, 15, 12, 400, 29, 21, gold, "VOID EGG")
local spotlight = panel(reveal, 22, 51, 386, 195, violet)
gradient(spotlight, rgb(27, 17, 52), rgb(79, 45, 144))
local hatchName = label(reveal, 13, 258, 404, 35, 26, white, "")
local hatchValue = label(reveal, 13, 296, 404, 24, 17, mint, "")
local hatchCost = label(reveal, 13, 324, 404, 24, 16, rgb(221, 211, 247), "")
local done = button(reveal, 87, 362, 256, 45, rgb(57, 198, 154), "KEEP PET")
done.Activated:Connect(dismiss)
local function revealPet(name, id, visual, details)
	clearPreview()
	ticket = nil
	pending = false
	local ink = accents[visual] or mint
	badge.Text = if details.price > 0
		then "MUTATION FORGED"
		elseif id == "CrownedRift" then "RARE HATCH  •  5%"
		else "VOID EGG"
	badge.TextColor3 = ink
	hatchName.Text = name
	hatchValue.Text = Numbers.Money(details.income or 0) .. "/s   •   Locked in Pets"
	feedback.Play("Purchase")
	hatchCost.Text = (
		if details.existing then "Pet upgraded" elseif details.stored then "1 stored egg" else "20 crystals"
	)
		.. (if details.price > 0 then "  +  " .. details.price .. " pearls" else "")
		.. "   •   "
		.. progress.pearls
		.. " pearls left"
	open(reveal)
	local source = assets.Pets:FindFirstChild(id)
	if source then
		local view, model = art(spotlight, source, 3, 2, 380, 191, Vector3.new(-0.36, 0.18, -1))
		rewardArt = view
		Visuals.ApplyAsync(model, id, visual)
		if not Gui.ReducedMotionEnabled then
			view.ImageTransparency = 1
			view.CurrentCamera.FieldOfView = 49
			Tween:Create(view, TweenInfo.new(0.24), { ImageTransparency = 0 }):Play()
			Tween:Create(
				view.CurrentCamera,
				TweenInfo.new(0.52, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ FieldOfView = 31 }
			):Play()
		end
	end
end
-- Hunter Guild's warm rim, Fredoka labels, studded UIKit buttons and menu sounds.
local cream, muted = rgb(255, 244, 206), rgb(198, 190, 214)
gradient(shop, rgb(26, 24, 34), rgb(10, 10, 14))
local function light(parent, x, y, w, h, tint, alpha)
	return new("ImageLabel", parent, {
		BackgroundTransparency = 1,
		Position = pos(x, y),
		Size = pos(w, h),
		Image = ShopFx.Glow,
		ImageColor3 = tint,
		ImageTransparency = alpha,
	})
end
light(shop, 2, 0, 392, 86, gold, 0.86)
local title = left(label(shop, 23, 9, 254, 39, 35, white, "VOID SHOP"))
new("UIGradient", title, { Rotation = 90, Color = ColorSequence.new(cream, gold) })
left(label(shop, 24, 49, 256, 22, 17, muted, "Mira  •  Riftkeeper"))
local logs, logText = button(shop, 279, 20, 136, 39, violet, "LOGS")
local balances = label(shop, 433, 8, 159, 38, 31, cream, "")
local pearls = label(shop, 613, 8, 152, 38, 31, cream, "")
label(shop, 433, 47, 159, 21, 16, rgb(196, 160, 92), "CRYSTALS")
label(shop, 613, 47, 152, 21, 16, rgb(196, 160, 92), "VOID PEARLS")
logs.Activated:Connect(function()
	if #book == 0 then
		tell("LOST EXPEDITION", "Search the forest for the six expedition journals.")
		return
	end
	readPage(1)
end)
rule(shop, 80, 844)
local eggsTab, _, eggsBtn = button(shop, 22, 93, 155, 37, gold, "VOID EGGS")
local forgeTab, _, forgeBtn = button(shop, 189, 93, 172, 37, violet, "MUTATIONS")
local milestone = label(shop, 384, 87, 475, 28, 18, cream, "")
local rail = panel(shop, 405, 118, 437, 9, rgb(62, 54, 78))
local winFill = new("Frame", rail, { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0 })
new("UICorner", winFill, { CornerRadius = UDim.new(1, 0) })
gradient(winFill, cream, gold)
local story = left(label(shop, 22, 146, 840, 25, 17, muted, ""))
local row = panel(shop, 22, 178, 840, 95, rgb(112, 91, 59))
gradient(row, rgb(62, 47, 38), rgb(28, 23, 31))
local offerName = left(label(row, 106, 9, 413, 33, 26, cream, ""))
local odds = left(label(row, 106, 45, 415, 39, 16, white, ""))
local primary, primaryText, mainBtn = button(row, 545, 21, 275, 45, mint, "")
local prior, _, priorBtn = button(row, 545, 21, 53, 45, violet, "‹")
local following, _, followingBtn = button(row, 767, 21, 53, 45, violet, "›")
local selected = label(row, 602, 21, 161, 45, 19, white, "")
local icon, pickIcon, chosenArt
local options = {
	{ "Golden", "Golden", 5, gold, "1.2× income" },
	{ "Void", "Void", 10, violet, "1.7× income" },
	{ "Astral", "Universe", 25, mint, "3× income" },
}
local petCards = {}
local forging = false
local bag, choice = {}, 0
local function listBag()
	bag = {}
	local inv = me:FindFirstChild("PetInventory")
	if not inv then
		return
	end
	local placed = "," .. (me:GetAttribute("PlacedPets") or "") .. ","
	for _, value in inv:GetChildren() do
		if
			value:IsA("StringValue")
			and (value:GetAttribute("Visual") or "Normal") == "Normal"
			and not placed:find("," .. value.Name .. ",", 1, true)
			and value.Name ~= me:GetAttribute("CarriedPetUid")
		then
			for _, spec in Pets.ForestPets do
				if spec.Id == value.Value then
					table.insert(bag, {
						id = spec.Id,
						uid = value.Name,
						name = spec.DisplayName,
						size = value:GetAttribute("Size") or "Normal",
						income = value:GetAttribute("Income") or 0,
					})
				end
			end
		end
	end
	table.sort(bag, function(a, b)
		return a.uid < b.uid
	end)
end
local function buy(action, uid)
	if not ticket or pending or not shop.Visible or not progress or now() < nextBuy then
		return
	end
	nextBuy = now() + 0.65
	pending = true
	remote:FireServer(action, ticket, uid)
	local request = ticket
	task.delay(5, function()
		if pending and ticket == request then
			dismiss()
			tell("MIRA", "Reopen the shop to check your balance.")
		end
	end)
end
primary.Activated:Connect(function()
	if not progress or pending or forging then
		return
	end
	if not progress.pickaxe then
		buy("Pickaxe")
	elseif progress.eggs > 0 or progress.crystals >= 20 then
		buy("Hatch")
	else
		dismiss()
		tell("CRYSTAL HUNT", "Hold E at any crystal. Veins recharge in 6–10 seconds.")
	end
end)
local footer = label(shop, 20, 479, 844, 32, 16, muted, "")
local function cardArt(card, id, finish)
	if card.key == id .. finish then
		return
	end
	if card.view then
		card.view:Destroy()
		card.view = nil
	end
	local view, model = art(card[1], assets.Pets:FindFirstChild(id), 3, 13, 127, 132, Vector3.new(-0.74, 0.33, -1))
	if view then
		card.view = view
		card.key = id .. finish
		Visuals.ApplyAsync(model, id, finish)
	end
end
for i, spec in options do
	local card =
		panel(shop, 22 + (i - 1) * 284, 288, 272, 183, ({ rgb(76, 99, 153), rgb(71, 138, 169), rgb(201, 131, 46) })[i])
	gradient(card, ({ rgb(25, 36, 68), rgb(24, 56, 75), rgb(92, 43, 20) })[i], rgb(15, 14, 24))
	light(card, 2, 8, 139, 145, Pets.ForestPets[i].Tint, 0.36)
	local rank = label(card, 132, 16, 129, 25, 17, cream, "")
	local name = label(card, 125, 44, 142, 54, 22, white, "")
	local chance = label(card, 125, 99, 142, 34, 25, gold, "")
	local note = label(card, 5, 142, 262, 32, 15, cream, "")
	local hit, text, b = button(card, 10, 135, 252, 34, spec[4], "")
	hit.Activated:Connect(function()
		if not forging or pending or not progress or progress.pearls < spec[3] then
			return
		end
		local pet = bag[choice]
		if not pet and (not progress.pickaxe or (progress.eggs < 1 and progress.crystals < 20)) then
			return
		end
		buy(spec[1], pet and pet.uid)
	end)
	petCards[i] = { card, hit, text, rank = rank, name = name, chance = chance, note = note, btn = b }
end
local function paintShop()
	if not progress then
		return
	end
	local p = progress
	local has = p.eggs > 0 or p.crystals >= 20
	local pet = bag[choice]
	local wins = math.min(p.wins or 0, Pets.DragonGoal)
	milestone.Text = if p.dragon
		then "VOID DRAGON   •   COLLECTED"
		else ("VOID DRAGON   •   %d / %d WINS"):format(wins, Pets.DragonGoal)
	winFill.Size = UDim2.fromScale(wins / Pets.DragonGoal, 1)
	balances.Text = ("%d / 20"):format(p.crystals)
	pearls.Text = tostring(p.pearls)
	logText.Text = ("LOGS  %d / 6"):format(p.notes)
	mainBtn.holder.Visible = not forging
	priorBtn.holder.Visible = forging and #bag > 0
	followingBtn.holder.Visible = priorBtn.holder.Visible
	selected.Visible = forging
	selected.Text = if #bag == 0 then "New egg" elseif pet then ("Pet %d / %d"):format(choice, #bag) else "New egg"
	story.Text = if forging
		then (if #bag == 0
			then "Bring an unmutated Void pet in your bag, or pick a guaranteed mutation for a new egg."
			else "Use the arrows to choose a pet or a new egg. A mutation is permanent.")
		elseif p.notes == 6 then "You found all six pages. Open Logs to read my last entry."
		else "My pickaxe can wake any vein. Bring me 20 crystals and I’ll hatch a Void Egg."
	offerName.Text = if pet then pet.name elseif not p.pickaxe and not forging then "Rift Pickaxe" else "Void Egg"
	odds.Text = if pet
		then pet.size .. "   •   " .. Numbers.Money(pet.income) .. "/s   •   Pearls only"
		elseif not p.pickaxe then "Free permanent tool • Mine any purple crystal."
		elseif p.eggs > 0 then ("%d stored   •   Uses one egg before crystals"):format(p.eggs)
		elseif forging then "20 crystals + listed pearls   •   Same pet odds"
		else "Hold E at any vein. Crystals return in 6–10s."
	primaryText.Text = if pending
		then "PLEASE WAIT"
		elseif not p.pickaxe then "TAKE PICKAXE"
		elseif p.eggs > 0 then "OPEN STORED EGG"
		elseif has then "HATCH • 20 CRYSTALS"
		else "FIND CRYSTALS"
	if icon then
		icon.Visible = (p.pickaxe or forging) and not pet
	end
	if pickIcon then
		pickIcon.Visible = not p.pickaxe and not forging
	end
	if chosenArt and (not pet or chosenArt.Name ~= pet.id) then
		chosenArt:Destroy()
		chosenArt = nil
	end
	if pet and not chosenArt then
		chosenArt = art(row, assets.Pets:FindFirstChild(pet.id), 3, 1, 98, 93, Vector3.new(-0.7, 0.28, -1))
		if chosenArt then
			chosenArt.Name = pet.id
		end
	end
	for i, t in petCards do
		local o = options[i]
		local animal = Pets.ForestPets[i]
		local enough = p.pearls >= o[3]
		local ready = enough and (pet ~= nil or (has and p.pickaxe)) and not pending
		t.rank.Text = if forging then "MUTATION" else string.upper(animal.Rarity)
		t.rank.TextColor3 = if forging then o[4] else animal.Tint:Lerp(white, 0.33)
		t.name.Text = if forging then o[2] else animal.DisplayName
		t.chance.Text = if forging then o[5] else Pets.VoidOdds[i] .. "%"
		t.note.Visible = not forging
		t.note.Text = "VOID EGG   •   HATCH CHANCE"
		t.btn.holder.Visible = forging
		if t.ready ~= ready then
			t.btn.setColors(if ready then UIKit.C.Green else UIKit.C.Grey)
			t.ready = ready
		end
		t[2].Active = ready
		t[3].Text = if pending
			then "PLEASE WAIT"
			elseif ready then (if pet then "APPLY" else "HATCH") .. " • " .. o[3] .. " PEARLS"
			elseif not enough then o[3] .. " PEARLS • NEED " .. (o[3] - p.pearls)
			else "NEED EGG OR PET"
		cardArt(
			t,
			if pet then pet.id elseif forging then "CrownedRift" else animal.Id,
			if forging then o[1] else "Normal"
		)
	end
	local sec = math.max(0, math.ceil((remote:GetAttribute("NextSpawn") or now()) - now()))
	footer.Text = (
		if (remote:GetAttribute("HP") or 0) > 0
			then "Dragon active"
			else ("Next dragon in %02d:%02d"):format(sec // 60, sec % 60)
	) .. "   •   Earn 1–10 Void Pearls per victory   •   30 wins unlock a Void Dragon"
end
local function setMode(forge)
	if pending then
		return
	end
	forging = forge
	listBag()
	choice = if forging and #bag > 0 then 1 else 0
	eggsBtn.setColors(if forging then UIKit.C.Grey else UIKit.C.Yellow)
	forgeBtn.setColors(if forging then UIKit.C.Purple else UIKit.C.Grey)
	paintShop()
end
eggsTab.Activated:Connect(function()
	setMode(false)
end)
forgeTab.Activated:Connect(function()
	setMode(true)
end)
local function cycle(step)
	if pending or not forging then
		return
	end
	choice = (choice + step) % (#bag + 1)
	paintShop()
end
prior.Activated:Connect(function()
	cycle(-1)
end)
following.Activated:Connect(function()
	cycle(1)
end)
local bar = new("Frame", gui, {
	Size = pos(466, 94),
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 7),
	BackgroundTransparency = 1,
	Visible = false,
})
local barScale = new("UIScale", bar, {})
label(bar, 0, 0, 466, 27, 24, white, "VOID DRAGON")
local meter = panel(bar, 43, 32, 390, 25, rgb(24, 7, 44))
local fill = new("Frame", meter, { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 })
new("UICorner", fill, { CornerRadius = UDim.new(0, 11) })
gradient(fill, rgb(255, 134, 249), rgb(170, 41, 242))
for i = 1, 9 do
	new("Frame", meter, {
		BorderSizePixel = 0,
		BackgroundColor3 = rgb(50, 14, 79),
		BackgroundTransparency = 0.38,
		Size = pos(2, 25),
		Position = UDim2.fromScale(i / 10, 0),
	})
end
local health = label(meter, 0, 0, 390, 25, 19, white, "")
local hint = label(bar, 15, 62, 436, 29, 18, white, "")
local recap = panel(gui, 0, 0, 440, 92, violet)
recap.AnchorPoint = Vector2.new(0.5, 0)
recap.Position = UDim2.new(0.5, 0, 0, 8)
recap.Visible = false
gradient(recap, rgb(57, 37, 95), rgb(19, 15, 42))
local recapScale = new("UIScale", recap, {})
local resultName = label(recap, 8, 5, 424, 27, 21, gold, "")
local resultStats = label(recap, 8, 35, 424, 22, 17, white, "")
local resultReward = label(recap, 8, 60, 424, 23, 17, mint, "")
local recapUntil = 0
local function showResult(report)
	resultName.Text = if report.won then "VOID DRAGON DEFEATED" else "THE DRAGON ESCAPED"
	resultStats.Text = ("%d damage   •   %d hits   •   %d critical"):format(
		report.damage,
		report.hits,
		report.crits
	)
	resultReward.Text = if report.earned
		then ("+%d Void Pearls   •   %d held"):format(report.earned, report.pearls)
		elseif not report.won then "Next hunt on the hour or half hour"
		elseif not report.inRange then "Too far away at victory. Stay near the star."
		else "Pearls already collected this cycle"
	recapUntil = now() + 5.5
end
local impact = label(bar, 70, 91, 326, 38, 29, mint, "")
local hpText = label(bar, 0, 131, 466, 23, 17, white, "")
local taken, damageUntil = 0, 0
local markedUntil = 0
local lastRoar = 0
local hitUntil = 0
local function fit()
	local s = gui.AbsoluteSize
	shopScale.Scale = math.clamp(math.min((s.X - 22) / 884, (s.Y - 18) / 524), 0.28, 1.22)
	revealScale.Scale = math.clamp(math.min((s.X - 22) / 430, (s.Y - 18) / 426), 0.36, 1.18)
	pageScale.Scale = math.clamp(math.min((s.X - 20) / 455, (s.Y - 16) / 284), 0.45, 1)
	barScale.Scale = math.clamp(math.min((s.X - 14) / 466, s.Y / 430), 0.52, 1.15)
	recapScale.Scale = barScale.Scale
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()
local function decorate(model)
	for _, obj in model:GetDescendants() do
		if obj:IsA("BasePart") then
			obj.Anchored = true
			obj.CanCollide, obj.CanTouch, obj.CanQuery = false, false, false
		elseif obj:IsA("LuaSourceContainer") then
			obj:Destroy()
		end
	end
end
local function spark(at, tint, diameter)
	if not fx or Gui.ReducedMotionEnabled then
		return
	end
	local orb = new("Part", fx, {
		Name = "RiftFlash",
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		CastShadow = false,
		Color = tint,
		Material = Enum.Material.Neon,
		Shape = Enum.PartType.Ball,
		CFrame = CFrame.new(at),
		Size = Vector3.one,
		Transparency = 0.25,
	})
	Tween:Create(orb, TweenInfo.new(0.38), { Transparency = 1, Size = Vector3.one * diameter }):Play()
	Debris:AddItem(orb, 0.5)
end
local function inert(name, at, parent, tint)
	return new("Part", parent, {
		Name = name,
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		CastShadow = false,
		Size = Vector3.one,
		Material = Enum.Material.Neon,
		Color = tint,
		Position = at,
	})
end
local function dragonTarget(center)
	local core = king and king:FindFirstChild("Void_Core", true)
	return if core then core.Position else center + Vector3.yAxis * 31
end
local function numberBurst(at, damage, critical)
	local pin = inert("Hit", at, fx, white)
	pin.Transparency = 1
	local tag = new(
		"BillboardGui",
		pin,
		{
			Size = pos(260, 80),
			AlwaysOnTop = true,
			Adornee = pin,
			StudsOffsetWorldSpace = Vector3.new(0, 2, 0),
			MaxDistance = 175,
		}
	)
	label(
		tag,
		0,
		0,
		260,
		76,
		if critical then 44 else 37,
		if critical then gold else white,
		(if critical then "CRIT!  " else "") .. "−" .. damage
	)
	if not Gui.ReducedMotionEnabled then
		Tween:Create(
			tag,
			TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ StudsOffsetWorldSpace = Vector3.new(1, 10, 0) }
		):Play()
	end
	Debris:AddItem(pin, 0.82)
end
local function fly(shooter, origin, damage, critical)
	local center = remote:GetAttribute("Arena")
	if not center or not shooter or not fx then
		return
	end
	if shooter == me then
		impact.Text = (if critical then "CRITICAL   " else "HIT   ") .. "−" .. damage .. " HP"
		impact.TextColor3 = if critical then gold else mint
		hitUntil = now() + 0.85
	end
	local char = shooter.Character
	local hand = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
	local from = if hand then hand.Position else origin + Vector3.new(0.8, 1, 0)
	local start = fx
	local target = dragonTarget(center)
	local tint = if critical then gold else mint
	local folder = assets:FindFirstChild("Spears")
	local source = folder
		and (
			folder:FindFirstChild(shooter:GetAttribute("EquippedSpearId") or "")
			or folder:FindFirstChild("Master_Spear")
		)
	local spear = if source then source:Clone() else Instance.new("Model")
	decorate(spear)
	local handle = spear:FindFirstChild("SpearHandle")
	if handle then
		spear.PrimaryPart = handle
	end
	if source then
		spear:ScaleTo(if shooter == me then 1.65 else 1.18)
	end
	if handle then
		spear:PivotTo(CFrame.lookAt(from, target))
	end
	local core = inert("RiftPoint", from, spear, tint)
	core.Size = Vector3.new(0.36, 0.36, 4.7)
	if not handle then
		spear.PrimaryPart = core
	end
	core.CFrame = CFrame.lookAt(from, target) * CFrame.new(0, 0, -1.2)
	local first = new("Attachment", core, { Position = Vector3.new(-0.49, 0, 1.8) })
	local second = new("Attachment", core, { Position = Vector3.new(0.49, 0, 1.8) })
	if not Gui.ReducedMotionEnabled then
		new("Trail", core, {
			Attachment0 = first,
			Attachment1 = second,
			LightEmission = 1,
			FaceCamera = true,
			Color = ColorSequence.new(white, tint),
			Lifetime = 0.19,
			Transparency = NumberSequence.new(0.08, 1),
		})
	end
	spear.Parent = start
	Debris:AddItem(spear, 1.4)
	local seconds = math.clamp((target - from).Magnitude / 119, 0.32, 0.72)
	local elapsed = 0
	local side = (target - from):Cross(Vector3.yAxis)
	if side.Magnitude > 0.01 then
		side = side.Unit
	end
	local lift = Vector3.yAxis * 5 + side * 3.5
	while elapsed < seconds do
		elapsed += Run.RenderStepped:Wait()
		if not spear.Parent or fx ~= start then
			return
		end
		if king then
			target = dragonTarget(center)
		end
		local t = math.min(1, elapsed / seconds)
		local point = from:Lerp(target, t) + lift * (4 * t * (1 - t))
		spear:PivotTo(CFrame.lookAt(point, point + target - from + lift * (4 - 8 * t)))
	end
	spear:Destroy()
	if fx == start then
		spark(target, tint, if critical then 15 else 8)
		if shooter == me then
			numberBurst(target, damage, critical)
		end
	end
end
local function meteor(at, deadline, radius)
	local center = remote:GetAttribute("Arena")
	if not fx or not center or deadline <= now() then
		return
	end
	markedUntil = deadline
	local target = Vector3.new(at.X, math.max(center.Y + 0.9, at.Y - 2.5), at.Z)
	local circle = inert("MeteorWarning", target, fx, rgb(255, 60, 54))
	circle.Shape = Enum.PartType.Cylinder
	circle.Size = Vector3.new(0.15, radius * 2, radius * 2)
	circle.CFrame = CFrame.new(target) * CFrame.Angles(0, 0, math.pi / 2)
	circle.Transparency = 0.45
	Debris:AddItem(circle, deadline - now() + 0.15)
	if not Gui.ReducedMotionEnabled then
		local ball = inert("Meteor", dragonTarget(center), fx, rgb(255, 116, 43))
		ball.Shape = Enum.PartType.Ball
		ball.Size = Vector3.one * 4
		local dt = math.max(0.05, deadline - now())
		Tween:Create(ball, TweenInfo.new(dt, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = target })
			:Play()
		Debris:AddItem(ball, dt)
		local visit = fx
		task.delay(dt, function()
			if fx == visit then
				spark(target, circle.Color, radius * 2)
			end
		end)
	end
end
local function burst(at, group, loop)
	if not fx or not kit or Gui.ReducedMotionEnabled then
		return
	end
	local anchor = new("Part", fx, {
		Name = group,
		Size = Vector3.one,
		Transparency = 1,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Anchored = true,
		Position = at,
	})
	for _, emitter in kit[group]:GetChildren() do
		local p = emitter:Clone()
		p.Rate = math.min(p.Rate, 4)
		p.Parent = anchor
		if loop then
			p.Enabled = true
		else
			p:Emit(5)
		end
	end
	if not loop then
		Debris:AddItem(anchor, 4)
	end
	return anchor
end
local curves, tracks, glow
local function playIdle(t)
	if not tracks or Gui.ReducedMotionEnabled then
		return
	end
	local f = (t % 10) * 10
	local i = math.min(100, math.floor(f) + 1)
	for bone, poses in tracks do
		bone.Transform = poses[i]:Lerp(poses[i + 1], f % 1)
	end
end
local function showDragon(center)
	if not kit then
		return
	end
	king = kit.Void_Dragon:Clone()
	decorate(king)
	king.Name = "Void Dragon"
	king:ScaleTo(1.75)
	king:PivotTo(CFrame.new(center + Vector3.yAxis * 29))
	king.Parent = fx
	local slot = remote:GetAttribute("Ends") or 0
	if slot ~= lastRoar then
		lastRoar = slot
		-- Same roar used by the Realm I hunt cinematic, routed through SFX.
		local soundService = game:GetService("SoundService")
		local roar = new("Sound", soundService, {
			Name = "VoidDragonRoar",
			SoundId = "rbxassetid://511715134",
			Volume = 0.67,
			PlaybackSpeed = 0.82,
			SoundGroup = soundService:FindFirstChild("SFX"),
		})
		roar:Play()
		Debris:AddItem(roar, 8)
	end
	glow = burst(center + Vector3.yAxis * 18, "Runes", true)
	tracks = {}
	for _, o in king:GetDescendants() do
		if o:IsA("Bone") and curves[o.Name] then
			tracks[o] = curves[o.Name]
		end
	end
	ring = new("Folder", fx, { Name = "DragonPulse" })
	for i = 1, 32 do
		new("Part", ring, {
			Anchored = true,
			CanCollide = false,
			CanTouch = false,
			CanQuery = false,
			CastShadow = false,
			Material = Enum.Material.Neon,
			Size = Vector3.new(9.15, 0.22, 0.48),
			Color = violet,
			CFrame = CFrame.new(center) * CFrame.Angles(0, i * math.pi / 16, 0) * CFrame.new(0, 0.64, 46),
		})
	end
end
local function guideMira(point)
	if guide or not fx or not point then
		return
	end
	local target = new("Part", fx, {
		Name = "MeetMira",
		Size = Vector3.one,
		Position = point + Vector3.yAxis * 8,
		Transparency = 1,
		Anchored = true,
		CanTouch = false,
		CanQuery = false,
		CanCollide = false,
	})
	local g =
		new("BillboardGui", target, { AlwaysOnTop = true, Size = pos(54, 68), Adornee = target, MaxDistance = 135 })
	new("ImageLabel", g, {
		Image = guides.Arrow,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
	})
	if not Gui.ReducedMotionEnabled then
		Tween:Create(
			g,
			TweenInfo.new(0.68, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ StudsOffset = Vector3.yAxis }
		):Play()
	end
	guide = target
end
local function strike()
	if
		not gui.Enabled
		or shade.Visible
		or Gui.MenuIsOpen
		or Input:GetFocusedTextBox()
		or me:GetAttribute("RealmReturning")
	then
		return
	end
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	local center = remote:GetAttribute("Arena")
	if not root or not center or (root.Position - center).Magnitude > 95 or (remote:GetAttribute("HP") or 0) <= 0 then
		return
	end
	if now() < nextThrow or now() < stunned then
		return
	end
	nextThrow = now() + 0.9
	if (me:GetAttribute("CarriedPetUid") or "") ~= "" or me:GetAttribute("SpearHandlingState") == "Back" then
		tell("EQUIP YOUR SPEAR", "Select your spear in slot 1.")
		return
	end
	remote:FireServer("Strike")
end
Input.InputBegan:Connect(function(input, used)
	if used then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
		strike()
	end
end)
Input.TouchTapInWorld:Connect(function(_, used)
	if not used then
		strike()
	end
end)
local paintVein
local lastVeinPaint = -1
local lastShopPaint = -1
local function update()
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	local center = remote:GetAttribute("Arena")
	if not root or not center or not progress then
		return
	end
	local t = now()
	if t >= lastVeinPaint then
		lastVeinPaint = t + 0.25
		for obj, key in seenPrompts do
			if obj.Parent then
				paintVein(obj, key)
			end
		end
	end
	local mira = remote:GetAttribute("Merchant")
	if shop.Visible or (page and journal.Visible) then
		if not mira or (root.Position - mira).Magnitude > 14 or t - openedAt >= 89 then
			dismiss()
		elseif shop.Visible and (lastShopPaint ~= math.floor(t) or pending) then
			lastShopPaint = math.floor(t)
			paintShop()
		end
	end
	if not progress.pickaxe and not shade.Visible then
		guideMira(mira)
	elseif guide then
		guide:Destroy()
		guide = nil
	end
	local distance = (root.Position - center).Magnitude
	local hp = remote:GetAttribute("HP") or 0
	bar.Visible = hp > 0 and distance < 155 and not shade.Visible
	recap.Visible = t < recapUntil and not shade.Visible and not bar.Visible
	impact.Visible = t < hitUntil
	if hp <= 0 or distance > 300 then
		if king then
			if hp <= 0 then
				burst(center + Vector3.yAxis * 30, "Shards")
				spark(center + Vector3.yAxis * 30, violet, 30)
			end
			king:Destroy()
			king = nil
			tracks = nil
			ring:Destroy()
			ring = nil
			pulseAt = 0
			if glow then
				glow:Destroy()
				glow = nil
			end
		end
		return
	end
	local pulse = (remote:GetAttribute("Pulse") or 0) - t
	local slam = remote:GetAttribute("Attack") == "Meteor"
	local warning = pulse <= (if slam then 2 else 1.6)
	if not king then
		showDragon(center)
	end
	if king then
		local phase = t * 0.82
		local ease = if Gui.ReducedMotionEnabled then 0.18 else 1
		local dive = if warning then math.sin(math.clamp(1 - pulse / 2, 0, 1) * math.pi) else 0
		local at = center
			+ Vector3.new(
				math.sin(phase) * 15 * ease,
				28 + (math.cos(phase * 2) * 3.1 - dive * 8) * ease,
				math.sin(phase * 2) * 8 * ease
			)
		local target = Vector3.new(root.Position.X, at.Y, root.Position.Z)
		if (target - at).Magnitude > 1 then
			local goal = CFrame.lookAt(at, target)
				* CFrame.Angles(-0.13 - dive * 0.38 * ease, 0, math.cos(phase) * 0.18 * ease)
			king:PivotTo(king:GetPivot():Lerp(goal, 0.23))
		end
		playIdle(t)
		local pulseWarning = warning and not slam
		if ring:GetAttribute("Warning") ~= pulseWarning then
			ring:SetAttribute("Warning", pulseWarning)
			for _, beam in ring:GetChildren() do
				beam.Color = if pulseWarning then gold else violet
			end
			if not warning and pulseAt > 0 then
				burst(center + Vector3.yAxis * 18, "Shards")
			end
			pulseAt = t
		end
	end
	if not bar.Visible then
		return
	end
	local cap = math.max(1, remote:GetAttribute("MaxHP") or 0)
	local left = math.max(0, math.ceil((remote:GetAttribute("Ends") or 0) - t))
	fill.Size = UDim2.fromScale(math.min(hp / cap, 1), 1)
	health.Text = ("%d / %d HP"):format(hp, cap)
	local hum = me.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hpText.Text = ("YOU  %d / %d HP"):format(math.ceil(hum.Health), math.ceil(hum.MaxHealth))
			.. (if t < damageUntil then "   −" .. taken .. " HP" else "")
		hpText.TextColor3 = if t < damageUntil or hum.Health <= hum.MaxHealth * 0.3 then rgb(255, 97, 96) else mint
	end
	local cue = if t < markedUntil
		then "MOVE OUT OF RED!"
		elseif distance > 95 then "Move closer"
		elseif t < stunned then "Stunned"
		elseif warning and not slam and distance <= 46 then "JUMP!"
		elseif warning and pulse > 0.4 and pulse <= 1.6 then "Double damage!"
		elseif warning and not slam then "Outside pulse"
		elseif t < nextThrow then "Reloading"
		elseif Input.TouchEnabled then "Tap to throw"
		else "Click to throw"
	hint.TextColor3 = if t < markedUntil then rgb(255, 95, 89) elseif warning then gold else white
	hint.Text = ("%02d:%02d   •   %s   •   %s %.1fs"):format(
		left // 60,
		left % 60,
		cue,
		if slam then "Meteor" else "Pulse",
		math.max(0, pulse)
	)
end
local function mine(at)
	if not kit or not fx or Gui.ReducedMotionEnabled then
		return
	end
	local axe = kit.Pickaxe:Clone()
	axe.Parent = fx
	Debris:AddItem(axe, 0.7)
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if root and (root.Position - at).Magnitude > 0.2 then
		local basis = CFrame.lookAt(at, root.Position)
		for i = 1, 12 do
			if not axe.Parent then
				return
			end
			axe:PivotTo(basis * CFrame.new(0, 1.9, -2) * CFrame.Angles(-1.3 + 2.55 * i / 12, 0, 0.4))
			Run.RenderStepped:Wait()
		end
	end
	axe:Destroy()
	burst(at, "Shards")
end
-- Prompts are local to the visitor. Do not mark the map or disclose unseen locations.
paintVein = function(prompt, key)
	if not progress then
		return
	end
	local seconds = math.ceil(((progress.readyAt or {})[tonumber(key)] or 0) - now())
	prompt.ActionText = if progress.crystals >= 20
		then "Pouch full"
		elseif not progress.pickaxe then "Pickaxe needed"
		elseif seconds > 0 then "Recharge • " .. seconds .. "s"
		else "Mine crystal"
end
promptService.PromptHidden:Connect(function(prompt)
	seenPrompts[prompt] = nil
end)
promptService.PromptShown:Connect(function(prompt)
	if not gui.Enabled then
		return
	end
	local key = prompt.Name:match("^VoidCrystal(%d+)$")
	if key then
		seenPrompts[prompt] = key
		paintVein(prompt, key)
	end
end)
remote.OnClientEvent:Connect(function(kind, a, b, c, d)
	if not gui.Enabled then
		return
	end
	if kind == "Progress" then
		local first = not progress
		progress = a
		lastShopPaint = -1
		for obj, key in seenPrompts do
			if obj.Parent then
				paintVein(obj, key)
			end
		end
		if first and not a.pickaxe then
			task.delay(3.2, function()
				if gui.Enabled and progress and not progress.pickaxe and not shade.Visible then
					tell("THE LAST STAR", "Follow the golden arrow. Mira has a pickaxe for you.")
				end
			end)
		end
	elseif kind == "Shop" and progress then
		if reveal.Visible then
			remote:FireServer("Close", a)
			return
		end
		ticket, book, pending, page, openedAt = a, b or {}, false, nil, now()
		if #book == 6 then
			table.insert(book, {
				day = "51  •  MIRA",
				text = "The last page was sewn into my coat. The expedition took the star apart to power their machines. The dragon has been bringing it home, one pearl at a time. When your egg opens, listen. Every little heartbeat is a piece of the star finding its way back.",
			})
		end
		setMode(false)
		open(shop)
	elseif kind == "Note" then
		prev.Visible = false
		nextLog.Visible = false
		page = nil
		closeText.Text = "CLOSE"
		pageTitle.Text = if b
			then "ARCHIVE COMPLETE   +3 VOID EGGS"
			else "RESEARCH LOG  •  " .. (if progress then progress.notes else 0) .. "/6"
		body.Text = a
		open(journal)
	elseif kind == "Notice" then
		pending = false
		if shop.Visible and progress and progress.pickaxe and a:find("Pickaxe acquired", 1, true) then
			dismiss()
		end
		tell("VOIDED FOREST", a)
	elseif kind == "Mined" then
		task.spawn(mine, a)
		tell(
			("CRYSTAL   %d / 20"):format(b),
			if b >= 20 then "Return to Mira to forge an egg." else "Mine another vein or let this one recharge."
		)
	elseif kind == "Spear" then
		task.spawn(fly, a, b, c, d)
	elseif kind == "DragonPet" then
		feedback.Play("LevelUp")
		tell("30 VICTORIES", "Your own Void Dragon is locked in Pets!")
	elseif kind == "Result" then
		showResult(a)
	elseif kind == "Mark" then
		meteor(a, b, c)
	elseif kind == "Stun" then
		stunned = a
		taken = b or 0
		damageUntil = now() + 1.3
	elseif kind == "Hatched" then
		if progress and d then
			revealPet(a, b, c, d)
		else
			dismiss()
			tell("VOID EGG", a .. " added to Pets")
		end
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if root then
			spark(root.Position, if c == "Void" then violet else mint, 12)
			burst(root.Position, "Runes")
		end
	end
end)
local function loadArt()
	local folder = Storage:WaitForChild("VoidRelics", 15)
	if not folder or kit then
		return
	end
	local d = folder:WaitForChild("Void_Dragon", 10)
	local animations = folder:WaitForChild("Idle", 10)
	if not d or not animations then
		return
	end
	local loaded = {}
	for i = 1, 9 do
		local track = animations:WaitForChild("Track" .. math.min(83, i * 10), 5)
		if track then
			for name, list in Http:JSONDecode(track.Value) do
				local poses = {}
				for j, a in list do
					local cf = CFrame.new(table.unpack(a))
					poses[j] = cf.Rotation + cf.Position * 1.75
				end
				loaded[name] = poses
			end
		end
	end
	if kit then
		return
	end
	curves = loaded
	kit = folder
	icon = art(row, kit.VoidEgg, 3, 0, 98, 94, Vector3.new(0.45, 0.25, -1))
	pickIcon = art(row, kit.Pickaxe, 3, 0, 98, 94, Vector3.new(0.4, 0.1, -1))
	local portrait = art(bar, d, 0, 14, 72, 65, Vector3.new(-0.18, 0.34, -1))
	if portrait then
		portrait.ZIndex = 4
	end
	if progress then
		paintShop()
	end
end
local function sync()
	if render then
		render:Disconnect()
		render = nil
	end
	if fx then
		fx:Destroy()
		fx = nil
	end
	dismiss()
	king, ring, progress, guide, tracks, glow = nil, nil, nil, nil, nil, nil
	bar.Visible = false
	recap.Visible = false
	recapUntil = 0
	hitUntil = 0
	stunned, nextThrow, pulseAt = 0, 0, 0
	markedUntil, damageUntil = 0, 0
	gui.Enabled = me:GetAttribute("RealmPreview") == true
	if not gui.Enabled then
		return
	end
	fit()
	fx = new("Folder", workspace, { Name = "LocalVoidEffects" })
	local visit = fx
	local elapsed = 0
	render = Run.RenderStepped:Connect(function(dt)
		elapsed += dt
		if elapsed >= 1 / 30 then
			elapsed = 0
			update()
		end
	end)
	if not kit then
		task.spawn(loadArt)
	end
	task.spawn(function()
		while fx == visit and not progress do
			if remote:GetAttribute("Arena") then
				remote:FireServer("Sync")
			end
			task.wait(1)
		end
	end)
end
me:GetAttributeChangedSignal("RealmPreview"):Connect(sync)
sync()
