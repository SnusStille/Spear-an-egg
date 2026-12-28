local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local PlotRoam = require(Shared:WaitForChild("PlotRoam"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local MutationConfig = require(Shared:WaitForChild("MutationConfig"))
local PetInventory = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("PetInventory")
local Assets = ReplicatedStorage:WaitForChild("Assets")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local new = UIKit.new
local INK = UIKit.INK
local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
local C = UIKit.C
local color = Color3.fromRGB(150, 255, 90)
local function rgb(red: number, green: number, blue: number): Color3
	return Color3.fromRGB(red, green, blue)
end

local Green = C.Green
local colors = { rgb(255, 204, 84), rgb(222, 128, 18) }
local Red = C.Red
local Grey = C.Grey

local function abbr(p: number)
	local success, result = pcall(NumberFormat.Abbreviate, p)
	return if success and type(result) == "string" then result else tostring(math.floor(p))
end

local function corner(p, offset: number)
	new("UICorner", { CornerRadius = UDim.new(0, offset) }, p)
end
local function reducedMotion()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end

local commons = {
	Common = { rgb(132, 140, 156), rgb(64, 70, 86), rgb(40, 44, 56) },
	Rare = { rgb(70, 156, 255), rgb(22, 64, 156), rgb(14, 36, 92) },
	Epic = { rgb(176, 92, 255), rgb(74, 26, 156), rgb(42, 14, 92) },
	Legendary = { rgb(255, 178, 46), rgb(176, 86, 8), rgb(98, 46, 4) },
	Mythic = { rgb(255, 78, 128), rgb(146, 18, 62), rgb(84, 8, 36) },
	Secret = { rgb(58, 52, 80), rgb(14, 12, 24), rgb(8, 6, 14) },
	Divine = { rgb(255, 232, 140), rgb(206, 138, 22), rgb(120, 70, 6) },
}
local colors2 = {
	Secret = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(255, 90, 150)), ColorSequenceKeypoint.new(0.25, rgb(255, 220, 90)), ColorSequenceKeypoint.new(0.5, rgb(90, 255, 170)),
		ColorSequenceKeypoint.new(0.75, rgb(90, 170, 255)), ColorSequenceKeypoint.new(1, rgb(255, 90, 150)),
	}),
	Divine = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(170, 96, 12)), ColorSequenceKeypoint.new(0.3, rgb(255, 214, 80)), ColorSequenceKeypoint.new(0.5, rgb(255, 252, 226)),
		ColorSequenceKeypoint.new(0.7, rgb(255, 214, 80)), ColorSequenceKeypoint.new(1, rgb(170, 96, 12)),
	}),
}

local byVisual = {
	Golden = { rgb(255, 232, 110), rgb(226, 160, 20) },
	Chrome = { rgb(236, 242, 250), rgb(140, 150, 170) },
	Void = { rgb(170, 110, 255), rgb(70, 24, 140) },
	Rainbow = { rgb(255, 110, 160), rgb(90, 160, 255) },
	Astral = { rgb(140, 236, 255), rgb(90, 70, 220) },
}
local namesById = {}
for _, visual in ipairs(MutationConfig.Visuals) do
	namesById[visual.Id] = string.upper(visual.Name or visual.Id)
end

local list = {}
local function anim(fn)
	table.insert(list, fn)
end

