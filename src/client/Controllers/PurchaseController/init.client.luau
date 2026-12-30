local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local NoticeBanner = require(Shared:WaitForChild("NoticeBanner"))
local PurchaseBanner = require(Shared:WaitForChild("PurchaseBanner"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local ProductCatalog = require(Shared:WaitForChild("ProductCatalog"))
local UIKit = require(Shared:WaitForChild("UIKit"))
local _, _ = pcall(function() return require(Shared:WaitForChild("RareHatchBanner")) end)

local RewardShowcase = require(Shared:WaitForChild("RewardShowcase"))
local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))

local RobuxShopConfig = require(Shared:WaitForChild("RobuxShopConfig"))
local artsById = {}
for _, creature in ipairs(RobuxShopConfig.RiftVault.Creatures or {}) do
	artsById[creature.Id] = creature.Art
end
local v = {
	x2Speed = HudAssets.Icons.Speed,
	x2Cash = ShopFxAssets.Cash4,
	x2Power = ShopFxAssets.Power3,
	x2Luck = "rbxassetid://129999605379344",
	AutoSkip = ShopFxAssets.PassTicket,
	AutoTrain = ShopFxAssets.Power3,
	VIP = "rbxassetid://128122307440401",
}
local dict = {
	x2Speed = "x2 TRAINING SPEED FOREVER!",
	x2Cash = "x2 CASH FOREVER!",
	x2Power = "x2 POWER FOREVER!",
	x2Luck = "x2 LUCK FOREVER!",
	AutoSkip = "QUICK HATCH UNLOCKED!",
	AutoTrain = "AUTO TRAIN UNLOCKED!",
	VIP = "WELCOME, VIP!",
}
local function showcase(title: string, icon: string?, text: string, color: Color3?, glow: Color3?)
	RewardShowcase.Show({
		title = title, items = { { icon = icon or ShopFxAssets.Gift, text = text, color = color } }, glow = glow, sound = false,
		valid = if icon == "rbxassetid://117669271733962"
			then function(): boolean
				return (tonumber(game:GetService("Players").LocalPlayer:GetAttribute("LuckCharges")) or 0) >= 1
			end
			else nil,
	})
end

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Purchase = Remotes:WaitForChild("Purchase")
local PurchaseResult = Remotes:WaitForChild("PurchaseResult")

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(18, 18, 22)

local function notice(p: string, p2: string?)
	pcall(NoticeBanner.Show, p, p2, "info")
end

local dict2 = {
	["Coming soon"] = { "SHOP PREVIEW", "Sales are currently off for this item." },
	["Slow down"] = { "ONE MOMENT", "Wait a few seconds before another purchase." },
	["Price unavailable"] = { "PRICE UNAVAILABLE", "Roblox could not confirm a live price. Try again shortly." },
	["Already owned"] = { "ALREADY OWNED", "You already have this pass" },
	["Max level"] = { "MAX LEVEL", "Your machine is already at the highest level" },
	["Max Power reached"] = { "MAX POWER", "You already have max Power. It rises with every new world!" },
	["Not available in your region"] = {
		"NOT AVAILABLE IN YOUR REGION",
		"Random rewards and Luck boosts can't be bought here",
	},
	["Loading data"] = { "ONE MOMENT", "Your data is still loading" },
	["Finish the tutorial first"] = { "NOT YET", "Finish the tutorial first" },
	["Gift on its way"] = { "GIFT ON ITS WAY", "Someone is gifting you this pass right now" },
	["Potion time is full"] = { "POTION TIME IS FULL", "You can keep up to 24 hours of potion time" },
}
local lastTime = -math.huge
local requesting = false
local function buy(value: string)
	if requesting or os.clock() - lastTime < 1 then return { ok = false, reason = "Slow down" } end
	requesting = true
	lastTime = os.clock()
	local success, result = pcall(function() return Purchase:InvokeServer("Buy", value) end)
	requesting = false
	if not success or type(result) ~= "table" then
		notice("TRY AGAIN", "The shop didn't answer")
		return { ok = false }
	end
	if not result.ok then
		local entry = dict2[result.reason or ""]
		if entry then
			notice(entry[1], entry[2])
		else
			notice("TRY AGAIN", tostring(result.reason or ""))
		end
	end
	return result
end

-- Dialog events are informational only. The server confirms entitlements
-- and only ProcessReceipt may grant a repeatable product.
local market = game:GetService("MarketplaceService")
market.PromptProductPurchaseFinished:Connect(function(uid, id, purchased)
	if uid == LocalPlayer.UserId and not purchased and ProductCatalog.ByProductId(id) then
		notice("PURCHASE CLOSED", "No purchase was confirmed.")
	end
end)
market.PromptGamePassPurchaseFinished:Connect(function(player, id, purchased)
	if player == LocalPlayer and not purchased and ProductCatalog.ByPassId(id) then
		notice("PASS PURCHASE CLOSED", "No purchase was confirmed.")
	end
end)
local idSet = {}
local chancesById = {}
for _, v2 in ipairs(ProductCatalog.RiftOdds()) do
	chancesById[v2.Id] = v2.Chance
