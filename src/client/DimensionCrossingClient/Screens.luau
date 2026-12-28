local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local OwnerConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("OwnerConfig"))
local LocalPlayer = Players.LocalPlayer
local Screens = {}
local color = Color3.fromRGB(8, 6, 18)
local color2 = Color3.fromRGB(226, 216, 255)

local function gui(name, displayOrder, p)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = name
	screenGui.IgnoreGuiInset = true
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = displayOrder
	if p == false then screenGui.ScreenInsets = Enum.ScreenInsets.None end
	screenGui:SetAttribute("CrossingGui", true)
	screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	return screenGui
end
local function spaced(text, value: string?): string
	local list = {}
	for match in string.gmatch(text, ".") do
		table.insert(list, match == " " and "  " or match)
	end
	return table.concat(list, value or " ")
end

function Screens.fontFrom(instance)
	local fontFace, maxY
	if instance then
		for _, label in ipairs(instance:GetDescendants()) do
			if label:IsA("TextLabel") and label.Text ~= "" then
				local y = label.AbsoluteSize.Y
				if not fontFace or y > maxY then
					fontFace = label.FontFace
					maxY = y
				end
			end
		end
	end
	return fontFace or Font.fromEnum(Enum.Font.FredokaOne)
end

local function fader(frame)
	local list = {}
	local function track(descendant, key)
		table.insert(list, { descendant, key, descendant[key] })
	end
	local descendants = frame:GetDescendants()
	table.insert(descendants, frame)
	for _, descendant in ipairs(descendants) do
		if descendant:IsA("ImageLabel") then
			track(descendant, "ImageTransparency")
		end

		if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
			track(descendant, "TextTransparency")
		end

		if descendant:IsA("GuiObject") and descendant.BackgroundTransparency < 1 then
			track(descendant, "BackgroundTransparency")
		end

		if descendant:IsA("UIStroke") then
			track(descendant, "Transparency")
		end
	end

	local numberValue = Instance.new("NumberValue")
	local function apply(x)
		for _, item in ipairs(list) do
			if item[1].Parent then item[1][item[2]] = 1 - (1 - item[3]) * x end
		end
	end
	numberValue.Changed:Connect(apply)
	apply(0)
	return function(value, duration, p)
		if (duration or 0) <= 0 then
			numberValue.Value = value
			apply(value)
			return
		end
		TweenService:Create(
			numberValue,
			TweenInfo.new(duration, p or Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ Value = value }
		):Play()
	end
end

local v = {
	Card = { BackgroundTransparency = 0 }, Art = { ImageTransparency = 0 }, Seam = {
		ImageTransparency = 0.5,
	}, Shade = { BackgroundTransparency = 0 },
	Caption = { TextTransparency = 0.12 }, CaptionStroke = { Transparency = 0.4 },
	Dot1 = { BackgroundTransparency = 0.25 }, Dot2 = { BackgroundTransparency = 0.25 },
	Dot3 = { BackgroundTransparency = 0.25 },
}
function Screens.current()
	local live = Screens.live
	return if live and live.gui.Parent and not live.gone then live else nil
