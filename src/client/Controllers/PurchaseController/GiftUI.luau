local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local NoticeBanner = require(Shared:WaitForChild("NoticeBanner"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local ProductCatalog = require(Shared:WaitForChild("ProductCatalog"))
local LivePrice = require(Shared:WaitForChild("LivePrice"))
local LuckySpinConfig = require(Shared:WaitForChild("LuckySpinConfig"))
local success, result = pcall(function() return require(Shared:WaitForChild("ShopFxAssets")) end)
local result2 = if success then result else {}
local PurchaseFx = require(script.Parent:WaitForChild("PurchaseFx"))
local Purchase = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Purchase")

local GiftUI = {}

local new, Label = UIKit.new, UIKit.Label
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(18, 18, 22)
local fromRGB = Color3.fromRGB
local list = { fromRGB(120, 210, 255), fromRGB(60, 160, 255), fromRGB(30, 104, 230) }
local gift = result2.Gift or ""
local robux = result2.Robux or ""
local rays = result2.Rays or "rbxassetid://123060663233106"
local glow = result2.Glow or "rbxassetid://90975140206299"

local function tween(instance, duration, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end
local function notice(p: string, p2: string?)
	pcall(NoticeBanner.Show, p, p2, "info")
end
local function invoke(p: string, p2, p3)
	local success, result = pcall(function() return Purchase:InvokeServer(p, p2, p3) end)
	return if success and type(result) == "table" then result else nil
end

local byUserId = {}
local function headshot(userId: number)
	if byUserId[userId] then return byUserId[userId] end
	local v = ""
	if userId > 0 then
		local success, result = pcall(function()
			return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		end)
		if success and type(result) == "string" then v = result end
	end
	byUserId[userId] = v
	return v
end
local function avatar(p, id: number, p2: number, options, value: string?, color2: Color3?)
	local guiObject = new("Frame", { Size = UDim2.fromOffset(p2, p2), BackgroundTransparency = 1 }, p)
	for k, option in pairs(options or {}) do
		guiObject[k] = option
	end
	local zIndex = guiObject.ZIndex
	new("ImageLabel", {
		BackgroundTransparency = 1, Image = glow, ImageColor3 = color2 or fromRGB(255, 214, 90), ImageTransparency = 0.45, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.7, 1.7), ZIndex = zIndex,
	}, guiObject)
	local object = new(
		"Frame",
		{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = zIndex + 1 },
		guiObject
	)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, object)
	UIKit.grad(object, fromRGB(120, 150, 230), fromRGB(52, 62, 120))
	new(
		"UIStroke",
		{
			Thickness = math.max(3, p2 / 16),
			Color = color2 or fromRGB(255, 214, 90),
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		},
		object
	)
	local object2 = new("Frame", {
		Position = UDim2.fromOffset(-3, -3),
		Size = UDim2.new(1, 6, 1, 6),
		BackgroundTransparency = 1,
		ZIndex = zIndex + 1,
	}, object)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, object2)
	new("UIStroke", { Thickness = 2.5, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object2)
	local guiObject2 = new("ImageLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Image = "",
		ZIndex = zIndex + 2,
	}, object)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, guiObject2)
	local object3 = new("Frame", {
		Size = UDim2.fromScale(1, 0.55),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = zIndex + 3,
	}, object)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, object3)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.7, 1) }, object3)
	task.spawn(function()
		local image = headshot(id)
		if image ~= "" and guiObject2.Parent then
			guiObject2.Image = image
			return
		end
		if guiObject2.Parent then
			Label(object, string.upper(string.sub(value or "?", 1, 1)), math.floor(p2 * 0.5), {
				Size = UDim2.fromScale(1, 1),
				ZIndex = zIndex + 4,
			})
		end
	end)
	return guiObject
end

local function corner(p, offset: number)
	new("UICorner", { CornerRadius = UDim.new(0, offset) }, p)
end
local function seq(list): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], item[2]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function gloss(guiObject, offset: number, value: number?, zIndex: number?)
	local object = new("Frame", {
		Name = "Gloss",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = zIndex or guiObject.ZIndex,
		Active = false,
	}, guiObject)
	corner(object, offset)
	local v = value or 0.62
	new(
		"UIGradient",
		{ Rotation = 90, Transparency = seq({ { 0, v }, { 0.42, math.min(1, v + 0.3) }, { 0.47, 1 }, { 1, 1 } }) },
		object
	)
	return object
