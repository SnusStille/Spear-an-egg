local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local MutationType = {}

local function rgb(red: number, green: number, blue: number): Color3
	return Color3.fromRGB(red, green, blue)
end

local state = {
	Big = {
		pal = { rgb(200, 255, 214), rgb(70, 225, 120), rgb(26, 168, 88), rgb(70, 225, 120) }, span = 0.5, speed = 0.18, rot = 0,
		stroke = rgb(6, 42, 22), shine = 3.2, prestige = 0.2,
	},
	Huge = {
		pal = { rgb(236, 252, 255), rgb(120, 222, 255), rgb(40, 150, 230), rgb(120, 222, 255) }, span = 0.5, speed = 0.2, rot = 0,
		stroke = rgb(6, 30, 56), shine = 3, prestige = 0.35,
	},
	Giant = {
		pal = { rgb(246, 226, 255), rgb(196, 128, 255), rgb(128, 54, 220), rgb(196, 128, 255) }, span = 0.5, speed = 0.22, rot = 0,
		stroke = rgb(32, 10, 58), shine = 2.7, prestige = 0.5,
	},
	Colossal = {
		pal = { rgb(255, 238, 160), rgb(255, 184, 64), rgb(242, 112, 26), rgb(255, 184, 64) }, span = 0.55, speed = 0.24, rot = 0,
		stroke = rgb(58, 24, 4), shine = 2.4, prestige = 0.7,
	},
	Titan = {
		pal = { rgb(255, 252, 232), rgb(255, 228, 140), rgb(236, 176, 52), rgb(196, 128, 26), rgb(255, 228, 140) }, span = 0.6, speed = 0.26,
		rot = 0,
		stroke = rgb(52, 30, 4), shine = 1.6, shineBright = true, spark = 4, sparkCol = rgb(255, 244, 200), prestige = 1,
	},
	Golden = {
		pal = { rgb(255, 246, 196), rgb(255, 208, 84), rgb(214, 148, 30), rgb(255, 222, 120), rgb(176, 112, 18) }, span = 0.7, speed = 0.22, rot = 15,
		stroke = rgb(50, 28, 2), shine = 1.9, shineBright = true, prestige = 0.5,
	},
	Chrome = {
		pal = { rgb(244, 248, 255), rgb(176, 190, 210), rgb(230, 222, 246), rgb(150, 210, 240), rgb(206, 214, 228) }, span = 0.7, speed = 0.2,
		rot = 15,
		stroke = rgb(22, 28, 40), shine = 2, shineBright = true, prestige = 0.6,
	},
	Void = {
		pal = { rgb(78, 26, 150), rgb(150, 70, 255), rgb(218, 170, 255), rgb(150, 70, 255), rgb(60, 16, 120) }, span = 0.6, speed = 0.3, rot = 0,
		stroke = rgb(14, 4, 30), shine = 2.6, prestige = 0.7,
	},
	Rainbow = {
		pal = {
			rgb(255, 96, 96),
			rgb(255, 170, 70),
			rgb(255, 232, 90),
			rgb(110, 232, 120),
			rgb(80, 200, 255),
			rgb(140, 120, 255),
			rgb(232, 110, 230),
		},
		span = 0.85, speed = 0.22, rot = 0,
		stroke = rgb(22, 14, 34), shine = 2.2, spark = 3, sparkCol = rgb(255, 255, 255), prestige = 0.85,
	},
	Astral = {
		pal = { rgb(40, 60, 200), rgb(130, 70, 240), rgb(230, 90, 220), rgb(80, 210, 255), rgb(70, 50, 190) }, span = 0.75, speed = 0.2, rot = 0,
		stroke = rgb(10, 8, 34), shine = 2, spark = 5, sparkCol = rgb(235, 240, 255), prestige = 1,
	},
	Odds = {
		pal = { rgb(255, 255, 255), rgb(255, 240, 200), rgb(255, 255, 255), rgb(236, 232, 255) }, span = 0.6, speed = 0.15, rot = 0,
		stroke = rgb(18, 14, 30),
		shine = 2.4,
		shineBright = true,
		prestige = 0.6,
	},
}

