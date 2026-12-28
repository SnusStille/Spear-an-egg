local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Debris = game:GetService("Debris")
local ContentProvider = game:GetService("ContentProvider")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local AdminEventConfig = require(Shared:WaitForChild("AdminEventConfig"))
local UIKit = require(Shared:WaitForChild("UIKit"))
local SpearVFXKit = require(Shared:WaitForChild("SpearVFXKit"))
local Rig = require(script.Parent:WaitForChild("Rig"))
local RaidArena = require(script.Parent:WaitForChild("RaidArena"))
local CineHud = require(script.Parent.Parent:WaitForChild("ThrowModules"):WaitForChild("CineHud"))
CineHud.KEEP.AdminRaidGui = true
local success, result = pcall(function() return require(Shared:WaitForChild("SpearHandlingBridge")) end)

local Raid = AdminEventConfig.Raid

local rad = math.rad
local ns, cs = SpearVFXKit.ns, SpearVFXKit.cs
local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local function outCubic(p)
	p = clamp01(p) - 1
	return p * p * p + 1
end
local function inPow(p, p2)
	p = clamp01(p)

	return p ^ p2
end
local function lerp(a, b, t)
	return a + (b - a) * t
end

local color = Color3.fromRGB(255, 244, 214)
local color2 = Color3.fromRGB(255, 206, 110)
local color3 = Color3.fromRGB(238, 234, 248)
local INK = UIKit.INK

local childNames = { "TrainV2_Impact", "TrainHit", "TrainThud", "EggCrack1", "EggCrack2", "EggCrack3", "CineRumble" }
local lastContactNames = { "TrainV2_Impact", "TrainHit", "TrainV2_Impact", "TrainThud" }
local list = { "EggCrack1", "EggCrack2", "EggCrack3" }

local Raid2 = {}
Raid2.__index = Raid2

local byStep = {
	[1] = { windT = 0.09, loadT = 0.14, hitT = 0.21, holdT = 0.245, recT = 0.33, endT = 0.5 },
	[2] = { windT = 0.1, loadT = 0.15, hitT = 0.22, holdT = 0.255, recT = 0.345, endT = 0.52 },
	[3] = { windT = 0.11, loadT = 0.17, hitT = 0.24, holdT = 0.285, recT = 0.38, endT = 0.56 },
}

local data = {
	g = Vector3.new(0.95, 1.85, 0.15),
	d = Vector3.new(-0.12, -0.12, -1).Unit,
	wX = 0,
	wY = -22,
	wZ = 0,
	lh = Vector3.new(-0.55, 1.15, -1.05),
	drop = 0.2,
	fwd = 0,
	lf = Vector3.new(-0.05, 0, -0.8),
	rf = Vector3.new(0.12, 0, 0.55),
}

local data2 = {
	g = Vector3.new(1, 2.3, 0.1),
	d = Vector3.new(-0.1, 0.35, -1).Unit,
	wX = 2,
	wY = -14,
	wZ = 4,
	lh = Vector3.new(-0.7, 1.3, -0.8),
	drop = 0.05,
	fwd = 0,
	lf = Vector3.new(-0.05, 0, -0.5),
	rf = Vector3.new(0.1, 0, 0.35),
}

local vectors = { Vector3.new(0.72, 1.55, -1.25), Vector3.new(0.62, 1.35, -1.15), Vector3.new(0.42, 1.05, -1.4) }

local function mixPose(data, data3, alpha)
	local lerped = data.d:Lerp(data3.d, alpha)
	return {
		g = data.g:Lerp(data3.g, alpha), d = if lerped.Magnitude > 0.001 then lerped.Unit else data3.d, Lf = lerp(data.Lf, data3.Lf, alpha),
		wX = lerp(data.wX, data3.wX, alpha), wY = lerp(data.wY, data3.wY, alpha), wZ = lerp(data.wZ, data3.wZ, alpha),
		lh = data.lh:Lerp(data3.lh, alpha), drop = lerp(data.drop, data3.drop, alpha), fwd = lerp(data.fwd, data3.fwd, alpha), lf = data.lf:Lerp(data3.lf, alpha),
		rf = data.rf:Lerp(data3.rf, alpha),
		two = lerp(data.two or 0, data3.two or 0, alpha),
	}
end
local function surfaceCF(vector3: Vector3, vector: Vector3): CFrame
	local cross = vector:Cross(Vector3.yAxis)
	if cross.Magnitude < 0.001 then cross = vector:Cross(Vector3.xAxis) end
	cross = cross.Unit
	return CFrame.fromMatrix(vector3, cross, vector, cross:Cross(vector))
end

local function copyPose(p, items)
	local clone = table.clone(p)
	for k, item in pairs(items) do
		clone[k] = item
	end
	return clone
end

local function withG(p, g)
	return copyPose(p, { g = g })
end

local function scaled(data, scale)
	return {
		g = data.g * scale, d = data.d, Lf = data.Lf or 4.4, wX = data.wX, wY = data.wY, wZ = data.wZ, lh = data.lh
			* scale,
		drop = data.drop * scale, fwd = data.fwd * scale,
		lf = data.lf * scale, rf = data.rf * scale,
	}
end

function Raid2.new(session)
	local self = setmetatable({}, Raid2)
	self.session = session
	self.audio = session.audio
	self.fx2 = session.p2 and session.p2.fx2
	self.egg = Workspace:FindFirstChild("AdminEventEgg")
	self.proto = session.proto
	self.folder = Instance.new("Folder")
	self.folder.Name = "AdminRaidFx"
	self.folder.Parent = session.folder
	self.chars = {}
	self.conns = {}
	self.started = false
	self.done = false
	self.hold = false
	self.nextAttack = 0
	self.lastAttack = -10
	self.lastStep = 0
	self.lastOwnHit = -10
	self.pending = {}
	self.stage = 0
	self.cracks = 0
	self.crackEnergy = 0
	self.crackAt = 0
	self.fractures = {}
	self.chips = {}
	self.sndBudget = 0
	self.otherSnd = 0
	self.lastContact = 0
	self.shake = { amp = 0, t0 = 0, dur = 0 }
	self.fovPunch = { amp = 0, t0 = 0 }
	self.hpServer = tonumber(ReplicatedStorage:GetAttribute("AdminRaidHP"))
	self.hpMax = tonumber(ReplicatedStorage:GetAttribute("AdminRaidMax"))
	self.hpLocal = self.hpServer
	self:_eggInfo()
	self:_buildSounds()
	self:_buildPool()
	self:_buildUi()
	self.arena = RaidArena.new(self)
	table.insert(self.conns, RunService.Stepped:Connect(function() self:_pose() end))
	RunService:BindToRenderStep("AdminRaid", Enum.RenderPriority.Camera.Value + 2, function(dt)
		self:_render(dt)
	end)
	local adminRaid = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("AdminRaid", 5)
	self.remote = adminRaid
	if adminRaid then
		table.insert(self.conns, adminRaid.OnClientEvent:Connect(function(kind, list, value)
			if kind == "Hits" then self:_relay(list, value) end
		end))
	end
	table.insert(
		self.conns,
		ReplicatedStorage:GetAttributeChangedSignal("AdminRaidHP"):Connect(function()
			self:_hpChanged()
		end)
	)
	table.insert(
		self.conns,
		ReplicatedStorage:GetAttributeChangedSignal("AdminRaidMax"):Connect(function()
			self:_hpChanged()
		end)
	)
	return self
end

function Raid2:_eggInfo()
	local egg = self.egg
	if not egg then return end
	local cframe, size = egg:GetBoundingBox()
	self.center = cframe.Position
	self.size = size
	local filterDescendantsInstances = {}
	for _, part in ipairs(egg:GetDescendants()) do
		if part:IsA("BasePart") and part.Transparency < 1 then
			table.insert(filterDescendantsInstances, part)
		end
	end
	self.visParams = RaycastParams.new()
	self.visParams.FilterType = Enum.RaycastFilterType.Include
	self.visParams.FilterDescendantsInstances = filterDescendantsInstances
	self.shell = egg:FindFirstChild("Shell", true)
	self.shellParams = RaycastParams.new()
	self.shellParams.FilterType = Enum.RaycastFilterType.Include
	self.shellParams.FilterDescendantsInstances = { self.shell or egg }
	self.params = self.shellParams
end

function Raid2:_buildSounds()
	self.sndT = {}
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local sounds = assets and assets:FindFirstChild("Sounds")
	local soundClones = {}
	for _, childName in ipairs(childNames) do
		local sound = sounds and sounds:FindFirstChild(childName)
		if sound and sound:IsA("Sound") and sound.SoundId ~= "" then
			local soundClone = sound:Clone()
			soundClone.Volume = 0
			soundClone.Parent = self.folder
			self.sndT[childName] = soundClone
			table.insert(soundClones, soundClone)
		end
	end
	task.spawn(function() pcall(function() ContentProvider:PreloadAsync(soundClones) end) end)
	self.sndAnchor = SpearVFXKit.part("AE_RaidSnd", Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, -4000, 0), self.folder)
end

function Raid2:_snd(key: string, worldPosition: Vector3?, volume: number, playbackSpeed: number?, flag: boolean?)
	local instance = self.sndT and self.sndT[key]
	if not instance then return end

	local now = os.clock()
	if now - (self.sndSec or 0) >= 1 then
		self.sndSec = now
		self.sndCount = 0
	end
	if not flag then
		if (self.sndCount or 0) >= 10 then return end
		self.sndCount = (self.sndCount or 0) + 1
	end
	local clone = instance:Clone()
	clone.Volume = volume
	clone.PlaybackSpeed = playbackSpeed or 1
	clone.SoundGroup = self.audio and self.audio.sfxGroup or nil
	local lifetime = math.max(3, (if clone.TimeLength > 0 then clone.TimeLength else 3) / clone.PlaybackSpeed + 0.5)
	if worldPosition then
		local attachment = Instance.new("Attachment")
		attachment.Parent = self.sndAnchor
		attachment.WorldPosition = worldPosition
		clone.RollOffMode = Enum.RollOffMode.InverseTapered
		clone.RollOffMinDistance = 14
		clone.RollOffMaxDistance = 140
		clone.Parent = attachment
		Debris:AddItem(attachment, lifetime)
	else
		clone.Parent = self.audio and self.audio.sfxGroup or self.folder
		Debris:AddItem(clone, lifetime)
	end
	clone:Play()
end

function Raid2:_buildPool()
	local part = SpearVFXKit.part("AE_RaidHost", Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, -4000, 0), self.folder)
	local att = SpearVFXKit.att(part, "A")
	self.att = att
	self.em = {
		flash = SpearVFXKit.emitter(att, {
			Name = "Flash", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color), Size = ns(0, 0.9, 1, 2.1),
			Transparency = ns(0, 0.05, 1, 1), Lifetime = NumberRange.new(0.06, 0.09), Brightness = 2.6, ZOffset = 1,
		}),
		heavy = SpearVFXKit.emitter(att, {
			Name = "HeavyFlash", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color2), Size = ns(0, 2.2, 1, 5),
			Transparency = ns(0, 0.2, 1, 1), Lifetime = NumberRange.new(0.14, 0.2), Brightness = 2.4,
		}),
		streak = SpearVFXKit.emitter(att, {
			Name = "Streaks", Texture = SpearVFXKit.Tex.Streak, Color = ColorSequence.new(Color3.fromRGB(255, 252, 240), color2),
			Size = ns(0, 0.2, 1, 0), Transparency = ns(0, 0, 0.7, 0.25, 1, 1), Lifetime = NumberRange.new(0.09, 0.16), Speed = NumberRange.new(12, 24),
			Spread = 78, Drag = 8, Brightness = 4,
			Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = ns(0, -1.2, 1, -0.4),
		}),
		gold = SpearVFXKit.emitter(att, {
			Name = "Gold", Texture = SpearVFXKit.Tex.Spark, Color = cs(color2), Size = ns(0, 0.2, 1, 0),
			Transparency = ns(0, 0, 0.8, 0.3, 1, 1), Lifetime = NumberRange.new(0.3, 0.5), Speed = NumberRange.new(5, 11),
			Spread = 55,
			Drag = 2,
			Acceleration = Vector3.new(0, -36, 0),
			Brightness = 3,
		}),
		ring = SpearVFXKit.emitter(att, {
			Name = "Ring", Texture = SpearVFXKit.Tex.Ring, Color = cs(Color3.fromRGB(255, 240, 200)), Size = ns(0, 0.5, 1, 3),
			Transparency = ns(0, 0.25, 1, 1), Lifetime = NumberRange.new(0.2, 0.2), Speed = NumberRange.new(0.01, 0.01), Spread = 0, Brightness = 2,
			Orientation = Enum.ParticleOrientation.VelocityPerpendicular, Rotation = NumberRange.new(0, 360),
		}),
		dust = SpearVFXKit.emitter(att, {
			Name = "Dust", Texture = SpearVFXKit.Tex.Smoke, Color = cs(Color3.fromRGB(236, 232, 246)), Size = ns(0, 0.5, 1, 1.8),
			Transparency = ns(0, 0.65, 1, 1), Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(1.5, 4),
			Spread = 40,
			Drag = 3,
			LightEmission = 0,
			LightInfluence = 1,
		}),
		burst = SpearVFXKit.emitter(att, {
			Name = "Release", Texture = SpearVFXKit.Tex.Spark, Color = ColorSequence.new(color, color2), Size = ns(0, 0.4, 1, 0),
			Transparency = ns(0, 0, 0.7, 0.2, 1, 1), Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(10, 26),
			Spread = 70,
			Drag = 2.5,
			Acceleration = Vector3.new(0, -20, 0),
			Brightness = 4,
		}),
	}

	self.light = SpearVFXKit.light(att, color, 9, 0)
	self.lightK = 0
	for i = 1, 40 do
		local part2 = Instance.new("Part")
		part2.Anchored = true
		part2.CanCollide = false
		part2.CanQuery = false
		part2.CanTouch = false
		part2.CastShadow = false
		part2.Material = Enum.Material.SmoothPlastic
		if i % 5 == 0 then
			part2.Color = Color3.fromRGB(226, 196, 120)
		elseif i % 3 == 0 then
			part2.Color = Color3.fromRGB(214, 206, 236)
		else
			part2.Color = color3
		end
		local x = i % 5 * 0.06 + 0.2
		part2.Size = Vector3.new(x, x, x)
		part2.Transparency = 1
		part2.CFrame = CFrame.new(0, -4000, 0)
		part2.Parent = self.folder
		table.insert(self.chips, { part = part2, t0 = -1, life = 0 })
	end
	self.chipNext = 1