end
local function rim(guiObject, p: number, transparency: number?, value: number?, zIndex: number?)
	local v = value or 3
	local object = new("Frame", {
		Name = "Rim",
		Position = UDim2.fromOffset(v, v),
		Size = UDim2.new(1, -v * 2, 1, -v * 2),
		BackgroundTransparency = 1,
		ZIndex = zIndex or guiObject.ZIndex,
		Active = false,
	}, guiObject)
	corner(object, math.max(0, p - v))
	local object2 = new("UIStroke", {
		Thickness = 2,
		Color = white,
		Transparency = transparency or 0.55,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, object)
	return object, object2
end
local function outlineOverlay(p, p2: number, thickness: number, zIndex: number, transparency: number?)
	local v = thickness - 1.5
	local guiObject = new("Frame", {
		Name = "Outline",
		Position = UDim2.fromOffset(v, v),
		Size = UDim2.new(1, -v * 2, 1, -v * 2),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		Active = false,
	}, p)
	corner(guiObject, math.max(0, p2 - v))
	new(
		"UIStroke",
		{
			Thickness = thickness,
			Color = color,
			LineJoinMode = Enum.LineJoinMode.Round,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		},
		guiObject
	)
	if transparency then rim(guiObject, p2 - v, transparency, 2, zIndex) end
	return guiObject
end

local function card(p, items, color2: Color3, color3: Color3, value: number?)
	local offset = value or 16
	local guiObject = new("Frame", { BackgroundColor3 = white, BorderSizePixel = 0 }, p)
	for k, item in pairs(items) do
		guiObject[k] = item
	end
	corner(guiObject, offset)
	UIKit.grad(guiObject, color2, color3)
	gloss(guiObject, offset, 0.8, guiObject.ZIndex)
	rim(guiObject, offset, 0.72, 3, guiObject.ZIndex)
	new(
		"UIStroke",
		{
			Thickness = 3,
			Color = color,
			LineJoinMode = Enum.LineJoinMode.Round,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		},
		guiObject
	)
	return guiObject
end

local function modal(name: string, xOffset: number, yOffset: number, p: string, data)
	local v = if data then data.top else list
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local child = playerGui:FindFirstChild(name)
	if child then child:Destroy() end
	local instance = new("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 30,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local instance2 = new("TextButton", {
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = fromRGB(10, 8, 20),
		BackgroundTransparency = 1,
	}, instance)
	instance2:SetAttribute("NoUIFeedback", true)
	tween(instance2, 0.2, { BackgroundTransparency = 0.4 })
	local object = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(xOffset, yOffset),
		BackgroundTransparency = 1,
	}, instance)
	local object2 = new("UIScale", {}, object)
	local function refit()
		local currentCamera = workspace.CurrentCamera
		local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
		local height = GuiService.TopbarInset.Height
		object2.Scale = math.clamp(
			math.min((vector.X - 24) / xOffset, (vector.Y - height - 24) / object.Size.Y.Offset),
			0.45,
			1.1
		)
	end
	local object3 = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, object)
	local object4 = new("UIScale", { Scale = 0.6 }, object3)
	local object5 = new("CanvasGroup", {
		Name = "Window",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 0,
	}, object3)
	corner(object5, 22)
	local object6 = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		Active = true,
	}, object5)
	corner(object6, 22)
	UIKit.grad(object6, fromRGB(50, 54, 66), fromRGB(26, 28, 36))
	UIKit.studs(object6, 26, 0.9, 1)
	for _, v2 in ipairs({ 0, 1 }) do
		local object7 = new("Frame", {
			AnchorPoint = Vector2.new(v2, 0),
			Position = UDim2.fromScale(v2, 0),
			Size = UDim2.new(0, 60, 1, 0),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
			ZIndex = 1,
			Active = false,
		}, object6)
		new(
			"UIGradient",
			{ Transparency = NumberSequence.new(if v2 == 0 then 0.6 else 1, if v2 == 0 then 1 else 0.6) },
			object7
		)
	end
	local object7 = new("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 100),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 1,
		Active = false,
	}, object6)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.5) }, object7)

	local object8 = new("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	}, object5)
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, v[1]),
			ColorSequenceKeypoint.new(0.5, v[2]),
			ColorSequenceKeypoint.new(1, v[3]),
		}),
	}, object8)
	local object9 = new("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		Position = UDim2.new(0, 0, 1, -20),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, object8)
	UIKit.grad(
		object9,
		if data then data.base[1] else fromRGB(34, 118, 232),
		if data then data.base[2] else fromRGB(22, 88, 200)
	)
	UIKit.studs(object8, 22, 0.86, 2)
	local object10 = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0.34, 0, 0.5, 0),
		Size = UDim2.fromOffset(420, 420),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, object8)
	new("UIGradient", {
		Rotation = 30,
		Transparency = seq({
			{ 0, 1 },
			{ 0.3, 1 },
			{ 0.305, 0.76 },
			{ 0.36, 0.76 },
			{ 0.365, 1 },
			{ 0.42, 1 },
			{ 0.425, 0.82 },
			{ 0.45, 0.82 },
			{ 0.455, 1 },
			{ 0.52, 1 },
			{ 0.525, 0.72 },
			{ 0.585, 0.72 },
			{ 0.59, 1 },
			{ 1, 1 },
		}),
	}, object10)
	local object11 = new("Frame", {
		Size = UDim2.new(1, 0, 0.5, 0),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, object8)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.72, 1) }, object11)
	new("Frame", {
		Size = UDim2.new(1, 0, 0, 4),
		Position = UDim2.fromOffset(0, 62),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, object5)
	local object12 = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = if data then data.icon else gift,
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromOffset(50, 50),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		ZIndex = 5,
	}, object8)
	local label = Label(object8, p, 34, {
		Position = UDim2.fromOffset(76, 0),
		Size = UDim2.new(1, -150, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	})
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(white, fromRGB(222, 240, 255)) }, label)
	local object13 = new("Frame", {
		Name = "Content",
		Position = UDim2.fromOffset(0, 66),
		Size = UDim2.new(1, 0, 1, -66),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, object5)
	outlineOverlay(object5, 22, 4, 30, 0.86)
	local startTime = os.clock()
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime
		object12.Rotation = math.sin(elapsed * 3) * 8
		local v = elapsed % 5 / 1.6
		object10.Position = UDim2.new(math.min(v, 1) * 1.4 + -0.6, 0, 0.5, 0)
	end)
	local done = false
	local function close()
		if done then return end
		done = true
		UIFeedback.Close()
		renderSteppedConnection:Disconnect()
		tween(instance2, MenuMotion.CLOSE_TIME, { BackgroundTransparency = 1 })
		MenuMotion.PlayClose(object4, object5, function() instance:Destroy() end)
	end

	if name == "GiftPickerGui" or name == "GiftSpinsGui" then
		local lastTime = -1
		local now = os.clock()
		instance2.InputBegan:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				lastTime = os.clock()
			end
		end)
		instance2.Activated:Connect(function()
			if lastTime > now + 0.05 then close() end
		end)
	end

	if name ~= "GiftReceivedGui" and name ~= "CompensationGui" or data and data.x then
		UIKit.Close(object3, {
			px = 48,
			position = UDim2.new(1, -12, 0, 30),
			anchor = Vector2.new(1, 0.5),
			z = 40,
			onClick = close,
		})
	end
	local function setHeight(yOffset: number)
		object.Size = UDim2.fromOffset(xOffset, yOffset)
		refit()
	end
	refit()
	instance.Parent = playerGui
	MenuMotion.PlayOpen(object4, object5)
	UIFeedback.Open("ShopOpen")
	return instance, object13, close, setHeight
end

local list2 = { fromRGB(150, 255, 96), fromRGB(84, 222, 58), fromRGB(40, 168, 44) }
local list3 = { fromRGB(146, 118, 255), fromRGB(84, 56, 196) }
local color2 = fromRGB(255, 214, 90)

local function sectionLabel(p, p2: string, yOffset: number)
	local guiObject = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, yOffset),
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, p)
	corner(guiObject, 14)
	UIKit.grad(guiObject, fromRGB(74, 80, 104), fromRGB(44, 48, 66))
	new("UIStroke", { Thickness = 2.5, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, guiObject)
	new("UIPadding", { PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18) }, guiObject)
	gloss(guiObject, 14, 0.75, 6)
	Label(guiObject, p2, 16, { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 28), ZIndex = 7 })
	for _, v in ipairs({ -1, 1 }) do
		local object = new("Frame", {
			AnchorPoint = Vector2.new(if v < 0 then 1 else 0, 0.5), Position = UDim2.new(0.5, v * 150, 0, yOffset + 14), Size = UDim2.new(0.5, -170, 0, 2),
			BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 5,
		}, p)
		new(
			"UIGradient",
			{ Transparency = NumberSequence.new(if v < 0 then 1 else 0.6, if v < 0 then 0.6 else 1) },
			object
		)
	end
	return guiObject
end

