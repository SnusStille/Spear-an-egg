local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local HatchCine = Players.LocalPlayer
	:WaitForChild("PlayerScripts")
	:WaitForChild("Controllers")
	:WaitForChild("ThrowModules")
	:WaitForChild("HatchCine")
local voice = {
	{
		v = 89754357573422,
		s = 128832165039699,
		v0 = 79630957745586,
		s0 = 70930736796397,
		text = "HOW DARE YOU!",
		g = 1.14,
	},
	{
		v = 80433491023851,
		s = 94692510625956,
		v0 = 94155742127679,
		s0 = 113607994420333,
		text = "That sword won't save you.",
		g = 1.12,
	},
	{
		v = 90012714859056,
		s = 134015235261301,
		v0 = 84487723081134,
		s0 = 82770465266405,
		text = "THIS ISN'T OVER!",
		g = 1.02,
	},
}

local new = {
	drawE = { { 137265620816286, 0.15 } }, sealE = { { 130425949570015, 0.05 } }, wakeE = { { 131937609084357, 0.04 } },
	lunge = { { 96610151636531 } }, land = { { 104351743186900, 0.155 } }, stop = { { 127027136506642, 0.21 } },
	strain = { { 105617187235547, 0.16 } }, boom = { { 103383806479203, 0.075 } },
	crash = { { 119843846843336, 0.25 } }, drawF = { { 138699670957020, 0.18 } }, drop = { { 117855490934437, 0.345 } },
	lift = { { 78586240514495 } },
	sealP = { { 98361976105052, 0.3 } }, wakeP = { { 93241561404659, 0.17 } }, clash = { { 105076800194907 } },
	sweep = { { 78409369938812, 0.22 } }, slam = { { 120082061242503, 0.26 } }, charge = { { 98649111303068, 1.04 } },
	blast = { { 102274022296241, 0.21 } }, carve = { { 85556091113276, 0.3 } }, rift = { { 75944704766369, 0.66 } },
	shut = { { 131328809859901 } }, sheathe = { { 115308802962983 } },

	edge = {
		{ 132082599644829 },
		{ 90307108416548 },
		{ 107725665699492 },
		{ 96227327479329 },
		{ 91656231448100 },
		{ 70841540850896 },
	},
	heavy = { { 98420933452234 }, { 111702886251453 }, { 140690477102485 } }, first = { { 124331311505289 } },
	lock = { { 85804035005125 } },
	swing = { { 100612530211657 }, { 86505598517591 }, { 98189834546740 }, { 136425637452489 } },
	swingBig = { { 96924006994048 }, { 72654782437555 } },
}

local DuelSound = {}
DuelSound.__index = DuelSound
DuelSound.NEW = new
DuelSound.VOICE = voice

local function broken(): boolean
	return game:GetService("RunService"):IsStudio()
		and game:GetService("Players").LocalPlayer:GetAttribute("DuelBreak") == "sounds"
end
local function id(p)
	return "rbxassetid://" .. (broken() and 1 or p)
end

