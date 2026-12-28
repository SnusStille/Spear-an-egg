local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local LocalPlayer = Players.LocalPlayer

local EventAudio = {}
EventAudio.__index = EventAudio

local function smooth(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - value * 2)
end

local function failedSet()
	local result = {}
	local adminEventAudioPreload = LocalPlayer:GetAttribute("AdminEventAudioPreload")
	if type(adminEventAudioPreload) == "string" then
		local success, result2 = pcall(function()
			return HttpService:JSONDecode(adminEventAudioPreload)
		end)
		if success and type(result2) == "table" and type(result2.failed) == "table" then
			for _, v in ipairs(result2.failed) do
				result[tostring(v)] = true
			end
		end
	end
	return result
end

function EventAudio.new(cfg, parent)
	local self = setmetatable({
		cfg = cfg, templates = {}, specs = {}, rr = {}, fadeAt = nil, fadeDur = 0, voices = {}, burst = {},
		diag = { played = 0, late = 0, dropped = 0, fallback = 0, audible = 0, quiet = 0, cues = {}, failed = {} },
	}, EventAudio)
	local adminEventAudio = Instance.new("Folder")
	adminEventAudio.Name = "AdminEventAudio"
	adminEventAudio.Parent = SoundService
	self.folder = adminEventAudio
	local adminEventMusic = Instance.new("SoundGroup")
	adminEventMusic.Name = "AdminEventMusic"
	adminEventMusic.Volume = 1
	adminEventMusic.Parent = adminEventAudio
	local adminEventSfx = Instance.new("SoundGroup")
	adminEventSfx.Name = "AdminEventSfx"
	adminEventSfx.Volume = cfg.Mix.SfxVolume
	local sfx = SoundService:FindFirstChild("SFX")
	adminEventSfx.Parent = if sfx and sfx:IsA("SoundGroup") then sfx else adminEventAudio
	local compressorSoundEffect = Instance.new("CompressorSoundEffect")
	compressorSoundEffect.Threshold = cfg.Mix.DuckThreshold
	compressorSoundEffect.Ratio = cfg.Mix.DuckRatio
	compressorSoundEffect.Attack = 0.01
	compressorSoundEffect.Release = 0.3
	pcall(function() compressorSoundEffect.SideChain = adminEventSfx end)
	compressorSoundEffect.Parent = adminEventMusic
	self.musicGroup = adminEventMusic
	self.sfxGroup = adminEventSfx
	local music = SoundService:FindFirstChild("Music")
	if music and music:IsA("SoundGroup") then
		local adminEventDuck = music:FindFirstChild("AdminEventDuck")
		if not adminEventDuck or not adminEventDuck:IsA("EqualizerSoundEffect") then
			adminEventDuck = Instance.new("EqualizerSoundEffect")
			adminEventDuck.Name = "AdminEventDuck"
			adminEventDuck.LowGain = 0
			adminEventDuck.MidGain = 0
			adminEventDuck.HighGain = 0
			adminEventDuck.Priority = 10
			adminEventDuck.Parent = music
		end
		local duckDb = cfg.Music.DuckDb or -60
		TweenService:Create(adminEventDuck, TweenInfo.new(cfg.Music.DuckIn or 1.2, Enum.EasingStyle.Sine), {
			LowGain = duckDb,
			MidGain = duckDb,
			HighGain = duckDb,
		}):Play()
		self.duck = adminEventDuck
	end
	local adminEventAudio2 = Instance.new("Part")
	adminEventAudio2.Name = "AdminEventAudio"
	adminEventAudio2.Anchored = true
	adminEventAudio2.CanCollide = false
	adminEventAudio2.CanQuery = false
	adminEventAudio2.CanTouch = false
	adminEventAudio2.Transparency = 1
	adminEventAudio2.Size = Vector3.new(0.2, 0.2, 0.2)
	adminEventAudio2.CFrame = CFrame.new(0, -5000, 0)
	adminEventAudio2.Parent = parent
	self.anchor = adminEventAudio2
	local result = failedSet()
	for k in pairs(result) do
		table.insert(self.diag.failed, k)
	end
	local function template(p: string, soundId: string, spec)
		local sound = Instance.new("Sound")
		sound.SoundId = soundId
		sound.Volume = spec.Volume or 0.6
		sound.SoundGroup = adminEventSfx
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = spec.Min or 16
		sound.RollOffMaxDistance = spec.Max or 180
		sound.Name = "Cue_" .. p
		sound.Parent = adminEventSfx
		return sound
	end
	for k, spec in pairs(cfg.Sfx) do
		local templates = {}
		for _, id in ipairs(spec.Ids or {}) do
			if type(id) == "string" and id ~= "" and not result[id] then
				table.insert(templates, template(k, id, spec))
			end
		end
		if
			#templates == 0
			and type(spec.Fallback) == "string"
			and spec.Fallback ~= ""
			and not result[spec.Fallback]
		then
			table.insert(templates, template(k, spec.Fallback, spec))
			self.diag.fallback += 1
		end
		self.templates[k] = templates
		self.specs[k] = spec
		self.rr[k] = 0
	end
	if cfg.Music.SoundId ~= "" then
		local adminEventSoundtrack = Instance.new("Sound")
		adminEventSoundtrack.Name = "AdminEventSoundtrack"
		adminEventSoundtrack.SoundId = cfg.Music.SoundId
		adminEventSoundtrack.Volume = 0
		adminEventSoundtrack.Looped = false
		adminEventSoundtrack.SoundGroup = adminEventMusic
		adminEventSoundtrack.Parent = adminEventMusic
		self.music = adminEventSoundtrack
	end
	return self
