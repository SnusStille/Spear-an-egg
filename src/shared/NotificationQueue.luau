local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local NotificationQueue = {}

local list = {}
local foundItem
local foundResult
local flag = false
local set = {}
local set2 = {}

local menus = {
	"UpdateLogGui", "AnimalsGui", "PetIndexGui", "SpearShopGui", "RobuxShopGui", "SettingsPanel",
	"LuckySpinGui", "TitlesGui", "SellGui", "OfflineCashGui", "ThrowPowerGui", "DailyRewardsGui",
	"HunterGuildGui", "QuestsGui",
}
NotificationQueue.MENUS = menus

local startTime
local lastTime = -math.huge

local tutorialStep = tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0
LocalPlayer:GetAttributeChangedSignal("TutorialStep"):Connect(function()
	local tutorialStep2 = tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0
	if tutorialStep2 <= 0 and tutorialStep > 0 then startTime = os.clock() end
	tutorialStep = tutorialStep2
end)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local list2 = {
	"machine:", "spear:", "plot:", "preview:", "plotpreview:", "spearpreview:", "announce:", "rsvp:",
	"invite:", "offline:", "hgready:",
}

local startTime2
local function eventQuiet(): boolean
	return ReplicatedStorage:GetAttribute("EventQuiet") == true
end
NotificationQueue.EventQuiet = eventQuiet
ReplicatedStorage:GetAttributeChangedSignal("EventQuiet"):Connect(function()
	if not eventQuiet() then
		startTime2 = os.clock()
	end
end)

function NotificationQueue.PostTutorialQuiet(): boolean
	return startTime ~= nil and os.clock() - startTime < 6.5
end

local currentThrowModules
local function sceneModule(childName: string)
	local throwModules = currentThrowModules
	if not throwModules then
		local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
		local controllers = playerScripts and playerScripts:FindFirstChild("Controllers")
		throwModules = controllers and controllers:FindFirstChild("ThrowModules")
	end

	currentThrowModules = throwModules

	local child = currentThrowModules and currentThrowModules:FindFirstChild(childName)
	if not child then return nil end
	local success, result = pcall(require, child)
	return if success then result else nil
end

function NotificationQueue.Free(options): boolean
	local options2 = options or {}
	if LocalPlayer:GetAttribute("DataLoaded") ~= true then return false end
	if LocalPlayer:GetAttribute("OwnerShowUp") == true then return false end
	if
		LocalPlayer:GetAttribute("RealmShowOn")
		or LocalPlayer:GetAttribute("RealmStoryOn")
		or LocalPlayer:GetAttribute("RealmCardOn")
	then
		return false
	end
	if not options2.essential then
		if eventQuiet() then
			return false
		end
		if startTime2 and os.clock() - startTime2 < 5 then return false end
	end
	if not options2.allowTraining and LocalPlayer:GetAttribute("IsTraining") == true then
		return false
	end
	local throwMode = LocalPlayer:GetAttribute("ThrowMode")
	if throwMode ~= nil and throwMode ~= "idle" then return false end
	if LocalPlayer:GetAttribute("IsThrowing") == true or LocalPlayer:GetAttribute("InThrowCinematic") == true then
		return false
	end
	if not options2.ignoreCatch and LocalPlayer:GetAttribute("CatchBannerBusy") == true then
		return false
	end
	if not options2.ignoreTutorial and (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) > 0 then
		return false
	end
	if not options2.ignoreTutorial and NotificationQueue.PostTutorialQuiet() then return false end
	for _, childName in ipairs({ "EggShowcase", "HatchCinematic", "HatchCine" }) do
		local sceneModule2 = sceneModule(childName)
		if sceneModule2 and sceneModule2.IsPlaying and sceneModule2.IsPlaying() then
			return false
		end
	end

	local success, result = pcall(function()
		return require(script.Parent:WaitForChild("MenuMotion")).AnyOpen()
	end)
	if success and result ~= nil then return false end
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui then
		for _, childName in ipairs(menus) do
			local screenGui = playerGui:FindFirstChild(childName)
			if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then return false end
		end
	end
	return true
end

function NotificationQueue.WaitFree(options, duration: number?): boolean
	local startTime = os.clock()
	while not NotificationQueue.Free(options) do
		if duration and os.clock() - startTime > duration then return false end
		task.wait(0.1)
	end
	return true
end

