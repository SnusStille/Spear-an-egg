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

local function publishLiveState()
	AdminService.Rev += 1
	local ok, encoded = pcall(HttpService.JSONEncode, HttpService, AdminService.State)
	if ok then
		ReplicatedStorage:SetAttribute("LiveEventState", encoded)
	end
	return AdminService.Rev
end

-- EggHuntController reads the "EggHunt" ReplicatedStorage attribute
-- (JSON: State/Id/World/Size/Visual/Rarity). Publish it whenever the
-- admin EggHunt state changes so announcements/showcase actually fire.
local function publishEggHunt()
	local hunt = AdminService.EggHunt
	if hunt.active and hunt.endAt and hunt.endAt > 0 and os.time() >= hunt.endAt then
		hunt.active = false
	end
	if type(hunt.Id) ~= "string" or hunt.Id == "" then
		hunt.Id = HttpService:GenerateGUID(false)
	end
	hunt.State = if hunt.active then "Active" else "Expired"
	local payload = {
		State = hunt.State,
		Id = hunt.Id,
		World = hunt.world,
		Size = hunt.size,
		Visual = hunt.visual,
		Rarity = hunt.rarity,
		ExpiresIn = math.max(0, (tonumber(hunt.endAt) or 0) - os.time()),
		NextIn = 0,
		Participants = 0,
	}
	local ok, encoded = pcall(HttpService.JSONEncode, HttpService, payload)
	if ok then
		ReplicatedStorage:SetAttribute("EggHunt", encoded)
	end
	return payload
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
				here = true,
			},
		},
	}
end

