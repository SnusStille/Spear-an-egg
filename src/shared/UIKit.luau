local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local success, result = pcall(function() return require(Shared:WaitForChild("ShopFxAssets")) end)

local UIKit = {}

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
local color = Color3.fromRGB(18, 18, 22)

local closeX = if success and result and result.CloseX then result.CloseX else "rbxassetid://113973649143157"
UIKit.FONT = FredokaOne
UIKit.WHITE = white
UIKit.INK = color
UIKit.STUDS = "rbxassetid://91886208165707"

UIKit.C = {
	Green = { Color3.fromRGB(170, 245, 70), Color3.fromRGB(76, 196, 40) },
	Blue = { Color3.fromRGB(96, 176, 255), Color3.fromRGB(34, 104, 220) },
	Red = { Color3.fromRGB(240, 60, 52), Color3.fromRGB(196, 24, 28) },
	Orange = { Color3.fromRGB(255, 196, 80), Color3.fromRGB(242, 120, 30) },
	Yellow = { Color3.fromRGB(255, 236, 60), Color3.fromRGB(246, 190, 0) },
	Purple = { Color3.fromRGB(200, 140, 255), Color3.fromRGB(130, 70, 230) },
	Grey = { Color3.fromRGB(170, 170, 178), Color3.fromRGB(118, 118, 128) },
	Panel = { Color3.fromRGB(62, 66, 84), Color3.fromRGB(40, 42, 56) },
	Row = { Color3.fromRGB(78, 82, 102), Color3.fromRGB(60, 62, 80) },
	CloseRed = { Color3.fromRGB(255, 112, 112), Color3.fromRGB(198, 22, 40) },
}

UIKit.HOVER_LIGHT = 0.1
UIKit.PRESS_DARK = 0.16
UIKit.HOVER_DARK = 0.22
UIKit.LIP = 6

local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
UIKit.new = new
local function ink(parent, thickness)
	return new("UIStroke", {
		Thickness = thickness,
		Color = color,
		LineJoinMode = Enum.LineJoinMode.Round,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end
UIKit.ink = ink
local function grad(parent, p, color)
	return new("UIGradient", { Color = ColorSequence.new(p, color), Rotation = 90 }, parent)
end
UIKit.grad = grad
local function studs(parent, value: number?, imageTransparency, zIndex)
	return new("ImageLabel", {
		Name = "Studs", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "rbxassetid://91886208165707", ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(value or 22, value or 22), ImageTransparency = imageTransparency or 0.82, ZIndex = zIndex
			or 1,
	}, parent)
end
UIKit.studs = studs
function UIKit.Label(parent, text, textSize, options)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = text,
		TextSize = textSize,
		TextColor3 = white,
	}, parent)
	local uiStroke = new(
		"UIStroke",
		{ Thickness = math.max(2, textSize / 9), Color = color, LineJoinMode = Enum.LineJoinMode.Round },
		textLabel
	)
	for k, option in pairs(options or {}) do
		textLabel[k] = option
	end
	return textLabel, uiStroke
end
local function tween(instance, duration, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end
UIKit.tween = tween

local function mouseHover(): boolean
	if not UserInputService.MouseEnabled then return false end
	local lastInputType = UserInputService:GetLastInputType()
	return lastInputType ~= Enum.UserInputType.Touch and lastInputType.Name:find("Gamepad") == nil
end
UIKit.mouseHover = mouseHover
local function reducedMotion()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end

function UIKit.Radius(x: number): number
	return math.clamp(math.floor(x * 0.18 + 0.5), 6, 14)
end
local function edgeFor(offset: number): number
	return math.clamp(offset / 15, 2.5, 4)
end
local function seq(list): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], item[2]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end

local result2 = seq({
	{ 0, 1 },
	{ 0.095, 1 },
	{ 0.105, 0.5 },
	{ 0.2, 0.5 },
	{ 0.21, 1 },
	{ 0.235, 1 },
	{ 0.243, 0.6 },
	{ 0.268, 0.6 },
	{ 0.276, 1 },
	{ 1, 1 },
})

local bands = seq({
	{ 0, 1 },
	{ 0.06, 1 },
	{ 0.075, 0.42 },
	{ 0.2, 0.42 },
	{ 0.215, 1 },
	{ 0.245, 1 },
	{ 0.255, 0.52 },
	{ 0.29, 0.52 },
	{ 0.3, 1 },
	{ 1, 1 },
})
UIKit.BUTTON_BANDS = result2
UIKit.CLOSE_BANDS = bands

function UIKit.Streak(face, options)
	options = options or {}
	local frame = new("Frame", {
		Name = options.name or "Streak", Size = UDim2.fromScale(1, 1), BackgroundColor3 = options.tint or white, BorderSizePixel = 0,
		ZIndex = options.z or face.ZIndex,
		Active = false,
	}, face)
	local uiCorner = new("UICorner", { CornerRadius = UDim.new(0, options.r or 0) }, frame)
	local uiGradient = new(
		"UIGradient",
		{ Transparency = options.bands or result2, Rotation = options.angle or 32 },
		frame
	)
	local angle = math.rad(options.angle or 32)
	local function fitRot()
		local absoluteSize = frame.AbsoluteSize
		if absoluteSize.X < 2 or absoluteSize.Y < 2 then return end
		uiGradient.Rotation = math.deg(math.atan(math.tan(angle) * absoluteSize.Y / absoluteSize.X))
	end
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitRot)
	fitRot()
	return frame, uiGradient, uiCorner
