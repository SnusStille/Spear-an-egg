local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local UIFeedback = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UIFeedback"))
local RewardCard = require(script.Parent:WaitForChild("RewardCard"))
local UIKit = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UIKit"))

local ClaimPrompt = {}

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(18, 18, 22)

local set = {}

ClaimPrompt.TEXT = "THROW AGAIN"
ClaimPrompt.TEXT_LINE = "RETURN"

ClaimPrompt.GREEN = { Color3.fromRGB(170, 245, 70), Color3.fromRGB(76, 196, 40) }
ClaimPrompt.BLUE = { Color3.fromRGB(96, 176, 255), Color3.fromRGB(34, 104, 220) }

local keyCodeSet = {
	[Enum.KeyCode.ButtonA] = true, [Enum.KeyCode.ButtonX] = true, [Enum.KeyCode.ButtonR2] = true,
}
local keyCodeSet2 = { [Enum.KeyCode.ButtonB] = true }

local v
function ClaimPrompt.TakeChoice()
	local v2 = v
	v = nil
	return v2
end

function ClaimPrompt.SetChoice(choice: string)
	if choice == "continue" or choice == "line" then v = choice end
end
function ClaimPrompt.PeekChoice()
	return v
end

local function isPad()
	return require(game:GetService("ReplicatedStorage").Shared.PadKit).On()
end

local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function inkStroke(frame, thickness)
	return new("UIStroke", {
		Thickness = thickness,
		Color = color,
		LineJoinMode = Enum.LineJoinMode.Round,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, frame)
end

local function makeButton(frame, name: string, text: string, list, xOffset: number, p: number, text2: string)
	local btn = RewardCard.BTN
	local item, item2 = list[1], list[2]
	local holder = new("Frame", {
		Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, p + xOffset / 2, 0.5, 0),
		Size = UDim2.fromOffset(xOffset, btn.h),
		BackgroundTransparency = 1,
	}, frame)
	local pop = new("UIScale", { Name = "Pop" }, holder)
	local frame2 = new("Frame", {
		Name = "Lip",
		Position = UDim2.fromOffset(0, 6),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = item2:Lerp(color, 0.45),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
	}, holder)
	local inkStroke2 = inkStroke(frame2, 4)
	local r = UIKit.Radius(btn.h)
	new("UICorner", { CornerRadius = UDim.new(0, r) }, frame2)
	local frame3 = new("Frame", {
		Name = "FaceArt",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
	}, holder)
	new("UICorner", { CornerRadius = UDim.new(0, r) }, frame3)
	local uiGradient = new("UIGradient", { Color = ColorSequence.new(item, item2), Rotation = 90 }, frame3)
	local inkStroke3 = inkStroke(frame3, 4)
	local imageLabel = new("ImageLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "rbxassetid://91886208165707", ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(22, 22),
		ImageTransparency = 1,
	}, frame3)
	new("UICorner", { CornerRadius = UDim.new(0, r) }, imageLabel)
	local dress = UIKit.Dress(frame3, { r = r, top = item, corner = false })
	for _, part in ipairs(dress.parts) do
		part[1][part[2]] = 1
	end
	local frame4 = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3 }, frame3)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8),
	}, frame4)
	local badge = new("TextLabel", {
		Name = "PadGlyph", Size = UDim2.fromOffset(30, 30), BackgroundColor3 = color, Font = FredokaOne, Text = text2, TextSize = 21,
		TextColor3 = item, ZIndex = 4, Visible = isPad(),
	}, frame4)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, badge)

	local image = require(game:GetService("ReplicatedStorage").Shared.PadKit).Glyph(if text2 == "B" then Enum.KeyCode.ButtonB else Enum.KeyCode.ButtonA)
	if image ~= "" then
		badge.Text = ""
		badge.BackgroundTransparency = 1
		new("ImageLabel", {
			Name = "Picture",
			BackgroundTransparency = 1,
			Image = image,
			Size = UDim2.fromScale(1.15, 1.15),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 5,
		}, badge)
	end

	local textLabel = new("TextLabel", {
		Name = "Prompt", AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, btn.h), BackgroundTransparency = 1,
		Font = FredokaOne, TextSize = btn.text, Text = text, TextColor3 = white,
		TextTransparency = 1,
		ZIndex = 4,
	}, frame4)
	local uiStroke = new("UIStroke", {
		Thickness = 3.5,
		Color = color,
		LineJoinMode = Enum.LineJoinMode.Round,
		Transparency = 1,
	}, textLabel)
	local btn2 = new("TextButton", {
		Name = "Face",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 6,
		AutoButtonColor = false,
		Selectable = false,
	}, holder)
	if UserInputService.TouchEnabled then
		btn2.AnchorPoint = Vector2.new(0.5, 0.5)
		local function fitTap()
			local y = holder.AbsoluteSize.Y
			local v = if btn.h > 0 and y > 0 then y / btn.h else 1
			local yOffset = math.max(6, (48 - y) / v)
			btn2.Size = UDim2.new(1, 12 / v, 1, yOffset)
			btn2.Position = UDim2.new(0.5, 0, 0.5, 3)
		end
		fitTap()
		holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitTap)
	end

	UIFeedback.BindPop(btn2, { click = false, sound = true })

	local flag = false
	local flag2 = false
	local function mouseHover(): boolean
		if not UserInputService.MouseEnabled then return false end
		local lastInputType = UserInputService:GetLastInputType()
		return lastInputType ~= Enum.UserInputType.Touch and lastInputType.Name:find("Gamepad") == nil
	end
	local function apply()
		uiGradient.Color = UIFeedback.PopColors(item, item2, if flag2 then "press" elseif flag then true else false)
		local yOffset = if flag2 then 3 elseif flag then -2 else 0
		local tweenInfo = TweenInfo.new(if flag2 then 0.07 else 0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(frame3, tweenInfo, { Position = UDim2.fromOffset(0, yOffset) }):Play()

		TweenService:Create(frame2, tweenInfo, {
			Position = UDim2.fromOffset(0, (flag and not flag2 and -2 or 0) + 6),
		}):Play()
		TweenService:Create(pop, tweenInfo, { Scale = if flag and not flag2 then 1.03 else 1 }):Play()
	end
	btn2.MouseEnter:Connect(function()
		if mouseHover() then
			flag = true
			apply()
		end
	end)
	btn2.MouseLeave:Connect(function()
		flag = false
		flag2 = false
		apply()
	end)
	btn2.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			flag2 = true
			apply()
		end
	end)
	btn2.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			flag2 = false
			if input.UserInputType == Enum.UserInputType.Touch then flag = false end
			apply()
		end
	end)
	local fades = {
		{ frame2, "BackgroundTransparency", 0 }, { inkStroke2, "Transparency", 0 },
		{ frame3, "BackgroundTransparency", 0 },
		{ inkStroke3, "Transparency", 0 }, { imageLabel, "ImageTransparency", 0.82 },
		{ textLabel, "TextTransparency", 0 }, { uiStroke, "Transparency", 0 },
	}
	local outs = {
		{ frame2, "BackgroundTransparency" }, { inkStroke2, "Transparency" }, { frame3, "BackgroundTransparency" },
		{ inkStroke3, "Transparency" },
		{ imageLabel, "ImageTransparency" }, { textLabel, "TextTransparency" }, { uiStroke, "Transparency" },
		{ badge, "BackgroundTransparency" }, { badge, "TextTransparency" },
	}
	for _, part in ipairs(dress.parts) do
		table.insert(fades, part)
		table.insert(outs, { part[1], part[2] })
	end
	return { holder = holder, btn = btn2, pop = pop, badge = badge, fades = fades, outs = outs }
