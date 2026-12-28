local white = Color3.new(1, 1, 1)

local fromRGB = Color3.fromRGB
local HuntShine = {}
HuntShine.__index = HuntShine
HuntShine.Rarity = {
	Common = { fromRGB(255, 255, 255), fromRGB(150, 224, 255), fromRGB(196, 255, 220), fromRGB(222, 206, 255) },
	Rare = { fromRGB(36, 146, 255), fromRGB(60, 255, 232), fromRGB(120, 110, 255), fromRGB(170, 236, 255) },
	Epic = { fromRGB(176, 60, 255), fromRGB(255, 84, 214), fromRGB(112, 92, 255), fromRGB(255, 176, 246) },
	Legendary = { fromRGB(255, 200, 30), fromRGB(255, 110, 20), fromRGB(255, 246, 150), fromRGB(255, 70, 50) },
	Mythic = { fromRGB(255, 34, 64), fromRGB(255, 40, 190), fromRGB(255, 150, 40), fromRGB(255, 120, 130) },
	Secret = { fromRGB(255, 255, 255), fromRGB(90, 232, 255), fromRGB(150, 100, 255), fromRGB(255, 120, 230) },
	Divine = { fromRGB(255, 210, 70), fromRGB(255, 255, 255), fromRGB(110, 214, 255), fromRGB(255, 170, 60) },
	Cosmic = {
		fromRGB(255, 76, 90),
		fromRGB(255, 190, 50),
		fromRGB(110, 255, 110),
		fromRGB(60, 220, 255),
		fromRGB(130, 100, 255),
		fromRGB(255, 90, 226),
	},
}

HuntShine.Mutation = {
	Golden = { fromRGB(255, 206, 40), fromRGB(255, 150, 20), fromRGB(255, 246, 170), fromRGB(255, 184, 60) },
	Chrome = { fromRGB(206, 218, 232), fromRGB(255, 255, 255), fromRGB(140, 164, 196), fromRGB(214, 240, 255) },
	Void = { fromRGB(150, 70, 255), fromRGB(96, 40, 214), fromRGB(214, 150, 255), fromRGB(120, 90, 255) },
	Rainbow = {
		fromRGB(255, 80, 90),
		fromRGB(255, 200, 60),
		fromRGB(90, 240, 120),
		fromRGB(70, 190, 255),
		fromRGB(190, 100, 255),
	},
	Astral = { fromRGB(190, 66, 255), fromRGB(70, 236, 255), fromRGB(255, 60, 206), fromRGB(96, 92, 255) },
}
HuntShine.Size = {
	Big = { fromRGB(130, 255, 170), fromRGB(70, 220, 255) },
	Huge = { fromRGB(80, 210, 255), fromRGB(130, 120, 255), fromRGB(150, 255, 240) },
	Giant = { fromRGB(255, 214, 70), fromRGB(255, 130, 40), fromRGB(255, 250, 170) },
	Colossal = { fromRGB(255, 110, 60), fromRGB(255, 60, 140), fromRGB(255, 210, 90) },
	Titan = { fromRGB(255, 60, 60), fromRGB(255, 60, 220), fromRGB(255, 210, 60), fromRGB(110, 220, 255) },
}
HuntShine.New = { fromRGB(255, 214, 40), fromRGB(255, 120, 30), fromRGB(255, 255, 180), fromRGB(255, 90, 120) }
HuntShine.Name = { fromRGB(255, 255, 255), fromRGB(206, 220, 255), fromRGB(255, 255, 255), fromRGB(236, 214, 255) }
HuntShine.Money = { fromRGB(150, 255, 110), fromRGB(70, 222, 70), fromRGB(226, 255, 170), fromRGB(60, 236, 130) }

function HuntShine.of(color: Color3)
	local hue, saturation, value = color:ToHSV()
	return {
		color,
		Color3.fromHSV((hue + 0.07) % 1, math.clamp(saturation * 1.15, 0, 1), 1),
		color:Lerp(white, 0.6),
		Color3.fromHSV((hue - 0.06) % 1, math.clamp(saturation * 1.2, 0, 1), math.max(value, 0.9)),
	}
