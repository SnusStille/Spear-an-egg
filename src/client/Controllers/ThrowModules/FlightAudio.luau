local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local WorldAnnouncer = require(script.Parent:WaitForChild("WorldAnnouncer"))

local FlightAudio = {}

local ids = {
	LaunchArrow = "rbxassetid://9113166206",
	LaunchBeefy = "rbxassetid://9119228137",
	LaunchThump = "rbxassetid://1837830314",
	WindLow = "rbxassetid://9113286782",
	WindHigh = "rbxassetid://9113286969",
	Cut1 = "rbxassetid://9114373678",
	Cut2 = "rbxassetid://9119227910",
	Impact = "rbxassetid://9120951616",
	Crack = "rbxassetid://9120809783",
	Sub = "rbxassetid://9114362615",
	LandThump = "rbxassetid://1837830314",
	LaunchMagic = "rbxassetid://72627783166554",
	WindBed = "rbxassetid://92609539821149",
	WindSpear = "rbxassetid://9113287001",
}

FlightAudio.IDS = ids

local list = { 0.25, 0.7 }

local renderSteppedConnection
local sounds = {}

local clamped = 1
local sum = 1
function FlightAudio.SetDuck(value: number)
	clamped = math.clamp(value, 0, 1)
end

local v = 1
local sum2 = 1

function FlightAudio.SlowmoFade()
	v = 0
end

task.spawn(function()
	local sounds = {}
	for _, soundId in pairs(ids) do
		local sound = Instance.new("Sound")
		sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
		sound.SoundId = soundId
		table.insert(sounds, sound)
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(sounds) end)
	for _, sound in ipairs(sounds) do
		sound:Destroy()
	end

	for _, v in ipairs({
		{ ids.LaunchArrow, 0.75 },
		{ ids.LaunchThump, 0.45 },
		{ ids.Cut1, 0.25 },
		{ ids.Cut2, 0.12 },
		{ ids.LandThump, 0.6 },
	}) do
		local sound = Instance.new("Sound")
		sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
		sound.SoundId = v[1]
		sound.Volume = 0
		sound.Parent = SoundService
		sound.TimePosition = v[2]
		sound:Play()
		task.delay(0.6, function() sound:Destroy() end)
	end
end)

local function oneShot(soundId: string, volume: number, playbackSpeed: number, value: number?, timePosition: number?)
	local sound = Instance.new("Sound")
	sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
	sound.SoundId = soundId
	sound.Volume = volume
	sound.PlaybackSpeed = playbackSpeed
	sound.Parent = SoundService
	sound.TimePosition = timePosition or 0
	sound:Play()
	sound.Ended:Once(function() sound:Destroy() end)
	task.delay(value or 6, function()
		if sound.Parent then
			TweenService:Create(sound, TweenInfo.new(0.2), { Volume = 0 }):Play()
			task.delay(0.22, function() sound:Destroy() end)
		end
	end)
	return sound
end

local function loop(soundId: string)
	local sound = Instance.new("Sound")
	sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
	sound.SoundId = soundId
	sound.Looped = true
	sound.Volume = 0
	sound.Parent = SoundService
	sound:Play()
	table.insert(sounds, sound)
	return sound
end

local function stopAll(duration: number)
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
	local previousSounds = sounds
	sounds = {}
	for _, previousSound in ipairs(previousSounds) do
		if duration <= 0 then
			previousSound:Destroy()
		else
			TweenService:Create(
				previousSound,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ Volume = 0 }
			):Play()
			task.delay(duration + 0.05, function() previousSound:Destroy() end)
		end
	end
end

