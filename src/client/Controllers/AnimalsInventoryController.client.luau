local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Assets = ReplicatedStorage:WaitForChild("Assets")
local HudStyle = require(Shared:WaitForChild("HudStyle"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local NoticeBanner = require(Shared:WaitForChild("NoticeBanner"))
local ViewportModelCache = require(Shared:WaitForChild("ViewportModelCache"))
local VisualMutation = require(Shared:WaitForChild("VisualMutation"))
local padlock = require(Shared:WaitForChild("HudAssets")).Icons.Padlock
local HotbarDrag = require(script.Parent:WaitForChild("HotbarDrag"))
local PetInventory = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("PetInventory")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local new = HudStyle.new

local color = Color3.fromRGB(246, 249, 244)
local color2 = Color3.fromRGB(200, 211, 207)
local color3 = Color3.fromRGB(164, 247, 127)
local color4 = Color3.fromRGB(16, 23, 23)
local FONT = HudStyle.FONT

local function text(p, name, text2, textSize, position, size, zIndex)
	local object = new("TextLabel", {
		Name = name, Text = text2, TextSize = textSize, TextColor3 = color, Font = FONT,
		Position = position, Size = size, BackgroundTransparency = 1, ZIndex = zIndex,
	}, p)
	HudStyle.stroke(object, if textSize >= 19 then 1.8 else 1.2, HudStyle.INK, false, 0.18)
	return object
end

local function button(p, name, text2, position, size, zIndex)
	local object = new("TextButton", {
		Name = name, Text = text2, TextSize = 14, TextColor3 = color, Font = FONT,
		Position = position, Size = size, BackgroundColor3 = color4, BackgroundTransparency = 0.18, BorderSizePixel = 0, AutoButtonColor = true,
		ZIndex = zIndex,
	}, p)
	HudStyle.corner(object, 8)
	HudStyle.stroke(object, 1.2, HudStyle.INK, false, 0.18)
	return object
end

local gui = new("ScreenGui", {
	Name = "AnimalsGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9, Enabled = false,

	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)
local guiObject = new("TextButton", {
	Name = "Dismiss",
	Size = UDim2.fromScale(1, 1),
	Text = "",
	BackgroundTransparency = 1,
	AutoButtonColor = false,
	Selectable = false,
}, gui)

guiObject:SetAttribute("NoUIFeedback", true)
local instance = new("Frame", {
	Name = "Window",
	AnchorPoint = Vector2.new(0.5, 1), Active = true, BorderSizePixel = 0,
	BackgroundColor3 = color4,
	BackgroundTransparency = 0.25,
	ZIndex = 2,
}, gui)
HudStyle.corner(instance, 14)
local object = new("Frame", {
	Name = "Content",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, instance)
HudStyle.corner(object, 14)

local text2 = text(object, "Heading", "Inventory", 24, UDim2.fromOffset(78, 8), UDim2.fromOffset(135, 28), 4)
new("UITextSizeConstraint", {MaxTextSize=24}, text2)
text2.TextXAlignment = Enum.TextXAlignment.Left
local text3 = text(object, "AnimalCount", "Pets: 0", 13, UDim2.fromOffset(79, 36), UDim2.fromOffset(115, 18), 4)
new("UITextSizeConstraint", {MaxTextSize=13}, text3)
text3.TextXAlignment = Enum.TextXAlignment.Left
text3.TextColor3 = color2
local textBox = new("TextBox", {
	Name = "Search", Text = "", PlaceholderText = "Search",
	Font = FONT, TextSize = 14,
	TextColor3 = color, PlaceholderColor3 = color2, ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left, AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -90, 0, 13), Size = UDim2.new(0.27, 0, 0, 35),
	BackgroundColor3 = Color3.fromRGB(8, 13, 13),
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	ZIndex = 5,
}, object)

HudStyle.corner(textBox, 8)
HudStyle.stroke(textBox, 1.2, HudStyle.INK, false, 0.18)
new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 5) }, textBox)
local guiObject2 = button(object, "Options", "⋯", UDim2.new(1, -82, 0, 12), UDim2.fromOffset(35, 37), 5)
guiObject2.TextSize = 22
local guiObject3 = button(object, "Close", "×", UDim2.new(1, -43, 0, 12), UDim2.fromOffset(35, 37), 5)
guiObject3.TextSize = 25

local scroller = new("ScrollingFrame", {
	Name = "BagGrid",
	Position = UDim2.fromOffset(78, 62), Size = UDim2.new(1, -90, 1, -72), BackgroundTransparency = 1, BorderSizePixel = 0,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 4,
	ScrollBarImageColor3 = color2,
	ScrollBarImageTransparency = 0.32,
	ZIndex = 4,
}, object)
local object2 = new("UIGridLayout", {
	CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder,
}, scroller)
local text4 = text(object, "Empty", "", 18, UDim2.new(0.5, 33, 0.5, 26), UDim2.new(1, -100, 0, 72), 4)
text4.AnchorPoint = Vector2.new(0.5, 0.5)
text4.TextWrapped = true
text4.TextColor3 = color2

