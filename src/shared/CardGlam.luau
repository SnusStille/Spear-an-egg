local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ShopFxAssets = require(script.Parent:WaitForChild("ShopFxAssets"))
local newVector2 = Vector2.new
local fromRGB = Color3.fromRGB
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(18, 18, 22)

local FredokaOne = Enum.Font.FredokaOne
local CardGlam = {}
CardGlam.__index = CardGlam
local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end
local function calm()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end
local function ns(...): NumberSequence
	local args = { ... }
	local numberSequenceKeypoints = {}
	for i = 1, #args, 2 do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(args[i], args[i + 1]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function cs3(color, color2, color3): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, color),
		ColorSequenceKeypoint.new(0.5, color2),
		ColorSequenceKeypoint.new(1, color3),
	})
end
local function smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end

local class = {}
class.__index = class
function CardGlam.Spring(x, goal, value: number?, z)
	return setmetatable({ x = x, v = 0, goal = goal, f = value or 16, z = z or 0.55 }, class)
end
function class:step(dt)
	local x, f, z = self.x - self.goal, self.f, self.z
	local product = f * math.sqrt(1 - z * z)
	local v = math.exp(-z * f * dt)
	local cos = math.cos(product * dt)
	local sin = math.sin(product * dt)
	local ratio = (self.v + z * f * x) / product
	self.v = v * ((ratio * product - z * f * x) * cos - (x * product + z * f * ratio) * sin)
	self.x = self.goal + v * (x * cos + ratio * sin)
	return self.x
end
function class:still(): boolean
	return math.abs(self.x - self.goal) < 0.0015 and math.abs(self.v) < 0.01
end

function CardGlam.New(root, callback)
	local self = setmetatable({ t = 0, jobs = {}, calm = calm(), root = root }, CardGlam)
	self.con = RunService.RenderStepped:Connect(function(dt)
		if callback and not callback() then return end
		dt = math.min(dt, 0.1)
		self.t += dt
		for i = #self.jobs, 1, -1 do
			local success, result = pcall(self.jobs[i], dt, self.t)
			if not success or result == false then table.remove(self.jobs, i) end
		end
	end)
	root.Destroying:Connect(function()
		self.con:Disconnect()
		table.clear(self.jobs)
	end)
	return self
end
function CardGlam:add(job)
	table.insert(self.jobs, job)
	return job
end

function CardGlam:Sheen(frame, offset, options)
	options = options or {}
	local frame2 = new("Frame", {
		Name = "Glide",
		BackgroundColor3 = options.color or white,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = options.z or 6,
		Active = false,
	}, frame)
	if offset and offset > 0 then
		new("UICorner", { CornerRadius = UDim.new(0, offset) }, frame2)
	end
	local alpha = options.alpha or 0.72
	local uiGradient = new("UIGradient", {
		Rotation = options.rot or 22,
		Offset = newVector2(-1.2, 0),
		Transparency = ns(
			0,
			1,
			0.36,
			1,
			0.45,
			1 - (1 - alpha) * 0.35,
			0.5,
			alpha,
			0.53,
			1 - (1 - alpha) * 0.6,
			0.57,
			1 - (1 - alpha) * 0.75,
			0.61,
			1,
			1,
			1
		),
	}, frame2)
	if self.calm then
		frame2.Visible = false
		return frame2
	end
	local every, dur, sum = options.every or 3.4, options.dur or 1.15, self.t + (options.delay or 0.6)
	local when = options.when
	self:add(function(_, p)
		if not frame2.Parent then return false end
		local ratio = (p - sum) % every / dur
		local visible = p >= sum and ratio <= 1 and (when == nil or when())
		if frame2.Visible ~= visible then frame2.Visible = visible end
		if visible then uiGradient.Offset = newVector2(-1.15 + 2.3 * (1 - (1 - ratio) ^ 1.7), 0) end
	end)
	return frame2
end

