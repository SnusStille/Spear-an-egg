local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local HuntNum = {}

function HuntNum.Text(p: number)
	p = math.max(1, tonumber(string.format("%.6g", p)) or p)

	local v
	if p < 10 then
		v = ("%.2f"):format(math.floor(p * 100 + 1e-6) / 100)
	elseif p < 100 then
		v = ("%.1f"):format(math.floor(p * 10 + 1e-6) / 10)
	elseif p < 1000 then
		v = tostring(math.floor(p + 1e-6))
	else
		v = NumberFormat.Abbreviate(p)
	end
	if v:find("%.") and not v:find("%a") then v = v:gsub("0+$", ""):gsub("%.$", "") end
	return "×" .. v
end

function HuntNum.Rating(p)
	if type(p) ~= "table" then return nil end
	local v
	local mutation = p.Mutation
	if
		type(mutation) == "table"
		and (mutation.Visual and mutation.Visual ~= "Normal" or mutation.Size and mutation.Size ~= "Normal")
	then
		local success, result = pcall(require(Shared:WaitForChild("AwakeningConfig")).Odds, mutation, p)
		if success and type(result) == "table" then v = result.combined end
	end
	if v == nil then
		local success, result = pcall(require(Shared:WaitForChild("RarityRatingConfig")).ForHatch, p)
		if success then v = result end
	end
	return if type(v) == "number" and v == v and v >= 2 and v < math.huge then v else nil
end
function HuntNum.Full(p: number)
	return require(Shared:WaitForChild("AwakeningConfig")).Commas(p)
end
local byTier = { Common = 0, Rare = 1, Epic = 2, Legendary = 3, Mythic = 4, Secret = 5, Divine = 5, Cosmic = 5 }

function HuntNum.LevelOf(data)
	local tier = data and (data.Tier or PetConfig.TierOf and PetConfig.TierOf(data)) or "Common"
	local v = byTier[tier] or 0
	local mutation = data and type(data.Mutation) == "table" and data.Mutation or nil
	local v2 = mutation ~= nil
		and (
			mutation.Visual and mutation.Visual ~= "Normal"
			or mutation.Size and mutation.Size ~= "Normal" and mutation.Size ~= "Big"
		)
	return math.min(5, v + (v2 and 1 or 0)), v >= 4 or v2 or data and data.IsNew == true
end
return HuntNum