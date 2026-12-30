-- The original forest supplies the crystals, pages and landing pad. One
-- encounter per server. No combat state or charge is shared across servers.
local Players = game:GetService("Players")
local Storage = game:GetService("ReplicatedStorage")
local Data = require(script.Parent:WaitForChild("DataService"))
local Pets = require(Storage.Shared:WaitForChild("PetConfig"))
local Mutations = require(Storage.Shared:WaitForChild("MutationConfig"))
local Realm = {}
local rng = Random.new()
local crystalCost = 20
local blastRadius = 11
local anchors = {
	Vector3.new(32, 2, 24),
	Vector3.new(-5, 6, -46),
	Vector3.new(-41, 3, 157),
	Vector3.new(-126, 4, 129),
	Vector3.new(-187, 4, 83),
	Vector3.new(-168, 3, 186),
	Vector3.new(-59, 5, 245),
	Vector3.new(-149, 1, 267),
	Vector3.new(-166, 6, 313),
	Vector3.new(-204, 2, 218),
	Vector3.new(122, 15, 121),
	Vector3.new(49, 21, 328),
}
local days = { "1", "28", "35", "49", "50", "???" }
local function count(set)
	local n = 0
	for _, value in pairs(set) do
		if value == true then
			n += 1
		end
	end
	return n
end

-- Map each marker to a real mesh near the authored coordinates, independent
-- of model ordering. The six manuscript headings give stable profile keys.
function Realm.Landmarks(forest, origin)
	local crystals, notes, distances = {}, {}, {}
	for _, part in forest:GetDescendants() do
		if part:IsA("BasePart") and part.Parent.Name == "VoidCrystal" then
			for i, anchor in anchors do
				local distance = (part.CFrame.Position - origin - anchor).Magnitude
				if distance < (distances[i] or 8) then
					distances[i], crystals[i] = distance, part
				end
			end
		elseif part:IsA("TextLabel") and part.Parent.Parent.Name == "LoreNote" then
			local day = part.Text:match("^Day ([%d?]+):")
			local i = table.find(days, day)
			if i then
				notes[i] = { part = part.Parent.Parent, text = part.Text }
			end
		end
	end
	return crystals, notes
end

-- Pure transitions are also exercised by the offline multiplayer tests.
-- Keep TEST 16's string-keyed set. Its old entries still count, but a key
-- now represents one slot in the pouch, not a forever-depleted location.
function Realm.Collect(research, kind, i)
	if type(i) ~= "number" or i % 1 ~= 0 or i < 1 then
		return false
	end
	if kind == "Crystal" and i <= #anchors then
		if not research.Pickaxe or count(research.Crystals) >= crystalCost then
			return false
		end
		for slot = 1, crystalCost do
			local key = tostring(slot)
			if not research.Crystals[key] then
				research.Crystals[key] = true
				return true
			end
		end
	elseif kind == "Note" and i <= #days then
		local key = days[i]
		if research.Notes[key] then
			return false
		end
		research.Notes[key] = true
		if count(research.Notes) == #days and not research.Rewarded then
			research.Rewarded = true
			research.Eggs += 3
		end
		return true
	end
	return false
end

-- Time is synchronized to the actual half hour, never server uptime.
function Realm.Window(now)
	local start = math.floor(now / 1800) * 1800
	return start, start + 600, start + 1800
end
function Realm.NewFight(now, participants)
	local start, ends = Realm.Window(now)
	if now >= ends then
		return nil
	end
	local hp = 13000 + math.clamp(participants - 1, 0, 9) * 6500
	return {
		hp = hp,
		max = hp,
		hits = {},
		damage = {},
		crits = {},
		nextHit = {},
		pulse = now + 7,
		attack = "Pulse",
		ends = ends,
		start = start,
	}
end

function Realm.Pay(research, round, hits)
	if not hits or hits < 1 or research.LastDragon >= round.start then
		return false
	end
	research.LastDragon = round.start
	research.Wins += 1
	local reward = rng:NextInteger(1, 10)
	research.Pearls += reward
	return reward
end

