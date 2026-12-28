local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local parent = script.Parent
local hatchCine = parent:WaitForChild("HatchCine")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local LocalPlayer = Players.LocalPlayer

local byPhase = {
	charge = 1.2,
	throw = 1.3,
	lane = 1.4,
	drop = 1.3,
	leap = 1.4,
	relay = 1.4,
	celestial = 1.8,
	enter = 1.3,
	void = 1.3,
	comet = 1.8,
	arrive = 1.4,
}
local HuntLive = {}
local v
local function L()
	if v then return v end
	v = {
		Show = require(hatchCine:WaitForChild("HuntShow")), Stage = require(hatchCine:WaitForChild("HuntStage")), Maid = require(hatchCine:WaitForChild("Maid")),
		K = require(Shared:WaitForChild("FxKit")),
		CineHud = require(parent:WaitForChild("CineHud")), Overlay = require(parent:WaitForChild("CinematicOverlay")), Hatch = require(hatchCine),
		FE = require(parent:WaitForChild("FlightEncounter")),
		Claim = require(parent:WaitForChild("ClaimPrompt")), Enc = require(Shared:WaitForChild("FlightEncounterConfig")), Hunt = require(Shared:WaitForChild("HuntEncounterConfig")),
	}
	return v
end
task.defer(function() pcall(L) end)
function HuntLive.Wants(instance)
	if
		ReplicatedStorage:GetAttribute("HuntCinematicOff") == true
		or LocalPlayer:GetAttribute("HuntCinematicOff") == true
	then
		return false
	end
	local success = pcall(L)
	return success and instance ~= nil and instance:FindFirstChild("HumanoidRootPart") ~= nil
end
function HuntLive.Can(data): boolean
	if type(data) ~= "table" or data.Quick or data.Split then return false end
	return HuntLive.Row(data) ~= nil
		and typeof(data.Ground) == "Vector3"
		and data.ZoneId ~= nil
		and type(data.Hatch) == "table"
end

function HuntLive.Row(data)
	local tutorialEncounter = data.TutorialEncounter or data.EggEncounter
	if
		type(tutorialEncounter) == "table"
		and type(tutorialEncounter.Eggs) == "table"
		and #tutorialEncounter.Eggs >= 1
	then
		return tutorialEncounter
	end
	local hatch = data.Hatch
	if type(hatch) ~= "table" or not hatch.Rarity then return nil end
	local mutation = type(hatch.Mutation) == "table" and hatch.Mutation or {}
	local tier
	pcall(function() tier = require(Shared:WaitForChild("PetConfig")).TierOf(hatch) end)
	return {
		Eggs = {
			{
				rarity = hatch.Rarity,
				tier = hatch.Tier or tier,
				look = mutation.Visual or "Normal",
				size = mutation.Size or "Normal",
			},
		},
		Options = { hatch },
		Default = 1,
		AutoBest = true,
	}
end
local lastValue = false
local v2
function HuntLive.Aim(flag: boolean)
	if flag == lastValue then return end
	lastValue = flag
	local success, result = pcall(L)
	if success then result.K.Hold(flag) end
	if flag then
		HuntLive.Rearm()
	elseif v2 then
		v2.stop()
		v2 = nil
	end
end

function HuntLive.Rearm()
	if v2 then
		v2.stop()
		v2 = nil
	end
	if ReplicatedStorage:GetAttribute("HuntCinematicOff") == true or not LocalPlayer.Character then
		return
	end
	local success, result = pcall(function()
		return require(parent:WaitForChild("HuntReady")).Start(LocalPlayer.Character)
	end)
	if success then
		v2 = result
	else
		warn("[HuntLive] ready", result)
	end
end

local currentLast
function HuntLive.Active(): boolean
	return currentLast ~= nil