local scrollingFrame = new("ScrollingFrame", {
	Name = "AnimalActions",
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -9, 0, 55),
	Size = UDim2.fromOffset(190, 190), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3,
	BackgroundColor3 = Color3.fromRGB(20, 29, 28),
	BorderSizePixel = 0,
	Visible = false,
	Active = true,
	ZIndex = 12,
}, object)
HudStyle.corner(scrollingFrame, 10)
new("UIPadding", {
	PaddingTop = UDim.new(0, 5),
	PaddingBottom = UDim.new(0, 5),
	PaddingLeft = UDim.new(0, 5),
	PaddingRight = UDim.new(0, 5),
}, scrollingFrame)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, scrollingFrame)

local debounce = false
local flag = false
local text5 = "Backpack"
local category, tabs = "All", {}
local v = 1
local list = { "Income", "Rarity", "Newest" }
local valuesByKey = {}
local v2
local flag2 = false
local onBarChanged
local fn
local fn2

local function hidePopup()
	scrollingFrame.Visible = false
	v2 = nil
	flag2 = false
end

local function rows(text6, list)
	scrollingFrame.CanvasPosition = Vector2.zero
	scrollingFrame.Size = UDim2.fromOffset(
		190,
		math.min(instance.AbsoluteSize.Y - 62, #list * 37 + (text6 and 30 or 0) + 7)
	)
	for _, guiObject in scrollingFrame:GetChildren() do
		if guiObject:IsA("GuiObject") then guiObject:Destroy() end
	end
	if text6 then
		local title = text(scrollingFrame, "Title", text6, 13, UDim2.new(), UDim2.new(1, 0, 0, 27), 13)
		title.TextTruncate = Enum.TextTruncate.AtEnd
		title.TextColor3 = color2
	end
	for layoutOrder, item in ipairs(list) do
		local guiObject = button(scrollingFrame, item[1], item[1], UDim2.new(), UDim2.new(1, 0, 0, 34), 13)
		guiObject.LayoutOrder = layoutOrder
		guiObject.Activated:Connect(item[2])
	end
	scrollingFrame.Visible = true
end

local farm = require(Shared:WaitForChild("Farm"))
local function feedPet(name)
	local ctrl = script.Parent:FindFirstChild("Orchard")
	local show = ctrl and ctrl:FindFirstChild("Feed")
	if not show then return end
	for i in farm.Crops do
		if (LocalPlayer:GetAttribute("Fruit" .. i) or 0) > 0 then
			script.AnimalsApi:Invoke("Close")
			show:Fire(i, name)
			return
		end
	end
	hidePopup()
	NoticeBanner.Show("FRUIT", "Visit Farm and throw at a tree.", "info", 3)
end

local function showActions(name, p)
	if not debounce or flag or HotbarDrag.IsDragging() or HotbarDrag.Suppressed(name, p) then
		return
	end
	local value = valuesByKey[name]
	if not value or value.frame.Parent ~= scroller then return end
	if v2 == name and scrollingFrame.Visible then
		hidePopup()
		return
	end
	v2 = name
	flag2 = false
	rows(value.name, {
		{ "Feed", function() feedPet(name) end },
		{ "View in 3D", function()
			local pet = PetConfig.Get(value.petId)
			if not pet then return end
			hidePopup()
			local bag = LocalPlayer:FindFirstChild("PetInventory")
			local entry = bag and bag:FindFirstChild(name)
			require(Shared:WaitForChild("CreatureViewer")).Open({
				preview = true, petId = pet.Id, name = pet.DisplayName, rarity = pet.Rarity,
				backLabel = "INVENTORY", nowTitle = "LOCATION", now = if value.placed then "On plot" else "Backpack",
				visual = entry and entry:GetAttribute("Visual"),
				withTitle = "INCOME", with = "$" .. NumberFormat.Abbreviate(value.income) .. "/s",
				note = "Drag to rotate. Scroll or pinch to zoom.",
			})
		end },
		{
			value.placed and "Pick up" or "Equip",
			function()
				fn2(value.placed and "PickUp" or "Equip", name)
			end,
		},
		{
			value.locked and "Unlock" or "Lock",
			function()
				fn2("Lock", name, not value.locked)
			end,
		},
	})
end

local function showConfirm(p, name)
	v2 = p
	flag2 = true
	rows(name, {
		{ "Confirm unlock", function() fn2("Lock", p, false, true) end },
		{ "Keep locked", hidePopup },
	})
end

local function openView(p)
	category = "All"
	text5 = p
	hidePopup()
	textBox.Text = ""
	scroller.CanvasPosition = Vector2.zero
	fn()
end

-- The first tab includes every bag item. Location filters remain in Options.
for i, key in {"All","Pets","Fruit","Tools","Items"} do
	local tab = button(object, key, key, UDim2.new(0,8, (i-1)*0.2, 4), UDim2.new(0,61,0.2,-8), 5)
	tab.TextScaled = true
	new("UITextSizeConstraint", {MaxTextSize=15}, tab)
	tabs[key] = tab
	tab.Activated:Connect(function()
		if flag or HotbarDrag.IsDragging() then return end
		hidePopup()
		text5, category = "Backpack", key
		textBox.Text = ""
		scroller.CanvasPosition = Vector2.zero
		fn()
	end)
end
guiObject2.Activated:Connect(function()
	if not debounce or flag or HotbarDrag.IsDragging() then return end
	if scrollingFrame.Visible then
		hidePopup()
		return
	end
	rows(nil, {
		{
			text5 == "Backpack" and "On plot" or "Backpack",
			function()
				openView(text5 == "Backpack" and "On plot" or "Backpack")
			end,
		},
		{
			text5 == "On hotbar" and "On plot" or "On hotbar",
			function()
				openView(text5 == "On hotbar" and "On plot" or "On hotbar")
			end,
		},
		{
			"Sort: " .. list[v],
			function()
				v = v % #list + 1
				hidePopup()
				onBarChanged()
			end,
		},
		{ "Equip best", function() fn2("EquipBest") end },
		{ "Unequip all", function() fn2("UnequipAll") end },
	})
end)

local function fit()
	local absoluteSize = gui.AbsoluteSize
	if absoluteSize.X < 1 or absoluteSize.Y < 1 then return end
	local quickInventory = PlayerGui:FindFirstChild("QuickInventory")
	local backpackClearance = quickInventory and quickInventory:GetAttribute("BackpackClearance") or 62
	local backpackWidth = quickInventory and quickInventory:GetAttribute("BackpackWidth") or absoluteSize.X * 0.75
	local xOffset = math.min(absoluteSize.X - 20, math.max(math.min(320, absoluteSize.X - 20), backpackWidth))
	local clamped = math.min(390, math.floor(absoluteSize.Y * 0.48), absoluteSize.Y - backpackClearance - 52)
	instance.Position = UDim2.new(0.5, 0, 1, -backpackClearance)
	instance.Size = UDim2.fromOffset(xOffset, math.max(150, clamped))
	local clamped2 = math.max(2, math.floor((xOffset - 90) / 94))
	local rounded = math.floor((xOffset - 95 - (clamped2 - 1) * 6) / clamped2)
	object2.CellSize = UDim2.fromOffset(rounded, rounded)
	local searchWidth = math.clamp(xOffset - 310, 52, 205)
	textBox.Size = UDim2.fromOffset(searchWidth, 35)
	for _, heading in {text2,text3} do
		heading.TextScaled = true
		heading.Size = UDim2.fromOffset(math.max(48, xOffset - 175 - searchWidth), heading.Size.Y.Offset)
	end
end

gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
task.spawn(function()
	local quickInventory = PlayerGui:WaitForChild("QuickInventory", 60)
	if not quickInventory then return end
	quickInventory:GetAttributeChangedSignal("BackpackClearance"):Connect(fit)
	quickInventory:GetAttributeChangedSignal("BackpackWidth"):Connect(fit)
	fit()
end)

local function mountModel(parent, childName: string, p: number, p2)
	local pets = Assets:FindFirstChild("Pets")
	local model = pets and pets:FindFirstChild(childName)
	if not model or not model:IsA("Model") then return nil, nil, 0 end

	local clone = ViewportModelCache.Clone(model)
	local _, size = clone:GetBoundingBox()
	local max = math.max(size.X, size.Y, size.Z)
	if max > 0 and max < 4 then
		pcall(function() clone:ScaleTo(clone:GetScale() * (6 / max)) end)
	end
	local cframe, size2 = clone:GetBoundingBox()
	clone:PivotTo(clone:GetPivot() - cframe.Position)
	clone.Parent = parent
	VisualMutation.ApplyAsync(clone, childName, p2)
	local camera = parent:FindFirstChildOfClass("Camera") or new("Camera", { FieldOfView = 30 }, parent)
	parent.CurrentCamera = camera
	local halfMagnitude = size2.Magnitude / 2
	local product = halfMagnitude / 0.2679491924311227 * p
	local lookVector = (CFrame.Angles(0, math.rad(215), 0) * CFrame.Angles(math.rad(-12), 0, 0)).LookVector
	camera.CFrame = CFrame.lookAt(-lookVector * product, Vector3.new(0, -size2.Y * 0.04, 0))
	ViewportModelCache.Guard(parent, clone, childName, false, size2.Magnitude)
	return camera, clone, product
end
local function unmount(vp)
	for _, model in ipairs(vp:GetChildren()) do
		if model:IsA("Model") then model:Destroy() end
	end
end

local function makeCard(stringValue, p)
	local name, petId = stringValue.Name, stringValue.Value
	local guiObject = new("Frame", {
		Name = name, BackgroundColor3 = Color3.fromRGB(12, 19, 18),
		BackgroundTransparency = 0.24,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, nil)

	HudStyle.corner(guiObject, 8)
	local vp = new("ViewportFrame", {
		Name = "Model", BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.04, 0.04),
		Size = UDim2.fromScale(0.92, 0.69), Ambient = Color3.fromRGB(203, 203, 203),
		LightColor = Color3.fromRGB(250, 249, 236),
		LightDirection = Vector3.new(-0.6, -0.9, -0.7),
		ZIndex = 6,
	}, guiObject)
	local name2 = p.Name or petId
	local rarity = PetConfig.GetRarity(p.Rarity)
	local edgeColor = rarity.Color or color2
	new("UIStroke", { Color = edgeColor, Thickness = 1.6, Transparency = 0.26 }, guiObject)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(edgeColor:Lerp(color, 0.25), color2) }, guiObject)
	local visual = stringValue:GetAttribute("Visual")
	local size = stringValue:GetAttribute("Size")
	local tag = if stringValue:GetAttribute("Starheart") then "★ STARHEART" elseif visual and visual ~= "Normal" then visual elseif size and size ~= "Normal" then size else p.Rarity
	local chip = text(guiObject, "Trait", string.upper(p.Rarity or ""), 10, UDim2.fromOffset(5, 3), UDim2.new(1, -24, 0, 14), 8)
	chip.TextXAlignment, chip.TextColor3 = Enum.TextXAlignment.Left, edgeColor:Lerp(color, 0.34)
	chip.TextTruncate = Enum.TextTruncate.AtEnd
	if tag and tag ~= p.Rarity then
		local special =
			text(guiObject, "Modifier", string.upper(tag), 10, UDim2.fromOffset(5, 16), UDim2.new(1, -10, 0, 12), 8)
		special.TextXAlignment = Enum.TextXAlignment.Left
		special.TextColor3 = Color3.fromRGB(255, 222, 115)
		special.TextScaled = true
	end
	local growth = text(guiObject, "Growth", "", 11, UDim2.fromScale(.28, .54), UDim2.fromScale(.68, .16), 8)
	growth.TextColor3 = Color3.fromRGB(191, 255, 124)
	growth.TextScaled = true
	growth.TextXAlignment = Enum.TextXAlignment.Right
	local instanceDisplayMoneyPerSecond = PetConfig.GetInstanceDisplayMoneyPerSecond(
		p,
		stringValue:GetAttribute("Size"),
		stringValue:GetAttribute("Visual"),
		nil,
		stringValue:GetAttribute("Bonus")
	)
	instanceDisplayMoneyPerSecond = stringValue:GetAttribute("Income") or instanceDisplayMoneyPerSecond
	local petName = text(guiObject, "PetName", name2, 12, UDim2.fromScale(0.04, 0.71), UDim2.fromScale(0.92, 0.15), 7)
	petName.TextTruncate = Enum.TextTruncate.AtEnd
	local income = text(
		guiObject,
		"Income",
		"$" .. NumberFormat.Abbreviate(instanceDisplayMoneyPerSecond) .. "/s",
		11,
		UDim2.fromScale(0.04, 0.85),
		UDim2.fromScale(0.92, 0.13),
		7
	)
	income.TextColor3 = color3
	income.TextTruncate = Enum.TextTruncate.AtEnd
	local lock = new("ImageLabel", {
		Name = "Lock",
		Image = padlock, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -4, 0, 4), Size = UDim2.fromOffset(15, 15), ScaleType = Enum.ScaleType.Fit,
		Visible = false,
		ZIndex = 8,
	}, guiObject)
	local instance = new("TextButton", {
		Name = "Hit", BackgroundTransparency = 1, Text = "",
		Size = UDim2.fromScale(1, 1),
		AutoButtonColor = false,
		ZIndex = 9,
	}, guiObject)
	instance:SetAttribute("NoUIFeedback", true)
	local card = {
		frame = guiObject, vp = vp, lock = lock, incomeLabel = income, growth = growth, name = name2, petId = petId,
		t = tonumber(stringValue:GetAttribute("T")) or 0, income = instanceDisplayMoneyPerSecond, rarity = rarity
			and rarity.Order
			or 0,
	}
	instance.Activated:Connect(function(inputObject) showActions(name, inputObject) end)
	instance.MouseButton2Click:Connect(function() showActions(name) end)
	instance.MouseEnter:Connect(function()
		if UserInputService:GetLastInputType() == Enum.UserInputType.MouseMovement and not HotbarDrag.IsDragging() then
			guiObject.BackgroundTransparency = 0.08
		end
	end)
	instance.MouseLeave:Connect(function() guiObject.BackgroundTransparency = 0.24 end)
	HotbarDrag.Track(instance, {
		uid = name, kind = "bag", origin = guiObject, scroller = scroller,
		canStart = function()
			return text5 == "Backpack" and debounce and card.frame.Parent == scroller
		end,
		thumb = function() return if card.mounted then vp else nil end,
		dim = function(flag)
			if flag then
				hidePopup()
			end

			guiObject.BackgroundTransparency = if flag then 0.66 else 0.24
			vp.ImageTransparency = if flag then 0.62 else 0
		end,
	})
	return card