end
local texts = {
	x2Speed = "You train twice as fast now!",
	x2Cash = "x2 Cash is now active!",
	x2Power = "x2 Power is now active!",
	x2Luck = "x2 Luck is now active!",
	AutoSkip = "Quick Hatch is yours! Switch it on in Settings",
	AutoTrain = "Auto Train is yours! Switch it on in Settings",
	VIP = "You are VIP now! Wear the title in the Titles menu",
}

local RiftOpening = require(script:WaitForChild("RiftOpening"))
local function ack(id: string)
	task.spawn(function() pcall(function() Purchase:InvokeServer("Ack", id) end) end)
end
local PurchaseFx = require(script:WaitForChild("PurchaseFx"))

local function whenFree(callback)
	task.spawn(function()
		local startTime = os.clock()
		while RiftOpening.IsBusy() and os.clock() - startTime < 120 do
			task.wait(0.25)
		end
		pcall(callback)
	end)
end
local function present(data, flag: boolean?, flag2: boolean?)
	if type(data) ~= "table" or type(data.Id) ~= "string" or idSet[data.Id] or data.Id == "COMP_R2X" then
		return
	end
	idSet[data.Id] = true
	local r = data.R or {}
	local key = data.Key or r.K
	local result = ProductCatalog.Get(key)
	local kind = data.Kind or result and result.Kind
	if kind == "SantaEgg" and result then
		notice("SANTA SHOP", ("+%d Santa Egg%s! Open in Shop → Featured."):format(result.Count, if result.Count == 1 then "" else "s"))
		return
	end
	local robux = if result then result.Robux else 0

	if not flag and not flag2 and kind ~= "RiftEgg" and kind ~= "TrainBubble" then
		if kind == "Spin" then
			whenFree(function()
				PurchaseFx.Spins(tonumber(r.A) or result and result.Spins or 1, robux)
			end)
		else
			whenFree(function() PurchaseFx.Tier(robux) end)
		end
	end

	local flag3 = not flag and not flag2
	if flag3 and (kind == "VoidIntro" or kind == "VoidBundle") then
		whenFree(function()
			showcase(
				"PURCHASED!",
				"rbxassetid://117669271733962",
				"+" .. tostring(tonumber(r.A) or result and result.Count or 1) .. " VOID SPEAR"
					.. ((tonumber(r.A) or result and result.Count or 1) ~= 1 and "S" or "") .. "!",
				Color3.fromRGB(214, 170, 255),
				Color3.fromRGB(172, 104, 255)
			)
		end)
	elseif flag3 and kind == "AutoTrain" then
		whenFree(function()
			showcase(
				"UNLOCKED!",
				ShopFxAssets.Gift,
				"AUTO TRAIN!",
				Color3.fromRGB(190, 240, 255),
				Color3.fromRGB(96, 200, 255)
			)
		end)
	elseif flag3 and kind == "StarterPack" then
		whenFree(function()
			showcase(
				"PURCHASED!",
				ShopFxAssets.Gift,
				"STARTER PACK!",
				Color3.fromRGB(255, 240, 150),
				Color3.fromRGB(96, 240, 216)
			)
		end)
	elseif flag3 and kind == "OfflineX2" then
		whenFree(function()
			showcase(
				"PURCHASED!",
				ShopFxAssets.Cash4,
				"x2 OFFLINE CASH!",
				Color3.fromRGB(150, 255, 110),
				Color3.fromRGB(170, 255, 170)
			)
		end)
	end
	if data.NoAck then return end
	if kind == "Cash" then
		local text = "+" .. NumberFormat.Money(tonumber(r.A) or 0) .. " cash added!"
		if flag3 then
			local cash4 = ShopFxAssets[key] or ShopFxAssets.Cash4
			whenFree(function()
				showcase(
					"PURCHASED!",
					cash4,
					"+" .. NumberFormat.Money(tonumber(r.A) or 0) .. " CASH!",
					Color3.fromRGB(150, 255, 110),
					Color3.fromRGB(170, 255, 170)
				)
			end)
		else
			PurchaseBanner.Success("robux:" .. key, { text = text })
		end
	elseif kind == "Power" then
		local text = "+" .. NumberFormat.Abbreviate(tonumber(r.A) or 0) .. " Power added!"
		if flag3 then
			local power3 = ShopFxAssets[key] or ShopFxAssets.Power3
			whenFree(function()
				showcase(
					"PURCHASED!",
					power3,
					"+" .. NumberFormat.Abbreviate(tonumber(r.A) or 0) .. " POWER!",
					Color3.fromRGB(255, 214, 110),
					Color3.fromRGB(255, 196, 90)
				)
			end)
		else
			PurchaseBanner.Success("robux:" .. key, { text = text })
		end
	elseif kind == "TrainBubble" then
		if not flag3 or LocalPlayer:GetAttribute("IsTraining") ~= true then
			PurchaseBanner.Success("robux:" .. tostring(key), {
				text = "+" .. NumberFormat.Abbreviate(tonumber(r.A) or 0) .. " Power added! (x50)",
			})
		end
	elseif kind == "Pass" then
		if key == "VIP" then
			task.spawn(function()
				local achievements = game:GetService("ReplicatedStorage")
					:WaitForChild("Remotes")
					:WaitForChild("Achievements")
				for _ = 1, 6 do
					task.wait(1)
					local success, result = pcall(function()
						return achievements:InvokeServer("Equip", "VIP")
					end)
					if success and type(result) == "table" and result.ok ~= false then
						break
					end
				end
			end)
			whenFree(function()
				RewardShowcase.Show({
					title = "WELCOME, VIP!",
					items = {
						{ icon = v.VIP, text = "VIP TITLE: ON", color = Color3.fromRGB(255, 222, 120) },
						{ icon = ShopFxAssets.Power3, text = "+25% POWER: ON", color = Color3.fromRGB(150, 230, 255) },
						{
							icon = require(
								game:GetService("ReplicatedStorage")
									:WaitForChild("Shared")
									:WaitForChild("SpearHandlingConfig")
							).Icons.VIP_Kingmaker,
							text = "KINGMAKER SPEAR: IN YOUR SPEARS",
							color = Color3.fromRGB(255, 200, 90),
						},
					},
					glow = Color3.fromRGB(255, 214, 120),
					sound = false,
				})
			end)
		elseif flag3 then
			whenFree(function()
				showcase(
					"GAME PASS UNLOCKED!",
					v[key] or ShopFxAssets.PassTicket,
					dict[key] or "PASS ACTIVATED!",
					nil,
					Color3.fromRGB(255, 214, 120)
				)
			end)
		else
			PurchaseBanner.Success("robux:" .. key, { text = texts[key] or "Pass activated!" })
		end
	elseif kind == "Potion" then
		local isLuckPotion = key == "LuckPotion"
		local text = isLuckPotion and "x2 LUCK +15 MIN!" or "x2 TRAINING POWER +15 MIN!"

		if flag3 then
			whenFree(function()
				showcase(
					"POTION ACTIVE!",
					isLuckPotion and "rbxassetid://129999605379344" or "rbxassetid://91888380548629",
					text,
					if isLuckPotion then Color3.fromRGB(150, 255, 140) else Color3.fromRGB(255, 150, 160),
					if isLuckPotion then Color3.fromRGB(120, 235, 120) else Color3.fromRGB(255, 120, 140)
				)
			end)
		else
			PurchaseBanner.Success("robux:" .. key, { text = text })
		end
	elseif kind == "Gift" then
		if flag3 then
			whenFree(function()
				showcase(
					"GIFT SENT!",
					ShopFxAssets.Gift,
					tostring(result and result.Name or "Gift"):gsub("^Gift: ", ""):upper(),
					nil,
					Color3.fromRGB(255, 160, 220)
				)
			end)
		end
	elseif kind == "Exclusive" then
		local v2 = type(r.P) == "table" and r.P[1] or result and result.PetId
		local v3 = v2 and PetConfig.Get(v2)
		local name = string.upper(tostring(v3 and v3.Name or "Exclusive Creature"))

		if flag3 then
			whenFree(function()
				showcase(
					"CREATURE UNLOCKED!",
					artsById[v2 or ""] or "rbxassetid://117669271733962",
					name .. "!",
					Color3.fromRGB(226, 186, 255),
					Color3.fromRGB(172, 104, 255)
				)
			end)
		else
			PurchaseBanner.Success("robux:" .. tostring(key), { text = name .. " added to your animals!" })
		end
	elseif kind == "Machine" then
		if r.L and flag3 then
			whenFree(function()
				showcase(
					"PURCHASED!",
					HudAssets.Icons.UpgradeArrow,
					"MACHINE LEVEL " .. tostring(r.L) .. "!",
					Color3.fromRGB(150, 230, 255),
					Color3.fromRGB(120, 200, 255)
				)
			end)
		elseif r.L then
			PurchaseBanner.Success("machine", { level = r.L })
		else
			PurchaseBanner.Success("robux:" .. key, {
				text = "Machine was maxed: +" .. NumberFormat.Money(tonumber(r.A) or 0) .. " instead",
			})
		end
	elseif kind == "RiftEgg" then
		local p = r.P or {}

		if flag then
			RiftOpening.ShowResults(
				p,
				("%d Rift Egg%s opened (not viewed yet)"):format(#p, #p == 1 and "" or "s"),
				function()
					ack(data.Id)
				end
			)
		else
			RiftOpening.Play(p, nil, function()
				ack(data.Id)
			end, function() PurchaseFx.Tier(robux) end)
		end
		return
	end
	ack(data.Id)
end

local fn
local function simPrompt(data)
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local studioSimPromptGui = playerGui:FindFirstChild("StudioSimPromptGui")
	if studioSimPromptGui then studioSimPromptGui:Destroy() end
	local studioSimPromptGui2 = Instance.new("ScreenGui")
	studioSimPromptGui2.Name = "StudioSimPromptGui"
	studioSimPromptGui2.ResetOnSpawn = false
	studioSimPromptGui2.IgnoreGuiInset = true
	studioSimPromptGui2.DisplayOrder = 80
	studioSimPromptGui2.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local textButton = Instance.new("TextButton")
	textButton.Text = ""
	textButton.AutoButtonColor = false
	textButton.Size = UDim2.fromScale(1, 1)
	textButton.BackgroundColor3 = Color3.new(0, 0, 0)
	textButton.BackgroundTransparency = 0.5
	textButton.Parent = studioSimPromptGui2
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(460, 250)
	frame.BackgroundColor3 = white
	frame.Parent = studioSimPromptGui2
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 16)
	uiCorner.Parent = frame
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 4
	uiStroke.Color = color
	uiStroke.Parent = frame
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new(UIKit.C.Panel[1], UIKit.C.Panel[2])
	uiGradient.Parent = frame
	local currentCamera = workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = math.clamp(math.min(vector.X * 0.92 / 460, vector.Y * 0.8 / 250), 0.5, 1.1)
	uiScale.Parent = frame
	fn(frame, "STUDIO TEST PURCHASE", 26, {
		Position = UDim2.fromOffset(0, 12),
		Size = UDim2.new(1, 0, 0, 30),
		TextColor3 = Color3.fromRGB(255, 214, 90),
	})
	fn(frame, tostring(data.Name), 30, { Position = UDim2.fromOffset(16, 52), Size = UDim2.new(1, -32, 0, 36) })
	if type(data.GiftTo) == "string" then
		fn(frame, "for " .. data.GiftTo, 20, {
			Position = UDim2.fromOffset(16, 120),
			Size = UDim2.new(1, -32, 0, 24),
			TextColor3 = Color3.fromRGB(150, 210, 255),
		})
	end
	fn(frame, ("%d Robux  (simulated: no Robux is spent)"):format(tonumber(data.Robux) or 0), 17, {
		Position = UDim2.fromOffset(16, 92),
		Size = UDim2.new(1, -32, 0, 22),
		TextColor3 = Color3.fromRGB(200, 210, 232),
	})
	if type(data.Note) == "string" then
		fn(frame, data.Note, 13, {
			Position = UDim2.fromOffset(16, 116),
			Size = UDim2.new(1, -32, 0, 34),
			TextColor3 = Color3.fromRGB(255, 220, 140),
		})
	end
	local done = false
	local function answer(flag: boolean)
		if done then return end
		done = true
		studioSimPromptGui2:Destroy()
		task.spawn(function()
			pcall(function() Purchase:InvokeServer("SimConfirm", data.Token, flag) end)
		end)
	end
	UIKit.Button(frame, {
		name = "Buy",
		text = "BUY",
		colors = UIKit.C.Green,
		size = UDim2.fromOffset(190, 58),
		anchor = Vector2.new(0, 1),
		position = UDim2.new(0, 24, 1, -20),
		z = 4,
		onClick = function()
			answer(true)
		end,
	})
	UIKit.Button(frame, {
		name = "Cancel",
		text = "CANCEL",
		colors = UIKit.C.Grey,
		size = UDim2.fromOffset(190, 58),
		anchor = Vector2.new(1, 1),
		position = UDim2.new(1, -24, 1, -20),
		z = 4,
		onClick = function()
			answer(false)
		end,
	})
	studioSimPromptGui2.Parent = playerGui
