local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VisualMutation = {}
VisualMutation.HERO_MAX = 3
VisualMutation.FLOW_LAYER = false
VisualMutation.PLOT_MAX = 8

VisualMutation.LIVE_FLOW = true

VisualMutation.GPU_SURFACE = true

VisualMutation.METAL_FLOW = true

VisualMutation.METAL_FLOW_MATERIAL = nil

VisualMutation.METAL_FLOW_VARIANT = {
	Golden = "VM_GoldenFlow",
	Chrome = "VM_ChromeFlow",
}
VisualMutation.SKIN_WHITE_BODY = true
VisualMutation.PLOT_RANGE = 90
VisualMutation.PLOT_PICK = 0.5
VisualMutation.HERO_FPS = 10
VisualMutation.RETRY_DELAY = 6

VisualMutation.Eyes = {
	Golden = Color3.fromRGB(255, 244, 200),
	Chrome = Color3.fromRGB(150, 240, 255),
	Void = Color3.fromRGB(230, 150, 255),
	Rainbow = Color3.fromRGB(255, 255, 255),
	Astral = Color3.fromRGB(190, 245, 255),
}

VisualMutation.Crystal = {
	Golden = {
		Color3.fromRGB(255, 246, 200),
		Color3.fromRGB(255, 224, 130),
		Color3.fromRGB(240, 190, 70),
		Color3.fromRGB(200, 145, 40),
		Color3.fromRGB(150, 100, 25),
	},
	Chrome = {
		Color3.fromRGB(245, 250, 255),
		Color3.fromRGB(215, 225, 235),
		Color3.fromRGB(175, 188, 202),
		Color3.fromRGB(130, 142, 158),
		Color3.fromRGB(90, 100, 115),
	},
	Void = {
		Color3.fromRGB(225, 190, 255),
		Color3.fromRGB(185, 130, 250),
		Color3.fromRGB(140, 80, 225),
		Color3.fromRGB(95, 45, 175),
		Color3.fromRGB(55, 20, 120),
	},
	Rainbow = {
		Color3.fromRGB(255, 125, 125),
		Color3.fromRGB(255, 215, 110),
		Color3.fromRGB(130, 240, 140),
		Color3.fromRGB(110, 190, 255),
		Color3.fromRGB(200, 130, 255),
	},
	Astral = {
		Color3.fromRGB(220, 245, 255),
		Color3.fromRGB(160, 215, 255),
		Color3.fromRGB(110, 160, 250),
		Color3.fromRGB(80, 105, 215),
		Color3.fromRGB(55, 60, 160),
	},
}

local function validId(text): boolean
	return type(text) == "string" and string.match(text, "^rbxassetid://%d+$") ~= nil
end
VisualMutation.ValidId = validId

local function skinsFor(childName: string?, childName2: string): Instance?
	local mutationSkins = ReplicatedStorage:FindFirstChild("MutationSkins")
	local mutationSkin = mutationSkins and childName and mutationSkins:FindFirstChild(childName)
	-- Forest pets retain the exact rig and mesh names of their source pet.
	-- Keep explicit skins first so future unique finishes always take priority.
	if mutationSkins and childName and not mutationSkin then
		local spec = require(script.Parent.PetConfig).Get(childName)
		if spec and spec.SourceId then
			mutationSkin = mutationSkins:FindFirstChild(spec.SourceId)
		end
	end
	return mutationSkin and mutationSkin:FindFirstChild(childName2)
end
VisualMutation.SkinsFor = skinsFor

VisualMutation.LOAD_TIMEOUT = 20
local function loadAllRaw(textures): boolean
	if #textures == 0 then return false end
	local decals = {}
	local valuesByKey = {}
	for _, texture in ipairs(textures) do
		if not validId(texture) then
			return false
		end
		local decal = Instance.new("Decal")
		decal.Texture = texture
		table.insert(decals, decal)
		valuesByKey[texture] = false
	end
	local success = pcall(function()
		ContentProvider:PreloadAsync(decals, function(key: string, assetFetchStatus)
			if valuesByKey[key] ~= nil and assetFetchStatus == Enum.AssetFetchStatus.Success then
				valuesByKey[key] = true
			end
		end)
	end)
	for _, decal in ipairs(decals) do
		decal:Destroy()
	end
	if not success then return false end
	for k, value in pairs(valuesByKey) do
		if not value and ContentProvider:GetAssetFetchStatus(k) ~= Enum.AssetFetchStatus.Success then
			return false
		end
	end
	return true
