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
local function button(parent, x, y, w, h, tint, words)
	local b = panel(parent, x, y, w, h, rgb(20, 14, 39), true)
	b.BackgroundColor3 = white
	new("UIGradient", b, { Rotation = 90, Color = ColorSequence.new(tint, tint:Lerp(rgb(38, 23, 111), 0.60)) })
	return b, label(b, 5, 1, w - 10, h - 2, 19, white, words)
end
local UIKit = require(Storage.Shared:WaitForChild("UIKit"))
local Motion = require(Storage.Shared:WaitForChild("MenuMotion"))
local feedback = require(Storage.Shared:WaitForChild("UIFeedback"))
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
local shade = new(
	"TextButton",
	gui,
	{
		Size = UDim2.fromScale(1, 1),
		Text = "",
		Visible = false,
		ZIndex = 5,
		BackgroundColor3 = rgb(6, 4, 18),
		BackgroundTransparency = 0.42,
	}
)
local shop, shopScale = centerPanel(884, 524, gold)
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
		feedback.Close()
	end
	shop.Visible = false
	journal.Visible = false
	shade.Visible = false
end
local function open(f)
	if not shade.Visible then
		Motion.Opened("VoidShop")
		feedback.Open()
	end
	shop.Visible = f == shop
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
	new(
		"Frame",
		f,
		{
			BorderSizePixel = 0,
			Position = pos(20, y),
			Size = pos(w, 2),
			BackgroundColor3 = gold,
			BackgroundTransparency = 0.5,
		}
	)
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
	local distance = math.max(size.X * h / w, size.Y, size.Z) * 1.95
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
	hatchCost.Text = (if details.stored then "1 stored egg" else "6 crystals")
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
left(label(shop, 22, 10, 380, 43, 35, rgb(255, 226, 160), "VOID SHOP"))
left(label(shop, 24, 52, 475, 23, 17, white, "Mira  •  Keeper of the last star"))
local balances = label(shop, 487, 12, 315, 38, 22, mint, "")
local stock = label(shop, 482, 49, 159, 24, 16, gold, "")
local logs, logText = button(shop, 645, 45, 146, 30, violet, "JOURNALS")
logs.Activated:Connect(function()
	if #book == 0 then
		tell("LOST EXPEDITION", "Search the forest for the six expedition journals.")
		return
	end
	readPage(1)
end)
rule(shop, 85, 844)
local story = left(label(shop, 22, 93, 840, 44, 17, rgb(227, 220, 251), ""))
local row = panel(shop, 21, 145, 842, 119, violet)
gradient(row, rgb(65, 36, 101), rgb(29, 23, 53))
local offerName = left(label(row, 125, 7, 440, 34, 26, mint, ""))
local odds = left(label(row, 125, 42, 455, 65, 16, white, ""))
local primary, primaryText = button(row, 592, 33, 232, 54, rgb(46, 195, 139), "")
local icon, pickIcon
local petCards = {}
local options = {
	{ "Golden", "GOLDEN", 5, gold, "Duskmaw" },
	{ "Void", "VOID", 10, violet, "PrismNautilus" },
	{ "Astral", "UNIVERSE", 25, mint, "CrownedRift" },
}
left(label(shop, 22, 274, 360, 29, 20, gold, "MUTATION FORGE"))
local recipe = label(shop, 375, 275, 484, 25, 16, white, "")
local function buy(action)
	if not ticket or pending or not shop.Visible or not progress or now() < nextBuy then
		return
	end
	nextBuy = now() + 0.65
	pending = true
	remote:FireServer(action, ticket)
	local request = ticket
	task.delay(5, function()
		if pending and ticket == request then
			dismiss()
			tell("MIRA", "Reopen the shop to check your balance.")
		end
	end)
end
primary.Activated:Connect(function()
	if not progress then
		return
	end
	if not progress.pickaxe then
		buy("Pickaxe")
	elseif progress.eggs > 0 or progress.crystals == 6 then
		buy("Hatch")
	else
		dismiss()
		tell("CRYSTAL HUNT", "Hold E at six different purple crystal veins.")
	end
end)
for i, spec in options do
	local card = panel(shop, 21 + (i - 1) * 284, 311, 274, 143, spec[4])
	gradient(card, ({ rgb(77, 51, 24), rgb(57, 36, 104), rgb(22, 70, 91) })[i], rgb(19, 17, 36))
	label(card, 89, 6, 180, 32, 23, spec[4], spec[2])
	label(card, 88, 41, 181, 24, 18, white, spec[3] .. " Void Pearls")
	label(card, 90, 67, 179, 20, 14, spec[4], "Guaranteed finish")
	local b, t = button(card, 10, 94, 254, 39, spec[4], "")
	b.Activated:Connect(function()
		if
			not progress
			or not progress.pickaxe
			or (progress.eggs < 1 and progress.crystals < 6)
			or progress.pearls < spec[3]
		then
			return
		end
		buy(spec[1])
	end)
	petCards[i] = { card, b, t }
