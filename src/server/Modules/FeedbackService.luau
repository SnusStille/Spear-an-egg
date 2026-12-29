-- Session inbox. No player text goes to a DataStore, analytics or logs.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FeedbackConfig"))
local OwnerAuth = require(script.Parent:WaitForChild("OwnerAuth"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local FeedbackService = {}
local items, quotas = {}, {}
local capacity = 200
local quotaDay = 0

local function reject(reason, seconds)
	return { ok = false, reason = reason, wait = seconds }
end

local function send(player, body)
	if type(body) ~= "table" or not Config.Categories[body.cat] then
		return reject("category")
	end
	if type(body.msg) ~= "string" or #body.msg > Config.MaxChars * 4 then
		return reject("long")
	end
	local message = body.msg:match("^%s*(.-)%s*$")
	local length = utf8.len(message)
	if not length or length < Config.MinChars then
		return reject("short")
	end
	if length > Config.MaxChars then
		return reject("long")
	end
	if not message:find("[^%s%p%c]") then
		return reject("words")
	end

	local target
	if body.cat == "Reports" and body.target ~= nil and body.target ~= "" then
		if type(body.target) ~= "string" or #body.target > 32 then
			return reject("target")
		end
		local username = body.target:match("^%s*@?([%w_]+)%s*$")
		if not username or #username > 20 then
			return reject("target")
		end
		local ok, userId = pcall(Players.GetUserIdFromNameAsync, Players, username)
		if not ok or not userId then
			return reject("target_missing")
		end
		if userId == player.UserId then
			return reject("target_self")
		end
		target = { u = userId, n = Players:GetNameFromUserIdAsync(userId) }
	end

	-- SECURITY: fail closed on either filtering call. Never keep raw input.
	local result = TextService:FilterStringAsync(message, player.UserId)
	local filtered = result:GetNonChatStringForBroadcastAsync()
	if type(filtered) ~= "string" or not filtered:find("[^#%s%p%c]") then
		return reject("blocked")
	end
	if Players:GetPlayerByUserId(player.UserId) ~= player then
		return reject("loading")
	end
	for _, item in ipairs(items) do
		if
			item.u == player.UserId
			and item.cat == body.cat
			and item.msg == filtered
			and (item.rt and item.rt.u) == (target and target.u)
		then
			return reject("duplicate")
		end
	end
	local id = HttpService:GenerateGUID(false)
	table.insert(items, 1, {
		id = id,
		u = player.UserId,
		n = player.Name,
		t = os.time(),
		cat = body.cat,
		msg = filtered,
		rt = target,
		st = "new",
		pv = game.PlaceVersion,
		job = game.JobId,
		r = if workspace:GetAttribute("Dimension") == "Corruption" then 2 else 1,
	})
	if #items > capacity then
		table.remove(items)
	end
	return { ok = true, id = id }
end

local function submit(player, action, body)
	local now = os.time()
	local day = math.floor(now / 86400)
	if day ~= quotaDay then
		for id, q in pairs(quotas) do
			q.count = 0
			if not q.busy and q.nextAt <= now then
				quotas[id] = nil
			end
		end
		quotaDay = day
	end
	local q = quotas[player.UserId] or { nextAt = 0, count = 0 }
	local waitTime = math.max(0, q.nextAt - now)
	if action == "Status" then
		return { ok = true, wait = waitTime }
	end
	if action ~= "Submit" then
		return reject("bad")
	end
	if q.busy then
		return reject("busy")
	end
	if waitTime > 0 then
		return reject("cooldown", waitTime)
	end
	if q.count >= Config.DailyLimit then
		return reject("daily")
	end
	quotas[player.UserId] = q
	q.busy = true
	local ok, reply = pcall(send, player, body)
	q.busy = false
	q.nextAt = os.time() + (if ok and reply.ok then Config.Cooldown else 2)
	if not ok then
		return reject("filter")
	end
	if reply.ok then
		q.count += 1
	end
	return reply
end

local function counts()
	local result = { all = { 0, 0 }, r1 = { 0, 0 }, r2 = { 0, 0 }, spam = { 0, 0 }, comp = { 0, 0 }, none = 0 }
	local function add(pair, item)
		pair[2] += 1
		if item.st == "new" then
			pair[1] += 1
		end
	end
	for _, item in ipairs(items) do
		if item.sp then
			add(result.spam, item)
		else
			add(result.all, item)
			add(result["r" .. item.r], item)
		end
	end
	return result
end

local function matches(item, opts)
	local tab = opts.tab or "all"
	if item.sp then
		if tab ~= "spam" then
			return false
		end
	elseif tab ~= "all" and tab ~= "r" .. item.r then
		return false
	end
	if opts.cat and item.cat ~= opts.cat then
		return false
	end
	if opts.st and item.st ~= opts.st then
		return false
	end
	if type(opts.q) ~= "string" or opts.q == "" then
		return true
	end
	local text = table.concat({ item.n, item.u, item.msg, item.id, if item.rt then item.rt.n else "" }, " ")
	return text:lower():find(opts.q:sub(1, 100):lower(), 1, true) ~= nil
end

local function bounded(value, max, fallback)
	if type(value) ~= "number" or value ~= value then
		return fallback
	end
	return math.clamp(math.floor(value), 0, max)
end

local function inbox(player, action, opts)
	-- SECURITY: no message contents or counts are returned before authorization.
	if not OwnerAuth.IsAdmin(player) then
		return reject("Not authorized")
	end
	opts = if type(opts) == "table" then opts else {}
	if action == "View" or action == "ReadAll" then
		local list, found, read = {}, 0, 0
		local start = bounded(opts.from, capacity, 0)
		local size = bounded(opts.n, 60, 30)
		for _, item in ipairs(items) do
			if matches(item, opts) then
				found += 1
				if action == "ReadAll" then
					if item.st == "new" then
						item.st = "read"
						read += 1
					end
				elseif found > start and #list < size then
					table.insert(list, item)
				end
			end
		end
		return { ok = true, loaded = true, items = list, found = found, counts = counts(), n = read }
	elseif action == "SetState" or action == "SetSpam" then
		for _, item in ipairs(items) do
			if item.id == opts.id then
				if action == "SetState" and table.find({ "new", "read", "resolved" }, opts.st) then
					item.st = opts.st
				elseif action == "SetSpam" and type(opts.spam) == "boolean" then
					item.sp = if opts.spam then "marked" else nil
				else
					return reject("Invalid status")
				end
				return { ok = true, item = item, counts = counts() }
			end
		end
		return reject("Message expired")
	elseif action == "Received" then
		return { ok = true, list = {} }
	end
	return reject("Feedback action unavailable")
end

function FeedbackService.Init()
	Remotes:WaitForChild("Feedback").OnServerInvoke = submit
	Remotes:WaitForChild("FeedbackAdmin").OnServerInvoke = inbox
end

return FeedbackService
