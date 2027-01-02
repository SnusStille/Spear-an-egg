local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local HudStyle = require(Shared:WaitForChild("HudStyle"))
local new = HudStyle.new
local Assets = ReplicatedStorage:WaitForChild("Assets")
local CarryPet = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CarryPet")

local HotbarDrag = require(script.Parent:WaitForChild("HotbarDrag"))
local PetInventory = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("PetInventory")

local LocalPlayer = Players.LocalPlayer

local texts = { "2", "3", "4", "5", "6", "7", "8", "9", "0" }
local SpearHandlingBridge = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SpearHandlingBridge"))
local SpearHandlingConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SpearHandlingConfig"))

task.spawn(function()
	for _ = 1, 20 do
		local success = pcall(function()
			game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
		end)
		if success then
			break
		end
		task.wait(0.5)
	end
end)

local color = Color3.fromRGB(16, 23, 23)

local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local MutationConfig = require(Shared:WaitForChild("MutationConfig"))
local ViewportModelCache = require(Shared:WaitForChild("ViewportModelCache"))
local VisualMutation = require(Shared:WaitForChild("VisualMutation"))
local color2 = Color3.fromRGB(196, 255, 193)
local black = Color3.fromRGB(0, 0, 0)

local instance = new("ScreenGui", {
	Name = "QuickInventory",
	ResetOnSpawn = false,
	DisplayOrder = 3,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local object = new("Frame", {
	Name = "Holder",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -8),
	Size = UDim2.fromOffset(78, 82),
	BackgroundTransparency = 1,
}, instance)
local object2 = new("UIScale", {}, object)
local instance2 = new("ScrollingFrame", {
	Name = "Bar",
	Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingEnabled = false,
	CanvasSize = UDim2.new(), ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
	ClipsDescendants = true,
}, object)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 4),
	SortOrder = Enum.SortOrder.LayoutOrder,
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
}, instance2)
new("UIPadding", {
	PaddingTop = UDim.new(0, 2),
	PaddingLeft = UDim.new(0, 2),
	PaddingRight = UDim.new(0, 2),
	PaddingBottom = UDim.new(0, 2),
}, instance2)

local function mountThumbnail(parent, childName: string, childName2: string?): boolean
	local pets = Assets:FindFirstChild("Pets")
	local model = if childName=="@pickaxe" then Assets:FindFirstChild("RiftPickaxePreview") else pets and pets:FindFirstChild(childName)
	if not model or not model:IsA("Model") then return false end
	parent:ClearAllChildren()

	local clone = ViewportModelCache.Clone(model)
	local _, size = clone:GetBoundingBox()
	local max = math.max(size.X, size.Y, size.Z)
	if max > 0 and max < 4 then
		pcall(function() clone:ScaleTo(clone:GetScale() * (6 / max)) end)
	end
	local cframe, size2 = clone:GetBoundingBox()
	clone:PivotTo(clone:GetPivot() - cframe.Position)
	clone.Parent = parent
	if childName == "@pickaxe" then
		clone:PivotTo(CFrame.Angles(0, 0, -0.55))
		local center, bounds = clone:GetBoundingBox()
		clone:PivotTo(clone:GetPivot() - center.Position)
		parent.CurrentCamera =
			new("Camera", { FieldOfView = 35, CFrame = CFrame.lookAt(Vector3.new(.23,.1,1).Unit * math.max(bounds.X,bounds.Y,bounds.Z)*1.94, Vector3.zero) }, parent)
		return true
	end

	local petInventory = childName2 and Players.LocalPlayer:FindFirstChild("PetInventory")
	local child = petInventory and petInventory:FindFirstChild(childName2)
	VisualMutation.ApplyAsync(clone, childName, child and child:GetAttribute("Visual"))

	local currentCamera = new("Camera", { FieldOfView = 30 }, parent)
	parent.CurrentCamera = currentCamera
	local halfMagnitude = size2.Magnitude / 2
	local v = halfMagnitude / math.tan(math.rad(currentCamera.FieldOfView / 2)) * 0.7
	local lookVector = (CFrame.Angles(0, math.rad(215), 0) * CFrame.Angles(math.rad(-12), 0, 0)).LookVector
	currentCamera.CFrame = CFrame.lookAt(-lookVector * v, Vector3.new(0, -size2.Y * 0.04, 0))
	ViewportModelCache.Guard(parent, clone, childName, false, size2.Magnitude)
	return true
end

