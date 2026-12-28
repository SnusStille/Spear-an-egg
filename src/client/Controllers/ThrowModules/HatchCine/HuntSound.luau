local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local parent = script.Parent
local Bank = require(parent:WaitForChild("CineSfx")).Bank
local success, result = pcall(function() return require(parent.Parent:WaitForChild("CineAudio")) end)
local id = {
	charge = 112961732182437,
	luckTick = 88873340460998,
	lock = 136707101561762,
	merge = 81775217428917,
	luckFinal = 87937274025746,
	flow = 114297527176496,
	stomp = 91572742039628,
	launch = 116874005643857,
	flip = 126138448021169,
	riftOpen = 72008579835829,
	dive = 121183212569503,
	wind = 100121769111081,
	warp = 85522554101774,
	gate = 125441732868720,
	riftExit = 115081315207029,
	timeSlow = 111753318931281,
	slowBed = 105565245779791,
	tick = 95222688839716,
	tock = 103673184484770,
	targetLock = 133616824999323,
	snapBack = 126365422933353,
	strike = 132630941842281,
	reveal = 119999421070119,
	rarity = 107760748133042,
	count = 76801422846403,
	catch = 107857759561590,
}

local v = {
	holeOpen = 82315370645408,
	holeBed = 138322868283686,
	holeBed2 = 129941290773373,
	hitFire = 89000569726478,
	hitIce = 91793277953896,
	hitIce2 = 138673993699897,
	hitLight = 125953691461668,
	hitLight2 = 78570319759572,
	eggBurst = 72775668814034,
	emerge = 101341842330477,
	emerge2 = 126361133071948,
	wordSlam = 109229180104714,
	wordSlam2 = 127701091290880,
	wordSlamBig = 137433951386671,
	wordSlamBig2 = 101736574433863,
	wordSlamBig3 = 90400623930641,
}

local dict = {
	holeOpen = { v = 1.7, s = 1.16, eq = { -5, 10, 8 }, dr = 0.6 },
	holeBed = { v = 1, eq = { -2, 10, 4 }, dr = 0.22 }, holeBed2 = { v = 1.1, eq = { -2, 10, 4 }, dr = 0.22 },
	hitFire = { v = 1.15, eq = { 0, 7, 7 } },
	hitIce = { v = 1.2, eq = { 0, 3, 2 } }, hitIce2 = { v = 1.4, eq = { 0, 3, 2 } },
	hitLight = { v = 1.65, eq = { 1, 7, 0 } }, hitLight2 = { v = 1, eq = { 0, 5, 0 } },
	eggBurst = { v = 1.8, eq = { 0, 4, 2 }, wet = true },
	emerge = { v = 2.1, s = 1.12, eq = { -3, 10, 8 }, dr = 0.5 },
	emerge2 = { v = 1.8, s = 1.16, eq = { -3, 10, 8 }, dr = 0.5 },
	wordSlam = { v = 1.35, eq = { 0, 10, 5 }, dr = 0.28 }, wordSlam2 = { v = 0.95, eq = { 0, 7, 4 }, dr = 0.12 },
	wordSlamBig = { v = 2, eq = { 0, 8, 3 }, dr = 0.12 }, wordSlamBig2 = { v = 1.45, eq = { 0, 6, 3 } },
	wordSlamBig3 = { v = 1.15, eq = { 0, 10, 6 }, dr = 0.22 },
}
for k, v2 in pairs(v) do
	if v2 > 0 then id[k] = v2 end
end
local huntSound3 = parent:FindFirstChild("HuntSound3")
for k, key in pairs({
	esImpact = "esImpact",
	esFree = "esFree",
	esCrack = "esCrack",
	esShake = "esShake",
	esHatch = "esHatch",
	heart = "heart",
}) do
	local entry = Bank[key]
	if entry and entry.id then id[k] = entry.id end
end
local lead = {
	catch = 0.02,
	dive = 0.16,
	esCrack = 0.1,
	esFree = 0.02,
	esHatch = 0.04,
	esShake = 0.04,
	flip = 0.04,
	lock = 0.06,
	merge = 0.28,
	rarity = 0.02,
	reveal = 0.02,
	riftExit = 0.05,
	hitFire = 0.3,
	hitIce = 0.05,
	hitIce2 = 0.05,
	hitLight = 0.13,
	hitLight2 = 0.12,
	eggBurst = 0.18,
	emerge = 0.1,
	emerge2 = 0.22,
	wordSlam = 0.11,
	wordSlam2 = 0.02,
	wordSlamBig = 0.14,
	wordSlamBig2 = 0.04,
	wordSlamBig3 = 0.04,
	riftOpen = 0.18,
	snapBack = 0.45,
	strike = 0.04,
	targetLock = 0.02,
	timeSlow = 0.08,
	warp = 1,
}

