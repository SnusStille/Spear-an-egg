local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GroupService = game:GetService("GroupService")
local SocialService = game:GetService("SocialService")
local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local EngagementConfig = require(Shared:WaitForChild("EngagementConfig"))
local CommunityChestConfig = require(Shared:WaitForChild("CommunityChestConfig"))
local MapConfig = require(Shared:WaitForChild("MapConfig"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local NotificationQueue = require(Shared:WaitForChild("NotificationQueue"))
require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Engagement = Remotes:WaitForChild("Engagement")
local CommunityChest = Remotes:WaitForChild("CommunityChest")

local FredokaOne = Enum.Font.FredokaOne
local color = Color3.fromRGB(18, 18, 26)
local white = Color3.new(1, 1, 1)

local function k(x: number): number
	local testScale = RunService:IsStudio() and tonumber(EngagementConfig.TestScale) or 1
	return x * testScale
end
local function new(className, items, parent)
	local instance = Instance.new(className)
	for k2, item in pairs(items) do
		instance[k2] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function tw(instance, duration, goal, p, p2)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween:Play()
	return tween
end
local function invoke(object, ...)
	local args = table.pack(...)
	local success, result = pcall(function()
		return object:InvokeServer(table.unpack(args, 1, args.n))
	end)
	return if success and type(result) == "table" then result else nil
end
local function log(p: string)
	task.spawn(invoke, Engagement, "Log", p)
end

local currentPrompt = false
local count = 0
local function setPrompt(prompt: boolean)
	count += 1
	currentPrompt = prompt
	LocalPlayer:SetAttribute("EngagementPromptOpen", if prompt then true else nil)
	if prompt then
		local thisCount = count
		task.delay(90, function()
			if count == thisCount then
				currentPrompt = false
				LocalPlayer:SetAttribute("EngagementPromptOpen", nil)
			end
		end)
	end
end
for _, key in ipairs({ "PromptProductPurchaseRequested", "PromptGamePassPurchaseRequested", "PromptPurchaseRequested" }) do
	pcall(function()
		MarketplaceService[key]:Connect(function()
			setPrompt(true)
		end)
	end)
end
for _, key in ipairs({ "PromptProductPurchaseFinished", "PromptGamePassPurchaseFinished", "PromptPurchaseFinished" }) do
	pcall(function()
		MarketplaceService[key]:Connect(function()
			setPrompt(false)
		end)
	end)
end

local childNames = { "CommunityChestGui" }
local function menuOpen()
	for _, childName in ipairs(childNames) do
		local screenGui = PlayerGui:FindFirstChild(childName)
		if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then return true end
	end
	return GuiService.MenuIsOpen
end

local function otherNoticeOn(): boolean
	local noticeBanner = PlayerGui:FindFirstChild("NoticeBanner")
	local noticeBannerFrame = noticeBanner and noticeBanner:FindFirstChildOfClass("Frame")
	if noticeBannerFrame and noticeBannerFrame.Visible then return true end
	local rareHatchBanner = PlayerGui:FindFirstChild("RareHatchBanner")
	if rareHatchBanner and rareHatchBanner:IsA("ScreenGui") and rareHatchBanner.Enabled then
		return true
	end
	local purchaseBanners = PlayerGui:FindFirstChild("PurchaseBanners")
	if purchaseBanners then
		for _, guiObject in ipairs(purchaseBanners:GetChildren()) do
			if guiObject:IsA("GuiObject") and guiObject.Visible then return true end
		end
	end
	local levelUpPops = PlayerGui:FindFirstChild("LevelUpPops")
	local levelUpPopsFrame = levelUpPops and levelUpPops:FindFirstChildOfClass("Frame")
	local levelUp = levelUpPopsFrame and levelUpPopsFrame:FindFirstChild("LevelUp")
	if levelUp and levelUp:IsA("GuiObject") and levelUp.Visible then return true end
	return false
end
local function inSpawn(): boolean
	local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return false end
	local position = humanoidRootPart.Position

	return position.Y > MapConfig.LobbyY - 3 and position.Z > MapConfig.ThrowLineZ - 30
end
local function eligible()
	return NotificationQueue.Free() and inSpawn() and not currentPrompt and not menuOpen() and not otherNoticeOn()
end

local startTime
local lastTime = -1_000_000_000
local function sessionT()
	return if startTime then os.clock() - startTime else 0
end

local v
local function makeCanShow(key: string, flag: boolean?)
	return function()
		if NotificationQueue.Current() == key then
			return flag == true or eligible()
		elseif not eligible() then
			v = nil
			return false
		end
		v = v or os.clock()
		if os.clock() - v < 3 then return false end
		if sessionT() < k(EngagementConfig.JoinGrace) then
			return false
		end
		return os.clock() - lastTime >= k(EngagementConfig.Gap)
	end
end

local function topY(): number
	local globalRankHUD = PlayerGui:FindFirstChild("GlobalRankHUD")

	local popupBaseY = globalRankHUD
		and (tonumber(globalRankHUD:GetAttribute("PopupBaseY")) or tonumber(globalRankHUD:GetAttribute("PopupY")))
	return (popupBaseY or 38) + 2
end
local function uiScale(xOffset: number): number
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local v = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	return math.min(
		math.max(HudAssets.Scale(viewportSize.Y) * 0.95, if v then 0.8 else 0.74),
		1.1,
		viewportSize.X * 0.92 / xOffset
	)
end
local screenGui = new("ScreenGui", {
	Name = "EngagementNotice", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)
local function chime()
	local indexOpen = UIFeedback.Sounds and UIFeedback.Sounds.IndexOpen
	local sound = new("Sound", {
		Name = "OfflineClick",
		SoundId = if indexOpen then indexOpen.id else "rbxassetid://124993589864467",
		Volume = if indexOpen then indexOpen.vol else 0.55,
		PlaybackSpeed = 1.6,
	}, SoundService)
	local uiSounds = SoundService:FindFirstChild("UISounds")
	if uiSounds and uiSounds:IsA("SoundGroup") then sound.SoundGroup = uiSounds end
	sound:Play()
	task.delay(1, function() sound:Destroy() end)
end

local function showOffline(amount: number, callback)
	local xOffset = 980
	local scale = uiScale(980)
	-- EssenceConfig does not exist in this build's Shared folder. Load it
	-- defensively (unguarded WaitForChild here yielded forever) and fall
	-- back to the plain cash banner.
	local essenceOk, EssenceConfig = pcall(function()
		return require(Shared:WaitForChild("EssenceConfig", 2))
	end)
	local flag = essenceOk and type(EssenceConfig) == "table" and EssenceConfig.Active() == true
	if flag then
		xOffset = game:GetService("TextService")
			:GetTextSize(
				("Your Realm II plot earns %s Void Essence a day while you're offline!"):format(EssenceConfig.Short(amount)),
				38,
				FredokaOne,
				Vector2.new(9999, 200)
			).X
			+ 24
		scale = math.min(uiScale(xOffset), Workspace.CurrentCamera.ViewportSize.X * 0.54 / xOffset)
	end
	local frame = new("Frame", {
		Name = "OfflineEarnings", AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1, Active = false,
		Position = UDim2.new(0.5, 0, 0, topY() + 2), Size = UDim2.fromOffset(xOffset, 50),
	}, screenGui)
	local uiScale2 = new("UIScale", { Scale = scale * 0.6 }, frame)
	local textLabel = new("TextLabel", {
		Name = "Text", BackgroundTransparency = 1, Active = false, Size = UDim2.fromScale(1, 1), Font = FredokaOne, RichText = true, TextScaled = true,
		TextWrapped = false,
		TextColor3 = white, TextTransparency = 1,
		Text = ("🤑 Your animals earn <font color=\"%s\">%s</font> a day while you're offline!"):format(
			"#82FF5A",
			NumberFormat.Money(amount)
		),
	}, frame)
	if flag then
		textLabel.TextScaled = false
		textLabel.TextSize = 38
	else
		new("UITextSizeConstraint", { MaxTextSize = 38, MinTextSize = 16 }, textLabel)
	end
	local uiStroke = new("UIStroke", {
		Thickness = 3,
		Color = color,
		LineJoinMode = Enum.LineJoinMode.Round,
		Transparency = 1,
	}, textLabel)
	tw(textLabel, 0.14, { TextTransparency = 0 })
	tw(uiStroke, 0.14, { Transparency = 0 })
	tw(frame, 0.26, { Position = UDim2.new(0.5, 0, 0, topY() + 18) }, Enum.EasingStyle.Back)
	tw(uiScale2, 0.32, { Scale = scale }, Enum.EasingStyle.Back)
	chime()
	local done = false
	local functions = {}
	function functions.Hide(flag: boolean?)
		if done then return end
		done = true
		if flag then
			frame:Destroy()
			lastTime = os.clock()
			callback(false)
			return
		end
		tw(textLabel, 0.45, { TextTransparency = 1 })
		tw(uiStroke, 0.45, { Transparency = 1 })
		tw(frame, 0.45, { Position = UDim2.new(0.5, 0, 0, topY() + 8) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.47, function()
			frame:Destroy()
			lastTime = os.clock()
			callback(false)
		end)
	end
	task.delay(EngagementConfig.OfflineSeconds, function() functions.Hide(false) end)
	return functions
end

local count2 = 0
local flag = false
local set = {}

local function showInvite(callback)
	log("InviteShown")

	task.spawn(function()
		setPrompt(true)
		local success, result = pcall(function()
			return GroupService:PromptJoinAsync(CommunityChestConfig.GroupId)
		end)
		setPrompt(false)
		if success then
			local kind = if typeof(result) == "EnumItem" then result.Name else tostring(result)
			flag = true
			if kind == "Joined" or kind == "AlreadyMember" then
				log("InviteAccepted")
				log("InviteJoined")
			elseif kind == "JoinRequestPending" then
				log("InviteAccepted")
			else
				log("InviteDismissed")
			end
		end

		lastTime = os.clock()
		callback(true)
	end)

	return { Hide = function() end }
end

local v2 = (EngagementConfig.RsvpFirstMin or 300)
	+ math.random() * math.max(0, (EngagementConfig.RsvpFirstMax or 480) - (EngagementConfig.RsvpFirstMin or 300))
local flag2 = EngagementConfig.RsvpEnabled == false
local flag3 = false
local v3
local flag4 = false
local flag5 = false
local unix
local currentId
local v4
local function rsvpLongWait(): boolean
	return v4 ~= nil and os.clock() - v4 >= k(EngagementConfig.RsvpMaxWait or 240)
end
local function rsvpDbg(...)
	if RunService:IsStudio() then print("[EventRSVP]", ...) end
end

local set2 = {}
local function rsvpLog(p: string, value: string?)
	local text = p .. "|" .. (value or "")
	if set2[text] then return end
	set2[text] = true
	rsvpDbg("log", p, value)
	task.spawn(invoke, Engagement, "RsvpLog", p, value)
end

local function now(): number
	return Workspace:GetServerTimeNow()
end
local function field(dict, key: string)
	local success, result = pcall(function() return dict[key] end)
	return if success then result else nil
end

local function toUnix(value)
	if typeof(value) == "DateTime" then return value.UnixTimestamp end
	if type(value) == "number" then return value end
	if type(value) == "table" and tonumber(value.Year) and tonumber(value.Month) and tonumber(value.Day) then
		local success, result = pcall(
			DateTime.fromUniversalTime,
			value.Year,
			value.Month,
			value.Day,
			value.Hour or 0,
			value.Minute or 0,
			value.Second or 0,
			value.Millisecond or 0
		)
		if success and result then return result.UnixTimestamp end
	end
	return nil
end

local function eventOpen(p)
	if type(p) ~= "table" then return false, nil end
	if type(field(p, "Id")) ~= "string" then
		return false, nil
	end
	if field(p, "HasStarted") == true or field(p, "HasEnded") == true then
		return false, nil
	end
	local experienceEventStatus = field(p, "Status")
	if experienceEventStatus ~= nil and experienceEventStatus ~= Enum.ExperienceEventStatus.Active then
		return false, nil
	end
	local unix = toUnix(field(p, "StartTime"))
	local unix2 = toUnix(field(p, "EndTime"))
	if unix2 and now() >= unix2 then
		return false, nil
	end
	if unix and now() >= unix - (EngagementConfig.RsvpStopBefore or 120) then
		return false, nil
	end
	return true, unix
end
local function rsvpCall(p: string, p2: string, p3)
	for _ = 1, 3 do
		local result = invoke(Engagement, p, p2, p3)
		if not result or result.reason ~= "busy" then return result end
		task.wait(0.4)
	end
	return nil
end
local function statusName(rsvpStatus): string?
	if rsvpStatus == Enum.RsvpStatus.Going then return "Going" end
	if rsvpStatus == Enum.RsvpStatus.NotGoing then return "NotGoing" end
	if rsvpStatus == Enum.RsvpStatus.None then return "None" end
	return nil
end

local function rsvpAnswered(rsvpStatus): boolean
	if RunService:IsStudio() and LocalPlayer:GetAttribute("EngagementForceRsvp") == true then
		return false
	end
	return rsvpStatus == Enum.RsvpStatus.Going or rsvpStatus == Enum.RsvpStatus.NotGoing
end

local function rsvpBusyCause(): string?
	if LocalPlayer:GetAttribute("IsTraining") == true and not rsvpLongWait() then
		return "Training"
	end
	if LocalPlayer:GetAttribute("CommunityPromptOpen") == true then return "Prompt" end
	local map = Workspace:FindFirstChild("Map")
	local luckySpin = map and map:FindFirstChild("LuckySpin")
	local spinState = luckySpin and luckySpin:GetAttribute("SpinState")
	if spinState ~= nil and spinState ~= "idle" then return "Spin" end
	local ownerBanner = PlayerGui:FindFirstChild("OwnerBanner")
	if ownerBanner and ownerBanner:IsA("ScreenGui") and ownerBanner.Enabled then
		for _, guiObject in ipairs(ownerBanner:GetChildren()) do
			if guiObject:IsA("GuiObject") and guiObject.Visible then return "Notice" end
		end
	end
	return nil
end
local function rsvpBusy(): boolean
	return rsvpBusyCause() ~= nil
end

local function rsvpRelaxedFree()
	if LocalPlayer:GetAttribute("DataLoaded") ~= true then return false end
	local throwMode = LocalPlayer:GetAttribute("ThrowMode")
	local throwMeterActive = throwMode == "aiming" and LocalPlayer:GetAttribute("ThrowMeterActive") == true
	if throwMode ~= nil and throwMode ~= "idle" and not throwMeterActive then return false end
	if LocalPlayer:GetAttribute("IsTraining") ~= true and not throwMeterActive then return false end
	if LocalPlayer:GetAttribute("IsThrowing") == true then return false end

	if LocalPlayer:GetAttribute("InThrowCinematic") == true and not throwMeterActive then
		return false
	end
	if LocalPlayer:GetAttribute("CatchBannerBusy") == true then return false end
	if (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) > 0 or NotificationQueue.PostTutorialQuiet() then
		return false
	end
	for _, childName in ipairs(NotificationQueue.MENUS) do
		local screenGui = PlayerGui:FindFirstChild(childName)
		if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then return false end
	end
	return inSpawn() and not currentPrompt and not menuOpen() and not otherNoticeOn() and not rsvpBusy()
end
local function deferCause()
	if (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) > 0 then return "Tutorial" end
	local throwMode = LocalPlayer:GetAttribute("ThrowMode")
	if
		throwMode ~= nil and throwMode ~= "idle"
		or LocalPlayer:GetAttribute("IsThrowing") == true
		or LocalPlayer:GetAttribute("InThrowCinematic") == true
	then
		return "Throw"
	end
	if LocalPlayer:GetAttribute("CatchBannerBusy") == true then return "Catch" end
	if menuOpen() then return "Menu" end
	for _, childName in ipairs(NotificationQueue.MENUS) do
		local screenGui = PlayerGui:FindFirstChild(childName)
		if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then return "Menu" end
	end
	if not NotificationQueue.Free() then return "Scene" end
	if not inSpawn() then
		return "Location"
	end
	if currentPrompt then return "Prompt" end
	if otherNoticeOn() then return "Notice" end
	return rsvpBusyCause()
end

local function showRsvp(p: string, callback)
	local functions = { Hide = function() end }
	if flag5 then
		callback(false)
		return functions
	end
	flag5 = true
	task.spawn(function()
		local flag = false
		local function done()
			if not flag then
				flag = true
				flag5 = false
				lastTime = os.clock()
				callback(true)
			end
		end

		local success, result = pcall(function() return SocialService:GetExperienceEventAsync(p) end)
		if not success then
			rsvpDbg("recheck failed", result)
			rsvpLog("ApiFail", "Recheck")
			flag2 = true
			done()
			return
		end
		if not eventOpen(result) then
			rsvpDbg("event gone / started")
			rsvpLog("Skip", "EventClosed")
			flag2 = true
			done()
			return
		end
		local success2, result2 = pcall(function() return SocialService:GetEventRsvpStatusAsync(p) end)
		if not success2 then
			rsvpLog("ApiFail", "Status")
		end

		if success2 and rsvpAnswered(result2) then
			rsvpLog("Skip", "Already" .. statusName(result2))
			flag2 = true
			rsvpCall("RsvpResult", p, statusName(result2))
			done()
			return
		elseif (not eligible() or rsvpBusy()) and (not rsvpLongWait() or not rsvpRelaxedFree()) then
			rsvpLog("Defer", "Raced")
			v3 = nil
			NotificationQueue.Forget("rsvp:" .. p)
			done()
			return
		end
		local result3 = rsvpCall("RsvpBegin", p)
		if not result3 or not result3.ok then
			rsvpDbg("server said no:", result3 and result3.reason)
			rsvpLog("Skip", if result3 and type(result3.reason) == "string" then result3.reason else "NoReply")
			flag2 = true
			done()
			return
		end
		flag4 = true
		rsvpDbg("opening the Roblox RSVP modal", p)
		setPrompt(true)
		local success3, result4 = pcall(function() return SocialService:PromptRsvpToEventAsync(p) end)
		setPrompt(false)
		flag2 = true
		if success3 then
			rsvpDbg("answered:", result4)
			rsvpCall("RsvpResult", p, statusName(result4) or "None")
		else
			rsvpDbg("prompt failed:", result4)
			rsvpLog("ApiFail", "Prompt")
			rsvpCall("RsvpAbort", p)
		end

		done()
	end)
	return functions
end

local function rsvpDiscover()
	flag3 = true
	rsvpLog("Due")
	local success, result = pcall(function()
		local success = pcall(function()
			return SocialService.GetUpcomingExperienceEventsAsync and SocialService.PromptRsvpToEventAsync
		end)
		if not success then
			rsvpDbg("API not available on this client")
			rsvpLog("Skip", "NoApi")
			flag2 = true
		else
			local success2, result = pcall(function()
				return SocialService:GetUpcomingExperienceEventsAsync()
			end)
			if not success2 or type(result) ~= "table" then
				rsvpDbg("upcoming failed:", result)
				rsvpLog("ApiFail", "Upcoming")
				flag2 = true
			else
				local v
				local unix2 = math.huge
				for _, v5 in ipairs(result) do
					local success3, unix3 = eventOpen(v5)
					if success3 and unix2 > (unix3 or math.huge) then
						v = v5
						unix2 = unix3 or math.huge
					end
				end
				if not v then
					rsvpDbg("no open upcoming event")
					rsvpLog("Skip", "NoEvent")
					flag2 = true
				else
					local id = field(v, "Id")
					unix = if unix2 < math.huge then unix2 else nil
					local success3, v5 = pcall(function()
						return SocialService:GetEventRsvpStatusAsync(id)
					end)
					if not success3 then
						rsvpLog("ApiFail", "Status")
						v5 = field(v, "UserRsvpStatus")
					end

					if rsvpAnswered(v5) then
						rsvpDbg("already answered:", v5)
						flag2 = true
						rsvpLog("Skip", "Already" .. statusName(v5))
						rsvpCall("RsvpResult", id, statusName(v5))
						return
					end
					local result2 = rsvpCall("RsvpCheck", id)
					if result2 and result2.ok and result2.allowed then
						local key = "rsvp:" .. id
						local canShow = makeCanShow(key, true)
						v3 = key
						currentId = id
						v4 = v4 or os.clock()
						rsvpDbg("queued", id, field(v, "Title"))
						rsvpLog("Eligible")
						NotificationQueue.Push({
							key = key,
							canShow = function()
								return NotificationQueue.Current() == key or canShow() and not rsvpBusy()
							end,
							isValid = function(): boolean
								if NotificationQueue.Current() == key then return true end
								if flag2 or flag4 or flag5 then return false end
								return unix == nil or now() < unix - (EngagementConfig.RsvpStopBefore or 120)
							end,
							show = function(callback) return showRsvp(id, callback) end,
						})
					else
						rsvpDbg("not allowed:", result2 and result2.reason)
						rsvpLog(
							"Skip",
							if result2 and type(result2.reason) == "string" then result2.reason else "NoReply"
						)
						flag2 = true
					end
				end
			end
		end
	end)
	if not success then
		warn("[EventRSVP]", result)
		rsvpLog("Error")
		flag2 = true
	end
	flag3 = false
end

local count3 = 1
local v5 = EngagementConfig.OfflineAt[1]
local i = 1
local debounce = false
local flag6 = false
local debounce2 = false

local function nextOfflineAfter(count: number)
	return EngagementConfig.OfflineAt[count]
		or EngagementConfig.OfflineAt[#EngagementConfig.OfflineAt]
			+ (count - #EngagementConfig.OfflineAt) * EngagementConfig.OfflineEvery
end

local v6
local function rsvpTryRelaxed(flag: boolean)
	if not v3 or not currentId or flag2 or flag4 or flag5 then
		v6 = nil
	elseif NotificationQueue.Current() ~= nil or NotificationQueue.Free() or not rsvpLongWait() then
		v6 = nil
	elseif
		rsvpRelaxedFree()
		and sessionT() >= k(EngagementConfig.JoinGrace)
		and os.clock() - lastTime >= k(EngagementConfig.Gap)
	then
		if flag then
			v6 = v6 or os.clock()
			if os.clock() - v6 < 1 then return end
		end
		v6 = nil
		rsvpDbg("long wait: opening during", LocalPlayer:GetAttribute("IsTraining") == true and "training" or "the aim")
		showRsvp(currentId, function() end)
	else
		v6 = nil
	end
end
LocalPlayer:GetAttributeChangedSignal("ThrowMeterActive"):Connect(function()
	if LocalPlayer:GetAttribute("ThrowMeterActive") == true then
		task.delay(0.5, function() pcall(rsvpTryRelaxed, false) end)
	end
end)

local function tick()
	if not startTime or debounce2 then return end
	local sessionT2 = sessionT()
	debounce2 = true

	if not EngagementConfig.OfflineOnPlotEntry and not debounce and k(v5) <= sessionT2 then
		local key = "offline:" .. count3
		count3 += 1
		v5 = nextOfflineAfter(count3)
		local result = invoke(Engagement, "Projected")
		local amount = result and result.ok and tonumber(result.amount) or 0
		if amount >= EngagementConfig.OfflineMin then
			debounce = true
			NotificationQueue.Push({
				key = key, canShow = makeCanShow(key),
				isValid = function(): boolean return true end,
				show = function(callback)
					return showOffline(amount, function(...)
						debounce = false
						callback(...)
					end)
				end,
			})
		end
	end
	if
		not flag
		and not flag6
		and i <= #EngagementConfig.InviteAt
		and count2 < 2
		and k(EngagementConfig.InviteAt[i]) <= sessionT2
	then
		local state = invoke(CommunityChest, "State")

		local flag7 = state ~= nil and state.member ~= true and state.known == false
		local flag8 = LocalPlayer.UserId <= 0
		if
			state
			and (state.member or flag7 or flag8)
			and (not RunService:IsStudio() or LocalPlayer:GetAttribute("EngagementForceInvite") ~= true)
		then
			flag = true
		elseif state then
			local key = "invite:" .. i
			i += 1
			flag6 = true
			NotificationQueue.Push({
				key = key, canShow = makeCanShow(key, true),
				isValid = function(): boolean return not flag or NotificationQueue.Current() == key end,
				show = function(callback)
					if not set[key] then
						set[key] = true
						count2 += 1
					end
					return showInvite(function(...)
						flag6 = false
						callback(...)
					end)
				end,
			})
		end
	end
	if not flag2 and not flag4 and not flag3 and v3 == nil and k(v2) <= sessionT2 then
		task.spawn(rsvpDiscover)
	end

	if v3 and not flag2 and not flag4 and not flag5 and NotificationQueue.Current() ~= v3 then
		local value = deferCause()
		if value then
			rsvpLog("Defer", value)
		end
	end
	rsvpTryRelaxed(true)
	debounce2 = false
end

local lastTime2 = -1_000_000_000
local v7 = false
local v8
local function ownPlot()
	local petPlots = Workspace:FindFirstChild("PetPlots")
	if not petPlots then return nil end
	for _, child in ipairs(petPlots:GetChildren()) do
		if child:GetAttribute("OwnerUserId") == LocalPlayer.UserId then return child end
	end
	return nil
end
local function onOwnPlot(): boolean
	local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return false end
	local model = ownPlot()
	if not model or not model:IsA("Model") then
		v8 = nil
		return false
	end
	if not v8 or v8.plot ~= model then
		local success, result, v = pcall(function()
			local cframe, size = model:GetBoundingBox()
			return cframe, size
		end)
		if not success then return false end
		v8 = { cf = result, half = v / 2, plot = model }
	end
	local localPoint = v8.cf:PointToObjectSpace(humanoidRootPart.Position)
	return math.abs(localPoint.X) <= v8.half.X + 1
		and math.abs(localPoint.Z) <= v8.half.Z + 1
		and math.abs(localPoint.Y) <= v8.half.Y + 12
end
local function plotEntryCheck()
	local result = onOwnPlot()
	local v = result and not v7
	v7 = result
	if not EngagementConfig.OfflineOnPlotEntry or not v or debounce or not startTime then return end
	if sessionT() < k(EngagementConfig.OfflineEntryGrace or 6) then
		return
	end
	if os.clock() - lastTime2 < k(EngagementConfig.OfflinePlotCooldown or 300) then
		return
	end
	debounce = true
	task.spawn(function()
		local result = invoke(Engagement, "Projected")
		local amount = result and result.ok and tonumber(result.amount) or 0
		if amount < EngagementConfig.OfflineMin then
			debounce = false
			return
		end
		local key = "offline:plot:" .. count3
		count3 += 1
		local startTime = os.clock()
		local v
		NotificationQueue.Push({
			key = key,
			canShow = function()
				if NotificationQueue.Current() == key then
					return eligible()
				elseif not eligible() then
					v = nil
					return false
				end
				v = v or os.clock()
				return os.clock() - v >= 0.4
			end,
			isValid = function(): boolean
				return NotificationQueue.Current() == key or os.clock() - startTime < 12
			end,
			show = function(callback)
				lastTime2 = os.clock()
				return showOffline(amount, function(...)
					debounce = false
					callback(...)
				end)
			end,
		})
		task.delay(14, function()
			if debounce and NotificationQueue.Current() ~= key then debounce = false end
		end)
	end)
end

local function start()
	if startTime then return end
	startTime = os.clock()
	task.spawn(function()
		while true do
			task.wait(0.3)
			local success, result = pcall(plotEntryCheck)
			if not success then warn("[Engagement] plot entry", result) end
		end
	end)
	task.spawn(function()
		while true do
			task.wait(math.max(0.25, k(EngagementConfig.Tick)))
			local success, result = pcall(tick)
			if not success then
				debounce2 = false
				warn("[Engagement]", result)
			end
		end
	end)
end
if LocalPlayer:GetAttribute("DataLoaded") == true then start() end
LocalPlayer:GetAttributeChangedSignal("DataLoaded"):Connect(function()
	if LocalPlayer:GetAttribute("DataLoaded") == true then start() end
end)

if RunService:IsStudio() then
	LocalPlayer:GetAttributeChangedSignal("EngagementDebug"):Connect(function()
		local engagementDebug = LocalPlayer:GetAttribute("EngagementDebug")
		if engagementDebug == "offline" then
			v5 = sessionT() / (tonumber(EngagementConfig.TestScale) or 1)
		end
		if engagementDebug == "invite" then
			EngagementConfig.InviteAt[i] = sessionT() / (tonumber(EngagementConfig.TestScale) or 1)
		end
		if engagementDebug == "rsvp" then
			v2 = sessionT() / (tonumber(EngagementConfig.TestScale) or 1)
			rsvpDbg("forced due now")
		end
		LocalPlayer:SetAttribute("EngagementDebug", nil)
	end)
end