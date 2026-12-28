local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local NotificationQueue = require(
	game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("NotificationQueue")
)
local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local Luck = HudAssets.Icons.Luck
local RareHatchBanner = require(Shared:WaitForChild("RareHatchBanner"))
local font = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Regular)
local fromRGB = Color3.fromRGB

local others = {
	Legendary = {
		card = { fromRGB(255, 236, 140), fromRGB(255, 190, 50), fromRGB(255, 150, 30) },
		name = { fromRGB(255, 250, 200), fromRGB(255, 200, 40) },
		ink = fromRGB(110, 50, 0),
		tag = fromRGB(255, 215, 60),
	},
	Mythic = {
		card = { fromRGB(255, 150, 140), fromRGB(240, 60, 70), fromRGB(170, 20, 50) },
		name = { fromRGB(255, 230, 220), fromRGB(255, 80, 80) },
		ink = fromRGB(90, 0, 20),
		tag = fromRGB(255, 90, 90),
	},
	Secret = {
		card = { fromRGB(250, 250, 250), fromRGB(120, 120, 120), fromRGB(20, 20, 24) },
		name = { fromRGB(255, 255, 255), fromRGB(170, 170, 170) },
		ink = fromRGB(0, 0, 0),
		tag = fromRGB(240, 240, 240),
	},

	Divine = {
		card = { fromRGB(255, 246, 190), fromRGB(255, 206, 70), fromRGB(176, 104, 10) },
		name = { fromRGB(255, 252, 226), fromRGB(255, 214, 90) },
		ink = fromRGB(90, 46, 0),
		tag = fromRGB(255, 226, 110),
	},
	Cosmic = {
		card = { fromRGB(170, 244, 255), fromRGB(110, 120, 255), fromRGB(40, 16, 110) },
		name = { fromRGB(232, 252, 255), fromRGB(140, 220, 255) },
		ink = fromRGB(18, 6, 60),
		tag = fromRGB(150, 236, 255),
	},
	Other = {
		card = { fromRGB(220, 170, 255), fromRGB(160, 80, 255), fromRGB(90, 40, 200) },
		name = { fromRGB(250, 230, 255), fromRGB(200, 120, 255) },
		ink = fromRGB(40, 0, 90),
		tag = fromRGB(210, 150, 255),
	},
}

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function tween(instance, duration: number, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end
local function popupY()
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	local globalRankHUD = playerGui and playerGui:FindFirstChild("GlobalRankHUD")
	local globalRankHUDPopupY = globalRankHUD and globalRankHUD:GetAttribute("PopupY")
	return if type(globalRankHUDPopupY) == "number" then globalRankHUDPopupY else 40
end
local function uiScale(): number
	return math.clamp(Workspace.CurrentCamera.ViewportSize.Y / 1000, 0.6, 1.1)
end
local function reducedMotion()
	local success, result = pcall(function()
		return game:GetService("GuiService").ReducedMotionEnabled
	end)
	return success and result == true
end

local screenGui = new("ScreenGui", {
	Name = "CatchBanner", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 45,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, LocalPlayer:WaitForChild("PlayerGui"))
local function show(player)
	local isUserId = player.UserId == LocalPlayer.UserId
	local other = others[player.Rarity] or others.Other
	local scale = uiScale()
	local yOffset = popupY() + 6
	local items = {
		AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1, Size = UDim2.fromOffset(700, 150),
		Position = UDim2.new(0.5, 0, 0, yOffset),
	}
	local frame = new("Frame", items, screenGui)
	new("UIScale", { Scale = scale }, frame)

	local frame2 = new("Frame", {
		Name = "Card", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(620, 128),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ClipsDescendants = false,
	}, frame)
	new("UICorner", { CornerRadius = UDim.new(0, 16) }, frame2)
	local uiGradient = new("UIGradient", {
		Rotation = 20,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, other.card[1]),
			ColorSequenceKeypoint.new(0.5, other.card[2]),
			ColorSequenceKeypoint.new(1, other.card[3]),
		}),
	}, frame2)
	new("UIStroke", { Color = other.ink, Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame2)
	local uiScale2 = new("UIScale", { Scale = 0.2 }, frame2)

	local frame3 = new("Frame", {
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.65, BorderSizePixel = 0, Size = UDim2.new(0, 60, 1.6, 0),
		Position = UDim2.new(0, -80, -0.3, 0),
		Rotation = 20,
		ZIndex = 2,
	}, frame2)
	local frame4 = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ClipsDescendants = true,
		ZIndex = 2,
	}, frame2)
	new("UICorner", { CornerRadius = UDim.new(0, 16) }, frame4)
	frame3.Parent = frame4

	local text = isUserId and "YOU CAUGHT" or string.upper(tostring(player.DisplayName)) .. " CAUGHT"
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(130, 8), Size = UDim2.new(1, -150, 0, 30), FontFace = font,
		Text = text, TextColor3 = Color3.new(1, 1, 1), TextSize = 26, TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, frame2)
	new("UIStroke", { Color = other.ink, Thickness = 3 }, textLabel)
	local textLabel2 = new("TextLabel", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(130, 36), Size = UDim2.new(1, -150, 0, 52), FontFace = font,
		Text = string.upper(tostring(player.PetName)), TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		ZIndex = 3,
	}, frame2)
	new("UITextSizeConstraint", { MaxTextSize = 50 }, textLabel2)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(other.name[1], other.name[2]) }, textLabel2)
	new("UIStroke", { Color = other.ink, Thickness = 4 }, textLabel2)
	if type(player.OneIn) == "number" and player.OneIn > 0 then
		local textLabel3 = new("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(130, 88), Size = UDim2.new(1, -150, 0, 32), FontFace = font,
			Text = NumberFormat.OddsShort(if type(player.RatingOneIn) == "number" and player.RatingOneIn > 0 then player.RatingOneIn elseif type(player.BaseOneIn) == "number" and player.BaseOneIn > 0 then player.BaseOneIn else player.OneIn),
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 30,
			ZIndex = 3,
		}, frame2)
		new("UIStroke", { Color = other.ink, Thickness = 3 }, textLabel3)
	end

	local text2 = player.Server and not isUserId and "HUGE PULL!" or string.upper(tostring(player.Rarity)) .. " LUCK!!"
	local textLabel3 = new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Position = UDim2.new(1, -40, 0, 4), Size = UDim2.fromOffset(220, 40),
		FontFace = font, Text = text2, TextColor3 = other.tag,
		TextSize = 30,
		Rotation = 12,
		ZIndex = 5,
	}, frame2)
	new("UIStroke", { Color = other.ink, Thickness = 3.5 }, textLabel3)
	local uiScale3 = new("UIScale", { Scale = 0 }, textLabel3)

	local imageLabel = new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Image = Luck, ScaleType = Enum.ScaleType.Fit,
		Position = UDim2.fromOffset(66, 64), Size = UDim2.fromOffset(150, 150),
		Rotation = -12,
		ZIndex = 6,
	}, frame2)
	if player.Rarity == "Secret" then imageLabel.ImageColor3 = fromRGB(235, 235, 235) end
	local uiScale4 = new("UIScale", { Scale = 0 }, imageLabel)
	pcall(UIFeedback.Play, "Popup")
	tween(uiScale2, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(0.15, function()
		tween(uiScale4, 0.45, { Scale = 1.15 }, Enum.EasingStyle.Back)
	end)
	task.delay(0.6, function()
		tween(uiScale4, 0.25, { Scale = 1 })
	end)
	task.delay(0.3, function()
		tween(uiScale3, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	end)

	local frame5 = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 1 }, screenGui)
	local flag = not reducedMotion()
	if flag then
		local backgroundColors = {
			other.card[1],
			other.card[2],
			other.tag,
			Color3.new(1, 1, 1),
			fromRGB(120, 230, 120),
		}
		for _ = 1, 18 do
			local xScale = math.random()
			local imageLabel2 = new("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Image = Luck, ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromOffset(math.random(26, 54) * scale, math.random(26, 54) * scale), Position = UDim2.new(xScale, 0, 0, -40), Rotation = math.random(0, 360),
			}, frame5)
			if player.Rarity == "Secret" then imageLabel2.ImageColor3 = fromRGB(230, 230, 230) end
			local duration = math.random() * 0.9
			task.delay(duration, function()
				tween(imageLabel2, math.random(22, 34) / 10, {
					Position = UDim2.new(xScale + (math.random() - 0.5) * 0.15, 0, 1.05, 0),
					Rotation = imageLabel2.Rotation + math.random(-300, 300),
				}, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
			end)
		end
		for i = 1, 46 do
			local frame6 = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, BackgroundColor3 = backgroundColors[i % #backgroundColors + 1],
				Size = UDim2.fromOffset(math.random(6, 11), math.random(4, 7)), Position = UDim2.new(0.5, 0, 0, yOffset + scale * 64), Rotation = math.random(0, 360),
			}, frame5)
			local angle = math.rad(math.random(-170, -10))
			local product = math.random(150, 420) * scale
			local udim = UDim2.new(
				0.5,
				math.cos(angle) * product,
				0,
				yOffset + scale * 64 + math.sin(angle) * product * 0.5
			)
			tween(frame6, 0.6, { Position = udim, Rotation = frame6.Rotation + 180 }, Enum.EasingStyle.Quart)
			task.delay(0.6, function()
				tween(frame6, 1.6, {
					Position = udim + UDim2.fromOffset(math.random(-40, 40), scale * 260),
					BackgroundTransparency = 1,
					Rotation = frame6.Rotation + 360,
				}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end)
		end
	end

	local startTime = os.clock()
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime
		uiGradient.Offset = Vector2.new(math.sin(elapsed * 1.6) * 0.35, 0)
		uiGradient.Rotation = math.sin(elapsed * 0.9) * 25 + 20
		frame3.Position = UDim2.new(elapsed * 0.55 % 1.6 - 0.2, 0, -0.3, 0)
		if flag then imageLabel.Rotation = math.sin(elapsed * 3) * 8 + -12 end
	end)

	task.wait(4.6)
	tween(
		frame,
		0.35,
		{ Position = frame.Position - UDim2.fromOffset(0, 30) },
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.In
	)
	tween(uiScale2, 0.35, { Scale = 0.85 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	for _, descendant in ipairs(frame:GetDescendants()) do
		if descendant:IsA("TextLabel") then
			tween(descendant, 0.3, { TextTransparency = 1 })
		elseif descendant:IsA("ImageLabel") then
			tween(descendant, 0.3, { ImageTransparency = 1 })
		elseif descendant:IsA("UIStroke") then
			tween(descendant, 0.3, { Transparency = 1 })
		elseif descendant:IsA("Frame") and descendant ~= frame4 then
			tween(descendant, 0.3, { BackgroundTransparency = 1 })
		end
	end
	tween(frame2, 0.3, { BackgroundTransparency = 1 })
	task.wait(0.4)
	renderSteppedConnection:Disconnect()
	frame:Destroy()
	task.delay(2.5, function() frame5:Destroy() end)
end

local list = {}
local debounce = false
local function pump()
	if debounce then return end
	debounce = true
	task.spawn(function()
		while #list > 0 do
			local v = table.remove(list, 1)

			LocalPlayer:SetAttribute("CatchBannerBusy", nil)
			local isUserId = v.UserId == LocalPlayer.UserId
			if isUserId then task.wait(0.35) end
			local result = NotificationQueue.WaitFree(
				{ ignoreCatch = true, ignoreTutorial = true },
				if isUserId then 180 else 20
			)
			if not result and not isUserId then
				continue
			end
			LocalPlayer:SetAttribute("CatchBannerBusy", true)
			local success, result2 = pcall(show, v)
			if not success then warn("[CatchBanner]", result2) end
		end

		LocalPlayer:SetAttribute("CatchBannerBusy", nil)
		debounce = false
	end)
end

local set = { Mythic = true, Secret = true, Divine = true, Cosmic = true }

local lastTime = -math.huge
local count = 0
local function rareStyle(data)
	if set[data.Rarity] then return data.Rarity end
	if set[data.Tier] then return data.Tier end
	return nil
end
local function celebrate(data, rarity: string, flag: boolean?)
	task.spawn(function()
		if not flag then
			local now = Workspace:GetServerTimeNow()
			local startTime = os.clock()
			while true do
				local lastClaimAt = LocalPlayer:GetAttribute("LastClaimAt")
				if type(lastClaimAt) == "number" and lastClaimAt >= now - 3 then
					break
				end
				if os.clock() - startTime > 240 then return end
				task.wait(0.2)
			end
			if LocalPlayer:GetAttribute("LastClaimChoice") == "continue" then return end
			if rarity == "Mythic" then
				if data.IsNew ~= true and not (os.clock() - lastTime >= 300) then return end
				lastTime = os.clock()
			end
		end
		count += 1
		local oneIn = if type(data.RatingOneIn) == "number" and data.RatingOneIn > 0 then data.RatingOneIn
			elseif type(data.BaseOneIn) == "number" and data.BaseOneIn > 0 then data.BaseOneIn
			elseif type(data.OneIn) == "number" and data.OneIn > 0 then data.OneIn
			else 1
		NotificationQueue.Push({
			key = "rare:" .. (if type(data.EventId) == "string" then data.EventId else "local" .. count),
			isValid = function(): boolean return true end,
			show = function(p)
				return RareHatchBanner.Show({ rarity = rarity, name = tostring(data.PetName), oneIn = oneIn }, p)
			end,
		})
	end)
end

local count2 = 0
local count3 = 0
local function personalPopupOnScreen(): boolean
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return false end
	local titleUnlockToast = playerGui:FindFirstChild("TitleUnlockToast")
	if titleUnlockToast and titleUnlockToast:IsA("ScreenGui") and titleUnlockToast.Enabled then
		return true
	end
	local levelUpPops = playerGui:FindFirstChild("LevelUpPops")
	local levelUpPopsFrame = levelUpPops and levelUpPops:FindFirstChildOfClass("Frame")
	local levelUp = levelUpPopsFrame and levelUpPopsFrame:FindFirstChild("LevelUp")
	if levelUp and levelUp:IsA("GuiObject") and levelUp.Visible then return true end
	return false
end
local function announce(data)
	local rarity = if set[data.AnnounceRarity] then data.AnnounceRarity else rareStyle(data)
	if not rarity then return end

	if rarity ~= "Divine" and rarity ~= "Cosmic" then return end
	if count2 >= 2 then return end
	count2 += 1
	count3 += 1
	local startTime = os.clock()
	local flag = false
	local flag2 = false
	local function release()
		if not flag2 then
			flag2 = true
			count2 -= 1
		end
	end
	local result = NotificationQueue.Push({
		key = "announce:" .. (if type(data.EventId) == "string" then data.EventId else "local" .. count3),
		low = true,
		canShow = function(): boolean return not personalPopupOnScreen() end,
		isValid = function(): boolean
			if flag then return true end
			if os.clock() - startTime > 20 then
				release()
				return false
			end
			return true
		end,
		show = function(callback)
			flag = true
			local oneIn
			if type(data.RatingOneIn) == "number" and data.RatingOneIn > 0 then
				oneIn = data.RatingOneIn
			elseif type(data.BaseOneIn) == "number" and data.BaseOneIn > 0 then
				oneIn = data.BaseOneIn
			elseif type(data.OneIn) == "number" and data.OneIn > 0 then
				oneIn = data.OneIn
			else
				oneIn = 1
			end
			local result = RareHatchBanner.Show({
				rarity = rarity,
				name = tostring(data.PetName),
				oneIn = oneIn,
				announce = tostring(data.DisplayName or "Someone"),
			}, function(p)
				release()
				callback(p)
			end)

			return {
				Hide = function(p)
					result.Hide(p)
					release()
				end,
				SetVisible = result.SetVisible,
			}
		end,
	})
	if not result then
		release()
	end
end

local CatchAlert = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CatchAlert", 60)
if CatchAlert then
	CatchAlert.OnClientEvent:Connect(function(player)
		if type(player) ~= "table" then return end
		if player.Announce == true and player.UserId ~= LocalPlayer.UserId then
			announce(player)
			return
		end
		if player.UserId == LocalPlayer.UserId then
			local rarity = rareStyle(player)
			if rarity then
				celebrate(player, rarity)
			end

			return
		end

		if
			player.Rarity == "Mythic"
			or player.Rarity == "Secret"
			or player.Tier == "Mythic"
			or player.Tier == "Secret"
		then
			return
		end
		if #list >= 4 then table.remove(list, 1) end
		table.insert(list, player)
		pump()
	end)
end

if RunService:IsStudio() then
	local byRarity = {
		Mythic = { PetName = "Pyroclast Dragon", OneIn = 41250 },
		Secret = { PetName = "Eclipse Leviathan", OneIn = 1_250_000 },
		Divine = { PetName = "Abyssal Sovereign", OneIn = 8_400_000 },
		Cosmic = { PetName = "Cosmic Demo Creature", OneIn = 62_500_000 },
	}
	LocalPlayer:GetAttributeChangedSignal("DebugRareHatch"):Connect(function()
		local debugRareHatch = LocalPlayer:GetAttribute("DebugRareHatch")
		if type(debugRareHatch) ~= "string" or debugRareHatch == "" then return end
		LocalPlayer:SetAttribute("DebugRareHatch", nil)
		local rarities
		if debugRareHatch == "all" then
			rarities = { "Mythic", "Secret", "Divine", "Cosmic" }
		else
			rarities = { debugRareHatch }
		end
		for _, rarity in ipairs(rarities) do
			local entry = byRarity[rarity]
			if entry then
				celebrate(
					{ UserId = LocalPlayer.UserId, PetName = entry.PetName, Rarity = rarity, OneIn = entry.OneIn },
					rarity,
					true
				)
			end
		end
	end)
end
if RunService:IsStudio() then
	LocalPlayer:GetAttributeChangedSignal("DebugCatchBanner"):Connect(function()
		local debugCatchBanner = LocalPlayer:GetAttribute("DebugCatchBanner")
		if type(debugCatchBanner) ~= "string" or debugCatchBanner == "" then return end
		local match, rarity = debugCatchBanner:match("^(Server):(%w+)$")
		rarity = rarity or debugCatchBanner
		table.insert(list, {
			UserId = if match then -1 else LocalPlayer.UserId,
			DisplayName = "Builderman",
			PetName = "Inferno Overlord",
			Rarity = rarity,
			OneIn = 41250,
			Server = match ~= nil,
		})
		pump()
	end)
end