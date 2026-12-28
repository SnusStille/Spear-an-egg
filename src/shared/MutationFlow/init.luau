local AssetService = game:GetService("AssetService")
local RunService = game:GetService("RunService")

local MutationFlow = {}

MutationFlow.saWriteBlocked = true
MutationFlow.RES = 512
MutationFlow.FRAMES = 32
MutationFlow.FPS = 12
MutationFlow.RES_FALLBACK = 256
MutationFlow.FRAMES_FALLBACK = 48
MutationFlow.FPS_FALLBACK = 16
MutationFlow.BUDGET = 0.006
MutationFlow.MAX_ACTIVE = 2
MutationFlow.FRAMES_SA = 32
MutationFlow.FPS_SA = 14

local readu8, writeu8 = buffer.readu8, buffer.writeu8
local floor, sin, cos, exp = math.floor, math.sin, math.cos, math.exp

local list = {}
for i = 0, 95 do
	local angle = 2 * math.pi * i / 96
	local cos2 = cos(angle)
	local sin2 = sin(angle)
	list[i] = {
		cos2 * 0.787 + 0.213 - sin2 * 0.213, 0.715 - cos2 * 0.715 - sin2 * 0.715, 0.072 - cos2 * 0.072 + sin2 * 0.928,
		0.213 - cos2 * 0.213 + sin2 * 0.143, cos2 * 0.285 + 0.715 + sin2 * 0.14, 0.072 - cos2 * 0.072 - sin2 * 0.283,
		0.213 - cos2 * 0.213 - sin2 * 0.787, 0.715 - cos2 * 0.715 + sin2 * 0.715, cos2 * 0.928 + 0.072 + sin2 * 0.072,
	}
end
local function clamp8(p: number): number
	return if p < 0 then 0 elseif p > 255 then 255 else p
end
local function hash(a: number, b: number): number
	local v = sin(a * 12.9898 + b * 78.233) * 43758.5453
	return v - floor(v)
end

local looks = {}

function looks.Rainbow(buf, buf2, start, p: number, p2, data)
	local hh, ss, vv = data.hh, data.ss, data.vv
	local v = p2 * 6
	for i = start, p - 1 do
		local offset = i * 4
		local v2 = readu8(ss, i) / 255
		local byte = readu8(vv, i)
		if v2 < 0.08 then
			writeu8(buf2, offset, (readu8(buf, offset)))
			writeu8(buf2, offset + 1, (readu8(buf, offset + 1)))
			writeu8(buf2, offset + 2, (readu8(buf, offset + 2)))
		else
			local remainder = (readu8(hh, i) / 256 * 6 + v) % 6
			local rounded = floor(remainder)
			local difference = remainder - rounded
			local product = byte * (1 - v2)
			local product2 = byte * (1 - v2 * difference)
			local product3 = byte * (1 - v2 * (1 - difference))
			local value, value2, value3

			if rounded == 0 then
				value = byte
				value2 = product3
				value3 = product
			elseif rounded == 1 then
				value = product2
				value2 = byte
				value3 = product
			elseif rounded == 2 then
				value = product
				value2 = byte
				value3 = product3
			elseif rounded == 3 then
				value = product
				value2 = product2
				value3 = byte
			elseif rounded == 4 then
				value = product3
				value2 = product
				value3 = byte
			else
				value = byte
				value2 = product
				value3 = product2
			end
			writeu8(buf2, offset, value)
			writeu8(buf2, offset + 1, value2)
			writeu8(buf2, offset + 2, value3)
		end
		writeu8(buf2, offset + 3, 255)
	end
end

local function perFrame(p, tp: number, callback)
	if p._tp ~= tp then
		p._tp = tp
		callback(p, tp)
	end
end