end

function EventAudio:PreloadList()
	local result = {}
	for _, list in pairs(self.templates) do
		for _, item in ipairs(list) do
			table.insert(result, item)
		end
	end
	if self.music then table.insert(result, self.music) end
	return result
end

function EventAudio:Preload(p: number)
	local contentIds = self:PreloadList()
	if #contentIds == 0 then return end
	local done = false
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(contentIds, function(p, assetFetchStatus)
				if assetFetchStatus ~= Enum.AssetFetchStatus.Success then
					table.insert(self.diag.failed, tostring(p))
				end
			end)
		end)
		done = true
	end)
	local startTime = os.clock()
	while not done and os.clock() - startTime < math.min(p, 1) do
		task.wait(0.05)
	end
end

function EventAudio:Has(key: string): boolean
	return self.templates[key] ~= nil and #self.templates[key] > 0
end

local function stat(data, key)
	local cue = data.diag.cues[key]
	if not cue then
		cue = { 0, 0 }
		data.diag.cues[key] = cue
	end
	return cue
end

function EventAudio:Play(key: string, worldPosition: Vector3?, value: number?, _: number?)
	local template = self.templates[key]
	if not template or #template == 0 then return end
	local spec = self.specs[key] or {}
	if spec.Critical then worldPosition = nil end

	local now = os.clock()
	local v = self.burst[key]
	if not v or now - v.t0 > 0.3 then
		v = { t0 = now, n = 0 }
		self.burst[key] = v
	end
	v.n += 1
	if v.n > 5 then return end
	local v2 = 1 / math.sqrt(v.n)

	local voice = self.voices[key] or 0
	if voice >= (spec.MaxVoices or 6) then return end
	self.rr[key] = self.rr[key] % #template + 1
	local instance = template[self.rr[key]]
	local function go(flag: boolean)
		if self.dead then return end
		local clone = instance:Clone()
		clone.Volume = instance.Volume * (value or 1) * v2
		clone.PlaybackSpeed = 1
		local instance2 = clone
		if worldPosition then
			local attachment = Instance.new("Attachment")
			attachment.Parent = self.anchor
			attachment.WorldPosition = worldPosition
			clone.Parent = attachment
			instance2 = attachment
		else
			clone.Parent = self.sfxGroup
		end
		self.voices[key] = (self.voices[key] or 0) + 1
		local ended = false
		local function done()
			if ended then return end
			ended = true
			self.voices[key] = math.max(0, (self.voices[key] or 1) - 1)
			instance2:Destroy()
		end
		clone.Ended:Once(done)
		task.delay(math.max(8, clone.TimeLength + 1.5), done)
		clone:Play()
		self.diag.played += 1
		if flag then self.diag.late += 1 end
		local cue = stat(self, key)
		cue[1] += 1

		task.spawn(function()
			local maxPlaybackLoudness = 0
			for _, v in ipairs({ 0.1, 0.25, 0.45, 0.8 }) do
				task.wait(if v == 0.1 then 0.1 else 0.2)
				if ended or not clone.Parent then
					break
				end
				maxPlaybackLoudness = math.max(maxPlaybackLoudness, clone.PlaybackLoudness)
			end
			if maxPlaybackLoudness > 0.5 then
				self.diag.audible += 1
				cue[2] += 1
			else
				self.diag.quiet += 1
			end
		end)
	end
	if instance.IsLoaded then
		go(false)
		return
	end
	task.spawn(function()
		local startTime = os.clock()
		while not instance.IsLoaded and os.clock() - startTime < 0.6 and not self.dead do
			task.wait()
		end
		if instance.IsLoaded then
			go(true)
		else
			self.diag.dropped += 1
		end
	end)