function Realm.Strike(fight, player, now)
	if fight.hp <= 0 or now >= fight.ends or now < (fight.nextHit[player] or 0) then
		return
	end
	local critical = now >= fight.pulse - 1.6 and now < fight.pulse - 0.4
	local damage = if critical then 400 else 200
	fight.nextHit[player] = now + 0.85
	fight.hits[player] = (fight.hits[player] or 0) + 1
	local applied = math.min(damage, fight.hp)
	fight.damage[player] = (fight.damage[player] or 0) + applied
	if critical then
		fight.crits[player] = (fight.crits[player] or 0) + 1
	end
	fight.hp -= applied
	return applied, critical
end

function Realm.Pulse(fight, player, now, height)
	if height < 4.7 then
		fight.nextHit[player] = math.max(fight.nextHit[player] or 0, now + 2)
		return true
	end
	return false
end

-- Ornament the cloned templates only. Keep the original mesh names for
-- the shared mutation renderer, and base dimensions on the actual source rig.
function Realm.Adorn(pet, spec)
	local eyes = nil
	for _, part in pet:GetDescendants() do
		if part:IsA("BasePart") and part.Name:match("_Eyes$") then
			eyes = part
			part.Material = Enum.Material.Neon
			part.Color = spec.Tint:Lerp(Color3.new(1, 1, 1), 0.56)
		end
	end
	if not eyes then
		return
	end
	local colors = {
		Duskmaw = Color3.fromRGB(228, 105, 255),
		PrismNautilus = Color3.fromRGB(124, 126, 255),
		CrownedRift = Color3.fromRGB(255, 235, 118),
	}
	local hot = colors[spec.Id]
	local root = pet.PrimaryPart
	local scale = eyes.Size.X
	local face = root.CFrame.Rotation + eyes.CFrame.Position
	local function gem(x, y, z, w, h, angle, tint)
		local shard = Instance.new("Part")
		shard.Name = "RiftGem"
		shard.Anchored, shard.CanCollide, shard.CanTouch, shard.CanQuery, shard.CastShadow, shard.Massless =
			true, false, false, false, false, true
		shard.Size = Vector3.new(w, h, w) * scale
		shard.CFrame = face
			* CFrame.new(x * scale, y * scale, z * scale)
			* CFrame.Angles(0, 0, angle)
			* CFrame.Angles(0, 0.72, 0)
		shard.Material = Enum.Material.Neon
		shard.Color = tint
		shard.Parent = pet
	end
	if spec.Id == "Duskmaw" then
		-- Paired swept blades over the brow.
		for _, side in { -1, 1 } do
			for i = 0, 2 do
				gem(
					side * (0.62 + i * 0.23),
					0.6 + i * 0.12,
					0.12 + i * 0.18,
					0.105,
					0.49 + i * 0.12,
					-side * 0.48,
					if i == 1 then hot else spec.Tint
				)
			end
		end
	elseif spec.Id == "PrismNautilus" then
		-- An open constellation around the shell.
		for i = -4, 4 do
			local a = i * 0.48
			gem(
				math.sin(a) * 1.48,
				0.24 + math.cos(a) * 1.49,
				0.22,
				0.15,
				0.15,
				0.785 - a,
				if i % 2 == 0 then hot else spec.Tint
			)
		end
	else
		-- Five floating crown points, with the largest gem in the middle.
		for i = -2, 2 do
			local height = if i == 0 then 1.18 else 0.81
			gem(i * 0.66, 3.54, 0.89, 0.33, height, -i * 0.22, spec.Tint)
			gem(i * 0.77, 3.78 + height * 0.5, 0.89, 0.27, 0.27, 0.785, hot)
		end
	end
end
function Realm.DragonReward(player, research)
	if research.Wins < Pets.DragonGoal or research.DragonAwarded then
		return false
	end
	local data = Data.Get(player)
	local id = Pets.VoidDragon.Id
	if data.DiscoveredPets and data.DiscoveredPets[id] then
		research.DragonAwarded = true
		return false
	end
	local pet = Data.AddPet(player, id, "Normal", "Normal", { Locked = true, Fresh = true })
	if not pet then
		return false
	end
	research.DragonAwarded = true
	return true