function looks.Astral(buf, buf2, start, p: number, tp, data)
	local w, h, l = data.w, data.h, data.l
	perFrame(data, tp, function(state, p)
		local qt = state._qt or {}
		local tw = state._tw or {}
		state._qt = qt
		state._tw = tw
		for i = 0, 255 do
			qt[i] = floor(sin(2 * math.pi * (p + i / 255 * 1.3)) * 0.07 * 96) % 96
			local sin2 = sin(2 * math.pi * (2 * p + i / 255))
			tw[i] = if sin2 > 0 then sin2 * sin2 * sin2 else 0
		end
	end)
	local qt, tw = data._qt, data._tw
	for i = start, p - 1 do
		local offset = i * 4
		local item = list[qt[readu8(w, i)]]
		local byte = readu8(buf, offset)
		local byte2 = readu8(buf, offset + 1)
		local byte3 = readu8(buf, offset + 2)
		local sum = byte * item[1] + byte2 * item[2] + byte3 * item[3]
		local sum2 = byte * item[4] + byte2 * item[5] + byte3 * item[6]
		local sum3 = byte * item[7] + byte2 * item[8] + byte3 * item[9]
		local v = readu8(l, i) / 255
		if v > 0.55 then
			local entry = tw[readu8(h, i)]
			local v2 = 1 + 0.9 * entry * (v - 0.55) / 0.45
			sum = sum * v2 + 40 * entry
			sum2 = sum2 * v2 + 40 * entry
			sum3 = sum3 * v2 + 50 * entry
		end
		writeu8(buf2, offset, clamp8(sum))
		writeu8(buf2, offset + 1, clamp8(sum2))
		writeu8(buf2, offset + 2, clamp8(sum3))
		writeu8(buf2, offset + 3, 255)
	end
end
looks.Universe = looks.Astral

function looks.Void(buf, buf2, start, p: number, tp, state)
	local w, l = state.w, state.l
	if not state._mask then
		local mask = {}
		for i = 0, 255 do
			local fraction = i / 255
			mask[i] = if fraction > 0.18 then math.min(1, (fraction - 0.18) / 0.3) else 0
		end
		state._mask = mask
	end
	perFrame(state, tp, function(p, p2)
		local wt = p._wt or {}
		p._wt = wt
		for i = 0, 255 do
			local sin2 = sin(2 * math.pi * (i * 2 / 255 - p2))
			wt[i] = if sin2 > 0 then sin2 * sin2 * sin2 else 0
		end
	end)
	local mask, wt = state._mask, state._wt
	for i = start, p - 1 do
		local offset = i * 4
		local byte = readu8(buf, offset)
		local byte2 = readu8(buf, offset + 1)
		local byte3 = readu8(buf, offset + 2)
		local product = mask[readu8(l, i)] * wt[readu8(w, i)]
		if product > 0 then
			byte += (200 - byte * 0.2) * 0.55 * product
			byte2 += (110 - byte2 * 0.2) * 0.45 * product
			byte3 += (255 - byte3 * 0.1) * 0.6 * product
		end
		writeu8(buf2, offset, clamp8(byte))
		writeu8(buf2, offset + 1, clamp8(byte2))
		writeu8(buf2, offset + 2, clamp8(byte3))
		writeu8(buf2, offset + 3, 255)
	end
end

local function band(p: number, p2: number, p3: number): number
	local v = (p - p2) % 1
	if v > 0.5 then v -= 1 end
	return (exp(-(v * v) / (p3 * p3)))
end
function looks.Golden(buf, buf2, start, p: number, tp, p2)
	local w = p2.w
	perFrame(p2, tp, function(p, p3)
		local kg = p._kg or {}
		p._kg = kg
		for i = 0, 255 do
			local fraction = i / 255
			local v = (fraction * 1.5 - p3) % 1
			if v > 0.5 then v -= 1 end
			local v2 = exp(-(v * v) / 0.004900000000000001) * 0.55
			local v3 = (fraction * 1.5 - (p3 + 0.5)) % 1
			if v3 > 0.5 then v3 -= 1 end
			local sum = v2 + exp(-(v3 * v3) / 0.0025000000000000005) * 0.3

			kg[i] = sum
		end
	end)
	local kg = p2._kg
	for i = start, p - 1 do
		local offset = i * 4
		local entry = kg[readu8(w, i)]
		local byte = readu8(buf, offset)
		local byte2 = readu8(buf, offset + 1)
		local byte3 = readu8(buf, offset + 2)
		writeu8(buf2, offset, clamp8(byte + (255 - byte) * entry))
		writeu8(buf2, offset + 1, clamp8(byte2 + (242 - byte2) * entry))
		writeu8(buf2, offset + 2, clamp8(byte3 + (190 - byte3) * entry * 0.8))
		writeu8(buf2, offset + 3, 255)
	end
