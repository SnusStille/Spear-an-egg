local MutationConfig = {}

MutationConfig.Version = 1
MutationConfig.Enabled = true

MutationConfig.Sizes = {
	{ Id = "Normal", Order = 1, Scale = 1, Income = 1 },
	{ Id = "Big", Order = 2, Scale = 1.5, Income = 1.15 },
	{ Id = "Huge", Order = 3, Scale = 2.25, Income = 1.3 },
	{ Id = "Giant", Order = 4, Scale = 3.5, Income = 1.55 },
	{ Id = "Colossal", Order = 5, Scale = 5, Income = 1.9 },
	{ Id = "Titan", Order = 6, Scale = 7.5, Income = 2.5 },
}

-- Base (luck=1) size distribution: Normal 70%, Big 18%, Huge 8%,
-- Giant 3%, Colossal 0.8%, Titan 0.2%. Rebalanced 2026-12-28 per owner
-- request: previously 65%+ of pets grew a size mutation at base luck.
MutationConfig.GrowthBase = { 0.30, 0.40, 0.3333, 0.25, 0.20 }

MutationConfig.GrowthLuckSlope = { 0.075, 0.0984375, 0.121875, 0.1453125, 0.16875 }
MutationConfig.SizeLuckPower = 1.2

MutationConfig.Visuals = {
	{ Id = "Normal", Order = 1, Income = 1 },
	{ Id = "Golden", Order = 2, Income = 1.2 },
	{ Id = "Chrome", Order = 3, Income = 1.4 },
	{ Id = "Void", Order = 4, Income = 1.7 },
	{ Id = "Rainbow", Order = 5, Income = 2.3 },

	{ Id = "Astral", Order = 6, Income = 3, Name = "Universe" },
}

-- Base (luck=1) visual distribution: Normal 78%, Golden 12%, Chrome 6%,
-- Void 2.5%, Rainbow 1%, Astral 0.5%. Rebalanced 2026-12-28 per owner
-- request: Golden (32%) and Void (6.5%) dropped almost every throw.
MutationConfig.VisualBase = { 0.78, 0.12, 0.06, 0.025, 0.01, 0.005 }

MutationConfig.VisualLuckExponent = { 0, 0.03, 0.12, 0.26, 0.42, 0.45 }

MutationConfig.LuckSoftness = 40

MutationConfig.ConfirmSellMinSize = "Giant"
MutationConfig.ConfirmSellMinVisual = "Void"

MutationConfig.AutoLockMinSize = "Giant"
MutationConfig.AutoLockMinVisual = "Void"

local sizesById = {}
for _, size in ipairs(MutationConfig.Sizes) do
	sizesById[size.Id] = size
end
local visualsById = {}
for _, visual in ipairs(MutationConfig.Visuals) do
	visualsById[visual.Id] = visual
end

MutationConfig.DEFAULT_SIZE = "Normal"
MutationConfig.DEFAULT_VISUAL = "Normal"

function MutationConfig.GetSize(key: string?)
	return key and sizesById[key] or MutationConfig.Sizes[1]
end
function MutationConfig.GetVisual(key: string?)
	return key and visualsById[key] or MutationConfig.Visuals[1]
end
function MutationConfig.IsSize(value): boolean
	return type(value) == "string" and sizesById[value] ~= nil
end
function MutationConfig.IsVisual(value): boolean
	return type(value) == "string" and visualsById[value] ~= nil
end

function MutationConfig.Read(p)
	if type(p) ~= "table" then return "Normal", "Normal" end
	local s = if MutationConfig.IsSize(p.S) then p.S else "Normal"
	local v = if MutationConfig.IsVisual(p.V) then p.V else "Normal"
	return s, v
end

function MutationConfig.Pack(value: string?, value2: string?)
	local value3 = if MutationConfig.IsSize(value) and value ~= "Normal" then value else nil
	local value4 = if MutationConfig.IsVisual(value2) and value2 ~= "Normal" then value2 else nil
	if not value3 and not value4 then return nil end
	return { S = value3, V = value4 }
end

function MutationConfig.Multiplier(p: string?, p2: string?)
	return MutationConfig.GetSize(p).Income * MutationConfig.GetVisual(p2).Income
end
function MutationConfig.MultiplierOf(p)
	local v, v2 = MutationConfig.Read(p)
	return MutationConfig.Multiplier(v, v2)
end

function MutationConfig.Apply(value: number, p: string?, p2: string?): number
	local multiplier = MutationConfig.Multiplier(p, p2)
	if multiplier == 1 or type(value) ~= "number" or value ~= value or value <= 0 or value == math.huge then
		return value
	end
	local product = value * multiplier
	if product ~= product or product == math.huge then return value end
	local v = math.floor(math.log10(product)) - 5
	local v2 = 10 ^ v
	return math.floor(product / v2 + 0.5) * v2
end
function MutationConfig.ApplyOf(value: number, p)
	local v, v2 = MutationConfig.Read(p)
	return MutationConfig.Apply(value, v, v2)
end

