local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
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
local function discovered(id)
	local book = LocalPlayer:FindFirstChild("DiscoveredPets")
	local entry = book and book:FindFirstChild(id)
	if entry and (not entry:IsA("BoolValue") or entry.Value) then
		return true
	end
	local bag = LocalPlayer:FindFirstChild("PetInventory")
	if bag then
		for _, pet in bag:GetChildren() do
			if pet:IsA("StringValue") and pet.Value == id then
				return true
			end
		end
	end
	return false
end

-- Keep changes on the clone. The next hatch, placement and shop card
-- must still use the full colour model.
local function stage(model, locked, still)
	local clone = model:Clone()
	local animated = not still and PetAnimator.IsAnimated(clone)
	for _, p in clone:GetDescendants() do
		if p:IsA("BasePart") then
			if still then
				p.LocalTransparencyModifier = 0
			end
			p.Anchored = not animated or p == clone.PrimaryPart
			p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
			if locked then
				local c = p.Color
				local value = 0.21 + 0.65 * (0.25 * c.R + 0.6 * c.G + 0.15 * c.B)
				p.Color = Color3.new(value, value, value)
				p.Material = Enum.Material.SmoothPlastic
				p.MaterialVariant = ""
				p.Reflectance = 0
				if p:IsA("MeshPart") then
					p.TextureID = ""
				end
				if p:IsA("PartOperation") then
					p.UsePartColor = true
				end
			end
		elseif locked and p:IsA("SpecialMesh") then
			p.TextureId = ""
			p.VertexColor = Vector3.one
		elseif
			(still and (p:IsA("JointInstance") or p:IsA("WeldConstraint") or p:IsA("AnimationController")))
			or p:IsA("BaseScript")
			or p:IsA("Beam")
			or p:IsA("Trail")
			or p:IsA("Sound")
			or p:IsA("ParticleEmitter")
			or p:IsA("Highlight")
			or p:IsA("LayerCollector")
			or (locked and (p:IsA("Decal") or p:IsA("SurfaceAppearance")))
		then
			p:Destroy()
		end
	end
	-- Ignore invisible skeleton roots and align by visible world bounds.
	if still then
		local lo, hi = Vector3.one * 1e8, -Vector3.one * 1e8
		for _, p in clone:GetDescendants() do
			if p:IsA("BasePart") and p.Transparency < 0.99 then
				local cf = p.CFrame
				local ext = (
					cf.RightVector:Abs() * p.Size.X
					+ cf.UpVector:Abs() * p.Size.Y
					+ cf.LookVector:Abs() * p.Size.Z
				) * 0.5
				lo = lo:Min(cf.Position - ext)
				hi = hi:Max(cf.Position + ext)
			end
		end
		if hi.X >= lo.X then
			clone:PivotTo(clone:GetPivot() - (lo + hi) * 0.5)
			return clone, hi - lo
		end
		return clone, Vector3.zero
	end
	local bounds, size = clone:GetBoundingBox()
	clone:PivotTo(clone:GetPivot() - bounds.Position)
	return clone, size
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
	if not previousState then
		return
	end
	currentState = nil
	pcall(function()
		require(script.Parent:WaitForChild("PadKit")).OwnClosed = os.clock()
	end)
	for _, conn in ipairs(previousState.conns) do
		conn:Disconnect()
	end
	if previousState.handle then
		pcall(PetAnimator.Destroy, previousState.handle)
	end
	previousState.gui:Destroy()
	if previousState.o.onClose and not flag then
		task.spawn(previousState.o.onClose)
	end
end

