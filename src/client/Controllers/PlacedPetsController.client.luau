local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local PlotRoam = require(Shared:WaitForChild("PlotRoam"))
local PetAnimator = require(Shared:WaitForChild("PetAnimator"))

local CreatureScale = require(Shared:WaitForChild("CreatureScale"))
local VisualMutation = require(Shared:WaitForChild("VisualMutation"))
local CreatureFxConfig = require(Shared:WaitForChild("CreatureFxConfig"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local Assets = ReplicatedStorage:WaitForChild("Assets")
local PlacePet = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("PlacePet")

local LocalPlayer = Players.LocalPlayer
local CurrentCamera = Workspace.CurrentCamera

local placedPetsLocal = Instance.new("Folder")
placedPetsLocal.Name = "PlacedPetsLocal"
placedPetsLocal.Parent = Workspace

local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end
local function smooth(p: number)
	p = clamp01(p)
	return p * p * (3 - p * 2)
end
local function lerpAngle(p: number, p2: number, p3: number): number
	local v = (p2 - p + math.pi) % (2 * math.pi) - math.pi
	return p + v * p3
end
local function angleDiff(a: number, b: number): number
	return (b - a + math.pi) % (2 * math.pi) - math.pi
end
local function hashString(name: string)
	local v = 5381
	for i = 1, #name do
		v = (v * 33 + string.byte(name, i)) % 2147483647
	end
	return v
end

local function modelSpace(cframe: CFrame, position: Vector3): Vector3
	return cframe:PointToObjectSpace(position)
end

local function finishLegs(limbs)
	local bySide = { [1] = {}, [-1] = {} }
	for _, limb in ipairs(limbs) do
		if limb.kind == "leg" then table.insert(bySide[limb.side], limb) end
	end
	for i, list in pairs(bySide) do
		table.sort(list, function(a, b) return a.pivot.Z < b.pivot.Z end)
		for j, item in ipairs(list) do
			item.phase = (j - 1 + (i > 0 and 0 or 1)) % 2 * math.pi
		end
	end
end

local function buildRig(model, y: number)
	local pivot = model:GetPivot()
	local primaryPart = model.PrimaryPart
	local limbs = {}
	local byPart = {}
	local partSet = {}

	local motor6Ds = {}
	if primaryPart then
		for _, motor6D in ipairs(model:GetDescendants()) do
			if motor6D:IsA("Motor6D") and motor6D.Part0 == primaryPart and motor6D.Part1 then
				table.insert(motor6Ds, motor6D)
			end
		end
	end

	if primaryPart and #motor6Ds > 0 then
		local bonesByName = {}
		for _, bone in ipairs(primaryPart:GetDescendants()) do
			if bone:IsA("Bone") then bonesByName[bone.Name] = bone end
		end
		local function jointPos(name: string, part)
			local bone = bonesByName[name]
			return modelSpace(pivot, if bone then bone.WorldPosition else part.Position)
		end
		local valuesByKey = {}
		for _, motor6D in ipairs(motor6Ds) do
			local part1 = motor6D.Part1
			local name = part1.Name:gsub("_RigidMesh$", "")
			local parts = string.split(name, "_")
			local joint = string.lower(parts[#parts])
			local text = if #parts > 1 then table.concat(parts, "_", 1, #parts - 1) else ""
			local lowerName = string.lower(name)
			local lowerText = string.lower(text)
			local kind
			local v = ""
			if lowerName:find("wing") then
				kind = "wing"
				v = lowerName:find("left") and "L" or lowerName:find("right") and "R" or lowerText
			elseif lowerName:find("^tail") or lowerName:find("^stinger") then
				kind = "tail"
			elseif lowerText:find("mandible") then
				kind = "head"
			elseif joint == "neck" or joint == "head" or joint == "jaw" or lowerText:find("head") then
				kind = "head"
				v = lowerText
			elseif
				lowerText:find("front")
				or lowerText:find("rear")
				or lowerText:find("hind")
				or lowerText:find("back")
				or lowerText:find("^leg")
			then
				kind = "leg"
				v = lowerText
			end
			if kind then
				local text2 = kind .. "|" .. v
				local value = valuesByKey[text2]
				if not value then
					value = { kind = kind, side = 0, members = {} }
					valuesByKey[text2] = value
				end
				table.insert(value.members, { part = part1, name = name, joint = joint })
			end
		end
		for _, value in pairs(valuesByKey) do
			local v, foundMember, foundMember2
			for _, member in ipairs(value.members) do
				local joint = member.joint
				if
					(joint == "hip" or joint == "shoulder" or joint == "neck" or joint == "0")
					and (value.kind ~= "wing" or joint == "shoulder")
				then
					v = v or member
				end
				if joint == "knee" or value.kind == "leg" and joint == "elbow" then
					foundMember = member
				end
				if value.kind == "wing" and joint == "elbow" then foundMember2 = member end
			end
			if not v then
				local minValue = math.huge
				for _, member in ipairs(value.members) do
					local vector = jointPos(member.name, member.part)
					local sum = vector.X * vector.X + vector.Z * vector.Z
					if sum < minValue then
						minValue = sum
						v = member
					end
				end
			end

			local pivot2 = jointPos(v.name, v.part)
			local limb = {
				kind = value.kind, side = if pivot2.X >= 0 then 1 else -1, phase = 0, pivot = pivot2,
				knee = if foundMember then jointPos(foundMember.name, foundMember.part) else nil,
				outer = if foundMember2 then jointPos(foundMember2.name, foundMember2.part) else nil,
				legLen = math.max(pivot2.Y, 0.2),
			}
			table.insert(limbs, limb)
			local len = #limbs
			for _, member in ipairs(value.members) do
				byPart[member.part] = len
				local joint = member.joint
				if
					value.kind == "leg"
					and (joint == "knee" or joint == "elbow" or joint == "paw" or joint == "foot")
				then
					partSet[member.part] = true
				end
				if value.kind == "wing" and joint ~= "shoulder" then partSet[member.part] = true end
			end
		end
	else
		local function kindOf(name: string): string?
			if name:find("Leg") then return "leg" end
			if name:find("^Head") then return "head" end
			if name:find("^Tail") then return "tail" end
			if name:find("^Wing") then return "wing" end
			return nil
		end
		local list = {}
		for _, model2 in ipairs(model:GetDescendants()) do
			if model2:IsA("Model") and model2.Name:find("_Pivot") then
				local kind = kindOf(model2.Name)
				local found = false
				local parent = model2.Parent
				while parent and parent ~= model do
					if parent:IsA("Model") and kindOf(parent.Name) then
						found = true
						break
					end

					parent = parent.Parent
				end
				if kind and not found then table.insert(list, { model = model2, kind = kind }) end
			end
		end
		local models = {}
		for _, model2 in ipairs(model:GetDescendants()) do
			if model2:IsA("Model") and model2.Name:find("_Pivot") and not kindOf(model2.Name) then
				table.insert(models, model2)
			end
		end
		for _, item in ipairs(list) do
			local cframe, size = item.model:GetBoundingBox()
			local vector = modelSpace(pivot, cframe.Position)

			local vector3
			if item.kind == "leg" then
				vector3 = Vector3.new(vector.X, vector.Y + size.Y / 2, vector.Z)
			elseif item.kind == "head" then
				vector3 = Vector3.new(vector.X, vector.Y - size.Y * 0.3, vector.Z + size.Z * 0.35)
			elseif item.kind == "tail" then
				vector3 = Vector3.new(vector.X, vector.Y, vector.Z - math.sign(vector.Z) * size.Z / 2)
			else
				vector3 = Vector3.new(vector.X - math.sign(vector.X) * size.X / 2, vector.Y + size.Y * 0.3, vector.Z)
			end

			table.insert(limbs, {
				kind = item.kind,
				side = if vector.X >= 0 then 1 else -1,
				phase = 0,
				pivot = vector3,
				legLen = math.max(vector3.Y, 0.2),
			})
			local len = #limbs
			for _, part in ipairs(item.model:GetDescendants()) do
				if part:IsA("BasePart") then byPart[part] = len end
			end
			if item.kind == "head" then
				local cframe2, size2 = item.model:GetBoundingBox()
				for _, model2 in ipairs(models) do
					local boundingBox = model2:GetBoundingBox()
					local localPoint = cframe2:PointToObjectSpace(boundingBox.Position)
					if
						math.abs(localPoint.X) <= size2.X * 0.6 + 0.1
						and math.abs(localPoint.Y) <= size2.Y * 0.6 + 0.1
						and math.abs(localPoint.Z) <= size2.Z * 0.6 + 0.1
					then
						for _, part in ipairs(model2:GetDescendants()) do
							if part:IsA("BasePart") and not byPart[part] then byPart[part] = len end
						end
					end
				end
			end
		end
	end
	finishLegs(limbs)

	local rig = {
		parts = {},
		rest = {},
		limbOf = {},
		lower = {},
		limbs = limbs,
		stride = 1,
		amp = 0,
		cframes = {},
		hasWings = false,
	}
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "LabelAnchor" then
			table.insert(rig.parts, part)
			table.insert(rig.rest, pivot:ToObjectSpace(part.CFrame))
			table.insert(rig.limbOf, byPart[part] or 0)
			table.insert(rig.lower, partSet[part] == true)
			table.insert(rig.cframes, part.CFrame)
		end
	end

	local count, sum = 0, 0
	for _, limb in ipairs(limbs) do
		if limb.kind == "leg" then
			count += 1
			sum += limb.legLen
		end
		if limb.kind == "wing" then rig.hasWings = true end
	end
	rig.amp = if count == 0 then 0 elseif y < 3 then 0.45 else 0.34
	rig.stride = if count > 0 then math.max(0.6, rig.amp * 4 * (sum / count) * 0.9) else math.max(0.8, y * 0.6)
	return rig
end

local function applyPose(rig, cframe: CFrame, flag: boolean, p: number, p2: number, ry: number, now: number, p3: number)
	local cframes = {}
	local cframes2 = {}
	if flag then
		for i, limb in ipairs(rig.limbs) do
			local pivot = limb.pivot
			local cframe2 = CFrame.identity
			local cframe3
			if limb.kind == "leg" then
				local angle = p2 + limb.phase
				cframe2 = CFrame.Angles(math.sin(angle) * rig.amp * p, 0, 0)
				local product = math.max(0, math.cos(angle)) * p
				if limb.knee then
					local knee = limb.knee
					cframe3 = CFrame.new(knee) * CFrame.Angles(-product * 0.75, 0, 0) * CFrame.new(-knee)
				else
					cframe2 = CFrame.new(0, product * 0.12 * limb.legLen, 0) * cframe2
				end
			elseif limb.kind == "head" then
				cframe2 = CFrame.Angles(math.sin(now * 1.3) * 0.03 + math.sin(p2 * 2) * 0.04 * p, ry, 0)
			elseif limb.kind == "tail" then
				cframe2 = CFrame.Angles(0, math.sin(now * (p * 1.6 + 1.6)) * (p * 0.1 + 0.16), 0)
			elseif limb.kind == "wing" then
				cframe2 = CFrame.Angles(0, 0, limb.side * p3)
				if limb.outer then
					local outer = limb.outer
					cframe3 = CFrame.new(outer) * CFrame.Angles(0, 0, limb.side * p3 * 0.6) * CFrame.new(-outer)
				end
			end
			cframes[i] = CFrame.new(pivot) * cframe2 * CFrame.new(-pivot)
			cframes2[i] = cframe3
		end
	end
	local parts = rig.parts
	local rest = rig.rest
	local limbOf = rig.limbOf
	local lower = rig.lower
	local rigCFrames = rig.cframes
	for i = 1, #parts do
		local entry = limbOf[i]
		if flag and entry > 0 then
			local cframe2 = cframes[entry]
			local cframe3 = cframes2[entry]
			if cframe3 and lower[i] then cframe2 *= cframe3 end
			rigCFrames[i] = cframe * cframe2 * rest[i]
		else
			rigCFrames[i] = cframe * rest[i]
		end
	end
	Workspace:BulkMoveTo(parts, rigCFrames, Enum.BulkMoveMode.FireCFrameChanged)
end

local function cloneModel(childName: string, flag: boolean?)
	local pets = Assets:FindFirstChild("Pets")
	local model = pets and pets:FindFirstChild(childName)
	if not model or not model:IsA("Model") then return nil end
	local clone = model:Clone()
	local isAnimated = flag == true and PetAnimator.IsAnimated(clone)
	for _, descendant in ipairs(clone:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		elseif descendant:IsA("BaseScript") or descendant:IsA("AnimationController") and not isAnimated then
			descendant:Destroy()
		end
	end
	return clone
end

local statesByMarker = {}

local function nextStep(data, data2)
	local v = data2.k + 1
	local random = Random.new(data.seed + v * 7919)
	local idle = 2.2 + random:NextNumber() * 1.8
	local toX, toZ = data2.toX, data2.toZ
	local toX2, toZ2 = toX, toZ
	if data.roams then
		local max = math.max(1.5, data.speed * (9 - idle - 2.6 - 0.5))
		for _ = 1, 10 do
			local angle = random:NextNumber() * math.pi * 2
			local number = random:NextNumber(math.min(1.5, max), max)
			local sum = toX + math.cos(angle) * number
			local sum2 = toZ + math.sin(angle) * number
			if PlotRoam.PathClear(data.area, data.obstacles, toX, toZ, sum, sum2, data.r) then
				toX2 = sum
				toZ2 = sum2
				break
			end
		end
	end
	local difference, difference2 = toX2 - toX, toZ2 - toZ
	local dist = math.sqrt(difference * difference + difference2 * difference2)
	local yawTo = if dist > 0.05 then math.atan2(-difference, -difference2) else data2.yawTo
	local turn = math.clamp(math.abs(angleDiff(data2.yawTo, yawTo)) * (data.h * 0.05 + 0.45), 0.5, 2.6)
	return {
		k = v,
		fromX = toX,
		fromZ = toZ,
		toX = toX2,
		toZ = toZ2,
		idle = idle,
		yawFrom = data2.yawTo,
		yawTo = yawTo,
		dist = dist,
		turn = turn,
	}
end

local list = {}
local function bonusFactor(marker)
	return (if marker and marker:GetAttribute("Starheart") then 1.5 else 1)
		* (if marker and marker:GetAttribute("Sunbloom") then require(Shared.Farm).BloomMultiplier else 1)
end
local function refreshRiftPlates(player)
	for i = #list, 1, -1 do
		local item = list[i]
		if not item.label.Parent or not item.pet.anchor or not item.pet.anchor.Parent then
			table.remove(list, i)
		elseif player == nil or item.owner == player then
			local displayMoneyPerSecond = PetConfig.GetDisplayMoneyPerSecond(item.pc, item.owner, item.bonus)*bonusFactor(item.pet.marker)
			item.label.Text =
				if displayMoneyPerSecond > 0 then "$" .. NumberFormat.Abbreviate(displayMoneyPerSecond) .. "/s" else ""
		end
	end
end
local function watchRiftRef(player)
	player:GetAttributeChangedSignal("RiftRefIncome"):Connect(function() refreshRiftPlates(player) end)
end
game:GetService("Players").PlayerAdded:Connect(watchRiftRef)
for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
	watchRiftRef(player)
end

local function makeLabel(pet)
	local pc = PetConfig.Get(pet.petId)
	local rarity = pc and PetConfig.GetRarity(pc.Rarity)
	local labelAnchor = Instance.new("Part")
	labelAnchor.Name = "LabelAnchor"
	labelAnchor.Size = Vector3.new(0.2, 0.2, 0.2)
	labelAnchor.Transparency = 1
	labelAnchor.Anchored = true
	labelAnchor.CanCollide = false
	labelAnchor.CanQuery = false
	labelAnchor.CanTouch = false
	labelAnchor.Parent = pet.model
	local petLabel = Instance.new("BillboardGui")
	petLabel.Name = "PetLabel"

	petLabel.Size = UDim2.fromOffset(190, 62)
	petLabel.SizeOffset = Vector2.new(0, 0.5)
	petLabel.AlwaysOnTop = false
	petLabel.LightInfluence = 0
	petLabel.MaxDistance = 260
	petLabel.Adornee = labelAnchor
	petLabel.ResetOnSpawn = false
	petLabel.Enabled = false
	local texts = {}
	local strokes = {}
	local function line(
		text: string,
		yScale: number,
		yScale2: number,
		textColor: Color3,
		textSize: number,
		thickness: number
	)
		local textLabel = Instance.new("TextLabel")
		textLabel.BackgroundTransparency = 1
		textLabel.Font = Enum.Font.FredokaOne
		textLabel.Text = text
		textLabel.TextColor3 = textColor
		textLabel.TextSize = textSize
		textLabel.TextTransparency = 1
		textLabel.Size = UDim2.fromScale(1, yScale2)
		textLabel.Position = UDim2.fromScale(0, yScale)
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Thickness = thickness
		uiStroke.Color = Color3.fromRGB(20, 18, 28)
		uiStroke.Transparency = 1
		uiStroke.Parent = textLabel
		textLabel.Parent = petLabel
		table.insert(texts, textLabel)
		table.insert(strokes, uiStroke)
	end
	local color = if rarity then rarity.Color else Color3.new(1, 1, 1)

	line(if pc then pc.DisplayName or pc.Name or pet.petId else "?", 0, 0.38, Color3.new(1, 1, 1), 21, 2)
	line(if rarity then string.upper(rarity.Id) else "", 0.38, 0.27, color:Lerp(Color3.new(1, 1, 1), 0.15), 15, 1.8)

	local player = pet.plot
		and game:GetService("Players"):GetPlayerByUserId(tonumber(pet.plot:GetAttribute("OwnerUserId")) or 0)

	local marker = pet.marker
	local instanceDisplayMoneyPerSecond
	if pc then
		instanceDisplayMoneyPerSecond = PetConfig.GetInstanceDisplayMoneyPerSecond(
			pc,
			marker and marker:GetAttribute("Size"),
			marker and marker:GetAttribute("Visual"),
			player,
			marker and marker:GetAttribute("Bonus")
		)
	else
		instanceDisplayMoneyPerSecond = 0
	end
	if marker and marker:GetAttribute("Starheart") then
		texts[1].Text = "★ " .. texts[1].Text
	end
	instanceDisplayMoneyPerSecond*=bonusFactor(marker)
	if marker and not PetConfig.IsRift(pc) then
		instanceDisplayMoneyPerSecond=marker:GetAttribute("Income") or instanceDisplayMoneyPerSecond
	end
	if marker and marker:GetAttribute("Sunbloom") then texts[1].Text="✿ "..texts[1].Text end
	line(
		if instanceDisplayMoneyPerSecond > 0 then "$" .. NumberFormat.Abbreviate(instanceDisplayMoneyPerSecond) .. "/s" else "",
		0.65,
		0.35,
		Color3.fromRGB(110, 255, 90),
		18,
		2
	)

	local clamped = math.clamp(pet.h / 6, 0.9, 1.7)
	local text, text2, text3 = texts[1], texts[2], texts[3]
	text.Visible = false
	if rarity then text2.Text = rarity.Id end
	text3.Position, text3.Size = UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.58)
	text2.Position, text2.Size = UDim2.fromScale(0, 0.58), UDim2.fromScale(1, 0.42)
	for i, text4 in ipairs(texts) do
		text4.TextScaled = true
		text4.TextTransparency = 0
		strokes[i].Transparency = 0
		strokes[i].Thickness = 2.4
	end
	petLabel.Size = UDim2.new(clamped * 4.2, 0, clamped * 2, 0)
	petLabel.SizeOffset = Vector2.new(0, 0.5)
	petLabel.MaxDistance = 160
	petLabel.AlwaysOnTop = true

	petLabel.Parent = labelAnchor
	pet.anchor = labelAnchor
	if pc and PetConfig.IsRift(pc) then
		table.insert(list, {
			pet = pet,
			label = texts[3],
			pc = pc,
			owner = player,
			bonus = marker and marker:GetAttribute("Bonus"),
		})
	end
	pet.label = petLabel
	pet.texts = texts
	pet.strokes = strokes
end

local function playVoice(_, _) end

local list2 = {}
local v

local fxSet = { eyes = true }
local dict = {}
local function bodyOnly(p)
	local list = dict[p]
	if not list then
		list = {}
		for _, plotEvent in ipairs(p.PlotEvents) do
			if fxSet[plotEvent.fx] then table.insert(list, plotEvent) end
		end
		dict[p] = list
	end
	return list
end
local function startPlotFx(state, length: number, position: Vector3): boolean
	local result = CreatureFxConfig.Get(state.model:GetAttribute("FxPreset"))
	if not result or not result.PlotEvents then return false end
	local events = bodyOnly(result)
	if #events == 0 then return true end
	local distance = (state.pos - position).Magnitude
	if distance > 130 or #list2 >= 6 then return true end
	if not v then
		local success, result2 = pcall(function()
			return require(script.Parent:WaitForChild("ThrowModules"):WaitForChild("CreatureReveal"))
		end)
		if not success then return false end
		v = result2
	end
	local count = 0
	for _, item in ipairs(list2) do
		if item.sound then count += 1 end
	end

	local success, result2 = pcall(function()
		local result = v.New(state.model, {
			folder = placedPetsLocal,
			scale = state.model:GetScale(),
			sound = false,
			events = events,
			plot = true,
		})
		result:StartPlot()
		return result
	end)
	if success and result2 then
		table.insert(list2, { r = result2, untilClock = os.clock() + length + 2.5, sound = false, model = state.model })
	end
	return true
end
local function stepPlotFx()
	local now = os.clock()
	for i = #list2, 1, -1 do
		local item = list2[i]
		if now >= item.untilClock or not item.model.Parent or item.model:GetAttribute("LocalHidden") then
			pcall(item.r.Destroy, item.r)
			table.remove(list2, i)
		else
			local success = pcall(item.r.Step, item.r)
			if not success then
				pcall(item.r.Destroy, item.r)
				table.remove(list2, i)
			end
		end
	end
end

local function playLanding(state, _: Vector3)
	local trainThud = Assets:FindFirstChild("Sounds") and Assets.Sounds:FindFirstChild("TrainThud")

	local isUserId = state.plot and state.plot:GetAttribute("OwnerUserId") == LocalPlayer.UserId
	if trainThud and isUserId and state.fresh then
		local trainThudClone = trainThud:Clone()
		trainThudClone.Volume = 0.7

		trainThudClone.PlaybackSpeed = math.clamp(1.05 - state.h * 0.035, 0.7, 1.02)
		trainThudClone.RollOffMaxDistance = 90
		trainThudClone.Parent = state.anchor
		trainThudClone:Play()
		task.delay(2, function() trainThudClone:Destroy() end)
	end

	local voiceOnSpecial = CreatureFxConfig.Voice(state.model:GetAttribute("FxPreset"))
	if voiceOnSpecial and voiceOnSpecial.id and state.anchor and state.anim and voiceOnSpecial.specialAt then
		state.voiceOnSpecial = voiceOnSpecial
		state.nextSpecial = 0
	end
end

local function hiddenFor(instance): boolean
	if not instance then return false end
	if instance:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
		return LocalPlayer:GetAttribute("ShowMyPets") == false
	end
	return LocalPlayer:GetAttribute("ShowOtherPets") == false
end
local function hideTree(instance, flag: boolean)
	for _, descendant in ipairs(instance:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.LocalTransparencyModifier = if flag then 1 else 0
		elseif
			descendant:IsA("ParticleEmitter")
			or descendant:IsA("Beam")
			or descendant:IsA("Trail")
			or descendant:IsA("Light")
			or descendant:IsA("Highlight")
			or descendant:IsA("BillboardGui")
			or descendant:IsA("SurfaceGui")
		then
			if flag then
				if descendant:GetAttribute("VisWas") == nil then
					descendant:SetAttribute("VisWas", descendant.Enabled)
				end
				descendant.Enabled = false
			elseif descendant:GetAttribute("VisWas") ~= nil then
				descendant.Enabled = descendant:GetAttribute("VisWas")
				descendant:SetAttribute("VisWas", nil)
			end
		end
	end
end
local function setHidden(state, hidden: boolean)
	state.hidden = hidden
	state.model:SetAttribute("LocalHidden", if hidden then true else nil)
	hideTree(state.model, hidden)
	if state.pickUp then state.pickUp.Enabled = not hidden end
	if hidden then
		if state.label then state.label.Enabled = false end
		if state.specialUntil and state.anim then
			state.specialUntil = nil
			pcall(state.anim.Stop, state.anim, "Special", 0.1)
		end
	else
		state.lastUpdate = 0
	end
end

local patterns = { "foot", "paw", "pad", "hoof", "toe", "tarsus", "ankle" }
local function bodyShape(model, rig, y: number, max: number)
	local pivot = model:GetPivot()
	local maxX, maxZ, count = 0, 0, 0
	for _, bone in ipairs(model:GetDescendants()) do
		if bone:IsA("Bone") then
			local name = string.lower(bone.Name)
			local found = false
			for _, pattern in ipairs(patterns) do
				if string.find(name, pattern, 1, true) then
					found = true
					break
				end
			end

			if found and not string.find(name, "eye", 1, true) and not string.find(name, "glow", 1, true) then
				local localPoint = pivot:PointToObjectSpace(bone.WorldPosition)
				if localPoint.Y < y * 0.45 then
					maxX = math.max(maxX, math.abs(localPoint.X))
					maxZ = math.max(maxZ, math.abs(localPoint.Z))
					count += 1
				end
			end
		end
	end
	if count == 0 then
		for _, limb in ipairs(rig.limbs) do
			if limb.kind == "leg" then
				maxX = math.max(maxX, math.abs(limb.pivot.X))
				maxZ = math.max(maxZ, math.abs(limb.pivot.Z))
				count += 1
			end
		end
	end
	local _, size = model:GetBoundingBox()
	local min = math.min(size.X / 2, max)
	local min2 = math.min(size.Z / 2, max)
	local clamped = math.clamp(y * 0.05, 0.5, 2.2)
	local v, v2

	if count > 0 then
		v = math.min(maxX + clamped, min)
		v2 = math.min(maxZ + clamped * 1.4, min2)
	else
		v = min * 0.6
		v2 = min2 * 0.6
	end
	return v, v2, min, min2, math.clamp((min + min2) * 0.5, 0.8, max)
end

local function bounds(data, angle: number): (number, number)
	local cos = math.abs(math.cos(angle))
	local sin = math.abs(math.sin(angle))
	local area = data.area
	local sum = cos * data.fw + sin * data.fl
	local sum2 = sin * data.fw + cos * data.fl
	local min = math.min(data.r, cos * data.bw + sin * data.bl)
	local min2 = math.min(data.r, sin * data.bw + cos * data.bl)
	local min3 = math.min(area.hx + 1.4 - sum, area.hx + 4.2 - min)
	local min4 = math.min(area.hz + 1.4 - sum2, area.hz + 7 - min2)
	return math.max(min3, 0), math.max(min4, 0)
end

local function range(data, angle: number)
	if not data.big then
		local v, v2 = bounds(data, angle)
		return -v, v, -v2, v2
	end
	local area = data.area
	local cos = math.abs(math.cos(angle))
	local sin = math.abs(math.sin(angle))
	local sum = cos * data.ex + sin * data.ez
	local sum2 = sin * data.ex + cos * data.ez
	local leash = data.leash
	local function axis(min: number, max: number, value: number, p: number, flag: boolean?)
		if min <= max then value = math.clamp(value, min, max) end
		local max2 = math.max(min, value - leash)
		local min2 = math.min(max, value + leash)
		if max2 <= min2 then return max2, min2 end
		local v

		if min <= max then
			v = math.clamp(value, min, max)
		elseif flag then
			v = min - (min - max) * 0.2
		else
			local midpoint = (min + max) / 2
			v = math.clamp(value, midpoint - p, midpoint + p)
		end

		return v - 0.75, v + 0.75
	end
	local min = -area.hx - 5 + sum
	local max = area.hx + 5 - sum
	local v, v2 = axis(min, max, data.hxh, area.hx * 0.4, false)
	local min2 = -area.hz - 2 + sum2
	local max2 = area.hz + 14 - sum2
	local hzh = data.hzh
	local _ = area.hz * 0.3
	local v3, v4 = axis(min2, max2, hzh, nil, true)
	return v, v2, v3, v4
end

local function keepIn2(p: number, value: number, min: number, max: number, p2: number): number
	if value >= min and value <= max then return value end
	if p >= min and p <= max then return math.clamp(value, min, max) end
	if p < min then return math.min(min, math.max(value, p + p2)) end
	return math.max(max, math.min(value, p - p2))
end
local function keepIn(value: number, value2: number, max: number, p: number): number
	if math.abs(value2) <= max then return value2 end
	if math.abs(value) <= max then return math.clamp(value2, -max, max) end
	local sign = if value > 0 then 1 else -1
	return sign * math.max(max, math.min(math.abs(value2), math.abs(value) - p))
end
local function pathFree(data, sx: number, sz: number, p: number, p2: number): boolean
	if PlotRoam.HitsObstacle(data.obstacles, sx, sz, data.r) then return true end
	local length = math.sqrt((p - sx) ^ 2 + (p2 - sz) ^ 2)
	local count = math.max(1, math.ceil(length / 1.5))
	for i = 1, count do
		local fraction = i / count
		if PlotRoam.HitsObstacle(data.obstacles, sx + (p - sx) * fraction, sz + (p2 - sz) * fraction, data.r) then
			return false
		end
	end
	return true
end

local dict2 = {}
local function removePet(key)
	local state = statesByMarker[key]
	if not state then return end
	statesByMarker[key] = nil
	if state.anim then state.anim:Destroy() end
	state.model:Destroy()
end

-- The spinning gold leaves come from the supplied tree mutation effect.
local function applyBloom(model)
	local root=model.PrimaryPart
	if not root or root:FindFirstChild("Sunbloom") or game:GetService("GuiService").ReducedMotionEnabled or LocalPlayer:GetAttribute("PerformanceMode") then return end
	local fx=Instance.new("ParticleEmitter")
	fx.Name="Sunbloom"
	fx.Texture="rbxassetid://138965102259499"
	fx.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.1,1.02),NumberSequenceKeypoint.new(.55,.49),NumberSequenceKeypoint.new(1,0)})
	fx.Color=ColorSequence.new(Color3.fromRGB(162,255,103),Color3.fromRGB(255,184,39))
	fx.LightEmission=.55
	fx.Speed=NumberRange.new(2.5,6.58)
	fx.Acceleration=Vector3.new(0,-.89,0)
	fx.RotSpeed=NumberRange.new(-95,95)
	fx.SpreadAngle=Vector2.new(85,85)
	fx.Rate=4
	fx.Lifetime=NumberRange.new(1.3,2)
	fx.Parent=root
	fx:Emit(10)
end
local function applyGrowth(model, item)
	local growth = require(Shared.Farm).Scale(item:GetAttribute("GrowthXP"))
	if growth > 1 then
		local factor = model:GetAttribute("CS_Factor") or 1
		local reduced = LocalPlayer:GetAttribute("FullCreatureSize") == false or LocalPlayer:GetAttribute("ReduceCreatureSize") == true
		CreatureScale.Apply(model, factor * (1 + (growth - 1) * (if reduced then CreatureScale.Reduce.Keep else 1)))
	end
	return growth
end

local function addPet(marker)
	if statesByMarker[marker] then return end
	local parent = marker.Parent
	local parent2 = parent and parent.Parent and parent.Parent.Parent
	if not parent2 then return end
	if hiddenFor(parent2) then
		dict2[marker] = parent2
	else
		dict2[marker] = nil
		local petId = marker:GetAttribute("PetId")
		if type(petId) ~= "string" then return end
		local area = PlotRoam.Area(parent2)
		local model = cloneModel(petId, true)
		if not area or not model then
			if model then model:Destroy() end

			task.delay(1, function()
				if marker.Parent and not statesByMarker[marker] then addPet(marker) end
			end)
			return
		end

		pcall(CreatureScale.ApplySize, model, CreatureScale.SizeOf(marker), "Plot")
		applyGrowth(model, marker)

		pcall(function()
			local MutationConfig = require(
				game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("MutationConfig")
			)
			local PetConfig = require(
				game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("PetConfig")
			)
			local result = PetConfig.Get(petId)
			model:SetAttribute(
				"SilentBig",
				MutationConfig.SilentCreature(CreatureScale.SizeOf(marker), result and result.WorldId) or nil
			)
		end)

		VisualMutation.ApplyAsync(model, petId, marker)
		if marker:GetAttribute("Sunbloom") then applyBloom(model) end
		if marker:GetAttribute("Starheart") and model.PrimaryPart and not game:GetService("GuiService").ReducedMotionEnabled then
			local spark = Instance.new("ParticleEmitter")
			spark.Name = "Starheart"
			spark.Texture = require(ReplicatedStorage.Shared.ShopFxAssets).Sparkle
			spark.Color = ColorSequence.new(Color3.fromRGB(118,255,248), Color3.fromRGB(255,197,72))
			spark.Size = NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.45,.88),NumberSequenceKeypoint.new(1,0)})
			spark.LightEmission, spark.Rate = .85, 5
			spark.Lifetime, spark.Speed = NumberRange.new(.85,1.35), NumberRange.new(2.5,4)
			spark.SpreadAngle, spark.RotSpeed = Vector2.new(65,65), NumberRange.new(-95,95)
			spark.Parent = model.PrimaryPart
		end
		local cframe, size = model:GetBoundingBox()
		local r = PlotRoam.Radius(model)

		local top = model:GetPivot():PointToObjectSpace(cframe.Position) + Vector3.new(0, size.Y / 2, 0)
		local rig = buildRig(model, size.Y)
		local fw, fl, bw, bl, sr = bodyShape(model, rig, size.Y, r)
		local state = { fw = fw, fl = fl, bw = bw, bl = bl, sr = sr, area = area, r = r }

		local localPoint = model:GetPivot():PointToObjectSpace(cframe.Position)
		local ex = size.X / 2 * 1.08 + math.abs(localPoint.X)
		local ez = size.Z / 2 * 1.08 + math.abs(localPoint.Z)

		if
			math.max(ex, ez) > 10
			and (
				(tonumber(model:GetAttribute("CS_Factor")) or 1) > (CreatureScale.Plot.Base or 1) * 1.001
				or math.max(ex, ez) > 22
			)
		then
			state.big = true
			state.ex = ex
			state.ez = ez
			state.leash = math.clamp(90 / math.max(ex, ez), 1.5, 12)

			state.hxh = math.clamp(tonumber(marker:GetAttribute("X")) or 0, -area.hx, area.hx)
			state.hzh = math.clamp(tonumber(marker:GetAttribute("Z")) or 0, -area.hz * 0.25, area.hz)

			local function cost(angle: number): number
				local cos = math.abs(math.cos(angle))
				local sin = math.abs(math.sin(angle))
				local sum = cos * ex + sin * ez
				local sum2 = sin * ex + cos * ez
				return math.max(0, sum - (area.hx + 5)) * 2 + math.max(0, sum2 - (area.hz + 8))
			end
			local result = hashString(marker.Name)
			local sum = 6.123233995736766e-17 * ex + 1 * ez
			local sum2 = 1 * ex + 6.123233995736766e-17 * ez
			local v
			if math.max(0, sum - (area.hx + 5)) * 2 + math.max(0, sum2 - (area.hz + 8)) + 1 < cost(0) then
				v = (result % 2 == 0 and 1 or -1) * math.pi / 2
			else
				v = 0
			end
			state.prefYaw = v + (result % 100 / 100 - 0.5) * 0.4
		end

		local min, max, min2, max2 = range(state, tonumber(marker:GetAttribute("R")) or 0)
		local x = math.clamp(tonumber(marker:GetAttribute("X")) or 0, min, max)
		local z = math.clamp(tonumber(marker:GetAttribute("Z")) or 0, min2, max2)
		local maxFx, maxFz

		if state.big then
			maxFx = state.leash
			maxFz = state.leash
		else
			local v, v2 = bounds(state, 0)
			local v3, v4 = bounds(state, math.rad(90))
			local v5, v6 = bounds(state, math.rad(45))
			maxFx = math.max(v, v3, v5)
			maxFz = math.max(v2, v4, v6)
		end
		local prefYaw = state.prefYaw or tonumber(marker:GetAttribute("R")) or 0
		local placedAt = tonumber(marker:GetAttribute("PlacedAt")) or Workspace:GetServerTimeNow()

		local vector3, vector3_2 = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
		for i, part in ipairs(rig.parts) do
			local entry = rig.limbOf[i]
			local kind = if entry > 0 then rig.limbs[entry].kind else "body"
			if kind ~= "wing" and kind ~= "tail" and part.Transparency < 1 then
				local entry2 = rig.rest[i]
				local halfSize = part.Size / 2
				local vector3_3 = Vector3.new(
					math.abs(entry2.XVector.X) * halfSize.X
						+ math.abs(entry2.YVector.X) * halfSize.Y
						+ math.abs(entry2.ZVector.X) * halfSize.Z,
					math.abs(entry2.XVector.Y) * halfSize.X
						+ math.abs(entry2.YVector.Y) * halfSize.Y
						+ math.abs(entry2.ZVector.Y) * halfSize.Z,
					math.abs(entry2.XVector.Z) * halfSize.X
						+ math.abs(entry2.YVector.Z) * halfSize.Y
						+ math.abs(entry2.ZVector.Z) * halfSize.Z
				)
				vector3 = vector3:Min(entry2.Position - vector3_3)
				vector3_2 = vector3_2:Max(entry2.Position + vector3_3)
			end
		end
		if vector3_2.Y > vector3.Y then
			top = Vector3.new((vector3.X + vector3_2.X) / 2, vector3_2.Y, (vector3.Z + vector3_2.Z) / 2)
		end

		local isAnimated = PetAnimator.IsAnimated(model)
		if not isAnimated then
			for _, descendant in ipairs(model:GetDescendants()) do
				if descendant:IsA("JointInstance") or descendant:IsA("AnimationConstraint") then
					descendant:Destroy()
				end
			end
		end

		local y = math.clamp(1.7 - size.Y * 0.09, 0.6, 1.7)
		local state2 = {
			marker = marker, plot = parent2, model = model, rig = rig, petId = petId, r = r, h = size.Y,
			area = area, obstacles = PlotRoam.Obstacles(parent2, area), seed = hashString(marker.Name)
				+ math.floor(placedAt),
			speed = math.max(0.8, rig.stride * y),
			x0 = x, z0 = z, yaw0 = prefYaw, placedAt = placedAt,
			fresh = marker:GetAttribute("Fresh") == true and Workspace:GetServerTimeNow() - placedAt < 1.5,
			roams = math.max(maxFx, maxFz) >= 1,
			step = {
				k = 0,
				fromX = x,
				fromZ = z,
				toX = x,
				toZ = z,
				idle = 0,
				yawFrom = prefYaw,
				yawTo = prefYaw,
				dist = 0,
				turn = 1,
			},
			anchor = nil, label = nil, texts = {}, strokes = {},
			landed = false, lastUpdate = 0,
			lookSeed = hashString(marker.Name) % 1000 / 97,
			flapPhase = hashString(marker.Name) % 628 / 100, flapAmp = 0.08, lastClock = os.clock(), pos = Vector3.zero, top = top,
			pause = 0,
			nextSpecial = os.clock() + 5 + hashString(marker.Name) % 1000 / 100, specialUntil = nil,
			labelAlpha = 0, crowded = false, crowdSince = 0, lift = 0,

			fw = fw, fl = fl, bw = bw, bl = bl, sr = sr, maxFx = maxFx, maxFz = maxFz,
		}
		local big = state.big
		local ex2 = state.ex
		local ez2 = state.ez
		local leash = state.leash
		local hxh = state.hxh
		local hzh = state.hzh
		local prefYaw2 = state.prefYaw
		state2.big = big
		state2.ex = ex2
		state2.ez = ez2
		state2.leash = leash
		state2.hxh = hxh
		state2.hzh = hzh
		state2.prefYaw = prefYaw2

		model.Name = "Placed_" .. marker.Name
		model.Parent = placedPetsLocal

		state2.anim = PetAnimator.New(model)
		if state2.anim then state2.speed = state2.anim.gait end
		makeLabel(state2)

		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local success, result = pcall(function()
			return require(ReplicatedStorage.Shared.PlotConfig)
		end)
		if
			success
			and result.PetPickupEnabled == true
			and marker:GetAttribute("OwnerUserId") == LocalPlayer.UserId
			and state2.anchor
		then
			local pickUpPrompt = Instance.new("ProximityPrompt")
			pickUpPrompt.Name = "PickUpPrompt"
			pickUpPrompt.ActionText = "Pick Up"
			local result2 = PetConfig.Get(petId)
			pickUpPrompt.ObjectText = if result2 then result2.DisplayName else ""
			pickUpPrompt.KeyboardKeyCode = Enum.KeyCode.E
			pickUpPrompt.HoldDuration = 0.45
			pickUpPrompt.MaxActivationDistance = 12
			pickUpPrompt.RequiresLineOfSight = false

			local anchor = state2.anchor
			if anchor then
				local pickUpAt = Instance.new("Attachment")
				pickUpAt.Name = "PickUpAt"
				pickUpAt.Position = Vector3.new(0, math.clamp(size.Y * 0.28, 1.2, 3.2) - (top.Y + 0.35), 0)
				pickUpAt.Parent = anchor
				pickUpPrompt.UIOffset = Vector2.new(0, 0)
				pickUpPrompt.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
				pickUpPrompt.Parent = pickUpAt
			else
				pickUpPrompt.Parent = state2.anchor
			end
			pickUpPrompt.Triggered:Connect(function()
				local petPickup = ReplicatedStorage:FindFirstChild("Remotes")
					and ReplicatedStorage.Remotes:FindFirstChild("PetPickup")
				if petPickup then petPickup:FireServer(marker.Name) end
			end)
			state2.pickUp = pickUpPrompt
		end
		if not state2.fresh then state2.landed = true end
		if hiddenFor(parent2) then
			setHidden(state2, true)
		end
		statesByMarker[marker] = state2
		marker.AncestryChanged:Connect(function()
			if not marker:IsDescendantOf(Workspace) then
				removePet(marker)
			end
		end)
	end
