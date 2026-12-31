local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GroupService = game:GetService("GroupService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local NoticeBanner = require(Shared:WaitForChild("NoticeBanner"))
local CommunityChestConfig = require(Shared:WaitForChild("CommunityChestConfig"))
local success, result = pcall(function() return require(Shared:WaitForChild("ShopFxAssets")) end)
local CommunityChest = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommunityChest")

-- No community configured. Replace passive heartbeat popups with one
-- explicit interaction. A spin ticket is unrelated to group membership.
if CommunityChestConfig.GroupId == 0 then
	local busy = false
	local prompt
	local function sync()
		if prompt then
			prompt.Enabled = not busy and not LocalPlayer:GetAttribute("ExpeditionGift")
		end
	end
	local function claim()
		if busy or LocalPlayer:GetAttribute("ExpeditionGift") then
			return
		end
		busy = true
		sync()
		local ok, reply = pcall(function()
			return CommunityChest:InvokeServer("Dispatch")
		end)
		if ok and reply and reply.ok then
			UIFeedback.Play("Purchase")
			NoticeBanner.Show(
				"STILLE'S LETTER   •   +1 SPIN",
				"I hid six pages beyond the purple gate. Find them before the dragon does.",
				"ok",
				7
			)
		elseif not (ok and reply and reply.claimed) then
			NoticeBanner.Show("FREE CHEST", "Stand beside the chest and try again.", "info", 3)
		end
		task.wait(1)
		busy = false
		sync()
	end
	LocalPlayer:GetAttributeChangedSignal("ExpeditionGift"):Connect(sync)
	local api = Instance.new("BindableFunction")
	api.Name = "CommunityChestApi"
	api.OnInvoke = function(action)
		if action == "Open" or action == "Toggle" then
			task.spawn(claim)
		end
		return false
	end
	api.Parent = script
	while true do
		local pad =
			Workspace:WaitForChild("Map"):WaitForChild("Lobby"):WaitForChild("CommunityVault"):WaitForChild("ChestPad")
		if pad:IsDescendantOf(Workspace) then
			prompt = Instance.new("ProximityPrompt")
			prompt.Name = "StilleDispatch"
			prompt.RequiresLineOfSight = false
			prompt.MaxActivationDistance = 10
			prompt.ObjectText = "Stille's letter"
			prompt.ActionText = "Claim free spin"
			prompt.KeyboardKeyCode = Enum.KeyCode.E
			prompt.HoldDuration = 0.22
			prompt.Triggered:Connect(claim)
			sync()
			prompt.Parent = pad
			while pad:IsDescendantOf(Workspace) do
				pad.AncestryChanged:Wait()
			end
			prompt:Destroy()
			prompt = nil
		end
		task.wait(0.5)
	end
end
local new, ink, grad, studs = UIKit.new, UIKit.ink, UIKit.grad, UIKit.studs
local C = UIKit.C
local white = Color3.new(1, 1, 1)
local fromRGB = Color3.fromRGB
local gift = success and result.Gift or ""
local cashPile3 = success and result.CashPile3 or ""
local rays = success and result.Rays or ""
local glow = success and result.Glow or ""
local sparkle = success and result.Sparkle or ""

local function abbrev(x: number)
	return require(Shared:WaitForChild("NumberFormat")).Abbreviate(math.floor(x))
end
local function corner(p, offset)
	return new("UICorner", { CornerRadius = UDim.new(0, offset) }, p)
end
local function tw(instance, duration, goal, back, p)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(duration, back or Enum.EasingStyle.Quad, p or Enum.EasingDirection.Out),
		goal
	)
	tween:Play()
	return tween
end
local fn
local fn2

