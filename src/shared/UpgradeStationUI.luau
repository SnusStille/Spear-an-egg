local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local parent = script.Parent
local success, result = pcall(function() return require(parent:WaitForChild("ShopFxAssets")) end)
local success2, result2 = pcall(function() return require(parent:WaitForChild("HudAssets")) end)
local robux = if success and result and result.Robux then result.Robux else "rbxassetid://129984484765376"

local paw = if success2 and result2 and result2.Icons and result2.Icons.Paw
	then result2.Icons.Paw
	else "rbxassetid://85524473265060"

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(12, 12, 22)
local color2 = Color3.fromRGB(140, 255, 60)
local color3 = Color3.fromRGB(86, 200, 56)
local color4 = Color3.fromRGB(150, 152, 160)
local color5 = Color3.fromRGB(150, 70, 230)
local color6 = Color3.fromRGB(255, 210, 60)

local UpgradeStationUI = {}
UpgradeStationUI.__index = UpgradeStationUI

local machines = {
	Machine = {
		canvas = Vector2.new(360, 295),
		title = "Upgrade Machine",
		titleH = 62,
		lvH = 62,
		xpH = 34,
		btnH = 96,
		robux = true,
	},
	Plot = {
		canvas = Vector2.new(400, 284),
		title = "Upgrade Pen",
		titleH = 72,
		lvH = 72,
		xpH = 0,
		btnH = 104,
		robux = false,
	},
}

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function txt(parent, name: string, text: string, textColor: Color3, thickness: number, items)
	local textLabel = new("TextLabel", {
		Name = name,
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = text,
		TextColor3 = textColor,
		TextScaled = true,
		ZIndex = 3,
	}, parent)
	new("UIStroke", { Thickness = thickness, Color = color, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
	for k, item in pairs(items) do
		textLabel[k] = item
	end
	return textLabel
end
local function tw(instance, duration: number, goal, p)
	TweenService:Create(instance, TweenInfo.new(duration, p or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
		:Play()
end

local function button(frame, name: string, position: UDim2, size: UDim2, backgroundColor: Color3, callback)
	local textButton = new("TextButton", {
		Name = name,
		Position = position,
		Size = size,
		BackgroundColor3 = backgroundColor,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 3,
	}, frame)
	new("UICorner", { CornerRadius = UDim.new(0, 14) }, textButton)
	new("UIStroke", { Thickness = 4, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, textButton)
	local uiScale = new("UIScale", {}, textButton)
	textButton.Activated:Connect(function()
		uiScale.Scale = 0.93
		tw(uiScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
		callback()
	end)
	textButton.MouseEnter:Connect(function()
		tw(uiScale, 0.1, { Scale = 1.04 })
	end)
	textButton.MouseLeave:Connect(function()
		tw(uiScale, 0.12, { Scale = 1 })
	end)
	return textButton
end

function UpgradeStationUI.new(instance, kind: string, callback, parent2, callback2)
	local machine = machines[kind] or machines.Machine
	local x = machine.canvas.X
	local y = machine.canvas.Y
	local self = (setmetatable({}, UpgradeStationUI))
	self.kind = kind
	local gui = new("SurfaceGui", {
		Name = "UpgradeScreen_" .. kind, Adornee = instance, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
		CanvasSize = machine.canvas, LightInfluence = 0, MaxDistance = 170, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	self.gui = gui
	local frame = new("Frame", { Name = "Root", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, gui)
	local yOffset = 10

	local v = if kind == "Plot" then machine.titleH + 6 else 0
	self.title = txt(frame, "Title", machine.title, white, 5, {
		Position = UDim2.fromOffset(14 + v, yOffset),
		Size = UDim2.new(1, -28 - v, 0, machine.titleH),
	})
	if kind == "Plot" then
		new("ImageLabel", {
			Name = "Egg", BackgroundTransparency = 1, Image = paw, ScaleType = Enum.ScaleType.Fit,
			Position = UDim2.fromOffset(12, yOffset - 4), Size = UDim2.fromOffset(v, v),
			ZIndex = 3,
		}, frame)
	end

	yOffset += machine.titleH
	self.levelLabel = txt(frame, "Level", "", color2, 5, {
		Position = UDim2.fromOffset(14, yOffset),
		Size = UDim2.new(1, -28, 0, machine.lvH),
		RichText = true,
	})
	self.levelScale = new("UIScale", {}, self.levelLabel)
	yOffset += machine.lvH
	if machine.xpH > 0 then
		self.xpLabel = txt(
			frame,
			"Xp",
			"",
			Color3.fromRGB(255, 214, 74),
			4,
			{ Position = UDim2.fromOffset(14, yOffset), Size = UDim2.new(1, -28, 0, machine.xpH) }
		)
		local _ = yOffset + machine.xpH
	end

	local yOffset2 = y - machine.btnH - 12
	local xOffset = if machine.robux then 124 else 0
	local v2 = if machine.robux then 10 else 0
	local buyW = x - 28 - xOffset - v2
	self.buyBtn = button(
		frame,
		"Buy",
		UDim2.fromOffset(14, yOffset2),
		UDim2.fromOffset(buyW, machine.btnH),
		color3,
		function()
			if self.state and not self.state.max then callback() end
		end
	)

	local textButton = new("TextButton", {
		Name = "BuyArea",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 2,
	}, frame)
	local uiScale = self.buyBtn:FindFirstChildOfClass("UIScale")

	local UserInputService = game:GetService("UserInputService")
	local currentState
	local function pointer(input): Vector2
		if input.UserInputType == Enum.UserInputType.Touch then
			return Vector2.new(input.Position.X, input.Position.Y)
		end
		return UserInputService:GetMouseLocation()
	end
	textButton.InputBegan:Connect(function(input)
		local userInputType = input.UserInputType
		if userInputType ~= Enum.UserInputType.MouseButton1 and userInputType ~= Enum.UserInputType.Touch then
			return
		end
		if currentState and currentState.conn then currentState.conn:Disconnect() end
		local state = { io = input, start = pointer(input), t0 = os.clock(), moved = false }
		state.conn = UserInputService.InputChanged:Connect(function(input2)
			if
				(
					input2 == input
					or userInputType == Enum.UserInputType.MouseButton1
						and input2.UserInputType == Enum.UserInputType.MouseMovement
				)
				and (pointer(if input2 == input then input else input2) - state.start).Magnitude > 12
			then
				state.moved = true
			end
		end)
		currentState = state
	end)
	textButton.InputEnded:Connect(function(input)
		if currentState and currentState.io == input and currentState.conn then
			currentState.conn:Disconnect()
			currentState.conn = nil
		end
	end)
	textButton.Activated:Connect(function()
		local previousState = currentState
		currentState = nil
		if previousState and previousState.conn then previousState.conn:Disconnect() end
		if
			not previousState
			or previousState.moved
			or os.clock() - previousState.t0 > 0.6
			or (pointer(previousState.io) - previousState.start).Magnitude > 12
		then
			return
		end
		if self.state and not self.state.max then
			if uiScale then
				uiScale.Scale = 0.93
				tw(uiScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
			end
			callback()
		end
	end)
	self.price = txt(self.buyBtn, "Price", "", white, 5, {
		Position = UDim2.fromOffset(8, 6),
		Size = UDim2.new(1, -16, 1, -12),
	})

	self.readyGlow = new("UIStroke", {
		Name = "ReadyGlow", Thickness = 6, Color = Color3.fromRGB(190, 255, 150), Transparency = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, self.buyBtn)
	self.readyShine = new("Frame", {
		Name = "ReadyShine",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, self.buyBtn)
	new("UICorner", { CornerRadius = UDim.new(0, 12) }, self.readyShine)
	self.readyGrad = new("UIGradient", {
		Rotation = 20,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1),
			NumberSequenceKeypoint.new(0.5, 0.55), NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1),
		}),
	}, self.readyShine)
	if machine.robux then
		local robuxBtn = button(
			frame,
			"Robux",
			UDim2.fromOffset(14 + buyW + v2, yOffset2),
			UDim2.fromOffset(xOffset, machine.btnH),
			color5,
			function()
				if callback2 then callback2() end
			end
		)
		new("ImageLabel", {
			Name = "Icon", BackgroundTransparency = 1, Image = robux, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(48, 48),
			ZIndex = 4,
		}, robuxBtn)
		local textLabel = txt(robuxBtn, "Amount", "49", white, 4, {
			Position = UDim2.new(0, 62, 0, 14),
			Size = UDim2.new(1, -70, 1, -28),
		})

		pcall(function()
			require(parent:WaitForChild("LivePrice")).Bind("MachineLevel", 49, function(text): boolean
				if textLabel.Parent then
					textLabel.Text = tostring(text)
					return true
				end
				return false
			end)
		end)
		self.robuxBtn = robuxBtn

		local buyWFull, btnH = x - 28, machine.btnH
		self.buyW = buyW
		self.buyWFull = buyWFull
		self.btnH = btnH
	end

	self.maxLabel = txt(frame, "Max", "MAX LEVEL", color6, 5, {
		Position = UDim2.fromOffset(14, yOffset2 + 8),
		Size = UDim2.new(1, -28, 0, machine.btnH - 16),
		Visible = false,
	})
	self.flash = new("Frame", {
		Name = "Flash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, frame)
	gui.Parent = parent2 or Players.LocalPlayer:WaitForChild("PlayerGui")

	self.conns = {}
	local function off(surfaceGui)
		if surfaceGui.Name ~= "IdleScreen" or not surfaceGui:IsA("SurfaceGui") then return end
		surfaceGui.Enabled = false
		table.insert(self.conns, surfaceGui:GetPropertyChangedSignal("Enabled"):Connect(function()
			if self.gui and surfaceGui.Enabled then surfaceGui.Enabled = false end
		end))
	end
	for _, child in ipairs(instance:GetChildren()) do
		off(child)
	end
	table.insert(self.conns, instance.ChildAdded:Connect(off))

	for _, button2 in ipairs(gui:GetDescendants()) do
		if button2:IsA("GuiButton") then button2.Selectable = false end
	end
	pcall(function()
		require(parent:WaitForChild("PadKit")).World(gui, {
			face = instance, label = kind == "Plot" and "Upgrade plot" or "Upgrade trainer",
			use = function()
				if self.state and not self.state.max then
					if uiScale then
						uiScale.Scale = 0.93
						tw(uiScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
					end
					callback()
				end
			end,
			ready = function(): boolean return self.state ~= nil and not self.state.max end,
			robux = if callback2 and machine.robux then callback2 else nil,
			robuxShown = function() return self.robuxBtn ~= nil and self.robuxBtn.Visible end,
		})
	end)
	return self
end

function UpgradeStationUI:set(state)
	self.state = state
	local row = state.rows and state.rows[1]
	if self.kind == "Plot" and row then
		self.levelLabel.Text =
			if state.max or not row.nxt then tostring(row.cur) else tostring(row.cur) .. " → " .. tostring(row.nxt)
	elseif state.max then
		self.levelLabel.Text = ("Lv. %d"):format(state.level)
	else
		self.levelLabel.Text = ("Lv. %d &gt; Lv. %d"):format(state.level, state.nextLevel)
	end
	if self.xpLabel then
		local row2 = state.rows and state.rows[1]
		self.xpLabel.Text = if row2
			then (if state.max then row2.cur .. " " .. (row2.unit or "XP / throw") else row2.delta or "")
			else ""
	end
	self.buyBtn.Visible = not state.max
	if self.robuxBtn then
		local robux = not state.max and state.robux ~= false
		self.robuxBtn.Visible = robux
		if self.buyW then
			self.buyBtn.Size = UDim2.fromOffset(if robux then self.buyW else self.buyWFull, self.btnH)
		end
	end
	self.maxLabel.Visible = state.max
	self.maxLabel.Text = state.soon and "COMING SOON" or "MAX LEVEL"
	if not state.max then
		self.price.Text = state.cost
		self.buyBtn.BackgroundColor3 = if state.afford then color3 else color4
	end
end

function UpgradeStationUI:step(dt: number)
	local state = self.state
	local afford = state ~= nil and not state.max and state.afford == true
	if self.readyGlow then
		self.readyGlow.Transparency = if afford then math.sin(dt * 2.6) * 0.35 + 0.45 else 1
	end
	if self.readyShine then
		if afford then
			local v = dt % 3.2 / 3.2
			self.readyShine.BackgroundTransparency = 0
			self.readyGrad.Offset = Vector2.new(v * 2.4 + -1.2, 0)
		else
			self.readyShine.BackgroundTransparency = 1
		end
	end
end

function UpgradeStationUI:celebrate()
	self.flash.BackgroundColor3 = white
	self.flash.BackgroundTransparency = 0.5
	tw(self.flash, 0.35, { BackgroundTransparency = 1 })
	self.levelScale.Scale = 1.25
	tw(self.levelScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
end

function UpgradeStationUI:fail()
	local buyBtn = self.buyBtn
	local position = buyBtn.Position
	task.spawn(function()
		for _, xOffset in ipairs({ -8, 7, -5, 3, 0 }) do
			buyBtn.Position = position + UDim2.fromOffset(xOffset, 0)
			task.wait(0.035)
		end
		buyBtn.Position = position
	end)
end

function UpgradeStationUI:destroy()
	for _, conn in ipairs(self.conns or {}) do
		conn:Disconnect()
	end
	self.conns = nil
	if self.gui then self.gui:Destroy() end
	self.gui = nil
end

return UpgradeStationUI