end

local function removeCard(key)
	local value = valuesByKey[key]
	if not value then return end
	valuesByKey[key] = nil
	value.frame:Destroy()
	if v2 == key then
		hidePopup()
	end
end

local debounce2 = false
local function queueThumbnails()
	if debounce2 then return end
	debounce2 = true
	task.defer(function()
		debounce2 = false
		if not debounce then return end
		local y = scroller.AbsolutePosition.Y
		local y2 = y + scroller.AbsoluteWindowSize.Y
		local petInventory = LocalPlayer:FindFirstChild("PetInventory")
		for childName, value in pairs(valuesByKey) do
			local y3 = value.frame.AbsolutePosition.Y
			local y4 = value.frame.AbsoluteSize.Y
			local flag = value.frame.Parent == scroller and y3 + y4 >= y - y4 and y3 <= y2 + y4
			if flag and not value.mounted then
				value.mounted = true
				local child = petInventory and petInventory:FindFirstChild(childName)
				pcall(mountModel, value.vp, value.petId, 0.78, child and child:GetAttribute("Visual"))
			elseif not flag and value.mounted then
				unmount(value.vp)
				value.mounted = false
			end
		end
	end)
end
scroller:GetPropertyChangedSignal("CanvasPosition"):Connect(queueThumbnails)
scroller:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(queueThumbnails)