end

local GiftUI = require(script:WaitForChild("GiftUI"))
PurchaseResult.OnClientEvent:Connect(function(kind: string, data)
	if kind == "Granted" then
		present(data)
	elseif kind == "PendingProduct" then
		notice("PURCHASE PENDING", "Saving your reward. Please don't buy it again. Roblox will retry.")
	elseif kind == "PendingPass" then
		notice("VERIFYING PASS", "Roblox hasn't confirmed ownership yet. Rejoin to refresh. Don't buy again.")
	elseif kind == "Held" and type(data) == "table" then
		notice(
			"RIFT EGGS SAVED",
			("%d Rift Egg%s saved: they open if they become available in your region"):format(
				tonumber(data.Count) or 1,
				(tonumber(data.Count) or 1) == 1 and "" or "s"
			)
		)
	elseif kind == "SimPrompt" and type(data) == "table" then
		simPrompt(data)
	elseif kind == "GiftSent" and type(data) == "table" then
		whenFree(function() GiftUI.Sent(data) end)
	elseif kind == "GiftDelivered" and type(data) == "table" then
		task.delay(1.5, function() GiftUI.Delivered(data) end)
	elseif kind == "GiftPending" and type(data) == "table" then
		whenFree(function()
			GiftUI.Pending(data.List, function(p: string)
				local success, result = pcall(function()
					return Purchase:InvokeServer("GiftAccept", p)
				end)
				return if success then result else nil
			end)
		end)
	elseif kind == "GiftReceived" and type(data) == "table" then
		task.delay(
			1.6,
			function()
				whenFree(function()
					present({ Id = data.Id, Key = data.Key, Kind = data.Kind, R = data.R }, false, true)
				end)
			end
		)
	end
end)