end

local set = {}
local function loadAll(list): boolean
	local texts = {}
	for _, text in ipairs(list) do
		if not validId(text) then
			return false
		elseif not set[text] then
			if ContentProvider:GetAssetFetchStatus(text) == Enum.AssetFetchStatus.Success then
				set[text] = true
			else
				table.insert(texts, text)
			end
		end
	end
	if #texts == 0 then return true end
	list = texts
	local v
	local thread = coroutine.running()
	local done = false
	local flag = false
	local function finish(flag2: boolean)
		if done then return end
		done = true
		v = flag2
		if flag then task.spawn(thread) end
	end
	task.spawn(function()
		local success, result = pcall(loadAllRaw, list)
		finish(success and result == true)
	end)
	local thread2 = task.delay(VisualMutation.LOAD_TIMEOUT, function()
		finish(false)
	end)
	if not done then
		flag = true
		coroutine.yield()
	end
	pcall(task.cancel, thread2)
	if v == true then
		for _, item in ipairs(list) do
			set[item] = true
		end
	end
	return v == true
end
VisualMutation.LoadAll = loadAll

local function mapIds(instance)
	local result = { (instance:GetAttribute("Static")) }
	local maps = instance:GetAttribute("Maps")
	if type(maps) == "string" and maps ~= "" then
		for _, v in ipairs(string.split(maps, ",")) do
			table.insert(result, v)
		end
	end
	return result
end

local function frameList(instance)
	local frames = instance:GetAttribute("Frames")
	if type(frames) ~= "string" then return nil end
	local parts = string.split(frames, ",")
	if #parts < 2 then return nil end
	for _, part in ipairs(parts) do
		if not validId(part) then
			return nil
		end
	end
	return parts
end

local function rgb(red: number, green: number, blue: number): Color3
	return Color3.fromRGB(red, green, blue)
end
VisualMutation.Flow = {
	Golden = {
		pal = { rgb(255, 236, 160), rgb(255, 196, 70), rgb(255, 250, 225), rgb(240, 170, 40) },
		speed = 0.35,
		alpha = 0.55,
	},
	Chrome = {
		pal = { rgb(225, 245, 255), rgb(255, 228, 250), rgb(205, 255, 240), rgb(235, 235, 255) },
		speed = 0.3,
		alpha = 0.55,
	},
	Void = {
		pal = { rgb(150, 70, 255), rgb(215, 140, 255), rgb(100, 40, 220), rgb(190, 100, 255) },
		speed = 0.4,
		alpha = 0.5,
	},
	Astral = {
		pal = { rgb(70, 110, 255), rgb(150, 90, 255), rgb(240, 100, 230), rgb(90, 220, 255) },
		speed = 0.22,
		alpha = 0.5,
	},
	Rainbow = { hue = true, speed = 0.18, alpha = 0.5 },
}
local function palAt(pal, p: number)
	local len = #pal
	p = p % 1 * len
	local rounded = math.floor(p)
	local alpha = p - rounded
	alpha = alpha * alpha * (3 - alpha * 2)
	return pal[rounded + 1]:Lerp(pal[(rounded + 1) % len + 1], alpha)
end

local valuesByKey = {}
local connection
local function flowStep()
	local now = os.clock()
	local renderStepped = false
	for k, value in pairs(valuesByKey) do
		if k.Parent and value.shell.Parent then
			renderStepped = true
			local elapsed = now - value.t0
			local st = value.st
			value.shell.Color =
				if st.hue then Color3.fromHSV(elapsed * st.speed % 1, 0.62, 1) else palAt(st.pal, elapsed * st.speed)

			local max = math.max(value.body.Transparency, value.body.LocalTransparencyModifier)
			value.shell.Transparency = 1 - (1 - st.alpha) * (1 - max)
		else
			if value.shell.Parent then value.shell:Destroy() end
			valuesByKey[k] = nil
		end
	end

	if not renderStepped and connection then
		connection:Disconnect()
		connection = nil
	end
end
local function flowOff(key)
	local value = valuesByKey[key]
	if value then
		valuesByKey[key] = nil
		if value.shell.Parent then value.shell:Destroy() end
	end
