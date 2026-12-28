local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local AdminEventConfig = require(Shared:WaitForChild("AdminEventConfig"))
local UIKit = require(Shared:WaitForChild("UIKit"))
local SpearVFXKit = require(Shared:WaitForChild("SpearVFXKit"))
local SpearVFX = require(Shared:WaitForChild("SpearVFX"))
local Rig = require(script.Parent:WaitForChild("Rig"))
local CineHud = require(script.Parent.Parent:WaitForChild("ThrowModules"):WaitForChild("CineHud"))
CineHud.KEEP.AdminFinaleGui = true
CineHud.KEEP.AE_RewardLabels = true

local Finale = AdminEventConfig.Finale

local rad = math.rad
local isStudio = RunService:IsStudio()
local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local function smoother(p)
	p = clamp01(p)
	return p * p * p * (p * (p * 6 - 15) + 10)
end
local function outCubic(p)
	p = clamp01(p) - 1
	return p * p * p + 1
end
local function outBack(p, value: number?)
	p = clamp01(p) - 1
	value = value or 1.4
	return 1 + p * p * ((value + 1) * p + value)
end
local function lerp(a, b, t)
	return a + (b - a) * t
end
local function flat(vector: Vector3)
	local vector3 = Vector3.new(vector.X, 0, vector.Z)
	return if vector3.Magnitude > 0.0001 then vector3.Unit else Vector3.new(0, 0, -1)
end
local function angDiff(yaw0, p)
	return (p - yaw0 + math.pi) % (2 * math.pi) - math.pi
end

local color = Color3.fromRGB(255, 206, 110)
local color2 = Color3.fromRGB(255, 244, 214)
local color3 = Color3.fromRGB(238, 234, 248)

local Finale2 = {}
Finale2.__index = Finale2

function Finale2.new(session, raid)
	local self = setmetatable({}, Finale2)
	self.session = session
	self.raid = raid
	self.audio = session.audio
	self.fired = {}
	self.chars = {}
	self.egg = Workspace:FindFirstChild("AdminEventEgg")
	local state = session.state
	self.top = tonumber(state and state.RaidTop) or raid and raid.arena and raid.arena.top or 0
	if self.egg then
		local cframe, size = self.egg:GetBoundingBox()
		self.c0 = cframe.Position
		self.size = size
		self.piv0 = self.egg:GetPivot()
		self.fwd = flat(self.piv0.LookVector)
		local eggInfo = session.p2 and session.p2.eggInfo
		if eggInfo and eggInfo.fwd then
			self.fwd = flat(eggInfo.fwd)
		end
	else
		self.c0, self.size, self.fwd = Vector3.new(0, self.top + 10, 0), Vector3.new(30, 30, 30), Vector3.new(0, 0, -1)
	end
	self.right = self.fwd:Cross(Vector3.yAxis).Unit
	self.shell = self.egg and self.egg:FindFirstChild("Shell", true)
	self.Rr = math.max(self.size.X, self.size.Z) / 2
	self.H = self.size.Y
	local currentCamera = Workspace.CurrentCamera
	self.cam0, self.fov0 = currentCamera.CFrame, currentCamera.FieldOfView
	self.blendIn = self:_f() < 0.6
	self:_collectCarry()
	self.folder = Instance.new("Folder")
	self.folder.Name = "AdminFinaleFx"
	self.folder.Parent = session.folder
	self.cc = Instance.new("ColorCorrectionEffect")
	self.cc.Name = "AdminFinaleGrade"
	self.cc.Parent = currentCamera
	self:_buildCore()
	if raid then
		raid.finale = true
		if raid.gui then raid.gui.Enabled = false end
		local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then humanoid.CameraOffset = Vector3.zero end
		if raid.eggLight then self.eggLight = raid.eggLight end
	end
	pcall(function() session.cinema:SetBars(1, 0.9) end)
	self.conns = {}
	table.insert(self.conns, RunService.Stepped:Connect(function()
		local success, result = pcall(self._pose, self)
		if not success and not self.poseErr then
			self.poseErr = true
			warn("[AdminEvent] finale pose:", result)
		end
	end))
	RunService:BindToRenderStep("AdminFinale", Enum.RenderPriority.Camera.Value + 3, function(dt)
		local success, result = pcall(self._render, self, dt)
		if not success and not self.renderErr then
			self.renderErr = true
			warn("[AdminEvent] finale:", result)
		end
	end)
	return self
end

function Finale2:_f()
	if isStudio then
		local adminFinaleHold = LocalPlayer:GetAttribute("AdminFinaleHold")
		if type(adminFinaleHold) == "number" then return adminFinaleHold end
	end
	local state = self.session.state
	if state and state.FinaleAt then return Workspace:GetServerTimeNow() - state.FinaleAt end
	return 0
end

function Finale2:_once(key: string, p: number, p2: number, value: number?): boolean
	if self.fired[key] or p < p2 then return false end
	self.fired[key] = true
	return p - p2 <= (value or 1.2)
end

function Finale2:_collectCarry()
	local ex = {}
	local raid = self.raid
	if self.session.owner and self.session.owner.model then ex[self.session.owner.model] = true end
	if raid then
		for _, char in pairs(raid.chars) do
			if char.spear and char.spear.model then ex[char.spear.model] = true end
		end
		if raid.ownerRec and raid.ownerRec.spear and raid.ownerRec.spear.model then
			ex[raid.ownerRec.spear.model] = true
		end
	end
	self.ex = ex
	self.carry, self.carry0, self.carrySet = {}, {}, {}
	self:_carryNew(CFrame.identity)
	self.eggParts, self.egg0 = {}, {}
	if self.egg then
		for _, part in ipairs(self.egg:GetDescendants()) do
			if part:IsA("BasePart") then
				table.insert(self.eggParts, part)
				table.insert(self.egg0, part.CFrame)
			end
		end
	end
end

function Finale2:_carryNew(cframe: CFrame)
	local folder = self.session.folder
	if not folder then return end
	local c0, maxDistance = self.c0, self.Rr + 1.5
	local inverse = cframe:Inverse()
	local modelSet = {}
	for _, model in ipairs(folder:GetDescendants()) do
		if model:IsA("Model") and model.Name == "AdminEventSpear" and not self.ex[model] then
			for _, part in ipairs(model:GetDescendants()) do
				if part:IsA("BasePart") and part.LocalTransparencyModifier < 1 then
					local position = (inverse * part.CFrame).Position
					if
						Vector3.new(position.X - c0.X, 0, position.Z - c0.Z).Magnitude < maxDistance + 1
						and position.Y > self.top + 1
					then
						modelSet[model] = true
						break
					end
				end
			end
		end
	end

	for _, part in ipairs(folder:GetDescendants()) do
		if part:IsA("BasePart") and not self.carrySet[part] then
			local isDescendant = self.folder ~= nil and part:IsDescendantOf(self.folder)
			if not isDescendant then
				local parent = part.Parent
				while parent and parent ~= folder do
					if self.ex[parent] then
						isDescendant = true
						break
					end

					parent = parent.Parent
				end
			end
			if not isDescendant then
				local position = (inverse * part.CFrame).Position
				local adminEventSpear = part:FindFirstAncestor("AdminEventSpear")
				local flag = Vector3.new(position.X - c0.X, 0, position.Z - c0.Z).Magnitude < maxDistance
					and position.Y > self.top + 0.4
					and position.Y < c0.Y + self.H
					and not string.find(part.Name, "Terrace", 1, true)
				if flag or adminEventSpear and modelSet[adminEventSpear] then
					self.carrySet[part] = true
					table.insert(self.carry, part)
					table.insert(self.carry0, inverse * part.CFrame)
				end
			end
		end
	end
end

function Finale2:_rise(p: number)
	local clamp01_2 = clamp01((p - Finale.RiseAt) / (Finale.Break - Finale.RiseAt))
	return Finale.RiseHeight * (0.6 * smoother(clamp01_2) + 0.4 * (1 - (1 - clamp01_2) ^ 1.6) * clamp01_2 ^ 0.8)
end

function Finale2:_eggT(p: number): CFrame
	local rise = self:_rise(p)
	local clamp01_2 = clamp01((p - Finale.RiseAt) / (Finale.Break - Finale.RiseAt))
	local ry = rad(Finale.RiseSpin) * smoother(clamp01_2)
	local v = if p < Finale.Silence then 0.2 * smooth((p - 5) / 4) else 0
	local now = os.clock()
	local vector3 = Vector3.new(
		math.noise(now * 11, 1.3) * v,
		math.noise(now * 11, 2.7) * v * 0.6,
		math.noise(now * 11, 3.9) * v
	)
	local c0 = self.c0
	return CFrame.new(vector3 + Vector3.yAxis * rise) * CFrame.new(c0) * CFrame.Angles(0, ry, 0) * CFrame.new(-c0)
end

function Finale2:_eggC(p: number)
	return self.c0 + Vector3.yAxis * self:_rise(p)
end

