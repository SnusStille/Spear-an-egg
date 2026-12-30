local r = require("@lune/roblox")
local fs = require("@lune/fs")
local L = require("@lune/luau")
local modules = {}
local mock = {
	WaitForChild = function(self, name)
		if name == "Shared" then
			return self
		else
			return name
		end
	end,
	GetAttribute = function()
		return nil
	end,
}
local function load(name)
	if not modules[name] then
		modules[name] = L.load(fs.readFile("src/shared/" .. name .. ".luau"), {
			debugName = name,
			environment = {
				Color3 = r.Color3,
				CFrame = r.CFrame,
				Vector3 = r.Vector3,
				Vector2 = r.Vector2,
				workspace = mock,
				script = { Parent = mock },
				game = {
					GetService = function()
						return mock
					end,
				},
				require = load,
			},
		})()
	end
	return modules[name]
end
local E, P, R, M, C =
	load("EconomyConfig"), load("PowerConfig"), load("RarityRatingConfig"), load("MutationConfig"), load("PetConfig")
-- Load the exact service with a controlled clock, network and profile store.
local passed = 0
local function check(name, good)
	assert(good, name)
	print("PASS", name)
	passed += 1
end
local function signal()
	return {
		Connect = function(self, f)
			self.fire = f
		end,
	}
end
local v = r.Vector3
local forest = r.deserializeModel(fs.readFile("src/assets/VoidedForest.rbxm"))[1]
local entry = forest:FindFirstChild("VoidEntry", true)
local origin = entry.CFrame.Position
local people, profiles = {}, {}
local Data = {
	Meta = {},
	Get = function(p)
		return profiles[p]
	end,
	Allow = function()
		return true
	end,
}
local function user()
	local p = { active = true, Character = {} }
	p.Character.root = { Position = origin }
	p.Character.FindFirstChild = function(self)
		return self.root
	end
	p.Character.FindFirstChildOfClass = function()
		return { Health = 100 }
	end
	p.GetAttribute = function()
		return false
	end
	profiles[p] =
		{ VoidResearch = { Crystals = {}, Notes = {}, Eggs = 0, Wins = 0, Hunts = 0, LastDragon = 0, Pearls = 0 } }
	Data.Meta[p] = { loadedOK = true }
	table.insert(people, p)
	return p, profiles[p].VoidResearch
end
local a, ra = user()
local b, rb = user()
local c, rc = user()
local players = {
	PlayerRemoving = signal(),
	GetPlayers = function()
		return people
	end,
}
local remote = {
	OnServerEvent = signal(),
	SetAttribute = function(self, k, x)
		self[k] = x
	end,
	FireClient = function(self, p, k, x, y, z, extra)
		p[k] = x
		if k == "Shop" then
			p.pages = y
		elseif k == "Hatched" then
			p.reward = extra
		end
	end,
}
local prompts, clock = {}, 3600
local function make(class)
	if class == "RemoteEvent" then
		return remote
	end
	assert(class == "ProximityPrompt")
	local prompt = { Triggered = signal() }
	table.insert(prompts, prompt)
	return prompt