local gui = new("ScreenGui", {
	Name = "CreaturePanelGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 7, Enabled = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)
local object = new("Frame", {
	Name = "Anchor", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.48, 0),
	Size = UDim2.fromOffset(334, 500), BackgroundTransparency = 1,
}, gui)
local object2 = new("UIScale", { Name = "Fit" }, object)
local udim = UDim2.new()
local udim_2 = UDim2.new(1, 68, 0, 0)
local instance = new("Frame", {
	Name = "Slide",
	Position = udim_2,
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
}, object)
local object3 = new(
	"Frame",
	{ Name = "Panel", Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, BorderSizePixel = 0, Active = true },
	instance
)
corner(object3, 12)

UIKit.grad(object3, rgb(58, 70, 98), rgb(30, 36, 56))
UIKit.ink(object3, 3)
local premiumHeader = UIKit.PremiumHeader(object3, {
	height = 46,
	z = 3,
	title = "",
	colors = { rgb(255, 206, 104), rgb(250, 150, 40), rgb(214, 92, 18) },
})

premiumHeader.bar.Position = UDim2.fromOffset(0, 0)
premiumHeader.bar.Size = UDim2.new(1, 0, 0, 46)
corner(premiumHeader.bar, 12)
new("Frame", {
	Name = "HeaderFoot",
	Position = UDim2.fromOffset(0, 34),
	Size = UDim2.new(1, 0, 0, 12),
	BackgroundColor3 = rgb(214, 92, 18),
	BorderSizePixel = 0,
	ZIndex = 2,
}, object3)
new("Frame", {
	Name = "HeaderRule",
	Position = UDim2.fromOffset(0, 45),
	Size = UDim2.new(1, 0, 0, 3),
	BackgroundColor3 = INK,
	BorderSizePixel = 0,
	ZIndex = 4,
}, object3)
local object4 = new("Frame", {
	Name = "Egg",
	Size = UDim2.fromOffset(46, 46),
	Position = UDim2.fromOffset(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 20,
}, instance)
new("ImageLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Image = HudAssets.Icons.Paw,
	ScaleType = Enum.ScaleType.Fit,
	Rotation = -5,
	ZIndex = 20,
}, object4)
local _, v = UIKit.Label(instance, "MY CREATURES", 26, {
	Name = "Title",
	Position = UDim2.fromOffset(50, -1), Size = UDim2.new(1, -62, 0, 46), ZIndex = 20,
})
v.Thickness = 3
local result = UIKit.Close(instance, {
	px = 44,
	anchor = Vector2.new(1, 0.5),
	position = UDim2.new(0, 3, 0.5, 0),
	z = 30,
})
result.x.Visible = false
UIKit.Label(result.face, ">", 32, { Name = "Arrow", Size = UDim2.fromScale(1, 1), ZIndex = 32 })
local function stat(xOffset: number, name: string, textColor: Color3)
	local object = new("Frame", {
		Name = name, Position = UDim2.fromOffset(xOffset, 51), Size = UDim2.fromOffset(156, 26),
		BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 4,
	}, object3)
	corner(object, 7)
	UIKit.grad(object, rgb(40, 44, 66), rgb(20, 22, 36))
	UIKit.ink(object, 2)
	UIKit.Label(object, name, 13, {
		Position = UDim2.fromOffset(7, 0),
		Size = UDim2.new(0, 82, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	})
	return UIKit.Label(object, "0", 16, {
		Position = UDim2.fromOffset(89, 0), Size = UDim2.new(0, 60, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = textColor,
		ZIndex = 5,
	})
end

local guiObject = stat(8, "ON PLOT", color)
local guiObject2 = stat(170, "BACKPACK", rgb(255, 208, 80))

local scrollingFrame = new("ScrollingFrame", {
	Name = "List", Position = UDim2.fromOffset(7, 82), Size = UDim2.new(1, -14, 1, -138), BackgroundColor3 = black, BackgroundTransparency = 0.72,
	BorderSizePixel = 0, ScrollBarThickness = 4,
	ScrollBarImageColor3 = rgb(255, 196, 80), ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(), ZIndex = 3,
	ElasticBehavior = Enum.ElasticBehavior.WhenScrollable, VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
}, object3)
corner(scrollingFrame, 12)
local guiObject3 = UIKit.Label(scrollingFrame, "No animals yet. Hatch one to get started!", 20, {
	Name = "Empty",
	Size = UDim2.new(1, -20, 0, 60),
	Position = UDim2.fromOffset(10, 20),
	TextWrapped = true,
	ZIndex = 4,
	Visible = false,
})

local button = UIKit.Button(object3, {
	name = "PlaceBest", size = UDim2.new(1, -22, 0, 40), position = UDim2.new(0.5, 0, 1, -49),
	anchor = Vector2.new(0.5, 0), colors = { rgb(255, 234, 120), rgb(214, 136, 16) },
	text = "PLACE BEST",
	textSize = 23,
	z = 6,
})
local list2 = {}
local count = 0
local result2 = 0

local function myCapacity()
	local petPlots = Workspace:FindFirstChild("PetPlots")
	if petPlots then
		for _, child in ipairs(petPlots:GetChildren()) do
			if
				child:GetAttribute("OwnerUserId") == LocalPlayer.UserId
				or child:GetAttribute("Owner") == LocalPlayer.UserId
			then
				return PlotRoam.Capacity(child)
			end
		end
	end
	return PlotRoam.DEFAULT_CAPACITY
end
local function placedSet()
	local result = {}
	local placedPets = LocalPlayer:GetAttribute("PlacedPets")
	if type(placedPets) == "string" and placedPets ~= "" then
		for _, key in ipairs(string.split(placedPets, ",")) do
			result[key] = true
		end
	end
	return result
end
local function rebuildData()
	table.clear(list2)
	local petInventory = LocalPlayer:FindFirstChild("PetInventory")
	local result = placedSet()
	count = 0
	if petInventory then
		for _, stringValue in ipairs(petInventory:GetChildren()) do
			if stringValue:IsA("StringValue") then
				local result3 = PetConfig.Get(stringValue.Value)
				if result3 then
					local size = stringValue:GetAttribute("Size")
					local visual = stringValue:GetAttribute("Visual")
					local rarity = PetConfig.GetRarity(result3.Rarity or "Common")
					local v = {
						uid = stringValue.Name, petId = stringValue.Value, placed = result[stringValue.Name] == true, mps = PetConfig.GetInstanceDisplayMoneyPerSecond(
							result3,
							size,
							visual,
							nil,
							stringValue:GetAttribute("Bonus")
						)
							or 0,
						rarityOrder = rarity and rarity.Order or 0, rarity = rarity and rarity.Id or "Common", t = tonumber(stringValue:GetAttribute("T"))
							or 0,
						size = size, visual = visual, locked = stringValue:GetAttribute("Locked") == true,
					}
					if v.placed then count += 1 end
					table.insert(list2, v)
				end
			end
		end
	end

	table.sort(list2, function(a, b)
		if a.placed ~= b.placed then return a.placed end
		if a.mps ~= b.mps then return a.mps > b.mps end
		if a.rarityOrder ~= b.rarityOrder then return a.rarityOrder > b.rarityOrder end
		if a.t ~= b.t then return a.t > b.t end
		return a.uid < b.uid
	end)
	result2 = myCapacity()
end

local rows = {}
local debounce = false
local callback
local currentUid
local currentEndTime = 0
local gen = 0

local list3 = {}

local function mountThumb(parent, childName: string, p)
	for _, model in ipairs(parent:GetChildren()) do
		if model:IsA("Model") then model:Destroy() end
	end
	local pets = Assets:FindFirstChild("Pets")
	local model = pets and pets:FindFirstChild(childName)
	if not model or not model:IsA("Model") then return end
	local clone = require(Shared:WaitForChild("ViewportModelCache")).Clone(model)
	local _, size = clone:GetBoundingBox()
	local max = math.max(size.X, size.Y, size.Z)
	if max > 0 and max < 4 then
		pcall(function() clone:ScaleTo(clone:GetScale() * (6 / max)) end)
	end
	local cframe, size2 = clone:GetBoundingBox()
	clone:PivotTo(clone:GetPivot() - cframe.Position)
	clone.Parent = parent
	pcall(function() require(Shared:WaitForChild("VisualMutation")).ApplyAsync(clone, childName, p) end)
	local camera = parent:FindFirstChildOfClass("Camera") or new("Camera", { FieldOfView = 30 }, parent)
	parent.CurrentCamera = camera
	local halfMagnitude = size2.Magnitude / 2
	local v = halfMagnitude / 0.2679491924311227 * 0.8
	local lookVector = (CFrame.Angles(0, math.rad(215), 0) * CFrame.Angles(math.rad(-12), 0, 0)).LookVector
	camera.CFrame = CFrame.lookAt(-lookVector * v, Vector3.new(0, -size2.Y * 0.04, 0))
end

local function textW(text: string, fontSize: number): number
	local success, result = pcall(function()
		return TextService:GetTextSize(text, fontSize, Enum.Font.FredokaOne, Vector2.new(1000, 100))
	end)
	return if success then math.ceil(result.X) + 4 else #text * fontSize * 0.62
end
local function chip(chips, text: string, color: Color3, color2: Color3, layoutOrder: number)
	local xOffset = textW(text, 12) + 8
	local object = new("Frame", {
		Name = "Chip",
		Size = UDim2.fromOffset(xOffset, 18),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		LayoutOrder = layoutOrder,
		ZIndex = 8,
	}, chips)
	corner(object, 6)
	UIKit.grad(object, color, color2)
	UIKit.ink(object, 2)
	UIKit.Label(object, text, 12, { Size = UDim2.fromScale(1, 1), ZIndex = 9 })
	return object
end

local function fitLabel(p, maxTextSize: number)
	p.TextScaled = true
	new("UITextSizeConstraint", { MinTextSize = 10, MaxTextSize = maxTextSize }, p)
end
local function makeRow()
	local frame = new("Frame", {
		Name = "Row",
		Size = UDim2.new(1, -16, 0, 70),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Visible = false,
	}, scrollingFrame)
	corner(new("Frame", {
		Position = UDim2.fromOffset(1, 4),
		Size = UDim2.new(1, -2, 1, 0),
		BackgroundColor3 = black,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, frame), 12)

	local face = new("Frame", {
		Name = "Face",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, frame)
	corner(face, 12)
	local cardGrad = new("UIGradient", { Rotation = 90 }, face)
	local stroke = new(
		"UIStroke",
		{ Thickness = 1.5, Color = white, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		face
	)
	local strokeGrad = new("UIGradient", {}, stroke)
	local sheen = new("Frame", {
		Name = "Sheen",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 6,
		Visible = false,
	}, face)
	corner(sheen, 12)
	local sheenG = new("UIGradient", {
		Rotation = 22,
		Offset = Vector2.new(-1.4, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1),
			NumberSequenceKeypoint.new(0.5, 0.6), NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1),
		}),
	}, sheen)

	local object = new("Frame", {
		Name = "Tile",
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.fromOffset(58, 58),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, face)
	corner(object, 10)
	UIKit.grad(object, rgb(46, 50, 70), rgb(16, 18, 30))
	UIKit.ink(object, 1.5)
	local tileGlow = new("ImageLabel", {
		Name = "Glow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.56), Size = UDim2.fromScale(1.1, 1.1), BackgroundTransparency = 1,
		Image = "rbxassetid://112127736032554", ImageTransparency = 0.45,
		ScaleType = Enum.ScaleType.Stretch, ZIndex = 6,
	}, object)
	new("UICorner", { CornerRadius = UDim.new(0, 10) }, tileGlow)
	local vp = new(
		"ViewportFrame",
		{
			Name = "Thumb",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Ambient = rgb(196, 196, 206),
			LightColor = rgb(255, 250, 240),
			LightDirection = Vector3.new(-0.5, -1, -0.7),
			ZIndex = 7,
		},
		object
	)
	local status = new("Frame", {
		Name = "OnPlot",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 3),
		Size = UDim2.fromOffset(52, 16),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 9,
		Visible = false,
	}, object)
	corner(status, 5)
	UIKit.grad(status, C.Green[1], C.Green[2])
	UIKit.ink(status, 2)
	UIKit.Label(status, "ON PLOT", 12, { Size = UDim2.fromScale(1, 1), ZIndex = 10 })
	local lockTag = new("ImageLabel", {
		Name = "Lock", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 4, 0, -4), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1,
		Image = HudAssets.Icons.Padlock,
		ScaleType = Enum.ScaleType.Fit, Rotation = 10, ZIndex = 10, Visible = false,
	}, object)

	local name = UIKit.Label(face, "", 17, {
		Name = "PetName",
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(71, 3),
		Size = UDim2.new(1, -161, 0, 22),
		ZIndex = 8,
		TextTruncate = Enum.TextTruncate.None,
	})
	local chips = new("Frame", {
		Name = "Line",
		Position = UDim2.fromOffset(71, 34),
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(139, 18),
		BackgroundTransparency = 1,
		ZIndex = 8,
		ClipsDescendants = false,
	}, face)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	}, chips)
	local rarity = UIKit.Label(chips, "", 12, {
		Name = "Rarity",
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.fromOffset(60, 18),
		LayoutOrder = 0,
		ZIndex = 8,
	})
	local income = UIKit.Label(face, "", 18, {
		Name = "Income",
		TextXAlignment = Enum.TextXAlignment.Left,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 71, 1, -3),
		Size = UDim2.new(1, -161, 0, 20),
		ZIndex = 8,
		TextColor3 = color,
	})
	fitLabel(name, 17)
	fitLabel(income, 18)
	new("UIScale", { Name = "BadgeFit" }, chips)

	local row
	local function entryOf()
		local boundUid = row and row.boundUid
		local petInventory = LocalPlayer:FindFirstChild("PetInventory")
		if not boundUid or not petInventory or not petInventory:FindFirstChild(boundUid) then
			return nil
		end
		for _, item in ipairs(list2) do
			if item.uid == boundUid then return item end
		end
		return nil
	end
	local action = UIKit.Button(face, {
		name = "Action", size = UDim2.fromOffset(76, 28), position = UDim2.new(1, -8, 0, 5), anchor = Vector2.new(1, 0), colors = Green, text = "PLACE",
		textSize = 16, z = 9, noLip = true,
		onClick = function()
			local item = entryOf()
			if not item or row.action.holder:GetAttribute("Locked") then
				UIFeedback.Error()
				return
			end
			callback(item.placed and "PickUp" or "Place", item.uid)
		end,
	})
	local sell = UIKit.Button(face, {
		name = "Sell", size = UDim2.fromOffset(76, 26), position = UDim2.new(1, -8, 0, 39), anchor = Vector2.new(1, 0), colors = Red, text = "SELL",
		textSize = 16, z = 9, noLip = true,
		onClick = function()
			local item = entryOf()
			if not item then return end
			if item.locked then
				UIFeedback.Error()
				return
			end
			callback("Sell", item.uid, currentUid == item.uid and os.clock() < currentEndTime)
		end,
	})
	local sellLock = new("ImageLabel", {
		Name = "Lock", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0), Size = UDim2.fromOffset(19, 19), BackgroundTransparency = 1,
		Image = HudAssets.Icons.Padlock,
		ScaleType = Enum.ScaleType.Fit, ZIndex = 12, Visible = false,
	}, sell.face)
	row = {
		frame = frame, face = face, stroke = stroke, strokeGrad = strokeGrad, sheen = sheen, sheenG = sheenG, cardGrad = cardGrad, tileGlow = tileGlow,
		vp = vp, name = name, rarity = rarity, chips = chips,
		income = income, status = status, lockTag = lockTag, action = action, sell = sell, sellLock = sellLock, index = 0,
	}
	return row