end
function Screens.loading(p, p2, fontFace, instance)
	local crossingLoading = instance
	local instance2 = instance and instance:FindFirstChild("Card")
	if crossingLoading and instance2 then
		crossingLoading.Name = "CrossingLoading"
		crossingLoading.DisplayOrder = 9500
		crossingLoading:SetAttribute("CrossingGui", true)
		crossingLoading:SetAttribute("Taken", true)
	else
		crossingLoading = gui("CrossingLoading", 9500, false)

		crossingLoading.Enabled = false
		instance2 = p.new("Frame", {
			Name = "Card",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Active = true,
		}, crossingLoading)
		p.new("ImageLabel", {
			Name = "Art", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.08, 1.08), BackgroundTransparency = 1,
			Image = p2.Images.Loading, ScaleType = Enum.ScaleType.Crop,
		}, instance2)
		local imageLabel = p.new("ImageLabel", {
			Name = "Seam", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.58, 0.47), Size = UDim2.fromScale(0.8, 0.8), BackgroundTransparency = 1,
			Image = p2.Images.CoreGlow, ImageColor3 = Color3.fromRGB(170, 140, 255), ImageTransparency = 0.5,
		}, instance2)
		p.new("UIAspectRatioConstraint", { AspectRatio = 0.55 }, imageLabel)
		local frame = p.new("Frame", {
			Name = "Shade",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
		}, instance2)
		p.new(
			"UIGradient",
			{ Rotation = 90, Transparency = p.seq({ 0, 0.75 }, { 0.5, 1 }, { 0.78, 0.82 }, { 1, 0.3 }) },
			frame
		)
		local textLabel = p.new("TextLabel", {
			Name = "Caption", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.86), Size = UDim2.fromScale(0.8, 0.045),
			BackgroundTransparency = 1,
			Text = spaced("CROSSING BETWEEN REALMS"), FontFace = fontFace, TextColor3 = color2, TextScaled = true, TextTransparency = 0.12,
		}, instance2)
		p.new("UITextSizeConstraint", { MaxTextSize = 26, MinTextSize = 10 }, textLabel)
		p.new("UIStroke", { Name = "CaptionStroke", Color = color, Thickness = 1.5, Transparency = 0.4 }, textLabel)
		for i = 1, 3 do
			local frame2 = p.new(
				"Frame",
				{
					Name = "Dot" .. i,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, (i - 2) * 18, 0.915, 0),
					Size = UDim2.fromOffset(4, 4),
					BackgroundColor3 = color2,
					BackgroundTransparency = 0.25,
					BorderSizePixel = 0,
				},
				instance2
			)
			p.new("UICorner", { CornerRadius = UDim.new(1, 0) }, frame2)
		end
	end
	local function at(childName)
		return if childName == "Card" then instance2 else instance2:FindFirstChild(childName, true)
	end
	local tweens = {}
	local function loop(childName, duration, goal, value: number?)
		local instance = at(childName)
		if instance then
			table.insert(
				tweens,
				TweenService:Create(
					instance,
					TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, value or 0),
					goal
				)
			)
		end
	end
	loop("Art", 9, { Position = UDim2.fromScale(0.512, 0.49) })
	loop("Seam", 2.2, { Size = UDim2.fromScale(1, 1) })
	for i = 1, 3 do
		loop("Dot" .. i, 0.7, { Size = UDim2.fromOffset(8, 8) }, (i - 1) * 0.23)
	end
	local numberValue = Instance.new("NumberValue")
	local function apply(x)
		for k, v2 in pairs(v) do
			local result = at(k)
			if result then
				for k2, v3 in pairs(v2) do
					result[k2] = 1 - (1 - v3) * x
				end
			end
		end
	end
	numberValue.Changed:Connect(apply)
	if instance then
		numberValue.Value = 1
		apply(1)
	else
		apply(0)
	end
	local function fade(value, duration, duration2)
		if (duration or 0) <= 0 then
			numberValue.Value = value
			apply(value)
			return
		end
		TweenService:Create(
			numberValue,
			TweenInfo.new(duration, duration2 or Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ Value = value }
		):Play()
	end
	local live = { gui = crossingLoading }
	Screens.live = live
	function live.show(value: number?)
		crossingLoading.Enabled = true
		for _, tween in ipairs(tweens) do
			tween:Play()
		end
		fade(1, value or 0.4)
	end

	function live.picture()
		local enabled = crossingLoading.Enabled
		crossingLoading.Enabled = true
		local crossingLoading2 = crossingLoading:Clone()
		crossingLoading.Enabled = enabled
		crossingLoading2.Name = "CrossingLoading"
		for childName, v2 in pairs(v) do
			local card
			if childName == "Card" then
				card = crossingLoading2:FindFirstChild("Card")
			else
				card = crossingLoading2:FindFirstChild(childName, true)
			end
			if card then
				for k, v3 in pairs(v2) do
					card[k] = v3
				end
			end
		end
		return crossingLoading2
	end
	function live.hide(value: number?)
		if live.gone then return end
		live.gone = true
		if Screens.live == live then Screens.live = nil end
		instance2.Active = false
		fade(0, value or 0.5)
		task.delay((value or 0.5) + 0.05, function()
			if crossingLoading.Parent then crossingLoading:Destroy() end
		end)
	end

	function live.Destroy()
		if live.kept or live.gone then return end
		live.gone = true
		if Screens.live == live then Screens.live = nil end
		if crossingLoading.Parent then crossingLoading:Destroy() end
	end
	function live.say(text)
		local guiObject = at("Caption")
		if guiObject then guiObject.Text = spaced(text) end
	end

	function live.ask(text, texts, callback)
		local fontFace2 = at("Caption") and at("Caption").FontFace or fontFace
		local frame = p.new("Frame", {
			Name = "Question",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.52),
			Size = UDim2.new(0.86, 0, 0, 150),
			BackgroundColor3 = color,
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, instance2)
		p.new("UISizeConstraint", { MaxSize = Vector2.new(470, 150) }, frame)
		p.new("UICorner", { CornerRadius = UDim.new(0, 12) }, frame)
		p.new("UIStroke", { Color = Color3.fromRGB(150, 110, 255), Thickness = 1.5, Transparency = 0.35 }, frame)
		p.new("TextLabel", {
			Position = UDim2.new(0, 16, 0, 12),
			Size = UDim2.new(1, -32, 0, 66),
			BackgroundTransparency = 1,
			Text = text,
			FontFace = fontFace2,
			TextSize = 20,
			TextWrapped = true,
			TextColor3 = color2,
			ZIndex = 6,
		}, frame)
		local v
		for i, text2 in ipairs(texts) do
			local textButton = p.new("TextButton", {
				AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new((i - 0.5) / #texts, 0, 1, -14), Size = UDim2.new(1 / #texts, -24, 0, 48),
				Text = text2, FontFace = fontFace2, TextSize = 18, TextColor3 = Color3.new(1, 1, 1),
				BackgroundColor3 = if i == 1 then Color3.fromRGB(104, 58, 214) else Color3.fromRGB(52, 42, 84), AutoButtonColor = true, ZIndex = 6,
			}, frame)
			p.new("UICorner", { CornerRadius = UDim.new(0, 10) }, textButton)
			textButton.Activated:Connect(function() v = v or i end)
			if i == 1 and require(game:GetService("ReplicatedStorage").Shared.PadKit).On() then
				pcall(function() game:GetService("GuiService").SelectedObject = textButton end)
			end
		end
		while not v and crossingLoading.Parent and not live.gone and (not callback or callback()) do
			task.wait(0.05)
		end
		frame:Destroy()
		return v or 0
	end
	return live
end

function Screens.title(p, object, list, fontFace)
	local screenGui = gui("CrossingTitle", 8000)
	object:Add(screenGui)
	local frame = p.new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0.05, 0.86),
		Size = UDim2.fromScale(0.6, 0.18),
		BackgroundTransparency = 1,
	}, screenGui)
	local uiScale = p.new("UIScale", { Scale = 0.95 }, frame)
	local textLabel = p.new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.36), Size = UDim2.fromScale(1, 0.46), BackgroundTransparency = 1,
		Text = spaced(list[1]), FontFace = fontFace, TextColor3 = Color3.fromRGB(244, 238, 255), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left,
	}, frame)
	p.new("UITextSizeConstraint", { MaxTextSize = 64, MinTextSize = 14 }, textLabel)
	p.new("UIStroke", { Color = Color3.fromRGB(44, 22, 96), Thickness = 2, Transparency = 0.25 }, textLabel)
	local frame2 = p.new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.66),
		Size = UDim2.new(0.62, 0, 0, 2),
		BackgroundColor3 = color2,
		BorderSizePixel = 0,
	}, frame)
	p.new("UIGradient", { Transparency = p.seq({ 0, 0.3 }, { 0.55, 0.4 }, { 1, 1 }) }, frame2)
	local textLabel2 = p.new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.83), Size = UDim2.fromScale(1, 0.2), BackgroundTransparency = 1,
		Text = spaced(list[2] or "", "  "), FontFace = fontFace, TextColor3 = Color3.fromRGB(190, 166, 255), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left,
	}, frame)
	p.new("UITextSizeConstraint", { MaxTextSize = 24, MinTextSize = 9 }, textLabel2)
	p.new("UIStroke", { Color = Color3.fromRGB(30, 16, 70), Thickness = 1.5, Transparency = 0.3 }, textLabel2)
	local fn = fader(frame)
	local functions = {}
	function functions.show(duration)
		fn(1, 1.1)
		TweenService:Create(uiScale, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Scale = 1,
		}):Play()
		task.delay(math.max(duration - 1.2, 0.5), function()
			if frame.Parent then fn(0, 1.2) end
		end)
	end
	function functions.hide()
		if frame.Parent then fn(0, 0.3) end
	end
	return functions
