local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local EconomyConfig = require(Shared:WaitForChild("EconomyConfig"))
local PowerConfig = require(Shared:WaitForChild("PowerConfig"))
local TrainingBubbleConfig = require(Shared:WaitForChild("TrainingBubbleConfig"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local PlotService = require(script.Parent:WaitForChild("PlotService"))

local TrainingService = {}
TrainingService.Bubbles = {}
TrainingService.ActiveMult = {}
TrainingService.Hits = {}
TrainingService.StopCooldown = {}
TrainingService.Seq = {}
TrainingService.OnTrainHit = {}

local function isInsideTrainZone(player, plot)
	if not plot then return false end
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local contents = plot:FindFirstChild("Contents")
	local ts = contents and contents:FindFirstChild("TrainingStation")
	local zone = ts and ts:FindFirstChild("TrainZone")
	if not hrp or not zone then return false end
	local lp = zone.CFrame:PointToObjectSpace(hrp.Position)
	local hs = zone.Size / 2
	return math.abs(lp.X) <= hs.X + 2 and math.abs(lp.Z) <= hs.Z + 2 and math.abs(lp.Y) <= hs.Y + 6
end

local function currentMult(player)
	local base = DataService.ComputeTrainMult(player)
	local entry = TrainingService.ActiveMult[player]
	if entry and os.clock() < entry.untilAt then
		return base * entry.mult
	end
	return base
end

function TrainingService.AwardHit(player, isAuto)
	local data = DataService.Get(player)
	if not data then return end
	local ml = math.max(1, data.MachineLevel)
	local perHit = if PowerConfig.DirectPower then PowerConfig.PerHitAt(ml) else EconomyConfig.MachineXP(ml)
	local mult = currentMult(player)
	local gain = math.max(1, math.floor(perHit * mult))
	DataService.AddPower(player, gain)
	DataService.AddXP(player, EconomyConfig.MachineXP(ml))
	TrainingService.Hits[player] = (TrainingService.Hits[player] or 0) + 1
	if data.TutorialStep == 5 and TrainingService.Hits[player] >= 3 then
		data.TutorialStep = 6
		player:SetAttribute("TutorialStep", 6)
	end
	for _, cb in ipairs(TrainingService.OnTrainHit) do
		task.spawn(cb, player, gain, isAuto == true)
	end
	return gain
end

function TrainingService.ApplyMachineModel(plot, level)
	if not plot then return end
	local contents = plot:FindFirstChild("Contents")
	local ts = contents and contents:FindFirstChild("TrainingStation")
	if not ts then return end
	local old = ts:FindFirstChild("MachineModel")
	if old then old:Destroy() end
	if not level or level < 1 then
		ts:SetAttribute("Tier", "None")
		return
	end
	local tierName = EconomyConfig.MachineName(level):gsub(" Trainer$", "")
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local tiersFolder = assets and assets:FindFirstChild("MachineTiers")
	local tpl = tiersFolder and tiersFolder:FindFirstChild(tierName)
	if not tpl then
		ts:SetAttribute("Tier", tierName)
		return
	end
	local root = ts:FindFirstChild("Root")
	local clone = tpl:Clone()
	clone.Name = "MachineModel"
	for _, desc in ipairs(clone:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Anchored = true
		end
	end
	if root and root:IsA("BasePart") then
		clone:PivotTo(root.CFrame)
	end
	ts:SetAttribute("Tier", tierName)
	clone.Parent = ts
end

function TrainingService.Init()
	local machineUpgrade = Remotes:FindFirstChild("MachineUpgrade")
	if machineUpgrade and machineUpgrade:IsA("RemoteFunction") then
		machineUpgrade.OnServerInvoke = function(player, action)
			if action ~= "Buy" then return { ok = false, reason = "unknown" } end
			local data = DataService.Get(player)
			if not data then return { ok = false, reason = "no_data" } end
			local nextLevel = (tonumber(data.MachineLevel) or 0) + 1
			if nextLevel > EconomyConfig.Machine.MaxLevel then
				return { ok = false, reason = "max" }
			end
			local cost = EconomyConfig.MachineCost(nextLevel)
			if not DataService.SpendMoney(player, cost) then
				return { ok = false, reason = "money" }
			end
			data.MachineLevel = nextLevel
			local plot = PlotService.GetPlot(player)
			local contents = plot and plot:FindFirstChild("Contents")
			local ts = contents and contents:FindFirstChild("TrainingStation")
			TrainingService.ApplyMachineModel(plot, nextLevel)
			local ms = contents and contents:FindFirstChild("MachineUpgradeSign")
			if ms then
				ms:SetAttribute("Level", nextLevel)
				local isMax = nextLevel >= EconomyConfig.Machine.MaxLevel
				ms:SetAttribute("Max", isMax)
				ms:SetAttribute("Cost", if isMax then 0 else EconomyConfig.MachineCost(nextLevel + 1))
			end
			if data.TutorialStep == 4 then
				data.TutorialStep = 5
				player:SetAttribute("TutorialStep", 5)
			end
			DataService.SyncAttributes(player)
			return { ok = true, level = nextLevel }
		end
	end

	local trainingStop = Remotes:FindFirstChild("TrainingStop")
	if trainingStop and trainingStop:IsA("RemoteEvent") then
		trainingStop.OnServerEvent:Connect(function(player)
			player:SetAttribute("IsTraining", false)
			TrainingService.StopCooldown[player] = os.clock() + 1.8
			local plot = PlotService.GetPlot(player)
			local char = player.Character
			local contents = plot and plot:FindFirstChild("Contents")
			local ts = contents and contents:FindFirstChild("TrainingStation")
			local root = ts and ts:FindFirstChild("Root")
			if char and root and root:IsA("BasePart") then
				char:PivotTo(root.CFrame * CFrame.new(9, 3, 4))
			end
		end)
	end

	local bubbleRemote = Remotes:FindFirstChild("TrainingBubble")
	if bubbleRemote and bubbleRemote:IsA("RemoteEvent") then
		bubbleRemote.OnServerEvent:Connect(function(player, action, bubbleId)
			local b = TrainingService.Bubbles[player]
			if not b or b.id ~= bubbleId then return end
			if action == "claim" then
				TrainingService.ActiveMult[player] = { mult = b.mult, untilAt = os.clock() + b.duration }
				TrainingService.Bubbles[player] = nil
				bubbleRemote:FireClient(player, "claimed", { id = bubbleId, mult = b.mult, duration = b.duration })
			elseif action == "buyPaid" then
				-- SECURITY: the paid (Rainbow x50) bubble must only be
				-- granted against a credit issued by ProcessReceipt after
				-- a real purchase. Firing this event alone previously
				-- granted the multiplier for free.
				local pdata = DataService.Get(player)
				if not (b.paid == true and pdata and (pdata.TrainBubbleCredit or 0) > 0) then
					return
				end
				pdata.TrainBubbleCredit -= 1
				TrainingService.ActiveMult[player] = { mult = b.mult, untilAt = os.clock() + b.duration }
				TrainingService.Bubbles[player] = nil
				bubbleRemote:FireClient(player, "claimed", { id = bubbleId, mult = b.mult, duration = b.duration })
			end
		end)
	end

	local trainingThrow = Remotes:FindFirstChild("TrainingThrow")
	local autoTrainHit = Remotes:FindFirstChild("AutoTrainHit")

	task.spawn(function()
		local interval = EconomyConfig.Machine.ThrowInterval or 0.5
		local bubbleTimer = 0
		while true do
			task.wait(interval)
			bubbleTimer += interval
			for _, player in ipairs(Players:GetPlayers()) do
				local data = DataService.Get(player)
				if data and (data.MachineLevel or 0) >= 1 then
					local plot = PlotService.GetPlot(player)
					local isThrowing = player:GetAttribute("IsThrowing") == true
					local inZone = isInsideTrainZone(player, plot)
					local cooled = os.clock() >= (TrainingService.StopCooldown[player] or 0)
					if inZone and not isThrowing and cooled then
						player:SetAttribute("IsTraining", true)
						local gain = TrainingService.AwardHit(player, false) or 1
						local seq = (TrainingService.Seq[player] or 0) + 1
						TrainingService.Seq[player] = seq
						if trainingThrow and trainingThrow:IsA("RemoteEvent") then
							trainingThrow:FireAllClients({
								UserId = player.UserId,
								Seq = seq,
								Interval = interval,
								StartAt = workspace:GetServerTimeNow(),
								XP = gain,
								PowerTotal = data.Power,
								Level = data.Level,
								MachineLevel = data.MachineLevel,
							})
						end
					else
						if player:GetAttribute("IsTraining") == true then
							player:SetAttribute("IsTraining", false)
						end
						-- AutoTrain is a paid feature: requiring the setting
						-- alone allowed anyone to enable it via SetSetting.
						if data.Settings.AutoTrainOn == true and not isThrowing
							and (DataService.IsStudio or (data.OwnedPasses and data.OwnedPasses["AutoTrain"] == true)) then
							local gain = TrainingService.AwardHit(player, true)
							if autoTrainHit and autoTrainHit:IsA("RemoteEvent") then
								autoTrainHit:FireClient(player, { gain = gain, mult = currentMult(player) })
							end
						end
					end
				end
			end
			if bubbleTimer >= 45 then
				bubbleTimer = 0
				for _, player in ipairs(Players:GetPlayers()) do
					if player:GetAttribute("IsTraining") == true and TrainingBubbleConfig.Free then
						local tierInfo = TrainingBubbleConfig.Free[math.random(1, #TrainingBubbleConfig.Free)]
						if tierInfo then
							local id = HttpService:GenerateGUID(false)
							TrainingService.Bubbles[player] = {
								id = id,
								tier = tierInfo.Id or "X2",
								mult = tierInfo.Mult or 2,
								duration = tierInfo.Duration or 15,
							}
							if bubbleRemote and bubbleRemote:IsA("RemoteEvent") then
								bubbleRemote:FireClient(player, "spawn", {
									id = id,
									tier = tierInfo.Id or "X2",
									mult = tierInfo.Mult or 2,
									duration = tierInfo.Duration or 15,
								})
							end
						end
					end
				end
			end
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		TrainingService.Bubbles[player] = nil
		TrainingService.ActiveMult[player] = nil
		TrainingService.Hits[player] = nil
		TrainingService.StopCooldown[player] = nil
		TrainingService.Seq[player] = nil
	end)
end

return TrainingService