end

function UIKit.Dress(face, options)
	options = options or {}
	local z = options.z or face.ZIndex
	local r = options.r or 10
	local parts = {}
	local list = {}
	if options.corner ~= false and not face:FindFirstChildOfClass("UICorner") then
		table.insert(list, new("UICorner", { CornerRadius = UDim.new(0, r) }, face))
	end
	local faceStuds = face:FindFirstChild("Studs") or face:FindFirstChildWhichIsA("ImageLabel")
	if
		faceStuds
		and faceStuds:IsA("ImageLabel")
		and faceStuds.Image == "rbxassetid://91886208165707"
		and not faceStuds:FindFirstChildOfClass("UICorner")
	then
		table.insert(list, new("UICorner", { CornerRadius = UDim.new(0, r) }, faceStuds))
	end
	local v = { parts = parts }
	if options.shade ~= false then
		local frame = new("Frame", {
			Name = "LowShade", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.5), BackgroundColor3 = black,
			BorderSizePixel = 0,
			ZIndex = z,
			Active = false,
		}, face)
		table.insert(list, new("UICorner", { CornerRadius = UDim.new(0, r) }, frame))
		new("UIGradient", { Rotation = 90, Transparency = seq({ { 0, 1 }, { 0.5, 0.9 }, { 1, 0.74 } }) }, frame)
		table.insert(parts, { frame, "BackgroundTransparency", 0 })
	end
	if options.gloss ~= false then
		local frame = new("Frame", {
			Name = "Gloss",
			Size = UDim2.fromScale(1, 0.52),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = z,
			Active = false,
		}, face)
		table.insert(list, new("UICorner", { CornerRadius = UDim.new(0, r) }, frame))
		new("UIGradient", { Rotation = 90, Transparency = seq({ { 0, 0.72 }, { 0.75, 0.94 }, { 1, 1 } }) }, frame)
		table.insert(parts, { frame, "BackgroundTransparency", 0 })
	end
	if options.streak ~= false then
		local tint = (options.top or white):Lerp(white, 0.62)
		local streak, _, uiCorner = UIKit.Streak(face, { r = r, tint = tint, z = z, bands = options.bands })
		table.insert(list, uiCorner)
		v.streak = streak
		table.insert(parts, { streak, "BackgroundTransparency", 0 })
		function v.setTint(tint: Color3)
			streak.BackgroundColor3 = tint:Lerp(white, 0.62)
		end
	else
		function v.setTint(_) end
	end
	if options.rim ~= false then
		local frame = new("Frame", {
			Name = "InnerRim",
			Position = UDim2.fromOffset(2, 2),
			Size = UDim2.new(1, -4, 1, -4),
			BackgroundTransparency = 1,
			ZIndex = z,
			Active = false,
		}, face)
		local rimCorner = new("UICorner", { CornerRadius = UDim.new(0, math.max(0, r - 2)) }, frame)
		local uiStroke = new(
			"UIStroke",
			{ Thickness = 1.5, Color = white, Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
			frame
		)
		new("UIGradient", { Rotation = 90, Transparency = seq({ { 0, 0.15 }, { 0.5, 0.7 }, { 1, 0.92 } }) }, uiStroke)
		v.rimCorner = rimCorner
		table.insert(parts, { uiStroke, "Transparency", 0.35 })
	end
	function v.setRadius(offset: number)
		for _, item in ipairs(list) do
			item.CornerRadius = UDim.new(0, offset)
		end
		if v.rimCorner then v.rimCorner.CornerRadius = UDim.new(0, math.max(0, offset - 2)) end
	end
	return v
end

function UIKit.Press(state)
	local debounce = false
	local flag = false
	local lipY = state.lipY or UIKit.LIP
	local sink = state.sink or math.max(2, math.floor(lipY * 0.6))
	local backgroundTransparency = state.shadow and state.shadow.BackgroundTransparency or 0
	local function colors(alpha: number, color: Color3)
		if not state.grad or not state.top then return end
		if state.mid then
			state.grad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, state.top:Lerp(color, alpha)),
				ColorSequenceKeypoint.new(0.5, state.mid:Lerp(color, alpha)),
				ColorSequenceKeypoint.new(1, state.bot:Lerp(color, alpha)),
			})
		else
			state.grad.Color = ColorSequence.new(state.top:Lerp(color, alpha), state.bot:Lerp(color, alpha))
		end
	end
	local function apply()
		if flag then
			colors(UIKit.PRESS_DARK, black)
		elseif debounce then
			colors(UIKit.HOVER_LIGHT, white)
		else
			colors(0, white)
		end
		local reducedMotion2 = reducedMotion()
		local tweenInfo = TweenInfo.new(if flag then 0.06 else 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local v = if reducedMotion2 then 0 else 2

		if state.face then
			TweenService:Create(state.face, tweenInfo, {
				Position = UDim2.fromOffset(0, if flag then sink elseif debounce then -v else 0),
			}):Play()
		end
		if state.lip then
			TweenService:Create(state.lip, tweenInfo, {
				Position = UDim2.fromOffset(0, lipY + (if debounce and not flag then -v else 0)),
			}):Play()
		end
		if state.shadow then
			TweenService:Create(state.shadow, tweenInfo, {
				BackgroundTransparency =
					if flag then math.min(1, backgroundTransparency + 0.1) else backgroundTransparency,
			}):Play()
		end
		if state.pop and not reducedMotion2 then
			TweenService:Create(state.pop, tweenInfo, { Scale = if debounce and not flag then 1.02 else 1 }):Play()
		end
	end
	local hit = state.hit
	hit:SetAttribute("NoUIFeedback", true)
	hit.MouseEnter:Connect(function()
		if debounce or not mouseHover() then
			return
		end
		debounce = true
		apply()
		if state.sound ~= false then UIFeedback.Play("Hover") end
	end)
	hit.MouseLeave:Connect(function()
		debounce = false
		flag = false
		apply()
	end)

	hit.SelectionGained:Connect(function()
		if debounce then return end
		debounce = true
		apply()
		if state.sound ~= false then UIFeedback.Play("Hover") end
	end)
	hit.SelectionLost:Connect(function()
		debounce = false
		flag = false
		apply()
	end)
	hit.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			flag = true
			apply()
		end
	end)
	hit.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			flag = false
			if input.UserInputType == Enum.UserInputType.Touch then debounce = false end
			apply()
		end
	end)
	return {
		refresh = apply,
		setColors = function(top, bot, mid)
			state.top = top
			state.bot = bot
			state.mid = mid
			apply()
		end,
	}