local function slotText(
	body,
	name: string,
	text: string,
	textColor: Color3,
	textSize: number,
	position: UDim2,
	size: UDim2,
	textXAlignment
)
	local object = new("TextLabel", {
		Name = name, Text = text, Font = HudStyle.FONT, TextColor3 = textColor,
		TextSize = textSize, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = textXAlignment, BackgroundTransparency = 1,
		Position = position, Size = size,
		ZIndex = 4,
	}, body)
	HudStyle.stroke(object, 1.35, HudStyle.INK, false, 0.12)
	return object
end

local function slotBase(name: string)
	local object = new("Frame", { Name = name, Size = UDim2.fromOffset(78, 78), BackgroundTransparency = 1 }, nil)
	local object3 = new("UIScale", {}, object)
	local guiObject = new("Frame", {
		Name = "Body",
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = color,
		BackgroundTransparency = 0.28,
		BorderSizePixel = 0,
	}, object)
	HudStyle.corner(guiObject, 10)
	local object4 = new("UIStroke", {
		Thickness = 1.4,
		Color = black, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, guiObject)
	local instance = new("TextButton", {
		Name = "Button", Text = "", BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		AutoButtonColor = false,
		ZIndex = 6,
	}, guiObject)
	instance:SetAttribute("NoUIFeedback", true)
	instance.MouseEnter:Connect(function()
		if
			UserInputService:GetLastInputType() == Enum.UserInputType.MouseMovement
			and not HotbarDrag.IsDragging()
			and guiObject.BackgroundTransparency == 0.28
		then
			guiObject.BackgroundTransparency = 0.2
		end
	end)
	instance.MouseLeave:Connect(function()
		if guiObject.BackgroundTransparency == 0.2 then guiObject.BackgroundTransparency = 0.28 end
	end)
	return object, object3, guiObject, object4, instance
end

local function keyLabel(body, text: string)
	return slotText(
		body,
		"Number",
		text,
		Color3.new(1, 1, 1),
		15,
		UDim2.fromOffset(6, 3),
		UDim2.fromOffset(13, 17),
		Enum.TextXAlignment.Left
	)
end

local function makeSlot(uid: string, petId: string, t: number)
	local frame, pop, body, stroke, button = slotBase("Slot_" .. uid)
	local petInventory = LocalPlayer:FindFirstChild("PetInventory")
	local child = petInventory and petInventory:FindFirstChild(uid)
	local size = child and child:GetAttribute("Size")
	local visual = child and child:GetAttribute("Visual")
	local list = {}
	if type(size) == "string" and size ~= "Normal" then table.insert(list, size) end
	if type(visual) == "string" and visual ~= "Normal" then
		table.insert(list, MutationConfig.VisualName(visual))
	end
	local flag = #list > 0
	local flag2 = #list > 1
	local vp = new("ViewportFrame", {
		Name = "Thumb", BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.04, 0.19),
		Size = UDim2.fromScale(0.92, if flag2 then 0.55 elseif flag then 0.64 else 0.78), Ambient = Color3.fromRGB(206, 206, 206),
		LightColor = Color3.fromRGB(252, 250, 239),
		LightDirection = Vector3.new(-0.5, -1, -0.7),
		ZIndex = 2,
	}, body)
	local instanceDisplayMoneyPerSecond = if uid=="@pickaxe" then 0 else PetConfig.GetInstanceDisplayMoneyPerSecond(
		PetConfig.Get(petId),
		size,
		visual,
		nil,
		child and child:GetAttribute("Bonus")
	)
	if child then instanceDisplayMoneyPerSecond = child:GetAttribute("Income") or instanceDisplayMoneyPerSecond end
	local income = slotText(
		body,
		"Income",
		if instanceDisplayMoneyPerSecond > 0 then "$" .. NumberFormat.Abbreviate(instanceDisplayMoneyPerSecond) .. (game:GetService("UserInputService").TouchEnabled and workspace.CurrentCamera.ViewportSize.Y < 500 and "" or "/s") else "",
		Color3.fromRGB(172, 246, 135),
		15,
		UDim2.fromOffset(19, 3),
		UDim2.new(1, -24, 0, 17),
		Enum.TextXAlignment.Right
	)
	if uid=="@pickaxe" then income.Text="TOOL" end
	income.TextScaled = true
	income.TextTruncate = Enum.TextTruncate.None
	new("UITextSizeConstraint", { MinTextSize = 7, MaxTextSize = 15 }, income)
	if flag then
		local yOffset = if flag2 then 24 else 14
		local mutation = slotText(
			body,
			"Mutation",
			string.upper(table.concat(list, "\n")),
			Color3.fromRGB(255, 222, 135),
			11,
			UDim2.new(0, 3, 1, -yOffset - 1),
			UDim2.new(1, -6, 0, yOffset),
			Enum.TextXAlignment.Center
		)
		mutation.TextTruncate = Enum.TextTruncate.None
		mutation.TextScaled = true
		new("UITextSizeConstraint", { MinTextSize = 4, MaxTextSize = 11 }, mutation)
	end
	return {
		uid = uid, petId = petId, t = t, frame = frame, body = body, stroke = stroke, pop = pop,
		number = keyLabel(body, ""), income = income, vp = vp, mounted = false, button = button,
	}