end

local frame = 0

local statesByPlot = {}
local frames = {}
local function mates(p)
	local plot = p.plot
	if frames[plot] ~= frame then
		frames[plot] = frame
		local states = {}
		for _, state in pairs(statesByMarker) do
			if state.plot == plot then table.insert(states, state) end
		end
		statesByPlot[plot] = states
	end
	return statesByPlot[plot]
end
local function S(p)
	return p
end

local function clearance(data, p: number, p2: number)
	local minValue = math.huge
	for _, v in ipairs(mates(data)) do
		if v ~= data then
			local result = S(v)
			local sx = result.sx or v.x0
			local sz = result.sz or v.z0
			local v2 = (data.sr or data.r) + (result.sr or v.r) + 1.2
			minValue = math.min(minValue, math.sqrt((p - sx) ^ 2 + (p2 - sz) ^ 2) - v2)
			if result.mode == "walk" and result.tx then
				minValue = math.min(minValue, math.sqrt((p - result.tx) ^ 2 + (p2 - result.tz) ^ 2) - v2)
			end
		end
	end
	return minValue
end
local function pickTarget(data, p: number?): boolean
	local result = S(data)
	local rng = result.rng
	local maxFx, maxFz = result.maxFx, result.maxFz

	if result.big and not p and result.leash < 4 and rng:NextNumber() < 0.5 then return false end
	local clamped = math.max(7, math.max(maxFx, maxFz) * 1.2)

	local clamped2 = math.clamp(math.max(maxFx, maxFz) * 0.5, 1.2, 3)
	local tx, tz
	local maxValue = -math.huge
	for _ = 1, 28 do
		local v, v2

		if result.big then
			v = result.hxh + rng:NextNumber(-maxFx, maxFx)
			v2 = result.hzh + rng:NextNumber(-maxFz, maxFz)
		else
			v = rng:NextNumber(-maxFx, maxFx)
			v2 = rng:NextNumber(-maxFz, maxFz)
		end
		local difference, difference2 = v - result.sx, v2 - result.sz
		local v3 = math.sqrt(difference * difference + difference2 * difference2)
		if v3 > clamped then
			local ratio = clamped / v3
			v = result.sx + difference * ratio
			v2 = result.sz + difference2 * ratio
			difference = v - result.sx
			difference2 = v2 - result.sz
			v3 = clamped
		end
		if v3 > clamped2 then
			local v4, v5, v6, v7 = range(data, math.atan2(-difference, -difference2))
			if
				v >= v4
				and v <= v5
				and v2 >= v6
				and v2 <= v7
				and result.sx >= v4 - 0.6
				and result.sx <= v5 + 0.6
				and result.sz >= v6 - 0.6
				and result.sz <= v7 + 0.6
				and pathFree(data, result.sx, result.sz, v, v2)
			then
				local min = math.min(
					clearance(data, v, v2),
					clearance(data, (v + result.sx) / 2, (v2 + result.sz) / 2) + 1
				)
				local sum = math.min(min, 8) + rng:NextNumber() * 1.5 + math.min(v3, 12) * 0.06
				if sum > maxValue then
					tx = v
					tz = v2
					maxValue = sum
				end
			end
		end
	end
	if not tx or p and maxValue < p then return false end
	result.tx = tx
	result.tz = tz
	result.mode = "walk"
	result.stuck = 0
	return true
