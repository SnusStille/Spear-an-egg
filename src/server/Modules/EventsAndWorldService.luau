local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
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
		id = st.id, phase = phase, world = st.worldId, max = st.maxHp,
		hp = st.hp, landAt = st.landAt, endAt = st.endAt, burstAt = st.burstAt,
	}))
end

local function endEgg(st, broken)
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
	local hp = GiantEggConfig.MaxHP(#Players:GetPlayers())
	local st = {
		id = eggSequence, active = false, worldId = worldId, maxHp = hp, hp = hp, players = {},
		landAt = now + GiantEggConfig.Fall, endAt = now + GiantEggConfig.Fall + GiantEggConfig.Fight,
	}
	EventsAndWorldService.EggState = st
	publishEgg(st, "fall")
	task.delay(GiantEggConfig.Fall, function()
		if EventsAndWorldService.EggState ~= st then return end
		st.active = true
		publishEgg(st, "fight")
	end)
	task.delay(GiantEggConfig.Fall + GiantEggConfig.Fight, function()
		if EventsAndWorldService.EggState == st and st.active then endEgg(st, false) end
	end)
	return st
end

-- Keep scheduled drops opt-in. The admin can still drop a single egg while disabled.
function EventsAndWorldService.SetEggSchedule(on)
	EventsAndWorldService.Scheduled = on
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
			EventsAndWorldService.SpawnGiantEgg(GiantEggConfig.WorldOf(period))
			task.wait(GiantEggConfig.Fall + 1)
		end
		EventsAndWorldService.Timer = nil
	end)
end

