local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PetAnimator = require(Shared:WaitForChild("PetAnimator"))
local RiftAura = require(Shared:WaitForChild("RiftAura"))
local IMG = RiftAura.IMG
local success, UIFeedback = pcall(require, Shared:WaitForChild("UIFeedback"))

local LocalPlayer = Players.LocalPlayer

local color = Color3.fromRGB(150, 70, 255)
local color2 = Color3.fromRGB(205, 150, 255)
local color3 = Color3.fromRGB(190, 140, 255)
local color4 = Color3.fromRGB(255, 248, 255)

local function NS(...): NumberSequence
	local args = { ... }
	local numberSequenceKeypoints = {}
	for i = 1, #args, 2 do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(args[i], args[i + 1]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function CS(a: Color3, b: Color3): ColorSequence
	return ColorSequence.new(a, b)
end
local function corner(parent, offset: number)
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, offset)
	uiCorner.Parent = parent
end

local function fxPart(name: string, size: Vector3, cframe: CFrame, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Parent = parent
	return part
end

local function openRiftVault()
	local controllers = LocalPlayer:WaitForChild("PlayerScripts"):FindFirstChild("Controllers")
	local robuxShopController = controllers and controllers:FindFirstChild("RobuxShopController")
	local robuxShopApi = robuxShopController and robuxShopController:FindFirstChild("RobuxShopApi")
	if not robuxShopApi or not robuxShopApi:IsA("BindableFunction") then return end
	task.spawn(function()
		pcall(function() robuxShopApi:Invoke("Open") end)
		task.wait(0.05)
		pcall(function() robuxShopApi:Invoke("Jump", "Featured") end)
	end)
end

local statesByModel = {}

local function buildPromptGui(state, proximityPrompt)
	local parent = proximityPrompt.Parent
	local riftShrinePrompt = Instance.new("BillboardGui")
	riftShrinePrompt.Name = "RiftShrinePrompt"
	riftShrinePrompt.Adornee = parent
	riftShrinePrompt.AlwaysOnTop = true
	riftShrinePrompt.LightInfluence = 0
	riftShrinePrompt.Size = UDim2.fromOffset(250, 74)
	riftShrinePrompt.StudsOffset = Vector3.new(0, 3.5, 0)
	riftShrinePrompt.MaxDistance = 60
	riftShrinePrompt.Enabled = false
	riftShrinePrompt.ResetOnSpawn = false
	riftShrinePrompt.Active = true
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)
	frame.Parent = riftShrinePrompt
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0.6
	uiScale.Parent = frame
	local button = Instance.new("TextButton")
	button.Name = "Button"
	button.AutoButtonColor = false
	button.Text = ""
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Position = UDim2.fromScale(0.5, 0.5)
	button.Size = UDim2.fromOffset(236, 60)
	button.BackgroundColor3 = Color3.new(1, 1, 1)
	button.Parent = frame
	corner(button, 16)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 84, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(96, 40, 200)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 16, 112)),
	})
	uiGradient.Parent = button
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 3
	uiStroke.Color = Color3.fromRGB(20, 8, 40)
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = button

	local frame2 = Instance.new("Frame")
	frame2.BackgroundTransparency = 1
	frame2.Size = UDim2.new(1, -6, 1, -6)
	frame2.Position = UDim2.fromOffset(3, 3)
	frame2.Parent = button
	corner(frame2, 13)
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.Thickness = 1.5
	uiStroke2.Color = Color3.fromRGB(230, 200, 255)
	uiStroke2.Transparency = 0.45
	uiStroke2.Parent = frame2
	local frame3 = Instance.new("Frame")
	frame3.BackgroundColor3 = Color3.new(1, 1, 1)
	frame3.Size = UDim2.new(1, 0, 1, 0)
	frame3.BorderSizePixel = 0
	frame3.Parent = button
	corner(frame3, 16)
	local uiGradient2 = Instance.new("UIGradient")
	uiGradient2.Rotation = 90
	uiGradient2.Transparency = NS(0, 0.72, 0.45, 0.94, 0.46, 1, 1, 1)
	uiGradient2.Parent = frame3

	local frame4 = Instance.new("Frame")
	frame4.BackgroundColor3 = Color3.new(1, 1, 1)
	frame4.Size = UDim2.fromScale(1, 1)
	frame4.BorderSizePixel = 0
	frame4.ZIndex = 3
	frame4.Parent = button
	corner(frame4, 16)
	local uiGradient3 = Instance.new("UIGradient")
	uiGradient3.Rotation = 20
	uiGradient3.Transparency = NS(0, 1, 0.42, 1, 0.5, 0.55, 0.58, 1, 1, 1)
	uiGradient3.Offset = Vector2.new(-1.2, 0)
	uiGradient3.Parent = frame4

	local key = Instance.new("TextLabel")
	key.Name = "Key"
	key.AnchorPoint = Vector2.new(0, 0.5)
	key.Position = UDim2.new(0, 10, 0.5, 0)
	key.Size = UDim2.fromOffset(40, 40)
	key.BackgroundColor3 = Color3.fromRGB(245, 236, 255)
	key.Font = Enum.Font.FredokaOne
	key.TextSize = 24
	key.TextColor3 = Color3.fromRGB(70, 28, 150)
	key.Text = "E"
	key.ZIndex = 4
	key.Parent = button
	corner(key, 10)
	local uiStroke3 = Instance.new("UIStroke")
	uiStroke3.Thickness = 2
	uiStroke3.Color = Color3.fromRGB(20, 8, 40)
	uiStroke3.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke3.Parent = key
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Position = UDim2.fromOffset(58, 0)
	textLabel.Size = UDim2.new(1, -66, 1, 0)
	textLabel.Font = Enum.Font.FredokaOne
	textLabel.TextSize = 25
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.Text = "VIEW RIFT EGG"
	textLabel.ZIndex = 4
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.Parent = button
	local uiStroke4 = Instance.new("UIStroke")
	uiStroke4.Thickness = 2.5
	uiStroke4.Color = Color3.fromRGB(26, 8, 56)
	uiStroke4.Parent = textLabel
	riftShrinePrompt.Parent = LocalPlayer:WaitForChild("PlayerGui")
	state.promptGui = riftShrinePrompt

	local function setKey()
		local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
		local result = require(game:GetService("ReplicatedStorage").Shared.PadKit).On()
		key.Text = v and "👆" or result and "X" or "E"
	end
	local count = 0
	local function pop(scale: number, duration: number)
		TweenService:Create(uiScale, TweenInfo.new(duration, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = scale,
		}):Play()
	end
	table.insert(state.conns, proximityPrompt.PromptShown:Connect(function()
		setKey()
		riftShrinePrompt.Enabled = true
		uiScale.Scale = 0.6
		pop(1, 0.22)
		uiGradient3.Offset = Vector2.new(-1.2, 0)
		TweenService:Create(uiGradient3, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Offset = Vector2.new(1.2, 0),
		}):Play()
	end))
	table.insert(state.conns, proximityPrompt.PromptHidden:Connect(function()
		local tween = TweenService:Create(uiScale, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Scale = 0.6,
		})
		tween:Play()
		tween.Completed:Connect(function()
			if uiScale.Scale <= 0.61 then riftShrinePrompt.Enabled = false end
		end)
	end))
	local function activate()
		TweenService:Create(uiScale, TweenInfo.new(0.06), { Scale = 0.93 }):Play()
		task.delay(0.07, function() pop(1, 0.16) end)
		if success and UIFeedback and UIFeedback.Play then pcall(UIFeedback.Play, "Click") end
		openRiftVault()
	end
	table.insert(state.conns, proximityPrompt.Triggered:Connect(activate))
	table.insert(state.conns, button.Activated:Connect(function() activate() end))
	table.insert(state.conns, button.MouseEnter:Connect(function()
		count += 1
		pop(1.06, 0.12)
	end))
	table.insert(state.conns, button.MouseLeave:Connect(function() pop(1, 0.12) end))
