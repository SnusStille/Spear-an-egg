local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local parent = script.Parent
local UIKit = require(parent:WaitForChild("UIKit"))
local UIFeedback = require(parent:WaitForChild("UIFeedback"))
local ShopFxAssets = require(parent:WaitForChild("ShopFxAssets"))
local LivePrice = require(parent:WaitForChild("LivePrice"))
local PetAnimator = require(parent:WaitForChild("PetAnimator"))
local LocalPlayer = Players.LocalPlayer
local newVector3 = Vector3.new
local fromRGB = Color3.fromRGB
local white = Color3.new(1, 1, 1)
local color = fromRGB(18, 14, 26)

local CreatureViewer = {}
local currentState

local new = UIKit.new
local function tw(instance, duration, goal, p, p2)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween:Play()
	return tween
end
local function part(parent, items)
	local part2 = Instance.new("Part")
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.CastShadow = false
	part2.TopSurface, part2.BottomSurface, part2.Material = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth, Enum.Material.SmoothPlastic
	for k, item in pairs(items) do
		part2[k] = item
	end
	part2.Parent = parent
	return part2
end
local function text(p, text2, textSize, zIndex, options, thickness)
	local object = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne,
		Text = text2,
		TextSize = textSize,
		TextColor3 = white,
		ZIndex = zIndex,
	}, p)
	for k, option in pairs(options or {}) do
		object[k] = option
	end
	new("UIStroke", { Color = color, Thickness = thickness or math.max(2, textSize * 0.085) }, object)
	return object
end

function CreatureViewer.IsOpen(): boolean
	return currentState ~= nil
end
function CreatureViewer.Close(flag)
	local previousState = currentState
	if not previousState then return end
	currentState = nil
	pcall(function() require(script.Parent:WaitForChild("PadKit")).OwnClosed = os.clock() end)
	for _, conn in ipairs(previousState.conns) do
		conn:Disconnect()
	end
	local currentCamera = Workspace.CurrentCamera
	if previousState.black then previousState.black.BackgroundTransparency = 0 end
	pcall(PetAnimator.Destroy, previousState.handle)
	previousState.folder:Destroy()
	currentCamera.CameraType, currentCamera.FieldOfView, currentCamera.CFrame = previousState.camType, previousState.fov, previousState.camCF
	for k, v in pairs(previousState.hidden) do
		if k.Parent and v then k.Enabled = true end
	end
	for k, enabled in pairs(previousState.fx) do
		if k.Parent then k.Enabled = enabled end
	end
	previousState.gui:Destroy()
	if previousState.o.onClose and not flag then task.spawn(previousState.o.onClose) end
end

