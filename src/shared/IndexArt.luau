local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local ShopFxAssets = require(script.Parent:WaitForChild("ShopFxAssets"))
local IndexArt = {}
local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
local color = Color3.fromRGB(255, 206, 64)
local list = {
	{ "138555189348175", "137831132367371", "120030853337827" },
	{ "102189025149580", "97112457298861", "138590279449450" },
}

IndexArt.Level = {
	Common = 1,
	Uncommon = 1,
	Rare = 2,
	Epic = 3,
	Legendary = 4,
	Mythic = 5,
	Secret = 6,
	Divine = 7,
	Cosmic = 8,
	Eternal = 8,
	Exclusive = 5,
}

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function round(parent, offset: number)
	return new("UICorner", { CornerRadius = UDim.new(0, offset) }, parent)
end
local function seq(...): NumberSequence
	local args = { ... }
	local numberSequenceKeypoints = {}
	for i = 1, #args, 2 do
		numberSequenceKeypoints[#numberSequenceKeypoints + 1] = NumberSequenceKeypoint.new(args[i], args[i + 1])
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function calm(): boolean
	if GuiService.ReducedMotionEnabled or Players.LocalPlayer:GetAttribute("PerformanceMode") == true then
		return true
	end
	return false
end

local UIKit = require(script.Parent:WaitForChild("UIKit"))
IndexArt.OnPhone, IndexArt.P = UIKit.OnPhone, UIKit.P
function IndexArt.Reach(guiObject, xOffset: number, yOffset: number)
	if UIKit.OnPhone() then
		guiObject.AnchorPoint, guiObject.Position, guiObject.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.new(1, xOffset, 1, yOffset)
	end
end

function IndexArt.Picture(img, order: number, flag: boolean, value: number?, value2: number?, p: number?)
	local v = math.clamp(order, 1, 16) - 1
	local remainder = v % 6
	local v2 = remainder % 3 * 341 + 2
	local v3 = math.floor(remainder / 3) * 512 + 2

	local y = 508 * (value or 1)
	local x = if p then math.min(337, y * p) else 337
	img.ImageRectOffset = Vector2.new(v2 + (337 - x) / 2, v3 + (508 - y) * (value2 or 0.4))
	img.ImageRectSize = Vector2.new(x, y)
	img.Image = "rbxassetid://" .. list[if flag then 2 else 1][math.floor(v / 6) + 1]
end

function IndexArt.Accent(p)
	return if p.Id == "ShatteredReality" then Color3.fromRGB(226, 76, 206) else p.Accent
end

function IndexArt.Biome(color: Color3): (Color3, Color3)
	local hue, saturation, value = color:ToHSV()
	local color2 = Color3.fromHSV(
		hue,
		math.clamp(saturation, if saturation < 0.08 then 0 else 0.42, 0.82),
		math.max(value, 0.82)
	)
	return color2:Lerp(white, 0.38), color2:Lerp(black, 0.22)
end
function IndexArt.BarColors(white: Color3, p: number): ColorSequence
	if p >= 1 then
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 176, 38)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 232, 128)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 190, 48)),
		})
	end
	local biome, v = IndexArt.Biome(white)
	return ColorSequence.new(v, biome)
end

