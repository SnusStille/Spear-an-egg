local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local RarityRatingConfig = require(Shared:WaitForChild("RarityRatingConfig"))
local Assets = ReplicatedStorage:WaitForChild("Assets")
local parent = script.Parent.Parent
local CreatureReveal = require(parent:WaitForChild("CreatureReveal"))
local PetShowcase = require(parent:WaitForChild("PetShowcase"))
local RarityReveal = require(parent:WaitForChild("RarityReveal"))
local CineAudio = require(parent:WaitForChild("CineAudio"))

local startAts = { RevealTickA = 0.045, RevealTickB = 0.025, RevealFinal = 0.06 }

task.spawn(function()
	local sounds = {}
	for k in pairs(startAts) do
		if CineAudio.IDS and CineAudio.IDS[k] then
			local sound = Instance.new("Sound")
			sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
			sound.SoundId = CineAudio.IDS[k]
			table.insert(sounds, sound)
		end
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(sounds) end)
	for _, sound in ipairs(sounds) do
		sound:Destroy()
	end
end)
local RewardCard = require(parent:WaitForChild("RewardCard"))
local CreatureScale = require(Shared:WaitForChild("CreatureScale"))
local VisualMutation = require(Shared:WaitForChild("VisualMutation"))
local AwakeningConfig = require(Shared:WaitForChild("AwakeningConfig"))
local MutationBeats = require(script.Parent:WaitForChild("MutationBeats"))
local StrikeFx = require(script.Parent:WaitForChild("StrikeFx"))

local CineReveal = {}
CineReveal.__index = CineReveal

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)

local color = Color3.fromRGB(10, 8, 18)
local color2 = Color3.fromRGB(226, 232, 255)
local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local function easeOutCubic(p)
	p = clamp01(p)
	return 1 - (1 - p) ^ 3
end

local function label(parent, text: string, textSize: number, textColor: Color3, color: Color3, thickness: number)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Font = FredokaOne
	textLabel.Text = text
	textLabel.TextSize = textSize
	textLabel.TextColor3 = textColor
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = thickness
	uiStroke.Color = color
	uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	uiStroke.Parent = textLabel
	textLabel.Parent = parent
	return textLabel
end

function CineReveal.new(ctx)
	local self = setmetatable({}, CineReveal)
	self.ctx = ctx
	self.hatch = ctx.hatch
	self.t0 = os.clock()
	self.style = ctx.style == "classic" and "classic" or "new"
	local pets = Assets:FindFirstChild("Pets")
	local hatch = ctx.hatch
	local model = hatch and type(hatch.Model) == "string" and pets and pets:FindFirstChild(hatch.Model)
	if model and model:IsA("Model") then
		local clone = model:Clone()
		for _, part in ipairs(clone:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Anchored = true
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false
			end
		end
		self.model = clone

		self.useBeats = AwakeningConfig.Universal == true
			and ctx.noBeats ~= true
			and self.style == "classic"
			and AwakeningConfig.HasMutation(hatch)

		if not self.useBeats then
			pcall(CreatureScale.ApplySize, clone, CreatureScale.SizeOf(hatch), "Reveal")
		end

		if not self.useBeats and VisualMutation.VisualOf(hatch) ~= "Normal" then
			task.spawn(function()
				if
					VisualMutation.Apply(clone, hatch.PetId, VisualMutation.VisualOf(hatch))
					and not self.dead
					and clone.Parent
				then
					VisualMutation.SetHero(clone, hatch.PetId, true)
				end
			end)
		end
		self.base = clone:GetScale()
		local _, size = clone:GetBoundingBox()
		self.size = size
		if CreatureReveal.Supports(clone) then
			local silentCreature = false
			pcall(function()
				local MutationConfig = require(
					game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("MutationConfig")
				)
				local mutation = type(hatch.Mutation) == "table" and hatch.Mutation or nil
				local result = PetConfig.Get(hatch.PetId)
				silentCreature = MutationConfig.SilentCreature(
					mutation and mutation.Size,
					result and result.WorldId or hatch.WorldId
				)
			end)
			self.reveal = CreatureReveal.New(clone, {
				folder = ctx.folder,
				scale = self.base,
				sound = not silentCreature,
			})
		end
		local rarity = PetConfig.GetRarity(hatch.Rarity)

		self.directed = self.style == "classic" and self.reveal ~= nil

		self.v2 = self.directed and AwakeningConfig.UsesV2(hatch)
		if self.directed then
			local revealSilhouette = Instance.new("Highlight")
			revealSilhouette.Name = "RevealSilhouette"
			revealSilhouette.DepthMode = Enum.HighlightDepthMode.Occluded
			revealSilhouette.FillColor = color
			revealSilhouette.FillTransparency = 0
			revealSilhouette.OutlineColor = color2
			revealSilhouette.OutlineTransparency = 0.12
			revealSilhouette.Adornee = clone
			revealSilhouette.Parent = ctx.folder
			self.sil = revealSilhouette
			self.eyesOff = {}
			for _, eyeGlow in ipairs(self.reveal.eyeGlows or {}) do
				if eyeGlow.Enabled then
					eyeGlow.Enabled = false
					table.insert(self.eyesOff, eyeGlow)
				end
			end
			for _, eyeLight in ipairs(self.reveal.eyeLights or {}) do
				if eyeLight.Enabled then
					eyeLight.Enabled = false
					table.insert(self.eyesOff, eyeLight)
				end
			end
		end
		if hatch.Rarity == "Secret" and not self.directed then
			self:_secretLook()
		end

		if self.style == "classic" and self.reveal then
			clone:ScaleTo(self.base * 0.12)
			clone:PivotTo(CFrame.new(ctx.from))
			clone.Parent = ctx.folder

			self.showcase = PetShowcase.New(self.reveal, {
				from = ctx.from, stand = ctx.stand, view = ctx.fwd, color =
					if hatch.Rarity == "Secret" then white else rarity and rarity.Color or white,
				folder = ctx.folder, band = RewardCard.Band(), holdAfterLand = self.directed, calm = self.directed, stationary = ctx.stationary == true,
			})
			self.showcase:Start()
			if not self.directed then
				self.atmo = RewardCard.Atmosphere({
					gui = ctx.gui,
					folder = ctx.folder,
					model = clone,
					rarity = hatch.Rarity,
				})
			end
			if self.useBeats then
				local success, result = pcall(MutationBeats.new, {
					hatch = hatch, model = clone, reveal = self.reveal, showcase = self.showcase, gui = ctx.gui,
					folder = ctx.folder, sfx = ctx.sfx, uiScale = ctx.uiScale or 1, base = self.base, compact = ctx.compactBeats, silhouette = self.sil,
				})
				if success and result then
					self.beats = result
				else
					warn("[CineReveal] mutation beats failed, showing the final creature:", result)
				end
			end
		else
			self.style = "new"
			local preset = self.reveal and self.reveal.preset or {}
			self.trim = preset.HatchTrim or 0
			clone:ScaleTo(self.base * (ctx.instant and 1 or 0.15))
			self.shown = if ctx.instant then 1 else 0.15
			self:_place(if ctx.instant then ctx.stand else ctx.from, 0)
			clone.Parent = ctx.folder
			if self.reveal then self.reveal:Start({ trim = self.trim, hold = not ctx.instant }) end
			if ctx.instant then
				self.landed = true
				self.landT = 0
			end
		end
	end
	if self.useBeats and not self.beats and self.model then
		pcall(CreatureScale.ApplySize, self.model, CreatureScale.SizeOf(self.hatch), "Reveal")
		if self.reveal then self.reveal.finalScale = self.model:GetScale() end
		if VisualMutation.VisualOf(self.hatch) ~= "Normal" then
			local model2, hatch2 = self.model, self.hatch
			task.spawn(function()
				if
					VisualMutation.Apply(model2, hatch2.PetId, VisualMutation.VisualOf(hatch2))
					and not self.dead
					and model2.Parent
				then
					VisualMutation.SetHero(model2, hatch2.PetId, true)
				end
			end)
		end
		self.useBeats = false
	end
	if self.style == "classic" then
		self:_classicBurst()

		if not self.directed then
			if self.beats then return self end

			if ctx.instant then
				self:ShowCard()
			else
				task.delay(0.35, function()
					if not self.dead then self:ShowCard() end
				end)
			end
		end
	elseif ctx.instant then
		self:ShowCard()
	end
	return self
end

function CineReveal:_classicBurst()
	local ctx = self.ctx
	local gui = ctx.gui
	local uiScale = ctx.uiScale or 1
	local reducedMotion = false
	pcall(function() reducedMotion = UserSettings():GetService("UserGameSettings").ReducedMotion end)

	if not ctx.instant and ctx.noFlash then
		if not ctx.noBurst then CineAudio.Play("Burst", { vol = 0.95, life = 1.6 }) end
		CineAudio.Play("Hatch", { vol = 0.75 })
	elseif not ctx.instant then
		local hatchFlash = Instance.new("Frame")
		hatchFlash.Name = "HatchFlash"
		hatchFlash.BorderSizePixel = 0
		hatchFlash.Size = UDim2.fromScale(1, 1)
		local rarity = self.hatch and PetConfig.GetRarity(self.hatch.Rarity)
		if rarity and (rarity.Order or 0) >= 4 then
			hatchFlash.BackgroundColor3 = rarity.Color:Lerp(white, 0.55)
		else
			hatchFlash.BackgroundColor3 = white
		end
		hatchFlash.BackgroundTransparency = 1 - (reducedMotion and 0.248 or 0.62)
		hatchFlash.ZIndex = 40
		hatchFlash.Parent = gui
		TweenService:Create(hatchFlash, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1,
		}):Play()
		task.delay(0.6, function() hatchFlash:Destroy() end)

		local currentCamera = workspace.CurrentCamera
		local viewportPoint = currentCamera:WorldToViewportPoint(ctx.from)
		local rarity2 = self.hatch and PetConfig.GetRarity(self.hatch.Rarity)
		local color = (rarity2 and rarity2.Color or white):Lerp(white, 0.4)
		local hatchRing = Instance.new("Frame")
		hatchRing.Name = "HatchRing"
		hatchRing.AnchorPoint = Vector2.new(0.5, 0.5)
		hatchRing.Position = UDim2.fromOffset(viewportPoint.X, viewportPoint.Y)
		hatchRing.Size = UDim2.fromOffset(0, 0)
		hatchRing.BackgroundTransparency = 1
		hatchRing.ZIndex = 39
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.5, 0)
		uiCorner.Parent = hatchRing
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color = color
		uiStroke.Thickness = 18
		uiStroke.Parent = hatchRing
		hatchRing.Parent = gui
		local v = 1300 * uiScale
		TweenService:Create(hatchRing, TweenInfo.new(0.55, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(v, v),
		}):Play()
		TweenService:Create(uiStroke, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Transparency = 1,
			Thickness = 2,
		}):Play()
		task.delay(0.6, function() hatchRing:Destroy() end)
		CineAudio.Play("Burst", { vol = 0.95, life = 1.6 })
		CineAudio.Play("Hatch", { vol = 0.75 })
	end

	self:_rarityCue(self.directed)
