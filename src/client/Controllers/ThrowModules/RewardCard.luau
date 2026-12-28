local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local RarityRatingConfig = require(Shared:WaitForChild("RarityRatingConfig"))
local RarityReveal = require(script.Parent:WaitForChild("RarityReveal"))

local RewardCard = {}

local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(16, 14, 26)
local color2 = Color3.fromRGB(120, 255, 92)
local font = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Regular)
local _font = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
local font2 = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)

local font3 = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular)

RewardCard.TITLE_Y = 0.09
RewardCard.ODDS_Y = 0.168
RewardCard.BAND_TOP = 0.212
RewardCard.BAND = { 0.212, 0.725 }
RewardCard.CARD_H = 90
RewardCard.BTN = {
	primary = 320,
	secondary = 272,
	h = 56,
	gap = 38,
	minPx = 34,
	text = 28,
}

function RewardCard.Layout(vector: Vector2?)
	vector = vector or Workspace.CurrentCamera.ViewportSize
	local x = math.max(vector.X, 1)
	local y = math.max(vector.Y, 1)
	local value = math.min(x / 1280, y / 720)
	local ui = math.clamp(value, 0.55, 1.5)
	local btn = RewardCard.BTN
	local bs = math.max(math.clamp(value, 0.6, 1.5), btn.minPx / btn.h)
	bs = math.min(bs, x * 0.95 / (btn.primary + btn.secondary + btn.gap))

	local product = btn.h * bs
	local difference = y * 0.934 - bs * 6 - product / 2
	local difference2 = difference - product / 2 - ui * 7
	local difference3 = difference2 - RewardCard.CARD_H * ui
	return {
		ui = ui, bs = bs, W = x, H = y, btnY = difference / y, cardY = difference2 / y,
		band = { RewardCard.BAND_TOP, math.clamp(difference3 / y + 0.004, 0.6, 0.8) },
	}
end
function RewardCard.Band(vector: Vector2?)
	return RewardCard.Layout(vector).band
end

local lastTime = -1
local v

local childNames = {
	"HatchCineGui",
	"ClaimPrompt",
	"EggShowcaseGui",
	"RareHatchCinematic",
	"EggHatchGui",
	"QuickHatchPreview",
}
function RewardCard.LiveBand(list)
	local now = os.clock()
	if v and now - lastTime < 0.2 then return v end
	lastTime = now
	local currentCamera = Workspace.CurrentCamera
	local viewportSize = currentCamera.ViewportSize
	local y = math.max(viewportSize.Y, 1)
	local x = math.max(viewportSize.X, 1)
	local guiInset = game:GetService("GuiService"):GetGuiInset()
	local y2 = guiInset.Y
	local maxValue, minValue = 0, 1
	local flag = false
	local localPlayer = game:GetService("Players").LocalPlayer
	local playerGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui then
		for _, childName in ipairs(childNames) do
			local screenGui = playerGui:FindFirstChild(childName)
			if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then
				for _, guiObject in ipairs(screenGui:GetDescendants()) do
					if
						(guiObject:IsA("TextLabel") or guiObject:IsA("TextButton"))
						and guiObject.Text ~= ""
						and guiObject.TextTransparency < 0.85
						or guiObject:IsA("GuiButton") and guiObject.AbsoluteSize.X < x * 0.6
					then
						local guiObject2 = guiObject
						local flag2 = true
						while guiObject2 and guiObject2:IsA("GuiObject") do
							if not guiObject2.Visible then
								flag2 = false
								break
							end

							guiObject2 = guiObject2.Parent
						end
						if flag2 and guiObject.AbsoluteSize.Y > 4 and guiObject.AbsoluteSize.Y < y * 0.3 then
							local x2 = guiObject.AbsolutePosition.X
							local x3 = guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X
							if x3 > x * 0.3 and x2 < x * 0.7 then
								local ratio = (guiObject.AbsolutePosition.Y + y2) / y
								local ratio2 = (guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y + y2) / y
								local midpoint = (ratio + ratio2) / 2
								if midpoint < 0.45 then
									maxValue = math.max(maxValue, ratio2)
									flag = true
								elseif midpoint > 0.5 then
									minValue = math.min(minValue, ratio)
									flag = true
								end
							end
						end
					end
				end
			end
		end
	end
	local v2 = if maxValue > 0 then math.clamp(maxValue + 0.015, 0.1, 0.45) else list[1]
	local v3 = if minValue < 1 then math.clamp(minValue - 0.015, 0.5, 0.92) else list[2]
	if not flag or v3 - v2 < 0.22 then
		v = list
	else
		v = { v2, v3 }
	end
	return v
end