end

local function bindRow(state, index: number)
	local item = list2[index]
	state.index = index
	if not item then
		state.frame.Visible = false
		state.boundUid = nil
		return
	end
	state.frame.Visible = true
	state.frame.Position = UDim2.fromOffset(4, (index - 1) * 75 + 6)
	local result = PetConfig.Get(item.petId)
	local rarity = PetConfig.GetRarity(result and result.Rarity or "Common")
	if state.boundUid ~= item.uid then
		state.boundUid = item.uid
		state.name.Text = result and (result.DisplayName or result.Name) or item.petId
		state.rarity.Text = string.upper(rarity and rarity.Id or "")
		state.rarity.Size = UDim2.fromOffset(textW(state.rarity.Text, 12), 18)
		state.rarity.TextColor3 =
			if item.rarity == "Divine" then rgb(255, 250, 220) else rarity and (rarity.Text or rarity.Color) or white
		local common = commons[item.rarity] or commons.Common
		state.cardGrad.Color = ColorSequence.new(common[1], common[2])
		state.tileGlow.ImageColor3 = if item.rarity == "Secret" then rgb(200, 160, 255) else common[1]
		local color = colors2[item.rarity]
		state.prestige = if color then item.rarity else nil
		state.sheen.Visible = color ~= nil
		state.strokeGrad.Enabled = color ~= nil
		if color then
			state.strokeGrad.Color = color
			state.stroke.Thickness = 2
		else
			state.stroke.Thickness = 1.5
		end
		for _, frame in ipairs(state.chips:GetChildren()) do
			if frame:IsA("Frame") then frame:Destroy() end
		end
		if item.size and item.size ~= "Normal" then
			chip(state.chips, string.upper(item.size), rgb(240, 240, 248), rgb(150, 156, 176), 1)
		end
		if item.visual and item.visual ~= "Normal" then
			local v = byVisual[item.visual] or { white, rgb(150, 150, 160) }
			chip(state.chips, namesById[item.visual] or string.upper(item.visual), v[1], v[2], 2)
		end
		local offset = state.rarity.Size.X.Offset
		for _, frame in ipairs(state.chips:GetChildren()) do
			if frame:IsA("Frame") then offset += 4 + frame.Size.X.Offset end
		end
		state.chips.Size = UDim2.fromOffset(offset, 18)
		state.chips.BadgeFit.Scale = math.min(1, 139 / offset)
	end
	local boundModel = item.petId .. "|" .. tostring(item.visual)
	if state.boundModel ~= boundModel then
		state.boundModel = boundModel
		for _, model in ipairs(state.vp:GetChildren()) do
			if model:IsA("Model") then model:Destroy() end
		end
		table.insert(list3, { state, boundModel, item.petId, item.visual })
	end
	state.gen = gen
	state.income.Text = if item.mps > 0 then "$" .. abbr(item.mps) .. "/s" else ""
	state.status.Visible = item.placed
	state.lockTag.Visible = item.locked
	if state.prestige then
		state.stroke.Color = white
	else
		state.stroke.Color = if item.placed then C.Green[2]:Lerp(INK, 0.2) else INK
	end
	if item.placed then
		state.action.setText("PICK UP")
		state.action.setColors(colors)
		state.action.holder:SetAttribute("Locked", false)
	else
		local locked = count >= result2
		state.action.setText("PLACE")
		state.action.setColors(if locked then Grey else Green)
		state.action.holder:SetAttribute("Locked", locked)
	end

	state.sellLock.Visible = item.locked
	if item.locked then
		state.sell.setText("SELL")
		state.sell.setColors(Grey)
		if state.sell.label then state.sell.label.Position = UDim2.fromOffset(10, 0) end
	else
		local flag = currentUid == item.uid and os.clock() < currentEndTime
		state.sell.setText(flag and "SURE?" or "SELL")
		state.sell.setColors(Red)
		if state.sell.label then state.sell.label.Position = UDim2.fromOffset(0, 0) end
	end
	state.sell.holder:SetAttribute("Locked", item.locked)
