local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local SecretConfig = require(Shared:WaitForChild("SecretConfig"))
local Sounds = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Sounds")

local RarityReveal = {}

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
local color = Color3.fromRGB(24, 20, 34)

local byTier = {
	[1] = {
		punch = 1.5,
		rings = 0,
		sparks = 0,
		shake = 0,
		ribbon = false,
		final = { "TrainPop", 0.45, 1.25 },
		bang = "",
	},
	[2] = { punch = 1.7, rings = 1, sparks = 8, shake = 0, ribbon = true, final = { "TrainHit", 0.45, 1.1 }, bang = "" },
	[3] = {
		punch = 2.1,
		rings = 1,
		sparks = 14,
		shake = 0.1,
		ribbon = true,
		final = { "CineHatch", 0.38, 1.15 },
		bang = "!",
	},
	[4] = {
		punch = 2.5,
		rings = 2,
		sparks = 20,
		shake = 0.2,
		ribbon = true,
		final = { "CineExplosion", 0.42, 1.05 },
		bang = "!!!",
	},
	[5] = {
		punch = 2.8,
		rings = 3,
		sparks = 26,
		shake = 0.3,
		ribbon = true,
		final = { "CineExplosionHeavy", 0.48, 1 },
		bang = "!!!",
	},
	[6] = {
		punch = 3,
		rings = 2,
		sparks = 20,
		shake = 0.35,
		ribbon = true,
		final = { "CineBlackoutBoom", 0.6, 1.1 },
		bang = "!!!",
	},
}

function RarityReveal.Style(p: string?)
	if p == SecretConfig.RarityId then
		return { Id = "SECRET", Tier = 6, Color = white, Light = white, Dark = black, Secret = true }
	end
	local rarity = p and PetConfig.GetRarity(p)
	if not rarity then
		return { Id = "???", Tier = 1, Color = white, Light = white, Dark = color }
	end
	local dark = rarity.Dark or rarity.Color:Lerp(black, 0.6)
	return {
		Id = string.upper(rarity.Id),
		Tier = math.clamp(rarity.Order or 1, 1, 6),
		Color = rarity.Color,
		Light = rarity.Color:Lerp(white, 0.55),
		Dark = dark,
	}
end

local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local function commas(p: number)
	return NumberFormat.Commas(p)
end
RarityReveal.Commas = commas

