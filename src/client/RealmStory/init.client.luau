local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")
if Workspace:GetAttribute("Dimension") == "Corruption" then return end
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Util = require(LocalPlayer.PlayerScripts:WaitForChild("DimensionCrossingClient"):WaitForChild("Util"))
local Shared = ReplicatedStorage:WaitForChild("Shared")
local RealmGate = require(Shared:WaitForChild("RealmGate"))
local GateChains = require(Shared:WaitForChild("GateChains"))
local RealmMoments = require(Shared:WaitForChild("RealmMoments"))
local OwnerConfig = require(Shared:WaitForChild("OwnerConfig"))
local realmStory = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("RealmStory")

local isStudio = RunService:IsStudio()
local DuelWorld = require(script:WaitForChild("DuelWorld"))
local v
local function modules()
	if v then return v end
	local DuelBody = require(script:WaitForChild("DuelBody"))
	local duelClash = require(script:WaitForChild("DuelClash"))(DuelBody)
	local duelScript = require(script:WaitForChild("DuelScript"))(DuelBody)
	local duelCam = require(script:WaitForChild("DuelCam"))(DuelBody, duelScript)
	v = {
		B = DuelBody,
		S = duelScript,
		Stage = require(script:WaitForChild("DuelStage"))(DuelBody, duelClash, duelScript, duelCam),
		Fx = require(script:WaitForChild("DuelFx")),
		Sound = require(script:WaitForChild("DuelSound")),
		Music = require(script:WaitForChild("DuelMusic")),
	}
	return v
end

local function isSword(model): boolean?
	return model:IsA("Model") and model:FindFirstChild("Handle") and model:FindFirstChild("Energy") ~= nil
