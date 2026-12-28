local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")

local list = {
	{ 0, 1.25 },
	{ 10, 1.25 },
	{ 12, 0.95 },
	{ 15, 1.2 },
	{ 20, 1.15 },
	{ 23, 0.8 },
	{ 32, 0.8 },
	{ 38, 1 },
	{ 82, 1 },
	{ 84, 0.62 },
	{ 200, 0.62 },
}
local function even(timePosition: number)
	for i = 2, #list do
		local item, item2 = list[i - 1], list[i]
		if timePosition <= item2[1] then
			return item[2] + (item2[2] - item[2]) * math.clamp((timePosition - item[1]) / (item2[1] - item[1]), 0, 1)
		end
	end
	return list[#list][2]
end
local currentHuntScore
local function template()
	if currentHuntScore then return currentHuntScore end
	local huntScore = Instance.new("Sound")
	huntScore.Name, huntScore.SoundId, huntScore.Volume = "HuntScore", "rbxassetid://9043370110", 0
	huntScore.Parent = SoundService:FindFirstChild("HuntSFX") or SoundService
	currentHuntScore = huntScore
	task.spawn(function() pcall(function() ContentProvider:PreloadAsync({ huntScore }) end) end)
	return huntScore
end
local currentHuntScore2

local function group(sideChain)
	if currentHuntScore2 and currentHuntScore2.Parent then return currentHuntScore2 end
	local huntScore = Instance.new("SoundGroup")
	huntScore.Name = "HuntScore"
	local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
	equalizerSoundEffect.LowGain = -5
	equalizerSoundEffect.MidGain = 1
	equalizerSoundEffect.HighGain = 0
	equalizerSoundEffect.Priority = 2
	equalizerSoundEffect.Parent = huntScore
	local compressorSoundEffect = Instance.new("CompressorSoundEffect")
	compressorSoundEffect.Threshold = -24
	compressorSoundEffect.Ratio = 3.5
	compressorSoundEffect.Attack = 0.02
	compressorSoundEffect.Release = 0.45
	compressorSoundEffect.GainMakeup = 0
	compressorSoundEffect.Priority = 1
	compressorSoundEffect.SideChain = sideChain
	compressorSoundEffect.Parent = huntScore
	huntScore.Parent = SoundService
	local music = SoundService:FindFirstChild("Music")
	local musicSetting = music and music:FindFirstChild("MusicSetting")
	if musicSetting then
		huntScore.Volume = musicSetting.Volume
		musicSetting:GetPropertyChangedSignal("Volume"):Connect(function()
			huntScore.Volume = musicSetting.Volume
		end)
	end
	currentHuntScore2 = huntScore
	return huntScore
end

local HuntScore = {}
local bus, v
local currentState
local function run()
	local clone = template():Clone()
	clone.SoundGroup = group(bus())
	clone.Volume = 0
	clone.Parent = SoundService
	clone:Play()
	local state = { s = clone, k = 1, dip = 1, back = 0, v = 0, tau = 0.5, t0 = os.clock() }
	if v then state.hold = v.MusicHold(2.2) end
	local heartbeatConnection
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		if not clone.Parent then
			heartbeatConnection:Disconnect()
			return
		end
		if state.dip < 1 and os.clock() > state.back then
			state.dip = math.min(1, state.dip + dt / 1.1)
		end
		local v = math.clamp((os.clock() - state.t0) / 4.5, 0, 1)
		v = v * v * (3 - v * 2)
		local v2 = if state.over then 0 else even(clone.TimePosition) * 0.286 * state.k * state.dip * v
		state.v += (v2 - state.v)
			* (1 - math.exp(-dt / (if state.over then state.tau else v2 < state.v and 0.09 or v < 1 and 0.12 or 0.5)))
		clone.Volume = state.v
		if state.over and state.v < 0.002 or not clone.IsPlaying and os.clock() - state.t0 > 3 then
			heartbeatConnection:Disconnect()
			clone:Destroy()
		end
	end)
	return state
end

function HuntScore.Press()
	if not bus then return end
	if currentState then currentState.over, currentState.tau = true, 0.2 end
	local state = run()
	currentState = state
	task.delay(3.5, function()
		if currentState ~= state then return end
		currentState = nil
		state.over, state.tau = true, 0.4
		if state.hold then v.MusicRelease(state.hold, 1.2) end
	end)
end

function HuntScore.Load()
	template()
end
function HuntScore.Bind(self, p)
	bus = self.Bus
	v = p
	local function start(state)
		if state.sc or state.dead then return end
		local sc = currentState or run()
		currentState = nil
		state.sc = sc
		if sc.hold then
			if state.hold then
				v.MusicRelease(sc.hold)
			else
				state.hold = sc.hold
			end
			sc.hold = nil
		end
	end
	local function level(p, p2: number)
		if p.sc then p.sc.k = p2 end
	end
	local function dip(p, p2: number, seconds: number)
		local sc = p.sc
		if sc then
			sc.dip, sc.back = math.min(sc.dip, p2), math.max(sc.back, os.clock() + seconds)
		end
	end
	local function over(p, tau: number)
		local sc = p.sc
		if sc and not sc.over then
			sc.over = true
			sc.tau = tau
		end
	end
	local function after(key: string, callback)
		local fn = self[key]
		if fn then
			self[key] = function(p, ...)
				fn(p, ...)
				callback(p, ...)
			end
		end
	end

	function self:musicBack()
		if self.hold and v then
			v.MusicRelease(self.hold, 3)
			self.hold = nil
		end
	end
	after("charge", start)
	after("release", start)

	for _, v2 in ipairs({ "hush0", "hush" }) do
		after(v2, function(p, value)
			if type(value) ~= "number" or value <= 0.2 then
				dip(p, 0.35, 0.25)
			end
		end)
	end
	for _, v2 in ipairs({ "nothing", "blackout", "riteStop" }) do
		after(v2, function(p)
			dip(p, 0, 0.55)
		end)
	end

	after("galaxyOpen", function(p)
		level(p, 0.6)
	end)
	for _, v2 in ipairs({ "divineLight", "storyRise" }) do
		after(v2, function(p)
			level(p, 0.5)
		end)
	end
	after("rarBed", function(p, duration: number)
		task.delay(duration, function()
			over(p, 0.8)
		end)
	end)
	after("destroy", function(p)
		over(p, 0.25)
	end)
end
return HuntScore