-- The tool uses a reserved hotbar key, never a pet UID.
local function itemCard(name, tint)
	local item = button(scroller, name, "", UDim2.new(), UDim2.fromOffset(94,94), 6)
	item.Visible, item.LayoutOrder = false, -1
	item.BackgroundColor3 = Color3.new(1,1,1)
	new("UIGradient", {Rotation=90,Color=ColorSequence.new(tint,Color3.fromRGB(28,20,60))}, item)
	local nameplate = text(item,"Item",name,13,UDim2.fromScale(.04,.69),UDim2.fromScale(.92,.24),9)
	nameplate.TextScaled = true
	return item, nameplate
end
local bloomCard,bloomCaption=itemCard("Sunbloom",Color3.fromRGB(255,176,35))
task.spawn(function()
	local flower = ReplicatedStorage:WaitForChild("Sunbloom"):Clone()
	local view = new("ViewportFrame",{Name="Flower",Position=UDim2.fromScale(.14,.02),Size=UDim2.fromScale(.72,.49),
		Ambient=Color3.fromRGB(255,235,201),BackgroundTransparency=1,ZIndex=8},bloomCard)
	flower.Parent = view
	view.CurrentCamera = new("Camera",{FieldOfView=35,CFrame=CFrame.lookAt(Vector3.new(-.82,.38,-4.06),Vector3.zero)},view)
end)
local bonus=text(bloomCard,"Multiplier","1.35×",14,UDim2.fromScale(.08,.50),UDim2.fromScale(.84,.19),9)
bonus.TextScaled=true
bonus.TextColor3=Color3.fromRGB(185,255,109)
bloomCard.Activated:Connect(function()
	if flag or HotbarDrag.IsDragging() then return end
	local ctrl=script.Parent:FindFirstChild("Orchard")
	local show=ctrl and ctrl:FindFirstChild("Feed")
	if not show then return end
	script.AnimalsApi:Invoke("Close")
	show:Fire("Bloom")
end)
local fruitCards = {}
local function fruitCard(i, crop)
	local card, caption = itemCard(crop.Fruit, Color3.fromHSV((i * .103 + .22) % 1, .60, .98))
	card.LayoutOrder = i - 40
	local amount = text(card, "Quantity", "", 15, UDim2.fromScale(.58, .02), UDim2.fromScale(.4, .21), 9)
	amount.TextScaled = true
	local xp = text(card, "FeedXP", "+" .. crop.Feed .. " XP", 13, UDim2.fromScale(.03, .02), UDim2.fromScale(.51, .21), 9)
	xp.TextColor3 = Color3.fromRGB(191, 255, 124)
	xp.TextScaled = true
	local function mount()
		if card:FindFirstChild("FruitArt") then return end
		local fruit = ReplicatedStorage:FindFirstChild("FruitModels")
		local source = fruit and fruit:FindFirstChild(crop.Fruit)
		if not source or not source.PrimaryPart then return end
		local vp = new("ViewportFrame", {Name="FruitArt", Size=UDim2.fromScale(.93,.65),
			Position=UDim2.fromScale(.035,.045), Ambient=Color3.fromRGB(214,221,218), BackgroundTransparency=1, ZIndex=8},card)
		local m = source:Clone()
		local cf,size = m:GetBoundingBox()
		m:PivotTo(m:GetPivot()-cf.Position)
		m.Parent = vp
		vp.CurrentCamera = new("Camera",{FieldOfView=36,
			CFrame=CFrame.lookAt(Vector3.new(-.38,.22,-1).Unit*math.max(size.X,size.Y,size.Z)*1.97,Vector3.zero)},vp)
	end
	card.Activated:Connect(function()
		local ctrl=script.Parent:FindFirstChild("Orchard")
		local show=ctrl and ctrl:FindFirstChild("Feed")
		if not show or flag or HotbarDrag.IsDragging() then return end
		script.AnimalsApi:Invoke("Close")
		show:Fire(i)
	end)
	local function show(n)
		amount.Text="×"..n
		local giants=LocalPlayer:GetAttribute("GiantFruit"..i) or 0
		caption.Text=if giants>0 then crop.Fruit.." • "..giants.." Giant" else crop.Fruit
		local mastered=(LocalPlayer:GetAttribute("Harvests"..i) or 0)>=farm.Need(i)
		xp.Text=(if mastered then "★ " else "").."+"..farm.Yield(i,nil,mastered).." XP"
		mount()
	end
	return {card=card, show=show}