state.Universe = state.Astral

state.Luck = {
	pal = { rgb(226, 255, 200), rgb(130, 255, 96), rgb(56, 196, 66), rgb(130, 255, 96) }, span = 0.55, speed = 0.2, rot = 0,
	stroke = rgb(8, 40, 10),
	shine = 2.8,
	prestige = 0.4,
}

function MutationType.Style(key: string?)
	return key and state[key] or nil
end

local function sample(pal, p: number)
	local len = #pal
	p = p % 1 * len
	local rounded = math.floor(p)
	local alpha = p - rounded
	alpha = alpha * alpha * (3 - alpha * 2)
	return pal[rounded + 1]:Lerp(pal[(rounded + 1) % len + 1], alpha)
end
MutationType.Sample = sample

local function flowSeq(st, p: number): ColorSequence
	local colorSequenceKeypoints = table.create(9)
	for i = 0, 8 do
		local time = i / 8
		colorSequenceKeypoints[i + 1] = ColorSequenceKeypoint.new(time, sample(st.pal, p + time * st.span))
	end
	return ColorSequence.new(colorSequenceKeypoints)
end
MutationType.FlowSeq = flowSeq

local states = {}
local connection

local function step()
	local now = os.clock()
	for i = #states, 1, -1 do
		local state = states[i]
		if not state.label.Parent then
			table.remove(states, i)
		else
			local elapsed = now - state.t0
			local st = state.st
			state.grad.Color = flowSeq(st, state.seed + elapsed * st.speed)
			if state.shineG and state.shine then
				if state.shine.Text ~= state.label.Text then state.shine.Text = state.label.Text end
				if state.shine.TextSize ~= state.label.TextSize then
					state.shine.TextSize = state.label.TextSize
				end
				local shine = st.shine
				local v = (elapsed + state.seed * shine) % shine / 0.55
				state.shineG.Offset = Vector2.new(if v <= 1 then -1.2 + 2.4 * v else 2, 0)
			end
			for j, spark in ipairs(state.sparks) do
				local remainder = (elapsed * (j * 0.11 + 0.55) + j * 0.37 + state.seed) % 1
				local sin = math.sin(remainder * math.pi)
				sin *= sin
				spark.ImageTransparency = 1 - sin * 0.9
				spark.Rotation = remainder * 90
				local sz = spark:GetAttribute("sz")
				spark.Size = UDim2.fromOffset(sz * (sin * 0.7 + 0.5), sz * (sin * 0.7 + 0.5))
				if remainder < 0.02 then
					spark.Position = UDim2.fromScale(0.12 + math.random() * 0.76, 0.15 + math.random() * 0.6)
				end
			end
		end
	end
	if #states == 0 and connection then
		connection:Disconnect()
		connection = nil
	end
end