end

local function corner(parent, cornerRadius: UDim)
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = cornerRadius
	uiCorner.Parent = parent
	return uiCorner
end

local function inputHint(): string
	local PadKit = require(game:GetService("ReplicatedStorage").Shared.PadKit)
	if PadKit.On() then
		return ("HOLD %s TO STRIKE THE GLOWING SHELL"):format(PadKit.Name(Enum.KeyCode.ButtonR2))
	elseif UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		return "HOLD ATTACK TO STRIKE THE GLOWING SHELL"
	end
	return "HOLD CLICK TO STRIKE THE GLOWING SHELL"
end

function Raid2:_buildUi()
	local adminRaidGui = Instance.new("ScreenGui")
	adminRaidGui.Name = "AdminRaidGui"
	adminRaidGui.ResetOnSpawn = false
	adminRaidGui.IgnoreGuiInset = true
	adminRaidGui.DisplayOrder = 60
	adminRaidGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	adminRaidGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	self.gui = adminRaidGui
	local guiInset = GuiService:GetGuiInset()
	local bossBar = Instance.new("CanvasGroup")
	bossBar.Name = "BossBar"
	bossBar.AnchorPoint = Vector2.new(0.5, 0)
	bossBar.Position = UDim2.new(0.5, 0, 0, guiInset.Y + 8)
	bossBar.Size = UDim2.fromOffset(600, 110)
	bossBar.BackgroundTransparency = 1
	bossBar.GroupTransparency = 1
	bossBar.Parent = adminRaidGui
	self.group = bossBar
	self.groupPos = bossBar.Position
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = bossBar
	local title, v = UIKit.Label(bossBar, "CELESTIAL EGG", 27, {
		Name = "Title", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.new(1, 0, 0, 32),
	})
	v.Thickness = 3.2
	UIKit.grad(title, Color3.fromRGB(255, 248, 186), Color3.fromRGB(255, 186, 62))
	self.title = title
	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.AnchorPoint = Vector2.new(0.5, 0)
	bar.Position = UDim2.new(0.5, 0, 0, 36)
	bar.Size = UDim2.new(1, -24, 0, 30)
	bar.BackgroundColor3 = Color3.fromRGB(26, 18, 42)
	bar.BorderSizePixel = 0
	bar.Parent = bossBar
	corner(bar, UDim.new(0, 6))
	UIKit.ink(bar, 3.2)
	self.bar = bar
	self.barScale = Instance.new("UIScale")
	self.barScale.Parent = bar
	local function layer(name, backgroundColor, zIndex)
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.Size = UDim2.fromScale(1, 1)
		frame.BackgroundColor3 = backgroundColor
		frame.BorderSizePixel = 0
		frame.ZIndex = zIndex
		frame.Parent = bar
		corner(frame, UDim.new(0, 6))
		return frame
	end
	self.trail = layer("Trail", Color3.fromRGB(255, 234, 244), 2)
	self.fill = layer("Fill", Color3.new(1, 1, 1), 3)
	UIKit.grad(self.fill, Color3.fromRGB(238, 132, 255), Color3.fromRGB(146, 44, 214))
	UIKit.studs(self.fill, 16, 0.88, 3)
	local gloss = Instance.new("Frame")
	gloss.Name = "Gloss"
	gloss.Position = UDim2.fromOffset(3, 2)
	gloss.Size = UDim2.new(1, -6, 0.42, 0)
	gloss.BackgroundColor3 = Color3.new(1, 1, 1)
	gloss.BackgroundTransparency = 0.62
	gloss.BorderSizePixel = 0
	gloss.ZIndex = 4
	gloss.Parent = self.fill
	corner(gloss, UDim.new(0, 5))

	local hitEdge = Instance.new("Frame")
	hitEdge.Name = "HitEdge"
	hitEdge.AnchorPoint = Vector2.new(1, 0)
	hitEdge.Position = UDim2.fromScale(1, 0)
	hitEdge.Size = UDim2.new(0, 10, 1, 0)
	hitEdge.BackgroundColor3 = Color3.new(1, 1, 1)
	hitEdge.BackgroundTransparency = 1
	hitEdge.BorderSizePixel = 0
	hitEdge.ZIndex = 5
	hitEdge.Parent = self.fill
	self.hitEdge = hitEdge

	self.marks = {}
	for _, xScale in ipairs(Raid.Stages) do
		local notch = Instance.new("Frame")
		notch.Name = "Notch"
		notch.AnchorPoint = Vector2.new(0.5, 0)
		notch.Position = UDim2.fromScale(xScale, 0)
		notch.Size = UDim2.new(0, 2, 1, 0)
		notch.BackgroundColor3 = INK
		notch.BackgroundTransparency = 0.35
		notch.BorderSizePixel = 0
		notch.ZIndex = 6
		notch.Parent = bar
		local mark = Instance.new("Frame")
		mark.Name = "Mark"
		mark.AnchorPoint = Vector2.new(0.5, 0.5)
		mark.Position = UDim2.new(xScale, 0, 0, -1)
		mark.Size = UDim2.fromOffset(8, 8)
		mark.Rotation = 45
		mark.BackgroundColor3 = Color3.fromRGB(255, 214, 110)
		mark.BorderSizePixel = 0
		mark.ZIndex = 7
		mark.Parent = bar
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color = INK
		uiStroke.Thickness = 1.6
		uiStroke.Parent = mark
		table.insert(self.marks, mark)
	end
	self.hpText = UIKit.Label(bar, "", 20, { Name = "HP", Size = UDim2.fromScale(1, 1), ZIndex = 8 })
	local uiStroke = self.hpText:FindFirstChildOfClass("UIStroke")
	if uiStroke then uiStroke.Thickness = 2.4 end
	self.hint = UIKit.Label(bossBar, "", 19, {
		Name = "Hint", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 74), Size = UDim2.new(1, 0, 0, 24),
		TextColor3 = Color3.fromRGB(255, 252, 240),
	})
	local hintUiStroke = self.hint:FindFirstChildOfClass("UIStroke")
	if hintUiStroke then
		hintUiStroke.Thickness = 1.4
		hintUiStroke.Transparency = 0.1
	end

	local callout, calloutStroke = UIKit.Label(bossBar, "", 22, {
		Name = "Callout",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 74),
		Size = UDim2.new(1, 0, 0, 26),
	})
	calloutStroke.Thickness = 2.6
	UIKit.grad(callout, Color3.fromRGB(255, 250, 210), Color3.fromRGB(255, 170, 60))
	callout.TextTransparency = 1
	if calloutStroke then calloutStroke.Transparency = 1 end
	self.callout = callout
	self.calloutStroke = calloutStroke
	local uiScale2 = Instance.new("UIScale")
	uiScale2.Parent = callout
	self.calloutScale = uiScale2
	self.fracShown, self.trailFrac, self.trailHoldUntil = 0, 0, 0
	if UserInputService.TouchEnabled then
		local btn = UIKit.Button(adminRaidGui, {
			name = "RaidAttack", size = UDim2.fromOffset(112, 112), position = UDim2.new(1, -196, 1, -96),
			anchor = Vector2.new(0.5, 0.5), colors = { Color3.fromRGB(255, 214, 96), Color3.fromRGB(236, 118, 28) }, text = "ATTACK", textSize = 24,
			z = 10, click = false,
		})
		btn.holder.Visible = false
		self.btn = btn
		btn.hit.InputBegan:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
			then
				self.btnInput = input
				self.hold = true
			end
		end)
		table.insert(self.conns, UserInputService.InputEnded:Connect(function(input)
			if input == self.btnInput then
				self.btnInput = nil
				self.hold = false
			end
		end))
	end
	local function fit()
		local viewportSize = Workspace.CurrentCamera.ViewportSize
		bossBar.Size = UDim2.fromOffset(
			math.clamp(viewportSize.X * 0.5 / math.clamp(viewportSize.Y / 760, 0.72, 1.05), 340, 680),
			110
		)

		local Dialogue = require(script.Parent:WaitForChild("Dialogue"))
		local yOffset = Dialogue.Top() + Dialogue.BAND_H * Dialogue.Scale(viewportSize) + 2
		bossBar.Position = UDim2.new(0.5, 0, 0, yOffset)
		self.groupPos = bossBar.Position
		uiScale.Scale = math.clamp(viewportSize.Y / 760, 0.72, 1.05)
		if self.btn then
			local flag = math.min(viewportSize.X, viewportSize.Y) < 500
			self.btn.holder.Size = UDim2.fromOffset(if flag then 86 else 112, if flag then 86 else 112)
			self.btn.holder.Position = UDim2.new(1, if flag then -150 else -196, 1, if flag then -74 else -96)
		end
	end
	fit()
	table.insert(self.conns, Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit))
end

local function abbrev(p: number)
	p = math.max(0, math.floor(p + 0.5))
	local function trim(text)
		if text:find(".", 1, true) then text = text:gsub("0+$", ""):gsub("%.$", "") end
		return text
	end
	if p >= 1_000_000_000 then
		return trim(string.format("%.2f", p / 1_000_000_000)) .. "B"
	end
	if p >= 1_000_000 then
		return trim(string.format(p >= 100_000_000 and "%.0f" or p >= 10_000_000 and "%.1f" or "%.2f", p / 1_000_000))
			.. "M"
	end
	if p >= 1000 then
		return trim(string.format(p >= 100_000 and "%.0f" or p >= 10000 and "%.1f" or "%.2f", p / 1000)) .. "K"
	end
	return tostring(p)
end
local function commas(x: number): string
	local text = tostring(math.max(0, math.floor(x + 0.5)))
	local text2 = text:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (text2:gsub("^,", ""))
end