end

local function attach(model)
	if statesByModel[model] then return end
	local root = model:WaitForChild("Root", 10)
	if not root then return end
	local shrineScale = tonumber(model:GetAttribute("ShrineScale")) or 1
	local cframe = root.CFrame * CFrame.new(0, -root.Size.Y / 2, 0)
	local folder = Instance.new("Folder")
	folder.Name = "RiftShrineFX_" .. model.Name
	local state = {
		model = model, root = root, fx = folder, conns = {}, frags = {}, runeGlow = {}, letters = {}, crystals = {},
		emitters = {}, beams = {},
		lights = {}, glints = {}, path = {}, pathLen = 0, center = (
			cframe
			* CFrame.new(0, 24 * shrineScale, 0)
		).Position,
		S = shrineScale, state = "", nextSpark = 0, frame = 0, swirlA = nil, swirlB = nil, swirlC = nil,
		swirlBase = cframe, ribbons = nil, ribbonBase = cframe,
		sparkle = nil,
	}
	statesByModel[model] = state

	local sovereignDisplay = model:FindFirstChild("SovereignDisplay")
	if sovereignDisplay then
		state.display = sovereignDisplay

		local startTime = os.clock()
		while
			os.clock() - startTime < 15
			and not sovereignDisplay:FindFirstChild("body", true)
			and not sovereignDisplay:FindFirstChild("root", true)
		do
			task.wait(0.2)
		end
		state.displayBase = sovereignDisplay:GetPivot()
		state.anim = PetAnimator.New(sovereignDisplay)
		pcall(RiftAura.Attach, sovereignDisplay)
	end

	local function disc(name: string, p: number, p2: number, texture: string, color: Color3, transparency: number)
		local part = fxPart(
			name,
			Vector3.new(p * shrineScale, 0.05, p * shrineScale),
			cframe * CFrame.new(0, p2 * shrineScale, 0),
			folder
		)
		local decal = Instance.new("Decal")
		decal.Face = Enum.NormalId.Top
		decal.Texture = texture
		decal.Color3 = color
		decal.Transparency = transparency
		decal.Parent = part
		return part
	end
	state.swirlA = disc("Swirl", 17.2, 3.56, IMG.Swirl, Color3.fromRGB(190, 120, 255), 0.18)
	state.swirlB = disc("Accretion", 13.5, 3.6, IMG.Accretion, Color3.fromRGB(230, 190, 255), 0.35)
	state.swirlC = disc("Runes", 18.4, 3.53, IMG.Runes, Color3.fromRGB(200, 150, 255), 0.4)
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Brightness = 2.2
	pointLight.Range = 10 * shrineScale
	pointLight.Shadows = false
	pointLight.Parent = state.swirlA
	table.insert(state.lights, pointLight)

	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") and not part:IsDescendantOf(sovereignDisplay or folder) then
			if part.Name:find("_Glow$") then
				table.insert(state.runeGlow, part)
			elseif part.Name:find("^Letter%d") then
				table.insert(state.letters, part)
			elseif part.Name == "Pillar_Crystal" or part.Name == "Sign_Emblem" then
				table.insert(state.crystals, part)
			elseif part.Parent and part.Parent.Name == "Fragments" then
				table.insert(state.frags, {
					p = part,
					base = part.CFrame,
					ph = math.random() * (2 * math.pi),
					amp = (0.5 + math.random() * 0.7) * shrineScale,
					spin = (math.random() - 0.5) * 0.5,
				})
			end
		end
	end

	table.sort(
		state.letters,
		function(a, b)
			return cframe:PointToObjectSpace(a.Position).X > cframe:PointToObjectSpace(b.Position).X
		end
	)
	for _, crystal in ipairs(state.crystals) do
		if crystal.Name == "Pillar_Crystal" then
			local pointLight2 = Instance.new("PointLight")
			pointLight2.Color = color
			pointLight2.Brightness = 1.6
			pointLight2.Range = 6 * shrineScale
			pointLight2.Shadows = false
			pointLight2.Parent = crystal
			table.insert(state.lights, pointLight2)
		end
	end

	state.ribbonBase = cframe
	state.ribbons = fxPart("Ribbons", Vector3.one, cframe, folder)
	local function ribbon(
		p: number,
		angle: number,
		p2: number,
		p3: number,
		p4: number,
		p5: number,
		textureSpeed: number,
		color: Color3
	)
		local function att(angle: number, p6: number)
			local attachment = Instance.new("Attachment")
			local vector3 = Vector3.new(
				p * shrineScale * math.cos(angle),
				p6 * shrineScale,
				p * shrineScale * math.sin(angle)
			)
			local vector3_2 = Vector3.new(-math.sin(angle), 0, math.cos(angle))
			attachment.CFrame = CFrame.fromMatrix(vector3, vector3_2, Vector3.yAxis)
			attachment.Parent = state.ribbons
			return attachment
		end
		local attachment0 = att(angle, p3)
		local attachment1 = att(angle + p2, p4)
		local curveSize0 = math.tan(p2 / 4) * (4 / 3) * p
		for i = 1, 2 do
			local beam = Instance.new("Beam")
			beam.Attachment0 = attachment0
			beam.Attachment1 = attachment1
			beam.CurveSize0 = curveSize0
			beam.CurveSize1 = -curveSize0
			beam.Segments = 24
			beam.FaceCamera = true
			beam.LightEmission = 1
			beam.LightInfluence = 0
			if i == 1 then
				beam.Texture = IMG.GalaxyBand
				beam.TextureMode = Enum.TextureMode.Stretch
				beam.TextureSpeed = textureSpeed
				beam.TextureLength = 1
				beam.Width0 = p5 * shrineScale
				beam.Width1 = p5 * 0.6 * shrineScale
				beam.Color = CS(color, Color3.fromRGB(255, 220, 255))
				beam.Transparency = NS(0, 1, 0.12, 0.25, 0.5, 0.12, 0.88, 0.3, 1, 1)
			else
				beam.Texture = IMG.Ribbon
				beam.TextureMode = Enum.TextureMode.Stretch
				beam.TextureSpeed = textureSpeed * 1.6
				beam.TextureLength = 1
				beam.Width0 = p5 * 0.35 * shrineScale
				beam.Width1 = p5 * 0.25 * shrineScale
				beam.Color = CS(Color3.fromRGB(255, 245, 255), color)
				beam.Transparency = NS(0, 1, 0.15, 0.35, 0.5, 0.2, 0.85, 0.45, 1, 1)
			end
			beam.Parent = state.ribbons
			table.insert(state.beams, beam)
		end
	end

	ribbon(20.6, 0.2, 2.1, 22, 30, 3, 0.35, Color3.fromRGB(170, 90, 255))
	ribbon(21.2, 2.4, 2, 38, 26, 2.6, -0.3, Color3.fromRGB(200, 120, 255))
	ribbon(21.6, 4.4, 1.9, 9, 19, 2.2, 0.4, Color3.fromRGB(150, 80, 255))

	local part = fxPart(
		"DaisEmitter",
		Vector3.new(15 * shrineScale, 0.2, 15 * shrineScale),
		cframe * CFrame.new(0, 3.7 * shrineScale, 0),
		folder
	)
	local mist = Instance.new("ParticleEmitter")
	mist.Name = "Mist"
	mist.Texture = IMG.Smoke
	mist.Rate = 3
	mist.Lifetime = NumberRange.new(4, 6)
	mist.Speed = NumberRange.new(1 * shrineScale, 2.2 * shrineScale)
	mist.Size = NS(0, 3 * shrineScale, 1, 7 * shrineScale)
	mist.Transparency = NS(0, 1, 0.25, 0.82, 0.7, 0.88, 1, 1)
	mist.Color = CS(Color3.fromRGB(170, 100, 255), Color3.fromRGB(110, 50, 210))
	mist.LightEmission = 0.5
	mist.LightInfluence = 0
	mist.Rotation = NumberRange.new(0, 360)
	mist.RotSpeed = NumberRange.new(-12, 12)
	mist.EmissionDirection = Enum.NormalId.Top
	mist.Shape = Enum.ParticleEmitterShape.Box
	mist.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	mist.Parent = part
	local stars = Instance.new("ParticleEmitter")
	stars.Name = "Stars"
	stars.Texture = IMG.Sparkle
	stars.Rate = 9
	stars.Lifetime = NumberRange.new(2.5, 4.5)
	stars.Speed = NumberRange.new(2.5 * shrineScale, 6 * shrineScale)
	stars.Size = NS(0, 0, 0.15, 0.7 * shrineScale, 0.8, 0.45 * shrineScale, 1, 0)
	stars.Transparency = NS(0, 0.1, 0.8, 0.3, 1, 1)
	stars.Color = CS(Color3.fromRGB(255, 245, 255), Color3.fromRGB(180, 110, 255))
	stars.LightEmission = 1
	stars.LightInfluence = 0
	stars.Rotation = NumberRange.new(0, 360)
	stars.RotSpeed = NumberRange.new(-60, 60)
	stars.Acceleration = Vector3.new(0, 0.6, 0)
	stars.EmissionDirection = Enum.NormalId.Top
	stars.SpreadAngle = Vector2.new(12, 12)
	stars.Shape = Enum.ParticleEmitterShape.Box
	stars.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	stars.Parent = part
	table.insert(state.emitters, mist)
	table.insert(state.emitters, stars)
	local part2 = fxPart("Sparkle", Vector3.one, cframe, folder)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = IMG.Sparkle
	particleEmitter.Rate = 0
	particleEmitter.Lifetime = NumberRange.new(0.45, 0.7)
	particleEmitter.Speed = NumberRange.new(0)
	particleEmitter.Size = NS(0, 0, 0.3, 2.6 * shrineScale, 1, 0)
	particleEmitter.Transparency = NS(0, 0, 1, 0.4)
	particleEmitter.Color = CS(Color3.new(1, 1, 1), Color3.fromRGB(215, 170, 255))
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Rotation = NumberRange.new(0, 90)
	particleEmitter.RotSpeed = NumberRange.new(-90, 90)
	particleEmitter.LockedToPart = true
	particleEmitter.Parent = part2
	state.sparkle = particleEmitter

	local sign_Body = model:FindFirstChild("Sign") and model.Sign:FindFirstChild("Sign_Body")
	local letter = state.letters[4]
	if sign_Body and letter then
		local cframe2 = CFrame.new(cframe:PointToWorldSpace(Vector3.new(
			0,
			cframe:PointToObjectSpace(letter.Position).Y,
			0
		)))
			* (cframe - cframe.Position)
		local list = { { 16.2, 0 }, { 14.6, 3.3 }, { -14.6, 3.3 }, { -16.2, 0 }, { -14.6, -3.3 }, { 14.6, -3.3 } }
		for _, item in ipairs(list) do
			table.insert(
				state.path,
				cframe2:PointToWorldSpace(Vector3.new(item[1] * shrineScale, item[2] * shrineScale, -1.1 * shrineScale))
			)
		end
		table.insert(state.path, state.path[1])
		for i = 1, #state.path - 1 do
			state.pathLen += (state.path[i + 1] - state.path[i]).Magnitude
		end
		for i = 1, 2 do
			local adornee = fxPart("Glint" .. i, Vector3.new(0.2, 0.2, 0.2), cframe2, folder)
			local billboardGui = Instance.new("BillboardGui")
			billboardGui.Size = UDim2.fromScale(5 * shrineScale, 5 * shrineScale)
			billboardGui.LightInfluence = 0
			billboardGui.Brightness = 2
			billboardGui.MaxDistance = 500
			billboardGui.Adornee = adornee
			billboardGui.Parent = adornee
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.BackgroundTransparency = 1
			imageLabel.Size = UDim2.fromScale(1, 1)
			imageLabel.Image = IMG.Sparkle
			imageLabel.ImageColor3 = Color3.fromRGB(245, 225, 255)
			imageLabel.Parent = billboardGui
			local imageLabel2 = Instance.new("ImageLabel")
			imageLabel2.BackgroundTransparency = 1
			imageLabel2.AnchorPoint = Vector2.new(0.5, 0.5)
			imageLabel2.Position = UDim2.fromScale(0.5, 0.5)
			imageLabel2.Size = UDim2.fromScale(0.7, 0.7)
			imageLabel2.Image = IMG.Glow
			imageLabel2.ImageColor3 = Color3.fromRGB(200, 140, 255)
			imageLabel2.ImageTransparency = 0.2
			imageLabel2.Parent = billboardGui
			table.insert(state.glints, { g = billboardGui, ph = (i - 1) * 0.5 })
		end
	end

	folder.Parent = Workspace

	local promptAnchor = model:FindFirstChild("PromptAnchor")
	local proximityPrompt = promptAnchor and promptAnchor:FindFirstChildOfClass("ProximityPrompt")
	if proximityPrompt then
		state.prompt = proximityPrompt
		buildPromptGui(state, proximityPrompt)
	end

	table.insert(state.conns, model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(Workspace) then
			local state = statesByModel[model]
			if state then
				statesByModel[model] = nil
				for _, conn in ipairs(state.conns) do
					conn:Disconnect()
				end
				if state.anim then pcall(PetAnimator.Destroy, state.anim) end
				state.fx:Destroy()
				if state.promptGui then state.promptGui:Destroy() end
			end
		end
	end))