end

local slotsByName = {}
local slots = {}
local nameSet = {}

local function updateBonuses()
	local petInventory = LocalPlayer:FindFirstChild("PetInventory")
	for childName, slot in pairs(slotsByName) do
		if slot.petId and slot.petId~="@pickaxe" and PetConfig.Get(slot.petId) then
			local child = petInventory and petInventory:FindFirstChild(childName)
			local instanceDisplayMoneyPerSecond = PetConfig.GetInstanceDisplayMoneyPerSecond(
				PetConfig.Get(slot.petId),
				nil,
				nil,
				nil,
				child and child:GetAttribute("Bonus"),
				nil
			)
			if child then instanceDisplayMoneyPerSecond = child:GetAttribute("Income") or instanceDisplayMoneyPerSecond end
			local text
			if instanceDisplayMoneyPerSecond > 0 then
				text = "$" .. NumberFormat.Abbreviate(instanceDisplayMoneyPerSecond) .. "/s"
			else
				text = ""
			end
			if workspace.CurrentCamera.ViewportSize.Y < 560 then
				text = string.gsub(text, "/s$", "")
			end
			slot.income.Text = text
		end
	end
end
LocalPlayer:GetAttributeChangedSignal("RiftRefIncome"):Connect(updateBonuses)
LocalPlayer:GetAttributeChangedSignal("Sunblooms"):Connect(function() task.defer(updateBonuses) end)
local lastTime = 0

local function carried()
	local carriedPetUid = LocalPlayer:GetAttribute("CarriedPetUid")
	return if type(carriedPetUid) == "string" then carriedPetUid else ""
end

local function hidden(): boolean
	return LocalPlayer:GetAttribute("InThrowCinematic") == true or LocalPlayer:GetAttribute("IsThrowing") == true
end

local spearSlot
local function spearShown(): boolean
	local character = LocalPlayer.Character
	return character ~= nil and character:FindFirstChild("EquippedSpear") ~= nil
end
local function buildSpearSlot()
	local frame, pop, body, stroke, button = slotBase("SpearSlot")
	frame.LayoutOrder = 0
	local art = new("ImageLabel", {
		Name = "Art", BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.55), Size = UDim2.fromScale(0.93, 0.86),
		ScaleType = Enum.ScaleType.Fit,
		Image = "",
		ZIndex = 2,
	}, body)
	keyLabel(body, "1")
	frame.Parent = instance2
	return { frame = frame, body = body, stroke = stroke, pop = pop, art = art, button = button }
end

local function refreshSpearSlot()
	local currentSpearSlot = spearSlot
	if not currentSpearSlot then return end
	local character = LocalPlayer.Character
	local spearId = character and character:GetAttribute("SpearId")
	if type(spearId) ~= "string" then spearId = LocalPlayer:GetAttribute("EquippedSpearId") end
	currentSpearSlot.art.Image = type(spearId) == "string" and SpearHandlingConfig.Icons[spearId] or ""
	local supported = SpearHandlingBridge.Supported()
	currentSpearSlot.art.ImageTransparency = if supported then 0 else 0.5
	local isOut = SpearHandlingBridge.IsOut()
	currentSpearSlot.stroke.Color = if isOut then color2 else black
	currentSpearSlot.stroke.Thickness = if isOut then 2 else 1.4
	currentSpearSlot.stroke.Transparency = if isOut then 0 else 0.45
	currentSpearSlot.body.BackgroundTransparency = if isOut then 0.12 else 0.28
	currentSpearSlot.frame.Visible = spearShown()
end

local function pressSpear()
	if hidden() or not spearSlot then
		return
	end
	local currentSpearSlot = spearSlot
	if SpearHandlingBridge.Toggle() then
		currentSpearSlot.pop.Scale = 0.97
		HudStyle.tween(currentSpearSlot.pop, 0.08, { Scale = 1 })
	end
end