local list3 = { "machine:", "spear:", "plot:", "preview:", "plotpreview:", "spearpreview:", "announce:" }
function NotificationQueue.Push(p): boolean
	if eventQuiet() then
		for _, item in ipairs(list2) do
			if p.key:sub(1, #item) == item then return false end
		end
	end
	if (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) > 0 then
		for _, item in ipairs(list3) do
			if p.key:sub(1, #item) == item then return false end
		end
	end
	if set[p.key] then return false end
	set[p.key] = true
	table.insert(list, p)
	return true
end

function NotificationQueue.Forget(key: string)
	set[key] = nil
	set2[key] = nil
end

function NotificationQueue.Current()
	return foundItem and foundItem.key or nil
end

local list4 = { "machine:", "spear:", "plot:", "preview:", "plotpreview:", "spearpreview:" }
function NotificationQueue.IsUpgrade(text: string): boolean
	for _, item in ipairs(list4) do
		if text:sub(1, #item) == item then return true end
	end
	return false
end

local options = { allowTraining = true, ignoreTutorial = true }

local v
local count = 0
local function finish()
	count += 1
	lastTime = os.clock()
	foundItem = nil
	foundResult = nil
	flag = false
end

local function step()
	if foundItem then
		local currentFoundItem = foundItem
		local valid = pcall(currentFoundItem.isValid) and currentFoundItem.isValid()
		if not valid then
			if foundResult then pcall(foundResult.Hide, false) end
			finish()
			return
		elseif
			not (
				NotificationQueue.Free(if currentFoundItem.training then options else nil)
				and (
					currentFoundItem.canShow == nil
					or pcall(currentFoundItem.canShow) and currentFoundItem.canShow()
				)
			)
		then
			if foundResult and type(foundResult.SetVisible) == "function" then
				if not flag then
					flag = true
					pcall(foundResult.SetVisible, false)
				end
			else
				if foundResult then pcall(foundResult.Hide, true) end
				finish()
			end

			return
		elseif flag then
			flag = false
			if foundResult then pcall(foundResult.SetVisible, true) end
		end
		return
	end
	if #list == 0 then return end
	local free = NotificationQueue.Free()
	local v2 = free or NotificationQueue.Free(options)
	if not v2 then return end

	if free then
		v = v or os.clock()
	else
		v = nil
	end
	if os.clock() - lastTime < 1.1 then return end

	if startTime and os.clock() - startTime < 90 and os.clock() - lastTime < 2.5 then return end
	if startTime2 and os.clock() - startTime2 < 60 and os.clock() - lastTime < 3 then return end

	for i = 1, 2 do
		local i2 = 1
		while i2 <= #list do
			local item = list[i2]
			local v3 = item.training == true and v2 or free and v ~= nil and os.clock() - v >= 1.6
			if (i == 1) == (item.low ~= true) and not v3 then
				i2 += 1
			elseif (i == 1) == (item.low ~= true) then
				local success, result = pcall(item.isValid)
				if not success or not result then
					table.remove(list, i2)
				elseif item.canShow ~= nil and (not pcall(item.canShow) or not item.canShow()) then
					i2 += 1
				elseif set2[item.key] then
					table.remove(list, i2)
				else
					table.remove(list, i2)
					set2[item.key] = true
					foundItem = item
					if game:GetService("RunService"):IsStudio() then
						local debugNQLog = tostring(LocalPlayer:GetAttribute("DebugNQLog") or "")
						debugNQLog ..= string.format(
							"%s@%.1f/s%s/tr%s; ",
							item.key:sub(1, 24),
							os.clock(),
							tostring(LocalPlayer:GetAttribute("TutorialStep")),
							tostring(LocalPlayer:GetAttribute("IsTraining"))
						)
						LocalPlayer:SetAttribute("DebugNQLog", debugNQLog:sub(-900))
					end
					count += 1
					local thisCount = count
					local success2, result2 = pcall(item.show, function(_: boolean)
						if count == thisCount then
							finish()
						end
					end)
					if success2 then
						foundResult = result2
						return
					end
					finish()
					return
				end
			else
				i2 += 1
			end
		end
	end
end

task.spawn(function()
	while true do
		step()
		task.wait(0.1)
	end
end)

for _, attributeName in ipairs({ "ThrowMode", "IsThrowing", "InThrowCinematic" }) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(function() task.defer(step) end)
end

return NotificationQueue