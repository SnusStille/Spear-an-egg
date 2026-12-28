local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local DuelWorld = {}

local nameSet = {
	Camera = true,
	Terrain = true,
	PlacedPetsLocal = true,
	PlotOwnerDisplays = true,
	SelectiveOutlines = true,
	Effects = true,
	Projectiles = true,
}
local nameSet2 = { CorruptionSky = true, FxWarm = true, DuelGrade = true }
local nameSet3 = { EternalEncounterFx = true, GateChain_last = true }
local coreGuiTypes = {
	Enum.CoreGuiType.Chat,
	Enum.CoreGuiType.PlayerList,
	Enum.CoreGuiType.EmotesMenu,
	Enum.CoreGuiType.Backpack,
	Enum.CoreGuiType.Health,
}
local objs = {
	L = function() return Lighting end, W = function() return Workspace end, C = function(): Instance?
		return Workspace.Terrain:FindFirstChildOfClass("Clouds")
	end,
	A = function(): Instance? return Lighting:FindFirstChild("Atmosphere") end, S = function(): Instance?
		return Lighting:FindFirstChild("Sky")
	end,
	G = function(): Instance? return Lighting:FindFirstChild("ColorGrade") end, B = function(): Instance?
		return Lighting:FindFirstChild("Bloom")
	end,
	R = function(): Instance? return Lighting:FindFirstChild("SunRays") end,
}
local function same(value, color): boolean
	local typeName = typeof(value)
	if typeName == "number" then return math.abs(value - color) < 0.001 end
	if typeName == "Color3" then
		return math.abs(value.R - color.R) + math.abs(value.G - color.G) + math.abs(value.B - color.B) < 0.004
	end
	if typeName == "Vector3" then return (value - color).Magnitude < 0.01 end
	return value == color
end
local currentLast

local function cloak(data, instance)
	if data.seen[instance] then return end
	data.seen[instance] = true
	if
		instance:IsA("BasePart")
		or instance:IsA("Decal")
		or instance:IsA("ParticleEmitter")
		or instance:IsA("Beam")
		or instance:IsA("Trail")
		or instance:IsA("Fire")
		or instance:IsA("Smoke")
		or instance:IsA("Sparkles")
	then
		table.insert(data.pale, { instance, instance.LocalTransparencyModifier })
		instance.LocalTransparencyModifier = 1
		if instance:IsA("BasePart") and instance.CastShadow then
			instance.CastShadow = false
			table.insert(data.shade, instance)
		end
	elseif instance:IsA("Light") or instance:IsA("Highlight") or instance:IsA("LayerCollector") then
		table.insert(data.lamps, instance)
	end
end
local function cloakTree(currentValue, instance)
	if currentValue.roots[instance] then return end
	currentValue.roots[instance] = true
	cloak(currentValue, instance)
	for _, descendant in ipairs(instance:GetDescendants()) do
		cloak(currentValue, descendant)
	end
	table.insert(currentValue.conns, instance.DescendantAdded:Connect(function(descendant)
		if currentLast == currentValue then cloak(currentValue, descendant) end
	end))
end
local function lampsOff(currentLast)
	for _, lamp in ipairs(currentLast.lamps) do
		if lamp.Parent and lamp.Enabled then
			lamp.Enabled = false
			currentLast.lit[lamp] = true
		end
	end
end

local function objects(currentLast)
	for _, character in ipairs(Workspace:GetChildren()) do
		if
			not (
				nameSet[character.Name]
				or currentLast.names[character.Name]
				or nameSet3[character.Name]
				or currentLast.roots[character]
				or Players:GetPlayerFromCharacter(character)
			)
		then
			cloakTree(currentLast, character)
		end
	end
	for _, childName in ipairs({ "Effects", "Projectiles" }) do
		local child = Workspace:FindFirstChild(childName)
		if child then
			for _, child2 in ipairs(child:GetChildren()) do
				if not nameSet3[child2.Name] and not currentLast.roots[child2] then
					cloakTree(currentLast, child2)
				end
			end
		end
	end
	for _, instance in ipairs({ Lighting, Workspace.CurrentCamera }) do
		for _, child in ipairs(instance:GetChildren()) do
			if child:IsA("PostEffect") then
				if
					not nameSet2[child.Name]
					and (instance ~= Lighting or not currentLast.lightNames[child.Name])
					and child.Enabled
				then
					child.Enabled = false
					currentLast.lens[child] = true
				end
			elseif instance == Lighting then
				if not currentLast.lightNames[child.Name] then
					currentLast.moved[child] = true
					pcall(function() child.Parent = nil end)
				end
			elseif not nameSet2[child.Name] and not child:IsA("AudioListener") and not currentLast.roots[child] then
				cloakTree(currentLast, child)
			end
		end
	end
