local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local Odds = require(Shared:WaitForChild("RarityRatingConfig"))
local GiantEggConfig = require(Shared:WaitForChild("GiantEggConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local OwnerAuth = require(script.Parent:WaitForChild("OwnerAuth"))
local ProgressionService = require(script.Parent:WaitForChild("ProgressionService"))

local EventsAndWorldService = {}
EventsAndWorldService.EggState = {
	active = false,
	hp = 0,
	maxHp = 120000,
	worldId = "Meadow",
	players = {},
}

-- The shipped boards have ten fixed Frame rows. They rank this server
-- only, including a player's exact rank even outside the first ten rows.
local boards = {
	{ name = "TopMoney", key = "Money", field = "Money", fmt = function(v) return "$" .. NumberFormat.Abbreviate(v) end },
	{ name = "MostCaught", key = "Caught", field = "TotalHatches", fmt = NumberFormat.Abbreviate },
	{ name = "TimePlayed", key = "Time", field = "PlaytimeSeconds", fmt = function(v)
		return if v < 60 then tostring(v) .. "s" else tostring(math.floor(v / 60)) .. "m"
	end },
	{ name = "LuckiestCatch", key = "Luck", field = "BestLuck", fmt = function(v)
		return "1 in " .. NumberFormat.Abbreviate(math.max(1, math.floor(v + 0.5)))
	end },
	{ name = "TopSupporters", key = "Support", field = "TotalRobuxSpent", fmt = tostring },
}

function EventsAndWorldService.UpdateLeaderboards(leaving)
	local map = Workspace:FindFirstChild("Map")
	local lobby = map and map:FindFirstChild("Lobby")
	local lbs = lobby and lobby:FindFirstChild("Leaderboards")
	if not lbs then return end
	local players = Players:GetPlayers()
	for _, cfg in ipairs(boards) do
		local board = lbs:FindFirstChild(cfg.name)
		local screen = board and board:FindFirstChild("Screen")
		local gui = screen and screen:FindFirstChild("BoardGui")
		local panel = gui and gui:FindFirstChild("Panel")
		local list = panel and panel:FindFirstChild("List")
		if not list then continue end
		local rows = {}
		local prefix = "LB_" .. cfg.key
		for _, player in ipairs(players) do
			local data = DataService.Get(player)
			if not data or player == leaving or not player:GetAttribute("DataLoaded") then continue end
			local score = tonumber(data[cfg.field]) or 0
			if (cfg.key == "Support" and score <= 0) or (cfg.key == "Luck" and data.TotalHatches == 0) then
				player:SetAttribute(prefix .. "Rank", nil)
				player:SetAttribute(prefix .. "Value", nil)
				continue
			end
			table.insert(rows, { player = player, score = score, value = cfg.fmt(score) })
		end
		table.sort(rows, function(a, b)
			if a.score == b.score then return a.player.UserId < b.player.UserId end
			return a.score > b.score
		end)
		for index, entry in ipairs(rows) do
			entry.player:SetAttribute(prefix .. "Rank", index)
			entry.player:SetAttribute(prefix .. "Value", entry.value)
		end
		for i = 1, 10 do
			local row = list:FindFirstChild("Row" .. i)
			if not row then continue end
			local entry = rows[i]
			row.Visible = entry ~= nil
			row.PlayerName.Text = if entry then entry.player.DisplayName else ""
			row.Sub.Text = if entry then "@" .. entry.player.Name else ""
			row.Value.Text = if entry then entry.value else ""
			row.Avatar.Image = if entry then ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(entry.player.UserId) else ""
		end
	end
end

local eggSequence = 0

local function publishEgg(st, phase)
	st.phase = phase
	ReplicatedStorage:SetAttribute("GiantEggHP", st.hp)
	ReplicatedStorage:SetAttribute("GiantEgg", game:GetService("HttpService"):JSONEncode({
		id = st.id, phase = phase, form = st.form, world = st.worldId, max = st.maxHp,
		hp = st.hp, landAt = st.landAt, endAt = st.endAt, burstAt = st.burstAt,
	}))
end

local function endEgg(st, broken)
	if not st.active then return end
	st.active = false
	st.burstAt = Workspace:GetServerTimeNow()
	publishEgg(st, if broken then "burst" else "gone")
	task.delay(if broken then GiantEggConfig.After else GiantEggConfig.Gone, function()
		if st ~= EventsAndWorldService.EggState then return end
		for player in pairs(st.players) do player:SetAttribute("GiantEggFight", nil) end
		table.clear(st.players)
		st.phase = nil
		ReplicatedStorage:SetAttribute("GiantEgg", nil)
		ReplicatedStorage:SetAttribute("GiantEggHP", nil)
	end)
end

function EventsAndWorldService.SpawnGiantEgg(worldId)
	if EventsAndWorldService.EggState.phase then return nil end
	local worlds = GiantEggConfig.Worlds
	if not table.find(worlds, worldId) then worldId = worlds[math.random(1, #worlds)] end
	local now = Workspace:GetServerTimeNow()
	-- The client uses this numeric seed for damage indicators.
	eggSequence = math.max(eggSequence + 1, math.floor(now))
	local hp = GiantEggConfig.MaxHP(1)
	local form = GiantEggConfig.FormOf(math.floor((now + GiantEggConfig.Fall + 0.5) / GiantEggConfig.Period))
	local duration = GiantEggConfig.Fight + GiantEggConfig.Forms[form].seconds
	local st = {
		id = eggSequence, active = false, worldId = worldId, maxHp = hp, hp = hp, players = {}, contributors = 0,
		form = form, landAt = now + GiantEggConfig.Fall, endAt = now + GiantEggConfig.Fall + duration,
	}
	EventsAndWorldService.EggState = st
	publishEgg(st, "fall")
	task.delay(GiantEggConfig.Fall, function()
		if EventsAndWorldService.EggState ~= st then return end
		st.active = true
		publishEgg(st, "fight")
	end)
	task.delay(GiantEggConfig.Fall + duration, function()
		if EventsAndWorldService.EggState == st and st.active then endEgg(st, false) end
	end)
	return st
end

-- The HUD and the server use the same UTC boundaries. One scheduler per server.
function EventsAndWorldService.SetEggSchedule(on)
	EventsAndWorldService.Scheduled = on
	ReplicatedStorage:SetAttribute("GiantEggSchedule", on)
	if not on or EventsAndWorldService.Timer then return end
	EventsAndWorldService.Timer = true
	task.spawn(function()
		while EventsAndWorldService.Scheduled do
			local left, period = GiantEggConfig.Next(Workspace:GetServerTimeNow())
			if left <= GiantEggConfig.Fall then
				left += GiantEggConfig.Period
				period += 1
			end
			task.wait(left - GiantEggConfig.Fall)
			if not EventsAndWorldService.Scheduled then break end
			if math.abs(Workspace:GetServerTimeNow() + GiantEggConfig.Fall - period * GiantEggConfig.Period) <= 2 then
				EventsAndWorldService.SpawnGiantEgg(GiantEggConfig.WorldOf(period))
			end
			task.wait(GiantEggConfig.Fall + 1)
		end
		EventsAndWorldService.Timer = nil
	end)
end

-- SECURITY: an egg's appearance never unlocks a late-game income tier.
-- Use the player's own best unlocked biome and its normal distribution.
local function award(player, st, fx)
	local data = DataService.Get(player)
	if not data then return end
	local world = "Meadow"
	for _, zone in ipairs(ZoneConfig.Zones) do
		if data.UnlockedWorlds[zone.Id] and PetConfig.WorldHasRealPets(zone.Id) then world = zone.Id end
	end
	local pets = PetConfig.GetWorldPets(world)
	if #pets == 0 then return end
	local remaining = math.clamp(tonumber(data.GiantEggGoldIn) or 10, 1, GiantEggConfig.GoldEvery)
	local tier = GiantEggConfig.Roll(math.random(), GiantEggConfig.GoldEvery - remaining)
	local drop = GiantEggConfig.Drops[tier]
	local odds = Odds.Chances(world, 1)
	local best
	local function consider(pet)
		if not best or PetConfig.GetMoneyPerSecond(pet) > PetConfig.GetMoneyPerSecond(best) then best = pet end
	end
	if drop.top then
		for _, pet in ipairs(pets) do consider(pet) end
	else
		for _ = 1, drop.rolls + GiantEggConfig.Forms[st.form].extra do
			local roll = math.random()
			for i, pet in ipairs(pets) do
				roll -= odds[pet.Id] or 0
				if roll <= 0 or i == #pets then consider(pet) break end
			end
		end
	end
	if not best then return end
	local pet, isNew = DataService.AddPet(player, best.Id, "Normal", "Normal", { Fresh = true })
	if not pet then return end
	data.GiantEggsBroken += 1
	data.GiantEggGoldIn = if tier >= 3 then GiantEggConfig.GoldEvery else remaining - 1
	if fx then
		fx:FireClient(player, "reward", {
			world = world, egg = st.worldId, tier = tier, new = isNew, goldIn = data.GiantEggGoldIn,
			pet = { id = best.Id, name = best.DisplayName, rarity = best.Rarity,
				size = pet.Size, visual = pet.Visual, value = pet.Income },
		})
	end
	-- Discovery survives a sale. Each milestone is granted once per profile.
	for _, bonus in ipairs(PetConfig.Rescues) do
		if data.GiantEggsBroken >= bonus.Goal and not data.DiscoveredPets[bonus.Id] then
			local gift = DataService.AddPet(player, bonus.Id, "Normal", "Normal", { Locked = true, Fresh = true })
			if gift and fx then fx:FireClient(player, "milestone", bonus.DisplayName) end
		end
	end
	ProgressionService.TrackProgress(player, "giant")
	DataService.SyncAttributes(player)
end

local function alive(player, member)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	return char == member.character and hum and hum.Health > 0 and root
		and (root.Position - GiantEggConfig.Center).Magnitude <= GiantEggConfig.MaxDistance
end

-- One place, one server-controlled visit. The uploaded forest stays in
-- ServerStorage until the first eligible request. No extra universe or save.
local function initCrossing(crossing)
	local remotes = crossing:FindFirstChild("Remotes")
	if not remotes or not remotes:FindFirstChild("Request") or not remotes:FindFirstChild("Commit")
		or not remotes:FindFirstChild("Cancel") then return end
	local http = game:GetService("HttpService")
	local requests, visiting = {}, {}
	local forest, landing, exit
	local function portal()
		local map = Workspace:FindFirstChild("Map")
		local lobby = map and map:FindFirstChild("Lobby")
		return lobby and lobby:FindFirstChild("CorruptionPortal")
	end

	local function prepareForest()
		if forest and forest.Parent then return true end
		local original = game:GetService("ServerStorage"):FindFirstChild("VoidedForest")
		local entry = original and original:FindFirstChild("VoidEntry", true)
		if not entry or not original.PrimaryPart or not original:FindFirstChild("VoidSky") then return false end
		-- SECURITY: only the sanitized, static map may be placed in Workspace.
		for _, object in original:GetDescendants() do
			if object:IsA("LuaSourceContainer") then return false end
		end
		original:PivotTo(CFrame.new(8000, 500, 8000))
		exit = entry.Position
		local template = portal()
		if not template then return false end
		-- Use an independent copy. The lobby's lock must never block the way home.
		local back = template:Clone()
		back.Name = "ForestReturnGate"
		for _, item in back:GetDescendants() do
			if item:IsA("LuaSourceContainer") or item:IsA("ProximityPrompt") then
				item:Destroy()
			elseif item:IsA("BasePart") then
				item.Anchored, item.CanCollide, item.CanTouch = true, false, false
			elseif item:IsA("TextLabel") then
				local title = { Realm = "R E A L M   I", Name = "HOME", Day = "STEP THROUGH TO RETURN", Soon = "" }
				if title[item.Name] then item.Text = title[item.Name] end
			elseif item.Name == "Count" and item:IsA("GuiObject") then
				item.Visible = false
			end
		end
		back:PivotTo(CFrame.lookAt(exit, exit + Vector3.new(1,0,0)))
		-- PivotTo moves the geometry but leaves saved world-space attributes
		-- at the lobby. Rebase before clients can animate the return portal.
		for _, node in back:GetDescendants() do
			if node:IsA("Model") and node:GetAttribute("BasePivot") then
				node:SetAttribute("BasePivot", node:GetPivot())
			elseif node:IsA("BasePart") then
				for _, key in { "BaseCFrame", "BaseCFrame0" } do
					if node:GetAttribute(key) then node:SetAttribute(key, node.CFrame) end
				end
			end
		end
		back.Parent = Workspace
		landing = exit + Vector3.new(15, 4, 0)
		local mark = Instance.new("Attachment")
		mark.Position = Vector3.new(0, 3, 0)
		mark.Parent = entry
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Return to lobby"
		prompt.ObjectText = "Realm I"
		prompt.RequiresLineOfSight = false
		prompt.MaxActivationDistance = 9
		prompt.Parent = mark
		prompt.Triggered:Connect(function(player)
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if visiting[player] and root and (root.Position - exit).Magnitude <= 13 then
				visiting[player].returning = true
			end
		end)
		original.VoidSky.Parent = ReplicatedStorage
		original.Parent = Workspace
		forest = original
		if EventsAndWorldService.OnForestReady then
			task.defer(EventsAndWorldService.OnForestReady, forest, entry)
		end
		return true
	end

	local function clear(player)
		requests[player], visiting[player] = nil, nil
		player:SetAttribute("RealmPreview", nil)
		player:SetAttribute("RealmLanding", nil)
		local char = player.Character
		if char and char:FindFirstChild("Rift Pickaxe") then
			local humanoid = char:FindFirstChildOfClass("Humanoid")
			if humanoid then humanoid:UnequipTools() end
		end
		player:SetAttribute("RealmReturning", nil)
	end

	local function visit(player, character)
		local root = character:FindFirstChild("HumanoidRootPart")
		if not root or player.Character ~= character or not prepareForest() then
			return { ok = false, reason = "Voided Forest unavailable" }
		end
		local gate = portal()
		if not gate then return { ok = false, reason = "Portal unavailable" } end
		-- SECURITY: both endpoints are server geometry. The client can never
		-- choose the return location, target player, destination or grants.
		local cf = gate:GetPivot()
		local visitState = { back = cf.Position + cf.LookVector * 14 + Vector3.yAxis * 4 }
		visiting[player] = visitState
		requests[player] = nil
		local spawn = landing
  if Workspace.StreamingEnabled then
   pcall(function() player:RequestStreamAroundAsync(spawn, 3) end)
   if visiting[player]~=visitState or player.Character~=character or not root.Parent then
    return {ok=false, reason="Trip cancelled"}
   end
  end
  local function land()
   root.AssemblyLinearVelocity=Vector3.zero
   root.AssemblyAngularVelocity=Vector3.zero
   character:PivotTo(CFrame.lookAt(spawn,spawn+Vector3.new(0.35,0,1)))
  end
  land()
  local arrivingUntil=os.clock()+4
  local armed=false
		player:SetAttribute("ThrowMeterActive", false)
		player:SetAttribute("RealmLanding", landing)
		player:SetAttribute("RealmPreview", true)
		player:SetAttribute("Realm2Visited", true)
		task.spawn(function()
			while visiting[player] == visitState do
				task.wait(0.2)
				if visiting[player] ~= visitState then return end
				if player.Character ~= character or not root.Parent then
					clear(player)
					return
				end
				local offset = root.Position - exit
				-- Discard stale lobby physics while the distant floor streams in.
    -- Only a deliberate trip back into the gate should trigger a return.
    if not visitState.returning and os.clock()<arrivingUntil and (offset.Y < -6 or offset.Magnitude>950) then
     land()
     continue
    end
    if math.abs(offset.X)>8 and offset.Magnitude<80 then armed=true end
    local inDoor = armed and math.abs(offset.X) < 5 and math.abs(offset.Z) < 5 and math.abs(offset.Y) < 8
				if visitState.returning or inDoor or offset.Y < -6 or offset.Magnitude > 950 then
					local back = visitState.back
					if Workspace.StreamingEnabled and offset.Y >= -6 then
						pcall(function() player:RequestStreamAroundAsync(back, 2) end)
					end
					if visiting[player] ~= visitState then return end
					-- Let the client cover a normal return, without delaying fall recovery.
					if offset.Y >= -6 then
						player:SetAttribute("RealmReturning", true)
						task.wait(1.38)
						if visiting[player] ~= visitState then return end
					end
					if player.Character == character and root.Parent then
						root.AssemblyLinearVelocity = Vector3.zero
						root.AssemblyAngularVelocity = Vector3.zero
						character:PivotTo(CFrame.lookAt(back, back + cf.LookVector))
					end
					clear(player)
					return
				end
			end
		end)
		return { ok = true, result = "forest", destination = spawn }
	end

	local function eligible(player, direct)
		local data = DataService.Get(player)
		if not data then return "profile not ready" end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		if not root or not hum or hum.Health <= 0 or hum.SeatPart or player:GetAttribute("IsThrowing")
			or player:GetAttribute("IsTraining") or player:GetAttribute("GiantEggFight") or player:GetAttribute("InEncounter") then
			return "Finish your current action first"
		end
		if direct and not OwnerAuth.IsAdmin(player) then return "Not authorized" end
		if ReplicatedStorage:GetAttribute("Realm2Open") ~= true or crossing:GetAttribute("TravelOpen") ~= true then
			return "paused"
		end
		-- SECURITY: only the verified owner can skip progression from the
		-- staff menu. Normal gate requests and commits always need 16/16.
		if direct and OwnerAuth.IsOwner(player) then return nil end
		if data.TutorialStep ~= 0 then return "finish the tutorial first" end
		if type(data.UnlockedWorlds) ~= "table" or #ZoneConfig.Zones < 16 then return "last world" end
		for _, zone in ZoneConfig.Zones do
			if data.UnlockedWorlds[zone.Id] ~= true then return "last world" end
		end
		if direct then return nil end
		local gate = portal()
		if not gate then return "Portal unavailable" end
		local delta = gate:GetPivot():PointToObjectSpace(root.Position)
		if not (math.abs(delta.X) <= 7 and math.abs(delta.Y) <= 10 and delta.Z >= -12 and delta.Z <= 1) then
			return "step closer"
		end
		return nil
	end

	function EventsAndWorldService.AdminTrip(player)
		if not OwnerAuth.IsAdmin(player) or not DataService.Allow(player, "realmTrip", 1, 2) then
			return { ok = false, reason = "Trip unavailable" }
		end
		if visiting[player] then
			visiting[player].returning = true
			return { ok = true, result = "returning" }
		end
		local pending = requests[player]
		if pending and pending.character == player.Character and pending.expires > os.clock() then
			return { ok = false, reason = "Already travelling" }
		end
		local reason = eligible(player, true)
		if reason then return { ok = false, reason = reason } end
		return visit(player, player.Character)
	end

	remotes.Request.OnServerInvoke = function(player, destination)
		if destination == "return" and visiting[player] then
			visiting[player].returning = true
			return { ok = true, result = "returning" }
		end
		if destination ~= "Corruption" or not DataService.Allow(player, "realmRequest", 1, 3) then
			return { ok = false, reason = "denied" }
		end
		local pending = requests[player]
		if visiting[player] or (pending and pending.character == player.Character and pending.expires > os.clock()) then
			return { ok = false, reason = "already travelling" }
		end
		local reason = eligible(player, false)
		if reason then return { ok = false, reason = reason } end
		if not prepareForest() then return { ok = false, reason = "Voided Forest unavailable" } end
		local token = http:GenerateGUID(false)
		requests[player] = { ticket = token, character = player.Character, expires = os.clock() + 45 }
		return { ok = true, mode = if player:GetAttribute("Realm2Visited") then "quick" else "first", ticket = token, destination = landing }
	end
	remotes.Commit.OnServerInvoke = function(player, ticket)
		local pending = requests[player]
		if not pending or pending.ticket ~= ticket then return { ok = false, reason = "denied" } end
		-- SECURITY: consume once and recheck position, live profile, character,
		-- world progression and pause state after the client cinematic.
		requests[player] = nil
		if pending.character ~= player.Character or pending.expires <= os.clock() or visiting[player] then
			return { ok = false, reason = "expired" }
		end
		local reason = eligible(player, false)
		if reason then return { ok = false, reason = reason } end
		return visit(player, pending.character)
	end
	remotes.Cancel.OnServerEvent:Connect(function(player, ticket)
		if requests[player] and requests[player].ticket == ticket then requests[player] = nil end
	end)
	Players.PlayerRemoving:Connect(function(player)
		requests[player], visiting[player] = nil, nil
	end)
	EventsAndWorldService.ClearCrossing = clear
	function EventsAndWorldService.IsVisiting(player)
		local state = visiting[player]
		return state ~= nil and not state.returning and player:GetAttribute("RealmReturning") ~= true
	end
end

function EventsAndWorldService.Init()
	EventsAndWorldService.SetEggSchedule(GiantEggConfig.On())
	ReplicatedStorage:SetAttribute("Realm2Open", true)
	ReplicatedStorage:SetAttribute("Realm2State", "open")
	ReplicatedStorage:SetAttribute("LiveEventEnabled", true)
	ReplicatedStorage:SetAttribute("CreatureGiftEnabled", false)
	ReplicatedStorage:SetAttribute("AstralAutoGate", true)
	ReplicatedStorage:SetAttribute("SnowGate", true)
	ReplicatedStorage:SetAttribute("LeaderboardCycle", 15)
	ReplicatedStorage:SetAttribute("LeaderboardNextUpdate", os.time() + 15)

	local giantEggJoin = Remotes:FindFirstChild("GiantEggJoin")
	local giantEggAct = Remotes:FindFirstChild("GiantEggAct")
	local giantEggFx = Remotes:FindFirstChild("GiantEggFx")
	if giantEggJoin and giantEggJoin:IsA("RemoteFunction") then
		giantEggJoin.OnServerInvoke = function(player)
			if player:GetAttribute("RealmPreview") then return { ok = false, why = "Return to the lobby first" } end
			if not DataService.Allow(player, "giantEggJoin", 2, 5) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
			local st = EventsAndWorldService.EggState
			if not st.active or Workspace:GetServerTimeNow() >= st.endAt or not DataService.Get(player) then
				return { ok = false, why = "The giant egg is not active" }
			end
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then return { ok = false, why = "Respawn to join" } end
			local participant = st.players[player]
			if participant and participant.character ~= char then
				st.players[player], participant = nil, nil
			end
			if not participant then
				local occupied = {}
				for otherPlayer, other in pairs(st.players) do
					if not alive(otherPlayer, other) and os.clock() > other.joined + 5 then
						st.players[otherPlayer] = nil
						otherPlayer:SetAttribute("GiantEggFight", nil)
					else
						occupied[other.slot] = true
					end
				end
				for slot, degrees in ipairs(GiantEggConfig.Slots) do
					if not occupied[slot] then
						local angle = math.rad(degrees)
						local pos = GiantEggConfig.Center + Vector3.new(math.sin(angle) * GiantEggConfig.Ring, 3, math.cos(angle) * GiantEggConfig.Ring)
						participant = { slot = slot, at = CFrame.lookAt(pos, GiantEggConfig.Center + Vector3.new(0, 3, 0)), n = 0, dmg = 0,
							charge = 0, since = 0, joined = os.clock(), last = -math.huge,
							refill = os.clock(), tokens = GiantEggConfig.Burst, character = char }
						st.players[player] = participant
						break
					end
				end
			end
			if not participant then return { ok = false, why = "All spots are taken" } end
			player:SetAttribute("GiantEggFight", st.id)
			return { ok = true, id = st.id, at = participant.at, n = participant.n, dmg = participant.dmg, charge = participant.charge, since = participant.since,
				hp = st.hp, maxHp = st.maxHp, worldId = st.worldId }
		end
	end
	if giantEggAct and giantEggAct:IsA("RemoteEvent") then
		-- SECURITY: hits require fight membership, are rate-limited, and
		-- the client-chosen damage kind is whitelisted (the fixed-damage
		-- "throw"/"perfect" kinds must never be client-selectable).

		-- A disconnect need not send the explicit leave action.
		Players.PlayerRemoving:Connect(function(player)
			EventsAndWorldService.EggState.players[player] = nil

		end)

		giantEggAct.OnServerEvent:Connect(function(player, action, kind)
			local st = EventsAndWorldService.EggState
			if action == "leave" and st.players[player] then
				st.players[player] = nil
				player:SetAttribute("GiantEggFight", nil)
				return
			end
			if action == "hit" and st.active and st.players[player] then
				if Workspace:GetServerTimeNow() >= st.endAt then return end
				local participant = st.players[player]
				if not alive(player, participant) or not DataService.Get(player) then return end
				local safeKind = GiantEggConfig.Strike(participant, kind, os.clock())
				if not safeKind then return end
				-- Scale on contributors, not spectators. A late join cannot heal the egg.
				if not st.counted then st.counted = {} end
				if not st.counted[player.UserId] then
					st.counted[player.UserId] = true
					st.contributors += 1
					local newMax = GiantEggConfig.MaxHP(st.contributors)
					st.hp = math.ceil(st.hp * newMax / st.maxHp)
					st.maxHp = newMax
					publishEgg(st, "fight")
				end
				participant.n += 1
				local dmg = GiantEggConfig.Damage(player.UserId, st.id, participant.n, safeKind)
				participant.dmg += dmg
				st.hp = math.max(0, st.hp - dmg)
				ReplicatedStorage:SetAttribute("GiantEggHP", st.hp)
				if giantEggFx and giantEggFx:IsA("RemoteEvent") then
					giantEggFx:FireAllClients("hit", player.UserId, participant.n, safeKind)
				end
				if st.hp <= 0 then
					endEgg(st, true)
					for p, member in pairs(st.players) do
						if member.n > 0 and alive(p, member) then
							local ok, err = pcall(award, p, st, giantEggFx)
							if not ok then warn("[GiantEgg] reward", p.UserId, err) end
						end
					end
					if giantEggFx and giantEggFx:IsA("RemoteEvent") then
						giantEggFx:FireAllClients("break", player.UserId, st.worldId, "done")
					end
				end
			end
		end)
	end

	local realmStory = Remotes:FindFirstChild("RealmStory")
	if realmStory and realmStory:IsA("RemoteEvent") then
		realmStory.OnServerEvent:Connect(function(player, action)
			if not DataService.Allow(player, "realmStory", 6, 16) then return end
			if action == "fetch" then
				realmStory:FireClient(player, "ready")
			end
		end)
	end

	local dimCrossing = ReplicatedStorage:FindFirstChild("DimensionCrossing")
	if dimCrossing then initCrossing(dimCrossing) end

	-- AdminService owns all three admin RemoteFunctions.
	for _, name in ipairs({ "AdminEventReady", "AdminEventAudioDiag", "AdminRaid", "OwnerFling", "Sighting", "HatchReward", "HatchCinematic" }) do
		local r = Remotes:FindFirstChild(name)
		if r and r:IsA("RemoteEvent") then
			r.OnServerEvent:Connect(function() end)
		end
	end

	Players.PlayerRemoving:Connect(function(player)
		EventsAndWorldService.UpdateLeaderboards(player)
	end)
	task.spawn(function()
		while true do
			local nextAt = os.time() + 15
			ReplicatedStorage:SetAttribute("LeaderboardNextUpdate", nextAt)
			EventsAndWorldService.UpdateLeaderboards()
			task.wait(15)
		end
	end)
end

return EventsAndWorldService