function Finale2:_buildCore()
	local core = SpearVFXKit.part("AE_FinaleCore", Vector3.new(0.2, 0.2, 0.2), CFrame.new(self.c0), self.folder)
	self.core = core
	local pointLight = Instance.new("PointLight")
	pointLight.Color = Color3.fromRGB(255, 228, 176)
	pointLight.Range = 60
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = core
	self.coreLight = pointLight
	self.rays = {}
	local random = Random.new(4242)
	for i = 1, 10 do
		local unit = (
			CFrame.fromAxisAngle(Vector3.yAxis, random:NextNumber(0, 2 * math.pi))
			* Vector3.new(1, random:NextNumber(-0.45, 0.6), 0)
		).Unit
		local attachment0 = SpearVFXKit.att(core, "R0_" .. i, unit * (self.Rr * 0.82))
		local attachment1 = SpearVFXKit.att(core, "R1_" .. i, unit * (self.Rr * 0.82 + 10 + random:NextNumber(0, 8)))
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment0
		beam.Attachment1 = attachment1
		beam.FaceCamera = true
		beam.LightEmission = 1
		beam.Brightness = 1.6
		beam.Segments = 12
		beam.Color = ColorSequence.new(Color3.fromRGB(255, 236, 190), Color3.fromRGB(255, 190, 90))
		beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 1) })
		beam.Width0 = 0
		beam.Width1 = 0
		beam.Parent = core
		table.insert(self.rays, { b = beam, ph = random:NextNumber(0, 6) })
	end
end

function Finale2:_rec(player)
	local character = player.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return nil end
	local char = self.chars[player]
	if char and char.char == character then return char end
	local char2 = {
		p = player,
		char = character,
		root = humanoidRootPart,
		head = character:FindFirstChild("Head"),
		joints = {},
		seed = player.UserId * 7919 % 1000 / 1000,
	}
	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("Motor6D") or descendant:IsA("AnimationConstraint") then
			char2.joints[descendant.Name] = char2.joints[descendant.Name] or descendant
		end
	end
	char2.pos0 = humanoidRootPart.Position
	local lookVector = humanoidRootPart.CFrame.LookVector
	char2.yaw0 = math.atan2(-lookVector.X, -lookVector.Z)
	local vector3 = Vector3.new(self.c0.X - char2.pos0.X, 0, self.c0.Z - char2.pos0.Z)
	char2.yaw1 = char2.yaw0 + angDiff(char2.yaw0, math.atan2(-vector3.X, -vector3.Z))
	char2.turnAt = Finale.TurnAt + char2.seed * 0.45
	char2.shockAt = Finale.ShockAt + char2.seed * 0.5
	char2.slipAt = Finale.SlipAt + char2.seed * 7.31 % 1 * 0.9
	self.chars[player] = char2
	return char2
end

function Finale2:_people()
	for _, player in ipairs(Players:GetPlayers()) do
		if player:GetAttribute("AdminRaid") then self:_rec(player) end
	end
	for k, char in pairs(self.chars) do
		if not k.Parent or not char.char.Parent then self.chars[k] = nil end
	end
end

function Finale2:_pose()
	if self.lite then return end
	if self.dead then return end
	local result = self:_f()
	local raid = self.raid
	local v = (result - 0.2) / 2.6
	local relax = smooth(v)
	if raid then
		for _, char in pairs(raid.chars) do
			char.relax = relax
			char.atk = nil
		end
		raid:_pose(true)
	end
	local eggC = self:_eggC(result)
	local now = os.clock()
	for _, char in pairs(self.chars) do
		local joints = char.joints
		if char.char.Parent and char.root.Parent then
			local position = char.head and char.head.Position or char.root.Position + Vector3.new(0, 1.6, 0)
			local localVector = char.root.CFrame:VectorToObjectSpace(eggC - position)
			local v2 = math.atan2(
				localVector.Y,
				math.sqrt(localVector.X * localVector.X + localVector.Z * localVector.Z)
			)
			local clamped = math.clamp(math.atan2(-localVector.X, -localVector.Z), -0.9, 0.9)
			local sin = math.sin(now * 1.6 + char.seed * 6.2)
			local v3 = (result - char.shockAt) / 1.15
			local smoothed = smooth(v3)
			local alpha = math.max(0.5 * smooth((result - 0.9) / 1.8), smoothed)

			local rx = (v2 * 0.2 + math.rad(6)) * smoothed + sin * 0.013962634015954637 * smoothed
			local rx2 = math.clamp(v2 - rx, -0.1, math.rad(42))
			if joints.Waist and alpha > 0.001 then
				joints.Waist.Transform = joints.Waist.Transform:Lerp(
					CFrame.Angles(rx, clamped * 0.3, 0),
					math.max(smoothed, alpha * 0.5)
				)
			end
			if joints.Neck and alpha > 0.001 then
				joints.Neck.Transform = joints.Neck.Transform:Lerp(CFrame.Angles(rx2, clamped * 0.5, 0), alpha)
			end

			local v4 = (result - char.shockAt - 0.1) / 1
			local alpha2 = smooth(v4)
			if alpha2 > 0.001 then
				if joints.LeftShoulder then
					joints.LeftShoulder.Transform = joints.LeftShoulder.Transform:Lerp(
						CFrame.Angles(math.rad(9), 0, math.rad(-7)),
						alpha2
					)
				end
				if joints.LeftElbow then
					joints.LeftElbow.Transform = joints.LeftElbow.Transform:Lerp(
						CFrame.Angles(math.rad(16), 0, 0),
						alpha2
					)
				end
				if joints.LeftWrist then
					joints.LeftWrist.Transform = joints.LeftWrist.Transform:Lerp(
						CFrame.Angles(math.rad(8), 0, 0),
						alpha2
					)
				end
			end

			local v5 = (result - char.slipAt + 0.08) / 0.75
			local alpha3 = smooth(v5)
			if alpha3 > 0.001 then
				if joints.RightShoulder then
					joints.RightShoulder.Transform = joints.RightShoulder.Transform:Lerp(
						CFrame.Angles(math.rad(9), 0, math.rad(7)),
						alpha3
					)
				end
				if joints.RightElbow then
					joints.RightElbow.Transform = joints.RightElbow.Transform:Lerp(
						CFrame.Angles(math.rad(18), 0, 0),
						alpha3
					)
				end
				if joints.RightWrist then
					joints.RightWrist.Transform = joints.RightWrist.Transform:Lerp(
						CFrame.Angles(math.rad(10), 0, 0),
						alpha3
					)
				end
			end
		end
	end
end

function Finale2:_ownerFrame(breakAt: number, eggC: Vector3, p: number)
	local raid = self.raid
	local ownerRec = raid and raid.ownerRec
	if not ownerRec then return end
	local now = os.clock()
	local v = (breakAt - 0.2) / 2.6
	ownerRec.relax = smooth(v)
	ownerRec.atk = nil
	local plan = raid:_planFor(ownerRec, now)
	ownerRec.plan = plan
	local actor, ground, rootCF, st = ownerRec.actor, ownerRec.ground, ownerRec.rootCF, ownerRec.st
	local v2 = (breakAt - (Finale.ShockAt + 0.2)) / 1.15
	local smoothed = smooth(v2)
	local position = actor.cf and actor.cf.Head and actor.cf.Head.Position or rootCF.Position + Vector3.new(0, 1.6, 0)
	local localVector = rootCF:VectorToObjectSpace(eggC - position)
	local v3 = math.atan2(localVector.Y, math.sqrt(localVector.X * localVector.X + localVector.Z * localVector.Z))
	local product = (v3 * 0.2 + math.rad(6)) * smoothed
	local rx = math.clamp(v3 - product, 0, math.rad(40)) * math.max(smoothed, 0.5 * smooth((breakAt - 0.9) / 1.8))
	local hipWidth = actor.hipWidth or 0.45
	st.root = rootCF * CFrame.new(0, -plan.drop, plan.fwd)
	st.pose = {
		Waist = CFrame.Angles(rad(plan.wX) + product, rad(plan.wY), rad(plan.wZ)), Neck = CFrame.Angles(rx, 0, 0),
		RightShoulder = CFrame.Angles(math.rad(9), 0, math.rad(7)), RightElbow = CFrame.Angles(math.rad(18), 0, 0),
		LeftShoulder = CFrame.Angles(math.rad(9), 0, math.rad(-7)), LeftElbow = CFrame.Angles(math.rad(16), 0, 0),
	}
	st.fL, st.fwdL = ground * Vector3.new(-hipWidth, 0, 0) + ground:VectorToWorldSpace(plan.lf), ground.LookVector
	st.fR, st.fwdR = ground * Vector3.new(hipWidth, 0, 0) + ground:VectorToWorldSpace(plan.rf), (
		ground.LookVector
		+ ground.RightVector * 0.35
	).Unit
	local v4 = Finale.SlipAt + 0.35
	local hR = rootCF * plan.g
	local worldVector = rootCF:VectorToWorldSpace(plan.d)
	local poleR = rootCF:VectorToWorldSpace(Vector3.new(1, -0.5, 0.45).Unit)
	local v5 = (breakAt - v4 + 0.08) / 0.75
	local wR = 1 - smooth(v5)
	st.hR = hR
	st.poleR = poleR
	st.wR = wR
	local hL = rootCF * plan.lh
	local poleL = rootCF:VectorToWorldSpace(Vector3.new(-0.7, -1, 0.2).Unit)
	local v6 = (breakAt - Finale.ShockAt - 0.3) / 1
	st.hL, st.poleL, st.wL = hL, poleL, 1 - smooth(v6)

	st.look, st.lookW = nil, 0
	Rig.Apply(actor, st)
	if ownerRec.spear then
		if not ownerRec.fall then
			local rightHand = actor.cf and actor.cf.RightHand
			local v7 = if rightHand then rightHand.Position else hR
			local cf = Rig.SpearFrame(v7, (ownerRec.len or 7.6) - plan.Lf, worldVector, rootCF.RightVector)
			ownerRec.spear.cf = cf
			ownerRec.spear:SetVisible(true)
			self:_trackSpear(ownerRec, cf, ownerRec.len or 7.6)
			if v4 <= breakAt then
				self:_slip(ownerRec, rootCF.LookVector, rootCF.RightVector, 0.37, rootCF.Position)
			end
		end
		if ownerRec.fall then self:_stepSpear(ownerRec, p) end
		Rig.CommitSpears({ ownerRec.spear })
	end