task.spawn(function()
	while LocalPlayer:GetAttribute("DataLoaded") ~= true do
		task.wait(0.5)
	end
	task.wait(4)
	pcall(function() Purchase:InvokeServer("GiftPending") end)
	task.wait(0.4)
	local success, result = pcall(function() return Purchase:InvokeServer("Unseen") end)
	if success and type(result) == "table" and type(result.List) == "table" then
		for _, item in ipairs(result.List) do
			present({ Id = item.Id, Key = item.R and item.R.K, R = item.R }, true)
			task.wait(1.2)
		end
	end
end)

local done = false
local function go()
	local compensation = LocalPlayer:GetAttribute("Compensation")
	if type(compensation) ~= "string" or done then return end
	done = true
	task.spawn(function()
		local NotificationQueue = require(Shared:WaitForChild("NotificationQueue"))
		task.wait(6)
		while
			not NotificationQueue.Free({ ignoreTutorial = workspace:GetAttribute("Dimension") == "Corruption" })
			or LocalPlayer.PlayerGui:FindFirstChild("GiftReceivedGui") ~= nil
			or RiftOpening.IsBusy()
		do
			task.wait(0.5)
		end
		task.wait(1)
		local success, result = pcall(
			GiftUI.Compensation,
			compensation,
			function() pcall(function() Purchase:InvokeServer("CompSeen") end) end
		)
		if not success then warn("[Compensation]", result) end
	end)