function GiftUI.PickRecipient(callback)
	local instance, v, close, setHeight = modal("GiftPickerGui", 540, 260, "SEND A GIFT")
	sectionLabel(v, "CHOOSE A PLAYER", 14)
	local instance2 = new("ScrollingFrame", {
		Position = UDim2.fromOffset(16, 54), Size = UDim2.new(1, -32, 1, -68), BackgroundTransparency = 1, BorderSizePixel = 0,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 5, ScrollBarImageColor3 = fromRGB(170, 180, 210),
		ScrollBarImageTransparency = 0.3, ZIndex = 6,
	}, v)
	new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, instance2)
	new("UIPadding", {
		PaddingLeft = UDim.new(0, 4),
		PaddingRight = UDim.new(0, 8),
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 8),
	}, instance2)
	local guiObject = Label(v, "", 20, {
		Position = UDim2.fromOffset(30, 60),
		Size = UDim2.new(1, -60, 0, 90),
		TextWrapped = true,
		TextColor3 = fromRGB(210, 216, 236),
		ZIndex = 6,
		Visible = false,
	})

	local function fill()
		for _, frame in ipairs(instance2:GetChildren()) do
			if frame:IsA("Frame") then frame:Destroy() end
		end
		local giftTargets = invoke("GiftTargets")
		if not instance.Parent then return end
		local list = giftTargets and giftTargets.List or {}
		guiObject.Visible = #list == 0
		guiObject.Text = giftTargets and "No other players in this server yet.\nInvite a friend to send them a gift!"
			or "Couldn't load the player list. Try again."
		setHeight(math.clamp(#list, 1, 4) * 94 + 134 + 14 + (#list == 0 and 20 or 0))
		for layoutOrder, item in ipairs(list) do
			local guiObject2 = card(instance2, {
				Name = "Row_" .. item.UserId,
				Size = UDim2.new(1, 0, 0, 84),
				LayoutOrder = layoutOrder,
				ZIndex = 7,
			}, list3[1], list3[2], 16)

			local object = new("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.new(0.5, 0, 1, 0),
				BackgroundColor3 = white,
				BorderSizePixel = 0,
				ZIndex = 7,
			}, guiObject2)
			corner(object, 16)
			new("UIGradient", { Transparency = NumberSequence.new(1, 0.88) }, object)
			avatar(
				guiObject2,
				item.UserId,
				60,
				{ Position = UDim2.fromOffset(14, 12), ZIndex = 8 },
				item.Display,
				color2
			)
			Label(guiObject2, item.Display, 27, {
				Position = UDim2.fromOffset(90, 12),
				Size = UDim2.new(1, -260, 0, 32),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 12,
			})
			Label(guiObject2, "@" .. item.Name, 16, {
				Position = UDim2.fromOffset(90, 46),
				Size = UDim2.new(1, -260, 0, 20),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = fromRGB(214, 206, 255),
				ZIndex = 12,
			})
			UIKit.Button(guiObject2, {
				name = "Select", text = item.Ready and "GIFT" or "WAIT", textSize = 26, icon = gift, iconPx = 34,
				colors = if item.Ready then { list2[1], list2[3] } else UIKit.C.Grey, size = UDim2.fromOffset(140, 52), anchor = Vector2.new(1, 0.5),
				position = UDim2.new(1, -14, 0.5, -3), z = 12,
				onClick = function()
					if item.Ready then
						close()
						callback(item)
					else
						notice("ONE MOMENT", item.Display .. "'s data is still loading")
					end
				end,
			})
		end
	end
	fill()
	local playerAddedConnection = Players.PlayerAdded:Connect(function()
		task.wait(1)
		if instance.Parent then fill() end
	end)
	local playerRemovingConnection = Players.PlayerRemoving:Connect(function()
		task.defer(function()
			if instance.Parent then fill() end
		end)
	end)
	instance.AncestryChanged:Connect(function()
		if not instance.Parent then
			playerAddedConnection:Disconnect()
			playerRemovingConnection:Disconnect()
		end
	end)
end

local function detailText(data)
	local display = tostring(data.Display or data.ToDisplay or "them")
	if data.Kind == "Pass" or data.Kind == "AutoTrain" then
		return "Permanent " .. tostring(data.Name) .. " for " .. display
	elseif data.Kind == "Potion" then
		return "15 minutes of " .. (data.Key == "LuckPotion" and "x2 Luck" or "x2 training Power") .. " for " .. display
	elseif data.Kind == "Cash" then
		return "+" .. NumberFormat.Money(tonumber(data.Amount) or 0) .. " Cash for " .. display
	elseif data.Kind == "Power" then
		return "+" .. NumberFormat.Abbreviate(tonumber(data.Amount) or 0) .. " Power for " .. display
	elseif data.Kind == "RiftEgg" then
		return ("%d Rift Egg%s, opened by %s"):format(data.Count or 1, (data.Count or 1) == 1 and "" or "s", display)
	elseif data.Kind == "Spin" then
		return ("%d Lucky Spin%s for %s"):format(data.Count or 1, (data.Count or 1) == 1 and "" or "s", display)
	elseif data.Kind == "VoidBundle" then
		return ("%d Void Spear%s for %s"):format(data.Count or 1, (data.Count or 1) == 1 and "" or "s", display)
	end

	return tostring(data.Name)
end
local debounce = false
function GiftUI.Confirm(player, key: string)
	if debounce then return end
	debounce = true
	local data = invoke("GiftQuote", key, player.UserId)
	debounce = false
	if not data then
		notice("TRY AGAIN", "The shop didn't answer")
		return
	end
	if not data.ok then
		if data.code == "Soon" then
			notice("COMING SOON!", "Robux gifts unlock at launch")
		else
			notice("CAN'T GIFT THIS", tostring(data.reason or "Try again"))
		end
		return
	end
	data.Display = player.Display

	local _, instance, onClick = modal("GiftConfirmGui", 520, 396, "CONFIRM GIFT")

	local guiObject = card(
		instance,
		{ Position = UDim2.fromOffset(18, 16), Size = UDim2.new(1, -36, 0, 88), ZIndex = 6 },
		list3[1],
		list3[2],
		16
	)
	avatar(guiObject, player.UserId, 62, { Position = UDim2.fromOffset(14, 13), ZIndex = 7 }, player.Display, color2)
	Label(guiObject, "GIFT TO", 15, {
		Position = UDim2.fromOffset(92, 12),
		Size = UDim2.fromOffset(120, 18),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = color2,
		ZIndex = 12,
	})
	Label(guiObject, tostring(player.Display), 28, {
		Position = UDim2.fromOffset(92, 28),
		Size = UDim2.new(1, -110, 0, 32),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 12,
	})
	Label(guiObject, "@" .. tostring(player.Name), 15, {
		Position = UDim2.fromOffset(92, 60),
		Size = UDim2.new(1, -110, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = fromRGB(214, 206, 255),
		ZIndex = 12,
	})

	local guiObject2 = card(
		instance,
		{ Position = UDim2.fromOffset(18, 116), Size = UDim2.new(1, -36, 0, 96), ZIndex = 6 },
		fromRGB(70, 74, 96),
		fromRGB(38, 40, 54),
		16
	)
	local object = new("Frame", {
		Position = UDim2.fromOffset(16, 12),
		Size = UDim2.fromOffset(72, 72),
		BackgroundTransparency = 1,
		ZIndex = 7,
	}, guiObject2)
	local object2 = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = rays,
		ImageColor3 = color2,
		ImageTransparency = 0.5,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.6, 1.6),
		ZIndex = 7,
	}, object)
	new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = gift,
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 8,
	}, object)
	local label = Label(guiObject2, string.upper(tostring(data.Name)), 27, {
		Position = UDim2.fromOffset(100, 14),
		Size = UDim2.new(1, -116, 0, 32),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 12,
	})
	new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(fromRGB(255, 246, 190), fromRGB(255, 196, 60)) },
		label
	)
	Label(guiObject2, detailText(data), 17, {
		Position = UDim2.fromOffset(100, 48),
		Size = UDim2.new(1, -116, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = fromRGB(226, 232, 248),
		ZIndex = 12,
	})
	local result = ProductCatalog.Get(key)
	local text = result and result.Random and "Paid random item: the odds are shown in the shop."
		or "Delivered right away and saved to their account."
	Label(guiObject2, text, 13, {
		Position = UDim2.fromOffset(100, 70),
		Size = UDim2.new(1, -116, 0, 16),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = fromRGB(170, 180, 206),
		ZIndex = 12,
	})
	local startTime = os.clock()
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		object2.Rotation = (os.clock() - startTime) * 30
	end)
	instance.AncestryChanged:Connect(function()
		if not instance:IsDescendantOf(game) then renderSteppedConnection:Disconnect() end
	end)

	local debounce2 = false
	local giftKey = ProductCatalog.GiftKey(key)
	local v = if giftKey then LivePrice.Get(giftKey) else data.Robux

	local button = UIKit.Button(instance, {
		name = "ConfirmGift", text = "GIFT  " .. tostring(v), textSize = 28, icon = robux, iconPx = 34,
		colors = { list2[1], list2[3] },
		size = UDim2.fromOffset(270, 62), anchor = Vector2.new(0, 1), position = UDim2.new(0, 18, 1, -26), z = 12,
		onClick = function()
			if debounce2 then return end
			debounce2 = true
			local result = invoke("Gift", key, player.UserId)
			if result and result.ok then
				onClick()
			else
				debounce2 = false
				local reason = result and result.reason or "The shop didn't answer"
				if result and result.code == "Soon" then
					notice("COMING SOON!", "Robux gifts unlock at launch")
					onClick()
				elseif reason ~= "Slow down" then
					notice("CAN'T GIFT THIS", tostring(reason))
				end
			end
		end,
	})
	if giftKey and button then
		LivePrice.Bind(giftKey, v, function(p): boolean
			if not instance:IsDescendantOf(game) then return false end
			if not debounce2 then button.setText("GIFT  " .. tostring(p)) end
			return true
		end)
	end
	UIKit.Button(instance, {
		name = "CancelGift", text = "CANCEL", textSize = 26, colors = UIKit.C.Grey, size = UDim2.fromOffset(188, 62),
		anchor = Vector2.new(1, 1), position = UDim2.new(1, -18, 1, -26), z = 12, onClick = onClick,
	})