function CardGlam:Rim(parent, r, thickness, a, b, zIndex)
	local frame = new("Frame", {
		Name = "Rim",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(thickness, thickness),
		Size = UDim2.new(1, -2 * thickness, 1, -2 * thickness),
		ZIndex = zIndex or 7,
		Active = false,
	}, parent)
	new("UICorner", { CornerRadius = UDim.new(0, math.max(2, r - thickness)) }, frame)
	local stroke = new(
		"UIStroke",
		{ Color = white, Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		frame
	)
	local uiGradient = new("UIGradient", {}, stroke)
	local v = { stroke = stroke }
	function v.color(color, color2)
		uiGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color2),
			ColorSequenceKeypoint.new(0.18, color:Lerp(white, 0.55)),
			ColorSequenceKeypoint.new(0.36, color2),
			ColorSequenceKeypoint.new(0.62, color2),
			ColorSequenceKeypoint.new(0.8, color),
			ColorSequenceKeypoint.new(1, color2),
		})
	end
	v.color(a, b)
	if self.calm then
		uiGradient.Rotation = 40
	else
		self:add(function(_, p)
			if not frame.Parent then return false end
			uiGradient.Rotation = p * 78 % 360
		end)
	end
	return v
end

function CardGlam:Plate(guiObject, options)
	local r = options.r or 16
	local z = options.z or guiObject.ZIndex
	local group = new("CanvasGroup", {
		Name = "Plate",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = z,
		GroupTransparency = options.fade or 0,
		Active = false,
	}, guiObject)
	new("UICorner", { CornerRadius = UDim.new(0, r) }, group)
	local frame = new("Frame", {
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ClipsDescendants = true,
		ZIndex = 1,
	}, group)
	local uiGradient = new("UIGradient", { Rotation = 90 }, frame)
	local v = { options.top, options.mid, options.bot }
	uiGradient.Color = cs3(v[1], v[2], v[3])
	local list = {}
	for i, imageColor in ipairs(options.blobs) do
		list[i] = {
			c = imageColor,
			img = new("ImageLabel", {
				BackgroundTransparency = 1,
				Image = ShopFxAssets.Glow,
				ImageColor3 = imageColor,
				ImageTransparency = options.blobAlpha or 0.42,
				AnchorPoint = newVector2(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.95, 1.5),
				ZIndex = 2,
			}, frame),
		}
	end
	local imageLabel = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = "rbxassetid://91886208165707",
		ImageTransparency = options.studs or 0.9,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(26, 26),
		Position = UDim2.fromOffset(-26, -26),
		Size = UDim2.new(1, 26, 1, 26),
		ZIndex = 3,
	}, frame)
	new("UIGradient", { Rotation = 90, Transparency = ns(0, 0.9, 0.25, 1, 1, 1) }, new("Frame", {
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 4,
	}, frame))
	local list2 = {}
	local random = Random.new()
	for i = 1, if self.calm then 0 else options.motes or 14 do
		local px = random:NextNumber(9, 22)
		list2[i] = {
			x = random:NextNumber(),
			p = random:NextNumber(),
			v = random:NextNumber(0.05, 0.13),
			w = random:NextNumber(0.6, 1.5),
			s = random:NextNumber() * (2 * math.pi),
			px = px,
			img = new("ImageLabel", {
				BackgroundTransparency = 1,
				Image = ShopFxAssets.Sparkle,
				ImageColor3 = white,
				AnchorPoint = newVector2(0.5, 0.5),
				Size = UDim2.fromOffset(px, px),
				ZIndex = 5,
			}, frame),
		}
	end
	if options.glide then
		self:Sheen(frame, 0, {
			every = options.every or 4.6,
			dur = 1.5,
			delay = options.delay or 0.75,
			alpha = 0.8,
			z = 6,
		})
	end
	local v2 = v
	local v3 = v
	local v4 = 1
	local v5 = 0.3
	local function paint(x)
		for i, item in ipairs(list) do
			local angle = x * (0.34 + 0.09 * i) + i * 2.1
			item.img.Position = UDim2.fromScale(math.cos(angle) * 0.46 + 0.5, math.sin(angle * 1.37 + i) * 0.42 + 0.5)
		end
	end
	paint(self.t)
	if not self.calm then
		self:add(function(p, p2)
			if not group.Parent then return false end
			paint(p2)
			local remainder = p2 * 9 % 26
			imageLabel.Position = UDim2.fromOffset(remainder - 26, remainder - 26)
			for _, item in ipairs(list2) do
				item.p += item.v * p
				if item.p > 1.08 then
					item.p = -0.08
					item.x = random:NextNumber()
				end
				item.img.Position = UDim2.fromScale(item.x + math.sin(p2 * item.w + item.s) * 0.018, 1 - item.p)
				local v6 = math.sin(p2 * item.w * 2.6 + item.s) * 0.5 + 0.5
				item.img.ImageTransparency = 1 - math.sin(math.pi * math.clamp(item.p, 0, 1)) * (v6 * 0.62 + 0.18)
				item.img.Rotation = p2 * 26 * item.w
			end
			if v4 < 1 then
				v4 = math.min(1, v4 + p / v5)
				local alpha = smooth(v4)
				v = { v2[1]:Lerp(v3[1], alpha), v2[2]:Lerp(v3[2], alpha), v2[3]:Lerp(v3[3], alpha) }
				uiGradient.Color = cs3(v[1], v[2], v[3])
				for _, item in ipairs(list) do
					if item.to then
						item.img.ImageColor3 = item.c:Lerp(item.to, alpha)
						if v4 >= 1 then item.c, item.to = item.to, nil end
					end
				end
			end
		end)
	end
	return {
		group = group,
		tint = function(color, color2, color3, dict, value: number?)
			v2, v3, v4, v5 = v, { color, color2, color3 }, 0, value or 0.3
			for i, item in ipairs(list) do
				if dict and dict[i] then
					item.c = item.img.ImageColor3
					item.to = dict[i]
				end
			end
			if self.calm then
				v = v3
				uiGradient.Color = cs3(color, color2, color3)
				for _, item in ipairs(list) do
					if item.to then
						item.img.ImageColor3 = item.to
						item.to = nil
					end
				end
			end
		end,
	}
