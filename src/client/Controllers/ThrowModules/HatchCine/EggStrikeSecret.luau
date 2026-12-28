local EggStrikeTier = require(script.Parent:WaitForChild("EggStrikeTier"))
local EggStrike = require(script.Parent:WaitForChild("EggStrike"))
local StrikeFx = require(script.Parent:WaitForChild("StrikeFx"))
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local EggStrikeSecret = setmetatable({}, { __index = EggStrikeTier })
EggStrikeSecret.__index = EggStrikeSecret

local NS = StrikeFx.NS
local Aim = StrikeFx.Aim
local Tex = StrikeFx.Tex
local function rgb(red, green, blue): Color3
	return Color3.fromRGB(red, green, blue)
end
local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local function seg(p, p2, p3)
	return clamp01((p - p2) / (p3 - p2))
end

local pal = {
	core = rgb(255, 255, 255), glow = rgb(236, 240, 255), deep = rgb(10, 10, 14), dust = rgb(168, 168, 176),
	light = rgb(240, 244, 255), shadow = rgb(12, 12, 16), le = 0.85,
}
local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)

function EggStrikeSecret.new(p)
	local eggStrikeTier = EggStrikeTier.new(p)
	setmetatable(eggStrikeTier, EggStrikeSecret)
	local cfg = p.cfg
	eggStrikeTier.pal = pal
	if cfg.LeapExtra then
		eggStrikeTier.Pr += eggStrikeTier.away * cfg.LeapExtra
		eggStrikeTier.walkDur = math.clamp(
			(eggStrikeTier.Pidle - Vector3.new(eggStrikeTier.Pr.X, eggStrikeTier.gy, eggStrikeTier.Pr.Z)).Magnitude
				/ 3.2,
			0.7,
			1.6
		)
	end
	eggStrikeTier.eggMid0 = eggStrikeTier.eggMid
	eggStrikeTier.nextA, eggStrikeTier.nextB, eggStrikeTier.nextC = 0, 0, 0
	eggStrikeTier.frags = {}
	eggStrikeTier.hls = {}

	local secretMonochrome = Instance.new("ColorCorrectionEffect")
	secretMonochrome.Name = "SecretMonochrome"
	secretMonochrome.Saturation, secretMonochrome.Contrast, secretMonochrome.Brightness = 0, 0, 0
	secretMonochrome.Parent = Lighting
	eggStrikeTier.mono = secretMonochrome
	local secretMonochrome2 = Instance.new("ColorCorrectionEffect")
	secretMonochrome2.Name = "SecretMonochrome2"
	secretMonochrome2.Saturation = 0
	secretMonochrome2.Parent = Lighting
	eggStrikeTier.mono2 = secretMonochrome2

	eggStrikeTier.preUnveil = cfg.PreUnveil or 1.5
	function eggStrikeTier.onPreUnveil()
		eggStrikeTier.preT0 = os.clock()
	end
	function eggStrikeTier.onUnveil()
		eggStrikeTier:_colorReturn()
	end
	return eggStrikeTier
end

function EggStrikeSecret:_shellPoint(value: number, angle: number, p: number)
	local e = self.E
	local position = e:EggCF().Position
	local v = math.sin(math.clamp(value, 0.05, 0.98) * math.pi) ^ 0.6
	local product = e.Rs * math.max(v, 0.3) * p
	return position + Vector3.new(math.cos(angle) * product, value * e.Hs, math.sin(angle) * product)
end

