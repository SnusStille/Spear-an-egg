local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyConfig = require(Shared:WaitForChild("EconomyConfig"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))

local PowerConfig = {}

PowerConfig.DirectPower = true

PowerConfig.PerHit = {
	1, 2, 4, 10, 33, 2500, 22000, 18000000, 2400000000,
	3000000000000, 5000000000000000, 2e17, 6e19, 2.500001e22, 1.1e25, 3e26, 1.1e28, 2.6e28,
}

PowerConfig.ProposedPerHit = {
	1, 2, 3, 5, 30, 7500, 15000000, 150000000, 2500000000, 1800000000000, 20000000000000, 2.5e16, 1e18, 4e20, 1.5e23,
}

function PowerConfig.PerHitAt(p: number?)
	local perHit = if EconomyConfig.ProposedEconomy then PowerConfig.ProposedPerHit else PowerConfig.PerHit
	local clamped = math.clamp(math.floor(tonumber(p) or 1), 1, #perHit)
	return perHit[clamped]
end

function PowerConfig.PerSecond(p: number?)
	return PowerConfig.PerHitAt(p) / EconomyConfig.Machine.Interval
end

function PowerConfig.ForTrainingSeconds(seconds: number?, p: number): number
	local clamped = math.max(0, math.floor((tonumber(p) or 0) / EconomyConfig.Machine.Interval))
	return math.floor(PowerConfig.PerHitAt(math.max(1, tonumber(seconds) or 1)) * clamped)
end

function PowerConfig.PlayableWorlds()
	local zones = {}
	for _, zone in ipairs(ZoneConfig.Zones) do
		if not PetConfig.WorldHasRealPets(zone.Id) then
			break
		end
		table.insert(zones, zone)
	end
	return zones
end

function PowerConfig.Requirement(p: string)
	return EconomyConfig.WorldUnlockPower(p)
end

function PowerConfig.ReachIndex(p: number)
	local foundIndex = 1
	for i, v in ipairs(PowerConfig.PlayableWorlds()) do
		if (tonumber(p) or 0) >= EconomyConfig.WorldUnlockPower(v.Id) then foundIndex = i end
	end
	return foundIndex
end

function PowerConfig.NextWorld(p: number)
	local foundWorldUnlockPower = 0
	for _, v in ipairs(PowerConfig.PlayableWorlds()) do
		local worldUnlockPower = EconomyConfig.WorldUnlockPower(v.Id)
		if worldUnlockPower > (tonumber(p) or 0) then
			return v, worldUnlockPower, foundWorldUnlockPower
		end
		foundWorldUnlockPower = worldUnlockPower
	end
	return nil, 0, foundWorldUnlockPower
end

PowerConfig.Migration = {
	Enabled = false,
	Version = 1,
}

function PowerConfig.Migrate(self, flag: boolean?)
	if type(self) ~= "table" then return 0 end
	if not PowerConfig.Migration.Enabled and not flag then return 0 end
	if type(self.Flags) ~= "table" then self.Flags = {} end
	if (tonumber(self.Flags.PowerDirect) or 0) >= PowerConfig.Migration.Version then return 0 end
	local partialLevelPower = PowerConfig.PartialLevelPower(self.Level, self.XP)
	if self.Flags.PowerDirectFrom == nil then
		self.Flags.PowerDirectFrom = { L = self.Level, X = self.XP, P = self.Power, A = partialLevelPower }
	end
	if partialLevelPower > 0 then
		local power = tonumber(self.Power) or 0
		local power2 = power + partialLevelPower
		if power2 ~= power2 or power2 == math.huge then power2 = power end
		self.Power = math.min(power2, 1e300)
	end
	self.Flags.PowerDirect = PowerConfig.Migration.Version
	return partialLevelPower
end

function PowerConfig.PartialLevelPower(level: number, xp: number): number
	local clamped = math.max(1, math.floor(tonumber(level) or 1))
	local xpToNext = EconomyConfig.XPToNext(clamped)
	local v = tonumber(xp) or 0
	if xpToNext <= 0 or v <= 0 or v ~= v then return 0 end
	return math.floor(math.clamp(v / xpToNext, 0, 1) * EconomyConfig.PowerForLevelUp(clamped))
end

return PowerConfig