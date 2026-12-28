local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local EggMutationLooks = require(Shared:WaitForChild("EggMutationLooks"))

local EncounterOutcome = {}

local function order(rarity: string)
	local success, rarity2 = pcall(PetConfig.GetRarity, rarity)
	return success and rarity2 and rarity2.Id == rarity and rarity2.Order or 1
end

function EncounterOutcome.RealRarity(data)
	local hatch = type(data) == "table" and data.Hatch
	if type(hatch) == "table" then
		if type(hatch.Rarity) == "string" and order(hatch.Rarity) > 0 then
			return hatch.Rarity
		end
		local success, result = pcall(PetConfig.TierOf, hatch)
		if success and type(result) == "string" then return result end
	end
	return "Common"
end

function EncounterOutcome.Describe(data)
	local rarity = EncounterOutcome.RealRarity(data)

	local tutorialEncounter = type(data) == "table" and data.TutorialEncounter
	if
		type(tutorialEncounter) == "table"
		and type(tutorialEncounter.Eggs) == "table"
		and #tutorialEncounter.Eggs == 3
		and type(tutorialEncounter.Token) == "string"
	then
		local eggs = {}
		for i, egg in ipairs(tutorialEncounter.Eggs) do
			local look
			if type(egg) == "table" and type(egg.look) == "string" and EggMutationLooks.Defs[egg.look] then
				look = egg.look
			else
				look = "Normal"
			end
			eggs[i] = {
				rarity = type(egg) == "table" and type(egg.rarity) == "string" and egg.rarity or rarity,
				look = look,
				size = "Normal",
			}
		end
		return {
			kind = "Tutorial",
			eggs = eggs,
			default = tutorialEncounter.Default or 2,
			tutorial = tutorialEncounter,
			enc = tutorialEncounter,
		}
	end

	local eggEncounter = type(data) == "table" and data.EggEncounter

	if type(eggEncounter) == "table" and type(eggEncounter.Eggs) == "table" and #eggEncounter.Eggs >= 3 then
		local eggs = {}
		local hunt = false
		for i, egg in ipairs(eggEncounter.Eggs) do
			local isTable = type(egg) == "table"
			eggs[i] = {
				rarity = isTable and type(egg.rarity) == "string" and egg.rarity or rarity,
				look = if isTable and type(egg.look) == "string" and EggMutationLooks.Defs[egg.look]
					then egg.look
					else "Normal",
				size = if isTable and type(egg.size) == "string" and EggMutationLooks.SizeScale[egg.size]
					then egg.size
					else "Normal",
				hunt = if isTable and egg.hunt == true then true else nil,

				tier = if isTable and type(egg.tier) == "string" then egg.tier else nil,
				top = if isTable and egg.top == true then true else nil, special =
					if isTable and egg.special == true then true else nil,
			}
			if eggs[i].hunt then hunt = true end
		end
		local hunt7 = if type(eggEncounter.Hunt7) == "table" and #eggs > 3 then eggEncounter.Hunt7 else nil
		local v

		if hunt7 then
			v = {
				kind = hunt and "EggHunt" or "Hunt7:" .. tostring(hunt7.Kind), eggs = eggs, default = eggEncounter.Default
					or math.ceil(#eggs / 2),
				enc = eggEncounter, autoBest = eggEncounter.AutoBest == true, hunt = hunt, hunt7 = hunt7,
			}
		else
			v = {
				kind = hunt and "EggHunt" or EncounterOutcome.KindOf(eggs),
				eggs = eggs,
				default = eggEncounter.Default or 2,
				enc = eggEncounter,
				autoBest = eggEncounter.AutoBest == true,
				hunt = hunt,
			}
		end

		return v
	end

	local visual, size = "Normal", "Normal"
	local mutation = type(data) == "table" and type(data.Hatch) == "table" and data.Hatch.Mutation
	if type(mutation) == "table" then
		if type(mutation.Visual) == "string" and EggMutationLooks.Defs[mutation.Visual] then
			visual = mutation.Visual
		end
		if type(mutation.Size) == "string" and EggMutationLooks.SizeScale[mutation.Size] then
			size = mutation.Size
		end
	end
	local eggs = {
		{ rarity = rarity, look = visual, size = size },
		{ rarity = rarity, look = visual, size = size },
		{ rarity = rarity, look = visual, size = size },
	}
	local flightEncounterScenario
	if RunService:IsStudio() then
		flightEncounterScenario = ReplicatedStorage:GetAttribute("FlightEncounterScenario")
	end
	local flightEncounterMutation = ReplicatedStorage:GetAttribute("FlightEncounterMutation")
	if
		type(flightEncounterMutation) ~= "string"
		or not EggMutationLooks.Defs[flightEncounterMutation]
		or flightEncounterMutation == "Normal"
	then
		flightEncounterMutation = nil
	end
	if flightEncounterScenario == "Mixed" then
		eggs[1].rarity, eggs[3].rarity = "Common", "Epic"
	elseif flightEncounterScenario == "Mutated" then
		eggs[3] = { rarity = "Legendary", look = flightEncounterMutation or "Golden", size = "Big" }
	elseif flightEncounterScenario == "Exceptional" then
		eggs[1] = { rarity = "Mythic", look = flightEncounterMutation or "Astral", size = "Huge" }
		eggs[2].rarity, eggs[3].rarity = "Rare", "Rare"
	end
	return { kind = EncounterOutcome.KindOf(eggs), eggs = eggs, default = 2, test = flightEncounterScenario ~= nil }
end

function EncounterOutcome.KindOf(eggs): string
	local flag, flag2, flag3 = false, false, false
	for _, egg in ipairs(eggs) do
		if EggMutationLooks.IsSpecial(egg.look) then
			flag = true
			if egg.look == "Astral" or egg.look == "Rainbow" or order(egg.rarity) >= 5 then
				flag2 = true
			end
		end
		if egg.rarity ~= eggs[1].rarity then flag3 = true end
	end
	if flag2 then return "Exceptional" end
	if flag then return "Mutated" end
	if flag3 then return "Mixed" end
	return "Identical"
end

function EncounterOutcome.RarityStyle(p: string)
	local success, rarity = pcall(PetConfig.GetRarity, p)
	if not success or not rarity then
		return p, Color3.new(1, 1, 1), Color3.new(1, 1, 1), Color3.fromRGB(18, 18, 22)
	end

	return rarity.Id, rarity.Color, rarity.Text or rarity.Color, rarity.Dark or Color3.fromRGB(18, 18, 22)
end

return EncounterOutcome