end
function looks.Chrome(buf, buf2, start, p: number, tp, data)
	local w = data.w
	perFrame(data, tp, function(state, p)
		local kc = state._kc or {}
		local rc = state._rc or {}
		local gc = state._gc or {}
		local bc = state._bc or {}
		state._kc = kc
		state._rc = rc
		state._gc = gc
		state._bc = bc
		for i = 0, 255 do
			local fraction = i / 255
			local v = (fraction * 1.4 - p) % 1
			if v > 0.5 then v -= 1 end
			local v2 = exp(-(v * v) / 0.0081) * 0.42
			local v3 = (fraction * 1.4 - (p + 0.45)) % 1
			if v3 > 0.5 then v3 -= 1 end
			local sum = v2 + exp(-(v3 * v3) / 0.0036) * 0.25

			kc[i] = sum
			local remainder = (fraction * 2 + p) % 1
			rc[i] = (cos(2 * math.pi * remainder) * 0.5 + 0.5) * 55 + 200
			gc[i] = (cos(2 * math.pi * (remainder - 0.33)) * 0.5 + 0.5) * 55 + 200
			bc[i] = (cos(2 * math.pi * (remainder - 0.67)) * 0.5 + 0.5) * 40 + 215
		end
	end)
	local kc, rc, gc, bc = data._kc, data._rc, data._gc, data._bc
	for i = start, p - 1 do
		local offset = i * 4
		local byte = readu8(w, i)
		local entry = kc[byte]
		local byte2 = readu8(buf, offset)
		local byte3 = readu8(buf, offset + 1)
		local byte4 = readu8(buf, offset + 2)
		writeu8(buf2, offset, clamp8(byte2 + (rc[byte] - byte2) * entry))
		writeu8(buf2, offset + 1, clamp8(byte3 + (gc[byte] - byte3) * entry))
		writeu8(buf2, offset + 2, clamp8(byte4 + (bc[byte] - byte4) * entry))
		writeu8(buf2, offset + 3, 255)
	end
end

function MutationFlow.Supports(key: string?): boolean
	return key ~= nil and looks[key] ~= nil
end

local function prepare(p: string, x: number?, flag: boolean?)
	local success, result = pcall(function()
		return AssetService:CreateEditableImageAsync(Content.fromUri(p))
	end)
	if not success or not result then return nil end
	local size = result.Size
	if flag and x and size.X ~= x then
		result:Destroy()
		return nil
	end
	local pixelsBuffer = result:ReadPixelsBuffer(Vector2.zero, size)
	result:Destroy()
	local r = math.min(x or MutationFlow.RES, size.X)
	local ratio = size.X / r
	local size2 = r * r
	local buf = buffer.create(size2 * 4)
	local buf2 = buffer.create(size2)
	local buf3 = buffer.create(size2)
	local buf4 = buffer.create(size2)
	local buf5 = buffer.create(size2)
	local buf6 = buffer.create(size2)
	local buf7 = buffer.create(size2)
	local lastTime = os.clock()
	for i = 0, r - 1 do
		if os.clock() - lastTime > MutationFlow.BUDGET then
			task.wait()
			lastTime = os.clock()
		end
		local rounded = floor(i * ratio)
		for j = 0, r - 1 do
			local offset = (rounded * size.X + floor(j * ratio)) * 4
			local offset2 = (i * r + j) * 4
			local value = readu8(pixelsBuffer, offset)
			local value2 = readu8(pixelsBuffer, offset + 1)
			local value3 = readu8(pixelsBuffer, offset + 2)
			writeu8(buf, offset2, value)
			writeu8(buf, offset2 + 1, value2)
			writeu8(buf, offset2 + 2, value3)
			writeu8(buf, offset2 + 3, 255)
			local offset3 = i * r + j
			local remainder = (
				(j + i) / (r * 2)
				+ sin(i / r * (2 * math.pi) * 2) * 0.06
				+ sin(j / r * (2 * math.pi) * 3) * 0.06
			)
				% 1
			writeu8(buf2, offset3, (floor(remainder * 255)))
			writeu8(buf3, offset3, (floor(hash(j, i) * 255)))
			local value4 = math.max(value, value2, value3)
			local min = math.min(value, value2, value3)
			writeu8(buf4, offset3, value4)
			local difference = value4 - min
			local v = 0
			if difference > 0 then
				if value4 == value then
					v = (value2 - value3) / difference % 6
				elseif value4 == value2 then
					v = (value3 - value) / difference + 2
				else
					v = (value - value2) / difference + 4
				end
			end
			writeu8(buf5, offset3, floor(v / 6 * 256) % 256)
			writeu8(buf6, offset3, if value4 > 0 then floor(difference / value4 * 255) else 0)
			writeu8(buf7, offset3, value4)
		end
	end
	return { src = buf, n = size2, R = r, meta = { w = buf2, h = buf3, l = buf4, hh = buf5, ss = buf6, vv = buf7 } }