function EventsAndWorldService.Init()
	ReplicatedStorage:SetAttribute("Realm2Open", true)
	ReplicatedStorage:SetAttribute("Realm2State", "open")
	ReplicatedStorage:SetAttribute("LiveEventEnabled", true)
	ReplicatedStorage:SetAttribute("CreatureGiftEnabled", true)
	ReplicatedStorage:SetAttribute("AstralAutoGate", true)
	ReplicatedStorage:SetAttribute("SnowGate", true)
	ReplicatedStorage:SetAttribute("LeaderboardCycle", 15)
	ReplicatedStorage:SetAttribute("LeaderboardNextUpdate", os.time() + 15)

	local giantEggJoin = Remotes:FindFirstChild("GiantEggJoin")
	local giantEggAct = Remotes:FindFirstChild("GiantEggAct")
	local giantEggFx = Remotes:FindFirstChild("GiantEggFx")
	if giantEggJoin and giantEggJoin:IsA("RemoteFunction") then
		giantEggJoin.OnServerInvoke = function(player)
			local st = EventsAndWorldService.EggState
			if not st.active or Workspace:GetServerTimeNow() >= st.endAt or not DataService.Get(player) then
				return { ok = false, why = "The giant egg is not active" }
			end
			local participant = st.players[player]
			if not participant then
				local occupied = {}
				for _, other in pairs(st.players) do occupied[other.slot] = true end
				for slot, degrees in ipairs(GiantEggConfig.Slots) do
					if not occupied[slot] then
						local angle = math.rad(degrees)
						local pos = GiantEggConfig.Center + Vector3.new(math.sin(angle) * GiantEggConfig.Ring, 3, math.cos(angle) * GiantEggConfig.Ring)
						participant = { slot = slot, at = CFrame.lookAt(pos, GiantEggConfig.Center + Vector3.new(0, 3, 0)), n = 0, dmg = 0 }
						st.players[player] = participant
						break
					end
				end
			end
			if not participant then return { ok = false, why = "All spots are taken" } end
			player:SetAttribute("GiantEggFight", st.id)
			return { ok = true, at = participant.at, n = participant.n, dmg = participant.dmg, charge = 0, since = 0,
				hp = st.hp, maxHp = st.maxHp, worldId = st.worldId }
		end
	end
	if giantEggAct and giantEggAct:IsA("RemoteEvent") then
		-- SECURITY: hits require fight membership, are rate-limited, and
		-- the client-chosen damage kind is whitelisted (the fixed-damage
		-- "throw"/"perfect" kinds must never be client-selectable).
		local eggLastHitAt = {}
		-- A disconnect need not send the explicit leave action.
		Players.PlayerRemoving:Connect(function(player)
			EventsAndWorldService.EggState.players[player] = nil
			eggLastHitAt[player] = nil
		end)
		local legitKinds = { hit = true, rush = true, f = true, r = true, a = true, s = true }
		giantEggAct.OnServerEvent:Connect(function(player, action, kind)
			local st = EventsAndWorldService.EggState
			if action == "leave" then
				st.players[player] = nil
				player:SetAttribute("GiantEggFight", nil)
				return
			end
			if action == "hit" and st.active and st.players[player] then
				if Workspace:GetServerTimeNow() >= st.endAt then return end
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if not root or (root.Position - GiantEggConfig.Center).Magnitude > GiantEggConfig.MaxDistance then return end
				local hitNow = os.clock()
				if hitNow - (eggLastHitAt[player] or 0) < 0.2 then
					return
				end
				eggLastHitAt[player] = hitNow
				local safeKind = if type(kind) == "string" and legitKinds[kind] then kind else "hit"
				local participant = st.players[player]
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
						local d = DataService.Get(p)
						if d and member.n > 0 then
							d.GiantEggsBroken = (d.GiantEggsBroken or 0) + 1
							local pets = PetConfig.GetWorldPets(st.worldId)
							local chosen = pets[math.random(1, math.max(1, #pets))]
							if chosen then
								local pet, isNew = DataService.AddPet(p, chosen.Id, "Normal", "Normal")
								if pet and giantEggFx then
									giantEggFx:FireClient(p, "reward", {
										world = st.worldId, new = isNew,
										pet = { id = chosen.Id, name = chosen.DisplayName, rarity = chosen.Rarity,
											size = pet.Size, visual = pet.Visual, value = pet.Income },
									})
								end
							end
							ProgressionService.TrackProgress(p, "giant")
							DataService.SyncAttributes(p)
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
			if action == "fetch" then
				realmStory:FireClient(player, "ready")
			end
		end)
	end

	local dimCrossing = ReplicatedStorage:FindFirstChild("DimensionCrossing")
	local dcRemotes = dimCrossing and dimCrossing:FindFirstChild("Remotes")
	if dcRemotes then
		local req = dcRemotes:FindFirstChild("Request")
		local commit = dcRemotes:FindFirstChild("Commit")
		local cancel = dcRemotes:FindFirstChild("Cancel")
		local arrival = dcRemotes:FindFirstChild("ArrivalDone")
		local preview = dcRemotes:FindFirstChild("Preview")
		if req and req:IsA("RemoteFunction") then
			req.OnServerInvoke = function(player)
				-- SECURITY: this previously issued a hardcoded
				-- "studio-ticket" to ANY caller. Real ticket issuance and
				-- Commit validation are not implemented yet (Commit below
				-- never teleports), so deny by default. See docs/SECURITY.md.
				if not OwnerAuth.IsAdmin(player) then
					return { ok = false, reason = "denied" }
				end
				return { ok = false, reason = "unavailable" }
			end
		end
		if commit and commit:IsA("RemoteFunction") then
			commit.OnServerInvoke = function()
				return { ok = false, reason = "same_place" }
			end
		end
		if cancel and cancel:IsA("RemoteEvent") then
			cancel.OnServerEvent:Connect(function() end)
		end
		if arrival and arrival:IsA("RemoteEvent") then
			arrival.OnServerEvent:Connect(function() end)
		end
		if preview and preview:IsA("RemoteEvent") then
			preview.OnServerEvent:Connect(function() end)
		end
	end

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