function DuelSound.new(folder, p)
	local self = setmetatable({ folder = folder, m = p, n = 0, live = {} }, DuelSound)
	local success, result = pcall(function() return require(HatchCine:WaitForChild("HuntSound")) end)
	if success then
		self.h = result.new({ tierOf = function(): string return "Cosmic" end })
		pcall(result.Want, "Cosmic")
	end
	self.bank = ReplicatedStorage.Assets:FindFirstChild("Sounds")
	local sfx = SoundService:FindFirstChild("SFX")
	self.group = require(script.Parent:WaitForChild("DuelWorld")).group
		or (if sfx and sfx:IsA("SoundGroup") then sfx else nil)

	local duelImpact = Instance.new("SoundGroup")
	duelImpact.Name = "DuelImpact"
	duelImpact.Volume = 1
	duelImpact.Parent = self.group or SoundService
	local compressorSoundEffect = Instance.new("CompressorSoundEffect")
	compressorSoundEffect.Threshold = -10
	compressorSoundEffect.Ratio = 7
	compressorSoundEffect.Attack = 0.001
	compressorSoundEffect.Release = 0.1
	compressorSoundEffect.GainMakeup = 3.7
	compressorSoundEffect.Priority = 1
	compressorSoundEffect.Parent = duelImpact
	local distortionSoundEffect = Instance.new("DistortionSoundEffect")
	distortionSoundEffect.Level = 0.28
	distortionSoundEffect.Priority = 5
	distortionSoundEffect.Parent = duelImpact
	self.impact = duelImpact

	local duelSteel = Instance.new("SoundGroup")
	duelSteel.Name = "DuelSteel"
	duelSteel.Volume = 1
	duelSteel.Parent = self.group or SoundService
	local compressorSoundEffect2 = Instance.new("CompressorSoundEffect")
	compressorSoundEffect2.Threshold = -18
	compressorSoundEffect2.Ratio = 3.2
	compressorSoundEffect2.Attack = 0.004
	compressorSoundEffect2.Release = 0.07
	compressorSoundEffect2.GainMakeup = 9.5
	compressorSoundEffect2.Priority = 1
	compressorSoundEffect2.Parent = duelSteel
	local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
	equalizerSoundEffect.LowGain = -1
	equalizerSoundEffect.MidGain = 1
	equalizerSoundEffect.HighGain = 2
	equalizerSoundEffect.Priority = 3
	equalizerSoundEffect.Parent = duelSteel
	self.steel = duelSteel
	self.voice = {}
	local list = {}
	for i, v in ipairs(voice) do
		local sound = Instance.new("Sound")
		sound.Name = "VeyrathVoice" .. i
		sound.SoundId = id(v.v)
		sound.Volume = 1.45 * (v.g or 1)
		sound.SoundGroup = self.group
		sound.RollOffMode, sound.RollOffMinDistance, sound.RollOffMaxDistance = Enum.RollOffMode.InverseTapered, 120, 2000
		local sound2 = Instance.new("Sound")
		sound2.Name = "VeyrathSpace" .. i
		sound2.SoundId = id(v.s)
		sound2.Volume = 0.88 * (v.g or 1)
		sound2.SoundGroup = self.group
		sound2.Parent = folder
		sound.Parent = folder
		self.voice[i] = { sound, sound2 }
		table.insert(list, sound)
		table.insert(list, sound2)
	end
	self.new = {}
	self.turn = {}
	for k, list2 in pairs(new) do
		for i, item in ipairs(list2) do
			local sound = Instance.new("Sound")
			sound.Name = "Duel_" .. k .. i
			sound.SoundId = id(item[1])
			sound.SoundGroup = self.group
			sound:SetAttribute("Lead", item[2] or 0)
			sound.Parent = folder
			self.new[k] = self.new[k] or {}
			table.insert(self.new[k], sound)
			table.insert(list, sound)
		end
		self.turn[k] = math.random(0, 5)
	end
	self.list = list
	return self
end
function DuelSound:preload()
	pcall(function() ContentProvider:PreloadAsync(self.list) end)
	for i, v in ipairs(voice) do
		for j, key in ipairs({ "v0", "s0" }) do
			local sound = self.voice[i][j]
			if not sound.IsLoaded and v[key] then
				sound.SoundId = id(v[key])
				sound.PlaybackSpeed = 0.9
				pcall(function() ContentProvider:PreloadAsync({ sound }) end)
			end
		end
	end
end
function DuelSound:play(p, p2, p3, p4)
	if self.h then
		local success, result = pcall(self.h.play, self.h, p, p2, p3, p4)
		return success and result or nil
	end
end
function DuelSound:asset(childName, volume, playbackSpeed)
	local sound = self.bank and self.bank:FindFirstChild(childName, true)
	if not sound or not sound:IsA("Sound") or sound.SoundId == "" then return end
	local soundClone = sound:Clone()
	local group = self.group
	soundClone.Volume = volume
	soundClone.PlaybackSpeed = playbackSpeed or 1
	soundClone.SoundGroup = group
	soundClone.Parent = self.folder
	soundClone:Play()
	task.delay(5, function() soundClone:Destroy() end)
	return soundClone
end