end

function GiftUI.PickSpins(data)
	local _, v, close = modal("GiftSpinsGui", 500, 356, "GIFT LUCKY SPINS")
	sectionLabel(v, "FOR " .. string.upper(tostring(data.Display)), 14)
	local len = #LuckySpinConfig.Products
	local xOffset = math.floor((464 - (len - 1) * 14) / len)
	for i, product in ipairs(LuckySpinConfig.Products) do
		local instance = card(v, {
			Position = UDim2.fromOffset(18 + (i - 1) * (xOffset + 14), 58),
			Size = UDim2.fromOffset(xOffset, 206),
			ZIndex = 6,
		}, fromRGB(150, 100, 240), fromRGB(70, 36, 150), 18)
		new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = rays,
			ImageColor3 = fromRGB(230, 190, 255),
			ImageTransparency = 0.6,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, 56),
			Size = UDim2.fromOffset(150, 150),
			ZIndex = 7,
		}, instance)
		new("ImageLabel", {
			BackgroundTransparency = 1, Image = LuckySpinConfig.Icons and LuckySpinConfig.Icons.Ticket or "", ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, 56), Size = UDim2.fromOffset(86, 86), ZIndex = 8,
		}, instance)
		Label(instance, ("x%d LUCKY SPIN%s"):format(product.Spins, product.Spins == 1 and "" or "S"), 21, {
			Position = UDim2.fromOffset(0, 104),
			Size = UDim2.new(1, 0, 0, 26),
			ZIndex = 12,
		})
		local button = UIKit.Button(instance, {
			name = "Gift_" .. product.Key, text = tostring(LivePrice.Get("Gift_" .. product.Key)), textSize = 26, icon = robux, iconPx = 30,
			colors = { list2[1], list2[3] },
			size = UDim2.new(1, -24, 0, 50), anchor = Vector2.new(0.5, 1), position = UDim2.new(0.5, 0, 1, -16), z = 12,
			onClick = function()
				close()
				task.delay(0.15, function() GiftUI.Confirm(data, product.Key) end)
			end,
		})
		LivePrice.Bind("Gift_" .. product.Key, nil, function(p: number): boolean
			if not instance:IsDescendantOf(game) then return false end
			if button and button.setText then button.setText(tostring(p)) end
			return true
		end)
	end
end

local function itemText(p: string, kind: string?, options)
	local result = ProductCatalog.Get(p)
	options = options or {}
	kind = kind or result and result.Kind
	if kind == "Cash" then
		return "+" .. NumberFormat.Money(tonumber(options.A) or 0) .. " Cash"
	elseif kind == "Power" then
		return "+" .. NumberFormat.Abbreviate(tonumber(options.A) or 0) .. " Power"
	elseif kind == "Spin" then
		local a = tonumber(options.A) or result and result.Spins or 1
		return ("%d Lucky Spin%s"):format(a, a == 1 and "" or "s")
	elseif kind == "VoidBundle" then
		local a = tonumber(options.A) or result and result.Count or 1
		return ("%d Void Spear%s"):format(a, a == 1 and "" or "s")
	end

	return if result then result.Name else tostring(p)
end
GiftUI.ItemText = itemText