function IndexArt.Tile(guiObject, p, flag: boolean)
	local color2, v = IndexArt.Biome(IndexArt.Accent(p))
	guiObject.BackgroundColor3 = white
	local img = new("ImageLabel", {
		Name = "Art",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 5,
	}, guiObject)
	round(img, 12)
	local hue, saturation = IndexArt.Accent(p):ToHSV()
	local frame = new("Frame", {
		Name = "Grade",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHSV(hue, math.min(saturation, 0.32), 0.4),
		BackgroundTransparency = 0.79,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, guiObject)
	round(frame, 12)
	local frame2 = new("Frame", {
		Name = "TopShade",
		Size = UDim2.new(1, 0, 0, 158),
		BackgroundColor3 = Color3.fromRGB(12, 10, 20),
		BorderSizePixel = 0,
		ZIndex = 6,
	}, guiObject)
	round(frame2, 12)
	new("UIGradient", { Rotation = 90, Transparency = seq(0, 0.26, 0.4, 0.42, 0.72, 0.78, 1, 1) }, frame2)
	local frame3 = new("Frame", {
		Name = "BottomShade",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundColor3 = Color3.fromRGB(12, 10, 20),
		BorderSizePixel = 0,
		ZIndex = 6,
	}, guiObject)
	round(frame3, 12)
	new("UIGradient", { Rotation = 90, Transparency = seq(0, 1, 1, 0.45) }, frame3)
	local frame4 = new("Frame", {
		Name = "Edge",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 1, -4),
		ZIndex = 9,
	}, guiObject)
	round(frame4, 10)
	local uiStroke = new(
		"UIStroke",
		{ Thickness = 1.5, Color = color2, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		frame4
	)
	local frame5 = new("Frame", {
		Name = "Shine",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.new(1, -8, 1, -8),
		ZIndex = 9,
	}, guiObject)
	round(frame5, 8)
	local uiStroke2 = new("UIStroke", {
		Thickness = 6,
		Color = color,
		Transparency = 0.72,
		Enabled = false,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, frame5)
	local v2 = { img = img }
	function v2.near()
		if img.Image == "" then
			IndexArt.Picture(img, p.Order, flag, nil, nil, IndexArt.P(nil, 0.38))
		end
	end
	function v2.paint(p: number, _: number, flag: boolean?)
		img.ImageColor3 = if p <= 0 then Color3.fromRGB(122, 120, 134) else Color3.fromRGB(238, 236, 242)
		frame.BackgroundTransparency = if p <= 0 then 0.72 else 0.79
		uiStroke.Color = if flag then Color3.fromRGB(255, 212, 88) elseif p <= 0 then v else color2
		uiStroke.Thickness = if flag then 2.5 else 1.5
		uiStroke.Transparency = if flag then 0 elseif p <= 0 then 0.55 else 0.45
		uiStroke2.Enabled = flag == true
	end
	return v2
end

function IndexArt.Card(parent, p, items)
	local level = IndexArt.Level[p and p.Id or ""] or 1
	local color = if p then p.Color else Color3.fromRGB(120, 126, 140)
	local frame = new("Frame", {
		Name = "ArtStage",
		BorderSizePixel = 0,
		BackgroundColor3 = white,
		ClipsDescendants = true,
		ZIndex = 7,
	}, parent)
	for k, item in pairs(items) do
		frame[k] = item
	end
	round(frame, 9)
	local uiGradient = new("UIGradient", { Rotation = 90 }, frame)
	local guiObject

	local imageLabel = new("ImageLabel", {
		Name = "Glow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.15, 1.7),
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Glow,
		ZIndex = 7,
	}, frame)
	new("ImageLabel", {
		Name = "Ground",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.95),
		Size = UDim2.fromScale(0.95, 0.34),
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Glow,
		ImageColor3 = black,
		ImageTransparency = 0.25,
		ZIndex = 7,
	}, frame)
	local uiStroke = new("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame)
	local frame2 = new(
		"Frame",
		{ Name = "Front", BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 9 },
		parent
	)
	for k, item in pairs(items) do
		frame2[k] = item
	end
	local frame3 = new("Frame", {
		Name = "Fog",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color:Lerp(Color3.fromRGB(18, 16, 28), 0.72),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 9,
	}, frame2)
	round(frame3, 9)
	new("UIGradient", { Rotation = 90, Transparency = seq(0, 1, 0.5, 0.94, 1, 0.3) }, frame3)
	local textLabel = new("TextLabel", {
		Name = "Ask", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne, Text = "?", TextSize = 46,
		TextColor3 = color:Lerp(white, 0.45),
		TextTransparency = 0.12,
		Visible = false,
		ZIndex = 10,
	}, frame2)
	new("UIStroke", { Thickness = 2.5, Color = Color3.fromRGB(14, 12, 22), Transparency = 0.2 }, textLabel)

	local uiStroke2, uiGradient2
	if level >= 3 then
		local frame4 = new("Frame", {
			Name = "Metal",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(2, 2),
			Size = UDim2.new(1, -4, 1, -4),
			ZIndex = 12,
		}, parent)
		round(frame4, 10)
		uiStroke2 = new(
			"UIStroke",
			{ Thickness = if level >= 6 then 2 else 1.5, Color = white, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
			frame4
		)
		local _, saturation, value = color:ToHSV()
		if saturation < 0.12 and value > 0.85 then color = Color3.fromRGB(150, 144, 172) end
		local color2 = color:Lerp(white, 0.42)
		local color3 = color:Lerp(white, 0.06)
		uiGradient2 = new("UIGradient", {
			Rotation = 35,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, color2),
				ColorSequenceKeypoint.new(0.3, color3),
				ColorSequenceKeypoint.new(0.52, color:Lerp(white, if level >= 6 then 0.7 else 0.42)),
				ColorSequenceKeypoint.new(0.7, color3),
				ColorSequenceKeypoint.new(1, color2),
			}),
		}, uiStroke2)
	end
	local guiObjects = {}
	if level >= 6 then
		for i, v in ipairs({ { 0.14, 0.26, 17 }, { 0.87, 0.2, 13 }, { 0.8, 0.74, 15 }, { 0.2, 0.8, 11 } }) do
			if i <= level - 4 then
				guiObjects[i] = new("ImageLabel", {
					Name = "Star", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(v[1], v[2]), Size = UDim2.fromOffset(v[3], v[3]),
					BackgroundTransparency = 1, Image = ShopFxAssets.Sparkle,
					ImageColor3 = color:Lerp(white, 0.6),
					ImageTransparency = 1,
					ZIndex = 10,
				}, frame2)
			end
		end
	end

	local v = { frame = frame, level = level, found = false }
	function v.paint(found: boolean, flag: boolean)
		v.found = found
		local lerpedColor = if found then color:Lerp(black, 0.36) else color:Lerp(Color3.fromRGB(20, 18, 30), 0.76)
		local lerpedColor2 = if found then color:Lerp(black, 0.8) else color:Lerp(Color3.fromRGB(12, 11, 18), 0.92)
		uiGradient.Color = ColorSequence.new(lerpedColor, lerpedColor2)
		imageLabel.ImageColor3 = color:Lerp(white, if found then 0.5 else 0.2)
		imageLabel.ImageTransparency = if found then math.max(0.12, 0.42 - level * 0.04) else 0.66
		uiStroke.Color = color:Lerp(white, 0.4)
		uiStroke.Transparency = if found then 0.6 else 0.85
		if guiObject then
			guiObject.ImageColor3 = color:Lerp(white, 0.45)
			guiObject.ImageTransparency = if found then 0.86 - (level - 4) * 0.06 else 1
		end
		if uiStroke2 then uiStroke2.Transparency = if found then 0.15 else 0.75 end
		for _, guiObject2 in ipairs(guiObjects) do
			if not found then guiObject2.ImageTransparency = 1 end
		end
		frame3.Visible = not found and not flag
		textLabel.Visible = not found and not flag
	end
	function v.step(dt: number)
		if not v.found then return end
		if guiObject then guiObject.Rotation = dt * 7 % 360 end
		if level >= 6 and uiGradient2 then uiGradient2.Rotation = dt * 46 % 360 end
		for i, guiObject2 in ipairs(guiObjects) do
			local remainder = (dt * 0.55 + i * 0.37) % 1
			local sin = if remainder < 0.5 then math.sin(remainder / 0.5 * math.pi) else 0
			guiObject2.ImageTransparency = 1 - sin
			guiObject2.Rotation = remainder * 70
		end
	end
	return v
