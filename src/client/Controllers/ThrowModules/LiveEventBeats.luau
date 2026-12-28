local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local GraphicsTier = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GraphicsTier"))

local LiveEventBeats = {}
local fromRGB = Color3.fromRGB
local white = Color3.new(1, 1, 1)
local t = {
	Swirl = "rbxassetid://95254481915242",
	Wings = "rbxassetid://109418379528414",
	Flake = "rbxassetid://91103015693999",
	Mist = "rbxassetid://134312287067037",
	Feather = "rbxassetid://133491247270418",
	Ring = "rbxassetid://83509734554028",
	Star = "rbxassetid://74510864437337",
	Glow = "rbxassetid://112127736032554",
	Sparkle = "rbxassetid://94725589269146",
	Meteor = "rbxassetid://125957051537315",
	Ray = "rbxassetid://92117841793313",
}

LiveEventBeats.T = t
LiveEventBeats.S = {
	pulse = 140701878670016,
	star = 97129166967387,
	meteor = 108987549175759,
	pillar = 72709476377682,
	gust = 128364654930653,
	bolt1 = 107319282812355,
	bolt2 = 125710241340674,
	nightopen = 105086971652669,
	holeopen = 92530719887237,
	stormopen = 126524842952102,
	divineopen = 140432762260737,
}

task.spawn(function()
	local list = {}
	for _, texture in pairs(t) do
		local decal = Instance.new("Decal")
		decal.Texture = texture
		table.insert(list, decal)
	end
	for _, v in pairs(LiveEventBeats.S) do
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://" .. v
		table.insert(list, sound)
	end
	pcall(function() ContentProvider:PreloadAsync(list) end)
end)

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end
local function smooth(p: number)
	p = clamp01(p)
	return p * p * (3 - p * 2)
end
local function clock(): number
	return Workspace:GetServerTimeNow()
end
local function tier()
	return GraphicsTier.Tier()
end
local function amount(p: number, p2: number, p3: number): number
	local tier2 = tier()
	return if tier2 == "full" then p elseif tier2 == "mobile" then p2 else p3
end
local function sfx(key: string, volume: number, playbackSpeed: number?, position: Vector3?, p)
	local sound = Instance.new("Sound")
	sound.Name = "EventBeat_" .. key
	sound.SoundId = "rbxassetid://" .. LiveEventBeats.S[key]
	sound.Volume = volume
	sound.PlaybackSpeed = playbackSpeed or 1
	local soundServiceSfx = SoundService:FindFirstChild("SFX")
	if soundServiceSfx and soundServiceSfx:IsA("SoundGroup") then
		sound.SoundGroup = soundServiceSfx
	end
	if position then
		local part = new("Part", {
			Name = "Ear",
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Transparency = 1,
			Size = Vector3.one,
			CFrame = CFrame.new(position),
		}, p.world)
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = 60
		sound.RollOffMaxDistance = 520
		sound.Parent = part
		Debris:AddItem(part, 7)
	else
		sound.Parent = SoundService
		Debris:AddItem(sound, 7)
	end
	sound:Play()
end
LiveEventBeats.Sfx = sfx

local function every(p, p2: number, seconds: number, p3: number, callback)
	local lastValue
	table.insert(p.updates, function(_: number, p: number)
		local rounded = math.floor((clock() + seconds) / p2)
		if lastValue == nil then
			lastValue = rounded
			return
		end
		if rounded ~= lastValue then
			local difference = clock() + seconds - rounded * p2
			lastValue = rounded
			if p > 0.55 and difference < 1.2 then
				local success, result = pcall(callback, Random.new(rounded * 7919 % 2147483 + p3), rounded)
				if not success then warn("[LiveEventBeats]", result) end
			end
		end
	end)
end

local function flasher(p)
	local colorCorrectionEffect = new("ColorCorrectionEffect", { Name = "LiveEventBeatLight" }, Workspace.CurrentCamera)
	p.folder.Destroying:Connect(function() colorCorrectionEffect:Destroy() end)
	local currentWhite = white
	local v = 0
	local v2 = 1
	local lastTime = -100
	table.insert(p.updates, function(_: number, p: number)
		local progress = (os.clock() - lastTime) / v2
		local v3 = if progress < 0.12 then progress / 0.12 else math.max(0, 1 - (progress - 0.12) / 0.88) ^ 1.8
		local brightness = if progress > 1 then 0 else v3 * v * p
		colorCorrectionEffect.Brightness = brightness
		colorCorrectionEffect.TintColor = white:Lerp(currentWhite, math.min(1, brightness * 5))
	end)
	return function(color: Color3, p: number, p2: number)
		local now = os.clock()
		currentWhite = color
		v = p
		v2 = p2
		lastTime = now
	end
end
local function quake(p: number, p2: number)
	local localPlayer = Players.LocalPlayer
	if localPlayer:GetAttribute("IsTraining") == true then return end
	pcall(function()
		if game:GetService("GuiService").ReducedMotionEnabled then p = 0 end
	end)
	if p <= 0 then return end
	local startTime = os.clock()
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local progress = (os.clock() - startTime) / p2
		local currentCamera = Workspace.CurrentCamera
		if progress >= 1 or not currentCamera or currentCamera.CameraType ~= Enum.CameraType.Custom then
			renderSteppedConnection:Disconnect()
			return
		end
		local product = p * (1 - progress) ^ 2
		currentCamera.CFrame *= CFrame.new(
			math.noise(os.clock() * 24, 1) * product,
			math.noise(2, os.clock() * 24) * product,
			0
		)
	end)
