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

local function updateLeaderboards()
	local map = Workspace:FindFirstChild("Map")
	local lobby = map and map:FindFirstChild("Lobby")
	local lbs = lobby and lobby:FindFirstChild("Leaderboards")
	if not lbs then return end
	local players = Players:GetPlayers()
	local configs = {
		{ name = "TopMoney", key = "Money", getter = function(p, d) return d.Money or 0 end, fmt = function(v) return "$" .. NumberFormat.Abbreviate(v) end },
		{ name = "MostCaught", key = "Caught", getter = function(p, d) return d.TotalHatches or 0 end, fmt = function(v) return NumberFormat.Abbreviate(v) end },
		{ name = "TimePlayed", key = "Time", getter = function(p, d) return d.PlaytimeSeconds or 0 end, fmt = function(v) return tostring(math.floor(v / 60)) .. "m" end },
		{ name = "LuckiestCatch", key = "Luck", getter = function(p, d) return d.BestLuck or 1 end, fmt = function(v) return "1 in " .. NumberFormat.Abbreviate(v) end },
		{ name = "TopSupporters", key = "Supporters", getter = function(p, d) return d.TotalRobuxSpent or 0 end, fmt = function(v) return tostring(v) end },
	}
	for _, cfg in ipairs(configs) do
		local board = lbs:FindFirstChild(cfg.name)
		local screen = board and board:FindFirstChild("Screen")
		local gui = screen and screen:FindFirstChild("BoardGui")
		local list = gui and gui:FindFirstChildWhichIsA("ScrollingFrame", true)
		if list then
			local rows = {}
			for _, p in ipairs(players) do
				local d = DataService.Get(p)
				if d then
					table.insert(rows, { player = p, name = p.DisplayName or p.Name, value = cfg.getter(p, d) })
				end
			end
			table.sort(rows, function(a, b) return a.value > b.value end)
			-- Personal rank attributes for LeaderboardYou's "your rank" panel
			-- (previously never set server-side, so it always showed "--").
			for rank, row in ipairs(rows) do
				row.player:SetAttribute("LB_" .. cfg.key .. "Rank", rank)
				row.player:SetAttribute("LB_" .. cfg.key .. "Value", cfg.fmt(row.value))
				row.player:SetAttribute("LB_" .. cfg.key .. "Exact", true)
			end
			local idx = 0
			for _, child in ipairs(list:GetChildren()) do
				if child:IsA("GuiObject") and child.Name ~= "UIListLayout" then
					idx += 1
					local entry = rows[idx]
					if entry then
						local nameLbl = child:FindFirstChild("Name", true)
						local valLbl = child:FindFirstChild("Value", true)
						if nameLbl and nameLbl:IsA("TextLabel") then nameLbl.Text = entry.name end
						if valLbl and valLbl:IsA("TextLabel") then valLbl.Text = cfg.fmt(entry.value) end
					else
						local nameLbl = child:FindFirstChild("Name", true)
						local valLbl = child:FindFirstChild("Value", true)
						if nameLbl and nameLbl:IsA("TextLabel") then nameLbl.Text = "" end
						if valLbl and valLbl:IsA("TextLabel") then valLbl.Text = "" end
					end
				end
			end
		end
	end
	ReplicatedStorage:SetAttribute("LeaderboardNextUpdate", os.time() + 60)
end