end
local function smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function col(pal, p: number)
	p = p % 1 * #pal
	local remainder = math.floor(p) % #pal
	return pal[remainder + 1]:Lerp(pal[(remainder + 1) % #pal + 1], smooth(p % 1))
end
HuntShine.col = col
local numberSequence = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.42),
	NumberSequenceKeypoint.new(0.42, 0.72),
	NumberSequenceKeypoint.new(0.5, 1),
	NumberSequenceKeypoint.new(1, 1),
})
local numberSequence2 = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.36, 1),
	NumberSequenceKeypoint.new(0.455, 0.35),
	NumberSequenceKeypoint.new(0.49, 0),
	NumberSequenceKeypoint.new(0.53, 0),
	NumberSequenceKeypoint.new(0.56, 0.35),
	NumberSequenceKeypoint.new(0.64, 1),
	NumberSequenceKeypoint.new(1, 1),
})

function HuntShine.dress(props, pal, options)
	options = options or {}
	local self = setmetatable(
		{ l = props, pal = pal, o = options, t = math.random() * 0.4, ph = math.random() },
		HuntShine
	)
	self.g = props:FindFirstChildWhichIsA("UIGradient") or Instance.new("UIGradient", props)
	self.g.Rotation = 14
	local function layer(x: number)
		local shine = Instance.new("TextLabel")
		local font = props.Font
		local text = props.Text
		local textSize = props.TextSize
		shine.BackgroundTransparency = 1
		shine.Font = font
		shine.Text = text
		shine.TextSize = textSize
		shine.TextColor3 = white
		local textXAlignment = props.TextXAlignment
		local textYAlignment = props.TextYAlignment
		local position = props.Position
		local size = props.Size
		local anchorPoint = props.AnchorPoint
		local zIndex = props.ZIndex + x
		shine.TextXAlignment = textXAlignment
		shine.TextYAlignment = textYAlignment
		shine.Position = position
		shine.Size = size
		shine.AnchorPoint = anchorPoint
		shine.ZIndex = zIndex
		shine.Name = "Shine"
		shine.Parent = props.Parent
		props:GetPropertyChangedSignal("Text"):Connect(function() shine.Text = props.Text end)
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Parent = shine
		return shine, uiGradient
	end
	if not options.soft then
		local _, uiGradient = layer(1)
		uiGradient.Rotation, uiGradient.Transparency = 90, numberSequence
	end
	self.sl, self.sg = layer(2)
	self.sg.Rotation, self.sg.Transparency, self.sg.Offset = 20, numberSequence2, Vector2.new(-1.2, 0)
	if options.star then
		local imageLabel = Instance.new("ImageLabel")
		local vector2 = Vector2.new(0.5, 0.5)
		local zIndex = props.ZIndex + 3
		local udim = UDim2.fromOffset(4, 4)
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = "rbxassetid://128433187154364"
		imageLabel.ImageTransparency = 1
		imageLabel.AnchorPoint = vector2
		imageLabel.ZIndex = zIndex
		imageLabel.Size = udim
		imageLabel.Parent = props.Parent
		self.star = imageLabel
	end
	self:step(0)
	return self
end
function HuntShine:step(dt: number)
	local o = self.o
	self.t += dt
	self.ph += dt * (o.speed or 0.55)

	local colorSequenceKeypoints = table.create(9)
	local span = o.span or 0.85
	for i = 0, 8 do
		colorSequenceKeypoints[i + 1] = ColorSequenceKeypoint.new(i / 8, col(self.pal, i / 8 * span - self.ph))
	end
	self.g.Color = ColorSequence.new(colorSequenceKeypoints)

	local every, dur = o.every or 1.5, o.dur or 0.42
	local ratio = self.t % every / dur
	self.sg.Offset = Vector2.new(if ratio < 1 then -0.75 + 1.5 * ratio else 1.4, 0)
	local star = self.star
	if star then
		local v = (self.t % every - dur * 0.72) / 0.4
		if v > 0 and v < 1 then
			local product = (o.size or 40) * (math.sin(math.pi * v) * 0.9 + 0.5)
			local textBounds = self.l.TextBounds
			star.Position = UDim2.new(0.5, textBounds.X * 0.5 - (o.size or 40) * 0.12, 0.5, -(o.size or 40) * 0.3)
			star.Size = UDim2.fromOffset(product, product)
			star.Rotation = 60 * v
			star.ImageTransparency = 1 - math.sin(math.pi * v)
			star.ImageColor3 = col(self.pal, -self.ph):Lerp(white, 0.75)
		else
			star.ImageTransparency = 1
		end
	end
end
return HuntShine