end

function Finale2:_trackSpear(state, cf: CFrame, y: number)
	local position = cf.Position
	local position2 = (cf * CFrame.new(0, y, 0)).Position
	local lastA = state.lastA or position
	local lastB = state.lastB or position2
	state.prevA = lastA
	state.prevB = lastB
	state.lastA = position
	state.lastB = position2
end

function Finale2:_slip(state, lookVector: Vector3, x: Vector3, p: number, position: Vector3)
	local len = state.len or 7.6
	local lastA, lastB = state.lastA, state.lastB
	if not lastA or not lastB then return end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local filterDescendantsInstances = { self.session.folder }
	if self.egg then table.insert(filterDescendantsInstances, self.egg) end
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then table.insert(filterDescendantsInstances, player.Character) end
	end
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local raycastResult = Workspace:Raycast(position + Vector3.new(0, 3, 0), -Vector3.new(0, 20, 0), raycastParams)
	local v = if raycastResult then raycastResult.Position.Y else self.top

	local difference = (lastA - (state.prevA or lastA)) / (1 / 60) * 0.4 - Vector3.new(0, 2.2, 0)
	local sum = (lastB - (state.prevB or lastB)) / (1 / 60) * 0.4
		- Vector3.new(0, 1.6, 0)
		+ flat(lookVector) * (p + 1.2)
		+ x * (p - 0.5) * 1.4
	state.fall = {
		a = lastA,
		b = lastB,
		pa = lastA - difference * (1 / 60),
		pb = lastB - sum * (1 / 60),
		len = len,
		gy = v + 0.12,
		x = x,
		hits = 0,
		still = 0,
	}
end

function Finale2:_stepSpear(mine, p: number)
	local fall = mine.fall
	if fall.done then return end
	local count = math.max(1, math.ceil(math.min(p, 0.1) * 120))
	local ratio = math.min(p, 0.1) / count

	for _ = 1, count do
		local difference, difference2 = fall.a - fall.pa, fall.b - fall.pb
		fall.pa, fall.pb = fall.a, fall.b
		fall.a = fall.a + difference * 0.996 + Vector3.new(0, -120, 0) * ratio * ratio
		fall.b = fall.b + difference2 * 0.996 + Vector3.new(0, -120, 0) * ratio * ratio
		for _ = 1, 3 do
			local difference3 = fall.b - fall.a
			local magnitude = difference3.Magnitude
			if magnitude > 0.0001 then
				local v = (magnitude - fall.len) / magnitude * 0.5
				fall.a += difference3 * v
				fall.b -= difference3 * v
			end
		end
		for _, v in ipairs({ "a", "b" }) do
			local vector = fall[v]
			if vector.Y < fall.gy then
				local key = v == "a" and "pa" or "pb"
				local vector_2 = fall[key]
				local ratio2 = (vector.Y - vector_2.Y) / ratio

				vector = Vector3.new(vector.X, fall.gy, vector.Z)
				local vector3 = Vector3.new(
					lerp(vector_2.X, vector.X, 0.45),
					vector.Y + ratio2 * ratio * 0.22,
					lerp(vector_2.Z, vector.Z, 0.45)
				)
				fall[v] = vector
				fall[key] = vector3
				if ratio2 < -9 and fall.hits < 3 and os.clock() - (fall.lastHit or 0) > 0.12 then
					fall.hits += 1
					fall.lastHit = os.clock()
					self:_clatter(vector, math.clamp(-ratio2 / 40, 0.2, 0.75), mine == self.mine)
				end
			end
		end
	end
	local difference = fall.b - fall.a
	local cf = Rig.SpearFrame(fall.a, 0, difference.Unit, fall.x)
	fall.x = cf.RightVector
	mine.spear.cf = cf
	local ratio2 = ((fall.a - fall.pa).Magnitude + (fall.b - fall.pb).Magnitude) / ratio
	fall.still = if ratio2 < 0.5 then fall.still + p else 0
	if fall.still > 0.6 then fall.done = true end
end

function Finale2:_clatter(vector3: Vector3, clamped: number, flag: boolean)
	local now = os.clock()
	if now - (self.clatterSec or 0) > 0.25 then
		self.clatterSec = now
		self.clatterN = 0
	end
	if (self.clatterN or 0) >= (if flag then 6 else 4) then return end
	self.clatterN = (self.clatterN or 0) + 1
	if self.audio then
		self.audio:Play("SpearGround", vector3, clamped * (flag and 1 or 0.7))
		self.audio:Play("MetalDrop", vector3, clamped * (flag and 1.1 or 0.75))
	end
end

function Finale2:_shatter(breakAt: number)
	local position = self:_eggC(Finale.Break)
	self.hidden = {}
	local function hide(instance)
		if instance:IsA("BasePart") or instance:IsA("Decal") or instance:IsA("Texture") then
			table.insert(self.hidden, instance)
			instance.LocalTransparencyModifier = 1
		elseif
			instance:IsA("ParticleEmitter")
			or instance:IsA("Beam")
			or instance:IsA("Light")
			or instance:IsA("Trail")
		then
			instance.Enabled = false
		end
	end
	if self.egg then
		for _, descendant in ipairs(self.egg:GetDescendants()) do
			hide(descendant)
		end
	end
	for _, instance in ipairs(self.carry) do
		hide(instance)
		for _, descendant in ipairs(instance:GetDescendants()) do
			hide(descendant)
		end
	end
	for _, ray in ipairs(self.rays) do
		ray.b.Enabled = false
	end

	self.frags = {}
	local random = Random.new(777)
	for i = 1, 54 do
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		local flag = i % 5 == 0
		part.Material = if flag then Enum.Material.Neon else Enum.Material.SmoothPlastic
		if flag then
			part.Color = Color3.fromRGB(255, 214, 140)
		elseif i % 3 == 0 then
			part.Color = Color3.fromRGB(214, 206, 236)
		else
			part.Color = color3
		end
		part.Size = Vector3.new(random:NextNumber(1.2, 4.6), random:NextNumber(0.4, 1.1), random:NextNumber(1.2, 3.8))
		part.CastShadow = not flag
		local unit = (
			CFrame.fromAxisAngle(Vector3.yAxis, random:NextNumber(0, 2 * math.pi))
			* Vector3.new(1, random:NextNumber(-0.7, 0.8), 0)
		).Unit
		local p0 = position + unit * (self.Rr * random:NextNumber(0.55, 0.85))
		part.CFrame = CFrame.lookAt(p0, p0 + unit)
		part.Parent = self.folder
		table.insert(self.frags, {
			part = part, p0 = p0, v = unit * random:NextNumber(26, 58) + Vector3.yAxis * random:NextNumber(6, 18),
			spin = Vector3.new(random:NextNumber(-7, 7), random:NextNumber(-7, 7), random:NextNumber(-7, 7)), r0 = part.CFrame
				- p0,
			life = random:NextNumber(1.6, 2.6),
		})
	end
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Material = Enum.Material.Neon
	part.Color = Color3.fromRGB(255, 222, 150)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Size = Vector3.new(6, 6, 6)
	part.CFrame = CFrame.new(position)
	part.Parent = self.folder
	self.flashBall = part
	local part2 = Instance.new("Part")
	part2.Shape = Enum.PartType.Cylinder
	part2.Material = Enum.Material.Neon
	part2.Color = Color3.fromRGB(255, 226, 160)
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.CastShadow = false
	part2.Size = Vector3.new(0.35, 6, 6)
	part2.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	part2.Parent = self.folder
	self.ring = part2
	local raid = self.raid
	if raid and raid.att then
		raid.att.WorldCFrame = CFrame.new(position)
		raid.em.burst:Emit(46)
		raid.em.gold:Emit(30)
		raid.em.streak:Emit(24)
		raid.em.heavy:Emit(2)
	end
	self.breakAt = breakAt

	if self.audio then
		self.audio:Play("FinalImpact", position, 1)
		self.audio:Play("DeepBoom", nil, 1)
		self.audio:Play("Shatter", nil, 1)
		task.delay(0.45, function()
			if not self.dead and self.audio then self.audio:Play("Debris", position, 1) end
		end)
		self.audio:Play("Crack", position, 0.95)
		self.audio:Play("ImpactB", nil, 0.75)
	end
	if raid then raid:_snd("EggCrack3", nil, 0.95, 0.72, true) end
end

local function stripModel(instance)
	for _, descendant in ipairs(instance:GetDescendants()) do
		if
			descendant:IsA("LuaSourceContainer")
			or descendant:IsA("Sound")
			or descendant:IsA("AnimationController")
			or descendant:IsA("Humanoid")
			or descendant:IsA("BillboardGui")
		then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		end
	end
