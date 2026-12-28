local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local DimensionCrossing = ReplicatedStorage:WaitForChild("DimensionCrossing")
local Config = require(DimensionCrossing:WaitForChild("Config"))
local Util = require(script:WaitForChild("Util"))
local Poses = require(script:WaitForChild("Poses"))
local VoidScene = require(script:WaitForChild("VoidScene"))
local Departure = require(script:WaitForChild("Departure"))
local Arrival = require(script:WaitForChild("Arrival"))
local Screens = require(script:WaitForChild("Screens"))
local Confirm = require(script:WaitForChild("Confirm"))

local Remotes = DimensionCrossing:WaitForChild("Remotes", 60)
if not Remotes then return end
local Request = Remotes:WaitForChild("Request")
local Commit = Remotes:WaitForChild("Commit")
local Cancel = Remotes:WaitForChild("Cancel")
local ArrivalDone = Remotes:WaitForChild("ArrivalDone")
local Preview = Remotes:WaitForChild("Preview")

local here = DimensionCrossing:GetAttribute("Here") or "DimensionI"
local isStudio = RunService:IsStudio()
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
local function waitPortal(model, duration)
	local startTime = os.clock()
	local portal = findPortal(model)

	while not portal and os.clock() - startTime < duration do
		task.wait(0.2)
		portal = findPortal(model)
	end
	return portal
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
		text2 = "Reach World 16, Shattered Reality, to enter."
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
local function gated(foundKey): boolean
	if
		foundKey ~= "Corruption"
		or DimensionCrossing:GetAttribute("Gate") ~= true
		or LocalPlayer:GetAttribute("CrossingTester")
	then
		return false
	end
	return not ("," .. tostring(LocalPlayer:GetAttribute("UnlockedWorlds") or "") .. ","):find(
		",ShatteredReality,",
		1,
		true
	)
end

local function depart(foundKey)
	if debounce then return end
	local portal = Config.Portals[foundKey]
	local portal2 = portal and findPortal(portal.Model)
	local character, v = liveCharacter()
	if not portal2 or not character then return end
	debounce = true
	local result
	local success = pcall(function() result = Request:InvokeServer(foundKey) end)
	if not success or type(result) ~= "table" or not result.ok then
		debounce = false
		if type(result) == "table" and result.reason ~= "too fast" and result.reason ~= "already travelling" then
			tell(result.reason)
		end
		return
	end
	local mode = result.mode
	if reducedMotion() then
		mode = "reduced"
	end
	local maid = Util.Maid.new()
	local loading
	local text
	local done = false
	local done2 = false
	local success2 = false
	local result2, crossingFailed
	pcall(function()
		TeleportService:SetTeleportSetting("TripStart", DateTime.now().UnixTimestampMillis)
	end)
	local success3, result3 = pcall(function()
		local aborted = watchLife(maid, character, v)
		local fontFrom = Screens.fontFrom(portal2)
		loading = Screens.loading(Util, Config, fontFrom)
		local function ask()
			if done or aborted() then return end
			done = true
			pcall(function() TeleportService:SetTeleportGui(loading.picture()) end)
			crossingFailed = LocalPlayer:GetAttribute("CrossingFailed")
			task.spawn(function()
				success2 = pcall(function() result2 = Commit:InvokeServer(result.ticket) end)
				done2 = true
			end)
		end
		Util.lockPlayer(maid)
		local cover = Util.cover(maid)
		local sounds = Util.sounds(maid, Config.Sounds)
		local skip = if mode == "first" then Screens.skip(Util, maid) else { fired = false }
		local v2 = {
			U = Util, P = Poses, Void = VoidScene, Config = Config, maid = maid, frame = Util.portalFrame(portal2), look = Config.Looks[portal.Look],
			mode = mode, low = lowGraphics(),
			character = character, cover = cover, sounds = sounds, skip = skip, aborted = aborted, kit = DimensionCrossing:FindFirstChild("VoidKit"),
			camSide = portal.CamSide, ask = ask,
		}
		maid:Add(function()
			if v2.releaseMusic then v2.releaseMusic(1.5) end
		end)
		local result3 = Departure.play(v2)
		if result3 == "aborted" and not done then
			Cancel:FireServer(result.ticket)
		else
			loading.show(0.3)
			local sound = sounds.play("LoadLoop", 0, { loop = true })
			if sound then
				TweenService:Create(sound, TweenInfo.new(0.8), { Volume = 0.35 }):Play()
			end
			ask()
			if not done then
				Cancel:FireServer(result.ticket)
			else
				while not done2 do
					task.wait()
				end
				if success2 and type(result2) == "table" and result2.ok and result2.result == "teleporting" then
					local startTime = os.clock()

					while
						os.clock() - startTime < 75
						and not aborted()
						and LocalPlayer:GetAttribute("CrossingFailed") == crossingFailed
					do
						task.wait(0.25)
					end
					text = "The crossing did not complete. Step through again."
				elseif success2 and type(result2) == "table" and result2.ok then
					task.wait(Config.Preview.CardHold)
					text = "Preview: travel is simulated in Studio. No teleport, nothing saved."
				else
					text = "The way is closed right now. Step through again in a moment."
				end
			end
		end
	end)
	if not success3 then warn("[Crossing] departure error: " .. tostring(result3)) end
	maid:Clean()
	if loading then loading.hide(0.6) end
	if text then Screens.notice(Util, text, 4) end
	debounce = false
