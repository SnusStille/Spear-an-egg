local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")

local ThrowSfx = {}

ThrowSfx.IDS = {
	Draw = "rbxassetid://134107117488783",
	Flourish = "rbxassetid://87941161071570",
	Catch = "rbxassetid://82808127525693",
	Windup = "rbxassetid://77472212634999",
	Rotation = "rbxassetid://134592812814198",
	Footplant = "rbxassetid://140313303315392",
	Release = "rbxassetid://103483222880247",
	Perfect = "rbxassetid://97246549130990",
	Impact = "rbxassetid://88215546366572",
}

local mix = {
	Draw = { 0.32, 1, 0.1 },
	Flourish = { 0.3, 1.04, 0 },
	Catch = { 0.38, 1, 0.07 },
	Windup = { 0.38, 0.97, 0.2 },
	Rotation = { 0.42, 1, 0 },
	Footplant = { 0.5, 1, 0 },
	Release = { 1, 1, 0.04 },
	Perfect = { 0.55, 1, 0 },
	Impact = { 0.95, 1, 0.05 },
}
ThrowSfx.MIX = mix

local dict = {
	Draw = 0.5,
	Flourish = 1.5,
	Catch = 0.45,
	Windup = 1,
	Rotation = 0.5,
	Footplant = 0.5,
	Release = 0.75,
	Perfect = 0.6,
	Impact = 0.9,
}
function ThrowSfx.DuckMusic(seconds: number)
	local throwSfxDuckUntil = os.clock() + seconds
	if throwSfxDuckUntil > (tonumber(SoundService:GetAttribute("ThrowSfxDuckUntil")) or 0) then
		SoundService:SetAttribute("ThrowSfxDuckUntil", throwSfxDuckUntil)
	end
end

local throwSfxBank = Instance.new("Folder")
throwSfxBank.Name = "ThrowSfxBank"
throwSfxBank.Parent = SoundService
local soundsByName = {}
for name, soundId in pairs(ThrowSfx.IDS) do
	local sound = Instance.new("Sound")
	sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
	sound.Name = name
	sound.SoundId = soundId
	sound.Volume = 0
	sound.Parent = throwSfxBank
	soundsByName[name] = sound
end
task.spawn(function()
	local sounds = {}
	for _, sound in pairs(soundsByName) do
		table.insert(sounds, sound)
	end
	pcall(function() ContentProvider:PreloadAsync(sounds) end)
end)

function ThrowSfx.Play(key: string, value: number?)
	local soundId, entry = ThrowSfx.IDS[key], mix[key]
	if not soundId or not entry then return nil end
	local sound = soundsByName[key]
	local instance = if sound then sound:Clone() else Instance.new("Sound")
	instance.Name = "ThrowSfx_" .. key
	ThrowSfx.DuckMusic(dict[key] or 0.5)
	instance.SoundId = soundId
	instance.Volume = entry[1] * (value or 1)
	instance.PlaybackSpeed = entry[2]
	local sfx = SoundService:FindFirstChild("SFX")
	if sfx and sfx:IsA("SoundGroup") then instance.SoundGroup = sfx end
	instance.Parent = SoundService
	instance.TimePosition = entry[3]
	instance:Play()
	instance.Ended:Once(function() instance:Destroy() end)
	task.delay(4, function()
		if instance.Parent then instance:Destroy() end
	end)
	return instance
end

function ThrowSfx.StartWindup(duration: number)
	local instance = ThrowSfx.Play("Windup")
	if not instance then return nil end
	ThrowSfx.DuckMusic(duration + 0.1)
	TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Volume = 0.72,
		PlaybackSpeed = 1.07,
	}):Play()
	return instance
end
function ThrowSfx.Fade(instance, duration: number)
	if not instance or not instance.Parent then return end
	TweenService:Create(instance, TweenInfo.new(duration), { Volume = 0 }):Play()
	task.delay(duration + 0.05, function()
		if instance.Parent then instance:Destroy() end
	end)
end

return ThrowSfx