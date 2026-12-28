return function(state, state2, p, _)
	local parent = script.Parent
	local success, result = pcall(function()
		return require(parent.Parent:WaitForChild("TrainAudio"))
	end)
	local success2, result2 = pcall(function()
		return require(parent.Parent:WaitForChild("CineAudio"))
	end)
	state2.fuseHit, state2.fuseFinal, state2.blackout, state2.key = 116865504789259, 134938452795826, 94159799639750, 9116156872
	p.blackout = { v = 0.95, s = 0.9, eq = { 0, -1, -8 } }
	local dict = {
		Volcano = "hitFire",
		Wasteland = "hitFire",
		Frostpeak = "hitIce",
		Umbral = "hitIce",
		ShatteredReality = "hitIce",
	}
	local list = { 1, 1.122, 1.26 }
	local function hold(p)
		if success2 and not p.hold then p.hold = result2.MusicHold(0.5) end
	end

	function state:charge()
		if success2 then pcall(result2.DuckMusic, 0.45, 0.6) end
		self:play("flip", 0.4, 0.85)
		self.ch = self:play("charge", 0.32, 0.9)
	end
	function state:diceBounce(p)
		self:play("lock", if p.k == 1 then 0.3 elseif p.k == 2 then 0.2 else 0.12, 0.62 + 0.05 * p.i + 0.06 * p.k)
	end
	function state:luckFlow()
		self:play("flow", 0.5, 1.25)
	end
	function state:luckIn()
		self:play("luckFinal", 0.4, 1.3)
	end
	function state:aftershock(p)
		self:play("stomp", if p.big then 0.62 else 0.42, 0.7)
	end
	function state:comboWind()
		self:hush0(0.12)
		self:play("timeSlow", 0.4, 1.25)
		self.ch = self:play("charge", 0.5, 1.7)
	end
	function state:diceLock(p)
		self:play("lock", 0.85, list[p.i])
		self:play("luckTick", 0.7, list[p.i])
	end
	function state:diceFuse()
		self:play("merge", 0.95)
		self:play("luckFinal", 0.5, 1.12)
	end
	function state:diceIn()
		self:play("catch", 0.4, 1.25)
	end
	function state:ascend()
		self:play("launch", 0.9, 0.82)
		self:play("stomp", 0.8, 0.9)
		self:play("gate", 0.45, 1.1)
		self:play("wind", 0.35, 0.8, { cut = 1.5 })
	end
	function state:thunder(value: number?)
		self:play("hitLight", 0.7, 0.9 + 0.12 * (value or 1))
		self:play("strike", 0.45, 0.75)
	end
	function state:ascendTop()
		self:play("luckFinal", 0.55, 1.2)
	end
	function state:calm()
		self:play("timeSlow", 0.3, 0.9)
	end
	local hush = state.hush
	state.hush0 = hush
	function state.hush(p, value)
		hush(p, if type(value) == "number" then value else 0.2)
	end
	function state:liftoff(p)
		self:play("stomp", 1, 0.9)
		self:play("wind", 0.32, 0.85, { cut = 1.2 })
		if p.perfect then self:play("gate", 0.4, 1.1) end
	end
	function state:fold()
		self:hush0(0.12)
		self.ch = self:play("charge", 0.75, 1.7)
	end
	function state:skyOpen()
		self:hole(1, true)
	end
	function state:laneGo()
		self:play("dive", 0.75, 0.95)
	end
	function state:cross(data)
		if data.quick then
			self:play("luckTick", 0.55, 0.94 + 0.055 * data.k)
			self:play("flip", 0.22, 1.3)
			return
		end
		self:play(dict[data.world.id or ""] or "hitLight", 0.7 + 0.08 * data.k)
		self:play("luckTick", 0.75, list[math.min(3, data.k)])
	end
	function state:stretch()
		self:hush0(0.12)
		self:play("timeSlow", 0.7)
	end
	function state:tear()
		self:play("riftOpen", 0.7, 1.1)
	end
	function state:stab()
		self:play("strike", 0.75, 1.12)
		self:play("stomp", 0.5, 1.15)
	end

	function state:sightDim()
		self:hush0(0.25)
		if success2 then pcall(result2.DuckMusic, 0.08, 0.2) end
	end
	function state:sight(p)
		hold(self)
		local tier = self.show:tierOf(self.show.scope.eggs[p.i])
		if tier == "Cosmic" then
			self:play("blackout", 0.75, 1, { cut = 1.1 })
			self:hole(1, true)
			self:play("gate", 0.6, 0.8)
		elseif tier == "Divine" then
			self:play("reveal", 1)
			self:play("hitLight", 0.9, 0.9)
			self:play("luckFinal", 0.7, 1.05)
		elseif tier == "Secret" then
			self:play("hitIce", 0.95, 0.9)
			self:play("riftOpen", 0.55, 0.8)
			self:play("timeSlow", 0.55)
		else
			self:play("strike", 0.8, 0.8)
			self:play("gate", 0.75, 0.9)
			self:play("emerge", 0.75, 0.95)
		end
	end
	function state:sightEnd()
		self:off("hole", 0.25)
		self:play("flip", 0.35, 1.1)
	end
	function state:heartbeat()
		local heart = require(parent:WaitForChild("CineSfx")).Bank.heart or {}
		self:play("heart", 1, 1, { at = heart.start, cut = heart.maxLen or 0.55 })
	end
	function state:fuseHit(p)
		if p.last then
			self:play("fuseFinal", 0.95)
		else
			self:play("fuseHit", 0.62 + 0.05 * p.n, 0.94 + 0.055 * p.n)
		end
	end

	function state:rushGo()
		self:play("dive", 0.6, 1.35)
		self:play("stomp", 0.4, 1.3)
	end
	function state:comboDash(p)
		if success then pcall(result.Dash, nil, p.i, p.n) end
	end
	function state:comboHit(data)
		local ratio = data.i / data.n
		if success then pcall(result.Hit, data.class, nil, { k = 1, accent = data.final }) end
		self:play(
			"strike",
			if data.final then 0.85 else 0.24 + 0.2 * ratio,
			if data.final then 0.9 else 1.15 + 0.2 * ratio
		)
		self:play("esCrack", if data.final then 0.85 else 0.3 + 0.35 * ratio, 1 + 0.12 * ratio)
		if data.final then
			self:play("esImpact", 0.7)
			self:play("stomp", 0.6, 0.95)
		end
	end
	function state:past()
		self:play("flip", 0.45, 0.9)
		self:play("stomp", 0.32, 1.35)
	end

	function state:call()
		self:play("riftOpen", 0.7, 0.75)
		self.ch = self:play("charge", 0.6, 0.8)
		self:play("gate", 0.5, 0.75)
	end
	function state:fall()
		self:fade(self.ch, 0.1)
		self:play("dive", 1, 0.75)
	end

	local phase = state.phase
	function state:phase(p)
		phase(self, p)
		self.clk = (self.clk or 0) + 1
		if p.name ~= "aim" then return end
		local clk, show = self.clk, self.show
		if os.clock() - (self.slowAt or 0) > 1.3 then self:play("timeSlow", 0.95) end
		task.spawn(function()
			local window = tonumber(show.ctx.data.Window) or 4.2
			local count, duration = 0, 0.25
			while not self.dead and self.clk == clk do
				local elapsed = show.scope and show.scope.elapsed or 0
				if elapsed >= duration then
					local progress = math.clamp(elapsed / window, 0, 1)
					duration = elapsed + (progress > 0.75 and 0.38 or 0.72)
					count += 1
					if count % 2 == 0 then
						self:play("tock", progress * 0.05 + 0.95)
					else
						self:play("tick", progress * 0.1 + 0.8)
					end
				end
				task.wait()
			end
		end)
	end

	function state:clockStops()
		for _, v in ipairs({ { 0, "tick", 0.95, 0.86 }, { 0.36, "tock", 0.9, 0.74 }, { 0.92, "tick", 0.75, 0.6 } }) do
			task.delay(v[1], function()
				if not self.dead then self:play(v[2], v[3], v[4]) end
			end)
		end
	end
	local impact = state.impact
	function state:impact(p)
		if p and p.giant then
			self:play("strike", 1, 0.66)
			self:play("esImpact", 0.9, 0.85)
			self:play("gate", 0.85, 0.72)
			self:play("stomp", 1, 0.62)
			self:play("hitLight", 0.9, 0.8)
			return
		end
		impact(self, p)
	end

	function state.riteStart(p)
		hold(p)
	end
	function state:riteStop(p)
		self.quiet = true
		self:hush0(if p and p.soft then 0.5 else 0.06)
		if not p or not p.soft then
			self:play("timeSlow", 0.75, 0.9)
			self:clockStops()
		end
	end
	function state:riteHush(p)
		self:hush0(if p and p.soft then 0.6 else 0.1)
	end
	function state:riteHit(p)
		self:off("grind", 0.05)
		self:fade(self.ch, 0.05)
		if p.n == 1 then
			self:play("stomp", 1, 0.82)
			self:play("esImpact", 0.8)
			self:play("esCrack", 0.7)
			return
		end
		self:play("strike", 1, 0.62)
		self:play("stomp", 1, 0.6)
		self:play("gate", 1, 0.7)
		self:play("esImpact", 1, 0.8)
		self:play("hitFire", 0.8, 0.8)
	end
	function state:fracture(p)
		self:play("hitIce", 0.42 + 0.07 * p.i, 1.18 - 0.05 * p.i)
		self:play("esCrack", 0.4, 1.2)
	end
	function state:shatter()
		self:hush0(0.04)
		self:play("hitIce", 1, 0.8)
		self:play("hitIce2", 0.8, 0.95)
		self:play("strike", 0.9, 0.7)
	end
	function state:ascendEgg()
		self:play("reveal", 0.9, 0.85)
		self:play("hitLight2", 0.7, 0.8)
		self:bed("divine", "slowBed", 0.35, 1.2)
	end
	function state:divineLight()
		self:play("luckFinal", 0.8, 0.95)
		self:play("reveal", 0.8, 1.1)
		self:off("divine", 0.4)
	end
	function state:flicker(p)
		self:play("esShake", 0.35, 1.3 - 0.1 * p.i, { cut = 0.12 })
	end
	function state:blackout()
		self:hush0(0.02)
		self:play("blackout", 1)
	end
	function state:key(_)
		self:play("key", 1.1, 0.9 + 0.22 * math.random())
	end
	function state:holeOpens()
		self.quiet = false
		self:hole(1.1, true)
		self.ch = self:play("charge", 0.7, 0.62)
	end
	function state:collapse()
		self:hush0(0.16)
		self:play("snapBack", 0.8, 0.8)
	end
	function state:nothing()
		self:hush0(0.03)
	end

	state2.roar = 511715134
	function state:storyGather()
		self.quiet = false
		self.ch = self:play("charge", 0.62, 0.82)
		self:play("gate", 0.35, 1.2)
	end
	function state.storyEyes(object, _)
		state.heartbeat(object)
	end
	function state:storyOut(props)
		self.quiet = false
		self:play("emerge", 1)
		self:play("stomp", 1, 0.62)
		self:play("strike", 0.9, 0.7)
		if props.cosmic then
			self:play("gate", 0.8, 0.65)
		else
			self:play("hitFire", 0.7, 0.85)
		end
		if props.dragon and self.show.reveal and not self.show.reveal.cr.started then
			self:play("roar", 0.8, 0.95)
		end
	end
	function state:storyBarrier()
		self:play("hitLight", 0.85, 1.12)
		self:play("hitIce", 0.45, 1.35)
		self:bed("grind", "slowBed", 0.4, 1.7)
		self.ch = self:play("charge", 0.6, 1.1)
	end
	function state:storyRise()
		self:off("divine", 0.4)
		self:play("gate", 0.6, 0.9)
		self:play("dive", 0.75, 0.78)
	end
	function state:storyFly()
		self.quiet = false
		self:play("reveal", 0.8, 1)
		self:play("launch", 0.8, 0.8)
		self:bed("fly", "wind", 0.55, 1.15)
	end
	function state:storyRoar(props)
		self:play("luckFinal", 0.7, 0.95)
		if props.dragon then
			self:play("roar", 0.85, 0.95)
		else
			self:play("emerge2", 0.8, 1)
		end
	end
	function state:storyLand()
		self:off("fly", 0.15)
		self:play("stomp", 1, 0.6)
		self:play("gate", 1, 0.7)
		self:play("strike", 0.8, 0.65)
		self:play("emerge", 0.8, 0.95)
	end
	function state:storyEye()
		self:play("emerge2", 0.9, 0.7)
		self:play("gate", 0.5, 0.6)
	end
	function state:storyBirth()
		self:play("reveal", 0.55, 0.66)
		self:hole(0.8, true)
	end
	function state:storyStars()
		self:play("luckFinal", 0.6, 0.78)
		self:play("hitLight2", 0.7, 0.7)
	end
end