local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local parent = script.Parent
local parent2 = parent.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
require(Shared:WaitForChild("RarityRatingConfig"))
local EggMutationLooks = require(Shared:WaitForChild("EggMutationLooks"))
local CreatureReveal = require(parent2:WaitForChild("CreatureReveal"))
local RewardCard = require(parent2:WaitForChild("RewardCard"))
local ClaimPrompt = require(parent2:WaitForChild("ClaimPrompt"))
local HuntNum = require(parent:WaitForChild("HuntNum"))
local HuntUI = require(parent:WaitForChild("HuntUI"))
local Word, HS = HuntUI.Word, HuntUI.HS
local TextService = game:GetService("TextService")
local success, result = pcall(function() return require(Shared:WaitForChild("CreatureScale")) end)
local success2, result2 = pcall(function() return require(Shared:WaitForChild("VisualMutation")) end)
local success3, result3 = pcall(function() return require(Shared:WaitForChild("MutationConfig")) end)

local FredokaOne = Enum.Font.FredokaOne
local color = Color3.fromRGB(18, 18, 22)
local white = Color3.new(1, 1, 1)

local HuntShine = require(script.Parent:WaitForChild("HuntShine"))
local function seg(p, p2, p3): number
	return math.clamp((p - p2) / (p3 - p2), 0, 1)
end
local function smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function outc(value: number): number
	return 1 - (1 - math.clamp(value, 0, 1)) ^ 3
end
local function backOut(value)
	value = math.clamp(value, 0, 1)
	return 1 + 2.9 * (value - 1) ^ 3 + 1.9 * (value - 1) ^ 2
end
local function flat(vector: Vector3)
	local vector3 = Vector3.new(vector.X, 0, vector.Z)
	return if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, -1)
end
local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end
local function stroke(parent, thickness)
	return new(
		"UIStroke",
		{ Color = color, Thickness = thickness or 3, LineJoinMode = Enum.LineJoinMode.Round },
		parent
	)
end

local HuntReveal = {}
HuntReveal.__index = HuntReveal

local ContentProvider = game:GetService("ContentProvider")
local byModel = {}
local function sourceOf(p)
	local pets = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Pets")
	return p and pets and type(p.Model) == "string" and pets:FindFirstChild(p.Model) or nil
end
function HuntReveal.Warm(hatch)
	local source = sourceOf(hatch)
	if not source then return end
	if success2 and result2.VisualOf(hatch) ~= "Normal" then
		task.spawn(function() pcall(result2.Prewarm, hatch.PetId, result2.VisualOf(hatch)) end)
	end
	if byModel[hatch.Model] then return end
	byModel[hatch.Model] = "loading"
	task.spawn(function()
		pcall(function() ContentProvider:PreloadAsync({ source }) end)
		byModel[hatch.Model] = "ready"
	end)
end

function HuntReveal.Live(p)
	if success2 and result2.VisualOf(p) ~= "Normal" then
		task.spawn(function() pcall(result2.Prewarm, p.PetId, result2.VisualOf(p), true) end)
	end
end
function HuntReveal.Ready(h): boolean
	return not sourceOf(h) or byModel[h.Model] == "ready"
end

local function incomeOf(h)
	local mutation = type(h.Mutation) == "table" and h.Mutation or nil
	if
		mutation
		and type(mutation.Income) == "number"
		and mutation.Income == mutation.Income
		and mutation.Income > 0
		and mutation.Income < math.huge
	then
		return mutation.Income, "$" .. NumberFormat.Abbreviate(mutation.Income) .. "/s"
	end
	local success, displayMoneyPerSecond = pcall(PetConfig.GetDisplayMoneyPerSecond, PetConfig.Get(h.PetId))
	local success4, displayIncomeText = pcall(PetConfig.GetDisplayIncomeText, h.PetId)
	return
		if success and type(displayMoneyPerSecond) == "number" then displayMoneyPerSecond else 0,
		if success4 and type(displayIncomeText) == "string" then displayIncomeText else ""
end

