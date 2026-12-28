return function(state, dict, _, state2, dict2)
	local _parent = script.Parent
	local SoundService = game:GetService("SoundService")
	local dict3 = {
		HuntThrow = 108611771196011,
		HuntFight = 78865017271080,
		HuntRare = 133531095873392,
		HuntGreat = 121858585866597,
		HuntChoir = 130040579679191,
		HuntAuraLoop = 124901677929940,
		HuntFlyLoop = 110658584420780,
		HuntBom = 135345458420745,
		HuntBom4 = 103912794403228,
	}

	local state3 = {
		Rare = { 110314595077988, 109712388665572 }, Epic = { 83137603202425, 105620565598485 },
		Legendary = { 140644626990539 }, Mythic = { 74300049218480 },
		Secret = { 138648928424703, 107076947377469 }, Divine = { 134911714364455, 123941096778479 },
		Cosmic = { 78122870541802 },
	}
	state3.Common = state3.Rare
	local list = { "Common", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine", "Cosmic" }
	for k, list2 in pairs(state3) do
		for i, item in ipairs(list2) do
			dict["choirBed" .. k .. i] = item
		end
	end
	local v = {
		bomb1a = { "HuntBom4", 0.25, 0.8899 }, bomb1b = { "HuntBom4", 1.15, 1.8292 },
		bomb1c = { "HuntBom4", 2.05, 2.7391 }, bomb1d = { "HuntBom4", 3, 3.5939 },
		bomb2a = { "HuntBom4", 3.85, 4.8113 }, bomb2b = { "HuntBom4", 5.05, 6.0474 },
		bomb2c = { "HuntBom4", 6.3, 7.3334 }, bomb2d = { "HuntBom4", 7.6, 8.5516 },
		bomb3a = { "HuntBom4", 8.8, 10.1519 }, bomb3b = { "HuntBom4", 10.4, 11.749 },
		bomb3c = { "HuntBom4", 12, 13.4727 }, bomb3d = { "HuntBom4", 13.7, 15.0173 },
		bom1 = { "HuntBom", 0.25, 0.7244 }, bom2 = { "HuntBom", 1, 1.6318 }, bom3 = { "HuntBom", 1.9, 2.8631 },
		bom4 = { "HuntBom", 3.15, 4.3285 }, bom5 = { "HuntBom", 4.6, 5.925 }, stepIn = { "HuntThrow", 0.25, 0.68 },
		lineReady = { "HuntThrow", 0.95, 1.61 }, letGo = { "HuntThrow", 1.9, 2.64 },
		ascend = { "HuntThrow", 2.9, 5.05 }, diceToss = { "HuntThrow", 5.3, 5.93 },
		diceLand = { "HuntThrow", 6.2, 6.65 }, diceFuse2 = { "HuntThrow", 6.9, 7.7489 },
		luckFlow2 = { "HuntThrow", 8, 9.0272 }, vault = { "HuntThrow", 9.3, 9.78 },
		rethrow = { "HuntThrow", 10.05, 10.8139 }, catch2 = { "HuntThrow", 11.1, 11.8484 },
		foldSpace = { "HuntThrow", 12.1, 13.45 }, eclipse = { "HuntThrow", 13.7, 15.4606 },
		windUp = { "HuntFight", 0.25, 0.75 }, hitA1 = { "HuntFight", 1, 1.5 }, hitA2 = { "HuntFight", 1.75, 2.25 },
		hitA3 = { "HuntFight", 2.5, 3 }, finisher = { "HuntFight", 3.25, 4.3258 }, twin1 = { "HuntFight", 4.6, 5.2 },
		twin2 = { "HuntFight", 5.45, 6.05 }, twin3 = { "HuntFight", 6.3, 6.9 },
		slamHeavy = { "HuntFight", 7.15, 8.4955 }, stompEgg = { "HuntFight", 8.75, 10.2948 },
		giantBlade = { "HuntFight", 10.55, 12.19 }, step1 = { "HuntFight", 12.45, 12.9601 },
		step2 = { "HuntFight", 13.25, 13.6826 }, step3 = { "HuntFight", 13.95, 14.4017 },
		findMythic = { "HuntRare", 0.25, 1.8951 }, findSecret = { "HuntRare", 2.15, 4.1914 },
		findDivine = { "HuntRare", 4.45, 6.3851 }, findCosmic = { "HuntRare", 6.65, 8.75 },
		refuse2 = { "HuntRare", 9, 9.9397 }, smite = { "HuntRare", 10.2, 11.7339 },
		smokeBreath = { "HuntRare", 12, 13.2768 }, gone = { "HuntRare", 13.55, 14.0745 },
		behind = { "HuntRare", 14.35, 15.442 }, shatter2 = { "HuntRare", 15.7, 17.8012 },
		barrier = { "HuntGreat", 0.25, 1.83 }, divineRise = { "HuntGreat", 2.1, 3.2501 },
		divineLand = { "HuntGreat", 3.55, 4.3663 }, cosmicEye = { "HuntGreat", 4.65, 6.2255 },
		collapse2 = { "HuntGreat", 6.5, 8.951 }, cosmicBirth = { "HuntGreat", 9.25, 12.6407 },
		choirDivine = { "HuntGreat", 12.9, 16.548 }, lock1 = { "HuntChoir", 0.25, 1.0312 },
		lock2 = { "HuntChoir", 1.3, 2.2461 }, lock3 = { "HuntChoir", 2.5, 3.6177 },
		lock4 = { "HuntChoir", 3.9, 5.2846 }, lock5 = { "HuntChoir", 5.55, 7.22 },
		choirBoom = { "HuntChoir", 7.5, 9.7717 }, choir_a1 = { "HuntChoir", 10.05, 12.1577 },
		choir_a2 = { "HuntChoir", 12.45, 14.8317 }, choir_b1 = { "HuntChoir", 15.1, 17.089 },
		choir_b2 = { "HuntChoir", 17.35, 19.2039 }, choir_c1 = { "HuntChoir", 19.5, 21.5585 },
		choir_d1 = { "HuntChoir", 21.85, 24.0733 }, sweep = { "HuntChoir", 24.35, 25.4 },
		legendSting = { "HuntChoir", 25.65, 27.3062 }, newPop = { "HuntChoir", 27.6, 28.4 },
		titleOn = { "HuntChoir", 28.7, 29.75 }, titleStars = { "HuntChoir", 30.05, 30.75 },
		auraLoop = { "HuntAuraLoop", 0, 3.16 }, flyLoop = { "HuntFlyLoop", 0, 3.16 },
	}
	for k, v2 in pairs(v) do
		dict[k] = dict3[v2[1]]
		if not v2[1]:find("Loop") then dict2[k] = { v2[2], v2[3] } end
	end

	state2.luckTick, state2.lock = 0.012, 0.07
	local function rank(object)
		local success, result = pcall(object.show.tierOf, object.show)
		return success and ({
			Common = 1,
			Rare = 2,
			Epic = 3,
			Legendary = 4,
			Mythic = 5,
			Secret = 6,
			Divine = 7,
			Cosmic = 8,
		})[result] or 1
	end
	local function semi(x: number): number
		return 2 ^ (x / 12)
	end
	local dict4 = {}
	local function next3(key: string, value: number?)
		dict4[key] = (dict4[key] or 0) % (value or 3) + 1
		return key .. dict4[key]
	end
	local function after(object, duration: number, callback)
		task.delay(duration, function()
			if not object.dead then callback() end
		end)
	end

	local function over(key: string, p: number, callback)
		local callback2 = state[key]
		state[key] = function(p2, options)
			if callback2 and p > 0 then
				local mix = p2.mix
				p2.mix = (mix or 1) * p
				pcall(callback2, p2, options)
				p2.mix = mix
			end
			callback(p2, options or {})
		end
	end

	function state:oddsTick(data)
		local tk = self.tk
		if not tk then
			tk = { n = 0 }
			for i = 1, 8 do
				local huntOddsTick = state.Template("luckTick"):Clone()
				huntOddsTick.Name = "Hunt_oddsTick"
				huntOddsTick.SoundGroup = state.Bus()
				huntOddsTick.Parent = SoundService
				tk[i] = huntOddsTick
			end
			self.tk = tk
		end
		tk.n = tk.n % 8 + 1
		local entry = tk[tk.n]
		entry.Volume = data.v * (0.85 + 0.3 * math.random())
		entry.PlaybackSpeed = semi(
			math.min(data.base, 5) * 2 + -3 + 7 * data.u + (if data.crazy then math.random(-2, 2) else 0)
		)
		entry.TimePosition = state2.luckTick
		entry:Play()
	end

	local list2 = { -7, -4, -2, 0, 1, 3 }

	local list3 = { { 1, 0.74, 1.04 }, { 2, 0.72, 1.05 }, { 2, 0.88, 0.97 }, { 3, 0.86, 1.02 }, { 3, 1, 0.94 } }
	function state:oddsBom(key: number, value: number?, value2: number?)
		local bomBag = self.bomBag
		if not bomBag or #bomBag == 0 then
			bomBag = { "a", "b", "c", "d" }
			for i = 4, 2, -1 do
				local randomValue = math.random(1, i)
				bomBag[i], bomBag[randomValue] = bomBag[randomValue], bomBag[i]
			end
			if bomBag[4] == self.bomLast then bomBag[4], bomBag[1] = bomBag[1], bomBag[4] end
			self.bomBag = bomBag
		end
		local bomLast = table.remove(bomBag)
		self.bomLast = bomLast
		local item = list3[key]
		self:play("bomb" .. item[1] .. bomLast, item[2] * (value or 1), item[3] * (value2 or 1))
		if key >= 3 then self:play("bom" .. key, 0.34 * (value or 1), value2 or 1) end
	end
	function state:oddsLock(data)
		if data.ice then
			self:play("lock1", 0.62, semi(({ -7, -9, -4, -7, -11 })[data.k % 5 + 1]) * 0.75)
			return
		end
		if data.quiet then
			if os.clock() - (self.lockT or 0) < 0.26 then return end
			self.lockT = os.clock()
			self:oddsBom(1, 0.56, math.min(data.k, 6) * 0.025 + 1)
			self:play("lock" .. math.min(3, math.floor(data.k / 3) + 1), math.min(data.k, 5) * 0.03 + 0.36, semi(({
				-7, -4, -2, 0,
			})[math.min(4, data.k)]))
			return
		end
		local difference = data.n - data.i
		local item = if data.n == 1 then 0 else list2[math.max(1, #list2 - difference)]
		local clamped = math.clamp(math.round(1 + (data.size - 1) * (data.n == 1 and 1 or data.i / data.n)), 1, 5)
		self:play("lock" .. clamped, clamped * 0.05 + 0.72, semi(item))
		if clamped >= 3 then
			self:play("lock" .. clamped - 1, 0.36, semi(item - 12))
		end
		self:play("lock", 0.2 + 0.03 * data.i, semi(item))

		local clamped2 = math.min(5, math.ceil(data.rank * 0.75))
		local clamped3 = math.clamp(clamped2 - difference, 1, 5)
		self:oddsBom(clamped3)
	end
	local list4 = { "choir_a", "choir_b", "choir_c1", "choir_d1" }
	function state:oddsBoom(p)
		local rank2 = p.rank
		if rank2 <= 4 then
			local item = list4[rank2]
			self:play(if rank2 <= 2 then next3(item, 2) else item, 0.62 + 0.07 * rank2)
			self:play("luckFinal", 0.42 + 0.08 * rank2, 1.16 - 0.06 * rank2)
			self:play("lock", 0.45, 1.26)
			if rank2 >= 2 then self:play("stomp", 0.3 + 0.12 * rank2, 1.12 - 0.07 * rank2) end
			if rank2 >= 3 then self:play("strike", 0.24 + 0.08 * rank2, 0.95) end
			self:oddsBom(math.min(4, rank2 + 1), 0.9, 0.9)
		else
			if rank2 ~= 7 then
				self:play("choirBoom", 0.85, if rank2 == 6 then 0.8408964152537145 else 1)
			end
			self:play("luckFinal", 0.8, 0.94)
			self:play("stomp", 1, 0.8)
			self:play("strike", 0.6, 0.82)
			self:oddsBom(5, 1, 0.86)
		end
	end
	function state:oddsBoom2()
		self:play("fuseFinal", 0.75, 0.9)
		self:play("stomp", 1, 0.64)
		self:play("gate", 0.7, 0.72)
	end

	over("charge", 1, function(object) object:play("stepIn", 0.6) end)
	over("release", 0.75, function(object) object:play("letGo", 0.75) end)
	over("ascend", 0.8, function(object) object:play("ascend", 0.85) end)
	function state:fateWake()
		self:play("luckFlow2", 0.3, 0.7)
		self:play("ascend", 0.22, 1.3, { cut = 0.7 })
	end
	function state:diceCast(_)
		self:play("luckFlow2", 0.42, 0.95, { cut = 0.75 })
		self:play("flip", 0.2, 0.92)
	end
	function state:fateBend()
		self:play("snapBack", 0.5, 1.12)
		self:play("charge", 0.22, 1.5, { cut = 0.3 })
	end
	function state:fateBreak()
		self:play("flip", 0.34, 1.25)
		self:play("luckFlow2", 0.3, 1.5, { cut = 0.5 })
	end
	function state:diceOff(p)
		self:play("luckFlow2", 0.38, 0.95 + 0.13 * (p.i - 1), { cut = 0.7 })
		self:play("flip", 0.14, 0.95 + 0.12 * p.i)
	end
	over("diceLock", 0.9, function(object, p)
		object:play("lock1", 0.16, semi(({ -5, -1, 2 })[p.i]))
		if p.i == 3 and p.value >= 40 then object:oddsBom(if p.value >= 1000 then 3 else 2, 0.7) end
	end)

	function state:diceGive(p)
		self:play("luckFlow2", 0.26, 1.02 + 0.13 * p.i, { cut = 0.5 })
	end
	function state:dicePulse(p)
		self:play("lock", 0.42, 1.3 + 0.16 * p.i)
	end
	over("diceFuse", 0.75, function(object)
		object:play("diceFuse2", 0.75)
		object:play("lock3", 0.3, 1)
		object:play("strike", 0.3, 1.1)
	end)
	over("luckFlow", 0.55, function(object) object:play("luckFlow2", 0.7) end)
	over("diceIn", 1, function(object) object:play("luckFlow2", 0.4, 1.25, { cut = 0.6 }) end)
	over("fold", 0.75, function(object) object:play("foldSpace", 0.7) end)
	over("launch", 0.7, function(object, p)
		if p.air then object:play("rethrow", 0.85) end
	end)
	over("grab", 0.6, function(object) object:play("catch2", 0.6) end)
	over("catch", 0.85, function(object)
		if object.show.ctx.tier == 2 then object:play("catch2", 0.75) end
	end)

	over("sight", 0.6, function(object, p)
		local tier = object.show:tierOf(object.show.scope.eggs[p.i])
		object:play(
			tier == "Cosmic" and "findCosmic"
				or tier == "Divine" and "findDivine"
				or tier == "Secret" and "findSecret"
				or "findMythic",
			1
		)
	end)

	local phase = state.phase
	function state:phase(p)
		phase(self, p)
		local show = self.show
		if p.name == "aim" and show.eaura and next(show.eaura) then
			self:bed("aura", "auraLoop", 0.34)
		elseif p.name == "fuse" then
			if self.beds.aura and rank(self) < 4 then self:off("aura", 0.4) end
		elseif p.name == "burst" or p.name == "rite" then
			self:off("aura", 0.3)
		end
	end

	over("rushGo", 1, function(object) object:play("windUp", 0.7) end)
	over("comboWind", 0.9, function(object) object:play("windUp", 0.9, 0.86) end)
	over("comboHit", 0.62, function(object, data)
		local ratio = data.i / math.max(1, data.n)
		if data.final then
			object:play("finisher", 1)
		elseif data.class == "twin" or data.class == "twins" or data.class == "dual" then
			object:play(next3("twin"), 0.62 + 0.18 * ratio, 0.98 + 0.08 * ratio)
		else
			object:play(next3("hitA"), 0.62 + 0.2 * ratio, 0.96 + 0.1 * ratio)
		end
		if data.class == "heavy" then
			object:play("slamHeavy", if data.final then 0.9 else 0.7, 1.04)
			object:play("stomp", 0.5, 0.95)
		end
	end)
	over("rip", 0.7, function(object) object:play("vault", 0.8) end)
	over(
		"stomp",
		0.85,
		function(object, p)
			object:play("stompEgg", if p.n > 1 then 1 else 0.85, if p.n > 1 then 0.92 else 1.04)
		end
	)
	over("call", 0.7, function(object) object:play("eclipse", 0.95) end)
	over("impact", 0.75, function(object, p)
		if p.giant then object:play("giantBlade", 1) end
	end)

	over("riteHit", 0.72, function(object, p)
		local rank2 = rank(object)
		if p.n == 1 then
			object:play("refuse2", 0.95)
		elseif rank2 == 5 then
			object:play("smite", 1)
		else
			object:play("smite", 0.7, 1.1)
		end
	end)
	over("storyEyes", 0.8, function(object)
		if rank(object) == 5 then
			object:play("smokeBreath", 1)
			after(object, 0.95, function() object:play("smokeBreath", 0.7, 0.88) end)
		end
	end)
	local collapse = state.collapse
	function state:collapse(p)
		local rank2 = rank(self)
		if rank2 == 6 then
			self:hush0(0.16)
			self:play("snapBack", 0.4, 0.8)
			self:play("gone", 0.95, 1, { at = 0.11 })
			return
		end
		if rank2 == 8 then
			self:play("snapBack", 0.5, 0.8)
			return
		end
		collapse(self, p)
	end
	function state:storyBehind()
		self.quiet = false
		self:play("behind", 1)
	end
	over("shatter", 0.55, function(object) object:play("shatter2", 1) end)

	over("storyBarrier", 0.7, function(object) object:play("barrier", 0.95) end)
	over("divineLight", 0.5, function(object) object:play("choirDivine", 1) end)
	over("storyRise", 0.75, function(object) object:play("divineRise", 0.95) end)
	over("storyFly", 0.75, function(object) object:bed("fly2", "flyLoop", 0.6) end)
	over("storyLand", 0.75, function(object)
		object:off("fly2", 0.15)
		object:play("divineLand", 1)
	end)
	over("storyEye", 0.5, function(object) object:play("cosmicEye", 1) end)
	over("holeOpens", 1, function(object)
		after(object, 1.9, function() object:play("collapse2", 1) end)
	end)
	over("storyBirth", 0.6, function(object) object:play("cosmicBirth", 1) end)

	over("creatureStep", 1, function(object, p)
		if p.H > 9 then
			object:play(next3("step"), math.clamp((p.H - 9) / 16, 0, 1) * 0.45 + 0.4)
		end
	end)
	function state:sweep(p)
		self:play("sweep", if p and p.big then 0.8 else 0.6)
	end
	over("word", 0.85, function(object)
		if rank(object) == 4 then object:play("legendSting", 0.8) end
	end)
	over("fact", 1, function(object, p)
		if p.new then object:play("newPop", 0.7) end
	end)

	local list5 = { 0.46, 0.46, 0.48, 0.5, 0.52, 0.52, 0.55, 0.57 }
	local dict5 = {}

	local list6 = { { 0.8, 1, 0.5, 1.5, 0.25 }, { 1, 1.1, 0.9, 1.7, 0.35 }, { 0.62, 1.2, 0.5, 2.4, 0 } }
	function state:rarSing(duration: number, index: number)
		self.bedN = (self.bedN or 0) + 1
		local bedN = self.bedN
		after(self, duration, function()
			if self.bedN ~= bedN or self.singing or self.beds.rar then return end
			self.singing = true
			local item = list[index]
			dict5[item] = (dict5[item] or math.random(0, #state3[item] - 1)) % #state3[item] + 1
			self:bed("rar", "choirBed" .. item .. dict5[item], 0)
			local rar = self.beds.rar
			if not rar then return end
			local v = list5[index] * 0.8
			local function to(p: number, volume: number, duration: number): boolean
				local startTime = os.clock()
				while os.clock() - startTime < duration do
					if self.dead or self.beds.rar ~= rar or not rar.Parent then return false end
					local progress = (os.clock() - startTime) / duration
					rar.Volume = p + (volume - p) * progress * progress * (3 - 2 * progress)
					task.wait()
				end
				rar.Volume = volume
				return true
			end
			local v2 = v * 0.06
			local foundVolume = 0
			for i, item2 in ipairs(list6) do
				local volume = if i == #list6 then 0 else v2
				if
					not (
						to(foundVolume, v * item2[1], item2[2])
						and to(v * item2[1], v * item2[1], item2[3])
						and to(v * item2[1], volume, item2[4])
						and to(volume, volume, item2[5])
					)
				then
					return
				end
				foundVolume = volume
			end
			self:off("rar", 0.1)
			if not self.dead and self.musicBack then self:musicBack() end
		end)
	end
	function state:rarBed(duration: number, p: number)
		local hatch = self.show.hatch
		local index = table.find(list, hatch and hatch.Rarity or "") or rank(self)
		local item = list[index]
		local entry = state3[item]
		if not entry then return end
		if index <= 4 then return self:rarSing(duration, index) end
		if not dict5[item] then dict5[item] = math.random(0, #entry - 1) end
		local text
		self.bedN = (self.bedN or 0) + 1
		local bedN = self.bedN
		after(self, duration, function()
			if self.bedN ~= bedN or self.beds.rar then return end
			dict5[item] = dict5[item] % #entry + 1
			text = "choirBed" .. item .. dict5[item]
			self:bed("rar", text, 0)
			local rar = self.beds.rar
			local startTime = os.clock()
			if not rar then return end
			while rar.Parent and self.beds.rar == rar and not self.dead do
				local progress = math.min(1, (os.clock() - startTime) / p)
				rar.Volume = list5[index] * progress * progress * (3 - progress * 2)
				if progress >= 1 then
					break
				end
				task.wait()
			end
		end)
	end
	local oddsBoom = state.oddsBoom
	function state:oddsBoom(p)
		self.boomed = true
		oddsBoom(self, p)
		if self.inBurst then self:rarBed(1.1, 2) end
	end
	over("phase", 1, function(object, p)
		if p.name == "burst" then
			object.inBurst = true
			if object.boomed then object:rarBed(0.3, 2) end
		end
	end)
	local skip = state.skip
	function state:skip()
		skip(self)
		self:rarBed(0.5, 1.2)
	end
	local destroy = state.destroy
	function state:destroy()
		local rar = self.beds.rar
		if rar then
			self.beds.rar = nil
			self:fade(rar, 0.9)
		end
		if self.tk then
			for i = 1, 8 do
				self.tk[i]:Destroy()
			end

			self.tk = nil
		end
		destroy(self)
	end
end