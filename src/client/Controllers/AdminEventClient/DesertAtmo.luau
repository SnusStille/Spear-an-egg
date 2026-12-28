local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local function rgb(red, green, blue): Color3
	return Color3.fromRGB(red, green, blue)
end

local DesertAtmo = {}
DesertAtmo.__index = DesertAtmo

DesertAtmo.Config = {
	Enabled = true,

	Lighting = {
		ClockTime = 15.9, Brightness = 2.6, ExposureCompensation = 0.04,
		ColorShift_Top = rgb(255, 212, 158), Ambient = rgb(124, 112, 102), OutdoorAmbient = rgb(166, 150, 130),
	},
	Atmosphere = { Density = 0.26, Haze = 1.25, Glare = 0.36, Color = rgb(232, 206, 164), Decay = rgb(196, 150, 104) },
	Clouds = nil,
	Grade = { TintColor = rgb(255, 244, 228), Saturation = 0.03, Contrast = 0.02 },
	WindDir = Vector3.new(-1, 0, 0.3),
	Wind = { SoundId = "rbxassetid://92609539821149", Volume = 0.16, Pitch = 0.92 },
	Grains = 260,
	Sheets = 12,
	Wisps = 4,
	GroundY = nil,
}
local _ = {
	Grain = "rbxassetid://112127736032554",
	Sheet = "rbxassetid://100692561203711",
	Wisp = "rbxassetid://97722481719629",
}

local list = { "ClockTime", "Brightness", "ExposureCompensation", "ColorShift_Top", "Ambient", "OutdoorAmbient" }
local list2 = { "Density", "Haze", "Glare", "Color", "Decay" }
local list3 = { "Cover", "Density", "Color" }

local function lerpV(a, b, t)
	if typeof(a) == "Color3" then return a:Lerp(b, t) end
	return a + (b - a) * t
end
local function ns(value: number, value2: number, value3: number, value4: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, value),
		NumberSequenceKeypoint.new(0.2, value2),
		NumberSequenceKeypoint.new(0.75, value3),
		NumberSequenceKeypoint.new(1, value4),
	})
end