function HuntReveal.new(show, _, rite)
	local self = setmetatable({}, HuntReveal)
	if rite then
		self.man = {
			s = 1,
			shape = 1,
			line = 0.25,
			key = 0,
			fill = 0,
			glow = 0,
			embers = 0,
			eyes = 0,
			hide = true,
		}
	end
	self.show = show
	self.t = 0
	local hatch = show.hatch
	self.h = hatch
	HuntReveal.Warm(hatch)
	self.level, self.exceptional = HuntNum.LevelOf(hatch)
	self.big = show.tl.ctx.stomps > 1
	local rarity = PetConfig.GetRarity(hatch.Rarity)
	self.col = rarity and rarity.Color or white
	local egg = show.tl.egg
	local ss = show.tl.SS
	self.ground, self.face = egg.ground, flat(ss.LookVector)
	local hasTier = show.ctx.tier ~= nil
	self.quick = hasTier and not self.big
	self.rite = hasTier and show.tl.riteObj and show.tl.riteObj.kind or nil
	self.hold = if self.quick then 0.52 elseif self.big and not hasTier then 0.95 else 0.7
	self.colorAt = self.hold + (self.rite == "Cosmic" and 1.35 or self.big and 0.55 or 0.22)
	self.wordAt = self.hold + (self.rite == "Cosmic" and 1.95 or self.big and 1.15 or self.quick and 0.5 or 0.85)
	self.cardAt = self.wordAt + (self.quick and 0.2 or self.rite and 1.15 or 0.5)
	if hasTier and not self.rite then
		self.close0, self.close1 = self.hold + (self.big and 0.95 or 0.52), self.hold + (self.big and 2.05 or 1.4)
		self.colorAt = self.close0 + 0.12

		local odds = show.odds
		if odds and odds.mode ~= "gone" then
			self.rollAt = if self.big then 0.5 else 0.3
			self.colorAt = self.rollAt + odds:RollLen()
			local closeDifference = self.close1 - self.close0
			self.close0 = self.colorAt - 0.1
			self.close1 = self.close0 + closeDifference
		end
		self.wordAt = self.close1 + (self.big and 0.55 or 0.25)
		self.cardAt = self.wordAt + (self.big and 0.7 or 0.35)
	end
	if rite then
		self.rite = rite
		self.quick = false
		self.big = true
		self.hold, self.colorAt, self.wordAt, self.cardAt = 1_000_000_000, 1_000_000_000, 1_000_000_000, 1_000_000_000
	end
	local folder = show.ctx.folder
	local pets = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Pets")
	local model = pets and type(hatch.Model) == "string" and pets:FindFirstChild(hatch.Model)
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
		if success then pcall(result.ApplySize, clone, result.SizeOf(hatch), "Reveal") end

		local _, size = clone:GetBoundingBox()
		local y = math.max(1, size.Y)
		if y > 14 then clone:ScaleTo(clone:GetScale() * (math.log(y / 14, 2) * 4.4 + 14) / y) end
		local _, size2 = clone:GetBoundingBox()
		local max = math.max(size2.X, size2.Z)
		if max > 32 then clone:ScaleTo(clone:GetScale() * 32 / max) end

		local scale = clone:GetScale()
		self.model = clone
		self.base = scale
		if success2 and result2.VisualOf(hatch) ~= "Normal" then
			task.spawn(function()
				local visual = result2.VisualOf(hatch)
				for _ = 1, 8 do
					if self.dead then return end
					if result2.Apply(clone, hatch.PetId, visual, true) then
						if not self.dead then result2.SetHero(clone, hatch.PetId, true) end
						return
					end
					task.wait(0.35)
				end
			end)
		end
		if CreatureReveal.Supports(clone) then
			local silent = false
			if success3 then
				pcall(function()
					local mutation = type(hatch.Mutation) == "table" and hatch.Mutation or nil
					local result = PetConfig.Get(hatch.PetId)
					silent = result3.SilentCreature(
						mutation and mutation.Size,
						result and result.WorldId or hatch.WorldId
					)
				end)
			end
			self.cr = CreatureReveal.New(clone, { folder = folder, scale = self.base, sound = not silent })
			self.silent = silent
			local flag = false
			for i, event in ipairs(self.cr.events or {}) do
				if event.fx == "sound" then
					flag = true

					if event.id == 511715134 then
						local clone2 = table.clone(event)
						clone2.at = (self.cr.preset and self.cr.preset.HatchTrim or 0) + (rite and 0.55 or self.colorAt)
						self.roarId = event.id
						self.cr.events[i] = clone2
						self.roars = true
					end
				end
			end
			if hasTier then
				local events = {}
				for _, event in ipairs(self.cr.events or {}) do
					if event.fx ~= "pillar" and event.fx ~= "sunburst" then
						table.insert(events, event)
					end
				end
				self.cr.events = events
			end
			if self.roars then table.sort(self.cr.events, function(a, b) return a.at < b.at end) end
			self.silent = self.silent or flag
		end
		self:_place(1, 0)
		local pivot = clone:GetPivot()
		local lo, hi = Vector3.one * math.huge, Vector3.new(-1, -1, -1) * math.huge
		for _, part in ipairs(clone:GetDescendants()) do
			if part:IsA("BasePart") and part.Transparency < 0.95 then
				local halfSize = part.Size / 2
				for _, v in ipairs({ -1, 1 }) do
					for _, v2 in ipairs({ -1, 1 }) do
						for _, v3 in ipairs({ -1, 1 }) do
							local localPoint = pivot:PointToObjectSpace((
								part.CFrame
								* CFrame.new(v * halfSize.X, v2 * halfSize.Y, v3 * halfSize.Z)
							).Position)
							lo = lo:Min(localPoint)
							hi = hi:Max(localPoint)
						end
					end
				end
			end
		end

		if lo.X < math.huge then
			self.lo = lo
			self.hi = hi
		end
		if rite then
			clone:PivotTo(CFrame.new(self.ground + -Vector3.new(0, 600, 0)))
		else
			clone:ScaleTo(self.base * 0.06)
			self:_place(0.06, 0)
		end
		clone.Parent = folder
		self:_eyes(folder)

		self.hl = new("Highlight", {
			DepthMode = Enum.HighlightDepthMode.Occluded,
			FillColor = self.col:Lerp(Color3.new(), 0.94),
			FillTransparency = 0,
			OutlineColor = if select(2, self.col:ToHSV()) < 0.25 then Color3.fromRGB(110, 170, 255) else self.col,
			OutlineTransparency = 0,
			Adornee = clone,
		}, folder)
		if self.cr and not rite then
			self.cr:Start({ noAutoWalk = true, trim = self.cr.preset and self.cr.preset.HatchTrim or 0 })
		end
	end
	self.lo, self.hi = self.lo or Vector3.new(-2, 0, -2), self.hi or Vector3.new(2, 4, 2)
	self.H = math.max(1, self.hi.Y)
	self.W = math.max(self.hi.X - self.lo.X, self.hi.Z - self.lo.Z, 1)

	if hasTier then
		self.long = smooth(seg((self.hi.Z - self.lo.Z) / math.max(1, self.hi.X - self.lo.X), 1.05, 1.9))
			* (1 - 0.85 * smooth(seg(self.hi.Y / math.max(1, self.hi.Z - self.lo.Z), 1, 1.7)))
	else
		self.long = 0
	end
	local angle = math.rad(30) * self.long
	self.mface = (self.face * math.cos(angle) + self.face:Cross(Vector3.yAxis) * math.sin(angle)).Unit

	local keyAt = new("Part", {
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
		Size = Vector3.new(0.1, 0.1, 0.1),
		CFrame = CFrame.new(self.ground + self.face * (self.W * 0.6 + 7) + Vector3.yAxis * self.H * 0.7),
	}, folder)
	local gp = new("Part", {
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
		Size = Vector3.new(self.W + 6, 1, self.W + 6),
		CFrame = CFrame.new(self.ground + Vector3.new(0, 2.5, 0)),
	}, folder)
	self.gp = gp
	self.glow = new("PointLight", {
		Color = self.col,
		Range = math.clamp(self.W * 0.8 + 11, 14, 36),
		Brightness = 0,
		Shadows = false,
	}, gp)
	self.fill = new("PointLight", {
		Color = self.col:Lerp(white, 0.5),
		Range = math.clamp(self.H * 1.6 + 12, 20, 50),
		Brightness = 0,
		Shadows = false,
	}, new("Part", {
		Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(0.1, 0.1, 0.1),
		CFrame = CFrame.new(
			self.ground
				+ self.face * (self.W * 0.8 + 8)
				+ self.face:Cross(Vector3.yAxis) * -(self.W * 0.7 + 10)
				+ Vector3.yAxis * (self.H * 0.8 + 6)
		),
	}, folder))
	self.embers = new("ParticleEmitter", {
		Texture = "rbxassetid://112127736032554", LightEmission = 1, LightInfluence = 0, Rate = 0, Lifetime = NumberRange.new(1.6, 3), Speed = NumberRange.new(4, 11),
		SpreadAngle = Vector2.new(14, 14),
		EmissionDirection = Enum.NormalId.Top, Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Color = ColorSequence.new(self.col:Lerp(white, 0.55), self.col),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.15, 0.5),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Drag = 0.4, RotSpeed = NumberRange.new(-60, 60),
	}, gp)
	self.keyAt = keyAt
	self.key = new(show.ctx.tier and "SpotLight" or "PointLight", {
		Color = Color3.fromRGB(255, 244, 232),
		Range = math.clamp(self.H * 1.6 + 10, 18, 56),
		Brightness = 0,
		Shadows = false,
	}, keyAt)
	if not rite then show:cue("emerge", { level = self.level, big = self.big }) end
	return self
end

