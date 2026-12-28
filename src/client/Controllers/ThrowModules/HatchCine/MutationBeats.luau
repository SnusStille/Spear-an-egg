local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AwakeningConfig = require(Shared:WaitForChild("AwakeningConfig"))
local MutationConfig = require(Shared:WaitForChild("MutationConfig"))
local VisualMutation = require(Shared:WaitForChild("VisualMutation"))
local DivineFx = require(script.Parent:WaitForChild("DivineFx"))
local AwakeningUI = require(script.Parent:WaitForChild("AwakeningUI"))
local StrikeFx = require(script.Parent:WaitForChild("StrikeFx"))

task.defer(function()
	pcall(function() require(script.Parent.Parent:WaitForChild("MutationVignette")) end)
end)
local ThunderBolt = require(script.Parent:WaitForChild("ThunderBolt"))

local MutationBeats = {}
MutationBeats.__index = MutationBeats

local white = Color3.new(1, 1, 1)

local color = Color3.fromRGB(20, 18, 28)
local NumberFormat
local function NumberFormatM()
	if NumberFormat == nil then
		NumberFormat = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("NumberFormat"))
	end
	return NumberFormat
end
local color2 = Color3.fromRGB(255, 252, 240)
local color3 = Color3.fromRGB(10, 8, 18)
local smooth, seg = DivineFx.smooth, DivineFx.seg
local function semi(x: number): number
	return 2 ^ (x / 12)
end
local list = { 0, 2, 4, 7, 9 }

MutationBeats.Bank = {
	bGrow = { id = 130463318167246, vol = 0.8, peak = 1.8, speed = 1.35, fadeIn = 0.18 },
	bBolt = { id = 9116274980, vol = 0.4, start = 0.24 },
	bThunder = { id = 121414402205285, vol = 1.3, start = 0.17, maxLen = 2.4, fade = 0.45 },
	bChime = { id = 17208380755, vol = 1.5 },
	bTick = { id = 9119717523, vol = 0.8 },

	bSwell = { id = 9043336050, vol = 0.9, peak = 1.07 },
	bBoom = { id = 9125404320, vol = 2.2, start = 0.02 },
	bGong = { id = 9046655778, vol = 0.42, start = 0.04, maxLen = 4.5, fade = 1.8 },
	bSurge = { id = 9114340009, vol = 0.3, start = 1.75, maxLen = 2.4, fade = 0.6 },
	bZing = { id = 9116909278, vol = 0.5 },
	bWhomp = { id = 9113041746, vol = 0.75, speed = 0.55 },
	bDeep = { id = 9125402169, vol = 0.5, speed = 0.7 },
	bArc = { id = 9116274992, vol = 0.22 },

	bLuckTick = { id = 103906721252098, vol = 0.26 },
}

local function isLite()
	local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local savedQualityLevel = 10
	pcall(function()
		savedQualityLevel = UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
	end)
	return v or savedQualityLevel > 0 and savedQualityLevel <= 4
end
local function reducedMotion(): boolean
	local reducedMotion2 = false
	pcall(function() reducedMotion2 = UserSettings():GetService("UserGameSettings").ReducedMotion end)
	return reducedMotion2 == true
end

local function overshoot(value: number, p: number)
	value = math.clamp(value, 0, 1)
	local v = p * 1.70158
	local v2 = value - 1
	return (v + 1) * v2 * v2 * v2 + 1 + v * v2 * v2
end

local mids = { small = { 0.006, 0.028 }, mid = { 0.011, 0.045 }, big = { 0.016, 0.065 } }
local function newBolts(folder, count: number)
	local host = DivineFx.part(folder, {
		Name = "MutationBolts",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(),
	})
	local list = {}
	for _ = 1, count do
		table.insert(list, { b = DivineFx.bolt(host, 10, 1, 4, color2, white), t0 = -100, dur = 0, last = -1 })
	end
	return { host = host, list = list, rng = Random.new() }
end
local function strike(bolts, t0: number, kind: string, p0: Vector3, p1: Vector3, dur: number, color: Color3)
	for _, item in ipairs(bolts.list) do
		if t0 >= item.t0 + item.dur then
			item.t0 = t0
			item.dur = dur
			item.p0 = p0
			item.p1 = p1
			item.kind = kind
			item.last = -1
			item.wmul = 1
			local colorSequence = ColorSequence.new(color)
			for i = 1, item.b.segs do
				item.b.glowB[i].Color = colorSequence
			end
			return item
		end
	end
	return nil
end
local function stepBolts(bolts, t: number)
	local currentCamera = Workspace.CurrentCamera
	local position = if currentCamera then currentCamera.CFrame.Position else Vector3.zero
	for _, item in ipairs(bolts.list) do
		local difference = t - item.t0
		if difference >= 0 and difference < item.dur then
			local last = math.floor(difference / math.max(0.09, item.dur / 3))
			local v
			if difference < 0.05 then
				v = 1
			else
				v = math.clamp(1 - (difference - 0.05) / (item.dur - 0.05), 0, 1) ^ 0.7
			end
			if last ~= item.last then
				item.last = last
				item.b:set(item.p0, item.p1, bolts.rng, 0.1, v)
			elseif item.b.on then
				local numberSequence = NumberSequence.new(1 - v)
				local numberSequence2 = NumberSequence.new(1 - v * 0.6)
				for i = 1, item.b.segs do
					item.b.coreB[i].Transparency = numberSequence
					item.b.glowB[i].Transparency = numberSequence2
				end
			end
			if item.b.on then
				local mid = mids[item.kind] or mids.mid
				local b = item.b
				local wmul = item.wmul or 1
				for i = 1, b.segs do
					local product = (b.atts[i - 1].WorldPosition - position).Magnitude * wmul
					local product2 = (b.atts[i].WorldPosition - position).Magnitude * wmul
					local remaining = 1 - (i - 1) * 0.35 / math.max(1, b.segs - 1)
					b.coreB[i].Width0, b.coreB[i].Width1 = product * mid[1] * remaining, product2 * mid[1] * remaining
					b.glowB[i].Width0, b.glowB[i].Width1 = product * mid[2] * remaining, product2 * mid[2] * remaining
				end
			end
		elseif item.b.on then
			item.b:hide()
		end
	end
end

function MutationBeats.new(ctx)
	local hatch = ctx.hatch
	local mutation = hatch.Mutation
	local self = setmetatable(
		{ ctx = ctx, h = hatch, m = mutation, t = 0, fired = {}, dead = false, started = false },
		MutationBeats
	)
	self.compact = ctx.compact == true
		or AwakeningConfig.IsRepeat(mutation) and not AwakeningConfig.IsExceptional(mutation)

	self.v2 = AwakeningConfig.UsesV2(hatch)
	self.plan = AwakeningConfig.BeatPlan(mutation, self.compact, self.v2)
	self.timed = {}
	self.low, self.lowTarget, self.dt = 0, 0, 1 / 60
	self.odds = AwakeningConfig.Odds(mutation, hatch)
	self.lite = isLite()
	self.reduced = reducedMotion()
	self.base = ctx.base
	self.f = 1
	self.grow = { from = 1, to = 1, t0 = -100, dur = 0.4 }
	self.final = MutationConfig.GetSize(mutation.Size).Scale
	self.vdef = AwakeningConfig.Visuals[mutation.Visual]
	self.H0, self.W0, self.R0 = 4, 4, 2
	if ctx.model then
		local _, size = ctx.model:GetBoundingBox()
		self.H0, self.W0 = size.Y, math.max(size.X, size.Z)
		self.R0 = self.W0 * 0.5
	end
	if ctx.showcase then
		self.show0 = { H = ctx.showcase.H, W = ctx.showcase.W, roam = ctx.showcase.roamR }
	end
	if ctx.sfx then pcall(ctx.sfx.Extend, ctx.sfx, MutationBeats.Bank) end
	self.log = {}
	return self
end

function MutationBeats:_once(key: string, flag: boolean, callback)
	if flag and not self.fired[key] then
		self.fired[key] = true
		local success, result = pcall(callback)
		if not success then warn("[MutationBeats] " .. key .. ":", result) end
	end
end

function MutationBeats:_sfx(key: string, options)
	local sfx = self.ctx.sfx
	local entry = MutationBeats.Bank[key]
	if not sfx or not entry then return nil end
	options = options or {}
	local speed = options.speed or entry.speed or 1
	local start = entry.start or 0
	if entry.peak and options.lead then start = math.max(0, entry.peak - options.lead * speed) end
	if RunService:IsStudio() then table.insert(self.log, string.format("%.2f %s", self.t, key)) end
	local instance = sfx:Play(key, { vol = options.vol, speed = speed, start = start, maxLen = options.maxLen })

	if instance and entry.fadeIn then
		local volume = instance.Volume
		instance.Volume = 0
		game:GetService("TweenService")
			:Create(instance, TweenInfo.new(entry.fadeIn, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Volume = volume,
			}):Play()
	end
	return instance
end

function MutationBeats:_build()
	local ctx = self.ctx
	if ctx.silhouette and ctx.silhouette.Parent then
		self.hl = ctx.silhouette
		self.sil = { out = ctx.silhouette.OutlineColor, outT = ctx.silhouette.OutlineTransparency }
	else
		local mutationGlow = Instance.new("Highlight")
		mutationGlow.Name = "MutationGlow"
		mutationGlow.DepthMode = Enum.HighlightDepthMode.Occluded
		mutationGlow.FillTransparency, mutationGlow.OutlineTransparency = 1, 1
		mutationGlow.FillColor, mutationGlow.OutlineColor = white, white
		mutationGlow.Adornee = ctx.model
		mutationGlow.Parent = ctx.folder
		self.hl = mutationGlow
	end
	if #self.plan.stages > 0 or self.vdef and self.vdef.Fx == "void" then
		self.bolts = newBolts(ctx.folder, if self.lite then 2 else 4)
	end
	local success, result = pcall(AwakeningUI.new, ctx.gui, ctx.uiScale or 1)
	if success then self.ui = result end

	local luck = tonumber(self.m.Luck) or 1
	self.luck = luck
	if self.v2 then
		self:_build2()
	elseif self.ui and luck > 1.001 then
		pcall(self.ui.LuckChip, self.ui, luck)
	end
end

function MutationBeats:_box()
	if self.ctx.box then return self.ctx.box() end
	return self.ctx.model:GetBoundingBox()
end
function MutationBeats:_point(p: number): Vector3
	local box, v = self:_box()
	return Vector3.new(box.Position.X, box.Position.Y - v.Y / 2 + v.Y * p, box.Position.Z)
end
function MutationBeats:_screen(worldPoint: Vector3)
	local currentCamera = Workspace.CurrentCamera
	local viewportPoint, onScreen = currentCamera:WorldToViewportPoint(worldPoint)
	if viewportPoint.Z <= 0 then return nil end
	return Vector2.new(viewportPoint.X, viewportPoint.Y), onScreen
end