function Raid2:_callout(text: string)
	local callout = self.callout
	callout.Text = text
	self.hint.TextTransparency = 1
	local uiStroke = self.hint:FindFirstChildOfClass("UIStroke")
	if uiStroke then uiStroke.Transparency = 1 end
	callout.TextTransparency = 0
	if self.calloutStroke then self.calloutStroke.Transparency = 0 end
	self.calloutScale.Scale = 1.35
	TweenService:Create(self.calloutScale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	local now = os.clock()
	self.calloutTok = now
	task.delay(1.9, function()
		if self.dead or self.calloutTok ~= now then return end
		TweenService:Create(callout, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
		if self.calloutStroke then
			TweenService:Create(self.calloutStroke, TweenInfo.new(0.5), { Transparency = 1 }):Play()
		end
	end)
end

function Raid2:Start()
	if self.started then return end
	self.started = true
	self.startAt = os.clock()
	self.hpServer = tonumber(ReplicatedStorage:GetAttribute("AdminRaidHP")) or self.hpServer
	self.hpMax = tonumber(ReplicatedStorage:GetAttribute("AdminRaidMax")) or self.hpMax
	self.hpLocal = self.hpServer
	TweenService:Create(self.group, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { GroupTransparency = 0 }):Play()
	self.spectator = LocalPlayer:GetAttribute("AdminRaidSpectator") == true
	self.hint.Text = self.spectator and "YOU JOINED MID-RAID - WATCH THE HUNTERS FINISH IT" or inputHint()

	local uiStroke = self.hint:FindFirstChildOfClass("UIStroke")
	self.hint.TextTransparency = 1
	if uiStroke then uiStroke.Transparency = 1 end
	task.delay(1.3, function()
		if self.dead or self.hintGone then return end
		TweenService:Create(self.hint, TweenInfo.new(0.45), { TextTransparency = 0 }):Play()
		if uiStroke then
			TweenService:Create(uiStroke, TweenInfo.new(0.45), { Transparency = 0.1 }):Play()
		end
	end)

	if self.btn and not self.spectator then self.btn.holder.Visible = true end
	if not self.spectator then
		ContextActionService:BindActionAtPriority(
			"AdminRaidAttack",
			function(_, userInputState)
				if userInputState == Enum.UserInputState.Begin then
					self.hold = true
				elseif userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel then
					self.hold = false
				end
				return Enum.ContextActionResult.Sink
			end,
			false,
			Enum.ContextActionPriority.High.Value + 50,
			Enum.UserInputType.MouseButton1,
			Enum.KeyCode.ButtonR2
		)
	end

	local currentCamera = Workspace.CurrentCamera
	self.fovBase = self.session.saved and self.session.saved.fov or currentCamera.FieldOfView
	self.fovRaid = math.clamp(self.fovBase + 4, 60, 86)
	TweenService:Create(currentCamera, TweenInfo.new(0.8, Enum.EasingStyle.Sine), { FieldOfView = self.fovRaid }):Play()
	local cameraMinZoomDistance = LocalPlayer.CameraMinZoomDistance
	if cameraMinZoomDistance < 15 and LocalPlayer.CameraMaxZoomDistance >= 15 then
		LocalPlayer.CameraMinZoomDistance = 15
		task.delay(0.15, function()
			if LocalPlayer.CameraMinZoomDistance == 15 then
				LocalPlayer.CameraMinZoomDistance = cameraMinZoomDistance
			end
		end)
	end
	self:_hpChanged()
end

function Raid2:Finish()
	if self.done then return end
	self.done = true
	self.doneAt = os.clock()
	self.hold = false
	pcall(function() ContextActionService:UnbindAction("AdminRaidAttack") end)
	self:_autoRotate(true)
	self:_face(nil, nil)
	if self.btn then self.btn.holder.Visible = false end
	self.hint.TextTransparency = 1
	local uiStroke = self.hint:FindFirstChildOfClass("UIStroke")
	if uiStroke then uiStroke.Transparency = 1 end
	self.hintGone = true
	if self.bed then
		self.bed.stop()
		self.bed = nil
	end
	self.hpLocal, self.hpServer = 0, 0

	task.delay(0.45, function()
		if not self.dead then
			TweenService:Create(self.group, TweenInfo.new(0.9, Enum.EasingStyle.Sine), {
				GroupTransparency = 1,
			}):Play()
		end
	end)
	self:_shakeAt(0.45, 0.6)
	self:_punch(2)
	self:_snd("EggCrack3", self.center, 0.6, 0.78, true)
	if self.audio then self.audio:Play("Resonance", self.center, 0.4) end
	for _, plate in ipairs(self.arena.plates) do
		plate.pAmp = 0
		self.arena.active[plate] = true
	end
end

function Raid2:_hpChanged()
	local adminRaidHP = tonumber(ReplicatedStorage:GetAttribute("AdminRaidHP"))
	local adminRaidMax = tonumber(ReplicatedStorage:GetAttribute("AdminRaidMax"))
	if adminRaidMax then self.hpMax = adminRaidMax end
	if adminRaidHP then
		self.hpServer = adminRaidHP
		if not self.hpLocal or adminRaidHP < self.hpLocal or os.clock() - self.lastOwnHit > 0.6 then
			self.hpLocal = adminRaidHP
		end
	end
end

local function jointFrames(motor6D)
	if motor6D:IsA("Motor6D") then return motor6D.C0, motor6D.C1 end
	local attachment0, attachment1 = motor6D.Attachment0, motor6D.Attachment1
	if attachment0 and attachment1 then return attachment0.CFrame, attachment1.CFrame end
	return nil
end

local function armData(char, p: string)
	local joints = char.joints
	local sh = joints[p .. "Shoulder"]
	local el = joints[p .. "Elbow"]
	local wr = joints[p .. "Wrist"]
	if not sh or not el or not wr then return nil end
	local s0, s1 = jointFrames(sh)
	local e0, e1 = jointFrames(el)
	local w0, w1 = jointFrames(wr)
	if not s0 or not e0 or not w0 then return nil end
	local child = char.char:FindFirstChild(p .. "Hand")
	local child2 = child and child:FindFirstChild(p .. "GripAttachment")
	local position = if child2 then child2.Position else Vector3.new(0, -0.15, 0)
	local distance = (e0.Position - s1.Position).Magnitude
	local l2 = (w0.Position - e1.Position).Magnitude + (position - w1.Position).Magnitude
	local direction = (s1.Position - e0.Position).Unit
	local difference = Vector3.xAxis - direction * Vector3.xAxis:Dot(direction)
	local unit = if difference.Magnitude > 0.001 then difference.Unit else Vector3.zAxis
	return {
		sh = sh, el = el, wr = wr, s0 = s0, s1 = s1, e0 = e0, e1 = e1, w0 = w0, w1 = w1, grip = position, L1 = distance, L2 = l2,
		rest = CFrame.fromMatrix(Vector3.zero, unit, direction, unit:Cross(direction)),
	}
end
local function legData(char, p: string)
	local joints = char.joints
	local sh = joints[p .. "Hip"]
	local el = joints[p .. "Knee"]
	local wr = joints[p .. "Ankle"]
	if not sh or not el or not wr then return nil end
	local s0, s1 = jointFrames(sh)
	local e0, e1 = jointFrames(el)
	local w0, w1 = jointFrames(wr)
	if not s0 or not e0 or not w0 then return nil end
	local direction = (s1.Position - e0.Position).Unit
	local difference = Vector3.xAxis - direction * Vector3.xAxis:Dot(direction)
	local unit = if difference.Magnitude > 0.001 then difference.Unit else Vector3.zAxis
	return {
		sh = sh, el = el, wr = wr, s0 = s0, s1 = s1, e0 = e0, e1 = e1, w0 = w0, w1 = w1,
		L1 = (e0.Position - s1.Position).Magnitude, L2 = (w0.Position - e1.Position).Magnitude, rest = CFrame.fromMatrix(
			Vector3.zero,
			unit,
			direction,
			unit:Cross(direction)
		),
	}
end
function Raid2:_record(uid: number)
	local char = self.chars[uid]
	local player = Players:GetPlayerByUserId(uid)
	local character = player and player.Character
	if char and char.char == character then return char end
	if char then self:_dropRecord(char) end
	if
		not (
			character
			and character:FindFirstChild("RightHand")
			and character:FindFirstChild("LowerTorso")
			and character:FindFirstChild("HumanoidRootPart")
		)
	then
		return nil
	end
	local char2 = { uid = uid, char = character, joints = {}, w = 0, atk = nil, caught = self.allCaught == true }
	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("Motor6D") or descendant:IsA("AnimationConstraint") then
			char2.joints[descendant.Name] = char2.joints[descendant.Name] or descendant
		end
	end
	char2.R = armData(char2, "Right")
	char2.L = armData(char2, "Left")
	char2.hum = character:FindFirstChildOfClass("Humanoid")
	local root = char2.joints.Root
	if root then
		char2.rc0, char2.rc1 = jointFrames(root)
	end
	local data3 = legData(char2, "Left")
	local r = legData(char2, "Right")
	if data3 and r and char2.rc0 then
		local product = char2.rc0 * char2.rc1:Inverse()
		local function ankle0(data)
			return (product * data.s0 * data.s1:Inverse() * data.e0 * data.e1:Inverse() * data.w0).Position
		end
		data3.ankle0, r.ankle0 = ankle0(data3), ankle0(r)
		char2.legs = { L = data3, R = r }
	end
	local waist = char2.joints.Waist
	if waist then
		char2.wc0, char2.wc1 = jointFrames(waist)
	end
	char2.scale = if char2.R then math.clamp((char2.R.L1 + char2.R.L2) / 2.35, 0.75, 1.6) else 1
	char2.plan = scaled(data, char2.scale)
	if self.proto then
		char2.spear = Rig.NewSpear(self.proto, self.folder)
		char2.spear.idleVfx = true
		char2.len = self.proto.len
	end
	self.chars[uid] = char2
	return char2
end

function Raid2:_dropRecord(char)
	if char.spear then char.spear:Destroy() end
	self.chars[char.uid] = nil
end

function Raid2:_raiders()
	local state = self.session.state
	local raiders = state and state.Raiders
	if not raiders then return {} end
	local records = {}
	for _, raider in ipairs(raiders) do
		local record = self:_record(raider.u)
		if record then table.insert(records, record) end
	end
	return records
end

function Raid2:Caught(uid: number)
	local record = self:_record(uid)
	if not record or record.caught then return end
	record.caught = true
	record.catchT = os.clock()
	record.w = 0
	self.anyCaught = true
end

function Raid2:CatchFx(position: Vector3)
	self.att.WorldCFrame = CFrame.new(position)
	self.em.flash:Emit(1)
	self.em.ring:Emit(1)
	self.em.gold:Emit(6)
	self.lightK = math.max(self.lightK, 1.3)
end

local function solveArm(data, cframe: CFrame, vector3: Vector3, unit: Vector3)
	local product = cframe * data.s0
	local position = product.Position
	local difference = vector3 - position
	local l1, l2 = data.L1, data.L2
	local magnitude = math.clamp(difference.Magnitude, 0.3, l1 + l2 - 0.02)
	local unit2 = if difference.Magnitude > 0.001 then difference.Unit else -Vector3.zAxis
	local cross = unit2:Cross(unit)
	if cross.Magnitude < 0.001 then cross = unit2:Cross(Vector3.zAxis) end
	cross = cross.Unit
	local angle = math.acos(math.clamp((l1 * l1 + magnitude * magnitude - l2 * l2) / (2 * l1 * magnitude), -1, 1))
	local position2 = position + CFrame.fromAxisAngle(cross, angle) * unit2 * l1
	local direction = (position - position2).Unit
	local direction2 = (cross - direction * cross:Dot(direction)).Unit
	local cframe2 = CFrame.fromMatrix(Vector3.zero, direction2, direction, direction2:Cross(direction))
		* data.rest:Inverse()
	local product2 = product.Rotation:Inverse() * cframe2 * data.s1.Rotation
	local v = math.pi - math.acos(math.clamp((l1 * l1 + l2 * l2 - magnitude * magnitude) / (2 * l1 * l2), -1, 1))
	local direction3 = (position + unit2 * magnitude - position2).Unit
	local dot = (CFrame.fromAxisAngle(direction2, v) * -direction):Dot(direction3)
	local dot2 = (CFrame.fromAxisAngle(direction2, -v) * -direction):Dot(direction3)
	local cframe3 = CFrame.Angles(if dot >= dot2 then v else -v, 0, 0)
	return product2, cframe3, position2
end

local function wristFor(r, cframe: CFrame, cframe2: CFrame, cframe3: CFrame, d: Vector3)
	local product = cframe * r.s0 * cframe2 * r.s1:Inverse()
	local product2 = product * r.e0 * cframe3 * r.e1:Inverse()
	local product3 = product2 * r.w0
	local position = (product * r.e0).Position
	local v = -d
	local vector = position - product3.Position
	vector -= v * vector:Dot(v)
	if vector.Magnitude < 0.001 then vector = Vector3.yAxis - v * Vector3.yAxis:Dot(v) end
	vector = vector.Unit
	local cross = vector:Cross(v)
	local cframe4 = CFrame.fromMatrix(Vector3.zero, cross, vector, v)
	return product3.Rotation:Inverse() * cframe4 * r.w1.Rotation
end

local function rootFrame(state)
	if state.rootCF then return state.rootCF end
	local humanoidRootPart = state.char and state.char:FindFirstChild("HumanoidRootPart")
	return humanoidRootPart and humanoidRootPart.CFrame
end

local v = {
	wX = { 24, 0.62 }, wY = { 21, 0.58 }, wZ = { 22, 0.66 }, drop = { 19, 0.72 }, fwd = { 19, 0.7 },
	lh = { 20, 0.55 }, lf = { 34, 1 }, rf = { 34, 1 }, two = { 34, 1 },
}
local function springPose(p, plan, planFor, p2: number)
	local spr = p.spr
	if not spr then
		spr = {}
		for k in pairs(v) do
			local x = planFor[k] or plan[k] or 0
			spr[k] = { x = x, v = if typeof(x) == "Vector3" then Vector3.zero else 0 }
		end
		p.spr = spr
	end
	local clone = table.clone(plan)
	local count = math.max(1, math.ceil(p2 * 120))
	local ratio = p2 / count
	for k, v2 in pairs(v) do
		local entry = spr[k]
		local v3 = planFor[k]
		if v3 == nil then v3 = if typeof(entry.x) == "Vector3" then Vector3.zero else 0 end
		local entry2, entry3 = v2[1], v2[2]
		for _ = 1, count do
			entry.v += ((v3 - entry.x) * (entry2 * entry2) - entry.v * (2 * entry3 * entry2)) * ratio
			entry.x += entry.v * ratio
		end
		clone[k] = entry.x
	end
	return clone
end

function Raid2:_planFor(state, p: number, flag: boolean?)
	local scale = state.scale
	local data3 = scaled(data, scale)
	data3.Lf = state.plan and state.plan.Lf or 4.4
	data3.two = 0

	local angle = p * 2.1 + state.uid % 7
	local sin = math.sin(angle)
	data3.g += Vector3.new(math.sin(angle * 0.5) * 0.025, sin * 0.05, 0)
	data3.drop += sin * 0.03
	data3.wY += math.sin(angle * 0.5 + 1) * 2.5

	local relax = state.relax
	if relax and relax > 0 then
		data3.drop = lerp(data3.drop, 0.03 * scale, relax)
		data3.wX = lerp(data3.wX, 0, relax)
		data3.wY = lerp(data3.wY, 0, relax)
		data3.wZ = lerp(data3.wZ, 0, relax)
		data3.lf = data3.lf:Lerp(Vector3.new(-0.05, 0, -0.32) * scale, relax)
		data3.rf = data3.rf:Lerp(Vector3.new(0.1, 0, 0.22) * scale, relax)
	end
	local cframe = rootFrame(state)
	if cframe then
		local v
		if state.aimP and p - (state.aimAt or 0) < 3 then
			v = cframe:PointToObjectSpace(state.aimP)
		else
			v = Vector3.new(-0.2, 1, -5.5) * scale
		end
		local difference = v - data3.g
		if difference.Magnitude > 0.001 then data3.d = difference.Unit end
	end
	if state.catchT and p - state.catchT < 0.55 then
		local data4 = scaled(data2, scale)
		data4.Lf = data3.Lf
		return mixPose(data4, data3, smooth((p - state.catchT) / 0.55))
	end
	local atk = state.atk
	if not atk or not cframe then return data3 end
	local entry = byStep[atk.step]
	local difference = p - atk.t0
	if difference >= entry.endT then
		if not flag then state.atk = nil end
		return data3
	end
	if difference < 0 then return atk.from end

	local localPoint = cframe:PointToObjectSpace(atk.P)
	local product = vectors[atk.step] * scale
	local lf = atk.Lf
	local difference2 = localPoint - product
	local v = if difference2.Magnitude > 0.001 then difference2.Unit else data.d
	local g = localPoint + v * 0.14 - v * lf
	local result, result2, result3, result4, result5

	if atk.step == 1 then
		local g2, g3 = Vector3.new(1.05, 2.1, 0.85) * scale, Vector3.new(1.14, 2.2, 1.02) * scale
		local items = {
			g = g2, d = (localPoint - g2).Unit, Lf = lf, wX = 6, wY = -36, wZ = 4, lh = Vector3.new(-0.45, 1.45, -1.55)
				* scale,
			drop = 0.28 * scale, fwd = 0.2 * scale,
		}
		result = copyPose(data3, items)
		result2 = copyPose(result, {
			g = g3, d = (localPoint - g3).Unit, wX = 9, wY = -44, wZ = 6, lh = Vector3.new(-0.38, 1.52, -1.7) * scale,
			drop = 0.33 * scale, fwd = 0.27 * scale, rf = Vector3.new(0.14, 0, 0.62) * scale,
		})
		local items2 = {
			g = g, d = v, Lf = lf, wX = -14, wY = 16, wZ = -4, lh = Vector3.new(-0.95, 0.55, 0.25) * scale,
			drop = 0.5 * scale, fwd = -0.4 * scale, lf = Vector3.new(-0.05, 0, -1.05) * scale,
		}
		result3 = copyPose(data3, items2)
		result4 = copyPose(result3, {
			g = g + v * 0.16 * scale, wX = -19, wY = 27, wZ = -7, lh = Vector3.new(-1.05, 0.42, 0.5) * scale,
			drop = 0.56 * scale, fwd = -0.5 * scale,
		})
		result5 = copyPose(result3, {
			g = g - v * 0.42 * scale, wX = -7, wY = 6, wZ = -2, lh = Vector3.new(-0.8, 0.85, -0.3) * scale,
			drop = 0.38 * scale, fwd = -0.22 * scale,
		})
	elseif atk.step == 2 then
		local g2, g3 = Vector3.new(0.85, 2.75, 0.35) * scale, Vector3.new(0.8, 2.98, 0.48) * scale
		local items = {
			g = g2, d = (localPoint - g2).Unit, Lf = lf, wX = 8, wY = -28, wZ = 8, lh = Vector3.new(-0.7, 1.9, -0.6)
				* scale,
			drop = 0.15 * scale, fwd = 0.15 * scale,
		}
		result = copyPose(data3, items)
		result2 = copyPose(result, {
			g = g3, d = (localPoint - g3).Unit, wX = 12, wY = -31, wZ = 10, lh = Vector3.new(-0.78, 2.1, -0.45) * scale,
			drop = 0.12 * scale, fwd = 0.2 * scale,
		})
		local items2 = {
			g = g, d = v, Lf = lf, wX = -22, wY = 10, wZ = -6, lh = Vector3.new(-1, 0.8, 0.1) * scale,
			drop = 0.65 * scale, fwd = -0.5 * scale, lf = Vector3.new(-0.05, 0, -1.15) * scale,
		}
		result3 = copyPose(data3, items2)
		result4 = copyPose(result3, {
			g = g + v * 0.2 * scale, wX = -28, wY = 15, wZ = -8, lh = Vector3.new(-1.05, 0.62, 0.42) * scale,
			drop = 0.76 * scale, fwd = -0.6 * scale,
		})
		result5 = copyPose(result3, {
			g = g - v * 0.45 * scale, wX = -10, wY = 4, wZ = -3, lh = Vector3.new(-0.85, 1, -0.2) * scale,
			drop = 0.45 * scale, fwd = -0.28 * scale,
		})
	else
		local g2, g3 = Vector3.new(0.85, 1.05, 1.05) * scale, Vector3.new(0.92, 0.98, 1.28) * scale
		local items = {
			g = g2, d = (localPoint - g2).Unit, Lf = lf, wX = 4, wY = -48, wZ = 3, lh = Vector3.new(-0.2, 1.1, -0.6)
				* scale,
			drop = 0.4 * scale, fwd = 0.3 * scale, two = 1,
		}
		result = copyPose(data3, items)
		result2 = copyPose(result, {
			g = g3, d = (localPoint - g3).Unit, wX = 6, wY = -56, wZ = 4, drop = 0.47 * scale, fwd = 0.38 * scale,
			rf = Vector3.new(0.16, 0, 0.7) * scale,
		})
		local items2 = {
			g = g, d = v, Lf = lf, wX = -16, wY = 18, wZ = 0, lh = Vector3.new(-0.4, 1.1, -1.2) * scale,
			drop = 0.62 * scale, fwd = -0.62 * scale, lf = Vector3.new(-0.05, 0, -1.3) * scale, rf = Vector3.new(0.14, 0, 0.95)
				* scale,
			two = 1,
		}
		result3 = copyPose(data3, items2)
		result4 = copyPose(result3, {
			g = g + v * 0.24 * scale,
			wX = -21,
			wY = 30,
			wZ = -3,
			drop = 0.68 * scale,
			fwd = -0.72 * scale,
		})
		result5 = copyPose(result3, {
			g = g - v * 0.5 * scale,
			wX = -8,
			wY = 8,
			drop = 0.45 * scale,
			fwd = -0.35 * scale,
			two = 0.6,
		})
	end
	if difference < entry.windT then
		return mixPose(atk.from, result, outCubic(difference / entry.windT))
	elseif difference < entry.loadT then
		return mixPose(result, result2, smooth((difference - entry.windT) / (entry.loadT - entry.windT)))
	elseif difference < entry.hitT then
		return mixPose(result2, result3, inPow((difference - entry.loadT) / (entry.hitT - entry.loadT), 2.4))
	elseif difference < entry.holdT then
		return mixPose(result3, result4, outCubic((difference - entry.hitT) / (entry.holdT - entry.hitT)))
	elseif difference < entry.recT then
		return mixPose(result4, result5, smooth((difference - entry.holdT) / (entry.recT - entry.holdT)))
	end
	return mixPose(result5, data3, smooth((difference - entry.recT) / (entry.endT - entry.recT)))
end

function Raid2:_pose(flag: boolean?)
	if self.finale and not flag then return end
	if not self.handsOn and not self.anyCaught then return end
	local now = os.clock()
	local elapsed = now - (self.lastPoseT or now)
	self.lastPoseT = now
	for _, char in pairs(self.chars) do
		local char2 = char.char
		local humanoidRootPart = char2 and char2.Parent and char2:FindFirstChild("HumanoidRootPart")
		local lowerTorso = char2 and char2:FindFirstChild("LowerTorso")
		if humanoidRootPart and lowerTorso and char.caught and char.R and char.L and char.wc0 then
			char.w = math.min(1, char.w + 1 / 14)
			local w = char.w
			local alpha = smooth(w)
			local plan = self:_planFor(char, now)
			plan = springPose(char, plan, self:_planFor(char, now + 0.05, true), math.clamp(elapsed, 0, 0.1))
			char.plan = plan
			local joints = char.joints

			local assemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity
			local flag2 = not humanoidRootPart.Anchored
				and (
					Vector3.new(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z).Magnitude > 2.5
					or char.hum ~= nil and char.hum.MoveDirection.Magnitude > 0.1
				)
			char.legW = math.clamp((char.legW or 0) + (flag2 and -1 or 1) * math.clamp(elapsed, 0, 0.1) * 7, 0, 1)
			local legW = char.legW
			local alpha2 = smooth(legW) * alpha
			local root = joints.Root
			if root and char.rc0 and alpha2 > 0.001 then
				root.Transform = root.Transform:Lerp(CFrame.new(0, -plan.drop, plan.fwd), alpha2)
			end
			local v
			if root and char.rc0 then
				v = char.rc0 * root.Transform * char.rc1:Inverse()
			else
				v = humanoidRootPart.CFrame:ToObjectSpace(lowerTorso.CFrame)
			end
			if char.legs and alpha2 > 0.001 then
				for _, kind in ipairs({ "L", "R" }) do
					local leg = char.legs[kind]
					local sum = leg.ankle0 + (if kind == "L" then plan.lf else plan.rf)
					local v2, cframe = solveArm(leg, v, sum, Vector3.new(0, 0.25, -1).Unit)
					local product = v * leg.s0 * v2 * leg.s1:Inverse()
					local product2 = product * leg.e0 * cframe * leg.e1:Inverse()
					local cframe2 = CFrame.Angles(0, if kind == "L" then 0.18 else -0.3, 0)
					local product3 = (product2 * leg.w0).Rotation:Inverse() * cframe2 * leg.w1.Rotation
					leg.sh.Transform = leg.sh.Transform:Lerp(v2, alpha2)
					leg.el.Transform = leg.el.Transform:Lerp(cframe, alpha2)
					leg.wr.Transform = leg.wr.Transform:Lerp(product3, alpha2)
				end
			end

			local cframe = CFrame.Angles(rad(plan.wX * alpha), rad(plan.wY * alpha), rad(plan.wZ * alpha))
			local waist = joints.Waist
			waist.Transform *= cframe
			if joints.Neck then
				joints.Neck.Transform = joints.Neck.Transform
					* CFrame.Angles(
						rad(-plan.wX * 0.55 * alpha),
						rad(-plan.wY * 0.6 * alpha),
						rad(-plan.wZ * 0.6 * alpha)
					)
			end
			local product = v * char.wc0 * waist.Transform * char.wc1:Inverse()

			local g = plan.g
			local d = plan.d
			local v2, cframe2 = solveArm(char.R, product, g, Vector3.new(1, -0.5, 0.45).Unit)
			local wrist = wristFor(char.R, product, v2, cframe2, d)

			local product2 = product * char.R.s0 * v2 * char.R.s1:Inverse()
			local product3 = product2 * char.R.e0 * cframe2 * char.R.e1:Inverse()
			local position = (product3 * char.R.w0 * wrist * char.R.w1:Inverse() * CFrame.new(char.R.grip)).Position
			char.lfAdj = math.clamp((g - position):Dot(d), -0.8, 1.8)

			local lh = plan.lh
			local two = math.clamp(plan.two or 0, 0, 1)
			if two > 0.01 then lh = lh:Lerp(position + d * (1.25 * char.scale), two) end
			local v3, cframe3 = solveArm(char.L, product, lh, Vector3.new(-0.7, -1, 0.2).Unit)
			local r, l = char.R, char.L
			r.sh.Transform = r.sh.Transform:Lerp(v2, alpha)
			r.el.Transform = r.el.Transform:Lerp(cframe2, alpha)
			r.wr.Transform = r.wr.Transform:Lerp(wrist, alpha)
			l.sh.Transform = l.sh.Transform:Lerp(v3, alpha)
			l.el.Transform = l.el.Transform:Lerp(cframe3, alpha)
		end
	end
end

function Raid2:_myChar()
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoidRootPart and humanoid and humanoid.Health > 0 then
		return character, humanoidRootPart, humanoid
	end
	return nil
end

function Raid2:_face(faceRoot, vector: Vector3?)
	if faceRoot and (not self.faceAo or self.faceRoot ~= faceRoot) then
		if self.faceAo then
			self.faceAo:Destroy()
			self.faceAtt:Destroy()
		end
		local adminRaidFace = Instance.new("Attachment")
		adminRaidFace.Name = "AdminRaidFace"
		adminRaidFace.Parent = faceRoot
		local adminRaidFace2 = Instance.new("AlignOrientation")
		adminRaidFace2.Name = "AdminRaidFace"
		adminRaidFace2.Mode = Enum.OrientationAlignmentMode.OneAttachment
		adminRaidFace2.Attachment0 = adminRaidFace
		adminRaidFace2.RigidityEnabled = false
		adminRaidFace2.Responsiveness = 28
		adminRaidFace2.MaxTorque = 1_000_000
		adminRaidFace2.Enabled = false
		adminRaidFace2.Parent = faceRoot
		self.faceAo = adminRaidFace2
		self.faceAtt = adminRaidFace
		self.faceRoot = faceRoot
	end
	if not self.faceAo then return end
	if vector then
		self.faceAo.CFrame = CFrame.lookAt(Vector3.zero, Vector3.new(vector.X, 0, vector.Z))
		self.faceAo.Enabled = true
	else
		self.faceAo.Enabled = false
	end
end

function Raid2:_autoRotate(flag: boolean)
	local _, _, v = self:_myChar()
	if not v then return end
	if flag then
		if self.rotOff then
			v.AutoRotate = true
			self.rotOff = false
		end
	elseif not self.rotOff then
		v.AutoRotate = false
		self.rotOff = true
	end
end

function Raid2:_aim(p, p2: number, scale: number)
	return self:_aimFrom(p.CFrame, p2, scale)
end

function Raid2:_aimFrom(cframe: CFrame, p: number, scale: number)
	if not self.center then return nil end
	local position = cframe.Position
	local origin = position + Vector3.yAxis * (scale * 1.15 - (p == 2 and 0.75 or p == 3 and 0.3 or 0))
	local vector3 = Vector3.new(self.center.X - position.X, 0, self.center.Z - position.Z)
	if vector3.Magnitude < 1 then return nil end
	vector3 = vector3.Unit
	local vector3_2 = Vector3.new(cframe.LookVector.X, 0, cframe.LookVector.Z)
	local y = if vector3_2.Magnitude > 0.001 then math.clamp(vector3:Cross(vector3_2.Unit).Y, -0.5, 0.5) else 0
	local v = if p == 2 then -7 elseif p == 3 then 4 else 0
	for _, v2 in ipairs({ 0, 8, -8, 16, -16, 24, -24, 32, -32 }) do
		local difference = rad(v + v2) - y * 0.35
		local cframe2 = CFrame.fromAxisAngle(Vector3.yAxis, difference) * vector3
		local raycastResult = Workspace:Raycast(origin, cframe2 * Raid.Reach, self.visParams)
		if raycastResult and raycastResult.Instance == self.shell then
			local y2 = raycastResult.Position.Y - (self.arena.top or raycastResult.Position.Y)
			if y2 >= Raid.BandLow - 0.8 and y2 <= Raid.BandHigh + 0.8 then
				return raycastResult.Position, raycastResult.Normal
			end
		end
	end
	return nil
end

function Raid2:_tryAttack(lastAttack: number)
	if not self.started or self.done or not (self.hold and self.nextAttack <= lastAttack) then
		return
	end
	local character, v = self:_myChar()
	if not character then return end
	local state = self:_record(LocalPlayer.UserId)
	if not state or not state.caught then return end

	local step = if lastAttack - self.lastAttack < 1 then self.lastStep % 3 + 1 else 1
	self.lastStep = step
	self.lastAttack = lastAttack
	self.nextAttack = lastAttack + Raid.Interval
	local v2 = self:_aim(v, step, state.scale)
	if not v2 and step ~= 1 then v2 = self:_aim(v, 1, state.scale) end
	local whiff = v2 == nil
	if whiff then
		local unit = Vector3.new(v.CFrame.LookVector.X, 0, v.CFrame.LookVector.Z).Unit
		v2 = v.Position + Vector3.yAxis * (1.1 * state.scale) + unit * 7.2
	end
	self:_startAttack(state, step, lastAttack, v2, whiff)
	table.insert(self.pending, { t = lastAttack + byStep[step].hitT, step = step, own = true })

	if step ~= 2 and self.sndBudget < 10 then
		self.sndBudget += 1
		if self.audio then
			self.audio:Play("SpearHandle", v.Position, if step == 3 then 0.2 else 0.14)
		end
	end
end

function Raid2:_startAttack(state, step: number, p: number, aimP: Vector3, whiff: boolean)
	local cframe = rootFrame(state)
	local plan = state.plan or scaled(data, state.scale)
	state.aimP = aimP
	state.aimAt = p
	local lf = 5.4
	if cframe and not whiff then
		local localPoint = cframe:PointToObjectSpace(aimP)

		lf = math.clamp(
			(localPoint - vectors[step] * state.scale).Magnitude + 0.14,
			3.2,
			math.min(6.6, (state.len or 7.6) - 1)
		)
	end
	state.atk = { step = step, t0 = p, from = plan, P = aimP, Lf = lf, whiff = whiff }
end

function Raid2:_tipOf(char)
	local rightHand = char.char:FindFirstChild("RightHand")
	local humanoidRootPart = char.char:FindFirstChild("HumanoidRootPart")
	if not rightHand or not humanoidRootPart or not char.plan then return nil end
	local position = (rightHand.CFrame * CFrame.new(char.R.grip)).Position
	local worldVector = humanoidRootPart.CFrame:VectorToWorldSpace(char.plan.d)
	return position + worldVector * (char.plan.Lf + (char.lfAdj or 0)), worldVector, position
end

function Raid2:_contact(p)
	local character = self:_myChar()
	if not character then return end
	local char = self.chars[LocalPlayer.UserId]
	if self.done or not char or not char.atk or char.atk.whiff then return end
	local tip, v = self:_tipOf(char)
	if not tip then return end
	local origin = tip - v * 2.6
	local raycastResult = Workspace:Raycast(origin, v * 3.9, self.visParams)
	if not raycastResult then return end
	if raycastResult.Instance ~= self.shell then
		self:_snd("TrainThud", raycastResult.Position, 0.22, 1.12)
		return
	end
	local y = raycastResult.Position.Y - (self.arena.top or raycastResult.Position.Y)
	if y < Raid.BandLow - 1 or y > Raid.BandHigh + 1 then return end
	self.lastOwnHit = os.clock()
	if self.hpLocal then
		self.hpLocal = math.max(0, math.min(self.hpLocal, self.hpServer or self.hpLocal) - Raid.Damage)
	end
	local step = math.min(p.step, 2)
	self:_impact(raycastResult.Position, raycastResult.Normal, step, true)
	if p.step == 3 then
		self.em.heavy:Emit(1)
		self.em.gold:Emit(4)
		self:_shakeAt(0.14, 0.22)
	end
	self:_number(raycastResult.Position + raycastResult.Normal * 0.6, step)
	if self.remote then
		self.remote:FireServer("Hit", step, raycastResult.Position)
		pcall(function() require(game:GetService("ReplicatedStorage").Shared.PadKit).Rumble("hit") end)
	end
	self.firstHit = self.firstHit or os.clock()
end

function Raid2:_hitSound(vector3: Vector3, flag: boolean, step: number)
	local now = os.clock()
	if flag then
		local lastContactName
		repeat
			lastContactName = lastContactNames[math.random(1, #lastContactNames)]
		until lastContactName ~= self.lastContactName or #lastContactNames < 2
		self.lastContactName = lastContactName
		self:_snd(
			lastContactName,
			vector3,
			if step == 2 then 0.5 else 0.42,
			(step == 2 and 0.94 or 1) * (0.97 + math.random() * 0.06)
		)
	elseif self.otherSnd < 3 then
		self.otherSnd += 1
		self:_snd(lastContactNames[math.random(1, #lastContactNames)], vector3, 0.16, 0.97 + math.random() * 0.06)
	end

	self.crackEnergy += if flag then step == 2 and 1.3 or 1 else 0.5
	if self.crackEnergy >= 4.5 and now >= self.crackAt and not self.done then
		self.crackEnergy = 0
		self.crackAt = now + 1.3
		self.crackN = (self.crackN or 0) % #list + 1
		self:_snd(list[self.crackN], vector3, if flag then 0.42 else 0.3, 0.96 + math.random() * 0.06)
		self:_smallFracture(vector3)
	end
end

function Raid2:_impact(vector3: Vector3, vector: Vector3, step: number, flag: boolean)
	local flag2 = step >= 3
	local v = if flag then 1 else 0.55
	local v2 = if self.stage >= 3 then 1.25 else 1
	self.att.WorldCFrame = surfaceCF(vector3 + vector * 0.12, vector)
	self.em.flash:Emit(1)
	if flag2 then self.em.heavy:Emit(1) end
	self.em.streak:Emit(math.floor((step == 2 and 6 or 5) * v * v2 + 0.5))
	self.em.gold:Emit(math.floor(v * 3 * v2 + 0.5))
	if flag or flag2 then self.em.ring:Emit(1) end
	self.em.dust:Emit(if flag then 2 else 1)
	if flag then self.lightK = math.max(self.lightK, if step == 2 then 1.2 else 1) end
	local count = if flag2 then 4 elseif flag then (if step == 2 then 3 else 2) else 1
	local cross = vector:Cross(Vector3.yAxis)
	local unit = if cross.Magnitude > 0.001 then cross.Unit else Vector3.xAxis
	local unit2 = unit:Cross(vector).Unit
	for _ = 1, count do
		local chip = self.chips[self.chipNext]
		self.chipNext = self.chipNext % #self.chips + 1
		local angle = math.random() * math.pi * 2
		chip.p0 = vector3 + vector * 0.25
		chip.v = vector * (4 + math.random() * 6)
			+ (unit * math.cos(angle) + unit2 * math.sin(angle)) * (2 + math.random() * 3.5)
		chip.spin = Vector3.new(math.random(-9, 9), math.random(-9, 9), math.random(-9, 9))
		chip.t0 = os.clock()
		chip.life = 0.4 + math.random() * 0.25
	end
	self.arena:Impact(vector3, if flag then (if step == 2 then 1.15 else 1) else 0.6)
	if not flag2 then self:_hitSound(vector3, flag, step) end
	if flag then
		self.barHit = os.clock()
	end
end

function Raid2:_number(position: Vector3, step: number)
	self.nums = self.nums or {}
	if #self.nums < 14 then
		local raidDamage = Instance.new("BillboardGui")
		raidDamage.Name = "RaidDamage"
		raidDamage.Size = UDim2.fromOffset(150, 62)
		raidDamage.AlwaysOnTop = true
		raidDamage.LightInfluence = 0
		raidDamage.MaxDistance = 90
		raidDamage.Enabled = false
		raidDamage.Parent = self.gui
		local part = SpearVFXKit.part("AE_RaidNum", Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, -4000, 0), self.folder)
		raidDamage.Adornee = part
		local lbl, st = UIKit.Label(raidDamage, "", 38, { Size = UDim2.fromScale(1, 1) })
		st.Thickness = 3.2
		st.Color = Color3.fromRGB(26, 6, 4)
		st.LineJoinMode = Enum.LineJoinMode.Round
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = 90
		uiGradient.Parent = lbl
		local uiScale = Instance.new("UIScale")
		uiScale.Parent = lbl
		table.insert(self.nums, {
			bb = raidDamage,
			part = part,
			lbl = lbl,
			st = st,
			sc = uiScale,
			g = uiGradient,
			t0 = -1,
		})
	end
	self.numNext = (self.numNext or 0) % #self.nums + 1
	local num = self.nums[self.numNext]
	num.t0 = os.clock()
	num.fadeAt = nil
	num.lift = 0
	num.p0 = position + Vector3.new((math.random() - 0.5) * 0.8, 0, (math.random() - 0.5) * 0.8)
	num.big = step == 2
	num.lbl.Text = "-" .. abbrev(Raid.Damage)
	num.lbl.TextSize = if num.big then 38 else 32
	num.g.Color = if num.big
		then ColorSequence.new(Color3.fromRGB(255, 236, 140), Color3.fromRGB(255, 120, 36))
		else ColorSequence.new(Color3.fromRGB(255, 160, 82), Color3.fromRGB(230, 58, 34))
	num.rot = (math.random() - 0.5) * 26
	num.spin = (math.random() - 0.5) * 14
	local currentCamera = Workspace.CurrentCamera
	num.drift = currentCamera.CFrame.RightVector * ((math.random() - 0.5) * 1.4)
	num.rise = 1.3 + math.random() * 0.5
	num.lbl.Rotation = num.rot
	num.lbl.TextTransparency = 0
	num.st.Transparency = 0
	num.sc.Scale = 0.5
	num.bb.Enabled = true
end

function Raid2:_relay(pos, value)
	if type(pos) ~= "table" then return end
	local now = os.clock()
	for _, po in ipairs(pos) do
		local po2, step, pos2 = po[1], po[2], po[3]
		if typeof(pos2) == "Vector3" and po2 ~= LocalPlayer.UserId then
			step = math.clamp(tonumber(step) or 1, 1, 2)
			local state = if type(po2) == "number" and po2 > 0 then self:_record(po2) else nil
			local normalAt = self:_normalAt(pos2)
			if state and state.caught then
				local entry = byStep[step]
				self:_startAttack(state, step, now - entry.hitT + 0.08, pos2, false)
				table.insert(self.pending, { t = now + 0.08, step = step, own = false, pos = pos2, n = normalAt })
			else
				table.insert(self.pending, { t = now + 0.04, step = step, own = false, pos = pos2, n = normalAt })
			end
		end
	end
	if type(value) == "number" then
		self.hpServer = value
		if value < (self.hpLocal or value) or os.clock() - self.lastOwnHit > 0.6 then
			self.hpLocal = value
		end
	end
end

function Raid2:_normalAt(vector: Vector3)
	local center = self.center or vector
	local vector3 = Vector3.new(vector.X - center.X, 0, vector.Z - center.Z)
	local unit = if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.zAxis
	local raycastResult = Workspace:Raycast(vector + unit * 3, -unit * 6, self.shellParams)
	return if raycastResult then raycastResult.Normal else unit
end

function Raid2:_reveal(list, p: number)
	for i, item in ipairs(list) do
		task.delay(p * (i - 1) / math.max(1, #list), function()
			if self.dead then return end
			if item.gap then item.gap.Transparency = 0 end
			if item.seam then
				item.seam.Transparency = 0.1
				item.seam.Color = Color3.fromRGB(255, 240, 200)
			end
		end)
	end
	task.delay(p + 0.6, function()
		if self.dead then return end
		for _, item in ipairs(list) do
			if item.seam then
				item.seam.Color = Color3.fromRGB(222, 166, 76)
				item.seam.Transparency = 0.25
			end
		end
	end)
end

function Raid2:_smallFracture(pos: Vector3)
	if not self.fx2 or not self.egg or self.cracks >= 40 then return end
	for _, fracture in ipairs(self.fractures) do
		if (fracture.pos - pos).Magnitude < 2.8 then return end
	end
	self.cracks += 1
	local normalAt = self:_normalAt(pos)
	local success, result = pcall(function()
		return self.fx2:_buildCracks(self.egg, pos, normalAt, 7000 + self.cracks, 2, 3, 0.5, 1)
	end)
	if success and result then self:_reveal(result, 0.12) end
	table.insert(self.fractures, { pos = pos, n = normalAt, small = true })
end

function Raid2:_seedFractures(list)
	local list2 = {}
	for _, item in ipairs(list) do
		if item.row == 2 or item.row == 3 then table.insert(list2, item) end
	end
	if #list2 == 0 then return end
	local len = math.min(9, #list2)
	for i = 1, len do
		local item = list2[math.floor((i - 0.5) * #list2 / len) + 1]
		if item then self:_smallFracture(item.pos - item.n * 0.07) end
	end
	self.cracks = 0
end

function Raid2:_bigFracture(p: number, p2: number, p3: number)
	if not self.fx2 or not self.egg or not self.center then return end
	local eggInfo = self.session.p2 and self.session.p2.eggInfo
	local fwd = eggInfo and eggInfo.fwd or Vector3.zAxis
	local cframe = CFrame.fromAxisAngle(Vector3.yAxis, p) * fwd
	local origin = Vector3.new(self.center.X, (self.arena.top or self.center.Y) + p2, self.center.Z) + cframe * 34
	local raycastResult = Workspace:Raycast(origin, -cframe * 34, self.visParams)
	if not raycastResult or raycastResult.Instance ~= self.shell then
		raycastResult = Workspace:Raycast(origin, -cframe * 34, self.shellParams)
		if not raycastResult then return end
	end
	local success, result = pcall(function()
		return self.fx2:_buildCracks(self.egg, raycastResult.Position, raycastResult.Normal, p3, 3, 7, 0.62, 2)
	end)
	if success and result then self:_reveal(result, 0.7) end
	local fracture = { pos = raycastResult.Position, n = raycastResult.Normal }
	table.insert(self.fractures, fracture)

	self.att.WorldCFrame = surfaceCF(raycastResult.Position + raycastResult.Normal * 0.3, raycastResult.Normal)
	self.em.heavy:Emit(2)
	self.em.burst:Emit(16)
	self.em.streak:Emit(10)
	self.arena:Impact(raycastResult.Position, 1.6)
	return fracture
end

function Raid2:_leakAt(fracture, rate: number)
	if fracture.leak then
		fracture.leak.Rate = rate * SpearVFXKit.RateScale
		return
	end
	local part = SpearVFXKit.part(
		"AE_RaidLeak",
		Vector3.new(0.2, 0.2, 0.2),
		surfaceCF(fracture.pos + fracture.n * 0.3, fracture.n),
		self.folder
	)
	local att = SpearVFXKit.att(part, "A")
	fracture.leak = SpearVFXKit.emitter(att, {
		Name = "Leak", Texture = SpearVFXKit.Tex.GlowSoft, Color = ColorSequence.new(
			Color3.fromRGB(255, 236, 176),
			Color3.fromRGB(255, 190, 100)
		),
		Rate = rate, Size = ns(0, 0.9, 1, 2.6), Transparency = ns(0, 0.72, 0.4, 0.78, 1, 1), Lifetime = NumberRange.new(0.9, 1.4), Speed = NumberRange.new(0.6, 1.6),
		Spread = 28,
		Brightness = 1.4,
	})
end

function Raid2:_hotAngle(): number
	local eggInfo = self.session.p2 and self.session.p2.eggInfo
	local fwd = eggInfo and eggInfo.fwd or Vector3.zAxis
	local vector = self.arena:HotSpot()
	if not vector then
		local _, v = self:_myChar()
		vector = v and v.Position
	end
	if not vector then return 1.05 end
	local vector3 = Vector3.new(vector.X - self.center.X, 0, vector.Z - self.center.Z)
	if vector3.Magnitude < 0.001 then return 1.05 end
	vector3 = vector3.Unit
	return math.atan2(fwd:Cross(vector3).Y, fwd:Dot(vector3))
end

function Raid2:_shakeAt(amp: number, dur: number)
	if self.shake.amp * math.max(0, 1 - (os.clock() - self.shake.t0) / math.max(0.01, self.shake.dur)) < amp then
		self.shake = { amp = amp, t0 = os.clock(), dur = dur }
	end
end

function Raid2:_punch(amp: number)
	self.fovPunch = { amp = amp, t0 = os.clock() }
end

function Raid2:_barFlash()
	self.barFlashAt = os.clock()
end

function Raid2:_stageTo(len: number, raidMs)
	while self.stage < len do
		self.stage += 1
		local stage = self.stage
		local raidM = raidMs and raidMs[stage]

		local flag = raidM ~= nil and Workspace:GetServerTimeNow() - (tonumber(raidM.at) or 0) > 3
		local hotAngle = self:_hotAngle()
		self.arena:Stage(stage)
		if self.marks[stage] then
			self.marks[stage].BackgroundColor3 = Color3.fromRGB(120, 110, 140)
		end
		if not flag then self:_barFlash() end
		if not flag and self.audio then
			self.audio:Play("Thump", nil, 0.45 + 0.12 * stage)
			if stage >= 2 and not self.bed then self.bed = self.audio:Loop("EnergyBed") end
		end
		if stage == 1 then
			self:_bigFracture(hotAngle + 0.12, 4.8, 9101)
			self:_bigFracture(hotAngle - 0.22, 9.5, 9102)
			if not flag then
				if self.audio then
					self.audio:Play("Crack", self.center, 1)
					self.audio:Play("ImpactA", self.center, 0.55)
				end
				self:_snd("EggCrack3", self.center + Vector3.new(0, 4, 0), 0.75, 0.9, true)
				local hotSpot, vector = self.arena:HotSpot()
				if hotSpot then
					self.att.WorldCFrame = surfaceCF(hotSpot + vector * 0.3, vector)
					self.em.ring:Emit(1)
					self.em.heavy:Emit(1)
					self.em.burst:Emit(10)
				end
				self:_shakeAt(0.4, 0.55)
				self:_punch(2)
			end
		elseif stage == 2 then
			self:_bigFracture(hotAngle, 7, 9201)
			self:_bigFracture(hotAngle + 0.7, 5.5, 9202)
			self:_bigFracture(hotAngle - 0.75, 11, 9203)
			for _, fracture in ipairs(self.fractures) do
				if not fracture.small then self:_leakAt(fracture, 2.5) end
			end
			self.nextShed = os.clock() + 1
			if not flag then
				if self.audio then
					self.audio:Play("ImpactB", self.center, 0.8)
					self.audio:Play("Resonance", self.center, 0.6)
				end
				self:_snd("EggCrack2", self.center + Vector3.new(0, 4, 0), 0.8, 0.82, true)
				self:_shakeAt(0.6, 0.7)
				self:_punch(2.8)
			end
		elseif stage == 3 then
			self:_bigFracture(hotAngle + 0.35, 13, 9301)
			self:_bigFracture(hotAngle - 0.4, 3.5, 9302)
			for _, fracture in ipairs(self.fractures) do
				if not fracture.small then self:_leakAt(fracture, 5.5) end
			end
			self.nextShed = os.clock() + 0.5
			self.nextInstab = os.clock() + 2.5
			if not flag then
				if self.audio then
					self.audio:Play("ImpactA", self.center, 0.9)
					self.audio:Play("Resonance", self.center, 0.8)
				end
				self:_snd("CineRumble", nil, 0.75, 0.8, true)
				self:_snd("EggCrack1", self.center + Vector3.new(0, 4, 0), 0.8, 0.78, true)
				self:_shakeAt(0.8, 0.9)
				self:_punch(3.4)
			end
		elseif stage == 4 then
			self:_bigFracture(hotAngle - 0.1, 6, 9401)
			self:_bigFracture(hotAngle + 0.95, 10, 9402)
			self:_bigFracture(hotAngle - 1.1, 8, 9403)
			for _, fracture in ipairs(self.fractures) do
				if not fracture.small then self:_leakAt(fracture, 8) end
			end
			self.nextShed = os.clock() + 0.3
			self.nextInstab = os.clock() + 1.2
			if not flag then
				if self.audio then
					self.audio:Play("ImpactB", self.center, 1)
					self.audio:Play("Resonance", self.center, 0.9)
				end
				self:_snd("CineRumble", nil, 0.85, 0.72, true)
				self:_snd("EggCrack3", self.center + Vector3.new(0, 4, 0), 0.85, 0.74, true)
				local hotSpot, vector = self.arena:HotSpot()
				if hotSpot then
					self.att.WorldCFrame = surfaceCF(hotSpot + vector * 0.3, vector)
					self.em.ring:Emit(1)
					self.em.heavy:Emit(2)
					self.em.burst:Emit(16)
				end
				self:_shakeAt(0.95, 1)
				self:_punch(3.8)
			end
		end
	end
end

function Raid2:_hideOwn(char)
	local equippedSpear = char.char:FindFirstChild("EquippedSpear")
	if not equippedSpear then return end
	if char.hiddenEq == equippedSpear then
		for _, hiddenPart in ipairs(char.hiddenParts) do
			hiddenPart.LocalTransparencyModifier = 1
		end
		return
	end
	char.hiddenEq = equippedSpear
	char.hiddenParts = {}
	self.hidden = self.hidden or {}
	local function hide(instance)
		if instance:IsA("BasePart") or instance:IsA("Decal") or instance:IsA("Texture") then
			table.insert(char.hiddenParts, instance)
			table.insert(self.hidden, { instance, "LocalTransparencyModifier", instance.LocalTransparencyModifier })
			instance.LocalTransparencyModifier = 1
		elseif
			instance:IsA("ParticleEmitter")
			or instance:IsA("Beam")
			or instance:IsA("Trail")
			or instance:IsA("Light")
		then
			table.insert(self.hidden, { instance, "Enabled", instance.Enabled })
			instance.Enabled = false
		end
	end
	for _, descendant in ipairs(equippedSpear:GetDescendants()) do
		hide(descendant)
	end
	hide(equippedSpear)
end

function Raid2:_restoreOwn()
	for _, v in ipairs(self.hidden or {}) do
		local entry, entry2 = v[1], v[2]
		local v2 = v[3]
		if entry2 == "LocalTransparencyModifier" then v2 = 0 end
		pcall(function() entry[entry2] = v2 end)
	end
	self.hidden = {}
end

function Raid2:_render(p: number)
	if self.finale then return end
	local now = os.clock()
	self.sndBudget = math.max(0, self.sndBudget - p * 10)
	self.otherSnd = math.max(0, self.otherSnd - p * 4)

	local state = self.session.state
	if state and state.RetrieveAt then
		local elapsed = Workspace:GetServerTimeNow() - state.RetrieveAt
		if elapsed < Raid.Retrieve + 3 then
			local chars = {}
			for _, v in ipairs(self:_raiders()) do
				table.insert(chars, v.char)
			end
			self.arena:UpdateRise(elapsed, chars)
			self.arena:Awake(elapsed)
		end
	end
	self:_tryAttack(now)
	for i = #self.pending, 1, -1 do
		local entry = self.pending[i]
		if now >= entry.t then
			table.remove(self.pending, i)
			if entry.own then
				self:_contact(entry)
			else
				self:_impact(entry.pos, entry.n, entry.step, false)
			end
		end
	end

	local spears = {}
	self:_raiders()
	for _, char in pairs(self.chars) do
		if char.spear then
			local rightHand = char.char and char.char:FindFirstChild("RightHand")
			local humanoidRootPart = char.char and char.char:FindFirstChild("HumanoidRootPart")
			if rightHand and humanoidRootPart and char.caught and char.plan and char.R then
				local position = (rightHand.CFrame * CFrame.new(char.R.grip)).Position
				local worldVector = humanoidRootPart.CFrame:VectorToWorldSpace(char.plan.d)
				local min = math.min(char.plan.Lf + (char.lfAdj or 0), (char.len or 7.6) - 0.6)
				local spearFrame = Rig.SpearFrame(
					position,
					(char.len or 7.6) - min,
					worldVector,
					humanoidRootPart.CFrame.RightVector
				)
				char.spearCF = spearFrame
				char.spear.cf = spearFrame
				char.spear:SetVisible(true)
				self:_hideOwn(char)
			else
				char.spear:SetVisible(false)
			end
			table.insert(spears, char.spear)
		end
	end
	Rig.CommitSpears(spears)

	local character, faceRoot = self:_myChar()
	if character and self.started and not self.done and self.center then
		local vector3 = Vector3.new(self.center.X - faceRoot.Position.X, 0, self.center.Z - faceRoot.Position.Z)
		local flag = vector3.Magnitude < Raid.TerraceInner + 7
		local isLockCenter = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
		if (self.hold or now - self.lastAttack < 0.35) and flag and not isLockCenter and vector3.Magnitude > 1 then
			self:_autoRotate(false)
			self:_face(faceRoot, vector3.Unit)
		else
			self:_autoRotate(true)
			self:_face(faceRoot, nil)
		end
	else
		self:_face(nil, nil)
	end

	local parts = {}
	local cframes = {}
	for _, chip in ipairs(self.chips) do
		if chip.t0 > 0 then
			local elapsed = now - chip.t0
			if elapsed < chip.life then
				table.insert(parts, chip.part)
				table.insert(
					cframes,
					CFrame.new(chip.p0 + chip.v * elapsed + Vector3.new(0, -46, 0) * (elapsed * elapsed * 0.5))
						* CFrame.Angles(chip.spin.X * elapsed, chip.spin.Y * elapsed, chip.spin.Z * elapsed)
				)
				local part = chip.part
				local v = (elapsed - (chip.life - 0.15)) / 0.15
				part.Transparency = smooth(v)
			else
				chip.t0 = -1
				chip.part.Transparency = 1
			end
		end
	end
	if #parts > 0 then
		pcall(function() Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged) end)
	end
	self.lightK = math.max(0, self.lightK - p * 12)
	self.light.Brightness = 1.4 * self.lightK

	local nums = {}
	for _, num in ipairs(self.nums or {}) do
		if num.t0 > 0 then table.insert(nums, num) end
	end
	table.sort(nums, function(a, b) return a.t0 > b.t0 end)
	local remaining = 1 - math.exp(-p * 16)
	for i, num in ipairs(nums) do
		local elapsed = now - num.t0
		if i > 4 and not num.fadeAt then num.fadeAt = now end
		local fadeAt = num.fadeAt or num.t0 + 1.7 - 0.25
		local progress = math.clamp((now - fadeAt) / 0.25, 0, 1)
		if fadeAt <= now and progress >= 1 then
			num.t0 = -1
			num.bb.Enabled = false
		else
			local progress2 = math.clamp(elapsed / 1.7, 0, 1)
			num.lift += ((i - 1) * 0.95 - num.lift) * remaining

			local v
			if elapsed < 0.08 then
				v = 0.5 + 0.75 * outCubic(elapsed / 0.08)
			else
				v = 1.25 - 0.25 * smooth((elapsed - 0.08) / 0.12)
			end
			local v2 = if fadeAt <= now then smooth(progress) else 0
			num.part.CFrame = CFrame.new(
				num.p0
					+ Vector3.yAxis * (num.rise * outCubic(progress2) + num.lift + 0.6 * v2)
					+ num.drift * outCubic(progress2)
			)
			num.sc.Scale = (num.big and 1.1 or 1) * v * (1 - 0.18 * v2)
			num.lbl.Rotation = num.rot + num.spin * progress2
			num.lbl.TextTransparency = v2
			num.st.Transparency = v2
		end
	end

	local v = if self.hpMax and self.hpMax > 0 then (self.hpLocal or self.hpServer or self.hpMax) / self.hpMax else 1
	if self.started then
		local raidMs = state and state.RaidMs
		local len = if type(raidMs) == "table" then math.min(#raidMs, 4) else 0
		if len > self.stage then self:_stageTo(len, raidMs) end
	end
	local v2 = if self.stage >= 4 then 2.3 elseif self.stage >= 3 then 1.4 else 0.55
	local v3 = if self.done then 0 elseif self.stage >= 2 then math.sin(now * math.pi * 2 * v2) ^ 8 else 0
	self.arena:Update(now, p, v3)
	self:_atmos(now, p, v3)
	self:_ownerFight(now)
	self:_fakeFight(now)
	if self.stage >= 2 and not self.done and #self.fractures > 0 then
		if self.nextShed and now >= self.nextShed then
			self.nextShed = now + (self.stage >= 4 and 0.45 or self.stage >= 3 and 0.9 or 1.6) + math.random() * 0.8
			local fracture = self.fractures[math.random(1, #self.fractures)]
			for _ = 1, 2 do
				local chip = self.chips[self.chipNext]
				self.chipNext = self.chipNext % #self.chips + 1
				chip.p0 = fracture.pos + fracture.n * 0.4
				chip.v = fracture.n * (2 + math.random() * 3)
					+ Vector3.new(math.random() - 0.5, 0.5, math.random() - 0.5) * 3
				chip.spin = Vector3.new(math.random(-6, 6), math.random(-6, 6), math.random(-6, 6))
				chip.t0 = now
				chip.life = 0.8
			end
		end

		if self.nextInstab and now >= self.nextInstab then
			local flag = self.stage >= 4
			self.nextInstab = now + (flag and 1.8 or 3.2)
			if self.audio then
				self.audio:Play("Resonance", self.center, if flag then 0.55 else 0.35)
				self.audio:Play("Rubble", self.center + Vector3.new(0, 6, 0), if flag then 0.9 else 0.6)
				if flag then
					self.audio:Play("Crackle", self.center + Vector3.new(0, 10, 0), 0.8)
				end
			end
			if flag then
				self:_snd("CineRumble", nil, 0.45, 0.85)
				self:_shakeAt(0.18, 0.4)
			end
		end
	end
	if self.started then
		local v4 = if self.startAt then smooth((now - self.startAt - 0.15) / 0.8) else 1
		local product = v * v4
		local fracShown = self.fracShown
		fracShown += (product - fracShown) * math.min(1, p * 16)
		self.fracShown = fracShown
		if v4 < 1 then
			self.trailFrac = fracShown
		elseif v < self.trailFrac - 0.001 then
			if now > self.trailHoldUntil then
				self.trailFrac = math.max(v, self.trailFrac - p * 0.9)
			end
		else
			self.trailFrac = math.max(v, fracShown)
		end
		if v < fracShown - 0.002 then
			self.trailHoldUntil = math.max(self.trailHoldUntil, now + 0.35)
		end
		self.fill.Size = UDim2.fromScale(clamp01(fracShown), 1)
		self.fill.Visible = fracShown > 0.002
		self.trail.Size = UDim2.fromScale(clamp01(self.trailFrac), 1)
		self.hpText.Text = abbrev(self.hpLocal or self.hpServer or 0) .. " / " .. abbrev(self.hpMax or 0) .. " HP"

		if v < (self.prevFrac or v) - 1e-6 then self.barJolt = now end
		self.prevFrac = v
		local elapsed = if self.barJolt then now - self.barJolt else 9
		self.barScale.Scale = math.max(0, 1 - elapsed / 0.18) * 0.03 + 1
		self.hitEdge.BackgroundTransparency =
			if self.barHit then 0.15 + 0.85 * smooth((now - self.barHit) / 0.18) else 1

		local elapsed2 = if self.barFlashAt then now - self.barFlashAt else 9

		local dialogue = self.session and self.session.dialogue
		local Dialogue = require(script.Parent:WaitForChild("Dialogue"))
		local v5
		if dialogue then
			v5 = (dialogue:Height() - Dialogue.BAND_H) * Dialogue.Scale(Workspace.CurrentCamera.ViewportSize)
		else
			v5 = 0
		end
		self.barExtra = (self.barExtra or 0) + (v5 - (self.barExtra or 0)) * math.min(1, p * 10)

		local position = self.groupPos + UDim2.fromOffset(0, math.floor((self.barExtra or 0) + 0.5))
		if elapsed2 < 0.45 then
			local v6 = (1 - elapsed2 / 0.45) * 5
			self.group.Position = position
				+ UDim2.fromOffset(math.noise(now * 30, 1) * v6, math.noise(now * 30, 2) * v6)
			self.trail.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		else
			if self.group.Position ~= position then self.group.Position = position end
			self.trail.BackgroundColor3 = Color3.fromRGB(255, 234, 244)
		end

		if self.firstHit and now - self.firstHit > 5 and not self.hintGone then
			self.hintGone = true
			TweenService:Create(self.hint, TweenInfo.new(0.6), { TextTransparency = 1 }):Play()
			local uiStroke = self.hint:FindFirstChildOfClass("UIStroke")
			if uiStroke then
				TweenService:Create(uiStroke, TweenInfo.new(0.6), { Transparency = 1 }):Play()
			end
		end
	end

	local _, _, v4 = self:_myChar()
	if v4 then
		local shake = self.shake
		local remaining2 = if shake.dur > 0 then math.max(0, 1 - (now - shake.t0) / shake.dur) else 0

		local v5
		if self.started and not self.dead then
			v5 = Vector3.new(1.5, 0.35, 0) * smooth((now - (self.startAt or now)) / 1.2)
		else
			v5 = Vector3.zero
		end
		if remaining2 > 0 then
			local product = shake.amp * remaining2 * remaining2
			v5 += Vector3.new(math.noise(now * 18, 3) * product, math.noise(now * 18, 4) * product, 0)
		end
		if (v5 - (self.lastOffset or Vector3.zero)).Magnitude > 0.0001 then
			v4.CameraOffset = v5
			self.lastOffset = v5
		end
	end
	local fovPunch = self.fovPunch
	if fovPunch.amp > 0 and self.fovRaid then
		local progress = (now - fovPunch.t0) / 0.6
		local currentCamera = Workspace.CurrentCamera
		if progress >= 1 then
			currentCamera.FieldOfView = self.fovRaid
			fovPunch.amp = 0
		else
			currentCamera.FieldOfView = self.fovRaid
				+ fovPunch.amp * math.sin(math.pi * math.min(1, progress * 2.2)) * (1 - progress)
		end
	end
end

local byStage = {
	[0] = { 0, 0, 0, Color3.new(1, 1, 1) }, { 0, 0.04, 0.05, Color3.fromRGB(255, 252, 246) },
	{ -0.02, 0.08, 0.08, Color3.fromRGB(255, 246, 238) },
	{ -0.04, 0.12, 0.1, Color3.fromRGB(255, 240, 232) },
	{ -0.06, 0.16, 0.12, Color3.fromRGB(255, 234, 228) },
}
local byStage2 = { [0] = 0, 0.5, 1.1, 1.8, 2.6 }
function Raid2:_atmos(now: number, p: number, p2: number)
	if not self.started or not self.center then return end
	if not self.grade then
		local adminRaidGrade = Instance.new("ColorCorrectionEffect")
		adminRaidGrade.Name = "AdminRaidGrade"
		adminRaidGrade.Parent = Workspace.CurrentCamera
		self.grade = adminRaidGrade
		local part = SpearVFXKit.part(
			"AE_RaidEggLight",
			Vector3.new(0.2, 0.2, 0.2),
			CFrame.new(self.center),
			self.folder
		)
		local pointLight = Instance.new("PointLight")
		pointLight.Color = Color3.fromRGB(255, 226, 170)
		pointLight.Range = 48
		pointLight.Brightness = 0
		pointLight.Shadows = false
		pointLight.Parent = part
		self.eggLight = pointLight
	end
	local stage = math.min(self.stage, 4)
	local entry = byStage[stage]
	local alpha = 1 - math.exp(-p * 1.6)
	local grade = self.grade
	local v = if stage >= 3 and not self.done then p2 * (stage >= 4 and 0.035 or 0.02) else 0
	grade.Brightness += (entry[1] + v - grade.Brightness) * alpha
	grade.Contrast += (entry[2] - grade.Contrast) * alpha
	grade.Saturation += (entry[3] - grade.Saturation) * alpha
	grade.TintColor = grade.TintColor:Lerp(entry[4], alpha)
	local product = byStage2[stage] * (self.done and 0.55 or p2 * 0.35 + 0.75)
	self.eggLight.Brightness += (product - self.eggLight.Brightness) * math.min(1, p * 6)
	if self.bed then
		self.bed.set(if self.done then 0 else (stage * 0.16 + 0.18) * (p2 * 0.4 + 0.8))
	end
	if not self.done and #self.arena.plates > 0 and (self.nextPulse or 0) <= now then
		local entry2 = ({ 2.4, 1.9, 1.4, 0.95, 0.6 })[stage + 1]
		self.nextPulse = now + entry2 * (0.75 + math.random() * 0.5)
		local plate = self.arena.plates[math.random(1, #self.arena.plates)]
		self.arena:Impact(plate.pos, stage * 0.12 + 0.35)
		if stage >= 1 and self.audio and math.random() < stage * 0.1 + 0.3 then
			self.audio:Play("Pulse", plate.pos, stage * 0.12 + 0.5)
		end
		if stage >= 2 and math.random() < 0.35 then
			self:_snd(list[math.random(1, #list)], plate.pos, stage * 0.035 + 0.1, 1.08 + math.random() * 0.12)
		end
		if stage >= 4 then self:_shakeAt(0.1, 0.3) end
	end
end

function Raid2:_ownerSetup()
	local state = self.session.state
	local ownerRaid = state and state.OwnerRaid
	local owner = self.session.owner
	local top = self.arena and self.arena.top
	if not (ownerRaid and owner and self.center and top) then return nil end
	local vector3 = Vector3.new(ownerRaid.x, top, ownerRaid.z)
	local cframe = CFrame.lookAt(vector3, Vector3.new(self.center.X, top, self.center.Z))
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { self.session.folder, self.egg }
	local raycastResult = Workspace:Raycast(vector3 + Vector3.new(0, 6, 0), -Vector3.new(0, 14, 0), raycastParams)
	if raycastResult and math.abs(raycastResult.Position.Y - top) < 2 then
		cframe += Vector3.yAxis * (raycastResult.Position.Y - top)
	end
	local ownerRec = {
		uid = 7, actor = owner, ground = cframe, rootCF = cframe * CFrame.new(0, owner.standOffset, 0),
		scale = math.clamp((owner.armLen or 2.35) / 2.35, 0.75, 1.6), w = 1, caught = true, st = {}, kDone = -1,
	}
	if self.proto then
		ownerRec.spear = Rig.NewSpear(self.proto, self.folder)
		ownerRec.spear.idleVfx = true
	end
	ownerRec.len = self.proto and self.proto.len or 7.6
	ownerRec.plan = scaled(data, ownerRec.scale)
	ownerRec.plan.Lf = 4.4
	self.ownerRec = ownerRec
	return ownerRec
end

function Raid2:_ownerFight(lastT: number)
	local state = self.session.state
	if not (self.started and state and state.OwnerRaid and state.RaidAt) then return end
	local ownerRec = self.ownerRec or self:_ownerSetup()
	if not ownerRec then return end
	local elapsed = Workspace:GetServerTimeNow() - state.RaidAt
	if not self.done and elapsed >= Raid.OwnerFirst then
		local kDone = math.floor((elapsed - Raid.OwnerFirst) / Raid.OwnerEvery)
		if kDone > ownerRec.kDone then
			ownerRec.kDone = kDone
			local step = kDone % 3 + 1
			local aimP = self:_aimFrom(ownerRec.rootCF, step, ownerRec.scale)
				or self:_aimFrom(ownerRec.rootCF, 1, ownerRec.scale)
			if aimP then
				self:_startAttack(
					ownerRec,
					step,
					lastT - (elapsed - (Raid.OwnerFirst + kDone * Raid.OwnerEvery)),
					aimP,
					false
				)
				ownerRec.hitDone = false
			end
		end
	end
	local plan = self:_planFor(ownerRec, lastT)
	plan = springPose(
		ownerRec,
		plan,
		self:_planFor(ownerRec, lastT + 0.05, true),
		math.clamp(lastT - (ownerRec.lastT or lastT), 0, 0.1)
	)
	ownerRec.lastT = lastT
	ownerRec.plan = plan
	if ownerRec.atk and not ownerRec.hitDone and lastT - ownerRec.atk.t0 >= byStep[ownerRec.atk.step].hitT then
		ownerRec.hitDone = true
		local p = ownerRec.atk.P
		self:_impact(p, self:_normalAt(p), math.min(ownerRec.atk.step, 2), false)
	end
	self:_poseOwner(ownerRec, plan)
end

function Raid2:_fakeSetup(data3)
	local top = self.arena and self.arena.top
	if not self.center or not top or type(data3) ~= "table" or not tonumber(data3.x) or not tonumber(data3.z) then
		return nil
	end
	local actor
	local ownActor = false
	for _, hunter in ipairs(self.session.hunters or {}) do
		if not hunter.isLocal and hunter.name == "Hunter " .. tostring(data3.s) then
			actor = hunter.actor
		end
	end
	if not actor then
		local adminEventAssets = ReplicatedStorage:FindFirstChild("AdminEventAssets")
		local sims = adminEventAssets and adminEventAssets:FindFirstChild("Sims")
		local sim = sims and sims:FindFirstChild("Sim_" .. tostring(data3.s))
		if sim then
			actor = Rig.BuildDouble(sim, self.folder)
			ownActor = actor ~= nil
		end
	end
	if not actor then return nil end
	pcall(function() actor:Show() end)
	local vector3 = Vector3.new(data3.x, top, data3.z)
	local cframe = CFrame.lookAt(vector3, Vector3.new(self.center.X, top, self.center.Z))
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { self.session.folder, self.egg }
	local raycastResult = Workspace:Raycast(vector3 + Vector3.new(0, 6, 0), -Vector3.new(0, 14, 0), raycastParams)
	if raycastResult and math.abs(raycastResult.Position.Y - top) < 2 then
		cframe += Vector3.yAxis * (raycastResult.Position.Y - top)
	end
	local state = {
		uid = -(200 + (tonumber(data3.s) or 0)), actor = actor, ownActor = ownActor, ground = cframe, rootCF = cframe
			* CFrame.new(0, actor.standOffset, 0),
		scale = math.clamp((actor.armLen or 2.35) / 2.35, 0.75, 1.6), w = 1, caught = true, st = {}, kDone = -1,
		first = tonumber(data3.first) or Raid.OwnerFirst, every = math.max(0.5, tonumber(data3.every) or Raid.OwnerEvery), s = tonumber(data3.s)
			or 0,
	}
	if self.proto then
		state.spear = Rig.NewSpear(self.proto, self.folder)
		state.spear.idleVfx = true
	end
	state.len = self.proto and self.proto.len or 7.6
	state.plan = scaled(data, state.scale)
	state.plan.Lf = 4.4
	return state
end

function Raid2:_fakeFight(lastT: number)
	local state = self.session.state
	local fakeRaid = state and state.FakeRaid
	if not self.started or type(fakeRaid) ~= "table" or not state.RaidAt then return end
	self.fakeRecs = self.fakeRecs or {}
	self.fakeRetry = self.fakeRetry or {}
	local elapsed = Workspace:GetServerTimeNow() - state.RaidAt
	for i, data in ipairs(fakeRaid) do
		local fakeRec = self.fakeRecs[i]
		if not fakeRec and (self.fakeRetry[i] or 0) <= lastT then
			fakeRec = self:_fakeSetup(data)
			self.fakeRecs[i] = fakeRec
			if not fakeRec then self.fakeRetry[i] = lastT + 1 end
		end
		if fakeRec then
			if not self.done and elapsed >= fakeRec.first then
				local kDone = math.floor((elapsed - fakeRec.first) / fakeRec.every)
				if kDone > fakeRec.kDone then
					fakeRec.kDone = kDone
					local step = (kDone + fakeRec.s) % 3 + 1
					local aimP = self:_aimFrom(fakeRec.rootCF, step, fakeRec.scale)
						or self:_aimFrom(fakeRec.rootCF, 1, fakeRec.scale)
					if aimP then
						self:_startAttack(
							fakeRec,
							step,
							lastT - (elapsed - (fakeRec.first + kDone * fakeRec.every)),
							aimP,
							false
						)
						fakeRec.hitDone = false
					end
				end
			end
			local plan = self:_planFor(fakeRec, lastT)
			plan = springPose(
				fakeRec,
				plan,
				self:_planFor(fakeRec, lastT + 0.05, true),
				math.clamp(lastT - (fakeRec.lastT or lastT), 0, 0.1)
			)
			fakeRec.lastT = lastT
			fakeRec.plan = plan
			if fakeRec.atk and not fakeRec.hitDone and lastT - fakeRec.atk.t0 >= byStep[fakeRec.atk.step].hitT then
				fakeRec.hitDone = true
				local p = fakeRec.atk.P
				self:_impact(p, self:_normalAt(p), math.min(fakeRec.atk.step, 2), false)
			end
			self:_poseOwner(fakeRec, plan)
		end
	end
end

function Raid2:_poseOwner(rec, plan, items)
	local actor = rec.actor
	local ground, rootCF, st = rec.ground, rec.rootCF, rec.st
	local hipWidth = actor.hipWidth or 0.45
	st.root = rootCF * CFrame.new(0, -plan.drop, plan.fwd)
	st.pose = {
		Waist = CFrame.Angles(rad(plan.wX), rad(plan.wY), rad(plan.wZ)),
		Neck = CFrame.Angles(rad(-plan.wX * 0.55), rad(-plan.wY * 0.6), rad(-plan.wZ * 0.6)),
	}
	if items then
		for k, item in pairs(items) do
			st.pose[k] = (st.pose[k] or CFrame.identity) * item
		end
	end
	st.fL, st.fwdL = ground * Vector3.new(-hipWidth, 0, 0) + ground:VectorToWorldSpace(plan.lf), ground.LookVector
	st.fR, st.fwdR = ground * Vector3.new(hipWidth, 0, 0) + ground:VectorToWorldSpace(plan.rf), (
		ground.LookVector
		+ ground.RightVector * 0.35
	).Unit
	local hR = rootCF * plan.g
	local worldVector = rootCF:VectorToWorldSpace(plan.d)
	if rec.free then
		st.wR, st.wL = 0, 0
	else
		local poleR = rootCF:VectorToWorldSpace(Vector3.new(1, -0.5, 0.45).Unit)
		st.hR = hR
		st.poleR = poleR
		st.wR = 1
		local lh = plan.lh
		local two = math.clamp(plan.two or 0, 0, 1)
		if two > 0.01 then lh = lh:Lerp(plan.g + plan.d * (1.25 * rec.scale), two) end
		st.hL, st.poleL, st.wL = rootCF * lh, rootCF:VectorToWorldSpace(Vector3.new(-0.7, -1, 0.2).Unit), 1
	end
	st.look = if rec.lookAt then rec.lookAt elseif rec.atk then rec.atk.P else rootCF * Vector3.new(0, 1, -8)
	st.lookW = 0.55
	Rig.Apply(actor, st)
	if rec.spear and not rec.free then
		rec.spear.cf = Rig.SpearFrame(hR, (rec.len or 7.6) - plan.Lf, worldVector, rootCF.RightVector)
		rec.spear:SetVisible(true)
		Rig.CommitSpears({ rec.spear })
	end
end

function Raid2:HandsOn()
	if self.handsOn then return end
	self.handsOn = true
	self.allCaught = true
	for _, char in pairs(self.chars) do
		if not char.caught then
			char.caught = true
			char.w = 0
		end
	end

	task.spawn(function()
		while not self.dead do
			if success and result and result.ActivityStart then
				pcall(result.ActivityStart, "raid")
			end
			task.wait(2.5)
		end
	end)
end

function Raid2:Destroy()
	self.dead = true
	self:_restoreOwn()
	self:_autoRotate(true)
	pcall(function() ContextActionService:UnbindAction("AdminRaidAttack") end)
	pcall(function() RunService:UnbindFromRenderStep("AdminRaid") end)
	for _, conn in ipairs(self.conns) do
		conn:Disconnect()
	end
	self.conns = {}
	local _, _, v = self:_myChar()
	if v then v.CameraOffset = Vector3.zero end
	if self.faceAo then
		self.faceAo:Destroy()
		self.faceAtt:Destroy()
		self.faceAo = nil
	end
	if self.fovBase then
		pcall(function() Workspace.CurrentCamera.FieldOfView = self.fovBase end)
	end
	if self.arena then pcall(function() self.arena:Destroy() end) end
	if self.grade then
		self.grade:Destroy()
		self.grade = nil
	end
	if self.ownerRec and self.ownerRec.spear then self.ownerRec.spear:Destroy() end
	for _, fakeRec in pairs(self.fakeRecs or {}) do
		if fakeRec.spear then fakeRec.spear:Destroy() end
		if fakeRec.ownActor then pcall(function() fakeRec.actor:Destroy() end) end
	end
	for _, char in pairs(self.chars) do
		self:_dropRecord(char)
	end
	if self.gui then self.gui:Destroy() end
	if self.folder then self.folder:Destroy() end
end

return Raid2