end

function EventAudio:Loop(key: string)
	local template = self.templates[key]
	if not template or #template == 0 then return nil end
	local clone = template[1]:Clone()
	clone.Looped = true
	clone.Volume = 0
	clone.Parent = self.sfxGroup
	clone:Play()
	local volume = template[1].Volume
	local loop = {}
	function loop.set(value: number)
		if clone.Parent then clone.Volume = volume * math.clamp(value, 0, 2) end
	end
	function loop.stop()
		if clone.Parent then
			clone:Stop()
			clone:Destroy()
		end
	end
	self.loops = self.loops or {}
	table.insert(self.loops, loop)
	return loop
end

function EventAudio:Envelope(p: number)
	local music = self.cfg.Music
	local intro = music.Intro or 0.4
	return intro * smooth(p / (music.FadeIn or 1.5))
		+ (1 - intro)
			* smooth((p - (music.SwellFrom or 0)) / math.max(0.1, (music.SwellTo or 1) - (music.SwellFrom or 0)))
end

function EventAudio:Music(p: number)
	local music = self.music
	if not music then return end
	local cfgMusic = self.cfg.Music
	local remaining = 1
	if self.fadeAt then
		remaining = 1 - smooth((os.clock() - self.fadeAt) / math.max(0.05, self.fadeDur))
	end
	local timePosition = cfgMusic.Start + p
	if not music.IsPlaying then
		if remaining <= 0 or not music.IsLoaded or timePosition < 0 then return end
		music.TimePosition = math.max(0, timePosition)
		music:Play()
	elseif math.abs(music.TimePosition - timePosition) > cfgMusic.ResyncAbove then
		music.TimePosition = timePosition
	end
	music.Volume = cfgMusic.Volume * self:Envelope(p) * remaining
end