end

function UIKit.Button(parent, options)
	options = options or {}
	local colors = options.colors or UIKit.C.Green
	local top, bot = colors[1], colors[2]
	local mid = top:Lerp(bot, 0.5)
	local size = options.size or UDim2.fromOffset(220, 56)
	local z = options.z or 1
	local offset = if size.Y.Offset > 0 and size.Y.Scale == 0 then size.Y.Offset else 50
	local r = UIKit.Radius(offset)
	local edge = options.edge or edgeFor(offset)
	local lipY = if options.noLip then 0 else math.clamp(math.floor(offset * 0.1 + 0.5), 4, 6)
	local holder = new("Frame", {
		Name = options.name or "Button", Size = size, Position = options.position or UDim2.new(), AnchorPoint = options.anchor
			or Vector2.zero,
		BackgroundTransparency = 1,
		ZIndex = z, LayoutOrder = options.order or 0,
	}, parent)
	local pop = new("UIScale", { Name = "Pop" }, holder)
	local list = {}

	local shadow = new("Frame", {
		Name = "Shadow", Position = UDim2.fromOffset(2, lipY + 3), Size = UDim2.new(1, -4, 1, 0), BackgroundColor3 = black, BackgroundTransparency = 0.8,
		BorderSizePixel = 0,
		ZIndex = z,
	}, holder)
	local uiCorner = new("UICorner", { CornerRadius = UDim.new(0, r + 2) }, shadow)
	local lip
	if not options.noLip then
		lip = new("Frame", {
			Name = "Lip",
			Position = UDim2.fromOffset(0, lipY),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = bot:Lerp(color, 0.42),
			BorderSizePixel = 0,
			ZIndex = z,
		}, holder)
		table.insert(list, new("UICorner", { CornerRadius = UDim.new(0, r) }, lip))
		ink(lip, edge)
	end
	local face = new("Frame", {
		Name = "FaceArt",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = z,
	}, holder)
	table.insert(list, new("UICorner", { CornerRadius = UDim.new(0, r) }, face))
	local grad2 = new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, top),
			ColorSequenceKeypoint.new(0.5, mid),
			ColorSequenceKeypoint.new(1, bot),
		}),
	}, face)
	local stroke = ink(face, edge)
	local parent2 = studs(face, options.tile or 22, 0.86, z)
	table.insert(list, new("UICorner", { CornerRadius = UDim.new(0, r) }, parent2))
	local dress = UIKit.Dress(face, {
		r = r,
		top = top,
		z = z,
		corner = false,
		streak = not options.plain,
		gloss = true,
		shade = true,
		rim = true,
	})
	local label
	if options.text then
		label = UIKit.Label(face, options.text, options.textSize or 28, {
			Name = "Label",
			Size = UDim2.fromScale(1, 1),
			ZIndex = z + 2,
			TextScaled = false,
		})
		if options.icon then
			local iconPx = options.iconPx or math.floor(offset * 0.7)
			label.Size = UDim2.new(1, -(iconPx + 10), 1, 0)
			label.Position = UDim2.fromOffset(iconPx + 10, 0)
			new("ImageLabel", {
				Name = "Icon", BackgroundTransparency = 1, Image = options.icon, Size = UDim2.fromOffset(iconPx, iconPx), Position = UDim2.new(0, 10, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5), ZIndex = z + 2, ScaleType = Enum.ScaleType.Fit,
			}, face)
		end
	end
	if not (size.Y.Offset > 0) or size.Y.Scale ~= 0 then
		local function refit()
			local ratio = holder.AbsoluteSize.Y / math.max(pop.Scale, 0.01)
			if ratio < 4 then return end
			local radius = UIKit.Radius(ratio)
			for _, item in ipairs(list) do
				item.CornerRadius = UDim.new(0, radius)
			end
			uiCorner.CornerRadius = UDim.new(0, radius + 2)
			dress.setRadius(radius)
		end
		holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
		task.defer(refit)
	end
	local hit = new("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = z + 4,
		AutoButtonColor = false,
	}, holder)
	local press = UIKit.Press({
		hit = hit,
		face = face,
		lip = lip,
		shadow = shadow,
		grad = grad2,
		top = top,
		bot = bot,
		mid = mid,
		pop = pop,
		sound = options.sound,
		lipY = lipY,
	})
	local v = {
		holder = holder,
		hit = hit,
		face = face,
		label = label,
		grad = grad2,
		pop = pop,
		lip = lip,
		shadow = shadow,
		stroke = stroke,
	}
	function v.setColors(list)
		local lerped = list[1]:Lerp(list[2], 0.5)
		press.setColors(list[1], list[2], lerped)
		if lip then lip.BackgroundColor3 = list[2]:Lerp(color, 0.42) end
		dress.setTint(list[1])
	end
	function v.setText(text)
		if label then label.Text = text end
	end
	if options.onClick then
		hit.Activated:Connect(function()
			if options.click ~= false then UIFeedback.Play("Click") end
			options.onClick()
		end)
	end
	return v