end

function IndexArt.Check(parent)
	return new("Frame", { Name = "Claimed", Visible = false, Size = UDim2.new(), BackgroundTransparency = 1 }, parent)
end

function IndexArt.Showcase(guiObject)
	local imageLabel = new("ImageLabel", {
		Name = "Wide",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = IndexArt.P(UDim2.fromOffset(470, 430), UDim2.fromOffset(380, 300)),
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Glow,
		ZIndex = 6,
	}, guiObject)
	local imageLabel2 = new("ImageLabel", {
		Name = "Light",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.46),
		Size = IndexArt.P(UDim2.fromOffset(270, 250), UDim2.fromOffset(196, 176)),
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Glow,
		ZIndex = 6,
	}, guiObject)
	local imageLabel3 = new("ImageLabel", {
		Name = "Pool",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.885),
		Size = IndexArt.P(UDim2.fromOffset(250, 50), UDim2.fromOffset(186, 34)),
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Glow,
		ZIndex = 6,
	}, guiObject)
	new("ImageLabel", {
		Name = "Shadow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.88),
		Size = IndexArt.P(UDim2.fromOffset(188, 30), UDim2.fromOffset(138, 22)),
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Glow,
		ImageColor3 = Color3.fromRGB(8, 6, 14),
		ImageTransparency = 0.05,
		ZIndex = 6,
	}, guiObject)
	local guiObjects = {}
	for i = 1, 7 do
		guiObjects[i] = new("ImageLabel", {
			Name = "Star",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = ShopFxAssets.Sparkle,
			ImageTransparency = 1,
			Size = UDim2.fromOffset(i * 5 % 11 + 12, i * 5 % 11 + 12),
			ZIndex = 8,
		}, guiObject)
	end
	local v = { level = 1, on = false }
	function v.set(_: number, _: boolean, value, on: boolean)
		local level = IndexArt.Level[value and value.Id or ""] or 1
		local color = if value then value.Color else Color3.fromRGB(120, 126, 140)
		v.level = level
		v.on = on
		local color2 = Color3.fromRGB(18, 16, 26)
		guiObject.BackgroundColor3 = color:Lerp(color2, if on then 0.8 else 0.93)
		imageLabel.ImageColor3 = color:Lerp(black, 0.22)
		imageLabel.ImageTransparency = if on then 0.3 else 0.78
		imageLabel2.ImageColor3 = color:Lerp(white, if on then 0.34 else 0.1)
		imageLabel2.ImageTransparency = if on then math.max(0.3, 0.56 - level * 0.04) else 0.72
		imageLabel3.ImageColor3 = color:Lerp(white, 0.3)
		imageLabel3.ImageTransparency = if on then 0.12 else 0.75
		for _, guiObject2 in ipairs(guiObjects) do
			guiObject2.ImageTransparency = 1
			guiObject2.ImageColor3 = color:Lerp(white, 0.6)
		end
	end
	function v.step(dt: number)
		if not v.on or v.level < 5 then return end
		for i, guiObject in ipairs(guiObjects) do
			if i > v.level - 3 then
				break
			end
			local remainder = (dt * (0.22 + i * 0.013) + i * 0.29) % 1
			local angle = i * 2.4 + math.floor(dt * (0.22 + i * 0.013) + i * 0.29) * 1.7
			guiObject.Position = UDim2.fromScale(math.cos(angle) * 0.4 + 0.5, 0.86 - remainder * 0.72)
			guiObject.ImageTransparency = 1 - math.sin(remainder * math.pi) * 0.95
			guiObject.Rotation = remainder * 90
		end
	end
	return v