end
local function light(currentLast)
	for _, rule in ipairs(currentLast.rules) do
		local obj = rule.obj()
		if obj then
			local value = obj[rule.prop]
			if not same(value, rule.value) then
				currentLast.wanted[rule.key] = value
				obj[rule.prop] = rule.value
			end
		end
	end
end
local function silence(last)
	local sfx = SoundService:FindFirstChild("SFX")
	if sfx and sfx:IsA("SoundGroup") then
		last.group.Volume = sfx.Volume
		local huntMix = sfx:FindFirstChild("HuntMix")
		if huntMix then
			last.mix = huntMix
			huntMix.Parent = last.group
		end
		local crossingSounds = SoundService:FindFirstChild("CrossingSounds")
		if crossingSounds then
			for _, sound in ipairs(crossingSounds:GetChildren()) do
				if sound:IsA("Sound") and sound.SoundGroup == sfx then
					sound.SoundGroup = last.group
				end
			end
		end
	end
	if last.n % 20 ~= 1 then return end
	for _, soundGroup in ipairs(SoundService:GetDescendants()) do
		if
			soundGroup:IsA("SoundGroup")
			and soundGroup ~= last.group
			and not last.eq[soundGroup]
			and soundGroup.Name ~= "DuelMusic"
			and soundGroup.Name ~= "DuelMusicOld"
			and not soundGroup:FindFirstAncestorWhichIsA("SoundGroup")
		then
			local duelQuiet = Instance.new("EqualizerSoundEffect")
			duelQuiet.Name = "DuelQuiet"
			duelQuiet.Priority = 12
			duelQuiet.LowGain = -80
			duelQuiet.MidGain = -80
			duelQuiet.HighGain = -80
			duelQuiet.Parent = soundGroup
			last.eq[soundGroup] = duelQuiet
		end
	end
end
local function screen(currentLast)
	for _, screenGui in ipairs(LocalPlayer.PlayerGui:GetChildren()) do
		if screenGui:IsA("ScreenGui") and screenGui.Enabled and not screenGui:GetAttribute("CrossingGui") then
			screenGui.Enabled = false
			currentLast.guis[screenGui] = true
		end
	end
	if currentLast.n % 10 == 0 then
		for _, coreGuiType in ipairs(coreGuiTypes) do
			pcall(function()
				if StarterGui:GetCoreGuiEnabled(coreGuiType) then
					StarterGui:SetCoreGuiEnabled(coreGuiType, false)
					currentLast.core[coreGuiType] = true
				end
			end)
		end
	end
end

RunService.PreRender:Connect(function()
	local currentLast2 = currentLast
	if not currentLast2 then return end
	currentLast2.n += 1
	local success, result = pcall(function()
		if currentLast2.n > 3 then light(currentLast2) end
		objects(currentLast2)
		if currentLast2.n % 6 == 0 then lampsOff(currentLast2) end
		silence(currentLast2)
		screen(currentLast2)
		local currentCamera = Workspace.CurrentCamera
		if currentLast2.cf and currentCamera then
			if currentCamera.CameraType ~= Enum.CameraType.Scriptable then
				currentCamera.CameraType = Enum.CameraType.Scriptable
			end
			if currentCamera.CFrame ~= currentLast2.cf then
				currentCamera.CFrame = currentLast2.cf
				currentLast2.pushed += 1
			end
			if math.abs(currentCamera.FieldOfView - currentLast2.fov) > 0.01 then
				currentCamera.FieldOfView = currentLast2.fov
			end
		end
	end)
	if not success and not currentLast2.told then
		currentLast2.told = true
		warn("[Eternal] world: " .. tostring(result))
	end
end)