end

local function setState(state, state2: string)
	if state.state == state2 then return end
	state.state = state2
	local isNear = state2 == "near"
	for _, emitter in ipairs(state.emitters) do
		emitter.Enabled = isNear
	end
	for _, beam in ipairs(state.beams) do
		beam.Enabled = state2 ~= "off"
	end
	for _, light in ipairs(state.lights) do
		light.Enabled = state2 ~= "off"
	end
	for _, glint in ipairs(state.glints) do
		glint.g.Enabled = isNear
	end
	if state.anim and state.anim.tracks and state.anim.tracks.Idle then
		local idle = state.anim.tracks.Idle
		idle:AdjustSpeed(if state2 == "off" then 0 else 1)
	end
end

local function lerpC(color: Color3, color5: Color3, value: number): Color3
	return color:Lerp(color5, math.clamp(value, 0, 1))
end

RunService.RenderStepped:Connect(function()
	if next(statesByModel) == nil then return end
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	local now = os.clock()
	for _, state in pairs(statesByModel) do
		local distance = (currentCamera.CFrame.Position - state.center).Magnitude
		local viewportPoint, onScreen = currentCamera:WorldToViewportPoint(state.center)
		local v = distance < 90
			or onScreen and viewportPoint.Z > 0
			or viewportPoint.Z > 0
				and math.abs(viewportPoint.X - currentCamera.ViewportSize.X / 2) < currentCamera.ViewportSize.X * 1.2
		local state2 = distance > 720 and "off" or (distance > 360 or not v) and "far" or "near"
		setState(state, state2)
		if state2 == "off" then
			continue
		end
		state.frame += 1
		if state2 == "far" and state.frame % 4 ~= 0 then
			continue
		end
		if state.display and state.displayBase then
			state.display:PivotTo(
				state.displayBase
					* CFrame.new(0, state.S * 0.7 * math.sin(now * 0.55), 0)
					* CFrame.Angles(0, math.sin(now * 0.21) * 0.06, 0)
			)
		end

		state.swirlA.CFrame = state.swirlBase * CFrame.new(0, state.S * 3.56, 0) * CFrame.Angles(0, -now * 0.55, 0)
		state.swirlB.CFrame = state.swirlBase * CFrame.new(0, state.S * 3.6, 0) * CFrame.Angles(0, now * 0.9, 0)
		state.swirlC.CFrame = state.swirlBase * CFrame.new(0, state.S * 3.53, 0) * CFrame.Angles(0, now * 0.12, 0)
		local v2 = math.sin(now * 1.6) * 0.5 + 0.5
		local decal = state.swirlB:FindFirstChildOfClass("Decal")
		if decal then decal.Transparency = (1 - v2) * 0.3 + 0.25 end

		state.ribbons.CFrame = state.ribbonBase * CFrame.Angles(0, now * 0.16, 0)
		local color5 = lerpC(color, color2, v2 * 0.35 + 0.25)
		for _, v3 in ipairs(state.runeGlow) do
			v3.Color = color5
		end
		for i, crystal in ipairs(state.crystals) do
			crystal.Color = lerpC(
				Color3.fromRGB(180, 120, 255),
				Color3.fromRGB(245, 225, 255),
				math.sin(now * 2.1 + i * 1.3) * 0.5 + 0.5
			)
		end
		for i, light in ipairs(state.lights) do
			light.Brightness = (i == 1 and 2.2 or 1.5) * (math.sin(now * 2.1 + i * 1.3) * 0.35 + 0.8)
		end

		local len = #state.letters
		local v3 = now % 3.6 / 3.6 * (len + 4) - 2
		for i, letter in ipairs(state.letters) do
			local difference = math.abs(i - v3)
			local remaining = math.max(0, 1 - difference / 1.8)
			letter.Color = lerpC(color3, color4, remaining * 0.65 * remaining + 0.35)
		end

		for _, frag in ipairs(state.frags) do
			frag.p.CFrame = frag.base
				* CFrame.new(0, frag.amp * math.sin(now * 0.8 + frag.ph), 0)
				* CFrame.Angles(0, now * frag.spin, 0)
		end
		if state2 ~= "near" then
			continue
		end

		if state.pathLen > 0 then
			for _, glint in ipairs(state.glints) do
				local maxDistance = (now / 5.5 + glint.ph) % 1 * state.pathLen
				local position = state.path[1]
				for i = 1, #state.path - 1 do
					local distance2 = (state.path[i + 1] - state.path[i]).Magnitude
					if distance2 >= maxDistance then
						position = state.path[i]:Lerp(state.path[i + 1], maxDistance / distance2)
						break
					end

					maxDistance -= distance2
				end
				glint.g.Adornee.CFrame = CFrame.new(position)
				glint.g.Size = UDim2.fromScale(
					(math.sin(now * 9 + glint.ph * 7) * 1.2 + 4) * state.S,
					(math.sin(now * 9 + glint.ph * 7) * 1.2 + 4) * state.S
				)
			end
		end

		if now >= state.nextSpark and #state.crystals > 0 then
			state.nextSpark = now + 0.7 + math.random() * 1.1
			local crystal = state.crystals[math.random(1, #state.crystals)]
			local parent = state.sparkle.Parent
			parent.CFrame = CFrame.new(crystal.Position + Vector3.new(0, crystal.Size.Y * 0.3, 0))
			state.sparkle:Emit(1)
		end
	end
end)

for _, model in ipairs(CollectionService:GetTagged("RiftShrine")) do
	if model:IsA("Model") and model:IsDescendantOf(Workspace) then task.spawn(attach, model) end
end
CollectionService:GetInstanceAddedSignal("RiftShrine"):Connect(function(model)
	if model:IsA("Model") and model:IsDescendantOf(Workspace) then task.spawn(attach, model) end
end)