local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local AdminEventConfig = require(Shared:WaitForChild("AdminEventConfig"))
local Rig = require(script.Parent:WaitForChild("Rig"))
local Formation = require(script.Parent:WaitForChild("Formation"))
local Shots = require(script.Parent:WaitForChild("Shots"))
local Cinema = require(script.Parent:WaitForChild("Cinema"))
local EventAudio = require(script.Parent:WaitForChild("EventAudio"))
local EventFx = require(script.Parent:WaitForChild("EventFx"))
local Throw = require(script.Parent:WaitForChild("Throw"))
local Barrage = require(script.Parent:WaitForChild("Barrage"))
local Shots2 = require(script.Parent:WaitForChild("Shots2"))
local Fx2 = require(script.Parent:WaitForChild("Fx2"))
local Raid = require(script.Parent:WaitForChild("Raid"))
local Dialogue = require(script.Parent:WaitForChild("Dialogue"))
local Finale = require(script.Parent:WaitForChild("Finale"))
local DesertAtmo = require(script.Parent:WaitForChild("DesertAtmo"))
local Soundtrack = require(script.Parent:WaitForChild("Soundtrack"))
local phaseSet = { Retrieve = true, Raid = true, Raided = true }
local MapConfig = require(Shared:WaitForChild("MapConfig"))
local CineHud = require(script.Parent.Parent:WaitForChild("ThrowModules"):WaitForChild("CineHud"))

local isStudio = RunService:IsStudio()
local T = AdminEventConfig.T
local Pace = AdminEventConfig.Pace
local LineCF = AdminEventConfig.LineCF

local rad = math.rad
local function fn(value: number?, value2: number?, value3: number?): CFrame
	return CFrame.Angles(rad(value or 0), rad(value2 or 0), rad(value3 or 0))
end
local smooth = Rig.smooth
local smoother = Rig.smoother
local lerp = Rig.lerp
local bump = Rig.bump
local clamp01 = Rig.clamp01

local Director = {
	Phase1Complete = Instance.new("BindableEvent"),
	Phase2Complete = Instance.new("BindableEvent"),
	Current = nil,
}
local function serverNow(): number
	return Workspace:GetServerTimeNow()
end
local function W(x: number, y: number, z: number): Vector3
	return LineCF:PointToWorldSpace(Vector3.new(x, y, z))
end

for _, key in ipairs({ "AdminEventCinema", "AdminEventPanel" }) do
	CineHud.KEEP[key] = true
end

local list = {
	Enum.CoreGuiType.PlayerList,
	Enum.CoreGuiType.Health,
	Enum.CoreGuiType.Backpack,
	Enum.CoreGuiType.Chat,
	Enum.CoreGuiType.EmotesMenu,
}

local class = {}
class.__index = class

function class.new(state, saved)
	local self = setmetatable({
		id = state.Id,
		state = state,
		alive = true,
		built = false,
		revealed = false,
		cues = {},
		lastT = nil,
		frame = 0,
		conns = {},
	}, class)
	self.folder = Instance.new("Folder")
	self.folder.Name = "AdminEventScene"
	self.folder.Parent = Workspace
	self.cinema = Cinema.new(AdminEventConfig)
	local v
	if state.Phase == "Prep" then
		v = math.max(0, (state.Fade or 0) + AdminEventConfig.Fade.Out - serverNow())
	else
		v = 0
	end
	self.cinema:Fade(1, v)

	if state.Phase == "Prep" then
		task.delay(v + 0.05, function()
			if self.alive and not self.revealed then
				self.titlePre, self.titleOn = true, true
				self.cinema:Title(true, AdminEventConfig.Title, AdminEventConfig.Kicker)
			end
		end)
	end
	self.cinema:SetBars(if saved then 0 else 1, 0)
	self.cinema:SetBars(1, if saved then 0.01 else AdminEventConfig.Bars.Slide)
	self:_suspend(saved)

	local success, result = pcall(DesertAtmo.new, self.folder)
	if success then
		self.desert = result
	else
		warn("[AdminEvent] desert:", result)
	end

	local success2, result2 = pcall(Soundtrack.new, AdminEventConfig, function() return self.state end, nil)
	if success2 then
		self.soundtrack = result2
	else
		warn("[AdminEvent] soundtrack:", result2)
	end

	task.spawn(function()
		local success, result = pcall(function() self:_build() end)
		if not success then warn("[AdminEvent] build failed:", result) end
		if self.alive then
			local adminEventReady = ReplicatedStorage:WaitForChild("Remotes"):FindFirstChild("AdminEventReady")
			if adminEventReady then adminEventReady:FireServer(self.id) end
		end
	end)
	return self
end

function class:_suspend(saved)
	local currentCamera = Workspace.CurrentCamera
	if saved then
		self.saved = saved
	else
		self.saved = { fov = currentCamera.FieldOfView, core = {} }
		for _, item in ipairs(list) do
			local success, result = pcall(function() return StarterGui:GetCoreGuiEnabled(item) end)
			if success then self.saved.core[item] = result end
		end
	end
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
	CineHud.HideAll()

	pcall(function()
		local playerScripts = LocalPlayer:FindFirstChildOfClass("PlayerScripts")
		local playerModule = playerScripts and playerScripts:FindFirstChild("PlayerModule")
		if playerModule then
			self.controls = require(playerModule):GetControls()
			self.controls:Disable()
		end
	end)
	pcall(function() LocalPlayer:WaitForChild("PlayerGui"):SetAttribute("AdminEventActive", true) end)
	self:_hideWorldUi()
	LocalPlayer:SetAttribute("CinemaWeather", 0.1)

	task.spawn(function()
		while self.alive do
			task.wait(0.75)
			if self.alive then
				CineHud.HideAll()
				for _, v in ipairs(self.saved.ui) do
					if v.Parent and v.Enabled then v.Enabled = false end
				end
			end
		end
	end)
end

function class:_hideWorldUi()
	local ui = self.saved.ui or {}
	self.saved.ui = ui
	local folder = self.folder
	local function consider(descendant)
		local effects = Workspace:FindFirstChild("Effects")
		if
			(descendant:IsA("BillboardGui") or descendant:IsA("SurfaceGui"))
			and descendant.Enabled
			and not descendant:IsDescendantOf(folder)
			and (not effects or not descendant:IsDescendantOf(effects))
			and descendant:GetAttribute("AdminEventHidden") == nil
		then
			descendant:SetAttribute("AdminEventHidden", true)
			descendant.Enabled = false
			table.insert(ui, descendant)
		end
	end
	for _, instance in ipairs({ Workspace, LocalPlayer:WaitForChild("PlayerGui") }) do
		for _, descendant in ipairs(instance:GetDescendants()) do
			consider(descendant)
		end
		table.insert(self.conns, instance.DescendantAdded:Connect(consider))
	end
end

local function showWorldUi(ui)
	for _, option in ipairs(ui or {}) do
		if option.Parent then option.Enabled = true end
		pcall(function() option:SetAttribute("AdminEventHidden", nil) end)
	end
end

function class:_restore()
	local currentCamera = Workspace.CurrentCamera
	pcall(function() RunService:UnbindFromRenderStep("AdminEventCinema") end)
	currentCamera.CameraType = Enum.CameraType.Custom
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then currentCamera.CameraSubject = humanoid end
	currentCamera.FieldOfView = self.saved.fov
	for coreGuiType, v in pairs(self.saved.core) do
		if v then pcall(function() StarterGui:SetCoreGuiEnabled(coreGuiType, true) end) end
	end
	CineHud.Show()
	LocalPlayer:SetAttribute("CinemaWeather", nil)
	showWorldUi(self.saved.ui)
	self.saved.ui = nil
	if self.controls then pcall(function() self.controls:Enable() end) end
	pcall(function() LocalPlayer.PlayerGui:SetAttribute("AdminEventActive", nil) end)
end

local function charReady(player, position: Vector3)
	local character = player.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if
		not (
			character
			and humanoidRootPart
			and character:FindFirstChild("Head")
			and character:FindFirstChildOfClass("Humanoid")
		)
	then
		return nil
	end
	if (humanoidRootPart.Position - position).Magnitude > 200 then return nil end
	local success, result = pcall(function() return player:HasAppearanceLoaded() end)
	if success and result == false then return nil end
	return character
end

function class:_ground(x: number, z: number)
	local vector = W(x, 0, z)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local filterDescendantsInstances = { self.folder }
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then table.insert(filterDescendantsInstances, player.Character) end
	end
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local raycastResult = Workspace:Raycast(vector + Vector3.new(0, 12, 0), -Vector3.new(0, 30, 0), raycastParams)
	return if raycastResult then raycastResult.Position else vector
end