function CreatureViewer.Open(data): boolean
	if currentState then CreatureViewer.Close(true) end
	local pets = ReplicatedStorage:WaitForChild("Assets"):FindFirstChild("Pets")
	local model = pets and pets:FindFirstChild(data.petId)
	if not model or not model:IsA("Model") then return false end
	local currentCamera = Workspace.CurrentCamera
	local look = data.look or {}
	local edge = look.edge or fromRGB(200, 150, 255)
	local glow = look.glow or fromRGB(170, 90, 255)
	local reducedMotionEnabled = GuiService.ReducedMotionEnabled
	local state = {
		o = data,
		conns = {},
		hidden = {},
		fx = {},
		camType = currentCamera.CameraType,
		fov = currentCamera.FieldOfView,
		camCF = currentCamera.CFrame,
	}
	currentState = state

	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	for _, screenGui in ipairs(playerGui:GetChildren()) do
		if screenGui:IsA("ScreenGui") and screenGui.Enabled then
			state.hidden[screenGui] = true
			screenGui.Enabled = false
		end
	end
	for _, child in ipairs(game:GetService("Lighting"):GetChildren()) do
		if child:IsA("BlurEffect") or child:IsA("DepthOfFieldEffect") then
			state.fx[child] = child.Enabled
			child.Enabled = false
		end
	end

	local creatureViewer = Instance.new("Folder")
	creatureViewer.Name = "CreatureViewer"
	creatureViewer.Parent = Workspace
	state.folder = creatureViewer
	local clone = model:Clone()
	for _, part2 in ipairs(clone:GetDescendants()) do
		if part2:IsA("BasePart") then
			part2.CanCollide, part2.CanQuery, part2.CanTouch = false, false, false
			if part2 == clone.PrimaryPart or part2.Name == "RootPart" then part2.Anchored = true end
		end
	end
	clone:PivotTo(CFrame.new(Vector3.new(0, 2400, 900)) * CFrame.Angles(0, math.pi, 0))
	clone.Parent = creatureViewer
	local revealSize = clone:GetAttribute("RevealSize")
	local revealCenter = clone:GetAttribute("RevealCenter")
	local cframe, vector = clone:GetBoundingBox()
	if typeof(revealSize) == "Vector3" and typeof(revealCenter) == "Vector3" then
		vector = revealSize
		cframe = CFrame.new(clone:GetPivot() * revealCenter)
	end
	local y = vector.Y
	local y2 = cframe.Position.Y - y / 2
	local max = math.max(vector.X, vector.Z)
	local max2 = math.max(max * 0.75, y * 0.42)
	part(creatureViewer, {
		Name = "Podium",
		Shape = Enum.PartType.Cylinder,
		Size = newVector3(y * 0.05, max2 * 2, max2 * 2),
		CFrame = CFrame.new(0, y2 - y * 0.025, 900) * CFrame.Angles(0, 0, math.rad(90)),
		Color = fromRGB(40, 24, 72),
	})
	part(creatureViewer, {
		Name = "Rim",
		Shape = Enum.PartType.Cylinder,
		Size = newVector3(y * 0.022, max2 * 2.05, max2 * 2.05),
		CFrame = CFrame.new(0, y2 - y * 0.03, 900) * CFrame.Angles(0, 0, math.rad(90)),
		Color = edge,
		Material = Enum.Material.Neon,
	})
	part(creatureViewer, {
		Name = "Base",
		Shape = Enum.PartType.Cylinder,
		Size = newVector3(y * 0.12, max2 * 2.3, max2 * 2.3),
		CFrame = CFrame.new(0, y2 - y * 0.11, 900) * CFrame.Angles(0, 0, math.rad(90)),
		Color = fromRGB(22, 13, 42),
	})

	local function lamp(position, color, brightness)
		local part2 = part(creatureViewer, {
			Name = "Lamp",
			Size = Vector3.new(0.2, 0.2, 0.2),
			Transparency = 1,
			Position = position,
		})
		local pointLight = Instance.new("PointLight")
		pointLight.Color = color
		pointLight.Range = 60
		pointLight.Brightness = brightness
		pointLight.Shadows = false
		pointLight.Parent = part2
	end
	for _, v in ipairs({ 0.2, 0.55, 0.95 }) do
		local y3 = y2 + y * v
		lamp(newVector3(0 - max * 0.8, y3, max * 0.95 + 900), fromRGB(255, 244, 230), 1.15)
		lamp(newVector3(max * 0.95 + 0, y3, max * 0.6 + 900), glow:Lerp(white, 0.45), 0.8)
		lamp(newVector3(0, y3, 900 - max * 1.1), edge, 1.4)
	end

	local part2 = part(creatureViewer, { Name = "Backdrop", Size = Vector3.new(8, 8, 1), Color = fromRGB(10, 5, 20) })
	local object = new("SurfaceGui", {
		Face = Enum.NormalId.Back,
		SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
		CanvasSize = Vector2.new(1600, 900),
		LightInfluence = 0,
		Brightness = 1,
		ClipsDescendants = true,
	}, part2)
	local object2 = new(
		"Frame",
		{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, BorderSizePixel = 0 },
		object
	)
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, fromRGB(12, 6, 28)),
			ColorSequenceKeypoint.new(0.55, glow:Lerp(fromRGB(24, 12, 52), 0.72)),
			ColorSequenceKeypoint.new(1, fromRGB(8, 4, 18)),
		}),
	}, object2)
	new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Glow,
		ImageColor3 = glow:Lerp(fromRGB(130, 60, 255), 0.5),
		ImageTransparency = 0.5,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.36, 0.5),
		Size = UDim2.fromOffset(1100, 1000),
		ZIndex = 2,
	}, object2)
	local object3 = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Rays,
		ImageColor3 = edge,
		ImageTransparency = 0.88,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.36, 0.5),
		Size = UDim2.fromOffset(1500, 1500),
		ZIndex = 2,
	}, object2)
	state.handle = PetAnimator.New(clone)

	local gui = new("ScreenGui", {
		Name = "CreatureViewer",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 80,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, playerGui)
	state.gui = gui
	local instance = new("TextButton", {
		Name = "Turn",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 1,
	}, gui)
	instance:SetAttribute("NoUIFeedback", true)
	local object4 = new("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(0.5, 1),
		BackgroundColor3 = fromRGB(8, 4, 18),
		BorderSizePixel = 0,
		ZIndex = 1,
		Active = false,
	}, gui)
	new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.55, 0.35),
			NumberSequenceKeypoint.new(1, 0.15),
		}),
	}, object4)

	local object5 = new("Frame", {
		Name = "Panel",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -34, 0.5, 10),
		Size = UDim2.fromOffset(400, 500),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, gui)
	local object6 = new("UIScale", {}, object5)
	local object7 = new("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -20, 0, 20),
		Size = UDim2.fromOffset(60, 60),
		BackgroundTransparency = 1,
		ZIndex = 20,
	}, gui)
	local object8 = new("UIScale", {}, object7)
	UIKit.Close(object7, {
		position = UDim2.fromScale(0.5, 0.5),
		z = 21,
		px = 54,
		onClick = function() CreatureViewer.Close() end,
	})
	local instance2 = text(
		gui,
		require(script.Parent:WaitForChild("PadKit")).On() and "RIGHT STICK TO TURN"
			or UserInputService.TouchEnabled and not UserInputService.MouseEnabled and "SWIPE TO TURN"
			or "DRAG TO TURN",
		22,
		6,
		{
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.33, 0, 1, -26),
			Size = UDim2.fromOffset(300, 28),
			TextTransparency = 0.1,
		},
		2.2
	)

	local object9 = new("Frame", {
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, object5)
	new("UICorner", { CornerRadius = UDim.new(0, 16) }, object9)
	new("UIStroke", { Color = color, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object9)
	new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, object9)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(edge, edge:Lerp(fromRGB(40, 14, 80), 0.6)) }, object9)
	text(
		object9,
		string.upper(data.rarity or ""),
		19,
		7,
		{ Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X },
		2.2
	)
	local text2 = text(object5, string.upper(data.name or ""), 46, 6, {
		Position = UDim2.fromOffset(0, 38),
		Size = UDim2.fromOffset(400, 96),
		TextWrapped = true,
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}, 4)
	new("UITextSizeConstraint", { MaxTextSize = 46, MinTextSize = 20 }, text2)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(white, edge:Lerp(white, 0.25)) }, text2)

	local object10 = new("Frame", {
		Position = UDim2.fromOffset(0, 146),
		Size = UDim2.fromOffset(400, 148),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, object5)
	new("UICorner", { CornerRadius = UDim.new(0, 18) }, object10)
	new("UIStroke", { Color = color, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object10)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(fromRGB(70, 42, 118), fromRGB(26, 15, 50)) }, object10)
	text(object10, data.nowTitle or "YOUR BEST ANIMAL", 17, 7, {
		Position = UDim2.fromOffset(16, 10),
		Size = UDim2.new(1, -32, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = fromRGB(206, 190, 236),
	}, 2)
	text(object10, data.now or "", 26, 7, {
		Position = UDim2.fromOffset(16, 30),
		Size = UDim2.new(1, -32, 0, 30),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 2.6)
	text(object10, data.withTitle or "THIS CREATURE", 17, 7, {
		Position = UDim2.fromOffset(16, 66),
		Size = UDim2.new(1, -32, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = fromRGB(200, 255, 170),
	}, 2)
	local text3 = text(object10, data.with or "", 48, 7, {
		Position = UDim2.fromOffset(16, 86),
		Size = UDim2.new(1, -32, 0, 52),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextScaled = true,
	}, 4)
	new("UITextSizeConstraint", { MaxTextSize = 48, MinTextSize = 18 }, text3)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(fromRGB(214, 255, 150), fromRGB(96, 226, 70)) }, text3)
	if data.badge then
		local object11 = new("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 12),
			Size = UDim2.fromOffset(104, 46),
			BackgroundColor3 = white,
			Rotation = 4,
			ZIndex = 8,
		}, object10)
		new("UICorner", { CornerRadius = UDim.new(0, 13) }, object11)
		new("UIStroke", { Color = color, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object11)
		new(
			"UIGradient",
			{ Rotation = 90, Color = ColorSequence.new(fromRGB(255, 226, 110), fromRGB(236, 142, 30)) },
			object11
		)
		text(object11, data.badge, 30, 9, { Size = UDim2.fromScale(1, 1) }, 3)
	end
	text(object5, data.note or "", 17, 6, {
		Position = UDim2.fromOffset(2, 300),
		Size = UDim2.fromOffset(396, 42),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextColor3 = fromRGB(222, 208, 246),
	}, 2)

	local resetView
	local debounce = false
	local function show()
		if data.preview then
			if resetView then resetView() end
			return
		end
		if debounce or currentState ~= state then return end
		debounce = true
		local v = state.handle and PetAnimator.Play(state.handle, "Special", 0.2)
		task.delay(if v and v.Length > 0 then v.Length + 0.3 else 2.5, function() debounce = false end)
	end
	UIKit.Button(object5, {
		name = "Move",
		text = if data.preview then "RESET VIEW" else "SHOW ITS MOVE",
		textSize = 26,
		colors = UIKit.C.Purple,
		size = UDim2.fromOffset(400, 56),
		position = UDim2.fromOffset(0, 350),
		z = 7,
		onClick = show,
	})

	local button = UIKit.Button(object5, {
		name = if data.preview then "Back" else "Buy",
		text = if data.preview then "BACK TO SHOP" else tostring(if data.price then LivePrice.Display(data.price) else ""),
		textSize = 38, icon = if data.preview then nil else ShopFxAssets.Robux,
		iconPx = 42, colors = UIKit.C.Green, size = UDim2.fromOffset(400, 72), position = UDim2.fromOffset(0, 418), z = 7,
		onClick = function()
			if data.preview then CreatureViewer.Close() elseif data.onBuy then data.onBuy() end
		end,
	})
	if data.price then
		local unbind = LivePrice.Bind(data.price, data.robux, function(p): boolean
			if object5.Parent then
				local shown = LivePrice.Display(data.price)
				local forSale = type(shown) == "number"
				button.setText(if shown == "OFF" then "NOT FOR SALE" else tostring(shown))
				button.setColors(if forSale then UIKit.C.Green else UIKit.C.Grey)
				local icon = button.face:FindFirstChild("Icon")
				if icon then icon.Visible = forSale end
				button.label.Position = UDim2.fromOffset(if forSale then 52 else 0, 0)
				button.label.Size = UDim2.new(1, if forSale then -52 else 0, 1, 0)
				return true
			end
			return false
		end)
		if unbind then object5.Destroying:Once(unbind) end
	end
	state.black = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 100,
		Active = false,
	}, gui)
	tw(state.black, 0.45, { BackgroundTransparency = 1 })
	local angle = 0.35
	local angle2 = 0.05
	local v = 0
	local sum = 1
	local v2 = 1
	local elapsed = 0
	resetView = function()
		angle, angle2, v, sum, v2, elapsed = 0.35, 0.05, 0, 1, 1, 0
	end
	local currentInput, position, v3
	table.insert(state.conns, instance.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local inputPosition = input.Position
			currentInput = input
			position = inputPosition
			v = 0
			tw(instance2, 0.4, { TextTransparency = 1 })
			local uiStroke = instance2:FindFirstChildOfClass("UIStroke")
			if uiStroke then
				tw(uiStroke, 0.4, { Transparency = 1 })
			end
		end
	end))
	table.insert(state.conns, UserInputService.InputChanged:Connect(function(input)
		if
			currentInput
			and (
				input == currentInput
				or currentInput.UserInputType == Enum.UserInputType.MouseButton1
					and input.UserInputType == Enum.UserInputType.MouseMovement
			)
		then
			local offset = input.Position - position
			position = input.Position
			local v4 = 5.2 / math.max(400, currentCamera.ViewportSize.Y)
			angle -= offset.X * v4
			v = -offset.X * v4 * 40
			angle2 = math.clamp(angle2 + offset.Y * v4 * 0.5, -0.12, 0.6)
			elapsed = 0
		elseif input.UserInputType == Enum.UserInputType.MouseWheel then
			v2 = math.clamp(v2 - input.Position.Z * 0.1, 0.55, 1.25)
		end
	end))
	table.insert(state.conns, UserInputService.InputEnded:Connect(function(input)
		if currentInput and (input == currentInput or input.UserInputType == currentInput.UserInputType) then
			currentInput = nil
		end
	end))
	table.insert(state.conns, UserInputService.TouchPinch:Connect(function(_, scale, _, state)
		if state == Enum.UserInputState.Begin then v3 = v2 end
		if v3 and scale > 0 then v2 = math.clamp(v3 / scale, 0.55, 1.25) end
	end))
	table.insert(state.conns, UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.Escape then
			CreatureViewer.Close()
		elseif input.KeyCode == Enum.KeyCode.ButtonX then
			show()
		end
	end))
	table.insert(state.conns, LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
		if LocalPlayer:GetAttribute("IsThrowing") == true then CreatureViewer.Close(true) end
	end))
	table.insert(state.conns, LocalPlayer.CharacterAdded:Connect(function()
		CreatureViewer.Close(true)
	end))
	local vector3 = newVector3(0, y2 + y * 0.5, 900)
	local startTime = os.clock()
	currentCamera.CameraType = Enum.CameraType.Scriptable
	table.insert(state.conns, RunService.RenderStepped:Connect(function(dt)
		if currentState ~= state then return end
		local viewportSize = currentCamera.ViewportSize
		local scale = math.clamp(math.min((viewportSize.Y - 40) / 600, viewportSize.X * 0.42 / 400), 0.42, 1.15)
		local scale2 = math.clamp(scale, 0.75, 1)
		object6.Scale = scale
		object8.Scale = scale2
		local gamepadState = UserInputService.GamepadEnabled
			and UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1)
		if gamepadState then
			for _, state2 in ipairs(gamepadState) do
				if state2.KeyCode == Enum.KeyCode.Thumbstick2 and math.abs(state2.Position.X) > 0.15 then
					angle -= state2.Position.X * dt * 2.6
					elapsed = 0
				end
			end
		end
		elapsed += dt
		if not currentInput then
			angle += v * dt
			v *= math.exp(-dt * 4)
			if elapsed > 1.6 and not reducedMotionEnabled then
				angle += dt * 0.32 * math.min(1, elapsed - 1.6)
			end
		end
		sum += (v2 - sum) * (1 - math.exp(-dt * 9))
		currentCamera.FieldOfView = 42
		local ratio = viewportSize.X / math.max(1, viewportSize.Y)

		local product = math.max(y * 0.62 / 0.3838640350354158, max * 0.62 / (0.3838640350354158 * ratio * 0.6))
			* sum
			* (math.exp(-(os.clock() - startTime) * 3) * 0.12 + 1)
		local vector3_2 = newVector3(
			math.sin(angle) * math.cos(angle2),
			math.sin(angle2),
			math.cos(angle) * math.cos(angle2)
		)
		local position = vector3 + vector3_2 * product
		local cframe = CFrame.lookAt(position, vector3)
		local v4 = product * 0.3838640350354158 * ratio * 0.33
		currentCamera.CFrame = cframe + cframe.RightVector * v4
		currentCamera.Focus = CFrame.new(vector3)
		local sum2 = product + math.max(max, max2) * 1.7
		part2.Size = newVector3(sum2 * 0.3838640350354158 * ratio * 2.3, sum2 * 0.3838640350354158 * 2.3, 1)
		part2.CFrame = currentCamera.CFrame * CFrame.new(0, 0, -sum2)
		if not reducedMotionEnabled then object3.Rotation = (os.clock() - startTime) * 5 end
	end))
	UIFeedback.Play("Popup")
	task.delay(1.1, show)
	return true
end

return CreatureViewer