local function tween(instance, duration, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end

local function sfx(childName: string, volume: number?, playbackSpeed: number?)
	local sound = Sounds:FindFirstChild(childName)
	if not sound or not sound:IsA("Sound") then return nil end
	local soundClone = sound:Clone()
	soundClone.Volume = volume or sound.Volume
	soundClone.PlaybackSpeed = playbackSpeed or 1
	soundClone.Parent = SoundService
	soundClone:Play()
	Debris:AddItem(soundClone, 6)
	return soundClone
end
RarityReveal.Sfx = sfx

local function label(parent, text: string, textSize: number, textColor: Color3, color: Color3, thickness: number)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Font = FredokaOne
	textLabel.Text = text
	textLabel.TextSize = textSize
	textLabel.TextColor3 = textColor
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = thickness
	uiStroke.Color = color
	uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	uiStroke.Parent = textLabel
	textLabel.Parent = parent
	return textLabel
end

function RarityReveal.Sweep(parent, textColor: Color3?, value: number?)
	if not parent or not parent.Parent then return end
	local shine = Instance.new("TextLabel")
	shine.Name = "Shine"
	shine.BackgroundTransparency = 1
	shine.Font = parent.Font
	shine.FontFace = parent.FontFace
	shine.TextSize = parent.TextSize
	shine.Text = parent.Text
	shine.TextColor3 = textColor or white
	shine.Size = UDim2.fromScale(1, 1)
	shine.ZIndex = parent.ZIndex + 1
	shine.TextXAlignment = parent.TextXAlignment
	shine.TextYAlignment = parent.TextYAlignment
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 20
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.42, 1),
		NumberSequenceKeypoint.new(0.5, 0.05),
		NumberSequenceKeypoint.new(0.58, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	uiGradient.Offset = Vector2.new(-1, 0)
	uiGradient.Parent = shine
	shine.Parent = parent
	tween(uiGradient, value or 0.5, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	Debris:AddItem(shine, (value or 0.5) + 0.05)
end

local function ring(parent, color: Color3, xOffset: number, thickness: number, duration: number)
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(20, 20)
	frame.BackgroundTransparency = 1
	frame.ZIndex = 1
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.Thickness = thickness
	uiStroke.Transparency = 0.1
	uiStroke.Parent = frame
	frame.Parent = parent
	tween(frame, duration, { Size = UDim2.fromOffset(xOffset, xOffset * 0.42) }, Enum.EasingStyle.Quart)
	tween(uiStroke, duration, { Transparency = 1, Thickness = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	Debris:AddItem(frame, duration + 0.05)
end

local function sparks(parent, sparks2: number, light: Color3, color: Color3, p: number, scale: number)
	for i = 1, sparks2 do
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(0.5, 0.5)
		local product = (4 + math.random() * 7) * scale
		frame.Size = UDim2.fromOffset(product, product)
		frame.Rotation = 45
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = if math.random() < 0.5 then light else color
		frame.ZIndex = 3
		frame.Parent = parent
		local angle = i / sparks2 * math.pi * 2 + math.random() * 0.5
		local product2 = p * (0.55 + math.random() * 0.45)
		local duration = 0.45 + math.random() * 0.35
		tween(frame, duration, {
			Position = UDim2.new(0.5, math.cos(angle) * product2, 0.5, math.sin(angle) * product2 * 0.45),
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(1, 1),
		}, Enum.EasingStyle.Quart)
		Debris:AddItem(frame, duration + 0.05)
	end
end

local lastTime = 0
local currentShake = 0
local v = 0
local debounce = false
function RarityReveal.Impulse(shake: number, value: number?)
	if shake <= 0 then return end
	local reducedMotion = false
	pcall(function() reducedMotion = UserSettings():GetService("UserGameSettings").ReducedMotion end)
	if reducedMotion then shake *= 0.35 end
	lastTime = os.clock()
	currentShake = shake
	v = value or 0.35
	if debounce then return end
	debounce = true
	RunService:BindToRenderStep("RarityRevealImpulse", Enum.RenderPriority.Camera.Value + 30, function()
		local progress = (os.clock() - lastTime) / v
		if progress >= 1 then
			RunService:UnbindFromRenderStep("RarityRevealImpulse")
			debounce = false
			return
		end
		local product = currentShake * (1 - progress) ^ 2
		local currentCamera = Workspace.CurrentCamera
		local angle = os.clock() * 55
		currentCamera.CFrame *= CFrame.Angles(
			math.rad(math.sin(angle) * product),
			math.rad(math.cos(angle * 1.3) * product * 0.7),
			0
		)
	end)
end

function RarityReveal.Title(parent, p: string?, options)
	options = options or {}
	local style = RarityReveal.Style(p)
	local entry = byTier[style.Tier]
	local scale = options.scale or 1
	local textSize = (options.size or 52) * scale
	local rarityTitle = Instance.new("Frame")
	rarityTitle.Name = "RarityTitle"
	rarityTitle.AnchorPoint = options.anchor or Vector2.new(0.5, 0.5)
	rarityTitle.Position = options.position or UDim2.fromScale(0.5, 0.1)
	rarityTitle.Size = UDim2.fromOffset(textSize * 9, textSize * 1.35)
	rarityTitle.BackgroundTransparency = 1
	rarityTitle.Visible = false
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = rarityTitle

	local frame
	if entry.ribbon then
		frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(0.5, 0.52)
		frame.Size = UDim2.new(0, 0, 0.62, 0)
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = if style.Secret then black else style.Color
		frame.BackgroundTransparency = 0.25
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.25, 0.35),
			NumberSequenceKeypoint.new(0.75, 0.35),
			NumberSequenceKeypoint.new(1, 1),
		})
		uiGradient.Parent = frame
		frame.Parent = rarityTitle
	end
	local word = label(rarityTitle, style.Id, textSize, white, style.Dark, math.max(3, textSize * 0.09))
	word.Size = UDim2.fromScale(1, 1)
	word.ZIndex = 2
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	if style.Secret then
		uiGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, white),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(205, 205, 212)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 120, 130)),
		})
	else
		uiGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, style.Light),
			ColorSequenceKeypoint.new(0.6, style.Color),
			ColorSequenceKeypoint.new(1, style.Color:Lerp(style.Dark, 0.35)),
		})
	end
	uiGradient.Parent = word
	rarityTitle.Parent = parent
	local v = { root = rarityTitle, word = word }
	local running = true
	function v.Destroy()
		running = false
		rarityTitle:Destroy()
	end
	task.delay(options.delay or 0, function()
		if not running or not rarityTitle.Parent then return end
		rarityTitle.Visible = true
		uiScale.Scale = entry.punch
		word.TextTransparency = 0.6
		tween(uiScale, 0.26 + style.Tier * 0.02, { Scale = 1 }, Enum.EasingStyle.Back)
		tween(word, 0.16, { TextTransparency = 0 })
		if frame then
			tween(frame, 0.35, { Size = UDim2.new(1, 0, 0.62, 0) }, Enum.EasingStyle.Quart)
		end
		task.delay(0.2, function()
			if not running then return end
			for i = 1, entry.rings do
				task.delay((i - 1) * 0.09, function()
					if rarityTitle.Parent then
						ring(
							rarityTitle,
							if i == 1 then style.Light else style.Color,
							textSize * (i * 2.5 + 6),
							3 * scale,
							i * 0.08 + 0.5
						)
					end
				end)
			end
			if entry.sparks > 0 then
				sparks(rarityTitle, entry.sparks, style.Light, style.Color, textSize * 4.2, scale)
			end
			RarityReveal.Sweep(word, nil, 0.45)
			if options.impact ~= false then RarityReveal.Impulse(entry.shake, 0.32) end
		end)
		if options.sound ~= false then
			sfx("TrainPop", 0.22 + style.Tier * 0.04, 0.85 + style.Tier * 0.06)
		end

		if style.Tier >= 3 then
			task.spawn(function()
				while running and rarityTitle.Parent do
					task.wait(2.4)
					if running and rarityTitle.Parent then RarityReveal.Sweep(word, nil, 0.6) end
				end
			end)
		end
	end)
	return v
