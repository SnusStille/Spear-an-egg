local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")
local parent = script.Parent
local HuntBody = require(parent:WaitForChild("HuntBody"))
local HuntClips = require(parent:WaitForChild("HuntClips"))
local HuntTimeline = require(parent:WaitForChild("HuntTimeline"))
local HuntScope = require(parent:WaitForChild("HuntScope"))
local StrikeEgg = require(parent:WaitForChild("StrikeEgg"))
require(parent:WaitForChild("HuntClips2"))(HuntClips)
require(parent:WaitForChild("HuntTimeline2"))(HuntTimeline, HuntBody, HuntClips)
require(parent:WaitForChild("HuntClips3"))(HuntClips)
require(parent:WaitForChild("HuntClips4"))(HuntClips)
require(parent:WaitForChild("HuntTimeline3"))(HuntTimeline, HuntBody, HuntClips)
HuntTimeline.setup(HuntBody, HuntClips)

local HuntShow = {}
HuntShow.__index = HuntShow

local newCFrame = CFrame.new

local Lighting = game:GetService("Lighting")
local bySunK = {
	throw = { 8.75, 10, 0.16 },
	behind = { 10, 70, 0.02 },
	chase = { 8.5, 30, 0.06 },
	front = { 8.25, -25, 0 },
	ground = { 14.75, -20, -0.08 },
}
function HuntShow:sun(sunK: string)
	if self.sunK == sunK then return end
	self.sunK = sunK
	if not self.lit0 then
		self.lit0 = {
			Lighting.ClockTime,
			Lighting.GeographicLatitude,
			Lighting.ExposureCompensation,
			Lighting.Brightness,
		}
	end
	local entry = bySunK[sunK]
	Lighting.ClockTime, Lighting.GeographicLatitude, Lighting.ExposureCompensation = entry[1], entry[2], entry[3]
end

function HuntShow:lights()
	local function mk(range)
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Transparency = 1
		part.Size = Vector3.new(0.1, 0.1, 0.1)
		local pointLight = Instance.new("PointLight")
		pointLight.Range = range
		pointLight.Shadows = false
		pointLight.Brightness = 0
		pointLight.Parent = part
		part.Parent = self.ctx.folder
		return { p = part, l = pointLight }
	end
	self.key, self.rim = mk(17), mk(13)
end
function HuntShow:stepLights(camOut)
	if not self.key then self:lights() end
	local position = self.ctx.actor.cf.UpperTorso.Position
	local difference = camOut[1] - position
	local unit = if difference.Magnitude > 0.1 then difference.Unit else Vector3.yAxis
	self.key.p.CFrame = newCFrame(position + unit * 5.5 + Vector3.new(0, 3, 0))
	local clamped = if self.reveal then math.clamp((self.reveal.t - self.reveal.hold) / 0.6, 0, 1) else 0
	self.key.l.Color, self.key.l.Brightness = Color3.fromRGB(255, 240, 224), (1 - clamped * 0.7) * 0.5
	self.rim.p.CFrame = newCFrame(position - unit * 3.6 + Vector3.new(0, 2.6, 0))
	local l = self.rim.l
	local rimL = self.rim.l
	local color = if self.fx then self.fx.col else Color3.fromRGB(190, 140, 255)
	local brightness = (2.6 - clamped * 1.7) * (self.rimK or 1)
	l.Color = color
	rimL.Brightness = brightness
end

function HuntShow:hint()
	local hatch = self.hatch
	if not hatch then return Color3.new(1, 1, 1) end
	local success, result = pcall(function()
		return require(ReplicatedStorage.Shared.PetConfig).GetRarity(hatch.Rarity).Color
	end)
	return if success and result then result else Color3.new(1, 1, 1)
end

local function opt(childName: string)
	local child = parent:FindFirstChild(childName)
	if not child then return nil end
	local success, result = pcall(require, child)
	if not success then
		warn("[HuntShow]", childName, result)
		return nil
	end
	return result