end
local function floorAt(x: number, z: number)
	local map = Workspace:FindFirstChild("Map")
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { map, Workspace:FindFirstChild("Zones") }
	local raycastResult = Workspace:Raycast(Vector3.new(x, 150, z), Vector3.new(0, -200, 0), raycastParams)
	return if raycastResult then raycastResult.Position.Y else 8
end
local function part(part2, name: string, size: Vector3, cframe: CFrame)
	return new("Part", {
		Name = name,
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Transparency = 1,
		Size = size,
		CFrame = cframe,
	}, part2.world)
end
local function spray(parent, data)
	local particleEmitter = new("ParticleEmitter", {
		Texture = data.tex or t.Sparkle, Rate = data.rate or 0, Lifetime = NumberRange.new(data.l0, data.l1), Speed = NumberRange.new(data.v0, data.v1),
		SpreadAngle = data.spread or Vector2.new(180, 180), Drag = data.drag or 2, Acceleration = Vector3.new(0, data.g or -12, 0),
		Size = data.size, Color = data.color, LightEmission = data.emit or 0.8, LightInfluence = data.lit or 0, Brightness = data.bright
			or 2.4,
		RotSpeed = NumberRange.new(-(data.spin or 100), data.spin or 100), Rotation = NumberRange.new(0, 360),
		Transparency = data.alpha or NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.6, 0.15),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, parent)
	if data.dir then particleEmitter.EmissionDirection = data.dir end
	return particleEmitter
end
local function groundRing(p, vector: Vector3, color: Color3, x: number, duration: number)
	local instance = part(p, "Ring", Vector3.new(4, 0.1, 4), CFrame.new(vector + Vector3.new(0, 0.3, 0)))
	local decal = new(
		"Decal",
		{ Texture = t.Ring, Face = Enum.NormalId.Top, Color3 = color, Transparency = 0.05 },
		instance
	)
	TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = Vector3.new(x, 0.1, x),
	}):Play()
	TweenService:Create(decal, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Transparency = 1,
	}):Play()
	Debris:AddItem(instance, duration + 0.1)
end
local function skyCard(state, image: string, position: Vector3, vector: Vector2, imageColor: Color3, brightness: number)
	local adornee = new("Attachment", { Position = position }, state.anchor)
	local billboardGui = new("BillboardGui", {
		Adornee = adornee,
		Size = UDim2.fromScale(vector.X, vector.Y),
		LightInfluence = 0,
		Brightness = brightness,
		MaxDistance = math.huge,
		AlwaysOnTop = false,
	}, state.folder)
	return billboardGui, new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = image,
		ImageColor3 = imageColor,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ImageTransparency = 1,
	}, billboardGui), adornee
end

local function faller(p, position: Vector3, vector3: Vector3, p2: number, data, callback)
	local instance = part(p, "Faller", Vector3.one, CFrame.new(position))
	local attachment = new("Attachment", {}, instance)
	local attachment0 = new("Attachment", {}, instance)
	local direction = (vector3 - position).Unit
	local list = {}
	for i = 1, 2 do
		list[i] = new("Beam", {
			Attachment0 = attachment0, Attachment1 = attachment, FaceCamera = true, LightEmission = 1, LightInfluence = 0, Texture = t.Meteor,
			TextureMode = Enum.TextureMode.Stretch, TextureLength = 1, TextureSpeed = 0, Segments = 6,
			Width0 = data.w * (i == 1 and 1 or 2.6), Width1 = data.w * (i == 1 and 1 or 2.6), Brightness =
				if i == 1 then 3 else 1,
			Color = ColorSequence.new(data.col, white), Transparency = NumberSequence.new(if i == 1 then 0 else 0.5),
		}, instance)
	end
	local billboardGui = new("BillboardGui", {
		Adornee = attachment,
		Size = UDim2.fromScale(data.w * 2.6, data.w * 2.6),
		LightInfluence = 0,
		Brightness = 2,
		MaxDistance = 2000,
	}, instance)
	new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = t.Glow,
		ImageColor3 = data.col:Lerp(white, 0.5),
		Size = UDim2.fromScale(1, 1),
		ImageTransparency = 0.1,
	}, billboardGui)
	local startTime = os.clock()
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if not instance.Parent then
			renderSteppedConnection:Disconnect()
			return
		end
		local progress = (os.clock() - startTime) / p2
		if progress >= 1 then
			renderSteppedConnection:Disconnect()
			instance:Destroy()
			if p.world.Parent then callback() end
			return
		end
		instance.CFrame = CFrame.new(position:Lerp(vector3, progress ^ 1.25))
		attachment0.Position = -direction * data.len * math.min(1, progress * 4)
	end)
	Debris:AddItem(instance, p2 + 1)
end

