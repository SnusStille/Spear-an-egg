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
-- Play local game SFX outside the cinematic's Maid. Quick crossings clean
-- their sound folder immediately, which can cut off a still-loading cue.
local audio = game:GetService("SoundService")
local portalAudio = {}
local function cue(name, volume, pitch)
	local sample = portalAudio[name]
	if not sample then return end
	local sound = sample:Clone()
	sound.Name = "Portal_" .. name
	sound.Volume, sound.PlaybackSpeed = volume, pitch
	local group = audio:FindFirstChild("SFX", true)
	if group and group:IsA("SoundGroup") then sound.SoundGroup = group end
	sound.Parent = audio
	sound:Play()
	game:GetService("Debris"):AddItem(sound, 6)
end
task.spawn(function()
	local bank = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Sounds")
	local list = {}
	for _, key in {"EggWhoosh", "CineRumble", "CineClaim", "Strike_Dash1"} do
		local sound = bank:FindFirstChild(key) or bank:WaitForChild(key, 3)
		if sound and sound:IsA("Sound") then
			portalAudio[key] = sound
			table.insert(list, sound)
		end
	end
	pcall(ContentProvider.PreloadAsync,ContentProvider,list)
end)
local function departureCue(entering)
	cue("EggWhoosh",0.63,if entering then 0.69 else 1.24)
	cue("Strike_Dash1",0.34,if entering then 0.83 else 1.15)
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
	if Workspace.StreamingEnabled and result.destination then
		task.spawn(function()
			pcall(function() LocalPlayer:RequestStreamAroundAsync(result.destination, 3) end)
		end)
	end
	local maid = Util.Maid.new()
	departureCue(true)
	local finalTint = Color3.fromRGB(18, 12, 38)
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
		local result = Departure.play(state)
		local lastFrame = state.cover.gui:FindFirstChildOfClass("Frame")
		if lastFrame then finalTint = lastFrame.BackgroundColor3 end
		return result
	end)
	-- Keep the veil independent of the departing camera and character locks.
	local handoff = Util.Maid.new()
	local veil = Util.cover(handoff, 9100)
	veil.set(1, finalTint)
	task.delay(6, function() handoff:Clean() end)
	maid:Clean()
	if not played then warn("[Crossing] Skipping unavailable animation", outcome) end
	if character ~= LocalPlayer.Character or hum.Health <= 0 or outcome == "aborted" then
		Cancel:FireServer(result.ticket)
	else
		local sent, response = pcall(function() return Commit:InvokeServer(result.ticket) end)
		if not sent or type(response) ~= "table" or not response.ok then
			Cancel:FireServer(result.ticket)
			tell(if type(response) == "table" then response.reason else "unavailable")
		elseif response.destination then
			local untilTime = os.clock() + 2
			repeat
				task.wait()
				local _, _, root = liveCharacter()
				if not root or character ~= LocalPlayer.Character then break end
				local map = Workspace:FindFirstChild("VoidedForest")
				if (root.Position - response.destination).Magnitude < 10 and map and map:FindFirstChild("Baseplate", true) then break end
			until os.clock() >= untilTime
		end
	end
	local elapsed = 0
	local duration = if reducedMotion() then 0.12 else 0.46
	while veil.gui.Parent and elapsed < duration do
		elapsed += game:GetService("RunService").RenderStepped:Wait()
		local t = math.min(1, elapsed / duration)
		veil.set(1 - t*t*(3 - 2*t))
	end
	handoff:Clean()
	debounce = false
end