end

task.defer(function()
	opt("HuntFx3")
	opt("HuntUI3")
	opt("HuntSound")
	opt("HuntReveal")
end)

function HuntShow.new(ctx)
	local self = setmetatable({}, HuntShow)
	self.ctx = ctx
	self.dead = false
	self.real = 0
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	self.tl = HuntTimeline.new({
		A = ctx.actor, len = ctx.len, S0 = ctx.S0, worlds = ctx.worlds, dest = ctx.dest, stomps = ctx.stomps, open = ctx.open, class = ctx.class,
		twin = ctx.twin, aspect = viewportSize.X / viewportSize.Y,
		tier = ctx.tier, perfect = ctx.perfect, charge = ctx.charge, crossings = ctx.crossings, laneLen = ctx.laneLen,
		sight = if ctx.tier then function() return self:sightOf() end else nil, comboStart = function()
			return self:comboStart()
		end,
		rite = if ctx.tier then function() return self:riteOf() end else nil, riteKind =
			if ctx.tier then function() return self:riteKind() end else nil,
		shakeMul = if game:GetService("GuiService").ReducedMotionEnabled then 0.25 else 1,
		cue = function(cue, options) self:cue(cue, options) end,
		target = function()
			return self.scope and self.scope.eggs[self.scope.index] and self.scope:Center(self.scope.index)
		end,
	})
	local Instance = opt(ctx.tier and "HuntFx3" or "HuntFx")
	local Instance2 = opt(ctx.tier and "HuntUI3" or "HuntUI")
	local Instance3 = opt("HuntSound")
	if Instance and not ctx.bare then self.fx = Instance.new(self) end
	if Instance2 then self.ui = Instance2.new(self) end
	if Instance3 then self.snd = Instance3.new(self) end

	local title = game:GetService("Players").LocalPlayer:GetAttribute("Title")
	title = require(ReplicatedStorage.Shared.TitleConfig).LookOf(game:GetService("Players").LocalPlayer, title)
	if type(title) == "string" and not ctx.bare then
		local success, result = pcall(function()
			return require(ReplicatedStorage.Shared.TitleAuras).Attach(ctx.actor.model, title, { actor = ctx.actor })
		end)
		if success then
			self.title = result
		else
			warn("[HuntShow] title aura", result)
		end
	end
	ctx.actor:Show()

	self.veils = {}
	local zones = Workspace:FindFirstChild("Zones")
	for _, instance in ipairs(zones and zones:GetChildren() or {}) do
		local undiscoveredVeil = instance:FindFirstChild("UndiscoveredVeil")
		if undiscoveredVeil and undiscoveredVeil:IsA("Highlight") and undiscoveredVeil.Enabled then
			undiscoveredVeil.Enabled = false
			table.insert(self.veils, undiscoveredVeil)
		end
	end
	pcall(function() ctx.gui.ClipToDeviceSafeArea = false end)

	pcall(function()
		self.touch0 = GuiService.TouchControlsEnabled
		GuiService.TouchControlsEnabled = false
	end)
	local result = opt("HuntQuiet")
	if result then
		local success, result2 = pcall(result.On)
		if success then
			self.loud = result2
		else
			warn("[HuntShow] quiet", result2)
		end
	end
	self:sun("throw")
	return self
end

local function cost(p, text: string, now: number)
	local v = (os.clock() - now) * 1000
	local costs = p.costs
	if costs and v > (costs[text] or 0.5) then costs[text] = math.floor(v * 10) / 10 end