HuntReveal.EYES_ON = false
function HuntReveal:_eyes(_)
	local model = self.model
	local parts = {}
	for _, bone in ipairs(model:GetDescendants()) do
		if bone:IsA("Bone") and (bone.Name == "EyeGlow_L" or bone.Name == "EyeGlow_R") then
			table.insert(parts, bone)
		end
	end
	if #parts == 0 then
		for _, part in ipairs(model:GetDescendants()) do
			if part:IsA("BasePart") and part.Name:find("Eyes") then table.insert(parts, part) end
		end
	end
	self.ey = {}
	local _, size = model:GetBoundingBox()
	local _ = math.clamp(size.Y * 0.12, 1.3, 4)
	for i, part in ipairs(parts) do
		if i > 2 then
			break
		end
		local isBasePart = part:IsA("BasePart")
		table.insert(self.ey, { a = part, one = isBasePart })
	end
end

function HuntReveal:_hid(vector3: Vector3, vector3_2: Vector3): boolean
	local actor = self.show.ctx.actor
	if not actor or not actor.cf or not actor.model then return false end
	self.pz = self.pz or {}
	local difference = vector3_2 - vector3
	for childName, cframe in pairs(actor.cf) do
		local v = self.pz[childName]
		if v == nil then
			local part = actor.model:FindFirstChild(childName)
			v = part and part:IsA("BasePart") and part.Size / 2 or false
			self.pz[childName] = v
		end
		if v and typeof(cframe) == "CFrame" then
			local localPoint = cframe:PointToObjectSpace(vector3)
			local localVector = cframe:VectorToObjectSpace(difference)
			local maxValue, minValue = 0, 1
			for _, key in ipairs({ "X", "Y", "Z" }) do
				local entry, entry2, entry3 = localPoint[key], localVector[key], v[key]
				if math.abs(entry2) < 0.00001 then
					if math.abs(entry) > entry3 then maxValue = 2 end
				else
					local v2, v3 = (-entry3 - entry) / entry2, (entry3 - entry) / entry2
					if v2 > v3 then v2, v3 = v3, v2 end
					maxValue = math.max(maxValue, v2)
					minValue = math.min(minValue, v3)
				end
			end
			if maxValue < minValue then return true end
		end
	end
	return false
end

function HuntReveal:EyeMid()
	local sum, count = Vector3.zero, 0
	for _, v in ipairs(self.ey or {}) do
		sum += if v.one then v.a.Position else v.a.TransformedWorldCFrame.Position
		count += 1
	end
	return if count > 0 then sum / count else self:Head()
end
function HuntReveal:_eyeK(_: number) end

function HuntReveal:Head()
	if self.headB == nil then
		self.headB = false
		if self.model then
			local headB
			for _, bone in ipairs(self.model:GetDescendants()) do
				if bone:IsA("Bone") then
					local name = bone.Name:lower()
					if name == "head" then
						headB = bone
						break
					end

					if not headB and (name == "eye" or name == "core" or name == "body") then
						headB = bone
					end
				end
			end
			self.headB = headB or false
		end
	end
	if self.headB then
		return self.headB.TransformedWorldCFrame.Position
	end
	return self.ground + Vector3.yAxis * self.H * 0.62
end

function HuntReveal:Over()
	local man = self.man
	local v = if man and man.cf then man.cf.Position else self.ground
	return v + Vector3.yAxis * (self.H * (self.stand or 1) * (if man then man.s else 1) + (self.extra or 0) + 0.8)
end
function HuntReveal:Loaded(): boolean
	return self.loaded == true
end
function HuntReveal:Stand(ground: Vector3, vector: Vector3, p: number?)
	local face = flat(vector)
	self.ground = ground
	self.face = face
	local angle = math.rad(p or 30 * self.long)
	self.mface = (self.face * math.cos(angle) + self.face:Cross(Vector3.yAxis) * math.sin(angle)).Unit
	self.gp.CFrame = CFrame.new(ground + Vector3.new(0, 2.5, 0))
end
function HuntReveal:Idle()
	if self.idle or not self.cr then return end
	local success, result = pcall(function() return require(Shared:WaitForChild("PetAnimator")) end)
	if success then self.idle = result.New(self.model) end
end
function HuntReveal:Hatch(value: number?)
	if self.cr then
		self.cr.started, self.cr.walking = false, false
		self.cr:Start({
			noAutoWalk = true,
			trim = math.max(0, (self.cr.preset and self.cr.preset.HatchTrim or 0) - (value or 0)),
		})
	end
end
function HuntReveal:Special(value: number?)
	local v = self.cr and self.cr.anim or self.idle
	if v then return v:Play("Special", 0.25, value or 1) end
	return nil
end
function HuntReveal:Present(p: number, p2: number)
	self.man.present = true
	self.hold = self.t
	self.wordAt, self.cardAt = self.t + p, self.t + p + p2
	self.dist = nil
end
function HuntReveal:_stepMan(p: number)
	local man, model = self.man, self.model
	if not model then
		if man.present then self:_facts(p) end
		return
	end
	if man.hide then
		if not self.parked then
			self.parked = true
			model:PivotTo(CFrame.new(self.ground + -Vector3.new(0, 600, 0)))
		end
	else
		self.parked = false
		local scale = self.base * man.s
		if math.abs(model:GetScale() - scale) > 0.0001 then model:ScaleTo(scale) end
		model:PivotTo(man.cf or CFrame.lookAt(self.ground, self.ground + self.mface))
	end
	if self.cr and self.cr.started then pcall(self.cr.Step, self.cr) end
	self:_stand(p)
	self.hl.FillTransparency, self.hl.OutlineTransparency = 1 - man.shape, man.line + (1 - man.line) * (1 - man.shape)
	self.hl.Enabled = man.shape > 0.01
	self:_eyeK(if man.hide then 0 else man.eyes)
	self.glow.Brightness, self.embers.Rate = man.glow, man.embers
	local v = ({ Chrome = 0.4, Rainbow = 0.42, Golden = 0.55 })[success2 and result2.VisualOf(self.h) or ""] or 1
	self.key.Brightness, self.fill.Brightness = man.key * v, man.fill * (if v < 1 then v * 0.5 else 1)
	if man.key > 0 then
		local position = man.keyAt
		local keyTo = man.keyTo or self.ground + Vector3.yAxis * self.H * 0.42
		if not position then
			local v2 = Workspace.CurrentCamera.CFrame.Position - self.ground
			v2 = Vector3.new(v2.X, 0, v2.Z)
			position = self.ground
				+ v2.Unit * math.min(v2.Magnitude * 0.7, self.W * 0.45 + self.H * 0.4 + 4)
				+ Vector3.yAxis * self.H * 0.8
		end
		local distance = (position - keyTo).Magnitude
		self.keyAt.CFrame = CFrame.lookAt(position, keyTo)
		self.key.Face = Enum.NormalId.Front
		self.key.Angle = man.keyAngle
			or math.clamp(math.deg(math.atan((math.max(self.H * 0.55, self.W * 0.55) + 3.5) / distance)) * 2.3, 60, 125)
		self.key.Range = math.clamp(distance * 2.4 + 8, 22, 60)
		self.key.Brightness = man.key * v * (math.clamp((distance - 11) / 11, 0, 1.2) + 1.25)
	end
	if man.present then self:_facts(p) end
end

function HuntReveal:_place(p: number, p2: number)
	local model = self.model
	if not model then return end
	local scale = self.base * p
	if math.abs(model:GetScale() - scale) > 0.0001 then model:ScaleTo(scale) end
	local position = self.ground + Vector3.yAxis * p2
	model:PivotTo(CFrame.lookAt(position, position + (self.mface or self.face)))