end

local function layoutRows()
	local len = #list2
	scrollingFrame.CanvasSize = UDim2.fromOffset(0, len * 75 + 12)
	guiObject3.Visible = len == 0
	local scale = math.max(object2.Scale, 0.01)
	local ratio = scrollingFrame.AbsoluteWindowSize.Y / scale
	local start = math.max(1, math.floor(scrollingFrame.CanvasPosition.Y / scale / 75) - 2)
	local v = math.ceil(ratio / 75) + 6
	while v > #rows do
		table.insert(rows, makeRow())
	end

	local set = {}
	for i = start, math.min(len, start + v - 1) do
		set[i] = true
	end
	local rows2 = {}
	for _, row in ipairs(rows) do
		if row.index > 0 and set[row.index] and list2[row.index] and list2[row.index].uid == row.boundUid then
			set[row.index] = nil
			if row.gen ~= gen then bindRow(row, row.index) end
		else
			table.insert(rows2, row)
		end
	end
	for k in pairs(set) do
		local state = table.remove(rows2)
		if state then bindRow(state, k) end
	end
	for _, row in ipairs(rows2) do
		row.frame.Visible = false
		row.index = 0
	end
end
scrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
	if gui.Enabled then layoutRows() end
end)
anim(function()
	local count = 0
	while #list3 > 0 and count < 2 do
		local v = table.remove(list3, 1)
		local entry = v[1]
		if entry.boundModel == v[2] then
			if entry.frame.Visible then
				mountThumb(entry.vp, v[3], v[4])
				count += 1
			else
				entry.boundModel = nil
			end
		end
	end
end)