function DuelWorld.hold(maid)
	if currentLast then return end
	local look = ReplicatedStorage:FindFirstChild("EternalEncounter")
		and ReplicatedStorage.EternalEncounter:FindFirstChild("Look")
	local last = {
		n = 0,
		pushed = 0,
		rules = {},
		wanted = {},
		names = {},
		lightNames = {},
		seen = {},
		roots = {},
		pale = {},
		shade = {},
		lamps = {},
		lit = {},
		lens = {},
		moved = {},
		conns = {},
		eq = {},
		guis = {},
		core = {},
	}
	if look then
		for key, attribute in pairs(look:GetAttributes()) do
			local match, prop = key:match("^(%u)_(.+)$")
			if match and objs[match] then
				table.insert(last.rules, { key = key, obj = objs[match], prop = prop, value = attribute })
			end
		end
		for match in (look:GetAttribute("Names") or ""):gmatch("[^\n]+") do
			last.names[match] = true
		end
		for match in (look:GetAttribute("LightNames") or ""):gmatch("[^\n]+") do
			last.lightNames[match] = true
		end
	else
		for _, child in ipairs(Workspace:GetChildren()) do
			last.names[child.Name] = true
		end
		for _, child in ipairs(Lighting:GetChildren()) do
			last.lightNames[child.Name] = true
		end
	end
	last.home = Instance.new("Folder")
	last.home.Name = "DuelWorldAudio"
	last.group = Instance.new("SoundGroup")
	last.group.Name = "DuelSfx"
	last.group.Volume = 1
	last.group.Parent = last.home
	last.home.Parent = SoundService
	currentLast = last
	DuelWorld.group = last.group
	DuelWorld.last = last
	silence(last)
	maid:Add(function()
		if currentLast ~= last then return end
		currentLast = nil
		DuelWorld.group = nil
		for _, conn in ipairs(last.conns) do
			conn:Disconnect()
		end

		for _, localTransparencyModifiers in ipairs(last.pale) do
			localTransparencyModifiers[1].LocalTransparencyModifier = localTransparencyModifiers[2]
		end
		for _, v in ipairs(last.shade) do
			v.CastShadow = true
		end
		for k in pairs(last.lit) do
			k.Enabled = true
		end
		for k in pairs(last.lens) do
			if k.Parent then k.Enabled = true end
		end
		for k in pairs(last.moved) do
			pcall(function() k.Parent = Lighting end)
		end
		for k in pairs(last.guis) do
			if k.Parent then k.Enabled = true end
		end
		for coreGuiType in pairs(last.core) do
			pcall(function() StarterGui:SetCoreGuiEnabled(coreGuiType, true) end)
		end
		for _, rule in ipairs(last.rules) do
			local obj = rule.obj()
			local entry = last.wanted[rule.key]
			if obj and entry ~= nil and same(obj[rule.prop], rule.value) then
				obj[rule.prop] = entry
			end
		end
		local sfx = SoundService:FindFirstChild("SFX")
		if last.mix and sfx then pcall(function() last.mix.Parent = sfx end) end
		for _, instance in pairs(last.eq) do
			if instance.Parent then
				local tween = TweenService:Create(
					instance,
					TweenInfo.new(
						if instance.Parent.Name == "SFX" then 0.6 else 3,
						Enum.EasingStyle.Quad,
						Enum.EasingDirection.Out
					),
					{ LowGain = 0, MidGain = 0, HighGain = 0 }
				)
				tween.Completed:Connect(function() instance:Destroy() end)
				tween:Play()
			end
		end
		task.delay(6, function() last.home:Destroy() end)
	end)
end

function DuelWorld.view(cf, fov)
	local currentLast2 = currentLast
	if not currentLast2 then return end
	if (cf ~= nil) ~= (currentLast2.cf ~= nil) and RunService:IsStudio() then
		LocalPlayer:SetAttribute("DuelPicture", if cf then true else nil)
	end
	currentLast2.cf = cf
	currentLast2.fov = fov
end
return DuelWorld