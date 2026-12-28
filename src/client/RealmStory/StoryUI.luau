local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local font = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Bold)
local fromRGB = Color3.fromRGB
local result = fromRGB(18, 14, 24)
local textColors = {
	VEYROTH = fromRGB(196, 140, 255),
	["THE RIFTWARDEN"] = fromRGB(255, 150, 214),
	ORVANE = fromRGB(255, 224, 150),
	SYLTHE = fromRGB(140, 196, 255),
	["THE UNHATCHED"] = fromRGB(255, 190, 90),
}
local function mode(): string
	local success, result = pcall(function() return require(ReplicatedStorage.Shared.PadKit).On() end)
	if success and result then return "pad" end
	local lastInputType = UserInputService:GetLastInputType()
	if lastInputType.Name:sub(1, 7) == "Gamepad" then return "pad" end
	if
		UserInputService.TouchEnabled and not UserInputService.MouseEnabled
		or lastInputType == Enum.UserInputType.Touch
	then
		return "touch"
	end
	return "mouse"
end
local byKind = {
	tap = { mouse = "CLICK FAST!", touch = "TAP FAST!", pad = "TAP  R2 !" },
	hold = { mouse = "HOLD THE MOUSE BUTTON!", touch = "HOLD YOUR FINGER DOWN!", pad = "HOLD  R2 !" },
	time = { mouse = "CLICK!", touch = "TAP!", pad = "R2!" },
	throw = { mouse = "CLICK TO THROW!", touch = "TAP TO THROW!", pad = "PRESS  R2  TO THROW!" },
}
local function fn(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end
return function(maid)
	local gui = fn("ScreenGui", {
		Name = "EternalEncounterGui",
		ResetOnSpawn = false,
		DisplayOrder = 8000,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
	})
	gui:SetAttribute("CrossingGui", true)
	gui.Parent = LocalPlayer.PlayerGui
	maid:Add(gui)
	local v = { gui = gui, k = 1 }
	local uiScales = {}
	local function scaled(frame)
		local uiScale = fn("UIScale", {}, frame)
		table.insert(uiScales, uiScale)
		return uiScale
	end
	local function fit()
		local viewportSize = Workspace.CurrentCamera.ViewportSize
		v.k = math.clamp(math.min(viewportSize.X / 1100, viewportSize.Y / 620), 0.58, 1.25)
		for _, uiScale in ipairs(uiScales) do
			uiScale.Scale = v.k
		end
	end
	local function text(items, parent, thickness)
		local textLabel = fn("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = font,
			TextTransparency = 1,
			TextColor3 = Color3.new(1, 1, 1),
		})
		for k, item in pairs(items) do
			textLabel[k] = item
		end
		textLabel.Parent = parent
		return textLabel, fn("UIStroke", { Color = result, Thickness = thickness or 2.5, Transparency = 1 }, textLabel)
	end

	local frame = fn("Frame", {
		Name = "Subtitle",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.955),
		Size = UDim2.fromOffset(780, 96),
	}, gui)
	scaled(frame)
	local textLabel, v2 = text({ Name = "Who", Size = UDim2.new(1, 0, 0, 22), TextSize = 19 }, frame, 2)
	local textLabel2, v3 = text({
		Name = "Line",
		Position = UDim2.fromOffset(0, 23),
		Size = UDim2.new(1, 0, 1, -23),
		TextSize = 27,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, frame, 2.5)
	local state = { t = 0, to = 0, a = 0 }
	function v.say(text2, text3, p: number)
		textLabel.Text = text2
		textLabel2.Text = text3
		textLabel.TextColor3 = textColors[text2] or Color3.new(1, 1, 1)
		textLabel2.TextSize = if #text3 > 74 then 23 else 27
		state.t = p + 0.45
		state.a = math.min(state.a, 0.2)
	end

	local frame2 = fn("Frame", {
		Name = "Chapter",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0.05, 0.9),
		Size = UDim2.fromOffset(640, 92),
	}, gui)
	scaled(frame2)
	local textLabel3, v4 = text({
		Name = "Number",
		Size = UDim2.new(1, 0, 0, 26),
		TextSize = 21,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = fromRGB(212, 170, 255),
	}, frame2, 2)
	local textLabel4, v5 = text({
		Name = "Title",
		Position = UDim2.fromOffset(0, 26),
		Size = UDim2.new(1, 0, 0, 56),
		TextSize = 46,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, frame2, 3)
	local state2 = { t = 0, a = 0 }
	function v.title(text2, text3)
		textLabel3.Text = text2
		textLabel4.Text = text3
		state2.t = 3.1
	end

	local frame3 = fn("Frame", {
		Name = "Prompt",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.76),
		Size = UDim2.fromOffset(520, 150),
	}, gui)
	scaled(frame3)
	local frame4 = fn("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
	}, frame3)
	local uiScale = fn("UIScale", {}, frame4)
	local textLabel5, v6 = text({
		Name = "Hint",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 0, 0, 54),
		TextSize = 42,
		TextColor3 = fromRGB(255, 236, 178),
	}, frame4, 3)
	local function circle(name, p: number, color, thickness)
		local frame = fn("Frame", {
			Name = name,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(p, p),
		}, frame4)
		fn("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame)
		local uiStroke = fn("UIStroke", { Color = result, Thickness = thickness + 3, Transparency = 1 }, frame)
		local frame5 = fn("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, frame)
		fn("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame5)
		local uiStroke2 = fn("UIStroke", { Color = color, Thickness = thickness, Transparency = 1 }, frame5)
		return frame, function(transparency)
			uiStroke.Transparency = math.min(1, transparency + 0.25)
			uiStroke2.Transparency = transparency
		end, uiStroke2
	end
	local _, fn2, uiStroke = circle("Target", 104, fromRGB(255, 255, 255), 5)
	local frame5, fn3, uiStroke2 = circle("Ring", 104, fromRGB(255, 206, 84), 6)
	local frame6 = fn("Frame", {
		Name = "Bar",
		BackgroundColor3 = result,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.5, 34),
		Size = UDim2.fromOffset(330, 22),
	}, frame4)
	fn("UICorner", { CornerRadius = UDim.new(0, 8) }, frame6)
	local uiStroke3 = fn("UIStroke", { Color = result, Thickness = 3, Transparency = 1 }, frame6)
	local frame7 = fn("Frame", {
		Name = "Fill",
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(0, 0, 1, -4),
	}, frame6)
	fn("UICorner", { CornerRadius = UDim.new(0, 6) }, frame7)
	fn(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(fromRGB(255, 236, 150), fromRGB(255, 164, 34)) },
		frame7
	)
	local state3 = { a = 0, pop = 0 }
	function v.gate(kind: string?)
		state3.kind = kind or state3.kind
		state3.on = kind ~= nil
		if kind then
			frame3.Position = UDim2.fromScale(0.5, if kind == "time" then 0.5 else 0.76)
			textLabel5.Text = byKind[kind][mode()]
			textLabel5.TextSize = if kind == "time" then 27 elseif kind == "hold" then 36 else 42
			state3.pop = 1
		end
	end
	function v.beat()
		state3.pop = 1
	end

	local textLabel6, v7 = text({
		Name = "Judge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.6),
		Size = UDim2.fromOffset(500, 70),
		TextSize = 58,
	}, gui, 3.5)
	local uiScale2 = fn("UIScale", {}, textLabel6)
	local v8 = { t = 9 }
	function v.judge(text2)
		textLabel6.Text = text2
		textLabel6.TextColor3 = if text2:find("PERFECT") then fromRGB(255, 214, 72) else fromRGB(150, 240, 150)
		v8.t = 0
	end
	fit()
	maid:Add(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit))
	local function near(p, p2, p3, p4)
		return p + (p2 - p) * (1 - math.exp(-p3 * p4))
	end
	function v.step(dt, p, p2)
		state.t -= dt
		state.a = near(state.a, if state.t > 0 then 1 else 0, dt, 14)
		local remaining = 1 - state.a
		textLabel.TextTransparency = remaining
		v2.Transparency = remaining
		textLabel2.TextTransparency = remaining
		v3.Transparency = remaining
		state2.t -= dt
		state2.a = near(state2.a, if state2.t > 0 then 1 else 0, dt, if state2.t > 0 then 6 else 5)
		local remaining2 = 1 - state2.a
		textLabel3.TextTransparency = remaining2
		v4.Transparency = remaining2
		textLabel4.TextTransparency = remaining2
		v5.Transparency = remaining2
		state3.a = near(state3.a, if state3.on then 1 else 0, dt, 18)
		state3.pop *= math.exp(-dt * 11)
		local remaining3 = 1 - state3.a
		textLabel5.TextTransparency = remaining3
		v6.Transparency = remaining3
		local kind = state3.kind
		if kind == "time" then
			local u = if p2 then p2.u else 1
			if state3.on then
				frame5.Size = UDim2.fromOffset(104 + 190 * (1 - u), 104 + 190 * (1 - u))
				local flag = u > 0.74
				uiStroke.Color = if flag then fromRGB(255, 214, 72) else fromRGB(255, 255, 255)
				uiStroke2.Color = if flag then fromRGB(255, 255, 255) else fromRGB(255, 206, 84)
			end
			fn2(remaining3)
			fn3(remaining3)
		else
			fn2(1)
			fn3(1)
		end
		if kind == "hold" then
			if p2 then
				frame7.Size = UDim2.new(math.clamp(p2.f, 0, 1), math.clamp(p2.f, 0, 1) * -4, 1, -4)
			end
			frame6.BackgroundTransparency = 0.35 + 0.65 * remaining3
			uiStroke3.Transparency = remaining3
			frame7.BackgroundTransparency = remaining3
		else
			frame6.BackgroundTransparency, uiStroke3.Transparency, frame7.BackgroundTransparency = 1, 1, 1
		end
		uiScale.Scale = if kind == "time" then 1 + 0.12 * state3.pop else math.sin(p * 9) * 0.05 + 1 + 0.2 * state3.pop
		v8.t += dt
		local remaining4 = if v8.t < 0.62 then 1 else math.max(0, 1 - (v8.t - 0.62) / 0.25)
		textLabel6.TextTransparency, v7.Transparency = 1 - remaining4, 1 - remaining4
		uiScale2.Scale = v.k * (math.exp(-v8.t * 16) * 0.5 + 1)
		textLabel6.Position = UDim2.new(0.5, 0, 0.6, math.min(1, v8.t) * -18)
	end
	return v
end