end
function HuntLive.Press()
	if LocalPlayer:GetAttribute("AutoSkipOn") == true and LocalPlayer:GetAttribute("Pass_AutoSkip") == true then
		return
	end
	pcall(function() require(hatchCine:WaitForChild("HuntScore")).Press() end)
end
function HuntLive.Cancel()
	local currentLast2 = currentLast
	if currentLast2 then
		currentLast2.cancelled = true
		currentLast2.clean()
	end
end

function HuntLive.Play(data, data2)
	local result = L()
	if v2 then
		v2.stop()
		v2 = nil
	end
	if currentLast then HuntLive.Cancel() end
	local character = data2.character
	local currentCamera = Workspace.CurrentCamera
	local row = HuntLive.Row(data)
	local maid = result.Maid.new()
	local huntCine = Instance.new("Folder")
	huntCine.Name = "HuntCine"
	huntCine.Parent = Workspace:FindFirstChild("Effects") or Workspace
	local huntGui = Instance.new("ScreenGui")
	local sibling = Enum.ZIndexBehavior.Sibling
	huntGui.Name = "HuntGui"
	huntGui.IgnoreGuiInset = true
	huntGui.ResetOnSpawn = false
	huntGui.DisplayOrder = 22
	huntGui.ZIndexBehavior = sibling
	huntGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	local last = { cancelled = false }
	currentLast = last
	local show
	local connections = {}

	local descendantSet = {}
	local function veil(descendant)
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			descendant.LocalTransparencyModifier = 1
			return
		end
		if
			(
				descendant:IsA("ParticleEmitter")
				or descendant:IsA("Trail")
				or descendant:IsA("Beam")
				or descendant:IsA("Light")
				or descendant:IsA("Highlight")
				or descendant:IsA("BillboardGui")
			)
			and descendant.Enabled
		then
			descendantSet[descendant] = true
			descendant.Enabled = false
		end
	end
	local function veilAll(instance)
		for _, descendant in ipairs(instance:GetDescendants()) do
			veil(descendant)
		end
	end
	local function mine(child)
		if child:GetAttribute("ThrowId") ~= data.ThrowId then return end
		veilAll(child)
		table.insert(connections, child.DescendantAdded:Connect(veil))
	end

	local count = 0
	local list = {}
	local function endWalls(z: number)
		if #list == 0 then
			local zones = Workspace:FindFirstChild("Zones")
			for _, instance in ipairs(zones and zones:GetChildren() or {}) do
				local endWall = instance:FindFirstChild("EndWall")
				if endWall then table.insert(list, { folder = endWall, off = false }) end
			end
			if #list == 0 then return end
		end
		count += 1
		for _, item in ipairs(list) do
			local maxZ = -math.huge
			for _, part in ipairs(item.folder:GetChildren()) do
				if part:IsA("BasePart") then
					maxZ = math.max(maxZ, part.Position.Z + part.Size.Z / 2)
				end
			end
			local off = maxZ > -math.huge and z < maxZ + (item.off and 4 or 1)
			if off ~= item.off or off and count % 15 == 0 then
				item.off = off
				for _, descendant in ipairs(item.folder:GetDescendants()) do
					if descendant:IsA("BasePart") or descendant:IsA("Decal") then
						descendant.LocalTransparencyModifier = if off then 1 else 0
					end
				end
			end
		end
	end

	local lastValue = false
	local function chat(flag: boolean)
		if flag == lastValue then return end
		local StarterGui = game:GetService("StarterGui")
		if flag then
			local success, result = pcall(function()
				return StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Chat)
			end)
			if not success or not result then return end
		end
		if pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, not flag) end) then
			lastValue = flag
		end
	end
	local done = false
	function last.clean()
		if done then return end
		done = true
		pcall(function() RunService:UnbindFromRenderStep("HuntLive") end)
		pcall(endWalls, math.huge)
		pcall(chat, false)
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		if show then pcall(show.Destroy, show) end
		pcall(maid.Clean, maid)
		if currentLast == last then
			Workspace:SetAttribute("HuntRoad", nil)
			pcall(function() require(hatchCine:WaitForChild("HuntStream")).Stop() end)
		end
		huntCine:Destroy()
		huntGui:Destroy()

		pcall(function() Workspace.CurrentCamera.FieldOfView = 70 end)
		if character and character.Parent then
			for _, descendant in ipairs(character:GetDescendants()) do
				if descendant:IsA("BasePart") or descendant:IsA("Decal") then
					descendant.LocalTransparencyModifier = 0
				end
			end
		end
		for k in pairs(descendantSet) do
			if k.Parent then k.Enabled = true end
		end
		if currentLast == last then currentLast = nil end
		LocalPlayer:SetAttribute("HuntPhase", nil)
	end
	local success, result2 = pcall(function()
		local options = row.Options or {}
		local v
		local ground = data.Ground
		pcall(function()
			local MapConfig = require(Shared:WaitForChild("MapConfig"))
			local z = MapConfig.DistanceToZ(MapConfig.FieldEndDistance) + 130
			if z > ground.Z then
				ground = Vector3.new(ground.X, ground.Y + (MapConfig.GroundY(z) - MapConfig.GroundY(ground.Z)), z)
			end
		end)
		local tutorialEncounter = data.TutorialEncounter
		for _, egg in ipairs(row.Eggs) do
			egg.size = egg.size or "Normal"
			egg.look = egg.look or "Normal"
		end
		local data3 = {
			Tutorial = if tutorialEncounter then { Arrow = tutorialEncounter.Arrow } else nil,
			ZoneId = data.ZoneId, Distance = data.Distance, Ground = ground, Luck = data.Luck, WorldLuck = data.WorldLuck, RollLuck = data.RollLuck,
			Void = data.SpearId == "Void_Spear",
			Eggs = row.Eggs, Options = options, Default = row.Default,
			Window = (
				row.Hunt7 and row.Hunt7.Window
				or (if tutorialEncounter then result.Enc.WindowFor("Tutorial") else 4.2)
			)
				* (result.Enc.IsTouch() and result.Enc.Mobile and result.Enc.Mobile.WindowMul or 1),
		}
		if row.Hunt and row.Hunt.Window then
			data3.Window = math.max(data3.Window, row.Hunt.Window)
		end
		local result2 = result.Stage.build({
			char = character,
			folder = huntCine,
			gui = huntGui,
			maid = maid,
			data = data3,
			perfect = data2.perfect,
			S0 = data2.S0,
		})
		function result2.hatchOf(default)
			if v == default then return data.Hatch end
			local egg = row.Eggs[default]
			return options[default] or (if default == row.Default then data.Hatch else {
				Rarity = egg.rarity,
				Tier = egg.tier,
				Mutation = { Visual = egg.look, Size = egg.size },
			})
		end
		function result2.onPick(p)
			v = p
			if type(row.Token) == "string" then result.FE.SendTutorialPick(data, p) end
		end

		local list = { tostring(data.ZoneId) }
		for _, world in ipairs(result2.worlds) do
			table.insert(list, tostring(world.id))
		end
		Workspace:SetAttribute("HuntRoad", table.concat(list, ","))

		task.wait()
		if done then return end
		pcall(function()
			require(hatchCine:WaitForChild("HuntStream")).Throw(ground, result2.worlds)
		end)
		show = result.Show.new(result2)
		function show.ctx.stompsNow()
			return show.tl.ctx.stomps
		end
		last.show = show
		veilAll(character)
		table.insert(connections, character.DescendantAdded:Connect(veil))
		local projectiles = Workspace:FindFirstChild("Projectiles")
		if projectiles then
			for _, child in ipairs(projectiles:GetChildren()) do
				mine(child)
			end
			table.insert(connections, projectiles.ChildAdded:Connect(mine))
		end
		pcall(result.CineHud.HideAll)
		pcall(result.Overlay.SetHudHidden, true)
		huntGui.Enabled = true
		currentCamera.CameraType = Enum.CameraType.Scriptable

		local flag = tutorialEncounter == nil
		for default in ipairs(row.Eggs) do
			local hatch = options[default] or (if default == row.Default then data.Hatch else nil)
			if type(hatch) ~= "table" or hatch.IsNew ~= false or row.Eggs[default].hunt then
				flag = false
			end
		end
		if RunService:IsStudio() and LocalPlayer:GetAttribute("DebugCineSkip") == true then
			flag = true
		end

		local function canSkip()
			local hatch = data.Hatch
			if v == nil then
				return flag and byPhase[show.tl.phase] ~= nil and show.tl.phase ~= "arrive" and show.real > 1
			end
			return v ~= nil
				and (
					hatch.IsNew == false
					or RunService:IsStudio() and LocalPlayer:GetAttribute("DebugCineSkip") == true
				)
				and show.tl.phase ~= "burst"
				and show.tl.phase ~= "fuse"
		end
		local skip = Instance.new("TextButton")
		local fredokaOne = Enum.Font.FredokaOne
		local white = Color3.new(1, 1, 1)
		local textSize = 26 * result2.uiScale
		skip.Name = "Skip"
		skip.Text = "SKIP  >>"
		skip.Font = fredokaOne
		skip.TextColor3 = white
		skip.TextSize = textSize
		skip.Visible = false
		skip.ZIndex = 70
		local vector2 = Vector2.new(1, 1)
		local udim = UDim2.new(1, -24, 1, -24)
		local udim_2 = UDim2.fromOffset(150 * result2.uiScale, 52 * result2.uiScale)
		local color = Color3.fromRGB(30, 32, 48)
		skip.AnchorPoint = vector2
		skip.Position = udim
		skip.Size = udim_2
		skip.BackgroundColor3 = color
		skip.BackgroundTransparency = 0.2
		skip.Parent = huntGui
		pcall(function() require(Shared:WaitForChild("SkipButton")).Style(skip, result2.uiScale) end)

		local debounce = false
		local function toEggs()
			if debounce then return end
			debounce = true
			local skipFade = Instance.new("Frame")
			local udim = UDim2.fromScale(1, 1)
			local black = Color3.new()
			skipFade.Name = "SkipFade"
			skipFade.Size = udim
			skipFade.BackgroundColor3 = black
			skipFade.BackgroundTransparency = 1
			skipFade.BorderSizePixel = 0
			skipFade.ZIndex = 65
			skipFade.Parent = huntGui
			local TweenService = game:GetService("TweenService")
			TweenService:Create(skipFade, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
			task.spawn(function()
				local raycastParams = RaycastParams.new()
				raycastParams.FilterType = Enum.RaycastFilterType.Include
				raycastParams.FilterDescendantsInstances = {
					Workspace:FindFirstChild("Zones") or Workspace,
					Workspace:FindFirstChild("Map") or Workspace,
				}
				local startTime = os.clock()
				repeat
					task.wait()
				until
					os.clock() - startTime > 0.14
					and (
						os.clock() - startTime > 2.5
						or Workspace:Raycast(ground + Vector3.new(0, 25, 0), Vector3.new(0, -60, 0), raycastParams) ~= nil
					)
				if done then return end
				if v == nil and byPhase[show.tl.phase] then
					local success, result = pcall(show.Skip, show)
					if not success then warn("[HuntLive] skip:", result) end
				end
				task.wait(0.06)
				if done then return end
				TweenService:Create(skipFade, TweenInfo.new(0.22), { BackgroundTransparency = 1 }):Play()
				task.wait(0.24)
				skipFade:Destroy()
				task.wait(0.5)
				debounce = false
			end)
		end
		skip.Activated:Connect(function()
			if canSkip() and v ~= nil then show:Skip() end
		end)

		local skipFlight = Instance.new("TextButton")
		skipFlight.Name, skipFlight.Text, skipFlight.Visible, skipFlight.ZIndex = "SkipFlight", "", false, 66
		skipFlight.Parent = huntGui
		pcall(function()
			require(Shared:WaitForChild("SkipButton")).Style(skipFlight, result2.uiScale)
		end)
		local guiObject = skipFlight:FindFirstChildWhichIsA("GuiObject")
		skipFlight.Activated:Connect(function()
			if v == nil and canSkip() then toEggs() end
		end)
		local autoSkipOn = LocalPlayer:GetAttribute("Pass_AutoSkip") == true
			and LocalPlayer:GetAttribute("AutoSkipOn") == true
		local done2 = false
		local elapsed = 0
		local sum = 1
		RunService:BindToRenderStep("HuntLive", Enum.RenderPriority.Camera.Value + 1, function(dt)
			if done then return end
			dt = math.min(dt, 0.05)
			elapsed += dt
			if elapsed > 0.4 then
				elapsed = 0
				veilAll(character)
			end
			if row.AutoBest and show.tl.phase == "aim" and show.scope and show.scope.active and show.tl.pt > 0.5 then
				if row.Default and show.scope.index ~= row.Default then
					pcall(show.scope._lock, show.scope, row.Default, true)
				end
				show.scope:Confirm("auto")
			end
			local canSkip2 = canSkip()
			skip.Visible = canSkip2 and v ~= nil and not show.skipped
			skipFlight.Visible = v == nil and (canSkip2 or debounce)
			if guiObject then guiObject.Visible = not debounce end
			if v ~= nil then chat(true) end
			if canSkip2 and autoSkipOn and v ~= nil and not show.skipped then
				local quickHatchKeeps = true
				pcall(function() quickHatchKeeps = result.Hatch.QuickHatchKeeps(data.Hatch) end)
				if not quickHatchKeeps then show:Skip() end
			end
			sum += ((v == nil and byPhase[show.tl.phase] or 1) - sum) * math.min(1, dt * 8)
			local success, result3 = pcall(show.Step, show, dt * sum)
			if not success then
				if not done2 then
					done2 = true
					warn("[HuntLive] scene error:", result3)
					LocalPlayer:SetAttribute("HuntSceneFailed", true)
					local text = tostring(result3)
					task.spawn(function() error("[HuntLive] scene: " .. text, 0) end)
				end
			elseif result3 then
				currentCamera.CameraType = Enum.CameraType.Scriptable
				local position = result3[1]
				if v ~= nil then
					local max = math.max(0, position.Y - ground.Y - 15) * 3 + 34.5
					if math.abs(position.X) > max then
						position = Vector3.new(math.clamp(position.X, -max, max), position.Y, position.Z)
					end
				end
				currentCamera.CFrame = CFrame.lookAt(position, result3[2]) * CFrame.Angles(0, 0, math.rad(result3[4]))
				currentCamera.FieldOfView = result3[3]
				endWalls(result3[1].Z)
			end
			LocalPlayer:SetAttribute("HuntPhase", show.tl.phase)
		end)
		local startTime = os.clock()
		while not done and not done2 and not show.finished and os.clock() - startTime < 180 do
			task.wait()
		end
		if done2 and not done and not v and type(row.Token) == "string" then
			result.FE.SendTutorialPick(data, show.scope and show.scope.index or row.Default)
		end
	end)
	if not success then
		warn("[HuntLive] failed:", result2)
		LocalPlayer:SetAttribute("HuntSceneFailed", true)
		if type(row.Token) == "string" then pcall(result.FE.SendTutorialPick, data, row.Default) end
	end
	local choice = show and show.choice
	if last.cancelled then return nil end
	last.finish = last.clean
	HuntLive.last = last
	return choice or "line"
end

function HuntLive.Finish()
	local last = HuntLive.last
	HuntLive.last = nil
	if last then last.clean() end
end
return HuntLive