end

local function rewardLines(spear: boolean)
	local Shared = ReplicatedStorage:WaitForChild("Shared")
	local color = Color3.fromRGB(140, 255, 110)
	local color4 = Color3.fromRGB(255, 196, 70)
	local color5 = Color3.fromRGB(255, 222, 90)
	local color6 = Color3.fromRGB(230, 228, 240)
	local function pct(x: number): string
		return tostring(math.floor(x + 0.5)) .. "%"
	end
	if spear then
		local success, result = pcall(function()
			return require(Shared:WaitForChild("SpearCatalog"))
		end)
		local starpiercerSpear = if success and result and result.Get then result.Get("Starpiercer_Spear") else nil
		local luckMultiplier = starpiercerSpear and tonumber(starpiercerSpear.LuckMultiplier) or 2
		local trainingPowerBonus = starpiercerSpear and tonumber(starpiercerSpear.TrainingPowerBonus) or 0.45
		return {
			name = string.upper(tostring(starpiercerSpear and starpiercerSpear.DisplayName or "Starpiercer")),
			grad = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(196, 140, 255)), ColorSequenceKeypoint.new(
					0.35,
					Color3.fromRGB(255, 120, 230)
				),
				ColorSequenceKeypoint.new(0.65, Color3.fromRGB(226, 206, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(176, 110, 255)),
			}),
			stats = {
				{
					"×"
						.. (if luckMultiplier == math.floor(luckMultiplier) then tostring(luckMultiplier) else string.format("%.1f", luckMultiplier))
						.. " Luck",
					color,
				},
				{ "+" .. pct(trainingPowerBonus * 100) .. " Training Power", color4 },
				{ "🔒 Event Exclusive", color6, true },
			},
		}
	end
	local success, result = pcall(function()
		return require(Shared:WaitForChild("EventRewardConfig"))
	end)
	local creature = if success and result then result.Creature else nil
	local success2, result2 = pcall(function() return require(Shared:WaitForChild("PetConfig")) end)
	local v = if success2 and result2 and creature then result2.Get(creature.PetId) else nil
	return {
		name = string.upper(tostring(v and v.DisplayName or "Astral Regent")),
		grad = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 214, 110)), ColorSequenceKeypoint.new(
				0.35,
				Color3.fromRGB(255, 250, 232)
			),
			ColorSequenceKeypoint.new(0.65, Color3.fromRGB(206, 168, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 200, 90)),
		}),
		stats = {
			{ "+" .. pct(tonumber(creature and creature.OwnBonusPct) or 150) .. " Individual Income", color5 },
			{ "+" .. pct(tonumber(creature and creature.GlobalIncomePct) or 10) .. " Permanent Income", color5 },
			{ "+" .. pct(tonumber(creature and creature.LuckPct) or 50) .. " Permanent Luck", color },
			{ "🔒 Event Exclusive", color6, true },
		},
	}
end
function Finale2:_buildReveal()
	if self.rewards then return end
	self.rewards = {}
	local adminEventAssets = ReplicatedStorage:FindFirstChild("AdminEventAssets")
	local position = self:_eggC(Finale.Break)
	local list = {
		{ name = "FinaleSpear", fallback = "PropSpear", label = Finale.Reveal.SpearLabel, side = -1, spear = true },
		{ name = "FinaleCreature", label = Finale.Reveal.CreatureLabel, side = 1 },
	}
	for _, item in ipairs(list) do
		local model = adminEventAssets
			and (
				adminEventAssets:FindFirstChild(item.name)
				or item.fallback and adminEventAssets:FindFirstChild(item.fallback)
			)
		if model and model:IsA("Model") then
			local clone = model:Clone()
			stripModel(clone)
			local _, size = clone:GetBoundingBox()
			local v = if item.spear then 10 else 8.5
			local ratio = v / math.max(size.X, size.Y, size.Z, 0.1)
			pcall(function() clone:ScaleTo(clone:GetScale() * ratio) end)
			clone.Parent = self.folder
			local reward = { model = clone, label = item.label, side = item.side, spear = item.spear, parts = {} }
			for _, descendant in ipairs(clone:GetDescendants()) do
				if descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") then
					table.insert(reward.parts, descendant)
					descendant.LocalTransparencyModifier = 1
				end
			end
			if item.spear then
				reward.proto = Rig.SpearProto(clone)
				reward.list = {}
				for _, part in ipairs(clone:GetDescendants()) do
					if part:IsA("BasePart") then table.insert(reward.list, part) end
				end
			else
				local cframe, size2 = clone:GetBoundingBox()
				reward.off = clone:GetPivot():ToObjectSpace(cframe)
				reward.half = size2.Y / 2
			end

			local glow = Finale.Reveal.Glow or {}
			local highlight = Instance.new("Highlight")
			highlight.Adornee = clone
			highlight.DepthMode = Enum.HighlightDepthMode.Occluded
			highlight.FillColor = glow.Fill or Color3.fromRGB(255, 220, 150)
			highlight.FillTransparency = 1
			highlight.OutlineColor = glow.Outline or Color3.fromRGB(255, 232, 170)
			highlight.OutlineTransparency = 1
			highlight.Parent = clone
			reward.hl = highlight
			local host = SpearVFXKit.part(
				"AE_RewardHost",
				Vector3.new(0.2, 0.2, 0.2),
				CFrame.new(position),
				self.folder
			)
			reward.host = host
			local att = SpearVFXKit.att(host, "A")
			reward.light = SpearVFXKit.light(att, glow.Light or Color3.fromRGB(255, 226, 170), 18, 0)
			reward.aura = SpearVFXKit.emitter(att, {
				Name = "Aura", Texture = SpearVFXKit.Tex.GlowSoft, Color = ColorSequence.new(glow.Aura1 or color2, glow.Aura2 or color),
				Size = SpearVFXKit.ns(0, 7, 1, 10), Transparency = SpearVFXKit.ns(0, 0.72, 0.5, 0.78, 1, 1), Lifetime = NumberRange.new(1.2, 1.6),
				Speed = NumberRange.new(0), Rate = 0, LightEmission = 1, Brightness = 1.2, ZOffset = -4, LockedToPart = true,
			})
			reward.spark = SpearVFXKit.emitter(att, {
				Name = "Sparkle", Texture = SpearVFXKit.Tex.Spark, Color = ColorSequence.new(glow.Aura1 or color2, glow.Aura2 or color),
				Size = SpearVFXKit.ns(0, 0.28, 1, 0), Transparency = SpearVFXKit.ns(0, 0, 0.8, 0.3, 1, 1), Lifetime = NumberRange.new(1, 1.6),
				Speed = NumberRange.new(1.2, 2.6),
				Spread = 180,
				Acceleration = Vector3.new(0, 1.6, 0),
				Rate = 0,
				Brightness = 2.4,
			})

			if not self.labelGui then
				local aeRewardLabels = Instance.new("ScreenGui")
				aeRewardLabels.Name = "AE_RewardLabels"
				aeRewardLabels.ResetOnSpawn = false
				aeRewardLabels.IgnoreGuiInset = true
				aeRewardLabels.DisplayOrder = 58
				aeRewardLabels.Parent = LocalPlayer:WaitForChild("PlayerGui")
				self.labelGui = aeRewardLabels
				RunService:BindToRenderStep(
					"AdminFinaleLabels",
					Enum.RenderPriority.Last.Value + 5,
					function() self:_placeLabels() end
				)
			end
			local rewardLabel = Instance.new("Frame")
			rewardLabel.Name = "RewardLabel"
			rewardLabel.BackgroundTransparency = 1
			rewardLabel.AnchorPoint = Vector2.new(0.5, 0)
			rewardLabel.Visible = false
			rewardLabel.Parent = self.labelGui
			reward.lblOff = Vector3.new(0, -(item.spear and 5.9 or (reward.half or 4.5) + 1.3), 0)
			self.bbs = self.bbs or {}
			table.insert(self.bbs, rewardLabel)

			local rewardLines2 = rewardLines(item.spear == true)
			local len = #rewardLines2.stats
			reward.lblW, reward.lblH = 11, len * 0.82 + 1.35
			local yScale = 1.35 / (len * 0.82 + 1.35)
			local lbl, lblStroke = UIKit.Label(rewardLabel, rewardLines2.name, 30, {
				Size = UDim2.fromScale(1, yScale),
			})
			lbl.TextScaled = true
			if lblStroke then lblStroke.Thickness = 2.8 end
			local uiGradient = Instance.new("UIGradient")
			uiGradient.Color = rewardLines2.grad
			uiGradient.Parent = lbl
			local uiScale = Instance.new("UIScale")
			uiScale.Parent = lbl
			local stats = {}
			local ratio2 = (1 - yScale) / len
			for i, stat in ipairs(rewardLines2.stats) do
				local label, v2 = UIKit.Label(rewardLabel, stat[1], 20, {
					Position = UDim2.fromScale(0, yScale + (i - 1) * ratio2),
					Size = UDim2.fromScale(1, ratio2 * (stat[3] and 0.72 or 0.92)),
					TextColor3 = stat[2],
					TextTransparency = 1,
				})
				label.TextScaled = true
				if v2 then v2.Transparency = 1 end
				table.insert(stats, { l = label, s = v2 })
			end
			reward.bb = rewardLabel
			reward.lbl = lbl
			reward.lblStroke = lblStroke
			reward.lblScale = uiScale
			reward.nameGrad = uiGradient
			reward.stats = stats
			table.insert(self.rewards, reward)
		end
	end