end

function UIKit.Close(parent, options)
	options = options or {}
	local px = options.px or 52
	local z = options.z or 6
	local r = math.clamp(math.floor(px * 0.22 + 0.5), 6, 16)
	local clamped = math.clamp(px / 16, 2.5, 4)
	local lipY = math.clamp(math.floor(px * 0.08 + 0.5), 3, 6)
	local color = Color3.fromRGB(255, 112, 112)
	local color2 = Color3.fromRGB(238, 52, 62)
	local color3 = Color3.fromRGB(194, 20, 38)
	local holder = new("Frame", {
		Name = options.name or "Close", Size = UDim2.fromOffset(px, px), Position = options.position or UDim2.new(), AnchorPoint = options.anchor
			or Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		ZIndex = z,
	}, parent)
	local pop = new("UIScale", { Name = "Pop" }, holder)
	local shadow = new("Frame", {
		Name = "Shadow", Position = UDim2.fromOffset(1, lipY + 2), Size = UDim2.new(1, -2, 1, 0), BackgroundColor3 = black, BackgroundTransparency = 0.8,
		BorderSizePixel = 0,
		ZIndex = z,
	}, holder)
	new("UICorner", { CornerRadius = UDim.new(0, r + 2) }, shadow)
	local lip = new("Frame", {
		Name = "Lip",
		Position = UDim2.fromOffset(0, lipY),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(120, 10, 24),
		BorderSizePixel = 0,
		ZIndex = z,
	}, holder)
	new("UICorner", { CornerRadius = UDim.new(0, r) }, lip)

	ink(lip, clamped)
	local face = new("Frame", {
		Name = "FaceArt",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = z,
	}, holder)
	new("UICorner", { CornerRadius = UDim.new(0, r) }, face)
	local grad2 = new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color),
			ColorSequenceKeypoint.new(0.5, color2),
			ColorSequenceKeypoint.new(1, color3),
		}),
	}, face)
	ink(face, clamped)
	UIKit.Dress(face, { r = r, top = Color3.fromRGB(255, 150, 150), z = z, corner = false, bands = bands })
	local rounded = math.floor(px * 0.64)
	local x = new("ImageLabel", {
		Name = "X", BackgroundTransparency = 1, Image = closeX, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(rounded, rounded), ZIndex = z + 2,
	}, face)
	local v = if UserInputService.TouchEnabled then math.floor(px * 0.4) else 0
	local udim = UDim2.new(1, v, 1, v)
	local udim_2 = UDim2.fromOffset(-v / 2, -v / 2)
	local hit = new("TextButton", {
		Name = "Hit",
		Size = udim,
		Position = udim_2,
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = z + 4,
		AutoButtonColor = false,
	}, holder)
	if options.onClick then
		pcall(function()
			require(script.Parent:WaitForChild("PadKit")).Closers[hit] = options.onClick
			hit.Destroying:Once(function()
				require(script.Parent:WaitForChild("PadKit")).Closers[hit] = nil
			end)
		end)
	end
	UIKit.Press({
		hit = hit,
		face = face,
		lip = lip,
		shadow = shadow,
		grad = grad2,
		top = color,
		mid = color2,
		bot = color3,
		pop = pop,
		lipY = lipY,
	})

	local debounce = false
	local list
	hit.InputBegan:Connect(function(input)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		if debounce then return end
		debounce = true
		list = { hit.AnchorPoint, hit.Position, hit.Size }
		hit.AnchorPoint, hit.Position, hit.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.new(1, 260, 1, 260)
	end)
	local function release()
		if not debounce then return end
		debounce = false
		local list2 = list
		task.defer(function()
			if list2 and not debounce then
				hit.AnchorPoint, hit.Position, hit.Size = list2[1], list2[2], list2[3]
			end
		end)
	end
	UserInputService.InputEnded:Connect(function(input)
		if
			debounce
			and (
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			release()
		end
	end)
	hit.MouseLeave:Connect(function()
		if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
			release()
		end
	end)

	if options.onClick then
		hit.Activated:Connect(function()
			if options.click ~= false then UIFeedback.Play("Click") end
			options.onClick()
		end)
	end
	return { holder = holder, hit = hit, face = face, grad = grad2, pop = pop, x = x, lip = lip, shadow = shadow }
end

function UIKit.Header(parent, options)
	options = options or {}
	local colors = options.colors or UIKit.C.Orange
	local height = options.height or 70
	local bar = new("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = options.z or 2,
	}, parent)
	grad(bar, colors[1], colors[2])
	ink(bar, 4)
	studs(bar, 20, 0.84, options.z or 2)
	for i = 0, 7 do
		new("Frame", {
			Name = "Stripe", Size = UDim2.fromOffset(26, height * 2.2), Position = UDim2.new(0, i * 62 + 150, 0, -height * 0.6), Rotation = 30,
			BackgroundColor3 = white, BackgroundTransparency = 0.84, BorderSizePixel = 0, ZIndex = options.z or 2,
		}, bar)
	end
	local xOffset = 18
	if options.icon then
		local scaledHeight = math.floor(height * 0.92)
		new("ImageLabel", {
			Name = "Icon", BackgroundTransparency = 1, Image = options.icon, Size = UDim2.fromOffset(scaledHeight, scaledHeight), Position = UDim2.new(0, 12, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5), ScaleType = Enum.ScaleType.Fit, ZIndex = (options.z or 2) + 3, Rotation = options.iconRot
				or -6,
		}, bar)
		xOffset = scaledHeight + 12 + 8
	end
	local title, uiStroke = UIKit.Label(bar, options.title or "", options.textSize or math.floor(height * 0.62), {
		Name = "Title", TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(xOffset, 0), Size = UDim2.new(1, -xOffset - 80, 1, 0), ZIndex = (options.z or 2) + 3,
	})
	uiStroke.Thickness = math.max(3.5, (options.textSize or height * 0.62) / 11)
	return { bar = bar, title = title }