end
local function flowOn(key, part, visualApplied: string, static: string?)
	local st = VisualMutation.Flow[visualApplied]
	if not st or valuesByKey[key] then return end
	local vmFlowLayer = part:Clone()
	for _, child in ipairs(vmFlowLayer:GetChildren()) do
		child:Destroy()
	end
	vmFlowLayer.Name = "VM_FlowLayer"
	vmFlowLayer:SetAttribute("VMShell", true)
	vmFlowLayer:SetAttribute("VM_Tex", nil)
	vmFlowLayer.Material = Enum.Material.ForceField
	vmFlowLayer.TextureID = if static and validId(static) then static else ""
	vmFlowLayer.Transparency = 1
	vmFlowLayer.CastShadow = false
	vmFlowLayer.CanCollide = false
	vmFlowLayer.CanQuery = false
	vmFlowLayer.CanTouch = false
	vmFlowLayer.Massless = true
	vmFlowLayer.Anchored = part.Anchored
	vmFlowLayer.Size = part.Size * 1.012
	vmFlowLayer.CFrame = part.CFrame
	if not part.Anchored then
		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = part
		weldConstraint.Part1 = vmFlowLayer
		weldConstraint.Parent = vmFlowLayer
	end
	vmFlowLayer.Parent = part.Parent
	if part.Anchored then
		local renderSteppedConnection
		renderSteppedConnection = game:GetService("RunService").RenderStepped:Connect(function()
			if not vmFlowLayer.Parent or not part.Parent then
				renderSteppedConnection:Disconnect()
				return
			end
			vmFlowLayer.CFrame = part.CFrame
		end)
	end
	valuesByKey[key] = { shell = vmFlowLayer, body = part, st = st, t0 = os.clock() - math.random() * 3 }
	connection = connection or game:GetService("RunService").RenderStepped:Connect(flowStep)
	flowStep()
end

local valuesByKey2 = {}
local dbg_Heroes = 0
local connection2
local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })

local function hook(instance)
	if object[instance] then return end
	object[instance] = true
	instance.Destroying:Once(function()
		object2[instance] = true
		local value = valuesByKey2[instance]
		if value and value.hero then dbg_Heroes -= 1 end
		valuesByKey2[instance] = nil
		local dbg_Entries = 0
		for _ in pairs(valuesByKey2) do
			dbg_Entries += 1
		end
		script:SetAttribute("Dbg_Entries", dbg_Entries)
		script:SetAttribute("Dbg_Heroes", dbg_Heroes)
	end)
end
VisualMutation.Stats = { swaps = 0, fallbacks = 0 }

local function tick()
	local now = os.clock()
	local flag = false
	for k, value in pairs(valuesByKey2) do
		if k.Parent then
			local hero = value.hero
			if hero then
				flag = true
				local last = math.floor((now - hero.t0) * hero.fps) % #hero.frames
				if last ~= hero.last then
					hero.last = last
					hero.body.TextureID = hero.frames[last + 1]
					VisualMutation.Stats.swaps += 1
				end
			end
		else
			if value.hero then dbg_Heroes -= 1 end

			if value.flow then
				pcall(value.flow.Stop)
				value.flow = nil
			end
			valuesByKey2[k] = nil
		end
	end

	if not flag and connection2 then
		connection2:Disconnect()
		connection2 = nil
	end
end
local function ensure()
	connection2 = connection2 or RunService.Heartbeat:Connect(tick)
end