function DuelSound:own(key, p, playbackSpeed, value: number?)
	local entry = self.new[key]
	if not entry then return false end
	self.turn[key] += 1
	local len = #entry
	local entry2 = self.turn[key]

	local found
	for i = 0, len - 1 do
		local entry3 = entry[(entry2 + i) % len + 1]
		if entry3.IsLoaded then
			found = entry3
			break
		end
	end

	if not found then return false end
	local clone = found:Clone()
	clone.Volume, clone.PlaybackSpeed = p * 0.82, playbackSpeed or 1
	clone.TimePosition = found:GetAttribute("Lead") + (value or 0)
	clone.Parent = self.folder
	clone:Play()
	task.delay(6, function() clone:Destroy() end)
	return clone
end

function DuelSound:layer(p, p2, playbackSpeed, data)
	task.delay(data.wait or 0, function()
		if self.dead then return end
		local instance = self:own(p, p2, playbackSpeed, data.skip)
		if not instance then return end
		if self.impact and not data.dry then instance.SoundGroup = self.impact end
		if data.eq then
			local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
			local lowGain = data.eq[1]
			local midGain = data.eq[2]
			local highGain = data.eq[3]
			equalizerSoundEffect.LowGain = lowGain
			equalizerSoundEffect.MidGain = midGain
			equalizerSoundEffect.HighGain = highGain
			equalizerSoundEffect.Parent = instance
		end
		if data.fade then
			task.delay(data.fade[1], function()
				if instance.Parent then
					TweenService:Create(instance, TweenInfo.new(data.fade[2]), { Volume = 0 }):Play()
				end
			end)
		end
	end)
end

function DuelSound:blade(p, p2, playbackSpeed)
	local ringing = self:own(p, p2 * 0.9 / 0.82, playbackSpeed)
	if not ringing then return false end
	if self.steel then ringing.SoundGroup = self.steel end
	local ringing2 = self.ringing
	if ringing2 and ringing2.Parent then
		TweenService:Create(ringing2, TweenInfo.new(0.055), { Volume = 0 }):Play()
	end
	self.ringing = ringing
	return ringing
end
function DuelSound:say(key)
	local entry = self.voice[key]
	local head = self.m.E.A.parts.Head
	if head then entry[1].Parent = head end
	entry[1]:Play()
	entry[2]:Play()
end
function DuelSound:bed(p, p2, p3, p4)
	if self.h then pcall(self.h.bed, self.h, p, p2, p3, p4) end
end
function DuelSound:off(p, p2)
	if self.h then pcall(self.h.off, self.h, p, p2) end
end
local function rnd(p, p2)
	return p + (p2 - p) * math.random()