anim(function(x)
	local reducedMotion2
	for _, row in ipairs(rows) do
		if row.prestige and row.frame.Visible then
			if reducedMotion2 == nil then
				reducedMotion2 = reducedMotion()
			end

			local v = (row.index or 0) * 0.37
			row.strokeGrad.Rotation = if reducedMotion2 then 0 else (x * 70 + v * 90) % 360
			local v2 = (x + v) % 3.4 / 1.1
			row.sheenG.Offset = Vector2.new(
				if reducedMotion2 or v2 >= 1 then 1.4 else -1.4 + 2.8 * (v2 * v2 * (3 - 2 * v2)),
				0
			)
		end
	end
end)

local function refresh()
	gen += 1
	rebuildData()
	guiObject.Text = ("%d/%d"):format(count, result2)
	guiObject.TextColor3 = if count >= result2 then rgb(255, 208, 80) else color
	guiObject2.Text = tostring(#list2 - count)
	layoutRows()
end
local debounce2 = false
local function refreshSoon()
	if debounce2 or not gui.Enabled then return end
	debounce2 = true
	task.defer(function()
		debounce2 = false
		if gui.Enabled then refresh() end
	end)
end

local guiObject4 = new("Frame", {
	Name = "Toast",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -62),
	Size = UDim2.new(1, -40, 0, 40),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 20,
	Visible = false,
}, object3)
corner(guiObject4, 10)
local grad = UIKit.grad(guiObject4, rgb(60, 64, 90), rgb(30, 32, 48))
UIKit.ink(guiObject4, 3)
local guiObject5 = UIKit.Label(guiObject4, "", 19, { Size = UDim2.fromScale(1, 1), ZIndex = 21 })
local count2 = 0
local function showToast(text: string, flag: boolean)
	count2 += 1
	local thisCount = count2
	guiObject5.Text = text
	if flag then
		grad.Color = ColorSequence.new(rgb(70, 140, 70), rgb(34, 80, 40))
	else
		grad.Color = ColorSequence.new(rgb(150, 60, 60), rgb(80, 26, 30))
	end
	guiObject4.Visible = true
	task.delay(2.2, function()
		if count2 == thisCount then guiObject4.Visible = false end
	end)
