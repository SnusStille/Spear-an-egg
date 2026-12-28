local EconomyConfig = require(script.Parent:WaitForChild("EconomyConfig"))

local TrainingConfig = {}

TrainingConfig.Machines = {}
for i = 1, EconomyConfig.Machine.MaxLevel do
	table.insert(TrainingConfig.Machines, {
		Level = i,
		Name = EconomyConfig.MachineName(i),
		Interval = EconomyConfig.Machine.Interval,
		ThrowInterval = EconomyConfig.Machine.ThrowInterval or EconomyConfig.Machine.Interval,
		XPPerThrow = EconomyConfig.MachineXP(i),
		PowerPerThrow = 0,
		Cost = if i > 1 then EconomyConfig.MachineCost(i) else nil,
	})
end

function TrainingConfig.XPToNext(p: number)
	return EconomyConfig.XPToNext(p)
end

function TrainingConfig.GetMachine(value: number?)
	local machines = TrainingConfig.Machines
	return machines[math.clamp(value or 1, 1, #machines)]
end

function TrainingConfig.GetNextMachine(value: number?)
	return TrainingConfig.Machines[(value or 1) + 1]
end

TrainingConfig.AnimLength = 0.9
TrainingConfig.ReleaseTime = 0.31
TrainingConfig.RegrabTime = 0.6
TrainingConfig.FlightTime = 0.2
TrainingConfig.StartDelay = 0.95

TrainingConfig.ZoneTolerance = 0.75

TrainingConfig.AutoTrain = {
	Enabled = true,
	RateMult = 1,
	StartDelay = 1,
	Transparency = 0.6,
	Label = "AUTO TRAINING",
	ViewDistance = 170,
}

return TrainingConfig