end

local fn, fn2

function CineReveal:_rarityCue(directed: boolean?)
	local ctx = self.ctx

	local scene = self.hatch and require(game:GetService("ReplicatedStorage").Shared.HatchCineConfig).Scene(self.hatch)
	if scene == "Legendary" then
		CineAudio.Play("Legendary", { vol = 0.55, life = 4.2, fadeOut = 1.8 })
	elseif scene == "Mythic" then
		CineAudio.Play("MythicChoir", { vol = 0.6, life = 6, fadeOut = 2.4 })
	elseif scene ~= "Secret" and not directed then
		fn(self)
		fn2(
			self,
			CineAudio.Play("RevealFinal", {
				vol = 1.4,
				delay = if ctx.instant then 0 else 0.2,
				startAt = startAts.RevealFinal,
			})
		)
	end

	if not directed then self:_aura() end
end

function CineReveal:_aura()
	local ctx = self.ctx
	if self.model and not self.aura then
		local rarity = self.hatch and PetConfig.GetRarity(self.hatch.Rarity)
		local _, size = self.model:GetBoundingBox()
		local y = size.Y
		local max = math.max(size.X, size.Z)
		local petAura = Instance.new("Part")
		petAura.Name = "PetAura"
		petAura.Anchored = true
		petAura.CanCollide = false
		petAura.CanQuery = false
		petAura.CanTouch = false
		petAura.Transparency = 1
		petAura.Size = Vector3.new(max * 0.9 + 1, y * 0.6, max * 0.9 + 1)
		petAura.CFrame = CFrame.new(ctx.stand)
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(0, y * 0.3, 0)
		attachment.Parent = petAura
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		particleEmitter.Color = ColorSequence.new(white, if rarity then rarity.Color else white)
		particleEmitter.LightEmission = 1
		particleEmitter.LightInfluence = 0
		particleEmitter.Shape = Enum.ParticleEmitterShape.Cylinder
		particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		particleEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.3, 0.32),
			NumberSequenceKeypoint.new(1, 0),
		})
		particleEmitter.Lifetime = NumberRange.new(1.2, 2)
		particleEmitter.Speed = NumberRange.new(0.6, 1.4)
		particleEmitter.EmissionDirection = Enum.NormalId.Top
		particleEmitter.Rate = RewardCard.Accent(RarityReveal.Style(self.hatch and self.hatch.Rarity).Tier).aura
		particleEmitter.Parent = attachment
		petAura.Parent = ctx.folder
		self.aura = petAura
	end