end
local function takeSword(instance, object, parent)
	local foundDescendant
	for _, descendant in ipairs(instance:GetDescendants()) do
		if isSword(descendant) then
			foundDescendant = descendant
			break
		end
	end

	if not foundDescendant then return nil end
	local duelSword = foundDescendant:Clone()
	foundDescendant:Destroy()
	CollectionService:RemoveTag(duelSword, "StoryGreatsword")
	duelSword.Name = "DuelSword"
	local handle = duelSword.Handle
	local descendants = {}
	local localCFrames = {}
	for _, descendant in ipairs(duelSword:GetDescendants()) do
		if descendant:IsA("WeldConstraint") or descendant:IsA("JointInstance") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored, descendant.CanCollide, descendant.CanQuery, descendant.CanTouch = true, false, false, false
			table.insert(descendants, descendant)
			table.insert(localCFrames, handle.CFrame:ToObjectSpace(descendant.CFrame))
		end
	end
	duelSword.Parent = parent
	object:Add(duelSword)
	local v = { model = duelSword, shown = nil }
	function v.set(value)
		local cframes = table.create(#localCFrames)
		for i, localCFrame in ipairs(localCFrames) do
			cframes[i] = value * localCFrame
		end
		Workspace:BulkMoveTo(descendants, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
	function v.show(shown)
		if v.shown ~= shown then
			v.shown = shown
			for _, descendant in ipairs(descendants) do
				if descendant.Name ~= "Handle" then
					descendant.LocalTransparencyModifier = if shown then 0 else 1
				end
			end
		end
	end
	return v
end

local function makeActor(p, instance, p2)
	local clones = {}
	for _, billboardGui in ipairs(instance:GetDescendants()) do
		if billboardGui:IsA("BillboardGui") and billboardGui.Parent:IsA("BasePart") then
			table.insert(clones, billboardGui:Clone())
			billboardGui.Parent:SetAttribute("DuelGui", #clones)
		end
	end
	local v, v2 = p.new(instance, p2)
	if not v then return nil, v2 end
	v.guis = {}
	for _, light in ipairs(v.model:GetDescendants()) do
		local duelGui = light:GetAttribute("DuelGui")
		if duelGui and clones[duelGui] then
			clones[duelGui].Enabled = false
			clones[duelGui].Parent = light
			table.insert(v.guis, clones[duelGui])
		end
		if light:IsA("Light") then
			table.insert(v.guis, light)
			light.Enabled = false
		end
	end
	function v:Vis(shownNow)
		if self.shownNow == shownNow then return end
		self.shownNow = shownNow
		if shownNow then
			self:Show()
		else
			self:Hide()
		end
		for _, v in ipairs(self.guis) do
			v.Enabled = shownNow
		end
	end
	return v
end

local function plainJoints(instance)
	for _, animationConstraint in ipairs(instance:GetDescendants()) do
		if animationConstraint:IsA("AnimationConstraint") then
			for _, key in ipairs({ "Attachment0", "Attachment1" }) do
				local entry = animationConstraint[key]
				if entry and entry.Parent and not entry.Parent:IsA("BasePart") then
					local cframe, parent = entry.CFrame, entry.Parent
					while parent and parent:IsA("Attachment") do
						cframe = parent.CFrame * cframe
						parent = parent.Parent
					end
					if parent and parent:IsA("BasePart") then
						local duelJoint = Instance.new("Attachment")
						duelJoint.Name = "DuelJoint"
						duelJoint.CFrame = cframe
						duelJoint.Parent = parent
						animationConstraint[key] = duelJoint
					end
				end
			end
		end
	end
end

local function trueGrip(p)
	for _, v in ipairs({ "Left", "Right" }) do
		local entry = p.J[v .. "Wrist"]
		local part = p.parts[v .. "Hand"]
		if not entry or not part then
			continue
		end
		local gripLocal, halfSize = entry.gripLocal, part.Size * 0.5
		local vector3 = Vector3.new(
			math.clamp(gripLocal.X, -halfSize.X * 0.55, halfSize.X * 0.55),
			math.clamp(gripLocal.Y, -halfSize.Y, halfSize.Y),
			math.clamp(gripLocal.Z, -halfSize.Z * 0.55, halfSize.Z * 0.55)
		)
		if (vector3 - gripLocal).Magnitude > 0.02 then
			entry.gripLocal = vector3
			entry.gripDrop = (entry.C1.Position - vector3).Magnitude
		end
	end
end

local function wardrobe(p)
	local list = {}
	for _, extra in ipairs(p.extras or {}) do
		local part = extra.part
		local accessory = part:FindFirstAncestorOfClass("Accessory")
		if
			accessory
			and accessory.AccessoryType ~= Enum.AccessoryType.Hair
			and not part:FindFirstChildWhichIsA("WrapLayer")
		then
			local halfSize, vector3 = part.Size * 0.5, Vector3.zero

			for i = -1, 1, 2 do
				for j = -1, 1, 2 do
					for k = -1, 1, 2 do
						local vector = extra.off * Vector3.new(halfSize.X * i, halfSize.Y * j, halfSize.Z * k)
						vector3 = Vector3.new(
							math.max(vector3.X, math.abs(vector.X)),
							math.max(vector3.Y, vector.Y),
							math.max(vector3.Z, math.abs(vector.Z))
						)
					end
				end
			end

			local isHead = extra.body == "Head"
			if if isHead then vector3.X > 1.75 or vector3.Y > 3.1 or vector3.Z > 2 else vector3.X > 1.75 or vector3.Y > 3.4 or vector3.Z > 2.1 then
				local fx = {}
				for _, descendant in ipairs(part:GetDescendants()) do
					if
						(
							descendant:IsA("ParticleEmitter")
							or descendant:IsA("Beam")
							or descendant:IsA("Trail")
							or descendant:IsA("Fire")
							or descendant:IsA("Smoke")
							or descendant:IsA("Sparkles")
							or descendant:IsA("Light")
						)
						and descendant.Enabled
					then
						table.insert(fx, descendant)
					end
				end
				table.insert(list, {
					part = part,
					r = math.max(halfSize.X, halfSize.Y, halfSize.Z),
					v = 0,
					out = false,
					fx = fx,
					on = true,
				})
			end
		end
	end
	return function(flag, p, p2, p3, p4)
		for _, item in ipairs(list) do
			local offset = p.Position - item.part.Position
			local magnitude = math.max(offset.Magnitude, 0.1)
			local ratio = math.atan(item.r / magnitude) / math.rad(p2 / 2)
			local v = -p3.LookVector:Dot(offset / magnitude)
			local v2 = if item.out then 0.85 else 1
			item.out = ratio > v2 * 1.05 or v > v2 * 0.3 and ratio > v2 * 0.32
			item.v = math.clamp(item.v + (if item.out then p4 else -p4) / 0.1, 0, 1)
			if flag then
				item.part.LocalTransparencyModifier = item.v
				local on = item.v < 0.5
				if on ~= item.on then
					item.on = on
					for _, v3 in ipairs(item.fx) do
						v3.Enabled = on
					end
				end
			end
		end
	end
end
local function sizedCharacter(instance, _)
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	local archivable = instance.Archivable
	instance.Archivable = true
	local clone = instance:Clone()
	instance.Archivable = archivable
	for _, descendant in ipairs(clone:GetDescendants()) do
		if
			descendant:IsA("LuaSourceContainer")
			or descendant:IsA("Sound")
			or descendant:IsA("ForceField")
			or descendant:IsA("Tool")
		then
			descendant:Destroy()
		end
	end
	pcall(plainJoints, clone)
	local y = humanoid.HipHeight + humanoidRootPart.Size.Y / 2
	local clamped = math.clamp(3.13 / math.max(y, 0.5), 0.6, 1.7)
	if math.abs(clamped - 1) > 0.03 then clone:ScaleTo(clone:GetScale() * clamped) end
	return clone, y, clamped
end

local function standIn(instance)
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local description = humanoid and humanoid:GetAppliedDescription() or Instance.new("HumanoidDescription")
	for _, key in ipairs({ "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }) do
		description[key] = 0
	end
	description.HeightScale = 1
	description.WidthScale = 1
	description.DepthScale = 1
	description.HeadScale = 1
	description.BodyTypeScale = 0
	description.ProportionScale = 0
	return Players:CreateHumanoidModelFromDescriptionAsync(description, Enum.HumanoidRigType.R15)
end

local function quietWorld(maid)
	local function near(position): boolean
		return position.X > -170 and position.X < 170 and position.Z > -60 and position.Z < 130
	end
	local list = {}
	local function mute(p)
		if p.Enabled then
			p.Enabled = false
			table.insert(list, p)
		end
	end
	for _, descendant in ipairs(PlayerGui:GetDescendants()) do
		if descendant:IsA("BillboardGui") or descendant:IsA("SurfaceGui") then
			mute(descendant)
		end
	end
	local count = 0
	for _, billboardGui in ipairs(Workspace:GetDescendants()) do
		count += 1
		if billboardGui:IsA("BillboardGui") then
			local adornee = billboardGui.Adornee or billboardGui.Parent
			if
				adornee
				and (
					adornee:IsA("BasePart") and near(adornee.Position)
					or adornee:IsA("Attachment") and near(adornee.WorldPosition)
				)
			then
				mute(billboardGui)
			end
		end

		if count % 6000 == 0 then task.wait() end
	end
	maid:Add(function()
		for _, item in ipairs(list) do
			item.Enabled = true
		end
	end)
	local enabled = ProximityPromptService.Enabled
	ProximityPromptService.Enabled = false
	maid:Add(function() ProximityPromptService.Enabled = enabled end)

	pcall(function() StarterGui:SetCore("ResetButtonCallback", false) end)
	maid:Add(function() pcall(function() StarterGui:SetCore("ResetButtonCallback", true) end) end)
end

local list = { { "Map", "Lobby", "AstralHost" } }
local function arena()
	local result = {}
	for _, list2 in ipairs(list) do
		local instance = Workspace
		for _, childName in ipairs(list2) do
			instance = instance and instance:FindFirstChild(childName)
		end
		if instance then table.insert(result, instance) end
	end
	return result
end

local function hideOthers(maid)
	local valuesByKey = {}
	local descendantSet = {}
	local list = {}
	local count = 0
	local function find()
		table.clear(list)
		local petPlots = Workspace:FindFirstChild("PetPlots")
		for _, instance in ipairs(petPlots and petPlots:GetChildren() or {}) do
			local contents = instance:FindFirstChild("Contents")
			for _, v in ipairs(contents and contents:GetChildren() or {}) do
				if v.Name == "TrainingStation" or v.Name:find("Sign$") then
					table.insert(list, v)
				end
			end
		end
		local studioFakePlayers = isStudio and Workspace:FindFirstChild("StudioFakePlayers")
		if studioFakePlayers then table.insert(list, studioFakePlayers) end

		local placedPetsLocal = Workspace:FindFirstChild("PlacedPetsLocal")
		for _, v in ipairs(placedPetsLocal and placedPetsLocal:GetChildren() or {}) do
			table.insert(list, v)
		end
		for _, v in ipairs(arena()) do
			table.insert(list, v)
		end
	end
	local function parts(descendant)
		local value = valuesByKey[descendant]
		if not value or value.n ~= #descendant:GetChildren() then
			value = {
				n = #descendant:GetChildren(),
				list = {},
				fx = {},
				shade = if valuesByKey[descendant] then valuesByKey[descendant].shade else {},
			}
			local descendants = descendant:GetDescendants()
			table.insert(descendants, descendant)
			for _, descendant2 in ipairs(descendants) do
				if descendant2:IsA("BasePart") or descendant2:IsA("Decal") then
					table.insert(value.list, descendant2)
					descendantSet[descendant2] = true
					if descendant2:IsA("BasePart") and descendant2.CastShadow then
						descendant2.CastShadow = false
						table.insert(value.shade, descendant2)
					end
				elseif
					(
						descendant2:IsA("ParticleEmitter")
						or descendant2:IsA("Beam")
						or descendant2:IsA("Trail")
						or descendant2:IsA("Highlight")
						or descendant2:IsA("LayerCollector")
						or descendant2:IsA("Light")
					)
					and descendant2.Enabled
				then
					descendant2.Enabled = false
					table.insert(value.fx, descendant2)
				end
			end
			if valuesByKey[descendant] then
				for _, v in ipairs(valuesByKey[descendant].fx) do
					table.insert(value.fx, v)
				end
			end
			valuesByKey[descendant] = value
		end
		return value
	end
	maid:Add(function()
		for k in pairs(descendantSet) do
			k.LocalTransparencyModifier = 0
		end
		for _, value in pairs(valuesByKey) do
			for _, v in ipairs(value.fx) do
				v.Enabled = true
			end
			for _, v in ipairs(value.shade) do
				v.CastShadow = true
			end
		end
	end)
	return function()
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and player.Character then
				for _, item in ipairs(parts(player.Character).list) do
					item.LocalTransparencyModifier = 1
				end
			end
		end
		count -= 1
		if count <= 0 then
			count = 40
			find()
		end
		if count % 5 == 0 then
			for _, descendant in ipairs(list) do
				for _, item in ipairs(parts(descendant).list) do
					item.LocalTransparencyModifier = 1
				end
			end
		end
	end
end

local function clearLens(maid)
	local childSet = {}
	maid:Add(function()
		for k in pairs(childSet) do
			if k.Parent then k.Enabled = true end
		end
	end)
	return function()
		for _, instance in ipairs({ game:GetService("Lighting"), Workspace.CurrentCamera }) do
			for _, child in ipairs(instance:GetChildren()) do
				if (child:IsA("BlurEffect") or child:IsA("DepthOfFieldEffect")) and child.Enabled then
					childSet[child] = true
					child.Enabled = false
				end
			end
		end
	end
end

local FredokaOne = Enum.Font.FredokaOne
local function skip(maid, _, onActivated)
	if not OwnerConfig.IsOwnerUserId(LocalPlayer.UserId) then return end
	local realmStorySkip = Instance.new("ScreenGui")
	realmStorySkip.Name = "RealmStorySkip"
	realmStorySkip.ResetOnSpawn = false
	realmStorySkip.DisplayOrder = 8600
	realmStorySkip.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	realmStorySkip:SetAttribute("CrossingGui", true)
	local skip2 = Instance.new("TextButton")
	skip2.Name = "Skip"
	skip2.AnchorPoint = Vector2.new(1, 0)
	skip2.Position = UDim2.new(1, -18, 0, 16)
	skip2.Size = UDim2.fromOffset(118, 46)
	skip2.AutoButtonColor = true
	skip2.BackgroundColor3 = Color3.fromRGB(26, 20, 40)
	skip2.BackgroundTransparency = 0.25
	skip2.Font = FredokaOne
	skip2.TextSize = 24
	skip2.TextColor3 = Color3.new(1, 1, 1)
	skip2.Visible = false
	local success, result = pcall(function() return require(Shared.PadKit).On() end)
	skip2.Text = success and result and "SKIP (B)" or "SKIP"
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 12)
	uiCorner.Parent = skip2
	local uiStroke = Instance.new("UIStroke")
	local color = Color3.fromRGB(196, 150, 255)
	local border = Enum.ApplyStrokeMode.Border
	uiStroke.Color = color
	uiStroke.Thickness = 2.5
	uiStroke.Transparency = 0.3
	uiStroke.ApplyStrokeMode = border
	uiStroke.Parent = skip2
	skip2.Parent = realmStorySkip
	realmStorySkip.Parent = PlayerGui
	maid:Add(realmStorySkip)
	task.delay(1.6, function()
		if skip2.Parent then skip2.Visible = true end
	end)
	maid:Add(skip2.Activated:Connect(onActivated))
	maid:Add(UserInputService.InputBegan:Connect(function(input)
		if skip2.Visible and input.KeyCode == Enum.KeyCode.ButtonB then onActivated() end
	end))
end

local v2
local debounce = false
local count = 0
local fn
local v3
local flag = false
local function engine()
	v2 = v2 or require(script:WaitForChild("StoryPlay"))({
		U = Util, World = DuelWorld, modules = modules, takeSword = takeSword, makeActor = makeActor, trueGrip = trueGrip, plainJoints = plainJoints,
		sizedCharacter = sizedCharacter, standIn = standIn, wardrobe = wardrobe,
		quietWorld = quietWorld, hideOthers = hideOthers, clearLens = clearLens, skip = skip, wait = function()
			return fn == nil or fn()
		end,
	}, script)
	return v2
end
local function castNow(duration, callback): Instance?
	local realmStoryCast = PlayerGui:FindFirstChild("RealmStoryCast")
	if not realmStoryCast then realmStory:FireServer("fetch") end
	local startTime = os.clock()
	while os.clock() - startTime < duration do
		local playerGuiRealmStoryCast = PlayerGui:FindFirstChild("RealmStoryCast")
		if
			playerGuiRealmStoryCast
			and #playerGuiRealmStoryCast:GetDescendants() >= (playerGuiRealmStoryCast:GetAttribute("Count") or 1)
		then
			return playerGuiRealmStoryCast
		end
		if callback and not callback() then return nil end
		task.wait(0.1)
	end
	return nil
end
local function letGo()
	Workspace:SetAttribute("GateHeld", nil)
end

local function perform(kind: string, p, callback)
	if debounce then return end
	debounce = true
	local kind2 = "no cast"
	local v = false
	local success, result = pcall(function()
		local realmStoryCast = castNow(if p then 20 else 30, callback)
		if not realmStoryCast then return end
		realmStoryCast:SetAttribute("Scene", kind == "short" and "awakening_short" or "awakening")
		realmStoryCast:SetAttribute("CanSkip", p == true)

		fn = function(): boolean
			if callback and not callback() then
				if not p and v3 and os.clock() - v3 > 180 and not flag then
					flag = true
					letGo()
				end

				return false
			end
			GateChains.Reset()
			Workspace:SetAttribute("GateHeld", true)
			LocalPlayer:SetAttribute("RealmStoryOn", true)
			return true
		end
		kind2, v = engine()(realmStoryCast)
	end)
	fn = nil
	if not success then
		warn("[RealmStory] " .. tostring(result))
		kind2 = "error"
	end
	LocalPlayer:SetAttribute("RealmStoryOn", nil)
	if kind2 == "finished" or kind2 == "skipped" then
		if GateChains.Has("last") then GateChains.Break("last", 1) end
		letGo()
		if kind2 == "skipped" and not p then LocalPlayer:SetAttribute("RealmCard", "unlocked") end
		if p then
			realmStory:FireServer("bye")
		else
			realmStory:FireServer("done")
		end
	else
		count += 1
		realmStory:FireServer(v and "broken" or "bye")
		if p or count >= 2 then
			letGo()
		end
	end

	debounce = false
	return kind2
end

local function waiting(): boolean
	return LocalPlayer:GetAttribute("RealmFinale") == "wait" and count < 2
end
local v4 = 0
local function hold()
	if RealmGate.Loaded() and RealmGate.Mine() and waiting() and not flag and not debounce then
		if Workspace:GetAttribute("GateHeld") ~= true then
			Workspace:SetAttribute("GateHeld", true)
		end
	elseif not debounce and Workspace:GetAttribute("GateHeld") == true then
		letGo()
	end
end
LocalPlayer:GetAttributeChangedSignal("RealmFinale"):Connect(hold)
ReplicatedStorage:GetAttributeChangedSignal("Realm2State"):Connect(hold)
task.spawn(function()
	while true do
		local hasRealmHandOver = PlayerGui:FindFirstChild("RealmHandOver") ~= nil
		task.wait(if hasRealmHandOver then 0.03 else 0.25)
		hold()
		local v = waiting()
			and not debounce
			and RealmGate.State() == "open"
			and RealmGate.Mine()
			and not LocalPlayer:GetAttribute("RealmShowOn")
		if
			waiting()
			and RealmGate.Mine()
			and LocalPlayer:GetAttribute("RealmShowOn")
			and not PlayerGui:FindFirstChild("RealmStoryCast")
			and not debounce
		then
			realmStory:FireServer("fetch")
			task.wait(1)
			pcall(function()
				engine()
				modules()
			end)
		end
		if v then
			local hasRealmShowSeen = LocalPlayer:GetAttribute("RealmShowSeen") ~= nil
			v3 = v3 or os.clock()
			v4 = if RealmMoments.Free() then v4 + 0.25 else 0
			if v4 >= (if hasRealmHandOver then 0.25 elseif hasRealmShowSeen then 0.25 else 2) then
				v4 = 0
				perform(hasRealmShowSeen and "short" or "full", false, RealmMoments.Free)
			end

			if os.clock() - v3 > 180 and not debounce then
				flag = true
				hold()
			end
		elseif not debounce then
			v4 = 0
		end
	end
end)
LocalPlayer:GetAttributeChangedSignal("RealmReplay"):Connect(function()
	if not LocalPlayer:GetAttribute("RealmReplay") then return end
	LocalPlayer:SetAttribute("RealmReplay", nil)
	if RealmGate.CanEnter() and not debounce then task.spawn(perform, "full", true, nil) end
end)
if isStudio then
	LocalPlayer:GetAttributeChangedSignal("RealmStoryTest"):Connect(function()
		local realmStoryTest = LocalPlayer:GetAttribute("RealmStoryTest")
		if not realmStoryTest then return end
		LocalPlayer:SetAttribute("RealmStoryTest", nil)
		LocalPlayer:SetAttribute("RealmStoryOut", "running")
		task.spawn(function()
			local result = perform(realmStoryTest, true, nil)
			LocalPlayer:SetAttribute("RealmStoryOut", tostring(result))
		end)
	end)
end