end

callback = function(kind: string, uid: string?, flag: boolean?)
	if debounce then return end
	debounce = true
	local success, result = pcall(function()
		return PetInventory:InvokeServer(kind, uid, flag == true)
	end)
	debounce = false
	if not success or type(result) ~= "table" then
		showToast("Couldn't reach the server, try again.", false)
		return
	end
	if result.busy then return end
	if kind == "Sell" and result.needConfirm then
		local endTime = os.clock() + 3
		currentUid = uid
		currentEndTime = endTime
		gen += 1
		UIFeedback.Play("Click")
		showToast("Tap SELL again to confirm.", false)
		layoutRows()
		task.delay(3.05, function()
			if currentUid == uid and os.clock() >= currentEndTime then
				currentUid = nil
				gen += 1
				if gui.Enabled then layoutRows() end
			end
		end)
		return
	end
	if kind == "Sell" then currentUid = nil end
	if not result.ok then
		UIFeedback.Error()
		if result.msg then showToast(result.msg, false) end
	elseif kind == "PickUp" then
		showToast("Back in your backpack.", true)
	elseif kind == "Place" then
		UIFeedback.Play("Place")
		showToast("Placed on your plot!", true)
	elseif kind == "Sell" then
		UIFeedback.Play("Purchase")
		showToast("Sold for $" .. abbr(tonumber(result.price) or 0) .. "!", true)
	elseif kind == "EquipBest" then
		if (tonumber(result.placed) or 0) > 0 then UIFeedback.Play("PlaceBest") end
		showToast(result.msg or "Done!", true)
	end
	refreshSoon()
