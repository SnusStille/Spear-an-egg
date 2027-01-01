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
local blastRadius = 13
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
	return start, start + 300, start + 1800
end
function Realm.NewFight(now, participants)
	local start, ends = Realm.Window(now)
	if now >= ends then
		return nil
	end
	local hp = 16500 + math.clamp(participants - 1, 0, 9) * 8250
	return {
		hp = hp,
		max = hp,
		hits = {},
		damage = {},
		crits = {},
		melee = {},
		serial = 0,
		nextHit = {},
		counter = {},
		wounded = {},
		dodges = {},
		guard = 0,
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
	-- After completing the chain, every third additional victory drops a heart.
	if research.Wins > Pets.DragonGoal and (research.Wins - Pets.DragonGoal) % 3 == 0 then
		research.Starhearts = (research.Starhearts or 0) + 1
	end
	return true
end

-- The helper intercepts the same validated spear throws as the boss.
-- One short ward per round. Timeouts heal only the unbroken portion.
function Realm.Ward(fight, now)
	if fight.guard > 0 and now >= fight.guardEnd then
		fight.hp = math.min(fight.max, fight.hp + fight.guard)
		fight.guard = 0
		return true
	end
	if fight.lands or fight.guardEnd or fight.hp > fight.max * 0.7 or fight.hp * 3 <= fight.max or now + 10 >= fight.ends then
		return false
	end
	fight.guardEnd = now + 9
	fight.guard = 1000 + math.floor((fight.max - 16500) / 8250) * 600
	return true
end

function Realm.Flawless(round, player, hits)
	return hits >= 10 and (round.dodges[player.UserId] or 0) >= 2 and not round.wounded[player.UserId]
end

function Realm.Strike(fight, player, now)
	if fight.lands or fight.hp <= 0 or now >= fight.ends or now < (fight.nextHit[player] or 0) then
		return
	end
	local critical = now < (fight.exposed or 0)
		or now < (fight.counter[player] or 0)
		or (now >= fight.pulse - 1.6 and now < fight.pulse - 0.4)
	fight.counter[player] = nil
	local damage = if critical then 400 else 200
	fight.nextHit[player] = now + 0.85
	if fight.guard > 0 then
		local absorbed = math.min(damage, fight.guard)
		fight.guard -= absorbed
		if fight.guard == 0 then fight.exposed = now + 4 end
		return absorbed, critical, true
	end
	fight.hits[player] = (fight.hits[player] or 0) + 1
	-- A spear may break the armour but cannot skip the grounded finale.
	local floorHP = math.ceil(fight.max * 0.12)
	local applied = math.min(damage, fight.hp - floorHP)
	fight.damage[player] = (fight.damage[player] or 0) + applied
	if critical then
		fight.crits[player] = (fight.crits[player] or 0) + 1
	end
	fight.hp -= applied
	if fight.hp <= floorHP then
		fight.lands = now + 1.65
		fight.attack, fight.pulse, fight.marks = "Land", 0, nil
		fight.exposed, fight.skyPulse = 0, false
	end
	return applied, critical
end

-- The red core sits at the dragon's chest when it bows toward the sword.
-- Keep it at the same world location for all players.
function Realm.Heart(center)
	return center + Vector3.new(12, 4, -15)
end

function Realm.Clash(fight, player, now, distance)
	if
		not fight.lands
		or now < fight.lands
		or now >= fight.ends
		or fight.hp <= 0
		or not (distance <= 15)
		or now < (fight.nextHit[player] or 0)
	then
		return
	end
	local count = (fight.melee[player] or 0) + 1
	local crush = count % 5 == 0
	local link = fight.lastBlade ~= nil and fight.lastBlade ~= player and now - fight.lastBlow <= 1.25
	local damage = math.min(fight.hp, (if crush then 480 else 180) + (if link then 60 else 0))
	fight.melee[player], fight.lastBlade, fight.lastBlow = count, player, now
	fight.nextHit[player] = now + (if crush then 0.58 else 0.37)
	fight.hp -= damage
	fight.damage[player] = (fight.damage[player] or 0) + damage
	fight.hits[player] = (fight.hits[player] or 0) + 1
	if crush then
		fight.crits[player] = (fight.crits[player] or 0) + 1
	end
	return damage, crush, link, count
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
	-- Rift models use separate glow meshes. Tint only their emission layer,
	-- preserving the original armour, rig and texture on every other mesh.
	pet:SetAttribute("ForestRelic", true)
	local bounds, size = pet:GetBoundingBox()
	local scale = math.max(size.X, size.Y, size.Z)
	local hot = spec.Tint:Lerp(Color3.new(1, 1, 1), 0.43)
	for _, m in pet:GetDescendants() do
		if m:IsA("MeshPart") and m.Name:match("_G%u$") then
			m.Material = Enum.Material.Neon
			m.Color = hot
			local layer = m:FindFirstChildOfClass("SurfaceAppearance")
			if layer then
				layer.Color = spec.Tint
			end
		end
	end
	-- Three-dimensional crests distinguish the earned editions from shop pets.
	local count = if spec.Goal then 5 else 3
	for i = 1, count do
		local t = i - (count + 1) / 2
		local shard = Instance.new("Part")
		shard.Name = "RiftGem"
		shard.Anchored, shard.CanCollide, shard.CanTouch, shard.CanQuery, shard.CastShadow, shard.Massless =
			true, false, false, false, false, true
		shard.Size = Vector3.new(0.035, if t == 0 then 0.138 else 0.085, 0.035) * scale
		shard.CFrame = bounds
			* CFrame.new(t * 0.084 * scale, size.Y * 0.48 + (0.061 - 0.016 * math.abs(t)) * scale, 0)
			* CFrame.Angles(0, 0, -t * 0.32)
			* CFrame.Angles(0, 0.78, 0)
		shard.Color = if t == 0 then hot else spec.Tint
		shard.Material = Enum.Material.Neon
		shard.Parent = pet
	end
end
function Realm.DragonReward(player, research)
	local data = Data.Get(player)
	local paid = research.DragonMilestones or {}
	research.DragonMilestones = paid
	local last
	-- The sixth journal and first victory can arrive in either order.
	if research.Wins >= 1 and research.Rewarded and not paid.Afterglow then
		paid.Afterglow = true
		research.Eggs += 1
	end
    for _, spec in Pets.DragonRewards do
		local id = spec.Id
		if research.Wins >= spec.Goal and not paid[id] then
			if spec.Hearts then
				research.Starhearts = (research.Starhearts or 0) + spec.Hearts
				paid[id] = true
				last = spec.DisplayName
            elseif
                (id == Pets.VoidDragon.Id and research.DragonAwarded)
				or (data.DiscoveredPets and data.DiscoveredPets[id])
			then
				paid[id] = true
			else
				-- The reward always has the larger base rig. Only bonus size is random.
				local size = "Normal"
				if id == Pets.VoidDragon.Id then
					for i, chance in Mutations.GrowthChain(1) do
						if rng:NextNumber() >= chance then break end
						size = Mutations.Sizes[i + 1].Id
					end
				end
				if Data.AddPet(player, id, size, "Normal", { Locked = true, Fresh = true }) then
					paid[id] = true
					last = spec.DisplayName
				end
			end
		end
	end
	if paid[Pets.VoidDragon.Id] then
		research.DragonAwarded = true
	end
	return last
end
local function setupPets()
	local folder = Storage:WaitForChild("Assets"):WaitForChild("Pets")
	local kit = game:GetService("ServerStorage"):FindFirstChild("VoidRelics")
	if kit and kit:FindFirstChild("Pickaxe") then
		local display = kit.Pickaxe:Clone()
		display.Name = "RiftPickaxePreview"
		display.Parent = folder.Parent
	end
 if kit and not folder:FindFirstChild(Pets.VoidDragon.Id) then
		-- Bake the companion size into a fresh model so a later ScaleTo(1)
		-- in the inventory doesn't restore a full-size boss.
		local copy = kit.Void_Dragon:Clone()
		-- The authored dragon is about 21 studs long. Normalize the reward
		-- separately from the raid boss before plot and carry multipliers.
		local _, span = copy:GetBoundingBox()
		copy:ScaleTo(copy:GetScale() * 52 / math.max(span.X, span.Y, span.Z))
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
	for _, spec in Pets.VoidCollection do
		if not spec.SourceId then
			continue
		end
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

-- SECURITY: a stored egg or a full pouch. No client-selected finish.
function Realm.Hatch(player, research, random)
	local stored = research.Eggs > 0
	if not stored and count(research.Crystals) < crystalCost then
		return
	end
	local n = random:NextInteger(1, 100)
	local odds = Pets.VoidOdds
	local spec
	for i, weight in ipairs(odds) do
		n -= weight
		if n <= 0 then
			spec = Pets.ForestPets[i]
			break
		end
	end
	if not spec then
		return
	end
	local size, visual = Mutations.Roll(random, 1)
	local prior = research.Crystals
	if stored then
		research.Eggs -= 1
	else
		research.Crystals = {}
		research.Hunts += 1
	end
	local pet, first = Data.AddPet(player, spec.Id, size, visual, { Locked = true, Fresh = true })
	if not pet then
		if stored then
			research.Eggs += 1
		else
			research.Crystals = prior
			research.Hunts -= 1
		end
		return
	end
	return Mutations.FullName(spec.Name, size, visual),
		spec.Id,
		visual,
		{ size = size, income = pet.Income, price = 0, stored = stored, first = first == true }
end
-- A Starheart is a consumable, independent of both size and finish.
-- Only idle inventory entries can change. One heart per creature.
function Realm.UseStarheart(player, research, uid)
	local data = Data.Get(player)
	if type(uid) ~= "string" or #uid > 80 or (research.Starhearts or 0) < 1 then
		return
	end
	local pet = data.Pets[uid]
	if not pet or pet.Starheart or data.PlacedPets[uid] or player:GetAttribute("CarriedPetUid") == uid then
		return
	end
	local spec = Pets.Get(pet.PetId)
	if not spec or not (type(pet.Income) == "number" and pet.Income > 0 and pet.Income < 1e299) then
		return
	end
	research.Starhearts -= 1
	pet.Starheart, pet.Locked, pet.Income = true, true, pet.Income * 1.5
	Data.CreatePetInstance(player, uid, pet)
	return spec.DisplayName,
		pet.PetId,
		pet.Visual or "Normal",
		{ star = true, price = 0, income = pet.Income, size = pet.Size, existing = true }
end

-- The tool is rebuilt from the sanitized kit on respawn. Ownership stays
-- in the profile. A locally fabricated Tool never grants mining rights.
function Realm.RestoreTool(player, research)
	if not research.Pickaxe then
		return
	end
	local char = player.Character
	local pack = player:FindFirstChildOfClass("Backpack")
	if not char or not pack then
		return
	end
	local existing = pack:FindFirstChild("Rift Pickaxe") or char:FindFirstChild("Rift Pickaxe")
	if existing then
		return existing
	end
	local kit = Storage:FindFirstChild("VoidRelics") or game:GetService("ServerStorage"):FindFirstChild("VoidRelics")
	if not kit or not kit:FindFirstChild("Pickaxe") then
		return
	end
	local copy = kit.Pickaxe:Clone()
	local tool = Instance.new("Tool")
	tool.Name = "Rift Pickaxe"
	tool:SetAttribute("StilleMiningTool", true)
	tool.ToolTip = "Mine Void crystals • Hold E"
	tool.CanBeDropped = false
	tool.Grip = CFrame.new(0, -0.83, 0) * CFrame.Angles(0, math.pi / 2, 0)
	local handle = copy.Handle
	for _, item in copy:GetChildren() do
		if item:IsA("BasePart") then
			item.CanTouch, item.CanQuery, item.CanCollide, item.Massless = false, false, false, true
			item.Anchored = false
			item.Parent = tool
			if item ~= handle then
				local weld = Instance.new("WeldConstraint")
				weld.Part0, weld.Part1 = handle, item
				weld.Parent = handle
			end
		end
	end
	copy:Destroy()
	tool.Equipped:Connect(function()
		if
			player.Character ~= char
			or not player:GetAttribute("RealmPreview")
			or (player:GetAttribute("CarriedPetUid") or "") ~= ""
		then
			tool.Parent = pack
			return
		end
		char:SetAttribute("SpearDrawn", false)
		player:SetAttribute("SpearHandlingState", "Back")
	end)
	tool.Parent = pack
	return tool
end

function Realm.MerchantPose(origin)
	local point = origin + Vector3.new(20, 0.18, -12)
	return CFrame.lookAt(point, origin + Vector3.new(15, 0.18, 0))
end
function Realm.PlaceMerchant(origin)
	local kit = game:GetService("ServerStorage"):WaitForChild("VoidRelics")
	local npc = kit.Mira
	npc.Name = "Stille"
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
	sign.StudsOffsetWorldSpace = Vector3.new(0, 7.3, 0)
	sign.MaxDistance = 85
	sign.AlwaysOnTop = true
	sign.Parent = face
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.fromScale(1, 1)
	title.RichText = true
	title.Text = 'VOID SHOP\n<font size="16" color="#FFDB84">Stille</font>'
	title.Font = Enum.Font.FredokaOne
	title.TextSize = 20
	title.TextColor3 = Color3.fromRGB(180, 234, 255)
	title.TextStrokeTransparency = 0
	title.Parent = sign
	npc.Parent = workspace
	kit.Parent = Storage
	-- The client supplies its own mirror avatar. Keep the prompt independent
	-- of cosmetic loading, so a failed avatar never blocks the store.
	local cf = Realm.MerchantPose(origin)
	local relics = game:GetService("ServerStorage"):FindFirstChild("ForgeRelics")
	local source = relics and relics:FindFirstChild("VoidPavilion")
	if source then
		local pavilion = source:Clone()
		pavilion.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		pavilion:PivotTo(cf)
		pavilion.Parent = workspace
		-- A fixed egg on the counter, well clear of the merchant's face.
		local display = kit:FindFirstChild("VoidEgg")
		if display and display:IsA("Model") then
			local egg = display:Clone()
			for _, part in egg:GetDescendants() do
				if part:IsA("BasePart") then
					part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
				end
			end
			egg:ScaleTo(egg:GetScale() * 1.9 / math.max(0.1, egg:GetExtentsSize().Y))
			local bounds = egg:GetBoundingBox()
			egg:PivotTo(cf * CFrame.new(3.55, 3.48, -1.92) * bounds:ToObjectSpace(egg:GetPivot()))
			egg.Parent = pavilion
		end
	end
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
	local journal, bearings = {}, {}
	local function archive(research)
		local pages = {}
		for i, day in days do
			if research.Notes[day] and journal[i] then
				table.insert(pages, { day = day, text = journal[i] })
			end
		end
		if #pages < #days and research.Hunts > 0 then
			for i, day in days do
				if not research.Notes[day] and bearings[i] then
					table.insert(pages, 1, { day = "STAR COMPASS", text = bearings[i] })
					break
				end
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
		player:SetAttribute("RiftPickaxe", research.Pickaxe == true)
		local unlocked = Realm.DragonReward(player, research)
		player:SetAttribute("Starhearts", research.Starhearts or 0)
		player:SetAttribute("VoidDragonWins", research.Wins)
		remote:FireClient(player, "Progress", {
			readyAt = table.clone(veinTimers[player] or {}),
			crystals = count(research.Crystals),
			notes = count(research.Notes),
			eggs = research.Eggs,
			pickaxe = research.Pickaxe,
			hearts = research.Starhearts or 0,
			milestones = table.clone(research.DragonMilestones),
			wins = research.Wins,
			dragon = research.DragonAwarded == true,
		})
		if unlocked then
			remote:FireClient(player, "DragonPet", unlocked, research.Wins)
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
				local held = player.Character:FindFirstChild("Rift Pickaxe")
    if not research.Pickaxe or not held or not held:IsA("Tool") or not held:GetAttribute("StilleMiningTool") then
					remote:FireClient(
						player,
						"Notice",
						if research.Pickaxe
							then "Equip your Rift Pickaxe from your bag or hotbar."
							else "Buy a Rift Pickaxe from Stille at the portal."
					)
					return
				end
				if count(research.Crystals) >= crystalCost then
					remote:FireClient(player, "Notice", "20 crystals ready! Trade them at Stille’s shop.")
					return
				end
				local now = workspace:GetServerTimeNow()
				local timers = veinTimers[player] or {}
				-- Remote payloads cannot safely carry sparse numeric arrays.
				local key = tostring(i)
				if now < (timers[key] or 0) then
					return
				end
				veinTimers[player] = timers
				timers[key] = now + 60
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
		remote:SetAttribute("LandsAt", if fight then fight.lands or 0 else 0)
		remote:SetAttribute("GuardHP", if fight then fight.guard else 0)
		remote:SetAttribute("ExposedUntil", if fight then fight.exposed or 0 else 0)
		remote:SetAttribute("MaxHP", if fight then fight.max else 0)
		remote:SetAttribute("Attack", if fight then fight.attack else "")
		remote:SetAttribute("Pulse", if fight then fight.pulse else 0)
		remote:SetAttribute("Radius", if fight and fight.skyPulse then 95 else 62)
		remote:SetAttribute("Ends", if fight then fight.ends else 0)
		remote:SetAttribute("HP", if fight then fight.hp else 0)
		remote:SetAttribute("BossSerial", if fight then fight.serial else 0)
	end
	-- An impact carries its own HP snapshot. Clients can paint immediately
	-- even when attribute replication arrives after the event.
	local function impact(player, root, damage, critical, blocked, combo, link)
		fight.serial += 1
		syncBoss()
		visitors(if combo then "Clash" else "Spear", player, root.Position, damage,critical,blocked,{
			hp=fight.hp, max=fight.max, ends=fight.ends, serial=fight.serial,
			combo=combo, link=link, guard=fight.guard,
		})
	end
	local function finish(victory)
		local old = fight
		remote:SetAttribute("Defeated", victory)
		remote:SetAttribute("DragonUntil", 0)
		fight = nil
		syncBoss()
		local top, best = nil, 0
		for fighter, damage in old.damage do
			if damage > best or (damage == best and top and fighter.UserId < top.UserId) then
				top, best = fighter, damage
			end
		end
		for player, hits in old.hits do
			local research, root = eligible(player)
			if research then
				local inRange = (root.Position - center).Magnitude <= 120
				local earned = victory and inRange and Realm.Pay(research, old, hits)
				local flawless = earned and Realm.Flawless(old, player, hits)
				local heart = false
				if earned then
					research.DragonMilestones = research.DragonMilestones or {}
					if old.melee[player] and not research.DragonMilestones.Heartbreaker then
						research.DragonMilestones.Heartbreaker = true
						research.Starhearts = (research.Starhearts or 0) + 1
						heart = true
					end
					if flawless then research.Eggs += 1 end
					send(player, research)
				end
				remote:FireClient(player, "Result", {
					won = victory,
					heart = heart,
					mvp = if victory and top then top.DisplayName or top.Name else nil,
					best = best,
					earned = earned or false,
					flawless = flawless or false,
					inRange = inRange,
					hits = hits,
					crits = old.crits[player] or 0,
					damage = old.damage[player],
					total = old.max,
					wins = research.Wins,
				})
			end
		end
	end
	-- Notify both realms even if nobody has streamed the forest yet.
	local announced
	local function announce(slot, ends)
		if announced == slot then
			return
		end
		announced = slot
		remote:SetAttribute("DragonUntil", ends)
		remote:FireAllClients("DragonRise", ends)
	end
	task.spawn(function()
		while remote.Parent do
			local now = workspace:GetServerTimeNow()
			local slot, ends, nextStart = Realm.Window(now)
			if now < ends then
				announce(slot, ends)
			end
			task.wait(math.clamp(nextStart - now, 0.1, 10))
		end
	end)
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
				remote:SetAttribute("Defeated", false)
				fight = Realm.NewFight(now, nearby)
				syncBoss()
				announce(slot, ends)
			end
		end
		if not fight then
			return
		end
		if fight.lands then return end
		if Realm.Ward(fight, now) then
			fight.serial += 1
			syncBoss()
		end
		local airborne = fight.hp * 3 <= fight.max
		local slam = fight.attack == "Meteor"
		local radius = if airborne then 17 else blastRadius
		-- Snapshot before impact. Stepping out of the marked circle is enough
		-- to evade, and late arrivals cannot be hit by an unannounced meteor.
		if slam and not fight.marks and now >= fight.pulse - 2 then
			fight.marks = {}
			fight.markRadius = radius
			if now < fight.pulse - 1 then
				for _, p in Players:GetPlayers() do
					local _, root = eligible(p)
					if root and (root.Position - center).Magnitude <= 95 then
						fight.marks[p] = root.Position
						remote:FireClient(p, "Mark", root.Position, fight.pulse, radius)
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
				hit = delta.X ^ 2 + delta.Z ^ 2 <= fight.markRadius ^ 2 and math.abs(delta.Y) < 14
			elseif not slam and (root.Position - center).Magnitude <= (if fight.skyPulse then 95 else 62) then
				hit = Realm.Pulse(fight, p, now, root.Position.Y - center.Y)
			end
			if hit then
				local hum = p.Character:FindFirstChildOfClass("Humanoid")
				local before = hum.Health
				local power = (if slam then 35 else 27) + (if airborne then 14 elseif enraged then 7 else 0)
				fight.wounded[p.UserId] = true
				hum:TakeDamage(power)
				remote:FireClient(p, "Stun", if slam then 0 else now + 2, math.max(0, math.round(before - hum.Health)))
            elseif mark and fight.hits[p] and (root.Position-center).Magnitude<=95 then
				-- Only a participant who actually left a marked strike earns a counter.
				fight.dodges[p.UserId] = (fight.dodges[p.UserId] or 0) + 1
				fight.counter[p] = now + 2.5
				remote:FireClient(p, "Counter", fight.counter[p])
			end
		end
		fight.marks = nil
		fight.attack = if slam then "Pulse" else "Meteor"
		fight.skyPulse = airborne and slam
		fight.pulse = now + (if airborne then 3.1 elseif enraged then 4 else 5.5)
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
			local spawn = entry.Position + Vector3.new(15, 4, 0)
			local bearing = CFrame.lookAt(spawn, spawn + Vector3.new(0.35, 0, 1)):PointToObjectSpace(page.part.Position)
			local side = if bearing.X < 0 then "left" else "right"
			local direction = if bearing.Z < 0 then "ahead" else "behind"
			bearings[i] = ("Stand at the landing site facing the way you first arrived. One torn page lies %s and to your %s, %s. The ink still glows."):format(
				direction,
				side,
				if bearing.Magnitude > 135 then "deep in the forest" else "near the clearing"
			)
			prompt(page.part, "Note", i, page.text)
		end
		-- The star-shaped crack under the center rock is part of the original map.
		local crack = assert(forest:FindFirstChild("Crack", true))
		center = crack.Position
		remote:SetAttribute("Arena", center)
		remote:SetAttribute("Heart", Realm.Heart(center))
		shopPart = Realm.PlaceMerchant(entry.Position)
		remote:SetAttribute("Merchant", shopPart.Position)
		local interact = Instance.new("ProximityPrompt")
		interact.Name = "StilleShop"
		interact.KeyboardKeyCode = Enum.KeyCode.E
		interact.ClickablePrompt = true
		interact.HoldDuration = 0
		interact.UIOffset = Vector2.new(0, 68)
		interact.ActionText = "Void Shop"
		interact.ObjectText = "Stille"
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
		elseif action == "EquipPickaxe" and record.Pickaxe then
			if not Data.Allow(player, "voidTool", 2, 3) then
				return
			end
			local tool = Realm.RestoreTool(player, record)
			if not tool then
				return
			end
			if tool.Parent == player.Character then
				player.Character:FindFirstChildOfClass("Humanoid"):UnequipTools()
			elseif (player:GetAttribute("CarriedPetUid") or "") == "" then
				player.Character:FindFirstChildOfClass("Humanoid"):EquipTool(tool)
			else
				remote:FireClient(player, "Notice", "Put your pet away first.")
			end
		elseif action == "Close" and shopping[player] and shopping[player].id == ticket then
			shopping[player] = nil
		elseif action == "Pickaxe" or action == "UseHeart" or action == "Hatch" then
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
				if record.Pickaxe then
					Realm.RestoreTool(player, record)
					send(player, record)
					remote:FireClient(player, "Notice", "You already own the Rift Pickaxe.")
					return
				end
				if not Data.SpendMoney(player, Pets.PickaxePrice) then
					shopping[player] = offer
					remote:FireClient(player, "Notice", "You need more cash for this pickaxe.")
					return
				end
				record.Pickaxe = true
				if not Realm.RestoreTool(player, record) then
					record.Pickaxe = false
					Data.AddMoney(player, Pets.PickaxePrice)
					remote:FireClient(player, "Notice", "Tool unavailable. Cash returned.")
					return
				end
				send(player, record)
				remote:FireClient(
					player,
					"Notice",
					"Pickaxe acquired! Equip it from your bag. Hold E to mine."
				)
				return
			end
			if not uid and not record.Pickaxe and record.Eggs < 1 then
				return
			end
			shopping[player] = nil
			local name, id, visual, reward
			if action == "UseHeart" then
				name, id, visual, reward = Realm.UseStarheart(player, record, uid)
			elseif action == "Hatch" and uid == nil then
				name, id, visual, reward = Realm.Hatch(player, record, rng)
			end
			send(player, record)
			if name then
				remote:FireClient(player, "Hatched", name, id, visual, reward)
			else
				if not shopping[player] then
					shopping[player] = offer
				end
				remote:FireClient(player, "Notice", "Check your crystals, Starhearts and inventory.")
			end
		elseif (action == "Strike" or action == "Clash") and fight and (root.Position - center).Magnitude <= 95 then
			if
				(player:GetAttribute("CarriedPetUid") or "") ~= ""
				or player:GetAttribute("SpearHandlingState") == "Back"
			then
				return
			end
			if
				player.Character:FindFirstChild("Rift Pickaxe") or not player.Character:FindFirstChild("EquippedSpear")
			then
				return
			end
			if now >= fight.ends then return end
			if action == "Clash" then
				if not fight.lands or ticket ~= fight.ends then return end
				local distance = (root.Position - Realm.Heart(center)).Magnitude
				local damage, crush, link, combo = Realm.Clash(fight,player,now,distance)
				if not damage then return end
				impact(player,root,damage,crush,false,combo,link)
				if fight.hp == 0 then finish(true) end
				return
			end
			if fight.lands then return end
			if fight.guard > 0 and now >= fight.guardEnd then
				Realm.Ward(fight, now)
				fight.serial += 1
				syncBoss()
			end
			local damage, critical, blocked = Realm.Strike(fight, player, now)
			if not damage then return end
			impact(player,root,damage,critical,blocked)
			if fight.lands then
				-- Second wind once per battle for living contributors in the arena.
				for fighter in fight.hits do
					local _, spot = eligible(fighter)
					if spot and (spot.Position-center).Magnitude <= 95 then
						local humanoid = fighter.Character:FindFirstChildOfClass("Humanoid")
						local before = humanoid.Health
						humanoid.Health = math.min(humanoid.MaxHealth,before+20)
						remote:FireClient(fighter,"SecondWind",math.floor(humanoid.Health-before))
					end
				end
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
			fight.hits[player], fight.nextHit[player], fight.melee[player] = nil, nil, nil
			if fight.lastBlade == player then fight.lastBlade = nil end
			fight.damage[player], fight.crits[player], fight.counter[player] = nil, nil, nil
		end
	end)
end
return Realm
