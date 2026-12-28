local AssetService = game:GetService("AssetService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local MutationVignette = {}

local fromRGB = Color3.fromRGB
local function seq(colors): ColorSequence
	local colorSequenceKeypoints = {}
	for i, color in ipairs(colors) do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new((i - 1) / (#colors - 1), color))
	end
	return ColorSequence.new(colorSequenceKeypoints)
end

MutationVignette.Looks = {
	Rainbow = {
		base = {
			fromRGB(255, 70, 90),
			fromRGB(255, 170, 60),
			fromRGB(255, 236, 90),
			fromRGB(80, 230, 120),
			fromRGB(70, 170, 255),
			fromRGB(170, 90, 255),
			fromRGB(255, 70, 90),
		},
		detail = { fromRGB(255, 255, 255), fromRGB(255, 210, 250), fromRGB(210, 240, 255), fromRGB(255, 255, 255) },
		baseA = 0.58,
		detailA = 0.22,
		spin = 14,
		drift = -6,
		flow = 0.05,
	},
	Astral = {
		base = {
			fromRGB(30, 40, 150),
			fromRGB(110, 50, 210),
			fromRGB(40, 170, 230),
			fromRGB(70, 30, 170),
			fromRGB(30, 40, 150),
		},
		detail = { fromRGB(90, 60, 220), fromRGB(200, 110, 255), fromRGB(60, 210, 255), fromRGB(90, 60, 220) },
		baseA = 0.6,
		detailA = 0.5,
		spin = 5,
		drift = -3,
		flow = 0.02,
		stars = 16,
	},
	Void = {
		base = { fromRGB(26, 4, 48), fromRGB(58, 12, 104), fromRGB(16, 2, 30), fromRGB(48, 10, 90), fromRGB(26, 4, 48) },
		detail = { fromRGB(96, 34, 180), fromRGB(18, 3, 34), fromRGB(118, 52, 210), fromRGB(96, 34, 180) },
		baseA = 0.74,
		detailA = 0.42,
		spin = 4,
		drift = -5,
		flow = 0.025,
		dark = true,
	},
	Golden = {
		base = {
			fromRGB(255, 196, 96),
			fromRGB(232, 158, 56),
			fromRGB(255, 222, 150),
			fromRGB(220, 148, 48),
			fromRGB(255, 196, 96),
		},
		detail = { fromRGB(255, 236, 180), fromRGB(240, 186, 90), fromRGB(255, 236, 180) }, baseA = 0.52, detailA = 0.26, spin = 3, drift = 0,
		flow = 0.02,
		shimmer = fromRGB(255, 248, 220),
	},
	Chrome = {
		base = {
			fromRGB(176, 198, 232),
			fromRGB(134, 204, 255),
			fromRGB(236, 232, 250),
			fromRGB(184, 166, 244),
			fromRGB(140, 228, 238),
			fromRGB(176, 198, 232),
		},
		detail = { fromRGB(255, 255, 255), fromRGB(190, 230, 255), fromRGB(240, 225, 255), fromRGB(255, 255, 255) }, baseA = 0.5, detailA = 0.28,
		spin = 6, drift = -4, flow = 0.03,
		shimmer = fromRGB(255, 255, 255),
	},
}
MutationVignette.Looks.Universe = MutationVignette.Looks.Astral

local dict = {}

local function hash(a: number, b: number): number
	local v = math.sin(a * 127.1 + b * 311.7) * 43758.5453
	return v - math.floor(v)
end
local function vnoise(a: number, b: number)
	local rounded = math.floor(a)
	local rounded2 = math.floor(b)
	local difference, difference2 = a - rounded, b - rounded2
	local product = difference * difference * (3 - difference * 2)
	local product2 = difference2 * difference2 * (3 - difference2 * 2)
	local result = hash(rounded, rounded2)
	local result2 = hash(rounded + 1, rounded2)
	local result3 = hash(rounded, rounded2 + 1)
	local result4 = hash(rounded + 1, rounded2 + 1)
	return result
		+ (result2 - result) * product
		+ (result3 + (result4 - result3) * product - (result + (result2 - result) * product)) * product2
end
local function fbm(a: number, b: number)
	local sum, v, v2 = 0, 0.5, 1
	for _ = 1, 4 do
		sum += v * vnoise(a * v2, b * v2)
		v2 *= 2.03
		v *= 0.5
	end
	return sum
end

local function edge(p: number, p2: number, p3: number): number
	local v = math.min(p, 1 - p) * (16 / 9)
	local min = math.min(p2, 1 - p2)
	local difference = math.min(v, min) - math.max(0, p3 - math.max(v, min)) * 0.25 * 0.3
	local remaining = math.clamp(1 - difference / p3, 0, 1)
	return remaining * remaining * (3 - remaining * 2)
end

MutationVignette.BUILD_BUDGET = 0.003
local set = {}
local function build(key: string)
	if dict[key] ~= nil or set[key] then return end
	set[key] = true
	local success, result = pcall(function()
		return AssetService:CreateEditableImage({ Size = Vector2.new(256, 144) })
	end)
	if not success or not result then
		dict[key] = false
		set[key] = nil
		return
	end
	local buf = buffer.create(147456)
	local offset = 0
	local lastTime = os.clock()
	for i = 0, 143 do
		if os.clock() - lastTime > MutationVignette.BUILD_BUDGET then
			task.wait()
			lastTime = os.clock()
		end
		local v = (i + 0.5) / 144
		for j = 0, 255 do
			local v2 = (j + 0.5) / 256
			local value

			if key == "glow" then
				value = edge(v2, v, 0.27) ^ 1.8
			else
				local edge2 = edge(v2, v, 0.34)
				local sum = fbm(v2 * 6, v * 3.4)
				local sum2 = fbm(v2 * 13 + 4.1, v * 7.3 + 1.7)
				value = edge2 * math.clamp((sum * 0.75 + sum2 * 0.45 - 0.42) * 2.4, 0, 1)
			end
			local value2 = math.floor(math.clamp(value, 0, 1) * 255 + 0.5)
			buffer.writeu8(buf, offset, 255)
			buffer.writeu8(buf, offset + 1, 255)
			buffer.writeu8(buf, offset + 2, 255)
			buffer.writeu8(buf, offset + 3, value2)
			offset += 4
		end
	end
	result:WritePixelsBuffer(Vector2.zero, Vector2.new(256, 144), buf)
	dict[key] = result
	set[key] = nil
end

local function make(key: string)
	local entry = dict[key]
	if entry ~= nil then return entry or nil end
	if not set[key] then task.spawn(build, key) end
	return nil
end

function MutationVignette.Prewarm()
	task.spawn(function()
		build("glow")
		build("wisps")
	end)
end

function MutationVignette.Has(key: string?): boolean
	return key ~= nil and MutationVignette.Looks[key] ~= nil
end

function MutationVignette.Attach(parent, key: string?, options)
	local look = key and MutationVignette.Looks[key]
	if not look or not parent then return nil end
	options = options or {}
	make("glow")
	make("wisps")
	if dict.glow == false then return nil end
	local mutationVignette = Instance.new("Frame")
	mutationVignette.Name = "MutationVignette"
	mutationVignette.BackgroundTransparency = 1
	mutationVignette.Size = UDim2.fromScale(1, 1)
	mutationVignette.ZIndex = options.zIndex or 0
	mutationVignette.Active = false
	local list = {}
	local function layer(name: string, p, list2, p2: number, zIndex: number)
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Name = name
		imageLabel.BackgroundTransparency = 1
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		imageLabel.Position = UDim2.fromScale(0.5, 0.5)
		imageLabel.Size = UDim2.fromScale(1, 1)
		imageLabel.ImageContent = Content.fromObject(p)
		imageLabel.ImageTransparency = 1
		imageLabel.ZIndex = zIndex
		imageLabel.Parent = mutationVignette
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Color = seq(list2)
		uiGradient.Parent = imageLabel
		table.insert(list, { im = imageLabel, g = uiGradient, a = p2 })
		return imageLabel, uiGradient
	end
	local guiObject, v, guiObject2, v2, guiObject3, v3
	local lastTime = 0
	local lastTime2 = 0

	local function addLayers()
		if not guiObject then
			local glow = dict.glow
			if glow then
				lastTime = os.clock()
				guiObject, v = layer("Glow", glow, look.base, look.baseA, 1)

				if look.shimmer then
					guiObject3, v3 = layer("Shimmer", glow, { look.shimmer, look.shimmer }, 0.4, 3)
					v3.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1),
						NumberSequenceKeypoint.new(0.5, 0.15), NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1),
					})
				end
			end
		end
		if not guiObject2 then
			local wisps = dict.wisps
			if wisps then
				lastTime2 = os.clock()
				guiObject2, v2 = layer("Wisps", wisps, look.detail, look.detailA, 2)
			end
		end
	end

	addLayers()

	local list2 = {}
	if look.stars then
		local random = Random.new(91)
		for i = 1, look.stars do
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.BackgroundTransparency = 1
			imageLabel.Image = "rbxassetid://128433187154364"
			imageLabel.ImageColor3 = if i % 3 == 0 then fromRGB(170, 230, 255) else fromRGB(255, 255, 255)
			imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
			local integer = random:NextInteger(1, 4)
			local number = random:NextNumber(0.04, 0.96)
			local number2 = random:NextNumber(0.015, 0.085)
			local xScale, yScale

			if integer == 1 then
				xScale = number
				yScale = number2
			elseif integer == 2 then
				xScale = number
				yScale = 1 - number2
			elseif integer == 3 then
				xScale = number2 * 0.6
				yScale = number
			else
				xScale = 1 - number2 * 0.6
				yScale = number
			end
			imageLabel.Position = UDim2.fromScale(xScale, yScale)
			local randomInteger = random:NextInteger(7, 15)
			imageLabel.Size = UDim2.fromOffset(randomInteger, randomInteger)
			imageLabel.ImageTransparency = 1
			imageLabel.ZIndex = 4
			imageLabel.Parent = mutationVignette
			table.insert(list2, {
				im = imageLabel,
				ph = random:NextNumber(0, 2 * math.pi),
				sp = random:NextNumber(0.6, 1.4),
			})
		end
	end
	mutationVignette.Parent = parent

	local endTime = os.clock() + (options.delay or 0)
	local flag = true
	local startTime
	local renderSteppedConnection
	local v4 = {}
	function v4.Destroy()
		if not flag then return end
		flag = false
		if renderSteppedConnection then renderSteppedConnection:Disconnect() end
		mutationVignette:Destroy()
	end

	function v4.FadeOut(value: number?)
		if not flag or startTime then return end
		startTime = os.clock()
		local fd = value or 0.35
		task.delay(fd + 0.05, v4.Destroy)
		v4._fd = fd
	end
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if not flag then return end
		if not mutationVignette.Parent then
			v4.Destroy()
			return
		end
		if not guiObject or not guiObject2 then addLayers() end
		local now = os.clock()
		local elapsed = now - endTime
		if elapsed < 0 then return end
		local fadeIn = options.fadeIn or 0.7
		local function fadeFrom(lastTime: number)
			local v = math.clamp((now - math.max(endTime, lastTime)) / fadeIn, 0, 1)
			v = v * v * (3 - v * 2)
			if startTime then v *= 1 - math.clamp((now - startTime) / (v4._fd or 0.35), 0, 1) end
			return v
		end
		local result = fadeFrom(lastTime)
		local v5 = math.sin(elapsed * 0.9) * 0.08 + 0.92
		if guiObject and v then
			v.Rotation = elapsed * look.spin % 360
			v.Offset = Vector2.new(math.sin(elapsed * 0.21) * look.flow * 2, math.cos(elapsed * 0.17) * look.flow * 2)
			guiObject.ImageTransparency = 1 - look.baseA * result * v5
		end
		if guiObject2 and v2 then
			local result2 = fadeFrom(lastTime2)
			v2.Rotation = (200 + elapsed * look.drift) % 360

			guiObject2.Position = UDim2.new(0.5, math.sin(elapsed * 0.23) * 6, 0.5, math.cos(elapsed * 0.19) * 4)
			guiObject2.Size = UDim2.new(1, math.sin(elapsed * 0.31) * 6 + 12, 1, math.cos(elapsed * 0.27) * 4 + 8)
			guiObject2.ImageTransparency = 1 - look.detailA * result2 * (math.sin(elapsed * 0.6 + 1) * 0.15 + 0.85)
		end
		if guiObject3 and v3 then
			local remainder = elapsed / 4.5 % 1
			v3.Rotation = (35 + remainder * 360) % 360
			v3.Offset = Vector2.new(0, 0)
			guiObject3.ImageTransparency = 1 - result * 0.4
		end
		for _, item in ipairs(list2) do
			local v6 = math.sin(elapsed * 1.6 * item.sp + item.ph) * 0.5 + 0.5
			item.im.ImageTransparency = 1 - result * (v6 * 0.75 * v6 + 0.15)
			item.im.Rotation = elapsed * 12 * item.sp % 360
		end
	end)
	mutationVignette.Destroying:Connect(function()
		if flag then
			flag = false
			if renderSteppedConnection then renderSteppedConnection:Disconnect() end
		end
	end)
	return v4
end

task.delay(6, MutationVignette.Prewarm)
return MutationVignette