end

local list2 = {
	"127,-6,-3,110,-12;143,2,-2,128,-7;145,-8,-3,126,-10;167,-5,-4,133,-2;134,-2,-1,111,-13;157,0,-5,132,-17;154,-2,-3,140,-9;197,8,-3,140,-5;122,-2,-2,111,-7;164,-10,-5,137,-3;162,-9,-2,126,-14;182,-10,-8,121,8;230,-2,-11,121,12;218,-7,-7,133,8;170,-6,-12,133,-8;186,-1,-4,146,-15;230,3,-5,144,23;213,-5,-12,133,8;182,-5,-10,124,1;230,-19,-14,119,25;176,-10,-8,127,3;189,-9,-12,130,2;189,-3,-6,156,-5;186,3,-5,156,-5;157,-8,-5,130,-2;145,-7,-1,125,-11;121,-4,1,105,-10;176,-9,-1,134,-16;162,-12,-7,140,-9;173,-8,-4,133,-4;173,-5,-7,127,-1;182,-3,-3,130,7;186,-10,-11,124,3;205,-11,-8,119,16;132,5,-2,120,-8;134,-1,-1,112,-14;179,9,-7,127,-11;152,-7,-11,142,-15;139,11,-2,125,-5;193,-5,-7,124,9;137,4,-10,123,-16;150,8,-5,135,-9;164,-6,-8,127,-3;129,-6,0,114,-9;150,-8,-8,140,-12;129,-7,-5,110,-14;132,5,-2,110,-12;127,5,-3,112,-10;179,-7,-2,127,7;170,4,-6,156,-11;152,-1,-7,138,-12;152,-4,-2,135,-7;137,1,1,123,-6;110,-4,-6,102,-12;157,-1,2,142,-2;132,0,-4,114,-13;201,10,14,154,0;154,1,9,140,5;111,-1,2,100,-7;111,2,6,100,-1;176,-9,-14,124,-1;154,-1,-10,140,-13;143,-5,-9,128,-15;148,14,-4,134,-10;124,-2,-5,112,-12;154,-9,-14,133,-14;137,-7,-3,118,-11;152,8,-5,140,-11;189,3,-6,140,-7;154,12,3,134,-4;157,6,-4,142,-8;110,1,5,100,-1;205,-10,-8,124,9;148,12,-2,135,-7;176,-9,-12,142,-15;148,13,4,123,-4;137,-3,-1,114,-15;164,8,11,140,3;223,2,-6,124,18;230,0,-10,116,25;189,1,-12,133,-10;124,2,-8,108,-17;130,-5,-10,118,-17;189,0,1,140,-9;132,-7,-4,118,-8;132,-15,-2,120,-6;154,8,-3,140,-9;179,14,10,140,-5;157,13,6,123,-8;157,14,10,128,-3;230,-2,-10,124,16;173,-9,-2,140,3;162,-2,-7,144,-14;137,-8,-6,126,-12;201,-11,12,144,-4;130,-8,-5,120,-10",
	"190,-3,-9,164,-14;187,1,-8,167,-13;176,-8,-9,161,-13;164,4,-2,144,-3;167,-3,-3,140,-10;154,11,-7,128,-16;227,1,-17,207,-20;170,5,-4,137,-6;112,-27,7,102,-1;142,3,-3,128,-6;203,-3,-6,143,-18;203,-11,-8,130,1;212,-6,-6,121,15;227,-1,-7,127,6;198,-8,-21,124,-4;176,4,-2,136,-14;230,-3,-6,144,18;164,-3,-15,133,-11;207,-2,-21,133,-16;230,-20,-23,127,14;207,-7,-7,144,2;221,-17,-16,115,12;212,11,-10,144,2;207,16,-9,144,0;203,-8,-14,157,-12;146,2,-5,126,-13;203,-4,-6,167,-13;151,-8,-5,128,-14;194,-4,-6,124,6;212,-8,-3,140,-2;187,-12,-10,124,4;194,-16,-1,130,12;156,-20,-3,110,11;227,-8,-7,130,12;125,-2,-7,105,-18;198,1,-7,167,-15;164,2,-4,118,-9;159,-12,-21,143,-22;190,18,-9,178,-14;216,1,-17,130,-1;122,3,-13,109,-17;203,9,-16,185,-19;183,-6,-7,137,0;118,-15,-10,105,-14;183,-4,-15,167,-19;207,-2,-13,178,-20;183,3,2,158,-4;194,5,-8,171,-14;194,-7,-10,127,4;159,4,-7,148,-11;176,-5,-13,158,-18;183,0,-4,153,-8;194,1,-6,174,-11;156,2,-5,140,-8;116,0,2,104,-3;216,4,-15,178,-20;230,8,-8,196,-10;127,-4,7,116,2;187,2,-5,167,-9;227,1,-9,207,-12;146,-11,-14,113,-6;170,-1,-15,155,-17;170,1,-15,155,-19;142,12,-6,128,-12;118,-8,-8,106,-13;142,-7,-12,130,-17;198,-3,-11,167,-15;161,3,-14,143,-17;187,1,-6,124,2;134,3,7,121,1;212,6,-14,185,-16;216,0,-9,198,-12;227,-11,-15,130,5;176,16,-13,121,-1;194,1,-14,153,-18;194,3,-5,167,-9;154,21,-9,119,-23;216,3,8,181,1;183,5,-13,121,3;230,12,-16,115,18;198,3,-21,133,-18;130,3,-16,112,-25;119,2,-9,104,-17;183,2,-4,140,-14;212,-8,-10,181,-13;136,-11,-9,119,-13;159,13,-5,140,-8;170,2,4,130,-11;230,8,-6,189,-15;142,15,9,119,-2;230,-3,-13,127,12;230,-3,-11,190,-3;164,1,-11,143,-17;194,-4,-12,171,-16;230,-9,-1,173,-11;187,-1,-10,161,-13",
}
local dict