end

local CollectionService = game:GetService("CollectionService")
MutationFlow.RELEASE_AFTER = 20
MutationFlow.MAX_SETS = 2
MutationFlow.FLOW_TAG = "MutFlowFrame"
MutationFlow.VIS_CHECK = 0.25

local sets = {}
local count = 0
local function setCount()
	local count = 0
	for _ in pairs(sets) do
		count += 1
	end
	return count
end

local function restoreHolders(mutFlowKey: string)
	for _, surfaceAppearance in ipairs(CollectionService:GetTagged(MutationFlow.FLOW_TAG)) do
		if
			surfaceAppearance:GetAttribute("MutFlowOverlay")
			and surfaceAppearance:GetAttribute("MutFlowKey") == mutFlowKey
		then
			surfaceAppearance:Destroy()
		elseif surfaceAppearance:GetAttribute("MutFlowKey") == mutFlowKey then
			local mutFlowStatic = surfaceAppearance:GetAttribute("MutFlowStatic")
			local key = surfaceAppearance:IsA("SurfaceAppearance") and "ColorMapContent" or "TextureContent"
			if type(mutFlowStatic) == "string" then
				pcall(function() surfaceAppearance[key] = Content.fromUri(mutFlowStatic) end)
			end
			surfaceAppearance:SetAttribute("MutFlowKey", nil)
			surfaceAppearance:SetAttribute("MutFlowStatic", nil)
			CollectionService:RemoveTag(surfaceAppearance, MutationFlow.FLOW_TAG)
		end
	end
end
local v = 0
local function destroySet(mutFlowKey: string, set)
	if set.bytes then
		v = math.max(0, v - set.bytes)
		set.bytes = nil
		script:SetAttribute("Dbg_MemMB", math.floor(v / 1048576 + 0.5))
	end
	if sets[mutFlowKey] == set then
		sets[mutFlowKey] = nil
		script:SetAttribute("Dbg_Sets", setCount())
	end
	restoreHolders(mutFlowKey)
	for _, frame in ipairs(set.frames) do
		frame:Destroy()
	end
	table.clear(set.frames)
end
MutationFlow.PREWARM_HOLD = 90
local function release(mutFlowKey: string, set)
	local gen = set.gen
	task.delay(
		if set.prewarm and set.users <= 0 and not set.used then MutationFlow.PREWARM_HOLD else MutationFlow.RELEASE_AFTER,
		function()
			if sets[mutFlowKey] == set and set.users <= 0 and set.gen == gen then
				destroySet(mutFlowKey, set)
			end
		end
	)
end

local function makeRoom()
	while setCount() >= MutationFlow.MAX_SETS do
		local foundKey, foundSet
		for k, set in pairs(sets) do
			if set.users <= 0 and set.ready and (not foundSet or set.born < foundSet.born) then
				foundKey = k
				foundSet = set
			end
		end
		if not foundKey or not foundSet then return end
		destroySet(foundKey, foundSet)
	end