end

local function arrive(mode)
	if debounce then return end
	local entry = Config.Arrival[here]
	if not entry then
		ArrivalDone:FireServer()
		return
	end
	debounce = true
	flag = false
	local previousMode = mode
	local v = { script = DateTime.now().UnixTimestampMillis }
	if reducedMotion() then
		mode = "reduced"
	end
	local maid = Util.Maid.new()
	local flag2 = false
	local success, result = pcall(function()
		local release = Util.musicHold(0.05)
		maid:Add(function() release(1.5) end)
		local font = Font.fromEnum(Enum.Font.FredokaOne)
		local loading = Screens.loading(Util, Config, font, LocalPlayer.PlayerGui:FindFirstChild("CrossingArrivalCard"))
		loading.show(0)
		local cover = Util.cover(maid)
		cover.set(1, Color3.fromRGB(8, 6, 18))
		maid:Add(loading)
		Util.lockPlayer(maid)
		local sounds = Util.sounds(maid, Config.Sounds)
		local sound = sounds.play("LoadLoop", 0.35, { loop = true })
		preload()

		if not game:IsLoaded() then game.Loaded:Wait() end

		local startTime = os.clock()
		while
			previousMode == "first"
			and here == "Corruption"
			and not LocalPlayer:GetAttribute("EncounterFirst")
			and os.clock() - startTime < 0.6
		do
			task.wait()
		end
		if LocalPlayer:GetAttribute("EncounterFirst") then
			local kind, lastEncounterPulse
			local lastTime = os.clock()
			while not kind do
				kind = LocalPlayer:GetAttribute("EncounterReady")
				if not kind and not LocalPlayer:GetAttribute("EncounterFirst") then
					kind = "later"
				end
				local encounterPulse = LocalPlayer:GetAttribute("EncounterPulse")
				if encounterPulse ~= lastEncounterPulse then
					lastEncounterPulse = encounterPulse
					lastTime = os.clock()
				elseif os.clock() - lastTime > 45 then
					kind = kind or "later"
					warn("[Crossing] the first-visit scene stopped answering")
				end
				if not kind then task.wait() end
			end
			if kind == "go" or kind == "again" then
				flag2 = true
				loading.kept = true
				return
			end
			mode = "quick"
		elseif here == "Corruption" and mode == "first" then
			mode = "quick"
		end
		local portal = waitPortal(entry.Model, 20)
		local startTime2 = os.clock()
		while
			(not LocalPlayer:GetAttribute("CrossingPlaced") or not liveCharacter())
			and os.clock() - startTime2 < 12
		do
			task.wait()
		end
		v.placed = DateTime.now().UnixTimestampMillis
		local character, v2 = liveCharacter()
		if not portal or not character then return end

		local done = false
		task.spawn(function()
			local sound = Instance.new("Sound")
			sound.SoundId = Config.Sounds.Arrival
			pcall(function() ContentProvider:PreloadAsync({ sound }) end)
			done = true
		end)
		local startTime3 = os.clock()
		while mode == "first" and not done and os.clock() - startTime3 < 4 do
			task.wait(0.05)
		end
		task.wait(if mode == "first" then 0.35 else 0.1)
		local aborted = watchLife(maid, character, v2)
		local look = Config.Looks[entry.Look]
		local fontFrom = Screens.fontFrom(portal)
		local title = if mode == "first" and entry.Title then Screens.title(Util, maid, entry.Title, fontFrom) else nil
		local skip = if mode == "first" then Screens.skip(Util, maid) else { fired = false }
		cover.set(1, look.pale)
		loading.hide(0.35)
		if sound then TweenService:Create(sound, TweenInfo.new(2.6), { Volume = 0 }):Play() end
		Arrival.play({
			U = Util, P = Poses, Config = Config, maid = maid, frame = Util.portalFrame(portal), look = look, mode = mode, low = lowGraphics(),
			character = character,
			cover = cover, sounds = sounds, skip = skip, aborted = aborted, title = title, riftDir = entry.RiftDir, release = release,
		})
	end)
	if not success then warn("[Crossing] arrival error: " .. tostring(result)) end
	maid:Clean()
	if flag2 then LocalPlayer:SetAttribute("EncounterOwns", os.clock()) end
	v.done = DateTime.now().UnixTimestampMillis
	pcall(function()
		local place = Config.Places[game.GameId]
		if not place or not place.Test then return end
		local tripStart = tonumber(TeleportService:GetTeleportSetting("TripStart"))
		if not tripStart then return end
		local function at(p): string
			return if p then string.format("%.1f", (p - tripStart) / 1000) else "-"
		end
		local message = "[Trip] seconds after YES: first picture " .. at(LocalPlayer:GetAttribute("TripFirst"))
			.. ", game loaded " .. at(v.script) .. ", standing there " .. at(v.placed) .. ", playing " .. at(v.done)
			.. " | save waited " .. tostring(LocalPlayer:GetAttribute("CrossingDataWait")) .. " | card "
			.. tostring(LocalPlayer:GetAttribute("CrossingCard")) .. " | " .. tostring(previousMode)
		LocalPlayer:SetAttribute("TripReport", message)
		print(message)
	end)
	ArrivalDone:FireServer()
	debounce = false