end
LocalPlayer:GetAttributeChangedSignal("Compensation"):Connect(go)
task.defer(go)

local done2 = false
local function go2()
	local fixedCard = LocalPlayer:GetAttribute("FixedCard")
	if type(fixedCard) ~= "string" or done2 then return end
	done2 = true
	task.spawn(function()
		local NotificationQueue = require(Shared:WaitForChild("NotificationQueue"))
		task.wait(8)
		while
			not NotificationQueue.Free({ ignoreTutorial = workspace:GetAttribute("Dimension") == "Corruption" })
			or LocalPlayer.PlayerGui:FindFirstChild("GiftReceivedGui") ~= nil
			or LocalPlayer:GetAttribute("Compensation") ~= nil
			or RiftOpening.IsBusy()
		do
			task.wait(0.5)
		end
		task.wait(1)
		local success, result = pcall(
			GiftUI.Fixed,
			fixedCard,
			function() pcall(function() Purchase:InvokeServer("FixedSeen") end) end
		)
		if not success then warn("[Fixed card]", result) end
	end)
end
LocalPlayer:GetAttributeChangedSignal("FixedCard"):Connect(go2)
task.defer(go2)

local debounce = false
local function go3()
	local lostCard = LocalPlayer:GetAttribute("LostCard")
	if type(lostCard) ~= "string" or debounce then return end
	debounce = true
	task.spawn(function()
		local NotificationQueue = require(Shared:WaitForChild("NotificationQueue"))
		task.wait(5)
		while
			not NotificationQueue.Free({ ignoreTutorial = workspace:GetAttribute("Dimension") == "Corruption" })
			or LocalPlayer.PlayerGui:FindFirstChild("GiftReceivedGui") ~= nil
			or LocalPlayer.PlayerGui:FindFirstChild("CompensationGui") ~= nil
			or LocalPlayer:GetAttribute("Compensation") ~= nil
			or LocalPlayer:GetAttribute("FixedCard") ~= nil
			or RiftOpening.IsBusy()
		do
			task.wait(0.5)
		end
		task.wait(1)
		lostCard = LocalPlayer:GetAttribute("LostCard") or lostCard
		local success, result = pcall(function()
			GiftUI.Lost(game:GetService("HttpService"):JSONDecode(lostCard), function()
				debounce = false
				pcall(function() Purchase:InvokeServer("LostSeen") end)
			end)
		end)
		if not success then warn("[Lost card]", result) end
	end)
end
LocalPlayer:GetAttributeChangedSignal("LostCard"):Connect(go3)
task.defer(go3)

local function pct(value: number)
	if type(value) ~= "number" or value ~= value or value <= 0 then return "0%" end
	if value >= 100 then return "100%" end
	local clamped = if value >= 1 then 4 else math.clamp(math.ceil(-math.log10(value)) + 4, 4, 30)
	local text = string.format("%." .. clamped .. "f", value)
	text = text:gsub("0+$", ""):gsub("%.$", "")
	return text .. "%"
end

