local actor = script:GetActor()
if not actor then return end
local parent = actor.Parent
local reply = parent:WaitForChild("Reply")
_G.MutFlowWorker = true
local MutationFlow = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("MutationFlow"))
local dict = {}
local list = {}
local debounce = false

local function pump()
	if debounce then return end
	debounce = true
	while #list > 0 do
		local v = table.remove(list, 1)
		local entry = dict[v.id]
		if not entry then
			reply:Fire(v.id, v.k, nil)
		else
			local n = entry.n
			local buf = buffer.create(n * 4)
			local lastTime = os.clock()
			local v2 = 0
			while v2 < n do
				local min = math.min(n, v2 + v.chunk)
				task.desynchronize()
				entry.fn(entry.src, buf, v2, min, v.p, entry.meta)
				task.synchronize()
				v2 = min
				if os.clock() - lastTime > v.budget then
					task.wait()
					lastTime = os.clock()
				end
				if not dict[v.id] then
					break
				end
			end
			reply:Fire(v.id, v.k, if dict[v.id] then buf else nil)
		end
	end
	debounce = false
end

actor:BindToMessage("Load", function(key, key2, src, meta, p)
	local fn = MutationFlow._looks[key2]
	if fn then dict[key] = { fn = fn, src = src, meta = meta, n = p } end
end)
actor:BindToMessage("Drop", function(id)
	dict[id] = nil
	for i = #list, 1, -1 do
		if list[i].id == id then table.remove(list, i) end
	end
end)
actor:BindToMessage("Frame", function(id, p, props, chunk, budget)
	table.insert(list, { id = id, k = p, p = props, chunk = chunk, budget = budget })
	task.spawn(pump)
end)
reply:Fire("ready", actor.Name)