function MutationBeats:_setScale(p: number)
	if math.abs(p - self.f) < 0.001 then return end
	self.f = p
	local ctx = self.ctx
	local finalScale = self.base * math.max(p, 0.05)
	if ctx.setScale then
		pcall(ctx.setScale, finalScale)
	else
		pcall(function() ctx.model:ScaleTo(finalScale) end)
	end
	if ctx.reveal then ctx.reveal.finalScale = finalScale end
	local showcase = ctx.showcase
	if showcase and self.show0 then
		showcase.H, showcase.W = self.show0.H * p, self.show0.W * p
		showcase.roamR = math.clamp(self.show0.roam * math.sqrt(p), 1.5, math.sqrt(p) * 9)
	end
end

function MutationBeats:LookOffset()
	if not self.v2 then return Vector3.zero end
	return Vector3.yAxis * (self.H0 * self.f * 0.22 * (self.frameK or 0))
end

function MutationBeats:ShakeOffset(vector3: Vector3?)
	if self.v2 then return self:_camOffset2(vector3) end
	if self.reduced or not self.shakeT then return Vector3.zero end
	local elapsed = os.clock() - self.shakeT
	if elapsed > self.shakeDur then return Vector3.zero end
	local product = self.shakeAmp * (1 - elapsed / self.shakeDur) * self.H0 * self.f
	return Vector3.new(
		math.sin(elapsed * 63) * product,
		math.sin(elapsed * 71 + 1.3) * product * 0.6,
		math.sin(elapsed * 57 + 2.1) * product
	)
end

function MutationBeats:ZoomK()
	if self.v2 then
		local v = 1 + 0.18 * (self.frameK or 0)
		if self.reduced or not self.zoomT then return v end
		local difference = self.t - self.zoomT
		if difference < 0 then return v end
		return v * (1 - self.zoomA * math.exp(-difference * 3.2))
	end
	if self.reduced or not self.zoomT then return 1 end
	local difference = self.t - self.zoomT
	if difference < 0 then return 1 end
	return 1 - self.zoomA * math.exp(-difference * 3.2)
end

local list2 = {
	{ yaw = 32, low = 0.3, pull = 0.04 },
	{ yaw = -36, low = 0.5, pull = 0.08 },
	{ yaw = 22, low = 0.7, pull = 0.12 },
	{ yaw = -28, low = 0.82, pull = 0.14 },
	{ yaw = 8, low = 1, pull = 0.18 },
}
local _ = { yaw = 12, low = 0.72, pull = -0.06 }

local function inOut(value: number)
	value = math.clamp(value, 0, 1)
	return if value < 0.5 then value * 4 * value * value else 1 - (value * -2 + 2) ^ 3 / 2
end
function MutationBeats:_shotNow()
	local shot = self.shot
	if not shot then return 0, 0, 0 end
	local result = inOut((self.t - shot.t0) / math.max(0.01, shot.dur))
	local sum = shot.fy + (shot.ty - shot.fy) * result + shot.drift * math.max(0, self.t - (shot.t0 + shot.dur))
	local sum2 = shot.fl + (shot.tl - shot.fl) * result
	local smoothed = smooth(math.clamp((self.t - shot.pt0) / math.max(0.01, shot.pdur), 0, 1))
	local sum3 = shot.fp + (shot.tp - shot.fp) * smoothed
	return sum, sum2, sum3
end
function MutationBeats:_setShot(ty: number, tl: number, tp: number, dur: number, p: number, pdur: number, drift: number)
	local fy, fl, fp = self:_shotNow()
	self.shot = {
		fy = fy, fl = fl, fp = fp, ty = ty, tl = tl, tp = tp, t0 = self.t, dur = dur,
		pt0 = self.t + p, pdur = pdur, drift = drift,
	}
end

function MutationBeats:Shot(vector3: Vector3, origin: Vector3)
	if not self.v2 or self.reduced or not self.shot then return vector3, origin end
	local degrees, v, v2 = self:_shotNow()
	local difference = vector3 - origin
	local magnitude = difference.Magnitude
	if magnitude < 0.001 then return vector3, origin end

	if not self.baseDir then
		local vector3_2 = Vector3.new(difference.X, 0, difference.Z)
		self.baseDir = if vector3_2.Magnitude > 0.001 then vector3_2.Unit else Vector3.zAxis
	end
	local worldVector = CFrame.Angles(0, math.rad(degrees), 0):VectorToWorldSpace(self.baseDir)
	local angle = math.asin(math.clamp(difference.Y / magnitude, -1, 1)) - math.rad(30) * v
	angle = math.max(angle, math.rad(-12))
	local vector = origin + (worldVector * math.cos(angle) + Vector3.yAxis * math.sin(angle)) * magnitude * (1 + v2)

	origin += Vector3.yAxis * (self.H0 * self.f * 0.12 * math.min(v, 1))

	local y = self:_feet().Y + 0.6
	if y > vector.Y then vector = Vector3.new(vector.X, y, vector.Z) end
	local success, result = pcall(function(): RaycastResult?
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		local filterDescendantsInstances = { self.ctx.model, self.ctx.folder }
		for _, player in ipairs(Players:GetPlayers()) do
			if player.Character then table.insert(filterDescendantsInstances, player.Character) end
		end
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances
		return Workspace:Raycast(origin, vector - origin, raycastParams)
	end)
	if success and result and result.Instance and result.Instance.Transparency < 0.9 then
		vector = result.Position - (vector - origin).Unit * 0.6
	end
	return vector, origin
end

function MutationBeats:_calloutY(): number
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	return if viewportSize.Y < 450 then 0.215 else 0.17
end

local function debugHold(p: number): number
	if RunService:IsStudio() and Players.LocalPlayer:GetAttribute("DebugBeatsLongCallouts") == true then
		return 30
	end
	return p
end

function MutationBeats:_shake(shakeAmp: number, shakeDur: number)
	self.shakeT = os.clock()
	self.shakeAmp = shakeAmp
	self.shakeDur = shakeDur
end