local currentPurchaseOddsGui
fn = function(parent, text: string, textSize: number, options)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Font = FredokaOne
	textLabel.Text = text
	textLabel.TextSize = textSize
	textLabel.TextColor3 = white
	textLabel.TextWrapped = true
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = math.max(1, textSize / 12)
	uiStroke.Color = color
	uiStroke.Parent = textLabel
	for k, option in pairs(options or {}) do
		textLabel[k] = option
	end
	textLabel.Parent = parent
	return textLabel
end

local connections = {}
local currentValue
local count = 0
local function closeOdds()
	currentValue = nil
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
	if currentPurchaseOddsGui then
		currentPurchaseOddsGui:Destroy()
		currentPurchaseOddsGui = nil
	end
end

local function chip(parent, text: string, flag: boolean, layoutOrder: number, onActivated)
	local chip2 = Instance.new("TextButton")
	chip2.Name = "Chip"
	chip2.AutoButtonColor = true
	chip2.Text = text
	chip2.Font = FredokaOne
	chip2.TextSize = 15
	chip2.LayoutOrder = layoutOrder
	chip2.TextColor3 = if flag then color else white
	chip2.BackgroundColor3 = if flag then Color3.fromRGB(255, 214, 90) else Color3.fromRGB(46, 50, 66)
	chip2.Size = UDim2.fromOffset(0, 32)
	chip2.AutomaticSize = Enum.AutomaticSize.X
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 10)
	uiCorner.Parent = chip2
	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingLeft = UDim.new(0, 12)
	uiPadding.PaddingRight = UDim.new(0, 12)
	uiPadding.Parent = chip2
	local uiStroke = Instance.new("UIStroke")
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Thickness = 2
	uiStroke.Color = color
	uiStroke.Parent = chip2
	chip2.Activated:Connect(onActivated)
	chip2.Parent = parent
	return chip2
end
local function row(parent, yOffset: number, yOffset2: number)
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Position = UDim2.fromOffset(20, yOffset)
	frame.Size = UDim2.new(1, -40, 0, yOffset2)
	frame.Parent = parent
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.Padding = UDim.new(0, 6)
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = frame
	return frame
end

local color2 = Color3.fromRGB(180, 190, 210)