local dict2 = {}
local HuntSound = {}
HuntSound.__index = HuntSound
HuntSound.ID = id
HuntSound.LEAD = lead
if huntSound3 then
	id.fuseHit, id.fuseFinal, id.blackout, id.key = 116865504789259, 134938452795826, 94159799639750, 9116156872
end

local huntMix
local function bus()
	if huntMix and huntMix.Parent then return huntMix end
	local sfx = SoundService:FindFirstChild("SFX") or SoundService
	huntMix = sfx:FindFirstChild("HuntMix")
	if not huntMix then
		local huntMix2 = Instance.new("SoundGroup")
		huntMix2.Name, huntMix2.Volume = "HuntMix", 0.68
		local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
		equalizerSoundEffect.LowGain = -4.5
		equalizerSoundEffect.MidGain = 1.5
		equalizerSoundEffect.HighGain = 0.5
		equalizerSoundEffect.Priority = 2
		equalizerSoundEffect.Parent = huntMix2
		local compressorSoundEffect = Instance.new("CompressorSoundEffect")
		compressorSoundEffect.Threshold = -10
		compressorSoundEffect.Ratio = 3
		compressorSoundEffect.Attack = 0.002
		compressorSoundEffect.Release = 0.1
		compressorSoundEffect.GainMakeup = 2.5
		compressorSoundEffect.Priority = 1
		compressorSoundEffect.Parent = huntMix2
		huntMix2.Parent = sfx
		huntMix = huntMix2
	end
	return huntMix
end

local set = {
	barrier = true,
	divineRise = true,
	divineLand = true,
	cosmicEye = true,
	collapse2 = true,
	cosmicBirth = true,
	choirDivine = true,
	flyLoop = true,
	dvGather = true,
	dvHymn = true,
}
local function setOf(text: string)
	if text:sub(1, 8) == "choirBed" then return text:match("^choirBed(%a+)") end
	if set[text] then return "Great" end
	if text:sub(1, 3) == "sky" then return "Sky" end
	if text:sub(1, 9) == "smokeRise" then return "Story" end
	return nil
end
local soundsByChildName
local function ensure(key: string, sound)
	if sound.SoundId == "" then sound.SoundId = "rbxassetid://" .. id[key] end
	return sound
end
local function templates()
	if soundsByChildName then return soundsByChildName end
	soundsByChildName = {}
	local huntSFX = SoundService:FindFirstChild("HuntSFX") or Instance.new("Folder")
	huntSFX.Name = "HuntSFX"
	huntSFX.Parent = SoundService
	local sounds = {}
	for childName, v in pairs(id) do
		local sound = huntSFX:FindFirstChild(childName) or Instance.new("Sound")
		sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
		local flag = setOf(childName) ~= nil
		local soundId = flag and "" or "rbxassetid://" .. v
		sound.Name = childName
		sound.SoundId = soundId
		sound.Volume = 0
		local entry = dict[childName]
		if entry and not sound:FindFirstChildWhichIsA("SoundEffect") then
			if entry.dr then
				local distortionSoundEffect = Instance.new("DistortionSoundEffect")
				distortionSoundEffect.Level = entry.dr
				distortionSoundEffect.Priority = 3
				distortionSoundEffect.Parent = sound
			end
			if entry.eq then
				local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
				local lowGain = entry.eq[1]
				local midGain = entry.eq[2]
				local highGain = entry.eq[3]
				equalizerSoundEffect.LowGain = lowGain
				equalizerSoundEffect.MidGain = midGain
				equalizerSoundEffect.HighGain = highGain
				equalizerSoundEffect.Priority = 2
				equalizerSoundEffect.Parent = sound
			end
			if entry.wet then
				local reverbSoundEffect = Instance.new("ReverbSoundEffect")
				reverbSoundEffect.DecayTime = 2.8
				reverbSoundEffect.Density = 1
				reverbSoundEffect.Diffusion = 1
				reverbSoundEffect.WetLevel = -8
				reverbSoundEffect.DryLevel = 0
				reverbSoundEffect.Priority = 1
				reverbSoundEffect.Parent = sound
			end
		end
		if dict2[childName] then
			sound.PlaybackRegionsEnabled = true
			sound.PlaybackRegion = NumberRange.new(dict2[childName][1], dict2[childName][2])
		end
		sound.Parent = huntSFX
		soundsByChildName[childName] = sound
		if not flag then table.insert(sounds, sound) end
	end
	task.spawn(function() pcall(function() ContentProvider:PreloadAsync(sounds) end) end)
	return soundsByChildName
