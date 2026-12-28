local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")

local CounterTicks = {}
CounterTicks.Enabled = true
CounterTicks.Volume = 1

local counterTicks = ({})
local v = 0
local done = false
local lastTime = -math.huge

local function ensure()
	if done then return end
	done = true
	for i = 1, 6 do
		local counterTick = Instance.new("Sound")
		counterTick.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
		counterTick.Name = "CounterTick"
		counterTick.SoundId = "rbxassetid://136858895200796"
		counterTick.Volume = 0
		counterTick.Parent = SoundService
		counterTicks[i] = counterTick
	end
	task.spawn(function()
		pcall(function() ContentProvider:PreloadAsync({ counterTicks[1] }) end)
		local counterTick = counterTicks[1]
		counterTick.Volume = 0
		counterTick:Play()
	end)
end
task.defer(ensure)

local function fire(p: number, playbackSpeed: number)
	ensure()
	v = v % 6 + 1
	local counterTick = counterTicks[v]
	counterTick:Stop()
	counterTick.PlaybackSpeed = playbackSpeed
	counterTick.Volume = p * CounterTicks.Volume
	counterTick.TimePosition = 0
	counterTick:Play()
end

function CounterTicks.Reset()
	lastTime = -math.huge
end

function CounterTicks.Tick(value: number)
	if not CounterTicks.Enabled or CounterTicks.Volume <= 0 then return end
	local now = os.clock()
	if now - lastTime < 1 / 23 then return end
	lastTime = now
	local clamped = math.clamp(value, 0, 1)
	fire(0.55, clamped * 0.12 + 1 + (math.random() - 0.5) * 0.015)
end

function CounterTicks.Final()
	if not CounterTicks.Enabled or CounterTicks.Volume <= 0 then return end
	fire(0.8, 1.1800000000000002)
end

function CounterTicks.Displayed(_: number)
	CounterTicks.Tick(0)
end

return CounterTicks