local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")

local CineAudio = {}

local ids = {
	EnergyHum = "rbxassetid://9114343925",
	Charge = "rbxassetid://9114344093",
	Crackle = "rbxassetid://9116274992",
	Zap = "rbxassetid://9116277954",
	Riser = "rbxassetid://9043343295",
	Choir = "rbxassetid://1842131508",

	Ton = "rbxassetid://9046338796",
	TonMetal = "rbxassetid://9116771817",
	SplitBoom = "rbxassetid://103410515538241",
	SplitBlast = "rbxassetid://9114362114",

	Hatch = "rbxassetid://9114604477",
	Claim = "rbxassetid://88115578684720",
	RevealTickA = "rbxassetid://71406839818160",
	RevealTickB = "rbxassetid://123125135699565",
	RevealFinal = "rbxassetid://133436435190913",

	Streak = "rbxassetid://9113202345",
	Streak2 = "rbxassetid://9114374050",
	Slam = "rbxassetid://9114362615",
	Rubble = "rbxassetid://9118588165",
	Debris = "rbxassetid://9118691819",

	TransitionBoom = "rbxassetid://9125484367",
	Atmosphere = "rbxassetid://1842481960",
	Emerge = "rbxassetid://9118598722",
	EmergeSand = "rbxassetid://9118770616",
	EggCharge = "rbxassetid://9114344093",
	Crack1 = "rbxassetid://9113959343",
	Crack2 = "rbxassetid://9113959332",
	Crack3 = "rbxassetid://9113959071",
	Burst = "rbxassetid://9113958649",

	Reward = "rbxassetid://1842481960",
	Legendary = "rbxassetid://1846631123",

	MythicChoir = "rbxassetid://1842854092",
	SecretChoir = "rbxassetid://1846714535",

	ThunderRoll = "rbxassetid://9113169432",
	SwordDraw = "rbxassetid://9119742466",
	SpearSlide = "rbxassetid://9119747270",
}
CineAudio.IDS = ids

local soundSet = {}
local count = 0

local function fadeAndKill(instance, duration: number)
	if not instance.Parent then return end
	if duration <= 0 then
		instance:Destroy()
		soundSet[instance] = nil
		return
	end
	TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Volume = 0,
	}):Play()
	task.delay(duration + 0.05, function()
		instance:Destroy()
		soundSet[instance] = nil
	end)
end
CineAudio.FadeOut = fadeAndKill

function CineAudio.Play(key: string, options): Instance?
	local soundId = ids[key]
	if not soundId then return nil end
	local options2 = options or {}
	local sound = Instance.new("Sound")
	sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
	sound.Name = "Cine_" .. key
	sound.SoundId = soundId
	local vol = options2.vol or 0.6
	sound.Volume = if options2.fadeIn and options2.fadeIn > 0 then 0 else vol
	sound.PlaybackSpeed = options2.speed or 1
	sound.Looped = options2.loop == true
	soundSet[sound] = true
	local thisCount = count
	local function go()
		if thisCount ~= count then
			sound:Destroy()
			soundSet[sound] = nil
		else
			sound.Parent = SoundService
			sound.TimePosition = options2.startAt or 0
			sound:Play()
			if options2.fadeIn and options2.fadeIn > 0 then
				TweenService:Create(
					sound,
					TweenInfo.new(options2.fadeIn, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
					{ Volume = vol }
				):Play()
			end
			sound.Ended:Once(function()
				sound:Destroy()
				soundSet[sound] = nil
			end)
			if options2.life then
				task.delay(options2.life, function() fadeAndKill(sound, options2.fadeOut or 0.4) end)
			elseif not options2.keep and not options2.loop then
				task.delay(14, function() fadeAndKill(sound, 0.3) end)
			end
		end
	end
	if options2.delay and options2.delay > 0 then
		task.delay(options2.delay, go)
	else
		go()
	end
	return sound
end

function CineAudio.Ramp(instance, goal, duration: number)
	if not instance then return end
	TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), goal)
		:Play()
end

function CineAudio.StopAll(value: number?)
	count += 1
	for k in pairs(soundSet) do
		fadeAndKill(k, value or 0.25)
	end
end

local volume
local function setMusic(value: number, value2: number?)
	local music = SoundService:FindFirstChild("Music") or SoundService:FindFirstChild("BackgroundMusic")
	if not music then return end
	if music:IsA("SoundGroup") or music:IsA("Sound") then
		if volume == nil then volume = music.Volume end
		TweenService:Create(music, TweenInfo.new(value2 or 0.6, Enum.EasingStyle.Sine), {
			Volume = volume * math.clamp(value, 0, 1),
		}):Play()
		if value >= 0.999 then volume = nil end
	end
end

local endTimes = {}
local i = 0
local function activeHolds()
	local count = 0
	local now = os.clock()
	for k, endTime in pairs(endTimes) do
		if endTime < now then
			endTimes[k] = nil
		else
			count += 1
		end
	end
	return count
end

function CineAudio.DuckMusic(value: number, value2: number?)
	if activeHolds() > 0 then return end
	setMusic(value, value2)
end

function CineAudio.MusicHold(value: number?)
	i += 1
	endTimes[i] = os.clock() + 180
	setMusic(0, value or 0.8)
	return i
end

function CineAudio.MusicRelease(key: number?, value: number?)
	if not key or not endTimes[key] then return end
	endTimes[key] = nil
	if activeHolds() == 0 then setMusic(1, value or 2) end
end

function CineAudio.Preload()
	task.spawn(function()
		local sounds = {}
		for _, soundId in pairs(ids) do
			local sound = Instance.new("Sound")
			sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
			sound.SoundId = soundId
			table.insert(sounds, sound)
		end
		pcall(function() ContentProvider:PreloadAsync(sounds) end)
		for _, sound in ipairs(sounds) do
			sound:Destroy()
		end
	end)
end

return CineAudio