local function callback(key: string, p)
	count += 1
	local thisCount = count
	local success, result = pcall(function() return Purchase:InvokeServer("Odds", key, p) end)
	if thisCount ~= count then return end
	if not success or type(result) ~= "table" or not result.ok then
		notice("ODDS", "Couldn't load the odds, try again")
		return
	end
	local y = 0
	if currentPurchaseOddsGui then
		local body = currentPurchaseOddsGui:FindFirstChild("Body", true)
		if body and body:IsA("ScrollingFrame") then y = body.CanvasPosition.Y end
	end
	closeOdds()
	local v = { key = key, opt = { World = result.WorldId, Dist = result.Dist } }
	currentValue = v
	local purchaseOddsGui = Instance.new("ScreenGui")
	purchaseOddsGui.Name = "PurchaseOddsGui"
	purchaseOddsGui.ResetOnSpawn = false
	purchaseOddsGui.IgnoreGuiInset = true
	purchaseOddsGui.DisplayOrder = 40
	purchaseOddsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	currentPurchaseOddsGui = purchaseOddsGui
	local textButton = Instance.new("TextButton")
	textButton.Text = ""
	textButton.AutoButtonColor = false
	textButton.Size = UDim2.fromScale(1, 1)
	textButton.BackgroundColor3 = Color3.new(0, 0, 0)
	textButton.BackgroundTransparency = 0.45
	textButton.Parent = purchaseOddsGui
	local rows = result.Rows or {}
	local isModifier = result.Kind == "Modifier"
	local mut
	if type(result.Mut) == "table" and type(result.Mut.Sizes) == "table" and type(result.Mut.Visuals) == "table" then
		mut = result.Mut
	end
	local maxLen = if mut then math.max(#mut.Sizes, #mut.Visuals) else 0
	local worlds = if isModifier and type(result.Worlds) == "table" then result.Worlds else nil

	local yOffset = (worlds and 102 or 0) + 78
	local yOffset2 = #rows * 34 + 32 + (if mut then maxLen * 26 + 60 else 0) + 84

	local currentCamera = workspace.CurrentCamera
	local v2 = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	local clamped = math.clamp(v2.Y * 0.9 / 0.7, 360, 640)
	local yOffset3 = math.min(yOffset + yOffset2 + 12, clamped)
	local window = Instance.new("Frame")
	window.Name = "Window"
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Position = UDim2.fromScale(0.5, 0.5)
	window.Size = UDim2.fromOffset(560, yOffset3)
	window.BackgroundColor3 = white
	window.Parent = purchaseOddsGui
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 16)
	uiCorner.Parent = window
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 4
	uiStroke.Color = color
	uiStroke.Parent = window
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new(UIKit.C.Panel[1], UIKit.C.Panel[2])
	uiGradient.Parent = window
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = window
	local currentCamera2 = workspace.CurrentCamera
	local vector = if currentCamera2 then currentCamera2.ViewportSize else Vector2.new(1280, 720)
	uiScale.Scale = math.clamp(math.min(vector.X * 0.94 / 560, vector.Y * 0.9 / yOffset3), 0.45, 1)
	fn(window, result.Title or "ODDS", 30, {
		Position = UDim2.fromOffset(20, 12),
		Size = UDim2.new(1, -90, 0, 36),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local text
	if isModifier then
		text = "World: " .. tostring(result.World) .. "   |   Luck now x"
			.. NumberFormat.Abbreviate(result.LuckNow or 1) .. "  ->  with it x"
			.. NumberFormat.Abbreviate(result.LuckWith or 1)
	else
		text = "Chance of each creature per egg"
	end
	fn(window, text, 16, {
		Position = UDim2.fromOffset(20, 50),
		Size = UDim2.new(1, -40, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Color3.fromRGB(210, 220, 240),
	})
	if worlds then
		local worldTabs = Instance.new("ScrollingFrame")
		worldTabs.Name = "WorldTabs"
		worldTabs.BackgroundTransparency = 1
		worldTabs.BorderSizePixel = 0
		worldTabs.Position = UDim2.fromOffset(16, 78)
		worldTabs.Size = UDim2.new(1, -32, 0, 38)
		worldTabs.ScrollingDirection = Enum.ScrollingDirection.X
		worldTabs.ScrollBarThickness = 4
		worldTabs.AutomaticCanvasSize = Enum.AutomaticSize.X
		worldTabs.CanvasSize = UDim2.new()
		worldTabs.ElasticBehavior = Enum.ElasticBehavior.Never
		worldTabs.Parent = window
		local uiListLayout = Instance.new("UIListLayout")
		uiListLayout.FillDirection = Enum.FillDirection.Horizontal
		uiListLayout.Padding = UDim.new(0, 6)
		uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		uiListLayout.Parent = worldTabs
		local uiPadding = Instance.new("UIPadding")
		uiPadding.PaddingLeft = UDim.new(0, 4)
		uiPadding.PaddingRight = UDim.new(0, 4)
		uiPadding.Parent = worldTabs
		local foundChip
		for i, world in ipairs(worlds) do
			local isWorld = world.Id == result.WorldId
			local chip2 = chip(
				worldTabs,
				tostring(world.Name),
				isWorld,
				i,
				function() callback(key, { World = world.Id, Dist = v.opt.Dist }) end
			)
			if isWorld then foundChip = chip2 end
		end
		task.defer(function()
			if foundChip and foundChip.Parent then
				local x = foundChip.AbsolutePosition.X - worldTabs.AbsolutePosition.X + worldTabs.CanvasPosition.X
				worldTabs.CanvasPosition = Vector2.new(
					math.max(0, x - worldTabs.AbsoluteSize.X / 2 + foundChip.AbsoluteSize.X / 2),
					0
				)
			end
		end)

		local frame = row(window, 118, 34)
		local distMin = tonumber(result.DistMin) or 1
		local distMax = tonumber(result.DistMax) or 1.5
		local dist = tonumber(result.Dist) or distMin
		local textLabel = fn(frame, "Landing:", 15, {
			Size = UDim2.fromOffset(70, 30),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = color2,
			LayoutOrder = 0,
		})
		textLabel.TextWrapped = false
		chip(
			frame,
			("World start x%s"):format(tostring(distMin)),
			math.abs(dist - distMin) < 1e-6,
			1,
			function() callback(key, { World = result.WorldId, Dist = distMin }) end
		)
		chip(
			frame,
			("World end x%s"):format(tostring(distMax)),
			math.abs(dist - distMax) < 1e-6,
			2,
			function() callback(key, { World = result.WorldId, Dist = distMax }) end
		)
		fn(window, tostring(result.Factors or ""), 14, {
			Position = UDim2.fromOffset(20, 154), Size = UDim2.new(1, -40, 0, 20), TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = if (tonumber(result.Event) or 1) > 1 then Color3.fromRGB(150, 255, 150) else color2,
		})
	end
	local body = Instance.new("ScrollingFrame")
	body.Name = "Body"
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.Position = UDim2.fromOffset(0, yOffset)
	body.Size = UDim2.new(1, 0, 1, -yOffset - 8)
	body.ScrollingDirection = Enum.ScrollingDirection.Y
	body.ScrollBarThickness = 6
	body.CanvasSize = UDim2.fromOffset(0, yOffset2)
	body.Parent = window
	local yOffset4 = 0
	local function cell(
		text: string,
		xOffset: number,
		xOffset2: number,
		textSize: number,
		textColor: Color3?,
		textXAlignment
	)
		fn(body, text, textSize, {
			Position = UDim2.fromOffset(xOffset, yOffset4),
			Size = UDim2.fromOffset(xOffset2, 28),
			TextXAlignment = textXAlignment or Enum.TextXAlignment.Left,
			TextColor3 = textColor or white,
			TextWrapped = false,
			TextScaled = false,
		})
	end
	cell("CREATURE", 20, 220, 14, color2)
	if isModifier then
		cell(tostring(result.ColNow or "NOW"), 240, 140, 13, color2, Enum.TextXAlignment.Right)
		cell(
			tostring(result.ColWith or "WITH IT"),
			390,
			150,
			13,
			Color3.fromRGB(150, 255, 150),
			Enum.TextXAlignment.Right
		)
	else
		cell("CHANCE", 330, 210, 14, color2, Enum.TextXAlignment.Right)
	end
	yOffset4 += 32
	for _, row2 in ipairs(rows) do
		local rarity = PetConfig.GetRarity(row2.Rarity)
		cell(tostring(row2.Name), 20, 220, 18, rarity and rarity.Color or white)
		if isModifier then
			cell(pct(row2.Now), 240, 140, 18, nil, Enum.TextXAlignment.Right)
			cell(pct(row2.With), 390, 150, 18, Color3.fromRGB(150, 255, 150), Enum.TextXAlignment.Right)
		else
			cell(pct(row2.Now), 330, 210, 18, nil, Enum.TextXAlignment.Right)
		end
		yOffset4 += 34
	end
	if mut then
		yOffset4 += 8
		fn(body, "MUTATIONS (rolled for every creature)", 16, {
			Position = UDim2.fromOffset(20, yOffset4),
			Size = UDim2.new(1, -40, 0, 22),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = color2,
		})
		yOffset4 += 26
		local function small(text: string, xOffset: number, xOffset2: number, textColor: Color3?, textXAlignment)
			fn(body, text, 14, {
				Position = UDim2.fromOffset(xOffset, yOffset4),
				Size = UDim2.fromOffset(xOffset2, 22),
				TextXAlignment = textXAlignment or Enum.TextXAlignment.Left,
				TextColor3 = textColor or white,
				TextWrapped = false,
				TextScaled = false,
			})
		end
		small("SIZE", 20, 100, color2)
		small("NOW", 110, 70, color2, Enum.TextXAlignment.Right)
		small("WITH IT", 185, 80, color2, Enum.TextXAlignment.Right)
		small("VISUAL", 290, 100, color2)
		small("NOW", 380, 70, color2, Enum.TextXAlignment.Right)
		small("WITH IT", 455, 85, color2, Enum.TextXAlignment.Right)
		yOffset4 += 26
		for i = 1, maxLen do
			local size, visual = mut.Sizes[i], mut.Visuals[i]
			if size then
				small(tostring(size.Name), 20, 100)
				small(pct(size.Now), 110, 70, nil, Enum.TextXAlignment.Right)
				small(pct(size.With), 185, 80, Color3.fromRGB(150, 255, 150), Enum.TextXAlignment.Right)
			end
			if visual then
				small(tostring(visual.Name), 290, 100)
				small(pct(visual.Now), 380, 70, nil, Enum.TextXAlignment.Right)
				small(pct(visual.With), 455, 85, Color3.fromRGB(150, 255, 150), Enum.TextXAlignment.Right)
			end
			yOffset4 += 26
		end
	end
	fn(
		body,
		tostring(result.Note or "")
			.. "  Probabilities are rounded; the total of the displayed probabilities may not equal 100%.",
		13,
		{
			Position = UDim2.fromOffset(20, yOffset4 + 6),
			Size = UDim2.new(1, -40, 0, 70),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextColor3 = Color3.fromRGB(196, 204, 224),
		}
	)
	body.CanvasSize = UDim2.fromOffset(0, yOffset4 + 84)
	body.CanvasPosition = Vector2.new(0, y)
	UIKit.Close(window, {
		px = 46,
		position = UDim2.new(1, 14, 0, -10),
		anchor = Vector2.new(1, 0),
		z = 10,
		onClick = closeOdds,
	})
	purchaseOddsGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

	local debounce = false
	local function refresh()
		if debounce or currentValue ~= v then return end
		debounce = true
		task.delay(0.4, function()
			debounce = false
			if currentValue == v then callback(v.key, v.opt) end
		end)
	end
	for _, attributeName in ipairs({ "Luck", "x2LuckPaused", "SpinPaidAllowed" }) do
		table.insert(connections, LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(refresh))
	end
	for _, attributeName in ipairs({ "LiveEventState", "LiveEventEnabled" }) do
		table.insert(connections, ReplicatedStorage:GetAttributeChangedSignal(attributeName):Connect(refresh))
	end
	task.delay(30, function()
		if currentValue == v then
			refresh()
		end
	end)
end

local purchaseApi = Instance.new("BindableFunction")
purchaseApi.Name = "PurchaseApi"
function purchaseApi.OnInvoke(kind: string, value)
	if kind == "Buy" and type(value) == "string" then return buy(value) end
	if kind == "Odds" and type(value) == "string" then
		task.spawn(callback, value)
		return true
	end
	if kind == "Catalog" then
		local success, result = pcall(function() return Purchase:InvokeServer("Catalog") end)
		return if success then result else nil
	end
	return nil
end
purchaseApi.Parent = script