end

function HuntReveal:_stand(p: number)
	local model = self.model
	if not model then return end
	if not self.bones then
		local bones = {}
		local boneTop = 0
		local scale = model:GetScale()
		local y = model:GetPivot().Position.Y
		for _, bone in ipairs(model:GetDescendants()) do
			if bone:IsA("Bone") then
				table.insert(bones, bone)
				boneTop = math.max(boneTop, (bone.WorldPosition.Y - y) / scale)
			end
		end
		self.bones = bones
		self.boneTop = boneTop
	end
	if #self.bones < 4 or self.boneTop <= 0 then return end
	self.boneT = (self.boneT or 0) - p
	if self.boneT <= 0 then
		self.boneT = 0.08
		local maxValue = 0
		local scale = model:GetScale()
		local y = model:GetPivot().Position.Y
		for _, bone in ipairs(self.bones) do
			maxValue = math.max(maxValue, (bone.TransformedWorldCFrame.Position.Y - y) / scale)
		end
		self.standTo = math.clamp(maxValue / self.boneTop, 0.6, 1.2)
	end
	local stand, standTo = self.stand or 1, self.standTo or 1
	self.stand = stand + (standTo - stand) * math.min(1, p * (stand < standTo and 5 or 1.1))
end

function HuntReveal:_clear(vector: Vector3)
	local zones = Workspace:FindFirstChild("Zones")
	if not zones then return end
	self.hid = self.hid or {}
	local vector3 = Vector3.new(vector.X - self.ground.X, 0, vector.Z - self.ground.Z)
	local magnitude = vector3.Magnitude
	if magnitude < 1 then return end
	vector3 = vector3.Unit
	for _, child in ipairs(zones:GetChildren()) do
		local decorEggs = child:FindFirstChild("DecorEggs")
		if decorEggs then
			for _, model in ipairs(decorEggs:GetChildren()) do
				if not self.hid[model] and model:IsA("Model") then
					local vector_2 = model:GetPivot().Position - self.ground
					local dot = vector_2:Dot(vector3)
					if
						dot > 1
						and dot < magnitude * 1.3 + 8
						and (Vector3.new(vector_2.X, 0, vector_2.Z) - vector3 * dot).Magnitude < 9 + (magnitude - dot) * 0.95 + 4
					then
						local localTransparencyModifiers = {}
						for _, part in ipairs(model:GetDescendants()) do
							if part:IsA("BasePart") then
								localTransparencyModifiers[part] = part.LocalTransparencyModifier
								part.LocalTransparencyModifier = 1
							end
						end
						self.hid[model] = localTransparencyModifiers
					end
				end
			end
		end
	end
end

function HuntReveal:HideEggs(maxDistance: number)
	local zones = Workspace:FindFirstChild("Zones")
	if not zones then return end
	self.hid = self.hid or {}
	for _, child in ipairs(zones:GetChildren()) do
		local decorEggs = child:FindFirstChild("DecorEggs")
		for _, model in ipairs(decorEggs and decorEggs:GetChildren() or {}) do
			if
				self.hid[model]
				or not model:IsA("Model")
				or (model:GetPivot().Position - self.ground).Magnitude > maxDistance
			then
				continue
			end
			local localTransparencyModifiers = {}
			for _, part in ipairs(model:GetDescendants()) do
				if part:IsA("BasePart") then
					localTransparencyModifiers[part] = part.LocalTransparencyModifier
					part.LocalTransparencyModifier = 1
				end
			end
			self.hid[model] = localTransparencyModifiers
		end
	end
end

function HuntReveal:_scenery(cframe: CFrame, distance: number, p: number, p2: number)
	if not self.near then
		self.near = {}
		local zones = Workspace:FindFirstChild("Zones")
		for _, instance in ipairs(zones and zones:GetChildren() or {}) do
			local landingRegion = instance:FindFirstChild("LandingRegion")
			local scenery = instance:FindFirstChild("Scenery")
			if
				not landingRegion
				or not scenery
				or not landingRegion:IsA("BasePart")
				or math.abs(landingRegion.Position.Z - self.ground.Z) > landingRegion.Size.Z / 2 + 90
			then
				continue
			end
			for _, part in ipairs(scenery:GetDescendants()) do
				if
					part:IsA("BasePart")
					and part.Transparency < 1
					and (part.Position - cframe.Position).Magnitude < distance + 25
				then
					local model = part
					while
						model.Parent
						and model.Parent.Parent
						and model.Parent.Parent ~= scenery
						and model.Parent ~= scenery
					do
						model = model.Parent
					end
					table.insert(self.near, { part, if model ~= part and model:IsA("Model") then model else part })
				end
			end
		end
	end
	for _, v in ipairs(self.near) do
		if not self.hid[v[2]] then
			local entry = v[1]
			local localPoint = cframe:PointToObjectSpace(entry.Position)
			local halfMagnitude = entry.Size.Magnitude / 2
			local v2 = -localPoint.Z

			if
				not (v2 < -halfMagnitude)
				and not (v2 > distance * 0.72)
				and math.max(v2, 0) * p * p2 * (v2 < distance * 0.5 and 1.7 or 0.5) > math.abs(localPoint.X) - halfMagnitude
				and math.abs(localPoint.Y) - halfMagnitude < math.max(v2, 0) * p * 1.05
			then
				local localTransparencyModifiers = {}
				localTransparencyModifiers[entry] = entry.LocalTransparencyModifier
				entry.LocalTransparencyModifier = 1
				for _, descendant in ipairs(v[2]:GetDescendants()) do
					if
						(descendant:IsA("BasePart") or descendant:IsA("Decal"))
						and not localTransparencyModifiers[descendant]
					then
						localTransparencyModifiers[descendant] = descendant.LocalTransparencyModifier
						descendant.LocalTransparencyModifier = 1
					end
				end
				self.hid[v[2]] = localTransparencyModifiers
			end
		end
	end
end

function HuntReveal:_settle()
	if self.wt and not self.quick then
		return smooth(seg(self.wt, 0.5, 1.5))
	end
	return 0
end