end
function CardGlam:Rays(parent, position, p, imageColor, zIndex)
	local function img(image, p2, imageTransparency)
		return new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = image,
			ImageColor3 = imageColor,
			ImageTransparency = imageTransparency,
			AnchorPoint = newVector2(0.5, 0.5),
			Position = position,
			Size = UDim2.fromOffset(p * p2, p * p2),
			ZIndex = zIndex,
		}, parent)
	end
	local guiObject = img(ShopFxAssets.Glow, 1.12, 0.3)
	local guiObject2 = img(ShopFxAssets.Rays, 1, 0.5)
	local guiObject3 = img(ShopFxAssets.Rays, 0.74, 0.62)
	local v = { speed = 1 }
	function v.color(imageColor)
		local imageColor2 = imageColor:Lerp(white, 0.3)
		local imageColor3 = imageColor:Lerp(white, 0.6)
		guiObject.ImageColor3 = imageColor
		guiObject2.ImageColor3 = imageColor2
		guiObject3.ImageColor3 = imageColor3
	end
	function v.hide(flag)
		guiObject.Visible, guiObject2.Visible, guiObject3.Visible = not flag, not flag, not flag
	end
	v.color(imageColor)
	if not self.calm then
		local sum = 0
		local v2 = 40
		self:add(function(a, b)
			if not guiObject2.Parent then return false end
			sum += a * 17 * v.speed
			v2 -= a * 26 * v.speed
			guiObject2.Rotation, guiObject3.Rotation = sum % 360, v2 % 360
			local v3 = math.sin(b * 2.3) * 0.5 + 0.5
			guiObject.ImageTransparency = 0.38 - v3 * 0.16
			local product = p * (v3 * 0.08 + 1.1)
			guiObject.Size = UDim2.fromOffset(product, product)
			local product2 = p * (math.sin(b * 1.6 + 1) * 0.05 + 0.98)
			guiObject2.Size = UDim2.fromOffset(product2, product2)
		end)
	end
	return v
