local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local parent = script.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local EggMutationLooks = require(Shared:WaitForChild("EggMutationLooks"))
local HuntFate = require(parent:WaitForChild("HuntFate"))
local HuntCombo = require(parent:WaitForChild("HuntCombo"))
local HuntStory = require(parent:WaitForChild("HuntStory"))
local HuntSky = require(parent:WaitForChild("HuntSky"))
local HuntUI = require(parent:WaitForChild("HuntUI"))
local HuntOdds = require(parent:WaitForChild("HuntOdds"))

local dict = { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Mythic = 5, Secret = 6, Divine = 7, Cosmic = 8 }

local FxKit = require(Shared:WaitForChild("FxKit"))

local class = {}
class.__index = class
function class.new(p, color: Color3, h: number, p2: number, level: number)
	local self = setmetatable({ k = 1, p = 0, fade = 0, level = level, H = h }, class)
	local eggAura = FxKit.Host(p, CFrame.new(0, -500, 0), Vector3.new(p2 * 1.9, h * 0.86, p2 * 1.9))
	eggAura.Name = "EggAura"
	self.h = eggAura
	local v = level * 0.13 + 0.35
	local transparency = FxKit.seq(0, 1, 0.25, 1 - v * 0.3, 0.7, 1 - v * 0.3, 1, 1)
	local color2 = FxKit.Vivid(color, 0.8)
	local hue, saturation, value = color2:ToHSV()
	if saturation > 0.08 then color2 = Color3.fromHSV(hue, math.max(saturation, 0.72), value) end
	local particleEmitter = Instance.new("ParticleEmitter")
	local aurafl = FxKit.T.aurafl
	local grid4x4 = Enum.ParticleFlipbookLayout.Grid4x4
	local loop = Enum.ParticleFlipbookMode.Loop
	local numberRange = NumberRange.new(13, 15)
	particleEmitter.Texture = aurafl
	particleEmitter.FlipbookLayout = grid4x4
	particleEmitter.FlipbookMode = loop
	particleEmitter.FlipbookFramerate = numberRange
	particleEmitter.FlipbookStartRandom = true
	local numberRange2 = NumberRange.new(1.3, 1.5)
	local numberRange3 = NumberRange.new(0, 0)
	local rate = math.max(0.7, FxKit.Q()) * 2.6
	particleEmitter.Lifetime = numberRange2
	particleEmitter.Speed = numberRange3
	particleEmitter.Rate = rate
	particleEmitter.LockedToPart = true
	particleEmitter.ZOffset = -1.2
	local numberSequence = NumberSequence.new(h * 1.52)
	local colorSequence = ColorSequence.new(color2:Lerp(Color3.new(1, 1, 1), 0.12), color2)
	particleEmitter.Size = numberSequence
	particleEmitter.Color = colorSequence
	particleEmitter.Transparency = transparency
	particleEmitter.LightEmission, particleEmitter.LightInfluence, particleEmitter.Brightness, particleEmitter.Shape = 0.45, 0, 1.25, Enum.ParticleEmitterShape.Box
	local eggAuraCore = FxKit.Host(p, CFrame.new(0, -500, 0))
	eggAuraCore.Name = "EggAuraCore"
	particleEmitter.Parent = eggAuraCore
	self.core = eggAuraCore
	self.shell = particleEmitter
	self.e = { { particleEmitter, particleEmitter.Rate } }
	table.insert(self.e, {
		FxKit.Emit(eggAura, "mote", { c = color2, s = 0.8, shape = "Cylinder", sp = 1.2, spread = Vector2.new(12, 12) }),
		level * 4 + 4,
	})
	if level >= 3 then
		table.insert(self.e, {
			FxKit.Emit(eggAura, "glint", { c = color2, s = 0.6, shape = "Cylinder", surface = true }),
			level * 1.4,
		})
	end
	if level >= 4 then
		table.insert(self.e, {
			FxKit.Emit(eggAura, "fire", {
				c = color2,
				s = h * 0.1,
				shape = "Cylinder",
				surface = true,
				spread = Vector2.new(8, 8),
				sp = 0.7,
				set = { ZOffset = -0.8 },
			}),
			level * 5,
		})
	end
	local pointLight = Instance.new("PointLight")
	local range = math.clamp(h * 2.6, 10, 34)
	pointLight.Color = color2
	pointLight.Shadows = false
	pointLight.Range = range
	pointLight.Brightness = 0
	pointLight.Parent = eggAura
	self.l = pointLight
	for _, v2 in ipairs(self.e) do
		v2[1].Rate = 0
	end
	return self