local guiObject = new("Frame", {
	Name = "DropSlot",
	Size = UDim2.fromOffset(78, 78),
	BackgroundTransparency = 1,
	LayoutOrder = 998,
	Visible = false,
}, instance2)
local object3 = new("Frame", {
	Name = "Body",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(40, 44, 64),
	BackgroundTransparency = 0.55,
}, guiObject)
HudStyle.corner(object3, 12)
local object4 = new("UIStroke", {
	Thickness = 2.5,
	Color = Color3.new(1, 1, 1),
	Transparency = 0.55,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	LineJoinMode = Enum.LineJoinMode.Round,
}, object3)
HudStyle.Text(object3, {
	text = "+",
	size = 30,
	ramp = HudStyle.Ramps.White,
	strokeT = 2,
	shadow = 0,
	position = UDim2.fromScale(0.5, 0.5),
	sizeU = UDim2.fromScale(1, 1),
	anchor = Vector2.new(0.5, 0.5),
	name = "Plus",
	z = 4,
})
local v = false
local v2

local TouchLayout = require(Shared:WaitForChild("TouchLayout"))

local function touchSpan(absoluteSize: Vector2)
	local maxX, x = 12, absoluteSize.X - 12
	local parent = instance.Parent
	local currencyHUD = parent and parent:FindFirstChild("CurrencyHUD")
	local currencyHUDRoot = currencyHUD and currencyHUD:FindFirstChild("Root")
	if currencyHUDRoot then
		for _, childName in ipairs({ "MoneyChip", "PowerChip" }) do
			local guiObject = currencyHUDRoot:FindFirstChild(childName)
			if guiObject and guiObject:IsA("GuiObject") and guiObject.AbsoluteSize.X > 0 then
				maxX = math.max(maxX, guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X + 10)
			end
		end
	end
	local touchGui = parent and parent:FindFirstChild("TouchGui")
	local jumpButton = touchGui and touchGui:FindFirstChild("JumpButton", true)
	local v
	if jumpButton and jumpButton:IsA("GuiObject") and jumpButton.AbsoluteSize.X > 0 then
		v = math.min(x, jumpButton.AbsolutePosition.X - 8)
	else
		v = math.min(x, absoluteSize.X - 103)
	end

	return maxX, v