end

function CardGlam:Title(parent, text, options)
	local size, z = options.size or 36, options.z or 8
	local ramp = options.ramp or { white, fromRGB(214, 190, 255) }
	local function width(text)
		return TextService:GetTextSize(text, size, FredokaOne, newVector2(100_000, 100_000)).X
	end
	local product, scaledSize = size * (options.air or 0.045), size * 0.1
	local list = {}
	local x = 0
	for i = 1, #text do
		local w = width(text:sub(1, i)) - width(text:sub(1, i - 1))
		list[i] = { x = x, w = w }
		x += w + (if text:sub(i, i) == " " then scaledSize else product)
	end
	local difference = x - product
	local frame = new("Frame", {
		Name = "Title",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(options.x or 0, options.y or 0),
		Size = UDim2.fromOffset(options.width, size * 1.3),
		ZIndex = z,
	}, parent)
	local uiScale = new("UIScale", {}, frame)
	local v

	if difference > options.width then
		local scale = options.width / difference
		uiScale.Scale = scale
		frame.Size = UDim2.fromOffset(options.width / scale, size * 1.3)
		v = 0
	else
		v = if options.left then 0 else (options.width - difference) / 2
	end
	local frame2 = new(
		"Frame",
		{ Name = "Back", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = z },
		frame
	)
	local frame3 = new(
		"Frame",
		{ Name = "Front", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = z + 1 },
		frame
	)
	local thickness = math.max(2, size / 11)
	local textColor = fromRGB(10, 10, 18)
	local list2 = {}
	local white2 = white
	for i = 1, #text do
		local text2 = text:sub(i, i)
		if text2 ~= " " then
			local item = list[i]
			local udim = UDim2.fromOffset(item.w, size * 1.3)
			local hb = new("Frame", {
				BackgroundTransparency = 1,
				AnchorPoint = newVector2(0.5, 0.5),
				Size = udim,
				ZIndex = z,
			}, frame2)
			local hf = new("Frame", {
				BackgroundTransparency = 1,
				AnchorPoint = newVector2(0.5, 0.5),
				Size = udim,
				ZIndex = z,
			}, frame3)
			local sb = new("UIScale", {}, hb)
			local sf = new("UIScale", {}, hf)
			for j = 0, 1 do
				local textLabel = new("TextLabel", {
					BackgroundTransparency = 1,
					Font = FredokaOne,
					Text = text2,
					TextSize = size,
					TextColor3 = textColor,
					Position = UDim2.fromOffset(0, if j == 0 then math.max(2, size / 12) else 0),
					Size = UDim2.fromScale(1, 1),
					ZIndex = z + j,
				}, hb)
				new(
					"UIStroke",
					{
						Color = if j == 0 then textColor else color,
						Thickness = thickness,
						LineJoinMode = Enum.LineJoinMode.Round,
					},
					textLabel
				)
			end
			local textLabel = new("TextLabel", {
				BackgroundTransparency = 1,
				Font = FredokaOne,
				Text = text2,
				TextSize = size,
				TextColor3 = white,
				Size = UDim2.fromScale(1, 1),
				ZIndex = z,
			}, hf)
			local gr = new(
				"UIGradient",
				{ Rotation = 90, Color = cs3(ramp[1], ramp[1]:Lerp(ramp[2], 0.38), ramp[2]) },
				textLabel
			)
			table.insert(list2, {
				hb = hb,
				hf = hf,
				sb = sb,
				sf = sf,
				gr = gr,
				x = v + item.x + item.w / 2,
				y = CardGlam.Spring(-size * 0.9, 0, 17, 0.5),
				s = CardGlam.Spring(0.1, 1, 19, 0.5),
				at = self.t + (options.delay or 0) + #list2 * (options.step or 0.028),
				lit = 0,
			})
		end
	end
	local yOffset = size * 0.65
	local function put(data, yOffset, scale)
		local udim = UDim2.fromOffset(data.x, yOffset)
		data.hb.Position = udim
		data.hf.Position = udim
		data.sb.Scale = scale
		data.sf.Scale = scale
	end
	local function show(item, visible)
		item.hb.Visible = visible
		item.hf.Visible = visible
	end
	for _, item in ipairs(list2) do
		put(item, yOffset, if self.calm then 1 else 0)
		show(item, self.calm)
	end
	if not self.calm then
		local wave = options.wave or 3.6
		local v2 = self.t + (options.delay or 0) + 1.3
		self:add(function(p, p2)
			if not frame.Parent then return false end
			local v = if p2 > v2 then (p2 - v2) % wave / 0.95 * (#list2 + 5) - 2.5 else -9
			for i, item in ipairs(list2) do
				if item.at <= p2 then
					if not item.hf.Visible then
						show(item, true)
					end

					local lit = math.exp(-((i - v) / 1.35) ^ 2)
					put(
						item,
						yOffset + item.y:step(p) - size * 0.1 * lit,
						math.max(0.01, item.s:step(p) * (lit * 0.07 + 1))
					)
					if lit > 0.02 or item.lit > 0.02 then
						item.lit = lit
						item.gr.Color = cs3(
							ramp[1]:Lerp(white2, lit),
							ramp[1]:Lerp(ramp[2], 0.38):Lerp(white2, lit),
							ramp[2]:Lerp(white2, lit * 0.9)
						)
					end
				end
			end
		end)
	end

	local function again()
		if self.calm then return end
		for i, item in ipairs(list2) do
			local y = item.y
			local y2 = item.y
			local s = item.s
			local s2 = item.s
			local x = -size * 0.9
			local at = self.t + (options.delay or 0) + i * (options.step or 0.028)
			y.x = x
			y2.v = 0
			s.x = 0.1
			s2.v = 0
			item.at = at
			item.sb.Scale, item.sf.Scale = 0.01, 0.01
			show(item, false)
		end
	end
	return frame, again
end

function CardGlam:Enter(props, options)
	if self.calm then return end
	local position = props.Position
	local anchorPoint = props.AnchorPoint
	local size = props.Size
	position += UDim2.fromOffset((0.5 - anchorPoint.X) * size.X.Offset, (0.5 - anchorPoint.Y) * size.Y.Offset)
	props.AnchorPoint = newVector2(0.5, 0.5)
	props.Position = position
	local enterScale = props:FindFirstChild("EnterScale") or new("UIScale", { Name = "EnterScale" }, props)
	local spring = CardGlam.Spring(options.from or 0.55, 1, options.f or 15, options.z or 0.52)
	local spring2 = CardGlam.Spring(1, 0, options.f or 15, 0.62)
	local sum = self.t + (options.delay or 0)
	local visible = props.Visible
	props.Visible = false
	enterScale.Scale = options.from or 0.55
	self:add(function(p, p2)
		if not props.Parent then return false end
		if p2 < sum then return end
		if visible and not props.Visible then props.Visible = true end
		enterScale.Scale = math.max(0.01, spring:step(p))
		local result = spring2:step(p)
		props.Position = position + UDim2.fromOffset((options.dx or 0) * result, (options.dy or 0) * result)
		if spring:still() and spring2:still() then
			enterScale.Scale = 1
			props.Position = position
			return false
		end
	end)
end
function CardGlam:Float(instance, options)
	if self.calm then return end
	local position = instance.Position
	local spring = CardGlam.Spring(0, 0, 9, 0.9)
	local spring2 = CardGlam.Spring(0, 0, 9, 0.9)
	self:add(function(p, p2)
		if not instance.Parent then return false end
		if options.mouse and UserInputService.MouseEnabled then
			local viewportSize = Workspace.CurrentCamera.ViewportSize
			local mouseLocation = UserInputService:GetMouseLocation()
			spring.goal, spring2.goal = math.clamp(mouseLocation.X / viewportSize.X * 2 - 1, -1, 1), math.clamp(mouseLocation.Y / viewportSize.Y * 2 - 1, -1, 1)
		end
		local result = spring:step(p)
		local result2 = spring2:step(p)
		local angle = p2 * (options.speed or 1.5)
		instance.Position = position
			+ UDim2.fromOffset(
				result * (options.mouse or 0),
				(options.y or 5) * math.sin(angle) + result2 * (options.mouse or 0) * 0.6
			)
		instance.Rotation = (options.r or 2) * math.sin(angle * 0.73 + 0.8) + result * (options.mouse or 0) * 0.35
	end)
end
function CardGlam:Count(guiObject, p: number, callback, value: number?, value2: number?, callback2)
	if self.calm or not (p > 1) then
		guiObject.Text = callback(p)
		return
	end
	local sum = self.t + (value or 0)
	local v = value2 or 0.9
	local v2 = math.log(p + 1)
	guiObject.Text = callback(0)
	self:add(function(_, p2)
		if not guiObject.Parent then return false end
		if p2 < sum then return end
		local clamped = math.min(1, (p2 - sum) / v)
		if clamped >= 1 then
			guiObject.Text = callback(p)
			if callback2 then callback2() end
			return false
		end
		guiObject.Text = callback(math.exp(v2 * (1 - (1 - clamped) ^ 2.4)) - 1)
	end)
end
function CardGlam:Pulse(state, p, p2, value: number?)
	if self.calm then return end
	local sum = self.t + (value or 0)
	self:add(function(_, p3)
		if not state.Parent then return false end
		if p3 > sum then state.Scale = 1 + p * (0.5 - math.cos((p3 - sum) * p2) * 0.5) end
	end)
end

function CardGlam:Stream(parent, callback, callback2, options)
	local v = { on = true, color = options.color, speed = options.speed or 0.7 }
	if self.calm then return v end
	local n = options.n or 7
	local list = {}
	for i = 1, n do
		list[i] = {
			p = (i - 1) / n,
			w = i * 0.61803 % 1,
			im = new("ImageLabel", {
				BackgroundTransparency = 1,
				Image = ShopFxAssets.Glow,
				ImageTransparency = 1,
				AnchorPoint = newVector2(0.5, 0.5),
				Size = UDim2.fromOffset(22, 22),
				ZIndex = options.z or 8,
			}, parent),
		}
	end
	local sum = 0
	self:add(function(dt, p)
		if not parent.Parent then return false end
		sum += ((v.on and 1 or 0) - sum) * (1 - math.exp(-dt * 7))
		local v2 = if type(callback) == "function" then callback() else callback
		local v3 = if type(callback2) == "function" then callback2() else callback2
		local vector = v3 - v2
		local product = newVector2(-vector.Y, vector.X) * (options.bend or 0.16)
		for _, item in ipairs(list) do
			item.p = (item.p + dt * v.speed) % 1
			local alpha = item.p * item.p * (3 - 2 * item.p)
			local vector_2 = v2:Lerp(v3, alpha)
				+ product * math.sin(alpha * math.pi) * (item.w * 2 - 1)
				+ newVector2(0, math.sin(p * 5 + item.w * 9) * 3)
			local product2 = math.sin(math.pi * item.p) * sum
			item.im.Visible = product2 > 0.02
			item.im.Position = UDim2.fromOffset(vector_2.X, vector_2.Y)
			local product3 = (options.px or 26) * (product2 * 0.75 + 0.55) * (0.7 + 0.6 * item.w)
			item.im.Size = UDim2.fromOffset(product3, product3)
			item.im.ImageTransparency = 1 - product2 * 0.95
			item.im.ImageColor3 = v.color:Lerp(white, 0.25 + 0.4 * item.w)
		end
	end)
	return v
end

CardGlam.Themes = {
	Violet = {
		top = fromRGB(104, 54, 196),
		mid = fromRGB(58, 28, 118),
		bot = fromRGB(20, 11, 44),
		blobs = { fromRGB(214, 90, 255), fromRGB(64, 116, 255) },
		a = fromRGB(238, 160, 255),
		b = fromRGB(96, 60, 186),
	},
	Fusion = {
		top = fromRGB(120, 62, 176),
		mid = fromRGB(66, 28, 116),
		bot = fromRGB(22, 11, 44),
		blobs = { fromRGB(255, 176, 84), fromRGB(236, 84, 235), fromRGB(84, 110, 255) },
		a = fromRGB(255, 214, 120),
		b = fromRGB(150, 70, 214),
	},
	Night = {
		top = fromRGB(62, 50, 138),
		mid = fromRGB(36, 28, 86),
		bot = fromRGB(15, 12, 36),
		blobs = { fromRGB(120, 104, 255), fromRGB(226, 104, 224) },
		a = fromRGB(190, 176, 255),
		b = fromRGB(74, 62, 150),
	},
}
function CardGlam:Skin(guiObject, options)
	local theme = CardGlam.Themes[options.theme or "Violet"]
	local r = options.r or 16
	local plate = self:Plate(guiObject, {
		r = r,
		z = options.z,
		top = theme.top,
		mid = theme.mid,
		bot = theme.bot,
		blobs = theme.blobs,
		blobAlpha = 0.5,
		motes = options.motes or 12,
		every = 5.2,
		studs = options.studs,
	})
	local rim = self:Rim(guiObject, r, options.thick or 3, theme.a, theme.b, options.rimZ or 40)
	return plate, rim
end

function CardGlam:Halo(parent, position, size, imageColor, zIndex)
	local imageLabel = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Glow,
		ImageColor3 = imageColor,
		ImageTransparency = 0.5,
		AnchorPoint = newVector2(0.5, 0.5),
		Position = position,
		Size = size,
		ZIndex = zIndex,
	}, parent)
	if not self.calm then
		self:add(function(_, p)
			if not imageLabel.Parent then return false end
			imageLabel.ImageTransparency = 0.52 - math.sin(p * 3.1) * 0.2
		end)
	end
	return imageLabel
