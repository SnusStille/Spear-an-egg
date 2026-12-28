local ThrowConfig = {}

ThrowConfig.UseTestPower = false
ThrowConfig.TestPower = 100
ThrowConfig.BaseDistance = 60
ThrowConfig.DistancePerPower = 1.6
ThrowConfig.MinDistance = 40
ThrowConfig.EndMargin = 15
ThrowConfig.SideMargin = 10

ThrowConfig.ReleaseTime = 0.89

ThrowConfig.FlightTimeBase = 1.2
ThrowConfig.FlightTimeLog = 1.2
ThrowConfig.FlightTimeLogScale = 110
ThrowConfig.FlightTimeMin = 1.6
ThrowConfig.FlightTimeMax = 7

ThrowConfig.FlightMaxSpeed = 1150
ThrowConfig.FlightTimeHardMax = 9.5
ThrowConfig.ImpactBeat = 1
ThrowConfig.EggDuration = 4.9
ThrowConfig.LandHoldTime = ThrowConfig.ImpactBeat + ThrowConfig.EggDuration
ThrowConfig.CameraReturnTime = 0.95
ThrowConfig.CameraReturnPerStud = 1 / 700
ThrowConfig.CameraReturnMax = 2.2
ThrowConfig.Cooldown = 0.25

ThrowConfig.ApexBase = 6
ThrowConfig.ApexMax = 64
ThrowConfig.ApexScale = 700
ThrowConfig.ApexPerStud = 0.12
ThrowConfig.CeilingMargin = 40

ThrowConfig.SceneryTop = {
	Meadow = 146,
	Forest = 168,
	Desert = 156,
	Volcano = 198,
	Savanna = 152,
	Jungle = 170,
	Lagoon = 119,
	Frostpeak = 235,
	Primeval = 164,
	Abyss = 175,
	JadeRuins = 205,
	Paradise = 136,
	Umbral = 246,
	Wasteland = 199,
	Celestial = 239,
	ShatteredReality = 246,
}

ThrowConfig.EmbedDepth = 1.1
ThrowConfig.LandedLifetime = 10
ThrowConfig.DefaultSpearId = "Master_Spear"

ThrowConfig.ReleaseOffset = CFrame.new(1.753, 1.849, -2.124)

ThrowConfig.MeterMax = 20
ThrowConfig.MeterHalfPeriod = 1.05
ThrowConfig.MeterCurve = 1.25
ThrowConfig.MeterTolerance = 0.6

ThrowConfig.PerfectWindowScale = 1.3
ThrowConfig.MinStrength = 0.3

ThrowConfig.MaxMultiplier = 10
ThrowConfig.MultiplierBase = 0.1

ThrowConfig.MultiplierCurve = {
	{ 0, 1 },
	{ 0.16, 2 },
	{ 0.32, 3 },
	{ 0.48, 5 },
	{ 0.62, 7 },
	{ 0.76, 8 },
	{ 0.95, 9 },
}

ThrowConfig.PowerBonusNormalize = 2
ThrowConfig.MeterRatings = {
	{
		Min = 20,
		Text = "PERFECT!",
		Bonus = 1,
		Color = Color3.fromRGB(126, 240, 88),
		Stroke = Color3.fromRGB(28, 92, 22),
	},
	{
		Min = 16,
		Text = "GREAT!",
		Bonus = 0.75,
		Color = Color3.fromRGB(184, 236, 72),
		Stroke = Color3.fromRGB(56, 92, 18),
	},
	{
		Min = 10,
		Text = "GOOD!",
		Bonus = 0.5,
		Color = Color3.fromRGB(255, 216, 66),
		Stroke = Color3.fromRGB(110, 80, 10),
	},
	{ Min = 5, Text = "OKAY", Bonus = 0.25, Color = Color3.fromRGB(255, 160, 60), Stroke = Color3.fromRGB(110, 50, 10) },
	{ Min = 0, Text = "POOR", Bonus = 0.1, Color = Color3.fromRGB(255, 92, 72), Stroke = Color3.fromRGB(100, 20, 14) },
}

ThrowConfig.DrawDelay = 0.02
ThrowConfig.GrabTime = 0.2
ThrowConfig.PreThrowTime = 0.47

