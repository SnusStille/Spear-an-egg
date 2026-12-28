local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local LiveEventConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LiveEventConfig"))
local AstralHost = workspace:WaitForChild("Map"):WaitForChild("Lobby"):WaitForChild("AstralHost", 60)
if not AstralHost then return end
local Host = AstralHost:WaitForChild("Host")
local SignBoard = Host:WaitForChild("Sign"):WaitForChild("SignBoard")
local Bg = SignBoard:WaitForChild("Face"):WaitForChild("Bg")
local Title, Status, Time, Luck = Bg.Title, Bg.Status, Bg.Time, Bg.Luck
local Shine = Bg:FindFirstChild("Shine")
local uiGradient = Shine and Shine:FindFirstChildOfClass("UIGradient")
local AstralAura = Host:FindFirstChild("AstralAura", true)
local v = if AstralAura then { AstralAura:FindFirstChild("Energy"), AstralAura:FindFirstChild("Sparks") } else {}
local auraLight = AstralAura and AstralAura:FindFirstChild("AuraLight")
local Stroke = Bg.Ring.Stroke
local Grad = Bg.Grad
local Glow = SignBoard:FindFirstChild("Glow")
local motes = AstralHost:FindFirstChild("Crystals") and AstralHost.Crystals:FindFirstChild("Motes")
local particleEmitter = motes and motes:FindFirstChildOfClass("ParticleEmitter")
local fromRGB = Color3.fromRGB

local function joint(childName): Instance?
	return Host:FindFirstChild(childName, true)
end
local v2 = {
	waist = joint("Waist"), neck = joint("Neck"), lsh = joint("LeftShoulder"), rsh = joint("RightShoulder"), rel = joint("RightElbow"), rwr = joint("RightWrist"),
	lk = joint("LeftKnee"), rk = joint("RightKnee"), lan = joint("LeftAnkle"), ran = joint("RightAnkle"),
}
local result
local function readState()
	local liveEventState = ReplicatedStorage:GetAttribute("LiveEventState")
	local success, result2 = pcall(function()
		return if type(liveEventState) == "string" then HttpService:JSONDecode(liveEventState) else nil
	end)
	result = if success then result2 else nil
end
ReplicatedStorage:GetAttributeChangedSignal("LiveEventState"):Connect(readState)
readState()

local function mmss(seconds): string
	seconds = math.max(0, math.floor(seconds))
	return ("%02d:%02d"):format(seconds // 60, seconds % 60)
end
local function hms(seconds)
	seconds = math.max(0, math.floor(seconds))
	if seconds < 3600 then return mmss(seconds) end
	return ("%d:%02d:%02d"):format(seconds // 3600, seconds // 60 % 60, seconds % 60)
end

local function promo(now: number)
	local eventPrep = ReplicatedStorage:GetAttribute("EventPrep") or ReplicatedStorage:GetAttribute("AdminEvent")
	if eventPrep and eventPrep ~= "" and eventPrep ~= false then return nil, false, nil end
	if not LiveEventConfig.PromoAt then return nil, false, nil end
	return LiveEventConfig.PromoAt(now)
end
local flag = false
local children = {}
for _, childName in ipairs({ "FlakeL", "FlakeR", "FrostTL", "FrostTR", "FrostBL", "FrostBR" }) do
	local child = Bg:FindFirstChild(childName)
	if child then table.insert(children, child) end
end
local function setWinter(visible: boolean)
	for _, child in ipairs(children) do
		child.Visible = visible
	end
end
local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(176, 120, 255)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(116, 58, 222)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(64, 26, 150)),
})
local active
local lastTime = -1_000_000_000
local function near(maxDistance)
	local currentCamera = workspace.CurrentCamera
	return currentCamera and (currentCamera.CFrame.Position - SignBoard.Position).Magnitude < maxDistance
end