end
local function setupPets()
	local folder = Storage:WaitForChild("Assets"):WaitForChild("Pets")
	local kit = game:GetService("ServerStorage"):FindFirstChild("VoidRelics")
	if kit and not folder:FindFirstChild(Pets.VoidDragon.Id) then
		-- Bake the companion size into a fresh model so a later ScaleTo(1)
		-- in the inventory doesn't restore a full-size boss.
		local copy = kit.Void_Dragon:Clone()
		copy:ScaleTo(0.31)
		copy:PivotTo(CFrame.identity)
		local companion = Instance.new("Model")
		companion.Name = Pets.VoidDragon.Id
		local root = copy.PrimaryPart
		for _, o in copy:GetChildren() do
			o.Parent = companion
		end
		companion.PrimaryPart = root
		companion.Parent = folder
		copy:Destroy()
	end
	for _, spec in Pets.ForestPets do
		local base = folder:FindFirstChild(spec.SourceId)
		if base and not folder:FindFirstChild(spec.Id) then
			local pet = base:Clone()
			pet.Name = spec.Id
			for _, part in pet:GetDescendants() do
				if part:IsA("BasePart") and part.Transparency < 1 then
					part.Color = part.Color:Lerp(spec.Tint, 0.42)
				end
			end
			Realm.Adorn(pet, spec)
			local glow = Instance.new("Highlight")
			glow.Name = "ForestGlow"
			glow.DepthMode = Enum.HighlightDepthMode.Occluded
			glow.FillColor, glow.OutlineColor = spec.Tint, spec.Tint
			glow.FillTransparency, glow.OutlineTransparency = 0.86, 0.35
			glow.Parent = pet
			pet.Parent = folder
		end
	end
end

-- SECURITY: an inventory egg or a full pouch, plus a server-priced
-- optional infusion. No remote accepts a price, pet ID or mutation odds.
local cost = { Hatch = 0, Golden = 5, Void = 10, Astral = 25 }
function Realm.Hatch(player, research, random, choice)
	local price = cost[choice]
	if not price or research.Pearls < price then
		return
	end
	local stored = research.Eggs > 0
	if not stored and count(research.Crystals) < crystalCost then
		return
	end
	local n = random:NextInteger(1, 100)
	local odds = Pets.VoidOdds
	local spec = Pets.ForestPets[if n <= odds[1] then 1 elseif n <= odds[1] + odds[2] then 2 else 3]
	local size, visual = Mutations.Roll(random, 1)
	if choice ~= "Hatch" then
		visual = choice
	end
	local prior = research.Crystals
	if stored then
		research.Eggs -= 1
	else
		research.Crystals = {}
		research.Hunts += 1
	end
	research.Pearls -= price
	local pet = Data.AddPet(player, spec.Id, size, visual, { Locked = true, Fresh = true })
	if not pet then
		if stored then
			research.Eggs += 1
		else
			research.Crystals = prior
			research.Hunts -= 1
		end
		research.Pearls += price
		return
	end
	return Mutations.FullName(spec.Name, size, visual),
		spec.Id,
		visual,
		{ size = size, income = pet.Income, price = price, stored = stored }
end
-- Only a normal, unplaced Forest pet in this player's own bag can be
-- infused. An existing mutation can never be overwritten by this action.
function Realm.Mutate(player, research, choice, uid)
	local data = Data.Get(player)
	local price = cost[choice]
	if type(uid) ~= "string" or #uid > 80 or not price or price <= 0 or research.Pearls < price then
		return
	end
	local pet = data.Pets[uid]
	if
		not pet
		or data.PlacedPets[uid]
		or player:GetAttribute("CarriedPetUid") == uid
		or (pet.Visual or "Normal") ~= "Normal"
	then
		return
	end
	for _, spec in Pets.ForestPets do
		if spec.Id == pet.PetId then
			local income = Mutations.Apply(Pets.GetMoneyPerSecond(spec), pet.Size, choice)
			research.Pearls -= price
			pet.Visual, pet.Income, pet.Locked = choice, income, true
			Data.CreatePetInstance(player, uid, pet)
			Data.RecordMutation(player, pet)
			return Mutations.FullName(spec.Name, pet.Size, choice),
				spec.Id,
				choice,
				{ price = price, income = income, size = pet.Size, existing = true }
		end
	end
end
function Realm.MerchantPose(origin)
	local point = origin + Vector3.new(20, 0.18, -12)
	return CFrame.lookAt(point, origin + Vector3.new(15, 0.18, 0))