local gui = new("ScreenGui", {
	Name = "CommunityChestGui", ResetOnSpawn = false, IgnoreGuiInset = true, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, DisplayOrder = 8,
	Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)
local object = new("Frame", {
	Name = "Holder",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(1060, 600),
	BackgroundTransparency = 1,
}, gui)
local object2 = new("UIScale", { Name = "Fit" }, object)
local object3 = new(
	"Frame",
	{ Name = "Window", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = true },
	object
)
local object4 = new("UIScale", { Name = "Pop" }, object3)
local object5 = new("Frame", {
	Name = "Body",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = fromRGB(48, 48, 56),
	BorderSizePixel = 0,
	ZIndex = 1,
}, object3)
corner(object5, 18)
ink(object5, 6)
corner(studs(object5, 30, 0.86, 1), 18)
local object6 = new("Frame", {
	Name = "HeadClip",
	Size = UDim2.new(1, 0, 0, 84),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	ZIndex = 2,
}, object3)
corner(object6, 18)
local premiumHeader = UIKit.PremiumHeader(object6, {
	height = 102,
	z = 2,
	title = "",
	colors = { fromRGB(255, 232, 120), fromRGB(250, 190, 40), fromRGB(214, 128, 14) },
})
corner(premiumHeader.bar, 18)
new("Frame", {
	Name = "HeadLine",
	Position = UDim2.fromOffset(0, 81),
	Size = UDim2.new(1, 0, 0, 6),
	BackgroundColor3 = UIKit.INK,
	BorderSizePixel = 0,
	ZIndex = 4,
}, object3)
new("ImageLabel", {
	Name = "GiftIcon",
	BackgroundTransparency = 1,
	Image = gift,
	ScaleType = Enum.ScaleType.Fit,
	Size = UDim2.fromOffset(104, 104),
	Position = UDim2.fromOffset(-14, -22),
	Rotation = -8,
	ZIndex = 8,
}, object3)
local _, v = UIKit.Label(object3, "COMMUNITY REWARD", 58, {
	Name = "Title",
	TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(100, 0),
	Size = UDim2.new(1, -200, 0, 84),
	ZIndex = 8,
})
v.Thickness = 6
UIKit.Close(object3, {
	px = 70,
	anchor = Vector2.new(0.5, 0.5),
	position = UDim2.new(1, -16, 0, 14),
	z = 20,
	onClick = function() fn2(true) end,
})

local object7 = new("Frame", {
	Name = "Reward",
	Position = UDim2.fromOffset(22, 102),
	Size = UDim2.new(0, 560, 1, -124),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 3,
}, object3)
corner(object7, 16)
grad(object7, fromRGB(52, 76, 58), fromRGB(24, 34, 30))
ink(object7, 4.5)
local studs2 = studs(object7, 26, 0.88, 3)
corner(studs2, 16)
local object8 = new("ImageLabel", {
	Name = "Rays", BackgroundTransparency = 1, Image = rays, ImageColor3 = fromRGB(255, 236, 150), ImageTransparency = 0.6, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0, 175), Size = UDim2.fromOffset(520, 520), ZIndex = 3,
}, object7)
local guiObject = new("ImageLabel", {
	Name = "Glow", BackgroundTransparency = 1, Image = glow, ImageColor3 = fromRGB(140, 255, 120), ImageTransparency = 0.45, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.27, 0, 0, 158), Size = UDim2.fromOffset(250, 230), ZIndex = 3,
}, object7)
local guiObject2 = new("ImageLabel", {
	Name = "GlowEpic", BackgroundTransparency = 1, Image = glow, ImageColor3 = fromRGB(190, 110, 255), ImageTransparency = 0.3, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.73, 0, 0, 158), Size = UDim2.fromOffset(280, 260), ZIndex = 3,
}, object7)
local guiObject3 = UIKit.Label(object7, "FREE COMMUNITY GIFT", 28, {
	Name = "Tag",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 12),
	Size = UDim2.new(1, -40, 0, 34),
	TextColor3 = fromRGB(255, 232, 120),
	ZIndex = 6,
})

local object9 = new("ImageLabel", {
	Name = "Cash", BackgroundTransparency = 1, Image = cashPile3, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.27, 0, 0, 158), Size = UDim2.fromOffset(200, 176), ZIndex = 4,
}, object7)
local instance = new("UIScale", {}, object9)
local guiObject4 = UIKit.Label(object7, "+$0", 46, {
	Name = "CashText",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.27, 0, 0, 252),
	Size = UDim2.fromOffset(250, 50),
	ZIndex = 6,
})
grad(guiObject4, fromRGB(200, 255, 120), fromRGB(70, 200, 40))
guiObject4:FindFirstChildOfClass("UIStroke").Thickness = 5
local function syncCash()
	guiObject4.Text = "+$" .. abbrev(CommunityChestConfig.Cash)
end