end
local byCue = {
	charge = "prepare",
	ascend = "prepare",
	liftoff = "jump",
	leap = "jump",
	launch = "jump",
	diveGo = "jump",
	rushGo = "jump",
	release = "swing",
	smash = "impact",
	comboHit = "impact",
	stomp = "impact",
	land = "land",
}
function HuntShow:cue(cue: string, options)
	if self.dead then return end
	local title = self.title
	if title then
		local cue2 = title.pres and not title.pres.dead and title.pres.def.cues and title.pres.def.cues[cue]
		if cue2 then
			local success, result = pcall(cue2, title.pres, options or {})
			if not success then warn("[HuntShow] title cue", result) end
		end
		if byCue[cue] then
			title:Event(byCue[cue], { at = options and (options.tip or options.at), v = 60, cue = cue })
		elseif cue == "phase" then
			title:SetGain(if options.name == "aim" or options.name == "fuse" then 0.5 elseif options.name == "burst" or options.name == "rite" then 0 else 1)
		elseif cue == "sight" or cue == "crackStart" then
			title:SetGain(0.35)
		elseif cue == "burst" or cue == "skip" then
			title:SetGain(0)
		end
	end
	local now = os.clock()
	if
		self.fx
		and self.fx.weapon
		and (cue == "impact" or cue == "stomp" or cue == "riteHit" or cue == "stab" or cue == "comboHit")
	then
		local success, result = pcall(self.fx.weapon, self.fx, cue, options or {})
		if not success then warn("[HuntShow] weapon", result) end
	end
	local fn = self["on_" .. cue]
	if fn then
		fn(self, options)
		cost(self, cue .. ".show", now)
	end
	for i, v in ipairs({ self.fx or false, self.ui or false, self.snd or false, self.odds or false }) do
		if v and type(v[cue]) == "function" then
			local now2 = os.clock()
			local success, result = pcall(v[cue], v, options)
			cost(self, cue .. (i == 1 and ".fx" or i == 2 and ".ui" or ".snd"), now2)
			if not success then warn("[HuntShow] cue", cue, result) end
		end
	end
end

function HuntShow:prepareRow()
	if self.scope then return end
	local ctx = self.ctx
	self.scope = HuntScope.new({
		folder = ctx.folder, gui = ctx.gui, data = ctx.data, G = ctx.dest.cf.Position, fwd = ctx.dest.cf.LookVector, worldId = ctx.data.ZoneId,
		uiScale = ctx.uiScale, sfx = function(a, b)
			if self.snd and self.snd.scope then pcall(self.snd.scope, self.snd, a, b) end
		end,
	})
	local half = 0
	for _, egg in ipairs(self.scope.eggs) do
		half = math.max(half, math.abs(ctx.dest.cf:PointToObjectSpace(egg.ground).X) + egg.R)
	end
	ctx.dest.half = half
	local tall = 0
	for _, egg in ipairs(self.scope.eggs) do
		tall = math.max(tall, egg.H)
	end
	ctx.dest.tall = tall

	if ctx.tier then
		local t = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FxKit")).T
		for _, egg in ipairs(self.scope.eggs) do
			local beam = egg.aura and egg.aura.beam
			if beam then
				beam.Texture, beam.TextureMode, beam.TextureLength, beam.TextureSpeed = t.smokey, Enum.TextureMode.Wrap, 16, -0.8
				local width0 = beam.Width0 * 1.5
				local width1 = beam.Width1 * 1.9
				beam.Width0 = width0
				beam.Width1 = width1
				beam.Brightness = 1.5
			end
		end
	end
	local result = opt("HuntReveal")
	if result and result.Warm then
		local len = #self.scope.eggs
		task.spawn(function()
			for i = 0, len - 1 do
				local v = (math.ceil(len / 2) - 1 + (if i % 2 == 0 then i / 2 else -(i + 1) / 2)) % len + 1
				if self.dead then return end
				local hatch = ctx.hatchOf(v)
				if hatch then result.Warm(hatch) end
				task.wait(0.25)
			end
		end)
	end
end
function HuntShow:on_world(world)
	if world.k == 2 then
		task.defer(function()
			if not self.dead then self:prepareRow() end
		end)
	end
end
function HuntShow:on_arrive()
	self:prepareRow()
	self.rowAlpha = 1
end
function HuntShow:on_phase(p)
	if p.name == "aim" then self.scope:Begin(self.ctx.data.Window or 4.2) end