function class:_build()
	local state = self.state
	local adminEventAssets = ReplicatedStorage:WaitForChild("AdminEventAssets", 10)
	while self.alive and serverNow() < (state.Fade or 0) + AdminEventConfig.Fade.Out + 0.15 do
		task.wait()
	end
	if not self.alive then return end
	local v = os.clock() + AdminEventConfig.Prep.Max - 1.5
	local position = LineCF.Position + AdminEventConfig.HoldOffset

	local list = {}
	for _, part in ipairs(state.Parts) do
		local src
		if part.s then
			local sims = adminEventAssets and adminEventAssets:FindFirstChild("Sims")
			src = sims and sims:FindFirstChild("Sim_" .. part.s)
		else
			local player = Players:GetPlayerByUserId(part.u)
			while player and self.alive and os.clock() < v do
				src = charReady(player, position)
				if src then
					break
				end
				task.wait(0.1)
			end
		end
		table.insert(list, { e = part, src = src, isLocal = part.u == LocalPlayer.UserId })
	end
	local list2 = {}
	for idx, item in ipairs(list) do
		if not self.alive then return end
		if item.src then
			local double, v2 = Rig.BuildDouble(item.src, self.folder)
			if double then
				table.insert(list2, { actor = double, entry = item.e, isLocal = item.isLocal, idx = idx })
			else
				warn("[AdminEvent] copy skipped:", item.e.n, v2)
			end
		end
		if idx % 3 == 0 then task.wait() end
	end

	local foundIndex
	for i, item in ipairs(list2) do
		if item.isLocal then foundIndex = i end
	end
	if foundIndex and foundIndex ~= 1 then
		local item, item2 = list2[1], list2[foundIndex]
		local idx, idx2 = item2.idx, item.idx
		item.idx = idx
		item2.idx = idx2
		list2[1] = item2
		list2[foundIndex] = item
	end

	local v2
	local player = Players:GetPlayerByUserId(AdminEventConfig.OwnerUserId)
	if player then v2 = charReady(player, position) end
	v2 = v2 or adminEventAssets and adminEventAssets:WaitForChild("OwnerTemplate", 4)
	v2 = v2 or LocalPlayer.Character
	self.owner = v2 and Rig.BuildDouble(v2, self.folder)
	if not self.owner then error("no owner clone") end
	local propSpear = adminEventAssets and adminEventAssets:WaitForChild("PropSpear", 4)
	if not propSpear then error("no prop spear") end
	self.proto = Rig.SpearProto(propSpear)
	if not self.alive then return end
	local owner = self.owner

	local maxHalfWidth = 1
	for _, item in ipairs(list2) do
		maxHalfWidth = math.max(maxHalfWidth, item.actor.halfWidth)
	end
	local form = Formation.Line(#list2, maxHalfWidth, AdminEventConfig.Line)
	self.form = form
	local random = Random.new(1234)
	self.hunters = {}
	for i, slot in ipairs(form.slots) do
		local item = list2[i]
		local position2 = self:_ground(slot.x, slot.z)
		local cframe = CFrame.lookAt(position2, position2 + LineCF.LookVector)
		local hunter = {
			actor = item.actor,
			slot = slot,
			ground = cframe,
			phase = random:NextNumber(0, 6.28),
			jit = random:NextNumber(0, 0.035),
			st = {},
			isLocal = item.isLocal,
			name = item.entry.n,
			idx = item.idx,
		}
		hunter.spear = Rig.NewSpear(self.proto, self.folder)
		table.insert(self.hunters, hunter)
	end
	self.ownerSpear = Rig.NewSpear(self.proto, self.folder)
	self.ownerSt = {}

	local tl = AdminEventConfig.Timeline(#self.hunters)
	self.tl = tl
	local list3 = {}
	for i = 1, #self.hunters do
		table.insert(list3, i)
	end
	local list4 = {}
	for i = 1, #tl.items do
		list4[i] = list3[i]
	end
	local foundIndex2
	for i, hunter in ipairs(self.hunters) do
		if hunter.isLocal then foundIndex2 = i end
	end
	if foundIndex2 and #tl.items > 0 and not table.find(list4, foundIndex2) then
		list4[#tl.items] = foundIndex2
	end

	self.pairs = {}
	self.ctxs = {}
	local ownerEntry = AdminEventConfig.Line.OwnerEntry
	for i, item in ipairs(tl.items) do
		local h = self.hunters[list4[i]]
		local actor = h.actor

		local v3 = 0.86 * (owner.armLen + actor.armLen) + 0.35
		local groundPosition = h.ground.Position
		local position2 = self:_ground(h.slot.x, h.slot.z - v3)
		local cframe = CFrame.lookAt(position2, Vector3.new(groundPosition.X, position2.Y, groundPosition.Z))
		local ho = Rig.Handover(owner, actor, self.proto, item.tr, cframe, h.ground)
		h.ho = ho
		h.showFrom = if i == 1 then -math.huge else item.start
		h.item = item
		local pair = {
			hunter = actor, h = h, k = i, item = item, ho = ho, og = cframe, hg = h.ground, isLocal = h.isLocal,
			px = h.slot.x, pz = h.slot.z, ox = h.slot.x, oz = h.slot.z - v3,
		}
		pair.center = LineCF:PointToObjectSpace(ho.center)
		function pair.spearAt(p): Vector3?
			local spearCF = ho:SpearCF(p)
			if not spearCF then return nil end
			return LineCF:PointToObjectSpace(spearCF.Position + spearCF.UpVector * ((ho.oL + ho.hR) / 2))
		end
		h.plan = Rig.NewPlan(actor, h.ground)
		h.P = pair
		pair.variant = item.variant
		local plan

		if item.kind == "full" then
			if i == 1 then
				local entryDist = Pace.EntryDist
				local position3 = position2 - LineCF.RightVector * entryDist
				plan = Rig.NewPlan(owner, CFrame.lookAt(position3, position3 + LineCF.RightVector))
				local walkStart = item.arrive - entryDist / Pace.EntrySpeed
				self.walkStart = walkStart
				plan:Walk(position2, walkStart, item.arrive, "Right")
			else
				local plan2 = self.ctxs[#self.ctxs].plan
				local pos = plan2.last.pos
				plan = Rig.NewPlan(owner, CFrame.lookAt(pos, pos + plan2.last.fwd))
				plan:Turn(Rig.flat(position2 - pos), item.walkStart, 0.4)
				plan:Walk(position2, item.walkStart + 0.42, item.arrive, "Right")
				pair.drawAt = item.walkStart + 0.4
			end
			plan:Turn(cframe.LookVector, item.arrive + 0.03, Pace.Turn)
		else
			plan = Rig.NewPlan(owner, cframe)
		end
		local variant = item.variant
		if variant == "push" or variant == "tap" or variant == "adjust" then
			pair.stepIn = math.clamp(v3 - (owner.armLen + 0.95), 0, 0.6)
			plan:StepBack(-pair.stepIn, item.tr + 0.95, 0.45)
		else
			plan:StepBack(0.4, ho.m.Release + 0.12, 0.55)
		end
		table.insert(self.ctxs, { t0 = item.start, plan = plan, ho = ho, spear = h.spear, P = pair })
		table.insert(self.pairs, pair)
	end

	self.ownerFrontX = if #self.hunters > 0 then form.xMax + math.max(2.6, form.spacing * 0.6) else 0
	self.ownerFrontZ = if #self.hunters > 0 then -1.8 else -3
	local position2 = self:_ground(self.ownerFrontX, self.ownerFrontZ)
	self.ownerFront = CFrame.lookAt(position2, position2 + LineCF.LookVector)
	if #self.ctxs == 0 then
		local position3 = position2 - LineCF.RightVector * ownerEntry
		local plan = Rig.NewPlan(owner, CFrame.lookAt(position3, position3 + LineCF.RightVector))
		local walkStart = tl.Hero - 0.3 - ownerEntry / Pace.EntrySpeed
		self.walkStart = walkStart
		plan:Walk(position2, walkStart, tl.Hero - 0.3, "Right")
		table.insert(self.ctxs, { t0 = -math.huge, plan = plan })
	end

	local list5 = {}
	local function add(name, t0, t1, fn2, p)
		table.insert(list5, { name = name, t0 = t0, t1 = t1, fn = fn2, P = p })
	end
	add("A", -10, T.OwnerEnter, Shots.A)
	add("B", T.OwnerEnter, if #tl.items > 0 then tl.items[1].start else tl.Hero, Shots.B)

	local beat = AdminEventConfig.Music.Beat
	local list6 = { "MS", "CU", "REV", "LOW" }
	local v3 = 0
	for i, pair in ipairs(self.pairs) do
		local item = pair.item
		if item.kind == "full" then
			local variant = item.variant
			local difference = item.tr - beat
			if i > 1 then
				local min = math.min(item.arrive + 0.2, difference - 0.6)
				add("WALK" .. i, item.start, min, Shots.WALK, pair)
				if variant == "inspect" then
					add("INS" .. i, min, difference, Shots.INSPECT, pair)
				else
					add("TS" .. i, min, difference, Shots.TS, pair)
				end
			else
				add("TS" .. i, item.start, difference, Shots.TS, pair)
			end
			add("CU" .. i, difference, item.tr + beat, Shots.CU, pair)
			if variant == "push" or variant == "tap" or variant == "adjust" then
				add("GEST" .. i, item.tr + beat, item.stop, Shots.GEST, pair)
			else
				add(
					(pair.isLocal and "REV" or "LOW") .. i,
					item.tr + beat,
					item.stop,
					if pair.isLocal then Shots.REV else Shots.LOW,
					pair
				)
			end
		elseif pair.isLocal then
			local min = math.min(item.tr + 0.4, item.stop - 0.6)
			add("CU" .. i, item.start, min, Shots.CU, pair)
			add("REV" .. i, min, item.stop, Shots.REV, pair)
		else
			v3 = v3 % #list6 + 1
			local item2 = list6[v3]
			add(item2 .. i, item.start, item.stop, Shots[item2], pair)
		end
	end
	add("F", tl.Hero, math.huge, Shots.F)
	self.shots = Shots.new({
		S = LineCF, form = form, T = T, tl = tl, owner = owner, ownerFrontZ = self.ownerFrontZ, ownerFrontX = self.ownerFrontX, list = list5,
		ownerAt = function(p): (Vector3, Vector3)
			local ctx = self:_ownerCtx(p)
			local root, v = ctx.plan:Root(p)
			return LineCF:PointToObjectSpace(root), LineCF:VectorToObjectSpace(v)
		end,
		visFrac = function() return self.cinema:VisFrac() end,
	})
	local currentCamera = Workspace.CurrentCamera
	self.cc = Instance.new("ColorCorrectionEffect")
	self.cc.Name = "AdminEventGrade"
	self.cc.Contrast = 0.07
	self.cc.Saturation = 0.05
	self.cc.TintColor = Color3.fromRGB(255, 249, 240)
	self.cc.Parent = currentCamera
	self.dof = Instance.new("DepthOfFieldEffect")
	self.dof.Name = "AdminEventDof"
	self.dof.Enabled = false
	self.dof.FarIntensity = 0.45
	self.dof.NearIntensity = 0
	self.dof.InFocusRadius = 1.4
	self.dof.Parent = currentCamera

	self.audio = EventAudio.new(AdminEventConfig, self.folder)
	if self.soundtrack then
		pcall(function() self.soundtrack:SetSfxGroup(self.audio.sfxGroup) end)
	end
	if not self.revealed then self.audio:Play("OpenWhoosh") end
	self.fx = EventFx.new(self.folder)
	self:_schedule()
	local success, result = pcall(function() self:_buildP2() end)
	if not success then
		warn("[AdminEvent] phase 2 build failed:", result)
		self.p2 = nil
	end
	self.audio:Preload(math.max(0.5, v - os.clock()))

	for _, hunter in ipairs(self.hunters) do
		self:_hunter(hunter, -1)
		hunter.actor:Show()
	end
	self:_owner(-1)
	owner:Show()
	self.built = true
	RunService:BindToRenderStep("AdminEventCinema", Enum.RenderPriority.Camera.Value + 60, function()
		if not isStudio then
			self:_frame()
			return
		end
		local startTime = os.clock()
		self:_frame()

		self.costSum = (self.costSum or 0) + (os.clock() - startTime)
		self.costN = (self.costN or 0) + 1
		if self.costN >= 60 then
			LocalPlayer:SetAttribute("AdminEventFrameMs", math.floor(self.costSum / self.costN * 10000) / 10)
			self.costSum, self.costN = 0, 0
		end
	end)
end

function class:_buildP2()
	local state = self.state
	if not AdminEventConfig.AutoPhase2 or type(state.Embeds) ~= "table" or not (#state.Embeds >= 1) then
		return
	end
	local p2 = AdminEventConfig.P2
	local len = #state.Parts
	local tl2 = AdminEventConfig.Phase2(AdminEventConfig.Timeline(len), len)
	local adminEventEgg = Workspace:FindFirstChild("AdminEventEgg") or Workspace:WaitForChild("AdminEventEgg", 6)
	local list = {}
	for i, embed in ipairs(state.Embeds) do
		list[i] = {
			tip = Vector3.new(embed[1], embed[2], embed[3]), dir = Vector3.new(embed[4], embed[5], embed[6]).Unit,
			normal = Vector3.new(embed[7], embed[8], embed[9]).Unit, hit = Vector3.new(embed[10], embed[11], embed[12]),
		}
	end
	local clone = self.proto.template:Clone()
	clone:ScaleTo(p2.FlightSpearScale)
	local fproto = Rig.SpearProto(clone)

	local midpoint = (self.form.xMin + math.max(self.form.xMax, self.ownerFrontX + 1.4)) / 2
	local throwers = {}
	for _, hunter in ipairs(self.hunters) do
		if hunter.idx and list[hunter.idx] then
			table.insert(throwers, {
				actor = hunter.actor, ground = hunter.ground, spear = hunter.spear, k = hunter.idx, isLocal = hunter.isLocal,
				st = {},
				opts = { phase = hunter.phase, pitch = 22, jit = hunter.jit },
			})
		end
	end
	table.insert(throwers, {
		actor = self.owner, ground = self.ownerFront, spear = self.ownerSpear, k = len + 1, owner = true, st = {},
		opts = {
			phase = 0.4,
			pitch = 56,
			jit = 0,
			owner = true,
			armedOpts = { high = 0.6, leftDown = true },
			lookLine = W(midpoint - 2, 4.5, 0),
		},
	})
	local fx2 = Fx2.new(self.folder)
	pcall(function() fx2:EggLook(adminEventEgg, tl2.R + 5, tl2.FinalHit) end)
	local starts = {}
	for _, thrower in ipairs(throwers) do
		local result = Throw.ReleaseFrame(thrower.actor, thrower.ground, self.proto)
		thrower.start = result.Position + result.UpVector * self.proto.len
		thrower.dir0 = result.UpVector
		table.insert(starts, thrower.start)
	end
	local list2 = {}
	for i in ipairs(throwers) do
		list2[i] = i
	end
	table.sort(list2, function(a, b) return throwers[a].start.X < throwers[b].start.X end)
	local len2 = #throwers
	for rank, item in ipairs(list2) do
		local thrower = throwers[item]
		local embed = list[thrower.k]
		thrower.rank = rank
		thrower.arrive = tl2.Arrivals[thrower.k] or tl2.FinalHit
		thrower.embed = embed

		local dot = math.max(0, (embed.tip - embed.hit):Dot(embed.dir))
		local tip = embed.tip - embed.dir * dot
		thrower.path = Barrage.Build({
			start = thrower.start, dir0 = thrower.dir0, tip = tip, dirEnd = embed.dir, duration = thrower.arrive - tl2.R,
			laneX = (rank - (len2 + 1) / 2) * p2.Spread, cruise = p2.Cruise + ((rank - 1) % 3 - 1) * p2.CruiseStep,
		})
		thrower.fspear = Rig.NewSpear(fproto, self.folder)

		fx2:Flight(thrower.fspear, tl2.R, thrower.arrive + 0.12)
		fx2:Charge(thrower.spear, tl2.Charge, tl2.R)
		fx2:Impact(
			thrower.arrive,
			adminEventEgg,
			thrower.fspear.model,
			embed.hit,
			embed.normal,
			thrower.k,
			if thrower.owner then 2 else 1,
			len2 > 9
		)
		local path, arrive = thrower.path, thrower.arrive
		function thrower.sample(time)
			if time >= arrive then
				local difference = time - arrive
				local v
				if difference < 0.07 then
					v = 0.55 * (1 - (1 - difference / 0.07) ^ 3)
				elseif difference < 0.32 then
					v = 0.55 + 0.45 * smoother((difference - 0.07) / 0.25)
				else
					v = 1
				end
				return tip + embed.dir * (dot * v), embed.dir
			end
			local sample, v = path:Sample(time - tl2.R)
			return sample, v
		end
	end
	local dirs = {}
	for i, thrower in ipairs(throwers) do
		dirs[i] = thrower.dir0
	end
	fx2:Release(tl2.R, starts, dirs, self:_ground(midpoint, -1.5))

	local focal, thrower = len2, throwers[len2]
	for i, thrower2 in ipairs(throwers) do
		if thrower2.isLocal then
			focal = i
			thrower = thrower2
		end
	end
	local neighbour = len2
	for _, item in ipairs(list2) do
		if math.abs(throwers[item].rank - thrower.rank) == 1 and item ~= focal then
			neighbour = item
			break
		end
	end

	if neighbour == focal then neighbour = if focal == len2 then 1 else len2 end
	local spears = {}
	for i, thrower2 in ipairs(throwers) do
		spears[i] = { sample = thrower2.sample, len = fproto.len }
	end
	local actor = thrower.actor
	local focalX = if thrower.owner then self.ownerFrontX else LineCF:PointToObjectSpace(thrower.ground.Position).X
	local v

	if adminEventEgg then
		local _, size = adminEventEgg:GetBoundingBox()
		local pivot = adminEventEgg:GetPivot()
		local vector3 = Vector3.new(pivot.LookVector.X, 0, pivot.LookVector.Z)
		local unit = vector3.Unit
		v = {
			center = pivot.Position + Vector3.yAxis * (size.Y * 0.47),
			fwd = unit,
			right = unit:Cross(Vector3.yAxis).Unit,
			size = size,
		}
	else
		local z = MapConfig.DistanceToZ(p2.EggDistance)
		v = {
			center = Vector3.new(0, MapConfig.GroundY(z) + 33, z),
			fwd = Vector3.zAxis,
			right = Vector3.xAxis,
			size = Vector3.new(44, 70, 45),
		}
	end
	local impulses = { { t = tl2.R, amp = 0.45, dur = 0.3 } }
	for _, thrower2 in ipairs(throwers) do
		table.insert(impulses, if thrower2.owner then { t = thrower2.arrive, amp = 1.3, dur = 0.6 } else {
			t = thrower2.arrive,
			amp = 0.34,
			dur = 0.26,
		})
	end
	local chestY = 0
	for _, hunter in ipairs(self.hunters) do
		chestY = math.max(chestY, hunter.actor.chestY)
	end
	if chestY == 0 then chestY = self.owner.chestY end
	local shots2 = Shots2.new({
		S = LineCF, form = self.form, ownerX = self.ownerFrontX, ownerZ = self.ownerFrontZ, ownerHeight = self.owner.height,
		chestY = chestY, focalX = focalX, focalShoulderY = actor.shoulderY, tl2 = tl2, spears = spears, focal = focal, neighbour = neighbour,
		egg = v, ownerHit = list[len + 1].hit, impulses = impulses,
		visFrac = function() return self.cinema:VisFrac() end,
	})
	self.p2 = {
		tl2 = tl2,
		throwers = throwers,
		fproto = fproto,
		fx2 = fx2,
		shots = shots2,
		egg = adminEventEgg,
		eggInfo = v,
	}

	local position = self.ownerFront.Position + Vector3.new(0, 4, 0)
	self:_cue(tl2.Signal + 0.12, "SpearHandle", position, 0.9)
	self:_cue(tl2.Point + 0.05, "SpearHandle", position, 0.8)
	self:_cue(tl2.Signal + 0.4, "Cloth", nil, 0.55)
	self:_cue(tl2.Stance + 0.32, "ArmedStance", nil, 0.6)
	self:_cue(tl2.Drive, "Charge", nil, 1)
	self:_cue(tl2.R, "Release", nil, 1)
	self:_cue(tl2.R + 1.35, "Flight", nil, 0.72)
	self:_cue(tl2.R + 5.3, "Flight", nil, 0.6)
	local flag = len2 > 6
	for _, thrower2 in ipairs(throwers) do
		if thrower2.owner then
			if #(AdminEventConfig.Sfx.FinalImpact.Ids or {}) > 0 then
				self:_cue(thrower2.arrive, "FinalImpact", nil, 1)
			else
				self:_cue(thrower2.arrive, "ImpactB", nil, 1.15)
			end
			self:_cue(thrower2.arrive + 0.08, "Crack", nil, 0.8)
		else
			self:_cue(thrower2.arrive, thrower2.k % 2 == 1 and "ImpactA" or "ImpactB", nil, if flag then 0.6 else 0.85)
			if thrower2.k % 2 == 1 or len2 <= 4 then
				self:_cue(thrower2.arrive + 0.05, "Crack", nil, if flag then 0.45 else 0.65)
			end
		end
	end
	table.sort(self.cues, function(a, b) return a.t < b.t end)
end

function class:_p2Actors(lastT: number)
	local p2 = self.p2
	local tl2 = p2.tl2
	for _, thrower in ipairs(p2.throwers) do
		local st = thrower.st
		local cf = Throw.Pose(thrower.actor, thrower.ground, self.proto, lastT, tl2, thrower.opts, st)
		if not thrower.owner and st.pose then
			local position = self.ownerFront.Position + Vector3.yAxis * (self.owner.headY + 0.8)
			local sum = tl2.Signal + 0.2 + (thrower.rank or 1) * 0.06
			local alpha = smooth((lastT - sum) / 0.35) * (1 - smooth((lastT - (tl2.Stance - 0.15)) / 0.35))
			if alpha > 0.01 then
				st.look = if st.look then st.look:Lerp(position, alpha) else position
				st.lookW = math.max(st.lookW or 0, 0.8 * alpha)
				Rig.AddPose(
					st.pose,
					"Neck",
					fn(-9 * bump(lastT - (tl2.Point + 0.05 + (thrower.rank or 1) * 0.05), 0.5), 0, 0)
				)
				Rig.AddPose(st.pose, "Waist", fn(3 * alpha, 0, 0))
			end
		end
		Rig.Apply(thrower.actor, st)
		if cf then
			thrower.spear.cf = cf
			thrower.spear:SetVisible(true)
		else
			thrower.spear:SetVisible(false)
		end
		if tl2.R <= lastT then
			local sample, vector = thrower.sample(lastT)
			if thrower.arrive <= lastT then
				local difference = lastT - thrower.arrive
				if difference < 0.7 then
					local product = math.exp(-difference * 7) * (thrower.owner and 0.07 or 0.05)
					local cross = vector:Cross(Vector3.yAxis)
					local unit = if cross.Magnitude > 0.001 then cross.Unit else Vector3.xAxis
					vector = (
						vector
						+ unit * (product * math.sin(difference * 46))
						+ Vector3.yAxis * (product * math.cos(difference * 39))
					).Unit
				end
			end
			local cross = Vector3.yAxis:Cross(vector)
			thrower.fspear.cf = Rig.SpearFrame(
				sample,
				p2.fproto.len,
				vector,
				if cross.Magnitude > 0.001 then cross else Vector3.xAxis
			)
			thrower.fspear:SetVisible(true)
		else
			thrower.fspear:SetVisible(false)
		end
	end
end

function class:_cue(p: number, name: string, pos: Vector3?, vol: number?, pitch: number?)
	local entry = AdminEventConfig.Sfx[name]
	table.insert(self.cues, { t = p - (entry and entry.Onset or 0), name = name, pos = pos, vol = vol, pitch = pitch })
end

function class:_schedule()
	local tl = self.tl

	for i, ctx in ipairs(self.ctxs) do
		local v = if i == 1 then self.walkStart or 0 else ctx.t0
		local v2 = if self.ctxs[i + 1] then self.ctxs[i + 1].t0 else tl.Hero
		for _, land in ipairs(ctx.plan.lands) do
			if v <= land.t and v2 > land.t then
				local clamped = math.clamp(land.lift / 0.3, 0.45, 1)
				self:_cue(land.t, "Step", land.pos, clamped, 0.96 + 0.08 * (land.t * 7.3 % 1))
			end
		end
	end
	for _, pair in ipairs(self.pairs) do
		local m = pair.ho.m
		local isLocal = pair.isLocal
		local position = pair.hg.Position + Vector3.new(0, 2.5, 0)
		local position2 = pair.og.Position + Vector3.new(0, 2.5, 0)
		if pair.item.kind == "full" then
			self:_cue(m.Offer + 0.3, "SpearHandle", position2, 0.85)
		end
		self:_cue(m.Reach - 0.05, "Cloth", position, 0.8)
		self:_cue(m.Transfer, "Handoff", position, if isLocal then 1 else 0.85)
		self:_cue(m.Transfer, "Resonance", nil, if isLocal then 1 else 0.7, if isLocal then 1 else 1.03)
		self:_cue(m.Draw + 0.15, "SpearHandle", position, 0.7)
		self:_cue(m.DrawEnd, "SpearGround", pair.hg.Position, 0.85)

		local variant, tr = pair.variant, pair.item.tr
		if pair.drawAt then
			self:_cue(pair.drawAt + 0.3, "Cloth", position2, 0.55)
			self:_cue(pair.drawAt + 0.38, "SpearHandle", position2, 0.6, 1.04)
		end
		if variant == "push" then
			local v = tr + 1.62
			self:_cue(v, "Cloth", position, 1, 0.95)
			self:_cue(v + 0.05, "SpearHandle", position, 0.45, 1.06)
			self:_cue(v + 0.33, "Step", pair.hg.Position, 0.75, 0.97)
			self:_cue(v + 1.14, "Step", pair.hg.Position, 0.55, 1.02)
		elseif variant == "tap" then
			self:_cue(tr + 1.57, "Cloth", position, 0.7, 1.05)
			self:_cue(tr + 1.85, "Cloth", position, 0.55, 1.1)
		elseif variant == "adjust" then
			self:_cue(tr + 1.5, "SpearHandle", position, 0.8, 1.04)
			self:_cue(tr + 1.62, "Cloth", position, 0.45)
			self:_cue(tr + 1.92, "SpearGround", pair.hg.Position, 0.5, 1.08)
		elseif variant == "inspect" then
			self:_cue(pair.ho.m.Offer - 0.5, "Cloth", position2, 0.5, 0.95)
		end
		local ho, h = pair.ho, pair.h
		self.fx:Resonance(m.Transfer, function(p)
			return ho:SpearCF(p) or Rig.HoldFrame(h.actor, h.ground, self.proto)
		end, ho.hR, self.proto.headD, if isLocal then 1 else 0.8)
	end

	self:_cue(tl.Ready + Rig.STOMP + 0.02, "ArmedStance", nil, 1)
	self:_cue(tl.Ready + 0.3, "SpearHandle", self.ownerFront.Position + Vector3.new(0, 3, 0), 0.8)
	table.sort(self.cues, function(a, b) return a.t < b.t end)
	local list = {}
	for _, hunter in ipairs(self.hunters) do
		local spear = hunter.spear
		table.insert(list, {
			delay = hunter.jit + Rig.STOMP + 0.06 + math.abs(hunter.slot.x) * 0.006, f = function()
				return spear.cf
			end,
			headD = self.proto.headD, glint = true,
			feet = hunter.ground.Position - hunter.ground.LookVector * 0.5,
		})
	end
	local ownerSpear = self.ownerSpear
	table.insert(list, {
		delay = 0.5900000000000001,
		f = function() return ownerSpear.cf end,
		headD = self.proto.headD,
		glint = true,
		feet = self.ownerFront.Position,
	})
	self.fx:StanceWave(tl.Ready, list)
end

function class:_fireCues(lastT: number)
	local lastT2 = self.lastT
	self.lastT = lastT
	if not lastT2 or lastT2 >= lastT then return end
	for _, cue in ipairs(self.cues) do
		if lastT2 < cue.t and cue.t <= lastT and lastT - cue.t < 0.6 then
			self.audio:Play(cue.name, cue.pos, cue.vol, cue.pitch)
		end
	end
end

function class:_ownerCtx(p: number)
	local ctx = self.ctxs[1]
	for _, ctx2 in ipairs(self.ctxs) do
		if ctx2.t0 <= p then ctx = ctx2 end
	end
	return ctx
end

local list2 = { math.rad(-8), math.rad(30), math.rad(7) }

local function backFrame(cframe: CFrame, count: number)
	local product = cframe * Vector3.new(count * 0.2 + -0.2, -1.25, count * 0.05 + 0.72)
	local worldVector = cframe:VectorToWorldSpace(Vector3.new(0.12, 1, 0.16).Unit)
	return Rig.SpearFrame(product, 0, worldVector, cframe.LookVector), 2.35
end

function class:_hunterGround(data, radius: number)
	local hg = data.hg
	if data.variant ~= "push" then return hg, 0 end
	local difference = radius - (data.item.tr + 1.62)
	if difference <= 0 then return hg, 0 end
	local z
	if difference < 0.78 then
		z = 0.5 * (1 - (1 - clamp01(difference / 0.32)) ^ 3)
	else
		z = 0.5 * (1 - smoother((difference - 0.78) / 0.42))
	end
	return hg * CFrame.new(0, 0, z), z / 0.5
end

function class:_pushFoot(data, p: number)
	local hg, hunter = data.hg, data.hunter
	local hipWidth = hunter.hipWidth
	local product = hg * Vector3.new(hipWidth, 0, 0)
	local product2 = hg * Vector3.new(hipWidth * 1.15, 0, 0.8)
	local v = data.item.tr + 1.62
	local clamp01_2 = clamp01((p - v - 0.03) / 0.3)
	local clamp01_3 = clamp01((p - v - 0.82) / 0.32)
	return product:Lerp(product2, smoother(clamp01_2)):Lerp(product, smoother(clamp01_3))
		+ Vector3.yAxis * (math.sin(math.pi * clamp01_2) * 0.16 + math.sin(math.pi * clamp01_3) * 0.12)
end

function class:_hunterShoulder(data, p: number)
	local hunterGround = self:_hunterGround(data, p)
	local hunter = data.hunter
	return hunterGround * Vector3.new(hunter.shoulderHalf * 0.85, hunter.shoulderY + 0.1, -0.3)
end

function class:_hunterSpear(data, p: number)
	local ho = data.ho
	local v = ho:SpearCF(p)
	local hunterGround, v2 = self:_hunterGround(data, p)
	if not v then
		if p < ho.m.DrawEnd then return nil end
		v = Rig.HoldFrame(data.hunter, hunterGround, self.proto)
		if v2 > 0 then v += Vector3.yAxis * (0.14 * v2) end
	end
	if data.variant == "adjust" then
		local m = ho.m
		local product = smooth((p - m.Draw) / (m.DrawEnd - m.Draw)) * (1 - smoother((p - (data.item.tr + 1.5)) / 0.42))
		if product > 0.001 then
			v *= CFrame.Angles(list2[1] * product, list2[2] * product, list2[3] * product)
		end
	end
	return v
end

function class:_gestOwner(data, p: number, ownerSt, pose, cframe: CFrame)
	local variant = data and data.variant
	if not variant then return end
	local owner = self.owner
	local tr = data.item.tr
	local rightVector = cframe.RightVector
	local hunterGround = self:_hunterGround(data, p)
	local look = hunterGround.Position + Vector3.yAxis * data.hunter.headY
	if variant == "inspect" then
		local sum = data.item.arrive + Pace.Turn
		local offer = data.ho.m.Offer
		local wL = smooth((p - sum + 0.1) / 0.35) * (1 - smooth((p - offer + 0.15) / 0.4))
		if wL > 0.001 then
			local hL = cframe * Vector3.new(-0.12, owner.hipY + 0.15, 0.5)
			local poleL = -rightVector * 0.9 + Vector3.new(0, 0.1, 0)
			ownerSt.hL = hL
			ownerSt.poleL = poleL
			ownerSt.wL = wL
			local alpha = smoother((p - sum) / math.max(0.6, offer - sum - 0.45))
			local position = data.hg.Position
			ownerSt.look, ownerSt.lookW = position:Lerp(position + Vector3.yAxis * data.hunter.headY, alpha), 0.95
			Rig.AddPose(pose, "Neck", fn(0, 0, 7 * wL * (1 - 0.6 * alpha)))
			Rig.AddPose(pose, "Waist", fn(-3 * wL, 0, 0))
		end
		Rig.AddPose(pose, "Neck", fn(-11 * bump(p - (offer - 0.55), 0.5), 0, 0))
		return
	end
	if p < tr + 0.9 or p > data.item.stop + 0.2 then return end
	if variant == "push" then
		local v = tr + 1.62
		local wL = smooth((p - (tr + 1.25)) / 0.3) * (1 - smooth((p - (v + 0.12)) / 0.36))
		if wL > 0.001 then
			local result = bump(p - (tr + 1.3), 0.36)
			ownerSt.hL = self:_hunterShoulder(data, p)
				- data.hg.LookVector * (0.12 * smooth((p - v + 0.06) / 0.1))
				- cframe.LookVector * (0.35 * result)
				+ Vector3.new(0, 0.05, 0)
			local poleL = -rightVector * 0.7 - Vector3.new(0, 0.8, 0)
			ownerSt.wL = wL
			ownerSt.poleL = poleL
			Rig.AddPose(pose, "LeftShoulder", fn(-14 * result, 0, 0))
		end
		Rig.AddPose(pose, "Waist", fn(-8 * bump(p - (v - 0.08), 0.5), 6 * bump(p - (v - 0.1), 0.6), 0))
		Rig.AddPose(pose, "Waist", fn(math.sin((p - v) * 22) * 1.6 * bump(p - v - 0.15, 0.7), 0, 0))
		ownerSt.look = look
		ownerSt.lookW = 0.9
	elseif variant == "tap" then
		local v = tr + 1.55
		local wL = smooth((p - (tr + 1.25)) / 0.3) * (1 - smooth((p - (tr + 1.95)) / 0.28))
		if wL > 0.001 then
			local remaining = 1 - smooth((p - (tr + 1.25)) / 0.3)
			ownerSt.hL = self:_hunterShoulder(data, p)
				+ Vector3.yAxis
					* (0.25 * remaining + 0.17 * bump(p - v - 0.02, 0.27) + 0.2 * smooth((p - (tr + 1.95)) / 0.28))
			local poleL = -rightVector * 0.8 - Vector3.new(0, 0.5, 0)
			ownerSt.wL = wL
			ownerSt.poleL = poleL
			Rig.AddPose(pose, "Waist", fn(-3 * wL, 0, 0))
		end
		Rig.AddPose(pose, "Neck", fn(-7 * bump(p - (tr + 2), 0.45), 0, 0))
		ownerSt.look = look
		ownerSt.lookW = 0.9
	elseif variant == "adjust" then
		local hunterSpear = self:_hunterSpear(data, p)
		local wL = smooth((p - (tr + 1.25)) / 0.28) * (1 - smooth((p - (tr + 1.95)) / 0.28))
		if wL > 0.001 and hunterSpear then
			local hL = Rig.ShaftPoint(hunterSpear, data.ho.holdD + 0.8)
			local poleL = -rightVector * 0.8 - Vector3.new(0, 0.6, 0)
			ownerSt.hL = hL
			ownerSt.poleL = poleL
			ownerSt.wL = wL
			Rig.AddPose(pose, "Waist", fn(-4 * wL, 0, 0))
		end
		ownerSt.look = if p < tr + 1.95 and hunterSpear then Rig.ShaftPoint(hunterSpear, data.ho.holdD + 1.2) else look
		ownerSt.lookW = 0.85
		Rig.AddPose(pose, "Neck", fn(-9 * bump(p - (tr + 1.98), 0.5), 0, 0))
	end
end

function class:_owner(p: number)
	local owner = self.owner
	local ownerSt = self.ownerSt
	local tl = self.tl
	if tl.Hero <= p then
		Rig.Armed(owner, self.ownerFront, self.proto, p, tl.Ready + 0.14, 0.4, math.rad(56), ownerSt, {
			high = 0.6,
			leftDown = true,
		})
		self.ownerSpear.cf = ownerSt.spear
		self.ownerSpear:SetVisible(true)
		Rig.Apply(owner, ownerSt)
		self.ownerHead = owner.cf.Head.Position
		return
	end
	self.ownerSpear:SetVisible(false)
	local ctx = self:_ownerCtx(p)
	local plan = ctx.plan
	local p2 = ctx.P
	local position, v = plan:Root(p)
	local result = plan:Drop(p, 0.2)
	local cframe = CFrame.lookAt(position, position + v)
	ownerSt.root = cframe * CFrame.new(0, owner.standOffset - result, 0)
	local pose = Rig.Commander(p)
	local result2 = Rig.WalkPose(pose, owner, plan, p, position, v, true)
	ownerSt.fL, ownerSt.fwdL = plan:Foot("Left", p)
	ownerSt.fR, ownerSt.fwdR = plan:Foot("Right", p)
	ownerSt.hR, ownerSt.wR, ownerSt.hL, ownerSt.wL = nil, 0, nil, 0
	local ho = ctx.ho
	local spearCF = ho and ho:SpearCF(p)
	local rightVector = cframe.RightVector
	if ho and ho.m.Offer <= p then
		ownerSt.hR, ownerSt.wR, ownerSt.hL, ownerSt.wL = ho:OwnerHands(p, spearCF or ho.push)

		ownerSt.poleR = -Vector3.new(0, 0.9, 0) + rightVector * 0.28 - v * 0.4
		ownerSt.poleL = -Vector3.new(0, 0.9, 0) - rightVector * 0.28 - v * 0.4

		local product = smooth((p - ho.m.Offer) / 0.9) * (1 - smooth((p - ho.m.Release) / 0.5))
		Rig.AddPose(pose, "Waist", fn(-6 * product - 6 * bump(p - ho.m.Push, 0.7), 0, 0))
		Rig.AddPose(pose, "Neck", fn(-12 * bump(p - ho.m.Release - 0.05, 0.6), 0, 0))
	elseif ctx.spear then
		local cf, v2 = Rig.CarryFrame(owner, ownerSt.root, self.proto, result2 * 3)
		local drawAt = p2 and p2.drawAt
		if drawAt and p < drawAt + 1 then
			local upperTorso = owner.cf.UpperTorso
			local product = upperTorso * Vector3.new(-0.2, -1.25, 0.72)
			local worldVector = upperTorso:VectorToWorldSpace(Vector3.new(0.12, 1, 0.16).Unit)
			local spearFrame = Rig.SpearFrame(product, 0, worldVector, upperTorso.LookVector)
			local v3 = 2.35

			if p < drawAt + 0.38 then
				ownerSt.hR, ownerSt.wR = Rig.ShaftPoint(spearFrame, v3), smooth((p - drawAt) / 0.32)
				cf = spearFrame
			else
				local alpha = smoother((p - drawAt - 0.38) / 0.6)
				cf = spearFrame:Lerp(cf, alpha) + Vector3.yAxis * (math.sin(math.pi * alpha) * 0.45)
				ownerSt.hR, ownerSt.wR = Rig.ShaftPoint(cf, lerp(v3, v2, alpha)), 1
			end
			ownerSt.poleR = Vector3.new(0, 0.9, 0) + cframe.LookVector * 0.3 + rightVector * 0.6
			Rig.AddPose(pose, "Waist", fn(0, -7 * bump(p - drawAt, 1), 0))
		else
			ownerSt.hR, ownerSt.wR, ownerSt.poleR = Rig.ShaftPoint(cf, v2), 1, rightVector * 0.8 - cframe.LookVector * 0.35 - Vector3.new(0, 0.4, 0)
		end
		ctx.spear.cf = cf
		ctx.spear:SetVisible(true)
	end

	if ho then
		ownerSt.look = ho.hg.Position + Vector3.yAxis * ho.hunter.headY
		ownerSt.lookW = 0.9 * smooth((p - (ho.m.Offer - 0.9)) / 0.6)
		if ownerSt.lookW < 0.4 then
			ownerSt.look = position + v * 30 + Vector3.yAxis * owner.headY
			ownerSt.lookW = 0.4
		end
	else
		ownerSt.look = position + v * 30 + Vector3.yAxis * owner.headY
		ownerSt.lookW = 0.4
	end
	if p2 then self:_gestOwner(p2, p, ownerSt, pose, cframe) end
	ownerSt.pose = pose
	Rig.Apply(owner, ownerSt)
	self.ownerHead = owner.cf.Head.Position

	local upperTorso = owner.cf.UpperTorso
	local count = 0
	for _, pair in ipairs(self.pairs) do
		if pair.drawAt and p < pair.drawAt + 0.38 then
			pair.h.spear.cf = backFrame(upperTorso, count)
			pair.h.spear:SetVisible(true)
			count += 1
		end
	end
end

function class:_hunter(hunter, p: number)
	local actor = hunter.actor
	local st = hunter.st
	local tl = self.tl
	if tl.Hero <= p then
		Rig.Armed(actor, hunter.ground, self.proto, p, tl.Ready + hunter.jit, hunter.phase, math.rad(22), st)
		hunter.spear.cf = st.spear
		hunter.spear:SetVisible(true)
		Rig.Apply(actor, st)
		return
	end
	local ho = hunter.ho
	if ho and hunter.showFrom and p < hunter.showFrom then ho = nil end
	st.hR, st.wR, st.hL, st.wL = nil, 0, nil, 0
	if ho then
		local p2 = hunter.P
		local variant = p2.variant
		local tr = p2.item.tr
		local hunterGround, v = self:_hunterGround(p2, p)
		local hipWidth = actor.hipWidth
		st.root = hunterGround * CFrame.new(0, actor.standOffset - 0.03 - 0.05 * v, 0)
		local pose = Rig.Attention(p, hunter.phase)
		st.fL, st.fwdL = hunter.ground * Vector3.new(-hipWidth, 0, 0), hunter.ground.LookVector
		st.fR, st.fwdR = hunter.ground * Vector3.new(hipWidth, 0, 0), hunter.ground.LookVector
		if variant == "push" then st.fR = self:_pushFoot(p2, p) end
		local m = ho.m
		local cf = self:_hunterSpear(p2, p)
		local rightVector = hunterGround.RightVector
		if cf and p < m.DrawEnd then
			hunter.spear.cf = cf
			hunter.spear:SetVisible(true)
			local hR, wR, hL, wL = ho:HunterHands(p, cf)
			if hR then
				st.hR = hR
				st.wR = wR
				st.hL = hL
				st.wL = wL
				st.poleR = -Vector3.new(0, 0.9, 0) + rightVector * 0.28 - hunterGround.LookVector * 0.4
				st.poleL = -Vector3.new(0, 0.9, 0) - rightVector * 0.28 - hunterGround.LookVector * 0.4
			end
		elseif cf then
			hunter.spear.cf = cf
			hunter.spear:SetVisible(true)
			st.hR, st.wR, st.poleR = Rig.ShaftPoint(cf, ho.holdD), 1, Rig.HoldPole(hunterGround)
		end

		local look = ho.og.Position + Vector3.yAxis * self.owner.headY
		local product = smooth((p - (m.Offer - 1.2)) / 0.6) * (1 - smooth((p - m.Release) / 0.4))
		if cf and p > m.Release and p < m.DrawEnd then
			st.look = Rig.ShaftPoint(cf, ho.hR + 0.5)
			st.lookW = 0.45
		elseif m.DrawEnd <= p then
			local alpha = smooth((p - m.DrawEnd) / 0.25) * (1 - smooth((p - m.DrawEnd - 0.75) / 0.4))
			st.look = hunterGround.Position + hunterGround.LookVector * 30 + Vector3.yAxis * actor.headY
			st.lookW = 0.4
			if alpha > 0.02 then
				st.look = st.look:Lerp(look, alpha)
				st.lookW = lerp(0.4, 0.7, alpha)
			end
		else
			st.look = look
			st.lookW = math.max(0.85 * product, 0)
			local ownerHead = self.ownerHead
			if st.lookW < 0.25 and ownerHead then
				st.look = ownerHead
				st.lookW = 0.25 * (1 - smooth(((ownerHead - hunterGround.Position).Magnitude - 3) / 6))
			end
		end

		local ownerHead = self.ownerHead or look
		if variant == "inspect" and p > p2.item.arrive and p < m.Offer - 0.45 then
			local smoothed = smooth((p - p2.item.arrive) / 0.4)
			st.look, st.lookW = hunterGround.Position + hunterGround.LookVector * 30 + Vector3.yAxis * actor.headY, 0.45
			Rig.AddPose(pose, "Waist", fn(3 * smoothed, 0, 0))
			Rig.AddPose(pose, "Neck", fn(2.5 * smoothed, 0, 0))
		elseif
			(variant == "push" or variant == "tap" or variant == "adjust")
			and p >= m.DrawEnd - 0.1
			and p < p2.item.stop + 0.4
		then
			st.look = ownerHead
			st.lookW = 0.75
			if variant == "adjust" and cf and p > tr + 1.2 and p < tr + 1.95 then
				st.look = Rig.ShaftPoint(cf, ho.holdD + 1.1)
				st.lookW = 0.7
			end
		end
		if variant == "push" then
			local v2 = tr + 1.62
			Rig.AddPose(pose, "Waist", fn(9 * bump(p - v2, 0.6), -8 * bump(p - v2, 0.75), 0))
			Rig.AddPose(pose, "LeftShoulder", fn(8 * bump(p - v2, 0.7), 0, -14 * bump(p - v2, 0.7)))
			Rig.AddPose(pose, "Neck", fn(-10 * bump(p - v2 - 1.2, 0.5), 0, 0))

			Rig.AddPose(pose, "Waist", fn(4.5 * bump(p - v2 - 1.1, 1), 0, 0))
			Rig.AddPose(pose, "LeftShoulder", fn(0, 0, -3 * bump(p - v2 - 1.1, 1)))
		elseif variant == "tap" then
			Rig.AddPose(pose, "Neck", fn(-11 * bump(p - tr - 1.6, 0.5), 0, 0))
			Rig.AddPose(pose, "Waist", fn(2.5 * smooth((p - tr - 1.6) / 0.4), 0, 0))
		elseif variant == "adjust" then
			Rig.AddPose(pose, "Neck", fn(-9 * bump(p - tr - 2, 0.5), 0, 0))
		end
		local sum = bump(p - (m.Transfer - 0.05), 0.55) + 0.7 * bump(p - (m.DrawEnd + 0.12), 0.5)
		Rig.AddPose(pose, "Neck", fn(-12 * sum, 0, 0))
		Rig.AddPose(pose, "Waist", fn(-4 * sum, 0, 0))

		local product2 = smooth((p - m.Reach) / 0.45) * (1 - smooth((p - m.Release) / 0.55))
		local smoothed = smooth((p - (m.DrawEnd - 0.25)) / 0.5)
		Rig.AddPose(pose, "Waist", fn(-7 * product2 + 3.5 * smoothed, 0, 0))
		Rig.AddPose(pose, "LeftShoulder", fn(0, 0, -3 * smoothed))
		st.pose = pose
		Rig.Apply(actor, st)
		return
	end

	if not hunter.P or hunter.P.item.kind ~= "full" or not (p < hunter.ho.m.Offer) then
		hunter.spear:SetVisible(false)
	end
	local ground = hunter.ground
	local hipWidth = actor.hipWidth
	local sin = math.sin(p * 0.5 + hunter.phase * 2.3)
	st.root = ground * CFrame.new(sin * 0.045, actor.standOffset - 0.03, 0) * CFrame.Angles(0, 0, math.rad(sin * -1))
	st.pose = Rig.Attention(p, hunter.phase)
	Rig.AddPose(st.pose, "Waist", fn(0, 0, sin * 1.2))
	st.fL, st.fwdL = ground * Vector3.new(-hipWidth, 0, 0), ground.LookVector
	st.fR, st.fwdR = ground * Vector3.new(hipWidth, 0, 0), ground.LookVector
	local ownerHead = self.ownerHead
	if ownerHead and (self.walkStart or 0) < p then
		local distance = (ownerHead - ground.Position).Magnitude
		st.look = ownerHead
		st.lookW = 0.42 * (1 - smooth((distance - 3) / 10))
		if st.lookW < 0.12 then
			st.look = ground.Position
				+ ground.LookVector * 20
				+ ground.RightVector * (math.sin(p * 0.23 + hunter.phase * 5) * 6)
				+ Vector3.yAxis * actor.headY
			st.lookW = 0.16
		end
	else
		st.lookW = 0
	end
	Rig.Apply(actor, st)
end

function class:_wind(p2, lastT: number)
	local tl2 = p2.tl2
	local now = os.clock()
	local elapsed = math.clamp(now - (self.windAt or now), 0, 0.1)
	self.windAt = now
	local product = smooth((lastT - tl2.R + 0.05) / 0.35) * (1 - smooth((lastT - tl2.FinalHit) / 0.5))
	local position = Workspace.CurrentCamera.CFrame.Position
	local minDistance, v = 200, 0
	for _, thrower in ipairs(p2.throwers) do
		if lastT >= tl2.R and lastT < thrower.arrive then
			local distance = (thrower.sample(lastT) - position).Magnitude
			local windD = thrower.windD
			if distance < minDistance then
				minDistance = distance
				if windD and elapsed > 0 and math.abs(windD - distance) < 20 then
					v = (windD - distance) / elapsed
				else
					v = 0
				end
			end
			thrower.windD = distance
		else
			thrower.windD = nil
		end
	end
	self.audio:Wind(product, minDistance, v, elapsed)
end

function class:_time()
	local state = self.state
	if not state.T0 then return nil end
	local adminEventHoldAt = isStudio and LocalPlayer:GetAttribute("AdminEventHoldAt")
	if type(adminEventHoldAt) == "number" then return adminEventHoldAt end
	return serverNow() - state.T0
end

function class:_frame()
	if not self.alive or not self.built then return end
	if self.desert then
		local phase = self.state and self.state.Phase
		local isPrep = phase == "Prep"
			or phase == "Intro"
			or phase == "Armed"
			or phase == "Throw"
			or phase == "Struck"
			or phase == "Retrieve"
			or phase == "Raid"
		pcall(self.desert.Update, self.desert, if isPrep then 1 else 0)
	end
	pcall(self._lines, self)

	if self.p2 and self.state and self.state.Phase == "Finale" then
		if not self.finale and not self.finaleFailed then
			if not self.raid and not self.raidFailed then
				local success, result = pcall(Raid.new, self)
				if success then
					self.raid = result
				else
					self.raidFailed = true
					warn("[AdminEvent] raid:", result)
				end
			end
			pcall(function()
				if self.controls then self.controls:Disable() end
			end)
			local success, result = pcall(Finale.new, self, self.raid)
			if success then
				self.finale = result
			else
				self.finaleFailed = true
				warn("[AdminEvent] finale:", result)
			end
		end
		return
	end

	if self.p2 and self.state and phaseSet[self.state.Phase] then
		local success, result = pcall(self._raidFrame, self, self.state.Phase)
		if not success and not self.raidErr then
			self.raidErr = true
			warn("[AdminEvent] raid frame:", result)
		end
		return
	end
	local lastT = self:_time()
	local currentCamera = Workspace.CurrentCamera
	currentCamera.CameraType = Enum.CameraType.Scriptable
	if not lastT then return end
	self.frame += 1

	if not self.revealed and lastT >= T.Reveal - 0.05 then
		self.revealed = true
		self.cinema:Fade(0, if lastT < 1 then AdminEventConfig.Fade.In else 0.6)
	end
	local p2 = self.p2
	local flag = p2 ~= nil and lastT >= p2.tl2.Start
	local cframe, fieldOfView
	local focusDistance
	local shotName

	if flag then
		cframe, fieldOfView, shotName = p2.shots:Eval(lastT)
	else
		cframe, fieldOfView, focusDistance, shotName = self.shots:Eval(lastT)
	end
	currentCamera.CFrame = cframe
	currentCamera.FieldOfView = fieldOfView
	if focusDistance then
		self.dof.Enabled = true
		self.dof.FocusDistance = focusDistance
	else
		self.dof.Enabled = false
	end
	if isStudio and shotName ~= self.shotName then
		self.shotName = shotName
		LocalPlayer:SetAttribute("AdminEventShot", shotName)
	end

	local titleOn = lastT < 2.9 and (lastT > 0.7 or self.titlePre == true)
	if titleOn ~= self.titleOn then
		self.titleOn = titleOn
		self.cinema:Title(titleOn, AdminEventConfig.Title, AdminEventConfig.Kicker)
	end
	local ltOn = lastT > T.OwnerEnter + 0.8 and lastT < T.OwnerEnter + 3.2
	if ltOn ~= self.ltOn then
		self.ltOn = ltOn
		self.cinema:LowerThird(ltOn, AdminEventConfig.OwnerName, AdminEventConfig.HostRole)
	end
	local crOn = AdminEventConfig.Music.SoundId ~= "" and lastT > 0.9 and lastT < 3
	if crOn ~= self.crOn then
		self.crOn = crOn
		self.cinema:Credit(crOn, AdminEventConfig.Music.Credit)
	end

	if flag then
		self:_p2Actors(lastT)
	else
		self:_owner(lastT)
		for _, hunter in ipairs(self.hunters) do
			self:_hunter(hunter, lastT)
		end
	end
	local list = { self.ownerSpear }
	for _, hunter in ipairs(self.hunters) do
		table.insert(list, hunter.spear)
	end
	if p2 then
		for _, thrower in ipairs(p2.throwers) do
			table.insert(list, thrower.fspear)
		end
	end
	Rig.CommitSpears(list)
	self.fx:Update(lastT)
	if p2 then
		p2.fx2:Update(lastT)
		self:_wind(p2, lastT)
	end
	if p2 and lastT >= p2.tl2.Complete and not self.p2Fired then
		self.p2Fired = true
		Director.Phase2Complete:Fire(self.id)
	end
	self:_fireCues(lastT)
	self.audio:Music(lastT)
	if lastT >= self.tl.Complete and not self.completeFired then
		self.completeFired = true
		Director.Phase1Complete:Fire(self.id)
	end
end

function class:_recallSpears(lastT: number, p: number)
	local p2 = self.p2
	local state = self.state
	if not self.recall then
		local uSet = {}
		for _, raider in ipairs(state.Raiders or {}) do
			uSet[raider.u] = true
		end
		local recall = {}
		local set = {}
		for _, th in ipairs(p2.throwers) do
			local u = if th.owner then nil else state.Parts and state.Parts[th.k] and state.Parts[th.k].u
			if u and uSet[u] and not set[u] then
				set[u] = true
				table.insert(recall, { th = th, uid = u })
			end
		end
		for _, th in ipairs(p2.throwers) do
			if th.owner and uSet[AdminEventConfig.OwnerUserId] and not set[AdminEventConfig.OwnerUserId] then
				set[AdminEventConfig.OwnerUserId] = true
				table.insert(recall, { th = th, uid = AdminEventConfig.OwnerUserId })
			end
		end
		for i, v in ipairs(recall) do
			v.d = 0.45 + (i - 1) * 0.07
		end
		self.recall = recall
		self.recallFx = Instance.new("Folder")
		self.recallFx.Name = "AdminRecallFx"
		self.recallFx.Parent = self.folder
	end
	local fspears = {}
	for _, thrower in ipairs(p2.throwers) do
		table.insert(fspears, thrower.fspear)
	end
	local hasRecall = #self.recall > 0
	for _, v in ipairs(self.recall) do
		local th = v.th
		local difference = p - v.d
		local player = Players:GetPlayerByUserId(v.uid)
		local rightHand = player and player.Character and player.Character:FindFirstChild("RightHand")
		if difference < 0.95 then hasRecall = false end
		if difference >= 0 and difference < 0.22 then
			local sample, v2 = th.sample(lastT)
			local smoother2 = smoother(difference / 0.22)
			local v3 = (1 - smoother2) * 0.3
			local sum = sample
				- v2 * (smoother2 * 6)
				+ Vector3.new(math.sin(difference * 90) * v3, math.cos(difference * 77) * v3, 0)
			local cross = Vector3.yAxis:Cross(v2)
			th.fspear.cf = Rig.SpearFrame(
				sum,
				p2.fproto.len,
				v2,
				if cross.Magnitude > 0.001 then cross else Vector3.xAxis
			)
			th.fspear:SetVisible(true)
			if not v.tore then
				v.tore = true
				local embed = th.embed
				if self.raid and embed then
					pcall(function() self.raid:_impact(embed.hit, embed.normal, 3, false) end)
				end
				self.audio:Play("SpearHandle", embed and embed.hit, 0.8, 0.9)
			end
		elseif difference >= 0.22 and difference < 0.95 and rightHand then
			local sample, v2 = th.sample(lastT)
			local difference2 = sample - v2 * 6
			if not v.ball then
				local recall = Instance.new("Part")
				recall.Name = "Recall"
				recall.Shape = Enum.PartType.Ball
				recall.Material = Enum.Material.Neon
				recall.Color = Color3.fromRGB(255, 246, 222)
				recall.Size = Vector3.new(0.55, 0.55, 0.55)
				recall.Anchored = true
				recall.CanCollide = false
				recall.CanQuery = false
				recall.CanTouch = false
				recall.CastShadow = false
				recall.Transparency = 1
				local function trail(y: number, lifetime: number, color: Color3, color2: Color3, value: number)
					local attachment = Instance.new("Attachment")
					attachment.Position = Vector3.new(0, y, 0)
					attachment.Parent = recall
					local attachment2 = Instance.new("Attachment")
					attachment2.Position = Vector3.new(0, -y, 0)
					attachment2.Parent = recall
					local trail2 = Instance.new("Trail")
					trail2.Attachment0 = attachment
					trail2.Attachment1 = attachment2
					trail2.Lifetime = lifetime
					trail2.LightEmission = 1
					trail2.Brightness = 3
					trail2.FaceCamera = true
					trail2.MinLength = 0.05
					trail2.Color = ColorSequence.new(color, color2)
					trail2.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, value),
						NumberSequenceKeypoint.new(0.6, 0.7),
						NumberSequenceKeypoint.new(1, 1),
					})
					trail2.WidthScale = NumberSequence.new(1, 0.1)
					trail2.Parent = recall
				end
				trail(0.16, 0.2, Color3.fromRGB(255, 255, 248), Color3.fromRGB(255, 236, 190), 0)
				trail(0.62, 0.34, Color3.fromRGB(255, 226, 150), Color3.fromRGB(255, 176, 70), 0.45)
				local particleEmitter = Instance.new("ParticleEmitter")
				particleEmitter.Texture = "rbxassetid://112127736032554"
				particleEmitter.LightEmission = 1
				particleEmitter.Brightness = 2.4
				particleEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 240, 200))
				particleEmitter.Size = NumberSequence.new(1.6, 0.4)
				particleEmitter.Transparency = NumberSequence.new(0.3, 1)
				particleEmitter.Lifetime = NumberRange.new(0.08, 0.12)
				particleEmitter.Rate = 60
				particleEmitter.Speed = NumberRange.new(0)
				particleEmitter.Parent = recall
				recall.Parent = self.recallFx
				v.ball = recall
				self.audio:Play("Flight", nil, 0.42, 1.2)
			end
			local smoothed = smooth((difference - 0.22) / 0.73)
			local rightGripAttachment = rightHand:FindFirstChild("RightGripAttachment")
			local position = if rightGripAttachment then rightGripAttachment.WorldPosition else rightHand.Position
			local sum = (difference2 + position) / 2 + Vector3.new(0, 16, 0)
			local function at(alpha)
				return difference2:Lerp(sum, alpha):Lerp(sum:Lerp(position, alpha), alpha)
			end
			local position2 = at(smoothed)
			local result = at(math.min(1, smoothed + 0.04))
			local v3 = if (result - position2).Magnitude > 0.001 then (result - position2).Unit else v2
			if smoothed < 0.45 then
				local cross = Vector3.yAxis:Cross(v3)
				th.fspear.cf = Rig.SpearFrame(
					position2,
					p2.fproto.len,
					v3,
					if cross.Magnitude > 0.001 then cross else Vector3.xAxis
				)
				th.fspear:SetVisible(true)
				v.ball.Transparency = 1
			else
				th.fspear:SetVisible(false)
				v.ball.Transparency = 0
			end
			v.ball.CFrame = CFrame.new(position2)
		elseif difference >= 0.95 then
			th.fspear:SetVisible(false)
			if v.ball then
				v.ball:Destroy()
				v.ball = nil
			end
			if not v.caught then
				v.caught = true
				if self.raid then
					pcall(function() self.raid:Caught(v.uid) end)
					if rightHand then
						pcall(function() self.raid:CatchFx(rightHand.Position) end)
					end
				end
				self.audio:Play("Handoff", rightHand and rightHand.Position, 0.75, 1.08)
			end
		end
	end
	if hasRecall and self.raid and not self.raid.handsOn then
		self.raid:HandsOn()
		self.audio:Play("ArmedStance", nil, 0.7)
	end
	Rig.CommitSpears(fspears)
end

function class:_lines()
	local raidLines = self.state and self.state.RaidLines
	if type(raidLines) ~= "table" then return end
	local serverNow2 = serverNow()
	if self.cardUntil and os.clock() < self.cardUntil then return end
	self.linesSeen = self.linesSeen or 0
	if self.linesSeen > #raidLines then self.linesSeen = 0 end
	for i = self.linesSeen + 1, #raidLines do
		local raidLine = raidLines[i]
		if type(raidLine) ~= "table" or serverNow2 < (tonumber(raidLine.at) or 0) then
			break
		end
		self.linesSeen = i
		local line = AdminEventConfig.Raid.Lines and AdminEventConfig.Raid.Lines[raidLine.k]

		local k = raidLine.k
		local function valid(): boolean
			if k == "stop" then return true end
			local raid = self.raid
			return not (raid and raid.done) and (tonumber(ReplicatedStorage:GetAttribute("AdminRaidHP")) or 1) > 0
		end
		if line and serverNow2 - raidLine.at < (if k == "open" then 5 else 3) and valid() then
			if not self.dialogue then self.dialogue = Dialogue.new() end
			self.dialogue:Show(line, k, valid)
		end
	end
end

function class:_enterRaid()
	self.raidMode = true
	local currentCamera = Workspace.CurrentCamera
	currentCamera.CameraType = Enum.CameraType.Custom
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then currentCamera.CameraSubject = humanoid end
	currentCamera.FieldOfView = (self.saved.fov or 70) + 4
	self.dof.Enabled = false
	if not self.barsOut then
		self.barsOut = true
		self.cinema:SetBars(0, 0.5)
	end
	self.cinema:Fade(0, 0.3)
	pcall(function()
		if self.controls then self.controls:Enable() end
	end)
	if self.raid then
		self.raid:HandsOn()
		self.raid:Start()
	end
end

function class:_raidFrame(kind: string)
	local lastT = self:_time()
	if not lastT then return end
	local p2 = self.p2
	local raid = AdminEventConfig.Raid
	local state = self.state
	if not self.raid and not self.raidFailed then
		local success, result = pcall(Raid.new, self)
		if success then
			self.raid = result
		else
			self.raidFailed = true
			warn("[AdminEvent] raid:", result)
		end
	end
	local difference = serverNow() - (state.RetrieveAt or serverNow())
	if kind == "Retrieve" and difference < raid.Retrieve - 0.05 and not self.raidMode then
		local currentCamera = Workspace.CurrentCamera
		currentCamera.CameraType = Enum.CameraType.Scriptable
		self:_p2Actors(lastT)
		p2.fx2:Update(lastT)
		self:_recallSpears(lastT, difference)

		local v, v2 = p2.shots:Eval(lastT)
		local eggInfo = p2.eggInfo
		local y = eggInfo.size.Y
		local difference2 = eggInfo.center - Vector3.yAxis * (y * 0.47)

		local smoother2 = smoother((difference - raid.RiseStart) / raid.RiseDur)
		local position = difference2
			+ eggInfo.fwd * (raid.RingRadius + 26)
			+ eggInfo.right * 22
			+ Vector3.yAxis * (4 + (raid.TerraceHeight + 5) * smoother2)
		local cframe = CFrame.lookAt(
			position,
			difference2 + Vector3.yAxis * (y * 0.3 + 4 * smoother2) + eggInfo.fwd * 6
		)
		local alpha = smoother((difference + 0.3) / 1.2)
		local cframe2 = v:Lerp(cframe, alpha)
		local lerped = lerp(v2, 52, alpha)
		local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if humanoidRootPart then
			local cframe3 = CFrame.lookAt(
				(humanoidRootPart.CFrame * CFrame.new(1.5, 3.4, 14.5)).Position,
				(humanoidRootPart.CFrame * CFrame.new(1.5, 3.2, -10)).Position
			)
			local alpha2 = smoother((difference - (raid.Retrieve - 1.45)) / 1.3)
			cframe2 = cframe2:Lerp(cframe3, alpha2)
			lerped = lerp(lerped, (self.saved.fov or 70) + 4, alpha2)
		end
		currentCamera.CFrame = cframe2
		currentCamera.FieldOfView = lerped
		self.dof.Enabled = false
		if difference > raid.Retrieve - 1.35 and not self.barsOut then
			self.barsOut = true
			self.cinema:SetBars(0, 1.1)
			self.cinema:Title(true, "BREAK THE CELESTIAL EGG!", "PHASE 3 - RAID")
			self.cardUntil = os.clock() + 2.5
			task.delay(2.4, function()
				if self.alive then self.cinema:Title(false) end
			end)
		end
	elseif not self.raidMode then
		self:_enterRaid()
	end
	if self.raidMode then
		p2.fx2:Update(lastT)
		self:_recallSpears(lastT, math.max(difference, raid.Retrieve + 2))
		if kind == "Raided" and self.raid and not self.raid.done then self.raid:Finish() end
		if kind == "Raided" and not self.frozen then
			self.frozen = true
			pcall(function()
				if self.controls then self.controls:Disable() end
			end)
		end
		if (kind == "Raid" or kind == "Raided") and self.raid and not self.raid.started then
			self.raid:Start()
		end
	end
	self:_fireCues(lastT)
end

function class:Exit()
	if self.exiting then return end
	self.exiting = true
	local clamped = math.max(0.2, (self.state.Exit or serverNow()) - serverNow())
	self.cinema:Fade(1, clamped)
	if self.audio then self.audio:FadeOut(clamped) end
	if self.soundtrack then self.soundtrack:End() end
end

function class:Teardown(flag: boolean?)
	self.alive = false
	pcall(function() RunService:UnbindFromRenderStep("AdminEventCinema") end)
	for _, conn in ipairs(self.conns) do
		conn:Disconnect()
	end
	self.conns = {}
	if self.audio then self.audio:Destroy(flag) end
	if self.soundtrack then
		if flag then
			self.soundtrack:Destroy()
		else
			self.soundtrack:End()
		end
		self.soundtrack = nil
	end
	if self.fx then self.fx:Destroy() end
	if self.desert then
		pcall(function() self.desert:Destroy() end)
		self.desert = nil
	end
	if self.finale then
		pcall(function() self.finale:Destroy() end)
		self.finale = nil
	end
	if self.dialogue then
		pcall(function() self.dialogue:Destroy() end)
		self.dialogue = nil
	end
	if self.raid then
		pcall(function() self.raid:Destroy() end)
		self.raid = nil
	end
	if self.recallFx then self.recallFx:Destroy() end
	if self.p2 and self.p2.fx2 then pcall(function() self.p2.fx2:Destroy() end) end
	if self.cc then self.cc:Destroy() end
	if self.dof then self.dof:Destroy() end
	if self.folder then self.folder:Destroy() end
	if isStudio then LocalPlayer:SetAttribute("AdminEventShot", nil) end
end

function class:Finish()
	self:Exit()
	task.spawn(function()
		local startTime = os.clock()
		while not self.cinema:IsBlack() and os.clock() - startTime < 1.5 do
			task.wait()
		end
		self:Teardown()
		self:_restore()

		local position = LineCF.Position + AdminEventConfig.HoldOffset
		local startTime2 = os.clock()
		while os.clock() - startTime2 < 3 do
			local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if
				humanoidRootPart
				and not humanoidRootPart.Anchored
				and (humanoidRootPart.Position - position).Magnitude > 20
			then
				pcall(function() LocalPlayer:RequestStreamAroundAsync(humanoidRootPart.Position, 2) end)

				break
			end
			task.wait(0.05)
		end
		self.cinema:SetBars(0, AdminEventConfig.Bars.Out)
		self.cinema:Fade(0, AdminEventConfig.Fade.ExitIn)
		task.wait(math.max(AdminEventConfig.Bars.Out, AdminEventConfig.Fade.ExitIn) + 0.1)
		self.cinema:Destroy()
	end)
end

function Director.OnState(state)
	local current = Director.Current
	if not state then
		if current then
			Director.Current = nil
			current:Finish()
		end
		return
	end
	local saved
	if current and current.id ~= state.Id then
		saved = current.saved
		current:Teardown(true)
		current.cinema:Destroy()
		current.alive = false
		Director.Current = nil
		current = nil
	end
	if not current then
		if state.Phase == "Exit" then return end
		Director.Current = class.new(state, saved)

		return
	end
	current.state = state
	if state.Phase == "Exit" then current:Exit() end
end

return Director