local function bolt(p, position: Vector3, vector3: Vector3, color: Color3, p2: number, object: Random)
	local instance = part(p, "Bolt", Vector3.one, CFrame.new(position))
	local beams = {}
	local function chain(vector3: Vector3, vector3_2: Vector3, p: number, max: number, p3: number)
		local result = { vector3 }
		for i = 1, p - 1 do
			local lerped = vector3:Lerp(vector3_2, i / p)
			table.insert(
				result,
				lerped
					+ Vector3.new(
						object:NextNumber(-max, max),
						object:NextNumber(-max, max) * 0.4,
						object:NextNumber(-max, max)
					)
			)
		end
		table.insert(result, vector3_2)
		local attachment0
		for i, v in ipairs(result) do
			local attachment1 = new("Attachment", { Position = v - position }, instance)
			if attachment0 then
				for j = 1, 2 do
					local width0 = p3 * (j == 1 and 1 or 4.5) * (1 - 0.5 * (i / #result))
					table.insert(beams, new("Beam", {
						Attachment0 = attachment0,
						Attachment1 = attachment1,
						FaceCamera = true,
						LightEmission = 1,
						LightInfluence = 0,
						Segments = 1,
						Width0 = width0,
						Width1 = width0 * 0.92,
						Color = ColorSequence.new(if j == 1 then white else color),
						Transparency = NumberSequence.new(if j == 1 then 0 else 0.62),
						Brightness = if j == 1 then 6 else 3,
					}, instance))
				end
			end
			attachment0 = attachment1
		end
		return result
	end
	local result = chain(position, vector3, 9, 11, p2)
	for _ = 1, amount(3, 2, 1) do
		local vector = result[object:NextInteger(3, 7)]
		chain(
			vector,
			vector + Vector3.new(object:NextNumber(-46, 46), object:NextNumber(-60, -26), object:NextNumber(-46, 46)),
			4,
			6,
			p2 * 0.5
		)
	end
	task.spawn(function()
		for _, enabled in ipairs({ true, false, true, true }) do
			for _, beam in ipairs(beams) do
				beam.Enabled = enabled
			end
			task.wait(0.055)
		end
		for _ = 1, 5 do
			for _, beam in ipairs(beams) do
				beam.Brightness *= 0.55
				beam.Width0 *= 0.75
				beam.Width1 *= 0.75
			end
			task.wait(0.03)
		end
		instance:Destroy()
	end)
	Debris:AddItem(instance, 1)
end

local function rubble(p, position: Vector3, color: Color3, count: number, p2: number, object: Random)
	local list = {}
	for i = 1, count do
		local x = object:NextNumber(1, 2.8)
		local stone = part(
			p,
			"Stone",
			Vector3.new(x, x * object:NextNumber(0.6, 1), x * object:NextNumber(0.7, 1.1)),
			CFrame.new(position)
		)
		stone.Transparency = 0
		stone.Color = color:Lerp(Color3.new(0, 0, 0), object:NextNumber(0, 0.4))
		stone.Material = Enum.Material.Slate
		local angle = object:NextNumber(0, 6.28)
		list[i] = {
			p = stone,
			v = Vector3.new(
				math.cos(angle) * object:NextNumber(10, 34),
				object:NextNumber(26, 58),
				math.sin(angle) * object:NextNumber(10, 34)
			)
				* p2,
			r = Vector3.new(object:NextNumber(-9, 9), object:NextNumber(-9, 9), object:NextNumber(-9, 9)),
			s = stone.Size,
		}
	end
	local startTime = os.clock()
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime
		if elapsed > 1.8 or not p.world.Parent then
			renderSteppedConnection:Disconnect()
			for _, item in ipairs(list) do
				item.p:Destroy()
			end
			return
		end
		for _, item in ipairs(list) do
			local position2 = position + item.v * elapsed + Vector3.new(0, -46 * elapsed * elapsed, 0)
			if position2.Y < position.Y - 1 then
				position2 = Vector3.new(position2.X, position.Y - 1, position2.Z)
			end
			item.p.CFrame = CFrame.new(position2)
				* CFrame.Angles(item.r.X * elapsed, item.r.Y * elapsed, item.r.Z * elapsed)
			if elapsed > 1.2 then
				item.p.Size = item.s * math.max(0.02, 1 - (elapsed - 1.2) / 0.6)
			end
		end
	end)
end

function LiveEventBeats.CelestialNight(self, _)
	self.skyFade = 1
	local fn = flasher(self)
	local function fn2(object: Random)
		local x = object:NextNumber(-80, 80)
		local z = object:NextNumber(-70, 96)
		local result = floorAt(x, z)
		local color = ({
			fromRGB(120, 255, 220),
			fromRGB(150, 210, 255),
			fromRGB(214, 170, 255),
			fromRGB(255, 236, 170),
		})[object:NextInteger(1, 4)]
		local vector3 = Vector3.new(x, result + 0.5, z)
		faller(
			self,
			vector3 + Vector3.new(object:NextNumber(-90, 90), 240, object:NextNumber(-120, -30)),
			vector3,
			1.15,
			{ col = color, w = 5, len = 60 },
			function()
				sfx("star", 0.5, object:NextNumber(0.94, 1.08), vector3, self)
				local adornee = part(self, "Star", Vector3.one, CFrame.new(vector3 + Vector3.new(0, 1.5, 0)))
				local colorSequence = ColorSequence.new(white, color)
				spray(adornee, {
					l0 = 0.8,
					l1 = 1.6,
					v0 = 12,
					v1 = 30,
					size = NumberSequence.new(1.7, 0),
					color = colorSequence,
					g = -18,
				}):Emit(amount(42, 20, 8))
				local particleEmitter = spray(adornee, {
					tex = t.Sparkle,
					rate = amount(14, 7, 0),
					l0 = 1,
					l1 = 1.8,
					v0 = 3,
					v1 = 7,
					spread = Vector2.new(24, 24),
					size = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.3, 0.9),
						NumberSequenceKeypoint.new(1, 0),
					}),
					color = colorSequence,
					g = 2,
					drag = 0.4,
				})
				groundRing(self, vector3, color, 46, 0.9)
				local billboardGui = new("BillboardGui", {
					Adornee = adornee,
					Size = UDim2.fromScale(9, 9),
					LightInfluence = 0,
					Brightness = 2.4,
					MaxDistance = 900,
				}, adornee)
				local imageLabel = new("ImageLabel", {
					BackgroundTransparency = 1,
					Image = t.Star,
					ImageColor3 = color:Lerp(white, 0.45),
					Size = UDim2.fromScale(1, 1),
				}, billboardGui)
				local pointLight = new(
					"PointLight",
					{ Color = color, Range = 34, Brightness = 5, Shadows = false },
					adornee
				)
				TweenService:Create(pointLight, TweenInfo.new(3.4), { Brightness = 0 }):Play()
				TweenService:Create(
					billboardGui,
					TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 5, true),
					{ Size = UDim2.fromScale(6, 6) }
				):Play()
				TweenService:Create(
					imageLabel,
					TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 2.6),
					{ ImageTransparency = 1 }
				):Play()
				TweenService:Create(
					adornee,
					TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 2.4),
					{
						CFrame = CFrame.new(vector3 + Vector3.new(0, 16, 0)),
					}
				):Play()
				task.delay(2.4, function()
					if particleEmitter.Parent then particleEmitter.Enabled = false end
				end)
				Debris:AddItem(adornee, 4)
			end
		)
	end

	every(self, amount(5, 8, 12), 0, 11, fn2)

	local attachment0 = new("Attachment", {}, self.anchor)
	local attachment1 = new("Attachment", {}, self.anchor)
	local list = {}
	for i = 1, 3 do
		list[i] = new("Beam", {
			Attachment0 = attachment0, Attachment1 = attachment1, FaceCamera = true, LightEmission = 1, LightInfluence = 0, Texture = t.Meteor,
			TextureMode = Enum.TextureMode.Stretch, TextureLength = 1, TextureSpeed = 0, Segments = 10, Brightness = 0,
			Width0 = ({ 26, 74, 150 })[i], Width1 = ({ 26, 74, 150 })[i], Transparency = NumberSequence.new(({
				0,
				0.35,
				0.7,
			})[i]),
			Color = ColorSequence.new(
				({ fromRGB(150, 255, 236), fromRGB(90, 200, 255), fromRGB(120, 110, 255) })[i],
				white
			),
		}, self.anchor)
	end
	local _, guiObject, adornee = skyCard(
		self, t.Glow, Vector3.new(0, 300, -400), Vector2.new(150, 150), fromRGB(190, 255, 244), 2.6
	)
	local lastTime = -100
	local sign = 1
	every(self, 24, 9, 5, function(_, p)
		lastTime = os.clock()
		sign = if p % 2 == 0 then 1 else -1
		fn(fromRGB(170, 255, 236), 0.05, 5)
	end)
	table.insert(self.updates, function(_: number, p: number)
		local progress = (os.clock() - lastTime) / 7
		local v
		if progress > 0 and progress < 1 then
			v = smooth(progress * 6) * smooth((1 - progress) * 5)
		else
			v = 0
		end
		if v <= 0 then
			if guiObject.ImageTransparency < 1 then
				guiObject.ImageTransparency = 1
				for _, item in ipairs(list) do
					item.Brightness = 0
				end
			end
			return
		end
		local function at(x: number): Vector3
			local angle = sign * (x * 2.5 + -1.25)
			local angle2 = math.rad(48 - math.abs(x - 0.35) * 16)
			return Vector3.new(
				math.sin(angle) * math.cos(angle2),
				math.sin(angle2),
				-math.cos(angle) * math.cos(angle2)
			)
				* 440
		end
		attachment1.Position = at(progress)
		attachment0.Position = at(progress - 0.24)
		adornee.Position = at(progress)
		guiObject.ImageTransparency = 1 - v * 0.95 * p
		for i, item in ipairs(list) do
			item.Brightness = v * p * ({ 3.4, 2, 1.2 })[i]
		end
	end)
