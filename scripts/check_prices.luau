local fs, luau = require("@lune/fs"), require("@lune/luau")
local now, price, sale, calls = 0, 39, true, 0
local run = { IsStudio = function() return false end, IsClient = function() return true end }
local market, delayed = {}, {}
function market:GetProductInfoAsync()
	calls += 1
	return { IsForSale = sale, PriceInRobux = price }
end
local catalog = { Get = function() return { Pass = false, Id = 1, Robux = 25 } end, Supported = function() return true end, PaidEnabled = true }
local queue = {}
local api = luau.load(fs.readFile("src/shared/LivePrice.luau"), { environment = {
	script = { Parent = { WaitForChild = function() return "ProductCatalog" end } },
	require = function() return catalog end,
	task = { spawn = function(f) table.insert(queue, f) end, delay = function(s, f) if s == 16 then table.insert(delayed, f) end end },
	os = {clock = function() return now end},
	Enum = { InfoType = { Product = true } },
	game = {GetService = function(_, k) return if k == "RunService" then run else market end},
} })()
local shown, updates = nil, 0
local stop = api.Bind("Cash1", 25, function()
	shown = api.Verified("Cash1")
	updates += 1
end)
assert(not shown and #queue == 1 and api.Display("Cash1") == "...")
table.remove(queue, 1)()
assert(shown == 39 and calls == 1 and #queue == 0)
sale = false
now += 301
assert(not api.Verified("Cash1"))
table.remove(queue, 1)()
assert(not shown and calls == 2 and api.Display("Cash1") == "OFF" and #delayed == 0)
price, sale = 59, true
now += 16
assert(not api.Verified("Cash1"))
table.remove(queue, 1)()
assert(shown == price and #queue == 0)
stop()
now += 301
assert(not api.Verified("Cash1"))
table.remove(queue, 1)()
assert(updates == 4)
print("PASS regional price, cache, delisting, retry, listener disposal")

-- Simulate a transient failure, a successful retry and a closed viewer.
local original = market.GetProductInfoAsync
function market:GetProductInfoAsync() error("Marketplace temporarily unavailable") end
now += 301
local display
local close = api.Bind("Cash1", 25, function() display = api.Display("Cash1") end)
table.remove(queue, 1)()
assert(display == "RETRY" and not api.Verified("Cash1") and #delayed == 1)
now += 16
price = 41
market.GetProductInfoAsync = original
table.remove(delayed, 1)()
assert(#queue == 1 and api.Display("Cash1") == "...")
table.remove(queue, 1)()
assert(display == 41 and #delayed == 0)
price = nil
now += 301
assert(not api.Verified("Cash1"))
table.remove(queue, 1)()
assert(display == "RETRY" and #delayed == 1)
close()
now += 16
table.remove(delayed, 1)()
assert(#queue == 0)
print("PASS loading, delisted, failed, one retry, recovery and no retry after disconnect")

-- Execute the actual shop preview with an identity number formatter.
local shop = fs.readFile("src/client/Controllers/RobuxShopController.client.luau")
local first = assert(shop:find("local function perHit()", 1, true))
local last = assert(shop:find("local function realmTag", first, true))
local stats = {}
local perHit, nowThen = luau.load(shop:sub(first, last-1) .. "return perHit, nowThen", {environment = {
	LocalPlayer = {GetAttribute = function(_, k) return stats[k] end},
	NumberFormat = {Abbreviate = function(n) return n end},
}})()
for _, hit in {1, 2, 4, 10, 33, 2500} do
	for _, bonus in {1, 1.15, 1.3, 1.45, 1.5, 1.6} do
		for _, other in {1, 2, 1.25, 2.5} do
			stats.TrainPerHit, stats.TrainPowerMult = hit, bonus * other
			local before, after = nowThen(perHit(), 2)
			assert(before == math.floor(hit * (bonus * other)) and after == math.floor(hit * (bonus * other * 2)))
			stats.TrainPowerMult *= 2
			local old, owned = nowThen(perHit() / 2, 2)
			assert(before == old and after == owned)
		end
	end
end
print("PASS 144 training power previews before and after ownership")