end
button.hit.Activated:Connect(function() task.spawn(callback, "EquipBest", nil) end)

local function fit(flag: boolean?)
	local absoluteSize = gui.AbsoluteSize
	if absoluteSize.X < 2 or absoluteSize.Y < 2 then return end
	local touchEnabled = UserInputService.TouchEnabled
	local clamped = math.max(238, absoluteSize.X * (touchEnabled and 0.36 or 0.29))
	local scale = math.min(
		1.08,
		clamped / 334,
		(absoluteSize.X - 54) / 334,
		math.clamp(absoluteSize.Y / 490, 0.74, 1.08)
	)
	if scale <= 0 then return end
	object2.Scale = scale
	object.Size = UDim2.fromOffset(334, math.min(500, absoluteSize.Y * 0.76 / scale))
	if gui.Enabled and not flag then layoutRows() end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

local debounce3 = false
local renderSteppedConnection
local currentTween
local function movePanel()
	local previousTween = currentTween
	currentTween = nil
	if previousTween then previousTween:Cancel() end
	PlayerGui:SetAttribute("CreaturePanelOpen", debounce3)
	instance.Interactable = debounce3
	local position = if debounce3 then udim else udim_2

	local function settle()
		if not debounce3 then
			gui.Enabled = false
			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
			end
		end
	end

	if reducedMotion() then
		instance.Position = position
		settle()
		return
	end
	local tween = TweenService:Create(instance, TweenInfo.new(0.25, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
		Position = position,
	})
	currentTween = tween
	tween.Completed:Once(function(playbackState)
		if currentTween ~= tween or playbackState ~= Enum.PlaybackState.Completed then return end
		currentTween = nil
		settle()
	end)
	tween:Play()