end
function CardGlam:Burst(parent, position, imageColors, count, p, zIndex)
	if self.calm then return end
	local random = Random.new()
	for i = 1, count do
		local angle = i / count * (2 * math.pi) + random:NextNumber(-0.2, 0.2)
		local product = p * random:NextNumber(0.55, 1.1)
		local number = random:NextNumber(14, 34)
		local number2 = random:NextNumber(0.55, 1.05)
		local imageLabel = new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = ShopFxAssets.Sparkle,
			ImageColor3 = imageColors[(i - 1) % #imageColors + 1],
			AnchorPoint = newVector2(0.5, 0.5),
			Position = position,
			Size = UDim2.fromOffset(number, number),
			ZIndex = zIndex,
		}, parent)
		local t = self.t
		local number3 = random:NextNumber(-240, 240)
		self:add(function(_, p)
			local ratio = (p - t) / number2
			if ratio >= 1 or not imageLabel.Parent then
				imageLabel:Destroy()
				return false
			end
			local remaining = 1 - (1 - ratio) ^ 3
			imageLabel.Position = position
				+ UDim2.fromOffset(
					math.cos(angle) * product * remaining,
					math.sin(angle) * product * 0.75 * remaining + 60 * ratio * ratio
				)
			imageLabel.Rotation = number3 * ratio
			imageLabel.ImageTransparency = ratio ^ 2.2
			local product2 = number * (1 - 0.5 * ratio)
			imageLabel.Size = UDim2.fromOffset(product2, product2)
		end)
	end
end
return CardGlam