local openTicket = 0
function CreatureViewer.Open(data): boolean
	openTicket += 1
	local ticket = openTicket
	local pets = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Pets", 8)
	local model = pets and (pets:FindFirstChild(data.petId) or pets:WaitForChild(data.petId, 3))
	local cache
	local limited = false
	if typeof(parent) == "Instance" then
		cache = require(parent:WaitForChild("ViewportModelCache"))
		limited = require(parent:WaitForChild("PetConfig")).IsLimited(data.petId)
		if model and limited and not model:FindFirstChildWhichIsA("BasePart", true) then
			local untilAt = os.clock() + 1.5
			repeat
				task.wait()
			until model:FindFirstChildWhichIsA("BasePart", true) or os.clock() > untilAt
		end
	end
	if ticket ~= openTicket then
		return false
	end
	if currentState then
		CreatureViewer.Close(true)
	end
	if not model and cache then
		model = cache.Figurine(data.petId, false)
	end
	if not model or not model:IsA("Model") then
		return false
	end
	local look = data.look or {}
	local edge = look.edge or fromRGB(200, 150, 255)
	local glow = look.glow or fromRGB(170, 90, 255)
	local reducedMotionEnabled = GuiService.ReducedMotionEnabled
	local locked = not discovered(data.petId)
	local clone, span = stage(model, locked, limited)
	if limited and span.Magnitude < 0.001 then
		local replacement = cache.Figurine(data.petId, locked)
		if replacement then
			clone:Destroy()
			clone, span = stage(replacement, locked, true)
			replacement:Destroy()
		end
	end
	if span.Magnitude < 0.001 then
		clone:Destroy()
		return false
	end
	local gui = new("ScreenGui", {
		Name = "CreatureViewer",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 400,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, LocalPlayer:WaitForChild("PlayerGui"))
	local state = { o = data, conns = {}, gui = gui }
	currentState = state
	local object2 = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
	}, gui)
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
	local viewport = new("ViewportFrame", {
		Name = "Turntable",
		BackgroundTransparency = 1,
		ZIndex = 2,
		Ambient = if locked then fromRGB(150, 150, 150) else fromRGB(180, 183, 211),
		LightColor = if locked then white else fromRGB(255, 244, 227),
		LightDirection = Vector3.new(0.45, -0.75, 0.72),
		Size = UDim2.fromScale(0.6, 0.9),
	}, gui)
	local camera = new("Camera", { FieldOfView = 36 }, viewport)
	viewport.CurrentCamera = camera
	local world = new("WorldModel", {}, viewport)
	clone.Parent = world
	if limited then
		cache.Guard(viewport, clone, data.petId, locked, span.Magnitude)
	end
	if not locked and data.visual then
		require(parent:WaitForChild("VisualMutation")).ApplyAsync(clone, data.petId, data.visual)
	end
	local ok, handle = pcall(PetAnimator.New, clone)
	if ok then
		state.handle = handle
	end
	local instance = new("TextButton", {
		Name = "Turn",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 3,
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
		onClick = function()
			CreatureViewer.Close()
		end,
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
	text(
		object5,
		if locked then "Undiscovered • Collect this pet to reveal its colours." else data.note or "",
		17,
		6,
		{
			Position = UDim2.fromOffset(2, 300),
			Size = UDim2.fromOffset(396, 42),
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextColor3 = fromRGB(222, 208, 246),
		},
		2
	)

	local resetView
	local debounce = false
	local function show()
		if data.preview or not state.handle then
			if resetView then
				resetView()
			end
			return
		end
		if debounce or currentState ~= state then
			return
		end
		debounce = true
		local v = state.handle and PetAnimator.Play(state.handle, "Special", 0.2)
		task.delay(if v and v.Length > 0 then v.Length + 0.3 else 2.5, function()
			debounce = false
		end)
	end
	UIKit.Button(object5, {
		name = "Move",
		text = if data.preview or not state.handle then "RESET VIEW" else "SHOW ITS MOVE",
		textSize = 26,
		colors = UIKit.C.Purple,
		size = UDim2.fromOffset(400, 56),
		position = UDim2.fromOffset(0, 350),
		z = 7,
		onClick = show,
	})

	local button = UIKit.Button(object5, {
		name = if data.preview then "Back" else "Buy",
		text = if data.preview
			then (data.backLabel or "BACK TO SHOP")
			else tostring(if data.price then LivePrice.Display(data.price) else ""),
		textSize = 38,
		icon = if data.preview then nil else ShopFxAssets.Robux,
		iconPx = 42,
		colors = UIKit.C.Green,
		size = UDim2.fromOffset(400, 72),
		position = UDim2.fromOffset(0, 418),
		z = 7,
		onClick = function()
			if data.preview then
				CreatureViewer.Close()
			elseif data.onBuy then
				data.onBuy()
			end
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
				if icon then
					icon.Visible = forSale
				end
				button.label.Position = UDim2.fromOffset(if forSale then 52 else 0, 0)
				button.label.Size = UDim2.new(1, if forSale then -52 else 0, 1, 0)
				return true
			end
			return false
		end)
		if unbind then
			object5.Destroying:Once(unbind)
		end
	end
	state.black = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 100,
		Active = false,
	}, gui)
	tw(state.black, 0.45, { BackgroundTransparency = 1 })
	local initialYaw = if data.petId == "VoidDragon" then -1.05 elseif data.petId == "SantaLobo" then 0.74 else 0.35
	local angle = initialYaw
	local angle2 = 0.05
	local v = 0
	local sum = 1
	local v2 = 1
	local elapsed = 0
	resetView = function()
		angle, angle2, v, sum, v2, elapsed = initialYaw, 0.05, 0, 1, 1, 0
	end
	local currentInput, position, v3
	table.insert(
		state.conns,
		instance.InputBegan:Connect(function(input)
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
		end)
	)
	table.insert(
		state.conns,
		UserInputService.InputChanged:Connect(function(input)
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
				local v4 = 5.2 / math.max(400, gui.AbsoluteSize.Y)
				angle -= offset.X * v4
				v = -offset.X * v4 * 40
				angle2 = math.clamp(angle2 + offset.Y * v4 * 0.5, -0.12, 0.6)
				elapsed = 0
			elseif input.UserInputType == Enum.UserInputType.MouseWheel then
				v2 = math.clamp(v2 - input.Position.Z * 0.1, 0.55, 1.25)
			end
		end)
	)
	table.insert(
		state.conns,
		UserInputService.InputEnded:Connect(function(input)
			if currentInput and (input == currentInput or input.UserInputType == currentInput.UserInputType) then
				currentInput = nil
			end
		end)
	)
	table.insert(
		state.conns,
		UserInputService.TouchPinch:Connect(function(_, scale, _, state)
			if state == Enum.UserInputState.Begin then
				v3 = v2
			end
			if v3 and scale > 0 then
				v2 = math.clamp(v3 / scale, 0.55, 1.25)
			end
		end)
	)
	table.insert(
		state.conns,
		UserInputService.InputBegan:Connect(function(input)
			if input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.Escape then
				CreatureViewer.Close()
			elseif input.KeyCode == Enum.KeyCode.ButtonX then
				show()
			end
		end)
	)
	table.insert(
		state.conns,
		LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
			if LocalPlayer:GetAttribute("IsThrowing") == true then
				CreatureViewer.Close(true)
			end
		end)
	)
	table.insert(
		state.conns,
		LocalPlayer.CharacterAdded:Connect(function()
			CreatureViewer.Close(true)
		end)
	)
	local startTime = os.clock()
	local function render(dt)
		if currentState ~= state then
			return
		end
		local viewportSize = gui.AbsoluteSize
		local w, h = viewportSize.X, viewportSize.Y
		if w <= 0 or h <= 0 then
			return
		end
		local tall = w < h * 0.92
		local scale = if tall
			then math.min((w - 32) / 400, h * 0.49 / 500, 1)
			else math.min((h - 55) / 606, w * 0.42 / 400, 1.15)
		scale = math.max(0.3, scale)
		object6.Scale = scale
		object8.Scale = math.clamp(scale, 0.7, 1)
		object5.AnchorPoint = if tall then Vector2.new(0.5, 1) else Vector2.new(1, 0.5)
		object5.Position = if tall then UDim2.new(0.5, 0, 1, -14) else UDim2.new(1, -22, 0.5, 23)
		object4.Visible = not tall
		local width = if tall then w else math.max(1, w - 400 * scale - 36)
		local height = math.max(1, h - (if tall then scale * 500 + 88 else 58))
		viewport.Position = UDim2.fromOffset(0, 20)
		viewport.Size = UDim2.fromOffset(width, height)
		instance2.Position = UDim2.fromOffset(width * 0.5, height + 49)
		object3.Position = UDim2.fromOffset(width * 0.5, height * 0.5 + 20)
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
		-- Fit the entire turntable, including wide wings and offset pivots.
		local halfAngle = math.atan(math.tan(math.rad(18)) * math.min(1, width / height))
		local distance = math.max(0.65, span.Magnitude * 0.518 * sum / math.sin(halfAngle))
		local direction =
			newVector3(-math.sin(angle) * math.cos(angle2), math.sin(angle2), -math.cos(angle) * math.cos(angle2))
		camera.CFrame = CFrame.lookAt(direction * distance, Vector3.zero)
		if not reducedMotionEnabled then
			object3.Rotation = (os.clock() - startTime) * 5
		end
	end
	render(0)
	table.insert(state.conns, RunService.RenderStepped:Connect(render))
	UIFeedback.Play("Popup")
	if not data.preview and state.handle then
		task.delay(1.1, show)
	end
	return true
end

return CreatureViewer