function EggStrikeSecret:_animeFrame(kind: string, worldPoint: Vector3, vector3: Vector3?)
	local ctx = self.ctx
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	local models = {}
	if ctx.actor and ctx.actor.model then table.insert(models, ctx.actor.model) end
	if ctx.spear and ctx.spear.model then table.insert(models, ctx.spear.model) end
	if self.E and self.E.model then table.insert(models, self.E.model) end
	local secretImpacts = {}
	for _, adornee in ipairs(models) do
		local secretImpact = Instance.new("Highlight")
		secretImpact.Name = "SecretImpact"
		secretImpact.DepthMode = Enum.HighlightDepthMode.Occluded
		secretImpact.FillTransparency = 0
		secretImpact.OutlineTransparency = 1
		secretImpact.Adornee = adornee
		secretImpact.Parent = ctx.folder
		table.insert(secretImpacts, secretImpact)
	end
	local secretImpactFrame = Instance.new("ColorCorrectionEffect")
	secretImpactFrame.Name = "SecretImpactFrame"
	secretImpactFrame.Saturation, secretImpactFrame.Contrast = 0, 0.9
	secretImpactFrame.Parent = Lighting
	self.impactCC2 = secretImpactFrame
	local viewportSize = currentCamera.ViewportSize
	local viewportPoint = currentCamera:WorldToViewportPoint(worldPoint)

	local secretImpactLines
	local frames = {}
	if ctx.gui then
		secretImpactLines = Instance.new("Frame")
		secretImpactLines.Name = "SecretImpactLines"
		secretImpactLines.BackgroundTransparency = 1
		secretImpactLines.Size = UDim2.fromScale(1, 1)
		secretImpactLines.ZIndex = 40
		secretImpactLines.ClipsDescendants = true
		secretImpactLines.Parent = ctx.gui
		local v = 0
		if kind == "extract" and vector3 then
			local viewportPoint2 = currentCamera:WorldToViewportPoint(worldPoint + vector3.Unit * 3)
			v = math.deg(math.atan2(viewportPoint2.Y - viewportPoint.Y, viewportPoint2.X - viewportPoint.X))
		end
		local random = Random.new()
		local count = if kind == "extract" then 34 else 56
		local xOffset = math.max(viewportSize.X, viewportSize.Y) * 1.3
		local numberSequence = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.18, 0),
			NumberSequenceKeypoint.new(1, 0),
		})
		for i = 1, count do
			local rotation
			if kind == "extract" then
				rotation = v + random:NextNumber(-48, 48)
			else
				rotation = i / count * 360 + random:NextNumber(-3, 3)
			end
			local frame = Instance.new("Frame")
			frame.BackgroundTransparency = 1
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			frame.Position = UDim2.fromOffset(viewportPoint.X, viewportPoint.Y)
			frame.Size = UDim2.fromOffset(0, 0)
			frame.Rotation = rotation
			frame.ZIndex = 41
			local xOffset2 = math.min(viewportSize.X, viewportSize.Y) * random:NextNumber(0.16, 0.36)
			local frame2 = Instance.new("Frame")
			frame2.BorderSizePixel = 0
			frame2.AnchorPoint = Vector2.new(0, 0.5)
			frame2.Position = UDim2.fromOffset(xOffset2, 0)
			frame2.Size = UDim2.fromOffset(xOffset, random:NextNumber(2, if kind == "extract" then 7 else 5))
			frame2.ZIndex = 41
			local uiGradient = Instance.new("UIGradient")
			uiGradient.Transparency = numberSequence
			uiGradient.Parent = frame2
			frame2.Parent = frame
			frame.Parent = secretImpactLines
			table.insert(frames, frame2)
		end
	end
	local function frame(flag: boolean)
		if not secretImpactFrame.Parent then return end
		secretImpactFrame.Brightness = if flag then 0.75 else -0.78
		secretImpactFrame.TintColor = if flag then white else rgb(200, 205, 220)
		local color = if flag then black else white

		for _, secretImpact in ipairs(secretImpacts) do
			secretImpact.FillColor = color
		end
		for _, frame2 in ipairs(frames) do
			frame2.BackgroundColor3 = color
		end
	end
	local isExtract = kind == "extract"

	frame(isExtract)
	task.delay(0.07, function() frame(not isExtract) end)
	task.delay(0.14, function()
		for _, secretImpact in ipairs(secretImpacts) do
			secretImpact:Destroy()
		end
		if secretImpactFrame.Parent then secretImpactFrame:Destroy() end
		if secretImpactLines then
			for _, instance in ipairs(frames) do
				TweenService:Create(instance, TweenInfo.new(0.1), { BackgroundTransparency = 1 }):Play()
			end
			task.delay(0.12, function() secretImpactLines:Destroy() end)
		end
	end)
end

local dict = { esResist = 0.55, esShake = 0.6, esCrack = 0.7 }
function EggStrikeSecret._cue(p, key: string, options)
	local entry = dict[key]
	if entry then
		options = table.clone(options or {})
		local success, CineSfx = pcall(require, script.Parent:WaitForChild("CineSfx"))
		local v = success and CineSfx.Bank and CineSfx.Bank[key]
		options.vol = (options.vol or v and v.vol or 0.5) * entry
	end
	return EggStrike._cue(p, key, options)