local instance2 = new("ViewportFrame", {
	Name = "Mystery", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.73, 0, 0, 158), Size = UDim2.fromOffset(230, 210),
	Ambient = Color3.new(0, 0, 0), LightColor = Color3.new(0, 0, 0), LightDirection = Vector3.new(0, -1, 0), ImageColor3 = Color3.new(0, 0, 0),
	ZIndex = 4,
}, object7)
local instance3 = UIKit.Label(object7, "?", 104, {
	Name = "Question",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.73, 0, 0, 158),
	Size = UDim2.fromOffset(120, 130),
	ZIndex = 7,
})
pcall(function()
	instance3.FontFace = Font.new(
		"rbxasset://fonts/families/LuckiestGuy.json",
		Enum.FontWeight.Regular,
		Enum.FontStyle.Normal
	)
end)
instance3:FindFirstChildOfClass("UIStroke").Thickness = 7
local instance4 = new("UIScale", {}, instance3)
local instance5 = UIKit.Label(object7, "MYSTERY ANIMAL", 34, {
	Name = "MysteryText",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.73, 0, 0, 252),
	Size = UDim2.fromOffset(270, 50),
	ZIndex = 6,
})
instance5:FindFirstChildOfClass("UIStroke").Thickness = 5
local guiObjects = {}
for i, v2 in ipairs({ { 0.08, 92 }, { 0.46, 70 }, { 0.54, 226 }, { 0.93, 96 } }) do
	guiObjects[i] = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = sparkle,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(v2[1], 0, 0, v2[2]),
		Size = UDim2.fromOffset(30, 30),
		ZIndex = 5,
		ImageTransparency = 1,
	}, object7)
end
local object10 = new("Frame", {
	Name = "ClaimWrap",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -22),
	Size = UDim2.fromOffset(330, 86),
	BackgroundTransparency = 1,
	ZIndex = 6,
}, object7)
local instance6 = new("UIScale", {}, object10)
local button = UIKit.Button(object10, {
	name = "Claim",
	size = UDim2.fromScale(1, 1),
	colors = C.Green,
	text = "CLAIM!",
	textSize = 46,
	z = 7,
	click = false,
	onClick = function() fn() end,
})

local v2 = 0
local function mountSilhouette(childName: string): boolean
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local pets = assets and assets:FindFirstChild("Pets")
	local model = pets and pets:FindFirstChild(childName)
	if not model or not model:IsA("Model") then return false end
	local worldModel = instance2:FindFirstChildOfClass("WorldModel") or new("WorldModel", {}, instance2)
	worldModel:ClearAllChildren()
	local clone = model:Clone()
	for _, descendant in ipairs(clone:GetDescendants()) do
		if descendant:IsA("BasePart") then descendant.Anchored = true end
		if
			descendant:IsA("Script")
			or descendant:IsA("LocalScript")
			or descendant:IsA("ParticleEmitter")
			or descendant:IsA("Beam")
			or descendant:IsA("Trail")
			or descendant:IsA("Light")
			or descendant:IsA("BillboardGui")
			or descendant:IsA("SurfaceGui")
		then
			descendant:Destroy()
		end
	end
	local cframe, size = clone:GetBoundingBox()
	clone:PivotTo(clone:GetPivot() - cframe.Position)
	clone.Parent = worldModel
	local currentCamera = instance2.CurrentCamera or new("Camera", { FieldOfView = 34 }, instance2)
	instance2.CurrentCamera = currentCamera
	local v = size.Magnitude / 2 / 0.3057306814586604 * 0.62
	local lookVector = (CFrame.Angles(0, math.rad(205), 0) * CFrame.Angles(math.rad(-10), 0, 0)).LookVector
	currentCamera.CFrame = CFrame.lookAt(-lookVector * v, Vector3.zero)
	return true
end
local function nextSilhouette()
	local petPool = CommunityChestConfig.PetPool or {}
	for _ = 1, #petPool do
		v2 = v2 % #petPool + 1
		if mountSilhouette(petPool[v2]) then return end
	end
end

