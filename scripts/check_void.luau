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
				Enum = r.Enum,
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
	local p = {
		active = true,
		UserId = #people + 1,
		DisplayName = "Fighter" .. tostring(#people+1),
		Character = {},
		SetAttribute = function(self, k, v)
			self[k] = v
		end,
	}
	p.Character.root = { Position = origin }
	p.FindFirstChildOfClass = function()
		return nil
	end
	p.Character.FindFirstChild = function(self, key)
		if key == "Rift Pickaxe" then
			return self.held
		end
		return self.root
	end
	p.hum = {
		MaxHealth = 100,
		Health = 100,
		TakeDamage = function(self, n)
			self.Health -= n
		end,
	}
	p.Character.FindFirstChildOfClass = function()
		return p.hum
	end
	p.GetAttribute = function()
		return false
	end
	profiles[p] = {
		Pets = {},
		PlacedPets = {},
		VoidResearch = { Crystals = {}, Notes = {}, Eggs = 0, Wins = 0, Hunts = 0, LastDragon = 0, Starhearts = 0 },
	}
	Data.Meta[p] = { loadedOK = true }
	table.insert(people, p)
	return p, profiles[p].VoidResearch
end
function Data.SpendMoney(p, price)
	assert(price == C.PickaxePrice and price > 0)
	if (profiles[p].Money or 0) < price then
		return false
	end
	profiles[p].Money -= price
	return true
end
function Data.AddMoney(p, value)
	profiles[p].Money += value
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
local rises = 0
local remote = {
	FireAllClients = function(_, kind, ends)
		assert(kind == "DragonRise" and ends % 1800 == 300)
		rises += 1
	end,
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
	NextInteger = function(_, lo, hi)
		return math.clamp(ticket, lo, hi)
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
		Vector2 = r.Vector2,
		Enum = r.Enum,
		CFrame = r.CFrame,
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
local pose = service.MerchantPose(origin)
local kit = r.deserializeModel(fs.readFile("src/assets/VoidRelics.rbxm"))[1]
local tunic = kit.Mira.Tunic.CFrame
local function placed(obj)
	return pose * r.CFrame.new(0, 2.6, 0) * tunic:ToObjectSpace(obj.CFrame)
end
check(
	"Stille upright on base",
	placed(kit.Mira.Face).Position.Y > origin.Y + 4.9
		and math.abs(placed(kit.Mira.PrimaryPart).Position.Y - origin.Y - 0.18) < 0.001
)
check("Stille faces spawn", pose.LookVector:Dot((origin + v.new(15, 0, 0) - pose.Position).Unit) > 0.99)
for _, o in forest:GetDescendants() do
	if o:IsA("BasePart") and o.CanCollide and o ~= forest.PrimaryPart then
		local rel = o.CFrame:PointToObjectSpace(pose.Position)
		local s = o.Size * 0.5
		assert(math.abs(rel.X) > s.X + 3 or math.abs(rel.Z) > s.Z + 3 or math.abs(rel.Y) > s.Y + 7, o.Name)
	end
end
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
	remote.OnServerEvent.fire(p, action, p.Shop)
end
local function visitShop(p)
	p.Character.root.Position = origin
	prompts[19].Triggered.fire(p)
end
check("dragon at the original star", remote.Arena == rock and remote.HP == 16500 and remote.Ends == 3900)
check(
	"hour and half-hour only",
	service.NewFight(1800, 1).ends == 2100 and service.NewFight(2100, 1) == nil and service.NewFight(3599.99, 1) == nil
)
check("multiplayer scaling", service.NewFight(3600, 2).hp == 24750)
touch(a, "Crystal1", true)
check("need pickaxe", next(ra.Crystals) == nil)
send(a, "Pickaxe")
check("no remote pickup", not ra.Pickaxe)
visitShop(a)
send(a, "Pickaxe")
check("insufficient funds reject pickaxe", not ra.Pickaxe)
profiles[a].Money = C.PickaxePrice * 2
send(a, "Pickaxe")
check("tool failure refunded", not ra.Pickaxe and profiles[a].Money == C.PickaxePrice * 2)
local axe = {
	IsA = function(_, c)
		return c == "Tool"
	end,
	GetAttribute = function(_, k)
		return k == "StilleMiningTool"
	end,
}
service.RestoreTool = function()
	return axe
end
visitShop(a)
send(a, "Pickaxe")
visitShop(a)
send(a, "Pickaxe")
check("charge only once across offers", profiles[a].Money == C.PickaxePrice)
touch(a, "Crystal1", true)
check("ownership without equipped tool cannot mine", not next(ra.Crystals))
a.Character.held = axe
check("archive hides missing logs", #a.pages == 0)
check("talk to Stille", ra.Pickaxe and a.Progress.pickaxe)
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
check("cooldown personal", a.Progress.readyAt["1"] == clock + 60 and a.Progress.crystals == 1)
rb.Pickaxe = true
b.Character.held=axe
touch(b, "Crystal1", true)
check("another player can mine", b.Progress.crystals == 1)
rb.Crystals = { ["12"] = true, ["1"] = true }
touch(b, "Crystal5", true)
check("legacy progress retained", b.Progress.crystals == 3 and rb.Crystals["12"])
for i = 2, 12 do
	touch(a, "Crystal" .. i, true)
end
clock += 59
touch(a, "Crystal1", true)
check("recharge at 59s", a.Progress.crystals == 12)
clock += 1
for i = 1, 7 do
	touch(a, "Crystal" .. i, true)
end
visitShop(a)
send(a, "Hatch")
check("nineteen insufficient", ra.Hunts == 0 and ra.Eggs == 0 and a.Progress.crystals == 19)
touch(a, "Crystal8", true)
touch(a, "Crystal9", true)
check("twenty caps pouch", a.Progress.crystals == 20 and ra.Crystals["20"] and not ra.Crystals["21"])
send(a, "Hatch")
check("distance checked", ra.Hunts == 0)
visitShop(a)
function Data.AddPet()
	return nil
end
send(a, "Hatch")
check("failed grant keeps twenty", ra.Hunts == 0 and ra.Crystals["20"])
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
check("cooldown survives trading", a.Progress.readyAt["1"] > clock and a.Progress.crystals == 0)
check(
	"one hatch for twenty",
	total == 1 and ra.Hunts == 1 and not next(ra.Crystals) and a.Hatched == "Jade Oracle"
)
visitShop(a)
check("first crystal hatch unlocks compass", a.pages[1].day == "STAR COMPASS" and a.pages[1].text:find("page"))
for i = 1, 6 do
	touch(a, "Note" .. i, true)
	touch(a, "Note" .. i, true)
end
check("archive bonus once", ra.Eggs == 3 and ra.Rewarded)
a.Character.held,b.Character.held=nil,nil
send(a, "Strike")
check("distance gates spear", remote.HP == 16500)
local function near(p)
	p.Character.root.Position = rock + v.new(1, 3, 1)
end
near(a)
near(b)
near(c)
ticket = 5
send(a, "Strike")
send(a, "Strike")
check("attack cooldown", remote.HP == 16300)
a.hum.Health = 68
for i = 1, 44 do
	clock += 1
	send(a, "Strike")
	send(b, "Strike")
end
local floorHP=math.ceil(16500*.12)
check("spear damage stops at twelve percent", remote.HP==floorHP and remote.LandsAt>0 and not a.Result)
check("second wind once for contributors only",a.hum.Health==88 and b.hum.Health==100 and not c.SecondWind)
local function punch(p,slot) remote.OnServerEvent.fire(p,"Clash",slot or remote.Ends) end
local after=clock
clock=remote.LandsAt-.05
a.Character.root.Position=remote.Heart
punch(a)
check("no blows during descent", remote.HP==floorHP)
clock=math.max(after,remote.LandsAt)+.1
punch(a,remote.Ends-1800)
send(a,"Strike")
b.Character.root.Position=rock+v.new(0,0,45)
punch(b)
check("no old rounds, ranged finish or distant melee", remote.HP==floorHP)
b.Character.root.Position=remote.Heart
punch(a) punch(a)
check("one melee strike per cooldown", remote.HP==floorHP-180)
punch(b)
check("linked players +60",remote.HP==floorHP-420)
for _=1,10 do
	clock+=.8
	punch(a)
	if remote.HP==0 then break end
end
check("heart, story and MVP",a.Result and a.Result.heart and a.Result.mvp and ra.Starhearts==1 and ra.DragonMilestones.Heartbreaker)
check("five hit finisher",a.Result.crits>0 and a.Result.damage==a.Result.best)
near(a) near(b) a.hum.Health=100
check(
	"damage capped and shared",
	a.Result.damage + b.Result.damage == 16500 and a.Result.earned and b.Result.earned and not c.Result
)
check("two contributors paid, idle unpaid", remote.HP == 0 and ra.Wins == 1 and rb.Wins == 1 and rc.Wins == 0)
check("rejoin same window never pays twice", not service.Pay(ra, { start = 3600 }, 5) and ra.Wins == 1)
send(a, "Summon")
send(a, "Strike")
check("no manual summon", remote.HP == 0 and ra.Wins == 1)
visitShop(a)
check("shared timer clears on victory",remote.Defeated and remote.DragonUntil==0 and remote.NextSpawn==5400)
check("read recovered notes at Stille", #a.pages == 6 and a.pages[1].day == "1" and a.pages[6].day == "???")
local oldOffer = a.Shop
visitShop(a)
remote.OnServerEvent.fire(a, "Hatch", oldOffer)
check("expired shop packet ignored", ra.Eggs == 4)
send(a, "Void")
check("cost checked on server", ra.Eggs == 4 and ra.Wins == 1)
send(a, "Golden")
send(a, "Golden")
check("retired infusions cannot be purchased", ra.Wins == 1 and ra.Eggs == 4)
send(a, "Hatch")
send(a, "Hatch")
check("no second debit from open offer", ra.Eggs == 3)
check("archive plus first kill gives one extra egg", ra.DragonMilestones.Afterglow and ra.Wins == 1)
local owned = { PetId = "PrismNautilus", Visual = "Normal", Size = "Huge", Income = 5 }
profiles[a].Pets.owned = owned
profiles[a].Pets.other = { PetId = "Meadow_1", Visual = "Normal" }
Data.RecordMutation = function(player, pet)
	assert(player == a and pet.Visual == "Void")
end
Data.CreatePetInstance = function(player, key, pet)
	assert(player == a and key == "owned" and owned == pet)
end
visitShop(a)
local function infuse(id)
	remote.OnServerEvent.fire(a, "Void", a.Shop, id)
end
ra.Starhearts = 0
infuse("bad")
infuse("other")
profiles[a].PlacedPets.owned = {}
infuse("owned")
check("deny unknown, ordinary and placed pet", ra.Starhearts == 0 and owned.Visual == "Normal")
profiles[a].PlacedPets.owned = nil
infuse("owned")
infuse("owned")
check("legacy item upgrade rejected", ra.Eggs == 3 and ra.Starhearts == 0 and owned.Visual == "Normal")
owned.Visual = "Void"
visitShop(a)
ra.Starhearts = 1
infuse("owned")
check("protect previous finish", ra.Starhearts == 1)
local earnedBefore = owned.Income
send(a, "BuyHeart")
send(a, "BuyHeart")
check("retired purchase ignored", ra.Starhearts == 1)
visitShop(a)
profiles[a].PlacedPets.owned = true
remote.OnServerEvent.fire(a, "UseHeart", a.Shop, "owned")
profiles[a].PlacedPets.owned = nil
remote.OnServerEvent.fire(a, "UseHeart", a.Shop, "unknown")
check("heart rejects placed or missing", ra.Starhearts == 1 and not owned.Starheart)
remote.OnServerEvent.fire(a, "UseHeart", a.Shop, "owned")
check(
	"Starheart stacks over Void",
	ra.Starhearts == 0 and owned.Starheart and owned.Visual == "Void" and owned.Income == earnedBefore * 1.5
)
ra.Starhearts = 1
visitShop(a)
remote.OnServerEvent.fire(a, "UseHeart", a.Shop, "owned")
check("one heart per pet", ra.Starhearts == 1 and owned.Income == earnedBefore * 1.5)

visitShop(a)
send(a, "Close")
send(a, "Hatch")
check("closed shop denies exchange", ra.Eggs == 3)
do
	local trial = service.NewFight(3600, 1)
	assert(not service.Ward(trial,3601))
	trial.hp = 10500
	check("Nightwing arrives once", service.Ward(trial,3610) and trial.guard == 1000)
	for i = 0, 4 do
		local dmg, _, guarded = service.Strike(trial,b,3610+i)
		assert(dmg == 200 and guarded and trial.hp == 10500)
	end
	check("shield breaks, counter opens", trial.guard == 0 and service.Strike(trial,b,3615) == 400)
	check("no second helper", not service.Ward(trial,3619) and service.Strike(trial,b,3619) == 200)
	local late = service.NewFight(3600,2)
	late.hp = 15000
	assert(service.Ward(late,3610))
	assert(service.Strike(late,b,3611) == 200)
	check("heal limited to remainder",service.Ward(late,3619) and late.hp == 16400 and late.guard == 0)
	trial.dodges[b.UserId] = 2
	check("flawless requires ten hits", not service.Flawless(trial,b,9) and service.Flawless(trial,b,10))
	trial.wounded[b.UserId] = true
	check("damage cancels bonus", not service.Flawless(trial,b,11))
end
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
check("automatic next spawn", remote.HP == 24750 and remote.Ends == 5700)
send(b, "Strike")
clock = 5407
c.Character.root.Position = rock + v.new(1, 7, 1)
assert(coroutine.resume(job))
check(
	"pulse damages grounded player but not jumper",
	b.hum.Health == 73 and c.hum.Health == 100 and remote.Attack == "Meteor"
)
send(c,"Strike")
clock = 5411
assert(coroutine.resume(job))
check("meteor warns both players", b.Mark and c.Mark)
c.Character.root.Position += v.new(15, 0, 0)
clock = 5413
assert(coroutine.resume(job))
check("meteor hits stationary player only", b.hum.Health == 38 and c.hum.Health == 100)
local beforeCounter = remote.HP
send(c, "Strike")
check("dodge counters the next spear", remote.HP == beforeCounter - 400)
clock += 1
send(c, "Strike")
check("counter can only be used once", remote.HP == beforeCounter - 600)
clock = 5700
assert(coroutine.resume(job))
check("timeout recap", b.Result.won == false and b.Result.damage == 200 and not b.Result.earned)
check("timeout no win", remote.HP == 0 and rb.Wins == 1 and not remote.Defeated)
local dist = {}
for i = 1, 100 do
	ticket = i
	local _, id = service.Hatch(a, { Eggs = 1, Starhearts = 0 }, random, "Hatch")
	dist[id] = (dist[id] or 0) + 1
end
check("species 45/28/16/8/3", dist.Duskmaw == 45 and dist.PrismNautilus == 28 and dist.CrownedRift == 16 and dist.GlacierWing==8 and dist.JadeRex==3)
check("one alert per spawn", rises == 2)
local grants = 0
local saved = Data.AddPet
Data.AddPet = function()
	return nil
end
ra.Wins, ra.DragonMilestones, ra.DragonAwarded, ra.Starhearts = 30, { Afterglow = true }, false, 0
check("dragon failure retryable", service.DragonReward(a, ra) and not ra.DragonAwarded and ra.Starhearts == 2)
check("hearts retry safe", not service.DragonReward(a, ra) and ra.Starhearts == 2)
ra.Wins, ra.DragonMilestones, ra.Starhearts = 0, { Afterglow = true }, 0
local seen = {}
Data.AddPet = function(player, id, size, visual, opts)
	assert(player == a and C.Get(id) and opts.Locked and opts.Fresh and not seen[id])
	seen[id] = true
	grants += 1
	return { PetId = id }
end
for i, spec in C.DragonRewards do
	assert(spec.Goal == ({1,5,10,20,30})[i] and not ra.DragonMilestones[spec.Id])
	while ra.Wins < spec.Goal do
		assert(service.Pay(ra, { start = 7200 + 1800 * (ra.Wins + 1) }, 1))
		if ra.Wins < spec.Goal then
			send(a, "Sync")
			assert(not ra.DragonMilestones[spec.Id])
		end
	end
	send(a, "Sync")
	send(a, "Sync")
	check(
		"one prize on win " .. spec.Goal,
		ra.DragonMilestones[spec.Id] and grants == math.ceil(i / 2) and ra.Starhearts == math.floor(i / 2)
	)
end
check("dragon on win 30", a.Progress.dragon and a.Progress.wins == 30 and seen.VoidDragon)
ra.DragonAwarded, ra.DragonMilestones.VoidDragon = nil, nil
profiles[a].DiscoveredPets = { VoidDragon = true }
send(a, "Sync")
check("prior discovery prevents extra grant", ra.DragonAwarded and grants == 3)
for i = 31, 33 do
	assert(service.Pay(ra, { start = 7200 + 1800 * i }, 1))
end
check("one extra mutation at 33", ra.Starhearts == 3 and not service.Pay(ra, { start = 21600 }, 1))
check("eight limited, five hatchable", #C.VoidCollection == 8 and #C.ForestPets == 5 and C.Get("VoidDragon").Limited)
-- A TEST 20 save keeps all five awards, even after advancing to the new threshold.
local legacy = {Wins=30, Starhearts=0, DragonAwarded=true, DragonMilestones={Heart2=true,Heart4=true,EmberFang=true,EclipseFox=true}}
check("prior winners retain their rewards without duplicate grants",not service.DragonReward(a,legacy) and legacy.Starhearts==0 and grants==3)
local roll, lastSize = random.NextNumber, nil
random.NextNumber = function() return 0 end
Data.AddPet=function(_, id, size)
	assert(id=="VoidDragon")
	lastSize=size
	return {}
end
local profile={Wins=30,Starhearts=0,DragonMilestones={Heart2=true,Heart4=true,EmberFang=true,EclipseFox=true}}
service.DragonReward(b,profile)
check("dragon growth can reach Titan",lastSize=="Titan" and profile.DragonAwarded)
random.NextNumber,Data.AddPet=roll,saved
local totalPets = 0
for _, zone in load("ZoneConfig").Zones do
	local prev = 0
	for _, spec in C.GetWorldPets(zone.Id) do
		assert(C.GetMoneyPerSecond(spec) > prev and not spec.Limited)
		prev = C.GetMoneyPerSecond(spec)
		totalPets += 1
	end
end
check("96 pets in rising order within their biomes", totalPets == 96)
local seenRigs = {}
for _, spec in C.VoidCollection do
	assert(not seenRigs[spec.SourceId or spec.Id])
	seenRigs[spec.SourceId or spec.Id] = true
	check("distinct limited rig " .. spec.Id, spec.Id == "VoidDragon" or spec.SourceId:match("^Rift_[1-7]$") ~= nil)
end
local income = 0
for i, pet in C.ForestPets do
	local amount = C.GetMoneyPerSecond(pet)
	check("ascending egg income " .. i, amount > income and amount < C.BossPets[1].Income)
	income = amount
end
local amounts = { "$2Dc", "$5Dc", "$16Dc", "$70Dc","$150Dc","$210Dc","$225Dc","$240Dc" }
local formatMoney = load("NumberFormat").Money
check("pickaxe price", formatMoney(C.PickaxePrice) == "$3UDc")
for i, spec in C.VoidCollection do
	check("base income " .. spec.DisplayName, formatMoney(C.GetMoneyPerSecond(spec)) == amounts[i])
end
print("TOTAL", passed)
