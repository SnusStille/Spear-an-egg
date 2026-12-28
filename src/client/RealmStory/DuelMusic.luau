local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local intro = { id = 1837449610, bar = 41.8 }
local fight = { id = 1839961091, accent = 64.6 }

local DuelMusic = {}
DuelMusic.__index = DuelMusic
DuelMusic.INTRO = intro
DuelMusic.FIGHT = fight

local function group()
	local duelMusicOld = SoundService:FindFirstChild("DuelMusic", true)
	if duelMusicOld then
		duelMusicOld.Name = "DuelMusicOld"
		(if duelMusicOld.Parent and duelMusicOld.Parent.Name == "DuelAudio" then duelMusicOld.Parent else duelMusicOld):Destroy()
	end
	local duelMusic = Instance.new("SoundGroup")
	duelMusic.Name = "DuelMusic"
	local tone = Instance.new("EqualizerSoundEffect")
	tone.Name = "Tone"
	tone.LowGain = -2
	tone.MidGain = 0
	tone.HighGain = 0
	tone.Priority = 2
	tone.Parent = duelMusic

	local duelAudio = Instance.new("Folder")
	duelAudio.Name = "DuelAudio"
	duelAudio.Parent = SoundService
	duelMusic.Parent = duelAudio
	local music = SoundService:FindFirstChild("Music")
	local musicSetting = music and music:FindFirstChild("MusicSetting")

	local function level()
		duelMusic.Volume = math.max(0.75, if musicSetting then musicSetting.Volume else 1) * 1.45
	end
	level()
	if musicSetting then musicSetting:GetPropertyChangedSignal("Volume"):Connect(level) end
	return duelMusic
end

function DuelMusic.new(at)
	local duelMusic = group()
	local self = setmetatable({
		at = at,
		g = duelMusic,
		tone = duelMusic:FindFirstChild("Tone"),
		a = {},
		b = {},
		duckV = 1,
		duckT = 1,
		dip = 1,
		bDark = 0,
		bDarkT = 0,
		dark = 0,
		darkT = 0,
		drift = 0,
		worst = 0,
	}, DuelMusic)
	local function track(p, name)
		local sound = Instance.new("Sound")
		sound.Name = name
		sound.SoundId = "rbxassetid://"
			.. (
				game:GetService("RunService"):IsStudio()
				and game:GetService("Players").LocalPlayer:GetAttribute("DuelBreak") == "sounds"
				and 1
				or p.id
			)
		sound.Volume = 0
		sound.SoundGroup = duelMusic
		sound.Parent = SoundService
		return { s = sound, v = 0, to = 0, rate = 1 }
	end
	self.a, self.b = track(intro, "DuelIntro"), track(fight, "DuelFight")
	self.a.k, self.b.k = 1.65, 1.28
	local swallowed = Instance.new("EqualizerSoundEffect")
	swallowed.Name = "Swallowed"
	swallowed.LowGain, swallowed.MidGain, swallowed.HighGain = 0, 0, 0
	swallowed.Parent = self.b.s
	self.b.e = swallowed
	return self
end
function DuelMusic:preload()
	pcall(function() ContentProvider:PreloadAsync({ self.a.s, self.b.s }) end)
	local startTime = os.clock()
	while (not self.a.s.IsLoaded or not self.b.s.IsLoaded) and os.clock() - startTime < 6 do
		task.wait()
	end
	return self.a.s.IsLoaded and self.b.s.IsLoaded
end
local function to(state, to2, p: number)
	state.to = to2
	state.rate = math.abs(to2 - state.v) / math.max(p, 0.001)
end
function DuelMusic:begin()
	self.a.s.TimePosition = intro.bar - self.at
	self.a.s:Play()
	self.on = true
	local a = self.a
	a.to = 0.5
	a.rate = math.abs(0.5 - a.v) / 1.4
end
local functions = ({})

function functions.voice(self, p)
	self.duckT = 0.64
	self.duckEnd = self.now + (p == 1 and 1.7 or p == 2 and 2.6 or 1.55)
end
function functions.hush(self)
	if self.stage ~= "ready" then
		local a = self.a
		a.to = 0.46
		a.rate = math.abs(0.46 - a.v) / 0.8
	end
end
function functions.boom(p)
	p.a.v = 0.54
	to(p.a, 0.46, 2)
end
function functions.ready(self)
	self.stage = "ready"

	self.b.s.TimePosition = fight.accent - (self.at - self.now)
	self.b.s:Play()
	self.bOn = true
end
function functions.lunge(p)
	local a = p.a
	a.to = 0.52
	a.rate = math.abs(0.52 - a.v) / 0.3