end
function HuntShow:on_impact(p)
	local egg = self.scope.eggs[self.picked]
	self.scope:Scatter(p.at)
	self.eggDrop = { t0 = os.clock(), from = self.scope:Center(self.picked) - egg.ground - Vector3.yAxis * egg.H * 0.5 }
end
function HuntShow:swapEgg()
	local ctx = self.ctx
	local egg = self.scope.eggs[self.picked]
	local lookVector = self.tl.SS.LookVector

	local v = if ctx.tier == 1 or ctx.tier == 3 then (lookVector - Vector3.yAxis).Unit else self.tl.hitD
	local success, result = pcall(function()
		local solve = StrikeEgg.Solve({
			Ground = egg.ground,
			Start = egg.ground - v * 70,
			Apex = 0,
			Duration = 0.9,
			Facing = Vector3.new(lookVector.X, 0, lookVector.Z).Unit,
		}, ctx.data.ZoneId, egg.H / StrikeEgg.BASE_H)
		local strikeEgg = StrikeEgg.new(solve, ctx.folder)
		strikeEgg.fadeIn = -10
		if egg.d.look and egg.d.look ~= "Normal" then
			pcall(strikeEgg.SetLook, strikeEgg, egg.d.look)
		end
		strikeEgg:Impact()
		return strikeEgg
	end)
	if success then
		self.E = result
		self.scope:HideEgg(self.picked)
	else
		warn("[HuntShow] strike egg:", result)
	end
end

function HuntShow:on_contactShot()
	local ss = self.tl.SS
	for picked, egg in ipairs(self.scope.eggs) do
		if picked ~= self.picked and not egg.gone and ss:PointToObjectSpace(egg.ground).X > 1 then
			self.scope:HideEgg(picked)
		end
	end
end
function HuntShow:on_burst(p)
	if not self.E then
		self:swapEgg()
		if self.E then
			self.E.fadeIn = -10
			self.E:SetCrack(1, 0.4)
			self.E:Update(0)
		end
	end
	if self.E then
		self.E:Burst()
		if self.ctx.tier then
			local lookVector = self.tl.SS.LookVector
			local rightVector = self.tl.SS.RightVector
			for _, body in ipairs(self.E.bodies or {}) do
				local dot = body.vel:Dot(lookVector)
				body.vel += lookVector * (math.max(0, -dot) * 1.7) + rightVector * (body.vel:Dot(rightVector) * 0.9)
				if dot > 0 then body.vel -= lookVector * dot * 0.4 end
				body.fadeAt = math.min(body.fadeAt or 1, if self.tl.ctx.stomps > 1 then 0.85 else 0.55)
			end
		end
	end
	self.burstT = 0
	if self.reveal then return end
	local Instance = opt("HuntReveal")
	if Instance then
		local success, result = pcall(Instance.new, self, p)
		if success then
			self.reveal = result
			function self.tl.hero()
				return result:Hero()
			end
			function self.tl.regard()
				return result.ground, result:Head(), result.H * (result.stand or 1), result:Spot()
			end
			self.tl.roomX = math.max(-(result.lo and result.lo.X or -2), result.hi and result.hi.X or 2)
			self.tl.room = math.max(0, -(result.lo and result.lo.Z or 0)) + 2.8
		else
			warn("[HuntShow] reveal", result)
		end
	end
end

function HuntShow:Skip()
	if self.dead then return end
	local phase = self.tl.phase
	if phase == "throw" or phase == "relay" or phase == "arrive" then
		if self.tl.phase == "arrive" and self.tl.pt > 1.9 then return end
		self:cue("skip", {})
		self:prepareRow()
		self.rowAlpha = 1
		self.tl:SkipTo("aim")
	elseif self.picked and phase ~= "burst" then
		self:cue("skip", {})
		for i in ipairs(self.scope.eggs) do
			self.scope:HideEgg(i)
		end
		self.tl:SkipTo("burst")
		if self.reveal then self.reveal:Skip() end
	elseif phase == "burst" and self.reveal then
		self.tl.pt = math.max(self.tl.pt, 2.3)
		self.reveal:Skip()
	end