-- An expanding double spiral of water droplets. Client-only,
-- non-interactive, with a second cleanup path if the character disappears.
local function tide(origin)
	if reducedMotion() then return end
	local effect = Instance.new("Folder")
	effect.Name = "RealmTide"
	effect.Parent = Workspace
	game:GetService("Debris"):AddItem(effect, 2)
	local count = if lowGraphics() then 10 else 22
	local beads = {}
	for i = 1, count do
		local bead = Instance.new("Part")
		bead.Shape = Enum.PartType.Ball
		bead.Material = Enum.Material.Neon
		bead.Anchored, bead.CastShadow = true, false
		bead.CanCollide, bead.CanTouch, bead.CanQuery = false, false, false
		bead.Color = if i % 2 == 0 then Color3.fromRGB(62, 241, 252) else Color3.fromRGB(163, 153, 255)
		bead.Position = origin
		bead.Parent = effect
		beads[i] = bead
	end
	task.spawn(function()
		local elapsed = 0
		while effect.Parent and elapsed < 1.5 and LocalPlayer:GetAttribute("RealmPreview") do
			local t = elapsed / 1.5
			for i, bead in beads do
				local phase = math.floor((i - 1) / 2) / (count / 2)
				local a = phase * 5 + t * 7 + (i % 2) * math.pi
				local radius = 2.2 + t * 2.3
				bead.Position = origin + Vector3.new(math.cos(a)*radius, -2.6 + (phase * 3 + 4)*t, math.sin(a)*radius)
				bead.Size = Vector3.one * (0.12 + 0.22 * phase) * (1 - 0.6*t)
				bead.Transparency = 0.1 + 0.9*t*t
			end
			elapsed += game:GetService("RunService").RenderStepped:Wait()
		end
		effect:Destroy()
	end)
end
-- Reuse the quick departure and cover the streaming handoff in either direction.
local returnVeil
LocalPlayer:GetAttributeChangedSignal("RealmReturning"):Connect(function()
	if not LocalPlayer:GetAttribute("RealmReturning") or returnVeil then return end
	local maid = Util.Maid.new()
	local cover = Util.cover(maid, 9100)
	returnVeil = maid
	departureCue(false)
	local function fade(value, duration)
		local dt, from = 0, cover.alpha
		while dt < duration and cover.gui.Parent do
			dt += game:GetService("RunService").RenderStepped:Wait()
			cover.set(from + (value-from) * math.min(1, dt/duration), Color3.fromRGB(18, 12, 38))
		end
	end
	local timeout = os.clock() + 4
	local gate = Workspace:FindFirstChild("ForestReturnGate")
	local character, hum, root = liveCharacter()
	if gate and character and root and (root.Position - gate:GetPivot().Position).Magnitude <= 16 then
		local shot = Util.Maid.new()
		local cinematic
		local ok, err = pcall(function()
			local portal = Config.Portals.Corruption
			local aborted = watchLife(shot, character, hum)
			Util.lockPlayer(shot)
			cinematic = {
				U = Util, P = Poses, Void = VoidScene, Config = Config, maid = shot, frame = Util.portalFrame(gate),
				look = Config.Looks[portal.Look], mode = if reducedMotion() then "reduced" else "quick",
				low = lowGraphics(), character = character, cover = cover, sounds = Util.sounds(shot, Config.Sounds),
				skip = { fired = false }, aborted = aborted, camSide = portal.CamSide, ask = function() end,
			}
			Departure.play(cinematic)
		end)
		if cinematic and cinematic.releaseMusic then cinematic.releaseMusic(1.5) end
		shot:Clean()
		if not ok then warn("[Return gate]",err) end
	end
	fade(1, 0.12)
	while LocalPlayer:GetAttribute("RealmReturning") and os.clock() < timeout do task.wait() end
	fade(0, if reducedMotion() then 0.12 else 0.32)
	maid:Clean()
	returnVeil = nil
end)
-- Restore the exact lobby sky instances, including event settings.
local forestSky = Util.Maid.new()
local visitNumber = 0
-- Departure already plays a portal cue. Complete both crossings on the
-- replicated realm change so a declined or failed trip never plays arrival.
local previousRealm = LocalPlayer:GetAttribute("RealmPreview") == true
local function arrivalCue(inside)
	cue("CineRumble", if inside then 0.42 else 0.19, if inside then 0.84 else 1.3)
	task.delay(0.13,function()
		if previousRealm == inside then cue("CineClaim",0.52,if inside then 0.8 else 1.2) end
	end)
