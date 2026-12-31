local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
require(Shared:WaitForChild("ShopFxAssets"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local NotificationQueue = require(Shared:WaitForChild("NotificationQueue"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))

local color = Color3.fromRGB(34, 36, 48)

local color2 = Color3.fromRGB(18, 18, 26)
local white = Color3.new(1, 1, 1)
local FredokaOne = Enum.Font.FredokaOne

local byBadgeArt = {
	Meadow = 0,
	Forest = 1,
	Desert = 2,
	Volcano = 3,
	Savanna = 4,
	Jungle = 5,
	Lagoon = 6,
	Frostpeak = 7,
	Primeval = 8,
	Abyss = 9,
	JadeRuins = 10,
	Paradise = 11,
}

local byBadgeArt2 = { Umbral = 0, Wasteland = 1, Celestial = 2 }

local images = {
	Meadow = "rbxassetid://86152611228447",
	Forest = "rbxassetid://91064425002958",
	Desert = "rbxassetid://109362808931049",
	Volcano = "rbxassetid://138975492725748",
	Savanna = "rbxassetid://138257409314287",
	Jungle = "rbxassetid://79342941630106",
	Lagoon = "rbxassetid://91359410460909",
	Frostpeak = "rbxassetid://114903077248312",
	Primeval = "rbxassetid://137455988126968",
	Abyss = "rbxassetid://104999671910309",
	JadeRuins = "rbxassetid://109524994219816",
	Paradise = "rbxassetid://73081103043298",
	Umbral = "rbxassetid://135822184130215",
	Wasteland = "rbxassetid://87493739216263",
	Celestial = "rbxassetid://101050507007803",
	ShatteredReality = "rbxassetid://128299551188516",
}

local function setBadgeArt(icon, badgeArt: string): boolean
	local image = images[badgeArt]
	local entry = byBadgeArt[badgeArt]
	local entry2 = byBadgeArt2[badgeArt]
	if image then
		icon.Image = image
		icon.ImageRectSize = Vector2.zero
		icon.ImageRectOffset = Vector2.zero
	elseif entry then
		icon.Image = "rbxassetid://112185420990669"
		icon.ImageRectSize = Vector2.new(256, 256)
		icon.ImageRectOffset = Vector2.new(entry % 4 * 256, math.floor(entry / 4) * 256)
	elseif entry2 then
		icon.Image = "rbxassetid://83511805073400"
		icon.ImageRectSize = Vector2.new(256, 256)
		icon.ImageRectOffset = Vector2.new(entry2 * 256, 0)
	end
	return image ~= nil or entry ~= nil or entry2 ~= nil
end

local v = { id = "rbxassetid://93360393539898", volume = 0.6, speed = 1 }

local v2 = { id = "rbxassetid://130757901283817", volume = 0.6, speed = 1 }

local function reduced()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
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
local function zoneById(id: string)
	for _, zone in ipairs(ZoneConfig.Zones) do
		if zone.Id == id then return zone end
	end
	return nil
end

local Zones = Workspace:WaitForChild("Zones", 30)
local undiscoveredVeilsById = {}
local v3

local function unlockedSet()
	local unlockedWorlds = LocalPlayer:GetAttribute("UnlockedWorlds")
	if type(unlockedWorlds) ~= "string" then return nil end
	local result = { Meadow = true }
	for match in string.gmatch(unlockedWorlds, "[^,]+") do
		result[match] = true
	end
	return result
end

local function reveal(id: string, flag: boolean)
	local undiscoveredVeil = undiscoveredVeilsById[id]
	if not undiscoveredVeil then return end
	undiscoveredVeilsById[id] = nil
	if reduced() or not flag then
		undiscoveredVeil:Destroy()
	else
		local zone = zoneById(id)
		local v = zone and zone.Accent or Color3.fromRGB(255, 220, 140)
		local lerped = v:Lerp(Color3.fromRGB(255, 240, 200), 0.55)
		undiscoveredVeil.OutlineColor = lerped
		undiscoveredVeil.OutlineTransparency = 1
		tween(
			undiscoveredVeil,
			0.3,
			{ FillColor = lerped, FillTransparency = 0.83, OutlineTransparency = 0.15 },
			Enum.EasingStyle.Quad
		)
		task.delay(0.32, function()
			tween(undiscoveredVeil, 1.6, { FillTransparency = 1, OutlineTransparency = 1 }, Enum.EasingStyle.Sine)
			task.delay(1.6500000000000001, function() undiscoveredVeil:Destroy() end)
		end)
	end
end

local fn
local function sync()
	if ReplicatedStorage:GetAttribute("EventWorldAccess") == true then
		for k in pairs(undiscoveredVeilsById) do
			reveal(k, false)
		end
		return
	end
	local result = unlockedSet()
	if not result or not Zones then return end
	local list = {}
	for _, zone in ipairs(ZoneConfig.Zones) do
		local zone2 = Zones:FindFirstChild(zone.Id)
		if result[zone.Id] then
			if undiscoveredVeilsById[zone.Id] then reveal(zone.Id, v3 ~= nil) end
			if v3 and not v3[zone.Id] then table.insert(list, zone.Id) end
		elseif zone2 and not undiscoveredVeilsById[zone.Id] and PetConfig.WorldHasRealPets(zone.Id) then
			local undiscoveredVeil = Instance.new("Highlight")
			undiscoveredVeil.Name = "UndiscoveredVeil"
			undiscoveredVeil.FillColor = color
			undiscoveredVeil.FillTransparency = 0.71
			undiscoveredVeil.OutlineTransparency = 1
			undiscoveredVeil.DepthMode = Enum.HighlightDepthMode.Occluded
			undiscoveredVeil.Adornee = zone2
			undiscoveredVeil.Parent = zone2
			undiscoveredVeilsById[zone.Id] = undiscoveredVeil
		end
	end
	v3 = result
	if #list > 0 then fn(list) end
end

local biomeUnlockPops = Instance.new("ScreenGui")
biomeUnlockPops.Name = "BiomeUnlockPops"
biomeUnlockPops.ResetOnSpawn = false
biomeUnlockPops.DisplayOrder = 9
biomeUnlockPops.IgnoreGuiInset = true
biomeUnlockPops.Parent = LocalPlayer:WaitForChild("PlayerGui")
local banner = Instance.new("Frame")
banner.Name = "Banner"
banner.AnchorPoint = Vector2.new(0.5, 0)
banner.Size = UDim2.fromOffset(620, 150)
banner.BackgroundTransparency = 1
banner.Visible = false
banner.Parent = biomeUnlockPops
local uiScale = Instance.new("UIScale")
uiScale.Parent = banner
local group = Instance.new("CanvasGroup")
group.Name = "Group"
group.Size = UDim2.fromScale(1, 1)
group.BackgroundTransparency = 1
group.GroupTransparency = 1
group.Parent = banner

local haze = Instance.new("ImageLabel")
haze.Name = "Haze"
haze.AnchorPoint = Vector2.new(0.5, 0.5)
haze.Position = UDim2.fromScale(0.5, 0.55)
haze.Size = UDim2.new(1, 160, 1, 110)
haze.BackgroundTransparency = 1
haze.Image = "rbxassetid://112127736032554"
haze.ImageColor3 = Color3.new(0, 0, 0)
haze.ImageTransparency = 0.12
haze.ZIndex = 1
haze.Parent = group

local glow = Instance.new("ImageLabel")
glow.Name = "Glow"
glow.AnchorPoint = Vector2.new(0.5, 0.5)
glow.Position = UDim2.fromScale(0.5, 0.64)
glow.Size = UDim2.new(0.8, 0, 0.9, 0)
glow.BackgroundTransparency = 1
glow.Image = "rbxassetid://112127736032554"
glow.ImageTransparency = 0.82
glow.ZIndex = 1
glow.Parent = group
local function text(text2: string, textSize: number, thickness: number)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Font = FredokaOne
	textLabel.Text = text2
	textLabel.TextSize = textSize
	textLabel.TextColor3 = white
	textLabel.ZIndex = 4
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = thickness
	uiStroke.Color = color2
	uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	uiStroke.Parent = textLabel
	return textLabel
end
local titleRow = Instance.new("Frame")
titleRow.Name = "TitleRow"
titleRow.AnchorPoint = Vector2.new(0.5, 0)
titleRow.Position = UDim2.new(0.5, 0, 4 / 75, 0)
titleRow.Size = UDim2.new(1, 0, 0, 30)
titleRow.BackgroundTransparency = 1
titleRow.ZIndex = 4
titleRow.Parent = group
local textLabel = text("BIOME UNLOCKED!", 26, 3)
textLabel.Size = UDim2.fromScale(1, 1)
textLabel.Parent = titleRow

local uiGradient = Instance.new("UIGradient")
uiGradient.Rotation = 90
uiGradient.Color = ColorSequence.new(Color3.fromRGB(255, 248, 190), Color3.fromRGB(255, 196, 60))
uiGradient.Parent = textLabel

local nameRow = Instance.new("Frame")
nameRow.Name = "NameRow"
nameRow.AnchorPoint = Vector2.new(0.5, 0)
nameRow.Position = UDim2.new(0.5, 0, 0, 44)
nameRow.Size = UDim2.new(1, 0, 0, 96)
nameRow.BackgroundTransparency = 1
nameRow.ZIndex = 4
nameRow.Parent = group

local uiListLayout = Instance.new("UIListLayout")
uiListLayout.FillDirection = Enum.FillDirection.Horizontal
uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
uiListLayout.Padding = UDim.new(0, 10)
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.Parent = nameRow

local iconBox = Instance.new("Frame")
iconBox.Name = "IconBox"
iconBox.LayoutOrder = 1
iconBox.Size = UDim2.fromOffset(90, 90)
iconBox.BackgroundTransparency = 1
iconBox.ZIndex = 5
iconBox.Parent = nameRow
local icon = Instance.new("ImageLabel")
icon.Name = "Icon"
icon.AnchorPoint = Vector2.new(0.5, 0.5)
icon.Position = UDim2.fromScale(0.5, 0.5)
icon.Size = UDim2.fromScale(1, 1)
icon.BackgroundTransparency = 1
icon.Image = "rbxassetid://112185420990669"
icon.ImageRectSize = Vector2.new(256, 256)
icon.ScaleType = Enum.ScaleType.Fit
icon.ZIndex = 6
icon.Parent = iconBox
local uiScale2 = Instance.new("UIScale")
uiScale2.Parent = icon
local biomeName = text("FOREST", 64, 5)
biomeName.Name = "BiomeName"
biomeName.LayoutOrder = 2
biomeName.AutomaticSize = Enum.AutomaticSize.X
biomeName.Size = UDim2.fromOffset(0, 76)
biomeName.Parent = nameRow
local uiGradient2 = Instance.new("UIGradient")
uiGradient2.Rotation = 18
uiGradient2.Parent = biomeName
local uiScale3 = Instance.new("UIScale")
uiScale3.Parent = biomeName

local function layout()
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	uiScale.Scale = math.clamp(
		math.min(HudAssets.Scale(viewportSize.Y) * (v and 0.95 or 0.88), (viewportSize.X - 24) / 620),
		if v then 0.7 else 0.58,
		1.1
	)
	local yOffset = 60
	local levelHUD = LocalPlayer.PlayerGui:FindFirstChild("LevelHUD")
	local top = levelHUD and levelHUD:FindFirstChild("Top")
	if top and top.Visible then
		yOffset = top.AbsolutePosition.Y + top.AbsoluteSize.Y * 0.5
	else
		local globalRankHUD = LocalPlayer.PlayerGui:FindFirstChild("GlobalRankHUD")
		local popupY = globalRankHUD and globalRankHUD:GetAttribute("PopupY")
		if type(popupY) == "number" then
			yOffset = popupY + 4 + banner.AnchorPoint.Y * banner.AbsoluteSize.Y
		end
	end
	banner.Position = UDim2.new(0.5, 0, 0, yOffset)
end

local SoftFade = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("SoftFade"))
local softFade
local lastTop
local debounce = false

local function dimHud(flag: boolean)
	local levelHUD = LocalPlayer.PlayerGui:FindFirstChild("LevelHUD")
	local top = levelHUD and levelHUD:FindFirstChild("Top")
	if not top then
		debounce = false
	else
		if lastTop ~= top then
			softFade = SoftFade.new(top)
			lastTop = top
		end
		if flag then
			if debounce or not top.Visible then return end
			debounce = true
			softFade:To(0, 0.4)
		elseif debounce then
			debounce = false
			softFade:To(1, 0.55)
		end
	end
end

local biomeUnlockSfx = Instance.new("Sound")
biomeUnlockSfx.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
biomeUnlockSfx.Name = "BiomeUnlockSfx"
biomeUnlockSfx.SoundId = v.id
biomeUnlockSfx.PlaybackSpeed = v.speed
biomeUnlockSfx.Parent = biomeUnlockPops
local biomeUnlockSfxV2 = Instance.new("Sound")
biomeUnlockSfxV2.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
biomeUnlockSfxV2.Name = "BiomeUnlockSfxV2"
biomeUnlockSfxV2.SoundId = v2.id
biomeUnlockSfxV2.PlaybackSpeed = v2.speed
biomeUnlockSfxV2.Parent = biomeUnlockPops
task.spawn(function()
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({ biomeUnlockSfxV2 }) end)
end)
local lastTime = 0
local function playSfx()
	if os.clock() - lastTime < 1.5 then return end
	lastTime = os.clock()
	local volume = tonumber(UIFeedback.Volume) or 1
	if UIFeedback.Enabled == false or volume <= 0 then return end

	local v4 = biomeUnlockSfxV2.IsLoaded and biomeUnlockSfxV2.TimeLength > 0
	local v5 = if v4 then biomeUnlockSfxV2 else biomeUnlockSfx
	local v6 = if v4 then v2 else v
	v5.Volume = v6.volume * volume
	v5.TimePosition = 0
	v5:Play()
