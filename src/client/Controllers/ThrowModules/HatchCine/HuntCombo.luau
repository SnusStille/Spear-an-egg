local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local parent = script.Parent
local parent2 = parent.Parent
local TrainCombat = require(parent2:WaitForChild("TrainCombat"))
local ThrowConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ThrowConfig"))

local nameSet = {
	HumanoidRootPart = true,
	Head = true,
	UpperTorso = true,
	LowerTorso = true,
	LeftUpperArm = true,
	LeftLowerArm = true,
	LeftHand = true,
	RightUpperArm = true,
	RightLowerArm = true,
	RightHand = true,
	LeftUpperLeg = true,
	LeftLowerLeg = true,
	LeftFoot = true,
	RightUpperLeg = true,
	RightLowerLeg = true,
	RightFoot = true,
}

local classNames = {
	"LuaSourceContainer",
	"Sound",
	"ParticleEmitter",
	"Beam",
	"Trail",
	"Light",
	"Highlight",
	"BillboardGui",
	"ProximityPrompt",
	"ClickDetector",
	"ForceField",
	"Tool",
}
local HuntCombo = {}
HuntCombo.HITS = { Common = 3, Rare = 4, Epic = 5, Legendary = 7, Mythic = 8, Secret = 9, Divine = 10, Cosmic = 10 }
HuntCombo.SIZE = { Giant = 2, Colossal = 5, Titan = 6 }
local sets = {
	standard = { "dashR", "dashL", "sweepR", "pierce", "sweepL", "dashL" }, standardEnd = "surgeEnd",
	heavy = { "cleave", "cleaveL" }, heavyEnd = "overhead", wyrm = { "wyrmRip", "wyrmCleave" }, wyrmEnd = "wyrmFall",
	dual = { "slashR", "slashL", "cross", "twinCleave" },
	dualEnd = "twinEnd",
}
HuntCombo.SETS = sets
function HuntCombo.wheel(object, p: number): Color3
	local hue, saturation = object:hint():ToHSV()
	return Color3.fromHSV(((saturation < 0.15 and 0.55 or hue) + p * 0.9) % 1, 0.82, 1)
end
function HuntCombo.prepare(self)
	if self.puppet ~= nil then return self.puppet end
	self.puppet = false
	local character = Players.LocalPlayer.Character
	if not character then return false end
	local archivable = character.Archivable
	character.Archivable = true
	local success, result = pcall(function() return character:Clone() end)
	character.Archivable = archivable
	if not success or not result then return false end
	result.Name = "HuntDouble"
	result:SetAttribute("SolidGhost", true)
	for _, child in ipairs(result:GetChildren()) do
		if
			child:IsA("Model") and child.Name ~= "EquippedSpear" and child.Name ~= "EquippedSpearL"
			or child:IsA("BasePart") and not nameSet[child.Name]
		then
			child:Destroy()
		end
	end
	for _, descendant in ipairs(result:GetDescendants()) do
		for _, className in ipairs(classNames) do
			if descendant:IsA(className) then
				descendant:Destroy()
				break
			end
		end
	end

	local humanoid = result:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = result:FindFirstChild("HumanoidRootPart")
	if not humanoid or not humanoidRootPart or not result:FindFirstChild("EquippedSpear") then
		result:Destroy()
		return false
	end
	humanoid.DisplayDistanceType, humanoid.HealthDisplayType, humanoid.BreakJointsOnDeath, humanoid.RequiresNeck = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff, false, false
	pcall(function() humanoid.EvaluateStateMachine = false end)
	if not humanoid:FindFirstChildOfClass("Animator") then
		Instance.new("Animator").Parent = humanoid
	end
	for _, descendant in ipairs(result:GetDescendants()) do
		if descendant:IsA("BasePart") then
			local anchored = descendant == humanoidRootPart
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.Massless = true
			descendant.Anchored = anchored
			descendant.LocalTransparencyModifier = 0
		elseif descendant:IsA("Decal") then
			descendant.LocalTransparencyModifier = 0
		end
	end

	local transparenciesByName = {}
	local model = self.ctx.spear and self.ctx.spear.model
	if model then
		for _, part in ipairs(model:GetDescendants()) do
			if part:IsA("BasePart") then transparenciesByName[part.Name] = part.Transparency end
		end
	end
	for _, childName in ipairs({ "EquippedSpear", "EquippedSpearL" }) do
		local child = result:FindFirstChild(childName)
		for _, part in ipairs(child and child:GetDescendants() or {}) do
			if part:IsA("BasePart") then
				if part.Name == "SpearHandle" then
					part.Transparency = 1
				else
					part.Transparency = (transparenciesByName[part.Name] or 0) < 0.95
						and transparenciesByName[part.Name]
						or 0
				end
			end
		end
	end
	for _, v in ipairs({ "Right", "Left" }) do
		local child = result:FindFirstChild(v .. "Hand")
		local spearGrip = child and child:FindFirstChild("SpearGrip")
		if spearGrip and spearGrip:IsA("Motor6D") and v == "Right" then
			spearGrip.Part0 = child
			spearGrip.C0 = ThrowConfig.HandOffset
		end
	end
	result:PivotTo(CFrame.new(self.ctx.dest.cf.Position + Vector3.new(0, -160, 0)))
	result.Parent = self.ctx.folder
	self.puppet = result
	return result