end
local function syncVisit()
	visitNumber += 1
	local visit = visitNumber
	local inside = LocalPlayer:GetAttribute("RealmPreview") == true
	if inside ~= previousRealm then
		previousRealm = inside
		arrivalCue(inside)
	end
	forestSky:Clean()
	if not inside then return end
	flag = false
	task.spawn(function()
		local lighting = game:GetService("Lighting")
		local sky = ReplicatedStorage:WaitForChild("VoidSky", 5)
		if visit ~= visitNumber or not sky then return end
		for _, prior in lighting:GetChildren() do
			if prior:IsA("Sky") or prior:IsA("Atmosphere") then
				prior.Parent = nil
				forestSky:Add(function() prior.Parent = lighting end)
			end
		end
		for _, template in sky:GetChildren() do
			if template:IsA("Sky") or template:IsA("Atmosphere") then
				local copy = template:Clone()
				forestSky:Add(copy)
				copy.Parent = lighting
			end
		end
	end)
	task.spawn(function()
		for _ = 1, 40 do
			if visit ~= visitNumber or not LocalPlayer:GetAttribute("RealmPreview") then return end
			local _, _, root = liveCharacter()
			local landing = LocalPlayer:GetAttribute("RealmLanding")
			if root and landing and (root.Position - landing).Magnitude < 65 then
				local cam = Workspace.CurrentCamera
				if cam and cam.CameraType == Enum.CameraType.Custom then
					local direction = root.CFrame.LookVector
					cam.CFrame = CFrame.lookAt(root.Position + Vector3.yAxis * 4 - direction * 11, root.Position + direction * 15 + Vector3.yAxis * 3)
				end
				tide(root.Position)
				Screens.notice(Util, "REALM II   •   VOIDED FOREST", 3)
				return
			end
			task.wait(0.1)
		end
	end)
end
LocalPlayer:GetAttributeChangedSignal("RealmPreview"):Connect(syncVisit)
syncVisit()

local invitation = { title = "ENTER THE VOIDED FOREST?", text = "Realm II • Return any time.", yes = "ENTER" }
local key = "Corruption"
local gate = Config.Portals[key]
-- A visitor gets one invitation per approach. STAY never sends a trip.
local home = { title = "RETURN TO REALM I?", text = "Your crystals and Dragon Wins stay with you.", yes = "RETURN" }
task.spawn(function()
	local dialog, busy
	local armed = true
	while true do
		task.wait(0.1)
		local inside = LocalPlayer:GetAttribute("RealmPreview") and not LocalPlayer:GetAttribute("RealmReturning")
		local model = inside and Workspace:FindFirstChild("ForestReturnGate")
		local _, _, root = liveCharacter()
		local delta = if model and root then root.Position - model:GetPivot().Position else nil
		if not delta or delta.Magnitude > 12 then
			if dialog then
				dialog.close()
				dialog = nil
			end
			armed = true
		elseif armed and not busy and delta.Magnitude <= 9 then
			armed = false
			local frame = Util.portalFrame(model)
			dialog = Confirm.open(Util, frame, Config.Looks[gate.Look], home, function(yes)
				if not yes then
					if LocalPlayer:GetAttribute("RealmPreview") then
						Confirm.stepBack(frame, 14)
					end
					return
				end
				busy = true
				local ok, response = pcall(function()
					return Request:InvokeServer("return")
				end)
				busy = false
				if not ok or not response or not response.ok then
					Screens.notice(Util, "Step away and approach the portal again.", 3)
				end
			end)
		end
	end
end)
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
				elseif LocalPlayer:GetAttribute("TutorialStep") ~= 0 then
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