end

function Finale2:_placeLabels()
	if self.dead or not self.rewards then return end
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	if self.labelGui and not self.labelGui.Enabled and not self.lite then
		self.labelGui.Enabled = true
	end
	local viewportSize = currentCamera.ViewportSize
	local v = math.tan(math.rad(currentCamera.FieldOfView) / 2)

	local bars = AdminEventConfig.Bars or {}
	local clamped = math.clamp(
		(1 - viewportSize.X / math.max(viewportSize.Y, 1) / (bars.Target or 2.25)) / 2,
		bars.Min or 0.06,
		bars.Max or 0.115
	)
	local v2 = viewportSize.Y * (1 - clamped) - 8
	for _, reward in ipairs(self.rewards) do
		if reward.bb then
			local visible = reward.lblOn == true and not self.lite and reward.host ~= nil
			if visible then
				local worldPoint = reward.host.Position + (reward.lblOff or Vector3.zero)
				local viewportPoint, onScreen = currentCamera:WorldToViewportPoint(worldPoint)
				local distance = (worldPoint - currentCamera.CFrame.Position).Magnitude
				visible = onScreen and distance > 0.5 and distance < 250
				if visible then
					local ratio = viewportSize.Y / (2 * distance * v)
					local xOffset, yOffset = reward.lblW * ratio, reward.lblH * ratio
					local v3 = viewportSize.Y * 0.34
					if yOffset > v3 then
						xOffset = xOffset * v3 / yOffset
						yOffset = v3
					end
					reward.bb.Size = UDim2.fromOffset(xOffset, yOffset)
					reward.bb.Position = UDim2.fromOffset(viewportPoint.X, math.min(viewportPoint.Y, v2 - yOffset))
				end
			end
			if reward.bb.Visible ~= visible then reward.bb.Visible = visible end
		end
	end
end

function Finale2:_revealFrame(breakAt: number)
	if not self.rewards then return end
	local eggC = self:_eggC(Finale.Break)
	local v = (breakAt - Finale.RevealAt) / 1.25
	local result = outCubic(v)
	local now = os.clock()
	local right = self.right
	for i, reward in ipairs(self.rewards) do
		local v2 = math.sin(now * 1.4 + i * 1.7) * 0.28
		local position = eggC + right * (reward.side * 6.2 * result) + Vector3.yAxis * (v2 + 0.6 * result)
		local v3 = v * 1.4
		local localTransparencyModifier = 1 - smooth(v3)
		for _, part in ipairs(reward.parts) do
			part.LocalTransparencyModifier = localTransparencyModifier
		end
		reward.host.CFrame = CFrame.new(position)
		if reward.spear and reward.proto then
			local sum = now * 0.8 + i
			local cframe = CFrame.fromAxisAngle(Vector3.yAxis, sum) * right
			local unit = (CFrame.fromAxisAngle(cframe, math.rad(10)) * Vector3.yAxis).Unit
			local spearFrame = Rig.SpearFrame(position, reward.proto.len * 0.5, unit, cframe)
			local cframes = {}
			for j in ipairs(reward.list) do
				cframes[j] = spearFrame * reward.proto.offs[j]
			end
			pcall(function()
				Workspace:BulkMoveTo(reward.list, cframes, Enum.BulkMoveMode.FireCFrameChanged)
			end)
		else
			local cframe = CFrame.lookAt(position, position + self.fwd)
				* CFrame.Angles(0, math.sin(now * 0.6) * math.rad(22), 0)
			reward.model:PivotTo(cframe * reward.off:Inverse())
		end
		local v4 = (breakAt - Finale.RevealAt - 0.2) / 1.2
		local t = smooth(v4)
		reward.hl.FillTransparency = lerp(1, 0.86, t)
		reward.hl.OutlineTransparency = lerp(1, 0.3, t)
		reward.light.Brightness = 2.2 * t
		reward.aura.Rate = 6 * t * SpearVFXKit.RateScale
		reward.spark.Rate = 8 * t * SpearVFXKit.RateScale

		if reward.spear and reward.vfx == nil and localTransparencyModifier < 0.5 then
			local success, result2 = pcall(SpearVFX.StartIdle, reward.model)
			reward.vfx = if success and result2 then result2 else false
		end
		if reward.vfx then pcall(function() reward.vfx:Update(now) end) end

		local v5 = (breakAt - Finale.LabelsAt) / 0.5
		if v5 >= 0 then
			reward.lblOn = true
			reward.lblScale.Scale = outBack(v5, 1.8)
			local v6 = v5 * 2
			local remaining = 1 - smooth(v6)
			reward.lbl.TextTransparency = remaining
			if reward.lblStroke then reward.lblStroke.Transparency = remaining end

			for j, stat in ipairs(reward.stats or {}) do
				local v7 = (v5 - 0.45 - (j - 1) * 0.32) * 2.4
				local smoothed = smooth(v7)
				stat.l.TextTransparency = 1 - smoothed
				if stat.s then stat.s.Transparency = 1 - smoothed end
			end
		end
		if reward.nameGrad then
			reward.nameGrad.Offset = Vector2.new(math.sin(now * 0.9 + i * 1.3) * 0.35, 0)
		end
	end
end

local function look(position: Vector3, target: Vector3): CFrame
	return CFrame.lookAt(position, target)
end

function Finale2:_me()
	local char = self.chars[LocalPlayer]
	if char then return char end
	for _, char2 in pairs(self.chars) do
		return char2
	end
	return nil
end

function Finale2:_other(p)
	local foundChar
	local minValue = math.huge
	for _, char in pairs(self.chars) do
		if char ~= p then
			local difference = math.abs(char.seed - 0.5)
			if difference < minValue then
				foundChar = char
				minValue = difference
			end
		end
	end
	return foundChar
end

function Finale2:_dropShot(p: number)
	local shots = Finale.Shots
	local result = self:_me()
	local c0, top = self.c0, self.top
	local vector = if result and result.pos0 then result.pos0 else c0 + self.fwd * (self.Rr + 6)
	local vector_2 = flat(vector - c0)
	local dropInward = self.dropInward or 3.4
	local function camAt(dropSide: number, p: number)
		local product = vector_2:Cross(Vector3.yAxis).Unit * dropSide
		return Vector3.new(vector.X, top, vector.Z)
			- vector_2 * (dropInward + p * 0.3)
			+ product * (6.2 - p * 0.6)
			+ Vector3.yAxis * (p * 0.3 + 2)
	end
	if not self.dropSide then
		local dropSide, minSum = 1, math.huge
		for _, v in ipairs({ 1, -1 }) do
			local product = vector_2:Cross(Vector3.yAxis).Unit * v
			local vector_3 = Vector3.new(vector.X, top, vector.Z)
				- vector_2 * (dropInward + 0)
				+ product * 6.2
				+ Vector3.new(0, 2, 0)

			local vector3 = Vector3.new(vector_3.X, 0, vector_3.Z)
			local vector3_2 = Vector3.new(vector.X, 0, vector.Z)
			local vector_4 = vector3_2 - vector3
			local sum = 0
			for _, char in pairs(self.chars) do
				if char ~= result and char.pos0 then
					local vector3_3 = Vector3.new(char.pos0.X, 0, char.pos0.Z)
					local distance = (vector3_3 - vector3).Magnitude
					if distance < 3.5 then sum += (3.5 - distance) * 4 end
					local clamped = math.clamp(
						(vector3_3 - vector3):Dot(vector_4) / math.max(0.001, vector_4:Dot(vector_4)),
						0,
						1
					)
					if (vector3 + vector_4 * clamped - vector3_3).Magnitude < 1.5 and clamped < 0.85 then
						sum += 6
					end
				end
			end

			if self.egg then
				local raycastParams = RaycastParams.new()
				raycastParams.FilterType = Enum.RaycastFilterType.Include
				raycastParams.FilterDescendantsInstances = { self.egg }
				local vector3_3 = Vector3.new(vector.X, top + 2.4, vector.Z)
				if Workspace:Raycast(vector3_3, vector_3 - vector3_3, raycastParams) then
					sum += 8
				end
			end
			if sum < minSum then
				dropSide = v
				minSum = sum
			end
		end
		self.dropSide = dropSide
		if minSum >= 8 then self.dropInward = 1.6 end
	end
	local ratio = (p - shots.Drop) / math.max(0.1, shots.React - shots.Drop)
	local smoothed = smooth(ratio)
	local position = camAt(self.dropSide, smoothed)
	local product = vector_2:Cross(Vector3.yAxis).Unit * self.dropSide
	local target = Vector3.new(vector.X, top, vector.Z)
		+ Vector3.yAxis * (2.4 + 0.25 * smoothed)
		- vector_2 * 0.3
		+ product * 0.2
	return look(position, target), 64
end