end

local softFade2 = SoftFade.new(group)
local list = {}
local count = 0
local debounce2 = false

local renderSteppedConnection
fn = function(list2)
	for _, item in ipairs(list2) do
		table.insert(list, item)
	end
	if debounce2 then return end
	debounce2 = true
	count += 1
	local isValid = false
	NotificationQueue.Push({
		key = "biome:" .. count .. ":" .. os.clock(),
		training = true,
		isValid = function() return isValid or #list > 0 end,
		show = function(callback)
			isValid = true
			debounce2 = false
			local clone = table.clone(list)
			table.clear(list)
			local entry = clone[#clone]
			local zone = zoneById(entry)
			local imageColor = zone and zone.Accent or Color3.fromRGB(120, 236, 160)
			glow.ImageColor3 = imageColor
			icon.Visible = setBadgeArt(icon, entry)
			iconBox.Visible = icon.Visible
			textLabel.Text = if #clone > 1 then tostring(#clone) .. " BIOMES UNLOCKED!" else "BIOME UNLOCKED!"
			biomeName.Text = string.upper(zone and zone.DisplayName or entry)
			biomeName.TextColor3 = white

			local color = imageColor:Lerp(white, 0.62)
			local color3 = imageColor:Lerp(white, 0.18)
			local color4 = imageColor:Lerp(Color3.new(), 0.12)
			uiGradient2.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, color), ColorSequenceKeypoint.new(0.3, color3), ColorSequenceKeypoint.new(0.5, color4),
				ColorSequenceKeypoint.new(0.7, color3), ColorSequenceKeypoint.new(1, color),
			})
			layout()
			local position = banner.Position
			dimHud(true)
			banner.Visible = true
			group.GroupTransparency = 0
			softFade2:Set(0)
			softFade2:To(1, 0.38)
			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
			end
			if reduced() then
				uiScale2.Scale, uiScale3.Scale = 1, 1
				icon.Rotation = 0
				uiGradient2.Offset = Vector2.zero
				titleRow.Position = UDim2.new(0.5, 0, 4 / 75, 0)
			else
				titleRow.Position = UDim2.new(0.5, 0, -0.04, 0)
				tween(titleRow, 0.45, { Position = UDim2.new(0.5, 0, 4 / 75, 0) }, Enum.EasingStyle.Quint)
				uiScale3.Scale = 0.72
				tween(uiScale3, 0.46, { Scale = 1 }, Enum.EasingStyle.Back)
				uiScale2.Scale = 0.2
				task.delay(0.08, function()
					tween(uiScale2, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
				end)
				local startTime = os.clock()
				renderSteppedConnection = game:GetService("RunService").RenderStepped:Connect(function()
					local elapsed = os.clock() - startTime
					uiGradient2.Offset = Vector2.new(math.sin(elapsed * 1.4) * 0.45, 0)
					if elapsed > 0.6 then
						local v = elapsed - 0.6
						icon.Rotation = math.sin(v * 3.2) * 4 * math.exp(-v * 0.6)
						icon.Position = UDim2.new(
							0.5,
							0,
							math.sin(v * 3.2 + 1.2) * 3 * math.exp(-v * 0.5) / 90 + 0.5,
							0
						)
					end
				end)
			end
			task.delay(0.12, playSfx)
			local flag = true
			local function hide(flag2: boolean?)
				if not flag then return end
				flag = false
				local function done()
					banner.Visible = false
					softFade2:Set(1)
					banner.Position = position
					if renderSteppedConnection then
						renderSteppedConnection:Disconnect()
						renderSteppedConnection = nil
					end
					dimHud(false)
					callback(false)
				end
				if flag2 then
					done()
					return
				end
				softFade2:To(0, 0.42)
				dimHud(false)
				local y = math.max(1, biomeUnlockPops.AbsoluteSize.Y)
				tween(
					banner,
					0.32,
					{ Position = position - UDim2.fromScale(0, 16 / y) },
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.In
				)
				task.delay(0.44, done)
			end
			task.delay(3.6, function() hide(false) end)
			return {
				Hide = hide,
				SetVisible = function(visible: boolean)
					banner.Visible = visible and flag
					dimHud(visible and flag)
				end,
			}
		end,
	})
end

LocalPlayer:GetAttributeChangedSignal("UnlockedWorlds"):Connect(sync)
sync()

if game:GetService("RunService"):IsStudio() then
	LocalPlayer:GetAttributeChangedSignal("DebugUnlock"):Connect(function()
		local debugUnlock = LocalPlayer:GetAttribute("DebugUnlock")
		if type(debugUnlock) ~= "string" or debugUnlock == "" then return end
		LocalPlayer:SetAttribute("DebugUnlock", nil)
		local list = {}
		for match in string.gmatch(debugUnlock, "[^,]+") do
			table.insert(list, match)
			reveal(match, true)
		end
		fn(list)
	end)
end

ReplicatedStorage:GetAttributeChangedSignal("EventWorldAccess"):Connect(function() task.defer(sync) end)