end

function CineReveal:_secretLook()
	local model, hatch = self.model, self.hatch
	if not model then return end
	local highlight = Instance.new("Highlight")
	highlight.FillColor = white
	highlight.FillTransparency = if hatch.Prototype then 0.55 else 0.86
	highlight.OutlineColor = white
	highlight.OutlineTransparency = 1
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Parent = model
	if hatch.Prototype then
		for _, part in ipairs(model:GetDescendants()) do
			if part:IsA("BasePart") then
				local _, _, value = part.Color:ToHSV()
				part.Color = Color3.fromHSV(0, 0, value)
			end
		end
	end
end

function CineReveal:_unveil()
	if self.unveiled or self.dead then return end
	self:_finalHit()
	if self.ctx.onUnveil and not self.unveilNotified then
		self.unveilNotified = true
		pcall(self.ctx.onUnveil)
	end
	if self.v2 then
		local success, result = pcall(self._unveil2, self)
		if success then return end
		warn("[CineReveal] payoff failed, using the plain unveil:", result)
		self.unveiled = false
	end
	self.unveiled = true
	local ctx, hatch = self.ctx, self.hatch
	if self.sil then
		local sil = self.sil
		sil.FillColor, sil.FillTransparency = white, 0
		sil.OutlineColor, sil.OutlineTransparency = color2, 1
		TweenService:Create(sil, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			FillTransparency = 1,
		}):Play()
		TweenService:Create(sil, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			OutlineTransparency = 1,
		}):Play()
		task.delay(0.85, function()
			if sil.Parent then sil:Destroy() end
		end)
		self.sil = nil
	end
	for _, v in ipairs(self.eyesOff or {}) do
		pcall(function() v.Enabled = true end)
	end
	self.eyesOff = nil
	if hatch and hatch.Rarity == "Secret" then self:_secretLook() end
	if self.showcase then self.showcase:Unveil() end

	local reducedMotion = false
	pcall(function() reducedMotion = UserSettings():GetService("UserGameSettings").ReducedMotion end)
	local unveilFlash = Instance.new("Frame")
	unveilFlash.Name = "UnveilFlash"
	unveilFlash.BorderSizePixel = 0
	unveilFlash.Size = UDim2.fromScale(1, 1)
	unveilFlash.BackgroundColor3 = white
	unveilFlash.BackgroundTransparency = if reducedMotion then 0.88 else 0.7
	unveilFlash.ZIndex = 39
	unveilFlash.Parent = ctx.gui
	TweenService:Create(unveilFlash, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 1,
	}):Play()
	task.delay(0.45, function() unveilFlash:Destroy() end)

	if self.model then
		self.atmo = RewardCard.Atmosphere({
			gui = ctx.gui,
			folder = ctx.folder,
			model = self.model,
			rarity = hatch and hatch.Rarity,
		})
	end
	self:_aura()
	self:ShowCard()
end

