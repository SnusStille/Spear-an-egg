local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")

local parent = script.Parent
local UIFeedback = require(parent:WaitForChild("UIFeedback"))
local success, result = pcall(function() return require(parent:WaitForChild("ShopFxAssets")) end)
local result2 = if success then result else {}

local LocalPlayer = Players.LocalPlayer
local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(18, 18, 26)
local color2 = Color3.fromRGB(255, 214, 70)
local rays = result2.Rays or "rbxassetid://123060663233106"
local glow = result2.Glow or "rbxassetid://90975140206299"
local sparkle = result2.Sparkle or "rbxassetid://94725589269146"

local RewardShowcase = {}

local function rgb(red: number, green: number, blue: number): Color3
	return Color3.fromRGB(red, green, blue)
end
local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function tw(instance, duration: number, goal, p, p2)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween:Play()
	return tween
end
local function reduced()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end
local function grad(parent, color: Color3, color3: Color3, color4: Color3?, rotation: number?)
	local colorSequence
	if color4 then
		colorSequence = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color),
			ColorSequenceKeypoint.new(0.5, color3),
			ColorSequenceKeypoint.new(1, color4),
		})
	else
		colorSequence = ColorSequence.new(color, color3)
	end
	new("UIGradient", { Rotation = rotation or 90, Color = colorSequence }, parent)