end

function UIKit.PremiumHeader(parent, options)
	options = options or {}
	local colors = options.colors or {
		Color3.fromRGB(255, 236, 128),
		Color3.fromRGB(250, 196, 48),
		Color3.fromRGB(222, 140, 18),
	}
	local height = options.height or 64
	local z = options.z or 2
	local bar = new("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = z,
	}, parent)
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, colors[1]),
			ColorSequenceKeypoint.new(0.5, colors[2]),
			ColorSequenceKeypoint.new(1, colors[3]),
		}),
	}, bar)
	local frame = new("Frame", {
		Name = "Base",
		Size = UDim2.new(1, 0, 0, math.floor(height * 0.3)),
		Position = UDim2.new(0, 0, 1, -math.floor(height * 0.3)),
		BackgroundColor3 = colors[3]:Lerp(black, 0.12),
		BorderSizePixel = 0,
		ZIndex = z,
	}, bar)
	new("UIGradient", { Rotation = 90, Transparency = seq({ { 0, 1 }, { 1, 0.2 } }) }, frame)
	studs(bar, 22, 0.88, z)
	local frame2 = new("Frame", {
		Name = "Reflections",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0.34, 0, 0.5, 0),
		Size = UDim2.fromOffset(420, 420),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = z,
	}, bar)
	new("UIGradient", {
		Rotation = 30,
		Transparency = seq({
			{ 0, 1 }, { 0.3, 1 }, { 0.305, 0.8 }, { 0.36, 0.8 }, { 0.365, 1 }, { 0.42, 1 }, { 0.425, 0.86 },
			{ 0.45, 0.86 }, { 0.455, 1 }, { 0.52, 1 }, { 0.525, 0.78 }, { 0.585, 0.78 }, { 0.59, 1 }, { 1, 1 },
		}),
	}, frame2)
	local frame3 = new("Frame", {
		Name = "Gloss",
		Size = UDim2.new(1, 0, 0.5, 0),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = z,
	}, bar)
	new("UIGradient", { Rotation = 90, Transparency = seq({ { 0, 0.8 }, { 1, 1 } }) }, frame3)
	local title, uiStroke = UIKit.Label(bar, options.title or "", options.textSize or math.floor(height * 0.62), {
		Name = "Title", TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(options.titleX or 20, 0), Size = UDim2.new(1, -(options.titleX or 20) - 90, 1, 0), ZIndex = z
			+ 3,
	})
	uiStroke.Thickness = math.max(3.2, (options.textSize or height * 0.62) / 11)
	if options.titleColors then
		grad(title, options.titleColors[1], options.titleColors[2])
	end
	return { bar = bar, title = title }