end
function class:pulse(value: number?, flag: boolean?)
	self.p = math.max(self.p, value or 1)
	if not flag and self.h.Parent then
		FxKit.Shock(
			self.h.Parent,
			CFrame.new(self.h.Position, workspace.CurrentCamera.CFrame.Position) * CFrame.Angles(math.rad(90), 0, 0),
			{
				r0 = self.H * 0.5,
				r = self.H * (0.9 + 0.35 * (value or 1)),
				dur = 0.5,
				c = self.l.Color,
				a = 0.55,
				b = 2,
			}
		)
	end
end
function class:step(p: number, position: Vector3?, dt: number)
	self.fade += ((position and 1 or 0) * dt - self.fade) * (1 - math.exp(-p / 0.16))
	self.p *= math.exp(-p / 0.24)
	if position then
		self.h.CFrame = CFrame.new(position)
		self.core.CFrame = CFrame.new(position + Vector3.yAxis * self.H * 0.08)
	end
	local product = self.fade * (1 + 1.6 * self.p)
	for _, v in ipairs(self.e) do
		v[1].Rate = v[2] * product * (v[1] == self.shell and 1 or FxKit.Q())
	end
	self.l.Brightness = (0.3 + 0.22 * self.level) * product
end
function class:Destroy()
	self.h:Destroy()
	self.core:Destroy()
end