local count = 0
local function toast(text: string, name: string, text2: string, list, toId: number?, to: string?)
	count += 1
	local thisCount = count
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local giftToastGui = playerGui:FindFirstChild("GiftToastGui")
	if giftToastGui then giftToastGui:Destroy() end
	local instance = new("ScreenGui", {
		Name = "GiftToastGui",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 60,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, playerGui)
	local height = GuiService.TopbarInset.Height
	local currentCamera = workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	local object = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, height + 10),
		Size = UDim2.fromOffset(470, 104),
		BackgroundTransparency = 1,
	}, instance)
	new("UIScale", { Scale = math.clamp(math.min((vector.X - 20) / 470, vector.Y / 720), 0.55, 1) }, object)
	local instance2 = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, -30),
	}, object)
	local instance3 = new("UIScale", { Scale = 0.7 }, instance2)
	local object2 = new(
		"CanvasGroup",
		{ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1 },
		instance2
	)
	corner(object2, 20)
	local object3 = new(
		"Frame",
		{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, BorderSizePixel = 0 },
		object2
	)
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, list[1]),
			ColorSequenceKeypoint.new(0.5, list[2]),
			ColorSequenceKeypoint.new(1, list[3]),
		}),
	}, object3)
	UIKit.studs(object3, 22, 0.86, 1)
	local object4 = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(-0.6, 0, 0.5, 0),
		Size = UDim2.fromOffset(300, 300),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, object2)
	new("UIGradient", {
		Rotation = 30,
		Transparency = seq({
			{ 0, 1 },
			{ 0.3, 1 },
			{ 0.31, 0.72 },
			{ 0.38, 0.72 },
			{ 0.39, 1 },
			{ 0.45, 1 },
			{ 0.455, 0.8 },
			{ 0.48, 0.8 },
			{ 0.485, 1 },
			{ 1, 1 },
		}),
	}, object4)
	gloss(object2, 20, 0.6, 2)

	local object5 = new("Frame", {
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(80, 80),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, object2)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, object5)
	UIKit.grad(object5, fromRGB(40, 46, 70), fromRGB(16, 18, 30))
	new("UIStroke", { Thickness = 3, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object5)
	local object6 = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = rays,
		ImageColor3 = color2,
		ImageTransparency = 0.35,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.3, 1.3),
		ZIndex = 4,
	}, object5)
	local object7 = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = gift,
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.78, 0.78),
		ZIndex = 5,
	}, object5)
	local label = Label(object2, text, 32, {
		Position = UDim2.fromOffset(106, 10),
		Size = UDim2.new(1, -190, 0, 36),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
	})
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(white, fromRGB(255, 238, 170)) }, label)
	Label(object2, name, 19, {
		Position = UDim2.fromOffset(106, 46),
		Size = UDim2.new(1, -190, 0, 22),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = fromRGB(255, 232, 130),
		ZIndex = 6,
	})
	Label(object2, text2, 16, {
		Position = UDim2.fromOffset(106, 70),
		Size = UDim2.new(1, -190, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = fromRGB(230, 240, 255),
		ZIndex = 6,
	})
	if toId then
		avatar(
			object2,
			toId,
			58,
			{ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0), ZIndex = 6 },
			to,
			color2
		)
	end
	outlineOverlay(object2, 20, 4, 20, 0.8)
	tween(object2, 0.12, { GroupTransparency = 0 })
	tween(instance2, 0.32, { Position = UDim2.new() }, Enum.EasingStyle.Back)
	tween(instance3, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)
	local startTime = os.clock()
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime
		object6.Rotation = elapsed * 40
		object7.Rotation = math.sin(elapsed * 4) * 8
		object4.Position = UDim2.new(math.min(elapsed / 1.2, 1) * 1.8 + -0.6, 0, 0.5, 0)
	end)
	task.delay(3.4, function()
		if thisCount ~= count or not instance.Parent then
			renderSteppedConnection:Disconnect()
			return
		end
		tween(object2, 0.2, { GroupTransparency = 1 })
		tween(instance2, 0.2, { Position = UDim2.fromOffset(0, -24) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.wait(0.22)
		renderSteppedConnection:Disconnect()
		instance:Destroy()
	end)
end

function GiftUI.Sent(data)
	UIFeedback.Play("Purchase")
	local result = ProductCatalog.Get(data.Key)

	local giftKey = ProductCatalog.GiftKey(data.Key)
	local robux = tonumber(data.Robux)
		or (if giftKey then LivePrice.Get(giftKey) else nil)
		or result and result.Robux
		or 0
	if robux >= (PurchaseFx.PREMIUM_ROBUX or 99) then PurchaseFx.Tier(robux) end
	toast(
		"GIFT SENT!",
		result and result.Name or "Your gift",
		"on its way to " .. tostring(data.To),
		list,
		tonumber(data.ToId),
		tostring(data.To)
	)
end

function GiftUI.Delivered(data)
	local result = ProductCatalog.Get(data.Key)
	if data.Owned then
		toast("GIFT DELIVERED", result and result.Name or "Your gift", tostring(data.To) .. " already had this pass", {
			fromRGB(200, 200, 210),
			fromRGB(140, 140, 156),
			fromRGB(90, 90, 104),
		}, tonumber(data.ToId), tostring(data.To))
	else
		toast(
			"GIFT DELIVERED!",
			result and result.Name or "Your gift",
			tostring(data.To) .. " received it!",
			list2,
			tonumber(data.ToId),
			tostring(data.To)
		)
	end
end

local function pendingText(data)
	local result = ProductCatalog.Get(data.Key)
	local count = tonumber(data.Count) or 1
	if data.Kind == "Cash" then
		return "+" .. NumberFormat.Money(tonumber(data.Amount) or 0) .. " Cash", "Added to your money"
	end
	if data.Kind == "Power" then
		return "+" .. NumberFormat.Abbreviate(tonumber(data.Amount) or 0) .. " Power", "Added to your Power"
	end
	if data.Key == "VIP" then return "VIP", "Golden spear, title and +25% training Power" end
	if data.Key == "x2Speed" then
		return "x2 Training Speed", "Your swings and hits are twice as fast, forever"
	end
	if data.Key == "AutoSkip" then
		return "Quick Hatch", "Yours forever. Switch it on in Settings"
	end
	if data.Kind == "AutoTrain" then
		return "Auto Train", "A copy of you trains while you play"
	elseif data.Kind == "Potion" then
		return
			result and result.Name or "Potion",
			(data.Key == "LuckPotion" and "x2 Luck" or "x2 training Power") .. " for 15 minutes"
	elseif data.Kind == "Pass" then
		return result and result.Name or "Game Pass", "Permanent boost, active forever"
	elseif data.Kind == "RiftEgg" then
		return ("%d Rift Egg%s"):format(count, count == 1 and "" or "s"), "You open them right after accepting"
	elseif data.Kind == "Spin" then
		return ("%d Lucky Spin%s"):format(count, count == 1 and "" or "s"), "Use them on the Lucky Spin wheel"
	elseif data.Kind == "VoidBundle" then
		return ("%d Void Spear%s"):format(count, count == 1 and "" or "s"), "x100 Luck throws"
	end

	return result and result.Name or tostring(data.Key), ""
end

local top = { fromRGB(255, 150, 190), fromRGB(250, 74, 132), fromRGB(206, 26, 92) }

local top2 = { fromRGB(178, 132, 255), fromRGB(122, 72, 236), fromRGB(82, 38, 184) }
function GiftUI.Reply()
	local FeedbackConfig = require(Shared:WaitForChild("FeedbackConfig"))
	local feedback = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Feedback", 10)
	if not feedback then return end
	local UserInputService = game:GetService("UserInputService")

	local instance, guiObject, onClick = modal("CompensationGui", 620, 474, "MESSAGE THE OWNER", {
		top = top2,
		base = { fromRGB(92, 46, 200), fromRGB(66, 28, 158) },
		icon = FeedbackConfig.Icons.Envelope,
		x = true,
	})
	instance.DisplayOrder = 72
	local guiObject2 = new("Frame", {
		Name = "Write",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, guiObject)
	Label(guiObject2, "Would you like to send a message to the owner?", 24, {
		Position = UDim2.fromOffset(18, 12),
		Size = UDim2.new(1, -36, 0, 30),
		ZIndex = 12,
	})

	local guiObject3 = Label(guiObject2, "Say thanks, ask something or tell him what is still missing.", 17, {
		Position = UDim2.fromOffset(18, 43),
		Size = UDim2.new(1, -36, 0, 22),
		TextColor3 = fromRGB(196, 204, 230),
		ZIndex = 12,
	})

	local currentCamera = workspace.CurrentCamera
	local flag = currentCamera ~= nil and currentCamera.ViewportSize.Y < 500
	local yOffset = if flag then 150 else 184
	local yOffset2 = if flag then 52 else 36

	local guiObject4 = new("Frame", {
		Name = "Page",
		Position = UDim2.fromOffset(18, 74),
		Size = UDim2.new(1, -36, 0, yOffset),
		BackgroundColor3 = fromRGB(4, 4, 7),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 6,
	}, guiObject2)
	corner(guiObject4, 14)
	guiObject4:SetAttribute("Solid", true)
	local object = new(
		"UIStroke",
		{ Thickness = 3, Color = fromRGB(96, 70, 168), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		guiObject4
	)
	local scrollingFrame = new("ScrollingFrame", {
		Name = "Sheet", Size = UDim2.new(1, -6, 1, -8), Position = UDim2.fromOffset(3, 4), BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.fromOffset(0, yOffset - 8),
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = fromRGB(120, 100, 180), ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 6,
	}, guiObject4)
	local instance2 = new("TextBox", {
		Name = "Message", Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -34, 0, yOffset - 8 - 10), BackgroundTransparency = 1, Font = Enum.Font.FredokaOne,
		TextSize = 22, TextColor3 = white, PlaceholderText = "", Text = "", ClearTextOnFocus = false, MultiLine = true, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 9,
	}, scrollingFrame)
	local guiObject5 = new("Frame", {
		Name = "Hint",
		Position = UDim2.fromOffset(16, 10),
		Size = UDim2.new(1, -34, 0, 26),
		BackgroundTransparency = 1,
		ZIndex = 8,
	}, scrollingFrame)
	local guiObject6 = new("Frame", {
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.fromOffset(3, 22),
		BackgroundColor3 = fromRGB(196, 160, 255),
		BorderSizePixel = 0,
		ZIndex = 8,
	}, guiObject5)
	local guiObject7 = new("TextLabel", {
		Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, -9, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.FredokaOne, TextSize = 22,
		TextColor3 = fromRGB(150, 144, 176), TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top, Text = "", ZIndex = 8,
	}, guiObject5)
	local function how()
		local lastInputType = UserInputService:GetLastInputType()
		local isGamepad = lastInputType.Name:sub(1, 7) == "Gamepad"
		guiObject7.Text = (
			isGamepad and "Press A here to write"
			or (lastInputType == Enum.UserInputType.Touch or not UserInputService.MouseEnabled) and "Tap here to write"
			or "Click here to write"
		) .. " your message..."
	end
	how()
	local guiObject8 = Label(guiObject4, "", 14, {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -14, 1, -6),
		Size = UDim2.fromOffset(90, 18),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = fromRGB(120, 116, 144),
		ZIndex = 12,
	})

	local object2 = new("Folder", { Name = "Rules" }, scrollingFrame)
	local lastValue = 0
	local function drawRules()
		local clamped = math.max(0.05, guiObject.AbsoluteSize.X / 620)
		local instance = new("TextLabel", {
			BackgroundTransparency = 1,
			TextTransparency = 1,
			Font = Enum.Font.FredokaOne,
			TextSize = 22,
			Text = string.rep("A\n", 9) .. "A",
			Size = UDim2.fromOffset(60, 600),
			ZIndex = 1,
		}, scrollingFrame)
		local ratio = instance.TextBounds.Y / 10 / clamped
		instance:Destroy()
		if ratio < 8 or math.abs(ratio - lastValue) < 0.05 then return end
		lastValue = ratio
		object2:ClearAllChildren()
		for i = 1, 26 do
			new("Frame", {
				Position = UDim2.fromOffset(12, 10 + ratio * i),
				Size = UDim2.new(1, -30, 0, 2),
				BackgroundColor3 = fromRGB(40, 36, 58),
				BorderSizePixel = 0,
				ZIndex = 7,
			}, object2)
		end
	end
	local button
	local flag2 = false
	local flag3 = false
	local function letters()
		return utf8.len(instance2.Text:match("^%s*(.-)%s*$") or "") or #instance2.Text
	end
	local function tell(text: string, textColor: Color3?)
		flag3 = text ~= "Say thanks, ask something or tell him what is still missing."
		guiObject3.Text = text
		guiObject3.TextColor3 = textColor or fromRGB(196, 204, 230)
	end
	local function show()
		guiObject5.Visible = instance2.Text == "" and not instance2:IsFocused()
		guiObject8.Text = (utf8.len(instance2.Text) or #instance2.Text) .. " / " .. 500
		if button then
			button.setText(flag2 and "SENDING..." or "SEND")
			button.setColors(if not flag2 and letters() >= 2 then { list2[1], list2[3] } else UIKit.C.Grey)
		end
		local clamped = math.max(0.05, guiObject.AbsoluteSize.X / 620)
		local yOffset3 = math.max(yOffset - 8 - 10, instance2.TextBounds.Y / clamped + 30)
		instance2.Size = UDim2.new(1, -34, 0, yOffset3)
		scrollingFrame.CanvasSize = UDim2.fromOffset(0, yOffset3 + 10)
		if instance2:IsFocused() and instance2.CursorPosition > #instance2.Text - 1 then
			scrollingFrame.CanvasPosition = Vector2.new(0, 100_000)
		end
	end
	local debounce = false
	instance2:GetPropertyChangedSignal("Text"):Connect(function()
		if debounce then return end
		local result = utf8.len(instance2.Text)
		if not result or result > 500 then
			debounce = true
			if result then
				instance2.Text = instance2.Text:sub(1, utf8.offset(instance2.Text, 501) - 1)
			else
				instance2.Text = instance2.Text:gsub("[\128-\255]+$", "")
			end
			debounce = false
		end
		if flag3 then
			tell("Say thanks, ask something or tell him what is still missing.")
		end

		show()
	end)
	instance2:GetPropertyChangedSignal("TextBounds"):Connect(show)

	local list = { "Thank you!", "I got everything!", "Something is missing: " }
	for i, item in ipairs(list) do
		UIKit.Button(guiObject2, {
			name = "Quick" .. i,
			text = item:gsub(": $", ""),
			textSize = if flag then 20 else 17,
			colors = { fromRGB(92, 88, 124), fromRGB(58, 54, 84) },
			size = UDim2.fromOffset(188, yOffset2),
			position = UDim2.fromOffset(18 + (i - 1) * 198, yOffset + 74 + (flag and 18 or 14)),
			z = 14,
			onClick = function()
				if flag2 then return end
				local text = instance2.Text
				local flag = instance2.Text == ""
				for _, item2 in ipairs(list) do
					if text == item2 then flag = true end
				end
				if flag then
					instance2.Text = item
				else
					instance2.Text = text .. ((text:sub(-1) == " " or text:sub(-1) == "\n") and "" or " ") .. item
				end
				if i == 3 and not GuiService.SelectedObject then
					instance2:CaptureFocus()
					instance2.CursorPosition = #instance2.Text + 1
				end
			end,
		})
	end
	local function sent()
		guiObject2.Visible = false
		local object = new(
			"Frame",
			{ Name = "Sent", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5 },
			guiObject
		)
		new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = glow,
			ImageColor3 = fromRGB(150, 100, 255),
			ImageTransparency = 0.45,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, 116),
			Size = UDim2.fromOffset(330, 330),
			ZIndex = 6,
		}, object)
		local object3 = new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = FeedbackConfig.Icons.Envelope,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, 116),
			Size = UDim2.fromOffset(136, 136),
			ZIndex = 9,
		}, object)
		tween(new("UIScale", { Scale = 0.4 }, object3), 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
		local label = Label(object, "SENT!", 54, {
			Position = UDim2.fromOffset(0, 196),
			Size = UDim2.new(1, 0, 0, 62),
			ZIndex = 12,
		})
		new(
			"UIGradient",
			{ Rotation = 90, Color = ColorSequence.new(fromRGB(206, 255, 150), fromRGB(96, 214, 70)) },
			label
		)
		Label(object, "Your message is with the owner now. Thank you!", 20, {
			Position = UDim2.fromOffset(18, 260),
			Size = UDim2.new(1, -36, 0, 28),
			TextColor3 = fromRGB(214, 222, 242),
			ZIndex = 12,
		})
		UIKit.Button(object, {
			name = "Done",
			text = "DONE",
			textSize = 28,
			colors = { list2[1], list2[3] },
			size = UDim2.fromOffset(300, 58),
			anchor = Vector2.new(0.5, 1),
			position = UDim2.new(0.5, 0, 1, -22),
			z = 14,
			onClick = onClick,
		})
		UIFeedback.Play("Popup")
		task.delay(6, onClick)
	end
	local function send()
		if flag2 then return end
		if letters() < 2 then
			tell(FeedbackConfig.Reasons.short, fromRGB(255, 204, 96))
			UIFeedback.Error()
			return
		end
		instance2:ReleaseFocus()
		flag2 = true
		show()
		local success, result = pcall(function()
			return feedback:InvokeServer("Reply", { msg = instance2.Text })
		end)
		flag2 = false
		if not instance.Parent then return end
		if success and type(result) == "table" and result.ok == true then
			sent()
			return
		end
		show()
		tell(
			FeedbackConfig.Reasons[if success and type(result) == "table" then result.reason else "save"]
				or FeedbackConfig.Reasons.bad,
			fromRGB(255, 130, 120)
		)
		UIFeedback.Error()
	end
	UIKit.Button(guiObject2, {
		name = "No",
		text = "NO THANKS",
		textSize = 24,
		colors = UIKit.C.Grey,
		size = UDim2.fromOffset(214, 58),
		anchor = Vector2.new(0, 1),
		position = UDim2.new(0, 18, 1, -22),
		z = 14,
		onClick = onClick,
	})
	button = UIKit.Button(guiObject2, {
		name = "Send",
		text = "SEND",
		textSize = 30,
		icon = FeedbackConfig.Icons.Envelope,
		iconPx = 38,
		colors = UIKit.C.Grey,
		size = UDim2.fromOffset(354, 58),
		anchor = Vector2.new(1, 1),
		position = UDim2.new(1, -18, 1, -22),
		z = 14,
		onClick = function() task.spawn(send) end,
	})

	local frame = instance:FindFirstChildOfClass("Frame")
	local lastY = 0
	local function lift()
		if not frame then return end
		local y = 0
		if
			instance2:IsFocused()
			and UserInputService.OnScreenKeyboardVisible
			and UserInputService.OnScreenKeyboardSize.Y > 0
		then
			local y2 = guiObject4.AbsolutePosition.Y + guiObject4.AbsoluteSize.Y + GuiService.TopbarInset.Height + lastY
			y = math.max(0, y2 + 10 - UserInputService.OnScreenKeyboardPosition.Y)
		end
		if math.abs(y - lastY) < 1 then return end
		lastY = y
		frame.Position = UDim2.new(0.5, 0, 0.5, -y)
	end
	local connections = {
		UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible"):Connect(lift), UserInputService:GetPropertyChangedSignal("OnScreenKeyboardPosition")
			:Connect(lift),
		UserInputService.LastInputTypeChanged:Connect(how),
		guiObject:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			drawRules()
			show()
		end),
		RunService.Heartbeat:Connect(function()
			if guiObject5.Visible then guiObject6.Visible = os.clock() % 1 < 0.55 end
		end),
	}
	instance2.Focused:Connect(function()
		object.Color = fromRGB(164, 116, 255)
		show()
		lift()
	end)
	instance2.FocusLost:Connect(function()
		object.Color = fromRGB(96, 70, 168)
		show()
		lift()
	end)
	instance.AncestryChanged:Connect(function()
		if not instance.Parent then
			for _, connection in ipairs(connections) do
				connection:Disconnect()
			end
		end
	end)
	drawRules()
	show()
	task.delay(0.5, function()
		if instance.Parent then
			drawRules()
			show()
		end
	end)