end

function UIKit.Toggle(parent, options)
	options = options or {}
	local x = options.size and options.size.X or 112
	local y = options.size and options.size.Y or 46
	local z = options.z or 3
	local holder = new("Frame", {
		Name = options.name or "Toggle", Size = UDim2.fromOffset(x, y), Position = options.position or UDim2.new(), AnchorPoint = options.anchor
			or Vector2.zero,
		BackgroundTransparency = 1,
		ZIndex = z,
	}, parent)
	local frame = new("Frame", {
		Name = "Track",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = z,
	}, holder)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame)
	local colors = { Color3.fromRGB(150, 245, 80), Color3.fromRGB(60, 190, 46) }
	local colors2 = { Color3.fromRGB(96, 100, 120), Color3.fromRGB(62, 64, 80) }
	local grad2 = grad(frame, colors[1], colors[2])
	ink(frame, 3)

	local frame2 = new("Frame", {
		Name = "Gloss",
		Size = UDim2.fromScale(1, 0.5),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = z,
	}, frame)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame2)
	new("UIGradient", { Rotation = 90, Transparency = seq({ { 0, 0.74 }, { 1, 1 } }) }, frame2)
	local textLabel = UIKit.Label(frame, "ON", math.floor(y * 0.46), {
		Name = "Word",
		Size = UDim2.new(1, -y, 1, 0),
		ZIndex = z + 1,
	})
	local frame3 = new("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(y - 8, y - 8),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = z + 2,
	}, frame)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame3)
	grad(frame3, white, Color3.fromRGB(206, 212, 226))
	ink(frame3, 2.5)
	local textButton = new("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = z + 4,
		AutoButtonColor = false,
	}, holder)
	local uiScale = new("UIScale", {}, holder)
	textButton:SetAttribute("NoUIFeedback", true)
	local flag = options.value ~= false
	local function draw(flag2)
		local colors3 = if flag then colors else colors2
		grad2.Color = ColorSequence.new(colors3[1], colors3[2])
		textLabel.Text = flag and "ON" or "OFF"
		textLabel.TextColor3 = if flag then white else Color3.fromRGB(214, 218, 232)
		textLabel.Position = if flag then UDim2.fromOffset(4, 0) else UDim2.fromOffset(y - 4, 0)
		local udim = if flag then UDim2.new(1, -y / 2, 0.5, 0) else UDim2.new(0, y / 2, 0.5, 0)
		if flag2 and not reducedMotion() then
			tween(frame3, 0.16, { Position = udim }, Enum.EasingStyle.Back)
		else
			frame3.Position = udim
		end
	end
	draw(false)
	textButton.MouseEnter:Connect(function()
		if mouseHover() then
			tween(uiScale, 0.12, { Scale = 1.03 })
			UIFeedback.Play("Hover")
		end
	end)
	textButton.MouseLeave:Connect(function()
		tween(uiScale, 0.12, { Scale = 1 })
	end)
	textButton.Activated:Connect(function()
		flag = not flag
		draw(true)
		UIFeedback.Play("Click")
		uiScale.Scale = 0.95
		tween(uiScale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
		if options.onChange then options.onChange(flag) end
	end)
	return {
		holder = holder,
		set = function(value)
			flag = value ~= false
			draw(false)
		end,
		get = function() return flag end,
	}
end

function UIKit.Slider(parent, options)
	options = options or {}
	local width = options.width or 230
	local z = options.z or 3
	local pctW = options.pctW or 74
	local colors = options.colors or { Color3.fromRGB(255, 232, 110), Color3.fromRGB(244, 168, 22) }
	local holder = new("Frame", {
		Name = options.name or "Slider", Size = UDim2.fromOffset(width, 48), Position = options.position or UDim2.new(), AnchorPoint = options.anchor
			or Vector2.zero,
		BackgroundTransparency = 1,
		ZIndex = z,
	}, parent)
	local textButton = new("TextButton", {
		Name = "Track", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, -(pctW + 8), 1, 0), ZIndex = z,
	}, holder)
	textButton:SetAttribute("NoUIFeedback", true)

	local frame = new("Frame", {
		Name = "Rail", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 17, 0.5, 0), Size = UDim2.new(1, -34, 0, 18),
		BackgroundColor3 = Color3.fromRGB(14, 15, 22), BorderSizePixel = 0, ZIndex = z,
		Active = false,
	}, textButton)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame)

	ink(frame, 2.5)
	local frame2 = new("Frame", {
		Size = UDim2.fromScale(1, 0.55),
		BackgroundColor3 = black,
		BorderSizePixel = 0,
		ZIndex = z,
		Active = false,
	}, frame)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame2)
	new("UIGradient", { Rotation = 90, Transparency = seq({ { 0, 0.45 }, { 1, 1 } }) }, frame2)

	local frame3 = new("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = z + 1,
		Active = false,
	}, frame)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame3)
	grad(frame3, colors[1], colors[2])
	local frame4 = new("Frame", {
		Name = "Gloss",
		Position = UDim2.fromOffset(3, 2),
		Size = UDim2.new(1, -6, 0.4, 0),
		BackgroundColor3 = white,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = z + 1,
		Active = false,
	}, frame3)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame4)
	local frame5 = new("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = z + 2,
		Active = false,
	}, frame)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame5)
	grad(frame5, white, Color3.fromRGB(204, 210, 226))
	ink(frame5, 2.5)
	local uiScale = new("UIScale", {}, frame5)
	local textLabel = UIKit.Label(holder, "100%", 24, {
		Name = "Percent", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(pctW, 40),
		TextXAlignment = Enum.TextXAlignment.Right, ZIndex = z + 1,
	})
	local xScale = math.clamp(options.value or 1, 0, 1)
	local function set(value: number)
		xScale = math.clamp(value, 0, 1)
		frame3.Size = UDim2.fromScale(xScale, 1)
		frame3.Visible = xScale > 0.01
		frame5.Position = UDim2.fromScale(xScale, 0.5)
		textLabel.Text = math.floor(xScale * 100 + 0.5) .. "%"
		textLabel.TextColor3 = if xScale <= 0.001 then Color3.fromRGB(255, 120, 120) else white
	end
	set(xScale)
	local flag = false
	local x = 0
	local function valueAt(x2)
		local x3 = frame.AbsolutePosition.X
		local x4 = math.max(frame.AbsoluteSize.X, 1)
		return (x2 - x - x3) / x4
	end
	local function fromX(x, p)
		set(valueAt(x))
		if options.onChange then options.onChange(xScale, p == true) end
	end
	textButton.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			flag = true
			UIFeedback.Play("Click")
			local x2 = frame5.AbsolutePosition.X + frame5.AbsoluteSize.X / 2
			x = if math.abs(input.Position.X - x2) <= frame5.AbsoluteSize.X * 0.6 then input.Position.X - x2 else 0
			tween(uiScale, 0.08, { Scale = 1.12 })
			fromX(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if
			flag
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			fromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if
			flag
			and (
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			flag = false
			x = 0
			tween(uiScale, 0.12, { Scale = 1 })
			if options.onChange then options.onChange(xScale, true) end
		end
	end)

	pcall(function()
		require(script.Parent:WaitForChild("PadKit")).Step(textButton, function(x: number)
			set(math.floor((xScale + x * 0.05) * 20 + 0.5) / 20)
			UIFeedback.Play("Hover")
			if options.onChange then options.onChange(xScale, true) end
		end)
	end)
	return { holder = holder, set = set, get = function() return xScale end }
end

local v
function UIKit.OnPhone()
	if v == nil then
		local currentCamera = workspace.CurrentCamera
		if not currentCamera or currentCamera.ViewportSize.Y < 50 then return false end
		v = game:GetService("UserInputService").TouchEnabled and currentCamera.ViewportSize.Y < 520
	end
	return v
end
function UIKit.P(a, b)
	if UIKit.OnPhone() then return b end
	return a
end
-- Kenney, Platformer Kit, heart.glb (CC0). Indexed facets converted to
-- Roblox wedges so inventory portraits need no externally hosted mesh.
local heartPoints = {
	Vector3.new(-0.0000, 1.1510, 0.0000),
	Vector3.new(-1.0310, 1.9190, 0.0000),
	Vector3.new(-0.0000, 0.8520, -0.5950),
	Vector3.new(-0.7630, 1.4200, -0.5950),
	Vector3.new(2.0610, -0.3850, -0.0000),
	Vector3.new(-0.0000, -1.9200, 0.0000),
	Vector3.new(1.5250, -0.2850, 0.5950),
	Vector3.new(0.0000, -1.4210, 0.5950),
	Vector3.new(1.5250, -0.2850, -0.5950),
	Vector3.new(-0.0000, -1.4210, -0.5950),
	Vector3.new(-1.5250, -0.2850, 0.5950),
	Vector3.new(-2.0610, -0.3850, 0.0000),
	Vector3.new(-2.0610, 1.1510, 0.0000),
	Vector3.new(-1.5250, 0.8520, 0.5950),
	Vector3.new(1.0310, 1.9190, -0.0000),
	Vector3.new(0.7630, 1.4200, 0.5950),
	Vector3.new(0.0000, 0.8520, 0.5950),
	Vector3.new(0.7630, 1.4200, -0.5950),
	Vector3.new(2.0610, 1.1510, -0.0000),
	Vector3.new(1.5250, 0.8520, 0.5950),
	Vector3.new(-1.5250, -0.2850, -0.5950),
	Vector3.new(-1.5250, 0.8520, -0.5950),
	Vector3.new(-0.7630, 1.4200, 0.5950),
	Vector3.new(1.5250, 0.8520, -0.5950),
}
local heartIndices = {
	3,
	2,
	1,
	2,
	3,
	4,
	7,
	6,
	5,
	6,
	7,
	8,
	6,
	9,
	5,
	9,
	6,
	10,
	11,
	6,
	8,
	6,
	11,
	12,
	11,
	13,
	12,
	13,
	11,
	14,
	1,
	16,
	15,
	16,
	1,
	17,
	18,
	1,
	15,
	1,
	18,
	3,
	20,
	5,
	19,
	5,
	20,
	7,
	12,
	22,
	21,
	22,
	12,
	13,
	1,
	23,
	17,
	23,
	1,
	2,
	16,
	17,
	20,
	14,
	20,
	17,
	14,
	17,
	23,
	11,
	20,
	14,
	11,
	7,
	20,
	7,
	11,
	8,
	12,
	10,
	6,
	10,
	12,
	21,
	19,
	16,
	20,
	16,
	19,
	15,
	13,
	4,
	22,
	4,
	13,
	2,
	4,
	3,
	22,
	24,
	22,
	3,
	24,
	3,
	18,
	9,
	22,
	24,
	9,
	21,
	22,
	21,
	9,
	10,
	18,
	19,
	24,
	19,
	18,
	15,
	19,
	9,
	24,
	9,
	19,
	5,
	23,
	13,
	14,
	13,
	23,
	2,
}
function UIKit.Starheart(parent, position, size, z)
	local view = Instance.new("ViewportFrame")
	view.Name = "Starheart"
	view.Position, view.Size, view.ZIndex = position, size, z or 2
	view.BackgroundTransparency = 1
	view.Ambient = Color3.fromRGB(182, 168, 219)
	view.LightDirection = Vector3.new(-0.5, -1, -0.4)
	view.LightColor = Color3.fromRGB(255, 244, 236)
	local function facet(a, b, c, tint)
		local ab, ac, bc = b - a, c - a, c - b
		if ab.Magnitude > bc.Magnitude and ab.Magnitude > ac.Magnitude then
			c, a = a, c
		elseif ac.Magnitude > bc.Magnitude then
			a, b = b, a
		end
		ab, ac, bc = b - a, c - a, c - b
		-- Two export faces lie on a straight edge. Skip them before normalizing.
		local normal = ac:Cross(ab)
		if normal.Magnitude < 1e-6 then
			return
		end
		local right = normal.Unit
		local back = bc.Unit
		local up = back:Cross(right).Unit
		local h = math.abs(ab:Dot(up))
		local function half(edge, dir)
			local len = math.abs((edge - a):Dot(back))
			if len < 0.002 then
				return
			end
			local wedge = Instance.new("WedgePart")
			wedge.Anchored = true
			wedge.CanCollide = false
			wedge.Size = Vector3.new(0.018, h, len)
			wedge.Color = tint
			wedge.Material = Enum.Material.SmoothPlastic
			wedge.CFrame = CFrame.fromMatrix((a + edge) / 2, right * dir, up, back * dir)
			wedge.Parent = view
		end
		half(b, 1)
		half(c, -1)
	end
	for i = 1, #heartIndices, 3 do
		local a, b, c = heartPoints[heartIndices[i]], heartPoints[heartIndices[i + 1]], heartPoints[heartIndices[i + 2]]
		local center = (a + b + c) / 3
		local flat = math.abs(center.Z) > 0.57
		local tint = if flat
			then Color3.fromRGB(255, 41, 116)
			elseif center.Y > 1 then Color3.fromRGB(255, 168, 210)
			elseif center.Y < -0.5 then Color3.fromRGB(142, 25, 118)
			elseif center.X < 0 then Color3.fromRGB(255, 100, 172)
			else Color3.fromRGB(220, 35, 140)
		facet(a, b, c, tint)
	end
	local function ray(i)
		local a = i * math.pi / 4
		local length = if i % 2 == 1 then 0.34 elseif i % 4 == 0 then 1.16 else 0.96
		return Vector3.new(math.sin(a) * length, math.cos(a) * length + 0.02, 0.64)
	end
	for i = 0, 7 do
		facet(
			Vector3.new(0, 0.02, 1.1),
			ray(i),
			ray(i + 1),
			if i % 2 == 0 then Color3.fromRGB(255, 248, 172) else Color3.fromRGB(255, 175, 48)
		)
	end
	local cam = Instance.new("Camera")
	cam.FieldOfView = 31
	cam.CFrame = CFrame.lookAt(Vector3.new(2.7, 1.45, 8.35), Vector3.zero)
	cam.Parent = view
	view.CurrentCamera = cam
	view.Parent = parent
	return view
end

return UIKit