end
local axeCard = itemCard("Rift Pickaxe",Color3.fromRGB(129,86,217))
local heartCard, heartCaption = itemCard("Starheart",Color3.fromRGB(40,189,206))
require(Shared:WaitForChild("UIKit")).Starheart(heartCard, UDim2.fromScale(0.14, 0.01), UDim2.fromScale(0.72, 0.68), 8)
HotbarDrag.Track(axeCard, {
	uid = "@pickaxe",
	kind = "bag",
	origin = axeCard,
	scroller = scroller,
	canStart = function()
		return debounce and axeCard.Visible and LocalPlayer:GetAttribute("RiftPickaxe") == true
	end,
	thumb = function()
		return axeCard:FindFirstChild("ToolView")
	end,
	dim = function(active)
		axeCard.BackgroundTransparency = if active then 0.68 else 0.1
	end,
})
local function axePreview()
	if axeCard:FindFirstChild("ToolView") then
		return
	end
	local source = Assets:FindFirstChild("RiftPickaxePreview")
	if not source then return end
	local view = new("ViewportFrame",{Name="ToolView",Position=UDim2.fromScale(.05,.01),Size=UDim2.fromScale(.9,.68),
		Ambient=Color3.fromRGB(220,210,255),BackgroundTransparency=1,ZIndex=8},axeCard)
	local copy = source:Clone()
	copy:PivotTo(CFrame.Angles(0,0,-.55))
	local center, size = copy:GetBoundingBox()
	copy:PivotTo(copy:GetPivot() - center.Position)
	copy.Parent = view
	view.CurrentCamera = new("Camera",{FieldOfView=35,CFrame=CFrame.lookAt(Vector3.new(.23,.1,1).Unit * math.max(size.X,size.Y,size.Z)*1.94,Vector3.zero)},view)