function EventsAndWorldService.SpawnGiantEgg(worldId)
	local chosenWorld = worldId
	if not chosenWorld or chosenWorld == "" then
		local worlds = GiantEggConfig.Worlds or { "Meadow" }
		chosenWorld = worlds[math.random(1, #worlds)]
	end
	local st = EventsAndWorldService.EggState
	st.active = true
	st.worldId = chosenWorld
	st.maxHp = GiantEggConfig.MaxHP(#Players:GetPlayers())
	st.hp = st.maxHp
	st.id = game:GetService("HttpService"):GenerateGUID(false)
	table.clear(st.players)
	ReplicatedStorage:SetAttribute("GiantEggHP", st.hp)
	ReplicatedStorage:SetAttribute("GiantEgg", game:GetService("HttpService"):JSONEncode({
		id = st.id,
		world = st.worldId,
		max = st.maxHp,
		hp = st.hp,
		endAt = os.time() + (GiantEggConfig.Fight or 45),
	}))
	local giantEggFx = Remotes:FindFirstChild("GiantEggFx")
	if giantEggFx and giantEggFx:IsA("RemoteEvent") then
		giantEggFx:FireAllClients("spawn", 0, st.worldId, st.id)
	end
	return st
end

function EventsAndWorldService.Init()
	ReplicatedStorage:SetAttribute("Realm2Open", true)
	ReplicatedStorage:SetAttribute("Realm2State", "open")
	ReplicatedStorage:SetAttribute("LiveEventEnabled", true)
	-- CreatureGift server handler is still a stub; keep prompts off until
	-- offers can be generated and claimed server-side.
	ReplicatedStorage:SetAttribute("CreatureGiftEnabled", false)
	ReplicatedStorage:SetAttribute("AstralAutoGate", true)
	ReplicatedStorage:SetAttribute("SnowGate", true)
	ReplicatedStorage:SetAttribute("LeaderboardCycle", 60)
	ReplicatedStorage:SetAttribute("LeaderboardNextUpdate", os.time() + 60)

	local giantEggJoin = Remotes:FindFirstChild("GiantEggJoin")
	local giantEggAct = Remotes:FindFirstChild("GiantEggAct")
	local giantEggFx = Remotes:FindFirstChild("GiantEggFx")
	if giantEggJoin and giantEggJoin:IsA("RemoteFunction") then
		giantEggJoin.OnServerInvoke = function(player)
			if not EventsAndWorldService.EggState.active then
				return { ok = false, reason = "inactive" }
			end
			EventsAndWorldService.EggState.players[player] = true
			return {
				ok = true,
				hp = EventsAndWorldService.EggState.hp,
				maxHp = EventsAndWorldService.EggState.maxHp,
				worldId = EventsAndWorldService.EggState.worldId,
			}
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
				eggLastHitAt[player] = nil
				return
			end
			if action == "hit" and st.active and st.players[player] then
				local hitNow = os.clock()
				if hitNow - (eggLastHitAt[player] or 0) < 0.2 then
					return
				end
				eggLastHitAt[player] = hitNow
				local safeKind = if type(kind) == "string" and legitKinds[kind] then kind else "hit"
				local dmg, isCrit = GiantEggConfig.Damage(player.UserId, st.hp, 1, safeKind)
				st.hp = math.max(0, st.hp - dmg)
				if giantEggFx and giantEggFx:IsA("RemoteEvent") then
					giantEggFx:FireAllClients("hit", player.UserId, dmg, if isCrit then "crit" else "hit")
				end
				if st.hp <= 0 then
					st.active = false
					for p in pairs(st.players) do
						local d = DataService.Get(p)
						if d then
							d.GiantEggsBroken = (d.GiantEggsBroken or 0) + 1
							local pets = PetConfig.GetWorldPets(st.worldId)
							local chosen = pets[math.random(1, math.max(1, #pets))]
							if chosen then
								DataService.AddPet(p, chosen.Id, "Normal", "Normal")
							end
							ProgressionService.TrackProgress(p, "giant")
							DataService.SyncAttributes(p)
						end
					end
					if giantEggFx and giantEggFx:IsA("RemoteEvent") then
						giantEggFx:FireAllClients("break", player.UserId, st.worldId, "done")
					end
					table.clear(st.players)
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

	-- Admin authority is centralized in OwnerAuth (verified UserId only).
	-- AdminService overwrites these handlers at Init, but the fallback
	-- here must never be weaker than the real check.
	local isAllowedAdmin = function(player)
		return OwnerAuth.IsAdmin(player)
	end

	local liveEventAdmin = Remotes:FindFirstChild("LiveEventAdmin")
	if liveEventAdmin and liveEventAdmin:IsA("RemoteFunction") then
		liveEventAdmin.OnServerInvoke = function(player)
			if not isAllowedAdmin(player) then return { ok = false } end
			return { ok = true }
		end
	end
	local ownerAdmin = Remotes:FindFirstChild("OwnerAdmin")
	if ownerAdmin and ownerAdmin:IsA("RemoteFunction") then
		ownerAdmin.OnServerInvoke = function(player)
			if not isAllowedAdmin(player) then return { ok = false } end
			return { ok = true }
		end
	end
	local realmLaunchAdmin = Remotes:FindFirstChild("RealmLaunchAdmin")
	if realmLaunchAdmin and realmLaunchAdmin:IsA("RemoteFunction") then
		realmLaunchAdmin.OnServerInvoke = function(player)
			if not isAllowedAdmin(player) then return { ok = false } end
			return { ok = true }
		end
	end

	for _, name in ipairs({ "AdminEventReady", "AdminEventAudioDiag", "AdminRaid", "OwnerFling", "Sighting", "HatchReward", "HatchCinematic" }) do
		local r = Remotes:FindFirstChild(name)
		if r and r:IsA("RemoteEvent") then
			r.OnServerEvent:Connect(function() end)
		end
	end

	task.spawn(function()
		while true do
			updateLeaderboards()
			task.wait(60)
		end
	end)
end

return EventsAndWorldService