local list = {
	[1] = {
		rim = 0.55,
		aura = 4,
		line = 0.5,
		outline = 0.16,
		ring = false,
		shimmer = false,
		pulse = 0.45,
		tint = 0,
		spark = 0,
		conf = { "TrainPop", 0.16, 1.25 },
	},
	[2] = {
		rim = 0.75,
		aura = 6,
		line = 0.35,
		outline = 0.2,
		ring = false,
		shimmer = false,
		pulse = 0.55,
		tint = 0,
		spark = 0,
		conf = { "TrainPop", 0.2, 1.15 },
	},
	[3] = {
		rim = 0.95,
		aura = 8,
		line = 0.25,
		outline = 0.24,
		ring = true,
		shimmer = true,
		pulse = 0.7,
		tint = 0.22,
		spark = 0,
		conf = { "TrainHit", 0.18, 1.3 },
		sting = { "CineClaim", 0.22, 1.1 },
	},
	[4] = {
		rim = 1.15,
		aura = 10,
		line = 0.15,
		outline = 0.28,
		ring = true,
		shimmer = true,
		pulse = 0.85,
		tint = 0.3,
		spark = 8,
		conf = { "TrainHit", 0.22, 1.2 },
		sting = { "CineStingLegendary", 0.3, 1 },
	},
	[5] = {
		rim = 1.35,
		aura = 12,
		line = 0.1,
		outline = 0.32,
		ring = true,
		shimmer = true,
		pulse = 1,
		tint = 0.42,
		spark = 16,
		conf = { "CineHatch", 0.2, 1.25 },
		sting = { "CineStingMythic", 0.32, 1 },
	},
	[6] = {
		rim = 1.2,
		aura = 10,
		line = 0.1,
		outline = 0.32,
		ring = true,
		shimmer = true,
		pulse = 1,
		tint = 0.42,
		spark = 20,
		conf = { "CineHatch", 0.22, 1.1 },
		sting = { "CineStingMythic", 0.36, 0.94 },
	},
}
local function accent(tier: number)
	return list[math.clamp(tier, 1, #list)]
end
RewardCard.Accent = accent

local function tween(instance, duration, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end

local function text(
	parent,
	name: string,
	text2: string,
	fontFace,
	textSize: number,
	textColor: Color3,
	color: Color3?,
	thickness: number?
)
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.BackgroundTransparency = 1
	textLabel.FontFace = fontFace
	textLabel.Text = text2
	textLabel.TextSize = textSize
	textLabel.TextColor3 = textColor
	textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	if color then
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Thickness = thickness or 3
		uiStroke.Color = color
		uiStroke.LineJoinMode = Enum.LineJoinMode.Round
		uiStroke.Parent = textLabel
	end
	textLabel.Parent = parent
	return textLabel
end

local function incomeOf(data)
	if not data then return 0, "" end
	local success, result = pcall(PetConfig.Get, data.PetId)

	local mutation = data.Mutation
	if
		type(mutation) == "table"
		and type(mutation.Income) == "number"
		and mutation.Income == mutation.Income
		and mutation.Income > 0
		and mutation.Income < math.huge
	then
		local success2, result2 = pcall(function()
			return require(game:GetService("ReplicatedStorage").Shared.NumberFormat)
		end)
		return mutation.Income, if success2 then "$" .. result2.Abbreviate(mutation.Income) .. "/s" else ""
	end
	local success2, displayMoneyPerSecond = pcall(PetConfig.GetDisplayMoneyPerSecond, if success then result else nil)
	local success3, displayIncomeText = pcall(PetConfig.GetDisplayIncomeText, data.PetId)
	return
		if success2 and type(displayMoneyPerSecond) == "number" then displayMoneyPerSecond else 0,
		if success3 and type(displayIncomeText) == "string" then displayIncomeText else ""
end

RewardCard.COUNT_TIME = 0.75
function RewardCard.CountText(value: number, progress: number)
	if type(value) ~= "number" or value ~= value or value <= 0 or value == math.huge then
		return "$0/s"
	end
	progress = math.clamp(progress, 0, 1)
	if progress <= 0 then return "$0/s" end
	local remaining = 1 - (1 - progress) ^ 3
	local v

	if value < 100 then
		v = math.floor(value * remaining)
	else
		local v2 = math.log10(value)
		v = 10 ^ (v2 * remaining)
		if v > value then v = value end
		if v < 1000 then v = math.floor(v) end
	end
	return "$" .. NumberFormat.Abbreviate(v) .. "/s"
end

local function hex(color: Color3): string
	return string.format(
		"#%02X%02X%02X",
		math.floor(color.R * 255 + 0.5),
		math.floor(color.G * 255 + 0.5),
		math.floor(color.B * 255 + 0.5)
	)
end
function RewardCard._top2(parent, data, value: number?, uiScale: number, options)
	local MutationType = require(script.Parent:WaitForChild("MutationType"))
	local style = RarityReveal.Style(data and data.Rarity)
	local success, result = pcall(function() return require(Shared:WaitForChild("AwakeningConfig")) end)
	local mutation = data and data.Mutation
	local hasMutation = success and result and result.HasMutation(data)
	local top2 = Instance.new("Frame")
	top2.Name = "Top2"
	top2.AnchorPoint = Vector2.new(0.5, 0)
	top2.Position = UDim2.new(0.5, 0, RewardCard.TITLE_Y - 0.045, 0)
	top2.Size = UDim2.new(1, 0, 0, (hasMutation and 142 or 110) * uiScale)
	top2.BackgroundTransparency = 1
	top2.ZIndex = 6
	top2.Parent = parent

	local style2 = {
		pal = if style.Secret
			then { white, Color3.fromRGB(196, 198, 214), white, Color3.fromRGB(150, 152, 170) }
			else { style.Light, style.Color, style.Color:Lerp(style.Dark, 0.25), style.Color },
		span = 0.5, speed = 0.14, rot = 0,
		stroke = if style.Secret then color else style.Dark:Lerp(color, 0.6),
		shine = if hasMutation then nil else 3,
		prestige = 0.4,
	}
	local list = {}
	if hasMutation then
		if mutation.Size and mutation.Size ~= "Normal" and result.Stages[mutation.Size] then
			table.insert(list, { string.upper(result.Stages[mutation.Size].Label or mutation.Size), mutation.Size })
		end
		local visual = mutation.Visual and mutation.Visual ~= "Normal" and result.Visuals[mutation.Visual]
		if visual then
			table.insert(list, { string.upper(visual.Label or mutation.Visual), mutation.Visual })
		end
	end
	if #list == 0 then list = { { style.Id, style2 } } end
	local textSize = (hasMutation and 56 or 50) * uiScale
	local maxPrestige = 0
	for _, item in ipairs(list) do
		local v = if type(item[2]) == "table" then item[2] else MutationType.Style(item[2])
		maxPrestige = math.max(maxPrestige, v and v.prestige or 0)
	end

	local headGroup = Instance.new("Frame")
	headGroup.Name = "HeadGroup"
	headGroup.AnchorPoint = Vector2.new(0.5, 0.5)
	headGroup.Position = UDim2.new(0.5, 0, 0, uiScale * 30)
	headGroup.Size = UDim2.new(1, 0, 0, textSize * 1.25)
	headGroup.BackgroundTransparency = 1
	headGroup.ZIndex = 7
	headGroup.Parent = top2
	local uiScale2 = Instance.new("UIScale")
	uiScale2.Parent = headGroup
	local function wordRow(name: string, xOffset: number, yOffset: number, flag: boolean)
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.BackgroundTransparency = 1
		frame.Position = UDim2.fromOffset(xOffset, yOffset)
		frame.Size = UDim2.fromScale(1, 1)
		frame.ZIndex = if flag then 6 else 7
		local uiListLayout = Instance.new("UIListLayout")
		uiListLayout.FillDirection = Enum.FillDirection.Horizontal
		uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		uiListLayout.Padding = UDim.new(0, uiScale * 16)
		uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		uiListLayout.Parent = frame
		frame.Parent = headGroup
		local textLabelsByLayoutOrder = {}
		for layoutOrder, item in ipairs(list) do
			local textLabel = text(frame, "W" .. layoutOrder, item[1], font3, textSize, if flag then color else white)
			textLabel.AnchorPoint = Vector2.new(0, 0)
			textLabel.AutomaticSize = Enum.AutomaticSize.X
			textLabel.Size = UDim2.fromOffset(0, textSize * 1.2)
			textLabel.LayoutOrder = layoutOrder
			textLabel.ZIndex = frame.ZIndex
			if flag then
				textLabel.TextTransparency = 0.55
				local uiStroke = textLabel:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
				uiStroke.Color = color
				uiStroke.Thickness = math.clamp(textSize * 0.055, 1.6, 4)
				uiStroke.Transparency = 0.55
				uiStroke.LineJoinMode = Enum.LineJoinMode.Round
				uiStroke.Parent = textLabel
			end
			textLabelsByLayoutOrder[layoutOrder] = textLabel
		end
		return frame, uiListLayout, textLabelsByLayoutOrder
	end
	local frame = wordRow("Shadow", uiScale * 2, uiScale * 4, true)
	local frame2, uiListLayout, textLabelsByLayoutOrder = wordRow("Words", 0, 0, false)
	for i, styles in ipairs(list) do
		if type(styles[2]) == "table" then
			MutationType.Apply(textLabelsByLayoutOrder[i], "Odds", { style = styles[2], seed = 0.1 * i })
		else
			MutationType.Apply(textLabelsByLayoutOrder[i], styles[2], { seed = 0.83 + 0.2 * i })
		end
	end

	if data and data.IsNew then
		local textSize2 = math.floor(math.max(15, textSize * 0.4) + 0.5)
		local function newTag(parent, flag: boolean)
			local newTag2 = Instance.new("TextLabel")
			newTag2.Name = "NewTag"
			newTag2.BackgroundTransparency = 1
			newTag2.FontFace = font
			newTag2.Text = "NEW!"
			newTag2.TextSize = textSize2
			newTag2.TextColor3 = white
			newTag2.AutomaticSize = Enum.AutomaticSize.X
			newTag2.Size = UDim2.fromOffset(0, textSize * 1.2)
			newTag2.TextYAlignment = Enum.TextYAlignment.Top
			newTag2.Rotation = -18
			newTag2.LayoutOrder = #list + 1
			newTag2.ZIndex = parent.ZIndex

			local uiPadding = Instance.new("UIPadding")
			uiPadding.PaddingTop = UDim.new(0, -math.floor(textSize * 0.06))
			uiPadding.PaddingLeft = UDim.new(0, math.floor(uiScale * 4))
			uiPadding.Parent = newTag2
			local uiStroke = Instance.new("UIStroke")
			uiStroke.Color = Color3.new(0, 0, 0)
			uiStroke.Thickness = math.max(1.5, textSize2 * 0.08)
			uiStroke.LineJoinMode = Enum.LineJoinMode.Round
			uiStroke.Parent = newTag2
			if flag then
				newTag2.TextTransparency = 1
				uiStroke.Transparency = 1
			end
			newTag2.Parent = parent
			return newTag2
		end
		newTag(frame, true)
		local tag = newTag(frame2, false)
		tag.TextTransparency = 1
		task.delay(0.18, function()
			if tag.Parent then
				tween(tag, 0.2, { TextTransparency = 0 })
			end
		end)
	end

	local function line(name: string, textSize: number, yOffset: number)
		local textLabel = text(top2, name .. "Shadow", "", font3, textSize, color)
		textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		textLabel.Position = UDim2.new(0.5, uiScale * 2, 0, yOffset + uiScale * 3)
		textLabel.TextTransparency = 0.55
		textLabel.ZIndex = 6
		textLabel.Size = UDim2.new(0, 0, 0, textSize * 1.2)
		textLabel.AutomaticSize = Enum.AutomaticSize.X
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color = color
		uiStroke.Thickness = math.clamp(textSize * 0.055, 1.6, 4)
		uiStroke.Transparency = 0.55
		uiStroke.LineJoinMode = Enum.LineJoinMode.Round
		uiStroke.Parent = textLabel
		local textLabel2 = text(top2, name, "", font3, textSize, white)
		textLabel2.AnchorPoint = Vector2.new(0.5, 0.5)
		textLabel2.Position = UDim2.new(0.5, 0, 0, yOffset)
		textLabel2.Size = UDim2.new(0, 0, 0, textSize * 1.2)
		textLabel2.AutomaticSize = Enum.AutomaticSize.X
		textLabel2.ZIndex = 7
		return textLabel2, textLabel
	end
	local textSize2 = (hasMutation and 46 or 34) * uiScale
	local root, textLabel = line("Odds", textSize2, (hasMutation and 86 or 76) * uiScale)
	MutationType.Apply(root, "Odds", { seed = 0.55 })

	local textLabel2 = text(top2, "RatingTag", "RARITY RATING", font3, uiScale * 15, Color3.fromRGB(226, 228, 240))
	textLabel2.AnchorPoint = Vector2.new(0.5, 0.5)
	textLabel2.Position = UDim2.new(0.5, 0, 0, (hasMutation and 147 or 103.2) * uiScale)
	textLabel2.Size = UDim2.new(0, 0, 0, uiScale * 18)
	textLabel2.AutomaticSize = Enum.AutomaticSize.X
	textLabel2.ZIndex = 7
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.Thickness = 1.6
	uiStroke.Transparency = 0.35
	uiStroke.Parent = textLabel2
	local function sync()
		textLabel2.TextTransparency = math.max(root.TextTransparency, 0.15)
		uiStroke.Transparency = math.max(root.TextTransparency, 0.35)
		textLabel2.Visible = root.Visible
	end
	sync()
	root:GetPropertyChangedSignal("TextTransparency"):Connect(sync)
	root:GetPropertyChangedSignal("Visible"):Connect(sync)

	local textLabel3, textLabel4
	if hasMutation then
		textLabel3, textLabel4 = line("Rarity", uiScale * 22, uiScale * 124)
		textLabel3.Text = style.Id
		textLabel4.Text = style.Id
		MutationType.Apply(textLabel3, "Odds", { style = style2, seed = 0.2 })
	end

	local scale = 1
	local function measure()
		local x = uiListLayout.AbsoluteContentSize.X
		local v = top2.AbsoluteSize.X * 0.94
		scale = if x > 0 and v > 0 then math.min(1, v / x) else 1
	end

	measure()

	local staticOdds = hasMutation and options.staticOdds
	local v = { root = top2, word = textLabelsByLayoutOrder[1] }
	local v2 = { done = false, root = root }
	local running = true
	function v.Destroy()
		running = false
		top2:Destroy()
	end
	function v2.Destroy()
		running = false
	end
	function v2.Finish()
		v2.done = true
	end

	uiScale2.Scale = scale * (hasMutation and 1.55 or 1.35)
	for _, textLabel5 in ipairs(textLabelsByLayoutOrder) do
		textLabel5.TextTransparency = 1
	end
	for _, label in ipairs(frame:GetChildren()) do
		if label:IsA("TextLabel") then label.TextTransparency = 1 end
	end
	tween(uiScale2, 0.34, { Scale = scale }, Enum.EasingStyle.Back)
	for _, textLabel5 in ipairs(textLabelsByLayoutOrder) do
		tween(textLabel5, 0.14, { TextTransparency = 0 })
	end
	for _, label in ipairs(frame:GetChildren()) do
		if label:IsA("TextLabel") then
			tween(label, 0.3, { TextTransparency = 0.55 })
		end
	end
	task.delay(0.2, function()
		if not running then return end
		for i, textLabel in ipairs(textLabelsByLayoutOrder) do
			RarityReveal.Sweep(textLabel, nil, 0.5)
			if hasMutation then MutationType.Burst(textLabel, list[i][2]) end
		end
	end)
	task.delay(0.4, function()
		if running then
			measure()
			uiScale2.Scale = scale
		end
	end)

	if hasMutation and maxPrestige >= 0.5 then
		local v3 = (maxPrestige - 0.5) * 0.5 * 2 + 0.35
		local startTime = os.clock()
		local renderSteppedConnection
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if not running or not headGroup.Parent then
				renderSteppedConnection:Disconnect()
				return
			end
			local elapsed = os.clock() - startTime
			headGroup.Rotation = math.sin(elapsed * 1.1) * v3 * math.clamp(elapsed / 0.8, 0, 1)
		end)
	end
	local function show(parent, parent2, scale: number)
		if not parent then return end
		parent.Visible = true
		if parent2 then parent2.Visible = true end
		local uiScale = Instance.new("UIScale")
		uiScale.Scale = scale
		uiScale.Parent = parent
		tween(uiScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		task.delay(0.32, function() uiScale:Destroy() end)
		if parent2 then
			local uiScale3 = Instance.new("UIScale")
			uiScale3.Scale = scale
			uiScale3.Parent = parent2
			tween(uiScale3, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
			task.delay(0.32, function() uiScale3:Destroy() end)
		end
	end
	root.Visible = false
	textLabel.Visible = false
	if textLabel3 then
		textLabel3.Visible = false
		textLabel4.Visible = false
	end
	local value2 = if type(value) == "number" and value == value and value >= 1 then value else nil
	local function landed()
		RarityReveal.Sweep(root, nil, 0.45)
		MutationType.Burst(root, "Odds", math.floor(maxPrestige * 8 + 6))
		if textLabel3 then show(textLabel3, textLabel4, 0.7) end
	end
	task.delay(if staticOdds then 0.05 else options.oddsDelay or 0.35, function()
		if not running then return end
		local success, result = pcall(function()
			return require(Shared:WaitForChild("AwakeningConfig"))
		end)
		local function fmt(p: number, isFinal: boolean)
			if success and result then
				return if isFinal then result.OneIn(p) else "1 IN " .. result.Commas(p)
			end
			return "1 IN " .. RarityReveal.Commas(p)
		end
		local function set(text2: string)
			root.Text = text2
			textLabel.Text = text2
		end
		if not value2 then
			set("")
			v2.done = true
			if textLabel3 then show(textLabel3, textLabel4, 0.7) end
			return
		end
		if options.staticOdds then
			set(fmt(value2, true))
			show(root, textLabel, if staticOdds then 1.45 else 1.25)
			task.delay(0.18, function()
				if running then
					landed()
				end
			end)
			v2.done = true
			return
		end
		show(root, textLabel, 0.7)
		local result2 = RarityReveal.Schedule(value2)
		local startTime = os.clock()
		local i = 1
		set("1 IN 1")
		while running and root.Parent do
			local elapsed = os.clock() - startTime
			while i <= #result2 and elapsed >= result2[i].at do
				local entry = result2[i]
				local isFinal = entry.kind == "final"
				set(fmt(entry.v, isFinal))
				local progress = math.clamp(elapsed / math.max(result2[#result2].at, 0.01), 0, 1)
				if isFinal then
					RarityReveal.Sfx("CineTick", 0.55, 1.8)
					local uiScale = Instance.new("UIScale")
					uiScale.Scale = 1.3
					uiScale.Parent = root
					tween(uiScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
					task.delay(0.31, function() uiScale:Destroy() end)
					landed()
				else
					RarityReveal.Sfx("CineTick", progress * 0.16 + 0.28, progress * 0.75 + 0.9)
				end
				i += 1
			end
			if i > #result2 then
				break
			end
			task.wait()
		end
		v2.done = true
	end)
	return v, v2
end

function RewardCard.New(parent, data, options)
	options = options or {}
	local uiScale = options.uiScale or 1
	local layout = RewardCard.Layout()
	local style = RarityReveal.Style(data and data.Rarity)
	local accent2 = accent(style.Tier)
	local v = { shown = false, atmo = options.atmo }
	local running = true
	local revealCard = Instance.new("Frame")
	revealCard.Name = "RevealCard"
	revealCard.BackgroundTransparency = 1
	revealCard.Size = UDim2.fromScale(1, 1)
	revealCard.ZIndex = 5
	revealCard.Parent = parent
	v.root = revealCard

	local mutation = data and data.Mutation
	local visual = type(mutation) == "table" and mutation.Visual or nil
	if visual and visual ~= "Normal" and (not parent or not parent:FindFirstChild("MutationVignette")) then
		local success, MutationVignette = pcall(require, script.Parent:WaitForChild("MutationVignette"))
		if success and MutationVignette then
			local success2, result = pcall(MutationVignette.Attach, revealCard, visual, { zIndex = 0 })
			if success2 and result then v.vignette = result end
		end
	end

	if options.oddsExternal then
		local oddsTease = parent and parent:FindFirstChild("OddsTease", true)
		if oddsTease and oddsTease:IsA("GuiObject") then oddsTease.Visible = false end
		options.staticOdds = true
		options.oddsExternal = false
	end

	local v2 = data and RarityRatingConfig.ForHatch(data)

	if type(options.overall) == "number" and options.overall == options.overall and options.overall >= 1 then
		v2 = options.overall
	end
	v.title, v.odds = RewardCard._top2(revealCard, data, v2, uiScale, options)

	local ui = layout.ui
	local bottom = Instance.new("Frame")
	bottom.Name = "Bottom"
	bottom.AnchorPoint = Vector2.new(0.5, 1)
	bottom.Position = UDim2.fromScale(0.5, layout.cardY)
	bottom.Size = UDim2.fromOffset(640, RewardCard.CARD_H)
	bottom.BackgroundTransparency = 1
	bottom.Visible = false
	local uiScale2 = Instance.new("UIScale")
	uiScale2.Scale = ui
	uiScale2.Parent = bottom
	bottom.Parent = revealCard

	local backing = Instance.new("Frame")
	backing.Name = "Backing"
	backing.AnchorPoint = Vector2.new(0.5, 0.5)
	backing.Position = UDim2.fromScale(0.5, 0.52)
	backing.Size = UDim2.fromScale(1.1, 1.3)
	backing.BackgroundColor3 = Color3.new(0, 0, 0)
	backing.BackgroundTransparency = 1
	backing.BorderSizePixel = 0
	backing.ZIndex = 1
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.55),
		NumberSequenceKeypoint.new(0.7, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	uiGradient.Parent = backing
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = backing
	backing.Parent = bottom
	local name = data and data.Name or "Mystery Animal"

	local text2

	pcall(function() return require(Shared:WaitForChild("AwakeningConfig")) end)
	if data then local _mutation = data.Mutation end

	local step = if #name > 20 then math.max(28, math.floor(960 / #name)) else 48
	local textLabel = text(bottom, "NameShadow", name, font3, step, color)
	textLabel.Position = UDim2.new(0.5, 3, 0, 23)
	textLabel.Size = UDim2.new(1, 0, 0, 52)
	textLabel.TextTransparency = 0.45
	textLabel.ZIndex = 2
	local textLabel2 = text(
		bottom,
		"Name",
		name,
		font3,
		step,
		white,
		if style.Secret then color else style.Dark:Lerp(color, 0.6),
		math.clamp(step * 0.065, 2, 3.4)
	)
	if text2 then
		textLabel2.RichText = true
		textLabel2.Text = text2
	end
	textLabel2.Position = UDim2.new(0.5, 0, 0, 20)
	textLabel2.Size = UDim2.new(1, 0, 0, 52)
	textLabel2.ZIndex = 3
	textLabel2.TextScaled = false
	local uiGradient2 = Instance.new("UIGradient")
	uiGradient2.Rotation = 90
	if style.Secret then
		uiGradient2.Color = ColorSequence.new(white, Color3.fromRGB(200, 200, 210))
	else
		uiGradient2.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, white),
			ColorSequenceKeypoint.new(0.62, white),
			ColorSequenceKeypoint.new(1, style.Light),
		})
	end
	uiGradient2.Parent = textLabel2

	local accent3 = Instance.new("Frame")
	accent3.Name = "Accent"
	accent3.AnchorPoint = Vector2.new(0.5, 0.5)
	accent3.Position = UDim2.new(0.5, 0, 0, 45)
	accent3.Size = UDim2.new(0, 0, 0, 3)
	accent3.BorderSizePixel = 0
	accent3.BackgroundColor3 = if style.Secret then white else style.Color
	accent3.BackgroundTransparency = accent2.line
	accent3.ZIndex = 3
	local uiGradient3 = Instance.new("UIGradient")
	uiGradient3.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0),
		NumberSequenceKeypoint.new(0.8, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	uiGradient3.Parent = accent3
	accent3.Parent = bottom

	local value, text3 = incomeOf(data)
	local incomeRow = Instance.new("Frame")
	incomeRow.Name = "IncomeRow"
	incomeRow.AnchorPoint = Vector2.new(0.5, 0.5)
	incomeRow.Position = UDim2.new(0.5, 0, 0, 68)
	incomeRow.Size = UDim2.new(1, 0, 0, 44)
	incomeRow.BackgroundTransparency = 1
	incomeRow.ZIndex = 3
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Padding = UDim.new(0, 10)
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = incomeRow
	incomeRow.Parent = bottom
	local income = Instance.new("Frame")
	income.Name = "Income"
	income.LayoutOrder = 1
	income.AutomaticSize = Enum.AutomaticSize.X
	income.Size = UDim2.fromOffset(0, 42)
	income.BackgroundColor3 = Color3.fromRGB(12, 34, 14)
	income.BackgroundTransparency = 0.15
	income.ZIndex = 3
	local uiCorner2 = Instance.new("UICorner")
	uiCorner2.CornerRadius = UDim.new(0.5, 0)
	uiCorner2.Parent = income
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color2:Lerp(white, 0.15)
	uiStroke.Thickness = 2.5
	uiStroke.Transparency = 0.1
	uiStroke.Parent = income
	local uiGradient4 = Instance.new("UIGradient")
	uiGradient4.Rotation = 90
	uiGradient4.Color = ColorSequence.new(Color3.fromRGB(150, 190, 150), white)
	uiGradient4.Parent = income
	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingLeft = UDim.new(0, 24)
	uiPadding.PaddingRight = UDim.new(0, 24)
	uiPadding.Parent = income

	local HudStyle = require(Shared:WaitForChild("HudStyle"))
	local text4 = HudStyle.Text(income, {
		text = text3,
		size = 38,
		ramp = HudStyle.Ramps.Green,
		strokeT = 3.4,
		shadow = 3,
		name = "Value",
		z = 3,
	})
	local valueShadow = income:FindFirstChild("ValueShadow")
	text4.AutomaticSize = Enum.AutomaticSize.X
	text4.Size = UDim2.fromScale(0, 1)
	income.Visible = text3 ~= ""
	income.Parent = incomeRow

	income.BackgroundTransparency = 1
	uiCorner2:Destroy()
	uiStroke:Destroy()
	uiGradient4:Destroy()
	uiPadding.PaddingLeft, uiPadding.PaddingRight = UDim.new(0, 0), UDim.new(0, 0)

	local incomeGlow = Instance.new("Frame")
	incomeGlow.Name = "IncomeGlow"
	incomeGlow.AnchorPoint = Vector2.new(0.5, 0.5)
	incomeGlow.Position = UDim2.new(0.5, 0, 0, 68)
	incomeGlow.Size = UDim2.fromOffset(380, 64)
	incomeGlow.BackgroundColor3 = color2
	incomeGlow.BackgroundTransparency = 1
	incomeGlow.ZIndex = 2
	local uiCorner3 = Instance.new("UICorner")
	uiCorner3.CornerRadius = UDim.new(0.5, 0)
	uiCorner3.Parent = incomeGlow
	local uiGradient5 = Instance.new("UIGradient")
	uiGradient5.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	uiGradient5.Parent = incomeGlow
	incomeGlow.Parent = bottom

	task.spawn(function()
		if text3 == "" then return end
		local success, result = pcall(function()
			local getTextBoundsParams = Instance.new("GetTextBoundsParams")
			getTextBoundsParams.Text = text3
			getTextBoundsParams.Font = font
			getTextBoundsParams.Size = 38
			getTextBoundsParams.Width = 2000
			return game:GetService("TextService"):GetTextBoundsAsync(getTextBoundsParams)
		end)
		if success and result and running and text4.Parent then
			text4.AutomaticSize = Enum.AutomaticSize.None
			text4.Size = UDim2.new(0, math.ceil(result.X) + 6, 1, 0)
		end
	end)

	if data and data.Preview then
		local previewHost = Instance.new("Frame")
		previewHost.Name = "PreviewHost"
		previewHost.BackgroundTransparency = 1
		previewHost.Size = UDim2.fromScale(1, 1)
		local uiScale3 = Instance.new("UIScale")
		uiScale3.Parent = previewHost
		previewHost.Parent = revealCard
		local textLabel3 = text(
			previewHost,
			"PreviewTag",
			data.Prototype and "PROTOTYPE - TEST ONLY - NOT AWARDED" or "TEST PREVIEW - NOT AWARDED",
			font2,
			14,
			Color3.fromRGB(255, 110, 110),
			Color3.fromRGB(60, 0, 0),
			1.5
		)
		textLabel3.AnchorPoint = Vector2.new(0, 0)
		textLabel3.Position = UDim2.new(0.02, 0, 0.07, 0)
		textLabel3.Size = UDim2.fromOffset(320, 18)
		textLabel3.TextXAlignment = Enum.TextXAlignment.Left
	end

	local renderSteppedConnection, sfx
	local function stopCount(flag: boolean)
		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
		if sfx then
			local previousSfx = sfx
			sfx = nil
			pcall(function()
				tween(previousSfx, 0.08, { Volume = 0 })
				task.delay(0.1, function() previousSfx:Destroy() end)
			end)
		end
		if flag then text4.Text = text3 end
	end
	v.counted = false
	local function startCount()
		v.countStartAt = os.clock()
		revealCard:SetAttribute("CountStartedAt", v.countStartAt)
		if text3 == "" or not (value > 0 and value < math.huge) then
			text4.Text = text3
			v.counted = true
			RarityReveal.Sfx(accent2.conf[1], accent2.conf[2], accent2.conf[3])
			if accent2.sting then
				task.delay(0.07, function()
					RarityReveal.Sfx(accent2.sting[1], accent2.sting[2], accent2.sting[3])
				end)
			end
			return
		end
		text4.Text = "$0/s"
		sfx = RarityReveal.Sfx("CineWhistleTone", 0.05, 0.85)
		if sfx then
			tween(
				sfx,
				RewardCard.COUNT_TIME,
				{ PlaybackSpeed = 1.35, Volume = 0.11 },
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.In
			)
		end
		local startTime = os.clock()
		local lastText = ""
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if not running or not text4.Parent then
				stopCount(false)
				return
			end
			local progress = (os.clock() - startTime) / RewardCard.COUNT_TIME
			if progress >= 1 then
				stopCount(true)
				v.counted = true
				RarityReveal.Sfx(accent2.conf[1], accent2.conf[2], accent2.conf[3])
				if accent2.sting then
					task.delay(
						0.07,
						function()
							RarityReveal.Sfx(accent2.sting[1], accent2.sting[2], accent2.sting[3])
						end
					)
				end

				local pop = income:FindFirstChild("Pop") or Instance.new("UIScale")
				pop.Name = "Pop"
				pop.Scale = 1.12
				pop.Parent = income
				tween(pop, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
				RarityReveal.Sweep(text4, nil, 0.45)
				return
			end
			local text5 = RewardCard.CountText(value, progress)
			if text5 ~= lastText then
				lastText = text5
				text4.Text = text5
			end
		end)
	end

	local function showBottom()
		if not running or v.shown or not revealCard.Parent then return end
		v.shown = true
		bottom.Visible = true
		uiScale2.Scale = ui * 0.72
		tween(uiScale2, 0.42, { Scale = ui }, Enum.EasingStyle.Back)
		for _, guiObject in ipairs({ textLabel2, textLabel, text4, valueShadow }) do
			local textTransparency = guiObject.TextTransparency
			guiObject.TextTransparency = 1
			tween(guiObject, 0.25, { TextTransparency = textTransparency })
		end
		income.BackgroundTransparency = 1
		tween(backing, 0.5, { BackgroundTransparency = 0.45 })
		task.delay(0.12, function()
			if not running then return end
			tween(accent3, 0.45, { Size = UDim2.new(0.62, 0, 0, 3) }, Enum.EasingStyle.Quart)
			RarityReveal.Sweep(textLabel2, nil, 0.55)
		end)
		startCount()

		if v.atmo and v.atmo.Accent then pcall(v.atmo.Accent) end
		if accent2.ring then
			local frame = Instance.new("Frame")
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			frame.Position = UDim2.new(0.5, 0, 0, 22)
			frame.Size = UDim2.fromOffset(40, 16)
			frame.BackgroundTransparency = 1
			frame.ZIndex = 2
			local uiCorner = Instance.new("UICorner")
			uiCorner.CornerRadius = UDim.new(0.5, 0)
			uiCorner.Parent = frame
			local uiStroke = Instance.new("UIStroke")
			uiStroke.Color = if style.Secret then white else style.Light
			uiStroke.Thickness = 3
			uiStroke.Transparency = 0.15
			uiStroke.Parent = frame
			frame.Parent = bottom
			tween(frame, 0.6, { Size = UDim2.fromOffset(620, 110) }, Enum.EasingStyle.Quart)
			tween(uiStroke, 0.6, { Transparency = 1, Thickness = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.delay(0.65, function() frame:Destroy() end)
		end
		if accent2.shimmer then
			task.spawn(function()
				while running and revealCard.Parent do
					task.wait(2.8)
					if running and revealCard.Parent then
						RarityReveal.Sweep(textLabel2, nil, 0.7)
					end
				end
			end)
		end
	end
	v.ShowBottom = showBottom

	task.spawn(function()
		local startTime = os.clock()
		if options.oddsExternal or not v.odds then
			task.wait(options.bottomDelay or 0.9)
		else
			while running and not v.odds.done and os.clock() - startTime < 4.5 do
				task.wait()
			end
			task.wait(math.max(0.15, 0.9 - (os.clock() - startTime)))
		end
		showBottom()
	end)

	function v.Busy(): boolean
		return not v.shown or not v.counted or v.odds ~= nil and not v.odds.done
	end
	function v.Destroy()
		running = false
		stopCount(true)
		if v.odds then pcall(v.odds.Destroy) end
		if v.title then pcall(v.title.Destroy) end
		revealCard:Destroy()
	end
	return v
end

function RewardCard.Atmosphere(data)
	local style = RarityReveal.Style(data.rarity)
	local accent2 = accent(style.Tier)
	local color = if style.Secret then white else style.Color
	local v = { k = 0, t0 = os.clock(), pulseT = nil }
	local instances = {}
	if data.vignette ~= false and data.gui then
		local edges = {}
		for _, rotations in ipairs({
			{ 0, 0, 1, 0.24, 90 },
			{ 0, 0.76, 1, 0.24, -90 },
			{ 0, 0, 0.18, 1, 0 },
			{ 0.82, 0, 0.18, 1, 180 },
		}) do
			local frame = Instance.new("Frame")
			frame.BorderSizePixel = 0
			frame.BackgroundColor3 = Color3.new(0, 0, 0)
			frame.BackgroundTransparency = 1
			frame.Position = UDim2.fromScale(rotations[1], rotations[2])
			frame.Size = UDim2.fromScale(rotations[3], rotations[4])
			frame.ZIndex = 0
			local uiGradient = Instance.new("UIGradient")
			uiGradient.Rotation = rotations[5]
			uiGradient.Transparency = NumberSequence.new(0, 1)
			uiGradient.Parent = frame
			frame.Parent = data.gui
			table.insert(edges, frame)
		end
		v.edges = edges
		for _, edge in ipairs(edges) do
			table.insert(instances, edge)
		end
	end
	if data.dof ~= false then
		local rewardFocus = Instance.new("DepthOfFieldEffect")
		rewardFocus.Name = "RewardFocus"
		rewardFocus.FarIntensity = 0
		rewardFocus.NearIntensity = 0
		rewardFocus.FocusDistance = 30
		rewardFocus.InFocusRadius = 20
		rewardFocus.Parent = Workspace.CurrentCamera
		v.dof = rewardFocus
		table.insert(instances, rewardFocus)
	end
	if data.model and data.folder then
		local rewardRim = Instance.new("Part")
		rewardRim.Name = "RewardRim"
		rewardRim.Anchored = true
		rewardRim.CanCollide = false
		rewardRim.CanQuery = false
		rewardRim.CanTouch = false
		rewardRim.CastShadow = false
		rewardRim.Transparency = 1
		rewardRim.Size = Vector3.new(0.2, 0.2, 0.2)
		local pointLight = Instance.new("PointLight")
		pointLight.Color = if style.Secret then white else style.Color:Lerp(white, 0.25)
		pointLight.Brightness = 0
		pointLight.Shadows = false
		pointLight.Parent = rewardRim
		rewardRim.Parent = data.folder
		v.rim = rewardRim
		v.rimLight = pointLight
		table.insert(instances, rewardRim)

		local rewardSeparation = Instance.new("Highlight")
		rewardSeparation.Name = "RewardSeparation"
		rewardSeparation.Adornee = data.model
		rewardSeparation.DepthMode = Enum.HighlightDepthMode.Occluded
		rewardSeparation.FillColor = color
		rewardSeparation.FillTransparency = 1
		rewardSeparation.OutlineColor = color:Lerp(white, 0.4)
		rewardSeparation.OutlineTransparency = 1
		rewardSeparation.Parent = data.folder
		v.hl = rewardSeparation
		table.insert(instances, rewardSeparation)
	end
	local function pulse()
		if not v.pulseT then return 0 end
		local elapsed = os.clock() - v.pulseT
		if elapsed > 2 then return 0 end
		return accent2.pulse * math.exp(-elapsed * 3.2) * math.clamp(elapsed / 0.06, 0, 1)
	end
	function v.Step(p)
		local v2 = math.clamp((os.clock() - v.t0) / 0.8, 0, 1)
		v2 = v2 * v2 * (3 - v2 * 2)
		v.k = v2
		local pulse2 = pulse()
		if v.edges then
			local backgroundColor
			if accent2.tint > 0 then
				backgroundColor = color:Lerp(Color3.new(0, 0, 0), 1 - accent2.tint * math.clamp(pulse2 * 1.6, 0, 1))
			else
				backgroundColor = Color3.new(0, 0, 0)
			end
			for _, edge in ipairs(v.edges) do
				edge.BackgroundTransparency = 1 - v2 * 0.4
				edge.BackgroundColor3 = backgroundColor
			end
		end
		local model = data.model
		if not model or not model.Parent then return end
		local success, boundingBox, size = pcall(model.GetBoundingBox, model)
		if not success then return end
		local position = boundingBox.Position
		local r = math.max(size.X, size.Y, size.Z)
		v.c = position
		v.r = r
		v.size = size
		if v.dof then
			v.dof.FocusDistance = (position - p.CFrame.Position).Magnitude
			v.dof.InFocusRadius = r * 0.6 + 3
			v.dof.FarIntensity = v2 * 0.5
		end
		if v.rim then
			local offset = p.CFrame.Position - position
			local unit = if offset.Magnitude > 0.001 then offset.Unit else Vector3.zAxis
			v.rim.CFrame = CFrame.new(position + unit * (r * 0.45) + Vector3.yAxis * (size.Y * 0.45))
			v.rimLight.Range = math.clamp(r * 1.1 + 6, 10, 60)
			v.rimLight.Brightness = accent2.rim
				* 1.25
				* v2
				* (math.sin(os.clock() * 2) * 0.08 + 0.92)
				* (pulse2 * 1.6 + 1)
		end
		if v.hl then
			v.hl.FillTransparency = 1 - pulse2 * 0.1
		end
	end

	function v.Accent()
		if v.pulseT or not (data.model and data.model.Parent and data.folder and data.folder.Parent) then
			return
		end
		v.pulseT = os.clock()
		local success, boundingBox, vector = pcall(data.model.GetBoundingBox, data.model)
		if not success then return end
		local v2 = math.max(vector.X, vector.Z) * 0.5
		local position = boundingBox.Position - Vector3.yAxis * (vector.Y / 2 - 0.15)
		for i = 1, if accent2.pulse >= 1 then 2 else 1 do
			task.delay((i - 1) * 0.14, function()
				if not data.folder.Parent then return end
				local rewardWave = Instance.new("Part")
				rewardWave.Name = "RewardWave"
				rewardWave.Shape = Enum.PartType.Cylinder
				rewardWave.Anchored = true
				rewardWave.CanCollide = false
				rewardWave.CanQuery = false
				rewardWave.CanTouch = false
				rewardWave.CastShadow = false
				rewardWave.Material = Enum.Material.Neon
				rewardWave.Color = color
				rewardWave.Transparency = 1 - 0.45 * accent2.pulse
				rewardWave.Size = Vector3.new(0.08, v2 * 0.8, v2 * 0.8)
				rewardWave.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
				rewardWave.Parent = data.folder
				table.insert(instances, rewardWave)
				local product = v2 * (2.2 + 0.5 * accent2.pulse)
				tween(
					rewardWave,
					0.75,
					{ Size = Vector3.new(0.08, product, product), Transparency = 1 },
					Enum.EasingStyle.Quart
				)
				task.delay(0.8, function() rewardWave:Destroy() end)
			end)
		end
		if accent2.spark > 0 then
			local rewardSparks = Instance.new("Part")
			rewardSparks.Name = "RewardSparks"
			rewardSparks.Anchored = true
			rewardSparks.CanCollide = false
			rewardSparks.CanQuery = false
			rewardSparks.CanTouch = false
			rewardSparks.CastShadow = false
			rewardSparks.Transparency = 1
			rewardSparks.Size = vector * 0.9
			rewardSparks.CFrame = boundingBox
			local particleEmitter = Instance.new("ParticleEmitter")
			particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			particleEmitter.Rate = 0
			particleEmitter.Shape = Enum.ParticleEmitterShape.Box
			particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
			particleEmitter.Color = ColorSequence.new(white, color:Lerp(white, 0.3))
			particleEmitter.LightEmission = 1
			particleEmitter.Lifetime = NumberRange.new(0.6, 1.1)
			particleEmitter.Speed = NumberRange.new(1.5, 4)
			particleEmitter.SpreadAngle = Vector2.new(180, 180)
			local value = math.clamp(v2 * 0.05, 0.25, 1.2)
			particleEmitter.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.2, value),
				NumberSequenceKeypoint.new(1, 0),
			})
			particleEmitter.Transparency = NumberSequence.new(0.1, 1)
			particleEmitter.Parent = rewardSparks
			rewardSparks.Parent = data.folder
			table.insert(instances, rewardSparks)
			particleEmitter:Emit(accent2.spark)
			task.delay(1.4, function() rewardSparks:Destroy() end)
		end
	end
	function v.Destroy()
		if v.conn then
			v.conn:Disconnect()
			v.conn = nil
		end
		for _, instance in ipairs(instances) do
			pcall(function() instance:Destroy() end)
		end
		table.clear(instances)
	end

	if data.autoStep then
		v.conn = RunService.RenderStepped:Connect(function()
			if not data.model or not data.model.Parent or v.rim and not v.rim.Parent then
				v.Destroy()
				return
			end
			pcall(v.Step, Workspace.CurrentCamera)
		end)
	end
	return v
end

-- Functions the bytecode holds but nothing creates:
do
	local function hex2(color: Color3): string
		return string.format(
			"#%02X%02X%02X",
			math.floor(color.R * 255),
			math.floor(color.G * 255),
			math.floor(color.B * 255)
		)
	end
end

return RewardCard