end

function EggStrikeSecret:_snd(kind: string, list)
	if self:_hasCue(kind) then
		if kind == "secColor" then
			local success, CineSfx = pcall(require, script.Parent:WaitForChild("CineSfx"))
			local secColor = success and CineSfx.Bank and CineSfx.Bank.secColor
			self.ctx.sfx:Play(kind, { vol = secColor and secColor.vol or 0.65 })
		else
			self:_cue(kind)
		end
		return
	end
	for _, item in ipairs(list) do
		self.ctx.sfx:Play(item[1], item[2])
	end
end

function EggStrikeSecret:_freezeFx(flag: boolean)
	local anchor = self.fx and self.fx.anchor
	if not anchor then return end
	for _, emitter in ipairs(anchor:GetDescendants()) do
		if emitter:IsA("ParticleEmitter") then
			if flag then
				emitter:SetAttribute("ts0", emitter.TimeScale)
				emitter.TimeScale = 0.06
			elseif emitter:GetAttribute("ts0") then
				emitter.TimeScale = emitter:GetAttribute("ts0")
				emitter:SetAttribute("ts0", nil)
			end
		end
	end
end

function EggStrikeSecret:_secret(p: number, _: number)
	local cfg = self.ctx.cfg
	local e = self.E
	local k = self.k
	local pal = self.pal
	local sfx = self.ctx.sfx
	local glowLight = self:_glowLight()
	local flag = cfg.Hatch <= p

	if not flag then
		local result = seg(p, cfg.LevStart, cfg.LevTop)
		local smoothed = smooth(result)
		local v = if smoothed > 0 then 0.06 * e.Hs * math.sin((p - cfg.LevStart) * 2.4) * smoothed else 0
		self.extraLift = (cfg.LevHeight or 0.5) * e.Hs * smoothed + v
		self.eggMid = self.eggMid0 + Vector3.yAxis * self.extraLift

		if cfg.LevStart <= p then
			local v2 = 0.024434609527920613 * smoothed
			self.extraTilt = CFrame.Angles(v2 * math.sin(p * 1.7), 0, v2 * math.sin(p * 1.3 + 0.8))
		end
	end
	if self.glowA then self.glowA.WorldCFrame = CFrame.new(self.eggMid) end
	local eggMid = self.eggMid

	if p >= cfg.Land and p < cfg.Free and p >= self.nextA then
		local result = seg(p, cfg.Land, cfg.Free)
		self.nextA = p + (0.11 - 0.05 * result)
		self:_inward(
			self.C + Vector3.yAxis * (e.Hs * 0.3),
			(5.5 + 3 * math.random()) * k,
			self.groundCol:Lerp(pal.dust, 0.5),
			k,
			"dust"
		)
		local angle = math.random() * math.pi * 2
		local value = math.random() * 0.8
		local shellPoint = self:_shellPoint(value, angle, 1.08)
		local product = (shellPoint - (self.C + Vector3.yAxis * value * e.Hs)) * Vector3.new(1, 0, 1)
		local unit = if product.Magnitude > 0.01 then product.Unit else Vector3.yAxis
		if math.random() < 0.55 then
			self:_smoke(
				shellPoint,
				(unit + Vector3.new(0, 1.6, 0)).Unit,
				pal.shadow,
				(0.5 + 0.4 * result) * k,
				0.8 + 0.8 * result,
				1.1
			)
		else
			self:_wisp(
				shellPoint,
				(unit * 0.3 + Vector3.yAxis).Unit,
				pal.glow,
				(0.35 + 0.3 * result) * k,
				0.8 + result,
				0.9
			)
		end
		if math.random() < 0.5 then
			self:_mote(
				shellPoint,
				(unit + Vector3.yAxis).Unit,
				pal.core,
				(0.16 + 0.1 * result) * k,
				1 + 1.5 * result,
				0.9
			)
		end
	end
	self:_once("sTension", cfg.Land <= p, function()
		sfx:Play("rumble", { vol = 0.32, speed = 0.62 })
	end)

	if p >= cfg.Heave and p < cfg.Yank - 0.32 and p >= self.nextB then
		local result = seg(p, cfg.Heave, cfg.Yank)
		self.nextB = p + (0.075 - 0.035 * result)
		local punct = self:_punct()
		self:_inward(punct, (3 + 2 * math.random()) * k, pal.glow, k, math.random() < 0.6 and "streak" or "mote")
		if math.random() < 0.4 then
			self:_inward(punct, (4 + 2 * math.random()) * k, self.groundCol:Lerp(pal.dust, 0.5), k, "dust")
		end
	end
	if cfg.CrackStart <= p and not flag then
		local result = seg(p, cfg.CrackStart, cfg.Hatch)
		local flag2 = p >= cfg.Yank - 0.32 and p < cfg.Free
		glowLight.Color = pal.light
		glowLight.Brightness = if flag2 then 0.6 else 1 + 3.4 * result
		glowLight.Range = (8 + 8 * result) * k
		if e.core and e.core.part then
			local part = e.core.part
			if not self.coreLit then
				self.coreLit = true
				part.Material = Enum.Material.Neon
			end
			part.Color = white
		end
		if self.nextC <= p and #e.seams > 0 and not flag2 and p < cfg.SilenceAt then
			self.nextC = p + (0.12 - 0.07 * result)
			local seam = e.seams[math.random(1, #e.seams)]
			local seamWorld, vector = e:SeamWorld(seam)
			self:_wisp(seamWorld + vector * 0.06, vector, pal.core, (0.35 + 0.45 * result) * k, 0.8 + 1.4 * result, 0.7)
			if math.random() < 0.5 then
				self:_smoke(seamWorld, (vector + Vector3.yAxis).Unit, pal.shadow, (0.4 + 0.4 * result) * k, 0.8, 0.9)
			end
		end
	end
	self:_once("sPullBuild", cfg.Grab <= p, function()
		if self:_hasCue("secPullBuild") then
			self.ctx.sfx:Play("secPullBuild", { vol = 0.8, maxLen = cfg.Yank - 0.32 - cfg.Grab + 0.02 })
		end
	end)
	self:_once("sCharge", cfg.Heave <= p, function()
		if self:_hasCue("secStrain") then
			self:_cue("secStrain", { maxLen = cfg.Yank - 0.32 - cfg.Heave + 0.05 })
			return
		end
		sfx:Play("charge", { vol = 0.18, speed = 0.72, maxLen = cfg.Yank - 0.32 - cfg.Heave + 0.05 })
	end)

	self:_once("sBreath", p >= cfg.Yank - 0.32, function()
		sfx:StopAll(0.12)
		self:_freezeFx(true)
	end)

	self:_once("sFree", cfg.Free <= p, function()
		self:_freezeFx(false)
		local worldPoint = self:_punct()
		local v = -e.d
		self:_animeFrame("extract", worldPoint, v)
		self:_flash(worldPoint, pal.light, 18 * k, 5, 0.5)
		self.fx:groundPuffs(self.C, 1.1 * k, 14, self.groundCol:Lerp(pal.dust, 0.4), k, {
			s0 = 0.8,
			s1 = 2.8,
			v0 = 10,
			v1 = 17,
			l0 = 0.8,
			l1 = 1.2,
			tm = 0.2,
		})
		for i = 0, 5 do
			local angle = i / 6 * math.pi * 2
			local vector3 = Vector3.new(math.cos(angle), 0.05, math.sin(angle))
			self.fx:emit(Aim(eggMid + vector3 * e.Rs, vector3), {
				Texture = Tex.AirArc, Orientation = Enum.ParticleOrientation.VelocityPerpendicular, LightEmission = 0.3, LightInfluence = 0.4,
				Brightness = 1.8,
				Color = ColorSequence.new(pal.core),
				Size = NS({ { 0, 1.4 * k }, { 1, 4.6 * k } }), Transparency = NS({
					{ 0, 0.35 },
					{ 0.3, 0.3 },
					{ 1, 1 },
				}),
				Lifetime = NumberRange.new(0.3, 0.38), Speed = NumberRange.new(15, 19), Drag = 5, Rotation = NumberRange.new(-20, 20),
			}, 1, i * 0.02)
		end
		self:_streaks(worldPoint, v, pal.core, k, 34, 14, 26)
		self:_smoke(worldPoint, v, pal.shadow, 1.2 * k, 9, 0.8, 5)
		self:_dust(worldPoint + v * 0.3, v, pal.dust, k, 10, {
			s0 = 0.6,
			s1 = 2.6,
			v0 = 9,
			v1 = 16,
			spread = 26,
			le = 0.2,
			drag = 5,
			l0 = 0.8,
			l1 = 1.1,
		})
		self.ctx.cam:Shake(0.28, 0.45)
		self:_snd("secExtract", {
			{ "ruptureBoom", { vol = 0.5, speed = 1.1 } },
			{ "slam", { vol = 0.45, speed = 1.05 } },
			{ "blast", { vol = 0.42, speed = 0.85 } },
		})
	end)
	self:_once("sLeap", cfg.RetreatJump <= p, function() sfx:Play("leap", { vol = 0.5 }) end)

	self:_once("sFrags", cfg.FragStart <= p, function() self:_takeFrags() end)
	self:_once("sLevSnd", cfg.LevStart <= p, function()
		if self:_hasCue("secLevBuild") then
			self.ctx.sfx:Play("secLevBuild", { vol = 0.85, maxLen = cfg.SilenceAt - cfg.LevStart + 0.02 })
			return
		end
		sfx:Play("drag", { vol = 0.3, speed = 0.55 })
	end)
	if p >= cfg.InhaleStart and p < cfg.SilenceAt and p >= self.nextB then
		local result = seg(p, cfg.InhaleStart, cfg.SilenceAt)
		self.nextB = p + (0.06 - 0.03 * result)
		self:_inward(eggMid, (4.5 + 3 * math.random()) * k, pal.glow, k, "streak")
		self:_inward(eggMid, (5 + 3 * math.random()) * k, self.groundCol:Lerp(pal.dust, 0.5), k, "dust")
		if math.random() < 0.5 then self:_inward(eggMid, 3.5 * k, pal.core, k, "mote") end
	end
	self:_once(
		"sInhale",
		cfg.InhaleStart <= p,
		function()
			sfx:Play("charge", { vol = 0.18, speed = 0.62, maxLen = cfg.SilenceAt - cfg.InhaleStart + 0.05 })
		end
	)
	self:_once("sSilence", cfg.SilenceAt <= p, function() sfx:StopAll(0.2) end)
	if cfg.SilenceAt <= p and not flag then
		glowLight.Brightness = 0.4 + 2.5 * seg(p, cfg.Hatch - 0.12, cfg.Hatch)
	end
	self:_once("sBurst", flag, function()
		glowLight.Brightness = 0
		self:_animeFrame("erupt", eggMid, nil)
		self:_flash(eggMid, pal.light, 26 * k, 6, 0.8)
		self:_smoke(eggMid, Vector3.yAxis, pal.shadow, 2.6 * k, 12, 1.5, 12)
		self:_dust(eggMid, Vector3.yAxis, pal.dust, k * 1.25, 16, {
			s0 = 0.9,
			s1 = 4.2,
			v0 = 10,
			v1 = 19,
			le = 0.2,
			l0 = 1.1,
			l1 = 1.7,
		})
		self:_wisp(eggMid, Vector3.yAxis, pal.core, 2.4 * k, 9, 1.3, 8)
		self:_streaks(eggMid, Vector3.yAxis, pal.core, k * 1.15, 42, 20, 180)
		self:_flows(eggMid - Vector3.yAxis * e.Hs * 0.2, pal.glow, 6, e.Hs * 2.4, 1.4)
		self.fx:groundPuffs(self.C, 1.5 * k, 16, self.groundCol:Lerp(pal.dust, 0.35), k * 1.15, {
			s0 = 0.9,
			s1 = 3.2,
			v0 = 11,
			v1 = 17,
			tm = 0.2,
		})
		self.ctx.cam:Shake(0.34, 0.55)
		self:_snd("secRupture", { { "ruptureBoom", { vol = 0.6 } }, { "rupture", { vol = 0.5, speed = 0.9 } } })
		self:_flingFrags()
	end)
end

function EggStrikeSecret:_takeFrags()
	local e = self.E
	if not e.pieces then return end
	local pieces = {}
	for _, piece in pairs(e.pieces) do
		if
			piece.part
			and not piece.free
			and not piece.gone
			and piece.name
			and (piece.name:match("^Far") or piece.name:match("^Ring5") or piece.name:match("^Ring4"))
		then
			table.insert(pieces, piece)
		end
	end
	table.sort(pieces, function(a, b) return (a.dist or 0) > (b.dist or 0) end)
	local eggCF = e:EggCF()
	for i = 1, math.min(5, #pieces) do
		local r = pieces[i]
		r.free = true
		local cframe = r.part.CFrame
		local position = eggCF.Position + Vector3.yAxis * e.Hs * 0.5
		local offset = cframe.Position - position
		local ang = math.atan2(offset.Z, offset.X)
		table.insert(self.frags, {
			r = r, part = r.part, cf0 = cframe, ang = ang, rad = e.Rs * (1.35 + 0.25 * math.random()),
			h = offset.Y + e.Hs * (math.random() - 0.4) * 0.3, spin = (math.random() - 0.5) * 1.6, t0 = os.clock(), ph = math.random()
				* 6,
		})
	end
end

function EggStrikeSecret:_stepFrags(dt: number)
	if #self.frags == 0 then return end
	local e = self.E
	local now = os.clock()
	local position = e:EggCF().Position + Vector3.yAxis * e.Hs * 0.5
	for i = #self.frags, 1, -1 do
		local frag = self.frags[i]
		if not frag.part.Parent then
			table.remove(self.frags, i)
		elseif frag.vel then
			frag.vel += Vector3.new(0, -Workspace.Gravity * 0.35, 0) * dt
			frag.pos += frag.vel * dt
			frag.rot *= CFrame.Angles(frag.spin * 6 * dt, frag.spin * 4 * dt, 0)
			local localTransparencyModifier = clamp01((now - frag.tb) / 1.1)
			frag.part.CFrame = CFrame.new(frag.pos) * frag.rot
			frag.part.LocalTransparencyModifier = localTransparencyModifier
			if localTransparencyModifier >= 1 then
				frag.r.gone = true
				table.remove(self.frags, i)
			end
		else
			local progress = (now - frag.t0) / 1.1
			local alpha = smooth(progress)
			local angle = frag.ang + (now - frag.t0) * 0.45 * (frag.spin > 0 and 1 or -1)
			local position2 = position
				+ Vector3.new(
					math.cos(angle) * frag.rad,
					frag.h + 0.12 * e.Hs * math.sin(now * 1.6 + frag.ph),
					math.sin(angle) * frag.rad
				)
			local pos = frag.cf0.Position:Lerp(position2, alpha)
			frag.rot = frag.cf0.Rotation
				* CFrame.Angles(frag.spin * (now - frag.t0) * 0.8, frag.spin * (now - frag.t0) * 0.5, 0)
			frag.pos = pos
			frag.part.CFrame = CFrame.new(pos) * frag.rot
		end
	end
end

function EggStrikeSecret:_flingFrags()
	local _e = self.E
	local eggMid = self.eggMid
	for _, frag in ipairs(self.frags) do
		if not frag.vel and frag.pos then
			local difference = frag.pos - eggMid
			local unit = if difference.Magnitude > 0.01 then difference.Unit else Vector3.yAxis
			frag.vel = (unit + Vector3.new(0, 0.4, 0)).Unit * (14 + 6 * math.random()) * self.k
			frag.tb = os.clock()
			frag.rot = frag.rot or frag.cf0.Rotation
		end
	end
end

function EggStrikeSecret:_stepMono(p: number)
	local mono = self.mono
	if not mono or not mono.Parent or self.colorBack then return end
	local cfg = self.ctx.cfg
	local alpha = if self.skipped then 1 else smooth(seg(p, cfg.Land, cfg.Grab + 0.25))

	local sum = 0
	for _, instance in ipairs({ Lighting, Workspace.CurrentCamera }) do
		if instance then
			for _, colorCorrectionEffect in ipairs(instance:GetChildren()) do
				if
					colorCorrectionEffect:IsA("ColorCorrectionEffect")
					and colorCorrectionEffect.Enabled
					and colorCorrectionEffect ~= mono
					and colorCorrectionEffect ~= self.mono2
				then
					sum += colorCorrectionEffect.Saturation
				end
			end
		end
	end
	local saturation = -alpha * (sum + 1)
	mono.Saturation = math.clamp(saturation, -1, 1)
	if self.mono2 then self.mono2.Saturation = math.clamp(saturation - mono.Saturation, -1, 1) end
	mono.Contrast = 0.3 * alpha
	mono.Brightness = -0.1 * alpha
	mono.TintColor = white:Lerp(rgb(226, 230, 244), alpha)
end

function EggStrikeSecret:_creatureBox()
	local reveal = self.reveal
	local model = reveal and reveal.model
	if model and model.Parent then
		local cframe, size = model:GetBoundingBox()
		return cframe.Position, math.max(size.X, size.Y, size.Z)
	end
	return nil, 0
end

function EggStrikeSecret:_stepPulse()
	if not self.preT0 or self.colorBack then return end
	local now = os.clock()
	local clamp01_2 = clamp01((now - self.preT0) / math.max(self.preUnveil, 0.1))
	local position, v = self:_creatureBox()
	if not position then return end
	local max = math.max(self.k, v / 6)
	if not self.pulseL then
		local attachment = Instance.new("Attachment")
		attachment.Parent = self.fx.anchor
		local pointLight = Instance.new("PointLight")
		pointLight.Color = white
		pointLight.Shadows = false
		pointLight.Brightness = 0
		pointLight.Parent = attachment
		self.pulseA = attachment
		self.pulseL = pointLight
		self.ctx.sfx:Play("charge", { vol = 0.5, speed = 0.8, maxLen = self.preUnveil + 0.05 })
		self.nextP = 0
	end
	self.pulseA.WorldCFrame = CFrame.new(position)
	self.pulseL.Range = v * 1.6 + 6
	self.pulseL.Brightness = 0.5 + 3.5 * clamp01_2 * clamp01_2
	if now >= (self.nextP or 0) then
		self.nextP = now + (0.07 - 0.04 * clamp01_2)
		self:_inward(position, v * (0.9 + 0.5 * math.random()), white, max, math.random() < 0.6 and "streak" or "mote")
		if math.random() < 0.35 then
			self:_inward(position, v * 1.1, self.pal.shadow, max, "dust")
		end
	end
end

function EggStrikeSecret:_colorReturn()
	if self.colorBack then return end
	self.colorBack = true
	local mono = self.mono
	local position, v = self:_creatureBox()
	local worldPoint = position or self.stand + Vector3.new(0, 3, 0)
	v = math.max(v, 4)
	local max = math.max(self.k, v / 6)
	if self.pulseL then
		TweenService:Create(self.pulseL, TweenInfo.new(0.5), { Brightness = 0 }):Play()
	end

	self:_flash(worldPoint, white, v * 2.2 + 12, 6, 0.7)

	local sum = Vector3.new(worldPoint.X, self.stand and self.stand.Y or self.gy, worldPoint.Z) + Vector3.new(0, 0.4, 0)
	for i = 0, 35 do
		local angle = i / 36 * math.pi * 2
		local vector3 = Vector3.new(math.cos(angle), 0.04, math.sin(angle))
		local color = Color3.fromHSV(i / 36, 0.75, 1)
		self.fx:emit(Aim(sum + vector3 * v * 0.3, vector3), {
			Texture = Tex.DustSoft, LightEmission = 0.7, LightInfluence = 0, Brightness = 2.2, Color = ColorSequence.new(color),
			Size = NS({ { 0, max * 0.8 }, { 0.4, max * 2.4 }, { 1, max * 3.2 } }), Transparency = NS({
				{ 0, 0.5 },
				{ 0.3, 0.45 },
				{ 1, 1 },
			}),
			Lifetime = NumberRange.new(0.7, 0.9), Speed = NumberRange.new(22, 30), Drag = 2.2, Rotation = NumberRange.new(0, 360),
		}, 1)
	end
	self:_streaks(worldPoint, Vector3.yAxis, white, max, 30, 16, 180)

	local currentCamera = Workspace.CurrentCamera
	if currentCamera and self.ctx.gui then
		local viewportPoint = currentCamera:WorldToViewportPoint(worldPoint)
		local secretFlare = Instance.new("Frame")
		secretFlare.Name = "SecretFlare"
		secretFlare.AnchorPoint = Vector2.new(0.5, 0.5)
		secretFlare.Position = UDim2.fromOffset(viewportPoint.X, viewportPoint.Y)
		secretFlare.Size = UDim2.new(1.4, 0, 0, 3)
		secretFlare.BackgroundColor3 = white
		secretFlare.BorderSizePixel = 0
		secretFlare.ZIndex = 2
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 0.6),
			NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(0.65, 0.6), NumberSequenceKeypoint.new(1, 1),
		})
		uiGradient.Parent = secretFlare
		secretFlare.Parent = self.ctx.gui
		TweenService:Create(secretFlare, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(2.2, 0, 0, 1),
			BackgroundTransparency = 1,
		}):Play()
		task.delay(0.6, function() secretFlare:Destroy() end)
		self.flare = secretFlare
	end
	self.ctx.cam:Shake(0.12, 0.3)
	pcall(function() self:_snd("secColor", { { "ruptureBoom", { vol = 0.35, speed = 1.25 } } }) end)

	if self.mono2 then
		local mono2 = self.mono2
		self.mono2 = nil
		local tween = TweenService:Create(mono2, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Saturation = 0,
		})
		tween:Play()
		tween.Completed:Connect(function() mono2:Destroy() end)
	end
	if mono and mono.Parent then
		TweenService:Create(
			mono,
			TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Saturation = 0.35, Contrast = 0.12, Brightness = 0.12, TintColor = white }
		):Play()
		task.delay(0.45, function()
			if mono.Parent then
				local tween = TweenService:Create(
					mono,
					TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ Saturation = 0, Contrast = 0, Brightness = 0 }
				)
				tween:Play()
				tween.Completed:Connect(function()
					if mono.Parent then mono:Destroy() end
				end)
			end
		end)
	end