end

function LiveEventBeats.BlackHole(self, data)
	self.skyFade = 0.85
	local dir, c, rs = data.dir, data.C, data.rs
	local fn = flasher(self)
	local v = 0
	local lastTime = -100

	local billboardGui, guiObject = skyCard(
		self,
		t.Swirl,
		c + dir * 60,
		Vector2.new(rs * 8.6, rs * 8.6),
		fromRGB(150, 84, 255),
		1.7
	)
	local billboardGui2, guiObject2 = skyCard(
		self,
		t.Swirl,
		c + dir * 40,
		Vector2.new(rs * 6.2, rs * 6.2),
		fromRGB(255, 138, 52),
		2.2
	)
	local _, guiObject3 = skyCard(
		self,
		t.Swirl,
		c + dir * 20,
		Vector2.new(rs * 4.4, rs * 4.4),
		fromRGB(255, 226, 160),
		2.6
	)
	local billboardGui3, guiObject4 = skyCard(
		self,
		t.Glow,
		c + dir * 80,
		Vector2.new(rs * 7, rs * 7),
		fromRGB(255, 130, 60),
		1.6
	)
	table.insert(self.updates, function(p: number, p2: number)
		v = math.max(0, v - 0.0125)
		local product = v * v
		guiObject.Rotation = -p * 4 % 360
		guiObject2.Rotation = -p * 8 % 360
		guiObject3.Rotation = -p * 15 % 360
		guiObject.ImageTransparency = 1 - p2 * (product * 0.3 + 0.62)
		guiObject2.ImageTransparency = 1 - p2 * (product * 0.4 + 0.6)
		guiObject3.ImageTransparency = 1 - p2 * (product * 0.5 + 0.42)
		guiObject4.ImageTransparency = 1 - p2 * (product * 0.5 + 0.3)
		local v2 = product * 0.12 + 1
		billboardGui2.Size = UDim2.fromScale(rs * 6.2 * v2, rs * 6.2 * v2)
		billboardGui.Size = UDim2.fromScale(rs * 8.6 * (2 - v2), rs * 8.6 * (2 - v2))
		billboardGui3.Size = UDim2.fromScale(rs * 7 * v2, rs * 7 * v2)
	end)
	local count = amount(26, 12, 0)
	local random = Random.new(77)
	local list = {}
	local parts = {}
	local cframes = {}
	local unit = dir:Cross(Vector3.yAxis).Unit
	local unit2 = unit:Cross(dir).Unit
	for i = 1, count do
		local x = random:NextNumber(1.2, 4.4)
		local flag = i % 5 == 0
		local part2 = part(
			self,
			"Pulled",
			Vector3.new(x, x * random:NextNumber(0.5, 1), x * random:NextNumber(0.7, 1.2)),
			CFrame.new(0, -200, 0)
		)
		part2.Transparency = 0
		part2.Material = if flag then Enum.Material.Neon else Enum.Material.Slate
		if flag then
			part2.Color = fromRGB(255, 120, 40)
		else
			part2.Color = fromRGB(74, 62, 92):Lerp(fromRGB(38, 30, 48), random:NextNumber())
		end
		local angle = random:NextNumber(0, 2 * math.pi)
		local number = random:NextNumber(58, 128)
		list[i] = {
			p = part2,
			size = part2.Size,
			from = Vector3.new(math.cos(angle) * number * 0.82, 6, 46 + math.sin(angle) * number),
			ph = i / count + random:NextNumber(0, 0.03),
			a = angle,
			rx = random:NextNumber(-2, 2),
			ry = random:NextNumber(-2, 2),
			period = random:NextNumber(11, 16),
			dead = 0,
		}
		local cframe = part2.CFrame
		parts[i] = part2
		cframes[i] = cframe
	end
	table.insert(self.updates, function(p: number, p2: number)
		if count == 0 then return end
		for i, item in ipairs(list) do
			local remainder = (p / item.period + item.ph) % 1
			local v = remainder ^ 1.7
			local position = item.from
				+ Vector3.new(0, 150 * v, 0)
				+ dir * (300 * remainder ^ 2.6)
				+ (unit * math.cos(item.a + remainder * 7) + unit2 * math.sin(item.a + remainder * 7))
					* (10 + 34 * remainder)
					* smooth(remainder * 3)
			cframes[i] = CFrame.new(position) * CFrame.Angles(p * item.rx, p * item.ry, 0)
			local v2 = remainder * 9
			local product = smooth(v2) * smooth((1 - remainder) * 4) * smooth(p2 * 1.6)
			if math.abs(product - item.dead) > 0.04 or product < 0.02 and item.dead ~= 0 then
				item.dead = if product < 0.02 then 0 else product
				item.p.Size = item.size * math.max(0.01, product)
			end
		end
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end)

	local parent = part(self, "FloorDust", Vector3.new(180, 1, 150), CFrame.new(0, 9, 46))
	local particleEmitter = spray(parent, {
		tex = t.Glow,
		rate = amount(26, 12, 4),
		l0 = 2.4,
		l1 = 4,
		v0 = 4,
		v1 = 10,
		spread = Vector2.new(12, 12),
		size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.25, 0.55),
			NumberSequenceKeypoint.new(1, 0),
		}),
		color = ColorSequence.new(fromRGB(255, 190, 110), fromRGB(190, 110, 255)),
		g = 7,
		drag = 0.2,
		dir = Enum.NormalId.Top,
		bright = 3,
	})
	particleEmitter.Shape = Enum.ParticleEmitterShape.Box

	local billboardGui4, guiObject5 = skyCard(
		self,
		t.Ring,
		c - dir * 6,
		Vector2.new(rs, rs),
		fromRGB(255, 206, 140),
		2.4
	)
	local lastTime2 = -100
	local function rim(object: Random)
		local angle = object:NextNumber(0, 6.28)
		local sum = unit * math.cos(angle) + unit2 * math.sin(angle)
		local sum2 = unit * math.cos(angle + 0.9) + unit2 * math.sin(angle + 0.9)
		local position = Workspace.CurrentCamera.CFrame.Position
		bolt(
			self,
			position + c - dir * 12 + sum * rs * 1.12,
			position + c - dir * 12 + sum2 * rs * 1.5,
			fromRGB(255, 150, 70),
			2.4,
			object
		)
	end
	every(self, 10, 0, 21, function(object, p)
		lastTime2 = os.clock()
		v = 1

		sfx("pulse", 0.5)
		fn(fromRGB(255, 170, 96), 0.07, 1.6)
		quake(0.55, 0.7)
		particleEmitter:Emit(amount(70, 30, 10))
		if tier() ~= "perf" then
			rim(object)
			task.delay(0.12, rim, object)
		end
		if p % 3 == 0 then task.delay(2, function() lastTime = os.clock() end) end
	end)
	table.insert(self.updates, function(_: number, p: number)
		local progress = (os.clock() - lastTime2) / 1.9
		if progress >= 0 and progress < 1 then
			local product = rs * (2 + 13 * (1 - (1 - progress) ^ 2.4))
			billboardGui4.Size = UDim2.fromScale(product, product)
			guiObject5.ImageTransparency = 1 - p * 0.85 * (1 - progress) ^ 1.5
		elseif guiObject5.ImageTransparency < 1 then
			guiObject5.ImageTransparency = 1
		end
	end)

	local billboardGui5, guiObject6, attachment1 = skyCard(
		self, t.Star, c, Vector2.new(70, 70), fromRGB(190, 230, 255), 3
	)
	local attachment0 = new("Attachment", {}, self.anchor)
	local beam = new("Beam", {
		Attachment0 = attachment0,
		Attachment1 = attachment1,
		FaceCamera = true,
		LightEmission = 1,
		LightInfluence = 0,
		Texture = t.Meteor,
		TextureMode = Enum.TextureMode.Stretch,
		TextureLength = 1,
		TextureSpeed = 0,
		Segments = 16,
		Width0 = 40,
		Width1 = 40,
		Brightness = 0,
		Color = ColorSequence.new(fromRGB(110, 170, 255), white),
	}, self.anchor)
	local list2 = {}
	for i = -1, 1, 2 do
		local attachment0_2 = new("Attachment", { Position = c - dir * 4 }, self.anchor)
		local attachment1_2 = new("Attachment", { Position = c + unit2 * i * rs * 4 }, self.anchor)
		table.insert(list2, {
			a = attachment1_2,
			s = i,
			b = new("Beam", {
				Attachment0 = attachment0_2, Attachment1 = attachment1_2, FaceCamera = true, LightEmission = 1, LightInfluence = 0, Texture = t.Ray,
				TextureMode = Enum.TextureMode.Stretch, TextureLength = 1, TextureSpeed = 0, Segments = 12, Width0 = rs
					* 0.5,
				Width1 = rs * 1.5, Brightness = 0,
				Color = ColorSequence.new(white, fromRGB(130, 170, 255)), Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.6, 0.3),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}, self.anchor),
		})
	end
	local flag = false
	table.insert(self.updates, function(_: number, p: number)
		local elapsed = os.clock() - lastTime
		if elapsed > 9 or elapsed < 0 then return end
		local clamp01_2 = clamp01(elapsed / 5)
		local function at(x: number)
			local product = rs * ((1 - x) ^ 0.8 * 5.4 + 1.02)
			local angle = x ^ 1.7 * 9.5 + 0.6
			return c
				- dir * (math.sin(angle) * 30)
				+ unit * math.cos(angle) * product
				+ unit2 * math.sin(angle) * product * 0.62
		end
		if clamp01_2 < 1 then
			flag = false
			attachment1.Position = at(clamp01_2)
			attachment0.Position = at(math.max(0, clamp01_2 - 0.09))
			local v2 = (1 - clamp01_2 * 0.55) * 90
			billboardGui5.Size = UDim2.fromScale(v2, v2)
			local progress = elapsed / 0.8
			guiObject6.ImageTransparency = 1 - p * smooth(progress)
			guiObject6.Rotation += 2
			beam.Brightness = p * 3 * smooth(elapsed / 0.8)
			beam.Width0, beam.Width1 = (1 - clamp01_2 * 0.4) * 40, (1 - clamp01_2 * 0.4) * 40
			return
		end
		if not flag then
			flag = true
			v = 1.5
			lastTime2 = os.clock()
			sfx("holeopen", 0.42, 1.25)
			fn(fromRGB(190, 214, 255), 0.12, 1.8)
			quake(0.9, 0.9)
		end
		guiObject6.ImageTransparency = 1
		beam.Brightness = 0
		local value = (elapsed - 5) / 3
		for _, item in ipairs(list2) do
			item.a.Position = c + unit2 * item.s * rs * ((1 - (1 - clamp01(value * 3)) ^ 3) * 5.5 + 1)
			item.b.Brightness = p * 5 * clamp01(value * 12) * (1 - clamp01(value)) ^ 1.4
		end
	end)