function FlightAudio.Start(object)
	stopAll(0)

	oneShot(ids.LaunchBeefy, 1.1, 0.78)
	oneShot(ids.LaunchThump, 0.32, 1.25, 0.8, 0.45)
	oneShot(ids.Crack, 0.45, 1.45, 0.5)
	oneShot(ids.Sub, 0.22, 0.55, 0.9)
	local sound = loop(ids.WindSpear)
	sound.TimePosition = 8
	local sound2 = loop(ids.WindHigh)
	local sound3 = loop(ids.WindBed)
	sound.PlaybackSpeed, sound2.PlaybackSpeed = 0.7, 1.35
	v, sum2 = 1, 1
	local sum3 = 0
	local duration = object.traj and object.traj.Duration or 3
	local sum4 = 0
	local sum5 = 0
	local sum6 = 0.8
	local currentSpeedFraction = 0
	clamped, sum = 1, 1
	local count = 0
	local lastTime = os.clock()
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		if object.landed then
			stopAll(0.25)
			return
		end
		local speedFraction = object:GetSpeedFraction()
		local v2 = math.sqrt(speedFraction)

		local difference = duration - object:GetFlightTime()
		local clamped2 = math.clamp(difference / 0.6, 0, 1)
		local remaining = 1 - math.exp(-math.min(dt, 0.1) * 3)
		sum4 += ((v2 * 2.6 + 0.9) * clamped2 - sum4) * remaining
		sum3 += (clamped2 * 0.38 - sum3) * (1 - math.exp(-math.min(dt, 0.1) * 5))
		sum2 += (v - sum2) * (1 - math.exp(-math.min(dt, 0.1) / 0.3))
		sum5 += (3.4 * speedFraction * speedFraction * clamped2 - sum5) * remaining
		sum6 += (v2 * 0.4 + 0.8 - sum6) * remaining
		sum += (clamped - sum) * (1 - math.exp(-math.min(dt, 0.1) * 6))
		sound.Volume, sound.PlaybackSpeed = sum4 * sum * sum2, v2 * 0.16 + 0.7
		sound2.Volume, sound2.PlaybackSpeed = sum5 * sum * sum2, sum6 * 1.6
		sound3.Volume = sum3 * sum * sum2

		local flag = os.clock() - WorldAnnouncer.LastCueClock() > 0.3 and sum2 > 0.5
		local item = list[count + 1]
		if item and item <= speedFraction and item > currentSpeedFraction then
			count += 1
			if flag then
				if count == 1 then
					oneShot(ids.Cut1, 3.2, 1, nil, 0.25)
				else
					oneShot(ids.Cut2, 1.3, 1.1, nil, 0.12)
				end
			end
		elseif speedFraction > 0.85 and clamped2 > 0.99 and os.clock() - lastTime > 1.3 and flag then
			lastTime = os.clock()
			oneShot(ids.Cut1, 1.4, 1.15 + math.random() * 0.2, nil, 0.25)
		end
		currentSpeedFraction = speedFraction
	end)
end

FlightAudio.LAUNCH_PEAK = 0.42

local launchMagicProto = Instance.new("Sound")
launchMagicProto.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
launchMagicProto.Name = "LaunchMagicProto"
launchMagicProto.SoundId = ids.LaunchMagic
launchMagicProto.Volume = 0
launchMagicProto.Parent = SoundService
task.spawn(function()
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({ launchMagicProto }) end)
end)
function FlightAudio.PlayLaunchMagic(timePosition: number?)
	local launchMagic = launchMagicProto:Clone()
	launchMagic.Name = "LaunchMagic"
	launchMagic.Volume = 1
	launchMagic.Parent = SoundService
	launchMagic.TimePosition = timePosition or 0
	launchMagic:Play()
	launchMagic.Ended:Once(function() launchMagic:Destroy() end)
	task.delay(2.2, function()
		if launchMagic.Parent then launchMagic:Destroy() end
	end)
end

function FlightAudio.Impact(x: number)
	local clamped = math.clamp(x / 6000, 0, 1)
	oneShot(ids.Impact, clamped * 0.25 + 0.6, 1 - clamped * 0.18)
	oneShot(ids.LandThump, clamped * 0.22 + 0.18, 1.05 - clamped * 0.2, 1.2, 0.6)
	if clamped > 0.15 then oneShot(ids.Sub, clamped * 0.18 + 0.12, 0.6, 1) end
end

function FlightAudio.Stop(value: number?)
	stopAll(value or 0.3)
end

return FlightAudio