local function restore(instance)
	flowOff(instance)
	for _, descendant in ipairs(instance:GetDescendants()) do
		if descendant:GetAttribute("VMShell") then descendant:Destroy() end
	end
	local value = valuesByKey2[instance]
	local parked, parkedOn
	if value then
		if value.hero then dbg_Heroes -= 1 end
		if value.flow then
			pcall(value.flow.Stop)
			value.flow = nil
		end
		value.base = nil
		parked = value.parked
		parkedOn = value.parkedOn
		valuesByKey2[instance] = nil
	end
	for _, descendant in ipairs(instance:GetDescendants()) do
		if descendant:IsA("SurfaceAppearance") and descendant:GetAttribute("VM") then
			descendant:Destroy()
		elseif descendant:IsA("SurfaceAppearance") and descendant:GetAttribute("VM_Color") ~= nil then
			descendant.Color = descendant:GetAttribute("VM_Color")
			descendant:SetAttribute("VM_Color", nil)
		elseif descendant:IsA("MeshPart") and descendant:GetAttribute("VM_Tex") ~= nil then
			descendant.TextureID = descendant:GetAttribute("VM_Tex")
			descendant:SetAttribute("VM_Tex", nil)
		end

		if descendant:IsA("BasePart") then
			if descendant:GetAttribute("VM_Color") ~= nil then
				descendant.Color = descendant:GetAttribute("VM_Color")
				descendant:SetAttribute("VM_Color", nil)
			end
			if descendant:GetAttribute("VM_Transp") ~= nil then
				descendant.Transparency = descendant:GetAttribute("VM_Transp")
				descendant:SetAttribute("VM_Transp", nil)
			end
		end
		if descendant:IsA("Light") and descendant:GetAttribute("VM_Color") ~= nil then
			descendant.Color = descendant:GetAttribute("VM_Color")
			descendant:SetAttribute("VM_Color", nil)
		end
		if descendant:IsA("ImageLabel") and descendant:GetAttribute("VM_Color") ~= nil then
			descendant.ImageColor3 = descendant:GetAttribute("VM_Color")
			descendant:SetAttribute("VM_Color", nil)
		end
	end
	if parked and parkedOn and parkedOn.Parent then parked.Parent = parkedOn end
	instance:SetAttribute("VisualApplied", nil)
end

local function isEye(descendant): boolean
	return string.find(string.lower(descendant.Name), "eye", 1, true) ~= nil
end