end
local footer = label(shop, 20, 462, 844, 48, 17, white, "")
local function paintShop()
	if not progress then
		return
	end
	local p = progress
	local has = p.eggs > 0 or p.crystals == 6
	balances.Text = ("%d / 6 Crystals    •    %d Pearls"):format(p.crystals, p.pearls)
	stock.Text = ("%d stored egg%s"):format(p.eggs, if p.eggs == 1 then "" else "s")
	logText.Text = ("LOGS    %d / 6"):format(p.notes)
	story.Text = if not p.pickaxe
		then "The star split when the dragon woke. Take my pickaxe. Bring six shards from different veins and I’ll bind them into a Void Egg."
		elseif
			p.notes == 6
		then "You found the final log. The dragon guards the star’s heart. Its pearls can bind a mutation to a newly hatched companion."
		else "Find six scattered veins. The lost expedition left six journals. Read them all for three bonus eggs."
	offerName.Text = if p.pickaxe then "Void Egg" else "Rift Pickaxe"
	odds.Text = if p.pickaxe
		then "Duskmaw 65%   •   Prism Nautilus 30%\nThe Crowned Rift 5%   •   Random size & finish"
		else "Free, permanent mining tool. Hold E near a vein to mine it. On mobile, hold the prompt."
	primaryText.Text = if pending
		then "PLEASE WAIT"
		elseif not p.pickaxe then "TAKE PICKAXE"
		elseif p.eggs > 0 then "OPEN STORED EGG"
		elseif has then "HATCH • 6 CRYSTALS"
		else "FIND CRYSTALS"
	if icon then
		icon.Visible = p.pickaxe
	end
	if pickIcon then
		pickIcon.Visible = not p.pickaxe
	end
	recipe.Text = if p.eggs > 0 then "Uses 1 stored egg + the listed pearls" else "Uses 6 crystals + the listed pearls"
	for i, t in petCards do
		local affordable = p.pearls >= options[i][3]
		local ready = affordable and has and p.pickaxe and not pending
		t[2].Active = ready
		t[2].BackgroundColor3 = if ready then white else rgb(120, 116, 138)
		t[3].Text = if pending
			then "PLEASE WAIT"
			elseif ready then "FORGE & HATCH"
			elseif not p.pickaxe then "GET PICKAXE"
			elseif not has then "NEED 6 CRYSTALS"
			else "NEED " .. (options[i][3] - p.pearls) .. " MORE PEARLS"
	end
	local seconds = math.max(0, math.ceil((remote:GetAttribute("NextSpawn") or now()) - now()))
	local live = (remote:GetAttribute("HP") or 0) > 0
	footer.Text = (
		if live
			then "Dragon active at the shattered star"
			else ("Next dragon in %02d:%02d"):format(seconds // 60, seconds % 60)
	)
		.. "   •   Hit it and stay for victory to earn 5 pearls.\nThe forge changes the finish only. Species odds stay the same."
end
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
		then ("+5 Void Pearls   •   %d held"):format(report.pearls)
		elseif not report.won then "Next hunt on the hour or half hour"
		elseif not report.inRange then "Too far away at victory. Stay near the star."
		else "Pearls already collected this cycle"
	recapUntil = now() + 5.5
end
local impact = label(bar, 112, 92, 242, 28, 21, mint, "")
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
local function fly(shooter, origin, damage, critical)
	local center = remote:GetAttribute("Arena")
	if not center or not shooter or not fx then
		return
	end
	local spears = assets:FindFirstChild("Spears")
	local source = spears
		and (
			spears:FindFirstChild(shooter:GetAttribute("EquippedSpearId") or "")
			or spears:FindFirstChild("Master_Spear")
		)
	if not source then
		return
	end
	local spear = source:Clone()
	decorate(spear)
	local from = origin + Vector3.new(0.8, 1, 0)
	local target = center + Vector3.yAxis * 29
	local distance = (target - from).Magnitude
	local seconds = math.clamp(distance / 125, 0.12, 0.48)
	local elapsed = 0
	local start = fx
	spear:PivotTo(CFrame.lookAt(from, target))
	spear.Parent = start
	Debris:AddItem(spear, 1)
	while elapsed < seconds and fx == start do
		elapsed += Run.RenderStepped:Wait()
		if not spear.Parent then
			return
		end
		local t = math.min(1, elapsed / seconds)
		local point = from:Lerp(target, t) + Vector3.yAxis * (12 * t * (1 - t))
		spear:PivotTo(CFrame.lookAt(point, point + target - from + Vector3.yAxis * (12 - 24 * t)))
	end
	spear:Destroy()
	if fx == start then
		spark(target, if critical then gold else mint, if critical then 15 else 8)
		if shooter == me then
			impact.Text = (if critical then "CRITICAL   " else "") .. "−" .. damage .. " HP"
			impact.TextColor3 = if critical then gold else mint
			hitUntil = now() + 0.48
		end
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
	king:PivotTo(CFrame.new(center + Vector3.yAxis * 20))
	king.Parent = fx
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
	new(
		"ImageLabel",
		g,
		{
			Image = guides.Arrow,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
		}
	)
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
local lastShopPaint = -1
local function update()
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	local center = remote:GetAttribute("Arena")
	if not root or not center or not progress then
		return
	end
	local t = now()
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
	local warning = pulse < 1.6
	if not king then
		showDragon(center)
	end
	if king then
		local at = center + Vector3.yAxis * (19 + (if Gui.ReducedMotionEnabled then 0 else math.sin(t * 1.7) * 0.85))
		local target = Vector3.new(root.Position.X, at.Y, root.Position.Z)
		if (target - at).Magnitude > 1 then
			local goal = CFrame.lookAt(at, target)
			king:PivotTo(king:GetPivot():Lerp(goal, 0.13))
		end
		playIdle(t)
		if ring:GetAttribute("Warning") ~= warning then
			ring:SetAttribute("Warning", warning)
			for _, beam in ring:GetChildren() do
				beam.Color = if warning then gold else violet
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
	local cue = if distance > 95
		then "Move closer"
		elseif t < stunned then "Stunned"
		elseif warning and pulse > 0.4 then "Double damage!"
		elseif warning and distance > 46 then "Outside pulse"
		elseif warning then "Jump!"
		elseif t < nextThrow then "Reloading"
		elseif Input.TouchEnabled then "Tap to throw"
		else "Click to throw"
	hint.TextColor3 = if warning then gold else white
	hint.Text = ("%02d:%02d   •   %s   •   Pulse %.1fs"):format(left // 60, left % 60, cue, math.max(0, pulse))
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
local function paintVein(prompt, key)
	if not progress then
		return
	end
	local mined = progress.mined and progress.mined[key]
	prompt.ActionText = if mined
		then "Already mined"
		elseif progress.crystals == 6 then "Pouch full"
		elseif not progress.pickaxe then "Pickaxe needed"
		else "Mine crystal"
end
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
			table.insert(
				book,
				{
					day = "51  •  MIRA",
					text = "The last page was sewn into my coat. The expedition took the star apart to power their machines. The dragon has been bringing it home, one pearl at a time. When your egg opens, listen. Every little heartbeat is a piece of the star finding its way back.",
				}
			)
		end
		paintShop()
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
			("CRYSTAL   %d / 6"):format(b),
			if b >= 6 then "Return to Mira at the portal to forge an egg." else "This vein is spent. Find a new one."
		)
	elseif kind == "Spear" then
		task.spawn(fly, a, b, c, d)
	elseif kind == "Result" then
		showResult(a)
	elseif kind == "Stun" then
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
	icon = art(row, kit.VoidEgg, 4, 0, 117, 117, Vector3.new(0.45, 0.25, -1))
	pickIcon = art(row, kit.Pickaxe, 4, 0, 117, 117, Vector3.new(0.4, 0.1, -1))
	local portrait = art(bar, d, 0, 14, 72, 65, Vector3.new(-0.18, 0.34, -1))
	if portrait then
		portrait.ZIndex = 4
	end
	for i, spec in options do
		local source = assets.Pets:FindFirstChild(spec[5])
		local view, model = art(petCards[i][1], source, 2, 4, 100, 86, Vector3.new(-0.45, 0.2, -1))
		if view then
			Visuals.ApplyAsync(model, spec[5], spec[1])
			view.Ambient = spec[4]
		end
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
