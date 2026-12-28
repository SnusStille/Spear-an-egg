local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local Assets = game:GetService("ReplicatedStorage"):WaitForChild("Assets")
local Sounds = Assets:FindFirstChild("Sounds")

local CineSfx = {}
CineSfx.__index = CineSfx

CineSfx.Bank = {
	impact = { asset = "TrainThud", vol = 0.55, speed = 0.85 },
	dust = { asset = "EggSand", vol = 0.45 },
	jump = { asset = "TrainSwing", vol = 0.45, speed = 0.9, jitter = 0.06 },
	land = { id = 9125965076, vol = 0.42, speed = 1.15, maxLen = 0.7, fade = 0.2 },
	landThud = { asset = "TrainThud", vol = 0.4, speed = 1.15 },
	cloth = { asset = "TrainSwing", vol = 0.14, speed = 1.45, jitter = 0.08 },
	step = { id = 9125965076, vol = 0.16, speed = 1.6, maxLen = 0.25, fade = 0.08 },
	grip = { asset = "TrainRegrab", vol = 0.6 },
	strain = { id = 9125883658, vol = 0.42, speed = 0.9, maxLen = 0.55, fade = 0.15 },
	extract = { id = 9116909278, vol = 0.5 },
	crack = { id = 9118585250, vol = 0.5, maxLen = 1.3, fade = 0.4 },
	shift = { id = 9118649657, vol = 0.5, maxLen = 1.5, fade = 0.4 },
	energy = { asset = "CineRiser", vol = 0.32, maxLen = 1.5, fade = 0.3 },
	stones = { id = 9118584956, vol = 0.48, maxLen = 1.1, fade = 0.35 },
	burst = { asset = "EggEmerge", vol = 0.7 },
	boom = { asset = "CineExplosion", vol = 0.22, speed = 1.25 },
	fly = { asset = "EggWhoosh", vol = 0.55 },
	flip = {
		asset = "TrainSwing",
		vol = 0.5,
		speed = 0.78,
	},

	esImpact = {
		id = 116704257383299,
		vol = 0.7,
		lead = 0,
	},
	secPullBuild = { id = 80361914915759, vol = 0.8, fade = 0.02 },
	secLevBuild = { id = 118729640512748, vol = 0.85, fade = 0.02 },
	secStrain = { id = 90383981799101, vol = 0.3 },
	secExtract = { id = 100197757484728, vol = 0.75, lead = 0.02 },
	secRupture = { id = 135705460531680, vol = 0.8, lead = 0.02 },
	secColor = { id = 126784750623915, vol = 0.65, lead = 0 },
	esStrain = { id = nil, vol = 0.45 },

	esResist = { id = 9118649657, vol = 0.45, start = 1.35, fade = 0.2 },

	esFree = { id = 86047113577005, vol = 0.65, lead = 0.04 },
	esCrack = {
		id = 136640575357839, vol = 0.72, lead = 0.2,
		layers = {
			{ key = "eggCrack2", delay = 0.2, vol = 0.5 },
			{ key = "eggCrack3", delay = 0.41, vol = 0.42, speed = 1.08 },
		},
	},
	esShake = { id = 122120240986993, vol = 0.58, lead = 0.08 },
	esSword = { id = nil, vol = 0.5, lead = 0 },
	esHatch = {
		id = 137492783064203, vol = 0.82, lead = 0.12,
		layers = {
			{ key = "eggCrack3", delay = 0.1, vol = 0.6, speed = 0.92 },
			{ key = "stones", delay = 0.1, vol = 0.34, speed = 1.25 },
		},
	},
	eggCrack1 = { asset = "EggCrack1", vol = 0.6 },
	eggCrack2 = { asset = "EggCrack2", vol = 0.65 },
	eggCrack3 = { asset = "EggCrack3", vol = 0.7 },
	hatch = { asset = "EggBurst", vol = 0.8 },
	hatchSweet = { asset = "CineHatch", vol = 0.35 },
	reveal = { asset = "EggReveal", vol = 0.6 },
	claim = { asset = "CineClaim", vol = 0.5 },

	pullStrain = { id = 9125883658, vol = 0.5, speed = 0.78, maxLen = 0.75, fade = 0.2 },
	pullFail = { asset = "TrainThud", vol = 0.55, speed = 0.7 },
	clunk = { id = 9118598722, vol = 0.5, speed = 0.9 },
	rumble = { asset = "CineRumble", vol = 0.55 },
	crackBig = { id = 9118585250, vol = 0.7, speed = 0.8, maxLen = 1.6, fade = 0.5 },
	zap = { id = 9116277954, vol = 0.32, jitter = 0.18 },
	crackle = { id = 9116274992, vol = 0.3, jitter = 0.12 },
	thunder = { id = 9113169432, vol = 0.55, maxLen = 1.8, fade = 0.7 },
	hum = { id = 9114343925, vol = 0.32 },
	charge = { id = 9114344093, vol = 0.42, maxLen = 2.6, fade = 0.6 },
	pulse = { id = 9125484367, vol = 0.22, speed = 1.45, maxLen = 0.8, fade = 0.3 },
	rupture = { asset = "CineExplosionHeavy", vol = 0.75 },
	ruptureBoom = { id = 103410515538241, vol = 0.55 },
	slam = { id = 9114362615, vol = 0.6 },
	rubble = { id = 9118588165, vol = 0.55 },
	debrisRoll = { id = 9118691819, vol = 0.42, maxLen = 1.8, fade = 0.5 },
	blast = { id = 9113202345, vol = 0.5 },
	skid = { asset = "EggSand", vol = 0.55, speed = 1.2 },
	leap = { id = 9114374050, vol = 0.6 },
	stingRise = { asset = "CineRiser", vol = 0.4, maxLen = 3, fade = 0.5 },

	creak = { id = 9125883658, vol = 0.32, speed = 1.3, maxLen = 0.42, fade = 0.12 },
	snapBack = { asset = "TrainThud", vol = 0.5, speed = 1.35 },
	stomp = { id = 9125965076, vol = 0.5, speed = 0.9, maxLen = 0.5, fade = 0.15 },
	grind = { id = 9125883658, vol = 0.55, speed = 0.6, maxLen = 1.3, fade = 0.3 },
	rattle = { id = 9119747270, vol = 0.25, speed = 1.6, maxLen = 0.14, fade = 0.05, jitter = 0.2 },
	slip = { id = 9116909278, vol = 0.42, speed = 0.7, maxLen = 0.6, fade = 0.2 },
	spearHum = { id = 9114343925, vol = 0.3, speed = 0.55 },
	oddsLock = { asset = "CineTick", vol = 0.75, speed = 0.8 },
	oddsLockHit = { id = 9116277954, vol = 0.32 },

	heart = { id = 9043365727, vol = 0.8, start = 0.94, maxLen = 0.55, fade = 0.08 },
	heartSub = { id = 9119882039, vol = 0.4, speed = 0.62 },
	heartFinal = { id = 9113041746, vol = 0.85, speed = 0.55 },
	drone = { id = 9114343925, vol = 0.3, speed = 0.45 },
	eyes = { id = 9119388020, vol = 0.6, speed = 0.55, maxLen = 0.6, fade = 0.2 },
	drag = { id = 9126232116, vol = 0.32, maxLen = 0.7, fade = 0.2 },

	voidScore = { id = 1843519638, vol = 0.55 },
	voidHum = { id = 9114343925, vol = 0.26, speed = 0.32 },
	voidTouch = { id = 9116277954, vol = 0.14, speed = 0.4 },
	voidLock = { id = 9119388020, vol = 0.5, speed = 0.4, maxLen = 1.4, fade = 0.5 },
	voidGlint = { id = 9116274992, vol = 0.14, speed = 0.45 },
	voidBuild = { id = 1837834257, vol = 0.42 },
	voidTone = { id = 1842481960, vol = 0.1, speed = 1.5 },
	voidSnap = { id = 9119388020, vol = 0.6, speed = 1.6, maxLen = 0.6, fade = 0.2 },
	voidBoom = { id = 9125484743, vol = 0.85 },
	voidBoom2 = { id = 9125402169, vol = 0.5, speed = 0.7 },
	voidRise = { id = 9114344093, vol = 0.32, speed = 0.5, maxLen = 3.6, fade = 0.9 },
	voidSwallow = { id = 9126232116, vol = 0.24, speed = 0.75, maxLen = 1, fade = 0.3 },
	voidReveal = { id = 9125484700, vol = 0.6 },

	voidResist = { id = 9114882891, vol = 0.5, speed = 0.6, maxLen = 1.3, fade = 0.4 },
	voidStrain = { id = 9116826695, vol = 0.42, speed = 0.55, maxLen = 1.8, fade = 0.5 },
	voidStutter = { id = 9116826695, vol = 0.16, speed = 0.75, maxLen = 0.13, fade = 0.04, jitter = 0.25 },
	voidVibe = { id = 9114207025, vol = 0.3, speed = 0.55 },
	voidTension = { id = 9125489341, vol = 0.28, speed = 0.6, maxLen = 2.4, fade = 0.6 },
	voidTether = { id = 9113541956, vol = 0.75, speed = 0.5 },
}