function IndexArt.Fit(p, instance, p2, flag: boolean)
	if not dict then
		dict = {}
		local list = {}
		for _, world in ipairs(require(script.Parent:WaitForChild("PetConfig")).Worlds) do
			for _, pet in ipairs(world.Pets) do
				table.insert(list, pet.Id)
			end
		end
		local i = 0
		for text in string.gmatch(list2[if workspace:GetAttribute("Dimension") == "Corruption" then 2 else 1], "[^;]+") do
			i += 1
			local list3 = {}
			for match in string.gmatch(text, "%-?%d+") do
				table.insert(list3, tonumber(match) / 100)
			end
			if list[i] and #list3 == 5 then dict[list[i]] = list3 end
		end
	end
	local entry = dict[p2.Id]
	local currentCamera = p.CurrentCamera
	if not entry or not currentCamera then return end
	local ViewportModelCache = require(script.Parent:WaitForChild("ViewportModelCache"))
	local v

	if ViewportModelCache.Box then
		local _, v2 = ViewportModelCache.Box(instance, 0.63)
		v = v2
	else
		local _, size = instance:GetBoundingBox()
		v = size
	end
	local halfMagnitude = v.Magnitude / 2
	local cframe = CFrame.Angles(0, math.rad(if flag then 200 else 205), 0)
		* CFrame.Angles(-math.rad(if flag then 10 else 12), 0, 0)
	local target = cframe.UpVector * ((if flag then entry[5] else entry[3]) * halfMagnitude)
	if not flag then target += cframe.RightVector * (entry[2] * halfMagnitude) end
	currentCamera.CFrame = CFrame.lookAt(
		target - cframe.LookVector * (halfMagnitude / 0.3057306814586604 / (if flag then entry[4] else entry[1])),
		target
	)
