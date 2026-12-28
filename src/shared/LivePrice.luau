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

local function fetch(assetId: number, flag: boolean)
	if assetId == 0 or not RunService:IsClient() then return end
	local result = ck(assetId, flag)
	local value = valuesByKey[result]
	if set[result] or value and os.clock() - value.at < 900 then return end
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
		if price and price >= 0 then
			local value = valuesByKey[result]
			valuesByKey[result] = { price = price, at = os.clock() }
			if not value or value.price ~= price then fire(result, price) end
		end
	end)
end

function LivePrice.BindId(id: number, pass: boolean, p: number, callback)
	local key = ck(id, pass)
	local value = valuesByKey[key]
	pcall(callback, if value then value.price else p)
	if id == 0 then return end
	valuesByKey2[key] = valuesByKey2[key] or {}
	table.insert(valuesByKey2[key], callback)
	fetch(id, pass)
end

function LivePrice.Bind(p: string, p2: number?, callback)
	local item = itemFor(p)
	local v = p2 or item and item.Robux or 0
	if not item or item.Id == 0 then
		pcall(callback, v)
		return
	end
	LivePrice.BindId(item.Id, item.Pass, v, callback)
end

function LivePrice.Get(p: string)
	local item = itemFor(p)
	if not item then return 0 end
	local value = item.Id ~= 0 and valuesByKey[ck(item.Id, item.Pass)] or nil
	if not value and item.Id ~= 0 then fetch(item.Id, item.Pass) end
	return if value then value.price else item.Robux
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
			if item.Id ~= 0 and item.Kind ~= "Blocked" then
				fetch(item.Id, item.Pass)
				task.wait(0.2)
			end
		end

		while true do
			task.wait(900)
			for k in pairs(valuesByKey2) do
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