local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local ContentProvider = game:GetService("ContentProvider")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local DimensionCrossing = ReplicatedStorage:WaitForChild("DimensionCrossing")
local Config = require(DimensionCrossing:WaitForChild("Config"))
local Util = require(script:WaitForChild("Util"))
local Poses = require(script:WaitForChild("Poses"))
local VoidScene = require(script:WaitForChild("VoidScene"))
local Departure = require(script:WaitForChild("Departure"))
local Screens = require(script:WaitForChild("Screens"))
local Confirm = require(script:WaitForChild("Confirm"))

local Remotes = DimensionCrossing:WaitForChild("Remotes", 60)
if not Remotes then return end
local Request = Remotes:WaitForChild("Request")
local Commit = Remotes:WaitForChild("Commit")
local Cancel = Remotes:WaitForChild("Cancel")

local here = DimensionCrossing:GetAttribute("Here") or "DimensionI"
local debounce = false
local flag = true
local state = { reduced = nil, low = nil }

local function reducedMotion()
	if state.reduced ~= nil then return state.reduced end
	return GuiService.ReducedMotionEnabled
end
local function lowGraphics()
	if state.low ~= nil then return state.low end
	local success, result = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
	end)
	return success and result > 0 and result <= 3
end
local function findPortal(childName): Instance?
	local map = Workspace:FindFirstChild("Map")
	local lobby = map and map:FindFirstChild("Lobby")
	return lobby and lobby:FindFirstChild(childName)
end
local function liveCharacter()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoidRootPart and humanoid.Health > 0 then
		return character, humanoid, humanoidRootPart
	end
	return nil
end
local done = false
local function preload()
	if done then return end
	done = true
	task.spawn(function()
		local list = {}
		for _, image in pairs(Config.Images) do
			table.insert(list, image)
		end
		for _, soundId in pairs(Config.Sounds) do
			if soundId ~= "" then
				local sound = Instance.new("Sound")
				sound.SoundId = soundId
				table.insert(list, sound)
			end
		end
		pcall(function() ContentProvider:PreloadAsync(list) end)
	end)
end
local function watchLife(maid, character, p)
	local flag = false
	maid:Add(p.Died:Connect(function() flag = true end))
	maid:Add(LocalPlayer.CharacterRemoving:Connect(function() flag = true end))
	return function() return flag or character.Parent == nil end
end

local lastTime = -10
local function tell(kind: string)
	if os.clock() - lastTime < 4 then return end
	lastTime = os.clock()
	local text = "THE WAY IS CLOSED"
	local text2 = "Step through again in a moment."
	if kind == "last world" then
		text = "REALM II IS LOCKED"
		text2 = "Unlock all 16 worlds to enter."
	elseif kind == "step closer" then
		text = "STEP CLOSER"
		text2 = "Walk back to the portal and try again."
	elseif kind == "Finish your current action first" then
		text2 = "Finish your current action first."
	elseif kind == "paused" then
		text2 = "Entry is paused in this server."
	elseif kind == "finish the tutorial first" then
		text = "FINISH THE TUTORIAL FIRST"
		text2 = "The portal opens for you after that."
	elseif kind == "your progress is still loading" or kind == "profile not ready" then
		text = "ONE MOMENT"
		text2 = "Your progress is still loading."
	end
	if kind == "last world" and ReplicatedStorage.Shared:FindFirstChild("RealmGate") then
		pcall(function() require(ReplicatedStorage.Shared.RealmGate).Say() end)
		return
	end
	pcall(function()
		require(ReplicatedStorage.Shared:WaitForChild("NoticeBanner")).Show(text, text2, "info", 4)
		if kind == "finish the tutorial first" then
			local noticeBanner = LocalPlayer.PlayerGui:FindFirstChild("NoticeBanner")
			local noticeBannerFrame = noticeBanner and noticeBanner:FindFirstChildWhichIsA("Frame")
			if noticeBannerFrame then
				local position = noticeBannerFrame.Position
				noticeBannerFrame.Position = position + UDim2.fromOffset(0, 74)
				task.delay(4.8, function()
					if noticeBannerFrame.Parent then noticeBannerFrame.Position = position end
				end)
			end
		end
	end)
end
local RealmGate = require(ReplicatedStorage.Shared:WaitForChild("RealmGate"))

-- This experience has one place. Play the existing departure, then release
-- the local character and camera before the server moves the real character.
local function depart(foundKey)
	if debounce then return end
	local portal = Config.Portals[foundKey]
	local model = portal and findPortal(portal.Model)
	local character, hum = liveCharacter()
	if not model or not character then return end
	debounce = true
	local ok, result = pcall(function() return Request:InvokeServer(foundKey) end)
	if not ok or type(result) ~= "table" or not result.ok then
		debounce = false
		tell(if type(result) == "table" then result.reason else "unavailable")
		return
	end
	local maid = Util.Maid.new()
	local played, outcome = pcall(function()
		local aborted = watchLife(maid, character, hum)
		Util.lockPlayer(maid)
		local mode = if reducedMotion() then "reduced" else result.mode
		local state = {
			U = Util, P = Poses, Void = VoidScene, Config = Config, maid = maid, frame = Util.portalFrame(model),
			look = Config.Looks[portal.Look], mode = mode, low = lowGraphics(), character = character,
			cover = Util.cover(maid), sounds = Util.sounds(maid, Config.Sounds),
			skip = if mode == "first" then Screens.skip(Util, maid) else { fired = false },
			aborted = aborted, kit = DimensionCrossing:FindFirstChild("VoidKit"), camSide = portal.CamSide,
			ask = function() end,
		}
		maid:Add(function()
			if state.releaseMusic then state.releaseMusic(1.5) end
		end)
		return Departure.play(state)
	end)
	maid:Clean()
	if not played then warn("[Crossing] Skipping unavailable animation", outcome) end
	if character ~= LocalPlayer.Character or hum.Health <= 0 or outcome == "aborted" then
		Cancel:FireServer(result.ticket)
	else
		local sent, response = pcall(function() return Commit:InvokeServer(result.ticket) end)
		if not sent or type(response) ~= "table" or not response.ok then
			Cancel:FireServer(result.ticket)
			tell(if type(response) == "table" then response.reason else "unavailable")
		end
	end
	debounce = false
