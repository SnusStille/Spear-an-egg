-- Only enter IDs verified in Creator Dashboard for this universe. Zero means unlinked.
-- These are catalog IDs, never API keys. Developer products are receipt-only.
local OwnerConfig = require(script.Parent:WaitForChild("OwnerConfig"))
local settings = game:GetService("ReplicatedStorage")
-- The offline installer substitutes only verified numeric catalog IDs in a new copy.
local linked = {} -- STILLEDEV_CATALOG
local checkout = settings:GetAttribute("StilleCheckout")
local checkoutApproved = checkout == true or (checkout == nil and linked.Enabled == true)
local correctOwner = game.CreatorType == Enum.CreatorType.User and game.CreatorId == OwnerConfig.GetOwnerUserId()
local correctUniverse = game.GameId == 10796398333 and correctOwner

local passes = {
	x2Cash = 0,
	x2Power = 0,
	x2Luck = 0,
	AutoSkip = 0,
	AutoTrain = 0,
	VIP = 0,
	x2Speed = 0,
}

local products = {
	SantaEgg1 = 0,
	SantaEgg3 = 0,
	SantaEgg10 = 0,
	SantaEgg50 = 0,
	Cash1 = 0,
	Cash2 = 0,
	Cash3 = 0,
	Cash4 = 0,
	Power1 = 0,
	Power2 = 0,
	Power3 = 0,
	RiftEgg1 = 0,
	RiftEgg3 = 0,
	RiftEgg10 = 0,
	RiftEgg50 = 0,
	Exclusive_Rift_3 = 0,
	Exclusive_Rift_4 = 0,
	Exclusive_Rift_5 = 0,
	Exclusive_Rift_6 = 0,
	MachineLevel = 0,
	TrainingPotion = 0,
	LuckPotion = 0,
	Spin1 = 0,
	Spin3 = 0,
	VoidIntro1 = 0,
	VoidBundle3 = 0,
	VoidBundle8 = 0,
	VoidBundle30 = 0,
	VoidBundle50 = 0,
	OfflineX2 = 0,
	StarterPack = 0,
	AutoTrain = 0,
	Gift_x2Cash = 0,
	Gift_x2Power = 0,
	Gift_x2Luck = 0,
	Gift_Cash1 = 0,
	Gift_Cash2 = 0,
	Gift_Cash3 = 0,
	Gift_Cash4 = 0,
	Gift_Power1 = 0,
	Gift_Power2 = 0,
	Gift_Power3 = 0,
	Gift_RiftEgg1 = 0,
	Gift_RiftEgg3 = 0,
	Gift_RiftEgg10 = 0,
	Gift_RiftEgg50 = 0,
	Gift_TrainingPotion = 0,
	Gift_LuckPotion = 0,
	Gift_Spin1 = 0,
	Gift_Spin3 = 0,
	Gift_VoidBundle3 = 0,
	Gift_VoidBundle8 = 0,
	Gift_VoidBundle30 = 0,
	Gift_VoidBundle50 = 0,
	Gift_AutoSkip = 0,
	Gift_VIP = 0,
	Gift_AutoTrain = 0,
	Gift_x2Speed = 0,
	TrainX50 = 0,
}

-- Place attributes survive a Rojo source sync. Expose only supported items.
for _, key in { "x2Cash", "x2Power", "AutoSkip", "AutoTrain" } do
	passes[key] = settings:GetAttribute("StillePass_" .. key) or linked[key] or passes[key]
end
for _, key in {
	"SantaEgg1", "SantaEgg3", "SantaEgg10", "SantaEgg50",
	"Cash1", "Cash2", "Cash3", "Cash4", "Power1", "Power2", "Power3", "TrainingPotion",
	"Exclusive_Rift_3", "Exclusive_Rift_4", "Exclusive_Rift_5", "Exclusive_Rift_6",
} do
	products[key] = settings:GetAttribute("StilleProduct_" .. key) or linked[key] or products[key]
end

-- Fail closed for staging, invalid or ambiguous IDs. Keep saved player data intact.
local function validated(ids)
	local counts = {}
	for _, id in pairs(ids) do
		if type(id) == "number" and id > 0 and id < 2 ^ 53 and id % 1 == 0 then
			counts[id] = (counts[id] or 0) + 1
		end
	end
	for key, id in pairs(ids) do
		if not correctUniverse or type(id) ~= "number" or id ~= id or counts[id] ~= 1 then
			ids[key] = 0
		end
	end
	return table.freeze(ids)
end

return table.freeze({
	PassCheckout = correctUniverse and checkoutApproved and not game:GetService("RunService"):IsStudio(),
	Passes = validated(passes),
	Products = validated(products),
})