end

function HuntShow:pick(picked: number)
	self.picked = picked
	self.hatch = self.ctx.hatchOf(picked)
	self.tl.ctx.stomps = self.ctx.stompsOf(self.hatch)
	local result = opt("HuntReveal")
	if result and result.Live then result.Live(self.hatch) end
	if self.ctx.tier and self.riteKind then
		local success, result2 = pcall(self.riteKind, self)
		local v = success and result2 == "Sky" and opt("HuntSky")
		if v then v.Warm() end
	end
	local result2 = opt("HuntSound")
	local success, result3 = pcall(function() return if self.riteKind then self:riteKind() else nil end)
	if result2 and result2.Want then
		pcall(result2.Want, self:tierOf(), if success then result3 else nil, self.hatch and self.hatch.Rarity)
	end

	local egg = self.scope.eggs[picked]
	egg.frozen = egg.cur
	self.tl:Strike({ ground = egg.ground, H = egg.H, R = egg.R, center = self.scope:Center(picked) })
end

function HuntShow:Step(dt: number)
	if self.dead then return end
	self.real += dt
	local tl = self.tl
	local ctx = self.ctx
	local now = os.clock()
	tl:Step(dt)
	local phase = tl.phase
	cost(self, "tl." .. phase, now)
	if self.reveal and self.reveal.t > self.reveal.hold then
		local clamped = math.clamp((self.reveal.t - self.reveal.hold) / 0.9, 0, 1)
		Lighting.Brightness = self.lit0[4] * (1 - clamped * 0.62)
		Lighting.ExposureCompensation = -0.08 - clamped * 0.1
	end
	local v = ctx.tier and self:sunOf(phase, tl.pt)
	if not v then
		if phase == "throw" then
			v = tl.pt >= 2 and "behind" or "throw"
		elseif phase == "relay" then
			v = "chase"
		elseif phase == "arrive" then
			v = tl.pt < 1.75 and "front" or "behind"
		elseif phase == "aim" then
			v = "behind"
		else
			if phase == "dive" then
				v = tl.pt < 0.86 and "front" or "chase"
			elseif phase == "vault" then
				v = tl.pt < 0.56 and "chase" or "ground"
			else
				v = (phase == "stomp" or phase == "refuse" or phase == "burst" or tl.shotH) and "ground" or "front"
			end
		end
	end

	self:sun(v)

	if tl.camOut and ctx.tier then self:_overFloor(tl.camOut) end
	if tl.camOut then self:stepLights(tl.camOut) end
	ctx.actor:Commit()
	local shaft = tl.out.shaft
	if shaft and (not self.combo or self.combo.done) then ctx.setShaft(shaft) end
	if tl.out.shaft2 and ctx.setShaft2 then ctx.setShaft2(tl.out.shaft2) end
	if self.scope then
		self.scope:Update(dt, math.min(1, (self.scope.alpha or 0) + (if self.rowAlpha then dt / 0.35 else 0)))
		if phase == "aim" or self.scope.picked then
			local picked = self.scope:Step(dt)
			if picked and phase == "aim" then self:pick(picked) end
		end
		self.scope:StepScatter()

		for _, egg in ipairs(self.scope.eggs) do
			if egg.gone and not egg.fxOff then
				egg.fxOff = true
				if egg.look then
					pcall(egg.look.Destroy, egg.look)
					egg.look = nil
				end
				if egg.aura then
					pcall(egg.aura.Destroy, egg.aura)
					egg.aura = nil
				end
			end
		end
		local eggDrop = self.eggDrop
		if eggDrop and not self.E then
			local egg = self.scope.eggs[self.picked]
			local alpha = math.clamp((os.clock() - eggDrop.t0) / 0.09, 0, 1)
			egg.push = nil
			egg.frozen = {
				lift = (egg.frozen and egg.frozen.lift or 0) * (1 - alpha * alpha),
				lat = egg.frozen and egg.frozen.lat or 0,
				tilt = (egg.frozen and egg.frozen.tilt or CFrame.identity):Lerp(CFrame.identity, alpha),
			}
			if alpha >= 1 then
				self:swapEgg()
				self:cue("slam", { at = egg.ground, egg = egg })
			end
		end
	end
	if self.E then
		if phase == "crack" or phase == "crack2" then
			local crackU = tl.crackU or 0
			if phase == "crack" and ctx.stompsNow and ctx.stompsNow() > 1 then crackU *= 0.6 end
			self.E:SetCrack(math.min(1, 0.18 + 0.9 * crackU), 0.05 + 0.42 * crackU * crackU)
		elseif ctx.tier and tl.crackU and phase ~= "burst" then
			self.E:SetCrack(math.min(1, tl.crackU), 0.05 + 0.42 * tl.crackU * tl.crackU)
		elseif phase ~= "burst" then
			self.E:SetCrack(math.min(0.2, self.real), 0.05)
		end

		if self.burstT then self.burstT += dt end
		local v2
		if self.burstT then
			v2 = if self.burstT < 0.42 then 0.26 else math.clamp((self.burstT - 0.42) / 0.4, 0, 1) * 0.6 + 0.26
		else
			v2 = 1
		end
		self.E:Update(dt * v2)
	end
	for i, v2 in ipairs({ self.fx or false, self.ui or false, self.snd or false, self.odds or false }) do
		if v2 and v2.step then
			local now2 = os.clock()
			local success, result = pcall(v2.step, v2, dt)
			cost(self, "step." .. i .. "." .. phase, now2)
			if not success and not v2.warned then
				v2.warned = true
				warn("[HuntShow] step", result)
			end
		end
	end
	if self.reveal then self.reveal:Step(dt) end
	return tl.camOut
