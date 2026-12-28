local EventRewardConfig = {}

EventRewardConfig.Spear = { SpearId = "Starpiercer_Spear" }

EventRewardConfig.Creature = {
	PetId = "Rift_7",
	OwnBonusPct = 150,
	GlobalIncomePct = 10,
	LuckPct = 50,
}

local function num(pct, p, p2): boolean
	return type(pct) == "number" and pct == pct and pct >= p and pct <= p2
end

function EventRewardConfig.IncomeMult(flag: boolean)
	local globalIncomePct = EventRewardConfig.Creature.GlobalIncomePct
	if flag and num(globalIncomePct, 0, 1000) then
		return 1 + globalIncomePct / 100
	end
	return 1
end

function EventRewardConfig.LuckMult(flag: boolean)
	local luckPct = EventRewardConfig.Creature.LuckPct
	if flag and num(luckPct, 0, 1000) then
		return 1 + luckPct / 100
	end
	return 1
end

function EventRewardConfig.OwnsCreature(items): boolean
	if type(items) ~= "table" then return false end
	local petId = EventRewardConfig.Creature.PetId
	for _, item in pairs(items) do
		if type(item) == "table" and item.Id == petId then return true end
	end
	return false
end

return EventRewardConfig