end

function functions.release(p, _, value: number?)
	p.b.s.TimePosition = fight.accent - (value or 0.12)
	if not p.b.s.IsPlaying then p.b.s:Play() end
	p.b.v = 0.7
	local b = p.b
	b.to = 1.05
	b.rate = math.abs(1.05 - b.v) / 0.1
end
function functions.clash(self)
	self.at = self.now
	self.aOn = false
	self.a.v, self.a.to = 0, 0
	self.a.s:Stop()
	self.b.v = 1.1
	local b = self.b
	b.to = 1
	b.rate = math.abs(1 - b.v) / 1.2

	if math.abs(self.b.s.TimePosition - fight.accent) > 0.03 then
		self.b.s.TimePosition = fight.accent
	end
end
function functions.blast(p)
	p.b.v = 1.12
	to(p.b, 1, 1)
end
function functions.final(p)
	p.b.v = 1.12
	to(p.b, 1, 1)
end

function functions.retreat(self)
	self.tail = true
	self.a.s.TimePosition = 18.630000000000003
	self.a.v = 0
	self.a.s:Play()
	local a = self.a
	a.to = 0.46
	a.rate = math.abs(0.46 - a.v) / 2.17
end
function functions.gone(self)
	self.bDarkT = 0.5
	local b = self.b
	b.to = 0.7
	b.rate = math.abs(0.7 - b.v) / 0.4
end
function functions.shut(self)
	self.bDarkT = 0.9
	to(self.b, 0, 2)
	local a = self.a
	a.to = 0.52
	a.rate = math.abs(0.52 - a.v) / 0.4
end
function DuelMusic:cue(key, p, p2)
	local fn = functions[key]
	if fn and self.on then fn(self, p, p2) end
end

function DuelMusic:hold()
	self.duckT = 0.64
	self.soft = true
end

function DuelMusic:step(dt, now): number
	self.now = now
	if self.duckEnd and self.duckEnd < now then
		self.duckT = 1
		self.duckEnd = nil
	end
	self.duckV += (self.duckT - self.duckV)
		* (1 - math.exp(-dt * (if self.duckT < self.duckV then self.soft and 7 or 16 else self.soft and 2.8 or 2.6)))
	self.dip += (1 - self.dip) * (1 - math.exp(-dt * 1.7))
	self.bDark += (self.bDarkT - self.bDark) * (1 - math.exp(-dt * (self.bQuick and 4 or 1.8)))
	self.dark += (self.darkT - self.dark) * (1 - math.exp(-dt * (self.darkT > self.dark and 12 or 9)))
	for _, b in ipairs({ self.a, self.b }) do
		if b.v < b.to then
			b.v = math.min(b.to, b.v + b.rate * dt)
		else
			b.v = math.max(b.to, b.v - b.rate * dt)
		end
		b.s.Volume = b.v * b.k * (self.tail and b == self.a and 1 or self.duckV) * (if b == self.b then self.dip else 1)
	end
	if self.tone then self.tone.HighGain, self.tone.MidGain = -34 * self.dark, -9 * self.dark end
	if self.b.e then self.b.e.HighGain, self.b.e.MidGain = -40 * self.bDark, -13 * self.bDark end

	local s, sum
	if self.on and self.a.s.IsPlaying and not self.tail then
		s = self.a.s
		sum = intro.bar - self.at + now
	elseif self.bOn and self.b.s.IsPlaying then
		s = self.b.s
		sum = fight.accent - self.at + now
	end
	if not s or not s.IsLoaded then return 1 end
	local difference = s.TimePosition - sum
	if math.abs(difference) > 0.8 then return 1 end
	self.drift += (difference - self.drift) * (1 - math.exp(-dt * 6))
	if now > 1.5 then self.worst = math.max(self.worst, math.abs(self.drift)) end
	return math.clamp(self.drift * 1.6, -0.05, 0.05) + 1
end
function DuelMusic:stop(duration)
	self.on = false
	for _, v in ipairs({ self.a, self.b }) do
		local s, volume = v.s, v.s.Volume
		task.spawn(function()
			local elapsed = 0
			while s.Parent and elapsed < duration do
				elapsed += task.wait()
				s.Volume = volume * math.max(0, 1 - elapsed / duration)
			end
			if s.Parent then s:Destroy() end
		end)
	end
	local g = self.g
	task.delay(duration + 0.6, function()
		local parent = g.Parent
		g:Destroy()
		if parent and parent.Name == "DuelAudio" then parent:Destroy() end
	end)
end
return DuelMusic