function AdminService.Init()
	publishLiveState()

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
				AdminService.State.preset = preset
				AdminService.State.startAt = now
				AdminService.State.endAt = now + mins * 60
				AdminService.State.stoppedAt = nil
				AdminService.State.phase = tonumber(opts.phase)
				AdminService.State.phaseAt = now
				recordCmd(opts)
				local rev = publishLiveState()
				if liveEventNotice and liveEventNotice:IsA("RemoteEvent") then
					liveEventNotice:FireAllClients("start", { preset = preset, minutes = mins })
				end
				return okResp(rev)
			elseif cmd == "stop" then
				AdminService.State.stoppedAt = now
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
				local mins = math.clamp(tonumber(opts.minutes) or 15, 1, LiveEventConfig.MaxBoostMinutes or 240)
				AdminService.State.boosts = {
					Luck = math.clamp(tonumber(opts.luck or opts.Luck) or 1, 1, LiveEventConfig.Caps.Luck or 14000),
					Money = math.clamp(tonumber(opts.money or opts.Money) or 1, 1, LiveEventConfig.Caps.Money or 4),
					XP = math.clamp(tonumber(opts.xp or opts.XP) or 1, 1, LiveEventConfig.Caps.XP or 4),
					fromAt = now,
					untilAt = now + mins * 60,
				}
				recordCmd(opts)
				local rev = publishLiveState()
				if liveEventNotice and liveEventNotice:IsA("RemoteEvent") then
					liveEventNotice:FireAllClients("boosts", AdminService.State.boosts)
				end
				return okResp(rev)
			elseif cmd == "snow" then
				if opts.op == "start" then
					AdminService.State.snow = { startAt = now, endAt = now + 900, active = true }
				else
					AdminService.State.snow = nil
				end
				recordCmd(opts)
				local rev = publishLiveState()
				if liveEventNotice and liveEventNotice:IsA("RemoteEvent") then
					liveEventNotice:FireAllClients("snow", { active = opts.op == "start" })
				end
				return okResp(rev)
			elseif cmd == "egg" then
				if opts.op == "start" then
					local st = EventsAndWorldService.SpawnGiantEgg(opts.world)
					AdminService.State.egg = { at = now, id = st.id, world = st.worldId, off = false }
				elseif opts.op == "disable" then
					AdminService.State.egg = { at = now, off = true }
				elseif opts.op == "enable" then
					AdminService.State.egg = { at = now, off = false }
				end
				recordCmd(opts)
				local rev = publishLiveState()
				return okResp(rev)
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
				if text ~= "" then
					local entry = {
						id = HttpService:GenerateGUID(false),
						text = text,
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

			return { ok = false, reason = "unsupported" }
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
				return { ok = true }
			elseif cmd == "egghunt" then
				local worldList = {}
				for _, z in ipairs(ZoneConfig.Zones) do
					table.insert(worldList, z.Id)
				end
				if opts.op == "state" then
					publishEggHunt()
					return {
						ok = true,
						active = AdminService.EggHunt.active,
						hunt = AdminService.EggHunt,
						worlds = if opts.worlds then worldList else nil,
					}
				elseif opts.op == "start" then
					AdminService.EggHunt = {
						active = true,
						Id = HttpService:GenerateGUID(false),
						world = opts.world or "Meadow",
						size = opts.size or "Giant",
						visual = opts.visual or "Golden",
						rarity = opts.rarity or "Rare",
						endAt = os.time() + 120,
					}
					publishEggHunt()
					if eggHuntNotice and eggHuntNotice:IsA("RemoteEvent") then
						eggHuntNotice:FireAllClients(AdminService.EggHunt)
					end
					return { ok = true, active = true, hunt = AdminService.EggHunt }
				elseif opts.op == "expire" then
					AdminService.EggHunt.active = false
					AdminService.EggHunt.endAt = os.time()
					publishEggHunt()
					return { ok = true, active = false, hunt = AdminService.EggHunt }
				end
				return { ok = true, hunt = AdminService.EggHunt }
			end
			-- Player gift/kick/ban tooling is not implemented server-side.
			-- Never report success for a command we did not execute.
			return { ok = false, reason = "unsupported" }
		end
	end

	local realmLaunchAdmin = Remotes:FindFirstChild("RealmLaunchAdmin")
	if realmLaunchAdmin and realmLaunchAdmin:IsA("RemoteFunction") then
		-- Only per-server Realm II state changes exist in this build. The
		-- panel's cross-server launch wizard (check/trip/arm/launch/...)
		-- has no server registry behind it, so it reports unsupported
		-- instead of pretending to coordinate every server.
		realmLaunchAdmin.OnServerInvoke = function(player, action, arg)
			if not isAdmin(player) then
				return { ok = false, reason = "Not authorized" }
			end
			local function setState(state)
				ReplicatedStorage:SetAttribute("Realm2State", state)
				ReplicatedStorage:SetAttribute("Realm2Open", state == "open")
			end
			local handled = true
			if action == "set" or action == "state" then
				local wanted = arg
				if type(wanted) == "table" then
					wanted = wanted.state or wanted.value
				end
				if wanted == "open" or wanted == "paused" or wanted == "sealed" then
					setState(wanted)
				end
			elseif action == "open" then
				setState("open")
			elseif action == "pause" then
				local on = true
				if type(arg) == "table" and arg.on == false then
					on = false
				end
				setState(if on then "paused" else "open")
			elseif action == "seal" then
				setState("sealed")
			else
				handled = false
			end
			if not handled then
				return { ok = false, reason = "unsupported" }
			end
			local state = ReplicatedStorage:GetAttribute("Realm2State")
			local open = ReplicatedStorage:GetAttribute("Realm2Open") == true
			return {
				ok = true,
				state = state,
				open = open,
				s = { paused = state == "paused", released = open, open = open, test = false },
			}
		end
	end

	local feedbackAdmin = Remotes:FindFirstChild("FeedbackAdmin")
	if feedbackAdmin and feedbackAdmin:IsA("RemoteFunction") then
		-- The panel expects normalized items ({id,n,t,st,cat,msg,r,re,sp})
		-- and per-tab counts as {new,total} pairs. Stored items use
		-- {id,name,cat,msg,status,at}; translate at the boundary.
		local function normalize(item)
			return {
				id = item.id,
				n = item.name or tostring(item.userId or "?"),
				userId = item.userId,
				t = tonumber(item.t) or tonumber(item.at) or 0,
				at = tonumber(item.at) or tonumber(item.t) or 0,
				st = item.st or item.status or "new",
				status = item.st or item.status or "new",
				cat = item.cat or "Feedback",
				msg = item.msg or "",
				r = tonumber(item.r) or 1,
				re = item.re,
				sp = item.sp,
			}
		end
		local function counts()
			local c = {
				all = { 0, 0 },
				r1 = { 0, 0 },
				r2 = { 0, 0 },
				comp = { 0, 0 },
				spam = { 0, 0 },
				none = 0,
			}
			for _, item in ipairs(AdminService.FeedbackItems) do
				local n = normalize(item)
				local isNew = n.st == "new" and 1 or 0
				if n.sp then
					c.spam[1] += isNew
					c.spam[2] += 1
				else
					c.all[1] += isNew
					c.all[2] += 1
					local tab = if n.r == 2 then c.r2 else c.r1
					tab[1] += isNew
					tab[2] += 1
				end
				if n.re then
					c.comp[1] += isNew
					c.comp[2] += 1
				end
			end
			return c
		end
		local function matches(item, opts, forReadAll)
			local n = normalize(item)
			local tab = opts.tab
			if tab == "spam" then
				if not n.sp then return false end
			elseif tab == "r1" then
				if n.sp or n.r ~= 1 then return false end
			elseif tab == "r2" then
				if n.sp or n.r ~= 2 then return false end
			elseif tab == "comp" then
				if not n.re then return false end
			elseif not n.sp then
				-- "all" and unspecified tabs exclude filtered spam.
			else
				return false
			end
			if opts.cat and n.cat ~= opts.cat then return false end
			if not forReadAll and opts.st and n.st ~= opts.st then return false end
			if opts.q and opts.q ~= "" then
				local q = string.lower(tostring(opts.q))
				local hay = string.lower((n.msg or "") .. " " .. (n.n or "") .. " " .. tostring(n.userId or ""))
				if not string.find(hay, q, 1, true) then return false end
			end
			return true
		end
		local function view(opts)
			local filtered = {}
			for _, item in ipairs(AdminService.FeedbackItems) do
				if matches(item, opts, false) then
					table.insert(filtered, normalize(item))
				end
			end
			table.sort(filtered, function(a, b)
				return (a.t or 0) > (b.t or 0)
			end)
			local from = math.max(0, math.floor(tonumber(opts.from) or 0))
			local n = math.floor(tonumber(opts.n) or 30)
			local slice = {}
			if n > 0 then
				for i = from + 1, math.min(#filtered, from + n) do
					table.insert(slice, filtered[i])
				end
			end
			return { ok = true, items = slice, found = #filtered, counts = counts(), loaded = true, loading = false }
		end
		local function findItem(id)
			for _, item in ipairs(AdminService.FeedbackItems) do
				if item.id == id then return item end
			end
			return nil
		end
		feedbackAdmin.OnServerInvoke = function(player, action, opts)
			if not isAdmin(player) then
				return { ok = false, reason = "Not authorized" }
			end
			opts = if type(opts) == "table" then opts else {}
			if action == "View" or action == "list" or action == "List" then
				return view(opts)
			elseif action == "Received" then
				local received = {}
				for _, item in ipairs(AdminService.FeedbackItems) do
					local n = normalize(item)
					if n.re then
						table.insert(received, n)
					end
				end
				return { ok = true, items = received, found = #received, counts = counts(), loaded = true }
			elseif action == "ReadAll" then
				local n = 0
				for _, item in ipairs(AdminService.FeedbackItems) do
					local norm = normalize(item)
					if norm.st == "new" and matches(item, opts, true) then
						item.status = "read"
						item.st = "read"
						n += 1
					end
				end
				return { ok = true, n = n, counts = counts() }
			elseif action == "SetState" or action == "mark" or action == "Mark" then
				local item = findItem(opts.id)
				if not item then return { ok = false, reason = "Not found" } end
				local st = opts.st or opts.status or "read"
				item.status = st
				item.st = st
				return { ok = true, item = normalize(item), counts = counts() }
			elseif action == "SetSpam" then
				local item = findItem(opts.id)
				if not item then return { ok = false, reason = "Not found" } end
				item.sp = if opts.spam == true then true else nil
				return { ok = true, item = normalize(item), counts = counts() }
			end
			-- Replies are not delivered to players in this build; report
			-- that honestly instead of a false success.
			return { ok = false, reason = "unsupported" }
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
				st = "new",
				at = os.time(),
				t = os.time(),
				r = 1,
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