function Finale2:_shot(breakAt: number)
	local shots = Finale.Shots
	local c0 = self.c0
	local rr = self.Rr
	local top = self.top
	local fwd = self.fwd
	local right = self.right
	local target = self:_eggC(breakAt)
	local result = self:_me()
	if breakAt < shots.Low then
		local ratio = breakAt / shots.Low
		local position = c0 + fwd * (rr + 64 - 8 * smooth(ratio)) + right * 22 + Vector3.new(0, top + 17 - c0.Y, 0)
		return look(position, Vector3.new(c0.X, top + self.H * 0.3 + self:_rise(breakAt), c0.Z)), 50
	elseif breakAt < (shots.Drop or shots.React) then
		local ratio = (breakAt - shots.Low) / (shots.React - shots.Low)
		local vector = if result then result.pos0 else c0 + fwd * (rr + 6)
		local vector_2 = flat(vector - c0)
		local unit = vector_2:Cross(Vector3.yAxis).Unit
		local position = Vector3.new(vector.X, top + 0.9 + 1.2 * smooth(ratio), vector.Z) + vector_2 * 3.6 + unit * 2.6
		return look(position, target + Vector3.yAxis * (self.H * 0.12)), 64
	elseif breakAt < shots.React then
		return self:_dropShot(breakAt)
	elseif breakAt < shots.Close then
		local v = result
		local ratio = (breakAt - shots.React) / (shots.React2 - shots.React)
		if shots.React2 <= breakAt then
			v = self:_other(result) or result
			ratio = (breakAt - shots.React2) / (shots.Close - shots.React2)
		end
		if v and v.head then
			local position = v.head.Position
			local vector = flat(c0 - position)
			local product = vector:Cross(Vector3.yAxis).Unit * (shots.React2 <= breakAt and -1 or 1)
			local position2 = position + product * (5.6 - 0.6 * smooth(ratio)) - vector * 0.9 - Vector3.new(0, 0.7, 0)
			return look(position2, position + vector * 0.9 + Vector3.new(0, 0.7, 0)), 46
		end
		local position = c0 + fwd * (rr + 20) + Vector3.new(0, top + 2 - c0.Y, 0)
		return look(position, target), 50
	elseif breakAt < Finale.Break then
		local clamp01_2 = clamp01((math.min(breakAt, Finale.Silence) - shots.Close) / (Finale.Silence - shots.Close))
		local cframe = self:_eggT(breakAt)
		if not self.closeTarget then
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Include
			raycastParams.FilterDescendantsInstances = { self.egg }
			local closeTargets = {}
			for _, crack in ipairs(self.cracks or {}) do
				table.insert(closeTargets, crack)
			end
			for _, v in ipairs(self.raid and self.raid.fractures or {}) do
				if not v.small then table.insert(closeTargets, { p = v.pos, n = v.n }) end
			end
			for _, closeTarget in ipairs(closeTargets) do
				local product = cframe * closeTarget.p
				local worldVector = cframe:VectorToWorldSpace(closeTarget.n)
				local raycastResult = Workspace:Raycast(product + worldVector * 0.6, worldVector * 9, raycastParams)
				if not raycastResult and worldVector.Y > -0.4 then
					self.closeTarget = closeTarget
					break
				end
			end

			self.closeTarget = self.closeTarget or {
				p = c0 + CFrame.fromAxisAngle(Vector3.yAxis, math.rad(45)) * fwd * (rr * 0.75),
				n = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(45)) * fwd,
			}
		end
		local product = cframe * self.closeTarget.p
		local vector = flat(cframe:VectorToWorldSpace(self.closeTarget.n))

		local cross = vector:Cross(Vector3.yAxis)
		local unit = cross.Unit
		local position = product
			+ vector * (21 - 4.5 * smoother(clamp01_2))
			+ unit * 3.2
			+ Vector3.yAxis * (3.2 - 1.2 * clamp01_2)
		return look(position, product:Lerp(target, 0.3) + Vector3.new(0, 0.6, 0)), 50
	elseif breakAt < shots.Reveal then
		local ratio = (breakAt - Finale.Break) / (shots.Reveal - Finale.Break)
		local eggC = self:_eggC(Finale.Break)
		local position = c0 + fwd * (rr + 26 + 5 * smooth(ratio)) - right * 8 + Vector3.new(0, top + 9 - c0.Y, 0)
		return look(position, eggC:Lerp(Vector3.new(c0.X, top + 2, c0.Z), 0.4)), 64
	end

	local eggC = self:_eggC(Finale.Break)
	local look2 = look(eggC + fwd * 24 + Vector3.new(0, 1.4, 0), eggC + Vector3.new(0, 0.6, 0))
	local vector = eggC - right * 6.2 + Vector3.new(0, 0.6, 0)
	local vector_2 = eggC + right * 6.2 + Vector3.new(0, 0.6, 0)

	local look3 = look(vector + fwd * 19.5 + right * 1.5 + Vector3.new(0, 0.2, 0), vector - Vector3.new(0, 0.7, 0))
	local look4 = look(vector_2 + fwd * 19.5 - right * 1.5 + Vector3.new(0, 0.2, 0), vector_2 - Vector3.new(0, 0.7, 0))
	local v, v2, v3 = shots.Reveal + 1.6, shots.Reveal + 3, shots.Reveal + 4.4

	local v4
	if v > breakAt then
		v4 = look2
	elseif v2 > breakAt then
		v4 = look2:Lerp(look3, smoother((breakAt - v) / 0.9))
	elseif v3 > breakAt then
		v4 = look3:Lerp(look4, smoother((breakAt - v2) / 1))
	else
		v4 = look4:Lerp(look2, smoother((breakAt - v3) / 1))
	end
	return v4, 46
end

function Finale2:_buildBlack()
	if self.gui then return end
	local adminFinaleGui = Instance.new("ScreenGui")
	adminFinaleGui.Name = "AdminFinaleGui"
	adminFinaleGui.ResetOnSpawn = false
	adminFinaleGui.IgnoreGuiInset = true
	adminFinaleGui.DisplayOrder = 500
	adminFinaleGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	self.gui = adminFinaleGui
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Parent = adminFinaleGui
	self.bg = frame
	local frame2 = Instance.new("Frame")
	frame2.AnchorPoint = Vector2.new(0.5, 0.5)
	frame2.Position = UDim2.fromScale(0.5, 0.5)
	frame2.Size = UDim2.fromOffset(900, 400)
	frame2.BackgroundTransparency = 1
	frame2.Parent = frame
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = frame2
	self.lines = {}
	local len = #Finale.Messages

	local list = { -82, -12, 30, 72 }
	for i, message in ipairs(Finale.Messages) do
		local head = i == 1
		local y = list[i] or (i - (len + 1) / 2) * 40
		local lbl, st = UIKit.Label(frame2, message, if head then 46 else 27, {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, y),
			Size = UDim2.new(1, 0, 0, if head then 60 else 36), TextTransparency = 1, TextWrapped = true,
			TextColor3 = if head then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(200, 200, 208),
		})
		if st then
			st.Transparency = 1
			st.Thickness = if head then 2.8 else 1.6
			st.Color = Color3.fromRGB(8, 8, 12)
		end
		if head then
			local uiGradient = Instance.new("UIGradient")
			uiGradient.Rotation = 90
			uiGradient.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 238, 220))
			uiGradient.Parent = lbl
		end
		table.insert(self.lines, { lbl = lbl, st = st, y = y, head = head })
	end

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.Size = UDim2.fromOffset(820, 230)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = SpearVFXKit.Tex.GlowSoft
	imageLabel.ImageColor3 = Color3.fromRGB(118, 6, 18)
	imageLabel.ImageTransparency = 1
	imageLabel.Parent = frame2
	self.finalGlow = imageLabel
	local text = Finale.FinalLine:gsub("Admin Abuse", '<font color="#E8283C">Admin Abuse</font>', 1)
	local final, finalStroke = UIKit.Label(frame2, text, 50, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 0, 0, 66), TextTransparency = 1, TextWrapped = true, RichText = true, TextColor3 = Color3.fromRGB(255, 255, 255),
	})
	if finalStroke then
		finalStroke.Color = Color3.fromRGB(18, 3, 5)
		finalStroke.Thickness = 3.4
		finalStroke.Transparency = 1
	end
	for _, uiGradient in ipairs(final:GetChildren()) do
		if uiGradient:IsA("UIGradient") then uiGradient:Destroy() end
	end
	local uiScale2 = Instance.new("UIScale")
	uiScale2.Parent = final
	self.final = final
	self.finalStroke = finalStroke
	self.finalScale = uiScale2
	local function fit()
		local viewportSize = Workspace.CurrentCamera.ViewportSize
		uiScale.Scale = math.clamp(math.min(viewportSize.X / 900, viewportSize.Y / 520), 0.62, 1.15)
	end
	fit()
	self.fitConn = Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)

	self.core0 = {}
	for _, coreGuiType in ipairs({
		Enum.CoreGuiType.PlayerList,
		Enum.CoreGuiType.Chat,
		Enum.CoreGuiType.Backpack,
		Enum.CoreGuiType.Health,
		Enum.CoreGuiType.EmotesMenu,
	}) do
		local success, result = pcall(function() return StarterGui:GetCoreGuiEnabled(coreGuiType) end)
		if success then self.core0[coreGuiType] = result end
		pcall(function() StarterGui:SetCoreGuiEnabled(coreGuiType, false) end)
	end
end

