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
	{
		Size = pos(884, 524),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.one / 2,
		BackgroundTransparency = 1,
		ZIndex = 6,
	}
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
local modal
local extra = { thumb = require(Storage.Shared:WaitForChild("ViewportModelCache")) }
local function dismiss()
	if ticket then
		remote:FireServer("Close", ticket)
	end
	ticket, book, page, pending = nil, {}, nil, false
	clearPreview()
	reveal.Visible = false
	if extra.content then
		extra.content.Visible = false
	end
	if shade.Visible then
		Motion.Closed("VoidShop")
		feedback.Focus(false)
		feedback.Close()
	end
	shop.Visible = false
	journal.Visible = false
	shade.Visible = false
	modal.Enabled = false
end
-- MenuMotion disables idle menus after 1.5s. Only register the modal,
-- never the persistent realm HUD that receives prompt and combat events.
modal = new(
	"ScreenGui",
	gui.Parent,
	{
		Name = "VoidShop",
		Enabled = false,
		ResetOnSpawn = false,
		DisplayOrder = 13,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}
)
shade.Parent, shell.Parent, journal.Parent, reveal.Parent = modal, modal, modal, modal
Motion.Register("VoidShop", { gui = modal, window = shop, dismissible = false, close = dismiss })
local function open(f)
	modal.Enabled = true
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
	pageTitle.Text = if item.day == "STAR COMPASS" then item.day else ("DAY %s    •    %d / %d"):format(item.day, index, #book)
	body.Text = item.text
	closeText.Text = "BACK TO STILLE"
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
local function art(parent, source, x, y, w, h, look, still)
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
	local model = if still then extra.thumb.Clone(source) else source:Clone()
	model.Parent = frame
	local bounds, size = model:GetBoundingBox()
	if size.Magnitude <= 0 then
		frame:Destroy()
		return
	end
	local distance = math.max(size.X * h / w, size.Y, size.Z * 0.8) * (if still then 1.82 else 1.96)
	camera.CFrame = CFrame.lookAt(bounds.Position + look.Unit * distance, bounds.Position)
	if still then extra.thumb.BindPortrait(frame, source) end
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
	if not details.star then
		local ok, shown = pcall(function()
			return require(script.Parent.GiantEggClient.Reward).Shop("Void", id, details.size, visual, details.income, details.first)
		end)
		if ok and shown then
			dismiss()
			return
		end
	end
	local ink = accents[visual] or mint
	badge.Text = if details.star
		then "STARHEART  •  +50% INCOME"
		else "VOID EGG  •  " .. string.upper(Pets.Get(id).Rarity)
	badge.TextColor3 = ink
	hatchName.Text = name
	hatchValue.Text = Numbers.Money(details.income or 0) .. "/s   •   Locked in Pets"
	feedback.Play("Purchase")
	hatchCost.Text = (
		if details.star
			then "1 Starheart used"
			elseif details.stored then "1 stored egg"
			else "20 crystals"
	)
		.. "   •   "
		.. progress.crystals .. " crystals left"
	open(reveal)
	local source = assets.Pets:FindFirstChild(id)
	if source then
		local view, model = art(spotlight, source, 3, 2, 380, 191, Vector3.new(-0.36, 0.18, -1))
		if not view then return end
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
gradient(shop, rgb(43, 30, 66), rgb(15, 13, 28))
UIKit.studs(shop, 24, 0.965, 1)
-- A single clock for the shop. Only draw while the shop is actually on screen.
local twinkles = {}
local function jewel(parent, x, y, px, tint)
	local facet = new("ImageLabel", parent, {
		AnchorPoint = Vector2.one / 2,
		BackgroundTransparency = 1,
		Image = ShopFx.Sparkle,
		Position = pos(x, y),
		Size = pos(px, px),
		ImageColor3 = tint,
		ImageTransparency = 0.16,
		ZIndex = 3,
	})
	table.insert(twinkles, facet)
	return facet
end
local function halo(parent, x, y, width, tint)
	local pool = panel(parent, x, y, width, 9, tint)
	pool.BackgroundColor3 = tint
	pool.BackgroundTransparency = 0.62
	light(parent, x - 4, y - 8, width + 8, 26, tint, 0.28)
end
jewel(shop, 224, 28, 21, gold)
jewel(shop, 209, 13, 10, white)

light(shop, 2, 0, 392, 86, violet, 0.74)
local title = left(label(shop, 23, 9, 254, 39, 35, white, "VOID SHOP"))
new("UIGradient", title, { Rotation = 90, Color = ColorSequence.new(cream, gold) })
left(label(shop, 24, 47, 265, 22, 16, muted, "Stille   •   Voided Forest"))
local logs, logText = button(shop, 255, 21, 148, 38, violet, "JOURNAL")
local function currency(x, tint, name, glyph)
	local box = panel(shop, x, 11, 176, 58, tint:Lerp(rgb(52, 36, 90), 0.56))
	gradient(box, tint:Lerp(rgb(26, 21, 48), 0.84), rgb(16, 12, 31))
	light(box, 2, 2, 54, 54, tint, 0.44)
	label(box, 5, 3, 48, 50, 34, white, glyph)
	jewel(box, 44, 8, 12, white)
	label(box, 52, 32, 118, 20, 14, tint, name)
	return label(box, 52, 3, 118, 30, 25, white, "0")
end
local balances = currency(425, mint, "CRYSTALS", "💎")
local winsText = currency(614, gold, "DRAGON WINS", "🏆")
logs.Activated:Connect(function()
	if #book == 0 then
		tell("LOST EXPEDITION", "Search the forest for the six expedition journals.")
		return
	end
	readPage(1)
end)
rule(shop, 80, 844)
local eggsTab, _, eggsBtn = button(shop, 22, 92, 250, 38, gold, "🥚  VOID EGGS")
local heartTab, heartText, heartBtn = button(shop, 284, 92, 244, 38, mint, "STARHEART")
local bossTab, milestone, bossBtn = button(shop, 540, 92, 322, 38, violet, "BOSS PATH")
local main =
	new("Frame", shop, { Name = "Armory", BackgroundTransparency = 1, Size = pos(844, 332), Position = pos(20, 141) })
local petCards = {}
local function rays(parent,x,y,w,h,tint)
	new(
		"ImageLabel",
		parent,
		{
			BackgroundTransparency = 1,
			Position = pos(x, y),
			Size = pos(w, h),
			Image = ShopFx.Rays,
			ImageTransparency = 0.79,
			ImageColor3 = tint,
		}
	)
	light(parent, x, y, w, h, tint, 0.45)
end
-- One featured offer, then a row of inspectable drops. The ticket never
-- changes hands when looking at a model.
local row = panel(main, 2, 4, 840, 122, gold)
gradient(row, rgb(105, 54, 185), rgb(30, 18, 59))
UIKit.studs(row, 20, 0.93, 1)
rays(row, 2, 0, 164, 121, violet)
halo(row, 37, 104, 96, mint)
jewel(row, 19, 40, 20, mint)
jewel(row, 128, 13, 22, gold)
jewel(row, 138, 86, 13, white)
extra.placeholder = label(row, 12, 9, 144, 99, 70, white, "🥚")
left(label(main, 4, 131, 357, 23, 16, cream, "VOID EGG   •   POSSIBLE PETS"))
local hint = label(main, 507, 131, 332, 23, 15, muted, "Tap a pet to view in 3D")
hint.TextXAlignment = Enum.TextXAlignment.Right
for i, spec in Pets.ForestPets do
	local tint = spec.Tint
	local card = panel(main, 2 + (i - 1) * 169, 159, 162, 170, if i == 5 then gold else tint)
	gradient(card, tint:Lerp(rgb(24, 13, 52), 0.25), rgb(20, 15, 37))
	UIKit.studs(card, 17, 0.92, 1)
	rays(card, 5, 1, 152, 140, tint)
	halo(card, 39, 101, 84, tint)
	jewel(card, 16, 67, 13, white)
	if i >= 4 then
		jewel(card, 136, 36, 20, gold)
		jewel(card, 145, 94, 13, white)
	end
	local band = panel(card, 7, 6, 94, 20, tint:Lerp(rgb(17, 11, 33), 0.51))
	label(band, 1, 0, 92, 20, 14, tint, string.upper(spec.Rarity))
	local chance = label(card, 103, 4, 54, 23, 18, gold, "")
	local name = label(card, 3, 111, 156, 27, 18, white, spec.DisplayName)
	local well = panel(card, 7, 139, 148, 25, tint:Lerp(rgb(16, 12, 32), 0.65))
	well.BackgroundColor3 = rgb(15, 13, 28)
	local rate = Numbers.Money(Pets.GetMoneyPerSecond(spec)) .. "/s"
	label(well, 1, 0, 146, 25, 17, rgb(163, 252, 95), rate)
	local inspect = new("TextButton", card, {
		Name = "Inspect", Text = "", ZIndex = 5, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
	})
	inspect.Activated:Connect(function()
		if pending or not shop.Visible then return end
		local viewer = require(Storage.Shared:WaitForChild("CreatureViewer"))
		viewer.Open({
			preview = true, petId = spec.Id, name = spec.DisplayName, rarity = spec.Rarity,
			look = { edge = tint, glow = tint }, nowTitle = "CHANCE PER EGG", now = Pets.VoidOdds[i] .. "%",
			withTitle = "BASE INCOME", with = rate, note = "Drag to rotate. Scroll or pinch to zoom.",
		})
	end)
	petCards[i] = { cell = card, chance = chance, name = name, inspect = inspect }
end
local icon, pickIcon
local lastShine = 0
local function lightShop(t)
	if t < lastShine or Gui.ReducedMotionEnabled or me:GetAttribute("PerformanceMode") then
		return
	end
	lastShine = t + 1 / 24
	for i, star in twinkles do
		if star.Visible and star.Parent then
			local beat = (1 + math.sin(t * 2.9 + i * 1.76)) * 0.5
			star.ImageTransparency = 0.05 + 0.84 * beat
			star.Rotation = beat * 39 - 19
		end
	end
	if main.Visible then
		if icon and icon.Visible then
			icon.Position = pos(8, 3 + 3 * math.sin(t * 2.5))
			icon.Rotation = 4 * math.sin(t * 1.5)
		end
		for i, card in petCards do
			if card.portrait then
				card.portrait.Position = pos(4, 26 + 2 * math.sin(t * 2.4 + i * 0.83))
			end
		end
	end
end
local offerName = left(label(row, 170, 9, 386, 33, 28, cream, ""))
local odds = left(label(row, 171, 45, 372, 40, 17, white, ""))
local track = panel(row, 171, 97, 363, 9, rgb(19, 10, 37))
local barFill = new("Frame", track, { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, BackgroundColor3 = mint })
new("UICorner", barFill, { CornerRadius = UDim.new(0, 5) })
local primary, primaryText, mainBtn = button(row, 567, 48, 252, 51, mint, "")
local status = label(row, 565, 11, 256, 30, 18, cream, "")
local footer = label(shop, 18, 481, 848, 32, 16, muted, "")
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
			tell("STILLE", "Reopen the shop to check your balance.")
		end
	end)