function VisualMutation.Apply(instance, childName: string?, value: string?, flag: boolean?): boolean
	local v = value or "Normal"
	if instance:GetAttribute("VisualApplied") == v then return true end
	restore(instance)
	instance:SetAttribute("VisualFallback", nil)
	if v == "Normal" then return true end
	-- The two winter dragons no longer share UVs with their fallback rigs.
	local winter = instance:GetAttribute("WinterRelic")
	local instance2 = if winter then nil else skinsFor(childName, v)
	if not instance2 and (winter or instance:GetAttribute("ForestRelic")) then
		-- Limited rigs have no biome UV skins. Tint their native surfaces, without
		-- replacing the model with a mismatched world skin. restore() reverses it.
		local tones = {
			Golden = Color3.fromRGB(255, 188, 42),
			Chrome = Color3.fromRGB(200, 233, 255),
			Void = Color3.fromRGB(155, 62, 254),
			Astral = Color3.fromRGB(70, 245, 255),
		}
		if not tones[v] and v ~= "Rainbow" then
			return false
		end
		local n = 0
		for _, part in instance:GetDescendants() do
			if part:IsA("BasePart") and part.Transparency < 1 then
				n += 1
				local tone = tones[v] or Color3.fromHSV((n * 0.163) % 1, 0.76, 1)
				part:SetAttribute("VM_Color", part.Color)
				part.Color = tone
				local layer = part:FindFirstChildOfClass("SurfaceAppearance")
				if layer then
					layer:SetAttribute("VM_Color", layer.Color)
					layer.Color = tone
				end
			end
		end
		instance:SetAttribute("VisualApplied", v)
		return true
	end
	if not instance2 then
		return false
	end
	local part = instance:FindFirstChild(instance2:GetAttribute("Part"), true)
	local static = instance2:GetAttribute("Static")
	local surfaceAppearance = instance2:FindFirstChildOfClass("SurfaceAppearance")
	local mappedIds = mapIds(instance2)
	hook(instance)

	local all = part ~= nil and part:IsA("MeshPart") and loadAll(mappedIds)
	if object2[instance] then return false end
	if not all then
		VisualMutation.Stats.fallbacks += 1
		instance:SetAttribute("VisualFallback", v)
		local styleMap = {
			Golden = { color = Color3.fromRGB(255, 198, 48), mat = Enum.Material.Metal, ref = 0.35, hl = Color3.fromRGB(255, 220, 80), out = Color3.fromRGB(255, 165, 20) },
			Chrome = { color = Color3.fromRGB(220, 232, 248), mat = Enum.Material.Metal, ref = 0.65, hl = Color3.fromRGB(210, 235, 255), out = Color3.fromRGB(160, 200, 240) },
			Void = { color = Color3.fromRGB(110, 35, 195), mat = Enum.Material.Neon, ref = 0, hl = Color3.fromRGB(150, 60, 255), out = Color3.fromRGB(60, 10, 120) },
			Rainbow = { color = Color3.fromRGB(255, 110, 200), mat = Enum.Material.Neon, ref = 0.1, hl = Color3.fromRGB(255, 140, 220), out = Color3.fromRGB(110, 255, 210) },
			Astral = { color = Color3.fromRGB(115, 175, 255), mat = Enum.Material.Neon, ref = 0.2, hl = Color3.fromRGB(130, 210, 255), out = Color3.fromRGB(185, 120, 255) },
		}
		local st = styleMap[v]
		if st and instance:IsA("Model") then
			for _, desc in ipairs(instance:GetDescendants()) do
				if desc:IsA("BasePart") and desc.Name ~= "RootPart" and desc.Name ~= "HumanoidRootPart" then
					local psa = desc:FindFirstChildOfClass("SurfaceAppearance")
					if psa then psa:Destroy() end
					if desc:IsA("MeshPart") then desc.TextureID = "" end
					desc.Color = st.color
					desc.Material = st.mat
					desc.Reflectance = st.ref
				end
			end
			local oldHl = instance:FindFirstChild("VM_FallbackHighlight")
			if oldHl then oldHl:Destroy() end
			local hl = Instance.new("Highlight")
			hl.Name = "VM_FallbackHighlight"
			hl.FillColor = st.hl
			hl.OutlineColor = st.out
			hl.FillTransparency = 0.65
			hl.OutlineTransparency = 0.2
			hl.DepthMode = Enum.HighlightDepthMode.Occluded
			hl.Parent = instance
			instance:SetAttribute("VisualApplied", v)
			return true
		end
		return false
	end
	if instance:GetAttribute("VisualApplied") ~= nil then return true end

	local v2 = {}
	part:SetAttribute("VM_Tex", part.TextureID)
	local partSurfaceAppearance = part:FindFirstChildOfClass("SurfaceAppearance")
	if partSurfaceAppearance and not partSurfaceAppearance:GetAttribute("VM") then
		v2.parked = partSurfaceAppearance
		v2.parkedOn = part
		partSurfaceAppearance.Parent = nil
	end
	if surfaceAppearance then
		local surfaceAppearanceClone = surfaceAppearance:Clone()
		surfaceAppearanceClone:SetAttribute("VM", true)
		surfaceAppearanceClone.Parent = part
	else
		part.TextureID = static
		local white = Color3.new(1, 1, 1)
		if VisualMutation.SKIN_WHITE_BODY and part.Color ~= white then
			part:SetAttribute("VM_Color", part.Color)
			part.Color = white
		end
	end
	local color = VisualMutation.Eyes[v] or Color3.new(1, 1, 1)
	local colors = VisualMutation.Crystal[v]
	for _, descendant in ipairs(instance:GetDescendants()) do
		if
			descendant:IsA("BasePart")
			and descendant ~= part
			and descendant.Material == Enum.Material.Neon
			and descendant.Transparency < 1
		then
			if isEye(descendant) then
				descendant:SetAttribute("VM_Color", descendant.Color)
				descendant.Color = color
			else
				descendant:SetAttribute("VM_Transp", descendant.Transparency)
				descendant.Transparency = 1
			end
		elseif
			colors
			and descendant:IsA("BasePart")
			and descendant ~= part
			and descendant.Transparency < 1
			and string.match(descendant.Name, "_IC%d+$")
		then
			local v3 = tonumber(string.match(descendant.Name, "_IC(%d+)$")) or 0
			descendant:SetAttribute("VM_Color", descendant.Color)
			descendant.Color = colors[math.clamp(v3 + 1, 1, #colors)]
		elseif descendant:IsA("Light") then
			descendant:SetAttribute("VM_Color", descendant.Color)
			descendant.Color = color
		elseif descendant:IsA("ImageLabel") and descendant:FindFirstAncestor("EyeGlow") then
			descendant:SetAttribute("VM_Color", descendant.ImageColor3)
			descendant.ImageColor3 = color
		end
	end
	valuesByKey2[instance] = v2
	instance:SetAttribute("VisualApplied", v)
	return true
end

function VisualMutation.SetHero(instance, childName: string?, flag: boolean, flag2: boolean?)
	local value = valuesByKey2[instance]
	if not value and flag and instance:GetAttribute("VisualApplied") ~= nil then
		value = {}
		valuesByKey2[instance] = value
	end
	if not value then return false end
	if not flag then
		flowOff(instance)
		if value.flow then
			pcall(value.flow.Stop)
			value.flow = nil
		end
		if value.base then
			if value.base.b.Parent and instance:GetAttribute("VisualApplied") ~= nil then
				value.base.b.TextureID = value.base.t
			end
			value.base = nil
		end
		local hero = value.hero
		if hero then
			dbg_Heroes -= 1
			value.hero = nil
			local instance2 = skinsFor(childName, instance:GetAttribute("VisualApplied"))
			hero.body.TextureID = if hero.sa
				then hero.body:GetAttribute("VM_Tex")
				else instance2 and instance2:GetAttribute("Static") or hero.body.TextureID
			if hero.sa then hero.sa.Parent = hero.body end
		end
		return true
	end
	if value.hero then return true end
	local visualApplied = instance:GetAttribute("VisualApplied")
	local instance2 = skinsFor(childName, visualApplied)
	if VisualMutation.GPU_SURFACE and instance2 then
		if value.flow then return true end
		local success, result = pcall(function()
			return require(script.Parent:WaitForChild("MutationSurface"))
		end)
		local part = instance:FindFirstChild(instance2:GetAttribute("Part"), true)
		if success and result.Supports(visualApplied) and part and part:IsA("MeshPart") then
			local instance3 = visualApplied == "Rainbow" and skinsFor(childName, "Chrome")
			local static = instance3 and instance3:GetAttribute("Static")
			if static and validId(static) and loadAll({ static }) then
				if valuesByKey2[instance] ~= value or object2[instance] or value.flow then
					return value.flow ~= nil
				end
				value.base = { b = part, t = part.TextureID }
				part.TextureID = static
			end
			value.flow = result.Start(part, visualApplied, flag2)
			return value.flow.alive
		end
	end

	if VisualMutation.LIVE_FLOW and instance2 and not frameList(instance2) then
		if not value.flow then
			local success, result = pcall(function()
				return require(script.Parent:WaitForChild("MutationFlow"))
			end)
			local part = instance:FindFirstChild(instance2:GetAttribute("Part"), true)
			if success and result and result.Supports(visualApplied) and part and part:IsA("MeshPart") then
				local currentPart = part
				local foundSurfaceAppearance
				for _, surfaceAppearance in ipairs(part:GetChildren()) do
					if surfaceAppearance:IsA("SurfaceAppearance") and surfaceAppearance:GetAttribute("VM") then
						currentPart = surfaceAppearance
						foundSurfaceAppearance = surfaceAppearance
					end
				end
				local functions
				if foundSurfaceAppearance and result.saWriteBlocked and VisualMutation.METAL_FLOW then
					currentPart = part
					local foundSurfaceAppearance2 = foundSurfaceAppearance
					local material, materialVariant = part.Material, part.MaterialVariant
					local materialVariant2 = VisualMutation.METAL_FLOW_VARIANT[visualApplied]
					local hasChild = materialVariant2 ~= nil
						and game:GetService("MaterialService"):FindFirstChild(materialVariant2) ~= nil
					functions = {
						onLive = function()
							if foundSurfaceAppearance2.Parent == part then
								foundSurfaceAppearance2.Parent = nil
							end
							if hasChild then
								part.Material = Enum.Material.Metal
								part.MaterialVariant = materialVariant2
							else
								local METAL_FLOW_MATERIAL = VisualMutation.METAL_FLOW_MATERIAL
								if METAL_FLOW_MATERIAL then part.Material = METAL_FLOW_MATERIAL end
							end
						end,
						onStop = function()
							if part.Parent and foundSurfaceAppearance2.Parent == nil then
								foundSurfaceAppearance2.Parent = part
							end
							if part.MaterialVariant ~= materialVariant then
								part.MaterialVariant = materialVariant
							end
							if part.Material ~= material then part.Material = material end
						end,
					}
				end
				local success2, result2 = pcall(
					result.Start,
					currentPart,
					visualApplied,
					instance2:GetAttribute("Static"),
					functions
				)
				if success2 then
					value.flow = result2
				else
					script:SetAttribute("Dbg_LastError", "flow: " .. tostring(result2))
				end
			else
				script:SetAttribute(
					"Dbg_LastError",
					"flow skipped " .. tostring(visualApplied) .. " okF=" .. tostring(success) .. " fb="
						.. tostring(part)
				)
			end
		end
		return value.flow ~= nil
	end

	if instance2 then
		local part = instance:FindFirstChild(instance2:GetAttribute("Part"), true)
		if VisualMutation.FLOW_LAYER and part and part:IsA("MeshPart") then
			flowOn(instance, part, visualApplied, instance2:GetAttribute("Static"))
		end
	end
	if dbg_Heroes >= VisualMutation.HERO_MAX then return valuesByKey[instance] ~= nil end
	local frames = instance2 and frameList(instance2)
	if not instance2 or not frames then return valuesByKey[instance] ~= nil end
	dbg_Heroes += 1
	if not loadAll(frames) or valuesByKey2[instance] ~= value or object2[instance] then
		dbg_Heroes -= 1
		return false
	end
	local child = instance:FindFirstChild(instance2:GetAttribute("Part"), true)
	local surfaceAppearance = child:FindFirstChildOfClass("SurfaceAppearance")
	if surfaceAppearance then surfaceAppearance.Parent = nil end
	local frameFPS = instance2:GetAttribute("FrameFPS")
	value.hero = {
		body = child, frames = frames, fps =
			if type(frameFPS) == "number" and frameFPS > 0 then frameFPS else VisualMutation.HERO_FPS,
		t0 = os.clock(), last = -1, sa = surfaceAppearance,
	}
	ensure()
	return true
end

function VisualMutation.Remove(instance)
	restore(instance)
end

function VisualMutation.VisualOf(value)
	local v
	if type(value) == "string" then
		v = value
	elseif typeof(value) == "Instance" then
		v = value:GetAttribute("Visual")
	elseif type(value) == "table" then
		if type(value.Mutation) == "table" then
			v = value.Mutation.Visual
		elseif type(value.M) == "table" then
			v = value.M.V
		elseif type(value.V) == "string" then
			v = value.V
		elseif type(value.Visual) == "string" then
			v = value.Visual
		end
	end
	return if type(v) == "string" and VisualMutation.Eyes[v] then v else "Normal"
end

VisualMutation.MAX_LOADS = 6

local list = {}
local object3 = setmetatable({}, { __mode = "k" })
local dbg_Loading = 0
local flag = false
local function priority(model)
	if model:GetAttribute("LocalHidden") then return 1_000_000_000 end
	local currentCamera = workspace.CurrentCamera
	if not currentCamera or not model:IsDescendantOf(workspace) then return 1_000_000 end
	local success, pivot = pcall(model.GetPivot, model)
	if not success then return 1_000_000 end
	local _, onScreen = currentCamera:WorldToViewportPoint(pivot.Position)
	local distance = (pivot.Position - currentCamera.CFrame.Position).Magnitude
	return if onScreen then distance else distance + 10000
end

local function dbg(p)
	script:SetAttribute("Dbg_Loading", dbg_Loading)
	script:SetAttribute("Dbg_Queue", #list)
	script:SetAttribute("Dbg_Fallbacks", VisualMutation.Stats.fallbacks)
	script:SetAttribute("Dbg_Entries", VisualMutation.Count())
	script:SetAttribute("Dbg_Heroes", dbg_Heroes)
	if p ~= nil then script:SetAttribute("Dbg_LastError", tostring(p)) end
end
local fn

local object4 = setmetatable({}, { __mode = "k" })
local object5 = setmetatable({}, { __mode = "k" })
local debounce = false
local function pickLoop()
	if debounce then return end
	debounce = true
	task.spawn(function()
		while true do
			local currentCamera = workspace.CurrentCamera
			local list = {}
			local flag = false
			for instance, v in pairs(object4) do
				flag = true
				if not instance.Parent or object2[instance] or instance:GetAttribute("VisualApplied") == nil then
					object4[instance] = nil
					if object5[instance] then
						object5[instance] = nil
						if instance.Parent then
							pcall(VisualMutation.SetHero, instance, v, false)
						end
					end
				elseif
					currentCamera
					and instance:IsDescendantOf(workspace)
					and not instance:GetAttribute("LocalHidden")
				then
					local success, pivot = pcall(instance.GetPivot, instance)
					if success then
						local distance = (pivot.Position - currentCamera.CFrame.Position).Magnitude
						local _, onScreen = currentCamera:WorldToViewportPoint(pivot.Position)
						if onScreen and distance <= VisualMutation.PLOT_RANGE then
							table.insert(list, { m = instance, d = distance })
						end
					end
				end
			end
			if not flag then
				break
			end
			table.sort(list, function(a, b) return a.d < b.d end)
			local mSet = {}
			for i = 1, math.min(#list, VisualMutation.PLOT_MAX) do
				mSet[list[i].m] = true
			end
			for k in pairs(object5) do
				if not mSet[k] then
					object5[k] = nil
					if k.Parent then pcall(VisualMutation.SetHero, k, object4[k], false) end
				end
			end
			for k in pairs(mSet) do
				if not object5[k] then
					object5[k] = true
					local entry = object4[k]
					task.spawn(function()
						local success, result = pcall(VisualMutation.SetHero, k, entry, true, true)
						if not success or not result then object5[k] = nil end
					end)
				end
			end
			task.wait(VisualMutation.PLOT_PICK)
		end
		debounce = false
	end)
end

local function run(data)
	dbg_Loading += 1
	dbg()
	local success, result = pcall(VisualMutation.Apply, data.model, data.petId, data.visual)
	if success and result == true then
		local instance = skinsFor(data.petId, data.visual)
		if instance and (frameList(instance) or VisualMutation.GPU_SURFACE) then
			object4[data.model] = data.petId
			pickLoop()
		end
	end

	dbg_Loading -= 1
	dbg(if success then nil else result)
	fn()
end
fn = function()
	while dbg_Loading < VisualMutation.MAX_LOADS and #list > 0 do
		local index, minPriority = 1, math.huge
		for i, item in ipairs(list) do
			local priority2 = priority(item.model)
			if priority2 < minPriority then
				index = i
				minPriority = priority2
			end
		end
		local v = table.remove(list, index)
		if object3[v.model] == v.visual then
			if v.model:GetAttribute("LocalHidden") then
				v.model:GetAttributeChangedSignal("LocalHidden"):Once(function()
					if object3[v.model] == v.visual then
						table.insert(list, v)
						fn()
					end
				end)
			else
				task.spawn(run, v)
			end
		end
	end
end

function VisualMutation.Prewarm(childName: string?, value, flag: boolean?)
	local childName2 = VisualMutation.VisualOf(value)
	if childName2 == "Normal" then return end
	local instance = skinsFor(childName, childName2)
	if not instance then return end
	local mappedIds = mapIds(instance)
	if flag and VisualMutation.GPU_SURFACE then
		local success, result = pcall(function()
			return require(script.Parent:WaitForChild("MutationSurface"))
		end)
		if success then result.Warm(childName2) end
		local instance2 = childName2 == "Rainbow" and skinsFor(childName, "Chrome")
		if instance2 then table.insert(mappedIds, (instance2:GetAttribute("Static"))) end
		task.spawn(loadAll, mappedIds)
		return
	end
	if flag and VisualMutation.LIVE_FLOW and not frameList(instance) then
		task.spawn(function()
			local success, result = pcall(function()
				return require(script.Parent:WaitForChild("MutationFlow"))
			end)
			if success and result and result.Supports(childName2) then
				local hasSurfaceAppearance = instance:FindFirstChildOfClass("SurfaceAppearance") ~= nil
				if hasSurfaceAppearance and result.saWriteBlocked and VisualMutation.METAL_FLOW then
					hasSurfaceAppearance = false
				end
				pcall(result.Prewarm, childName2, instance:GetAttribute("Static"), hasSurfaceAppearance)
			end
		end)
	end
	if flag then
		local parts = frameList(instance)
		if parts then
			for _, part in ipairs(parts) do
				table.insert(mappedIds, part)
			end
		end
	end
	task.spawn(loadAll, mappedIds)
end

function VisualMutation.ApplyAsync(model, petId: string?, value)
	local visual = VisualMutation.VisualOf(value)
	if visual == "Normal" then
		if model:GetAttribute("VisualApplied") ~= nil then restore(model) end
		object3[model] = nil
		return
	end
	if model:GetAttribute("VisualApplied") == visual or object3[model] == visual then return end
	object3[model] = visual
	model.Destroying:Once(function() object3[model] = nil end)
	table.insert(list, { model = model, petId = petId, visual = visual })

	if not flag then
		flag = true
		task.defer(function()
			flag = false
			fn()
		end)
	end
end
function VisualMutation.Count()
	local count = 0
	for _ in pairs(valuesByKey2) do
		count += 1
	end
	return count
end
function VisualMutation.HeroCount()
	return dbg_Heroes
end

return VisualMutation