local object11 = new("Frame", {
	Name = "Steps",
	Position = UDim2.fromOffset(600, 102),
	Size = UDim2.new(1, -622, 1, -124),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, object3)
new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, object11)
local function stepCard(
	layoutOrder: number,
	p: string,
	p2: string,
	textColors,
	image: string,
	p3: string?,
	backgroundColor: Color3?
)
	local object = new("Frame", {
		Name = "Step" .. layoutOrder,
		Size = UDim2.new(1, 0, 0, 150),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		LayoutOrder = layoutOrder,
		ZIndex = 3,
	}, object11)
	corner(object, 14)
	grad(object, fromRGB(64, 68, 86), fromRGB(40, 42, 56))
	local object12 = new("UIStroke", {
		Thickness = 4,
		Color = white,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, object)
	grad(object12, textColors[1], textColors[2])
	local studs3 = studs(object, 22, 0.9, 3)
	corner(studs3, 14)
	UIKit.Label(object, p, 36, {
		Name = "Num",
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(14, 4),
		Size = UDim2.fromOffset(40, 44),
		TextColor3 = textColors[1],
		ZIndex = 5,
	})
	UIKit.Label(object, p2, 28, {
		Name = "Text",
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(50, 4),
		Size = UDim2.new(1, -168, 0, 44),
		TextScaled = true,
		ZIndex = 5,
	})
	if p3 then
		local object13 = new("Frame", {
			Name = "Chip",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 12),
			Size = UDim2.fromOffset(104, 28),
			BackgroundColor3 = backgroundColor,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, object)
		corner(object13, 14)
		ink(object13, 2.5)
		UIKit.Label(object13, p3, 17, { Size = UDim2.fromScale(1, 1), ZIndex = 6 })
	end
	local object13 = new("ImageLabel", {
		Name = "Shot", Image = image, ScaleType = Enum.ScaleType.Crop, Position = UDim2.fromOffset(14, 52), Size = UDim2.new(1, -28, 0, 86),
		BackgroundColor3 = fromRGB(14, 14, 18), BorderSizePixel = 0, ZIndex = 4,
	}, object)
	corner(object13, 10)
	new("UIStroke", { Thickness = 2.5, Color = fromRGB(10, 10, 14) }, object13)
	return object
end
stepCard(
	1,
	"1.",
	"Like Spear an Egg!",
	{ fromRGB(120, 220, 255), fromRGB(40, 140, 255) },
	"rbxassetid://85493634184483",
	nil,
	nil
)
stepCard(
	2,
	"2.",
	"Join " .. CommunityChestConfig.GroupName .. "!",
	{ fromRGB(255, 240, 120), fromRGB(120, 230, 60) },
	"rbxassetid://112901595933547",
	"REQUIRED",
	fromRGB(60, 170, 50)
)
stepCard(
	3,
	"3.",
	"Favorite Spear an Egg!",
	{ fromRGB(255, 220, 90), fromRGB(255, 140, 40) },
	"rbxassetid://90481290935853",
	nil,
	nil
)

local debounce = false
local flag = false
local flag2 = false
local communityChestClaimed = LocalPlayer:GetAttribute("CommunityChestClaimed") == true
local renderSteppedConnection
local tween

local function setClaimed(claimed: boolean)
	communityChestClaimed = claimed
	if claimed then
		button.setText("CLAIMED")
		button.setColors(C.Grey)
		guiObject3.Text = "THANK YOU FOR SUPPORTING US!"
		if tween then
			tween:Cancel()
			tween = nil
		end
		instance6.Scale = 1
	else
		button.setText("CLAIM!")
		button.setColors(C.Green)
		guiObject3.Text = "FREE COMMUNITY GIFT"
	end
end
LocalPlayer:GetAttributeChangedSignal("CommunityChestClaimed")
	:Connect(function() setClaimed(LocalPlayer:GetAttribute("CommunityChestClaimed") == true) end)
setClaimed(communityChestClaimed)
syncCash()


local function invoke(p: string)
	local success, result = pcall(function() return CommunityChest:InvokeServer(p) end)
	if success and type(result) == "table" then return result end
	return nil
end

local function promptJoin()
	LocalPlayer:SetAttribute("CommunityPromptOpen", true)
	local success, result = pcall(function()
		return GroupService:PromptJoinAsync(CommunityChestConfig.GroupId)
	end)
	LocalPlayer:SetAttribute("CommunityPromptOpen", nil)
	if not success then return nil end
	return if typeof(result) == "EnumItem" then result.Name else tostring(result)
end

local function promptFavorite()
	local AvatarEditorService = game:GetService("AvatarEditorService")
	local promptSetFavoriteCompleted = false
	local promptSetFavoriteCompletedConnection = AvatarEditorService.PromptSetFavoriteCompleted:Connect(function()
		promptSetFavoriteCompleted = true
	end)
	LocalPlayer:SetAttribute("CommunityPromptOpen", true)
	local success = pcall(function()
		AvatarEditorService:PromptSetFavorite(game.PlaceId, Enum.AvatarItemType.Asset, true)
	end)
	if success then
		local startTime = os.clock()
		while not promptSetFavoriteCompleted and os.clock() - startTime < 25 do
			task.wait(0.1)
		end
	end
	LocalPlayer:SetAttribute("CommunityPromptOpen", nil)
	promptSetFavoriteCompletedConnection:Disconnect()
end

fn = function()
	if flag2 or communityChestClaimed then
		if communityChestClaimed then
			NoticeBanner.Show("ALREADY CLAIMED", "You already got the Community Reward. Thank you!", "info")
		end
		return
	end
	flag2 = true
	UIFeedback.Play("Click")
	button.setText("...")
	local success, result = pcall(function()
		local result = invoke("State")
		if not result or not result.ok then
			NoticeBanner.Show("COULDN'T CLAIM", "Please try again in a moment", "warn")
		elseif result.claimed then
			setClaimed(true)
		else
			if not result.member then
				local result2 = promptJoin()
				if result2 == nil then
					NoticeBanner.Show(
						"JOIN " .. string.upper(CommunityChestConfig.GroupName),
						"Join the community on Roblox, then press CLAIM again",
						"info",
						4
					)
					return
				elseif result2 == "JoinRequestPending" then
					NoticeBanner.Show("REQUEST SENT", "Press CLAIM again once your join request is accepted", "info", 4)
					return
				elseif result2 ~= "Joined" and result2 ~= "AlreadyMember" then
					NoticeBanner.Show(
						"JOIN TO CLAIM",
						"Join " .. CommunityChestConfig.GroupName .. " to get the Community Reward",
						"info",
						4
					)
					return
				end
			end
			promptFavorite()
			local result2 = invoke("Claim")
			if result2 and result2.ok then
				setClaimed(true)
				UIFeedback.Play("Purchase")
				NoticeBanner.Show(
					"COMMUNITY REWARD!",
					"+$" .. abbrev(tonumber(result2.cash) or 0)
						.. (if result2.petName then " and " .. tostring(result2.petName) .. "!" else "!")
						.. " Thank you!",
					"ok",
					4
				)
				instance.Scale = 1.25
				tw(instance, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
				instance4.Scale = 1.35
				tw(instance4, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
			elseif result2 and result2.reason == "claimed" then
				setClaimed(true)
			elseif result2 and result2.reason == "full" then
				NoticeBanner.Show("BACKPACK FULL", "Make room for your new animal, then press CLAIM again", "warn", 4)
			elseif result2 and result2.reason == "notMember" then
				NoticeBanner.Show(
					"ALMOST THERE",
					"Roblox is still adding you to " .. CommunityChestConfig.GroupName
						.. ". Try CLAIM again in a moment",
					"info",
					4
				)
			elseif not result2 or result2.reason ~= "busy" then
				NoticeBanner.Show("COULDN'T CLAIM", "Please try again in a moment", "warn")
			end
		end
	end)
	if not success then warn("[CommunityChest]", result) end
	flag2 = false
	if not communityChestClaimed then button.setText("CLAIM!") end
end

local function fitNow()
	local size = gui.AbsoluteSize
	if size.X < 10 then size = Workspace.CurrentCamera.ViewportSize end
	local v = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	local v3 = if size.Y < 560 then 0.9 else 0.86
	object2.Scale = math.clamp(math.min(size.X * 0.94 / 1060, size.Y * v3 / 600), if v then 0.42 else 0.36, 1.1)
	object.Position = UDim2.fromScale(0.5, 0.5)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	if gui.Enabled then fitNow() end
end)

local function startIdle()
	if renderSteppedConnection then renderSteppedConnection:Disconnect() end
	local startTime = os.clock()
	local duration = 0
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		local elapsed = os.clock() - startTime
		object8.Rotation = (object8.Rotation + dt * 14) % 360
		guiObject.ImageTransparency = math.sin(elapsed * 2.2) * 0.1 + 0.45
		guiObject2.ImageTransparency = math.sin(elapsed * 2.2 + 1.5) * 0.12 + 0.3
		object9.Position = UDim2.new(0.27, 0, 0, math.sin(elapsed * 1.8) * 5 + 158)
		instance2.Position = UDim2.new(0.73, 0, 0, math.sin(elapsed * 1.8 + 1.4) * 5 + 158)
		instance3.Rotation = math.sin(elapsed * 2.4) * 6
		for i, guiObject5 in ipairs(guiObjects) do
			local remainder = (elapsed * 0.7 + i * 0.27) % 1
			guiObject5.ImageTransparency = 1 - math.sin(remainder * math.pi) * 0.9
			guiObject5.Rotation = remainder * 90
		end
		if elapsed >= duration then
			duration = elapsed + 2.4
			nextSilhouette()
		end
	end)
	if not communityChestClaimed then
		instance6.Scale = 1
		tween = TweenService:Create(
			instance6,
			TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Scale = 1.06 }
		)
		tween:Play()
	end
