local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HatchCineConfig = require(Shared:WaitForChild("HatchCineConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local AwakeningConfig = require(Shared:WaitForChild("AwakeningConfig"))
local parent = script.Parent
local EggMesh = require(parent:WaitForChild("EggMesh"))
local ClaimPrompt = require(parent:WaitForChild("ClaimPrompt"))
local CineAudio = require(parent:WaitForChild("CineAudio"))
local CreatureReveal = require(parent:WaitForChild("CreatureReveal"))
local CinematicOverlay = require(parent:WaitForChild("CinematicOverlay"))

local Maid = require(script:WaitForChild("Maid"))
local CineSfx = require(script:WaitForChild("CineSfx"))
local AvatarActor = require(script:WaitForChild("AvatarActor"))
local CineSpear = require(script:WaitForChild("CineSpear"))
local CineCam = require(script:WaitForChild("CineCam"))
local GroundBreak = require(script:WaitForChild("GroundBreak"))
local EggRise = require(script:WaitForChild("EggRise"))
local StrikeEgg = require(script:WaitForChild("StrikeEgg"))
local StrikeFx = require(script:WaitForChild("StrikeFx"))

local v = {
	Common = script:WaitForChild("Common"),
	Rare = script:WaitForChild("Common"),
	Epic = script:WaitForChild("Common"),
	Legendary = script:WaitForChild("Legendary"),
	Mythic = script:WaitForChild("Mythic"),
	Secret = script:WaitForChild("Secret"),
	Divine = script:WaitForChild("DivineCelestial"),
	Awakening = script:WaitForChild("Awakening"),
	EggStrike = script:WaitForChild("EggStrike"),
	EggStrikeLegendary = script:WaitForChild("EggStrikeTier"),
	EggStrikeMythic = script:WaitForChild("EggStrikeTier"),
	EggStrikeSecret = script:WaitForChild("EggStrikeSecret"),
	EggStrikeCosmic = script:WaitForChild("EggStrikeCosmic"),
}

task.spawn(function()
	task.wait(12)
	local set = {}
	for _, key in ipairs({ "Common", "Legendary", "Mythic", "Secret" }) do
		local entry = v[key]
		if entry and not set[entry] then
			set[entry] = true
			pcall(require, entry)
			task.wait(1.5)
		end
	end
end)

local HatchCine = {}

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local LocalPlayer = Players.LocalPlayer

local currentState

local function effectsFolder()
	return Workspace:FindFirstChild("Effects") or Workspace
end

local function flat(facing: Vector3)
	local vector3 = Vector3.new(facing.X, 0, facing.Z)
	return if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, -1)
end

local function rewardColor(hatch)
	local pets = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Pets")
	local pet = hatch and type(hatch.Model) == "string" and pets and pets:FindFirstChild(hatch.Model)
	local eggColors = pet and CreatureReveal.EggColors and CreatureReveal.EggColors(pet)
	if typeof(eggColors) == "Color3" then return eggColors end
	local rarity = hatch and PetConfig.GetRarity(hatch.Rarity)
	return rarity and rarity.Color or Color3.fromRGB(255, 226, 150)
end

local function petSize(hatch)
	local pets = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Pets")
	local model = hatch and type(hatch.Model) == "string" and pets and pets:FindFirstChild(hatch.Model)
	if model and model:IsA("Model") then
		local success, _, v = pcall(model.GetBoundingBox, model)

		if success then
			local success2, result = pcall(function()
				return require(ReplicatedStorage.Shared:WaitForChild("CreatureScale"))
			end)
			if success2 then return v * result.Intended(result.SizeOf(hatch)) end
			return v
		end
	end
	return nil
end

function HatchCine.Uses(p)
	return p ~= nil and HatchCineConfig.Uses(p.Hatch, p.Split)
end

local function getSession(p)
	if currentState and currentState.throwId == p.ThrowId and not currentState.cancelled then
		return currentState
	end
	HatchCine.Cancel()
	local state = { throwId = p.ThrowId, maid = Maid.new(), cancelled = false }
	local hatchCine = Instance.new("Folder")
	hatchCine.Name = "HatchCine"
	hatchCine.Parent = effectsFolder()
	state.folder = state.maid:Add(hatchCine)
	state.sfx = state.maid:Add(CineSfx.new())
	currentState = state
	return state
end

local function hideThrowSpears(throwId, model)
	local instances = {}
	local effects = Workspace:FindFirstChild("Effects")
	local effect = effects and effects:FindFirstChild("FlyingSpear_" .. tostring(throwId))
	if effect and effect ~= model then table.insert(instances, effect) end
	local projectiles = Workspace:FindFirstChild("Projectiles")
	local name = "LandedSpear_" .. LocalPlayer.Name
	for _, instance in ipairs(projectiles and projectiles:GetChildren() or {}) do
		if instance:GetAttribute("ThrowId") == throwId or instance.Name == name then
			table.insert(instances, instance)
		end
	end
	for _, instance in ipairs(instances) do
		for _, descendant in ipairs(instance:GetDescendants()) do
			if descendant:IsA("BasePart") or descendant:IsA("Decal") then
				descendant.LocalTransparencyModifier = 1
			elseif
				descendant:IsA("ParticleEmitter")
				or descendant:IsA("Trail")
				or descendant:IsA("Beam")
				or descendant:IsA("Light")
				or descendant:IsA("Highlight")
			then
				descendant.Enabled = false
			end
		end
	end
end

function HatchCine.Prepare(self)
	if
		type(self) == "table"
		and type(self.Hatch) == "table"
		and type(self.Hatch.Mutation) == "table"
		and self.Hatch.Mutation.Visual
		and self.Hatch.Mutation.Visual ~= "Normal"
	then
		local hatch = self.Hatch
		task.spawn(function()
			pcall(function()
				require(ReplicatedStorage.Shared:WaitForChild("VisualMutation")).Prewarm(hatch.PetId, hatch, true)
			end)
		end)
	end
	if type(self) ~= "table" or self.Split or not self.Ground or type(self.Hatch) ~= "table" then
		return
	end
	if not HatchCineConfig.IsEggStrikeScene(HatchCineConfig.Scene(self.Hatch)) or not HatchCine.Uses(self) then
		return
	end
	local strikeWorld = HatchCineConfig.StrikeWorld(self.Hatch) or self.Hatch.WorldId
	if not StrikeEgg.Available(strikeWorld) then return end
	local session = getSession(self)
	local strikeEgg
	local success, result = pcall(function()
		local eggStrike = StrikeEgg.Solve(self, strikeWorld, StrikeEgg.ScaleFor(self))

		if self.Hatch and HatchCineConfig.Scene(self.Hatch) == "EggStrikeCosmic" then
			self.CosmicAir = 8
		end

		local function build()
			if session.cancelled or session.strike then return end
			local success, result = pcall(function()
				strikeEgg = StrikeEgg.new(eggStrike, session.folder)
				session.maid:Add(strikeEgg)
				session.strike = strikeEgg

				session.preConn = session.maid:Add(RunService.RenderStepped:Connect(function(dt)
					if session.cancelled or not session.strike then return end
					session.strike:Update(dt)
					if session.cineSpear and session.spearLocal and not session.cosmicHeld then
						session.cineSpear:SetHandle(session.strike:EggCF() * session.spearLocal)
					end
				end))
			end)
			if not success then
				warn("[HatchCine] egg strike build failed, using the ground landing:", result)
				if not session.impacted then self.EggStrike, self.ClientTarget = nil, nil end
				if strikeEgg then pcall(strikeEgg.Destroy, strikeEgg) end
				session.strike = nil
			end
		end
		session.buildStrike = build
		task.defer(function()
			RunService.Heartbeat:Wait()
			build()
		end)

		local projectiles = Workspace:FindFirstChild("Projectiles")
		if projectiles then
			local name = "LandedSpear_" .. LocalPlayer.Name
			session.maid:Add(projectiles.DescendantAdded:Connect(function(descendant)
				if session.cancelled or not self.EggStrike then return end
				local instance = descendant
				while instance.Parent and instance.Parent ~= projectiles do
					instance = instance.Parent
				end
				if instance:GetAttribute("ThrowId") ~= self.ThrowId and instance.Name ~= name then
					return
				end
				if descendant:IsA("BasePart") or descendant:IsA("Decal") then
					descendant.LocalTransparencyModifier = 1
					return
				end
				if
					descendant:IsA("ParticleEmitter")
					or descendant:IsA("Trail")
					or descendant:IsA("Beam")
					or descendant:IsA("Light")
					or descendant:IsA("Highlight")
				then
					descendant.Enabled = false
				end
			end))
		end
		self.EggStrike = eggStrike
		self.ClientTarget = eggStrike.target
	end)
	if not success then
		warn("[HatchCine] egg strike prepare failed, using the ground landing:", result)
		self.EggStrike, self.ClientTarget = nil, nil
		if strikeEgg then pcall(strikeEgg.Destroy, strikeEgg) end
		session.strike = nil
		if session.preConn then
			session.preConn:Disconnect()
			session.preConn = nil
		end
	end
end

function HatchCine.SetStrikeHidden(self, suppressed: boolean)
	if type(self) ~= "table" or not self.EggStrike then return end
	local session = getSession(self)
	local strike = session and session.strike
	if not strike then return end
	strike.suppressed = suppressed
	if not suppressed then strike.fadeIn = os.clock() - 1 end
end

function HatchCine.Retarget(self, ground: Vector3, p: number?, look: string?)
	if type(self) ~= "table" then return false end
	self.Ground = ground
	if not self.EggStrike then return true end
	local session = getSession(self)
	local strikeWorld = HatchCineConfig.StrikeWorld(self.Hatch) or self.Hatch.WorldId
	local success, result = pcall(function()
		local eggStrike = StrikeEgg.Solve(self, strikeWorld, p or StrikeEgg.ScaleFor(self))
		local strikeEgg = StrikeEgg.new(eggStrike, session.folder)
		strikeEgg.suppressed = true
		if look and look ~= "Normal" then strikeEgg:SetLook(look) end
		if session.strike then pcall(session.strike.Destroy, session.strike) end
		session.maid:Add(strikeEgg)
		session.strike = strikeEgg
		self.EggStrike = eggStrike
		self.ClientTarget = eggStrike.target
	end)
	if not success then warn("[HatchCine] retarget failed:", result) end
	return success
end

local function strikeImpact(data, state)
	local strike = state.strike
	local effects = Workspace:FindFirstChild("Effects")
	local effect = effects and effects:FindFirstChild("FlyingSpear_" .. tostring(data.ThrowId))
	local cineSpear = CineSpear.new(effect, strike.tip, state.folder)
	if not cineSpear then error("no spear to embed") end
	state.maid:Add(cineSpear)
	state.spearLocal = strike.pivot:Inverse() * cineSpear:HandleCF()
	state.cineSpear = cineSpear
	hideThrowSpears(data.ThrowId, cineSpear.model)

	state.maid:Add(RunService.RenderStepped:Connect(function()
		if state.cancelled then return end
		hideThrowSpears(data.ThrowId, cineSpear.model)
	end))

	if data.Hatch and HatchCineConfig.Scene(data.Hatch) == "EggStrikeCosmic" then
		state.cosmicHeld = true
		local cosmicAir = tonumber(data.CosmicAir)
		if cosmicAir and cosmicAir > 0 then
			local result = cineSpear:HandleCF()
			state.spearLocal = strike.pivot:Inverse() * (result + result.LookVector * cosmicAir)
		else
			local unit = strike.d.Unit
			cineSpear:SetHandle(cineSpear:HandleCF() + -unit * ((strike.pen or 0.8) + 0.5))
		end
		pcall(function() require(v.EggStrikeCosmic).Preload() end)
		return
	end
	strike:Impact()
	local strikeFx = state.maid:Add(StrikeFx.new(state.folder))
	local clamped = math.clamp(strike.Hs / 3.8, 0.8, 2)
	strikeFx:Impact(strike.P, -strike.d, strike.normal, strike.shellCol, strike.pivot.Position, clamped)

	local esImpact = CineSfx.Bank.esImpact
	if esImpact and esImpact.id then
		local eggScale = math.clamp(strike.eggScale or 1, 0.5, 1.5)
		state.sfx:Play("esImpact", {
			start = esImpact.lead,
			vol = (esImpact.vol or 0.7) * (eggScale * 0.28 + 0.72),
			speed = (1 - eggScale) * 0.22 + 1,
		})
	else
		state.sfx:Play("impact")
		state.sfx:Play("eggCrack1")
	end
end

function HatchCine.Impact(self)
	if not HatchCine.Uses(self) or not self.Ground then return end
	local success, result = pcall(function()
		local session = getSession(self)

		local hatch = self.Hatch
		if
			hatch
			and type(hatch.Mutation) == "table"
			and hatch.Mutation.Visual
			and hatch.Mutation.Visual ~= "Normal"
		then
			local success, result = pcall(function()
				return require(ReplicatedStorage.Shared:WaitForChild("VisualMutation"))
			end)
			if success then pcall(result.Prewarm, hatch.PetId, hatch, true) end
		end

		if session.strike and self.EggStrike then
			local success, result = pcall(strikeImpact, self, session)
			if success then return end
			warn("[HatchCine] egg strike impact failed:", result)
		end
		GroundBreak.Impact(self.Ground, nil, session.folder)

		local hatch2 = self.Hatch
		if
			hatch2
			and type(hatch2.Mutation) == "table"
			and hatch2.Mutation.Visual
			and hatch2.Mutation.Visual ~= "Normal"
		then
			local success, result = pcall(function()
				return require(ReplicatedStorage.Shared:WaitForChild("VisualMutation"))
			end)
			if success then result.Prewarm(hatch2.PetId, hatch2, true) end
		end
		session.sfx:Play("impact")
		session.sfx:Play("dust")

		local scene = self.Hatch and (HatchCineConfig.Scene(self.Hatch) or self.Hatch.Tier or self.Hatch.Rarity)
		local result = HatchCineConfig.Get(scene)
		if result and result.Prewarm and v[scene] then
			task.spawn(function()
				local success, result = pcall(require, v[scene])
				if success and type(result) == "table" and type(result.Prewarm) == "function" then
					pcall(result.Prewarm)
				end
			end)
		end
	end)
	if not success then warn("[HatchCine] impact fx failed:", result) end
end

local function findSpearSource(throwId)
	local effects = Workspace:FindFirstChild("Effects")
	local model = effects and effects:FindFirstChild("FlyingSpear_" .. tostring(throwId))
	if model and model:IsA("Model") then return model end
	local projectiles = Workspace:FindFirstChild("Projectiles")
	for _, model2 in ipairs(projectiles and projectiles:GetChildren() or {}) do
		if model2:IsA("Model") and model2:GetAttribute("ThrowId") == throwId then return model2 end
	end
	return nil
end

local function makeGui(maid)
	local hatchCineGui = Instance.new("ScreenGui")
	hatchCineGui.Name = "HatchCineGui"
	hatchCineGui.IgnoreGuiInset = true
	hatchCineGui.ResetOnSpawn = false
	hatchCineGui.DisplayOrder = 22
	hatchCineGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	hatchCineGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	return maid:Add(hatchCineGui)
end

local function exceptionalReveal(data): boolean
	if type(data) ~= "table" then return false end
	if AwakeningConfig.HasMutation(data) and AwakeningConfig.IsExceptional(data.Mutation) then
		return true
	end
	local tier = data.Tier or data.Rarity
	if tier == "Secret" or tier == "Divine" or tier == "Cosmic" then return true end
	if data.IsNew ~= false and (tier == "Legendary" or tier == "Mythic") then return true end
	return false
end

local function qhKeeps(hatch): boolean
	if type(hatch) ~= "table" then return false end
	local tier = hatch.Tier or hatch.Rarity
	if tier == "Secret" and LocalPlayer:GetAttribute("QHKeep_Secret") ~= false then return true end
	if (tier == "Divine" or tier == "Cosmic") and LocalPlayer:GetAttribute("QHKeep_Divine") ~= false then
		return true
	end
	local mutation = hatch.Mutation
	if type(mutation) == "table" then
		if mutation.Size == "Titan" and LocalPlayer:GetAttribute("QHKeep_Titan") == true then
			return true
		end
		if mutation.Visual == "Astral" and LocalPlayer:GetAttribute("QHKeep_Universe") == true then
			return true
		end
	end
	return false
end
HatchCine.QuickHatchKeeps = qhKeeps
local function autoSkipWanted(hatch): boolean
	local pass_AutoSkip = LocalPlayer:GetAttribute("Pass_AutoSkip") == true
		or RunService:IsStudio() and LocalPlayer:GetAttribute("DebugAutoSkipPass") == true
	if not pass_AutoSkip or LocalPlayer:GetAttribute("AutoSkipOn") ~= true then return false end
	if qhKeeps(hatch) then return false end
	return true
end
HatchCine.ExceptionalReveal = exceptionalReveal

local function skipButton(parent, uiScale: number, onActivated)
	local skip = Instance.new("TextButton")
	skip.Name = "Skip"
	skip.AnchorPoint = Vector2.new(1, 1)
	skip.Position = UDim2.new(1, -24, 1, -24)
	skip.Size = UDim2.fromOffset(uiScale * 150, uiScale * 52)
	skip.BackgroundColor3 = Color3.fromRGB(30, 32, 48)
	skip.BackgroundTransparency = 0.2
	skip.Font = FredokaOne
	skip.Text = "SKIP  >>"
	skip.TextColor3 = white
	skip.TextSize = uiScale * 26
	skip.Visible = false
	skip.ZIndex = 45
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 14)
	uiCorner.Parent = skip
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = white
	uiStroke.Transparency = 0.5
	uiStroke.Thickness = 2
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = skip
	skip.Parent = parent

	pcall(function()
		require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("SkipButton")).Style(
			skip,
			uiScale
		)
	end)
	skip.Activated:Connect(onActivated)
	return skip
