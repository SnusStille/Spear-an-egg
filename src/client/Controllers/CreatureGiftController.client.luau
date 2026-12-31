local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local NoticeBanner = require(Shared:WaitForChild("NoticeBanner"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local MutationConfig = require(Shared:WaitForChild("MutationConfig"))
local NotificationQueue = require(Shared:WaitForChild("NotificationQueue"))
local success, result = pcall(function() return require(Shared:WaitForChild("ShopFxAssets")) end)
local result2 = if success then result else {}
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CreatureGift = Remotes:WaitForChild("CreatureGift")
local CreatureGiftEvent = Remotes:WaitForChild("CreatureGiftEvent")

local new, Label = UIKit.new, UIKit.Label
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(18, 18, 22)
local fromRGB = Color3.fromRGB
local gift = result2.Gift or ""
local rays = result2.Rays or "rbxassetid://123060663233106"
local glow = result2.Glow or "rbxassetid://90975140206299"
local blue = { fromRGB(120, 210, 255), fromRGB(60, 160, 255), fromRGB(30, 104, 230) }
local green = { fromRGB(150, 255, 96), fromRGB(84, 222, 58), fromRGB(40, 168, 44) }
local list = { fromRGB(255, 120, 110), fromRGB(236, 60, 52), fromRGB(176, 24, 28) }
local grey = { fromRGB(200, 200, 210), fromRGB(140, 140, 156), fromRGB(90, 90, 104) }
local amber = { fromRGB(255, 214, 110), fromRGB(246, 164, 40), fromRGB(196, 110, 16) }
local color2 = fromRGB(255, 214, 90)

local ProximityPromptService = game:GetService("ProximityPromptService")

local function tween(instance, duration, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end
local function invoke(p: string, p2)
	local success, result = pcall(function() return CreatureGift:InvokeServer(p, p2) end)
	return if success and type(result) == "table" then result else { ok = false, reason = "error" }
end
local dict = {
	disabled = { "GIFTING UNAVAILABLE", "Creature gifting isn't open yet" },
	cooldown = { "SLOW DOWN", "Wait a few seconds before gifting again" },
	slow = { "SLOW DOWN", "Wait a moment and try again" },
	far = { "TOO FAR AWAY", "Stand next to the player you want to gift" },
	notheld = { "HOLD THE CREATURE", "Carry the creature you want to gift" },
	busyself = { "NOT RIGHT NOW", "Finish your throw or training first" },
	self = { "NOT POSSIBLE", "You can't gift yourself" },
	giftsoff = { "GIFTS TURNED OFF", "Turn on Creature Gifts in Settings" },
	recipient_throwing = { "PLAYER IS THROWING", "Wait until they're back from their throw" },
	recipient_off = { "GIFTS TURNED OFF", "This player doesn't accept gifts" },
	locked = { "CREATURE LOCKED", "Your creature is locked - unlock it first" },
	placed = { "ON YOUR PLOT", "Remove it from your plot first" },
	equipped = { "IN USE", "Unequip it first" },
	provenance = { "CAN'T BE GIFTED", "Bought, Void-paid or older creatures can't be gifted" },
	notgiftable = { "CAN'T BE GIFTED", "This creature can't be gifted" },
	notowned = { "NOT AVAILABLE", "That creature isn't in your inventory any more" },
	tutorial = { "FINISH THE TUTORIAL", "Complete the tutorial to gift creatures" },
	recipient_tutorial = { "THEY'RE STILL LEARNING", "They need to finish the tutorial first" },
	recipient_world = { "WORLD LOCKED", "This player must unlock a later world before receiving this creature!" },
	recipient_full = { "THEIR INVENTORY IS FULL", "They have no room for another creature" },
	recipient_notready = { "NOT READY", "Their data is still loading" },
	policy = { "GIFTING UNAVAILABLE", "Roblox doesn't allow gifts for one of you two (age or country)" },
	busy = { "BUSY", "One of you is already in a gift" },
	offline = { "PLAYER LEFT", "That player isn't here any more" },
	nooffer = { "GIFT GONE", "This gift is no longer available" },
	expired = { "GIFT EXPIRED", "The offer ran out of time" },
	save = { "TEMPORARY PROBLEM", "Couldn't save right now - nothing was moved" },
	inbox = { "TEMPORARY PROBLEM", "Couldn't reach the gift service - nothing was moved" },
	aborted = { "GIFT CANCELLED", "Nothing was moved" },
	error = { "TEMPORARY PROBLEM", "Try again in a moment" },
	bad = { "NOT POSSIBLE", "That gift isn't valid" },
}
local function reasonText(reason)
	local entry = dict[tostring(reason)]
	if entry then return entry[1], entry[2] end
	return "COULDN'T GIFT", "Try again in a moment"
end
local function notice(p: string, p2: string?, value: string?)
	pcall(NoticeBanner.Show, p, p2, value or "info")
end

local function corner(p, offset)
	new("UICorner", { CornerRadius = UDim.new(0, offset) }, p)
end
local function seq(list): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], item[2]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function gloss(guiObject, offset, value: number?, zIndex)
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
local function rim(guiObject, p, transparency, value: number?, zIndex)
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
	new(
		"UIStroke",
		{
			Thickness = 2,
			Color = white,
			Transparency = transparency or 0.55,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		},
		object
	)
	return object
end
local function outlineOverlay(p, p2, thickness, zIndex, transparency)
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
local function card(p, items, p2, p3, value: number?)
	local offset = value or 16
	local guiObject = new("Frame", { BackgroundColor3 = white, BorderSizePixel = 0 }, p)
	for k, item in pairs(items) do
		guiObject[k] = item
	end
	corner(guiObject, offset)
	UIKit.grad(guiObject, p2, p3)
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
local function avatar(p, userId: number, p2: number, options, value: string?, color: Color3?)
	local guiObject = new("Frame", { Size = UDim2.fromOffset(p2, p2), BackgroundTransparency = 1 }, p)
	for k, option in pairs(options or {}) do
		guiObject[k] = option
	end
	local zIndex = guiObject.ZIndex
	new("ImageLabel", {
		BackgroundTransparency = 1, Image = glow, ImageColor3 = color or color2, ImageTransparency = 0.45, AnchorPoint = Vector2.new(0.5, 0.5),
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
		{ Thickness = math.max(3, p2 / 16), Color = color or color2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		object
	)
	local guiObject2 = new("ImageLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Image = "",
		ZIndex = zIndex + 2,
	}, object)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, guiObject2)
	task.spawn(function()
		local image = headshot(userId)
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

local count = 0
local function toast(text: string, p: string, text2: string, list, userId: number?, value: string?, value2: number?)
	count += 1
	local thisCount = count
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local creatureGiftToastGui = playerGui:FindFirstChild("CreatureGiftToastGui")
	if creatureGiftToastGui then creatureGiftToastGui:Destroy() end
	local instance = new("ScreenGui", {
		Name = "CreatureGiftToastGui",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 61,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, playerGui)
	local height = GuiService.TopbarInset.Height
	local currentCamera = workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	local object = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, height + 10),
		Size = UDim2.fromOffset(480, 104),
		BackgroundTransparency = 1,
	}, instance)
	new("UIScale", { Scale = math.clamp(math.min((vector.X - 20) / 480, vector.Y / 720), 0.55, 1) }, object)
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
	gloss(object2, 20, 0.6, 2)
	local object4 = new("Frame", {
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(80, 80),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, object2)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, object4)
	UIKit.grad(object4, fromRGB(40, 46, 70), fromRGB(16, 18, 30))
	new("UIStroke", { Thickness = 3, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object4)
	local object5 = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = rays,
		ImageColor3 = color2,
		ImageTransparency = 0.35,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.3, 1.3),
		ZIndex = 4,
	}, object4)
	local object6 = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = gift,
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.78, 0.78),
		ZIndex = 5,
	}, object4)
	local label = Label(object2, text, 30, {
		Position = UDim2.fromOffset(106, 10),
		Size = UDim2.new(1, -190, 0, 36),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
	})
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(white, fromRGB(255, 238, 170)) }, label)
	local label2 = Label(object2, p, 19, {
		Position = UDim2.fromOffset(106, 46),
		Size = UDim2.new(1, -190, 0, 22),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = fromRGB(255, 238, 150),
		ZIndex = 6,
	})
	local label3 = Label(object2, text2, 16, {
		Position = UDim2.fromOffset(106, 70),
		Size = UDim2.new(1, -190, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = fromRGB(235, 242, 255),
		ZIndex = 6,
	})

	for _, label4 in ipairs({ label2, label3 }) do
		if typeof(label4) == "Instance" and label4:IsA("TextLabel") and label4.Text ~= "" then
			local success, result = pcall(function() return game:GetService("TextService") end)
			while
				success
				and label4.TextSize > 12
				and result:GetTextSize(label4.Text, label4.TextSize, label4.Font, Vector2.new(10000, 100)).X > 286
			do
				label4.TextSize -= 1
			end
		end
	end
	if userId then
		avatar(
			object2,
			userId,
			58,
			{ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0), ZIndex = 6 },
			value,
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
		object5.Rotation = elapsed * 40
		object6.Rotation = math.sin(elapsed * 4) * 8
	end)
	task.delay(value2 or 3.4, function()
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

local function failToast(reason, id: number?, value: string?, world, flag: boolean?)
	local v, v2 = reasonText(reason)
	local text = ""
	if reason == "recipient_world" and type(world) == "string" and world ~= "" then
		v2 = if flag then ("You must unlock %s"):format(world) else ("This player must unlock %s"):format(world)
		text = "before receiving this creature!"
	end
	toast(v, v2, text, grey, id, value)
end

local flag = false
for _, key in ipairs({ "PromptProductPurchaseRequested", "PromptGamePassPurchaseRequested", "PromptPurchaseRequested" }) do
	pcall(function() MarketplaceService[key]:Connect(function() flag = true end) end)
end
for _, key in ipairs({ "PromptProductPurchaseFinished", "PromptGamePassPurchaseFinished", "PromptPurchaseFinished" }) do
	pcall(function() MarketplaceService[key]:Connect(function() flag = false end) end)
end
local childNames = { "GiftReceivedGui", "GiftPickGui", "GiftConfirmGui", "PurchaseRewardGui" }
local function screenFree(): boolean
	if not NotificationQueue.Free() then return false end
	if flag or GuiService.MenuIsOpen then return false end
	if
		LocalPlayer:GetAttribute("EngagementPromptOpen") == true
		or LocalPlayer:GetAttribute("CommunityPromptOpen") == true
	then
		return false
	end
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui then
		for _, childName in ipairs(childNames) do
			local screenGui = playerGui:FindFirstChild(childName)
			if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then return false end
		end
	end
	return true
end

local v
local creatureGiftPromptsByPlayer = {}
local function heldGiftable()
	if ReplicatedStorage:GetAttribute("CreatureGiftEnabled") ~= true then return nil end
	local carriedPetUid = LocalPlayer:GetAttribute("CarriedPetUid")
	if type(carriedPetUid) ~= "string" or carriedPetUid == "" then return nil end

	local petInventory = LocalPlayer:FindFirstChild("PetInventory")
	local child = petInventory and petInventory:FindFirstChild(carriedPetUid, true)
	if not child then return nil end
	if LocalPlayer:GetAttribute("IsThrowing") == true or LocalPlayer:GetAttribute("IsTraining") == true then
		return nil
	end
	return carriedPetUid
end
local debounce = false
local function sendOffer(player)
	if debounce then return end
	local uid = heldGiftable()
	if not uid then return end
	debounce = true
	local result = invoke("Offer", { To = player.UserId, Uid = uid })
	debounce = false
	if result.ok then
		v = { Id = result.Id, Expires = result.Expires, ToId = result.ToId, ToName = result.ToName }
		UIFeedback.Play("Click")
		toast(
			"GIFT OFFER SENT!",
			tostring(result.Name or "Your creature"),
			"Waiting for " .. tostring(result.ToName) .. " to accept...",
			blue,
			result.ToId,
			result.ToName,
			3.2
		)
	else
		failToast(result.reason, player.UserId, player.DisplayName, result.World)
	end
end

local function inThrowArea(position: Vector3): boolean
	local map = workspace:FindFirstChild("Map")
	local field = map and map:FindFirstChild("Field")
	local throwLine = field and field:FindFirstChild("ThrowLine")
	if not throwLine then return false end
	local zoneGround = throwLine:FindFirstChild("ZoneGround")
	for _, part in ipairs({
		throwLine:FindFirstChild("WhiteLine"),
		zoneGround and zoneGround:FindFirstChild("ZoneGrass"),
		throwLine:FindFirstChild("ThrowZone"),
	}) do
		if part and part:IsA("BasePart") then
			local localPoint = part.CFrame:PointToObjectSpace(position)
			local halfSize = part.Size / 2
			if
				math.abs(localPoint.X) <= halfSize.X + 1.5
				and math.abs(localPoint.Z) <= halfSize.Z + 1.5
				and localPoint.Y >= -halfSize.Y - 3
				and localPoint.Y <= halfSize.Y + 12
			then
				return true
			end
		end
	end
	return false
end
local function throwBusy(player, p)
	if player:GetAttribute("IsThrowing") == true or player:GetAttribute("IsTraining") == true then
		return true
	end
	return p ~= nil and inThrowArea(p.Position)
end
local function torsoOf(character): Instance?
	if not character then return nil end
	return character:FindFirstChild("UpperTorso")
		or character:FindFirstChild("Torso")
		or character:FindFirstChild("HumanoidRootPart")
end
local function ensurePrompt(player)
	local parent = torsoOf(player.Character)
	if not parent then return nil end
	local creatureGiftPrompt = creatureGiftPromptsByPlayer[player]
	if creatureGiftPrompt and creatureGiftPrompt.Parent == parent then return creatureGiftPrompt end
	if creatureGiftPrompt then creatureGiftPrompt:Destroy() end
	local creatureGiftPrompt2 = Instance.new("ProximityPrompt")
	creatureGiftPrompt2.Name = "CreatureGiftPrompt"
	creatureGiftPrompt2.ActionText = "Gift"
	creatureGiftPrompt2.ObjectText = ""
	creatureGiftPrompt2.KeyboardKeyCode = Enum.KeyCode.E
	creatureGiftPrompt2.GamepadKeyCode = Enum.KeyCode.ButtonX
	creatureGiftPrompt2.HoldDuration = 0.75
	creatureGiftPrompt2.MaxActivationDistance = 9
	creatureGiftPrompt2.RequiresLineOfSight = false
	creatureGiftPrompt2.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
	creatureGiftPrompt2.Style = Enum.ProximityPromptStyle.Default
	creatureGiftPrompt2.UIOffset = Vector2.zero
	creatureGiftPrompt2.Enabled = false
	creatureGiftPrompt2.Triggered:Connect(function() sendOffer(player) end)
	creatureGiftPrompt2.Parent = parent
	creatureGiftPromptsByPlayer[player] = creatureGiftPrompt2
	return creatureGiftPrompt2
end
Players.PlayerRemoving:Connect(function(player)
	local creatureGiftPrompt = creatureGiftPromptsByPlayer[player]
	creatureGiftPromptsByPlayer[player] = nil
	if creatureGiftPrompt then creatureGiftPrompt:Destroy() end
end)

task.spawn(function()
	while true do
		task.wait(0.15)
		local v2 = LocalPlayer:GetAttribute("CreatureGifts") ~= false
			and heldGiftable() ~= nil
			and screenFree()
			and not debounce
			and not (v and workspace:GetServerTimeNow() < (v.Expires or 0))
		local torso = torsoOf(LocalPlayer.Character)
		local foundPlayer
		local minDistance = 9.5
		if v2 and torso and throwBusy(LocalPlayer, torso) then
			v2 = false
		end
		if v2 and torso then
			for _, player in ipairs(Players:GetPlayers()) do
				if player ~= LocalPlayer then
					local torso2 = torsoOf(player.Character)
					local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
					if
						torso2
						and humanoid
						and humanoid.Health > 0
						and player:GetAttribute("CreatureGifts") ~= false
						and not throwBusy(player, torso2)
					then
						local distance = (torso2.Position - torso.Position).Magnitude
						if distance < minDistance then
							foundPlayer = player
							minDistance = distance
						end
					end
				end
			end
		end
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer then
				local prompt
				if player == foundPlayer then
					prompt = ensurePrompt(player)
				else
					prompt = creatureGiftPromptsByPlayer[player]
				end
				local enabled = player == foundPlayer
				if prompt and prompt.Enabled ~= enabled then prompt.Enabled = enabled end
			end
		end
	end
end)

local function rarityColors(rarity: string)
	local rarity2 = PetConfig.GetRarity(rarity)
	if rarity2 then return rarity2.Color, rarity2.Dark end
	return fromRGB(110, 120, 140), fromRGB(50, 56, 70)
end
local byRarity = { Legendary = 1, Mythic = 2, Secret = 3, Divine = 4, Cosmic = 4 }
local function mountPreview(parent, childName: string, size: string?, visual: string?)
	local pets = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Pets")
	local model = pets and pets:FindFirstChild(childName)
	if not model or not model:IsA("Model") then return nil end
	local clone = require(Shared:WaitForChild("ViewportModelCache")).Clone(model)
	local _, size2 = clone:GetBoundingBox()
	local max = math.max(size2.X, size2.Y, size2.Z)
	if max > 0 then pcall(function() clone:ScaleTo(clone:GetScale() * (6 / max)) end) end

	local size3 = MutationConfig.GetSize and MutationConfig.GetSize(size or "Normal")
	local v = (size3 and size3.Scale or 1) ^ 0.42
	if v ~= 1 then pcall(function() clone:ScaleTo(clone:GetScale() * v) end) end
	local cframe, size4 = clone:GetBoundingBox()
	clone:PivotTo(clone:GetPivot() - Vector3.new(cframe.Position.X, cframe.Position.Y - size4.Y / 2, cframe.Position.Z))
	clone.Parent = parent
	pcall(function()
		require(Shared:WaitForChild("VisualMutation")).ApplyAsync(
			clone,
			childName,
			if visual ~= "Normal" then visual else nil
		)
	end)
	local currentCamera = new("Camera", { FieldOfView = 30 }, parent)
	parent.CurrentCamera = currentCamera

	return clone, currentCamera, 19.254541604256364, math.max(size4.Y * 0.45, 1.6)
end

local list2 = {}
local popup2
local function closeCurrent(flag: boolean?)
	local previousPopup = popup2
	if not previousPopup then return end
	popup2 = nil
	previousPopup.close(flag)
end
local showNext

local function popup(data)
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local creatureGiftGui = playerGui:FindFirstChild("CreatureGiftGui")
	if creatureGiftGui then creatureGiftGui:Destroy() end
	local instance = new("ScreenGui", {
		Name = "CreatureGiftGui",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 70,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local instance2 = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = fromRGB(10, 8, 20),
		BackgroundTransparency = 1,
		Active = true,
	}, instance)
	tween(instance2, 0.2, { BackgroundTransparency = 0.45 })
	local object = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, GuiService.TopbarInset.Height / 2),
		Size = UDim2.fromOffset(560, 578),
		BackgroundTransparency = 1,
	}, instance)
	local object2 = new("UIScale", {}, object)
	local function refit()
		local currentCamera = workspace.CurrentCamera
		local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
		local height = GuiService.TopbarInset.Height

		local min = if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then 0.5 else 0.45
		object2.Scale = math.clamp(math.min((vector.X - 24) / 560, (vector.Y - height - 20) / 578), min, 1.05)
	end
	refit()
	local viewportSizeChangedConnection = workspace.CurrentCamera
		and workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(refit)
	local object3 = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, object)
	local instance3 = new("UIScale", { Scale = 0.6 }, object3)
	local instance4 = new("CanvasGroup", {
		Name = "Window",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 0.3,
	}, object3)
	corner(instance4, 22)
	local object4 = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		Active = true,
	}, instance4)
	corner(object4, 22)
	UIKit.grad(object4, fromRGB(50, 54, 66), fromRGB(26, 28, 36))
	UIKit.studs(object4, 26, 0.9, 1)

	local object5 = new("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	}, instance4)
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, blue[1]),
			ColorSequenceKeypoint.new(0.5, blue[2]),
			ColorSequenceKeypoint.new(1, blue[3]),
		}),
	}, object5)
	UIKit.studs(object5, 22, 0.86, 2)
	local object6 = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0.34, 0, 0.5, 0),
		Size = UDim2.fromOffset(420, 420),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, object5)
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
			{ 1, 1 },
		}),
	}, object6)
	local object7 = new("Frame", {
		Size = UDim2.new(1, 0, 0.5, 0),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, object5)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.72, 1) }, object7)
	new("Frame", {
		Size = UDim2.new(1, 0, 0, 4),
		Position = UDim2.fromOffset(0, 62),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, instance4)
	local object8 = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = gift,
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromOffset(50, 50),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		ZIndex = 5,
	}, object5)
	local label = Label(object5, "CREATURE GIFT!", 34, {
		Position = UDim2.fromOffset(76, 0),
		Size = UDim2.new(1, -96, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	})
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(white, fromRGB(222, 240, 255)) }, label)
	local object9 = new("Frame", {
		Name = "Content",
		Position = UDim2.fromOffset(0, 66),
		Size = UDim2.new(1, 0, 1, -66),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, instance4)

	local guiObject = card(
		object9,
		{ Position = UDim2.fromOffset(18, 14), Size = UDim2.new(1, -36, 0, 80), ZIndex = 6 },
		fromRGB(146, 118, 255),
		fromRGB(84, 56, 196),
		16
	)
	avatar(
		guiObject,
		data.FromId or 0,
		56,
		{ Position = UDim2.fromOffset(14, 12), ZIndex = 7 },
		data.FromDisplay,
		color2
	)
	Label(guiObject, "Gift from", 17, {
		Position = UDim2.fromOffset(86, 12),
		Size = UDim2.new(1, -100, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = color2,
		ZIndex = 12,
	})
	Label(guiObject, tostring(data.FromDisplay), 28, {
		Position = UDim2.fromOffset(86, 32),
		Size = UDim2.new(1, -100, 0, 30),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 12,
	})
	Label(guiObject, "@" .. tostring(data.FromName), 14, {
		Position = UDim2.fromOffset(86, 60),
		Size = UDim2.new(1, -100, 0, 14),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = fromRGB(230, 222, 255),
		ZIndex = 12,
	})

	local imageColor, v = rarityColors(data.Rarity)
	local v2 = byRarity[data.Rarity] or 0
	local guiObject2 = card(object9, {
		Position = UDim2.fromOffset(18, 106),
		Size = UDim2.new(1, -36, 0, 236),
		ZIndex = 6,
		ClipsDescendants = true,
	}, imageColor:Lerp(fromRGB(30, 30, 40), 0.15), v:Lerp(fromRGB(14, 14, 20), 0.35), 18)
	local guiObject3 = new("ImageLabel", {
		BackgroundTransparency = 1, Image = rays, ImageColor3 = imageColor:Lerp(white, 0.35), ImageTransparency =
			if v2 > 0 then 0.45 else 0.7,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.33, 0, 0.55, 0), Size = UDim2.fromOffset(330, 330), ZIndex = 7,
	}, guiObject2)
	new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = glow,
		ImageColor3 = imageColor,
		ImageTransparency = 0.4,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.33, 0, 0.55, 0),
		Size = UDim2.fromOffset(260, 260),
		ZIndex = 7,
	}, guiObject2)
	local parent = new("ViewportFrame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.fromOffset(230, 224),
		ZIndex = 8,
		Ambient = fromRGB(170, 170, 180),
		LightColor = fromRGB(255, 250, 240),
		LightDirection = Vector3.new(-0.6, -1, -0.5),
	}, guiObject2)
	local object10
	if v2 >= 2 then
		object10 = new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(-0.6, 0, 0.5, 0),
			Size = UDim2.fromOffset(260, 520),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = 9,
			Rotation = 0,
		}, guiObject2)
		new(
			"UIGradient",
			{ Rotation = 25, Transparency = seq({ { 0, 1 }, { 0.42, 1 }, { 0.5, 0.78 }, { 0.58, 1 }, { 1, 1 } }) },
			object10
		)
	end

	local object11 = new("Frame", {
		Position = UDim2.new(0, 238, 0, 14),
		Size = UDim2.new(1, -252, 1, -28),
		BackgroundTransparency = 1,
		ZIndex = 10,
	}, guiObject2)
	local object12 = new("Frame", {
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, object11)
	corner(object12, 14)
	UIKit.grad(object12, imageColor:Lerp(white, 0.15), v)
	new("UIStroke", { Thickness = 2.5, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object12)
	new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, object12)
	Label(object12, string.upper(tostring(data.Rarity)), 17, {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 28),
		ZIndex = 11,
	})
	local label2 = Label(object11, tostring(data.Name), 32, {
		Position = UDim2.fromOffset(0, 34),
		Size = UDim2.new(1, 0, 0, 62),
		TextWrapped = true,
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 11,
	})
	new("UITextSizeConstraint", { MaxTextSize = 32, MinTextSize = 16 }, label2)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(white, imageColor:Lerp(white, 0.55)) }, label2)
	local function chip(yOffset: number, p: string, p2: string, textColor: Color3)
		local object = new("Frame", {
			Position = UDim2.fromOffset(0, yOffset),
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundColor3 = fromRGB(20, 20, 28),
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			ZIndex = 10,
		}, object11)
		corner(object, 10)
		new("UIStroke", { Thickness = 2, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object)
		Label(object, p, 14, {
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(0.42, 0, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = fromRGB(190, 196, 220),
			ZIndex = 11,
		})
		Label(object, p2, 18, {
			Position = UDim2.new(0.42, 0, 0, 0),
			Size = UDim2.new(0.58, -10, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Right,
			TextColor3 = textColor,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 11,
		})
	end
	local size = if data.Size and data.Size ~= "Normal" then data.Size else "Normal"
	local v3
	if data.Visual and data.Visual ~= "Normal" then
		v3 = MutationConfig.VisualName and MutationConfig.VisualName(data.Visual) or data.Visual
	else
		v3 = "Normal"
	end
	chip(102, "SIZE", size, if size ~= "Normal" then fromRGB(255, 214, 90) else fromRGB(230, 230, 240))
	chip(138, "MUTATION", v3, if v3 ~= "Normal" then fromRGB(170, 230, 255) else fromRGB(230, 230, 240))
	local object13 = new("Frame", {
		Position = UDim2.fromOffset(0, 174),
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, object11)
	corner(object13, 10)
	UIKit.grad(object13, green[1], green[3])
	new("UIStroke", { Thickness = 2.5, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object13)
	Label(object13, NumberFormat.Money(tonumber(data.Income) or 0) .. "/s", 22, {
		Size = UDim2.fromScale(1, 1),
		ZIndex = 11,
	})

	local object14 = new("Frame", {
		Position = UDim2.fromOffset(28, 358),
		Size = UDim2.new(1, -56, 0, 14),
		BackgroundColor3 = fromRGB(16, 16, 22),
		BorderSizePixel = 0,
		ZIndex = 6,
	}, object9)
	corner(object14, 7)
	new("UIStroke", { Thickness = 2, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object14)
	local object15 = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, object14)
	corner(object15, 7)
	local grad = UIKit.grad(object15, fromRGB(255, 230, 120), fromRGB(240, 160, 30))
	local guiObject4 = Label(object9, "Expires in 30s", 17, {
		Position = UDim2.fromOffset(0, 380),
		Size = UDim2.new(1, 0, 0, 20),
		TextColor3 = fromRGB(220, 226, 245),
		ZIndex = 6,
	})

	local flag = false
	local button
	local state = { closed = false }
	local function setButtons(buttons: boolean)
		flag = not buttons
	end
	UIKit.Button(object9, {
		name = "Decline", text = "DECLINE", textSize = 26, colors = { list[1], list[3] }, size = UDim2.fromOffset(200, 60),
		anchor = Vector2.new(0, 1), position = UDim2.new(0, 28, 1, -22), z = 14,
		onClick = function()
			if flag or state.closed then return end
			setButtons(false)
			invoke("Decline", data.Id)
			state.result = "declined"
			closeCurrent(nil)
			toast(
				"GIFT DECLINED",
				tostring(data.Name),
				"You declined the gift from " .. tostring(data.FromDisplay),
				grey,
				data.FromId,
				data.FromDisplay
			)
		end,
	})
	button = UIKit.Button(object9, {
		name = "Accept", text = "ACCEPT", textSize = 30, icon = gift, iconPx = 38, colors = { green[1], green[3] }, size = UDim2.fromOffset(260, 66),
		anchor = Vector2.new(1, 1), position = UDim2.new(1, -28, 1, -20), z = 14,
		onClick = function()
			if flag or state.closed then return end
			setButtons(false)
			state.accepting = true
			pcall(function() button.setText("ACCEPTING...") end)
			guiObject4.Text = "Saving the transfer..."
			local accept = invoke("Accept", data.Id)
			if state.closed then return end
			if accept.state == "delivered" then
				state.result = "delivered"
				pcall(function() button.setText("ACCEPTED!") end)
				UIFeedback.Play("Purchase")
				guiObject3.ImageTransparency = 0.15
				tween(guiObject3, 0.5, { Size = UDim2.fromOffset(420, 420) }, Enum.EasingStyle.Back)
				guiObject4.Text = "Added to your Inventory!"
				guiObject4.TextColor3 = fromRGB(150, 255, 120)
				object15.Size = UDim2.fromScale(1, 1)
				task.delay(1.4, function()
					closeCurrent(nil)
				end)
			elseif accept.state == "committed" then
				state.result = "committed"
				closeCurrent(nil)
				toast(
					"ALMOST THERE!", tostring(data.Name), "It will appear in your Inventory in a moment", amber,
					data.FromId, data.FromDisplay
				)
			elseif accept.state == "pending" then
				state.result = "pending"
				closeCurrent(nil)
				toast(
					"TEMPORARY PROBLEM", "The gift is safe and will finish automatically",
					"Nothing is lost - check back in a minute", amber, data.FromId, data.FromDisplay, 4.5
				)
			else
				state.result = "failed"
				closeCurrent(nil)
				failToast(accept.reason, data.FromId, data.FromDisplay, accept.World, true)
			end
		end,
	})
	outlineOverlay(instance4, 22, 4, 30, 0.86)

	local _, v4, v5, y = mountPreview(parent, data.PetId, data.Size, data.Visual)
	local startTime = os.clock()
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime
		guiObject3.Rotation = elapsed * (12 + v2 * 6)
		object8.Rotation = math.sin(elapsed * 3) * 8
		object6.Position = UDim2.new(math.min(elapsed % 5 / 1.6, 1) * 1.4 + -0.6, 0, 0.5, 0)
		if object10 then
			object10.Position = UDim2.new(math.min(elapsed % 4 / 1.4, 1) * 2.2 + -0.6, 0, 0.5, 0)
		end
		if v4 and v5 then
			local angle = math.rad(200 + elapsed * 22)
			v4.CFrame = CFrame.lookAt(
				Vector3.new(math.sin(angle) * v5, y + v5 * 0.18, math.cos(angle) * v5),
				Vector3.new(0, y, 0)
			)
		end
		local timeLeft = math.max(0, (data.Expires or 0) - workspace:GetServerTimeNow())
		if state.result == nil and not state.accepting then
			object15.Size = UDim2.fromScale(math.clamp(timeLeft / (data.Seconds or 30), 0, 1), 1)
			guiObject4.Text = ("Expires in %ds"):format(math.ceil(timeLeft))
			if timeLeft <= 8 then
				grad.Color = ColorSequence.new(fromRGB(255, 140, 120), fromRGB(220, 40, 40))
			end
			if timeLeft <= -1.5 then
				state.result = "expired"
				closeCurrent(nil)
				toast(
					"GIFT EXPIRED",
					tostring(data.Name),
					"The offer from " .. tostring(data.FromDisplay) .. " ran out of time",
					grey,
					data.FromId,
					data.FromDisplay
				)
			end
		end

		local enabled = screenFree() or state.result ~= nil
		if instance.Enabled ~= enabled then instance.Enabled = enabled end
	end)
	local function close(flag: boolean?)
		if state.closed then return end
		state.closed = true
		renderSteppedConnection:Disconnect()
		if viewportSizeChangedConnection then viewportSizeChangedConnection:Disconnect() end
		if flag then
			instance:Destroy()
		else
			tween(instance2, 0.14, { BackgroundTransparency = 1 })
			tween(instance4, 0.12, { GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			tween(instance3, 0.12, { Scale = 0.85 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.delay(0.15, function() instance:Destroy() end)
		end
		task.delay(0.3, showNext)
	end
	instance.Parent = playerGui
	tween(instance4, 0.1, { GroupTransparency = 0 })
	tween(instance3, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
	UIFeedback.Open("ShopOpen")
	return { id = data.Id, close = close, state = state }
end

function showNext()
	if popup2 then return end
	while #list2 > 0 do
		local data = table.remove(list2, 1)
		if workspace:GetServerTimeNow() < (data.Expires or 0) - 0.5 then
			while not screenFree() and workspace:GetServerTimeNow() < (data.Expires or 0) - 0.5 do
				task.wait(0.2)
			end
			if workspace:GetServerTimeNow() < (data.Expires or 0) - 0.5 and not data.gone then
				popup2 = popup(data)
				return
			end
		end
	end
end

CreatureGiftEvent.OnClientEvent:Connect(function(kind: string, data)
	if type(data) ~= "table" then return end
	if kind == "Offer" then
		table.insert(list2, data)
		task.spawn(showNext)
	elseif kind == "Closed" then
		for _, item in ipairs(list2) do
			if item.Id == data.Id then item.gone = true end
		end
		if popup2 and popup2.id == data.Id and popup2.state.result == nil then
			popup2.state.result = data.Reason
			closeCurrent(nil)
			if data.Reason == "expired" then
				toast("GIFT EXPIRED", "The gift offer ran out of time", "", grey)
				return
			end
			toast("GIFT CANCELLED", "The sender cancelled the gift", "", grey)
		elseif v and v.Id == data.Id then
			v = nil
			if data.Reason == "declined" then
				toast(
					"GIFT DECLINED",
					tostring(data.ToName) .. " declined your gift",
					"Your creature stays with you",
					grey,
					data.ToId,
					data.ToName
				)
			elseif data.Reason == "expired" then
				toast(
					"GIFT EXPIRED",
					tostring(data.ToName) .. " didn't answer in time",
					"Your creature stays with you",
					grey,
					data.ToId,
					data.ToName
				)
			elseif data.Reason == "left" then
				toast(
					"PLAYER LEFT",
					tostring(data.ToName) .. " left the server",
					"Your creature stays with you",
					grey,
					data.ToId,
					data.ToName
				)
			else
				toast(
					"GIFT CANCELLED", "Your gift offer was cancelled", "Your creature stays with you", grey, data.ToId,
					data.ToName
				)
			end
		end
	elseif kind == "Pending" then
		if v and v.Id == data.Id then
			toast(
				"ACCEPTING...",
				tostring(data.ToName) .. " is accepting your gift",
				"Saving the transfer...",
				blue,
				data.ToId,
				data.ToName,
				2.5
			)
		end
	elseif kind == "Result" then
		if v and v.Id == data.Id then v = nil end
		if data.state == "delivered" then
			UIFeedback.Play("Purchase")
			toast(
				"GIFT DELIVERED!",
				tostring(data.ToName) .. " accepted your gift",
				"Thanks for sharing!",
				green,
				data.ToId,
				data.ToName,
				3.6
			)
		elseif data.state == "committed" then
			toast(
				"GIFT SENT",
				tostring(data.ToName) .. " is receiving it",
				"Delivery finishes automatically",
				amber,
				data.ToId,
				data.ToName
			)
		elseif data.state == "pending" then
			toast(
				"TEMPORARY PROBLEM", "Your creature is safe in transfer",
				"It will be delivered or returned automatically", amber, data.ToId, data.ToName, 4.5
			)
		else
			failToast(data.reason, data.ToId, data.ToName, data.World)
		end
	end
end)

if RunService:IsStudio() then
	local creatureGiftClientDebug = Instance.new("BindableFunction")
	creatureGiftClientDebug.Name = "CreatureGiftClientDebug"
	function creatureGiftClientDebug.OnInvoke(kind: string, userId)
		if kind == "Popup" then
			table.insert(list2, userId)
			task.spawn(showNext)
			return true
		elseif kind == "Toast" then
			toast(
				userId[1],
				userId[2],
				userId[3],
				({ blue = blue, green = green, grey = grey, amber = amber })[userId[4]] or blue,
				userId[5],
				userId[6],
				userId[7]
			)
			return true
		elseif kind == "PromptState" then
			local result = {}
			for k, creatureGiftPrompt in pairs(creatureGiftPromptsByPlayer) do
				result[k.Name] = {
					Enabled = creatureGiftPrompt.Enabled,
					Key = creatureGiftPrompt.KeyboardKeyCode.Name,
					Hold = creatureGiftPrompt.HoldDuration,
					Dist = creatureGiftPrompt.MaxActivationDistance,
					Text = creatureGiftPrompt.ActionText,
				}
			end
			result._held = heldGiftable()
			result._free = screenFree()
			return result
		elseif kind == "Trigger" then
			local player = Players:GetPlayerByUserId(userId)
			if player then sendOffer(player) end
			return true
		elseif kind == "Click" then
			local creatureGiftGui = LocalPlayer.PlayerGui:FindFirstChild("CreatureGiftGui")
			return creatureGiftGui ~= nil
		elseif kind == "Current" then
			return popup2 and { id = popup2.id, result = popup2.state.result } or nil
		end

		return nil
	end
	creatureGiftClientDebug.Parent = LocalPlayer:WaitForChild("PlayerScripts")
end