function HuntReveal:Hero()
	local currentCamera = Workspace.CurrentCamera
	local viewportSize = currentCamera.ViewportSize
	local ratio = viewportSize.X / math.max(viewportSize.Y, 1)
	local clamped = math.max(0, self.t - self.hold)
	local layout = RewardCard.Layout()
	local hasTier = self.show.ctx.tier ~= nil

	local v = if hasTier then smooth(seg(self.t, self.wordAt - 0.35, self.wordAt + 0.55)) else 0

	local degrees
	if not self.show.ctx.tier then
		degrees = 42
	elseif self.rite then
		degrees = 54
	elseif self.big then
		degrees = 49
	else
		degrees = 44
	end
	local v2 = math.tan(math.rad(degrees) / 2)
	local sum = self.H * (self.stand or 1) + (self.extra or 0)
	local w = self.W
	local flag = w > sum * 1.3

	local long = self.long
	local angle = -math.rad(
		(if hasTier then 17 + 26 * long else flag and 34 or 25 + 20 * long) + 5 * smooth(seg(clamped, 0, 5))
	)
	local v3 = 0.35 + 0.62 * long
	local cross = self.face:Cross(Vector3.yAxis)
	local _unit = (self.face * math.cos(angle) + cross * math.sin(angle)).Unit

	local remaining
	if self.show.ctx.tier and not self.quick then
		remaining = 1 - smooth(seg(self.t, self.cardAt - 0.3, self.cardAt + 0.75))
	else
		remaining = 0
	end
	local v4
	if self.show.ctx.tier then
		v4 = (self.rite and 0.2 or self.big and 0.175 or 0.165)
			- (self.rite and 0.08 or self.big and 0.035 or 0) * self:_settle()
	else
		v4 = 0.035
	end
	local v5 = layout.cardY - 128 * layout.ui / layout.H
	v5 += (0.9 - v5) * remaining

	if hasTier then
		v4 = 0.07
		v5 = 0.925
		local odds = self.show.odds
		if odds then v4 += 0.13 * odds:Room() end
	end
	local difference = v5 - v4
	local v6 = if hasTier then 0.74 - 0.3 * v else math.min(0.62, 1.3 * (v5 - v4) * 2 / ratio)
	local cframe = CFrame.lookAt(self.ground, self.ground + self.mface)
	local target = self.ground + Vector3.yAxis * sum * 0.5
	local v7 = math.max(sum, w) * 1.5 + 8
	local position = target

	for _ = 1, 6 do
		local v8 = -cross.X
		local clamped2 = if math.abs(v8) > 0.5 then math.clamp(33 - math.sign(v8) * target.X, 0, 27) else 27
		local angle2 = math.min(math.abs(angle), math.asin(math.clamp(clamped2 / v7, 0, 1)))
		local direction = (self.face * math.cos(angle2) - cross * math.sin(angle2)).Unit

		local vector = Vector3.new(target.X, 0, target.Z) + direction * v7
		local y = self.ground.Y + math.max(0, (self.ground - vector).Z) * 0.16326
		position = Vector3.new(
			vector.X,
			math.max(
				self.ground.Y + sum * (self.rite and 0.14 or self.show.ctx.tier and self.big and 0.2 or 0.3),
				y + 2.2
			),
			vector.Z
		)
		local cframe2 = CFrame.lookAt(position, target)
		local minValue, maxValue, maxValue2 = math.huge, -math.huge, 0
		for _, x in ipairs({ self.lo.X, self.hi.X }) do
			for _, y2 in ipairs({ 0, self.hi.Y * (self.stand or 1) + (self.extra or 0) }) do
				for _, z in ipairs({ self.lo.Z * v3, self.hi.Z * v3 }) do
					local localPoint = cframe2:PointToObjectSpace(cframe * Vector3.new(x, y2, z))
					local clamped3 = math.max(-localPoint.Z, 0.5)
					local v9 = 0.5 - 0.5 * (localPoint.Y / (clamped3 * v2))
					minValue = math.min(minValue, v9)
					maxValue = math.max(maxValue, v9)
					maxValue2 = math.max(maxValue2, math.abs(localPoint.X / (clamped3 * v2 * ratio)))
				end
			end
		end

		local max = math.max((maxValue - minValue) / difference, maxValue2 / v6)
		v7 = math.max(12, v7 * max)
		target -= Vector3.yAxis * (((minValue + maxValue) / 2 - (v4 + v5) / 2) * 2 * v2 * (target - position).Magnitude)
	end
	if self.close0 and self.t < self.close1 then
		local alpha = seg(self.t, self.close0, self.close1)
		alpha = alpha * alpha * (3 - 2 * alpha)
		local head = self:Head()
		local clamped2 = math.clamp(sum * 0.32, 2.4, 8.5)
		local mface = self.mface or self.face
		local direction = (mface * 0.8775825618903728 - mface:Cross(Vector3.yAxis) * 0.479425538604203).Unit
		local vector = head
			+ direction * (clamped2 * 1.55 + 2.2 + 0.5 * (1 - seg(self.t, self.hold, self.close0)))
			- Vector3.yAxis * clamped2 * 0.3
		vector = Vector3.new(vector.X, math.max(vector.Y, self.ground.Y + 1.3), vector.Z)
		position = vector:Lerp(position, alpha)
		target = (head + Vector3.yAxis * clamped2 * 0.05):Lerp(target, alpha)
		degrees = 42 + (degrees - 42) * alpha
	end
	if v > 0 then
		local difference2 = target - position
		local product = difference2.Unit:Cross(Vector3.yAxis).Unit
			* ((0.27 - 0.08 * long) * v * v2 * ratio * difference2.Magnitude)
		target += product
		position += product * 0.35
	end

	local v8 = 1.05 - 0.05 * outc(seg(clamped, 0, 4))
	self.dist = (position - target).Magnitude
	if not self.probe and self.show.ctx.tier and self.t > self.hold - 0.1 and os.clock() - (self.clearT or 0) > 0.3 then
		self.clearT = os.clock()
		self:_clear(target + (position - target) * 1.05)
		if self.hid then
			self:_scenery(CFrame.lookAt(position, target), (position - self.ground).Magnitude, v2, ratio)
		end
	end
	return target + (position - target) * v8, target, degrees
end

function HuntReveal:Spot()
	if self.spotAt then return self.spotAt end
	local t, hold, wordAt = self.t, self.hold, self.wordAt
	self.t, self.hold, self.wordAt, self.probe = 100, 92, 92, true
	local success, result, target, degrees = pcall(self.Hero, self)
	self.t = t
	self.hold = hold
	self.wordAt = wordAt
	self.probe = nil
	local cframe = CFrame.lookAt(self.ground, self.ground + self.mface)
	local lo, hi = self.lo, self.hi
	local spotAt = cframe * Vector3.new(hi.X + 3.3, 0, lo.Z * 0.6)
	local maxValue = -math.huge
	if success and typeof(result) == "Vector3" then
		local viewportSize = Workspace.CurrentCamera.ViewportSize
		local v = math.tan(math.rad(degrees) / 2)
		local ratio = viewportSize.X / math.max(viewportSize.Y, 1)
		local cframe2 = CFrame.lookAt(result, target)
		self.spotCam = result
		local v2 = -cframe2:PointToObjectSpace(self.ground + Vector3.new(0, 2.6, 0)).Z

		local minValue = math.huge
		for _, x in ipairs({ lo.X, hi.X }) do
			for _, z in ipairs({ lo.Z * 0.95, hi.Z * 0.95 }) do
				local localPoint = cframe2:PointToObjectSpace(cframe * Vector3.new(x, hi.Y * 0.4, z))
				minValue = math.min(minValue, localPoint.X / (math.max(-localPoint.Z, 1) * v * ratio))
			end
		end
		local clamped = math.clamp(8 / math.max(hi.Y, 1), 0.3, 1)
		for i = 0, 345, 15 do
			for _, v3 in ipairs({ 1, 1.3, 1.8, 2.5 }) do
				local cos = math.cos(math.rad(i))
				local sin = math.sin(math.rad(i))

				local v4 = 1 / math.max(math.abs(cos), math.abs(sin)) ^ 0.7
				local vector = cframe
					* Vector3.new(
						(lo.X + hi.X) / 2 + cos * v4 * ((hi.X - lo.X) / 2 + 3.1 * v3),
						0,
						(lo.Z + hi.Z) / 2 + sin * v4 * ((hi.Z - lo.Z) / 2 + 3.1 * v3)
					)
				local localPoint = cframe2:PointToObjectSpace(vector + Vector3.new(0, 2.6, 0))
				local v5 = -localPoint.Z
				if v5 < 6 then
					continue
				end
				local ratio2 = localPoint.X / (v5 * v * ratio)
				local v6 = 1.7 / (v5 * v * ratio)
				local clamped2 = math.clamp((ratio2 + v6 - minValue) / (2 * v6), 0, 1.6)
				local difference = clamped2 * -1.7 * clamped
					- math.max(0, v6 - 0.98 - ratio2) * 5
					- math.max(0, ratio2 + 0.5) * 0.7
					- (if v5 > v2 + 1 then clamped2 * 1.2 + 0.05 * (v5 - v2) else 0)
					- 0.02 * (vector - cframe * Vector3.new(0, 0, lo.Z)).Magnitude
					- 0.4 * (v3 - 1)
					- math.max(0, 0.62 - v5 / v2) * 6
				if difference > maxValue then
					spotAt = vector
					maxValue = difference
				end
			end
		end
	end
	self.spotAt = spotAt
	return spotAt