end
function Realm.PlaceMerchant(origin)
	local kit = game:GetService("ServerStorage"):WaitForChild("VoidRelics")
	local npc = kit.Mira
	-- The base cylinder has a 90 degree rotation. Use the upright tunic
	-- as the pivot or the entire merchant lies sideways in the ground.
	npc.PrimaryPart = npc.Tunic
	npc:PivotTo(Realm.MerchantPose(origin) * CFrame.new(0, 2.6, 0))
	npc.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local lamp = Instance.new("PointLight")
	lamp.Color = Color3.fromRGB(144, 178, 255)
	lamp.Brightness, lamp.Range, lamp.Shadows = 1.65, 11, false
	lamp.Parent = npc.Face
	local face = npc.Face
	local sign = Instance.new("BillboardGui")
	sign.Name = "VoidShop"
	sign.Size = UDim2.fromOffset(192, 56)
	sign.StudsOffsetWorldSpace = Vector3.new(0, 3.8, 0)
	sign.MaxDistance = 85
	sign.AlwaysOnTop = true
	sign.Parent = face
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.fromScale(1, 1)
	title.Text = "VOID SHOP\nMira • Riftkeeper"
	title.Font = Enum.Font.FredokaOne
	title.TextSize = 20
	title.TextColor3 = Color3.fromRGB(180, 234, 255)
	title.TextStrokeTransparency = 0
	title.Parent = sign
	npc.Parent = workspace
	kit.Parent = Storage
	return npc.Tunic
end