end

local function buildFrames(set, look, data, p: number): boolean
	local buf = buffer.create(data.n * 4)
	local vector2 = Vector2.new(data.R, data.R)
	local lastTime = os.clock()
	for i = 0, p - 1 do
		local success, result = pcall(function()
			return AssetService:CreateEditableImage({ Size = vector2 })
		end)
		if not success or not result then
			script:SetAttribute("Dbg_Last", "image create failed " .. data.R .. "px: " .. tostring(result))
			for _, frame in ipairs(set.frames) do
				frame:Destroy()
			end
			table.clear(set.frames)
			return false
		end

		for j = 0, data.n - 1, 8192 do
			look(data.src, buf, j, math.min(data.n, j + 8192), i / p, data.meta)
			if os.clock() - lastTime > MutationFlow.BUDGET then
				task.wait()
				lastTime = os.clock()
			end
		end
		result:WritePixelsBuffer(Vector2.zero, vector2, buf)
		set.frames[i + 1] = result
	end
	return true
end

local Players = game:GetService("Players")
MutationFlow.PARALLEL = true
MutationFlow.WORKERS = 4
MutationFlow.CHUNK = 32768
MutationFlow.WORKER_BUDGET = 0.005

local pool
local function getPool()
	if pool ~= nil then return pool or nil end
	pool = false
	local success = pcall(function()
		local localPlayer = Players.LocalPlayer
		local playerScripts = localPlayer and localPlayer:FindFirstChildOfClass("PlayerScripts")
		local flowWorker = script:FindFirstChild("FlowWorker")
		if not playerScripts or not flowWorker then return end
		local mutFlowWorkers = Instance.new("Folder")
		mutFlowWorkers.Name = "MutFlowWorkers"
		local reply = Instance.new("BindableEvent")
		reply.Name = "Reply"
		reply.Parent = mutFlowWorkers
		local state = { actors = {}, reply = reply, ready = 0 }
		reply.Event:Connect(function(kind)
			if kind == "ready" then state.ready += 1 end
		end)
		for i = 1, MutationFlow.WORKERS do
			local actor = Instance.new("Actor")
			actor.Name = "W" .. i
			local flowWorkerClone = flowWorker:Clone()
			flowWorkerClone.Parent = actor
			actor.Parent = mutFlowWorkers
			flowWorkerClone.Enabled = true
			table.insert(state.actors, actor)
		end
		mutFlowWorkers.Parent = playerScripts
		pool = state
	end)
	if not success then pool = false end
	return pool or nil