end

local worldIdSet = { Meadow = true, Forest = true, Desert = true, Volcano = true, Savanna = true, Jungle = true }

local byFxPreset = {
	MeadowBunny = { "🥰", "❤️" }, MeadowChicken = { "❓", "😆" }, MeadowSquirrel = { "😆", "❓" }, MeadowFox = { "😆", "❤️" },
	MeadowDeer = { "🥰", "❤️" }, MeadowBear = { "💤", "🥰" }, ForestDuck = { "😆", "❓" }, ForestHedgehog = { "😨", "🥰" },
	ForestOwl = { "❓", "💤" }, ForestRedPanda = { "🥰", "😆" }, ForestMoose = { "❤️", "💤" }, ForestWolf = { "❤️", "😆" },
	GoldBeetle = { "❓", "😆" }, SandScorpion = { "😨", "❓" }, DesertWolf = { "❤️", "😆" }, PurpleCobra = { "😨", "❓" },
	SkyDragon = { "❤️", "😆" }, StoneSpider = { "😨", "❓" },
	VolcanoLavaToad = { "😆", "❓" }, VolcanoMagmalotl = { "🥰", "😆" }, VolcanoCinderHellhound = { "❤️", "😆" },
	VolcanoObsidianBasilisk = { "❓", "😨" }, VolcanoInfernoPhoenix = { "❤️", "🥰" },
	VolcanoPyroclastDragon = { "❤️", "💤" },
	SavannaSunjackal = { "😆", "❤️" }, SavannaDuskstripeZebra = { "🥰", "❓" }, SavannaSolarhornGazelle = { "😨", "🥰" },
	SavannaEmberTuskBoar = { "😆", "❤️" }, SavannaSunManeLion = { "💤", "❤️" }, SavannaSunKingElephant = { "🥰", "❤️" },
	JungleVenomcrestToad = { "😆", "❓" }, JungleThornbeakRaptor = { "❓", "😆" }, JungleVineboundStalker = { "😨", "❓" },
	JungleRunefangJaguar = { "❤️", "💤" }, JungleGroveTitan = { "🥰", "❤️" }, JungleWorldSerpent = { "❤️", "❓" },
}
local list3 = { "❤️", "🥰", "😆" }