end

function EggStrikeSecret:_shots(p: number)
	local v, v2, v3 = EggStrike._shots(self, p)
	local cfg = self.ctx.cfg
	local k = self.k
	local product = 0.16 * smooth(seg(p, cfg.Land, cfg.Grab)) * (1 - smooth(seg(p, cfg.Grab, cfg.Brace + 0.3)))
	local result = seg(p, cfg.Heave, cfg.Yank)
	local product2 = smooth(result) * (1 - smooth(seg(p, cfg.Free + 0.05, cfg.Free + 0.6)))
	v = v:Lerp(v2, product + 0.24 * product2) - Vector3.yAxis * (0.9 * k * product2)
	if p >= cfg.Free and p < cfg.Free + 0.32 then
		v3 -= math.sin(math.pi * seg(p, cfg.Free, cfg.Free + 0.32)) * 8
	end

	local result2 = seg(p, cfg.LevStart - 0.2, cfg.SilenceAt)
	local smoothed = smooth(result2)
	if smoothed > 0 then
		local difference = v - v2
		local extraLift = self.extraLift or 0
		v2 += Vector3.yAxis * extraLift * 0.7
		v = v2 + difference * (1 + 0.55 * smoothed) + Vector3.yAxis * (1.6 * k * smoothed)
		v3 += 3 * smoothed
	end
	return v, v2, v3
end

function EggStrikeSecret:Step(p: number, dt: number)
	if not self.skipped then
		local success, result = pcall(self._secret, self, p, dt)
		if not success then
			warn("[EggStrikeSecret]", result)
			self.extraTilt = nil
		end
		self:_stepFlows()
	end
	self:_stepFrags(dt)
	self:_stepMono(p)
	self:_stepPulse()
	EggStrike.Step(self, p, dt)
end

function EggStrikeSecret:Skip(flag: boolean?)
	self:_freezeFx(false)
	for _, frag in ipairs(self.frags) do
		if frag.part then frag.part.LocalTransparencyModifier = 1 end
		frag.r.gone = true
	end
	self.frags = {}
	EggStrikeTier.Skip(self, flag)
end

function EggStrikeSecret:Destroy()
	if self.mono then
		self.mono:Destroy()
		self.mono = nil
	end
	if self.mono2 then
		self.mono2:Destroy()
		self.mono2 = nil
	end
	if self.impactCC2 and self.impactCC2.Parent then self.impactCC2:Destroy() end
	if self.flare and self.flare.Parent then self.flare:Destroy() end
	self.frags = {}
	EggStrikeTier.Destroy(self)
end

return EggStrikeSecret