task.spawn(function()
	while AstralHost.Parent do
		local now = workspace:GetServerTimeNow()
		local liveEventEnabled = ReplicatedStorage:GetAttribute("LiveEventEnabled") == true
		local snowAt
		if liveEventEnabled and LiveEventConfig.SnowAt then
			snowAt = LiveEventConfig.SnowAt(result or {}, now)
		else
			snowAt = { active = false, reason = "off", enabled = false }
		end
		if active ~= nil and snowAt.active and not active then lastTime = os.clock() end
		active = snowAt.active
		local seconds, v3, key = promo(now)
		if (seconds ~= nil) ~= flag then
			flag = seconds ~= nil
			setWinter(not flag)
		end
		if seconds and near(260) then
			local sign = LiveEventConfig.PromoCountdown and LiveEventConfig.PromoCountdown.Sign or {}
			Title.Text = sign.Title or "CELESTIAL RAID"
			Grad.Color = colorSequence
			Status.TextColor3 = Color3.fromRGB(232, 214, 255)
			Luck.Text = sign.Tag or "Live Admin Event"
			Luck.TextColor3 = Color3.fromRGB(255, 214, 90)
			if v3 then
				Status.Text = "STARTING SOON"
				Time.Text = "00:00"
			else
				Status.Text = type(sign.Status) == "table" and key and sign.Status[key] or "NEXT EVENT IN"
				Time.Text = hms(seconds)
			end
		elseif near(260) then
			Title.Text = "BLIZZARD"
			if snowAt.active then
				Status.Text = "EVENT ACTIVE"
				Status.TextColor3 = fromRGB(150, 255, 200)
				Time.Text = mmss(snowAt.left or 0)
				Luck.Text = "x2 SERVER LUCK"
				Luck.TextColor3 = fromRGB(140, 255, 110)
				Grad.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, fromRGB(96, 186, 255)),
					ColorSequenceKeypoint.new(0.55, fromRGB(44, 120, 222)),
					ColorSequenceKeypoint.new(1, fromRGB(24, 72, 166)),
				})
			else
				Grad.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, fromRGB(74, 160, 240)),
					ColorSequenceKeypoint.new(0.55, fromRGB(36, 102, 204)),
					ColorSequenceKeypoint.new(1, fromRGB(20, 62, 150)),
				})
				Status.TextColor3 = fromRGB(196, 240, 255)
				Luck.Text = "x2 Luck During Event"
				Luck.TextColor3 = fromRGB(196, 240, 255)
				if snowAt.reason == "manual" then
					Status.Text = "PAUSED FOR ADMIN EVENT"
					Time.Text = mmss(snowAt.left or 0)
				elseif snowAt.left and snowAt.reason == "cooldown" then
					Status.Text = "NEXT EVENT IN"
					Time.Text = mmss(snowAt.left)
				else
					Status.Text = "COMING SOON"
					Time.Text = "--:--"
				end
			end
		end
		if particleEmitter then particleEmitter.Rate = if snowAt.active then 5 else 1.5 end
		if Shine then Shine.Visible = snowAt.active end
		for _, v4 in v do
			if v4 then v4.Enabled = snowAt.active end
		end
		if auraLight then auraLight.Brightness = if snowAt.active then 0.9 else 0 end
		task.wait(1 - workspace:GetServerTimeNow() % 1 + 0.02)
	end
end)

local LocalPlayer = game:GetService("Players").LocalPlayer
local random = Random.new()
local transforms = {}
local rad, sin = math.rad, math.sin
local function sm(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - value * 2)
end
local function env(elapsed: number, p: number, p2: number, p3: number)
	return sm(elapsed / p2) * sm((p - elapsed) / p3)
end
local dict = { wave = 3, kick = 2.8, bounce = 2.4, read = 3.2, shiver = 2, cheer = 2.8, hum = 4 }
local kind = ""
local lastTime2 = 0
local endTime = os.clock() + 3
local flag2 = false
local lastTime3 = 0
local function start(p: string)
	local now = os.clock()
	kind = p
	lastTime2 = now