function CineReveal:_unveil2()
	self.unveiled = true
	local ctx, hatch = self.ctx, self.hatch
	local model = self.model
	local mutation = hatch and hatch.Mutation
	local MutationConfig = require(Shared:WaitForChild("MutationConfig"))
	local v = (type(mutation) == "table" and MutationConfig.GetSize(mutation.Size).Order or 1) - 1
	local v2 = (type(mutation) == "table" and MutationConfig.GetVisual(mutation.Visual).Order or 1) - 1
	local payS = if v + v2 == 0 then 0 else math.clamp((v + v2) / 8, 0.2, 1)
	self.payS = payS
	local rarity = hatch and PetConfig.GetRarity(hatch.Rarity)
	local visual = type(mutation) == "table" and AwakeningConfig.Visuals[mutation.Visual]
	local colors

	if visual then
		colors = visual.Colors
	else
		colors = { white, (rarity and rarity.Color or white):Lerp(white, 0.35) }
	end
	local v3 = if visual then visual.Glow else (rarity and rarity.Color or white):Lerp(white, 0.5)

	if self.sil then
		local sil = self.sil
		sil.FillColor, sil.FillTransparency = v3:Lerp(white, 0.55), 0
		sil.OutlineColor = v3
		sil.OutlineTransparency = 0
		TweenService:Create(sil, TweenInfo.new(payS * 0.15 + 0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			FillTransparency = 1,
		}):Play()
		TweenService:Create(sil, TweenInfo.new(payS * 0.3 + 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			OutlineTransparency = 1,
		}):Play()
		task.delay(1, function()
			if sil.Parent then sil:Destroy() end
		end)
		self.sil = nil
	end
	for _, v4 in ipairs(self.eyesOff or {}) do
		pcall(function() v4.Enabled = true end)
	end
	self.eyesOff = nil
	if self.showcase then self.showcase:Unveil() end

	if model and model.Parent then
		local strikeFx = StrikeFx.new(ctx.folder)
		self.payFx = strikeFx
		local cframe, size = model:GetBoundingBox()
		local v4 = math.max(size.X, size.Z) * 0.5
		local y = size.Y
		local position = cframe.Position
		local vector3 = Vector3.new(position.X, position.Y - y / 2, position.Z)
		local colorSequenceKeypoints = {}
		for i, color in ipairs(colors) do
			table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new((i - 1) / math.max(#colors - 1, 1), color))
		end
		if #colorSequenceKeypoints == 1 then
			table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(1, colors[1]))
		end
		local colorSequence = ColorSequence.new(colorSequenceKeypoints)
		local ns = StrikeFx.NS
		local tex = StrikeFx.Tex
		local max = math.max(v4, y * 0.35)
		strikeFx:emit(CFrame.new(position), {
			Texture = tex.Glint, LightEmission = 1, LightInfluence = 0, Brightness = 6, Color = ColorSequence.new(v3:Lerp(white, 0.7)),
			Size = ns({ { 0, max * 0.5 }, { 0.3, max * (payS * 1.6 + 2) }, { 1, max * 0.4 } }), Transparency = ns({
				{ 0, 0.1 },
				{ 1, 1 },
			}),
			Lifetime = NumberRange.new(0.12), Speed = NumberRange.new(0.001), Rotation = NumberRange.new(-8, 8), ZOffset = 2,
		}, 1)
		strikeFx:emit(CFrame.new(position), {
			Texture = tex.DustSoft, LightEmission = 0.7, LightInfluence = 0, Brightness = 2, Color = colorSequence,
			Size = ns({ { 0, max * 1.4 }, { 1, max * (payS * 1.6 + 3.2) } }), Transparency = ns({
				{ 0, 0.5 - payS * 0.2 },
				{ 1, 1 },
			}),
			Lifetime = NumberRange.new(payS * 0.2 + 0.45), Speed = NumberRange.new(0.001), Rotation = NumberRange.new(0, 360), ZOffset = -1,
		}, 2)
		strikeFx:emit(CFrame.new(position), {
			Texture = tex.Streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(-90), LightEmission = 1,
			LightInfluence = 0, Brightness = 2.2,
			Color = colorSequence,
			Size = ns({ { 0, math.clamp(max * 0.3, 0.25, 4) }, { 1, math.clamp(max * 0.06, 0.05, 0.8) } }), Squash = ns({
				{ 0, -1.8 },
				{ 1, -0.7 },
			}),
			Transparency = ns({ { 0, 0 }, { 1, 1 } }), Lifetime = NumberRange.new(0.3, payS * 0.15 + 0.45), Speed = NumberRange.new(max * 6 + 6, max * (payS * 6 + 10) + 10),
			SpreadAngle = Vector2.new(180, 180), Drag = 4.5, ZOffset = 1,
		}, math.floor(payS * 26 + 10))
		strikeFx:emit(CFrame.new(position), {
			Texture = tex.Glint, LightEmission = 1, LightInfluence = 0, Brightness = 2.4, Color = colorSequence,
			Size = ns({ { 0, 0 }, { 0.15, math.clamp(max * 0.08, 0.12, 1.3) }, { 1, 0 } }), Transparency = ns({
				{ 0, 0 },
				{ 1, 1 },
			}),
			Lifetime = NumberRange.new(1, 1.7), Speed = NumberRange.new(max * 1.5, max * 3.2), SpreadAngle = Vector2.new(180, 180), Drag = 3,
			Acceleration = Vector3.new(0, max * 0.8, 0), Rotation = NumberRange.new(-20, 20),
		}, math.floor(payS * 22 + 8))
		strikeFx:groundPuffs(
			vector3,
			v4 * 0.9,
			math.floor(payS * 6) + 6,
			Color3.fromRGB(236, 226, 204),
			math.clamp(v4 * 0.45, 0.7, 12),
			{
				s0 = 0.6,
				s1 = 2,
				v0 = 3,
				v1 = 6,
				l0 = 0.8,
				l1 = 1.2,
				drag = 3.5,
				tm = 0.3,
			}
		)
		strikeFx:emit(StrikeFx.Aim(vector3 + Vector3.new(0, 0.12, 0), Vector3.yAxis), {
			Texture = tex.Ring, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
			Orientation = Enum.ParticleOrientation.VelocityPerpendicular, LightEmission = 0.5, LightInfluence = 0.4, Brightness = 1.6,
			Color = ColorSequence.new(v3:Lerp(white, 0.4)), Size = ns({ { 0, v4 * 3.2 }, { 1, v4 * (payS + 3.8) } }),
			Transparency = ns({ { 0, 0.3 }, { 1, 0.85 } }), Lifetime = NumberRange.new(0.5), Speed = NumberRange.new(0.001), Rotation = NumberRange.new(0, 360),
		}, 1)
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Transparency = 1
		part.Size = Vector3.new(0.2, 0.2, 0.2)
		part.CFrame = CFrame.new(position)
		part.Parent = ctx.folder
		local pointLight = Instance.new("PointLight")
		pointLight.Color = v3
		pointLight.Range = math.clamp(max * 5 + 10, 12, 60)
		pointLight.Brightness = payS * 2 + 2.5
		pointLight.Shadows = false
		pointLight.Parent = part
		TweenService:Create(
			pointLight,
			TweenInfo.new(payS * 0.3 + 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Brightness = 0 }
		):Play()
		task.delay(1, function() part:Destroy() end)
	end

	self.payT = os.clock()

	if payS > 0 and self.beats then
		pcall(self.beats._sfx, self.beats, "bChime", { speed = 2, vol = payS * 0.4 + 1.1 })
		if payS >= 0.5 then
			pcall(self.beats._sfx, self.beats, "bBoom", { vol = payS * 0.7 + 0.5 })
		end
	end
	if hatch and hatch.Rarity == "Secret" then self:_secretLook() end
	if self.model then
		self.atmo = RewardCard.Atmosphere({
			gui = ctx.gui,
			folder = ctx.folder,
			model = self.model,
			rarity = hatch and hatch.Rarity,
		})
	end
	self:_aura()

	task.delay(payS * 0.35 + 0.35, function()
		if not self.dead then self:ShowCard() end
	end)
end

CineReveal.TICKS = { 0, 0.46, 0.8, 1.05, 1.23, 1.36 }
CineReveal.TICKS_QUICK = { 0, 0.26, 0.44 }
CineReveal.TICK_END, CineReveal.TICK_END_QUICK = 1.59, 0.66
local list = { 0, 2, 4, 5, 7, 9 }

local v = { owner = nil, sounds = {} }
fn = function(owner)
	if v.owner == owner then return end
	for _, sound in ipairs(v.sounds) do
		pcall(CineAudio.FadeOut, sound, 0.06)
	end
	v = { owner = owner, sounds = {} }
end
fn2 = function(owner, sound)
	if sound and v.owner == owner then table.insert(v.sounds, sound) end
end

CineReveal.SETTLE_POP = 0.12
function CineReveal:_cancelTicks(flag: boolean?)
	self.ticksOver = true
	local model, popCur = self.model, self.popCur
	self.popSettleS = nil
	if
		flag
		and not self.dead
		and self.showcase
		and model
		and model.Parent
		and self.popBase
		and popCur
		and (
			math.abs(popCur.a) > 0.001
			or math.abs(popCur.x) > 0.001
			or math.abs(popCur.y) > 0.001
			or math.abs(popCur.r) > 0.0001
		)
	then
		self.popSettleS = {
			base = self.popBase, from = table.clone(popCur), t0 = os.clock(), lastScale = model:GetScale(),
			lastOff = CFrame.new(popCur.x, popCur.y, 0) * CFrame.Angles(0, 0, popCur.r), lastPivot = model:GetPivot(),
		}
	else
		if self.popBase and model and model.Parent then
			pcall(function() model:ScaleTo(self.popBase) end)
		end
		if self.popPivot and model and model.Parent then
			pcall(function() model:PivotTo(self.popPivot) end)
		end
	end
	self.popT = nil
	self.popBase = nil
	self.popPivot = nil
	self.popCur = nil
	self.popFrom = nil
	self.kickT, self.kickShake = nil, false
	if self.tickHL then
		self.tickHL:Destroy()
		self.tickHL = nil
	end
	for _, tickSnd in ipairs(self.tickSnds or {}) do
		pcall(CineAudio.FadeOut, tickSnd, 0.05)
	end
	self.tickSnds = nil
end

function CineReveal:_settleStep()
	local popSettleS = self.popSettleS
	local model = self.model
	if not popSettleS or self.dead or not model or not model.Parent then
		self.popSettleS = nil
		return
	end
	local progress = math.clamp((os.clock() - popSettleS.t0) / CineReveal.SETTLE_POP, 0, 1)
	local remaining = 1 - progress * progress * (3 - progress * 2)

	if math.abs(model:GetScale() - popSettleS.lastScale) < 0.0001 then
		pcall(function() model:ScaleTo(popSettleS.base * (1 + popSettleS.from.a * remaining)) end)
		popSettleS.lastScale = model:GetScale()
	end
	local pivot = model:GetPivot()
	local v = if pivot == popSettleS.lastPivot then pivot * popSettleS.lastOff:Inverse() else pivot
	local cframe = CFrame.new(popSettleS.from.x * remaining, popSettleS.from.y * remaining, 0)
		* CFrame.Angles(0, 0, popSettleS.from.r * remaining)
	pcall(function() model:PivotTo(v * cframe) end)
	popSettleS.lastPivot = model:GetPivot()
	popSettleS.lastOff = cframe
	if progress >= 1 then self.popSettleS = nil end
end

function CineReveal:_ticksDone(amount: number, flag: boolean): boolean
	if self.ticksOver then return true end
	if self.skipTicks then
		self:_cancelTicks()
		return true
	end
	if self.hatch and self.hatch.Rarity == "Secret" or not self.model then
		self.ticksOver = true
		return true
	end
	if self.tickT then
		self.tickT += amount
	else
		fn(self)
		self.tickT, self.tickN = 0, 0
		self.tickList = if flag then CineReveal.TICKS_QUICK else CineReveal.TICKS
		self.tickEnd = if flag then CineReveal.TICK_END_QUICK else CineReveal.TICK_END
		pcall(function()
			self.tickReduced = UserSettings():GetService("UserGameSettings").ReducedMotion
		end)
		pcall(function()
			self.tickReduced = self.tickReduced or game:GetService("GuiService").ReducedMotionEnabled
		end)
		local revealTickFlash = Instance.new("Highlight")
		revealTickFlash.Name = "RevealTickFlash"
		revealTickFlash.Adornee = self.model
		revealTickFlash.DepthMode = Enum.HighlightDepthMode.Occluded
		revealTickFlash.FillColor, revealTickFlash.OutlineColor = color, Color3.fromRGB(255, 190, 40)
		revealTickFlash.FillTransparency, revealTickFlash.OutlineTransparency = 0, 1
		revealTickFlash.Parent = self.ctx.folder
		self.tickHL = revealTickFlash
	end

	local tickList = self.tickList
	while self.tickN < #tickList and self.tickT >= tickList[self.tickN + 1] do
		self.tickN += 1
		self:_tick(self.tickN, #tickList)
	end

	if self.popT and self.popBase and self.model and self.model.Parent then
		local elapsed = os.clock() - self.popT

		local function ss(value)
			value = math.clamp(value, 0, 1)
			return value * value * (3 - 2 * value)
		end

		local popA, v, v2, v3 = self.popA or 0, 0, 0, 0
		if self.popVertical then
			v2 = (self.popK or 1) * math.clamp((self.popH or 6) * 0.05, 0.3, 6)
		else
			local popSide = self.popSide or 1
			v = popSide * (self.popW or 4) * 0.05
			v3 = -popSide * math.rad(5)
		end
		local popFrom = self.popFrom or { a = 0, x = 0, y = 0, r = 0 }
		local popCur = self.popCur or { a = 0, x = 0, y = 0, r = 0 }
		if elapsed < 0.06 then
			local result = ss(elapsed / 0.06)
			popCur.a, popCur.x, popCur.y, popCur.r = popFrom.a + (popA - popFrom.a) * result, popFrom.x + (v - popFrom.x) * result, popFrom.y + (v2 - popFrom.y) * result, popFrom.r + (v3 - popFrom.r) * result
		else
			local remaining = if elapsed < 0.3 then 1 - ss((elapsed - 0.06) / 0.24) else 0
			popCur.a, popCur.x, popCur.y, popCur.r = popA * remaining, v * remaining, v2 * remaining, v3 * remaining
		end
		self.popCur = popCur
		local scale = self.popBase * (1 + popCur.a)
		if math.abs(scale - self.model:GetScale()) > 0.0001 then
			pcall(function() self.model:ScaleTo(scale) end)
		end
		if self.popPivot then
			local cframe = CFrame.new(popCur.x, popCur.y, 0) * CFrame.Angles(0, 0, popCur.r)
			pcall(function() self.model:PivotTo(self.popPivot * cframe) end)
		end
	end

	if
		not self.finalPre
		and not self.finalPlayed
		and self.tickT >= self.tickEnd - 0.18
		and (not self.hatch or self.hatch.Rarity ~= "Secret")
	then
		self.finalPre = true
		fn(self)
		fn2(self, CineAudio.Play("RevealFinal", { vol = 1.4, startAt = startAts.RevealFinal }))
	end
	if self.tickT >= self.tickEnd then
		self.ticksOver = true
		return true
	end
	return false
end

function CineReveal:_tick(tickN: number, len: number)
	local ratio = tickN / len
	local speed = 2 ^ ((list[tickN] or tickN * 2) / 12)

	local rarity = self.hatch and self.hatch.Rarity
	local popVertical = not (rarity == nil or rarity == "Common" or rarity == "Uncommon" or rarity == "Rare" or rarity == "Epic" or rarity == "Legendary")
	local text = tickN % 2 == 1 and "RevealTickA" or "RevealTickB"
	local sound = CineAudio.Play(text, {
		vol = (ratio * 0.35 + 0.6) * (popVertical and 1.6 or 1),
		speed = speed,
		startAt = startAts[text],
	})
	if sound then
		self.tickSnds = self.tickSnds or {}
		table.insert(self.tickSnds, sound)
		fn2(self, sound)
	end
	if popVertical then
		local text2 = tickN % 2 == 1 and "RevealTickB" or "RevealTickA"
		local sound2 = CineAudio.Play(text2, {
			vol = (ratio * 0.35 + 0.6) * 0.9,
			speed = speed,
			startAt = startAts[text2],
		})
		if sound2 then
			table.insert(self.tickSnds, sound2)
			fn2(self, sound2)
		end
	end
	local tickHL = self.tickHL
	if tickHL and tickHL.Parent then
		tickHL.OutlineTransparency = 0.35 - ratio * 0.35
		TweenService:Create(tickHL, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			OutlineTransparency = 0.85,
		}):Play()
	end
	if self.model and self.model.Parent then
		self.popBase = self.popBase or self.model:GetScale()
		if not self.popPivot then
			self.popPivot = self.model:GetPivot()
			local _, size = self.model:GetBoundingBox()
			self.popW, self.popH = math.max(size.X, size.Z), size.Y
		end

		self.popVertical = popVertical
		self.popSide = if tickN % 2 == 1 then 1 else -1
		self.popFrom = if self.popCur then table.clone(self.popCur) else nil
		self.popT = os.clock()
		self.popK = (ratio * 0.4 + 0.6) * (self.tickReduced and 0.5 or 1)
		self.popA = if popVertical then 0 else (ratio * 0.04 + 0.05) * (self.tickReduced and 0.5 or 1)
	end
	if not self.tickReduced then
		self.kickT = os.clock()
		self.kickA = ratio * 0.035 + 0.04
		self.kickShake = tickN >= len - 1
	end
end

function CineReveal:_finalHit()
	if self.finalPlayed then return end
	self.finalPlayed = true
	self:_cancelTicks(true)
	if self.hatch and self.hatch.Rarity == "Secret" then return end
	if not self.finalPre then
		fn(self)
		fn2(self, CineAudio.Play("RevealFinal", { vol = 1.4, startAt = startAts.RevealFinal }))
	end
end

CineReveal.SILHOUETTE_HOLD = 0.25
CineReveal.SILHOUETTE_HOLD_QUICK = 0.3
CineReveal.PUSH = 0.16
CineReveal.PUSH_TIME = 0.42
CineReveal.PUSH_COUNT = 0.34
CineReveal.SETTLE = 0.3

function CineReveal:Busy(): boolean
	if self.directed and not self.unveiled then return true end
	if self.beats and not self.beats:Done() then return true end
	if self.reveal and not self.reveal:HatchDone() then return true end
	if self.odds and not self.odds.done then return true end
	if not self.card then return true end
	if self.cardHandle and self.cardHandle.Busy() then return true end
	return false
end

function CineReveal:_place(feet: Vector3, p: number)
	local fwd = self.ctx.fwd
	local unit = Vector3.new(-fwd.X, 0, -fwd.Z).Unit
	local cframe = CFrame.lookAt(Vector3.zero, unit) * CFrame.Angles(0, p + math.rad(30), 0)
	self.feet = feet
	self.model:PivotTo(CFrame.new(feet) * cframe)
end

function CineReveal:ShowCard()
	if self.card then return end
	if self.style == "classic" then return self:_classicCard() end
	local ctx = self.ctx
	local hatch = self.hatch
	local gui = ctx.gui
	local uiScale = ctx.uiScale or 1
	local revealCard = Instance.new("Frame")
	revealCard.Name = "RevealCard"
	revealCard.BackgroundTransparency = 1
	revealCard.Size = UDim2.fromScale(1, 1)
	revealCard.Parent = gui
	self.card = revealCard
	if hatch and hatch.Rarity then
		self.title = RarityReveal.Title(revealCard, hatch.Rarity, {
			position = UDim2.fromScale(0.5, 0.075),
			size = 54,
			scale = uiScale,
		})
	end
	local caption = Instance.new("Frame")
	caption.Name = "Caption"
	caption.AnchorPoint = Vector2.new(0.5, 1)
	caption.Position = UDim2.fromScale(0.5, 0.9)
	caption.Size = UDim2.fromOffset(520, 170)
	caption.BackgroundTransparency = 1
	local uiScale2 = Instance.new("UIScale")
	uiScale2.Scale = 0
	uiScale2.Parent = caption
	local yOffset = 0
	if hatch and hatch.IsNew then
		local textLabel = label(caption, "NEW!", 26, white, Color3.fromRGB(150, 20, 60), 3)
		textLabel.Position = UDim2.fromOffset(0, yOffset)
		textLabel.Size = UDim2.new(1, 0, 0, 28)
		textLabel.TextColor3 = Color3.fromRGB(255, 92, 140)
		yOffset += 26
	end
	local textLabel = label(
		caption,
		if hatch then hatch.Name else "Mystery Animal",
		56,
		white,
		Color3.fromRGB(28, 24, 36),
		5
	)
	textLabel.Position = UDim2.fromOffset(0, yOffset)
	textLabel.Size = UDim2.new(1, 0, 0, 60)
	yOffset += 60
	local v = hatch and RarityRatingConfig.ForHatch(hatch)
	if hatch and type(v) == "number" then
		self.odds = RarityReveal.Odds(caption, v, hatch.Rarity, {
			position = UDim2.new(0.5, 0, 0, yOffset + 27),
			size = 46,
			scale = 1,
			delay = 0.25,
			duration = 0.9,
			caption = RarityRatingConfig.CaptionFor(hatch),
		})
		yOffset += 70
	end
	local v2 = ""
	if hatch and hatch.Preview then
		v2 = "TEST PREVIEW - NOT AWARDED"
	elseif hatch then
		local success, displayIncomeText = pcall(PetConfig.GetDisplayIncomeText, hatch.PetId)
		if success and type(displayIncomeText) == "string" then v2 = displayIncomeText end
	end
	if v2 ~= "" then
		local preview = hatch and hatch.Preview
		local textLabel2 = label(
			caption,
			v2,
			if preview then 26 else 46,
			if preview then Color3.fromRGB(255, 120, 120) else Color3.fromRGB(130, 255, 96),
			if preview then Color3.fromRGB(70, 0, 0) else Color3.fromRGB(16, 64, 12),
			4.5
		)
		textLabel2.Position = UDim2.fromOffset(0, yOffset)
		textLabel2.Size = UDim2.new(1, 0, 0, 52)
		yOffset += 54
	end
	caption.Size = UDim2.fromOffset(520, math.max(yOffset, 100))
	caption.Parent = revealCard
	TweenService:Create(uiScale2, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = uiScale * 0.85,
	}):Play()
	if ctx.sfx then ctx.sfx:Play("reveal") end