end

function IndexArt.Turn(x: number): CFrame
	if calm() then
		return CFrame.identity
	end
	return CFrame.new(0, math.sin(x * 1.5) * 0.06, 0) * CFrame.Angles(0, x * 0.42, 0)
end

function IndexArt.Rewards(self, p)
	local imageLabel = new("ImageLabel", {
		Name = "Rays",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(140, 78),
		Size = UDim2.fromOffset(330, 330),
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Rays,
		ImageColor3 = Color3.fromRGB(255, 226, 130),
		ImageTransparency = 1,
		ZIndex = 4,
	}, self)
	self.ClipsDescendants = true
	local v = { ready = false }
	local set = {}
	function v.set(color: Color3, value: string, key: string, flag: boolean)
		local biome, v2 = IndexArt.Biome(color)
		p.Color = ColorSequence.new(v2:Lerp(Color3.fromRGB(30, 28, 42), 0.5), v2:Lerp(Color3.fromRGB(14, 12, 22), 0.82))
		v.ready = value == "ready"
		imageLabel.ImageTransparency = if v.ready then 0.78 else 1
		if v.ready and flag and not set[key] then
			set[key] = true
			IndexArt.Burst(self, biome)
		end
	end
	function v.step(dt: number)
		if v.ready then imageLabel.Rotation = dt * 14 % 360 end
	end
	return v
end