end
primary.Activated:Connect(function()
	if not progress or pending or extra.mode then
		return
	end
	if progress.eggs > 0 or progress.crystals >= 20 then
		buy("Hatch")
	elseif not progress.pickaxe then
		buy("Pickaxe")
	else
		dismiss()
		tell("CRYSTAL HUNT", "Equip your Rift Pickaxe. Hold E to mine. Each vein rests for 60s.")
	end
end)
-- Both panels live inside the same modal, with the same close, scale
-- and server ticket as the egg shop. No new fullscreen input capture.
do
	local content = panel(shop, 18, 150, 848, 322, violet)
	content.Active = true
	content.ZIndex = 15
	content.BackgroundColor3 = rgb(23, 20, 36)
	content.Visible = false
	extra.content = content
	local views = {}
	local function view(name)
		local v = new(
			"Frame",
			content,
			{ Name = name, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false }
		)
		views[name] = v
		return v
	end
	local rewards = view("Rewards")
	local strip = panel(rewards, 7, 6, 834, 44, rgb(214, 157, 255))
	gradient(strip, rgb(186, 106, 253), rgb(99, 45, 190))
	left(label(strip, 16, 2, 380, 38, 25, cream, "DRAGON REWARDS"))
	local tally = label(strip, 440, 4, 386, 36, 19, cream, "")
	local cards = {}
	local function bossCards()
		local nextWin = (progress.wins or 0) + 1
		local progressShown = false
		for i, spec in Pets.DragonRewards do
			local c = cards[i]
			if not c then
				local cell = panel(rewards, 10 + (i - 1) * 166, 61, 162, 250, spec.Tint)
				gradient(cell, spec.Tint:Lerp(rgb(22,16,46), 0.46), rgb(17,14,35))
				new(
					"ImageLabel",
					cell,
					{
						BackgroundTransparency = 1,
						Image = ShopFx.Rays,
						ImageTransparency = 0.68,
						Size = pos(152, 152),
						Position = pos(5, 1),
					}
				)
				label(cell, 4, 3, 154, 24, 17, cream, if spec.Goal == 1 then "1 WIN" else spec.Goal .. " WINS")
				label(cell, 4, 125, 154, 20, 15, spec.Tint, string.upper(spec.Rarity))
				label(cell, 3, 144, 156, 33, 19, white, spec.DisplayName)
				label(
					cell,
					3,
					177,
					156,
					22,
					17,
					gold,
					if spec.Hearts then "+50% INCOME" else Numbers.Money(Pets.GetMoneyPerSecond(spec)) .. "/s"
				)
				local glint = jewel(cell, 138, 35, 23, gold)
				local flash = jewel(cell, 21, 98, 15, white)
				local foot = panel(cell, 8, 207, 146, 34, white)
				c = {
					cell = cell,
					glint = glint,
					flash = flash,
					foot = foot,
					status = label(foot, 1, 1, 144, 32, 18, white, ""),
				}
				cards[i] = c
				if not spec.Hearts then
					local inspect = new("TextButton", cell, {
						Name = "InspectReward", Text = "", ZIndex = 8,
						BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
					})
					inspect.Activated:Connect(function()
						if pending or not shop.Visible then return end
						require(Storage.Shared:WaitForChild("CreatureViewer")).Open({
							preview = true, petId = spec.Id, name = spec.DisplayName,
							rarity = spec.Rarity, look = { edge = spec.Tint },
							nowTitle = "DRAGON WINS", now = (progress.wins or 0) .. " / " .. spec.Goal,
							withTitle = "BASE INCOME", with = Pets.GetDisplayIncomeText(spec),
							note = "Drag to rotate. Scroll or pinch to zoom.",
						})
					end)
				end
			end
			if not c.picture then
				if spec.Hearts then
					UIKit.Starheart(c.cell, pos(17, 25), pos(128, 98), 2)
					c.picture = true
				else
					c.picture =
						art(c.cell, assets.Pets:FindFirstChild(spec.Id), 5, 25, 152, 100, Vector3.new(-0.6, 0.24, -1), true)
				end
            end
			local paid = (progress.milestones or {})[spec.Id] or (spec.Id == "VoidDragon" and progress.dragon)
			local current = not paid and not progressShown
			if current then progressShown = true end
			c.glint.Visible, c.flash.Visible = current, current
			c.foot.BackgroundColor3 = if paid
				then rgb(35, 154, 74)
				elseif current then rgb(235, 143, 18)
				else rgb(40, 34, 64)
			c.status.Text = if paid
				then "COLLECTED"
				elseif nextWin == spec.Goal then "NEXT WIN"
				elseif nextWin > spec.Goal then "PENDING"
				else math.max(0, spec.Goal - nextWin + 1) .. " WINS LEFT"
		end
		local wins = progress.wins or 0
		tally.Text = if wins < Pets.DragonGoal
			then "Earned automatically on victory"
			else ("Next Starheart at %d wins"):format(wins + 3 - (wins - Pets.DragonGoal) % 3)
	end
	local stars = view("Hearts")
	local info = panel(stars, 10, 10, 320, 302, rgb(117, 238, 238))
	gradient(info, rgb(98, 36, 104), rgb(21, 15, 44))
	new(
		"ImageLabel",
		info,
		{ BackgroundTransparency = 1, Image = ShopFx.Rays, ImageTransparency = 0.65, Position = pos(70, 0), Size = pos(
			180,
			180
		) }
	)
	light(info, 55, 0, 210, 177, mint, 0.32)
	UIKit.Starheart(info,pos(86,1),pos(148,123),2)
	label(info, 8, 121, 304, 33, 26, white, "STARHEART")
	label(info, 9, 158, 302, 66, 17, cream, "+50% income on one pet. Keeps its size and finish. One per pet.")
	local path = button(info, 14, 237, 292, 47, violet, "VIEW BOSS PATH")
	local choiceBox = panel(stars, 341, 10, 497, 302, violet)
	gradient(choiceBox, rgb(44, 37, 76), rgb(17, 15, 34))
	local owned = label(choiceBox, 10, 3, 477, 32, 20, cream, "")
	local petName = label(choiceBox, 10, 159, 477, 36, 23, white, "")
	local rate = label(choiceBox, 10, 195, 477, 28, 18, mint, "")
	local back = button(choiceBox, 14, 67, 56, 52, violet, "‹")
	local forward = button(choiceBox, 427, 67, 56, 52, violet, "›")
	local use, applyText, applyStyle = button(choiceBox, 24, 237, 449, 47, gold, "APPLY")
	local pets, index, portrait = {}, 1, nil
	local inspect = new("TextButton",choiceBox,{
		Name="InspectSelected", Text="", BackgroundTransparency=1, Position=pos(76,35), Size=pos(345,123), ZIndex=6,
	})
	inspect.Activated:Connect(function()
		local item = pets[index]
		if not item or pending or not shop.Visible then return end
		local pet = Pets.Get(item.id)
		if not pet then return end
		require(Storage.Shared:WaitForChild("CreatureViewer")).Open({
			preview=true, petId=item.id, name=pet.DisplayName, rarity=pet.Rarity,
			visual=item.visual, nowTitle="CURRENT INCOME", now=Numbers.Money(item.rate).."/s",
			withTitle="WITH STARHEART", with=Numbers.Money(item.rate * 1.5).."/s",
			note="Drag to rotate. Scroll or pinch to zoom.",
		})
	end)
	local function draw()
		local item = pets[index]
		local quantity = progress.hearts or 0
		owned.Text = quantity .. " STARHEARTS IN BAG"
		applyStyle.setColors(if item and quantity > 0 then UIKit.C.Yellow else UIKit.C.Grey)
		if portrait and (not item or portrait.Name ~= item.uid) then
			portrait:Destroy()
			portrait = nil
		end
		if not item then
			petName.Text = "No eligible pets"
			rate.Text = "Take a pet off your plot and put it away."
			applyText.Text = "CHOOSE A PET"
			return
		end
		petName.Text = item.name .. "   •   " .. index .. " / " .. #pets
		rate.Text = Numbers.Money(item.rate) .. "/s   →   " .. Numbers.Money(item.rate * 1.5) .. "/s"
		applyText.Text = if pending then "PLEASE WAIT" elseif quantity > 0 then "USE 1 STARHEART" else "NEED A STARHEART"
		if not portrait then
			local clone
			portrait, clone =
				art(choiceBox, assets.Pets:FindFirstChild(item.id), 76, 35, 345, 123, Vector3.new(-0.53, 0.24, -1))
			if portrait then
				portrait.Name = item.uid
				Visuals.ApplyAsync(clone, item.id, item.visual)
			end
		end
	end
	local function step(direction)
		if #pets > 0 and not pending then
			index = 1 + (index - 1 + direction) % #pets
			draw()
		end
	end
	back.Activated:Connect(function()
		step(-1)
	end)
	forward.Activated:Connect(function()
		step(1)
	end)
	path.Activated:Connect(function()
		if progress and not pending then
			extra.show("Rewards")
		end
	end)
    use.Activated:Connect(function()
		if pets[index] and (progress.hearts or 0) > 0 then
			buy("UseHeart", pets[index].uid)
		end
	end)
	function extra.show(mode)
		extra.mode = mode
		content.Visible = mode ~= nil
		main.Visible = mode == nil
		for key, f in views do
			f.Visible = key == mode
		end
		bossBtn.setColors(if mode == "Rewards" then UIKit.C.Purple else UIKit.C.Grey)
		heartBtn.setColors(if mode == "Hearts" then UIKit.C.Green else UIKit.C.Grey)
		if not mode then
			return
		end
		eggsBtn.setColors(UIKit.C.Grey)
		if mode == "Rewards" then
			bossCards()
			return
		end
		pets, index = {}, 1
		local inv = me:FindFirstChild("PetInventory")
		local placed = "," .. (me:GetAttribute("PlacedPets") or "") .. ","
		if inv then
			for _, val in inv:GetChildren() do
				if
					not val:IsA("StringValue")
					or val:GetAttribute("Starheart")
					or val.Name == me:GetAttribute("CarriedPetUid")
					or placed:find("," .. val.Name .. ",", 1, true)
				then
					continue
				end
				local spec = Pets.Get(val.Value)
				local money = val:GetAttribute("Income") or 0
				if spec and money > 0 then
					table.insert(
						pets,
						{
							uid = val.Name,
							id = val.Value,
							name = spec.DisplayName .. "   •   " .. spec.Rarity,
							rate = money,
							visual = val:GetAttribute("Visual") or "Normal",
						}
					)
				end
			end
		end
		table.sort(pets, function(a, b)
			return a.rate > b.rate
		end)
		draw()
	end
	extra.repaint = function()
		if extra.mode == "Hearts" then
			draw()
		elseif extra.mode == "Rewards" then
			bossCards()
		end
	end
	bossTab.Activated:Connect(function()
		if not pending then
			extra.show("Rewards")
		end
	end)
	heartTab.Activated:Connect(function()
		if not pending then
			extra.show("Hearts")
		end
	end)
