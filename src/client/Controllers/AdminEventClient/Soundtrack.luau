local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local isStudio = RunService:IsStudio()
local Soundtrack = {}
Soundtrack.__index = Soundtrack

local function smooth(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - value * 2)
end
local function serverNow(): number
	return Workspace:GetServerTimeNow()
end

function Soundtrack.new(cfg, getState, sfxGroup)
	local soundtrack = cfg.Soundtrack
	local self = setmetatable({ cfg = cfg, C = soundtrack, getState = getState, alive = true, endAt = nil }, Soundtrack)
	if not soundtrack or not soundtrack.Enabled then
		self.off = true
		return self
	end
	local adminEventSoundtrack = Instance.new("Folder")
	adminEventSoundtrack.Name = "AdminEventSoundtrack"
	adminEventSoundtrack.Parent = SoundService
	local soundtrack2 = Instance.new("SoundGroup")
	soundtrack2.Name = "Soundtrack"
	soundtrack2.Volume = 1
	soundtrack2.Parent = adminEventSoundtrack
	self.folder = adminEventSoundtrack
	self.group = soundtrack2
	self:SetSfxGroup(sfxGroup)
	local function snd(name: string, soundId: string)
		local sound = Instance.new("Sound")
		sound.Name = name
		sound.SoundId = soundId
		sound.Volume = 0
		sound.Looped = false
		sound.SoundGroup = soundtrack2
		sound.Parent = soundtrack2
		return sound
	end
	self.a = snd("Track1_Opening", soundtrack.Track1.Id)
	self.b = snd("Track1_Battle", soundtrack.Track1.Id)
	self.c = snd("Track2_Finale", soundtrack.Track2.Id)
	task.spawn(function()
		pcall(function() ContentProvider:PreloadAsync({ self.a, self.b, self.c }) end)
	end)
	self.conn = RunService.Heartbeat:Connect(function() self:_step() end)
	return self
end

function Soundtrack:SetSfxGroup(sideChain)
	if self.off or not self.group then return end
	if self.comp then
		self.comp:Destroy()
		self.comp = nil
	end
	if not sideChain then return end
	local mix = self.cfg.Mix or {}
	local compressorSoundEffect = Instance.new("CompressorSoundEffect")
	compressorSoundEffect.Threshold = mix.DuckThreshold or -24
	compressorSoundEffect.Ratio = mix.DuckRatio or 3
	compressorSoundEffect.Attack = 0.01
	compressorSoundEffect.Release = 0.3
	pcall(function() compressorSoundEffect.SideChain = sideChain end)
	compressorSoundEffect.Parent = self.group
	self.comp = compressorSoundEffect
end

function Soundtrack:_jump(state, fade: number)
	local track1 = self.C.Track1
	if self.jumpKey == state.RetrieveAt then return self.jump end
	self.jumpKey = state.RetrieveAt
	local difference = state.RetrieveAt - fade
	local v = difference + track1.Lead + 0.1
	if v > track1.PhraseEnd then
		self.jump = { D = 0 }
	else
		local phraseEnd = track1.PhraseEnd
		while v <= phraseEnd - track1.Phrase do
			phraseEnd -= track1.Phrase
		end
		self.jump = { D = track1.PhraseEnd - phraseEnd, xs = phraseEnd - track1.Lead, xe = phraseEnd }
	end
	return self.jump
end

local function drive(object, p: number, timePosition: number, volume: number, resyncAbove: number)
	if p <= 0.001 or timePosition < 0 or object.TimeLength > 0 and timePosition > object.TimeLength - 0.05 then
		if object.IsPlaying then object:Stop() end
		object.Volume = 0
		return
	end
	if not object.IsLoaded then return end
	if not object.IsPlaying then
		object.TimePosition = timePosition
		object:Play()
	elseif math.abs(object.TimePosition - timePosition) > resyncAbove then
		object.TimePosition = timePosition
	end
	object.Volume = volume * p
end

function Soundtrack:_step()
	if not self.alive then return end
	local c = self.C
	local track1, track2 = c.Track1, c.Track2
	local state = self.getState and self.getState()
	if type(state) == "table" and type(state.Fade) == "number" then
		self.lastState = state
	else
		state = self.lastState
	end

	local remaining = if self.endAt then 1 - smooth((os.clock() - self.endAt) / c.EndFade) else 1
	if self.endAt and remaining <= 0 then
		self:Destroy()
		return
	end
	if type(state) ~= "table" or type(state.Fade) ~= "number" then return end
	local serverNow2 = serverNow()
	local timePosition = serverNow2 - state.Fade
	local cos, sin, d = 1, 0, 0
	if type(state.RetrieveAt) == "number" then
		local jump = self:_jump(state, state.Fade)
		d = jump.D
		if d > 0 then
			local clamped = math.clamp((timePosition - jump.xs) / (jump.xe - jump.xs), 0, 1)
			cos = math.cos(clamped * math.pi / 2)
			sin = math.sin(clamped * math.pi / 2)
		end
	end
	cos *= smooth(timePosition / c.FadeIn)
	local result, v = 0, 0
	if type(state.RaidDoneAt) == "number" then
		local difference = serverNow2 - state.RaidDoneAt
		local remaining2 = 1 - smooth(difference / c.BattleOut)
		cos *= remaining2
		sin *= remaining2
		v = track2.From + difference
		result = smooth(difference / track2.FadeIn)

		if type(state.FinaleAt) == "number" and self.cfg.Finale then
			local finale = self.cfg.Finale
			local silence = c.Silence
			local difference2 = serverNow2 - state.FinaleAt
			if difference2 >= finale.Silence and difference2 < finale.Break then
				result *= 1 - (1 - silence.Depth) * smooth((difference2 - finale.Silence) / silence.In)
			elseif difference2 >= finale.Break and difference2 < finale.Break + silence.Out then
				result *= silence.Depth + (1 - silence.Depth) * smooth((difference2 - finale.Break) / silence.Out)
			end
		end
	end

	drive(self.a, cos * remaining, timePosition, track1.Volume, c.ResyncAbove)
	drive(self.b, sin * remaining, timePosition + d, track1.Volume, c.ResyncAbove)
	drive(self.c, result * remaining, v, track2.Volume, c.ResyncAbove)
	if isStudio then
		local now = os.clock()
		if now - (self.diagAt or 0) > 0.25 then
			self.diagAt = now
			Players.LocalPlayer:SetAttribute("AdminEventMusic", string.format(
				"A %.2f@%.1f | B %.2f@%.1f (D %.2f) | C %.2f@%.1f | end %.2f",
				self.a.Volume,
				self.a.TimePosition,
				self.b.Volume,
				self.b.TimePosition,
				d,
				self.c.Volume,
				self.c.TimePosition,
				remaining
			))
		end
	end
end

function Soundtrack:End()
	if self.off or not self.alive or self.endAt then return end
	self.endAt = os.clock()
end

function Soundtrack:Destroy()
	if self.off or not self.alive then return end
	self.alive = false
	if self.conn then self.conn:Disconnect() end
	pcall(function() self.folder:Destroy() end)
end

return Soundtrack