end

function Screens.skip(p, maid)
	if not OwnerConfig.IsOwnerUserId(LocalPlayer.UserId) then return { fired = false } end
	local screenGui = gui("CrossingSkip", 9100)
	screenGui.IgnoreGuiInset = false
	maid:Add(screenGui)
	local v = { fired = false }
	local textButton = p.new("TextButton", {
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -18), Size = UDim2.fromOffset(104, 44), BackgroundColor3 = color, BackgroundTransparency = 1,
		Text = "SKIP  »",
		Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = color2, TextTransparency = 1, AutoButtonColor = false,
	}, screenGui)
	p.new("UICorner", { CornerRadius = UDim.new(0, 10) }, textButton)
	local uiStroke = p.new(
		"UIStroke",
		{ Color = color2, Thickness = 1, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		textButton
	)
	task.delay(1.2, function()
		if not textButton.Parent then return end
		TweenService:Create(textButton, TweenInfo.new(0.6), {
			TextTransparency = 0.25,
			BackgroundTransparency = 0.5,
		}):Play()
		TweenService:Create(uiStroke, TweenInfo.new(0.6), { Transparency = 0.65 }):Play()
	end)
	local function fire()
		if not v.fired then
			v.fired = true
			screenGui.Enabled = false
		end
	end
	textButton.Activated:Connect(fire)
	maid:Add(UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonB then
			fire()
		end
	end))
	return v