end
HuntSound.Preload = templates
local count = 0
function HuntSound.Want(kind: string, kind2: string?, p: string?)
	count += 1
	local dict = {
		[kind] = true, [p or kind] = true,
		Great = kind == "Divine" or kind == "Cosmic", Sky = kind2 == "Sky", Story = kind == "Secret"
			or kind == "Divine"
			or kind == "Cosmic",
	}
	local list = {}
	for k, sound in pairs(templates()) do
		local key = setOf(k)
		if key and dict[key] and sound.SoundId == "" then
			table.insert(list, ensure(k, sound))
		end
	end
	if #list > 0 then
		task.spawn(function() pcall(function() ContentProvider:PreloadAsync(list) end) end)
	end
end
function HuntSound.Rest()
	count += 1
	local thisCount = count
	task.delay(4, function()
		if count == thisCount then
			for k, sound in pairs(templates()) do
				if setOf(k) then sound.SoundId = "" end
			end
		end
	end)
end
task.spawn(function()
	local localPlayer = game:GetService("Players").LocalPlayer
	local throwZone

	while not (soundsByChildName or localPlayer and localPlayer:GetAttribute("ThrowMode") == "aiming") do
		if not throwZone or not throwZone.Parent then
			local map = workspace:FindFirstChild("Map")
			local field = map and map:FindFirstChild("Field")
			local throwLine = field and field:FindFirstChild("ThrowLine")
			throwZone = throwLine and throwLine:FindFirstChild("ThrowZone")
		end
		local humanoidRootPart = localPlayer
			and localPlayer.Character
			and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		if
			throwZone
			and humanoidRootPart
			and math.abs(humanoidRootPart.Position.Z - throwZone.Position.Z) < 45
			and math.abs(humanoidRootPart.Position.X - throwZone.Position.X) < throwZone.Size.X / 2 + 20
		then
			break
		end
		task.wait(0.4)
	end
	pcall(templates)
	pcall(function() require(parent:WaitForChild("HuntScore")).Load() end)
end)

function HuntSound.new(show)
	local self = setmetatable({ show = show, live = {}, beds = {} }, HuntSound)
	templates()
	return self
end

function HuntSound:play(key: string, p: number, value: number?, options)
	options = options or {}
	local sound = templates()[key]
	if not sound then return nil end
	if sound.SoundId == "" then
		ensure(key, sound)
	end

	local clone = sound:Clone()
	clone.Name = "Hunt_" .. key
	local entry = dict[key]
	local entry2 = dict2[key]
	clone.Volume, clone.PlaybackSpeed, clone.Looped = p * (entry and entry.v or 1) * (self.mix or 1), (value or 1) * (entry and entry.s or 1), options.loop == true
	clone.TimePosition = (if entry2 then entry2[1] else 0) + (lead[key] or 0) + (options.at or 0)
	clone.SoundGroup = bus()
	clone.Parent = SoundService
	clone:Play()
	self.live[clone] = true
	if options.cut then task.delay(options.cut, function() self:fade(clone, 0.12) end) end
	if not options.loop then
		task.delay(
			math.max(
				2.5,
				(if entry2 then entry2[2] - entry2[1] elseif sound.TimeLength > 0 then sound.TimeLength else 4)
					/ (value or 1)
					+ 0.4
			),
			function()
				self.live[clone] = nil
				if clone.Parent then clone:Destroy() end
			end
		)
	end
	return clone
end
function HuntSound:fade(instance, duration: number)
	if not instance or not instance.Parent then return end
	local volume = instance.Volume
	local startTime = os.clock()
	self.live[instance] = nil
	task.spawn(function()
		while instance.Parent and os.clock() - startTime < duration do
			instance.Volume = volume * (1 - (os.clock() - startTime) / duration)
			task.wait()
		end
		if instance.Parent then instance:Destroy() end
	end)
end
function HuntSound:bed(key: string, p: string, p2: number, value: number?)
	self:off(key, 0.1)
	self.beds[key] = self:play(p, p2, value, { loop = true })
end
function HuntSound:off(key: string, value: number?)
	if self.beds[key] then
		self:fade(self.beds[key], value or 0.25)
		self.beds[key] = nil
	end
end
function HuntSound:hush(duration: number)
	for k in pairs(table.clone(self.live)) do
		self:fade(k, duration)
	end
	table.clear(self.beds)
end