function MutationBeats:_strike(p: number, stage)
	if self.v2 then return self:_strike2(p, stage) end
	local ctx = self.ctx
	local stage2 = AwakeningConfig.Stages[stage.id] or {}
	local v = AwakeningConfig.Beat.Stage[stage.id] or {}
	local len = #self.plan.stages
	local v2 = if len > 1 then (p - 1) / (len - 1) elseif v.Signature then 1 else 0.3
	local signature = v.Signature == true

	self:_sfx("bBolt", { vol = v2 * 0.2 + 0.32, speed = 1.12 - v2 * 0.22 })
	self:_sfx("bThunder", { vol = v2 * 0.7 + 1.05, speed = 1.12 - v2 * 0.24, maxLen = v2 * 1.5 + 0.9 })
	task.delay(0.09, function()
		if not self.dead then
			self:_sfx("bChime", { speed = semi(list[math.min(p, #list)]), vol = 1.7 })
		end
	end)
	if signature then self:_sfx("bBoom", { vol = 1.2 }) end

	local scale = MutationConfig.GetSize(stage.id).Scale
	self.grow = { from = self.f, to = scale, t0 = self.t, dur = if signature then 0.55 else p * 0.04 + 0.32 }

	local currentCamera = Workspace.CurrentCamera
	local product = self.H0 * scale
	if self.bolts then
		local count = math.min(stage2.Bolts or 1, if self.lite then 1 else 2)
		for i = 1, count do
			local point = self:_point(0.85 - (i - 1) * 0.12)
			local v3 = currentCamera.CFrame.Position - point
			v3 = Vector3.new(v3.X, 0, v3.Z)
			local unit = if v3.Magnitude > 0.5 then v3.Unit else Vector3.zAxis
			local product2 = (i % 2 == 1 and 1 or -1) * (i * 0.15 + 0.3)
			local p0 = point
				+ Vector3.yAxis * (product * 1.4 + 40)
				+ currentCamera.CFrame.RightVector * (product * product2)
				+ unit * (product * 0.2)
			strike(
				self.bolts,
				self.t + (i - 1) * 0.03,
				(signature or p >= 3) and "big" or "mid",
				p0,
				point + unit * (self.R0 * self.f * 0.5),
				0.5,
				stage2.Light or white
			)
		end
	end
	local t = self.t
	local light = stage2.Light or white
	self.hitT = t
	self.hitCol = light
	DivineFx.flash(ctx.gui, stage2.Light or white, if self.reduced then 0.1 else 0.28, 0.16, 38)
	if ctx.reveal then
		local clamped = math.max(ctx.reveal:K(), 0.05)
		local product2 = self.R0 * scale
		pcall(ctx.reveal._fx, ctx.reveal, {
			fx = "ring",
			color = stage2.Color or white,
			radius = (product2 * 2.2 + 1) / clamped,
			width = 0.5,
			dur = 0.55,
		})
		pcall(ctx.reveal._fx, ctx.reveal, {
			fx = "dust",
			color = Color3.fromRGB(226, 216, 192),
			count = if self.lite then 8 else 14,
			radius = (product2 * 1.1 + 0.6) / clamped,
			size = 1.4,
		})
	end
	self:_shake(v2 * 0.01 + 0.012, p * 0.05 + 0.3)
	self.zoomT, self.zoomA = self.t, v2 * 0.08 + 0.16
	if self.ui then
		pcall(self.ui.ChipPulse, self.ui)
		if signature then pcall(self.ui.Confetti, self.ui, if self.lite then 24 else 50, "top") end

		local size = MutationConfig.GetSize(stage.id)
		local to = self.odds.reach[stage.id]
		local from = if p > 1 then self.odds.reach[self.plan.stages[p - 1].id] else 1
		local lastTime = 0
		local v3 = if p < len then self.plan.stages[p + 1].at - self.t - 0.08 elseif v.Signature then 1 else 0.75
		pcall(self.ui.Callout, self.ui, {
			word = stage2.Callout or stage2.Label, tag = (stage2.Label or stage.id) .. "  ×" .. tostring(size.Scale),
			colors = { white, stage2.Light or white }, stroke = stage2.Deep, rainbow = stage2.Rainbow, i = p, reduced = self.reduced,
			size = p * 4 + 44, from = from or 1, to = to, countDur = 0.3, y = self:_calloutY(), hold = debugHold(math.max(0.3, v3)),
			onTick = function(dt)
				local now = os.clock()
				if now - lastTime < 0.06 then return end
				lastTime = now
				self:_sfx("bTick", { speed = semi(list[math.min(p, #list)] + math.floor(dt * 5)), vol = 0.4 })
			end,
		})
	end
end

function MutationBeats:_stages()
	if self.v2 then return self:_stages2() end
	local t = self.t
	local smoothed, currentWhite = 0, white
	for i, stage in ipairs(self.plan.stages) do
		local stage2 = AwakeningConfig.Stages[stage.id] or {}
		local at = stage.at

		local speed = (MutationBeats.Bank.bGrow.speed or 1) * (1 + 0.05 * (i - 1))
		self:_once(
			"grow" .. i,
			at - math.min(stage.lead + 0.55, MutationBeats.Bank.bGrow.peak / speed) <= t and at > t,
			function()
				self:_sfx("bGrow", { lead = at - t, speed = speed, vol = 0.7 + 0.08 * i })
			end
		)
		if t >= at - stage.lead and t < at then
			smoothed = smooth(seg(t, at - stage.lead, at))
			currentWhite = stage2.Color or white
		end
		self:_once("hit" .. i, at <= t, function() self:_strike(i, stage) end)
	end

	local grow = self.grow
	if grow.to ~= grow.from or self.f ~= grow.to then
		local ratio = (t - grow.t0) / grow.dur
		local v

		if ratio >= 1 then
			v = grow.to
		else
			local from = grow.from
			local difference = grow.to - grow.from
			local value = ratio
			value = math.clamp(value, 0, 1)

			local v2 = value - 1
			v = from + difference * (v2 * 2.3612640000000003 * v2 * v2 + 1 + v2 * 1.3612640000000003 * v2)
		end

		self:_setScale(v)
	end

	if self.hl and self.sil and not self.charging then
		local v = if self.hitT then math.exp(-(t - self.hitT) * 5) else 0
		local v2 = math.sin(t * (smoothed * 16 + 10)) * 0.5 + 0.5
		self.hl.FillTransparency = 0
		self.hl.FillColor = color3:Lerp(self.hitCol or white, v * 0.85)
		self.hl.OutlineColor = self.sil.out:Lerp(currentWhite, math.max(smoothed, v)):Lerp(white, smoothed * 0.5 * v2)
		self.hl.OutlineTransparency = self.sil.outT * (1 - math.max(smoothed, v))
	elseif self.hl and not self.charging then
		local v = if self.hitT then math.exp(-(t - self.hitT) * 7) else 0
		local v2 = math.sin(t * (smoothed * 16 + 10)) * 0.5 + 0.5
		self.hl.OutlineColor = currentWhite:Lerp(white, smoothed * v2)
		self.hl.OutlineTransparency = 1 - math.max(smoothed * 0.85, v * 0.9)
		self.hl.FillColor = self.hitCol or white
		self.hl.FillTransparency = 1 - math.max(smoothed * 0.35 * v2, v * 0.75)
	end
end

local function hue(p: number, saturation: number): Color3
	return Color3.fromHSV((p % 1 + 1) % 1, saturation, 1)
end

function MutationBeats:_chargeColor(fx: string, p: number, alpha: number)
	local vdef = self.vdef
	if fx == "holo" then
		return hue(p * 0.9, 0.22), hue(p * 0.9 + 0.5, 0.35)
	elseif fx == "rainbow" then
		return hue(p * 1.8, 0.8), hue(p * 1.8 + 0.33, 0.9)
	elseif fx == "void" then
		return Color3.fromRGB(36, 0, 70):Lerp(Color3.fromRGB(10, 0, 24), alpha), vdef.Glow
	elseif fx == "cosmic" then
		return Color3.fromRGB(30, 8, 70):Lerp(Color3.fromRGB(6, 2, 18), alpha), hue(p * 0.6 + 0.55, 0.45)
	end

	return vdef.Glow, vdef.Colors and vdef.Colors[1] or white
end

function MutationBeats:_startCharge()
	if self.v2 then return self:_startCharge2() end
	local ctx, vdef = self.ctx, self.vdef
	self.charging = true
	if AwakeningConfig.Beat.Visual[self.m.Visual] then
	end

	local fx = vdef.Fx or "gold"
	local revealAt = self.plan.revealAt

	local _ = ({ gold = 1.15, holo = 1.1, void = 0.92, rainbow = 1.05, cosmic = 1 })[fx]

	if fx == "void" or fx == "cosmic" then
		self:_sfx("bSurge", { vol = if fx == "void" then 0.32 else 0.28 })
	end

	local box, vector = self:_box()
	local chargeR = math.max(vector.X, vector.Y, vector.Z) * 0.75 + 1
	local chargeHost = DivineFx.part(ctx.folder, {
		Name = "MutationCharge",
		Transparency = 1,
		Size = Vector3.one * (chargeR * 2),
		CFrame = CFrame.new(box.Position),
	})
	local chargeColor, v = self:_chargeColor(fx, 0, 0)
	local chargeE = DivineFx.emitter(chargeHost, {
		Texture = DivineFx.SPARK, LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(v, chargeColor),
		Size = DivineFx.nseq({ 0, 0, 0.2, math.clamp(chargeR * 0.07, 0.25, 6), 1, 0 }), Transparency = DivineFx.nseq({
			0, 0.2, 1, 0.9,
		}),
		Lifetime = NumberRange.new(0.5, 0.65), Speed = NumberRange.new(-chargeR * 1.6, -chargeR * 1.3),
		Shape = Enum.ParticleEmitterShape.Sphere, ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, Rotation = NumberRange.new(0, 360),
	})
	self.chargeHost = chargeHost
	self.chargeE = chargeE
	self.chargeR = chargeR
	self.chargeT0 = self.t
	self.chargeLen = math.max(0.1, revealAt - self.t)
	if fx == "cosmic" then
		local mutationGrade = Instance.new("ColorCorrectionEffect")
		mutationGrade.Name = "MutationGrade"
		mutationGrade.Parent = Workspace.CurrentCamera
		self.grade = mutationGrade
	end
end

function MutationBeats:_chargeStep()
	if self.v2 then return self:_chargeStep2() end
	if not self.charging or self.revealed then return end
	local vdef = self.vdef
	local fx = vdef.Fx or "gold"
	local clamped = math.clamp((self.t - self.chargeT0) / self.chargeLen, 0, 1)
	local v = AwakeningConfig.Beat.Visual[self.m.Visual] or {}
	local breath = v.Breath or 0
	local flag = self.t >= self.plan.revealAt - breath
	local fillColor, v2 = self:_chargeColor(fx, self.t, clamped)
	if self.chargeE then
		self.chargeE.Rate = if flag then 0 else (self.lite and 30 or 70) * (clamped * 0.6 + 0.4)
		if fx == "holo" or fx == "rainbow" then
			self.chargeE.Color = ColorSequence.new(v2, fillColor)
		end
		if self.chargeHost then
			local box = self:_box()
			self.chargeHost.CFrame = CFrame.new(box.Position)
		end
	end
	if self.hl and self.sil then
		local v3 = math.sin(self.t * (clamped * 20 + 8)) * 0.5 + 0.5

		self.hl.FillTransparency = 0
		self.hl.FillColor = color3:Lerp(
			fillColor,
			((fx == "void" or fx == "cosmic") and 0.7 or 0.4) * smooth(clamped) * (v3 * 0.4 + 0.6)
		)
		self.hl.OutlineColor = v2:Lerp(white, v3 * 0.4)
		self.hl.OutlineTransparency = 0
	elseif self.hl then
		local v3 = math.sin(self.t * (clamped * 20 + 8)) * 0.5 + 0.5
		self.hl.FillColor = fillColor
		self.hl.OutlineColor = v2:Lerp(white, v3 * 0.4)
		local v4 = if fx == "void" or fx == "cosmic" then 0.92 else 0.7
		self.hl.FillTransparency = 1 - v4 * smooth(clamped)
		self.hl.OutlineTransparency = 1 - (v3 * 0.5 + 0.5) * smooth(math.min(1, clamped * 2))
	end

	if fx == "void" and self.bolts then
		for i, v3 in ipairs({ 0.18, 0.45, 0.7 }) do
			self:_once("arc" .. i, v3 <= clamped, function()
				local currentCamera = Workspace.CurrentCamera
				local box, vector = self:_box()
				local offset = currentCamera.CFrame.Position - box.Position
				offset = Vector3.new(offset.X, 0, offset.Z)
				local unit = if offset.Magnitude > 0.5 then offset.Unit else Vector3.zAxis
				local product = currentCamera.CFrame.RightVector * (i % 2 == 1 and 1 or -1)
				local v = math.max(vector.X, vector.Z) * 0.5
				local position = box.Position
					+ product * (v * 1.6)
					+ Vector3.yAxis * (vector.Y * (0.15 + 0.2 * i))
					+ unit * (v * 0.4)
				local position2 = box.Position + unit * (v * 0.5) + Vector3.yAxis * (vector.Y * 0.05 * i)
				strike(self.bolts, self.t, "small", position, position2, 0.3, vdef.Glow)
				self:_sfx("bArc", { speed = 0.8 + 0.15 * i, vol = 0.2 + 0.04 * i })
			end)
		end
	end

	if fx == "cosmic" then
		if self.grade then
			local smoothed = smooth(clamped)
			self.grade.Brightness = -0.22 * smoothed
			self.grade.Contrast = 0.12 * smoothed
			self.grade.Saturation = -0.35 * smoothed
			self.grade.TintColor = white:Lerp(Color3.fromRGB(196, 184, 255), smoothed)
		end
		if self.ui then
			local screen = self:_screen(self:_point(0.55))
			pcall(self.ui.Compress, self.ui, screen, if self.reduced then 0 else smooth(clamped) * 0.85)
		end
	end
end

function MutationBeats:_applySurface()
	if self.surfaceTried then return end
	self.surfaceTried = true
	local ctx = self.ctx
	local model, visual = ctx.model, self.m.Visual
	task.spawn(function()
		local success, result = pcall(VisualMutation.Apply, model, self.h.PetId, visual)
		if success and result and not self.dead and model.Parent then
			pcall(VisualMutation.SetHero, model, self.h.PetId, true)
		end
	end)
end

function MutationBeats:_reveal()
	if self.v2 then return self:_reveal2() end
	local ctx, vdef = self.ctx, self.vdef
	local fx = vdef.Fx or "gold"
	self.revealed = true
	self.revealT = self.t
	self:_applySurface()
	if self.chargeE then self.chargeE.Rate = 0 end

	if fx == "gold" then
		self:_sfx("bChime", { speed = semi(7), vol = 1.6 })
		task.delay(0.08, function()
			if not self.dead then
				self:_sfx("bChime", { speed = semi(12), vol = 1.3 })
			end
		end)
		self:_sfx("bZing", { speed = 1.35, vol = 0.32 })
	elseif fx == "holo" then
		self:_sfx("bZing", { speed = 1, vol = 0.5 })
		self:_sfx("bChime", { speed = semi(12), vol = 1.3 })
	elseif fx == "void" then
		self:_sfx("bWhomp", { vol = 0.8 })
		self:_sfx("bDeep", { vol = 0.55 })
		task.delay(0.1, function()
			if not self.dead then self:_sfx("bChime", { speed = 0.7491535384383408, vol = 1.1 }) end
		end)
	elseif fx == "rainbow" then
		self:_sfx("bBoom", { vol = 1.1 })
		for i, v in ipairs({ 0, 4, 7, 12 }) do
			task.delay(0.07 * (i - 1), function()
				if not self.dead then
					self:_sfx("bChime", { speed = semi(v), vol = 1.4 })
				end
			end)
		end
	else
		self:_sfx("bBoom", { vol = 2 })
		self:_sfx("bGong")
		self:_sfx("bChime", { speed = semi(12), vol = 1.5 })
	end

	if self.hl and self.sil then
		self.hl.FillColor, self.hl.FillTransparency = vdef.Glow, 0
		self.hl.OutlineColor, self.hl.OutlineTransparency = vdef.Glow, 0
	elseif self.hl then
		self.hl.FillColor, self.hl.OutlineColor = white, vdef.Glow
		self.hl.FillTransparency, self.hl.OutlineTransparency = 0.05, 0
		DivineFx.tween(self.hl, 0.7, { FillTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		DivineFx.tween(self.hl, 1.4, { OutlineTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	local box, vector = self:_box()
	local v = math.max(vector.X, vector.Y, vector.Z) * 0.5
	local colors = vdef.Colors or { white }
	local colorSequenceKeypoints = {}
	for i, color in ipairs(colors) do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new((i - 1) / math.max(#colors - 1, 1), color))
	end
	if #colorSequenceKeypoints == 1 then
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(1, colors[1]))
	end
	DivineFx.burst(
		ctx.folder,
		CFrame.new(box.Position),
		Vector3.one * math.max(v * 0.6, 1),
		if self.lite then 24 elseif fx == "cosmic" or fx == "rainbow" then 70 else 45,
		{
			Texture = DivineFx.SPARK, LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(colorSequenceKeypoints),
			Size = DivineFx.nseq({ 0, 0, 0.15, math.clamp(v * 0.12, 0.4, 9), 1, 0 }), Transparency = DivineFx.nseq({
				0, 0, 0.7, 0.3, 1, 1,
			}),
			Lifetime = NumberRange.new(0.7, 1.2), Speed = NumberRange.new(v * 1.2, v * 2.6), Drag = 3,
			SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(0, 360),
		},
		1.6
	)
	if ctx.reveal then
		local clamped = math.max(ctx.reveal:K(), 0.05)
		pcall(ctx.reveal._fx, ctx.reveal, {
			fx = "ring",
			color = vdef.Glow,
			radius = (v * 2.6 + 1) / clamped,
			width = 0.5,
			dur = 0.65,
		})
	end
	DivineFx.flash(
		ctx.gui,
		if fx == "void" then Color3.fromRGB(150, 90, 255) else vdef.Glow:Lerp(white, 0.5),
		if self.reduced then 0.12 elseif fx == "cosmic" then 0.45 else 0.3,
		0.22,
		38
	)
	self:_shake(if fx == "cosmic" or fx == "void" then 0.02 else 0.01, 0.4)
	if self.ui then
		local screen = self:_screen(box.Position)
		if screen then
			pcall(self.ui.Ring, self.ui, screen, vdef.Glow, Workspace.CurrentCamera.ViewportSize.Y * 0.9, 0.55, 10)
		end
		if fx == "cosmic" then pcall(self.ui.EndCompress, self.ui) end

		if fx == "rainbow" or fx == "cosmic" then
			task.delay(0.05, function()
				if not self.dead and self.ui then
					pcall(self.ui.Confetti, self.ui, if self.lite then 40 else 90, "top")
				end
			end)
		end
		local v2 = AwakeningConfig.Beat.Visual[self.m.Visual] or {}
		local lastTime = 0
		pcall(self.ui.Callout, self.ui, {
			word = vdef.Callout or vdef.Label, tag = (vdef.Label or self.m.Visual) .. " MUTATION",
			colors = { colors[1], colors[#colors] }, stroke = vdef.Deep, rainbow = vdef.Rainbow == true, i = 6, reduced = self.reduced,
			size = if fx == "cosmic" then 64 else 56, from = 1, to = self.odds.visual, countDur = 0.45, y = self:_calloutY(),
			hold = debugHold((v2.Hold or 0.7) * (if self.compact then AwakeningConfig.Beat.Compact else 1) + 0.25),
			onTick = function(dt)
				local now = os.clock()
				if now - lastTime < 0.06 then return end
				lastTime = now
				self:_sfx("bTick", { speed = semi(math.floor(dt * 9)), vol = 0.42 })
			end,
		})
	end
end

function MutationBeats:_visual()
	if not self.vdef or not self.plan.chargeAt then return end
	self:_once("charge", self.t >= self.plan.chargeAt, function() self:_startCharge() end)
	self:_chargeStep()
	self:_once("reveal", self.t >= self.plan.revealAt, function() self:_reveal() end)

	if self.v2 then
		if self.sil and self.hl and self.revealT and not self.finished then
			local difference = self.t - self.revealT
			local outlineColor = if self.ctx.fusionColors then self.ctx.fusionColors[1] else self.vdef.Glow
			if difference < 0.06 then
				self.hl.FillColor, self.hl.FillTransparency = outlineColor:Lerp(white, 0.65), 0
				local hl, hl2 = self.hl, self.hl
				hl.OutlineColor = outlineColor
				hl2.OutlineTransparency = 0
			else
				local v = math.exp(-(difference - 0.06) * 6)
				self.hl.FillTransparency = 0
				self.hl.FillColor = color3:Lerp(outlineColor, v * 0.55)
				self.hl.OutlineColor = self.sil.out:Lerp(outlineColor, math.max(v, 0.45))
				self.hl.OutlineTransparency = 0
			end
		end
	elseif self.sil and self.hl and self.revealT and not self.finished then
		local difference = self.t - self.revealT
		local v = math.exp(-difference * 3.5)
		local glow = self.vdef.Glow
		if self.vdef.Fx == "holo" or self.vdef.Fx == "rainbow" then
			glow = hue(self.t * (self.vdef.Fx == "rainbow" and 1.8 or 0.9), 0.6)
		end
		self.hl.FillTransparency = 0
		self.hl.FillColor = color3:Lerp(glow, v * 0.9)
		self.hl.OutlineColor = self.sil.out:Lerp(glow, math.max(v, 0.5))
		self.hl.OutlineTransparency = 0
	end

	if self.grade and self.revealT then
		local difference = self.t - self.revealT
		local alpha = math.exp(-difference * 3)
		self.grade.Brightness = alpha * 0.12
		self.grade.Contrast = alpha * 0.06
		self.grade.Saturation = alpha * 0.2
		self.grade.TintColor = white:Lerp(Color3.fromRGB(220, 210, 255), alpha)
		if difference > 1.6 then
			self.grade:Destroy()
			self.grade = nil
		end
	end
end

local color4 = Color3.fromRGB(236, 226, 204)
local NS = StrikeFx.NS
local Aim = StrikeFx.Aim
local Tex = StrikeFx.Tex

local function flatUnit(offset: Vector3, vector3: Vector3)
	offset = Vector3.new(offset.X, 0, offset.Z)
	return if offset.Magnitude > 0.05 then offset.Unit else vector3
end

local function dust2(color: Color3, p: number, data)
	return {
		Texture = Tex.DustPuff, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Color = ColorSequence.new(color), LightInfluence = data.li or 0.7, LightEmission = 0, Brightness = 1.1,
		Size = NS({ { 0, data.s0 * p }, { 0.35, data.s1 * p * 0.85 }, { 1, data.s1 * p } }),
		Transparency = NS({ { 0, data.t0 or 0.35 }, { 0.12, data.tm or 0.15 }, { 0.6, 0.5 }, { 1, 1 } }),
		Lifetime = NumberRange.new(data.l0, data.l1), Speed = NumberRange.new(data.v0, data.v1),
		SpreadAngle = Vector2.new(data.spread or 14, data.spread or 14), Drag = data.drag or 4,
		Acceleration = data.acc or Vector3.new(0, p * 0.6, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-35, 35), TimeScale = 0.9,
		ZOffset = data.z or 0,
	}
end

local result

function MutationBeats:_oddsOn(): boolean
	local combined = tonumber(self.odds and self.odds.combined)
	return self.ui ~= nil and combined ~= nil and combined >= 2
end
function MutationBeats:_odds2()
	if not self:_oddsOn() or self.skippedOdds then return end
	local oc = self.oc
	if not oc then
		local combined = tonumber(self.odds.combined)
		local stage = self.plan.stages[1]
		local start = math.max(0, (if stage then stage.at else self.plan.chargeAt or 0.6) - 0.7)
		local revealAt = self.plan.revealAt or self.plan.total - (AwakeningConfig.Beat2.End or 0.4)
		oc = {
			start = start, R = math.max(revealAt, start + 0.8), V = combined, shown = -1, done = false,
			p = math.clamp(math.log10(combined) * 0.25 + 1.2, 1.3, 3.4),
		}
		self.oc = oc
	end
	if oc.done or self.t < oc.start then return end
	local ui = self.ui
	if not ui.tag then
		pcall(ui.SizeTag, ui, {
			label = "",
			oddsExternal = true,
			reduced = self.reduced,
			colors = { white },
			stroke = color,
		})
	end
	local clamped = math.clamp((self.t - oc.start) / (oc.R - oc.start), 0, 1)
	if clamped >= 1 then
		oc.done = true
		pcall(ui.TagOdds, ui, AwakeningConfig.OneIn(oc.V), true)
		self:_countTick(1, true)
		return
	end
	local shown = math.max(1, math.floor(math.min(oc.V ^ clamped ^ oc.p, oc.V)))
	if shown ~= oc.shown then
		oc.shown = shown
		local text
		if shown < 1_000_000_000_000 then
			text = "1 IN " .. AwakeningConfig.Commas(shown)
		else
			text = "1 IN " .. NumberFormatM().Abbreviate(shown)
		end
		pcall(ui.TagOdds, ui, text, false)
		self:_countTick(clamped)
	end
end

function MutationBeats:_countTick(p: number, flag: boolean?)
	if result == nil then
		local success, result2 = pcall(function()
			return require(script.Parent.Parent:WaitForChild("RarityReveal"))
		end)
		result = if success then result2 else false
	end
	if not result then return end
	local now = os.clock()
	if not flag and now - (self.lastCountTick or 0) < 0.028 then return end
	self.lastCountTick = now
	if flag then
		pcall(result.Sfx, "CineTick", 0.5, 1.75)
	else
		pcall(result.Sfx, "CineTick", p * 0.14 + 0.26, p * 0.75 + 0.9)
	end
end

function MutationBeats:_after(p: number, fn)
	table.insert(self.timed, { at = self.t + p, fn = fn })
end

function MutationBeats:_feet(): Vector3
	local box, v = self:_box()
	return Vector3.new(box.Position.X, box.Position.Y - v.Y / 2, box.Position.Z)
end

function MutationBeats:_build2()
	local ctx = self.ctx
	self.fx2 = StrikeFx.new(ctx.folder)

	local lightPart = DivineFx.part(ctx.folder, {
		Name = "AwakenLight",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(self:_point(0.6)),
	})
	local pointLight = Instance.new("PointLight")
	pointLight.Brightness = 0
	pointLight.Range = 16
	pointLight.Shadows = false
	pointLight.Parent = lightPart
	self.lightPart = lightPart
	self.light = pointLight
	self.lightT = -100
	self.lightPeak = 0

	local anticHost = DivineFx.part(ctx.folder, {
		Name = "AwakenCrackle",
		Transparency = 1,
		Size = Vector3.one,
		CFrame = CFrame.new(self:_point(0.5)),
	})
	self.anticHost = anticHost
	self.anticE = DivineFx.emitter(anticHost, {
		Texture = Tex.Glint, LightEmission = 1, LightInfluence = 0, Brightness = 3, Color = ColorSequence.new(white),
		Size = NS({ { 0, 0.1 }, { 0.4, 0.55 }, { 1, 0.05 } }), Transparency = NS({ { 0, 0 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.07, 0.13), Speed = NumberRange.new(0.2, 1.2), Rotation = NumberRange.new(-20, 20),
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		ZOffset = 1,
	})
	self.dustCol = color4
	pcall(function()
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		local filterDescendantsInstances = { ctx.model, ctx.folder }
		for _, player in ipairs(Players:GetPlayers()) do
			if player.Character then table.insert(filterDescendantsInstances, player.Character) end
		end
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances
		local raycastResult = Workspace:Raycast(
			self:_feet() + Vector3.new(0, 3, 0),
			-Vector3.new(0, 30, 0),
			raycastParams
		)
		if raycastResult and raycastResult.Instance then
			self.dustCol = raycastResult.Instance.Color:Lerp(color4, 0.8)
		end
	end)
end

function MutationBeats:_camOffset2(vector3: Vector3?)
	if self.reduced then return Vector3.zero end
	local sum = Vector3.zero
	if self.shakeT then
		local elapsed = os.clock() - self.shakeT
		if elapsed < self.shakeDur then
			local product = self.shakeAmp * (1 - elapsed / self.shakeDur) * self.H0 * self.f
			sum += Vector3.new(
				math.sin(elapsed * 63) * product,
				math.sin(elapsed * 71 + 1.3) * product * 0.5,
				math.sin(elapsed * 57 + 2.1) * product
			)
		end
	end
	if self.dipT then
		local difference = self.t - self.dipT
		if difference > 0 and difference < 1.2 then
			sum -= Vector3.yAxis * (self.dipA * (difference / 0.075) * math.exp(1 - difference / 0.075))
		end
	end
	if self.low > 0.002 then
		local v = self.H0 * self.f * 0.07 * self.low
		if vector3 then v = math.min(v, math.max(0, vector3.Y - (self:_feet().Y + 1.2))) end
		sum -= Vector3.yAxis * v
	end
	return sum
end

function MutationBeats:_strike2(p: number, stage)
	local ctx = self.ctx
	local stage2 = AwakeningConfig.Stages[stage.id] or {}
	local v = AwakeningConfig.Beat2.Stage[stage.id] or {}
	local order = MutationConfig.GetSize(stage.id).Order
	local clamped = math.clamp((order - 2) / 4, 0, 1)
	local signature = v.Signature == true
	local color = stage2.Color or white
	local light = stage2.Light or white
	local deep = stage2.Deep or color3
	self.stageW = clamped

	self:_sfx("bBolt", { vol = clamped * 0.2 + 0.32, speed = 1.12 - clamped * 0.22 })
	self:_sfx("bThunder", { vol = clamped * 0.7 + 1.05, speed = 1.12 - clamped * 0.24, maxLen = clamped * 1.5 + 0.9 })
	task.delay(0.09, function()
		if not self.dead then
			self:_sfx("bChime", { speed = semi(list[math.min(p, #list)]), vol = 1.7 })
		end
	end)
	if signature then self:_sfx("bBoom", { vol = 1.2 }) end

	local currentCamera = Workspace.CurrentCamera
	local box, vector = self:_box()
	local scale = MutationConfig.GetSize(stage.id).Scale
	local product = self.H0 * scale
	local product2 = self.R0 * scale
	local feet = self:_feet()
	local flatUnit2 = flatUnit(currentCamera.CFrame.Position - box.Position, Vector3.zAxis)
	local rightVector = currentCamera.CFrame.RightVector
	local sign = if p % 2 == 0 then -1 else 1
	local v2 = self:_point(0.92) + flatUnit2 * (math.max(vector.X, vector.Z) * 0.18)

	local difference = v2
		+ Vector3.yAxis * (product * 0.95 + 24)
		+ rightVector * ((product * 1.1 + 22) * sign)
		- flatUnit2 * (product * 0.3)

	local success, result = pcall(function(): RaycastResult?
		if ctx.noRay then return nil end
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		raycastParams.FilterDescendantsInstances = { ctx.model }
		local origin = self:_point(0.86)
			+ flatUnit2 * (math.max(vector.X, vector.Z) * 2 + 4)
			+ Vector3.yAxis * vector.Y * 0.25
		return Workspace:Raycast(origin, (self:_point(0.86) - origin) * 1.5, raycastParams)
	end)
	if success and result then v2 = result.Position end

	local grounds = {}
	local count = math.min(math.floor(clamped * 3 + 0.5), if self.lite then 1 else 3)
	for i = 1, count do
		local v3 = if i % 2 == 1 then -sign else sign
		local ground = feet
			+ rightVector * (product2 * (i * 0.3 + 1.15) * v3)
			+ flatUnit2 * (product2 * (i * 0.25 + 0.2))
		table.insert(grounds, ground)
		self.fx2:groundPuffs(ground, 0.25 * product2, 4, self.dustCol, math.clamp(product2 * 0.35, 0.6, 8), {
			s0 = 0.5,
			s1 = 1.6,
			v0 = 3,
			v1 = 6,
			l0 = 0.6,
			l1 = 0.9,
			delay = i * 0.02,
		})
	end

	pcall(ThunderBolt.Strike, ctx.folder, difference, v2, {
		color = light,
		core = white:Lerp(light, 0.12),
		w = clamped,
		lite = self.lite,
		grounds = grounds,
		dur = clamped * 0.08 + 0.25,
	})
	if clamped >= 0.74 and not self.lite then
		local difference2 = v2
			+ Vector3.yAxis * (product * 1.4 + 40)
			- rightVector * (product * 0.45 * sign)
			- flatUnit2 * (product * 0.2)
		task.delay(0.05, function()
			if not self.dead then
				pcall(ThunderBolt.Strike, ctx.folder, difference2, v2 + Vector3.yAxis * vector.Y * 0.04, {
					color = light,
					w = clamped * 0.7,
					lite = false,
				})
			end
		end)
	end

	self.hitT = self.t
	self.hitCol = light
	self.hitStage = color
	self.lightPart.CFrame = CFrame.new(v2 + flatUnit2 * 2)
	self.light.Color = light
	self.light.Range = math.clamp(product * 2.2 + 14, 16, 60)
	self.lightT, self.lightPeak = self.t, clamped * 4 + 3
	self.fx2:emit(CFrame.new(v2 + flatUnit2 * 0.3), {
		Texture = Tex.Glint, LightEmission = 1, LightInfluence = 0, Brightness = 7, Color = ColorSequence.new(light:Lerp(white, 0.6)),
		Size = NS({
			{ 0, 0.8 * product2 * 0.4 },
			{ 0.3, (clamped * 1.2 + 1.6) * product2 * 0.5 },
			{ 1, 0.3 * product2 },
		}),
		Transparency = NS({ { 0, 0 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.08), Speed = NumberRange.new(0.001), Rotation = NumberRange.new(-10, 10),
		ZOffset = 3,
	}, 1)
	if self.ui then pcall(self.ui.EdgeTint, self.ui, color, clamped * 0.12 + 0.16, 0.35) end

	local dur = if signature then 0.42 else 0.2 + 0.035 * (order - 2)
	self.grow = { from = self.f, to = scale, t0 = self.t + 0.04, dur = dur, k = if signature then 0.35 else 0.22 }

	local product3 = math.clamp(product2 * 0.8, 0.9, 20) * (clamped * 0.4 + 0.85)
	local dustCol = self.dustCol
	self.fx2:groundPuffs(feet, product2 * 0.75, math.floor(clamped * 5) + 7, dustCol, product3 * 0.8, {
		s0 = 0.5,
		s1 = 1.9,
		v0 = clamped * 4 + 5,
		v1 = clamped * 6 + 9,
		l0 = 0.7,
		l1 = clamped * 0.3 + 1.05,
		drag = 4.5,
		tm = 0.22,
	})
	self:_after(0.04 + dur * 0.55, function()
		local feet = self:_feet()
		local product = self.R0 * self.f

		self.fx2:groundPuffs(feet, product * 0.95, math.floor(clamped * 7) + 9, dustCol, product3, {
			s0 = 1,
			s1 = clamped * 1.2 + 3,
			v0 = (clamped * 2 + 3.5) * math.sqrt(product3),
			v1 = (clamped * 4 + 6.5) * math.sqrt(product3),
			l0 = 1,
			l1 = clamped * 0.5 + 1.5,
			drag = 3.2,
			tm = 0.12,
		})

		self.fx2:emit(
			Aim(feet + Vector3.new(0, 0.2, 0) * product3, Vector3.yAxis),
			dust2(dustCol:Lerp(white, 0.25), product3, {
				s0 = 0.2,
				s1 = 0.8,
				v0 = clamped * 8 + 14,
				v1 = clamped * 10 + 22,
				l0 = 0.35,
				l1 = 0.55,
				spread = 82,
				drag = 7,
				t0 = 0.25,
				tm = 0.12,
				acc = Vector3.zero,
			}),
			math.floor(clamped * 8) + 10
		)

		self.fx2:emit(Aim(feet + Vector3.new(0, 0.2, 0), Vector3.yAxis), {
			Texture = Tex.Chips, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Random,
			Color = ColorSequence.new(dustCol:Lerp(Color3.new(0.35, 0.32, 0.28), 0.5)), LightInfluence = 1,
			Size = NS({ { 0, product3 * 0.22 }, { 1, product3 * 0.16 } }), Transparency = NS({
				{ 0, 0 },
				{ 0.8, 0 },
				{ 1, 1 },
			}),
			Lifetime = NumberRange.new(0.55, 0.85), Speed = NumberRange.new(clamped * 4 + 8, clamped * 8 + 14), SpreadAngle = Vector2.new(70, 70),
			Drag = 1, Acceleration = Vector3.new(0, -48, 0),
			Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-400, 400),
		}, math.floor(clamped * 9) + 5)

		self.fx2:emit(Aim(feet + Vector3.new(0, 0.12, 0), Vector3.yAxis), {
			Texture = Tex.Ring, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
			Orientation = Enum.ParticleOrientation.VelocityPerpendicular, LightEmission = 0.2, LightInfluence = 0.55, Brightness = 1.5,
			Color = ColorSequence.new(dustCol:Lerp(white, 0.4)), Size = NS({
				{ 0, product * (clamped * 1.2 + 3.2) },
				{ 1, product * (clamped * 1.6 + 3.8) },
			}),
			Transparency = NS({ { 0, 0.25 }, { 1, 0.8 } }), Lifetime = NumberRange.new(clamped * 0.15 + 0.5), Speed = NumberRange.new(0.001),
			Rotation = NumberRange.new(0, 360),
		}, 1)

		self.fx2:emit(Aim(feet + Vector3.yAxis * product * 0.3, Vector3.yAxis), {
			Texture = Tex.DustSoft, Color = ColorSequence.new(dustCol), LightInfluence = 0.8, LightEmission = 0,
			Size = NS({ { 0, product * 1.2 }, { 1, product * (clamped * 1.2 + 2.6) } }), Transparency = NS({
				{ 0, 1 },
				{ 0.2, 0.72 },
				{ 0.7, 0.85 },
				{ 1, 1 },
			}),
			Lifetime = NumberRange.new(1.6, 2.4), Speed = NumberRange.new(product * 0.8, product * 1.6), SpreadAngle = Vector2.new(88, 88), Drag = 1.6,
			Acceleration = Vector3.new(0, 0.3, 0),
			Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-12, 12),
		}, if self.lite then 3 else math.floor(clamped * 3) + 5)

		self.fx2:emit(CFrame.new(self:_point(0.5)), {
			Texture = Tex.Glint, LightEmission = 1, LightInfluence = 0, Brightness = 2.5, Color = ColorSequence.new(light),
			Size = NS({ { 0, 0 }, { 0.2, math.clamp(product * 0.09, 0.15, 1.4) }, { 1, 0 } }), Transparency = NS({
				{ 0, 0.1 },
				{ 1, 1 },
			}),
			Lifetime = NumberRange.new(1, 1.6), Speed = NumberRange.new(product * 0.6, product * 1.4), SpreadAngle = Vector2.new(180, 180), Drag = 2.5,
			Acceleration = Vector3.new(0, product * 0.8, 0), Rotation = NumberRange.new(-20, 20),
		}, if self.lite then 4 else math.floor(clamped * 8) + 6)

		self.dipT, self.dipA = self.t, self.H0 * self.f * (clamped * 0.025 + 0.02)
	end)
	self:_shake(clamped * 0.005 + 0.003, clamped * 0.06 + 0.22)
	self.zoomT, self.zoomA = self.t, clamped * 0.08 + 0.08
	self.lowTarget = clamped * 0.65 + 0.35

	if self.ui then
		pcall(self.ui.Banner, self.ui, {
			word = stage2.Callout or stage2.Label, colors = { white, light, color }, stroke = deep, rainbow = stage2.Rainbow,
			luck = self.luck, tier = math.clamp(order - 1, 1, 5), sparks = { white, light, color }, reduced = self.reduced, style = stage.id,
		})

		pcall(self.ui.SizeTag, self.ui, {
			label = stage2.Label or stage.id, colors = { white, light, color }, stroke = deep, odds = self.odds.reach[stage.id],
			oddsExternal = self:_oddsOn(),
			reduced = self.reduced, style = stage.id,
			onTick = function(dt) self:_countTick(dt) end,
			onFinal = function() self:_countTick(1, true) end,
		})
		if signature then pcall(self.ui.Confetti, self.ui, if self.lite then 24 else 50, "top") end
	end
end

function MutationBeats:_stages2()
	local t, dt = self.t, self.dt
	local smoothed, outlineColor, clamped = 0, white, 0
	for i, stage in ipairs(self.plan.stages) do
		local stage2 = AwakeningConfig.Stages[stage.id] or {}
		local at = stage.at

		local speed = (MutationBeats.Bank.bGrow.speed or 1) * (1 + 0.05 * (i - 1))
		self:_once(
			"grow" .. i,
			at - math.min(stage.lead + 0.55, MutationBeats.Bank.bGrow.peak / speed) <= t and at > t,
			function()
				self:_sfx("bGrow", { lead = at - t, speed = speed, vol = 0.7 + 0.08 * i })
			end
		)
		if t >= at - stage.lead and t < at then
			smoothed = smooth(seg(t, at - stage.lead, at))
			outlineColor = stage2.Light or white
			clamped = math.clamp((MutationConfig.GetSize(stage.id).Order - 2) / 4, 0, 1)
		end

		self:_once("shot" .. i, t >= at - 0.18, function()
			local item = list2[math.min(i, #list2)]
			local clamped = math.clamp((MutationConfig.GetSize(stage.id).Order - 2) / 4, 0, 1)
			local tp = item.pull + clamped * 0.06
			local drift = (item.yaw > 0 and 1 or -1) * (clamped * 3 + 3)
			self:_setShot(item.yaw, item.low, tp, 0.18, 0.24, clamped * 0.25 + 0.55, drift)
		end)
		self:_once("hit" .. i, at <= t, function() self:_strike(i, stage) end)
	end

	if self.plan.chargeAt then
		self:_once("shotCharge", t >= self.plan.chargeAt, function()
			local shotNow = self:_shotNow()
			local clamped = math.max(0.4, (self.plan.revealAt or self.plan.chargeAt + 0.8) - self.plan.chargeAt)
			self:_setShot(if shotNow >= 0 then -22 else 22, 0.6, 0, clamped, 0, clamped, 0)
		end)
	end

	self:_once("shotHero", t >= (self.plan.revealAt or self.plan.total - 0.35), function()
		local clamped = math.clamp((MutationConfig.GetSize(self.m.Size).Order - 3) / 3, 0, 1)
		self:_setShot(12 - clamped * 4, 0.72 + clamped * 0.28, -0.06 - clamped * 0.08, 0.3, 0, 0.3, 0)
	end)

	for i = #self.timed, 1, -1 do
		local entry = self.timed[i]
		if t >= entry.at then
			table.remove(self.timed, i)
			local success, result = pcall(entry.fn)
			if not success then warn("[MutationBeats] timed:", result) end
		end
	end

	local grow = self.grow
	if grow.to ~= grow.from or self.f ~= grow.to then
		local value = (t - grow.t0) / grow.dur
		if value > 0 then
			local v
			if value >= 1 then
				v = grow.to
			else
				v = grow.from + (grow.to - grow.from) * overshoot(value, grow.k or 0.25)
			end
			self:_setScale(v)
		end
	end

	if self.anticE and self.anticHost then
		local cframe, vector = self:_box()
		self.anticHost.CFrame = cframe
		self.anticHost.Size = vector * 0.85
		local v = math.max(vector.X, vector.Z) * 0.5
		if smoothed > 0 then
			self.anticE.Color = ColorSequence.new(outlineColor:Lerp(white, 0.4))
			local clamped2 = math.clamp(v * 0.12, 0.12, 1.6)
			self.anticE.Size = NS({ { 0, clamped2 * 0.2 }, { 0.4, clamped2 }, { 1, clamped2 * 0.1 } })
		end
		self.anticE.Rate = smoothed * smoothed * (clamped * 26 + 14) * (self.lite and 0.5 or 1)
	end

	if self.ui and self.ui.tag then
		local box, v = self:_box()
		local screen = self:_screen(Vector3.new(box.Position.X, box.Position.Y + v.Y * 0.5 + 0.2, box.Position.Z))
		if screen then
			pcall(self.ui.TagTrack, self.ui, screen, self.ui:BannerBottom() + 4 * (self.ctx.uiScale or 1))
		end
	end

	if self.light then
		self.light.Brightness = self.lightPeak * math.exp(-(t - self.lightT) * 9)
	end

	local lowTarget = if self.finished then 0 else self.lowTarget
	self.low += (lowTarget - self.low) * (1 - math.exp(-dt * (self.finished and 2.2 or 3)))
	self.frameK = (self.frameK or 0)
		+ ((self.finished and 0 or 1) - (self.frameK or 0)) * (1 - math.exp(-dt * (self.finished and 2.2 or 2.6)))

	if self.hl and self.sil and not self.charging then
		local v = if self.hitT then t - self.hitT else 99
		local v2 = math.sin(t * (smoothed * 24 + 14)) * 0.5 + 0.5
		if v < 0.06 then
			self.hl.FillColor, self.hl.FillTransparency = (self.hitCol or white):Lerp(white, 0.55), 0
			local hl, hl2 = self.hl, self.hl
			hl.OutlineColor = self.hitStage or self.hitCol or Color3.fromRGB(255, 190, 40)
			hl2.OutlineTransparency = 0
		else
			local alpha = if self.hitT then math.exp(-(v - 0.06) * 3.4) else 0
			self.hl.FillTransparency = 0
			self.hl.FillColor = color3:Lerp(self.hitStage or white, alpha * 0.14)
			local lerped = self.sil.out:Lerp(self.hitStage or white, alpha)
			self.hl.OutlineColor = lerped:Lerp(outlineColor, smoothed):Lerp(white, smoothed * 0.45 * v2)
			self.hl.OutlineTransparency = self.sil.outT * (1 - math.max(smoothed * (v2 * 0.4 + 0.6), alpha))
		end
	elseif self.hl and not self.sil and not self.charging then
		local v = if self.hitT then math.exp(-(t - self.hitT) * 7) else 0
		self.hl.OutlineColor = outlineColor
		self.hl.OutlineTransparency = 1 - math.max(smoothed * 0.85, v * 0.9)
		self.hl.FillColor = self.hitCol or white
		self.hl.FillTransparency = 1 - v * 0.75
	end
end

function MutationBeats:_streamCol(fx: string, p: number, _: number)
	local vdef = self.vdef
	local fusionColors = self.ctx.fusionColors
	if fusionColors then
		local fusionColor = fusionColors[(p - 1) % #fusionColors + 1]
		return fusionColor:Lerp(white, 0.6), fusionColor
	end
	local colors = vdef.Colors or { vdef.Glow }
	if fx == "rainbow" or fx == "holo" or fx == "cosmic" then
		local color = colors[(p - 1) % #colors + 1]
		return color:Lerp(white, 0.55), color
	elseif fx == "void" then
		return Color3.fromRGB(226, 200, 255), vdef.Glow
	end
	return Color3.fromRGB(255, 248, 220), vdef.Glow
end

function MutationBeats:_startCharge2()
	local ctx, vdef = self.ctx, self.vdef
	self.charging = true
	local fx = vdef.Fx or "gold"
	local v = AwakeningConfig.Beat2.Visual[self.m.Visual] or {}
	local revealAt = self.plan.revealAt
	local difference = revealAt - (v.Breath or 0)

	local _ = ({ gold = 1.15, holo = 1.1, void = 0.92, rainbow = 1.05, cosmic = 1 })[fx]

	if fx == "void" or fx == "cosmic" then
		self:_sfx("bSurge", { vol = if fx == "void" then 0.32 else 0.28 })
	end
	local box, vector = self:_box()
	local v2 = math.max(vector.X, vector.Z) * 0.5
	local y = vector.Y
	local fusionStreams = Instance.new("Folder")
	fusionStreams.Name = "FusionStreams"
	fusionStreams.Parent = ctx.folder
	self.streamFolder = fusionStreams
	local count = if self.lite then 6 elseif fx == "cosmic" or fx == "rainbow" then 11 else 9
	local random = Random.new()
	local clamped = math.max(0.3, difference - self.t)
	local clamped2 = math.clamp(v2 * 0.14, 0.14, 2)
	self.streams = {}

	local position = Workspace.CurrentCamera.CFrame.Position
	local vector_2 = flatUnit(position - box.Position, Vector3.zAxis)
	local v3 = math.atan2(vector_2.Z, vector_2.X)
	for i = 1, count do
		local streamCol, v4 = self:_streamCol(fx, i, count)
		local part = DivineFx.part(fusionStreams, {
			Name = "Stream",
			Transparency = 1,
			Size = Vector3.new(0.2, 0.2, 0.2),
			CFrame = CFrame.new(box.Position),
		})
		local function att(y)
			local attachment = Instance.new("Attachment")
			attachment.Position = Vector3.new(0, y, 0)
			attachment.Parent = part
			return attachment
		end
		local attachment0 = att(clamped2 * 0.5)
		local attachment1 = att(-clamped2 * 0.5)
		local attachment0_2 = att(clamped2 * 2.3)
		local attachment1_2 = att(-clamped2 * 2.3)

		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = attachment0, attachment1
		trail.FaceCamera = true
		trail.LightEmission = 1
		trail.LightInfluence = 0
		trail.Lifetime = 0.38
		trail.MinLength = 0.02
		trail.WidthScale = NS({ { 0, 1 }, { 0.6, 0.45 }, { 1, 0 } })
		trail.Transparency = NS({ { 0, 0 }, { 0.5, 0.35 }, { 1, 1 } })
		trail.Color = ColorSequence.new(streamCol, v4)
		trail.Enabled = false
		trail.Parent = part

		local trail2 = Instance.new("Trail")
		trail2.Attachment0, trail2.Attachment1 = attachment0_2, attachment1_2
		trail2.FaceCamera = true
		trail2.LightEmission = if fx == "void" then 0.6 else 1
		trail2.LightInfluence = 0
		trail2.Lifetime = 0.5
		trail2.MinLength = 0.02
		trail2.WidthScale = NS({ { 0, 1 }, { 1, 0 } })
		trail2.Transparency = NS({ { 0, 0.45 }, { 1, 1 } })
		trail2.Color = ColorSequence.new(v4)
		trail2.Enabled = false
		trail2.Parent = part

		local head = DivineFx.emitter(part, {
			Texture = Tex.Glint, LightEmission = 1, LightInfluence = 0, Brightness = 3, Color = ColorSequence.new(streamCol), LockedToPart = true,
			Size = NS({ { 0, clamped2 * 2.6 }, { 1, clamped2 * 1.2 } }), Transparency = NS({ { 0, 0.1 }, { 1, 1 } }),
			Lifetime = NumberRange.new(0.06, 0.09), Speed = NumberRange.new(0.001), Rotation = NumberRange.new(0, 360),
		})
		local s0 = self.t + (i - 1) / count * clamped * 0.4 + random:NextNumber(0, 0.05)
		table.insert(self.streams, {
			p = part, core = trail, glow = trail2, head = head,
			th0 = v3 + ((i - 1) / math.max(count - 1, 1) - 0.5) * 3.4 + random:NextNumber(-0.2, 0.2),

			spin = ((i - 1) / math.max(count - 1, 1) > 0.5 and -1 or 1) * random:NextNumber(0.9, 1.5),
			r0 = v2 * random:NextNumber(2.3, 3.1) + 2, y0 = y * random:NextNumber(-0.02, 1.05), yT = y
				* random:NextNumber(0.35, 0.65),
			s0 = s0, dur = math.max(0.2, difference - s0 - random:NextNumber(0, 0.07)),
			on = false,
		})
	end
	local compressHost = DivineFx.part(fusionStreams, {
		Name = "FusionCompress",
		Transparency = 1,
		Size = Vector3.one * (v2 * 4.6 + 2),
		CFrame = CFrame.new(box.Position),
	})
	local _, v4 = self:_streamCol(fx, 1, 1)
	local colors = vdef.Colors or { vdef.Glow }
	local colorSequenceKeypoints = {}
	for i, color in ipairs(colors) do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new((i - 1) / math.max(#colors - 1, 1), color))
	end
	if #colorSequenceKeypoints == 1 then
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(1, colors[1]))
	end
	self.compressE = DivineFx.emitter(compressHost, {
		Texture = Tex.Streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(-90), LightEmission = 1, LightInfluence = 0,
		Brightness = 2.2,
		Color = if ctx.fusionColors
			then ColorSequence.new(ctx.fusionColors[1]:Lerp(white, 0.5), ctx.fusionColors[#ctx.fusionColors])
			elseif fx == "rainbow" or fx == "holo" or fx == "cosmic" then ColorSequence.new(colorSequenceKeypoints)
			else ColorSequence.new(v4),
		Size = NS({ { 0, math.clamp(v2 * 0.22, 0.2, 3) }, { 1, math.clamp(v2 * 0.08, 0.06, 1) } }), Squash = NS({
			{ 0, -1.6 },
			{ 1, -0.8 },
		}),
		Transparency = NS({ { 0, 1 }, { 0.25, 0.25 }, { 1, 0.9 } }), Lifetime = NumberRange.new(0.2, 0.26),
		Speed = NumberRange.new(-v2 * 9 - 6, -v2 * 7 - 4), Shape = Enum.ParticleEmitterShape.Sphere,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
	})
	self.compressHost = compressHost
	self.chargeT0 = self.t
	self.chargeLen = math.max(0.1, difference - self.t)
	if fx == "cosmic" and not ctx.fusionColors then
		local mutationGrade = Instance.new("ColorCorrectionEffect")
		mutationGrade.Name = "MutationGrade"
		mutationGrade.Parent = Workspace.CurrentCamera
		self.grade = mutationGrade
	end
end

function MutationBeats:_chargeStep2()
	if not self.charging or self.revealed then return end
	local vdef = self.vdef
	local fx = vdef.Fx or "gold"
	local t = self.t
	local clamped = math.clamp((t - self.chargeT0) / self.chargeLen, 0, 1)
	local box = self:_box()
	local feet = self:_feet()

	local currentT = t
	if self.dbgHeld then
		self.dbgT = (self.dbgT or 0) + (self.realDt or 0)
		currentT = self.chargeT0 + self.dbgT % self.chargeLen
	end
	for _, stream in ipairs(self.streams or {}) do
		local v = (currentT - stream.s0) / stream.dur
		if self.dbgHeld and v > 1 then v = 0.999 end
		if v >= 0 and v <= 1 then
			local v2 = v ^ 2.1
			local angle = stream.th0 + stream.spin * v2
			local sum = stream.r0 * (1 - v2) + 0.05 * stream.r0 * v2
			local y = stream.y0 + (stream.yT - stream.y0) * smooth(v2)
			stream.p.CFrame = CFrame.new(feet + Vector3.new(math.cos(angle) * sum, y, math.sin(angle) * sum))
			if not stream.on then
				stream.on = true
				stream.core.Enabled, stream.glow.Enabled = true, true
				stream.core:Clear()
				stream.glow:Clear()
				stream.head.Rate = if self.lite then 40 else 70
			end
		elseif v > 1 and stream.on and not stream.done then
			stream.done = true
			stream.head.Rate = 0
			stream.core.Enabled, stream.glow.Enabled = false, false
		end
	end

	local v = AwakeningConfig.Beat2.Visual[self.m.Visual] or {}
	local flag = t >= self.plan.revealAt - (v.Breath or 0)
	if self.compressE then
		self.compressHost.CFrame = CFrame.new(box.Position)
		local smoothed = smooth(seg(clamped, 0.6, 1))
		self.compressE.Rate = if flag then 0 else smoothed * (self.lite and 30 or 70)
	end

	local glow = vdef.Glow
	if fx == "holo" or fx == "rainbow" then
		glow = hue(t * (fx == "rainbow" and 1.8 or 0.9), 0.5)
	end
	if self.ctx.fusionColors then glow = self.ctx.fusionColors[1] end
	if self.hl and self.sil then
		local v2 = math.sin(t * (clamped * 22 + 8)) * 0.5 + 0.5
		self.hl.FillTransparency = 0
		self.hl.FillColor = color3:Lerp(glow, 0.12 * smooth(clamped))
		self.hl.OutlineColor = self.sil.out
			:Lerp(glow, smooth(math.min(1, clamped * 1.6)))
			:Lerp(white, clamped * 0.35 * v2)
		self.hl.OutlineTransparency = self.sil.outT * (1 - smooth(math.min(1, clamped * 1.6)))
	end

	if self.grade then
		local smoothed = smooth(clamped)
		self.grade.Brightness = -0.18 * smoothed
		self.grade.Contrast = 0.1 * smoothed
		self.grade.Saturation = -0.3 * smoothed
		self.grade.TintColor = white:Lerp(Color3.fromRGB(200, 188, 255), smoothed)
	end
end

function MutationBeats:_reveal2()
	local ctx, vdef = self.ctx, self.vdef
	local fx = vdef.Fx or "gold"
	self.revealed = true
	self.revealT = self.t
	self:_applySurface()

	if ctx.deferAnnounce and not self.announcing then
		if self.compressE then self.compressE.Rate = 0 end
		for _, stream in ipairs(self.streams or {}) do
			stream.head.Rate = 0
			stream.core.Enabled = false
			stream.glow.Enabled = false
		end
		self.pendingAnnounce = true
		return
	end
	if self.compressE then self.compressE.Rate = 0 end
	for _, stream in ipairs(self.streams or {}) do
		stream.head.Rate = 0
		stream.core.Enabled = false
		stream.glow.Enabled = false
	end

	if fx == "gold" then
		self:_sfx("bChime", { speed = semi(7), vol = 1.6 })
		task.delay(0.08, function()
			if not self.dead then
				self:_sfx("bChime", { speed = semi(12), vol = 1.3 })
			end
		end)
		self:_sfx("bZing", { speed = 1.35, vol = 0.32 })
	elseif fx == "holo" then
		self:_sfx("bZing", { speed = 1, vol = 0.5 })
		self:_sfx("bChime", { speed = semi(12), vol = 1.3 })
	elseif fx == "void" then
		self:_sfx("bWhomp", { vol = 0.8 })
		self:_sfx("bDeep", { vol = 0.55 })
		task.delay(0.1, function()
			if not self.dead then self:_sfx("bChime", { speed = 0.7491535384383408, vol = 1.1 }) end
		end)
	elseif fx == "rainbow" then
		self:_sfx("bBoom", { vol = 1.1 })
		for i, v in ipairs({ 0, 4, 7, 12 }) do
			task.delay(0.07 * (i - 1), function()
				if not self.dead then
					self:_sfx("bChime", { speed = semi(v), vol = 1.4 })
				end
			end)
		end
	else
		self:_sfx("bBoom", { vol = 2 })
		self:_sfx("bGong")
		self:_sfx("bChime", { speed = semi(12), vol = 1.5 })
	end

	local _, vector = self:_box()
	local v = math.max(vector.X, vector.Z) * 0.5
	local position = self:_point(0.5)
	local colors = vdef.Colors or { white }
	local colorSequenceKeypoints = {}
	for i, color in ipairs(colors) do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new((i - 1) / math.max(#colors - 1, 1), color))
	end
	if #colorSequenceKeypoints == 1 then
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(1, colors[1]))
	end
	local isCosmic = fx == "cosmic" or fx == "rainbow" or fx == "void"

	self.fx2:emit(CFrame.new(position), {
		Texture = Tex.Glint, LightEmission = 1, LightInfluence = 0, Brightness = 7, Color = ColorSequence.new(vdef.Glow:Lerp(white, 0.7)),
		Size = NS({ { 0, v * 0.6 }, { 0.3, v * ((isCosmic and 1 or 0) + 2.6) }, { 1, v * 0.4 } }), Transparency = NS({
			{ 0, 0 },
			{ 1, 1 },
		}),
		Lifetime = NumberRange.new(0.1), Speed = NumberRange.new(0.001), Rotation = NumberRange.new(-8, 8),
		ZOffset = 3,
	}, 1)

	self.fx2:emit(CFrame.new(position), {
		Texture = Tex.DustSoft, LightEmission = 0.7, LightInfluence = 0, Brightness = 2, Color = ColorSequence.new(colorSequenceKeypoints),
		Size = NS({ { 0, v * 1.6 }, { 1, v * 4.2 } }), Transparency = NS({ { 0, 0.35 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.38), Speed = NumberRange.new(0.001), Rotation = NumberRange.new(0, 360),
		ZOffset = 1,
	}, 2)

	self.fx2:emit(CFrame.new(position), {
		Texture = Tex.Streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(-90), LightEmission = 1, LightInfluence = 0,
		Brightness = 2.4,
		Color = ColorSequence.new(colorSequenceKeypoints),
		Size = NS({ { 0, math.clamp(v * 0.42, 0.3, 5) }, { 1, math.clamp(v * 0.08, 0.06, 1) } }), Squash = NS({
			{ 0, -1.8 },
			{ 1, -0.7 },
		}),
		Transparency = NS({ { 0, 0 }, { 1, 1 } }), Lifetime = NumberRange.new(0.24, 0.36), Speed = NumberRange.new(v * 9 + 8, v * 16 + 12),
		SpreadAngle = Vector2.new(180, 180),
		Drag = 5,
		ZOffset = 1,
	}, if self.lite then 14 elseif isCosmic then 30 else 22)

	self.fx2:emit(CFrame.new(position), {
		Texture = Tex.Glint, LightEmission = 1, LightInfluence = 0, Brightness = 2.5, Color = ColorSequence.new(colorSequenceKeypoints),
		Size = NS({ { 0, 0 }, { 0.15, math.clamp(v * 0.1, 0.15, 1.5) }, { 1, 0 } }), Transparency = NS({
			{ 0, 0 },
			{ 1, 1 },
		}),
		Lifetime = NumberRange.new(1, 1.6), Speed = NumberRange.new(v * 2, v * 4), SpreadAngle = Vector2.new(180, 180), Drag = 3.2,
		Acceleration = Vector3.new(0, v * 0.9, 0), Rotation = NumberRange.new(-20, 20),
	}, if self.lite then 10 elseif isCosmic then 22 else 14)

	self.fx2:emit(Aim(self:_feet() + Vector3.new(0, 0.12, 0), Vector3.yAxis), {
		Texture = Tex.Ring, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular, LightEmission = 0.6, LightInfluence = 0.3, Brightness = 1.8,
		Color = ColorSequence.new(vdef.Glow:Lerp(white, 0.35)), Size = NS({ { 0, v * 3.4 }, { 1, v * 4.2 } }),
		Transparency = NS({ { 0, 0.3 }, { 1, 0.85 } }), Lifetime = NumberRange.new(0.5), Speed = NumberRange.new(0.001), Rotation = NumberRange.new(0, 360),
	}, 1)
	self.fx2:groundPuffs(self:_feet(), v * 0.9, 6, self.dustCol, math.clamp(v * 0.5, 0.7, 14), {
		s0 = 0.7,
		s1 = 2.2,
		v0 = 4,
		v1 = 7,
		l0 = 0.8,
		l1 = 1.2,
		drag = 3.5,
		tm = 0.25,
	})

	self.lightPart.CFrame = CFrame.new(position)
	self.light.Color = vdef.Glow
	self.light.Range = math.clamp(v * 6 + 14, 16, 60)
	self.lightT, self.lightPeak = self.t, 4
	if self.ui then
		pcall(self.ui.EdgeTint, self.ui, if fx == "void" then Color3.fromRGB(150, 90, 255) else vdef.Glow, 0.25, 0.4)
	end
	self:_shake(0.004, 0.25)
	self.dipT, self.dipA = self.t, self.H0 * self.f * 0.012
	if self.ui then
		if fx == "rainbow" or fx == "cosmic" then
			task.delay(0.05, function()
				if not self.dead and self.ui then
					pcall(self.ui.Confetti, self.ui, if self.lite then 40 else 90, "top")
				end
			end)
		end

		pcall(self.ui.Banner, self.ui, {
			word = vdef.Callout or vdef.Label, colors = { colors[1], colors[#colors] }, stroke = vdef.Deep, rainbow = vdef.Rainbow == true,
			luck = self.luck, tier = 6, sparks = colors, reduced = self.reduced, style = self.m.Visual,
		})

		if not self.vig and not self.vigPending and self.ctx.gui then
			self.vigPending = true
			task.delay(0.1, function()
				if self.dead or self.vig then
					self.vigPending = nil
					return
				end
				pcall(function()
					local MutationVignette = require(script.Parent.Parent:WaitForChild("MutationVignette"))
					self.vig = MutationVignette.Attach(self.ctx.gui, self.m.Visual, {
						zIndex = 0,
						fadeIn = 0.25,
					})
				end)
				self.vigPending = nil
			end)
		end
		pcall(self.ui.SizeTag, self.ui, {
			label = vdef.Label or self.m.Visual, colors = { colors[1], colors[#colors] }, stroke = vdef.Deep, odds = self.odds.visual,
			oddsExternal = self:_oddsOn(),
			reduced = self.reduced, style = self.m.Visual,
			onTick = function(dt) self:_countTick(dt) end,
			onFinal = function() self:_countTick(1, true) end,
		})
	end
end

function MutationBeats:_cleanup2()
	if self.streamFolder then
		self.streamFolder:Destroy()
		self.streamFolder = nil
	end
	self.streams, self.compressE, self.compressHost = nil, nil, nil
	if self.anticHost then
		self.anticHost:Destroy()
		self.anticHost = nil
		self.anticE = nil
	end
end

function MutationBeats:Begin()
	if self.started or self.dead then return end
	self.started = true
	local success, result = pcall(self._build, self)
	if not success then
		warn("[MutationBeats] build failed, showing the final state:", result)
		self:Skip()
	end
end

function MutationBeats:Step(dt: number)
	if not self.started or self.dead or self.skipped then return end

	self.realDt = dt
	if RunService:IsStudio() then
		local localPlayer = Players.LocalPlayer
		local debugBeatsHoldAt = localPlayer:GetAttribute("DebugBeatsHoldAt")
		local dbgHeld = false
		if type(debugBeatsHoldAt) == "number" and debugBeatsHoldAt <= self.t + dt then
			dt = math.max(0, debugBeatsHoldAt - self.t)
			dbgHeld = true
		end

		local debugBeatsFreezeFx = dbgHeld and localPlayer:GetAttribute("DebugBeatsFreezeFx") == true
		if debugBeatsFreezeFx or self.dbgFrozen then
			for _, emitter in ipairs(self.ctx.folder:GetDescendants()) do
				if emitter:IsA("ParticleEmitter") then
					if debugBeatsFreezeFx and emitter.TimeScale > 0 then
						emitter:SetAttribute("ts0", emitter.TimeScale)
						emitter.TimeScale = 0
					elseif not debugBeatsFreezeFx and emitter:GetAttribute("ts0") then
						emitter.TimeScale = emitter:GetAttribute("ts0")
						emitter:SetAttribute("ts0", nil)
					end
				end
			end
		end
		self.dbgFrozen = debugBeatsFreezeFx
		self.dbgHeld = dbgHeld
		StrikeFx.Hold = debugBeatsFreezeFx or nil
		ThunderBolt.Hold = debugBeatsFreezeFx or nil
	end
	self.t += dt
	self.dt = dt
	local success, result = pcall(function()
		self:_stages()
		self:_visual()
		if self.v2 then self:_odds2() end
		if self.bolts then stepBolts(self.bolts, self.t) end
	end)
	if not success then
		warn("[MutationBeats] step error, showing the final state:", result)
		self:Skip()
		return
	end
	if self.t >= self.plan.total and not self.finished then
		self:_finish()
	end
end

function MutationBeats:_finish()
	self.finished = true
	self:_setScale(self.final)
	if self.m.Visual and self.m.Visual ~= "Normal" then self:_applySurface() end
	if self.chargeHost then
		self.chargeHost:Destroy()
		self.chargeHost = nil
	end
	if self.grade then
		self.grade:Destroy()
		self.grade = nil
	end
	if self.ui then
		pcall(self.ui.HideChip, self.ui)
		pcall(self.ui.EndCompress, self.ui)
		pcall(self.ui.ClearBanner, self.ui, 0.22)
		pcall(self.ui.ClearTag, self.ui, 0.22)
	end
	if self.v2 then self:_cleanup2() end
	if self.sil and self.hl and self.hl.Parent then
		self.hl.FillColor, self.hl.FillTransparency = color3, 0
		self.hl.OutlineColor =
			if self.vdef and not self.ctx.fusionColors then self.vdef.Glow:Lerp(self.sil.out, 0.4) else self.sil.out
		self.hl.OutlineTransparency = self.sil.outT
	end
	if RunService:IsStudio() then
		local localPlayer = Players.LocalPlayer
		pcall(function()
			localPlayer:SetAttribute("DebugBeatsLog", HttpService:JSONEncode({
				total = self.plan.total,
				t = self.t,
				log = self.log,
				compact = self.compact,
			}))
		end)
	end
end

function MutationBeats:Skip()
	if self.skipped or self.dead then return end
	self.skipped = true
	self.t = self.plan.total
	if self.bolts then
		for _, item in ipairs(self.bolts.list) do
			item.t0 = -100
			item.b:hide()
		end
	end
	if self.hl and not self.sil then
		self.hl.FillTransparency, self.hl.OutlineTransparency = 1, 1
	end
	if self.ui then
		pcall(self.ui.ClearCallout, self.ui, 0.1)
		pcall(self.ui.ClearBanner, self.ui, 0.1)
	end
	self.timed = {}
	self.low, self.lowTarget, self.dipT, self.frameK = 0, 0, nil, 0
	if self.v2 then
		self.shot = {
			fy = 12,
			fl = 0.72,
			fp = -0.06,
			ty = 12,
			tl = 0.72,
			tp = -0.06,
			t0 = self.t,
			dur = 0.01,
			pt0 = self.t,
			pdur = 0.01,
			drift = 0,
		}
	end
	self:_finish()
end

function MutationBeats:Announce()
	if not self.pendingAnnounce or self.dead then return end
	self.pendingAnnounce = false
	self.announcing = true
	local success, result = pcall(self._reveal2, self)
	if not success then warn("[MutationBeats] announce:", result) end

	local combined = tonumber(self.odds and self.odds.combined)
	if self.ui and self.ui.tag and combined and combined >= 2 then
		pcall(self.ui.TagOdds, self.ui, AwakeningConfig.OneIn(combined), true)
	end
end

function MutationBeats:ClearAnnounce(value: number?)
	if not self.ui then return end
	pcall(self.ui.ClearBanner, self.ui, value or 0.3)
	pcall(self.ui.ClearTag, self.ui, value or 0.3)
	pcall(self.ui.HideChip, self.ui)
end

function MutationBeats:Done()
	return self.finished == true or self.dead
end

function MutationBeats:Destroy()
	self.dead = true
	if self.vig then
		pcall(self.vig.Destroy)
		self.vig = nil
	end
	if self.ui then
		pcall(self.ui.Destroy, self.ui)
		self.ui = nil
	end
	if self.bolts and self.bolts.host then self.bolts.host:Destroy() end
	if self.hl and not self.sil then self.hl:Destroy() end
	if self.chargeHost then self.chargeHost:Destroy() end
	if self.grade then
		self.grade:Destroy()
		self.grade = nil
	end
	if self.v2 then
		self:_cleanup2()
		if self.fx2 then
			pcall(self.fx2.Destroy, self.fx2)
			self.fx2 = nil
		end
		if self.lightPart then
			self.lightPart:Destroy()
			self.lightPart = nil
		end
	end
end

return MutationBeats