end

function Screens.notice(p, text, value: number?)
	local screenGui = gui("CrossingNotice", 9600)
	screenGui.IgnoreGuiInset = false
	local textLabel = p.new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -70), Size = UDim2.new(0.8, 0, 0, 34), BackgroundColor3 = color, BackgroundTransparency = 0.35,
		Text = text, Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = color2, TextWrapped = true,
	}, screenGui)
	p.new("UICorner", { CornerRadius = UDim.new(0, 8) }, textLabel)
	p.new("UISizeConstraint", { MaxSize = Vector2.new(620, 60) }, textLabel)
	task.delay(value or 3.5, function()
		if screenGui.Parent then screenGui:Destroy() end
	end)
end

function Screens.previewPanel(p, list)
	local crossingPreviewPanel = Instance.new("ScreenGui")
	crossingPreviewPanel.Name = "CrossingPreviewPanel"
	crossingPreviewPanel.ResetOnSpawn = false
	crossingPreviewPanel.DisplayOrder = 50
	crossingPreviewPanel.Parent = LocalPlayer:WaitForChild("PlayerGui")
	local visible = false
	local textButton = p.new("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.fromOffset(150, 26), BackgroundColor3 = Color3.fromRGB(34, 22, 70),
		Text = "CROSSING PREVIEW",
		Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = color2, AutoButtonColor = true,
	}, crossingPreviewPanel)
	p.new("UICorner", { CornerRadius = UDim.new(0, 6) }, textButton)
	local frame = p.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 36), Size = UDim2.fromOffset(240, 10), BackgroundColor3 = color, BackgroundTransparency = 0.15,
		Visible = false,
		AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0,
	}, crossingPreviewPanel)
	p.new("UICorner", { CornerRadius = UDim.new(0, 6) }, frame)
	p.new("UIPadding", {
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 6),
	}, frame)
	p.new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, frame)
	p.new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = "Studio only. Nothing here is saved and nobody is teleported.", Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = Color3.fromRGB(170, 160, 200), TextWrapped = true, LayoutOrder = 0,
	}, frame)
	for layoutOrder, item in ipairs(list) do
		local textButton2 = p.new("TextButton", {
			Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = Color3.fromRGB(58, 40, 120), Text = item.label(), Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = Color3.new(1, 1, 1), LayoutOrder = layoutOrder,
		}, frame)
		p.new("UICorner", { CornerRadius = UDim.new(0, 5) }, textButton2)
		textButton2.Activated:Connect(function()
			if item.keep then
				item.run()
				textButton2.Text = item.label()
			else
				visible = false
				frame.Visible = false
				item.run()
			end
		end)
	end
	textButton.Activated:Connect(function()
		visible = not visible
		frame.Visible = visible
	end)
	return crossingPreviewPanel
end

return Screens