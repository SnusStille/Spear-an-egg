local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")
local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local RescueVault = require(Shared:WaitForChild("RescueVault"))
local vault
local GiantEggConfig = require(Shared:WaitForChild("GiantEggConfig"))
local FxKit = require(Shared:WaitForChild("FxKit"))
local NoticeBanner = require(Shared:WaitForChild("NoticeBanner"))
local ThrowModules = script.Parent:WaitForChild("ThrowModules")
local TrainCombat = require(ThrowModules:WaitForChild("TrainCombat"))
local Moves = require(ThrowModules.TrainCombat:WaitForChild("Moves"))
local CombatFx = require(ThrowModules:WaitForChild("CombatFx"))
local Egg = require(script:WaitForChild("Egg"))
local Hud = require(script:WaitForChild("Hud"))
local Leap = require(script:WaitForChild("Leap"))
local Numbers = require(script:WaitForChild("Numbers"))
local Reward = require(script:WaitForChild("Reward"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local GiantEggFx = Remotes:WaitForChild("GiantEggFx")
local GiantEggAct = Remotes:WaitForChild("GiantEggAct")
local GiantEggJoin = Remotes:WaitForChild("GiantEggJoin")
local newVector3, newCFrame = Vector3.new, CFrame.new
local rad = math.rad
local white = Color3.new(1, 1, 1)
local Center = GiantEggConfig.Center

local intervals = { standard = 0.44, dual = 0.42, heavy = 0.62 }

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local function screen(name, displayOrder)
	local screenGui = Instance.new("ScreenGui")
	local sibling = Enum.ZIndexBehavior.Sibling
	screenGui.Name = name
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = displayOrder
	screenGui.ZIndexBehavior = sibling
	screenGui.Parent = PlayerGui
	return screenGui
end
local screenGui = screen("GiantEggHUD", 6)
local screenGui2 = screen("GiantEggNumbers", 7)
screenGui2.IgnoreGuiInset = true
local giantEggFx = Instance.new("Folder")
giantEggFx.Name = "GiantEggFx"
giantEggFx.Parent = Workspace:FindFirstChild("Effects") or Workspace
local numbers = Numbers.new(screenGui2)

local Sounds = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Sounds")
local sfx = SoundService:WaitForChild("SFX", 10)
local nows = {}
local function play(childName: string, value: number?, value2: number?, worldPosition: Vector3?)
	local sound = Sounds:FindFirstChild(childName)
	if not sound or nows[childName] and os.clock() - nows[childName] < 0.04 then return end
	nows[childName] = os.clock()
	local soundClone = sound:Clone()
	soundClone.SoundGroup = sfx
	soundClone.Volume, soundClone.PlaybackSpeed = sound.Volume * (value or 1), (value2 or 1) * sound.PlaybackSpeed
	local attachment
	if worldPosition then
		attachment = Instance.new("Attachment")
		attachment.WorldPosition = worldPosition
		attachment.Parent = Workspace.Terrain
		soundClone.RollOffMode, soundClone.RollOffMinDistance, soundClone.RollOffMaxDistance = Enum.RollOffMode.InverseTapered, 22, 170
	end
	soundClone.Parent = attachment or SoundService
	soundClone:Play()
	Debris:AddItem(
		attachment or soundClone,
		math.max(
			2.5,
			(soundClone.TimeLength > 0 and soundClone.TimeLength or 4) / math.max(0.2, soundClone.PlaybackSpeed) + 0.3
		)
	)
end
local function any(p: string, max: number, value, value2, worldPosition)
	play(p .. math.random(1, max), value, (value2 or 1) * (0.96 + 0.08 * math.random()), worldPosition)
end

local result
local v
local v2 = { id = 0, n = 0, since = 0, charge = 0, dmg = 0 }
local v3 = -1
local sign = -1
local v4 = -1
local fighting = false
local debounce = false
local flag = false
local v5 = false
local v6 = 0
local valuesByKey = {}
local v7
local userIds = {}
local function now(): number
	return Workspace:GetServerTimeNow()
end
local function throwing(): boolean
	return LocalPlayer:GetAttribute("IsThrowing") == true
		or LocalPlayer:GetAttribute("InThrowCinematic") == true
		or LocalPlayer:GetAttribute("ThrowMode") == "aiming"
		or LocalPlayer:GetAttribute("ThrowMode") == "entering"
end
local function char()
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoidRootPart and humanoid and humanoid.Health > 0 then
		return character, humanoidRootPart, humanoid
	end
	return nil, nil, nil
end

local lastLiveEventState, egg
local function owner()
	local liveEventState = ReplicatedStorage:GetAttribute("LiveEventState")
	if liveEventState ~= lastLiveEventState then
		lastLiveEventState = liveEventState
		egg = nil
		if type(liveEventState) == "string" and liveEventState:find('"egg"', 1, true) then
			local success, result = pcall(HttpService.JSONDecode, HttpService, liveEventState)
			if success and type(result) == "table" and type(result.egg) == "table" then
				egg = result.egg
			end
		end
	end
	return egg
end
local function coming(p: number)
	return GiantEggConfig.Coming({ egg = owner() }, p)
end
local function autoOn(): boolean
	if not GiantEggConfig.On() or ReplicatedStorage:GetAttribute("GiantEggSchedule") ~= true then return false end
	local adminEvent = ReplicatedStorage:GetAttribute("AdminEvent")
	local eventPrep = ReplicatedStorage:GetAttribute("EventPrep")
	return not (adminEvent ~= nil and adminEvent ~= "" and adminEvent ~= false or eventPrep ~= nil and eventPrep ~= "" and eventPrep ~= false)
end

local sum = Vector3.zero
local sum2 = Vector3.zero
local rz = 0
local sum3 = 0
local cframe
local function kick(p: number, vector3: Vector3?)
	if UserInputService.VREnabled or game:GetService("GuiService").ReducedMotionEnabled then
		return
	end
	local currentCamera = Workspace.CurrentCamera
	if vector3 and vector3 ~= vector3 then vector3 = nil end
	local vector
	if vector3 then
		vector = currentCamera.CFrame:VectorToObjectSpace(vector3)
	else
		vector = newVector3(math.random() - 0.5, math.random() - 0.5, 0)
	end
	if vector ~= vector or p ~= p then return end
	sum2 += newVector3(math.clamp(vector.X, -1, 1), math.clamp(vector.Y, -1, 1), math.clamp(vector.Z, -1, 1) * 0.6)
		* 9
		* p
		+ newVector3(0, p * -3, 0)
	sum3 += (math.random() < 0.5 and 1 or -1) * 0.34 * p
end
RunService:BindToRenderStep("GiantEggCamUndo", Enum.RenderPriority.Camera.Value - 5, function()
	if cframe then
		local currentCamera = Workspace.CurrentCamera
		if currentCamera.CameraType == Enum.CameraType.Custom then
			currentCamera.CFrame *= cframe:Inverse()
		end
		cframe = nil
	end
end)
RunService:BindToRenderStep("GiantEggCam", Enum.RenderPriority.Camera.Value + 6, function(dt)
	dt = math.min(dt, 1 / 30)
	sum2 += (-sum * 420 - sum2 * 26) * dt
	sum += sum2 * dt
	sum3 += (-rz * 420 - sum3 * 26) * dt
	rz += sum3 * dt
	if sum ~= sum or sum2 ~= sum2 or rz ~= rz or sum3 ~= sum3 then
		sum, sum2, rz, sum3 = Vector3.zero, Vector3.zero, 0, 0
	end
	local currentCamera = Workspace.CurrentCamera
	if sum.Magnitude + math.abs(rz) * 4 < 0.003 or currentCamera.CameraType ~= Enum.CameraType.Custom or throwing() then
		return
	end
	cframe = newCFrame(sum) * CFrame.Angles(0, 0, rz)
	currentCamera.CFrame *= cframe
end)

local currentCFrame
local lastTime = 0
RunService:BindToRenderStep("CameraGuard", Enum.RenderPriority.Last.Value + 200, function()
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	local currentCameraCFrame = currentCamera.CFrame
	local position = currentCameraCFrame.Position
	local lookVector = currentCameraCFrame.LookVector
	local upVector = currentCameraCFrame.UpVector
	if
		position == position
		and lookVector == lookVector
		and upVector == upVector
		and math.abs(position.X) < 1_000_000
		and math.abs(position.Y) < 1_000_000
		and math.abs(position.Z) < 1_000_000
	then
		if currentCamera.FieldOfView == currentCamera.FieldOfView then
			currentCFrame = currentCameraCFrame
		end
		return
	end
	cframe = nil
	local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local humanoidRootPartPosition = humanoidRootPart and humanoidRootPart.Position
	if
		currentCamera.CameraType == Enum.CameraType.Custom
		and humanoidRootPartPosition
		and humanoidRootPartPosition == humanoidRootPartPosition
	then
		currentCamera.CFrame = CFrame.lookAt(
			humanoidRootPartPosition + Vector3.new(0, 7, 14),
			humanoidRootPartPosition + Vector3.new(0, 2, 0)
		)
	else
		currentCamera.CFrame = currentCFrame or newCFrame(0, 30, 30)
	end
	if os.clock() - lastTime > 5 then
		lastTime = os.clock()
		warn("[CameraGuard] the camera had no place (" .. tostring(currentCamera.CameraType) .. "): put back")
	end
end)

local function strikeFx(pos: Vector3, out: Vector3, dir: Vector3, kind: string, class: string, quiet: boolean)
	if not v or v.dead or v.hidden then return end
	local isAccent = kind == "accent" or kind == "finish"
	local v8
	if kind == "finish" then
		v8 = 2.6
	elseif kind == "accent" then
		v8 = 1.7
	elseif kind == "rush" then
		v8 = 1.05
	else
		v8 = 0.85
	end
	v:Hit(
		out,
		v8 * (quiet and 0.35 or 1),
		if quiet then 0 elseif kind == "finish" then 0.75 elseif isAccent then 0.32 else 0.1
	)
	CombatFx.Impact({
		pos = pos,
		out = out,
		dir = dir,
		color = v.color,
		light = v.light,
		k = v8 * (quiet and 0.6 or 1),
		class = class,
		quiet = quiet,
	})
	if quiet and not isAccent then return end

	local unit = (out + Vector3.new(0, 0.35, 0)).Unit
	CombatFx.Shards(pos + out * 0.3, unit, if kind == "finish" then 22 elseif isAccent then 11 else 4, {
		colors = { v.shell, v.shell:Lerp(white, 0.35), v.color },
		size = Vector3.new(0.42, 0.24, 0.36) * (kind == "finish" and 1.9 or isAccent and 1.45 or 1),
		speed = { 8, if isAccent then 30 else 19 },
		spread = 0.55,
		life = { 0.45, 0.9 },
		neon = 0.14,
		floor = Center.Y + 0.1,
		jitter = 0.4,
	})
	local unit2 = if math.abs(out.Y) > 0.9 then Vector3.xAxis else out:Cross(Vector3.yAxis).Unit
	FxKit.Crack(giantEggFx, CFrame.fromMatrix(pos + out * 0.12, unit2, out), {
		c = v.light,
		r = if kind == "finish" then 6 elseif isAccent then 3.7 else 1.9,
		hold = if isAccent then 1.5 else 0.45,
		fade = 0.5,
		b = 3,
	})
	if kind == "finish" then
		FxKit.Shock(giantEggFx, CFrame.fromMatrix(pos + out * 0.5, unit2, out), {
			c = v.light,
			r0 = 1,
			r = 13,
			dur = 0.42,
			b = 3,
		})
		FxKit.Shock(giantEggFx, newCFrame((newVector3(pos.X, Center.Y + 0.25, pos.Z))), {
			c = v.color,
			r0 = 1,
			r = 16,
			dur = 0.5,
			b = 2.4,
		})
	end
end
local function strikeSound(kind: string, class: string, worldPosition: Vector3?, value: number)
	if kind == "finish" then
		any("Strike_Finish", 2, value, nil, worldPosition)
		any("Strike_Mega", 2, value * 0.8, nil, worldPosition)
		any("EggCrack", 3, value * 0.7, 0.9, worldPosition)
	elseif class == "heavy" then
		any("Strike_HeavyHit", 2, value, nil, worldPosition)
	elseif class == "dual" then
		any("Strike_TwinHit", 2, value, nil, worldPosition)
	else
		any("Strike_Hit", 3, value, if kind == "accent" then 0.9 else 1, worldPosition)
	end
	if kind == "accent" then
		any("Strike_Heavy", 2, value * 0.7, 1.08, worldPosition)
		any("EggCrack", 3, value * 0.45, 1.05, worldPosition)
	end
end
local hud
local function landed(pos: Vector3, dir: Vector3, kind: string, class: string, p: number?)
	v2.n += 1
	local damage, v = GiantEggConfig.Damage(LocalPlayer.UserId, result.id, v2.n, kind)
	v2.dmg += damage
	local unit = newVector3(pos.X - Center.X, 0, pos.Z - Center.Z).Unit
	strikeFx(pos, unit, dir, kind, class, false)
	strikeSound(kind, class, nil, if kind == "rush" then 0.75 else 1)
	numbers:Pop(pos + unit * 1.4 + Vector3.new(0, 1.2, 0), damage, kind, true, v, p)
	hud:Hit(damage, v or kind == "accent" or kind == "finish")
	kick(
		if kind == "finish" then 2.4 elseif kind == "accent" then 1.25 elseif v then 1 elseif kind == "rush" then 0.55 else 0.45,
		dir
	)
end

local dict = { wyrm = "wyrmFall", standard = "surgeEnd", heavy = "overhead", dual = "twinEnd" }
local v8 = {
	standard = { "dashR", "dashL", "sweepR", "pierce", "sweepL" },
	heavy = { "cleave", "cleaveL" },
	wyrm = { "wyrmRip", "wyrmCleave" },
	dual = { "slashR", "slashL", "cross", "twinCleave" },
}

local function against(character, humanoidRootPart, quiet: boolean, follow: boolean?)
	local weapon = TrainCombat.Weapon(character)
	if not weapon or not v then return nil end
	local vector3 = newVector3(humanoidRootPart.Position.X - Center.X, 0, humanoidRootPart.Position.Z - Center.Z)
	local unit = if vector3.Magnitude > 0.5 then vector3.Unit else Vector3.zAxis
	local y = Center.Y + 4.2
	local v9 = v
	local function tip(vector3: Vector3)
		return function(a, b)
			return (v9:Surface(vector3, math.clamp(y + (a or 0) * 1.25, Center.Y + 1.2, Center.Y + 9), (b or 0) * 1.1))
		end
	end
	local v10 = math.atan2(unit.X, unit.Z)
	local tip2 = tip(unit)

	if follow then
		local entry = Moves.Stance[weapon.class]
		local sum = entry.reach * humanoidRootPart.Size.Y / 2 + entry.lead * weapon.unit
		tip2 = function(a, b)
			local unit = newVector3(Center.X - humanoidRootPart.Position.X, 0, Center.Z - humanoidRootPart.Position.Z).Unit
			return newVector3(
				humanoidRootPart.Position.X,
				math.clamp(y + (a or 0) * 1.25, Center.Y + 1.2, Center.Y + 9),
				humanoidRootPart.Position.Z
			)
				+ unit * sum
				+ unit:Cross(Vector3.yAxis) * ((b or 0) * 1.1)
		end
	end
	return {
		follow = follow or nil,
		class = weapon.class, weapon = weapon, outw = unit, tip = tip2, out = unit, center = newVector3(Center.X, 0, Center.Z), quiet = quiet,
		roam = false, color = v.color, light = v.light,
		interval = intervals[weapon.class] or 0.46,
		side = function(degrees)
			local ang = rad(degrees)
			return { ang = ang, tip = tip(newVector3(math.sin(v10 + ang), 0, math.cos(v10 + ang))) }
		end,
	}
end
local function rushOf(state, onDone, callback)
	local rushHits = GiantEggConfig.RushHits
	local moves = state.weapon and v8[state.weapon.set] or v8[state.class] or v8.standard
	function state.plan()
		local result = {}
		for i = 1, rushHits - 1 do
			table.insert(result, {
				a = (i % 2 == 1 and 1 or -1) * (i * 14 + 30),
				t = (i == 1 and 0.26 or 0.2) * (state.class == "heavy" and 1.4 or 1),
				move = moves[(i - 1) % #moves + 1],
				hop = i * 0.3 + 0.5,
			})
		end
		table.insert(result, {
			a = 0,
			t = (state.class == "heavy" and 1.25 or 1) * 0.58,
			move = state.weapon and dict[state.weapon.set] or dict[state.class] or "surgeEnd",
			hop = 6.5,
		})
		return result
	end
	local hsv = v.color:ToHSV()
	function state.colorOf(p: number, p2): (Color3, Color3)
		local color = Color3.fromHSV((hsv + (p - 1) / p2 * 0.8) % 1, 0.8, 1)
		return color, color:Lerp(white, 0.5)
	end
	function state.onHit(p, p2, p3)
		callback(p, p2, p3.index, p3.final)
	end
	state.onDone = onDone
	return state
end

local function hitAt(humanoidRootPart, y: number)
	local vector3 = newVector3(humanoidRootPart.Position.X - Center.X, 0, humanoidRootPart.Position.Z - Center.Z)
	if not v then
		return newVector3(Center.X, y, Center.Z) + (if vector3.Magnitude > 0.5 then vector3.Unit else Vector3.zAxis) * 6
	end
	return (v:Surface(
		if vector3.Magnitude > 0.5 then vector3.Unit else Vector3.zAxis,
		math.clamp(y, Center.Y + 1.2, Center.Y + 9),
		math.random(-12, 12) / 10
	))
end
local function running(humanoidRootPart): boolean
	local assemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity
	return newVector3(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z).Magnitude > 4
end
local flag2 = false
local humanoidRootPartCFrame
local endTime = 0

local function place(character, humanoidRootPart, _, data): boolean
	local entry = Moves.Stance[data.class]
	local halfY = humanoidRootPart.Size.Y / 2
	local sum = newVector3(data.tip(0, 0).X - Center.X, 0, data.tip(0, 0).Z - Center.Z):Dot(data.outw)
		+ entry.reach * halfY
		+ entry.lead * data.weapon.unit
	local vector3 = newVector3(humanoidRootPart.Position.X - Center.X, 0, humanoidRootPart.Position.Z - Center.Z)
	local magnitude = vector3.Magnitude
	local dot = humanoidRootPart.CFrame.LookVector:Dot(-data.outw)
	if math.abs(magnitude - sum) < 0.55 and dot > 0.985 then return true end
	TrainCombat.Kill(character)
	local cframe = humanoidRootPart.CFrame
	local cframe2 = CFrame.lookAt(
		newVector3(Center.X, humanoidRootPart.Position.Y, Center.Z) + data.outw * sum,
		(newVector3(Center.X, humanoidRootPart.Position.Y, Center.Z))
	)
	local distance = (cframe.Position - cframe2.Position).Magnitude
	local duration = math.clamp(distance / 90, 0.05, 0.2)
	if distance > 5 then
		any("Strike_Dash", 2, 0.7)
	end

	local startTime = os.clock()
	while os.clock() - startTime < duration do
		if not humanoidRootPart.Parent then return false end
		humanoidRootPart.CFrame = cframe:Lerp(cframe2, math.min(1, (os.clock() - startTime) / duration))
		humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
		RunService.Heartbeat:Wait()
	end
	humanoidRootPart.CFrame = cframe2
	humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
	return true
end
local function live()
	return fighting and result ~= nil and result.phase == "fight" and v ~= nil and not v.dead and not v.pre
end
local function rush(character, state)
	flag2 = true
	v2.charge = 0
	GiantEggAct:FireServer("hit", "rush")
	play("Strike_PowerUp", 0.8)
	humanoidRootPartCFrame = character.HumanoidRootPart.CFrame
	local surge = TrainCombat.Surge(character, rushOf(state, function()
		flag2 = false
		endTime = os.clock() + 0.12
	end, function(pos, dir, p, flag)
		if not live() then
			return
		end
		if not flag then
			any("Strike_Dash", 2, 0.35, 1.1)
		end

		GiantEggAct:FireServer("hit", flag and "f" or "r")
		landed(pos, dir, flag and "finish" or "rush", state.class, p)
	end))
	if not surge then flag2 = false end
	task.delay(4.5, function() flag2 = false end)
end
local function strikeNow()
	local character, humanoidRootPart, humanoid = char()
	if not character or debounce or flag2 then return end
	debounce = true
	local follow = humanoid.MoveDirection.Magnitude > 0.25 and v2.charge < GiantEggConfig.RushEvery
	if
		follow
		and newVector3(humanoidRootPart.Position.X - Center.X, 0, humanoidRootPart.Position.Z - Center.Z).Magnitude > 30
	then
		debounce, endTime = false, os.clock() + 0.1
		return
	end
	local data = against(character, humanoidRootPart, false, follow)
	if data and (follow or place(character, humanoidRootPart, humanoid, data)) and live() then
		if v2.charge >= GiantEggConfig.RushEvery then
			rush(character, data)
		else
			function data.onContact(p, dir, p2)
				if not live() then
					return
				end
				if data.follow or running(humanoidRootPart) then
					p = hitAt(humanoidRootPart, p.Y)
				end
				local flag = p2.accent == true and v2.since >= GiantEggConfig.AccentGap
				v2.since = if flag then 0 else v2.since + 1
				v2.charge = math.min(GiantEggConfig.RushEvery, v2.charge + 1)
				GiantEggAct:FireServer("hit", flag and "a" or "s")
				landed(p, dir, flag and "accent" or "hit", p2.class or data.class)
				if v2.charge >= GiantEggConfig.RushEvery then play("Strike_PowerUp", 0.4, 1.3) end
			end
			TrainCombat.Attack(character, data)
		end
		endTime = os.clock() + data.interval
	else
		endTime = os.clock() + 0.2
	end
	debounce = false
end

local function strike()
	local success, result = pcall(strikeNow)
	if not success then
		debounce, flag2, endTime = false, false, os.clock() + 0.3
		warn("[GiantEgg] stab:", result)
	end
end

local CineHud = require(script.Parent:WaitForChild("ThrowModules"):WaitForChild("CineHud"))
local nameSet = { GiantEggHUD = true, GiantEggNumbers = true, NoticeBanner = true, AdminDialogueGui = true }
local state = { on = false, at = 0, since = 0, list = {} }
local function cleanScreen(on: boolean, flag: boolean)
	local now2 = os.clock()
	if flag then on = false end
	if now2 - state.at < 0.12 and on == state.on then return end
	state.at = now2
	if on and not state.on and not state.over then
		state.on = true
		state.since = now2
		pcall(function() require(ReplicatedStorage.Shared.MenuMotion).CloseAll() end)
	end
	if not on then
		state.over = false
	elseif state.on and now2 - state.since > 95 then
		state.over = true
	end
	if state.over then on = false end
	if on then
		for _, screenGui in ipairs(PlayerGui:GetChildren()) do
			if
				screenGui:IsA("ScreenGui")
				and screenGui.Enabled
				and not nameSet[screenGui.Name]
				and not CineHud.KEEP[screenGui.Name]
			then
				screenGui.Enabled = false
				if
					screenGui.Name:sub(-3) ~= "Dim"
					and not CineHud.IsWindow(screenGui)
					and not table.find(state.list, screenGui)
				then
					table.insert(state.list, screenGui)
				end
			end
		end
	elseif state.on then
		state.on = false
		for _, item in ipairs(state.list) do
			if item.Parent then item.Enabled = true end
		end
		table.clear(state.list)
	end
end

local zoomDistances
local function view(flag: boolean)
	if flag and not zoomDistances then
		zoomDistances = { LocalPlayer.CameraMinZoomDistance, LocalPlayer.CameraMaxZoomDistance }
		LocalPlayer.CameraMaxZoomDistance = math.max(26, zoomDistances[2])
		LocalPlayer.CameraMinZoomDistance = 21.5
		LocalPlayer.CameraMaxZoomDistance = 22
		task.delay(1.6, function()
			if zoomDistances then
				LocalPlayer.CameraMinZoomDistance, LocalPlayer.CameraMaxZoomDistance = 13, 40
			end
		end)
	elseif not flag and zoomDistances then
		LocalPlayer.CameraMinZoomDistance, LocalPlayer.CameraMaxZoomDistance = zoomDistances[1], zoomDistances[2]
		LocalPlayer.CameraMinZoomDistance = 12
		LocalPlayer.CameraMaxZoomDistance = 13
		local previousZoomDistances = zoomDistances
		zoomDistances = nil
		task.delay(0.1, function()
			if not zoomDistances then
				LocalPlayer.CameraMinZoomDistance, LocalPlayer.CameraMaxZoomDistance = previousZoomDistances[1], previousZoomDistances[2]
			end
		end)
	end
end
local function lookAtEgg(_, at: CFrame)
	local currentCamera = Workspace.CurrentCamera
	if currentCamera.CameraType ~= Enum.CameraType.Custom then return end
	local direction = (newVector3(Center.X, Center.Y + 9, Center.Z) - at.Position).Unit

	local cframe = CFrame.lookAt(Vector3.zero, (newVector3(direction.X, 0, direction.Z)))
		* CFrame.Angles(0, rad(if direction.X > 0 then 24 else -24), 0)
		* CFrame.Angles(math.rad(-8), 0, 0)
	currentCamera.CFrame = cframe + currentCamera.CFrame.Position
end
local function joinNow()
	if debounce or fighting or not result or result.phase ~= "fight" then return end
	debounce = true
	sign = -1
	if LocalPlayer:GetAttribute("IsTraining") == true then
		local trainingStop = Remotes:FindFirstChild("TrainingStop")
		if trainingStop then trainingStop:FireServer() end
		local startTime = os.clock()
		while LocalPlayer:GetAttribute("IsTraining") == true and os.clock() - startTime < 1.5 do
			task.wait()
		end
		task.wait(0.15)
	end
	local success, result2 = pcall(GiantEggJoin.InvokeServer, GiantEggJoin)
	if not success or type(result2) ~= "table" or not result2.ok then
		debounce = false
		NoticeBanner.Show("GIANT EGG", type(result2) == "table" and result2.why or "Try again in a moment", "warn", 2.5)
		return
	end
	local v9 = v2
	local v10 = v2
	local v11 = v2
	local v12 = v2
	local v13 = v2
	if not result or result.phase ~= "fight" or (result2.id and result2.id ~= result.id) then
		debounce = false
		return
	end
	local id = result.id
	local n = result2.n
	local since = result2.since
	local charge = result2.charge
	local dmg = result2.dmg
	v9.id = id
	v10.n = n
	v11.since = since
	v12.charge = charge
	v13.dmg = dmg
	fighting = true
	local character, humanoidRootPart = char()
	if character then
		local time = Leap.Time(humanoidRootPart.Position, result2.at.Position)
		task.delay(0.13 + time * 0.3, function()
			if fighting then
				view(true)
			end
		end)
		play("Strike_Dash1", 1, 0.8)
		Leap.Pose(character, time + 0.13)
		Leap.Trail(character, giantEggFx, time + 0.2, v.color, v.light)
		FxKit.Burst(giantEggFx, newCFrame(humanoidRootPart.Position - Vector3.new(0, 2.6, 0)), {
			{ "puff", 10, { s = 1, c = Color3.fromRGB(210, 200, 184) } },
		}, { c = v.color, l = v.light })
		task.delay(0.13, function()
			any("Strike_Heavy", 2, 0.5, 1.2)
		end)
		lookAtEgg(humanoidRootPart, result2.at)
		Leap.Go(character, result2.at, time)
		if humanoidRootPart.Parent and v then
			local cframe = newCFrame((newVector3(result2.at.X, Center.Y + 0.25, result2.at.Z)))
			FxKit.Shock(giantEggFx, cframe, { c = v.light, r0 = 1, r = 11, dur = 0.45, b = 2.6 })
			FxKit.Crack(giantEggFx, cframe, { c = v.color, r = 5, hold = 1.4, fade = 0.7 })
			FxKit.Burst(giantEggFx, cframe, {
				{ "puff", 14, { s = 1.6, c = Color3.fromRGB(196, 178, 150), spread = Vector2.new(80, 80) } },
			}, { c = v.color, l = v.light })
			play("CineExplosion", 0.45, 1.15)
			kick(1.4, Vector3.new(0, -1, 0))
		end
	end
	debounce = false
	if live() then
		v6 = math.max(v6, 1)
		endTime = 0
	end
end
local function join()
	local success, result = pcall(joinNow)
	if not success then
		debounce, fighting = false, false
		pcall(view, false)
		GiantEggAct:FireServer("leave")
		warn("[GiantEgg] join:", result)
	end
end
local function leaveFight(flag: boolean)
	if not fighting then return end
	fighting, v6 = false, 0
	pcall(view, false)
	local character, humanoidRootPart = char()
	if character then pcall(TrainCombat.Stop, character) end
	if flag and character and not debounce then
		debounce = true
		task.spawn(function()
			task.wait(0.3)
			if humanoidRootPart.Parent then
				pcall(function()
					TrainCombat.Kill(character)
					local cframe = CFrame.lookAt(
						newVector3(
							math.clamp(humanoidRootPart.Position.X, -24, 24),
							8 + (humanoidRootPart.Position.Y - Center.Y) + 0.2,
							15
						),
						(newVector3(0, 8 + (humanoidRootPart.Position.Y - Center.Y), -40))
					)
					local time = Leap.Time(humanoidRootPart.Position, cframe.Position)
					Leap.Pose(character, time + 0.13)
					play("Strike_Dash1", 0.7, 0.85)
					Leap.Go(character, cframe, time)
				end)
			end
			GiantEggAct:FireServer("leave")
			debounce = false
		end)
	end
end

hud = Hud.new(screenGui, if GiantEggConfig.Icon ~= "" then GiantEggConfig.Icon else "rbxassetid://94725589269146", {
	join = function()
		if not result or result.phase == "fall" then
			sign = if sign >= 0 then -1 else 1
			play("TrainPop", 0.9, if sign >= 0 then 1.2 else 0.9)
			return
		end
		task.spawn(join)
	end,
	close = function() v3 = 1 end,
	leave = function() leaveFight(true) end,
	stab = function(p)
		v5 = p
		if p then v6 = 1 end
	end,
})
if game:GetService("RunService"):IsStudio() then
	LocalPlayer:GetAttributeChangedSignal("DebugEgg"):Connect(function()
		local debugEgg = LocalPlayer:GetAttribute("DebugEgg")
		if debugEgg == "join" then
			task.spawn(join)
		elseif debugEgg == "hold" then
			v5 = true
			v6 = 1
		elseif debugEgg == "free" then
			v5 = false
		elseif debugEgg == "leave" then
			leaveFight(true)
		end
	end)
end
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if
		input.UserInputType == Enum.UserInputType.MouseButton1
		or input.KeyCode == Enum.KeyCode.ButtonR2
		or input.KeyCode == Enum.KeyCode.ButtonX
	then
		v5 = true
		if fighting then v6 = math.min(2, v6 + 1) end
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if
		input.UserInputType == Enum.UserInputType.MouseButton1
		or input.KeyCode == Enum.KeyCode.ButtonR2
		or input.KeyCode == Enum.KeyCode.ButtonX
	then
		v5 = false
	end
end)
UserInputService.TouchTapInWorld:Connect(function(_, flag)
	if fighting and not flag then v6 = math.min(2, v6 + 1) end
end)

local flag3 = false
local flag4 = false
local function clear()
	if vault then vault.Destroy() vault = nil end
	pcall(function() hud:Sign(nil) end)
	if v then
		local instance = v
		v = nil
		pcall(function() instance:Destroy() end)
	end
	for userId, value in pairs(valuesByKey) do
		value.rush = nil
		local player = Players:GetPlayerByUserId(userId)
		if player and player.Character then pcall(TrainCombat.Stop, player.Character) end
	end
	flag3, flag4, flag = false, false, false
end
local function stopPrepare()
	if v7 then
		local v = v7
		v7 = nil
		for _, fn in ipairs(v.off) do
			fn()
		end
	end
end
local function startPrepare(world: string)
	local prof = (Shared:FindFirstChild("EggStrikeProfiles") and require(Shared.EggStrikeProfiles) or {})[world]
	local color = Color3.fromRGB(255, 214, 90)
	local v = GiantEggConfig.Glow[world] or color
	local light = FxKit.Light(v, 0.6)
	local cf = newCFrame(Center + Vector3.new(0, 0.22, 0))
	local ring = FxKit.Flat(giantEggFx, { cf = cf, tex = FxKit.T.ring, c = light, b = 2.2, size = 30, a = 0 })
	local ring2 = FxKit.Flat(giantEggFx, {
		cf = cf * newCFrame(0, 0.05, 0),
		tex = FxKit.T.ring,
		c = v,
		b = 2,
		size = 20,
		a = 0,
	})
	local glow = FxKit.Flat(giantEggFx, {
		cf = cf * newCFrame(0, -0.05, 0),
		tex = FxKit.T.glow,
		c = v,
		b = 1,
		size = 34,
		a = 0,
	})
	local column = FxKit.Column(giantEggFx, Center, Center + Vector3.new(0, 170, 0), { c = v, l = light, w = 9 })
	local instance = FxKit.Host(giantEggFx, cf, Vector3.new(26, 1, 26))
	local result = FxKit.Emit(instance, "mote", {
		c = v,
		l = light,
		rate = 14,
		s = 2.4,
		sp = 3,
		shape = "Box",
		spread = Vector2.new(8, 8),
	})
	v7 = {
		ring = ring,
		ring2 = ring2,
		glow = glow,
		column = column,
		e = result,
		t = 0,
		beat = 0,
		prof = prof,
		off = {
			function() ring:Destroy() end,
			function() ring2:Destroy() end,
			function() glow:Destroy() end,
			function() column.Destroy() end,
			function()
				result.Enabled = false
				task.delay(3, function() instance:Destroy() end)
			end,
		},
	}
end
local function stepPrepare(p: number, dt: number)
	local v = v7
	v.t += dt
	local remaining = math.clamp(1 - p / 25, 0, 1)
	local clamped = math.min(1, v.t / 0.8)
	local v9 = math.sin(v.t * (remaining * 7 * remaining + 2.4)) * 0.5 + 0.5
	v.ring:Set({ size = v9 * 1.5 + 32, a = clamped * (remaining * 0.5 + 0.35), spin = v.t * 0.3 })
	v.ring2:Set({
		size = 30 - 22 * (v.t * (remaining * 0.8 + 0.35) % 1),
		a = clamped * 0.7 * math.sin(math.pi * (v.t * (remaining * 0.8 + 0.35) % 1)),
		spin = -v.t * 0.5,
	})
	v.glow:Set({ a = clamped * (remaining * 0.22 + 0.12) })
	v.column.Set(remaining * 7 + 5 + v9 * 1.5, clamped * (remaining * 0.5 * remaining + 0.12))
	v.e.Rate = (remaining * 34 + 8) * FxKit.Q()
	if p < 5.3 and not throwing() then
		local sec = math.ceil(p)
		if sec ~= v.sec and sec >= 1 and sec <= 5 then
			v.sec = sec
			play("TrainPop", 0.5, (5 - sec) * 0.09 + 0.8)
		end
	end
end
local function read()
	local giantEgg = ReplicatedStorage:GetAttribute("GiantEgg")
	local success, result2 = pcall(function() return HttpService:JSONDecode(giantEgg) end)
	local result3 = result
	result = if type(giantEgg) == "string" and success and type(result2) == "table" then result2 else nil
	if result and (not result3 or result3.id ~= result.id) then
		clear()
		v2 = { id = result.id, n = 0, since = 0, charge = 0, dmg = 0 }
		valuesByKey = {}
		local success2, result4 = pcall(Egg.new, result.world, giantEggFx, result.form)
		if success2 then
			v = result4
			vault = RescueVault.Build(v.folder, Center, v.color, LocalPlayer:GetAttribute("PerformanceMode") == true)
			hud:Sign(result4.lamp.Parent, GiantEggConfig.NameOf(result.world, result.form))
			hud.sign.StudsOffsetWorldSpace = newVector3(0, GiantEggConfig.Height * 0.55 + 3.4, 0)
		else
			warn("[GiantEgg] model:", result4)
		end
		if v then
			function v.onChip(worldPosition)
				any("EggCrack", 3, 0.8, 0.8, worldPosition)
				if fighting then kick(0.8) end
			end
		end
	elseif not result and result3 then
		if fighting then pcall(leaveFight, false) end
		clear()
		v3, sign, v4 = -1, -1, -1
	end
end
ReplicatedStorage:GetAttributeChangedSignal("GiantEgg"):Connect(read)

local function numberFor(userId: number, p: number, p2: string, p3, p4: number?)
	local damage, v = GiantEggConfig.Damage(userId, result.id, p, p2)
	numbers:Pop(p3, damage, p2, userId == LocalPlayer.UserId, v, p4)
	return damage
end

local function near(player)
	local character = player.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local position = Workspace.CurrentCamera.CFrame.Position
	if
		not humanoidRootPart
		or (humanoidRootPart.Position - position).Magnitude > 150
		or (humanoidRootPart.Position - Center).Magnitude > GiantEggConfig.MaxDistance + 8
	then
		return nil, nil
	end
	return character, humanoidRootPart
end
local function shown()
	local count = 0
	for character in pairs(TrainCombat.Fighters) do
		if character ~= LocalPlayer.Character then count += 1 end
	end
	return count
end
GiantEggFx.OnClientEvent:Connect(function(kind, userId, p, kind2)
	if kind == "milestone" then
		task.delay(1.6, function()
			NoticeBanner.Show("RESCUE MILESTONE", userId .. " joined your collection! Locked for safekeeping.", "ok", 5)
			play("TrainLevelUp", 0.5)
		end)
	elseif kind == "reward" then
		table.insert(userIds, userId)
	elseif kind == "owed" then
		task.delay(1.5, function()
			while throwing() do
				task.wait(0.5)
			end

			NoticeBanner.Show("BACKPACK FULL", "Your giant egg animal waits: make room and you get it", "warn", 6)
		end)
	elseif kind == "leap" then
		local player = Players:GetPlayerByUserId(userId)
		local character, humanoidRootPart
		if player and player.Character then
			character = player.Character
			humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
		end
		if character and humanoidRootPart and v and not v.hidden and typeof(p) == "Vector3" then
			local time = Leap.Time(humanoidRootPart.Position, p)
			Leap.Pose(character, time + 0.13)
			Leap.Trail(character, giantEggFx, time + 0.2, v.color, v.light)
		end
	elseif not result or not v or v.dead then
		return
	elseif kind == "hit" and (kind2 == "throw" or kind2 == "perfect") then
		local isUserId = userId == LocalPlayer.UserId
		if isUserId then
			v2.n = p
			flag = true
		end
		if isUserId then
			local damage = numberFor(userId, p, kind2, Vector2.new(0.5, 0.34))
			v2.dmg += damage
			play("Strike_Mega1", if kind2 == "perfect" then 0.9 else 0.6)
		elseif not v.hidden then
			numberFor(userId, p, kind2, Center + newVector3(math.random(-6, 6), 17, 9))
			any("Strike_Mega", 2, 0.45, nil, Center + Vector3.new(0, 14, 0))
		end
		if not v.hidden then
			local pos, vector = v:Surface(Vector3.zAxis, Center.Y + 13, math.random(-3, 3))
			strikeFx(pos, newVector3(vector.X, 0, vector.Z).Unit, Vector3.new(0, 0, -1), "finish", "standard", false)
		end
	elseif kind == "hit" then
		local player = Players:GetPlayerByUserId(userId)
		if not player or v.hidden then return end
		local value = valuesByKey[userId] or {}
		valuesByKey[userId] = value
		value.n = p
		local character, humanoidRootPart = near(player)
		if not character then return end
		local function show(pos, dir, class)
			if not v or v.dead or v.hidden then return end
			local unit = newVector3(pos.X - Center.X, 0, pos.Z - Center.Z).Unit
			strikeFx(pos, unit, dir, kind2, class, true)
			strikeSound(kind2, class, pos, 0.3)
			numberFor(userId, p, kind2, pos + unit + Vector3.new(0, 1.4, 0))
		end
		if TrainCombat.IsFighting(character) or shown() < 6 then
			local against2 = against(character, humanoidRootPart, true, running(humanoidRootPart))
			if against2 then
				function against2.onContact(expected, dir, p)
					if running(humanoidRootPart) then
						expected = hitAt(humanoidRootPart, expected.Y)
					end
					show(expected, dir, p.class or "standard")
				end
				if TrainCombat.Attack(character, against2) then return end
			end
		end
		local vector3 = newVector3(humanoidRootPart.Position.X - Center.X, 0, humanoidRootPart.Position.Z - Center.Z)
		local unit = vector3.Unit
		show(v:Surface(unit, Center.Y + 4.5, 0), -unit, "standard")
	elseif kind == "rush" then
		local player = Players:GetPlayerByUserId(userId)
		local value = valuesByKey[userId] or { n = 0 }
		valuesByKey[userId] = value
		if not player or v.hidden then return end
		local character, humanoidRootPart = near(player)
		local state = character and against(character, humanoidRootPart, true)
		if not state then return end
		local n, id = value.n or 0, result.id
		TrainCombat.Surge(character, rushOf(state, function() end, function(pos, dir, p, flag)
			if not result or result.id ~= id or not v or v.dead or v.hidden then return end

			local text = flag and "finish" or "rush"
			strikeFx(pos, newVector3(pos.X - Center.X, 0, pos.Z - Center.Z).Unit, dir, text, state.class, true)
			strikeSound(text, state.class, pos, 0.3)
			numberFor(userId, n + p, text, pos + Vector3.new(0, 1.4, 0), p)
		end))
	end
end)

local lastHumanoid
local function turn(dt: number)
	local character, humanoidRootPart, humanoid = char()
	local v = fighting
		and character ~= nil
		and result ~= nil
		and result.phase == "fight"
		and (flag2 or TrainCombat.IsFighting(character) and humanoid.MoveDirection.Magnitude > 0.25)
	if v then
		if lastHumanoid ~= humanoid then
			lastHumanoid = humanoid
			humanoid.AutoRotate = false
		end
		if flag2 and humanoidRootPartCFrame then
			humanoidRootPart.CFrame = humanoidRootPartCFrame
			humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
		else
			local target = newVector3(Center.X, humanoidRootPart.Position.Y, Center.Z)
			if (target - humanoidRootPart.Position).Magnitude > 1 then
				humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(
					CFrame.lookAt(humanoidRootPart.Position, target),
					1 - math.exp(-dt * 16)
				)
			end
		end
	elseif lastHumanoid then
		lastHumanoid.AutoRotate = true
		lastHumanoid = nil
	end
	if not flag2 then humanoidRootPartCFrame = nil end

	if fighting and not debounce and not flag2 and character and result and result.phase == "fight" then
		local vector3 = newVector3(humanoidRootPart.Position.X - Center.X, 0, humanoidRootPart.Position.Z - Center.Z)
		local magnitude = vector3.Magnitude
		if magnitude > 17 and magnitude < 47 then
			local ratio = vector3 / magnitude
			local sum = newVector3(Center.X, humanoidRootPart.Position.Y, Center.Z)
				+ ratio * (magnitude + (17 - magnitude) * math.min(1, dt * 18))
			humanoidRootPart.CFrame += sum - humanoidRootPart.Position
			local assemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity
			local dot = assemblyLinearVelocity:Dot(ratio)
			if dot > 0 then
				humanoidRootPart.AssemblyLinearVelocity = assemblyLinearVelocity - ratio * dot
			end
		end
	end
end

local currentGiantEggMusic
local flag5 = false
local lastTime2 = 0
local volumes = {}
local _ = { id = "rbxassetid://1839961091", from = 46.95, drop = 48.55, vol = 0.6 }
local function music(dt: number)
	local SoundService = game:GetService("SoundService")
	if result and not currentGiantEggMusic then
		local giantEggMusic = Instance.new("Sound")
		giantEggMusic.Name, giantEggMusic.SoundId, giantEggMusic.Volume = "GiantEggMusic", "rbxassetid://1839961091", 0
		local soundServiceMusic = SoundService:FindFirstChild("Music")
		local musicSetting = soundServiceMusic and soundServiceMusic:FindFirstChild("MusicSetting")
		if musicSetting and musicSetting:IsA("SoundGroup") then
			giantEggMusic.SoundGroup = musicSetting
		end
		giantEggMusic.Parent = SoundService
		currentGiantEggMusic = giantEggMusic
		task.spawn(function()
			pcall(function() game:GetService("ContentProvider"):PreloadAsync({ giantEggMusic }) end)
		end)
	end
	local currentGiantEggMusic2 = currentGiantEggMusic
	if not currentGiantEggMusic2 then return end
	local isFight = fighting and result ~= nil and result.phase == "fight"
	if isFight and not flag5 and currentGiantEggMusic2.IsLoaded then
		flag5, lastTime2 = true, os.clock()
		currentGiantEggMusic2.TimePosition = 46.95
		currentGiantEggMusic2:Play()
		SoundService:SetAttribute("LiveEventMusicFade", 0.7)
		SoundService:SetAttribute("LiveEventMusicOn", true)
	elseif not isFight and flag5 then
		flag5 = false
		local liveEventMusic = SoundService:FindFirstChild("LiveEventMusic")
		SoundService:SetAttribute("LiveEventMusicFade", 2)
		SoundService:SetAttribute("LiveEventMusicOn", liveEventMusic ~= nil)
	end
	if currentGiantEggMusic2.IsPlaying then
		currentGiantEggMusic2.Volume = math.clamp(
			currentGiantEggMusic2.Volume + (if flag5 then dt / 0.7 else -dt / 2.2) * 0.6,
			0,
			0.6
		)
		if
			currentGiantEggMusic2.TimeLength > 60
			and currentGiantEggMusic2.TimePosition > currentGiantEggMusic2.TimeLength - 1.5
		then
			currentGiantEggMusic2.TimePosition = 48.55
		end
		if not flag5 and currentGiantEggMusic2.Volume <= 0.001 then currentGiantEggMusic2:Stop() end
	end
	local liveEventMusic = SoundService:FindFirstChild("LiveEventMusic")
	if flag5 and liveEventMusic and liveEventMusic:IsA("Sound") then
		if not volumes[liveEventMusic] then
			volumes[liveEventMusic] = math.max(liveEventMusic.Volume, 0.05)
		end
		liveEventMusic.Volume = math.max(0, liveEventMusic.Volume - dt * 0.6)
	elseif not flag5 then
		for k, volume in pairs(volumes) do
			if k.Parent then
				k.Volume = math.min(volume, k.Volume + dt * volume / 2)
				if volume <= k.Volume then volumes[k] = nil end
			else
				volumes[k] = nil
			end
		end
	end

	if not result and not currentGiantEggMusic2.IsPlaying then
		currentGiantEggMusic2:Destroy()
		currentGiantEggMusic = nil
	end
end
local list
local function decor(flag: boolean)
	if (list ~= nil) == flag then return end
	if not flag then
		for _, item in ipairs(list) do
			if item[1].Parent then item[1][item[2]] = item[3] end
		end
		list = nil
		return
	end
	list = {}
	local zones = Workspace:FindFirstChild("Zones")
	for _, instance in ipairs(if zones then zones:GetChildren() else {}) do
		local decorEggs = instance:FindFirstChild("DecorEggs")
		for _, model in ipairs(if decorEggs then decorEggs:GetChildren() else {}) do
			local position = if model:IsA("Model") then model:GetPivot().Position else nil
			if position and newVector3(position.X - Center.X, 0, position.Z - Center.Z).Magnitude < 75 then
				for _, descendant in ipairs(model:GetDescendants()) do
					if descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") then
						table.insert(list, {
							descendant,
							"LocalTransparencyModifier",
							descendant.LocalTransparencyModifier,
						})
						descendant.LocalTransparencyModifier = 1
					elseif
						descendant:IsA("ParticleEmitter")
						or descendant:IsA("Beam")
						or descendant:IsA("Trail")
						or descendant:IsA("Light")
						or descendant:IsA("BillboardGui")
						or descendant:IsA("SurfaceGui")
						or descendant:IsA("Highlight")
					then
						table.insert(list, { descendant, "Enabled", descendant.Enabled })
						descendant.Enabled = false
					end
				end
			end
		end
	end
end
local set = { charge = true, ready = true, rite = true, burst = true, leap = true, throw = true }
local lastTime3 = 0
local men = 0
local function frame(dt)
	local result2 = now()
	local throwing2 = throwing()
	if not throwing2 then flag = false end

	if fighting and result then
		local character, _, humanoid = char()
		if not character or LocalPlayer:GetAttribute("GiantEggFight") ~= result.id then
			if not debounce or not character then
				leaveFight(false)
			end
		elseif result.phase == "fight" and not debounce and not flag2 then
			if humanoid.MoveDirection.Magnitude > 0.25 and TrainCombat.IsFighting(character) then
				TrainCombat.Follow(character)
			end
			if (v5 or v6 > 0) and os.clock() >= endTime then
				v6 = math.max(0, v6 - 1)
				task.spawn(strike)
			end
		end
	end
	turn(dt)

	local left, share = 0, 1
	decor(result ~= nil and v ~= nil and not throwing2)
	if result and v then
		local hidden = throwing2 and (flag or not set[LocalPlayer:GetAttribute("HuntPhase") or "charge"])
		if hidden ~= (v.hidden == true) then
			v.home = giantEggFx
			v:SetHidden(hidden)
		end
		share = math.clamp(
			(tonumber(ReplicatedStorage:GetAttribute("GiantEggHP")) or 0) / math.max(1, result.max),
			0,
			1
		)
		left = result.endAt - result2
		if vault then
			if result.phase == "gone" or result.phase == "burst" then
				vault.Finish(result.phase == "burst")
			elseif result.phase == "fight" and left <= 10 then
				vault.Warn()
			end
		end
		if result2 < result.landAt then
			local remaining = math.clamp(1 - (result.landAt - result2) / GiantEggConfig.Fall, 0, 1)
			v:Fall(remaining)
			if not v.roar and remaining > 0.1 and not throwing2 then
				v.roar = true
				play("CineRiser", 0.7, 1.05)
				play("CineRumble", 0.6)
			end
		elseif not flag3 then
			flag3 = true
			local flag6 = result2 - result.landAt > 1.2
			v:Land()
			stopPrepare()
			if not flag6 and not throwing2 then
				v:LandFx()
				play("CineExplosionHeavy", 0.9)
				play("CineExplosion", 0.6, 0.8)
				local _, humanoidRootPart = char()
				kick(
					if humanoidRootPart then math.clamp(
						3.4 - (humanoidRootPart.Position - Center).Magnitude / 70,
						0.5,
						3
					) else 1,
					Vector3.new(0, -1, 0)
				)
			end
			if sign >= 0 and not throwing2 then
				task.delay(if flag6 then 0 else 0.25, function() task.spawn(join) end)
			end
		elseif result.phase == "burst" then
			local difference = result2 - result.burstAt
			if difference < 0.75 and not flag4 then
				v.pre = math.clamp(difference / 0.75, 0, 1) ^ 1.5
				if not v.sung then
					v.sung = true
					if not throwing2 then
						play("CineRiser", 0.6, 1.5)
						any("EggCrack", 3, 1, 0.7)
					end
				end

				v:Update(dt, 0)
				if fighting then
					local character = char()
					if character and not TrainCombat.Surging(character) then
						TrainCombat.Stop(character)
					end
				end
			elseif flag4 then
				v:After(dt)
				if fighting and difference > 3.4 and not debounce then leaveFight(true) end
			else
				flag4 = true
				if difference < 2.5 then
					v:Burst()
					if not throwing2 then
						play("Egg_Break", 1)
						play("CineExplosion", 0.3, 0.9)
						kick(3, Vector3.new(0, 0.6, 1))
					end
				else
					v.dead = 0
					v.model:Destroy()
					v.hl.Enabled = false
					v.hull.CanCollide = false
				end
			end
		elseif result.phase == "gone" then
			local difference = result2 - result.burstAt
			if not v.told then
				v.told = true
				if difference < 3 and not throwing2 then
					play("CineRumble", 0.5, 1.2)
					any("EggCrack", 3, 0.6, 0.6)
				end

				if v2.n > 0 then
					task.spawn(function()
						task.wait(1.1)
						while throwing() do
							task.wait(0.5)
						end
						NoticeBanner.Show(
							"TIME'S UP!",
							"The egg got away, so nobody gets an animal. Hit it together next time!",
							"warn",
							5
						)
					end)
				end
			end
			if fighting then
				local character = char()
				if character and not TrainCombat.Surging(character) then
					TrainCombat.Stop(character)
				end
			end
			local away = v.away
			v:Escape(dt, difference, share)
			if v.away and not away and difference < 3 and not throwing2 then
				play("Strike_Dash1", 1, 0.55)
				play("CineExplosion", 0.35, 1.2)
				kick(1.6, Vector3.yAxis)
			end
			if fighting and difference > 1.9 and not debounce then leaveFight(true) end
		else
			v:Update(dt, share)
			if fighting and left < 10.05 then
				local second = math.ceil(left)
				if second ~= v.second and second >= 1 then
					v.second = second
					play("TrainPop", 0.6, if second <= 3 then 1.3 else 1)
				end
			end
		end
	end

	local flag6, line, urgent = false, "", false
	if result then
		if result.phase == "fall" or result2 < result.landAt then
			line = if result.form == "Ember" then "+2 rolls" elseif result.form == "Aurora" then "+10 sec" else "Here it comes!"
			urgent = true
			flag6 = true
		elseif result.phase == "fight" then
			line = if left <= 10 then "Collapse " .. Hud.Clock(math.max(0, left))
				else math.max(1, math.floor(share * 100 + 0.5)) .. "%  " .. Hud.Clock(left)
			flag6 = true
			urgent = left < 20
		end
	elseif autoOn() then
		local v9, v10 = coming(result2)
		v9 = v9 or 9999
		if v9 < 60 and v9 > 0 then
			flag6 = true
			local title = GiantEggConfig.Forms[GiantEggConfig.FormOf(v10)].title
			line = title .. "  " .. Hud.Clock(v9)
			urgent = v9 < 10
		end
		if v9 < 25 and v9 > GiantEggConfig.Fall - 0.3 then
			if not v7 then startPrepare(GiantEggConfig.WorldOf(v10)) end
		elseif v7 and v9 > 25 then
			stopPrepare()
			sign = -1
		end
		if v9 > 60 then v3, v4 = -1, -1 end
		if v7 then stepPrepare(v9, dt) end
	elseif v7 then
		stopPrepare()
		sign = -1
	end
	if flag6 and v4 < 0 and v3 < 0 and not throwing2 then
		v4 = 1
		play("TrainLevelUp", 0.5, 1.12)
		play("TrainPop", 0.7)
	end
	local pill = flag6
		and v3 < 0
		and not throwing2
		and not fighting
		and LocalPlayer:GetAttribute("AdminEventLocked") ~= true
		and (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) == 0
	if os.clock() - lastTime3 > 0.5 then
		lastTime3 = os.clock()
		men = 0
		if result then
			for _, player in ipairs(Players:GetPlayers()) do
				if player:GetAttribute("GiantEggFight") == result.id then men += 1 end
			end
		end
	end
	hud:Update(dt, {
		pill = pill,
		line = line,
		joined = sign >= 0 and (not result or result.phase == "fall"),
		urgent = urgent,
		fighting = fighting,
		share = share,
		left = left,
		men = men,
		charge = v2.charge / GiantEggConfig.RushEvery,
		alive = result ~= nil and result.phase == "fight" and result2 >= result.landAt,
	})
	music(dt)
end
local lastTime4 = 0
local v9, v10
RunService.RenderStepped:Connect(function(dt)
	local success, result2 = pcall(frame, dt)
	if not success and os.clock() - lastTime4 > 5 then
		lastTime4 = os.clock()
		warn("[GiantEgg] frame:", result2)
	end
	local result3 = now()
	local throwing2 = throwing()

	v9 = if debounce then v9 or os.clock() else nil
	if v9 and os.clock() - v9 > 7 then
		v9, debounce, flag2 = nil, false, false
		warn("[GiantEgg] busy too long: let go")
	end
	v10 = if userIds.open then v10 or os.clock() else nil
	if v10 and os.clock() - v10 > 24 then
		v10 = nil
		userIds.open = nil
		LocalPlayer:SetAttribute("RewardCardOpen", nil)
		if userIds.close then pcall(userIds.close) end
		for _, child in ipairs(screenGui:GetChildren()) do
			if child.Name == "Reward" or child.Name == "RewardShade" then child:Destroy() end
		end
		warn("[GiantEgg] the prize window stayed: closed")
	end
	if not result and fighting and not debounce then pcall(leaveFight, false) end
	cleanScreen(
		fighting or userIds.open == true or state.on and state.since > 0 and (debounce or #userIds > 0),
		throwing2
	)

	if
		#userIds > 0
		and not throwing2
		and not debounce
		and not userIds.open
		and (not result or result.phase ~= "burst" or result3 - result.burstAt > 1.4)
	then
		local v = table.remove(userIds, 1)
		userIds.open = true
		LocalPlayer:SetAttribute("RewardCardOpen", true)
		local success2, result4 = pcall(Reward.Show, screenGui, v, play, function()
			userIds.open = nil
			LocalPlayer:SetAttribute("RewardCardOpen", nil)
		end)
		userIds.close = if success2 then result4 else nil
		if not success2 then
			warn("[GiantEgg] prize window:", result4)
			userIds.open = nil
			LocalPlayer:SetAttribute("RewardCardOpen", nil)
			for _, child in ipairs(screenGui:GetChildren()) do
				if child.Name == "Reward" or child.Name == "RewardShade" then child:Destroy() end
			end
			pcall(function()
				NoticeBanner.Show(
					"GIANT EGG",
					tostring(v.pet and v.pet.name or "Your animal") .. " is in your backpack!",
					"ok",
					5
				)
			end)
		end
	end
end)
LocalPlayer.CharacterAdded:Connect(function()
	if fighting then GiantEggAct:FireServer("leave") end
	fighting = false
	debounce = false
	flag2 = false
	v5 = false
	v6 = 0
	view(false)
end)
read()