function MutationType.Apply(label, key: string, options)
	options = options or {}
	local style = options.style or state[key]
	if not style or not label then return nil end
	label.TextColor3 = Color3.new(1, 1, 1)
	for _, uiGradient in ipairs(label:GetChildren()) do
		if uiGradient:IsA("UIGradient") or uiGradient.Name == "FlowShine" or uiGradient.Name == "Twinkle" then
			uiGradient:Destroy()
		end
	end
	for i = #states, 1, -1 do
		if states[i].label == label then table.remove(states, i) end
	end
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = style.rot or 0
	uiGradient.Parent = label
	local uiStroke = label:FindFirstChildOfClass("UIStroke")
	if not uiStroke then
		uiStroke = Instance.new("UIStroke")
		uiStroke.Parent = label
	end
	uiStroke.Color = style.stroke
	uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	uiStroke.Thickness = options.stroke or math.clamp(label.TextSize * 0.055, 1.6, 4)
	local state2 = {
		label = label,
		st = style,
		grad = uiGradient,
		sparks = {},
		t0 = os.clock(),
		seed = options.seed or math.random(),
	}
	if style.shine and not options.noShine then
		local flowShine = Instance.new("TextLabel")
		flowShine.Name = "FlowShine"
		flowShine.BackgroundTransparency = 1
		flowShine.FontFace = label.FontFace
		flowShine.TextSize = label.TextSize
		flowShine.TextScaled = label.TextScaled
		flowShine.Text = label.Text
		flowShine.TextColor3 = Color3.new(1, 1, 1)
		flowShine.Size = UDim2.fromScale(1, 1)
		flowShine.ZIndex = label.ZIndex + 1
		flowShine.TextXAlignment = label.TextXAlignment
		flowShine.TextYAlignment = label.TextYAlignment
		local value = if style.shineBright then 0.1 else 0.35
		local uiGradient2 = Instance.new("UIGradient")
		uiGradient2.Rotation = 20
		uiGradient2.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, value),
			NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1),
		})
		uiGradient2.Offset = Vector2.new(2, 0)
		uiGradient2.Parent = flowShine
		flowShine.Parent = label
		state2.shine = flowShine
		state2.shineG = uiGradient2
	end
	if style.spark and not options.noSpark then
		for _ = 1, style.spark do
			local twinkle = Instance.new("ImageLabel")
			twinkle.Name = "Twinkle"
			twinkle.BackgroundTransparency = 1
			twinkle.Image = "rbxasset://textures/particles/sparkles_main.dds"
			twinkle.ImageColor3 = style.sparkCol or Color3.new(1, 1, 1)
			twinkle.ImageTransparency = 1
			twinkle.AnchorPoint = Vector2.new(0.5, 0.5)
			twinkle.Position = UDim2.fromScale(0.12 + math.random() * 0.76, 0.15 + math.random() * 0.6)
			local sz = math.floor(label.TextSize * 0.55)
			twinkle:SetAttribute("sz", sz)
			twinkle.Size = UDim2.fromOffset(sz, sz)
			twinkle.ZIndex = label.ZIndex + 2
			twinkle.Parent = label
			table.insert(state2.sparks, twinkle)
		end
	end
	table.insert(states, state2)
	connection = connection or RunService.RenderStepped:Connect(step)
	step()
	return state2
end

function MutationType.Burst(parent, key: string?, p: number?)
	local v = key and state[key] or state.Odds
	if not parent or not parent.Parent then return end
	local count = p or math.floor(6 + 10 * (v.prestige or 0.5))
	for i = 1, count do
		local mote = Instance.new("ImageLabel")
		mote.Name = "Mote"
		mote.BackgroundTransparency = 1
		mote.Image = "rbxasset://textures/particles/sparkles_main.dds"
		mote.ImageColor3 = sample(v.pal, i / count)
		mote.AnchorPoint = Vector2.new(0.5, 0.5)
		local xScale = 0.1 + math.random() * 0.8
		local yScale = 0.3 + math.random() * 0.4
		mote.Position = UDim2.fromScale(xScale, yScale)
		local rounded = math.floor(parent.TextSize * (0.25 + math.random() * 0.25))
		mote.Size = UDim2.fromOffset(rounded, rounded)
		mote.ImageTransparency = 0.15
		mote.ZIndex = parent.ZIndex + 2
		mote.Parent = parent
		local duration = 0.8 + math.random() * 0.6
		TweenService:Create(mote, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(xScale + (math.random() - 0.5) * 0.35, yScale - 0.5 - math.random() * 0.6), ImageTransparency = 1,
			Rotation = math.random(-90, 90), Size = UDim2.fromOffset(rounded * 0.4, rounded * 0.4),
		}):Play()
		task.delay(duration + 0.05, function() mote:Destroy() end)
	end
end

return MutationType