local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local parent = script.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")
local AvatarActor = require(parent:WaitForChild("AvatarActor"))
local CineSpear = require(parent:WaitForChild("CineSpear"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local RarityRatingConfig = require(Shared:WaitForChild("RarityRatingConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local success, result = pcall(function() return require(Shared:WaitForChild("WeaponStyle")) end)
local success2, result2 = pcall(function()
	return require(Shared:WaitForChild("SpearHandlingConfig"))
end)

local HuntStage = { SLOPE = 0.16326 }
local clone
function HuntStage.zones()
	if not clone then
		clone = table.clone(ZoneConfig.Zones)
		table.sort(clone, function(a, b) return a.Order < b.Order end)
	end
	return clone
end
function HuntStage.tierOf(order: number): number
	return if order <= 6 then 1 elseif order <= 12 then 2 else 3
end
function HuntStage.plan(order: number, p: number?)
	local tier = p or HuntStage.tierOf(order)
	local list = if tier == 1 then {} elseif tier == 2 then { 0.36, 0.72 } else { 0.3, 0.58, 0.85 }
	local ks = {}
	local foci = {}
	for i, item in ipairs(list) do
		local clamped = math.max(1, math.round(order * item))
		ks[i] = clamped
		local entry = HuntStage.zones()[clamped]
		foci[i] = -(entry.StartDistance + (entry.EndDistance - entry.StartDistance) * 0.35)
	end
	return { tier = tier, ks = ks, foci = foci }
end

local dict = { Legendary = 2 }
function HuntStage.stompsOf(p)
	return dict[p and (p.Tier or PetConfig.TierOf(p)) or "Common"] or 1
end

function HuntStage.mount(folder, object, instance, instance2, p: number?)
	local spearHandle = instance:FindFirstChild("SpearHandle", true) or instance.PrimaryPart
	local scale = instance:GetScale()
	local tipOffset = instance:GetAttribute("TipOffset")
	local buttOffset = instance:GetAttribute("ButtOffset")
	local cineSpear = CineSpear.new(instance, spearHandle.Position + spearHandle.CFrame.LookVector * 100, folder)
	if instance2 then instance2:Destroy() end
	if object then object:Add(cineSpear) end
	if not tipOffset then
		tipOffset = cineSpear.length * 0.5
		buttOffset = cineSpear.length * 0.5
	end
	tipOffset *= scale
	buttOffset *= scale
	local v = tipOffset + buttOffset
	local v2 = p or math.clamp(8.6 / v, 1, 1.25)
	if v2 > 1.01 then
		cineSpear.model:ScaleTo(cineSpear.model:GetScale() * v2)
		cineSpear.handleOff = cineSpear.handle.CFrame:ToObjectSpace(cineSpear.model:GetPivot())
		tipOffset *= v2
		buttOffset *= v2
		v *= v2
	end
	local tipAxis = cineSpear.tipAxis
	local inverse = (
		CFrame.lookAt(Vector3.zero, tipAxis, if math.abs(tipAxis.Y) > 0.9 then Vector3.zAxis else Vector3.yAxis)
		+ tipAxis * ((tipOffset - buttOffset) / 2)
	):Inverse()
	return {
		spear = cineSpear,
		L = v,
		set = function(value) cineSpear:SetHandle(value * inverse) end,
	}
end

local v
local function wears(char): string
	local list = {}
	for _, child in ipairs(char:GetChildren()) do
		if child:IsA("Accessory") then
			table.insert(list, child.Name)
		elseif child:IsA("Shirt") then
			table.insert(list, child.ShirtTemplate)
		elseif child:IsA("Pants") then
			table.insert(list, child.PantsTemplate)
		elseif child:IsA("ShirtGraphic") then
			table.insert(list, child.Graphic)
		elseif child:IsA("BodyColors") then
			table.insert(
				list,
				child.TorsoColor3:ToHex() .. child.HeadColor3:ToHex() .. child.LeftArmColor3:ToHex()
					.. child.RightArmColor3:ToHex()
			)
		elseif child:IsA("BasePart") and child.Name == "Head" then
			table.insert(list, tostring(child.Size))
		end
	end
	table.sort(list)
	return table.concat(list, "|")
end
function HuntStage.Drop(p)
	p = p or v
	if p and p == v then
		v = nil
		pcall(p.actor.Destroy, p.actor)
	end
end
function HuntStage.Prepare(char)
	HuntStage.Drop()
	local w = wears(char)
	local avatarActor = AvatarActor.new(char, Workspace:FindFirstChild("Effects") or Workspace)
	if not avatarActor then return nil end
	avatarActor:Show()

	local cframe = char:GetPivot() * CFrame.new(0, -16, -6)
	pcall(function()
		avatarActor:SetPose(CFrame.new(cframe.Position), {})
		avatarActor:Commit()
	end)
	v = { actor = avatarActor, char = char, w = w }
	return v
end
function HuntStage.take(char, _)
	local v2 = v
	v = nil
	if not v2 then return nil end
	if v2.char == char and v2.actor.model and v2.actor.model.Parent and v2.w == wears(char) then
		return v2.actor
	end
	pcall(v2.actor.Destroy, v2.actor)
	return nil
end
function HuntStage.build(object)
	local char, folder, data, maid = object.char, object.folder, object.data, object.maid
	local actor = HuntStage.take(char, folder)
	local v
	if not actor then actor, v = AvatarActor.new(char, folder) end
	if not actor then error("actor: " .. tostring(v)) end
	maid:Add(actor)
	local spears = ReplicatedStorage.Assets:FindFirstChild("Spears")
	local function source(childName: string?, p)
		if type(childName) == "string" and spears and spears:FindFirstChild(childName) then
			local clone = spears[childName]:Clone()
			local heldScale = spears[childName]:GetAttribute("HeldScale")
			if type(heldScale) == "number" and heldScale > 0 then
				clone:ScaleTo(clone:GetScale() * heldScale)
			end
			return clone, clone
		end
		return p, nil
	end
	local spearId = object.spearId or char:GetAttribute("SpearId")
	local spear = type(spearId) == "string" and spears and spears:FindFirstChild(spearId)
	local extension = success2 and result2.Extensions and result2.Extensions[spearId] or {}
	local dualLeft = spear and spear:GetAttribute("DualLeft")
	local dualRight = spear and spear:GetAttribute("DualRight")
	local isString = extension.dual == true and type(dualLeft) == "string" and type(dualRight) == "string"
	local instance, v2 = source(if isString then dualRight else object.spearId, char:FindFirstChild("EquippedSpear"))
	if not instance then instance, v2 = source(spearId, nil) end
	assert(instance, "no spear model")

	local clone = if not v2 and instance then instance:Clone() else nil
	if clone then maid:Add(clone) end
	local result3 = HuntStage.mount(folder, maid, instance, v2)
	local result4
	if isString then
		local instance2, clone2 = source(dualLeft, nil)
		if instance2 then result4 = HuntStage.mount(folder, maid, instance2, clone2) end
	end
	local class = isString and "dual" or extension.heavy and "heavy" or "standard"
	local tint
	if success and type(spearId) == "string" then
		local success3, result5 = pcall(function() return result.Trail(spearId).Keypoints end)
		if success3 then
			local v3 = 0.25
			for _, v4 in ipairs(result5) do
				local _, saturation, value = v4.Value:ToHSV()
				if v3 < saturation * value then
					v3 = saturation * value
					tint = v4.Value
				end
			end
		end
	end
	local tint2
	if isString and success then
		pcall(function()
			local result5 = result.Get(spearId)
			local trailL = result5 and result5.trailL
			if type(trailL) == "table" then tint2 = trailL[2] or trailL[1] end
		end)
	end
	local zones = HuntStage.zones()
	local foundZone
	for _, zone in ipairs(zones) do
		if zone.Id == data.ZoneId then foundZone = zone end
	end
	local order = foundZone.Order
	local plan = object.plan or HuntStage.plan(order)
	local unit = Vector3.new(0, 1, 0.16326).Unit
	local unit2 = Vector3.new(0, 0.16326, -1).Unit
	local ground = data.Ground
	local worlds = {}
	for i, order2 in ipairs(plan.ks) do
		local zone = zones[order2]
		local position = data.Stops and data.Stops[i]
			or Vector3.new(0, ground.Y + (ground.Z - plan.foci[i]) * 0.16326, plan.foci[i])
		worlds[i] = {
			id = zone.Id,
			cf = CFrame.new(position),
			slope = 0.16326,
			name = zone.DisplayName,
			color = zone.Accent,
			luck = RarityRatingConfig.WorldLuckOf(zone.Id),
			order = order2,
			dist = -plan.foci[i],
		}
	end
	local crossings = {}
	if plan.tier == 1 then
		for i = 2, order do
			local zone = zones[i]
			table.insert(crossings, {
				f = math.clamp(zone.StartDistance / math.max(1, data.Distance), 0.05, 0.97),
				world = {
					id = zone.Id,
					name = zone.DisplayName,
					color = zone.Accent,
					luck = RarityRatingConfig.WorldLuckOf(zone.Id),
					order = i,
				},
			})
		end
	end
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	return {
		actor = actor, spear = result3.spear, folder = folder, gui = object.gui, len = result3.L, data = data, bare = object.bare, uiScale = math.clamp(
			math.min(viewportSize.X / 1280, viewportSize.Y / 720),
			0.55,
			1.5
		),
		setShaft = result3.set, setShaft2 = result4 and result4.set, spear2 = result4 and result4.spear, twin = result4
			and result4.L,
		class = class, tint = tint, tint2 = tint2,
		S0 = object.S0 or CFrame.new(0, 8, 4.2), worlds = worlds, crossings = crossings, laneLen = 1.05 + 0.05 * order,
		dest = {
			cf = CFrame.fromMatrix(ground, unit2:Cross(unit), unit, -unit2),
			name = foundZone.DisplayName,
			color = foundZone.Accent,
			dist = data.Distance,
		},
		tier = plan.tier, perfect = object.perfect, charge = 3.12, stomps = 1,
		open = plan.tier == 1 and "ground" or "leap", zones = zones, order = order, stompsOf = HuntStage.stompsOf, hatchOf = function(key)
			return data.Options[key]
		end,

		giant = function(flag: boolean?)
			local success, result = pcall(function()
				local v, v3 = source(if isString then (if flag then dualLeft else dualRight) else object.spearId, clone)
				if not v then v, v3 = source(spearId, nil) end
				return HuntStage.mount(folder, nil, v, v3, 96 / result3.L)
			end)
			if not success then
				warn("[HuntStage] giant:", result)
				return nil
			end
			local model = result.spear.model
			local parts = {}
			for _, descendant in ipairs(model:GetDescendants()) do
				if descendant:IsA("BasePart") then
					table.insert(parts, descendant)
					descendant.CastShadow = false
					descendant.LocalTransparencyModifier = 1
				elseif
					descendant:IsA("ParticleEmitter")
					or descendant:IsA("Trail")
					or descendant:IsA("Beam")
					or descendant:IsA("Light")
					or descendant:IsA("Highlight")
				then
					descendant:Destroy()
				end
			end
			return {
				model = model,
				L = result.L,
				set = result.set,
				parts = parts,
				destroy = function()
					pcall(result.spear.Destroy, result.spear)
					if model.Parent then model:Destroy() end
				end,
			}
		end,
	}
end
return HuntStage