end
fn = function()
	if not debounce then return end
	local petInventory = LocalPlayer:FindFirstChild("PetInventory")
	local set = {}
	local barSet = {}
	for _, key in ipairs(string.split(LocalPlayer:GetAttribute("PlacedPets") or "", ",")) do
		set[key] = true
	end
	for _, bar in ipairs(HotbarDrag.BarList) do
		barSet[bar] = true
	end

	local count, count2 = 0, 0
	local list = {}
	local nameSet = {}
	local pattern = string.lower(textBox.Text):match("^%s*(.-)%s*$")
	for _, stringValue in ipairs(if petInventory then petInventory:GetChildren() else {}) do
		local v3 = stringValue:IsA("StringValue") and PetConfig.Get(stringValue.Value)
		if v3 then
			local name = stringValue.Name
			local flag = not set[name] and not barSet[name]
			if flag then count2 += 1 end
			nameSet[name] = true
			local v4
			if text5 == "On plot" then
				v4 = set[name]
			elseif text5 == "On hotbar" then
				v4 = barSet[name] and not set[name]
			else
				v4 = flag
			end
			local v5 = valuesByKey[name]
			if v4 and (category == "All" or category == "Pets") then
				count += 1
				local searchable = table.concat({ v3.Name or stringValue.Value, v3.Rarity or "",
					stringValue:GetAttribute("Visual") or "", stringValue:GetAttribute("Size") or "",
					if stringValue:GetAttribute("Sunbloom") then "sunbloom" else "", if stringValue:GetAttribute("Locked") then "locked" else "" }, " ")
				if pattern == "" or string.find(string.lower(searchable), pattern, 1, true) then
					if not v5 then
						v5 = makeCard(stringValue, v3)
						valuesByKey[name] = v5
					end
					-- Cached cards must follow the best regular pet after a sale.
					if PetConfig.IsRift(v3) or stringValue:GetAttribute("Sunbloom") then
						v5.income = stringValue:GetAttribute("Income") or PetConfig.GetDisplayMoneyPerSecond(v3, LocalPlayer, stringValue:GetAttribute("Bonus"))
						v5.incomeLabel.Text = "$" .. NumberFormat.Abbreviate(v5.income) .. "/s"
					end
					local xp = stringValue:GetAttribute("GrowthXP") or 0
					v5.growth.Text = (if stringValue:GetAttribute("Sunbloom") then "✿ " else "") .. (if xp > 0 then string.format("%.2f×", farm.Scale(xp)) else "")
					v5.placed = set[name] == true
					v5.locked = stringValue:GetAttribute("Locked") == true
					v5.lock.Visible = v5.locked
					v5.frame.Parent = scroller
					table.insert(list, v5)
				elseif v5 then
					v5.frame.Parent = nil
				end
			elseif v5 then
				v5.frame.Parent = nil
			end
		end
	end
	for k in pairs(valuesByKey) do
		if not nameSet[k] then
			removeCard(k)
		end
	end

	if v2 and (not valuesByKey[v2] or valuesByKey[v2].frame.Parent ~= scroller) then
		hidePopup()
	end
	table.sort(list, function(a, b): boolean
		if v == 2 and a.rarity ~= b.rarity then return a.rarity > b.rarity end
		if v == 3 and a.t ~= b.t then return a.t > b.t end
		if a.income ~= b.income then return a.income > b.income end
		return a.frame.Name < b.frame.Name
	end)
	for layoutOrder, item in ipairs(list) do
		item.frame.LayoutOrder = layoutOrder
	end

	text2.Text = text5 == "Backpack" and "Inventory" or text5
	text3.Text = if pattern ~= ""
		then ("%d of %d"):format(#list, count)
		else ("Pets: %d"):format(if text5 == "Backpack" then count2 else count)
	local hearts = LocalPlayer:GetAttribute("Starhearts") or 0
	local pinned = table.find(HotbarDrag.BarList, "@pickaxe") ~= nil
	axeCard.Visible = (category == "All" or category == "Tools") and ((text5 == "Backpack" and not pinned) or (text5 == "On hotbar" and pinned))
		and LocalPlayer:GetAttribute("RiftPickaxe") == true
		and ("rift pickaxe"):find(pattern, 1, true) ~= nil
	heartCard.Visible = (category == "All" or category == "Items") and text5=="Backpack" and hearts>0 and ("starheart"):find(pattern,1,true)~=nil
	heartCaption.Text = "Starheart ×"..hearts
	if axeCard.Visible then axePreview() end
	local blooms=LocalPlayer:GetAttribute("Sunblooms") or 0
	bloomCard.Visible=text5=="Backpack" and (category=="All" or category=="Items") and blooms>0 and ("sunbloom"):find(pattern,1,true)~=nil
	bloomCaption.Text="Sunbloom ×"..blooms
	local hasFruit = false
	for i, crop in farm.Crops do
		local n = LocalPlayer:GetAttribute("Fruit"..i) or 0
		local visible = n > 0 and text5 == "Backpack" and (category == "All" or category == "Fruit")
			and crop.Fruit:lower():find(pattern, 1, true) ~= nil
		if visible then
			if not fruitCards[i] then fruitCards[i] = fruitCard(i, crop) end
			fruitCards[i].show(n)
			hasFruit = true
		end
		if fruitCards[i] then fruitCards[i].card.Visible = visible end
	end
	text4.Visible = #list == 0 and not axeCard.Visible and not heartCard.Visible and not bloomCard.Visible and not hasFruit
	for key, tab in tabs do
		tab.BackgroundColor3 = if category == key then Color3.fromRGB(28,139,220) else Color3.fromRGB(8,14,30)
	end
	if category == "Fruit" then
		text3.Text = ("Fruit   %d/%d"):format(LocalPlayer:GetAttribute("FarmCount") or 0,farm.Capacity)
		text4.Text = if pattern~="" then "No matches." else "Visit Farm and throw your spear at a tree!"
	elseif category == "Tools" or category == "Items" then
		text3.Text = category
		text4.Text = if pattern ~= "" then "No matches." elseif category == "Tools"
			then (if pinned then "Pickaxe on hotbar" else "Get a pickaxe at the Void Shop.")
			else "Sunblooms from gold trees   •   Starhearts from the Void"
	elseif pattern ~= "" and count > 0 then
		text4.Text = "No matching animals."
	elseif text5 ~= "Backpack" then
		text4.Text = "No animals " .. string.lower(text5) .. "."
	else
		text4.Text = count2 == 0
			and #HotbarDrag.BarList > 0
			and "All your backpack animals are on your hotbar.\nDrag one here to put it away."
			or "Your backpack is empty."
	end

	queueThumbnails()
end

local debounce3 = false
onBarChanged = function()
	if debounce3 then return end
	debounce3 = true
	task.defer(function()
		debounce3 = false
		fn()
	end)
end
-- Inventory can open before the server has replicated all preview models.
task.spawn(function()
	local models = ReplicatedStorage:WaitForChild("FruitModels")
	models.DescendantAdded:Connect(function()
		if debounce and category == "Fruit" then onBarChanged() end
	end)
	if debounce then onBarChanged() end
end)
Assets.ChildAdded:Connect(function(model)
	if model.Name == "RiftPickaxePreview" and debounce then onBarChanged() end
end)
textBox:GetPropertyChangedSignal("Text"):Connect(function()
	scroller.CanvasPosition = Vector2.zero
	onBarChanged()
end)
HotbarDrag.BarChanged:Connect(onBarChanged)
LocalPlayer:GetAttributeChangedSignal("PlacedPets"):Connect(onBarChanged)
LocalPlayer:GetAttributeChangedSignal("RiftRefIncome"):Connect(onBarChanged)

for i in farm.Crops do LocalPlayer:GetAttributeChangedSignal("Fruit"..i):Connect(onBarChanged) end
local tween
local function cancelMotion()
	if tween then
		tween:Cancel()
		tween = nil
	end
end

local function openMenu()
	if debounce or LocalPlayer:GetAttribute("IsThrowing") == true then return end
	debounce = true
	MenuMotion.Opened("Animals")
	category = "All"
	text5 = "Backpack"
	textBox.Text = ""
	scroller.CanvasPosition = Vector2.zero
	fit()
	cancelMotion()
	instance.BackgroundTransparency = 0.38
	local target = instance.Position
	if not game:GetService("GuiService").ReducedMotionEnabled then instance.Position = target + UDim2.fromOffset(0, 14) end
	gui.Enabled = true
	instance.Active = true
	fn()
	tween = TweenService:Create(instance, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { Position = target, BackgroundTransparency = 0.25 })
	tween:Play()
	UIFeedback.Open()
end

local function onActivated()
	if not debounce then return end
	debounce = false
	hidePopup()
	textBox:ReleaseFocus()
	gui.Enabled = false
	for _, card in pairs(valuesByKey) do
		if card.mounted then unmount(card.vp) card.mounted = false end
	end
	instance.Active = false
	cancelMotion()
	MenuMotion.Closed("Animals")
	UIFeedback.Close()
end

guiObject3.Activated:Connect(onActivated)
guiObject.Activated:Connect(function()
	if scrollingFrame.Visible then
		hidePopup()
	elseif not flag and not HotbarDrag.IsDragging() then
		onActivated()
	end
end)
MenuMotion.Register("Animals", {
	gui = gui,
	close = onActivated,
	dismissible = false,
	canDismiss = function(): boolean return not flag and not flag2 end,
})
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or input.KeyCode ~= Enum.KeyCode.B or UserInputService:GetFocusedTextBox() then
		return
	end
	if debounce then
		onActivated()
	else
		openMenu()
	end
end)