end

function HatchCine.Play(self, options)
	options = options or {}
	local hatch = self.Hatch

	HatchCine.PlayingRarity = if type(hatch) == "table" then hatch.Rarity else nil

	local scene = hatch and HatchCineConfig.Scene(hatch)

	local strike
	if HatchCineConfig.IsEggStrikeScene(scene) then
		local currentState2 = currentState
		if
			currentState2
			and currentState2.throwId == self.ThrowId
			and not currentState2.cancelled
			and currentState2.strike
			and currentState2.cineSpear
		then
			strike = currentState2.strike
		else
			scene = "Common"
		end
	end
	local cfg = HatchCineConfig.Get(scene)

	if hatch and hatch.Intro == true and scene and HatchCineConfig[scene .. "Intro"] then
		cfg = HatchCineConfig[scene .. "Intro"]
	end
	local moduleScript = scene and v[scene]

	if scene == "Awakening" and hatch and type(hatch.Mutation) == "table" then
		local success, result = pcall(AwakeningConfig.Timeline, hatch.Mutation)
		if success and result then cfg = result end
	end
	if not cfg or not moduleScript then return false end

	local beatsExtra = HatchCineConfig.BeatsExtra(hatch)
	if beatsExtra > 0 then
		cfg = table.clone(cfg)
		cfg.Claim = (cfg.Claim or 0) + beatsExtra
	end
	local module = require(moduleScript)
	local session = getSession(self)
	session.running = true
	local maid, folder, sfx = session.maid, session.folder, session.sfx

	local currentCamera = Workspace.CurrentCamera
	local viewportSize = currentCamera.ViewportSize
	local uiScale = math.clamp(math.min(viewportSize.X / 1280, viewportSize.Y / 720), 0.55, 1.5)
	local ground = self.Ground
	local fwd = flat(self.Facing or Vector3.new(0, 0, -1))
	local unit = fwd:Cross(Vector3.yAxis).Unit
	local glow = cfg.Glow or rewardColor(hatch)

	local cineSpear
	if strike then
		cineSpear = session.cineSpear
		if session.preConn then
			session.preConn:Disconnect()
			session.preConn = nil
		end
	else
		local success, result = pcall(function()
			cineSpear = CineSpear.new(findSpearSource(self.ThrowId), ground, folder)
		end)
		if not success then
			warn("[HatchCine] spear copy failed:", result)
			cineSpear = nil
		end
		if cineSpear then maid:Add(cineSpear) end
	end
	if options.hideSpears then
		pcall(options.hideSpears)
		task.delay(0.4, function()
			if not session.cancelled then pcall(options.hideSpears) end
		end)
		task.delay(1.2, function()
			if not session.cancelled then pcall(options.hideSpears) end
		end)
	end

	task.spawn(function()
		local effects = Workspace:FindFirstChild("Effects")
		if not effects or cfg.KeepImpactFx then return end
		for _, descendant in ipairs(effects:GetDescendants()) do
			local found = false

			local parent = descendant.Parent
			while parent and parent ~= effects do
				if parent.Name:sub(1, 10) == "EggLookFx_" then
					found = true
					break
				end

				parent = parent.Parent
			end

			if
				not (
					found
					or descendant:IsDescendantOf(folder)
					or descendant:FindFirstAncestorWhichIsA("Model")
						and descendant:FindFirstAncestorWhichIsA("Model").Name:find("FlyingSpear_")
				)
			then
				local position
				if descendant:IsA("BasePart") then
					position = descendant.Position
				elseif descendant:IsA("Attachment") then
					position = descendant.WorldPosition
				end
				local descendantParent = descendant.Parent
				if not position and descendantParent and descendantParent:IsA("Attachment") then
					position = descendantParent.WorldPosition
				elseif not position and descendantParent and descendantParent:IsA("BasePart") then
					position = descendantParent.Position
				end
				if position and (position - ground).Magnitude < 16 then
					if descendant:IsA("ParticleEmitter") then
						descendant.Enabled = false
						task.delay(0.3, function()
							if descendant.Parent then descendant:Clear() end
						end)
					elseif descendant:IsA("Beam") or descendant:IsA("Trail") or descendant:IsA("Light") then
						descendant.Enabled = false
					elseif descendant:IsA("BasePart") and descendant.Transparency < 1 then
						TweenService:Create(descendant, TweenInfo.new(0.3), { Transparency = 1 }):Play()
					end
				end
			end
		end
	end)

	local avatarActor, v2
	local success, result = pcall(function()
		avatarActor, v2 = AvatarActor.new(LocalPlayer.Character, folder)
	end)
	if not success then
		warn("[HatchCine] avatar copy failed:", result)
		avatarActor = nil
	end
	if not avatarActor and v2 then warn("[HatchCine] no avatar in the scene:", v2) end
	if avatarActor then
		maid:Add(avatarActor)
		avatarActor:Hide()
	end

	local groundBreak

	local sum = ground + unit * (cfg.CraterOffset or 0)
	local success2 = true
	local result2
	if not cfg.NoGround then
		success2, result2 = pcall(function()
			groundBreak = GroundBreak.new(sum, fwd, cfg, glow, folder)
		end)
	end
	if not success2 then
		warn("[HatchCine] ground break failed:", result2)
		groundBreak = nil
	end
	if groundBreak then maid:Add(groundBreak) end

	local eggRise
	local success3 = true
	local result3
	if not cfg.NoEgg then
		success3, result3 = pcall(function()
			eggRise = EggRise.new(EggMesh, options.worldId or hatch and hatch.WorldId, cfg.EggScale, glow, folder)
		end)
	end
	if not success3 then
		warn("[HatchCine] egg failed:", result3)
		eggRise = nil
	end
	if eggRise then maid:Add(eggRise) end

	local splitSpears
	if type(options.splitSpears) == "table" then
		splitSpears = {}
		for _, splitSpear in ipairs(options.splitSpears) do
			if typeof(splitSpear.model) == "Instance" and typeof(splitSpear.cf) == "CFrame" then
				splitSpear.model:PivotTo(splitSpear.cf)
				splitSpear.model.Parent = folder
				table.insert(splitSpears, splitSpear)
			end
		end
	end
	local gui = makeGui(maid)
	local cineCam = CineCam.new(options.baseFov or currentCamera.FieldOfView)

	local hatchCineBars = Instance.new("ScreenGui")
	hatchCineBars.Name = "HatchCineBars"
	hatchCineBars.IgnoreGuiInset = true
	hatchCineBars.ResetOnSpawn = false
	hatchCineBars.DisplayOrder = 3
	local frames = {}
	for _, v3 in ipairs({ 0, 1 }) do
		local frame = Instance.new("Frame")
		frame.Name = v3 == 0 and "Top" or "Bottom"
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = Color3.new(0, 0, 0)
		frame.BackgroundTransparency = 1
		frame.AnchorPoint = Vector2.new(0, v3)
		frame.Position = UDim2.fromScale(0, v3)
		frame.Size = UDim2.fromScale(1, 0)
		frame.Parent = hatchCineBars
		table.insert(frames, frame)
	end
	hatchCineBars.Parent = LocalPlayer:WaitForChild("PlayerGui")
	maid:Add(hatchCineBars)

	local sum2 = 0
	local v3 = {
		cfg = cfg, hatch = hatch, actor = avatarActor, spear = cineSpear, ground = groundBreak, egg = eggRise, cam = cineCam, sfx = sfx,
		G = ground, fwd = fwd, right = unit, folder = folder, gui = gui, style = HatchCineConfig.RevealStyle, uiScale = uiScale,
		petSize = petSize(hatch), splitSpears = splitSpears,
		strike = strike, spearLocal = session.spearLocal,
	}
	local object = module.new(v3)
	maid:Add(object)

	local musicHold = CineAudio.MusicHold(cfg.MusicFade or 0.8)
	maid:Add(function() CineAudio.MusicRelease(musicHold, 2) end)

	local elapsed = 0
	local done = false
	local v4
	local guiObject

	local duration = if hatch and hatch.IsNew ~= false and cfg.SkipFromNew then cfg.SkipFromNew else cfg.SkipFrom

	local quick = hatch ~= nil and hatch.Quick == true
	if quick then duration = 0 end
	local skipUntil = cfg.SkipUntil or cfg.Hatch
	local v5 = hatch ~= nil
		and (
			hatch.IsNew == false
			or cfg.AlwaysSkippable == true
			or RunService:IsStudio() and LocalPlayer:GetAttribute("DebugCineSkip") == true
		)

	local flag = false
	local function doSkip(kind: string?)
		if done or session.cancelled then return end
		done = true
		v4 = elapsed
		if guiObject then guiObject.Visible = false end
		if options.onSkip and not flag then
			flag = true
			pcall(options.onSkip)
		end
		local success, result = pcall(object.Skip, object, kind == "quick")
		if not success then warn("[HatchCine] skip failed:", result) end
	end

	local function revealOf()
		local reveal = object.reveal
		return if type(reveal) == "table" and type(reveal.BeatsRunning) == "function" then reveal else nil
	end
	local function beatsRunning()
		local reveal = revealOf()
		return reveal ~= nil and reveal:BeatsRunning()
	end
	local isRepeat = v5
		and hatch ~= nil
		and AwakeningConfig.HasMutation(hatch)
		and AwakeningConfig.IsRepeat(hatch.Mutation)

	local flag2 = false
	local hasMutation = v5 and hatch ~= nil and AwakeningConfig.HasMutation(hatch)
	local done2 = false
	local function skipBeats()
		if done2 or session.cancelled then return end
		local reveal = revealOf()
		if not reveal or not reveal:BeatsRunning() then return end
		done2 = true
		if guiObject then guiObject.Visible = false end
		if options.onSkip and not flag then
			flag = true
			pcall(options.onSkip)
		end
		pcall(reveal.SkipBeats, reveal)
	end
	local isQuick = HatchCineConfig.IsQuick(hatch)
	local v6 = v5 and (quick or not isQuick and autoSkipWanted(hatch))
	local v7 = v6 and isRepeat

	if v5 then
		guiObject = skipButton(gui, uiScale, function()
			if session.cancelled then return end
			if not done and elapsed >= duration and elapsed < skipUntil then
				flag2 = true
				doSkip(nil)
				return
			end
			if (isRepeat or hasMutation) and beatsRunning() then
				flag2 = true
				skipBeats()
			end
		end)
	end
	local function autoSteps()
		if done or session.cancelled then return end
		if isQuick and elapsed >= HatchCineConfig.Pacing.QuickAt then
			doSkip("quick")
			return
		end
		if v6 and elapsed >= duration and elapsed < skipUntil then
			doSkip(quick and "quick" or nil)
		end
	end

	local sceneSpeed = HatchCineConfig.SceneSpeed(scene, hatch)
	local flag3 = false
	RunService:UnbindFromRenderStep("HatchCineStep")
	RunService:BindToRenderStep("HatchCineStep", Enum.RenderPriority.Camera.Value + 1, function(dt)
		if session.cancelled then return end
		dt = math.min(dt, 0.05)

		local debugCineHoldAt = if RunService:IsStudio() then LocalPlayer:GetAttribute("DebugCineHoldAt") else nil
		if type(debugCineHoldAt) == "number" and debugCineHoldAt <= elapsed then dt = 0 end
		if debugCineHoldAt ~= nil then
			local success, StrikeFx = pcall(require, script:FindFirstChild("StrikeFx"))
			if success and StrikeFx then
				StrikeFx.Hold = type(debugCineHoldAt) == "number" and debugCineHoldAt <= elapsed or nil
			end
		end
		if sceneSpeed ~= 1 and not done and elapsed < (cfg.Hatch or 0) then dt *= sceneSpeed end
		elapsed += dt
		autoSteps()
		if (v7 or flag2 and hasMutation) and not done2 and beatsRunning() then
			skipBeats()
		end
		if guiObject then
			guiObject.Visible = not done and elapsed >= duration and elapsed < skipUntil - 0.2 and not isQuick
				or (isRepeat or hasMutation) and not flag2 and not done2 and beatsRunning()
		end
		local v
		if done or flag3 or elapsed >= (cfg.BarsUntil or cfg.Hatch - 0.15) or elapsed < (cfg.JumpStart or 0.15) then
			v = 0
		else
			v = 1
		end

		if v == 0 and elapsed >= (cfg.JumpStart or 0.15) and not session.throwBarsEnded then
			session.throwBarsEnded = true
			pcall(CinematicOverlay.EndThrowBars, 0.35)
		end
		sum2 += (v - sum2) * (1 - math.exp(-dt * (v > sum2 and 4.5 or 7)))
		for _, frame in ipairs(frames) do
			frame.Size = UDim2.fromScale(1, (cineCam.reduced and 1 or sum2) * 0.11)
			frame.BackgroundTransparency = 1 - sum2
		end
		local success, result = pcall(object.Step, object, elapsed, dt)
		if not success and not flag3 then
			flag3 = true
			warn("[HatchCine] scene error, jumping to the reveal:", result)
			pcall(object.Skip, object)
		end
	end)
	maid:Add(function() RunService:UnbindFromRenderStep("HatchCineStep") end)

	while not session.cancelled do
		local revealCard = gui:FindFirstChild("RevealCard", true)
		local countStartedAt = revealCard and revealCard:GetAttribute("CountStartedAt")
		if type(countStartedAt) == "number" and os.clock() - countStartedAt >= 0.2 then
			break
		end

		local success4, result4 = pcall(object.Busy, object)
		if
			cfg.Claim <= elapsed and (not success4 or not result4 or cfg.Claim + 8 <= elapsed)
			or (done or flag3)
				and v4
				and v4 + (v6 and 0.6 or 0.9) <= elapsed
				and (not beatsRunning() or v4 + 20 <= elapsed)
			or cfg.Claim + 20 <= elapsed
		then
			break
		end

		if flag3 and not v4 then v4 = elapsed end
		task.wait()
	end
	if session.cancelled then return false end
	local result4 = ClaimPrompt.Show({ minDelay = if v6 and done then 0.3 else 0.4 })
	maid:Add(function() pcall(result4.Destroy) end)
	local result5 = result4.Wait()
	if session.cancelled then return false end
	CineAudio.Play("Claim", { vol = 1.3 })
	pcall(object.EndFx, object)

	local revealCard = gui:FindFirstChild("RevealCard", true)
	local children = revealCard and revealCard:GetChildren() or {}
	local oddsTease = gui:FindFirstChild("OddsTease", true)
	if oddsTease then
		oddsTease:SetAttribute("Claimed", true)
		table.insert(children, oddsTease)
	end
	for _, child in ipairs(children) do
		local childUiScale = child:FindFirstChildOfClass("UIScale")
		if childUiScale then
			TweenService:Create(childUiScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Scale = 0,
			}):Play()
		end
	end
	task.wait(0.3)
	if session.cancelled then return false end

	if options.onCover then task.spawn(options.onCover) end
	task.wait((options.coverLead or 0.25) + 0.05)
	if session.cancelled then return false end
	HatchCine._finish(session, false)
	return result5
end

function HatchCine._finish(state, flag: boolean)
	if not state or state.done then return end
	state.done = true
	state.cancelled = true
	if state.sfx then pcall(state.sfx.StopAll, state.sfx, if flag then 0.15 else 0.8) end

	local sfx = state.sfx
	if sfx and not flag then
		for index, item in ipairs(state.maid.items) do
			if item == sfx then
				table.remove(state.maid.items, index)
				break
			end
		end

		task.delay(1.2, function() pcall(sfx.Destroy, sfx) end)
	end
	state.maid:Clean()
	if currentState == state then currentState = nil end
end

function HatchCine.Cancel()
	if currentState then HatchCine._finish(currentState, true) end
	currentState = nil
end

function HatchCine.IsPlaying(): boolean
	return currentState ~= nil and currentState.running == true and not currentState.cancelled
end

task.defer(function() pcall(function() require(v.EggStrikeCosmic).Preload() end) end)
return HatchCine