end
local debounce2 = false
local function askReply(p: string)
	for _, attributeName in ipairs({ "Compensation", "FixedCard", "LostCard" }) do
		if attributeName ~= p and LocalPlayer:GetAttribute(attributeName) ~= nil then return end
	end
	if debounce2 then return end
	debounce2 = true
	local NotificationQueue = require(Shared:WaitForChild("NotificationQueue"))
	local v = { ignoreTutorial = workspace:GetAttribute("Dimension") == "Corruption" }
	task.wait(3)
	local v2 = 0
	while v2 < 3 do
		local playerGui = LocalPlayer.PlayerGui
		if
			NotificationQueue.Free(v)
			and not playerGui:FindFirstChild("CompensationGui")
			and not playerGui:FindFirstChild("GiftReceivedGui")
		then
			v2 += 1
		else
			v2 = 0
		end
		task.wait(0.2)
	end
	debounce2 = false
	GiftUI.Reply()
end
local function compCard(ThankYouConfig, data, callback)
	local instance, v, close = modal("CompensationGui", 600, 438, "COMPENSATION", {
		top = top,
		base = { fromRGB(226, 44, 108), fromRGB(180, 18, 78) },
		icon = ThankYouConfig.Heart,
	})
	instance.DisplayOrder = 72

	local guiObject = card(v, {
		Position = UDim2.fromOffset(18, 16),
		Size = UDim2.fromOffset(222, 262),
		ZIndex = 6,
		ClipsDescendants = true,
	}, fromRGB(120, 66, 214), fromRGB(40, 16, 92), 16)
	local object = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = rays,
		ImageColor3 = fromRGB(255, 176, 216),
		ImageTransparency = 0.55,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.48),
		Size = UDim2.fromOffset(330, 330),
		ZIndex = 7,
	}, guiObject)
	new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = glow,
		ImageColor3 = fromRGB(255, 120, 180),
		ImageTransparency = 0.45,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.48),
		Size = UDim2.fromOffset(300, 300),
		ZIndex = 7,
	}, guiObject)
	local object2 = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = data.Art,
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -12, 1, -12),
		ZIndex = 9,
	}, guiObject)
	local object3 = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = ThankYouConfig.Heart,
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -34, 1, -34),
		Size = UDim2.fromOffset(62, 62),
		ZIndex = 11,
	}, guiObject)

	local function line(p: string, p2: number, yOffset: number, yOffset2: number, textColor: Color3?)
		return Label(v, p, p2, {
			Position = UDim2.fromOffset(258, yOffset),
			Size = UDim2.new(1, -276, 0, yOffset2),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			TextColor3 = textColor or white,
			ZIndex = 12,
		})
	end
	line(data.Small, 20, 20, 24, fromRGB(255, 156, 200))
	local line2 = line(data.Big, data.Size or 38, 46, 84)
	new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(fromRGB(255, 250, 214), fromRGB(255, 196, 60)) },
		line2
	)
	line(data.Sub, 18, data.SubY or 134, 66, fromRGB(206, 226, 255))
	line(data.Text, 18, data.TextY or 184, 68)
	line(data.Foot, 19, 254, 24, fromRGB(150, 255, 150))
	if data.Count then
		Label(guiObject, data.Count, 46, {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 14, 1, -8),
			Size = UDim2.fromOffset(110, 50),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = fromRGB(255, 226, 120),
			ZIndex = 12,
		})
	end
	local startTime = os.clock()
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime
		object.Rotation = elapsed * 16
		object2.Position = UDim2.new(0.5, 0, 0.5, math.sin(elapsed * 1.8) * 4)
		local remainder = elapsed % 1.1
		local sum = math.max(0, math.sin(math.clamp(remainder / 0.16, 0, 1) * math.pi)) * 0.16
			+ 1
			+ math.max(0, math.sin(math.clamp((remainder - 0.24) / 0.16, 0, 1) * math.pi)) * 0.1
		object3.Size = UDim2.fromOffset(sum * 62, sum * 62)
	end)
	instance.AncestryChanged:Connect(function()
		if not instance.Parent then renderSteppedConnection:Disconnect() end
	end)
	local done = false
	UIKit.Button(v, {
		name = "Thanks", text = "THANK YOU!", textSize = 30, icon = ThankYouConfig.Heart, iconPx = 38,
		colors = { list2[1], list2[3] }, size = UDim2.fromOffset(300, 62),
		anchor = Vector2.new(0.5, 1), position = UDim2.new(0.5, 0, 1, -20), z = 14,
		onClick = function()
			if done then return end
			done = true
			task.spawn(callback)
			PurchaseFx.Tier(math.max(PurchaseFx.PREMIUM_ROBUX or 99, 299))
			close()
			if data.Own then task.spawn(askReply, data.Own) end
		end,
	})
	UIFeedback.Play("Purchase")