ThrowConfig.BackOffset = CFrame.new(
	0.436485291, 0.486344337, 0.548675537,
	0.839794815, 0.112794109, -0.531057358,
	-0.529919267, -0.0423494875, -0.846989989,
	-0.118025512, 0.992715716, 0.0242068581
)
ThrowConfig.HandOffset = CFrame.new(0, -0.16, 0)

ThrowConfig.PerfectReleaseTime = 2.65
ThrowConfig.PerfectGrabTime = 2.4
ThrowConfig.PerfectLift = 9.6
ThrowConfig.PerfectReleaseOffset = ThrowConfig.ReleaseOffset + Vector3.new(0, ThrowConfig.PerfectLift, 0)

function ThrowConfig.PerfectEnabled(): boolean
	local success, result = pcall(function()
		return require(script.Parent:WaitForChild("AnimationIds"))
	end)
	local spearThrowPerfect = success and result and result.SpearThrowPerfect
	if type(spearThrowPerfect) == "string" and spearThrowPerfect ~= "" then return true end
	return game:GetService("RunService"):IsStudio()
end

ThrowConfig.ClaimTimeout = 60

ThrowConfig.ZoneTolerance = 1.5

ThrowConfig.CelestialReleaseTime = 2.05
ThrowConfig.CelestialGrabTime = 0.03
ThrowConfig.CelestialReleaseOffset = CFrame.new(0, 6.5, -1.25)

ThrowConfig.BackRefButt = 3.6

ThrowConfig.TwinsBackR = CFrame.new(-0.425, 0.98, 0.7, 0.829, 0, 0.5592, 0.5592, 0, -0.829, 0, 1, 0)
ThrowConfig.TwinsBackL = CFrame.new(0.425, 0.98, 0.78, 0.829, 0, -0.5592, -0.5592, 0, -0.829, 0, 1, 0)
ThrowConfig.HandOffsetL = CFrame.new(0, -0.16, 0)
ThrowConfig.TwinsReleaseTime = 2.1
ThrowConfig.TwinsGrabTime = 0.03
ThrowConfig.TwinsReleaseOffset = CFrame.new(-0.14, 1, -2.1)

local cross = (-Vector3.new(0.9135454, 0.40673664, 0)):Cross(Vector3.new(-0.40673664, 0.9135454, 0))
ThrowConfig.HeavyBack = CFrame.fromMatrix(
	Vector3.new(0.15, 0.32, 0.78),
	Vector3.new(-0.40673664, 0.9135454, 0),
	cross,
	-Vector3.new(0.9135454, 0.40673664, 0)
)

ThrowConfig.WyrmBack = CFrame.fromMatrix(
	Vector3.new(0.05, 0.3, 1.08),
	Vector3.new(0.76604444, -0.64278764, 0),
	(-Vector3.new(0.64278764, 0.76604444, 0)):Cross(Vector3.new(0.76604444, -0.64278764, 0)),
	-Vector3.new(0.64278764, 0.76604444, 0)
)

function ThrowConfig.BackC0(instance)
	local twinsSide = instance and instance:GetAttribute("TwinsSide")
	if twinsSide == "R" then
		return ThrowConfig.TwinsBackR
	elseif twinsSide == "L" then
		return ThrowConfig.TwinsBackL
	end
	if instance and instance:GetAttribute("WeaponClass") == "heavy" then
		return ThrowConfig.HeavyBack
	end
	if instance and instance:GetAttribute("WeaponClass") == "wyrm" then
		return ThrowConfig.WyrmBack
	end
	local tipOffset = instance and instance:GetAttribute("TipOffset")
	local buttOffset = instance and instance:GetAttribute("ButtOffset")
	if type(tipOffset) ~= "number" or type(buttOffset) ~= "number" then
		return ThrowConfig.BackOffset
	end
	local sum = tipOffset + buttOffset
	local v = math.abs((buttOffset - tipOffset) / 2)
	if v <= sum * 0.25 then return ThrowConfig.BackOffset end
	local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = ThrowConfig.BackOffset:GetComponents()
	local cframe = CFrame.new(-x, y, z, r00, -r01, -r02, -r10, r11, r12, -r20, r21, r22)
	return cframe * CFrame.new(0, 0, ThrowConfig.BackRefButt - buttOffset)
end

return ThrowConfig