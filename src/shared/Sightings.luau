local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local isStudio = RunService:IsStudio()
local parent = script.Parent
local newVector3, newCFrame, fromRGB = Vector3.new, CFrame.new, Color3.fromRGB
local deg, sin, cos = math.deg, math.sin, math.cos
local clamp, max, min = math.clamp, math.max, math.min
local Sightings = { Playing = false }
Sightings.ZONE = { Meadow = 1, Forest = 1, Jungle = 2, Paradise = 3 }
Sightings.Tear = "rbxassetid://111156558041025"

local byZone = {
	Meadow = {
		Vector3.new(-59, 43, -18), Vector3.new(-44, 32.4, -48), Vector3.new(56, 24.2, -60), Vector3.new(-44, 33.5, -72), Vector3.new(59, 27.7, -72),
		Vector3.new(56, 29.2, -76), Vector3.new(56, 29.2, -88), Vector3.new(-44, 37.5, -90), Vector3.new(68, 33.1, -100), Vector3.new(-44, 41.5, -108),
		Vector3.new(56, 33.1, -112),
		Vector3.new(-44, 45.6, -124), Vector3.new(56, 62.2, -126), Vector3.new(-44, 45.6, -136), Vector3.new(56, 62.2, -140), Vector3.new(-44, 45.6, -148),
		Vector3.new(56, 62.2, -152), Vector3.new(-44, 45.6, -152), Vector3.new(59, 58.3, -160), Vector3.new(-59, 65.2, -176), Vector3.new(41, 44.9, -176),
	},
	Forest = {
		Vector3.new(56, 33.1, -112), Vector3.new(-44, 45.6, -124), Vector3.new(56, 62.2, -140), Vector3.new(56, 62.2, -152), Vector3.new(-44, 45.6, -152),
		Vector3.new(59, 58.3, -160), Vector3.new(41, 44.9, -176), Vector3.new(-59, 65.2, -176), Vector3.new(-59, 65.2, -184), Vector3.new(-59, 69.3, -200),
		Vector3.new(-59, 69.3, -220),
		Vector3.new(-59, 72, -232), Vector3.new(-41, 60.1, -252), Vector3.new(-59, 80.1, -276), Vector3.new(-59, 84.2, -300), Vector3.new(41, 66.8, -308),
		Vector3.new(-41, 68.3, -316), Vector3.new(-41, 72.3, -328), Vector3.new(59, 89.7, -340),
	},
	Jungle = {
		Vector3.new(59, 243.8, -1335), Vector3.new(-59, 250.7, -1340), Vector3.new(59, 243.8, -1345), Vector3.new(-59, 249.8, -1350), Vector3.new(59, 246.8, -1365),
		Vector3.new(-59, 253.9, -1375), Vector3.new(-65, 258.3, -1385), Vector3.new(59, 250.9, -1390), Vector3.new(-53, 245.9, -1395), Vector3.new(59, 256, -1400),
		Vector3.new(-59, 255, -1415), Vector3.new(59, 256, -1415), Vector3.new(-59, 259.1, -1425), Vector3.new(59, 260.1, -1440), Vector3.new(-59, 261.2, -1450),
		Vector3.new(59, 265.2, -1455), Vector3.new(-59, 261.2, -1460), Vector3.new(59, 265.2, -1470), Vector3.new(59, 269.3, -1475), Vector3.new(-59, 265.3, -1475),
		Vector3.new(-59, 265.3, -1490), Vector3.new(59, 275.3, -1500), Vector3.new(-68, 273.9, -1510), Vector3.new(59, 275.3, -1515), Vector3.new(59, 279.4, -1525),
		Vector3.new(-59, 272.4, -1530), Vector3.new(-62, 278.5, -1550), Vector3.new(59, 281.5, -1565), Vector3.new(-59, 282.6, -1575), Vector3.new(62, 285.6, -1575),
		Vector3.new(59, 285.6, -1590), Vector3.new(62, 291.7, -1605), Vector3.new(-59, 289.7, -1625), Vector3.new(53, 284.9, -1630), Vector3.new(59, 290.7, -1635),
		Vector3.new(62, 298.6, -1655), Vector3.new(59, 293.8, -1665), Vector3.new(59, 297.9, -1690), Vector3.new(-62, 302.4, -1695), Vector3.new(74, 307.5, -1705),
		Vector3.new(-59, 302, -1710), Vector3.new(-59, 302, -1715), Vector3.new(59, 307.1, -1725), Vector3.new(-62, 306.1, -1730), Vector3.new(-59, 313.2, -1750),
		Vector3.new(59, 311.2, -1760), Vector3.new(-59, 313.2, -1765), Vector3.new(59, 311.2, -1770), Vector3.new(-62, 321.8, -1780), Vector3.new(-59, 317.2, -1795),
		Vector3.new(59, 315.2, -1795),
	},
	Paradise = {
		Vector3.new(59, 853.1, -5105), Vector3.new(-59, 854.1, -5110), Vector3.new(59, 853.1, -5115), Vector3.new(-59, 854.1, -5115), Vector3.new(-59, 861.3, -5160),
		Vector3.new(59, 865.3, -5180), Vector3.new(59, 865.3, -5185), Vector3.new(-68, 867.4, -5200), Vector3.new(59, 875.5, -5245), Vector3.new(59, 882.7, -5295),
		Vector3.new(-59, 887.8, -5325), Vector3.new(59, 889.8, -5325), Vector3.new(-59, 887.8, -5330), Vector3.new(59, 889.8, -5345), Vector3.new(59, 893.9, -5365),
		Vector3.new(-71, 897, -5375), Vector3.new(-59, 897, -5380), Vector3.new(59, 907.2, -5450), Vector3.new(-65, 907.2, -5450), Vector3.new(71, 911.3, -5475),
		Vector3.new(-59, 913.3, -5480), Vector3.new(-65, 917.4, -5510), Vector3.new(-59, 922.5, -5540), Vector3.new(-59, 922.5, -5545), Vector3.new(74, 925.6, -5550),
		Vector3.new(59, 927.6, -5575), Vector3.new(-59, 933.6, -5590), Vector3.new(-59, 933.6, -5595), Vector3.new(-59, 937.7, -5620), Vector3.new(65, 940.9, -5655),
		Vector3.new(-59, 942.9, -5660), Vector3.new(-59, 942.9, -5665), Vector3.new(65, 946, -5675), Vector3.new(59, 950.1, -5710), Vector3.new(-59, 951.1, -5710),
		Vector3.new(-59, 951.1, -5715), Vector3.new(59, 957.1, -5725), Vector3.new(-65, 957.2, -5755), Vector3.new(59, 961.2, -5760), Vector3.new(-59, 967.4, -5805),
		Vector3.new(59, 968.4, -5805), Vector3.new(59, 968.4, -5810), Vector3.new(-59, 967.4, -5815), Vector3.new(59, 971.5, -5840), Vector3.new(-68, 976.6, -5875),
		Vector3.new(59, 978.6, -5880), Vector3.new(71, 982.7, -5900), Vector3.new(-59, 980.7, -5900), Vector3.new(59, 982.7, -5905),
	},
}
local v = {
	rumble = { 9112795399, 0 }, voice = { 1846540347, 0.25 }, groan = { 9116637119, 0.7 }, back = { 9043343895, 1.95 },
	choir = { 1846714535, 0.5 }, wake = { 131937609084357, 0.04 }, rift = { 75944704766369, 0.5 },
	shut = { 131328809859901, 0 },
}
local v2 = {
	wisp = "rbxassetid://97722481719629",
	ember = "rbxassetid://105421136078343",
	glow = "rbxassetid://112127736032554",
	line = "rbxassetid://91620203345093",
}