function IndexArt.Burst(parent, biome: Color3)
	if calm() then
		return
	end
	local imageLabel = new("ImageLabel", {
		Name = "Burst",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromOffset(40, 40),
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Glow,
		ImageColor3 = Color3.fromRGB(255, 236, 170),
		ZIndex = 20,
	}, parent)
	TweenService:Create(imageLabel, TweenInfo.new(0.7, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(620, 620),
		ImageTransparency = 1,
	}):Play()
	task.delay(0.75, function() imageLabel:Destroy() end)
	for i = 1, 14 do
		local imageLabel2 = new("ImageLabel", {
			Name = "Burst",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.4),
			Size = UDim2.fromOffset(8, 8),
			BackgroundTransparency = 1,
			Image = ShopFxAssets.Sparkle,
			ImageColor3 = if i % 2 == 0 then color else biome,
			ZIndex = 21,
		}, parent)
		local angle = i / 14 * math.pi * 2 + math.random() * 0.4
		local v = 0.3 + math.random() * 0.25
		TweenService:Create(
			imageLabel2,
			TweenInfo.new(0.9 + math.random() * 0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{
				Position = UDim2.fromScale(0.5 + math.cos(angle) * v, 0.42 + math.sin(angle) * v),
				Size = UDim2.fromOffset(26, 26),
				Rotation = 180,
				ImageTransparency = 1,
			}
		):Play()
		task.delay(1.3, function() imageLabel2:Destroy() end)
	end
end

function IndexArt.Pips(parent, list)
	local xOffset = #list * 17 + 12
	local bed = new("Frame", {
		Name = "Worlds",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -84, 0.5, 0),
		Size = UDim2.fromOffset(xOffset, 24),
		BackgroundColor3 = Color3.fromRGB(10, 9, 16),
		BackgroundTransparency = 0.28,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, parent)
	round(bed, 12)
	local dict = {}
	for i, item in ipairs(list) do
		local light, deep = IndexArt.Biome(IndexArt.Accent(item))
		local frame = new("Frame", {
			Name = item.Id,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, (i - 0.5) * 17 + 6, 0.5, 0),
			Size = UDim2.fromOffset(10, 10),
			Rotation = 45,
			BackgroundColor3 = Color3.fromRGB(52, 50, 64),
			BorderSizePixel = 0,
			ZIndex = 8,
		}, bed)
		round(frame, 2)
		local uiStroke = new(
			"UIStroke",
			{ Thickness = 1.5, Color = Color3.fromRGB(20, 18, 28), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
			frame
		)
		dict[item.Id] = { d = frame, s = uiStroke, light = light, deep = deep }
	end
	return {
		set = function(key: string, value: number, value2: number)
			local entry = dict[key]
			if not entry then return end
			local flag = value2 > 0 and value2 <= value
			entry.d.BackgroundColor3 = if flag then Color3.fromRGB(255, 208, 70)
				elseif value > 0 then entry.deep:Lerp(entry.light, value / math.max(1, value2))
				else Color3.fromRGB(52, 50, 64)
			entry.d.Size = if flag then UDim2.fromOffset(12, 12) else UDim2.fromOffset(10, 10)
			entry.s.Color = if flag then Color3.fromRGB(255, 244, 190) else Color3.fromRGB(20, 18, 28)
		end,
		bed = bed,
	}
end

local list3 = {
	{
		Meadow = 129193968505387,
		Forest = 135082799408602,
		Desert = 121381916609115,
		Volcano = 135010781206843,
		Savanna = 73169751071550,
		Jungle = 76097873196404,
		Lagoon = 118322425962630,
		Frostpeak = 137403747306128,
		Primeval = 119768343955394,
		Abyss = 83790656722264,
		JadeRuins = 88486722280437,
		Paradise = 126399273902300,
		Umbral = 137635838827864,
		Wasteland = 133921406760540,
		Celestial = 72257451609008,
		ShatteredReality = 111742225510708,
	},

	{
		Meadow = 79843854020718,
		Forest = 118700508450555,
		Desert = 105089998449973,
		Volcano = 112629885930378,
		Savanna = 133534288023741,
		Jungle = 75830485263300,
		Lagoon = 104833703343224,
		Frostpeak = 82390499671200,
		Primeval = 83582749591134,
		Abyss = 118105057314866,
		JadeRuins = 136935261362235,
		Paradise = 70648387777634,
		Umbral = 101917738572779,
		Wasteland = 82245550964651,
		Celestial = 72015605320247,
		ShatteredReality = 86653872998213,
	},
}

function IndexArt.Tab(instance, p, flag: boolean)
	local entry = list3[if flag then 2 else 1][p.Id]
	local imageLabel = new("ImageLabel", {
		Name = "Biome",
		LayoutOrder = 0,
		Size = UDim2.fromOffset(28, 28),
		BackgroundTransparency = 1,
		Image = if entry then "rbxassetid://" .. string.format("%.0f", entry) else "",
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 5,
	}, instance)
	local imageLabel2 = new("ImageLabel", {
		Name = "Star",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.94, 0.86),
		Size = UDim2.fromOffset(17, 17),
		BackgroundTransparency = 1,
		Image = "rbxassetid://113152218566848",
		Visible = false,
		ZIndex = 7,
	}, imageLabel)
	local uiPadding = instance:FindFirstChildOfClass("UIPadding")
	if uiPadding then uiPadding.PaddingLeft = UDim.new(0, 5) end
	return {
		paint = function(p: number, p2: number)
			imageLabel2.Visible = p2 > 0 and p2 <= p
			imageLabel.ImageColor3 = if p <= 0 then Color3.fromRGB(150, 148, 166) else white
		end,
	}
end

function IndexArt.Edge(color2)
	if not color2 then return color end
	local _, saturation = color2:ToHSV()
	return if saturation < 0.2 then color else color2:Lerp(white, 0.5)
end

