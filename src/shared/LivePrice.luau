local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local parent = script.Parent

local LivePrice = {}

local valuesByKey = {}
local set = {}
local valuesByKey2 = {}

local ProductCatalog
local function itemFor(p: string)
	if not ProductCatalog then
		local success, ProductCatalog2 = pcall(require, parent:WaitForChild("ProductCatalog"))
		ProductCatalog = if success then ProductCatalog2 else false
	end
	return ProductCatalog and ProductCatalog.Get(p) or nil
end

local function ck(id: number, flag: boolean): string
	return (flag and "P" or "D") .. tostring(id)
end

local function fire(key: string, price: number)
	local list = valuesByKey2[key]
	if not list then return end

	for i = #list, 1, -1 do
		local success, result = pcall(list[i], price)
		if not success or result == false then table.remove(list, i) end
	end
end

local function fetch(assetId: number, flag: boolean, retried: boolean?)
	if assetId == 0 or not RunService:IsClient() then return end
	local result = ck(assetId, flag)
	local value = valuesByKey[result]
	if set[result] or value and os.clock() - value.at < (if value.price then 300 else 15) then return end
	set[result] = true
	task.spawn(function()
		local v
		local infoType = if flag then Enum.InfoType.GamePass else Enum.InfoType.Product
		local success = pcall(function()
			v = MarketplaceService:GetProductInfoAsync(assetId, infoType)
		end)
		if not success then
			pcall(function() v = MarketplaceService:GetProductInfo(assetId, infoType) end)
		end
		set[result] = nil
		local price = type(v) == "table" and tonumber(v.PriceInRobux) or nil
		if price and RunService:IsStudio() then
			price = math.floor(
				price * (tonumber(game:GetService("ReplicatedStorage"):GetAttribute("DebugPriceScale")) or 1) + 0.5
			)
		end
		-- Never keep advertising a stale price after delisting or lookup failure.
		if not price or price <= 0 or price % 1 ~= 0 or v.IsForSale ~= true then price = nil end
		local lookupFailed = not price and (type(v) ~= "table" or v.IsForSale ~= false)
		local record = { price = price, at = os.clock(), failed = lookupFailed }
		valuesByKey[result] = record
		fire(result, price or 0)
		-- A temporary Marketplace failure used to leave an open shop looking
		-- delisted for five minutes. Retry once, only while a listener remains.
		if lookupFailed and not retried then
			task.delay(16, function()
				local listeners = valuesByKey2[result]
				if valuesByKey[result] == record and listeners and #listeners > 0 then
					fetch(assetId, flag, true)
				end
			end)
		end
	end)
end

-- Only Studio can display the configured test amount. A live purchase
-- requires the user's current Roblox price. A missing value means offline.
function LivePrice.Verified(key)
	local item = itemFor(key)
	if not item or (item.Kind ~= "SantaEgg" and not ProductCatalog.Supported(item)) then return nil end
	if RunService:IsStudio() then return item.Robux end
	if not ProductCatalog.PaidEnabled or item.Id <= 0 then return nil end
	local cached = valuesByKey[ck(item.Id, item.Pass)]
	fetch(item.Id, item.Pass)
	if cached and os.clock() - cached.at < 300 then return cached.price end
	return nil
end

-- Display only. Checkout always requires Verified and a fresh server check.
function LivePrice.Display(key)
	local price = LivePrice.Verified(key)
	if price then return price end
	local item = itemFor(key)
	if not ProductCatalog or not ProductCatalog.PaidEnabled or not ProductCatalog.Supported(item) or item.Id <= 0 then
		return "OFF"
	end
	local id = ck(item.Id, item.Pass)
	local record = valuesByKey[id]
	if set[id] or not record then return "..." end
	return if record.failed then "RETRY" else "OFF"
end

function LivePrice.BindId(id: number, pass: boolean, p: number, callback)
	local key = ck(id, pass)
	local value = valuesByKey[key]
	local ok, keep = pcall(callback, if value then value.price or 0 else p)
	if not ok or keep == false then return end
	if id == 0 then return end
	valuesByKey2[key] = valuesByKey2[key] or {}
	local callbacks = valuesByKey2[key]
	table.insert(callbacks, callback)
	fetch(id, pass)
	return function()
		local i = table.find(callbacks, callback)
		if i then table.remove(callbacks, i) end
		if #callbacks == 0 and valuesByKey2[key] == callbacks then valuesByKey2[key] = nil end
	end
end

function LivePrice.Bind(p: string, p2: number?, callback)
	local item = itemFor(p)
	local v = p2 or item and item.Robux or 0
	if not item or item.Id == 0 then
		pcall(callback, v)
		return
	end
	return LivePrice.BindId(item.Id, item.Pass, v, callback)
end

function LivePrice.Get(p: string)
	local item = itemFor(p)
	if not item then return 0 end
	local value = item.Id ~= 0 and valuesByKey[ck(item.Id, item.Pass)] or nil
	if not value and item.Id ~= 0 then fetch(item.Id, item.Pass) end
	return if value then value.price or 0 else item.Robux
end

if RunService:IsStudio() and RunService:IsClient() then
	game:GetService("ReplicatedStorage"):GetAttributeChangedSignal("DebugPriceScale"):Connect(function()
		for _, value in pairs(valuesByKey) do
			value.at = -1_000_000_000
		end
		for k in pairs(valuesByKey2) do
			local assetId = tonumber(k:sub(2))
			if assetId then fetch(assetId, k:sub(1, 1) == "P") end
		end
	end)
end

if RunService:IsClient() then
	task.delay(4, function()
		itemFor("x2Cash")
		if not ProductCatalog then return end
		for _, item in ipairs(ProductCatalog.Items) do
			if ProductCatalog.PaidEnabled and item.Id ~= 0 and ProductCatalog.Supported(item) then
				fetch(item.Id, item.Pass)
				task.wait(0.2)
			end
		end

		while true do
			task.wait(300)
			for k, listeners in pairs(valuesByKey2) do
				if #listeners == 0 then continue end
				local flag = k:sub(1, 1) == "P"
				local assetId = tonumber(k:sub(2))
				if assetId then
					fetch(assetId, flag)
					task.wait(0.2)
				end
			end
		end
	end)
end

return LivePrice