end
local function label(parent, text: string, textSize: number, items, thickness: number)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = text,
		TextSize = textSize,
		TextColor3 = white,
		TextScaled = false,
		RichText = true,
	})
	for k, item in pairs(items) do
		textLabel[k] = item
	end
	new("UIStroke", { Thickness = thickness, Color = color, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
	textLabel.Parent = parent
	return textLabel
end

local function busy(): boolean
	if LocalPlayer:GetAttribute("IsThrowing") == true or LocalPlayer:GetAttribute("InThrowCinematic") == true then
		return true
	end
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	return playerGui ~= nil
		and playerGui:FindFirstChild("HatchCineGui") ~= nil
		and playerGui.HatchCineGui:FindFirstChild("RevealCard") ~= nil
end

local list = {}
local debounce = false

local function play(data)
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local screenGui = new("ScreenGui", {
		Name = "RewardShowcaseGui",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = data.displayOrder or 45,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, playerGui)
	local currentCamera = Workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	local reduced2 = reduced()
	local glow2 = data.glow or rgb(255, 214, 120)

	local textButton = new("TextButton", {
		Name = "Stage", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(680, 520),
		BackgroundColor3 = rgb(28, 20, 76),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 1,
	}, screenGui)
	textButton:SetAttribute("NoUIFeedback", true)
	new("UIScale", { Scale = math.clamp(math.min(vector.X * 0.9 / 680, vector.Y * 0.82 / 520), 0.5, 1.15) }, textButton)
	new("UICorner", { CornerRadius = UDim.new(0, 22) }, textButton)
	grad(textButton, rgb(60, 44, 140), rgb(30, 20, 84), rgb(16, 10, 50))
	local uiStroke = new(
		"UIStroke",
		{ Thickness = 3, Color = color2, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		textButton
	)
	tw(textButton, 0.22, { BackgroundTransparency = 0.04 })
	tw(uiStroke, 0.22, { Transparency = 0.35 })
	local frame = new("Frame", {
		Name = "Center",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(620, 460),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, textButton)
	local uiScale = new("UIScale", { Scale = 0.2 }, frame)
	local imageLabel = new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(680, 680), BackgroundTransparency = 1,
		Image = rays,
		ScaleType = Enum.ScaleType.Stretch, ImageColor3 = glow2,
		ImageTransparency = 0.4,
		ZIndex = 2,
	}, frame)
	new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(460, 460), BackgroundTransparency = 1,
		Image = glow,
		ImageColor3 = glow2,
		ImageTransparency = 0.2,
		ZIndex = 3,
	}, frame)
	local len = math.max(1, #data.items)
	local v = if len == 1 then { 0.5 } elseif len == 2 then { 0.3, 0.7 } else { 0.18, 0.5, 0.82 }
	local list = {}
	for i, item in ipairs(data.items) do
		if i > 3 then
			break
		end
		local x = v[i]
		local v2 = if len == 1 then 260 elseif len == 2 then 210 else 170
		local im = new("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, 0.4), Size = UDim2.fromOffset(v2, v2), BackgroundTransparency = 1,
			Image = item.icon, ScaleType = Enum.ScaleType.Fit,
			ZIndex = 5,
		}, frame)
		table.insert(list, { im = im, x = x, ph = i * 1.7 })
		local textLabel = label(frame, item.text, if len == 1 then 50 elseif len == 2 then 36 else 28, {
			AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(x, 0, 0.74, 0),
			Size = UDim2.fromOffset(if len == 1 then 600 elseif len == 2 then 300 else 205, 56), TextWrapped = true, ZIndex = 6,
		}, 3.4)
		grad(textLabel, white, item.color or color2)
	end
	local textLabel = label(frame, data.title or "PURCHASED!", 46, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, -28),
		Size = UDim2.fromOffset(560, 52),
		ZIndex = 6,
	}, 3.4)
	grad(textLabel, rgb(255, 255, 230), color2)
	tw(uiScale, if reduced2 then 0.05 else 0.48, { Scale = 1 }, Enum.EasingStyle.Back)

	if not reduced2 then
		for i = 1, 18 do
			local imageLabel2 = new("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(44, 44), BackgroundTransparency = 1,
				Image = sparkle, ImageColor3 = if i % 3 == 0 then color2 else glow2, Rotation = math.random(0, 90),
				ZIndex = 7,
			}, textButton)
			local angle = i / 18 * math.pi * 2 + math.random() * 0.3
			local v2 = 170 + math.random() * 120
			tw(imageLabel2, 0.75, {
				Position = UDim2.new(0.5, math.cos(angle) * v2, 0.42, math.sin(angle) * v2),
				Size = UDim2.fromOffset(8, 8),
				ImageTransparency = 1,
				Rotation = imageLabel2.Rotation + 200,
			}, Enum.EasingStyle.Quad)
			task.delay(0.8, function() imageLabel2:Destroy() end)
		end
	end
	if data.sound ~= false then
		task.delay(
			0.25,
			function()
				pcall(UIFeedback.Play, if type(data.sound) == "string" then data.sound else "Purchase")
			end
		)
	end
	local startTime = os.clock()
	local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		imageLabel.Rotation += dt * 36
		if reduced2 then return end
		local elapsed = os.clock() - startTime
		for _, item in ipairs(list) do
			item.im.Position = UDim2.new(item.x, 0, 0.4, math.sin(elapsed * 2.2 + item.ph) * 6)
			item.im.Rotation = math.sin(elapsed * 1.4 + item.ph) * 3
		end
	end)
	local activated = false
	textButton.Activated:Connect(function() activated = true end)
	while os.clock() - startTime < (tonumber(data.hold) or 1.95) and not activated do
		task.wait()
	end
	tw(uiScale, 0.26, { Scale = 0.05 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tw(textButton, 0.26, { BackgroundTransparency = 1 })
	tw(uiStroke, 0.2, { Transparency = 1 })
	task.wait(0.27)
	renderSteppedConnection:Disconnect()
	screenGui:Destroy()
end

local function pump()
	if debounce then return end
	debounce = true
	task.spawn(function()
		while #list > 0 do
			local startTime = os.clock()
			while busy() and os.clock() - startTime < 90 do
				task.wait(0.25)
			end
			local v = table.remove(list, 1)
			if v.valid then
				local startTime2 = os.clock()
				while not v.valid() and os.clock() - startTime2 < 0.8 do
					task.wait(0.1)
				end
				if not v.valid() then
					continue
				end
			end
			local success, result = pcall(play, v)
			if not success then warn("[RewardShowcase]", result) end
		end
		debounce = false
	end)
end

function RewardShowcase.Show(p)
	if type(p) ~= "table" or type(p.items) ~= "table" or #p.items == 0 then return end
	if #list >= 4 then table.remove(list, 1) end
	table.insert(list, p)
	pump()
end

if RunService:IsStudio() then
	LocalPlayer:GetAttributeChangedSignal("DebugRewardShowcase"):Connect(function()
		if LocalPlayer:GetAttribute("DebugRewardShowcase") ~= true then return end
		LocalPlayer:SetAttribute("DebugRewardShowcase", nil)
		RewardShowcase.Show({
			title = "PURCHASED!",
			items = { { icon = result2.Cash4 or glow, text = "+$1.2M CASH!", color = rgb(150, 255, 110) } },
		})
	end)
end

return RewardShowcase