local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local MeterSfx = {}
MeterSfx.Enabled = false

local currentMeterTone
local flag = false
local v = 0.78
local v2 = 0
local renderSteppedConnection

local function group()
	return SoundService:FindFirstChild("SFX") or SoundService
end

function MeterSfx.Init()
	if currentMeterTone then return end
	local meterTone = Instance.new("Sound")
	meterTone.Name = "MeterTone"
	meterTone.SoundId = "rbxassetid://103082638871126"
	meterTone.Looped = true
	meterTone.Volume = 0
	local sfx = SoundService:FindFirstChild("SFX")
	if sfx and sfx:IsA("SoundGroup") then meterTone.SoundGroup = sfx end
	local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
	equalizerSoundEffect.HighGain = -10
	equalizerSoundEffect.MidGain = -2
	equalizerSoundEffect.LowGain = 0
	equalizerSoundEffect.Parent = meterTone
	meterTone.Parent = SoundService
	currentMeterTone = meterTone
end

function MeterSfx.Start()
	if not MeterSfx.Enabled then return end
	MeterSfx.Init()
	local currentMeterTone2 = currentMeterTone
	flag = true
	v2 = 0
	v = 0.78
	currentMeterTone2.PlaybackSpeed = 0.78
	currentMeterTone2.Volume = 0
	if not currentMeterTone2.IsPlaying then currentMeterTone2:Play() end
	TweenService:Create(currentMeterTone2, TweenInfo.new(0.15), { Volume = 0.09 }):Play()
	if renderSteppedConnection then renderSteppedConnection:Disconnect() end

	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		if not flag then return end
		currentMeterTone2.PlaybackSpeed += (v - currentMeterTone2.PlaybackSpeed) * math.min(1, dt * 14)
	end)
end

function MeterSfx.Step(value: number, _: number?, _: number?)
	if not flag then return end
	local clamped = math.clamp(value, 0, 1)
	local v3 = if value < v2 - 0.0001 then 0.03 else 0
	v2 = value
	v = clamped * 0.54 + 0.78 - v3
end

function MeterSfx.Stop(_: number?)
	flag = false
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
	local currentMeterTone2 = currentMeterTone
	if currentMeterTone2 and currentMeterTone2.IsPlaying then
		local tween = TweenService:Create(currentMeterTone2, TweenInfo.new(0.04), { Volume = 0 })
		tween:Play()
		task.delay(0.05, function()
			if not flag then currentMeterTone2:Stop() end
		end)
	end
end

function MeterSfx.PerfectConfirm()
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://97246549130990"
	sound.Volume = 0.55
	local sfx = SoundService:FindFirstChild("SFX")
	if sfx and sfx:IsA("SoundGroup") then sound.SoundGroup = sfx end
	sound.Parent = SoundService
	sound:Play()
	sound.Ended:Once(function() sound:Destroy() end)
	task.delay(3, function()
		if sound.Parent then sound:Destroy() end
	end)
end

return MeterSfx