end
local function openPanel()
	if
		debounce3
		or LocalPlayer:GetAttribute("IsThrowing") == true
		or LocalPlayer:GetAttribute("InThrowCinematic") == true
	then
		return
	end
	debounce3 = true
	MenuMotion.Opened("CreaturePanel")
	UIFeedback.Open()
	gui.Enabled = true
	fit(true)
	refresh()
	task.defer(fit)
	if not renderSteppedConnection then
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local now = os.clock()
			for _, item in ipairs(list) do
				item(now)
			end
		end)
	end
	movePanel()
end
local function closePanel()
	if not debounce3 then return end
	debounce3 = false
	MenuMotion.Closed("CreaturePanel")
	UIFeedback.Close()
	movePanel()
end
result.hit.Activated:Connect(closePanel)
MenuMotion.Register("CreaturePanel", { gui = gui, close = closePanel })
gui:GetPropertyChangedSignal("Enabled"):Connect(function()
	if not gui.Enabled and debounce3 then
		closePanel()
	end
end)
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") == true then
		closePanel()
	end
end)
LocalPlayer:GetAttributeChangedSignal("InThrowCinematic"):Connect(function()
	if LocalPlayer:GetAttribute("InThrowCinematic") == true then
		closePanel()
	end
end)

local connections = {}
local connections2 = {}
local function bindInventory(instance)
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
	for _, connection in pairs(connections2) do
		connection:Disconnect()
	end
	table.clear(connections2)
	local function watch(stringValue)
		if stringValue:IsA("StringValue") and not connections2[stringValue] then
			connections2[stringValue] = stringValue:GetAttributeChangedSignal("Locked"):Connect(refreshSoon)
		end
	end
	for _, child in ipairs(instance:GetChildren()) do
		watch(child)
	end
	table.insert(connections, instance.ChildAdded:Connect(function(child)
		watch(child)
		refreshSoon()
	end))
	table.insert(connections, instance.ChildRemoved:Connect(function(child)
		local connection = connections2[child]
		if connection then
			connection:Disconnect()
			connections2[child] = nil
		end
		refreshSoon()
	end))
end
LocalPlayer.ChildAdded:Connect(function(child)
	if child.Name == "PetInventory" then bindInventory(child) end
end)
if LocalPlayer:FindFirstChild("PetInventory") then bindInventory(LocalPlayer.PetInventory) end
LocalPlayer:GetAttributeChangedSignal("PlacedPets"):Connect(refreshSoon)
LocalPlayer:GetAttributeChangedSignal("RiftRefIncome"):Connect(refreshSoon)
LocalPlayer:GetAttributeChangedSignal("PlotLevel"):Connect(function() task.delay(0.5, refreshSoon) end)

task.delay(4, function()
	for _ = 1, 16 do
		if #rows >= 16 then
			break
		end
		table.insert(rows, makeRow())
		RunService.Heartbeat:Wait()
	end
end)

local object5 = new("BindableFunction", { Name = "CreaturePanelApi" }, script)
function object5.OnInvoke(kind: string)
	if kind == "Toggle" then
		if debounce3 then
			closePanel()
		else
			openPanel()
		end
	elseif kind == "Open" then
		openPanel()
	elseif kind == "Close" then
		closePanel()
	end
	return debounce3
end