function CineSfx.new()
	local self = setmetatable({ live = {}, proto = {} }, CineSfx)

	local sounds = {}
	for _, v in pairs(CineSfx.Bank) do
		if v.id and not self.proto[v.id] then
			local sound = Instance.new("Sound")
			sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
			sound.SoundId = "rbxassetid://" .. tostring(v.id)
			sound.Volume = 0
			sound.Parent = SoundService
			self.proto[v.id] = sound
			table.insert(sounds, sound)
		end
	end
	if #sounds > 0 then
		task.spawn(function() pcall(function() ContentProvider:PreloadAsync(sounds) end) end)
	end
	return self
end

function CineSfx:Extend(items)
	self.extra = self.extra or {}
	local sounds = {}
	for k, item in pairs(items) do
		self.extra[k] = item
		if item.id and not self.proto[item.id] then
			local sound = Instance.new("Sound")
			sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
			sound.SoundId = "rbxassetid://" .. tostring(item.id)
			sound.Volume = 0
			sound.Parent = SoundService
			self.proto[item.id] = sound
			table.insert(sounds, sound)
		end
	end
	if #sounds > 0 then
		task.spawn(function() pcall(function() ContentProvider:PreloadAsync(sounds) end) end)
	end
end

CineSfx.LayersEnabled = true
function CineSfx:Play(key: string, options)
	local key2 = self.remap and self.remap[key] or key
	local v = self.extra and self.extra[key2] or CineSfx.Bank[key2]
	if not v or self.dead then return nil end
	options = options or {}
	local sound
	if v.asset and Sounds then
		local sound2 = Sounds:FindFirstChild(v.asset)
		if sound2 and sound2:IsA("Sound") then sound = sound2:Clone() end
	end
	if not sound and v.id then
		local instance = self.proto[v.id]
		sound = if instance then instance:Clone() else Instance.new("Sound")
		sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
		sound.SoundId = "rbxassetid://" .. tostring(v.id)
	end
	if not sound then return nil end
	local hatchCineSfx = sound
	hatchCineSfx.Name = "HatchCineSfx"
	hatchCineSfx.Looped = options.loop == true
	hatchCineSfx.Volume = options.vol or v.vol or 0.5
	local jitter = v.jitter or 0
	hatchCineSfx.PlaybackSpeed = (options.speed or v.speed or 1) * (1 + (math.random() - 0.5) * jitter)
	local start = options.start or v.start
	if start then hatchCineSfx.TimePosition = start end
	hatchCineSfx.Parent = SoundService
	hatchCineSfx:Play()
	table.insert(self.live, hatchCineSfx)

	if v.layers and not options.noLayers and CineSfx.LayersEnabled ~= false then
		for _, layer in ipairs(v.layers) do
			task.delay(layer.delay or 0, function()
				if not self.dead then
					pcall(function()
						self:Play(layer.key, { vol = layer.vol, speed = layer.speed, noLayers = true })
					end)
				end
			end)
		end
	end
	local maxLen = options.maxLen or v.maxLen
	if maxLen then
		task.delay(maxLen, function()
			if hatchCineSfx.Parent then
				local fade = v.fade or 0.3
				TweenService:Create(hatchCineSfx, TweenInfo.new(fade), { Volume = 0 }):Play()
				task.delay(fade + 0.05, function() hatchCineSfx:Destroy() end)
			end
		end)
	end
	if not options.loop then
		hatchCineSfx.Ended:Connect(function()
			task.defer(function()
				if hatchCineSfx.Parent then hatchCineSfx:Destroy() end
			end)
		end)
		task.delay(12, function()
			if hatchCineSfx.Parent then hatchCineSfx:Destroy() end
		end)
	end
	return hatchCineSfx
end

function CineSfx:Ramp(instance, volume: number, duration: number)
	if instance and instance.Parent then
		TweenService:Create(instance, TweenInfo.new(duration), { Volume = volume }):Play()
	end
end
function CineSfx:Fade(instance, duration: number)
	if not instance or not instance.Parent then return end
	TweenService:Create(instance, TweenInfo.new(duration), { Volume = 0 }):Play()
	task.delay(duration + 0.05, function()
		if instance.Parent then instance:Destroy() end
	end)
end

function CineSfx:StopAll(duration: number?)
	for _, instance in ipairs(self.live) do
		if instance.Parent then
			if duration and duration > 0 then
				TweenService:Create(instance, TweenInfo.new(duration), { Volume = 0 }):Play()
				task.delay(duration + 0.05, function() instance:Destroy() end)
			else
				instance:Destroy()
			end
		end
	end
	self.live = {}
end

function CineSfx:Destroy()
	self:StopAll(0.25)
	self.dead = true
	for _, instance in pairs(self.proto) do
		instance:Destroy()
	end
	self.proto = {}
end

return CineSfx