function MutationConfig.MaxMultiplier()
	return MutationConfig.Sizes[#MutationConfig.Sizes].Income * MutationConfig.Visuals[#MutationConfig.Visuals].Income
end

function MutationConfig.IsEligible(props): boolean
	if not MutationConfig.Enabled or type(props) ~= "table" then return false end
	if props.Placeholder or props.Unreleased or props.Limited == true then return false end
	if props.WorldId == "Rift" then return false end
	return true
end

function MutationConfig.LuckG(value: number?)
	local value2 = if type(value) == "number" and value == value and value > 1 then value else 1
	local v = math.log(value2)
	local luckSoftness = MutationConfig.LuckSoftness
	if v <= 0 then return 0 end
	if v == math.huge then return luckSoftness end
	return v / (1 + v / luckSoftness)
end

function MutationConfig.LuckT(value: number?)
	return MutationConfig.LuckG(value) / MutationConfig.LuckSoftness
end

local function logit(x: number): number
	return math.log(x / (1 - x))
end
local function sigmoid(x: number): number
	return 1 / (math.exp(-x) + 1)
end

function MutationConfig.GrowthChain(value: number?)
	local v = MutationConfig.LuckG(value) ^ MutationConfig.SizeLuckPower
	local result = {}
	for i, v2 in ipairs(MutationConfig.GrowthBase) do
		result[i] = if v == 0 then v2 else sigmoid(logit(v2) + (MutationConfig.GrowthLuckSlope[i] or 0) * v)
	end
	return result
end

function MutationConfig.SizeChances(value: number?)
	local result = MutationConfig.GrowthChain(value)
	local result2 = {}
	local v = 1
	for i, size in ipairs(MutationConfig.Sizes) do
		local v2 = result[i] or 0
		result2[size.Id] = v * (1 - v2)
		v *= v2
	end
	return result2
end

function MutationConfig.VisualChances(value: number?)
	local luckG = MutationConfig.LuckG(value)
	local byId = {}
	local sum = 0
	for i, visual in ipairs(MutationConfig.Visuals) do
		local product = (MutationConfig.VisualBase[i] or 0)
			* math.exp((MutationConfig.VisualLuckExponent[i] or 0) * luckG)
		byId[visual.Id] = product
		sum += product
	end
	local result = {}
	for k, v in pairs(byId) do
		result[k] = if sum > 0 then v / sum elseif k == "Normal" then 1 else 0
	end
	return result
end

function MutationConfig.ModifierChances(value: number?)
	local normal = MutationConfig.SizeChances(value).Normal
	local normal2 = MutationConfig.VisualChances(value).Normal
	return 1 - normal * normal2, (1 - normal) * (1 - normal2)
end

function MutationConfig.Roll(object: Random, value: number?)
	local result = MutationConfig.GrowthChain(value)
	local i = 1
	local result2 = {}
	while i < #MutationConfig.Sizes and object:NextNumber() < (result[i] or 0) do
		i += 1
		table.insert(result2, MutationConfig.Sizes[i].Id)
	end

	local result3 = MutationConfig.VisualChances(value)
	local number = object:NextNumber()
	local id = "Normal"
	for _, visual in ipairs(MutationConfig.Visuals) do
		number -= result3[visual.Id] or 0
		if number < 0 then
			id = visual.Id
			break
		end
	end

	return MutationConfig.Sizes[i].Id, id, result2
end

function MutationConfig.VisualName(key: string?)
	local visual = key and visualsById[key]
	return if visual then visual.Name or visual.Id else "Normal"
end

function MutationConfig.FullName(p: string, key: string?, key2: string?): string
	local list = {}
	if key and key ~= "Normal" and sizesById[key] then table.insert(list, key) end
	if key2 and key2 ~= "Normal" and visualsById[key2] then
		table.insert(list, MutationConfig.VisualName(key2))
	end
	table.insert(list, p)
	return table.concat(list, " ")
end

MutationConfig.QuietBigWorlds = {
	Jungle = true,
	Lagoon = true,
	Frostpeak = true,
	Primeval = true,
	Abyss = true,
	JadeRuins = true,
	Paradise = true,
	Umbral = true,
	Wasteland = true,
	Celestial = true,
	ShatteredReality = true,
}

function MutationConfig.SilentCreature(p: string?, value: string?): boolean
	if type(value) ~= "string" or not MutationConfig.QuietBigWorlds[value] then return false end
	return MutationConfig.GetSize(p).Order > MutationConfig.GetSize("Huge").Order
end

function MutationConfig.ShouldAutoLock(p): boolean
	local v, v2 = MutationConfig.Read(p)
	return MutationConfig.GetSize(v).Order >= MutationConfig.GetSize(MutationConfig.AutoLockMinSize).Order
		or MutationConfig.GetVisual(v2).Order >= MutationConfig.GetVisual(MutationConfig.AutoLockMinVisual).Order
end

function MutationConfig.NeedsSellConfirm(p): boolean
	local v, v2 = MutationConfig.Read(p)
	return MutationConfig.GetSize(v).Order >= MutationConfig.GetSize(MutationConfig.ConfirmSellMinSize).Order
		or MutationConfig.GetVisual(v2).Order >= MutationConfig.GetVisual(MutationConfig.ConfirmSellMinVisual).Order
end

return MutationConfig