end

function HuntShow:_overFloor(camOut)
	if not self.floorRP then
		local filterDescendantsInstances = {}
		local zones = workspace:FindFirstChild("Zones")
		for _, instance in ipairs(zones and zones:GetChildren() or {}) do
			local floor = instance:FindFirstChild("Floor")
			if floor then table.insert(filterDescendantsInstances, floor) end
		end
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances
		self.floorRP = raycastParams
	end
	local item = camOut[1]
	local raycastResult = workspace:Raycast(item + Vector3.new(0, 12, 0), Vector3.new(0, -12.7, 0), self.floorRP)
	if raycastResult and item.Y < raycastResult.Position.Y + 0.6 then
		camOut[1] = Vector3.new(item.X, raycastResult.Position.Y + 0.6, item.Z)
	end
end

function HuntShow:Destroy()
	self.dead = true
	if self.loud then
		pcall(self.loud)
		self.loud = nil
	end
	if self.touch0 ~= nil then
		GuiService.TouchControlsEnabled = self.touch0
		self.touch0 = nil
	end
	for _, veil in ipairs(self.veils or {}) do
		if veil.Parent then veil.Enabled = true end
	end
	if self.lit0 then
		Lighting.ClockTime, Lighting.GeographicLatitude, Lighting.ExposureCompensation = self.lit0[1], self.lit0[2], self.lit0[3]
		Lighting.Brightness = self.lit0[4]
		self.lit0 = nil
	end
	if self.title then
		pcall(self.title.Destroy, self.title, false)
		self.title = nil
	end
	for _, key in ipairs({ "fx", "ui", "snd", "reveal" }) do
		if self[key] then
			pcall(self[key].destroy or self[key].Destroy, self[key])
			self[key] = nil
		end
	end
	if self.scope then
		self.scope:Destroy()
		self.scope = nil
	end
	if self.E then
		self.E:Destroy()
		self.E = nil
	end
end

require(parent:WaitForChild("HuntShow3"))(HuntShow)
return HuntShow