end
local ticket = 1
local random = {
	NextInteger = function()
		return ticket
	end,
	NextNumber = function()
		return 0.5
	end,
}
local job
local task = {
	spawn = function(f)
		job = coroutine.create(f)
	end,
	wait = coroutine.yield,
}
local fake = {
	Shared = mock,
	WaitForChild = function(self)
		return self
	end,
	FindFirstChild = function()
		return nil
	end,
}
modules.DataService = Data
local service = L.load(fs.readFile("src/server/Modules/VoidRealmService.luau"), {
	debugName = "VoidRealmService",
	environment = {
		game = {
			GetService = function(_, k)
				return if k == "Players" then players else fake
			end,
		},
		workspace = {
			GetServerTimeNow = function()
				return clock
			end,
		},
		require = load,
		Vector3 = v,
		script = { Parent = mock },
		task = task,
		Instance = { new = make },
		Random = {
			new = function()
				return random
			end,
		},
	},
})()
local crystals, pages = service.Landmarks(forest, origin)
check("twelve crystal targets", #crystals == 12 and crystals[1] ~= crystals[2] and crystals[2] ~= crystals[3])
check("six original journal texts", #pages == 6 and pages[6].text:find("Day ???", 1, true))
local crossing = {
	IsVisiting = function(p)
		return p.active
	end,
}
service.Init(crossing)
-- Lune exposes CFrame rather than Studio's derived Position property.
for i, part in crystals do
	crystals[i] = { Position = part.CFrame.Position }
end
for i, page in pages do
	page.part = { Position = page.part.CFrame.Position }
end
service.Landmarks = function()
	return crystals, pages
end
local rock = forest:FindFirstChild("Crack", true).CFrame.Position
local used = {}
for _, part in crystals do
	assert(not used[tostring(part.Position)])
	used[tostring(part.Position)] = true
end
service.PlaceMerchant = function(point)
	return { Position = point }
end
crossing.OnForestReady({
	Parent = true,
	FindFirstChild = function()
		return { Position = rock }
	end,
}, { Position = origin })
check("eighteen landmarks plus merchant", #prompts == 19)
local function touch(p, id, move)
	for _, obj in prompts do
		if obj.Name == "Void" .. id then
			if move then
				p.Character.root.Position = obj.Parent.Position
			end
			obj.Triggered.fire(p)
			return
		end
	end
	error("missing prompt " .. id)
end
local function send(p, action)
	remote.OnServerEvent.fire(p, action, p.Shop, "FakePetId")
end
local function visitShop(p)
	p.Character.root.Position = origin
	prompts[19].Triggered.fire(p)
end
check("dragon at the original star", remote.Arena == rock and remote.HP == 13000 and remote.Ends == 4200)
check(
	"hour and half-hour only",
	service.NewFight(1800, 1).ends == 2400 and service.NewFight(2400, 1) == nil and service.NewFight(3599.99, 1) == nil
)
check("multiplayer scaling", service.NewFight(3600, 2).hp == 19500)
touch(a, "Crystal1", true)
check("need pickaxe", next(ra.Crystals) == nil)
send(a, "Pickaxe")
check("no remote pickup", not ra.Pickaxe)
visitShop(a)
send(a, "Pickaxe")
check("archive hides missing logs", #a.pages == 0)
check("talk to Mira", ra.Pickaxe and a.Progress.pickaxe)
a.active = false
touch(a, "Crystal1", true)
a.active = true
check("outside forest ignored", next(ra.Crystals) == nil)
Data.Meta[a].poisoned = true
touch(a, "Crystal1", true)
Data.Meta[a].poisoned = false
check("poisoned profile ignored", next(ra.Crystals) == nil)
touch(a, "Crystal1", true)
touch(a, "Crystal1", true)
touch(a, "Crystal2", false)
check("far and duplicate ignored", ra.Crystals["1"] and not ra.Crystals["2"])
for i = 2, 5 do
	touch(a, "Crystal" .. i, true)
end
visitShop(a)
send(a, "Hatch")
check("five insufficient", ra.Hunts == 0 and ra.Eggs == 0)
touch(a, "Crystal6", true)
touch(a, "Crystal7", true)
check("six stored, no auto claim", not ra.Crystals["7"] and ra.Crystals["6"] and ra.Eggs == 0)
send(a, "Hatch")
check("distance checked", ra.Hunts == 0)
visitShop(a)
function Data.AddPet()
	return nil
end
send(a, "Hatch")
check("failed grant keeps six", ra.Hunts == 0 and ra.Crystals["6"])
local total, last = 0, nil
function Data.AddPet(_, id, s, vis, opts)
	assert(C.Get(id).Limited and s == "Normal" and opts.Locked)
	total += 1
	last = vis
	return {}
end
ticket = 100
send(a, "FakePetId")
send(a, "Golden")
check("no forged or unpaid mutation", total == 0)
send(a, "Hatch")
send(a, "Hatch")
check("show hatch details", a.reward.price == 0 and a.reward.stored == false and a.reward.size == "Normal")
check("veins reset after trading", next(a.Progress.mined) == nil)
check("one hatch for six", total == 1 and ra.Hunts == 1 and not next(ra.Crystals) and a.Hatched == "The Crowned Rift")
for i = 1, 6 do
	touch(a, "Note" .. i, true)
	touch(a, "Note" .. i, true)
end
check("archive bonus once", ra.Eggs == 3 and ra.Rewarded)
send(a, "Strike")
check("distance gates spear", remote.HP == 13000)
local function near(p)
	p.Character.root.Position = rock + v.new(1, 3, 1)
end
near(a)
near(b)
near(c)
send(a, "Strike")
send(a, "Strike")
check("attack cooldown", remote.HP == 12800)
for i = 1, 34 do
	clock += 1
	send(a, "Strike")
	send(b, "Strike")
end
check(
	"damage capped and shared",
	a.Result.damage + b.Result.damage == 13000 and a.Result.earned and b.Result.earned and not c.Result
)
check("two contributors paid, idle unpaid", remote.HP == 0 and ra.Pearls == 5 and rb.Pearls == 5 and rc.Pearls == 0)
check("rejoin same window never pays twice", not service.Pay(ra, { start = 3600 }, 5) and ra.Pearls == 5)
send(a, "Summon")
send(a, "Strike")
check("no manual summon", remote.HP == 0 and ra.Wins == 1)
visitShop(a)
check("read recovered notes at Mira", #a.pages == 6 and a.pages[1].day == "1" and a.pages[6].day == "???")
local oldOffer = a.Shop
visitShop(a)
remote.OnServerEvent.fire(a, "Hatch", oldOffer)
check("expired shop packet ignored", ra.Eggs == 3)
send(a, "Void")
check("cost checked on server", ra.Eggs == 3 and ra.Pearls == 5)
send(a, "Golden")
send(a, "Golden")
check("guaranteed infusion", last == "Golden" and ra.Pearls == 0 and ra.Eggs == 2)
send(a, "Hatch")
check("no second debit from open offer", ra.Eggs == 2)
visitShop(a)
send(a, "Close")
send(a, "Hatch")
check("closed shop denies exchange", ra.Eggs == 2)
local round = service.NewFight(3600, 1)
check("critical window", service.Strike(round, b, 3606) == 400)
check("jump evades pulse", not service.Pulse(round, b, 3607, 6))
check("stun gates next hit", service.Pulse(round, b, 3607, 3) and not service.Strike(round, b, 3608))
check("timeout no late damage", service.Strike(round, b, 4200) == nil)
assert(coroutine.resume(job))
clock = 5399
assert(coroutine.resume(job))
check("no early spawn", remote.HP == 0)
clock = 5400
assert(coroutine.resume(job))
check("automatic next spawn", remote.HP == 19500 and remote.Ends == 6000)
send(b, "Strike")
clock = 6000
assert(coroutine.resume(job))
check("timeout recap", b.Result.won == false and b.Result.damage == 200 and not b.Result.earned)
check("timeout no pearls", remote.HP == 0 and rb.Pearls == 5)
local dist = {}
for i = 1, 100 do
	ticket = i
	local _, id = service.Hatch(a, { Eggs = 1, Pearls = 0 }, random, "Hatch")
	dist[id] = (dist[id] or 0) + 1
end
check("species 65/30/5", dist.Duskmaw == 65 and dist.PrismNautilus == 30 and dist.CrownedRift == 5)
print("TOTAL", passed)