end

function CineReveal:_classicCard()
	local ctx = self.ctx

	local flag = ctx.oddsExternal == true and not self.beats
	local combined
	if self.beats then
		local success, result = pcall(AwakeningConfig.Odds, self.hatch.Mutation, self.hatch)
		if success and result then combined = result.combined end
	end
	local success, result = pcall(RewardCard.New, ctx.gui, self.hatch, {
		uiScale = ctx.uiScale or 1, oddsExternal = flag and not self.v2, atmo = self.atmo, style2 = self.v2 == true,
		staticOdds = ctx.staticOdds == true and not self.beats
			or self.beats ~= nil and self.v2 == true and combined ~= nil and combined >= 2,
		bottomDelay = if flag then (ctx.oddsDelay or 0.75) + 0.3 else nil, overall = combined,
	})
	if success and result then
		self.cardHandle = result
		self.card = result.root
		self.odds = result.odds
		self.title = result.title
		return
	end
	warn("[CineReveal] reward card failed, using the old card:", result)
	self:_oldCard()
end

function CineReveal:_oldCard()
	local ctx = self.ctx
	local hatch = self.hatch
	local uiScale = ctx.uiScale or 1
	local revealCard = Instance.new("Frame")
	revealCard.Name = "RevealCard"
	revealCard.BackgroundTransparency = 1
	revealCard.Size = UDim2.fromScale(1, 1)
	revealCard.Parent = ctx.gui
	self.card = revealCard
	if hatch and hatch.Rarity then
		self.title = RarityReveal.Title(revealCard, hatch.Rarity, {
			position = UDim2.fromScale(0.5, 0.072),
			size = 54,
			scale = uiScale,
		})
	end
	local caption = Instance.new("Frame")
	caption.Name = "Caption"
	caption.AnchorPoint = Vector2.new(0.5, 1)
	caption.Position = UDim2.fromScale(0.5, 0.93)
	caption.Size = UDim2.fromOffset(520, 160)
	caption.BackgroundTransparency = 1
	local uiScale2 = Instance.new("UIScale")
	uiScale2.Scale = 0
	uiScale2.Parent = caption
	label(caption, if hatch then hatch.Name else "Mystery Animal", 56, white, Color3.fromRGB(28, 24, 36), 5).Size = UDim2.new(1, 0, 0, 60)
	local yOffset = 60
	local v = hatch and RarityRatingConfig.ForHatch(hatch)
	if hatch and type(v) == "number" then
		self.odds = RarityReveal.Odds(caption, v, hatch.Rarity, {
			position = UDim2.new(0.5, 0, 0, yOffset + 27),
			size = 46,
			scale = 1,
			delay = ctx.oddsDelay or 0.3,
			caption = RarityRatingConfig.CaptionFor(hatch),
			static = ctx.staticOdds == true,
		})
		yOffset += 70
	end
	local v2 = ""
	local color = Color3.fromRGB(130, 255, 96)
	local color3 = Color3.fromRGB(16, 64, 12)
	local v3 = 46
	if hatch and hatch.Preview then
		v2 = hatch.Prototype and "PROTOTYPE - TEST ONLY - NOT AWARDED" or "TEST PREVIEW - NOT AWARDED"
		color = Color3.fromRGB(255, 96, 96)
		color3 = Color3.fromRGB(70, 0, 0)
		v3 = 26
	elseif hatch then
		local success, displayIncomeText = pcall(PetConfig.GetDisplayIncomeText, hatch.PetId)
		if success and type(displayIncomeText) == "string" then v2 = displayIncomeText end
	end
	if v2 ~= "" then
		local textLabel = label(caption, v2, v3, color, color3, 4.5)
		textLabel.Position = UDim2.fromOffset(0, yOffset)
		textLabel.Size = UDim2.new(1, 0, 0, 52)
		yOffset += 54
	end
	caption.Size = UDim2.fromOffset(520, math.max(yOffset, 100))
	caption.Parent = revealCard
	TweenService:Create(uiScale2, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = uiScale,
	}):Play()
