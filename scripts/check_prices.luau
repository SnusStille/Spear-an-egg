local fs, luau = require("@lune/fs"), require("@lune/luau")
local now, price, sale, calls = 0, 39, true, 0
local run = { IsStudio = function() return false end, IsClient = function() return true end }
local market = {}
function market:GetProductInfoAsync()
	calls += 1
	return { IsForSale = sale, PriceInRobux = price }
end
local catalog = { Get = function() return { Pass = false, Id = 1, Robux = 25 } end, Supported = function() return true end, PaidEnabled = true }
local queue = {}
local api = luau.load(fs.readFile("src/shared/LivePrice.luau"), { environment = {
	script = { Parent = { WaitForChild = function() return "ProductCatalog" end } },
	require = function() return catalog end,
	task = { spawn = function(f) table.insert(queue, f) end, delay = function() end },
	os = {clock = function() return now end},
	Enum = { InfoType = { Product = true } },
	game = {GetService = function(_, k) return if k == "RunService" then run else market end},
} })()
local shown, updates = nil, 0
local stop = api.Bind("Cash1", 25, function()
	shown = api.Verified("Cash1")
	updates += 1
end)
assert(not shown and #queue == 1)
table.remove(queue, 1)()
assert(shown == 39 and calls == 1 and #queue == 0)
sale = false
now += 301
assert(not api.Verified("Cash1"))
table.remove(queue, 1)()
assert(not shown and calls == 2)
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