fn2 = function(kind, ...)
	if flag then return end
	flag = true
	local success, result = pcall(PetInventory.InvokeServer, PetInventory, kind, ...)
	flag = false
	if not debounce then return end
	if not success or type(result) ~= "table" then
		NoticeBanner.Show("INVENTORY", "Couldn't reach the server. Try again.", "warn", 2)
		return
	end
	if result.busy then
		if kind == "Lock" then
			NoticeBanner.Show("INVENTORY", "One moment, tap again.", "info", 1.2)
		end
		return
	end
	local v = ...
	if kind == "Lock" and result.needConfirm then
		local value = valuesByKey[v]
		if value then showConfirm(v, value.name) end
		return
	end
	hidePopup()
	if not result.ok then
		NoticeBanner.Show("INVENTORY", result.msg or "Try again in a moment.", "warn", 2)
	elseif kind == "Lock" then
		local value = valuesByKey[v]
		if value then
			value.locked = result.locked == true
			value.lock.Visible = value.locked
		end
	elseif kind == "Equip" then
		onActivated()
		NoticeBanner.Show("INVENTORY", "Place it on your plot!", "info", 2)
	elseif kind == "PickUp" then
		NoticeBanner.Show("INVENTORY", "Back in your backpack.", "info", 2)
	elseif kind == "EquipBest" or kind == "UnequipAll" then
		if kind == "EquipBest" and (tonumber(result.placed) or 0) > 0 then
			UIFeedback.Play("PlaceBest")
		end
		if result.msg then NoticeBanner.Show("INVENTORY", result.msg, "info", 2) end
	end
	onBarChanged()