function DesertAtmo.new(parent)
	local config = DesertAtmo.Config
	local self = setmetatable(
		{ w = 0, target = 0, first = true, ready = false, alive = true, wrote = false },
		DesertAtmo
	)
	if not config.Enabled then
		self.off = true
		return self
	end
	self.mobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

	self.snapL = {}
	for _, item in ipairs(list) do
		self.snapL[item] = Lighting[item]
	end
	self.atm = Lighting:FindFirstChildOfClass("Atmosphere")
	self.snapA = {}
	if self.atm then
		for _, item in ipairs(list2) do
			self.snapA[item] = self.atm[item]
		end
	end
	self.clouds = Workspace.Terrain:FindFirstChildOfClass("Clouds")
	self.snapC = {}
	if self.clouds then
		for _, item in ipairs(list3) do
			self.snapC[item] = self.clouds[item]
		end
	end
	self.grade = Instance.new("ColorCorrectionEffect")
	self.grade.Name = "AdminEventDesertGrade"
	self.grade.Enabled = false
	self.grade.Parent = Lighting
	local success, result = pcall(function()
		return require(game:GetService("ReplicatedStorage").Shared.AdminEventConfig)
	end)
	self.groundY = config.GroundY or success and result.LineCF and result.LineCF.Position.Y or 8

	local desertWind = Instance.new("Part")
	desertWind.Name = "DesertWind"
	desertWind.Anchored = true
	desertWind.CanCollide = false
	desertWind.CanQuery = false
	desertWind.CanTouch = false
	desertWind.CastShadow = false
	desertWind.Transparency = 1
	desertWind.Size = Vector3.new(90, 8, 90)
	desertWind.Parent = parent
	self.part = desertWind
	local result2 = rgb(238, 210, 158)
	local result3 = rgb(212, 172, 116)
	local function emitter(items)
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Rate = 0
		particleEmitter.EmissionDirection = Enum.NormalId.Front
		particleEmitter.LockedToPart = false
		particleEmitter.LightInfluence = 1
		for k, item in pairs(items) do
			particleEmitter[k] = item
		end
		particleEmitter.Parent = desertWind
		return particleEmitter
	end
	self.grains = emitter({
		Name = "Grains", Texture = "rbxassetid://112127736032554", Color = ColorSequence.new(result2, result3), LightEmission = 0,
		Size = NumberSequence.new(0.36, 0.24), Squash = NumberSequence.new(3), Orientation = Enum.ParticleOrientation.VelocityParallel,
		Transparency = ns(1, 0.25, 0.32, 1), Lifetime = NumberRange.new(1.5, 2.4), Speed = NumberRange.new(26, 38),
		SpreadAngle = Vector2.new(3, 9), Acceleration = Vector3.new(0, -1.5, 0),
	})
	self.sheets = emitter({
		Name = "Sheets", Texture = "rbxassetid://100692561203711", Color = ColorSequence.new(rgb(230, 204, 160), rgb(214, 182, 136)), LightEmission = 0,
		LightInfluence = 0.8,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 6), NumberSequenceKeypoint.new(1, 11) }),
		Squash = NumberSequence.new(-0.55), Transparency = ns(1, 0.74, 0.8, 1), Lifetime = NumberRange.new(3, 4.5),
		Speed = NumberRange.new(14, 20), SpreadAngle = Vector2.new(2, 6), Rotation = NumberRange.new(-8, 8),
	})
	self.wisps = emitter({
		Name = "Wisps", Texture = "rbxassetid://97722481719629", FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Color = ColorSequence.new(rgb(240, 220, 182)), LightEmission = 0.1,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 5.5) }),
		Orientation = Enum.ParticleOrientation.VelocityParallel, Transparency = ns(1, 0.6, 0.68, 1),
		Lifetime = NumberRange.new(1.8, 2.6), Speed = NumberRange.new(22, 30), SpreadAngle = Vector2.new(2, 8),
	})
	local adminEventDesertWind = Instance.new("Sound")
	adminEventDesertWind.Name = "AdminEventDesertWind"
	adminEventDesertWind.SoundId = config.Wind.SoundId
	adminEventDesertWind.Looped = true
	adminEventDesertWind.Volume = 0
	adminEventDesertWind.PlaybackSpeed = config.Wind.Pitch
	local sfx = SoundService:FindFirstChild("SFX")
	if sfx and sfx:IsA("SoundGroup") then adminEventDesertWind.SoundGroup = sfx end
	adminEventDesertWind.Parent = parent
	self.snd = adminEventDesertWind
	task.spawn(function()
		local contentIds = {
			"rbxassetid://112127736032554",
			"rbxassetid://100692561203711",
			"rbxassetid://97722481719629",
		}
		local ready = true
		pcall(function()
			ContentProvider:PreloadAsync(contentIds, function(_, assetFetchStatus)
				if assetFetchStatus ~= Enum.AssetFetchStatus.Success then ready = false end
			end)
		end)
		if self.alive then self.ready = ready end
		if not ready then warn("[AdminEvent] desert particles skipped: textures not loaded") end
	end)
	return self
end

function DesertAtmo:_apply(alpha: number)
	local config = DesertAtmo.Config
	for _, item in ipairs(list) do
		pcall(function()
			Lighting[item] = lerpV(self.snapL[item], config.Lighting[item], alpha)
		end)
	end
	if self.atm and self.atm.Parent then
		for _, item in ipairs(list2) do
			pcall(function()
				self.atm[item] = lerpV(self.snapA[item], config.Atmosphere[item], alpha)
			end)
		end
	end
	if self.clouds and self.clouds.Parent and config.Clouds then
		for _, item in ipairs(list3) do
			pcall(function()
				self.clouds[item] = lerpV(self.snapC[item], config.Clouds[item], alpha)
			end)
		end
	end
	self.grade.Enabled = alpha > 0.001
	self.grade.TintColor = Color3.new(1, 1, 1):Lerp(config.Grade.TintColor, alpha)
	self.grade.Saturation = config.Grade.Saturation * alpha
	self.grade.Contrast = config.Grade.Contrast * alpha