return function(state)
	local pick = state.pick
	local skip = state.Skip
	local step = state.Step
	local destroy = state.Destroy
	local on_phase = state.on_phase
	local on_world = state.on_world

	function state:tierOf(p)
		local hatch = if p then self.ctx.hatchOf(p.i) else self.hatch
		local success, result = pcall(function() return hatch.Tier or PetConfig.TierOf(hatch) end)
		return if success and type(result) == "string" then result else "Common"
	end
	function state:mutationColor()
		local hatch = self.hatch
		local visual = hatch and type(hatch.Mutation) == "table" and hatch.Mutation.Visual
		if not visual or visual == "Normal" then return nil end
		local mutationRamp = HuntUI.mutationRamp(visual)
		return if mutationRamp then mutationRamp[2] else EggMutationLooks.LabelColor(visual)
	end

	function state:dark(p: number, p2: number)
		if p2 <= 0 then
			self.dk = nil
			self.darkK = p
		else
			self.dk = { a = self.darkK or 1, b = p, t = 0, d = p2 }
		end
	end
	local softKs = { Rainbow = 0.57, Golden = 0.7, Chrome = 0.6 }
	function state:_dark(amount: number)
		local dk = self.dk
		if dk then
			dk.t += amount
			local clamped = math.min(1, dk.t / dk.d)
			self.darkK = dk.a + (dk.b - dk.a) * clamped * clamped * (3 - clamped * 2)
			if clamped >= 1 then self.dk = nil end
		end
		local darkK = self.darkK or 1

		local reveal = self.reveal
		if reveal and reveal.model and self.softK == nil then
			local visual = self.hatch and type(self.hatch.Mutation) == "table" and self.hatch.Mutation.Visual
			self.softK = softKs[visual] or 1
			self.soft = 1
		end
		if (self.softK or 1) < 1 then
			local v = reveal.t > reveal.hold or reveal.man and reveal.man.key > 0.05
			self.soft += ((if v then self.softK else 1) - self.soft) * (1 - math.exp(-amount / 0.25))
			darkK = math.min(darkK, self.soft)
		end
		if darkK >= 0.999 and not self.wasDark then return end
		local lit0 = self.lit0
		if not lit0 then return end
		if not self.amb0 then
			self.amb0 = {
				Lighting.Ambient,
				Lighting.OutdoorAmbient,
				Lighting.EnvironmentDiffuseScale,
				Lighting.EnvironmentSpecularScale,
			}
		end
		local amb0 = self.amb0
		local brightness = if self.reveal and self.reveal.t > self.reveal.hold then Lighting.Brightness else lit0[4]
		Lighting.Brightness = brightness * darkK
		Lighting.Ambient, Lighting.OutdoorAmbient = Color3.new():Lerp(amb0[1], darkK), Color3.new():Lerp(amb0[2], darkK)
		Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = amb0[3] * darkK, amb0[4] * darkK
		if darkK < 0.55 then
			Lighting.ClockTime = 0
			self.sunK = nil
		end
		self.wasDark = darkK < 0.999
		if not self.wasDark then
			Lighting.Brightness = brightness
			self.sunK = nil
		end
	end

	function state:rollOf()
		local ctx, data = self.ctx, self.ctx.data
		local maxValue = 1
		pcall(function()
			local RarityRatingConfig = require(ReplicatedStorage.Shared.RarityRatingConfig)
			local MutationConfig = require(ReplicatedStorage.Shared.MutationConfig)
			local rollLuck = math.max(1, data.RollLuck or 1)
			local tierChances = RarityRatingConfig.TierChances(data.ZoneId, rollLuck)
			local sizeChances = MutationConfig.SizeChances(rollLuck)
			local visualChances = MutationConfig.VisualChances(rollLuck)
			for i = 1, #data.Eggs do
				local hatch = ctx.hatchOf(i)
				if hatch then
					local v = dict[hatch.Tier or PetConfig.TierOf(hatch)] or 1
					local sum = 0
					for k, tierChance in pairs(tierChances) do
						if v <= (dict[k] or 1) then sum += tierChance end
					end
					local v2 = if sum > 0 and v > 1 then 1 / sum else 1
					local mutation = hatch.Mutation
					if type(mutation) == "table" then
						local sizeChance = mutation.Size and mutation.Size ~= "Normal" and sizeChances[mutation.Size]
						local visualChance = mutation.Visual
							and mutation.Visual ~= "Normal"
							and visualChances[mutation.Visual]
						if sizeChance and sizeChance > 0 then v2 /= sizeChance end
						if visualChance and visualChance > 0 then v2 /= visualChance end
					end
					if v2 == v2 and v2 < math.huge then maxValue = math.max(maxValue, v2) end
				end
			end
		end)
		return maxValue
	end
	function state:on_charge()
		local ctx = self.ctx
		local data = ctx.data
		if ctx.noDice then return end
		local worldLuck, luck = data.WorldLuck or 1, data.Luck or 1
		local playerLuck = data.PlayerLuck or (data.RollLuck or luck) / math.max(1e-9, luck)
		if data.Tutorial then
			self.dice = HuntFate.new(self, {
				{ "world", worldLuck, Color3.fromRGB(150, 92, 240):Lerp(ctx.dest.color, 0.12), "WORLD" },
				{ "distance", luck, Color3.fromRGB(64, 142, 255), "DISTANCE" },
				{ "you", playerLuck, Color3.fromRGB(72, 190, 84), "YOUR LUCK" },
			}, worldLuck * luck * playerLuck)
			return
		end
		local maxValue = self:rollOf()
		if maxValue < 1.05 and playerLuck >= 1.05 then
			self.dice = HuntFate.new(self, {
				{ "world", worldLuck, Color3.fromRGB(150, 92, 240):Lerp(ctx.dest.color, 0.12), "WORLD" },
				{ "distance", luck, Color3.fromRGB(64, 142, 255), "DISTANCE" },
				{ "you", playerLuck, Color3.fromRGB(72, 190, 84), "YOUR LUCK" },
			}, worldLuck * luck * playerLuck)
			return
		end
		self.dice = HuntFate.new(self, {
			{ "world", worldLuck, Color3.fromRGB(150, 92, 240):Lerp(ctx.dest.color, 0.12), "WORLD" },
			{ "distance", luck * playerLuck, Color3.fromRGB(64, 142, 255), "YOUR LUCK" },
			{ "you", maxValue, Color3.fromRGB(72, 190, 84), "LUCKY ROLL" },
		}, worldLuck * luck * playerLuck * maxValue)
	end

	function state:on_world(world)
		if not self.ctx.tier then return on_world(self, world) end
		if world.k == (if self.ctx.tier == 2 then 1 else 2) then
			task.delay(0.1, function()
				if not self.dead then self:prepareRow() end
			end)
		end
	end
	function state:on_laneGo()
		task.delay(0.12, function()
			if not self.dead then
				self:prepareRow()
				self.rowAlpha = 1
			end
		end)
	end

	function state:sightOf()
		if self.sightI == nil then
			if not self.scope then return nil end
			self.sightI = false
			local maxValue = 4
			for sightI, egg in ipairs(self.scope.eggs) do
				local v = dict[self:tierOf(egg)] or 1
				if v > maxValue then
					maxValue = v
					self.sightI = sightI
				end
			end
			local hero = self.scope.hero
			if self.sightI and hero and self.scope.eggs[hero] and not self.scope.eggs[self.scope.default].d.hunt then
				self.sightI = hero
			end
		end
		local sightI = self.sightI
		if not sightI then return nil end
		return sightI, self.scope:Center(sightI), self.scope.eggs[sightI].H
	end
	local HuntEncounterConfig = require(
		game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("HuntEncounterConfig")
	)

	local prepareRow = state.prepareRow
	function state:prepareRow()
		local hasScope = self.scope ~= nil
		prepareRow(self)
		if hasScope or not self.ctx.tier or not self.scope or self.ctx.bare then return end
		self.eaura = {}
		for i, egg in ipairs(self.scope.eggs) do
			local v = HuntEncounterConfig.AuraLevel[self:tierOf(egg)] or 0
			if v >= 2 then
				local success, result = pcall(class.new, self.ctx.folder, egg.color, egg.H, egg.R, v)
				if success then
					self.eaura[i] = result
					if egg.aura then
						pcall(egg.aura.Destroy, egg.aura)
						egg.aura = nil
					end
				else
					warn("[HuntShow3] aura:", result)
				end
			end
		end
	end
	function state:_auras(amount: number)
		local eaura = self.eaura
		if not eaura or not self.scope then return end
		local phase = self.tl.phase
		for picked, instance in pairs(eaura) do
			local egg = self.scope.eggs[picked]
			local v
			local alpha = math.min(1, self.scope.alpha or 0)
			if picked == self.picked and self.auraOff then
				v = nil
			elseif picked == self.picked then
				if self.E and not self.burstT then
					v = self.E:EggCF() * Vector3.new(0, egg.H * 0.48, 0)
				elseif not self.E and not self.burstT then
					v = self.scope:Center(picked)
				end

				alpha *= 1 + 0.6 * (phase ~= "aim" and phase ~= "fuse" and self.tl.crackU or 0)
				if self.sightK == nil and phase == "aim" then alpha *= 1.1 end
			elseif not egg.gone then
				v = self.scope:Center(picked)
				if egg.fade then alpha *= egg.fade end
				if phase == "aim" and self.scope.index ~= picked then alpha *= 0.75 end
			end
			instance:step(amount, v, alpha)
			if not v and instance.fade < 0.01 then
				instance:Destroy()
				eaura[picked] = nil
			end
		end
	end
	function state:auraPulse(p: number?, flag: boolean?)
		local v = self.eaura and self.picked and self.eaura[self.picked]
		if v then v:pulse(p, flag) end
	end
	function state:on_comboHit(p)
		self:auraPulse(if p.final then 1.3 else 0.5, not p.final)
		if self.E and not p.final then self.eggKick = 1 end
	end
	function state:on_sight(p)
		local v = self.eaura and self.eaura[p.i]
		if v then
			v:pulse(1.4)
			task.delay(0.34, function()
				if not self.dead and self.eaura and self.eaura[p.i] == v then v:pulse(0.8) end
			end)
		end
	end
	function state:on_sightDim(p)
		self.sightOn, self.sightK = p.i, 0
		local egg = self.scope.eggs[p.i]
		if egg and not egg.frozen then
			egg.frozen = egg.cur or { lift = egg.lift, lat = 0, tilt = CFrame.identity }
			self.sightF = { e = egg, t = os.clock() }
		end
	end
	function state:on_sightEnd()
		self.sightOn = false
		local sightF = self.sightF
		if sightF and sightF.e.frozen and not self.picked then
			local elapsed = os.clock() - sightF.t
			sightF.e.phase -= 2 * math.pi / sightF.e.period * elapsed
			if sightF.e.dodge and sightF.e.dodgePh then
				sightF.e.dodgePh -= 2 * math.pi / HuntEncounterConfig.Dodge.Period * elapsed
			end
			sightF.e.frozen = nil
		end
		self.sightF = nil
	end
	function state:on_phase(p)
		if not self.ctx.tier then return on_phase(self, p) end
		if p.name == "aim" then
			if self.sightI then self.scope.index = self.sightI end
			self.scope:Begin(self.ctx.data.Window or 4.2)
			if self.ctx.tier == 1 then
				task.delay(0.25, function()
					if not self.dead then pcall(HuntCombo.prepare, self) end
				end)
			end
		end
	end

	function state:pick(picked: number)
		if not self.ctx.tier then return pick(self, picked) end
		self.picked = picked

		if self.ctx.onPick then self.ctx.onPick(picked, self.scope.pickHow) end
		self.hatch = self.ctx.hatchOf(picked)
		local egg = self.scope.eggs[picked]
		egg.frozen = egg.cur
		local list = {}
		for i, egg2 in ipairs(self.scope.eggs) do
			if i ~= picked and not egg2.gone then
				table.insert(list, { e = egg2, j = i, d = math.abs(i - picked) + (i > picked and 0.5 or 0) })
			end
		end
		table.sort(list, function(a, b) return a.d < b.d end)
		self.fus = { list = list, t = 0, n = 0, e = egg, s0 = egg.model:GetScale() }

		if not self.ctx.bare and not self.ctx.noOdds then
			local success, result = pcall(HuntOdds.new, self)
			if success then
				self.odds = result
				if result then egg.labelOn = false end
			else
				warn("[HuntShow3] odds:", result)
			end
		end
		self:cue("luckFlow", { egg = egg, i = picked })
		self.tl.ctx.fuseLen = if #list > 0 then (#list - 1) * 0.17 + 0.2 + 0.12 else 0.3
		self.tl:go("fuse")
		self.tl.cut = false
	end
	local function dress(state, e)
		local hatch = state.hatch
		local mutation = hatch and type(hatch.Mutation) == "table" and hatch.Mutation
		if not mutation then return end
		local visual, size = mutation.Visual or "Normal", mutation.Size or "Normal"
		local look, dSize = e.d.look or "Normal", e.d.size or "Normal"
		if visual == look and size == dSize then return end
		local ratio = EggMutationLooks.ScaleOf(visual, size) / math.max(0.01, EggMutationLooks.ScaleOf(look, dSize))
		e.d = table.clone(e.d)
		local d, eD = e.d, e.d
		d.look = visual
		eD.size = size
		e.H *= ratio
		e.R *= ratio
		state.fus.s0 *= ratio
		e.model:ScaleTo(state.fus.s0)
		if visual ~= look then
			if e.look then pcall(e.look.Destroy, e.look) end
			local success, result = pcall(EggMutationLooks.Apply, e.model, visual, e.R, e.H)
			e.look = if success then result else nil
		end
		EggMutationLooks.DisplayName(visual, size)
		state.upgraded = true
	end
	function state:_fuse(amount: number)
		local fus = self.fus
		fus.t += amount
		local at = self.scope:Center(self.picked)
		fus.p = (fus.p or 0) * math.exp(-amount / 0.06)
		for i, item in ipairs(fus.list) do
			if not item.done then
				local v = (fus.t - (i - 1) * 0.17) / 0.2
				if v >= 0 then
					if not item.p0 then
						item.p0 = item.e.model:GetPivot()
						item.c0 = self.scope:Center(item.j)
						item.s0 = item.e.model:GetScale()
						item.e.labelOn = false
						item.e.frozen = item.e.cur
					end
					if v >= 1 then
						item.done = true
						fus.n += 1
						self.scope:HideEgg(item.j)
						fus.p = 1
						if fus.n == #fus.list then dress(self, fus.e) end
						self:cue("fuseHit", {
							at = at,
							n = fus.n,
							col = item.e.color,
							H = fus.e.H,
							last = fus.n == #fus.list,
						})
						self.tl:kick(0.3 + 0.12 * fus.n, 0.2)
					else
						local alpha = v * v
						local cross = (at - item.c0):Cross(Vector3.yAxis)
						local position = item.c0:Lerp(at, alpha)
							+ Vector3.new(0, 2.4, 0) * math.sin(math.pi * v)
							+ (if cross.Magnitude > 0.1 then cross.Unit * 1.6 * math.sin(math.pi * v) * (i % 2 == 0 and 1 or -1) else Vector3.zero)
						item.e.model:ScaleTo(item.s0 * (1 - 0.5 * alpha))
						item.e.override = CFrame.new(position)
							* CFrame.Angles(v * 5, v * 3, 0)
							* CFrame.new(-item.c0)
							* item.p0
					end
				end
			end
		end
		if fus.p > 0.01 or fus.sc then
			fus.sc = fus.p > 0.01
			fus.e.model:ScaleTo(fus.s0 * (1 + 0.13 * fus.p))
		end
	end
	function state:on_fused()
		local fus, e = self.fus, self.fus.e
		for _, item in ipairs(fus.list) do
			if not item.done then
				item.done = true
				self.scope:HideEgg(item.j)
			end
		end
		e.model:ScaleTo(fus.s0)
		self.fus = nil
		e.labelOn = false
		self.tl.ctx.stomps = self.ctx.stompsOf(self.hatch)
		self.tl:Strike({ ground = e.ground, H = e.H, R = e.R, center = self.scope:Center(self.picked) })
	end

	function state:comboStart()
		local success, result = pcall(HuntCombo.start, self)
		if success then
			self.combo = result
			return result
		end
		warn("[HuntShow3] combo:", result)
		return { n = 1, hits = 1, done = true, kill = function() end }
	end
	function state:on_past()
		if self.combo then
			self.combo.kill()
			self.combo = nil
		end
		self.ctx.actor:Show()
	end
	function state:riteKind()
		if self.ctx.noRite or self.skipped then return nil end
		local tier = self:tierOf()
		if (dict[tier] or 1) >= 5 then return tier end

		if self.skyIs == nil then
			local success, result = pcall(HuntSky.Rare, self.hatch, tier)
			self.skyIs = success and result == true and self.ctx.data.Tutorial == nil
		end
		return self.skyIs and "Sky" or nil
	end
	function state:riteOf()
		if self.ctx.noRite or self.skipped then return nil end
		local riteKind = self:riteKind()
		if not riteKind then return nil end
		local success, result = pcall(HuntStory.new, self, riteKind)
		if success then return result end
		warn("[HuntShow3] story:", result)
		self:dropStory()
		return nil
	end

	function state:dropStory()
		local riteObj = self.tl.riteObj
		if riteObj and not riteObj.done then pcall(riteObj.finish, riteObj) end
		if self.reveal and self.reveal.man then
			pcall(self.reveal.destroy, self.reveal)
			self.reveal = nil
			self.tl.hero = nil
		end
		if self.fx and self.fx.vd then self.fx:void(nil, 0.05) end
		if self.fx then self.fx.eggHalo = nil end
		self.tl.riteObj = { done = true, kind = "none" }
	end
	function state:Skip()
		if not self.ctx.tier then return skip(self) end
		if self.dead then return end
		local phase = self.tl.phase
		if not self.picked then
			if phase == "aim" or self.ctx.noEarlySkip then return end
			if phase == "sight" then
				self.tl.pt = math.max(self.tl.pt, (self.tl.ctx.sightLen or 2.1) - 0.5)
				return
			end
			if self.dice then
				self.dice:destroy()
				self.dice = nil
			end
			self:cue("skip", {})
			self:prepareRow()
			self.rowAlpha = 1
			self.tl:SkipTo("aim")
			return
		end
		if self.odds then self.odds:Skip() end
		if phase == "burst" then
			if self.reveal then
				self.tl.pt = math.max(self.tl.pt, 2.3)
				self.reveal:Skip()
			end
			return
		end
		self.skipped = true
		self:cue("skip", {})
		if phase == "fuse" then
			self.tl.fusedOnce = true
			self:on_fused()
		end
		if self.combo then
			self.combo.kill()
			self.combo = nil
		end
		self.ctx.actor:Show()
		if self.tl.riteObj and self.tl.riteObj.story then self:dropStory() end
		self:dark(1, 0)
		for i in ipairs(self.scope.eggs) do
			self.scope:HideEgg(i)
		end
		self.tl:SkipTo("burst")
		if self.reveal then self.reveal:Skip() end
	end

	local byKind = {
		charge = "throw",
		ascend = "throw",
		celestial = "throw",
		enter = "throw",
		void = "throw",
		comet = "chase",
		lane = "behind",
		sight = "behind",
		fuse = "behind",
		rush = "chase",
		combo = "chase",
		finish = "ground",
		rite = "ground",
		judge = "chase",
	}
	function state:sunOf(kind: string, p: number)
		if kind == "leap" then return p >= 2.5 and "behind" or "throw" end
		if kind == "drop" then return p < 0.95 and "front" or "behind" end
		if kind == "judge" and p < 0.56 then return "front" end
		return byKind[kind]
	end
	function state:Step(amount: number)
		if not self.ctx.tier then return step(self, amount) end
		if self.dead then return end
		if self.fus then self:_fuse(amount) end

		if self.eggKick and self.E and self.tl.phase == "combo" then
			self.eggKick *= math.exp(-amount / 0.11)
			self.E.swell = 0.13 * (self.E.s or 1) * self.eggKick
			if self.eggKick < 0.02 then
				self.eggKick = nil
				self.E.swell = 0
			end
		end

		if self.sightK and self.scope then
			self.sightK = math.clamp(self.sightK + amount / (self.sightOn and 0.3 or -0.25), 0, 1)
			for i, egg in ipairs(self.scope.eggs) do
				if i ~= (self.sightI or 0) and not egg.gone then
					egg.fade = 1 - 0.3 * self.sightK
				end
			end
			if self.sightK == 0 and not self.sightOn then self.sightK = nil end
		end
		local result = step(self, amount)
		if self.dead then return result end
		if self.dice then
			local success, result2 = pcall(self.dice.step, self.dice, amount)
			if not success then
				warn("[HuntShow3] dice:", result2)
				pcall(self.dice.destroy, self.dice)
			end
			if not success or not result2 then self.dice = nil end
		end
		self:_dark(amount)
		self:_auras(amount)
		return result
	end
	function state:Destroy()
		for _, v in pairs(self.eaura or {}) do
			pcall(v.Destroy, v)
		end
		self.eaura = nil
		if self.dice then
			pcall(self.dice.destroy, self.dice)
			self.dice = nil
		end
		if self.odds then
			pcall(self.odds.destroy, self.odds)
			self.odds = nil
		end
		if self.combo then
			pcall(self.combo.kill)
			self.combo = nil
		end
		if self.puppet then
			self.puppet:Destroy()
			self.puppet = nil
		end
		local riteObj = self.tl and self.tl.riteObj
		if riteObj and riteObj.finish then pcall(riteObj.finish, riteObj) end
		if self.amb0 then
			local amb0 = self.amb0
			Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = amb0[1], amb0[2], amb0[3], amb0[4]
			self.amb0 = nil
		end
		destroy(self)
	end
	require(parent:WaitForChild("HuntLuck")).Bind(state)
end