function EventAudio:Wind(p: number, p2: number, p3: number, p4: number)
	local wind = self.wind
	if p <= 0.001 and (not wind or not wind.on) then return end
	if not wind then
		local function loop(soundId: string)
			local adminEventWind = Instance.new("Sound")
			adminEventWind.Name = "AdminEventWind"
			adminEventWind.SoundId = soundId
			adminEventWind.Looped = true
			adminEventWind.Volume = 0
			adminEventWind.SoundGroup = self.sfxGroup
			adminEventWind.Parent = self.sfxGroup
			return adminEventWind
		end
		wind = {
			bed = loop("rbxassetid://92609539821149"),
			spear = loop("rbxassetid://9113287001"),
			inten = 0.4,
			pitch = 1,
			on = false,
		}
		self.wind = wind
	end
	if p > 0.001 and not wind.on then
		wind.on = true
		wind.bed:Play()
		wind.spear.TimePosition = 8
		wind.spear:Play()
	end
	local v = 1 / ((p2 / 16) ^ 2 + 1)
	local clamped = math.clamp(p3 / 60, -1, 1)
	local remaining = 1 - math.exp(-p4 * 3.2)
	wind.inten += (v * 0.7 + 0.3 - wind.inten) * remaining
	wind.pitch += (clamped * 0.15 * (v * 0.65 + 0.35) + 1 - wind.pitch) * (1 - math.exp(-p4 * 2.4))
	local remaining2
	if self.fadeAt then
		remaining2 = math.max(0, 1 - (os.clock() - self.fadeAt) / math.max(0.1, self.fadeDur))
	else
		remaining2 = 1
	end
	wind.bed.Volume = p * 0.46 * (0.65 + 0.35 * wind.inten) * remaining2
	wind.bed.PlaybackSpeed = (0.95 + 0.08 * wind.inten) * (1 + (wind.pitch - 1) * 0.5)
	wind.spear.Volume = p * 0.6 * wind.inten * remaining2
	wind.spear.PlaybackSpeed = (0.74 + 0.12 * wind.inten) * wind.pitch
	if p <= 0.001 and wind.on then
		wind.on = false
		wind.bed:Stop()
		wind.spear:Stop()
	end
end

function EventAudio:FadeOut(fadeDur: number)
	if not self.fadeAt then
		self.fadeAt = os.clock()
		self.fadeDur = fadeDur
	end
	for _, loop in ipairs(self.loops or {}) do
		pcall(loop.stop)
	end
end

function EventAudio:_releaseDuck()
	local duck = self.duck
	self.duck = nil
	if not duck or not duck.Parent then return end
	local tween = TweenService:Create(duck, TweenInfo.new(self.cfg.Music.DuckOut or 2, Enum.EasingStyle.Sine), {
		LowGain = 0,
		MidGain = 0,
		HighGain = 0,
	})
	tween.Completed:Once(function(playbackState)
		if playbackState == Enum.PlaybackState.Completed then duck:Destroy() end
	end)
	tween:Play()
end

function EventAudio:Report(): string
	local diag = self.diag
	local adminEventAudioPreload = LocalPlayer:GetAttribute("AdminEventAudioPreload")
	local decoded = {}
	if type(adminEventAudioPreload) == "string" then
		pcall(function() decoded = HttpService:JSONDecode(adminEventAudioPreload) end)
	end
	local cues = {}
	for k, cue in pairs(diag.cues) do
		table.insert(cues, ("%s %d/%d"):format(k, cue[2], cue[1]))
	end
	table.sort(cues)
	return HttpService:JSONEncode({
		at = os.time(), device = game:GetService("UserInputService").TouchEnabled and "touch" or "desktop",
		preload = { n = decoded.n, ok = decoded.ok, secs = decoded.secs }, failed = diag.failed, fallback = diag.fallback,
		played = diag.played, audible = diag.audible, quiet = diag.quiet, late = diag.late, dropped = diag.dropped, cues = cues,
	})
end

function EventAudio:Destroy(flag: boolean?)
	if self.dead then return end
	self.dead = true
	local cfg = self.cfg
	if LocalPlayer.UserId == cfg.OwnerUserId then
		pcall(function()
			local adminEventAudioDiag = ReplicatedStorage:WaitForChild("Remotes"):FindFirstChild("AdminEventAudioDiag")
			if adminEventAudioDiag then
				adminEventAudioDiag:FireServer(self:Report():sub(1, 2900))
			end
		end)
	end
	for _, loop in ipairs(self.loops or {}) do
		pcall(loop.stop)
	end
	if self.anchor then self.anchor:Destroy() end
	if self.folder then self.folder:Destroy() end
	if self.sfxGroup then self.sfxGroup:Destroy() end
	if flag then
		self.duck = nil
	else
		self:_releaseDuck()
	end
end

return EventAudio