function IndexArt.Total(parent, items, flag: boolean, p: string)
	local frame = new("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3 }, parent)
	for k, item in pairs(items) do
		frame[k] = item
	end
	local function word(name: string, textSize: number, flag: boolean, items)
		local textLabel = new("TextLabel", {
			Name = name, BackgroundTransparency = 1, Font = Enum.Font.FredokaOne, RichText = true, TextSize = textSize, TextColor3 = white, TextXAlignment =
				if flag then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			ZIndex = 7,
		}, frame)
		for k, item in pairs(items) do
			textLabel[k] = item
		end
		new(
			"UIStroke",
			{ Thickness = 2.4, Color = Color3.fromRGB(18, 16, 26), LineJoinMode = Enum.LineJoinMode.Round },
			textLabel
		)
		return textLabel
	end
	local textLabel = word("Total", IndexArt.P(27, 30), false, {
		Position = UDim2.fromOffset(4, -3),
		Size = UDim2.new(1, -90, 0, 30),
	})
	local textLabel2 = word("Pct", 20, true, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -4, 0, -3),
		Size = UDim2.fromOffset(80, 29),
	})
	local color = Color3.fromRGB(38, 104, 226)
	local color2 = Color3.fromRGB(112, 226, 255)
	if flag then
		color = Color3.fromRGB(110, 48, 214)
		color2 = Color3.fromRGB(226, 142, 255)
	end
	local frame2 = new("Frame", {
		Name = "Groove",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 2, 1, -1),
		Size = UDim2.new(1, -4, 0, 17),
		BackgroundColor3 = Color3.fromRGB(9, 8, 15),
		BorderSizePixel = 0,
		ZIndex = 4,
	}, frame)
	round(frame2, 8)
	new(
		"UIStroke",
		{ Thickness = 1.5, Color = color:Lerp(black, 0.45), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		frame2
	)
	local frame3 = new("Frame", {
		Name = "Fill",
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(0, 0, 1, -4),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, frame2)
	round(frame3, 6)
	local uiGradient = new("UIGradient", { Color = ColorSequence.new(color, color2) }, frame3)
	round(new("Frame", {
		Name = "Shine",
		Position = UDim2.fromOffset(4, 1),
		Size = UDim2.new(1, -8, 0, 3),
		BackgroundColor3 = white,
		BackgroundTransparency = 0.58,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, frame3), 2)

	local imageLabel = new("ImageLabel", {
		Name = "Tip",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -5, 0.5, 0),
		Size = UDim2.fromOffset(44, 34),
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Glow,
		ImageColor3 = color2,
		ImageTransparency = 0.25,
		ZIndex = 6,
	}, frame3)
	local v = { frame = frame }
	function v.set(value: number, value2: number, flag: boolean?)
		local xScale = if value2 > 0 then math.clamp(value / value2, 0, 1) else 0
		textLabel.Text = ('%d<font size="%d" color="#B9B2D6"> / %d</font><font size="%d" color="#B9B2D6">   %s</font>'):format(
			value,
			IndexArt.P(17, 21),
			value2,
			IndexArt.P(15, 19),
			p
		)
		textLabel2.Text = math.floor(xScale * 100 + 0.5) .. "%"
		if xScale >= 1 then
			uiGradient.Color = IndexArt.BarColors(white, 1)
			imageLabel.ImageColor3 = Color3.fromRGB(255, 226, 120)
		end
		frame3.Visible = xScale > 0
		local udim = UDim2.new(xScale, if xScale > 0 then xScale * -4 else 0, 1, -4)
		if flag then
			TweenService:Create(frame3, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Size = udim,
			}):Play()
		else
			frame3.Size = udim
		end
	end
	return v
end

function IndexArt.Phone(list)
	for _, item in ipairs(list) do
		for instance, maxTextSize in pairs({ [item.name] = 23, [item.rarity] = 21 }) do
			local uiTextSizeConstraint = instance:FindFirstChildWhichIsA("UITextSizeConstraint")
			if uiTextSizeConstraint then uiTextSizeConstraint.MaxTextSize = maxTextSize end
		end
		item.name.Size = UDim2.new(1, -12, 0, 26)
		item.name.Position = UDim2.fromOffset(6, 2)
		item.money.TextSize = 20
		if item.rewardText then item.rewardText.TextSize = 19 end
		if item.oddsBadge then item.oddsBadge.Size = UDim2.fromOffset(0, 26) end
	end
end

local childNames = {
	"CatchBanner", "EggHuntAnnounce", "RealmTour", "BiomeUnlockPops", "HunterGuildToast", "PlotFullNotice",
}
local displayOrders = {}
function IndexArt.Behind(flag: boolean)
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if flag and playerGui then
		for _, childName in ipairs(childNames) do
			local screenGui = playerGui:FindFirstChild(childName)
			if
				screenGui
				and screenGui:IsA("ScreenGui")
				and displayOrders[screenGui] == nil
				and screenGui.DisplayOrder > 8
			then
				displayOrders[screenGui] = screenGui.DisplayOrder
				screenGui.DisplayOrder = 8
			end
		end
	elseif not flag then
		for k, displayOrder in pairs(displayOrders) do
			if k.Parent then k.DisplayOrder = displayOrder end
		end
		table.clear(displayOrders)
	end
end

local v = 0
function IndexArt.Step(p: number, list, list4)
	if p < v then return end
	v = p + 0.05
	if calm() then
		return
	end
	for _, item in ipairs(list) do
		if item.visible then
			for _, card in ipairs(item.cards) do
				if card.art and card.art.level >= 4 then card.art.step(p) end
			end
		end
	end
	for _, item in ipairs(list4) do
		item.step(p)
	end
end
return IndexArt