local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local ThrowConfig = require(Shared:WaitForChild("ThrowConfig"))
local ThrowMath = require(Shared:WaitForChild("ThrowMath"))
local ThrowTargeting = require(Shared:WaitForChild("ThrowTargeting"))
local ThrowReturnSpot = require(Shared:WaitForChild("ThrowReturnSpot"))
local MapConfig = require(Shared:WaitForChild("MapConfig"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local MutationConfig = require(Shared:WaitForChild("MutationConfig"))
local RarityRatingConfig = require(Shared:WaitForChild("RarityRatingConfig"))
local HatchConfig = require(Shared:WaitForChild("HatchConfig"))
local VoidSpearConfig = require(Shared:WaitForChild("VoidSpearConfig"))
local PlotSpot = require(Shared:WaitForChild("PlotSpot"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local PlotService = require(script.Parent:WaitForChild("PlotService"))

local ThrowService = {}
ThrowService.ThrowSeq = 0
ThrowService.MeterStartAt = {}
ThrowService.LastThrowAt = {}
ThrowService.NextThrowAt = {}
ThrowService.PendingThrows = {}
ThrowService.Slots = {}
ThrowService.VoidArmed = {}
ThrowService.OnThrowComplete = {}
ThrowService.OnHatchComplete = {}

local rng = Random.new()

-- Draw from the same world distribution shown by HuntUI3. The server
-- determines the world, luck and Void entitlement before rolling any egg.
local function rollPetForWorld(pets, chances)
	local r = rng:NextNumber()
	local last
	for _, pet in ipairs(pets) do
		local probability = chances[pet.Id] or 0
		if probability > 0 then
			last = pet
			r -= probability
			if r < 0 then break end
		end
	end
	return last, 1 / chances[last.Id]
end

local function buildOption(data, worldId, luck, pets, chances)
	local petCfg, oneIn = rollPetForWorld(pets, chances)
	local sizeId, visualId, stages = MutationConfig.Roll(rng, luck)
	local sizeInfo = MutationConfig.GetSize(sizeId)
	local incomeMult = MutationConfig.Multiplier(sizeId, visualId)
	local baseIncome = PetConfig.GetMoneyPerSecond(petCfg) or 4
	local income = MutationConfig.Apply(baseIncome, sizeId, visualId)
	local sizeChances = MutationConfig.SizeChances(luck)
	local visualChances = MutationConfig.VisualChances(luck)
	local sizeOneIn = 1 / math.max(0.0001, sizeChances[sizeId] or 1)
	local visualOneIn = 1 / math.max(0.0001, visualChances[visualId] or 1)
	local comboOneIn = sizeOneIn * visualOneIn
	local isNew = data.DiscoveredPets[petCfg.Id] ~= true
	local rating = RarityRatingConfig.RatingOf(petCfg.Id) or oneIn
	local tier = petCfg.Tier or petCfg.Rarity or "Common"
	return {
		HatchId = HttpService:GenerateGUID(false),
		PetId = petCfg.Id,
		Model = petCfg.Id,
		Name = petCfg.Name,
		WorldId = worldId,
		Rarity = petCfg.Rarity or "Common",
		Tier = tier,
		OneIn = oneIn,
		BaseOneIn = rating,
		Rating = rating,
		IsNew = isNew,
		Cinematic = HatchConfig.UsesCinematic(tier),
		Mutation = {
			Name = MutationConfig.FullName(petCfg.Name, sizeId, visualId),
			Size = sizeId,
			Visual = visualId,
			Scale = sizeInfo.Scale or 1,
			Income = income,
			IncomeMult = incomeMult,
			Luck = luck,
			SizeOneIn = sizeOneIn,
			VisualOneIn = visualOneIn,
			ComboOneIn = comboOneIn,
			Stages = stages or {},
			NewSize = sizeId ~= "Normal",
			NewVisual = visualId ~= "Normal",
		},
	}
end

local function grantPendingOption(player, pending, index)
	local data = DataService.Get(player)
	if not data or not pending or pending.claimed then return nil end
	local opt = pending.options[index] or pending.options[pending.defaultIndex] or pending.options[1]
	if not opt then return nil end
	pending.claimed = true
	local pet, isNew = DataService.AddPet(player, opt.PetId, opt.Mutation.Size, opt.Mutation.Visual, {
		Uid = opt.HatchId,
		Fresh = data.TutorialStep == 1,
	})
	if not pet then return nil end
	opt.InstanceId = pet.Uid
	data.TotalHatches = (data.TotalHatches or 0) + 1
	local oneIn = tonumber(opt.Rating) or tonumber(opt.OneIn) or 1
	if oneIn > (data.BestLuck or 1) then
		data.BestLuck = oneIn
	end
	if data.TutorialStep == 1 then
		data.TutorialStep = 2
		player:SetAttribute("TutorialStep", 2)
	end
	local catchAlert = Remotes:FindFirstChild("CatchAlert")
	if catchAlert and catchAlert:IsA("RemoteEvent") then
		if opt.Tier == "Legendary" or opt.Tier == "Mythic" or opt.Tier == "Secret" or opt.Tier == "Divine" or opt.Tier == "Cosmic" then
			catchAlert:FireAllClients({
				UserId = player.UserId,
				PlayerName = player.DisplayName or player.Name,
				PetId = opt.PetId,
				Name = opt.Mutation.Name,
				Rarity = opt.Tier,
				Visual = opt.Mutation.Visual,
				Size = opt.Mutation.Size,
				OneIn = opt.OneIn,
			})
		end
	end
	for _, cb in ipairs(ThrowService.OnHatchComplete) do
		task.spawn(cb, player, opt, isNew)
	end
	return opt, pet, isNew
end

function ThrowService.EquipSpear(player, spearId)
	local char = player.Character
	if not char then return end
	local data = DataService.Get(player)
	spearId = spearId or (data and data.EquippedSpearId) or ThrowConfig.DefaultSpearId or "Master_Spear"

	for _, name in ipairs({ "EquippedSpear", "EquippedSpearL" }) do
		local old = char:FindFirstChild(name)
		if old then old:Destroy() end
	end

	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local spearsFolder = assets and assets:FindFirstChild("Spears")
	local tpl = spearsFolder and (spearsFolder:FindFirstChild(spearId) or spearsFolder:FindFirstChild("Master_Spear"))
	if not tpl then return end

	local spear = tpl:Clone()
	spear.Name = "EquippedSpear"
	local handle = spear:FindFirstChild("SpearHandle") or spear.PrimaryPart or spear:FindFirstChildWhichIsA("BasePart")
	if not handle then
		spear:Destroy()
		return
	end
	spear.PrimaryPart = handle

	local RunService = game:GetService("RunService")
	local SpearCatalog = require(Shared:WaitForChild("SpearCatalog"))
	local spearCfg = SpearCatalog.Get(spearId)
	local rarityInfo = spearCfg and SpearCatalog.GetRarity and SpearCatalog.GetRarity(spearCfg.Rarity)
	local accent = (rarityInfo and rarityInfo.Color) or Color3.fromRGB(100, 195, 255)
	for _, part in ipairs(spear:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = false
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Massless = true
			if RunService:IsStudio() and part:IsA("MeshPart") then
				local sa = part:FindFirstChildOfClass("SurfaceAppearance")
				if sa then sa:Destroy() end
				local n = part.Name:lower()
				if n:find("shaft") then
					part.Color = Color3.fromRGB(110, 74, 46)
					part.Material = Enum.Material.Wood
				elseif n:find("head") or n:find("blade") or n:find("tip") then
					part.Color = accent
					part.Material = Enum.Material.Metal
					part.Reflectance = 0.35
				elseif n:find("wrap") or n:find("grip") or n:find("lace") then
					part.Color = Color3.fromRGB(48, 36, 32)
					part.Material = Enum.Material.Fabric
				else
					part.Color = Color3.fromRGB(224, 186, 86)
					part.Material = Enum.Material.Metal
					part.Reflectance = 0.3
				end
			end
			if part ~= handle then
				local hasJoint = false
				for _, j in ipairs(part:GetChildren()) do
					if j:IsA("JointInstance") or j:IsA("WeldConstraint") then
						hasJoint = true
						break
					end
				end
				if not hasJoint then
					local wc = Instance.new("WeldConstraint")
					wc.Part0 = handle
					wc.Part1 = part
					wc.Parent = part
				end
			end
		end
	end

	local rightHand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or char:FindFirstChild("HumanoidRootPart")
	local upperTorso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or rightHand
	if not rightHand then
		spear:Destroy()
		return
	end

	local oldGrip = rightHand:FindFirstChild("SpearGrip")
	if oldGrip then oldGrip:Destroy() end

	local drawn = player:GetAttribute("SpearHandlingState") ~= "Back"
	local grip = Instance.new("Motor6D")
	grip.Name = "SpearGrip"
	grip.Part0 = if drawn then rightHand else upperTorso
	grip.Part1 = handle
	grip.C0 = if drawn then (ThrowConfig.HandOffset or CFrame.new(0, -0.16, 0)) else ThrowConfig.BackC0(spear)
	grip.C1 = CFrame.new()
	grip.Parent = rightHand

	spear:SetAttribute("SpearId", spearId)
	char:SetAttribute("SpearId", spearId)
	char:SetAttribute("SpearDrawn", drawn)
	spear.Parent = char
end

-- Use the already rolled default, never a new roll on death or leaving.
-- Once the server accepted a throw a consumed Void charge has been spent.
function ThrowService.Settle(player)
	local pending = ThrowService.PendingThrows[player]
	if pending and not pending.claimed then grantPendingOption(player, pending, pending.defaultIndex) end
	ThrowService.PendingThrows[player] = nil
	ThrowService.Slots[player], ThrowService.MeterStartAt[player] = nil, nil
	player:SetAttribute("IsThrowing", false)
	player:SetAttribute("InThrowCinematic", false)
	player:SetAttribute("ThrowMeterActive", false)
end

function ThrowService.Init()
	DataService.SettleThrow = ThrowService.Settle
	local throwSlot = Remotes:FindFirstChild("ThrowSlot")
	if throwSlot and throwSlot:IsA("RemoteFunction") then
		throwSlot.OnServerInvoke = function(player, action, desiredX)
			if action ~= "Release" and not DataService.Allow(player, "throwSlot", 6, 16) then return nil end
			if action == "Claim" then
				local map = workspace:FindFirstChild("Map")
				local field = map and map:FindFirstChild("Field")
				local throwLine = field and field:FindFirstChild("ThrowLine")
				local zone = throwLine and throwLine:FindFirstChild("ThrowZone")
				local halfX = if zone then math.max(0, zone.Size.X / 2 - 4) else 32
				local x = tonumber(desiredX) or 0
				if x ~= x or math.abs(x) == math.huge then return nil end
				local targetX = math.clamp(x, -halfX, halfX)
				local minGap = 6
				local function isFree(x)
					for p, sx in pairs(ThrowService.Slots) do
						if p ~= player and math.abs(sx - x) < minGap then
							return false
						end
					end
					return true
				end
				local chosen = targetX
				if not isFree(chosen) then
					for step = 1, 12 do
						local right = math.clamp(targetX + step * minGap, -halfX, halfX)
						if isFree(right) then
							chosen = right
							break
						end
						local left = math.clamp(targetX - step * minGap, -halfX, halfX)
						if isFree(left) then
							chosen = left
							break
						end
					end
				end
				if not isFree(chosen) then return nil end
				ThrowService.Slots[player] = chosen
				return chosen
			elseif action == "Release" then
				ThrowService.Slots[player] = nil
				return true
			end
			return nil
		end
	end

	local spearHandling = Remotes:FindFirstChild("SpearHandling")
	if spearHandling and spearHandling:IsA("RemoteEvent") then
		spearHandling.OnServerEvent:Connect(function(player, state)
			if not DataService.Allow(player, "spearHandling", 20, 40) then return end
			local char = player.Character
			local drawn = nil
			if state == "Draw" or state == "Held" then
				PlotService.ClearCarriedPet(player)
				if char and char:FindFirstChild("Rift Pickaxe") then
					char:FindFirstChildOfClass("Humanoid"):UnequipTools()
				end
				player:SetAttribute("SpearHandlingState", "Held")
				drawn = true
			elseif state == "Holster" or state == "Back" then
				player:SetAttribute("SpearHandlingState", "Back")
				drawn = false
			end
			if drawn ~= nil and char then
				char:SetAttribute("SpearDrawn", drawn)
				if not char:FindFirstChild("EquippedSpear") then
					ThrowService.EquipSpear(player)
				end
			end
		end)
	end

	local meterStart = Remotes:FindFirstChild("MeterStart")
	if meterStart and meterStart:IsA("RemoteEvent") then
		meterStart.OnServerEvent:Connect(function(player)
			if player:GetAttribute("RealmPreview") or player:GetAttribute("InFarm") then return end
			if not DataService.Allow(player, "meterStart", 6, 16) then return end
			ThrowService.MeterStartAt[player] = os.clock()
			player:SetAttribute("ThrowMeterActive", true)
		end)
	end

	local voidSpear = Remotes:FindFirstChild("VoidSpear")
	local voidSpearFx = Remotes:FindFirstChild("VoidSpearFx")
	if voidSpear and voidSpear:IsA("RemoteFunction") then
		voidSpear.OnServerInvoke = function(player, action, arg)
			if not DataService.Allow(player, "voidSpear", 6, 16) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
			local data = DataService.Get(player)
			if not data then return { ok = false } end
			if action == "State" then
				local prod = VoidSpearConfig.ProductFor(data.VoidPaid or 0)
				return {
					ok = true,
					charges = data.LuckCharges or 0,
					armed = ThrowService.VoidArmed[player] == true,
					paid = data.VoidPaid or 0,
					product = prod,
				}
			elseif action == "Use" then
				if (data.LuckCharges or 0) <= 0 then
					return { ok = false, reason = "none" }
				end
				ThrowService.VoidArmed[player] = true
				player:SetAttribute("VoidSpearArmed", true)
				if voidSpearFx and voidSpearFx:IsA("RemoteEvent") then
					voidSpearFx:FireClient(player, "armed", { charges = data.LuckCharges })
				end
				return { ok = true, armed = true, charges = data.LuckCharges }
			elseif action == "Disarm" then
				ThrowService.VoidArmed[player] = false
				player:SetAttribute("VoidSpearArmed", false)
				return { ok = true, armed = false, charges = data.LuckCharges }
			elseif action == "Buy" then
				if DataService.IsStudio then
					data.LuckCharges = (data.LuckCharges or 0) + 1
					data.VoidPaid = (data.VoidPaid or 0) + 1
					DataService.SyncAttributes(player)
					return { ok = true, charges = data.LuckCharges }
				end
				return { ok = false, reason = "purchase_required" }
			elseif action == "BuyBundle" then
				if DataService.IsStudio then
					local bundle = VoidSpearConfig.BundleById(arg)
					local cnt = bundle and bundle.Count or 3
					data.LuckCharges = (data.LuckCharges or 0) + cnt
					DataService.SyncAttributes(player)
					return { ok = true, charges = data.LuckCharges }
				end
				return { ok = false, reason = "purchase_required" }
			end
			return { ok = false }
		end
	end

	local throwRequest = Remotes:FindFirstChild("ThrowRequest")
	local throwStarted = Remotes:FindFirstChild("ThrowStarted")
	local throwRejected = Remotes:FindFirstChild("ThrowRejected")
	if throwRequest and throwRequest:IsA("RemoteEvent") then
		throwRequest.OnServerEvent:Connect(function(player, _clientMeterValue, useVoidFlag)
			if player:GetAttribute("RealmPreview") or player:GetAttribute("InFarm") then
				if throwRejected then throwRejected:FireClient(player,"busy") end
				return
			end
			if not DataService.Allow(player, "throwRequest", 6, 16) then return end
			local data = DataService.Get(player)
			if not data then return end
			local now = os.clock()
			if now - (ThrowService.LastThrowAt[player] or 0) < (ThrowConfig.Cooldown or 0.25) then
				if throwRejected and throwRejected:IsA("RemoteEvent") then
					throwRejected:FireClient(player, "cooldown")
				end
				return
			end
			if player:GetAttribute("IsThrowing") == true then
				if throwRejected and throwRejected:IsA("RemoteEvent") then
					throwRejected:FireClient(player, "busy")
				end
				return
			end
			if now < (ThrowService.NextThrowAt[player] or 0) then
				-- A new throw cannot start until the previous spear has
				-- landed; this closes the skip/return throw-spam loop
				-- without affecting legit play (the client only re-throws
				-- after the full flight + cinematic sequence anyway).
				if throwRejected and throwRejected:IsA("RemoteEvent") then
					throwRejected:FireClient(player, "busy")
				end
				return
			end
			ThrowService.LastThrowAt[player] = now
			player:SetAttribute("ThrowMeterActive", false)
			player:SetAttribute("IsThrowing", true)
			player:SetAttribute("IsTraining", false)

			-- SECURITY: never trust the client-supplied meter value — a
			-- modified client could claim a perfect meter on every throw.
			-- Recompute from the server timestamp recorded by MeterStart
			-- using the same ThrowMath curve the client renders, with a
			-- small jitter window for network latency.
			local meterValue = 0
			local meterStartAt = ThrowService.MeterStartAt[player]
			if meterStartAt then
				local elapsed = math.max(0, now - meterStartAt)
				local jitter = 0.2
				meterValue = math.max(
					ThrowMath.MeterValue(math.max(0, elapsed - jitter)),
					ThrowMath.MeterValue(elapsed),
					ThrowMath.MeterValue(elapsed + jitter)
				)
				ThrowService.MeterStartAt[player] = nil
			else
				-- SECURITY: an untimed throw gets base distance only.
				meterValue = 0
			end
			local isPerfect = meterValue >= ThrowConfig.MeterMax
			local targetOrder = tonumber(player:GetAttribute("ThrowTarget")) or 0
			local resolved = ThrowTargeting.Resolve(data.Power, meterValue, targetOrder)
			local distance = resolved.distance
			local zone = ZoneConfig.GetZoneAtDistance(distance) or ZoneConfig.Zones[1]
			local worldId = zone.Id
			local duration = ThrowMath.FlightTime(distance)
			ThrowService.NextThrowAt[player] = now + duration
			local apex = ThrowMath.ApexHeight(distance)
			local baseLuck = DataService.ComputeLuck(player)
			local spearId = data.EquippedSpearId
			local usedVoid = false
			if (ThrowService.VoidArmed[player] == true or useVoidFlag == true) and (data.LuckCharges or 0) > 0 then
				usedVoid = true
				data.LuckCharges -= 1
				ThrowService.VoidArmed[player] = false
				player:SetAttribute("VoidSpearArmed", false)
				player:SetAttribute("LuckCharges", data.LuckCharges)
				baseLuck *= (VoidSpearConfig.Multiplier or 100)
				spearId = VoidSpearConfig.SpearId
			end
			local rollLuck = baseLuck * (1 + (resolved.bonus or 0) * 0.5)

			local rollWorld = if usedVoid then RarityRatingConfig.VoidWorld(worldId) else worldId
			local pets = PetConfig.GetWorldPets(rollWorld)
			local chances = if usedVoid then RarityRatingConfig.VoidChances(rollWorld, rollLuck)
				else RarityRatingConfig.Chances(rollWorld, rollLuck)
			local options = {}
			local eggs = {}
			local bestIndex = 1
			local bestScore = -1
			for i = 1, 7 do
				local opt = buildOption(data, rollWorld, rollLuck, pets, chances)
				options[i] = opt
				eggs[i] = {
					look = opt.Mutation.Visual,
					rarity = opt.Rarity,
					size = opt.Mutation.Size,
					tier = opt.Tier,
				}
				local score = opt.Rating or opt.OneIn or 1
				if score > bestScore then
					bestScore = score
					bestIndex = i
				end
			end

			ThrowService.ThrowSeq += 1
			local throwId = ThrowService.ThrowSeq
			local token = HttpService:GenerateGUID(false)
			local isTutorial = data.TutorialStep == 1
			ThrowService.PendingThrows[player] = {
				throwId = throwId,
				token = token,
				options = options,
				defaultIndex = bestIndex,
				claimed = false,
				isTutorial = isTutorial,
				landAt = now + duration + (ThrowConfig.ReleaseTime or 0.5),
			}

			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local startPos = if hrp then hrp.Position + Vector3.new(0, 2, -2) else Vector3.new(0, 22, -3)
			local groundZ = MapConfig.DistanceToZ(distance)
			local groundY = MapConfig.GroundHeight(distance)
			local groundPos = Vector3.new(startPos.X * 0.3, groundY, groundZ)
			local bestOpt = options[bestIndex]
			local holdTime = HatchConfig.HoldTime(bestOpt.Tier, bestOpt.Cinematic, false)

			data.TotalThrows = (data.TotalThrows or 0) + 1
			if isPerfect and not usedVoid then
				data.TotalPerfectThrows = (data.TotalPerfectThrows or 0) + 1
			end
			local payload = {
				ThrowId = throwId,
				UserId = player.UserId,
				SpearId = spearId,
				Distance = distance,
				Duration = duration,
				Apex = apex,
				EffectivePower = resolved.effectivePower,
				Strength = 1 + (resolved.bonus or 0),
				PowerBonus = resolved.bonus or 0,
				MeterValue = meterValue,
				Perfect = isPerfect,
				Luck = baseLuck,
				RollLuck = rollLuck,
				WorldLuck = RarityRatingConfig.WorldLuckOf(rollWorld),
				Void = usedVoid,
				ZoneId = worldId,
				TargetMode = resolved.mode,
				Start = startPos,
				Ground = groundPos,
				Facing = MapConfig.FieldDirection,
				HoldTime = holdTime,
				ReturnTime = ThrowMath.ReturnTime(distance),
				ClaimTimeout = ThrowConfig.ClaimTimeout or 60,
				ReleaseAt = workspace:GetServerTimeNow() + (ThrowConfig.ReleaseTime or 0.5),
				Hatch = bestOpt,
				EggEncounter = {
					Token = token,
					Remote = if isTutorial then "TutorialEggPick" else "EggEncounterPick",
					Eggs = eggs,
					Options = options,
					Best = bestIndex,
					Default = bestIndex,
					Fallback = bestIndex,
					Hunt7 = { Kind = if isTutorial then "Tutorial" else "Mutated", Window = if isTutorial then 12 else 4.2 },
				},
			}

			for _, cb in ipairs(ThrowService.OnThrowComplete) do
				task.spawn(cb, player, payload)
			end
			if throwStarted and throwStarted:IsA("RemoteEvent") then
				-- The thrower needs the full payload (all rolled options +
				-- pick token). Everyone else only needs public animation
				-- data: broadcasting Options/Token leaked every roll.
				throwStarted:FireClient(player, payload)
				local publicPayload = table.clone(payload)
				local publicEncounter = table.clone(payload.EggEncounter)
				publicEncounter.Options = nil
				publicEncounter.Token = nil
				publicPayload.EggEncounter = publicEncounter
				for _, other in ipairs(Players:GetPlayers()) do
					if other ~= player then
						throwStarted:FireClient(other, publicPayload)
					end
				end
			end

			-- Release the session even if the cinematic client disconnects mid-return.
			task.delay(duration + 60, function()
				local p = ThrowService.PendingThrows[player]
				if p and p.token == token then ThrowService.Settle(player) end
			end)
			task.delay(duration + 12, function()
				local p = ThrowService.PendingThrows[player]
				if p and p.token == token and not p.claimed then
					grantPendingOption(player, p, p.defaultIndex)
				end
			end)
		end)
	end

	local function handlePick(player, token, index)
		if not DataService.Allow(player, "eggChoice", 4, 10) then return { ok = false, reason = "busy" } end
		local p = ThrowService.PendingThrows[player]
		if not p or p.claimed then
			return { ok = false, reason = "stale" }
		end
		-- The pick token is mandatory: omitting it previously bypassed
		-- the check entirely.
		if p.token ~= token then
			return { ok = false, reason = "token" }
		end
		local idx = tonumber(index)
		if not idx or idx % 1 ~= 0 or idx < 1 or idx > #p.options then
			return { ok = false, reason = "index" }
		end
		local opt = grantPendingOption(player, p, idx)
		if not opt then return { ok = false, reason = "fail" } end
		return { ok = true, index = idx, hatch = opt, Mutation = opt.Mutation, InstanceId = opt.InstanceId, IsNew = opt.IsNew }
	end

	local eggPick = Remotes:FindFirstChild("EggEncounterPick")
	if eggPick and eggPick:IsA("RemoteFunction") then
		eggPick.OnServerInvoke = handlePick
	end
	local tutPick = Remotes:FindFirstChild("TutorialEggPick")
	if tutPick and tutPick:IsA("RemoteFunction") then
		tutPick.OnServerInvoke = handlePick
	end

	local hatchSkip = Remotes:FindFirstChild("HatchSkip")
	if hatchSkip and hatchSkip:IsA("RemoteEvent") then
		hatchSkip.OnServerEvent:Connect(function(player)
			local p = ThrowService.PendingThrows[player]
			-- Skipping is only honoured once the spear has landed (the
			-- hatch cinematic starts then); earlier fires are ignored so
			-- the throw cycle cannot be macro-spammed.
			if p and not p.claimed and os.clock() >= (p.landAt or 0) - 0.75 then
				grantPendingOption(player, p, p.defaultIndex)
			end
			player:SetAttribute("InThrowCinematic", false)
		end)
	end

	local throwReturn = Remotes:FindFirstChild("ThrowReturn")
	if throwReturn and throwReturn:IsA("RemoteEvent") then
		throwReturn.OnServerEvent:Connect(function(player, where)
			if not DataService.Allow(player, "throwReturn", 3, 6) then return end
			local p = ThrowService.PendingThrows[player]
			if not p then return end
			if not p.claimed and os.clock() < (p.landAt or 0) - 0.75 then
				-- Keep the server landing time authoritative even when the
				-- client returns before the animation finishes.
				if not p.returnQueued then
					p.returnQueued = true
					task.delay(p.landAt - os.clock(), function()
						if ThrowService.PendingThrows[player] == p then ThrowService.Settle(player) end
					end)
				end
				return
			end
			if not p.claimed then
				grantPendingOption(player, p, p.defaultIndex)
			end
			ThrowService.PendingThrows[player] = nil
			player:SetAttribute("IsThrowing", false)
			player:SetAttribute("InThrowCinematic", false)
			player:SetAttribute("ThrowMeterActive", false)
			local data = DataService.Get(player)
			if data and data.TutorialStep == 7 then
				data.TutorialStep = 0
				player:SetAttribute("TutorialStep", 0)
				local td = Remotes:FindFirstChild("TutorialDone")
				if td and td:IsA("RemoteEvent") then
					td:FireClient(player)
				end
			end
			local char = player.Character
			if char then
				local cf = nil
				if where == "plot" then
					local plot = PlotService.GetPlot(player)
					if plot then cf = PlotSpot.Spawn(plot) end
				else
					cf = ThrowReturnSpot.Compute(char)
				end
				if cf then char:PivotTo(cf) end
			end
		end)
	end

	Players.PlayerRemoving:Connect(function(player)
		ThrowService.MeterStartAt[player] = nil
		ThrowService.LastThrowAt[player] = nil
		ThrowService.NextThrowAt[player] = nil
		ThrowService.PendingThrows[player] = nil
		ThrowService.Slots[player] = nil
		ThrowService.VoidArmed[player] = nil
	end)
end

return ThrowService