end
local function stopIdle()
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
	if tween then
		tween:Cancel()
		tween = nil
	end
	local worldModel = instance2:FindFirstChildOfClass("WorldModel")
	if worldModel then worldModel:ClearAllChildren() end
end

local count = 0
local function openMenu()
	if debounce or LocalPlayer:GetAttribute("IsThrowing") == true then return end
	debounce = true
	MenuMotion.Opened("CommunityChest")
	count += 1
	fitNow()
	gui.Enabled = true
	fitNow()
	task.defer(fitNow)
	setClaimed(LocalPlayer:GetAttribute("CommunityChestClaimed") == true)
	pcall(function() UIFeedback.Open("ShopOpen") end)
	pcall(function() UIFeedback.Focus(true) end)
	MenuMotion.PlayOpen(object4)
	pcall(function() UIFeedback.PopText(gui, 0.3) end)
	startIdle()
end
fn2 = function(flag3: boolean?)
	if not debounce then return end
	debounce = false
	if flag3 then flag = true end
	count += 1
	local thisCount = count
	pcall(function() UIFeedback.Close("ShopClose") end)
	pcall(function() UIFeedback.Focus(false) end)
	MenuMotion.Closed("CommunityChest")
	MenuMotion.PlayClose(object4, nil, function()
		if debounce or count ~= thisCount then return end
		gui.Enabled = false
		stopIdle()
	end)