end
local count2 = 0
local function buildParallel(set, key: string, data, p: number): boolean
	local pool = getPool()
	if not pool then return false end
	local startTime = os.clock()
	while pool.ready < #pool.actors and os.clock() - startTime < 3 do
		task.wait()
	end
	if pool.ready < 1 then return false end
	count2 += 1
	local text = "j" .. count2
	local actors = {}
	for i, actor in ipairs(pool.actors) do
		if i <= pool.ready then table.insert(actors, actor) end
	end
	for _, actor in ipairs(actors) do
		actor:SendMessage("Load", text, key, data.src, data.meta, data.n)
	end
	local list = {}
	local done = false
	local count = 0
	local eventConnection = pool.reply.Event:Connect(function(p, p2, p3)
		if p ~= text then return end
		if p3 == nil then
			done = true
		else
			table.insert(list, { p2, p3 })
		end
	end)
	for i = 0, p - 1 do
		actors[i % #actors + 1]:SendMessage("Frame", text, i, i / p, MutationFlow.CHUNK, MutationFlow.WORKER_BUDGET)
	end
	local vector2 = Vector2.new(data.R, data.R)
	local frames = set.frames
	local startTime2 = os.clock()
	while count < p and not done do
		while #list > 0 and not done do
			local v = table.remove(list)
			local success, result = pcall(function()
				return AssetService:CreateEditableImage({ Size = vector2 })
			end)
			if not success or not result then
				script:SetAttribute("Dbg_Last", "image create failed " .. data.R .. "px: " .. tostring(result))
				done = true
				break
			end
			result:WritePixelsBuffer(Vector2.zero, vector2, v[2])
			frames[v[1] + 1] = result
			count += 1
		end
		if os.clock() - startTime2 > 15 then done = true end
		if count < p and not done then task.wait() end
	end
	eventConnection:Disconnect()
	for _, actor in ipairs(actors) do
		actor:SendMessage("Drop", text)
	end
	if done then
		for _, frame in pairs(frames) do
			frame:Destroy()
		end
		table.clear(frames)
		return false
	end
	return true
end

MutationFlow.MEM_BUDGET_MB = 48
local function bytesFor(r: number, p: number): number
	return r * r * 4 * p
end
local function reserve(bytes: number, set): boolean
	local v2 = MutationFlow.MEM_BUDGET_MB * 1048576
	while v2 < v + bytes do
		local foundKey, foundSet
		for k, set2 in pairs(sets) do
			if set2 ~= set and set2.users <= 0 and set2.ready and (not foundSet or set2.born < foundSet.born) then
				foundKey = k
				foundSet = set2
			end
		end
		if not foundKey or not foundSet then return false end
		destroySet(foundKey, foundSet)
	end
	v += bytes
	script:SetAttribute("Dbg_MemMB", math.floor(v / 1048576 + 0.5))
	return true
end
local function unreserve(bytes: number)
	v = math.max(0, v - bytes)
	script:SetAttribute("Dbg_MemMB", math.floor(v / 1048576 + 0.5))
end
function MutationFlow._memUsed()
	return v
end

MutationFlow.Reserve = reserve
MutationFlow.Unreserve = unreserve

local function getSet(key: string, p: string, isSA: boolean)
	local look = looks[key]
	if not look then return nil end
	local key2 = key .. "|" .. p
	local set = sets[key2]
	if set then return set end
	local set2 = {
		frames = {},
		ready = false,
		failed = false,
		users = 0,
		gen = 0,
		isSA = isSA,
		fps = MutationFlow.FPS,
		key = key2,
		born = os.clock(),
	}
	sets[key2] = set2
	script:SetAttribute("Dbg_Sets", setCount())
	task.defer(function()
		while count > 0 do
			task.wait(0.1)
		end

		if set2.users <= 0 and not set2.prewarm then
			set2.failed = true
			if sets[key2] == set2 then
				sets[key2] = nil
				script:SetAttribute("Dbg_Sets", setCount())
			end
			return
		end
		count += 1
		local startTime = os.clock()
		local function fail(dbg_Last: string?)
			set2.failed = true
			if dbg_Last then script:SetAttribute("Dbg_Last", dbg_Last) end
			if sets[key2] == set2 then
				sets[key2] = nil
				script:SetAttribute("Dbg_Sets", setCount())
			end
			count -= 1
		end
		local res = if isSA then 512 else MutationFlow.RES
		local result = prepare(p, res, isSA)
		if not result then return fail("prepare failed " .. key) end
		local v = if isSA then MutationFlow.FRAMES_SA else MutationFlow.FRAMES
		local fps = if isSA then MutationFlow.FPS_SA else MutationFlow.FPS
		local v2 = false
		local bytes = bytesFor(result.R, v)
		if reserve(bytes, set2) then
			v2 = not isSA and MutationFlow.PARALLEL and buildParallel(set2, key, result, v)
			v2 = v2 or buildFrames(set2, look, result, v)
			if not v2 then
				unreserve(bytes)
			end
		end

		if not v2 and not isSA and result.R > MutationFlow.RES_FALLBACK then
			result = prepare(p, MutationFlow.RES_FALLBACK)
			v = MutationFlow.FRAMES_FALLBACK
			fps = MutationFlow.FPS_FALLBACK
			bytes = if result then bytesFor(result.R, v) else 0
			if result and reserve(bytes, set2) then
				v2 = buildFrames(set2, look, result, v)
				if not v2 then
					unreserve(bytes)
				end
			end
		end

		if not v2 or not result then
			return fail(if result then "no frame memory " .. key else nil)
		end
		local set, set3, set4, r = set2, set2, set2, result.R
		set.fps = fps
		set3.R = r
		set4.bytes = bytes
		set2.ready = true
		count -= 1
		script:SetAttribute(
			"Dbg_Last",
			string.format("built %s %dpx x%d in %.1fs", key, result.R, v, os.clock() - startTime)
		)
		if set2.users <= 0 then
			release(key2, set2)
		end
	end)
	return set2
end

function MutationFlow.Prewarm(key: string, p: string, flag: boolean)
	if flag and MutationFlow.saWriteBlocked then return end
	if not looks[key] then return end
	local text = key .. "|" .. p
	local set = sets[text]
	if set then
		set.gen += 1
		set.prewarm = true
		set.used = nil
		if set.ready and set.users <= 0 then
			release(text, set)
		end

		return
	end
	local set2 = getSet(key, p, flag == true)
	if set2 then set2.prewarm = true end
end

local function visible(part): boolean
	local part2 = if part:IsA("BasePart") then part else part.Parent
	if not part2 or not part2:IsA("BasePart") then return true end
	local viewportFrame = part2:FindFirstAncestorWhichIsA("ViewportFrame")
	if viewportFrame then
		local guiObject = viewportFrame
		while guiObject and guiObject:IsA("GuiObject") do
			if not guiObject.Visible then return false end
			guiObject = guiObject.Parent
		end
		local layerCollector = viewportFrame:FindFirstAncestorWhichIsA("LayerCollector")
		return layerCollector == nil or layerCollector.Enabled ~= false
	end
	if not part2:IsDescendantOf(workspace) then return false end
	local currentCamera = workspace.CurrentCamera
	if not currentCamera then return true end
	local viewportPoint, onScreen = currentCamera:WorldToViewportPoint(part2.Position)
	if onScreen then return true end

	if viewportPoint.Z <= 0 then return false end
	local viewportSize = currentCamera.ViewportSize
	local product = math.max(part2.Size.X, part2.Size.Y, part2.Size.Z) / math.max(viewportPoint.Z, 1) * viewportSize.Y
	return viewportPoint.X > -product
		and viewportPoint.X < viewportSize.X + product
		and viewportPoint.Y > -product
		and viewportPoint.Y < viewportSize.Y + product
end

local dbg_Active = 0

MutationFlow.CROSSFADE = true
MutationFlow.LOOP_SECONDS = 6
local function makeOverlay(part0, mutFlowKey: string, mutFlowStatic: string)
	local success, result = pcall(function()
		local mutFlowOverlay = part0:Clone()
		mutFlowOverlay:ClearAllChildren()
		mutFlowOverlay.Name = "MutFlowOverlay"
		mutFlowOverlay.CanCollide, mutFlowOverlay.CanQuery, mutFlowOverlay.CanTouch, mutFlowOverlay.CastShadow = false, false, false, false
		mutFlowOverlay.Massless = true
		mutFlowOverlay.Anchored = false
		mutFlowOverlay.Transparency = 1
		mutFlowOverlay.CFrame = part0.CFrame
		local weld = Instance.new("Weld")
		weld.Part0 = part0
		weld.Part1 = mutFlowOverlay
		weld.Parent = mutFlowOverlay
		mutFlowOverlay:SetAttribute("MutFlowOverlay", true)
		mutFlowOverlay:SetAttribute("MutFlowKey", mutFlowKey)
		mutFlowOverlay:SetAttribute("MutFlowStatic", mutFlowStatic)
		CollectionService:AddTag(mutFlowOverlay, MutationFlow.FLOW_TAG)
		mutFlowOverlay.Parent = part0.Parent
		return mutFlowOverlay
	end)
	return if success then result else nil
end

function MutationFlow.Start(instance, p: string, mutFlowStatic: string, p2)
	local v = { alive = true }
	local isSurfaceAppearance = instance:IsA("SurfaceAppearance")

	if isSurfaceAppearance and MutationFlow.saWriteBlocked then
		function v.Stop() end
		return v
	end
	local set = if dbg_Active < MutationFlow.MAX_ACTIVE then getSet(p, mutFlowStatic, isSurfaceAppearance) else nil
	if not set then
		function v.Stop() end
		return v
	end
	local mutFlowKey = p .. "|" .. mutFlowStatic
	dbg_Active += 1
	set.users += 1
	set.gen += 1
	set.used = true
	script:SetAttribute("Dbg_Active", dbg_Active)
	local renderSteppedConnection
	local overlay
	local text = isSurfaceAppearance and "ColorMapContent" or "TextureContent"

	local function untag()
		if instance:GetAttribute("MutFlowKey") == mutFlowKey then
			instance:SetAttribute("MutFlowKey", nil)
			instance:SetAttribute("MutFlowStatic", nil)
			CollectionService:RemoveTag(instance, MutationFlow.FLOW_TAG)
		end
	end
	function v.Stop()
		if not v.alive then return end
		v.alive = false
		dbg_Active -= 1
		set.users -= 1
		script:SetAttribute("Dbg_Active", dbg_Active)
		if renderSteppedConnection then renderSteppedConnection:Disconnect() end
		if overlay then
			overlay:Destroy()
			overlay = nil
		end

		if instance:GetAttribute("MutFlowKey") == mutFlowKey then
			pcall(function() instance[text] = Content.fromUri(mutFlowStatic) end)
		end
		untag()
		if p2 and p2.onStop then pcall(p2.onStop) end
		if set.users <= 0 and set.ready then
			release(mutFlowKey, set)
		end
	end
	task.spawn(function()
		while v.alive and not set.ready and not set.failed do
			if not instance.Parent then
				v.Stop()
				return
			end
			task.wait(0.05)
		end
		if not v.alive then return end
		if set.failed or not instance.Parent then
			v.Stop()
			return
		end
		script:SetAttribute("Dbg_Last", "live " .. p)
		local frames = set.frames
		local len = #frames
		local isMeshPart = MutationFlow.CROSSFADE and not isSurfaceAppearance and instance:IsA("MeshPart")
		local v2 = if isMeshPart then MutationFlow.LOOP_SECONDS else len / set.fps
		local lastValue = -1
		local endTime = 0
		local result = true
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if not instance.Parent then
				v.Stop()
			else
				local now = os.clock()
				if now >= endTime then
					endTime = now + MutationFlow.VIS_CHECK
					result = visible(instance)
				end
				if not result then return end
				local product = now / v2 % 1 * len
				local rounded = floor(product)
				if rounded ~= lastValue then
					if lastValue < 0 and p2 and p2.onLive then
						pcall(p2.onLive)
					end
					local instance2 = instance
					local success = pcall(function()
						instance2[text] = Content.fromObject(frames[rounded + 1])
					end)
					if not success then
						if isSurfaceAppearance then MutationFlow.saWriteBlocked = true end
						script:SetAttribute("Dbg_Last", "write blocked " .. text)
						v.Stop()
						return
					end
					if lastValue < 0 then
						instance:SetAttribute("MutFlowKey", mutFlowKey)
						instance:SetAttribute("MutFlowStatic", mutFlowStatic)
						CollectionService:AddTag(instance, MutationFlow.FLOW_TAG)
						if isMeshPart then
							overlay = makeOverlay(instance, mutFlowKey, mutFlowStatic)
						end
					end
					if overlay then
						local currentOverlay = overlay
						pcall(function()
							currentOverlay.TextureContent = Content.fromObject(frames[(rounded + 1) % len + 1])
						end)
					end
					lastValue = rounded
				end
				if overlay then
					if overlay.Parent then
						overlay.Transparency = 1 - (product - rounded)
					else
						overlay = nil
					end
				end
			end
		end)
	end)
	return v
end

MutationFlow._looks = looks
MutationFlow._prepare = prepare
MutationFlow._sets = sets

-- Functions the bytecode holds but nothing creates:
do
	local callback -- captured from code that is gone
	local function unused()
		pcall(callback)
	end
end

return MutationFlow