end

function DesertAtmo:Update(w: number)
	if self.off or not self.alive then return end
	local now = os.clock()
	local elapsed = math.clamp(now - (self.at or now), 0, 0.1)
	self.at = now
	if self.first then
		self.first = false
		self.w = w
	else
		self.w += (w - self.w) * (1 - math.exp(-elapsed / 0.35))
		if math.abs(w - self.w) < 0.004 then self.w = w end
	end
	local w2 = self.w
	if w2 > 0 then
		self:_apply(w2)
		self.wrote = true
	elseif self.wrote then
		self:_restoreWorld()
	end

	local cinemaWeather = 0.1 * (1 - w2)
	if math.abs((tonumber(LocalPlayer:GetAttribute("CinemaWeather")) or -1) - cinemaWeather) > 0.01 then
		LocalPlayer:SetAttribute("CinemaWeather", cinemaWeather)
	end

	local config = DesertAtmo.Config
	local product = (self.mobile and 0.5 or 1) * (if self.ready then w2 else 0)
	local currentCamera = Workspace.CurrentCamera
	if currentCamera and w2 > 0 then
		if now - (self.groundAt or 0) > 0.33 then
			self.groundAt = now
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			local filterDescendantsInstances = { self.part.Parent }
			if LocalPlayer.Character then
				table.insert(filterDescendantsInstances, LocalPlayer.Character)
			end
			raycastParams.FilterDescendantsInstances = filterDescendantsInstances
			local raycastResult = Workspace:Raycast(
				currentCamera.CFrame.Position + Vector3.new(0, 2, 0),
				Vector3.new(0, -250, 0),
				raycastParams
			)
			if raycastResult then self.groundY = raycastResult.Position.Y end
		end
		local lookVector = currentCamera.CFrame.LookVector
		local vector3 = Vector3.new(lookVector.X, 0, lookVector.Z)
		local unit = if vector3.Magnitude > 0.05 then vector3.Unit else Vector3.new(0, 0, -1)
		local position = currentCamera.CFrame.Position + unit * 16
		local vector3_2 = Vector3.new(position.X, self.groundY + 4, position.Z)
		self.part.CFrame = CFrame.lookAt(vector3_2, vector3_2 + config.WindDir.Unit)
	end
	self.grains.Rate = config.Grains * product
	self.sheets.Rate = config.Sheets * product
	self.wisps.Rate = config.Wisps * product
	local volume = config.Wind.Volume * w2
	if volume > 0.002 and not self.snd.IsPlaying then self.snd:Play() end
	self.snd.Volume = volume
	if volume <= 0.002 and self.snd.IsPlaying then self.snd:Stop() end
end

function DesertAtmo:_restoreWorld()
	for _, item in ipairs(list) do
		pcall(function() Lighting[item] = self.snapL[item] end)
	end
	if self.atm and self.atm.Parent then
		for _, item in ipairs(list2) do
			pcall(function() self.atm[item] = self.snapA[item] end)
		end
	end
	if self.clouds and self.clouds.Parent then
		for _, item in ipairs(list3) do
			pcall(function() self.clouds[item] = self.snapC[item] end)
		end
	end
	self.grade.Enabled = false
	self.wrote = false
end

function DesertAtmo:Destroy()
	if self.off or not self.alive then return end
	self.alive = false
	if self.wrote then self:_restoreWorld() end
	if LocalPlayer:GetAttribute("CinemaWeather") ~= nil then
		LocalPlayer:SetAttribute("CinemaWeather", 0.1)
	end
	pcall(function() self.grade:Destroy() end)
	pcall(function() self.part:Destroy() end)
	pcall(function() self.snd:Destroy() end)
end

return DesertAtmo