local list4 = {
	9113984339, 9113984347, 9113984510, 9113984506, 9113984526, 9113984796, 9113984803, 9113984650,
	9113985188, 9113984654, 9113985056, 9113984652, 9113984797,
}
local byFxPreset2 = {
	MeadowFox = { id = list4[5], speed = 1.35 }, ForestWolf = { id = list4[1], speed = 1.2 },
	DesertWolf = { id = list4[2], speed = 1.25 },
	VolcanoCinderHellhound = { id = list4[3], speed = 1.1 }, SavannaSunjackal = { id = list4[4], speed = 1.3 },
	SavannaSunManeLion = { id = list4[6], speed = 0.95 }, JungleRunefangJaguar = { id = list4[7], speed = 1.05 },
	JungleVineboundStalker = { id = list4[8], speed = 1.15 }, MeadowBear = { id = list4[9], speed = 0.9 },
	SavannaEmberTuskBoar = { id = list4[10], speed = 0.95 }, JungleGroveTitan = { id = list4[11], speed = 0.85 },
	VolcanoPyroclastDragon = { id = list4[12], speed = 0.9 }, JungleWorldSerpent = { id = list4[13], speed = 1 },
	VolcanoObsidianBasilisk = { id = list4[10], speed = 1.2 }, PurpleCobra = { id = list4[12], speed = 1.3 },
	SkyDragon = { id = 9113844972, speed = 0.9, len = 1.1 },
	VolcanoInfernoPhoenix = { id = 9113844972, speed = 1.05, len = 1.1 },
	SavannaSunKingElephant = { id = 9114298423, speed = 1, len = 1.4 },
	ForestMoose = { id = 9114298666, speed = 1.12, len = 1.3 },
	MeadowDeer = { id = 9118862378, speed = 1.15 }, SavannaDuskstripeZebra = { id = 9118862378, speed = 1 },
	SavannaSolarhornGazelle = { id = 9118862378, speed = 1.22 },
	ForestHedgehog = { id = 9119557611, speed = 1 }, ForestRedPanda = { id = 9119557611, speed = 0.9 },
	SandScorpion = { id = 9117012909, speed = 0.9 }, StoneSpider = { id = 9117012909, speed = 0.85 },
	GoldBeetle = { id = 9117012909, speed = 1.1 },
}
local skips = {
	[9113984339] = { 0.12, 22 }, [9113984347] = { 0.18, 85 }, [9113984510] = { 0.1, 48 }, [9113984506] = { 0.05, 41 },
	[9113984526] = { 0.08, 22 }, [9113984796] = { 0.25, 50 }, [9113984803] = { 0.03, 31 }, [9113984650] = { 0, 24 },
	[9113985188] = { 0.17, 22 }, [9113984654] = { 0, 32 }, [9113985056] = { 0.24, 21 }, [9113984652] = { 0.03, 26 },
	[9113984797] = { 0.03, 47 }, [9113844972] = { 0.05, 51 }, [9114298423] = { 1.02, 138 }, [9114298666] = { 0.5, 248 },
	[9118862378] = { 0.03, 64 }, [9119557611] = { 0.17, 17 }, [9117012909] = { 0.12, 12 },
}
local state = {
	plot = nil,
	pos = nil,
	inside = false,
	nextAt = 0,
	tick = 0,
	soundUntil = 0,
	jumpAt = nil,
	lastJump = -10,
}

local function canGreet(state)
	if state.greetOK == nil then
		local result = PetConfig.Get(state.petId)
		state.greetOK = result ~= nil and worldIdSet[result.WorldId] == true
	end
	return state.greetOK
end