local function smooth(value)
	value = clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function seg(sum, p, go): number
	return (clamp((sum - p) / (go - p), 0, 1))
end
local function ease(p, p2, p3)
	return smooth((p - p2) / (p3 - p2))
end

function Sightings.Due(p): boolean
	return tostring(LocalPlayer:GetAttribute("SightDue") or ""):find(tostring(p), 1, true) ~= nil
end
local function remote(): Instance?
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	return remotes and remotes:FindFirstChild("Sighting")
end
local foundSightingCast
local debounce = false
local function gui(): Instance?
	return LocalPlayer:FindFirstChildOfClass("PlayerGui")
end

function Sightings.Prepare()
	if debounce then return end
	debounce = true
	task.spawn(function()
		local instance = gui()
		local remote2 = remote()
		if not instance or not remote2 then
			debounce = false
			return
		end
		if not instance:FindFirstChild("SightingCast") then remote2:FireServer("fetch") end
		local startTime = os.clock()
		while os.clock() - startTime < 25 do
			local sightingCast = instance:FindFirstChild("SightingCast")
			if sightingCast and #sightingCast:GetDescendants() >= (sightingCast:GetAttribute("Count") or 1) then
				local list = {}
				for _, descendant in ipairs(sightingCast:GetDescendants()) do
					if
						descendant:IsA("MeshPart")
						or descendant:IsA("SpecialMesh")
						or descendant:IsA("SurfaceAppearance")
						or descendant:IsA("Decal")
					then
						table.insert(list, descendant)
					end
				end
				for _, v3 in pairs(v2) do
					table.insert(list, v3)
				end
				for _, v3 in pairs(v) do
					table.insert(list, "rbxassetid://" .. v3[1])
				end
				table.insert(list, Sightings.Tear)
				for i = 1, #list, 10 do
					pcall(function()
						ContentProvider:PreloadAsync(table.move(list, i, min(#list, i + 9), 1, {}))
					end)
				end
				if not sightingCast.Parent then
					break
				end
				foundSightingCast = sightingCast
				break
			end
			task.wait(0.2)
		end
		if not foundSightingCast then debounce = false end
	end)
end
function Sightings.Ready(): boolean
	return foundSightingCast ~= nil and foundSightingCast.Parent ~= nil
end
function Sightings.Forget()
	foundSightingCast = nil
	debounce = false
	local remote2 = remote()
	if remote2 then remote2:FireServer("bye") end
end

local st = { -0.68, -0.22, 16, 0.72, 0.24, -26 }
local v3
local function engine()
	if v3 then return v3 end
	local playerScripts = LocalPlayer:WaitForChild("PlayerScripts")
	v3 = {
		B = require(playerScripts:WaitForChild("RealmStory"):WaitForChild("DuelBody")), Actor = require(
			playerScripts:WaitForChild("Controllers")
				:WaitForChild("ThrowModules")
				:WaitForChild("HatchCine")
				:WaitForChild("AvatarActor")
		),
		U = require(playerScripts:WaitForChild("DimensionCrossingClient"):WaitForChild("Util")),
	}
	return v3
end
local function figure(parent, maid)
	local engine2 = engine()
	local eternalClone = foundSightingCast:FindFirstChild("Eternal"):Clone()

	local v
	for _, model in ipairs(eternalClone:GetDescendants()) do
		if model:IsA("Model") and model:FindFirstChild("Handle") and model:FindFirstChild("Energy") then
			local blade = model:Clone()
			model:Destroy()
			CollectionService:RemoveTag(blade, "StoryGreatsword")
			local parts = {}
			local localCFrames = {}
			local handle = blade.Handle
			for _, descendant in ipairs(blade:GetDescendants()) do
				if descendant:IsA("WeldConstraint") or descendant:IsA("JointInstance") then
					descendant:Destroy()
				elseif descendant:IsA("BasePart") then
					descendant.Anchored = true
					descendant.CanCollide = false
					descendant.CanQuery = false
					descendant.CanTouch = false
					descendant.CastShadow = false
					table.insert(parts, descendant)
					table.insert(localCFrames, handle.CFrame:ToObjectSpace(descendant.CFrame))
				end
			end
			blade.Name = "Blade"
			blade.Parent = parent
			v = {
				parts = parts,
				set = function(sword)
					local cframes = table.create(#localCFrames)
					for i, localCFrame in ipairs(localCFrames) do
						cframes[i] = sword * localCFrame
					end
					Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
				end,
			}

			break
		end
	end
	local actor, v4 = engine2.Actor.new(eternalClone, parent)
	eternalClone:Destroy()
	assert(actor, "sighting: " .. tostring(v4))
	maid:Add(actor)
	local v5 = { a = actor, eye = {}, glow = {}, body = {} }
	for _, light in ipairs(actor.model:GetDescendants()) do
		if light:IsA("Light") then table.insert(v5.glow, { light }) end
	end
	local eyeVFX = actor.model:FindFirstChild("EyeVFX")
	for _, descendant in ipairs(actor.model:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.CastShadow = false
			if eyeVFX and descendant:IsDescendantOf(eyeVFX) then
				table.insert(v5.eye, descendant)
			elseif descendant.Transparency < 0.99 then
				table.insert(v5.body, { descendant, 0 })
			end
		elseif descendant:IsA("Decal") then
			table.insert(v5.body, { descendant, 0, descendant.Parent })
		end
	end

	local glowPoint = eyeVFX and (eyeVFX:FindFirstChild("GlowPoint") or eyeVFX:FindFirstChildWhichIsA("BasePart"))
	for i, v6 in ipairs(if glowPoint then {
		{ 1.25, 0.95, fromRGB(255, 20, 14), 0.3, 3.4 },
		{ 0.5, 0.3, fromRGB(255, 104, 72), 0.05, 5 },
	} else {}) do
		local eyeLight = Instance.new("BillboardGui")
		eyeLight.Name = "EyeLight"
		eyeLight.LightInfluence = 0
		eyeLight.MaxDistance = 400
		eyeLight.StudsOffset = newVector3(0, 0, 0.55 + i * 0.05)
		eyeLight.Adornee = glowPoint
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.Size = UDim2.fromScale(1, 1)
		imageLabel.Image = v2.glow
		imageLabel.ImageColor3 = v6[3]
		imageLabel.ImageTransparency = v6[4]
		imageLabel.Parent = eyeLight
		eyeLight.Parent = parent
		table.insert(v5.glow, { eyeLight, UDim2.fromScale(v6[1], v6[2]), v6[5] })
	end
	for _, v6 in ipairs(v and v.parts or {}) do
		table.insert(v5.body, { v6, 0 })
	end
	actor:Show()
	v5.man = engine2.B.fighter(actor, { k = 0.62, s = 1.27, name = "E" })
	v5.man.back = { 1.3, 1.25, 0.95, 54 }
	local foundExtra
	for _, extra in ipairs(actor.extras) do
		local accessory = extra.part:FindFirstAncestorOfClass("Accessory")
		if
			accessory
			and accessory.Name:lower():find("cloak")
			and not extra.part:FindFirstChildWhichIsA("WrapLayer")
		then
			foundExtra = extra
		end
	end
	local cframe = newCFrame(0, 1.15, 0.713)
	local v6 = foundExtra and cframe:Inverse() * foundExtra.off
	v5.dark = Instance.new("Highlight")
	v5.dark.OutlineColor = fromRGB(126, 74, 210)
	v5.dark.OutlineTransparency = 1
	v5.dark.FillTransparency = 1
	v5.dark.DepthMode = Enum.HighlightDepthMode.Occluded
	v5.dark.Adornee = actor.model
	v5.dark.Parent = parent
	function v5.pose(cframe2, compile, sum, p, p2)
		v5.man:body(cframe2, engine2.B.sample(compile, sum), p, p2)
		v5.man:finish()
		if foundExtra then
			foundExtra.off = cframe
				* CFrame.Angles(-0.1 - sin(sum * 1.7) * 0.05 - sin(sum * 4.1) * 0.03, 0, sin(sum * 1.3) * 0.03)
				* v6
		end
		actor:Commit()
		if v then v.set(v5.man.sword) end
	end

	local result = fromRGB(112, 84, 168)
	local result2 = fromRGB(6, 2, 11)
	function v5.shade(p, amount, p2)
		v5.dark.FillColor = result:Lerp(result2, smooth(p * 2.2))
		v5.dark.FillTransparency = 1 - (amount + (0.97 - amount) * p)
		v5.dark.OutlineTransparency = 1 - p2 * (1 - smooth(p * 1.6))
	end

	function v5.measure(y)
		for _, v in ipairs(v5.body) do
			v[2] = clamp(((v[3] or v[1]).Position.Y - y) / 7.4, 0, 1)
		end
	end
	function v5.fade(callback)
		for _, v in ipairs(v5.body) do
			v[1].LocalTransparencyModifier = callback(v[2])
		end
	end

	function v5.look(p, p2: number)
		for _, v in ipairs(v5.eye) do
			v.LocalTransparencyModifier = if p2 > 0.25 then 0 else 1
		end
		for _, v in ipairs(v5.glow) do
			if v[2] then
				v[1].Enabled = p2 > 0.02
				v[1].Size = UDim2.new(v[2].X.Scale * p, 0, v[2].Y.Scale * p * p2, 0)
				v[1].Brightness = v[3] * p
			else
				v[1].Enabled = p2 > 0.25
			end
		end
	end
	return v5
end

local function through(cframe, dict, origin, p): boolean
	local localPoint = cframe:PointToObjectSpace(origin)
	local localVector = cframe:VectorToObjectSpace(p - origin)
	local maxValue = 0
	local minValue = 1
	for _, key in ipairs({ "X", "Y", "Z" }) do
		local v, entry, entry2 = dict[key] * 0.5, localPoint[key], localVector[key]
		if math.abs(entry2) < 1e-6 then
			if math.abs(entry) > v then return false end
		else
			local v4, v5 = (-v - entry) / entry2, (v - entry) / entry2
			if v4 > v5 then v4, v5 = v5, v4 end
			maxValue = max(maxValue, v4)
			minValue = min(minValue, v5)
			if maxValue > minValue then return false end
		end
	end
	return true
end

local function look(origin, p, raycastParams): RaycastResult?
	local sum = origin + p
	for _ = 1, 6 do
		local raycastResult = Workspace:Raycast(origin, sum - origin, raycastParams)
		if not raycastResult or raycastResult.Instance.Transparency < 0.7 then
			return raycastResult
		end
		origin = raycastResult.Position + p.Unit * 0.1
		if (sum - origin):Dot(p) <= 0 then return nil end
	end
	return nil
end

local function screens(childName, p)
	local result = {}
	local count = 0
	local function take(instance, maxDistance)
		for _, part in ipairs(instance and instance:GetDescendants() or {}) do
			count += 1
			if count % 900 == 0 then task.wait() end
			if
				part:IsA("BasePart")
				and part.Transparency < 0.7
				and part.LocalTransparencyModifier < 0.7
				and max(part.Size.X, part.Size.Y, part.Size.Z) > 0.8
				and (not maxDistance or (part.Position - p).Magnitude < maxDistance)
			then
				table.insert(result, { part.CFrame, part.Size })
			end
		end
	end
	local zones = Workspace:FindFirstChild("Zones")
	local zone = zones and zones:FindFirstChild(childName)
	take(zone and zone:FindFirstChild("Scenery"), 120)
	if childName == "Meadow" then
		local map = Workspace:FindFirstChild("Map")
		local lobby = map and map:FindFirstChild("Lobby")
		take(lobby and lobby:FindFirstChild("EnvDecor"), 90)
	end
	local effects = Workspace:FindFirstChild("Effects")
	take(effects and effects:FindFirstChild("HuntCine"), 160)
	return result
end

local function lensAt(position, vector, vector_2)
	if not vector_2 then
		return position
			+ Vector3.new(0, 0.6, 0)
			+ newVector3(vector.X - position.X, 0, vector.Z - position.Z).Unit * 1.5
	end
	local unit = newVector3(vector.X - vector_2.X, 0, vector.Z - vector_2.Z).Unit
	local cross = unit:Cross(Vector3.yAxis)
	return vector_2
		+ cross * (cross:Dot(position - vector_2) >= 0 and 2.3 or -2.3)
		+ Vector3.new(0, 0.9, 0)
		+ unit * 1.6
end
local function pick(zone, position, lookVector, vector)
	local v = vector or position
	local result = screens(zone, v)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = {
		Workspace:FindFirstChild("Map") or Workspace,
		Workspace:FindFirstChild("Zones") or Workspace,
	}
	local list = {}
	for _, vector_2 in ipairs(byZone[zone]) do
		local difference = vector_2 + Vector3.new(0, 6.55, 0) - v
		if difference.Magnitude > 44 and difference.Magnitude < 128 and difference.Unit.Y < 0.62 then
			local v4 = deg(math.acos(clamp(
				newVector3(lookVector.X, 0, lookVector.Z).Unit:Dot(newVector3(difference.X, 0, difference.Z).Unit),
				-1,
				1
			)))
			table.insert(list, { vector_2, v4 + math.abs(difference.Magnitude - 68) * 0.5 + (v4 < 16 and 14 or 0) })
		end
	end
	table.sort(list, function(a, b) return a[2] < b[2] end)
	for i = 1, min(#list, 14) do
		local vector_2 = list[i][1]
		local origin = lensAt(position, vector_2, vector)
		local raycastResult = Workspace:Raycast(vector_2 + Vector3.new(0, 2, 0), Vector3.new(0, -3, 0), raycastParams)
		local flag = raycastResult ~= nil and math.abs(raycastResult.Position.Y - vector_2.Y) < 0.7
		for _, v4 in ipairs({
			Vector3.new(1.9, 0, 0),
			Vector3.new(-1.9, 0, 0),
			Vector3.new(0, 0, 1.9),
			Vector3.new(0, 0, -1.9),
		}) do
			local raycastResult2 = flag
				and Workspace:Raycast(vector_2 + v4 + Vector3.new(0, 1.5, 0), Vector3.new(0, -2.6, 0), raycastParams)
			if not raycastResult2 then
				flag = false
				break
			end
		end

		local cross = newVector3(origin.X - vector_2.X, 0, origin.Z - vector_2.Z).Unit:Cross(Vector3.yAxis)
		for _, v4 in ipairs({
			Vector3.new(0, 7.15, 0),
			cross * 1.2 + Vector3.new(0, 6.55, 0),
			cross * -1.2 + Vector3.new(0, 6.55, 0),
			cross * 2.3 + Vector3.new(0, 4.7, 0),
			cross * -2.3 + Vector3.new(0, 4.7, 0),
			Vector3.new(0, 2.6, 0),
		}) do
			if not flag then
				break
			end
			local sum = vector_2 + v4
			if look(origin, sum - origin, raycastParams) then flag = false end
			if flag then
				for _, item in ipairs(result) do
					if through(item[1], item[2], origin, sum) then
						flag = false
						break
					end
				end
			end
		end

		if flag then return vector_2, i end
		if i % 4 == 0 then task.wait() end
	end
	return nil
end

local function anchor(parent, cframe, size)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = size or Vector3.one
	part.CFrame = cframe
	part.Parent = parent
	return part
end
local newNumberSequence, newNumberSequenceKeypoint, newColorSequence = NumberSequence.new, NumberSequenceKeypoint.new, ColorSequence.new
local function emitter(parent, items)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Rate = 0
	particleEmitter.LightInfluence = 0
	for k, item in pairs(items) do
		particleEmitter[k] = item
	end
	particleEmitter.Parent = parent
	return particleEmitter
end
local function wispOf(parent, value: number)
	return emitter(parent, {
		Texture = v2.wisp, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Color = newColorSequence(fromRGB(20, 9, 32), fromRGB(5, 2, 9)),
		LightEmission = 0, Brightness = 1, ZOffset = 0.8,
		Size = newNumberSequence({
			newNumberSequenceKeypoint(0, value * 0.5),
			newNumberSequenceKeypoint(0.5, value),
			newNumberSequenceKeypoint(1, value * 1.25),
		}),
		Transparency = newNumberSequence({
			newNumberSequenceKeypoint(0, 1),
			newNumberSequenceKeypoint(0.2, 0.25),
			newNumberSequenceKeypoint(0.65, 0.4),
			newNumberSequenceKeypoint(1, 1),
		}),
		Lifetime = NumberRange.new(0.9, 1.4), Speed = NumberRange.new(1.4, 3), Drag = 1, Acceleration = Vector3.new(0, 2.4, 0),
		SpreadAngle = Vector2.new(10, 10), Rotation = NumberRange.new(-14, 14), Orientation = Enum.ParticleOrientation.FacingCameraWorldUp, EmissionDirection = Enum.NormalId.Top,
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
	})
end
local function ashes(sighting, p, cframe, unit, callback)
	local random = Random.new()
	local list = {}
	local parts = {}
	local cframes = {}
	local list2 = {}
	for k, part in pairs(p.a.parts) do
		if k ~= "HumanoidRootPart" then
			table.insert(list2, { part, part.Size.X * part.Size.Y * part.Size.Z })
		end
	end
	local max = 0
	for _, item in ipairs(list2) do
		max += item[2]
	end
	for i = 1, 150 do
		local number = random:NextNumber(0, max)
		local entry = list2[1][1]
		for _, item in ipairs(list2) do
			number -= item[2]
			if number <= 0 then
				entry = item[1]
				break
			end
		end

		local x = 0.09 + 0.27 * random:NextNumber() ^ 1.7
		local part = anchor(
			sighting,
			cframe,
			newVector3(x, x * random:NextNumber(0.35, 1), x * random:NextNumber(0.7, 1.6))
		)
		local flag = i % 14 == 0
		part.Transparency = 0
		part.LocalTransparencyModifier = 1
		part.Material = if flag then Enum.Material.Neon else Enum.Material.SmoothPlastic
		if flag then
			part.Color = if i % 2 == 0 then fromRGB(196, 12, 34) else fromRGB(92, 24, 190)
		else
			part.Color = fromRGB(12, 8, 18):Lerp(fromRGB(40, 26, 62), random:NextNumber() ^ 2)
		end
		list[i] = {
			entry, newVector3(
				random:NextNumber(-0.55, 0.55) * entry.Size.X,
				random:NextNumber(-0.5, 0.5) * entry.Size.Y,
				random:NextNumber(-0.65, 0.65) * entry.Size.Z
			),
			nil, 0, unit * random:NextNumber(2.2, 6.5)
				+ newVector3(random:NextNumber(-0.8, 0.8), random:NextNumber(0.6, 3.4), random:NextNumber(-0.8, 0.8)),
			random:NextNumber(0.8, 1.5), random:NextUnitVector(), random:NextNumber(1.5, 6), random:NextNumber(0, 6),
		}
		parts[i] = part
		cframes[i] = newCFrame(0, -400, 0)
	end
	return function(x)
		for i, item in ipairs(list) do
			if not item[3] then
				local cframe2 = item[1].CFrame * item[2]
				local sum = callback((clamp((cframe2.Y - cframe.Position.Y) / 7.4, 0, 1))) + item[9] / 6 * 0.16
				if not (sum <= x) then
					continue
				end
				item[3] = cframe2
				item[4] = sum
				parts[i].LocalTransparencyModifier = 0
			end
			local difference = x - item[4]
			if difference > item[6] then
				if cframes[i].Y > -300 then
					cframes[i] = newCFrame(0, -400, 0)
					parts[i].LocalTransparencyModifier = 1
				end
			else
				local ratio = difference * difference / (difference + 0.35)
				local position = item[3]
					+ item[5] * ratio
					+ newVector3(
						sin(difference * 5 + item[9]) * 0.22,
						sin(difference * 4 + item[9] * 2) * 0.18,
						cos(difference * 5 + item[9]) * 0.22
					)
						* min(1, difference * 2)
				cframes[i] = newCFrame(position) * CFrame.fromAxisAngle(item[7], item[8] * difference + item[9])
				parts[i].LocalTransparencyModifier = smooth((difference / item[6] - 0.62) / 0.38)
			end
		end
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
end
local function emberOf(parent, p)
	return emitter(parent, {
		Texture = v2.ember, Color = newColorSequence(p), LightEmission = 0.9, Brightness = 4, ZOffset = 1.2, Size = newNumberSequence({
			newNumberSequenceKeypoint(0, 0),
			newNumberSequenceKeypoint(0.2, 0.34),
			newNumberSequenceKeypoint(1, 0),
		}),
		Lifetime = NumberRange.new(1.1, 2), Speed = NumberRange.new(1, 4.5), Drag = 1.2, Acceleration = Vector3.new(1.4, 3.4, 0.6),
		SpreadAngle = Vector2.new(40, 40), Rotation = NumberRange.new(-180, 180), EmissionDirection = Enum.NormalId.Top, Shape = Enum.ParticleEmitterShape.Box,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
	})
end
local function tear(sighting, cframe)
	local adornee = anchor(sighting, cframe * newCFrame(0, 4.4, 0), Vector3.new(0.2, 0.2, 0.2))
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.LightInfluence = 0
	billboardGui.Brightness = 2.3
	billboardGui.MaxDistance = 400
	billboardGui.Size = UDim2.fromScale(1, 1)
	billboardGui.Adornee = adornee
	billboardGui.Enabled = false
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.Image = Sightings.Tear
	imageLabel.ImageRectSize = Vector2.new(256, 1024)
	imageLabel.ScaleType = Enum.ScaleType.Stretch
	imageLabel.Parent = billboardGui
	billboardGui.Parent = adornee
	return function(p, p2, p3)
		billboardGui.Enabled = p > 0.02 and p2 > 0.02
		if not billboardGui.Enabled then return end
		billboardGui.Size = UDim2.fromScale(p * 2.15, 11.6 * p2)
		imageLabel.ImageRectOffset = Vector2.new(math.floor(p3 * 15) % 4 * 256, 0)
	end
end

local function birds(sighting, position, p)
	local random = Random.new()
	local list = ({})
	local parts = {}
	local cframes = {}
	for i = 1, 8 do
		local list2 = {
			position + newVector3(random:NextNumber(-9, 9), random:NextNumber(1, 6), random:NextNumber(-9, 9)),
			p * random:NextNumber(5, 11)
				+ newVector3(random:NextNumber(-7, 7), random:NextNumber(8, 13), random:NextNumber(-7, 7)),
			random:NextNumber(0, 6),
			random:NextNumber(0, 0.45),
			random:NextNumber(13, 18),
		}
		for j = 1, 3 do
			local part = anchor(
				sighting,
				newCFrame(list2[1]),
				if j == 1 then Vector3.new(0.34, 0.3, 1.05) else Vector3.new(1.05, 0.08, 0.6)
			)
			part.Transparency = 0
			part.LocalTransparencyModifier = 1
			part.Color = fromRGB(16, 13, 22)
			part.Material = Enum.Material.SmoothPlastic
			table.insert(parts, part)
		end
		list[i] = list2
	end
	return function(x)
		for i, item in ipairs(list) do
			local difference = x - item[4]
			local flag = difference <= 0 or difference > 3.4
			local position = item[1] + item[2] * max(0, difference) + newVector3(0, max(0, difference) ^ 2 * -1.1, 0)
			local cframe = CFrame.lookAt(position, position + newVector3(item[2].X, item[2].Y * 0.25, item[2].Z))
			local rz = sin(difference * item[5] + item[3]) * 0.9
			cframes[i * 3 - 2] = cframe
			cframes[i * 3 - 1] = cframe * newCFrame(0.12, 0.05, 0) * CFrame.Angles(0, 0, rz) * newCFrame(0.55, 0, 0)
			cframes[i * 3] = cframe * newCFrame(-0.12, 0.05, 0) * CFrame.Angles(0, 0, -rz) * newCFrame(-0.55, 0, 0)
			for j = 0, 2 do
				parts[i * 3 - j].LocalTransparencyModifier = if flag then 1 else 0
			end
		end
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

local function veins(sighting, position, position2)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = {
		Workspace:FindFirstChild("Map") or Workspace,
		Workspace:FindFirstChild("Zones") or Workspace,
	}
	local direction = (position - position2).Unit
	local unit = direction:Cross(Vector3.yAxis).Unit
	local random = Random.new(7)
	local list = {}
	local function run(p, y, limit, p2: number, p3: number, p4: number, color)
		local lastTarget
		for i = 0, limit do
			local position3 = position + unit * p + newVector3(0, y, 0)
			local raycastResult = look(
				position2,
				(position3 - position2).Unit * ((position3 - position2).Magnitude + 26),
				raycastParams
			)
			local sum = p3 + (1 - p3) * i / limit
			if raycastResult then
				local target = raycastResult.Position + raycastResult.Normal * 0.03
				if lastTarget and (target - lastTarget).Magnitude < 3.4 then
					local product = p2 * (1 - i * 0.75 / limit)
					local part = anchor(
						sighting,
						CFrame.lookAt((target + lastTarget) / 2, target),
						newVector3(product, product, (target - lastTarget).Magnitude + product * 0.6)
					)
					part.Material = Enum.Material.Neon
					part.Color = color
					part.LocalTransparencyModifier = 1
					part.Transparency = 0
					table.insert(list, { part, sum })
				end
				lastTarget = target
			else
				lastTarget = nil
			end
			if p2 > 0.07 and i > 1 and i < limit - 2 and random:NextNumber() < 0.34 then
				run(
					p,
					y,
					random:NextInteger(2, 4),
					p2 * 0.55,
					sum,
					p4 + (random:NextNumber() < 0.5 and -0.5 or 0.5),
					color
				)
			end
			p += p4 + random:NextNumber(-0.42, 0.42)
			y -= random:NextNumber(0.35, 0.8)
		end
	end
	for i = 1, 8 do
		run(
			(i - 4.5) * 0.62,
			0.35,
			11,
			0.11,
			math.abs(i - 4.5) * 0.05,
			(i - 4.5) * 0.09,
			if i % 3 == 0 then fromRGB(120, 20, 200) else fromRGB(190, 10, 34)
		)
	end
	return function(a, b)
		for _, item in ipairs(list) do
			item[1].LocalTransparencyModifier = 1 - b * smooth((a * 1.2 - item[2]) / 0.16)
		end
	end
end

function Sightings.Play(p, options)
	options = options or {}
	if Sightings.Playing or not Sightings.Ready() then return "not ready" end
	Sightings.Playing = true
	local currentCamera = Workspace.CurrentCamera
	local text = "nowhere"
	local flag = false
	local u = engine().U
	local maid = u.Maid.new()

	maid:Add(function() RunService:UnbindFromRenderStep("VeyrothSighting") end)
	local success, result = pcall(function()
		local base = options.base or currentCamera.CFrame
		local head = options.actor and options.actor.cf and options.actor.cf.Head
		local position = head and head.Position or nil
		local position2 = pick(options.zone, base.Position, base.LookVector, position)
		if not position2 then return end
		if options.stop and options.stop() then
			text = "stopped"
			return
		end
		local sighting = Instance.new("Folder")
		sighting.Name = "Sighting"
		sighting.Parent = Workspace:FindFirstChild("Effects") or Workspace
		maid:Add(sighting)
		local figure2 = figure(sighting, maid)
		local position3 = lensAt(base.Position, position2, position)
		position = position or position3
		local vector3 = newVector3(position.X - position2.X, 0, position.Z - position2.Z)
		local unit = vector3.Unit
		local cframe = CFrame.lookAt(position2, position2 + unit)
		local distance = (position2 + Vector3.new(0, 4.7, 0) - position3).Magnitude

		local v4 = { ls = { -4, 0, -12 }, le = { 14, 0, 0 }, rs = { -4, 0, 12 }, re = { 14, 0, 0 } }
		local function key(items)
			local result = {
				fy = 0, y = -0.06, yw = 0, st = st, tl = { 0, 0 }, w = { 4, 0, 0 }, n = { 3, 0, 0 }, bf = 0, bk = 1, ho = 0, fr = 0, a = 90, r = 214,
				ev = 0, g = 0, ar = 0, gl = 0, jt = 0, sp = 0, so = 0, dg = 0, lk = 1, x = 0, z = 0,
				ls = v4.ls, le = v4.le, rs = v4.rs, re = v4.re, h = { 0, 0, 0 }, al = { 4, -8, -4, -14, -2, 2 },
				sw = { 0, 0 },
			}

			for k, item in pairs(items) do
				result[k] = item
			end
			return result
		end

		local v5, v6

		if p == 1 then
			v5 = { turn = 1.15, zoom = { 0.3, 1.6 }, go = 3.35, eye = 4.62, back = 5.05, done = 6.05 }
			v6 = {
				key({ t = 0 }),
				{ t = 2.5, n = { 3, 0, 0 } },
				{ t = 3.3, n = { 5, 0, 11 }, e = "soft" },
				{ t = 9, n = { 5, 0, 11 } },
			}
		elseif p == 2 then
			v5 = { turn = 1.35, zoom = { 0.45, 1.9 }, go = 4.15, eye = 5.05, back = 5.5, done = 6.4 }
			v6 = {
				key({ t = 0, yw = -50, lk = 0, n = { 6, 14, 0 } }),
				{ t = 1.75, lk = 0, n = { 6, 14, 0 } },
				{ t = 3.35, lk = 1, n = { 2, 0, 0 }, e = "soft" },
				{ t = v5.go + 0.18, z = 0 },
				{ t = v5.go + 0.75, z = 1.7, e = "soft" },
				{ t = 9, z = 1.7 },
			}
		else
			v5 = { turn = 1.3, zoom = { 0.4, 1.9 }, near = 3.35, go = 5, eye = 5.05, back = 5.6, done = 6.8 }
			v6 = {
				key({ t = 0 }),
				{ t = 3.38, n = { 3, 0, 0 }, rs = v4.rs, re = v4.re, w = { 4, 0, 0 } },
				{
					t = 3.4,
					n = { -2, 0, 20 },
					w = { -13, 0, 5 },
					rs = { 10, 0, 24 },
					re = { 26, 0, 0 },
					ls = { 10, 0, -24 },
					le = { 26, 0, 0 },
				},
				{ t = 5, n = { -4, 0, 28 }, w = { -17, 0, 6 }, e = "soft" },
				{ t = 9, n = { -4, 0, 28 } },
			}
		end
		local compile = engine().B.compile(v6)
		figure2.look(1, 1)

		local v7 = if currentCamera.ViewportSize.Y < 520 then 0.84 else 1
		local function lensFov(x): number
			return (deg(math.atan(x * v7 / 2 / distance) * 2))
		end
		local lensFov2 = lensFov(if p == 3 then 15 else 14.6)
		local lensFov3 = lensFov(if p == 3 then 5.2 else 12)
		local v8 = if p == 3 then 4.6 else 4.5
		local y = if p == 3 then 6 else 4.9
		local sightingTone = Instance.new("ColorCorrectionEffect")
		sightingTone.Name = "SightingTone"
		sightingTone.Parent = currentCamera
		maid:Add(sightingTone)
		local v9 = if p == 1 then { -0.28, 0.06, fromRGB(236, 230, 246) }
			elseif p == 2 then { -0.22, 0.06, fromRGB(226, 232, 240) }
			else { -0.72, 0.16, fromRGB(206, 168, 206) }

		local children = {}
		for _, instance in ipairs({ Lighting, currentCamera }) do
			for _, child in ipairs(instance:GetChildren()) do
				if (child:IsA("DepthOfFieldEffect") or child:IsA("BlurEffect")) and child.Enabled then
					child.Enabled = false
					table.insert(children, child)
				end
			end
		end
		maid:Add(function()
			for _, child in ipairs(children) do
				if child.Parent then child.Enabled = true end
			end
		end)

		local emitters = {}
		local map = Workspace:FindFirstChild("Map")
		local skyAscension = map and map:FindFirstChild("SkyAscension")
		local worlds = skyAscension and skyAscension:FindFirstChild("Worlds")
		local effects = Workspace:FindFirstChild("Effects")
		local huntCine = effects and effects:FindFirstChild("HuntCine")
		for _, emitter2 in ipairs(huntCine and huntCine:GetDescendants() or {}) do
			if emitter2:IsA("ParticleEmitter") and emitter2.Enabled then
				emitter2.Enabled = false
			end
		end
		for _, instance in ipairs({
			worlds and worlds:FindFirstChild(options.zone),
			Workspace:FindFirstChild("AmbientMeadow"),
		}) do
			for _, emitter2 in ipairs(instance:GetDescendants()) do
				if emitter2:IsA("ParticleEmitter") and emitter2.Enabled then
					emitter2.Enabled = false
					emitter2:Clear()
					table.insert(emitters, emitter2)
				end
			end
		end
		maid:Add(function()
			for _, emitter2 in ipairs(emitters) do
				if emitter2.Parent then emitter2.Enabled = true end
			end
		end)

		local part = anchor(sighting, cframe * newCFrame(0, 5.5, 3.2))
		local pointLight = Instance.new("PointLight")
		pointLight.Color = fromRGB(150, 70, 255)
		pointLight.Range = 11
		pointLight.Brightness = if p == 1 then 0.8 else 2.2
		pointLight.Shadows = false
		pointLight.Parent = part
		local part2 = anchor(sighting, cframe * newCFrame(0, 6.4, -4.2))
		local pointLight2 = Instance.new("PointLight")
		pointLight2.Color = fromRGB(255, 214, 214)
		pointLight2.Range = 11
		pointLight2.Brightness = if p == 3 then 1.5 else 0.7
		pointLight2.Shadows = false
		pointLight2.Parent = part2

		local musicHold = u.musicHold(0.7)
		maid:Add(function() musicHold(2.2) end)
		local sfx = SoundService:FindFirstChild("SFX")
		local sounds = {}
		local sightingSound = Instance.new("Folder")
		sightingSound.Name = "SightingSound"
		sightingSound.Parent = SoundService
		maid:Add(function() task.delay(3, function() sightingSound:Destroy() end) end)
		local function play(key2, volume, playbackSpeed, duration)
			local sound = Instance.new("Sound")
			sound.SoundId = "rbxassetid://" .. v[key2][1]
			sound.Volume = if duration then 0 else volume
			sound.PlaybackSpeed = playbackSpeed or 1
			if sfx and sfx:IsA("SoundGroup") then sound.SoundGroup = sfx end
			sound.Parent = sightingSound
			sound:Play()
			if duration then
				TweenService:Create(sound, TweenInfo.new(duration), { Volume = volume }):Play()
			end
			table.insert(sounds, sound)
			return sound
		end
		local function quiet(duration)
			for _, instance in ipairs(sounds) do
				if instance.IsPlaying then
					TweenService:Create(instance, TweenInfo.new(duration), { Volume = 0 }):Play()
				end
			end
		end

		local v10 = {}
		local list

		if p == 1 then
			v10.feet, v10.chest = anchor(sighting, cframe * newCFrame(0, 0.6, 0), Vector3.new(3.4, 0.6, 2)), anchor(
				sighting,
				cframe * newCFrame(0, 3.8, 0),
				Vector3.new(2.6, 3.4, 1.6)
			)
			v10.w1, v10.w2, v10.e = wispOf(v10.feet, 3), wispOf(v10.chest, 3.4), emberOf(v10.chest, fromRGB(255, 46, 70))
			v10.ash = ashes(
				sighting,
				figure2,
				cframe,
				(cframe.RightVector * (position2.X > 0 and -1 or 1) + Vector3.new(0, 0.15, 0)).Unit,
				function(x) return v5.go + 0.08 + 0.95 * x end
			)
			list = {
				{ 0.05, function() play("rumble", 0.55, 0.8, 1) end },
				{ 1.2, function() play("choir", 0.1, 0.78, 0.4).TimePosition = 0.7 end },
				{ v5.eye - v.back[2] / 0.9, function()
						play("back", 0.42, 0.9)
					end },
				{ v5.go, function() v10.w1:Emit(4) end },
				{
					v5.go + 0.35,
					function()
						v10.w1:Emit(2)
						v10.w2:Emit(3)
					end,
				},
				{
					v5.go + 0.75,
					function()
						v10.w2:Emit(3)
						v10.e:Emit(5)
					end,
				},
				{
					v5.eye,
					function()
						v10.e:Emit(5)
						quiet(0.9)
					end,
				},
			}
		elseif p == 2 then
			v10.tear = tear(sighting, cframe * newCFrame(0, 0, 1.9))
			v10.mid = anchor(sighting, cframe * newCFrame(0, 4.3, 1.2), Vector3.new(1.2, 6, 0.6))
			v10.e = emberOf(v10.mid, fromRGB(196, 60, 255))
			v10.birds = birds(sighting, position2 + Vector3.new(0, 5, 0), -unit)
			list = {
				{ 0.05, function() play("rumble", 0.5, 0.9, 0.8) end },
				{ 1.7, function() play("voice", 0.15, 0.72, 0.5) end },
				{ v5.go - 0.2, function()
						play("rift", 0.34, 0.92)
					end },
				{
					v5.eye - 0.06,
					function()
						play("shut", 0.4, 1.06)
						v10.e:Emit(12)
					end,
				},
				{ v5.eye + 0.1, function() quiet(1) end },
			}
		else
			v10.veins = veins(sighting, position2, position3)
			list = {
				{ 0, function()
						play("groan", 0.5, 0.86).TimePosition = 0.6
					end },
				{ 0.05, function() play("rumble", 0.7, 0.7, 0.8) end },
				{ v5.near - 0.03, function()
						play("wake", 0.42, 0.8)
					end },
				{ v5.near + 0.1, function() play("voice", 0.17, 0.62, 0.3) end },
				{
					v5.go - 0.05,
					function()
						play("wake", 0.42, 0.66)
						quiet(1.3)
					end,
				},
			}
		end

		local reducedMotionEnabled = GuiService.ReducedMotionEnabled
		local elapsed = 0
		local lastSum
		local cframe2 = currentCamera.CFrame
		local fieldOfView = currentCamera.FieldOfView
		local currentCameraCFrame, currentCameraFieldOfView
		local done = false
		local flag2 = false
		local _cframe = CFrame.lookAt(position3, position2 + newVector3(0, y, 0))
		local flag3 = false
		local function flick(x)
			local difference = elapsed - x
			if difference > -0.05 and difference < 0.17 then
				return if difference < 0 then (difference + 0.05) / 0.05
					elseif difference < 0.07 then 1
					else 1 - (difference - 0.07) / 0.1
			end
			return 0
		end
		if options.start then options.start() end
		RunService:BindToRenderStep("VeyrothSighting", Enum.RenderPriority.Camera.Value + 6, function(dt)
			if done then return end
			local success, result = pcall(function()
				dt = min(dt, 1 / 15)
				if currentCameraCFrame == nil or currentCamera.CFrame ~= currentCameraCFrame then
					cframe2 = currentCamera.CFrame
				end
				if options.base then cframe2 = options.base end
				if
					currentCameraFieldOfView == nil
					or math.abs(currentCamera.FieldOfView - currentCameraFieldOfView) > 0.001
				then
					fieldOfView = currentCamera.FieldOfView
				end
				local previousSum = elapsed
				local sightHold = isStudio and tonumber(LocalPlayer:GetAttribute("SightHold"))
				if sightHold and sightHold < elapsed + dt then dt = max(0, sightHold - elapsed) end
				elapsed += dt
				if not lastSum and options.stop and elapsed < v5.back and options.stop() then
					lastSum = elapsed
					quiet(0.25)
				end
				for _, item in ipairs(list) do
					if not lastSum and item[1] > previousSum - 1e-9 and item[1] <= elapsed then
						item[2]()
					end
				end

				local alpha = ease(elapsed, 0, v5.turn)
				local v = ease(elapsed, v5.zoom[1], v5.zoom[2])
				if options.out and elapsed >= v5.back then
					if not flag2 then
						flag2 = true
						options.out()
					end
					if elapsed > v5.back + 0.34 then done = true end
				end
				if elapsed > v5.back and not options.out then
					alpha = 1 - ease(elapsed, v5.back + 0.1, v5.done)
					v = 1 - ease(elapsed, v5.back, v5.done - 0.25)
				end
				if lastSum then
					local remaining = 1 - smooth((elapsed - lastSum) / 0.28)
					alpha = min(alpha, remaining)
					v = min(v, remaining)
					if remaining <= 0 then done = true end
				end

				local flag4 = elapsed > v5.eye + 0.12
				if not flag4 then
					figure2.pose(cframe, compile, elapsed, dt, position)
					if not flag3 then
						flag3 = true
						figure2.measure(position2.Y)
					end
				end

				if options.actor and alpha > 0.01 and elapsed < v5.back then
					pcall(function()
						local actor = options.actor
						local clone = table.clone(actor.T)
						actor:Look(position2 + Vector3.new(0, 6.55, 0), alpha, 0.4)
						actor:Commit()
						actor.T = clone
					end)
				end
				local difference = elapsed - v5.go
				if p == 1 then
					figure2.shade(ease(difference, 0, 0.7), 0.1, 0)
					figure2.fade(function(x)
						return ease(difference, 0.06 + 0.95 * x, 0.26 + 0.95 * x)
					end)
					v10.ash(elapsed)
					figure2.look(1 + 0.45 * ease(difference, 0.3, 0.9), 1 - ease(elapsed, v5.eye - 0.02, v5.eye + 0.1))
				elseif p == 2 then
					v10.birds(elapsed - 0.12)
					v10.tear(
						3.5 * ease(difference, 0.02, 0.46) * (1 - ease(elapsed, v5.eye - 0.18, v5.eye + 0.04))
							+ (difference > 0 and elapsed < v5.eye + 0.24 and 0.16 or 0),
						min(ease(difference, -0.02, 0.24), 1 - ease(elapsed, v5.eye + 0.05, v5.eye + 0.24)),
						elapsed
					)
					figure2.shade(ease(difference, 0.2, 0.55), 0.09, 0.2)
					figure2.fade(function()
						return ease(difference, 0.55, 0.78)
					end)
					figure2.look(1 + 0.3 * ease(difference, 0.2, 0.7), 1 - ease(elapsed, v5.eye - 0.16, v5.eye - 0.04))
				else
					local flag5 = elapsed >= v5.near
					v10.veins(
						ease(elapsed, 1.1, 3.1) - 0.9 * ease(elapsed, v5.go + 0.1, v5.done - 0.3),
						sin(elapsed * 5) ^ 2 * 0.35 + 0.55 + (flag5 and 0.2 or 0)
					)
					figure2.shade(0, if flag5 then 0.11 else 0.17, if flag5 then 0.14 else 0.1)
					figure2.look((flag5 and 1.5 or 1.1) + sin(elapsed * 9) * 0.12, if elapsed >= v5.go then 0 else 1)
					if elapsed >= v5.go then figure2.fade(function() return 1 end) end
				end
				if flag4 then
					figure2.a:Hide()
					figure2.fade(function() return 1 end)
					figure2.look(1, 0)
					figure2.dark.Enabled = false
				end
				pointLight.Brightness = (p == 1 and 0.8 or 2.2) * (flag4 and 0 or 1)
				pointLight2.Enabled = not flag4

				ease(elapsed, v5.zoom[1], v5.zoom[2])
				local v11 = if reducedMotionEnabled then 0 else seg(elapsed, v5.zoom[1], v5.go)
				local v12
				if p == 3 then
					v12 = if elapsed >= v5.near and elapsed < v5.go + 0.35 then lensFov3 else lensFov2
				else
					v12 = lensFov2 + (lensFov3 - lensFov2) * v11
				end
				local y2
				if p == 3 then
					y2 = if elapsed >= v5.near and elapsed < v5.go + 0.35 then y else v8
				else
					y2 = v8 + (y - v8) * v11
				end
				local target = position2 + newVector3(0, y2, 0)
				local position4 = cframe2.Position:Lerp(position3, alpha)
				local cframe3 = CFrame.lookAt(position4, target)

				local v13 = math.atan2(-cframe2.LookVector.X, -cframe2.LookVector.Z)
				local v14 = math.asin(clamp(cframe2.LookVector.Y, -1, 1))
				local v15 = math.atan2(-cframe3.LookVector.X, -cframe3.LookVector.Z)
				local v16 = math.asin(clamp(cframe3.LookVector.Y, -1, 1))
				local v17 = (v15 - v13 + math.pi) % (2 * math.pi) - math.pi
				local cframe4 = newCFrame(position4)
					* CFrame.fromEulerAnglesYXZ(v14 + (v16 - v14) * alpha, v13 + v17 * alpha, 0)
				local fieldOfView2 = fieldOfView ^ (1 - v) * v12 ^ v
				if alpha > 0.995 and not reducedMotionEnabled then
					local scaledFieldOfView = fieldOfView2 / 70
					cframe4 *= CFrame.fromEulerAnglesYXZ(
						math.noise(elapsed * 0.7, 3.1) * 0.022 * scaledFieldOfView,
						math.noise(elapsed * 0.6, 7.7) * 0.026 * scaledFieldOfView,
						0
					)
				end
				if alpha <= 0 then cframe4 = cframe2 end
				currentCamera.CFrame = cframe4
				currentCamera.FieldOfView = fieldOfView2
				currentCameraCFrame, currentCameraFieldOfView = currentCamera.CFrame, currentCamera.FieldOfView
				local alpha2 = alpha
				sightingTone.Saturation, sightingTone.Contrast, sightingTone.TintColor = v9[1] * alpha2, v9[2] * alpha2, Color3.new(1, 1, 1):Lerp(v9[3], alpha2)
				if p == 3 and not lastSum then
					sightingTone.Brightness = -0.06 * alpha2
						- max(flick(v5.near), flick(v5.go), 0.4 * flick(v5.near - 0.32)) * 0.6
				else
					sightingTone.Brightness = 0
				end
				if not flag and v > 0.7 and elapsed < v5.go then
					local viewportPoint, onScreen = currentCamera:WorldToViewportPoint(
						position2 + Vector3.new(0, 6.55, 0)
					)
					if onScreen and viewportPoint.Z > 0 then flag = true end
				end
				if elapsed >= v5.done then done = true end
			end)
			if not success then
				done = true
				text = "error"
				warn("[Sightings] " .. tostring(result))
			end
		end)
		local startTime = os.clock()
		while not done and (os.clock() - startTime < 14 or isStudio and LocalPlayer:GetAttribute("SightHold")) do
			RunService.Heartbeat:Wait()
		end
		if text ~= "error" then text = lastSum and "cut" or "finished" end
		RunService:UnbindFromRenderStep("VeyrothSighting")
		currentCamera.FieldOfView = fieldOfView
		if currentCameraCFrame and currentCamera.CFrame == currentCameraCFrame and not options.base then
			currentCamera.CFrame = cframe2
		end
	end)
	pcall(maid.Clean, maid)
	if not success then
		warn("[Sightings] " .. tostring(result))
		text = "error"
	end
	Sightings.Playing = false
	if not options.test and flag then
		local remote2 = remote()
		if remote2 then remote2:FireServer("seen", p) end
		LocalPlayer:SetAttribute(
			"SightDue",
			(tostring(LocalPlayer:GetAttribute("SightDue") or ""):gsub(tostring(p), ""))
		)
	end
	Sightings.Forget()
	return text, flag
end

local v4
local count = 0
local function which(data)
	local v = type(data) == "table" and not data.Quick and not data.Auto and Sightings.ZONE[tostring(data.ZoneId)]
	return v and Sightings.Due(v) and (v ~= 1 or count >= 2) and v or nil
end
function Sightings.Landing(data)
	v4 = data
	if (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 1) == 0 then count += 1 end

	if which(data) then
		Sightings.Prepare()
	end
end

function Sightings.AfterClaim(instance, callback, actor)
	local data = v4
	local which2 = which(data)
	if not which2 or Sightings.Playing or not Sightings.Ready() then return end
	if
		LocalPlayer:GetAttribute("AutoThrowing")
		or GuiService.MenuIsOpen
		or ReplicatedStorage:GetAttribute("EventThrowLock") == true
	then
		return
	end
	local done = false
	task.spawn(function()
		Sightings.Play(which2, {
			zone = tostring(data.ZoneId),
			actor = actor,
			stop = function() return not callback() or GuiService.MenuIsOpen end,
			out = function() done = true end,
			start = function()
				for _, guiObject in ipairs(instance and instance:GetChildren() or {}) do
					if guiObject:IsA("GuiObject") then guiObject.Parent = nil end
				end
			end,
		})
		done = true
	end)
	while not done do
		RunService.Heartbeat:Wait()
	end
end
return Sightings