end
local function fit()
	local absoluteSize = instance.AbsoluteSize
	if absoluteSize.Y <= 0 then return end

	local away = instance:GetAttribute("Away") == true

	local v = if absoluteSize.X < 1000 then 0.93 else 0.76
	local scale = math.min(1.12, absoluteSize.X * v / 820, math.max(0.48, absoluteSize.Y / 700))
	local sum = math.min(#slots, 9) + 1 + (if spearShown() then 1 else 0) + (guiObject.Visible and 1 or 0)
	local xOffset = sum * 82
	scale = math.min(scale, absoluteSize.X * v / xOffset)
	local isTouch = TouchLayout.IsTouch()
	local v3 = if isTouch then 20 else 8

	if isTouch then
		local maxX, v4 = touchSpan(absoluteSize)
		local span = v4 - maxX
		if span < sum * 34 then
			-- Lift a crowded bar above the jump button on narrow touch displays.
			v3 = math.min(125, math.floor(absoluteSize.Y * 0.28))
			maxX, v4 = 6, absoluteSize.X - 6
		end
		scale = math.min(scale * 1.18, (v4 - maxX) / xOffset)
		local product = xOffset * scale
		local halfX = math.clamp(absoluteSize.X / 2, maxX + product / 2, math.max(maxX + product / 2, v4 - product / 2))
		if not away then object.Position = UDim2.new(0, math.floor(halfX + 0.5), 1, -v3) end
	elseif not away then
		object.Position = UDim2.new(0.5, 0, 1, -v3)
	end
	object2.Scale = scale
	object.Size = UDim2.fromOffset(xOffset, 82)
	instance2.Position = UDim2.fromOffset(0, 0)
	instance:SetAttribute("BackpackWidth", math.floor(scale * 820 + 0.5))
	instance:SetAttribute("BackpackClearance", math.ceil(scale * 82 + v3 + 8))
end
instance:GetAttributeChangedSignal("Away"):Connect(function()
	if instance:GetAttribute("Away") ~= true then
		task.delay(0.22, function()
			if instance:GetAttribute("Away") ~= true then fit() end
		end)
	end
end)
task.spawn(function()
	while true do
		task.wait(1)
		if TouchLayout.IsTouch() then pcall(fit) end
	end
end)

local function dropSlotFrame(slot)
	slot.frame:Destroy()
end

local function refreshSelection()
	local carried2 = carried()
	for k, slot in pairs(slotsByName) do
		if slot.frame.Visible then
			local flag = if k=="@pickaxe" then LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Rift Pickaxe")~=nil else k == carried2
			slot.stroke.Color = if flag then color2 else black
			slot.stroke.Thickness = if flag then 2 else 1.4
			slot.stroke.Transparency = if flag then 0 else 0.45
			slot.body.BackgroundTransparency = if flag then 0.12 else 0.28
		end
	end
end

local function refreshPlaced()
	local set = {}
	local placedPets = LocalPlayer:GetAttribute("PlacedPets")
	if type(placedPets) == "string" and placedPets ~= "" then
		for _, key in ipairs(string.split(placedPets, ",")) do
			set[key] = true
		end
	end
	for k, slot in pairs(slotsByName) do
		local flag = set[k] == true
		if slot.number.TextTransparency == 0 then
			slot.vp.ImageTransparency = if flag then 0.55 else 0
		end
		local placedTag = slot.body:FindFirstChild("PlacedTag")
		if flag and not placedTag then
			local text = HudStyle.Text(slot.body, {
				text = "ON PLOT",
				size = 11,
				ramp = HudStyle.Ramps.Green,
				strokeT = 2,
				shadow = 0,
				position = UDim2.new(0.5, 0, 0.62, 0),
				sizeU = UDim2.new(1.1, 0, 0, 13),
				anchor = Vector2.new(0.5, 0.5),
				name = "PlacedTag",
				z = 5,
			})
			text.Rotation = -8
		elseif not flag and placedTag then
			placedTag:Destroy()
		end
	end
end

local function playPop(slot)
	if not slot.frame.Visible then return end
	slot.pop.Scale = 0.96
	HudStyle.tween(slot.pop, 0.1, { Scale = 1 })
end

local function flushPops()
	if hidden() or not instance.Enabled then
		return
	end
	for k in pairs(nameSet) do
		local slot = slotsByName[k]
		if slot then
			playPop(slot)
		end
	end

	table.clear(nameSet)
end

local function unmount(state)
	if state.mounted then
		state.vp:ClearAllChildren()
		state.vp.CurrentCamera = nil
		state.mounted = false
	end
end
local function mountVisible()
	for i, slot in ipairs(slots) do
		if i <= 9 then
			if not slot.mounted then
				local success, result = pcall(mountThumbnail, slot.vp, slot.petId, slot.uid)
				slot.mounted = success and result or false
			end
		else
			unmount(slot)
		end
	end
end

local function relayout()
	table.clear(slots)
	local set = {}
	local placedPets = LocalPlayer:GetAttribute("PlacedPets")
	if type(placedPets) == "string" and placedPets ~= "" then
		for _, key in ipairs(string.split(placedPets, ",")) do
			set[key] = true
		end
	end
	for k, slot in pairs(slotsByName) do
		local visible = not set[k] and (k~="@pickaxe" or v2~=nil or LocalPlayer:GetAttribute("HotbarCustom")==true)
		slot.frame.Visible = visible
		if visible then
			table.insert(slots, slot)
		else
			unmount(slot)
		end
	end
	table.sort(slots, function(a, b): boolean
		if a.t ~= b.t then return a.t > b.t end
		return a.uid < b.uid
	end)

	local list = v2
	if not list and LocalPlayer:GetAttribute("HotbarCustom") == true then
		local hotbar = LocalPlayer:GetAttribute("Hotbar")
		list = if type(hotbar) == "string" and hotbar ~= "" then string.split(hotbar, ",") else {}
	end
	if list then
		local slots2 = {}
		local set2 = {}
		for _, item in ipairs(list) do
			local slot = slotsByName[item]
			if slot and not set[item] and not set2[item] and #slots2 < 9 then
				set2[item] = true
				table.insert(slots2, slot)
			end
		end
		for _, slot in ipairs(slots) do
			if not set2[slot.uid] then
				slot.frame.Visible = false
				unmount(slot)
			end
		end

		table.clear(slots)
		for _, slot in ipairs(slots2) do
			slot.frame.Visible = true
			table.insert(slots, slot)
		end
	end
	for layoutOrder, slot in ipairs(slots) do
		slot.frame.LayoutOrder = layoutOrder
		slot.number.Text = texts[layoutOrder] or ""
		if layoutOrder > 9 then slot.frame.Visible = false end
	end
	guiObject.Visible = v and #slots < 9
	instance.Enabled = not hidden()
	fit()
	mountVisible()
	local barList = {}
	for i, slot in ipairs(slots) do
		if i <= 9 then table.insert(barList, slot.uid) end
	end
	HotbarDrag.SetBarList(barList)
end
instance2:GetPropertyChangedSignal("CanvasPosition"):Connect(mountVisible)

local debounce = false
local function queueRefresh()
	if debounce then return end
	debounce = true
	task.defer(function()
		debounce = false
		relayout()
		refreshSelection()
		refreshPlaced()
		flushPops()
	end)
end

LocalPlayer:GetAttributeChangedSignal("PlacedPets"):Connect(function()
	refreshPlaced()
	relayout()
end)

local function select(p)
	if hidden() or HotbarDrag.IsDragging() or HotbarDrag.Suppressed(p.uid) then
		return
	end
	if p.uid == "@pickaxe" then
		if not LocalPlayer:GetAttribute("RealmPreview") then
			require(Shared.NoticeBanner).Show("RIFT PICKAXE", "Use the pickaxe in Realm II.", "info")
			return
		end
		local remote = ReplicatedStorage.Remotes:FindFirstChild("VoidRealm")
		if not remote then
			return
		end
		if carried() ~= "" then
			CarryPet:FireServer(nil)
		end
		SpearHandlingBridge.BeforeCarry(function()
			remote:FireServer("EquipPickaxe")
		end)
		return
	end
 if carried() == p.uid then
		CarryPet:FireServer(nil)
	else
		local uid = p.uid
		SpearHandlingBridge.BeforeCarry(function() CarryPet:FireServer(uid) end)
	end
	p.pop.Scale = 0.97
	HudStyle.tween(p.pop, 0.1, { Scale = 1 })
end

local function addValue(stringValue, flag: boolean)
	if not stringValue:IsA("StringValue") or slotsByName[stringValue.Name] then return end
	local t = stringValue:GetAttribute("T")
	local slot = makeSlot(stringValue.Name, stringValue.Value, if type(t) == "number" then t else math.huge)
	slot.button.Activated:Connect(function() select(slot) end)
	HotbarDrag.Track(slot.button, {
		uid = stringValue.Name, kind = "hotbar", origin = slot.body,
		thumb = function() return if slot.mounted then slot.vp else nil end,
		dim = function(flag)
			slot.vp.ImageTransparency = if flag then 0.62 else 0
			slot.body.BackgroundTransparency = if flag then 0.66 else 0.28
			slot.number.TextTransparency = if flag then 0.6 else 0
		end,
	})
	slot.frame.Parent = instance2
	slotsByName[stringValue.Name] = slot
	if flag then nameSet[stringValue.Name] = true end
	queueRefresh()
end

local function removeValue(child)
	local slot = slotsByName[child.Name]
	if not slot then return end
	slotsByName[child.Name] = nil
	nameSet[child.Name] = nil
	dropSlotFrame(slot)
	queueRefresh()
end

-- Local proxy only. It never enters PetInventory or any sell/plot paths.
local toolSlot = Instance.new("StringValue")
toolSlot.Name, toolSlot.Value = "@pickaxe", "@pickaxe"
toolSlot:SetAttribute("T", 0)
local function syncTool()
	if LocalPlayer:GetAttribute("RiftPickaxe") == true then
		addValue(toolSlot, false)
	elseif slotsByName["@pickaxe"] then
		removeValue(toolSlot)
	end
end
LocalPlayer:GetAttributeChangedSignal("RiftPickaxe"):Connect(syncTool)
local connections = {}
local function bindInventory(instance)
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
	for _, slot in pairs(slotsByName) do
		dropSlotFrame(slot)
	end
	table.clear(slotsByName)
	syncTool()
	table.clear(nameSet)
	lastTime = os.clock()
	for _, child in ipairs(instance:GetChildren()) do
		addValue(child, false)
	end
	table.insert(connections, instance.ChildAdded:Connect(function(child)
		addValue(child, os.clock() - lastTime > 1.5)
	end))
	table.insert(connections, instance.ChildRemoved:Connect(removeValue))
	relayout()
	refreshSelection()
end

local function refreshVisible()
	instance.Enabled = not hidden()
	if instance.Enabled then
		fit()
		task.defer(function()
			refreshSelection()
			flushPops()
		end)
	end
end
LocalPlayer:GetAttributeChangedSignal("InThrowCinematic"):Connect(refreshVisible)
LocalPlayer:GetAttributeChangedSignal("Hotbar"):Connect(queueRefresh)
LocalPlayer:GetAttributeChangedSignal("HotbarCustom"):Connect(queueRefresh)

local v3
local debounce2 = false
local function pumpSend()
	if debounce2 then return end
	debounce2 = true
	task.spawn(function()
		while v3 do
			local v = v3
			v3 = nil
			local success, result = pcall(function()
				return PetInventory:InvokeServer("SetHotbar", v)
			end)
			if success and type(result) == "table" and result.busy then
				v3 = v3 or v
				task.wait(0.06)
			end
		end
		debounce2 = false
		v2 = nil
		queueRefresh()
	end)
end
local guiObject2
local function bagOverlay(visible: boolean)
	local animalsGui = LocalPlayer.PlayerGui:FindFirstChild("AnimalsGui")
	local window = animalsGui and animalsGui:FindFirstChild("Window", true)
	if visible and window and not guiObject2 then
		local object = new("Frame", {
			Name = "DropToBackpack",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color2,
			BackgroundTransparency = 0.92,
			BorderSizePixel = 0,
			ZIndex = 40,
		}, window)
		HudStyle.corner(object, 14)
		new(
			"UIStroke",
			{ Thickness = 2, Color = color2, Transparency = 0.25, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
			object
		)
		guiObject2 = object
	end
	if guiObject2 then guiObject2.Visible = visible end
end

local value

local flag = false
local flag2 = false
local function animalsApi(p: string)
	local animalsInventoryController = script.Parent:FindFirstChild("AnimalsInventoryController")
	local animalsApi2 = animalsInventoryController and animalsInventoryController:FindFirstChild("AnimalsApi")
	if animalsApi2 then task.spawn(function() pcall(function() animalsApi2:Invoke(p) end) end) end
end
-- Always the last tile. It is not a numbered slot or a drop target.
local bag = new("ImageButton", {
	Name = "Inventory", LayoutOrder = 999, Size = UDim2.fromOffset(78,78),
	BackgroundColor3 = Color3.fromRGB(17,21,39), BackgroundTransparency = 0.21,
	BorderSizePixel = 0, Image = "",
}, instance2)
HudStyle.corner(bag,12)
HudStyle.stroke(bag,2,Color3.fromRGB(192,225,255),false,0.28)
new("ImageLabel", {
	Name="Bag", Image="rbxasset://textures/ui/TopBar/inventoryOn.png",
	Position=UDim2.fromScale(0.19,0.19), Size=UDim2.fromScale(0.62,0.62),
	BackgroundTransparency=1, ScaleType=Enum.ScaleType.Fit,
}, bag)
bag.Activated:Connect(function()
	if not hidden() and not HotbarDrag.IsDragging() then animalsApi("Toggle") end
end)
local function bagOpen()
	local animalsGui = LocalPlayer.PlayerGui:FindFirstChild("AnimalsGui")
	return animalsGui ~= nil and animalsGui.Enabled
end
local function highlight(kind: string?, _: string?)
	refreshSelection()
	bagOverlay(kind == "bag")
	object4.Color = if kind == "+" then color2 else Color3.new(1, 1, 1)
	object4.Transparency = if kind == "+" then 0.05 else 0.55
	local slot = value and slotsByName[value]
	if slot then slot.body.BackgroundTransparency = 0.66 end
	local slot2 = kind and slotsByName[kind]
	if slot2 then
		slot2.stroke.Color = color2
		slot2.stroke.Thickness = 2
		slot2.stroke.Transparency = 0
		slot2.body.BackgroundTransparency = 0.12
	end
end

local function currentList()
	local uids = {}
	for i, slot in ipairs(slots) do
		if i <= 9 then table.insert(uids, slot.uid) end
	end
	return uids
end
HotbarDrag.Bind({
	getList = currentList,
	slotBody = function(key: string)
		local slot = slotsByName[key]
		return if slot and slot.frame.Visible then slot.body else nil
	end,
	placeholder = function() return if guiObject.Visible then object3 else nil end,
	setDragging = function(flag3: boolean, flag4: boolean, value2: string?)
		v = flag3
		value = if flag3 then value2 else nil
		if flag3 then
			flag2 = false
			if not flag4 and not bagOpen() and LocalPlayer:GetAttribute("IsThrowing") ~= true then
				flag = true
				animalsApi("Open")
			end
		else
			bagOverlay(false)

			if flag then
				flag = false
				if not flag2 then animalsApi("Close") end
			end
		end
		relayout()
		refreshSelection()
		refreshPlaced()
	end,
	highlight = highlight,
	commit = function(list, key: string)
		if value and not table.find(list, value) then flag2 = true end
		v2 = list
		relayout()
		refreshSelection()
		refreshPlaced()
		local slot = slotsByName[key]
		if slot and slot.frame.Visible then
			slot.pop.Scale = 0.97
			HudStyle.tween(slot.pop, 0.08, { Scale = 1 })
		end
		v3 = list
		pumpSend()
	end,
	eligible = function(key: string): boolean
		if not slotsByName[key] then return false end
		local placedPets = LocalPlayer:GetAttribute("PlacedPets")
		return not (type(placedPets) == "string" and table.find(string.split(placedPets, ","), key))
	end,
	hidden = hidden,
})

task.spawn(function()
	local animalsGui = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("AnimalsGui", 60)
	if not animalsGui then return end
	local function sync()
		instance.DisplayOrder = if animalsGui.Enabled then 10 else 3
	end
	animalsGui:GetPropertyChangedSignal("Enabled"):Connect(sync)
	sync()
end)
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(refreshVisible)
LocalPlayer:GetAttributeChangedSignal("CarriedPetUid"):Connect(refreshSelection)
instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

local list = {
	Enum.KeyCode.One,
	Enum.KeyCode.Two,
	Enum.KeyCode.Three,
	Enum.KeyCode.Four,
	Enum.KeyCode.Five,
	Enum.KeyCode.Six,
	Enum.KeyCode.Seven,
	Enum.KeyCode.Eight,
	Enum.KeyCode.Nine,
	Enum.KeyCode.Zero,
}
local list2 = {
	Enum.KeyCode.KeypadOne,
	Enum.KeyCode.KeypadTwo,
	Enum.KeyCode.KeypadThree,
	Enum.KeyCode.KeypadFour,
	Enum.KeyCode.KeypadFive,
	Enum.KeyCode.KeypadSix,
	Enum.KeyCode.KeypadSeven,
	Enum.KeyCode.KeypadEight,
	Enum.KeyCode.KeypadNine,
	Enum.KeyCode.KeypadZero,
}
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	local index = table.find(list, input.KeyCode) or table.find(list2, input.KeyCode)
	if not index or not instance.Enabled then return end
	if index == 1 then
		pressSpear()
		return
	end
	index -= 1
	if index <= 9 and slots[index] then select(slots[index]) end
end)

local PadKit = require(Shared:WaitForChild("PadKit"))
PadKit.Action("hotbar", function(x: number): boolean
	if hidden() or not instance.Enabled or HotbarDrag.IsDragging() then
		return false
	end
	local len = math.min(9, #slots)
	local v = 0
	local character = LocalPlayer.Character
	if carried() ~= "" then
		for i = 1, len do
			if slots[i].uid == carried() then
				v = i + 1
			end
		end
	elseif spearShown() and character and SpearHandlingBridge.IsOut and SpearHandlingBridge.IsOut() then
		v = 1
	end
	local v4 = len + 1
	local v5 = v
	repeat
		v5 = (v5 + x) % (v4 + 1)
	until v5 ~= 1 or spearShown()
	if v5 == v then
		return false
	elseif v5 == 1 then
		if carried() ~= "" then
			CarryPet:FireServer(nil)
			task.wait(0.12)
		end
		pressSpear()
	elseif v5 >= 2 then
		select(slots[v5 - 1])
	elseif v == 1 then
		pressSpear()
	elseif v >= 2 then
		select(slots[v - 1])
	end
	return true
end)
PadKit.Action("putAway", function(): boolean
	if carried() ~= "" then
		CarryPet:FireServer(nil)
		return true
	end
	return false
end)

LocalPlayer.ChildAdded:Connect(function(child)
	if child.Name == "PetInventory" then bindInventory(child) end
end)
LocalPlayer.ChildRemoved:Connect(function(child)
	if child.Name == "PetInventory" then
		for _, slot in pairs(slotsByName) do
			dropSlotFrame(slot)
		end
		table.clear(slotsByName)
		relayout()
	end
end)
local petInventory = LocalPlayer:FindFirstChild("PetInventory")
if petInventory then bindInventory(petInventory) end

spearSlot = buildSpearSlot()
spearSlot.button.Activated:Connect(pressSpear)
SpearHandlingBridge.Changed:Connect(refreshSpearSlot)
local connections2 = {}
local function bindChar(character)
	for _, connection in ipairs(connections2) do
		connection:Disconnect()
	end
	table.clear(connections2)
	table.insert(connections2, character:GetAttributeChangedSignal("SpearId"):Connect(function()
		refreshSpearSlot()
		refreshVisible()
	end))
	table.insert(connections2, character.ChildAdded:Connect(function(child)
		if child.Name=="Rift Pickaxe" then task.defer(refreshSelection) end
		if child.Name == "EquippedSpear" then
			refreshSpearSlot()
			refreshVisible()
			fit()
		end
	end))
	table.insert(connections2, character.ChildRemoved:Connect(function(child)
		if child.Name=="Rift Pickaxe" then task.defer(refreshSelection) end
		if child.Name == "EquippedSpear" then
			task.defer(function()
				refreshSpearSlot()
				refreshVisible()
			end)
		end
	end))
	task.defer(function()
		refreshSpearSlot()
		refreshVisible()
	end)
end
LocalPlayer.CharacterAdded:Connect(bindChar)
if LocalPlayer.Character then bindChar(LocalPlayer.Character) end
LocalPlayer:GetAttributeChangedSignal("EquippedSpearId"):Connect(refreshSpearSlot)

instance.Enabled = false
instance.Parent = LocalPlayer:WaitForChild("PlayerGui")
fit()
refreshVisible()