function Finale2:_blackFrame(breakAt: number)
	if self.gui then
		local enabled = Finale.Black <= breakAt
		if self.gui.Enabled ~= enabled then self.gui.Enabled = enabled end
	end
	if breakAt < Finale.Black then return end
	self:_buildBlack()
	if self:_once("toBlack", breakAt, Finale.Black, 0.6) and self.audio then
		self.audio:Play("ToBlack", nil, 1)
	end
	local v = (breakAt - Finale.Black) / 0.9
	local backgroundTransparency = 1 - smooth(v)
	if self.bg.BackgroundTransparency ~= backgroundTransparency then
		self.bg.BackgroundTransparency = backgroundTransparency
	end
	local v2 = (breakAt - Finale.MsgOut) / 0.8
	local smoothed = smooth(v2)
	for i, line in ipairs(self.lines) do
		local v3 = (breakAt - (Finale.MsgAt + (i - 1) * Finale.MsgGap)) / 0.85
		local lastTr = 1 - smooth(v3) * (1 - smoothed)
		if line.lastTr ~= lastTr then
			line.lastTr = lastTr
			line.lbl.TextTransparency = lastTr
			if line.st then line.st.Transparency = lastTr end
		end

		local lastDy = math.floor(16 * (1 - outCubic(v3)) + 0.5) / 2
		if line.lastDy ~= lastDy then
			line.lastDy = lastDy
			line.lbl.Position = UDim2.new(0.5, 0, 0.5, line.y + lastDy)
		end
	end
	local v3 = (breakAt - Finale.FinalAt) / 0.65
	local v4 = (breakAt - Finale.FinalOut) / 0.8
	local smoothed2 = smooth(v4)
	local v5 = v3 * 1.4
	local product = smooth(v5) * (1 - smoothed2)
	local lastFtr = 1 - product
	if self.lastFtr ~= lastFtr then
		self.lastFtr = lastFtr
		self.final.TextTransparency = lastFtr
		if self.finalStroke then self.finalStroke.Transparency = lastFtr end
		self.finalGlow.ImageTransparency = 1 - 0.42 * product
	end

	local rotation = if v3 < 1 then -4 * (1 - outCubic(v3)) else 0
	if self.final.Rotation ~= rotation then self.final.Rotation = rotation end

	local scale = (if v3 < 1 then lerp(1.4, 1, outBack(v3, 2.2)) else 1) * (1 + 0.07 * smoothed2)
	if self.finalScale.Scale ~= scale then self.finalScale.Scale = scale end
	if self:_once("finalSnd", breakAt, Finale.FinalAt, 0.6) and self.audio then
		self.audio:Play("FinalHit", nil, 1)
	end
end

function Finale2:_enterLite()
	self.lite = true
	if self.rumble then self.rumble:Stop() end
	local function off(instance)
		if not instance then return end
		for _, descendant in ipairs(instance:GetDescendants()) do
			if
				descendant:IsA("ParticleEmitter")
				or descendant:IsA("Beam")
				or descendant:IsA("Trail")
				or descendant:IsA("Light")
			then
				descendant.Enabled = false
			end
		end
	end
	off(self.session.folder)
	off(Workspace:FindFirstChild("AdminEventEgg"))
	for _, bb in ipairs(self.bbs or {}) do
		bb.Visible = false
	end
	local currentCamera = Workspace.CurrentCamera
	currentCamera.CameraType = Enum.CameraType.Scriptable
	self.skyCF = CFrame.new(0, 20000, 0) * CFrame.Angles(math.rad(90), 0, 0)
	currentCamera.CFrame = self.skyCF
	currentCamera.FieldOfView = 20
end

