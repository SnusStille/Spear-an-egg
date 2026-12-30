-- The original forest supplies the crystals, pages and landing pad. One
-- encounter per server. No combat state or charge is shared across servers.
local Players = game:GetService("Players")
local Storage = game:GetService("ReplicatedStorage")
local Data = require(script.Parent:WaitForChild("DataService"))
local Pets = require(Storage.Shared:WaitForChild("PetConfig"))
local Mutations = require(Storage.Shared:WaitForChild("MutationConfig"))
local Realm = {}
local rng = Random.new()
local anchors = {
	Vector3.new(32, 2, 24),
	Vector3.new(-5, 6, -46),
	Vector3.new(-41, 3, 157),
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
function Realm.Collect(research, kind, i)
	if type(i) ~= "number" or i % 1 ~= 0 or i < 1 then
		return false
	end
	if kind == "Crystal" and i <= #anchors then
		local key = tostring(i)
		if research.Ready or research.Crystals[key] then
			return false
		end
		research.Crystals[key] = true
		if count(research.Crystals) == #anchors then
			research.Hunts += 1
			research.Eggs += 1
			research.Ready = true
		end
		return true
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

function Realm.NewFight(now, participants)
	local hp = 160 + math.clamp(participants - 1, 0, 7) * 80
	return { hp = hp, max = hp, hits = {}, nextHit = {}, pulse = now + 7, ends = now + 90 }
end

function Realm.Strike(fight, player, now)
	if fight.hp <= 0 or now >= fight.ends or now < (fight.nextHit[player] or 0) then
		return
	end
	local critical = now >= fight.pulse - 1.6 and now < fight.pulse - 0.4
	local damage = if critical then 20 else 10
	fight.nextHit[player] = now + 0.85
	fight.hits[player] = (fight.hits[player] or 0) + 1
	fight.hp = math.max(0, fight.hp - damage)
	return damage
end

function Realm.Pulse(fight, player, now, height)
	if height < 4.7 then
		fight.nextHit[player] = math.max(fight.nextHit[player] or 0, now + 2)
		return true
	end
	return false
end

local function setupPets()
	local folder = Storage:WaitForChild("Assets"):WaitForChild("Pets")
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

function Realm.Hatch(player, research, random)
	if research.Eggs < 1 then
		return
	end
	local n = random:NextInteger(1, 100)
	local spec = Pets.ForestPets[if n <= 65 then 1 elseif n <= 95 then 2 else 3]
	local size, visual = Mutations.Roll(random, 1)
	research.Eggs -= 1
	local pet = Data.AddPet(player, spec.Id, size, visual, { Locked = true, Fresh = true })
	if not pet then
		research.Eggs += 1
		return
	end
	return Mutations.FullName(spec.Name, size, visual), spec.Id, visual
end

function Realm.Init(crossing)
	setupPets()
	local remote = Instance.new("RemoteEvent")
	remote.Name = "VoidRealm"
	remote.Parent = Storage:WaitForChild("Remotes")
	local fight, center
	local cooldown = 0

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
		local which, page
		for i = 1, #anchors do
			if not research.Crystals[tostring(i)] then
				which = i
				break
			end
		end
		for i, day in days do
			if not research.Notes[day] then
				page = i
				break
			end
		end
		remote:FireClient(player, "Progress", {
			crystals = count(research.Crystals),
			notes = count(research.Notes),
			eggs = research.Eggs,
			target = which,
			page = page,
			ready = research.Ready == true,
			wins = research.Wins,
		})
	end
	local function prompt(part, kind, i, body)
		local object = Instance.new("ProximityPrompt")
		object.Name = "Void" .. kind .. i
		object.ActionText = if body then "Read journal" else "Attune crystal"
		object.ObjectText = if body then "Day " .. days[i] else "Void Crystal"
		object.RequiresLineOfSight = false
		object.MaxActivationDistance = 13
		object.HoldDuration = 0.32
		object.Parent = part
		remote:SetAttribute(kind .. i, part.Position)
		object.Triggered:Connect(function(player)
			if not Data.Allow(player, "voidInteract", 3, 4) then
				return
			end
			local research, root = eligible(player)
			-- SECURITY: never accept a client-supplied shard, target or proximity.
			if not research or (root.Position - part.Position).Magnitude > 15 then
				return
			end
			local changed = Realm.Collect(research, kind, i)
			send(player, research)
			if body then
				remote:FireClient(player, "Note", body, changed and research.Rewarded)
			elseif changed then
				remote:FireClient(
					player,
					"Notice",
					if research.Ready
						then "Void Egg earned! Summon the King near the landing pad."
						else "Crystal attuned"
				)
			else
				remote:FireClient(
					player,
					"Notice",
					if research.Ready then "Summon the King near the landing pad" else "Already attuned"
				)
			end
		end)
	end
	crossing.OnForestReady = function(forest, entry)
		local crystals, pages = Realm.Landmarks(forest, entry.Position)
		for i, part in pairs(crystals) do
			prompt(part, "Crystal", i)
		end
		for i, page in pairs(pages) do
			prompt(page.part, "Note", i, page.text)
		end
		center = entry.Position + Vector3.new(24, 0, -25)
		remote:SetAttribute("Arena", center)
	end
	local function syncBoss()
		remote:SetAttribute("MaxHP", if fight then fight.max else 0)
		remote:SetAttribute("Pulse", if fight then fight.pulse else 0)
		remote:SetAttribute("Ends", if fight then fight.ends else 0)
		remote:SetAttribute("Cooldown", cooldown)
		remote:SetAttribute("HP", if fight then fight.hp else 0)
	end
	local function finish(now, victory)
		local old = fight
		fight, cooldown = nil, now + 12
		syncBoss()
		if not victory then
			visitors("Notice", "The King escaped. Your crystals are still charged.")
			return
		end
		for player, hits in pairs(old.hits) do
			local research, root = eligible(player)
			if research and hits >= 1 and (root.Position - center).Magnitude <= 95 then
				research.Wins += 1
				research.Eggs += 1
				if research.Ready then
					research.Crystals, research.Ready = {}, false
				end
				send(player, research)
				remote:FireClient(player, "Notice", "King defeated! +1 Void Egg")
			end
		end
	end
	local function runBattle(round)
		while fight == round do
			task.wait(0.1)
			if fight ~= round then
				return
			end
			local now = workspace:GetServerTimeNow()
			if now >= round.ends then
				finish(now, false)
				return
			end
			if now >= round.pulse then
				for _, player in Players:GetPlayers() do
					local research, root = eligible(player)
					if
						research
						and (root.Position - center).Magnitude <= 46
						and Realm.Pulse(round, player, now, root.Position.Y - center.Y)
					then
						remote:FireClient(player, "Stun", now + 2)
					end
				end
				round.pulse = now + (if round.hp <= round.max / 2 then 5 else 7)
				syncBoss()
			end
		end
	end
	remote.OnServerEvent:Connect(function(player, action)
		if not Data.Allow(player, "voidAction", 5, 7) then
			return
		end
		local research, root = eligible(player)
		if not research then
			return
		end
		local now = workspace:GetServerTimeNow()
		local distance = (root.Position - center).Magnitude
		if action == "Sync" then
			send(player, research)
		elseif action == "Hatch" then
			if not Data.Allow(player, "voidHatch", 1, 1) then
				return
			end
			local name, id, visual = Realm.Hatch(player, research, rng)
			if name then
				send(player, research)
				remote:FireClient(player, "Hatched", name, id, visual)
			end
		elseif action == "Summon" and not fight and research.Ready and now >= cooldown and distance <= 64 then
			local nearby = 0
			for _, p in Players:GetPlayers() do
				local _, body = eligible(p)
				if body and (body.Position - center).Magnitude <= 70 then
					nearby += 1
				end
			end
			fight = Realm.NewFight(now, nearby)
			syncBoss()
			task.spawn(runBattle, fight)
		elseif action == "Strike" and fight and distance <= 70 then
			-- SECURITY: server selects the only target, timing, damage and reward.
			local damage = Realm.Strike(fight, player, now)
			if not damage then
				return
			end
			visitors("Spear", player, root.Position, damage)
			if fight.hp == 0 then
				finish(now, true)
			else
				remote:SetAttribute("HP", fight.hp)
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		if fight then
			fight.hits[player], fight.nextHit[player] = nil, nil
		end
	end)
end
return Realm