end

function LiveEventBeats.AstralStorm(self, _)
	self.skyFade = 0.9
	local fn = flasher(self)
	every(self, amount(3.6, 5.5, 10), 0, 31, function(object)
		local sign = if object:NextNumber() < 0.5 then -1 else 1
		local x = sign * object:NextNumber(50, 118)
		local z = object:NextNumber(-190, 60)
		local y = floorAt(x, z)
		local vector3 = Vector3.new(x, y, z)
		local color = if object:NextNumber() < 0.5 then fromRGB(176, 110, 255) else fromRGB(90, 190, 255)
		bolt(
			self,
			vector3 + Vector3.new(object:NextNumber(-50, 50), 230, object:NextNumber(-60, 20)),
			vector3,
			color,
			1.5,
			object
		)
		fn(color:Lerp(white, 0.5), 0.1, 0.55)
		sfx(object:NextNumber() < 0.5 and "bolt1" or "bolt2", 0.6, object:NextNumber(0.8, 1), vector3, self)
		local parent = part(self, "Strike", Vector3.one, CFrame.new(vector3 + Vector3.yAxis))
		spray(parent, {
			l0 = 0.4,
			l1 = 1,
			v0 = 24,
			v1 = 60,
			size = NumberSequence.new(1.8, 0),
			color = ColorSequence.new(white, color),
			g = -40,
		}):Emit(amount(36, 16, 6))
		local pointLight = new("PointLight", { Color = color, Range = 60, Brightness = 10, Shadows = false }, parent)
		TweenService:Create(pointLight, TweenInfo.new(0.7), { Brightness = 0 }):Play()
		groundRing(self, vector3, color, 50, 0.7)
		Debris:AddItem(parent, 1.4)
	end)
	every(self, amount(6, 9, 15), 3, 41, function(object)
		local number = object:NextNumber()
		local flag, flag2 = number < 0.15, number > 0.45
		local x
		if flag or flag2 then
			x = object:NextNumber(-30, 30)
		else
			x = (object:NextNumber() < 0.5 and -1 or 1) * object:NextNumber(58, 92)
		end
		local z
		if flag then
			z = object:NextNumber(118, 150)
		elseif flag2 then
			z = object:NextNumber(-190, -50)
		else
			z = object:NextNumber(-150, 40)
		end
		local y = floorAt(x, z)
		local vector3 = Vector3.new(x, y, z)
		local color = ({ fromRGB(255, 140, 60), fromRGB(190, 110, 255), fromRGB(90, 200, 255) })[object:NextInteger(1, 3)]
		faller(
			self,
			vector3 + Vector3.new(-math.sign(x) * object:NextNumber(60, 150), 260, object:NextNumber(-160, -60)),
			vector3,
			1.35,
			{ col = color, w = 15, len = 130 },
			function()
				sfx("meteor", 0.75, object:NextNumber(0.92, 1.05), vector3, self)
				fn(color:Lerp(white, 0.4), 0.1, 0.9)
				quake(0.8, 0.6)
				local parent = part(self, "Impact", Vector3.one, CFrame.new(vector3 + Vector3.new(0, 2, 0)))
				spray(parent, {
					l0 = 0.6,
					l1 = 1.4,
					v0 = 30,
					v1 = 80,
					size = NumberSequence.new(2.6, 0),
					color = ColorSequence.new(white, color),
					g = -44,
				}):Emit(amount(60, 26, 8))
				spray(parent, {
					tex = t.Glow,
					l0 = 0.3,
					l1 = 0.4,
					v0 = 0,
					v1 = 0,
					size = NumberSequence.new(16, 80),
					color = ColorSequence.new(color:Lerp(white, 0.4)),
					g = 0,
					bright = 2,
				}):Emit(1)
				spray(parent, {
					tex = t.Glow,
					l0 = 1.2,
					l1 = 2.2,
					v0 = 8,
					v1 = 20,
					size = NumberSequence.new(7, 20),
					color = ColorSequence.new(fromRGB(92, 78, 112)),
					emit = 0.1,
					lit = 0.6,
					bright = 1,
					g = 3,
					drag = 2.5,
					alpha = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) }),
				}):Emit(amount(14, 6, 0))
				local particleEmitter = spray(parent, {
					tex = t.Glow,
					rate = amount(22, 9, 0),
					l0 = 1,
					l1 = 2,
					v0 = 6,
					v1 = 14,
					spread = Vector2.new(30, 30),
					size = NumberSequence.new(0.9, 0),
					color = ColorSequence.new(color),
					g = 6,
					drag = 0.6,
					bright = 3,
				})
				task.delay(2.2, function()
					if particleEmitter.Parent then particleEmitter.Enabled = false end
				end)
				local pointLight = new(
					"PointLight",
					{ Color = color, Range = 60, Brightness = 12, Shadows = false },
					parent
				)
				TweenService:Create(pointLight, TweenInfo.new(3), { Brightness = 0 }):Play()
				groundRing(self, vector3, color, 110, 1.1)
				groundRing(self, vector3, white, 60, 0.6)
				rubble(self, vector3, fromRGB(86, 74, 104), amount(12, 6, 0), 1, object)
				Debris:AddItem(parent, 4.4)
			end
		)
	end)