local dict3 = {
	Meadow = "thorn",
	Forest = "thorn",
	Jungle = "thorn",
	Desert = "bone",
	Savanna = "bone",
	Primeval = "bone",
	JadeRuins = "bone",
	Volcano = "fire",
	Wasteland = "fire",
	Lagoon = "spout",
	Abyss = "spout",
	Frostpeak = "ice",
	Umbral = "ice",
	ShatteredReality = "ice",
	Paradise = "light",
	Celestial = "light",
}

local list = { 1, 1.122, 1.26 }
local function has(key: string): boolean
	return id[key] ~= nil
end

local dict4 = {}
local function take(key: string)
	local texts = {}
	for _, v in ipairs({ "", "2", "3" }) do
		if id[key .. v] then table.insert(texts, key .. v) end
	end
	if #texts == 0 then return nil end
	local v = if key ~= "hitIce" then 1 else nil
	dict4[key] = (dict4[key] or 0) % #texts + 1
	return texts[if v then math.min(v, #texts) else dict4[key]]
end
HuntSound.Has = has

function HuntSound:hole(p: number, flag: boolean?, flag2: boolean?)
	if flag and has("holeOpen") then
		self:play("holeOpen", p)
		self:play("riftOpen", p * 0.55, 0.9)
	end

	local text = flag2 and has("holeBed2") and "holeBed2" or "holeBed"
	if has(text) and not self.beds.hole then
		self:bed("hole", text, p * 0.5)
	end
end

function HuntSound:draw()
	if success then pcall(result.DuckMusic, 0.45, 0.8) end
	self.ch = self:play("charge", 0.5)
end
function HuntSound:leap()
	self:play("stomp", 0.75, 1.05)
	self:play("launch", 0.7)
end
function HuntSound:apex()
	self:play("wind", 0.3, 0.9, { cut = 1.1 })
	self:hole(0.8, true)
end
function HuntSound:bow()
	self:fade(self.ch, 0.2)
	self.ch = self:play("charge", 0.6, 1.25)
end
function HuntSound:release()
	self:fade(self.ch, 0.05)
	self:play("strike", 0.55, 1.18)
	self:play("dive", 0.75, 1.08)
end
function HuntSound:launch()
	self:play("launch", 0.8, 1.1)
end

function HuntSound:world(world)
	self:off("hole", 0.15)
	self:play("warp", 0.42, 0.98 + 0.05 * world.k, { cut = 0.9 })
end
function HuntSound:grab()
	self:play("catch", 0.35, 1.2)
end
function HuntSound:whoosh1()
	self:play("flip", 0.5, 0.95)
end
function HuntSound:whoosh2()
	self:play("flip", 0.62, 1.08)
end
function HuntSound:smash(p)
	local k = p.k

	local kind = p.world and dict3[p.world.id or ""]
	local kind2 = kind == "fire" and "hitFire" or kind == "ice" and "hitIce" or "hitLight"
	if has(kind2) then
		self:play(if kind2 == "hitIce" then take("hitIce") else kind2, 0.92 + 0.05 * k)
		if kind2 == "hitLight" and has("hitLight2") then
			self:play("hitLight2", 0.6)
		end
		self:play("strike", 0.3 + 0.04 * k, 1.1 - 0.05 * k)
	else
		self:play("strike", 0.68 + 0.08 * k, 1.1 - 0.05 * k)
	end
	self:play("luckTick", 0.75, list[k])
	if k == 3 then self:play("stomp", 0.6, 1.1) end
end

function HuntSound:arrive()
	self:play("riftExit", 0.5)
	self:hole(0.6, true)
end
function HuntSound:catch()
	self:play("catch", 0.7)
	self:play("luckFinal", 0.75)
end
function HuntSound:slow()
	self.slowAt = os.clock()
	self:play("timeSlow", 0.95)
end
function HuntSound:phase(p)
	if success and not self.hold and (p.name == "aim" or p.name == "dive" or p.name == "burst") then
		self.hold = result.MusicHold(0.7)
	end
	if p.name == "aim" then
		self:off("hole", 0.4)
		self:bed("slow", "slowBed", 0.32)
		return
	end
	if p.name == "dive" or p.name == "burst" then self:off("slow", 0.2) end
end
function HuntSound:scope(kind: string, p)
	if kind == "lock" then
		self:play("tick", 0.4, 0.92 + 0.28 * (tonumber(p) or 0.5))
		return
	end
	if kind == "confirm" then self:play("targetLock", 0.7) end
end

function HuntSound:commit()
	self:play("snapBack", 0.5)
end
function HuntSound:diveGo()
	self:play("dive", 0.95)
end
function HuntSound:impact()
	self:play("strike", 1, 0.88)
	self:play("esImpact", 0.7)
end
function HuntSound:slam()
	self:play("stomp", 0.95, 0.82)
end
function HuntSound:rip()
	self:play("esFree", 0.5)
end
function HuntSound:land()
	self:play("stomp", 0.42, 1.3)
end
function HuntSound:twirl()
	self:play("flip", 0.4, 1.15)
end
function HuntSound:stomp(p)
	self:play("stomp", if p.n > 1 then 1 else 0.85, if p.n > 1 then 0.78 else 0.98)
	if p.n > 1 then self:play("strike", 0.6, 0.8) end
end

function HuntSound:crackStart(p)
	self:play("esCrack", 0.75)
	self:hole(0.5, false, true)
	local count = if p.more then 1 elseif p.last then 3 else 2
	for i = 1, count do
		task.delay(i * 0.62, function()
			if not self.dead and not self.quiet then
				self:play("esCrack", i * 0.08 + 0.7, i * 0.07 + 1)
				self:play("esShake", i * 0.12 + 0.4, i * 0.08 + 0.95)
			end
		end)
	end
	if not p.more then self.ch = self:play("charge", 0.42, 0.85) end
end
function HuntSound:breath()
	self.quiet = true
	self:hush(0.09)
end
function HuntSound:refuse()
	self:hush(0.12)
	self:play("gate", 0.75, 0.85)
	local heart = Bank.heart or {}
	for i = 0, 1 do
		task.delay(i * 0.62, function()
			if not self.dead then
				self:play("heart", 0.9, 1, { at = heart.start, cut = heart.maxLen or 0.55 })
			end
		end)
	end
end
function HuntSound:burst(p)
	self.quiet = true
	self:hush(0.05)
	if has("eggBurst") then
		self:play("eggBurst", 1)
		self:play("esHatch", 0.4)
		self:play("reveal", 0.42)
	else
		self:play("esHatch", 0.95)
		self:play("reveal", 0.85)
	end
	if has("emerge") then
		HuntSound.breathTurn = not HuntSound.breathTurn
		local text = HuntSound.breathTurn and has("emerge2") and "emerge2" or "emerge"
		task.delay(if p.big then 0.5 else 0.3, function()
			if not self.dead then self:play(text, 0.9) end
		end)
	end
	if p.big then
		self:play("gate", 0.8)
		self:play("stomp", 0.8, 0.7)
	end
end

function HuntSound:word(p)
	local v
	if p.big and has("wordSlamBig") then
		v = take("wordSlamBig")
	elseif has("wordSlam") then
		v = take("wordSlam")
	end
	if v then
		self:play(v, 1)
		self:play("rarity", 0.38)
		return
	end
	self:play("rarity", if p.big then 1 else 0.75, if p.big then 0.94 else 1)
	self:play("stomp", if p.big then 0.8 else 0.45, if p.big then 0.85 else 1.1)
end
function HuntSound:fact(p)
	self:play("lock", 0.42, 0.95 + 0.09 * p.i)
end
function HuntSound:count(_)
	if not self.cnt then self.cnt = self:play("count", 0.5) end
end
function HuntSound:countDone()
	self:fade(self.cnt, 0.1)
	self:play("lock", 0.55, 1.2)
end
function HuntSound:creatureStep(p)
	local clamped = math.clamp((p.H - 6) / 18, 0, 1)
	self:play("stomp", clamped * 0.35 + 0.38, 1.12 - clamped * 0.3 + 0.05 * p.i)
end
if huntSound3 then require(huntSound3)(HuntSound, id, dict, lead) end
function HuntSound:skip()
	self:hush(0.1)
end
function HuntSound:destroy()
	self.dead = true
	self:hush(0.25)
	HuntSound.Rest()
	if success then
		if self.hold then
			pcall(result.MusicRelease, self.hold, 1.6)
			self.hold = nil
		else
			pcall(result.DuckMusic, 1, 1.2)
		end
	end
end
function HuntSound.Template(key: string)
	return templates()[key]
end
HuntSound.Bus = bus
local huntSound4 = parent:FindFirstChild("HuntSound4")
if huntSound4 then require(huntSound4)(HuntSound, id, dict, lead, dict2) end
require(parent:WaitForChild("HuntSky")).Sound(HuntSound, id, dict, lead, dict2)
require(parent:WaitForChild("HuntBlade")).Sound(HuntSound)
require(parent:WaitForChild("HuntScore")).Bind(HuntSound, if success then result else nil)
pcall(function() require(parent:WaitForChild("HuntFlight")).Sound(HuntSound) end)
return HuntSound