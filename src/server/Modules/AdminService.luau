local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local LiveEventConfig = require(Shared:WaitForChild("LiveEventConfig"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local SpearCatalog = require(Shared:WaitForChild("SpearCatalog"))

local OwnerAuth = require(script.Parent:WaitForChild("OwnerAuth"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local ThrowService = require(script.Parent:WaitForChild("ThrowService"))
local EventsAndWorldService = require(script.Parent:WaitForChild("EventsAndWorldService"))

local AdminService = {}
AdminService.Rev = 1
AdminService.State = {
	id = HttpService:GenerateGUID(false),
	boosts = { Luck = 1, Money = 1, XP = 1, fromAt = 0, untilAt = 0 },
	announces = {},
	egg = { off = true },
	cmds = {},
}
AdminService.EggHunt = {
	active = false,
	world = "Meadow",
	size = "Giant",
	visual = "Golden",
	rarity = "Rare",
	endAt = 0,
}
AdminService.FeedbackItems = {}

-- Authorization is centralized in OwnerAuth (ServerScriptService/Modules).
-- Previously this checked a hardcoded former-owner UserId embedded in
-- client-visible Shared config modules; those grants were removed during
-- the Stilledev ownership migration.
local function isAdmin(player)
	return OwnerAuth.IsAdmin(player)
end

local function updateBoosts()
	local nextBoosts = LiveEventConfig.BoostsAt(AdminService.State, os.time())
	local old = DataService.EventBoosts
	if old.Luck == nextBoosts.Luck and old.Money == nextBoosts.Money and old.XP == nextBoosts.XP then return end
	DataService.EventBoosts = nextBoosts
	for _, player in ipairs(Players:GetPlayers()) do
		if DataService.Get(player) then DataService.SyncAttributes(player) end
	end
end

local function publishLiveState()
	updateBoosts()
	AdminService.Rev += 1
	local ok, encoded = pcall(HttpService.JSONEncode, HttpService, AdminService.State)
	if ok then
		ReplicatedStorage:SetAttribute("LiveEventState", encoded)
	end
	return AdminService.Rev
end

local function recordCmd(opts)
	local cid = (type(opts) == "table" and opts.cmdId) or HttpService:GenerateGUID(false)
	table.insert(AdminService.State.cmds, { cid, math.floor(os.time() * 1000) })
	if #AdminService.State.cmds > 20 then
		table.remove(AdminService.State.cmds, 1)
	end
end

local function okResp(rev)
	return {
		ok = true,
		v = rev,
		rev = rev,
		applied = 1,
		total = 1,
		state = AdminService.State,
		servers = {
			{
				id = "this",
				players = #Players:GetPlayers(),
				rev = rev,
				at = os.time(),
				v = rev,
				here = true,
			},
		},
	}
end

local rewardWindow
function AdminService.OnLoaded(player)
	local window = rewardWindow
	if not window or window.expires <= os.time() or window.sent[player.UserId] then return end
	local data, meta = DataService.Get(player), DataService.Meta[player]
	if not data or not meta or not meta.loadedOK or meta.poisoned or meta.closing then return end
	window.sent[player.UserId] = true
	data.SpinTickets = (data.SpinTickets or 0) + window.spins
	data.LuckCharges = (data.LuckCharges or 0) + window.charges
	DataService.SyncAttributes(player)
	local notice = Remotes:FindFirstChild("LiveEventNotice")
	if notice then notice:FireClient(player, "Reward", { spins = window.spins, charges = window.charges }) end
end

function AdminService.Init(adminRewards)
	publishLiveState()
	task.spawn(function()
		while task.wait(1) do updateBoosts() end
	end)

	local liveEventAdmin = Remotes:FindFirstChild("LiveEventAdmin")
	local liveEventNotice = Remotes:FindFirstChild("LiveEventNotice")
	if liveEventAdmin and liveEventAdmin:IsA("RemoteFunction") then
		liveEventAdmin.OnServerInvoke = function(player, cmd, opts)
			if not isAdmin(player) then
				return { ok = false, reason = "Not authorized" }
			end
			opts = if type(opts) == "table" then opts else {}
			local now = os.time()

			if cmd == "servers" then
				local r = okResp(AdminService.Rev)
				r.now = now
				return r
			elseif cmd == "myspear" then
				local spearId = tostring(opts.id or "Starpiercer_Spear")
				if not SpearCatalog.Get(spearId) then
					return { ok = false, reason = "Spear not found" }
				end
				local data = DataService.Get(player)
				if not data then
					return { ok = false, reason = "Data not loaded" }
				end
				DataService.GrantSpear(player, spearId)
				data.EquippedSpearId = spearId
				DataService.SyncAttributes(player)
				ThrowService.EquipSpear(player, spearId)
				recordCmd(opts)
				local rev = publishLiveState()
				return okResp(rev)
			elseif cmd == "start" then
				local preset = opts.preset or "CelestialAwakening"
				local mins = math.clamp(tonumber(opts.minutes) or 60, 1, LiveEventConfig.MaxEventMinutes or 360)
				if not LiveEventConfig.Presets[preset] then return { ok = false, reason = "Unknown event" } end
				local delaySeconds = math.clamp(tonumber(opts.delayMinutes) or 0, 0, LiveEventConfig.MaxScheduleHours * 60) * 60
				AdminService.State.preset = preset
				AdminService.State.startAt = now + delaySeconds
				AdminService.State.endAt = now + delaySeconds + mins * 60
				AdminService.State.stoppedAt = nil
				AdminService.State.phase = tonumber(opts.phase)
				AdminService.State.phaseAt = AdminService.State.startAt
				recordCmd(opts)
				local rev = publishLiveState()
				if liveEventNotice and liveEventNotice:IsA("RemoteEvent") then
					liveEventNotice:FireAllClients("start", { preset = preset, minutes = mins })
				end
				return okResp(rev)
			elseif cmd == "stop" then
				AdminService.State.stoppedAt = now
				AdminService.State.boosts = { Luck = 1, Money = 1, XP = 1, fromAt = 0, untilAt = 0 }
				AdminService.State.endAt = now
				recordCmd(opts)
				local rev = publishLiveState()
				if liveEventNotice and liveEventNotice:IsA("RemoteEvent") then
					liveEventNotice:FireAllClients("stop", {})
				end
				return okResp(rev)
			elseif cmd == "phase" then
				local idx = tonumber(opts.index) or 0
				if idx <= 0 then
					AdminService.State.phase = nil
				else
					AdminService.State.phase = idx
					AdminService.State.phaseAt = now
				end
				recordCmd(opts)
				local rev = publishLiveState()
				return okResp(rev)
			elseif cmd == "boosts" then
				local duration = tonumber(opts.seconds) or (tonumber(opts.minutes) or 15) * 60
				local seconds = math.clamp(duration, 1, LiveEventConfig.MaxBoostMinutes * 60)
				AdminService.State.boosts = {
					Luck = math.clamp(tonumber(opts.luck or opts.Luck) or 1, 1, LiveEventConfig.Caps.Luck or 14000),
					Money = math.clamp(tonumber(opts.money or opts.Money) or 1, 1, LiveEventConfig.Caps.Money or 4),
					XP = math.clamp(tonumber(opts.xp or opts.XP) or 1, 1, LiveEventConfig.Caps.XP or 4),
					fromAt = now,
					untilAt = now + seconds,
				}
				recordCmd(opts)
				local rev = publishLiveState()
				if liveEventNotice and liveEventNotice:IsA("RemoteEvent") then
					liveEventNotice:FireAllClients("boosts", AdminService.State.boosts)
				end
				return okResp(rev)
			elseif cmd == "snow" then
				if opts.op == "start" or opts.op == "enable" then
					if opts.op == "start" and LiveEventConfig.ManualActive(AdminService.State, now) then
						return { ok = false, reason = "Stop the current event before starting Blizzard" }
					end
					local delaySeconds = if opts.op == "start" then 0 else LiveEventConfig.Snowfall.FirstDelay
					AdminService.State.snow = { enabled = true, epoch = now + delaySeconds }
				elseif opts.op == "disable" then
					AdminService.State.snow = nil
				else
					return { ok = false, reason = "Unknown Blizzard command" }
				end
				recordCmd(opts)
				local rev = publishLiveState()
				if liveEventNotice and liveEventNotice:IsA("RemoteEvent") then
					liveEventNotice:FireAllClients("snow", { active = opts.op == "start" })
				end
				return okResp(rev)
			elseif cmd == "reward" then
				local spins, charges = tonumber(opts.spins) or 0, tonumber(opts.charges) or 0
				local minutes = tonumber(opts.minutes) or 0
				if spins % 1 ~= 0 or spins < 0 or spins > LiveEventConfig.MaxRewardSpins
					or charges % 1 ~= 0 or charges < 0 or charges > LiveEventConfig.MaxRewardCharges
					or spins + charges == 0 or minutes % 1 ~= 0 or minutes < 1 or minutes > 240 then
					return { ok = false, reason = "Use 0–10 each, for 1–240 minutes" }
				end
				if rewardWindow and rewardWindow.expires > now then
					return { ok = false, reason = "A reward window is already active" }
				end
				rewardWindow = { sent = {}, expires = now + minutes * 60, spins = spins, charges = charges }
				for _, target in ipairs(Players:GetPlayers()) do AdminService.OnLoaded(target) end
				recordCmd(opts)
				return okResp(publishLiveState())
			elseif cmd == "egg" then
				if opts.op == "start" then
					local st = EventsAndWorldService.SpawnGiantEgg(opts.world)
					if not st then return { ok = false, reason = "An egg is already active" } end
					AdminService.State.egg = { at = st.landAt, id = st.id, world = st.worldId, off = not EventsAndWorldService.Scheduled }
				elseif opts.op == "disable" or opts.op == "enable" then
					EventsAndWorldService.SetEggSchedule(opts.op == "enable")
					AdminService.State.egg = { off = opts.op == "disable" }
				else
					return { ok = false, reason = "Unknown egg command" }
				end
				recordCmd(opts)
				return okResp(publishLiveState())
			elseif cmd == "disco_start" then
				local secs = math.clamp(tonumber(opts.seconds) or 300, 15, 1800)
				AdminService.State.disco = {
					id = HttpService:GenerateGUID(false),
					startAt = now,
					endAt = now + secs,
					seconds = secs,
					issuedAt = os.clock(),
				}
				recordCmd(opts)
				local rev = publishLiveState()
				if liveEventNotice and liveEventNotice:IsA("RemoteEvent") then
					liveEventNotice:FireAllClients("disco", AdminService.State.disco)
				end
				return okResp(rev)
			elseif cmd == "disco_stop" then
				AdminService.State.disco = nil
				recordCmd(opts)
				local rev = publishLiveState()
				return okResp(rev)
			elseif cmd == "disco_prep" then
				return okResp(AdminService.Rev)
			elseif cmd == "announce" then
				local text = tostring(opts.text or ""):sub(1, LiveEventConfig.AnnounceMaxLen or 200)
				if not text:find("%S") then return { ok = false, reason = "Enter a message" } end
				-- SECURITY: only show Roblox-filtered player text to other players.
				local filtered, message = pcall(function()
					local result = game:GetService("TextService"):FilterStringAsync(text, player.UserId)
					return result:GetNonChatStringForBroadcastAsync()
				end)
				if not filtered or not message or message == "" then return { ok = false, reason = "Text filter unavailable" } end
				do
					local entry = {
						id = HttpService:GenerateGUID(false),
						text = message,
						at = now,
						userId = player.UserId,
						name = player.DisplayName or player.Name,
					}
					AdminService.State.announce = entry
					if type(AdminService.State.announces) ~= "table" then
						AdminService.State.announces = {}
					end
					table.insert(AdminService.State.announces, entry)
					if #AdminService.State.announces > 5 then
						table.remove(AdminService.State.announces, 1)
					end
					ReplicatedStorage:SetAttribute("LastAdminName", entry.name)
					ReplicatedStorage:SetAttribute("LastAdminUserId", entry.userId)
					if liveEventNotice and liveEventNotice:IsA("RemoteEvent") then
						liveEventNotice:FireAllClients("announce", entry)
					end
				end
				recordCmd(opts)
				local rev = publishLiveState()
				return okResp(rev)
			elseif cmd == "clear_announce" then
				AdminService.State.announce = nil
				AdminService.State.announces = {}
				recordCmd(opts)
				local rev = publishLiveState()
				return okResp(rev)
			elseif cmd == "force_stop" then
				AdminService.State.forceDance = nil
				recordCmd(opts)
				local rev = publishLiveState()
				return okResp(rev)
			end

			return { ok = false, reason = "Event command unavailable on this server" }
		end
	end

	local ownerAdmin = Remotes:FindFirstChild("OwnerAdmin")
	local adminRaid = Remotes:FindFirstChild("AdminRaid")
	local eggHuntNotice = Remotes:FindFirstChild("EggHuntNotice")
	if ownerAdmin and ownerAdmin:IsA("RemoteFunction") then
		ownerAdmin.OnServerInvoke = function(player, cmd, opts)
			if not isAdmin(player) then
				return { ok = false, reason = "Not authorized" }
			end
			opts = if type(opts) == "table" then opts else {}
			if cmd == "adminevent" then
				if opts.op == "start" then
					if adminRaid and adminRaid:IsA("RemoteEvent") then
						adminRaid:FireAllClients("start", { asHunter = opts.asHunter == true, host = player.UserId }, os.time())
					end
					return { ok = true, active = true }
				elseif opts.op == "cancel" then
					if adminRaid and adminRaid:IsA("RemoteEvent") then
						adminRaid:FireAllClients("cancel", {}, os.time())
					end
					return { ok = true, active = false }
				end
				return { ok = false, reason = "Unknown raid action" }
			elseif cmd == "egghunt" then
				local worldList = {}
				for _, z in ipairs(ZoneConfig.Zones) do
					table.insert(worldList, z.Id)
				end
				if opts.op == "state" then
					return {
						ok = true,
						active = AdminService.EggHunt.active,
						hunt = AdminService.EggHunt,
						worlds = if opts.worlds then worldList else nil,
					}
				elseif opts.op == "start" then
					AdminService.EggHunt = {
						active = true,
						world = opts.world or "Meadow",
						size = opts.size or "Giant",
						visual = opts.visual or "Golden",
						rarity = opts.rarity or "Rare",
						endAt = os.time() + 120,
					}
					if eggHuntNotice and eggHuntNotice:IsA("RemoteEvent") then
						eggHuntNotice:FireAllClients(AdminService.EggHunt)
					end
					return { ok = true, active = true, hunt = AdminService.EggHunt }
				elseif opts.op == "expire" then
					AdminService.EggHunt.active = false
					AdminService.EggHunt.endAt = os.time()
					return { ok = true, active = false, hunt = AdminService.EggHunt }
				end
				return { ok = true, hunt = AdminService.EggHunt }
			end
			return adminRewards(cmd, opts)
		end
	end

	local realmLaunchAdmin = Remotes:FindFirstChild("RealmLaunchAdmin")
	if realmLaunchAdmin and realmLaunchAdmin:IsA("RemoteFunction") then
		realmLaunchAdmin.OnServerInvoke = function(player, action, arg)
			if not isAdmin(player) then
				return { ok = false, reason = "Not authorized" }
			end
			if action == "pause" and type(arg) == "table" and type(arg.on) == "boolean" then
				ReplicatedStorage:SetAttribute("Realm2State", if arg.on then "paused" else "open")
				ReplicatedStorage:SetAttribute("Realm2Open", not arg.on)
			elseif action == "relock" or action == "seal" then
				ReplicatedStorage:SetAttribute("Realm2State", "sealed")
				ReplicatedStorage:SetAttribute("Realm2Open", false)
			elseif action == "check" then
				AdminService.Ping = HttpService:GenerateGUID(false)
			elseif action ~= "status" and action ~= "servers" and action ~= "state" then
				return { ok = false, reason = "Realm II destination is not configured" }
			end
			local state = ReplicatedStorage:GetAttribute("Realm2State")
			local open = ReplicatedStorage:GetAttribute("Realm2Open") == true
			local server = { realm = 1, players = #Players:GetPlayers(), open = open, via = "own", ping = AdminService.Ping }
			return {
				ok = true, state = state, open = open, ping = AdminService.Ping,
				list = { new = { server }, old = 0 },
				s = { state = state, paused = state == "paused", released = open, now = os.time(),
					place = 0, studio = DataService.IsStudio, store = "this server" },
			}
		end
	end

	local feedbackAdmin = Remotes:FindFirstChild("FeedbackAdmin")
	if feedbackAdmin and feedbackAdmin:IsA("RemoteFunction") then
		feedbackAdmin.OnServerInvoke = function(player, action, opts)
			if not isAdmin(player) then
				return { ok = false, reason = "Not authorized" }
			end
			opts = if type(opts) == "table" then opts else {}
			if action == "list" or action == "List" then
				return {
					ok = true,
					items = AdminService.FeedbackItems,
					counts = { all = #AdminService.FeedbackItems, new = #AdminService.FeedbackItems },
				}
			elseif action == "mark" or action == "Mark" then
				for _, item in ipairs(AdminService.FeedbackItems) do
					if item.id == opts.id then
						item.status = opts.status or "read"
					end
				end
				return { ok = true }
			end
			return { ok = false, reason = "Feedback action unavailable" }
		end
	end

	local feedbackRemote = Remotes:FindFirstChild("Feedback")
	if feedbackRemote and feedbackRemote:IsA("RemoteFunction") then
		feedbackRemote.OnServerInvoke = function(player, action, body)
			if action == "Status" then
				return { ok = true, open = true, canSend = true }
			elseif action == "Submit" then
				body = if type(body) == "table" then body else { msg = tostring(body or "") }
				table.insert(AdminService.FeedbackItems, 1, {
					id = HttpService:GenerateGUID(false),
					userId = player.UserId,
					name = player.DisplayName or player.Name,
					cat = tostring(body.cat or "Feedback"):sub(1, 32),
					msg = tostring(body.msg or ""):sub(1, 500),
					status = "new",
					at = os.time(),
				})
				-- Bound in-memory feedback retention (oldest dropped).
				while #AdminService.FeedbackItems > 200 do
					table.remove(AdminService.FeedbackItems)
				end
				return { ok = true, msg = "Thanks for your feedback!" }
			end
			return { ok = true, msg = "Thanks for your feedback!" }
		end
	end
end

return AdminService