end
local function pick(list)
	return list[math.random(#list)]
end

local functions = {}
function functions.voice(object, p)
	object:say(p)
end
function functions.grab(self, kind: string)
	self:asset("SpearFlourish", if kind == "E" then 0.28 else 0.2, if kind == "E" then 0.8 else 1)
end
function functions.draw(self, kind: string)
	self:asset("SpearEquip", if kind == "E" then 0.75 else 0.6, if kind == "E" then 0.82 else 1.05)
end
function functions.seal(self, kind: string)
	self:play(
		kind == "E" and "eclipse" or "luckFlow2",
		if kind == "E" then 0.5 else 0.6,
		if kind == "E" then 1 else 1.1
	)
end
function functions.swing(self, kind: string, value: number?)
	self:play("windUp", 0.5 + 0.15 * (value or 1), (kind == "E" and 0.82 or 1) * rnd(0.97, 1.03))
	if (value or 1) > 1.4 then self:play("giantBlade", 0.42, if kind == "E" then 0.95 else 1.12) end
end
function functions.wake(self, kind: string)
	self:play("finisher", 0.7, if kind == "E" then 0.8 else 1.05)
	self:play(kind == "E" and "bomb2b" or "bomb2a", 0.55, if kind == "E" then 0.85 else 1.1)
	if kind == "P" then self:play("divineLand", 0.5) end
end
function functions.hush(self)
	self:play("smokeBreath", 0.3, 0.8)
end

function functions.invite(self)
	self:play("smokeBreath", 0.5, 0.62)
	self:bed("hang", "holeBed", 0.7, 0.72)
	self.hanging = true
	task.spawn(function()
		task.wait(0.12)
		while self.hanging and not self.dead do
			self:own("land", 0.95, 0.62)
			task.wait(0.24)
			if not self.hanging or self.dead then
				break
			end
			self:own("land", 0.6, 0.56)
			task.wait(0.62)
		end
	end)
end
function functions.release(self, _)
	self.hanging = false
	self:off("hang", 0.12)
	self:own("lunge", 1.2, 1.22)
	self:own("swingBig", 1, 1.1)
end
function functions.launch(self)
	self:play("launch", 0.7, 0.92)
	self:play("stompEgg", 0.6, 0.95)
end
function functions.land(self)
	self:play("slamHeavy", 0.8, 0.9)
	self:play("giantBlade", 0.4, 1.1)
end
function functions.hero(self)
	self:play("snapBack", 0.4, 1.1)
end
function functions.stop(self)
	self:play("finisher", 0.9, 1)
	self:asset("R2Train_HeavyHit2", 0.8, 0.9)
	self:play("bomb1c", 0.55, 1.05)
end
function functions.strain(self)
	self:play("smokeBreath", 0.45, 0.7)
end
function functions.palm(self)
	self:play("step2", 0.5, 0.8)
end
function functions.boom(self)
	self:play("bomb3b", 0.95, 1)
	self:play("bom4", 0.6, 1)
	self:play("divineLand", 0.6, 0.9)
end
function functions.crash(self)
	self:play("slamHeavy", 1, 0.8)
	self:play("shatter2", 0.5, 0.9)
	self:play("bomb3c", 0.75, 0.85)
	self:asset("CineExplosionHeavy", 0.5, 1)
end
function functions.fall(self)
	self:play("stomp", 0.5, 0.8)
end
function functions.clang(self, _, p)
	if self.lastClang and os.clock() - self.lastClang < 0.05 then return end
	self.lastClang = os.clock()
	self:asset("R2Train_TwinHit1", 0.25 + 0.7 * p, rnd(0.78, 0.9))
	self:asset("R2Train_Bell", 0.12 + 0.3 * p, rnd(0.7, 0.78))
end
function functions.lift(self)
	self:asset("SpearFlourish", 0.4, 0.75)
end
function functions.rise(self)
	self:play("smokeBreath", 0.5, 0.75)
	self:play("step1", 0.5, 0.7)
end
function functions.ready(self)
	self:play("windUp", 0.3, 0.8)
end
function functions.lunge(self)
	self:play("launch", 0.85, 1.05)
	self:play("stompEgg", 0.6, 1.1)
end
function functions.clash(self)
	self:play("finisher", 1, 0.95)
	self:asset("R2Train_HeavyHit1", 0.9, 0.85)
	self:asset("R2Train_Bell", 0.5, 0.6)
	self:play("bomb3a", 0.9, 0.95)
	self:play("bom3", 0.5)
end
function functions.part(self)
	self:play("windUp", 0.4, 0.9)
end

function functions.tap(self, _, p)
	self.n += 1
	local list = { "R2Train_TwinHit1", "R2Train_Hit1", "R2Train_TwinHit2", "R2Train_Hit3", "R2Train_Hit2" }
	local index = self.n * 2 % #list + 1
	self:asset(list[index], 0.46 + 0.16 * p, rnd(1.02, 1.16) - 0.1 * (p - 1))
	self:play(
		({ "hitA1", "twin1", "hitA2", "twin2", "hitA3", "twin3" })[self.n % 6 + 1],
		0.34 + 0.14 * p,
		rnd(0.96, 1.06) - 0.08 * (p - 1)
	)
	if p > 1.25 then
		self:play("bomb1" .. pick({ "a", "b", "c", "d" }), 0.3 * p, rnd(0.98, 1.08))
	end
end
function functions.hit(self, key)
	local v = ({ 2, 1.3, 1.5, 1.7, 2.3, 2 })[key] or 1.8
	functions.tap(self, 0, v)
	if v >= 1.7 then
		self:play("finisher", 0.6, 1.02)
		self:play("bomb2" .. pick({ "a", "b", "c", "d" }), 0.6, 1)
	end
end
function functions.hop(self)
	self:play("vault", 0.6, 1.05)
end
function functions.sweep(self)
	self:play("giantBlade", 0.8, 0.85)
end
function functions.leap(self)
	self:play("launch", 0.7, 0.9)
end
function functions.slam(self)
	self:play("slamHeavy", 1, 0.82)
	self:play("bomb3d", 0.9, 0.9)
	self:asset("CineExplosionHeavy", 0.45, 0.95)
end
function functions.dash(self)
	self:play("launch", 0.55, 1.2)
end

function functions.heroLeap(self)
	self:play("launch", 0.8, 0.9)
	self:play("stompEgg", 0.6, 0.95)
end
function functions.sprint(self)
	self:play("launch", 0.5, 1.15)
end
function functions.leap2(self)
	self:play("launch", 0.9, 0.95)
end
function functions.thud(self)
	self:play("slamHeavy", 0.8, 0.95)
end
function functions.zip(self)
	self:play("launch", 0.6, 1.25)
end
function functions.crater(object)
	functions.slam(object)
end
function functions.burst(object)
	functions.blast(object)
end
function functions.final(object)
	functions.clash(object)
	functions.boom(object)
end
function functions.lunge2(self)
	self:play("launch", 0.6, 1.1)
end
function functions.charge(self)
	self:play("charge", 0.6, 1.1)
end
function functions.blast(self)
	self:play("bomb3c", 1, 0.9)
	self:play("bom5", 0.7, 0.95)
	self:play("collapse2", 0.5, 1.1)
end
function functions.dig(self)
	local instance = self:asset("CineRumble", 0.5, 1.6)
	if instance then TweenService:Create(instance, TweenInfo.new(1.4), { Volume = 0 }):Play() end
	self:asset("R2Train_TwinHit2", 0.5, 0.8)
end
function functions.rift(self)
	self:play("riftOpen", 0.75, 0.9)
	self:bed("rift", "holeBed", 0.5, 0.95)
end
function functions.sheathe(self)
	self:play("windUp", 0.45, 0.85)
end
function functions.click(self)
	self:asset("SpearHolster", 0.7, 0.85)
end
function functions.retreat(self)
	self:play("smokeBreath", 0.4, 0.7)
end
function functions.gone(self)
	self:play("gone", 0.6, 0.85)
end
function functions.shut(self)
	self:off("rift", 0.4)
	self:play("collapse2", 0.75, 1.05)
	task.delay(0.42, function()
		if not self.dead then self:play("bomb3b", 0.8, 0.95) end
	end)
end
function functions.fade(self)
	self:play("luckFlow2", 0.35, 1.25)
end
function functions.foot(self, kind: string, list)
	if list[1] == "step" and (self.lastStep or 0) < os.clock() - 0.09 then
		self.lastStep = os.clock()
		self:play("step" .. math.random(3), if kind == "E" then 0.26 else 0.17, if kind == "E" then 0.8 else 1.05)
	end
end

local functions2 = {
	draw = function(object, kind: string)
		return object:own(kind == "E" and "drawE" or "drawF", if kind == "E" then 0.9 else 0.72)
	end,
	seal = function(object, kind: string)
		return object:own(kind == "E" and "sealE" or "sealP", 0.62)
	end,
	wake = function(object, kind: string)
		return object:own(kind == "E" and "wakeE" or "wakeP", 1.25)
	end,
	swing = function(object, _, p): boolean
		if object.new.swing then
			if p == 1.6 then
				object:own("swingBig", 45 / 82, rnd(0.97, 1.03), 0.1)
			end
			return true
		end
		return false
	end,
	air = function(object, kind: string, p: number): boolean
		if object.new.swing then
			local own = object:own(
				p > 1 and "swingBig" or "swing",
				(p > 1 and 0.4 or 0.27) * 0.9 / 0.82,
				rnd(0.95, 1.05) * (kind == "E" and 0.95 or 1.03)
			)
			if own and object.steel then own.SoundGroup = object.steel end
		end
		return true
	end,
	launch = function(object) return object:own("lunge", 0.85, 0.96) end,
	lunge = function(object): boolean
		if object:own("lunge", 1.35, 0.96) then
			object:own("land", 0.7, 0.9)
			object:layer("sweep", 1.05, 0.74, { dry = true, skip = 0.06 })
			return true
		end
		return false
	end,
	lungeP = function(object): boolean
		if object:own("lunge", 1.3, 1.1) then
			object:own("land", 0.6, 1.05)
			object:layer("sweep", 1, 0.92, { dry = true, skip = 0.06 })
			return true
		end
		return false
	end,
	lunge2 = function(object) return object:own("lunge", 0.32, 1.12) end, dash = function(object)
		return object:own("lunge", 0.3, 1.18)
	end,
	leap = function(object) return object:own("lunge", 0.45, 0.9) end,
	land = function(object) return object:own("land", 1.2) end, stop = function(object)
		return object:own("stop", 1.5)
	end,
	strain = function(object) return object:own("strain", 0.5) end, boom = function(object)
		return object:own("boom", 1.4)
	end,
	crash = function(object) return object:own("crash", 1.4) end,

	clang = function(object, _, p: number): boolean
		if object.lastClang then return true end
		if p < 0.6 then
			if not object.touched then
				object.touched = true
				object:own("edge", 0.16, 1.18)
			end
			return true
		end
		if not object:own("drop", 1.15) then return false end
		object.lastClang = os.clock()
		return true
	end,
	lift = function(object) return object:own("lift", 0.75) end, clash = function(object): boolean
		if object.new.first then
			object:blade("first", 1)
			object:own("clash", 0.62)
			return true
		end
		return false
	end,
	sweep = function(object) return object:own("sweep", 0.62) end,

	slam = function(object): boolean
		if not object.new.slam then return false end
		object:layer("slam", 0.8, 1, { skip = 0.01 })
		object:layer("crash", 1.6, 0.86, { skip = 0.005, eq = { -12, 2, 4 }, wait = 0.012 })
		object:layer("boom", 1.25, 0.8, { skip = 0.045, eq = { -3, 3, 1 }, wait = 0.045 })
		object:layer("blast", 0.8, 0.72, { skip = 0.34, eq = { 2, 0, -3 }, wait = 0.08, fade = { 0.6, 1.2 } })
		return true
	end,

	foot = function(object, _, list)
		if list[1] ~= "plant" and not list[5] then
			return false
		end
		if (object.lastPlant or 0) > os.clock() - 0.12 then return true end
		object.lastPlant = os.clock()
		if object.m.real < 1 then return true end
		return object:own("land", if list[1] == "plant" then 0.42 else 0.2, if list[1] == "plant" then 1.12 else 1.4)
	end,
	drag = function(object): boolean
		object:layer("carve", 0.15, 0.86, { dry = true, skip = 0.15, fade = { 0.2, 0.22 } })
		return true
	end,
	skid = function(object): boolean
		object:layer("sweep", 0.26, 0.72, { dry = true, skip = 0.05 })
		return true
	end,
	fall = function(object) return object:own("land", 0.8, 0.88) end,
	gather = function(object): boolean
		object:own("charge", 0.5)
		return true
	end,
	charge = function(p): boolean return p.new.charge ~= nil end, blast = function(object)
		return object:own("blast", 1.8)
	end,
	dig = function(object) return object:own("carve", 0.5) end, sheathe = function(object)
		return object:own("sheathe", 0.6)
	end,
	click = function(p): boolean return p.new.sheathe ~= nil end,
	rift = function(object): boolean
		if object:own("rift", 0.55) then
			object:bed("rift", "holeBed", 0.35, 0.95)
			return true
		end
		return false
	end,
	shut = function(object): boolean
		if object:own("shut", 0.9) then
			object:off("rift", 0.4)
			return true
		end
		return false
	end,

	tap = function(object, _, p): boolean
		if not object.new.edge then return false end
		if p >= 1.5 then
			object:blade("heavy", 0.6, rnd(0.99, 1.04))
		else
			object:blade("edge", 0.5 + 0.22 * (p - 1), rnd(0.975, 1.035) - 0.12 * (p - 1))
		end
		return true
	end,
	heroLeap = function(object): boolean
		if object:own("lunge", 1.3, 0.92) then
			object:own("land", 1, 0.85)
			object:layer("sweep", 1.05, 0.66, { dry = true, skip = 0.06 })
			object:layer("crash", 0.7, 0.95, { skip = 0.005, eq = { -10, 2, 3 } })
			return true
		end
		return false
	end,
	sprint = function(object, kind: string)
		return object:own("lunge", 0.5, if kind == "E" then 1 else 1.16)
	end,
	leap2 = function(object): boolean
		if object:own("lunge", 1.15, 0.95) then
			object:own("land", 0.85, 0.9)
			object:layer("lunge", 0.95, 1.12, { dry = true, wait = 0.05 })
			object:layer("sweep", 0.8, 0.72, { dry = true, skip = 0.06 })
			return true
		end
		return false
	end,
	thud = function(object, kind: string, p): boolean
		if object:own("land", 1.15 * p, if kind == "E" then 0.88 else 1) then
			object:layer("crash", 0.55 * p, 1, { skip = 0.005, eq = { -8, 1, 3 } })
			return true
		end
		return false
	end,
	zip = function(object): boolean
		if object:own("lunge", 0.75, 1.14) then
			object:layer("sweep", 0.5, 0.95, { dry = true, skip = 0.06 })
			return true
		end
		return false
	end,
	crater = function(object): boolean
		if not object.new.slam then return false end
		object:layer("slam", 0.72, 1.03, { skip = 0.01 })
		object:layer("crash", 1.35, 0.92, { skip = 0.005, eq = { -10, 2, 4 }, wait = 0.01 })
		object:layer("boom", 0.9, 0.88, { skip = 0.045, eq = { -3, 2, 1 }, wait = 0.03 })
		return true
	end,
	gather2 = function(object) return object:own("charge", 0.55, 1.1) end,
	burst = function(object): boolean
		if object:own("blast", 1.35, 1.05) then
			object:own("wakeP", 0.85)
			return true
		end
		return false
	end,
	wind = function(object): boolean
		if object:own("sealP", 0.85) then
			object:layer("charge", 0.4, 1.15, { dry = true })
			return true
		end
		return false
	end,

	final = function(object): boolean
		if not object.new.first then return false end
		object:blade("first", 1.1)
		object:own("clash", 0.8)
		object:layer("slam", 0.75, 0.96, { skip = 0.01 })
		object:layer("boom", 1.45, 0.86, { skip = 0.045, eq = { -2, 3, 1 } })
		object:layer("blast", 0.9, 0.84, { skip = 0.05, wait = 0.06, fade = { 1, 1.4 } })
		return true
	end,
	save = function(object) return object:own("stop", 0.75, 0.78) end,
	back = function(object): boolean
		if object.new.edge then
			object:blade("edge", 0.5, 0.8)
			return true
		end
		return false
	end,
	hit = function(object, key): boolean
		if not object.new.edge then return false end
		if key == 6 or key == 14 then
			object:blade("lock", 1)
		elseif key == 2 or key == 3 then
			object:blade("edge", 0.67, 0.965)
		else
			object:blade(
				"heavy",
				({ 0.9, 0, 0, 0.78, 0.98, 0, 0.85, 0.85, 1.05, 0.95, 1, 0.98, 1.05, 0, 0.85, 0.88, 1.05 })[key] or 0.85,
				({ [5] = 0.97, [7] = 1.05, [8] = 1.02, [9] = 0.92, [11] = 1.04, [13] = 0.92, [16] = 1.04, [17] = 0.95 })[key]
					or 1
			)
		end
		return true
	end,
}
function DuelSound:cue(key, p, p2, p3)
	if self.dead then return end
	local callback = functions2[key]
	if callback and Players.LocalPlayer:GetAttribute("DuelQuiet") then return end
	if callback then
		local success, result = pcall(callback, self, p, p2, p3)
		if success and result then return end
	end
	self:old(key, p, p2, p3)
end
function DuelSound:old(key, p, p2, p3)
	local callback = functions[key]
	if callback and not self.dead then pcall(callback, self, p, p2, p3) end
end
function DuelSound:destroy()
	self.dead = true
	local impact, steel = self.impact, self.steel
	task.delay(3, function()
		impact:Destroy()
		steel:Destroy()
	end)
	self:off("rift", 0.3)
	if self.h then
		pcall(function()
			for k in pairs(table.clone(self.h.live)) do
				self.h:fade(k, 0.5)
			end
		end)
		pcall(function() require(HatchCine.HuntSound).Rest() end)
	end
end
return DuelSound