end
local sum = 0
local sum2 = 0
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < (if near(70) then 0 else 1 / 30) then
		return
	end
	dt = math.min(elapsed, 0.1)
	elapsed = 0
	if not near(140) then
		return
	end
	local now = os.clock()
	local alpha = if active then sin(now * 3) * 0.5 + 0.5 else 0
	if flag then
		Stroke.Color = fromRGB(206, 160, 255)
	elseif active then
		Stroke.Color = fromRGB(140, 234, 255):Lerp(fromRGB(255, 255, 255), alpha)
	else
		Stroke.Color = fromRGB(140, 234, 255)
	end
	Stroke.Transparency = if active then 0 else 0.1
	if active and uiGradient then uiGradient.Offset = Vector2.new(now % 4 / 4 * 2.4 - 1.2, 0) end
	if Glow then
		Glow.Brightness = if active then alpha * 0.6 + 1 else 0.6
		if active then
			Glow.Color = fromRGB(160, 215, 255):Lerp(fromRGB(235, 248, 255), alpha)
		else
			Glow.Color = fromRGB(160, 215, 255)
		end
	end

	local _upperTorso = Host:FindFirstChild("UpperTorso")
	local head = Host.Head
	local character = LocalPlayer.Character
	local characterHead = character and character:FindFirstChild("Head")
	local v = sin(now * 0.35) * 22 + sin(now * 0.9) * 4
	local v3 = sin(now * 0.7) * 3
	local flag3 = false
	if characterHead then
		local offset = characterHead.Position - head.Position
		local localVector = Host.HumanoidRootPart.CFrame:VectorToObjectSpace(offset)
		local value = math.deg(math.atan2(-localVector.X, -localVector.Z))
		if offset.Magnitude < 60 and math.abs(value) < 100 then
			flag3 = offset.Magnitude < 45
			v = math.clamp(value, -58, 58) + sin(now * 0.6) * 3
			v3 = math.clamp(
				math.deg(math.atan2(localVector.Y, Vector2.new(localVector.X, localVector.Z).Magnitude)),
				-34,
				24
			)
		end
	end
	if flag3 then
		lastTime3 = now
	elseif now - lastTime3 > 20 then
		flag2 = false
	end

	if lastTime > lastTime2 and now - lastTime < 0.5 and kind ~= "cheer" then
		start("cheer")
	end

	if kind ~= "" and now - lastTime2 > dict[kind] then
		kind, endTime = "", now + random:NextNumber(2.2, 5)
	end
	if kind == "" then
		if dict[AstralHost:GetAttribute("Act")] then
			start(AstralHost:GetAttribute("Act"))
		elseif flag3 and not flag2 then
			flag2 = true
			start("wave")
		elseif endTime < now then
			local v4

			if active then
				v4 = { "shiver", "bounce", "shiver", "kick", "wave" }
			else
				v4 = { "kick", "bounce", "read", "hum", "kick", flag3 and "wave" or "hum" }
			end
			start(v4[random:NextInteger(1, #v4)])
		end
	end
	local elapsed2 = now - lastTime2
	local v4 = sin(now * 1.6) * 1.6
	local v5 = sin(now * 0.9) * 2.4
	local v6 = sin(now * 0.55) * 3
	local degrees = sin(now * 1.6 - 0.6) * 1.5
	local degrees2 = sin(now * 0.9 - 0.7) * 1.8
	local degrees3 = sin(now * 1.6 + 0.5) * 1.5
	local degrees4 = 0
	local degrees5 = 0
	local degrees6 = 0
	local angle = now * 2.3
	local degrees7 = sin(angle) * 9 + 9
	local degrees8 = sin(angle + math.pi) * 9 + 9
	local v7 = 9
	if kind == "wave" then
		local result = env(elapsed2, 3, 0.45, 0.5)
		degrees3 += result * 118
		degrees4 = result * 16
		degrees5 = (sin(elapsed2 * 11) * 24 + 34) * result
		degrees6 = sin(elapsed2 * 11 - 0.7) * 14 * result
		v5 -= result * 5
		v6 += result * 9
		v7 = 14
	elseif kind == "kick" then
		local result = env(elapsed2, 2.8, 0.5, 0.6)
		degrees7 += result * 34 * math.max(0, (sin(elapsed2 * 5.2)))
		degrees8 += result * 34 * math.max(0, (sin(elapsed2 * 5.2 + math.pi)))
		v4 += result * 4
		v5 += result * 4 * sin(elapsed2 * 5.2)
		v3 -= result * 12
	elseif kind == "bounce" then
		local result = env(elapsed2, 2.4, 0.3, 0.5)
		degrees += result * (math.abs(sin(elapsed2 * 5.6)) * 11 + 14)
		v4 += result * 3 * math.abs(sin(elapsed2 * 5.6))
		v += result * 26
	elseif kind == "read" then
		local result = env(elapsed2, 3.2, 0.6, 0.6)
		v = v * (1 - result) + result * 46
		v3 = v3 * (1 - result) + result * 30
		v6 -= result * 8
		v4 += result * 3
		degrees -= result * 5
	elseif kind == "hum" then
		local result = env(elapsed2, 4, 0.6, 0.8)
		v6 += result * 11 * sin(elapsed2 * 3.1)
		v5 += result * 4 * sin(elapsed2 * 3.1 - 0.4)
		degrees2 += result * 4 * sin(elapsed2 * 3.1 - 0.9)
	elseif kind == "shiver" then
		local result = env(elapsed2, 2, 0.2, 0.4)
		v5 += result * 1.6 * sin(elapsed2 * 46)
		v6 += result * 2.4 * sin(elapsed2 * 46 + 1)
		v4 -= result * 7
		v3 -= result * 10
		degrees3 += result * 26
		degrees5 += result * 40
		v7 = 30
	elseif kind == "cheer" then
		local result = env(elapsed2, 2.8, 0.35, 0.6)
		degrees += result * (math.abs(sin(elapsed2 * 4.6)) * 12 + 46)
		degrees3 += result * (sin(elapsed2 * 9) * 14 + 120)
		degrees4 += result * 14
		degrees5 += result * 20
		v4 += result * 5
		v3 = v3 * (1 - result) + result * 16
		degrees7 += result * 26 * math.max(0, (sin(elapsed2 * 9)))
		degrees8 += result * 26 * math.max(0, (sin(elapsed2 * 9 + math.pi)))
		v7 = 14
	end
	sum += (v - sum) * (1 - math.exp(-dt * 4))
	sum2 += (v3 - sum2) * (1 - math.exp(-dt * 5))
	local alpha2 = 1 - math.exp(-dt * v7)
	local function set(value, degrees: number, degrees9: number, degrees10: number)
		if not value then return end
		local transform = (transforms[value] or CFrame.identity):Lerp(
			CFrame.Angles(rad(degrees), rad(degrees9), (rad(degrees10))),
			alpha2
		)
		transforms[value] = transform
		value.Transform = transform
	end
	set(v2.waist, v4, sum * 0.16, v5)
	set(v2.neck, sum2 - v4 * 0.5, sum * 0.84, v6)
	local lsh = v2.lsh
	if lsh then
		local transform = (transforms[lsh] or CFrame.identity):Lerp(
			CFrame.Angles(rad(degrees), 0, (rad(degrees2))),
			alpha2
		)
		transforms[lsh] = transform
		lsh.Transform = transform
	end

	local rsh = v2.rsh
	if rsh then
		local transform = (transforms[rsh] or CFrame.identity):Lerp(
			CFrame.Angles(rad(degrees3), 0, (rad(degrees4))),
			alpha2
		)
		transforms[rsh] = transform
		rsh.Transform = transform
	end

	local rel = v2.rel
	if rel then
		local transform = (transforms[rel] or CFrame.identity):Lerp(CFrame.Angles(rad(degrees5), 0, 0), alpha2)
		transforms[rel] = transform
		rel.Transform = transform
	end

	local rwr = v2.rwr
	if rwr then
		local transform = (transforms[rwr] or CFrame.identity):Lerp(CFrame.Angles(rad(degrees6), 0, 0), alpha2)
		transforms[rwr] = transform
		rwr.Transform = transform
	end

	local lk = v2.lk
	if lk then
		local transform = (transforms[lk] or CFrame.identity):Lerp(CFrame.Angles(rad(degrees7), 0, 0), alpha2)
		transforms[lk] = transform
		lk.Transform = transform
	end

	local rk = v2.rk
	if rk then
		local transform = (transforms[rk] or CFrame.identity):Lerp(CFrame.Angles(rad(degrees8), 0, 0), alpha2)
		transforms[rk] = transform
		rk.Transform = transform
	end

	local lan = v2.lan
	local degrees9 = sin(angle - 0.8) * 8

	if lan then
		local transform = (transforms[lan] or CFrame.identity):Lerp(CFrame.Angles(rad(degrees9), 0, 0), alpha2)
		transforms[lan] = transform
		lan.Transform = transform
	end

	local ran = v2.ran
	local degrees10 = sin(angle + math.pi - 0.8) * 8

	if not ran then return end
	local transform = (transforms[ran] or CFrame.identity):Lerp(CFrame.Angles(rad(degrees10), 0, 0), alpha2)
	transforms[ran] = transform
	ran.Transform = transform
end)