function Finale2:_render(p: number)
	if self.dead then return end
	local breakAt = self:_f()
	if breakAt >= Finale.Black + 1 then
		if not self.lite then self:_enterLite() end
		local currentCamera = Workspace.CurrentCamera
		if currentCamera.CameraType ~= Enum.CameraType.Scriptable then
			currentCamera.CameraType = Enum.CameraType.Scriptable
		end
		if currentCamera.CFrame ~= self.skyCF then currentCamera.CFrame = self.skyCF end
		self:_blackFrame(breakAt)
		return
	end
	local now = os.clock()
	local raid = self.raid
	self:_people()

	local v = self.session.state and self.session.state.Phase == "Finale" and not self.session.exiting
	for _, char in pairs(self.chars) do
		if v and char.root.Parent and char.root.Anchored then
			local ratio = (breakAt - char.turnAt) / Finale.TurnLen
			local t = smoother(ratio)
			char.root.CFrame = CFrame.new(char.pos0) * CFrame.Angles(0, lerp(char.yaw0, char.yaw1, t), 0)
		end
	end

	local cframe = self:_eggT(breakAt)
	local flag = breakAt >= Finale.Break
	if not flag then
		local parts = {}
		local cframes = {}
		for i, eggPart in ipairs(self.eggParts) do
			parts[#parts + 1] = eggPart
			cframes[#cframes + 1] = cframe * self.egg0[i]
		end
		for i, part in ipairs(self.carry) do
			if part.Parent then
				parts[#parts + 1] = part
				cframes[#cframes + 1] = cframe * self.carry0[i]
			end
		end
		parts[#parts + 1] = self.core
		cframes[#cframes + 1] = cframe * CFrame.new(self.c0)
		pcall(function() Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged) end)
	end

	local maxValue = 0
	for _, v2 in ipairs({ 0.45, 1.3, 2.1, 2.75 }) do
		local difference = breakAt - v2
		if difference >= 0 and difference < 0.6 then
			maxValue = math.max(maxValue, math.exp(-difference * 7) * (1 - math.exp(-difference * 60)))
		end
		if self:_once("beat" .. v2, breakAt, v2, 0.4) and raid then
			raid:_snd("TrainThud", nil, 0.55, 0.62, true)
		end
	end
	local v2 = (breakAt - 3.5) / 6
	local alpha = smooth(v2)
	local v3 = (breakAt - (Finale.Break - 0.55)) / 0.45
	local smoothed = smooth(v3)
	local brightness = (maxValue * 1.3 + 0.4 + 1.9 * alpha) * (1 - 0.75 * smoothed)
	if flag then brightness = 0 end
	self.coreLight.Brightness = brightness
	self.coreLight.Range = 46 + 22 * alpha
	if self.eggLight then self.eggLight.Brightness = 0.25 * brightness end
	if raid and raid.arena and not flag then
		pcall(function()
			raid.arena:Update(now, p, math.max(maxValue, alpha * (math.sin(now * 9) * 0.5 + 0.5)))
		end)
	end

	local v4
	if breakAt < 5 then
		v4 = 0
	else
		v4 = math.floor(lerp(0, #self.rays, smooth((breakAt - 5) / 4.2)) + 0.5)
	end
	for i, ray in ipairs(self.rays) do
		local flag2 = i <= v4 and not flag
		local v5 = math.sin(now * 13 + ray.ph) * 0.25 + 0.75
		local t = (flag2 and 1 or 0) * (1 - smoothed) * v5
		ray.b.Width0 = 0.35 * t
		ray.b.Width1 = 1.9 * t
		ray.b.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, lerp(1, 0.55, t)),
			NumberSequenceKeypoint.new(0.5, lerp(1, 0.8, t)),
			NumberSequenceKeypoint.new(1, 1),
		})
	end

	if raid and not flag then
		local list = { { 5, -0.4, 6.5 }, { 6.2, 0.9, 9 }, { 7.2, 2.4, 5 }, { 8.1, -1.8, 10 }, { 8.8, 3.6, 7.5 } }
		for i, item in ipairs(list) do
			if self:_once("crack" .. i, breakAt, item[1], 0.8) then
				local success, result = pcall(raid._bigFracture, raid, item[2], item[3] + self:_rise(breakAt), 9500 + i)
				if success and result then
					pcall(function() raid:_leakAt(result, 6) end)
					self.cracks = self.cracks or {}
					table.insert(self.cracks, {
						p = cframe:Inverse() * result.pos,
						n = cframe:Inverse():VectorToWorldSpace(result.n),
					})
				end
				self:_carryNew(cframe)
				raid:_snd(
					({ "EggCrack1", "EggCrack2", "EggCrack3" })[(i - 1) % 3 + 1],
					self:_eggC(breakAt),
					0.75,
					0.92 - i * 0.03,
					true
				)
			end
		end
	end

	if self:_once("rumble", breakAt, 0.15, 2) then
		local assets = ReplicatedStorage:FindFirstChild("Assets")
		local sounds = assets and assets:FindFirstChild("Sounds")
		local cineRumble = sounds and sounds:FindFirstChild("CineRumble")
		if cineRumble then
			local cineRumbleClone = cineRumble:Clone()
			cineRumbleClone.Looped = true
			cineRumbleClone.Volume = 0
			cineRumbleClone.PlaybackSpeed = 0.82
			cineRumbleClone.SoundGroup = self.audio and self.audio.sfxGroup or nil
			cineRumbleClone.Parent = self.folder
			cineRumbleClone:Play()
			self.rumble = cineRumbleClone
		end
	end
	if self.rumble then
		local v5 = (breakAt - Finale.Silence) / 0.3
		local remaining = 1 - smooth(v5)
		self.rumble.Volume = (0.55 * smooth(breakAt / 1.5) + 0.25 * alpha) * remaining
	end
	if self:_once("charge1", breakAt, 3) and self.audio then
		self.audio:Play("Charge", nil, 0.55)
	end
	if self:_once("charge2", breakAt, 6.6) and self.audio then
		self.audio:Play("Charge", nil, 0.7)
	end
	if self:_once("res1", breakAt, 1) and self.audio then self.audio:Play("Resonance", nil, 0.5) end

	if self:_once("quake1", breakAt, Finale.RiseAt, 0.8) and self.audio then
		self.audio:Play("Quake", nil, 0.9)
	end
	if self:_once("quake2", breakAt, 5.6, 0.8) and self.audio then
		self.audio:Play("Quake", nil, 0.7)
	end
	if self:_once("rubble1", breakAt, 2.2, 0.8) and self.audio then
		self.audio:Play("Rubble", self:_eggC(breakAt), 1)
	end
	if self:_once("chimes", breakAt, Finale.RevealAt + 0.9, 0.8) and self.audio then
		self.audio:Play("Chimes", nil, 1)
	end

	if flag and not self.breakAt then self:_shatter(breakAt) end
	if self.breakAt then self:_breakFrame(breakAt) end

	if breakAt >= Finale.RevealAt - 0.1 and not self.rewards then
		self:_buildReveal()
		if self.audio and breakAt - Finale.RevealAt < 1 then
			self.audio:Play("Resonance", nil, 0.7)
			self.audio:Play("Choir", nil, 1)
		end
	end
	if self:_once("labels", breakAt, Finale.LabelsAt, 0.6) and self.audio then
		self.audio:Play("Handoff", nil, 0.6)
		self.audio:Play("Shimmer", nil, 1)
	end
	self:_revealFrame(breakAt)

	local spears = {}
	if raid then
		for userId, mine in pairs(raid.chars) do
			if mine.spear then
				local player = mine.char and Players:GetPlayerFromCharacter(mine.char)
				local char = player and self.chars[player]
				if mine.fall then
					self:_stepSpear(mine, p)
				else
					local rightHand = mine.char and mine.char:FindFirstChild("RightHand")
					local humanoidRootPart = mine.char and mine.char:FindFirstChild("HumanoidRootPart")
					if rightHand and humanoidRootPart and mine.caught and mine.plan and mine.R then
						local position = (rightHand.CFrame * CFrame.new(mine.R.grip)).Position
						local worldVector = humanoidRootPart.CFrame:VectorToWorldSpace(mine.plan.d)
						local len = mine.len or 7.6
						local min = math.min(mine.plan.Lf + (mine.lfAdj or 0), len - 0.6)
						local cf = Rig.SpearFrame(position, len - min, worldVector, humanoidRootPart.CFrame.RightVector)
						mine.spear.cf = cf
						mine.spear:SetVisible(true)
						self:_trackSpear(mine, cf, len)
						mine.len = len
						if char and breakAt >= char.slipAt then
							if userId == LocalPlayer.UserId then self.mine = mine end
							self:_slip(
								mine,
								humanoidRootPart.CFrame.LookVector,
								humanoidRootPart.CFrame.RightVector,
								char.seed,
								humanoidRootPart.Position
							)
						end
					end
				end
				table.insert(spears, mine.spear)
			end
		end
	end
	Rig.CommitSpears(spears)
	self:_ownerFrame(breakAt, self:_eggC(breakAt), p)

	local cc = self.cc
	local v5 = breakAt / 2.5
	local product = smooth(v5) * (1 - smooth((breakAt - Finale.Break) / 2))
	local v6 = if self.breakAt then math.exp(-(breakAt - self.breakAt) * 5) * 0.12 else 0
	local v7 = (breakAt - Finale.RevealAt) / 1.5
	local smoothed2 = smooth(v7)
	cc.Brightness = -0.06 * product + v6 - 0.03 * smoothed * (flag and 0 or 1) - 0.05 * smoothed2
	cc.Contrast = 0.1 * product + 0.06 + 0.08 * smoothed2
	cc.Saturation = 0.06 + 0.06 * alpha
	cc.TintColor = Color3.fromRGB(255, 248, 240):Lerp(Color3.fromRGB(255, 238, 222), alpha)

	local currentCamera = Workspace.CurrentCamera
	currentCamera.CameraType = Enum.CameraType.Scriptable
	local cframe2, fieldOfView = self:_shot(breakAt)
	if self.egg and not self.breakAt then
		self.camRP = self.camRP or RaycastParams.new()
		self.camRP.FilterType = Enum.RaycastFilterType.Include
		self.camRP.FilterDescendantsInstances = { self.shell or self.egg }
		local origin = cframe2.Position + cframe2.LookVector * 5
		local direction = cframe2.Position - origin
		local raycastResult = Workspace:Raycast(origin, direction, self.camRP)
		if raycastResult then
			cframe2 -= direction.Unit * ((cframe2.Position - raycastResult.Position).Magnitude + 0.6)
		end
	end
	if self.blendIn then
		local v8 = breakAt / 1.6
		local alpha2 = smoother(v8)
		cframe2 = self.cam0:Lerp(cframe2, alpha2)
		fieldOfView = lerp(self.fov0, fieldOfView, alpha2)
	end
	local v8 = 0
	if self.breakAt then v8 = math.exp(-(breakAt - self.breakAt) * 3.2) * 0.9 end
	if breakAt > 8 and breakAt < Finale.Silence then
		v8 = math.max(v8, 0.06 * smooth((breakAt - 8) / 1.5))
	end
	if v8 > 0.002 then
		cframe2 = cframe2
			* CFrame.new(math.noise(now * 21, 5) * v8, math.noise(now * 21, 6) * v8, 0)
			* CFrame.Angles(0, 0, math.noise(now * 17, 7) * v8 * 0.02)
	end
	currentCamera.CFrame = cframe2
	currentCamera.FieldOfView = fieldOfView
	local character = LocalPlayer.Character
	if character then
		for _, descendant in ipairs(character:GetDescendants()) do
			if
				(descendant:IsA("BasePart") or descendant:IsA("Decal"))
				and descendant.LocalTransparencyModifier > 0
				and not descendant:FindFirstAncestor("EquippedSpear")
			then
				descendant.LocalTransparencyModifier = 0
			end
		end
	end

	self:_blackFrame(breakAt)
end

function Finale2:_breakFrame(breakAt: number)
	local difference = breakAt - self.breakAt
	if self.flashBall then
		local v = difference / 0.4
		if v >= 1 then
			self.flashBall:Destroy()
			self.flashBall = nil
		else
			local x = lerp(8, 38, outCubic(v))

			self.flashBall.Size = Vector3.new(x, x, x)
			self.flashBall.Transparency = 0.3 + 0.7 * smooth(v)
		end
	end

	if self.ring then
		local v = difference / 0.8
		if v >= 1 then
			self.ring:Destroy()
			self.ring = nil
		else
			local lerped = lerp(6, 90, outCubic(v))

			self.ring.Size = Vector3.new(0.35, lerped, lerped)
			self.ring.Transparency = lerp(0.15, 1, smooth(v))
		end
	end
	if self.frags then
		local parts = {}
		local cframes = {}
		for _, frag in ipairs(self.frags) do
			if frag.part.Parent then
				if difference >= frag.life then
					frag.part:Destroy()
				else
					local position = frag.p0
						+ frag.v * difference
						+ Vector3.new(0, -60, 0) * (difference * difference * 0.5)
					parts[#parts + 1] = frag.part
					cframes[#cframes + 1] = CFrame.new(position)
						* CFrame.Angles(frag.spin.X * difference, frag.spin.Y * difference, frag.spin.Z * difference)
						* frag.r0
					local part = frag.part
					local v = (difference - (frag.life - 0.4)) / 0.4
					part.Transparency = smooth(v)
				end
			end
		end
		if #parts > 0 then
			pcall(function()
				Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
			end)
		end
	end

	self.coreLight.Brightness = math.exp(-difference * 3.5) * 5
	self.coreLight.Range = 80
end

function Finale2:Destroy()
	if self.dead then return end
	self.dead = true
	pcall(function() RunService:UnbindFromRenderStep("AdminFinale") end)
	for _, conn in ipairs(self.conns) do
		conn:Disconnect()
	end
	if self.fitConn then self.fitConn:Disconnect() end
	if self.rumble then self.rumble:Stop() end
	for _, v in ipairs(self.hidden or {}) do
		pcall(function() v.LocalTransparencyModifier = 0 end)
	end

	for i, eggPart in ipairs(self.eggParts or {}) do
		pcall(function() eggPart.CFrame = self.egg0[i] end)
	end
	for coreGuiType, enabled in pairs(self.core0 or {}) do
		pcall(function() StarterGui:SetCoreGuiEnabled(coreGuiType, enabled) end)
	end
	if self.cc then self.cc:Destroy() end
	if self.gui then self.gui:Destroy() end
	pcall(function() RunService:UnbindFromRenderStep("AdminFinaleLabels") end)
	for _, bb in ipairs(self.bbs or {}) do
		bb:Destroy()
	end
	if self.labelGui then self.labelGui:Destroy() end
	for _, reward in ipairs(self.rewards or {}) do
		if reward.vfx then pcall(function() reward.vfx:Destroy() end) end
	end
	if self.folder then self.folder:Destroy() end
	if self.raid then
		for _, char in pairs(self.raid.chars) do
			char.fall = nil
			char.relax = nil
		end
	end
end

return Finale2