function Realm.Init(crossing)
	setupPets()
	local remote = Instance.new("RemoteEvent")
	remote.Name = "VoidRealm"
	remote.Parent = Storage:WaitForChild("Remotes")
	local fight, center
	local shopPart, lastSlot
	local shopping = {}
	local veinTimers = {}
	local session = 0
	local journal = {}
	local function archive(research)
		local pages = {}
		for i, day in days do
			if research.Notes[day] and journal[i] then
				table.insert(pages, { day = day, text = journal[i] })
			end
		end
		return pages
	end

	local function eligible(player)
		if
			not center
			or not crossing.IsVisiting(player)
			or player:GetAttribute("IsThrowing")
			or player:GetAttribute("IsTraining")
			or player:GetAttribute("InEncounter")
		then
			return
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		local data, meta = Data.Get(player), Data.Meta[player]
		if
			data
			and meta
			and meta.loadedOK
			and not meta.poisoned
			and not meta.closing
			and hum
			and hum.Health > 0
			and root
			and (root.Position - center).Magnitude < 950
		then
			return data.VoidResearch, root
		end
	end
	local function visitors(action, ...)
		for _, player in Players:GetPlayers() do
			if crossing.IsVisiting(player) then
				remote:FireClient(player, action, ...)
			end
		end
	end
	local function send(player, research)
		local unlocked = Realm.DragonReward(player, research)
		player:SetAttribute("VoidDragonWins", research.Wins)
		remote:FireClient(player, "Progress", {
			readyAt = table.clone(veinTimers[player] or {}),
			crystals = count(research.Crystals),
			notes = count(research.Notes),
			eggs = research.Eggs,
			pickaxe = research.Pickaxe,
			pearls = research.Pearls,
			wins = research.Wins,
			dragon = research.DragonAwarded == true,
		})
		if unlocked then
			remote:FireClient(player, "DragonPet")
		end
	end
	local function prompt(part, kind, i, body)
		local object = Instance.new("ProximityPrompt")
		object.Name = "Void" .. kind .. i
		object.ActionText = if body then "Read journal" else "Mine crystal"
		object.ObjectText = if body then "Day " .. days[i] else "Void Crystal"
		object.RequiresLineOfSight = false
		object.MaxActivationDistance = if body then 7 else 10
		object.HoldDuration = if body then 0.25 else 1.15
		object.Parent = part
		object.Triggered:Connect(function(player)
			if not Data.Allow(player, "voidInteract", 3, 4) then
				return
			end
			local research, root = eligible(player)
			-- SECURITY: never accept a client-supplied shard, target or proximity.
			if not research or (root.Position - part.Position).Magnitude > object.MaxActivationDistance + 2 then
				return
			end
			if kind == "Crystal" then
				if not research.Pickaxe then
					remote:FireClient(player, "Notice", "Meet Mira by the portal for a free pickaxe.")
					return
				end
				if count(research.Crystals) >= crystalCost then
					remote:FireClient(player, "Notice", "20 crystals ready! Trade them at Mira’s shop.")
					return
				end
				local now = workspace:GetServerTimeNow()
				local timers = veinTimers[player] or {}
				if now < (timers[i] or 0) then
					return
				end
				veinTimers[player] = timers
				timers[i] = now + rng:NextInteger(6, 10)
			end
			local changed = Realm.Collect(research, kind, i)
			send(player, research)
			if body then
				remote:FireClient(player, "Note", body, changed and research.Rewarded)
			elseif changed then
				local n = count(research.Crystals)
				remote:FireClient(player, "Mined", part.Position, n)
			else
				remote:FireClient(player, "Notice", "Already mined. Search another vein.")
			end
		end)
	end
	local function syncBoss()
		remote:SetAttribute("MaxHP", if fight then fight.max else 0)
		remote:SetAttribute("Attack", if fight then fight.attack else "")
		remote:SetAttribute("Pulse", if fight then fight.pulse else 0)
		remote:SetAttribute("Ends", if fight then fight.ends else 0)
		remote:SetAttribute("HP", if fight then fight.hp else 0)
	end
	local function finish(victory)
		local old = fight
		fight = nil
		syncBoss()
		for player, hits in old.hits do
			local research, root = eligible(player)
			if research then
				local inRange = (root.Position - center).Magnitude <= 120
				local earned = victory and inRange and Realm.Pay(research, old, hits)
				if earned then
					send(player, research)
				end
				remote:FireClient(player, "Result", {
					won = victory,
					earned = earned or false,
					inRange = inRange,
					hits = hits,
					crits = old.crits[player] or 0,
					damage = old.damage[player],
					total = old.max,
					pearls = research.Pearls,
				})
			end
		end
	end
	local function tickBattle()
		local now = workspace:GetServerTimeNow()
		local slot, ends, nextStart = Realm.Window(now)
		if fight and now >= fight.ends then
			finish(false)
		end
		if lastSlot ~= slot then
			lastSlot = slot
			remote:SetAttribute("NextSpawn", nextStart)
			if now < ends then
				local nearby = 0
				for _, p in Players:GetPlayers() do
					local _, root = eligible(p)
					if root and (root.Position - center).Magnitude <= 115 then
						nearby += 1
					end
				end
				fight = Realm.NewFight(now, nearby)
				syncBoss()
				visitors("Notice", "The Void Dragon has risen above the shattered star!")
			end
		end
		if not fight then
			return
		end
		local slam = fight.attack == "Meteor"
		-- Snapshot before impact. Stepping out of the marked circle is enough
		-- to evade, and late arrivals cannot be hit by an unannounced meteor.
		if slam and not fight.marks and now >= fight.pulse - 2 then
			fight.marks = {}
			if now < fight.pulse - 1 then
				for _, p in Players:GetPlayers() do
					local _, root = eligible(p)
					if root and (root.Position - center).Magnitude <= 95 then
						fight.marks[p] = root.Position
						remote:FireClient(p, "Mark", root.Position, fight.pulse, blastRadius)
					end
				end
			end
		end
		if now < fight.pulse then
			return
		end
		local enraged = fight.hp <= fight.max / 2
		for _, p in Players:GetPlayers() do
			local _, root = eligible(p)
			if not root then
				continue
			end
			local mark = fight.marks and fight.marks[p]
			local hit = false
			if slam and mark then
				local delta = root.Position - mark
				hit = delta.X ^ 2 + delta.Z ^ 2 <= blastRadius ^ 2 and math.abs(delta.Y) < 14
			elseif not slam and (root.Position - center).Magnitude <= 46 then
				hit = Realm.Pulse(fight, p, now, root.Position.Y - center.Y)
			end
			if hit then
				local hum = p.Character:FindFirstChildOfClass("Humanoid")
				local before = hum.Health
				local power = (if slam then 31 else 24) + (if enraged then 6 else 0)
				hum:TakeDamage(power)
				remote:FireClient(p, "Stun", if slam then 0 else now + 2, math.max(0, math.round(before - hum.Health)))
			end
		end
		fight.marks = nil
		fight.attack = if slam then "Pulse" else "Meteor"
		fight.pulse = now + (if enraged then 4.5 else 6)
		syncBoss()
	end
	local function byShop(root)
		return shopPart and (root.Position - shopPart.Position).Magnitude <= 14
	end
	crossing.OnForestReady = function(forest, entry)
		local crystals, pages = Realm.Landmarks(forest, entry.Position)
		for i, part in crystals do
			prompt(part, "Crystal", i)
		end
		for i, page in pages do
			journal[i] = page.text
			prompt(page.part, "Note", i, page.text)
		end
		-- The star-shaped crack under the center rock is part of the original map.
		local crack = assert(forest:FindFirstChild("Crack", true))
		center = crack.Position
		remote:SetAttribute("Arena", center)
		shopPart = Realm.PlaceMerchant(entry.Position)
		remote:SetAttribute("Merchant", shopPart.Position)
		local interact = Instance.new("ProximityPrompt")
		interact.Name = "MiraShop"
		interact.UIOffset = Vector2.new(0, 68)
		interact.ActionText = "Void Shop"
		interact.ObjectText = "Mira • Riftkeeper"
		interact.RequiresLineOfSight = false
		interact.MaxActivationDistance = 11
		interact.Parent = shopPart
		interact.Triggered:Connect(function(player)
			local record, root = eligible(player)
			if not record or not byShop(root) or not Data.Allow(player, "voidShop", 2, 3) then
				return
			end
			session += 1
			shopping[player] =
				{ id = session, expires = workspace:GetServerTimeNow() + 90, character = player.Character }
			send(player, record)
			remote:FireClient(player, "Shop", session, archive(record))
		end)
		tickBattle()
		task.spawn(function()
			while forest.Parent do
				task.wait(if fight then 0.1 else 1)
				tickBattle()
			end
		end)
	end
	remote.OnServerEvent:Connect(function(player, action, ticket, uid)
		if not Data.Allow(player, "voidAction", 5, 7) or type(action) ~= "string" then
			return
		end
		local record, root = eligible(player)
		if not record then
			return
		end
		local now = workspace:GetServerTimeNow()
		if action == "Sync" then
			send(player, record)
		elseif action == "Close" and shopping[player] and shopping[player].id == ticket then
			shopping[player] = nil
		elseif action == "Pickaxe" or cost[action] then
			-- A second tap or a delayed packet from an earlier visit must not
			-- consume another egg. A fresh server prompt issues a new ticket.
			local offer = shopping[player]
			if not offer or offer.id ~= ticket or offer.character ~= player.Character then
				return
			end
			if not byShop(root) or now > offer.expires then
				shopping[player] = nil
				return
			end
			if not Data.Allow(player, "voidHatch", 2, 2) then
				return
			end
			if action == "Pickaxe" then
				shopping[player] = nil
				record.Pickaxe = true
				send(player, record)
				remote:FireClient(
					player,
					"Notice",
					"Pickaxe acquired! Hold E at any crystal. Collect 20 and return to Mira."
				)
				return
			end
			if not uid and not record.Pickaxe and record.Eggs < 1 then
				return
			end
			shopping[player] = nil
			local name, id, visual, reward
			if uid ~= nil then
				name, id, visual, reward = Realm.Mutate(player, record, action, uid)
			else
				name, id, visual, reward = Realm.Hatch(player, record, rng, action)
			end
			send(player, record)
			if name then
				remote:FireClient(player, "Hatched", name, id, visual, reward)
			else
				if not shopping[player] then
					shopping[player] = offer
				end
				remote:FireClient(player, "Notice", "Check your crystals, pearls and inventory.")
			end
		elseif action == "Strike" and fight and (root.Position - center).Magnitude <= 95 then
			if
				(player:GetAttribute("CarriedPetUid") or "") ~= ""
				or player:GetAttribute("SpearHandlingState") == "Back"
			then
				return
			end
			if not player.Character:FindFirstChild("EquippedSpear") then
				return
			end
			local damage, critical = Realm.Strike(fight, player, now)
			if not damage then
				return
			end
			visitors("Spear", player, root.Position, damage, critical)
			if fight.hp == 0 then
				finish(true)
			else
				remote:SetAttribute("HP", fight.hp)
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		shopping[player] = nil
		veinTimers[player] = nil
		if fight then
			if fight.marks then
				fight.marks[player] = nil
			end
			fight.hits[player], fight.nextHit[player] = nil, nil
			fight.damage[player], fight.crits[player] = nil, nil
		end
	end)
end
return Realm
