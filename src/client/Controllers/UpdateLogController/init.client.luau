local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local UpdateLogConfig = require(Shared:WaitForChild("UpdateLogConfig"))
local NoticeBanner = require(Shared:WaitForChild("NoticeBanner"))
local LocalPlayer = Players.LocalPlayer
local set = {}
local flag = false

if workspace:GetAttribute("Dimension") == "Corruption" then
	for _, entry in ipairs(UpdateLogConfig.Entries) do
		for _, code in ipairs(entry.Codes or {}) do
			code.Gives = code.Gives2 or code.Gives
		end
	end
end

local window = require(script:WaitForChild("Window"))({
	player = LocalPlayer, UIKit = UIKit, UIFeedback = UIFeedback, Config = UpdateLogConfig, padHandled = true,
	Art = { Icon = require(Shared:WaitForChild("HudAssets")).Icons.UpdateLog },
	getSeen = function(): number return tonumber(LocalPlayer:GetAttribute("UpdateLogSeen")) or 0 end,
	setSeen = function()
		local updateLogSeen = ReplicatedStorage.Remotes:FindFirstChild("UpdateLogSeen")
		if updateLogSeen then updateLogSeen:FireServer() end
	end,
	codeUsed = function(text: string): boolean
		local updateLogCodes = LocalPlayer:GetAttribute("UpdateLogCodes")
		return set[text:upper()] == true
			or type(updateLogCodes) == "string" and updateLogCodes:find("|" .. text:upper() .. "|", 1, true) ~= nil
	end,
	useCode = function(text: string): string
		local redeemCode = ReplicatedStorage.Remotes:FindFirstChild("RedeemCode")
		local success = false
		local result
		if redeemCode then
			success, result = pcall(function() return redeemCode:InvokeServer(text) end)
		end
		if success and type(result) == "table" and result.ok then
			set[text:upper()] = true
			if type(result.items) == "table" and #result.items > 0 then
				require(Shared:WaitForChild("CodeReward")).Show(result.items)
			else
				NoticeBanner.Show("CODE REDEEMED!", tostring(result.msg or "Rewards added"), "ok", 4)
			end
			return "ok"
		elseif success and type(result) == "table" and result.code == "Already" then
			set[text:upper()] = true
			NoticeBanner.Show("ALREADY REDEEMED", "You already used this code", "warn")
			return "used"
		end
		NoticeBanner.Show(
			"TRY AGAIN",
			tostring(success and type(result) == "table" and result.msg or "The game didn't answer"),
			"info"
		)
		return "busy"
	end,
	openMenu = function(gui, _, close): boolean
		if
			LocalPlayer:GetAttribute("DataLoaded") ~= true
			or (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) > 0
		then
			return false
		end
		if not flag then
			flag = true
			MenuMotion.Register("UpdateLog", { gui = gui, close = close, dismissible = false, cascade = false })
		end
		MenuMotion.Opened("UpdateLog")
		pcall(function() UIFeedback.Focus(true) end)
		return true
	end,
	closeMenu = function()
		MenuMotion.Closed("UpdateLog")
		pcall(function() UIFeedback.Focus(false) end)
	end,
	sound = function(kind: string)
		pcall(function()
			if kind == "open" then
				UIFeedback.Open()
			elseif kind == "close" then
				UIFeedback.Close()
			else
				UIFeedback.Play("Click")
			end
		end)
	end,
})

local updateLogApi = Instance.new("BindableFunction")
updateLogApi.Name = "UpdateLogApi"
function updateLogApi.OnInvoke(kind: string?)
	if kind == "Open" then
		window.Open()
	elseif kind == "Close" then
		window.Close()
	else
		window.Toggle()
	end
	return window.IsOpen()
end
updateLogApi.Parent = script

task.spawn(function()
	while LocalPlayer:GetAttribute("UpdateLogOpen") ~= true do
		LocalPlayer:GetAttributeChangedSignal("UpdateLogOpen"):Wait()
	end
	local NotificationQueue = require(Shared:WaitForChild("NotificationQueue"))
	local v = { ignoreTutorial = workspace:GetAttribute("Dimension") == "Corruption" }
	local v2 = 0
	while v2 < 1.5 do
		task.wait(0.25)
		if (tonumber(LocalPlayer:GetAttribute("UpdateLogSeen")) or 0) >= UpdateLogConfig.Version then
			return
		end
		local playerGui = LocalPlayer.PlayerGui
		local isString = type(LocalPlayer:GetAttribute("OfflinePending")) == "string"
			or LocalPlayer:GetAttribute("GiantEggFight") ~= nil
			or not NotificationQueue.Free(v)
			or playerGui:FindFirstChild("CompensationGui") ~= nil
			or playerGui:FindFirstChild("GiftReceivedGui") ~= nil
		v2 = if isString then 0 else v2 + 0.25
	end
	window.Open()
end)