end
local function paintShop()
	local p = progress
	if not p then
		return
	end
	local wins = math.min(p.wins or 0, Pets.DragonGoal)
	milestone.Text = ("🐉  BOSS PATH   •   %d / %d"):format(wins, Pets.DragonGoal)
	balances.Text = tostring(p.crystals)
	winsText.Text = tostring(p.wins or 0)
	heartText.Text = "💖  STARHEART  ×" .. (p.hearts or 0)
	logText.Text = ("📖  LOGS  %d / 6"):format(p.notes)
	local sec = math.max(0, math.ceil((remote:GetAttribute("NextSpawn") or now()) - now()))
	footer.Text = (
		if (remote:GetAttribute("HP") or 0) > 0
			then "Dragon active"
			else ("Next dragon in %02d:%02d"):format(sec // 60, sec % 60)
	) .. (if extra.mode == "Rewards" and (remote:GetAttribute("HP") or 0)<=0 then "    •    Try Dragon Practice at the central sword" elseif extra.mode == "Rewards" then "    •    Flawless egg   ·   10 hits, 2 meteor dodges, no damage" else "    •    Dodge a meteor to charge a double strike")
	if extra.mode then
		extra.repaint()
		return
	end
	local ready = p.eggs > 0 or p.crystals >= 20
	local tool = not p.pickaxe and not ready
	extra.placeholder.Visible = if tool then not pickIcon else not icon
	extra.placeholder.Text = if tool then "⛏️" else "🥚"
	if icon then
		icon.Visible = not tool
	end
	if pickIcon then
		pickIcon.Visible = tool
	end
	barFill.BackgroundColor3 = if ready then gold else mint
	barFill.Size = UDim2.fromScale(if ready then 1 else math.clamp(p.crystals / 20, 0, 1), 1)
	offerName.Text = if tool then "Rift Pickaxe" else "Void Egg"
	odds.Text = if tool
		then "Permanent tool. Equip it in your bag and hold E to mine."
		elseif p.eggs > 0 then "Your stored eggs are used first."
		else "Mine 20 crystals. Each vein recharges in 60 seconds."
	status.Text = if tool
		then "⛏️  ONE-TIME PURCHASE"
		elseif p.eggs > 0 then p.eggs .. " STORED"
		else "💎  " .. p.crystals .. " / 20 CRYSTALS"
	primaryText.Text = if pending
		then "PLEASE WAIT"
		elseif tool then "BUY  " .. Numbers.Money(Pets.PickaxePrice)
		elseif ready then "HATCH  ×1"
		else "FIND CRYSTALS"
	mainBtn.setColors(if ready or tool then UIKit.C.Green else UIKit.C.Blue)
	for i, spec in Pets.ForestPets do
		local info = petCards[i]
		info.chance.Text = Pets.VoidOdds[i] .. "%"
		if not info.portrait then
			info.portrait =
				art(info.cell, assets.Pets:FindFirstChild(spec.Id), 4, 26, 154, 88, Vector3.new(-0.49, 0.18, -1), true)
		end
	end
end
local function setMode()
	if pending then
		return
	end
	extra.show(nil)
	eggsBtn.setColors(UIKit.C.Yellow)
	paintShop()
end
eggsTab.Activated:Connect(setMode)
local bar = new("Frame", gui, {
	Size = pos(466, 94),
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 7),
	BackgroundTransparency = 1,
	Visible = false,
})
local barScale = new("UIScale", bar, {})
-- Keep the fight readable. All warnings and hits happen in the arena.
local clockBack = new(
	"Frame",
	bar,
	{ Size = pos(408, 61), Position = pos(29, 0), BackgroundColor3 = rgb(10, 9, 35), BorderSizePixel = 0 }
)
new("UIGradient", clockBack, {
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.35, 0.27),
		NumberSequenceKeypoint.new(0.65, 0.27),
		NumberSequenceKeypoint.new(1, 1),
	}),
})
local dragonTitle = label(bar, 0, 0, 466, 23, 19, mint, "VOID DRAGON IN")
local timer = label(bar, 0, 21, 466, 39, 36, white, "")
local meter = panel(bar, 38, 64, 390, 25, rgb(24, 7, 44))
local trailHP = new("Frame", meter, { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundColor3 = gold })
new("UICorner", trailHP, { CornerRadius = UDim.new(0, 11) })
local trailing = 1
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
-- A hit may arrive before its replicated attributes. Use the latest server
-- revision in the current fight and never roll HP backwards on late packets.
function extra.hp()
	local snap = extra.snapshot
	if snap and snap.ends == remote:GetAttribute("Ends") and snap.serial > (remote:GetAttribute("BossSerial") or 0) then
		return snap.hp, snap.max
	end
	return remote:GetAttribute("HP") or 0, remote:GetAttribute("MaxHP") or 0
end
function extra.paintHP(hp, cap)
	local fraction = math.clamp(hp / math.max(1, cap), 0, 1)
	fill.Size = UDim2.fromScale(fraction, 1)
	fill.BackgroundColor3 = if fraction <= 1 / 3 then rgb(255, 156, 111) else white
	health.Text = ("%d / %d HP"):format(hp, cap)
end
remote:GetAttributeChangedSignal("HP"):Connect(function()
	if gui.Enabled then
		extra.paintHP(extra.hp())
	end
end)

local recap = panel(gui, 0, 0, 440, 92, violet)
recap.AnchorPoint = Vector2.new(0.5, 0)
recap.Position = UDim2.new(0.5, 0, 0, 8)
recap.Visible = false
gradient(recap, rgb(57, 37, 95), rgb(19, 15, 42))
local recapScale = new("UIScale", recap, {})
local resultName = label(recap, 8, 5, 424, 27, 21, gold, "")
local resultStats = label(recap, 8, 35, 424, 22, 17, white, "")
local resultReward = label(recap, 8, 60, 424, 23, 17, mint, "")
local bestPlayer = label(recap, 8, 86, 424, 22, 16, gold, "")
local recapUntil = 0
local function showResult(report)
	resultName.Text = if report.won then "VOID DRAGON DEFEATED" else "THE DRAGON ESCAPED"
	resultStats.Text = ("%d damage   •   %d hits   •   %d critical"):format(
		report.damage,
		report.hits,
		report.crits
	)
	resultReward.Text = if report.earned
		then ("+1 Dragon Win   •   %d total"):format(report.wins) .. (if report.flawless then "   •   FLAWLESS  +1 VOID EGG" else "")
        elseif not report.won then "Next hunt on the hour or half hour"
		elseif not report.inRange then "Too far away at victory. Stay near the star."
		else "Win already recorded this cycle"
	if report.heart then resultReward.Text ..= "   •   +1 STARHEART" end
	bestPlayer.Visible = report.mvp ~= nil
	recap.Size = pos(440,if report.mvp then 119 else 92)
	if report.mvp then
		bestPlayer.Text = ("★  MVP   %s   •   %d DAMAGE"):format(report.mvp,report.best)
	end
	recapUntil = now() + 6.5
end
local markedUntil = 0
local lastRoar = 0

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
local function huntSound(id, rate, volume)
	local audio = game:GetService("SoundService")
	local s = new(
		"Sound",
		audio,
		{
			SoundId = "rbxassetid://" .. id,
			SoundGroup = audio:FindFirstChild("SFX"),
			PlaybackSpeed = rate,
			Volume = volume,
		}
	)
	s:Play()
	Debris:AddItem(s, 8)
end