end
function GiftUI.Compensation(key: string, callback)
	local ThankYouConfig = require(Shared:WaitForChild("ThankYouConfig"))
	local any = ThankYouConfig.Creatures[key] or ThankYouConfig.Creatures.any
	local isCorruption = workspace:GetAttribute("Dimension") == "Corruption"
	compCard(ThankYouConfig, {
		Art = any.Art, Small = "FREE FOR YOU", Big = string.upper(any.Name), Sub = ("Secret. Earns ×%g as much as your best Realm II animal"):format(
			1 + any.Bonus / 100
		),
		Text = "You bought an exclusive creature in Realm I, so this one is on us. Thank you for your support!",
		Foot = isCorruption and "It is in your animals now" or "It is waiting for you in Realm II", Own = "Compensation",
	}, callback)
end

function GiftUI.Lost(data, callback)
	local ThankYouConfig = require(Shared:WaitForChild("ThankYouConfig"))
	local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
	local function time(s: number): string
		local clamped = math.max(1, math.floor(s / 60 + 0.5))
		if clamped < 60 then return clamped == 1 and "minute" or clamped .. " minutes" end
		local v = math.floor(clamped / 30 + 0.5) / 2
		return v == 1 and "hour" or ("%g hours"):format(v)
	end
	local texts = {}
	if (data.p or 0) >= 1 then
		table.insert(texts, "+" .. NumberFormat.Abbreviate(data.p) .. " Power")
	end
	if (data.m or 0) >= 1 then table.insert(texts, "+" .. NumberFormat.Money(data.m)) end
	if (data.e or 0) >= 1 then
		table.insert(texts, "+" .. NumberFormat.Abbreviate(data.e) .. " Void Essence")
	end
	if (data.a or 0) >= 1 then
		table.insert(texts, data.a .. (data.a == 1 and " animal" or " animals"))
	end
	if (data.w or 0) >= 1 then
		table.insert(texts, data.w .. (data.w == 1 and " spear" or " spears"))
	end
	local text = table.concat(texts, ", ")
	local sub, text2

	if data.k == "named" then
		sub = "You told us that your Power dropped. Thank you for telling us!"
		text2 = "Your Power is back: " .. NumberFormat.Abbreviate(data.t or 0)
	elseif data.k == "all" then
		sub = "Some players lost progress because the game could not save in time. That is fixed."
		text2 = "This is for you, whether it happened to you or not."
	elseif data.k == "bugs" then
		sub = "After the update, some buttons, Fusion and throws did not work for you."
		text2 = "It is all fixed now. Thank you for your patience!"
	elseif data.k == "board" then
		sub = ("The game could not save %s that you played. Sorry! That is fixed now."):format(time(data.s or 60))
		text2 = if text ~= "" then "For that time you get " .. text else ""
	else
		sub = ("The game could not save your last %s. Sorry!"):format(time(data.s or 60))
		text2 = if text ~= "" then "You have it back: " .. text else "You have it all back."
	end
	compCard(ThankYouConfig, {
		Art = ThankYouConfig.VoidArt, Small = "SORRY FOR THE TROUBLE", Big = data.k == "all" and "A GIFT FOR YOU"
			or data.k == "bugs" and "THE BUGS ARE FIXED"
			or "YOUR PROGRESS IS BACK",
		Size = 34, Sub = sub, SubY = if data.k == "all" then 92 else 128, Text = text2, TextY =
			if data.k == "all" then 164 else 196,
		Foot = (data.v or 3) .. " free Void Spears are yours now", Count = "x" .. (data.v or 3), Own = "LostCard",
	}, callback)