end
local function fxOf(object)
	return object.show.fx
end
function HuntReveal:Step(dt: number)
	if self.dead then return end

	if not self.loaded then
		self.waited = (self.waited or 0) + dt
		if HuntReveal.Ready(self.h) or self.waited > 4 then
			self.loaded = true
			if self.skipWhenLoaded then self:Skip() end
		else
			dt = math.min(dt, math.max(0, 0.25 - self.t))
		end
	end
	self.t += dt
	local t = self.t
	if self.man then return self:_stepMan(dt) end
	if self.close0 then
		self:_eyeK(
			smooth(seg(t, self.hold - 0.15, self.hold + 0.2))
				* (1 - smooth(seg(t, self.colorAt + 0.3, self.close1 + 0.4)))
		)
	end
	local odds = self.show.odds
	if odds then
		if odds.mode == "boom" and not odds.at then
			function odds.at()
				return self:Over()
			end
		end
		if self.rollAt and t >= self.rollAt and not self.rolled then
			self.rolled = true
			odds:Roll(self.colorAt - self.rollAt, function() return self:Over() end)
		end
		if t >= self.colorAt and not self.boomed then
			self.boomed = true
			if not self.rolled then
				function odds.at()
					return self:Over()
				end
			end
			odds:Boom()
		end
	end
	if t >= self.colorAt and not self.swept then
		self.swept = true
		if t < self.colorAt + 0.3 then self.show:cue("sweep", { big = self.big }) end
	end

	if self.model and not self.silent then
		for steps, v in ipairs({ (self.big and 0.5 or 0.3) + 0.5 }) do
			if v <= t and steps > (self.steps or 0) then
				self.steps = steps
				self.show:cue("creatureStep", { i = steps, H = self.H, at = self.ground })
			end
		end
	end

	local v = if self.big then 0.5 else 0.3
	local backOut2 = backOut(seg(t, v, v + (self.big and 0.75 or 0.55)))
	self:_place(0.06 + 0.94 * backOut2, math.sin(math.pi * seg(t, v, v + 0.5)) * 0.8)
	if self.cr then pcall(self.cr.Step, self.cr) end
	if self.show.ctx.tier then self:_stand(dt) end
	local smoothed = smooth(seg(t, self.colorAt, self.colorAt + 0.6))
	if self.hl then
		local hl, hl2, outlineTransparency = self.hl, self.hl, 0.35 * smoothed
		hl.FillTransparency = smoothed
		hl2.OutlineTransparency = outlineTransparency
	end

	local dim = self.dim
	if not dim then
		dim = ({ Chrome = 0.4, Rainbow = 0.42, Golden = 0.55 })[success2 and result2.VisualOf(self.h) or ""] or 1
		self.dim = dim
	end
	self.key.Brightness = (self.show.ctx.tier and 1.12 or 1.1) * smoothed * dim
	self.fill.Brightness = (self.show.ctx.tier and 0.6 or 0.35) * smoothed * dim

	if self.show.ctx.tier and smoothed > 0 then
		local v2 = Workspace.CurrentCamera.CFrame.Position - self.ground
		v2 = Vector3.new(v2.X, 0, v2.Z)
		if v2.Magnitude > 1 then
			local min = math.min(v2.Magnitude * 0.7, self.W * 0.45 + self.H * 0.4 + 4)
			local position = self.ground + v2.Unit * min + Vector3.yAxis * self.H * 0.8

			self.keyAt.CFrame = CFrame.lookAt(position, self.ground + Vector3.yAxis * self.H * 0.42)
			self.key.Face = Enum.NormalId.Front
			self.key.Angle = math.clamp(
				math.deg(math.atan((math.max(self.H * 0.55, self.W * 0.55) + 3.5) / min)) * 2.3,
				60,
				125
			)
			self.key.Range = math.clamp(min * 2.4 + 8, 22, 60)
			self.key.Brightness *= math.clamp((min - 11) / 11, 0, 1.2) + 1.25
		end
	end

	self.glow.Brightness = (self.big and 3 or 2.4)
		* outc(seg(t, 0.1, 0.6))
		* (math.sin(t * 3) * 0.08 + 1)
		* (1 - (self.show.ctx.tier and 0.8 or 0.62) * smoothed)
	self.embers.Rate = if t > 0.5 then (if self.big then 46 else 24) else 0
	if not self.crater and t > 0.35 and fxOf(self) then
		self.crater = true
		fxOf(self):crater(self.ground, self.W)
	end

	local fx = self.show.fx
	local ecl = fx and fx.ecl
	if ecl then
		if not self.trk and t > self.hold then
			self.trk = true
			local sum = self.ground + Vector3.yAxis * self.H * 0.6
			self.r0, self.b0 = ecl.r, ecl.behind or 40
			ecl.behind = self.b0
			function ecl.track()
				return sum
			end
		end
		if self.trk then
			local smoothed2 = smooth(seg(t, self.hold, self.hold + 0.9))
			ecl.r = self.r0 + (math.max(self.H, self.W * 0.8) * 0.5 - self.r0) * smoothed2
			ecl.behind = self.b0 + (self.W * 0.5 + 15 - self.b0) * smoothed2
			ecl.room = 9
		end
		if smoothed > 0 then ecl.dark = smoothed end
	end
	self:_facts(dt)
end