local function steer(data, reactT0: number, elapsed: number, flag: boolean)
	local result = S(data)
	if not result.sx then
		result.sx, result.sz, result.syaw = data.x0, data.z0, data.yaw0
		result.rng = Random.new(data.seed)
		result.mode = "idle"
		result.v, result.phase, result.turnV = 0, 0, 0

		result.idleUntil = reactT0 + (data.fresh and 2.2 or 0) + result.rng:NextNumber(0.3, 3.5)
	end
	if not data.roams then return result.sx, result.sz, result.syaw, 0, 0 end
	local speed = math.max(data.speed, 0.8)
	local clamped = math.clamp(3.8 - data.h * 0.12, 1.4, 3.8)
	local sx, sz, syaw = result.sx, result.sz, result.syaw
	local v = 0
	if flag or not data.landed then
		result.v = math.max(0, result.v - speed * 4 * elapsed)
	elseif result.mode == "idle" then
		result.v = math.max(0, result.v - speed * 4 * elapsed)

		if result.prefYaw then
			local value = angleDiff(result.syaw, result.prefYaw)
			if math.abs(value) > 0.02 then
				result.syaw += math.clamp(value, -clamped * 0.35 * elapsed, clamped * 0.35 * elapsed)
			end
		end

		local flag2 = clearance(data, result.sx, result.sz) < -(result.sr or data.r) * 0.9
		result.deepSince = if flag2 then result.deepSince or reactT0 else nil
		if result.idleUntil <= reactT0 then
			if not pickTarget(data) then
				result.idleUntil = reactT0 + result.rng:NextNumber(3.5, 8)
			end
		elseif flag2 and reactT0 - result.deepSince > 4 and (result.retryAt or 0) <= reactT0 then
			result.retryAt = reactT0 + 6
			pickTarget(data, clearance(data, result.sx, result.sz) + 3)
		end
	end
	if (result.mode == "walk" or result.mode == "greet") and not flag and data.landed then
		local difference, difference2 = result.tx - result.sx, result.tz - result.sz
		local length = math.sqrt(difference * difference + difference2 * difference2)
		if length < 0.4 + result.v * 0.15 or result.mode == "greet" and (result.greetUntil or 0) < reactT0 then
			local pos = state.pos
			local flag2 = pos ~= nil and (Vector2.new(result.sx, result.sz) - pos).Magnitude < (result.sr or data.r) + 7
			if result.mode == "greet" and flag2 then
				result.mode = "react"
				result.reactT0, result.reactShown, result.faceBy = nil, false, reactT0 + 2
			elseif result.mode == "greet" then
				result.mode = "idle"
				result.idleUntil = reactT0 + result.rng:NextNumber(1, 3)
			else
				result.mode = "idle"
				result.idleUntil = reactT0 + result.rng:NextNumber(3.5, 8)
			end
		else
			local v2 = math.atan2(-difference, -difference2)
			local angleDiff2 = angleDiff(result.syaw, v2)
			local clamped2 = math.clamp(angleDiff2, -clamped * elapsed, clamped * elapsed)
			result.syaw += clamped2

			local cos = math.cos(angleDiff2)
			v = speed * math.clamp((cos + 0.35) / 1.1, 0.12, 1) * math.clamp(length / (speed * 0.7), 0.35, 1)
		end
	end
	if result.mode == "react" then
		result.v = math.max(0, result.v - speed * 4 * elapsed)
		local pos = state.pos
		local value = 0
		if pos then
			value = angleDiff(result.syaw, math.atan2(-(pos.X - result.sx), -(pos.Y - result.sz)))
			result.syaw += math.clamp(value, -clamped * elapsed, clamped * elapsed)
		end
		if not result.reactT0 and (math.abs(value) < 0.3 or result.faceBy <= reactT0) then
			local reactUntil = reactT0 + 2.8
			result.reactT0 = reactT0
			result.reactUntil = reactUntil
		end
		if result.reactT0 and result.reactUntil <= reactT0 then
			result.mode = "idle"
			result.idleUntil = reactT0 + result.rng:NextNumber(1.75, 4.8)
		end
	end
	if result.mode == "walk" or result.mode == "greet" or result.v > 0 then
		local product = speed * 3.5 * elapsed
		result.v = if v > result.v then math.min(v, result.v + product) else math.max(v, result.v - product * 1.4)
		local v2 = -math.sin(result.syaw) * result.v * elapsed
		local v3 = -math.cos(result.syaw) * result.v * elapsed

		for _, v4 in ipairs(mates(data)) do
			if v4 ~= data then
				local result2 = S(v4)
				local sx2 = result2.sx or v4.x0
				local sz2 = result2.sz or v4.z0
				local difference, difference2 = result.sx - sx2, result.sz - sz2
				local length = math.sqrt(difference * difference + difference2 * difference2)

				local sr = result.sr or data.r
				local sr2 = result2.sr or v4.r
				local v5 = if sr < 6 and sr2 < 6 then (sr + sr2) * 0.85 else (sr + sr2) * 0.35
				if length > 0.001 and length < v5 then
					local ratio, ratio2 = difference / length, difference2 / length
					local sum = v2 * ratio + v3 * ratio2
					if sum < 0 then
						v2 -= sum * ratio
						v3 -= sum * ratio2
					end
				end
			end
		end
		local min, max, min2, max2 = range(data, result.syaw)
		local sx2 = keepIn2(result.sx, result.sx + v2, min, max, elapsed * 1.6)
		local sz2 = keepIn2(result.sz, result.sz + v3, min2, max2, elapsed * 1.6)
		if
			not PlotRoam.HitsObstacle(data.obstacles, sx2, sz2, data.r)
			or PlotRoam.HitsObstacle(data.obstacles, result.sx, result.sz, data.r)
		then
			result.sx = sx2
			result.sz = sz2
		end

		if (result.mode == "walk" or result.mode == "greet") and v > speed * 0.3 then
			local length = math.sqrt((result.sx - sx) ^ 2 + (result.sz - sz) ^ 2)
			if length < v * elapsed * 0.2 then
				result.stuck += elapsed
			else
				result.stuck = math.max(0, result.stuck - elapsed)
			end
			if result.stuck > 1.2 then
				result.stuck = 0
				local pos = state.pos
				if
					result.mode == "greet"
					and pos
					and (Vector2.new(result.sx, result.sz) - pos).Magnitude < (result.sr or data.r) + 8
				then
					result.mode = "react"
					result.reactT0, result.reactShown, result.faceBy = nil, false, reactT0 + 1.3
				else
					result.mode = "idle"
					result.idleUntil = reactT0 + result.rng:NextNumber(3.5, 8)
				end
			end
		end
	end

	local length = math.sqrt((result.sx - sx) ^ 2 + (result.sz - sz) ^ 2)
	local v2 = math.abs(angleDiff(syaw, result.syaw))
	local stride = math.max(data.rig.stride, 0.3)
	result.phase += (length + v2 * math.max(data.r * 0.5, 0.5)) / stride * math.pi * 2
	local v3 = if elapsed > 0 then v2 / elapsed else 0
	result.turnV += (v3 - result.turnV) * math.min(1, elapsed * 10)
	local clamped2 = math.clamp(math.max(result.v / speed * 1.2, math.min(1, result.turnV / clamped) * 0.75), 0, 1)
	return result.sx, result.sz, result.syaw, clamped2, result.phase
end

local dict3 = {}
local function labelWanted(key, data)
	local v = dict3[key]
	if not v then
		v = { on = false, frame = -1 }
		dict3[key] = v
	end
	if v.frame == frame then return v.on end
	v.frame = frame
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart or LocalPlayer:GetAttribute("IsThrowing") == true then
		v.on = false
		return false
	end
	local position = humanoidRootPart.Position

	local v2 = (v.on and 0 or 4) + 13
	if position.Z < 0 or v2 > position.Z and math.abs(position.X) < 62 then
		v.on = false
		return false
	end
	local localPoint = data.cf:PointToObjectSpace(position)
	local clamped = math.max(0, math.abs(localPoint.X) - data.hx)
	local clamped2 = math.max(0, math.abs(localPoint.Z) - data.hz)
	local length = math.sqrt(clamped * clamped + clamped2 * clamped2)
	v.on = if v.on then length <= 90 else length <= 75
	return v.on
end

local byPlot = {}
local function playerInside(plot, area)
	local entry = byPlot[plot]
	if entry and entry.frame == frame then return entry.v end
	local flag = false
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if
		humanoidRootPart
		and LocalPlayer:GetAttribute("IsThrowing") ~= true
		and LocalPlayer:GetAttribute("InThrowCinematic") ~= true
	then
		local localPoint = area.cf:PointToObjectSpace(humanoidRootPart.Position)
		flag = math.abs(localPoint.X) <= area.hx + 2 and math.abs(localPoint.Z) <= area.hz + 2
	end
	byPlot[plot] = { v = flag, frame = frame }
	return flag
end

local function greetReact(state2)
	local fxPreset = state2.model:GetAttribute("FxPreset")
	local texts = fxPreset and byFxPreset[fxPreset] or list3
	local text = texts[math.random(1, #texts)]
	local clamped = math.clamp(state2.h * 0.12, 0.35, 1.3)
	local function hop(p: number, p2: number, p3: number, p4: number): number
		if p < p2 or p > p3 then return 0 end
		return math.sin(math.pi * (p - p2) / (p3 - p2)) * clamped * p4
	end
	if text == "💤" then
		function state2.hopFn(_: number): number
			return 0
		end
	elseif text == "😨" then
		function state2.hopFn(p: number)
			return hop(p, 0.1, 0.32, 0.55)
		end
	elseif text == "❓" then
		function state2.hopFn(p: number)
			return hop(p, 0.15, 0.55, 0.8)
		end
	else
		function state2.hopFn(p: number)
			return hop(p, 0.15, 0.5, 1) + hop(p, 0.56, 0.9, 0.8)
		end
	end

	local xScale = math.clamp(state2.h * 0.3, 1.8, 3.2)
	local greetBubble = Instance.new("BillboardGui")
	greetBubble.Name = "GreetBubble"
	greetBubble.Adornee = state2.anchor
	greetBubble.Size = UDim2.fromScale(xScale, xScale * 1.15)

	local clamped2 = math.clamp(state2.h / 6, 0.9, 1.7)
	greetBubble.SizeOffset = Vector2.new(-(clamped2 * 2.1 + xScale * 0.5 + 0.15) / xScale, 0.45)
	greetBubble.StudsOffsetWorldSpace = Vector3.new(0, 0.2, 0)
	greetBubble.LightInfluence = 0
	greetBubble.AlwaysOnTop = true
	greetBubble.MaxDistance = 150
	greetBubble.ResetOnSpawn = false

	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)
	frame.Parent = greetBubble
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0
	uiScale.Parent = frame
	local color = Color3.fromRGB(28, 24, 38)
	local frame2 = Instance.new("Frame")
	frame2.AnchorPoint = Vector2.new(0.5, 0.5)
	frame2.Position = UDim2.fromScale(0.72, 0.8)
	frame2.Size = UDim2.fromScale(0.24, 0.21)
	frame2.Rotation = 45
	frame2.BackgroundColor3 = Color3.new(1, 1, 1)
	frame2.BorderSizePixel = 0
	frame2.ZIndex = 1
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.Thickness = 2.5
	uiStroke.Parent = frame2
	frame2.Parent = frame
	local frame3 = Instance.new("Frame")
	frame3.AnchorPoint = Vector2.new(0.5, 0)
	frame3.Position = UDim2.fromScale(0.5, 0.02)
	frame3.Size = UDim2.fromScale(0.94, 0.8)
	frame3.BackgroundColor3 = Color3.new(1, 1, 1)
	frame3.BorderSizePixel = 0
	frame3.ZIndex = 2
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.45, 0)
	uiCorner.Parent = frame3
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.Color = color
	uiStroke2.Thickness = 2.5
	uiStroke2.Parent = frame3
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(226, 230, 242))
	uiGradient.Parent = frame3
	frame3.Parent = frame
	local frame4 = Instance.new("Frame")
	frame4.AnchorPoint = Vector2.new(0.5, 1)
	frame4.Position = UDim2.fromScale(0.72, 0.815)
	frame4.Size = UDim2.fromScale(0.3, 0.08)
	frame4.BackgroundColor3 = Color3.fromRGB(228, 232, 244)
	frame4.BorderSizePixel = 0
	frame4.ZIndex = 3
	frame4.Parent = frame
	local textLabel = Instance.new("TextLabel")
	textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	textLabel.Position = UDim2.fromScale(0.5, 0.42)
	textLabel.Size = UDim2.fromScale(0.66, 0.58)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = text
	textLabel.TextScaled = true
	textLabel.ZIndex = 4
	textLabel.Parent = frame
	greetBubble.Parent = state2.model
	TweenService:Create(uiScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1,
	}):Play()
	TweenService:Create(greetBubble, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		StudsOffsetWorldSpace = greetBubble.StudsOffsetWorldSpace + Vector3.new(0, 0.5, 0),
	}):Play()
	task.delay(2.1, function()
		if greetBubble.Parent then
			local tweenInfo = TweenInfo.new(0.35)
			for _, instance in ipairs({ frame2, frame3, frame4 }) do
				TweenService:Create(instance, tweenInfo, { BackgroundTransparency = 1 }):Play()
			end
			for _, instance in ipairs({ uiStroke, uiStroke2 }) do
				TweenService:Create(instance, tweenInfo, { Transparency = 1 }):Play()
			end
			TweenService:Create(textLabel, tweenInfo, { TextTransparency = 1 }):Play()
			TweenService:Create(uiScale, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Scale = 0.7,
			}):Play()
		end
	end)
	task.delay(2.55, function() greetBubble:Destroy() end)

	local now = os.clock()
	if text ~= "💤" and now >= state.soundUntil and not state2.hidden then
		local v = fxPreset and (byFxPreset2[fxPreset] or CreatureFxConfig.Voice(fxPreset))
		if v and byFxPreset2[fxPreset] then
			local skips2 = skips[v.id] or { 0, 40 }

			v = {
				id = v.id,
				speed = v.speed / 1.04,
				vol = math.clamp(45 / skips2[2], 0.35, 1.09),
				maxLen = v.len or 1.2,
				skip = skips2[1],
			}
		end
		if v and v.id and (not state2.model or not state2.model:GetAttribute("SilentBig")) then
			state.soundUntil = now + 2.2
			local greetVoice = Instance.new("Sound")
			greetVoice.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
			greetVoice.Name = "GreetVoice"
			greetVoice.SoundId = "rbxassetid://" .. string.format("%.0f", v.id)
			greetVoice.Volume = math.min((v.vol or 0.8) * 0.55, 0.6)
			greetVoice.PlaybackSpeed = (v.speed or 1) * 1.04
			greetVoice.RollOffMinDistance = 10
			greetVoice.RollOffMaxDistance = 70
			greetVoice.Parent = state2.anchor
			if v.skip and v.skip > 0 then greetVoice.TimePosition = v.skip end
			greetVoice.Ended:Connect(function() task.defer(function() greetVoice:Destroy() end) end)
			task.delay(0.12, function()
				if not greetVoice.Parent then return end

				local success, result = pcall(function()
					return require(game:GetService("ReplicatedStorage").Shared:WaitForChild("CreatureVoiceMix", 2)).Apply(greetVoice)
				end)
				if success and result == false then
					greetVoice:Destroy()
					return
				end
				greetVoice:Play()
			end)
			local maxLen = math.min(v.maxLen or 1.4, 1.4)
			task.delay(maxLen + 0.12, function()
				if greetVoice.Parent then
					TweenService:Create(greetVoice, TweenInfo.new(0.35), { Volume = 0 }):Play()
					task.delay(0.4, function() greetVoice:Destroy() end)
				end
			end)
		end
	end