end

local function checkArrival()
	local crossingArrival = LocalPlayer:GetAttribute("CrossingArrival")
	if crossingArrival == "first" or crossingArrival == "quick" then
		task.spawn(arrive, crossingArrival)
	end
end
LocalPlayer:GetAttributeChangedSignal("CrossingArrival"):Connect(checkArrival)
checkArrival()

local function backAgain()
	if LocalPlayer:GetAttribute("RejoinTrip") ~= true or debounce then return end
	debounce = true
	local loading = Screens.loading(Util, Config, Font.fromEnum(Enum.Font.FredokaOne))
	pcall(function() loading.gui:FindFirstChild("Caption", true).Text = "BACK TO REALM II" end)
	loading.show(0.25)
	pcall(function() TeleportService:SetTeleportGui(loading.picture()) end)
	local startTime = os.clock()
	while LocalPlayer:GetAttribute("RejoinTrip") == true and os.clock() - startTime < 28 do
		task.wait(0.2)
	end
	loading.hide(0.5)
	debounce = false
end
LocalPlayer:GetAttributeChangedSignal("RejoinTrip"):Connect(backAgain)
task.spawn(backAgain)

local foundKey
for k, portal in pairs(Config.Portals) do
	if portal.From == here then foundKey = k end
end
if foundKey then
	task.spawn(function()
		local portal = Config.Portals[foundKey]
		local result
		while true do
			task.wait(0.1)
			local v = DimensionCrossing:GetAttribute("TravelOpen")
				and not debounce
				and not LocalPlayer:GetAttribute("InEncounter")
			if result and (result.gone or not v) then
				result.close()
				result = nil
			end
			if v then
				local portal2 = findPortal(portal.Model)
				local character, _, v2 = liveCharacter()
				if portal2 and character then
					local portalFrame = Util.portalFrame(portal2)
					local v3, v4 = portalFrame.fs(v2.Position)
					local flag2 = math.abs(v2.Position.Y - portalFrame.P.Y) < 9
					if v3 < 90 and math.abs(v4) < 90 then
						preload()
					end

					local v5 = flag2
						and v3 > 0.5
						and v3 < Config.Trigger.Depth
						and math.abs(v4) < Config.Trigger.HalfWidth
					if not v5 and (v3 > Config.Trigger.Depth + 1.5 or math.abs(v4) > Config.Trigger.HalfWidth + 3) then
						flag = true
					end
					local flag3 = (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) ~= 0
						and not LocalPlayer:GetAttribute("CrossingTester")
					if v5 and flag and not result and (flag3 or gated(foundKey)) then
						flag = false
						tell(flag3 and "finish the tutorial first" or "last world")
					elseif v5 and flag and not result and not flag3 then
						flag = false
						if portal.Ask then
							result = Confirm.open(
								Util,
								portalFrame,
								Config.Looks[portal.Look],
								portal.Ask,
								function(flag)
									if flag then
										depart(foundKey)
									else
										Confirm.stepBack(portalFrame, Config.Trigger.Depth + 4)
									end
								end
							)
						else
							depart(foundKey)
						end
					end
				end
			end
		end
	end)