function HuntReveal:_facts(p: number)
	local t = self.t
	local fx = self.show.fx
	if self.show.ctx.tier then
		if t >= self.wordAt and not self.card then
			self:_buildCard()
			self.show:cue("word", { level = self.level, big = self.big })
			self.show.tl:kick(if self.big then 1 else 0.5, 0.35, -Vector3.yAxis)
		end
		if self.card then self:_stepCard(p) end
		return
	end
	if t >= self.wordAt and not self.word then
		local v = self.W * 0.5 + 5
		local hasTier = self.show.ctx.tier ~= nil
		self.word = Word.new(self.show.ctx.folder, {
			text = string.upper(self.h.Rarity or ""),
			color = self.col,
			x = 0.5,
			y = if hasTier then (if self.rite then 0.125 else 0.108) else 0.19,
			h = if hasTier then (if self.rite then 0.165 elseif self.big then 0.16 else 0.13) else 0.35,
			wmax = 0.9,
			bright = 0.95,
			depth = function() return (self.dist or 30) + v end,
		})
		self.wt = 0
		self.show:cue("word", { level = self.level, big = self.big })
		self.show.tl:kick(if self.big then 1.6 else 0.7, 0.45, -Vector3.yAxis)
		if fx then
			fx:pop(if self.big then 0.22 else 0.1)
			if self.big then fx:speed(0.7, 0.1) end
		end
	end
	if self.word then
		self.wt += p
		local wt = self.wt
		self.word.scale = if wt < 0.12 then 2.1 - 1.18 * outc(wt / 0.12) else 0.92 + 0.08 * backOut(seg(wt, 0.12, 0.34))
		self.word.alpha = seg(wt, 0, 0.05)
		if self.rite or self.big then
			local settle = self:_settle()
			self.wy = self.wy or self.word.o.y
			self.word.scale *= 1 - (self.rite and 0.24 or 0.12) * settle
			self.word.o.y = self.wy - (self.rite and 0.026 or 0.012) * settle
		end
		self.word:step(p)
	end
	if t >= self.cardAt and not self.card then self:_buildCard() end
	if self.card then self:_stepCard(p) end
end