-- Live impacts are server-confirmed. Rehearsal effects are private.
local lastStrike, streak, lastGrowl, recoil = -10, 0, -20, 0
local function numberBurst(at, damage, critical, action)
	local t = now()
	streak = if t - lastStrike < 2.25 then streak + 1 else 1
	lastStrike = t
	recoil = if critical then 1 else 0.46
	local pin = inert("Hit", at, fx, white)
	pin.Transparency = 1
	local tag = new("BillboardGui", pin, {
		Size = pos(270, 110), AlwaysOnTop = true, Adornee = pin,
		StudsOffsetWorldSpace = Vector3.new(0, 3, 0), MaxDistance = 205,
	})
	local tint = if critical then gold else mint
	local line = label(tag, 0, 26, 270, 66, if critical then 55 else 43, white,
		(if critical then "✦ " else "") .. "−" .. damage)
	local badge = label(tag, 0, 1, 270, 27, 21, tint,
		(action or (if critical then "CRITICAL" else "HIT")) .. (if streak > 1 then "  •  " .. streak .. " IN A ROW" else ""))
	line:FindFirstChildOfClass("UIStroke").Thickness = 3
	huntSound("9120629501", if critical then 1.72 else 1.04 + math.min(streak, 8)*0.054, if critical then 0.38 else 0.2)
	if t - lastGrowl >= 8 and (critical or streak % 5 == 0) then
		lastGrowl = t
		huntSound("511715134", if critical then 0.88 else 1.28, 0.29)
	end
	if not Gui.ReducedMotionEnabled then
		local side = if streak % 2 == 0 then -1 else 1
		line.Rotation = side * 8
		line.TextColor3 = tint
		local pop = new("UIScale", tag, {Scale=0.46})
		Tween:Create(pop,TweenInfo.new(0.18,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
		Tween:Create(line,TweenInfo.new(0.24),{Rotation=0,TextColor3=white}):Play()
		Tween:Create(tag,TweenInfo.new(0.86,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
			{StudsOffsetWorldSpace=Vector3.new(side*3.4,11,0)}):Play()
		for i=1,if critical then 10 else 6 do
			local angle=i*2.4
			local shard = inert("ImpactSpark",at,fx,if i%2==0 then white else tint)
			local dest=at+Vector3.new(math.cos(angle),math.sin(angle),math.cos(i*4))*(if critical then 11 else 7)
			shard.Size=Vector3.new(0.24,0.24,2.4)
			shard.Material=Enum.Material.Neon
			shard.CFrame=CFrame.lookAt(at,dest)
			Tween:Create(shard,TweenInfo.new(0.27),{Position=dest,Transparency=1}):Play()
			Debris:AddItem(shard,0.3)
		end
		for _,text in {line,badge} do
			local fade=TweenInfo.new(0.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,false,0.56)
			Tween:Create(text,fade,{TextTransparency=1}):Play()
			Tween:Create(text:FindFirstChildOfClass("UIStroke"),fade,{Transparency=1}):Play()
		end
	end
	Debris:AddItem(pin,0.85)
end
local function fly(shooter, origin, damage, critical, blocked, trial)
	local center = remote:GetAttribute("Arena")
	if not center or not shooter or not fx then
		return
	end
	local char = shooter.Character
	local hand = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
	local from = if hand then hand.Position else origin + Vector3.new(0.8, 1, 0)
	local start = fx
	local target = if blocked and extra.intercept then extra.intercept else dragonTarget(center)
	local tint = if blocked then violet elseif critical then gold else mint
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
	spear.Parent = if trial then trial.effects else start
	Debris:AddItem(spear, 1.4)
	local seconds = math.clamp((target - from).Magnitude / 305, 0.14, 0.29)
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
		if blocked and extra.intercept then
			target = extra.intercept
		elseif king then
			target = dragonTarget(center)
		end
		local t = math.min(1, elapsed / seconds)
		local point = from:Lerp(target, t) + lift * (4 * t * (1 - t))
		spear:PivotTo(CFrame.lookAt(point, point + target - from + lift * (4 - 8 * t)))
	end
	spear:Destroy()
	if fx == start then
		spark(target, tint, if critical then 15 else 8)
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
-- The effect uses the same server deadline and strike radius as damage.
-- Hold at the animated jaw, release, then accelerate into the original mark.
local function orbPath(origin, target, u)
	local t = u * (0.68 + 0.32 * u)
	local arc = math.clamp((origin - target).Magnitude * 0.21, 4, 19)
	return origin:Lerp(target, t) + Vector3.yAxis * (4 * arc * t * (1 - t))
end
local aimPoint
local function meteor(at, deadline, radius, trial)
	local center = remote:GetAttribute("Arena")
	local start = now()
	if not center or not fx or deadline <= start then
		return
	end
	markedUntil = deadline
	local visit = fx
	local target = Vector3.new(at.X, math.max(center.Y + 0.36, at.Y - 2.7), at.Z)
	aimPoint = target
	local tint = rgb(255, 66, 85)
	local function disc(name, width, alpha, tone)
		local part = inert(name, target, if trial then trial.effects else visit, tone)
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(0.1, width, width)
		part.CFrame = CFrame.new(target) * CFrame.Angles(0, 0, math.pi / 2)
		part.Transparency = alpha
		Debris:AddItem(part, math.max(0.45, deadline - now() + 0.14))
		return part
	end
	local mark = disc("MeteorWarning", radius * 2, 0.53, tint)
	if Gui.ReducedMotionEnabled then
		return
	end
	local fillZone = disc("ImpactClock", 0.25, 0.44, rgb(255, 176, 68))
	fillZone.Position += Vector3.yAxis * 0.08
	Tween:Create(fillZone, TweenInfo.new(deadline - start, Enum.EasingStyle.Linear), { Size = mark.Size }):Play()
	local orb = inert("Starfire", dragonTarget(center), if trial then trial.effects else visit, rgb(255, 244, 171))
	orb.Shape = Enum.PartType.Ball
	local flame = inert("Corona", orb.Position, orb, rgb(242, 65, 161))
	flame.Shape = Enum.PartType.Ball
	flame.Transparency = 0.48
	local leftTip = new("Attachment", orb, { Position = Vector3.yAxis * 1.35 })
	local rightTip = new("Attachment", orb, { Position = -Vector3.yAxis * 1.35 })
	local trail = new(
		"Trail",
		orb,
		{
			Attachment0 = leftTip,
			Attachment1 = rightTip,
			Enabled = false,
			Lifetime = 0.34,
			LightEmission = 1,
			FaceCamera = true,
			Color = ColorSequence.new(gold, violet),
			Transparency = NumberSequence.new(0.08, 1),
			WidthScale = NumberSequence.new(1, 0),
		}
	)
	new("PointLight", orb, { Color = rgb(255, 97, 162), Range = 18, Brightness = 2 })
	Debris:AddItem(orb, deadline - start + 0.42)
	local tongue = king and king:FindFirstChild("Tongue2", true)
	local origin
	local release = start + (deadline - start) * 0.42
	while visit == fx and king and orb.Parent and now() < deadline and (remote:GetAttribute("LandsAt") or 0) == 0 do
		local t = now()
		if t < release then
			local charge = math.clamp((t - start) / (release - start), 0, 1)
			orb.Position = if tongue and tongue:IsA("Bone")
				then tongue.TransformedWorldCFrame.Position
				else dragonTarget(center)
			orb.Size = Vector3.one * (0.35 + 2.6 * charge)
		else
			if not origin then
				origin = orb.Position
				orb.Size = Vector3.one * 3
				trail.Enabled = true
				spark(origin, gold, 6)
				local rush = new(
					"Sound",
					orb,
					{
						SoundId = "rbxassetid://9120629501",
						Volume = 0.64,
						PlaybackSpeed = 0.7,
						RollOffMaxDistance = 135,
						SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX"),
					}
				)
				rush:Play()
			end
			orb.Position = orbPath(origin, target, math.clamp((t - release) / (deadline - release), 0, 1))
		end
		flame.Position = orb.Position
		flame.Size = orb.Size * (1.55 + 0.10 * math.sin(27 * t))
		Run.RenderStepped:Wait()
	end
	if visit ~= fx or not king or not orb.Parent or (remote:GetAttribute("LandsAt") or 0) > 0 then
		orb:Destroy()
		mark:Destroy()
		fillZone:Destroy()
		return
	end
	orb.Position = target
	trail.Enabled = false
	orb.Transparency, flame.Transparency = 1, 1
	spark(target, gold, radius * 1.3)
	burst(target, "Shards")
	local blast = disc("Impact", 2, 0.12, white)
	Debris:AddItem(blast, 0.42)
	Tween:Create(
		blast,
		TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = Vector3.new(0.2, radius * 2, radius * 2), Transparency = 1 }
	):Play()
end
local curves, tracks, glow
local function playIdle(t, lift, windup, casting)
	local flinch = recoil * math.max(0,1-(t-lastStrike)/0.28)^2
	if not tracks or Gui.ReducedMotionEnabled then
		return
	end
	local f = (t % 10) * 10
	local i = math.min(100, math.floor(f) + 1)
	for bone, poses in tracks do
		local pose = poses[i]:Lerp(poses[i + 1], f % 1)
		local name = bone.Name
		local side = if name:sub(-2) == "_L" then -1 else 1
		if name:find("WingUpper", 1, true) then
			pose *= CFrame.Angles(0, 0, side * (math.sin(t * 5.2) * 0.61 * lift + 0.23 * windup))
		elseif name:find("WingLower", 1, true) then
			pose *= CFrame.Angles(0, 0, side * math.sin(t * 5.2 - 0.85) * 0.45 * lift)
		elseif name:find("Thigh", 1, true) or name:find("UpperArm", 1, true) then
			pose *= CFrame.Angles(0.54 * lift, 0, 0)
		elseif name=="Chest" then
			pose *= CFrame.Angles(-0.12 * windup + 0.035 * math.sin(t * 2.9), 0, 0)
  elseif name=="WingHand_L" or name=="WingHand_R" then
			pose *= CFrame.Angles(0, 0.15 * math.sin(t * 5.2 - 1.42) * lift, side * (0.29 * lift + 0.23 * windup))
  elseif name=="Head" then
			pose *= CFrame.Angles(0.27 * flinch - 0.26 * casting, 0.085 * math.sin(t * 1.25) * (1 - windup), 0)
  elseif name=="Neck4" or name=="Neck5" then
			pose *= CFrame.Angles(0.14 * windup - 0.22 * casting, 0, 0)
  elseif name == "Neck2" then
			pose *= CFrame.Angles(0.32 * windup - 0.18 * lift, math.sin(t * 1.6) * 0.1, 0)
		elseif name == "Jaw" then
			pose *= CFrame.Angles(-0.44 * flinch - 0.48 * windup - .22*casting, 0, 0)
		elseif name:sub(1, 4) == "Tail" then
			pose *= CFrame.Angles(-0.06 * lift, math.sin(t * 2.7 - (tonumber(name:sub(5)) or 8) * 0.49) * 0.063, 0)
		end
		bone.Transform = pose
	end
end
local lift = 0
local ground = Vector3.new(12, 0.21, -26)
local function showDragon(center)
	if not kit then
		return
	end
	king = kit.Void_Dragon:Clone()
	decorate(king)
	king.Name = "Void Dragon"
	king:ScaleTo(2.12)
	lift = 0
	king:PivotTo(CFrame.new(center + ground))
	king.Parent = fx
	local slot = remote:GetAttribute("Ends") or 0
	if extra.trial then
		king.Name = "Dragon Echo"
		new("Highlight",king,{
			Adornee=king, FillTransparency=.65, OutlineTransparency=.16,
			FillColor=rgb(55,131,234), OutlineColor=mint, DepthMode=Enum.HighlightDepthMode.Occluded,
		})
	elseif slot ~= lastRoar then
		lastRoar = slot
		lastGrowl = now()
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
	glow = burst(center + ground + Vector3.yAxis, "Runes", true)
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
local function guideStille(point)
	if guide or not fx or not point then
		return
	end
	local target = new("Part", fx, {
		Name = "MeetStille",
		Size = Vector3.one,
		Position = point + Vector3.yAxis * 8,
		Transparency = 1,
		Anchored = true,
		CanTouch = false,
		CanQuery = false,
		CanCollide = false,
	})
	local g =
		new("BillboardGui", target, { AlwaysOnTop = true, Size = pos(54, 68), Adornee = target, MaxDistance = 950 })
	new("ImageLabel", g, {
		Image = guides.Arrow,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
	})
	if progress and (progress.eggs > 0 or progress.crystals >= 20) then
		label(g, -61, -24, 176, 26, 18, gold, "🥚  EGG READY")
	end
	if not Gui.ReducedMotionEnabled then
		Tween:Create(
			g,
			TweenInfo.new(0.68, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ StudsOffset = Vector3.yAxis }
		):Play()
	end
	guide = target
end
-- Use the same contact callbacks, weapon stances and finishing moves as Giant Egg.
-- Only the owner sends an input. Damage, chain count and range live on the server.
function extra.melee(fighter, heart, crush, deadline, trial)
	local char = fighter.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local sent = false
	local token={}
	extra.fighters[char]=token
	local function contact()
		if trial then
			if sent or extra.trial ~= trial or extra.fighters[char] ~= token or trial.done
				or me.Character ~= char or not gui.Enabled or (remote:GetAttribute("HP") or 0) > 0 then return end
			sent = true
			if (root.Position-heart).Magnitude <= 15 then
				trial.done = true
				extra.paintHP(0,1200)
				numberBurst(heart,trial.hp,true,"ECHO BREAK")
				task.spawn(extra.impact,heart,true,false)
			end
			return
		end
		if
			sent
			or fighter ~= me or extra.fighters[char]~=token
			or not gui.Enabled
			or me.Character ~= char
			or remote:GetAttribute("Ends") ~= deadline
			or (remote:GetAttribute("HP") or 0) <= 0
		then
			return
		end
		sent = true
		remote:FireServer("Clash", deadline)
	end
	-- An unsupported rig or missing contact marker should never strand a round.
	local ok, played = pcall(function()
		local module = script.Parent.ThrowModules.TrainCombat
		local combat, moves = require(module), require(module.Moves)
		local weapon = combat.Weapon(char)
		if not weapon then
			return false
		end
		local entry = moves.Stance[weapon.class]
		local reach = entry.reach * root.Size.Y / 2 + entry.lead * weapon.unit
		local function direction()
			local diff = heart - root.Position
			local flat = Vector3.new(diff.X, 0, diff.Z)
			return if flat.Magnitude > 0.1 then flat.Unit else Vector3.zAxis
		end
		local function tip(up, side)
			local fwd = direction()
			return root.Position
				+ fwd * reach
				+ Vector3.yAxis * (1 + (up or 0) * 1.25)
				+ fwd:Cross(Vector3.yAxis) * ((side or 0) * 1.1)
		end
		local state = {
			weapon = weapon,
			class = weapon.class,
			center = heart,
			out = -direction(),
			outw = -direction(),
			tip = tip,
			roam = false,
			follow = true,
			quiet = fighter ~= me,
			color = violet,
			light = mint,
			interval = if weapon.class == "heavy" then 0.57 else 0.44,
			onContact = contact,
		}
		extra.combat = combat
		if crush and not Gui.ReducedMotionEnabled then
            -- A visual orbit driven through TrainCombat. Never move the server root.
            local out = -direction()
            local radius = math.clamp(Vector3.new(root.Position.X-heart.X,0,root.Position.Z-heart.Z).Magnitude-reach, .6, 2.4)
            state.follow=false
            state.side=function(degrees)
                local angle=math.rad(degrees)
                local away=CFrame.Angles(0,angle,0):VectorToWorldSpace(out)
                return {ang=angle,tip=function(up,side)
                    return heart+away*radius+Vector3.yAxis*((up or 0)*1.25)+Vector3.yAxis:Cross(away)*((side or 0)*1.1)
                end}
            end
            state.tip=state.side(0).tip
            local plan=moves.EggRush(state,6)
            state.plan=function() return plan end
            state.colorOf=function(i,n)
                local tint=violet:Lerp(gold,(i-1)/(n-1))
                return tint,tint:Lerp(white,.5)
            end
            state.onHit=function(point,_,hit)
                if extra.fighters[char]~=token then return end
                if hit.final then contact()
                elseif fx then
                    spark(point,if hit.index%2==1 then violet else mint,3)
                    huntSound("9120629501",1.24+hit.index*.08,.13)
                end
            end
            state.onDone=function(reason)
                if reason=="done" then contact() else sent=true end
            end
            return combat.Surge(char,state)
        end
        return combat.Attack(char, state)
	end)
	if not ok or not played then
		contact()
	elseif fighter == me then
		task.delay(if crush and not Gui.ReducedMotionEnabled then 2.55 else 0.38, contact)
	end
end

extra.fighters = {}
function extra.clearCore()
	if extra.core then
		extra.core:Destroy()
		extra.core, extra.hint, extra.facets = nil, nil, nil
	end
	for char in extra.fighters do
		if extra.combat then pcall(extra.combat.Kill, char) end
	end
	table.clear(extra.fighters)
	extra.combo, extra.landing, extra.snapshot = 0, nil, nil
end

-- Layered rim, white centre and falling sparks inspired by Tree's TitanFight.
function extra.impact(at, crush, link)
	if not fx then
		return
	end
	local tint = if crush then gold elseif link then mint else violet
	spark(at, tint, if crush then 12 else 5)
	huntSound("9120629501", if crush then 0.78 else 1.48, if crush then 0.46 else 0.19)
	if Gui.ReducedMotionEnabled then
		return
	end
	local pin = inert("TitanFlash", at, fx, tint)
	pin.Transparency = 1
	local facing = workspace.CurrentCamera
	if facing then
		pin.CFrame = CFrame.lookAt(at, facing.CFrame.Position)
	end
	local angle = NumberRange.new(math.random(0, 89))
	for i, colour in { tint, white } do
		local size = if i == 1 then 8 else 4
		local star = new("ParticleEmitter", pin, {
			Name = if i == 1 then "Rim" else "Core",
			Texture = ShopFx.Sparkle,
			Enabled = false,
			Speed = NumberRange.new(0),
			Lifetime = NumberRange.new(0.21),
			LightEmission = 1,
			Size = NumberSequence.new(if crush then size * 1.6 else size, 0),
			Rotation = angle,
			Color = ColorSequence.new(colour),
			ZOffset = i,
		})
		star:Emit(1)
	end
	local chips = new("ParticleEmitter", pin, {
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
		Enabled = false,
		Speed = NumberRange.new(14, 32),
		Lifetime = NumberRange.new(0.2, 0.48),
		Drag = 3,
		EmissionDirection = Enum.NormalId.Front,
		SpreadAngle = Vector2.new(75, 75),
		Acceleration = Vector3.new(0, -62, 0),
		LightEmission = 1,
		Size = NumberSequence.new(1.4, 0),
		Color = ColorSequence.new(white, tint),
	})
	chips:Emit(if crush then 22 else 9)
	Debris:AddItem(pin, 0.65)
end

function extra.expose(heart, t, near)
	if not fx then
		return
	end
	if not extra.core then
		local core = inert("StarfallHeart", heart, fx, gold)
		extra.core = core
		core.Transparency = 1
		-- An upright cut-gem heart, two luminous lobes and a gold edge.
		extra.facets = {}
		for i, offset in { Vector3.zero, Vector3.new(-0.8, 0.78, 0), Vector3.new(0.8, 0.78, 0) } do
			local width = if i == 1 then 2.45 else 1.62
			local piece = inert("Facet", heart, core, gold)
			local jewel = inert("Ruby", heart, core, rgb(255, 73, 125))
			piece.Size = Vector3.new(width, width, 1.35)
			jewel.Size = Vector3.new(width - 0.29, width - 0.29, 1.51)
			table.insert(extra.facets, { piece, jewel, CFrame.new(offset) * CFrame.Angles(0, 0, math.pi / 4) })
		end
		new("PointLight", core, { Color = gold, Range = 15, Brightness = 2 })
		local tag = new("BillboardGui", core, {
			Name = "Break",
			AlwaysOnTop = true,
			Adornee = core,
			Size = pos(200, 40),
			MaxDistance = 135,
			StudsOffsetWorldSpace = Vector3.new(0, 4.7, 0),
		})
		extra.hint = label(tag, 0, 0, 200, 40, 19, gold, "")
		burst(heart, "Shards")
		huntSound("511715134", 0.67, 0.43)
	end
	local beat = if Gui.ReducedMotionEnabled then 0 else math.sin(t * 5.2)
	local pose = CFrame.new(heart + Vector3.yAxis * (0.15 * beat)) * CFrame.Angles(0, 0.35 * beat, 0)
	local charged = extra.combo % 5 == 4
	for _, pair in extra.facets do
		pair[1].CFrame = pose * pair[3]
		pair[2].CFrame = pair[1].CFrame
		pair[2].Color = if charged then white else rgb(255, 63, 128)
	end
	extra.hint.Text = if not near
		then "GET CLOSER"
		elseif extra.combo==0 then "TAP FOR RUSH"
        elseif extra.combo % 5 == 4 or extra.hp()<=240 then "✦ FINISHER ✦"
		else "TAP TO STRIKE"
end

local function strike()
	if
		not gui.Enabled
		or shade.Visible
		or (me:FindFirstChild("PlayerGui") and (me.PlayerGui:FindFirstChild("ShopHatch") or me.PlayerGui:FindFirstChild("CreatureViewer")))
		or Gui.MenuIsOpen
		or Input:GetFocusedTextBox()
		or me:GetAttribute("RealmReturning")
	then
		return
	end
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	local center = remote:GetAttribute("Arena")
	if not root or not center or (root.Position - center).Magnitude > 95 or (not extra.trial and (remote:GetAttribute("HP") or 0) <= 0) then
		return
	end
	if now() < nextThrow or now() < stunned then
		return
	end
	if (me:GetAttribute("CarriedPetUid") or "") ~= ""
		or me:GetAttribute("SpearHandlingState") == "Back"
		or me.Character:FindFirstChild("Rift Pickaxe")
		or not me.Character:FindFirstChild("EquippedSpear")
	then
		tell("EQUIP YOUR SPEAR", "Select your spear in slot 1.")
		return
	end
	if extra.trial then
		if (remote:GetAttribute("HP") or 0) <= 0 then extra.echoHit(extra.trial,root,now()) end
		return
	end
	local lands = remote:GetAttribute("LandsAt") or 0
	if lands > 0 then
		local heart = remote:GetAttribute("Heart")
		if now()<lands or not heart or (root.Position-heart).Magnitude>14.5 then return end
		local count=extra.combo or 0
        -- Start with the full Giant Egg combo even in short multiplayer finales.
        local crush = count==0 or count%5==4 or extra.hp()<=240
        if extra.combat and extra.combat.Surging(me.Character) then return end
        nextThrow = now() + (if crush and not Gui.ReducedMotionEnabled then 1.8 else .5)
		extra.melee(me,heart,crush,remote:GetAttribute("Ends"))
		return
	end
	nextThrow = now() + .9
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
-- Fall from the last rendered position, never teleport back to the spawn pivot.
local function collapse(from, groundY, t)
	local drop = math.clamp((t - 0.12) / 0.97, 0, 1)
	local sink = math.clamp((t - 1.09) / 0.98, 0, 1)
	local height = (groundY - from.Position.Y) * drop ^ 2 + math.sin(drop * math.pi) * 2.1 - sink ^ 2 * 16
	return (from + Vector3.yAxis * height) * CFrame.Angles(-drop * 0.48, 0, drop * 0.87 + sink * 0.24), sink
end

local function fall(model, bones, center)
	local visit = fx
	local from = model:GetPivot()
	local parts, folds = {}, {}
	for _, obj in model:GetDescendants() do
		if obj:IsA("BasePart") then
			table.insert(parts, obj)
		elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
			obj.Enabled = false
		end
	end
	for bone in bones or {} do
		if bone.Name:find("WingUpper", 1, true) or bone.Name:find("WingLower", 1, true) then
			folds[bone] = { bone.Transform, if bone.Name:sub(-2) == "_L" then -1 else 1 }
		end
	end
	local start, landed = now(), false
	huntSound("511715134", 0.58, 0.46)
	while visit == fx and model.Parent do
		local t = now() - start
		local pose, sink = collapse(from, center.Y, t)
		if t >= 1.09 and not landed then
			landed = true
			huntSound("9120629501", 0.52, 0.65)
			local at = pose.Position + Vector3.yAxis * 2
			burst(at, "Shards")
			spark(at, gold, 36)
			burst(at, "Runes")
		end
		if t >= 2.07 then
			break
		end
		if not Gui.ReducedMotionEnabled then
			model:PivotTo(pose)
			for bone, base in folds do
				bone.Transform = base[1] * CFrame.Angles(0, 0, base[2] * math.min(t * 1.35, 1))
			end
		end
		for _, p in parts do
			p.LocalTransparencyModifier = if Gui.ReducedMotionEnabled then math.min(t * 3, 1) else sink
		end
		Run.RenderStepped:Wait()
	end
	model:Destroy()
end

-- Nightwing banks across the arena. Animate the two wing chains in
-- opposite directions from the imported rest pose, without an asset track.
function extra.wing(center, t, hp)
	local guard = remote:GetAttribute("GuardHP") or 0
	if hp <= 0 or guard <= 0 then
		if extra.ward then
			extra.ward:Destroy()
			extra.ward, extra.helper, extra.joints = nil, nil, nil
			spark(extra.intercept, violet, 16)
			if (remote:GetAttribute("ExposedUntil") or 0) > t then
				tell("SHIELD SHATTERED", "Double spear damage for 4 seconds!")
				feedback.Play("LevelUp")
			end
		end
		return
	end
	if not fx then return end
	local phase = if Gui.ReducedMotionEnabled then 0 else t * 1.08
	local at = center + Vector3.new(20 * math.sin(phase), 23 + 2.2 * math.sin(phase * 2), 14 * math.cos(phase))
	extra.intercept = at
	if not extra.ward then
		local anchor = inert("NightwingWard", at, fx, violet)
		anchor.Shape, anchor.Size, anchor.Transparency = Enum.PartType.Ball, Vector3.one * 10, 0.82
		extra.ward = anchor
		local info = new("BillboardGui", anchor, {
			Adornee = anchor, AlwaysOnTop = true, Size = pos(208, 30), StudsOffset = Vector3.yAxis * 6, MaxDistance = 150,
		})
		extra.shieldLabel = label(info, 0, 0, 208, 30, 18, cream, "")
		spark(at, mint, 16)
		tell("NIGHTWING", "Break the shield with your spear before it heals the dragon!")
	end
	extra.shieldLabel.Text = "🛡️  NIGHTWING   " .. guard
	extra.ward.Position = at
	if not extra.helper then
		local sky = Storage:FindFirstChild("SkyRelics")
		local source = sky and sky:FindFirstChild("Nightwing")
		if not source or not source.PrimaryPart then return end
		local model = source:Clone()
		decorate(model)
		model:ScaleTo(model:GetScale() * 0.61)
		model:PivotTo(CFrame.new(at))
		extra.joints = {}
		for _, id in { 30, 31, 33, 34, 16, 17 } do
			extra.joints[id] = model:FindFirstChild("joint" .. id, true)
		end
		extra.helper = model
		model.Parent = extra.ward
	end
	local forward = Vector3.new(20 * math.cos(phase), 4.4 * math.cos(phase * 2), -14 * math.sin(phase))
	extra.helper:PivotTo(CFrame.lookAt(at, at + forward) * CFrame.Angles(0, 0, -0.22))
	local beat = phase * 7
	for id, bone in extra.joints do
		if id < 30 then
			bone.Transform = CFrame.Angles(0, 0.16 * math.sin(phase * 3 - id), 0)
		else
			local tip = id == 31 or id == 34
			local sign = if id < 33 then 1 else -1
			bone.Transform = CFrame.Angles(0, 0, sign * (if tip then 0.33 * math.sin(beat - 0.8) else 0.55 * math.sin(beat)))
		end
	end
end

-- Echo uses the same rig, meteor, spear and six-step rush as a hunt. It is
-- private rehearsal. No practice state is sent to the reward or hit remotes.
do
	local begin, _, startBtn = button(bar, 121, 67, 224, 40, violet, "DRAGON PRACTICE")
	local stop, _, stopBtn = button(bar, 339, 11, 86, 38, violet, "EXIT")
	startBtn.holder.Visible, stopBtn.holder.Visible = false, false
	local lesson = label(bar, 31, 26, 306, 30, 21, white, "")
	lesson.Visible, lesson.TextScaled = false, true
	lesson.TextWrapped = false
	local function available(root, center, t)
		local deadline = remote:GetAttribute("NextSpawn") or 0
		return gui.Enabled
			and fx
			and kit
			and not shade.Visible
			and not recap.Visible
			and remote:GetAttribute("Heart")
			and center
			and root
			and (root.Position - center).Magnitude <= 90
			and not me:GetAttribute("RealmReturning")
			and (remote:GetAttribute("HP") or 0) <= 0
			and (remote:GetAttribute("DragonUntil") or 0) <= t
			and deadline > t + 15
	end
	local function paint(training, show)
		local active = training ~= nil
		startBtn.holder.Visible = not active and show == true
		stopBtn.holder.Visible, lesson.Visible = active, active
		timer.Visible = not active
		dragonTitle.Size = if active then pos(306, 23) else pos(466, 23)
		dragonTitle.Position = if active then pos(31, 0) else pos(0, 0)
		if active then
			dragonTitle.Text = ("DRAGON ECHO    •    %d / 3"):format(training.step)
			lesson.Text = training.hint
			lesson.TextColor3 = if training.mark then gold else white
		end
	end
	function extra.leaveEcho(completed)
		local trial = extra.trial
		if not trial then
			return
		end
		extra.trial = nil
		paint(nil, false)
		extra.clearCore()
		if king then
			if completed then
				task.spawn(fall, king, tracks, trial.center)
			else
				king:Destroy()
			end
		end
		if glow then
			glow:Destroy()
		end
		if ring then
			ring:Destroy()
		end
		if trial.effects then
			trial.effects:Destroy()
		end
		king, tracks, glow, ring, aimPoint = nil, nil, nil, nil, nil
		nextThrow, markedUntil, pulseAt, lift, lastStrike, streak, trailing = 0, 0, 0, 0, -10, 0, 1
		if completed then
			resultName.Text = "ECHO COMPLETE"
			resultStats.Text = "Spear  ✓     •     Dodge  ✓     •     Heart  ✓"
			resultReward.Text = "Practice only   •   Win the live hunt for rewards"
			recap.Size = pos(440, 92)
			bestPlayer.Visible = false
			recapUntil = now() + 4
			feedback.Play("LevelUp")
		end
	end
	begin.Activated:Connect(function()
		local center = remote:GetAttribute("Arena")
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if extra.trial or king or not available(root, center, now()) then
			return
		end
		nextThrow, stunned, streak, lastStrike = 0, 0, 0, -10
		extra.trial = {
			center = center,
			character = me.Character,
			hp = 1200,
			step = 1,
			hint = "Throw your spear   •   0 / 3",
			effects = new("Folder", fx, { Name = "PracticeEffects" }),
		}
		paint(extra.trial, false)
		tell("DRAGON ECHO", "Solo practice. No damage, drops or Dragon Wins.")
	end)
	stop.Activated:Connect(function()
		extra.leaveEcho(false)
	end)
	function extra.tickEcho(root, center, t)
		local trial = extra.trial
		if trial then
			local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
			if
				not root
				or not center
				or not remote:GetAttribute("Heart")
				or not hum
				or hum.Health <= 0
				or me.Character ~= trial.character
				or (root.Position - center).Magnitude > 95
				or me:GetAttribute("RealmReturning")
				or (remote:GetAttribute("NextSpawn") or 0) <= t + 2.5
				or (remote:GetAttribute("HP") or 0) > 0
				or (remote:GetAttribute("DragonUntil") or 0) > t
			then
				extra.leaveEcho(false)
				return
			end
			if trial.done then
				extra.leaveEcho(true)
				return
			end
			if trial.step == 2 then
				if trial.mark and t >= trial.pulse then
					local delta = root.Position - trial.mark
					trial.mark = nil
					if delta.X ^ 2 + delta.Z ^ 2 > 17 ^ 2 then
						trial.counter = t + 2.5
						trial.hint = "Counter!   Throw now"
						feedback.Play("Upgrade")
						spark(root.Position, mint, 7)
					else
						trial.hint = "Run beyond the red circle"
						trial.retry = t + 1.6
					end
				elseif trial.counter and t >= trial.counter then
					trial.counter = nil
					trial.hint = "Dodge, then throw right away"
					trial.retry = t + 1.4
				elseif trial.retry and t >= trial.retry and king then
					trial.retry = nil
					trial.mark, trial.pulse = root.Position, t + 2
					trial.hint = "Move out of the circle!"
					task.spawn(meteor, trial.mark, trial.pulse, 17, trial)
				end
			elseif trial.step == 3 then
				local dist = (root.Position - remote:GetAttribute("Heart")).Magnitude
				trial.hint = if t < trial.lands
					then "Watch it land"
					elseif dist > 14.5 then "Approach the gold heart"
					else "Tap to break the heart"
			end
		end
		paint(trial, not king and available(root, center, t))
	end
	function extra.echoHit(trial, root, t)
		if not king or trial.done then
			return
		end
		if trial.step == 3 then
			local heart = remote:GetAttribute("Heart")
			if t < trial.lands or (root.Position - heart).Magnitude > 14.5 then
				return
			end
			if extra.combat and extra.combat.Surging(me.Character) then
				return
			end
			nextThrow = t + 2.55
			extra.melee(me, heart, true, nil, trial)
			return
		end
		local counter = trial.step == 2
		if counter and (not trial.counter or trial.counter <= t) then
			return
		end
		local dmg = if counter then 400 else 200
		nextThrow = t + 0.9
		trial.hp -= dmg
		extra.paintHP(trial.hp, 1200)
		if counter then
			trial.step, trial.lands = 3, t + 1.65
			trial.hint = "Watch it land"
		elseif trial.hp == 600 then
			trial.step, trial.retry = 2, t + 1.8
			trial.hint = "Get ready to dodge"
		else
			trial.hint = ("Throw your spear   •   %d / 3"):format((1200 - trial.hp) / 200)
		end
		task.spawn(fly, me, root.Position, dmg, counter, false, trial)
		numberBurst(dragonTarget(trial.center), dmg, counter, if counter then "COUNTER" else "ECHO")
	end
end

local function update()
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	local center = remote:GetAttribute("Arena")
	extra.tickEcho(root,center,now())
	if not root or not center then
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
	if shop.Visible then
		lightShop(t)
	end
    if shop.Visible or (page and journal.Visible) then
		if not mira or (root.Position - mira).Magnitude > 14 or t - openedAt >= 89 then
			dismiss()
		elseif shop.Visible and (lastShopPaint ~= math.floor(t) or pending) then
			lastShopPaint = math.floor(t)
			paintShop()
		end
	end
	if progress and (not progress.pickaxe or progress.crystals >= 20 or progress.eggs > 0) and not shade.Visible then
		guideStille(mira)
	elseif guide then
		guide:Destroy()
		guide = nil
	end
	-- Keep the live rig until the replicated end state explains whether it
	-- should fall or escape. The fatal impact already painted zero HP.
	if extra.snapshot and extra.snapshot.hp==0 and extra.snapshot.ends==remote:GetAttribute("Ends")
		and (remote:GetAttribute("HP") or 0)>0 then return end
	local hp,cap = extra.hp()
	local trial = extra.trial
	if trial then hp, cap = trial.hp, 1200 end
	local lands = if trial then trial.lands or 0 else remote:GetAttribute("LandsAt") or 0
	local heart = remote:GetAttribute("Heart")
	local finale = lands>0 and hp>0 and heart~=nil
	if not trial then extra.wing(center, t, hp) end
	recap.Visible = t < recapUntil and not shade.Visible and hp <= 0
	local deadline = remote:GetAttribute(if hp > 0 then "Ends" else "NextSpawn") or 0
	bar.Visible = not shade.Visible and not recap.Visible and (trial ~= nil or deadline > 0)
	meter.Visible = hp > 0
	local remaining = math.max(0, math.ceil(deadline - t))
	timer.Text = ("%02d:%02d"):format(remaining // 60, remaining % 60)
	timer.TextColor3 = if remaining <= 15 then gold else white
	if not trial then
		dragonTitle.Text = if finale then (if t < lands then "DRAGON LANDING" else "BREAK THE HEART")
			elseif hp > 0 then "VOID DRAGON" else "VOID DRAGON IN"
	end
	if finale and t >= lands then
		extra.expose(heart,t,(root.Position-heart).Magnitude<=14.5)
	elseif not finale and (extra.core or extra.landing) then
		extra.clearCore()
	end
    if hp <= 0 then
		trailing = 1
        if king then
			local defeated = remote:GetAttribute("Defeated")
			if defeated then
				task.spawn(fall, king, tracks, center)
			else
				king:Destroy()
			end
			aimPoint = nil
			markedUntil = 0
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
	local pulse = if trial then (if trial.mark then trial.pulse - t else 99) else (remote:GetAttribute("Pulse") or 0) - t
	local slam = if trial then trial.mark ~= nil else remote:GetAttribute("Attack") == "Meteor"
	local warning = not finale and pulse <= (if slam then 2 else 1.6)
	if not king then
		showDragon(center)
	end
	if king then
		local phase = t * 0.78
		local ease = if Gui.ReducedMotionEnabled then 0.18 else 1
		local sky = not finale and (hp * 3 <= cap or (trial and trial.step == 2))
		-- The authored root sits at the soles. Keep it on the clear side of
		-- the central sword until take-off, then tuck the limbs and beat wings.
		if warning and slam and t - lastGrowl > 11 and (root.Position-center).Magnitude < 160 then
			lastGrowl = t
			huntSound("511715134", if sky then 1.21 else 0.79, 0.32)
		end
		if sky and lift == 0 then
			lastGrowl = t
			huntSound("511715134", 1.14, 0.41)
			burst(center + ground, "Shards")
		end
		if finale then
			if extra.landing~=lands then
				extra.landing,extra.liftStart,extra.combo=lands,lift,0
				aimPoint,markedUntil=nil,0
			end
			lift=extra.liftStart*math.clamp((lands-t)/1.65,0,1)
		else
			lift = math.min(1, lift + (if sky then 0.022 else 0))
		end
		local a = lift * lift * (3 - 2 * lift)
		local windup = if warning then math.sin(math.clamp(1 - pulse / 2, 0, 1) * math.pi) else 0
		local high = Vector3.new(
			12 + math.sin(phase) * 17 * ease,
			32 + ease * (math.sin(t * 5.2 - 0.8) * 1.5 - 9 * windup),
			-24 + math.cos(phase) * 8 * ease
		)
		local at = center + ground:Lerp(high, a)
		local look = if finale then heart elseif aimPoint and markedUntil > t then aimPoint else root.Position
		local target = Vector3.new(look.X, at.Y, look.Z)
		if (target - at).Magnitude > 1 then
			local goal = CFrame.lookAt(at, target)
				* CFrame.Angles(-a * (0.17 + 0.28 * windup) * ease, 0, a * math.cos(phase) * 0.16 * ease)
			if finale then
				local bow=math.clamp(1-(lands-t)/.55,0,1)
				goal*=CFrame.Angles(-.27*bow,0,0)
			end
			king:PivotTo(king:GetPivot():Lerp(goal,if finale then .38 else .2))
		end
		local casting = if slam and warning then math.max(0, 1 - math.abs(pulse - 1.08) * 3.3) else 0
		playIdle(t, a, if finale then .55 else windup, casting)
		if glow then
			glow.Position = at + Vector3.yAxis
		end
		local radius = if trial then 62 else remote:GetAttribute("Radius") or 46
		if ring:GetAttribute("Radius") ~= radius then
			ring:SetAttribute("Radius", radius)
			for i, beam in ring:GetChildren() do
				beam.Size = Vector3.new(radius * 0.199, 0.22, 0.48)
				beam.CFrame = CFrame.new(center) * CFrame.Angles(0, i * math.pi / 16, 0) * CFrame.new(0, 0.64, radius)
			end
		end
		local pulseWarning = warning and not slam
		if pulseWarning or ring:GetAttribute("Warning") then
			local rise = if pulseWarning and not Gui.ReducedMotionEnabled
				then math.clamp((1.6 - pulse) * 1.5, 0, 2.4)
				else 0
			for _, beam in ring:GetChildren() do
				beam.Size = Vector3.new(beam.Size.X, 0.22 + rise, 0.48)
				beam.Transparency = if pulseWarning then 0.32 else 0.62
			end
		end
		if ring:GetAttribute("Warning") ~= pulseWarning then
			ring:SetAttribute("Warning", pulseWarning)
			if pulseWarning then
				huntSound("9120629501", 1.32, 0.39)
			end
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
	extra.paintHP(hp,cap)
	local fraction=math.min(1,hp/math.max(1,cap))
	trailing=math.max(fraction,trailing-.024)
	trailHP.Size=UDim2.fromScale(trailing,1)
	trailHP.BackgroundTransparency=.45
end
local swing
local function stopSwing()
	if not swing then
		return
	end
	local current = swing
	swing = nil
	current.motion:Cancel()
	if current.tool.Parent then
		current.tool.Grip = current.basis
	end
end
promptService.PromptButtonHoldBegan:Connect(function(prompt)
	local key = seenPrompts[prompt]
	if not key or not progress or progress.crystals >= 20 or not gui.Enabled or Gui.ReducedMotionEnabled then
		return
	end
	if ((progress.readyAt or {})[key] or 0) > now() then
		return
	end
	local tool = me.Character and me.Character:FindFirstChild("Rift Pickaxe")
	if not tool or not tool:IsA("Tool") then
		return
	end
	stopSwing()
	local basis = tool.Grip
	local motion = Tween:Create(
		tool,
		TweenInfo.new(0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 2, true),
		{ Grip = basis * CFrame.Angles(-1.27, 0, 0.24) }
	)
	swing = { tool = tool, basis = basis, motion = motion, prompt = prompt }
	motion:Play()
end)
promptService.PromptButtonHoldEnded:Connect(function(prompt)
	if swing and swing.prompt == prompt then
		stopSwing()
	end
end)
local function mine(at)
	stopSwing()
	burst(at, "Shards")
	spark(at, mint, 4.2)
end
-- Prompts are local to the visitor. Do not mark the map or disclose unseen locations.
paintVein = function(prompt, key)
	if not progress then
		return
	end
	local seconds = math.ceil(((progress.readyAt or {})[key] or 0) - now())
	prompt.ActionText = if progress.crystals >= 20
		then "Pouch full"
		elseif not progress.pickaxe then "Pickaxe needed"
		elseif seconds > 0 then "Recharge • " .. seconds .. "s"
		elseif not me.Character or not me.Character:FindFirstChild("Rift Pickaxe") then "Equip pickaxe"
		else "Mine crystal"
end
promptService.PromptHidden:Connect(function(prompt)
	if swing and swing.prompt==prompt then stopSwing() end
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
-- A separate HUD must remain live even for players who cannot enter yet.
-- DragonUntil also reaches players joining halfway through a hunt.
do
	local gate = require(Storage.Shared:WaitForChild("RealmGate"))
	local alert = new("ScreenGui", gui.Parent, {
		Name = "DragonArrival",
		Enabled = false,
		ResetOnSpawn = false,
		DisplayOrder = 3,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local event = panel(alert, 0, 0, 265, 80, violet)
	event.AnchorPoint = Vector2.one
	gradient(event, rgb(53, 34, 88), rgb(16, 14, 32))
	local scale = new("UIScale", event, {})
	rays(event, 3, 2, 76, 76, violet)
	local portrait
	left(label(event, 80, 5, 157, 24, 18, gold, "VOID DRAGON"))
	local clock = left(label(event, 80, 29, 181, 24, 19, white, ""))
	local locks = left(label(event, 80, 53, 181, 21, 14, mint, ""))
	local closeAlert = panel(event, 231, 5, 26, 24, rgb(111, 88, 154), true)
	label(closeAlert, 1, 0, 24, 23, 20, white, "×")
	local hidden = 0
	closeAlert.Activated:Connect(function()
		hidden = remote:GetAttribute("DragonUntil") or 0
		alert.Enabled = false
	end)
	function extra.refreshAlert()
		local deadline = remote:GetAttribute("DragonUntil") or 0
		local secs = math.ceil(deadline - now())
		alert.Enabled = secs > 0 and deadline ~= hidden and me:GetAttribute("RealmPreview") ~= true
		if not alert.Enabled then
			return
		end
		local size = gui.AbsoluteSize
		local factor = math.clamp(math.min(size.X / 1000, size.Y / 620), 0.61, 1.08)
		scale.Scale = factor
		event.Position = UDim2.new(
			1,
			-12,
			1,
			-math.ceil(109 * factor) - (if me:GetAttribute("IsTraining") then size.Y * 0.095 else 0)
		)
		clock.Text = ("REALM II   %02d:%02d"):format(secs // 60, secs % 60)
		locks.Text = if gate.CanEnter()
			then "Portal open  •  Join at spawn"
			else ("%d / %d worlds unlocked"):format(gate.Count(), gate.Total)
		if not portrait then
			portrait = art(event, assets.Pets:FindFirstChild("VoidDragon"), 1, 1, 78, 78, Vector3.new(-0.38, 0.22, -1))
		end
	end
	extra.alert = alert
	task.spawn(function()
		while remote.Parent do
			extra.refreshAlert()
			task.wait(0.5)
		end
	end)
end

local lastRise = 0
remote.OnClientEvent:Connect(function(kind, a, b, c, d, e, snapshot)
	if kind == "DragonRise" then
		if a > lastRise and a > now() then
			extra.leaveEcho(false)
			lastRise = a
			if gui.Enabled then feedback.Play("LevelUp") else extra.refreshAlert() end
		end
		return
	end
	if not gui.Enabled then
		return
	end
	if kind == "Progress" then
		local first = not progress
		if progress and a.milestones and a.milestones.Afterglow and not (progress.milestones or {}).Afterglow then
			tell("AFTERGLOW  •  +1 VOID EGG", "The last page has changed. Read Stille's journal.")
		end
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
					tell("THE LAST STAR", "Follow the golden arrow. Stille has a pickaxe for you.")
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
				day = "51  •  STILLE",
				text = "The last page was sewn into my coat. The expedition took the star apart to power their machines. The dragon has been bringing it home, one spark at a time. When your egg opens, listen. Every little heartbeat is a piece of the star finding its way back.",
			})
		end
		if progress.milestones and progress.milestones.Afterglow then
			table.insert(book, {
				day = "52  •  AFTERGLOW",
				text = "I heard a second heartbeat when the dragon fell. Six pages shone like glass, then folded into a shell. I tucked the egg into your pack. Take care of it.    — Stille",
			})
		end
		if #book >= 7 then
			table.insert(book, {
				day = "53  •  NIGHTWING",
				text = "I saw a shadow catch a spear. Nine seconds later the dragon’s wounds had closed. Shatter Nightwing’s shield to turn the tide. Land ten hits on the dragon, dodge two meteors and win without being hit for a bonus Void Egg.    — Stille",
			})
		end
		if progress.milestones and progress.milestones.Heartbreaker then
			table.insert(book,{
				day="54  •  HEARTBREAKER",
				text="The gold light that fell from its chest is warm. It beats faster when two spears strike in turn. Keep the fragment. It will give one of your companions a second heart.    — Stille",
			})
		end
		open(shop)
		setMode()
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
			if b >= 20 then "Return to Stille to forge an egg." else "Mine another vein or let this one recharge."
		)
	elseif kind=="SecondWind" then
		tell(if a>0 then "SECOND WIND   +"..a.." HP" else "DRAGON LANDING","Get close to the gold heart. Tap to strike with your spear!")
	elseif kind == "Spear" or kind == "Clash" then
		if snapshot and snapshot.ends==remote:GetAttribute("Ends") then
			if not extra.snapshot or snapshot.ends~=extra.snapshot.ends or snapshot.serial>extra.snapshot.serial then
				extra.snapshot=snapshot
				extra.paintHP(extra.hp())
			end
		end
		local center=remote:GetAttribute("Arena")
		if not fx or not center then return end
		if kind=="Clash" then
			local at=remote:GetAttribute("Heart")
			if not at then return end
			if a==me then
				extra.combo=snapshot.combo
				local tag = if d then "STAR CRUSH" elseif snapshot.link then "LINK +60" else "STRIKE"
				numberBurst(at,c,d,tag)
			elseif snapshot.hp>0 then
				task.spawn(extra.melee,a,at,d,snapshot.ends)
			end
			task.spawn(extra.impact,at,d,snapshot.link)
		else
			if a==me then
				local at=if e and extra.intercept then extra.intercept else dragonTarget(center)
				numberBurst(at,c,d,if e then "SHIELD" else nil)
			end
			task.spawn(fly,a,b,c,d,e)
		end
	elseif kind == "DragonPet" then
		feedback.Play("LevelUp")
		tell(if b==1 then "FIRST VICTORY" else tostring(b) .. " VICTORIES", a .. " added to Inventory!")
	elseif kind == "Result" then
		showResult(a)
	elseif kind == "Mark" then
		task.spawn(meteor,a,b,c)
	elseif kind == "Counter" then
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if root and a > now() then
			feedback.Play("Purchase")
			spark(root.Position, mint, 8)
			burst(root.Position, "Runes")
		end
    elseif kind=="Stun" then
		stunned = a
    elseif kind == "Hatched" then
		if progress and d then
			revealPet(a, b, c, d)
		else
			dismiss()
			tell("VOID EGG", a .. " added to Pets")
		end
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if root then
			if d and d.star then
				feedback.Play("LevelUp")
				burst(root.Position + Vector3.yAxis * 2, "Shards")
				for i = 1, 3 do
					local point = root.Position
					task.delay(i * 0.15, function()
						spark(point + Vector3.yAxis * i, if i == 2 then gold else mint, 6 + i * 3)
					end)
				end
			end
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
	-- Shop art must not wait on the dragon's animation data.
	if not extra.loadingIcons then
		extra.loadingIcons = true
		for _, name in { "VoidEgg", "Pickaxe" } do
			task.spawn(function()
				local source = folder:WaitForChild(name, 20)
				if not source then return end
				local view = art(row, source, 5, 0, 159, 119, Vector3.new(0.24, 0.18, -1))
				if not view then return end
				if name == "VoidEgg" then
					icon = view
					-- This winged shell is rendered directly from the supplied model.
				else
					pickIcon = view
				end
				if shop.Visible then paintShop() end
			end)
		end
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
					poses[j] = cf.Rotation + cf.Position * 2.12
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
end
local function mirrorMerchant(visit)
	local original = workspace:WaitForChild("Stille", 20)
	if not original or not original:FindFirstChild("Tunic") or visit ~= fx then
		return
	end
	local ok, avatar = pcall(function()
		return Players:CreateHumanoidModelFromUserIdAsync(me.UserId)
	end)
	if not ok or not avatar then
		return
	end
	local hum = avatar:FindFirstChildOfClass("Humanoid")
	local root = avatar:FindFirstChild("HumanoidRootPart")
	if not hum or not root or fx ~= visit or not original.Parent then
		avatar:Destroy()
		return
	end
	local shoulder, base
	for _, item in avatar:GetDescendants() do
		if item:IsA("BasePart") then
			item.Anchored = item == root
			item.CanCollide, item.CanTouch, item.CanQuery = false, false, false
		elseif item:IsA("LuaSourceContainer") then
			item:Destroy()
		elseif item:IsA("Motor6D") and (item.Name == "RightShoulder" or item.Name == "Right Shoulder") then
			shoulder, base = item, item.C0
		end
	end
	avatar.Name = "StilleMirror"
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local height = if hum.RigType == Enum.HumanoidRigType.R6 then 3 else hum.HipHeight + root.Size.Y / 2
	avatar.PrimaryPart = root
	avatar:PivotTo(original.Tunic.CFrame * CFrame.new(0, height + 0.38 - 2.6, 0))
	avatar.Parent = visit
	for _, part in original:GetChildren() do
		if part:IsA("BasePart") and part.Name ~= "Band" and part.Name ~= "Stall" then
			part.LocalTransparencyModifier = 1
		end
	end
	while visit == fx and original.Parent and avatar.Parent do
		if shoulder and not Gui.ReducedMotionEnabled then
			local t = now() % 6
			local up = math.clamp(math.min(t, 2.7 - t) * 3, 0, 1)
			shoulder.C0 = CFrame.new(base.Position)
				* CFrame.Angles(0, 0, (2.25 + 0.32 * math.sin(t * 9)) * up)
				* base.Rotation
		end
		task.wait(0.05)
	end
	avatar:Destroy()
	if original.Parent then
		for _, part in original:GetChildren() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 0
			end
		end
	end
end
local function sync()
	extra.leaveEcho(false)
	extra.clearCore()
	stopSwing()
	aimPoint = nil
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
	extra.ward, extra.helper, extra.joints, extra.intercept, extra.shieldLabel = nil, nil, nil, nil, nil
	stunned, nextThrow, pulseAt = 0, 0, 0
	markedUntil = 0
	gui.Enabled = me:GetAttribute("RealmPreview") == true
	if not gui.Enabled then
		return
	end
	fit()
	fx = new("Folder", workspace, { Name = "LocalVoidEffects" })
	local visit = fx
	task.spawn(mirrorMerchant, visit)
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