end

function ClaimPrompt.Show(options)
	options = options or {}
	v = nil

	pcall(function() require(script.Parent:WaitForChild("CinematicOverlay")).EndThrowBars(0.3) end)
	local localPlayer = Players.LocalPlayer
	local layout = RewardCard.Layout()
	local btn = RewardCard.BTN
	local scale = layout.bs * (options.scale or 1)
	local claimPrompt = Instance.new("ScreenGui")
	claimPrompt.Name = "ClaimPrompt"
	claimPrompt.IgnoreGuiInset = true
	claimPrompt.ResetOnSpawn = false
	claimPrompt.DisplayOrder = 75
	claimPrompt.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local textButton = new("TextButton", {
		Name = "Catcher",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Selectable = false,
	}, claimPrompt)
	local xOffset = btn.primary + btn.gap + btn.secondary
	local frame = new("Frame", {
		Name = "ContinueButton", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(options.x or 0.5, layout.btnY),
		Size = UDim2.fromOffset(xOffset, btn.h),
		BackgroundTransparency = 1,
	}, claimPrompt)
	local uiScale = new("UIScale", { Scale = scale * 0.6 }, frame)
	local button = makeButton(frame, "Continue", ClaimPrompt.TEXT, ClaimPrompt.GREEN, btn.primary, 0, "A")

	local eventThrowLock = game:GetService("ReplicatedStorage"):GetAttribute("EventThrowLock") == true
	local button2 = makeButton(
		frame,
		"ReturnToLine",
		eventThrowLock and "RETURN TO SPAWN" or ClaimPrompt.TEXT_LINE,
		ClaimPrompt.BLUE,
		btn.secondary,
		btn.primary + btn.gap,
		"B"
	)
	local v2 = eventThrowLock
		or options.returnOnly == true
		or (tonumber(localPlayer:GetAttribute("TutorialStep")) or 0) == 2
	if v2 then
		button.holder.Visible = false
		button.btn.Active = false
		button2.holder.Position = UDim2.new(0.5, 0, 0.5, 0)
		claimPrompt:SetAttribute("ReturnOnly", true)
	end
	claimPrompt.Parent = localPlayer:WaitForChild("PlayerGui")

	local startTime = os.clock()
	local minDelay = options.minDelay or 0.45
	local v3 = { Claimed = false, Choice = nil }
	local bindableEvent = Instance.new("BindableEvent")
	local connections = {}
	local flag = true

	TweenService:Create(uiScale, TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = scale,
	}):Play()
	for _, v4 in ipairs({ button, button2 }) do
		for _, fade in ipairs(v4.fades) do
			TweenService:Create(fade[1], TweenInfo.new(0.3), { [fade[2]] = fade[3] }):Play()
		end
	end
	table.insert(connections, UserInputService.LastInputTypeChanged:Connect(function()
		button.badge.Visible = isPad()
		button2.badge.Visible = isPad()
	end))

	local function finish(claimed: boolean, choice: string?)
		if not flag then return end
		flag = false
		v3.Claimed = claimed
		v3.Choice = choice
		if claimed then v = choice end
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		set[v3] = nil
		if claimed and options.onClaim then pcall(options.onClaim) end

		local button3 = if choice == "line" then button2 elseif choice == "continue" then button else nil
		if button3 then
			TweenService:Create(button3.pop, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Scale = 1.12,
			}):Play()
		end
		for _, v4 in ipairs({ button, button2 }) do
			for _, out in ipairs(v4.outs) do
				TweenService:Create(out[1], TweenInfo.new(0.28), { [out[2]] = 1 }):Play()
			end
			v4.btn.Active = false
		end
		textButton.Active = false
		task.delay(0.35, function() claimPrompt:Destroy() end)
		bindableEvent:Fire(claimed)
	end

	local lastTime = -1
	table.insert(connections, UserInputService.InputBegan:Connect(function(input)
		local userInputType = input.UserInputType
		if
			userInputType == Enum.UserInputType.MouseButton1
			or userInputType == Enum.UserInputType.Touch
			or userInputType == Enum.UserInputType.Gamepad1
			or userInputType == Enum.UserInputType.Keyboard
		then
			lastTime = os.clock()
		end
	end))
	local function tryClaim(choice: string)
		if os.clock() - startTime < minDelay then return end
		if lastTime < startTime then return end
		finish(true, choice)
	end

	local choice = v2 and "line" or "continue"
	local nows = {}
	local function trackDown(button)
		table.insert(connections, button.btn.InputBegan:Connect(function(input)
			local userInputType = input.UserInputType
			if userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch then
				nows[button] = os.clock()
			end
		end))
	end

	trackDown(button)
	trackDown(button2)

	local function tryButton(button, choice: string)
		local now = nows[button]
		if not now or now < startTime + minDelay then return end
		tryClaim(choice)
	end
	if not v2 then
		table.insert(connections, button.btn.Activated:Connect(function()
			tryButton(button, "continue")
		end))
	end
	table.insert(connections, button2.btn.Activated:Connect(function()
		tryButton(button2, "line")
	end))
	table.insert(connections, UserInputService.InputBegan:Connect(function(input)
		if keyCodeSet[input.KeyCode] or keyCodeSet2[input.KeyCode] then lastTime = os.clock() end
		if keyCodeSet[input.KeyCode] then
			tryClaim(choice)
		elseif keyCodeSet2[input.KeyCode] then
			tryClaim("line")
		end
	end))

	function v3.Claim(choice: string?)
		finish(true, choice)
	end
	function v3.Destroy()
		finish(false, nil)
	end
	function v3.Wait()
		if not flag then return v3.Claimed end
		local result = bindableEvent.Event:Wait()
		return result
	end
	set[v3] = true
	return v3
end

function ClaimPrompt.ForceAll()
	for k in pairs(set) do
		task.spawn(k.Claim, nil)
	end
end

function ClaimPrompt.IsOpen(): boolean
	return next(set) ~= nil
end

return ClaimPrompt