end

local font = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
local font2 = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
local color2 = Color3.fromRGB(10, 12, 30)

function RarityReveal.Schedule(limit: number, duration: number?)
	limit = math.max(1, math.floor(limit + 0.5))
	local result = {}
	if limit == 1 then
		table.insert(result, { at = 0, v = 1, kind = "final", fast = false })
		return result
	end
	local v = math.log10(limit)
	local v2 = duration or math.clamp(v * 0.42 + 1, 1.1, 2.8)
	local at = math.max(v2, 0.35)
	table.insert(result, { at = 0, v = 1, kind = "tick", fast = false })
	if limit <= 12 then
		local list = {}
		local sum = 0
		for i = 2, limit do
			local ratio = (i - 2) / math.max(1, limit - 2)
			local v3 = if i == limit then 1.35 else 1.5 - ratio * 0.9
			list[i] = v3
			sum += v3
		end
		local at2 = 0
		for i = 2, limit do
			at2 += at * list[i] / sum
			table.insert(result, {
				at = at2,
				v = i,
				kind = i == limit and "final" or "tick",
				fast = at * list[i] / sum < 0.09,
			})
		end
		return result
	end
	local random = Random.new(limit % 2147483647)
	local at2 = math.min(0.13 * at, 0.3)
	local clamped = math.min(0.1 * at, 0.24)
	local at3 = at2 + clamped
	table.insert(result, { at = at2, v = 2, kind = "tick", fast = false })
	table.insert(result, { at = at3, v = 3, kind = "tick", fast = false })
	local difference = at - at3 - math.clamp(0.09 * at, 0.08, 0.2)

	local clamped2 = math.clamp(math.floor(v * 5 + 7), 8, 38)

	local function lastInterval(clamped: number)
		local v = (75 / 255) ^ (1 / math.max(1, clamped - 1))
		local sum = 0
		for i = 0, clamped - 1 do
			sum += v ^ i
		end
		return difference * v ^ (clamped - 1) / sum, v, sum
	end
	while clamped2 > 3 and lastInterval(clamped2) < 0.036 do
		clamped2 -= 1
	end
	local _, v3, sum = lastInterval(clamped2)
	local at4 = at3
	local minValue = 3
	local v4 = limit * 0.985
	for i = 1, clamped2 do
		at4 += difference * v3 ^ (i - 1) / sum
		local v5 = (v4 / 3) ^ (i / clamped2) ^ 0.92 * 3
		if i < clamped2 then v5 *= 1 + random:NextNumber(-0.035, 0.035) end
		v5 = math.floor(v5 + 0.5)
		if v5 <= minValue then v5 = minValue + 1 end
		if v5 >= limit then
			break
		end
		minValue = v5
		table.insert(result, { at = at4, v = v5, kind = "tick", fast = true })
	end
	table.insert(result, { at = at, v = limit, kind = "final", fast = false })
	return result
end