end

function CineReveal:Step(p: number, p2)
	local landT = os.clock() - self.t0
	if self.showcase then
		self.showcase:Step(p)
		self.reveal:Step()
		if self.popSettleS then self:_settleStep() end

		local beats = self.beats
		local flag = self.showcase.phase ~= "pop" and self.showcase.phase ~= "land"
		if self.directed and not self.unveiled and flag then
			self.holdT = (self.holdT or 0) + p
			local v

			if beats then
				if beats:Done() then self.settleT = (self.settleT or 0) + p end
				v = beats:Done() and (self.settleT or 0) >= (if beats.skipped then 0.05 else CineReveal.SETTLE)
			else
				v = self.holdT >= (if self.ctx.instant then CineReveal.SILHOUETTE_HOLD_QUICK else CineReveal.SILHOUETTE_HOLD)
			end
			if
				v
				and not self:_ticksDone(
					if self.tickT then p else 0,
					beats and beats.skipped or self.ctx.instant == true
				)
			then
				v = false
			end
			if v then
				local preUnveil = self.ctx.preUnveil
				if type(preUnveil) == "number" and preUnveil > 0 then
					if not self.preT then
						self.preT = 0
						if self.ctx.onPreUnveil then pcall(self.ctx.onPreUnveil) end
					end
					self.preT += p
					local preUnveil2
					if beats and beats.skipped or self.ctx.instant then
						preUnveil2 = math.min(preUnveil, 0.6)
					else
						preUnveil2 = preUnveil
					end
					if preUnveil2 <= self.preT then self:_unveil() end
				else
					self:_unveil()
				end
			end
		end
		if beats then
			if not beats.started and flag then
				beats:Begin()

				local oddsTease = self.ctx.gui and self.ctx.gui:FindFirstChild("OddsTease", true)
				if oddsTease and oddsTease:IsA("GuiObject") then
					local uiScale = oddsTease:FindFirstChildOfClass("UIScale")
					if uiScale then
						TweenService:Create(
							uiScale,
							TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In),
							{ Scale = 0 }
						):Play()
					end
					task.delay(0.3, function()
						if oddsTease.Parent then oddsTease.Visible = false end
					end)
				end
			end
			beats:Step(p)
			if not self.directed and beats:Done() and not self.card and not self.dead then
				self:ShowCard()
			end
		end

		local v, v2 = self.showcase:Camera(p2, p)
		local direction = if v and v2 and (v - v2).Magnitude > 0.001 then (v - v2).Unit else nil
		if self.atmo then pcall(self.atmo.Step, p2) end
		if beats and v and v2 then
			if beats.Shot then v, v2 = beats:Shot(v, v2) end
			v = v2 + (v - v2) * beats:ZoomK()
			v += beats:ShakeOffset(v)
			if beats.LookOffset then
				local lookOffset = beats:LookOffset()
				v2 += lookOffset
				v += lookOffset
			end
		end

		if v and v2 and self.directed and not self.unveiled and flag then
			local clamped = 0
			local v3 = CineReveal.PUSH
			if beats and beats.oc and beats.oc.R and beats.oc.start then
				clamped = math.clamp(
					((beats.t or 0) - beats.oc.start) / math.max(0.3, beats.oc.R - beats.oc.start),
					0,
					1
				)
				v3 = CineReveal.PUSH_COUNT
			elseif beats and beats.plan then
				local total = beats.plan.total or 0
				clamped = math.clamp(
					((beats.t or 0) - (total - CineReveal.PUSH_TIME + CineReveal.SETTLE)) / CineReveal.PUSH_TIME,
					0,
					1
				)
			elseif not beats then
				local v4 = if self.ctx.instant then CineReveal.SILHOUETTE_HOLD_QUICK else CineReveal.SILHOUETTE_HOLD
				clamped = math.clamp(((self.holdT or 0) - (v4 - CineReveal.PUSH_TIME)) / CineReveal.PUSH_TIME, 0, 1)
			end
			self.pushK = v3 * clamped * clamped * (3 - clamped * 2)
			if self.pushK > 0 then v = v2 + (v - v2) * (1 - self.pushK) end
		end

		if self.kickT and v and v2 then
			local elapsed = os.clock() - self.kickT

			if elapsed < 0.33 then
				local function ss(value)
					value = math.clamp(value, 0, 1)
					return value * value * (3 - 2 * value)
				end
				local v3 = if elapsed < 0.07 then ss(elapsed / 0.07) else 1 - ss((elapsed - 0.07) / 0.26)
				v = v2 + (v - v2) * (1 - (self.kickA or 0) * v3)
				if self.kickShake then
					local vector = v2 - v
					local magnitude = vector.Magnitude
					local cross = vector:Cross(Vector3.yAxis)
					if cross.Magnitude > 0.001 then
						cross = cross.Unit
						local cross2 = cross:Cross(vector.Unit)
						local v4 = (1 - elapsed / 0.33) ^ 2
						local product = magnitude * 0.0045 * v4
						v += cross * (math.sin(elapsed * math.pi * 2 * 7) * product)
							+ cross2 * (math.sin(elapsed * math.pi * 2 * 5.5 + 1.1) * product * 0.6)
					end
				end
			end
		end
		if self.payT and v and v2 then
			local elapsed = os.clock() - self.payT
			local payS = self.payS or 0
			local v3 = 0.12 + 0.1 * payS
			local pushK = self.pushK or CineReveal.PUSH
			local duration = 1 + 0.3 * payS
			local v4

			if elapsed < 0.26 then
				local progress = elapsed / 0.26
				v4 = -pushK + (pushK + v3) * (1 - (1 - progress) ^ 3)
			elseif elapsed < duration then
				local ratio = (elapsed - 0.26) / (duration - 0.26)
				v4 = v3 * (1 - smooth(ratio))
			else
				v4 = 0
			end
			v = v2 + (v - v2) * (1 + v4)
		end

		local showcase = self.showcase
		if v and v2 and showcase and showcase.minD and showcase.lastC then
			local difference = v - showcase.lastC
			local magnitude = difference.Magnitude
			local v3 = showcase.minD * 1.08
			if magnitude < v3 then
				local v4 = direction
					or (if magnitude > 0.001 then difference / magnitude else Vector3.new(0, 0.2, 1).Unit)
				v = showcase.lastC + v4 * v3
			end
		end
		return v, v2
	end
	if not self.model then
		if not self.card and landT > 0.3 then self:ShowCard() end
		return nil
	end
	local ctx = self.ctx

	if self.landed then
		local difference = landT - (self.landT or 0)
		local product = math.sin(math.pi * clamp01(difference / 0.35))
			* 0.08
			* self.size.Y
			* (1 - clamp01(difference / 0.35))
		self:_place(ctx.stand + Vector3.yAxis * product, 0)
		if not self.card and difference > 0.2 then self:ShowCard() end
	else
		local clamp01_2 = clamp01(landT / 0.75)
		local shown = 0.15 + 0.85 * easeOutCubic(clamp01_2 / 0.8)
		if math.abs(shown - self.shown) > 0.004 then
			self.shown = shown
			self.model:ScaleTo(self.base * math.max(shown, 0.02))
		end
		local alpha = clamp01_2 * clamp01_2 * (3 - 2 * clamp01_2)
		local feet = ctx.from:Lerp(ctx.stand, alpha)
			+ Vector3.yAxis * math.sin(math.pi * clamp01_2) * 1.2
			- Vector3.yAxis * (self.size.Y * shown * 0.5) * (1 - alpha)
		self:_place(feet, math.rad(160) * (1 - easeOutCubic(clamp01_2)))
		if clamp01_2 >= 1 then
			self.landed = true
			self.landT = landT
			self.model:ScaleTo(self.base)
			self.shown = 1
			self:_place(ctx.stand, 0)
			if self.reveal then
				pcall(self.reveal._fx, self.reveal, {
					fx = "dust",
					color = Color3.fromRGB(226, 216, 192),
					count = 14,
					radius = math.max(self.size.X, self.size.Z) * 0.45 + 0.6,
					size = 1.4,
				})
				pcall(self.reveal._fx, self.reveal, {
					fx = "ring",
					color = white,
					radius = math.max(self.size.X, self.size.Z) + 1.5,
					width = 0.35,
					dur = 0.55,
				})
				self.reveal:Resume()
			end
			if ctx.sfx then ctx.sfx:Play("landThud", { vol = 0.35 }) end
		end
	end

	if self.reveal then self.reveal:Step() end

	local v = math.sin(landT * 0.35) * math.rad(14) + math.rad(-10)
	local cframe = CFrame.fromAxisAngle(Vector3.yAxis, v) * ctx.fwd
	if self.reveal then
		local frame, v2 = self.reveal:Frame(p2, cframe, 0, 0.45)
		return frame, v2
	end
	local y = self.size.Y
	local max = math.max(self.size.X, self.size.Z)
	local sum = (self.feet or ctx.stand) + Vector3.yAxis * y * 0.45
	local v2 = math.max(y * 1.6, max * 1.1) + 4
	return sum - cframe * v2 + Vector3.yAxis * v2 * 0.25, sum