end

function LiveEventBeats.DivineAwakening(self, p)
	self.skyFade = 1
	local c, dir = p.C, p.dir
	local startTime = os.clock()
	local fn = flasher(self)
	local billboardGui, guiObject = skyCard(
		self,
		t.Wings,
		c + dir * 26,
		Vector2.new(10, 10),
		fromRGB(255, 226, 150),
		2.6
	)
	local billboardGui2, guiObject2 = skyCard(
		self,
		t.Wings,
		c + dir * 40,
		Vector2.new(10, 10),
		fromRGB(255, 176, 84),
		1.8
	)
	table.insert(self.updates, function(p: number, p2: number)
		local elapsed = os.clock() - startTime
		local remaining = 1 - (1 - clamp01((elapsed - 5) / 3.5)) ^ 3
		local sin = math.sin(p * 1.15)
		local product = (remaining * 0.68 + 0.32) * (sin * 0.055 + 1)
		local product2 = (remaining * 0.25 + 0.75) * (1 - sin * 0.05)
		billboardGui.Size = UDim2.fromScale(product * 1040, product2 * 660)
		billboardGui2.Size = UDim2.fromScale(product * 1240 * (sin * 0.02 + 1), product2 * 780)
		guiObject.ImageTransparency = 1 - p2 * 0.86 * remaining
		guiObject2.ImageTransparency = 1 - p2 * 0.42 * remaining
	end)
	every(self, amount(6.5, 9, 13), 0, 51, function(object)
		local x = object:NextNumber(-78, 78)
		local z = object:NextNumber(-60, 96)
		local y = floorAt(x, z)
		local vector3 = Vector3.new(x, y, z)
		local instance = part(self, "Pillar", Vector3.one, CFrame.new(vector3 + Vector3.yAxis))
		local attachment0 = new("Attachment", { Position = Vector3.new(0, 260, 0) }, instance)
		local attachment1 = new("Attachment", {}, instance)
		local beams = {}
		for i = 1, 3 do
			beams[i] = new("Beam", {
				Attachment0 = attachment0, Attachment1 = attachment1, FaceCamera = true, LightEmission = 1, LightInfluence = 0, Segments = 12,
				Texture = if i == 3 then t.Ray else "", TextureMode = Enum.TextureMode.Stretch, TextureLength = 1, TextureSpeed = 0, Width0 = 0,
				Width1 = 0, Brightness = ({ 5, 2.2, 3 })[i],
				Color = ColorSequence.new(
					fromRGB(255, 214, 120),
					({ white, fromRGB(255, 214, 120), fromRGB(255, 240, 200) })[i]
				),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.35, ({ 0.3, 0.75, 0.3 })[i]),
					NumberSequenceKeypoint.new(1, ({ 0.05, 0.6, 0.2 })[i]),
				}),
			}, instance)
		end
		sfx("pillar", 0.5, object:NextNumber(0.95, 1.06), vector3, self)
		fn(fromRGB(255, 226, 160), 0.05, 1.4)
		groundRing(self, vector3, fromRGB(255, 224, 140), 70, 1.2)
		local particleEmitter = spray(instance, {
			rate = amount(30, 13, 0),
			l0 = 1.2,
			l1 = 2.4,
			v0 = 9,
			v1 = 22,
			spread = Vector2.new(20, 20),
			size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.2, 1.3),
				NumberSequenceKeypoint.new(1, 0),
			}),
			color = ColorSequence.new(white, fromRGB(255, 206, 96)),
			g = 4,
			drag = 0.3,
		})
		local pointLight = new(
			"PointLight",
			{ Color = fromRGB(255, 214, 130), Range = 46, Brightness = 0, Shadows = false },
			instance
		)
		local startTime = os.clock()
		local renderSteppedConnection
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if not instance.Parent then
				renderSteppedConnection:Disconnect()
				return
			end
			local elapsed = os.clock() - startTime
			local progress = elapsed / 0.35
			local product = smooth(progress) * (1 - smooth((elapsed - 2.3) / 1.1))
			local v = math.sin(elapsed * 21) * 0.06 + 1
			for i, beam in ipairs(beams) do
				local width1 = ({ 5, 17, 24 })[i] * product * v
				beam.Width0 = width1 * 1.6
				beam.Width1 = width1
			end
			pointLight.Brightness = product * 7
			if elapsed > 2.3 then particleEmitter.Enabled = false end
			if elapsed > 4.6 then
				renderSteppedConnection:Disconnect()
				instance:Destroy()
			end
		end)
	end)
	local rate = amount(7, 3, 0)
	if rate > 0 then
		local parent = part(self, "Feathers", Vector3.new(120, 4, 120), CFrame.new(0, 60, 40))
		local particleEmitter = spray(parent, {
			tex = t.Feather, rate = rate, l0 = 7, l1 = 10, v0 = 2, v1 = 4, spread = Vector2.new(30, 30), size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.1, 1.5),
				NumberSequenceKeypoint.new(1, 1.2),
			}),
			color = ColorSequence.new(fromRGB(255, 250, 232), fromRGB(255, 226, 168)), g = -0.9, drag = 0.35, emit = 0.35, lit = 0.3, bright = 1.6,
			spin = 55, dir = Enum.NormalId.Bottom,
			alpha = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.08, 0.05),
				NumberSequenceKeypoint.new(0.85, 0.1),
				NumberSequenceKeypoint.new(1, 1),
			}),
		})
		particleEmitter.Shape = Enum.ParticleEmitterShape.Box
		particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		table.insert(self.updates, function(_: number, p: number)
			local cframe = Workspace.CurrentCamera.CFrame
			local product = cframe.LookVector * Vector3.new(1, 0, 1)
			parent.CFrame = CFrame.new(cframe.Position + Vector3.new(0, 26, 0) + product * 44)
			particleEmitter.Enabled = p > 0.6
		end)
	end
end

function LiveEventBeats.Mist(p)
	local rate = amount(5, 2.2, 0)
	if rate <= 0 then return nil end
	local part2 = part(p, "Mist", Vector3.new(120, 1.5, 120), CFrame.new(0, 10, 50))
	local particleEmitter = spray(part2, {
		tex = t.Mist, l0 = 4.5, l1 = 7, v0 = 0.2, v1 = 0.8, spread = Vector2.new(180, 180), size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 15),
			NumberSequenceKeypoint.new(1, 27),
		}),
		color = ColorSequence.new(fromRGB(226, 240, 255)), g = 0.1, drag = 0.5, emit = 0.15, lit = 0.75, bright = 1, spin = 0,
		alpha = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.25, 0.72),
			NumberSequenceKeypoint.new(0.7, 0.78),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})
	particleEmitter.Shape = Enum.ParticleEmitterShape.Box
	particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	particleEmitter.Rotation = NumberRange.new(0, 0)
	particleEmitter.WindAffectsDrag = true
	return { part = part2, e = particleEmitter, rate = rate }
end

return LiveEventBeats