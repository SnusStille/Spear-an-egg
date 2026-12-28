local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FlightEncounterConfig = {}

FlightEncounterConfig.LiveEnabled = true

FlightEncounterConfig.Airflow = false

function FlightEncounterConfig.Active()
	if ReplicatedStorage:GetAttribute("FlightEncounterDev") == false then return false end
	if RunService:IsStudio() then return true end
	return FlightEncounterConfig.LiveEnabled
end

FlightEncounterConfig.Windows = {
	Identical = 1.2,
	Mixed = 2,
	Mutated = 2.5,
	Exceptional = 3,
	Tutorial = 12,
	EggHunt = 12,
}
function FlightEncounterConfig.WindowFor(key: string)
	local identical = FlightEncounterConfig.Windows[key] or FlightEncounterConfig.Windows.Identical
	local flightEncounterWindowScale = ReplicatedStorage:GetAttribute("FlightEncounterWindowScale")
	if type(flightEncounterWindowScale) == "number" and flightEncounterWindowScale > 0 then
		identical *= flightEncounterWindowScale
	end
	return identical
end

FlightEncounterConfig.FastRate = 1.35
FlightEncounterConfig.MaxFastRate = 1.8
FlightEncounterConfig.EaseIn = 0.5
FlightEncounterConfig.Settle = 0.3
FlightEncounterConfig.CrawlRate = 0.05
FlightEncounterConfig.CrawlMinRate = 0.004
FlightEncounterConfig.CrawlDistance = 20.5
FlightEncounterConfig.StopDistance = 11
FlightEncounterConfig.ShortFraction = 0.45
FlightEncounterConfig.AccelTime = 0.26
FlightEncounterConfig.AccelArrive = 1.9
FlightEncounterConfig.MinDuration = 1.4
FlightEncounterConfig.InputGrace = true

FlightEncounterConfig.HeightBoost = 0.8
FlightEncounterConfig.HeightBoostMin = 5
FlightEncounterConfig.HeightBoostMax = 18
FlightEncounterConfig.RiseFraction = 0.32
FlightEncounterConfig.DescentLength = 85
FlightEncounterConfig.DescentMaxFraction = 0.55
FlightEncounterConfig.DescentSlope = 0.22

FlightEncounterConfig.CameraLead = 0.55

FlightEncounterConfig.CameraBack = 12
FlightEncounterConfig.CameraUp = 6.2
FlightEncounterConfig.CameraSizeRef = 4
FlightEncounterConfig.CameraSizeBack = 1.15
FlightEncounterConfig.CameraSizeUp = 0.45
FlightEncounterConfig.CameraSide = 1.4
FlightEncounterConfig.CameraLookEggs = 0.9
FlightEncounterConfig.CameraFov = 4
FlightEncounterConfig.CameraFocusFov = -5
FlightEncounterConfig.CameraFitMargin = 0.16

FlightEncounterConfig.EggTemplates = "WorldEggsV2"
FlightEncounterConfig.EggGap = 3.2
FlightEncounterConfig.EggMinSpacing = 7.5
FlightEncounterConfig.EggClearance = 0.8
FlightEncounterConfig.EggProbeSteps = 7
FlightEncounterConfig.EggMaxSlope = 32
FlightEncounterConfig.EggFadeIn = 0.35
FlightEncounterConfig.DecorClearRadius = 8
FlightEncounterConfig.EggSink = 0.06

FlightEncounterConfig.Vignette = 0.42
FlightEncounterConfig.Desaturate = 0.12
FlightEncounterConfig.Contrast = 0.06
FlightEncounterConfig.DofFar = 0.16
FlightEncounterConfig.SpeedLines = 12
FlightEncounterConfig.SpeedLineAlpha = 0.55
FlightEncounterConfig.RestoreTime = 0.25

FlightEncounterConfig.HitPadding = 1.25
FlightEncounterConfig.HitMinPx = 64
FlightEncounterConfig.Hysteresis = 0.22
FlightEncounterConfig.GlideTime = 0.1
FlightEncounterConfig.BracketPad = 0.07
FlightEncounterConfig.BracketLen = 0.3
FlightEncounterConfig.BracketThick = 9
FlightEncounterConfig.BracketInk = 3
FlightEncounterConfig.PulseTime = 0.2
FlightEncounterConfig.LabelFadeIn = 0.12
FlightEncounterConfig.TouchRadiusMul = 1.35

FlightEncounterConfig.Audio = {
	SlowEntry = { id = "rbxassetid://95599586368784", volume = 1 },
	Ambience = { id = "rbxassetid://139315957770177", volume = 0.42, looped = true, fadeOut = 0.25 },
	Lock = { id = "rbxassetid://102848565993794", volume = 0.65, pitch = { 0.94, 1, 1.07 } },
	Accel = {
		id = "rbxassetid://106995727506215",
		volume = 0.8,
	},
}

FlightEncounterConfig.Mobile = {
	FullAtHeight = 430,
	NoneAtHeight = 640,
	CameraBackCut = 0.32,
	CameraUpCut = 0.18,
	SideCut = 0.5,
	EggScreenHeight = 0.16,
	SafeX = 0.1,
	SafeTop = 0.34,
	SafeBottom = 0.13,
	LabelSpace = 0.6,
	RowY = 0.6,
	MinFov = 26,
	FitMargin = 1.08,
	WindowMul = 1.35,
	DecorClearRadius = 18,
	DecorCorridorLength = 80,
	DecorCorridorWidth = 20,
	DecorCorridorSpread = 0.55,
	DecorCorridorBack = 32,
	HintBand = 0.07,
	OutlineAlpha = 0.8,
	TutorialArrowSpace = 1.4,
	TutorialTextBand = 0.13,
}

function FlightEncounterConfig.MobileK(x: number): number
	local mobile = FlightEncounterConfig.Mobile
	return math.clamp((mobile.NoneAtHeight - x) / (mobile.NoneAtHeight - mobile.FullAtHeight), 0, 1)
end

function FlightEncounterConfig.IsTouch()
	local UserInputService = game:GetService("UserInputService")
	local success, result = pcall(function() return UserInputService.PreferredInput end)
	if success and result ~= nil then return result == Enum.PreferredInput.Touch end
	return UserInputService.TouchEnabled and not UserInputService.MouseEnabled
end
function FlightEncounterConfig.IsMouse()
	local UserInputService = game:GetService("UserInputService")
	local success, result = pcall(function() return UserInputService.PreferredInput end)
	if success and result ~= nil then return result == Enum.PreferredInput.KeyboardAndMouse end
	return UserInputService.MouseEnabled and not UserInputService.TouchEnabled
end

FlightEncounterConfig.FormationStagger = { 0.8, 1.8 }

FlightEncounterConfig.RowHalfWidth = 22
FlightEncounterConfig.SideMaxRel = 0.72
FlightEncounterConfig.MainBoost = 1.25
FlightEncounterConfig.EggMaxStep = 2.5
FlightEncounterConfig.FormationSpread = 0.18
FlightEncounterConfig.FormationYaw = 12
FlightEncounterConfig.SpecialGap = 2.2
FlightEncounterConfig.OutlineAlpha = 0.5
FlightEncounterConfig.Darken = 0.05

return FlightEncounterConfig