end

function CineReveal:EndFx()
	if self.reveal then pcall(function() self.reveal:EndHatchFx() end) end
end

function CineReveal:SkipBeats(): boolean
	local flag = self.tickT ~= nil and not self.ticksOver
	if self.directed and not self.unveiled then
		self.skipTicks = true
		self:_cancelTicks()
	end
	if self.beats and not self.beats:Done() then
		self.beats:Skip()
		return true
	end
	return flag
end

function CineReveal:BeatsRunning(): boolean
	if self.directed and not self.unveiled then return true end
	return self.beats ~= nil and not self.beats:Done()
end

function CineReveal:Destroy()
	self.dead = true
	pcall(self._cancelTicks, self)
	if self.sil then
		self.sil:Destroy()
		self.sil = nil
	end
	if self.beats then
		pcall(self.beats.Destroy, self.beats)
		self.beats = nil
	end
	if self.payFx then
		pcall(self.payFx.Destroy, self.payFx)
		self.payFx = nil
	end
	if self.atmo then
		pcall(self.atmo.Destroy)
		self.atmo = nil
	end
	if self.cardHandle then
		pcall(self.cardHandle.Destroy)
		self.cardHandle = nil
	end
	if self.aura then self.aura:Destroy() end
	if self.reveal then pcall(function() self.reveal:Destroy() end) end
	if self.showcase then pcall(function() self.showcase:Destroy() end) end
	if self.model then self.model:Destroy() end
	if self.odds then pcall(self.odds.Destroy) end
	if self.title then pcall(self.title.Destroy) end
	if self.card then self.card:Destroy() end
end

return CineReveal