function RarityReveal.Odds(parent, value: number?, p: string?, options)
	options = options or {}
	local v = { done = false }
	if type(value) ~= "number" or value ~= value or value < 10 or value == math.huge then
		v.done = true
		function v.Destroy() end
		function v.Finish() end
		function v.FadeOut() end
		return v
	end
	local limit = NumberFormat.OddsValue(value)
	local style = RarityReveal.Style(p)
	local entry = byTier[style.Tier]
	local scale = options.scale or 1
	local textSize = (options.size or 50) * scale
	local oddsCounter = Instance.new("Frame")
	oddsCounter.Name = "OddsCounter"
	oddsCounter.AnchorPoint = options.anchor or Vector2.new(0.5, 0.5)
	oddsCounter.Position = options.position or UDim2.fromScale(0.5, 0.2)
	oddsCounter.Size = UDim2.fromOffset(textSize * 14, textSize * 1.3)
	oddsCounter.BackgroundTransparency = 1
	oddsCounter.Rotation = options.rotation or 0
	oddsCounter.ZIndex = options.zIndex or 1
	oddsCounter.Visible = false
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = oddsCounter

	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.52)
	frame.Size = UDim2.new(0.55, 0, 0.9, 0)
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = if style.Secret then white else style.Color
	frame.BackgroundTransparency = 1
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.45),
		NumberSequenceKeypoint.new(0.7, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	})
	uiGradient.Parent = frame
	frame.Parent = oddsCounter

	local function mk(name: string, textColor: Color3, zIndex: number, flag: boolean)
		local textLabel = Instance.new("TextLabel")
		textLabel.Name = name
		textLabel.BackgroundTransparency = 1
		textLabel.FontFace = font
		textLabel.TextSize = textSize
		textLabel.TextColor3 = textColor
		textLabel.Size = UDim2.fromScale(1, 1)
		textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		textLabel.Position = UDim2.fromScale(0.5, 0.5)
		textLabel.ZIndex = zIndex
		textLabel.Text = "1 IN 1"
		if flag then
			local uiStroke = Instance.new("UIStroke")
			uiStroke.Thickness = math.max(2, textSize * 0.055)
			uiStroke.Color = color2
			uiStroke.LineJoinMode = Enum.LineJoinMode.Round
			uiStroke.Parent = textLabel
		end
		return textLabel
	end
	local number = Instance.new("Frame")
	number.Name = "Number"
	number.BackgroundTransparency = 1
	number.AnchorPoint = Vector2.new(0.5, 0.5)
	number.Position = UDim2.fromScale(0.5, 0.5)
	number.Size = UDim2.fromScale(1, 1)
	number.ZIndex = 2
	number.Parent = oddsCounter
	local uiScale2 = Instance.new("UIScale")
	uiScale2.Parent = number
	local textLabel = mk("Shadow", color2, 2)
	textLabel.Position = UDim2.new(0.5, textSize * 0.045, 0.5, textSize * 0.085)
	textLabel.TextTransparency = 0.35
	textLabel.Parent = number
	local textLabel2 = mk("Value", white, 3, true)
	textLabel2.Parent = number
	local instance
	if options.caption and options.caption ~= "" then
		local caption = Instance.new("TextLabel")
		caption.Name = "Caption"
		caption.BackgroundTransparency = 1
		caption.FontFace = font2
		caption.TextSize = math.max(11, textSize * 0.3)
		caption.TextColor3 = Color3.fromRGB(235, 238, 250)
		caption.Text = options.caption
		caption.AnchorPoint = Vector2.new(0.5, 0)
		caption.Position = UDim2.new(0.5, 0, 1, -textSize * 0.12)
		caption.Size = UDim2.new(1, 0, 0, textSize * 0.36)
		caption.ZIndex = 3
		caption.TextTransparency = 1
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Thickness = math.max(1.5, textSize * 0.035)
		uiStroke.Color = color2
		uiStroke.Transparency = 1
		uiStroke.Parent = caption
		caption.Parent = oddsCounter
		instance = caption
	end
	oddsCounter.Parent = parent

	local oddsFull = NumberFormat.OddsFull(limit, "1 IN ")
	local v2 = #oddsFull * textSize * 0.64
	local v3 = if oddsCounter.AbsoluteSize.X > 0 then oddsCounter.AbsoluteSize.X / (textSize * 14) else scale
	local currentCamera = Workspace.CurrentCamera
	local x = if currentCamera then currentCamera.ViewportSize.X else 1000
	local clamped = math.clamp(x * 0.92 / math.max(1, v2 * v3), 0.55, 1)
	if clamped < 1 then
		textLabel2.TextSize = textSize * clamped
		textLabel.TextSize = textSize * clamped
	end
	if v2 * clamped > textSize * 14 then
		oddsCounter.Size = UDim2.fromOffset(v2 * clamped * 1.04, textSize * 1.3)
	end

	local function setText(p: number, flag: boolean)
		local text = if flag then NumberFormat.OddsFull(value, "1 IN ") else "1 IN " .. commas(p)
		textLabel2.Text = text
		textLabel.Text = text
	end
	local function showCaption()
		if not instance then return end
		tween(instance, 0.3, { TextTransparency = 0.05 })
		local uiStroke = instance:FindFirstChildOfClass("UIStroke")
		if uiStroke then
			tween(uiStroke, 0.3, { Transparency = 0.1 })
		end
	end

	local flag = true
	local done = false
	function v.Destroy()
		flag = false
		oddsCounter:Destroy()
	end
	function v.Finish()
		done = true
	end
	function v.FadeOut(value: number?)
		value = value or 0.22
		flag = false
		if not oddsCounter.Parent then return end
		tween(uiScale, value, { Scale = uiScale.Scale * 1.12 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		for _, descendant in ipairs(oddsCounter:GetDescendants()) do
			if descendant:IsA("TextLabel") then
				tween(descendant, value, { TextTransparency = 1 })
			elseif descendant:IsA("UIStroke") then
				tween(descendant, value, { Transparency = 1 })
			elseif descendant:IsA("Frame") and descendant.BackgroundTransparency < 1 then
				tween(descendant, value, { BackgroundTransparency = 1 })
			end
		end
		Debris:AddItem(oddsCounter, value + 0.05)
	end
	v.root = oddsCounter

	local function land(flag: boolean)
		setText(nil, true)
		uiScale2.Scale = 1.45
		tween(uiScale2, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)

		frame.BackgroundTransparency = 0.25
		frame.Size = UDim2.new(0.75, 0, 1.15, 0)
		tween(frame, 0.7, { BackgroundTransparency = 1, Size = UDim2.new(0.6, 0, 0.95, 0) })
		for i = 1, math.max(1, entry.rings) do
			task.delay((i - 1) * 0.08, function()
				if oddsCounter.Parent then
					ring(oddsCounter, if i == 1 then white else style.Color, textSize * (i * 2.5 + 8), 3 * scale, 0.55)
				end
			end)
		end
		sparks(oddsCounter, math.max(10, entry.sparks), style.Light, style.Color, textSize * 5, scale)
		task.delay(0.12, function()
			if oddsCounter.Parent then RarityReveal.Sweep(textLabel2, nil, 0.45) end
		end)
		if not flag then
			if options.finalSound ~= false then
				sfx(entry.final[1], entry.final[2] + 0.1, entry.final[3])
			end
			sfx("CineTick", 0.5, 1.9)
			RarityReveal.Impulse(entry.shake, 0.35)
		end
		showCaption()
	end

	if options.static then
		setText(nil, true)
		task.delay(options.delay or 0, function()
			if not flag or not oddsCounter.Parent then return end
			oddsCounter.Visible = true
			uiScale.Scale = 0.75
			textLabel2.TextTransparency, textLabel.TextTransparency = 1, 1
			tween(uiScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
			tween(textLabel2, 0.2, { TextTransparency = 0 })
			tween(textLabel, 0.2, { TextTransparency = 0.35 })
			showCaption()
			task.delay(0.25, function()
				if oddsCounter.Parent then RarityReveal.Sweep(textLabel2, nil, 0.5) end
			end)
			v.done = true
			if options.onDone then task.spawn(options.onDone) end
		end)
		return v
	end

	local result = RarityReveal.Schedule(limit, options.duration)
	setText(1, false)

	task.delay(options.delay or 0, function()
		if not flag or not oddsCounter.Parent then return end
		oddsCounter.Visible = true
		uiScale.Scale = 0.7
		tween(uiScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
		local startTime = os.clock()
		local lastTime = -1
		for i, item in ipairs(result) do
			if not done then
				local difference = item.at - (os.clock() - startTime)
				while difference > 0 and not done do
					task.wait(math.min(difference, 0.05))
					difference = item.at - (os.clock() - startTime)
				end
			end
			if not flag or not oddsCounter.Parent then return end
			if item.kind == "final" then
				land(done or options.silent == true)
			elseif not done then
				local ratio = i / #result
				setText(item.v, false)
				uiScale2.Scale = if item.fast then 1.07 else 1.2
				tween(uiScale2, if item.fast then 0.05 else 0.16, { Scale = 1 })

				if not options.silent and os.clock() - lastTime >= 0.028 then
					sfx("CineTick", 0.34 + 0.16 * ratio, 0.9 + 0.75 * ratio)
					lastTime = os.clock()
				end
			end
		end
		v.done = true
		if options.onDone then task.spawn(options.onDone) end
	end)
	return v
end

return RarityReveal