end

local flag3 = false
local function checkFull()
	local backpackCap = LocalPlayer:GetAttribute("BackpackCap")
	local petInventory = LocalPlayer:FindFirstChild("PetInventory")
	local len = if petInventory then #petInventory:GetChildren() else 0
	if type(backpackCap) ~= "number" or backpackCap <= 0 or backpackCap > len then
		flag3 = false
		return
	end
	if flag3 or LocalPlayer:GetAttribute("IsThrowing") == true then return end
	flag3 = true
	NoticeBanner.Show(
		("BACKPACK FULL  %d/%d"):format(len, backpackCap),
		"Sell animals to make room before your next throw",
		"warn",
		4
	)
end

LocalPlayer:GetAttributeChangedSignal("Sunblooms"):Connect(onBarChanged)
LocalPlayer:GetAttributeChangedSignal("Starhearts"):Connect(onBarChanged)
LocalPlayer:GetAttributeChangedSignal("RiftPickaxe"):Connect(onBarChanged)
heartCard.Activated:Connect(function()
	NoticeBanner.Show("STARHEART", "Visit Stille in Realm II. Select Starheart and choose your pet.", "info", 4)
end)
axeCard.Activated:Connect(function()
	if HotbarDrag.IsDragging() or HotbarDrag.Suppressed("@pickaxe") then
		return
	end
	if not LocalPlayer:GetAttribute("RealmPreview") then
		NoticeBanner.Show("RIFT PICKAXE", "Use this tool at the crystals in Realm II.", "info")
		return
	end
	local remote = ReplicatedStorage.Remotes:FindFirstChild("VoidRealm")
	if not remote then return end
	onActivated()
	if (LocalPlayer:GetAttribute("CarriedPetUid") or "") ~= "" then
		ReplicatedStorage.Remotes.CarryPet:FireServer(nil)
	end
	require(Shared.SpearHandlingBridge).BeforeCarry(function() remote:FireServer("EquipPickaxe") end)
end)
local connections = {}
local connections2 = {}
local function clearCards()
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	for _, connection in pairs(connections2) do
		connection:Disconnect()
	end
	table.clear(connections)
	table.clear(connections2)
	for k in pairs(valuesByKey) do
		removeCard(k)
	end
end
local function bindInventory(instance)
	clearCards()
	local function watch(child)
		connections2[child] = child:GetAttributeChangedSignal("Locked"):Connect(function()
			local value = valuesByKey[child.Name]
			if value then
				value.locked = child:GetAttribute("Locked") == true
				value.lock.Visible = value.locked
				if textBox.Text ~= "" then onBarChanged() end
			end
		end)
	end
	for _, child in ipairs(instance:GetChildren()) do
		watch(child)
	end
	table.insert(connections, instance.ChildAdded:Connect(function(child)
		watch(child)
		onBarChanged()
	end))
	table.insert(connections, instance.ChildRemoved:Connect(function(child)
		removeCard(child.Name)
		local connection = connections2[child]
		if connection then
			connection:Disconnect()
			connections2[child] = nil
		end
		checkFull()
		onBarChanged()
	end))
	onBarChanged()
end
LocalPlayer.ChildAdded:Connect(function(child)
	if child.Name == "PetInventory" then bindInventory(child) end
end)
LocalPlayer.ChildRemoved:Connect(function(child)
	if child.Name == "PetInventory" then
		local petInventory = LocalPlayer:FindFirstChild("PetInventory")
		if petInventory then
			bindInventory(petInventory)
		else
			clearCards()
			onBarChanged()
		end
	end
end)
local petInventory = LocalPlayer:FindFirstChild("PetInventory")
if petInventory then bindInventory(petInventory) end
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") == true then
		onActivated()
	else
		task.delay(1.5, checkFull)
	end
end)

local object3 = new("BindableFunction", { Name = "AnimalsApi" }, script)
function object3.OnInvoke(kind: string)
	if kind == "Toggle" then
		if debounce then
			onActivated()
		else
			openMenu()
		end
	elseif kind == "Fruit" then
		openMenu()
		text5,category="Backpack","Fruit"
		scroller.CanvasPosition=Vector2.zero
		fn()
	elseif kind == "Open" then
		openMenu()
	elseif kind == "Close" then
		onActivated()
	end

	return debounce
end