end

local function greetTick(now: number)
	if now < state.tick then return end
	state.tick = now + 0.35
	local plot, area
	for _, state2 in pairs(statesByMarker) do
		if state2.plot and state2.plot:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
			plot = state2.plot
			area = state2.area
			break
		end
	end

	if not plot then
		state.inside = false
		state.pos = nil
		return
	end
	local showMyPets = playerInside(plot, area) and LocalPlayer:GetAttribute("ShowMyPets") ~= false
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	state.pos = nil
	if showMyPets and humanoidRootPart then
		local localPoint = area.cf:PointToObjectSpace(humanoidRootPart.Position)
		state.pos = Vector2.new(localPoint.X, localPoint.Z)
	end
	if showMyPets and not state.inside then
		state.nextAt = math.max(state.nextAt, now + 0.4 + math.random() * 0.9)
	end
	state.inside = showMyPets

	if state.jumpAt then
		local jumpAt = state.jumpAt
		state.jumpAt = nil
		if state.pos and now - jumpAt < 1 then
			local foundState
			local minValue = math.huge
			for _, state2 in pairs(statesByMarker) do
				if
					state2.plot == plot
					and state2.roams
					and state2.landed
					and canGreet(state2)
					and not state2.specialUntil
					and not state2.hidden
				then
					local result = S(state2)
					if result.sx and result.mode ~= "react" and (result.jumpCD or 0) <= now then
						local difference = (Vector2.new(result.sx, result.sz) - state.pos).Magnitude
							- (result.sr or state2.r)
						if difference < 7 and difference < minValue then
							foundState = state2
							minValue = difference
						end
					end
				end
			end
			if foundState then
				foundState.mode = "react"
				foundState.reactT0, foundState.reactShown, foundState.faceBy = nil, false, now + 0.9
				foundState.jumpCD = now + 3.5
				foundState.greetNext = math.max(foundState.greetNext or 0, now + 15)
			end
		end
	end
	local count = 0
	local list = {}
	local foundState
	for _, state2 in pairs(statesByMarker) do
		if state2.plot == plot then
			local result = S(state2)
			if state2.fresh and not result.placeDone and state2.landed then
				result.landAt = result.landAt or now
				if not canGreet(state2) or not state2.roams or now > result.landAt + 10 then
					result.placeDone = true
				elseif
					now > result.landAt + 0.7
					and state.pos
					and result.sx
					and not state2.specialUntil
					and not state2.hidden
					and (result.mode == "idle" or result.mode == "walk")
				then
					foundState = state2
				end
			end
			if result.mode == "greet" or result.mode == "react" then
				count += 1
				if result.mode == "greet" then
					if state.pos then
						local pos = state.pos
						local difference = Vector2.new(result.sx, result.sz) - pos
						local vector = if difference.Magnitude > 0.001 then difference.Unit else Vector2.new(0, 1)
						local v = (result.sr or state2.r) + 3
						local tx = pos.X + vector.X * v
						local tz = pos.Y + vector.Y * v
						local min, max, min2, max2 = range(state2, math.atan2(-(tx - result.sx), -(tz - result.sz)))
						result.tx, result.tz = math.clamp(tx, min, max), math.clamp(tz, min2, max2)
					else
						result.mode = "idle"
						result.idleUntil = now + result.rng:NextNumber(1, 3)
					end
				end
			elseif
				state.pos
				and canGreet(state2)
				and state2.roams
				and state2.landed
				and not state2.specialUntil
				and not state2.hidden
				and result.sx
				and (result.mode == "idle" or result.mode == "walk")
				and (state2.greetNext or 0) <= now
			then
				local distance = (Vector2.new(result.sx, result.sz) - state.pos).Magnitude
				if distance < 40 then table.insert(list, { p = state2, d = distance }) end
			end
		end
	end

	if not state.pos or count >= (if foundState then 3 else 2) then return end
	local v

	if foundState then
		v = foundState
		v.placeDone = true
	else
		if now < state.nextAt or #list == 0 then return end

		table.sort(list, function(a, b) return a.d < b.d end)
		v = list[math.min(#list, math.floor(math.random() ^ 2 * #list) + 1)].p
	end

	v.mode, v.stuck = "greet", 0
	v.tx, v.tz = v.sx, v.sz
	local distance = (Vector2.new(v.sx, v.sz) - state.pos).Magnitude
	v.greetUntil = now + 2.5 + distance / math.max(v.speed, 0.8) * 1.6
	v.greetNext = now + 18 + math.random() * 17
	state.nextAt = now + (if math.random() < 0.4 then 1.2 + math.random() * 1.3 else 3.5 + math.random() * 3.5)
	state.tick = 0
end

local function hookJumps(character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid then return end
	humanoid.StateChanged:Connect(function(_, newState)
		if newState ~= Enum.HumanoidStateType.Jumping then return end
		local now = os.clock()
		if now - (state.lastJump or -10) < 1.6 then
			state.jumpAt = now
			state.lastJump = -10
			state.tick = 0
		else
			state.lastJump = now
		end
	end)
end
if LocalPlayer.Character then task.spawn(hookJumps, LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(hookJumps)

local function update(state, now: number, now2: number, flag: boolean, position: Vector3)
	local elapsed = math.clamp(now2 - state.lastClock, 0, 0.25)
	state.lastClock = now2

	local flag2 = false
	if state.anim and state.specialUntil then
		if now2 < state.specialUntil then
			flag2 = true
			state.pause += elapsed
		else
			state.specialUntil = nil
			state.anim:Stop("Special", 0.35)
		end
	end
	local x, z, ry, v, v2 = steer(state, now2, elapsed, flag2)
	local mode = state.mode
	if
		state.anim
		and not flag2
		and flag
		and state.landed
		and state.nextSpecial <= now2
		and mode ~= "react"
		and mode ~= "greet"
	then
		if v < 0.02 then
			local length = state.anim:Length("Special")
			if length > 0.3 and state.anim:Play("Special", 0.3) then
				state.specialUntil = now2 + length - 0.3
				flag2 = true

				local result = startPlotFx(state, length, position)
				local voiceOnSpecial = state.voiceOnSpecial
				if voiceOnSpecial then
					state.voiceOnSpecial = nil
					if not result then task.delay(voiceOnSpecial.specialAt, function() end) end
				end

				if state.model:GetAttribute("SpecialMin") and not result then
					if not state.eyeGlows then
						state.eyeGlows = {}
						for _, descendant in ipairs(state.model:GetDescendants()) do
							if
								descendant:IsA("BillboardGui") and descendant.Name == "EyeGlow"
								or descendant:IsA("PointLight") and descendant.Name == "EyeLight"
							then
								table.insert(state.eyeGlows, { descendant, descendant.Brightness })
							end
						end
					end
					for _, eyeGlow in ipairs(state.eyeGlows) do
						local instance, brightness = eyeGlow[1], eyeGlow[2]
						if instance.Parent then
							TweenService:Create(instance, TweenInfo.new(0.4, Enum.EasingStyle.Sine), {
								Brightness = brightness * 1.45,
							}):Play()
							task.delay(math.max(0.5, length - 0.6), function()
								if instance.Parent then
									TweenService:Create(instance, TweenInfo.new(0.6, Enum.EasingStyle.Sine), {
										Brightness = brightness,
									}):Play()
								end
							end)
						end
					end
				end
			end

			local specialMin = tonumber(state.model:GetAttribute("SpecialMin"))
			local specialMax = tonumber(state.model:GetAttribute("SpecialMax")) or specialMin and specialMin + 5
			local number = Random.new(state.seed + math.floor(now2)):NextNumber()
			state.nextSpecial = now2
				+ math.max(length, 0)
				+ (if specialMin then specialMin + number * (specialMax - specialMin) else 10 + number * 5)

			if Players.LocalPlayer:GetAttribute("PerformanceMode") == true then
				state.nextSpecial += (state.nextSpecial - now2) * 2
			end
		end
	elseif not flag and state.nextSpecial <= now2 then
		state.nextSpecial = now2 + 2
	end
	if flag2 then v = 0 end
	local area = state.area
	local worldPoint = area.cf:PointToWorldSpace(Vector3.new(x, 0, z))
	local groundY = area.groundY

	if not state.landed or now - state.placedAt < 0.72 then
		local elapsed2 = now - state.placedAt
		if elapsed2 < 0.32 then
			local progress = elapsed2 / 0.32
			groundY += (1 - progress * progress) * (state.h * 0.25 + 1.8)
		else
			if not state.landed then
				state.landed = true
				playLanding(state, Vector3.new(worldPoint.X, area.groundY, worldPoint.Z))
			end
			local v3 = (elapsed2 - 0.32) / 0.4
			if v3 < 1 then groundY += math.sin(v3 * math.pi) * (1 - v3) * 0.12 * state.h end
		end
	end

	if state.mode == "react" and state.reactT0 then
		if not state.reactShown then
			state.reactShown = true
			greetReact(state)
		end
		if state.hopFn then groundY += state.hopFn(now2 - state.reactT0) end
	end

	local v3 = 0
	if v < 0.5 then
		local angle = now2 * 0.6 + state.lookSeed
		v3 = (math.sin(angle) * 0.4 + math.sin(angle * 0.37) * 0.2) * (1 - v * 2)
	end

	local v4 = 0
	if state.rig.hasWings then
		local v5 = 0.07 + 0.11 * v
		state.flapAmp += (v5 - state.flapAmp) * math.min(1, elapsed * 2.5)
		state.flapPhase += elapsed * math.pi * 2 * (0.45 + 0.35 * v)
		v4 = math.sin(state.flapPhase) * state.flapAmp
	end
	local cframe = CFrame.new(worldPoint.X, groundY, worldPoint.Z) * area.cf.Rotation * CFrame.Angles(0, ry, 0)

	if flag and state.landed and not LocalPlayer:GetAttribute("PerformanceMode") then
		local t = now2 + state.lookSeed
		if state.petId == "CinderKite" then
			cframe *= CFrame.new(0, 0.43 + 0.15 * math.sin(t * 3.5), 0) * CFrame.Angles(0, 0, 0.06 * math.sin(t * 2.2))
		elseif state.petId == "AuroraFawn" and v > 0.05 then
			cframe *= CFrame.new(0, 0.22 * v * math.abs(math.sin(v2)), 0)
		end
	end
	local flag3 = state.anim ~= nil and state.lastCf == cframe and now2 - (state.posedAt or 0) < 0.5
	state.calm = flag3 and v < 0.001 and not flag2 and mode ~= "react" and mode ~= "greet"
	if not flag3 then
		state.lastCf = cframe
		state.posedAt = now2
		applyPose(state.rig, cframe, flag and not state.anim, v, v2, v3, now2, v4)
	end
	if state.anim then
		local vector3 = Vector3.new(worldPoint.X - state.pos.X, 0, worldPoint.Z - state.pos.Z)
		local magnitude = vector3.Magnitude
		state.anim:Locomotion(v, if elapsed > 0 and state.pos ~= Vector3.zero then magnitude / elapsed else 0, flag)
	end
	state.pos = Vector3.new(worldPoint.X, groundY, worldPoint.Z)

	if not flag3 then
		local cframeWorldPoint = cframe:PointToWorldSpace(state.top + Vector3.new(0, 0.35, 0))
		state.anchor.CFrame = CFrame.new(cframeWorldPoint)
	end

	local enabled = state.landed and playerInside(state.plot, state.area)
	if state.label.Enabled ~= enabled then state.label.Enabled = enabled end
end

local function scan(folder)
	for _, child in ipairs(folder:GetChildren()) do
		task.spawn(addPet, child)
	end
	folder.ChildAdded:Connect(function(child) task.spawn(addPet, child) end)
end
local PetPlots = Workspace:WaitForChild("PetPlots")
local function watchFolder(folder)
	if folder.Name == "PlacedPets" and folder:IsA("Folder") then scan(folder) end
end
for _, descendant in ipairs(PetPlots:GetDescendants()) do
	watchFolder(descendant)
end
PetPlots.DescendantAdded:Connect(watchFolder)

LocalPlayer:GetAttributeChangedSignal("FullCreatureSize"):Connect(function()
	local keys = {}
	for key in pairs(statesByMarker) do
		table.insert(keys, key)
	end
	for _, key in ipairs(keys) do
		removePet(key)
		if key.Parent then task.spawn(addPet, key) end
	end
end)

local v2 = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	or UserInputService:GetLastInputType() == Enum.UserInputType.Touch

UserInputService.LastInputTypeChanged:Connect(function(lastInputType)
	if lastInputType == Enum.UserInputType.Touch then
		v2 = true
		return
	end
	if lastInputType == Enum.UserInputType.MouseButton1 or lastInputType == Enum.UserInputType.Keyboard then
		v2 = false
	end
end)
local PadKit = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("PadKit"))
local petPlacementGui = Instance.new("ScreenGui")
petPlacementGui.Name = "PetPlacementGui"
petPlacementGui.ResetOnSpawn = false
petPlacementGui.DisplayOrder = 4
petPlacementGui.Enabled = false
local textLabel = Instance.new("TextLabel")
textLabel.AnchorPoint = Vector2.new(0.5, 1)
textLabel.Position = UDim2.new(0.5, 0, 1, -96)
textLabel.Size = UDim2.fromOffset(420, 30)
textLabel.BackgroundTransparency = 1
textLabel.Font = Enum.Font.FredokaOne
textLabel.TextSize = 22
textLabel.TextColor3 = Color3.new(1, 1, 1)
textLabel.Text = ""

local uiStroke = Instance.new("UIStroke")
uiStroke.Thickness = 2.4
uiStroke.Color = Color3.fromRGB(20, 18, 28)
uiStroke.Parent = textLabel

textLabel.Parent = petPlacementGui
local textButton = Instance.new("TextButton")
textButton.AnchorPoint = Vector2.new(1, 1)
textButton.Position = UDim2.new(1, -24, 1, -130)
textButton.Size = UDim2.fromOffset(150, 58)
textButton.BackgroundColor3 = Color3.fromRGB(80, 200, 90)
textButton.Font = Enum.Font.FredokaOne
textButton.TextSize = 28
textButton.TextColor3 = Color3.new(1, 1, 1)
textButton.Text = "PLACE"
textButton.Visible = false

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 14)
uiCorner.Parent = textButton
local uiStroke2 = Instance.new("UIStroke")
uiStroke2.Thickness = 3
uiStroke2.Color = Color3.fromRGB(20, 18, 28)
uiStroke2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
uiStroke2.Parent = textButton

textButton.Parent = petPlacementGui
petPlacementGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local preview
local endTime = 0

local flag = false
local plotFullNotice = Instance.new("ScreenGui")
plotFullNotice.Name = "PlotFullNotice"
plotFullNotice.ResetOnSpawn = false
plotFullNotice.DisplayOrder = 30
plotFullNotice.Enabled = false
local notice = textLabel:Clone()
notice.Name = "Notice"
notice.Size = UDim2.fromOffset(560, 30)
notice.Parent = plotFullNotice
plotFullNotice.Parent = LocalPlayer:WaitForChild("PlayerGui")
local noticeUiStroke = notice:FindFirstChildOfClass("UIStroke")
local count = 0

local function showPlotFull(p: number, capacity: number)
	if plotFullNotice.Enabled then return end
	count += 1
	local thisCount = count
	notice.Text = ("Plot full (%d/%d) - pick a pet up in Inventory"):format(p, capacity)
	notice.TextColor3 = Color3.fromRGB(255, 140, 140)
	notice.TextTransparency = 0
	if noticeUiStroke then noticeUiStroke.Transparency = 0 end
	plotFullNotice.Enabled = true
	pcall(function()
		require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UIFeedback")).Error()
	end)
	task.delay(2, function()
		if count ~= thisCount then return end
		TweenService:Create(notice, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
		if noticeUiStroke then
			TweenService:Create(noticeUiStroke, TweenInfo.new(0.25), { Transparency = 1 }):Play()
		end
		task.delay(0.27, function()
			if count == thisCount then plotFullNotice.Enabled = false end
		end)
	end)
end
local function hidePlotFull()
	count += 1
	plotFullNotice.Enabled = false
end

local function showReplaced(match: string)
	count += 1
	local thisCount = count
	notice.Text = ("Weakest animal replaced! %s returned to your backpack."):format(match)
	notice.TextColor3 = Color3.fromRGB(150, 255, 150)
	notice.TextTransparency = 0
	if noticeUiStroke then noticeUiStroke.Transparency = 0 end
	plotFullNotice.Enabled = true
	task.delay(2.6, function()
		if count ~= thisCount then return end
		TweenService:Create(notice, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
		if noticeUiStroke then
			TweenService:Create(noticeUiStroke, TweenInfo.new(0.25), { Transparency = 1 }):Play()
		end
		task.delay(0.27, function()
			if count == thisCount then plotFullNotice.Enabled = false end
		end)
	end)
end
LocalPlayer:GetAttributeChangedSignal("PlotReplaced"):Connect(function()
	local plotReplaced = LocalPlayer:GetAttribute("PlotReplaced")
	if type(plotReplaced) ~= "string" then return end
	local match = plotReplaced:match("^%d+|(.+)$")
	if match then showReplaced(match) end
end)
local flag2 = false

local function ownPlot()
	for _, child in ipairs(PetPlots:GetChildren()) do
		if child:GetAttribute("OwnerUserId") == LocalPlayer.UserId then return child end
	end
	return nil
end

local function placedCount()
	local placedPets = LocalPlayer:GetAttribute("PlacedPets")
	if type(placedPets) ~= "string" or placedPets == "" then return 0 end
	return #string.split(placedPets, ",")
end

local function clearPreview()
	if preview then preview.model:Destroy() end
	preview = nil
	petPlacementGui.Enabled = false
end

local color = Color3.fromRGB(90, 255, 110)
local color2 = Color3.fromRGB(255, 70, 70)
local color3 = Color3.fromRGB(170, 255, 190)
local color4 = Color3.fromRGB(255, 150, 150)

local function ghostPart(parent, name: string)
	local part = Instance.new("Part")
	part.Name = name
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end
local function makePreview(uid: string, petId: string)
	local placementPreview = cloneModel(petId)
	if not placementPreview then return nil end
	local tint = {}
	for _, descendant in ipairs(placementPreview:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.CastShadow = false
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			if descendant.Transparency < 1 then
				descendant.Transparency = math.max(descendant.Transparency, 0.45)
				table.insert(tint, { part = descendant, base = descendant.Color })
			end
		elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
			descendant.Transparency = math.max(descendant.Transparency, 0.45)
		elseif
			descendant:IsA("ParticleEmitter")
			or descendant:IsA("Beam")
			or descendant:IsA("Trail")
			or descendant:IsA("Light")
			or descendant:IsA("Fire")
			or descendant:IsA("Smoke")
			or descendant:IsA("Sparkles")
		then
			descendant.Enabled = false
		elseif descendant:IsA("BillboardGui") or descendant:IsA("SurfaceGui") then
			descendant.Enabled = false
		elseif descendant:IsA("Highlight") or descendant:IsA("Sound") then
			descendant:Destroy()
		end
	end
	local r = PlotRoam.Radius(placementPreview)

	local petInventory = LocalPlayer:FindFirstChild("PetInventory")
	local child = petInventory and petInventory:FindFirstChild(uid)
	if child then
		local size = CreatureScale.SizeOf(child)
		local success, result = pcall(CreatureScale.FactorFor, placementPreview, size, "Plot")
		if success and type(result) == "number" then r *= result end
		pcall(CreatureScale.ApplySize, placementPreview, size, "Plot")
		r *= applyGrowth(placementPreview, child)
		VisualMutation.ApplyAsync(placementPreview, petId, child)
	end
	local child2 = ownPlot()
	local area = child2 and PlotRoam.Area(child2)
	if area then r = CreatureScale.PlotRadius(r, area.hx, area.hz) end

	local pivot = placementPreview:GetPivot()
	local clamped = math.clamp(r * 0.6, 2.5, 9)
	local placementIndicator = Instance.new("Model")
	placementIndicator.Name = "PlacementIndicator"
	placementIndicator.Parent = placementPreview
	local ringParts = {}
	local part = ghostPart(placementIndicator, "Disc")
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(0.1, clamped * 2, clamped * 2)
	part.CFrame = pivot * CFrame.new(0, 0.05, 0) * CFrame.Angles(0, 0, math.rad(90))
	part.Transparency = 0.78
	table.insert(ringParts, part)
	local x = 2 * math.pi * clamped / 28 * 1.06
	local z = math.clamp(clamped * 0.06, 0.22, 0.45)
	for i = 1, 28 do
		local v = i / 28 * math.pi * 2
		local part2 = ghostPart(placementIndicator, "Ring")

		part2.Size = Vector3.new(x, 0.14, z)
		part2.CFrame = pivot * CFrame.Angles(0, -v, 0) * CFrame.new(0, 0.09, -clamped)
		part2.Transparency = 0.12
		table.insert(ringParts, part2)
	end
	placementPreview.Name = "PlacementPreview"
	placementPreview.Parent = placedPetsLocal
	return {
		uid = uid, petId = petId, model = placementPreview, r = r, x = 0, z = 0, yaw = 0, valid = false, init = false,
		tint = tint, ringParts = ringParts,
		colValid = nil,
	}
end
local function setPlacementColour(currentPreview, colValid: boolean)
	if currentPreview.colValid == colValid then return end
	currentPreview.colValid = colValid
	local color5 = if colValid then color else color2
	local color6 = if colValid then color3 else color4

	for _, v in ipairs(currentPreview.tint) do
		if v.part.Parent then v.part.Color = v.base:Lerp(color6, 0.6) end
	end
	for _, ringPart in ipairs(currentPreview.ringParts) do
		ringPart.Color = color5
	end
end

local function blocked(): boolean
	return LocalPlayer:GetAttribute("InThrowCinematic") == true
		or LocalPlayer:GetAttribute("IsThrowing") == true
		or LocalPlayer:GetAttribute("IsTraining") == true
end

local function tryPlace()
	local currentPreview = preview
	if currentPreview and not currentPreview.valid and os.clock() >= endTime then
		pcall(function()
			require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UIFeedback")).Error()
		end)
		return
	end
	if not currentPreview or not currentPreview.valid or os.clock() < endTime then return end
	local child = ownPlot()
	local area = child and PlotRoam.Area(child)
	if not area then return end
	local worldPoint = area.cf:PointToWorldSpace(Vector3.new(currentPreview.x, 0, currentPreview.z))
	local _, ry = area.cf:ToOrientation()
	endTime = os.clock() + 0.8
	PlacePet:FireServer(currentPreview.uid, worldPoint.X, worldPoint.Z, ry + currentPreview.yaw)

	local uid = currentPreview.uid
	task.spawn(function()
		local startTime = os.clock()
		while os.clock() - startTime < 2 do
			local placedPets = LocalPlayer:GetAttribute("PlacedPets")
			if type(placedPets) == "string" and table.find(string.split(placedPets, ","), uid) then
				pcall(function()
					require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UIFeedback")).Play("Place")
				end)
				return
			end
			task.wait(0.05)
		end
	end)
	clearPreview()
end
textButton.Activated:Connect(tryPlace)
local voidSpearHud
local function hotbarExtra()
	if not voidSpearHud or not voidSpearHud.Parent then
		local quickInventory = Players.LocalPlayer.PlayerGui:FindFirstChild("QuickInventory")
		voidSpearHud = quickInventory and quickInventory:FindFirstChild("VoidSpearHud", true)
	end
	return voidSpearHud ~= nil and voidSpearHud.Visible
end

local function attemptAtFullPlot()
	if not flag then return end
	local child = ownPlot()
	if child then
		showPlotFull(placedCount(), PlotRoam.Capacity(child))
	end
end

local childNames = {
	"SpearShopGui", "RobuxShopGui", "AnimalsGui", "PetIndexGui", "SettingsPanel", "LuckySpinGui", "TitlesGui",
	"SellGui", "ThrowPowerGui", "DailyRewardsGui", "CreaturePanelGui", "HunterGuildGui", "CommunityChestGui", "OfflineCashGui",
}
local function menuBlocksPlacement(): boolean
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return false end
	for _, childName in ipairs(childNames) do
		local screenGui = playerGui:FindFirstChild(childName)
		if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then return true end
	end
	return false
end
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or v2 then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 and menuBlocksPlacement() then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if flag then
			attemptAtFullPlot()
		else
			tryPlace()
		end
	end
end)
PadKit.Action("place", function(): boolean
	if menuBlocksPlacement() or not petPlacementGui.Enabled then return false end
	if flag then
		attemptAtFullPlot()
	else
		tryPlace()
	end
	return true
end)
PadKit.Action("placing", function()
	return petPlacementGui.Enabled and preview ~= nil and not menuBlocksPlacement()
end)
UserInputService.TouchTapInWorld:Connect(function(vector, flag3)
	if flag3 or menuBlocksPlacement() then return end
	if flag then
		attemptAtFullPlot()
	elseif preview then
		preview.tapRay = CurrentCamera:ViewportPointToRay(vector.X, vector.Y)
	end
end)

local function updatePlacement(dt: number)
	local carriedPetUid = LocalPlayer:GetAttribute("CarriedPetUid")
	local character = LocalPlayer.Character
	local carriedPet = character and character:FindFirstChild("CarriedPet")
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local child = ownPlot()
	local area = child and PlotRoam.Area(child)
	flag = false

	if
		type(carriedPetUid) ~= "string"
		or carriedPetUid == ""
		or not carriedPet
		or not humanoidRootPart
		or not child
		or not area
		or blocked()
		or os.clock() < endTime
	then
		clearPreview()
		if blocked() then
			hidePlotFull()
		end

		return
	end
	local localPoint = area.cf:PointToObjectSpace(humanoidRootPart.Position)
	if math.abs(localPoint.X) > area.hx + 8 or math.abs(localPoint.Z) > area.hz + 8 then
		clearPreview()
		return
	end

	flag2 = placedCount() >= PlotRoam.Capacity(child)
	petPlacementGui.Enabled = true
	local petId = carriedPet:GetAttribute("PetId")
	if preview and (preview.uid ~= carriedPetUid or preview.petId ~= petId) then
		clearPreview()
		petPlacementGui.Enabled = true
	end
	if not preview then
		if type(petId) ~= "string" then return end
		preview = makePreview(carriedPetUid, petId)
		if not preview then return end
	end
	local currentPreview = preview

	local function onPlane(ray: Ray)
		if ray.Direction.Y > -0.001 then return nil end
		local ratio = (area.groundY - ray.Origin.Y) / ray.Direction.Y
		return ray.Origin + ray.Direction * ratio
	end
	local v

	if PadKit.On() then
		v = humanoidRootPart.Position + humanoidRootPart.CFrame.LookVector * (currentPreview.r + 4)
	elseif v2 then
		local tapRay = currentPreview.tapRay
		v = tapRay and onPlane(tapRay)
			or humanoidRootPart.Position + humanoidRootPart.CFrame.LookVector * (currentPreview.r + 4)
	else
		local mouseLocation = UserInputService:GetMouseLocation()
		v = onPlane(CurrentCamera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y))
	end
	if not v then return end
	local cfLocalPoint = area.cf:PointToObjectSpace(v)
	if not currentPreview.init then
		currentPreview.x, currentPreview.z = cfLocalPoint.X, cfLocalPoint.Z
		currentPreview.init = true
	end
	local remaining = 1 - math.exp(-dt * 18)
	currentPreview.x += (cfLocalPoint.X - currentPreview.x) * remaining
	currentPreview.z += (cfLocalPoint.Z - currentPreview.z) * remaining
	if PlotRoam.Oversized(area, currentPreview.r) then currentPreview.x, currentPreview.z = 0, 0 end

	if not PlotRoam.IsValid(child, area, currentPreview.x, currentPreview.z, currentPreview.r) then
		local x, z = PlotRoam.Nearest(child, area, currentPreview.x, currentPreview.z, currentPreview.r)
		if x and z then
			currentPreview.x = x
			currentPreview.z = z
		end
	end

	local x, z = localPoint.X - currentPreview.x, localPoint.Z - currentPreview.z
	if x * x + z * z > 0.01 then currentPreview.yaw = math.atan2(-x, -z) end
	currentPreview.valid = PlotRoam.IsValid(child, area, currentPreview.x, currentPreview.z, currentPreview.r)
	setPlacementColour(currentPreview, currentPreview.valid)

	local v3 = math.sin(os.clock() * 4) * 0.5 + 0.5
	local ringParts = currentPreview.ringParts
	ringParts[1].Transparency = v3 * 0.1 + 0.72
	for i = 2, #ringParts do
		ringParts[i].Transparency = v3 * 0.2 + 0.05
	end

	local worldPoint = area.cf:PointToWorldSpace(Vector3.new(currentPreview.x, 0, currentPreview.z))
	currentPreview.model:PivotTo(
		CFrame.new(worldPoint.X, area.groundY, worldPoint.Z)
			* area.cf.Rotation
			* CFrame.Angles(0, currentPreview.yaw, 0)
	)
	textButton.Visible = v2 and currentPreview.valid and not PadKit.On()
	local hotbarExtra2 = hotbarExtra()
	textLabel.Position = UDim2.new(0.5, 0, 1, if PadKit.On() or hotbarExtra2 then -152 else -96)
	textLabel.Visible = Workspace.CurrentCamera.CameraType ~= Enum.CameraType.Scriptable
	if not currentPreview.valid then
		textLabel.Text = "Can't place here"
	elseif PadKit.On() then
		textLabel.Text = if flag2
			then ("Plot full: %s swaps out your weakest animal"):format(PadKit.Name(Enum.KeyCode.ButtonR2))
			else "Walk to choose the spot"
	elseif flag2 then
		textLabel.Text = v2 and "Plot full: PLACE swaps out your weakest animal"
			or "Plot full: click to swap out your weakest animal"
	else
		textLabel.Text = v2 and "Tap the ground to move, then PLACE" or "Click to place your animal"
	end

	textLabel.TextColor3 = if currentPreview.valid then Color3.new(1, 1, 1) else Color3.fromRGB(255, 140, 140)
end

local function declutter(_: number) end

local function watchChar(character)
	local function onChild(model)
		if model.Name == "CarriedPet" and model:IsA("Model") then
			local petId = model:GetAttribute("PetId")
			VisualMutation.ApplyAsync(model, if type(petId) == "string" then petId else nil, model)
			if model:GetAttribute("Sunbloom") then applyBloom(model) end
		end
	end
	for _, child in ipairs(character:GetChildren()) do
		onChild(child)
	end
	character.ChildAdded:Connect(onChild)
end
local function watchPlayer(player)
	if player.Character then watchChar(player.Character) end
	player.CharacterAdded:Connect(watchChar)
end
for _, player in ipairs(Players:GetPlayers()) do
	watchPlayer(player)
end
Players.PlayerAdded:Connect(watchPlayer)

task.spawn(function()
	local valuesByKey = {}
	while true do
		local flag = LocalPlayer:GetAttribute("ShowOtherPets") == false
		for _, player in ipairs(Players:GetPlayers()) do
			local carriedPet = player ~= LocalPlayer
				and player.Character
				and player.Character:FindFirstChild("CarriedPet")
			if carriedPet and (valuesByKey[carriedPet] == true) ~= flag then
				hideTree(carriedPet, flag)
				valuesByKey[carriedPet] = flag
				carriedPet:SetAttribute("LocalHidden", if flag then true else nil)
			end
		end
		for k in pairs(valuesByKey) do
			if not k.Parent then valuesByKey[k] = nil end
		end
		task.wait(0.4)
	end
end)

task.spawn(function()
	while true do
		task.wait(0.35)
		for instance, instance2 in pairs(table.clone(dict2)) do
			if not instance:IsDescendantOf(Workspace) then
				dict2[instance] = nil
			elseif not hiddenFor(instance2) then
				dict2[instance] = nil
				pcall(addPet, instance)
				task.wait()
			end
		end
	end
end)

local Lighting = game:GetService("Lighting")

RunService.RenderStepped:Connect(function(dt)
	frame += 1
	local menuBlur = Lighting:FindFirstChild("MenuBlur")
	local v = menuBlur ~= nil and menuBlur:IsA("BlurEffect") and menuBlur.Enabled and menuBlur.Size > 2
	greetTick(os.clock())
	if #list2 > 0 then stepPlotFx() end
	local _now = os.clock()
	updatePlacement(dt)
	local now = Workspace:GetServerTimeNow()
	local now2 = os.clock()
	local position = CurrentCamera.CFrame.Position

	local graphicsTier = require(game:GetService("ReplicatedStorage").Shared.GraphicsTier).Get()
	local performanceMode = Players.LocalPlayer:GetAttribute("PerformanceMode") == true or graphicsTier.petStep == true
	local petGap = graphicsTier.petGap or 1 / 95
	for _, state in pairs(statesByMarker) do
		if state.landed and now - state.placedAt > 0.9199999999999999 then
			local v3
			if state.calm then
				v3 = 0.0625
			elseif (state.pos - position).Magnitude > 45 then
				v3 = math.max(1 / 31, petGap * 1.6)
			else
				v3 = petGap
			end
			if now2 - state.lastUpdate < v3 - 0.002 then
				continue
			end
		end
		if hiddenFor(state.plot) then
			removePet(state.marker)
			dict2[state.marker] = state.plot
		else
			local distance = (state.pos - position).Magnitude
			local flag = not state.landed or now - state.placedAt < 0.82
			if distance < 300 or flag or state.pos == Vector3.zero then
				local viewportPoint = CurrentCamera:WorldToViewportPoint(state.pos + Vector3.new(0, state.h / 2, 0))
				local viewportSize = CurrentCamera.ViewportSize
				local v3 = state.h * 30 + 200
				local flag3 = viewportPoint.Z > -state.h
					and viewportPoint.X > -v3
					and viewportPoint.X < viewportSize.X + v3
					and viewportPoint.Y > -v3
					and viewportPoint.Y < viewportSize.Y + v3

				local flag4 = false
				if flag3 and not flag then
					local stepSlot = state.stepSlot
					if stepSlot == nil then
						stepSlot = math.random(0, 5)
						state.stepSlot = stepSlot
					end
					local v4
					if distance > 85 then
						v4 = if performanceMode then 3 else 1
					elseif performanceMode and distance > 45 then
						v4 = 2
					else
						v4 = 1
					end
					flag4 = v4 > 1 and (frame + stepSlot) % v4 ~= 0
				end
				if
					not flag4
					and (
						flag3 and (not v or now2 - state.lastUpdate >= 0.05)
						or flag
						or now2 - state.lastUpdate >= 0.25
					)
				then
					state.lastUpdate = now2

					update(
						state,
						now,
						now2,
						(flag3 or flag) and math.clamp(state.h / 45, 1, 2.1) * 140 > distance,
						position
					)
				end
			end
		end
	end
end)

-- Functions the bytecode holds but nothing creates:
do
	local instance, TweenService2, v3 -- captured from code that is gone
	local function unused()
		if instance.Parent then
			TweenService2:Create(instance, TweenInfo.new(v3.fadeOut or 0.4), { Volume = 0 }):Play()
			task.delay((v3.fadeOut or 0.4) + 0.05, function() instance:Destroy() end)
		end
	end

	local instance2 -- captured from code that is gone
	local function unused2()
		task.defer(function() instance2:Destroy() end)
	end

	local instance3 -- captured from code that is gone
	local function unused3()
		instance3:Destroy()
	end

	local function unused4(a, b): boolean
		return a.z < b.z
	end

	local list5 -- captured from code that is gone
	local function free(p: number, p2: number, p3: number): boolean
		for _, item in ipairs(list5) do
			if math.abs(p - item[1]) < (p3 + item[3]) / 2 and math.abs(p2 - item[2]) < 57.04 then
				return false
			end
		end
		return true
	end
end