end

-- Keep an exit on screen even when the island's proximity prompt is out of
-- view. Only the server can move a visitor back, including during a pause.
local exitGui = Instance.new("ScreenGui")
exitGui.Name = "RealmPreviewExit"
exitGui.ResetOnSpawn = false
exitGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
exitGui.DisplayOrder = 15
exitGui.Enabled = false
local exitButton = Instance.new("TextButton")
exitButton.AnchorPoint = Vector2.new(0.5, 1)
exitButton.Position = UDim2.new(0.5, 0, 1, -82)
exitButton.Size = UDim2.fromOffset(212, 46)
exitButton.BackgroundColor3 = Color3.fromRGB(39, 24, 76)
exitButton.TextColor3 = Color3.new(1, 1, 1)
exitButton.Font = Enum.Font.FredokaOne
exitButton.TextSize = 17
exitButton.Text = "RETURN TO LOBBY"
exitButton.Parent = exitGui
Instance.new("UICorner", exitButton).CornerRadius = UDim.new(0, 13)
local rim = Instance.new("UIStroke")
rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
rim.Color = Color3.fromRGB(170, 127, 255)
rim.Thickness = 2
rim.Parent = exitButton
exitGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
local returning = false
exitButton.Activated:Connect(function()
	if returning then return end
	returning = true
	local ok, response = pcall(function() return Request:InvokeServer("return") end)
	if not ok or type(response) ~= "table" or not response.ok then tell("unavailable") end
	returning = false
end)
local function syncVisit()
	local inside = LocalPlayer:GetAttribute("RealmPreview") == true
	exitGui.Enabled = inside
	if not inside then return end
	flag = false
	task.spawn(function()
		local island = Workspace:WaitForChild("StilledevRealmPreview", 5)
		local core = island and island:WaitForChild("PortalCore", 3)
		for _ = 1, 40 do
			if not core or not LocalPlayer:GetAttribute("RealmPreview") then return end
			local _, _, root = liveCharacter()
			if root and (root.Position - core.Position).Magnitude < 65 then
				local cam = Workspace.CurrentCamera
				if cam and cam.CameraType == Enum.CameraType.Custom then
					cam.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 4, 11), root.Position + Vector3.new(0, 3, -15))
				end
				Screens.notice(Util, "REALM II   •   ISLAND PREVIEW", 3)
				return
			end
			task.wait(0.1)
		end
	end)
end
LocalPlayer:GetAttributeChangedSignal("RealmPreview"):Connect(syncVisit)
syncVisit()

local invitation = { title = "VISIT THE RIFT?", text = "Realm II preview • Return any time.", yes = "ENTER" }
local key = "Corruption"
local gate = Config.Portals[key]
if gate.From == here then
	task.spawn(function()
		local dialog
		while true do
			task.wait(0.1)
			local model = findPortal(gate.Model)
			local _, _, root = liveCharacter()
			local ready = model and root and not debounce and not LocalPlayer:GetAttribute("RealmPreview")
				and not LocalPlayer:GetAttribute("InEncounter") and not LocalPlayer:GetAttribute("IsThrowing")
				and not LocalPlayer:GetAttribute("GiantEggFight") and not Workspace:GetAttribute("GateHeld")
				and DimensionCrossing:GetAttribute("TravelOpen") == true and RealmGate.Open()
			if dialog and (dialog.gone or not ready) then
				dialog.close()
				dialog = nil
			end
			if not ready then continue end
			local frame = Util.portalFrame(model)
			local depth, side = frame.fs(root.Position)
			if math.abs(depth) < 65 and math.abs(side) < 65 then preload() end
			local near = math.abs(root.Position.Y - frame.P.Y) < 9 and depth > 0.5
				and depth < Config.Trigger.Depth and math.abs(side) < Config.Trigger.HalfWidth
			if depth > Config.Trigger.Depth + 1.5 or math.abs(side) > Config.Trigger.HalfWidth + 3 then
				flag = true
				if dialog then dialog.close() dialog = nil end
			end
			if near and flag and not dialog then
				flag = false
				if not RealmGate.CanEnter() then
					tell("last world")
				elseif not RealmGate.Tester() and LocalPlayer:GetAttribute("TutorialStep") ~= 0 then
					tell("finish the tutorial first")
				else
					dialog = Confirm.open(Util, frame, Config.Looks[gate.Look], invitation, function(accepted)
						if accepted then
							depart(key)
						else
							Confirm.stepBack(frame, Config.Trigger.Depth + 4)
						end
					end)
				end
			end
		end
	end)
end
