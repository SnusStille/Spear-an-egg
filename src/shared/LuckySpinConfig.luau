local ShopBindings = require(script.Parent:WaitForChild("ShopBindings"))
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EconomyConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EconomyConfig"))

local LuckySpinConfig = {}

LuckySpinConfig.FreeCooldown = 86400
LuckySpinConfig.LuckCharges = 3
LuckySpinConfig.LuckMultiplier = 100

LuckySpinConfig.ChargedLuckCap = 10000

LuckySpinConfig.Products = {
	{ Key = "Spin1", Spins = 1, Robux = 39, ProductId = ShopBindings.Products.Spin1 },
	{ Key = "Spin3", Spins = 3, Robux = 99, ProductId = ShopBindings.Products.Spin3 },
}
LuckySpinConfig.PaidEnabled = false

LuckySpinConfig.PaidSales = false

LuckySpinConfig.JackpotSpearId = "Celestial_Spear"
LuckySpinConfig.LockedText = "Opens when the exclusive Jackpot spear arrives!"

LuckySpinConfig.DuplicateJackpot = { Spins = 3, LuckCharges = 6 }
function LuckySpinConfig.SpinsEnabled(): boolean
	return LuckySpinConfig.JackpotSpearId ~= nil
end

LuckySpinConfig.Icons = {
	Cash2 = "rbxassetid://125686401597950",
	Cash3 = "rbxassetid://138172388206872",
	Cash4 = "rbxassetid://121793730957551",
	Power = "rbxassetid://98063391963069",
	Ticket = "rbxassetid://97632556710715",
	Luck = "rbxassetid://123943967318800",
	Jackpot = "rbxassetid://100795648556221",
	JackpotLarge = "rbxassetid://78088963459050",
}

LuckySpinConfig.Slices = {
	{
		Key = "Jackpot",
		Kind = "Jackpot",
		Name = "Celestial Spear",
		Short = "Celestial Spear",
		Segment = 1,
		Weight = 2,
		Count = 1,
		Icon = "Jackpot",
		Color = Color3.fromRGB(255, 196, 40),
	},
	{
		Key = "CashS",
		Kind = "Cash",
		Name = "Cash",
		Short = "Cash",
		Segment = 2,
		Weight = 29,
		Seconds = 300,
		Icon = "Cash2",
		Color = Color3.fromRGB(150, 70, 230),
	},
	{
		Key = "PowerS",
		Kind = "Power",
		Name = "Power",
		Short = "Power",
		Segment = 3,
		Weight = 20,
		LevelUps = 2,
		TrainSeconds = 60,
		Icon = "Power",
		Color = Color3.fromRGB(64, 96, 236),
	},
	{
		Key = "Bonus",
		Kind = "Spins",
		Name = "Bonus Spin",
		Short = "+1 Spin",
		Segment = 4,
		Weight = 7,
		Count = 1,
		Icon = "Ticket",
		Color = Color3.fromRGB(196, 64, 214),
	},
	{
		Key = "CashL",
		Kind = "Cash",
		Name = "Big Cash",
		Short = "Big Cash",
		Segment = 5,
		Weight = 8,
		Seconds = 2700,
		Icon = "Cash4",
		Color = Color3.fromRGB(118, 50, 200),
	},
	{
		Key = "PowerM",
		Kind = "Power",
		Name = "Big Power",
		Short = "Big Power",
		Segment = 6,
		Weight = 9,
		LevelUps = 6,
		TrainSeconds = 180,
		Icon = "PowerBig",
		Color = Color3.fromRGB(52, 74, 210),
	},
	{
		Key = "Luck",
		Kind = "Luck",
		Name = "x100 Luck",
		Short = "x100 Luck",
		Segment = 7,
		Weight = 7,
		Count = 3,
		Icon = "Luck",
		Color = Color3.fromRGB(40, 196, 236),
	},
	{
		Key = "CashM",
		Kind = "Cash",
		Name = "More Cash",
		Short = "More Cash",
		Segment = 8,
		Weight = 18,
		Seconds = 900,
		Icon = "Cash3",
		Color = Color3.fromRGB(150, 70, 230),
	},
}
LuckySpinConfig.SegmentCount = 8
LuckySpinConfig.SegmentAngle = 360 / LuckySpinConfig.SegmentCount

function LuckySpinConfig.TotalWeight()
	local sum = 0
	for _, slice in ipairs(LuckySpinConfig.Slices) do
		sum += slice.Weight
	end
	return sum
end
function LuckySpinConfig.Chance(key: number)
	local slice = LuckySpinConfig.Slices[key]
	return if slice then slice.Weight / LuckySpinConfig.TotalWeight() else 0
end

function LuckySpinConfig.LandingRotation(key: number)
	local slice = LuckySpinConfig.Slices[key]
	return -((slice.Segment - 1) * LuckySpinConfig.SegmentAngle)
end

function LuckySpinConfig.SliceAtRotation(x: number)
	local segment = math.floor((-x % 360 + LuckySpinConfig.SegmentAngle / 2) / LuckySpinConfig.SegmentAngle)
		% LuckySpinConfig.SegmentCount
		+ 1
	for i, slice in ipairs(LuckySpinConfig.Slices) do
		if slice.Segment == segment then return i end
	end
	return nil
end

local segmentSet = {}
local sum = 0
for _, slice in ipairs(LuckySpinConfig.Slices) do
	assert(
		not segmentSet[slice.Segment] and slice.Segment >= 1 and slice.Segment <= LuckySpinConfig.SegmentCount,
		"LuckySpinConfig: bad Segment " .. slice.Key
	)
	segmentSet[slice.Segment] = true
	sum += slice.Weight
end
assert(math.abs(sum - 100) < 1e-6, "LuckySpinConfig: weights must total 100")

local function cashFloor(x: number): number
	return x * 0.5 + 2
end
function LuckySpinConfig.CashFor(seconds: number, value: number, value2: number): number
	local max = math.max(value or 0, cashFloor(value2 or 1))
	return math.floor(max * seconds)
end
function LuckySpinConfig.PowerFor(levelUps: number, value: number): number
	local clamped = math.max(1, math.floor(value or 1))
	return math.floor(EconomyConfig.PowerForLevelUp(clamped) * levelUps)
end

function LuckySpinConfig.PowerForTraining(trainSeconds: number, p: number?)
	local PowerConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PowerConfig"))
	return PowerConfig.ForTrainingSeconds(math.max(1, tonumber(p) or 1), trainSeconds)
end
function LuckySpinConfig.AmountFor(data, value: number, value2: number, p: number?)
	if data.Kind == "Cash" then return LuckySpinConfig.CashFor(data.Seconds, value, value2) end
	if data.Kind == "Power" then
		local PowerConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PowerConfig"))
		if PowerConfig.DirectPower and data.TrainSeconds then
			return LuckySpinConfig.PowerForTraining(data.TrainSeconds, p)
		end
		return LuckySpinConfig.PowerFor(data.LevelUps, value2)
	elseif data.Kind == "Spins" or data.Kind == "Luck" or data.Kind == "Jackpot" then
		return data.Count or 1
	end

	return 0
end

return LuckySpinConfig