end
MenuMotion.Register("CommunityChest", { gui = gui, close = function() fn2(true) end })
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") == true then fn2() end
end)

local v3 = 7.1
local v4 = 7.8
local chestPad
local flag3 = false
local flow
task.spawn(function()
	while not chestPad do
		local map = Workspace:FindFirstChild("Map")
		local lobby = map and map:FindFirstChild("Lobby")
		local communityVault = lobby and lobby:FindFirstChild("CommunityVault")
		chestPad = communityVault and communityVault:FindFirstChild("ChestPad")
		if not chestPad then task.wait(1) end
	end
	local currentChestPad = chestPad
	local padGui = currentChestPad:FindFirstChild("PadGui")
	local edge = padGui and padGui:FindFirstChild("Edge")
	local scale = if edge and edge:IsA("GuiObject") then edge.Size.X.Scale else 0.84
	v3 = math.min(currentChestPad.Size.X, currentChestPad.Size.Z) * scale / 2 + 1.1
	v4 = v3 + 0.7
	flow = padGui and padGui:FindFirstChild("Flow", true)
end)
local elapsed = 0
local sum = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 0.1 then return end
	sum += elapsed
	elapsed = 0
	local currentChestPad = chestPad
	local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not currentChestPad or not currentChestPad.Parent or not humanoidRootPart then return end
	local offset = humanoidRootPart.Position - currentChestPad.Position
	local vector2 = Vector2.new(offset.X, offset.Z)
	local magnitude = vector2.Magnitude
	if flow and magnitude < 120 then flow.Rotation = sum * 40 % 360 end
	local flag4 = offset.Y > -2 and offset.Y < 8 and magnitude <= (if flag3 then v4 else v3)
	if flag4 and not flag3 then
		flag3 = true
		if not flag and not debounce then openMenu() end
	elseif not flag4 and flag3 then
		flag3 = false
		flag = false
		fn2()
	end
end)

local object12 = new("BindableFunction", { Name = "CommunityChestApi" }, script)
function object12.OnInvoke(kind: string)
	if kind == "Open" then
		openMenu()
	elseif kind == "Close" then
		fn2()
	elseif kind == "Toggle" then
		if debounce then
			fn2()
		else
			openMenu()
		end
	end
	return debounce
end