end

function GiftUI.Fixed(kind: string, callback)
	local ThankYouConfig = require(Shared:WaitForChild("ThankYouConfig"))
	local ev = ThankYouConfig.Words[kind] or ThankYouConfig.Words.ev
	compCard(ThankYouConfig, {
		Art = ThankYouConfig.VoidArt,
		Small = "SORRY FOR THE TROUBLE",
		Big = ev[1],
		Size = 34,
		Sub = ev[2],
		SubY = if kind == "ev" then 128 else 100,
		Text = ev[3],
		TextY = if kind == "ev" then 200 else 162,
		Foot = "3 free Void Spears are yours now",
		Count = "x3",
		Own = "FixedCard",
	}, callback)
end
local list4 = {}
local idSet = {}
local debounce3 = false
local function showNext()
	if debounce3 then return end
	local v = table.remove(list4, 1)
	if not v then return end
	debounce3 = true
	local data, fn = v[1], v[2]
	local fromUser = tostring(data.FromUser or data.From or "a friend")

	local instance, v2, close = modal("GiftReceivedGui", 520, 402, "GIFT RECEIVED!")
	instance.DisplayOrder = 72
	local done = false
	local function nextOne()
		if done then return end
		done = true
		idSet[data.Id] = nil
		task.delay(0.25, function()
			debounce3 = false
			showNext()
		end)
	end
	instance.AncestryChanged:Connect(function()
		if not instance.Parent then
			nextOne()
		end
	end)

	local guiObject = card(
		v2,
		{ Position = UDim2.fromOffset(18, 16), Size = UDim2.new(1, -36, 0, 88), ZIndex = 6 },
		list3[1],
		list3[2],
		16
	)
	avatar(
		guiObject,
		tonumber(data.FromId) or 0,
		62,
		{ Position = UDim2.fromOffset(14, 13), ZIndex = 7 },
		fromUser,
		color2
	)
	Label(guiObject, "Gift received from", 18, {
		Position = UDim2.fromOffset(92, 14),
		Size = UDim2.new(1, -110, 0, 22),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = color2,
		ZIndex = 12,
	})
	Label(guiObject, "@" .. fromUser, 30, {
		Position = UDim2.fromOffset(92, 38),
		Size = UDim2.new(1, -110, 0, 36),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 12,
	})

	local v3, v4 = pendingText(data)
	local guiObject2 = card(
		v2,
		{ Position = UDim2.fromOffset(18, 116), Size = UDim2.new(1, -36, 0, 118), ZIndex = 6 },
		fromRGB(70, 74, 96),
		fromRGB(38, 40, 54),
		16
	)
	local object = new("Frame", {
		Position = UDim2.fromOffset(14, 12),
		Size = UDim2.fromOffset(94, 94),
		BackgroundTransparency = 1,
		ZIndex = 7,
	}, guiObject2)
	new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = glow,
		ImageColor3 = fromRGB(120, 200, 255),
		ImageTransparency = 0.35,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.9, 1.9),
		ZIndex = 7,
	}, object)
	local object2 = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = rays,
		ImageColor3 = color2,
		ImageTransparency = 0.45,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.6, 1.6),
		ZIndex = 7,
	}, object)
	local instance2 = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = gift,
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 9,
	}, object)
	Label(guiObject2, "THEY GAVE YOU", 15, {
		Position = UDim2.fromOffset(124, 16),
		Size = UDim2.new(1, -140, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = fromRGB(170, 200, 255),
		ZIndex = 12,
	})
	local label = Label(guiObject2, v3, 32, {
		Position = UDim2.fromOffset(124, 36),
		Size = UDim2.new(1, -140, 0, 38),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 12,
	})
	new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(fromRGB(255, 250, 210), fromRGB(255, 196, 60)) },
		label
	)
	Label(guiObject2, v4, 16, {
		Position = UDim2.fromOffset(124, 78),
		Size = UDim2.new(1, -140, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = fromRGB(214, 222, 242),
		ZIndex = 12,
	})
	local startTime = os.clock()
	local flag = false
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime
		object2.Rotation = elapsed * 28
		if not flag then
			instance2.Rotation = math.sin(elapsed * 5) * 6
				+ (if elapsed % 2.2 < 0.35 then math.sin(elapsed * 60) * 6 else 0)
		end
	end)
	instance.AncestryChanged:Connect(function()
		if not instance.Parent then renderSteppedConnection:Disconnect() end
	end)
	local debounce = false
	local button
	button = UIKit.Button(v2, {
		name = "Accept", text = "ACCEPT", textSize = 32, icon = gift, iconPx = 40, colors = { list2[1], list2[3] }, size = UDim2.fromOffset(280, 66),
		anchor = Vector2.new(0.5, 1), position = UDim2.new(0.5, 0, 1, -24), z = 14,
		onClick = function()
			if debounce then return end
			debounce = true
			button.setText("OPENING...")
			local result = fn(data.Id)
			if not result or not result.ok then
				debounce = false
				button.setText("ACCEPT")
				notice("TRY AGAIN", tostring(result and result.reason or "Couldn't open the gift right now"))
				return
			end

			flag = true
			instance2.Rotation = 0
			instance2.Size = UDim2.fromScale(0.8, 0.8)
			tween(instance2, 0.3, { Size = UDim2.fromScale(1.25, 1.25) }, Enum.EasingStyle.Back)
			button.setText("ACCEPTED!")
			UIFeedback.Play("Purchase")
			local result3 = ProductCatalog.Get(data.Key)
			PurchaseFx.Tier(math.max(
				PurchaseFx.PREMIUM_ROBUX or 99,
				tonumber(data.Robux) or result3 and result3.Robux or 0
			))
			task.delay(1.3, function()
				close()
				nextOne()
			end)
		end,
	})
	UIFeedback.Play("Purchase")
end
function GiftUI.Pending(options, callback)
	for _, option in ipairs(options or {}) do
		if type(option) == "table" and type(option.Id) == "string" and not idSet[option.Id] then
			idSet[option.Id] = true
			table.insert(list4, { option, callback })
		end
	end
	showNext()
end

return GiftUI