end
function HuntCombo.start(self)
	local tl = self.tl
	local instance = HuntCombo.prepare(self)
	local v = { n = 1, hits = 0, done = false }
	function v.kill()
		if instance then
			pcall(TrainCombat.Kill, instance)
			instance:Destroy()
		end
		self.puppet = false
		self.ctx.actor:Show()
	end
	if not instance then
		v.done = true
		return v
	end
	local ss, egg = tl.SS, tl.egg
	local hatch = self.hatch

	v.mults = {}
	pcall(function()
		local MutationConfig = require(ReplicatedStorage.Shared.MutationConfig)
		local mutation = type(hatch.Mutation) == "table" and hatch.Mutation or {}
		if mutation.Size and mutation.Size ~= "Normal" then
			local multiplier = MutationConfig.Multiplier(mutation.Size, "Normal")
			if multiplier and multiplier > 1.001 then
				table.insert(v.mults, { mutation.Size, multiplier, nil })
			end
		end
		if mutation.Visual and mutation.Visual ~= "Normal" then
			local multiplier = MutationConfig.Multiplier("Normal", mutation.Visual)
			if multiplier and multiplier > 1.001 then
				table.insert(v.mults, { mutation.Visual, multiplier, mutation.Visual })
			end
		end
	end)
	local weapon = TrainCombat.Weapon(instance)
	local class = weapon and weapon.class or "standard"
	local v2 = HuntCombo.HITS[self:tierOf()] or 2
	if type(hatch.Mutation) == "table" and hatch.Mutation.Visual and hatch.Mutation.Visual ~= "Normal" then
		v2 += 1
	end
	v2 += type(hatch.Mutation) == "table" and HuntCombo.SIZE[hatch.Mutation.Size or ""] or 0
	v2 = math.min(v2, 12)
	if class == "heavy" then v2 = math.max(1, math.ceil(v2 * 0.7)) end
	v.n = v2
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local unit = Vector3.new(ss.LookVector.X, 0, ss.LookVector.Z).Unit
	local ground = egg.ground
	local y = humanoid.HipHeight + humanoidRootPart.Size.Y / 2
	local v3 = egg.R * 0.9
	local vector = ground - unit * (v3 + 5)
	local y2 = self.fx and self.fx:floor(vector).Y or ground.Y
	humanoidRootPart.CFrame = CFrame.lookAt(
		Vector3.new(vector.X, y2 + y, vector.Z),
		Vector3.new(vector.X, y2 + y, vector.Z) + unit
	)
	local clamped = math.clamp(egg.H * 0.46, 2, 4.4)
	local function contact(ry: number, a: number, b: number)
		local worldVector = CFrame.Angles(0, ry, 0):VectorToWorldSpace(-unit)
		local cross = worldVector:Cross(Vector3.yAxis)
		local clamped2 = math.clamp(clamped + (a or 0), 1, egg.H * 0.86)
		local remaining = math.sqrt(math.max(0.12, 1 - ((clamped2 - egg.H * 0.48) / (egg.H * 0.55)) ^ 2))
		return ground + worldVector * v3 * remaining + cross * (b or 0) * 0.6 + Vector3.yAxis * clamped2
	end
	local v4 = if weapon and weapon.set and sets[weapon.set] then weapon.set else class
	local set, move = sets[v4], sets[v4 .. "End"]
	local v5 = if class == "heavy" then 1.45 else 1
	local function plan(_: number)
		local result = {}
		for i = 1, v2 - 1 do
			local v = if v2 > 2 then (i - 1) / (v2 - 2) else 0
			local product = (i % 2 == 1 and 1 or -1) * (i * 0.618 % 1 * 50 + 46)

			local v6
			if i == 1 then
				v6 = 0.24
			elseif i == 2 then
				v6 = 0.42
			elseif i == 3 then
				v6 = 0.34
			else
				v6 = 0.22 + -0.12 * v ^ 0.8
			end
			table.insert(result, { a = product, t = v6 * v5, move = set[(i - 1) % #set + 1], hop = 0.3 + 0.5 * v })
		end
		table.insert(result, { a = if v2 % 2 == 0 then 12 else -12, t = v5 * 0.62, move = move, hop = 2 })
		return result
	end
	local color = self:hint():Lerp(Color3.new(), 0.38)
	self.ctx.actor:Hide()
	self.ctx.setShaft(CFrame.new(0, -900, 0))
	if self.ctx.setShaft2 then self.ctx.setShaft2(CFrame.new(0, -900, 0)) end
	local surge = TrainCombat.Surge(instance, {
		tip = function(a, b) return contact(0, a or 0, b or 0) end, out = -unit, interval = 0.4, color = color, light = color:Lerp(Color3.new(1, 1, 1), 0.6),
		center = Vector3.new(ground.X, 0, ground.Z),
		side = function(degrees: number)
			local ang = math.rad(degrees)
			return { ang = ang, tip = function(a, b) return contact(ang, a or 0, b or 0) end }
		end,

		plan = plan, colorOf = function(p: number, p2: number)
			local wheel = HuntCombo.wheel(self, (p - 1) / math.max(p2, 5))
			return wheel, wheel:Lerp(Color3.new(1, 1, 1), 0.5)
		end,
		onDash = function(p, p2)
			self:cue("comboDash", { i = p, n = p2 })
			if v2 <= p and v2 > 1 then
				v.wind = true
				self:cue("comboWind", { n = v2 })
			end
		end,
		onHit = function(tip, dir, data)
			if self.dead or v.done then return end
			v.hits = data.index
			if self.E then pcall(self.E.Impact, self.E) end
			tl:kick(
				if data.final then 1.9 else 0.5 + 0.7 * data.index / data.count,
				if data.final then 0.5 else 0.2,
				dir
			)
			self:cue("comboHit", {
				tip = tip,
				dir = dir,
				i = data.index,
				n = data.count,
				final = data.final,
				class = class,
				mult = if data.index >= 2 then v.mults[data.index - 1] else nil,
			})
			if data.final then
				tl:stop(0.12)
				task.delay(0.16, function() v.done = true end)
			end
		end,
		onDone = function() task.delay(0.1, function() v.done = true end) end,
	})
	if not surge then v.done = true end
	task.delay(5.5, function() v.done = true end)
	return v
end
return HuntCombo