function HuntReveal:_buildCard()
	local h = self.h
	local layout = RewardCard.Layout()
	local ui = layout.ui
	local difference = layout.cardY * layout.H - 4 * ui

	local hasTier = self.show.ctx.tier ~= nil
	local btn = RewardCard.BTN
	local sum = btn.primary + btn.gap + btn.secondary
	local v = if hasTier then math.max(math.min(layout.bs, 0.41 * layout.W / sum), btn.minPx / btn.h) else layout.bs
	local product = sum * v
	local xScale = if hasTier then 1 - math.max(0.03, 14 / layout.W) - product / 2 / layout.W else 0.5
	local btnK = v / layout.bs
	self.btnX = if hasTier then xScale else nil
	self.btnK = btnK
	if hasTier then ui *= math.min(1, product / (512 * ui)) end
	local root = new(
		"Frame",
		{ Name = "HuntCard", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 30 },
		self.show.ctx.gui
	)
	local card = { root = root, t0 = self.t, facts = {} }
	if hasTier then
		card.shade = new("Frame", {
			BackgroundColor3 = Color3.fromRGB(8, 6, 20),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 300, 0, -200),
			Size = UDim2.new(0, 300 + product * 1.5, 1, 400),
			ZIndex = 29,
		}, root)
		new("UIGradient", {
			Rotation = 0,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.22, 0.78),
				NumberSequenceKeypoint.new(0.5, 0.36),
				NumberSequenceKeypoint.new(1, 0.24),
			}),
		}, card.shade)
	else
		card.shade = new("Frame", {
			BackgroundColor3 = Color3.fromRGB(8, 6, 20),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, -300, 1, 60),
			Size = UDim2.new(1, 600, 0, 60 + layout.H - difference + 210 * ui),
			ZIndex = 29,
		}, root)
		new("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.3, 0.3),
				NumberSequenceKeypoint.new(0.5, 0.08),
				NumberSequenceKeypoint.new(1, 0),
			}),
		}, card.shade)
	end
	local function row(yOffset: number, yOffset2: number)
		local frame = new("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(xScale, 0, 0, yOffset),
			Size = UDim2.new(1, 0, 0, yOffset2),
			ZIndex = 30,
		}, root)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, (hasTier and 20 or 26) * ui),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, frame)
		return frame
	end
	local layoutOrder = 0
	local function word(parent, text: string, size: number, ramp)
		local x = TextService:GetTextSize(text, size, FredokaOne, Vector2.new(5000, 5000)).X
		layoutOrder += 1
		local box = new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, x + 4 * ui, 1, 0),
			LayoutOrder = layoutOrder,
			ZIndex = 30,
		}, parent)
		local text2 = HS.Text(box, {
			text = text,
			size = size,
			ramp = ramp,
			z = 31,
			strokeT = math.max(2, size / 11.5),
			shadow = math.max(2, math.floor(size / 13)),
		})
		return { box = box, l = text2, s = new("UIScale", { Scale = 0 }, box) }
	end
	local mutation = type(h.Mutation) == "table" and h.Mutation or nil
	if hasTier then
		local rarity = string.upper(h.Rarity or "")
		local size = (self.rite and 92 or self.big and 82 or 72) * ui
		card.rar = word(
			row(difference - (self.rite and 196 or 184) * ui, 100 * ui),
			rarity,
			size,
			HuntUI.ramp(self.col)
		)
		card.rar.sh = HuntShine.dress(card.rar.l, HuntShine.Rarity[h.Rarity or ""] or HuntShine.of(self.col), {
			size = size,
			star = true,
			speed = 0.6,
			every = 1.35,
		})
	end
	local frame = row(difference - 116 * ui, 34 * ui)
	if mutation and mutation.Size and mutation.Size ~= "Normal" then
		local fact = word(frame, string.upper(mutation.Size), 34 * ui, HS.Ramps.White)
		fact.sh = HuntShine.dress(fact.l, HuntShine.Size[mutation.Size] or HuntShine.Size.Big, {
			size = 34 * ui,
			star = true,
			every = 1.7,
		})
		table.insert(card.facts, fact)
	end
	if mutation and mutation.Visual and mutation.Visual ~= "Normal" then
		local fact = word(
			frame,
			string.upper(EggMutationLooks.DisplayName(mutation.Visual, "Normal") or mutation.Visual),
			34 * ui,
			HuntUI.mutationRamp(mutation.Visual) or HuntUI.ramp(EggMutationLooks.LabelColor(mutation.Visual) or white)
		)
		fact.sh = HuntShine.dress(
			fact.l,
			HuntShine.Mutation[mutation.Visual] or HuntShine.of(EggMutationLooks.LabelColor(mutation.Visual) or white),
			{ size = 34 * ui, star = true, speed = 0.7, every = 1.35 }
		)
		table.insert(card.facts, fact)
	end
	if h.IsNew then
		local fact = word(frame, "NEW!", 34 * ui, HS.Ramps.Gold)
		fact.new = true
		fact.sh = HuntShine.dress(fact.l, HuntShine.New, { size = 34 * ui, star = true, speed = 0.7, every = 1.1 })
		table.insert(card.facts, fact)
	end

	local name = h.Name or ""
	local size = (if #name > 20 then 1160 / #name else 58) * ui
	if hasTier then
		local v2 = TextService:GetTextSize(name, 100, FredokaOne, Vector2.new(5000, 5000)).X / 100
		size = math.min(56 * ui, product * 1.02 / math.max(v2, 0.1))
	end
	card.name = word(row(difference - 70 * ui, 60 * ui), name, size, HS.Ramps.White)
	card.name.sh = HuntShine.dress(card.name.l, HuntShine.Name, {
		size = size,
		soft = true,
		speed = 0.3,
		every = 2.6,
		dur = 0.6,
	})

	local frame2 = row(difference - 20 * ui, 42 * ui)
	card.income, card.incomeText = incomeOf(h)
	card.money = word(frame2, card.incomeText, 38 * ui, HS.Ramps.Green)
	local rating = HuntNum.Rating(h)
	if rating and not self.show.odds then
		card.odds = word(
			frame2,
			"1 IN "
				.. (if rating >= 1_000_000 then "~" .. NumberFormat.Abbreviate(rating) else NumberFormat.Commas(math.floor(rating + 0.5))),
			30 * ui,
			HS.Ramps.White
		)
	end
	card.money.sh = HuntShine.dress(card.money.l, HuntShine.Money, {
		size = 38 * ui,
		soft = true,
		speed = 0.4,
		every = 2,
	})
	card.money.l.Text = RewardCard.CountText(1, 0)
	if h.Preview then
		new("TextLabel", {
			BackgroundTransparency = 1,
			Font = FredokaOne,
			Text = "DEV PREVIEW, NOT AWARDED",
			TextColor3 = white,
			TextTransparency = 0.45,
			TextSize = 13 * ui,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(16 * ui, 10 * ui),
			Size = UDim2.fromOffset(300 * ui, 16 * ui),
			ZIndex = 31,
		}, root)
	end
	self.card = card
	if not hasTier then self.show:cue("card", { level = self.level }) end
end
function HuntReveal:_stepCard(p: number)
	local card = self.card
	local v = (self.t - (if card.rar then math.min(self.cardAt, card.t0 + 9) else card.t0)) * (self.quick and 1.75 or 1)
	if card.rar and v >= 0 and not card.on then
		card.on = true
		self.show:cue("card", { level = self.level })
	end
	local function slam(p, p2: number)
		p.s.Scale = if v < p2 then 0
			elseif v < p2 + 0.14 then 1.45 - 0.5 * outc((v - p2) / 0.14)
			else 0.95 + 0.05 * backOut(seg(v, p2 + 0.14, p2 + 0.34))
	end
	slam(card.name, 0)
	for _, v2 in ipairs({ card.rar or card.name, card.name, card.money }) do
		if v2.sh and v2.s.Scale > 0 then
			v2.sh:step(if v2 == card.rar or v2 ~= card.name or card.rar then p else p * 0.5)
		end
	end
	for _, fact in ipairs(card.facts) do
		if fact.sh and fact.s.Scale > 0 then fact.sh:step(p) end
	end
	if card.rar then
		local difference = self.t - self.wordAt
		local v2 = v
		v = difference
		slam(card.rar, 0)
		v = v2
		card.shade.BackgroundTransparency = 1 - outc(seg(difference, 0, 0.6))
	else
		card.shade.BackgroundTransparency = 1 - 0.94 * outc(seg(v, 0, 0.5))
	end

	for i, fact in ipairs(card.facts) do
		local v2 = 0.24 + (i - 1) * 0.16
		slam(fact, v2)
		if v2 <= v and not fact.on then
			fact.on = true
			self.show:cue("fact", { i = i, new = fact.new })
		end
	end
	local v2 = #card.facts * 0.16 + 0.34
	if card.odds then
		slam(card.odds, v2 + 0.9)
	end
	if card.counted then
		card.money.s.Scale += (1 - card.money.s.Scale) * math.min(1, p * 10)
		if not self.claim and v > v2 + (self.quick and 0.9 or 1.1) then self:_claim() end
	else
		slam(card.money, v2)
		local result = seg(v, v2 + 0.1, v2 + 0.85)
		if result > 0 then
			local text = if result >= 1 then card.incomeText else RewardCard.CountText(card.income, result)
			if text ~= card.money.l.Text then
				card.money.l.Text = text
				self.show:cue("count", { u = result })
			end
			if result >= 1 then
				card.counted = true
				card.money.s.Scale = 1.22
				self.show:cue("countDone", { level = self.level })
			end
		end
	end
end
function HuntReveal:_claim()
	self.claim = ClaimPrompt.Show({ minDelay = if self.quick then 0.12 else 0.35, x = self.btnX, scale = self.btnK })
	self.show.controlsAt = self.show.real
	task.spawn(function()
		self.claim.Wait()
		if self.dead then return end
		if ClaimPrompt.PeekChoice() ~= nil then
			pcall(function()
				require(Shared:WaitForChild("Sightings")).AfterClaim(
					self.show.ctx.gui,
					function() return not self.dead end,
					self.show.ctx.actor
				)
			end)
		end
		if self.dead then return end
		local frame = new("Frame", {
			BackgroundColor3 = white,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(-300, -120),
			Size = UDim2.new(1, 600, 1, 240),
			ZIndex = 90,
		}, self.show.ctx.gui)
		TweenService:Create(frame, TweenInfo.new(0.22), { BackgroundTransparency = 0 }):Play()
		task.wait(0.26)
		self.show.choice = ClaimPrompt.TakeChoice()
		self.show.finished = true
	end)
end
function HuntReveal:Skip()
	if not self.loaded and not HuntReveal.Ready(self.h) then
		self.skipWhenLoaded = true
		return
	end
	self.loaded = true

	local cr = self.cr
	if cr and not cr.walking then
		pcall(function()
			local hatchLength = cr:HatchLength()
			local trim = if hatchLength > 0 then math.max(cr.trim, hatchLength - 1) else math.max(cr.trim, 1.4)
			if trim > (cr.t or 0) then
				cr.trim = trim
				cr.trimmed = false
				while cr.events[cr.nextEvent] and trim >= cr.events[cr.nextEvent].at do
					cr.nextEvent += 1
				end
			end
		end)
	end
	self.t = math.max(self.t, self.cardAt + 0.01)
	if self.card then
		self.card.t0 = math.min(self.card.t0, self.t - 1.2)
		self.cardAt = math.min(self.cardAt, self.t - 1.2)
	end
end
function HuntReveal:destroy()
	self.dead = true
	if self.claim and not self.claim.Claimed then pcall(self.claim.Destroy) end
	if self.word then self.word:destroy() end
	if self.cr then pcall(self.cr.Destroy, self.cr, true) end
	if self.model then self.model:Destroy() end
	for _, localTransparencyModifiers in pairs(self.hid or {}) do
		for k, localTransparencyModifier in pairs(localTransparencyModifiers) do
			k.LocalTransparencyModifier = localTransparencyModifier
		end
	end
	self.hid = nil
	if self.card then self.card.root:Destroy() end
end
return HuntReveal