end

if isStudio then
	local function tri(p)
		return p == nil and "auto" or p and "on" or "off"
	end
	local function cycle(p): boolean?
		return if p == nil then true elseif p then false else nil
	end
	local function previewDepart(flag2)
		if debounce or not foundKey then return end
		flag = false
		Preview:FireServer("reset")
		if not flag2 then Preview:FireServer("visited", foundKey) end
		Preview:FireServer("place", foundKey)
		task.wait(0.6)
		depart(foundKey)
	end
	local functions = {
		first = function()
			previewDepart(true)
		end,
		quick = function() previewDepart(false) end,
		arrive_first = function()
			if not debounce then Preview:FireServer("arrive", "first") end
		end,
		arrive_quick = function()
			if not debounce then Preview:FireServer("arrive", "quick") end
		end,
	}
	local list = {}
	if foundKey == "Corruption" then
		table.insert(list, {
			label = function(): string return "First journey (full sequence)" end,
			run = functions.first,
		})
		table.insert(list, { label = function(): string return "Repeat journey (short)" end, run = functions.quick })
	elseif foundKey then
		table.insert(list, { label = function(): string return "Return trip (short)" end, run = functions.quick })
	end
	if Config.Arrival[here] and Config.Arrival[here].Title then
		table.insert(list, {
			label = function(): string return "First arrival (full reveal)" end,
			run = functions.arrive_first,
		})
	end
	if Config.Arrival[here] then
		table.insert(list, { label = function(): string return "Arrival (short)" end, run = functions.arrive_quick })
	end
	table.insert(list, {
		keep = true,
		label = function()
			return "Reduced motion: " .. tri(state.reduced)
		end,
		run = function()
			state.reduced = cycle(state.reduced)
		end,
	})
	table.insert(list, {
		keep = true,
		label = function()
			return "Low graphics: " .. tri(state.low)
		end,
		run = function()
			state.low = cycle(state.low)
		end,
	})
	Screens.previewPanel(Util, list)

	LocalPlayer:GetAttributeChangedSignal("CrossingPreview"):Connect(function()
		local crossingPreview = LocalPlayer:GetAttribute("CrossingPreview")
		if crossingPreview == nil then return end
		LocalPlayer:SetAttribute("CrossingPreview", nil)
		if crossingPreview == "low_on" then
			state.low = true
		elseif crossingPreview == "low_off" then
			state.low = nil
		elseif crossingPreview == "reduced_on" then
			state.reduced = true
		elseif crossingPreview == "reduced_off" then
			state.reduced = nil
		elseif functions[crossingPreview] then
			task.spawn(functions[crossingPreview])
		end
	end)
end