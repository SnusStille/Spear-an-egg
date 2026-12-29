local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local TitleConfig = require(Shared:WaitForChild("TitleConfig"))
local TitleStyle = require(Shared:WaitForChild("TitleStyle"))
local TitleAuras = require(Shared:WaitForChild("TitleAuras"))
local TitlePresence = require(Shared:WaitForChild("TitlePresence"))
local TitlePoses = require(Shared:WaitForChild("TitlePoses"))
local FxKit = require(Shared:WaitForChild("FxKit"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Achievements = Remotes:WaitForChild("Achievements")

local ink = UIKit.INK or Color3.fromRGB(18, 18, 22)
local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
local function rgb(red: number, green: number, blue: number): Color3
	return Color3.fromRGB(red, green, blue)
end
local function new(className: string, options, parent)
	local instance = Instance.new(className)
	for k, option in pairs(options or {}) do
		instance[k] = option
	end
	if parent then instance.Parent = parent end
	return instance
end
local function corner(frame, offset: number)
	return new("UICorner", { CornerRadius = UDim.new(0, offset) }, frame)
end
local function stroke(frame, thickness: number, color: Color3?)
	return new(
		"UIStroke",
		{ Thickness = thickness, Color = color or ink, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		frame
	)
end
local function vgrad(frame, color: Color3, color2: Color3)
	return new("UIGradient", { Rotation = 90, Color = ColorSequence.new(color, color2) }, frame)
end
local function tween(instance, duration: number, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end
local function label(canvasGroup, p: string, p2: number, p3)
	return (UIKit.Label(canvasGroup, p, p2, p3))
end
local function commas(x: number): string
	local text = tostring(math.floor(x))
	return (text:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function lightTitle(parent, title: string, textSize: number, options)
	local title2 = TitleConfig.Title(title)
	local def = TitleStyle.ById[title] or TitleStyle.Defs[title2.Style] or TitleStyle.Defs.Common
	local textLabel = new("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne,
		Text = title2.Text,
		TextSize = textSize,
		TextColor3 = white,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.fromScale(1, 1),
	}, parent)
	if def.font then textLabel.FontFace = def.font end
	for k, option in pairs(options or {}) do
		textLabel[k] = option
	end
	local uiStroke = new("UIStroke", {
		Thickness = math.max(1.4, textSize * 0.075 * (def.outlineK or 1)),
		Color = def.ink,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, textLabel)
	local colors = def.static or def.flow

	local maxValue = 0
	for _, color in ipairs(colors or {}) do
		maxValue = math.max(maxValue, 0.3 * color.R + 0.59 * color.G + 0.11 * color.B)
	end
	if colors and maxValue < 0.42 then
		local colors2 = {}
		for i, color in ipairs(colors) do
			local hue, saturation, value = color:ToHSV()
			colors2[i] = Color3.fromHSV(hue, math.min(saturation, 0.62), math.clamp(value * 1.4 + 0.4, 0.8, 1))
		end
		colors = colors2
	end
	local list = {}
	if def.rainbow then
		for i = 0, 6 do
			table.insert(list, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i / 6 + 0.02) % 1, def.sat or 0.6, 1)))
		end
	else
		for i, color in ipairs(colors) do
			table.insert(list, ColorSequenceKeypoint.new((i - 1) / (#colors - 1), color))
		end
	end
	local hasStatic = def.static ~= nil

	if hasStatic then
		list = {
			ColorSequenceKeypoint.new(0, colors[1]),
			ColorSequenceKeypoint.new(0.32, colors[1]),
			ColorSequenceKeypoint.new(0.52, colors[2]),
			ColorSequenceKeypoint.new(0.72, colors[3]),
			ColorSequenceKeypoint.new(1, colors[3]),
		}
	end
	new("UIGradient", {
		Rotation = if hasStatic then 90 else 0,
		Color = ColorSequence.new(list),
		Offset = if hasStatic then Vector2.zero else Vector2.new(-0.1, 0),
	}, textLabel)
	return textLabel, uiStroke
end

local function lockIcon(parent, p: number, p2: number, options)
	local imageLabel = new("ImageLabel", {
		Name = "Lock",
		Image = "rbxassetid://75452772687765",
		ImageRectSize = Vector2.new(256, 256),
		ImageRectOffset = Vector2.new(256, 0),
		Size = UDim2.fromOffset(p * 1.12, p * 1.12),
		BackgroundTransparency = 1,
		ZIndex = p2 + 1,
	}, parent)
	for k, option in pairs(options or {}) do
		imageLabel[k] = option
	end
	return imageLabel
end
local function checkIcon(parent, p: number, p2: number, options)
	local imageLabel = new("ImageLabel", {
		Name = "Check",
		Image = "rbxassetid://75452772687765",
		ImageRectSize = Vector2.new(256, 256),
		Size = UDim2.fromOffset(p * 1.14, p * 1.14),
		BackgroundTransparency = 1,
		ZIndex = p2 + 1,
	}, parent)
	for k, option in pairs(options or {}) do
		imageLabel[k] = option
	end
	return imageLabel
end
local function pill(parent, p: string, list, zIndex: number, options)
	local frame = new("Frame", {
		Name = "Pill",
		Size = UDim2.fromOffset(52, 22),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = zIndex,
	}, parent)
	for k, option in pairs(options or {}) do
		frame[k] = option
	end
	corner(frame, 11)
	vgrad(frame, list[1], list[2])
	stroke(frame, 2, ink)
	label(frame, p, 14, { Size = UDim2.fromScale(1, 1), ZIndex = zIndex + 1 })
	return frame
end

local v = { a = {}, t = {}, eq = "" }
local set = {}
local function decode(text: string?)
	local v2 = text or LocalPlayer:GetAttribute("AchState")
	if type(v2) ~= "string" or v2 == "" then return end
	local success, result = pcall(HttpService.JSONDecode, HttpService, v2)
	if success and type(result) == "table" then
		v = result
		v.a = if type(result.a) == "table" then result.a else {}
		table.clear(set)
		for _, key in ipairs(if type(result.t) == "table" then result.t else {}) do
			set[key] = true
		end
	end
end
local function entry(key: string)
	return v.a[key]
end
local function equipped()
	return if type(v.eq) == "string" and v.eq ~= "" then v.eq else nil
end

local set2 = {}
local titleSet = {}

local xOffset = 900

local gui = new("ScreenGui", {
	Name = "TitlesGui",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 9,
	Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)
do
	local textButton = new("TextButton", {
		Name = "Dim",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Selectable = false,
	}, gui)
	textButton:SetAttribute("NoUIFeedback", true)
end
local frame = new("Frame", {
	Name = "Holder",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(xOffset, 640),
	BackgroundTransparency = 1,
}, gui)
local uiScale = new("UIScale", {}, frame)
local canvasGroup = new("CanvasGroup", {
	Name = "Window",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = if workspace:GetAttribute("Dimension") == "Corruption" then rgb(52, 42, 78) else rgb(52, 66, 90),
	BorderSizePixel = 0,
	GroupTransparency = 1,
	Active = true,
}, frame)
corner(canvasGroup, 16)
local uiScale2 = new("UIScale", {}, canvasGroup)
UIKit.studs(canvasGroup, 26, 0.74, 1)
do
	local frame2 = new("Frame", {
		Name = "EdgeShade",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 120),
		BackgroundColor3 = black,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, canvasGroup)
	new("UIGradient", { Rotation = 270, Transparency = NumberSequence.new(0.6, 1) }, frame2)
end
do
	local frame2 = new("Frame", {
		Name = "Border",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(5, 5),
		Size = UDim2.new(1, -10, 1, -10),
		ZIndex = 40,
	}, canvasGroup)
	corner(frame2, 11)
	stroke(frame2, 5)
end
local header = UIKit.Header(canvasGroup, {
	colors = { rgb(196, 132, 255), rgb(104, 44, 204) },
	height = 74,
	icon = HudAssets.Icons.Trophy,
	iconRot = -6,
	title = "TITLES",
	textSize = 44,
	z = 2,
})
local result = UIKit.Close(header.bar, { px = 54, position = UDim2.new(1, -12, 0.5, UIKit.P(-2, 2)), z = 8 })

local v2 = {}
v2.Achievements = UIKit.Button(canvasGroup, {
	name = "TabAchievements",
	size = UDim2.fromOffset(230, 48),
	position = UDim2.fromOffset(18, 88),
	anchor = Vector2.zero,
	colors = UIKit.C.Grey,
	text = "ACHIEVEMENTS",
	textSize = 23,
	z = 5,
	plain = true,
})
v2.Titles = UIKit.Button(canvasGroup, {
	name = "TabTitles",
	size = UDim2.fromOffset(170, 48),
	position = UDim2.fromOffset(260, 88),
	anchor = Vector2.zero,
	colors = UIKit.C.Grey,
	text = "TITLES",
	textSize = 23,
	z = 5,
	plain = true,
})
local frame2 = pill(v2.Titles.holder, "NEW", { rgb(255, 96, 96), rgb(214, 28, 40) }, 20, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(1, -8, 0, 2),
	Visible = false,
})
local guiObject = label(canvasGroup, "", 22, {
	Name = "Summary",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -22, 0, 88),
	Size = UDim2.fromOffset(360, 48),
	TextXAlignment = Enum.TextXAlignment.Right,
	TextColor3 = rgb(226, 232, 248),
	ZIndex = 5,
})
local v3 = {
	on = nil,
	rows = nil,
	breathe = function()
		require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WindowDoor")).Breathe()
	end,
}
local frame3 = new("Frame", {
	Name = "Panel",
	Position = UDim2.fromOffset(18, 150),
	Size = UDim2.new(1, -36, 1, -168),
	BackgroundColor3 = if workspace:GetAttribute("Dimension") == "Corruption" then rgb(30, 23, 48) else rgb(28, 36, 54),
	BackgroundTransparency = 0.25,
	BorderSizePixel = 0,
	ZIndex = 2,
}, canvasGroup)
corner(frame3, 12)
stroke(frame3, 3, rgb(18, 22, 34))
local function scroller(name: string, position: UDim2, size: UDim2)
	local scrollingFrame = new("ScrollingFrame", {
		Name = name, Position = position, Size = size, BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 7,
		ScrollBarImageColor3 = white, ScrollBarImageTransparency = 0.6, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 3, Visible = false,
	}, frame3)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 14),
	}, scrollingFrame)
	return scrollingFrame
end
local scrollingFrame = scroller("Achievements", UDim2.fromOffset(4, 4), UDim2.new(1, -8, 1, -8))
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, scrollingFrame)

local list = {}
local debounce = false
local currentKind = "Achievements"
local function updateActive()
	for _, item in ipairs(list) do
		local active = false
		if debounce and item.list.Visible and item.frame.Visible then
			local absolutePosition = item.list.AbsolutePosition
			local absoluteSize = item.list.AbsoluteSize
			local frameAbsolutePosition = item.frame.AbsolutePosition
			local frameAbsoluteSize = item.frame.AbsoluteSize
			active = frameAbsolutePosition.Y + frameAbsoluteSize.Y > absolutePosition.Y
				and frameAbsolutePosition.Y < absolutePosition.Y + absoluteSize.Y
		end
		item.h:SetActive(active)
	end
end
scrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(updateActive)

function v3.tint(title: string)
	local def = TitleStyle.ById[title] or TitleStyle.Defs[TitleConfig.Title(title).Style] or TitleStyle.Defs.Common
	if def.rainbow then return rgb(255, 176, 226) end
	local v = rgb(200, 200, 220)
	local v4 = -1
	for _, v5 in ipairs(def.static or def.flow or {}) do
		local _, saturation, value = v5:ToHSV()
		if v4 < saturation * 0.7 + value then
			v = v5
			v4 = saturation * 0.7 + value
		end
	end
	local hue, saturation, value = v:ToHSV()
	return Color3.fromHSV(hue, math.min(saturation, 0.62), math.max(value, 0.88))
end

function v3.place(data)
	local on = v3.on == true
	local v = if on then 64 else 82
	local v4 = if on then 46 else 56
	data.row.Size = UDim2.new(1, 0, 0, v + (data.hasBar and 18 or 0))
	data.tile.Position, data.tile.Size = UDim2.fromOffset(if on then 9 else 13, (v - v4) / 2), UDim2.fromOffset(v4, v4)
	local xOffset = if on then 68 else 84
	data.name.Position, data.name.Size = UDim2.fromOffset(xOffset, if on then 5 else 11), UDim2.new(1, -xOffset - 190, 0, if on then 30 else 34)
	data.req.Position, data.req.Size = UDim2.fromOffset(xOffset, if on then 34 else 44), UDim2.new(1, -xOffset - 170, 0, 25)
	data.nums.Position = UDim2.new(1, -18, 0, v / 2)
	data.lock.Position, data.check.Position = UDim2.new(1, -35, 0, v / 2), UDim2.new(1, -35, 0, v / 2)
	data.newP.Position = UDim2.new(1, -90, 0, v / 2)
	data.bar.Position = UDim2.fromOffset(14, v - 1)
end
local valuesByKey = {}
local dict = {}
do
	local layoutOrder = 0
	local clone = table.clone(TitleConfig.Categories)

	local v4
	if workspace:GetAttribute("Dimension") == "Corruption" then
		v4 = { "Exclusive", "Corruption" }
	else
		v4 = { "Exclusive" }
	end
	for i = #v4, 1, -1 do
		local index = table.find(clone, v4[i])
		if index then
			table.remove(clone, index)
			table.insert(clone, 1, v4[i])
		end
	end

	function v3.rows0()
		for _, text in ipairs(clone) do
			layoutOrder += 1
			local frame = new("Frame", {
				Name = "Head_" .. text,
				Size = UDim2.new(1, 0, 0, 42),
				BackgroundTransparency = 1,
				LayoutOrder = layoutOrder,
				ZIndex = 3,
			}, scrollingFrame)
			new("Frame", {
				Name = "Rule",
				Position = UDim2.fromOffset(2, 1),
				Size = UDim2.new(1, -4, 0, 1),
				BackgroundColor3 = white,
				BackgroundTransparency = 0.84,
				BorderSizePixel = 0,
				Visible = layoutOrder > 1,
				ZIndex = 3,
			}, frame)
			label(frame, text == "Corruption" and "REALM II" or string.upper(text), 24, {
				TextXAlignment = Enum.TextXAlignment.Left,
				AnchorPoint = Vector2.new(0, 1),
				Size = UDim2.new(0.6, 0, 0, 34),
				Position = UDim2.new(0, 4, 1, 0),
				ZIndex = 4,
			})
			local box = new("Frame", {
				Name = "Count",
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -4, 1, -4),
				Size = UDim2.fromOffset(0, 26),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = rgb(22, 58, 38),
				BackgroundTransparency = 0.15,
				BorderSizePixel = 0,
				ZIndex = 4,
			}, frame)
			corner(box, 13)
			new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, box)
			local count = label(box, "", 18, {
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				ZIndex = 5,
			})
			dict[text] = { frame = frame, count = count, box = box }
			for _, ach in ipairs(TitleConfig.Achievements) do
				if ach.Cat == text then
					layoutOrder += 1
					local tint = v3.tint(ach.Title)
					local v
					if workspace:GetAttribute("Dimension") == "Corruption" then
						v = rgb(52, 42, 72)
					else
						v = rgb(50, 50, 74)
					end
					local row = new("Frame", {
						Name = ach.Id,
						Size = UDim2.new(1, 0, 0, 82),
						BackgroundColor3 = white,
						BackgroundTransparency = 0.08,
						BorderSizePixel = 0,
						LayoutOrder = layoutOrder,
						ZIndex = 3,
					}, scrollingFrame)
					corner(row, 14)
					vgrad(row, v:Lerp(tint, 0.1), v:Lerp(ink, 0.28))
					UIKit.studs(row, 22, 0.93, 3)
					local rs = new(
						"UIStroke",
						{
							Thickness = 1.8,
							Color = tint,
							Transparency = 0.45,
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						},
						row
					)
					local tile = new("Frame", {
						Name = "Tile",
						BackgroundColor3 = v:Lerp(tint, 0.3):Lerp(ink, 0.3),
						BorderSizePixel = 0,
						ZIndex = 4,
					}, row)
					corner(tile, 11)
					new(
						"UIStroke",
						{
							Thickness = 1.5,
							Color = tint,
							Transparency = 0.6,
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						},
						tile
					)
					local ic = new("ImageLabel", {
						Name = "Icon",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(0.82, 0.82),
						BackgroundTransparency = 1,
						ScaleType = Enum.ScaleType.Fit,
						ZIndex = 5,
					}, tile)
					v3.iconOf(ic, ach.Title)
					local name = lightTitle(row, ach.Title, 28, { ZIndex = 4 })
					local req = label(row, ach.Name, 19, {
						TextXAlignment = Enum.TextXAlignment.Left,
						TextColor3 = rgb(206, 202, 222),
						TextScaled = true,
						ZIndex = 4,
					})
					new("UITextSizeConstraint", { MinTextSize = 11, MaxTextSize = 19 }, req)
					local nums = label(row, "", 22, {
						TextXAlignment = Enum.TextXAlignment.Right,
						AnchorPoint = Vector2.new(1, 0.5),
						Size = UDim2.fromOffset(190, 28),
						TextColor3 = tint:Lerp(white, 0.25),
						ZIndex = 4,
					})
					local bar = new("Frame", {
						Name = "Bar",
						Size = UDim2.new(1, -28, 0, 9),
						BackgroundColor3 = rgb(16, 14, 26),
						BorderSizePixel = 0,
						Visible = false,
						ZIndex = 4,
					}, row)
					corner(bar, 5)
					local fill = new("Frame", {
						Name = "Fill",
						Size = UDim2.fromScale(0, 1),
						BackgroundColor3 = white,
						BorderSizePixel = 0,
						ZIndex = 5,
					}, bar)
					corner(fill, 5)
					vgrad(fill, tint:Lerp(white, 0.2), tint:Lerp(ink, 0.18))
					local lock = lockIcon(row, 30, 5, { AnchorPoint = Vector2.new(0.5, 0.5) })
					local check = checkIcon(row, 34, 5, { AnchorPoint = Vector2.new(0.5, 0.5) })
					local newP = pill(row, "NEW", { rgb(255, 96, 96), rgb(214, 28, 40) }, 8, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Visible = false,
					})
					valuesByKey[ach.Id] = {
						row = row,
						rs = rs,
						tile = tile,
						ic = ic,
						name = name,
						req = req,
						nums = nums,
						bar = bar,
						fill = fill,
						lock = lock,
						check = check,
						newP = newP,
						ach = ach,
						tint = tint,
						hasBar = false,
					}
					v3.place(valuesByKey[ach.Id])
					v3.breathe()
				end
			end
		end
	end
end
local function numbersText(p, data)
	local kind = p.Kind
	if data.s == "soon" then return "Coming soon" end
	if
		data.s == "claimed"
		and (kind == "firstTier" or kind == "spear" or kind == "og" or kind == "role" or kind == "champion")
	then
		return "Completed"
	end
	if kind == "throws" or kind == "hatches" or kind == "perfects" then
		return commas(data.p) .. " / " .. commas(data.g)
	elseif kind == "playtime" then
		return data.p .. " / " .. data.g .. (data.g == 1 and " hour" or " hours")
	elseif kind == "mutIndex" then
		return data.p .. " / " .. data.g
	elseif kind == "index" or kind == "r2hatch" or kind == "seals" or kind == "r2index" then
		return data.p .. " / " .. data.g
	elseif kind == "world" then
		return "World " .. math.max(data.p, 1) .. " / " .. data.g
	elseif kind == "machine" or kind == "plot" or kind == "r2machine" then
		return "Lv " .. data.p .. " / " .. data.g
	elseif kind == "spears" then
		return data.p .. " / " .. data.g
	end
	return if data.p >= data.g then "Completed" elseif data.g > 1 then data.p .. " / " .. data.g else "Not yet"
end

local function refreshAchievements()
	local counts = {}
	local counts2 = {}
	for k, value in pairs(valuesByKey) do
		local data = entry(k)
		value.row.Visible = data ~= nil
		if data then
			local cat = value.ach.Cat
			counts2[cat] = (counts2[cat] or 0) + 1
			local isClaimed = data.s == "claimed"
			if isClaimed then counts[cat] = (counts[cat] or 0) + 1 end
			local isSoon = data.s == "soon"
			local numbersText2 = numbersText(value.ach, data)
			local hasBar = not isClaimed and not isSoon and data.g > 1 and numbersText2:find("%d") ~= nil
			local xScale = if hasBar then math.clamp(data.p / data.g, 0, 1) else 0
			if value.hasBar ~= hasBar then
				value.hasBar = hasBar
				v3.place(value)
			end
			value.bar.Visible = hasBar
			value.fill.Size = UDim2.new(xScale, 0, 1, 0)
			value.fill.Visible = xScale > 0.004
			value.nums.Text = if isSoon then "SOON"
				elseif hasBar then numbersText2:gsub(" / ", "/"):gsub(" hours?$", "h")
				else ""
			value.lock.Visible = not isClaimed and not hasBar and not isSoon
			value.check.Visible = isClaimed
			value.newP.Visible = isClaimed and set2[value.ach.Title] == true
			value.rs.Transparency = if value.newP.Visible then 0 elseif isClaimed then 0.35 else 0.72
			value.rs.Thickness = if value.newP.Visible then 2.4 else 1.8
			value.ic.ImageTransparency = if isClaimed then 0 else 0.25
			value.name.TextTransparency = if isClaimed then 0 else 0.12
			value.row.BackgroundTransparency = if isSoon then 0.5 elseif isClaimed then 0.08 else 0.22
		end
	end
	for cat, v in pairs(dict) do
		v.frame.Visible = (counts2[cat] or 0) > 0 and not (cat == "Exclusive" and (counts[cat] or 0) == 0)
		if cat == "Exclusive" and not v.frame.Visible then
			for _, value in pairs(valuesByKey) do
				if value.ach.Cat == cat then value.row.Visible = false end
			end
		end
		v.count.Text = (counts[cat] or 0) .. "/" .. (counts2[cat] or 0)
		local flag = (counts[cat] or 0) > 0
		v.count.TextColor3 = if flag then rgb(140, 240, 140) else rgb(176, 174, 200)
		v.box.BackgroundColor3 = if flag then rgb(20, 62, 38) else rgb(38, 36, 54)
	end
end

local backgroundColors = {
	Common = rgb(196, 202, 216), Rare = rgb(86, 170, 255), Epic = rgb(184, 104, 255), Legendary = rgb(255, 198, 52),
	Mythic = rgb(255, 70, 92), Secret = rgb(130, 220, 255), Divine = rgb(255, 238, 176), Cosmic = rgb(255, 150, 236), Owner = rgb(226, 56, 88),
	VIP = rgb(255, 206, 84),
}

local dict2 = {
	Thrower = 0, Skilled = 1, BlackDahlia = 2, Veteran = 3, SpearMaster = 4, Unstoppable = 5, Limitless = 6, Collector = 7, RoseEmpress = 8, Hunter = 9,
	BeastHunter = 10, BeastMaster = 11, Lucky = 12, TheChosen = 13, Blessed = 14,
	Godlike = 15, Perfectionist = 16, Explorer = 17, Adventurer = 18, Conqueror = 19, Powerhouse = 20, Landlord = 21, Arsenal = 22, Celestial = 23,
	OG = 24, Creator = 25, Tester = 26, Developer = 27, Champion = 28, Owner = 29, Admin = 29, Egg1 = 7, Egg2 = 7, Egg3 = 7, Egg4 = 7,
}
local dict3 = {
	Riftwalker = { "tear", 7, 150, 228, 255 }, Corrupted = { "vein", 12, 206, 120, 255 },
	Sealbreaker = { "chain", 14, 255, 176, 110 }, Titanborn = { "crystal", 0, 240, 190, 130 },
	Stormcaller = { "runes", 11, 130, 196, 255 }, Timeless = { "clockbits", 3, 248, 212, 136 },
	VoidSovereign = { "crowns", 4, 178, 120, 255 }, Worldeater = { "planets", 3, 176, 150, 255 },
	Kindled = { "fire", 5, 255, 176, 90 }, Windborne = { "leaf", 2, 140, 246, 210 },
	Stoneheart = { "crystal", 5, 255, 190, 110 }, Moonsworn = { "constell", 4, 200, 216, 255 },
	Ashborn = { "fire", 9, 255, 120, 50 }, Dragonsoul = { "runes", 4, 90, 240, 200 },
	Starforged = { "planets", 9, 170, 196, 255 }, LivingLegend = { "crowns", 9, 255, 214, 110 },
	Prismatic = { "crystal", 9, 214, 228, 255 }, Riftwrought = { "tear", 9, 186, 120, 255 },
	Primordial = { "butterfly", 5, 170, 255, 226 },
}
local function iconOf(state, text: string)
	if text == "VIP" or text == "VIPShow" then
		state.Image, state.ImageColor3, state.ImageRectSize, state.ImageRectOffset = "rbxassetid://128122307440401", Color3.new(1, 1, 1), Vector2.zero, Vector2.zero
		return
	end
	if text:sub(1, 3) == "Egg" then
		state.Image, state.ImageColor3 = "rbxassetid://91375038674340", Color3.new(1, 1, 1)
		state.ImageRectSize = Vector2.zero
		state.ImageRectOffset = Vector2.zero
		return
	end
	local entry2 = dict3[text]
	if entry2 then
		state.Image, state.ImageRectSize, state.ImageRectOffset, state.ImageColor3 = FxKit.T[entry2[1]], Vector2.new(256, 256), Vector2.new(
			entry2[2] % 4 * 256,
			math.floor(entry2[2] / 4) * 256
		), Color3.fromRGB(entry2[3], entry2[4], entry2[5])
		return
	end
	state.Image, state.ImageRectSize, state.ImageColor3 = "rbxassetid://102641367288932", Vector2.new(128, 128), Color3.new(1, 1, 1)
	local v = dict2[text] or 1
	state.Image = "rbxassetid://102641367288932"
	state.ImageRectSize = Vector2.new(128, 128)
	state.ImageRectOffset = Vector2.new(v % 8 * 128, math.floor(v / 8) * 128)
end
v3.iconOf = iconOf
local list2 = new("Frame", {
	Name = "TitlesPage",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 3,
}, frame3)

local state = { text = "", mine = false }
local frame4 = new("Frame", {
	Name = "Search",
	Position = UDim2.fromOffset(10, 10),
	Size = UDim2.fromOffset(266, 42),
	BackgroundColor3 = rgb(18, 22, 36),
	BorderSizePixel = 0,
	ZIndex = 4,
}, list2)
corner(frame4, 11)
local stroke2 = stroke(frame4, 2, rgb(70, 78, 108))
do
	local frame5 = new("Frame", {
		Name = "Glass",
		Position = UDim2.fromOffset(14, 11),
		Size = UDim2.fromOffset(15, 15),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, frame4)
	corner(frame5, 8)
	new("UIStroke", { Thickness = 2.5, Color = rgb(168, 178, 208) }, frame5)
end
corner(new("Frame", {
	Name = "Grip",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(31, 29),
	Size = UDim2.fromOffset(9, 3),
	Rotation = 45,
	BackgroundColor3 = rgb(168, 178, 208),
	BorderSizePixel = 0,
	ZIndex = 5,
}, frame4), 2)

local textBox = new("TextBox", {
	Name = "Input", Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -52, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.FredokaOne,
	Text = "", PlaceholderText = "Search titles", PlaceholderColor3 = rgb(140, 150, 182),
	TextColor3 = white, TextSize = 19, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true, ZIndex = 5,
}, frame4)
local button = UIKit.Button(list2, {
	name = "Mine",
	size = UDim2.fromOffset(80, 42),
	position = UDim2.fromOffset(284, 10),
	anchor = Vector2.zero,
	colors = UIKit.C.Grey,
	text = "OWNED",
	textSize = 17,
	z = 5,
	plain = true,
	noLip = true,
})
local scrollingFrame2 = new("ScrollingFrame", {
	Name = "Grid", Position = UDim2.fromOffset(4, 58), Size = UDim2.new(0, 366, 1, -62), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 7,
	ScrollBarImageColor3 = white, ScrollBarImageTransparency = 0.6, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
	ZIndex = 4,
}, list2)
new("UIPadding", {
	PaddingTop = UDim.new(0, 5),
	PaddingBottom = UDim.new(0, 12),
	PaddingLeft = UDim.new(0, 6),
	PaddingRight = UDim.new(0, 14),
}, scrollingFrame2)
new("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, scrollingFrame2)
local guiObject2 = label(list2, "No title found", 20, {
	Position = UDim2.fromOffset(10, 90),
	Size = UDim2.fromOffset(354, 30),
	TextColor3 = rgb(160, 168, 196),
	Visible = false,
	ZIndex = 5,
})
local frame5 = new("Frame", {
	Name = "Preview",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -10, 0, 10),
	Size = UDim2.new(1, -390, 1, -20),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 4,
}, list2)
corner(frame5, 14)
vgrad(frame5, rgb(40, 34, 70), rgb(15, 13, 28))
stroke(frame5, 3, rgb(18, 16, 32))
local v4 = { actor = nil, pres = nil, id = nil, ch = nil, t = 0, want = 0, sparks = {}, h = 400 }
v4.glow = new("ImageLabel", {
	Name = "Glow",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.36),
	Size = UDim2.fromOffset(470, 430),
	BackgroundTransparency = 1,
	Image = FxKit.T.glow,
	ImageTransparency = 0.5,
	ZIndex = 5,
}, frame5)
v4.rays = new("ImageLabel", {
	Name = "Rays",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.36),
	Size = UDim2.fromOffset(560, 560),
	BackgroundTransparency = 1,
	Image = FxKit.T.rays,
	ImageTransparency = 0.8,
	ZIndex = 5,
}, frame5)
v4.disc = new("ImageLabel", {
	Name = "Floor",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.64),
	Size = UDim2.fromOffset(300, 64),
	BackgroundTransparency = 1,
	Image = FxKit.T.glow,
	ImageTransparency = 0.35,
	ZIndex = 5,
}, frame5)
v4.vp = new("ViewportFrame", {
	Name = "Avatar",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Ambient = rgb(170, 160, 200),
	LightColor = rgb(255, 244, 232),
	LightDirection = Vector3.new(-0.4, -0.7, 0.9),
	ZIndex = 6,
}, frame5)
v4.world = new("WorldModel", {}, v4.vp)
v4.cam = new("Camera", { FieldOfView = 30 }, v4.vp)
v4.vp.CurrentCamera = v4.cam

for i, v5 in ipairs({
	{ 0.15, 5.2, 44, 0, false },
	{ 0.86, 6.1, 38, 0.35, false },
	{ 0.29, 7.4, 28, 0.6, true },
	{ 0.72, 6.8, 30, 0.15, true },
	{ 0.07, 6.6, 30, 0.5, true },
	{ 0.94, 7.8, 28, 0.8, true },
	{ 0.22, 5.8, 34, 0.82, false },
	{ 0.79, 5.5, 32, 0.66, false },
}) do
	v4.sparks[i] = {
		g = new("ImageLabel", {
			Name = "Drawing",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(v5[3], v5[3]),
			BackgroundTransparency = 1,
			Image = "rbxassetid://102641367288932",
			ImageRectSize = Vector2.new(128, 128),
			ImageTransparency = 1,
			ZIndex = if v5[5] then 5 else 7,
		}, frame5),
		x = v5[1],
		d = v5[2],
		o = v5[4],
		p = i * 1.37,
		a = if v5[5] then 0.5 else 0.95,
	}
end

v4.rings = {}
for i, v5 in ipairs({
	{ "mandala", 5.4, 0.06, 0, 0.3, 0.5 },
	{ "ring", 5.2, 1.5, 0.2, -0.7, 0.35 },
	{ "ring", 4.4, 3.5, -0.26, 0.9, 0.5 },
}) do
	local pt = new("Part", {
		Name = "Ring",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Transparency = 1,
		Size = Vector3.new(v5[2], 0.05, v5[2]),
		CFrame = CFrame.new(0, -50, 0),
	}, v4.world)
	local ds = {
		new("Decal", { Face = Enum.NormalId.Top, Texture = FxKit.T[v5[1]], Transparency = 1 }, pt),
		new("Decal", { Face = Enum.NormalId.Bottom, Texture = FxKit.T[v5[1]], Transparency = 1 }, pt),
	}
	v4.rings[i] = { pt = pt, ds = ds, y = v5[3], tilt = v5[4], w = v5[5], tr = v5[6] }
end
local byStyle = { Common = 1, Rare = 1, Epic = 2, Legendary = 2 }
do
	local shade = new("Frame", {
		Name = "Shade",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 210),
		BackgroundColor3 = rgb(13, 11, 24),
		BorderSizePixel = 0,
		ZIndex = 8,
	}, frame5)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.42, 0.18),
			NumberSequenceKeypoint.new(1, 0),
		}),
	}, shade)
	v4.shade = shade
end
local h = TitleStyle.Build(frame5, nil, {
	textSize = 50,
	stroke = 3,
	size = UDim2.new(1, -24, 0, 60),
	position = UDim2.new(0.5, 0, 1, -170),
	anchor = Vector2.new(0.5, 0),
	z = 10,
})
table.insert(list, { h = h, frame = frame5, list = list2 })
local guiObject3 = label(frame5, "", 16, {
	AnchorPoint = Vector2.zero,
	Position = UDim2.fromOffset(16, 12),
	Size = UDim2.fromOffset(200, 24),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 10,
})
local label2 = label(frame5, "", 18, {
	Size = UDim2.new(1, -28, 0, 24),
	Position = UDim2.new(0, 14, 1, -110),
	ZIndex = 10,
})
local frame6 = new("Frame", {
	Name = "Progress",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -16),
	Size = UDim2.new(1, -32, 0, 54),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 9,
}, frame5)
local guiObject4 = label(frame6, "", 19, {
	Size = UDim2.new(1, -30, 0, 26),
	Position = UDim2.fromOffset(30, 0),
	TextXAlignment = Enum.TextXAlignment.Right,
	ZIndex = 10,
})
lockIcon(frame6, 24, 10, { Position = UDim2.fromOffset(0, 1) })
local frame7 = new("Frame", {
	Position = UDim2.new(0, 0, 1, -18),
	Size = UDim2.new(1, 0, 0, 16),
	BackgroundColor3 = rgb(16, 14, 28),
	BorderSizePixel = 0,
	ZIndex = 10,
}, frame6)
corner(frame7, 8)
stroke(frame7, 2, rgb(70, 66, 100))
local frame8 = new(
	"Frame",
	{ Size = UDim2.fromScale(0, 1), BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 11 },
	frame7
)
corner(frame8, 8)
vgrad(frame8, rgb(120, 206, 255), rgb(40, 124, 232))
local button2 = UIKit.Button(frame5, {
	name = "Action",
	size = UDim2.new(1, -32, 0, 56),
	position = UDim2.new(0.5, 0, 1, -18),
	anchor = Vector2.new(0.5, 1),
	colors = UIKit.C.Green,
	text = "EQUIP",
	textSize = 27,
	z = 10,
})
local button3 = UIKit.Button(frame5, {
	name = "View",
	size = UDim2.fromOffset(124, 38),
	position = UDim2.new(1, -12, 0, 10),
	anchor = Vector2.new(1, 0),
	colors = UIKit.C.Blue,
	text = "FULL VIEW",
	textSize = 17,
	z = 10,
	plain = true,
	noLip = true,
})

local button4 = UIKit.Button(frame5, {
	name = "Look",
	size = UDim2.fromOffset(150, 38),
	position = UDim2.new(1, -12, 0, 56),
	anchor = Vector2.new(1, 0),
	colors = UIKit.C.Purple,
	text = "LOOK: THRONE",
	textSize = 16,
	z = 10,
	plain = true,
	noLip = true,
})
button4.holder.Visible = false

local functions = {}
function functions.make(name: string, p: number)
	local button = UIKit.Button(frame5, {
		name = name,
		size = UDim2.fromOffset(42, 42),
		position = UDim2.new(1, -12, 0, 102),
		anchor = Vector2.new(1, 0),
		colors = UIKit.C.Green,
		z = 10,
		plain = true,
		noLip = true,
	})
	button.icon = new("ImageLabel", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Image = "rbxassetid://" .. p,
		Size = UDim2.fromScale(0.8, 0.8),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 12,
	}, button.face)
	button.line = new("Frame", {
		Name = "Off",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(44, 5),
		Rotation = -45,
		BackgroundColor3 = rgb(255, 74, 74),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 13,
	}, button.face)
	corner(button.line, 3)
	stroke(button.line, 1.5, rgb(18, 18, 22))
	button.holder.Visible = false
	return button
end
function functions.put(data, visible: boolean, flag: boolean, xOffset: number, yOffset: number): number
	data.holder.Visible = visible
	if not visible then return xOffset end
	data.holder.AnchorPoint = if v4.side then Vector2.zero else Vector2.new(1, 0)
	data.holder.Position = if v4.side then UDim2.fromOffset(xOffset, yOffset) else UDim2.new(1, -xOffset, 0, yOffset)
	data.setColors(if flag then UIKit.C.Green else UIKit.C.Grey)
	local icon, line = data.icon, data.line
	icon.ImageTransparency = if flag then 0 else 0.35
	line.Visible = not flag
	return xOffset + 50
end
local data = functions.make("Walk", 115021383626510)
local data2 = functions.make("Face", 80059695102095)
function v4.clear()
	if v4.pres then
		v4.pres:Destroy()
		v4.pres = nil
	end
	if v4.actor then
		v4.actor:Destroy()
		v4.actor = nil
	end
	v4.id, v4.ch = nil, nil
	for _, spark in ipairs(v4.sparks) do
		spark.g.ImageTransparency = 1
	end
end

function v4.build(id: string, text: string)
	local character = LocalPlayer.Character
	local hatchCine = script.Parent:FindFirstChild("ThrowModules")
		and script.Parent.ThrowModules:FindFirstChild("HatchCine")
	local avatarActor = hatchCine and hatchCine:FindFirstChild("AvatarActor")
	if v4.pres then
		v4.pres:Destroy()
		v4.pres = nil
	end
	v4.id = id
	v4.t = 0
	local style = (TitleConfig.Title(text) or { Style = "Common" }).Style
	local function paint(imageColor: Color3)
		local glow = v4.glow
		local rays = v4.rays
		local disc = v4.disc
		glow.ImageColor3 = imageColor
		rays.ImageColor3 = imageColor
		disc.ImageColor3 = imageColor
		for i, ring in ipairs(v4.rings) do
			for _, v in ipairs(ring.ds) do
				local color = imageColor:Lerp(white, 0.25)
				local tr = if i <= (byStyle[style] or 3) then ring.tr else 1
				v.Color3 = color
				v.Transparency = tr
			end
		end
	end
	paint(backgroundColors[style] or white)
	for _, spark in ipairs(v4.sparks) do
		iconOf(spark.g, text)
	end
	if not character or not avatarActor then return end
	if v4.actor and v4.ch ~= character then
		v4.actor:Destroy()
		v4.actor = nil
	end
	if not v4.actor then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
		if not humanoid or not humanoidRootPart then return end
		local success, result = pcall(function()
			return require(avatarActor).new(character, v4.world)
		end)
		if not success or not result then return end
		v4.actor = result
		v4.ch = character
		result.world = v4.world
		result:Show()
		v4.rootY = humanoidRootPart.Size.Y / 2 + humanoid.HipHeight
		local character2 = TitlePresence.Character(character)
		v4.legs = character2 and character2.legs or { 1.2, 1.2 }

		v4.still = result.model ~= nil and result.model:FindFirstChildWhichIsA("WrapLayer", true) ~= nil

		v4.belt = {}
		for _, wrapLayer in ipairs(if v4.still then result.model:GetDescendants() else {}) do
			if wrapLayer:IsA("WrapLayer") and wrapLayer.Parent and wrapLayer.Parent:IsA("BasePart") then
				table.insert(v4.belt, wrapLayer.Parent)
			end
		end
		if #v4.belt ~= 1 or v4.belt[1].Size.Y > 1.45 then v4.belt = nil end
	end
	v4.pose()
	if TitlePresence.Has(id) then
		v4.pres = TitlePresence.new(TitlePresence.Preview(v4.actor, v4.world), id)
		if v4.pres then
			v4.pres.src.now = v4.t
			v4.pres.src.still = v4.still and v4.belt == nil
		end
	end
	local c = v4.pres and v4.pres.c
	if c then paint(c) end
end
function v4.pose()
	local actor = v4.actor
	local thrower = TitlePoses.List[v4.id] or TitlePoses.List.Thrower
	if not actor or not thrower then return end
	local isOwner = v4.still
		and v4.belt ~= nil
		and (v4.id == "Owner" or v4.id == "OwnerClassic" or v4.id == "Admin" or v4.id == "VIPShow")
	if v4.belt then v4.belt[1].Transparency = if isOwner then 1 else 0 end
	if v4.still and not isOwner then
		actor:SetPose(
			CFrame.new(0, v4.rootY, 0)
				* (if v4.id == "VIPShow" then require(Shared:WaitForChild("TitleVip")).Still(v4.t) else CFrame.identity),
			{}
		)
		actor:Commit()
		return
	end
	actor:SetPose(CFrame.new(0, v4.rootY, 0), (TitlePoses.Joints(thrower(v4.t, false), v4.legs)))
	actor:Commit()
end
function v4.step(dt: number)
	v4.t += math.min(dt, 0.1)
	local t = v4.t
	v4.rays.Rotation = t * 7
	v4.layout()
	local remaining = if v4.side then 1 else 1 - math.clamp(172 / v4.h, 0.3, 0.56)
	local v = if v4.side then 0.47 else 1
	for _, spark in ipairs(v4.sparks) do
		local remainder = (t / spark.d + spark.o) % 1
		spark.g.Position = UDim2.fromScale(
			(spark.x + math.sin(t * 0.9 + spark.p) * 0.022) * v,
			remaining * (1.06 - 1.02 * remainder)
		)
		spark.g.Rotation = math.sin(t * 0.7 + spark.p * 2) * 14
		spark.g.ImageTransparency = 1
			- spark.a * math.clamp(math.min(remainder * 5, (1 - remainder) * 3.2), 0, 1) * math.clamp(t * 2.5, 0, 1)
	end
	for _, ring in ipairs(v4.rings) do
		ring.pt.CFrame = CFrame.new(0, ring.y + (ring.tilt == 0 and 0 or math.sin(t * 1.1 + ring.y) * 0.22), 0)
			* CFrame.Angles(ring.tilt, 0, ring.tilt * 0.6)
			* CFrame.Angles(0, t * ring.w, 0)
	end
	if not v4.actor then return end
	if v4.pres then v4.pres.src.now = v4.t end
	v4.pose()
	local angle = math.sin(t * 0.5) * 0.5

	local remaining2 = 1 - remaining
	local v5 = TitlePoses.View[v4.id] or 1
	local product = 13.4 / (1 - remaining2) * 0.98 * v5
	local v6 = 2 * product * 0.268
	local vector3 = Vector3.new(
		0,
		(v5 > 1 and 1.12 or 1) * 3.25
			+ (TitlePoses.Float[v4.id] or 0) * 0.5
			+ ((TitlePoses.Up or {})[v4.id] or 0)
			- v6 * remaining2 * 0.5,
		0
	)
	v4.cam.CFrame = CFrame.lookAt(
		vector3 + Vector3.new(math.sin(angle) * product, 0.9, -math.cos(angle) * product),
		vector3
	)
	v4.disc.Position = UDim2.fromScale(v * 0.5, 0.5 + (vector3.Y - 0.1) / v6)
	v4.glow.Position = UDim2.fromScale(v * 0.5, (1 - remaining2) * 0.5)
	v4.rays.Position = v4.glow.Position
end

function v4.layout()
	local side = v4.h < 330
	if v4.side == side then return end
	v4.side = side
	button4.holder.AnchorPoint = if side then Vector2.zero else Vector2.new(1, 0)
	button4.holder.Position = if side then UDim2.fromOffset(10, 10) else UDim2.new(1, -12, 0, 56)
	v4.vp.Size = if side then UDim2.fromScale(0.47, 1) else UDim2.fromScale(1, 1)
	v4.shade.Visible = not side
	h.root.Position = if side then UDim2.new(0.72, 0, 0, 50) else UDim2.new(0.5, 0, 1, -170)
	h.root.Size = if side then UDim2.new(0.52, -12, 0, 56) else UDim2.new(1, -24, 0, 60)
	label2.Position = if side then UDim2.new(0.46, 6, 0, 104) else UDim2.new(0, 14, 1, -115)
	label2.Size = if side then UDim2.new(0.54, -18, 0, 46) else UDim2.new(1, -28, 0, 42)
	label2.TextWrapped = true
	guiObject3.Position = if side then UDim2.new(0.46, 14, 0, 14) else UDim2.fromOffset(16, 12)
	frame6.Position = if side then UDim2.new(0.73, 0, 1, -14) else UDim2.new(0.5, 0, 1, -16)
	frame6.Size = if side then UDim2.new(0.54, -32, 0, 54) else UDim2.new(1, -32, 0, 54)
	button2.holder.Position = if side then UDim2.new(0.73, 0, 1, -16) else UDim2.new(0.5, 0, 1, -18)
	button2.holder.Size = if side then UDim2.new(0.54, -28, 0, 58) else UDim2.new(1, -32, 0, 56)
	button2.setText(button2.said or "EQUIP")
end

local valuesByKey2 = {}
local v5
local fn
local function fn2() end
function v3.cards0()
	for _, ach in ipairs(TitleConfig.Achievements) do
		local title = ach.Title
		local title2 = TitleConfig.Title(title)
		local card = new("TextButton", {
			Name = title,
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.new(
				1,
				0,
				0,
				if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then 56 else 48
			),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, scrollingFrame2)
		corner(card, 10)
		local bg = vgrad(card, rgb(46, 52, 76), rgb(36, 41, 62))
		local cs = new(
			"UIStroke",
			{ Thickness = 2, Color = rgb(20, 24, 38), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
			card
		)
		card:SetAttribute("NoUIFeedback", true)
		local ic = new("ImageLabel", {
			Name = "Gem",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 25, 0.5, 0),
			Size = UDim2.fromOffset(34, 34),
			BackgroundTransparency = 1,
			Image = "rbxassetid://102641367288932",
			ImageRectSize = Vector2.new(128, 128),
			ZIndex = 6,
		}, card)
		iconOf(ic, title)
		local lock = lockIcon(card, 17, 7, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 36, 0.5, 9),
			Visible = false,
		})
		local name, ns = lightTitle(card, title, 25, {
			Position = UDim2.fromOffset(54, 0),
			Size = UDim2.new(1, -128, 1, 0),
			ZIndex = 6,
		})
		local nums = label(card, "", 15, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(104, 22),
			TextXAlignment = Enum.TextXAlignment.Right,
			TextColor3 = rgb(158, 168, 200),
			ZIndex = 6,
		})
		local check = checkIcon(card, 26, 6, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Visible = false,
		})
		local newP = pill(card, "NEW", { rgb(255, 96, 96), rgb(214, 28, 40) }, 16, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(46, 21),
			Visible = false,
		})
		card.MouseButton1Click:Connect(function()
			if v5 ~= title then
				v5 = title
				UIFeedback.Play("Click")
				fn()
			end
		end)
		card.MouseEnter:Connect(function()
			if v5 ~= title and UIKit.mouseHover() then
				cs.Color = rgb(120, 130, 176)
			end
		end)
		card.MouseLeave:Connect(function()
			if v5 ~= title then
				cs.Color = if equipped() == title then rgb(255, 210, 60) else rgb(20, 24, 38)
			end
		end)
		valuesByKey2[title] = {
			card = card,
			bg = bg,
			cs = cs,
			ic = ic,
			lock = lock,
			name = name,
			ns = ns,
			nums = nums,
			check = check,
			newP = newP,
			ach = ach,
			find = string.lower(title2.Text .. " " .. title .. " " .. title2.Style),
		}
		v3.breathe()
	end
end

local function statusOf(key: string): string?
	local value = valuesByKey2[key]
	local entry2 = entry(value.ach.Id)
	if not entry2 then return nil end
	if equipped() == key then
		return "equipped"
	end
	if set[key] then return "owned" end
	if entry2.s == "soon" then return "soon" end
	return "locked"
end
local dict4 = { equipped = 1, owned = 1, locked = 2, soon = 3 }
do
	local list3 = {}
	local dict5 = {}

	local id = workspace:GetAttribute("Dimension") == "Corruption" and "Realm2" or "Realm1"
	function v3.secs0()
		for i, section in ipairs(TitleConfig.Sections) do
			local box = new("Frame", {
				Name = "Box_" .. section.Id,
				LayoutOrder = if section.Id == "Exclusive" then 0 elseif section.Id == id then 1 else i + 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = white,
				BorderSizePixel = 0,
				ZIndex = 4,
			}, scrollingFrame2)
			corner(box, 14)
			vgrad(box, section.Color[2]:Lerp(rgb(16, 14, 28), 0.62), rgb(20, 18, 34))
			local uiStroke = new("UIStroke", {
				Thickness = 2,
				Color = section.Color[1],
				Transparency = 0.35,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}, box)
			new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 0.75) }, uiStroke)
			new("UIPadding", {
				PaddingTop = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 7),
				PaddingLeft = UDim.new(0, 7),
				PaddingRight = UDim.new(0, 7),
			}, box)
			new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, box)
			local hd = new("TextButton", {
				Name = "Sec_" .. section.Id,
				Text = "",
				AutoButtonColor = false,
				Size = UDim2.new(
					1,
					0,
					0,
					if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then 44 else 38
				),
				BackgroundColor3 = white,
				BorderSizePixel = 0,
				LayoutOrder = -1,
				ZIndex = 5,
			}, box)
			corner(hd, 10)
			vgrad(hd, section.Color[1], section.Color[2])
			new("UIStroke", { Thickness = 2.5, Color = ink, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, hd)
			hd:SetAttribute("NoUIFeedback", true)
			label(hd, section.Text, 22, {
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.fromOffset(14, 0),
				Size = UDim2.new(1, -130, 1, -7),
				ZIndex = 6,
			})
			local cnt = label(hd, "", 19, {
				TextXAlignment = Enum.TextXAlignment.Right,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -42, 0, 0),
				Size = UDim2.new(0, 90, 1, -7),
				ZIndex = 6,
			})
			local sign = label(hd, "-", 26, {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -10, 0, -1),
				Size = UDim2.new(0, 22, 1, -7),
				ZIndex = 6,
			})
			hd.MouseButton1Click:Connect(function()
				dict5[i] = not dict5[i]
				UIFeedback.Play("Click")
				fn()
			end)

			local frame = new("Frame", {
				Name = "Have",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 14, 1, -4),
				Size = UDim2.new(1, -28, 0, 4),
				BackgroundColor3 = rgb(10, 8, 18),
				BackgroundTransparency = 0.45,
				BorderSizePixel = 0,
				ZIndex = 6,
			}, hd)
			corner(frame, 2)
			local got = new("Frame", {
				Size = UDim2.fromScale(0, 1),
				BackgroundColor3 = white,
				BorderSizePixel = 0,
				ZIndex = 7,
			}, frame)
			corner(got, 2)
			list3[i] = { hd = hd, cnt = cnt, sign = sign, box = box, got = got }
		end
		for _, value in pairs(valuesByKey2) do
			value.card.Parent = list3[TitleConfig.SectionOf(value.ach)].box
			value.name.Size = UDim2.new(1, -128, 1, -18)
			value.name.Position = UDim2.fromOffset(54, 1)
			value.how = label(value.card, value.ach.Name, 14, {
				TextXAlignment = Enum.TextXAlignment.Left,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 55, 1, -4),
				Size = UDim2.new(1, -170, 0, 16),
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = rgb(176, 172, 206),
				ZIndex = 6,
			})
			if #value.ach.Name > 27 then
				value.how.Text = value.ach.Name:gsub("%s*%b()$", "")
				value.how.TextSize = if #value.how.Text > 27 then 12 else 14
			end
			local backgroundColor = backgroundColors[TitleConfig.Title(value.ach.Title).Style] or white
			local tint = new("Frame", {
				Name = "Tint",
				Size = UDim2.new(0, 130, 1, 0),
				BackgroundColor3 = backgroundColor,
				BorderSizePixel = 0,
				ZIndex = 5,
			}, value.card)
			corner(tint, 10)
			new("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.62),
					NumberSequenceKeypoint.new(0.5, 0.88),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}, tint)
			value.tint = tint
		end
	end
	local colorSequences = {
		plain = ColorSequence.new(rgb(46, 52, 76), rgb(36, 41, 62)), sel = ColorSequence.new(rgb(74, 82, 122), rgb(56, 62, 96)),
		worn = ColorSequence.new(rgb(150, 108, 34), rgb(98, 66, 20)), off = ColorSequence.new(rgb(35, 39, 57), rgb(29, 32, 48)),
	}

	fn = function()
		if not v3.built then return end
		v4.layout()
		local equipped2 = equipped()
		if not v5 or not statusOf(v5) then
			v5 = equipped2
			if not v5 then
				for k in pairs(set2) do
					if set[k] then
						v5 = k
						break
					end
				end
			end

			if not v5 then
				for _, achievement in ipairs(TitleConfig.Achievements) do
					if set[achievement.Title] then
						v5 = achievement.Title
						break
					end
				end
			end

			if not v5 then
				for _, achievement in ipairs(TitleConfig.Achievements) do
					if statusOf(achievement.Title) then
						v5 = achievement.Title
						break
					end
				end
			end
		end

		local v = false
		local counts = {}
		local counts2 = {}
		local sectionSet = {}
		for k, value in pairs(valuesByKey2) do
			local status = statusOf(k)
			local isLocked = status == "locked" or status == "soon"
			local flag = status ~= nil
				and not (state.mine and isLocked)
				and (state.text == "" or string.find(value.find, state.text, 1, true) ~= nil)
			local section = TitleConfig.SectionOf(value.ach)
			if status then
				counts2[section] = (counts2[section] or 0) + 1
				if not isLocked then counts[section] = (counts[section] or 0) + 1 end
			end
			if flag then sectionSet[section] = true end
			value.card.Visible = flag and (not dict5[section] or state.text ~= "")
			v = v or flag
			if status then
				local title = TitleConfig.Title(k)
				value.card.LayoutOrder = dict4[status] * 1000
					+ (value.ach.Kind == "playtime" and 0 or (10 - TitleConfig.Styles[title.Style].Rank) * 40)
					+ (value.ach.Order or 0)
				value.how.TextTransparency = if isLocked then 0.15 else 0.3
				value.tint.Visible = not isLocked
				local flag2 = k == v5
				local lock, ic = value.lock, value.ic
				lock.Visible = isLocked
				ic.ImageTransparency = if isLocked then 0.62 else 0
				local name, ns = value.name, value.ns
				name.TextTransparency = if isLocked then 0.3 else 0
				ns.Transparency = if isLocked then 0.45 else 0
				value.check.Visible = status == "equipped"
				value.newP.Visible = set2[k] == true and status == "owned"
				value.nums.Text = if status == "soon" then "SOON"
					elseif isLocked and k == "VIP" then "VIP PASS"
					elseif isLocked then numbersText(value.ach, entry(value.ach.Id))
					else ""
				value.bg.Color = if status == "equipped" then colorSequences.worn
					elseif flag2 then colorSequences.sel
					elseif isLocked then colorSequences.off
					else colorSequences.plain
				value.cs.Color = if flag2 then white
					elseif status == "equipped" then rgb(255, 210, 60)
					else rgb(20, 24, 38)
				value.cs.Thickness = if flag2 then 2.5 else 2
			end
		end
		guiObject2.Visible = not v
		for i, item in ipairs(list3) do
			item.box.Visible = sectionSet[i] == true
				and not (TitleConfig.Sections[i].Id == "Exclusive" and (counts[i] or 0) == 0)
			item.got.Size = UDim2.fromScale(if (counts2[i] or 0) > 0 then (counts[i] or 0) / counts2[i] else 0, 1)
			item.cnt.Text = (counts[i] or 0) .. " / " .. (counts2[i] or 0)
			item.sign.Text = dict5[i] and state.text == "" and "+" or "-"
		end
		local shown = v5
		if shown ~= v4.shown then
			v4.shown = shown
			h:SetTitle(shown)
			v4.want = os.clock()
		end

		local kind = shown and statusOf(shown)
		local v6 = shown and TitleConfig.ForTitle(shown)
		local title = shown and TitleConfig.Title(shown)
		guiObject3.Text = if title then string.upper(TitleConfig.Styles[title.Style].Label) else ""
		guiObject3.TextColor3 = title and backgroundColors[title.Style] or white
		local text = shown and TitleAuras.Has(shown) and "Signature aura" or nil
		if not shown then
			label2.Text = ""
		elseif kind == "equipped" then
			label2.Text = "Equipped" .. (if text then "  ·  " .. text else "")
		elseif kind == "owned" then
			label2.Text = "Owned" .. (if text then "  ·  " .. text else "")
		elseif kind == "soon" then
			label2.Text = v6.Name .. "  ·  Coming soon"
		else
			label2.Text = v6.Name
		end
		if kind == "equipped" then
			label2.TextColor3 = rgb(255, 222, 120)
		elseif kind == "owned" then
			label2.TextColor3 = rgb(206, 226, 210)
		else
			label2.TextColor3 = rgb(222, 216, 246)
		end
		frame6.Visible = (kind == "locked" or kind == "soon") and shown ~= "VIP"
		local data3 = v6 and entry(v6.Id)
		if data3 and frame6.Visible then
			guiObject4.Text = kind == "soon" and "Coming soon" or numbersText(v6, data3)
			local clamped = if kind == "soon" or data3.g <= 0 then 0 else math.clamp(data3.p / data3.g, 0, 1)
			frame8.Size, frame8.Visible = UDim2.fromScale(math.max(clamped, 0.05), 1), clamped > 0.001
		end
		button2.holder.Visible = kind == "equipped" or kind == "owned" or shown == "VIP" and kind == "locked"
		button4.holder.Visible = (shown == "Owner" or shown == "VIP") and (kind == "equipped" or kind == "owned")

		local isEquipped = kind == "equipped" or kind == "owned"
		local v7 = if v4.side then 10 else 56
		if button4.holder.Visible then v7 += 46 end
		local xOffset = functions.put(
			data2,
			isEquipped and require(Shared:WaitForChild("TitleFaces")).Has(shown),
			LocalPlayer:GetAttribute("TitleFace") ~= false,
			if v4.side then 10 else 12,
			v7
		)
		functions.put(
			data,
			isEquipped and require(Shared:WaitForChild("TitleWalks"))[shown] ~= nil,
			LocalPlayer:GetAttribute("TitleWalk") ~= false,
			xOffset,
			v7
		)

		button4.setText(if shown == "VIP" then LocalPlayer:GetAttribute("TitleLook") == "Classic" and "IDLE: CROWN" or "IDLE: THRONE" else LocalPlayer:GetAttribute("TitleLook") == "Classic" and "LOOK: CLASSIC" or "LOOK: THRONE")
		if kind == "locked" then
			button2.said = "GET VIP"
		elseif kind == "equipped" then
			button2.said = v4.side and "TAKE OFF" or "EQUIPPED  ·  TAKE OFF"
		else
			button2.said = "EQUIP"
		end
		button2.setColors(if kind == "equipped" or kind == "locked" then UIKit.C.Yellow else UIKit.C.Green)
		button2.setText(button2.said)
		frame2.Visible = next(set2) ~= nil
		task.defer(updateActive)
	end
end
button3.hit.Activated:Connect(function()
	if v5 then
		UIFeedback.Play("Click")
		v4.fromMenu()
		fn2(v5)
	end
end)
textBox:GetPropertyChangedSignal("Text"):Connect(function()
	local text = string.lower((textBox.Text:gsub("^%s+", ""):gsub("%s+$", "")))
	if text == state.text then return end
	state.text = text
	scrollingFrame2.CanvasPosition = Vector2.zero
	fn()
end)
textBox.Focused:Connect(function()
	stroke2.Color = rgb(150, 170, 255)
end)
textBox.FocusLost:Connect(function()
	stroke2.Color = rgb(70, 78, 108)
end)
button.hit.Activated:Connect(function()
	state.mine = not state.mine
	UIFeedback.Play("Click")
	button.setColors(if state.mine then UIKit.C.Purple else UIKit.C.Grey)
	scrollingFrame2.CanvasPosition = Vector2.zero
	fn()
end)

RunService.RenderStepped:Connect(function(dt)
	if not debounce or currentKind ~= "Titles" or v5 == nil then
		if v4.id then v4.clear() end
		return
	end
	local id = v5 == "VIP" and "VIPShow" or TitleConfig.LookOf(LocalPlayer, v5)
	if v4.id ~= id and os.clock() - v4.want > (if v4.id then 0.09 else 0.16) then
		v4.build(id, v5)
	end
	if v4.id then v4.step(dt) end
end)

local debounce2 = false
local lastTime = 0
local callback
local function request(p: string, p2: string?)
	if debounce2 or os.clock() - lastTime < 0.35 then return end
	debounce2 = true
	lastTime = os.clock()
	task.spawn(function()
		local success, result = pcall(function() return Achievements:InvokeServer(p, p2) end)
		debounce2 = false
		if success and type(result) == "table" then
			decode(if type(result.state) == "string" then result.state else nil)
			callback()
		end
	end)
end
button4.hit.Activated:Connect(function()
	request("Look", LocalPlayer:GetAttribute("TitleLook") == "Classic" and "Throne" or "Classic")
end)
LocalPlayer:GetAttributeChangedSignal("TitleLook"):Connect(function()
	if debounce then callback() end
end)
data.hit.Activated:Connect(function()
	UIFeedback.Play("Click")
	request("Walk", LocalPlayer:GetAttribute("TitleWalk") == false and "On" or "Off")
end)
LocalPlayer:GetAttributeChangedSignal("TitleWalk"):Connect(function()
	if debounce then callback() end
end)
data2.hit.Activated:Connect(function()
	UIFeedback.Play("Click")
	request("Face", LocalPlayer:GetAttribute("TitleFace") == false and "On" or "Off")
end)
LocalPlayer:GetAttributeChangedSignal("TitleFace"):Connect(function()
	if debounce then callback() end
end)
button2.hit.Activated:Connect(function()
	local v = v5
	if not v then return end
	local status = statusOf(v)
	if status == "equipped" then
		request("Unequip")
		return
	end
	if status == "owned" then
		request("Equip", v)
		return
	end
	if status == "locked" and v == "VIP" then
		UIFeedback.Play("Click")
		if v4.closeMenu then v4.closeMenu() end
		local robuxShopController = script.Parent:FindFirstChild("RobuxShopController")
		local robuxShopApi = robuxShopController and robuxShopController:FindFirstChild("RobuxShopApi")
		if robuxShopApi then
			task.spawn(function() pcall(function() robuxShopApi:Invoke("Open") end) end)
		end
	end
end)
do
	local function refreshTop()
		local count, count2 = 0, 0
		for _, achievement in ipairs(TitleConfig.Achievements) do
			if entry(achievement.Id) then
				count2 += 1
				if set[achievement.Title] then count += 1 end
			end
		end
		guiObject.Text = count .. " / " .. count2 .. (v3.on and "" or " TITLES UNLOCKED")
	end
	callback = function()
		if not v3.built then return end
		refreshAchievements()
		fn()
		refreshTop()
		task.defer(updateActive)
	end
end

local count = 0
do
	local function scrollTarget()
		local v6
		local maxT = -1
		local order = -1
		for k, value in pairs(v.a) do
			local result = TitleConfig.Get(k)
			if result and value.s == "claimed" and set2[result.Title] then
				local t = tonumber(value.t) or 0
				if t > maxT or t == maxT and order < result.Order then
					v6 = k
					maxT = t
					order = result.Order
				end
			end
		end
		if v6 then return v6 end
		local maxValue, order2 = -1, math.huge
		for k, value in pairs(v.a) do
			local result = TitleConfig.Get(k)
			if result and value.s == "locked" and value.g > 0 then
				local ratio = value.p / value.g
				if ratio > maxValue or ratio == maxValue and order2 > result.Order then
					v6 = k
					maxValue = ratio
					order2 = result.Order
				end
			end
		end
		return v6
	end
	local function smartScroll()
		count += 1
		local thisCount = count
		task.spawn(function()
			local lastY, v = -1, 0
			for _ = 1, 30 do
				RunService.RenderStepped:Wait()
				local y = scrollingFrame.AbsoluteCanvasSize.Y
				v = if y > 0 and math.abs(y - lastY) < 0.5 then v + 1 else 0
				lastY = y
				if v >= 2 then
					break
				end
			end
			if thisCount ~= count or not debounce or currentKind ~= "Achievements" then return end
			local key = scrollTarget()
			local value = key and valuesByKey[key]
			if not value then
				scrollingFrame.CanvasPosition = Vector2.zero
				return
			end
			local y = value.row.AbsolutePosition.Y - scrollingFrame.AbsolutePosition.Y + scrollingFrame.CanvasPosition.Y
			local dy = math.max(0, scrollingFrame.AbsoluteCanvasSize.Y - scrollingFrame.AbsoluteWindowSize.Y)
			scrollingFrame.CanvasPosition = Vector2.new(0, math.clamp(y - scrollingFrame.AbsoluteSize.Y * 0.32, 0, dy))

			local rs = value.rs
			rs.Color, rs.Thickness, rs.Transparency = rgb(255, 255, 255), 4, 0
			task.delay(0.7, function()
				if rs.Parent then
					rs.Color = value.tint
					refreshAchievements()
				end
			end)
			updateActive()
		end)
	end
end

local text = "Achievements"
local function setPage(kind: string, _: boolean?)
	currentKind = kind
	scrollingFrame.Visible = kind == "Achievements"
	list2.Visible = kind == "Titles"
	v2.Achievements.setColors(if kind == "Achievements" then UIKit.C.Yellow else UIKit.C.Grey)
	v2.Titles.setColors(if kind == "Titles" then UIKit.C.Purple else UIKit.C.Grey)
	task.defer(updateActive)
end
v2.Achievements.hit.Activated:Connect(function()
	if currentKind ~= "Achievements" then
		UIFeedback.Play("Click")
		text = "Achievements"
		setPage("Achievements")
	end
end)
v2.Titles.hit.Activated:Connect(function()
	if currentKind ~= "Titles" then
		UIFeedback.Play("Click")
		text = "Titles"
		setPage("Titles")
	end
end)

decode()
callback()
LocalPlayer:GetAttributeChangedSignal("AchState"):Connect(function()
	decode()
	callback()
end)

local function hudGap(max: number)
	local value, value2 = 0, max
	local mainHUD = PlayerGui:FindFirstChild("MainHUD")
	if mainHUD and mainHUD:IsA("ScreenGui") and mainHUD.Enabled then
		local leftRail = mainHUD:FindFirstChild("LeftRail")
		local rightRail = mainHUD:FindFirstChild("RightRail")
		if leftRail and leftRail:IsA("GuiObject") and leftRail.Visible then
			value = leftRail.AbsolutePosition.X + leftRail.AbsoluteSize.X
		end
		if rightRail and rightRail:IsA("GuiObject") and rightRail.Visible then
			value2 = rightRail.AbsolutePosition.X
		end
	end

	value = math.clamp(value, 0, max * 0.3)
	value2 = math.clamp(value2, max * 0.7, max)
	return value, value2
end
function v3.set(on: boolean)
	if v3.on == on then return end
	v3.on = on
	if on and UIKit.OnPhone() then
		frame4.Size, button.holder.Position = UDim2.fromOffset(212, 42), UDim2.fromOffset(230, 10)
		scrollingFrame2.Size, guiObject2.Size, frame5.Size = UDim2.new(0, 312, 1, -62), UDim2.fromOffset(300, 30), UDim2.new(1, -336, 1, -20)
	end
	v2.Achievements.holder.Position =
		if on then UDim2.fromOffset(UIKit.P(236, 242), UIKit.P(13, 16)) else UDim2.fromOffset(18, 88)
	v2.Achievements.holder.Size = if on then UDim2.fromOffset(UIKit.P(214, 196), 42) else UDim2.fromOffset(230, 48)
	v2.Titles.holder.Position =
		if on then UDim2.fromOffset(UIKit.P(460, 448), UIKit.P(13, 16)) else UDim2.fromOffset(260, 88)
	v2.Titles.holder.Size = if on then UDim2.fromOffset(UIKit.P(140, 122), 42) else UDim2.fromOffset(170, 48)
	guiObject.Position = if on then UDim2.new(1, -84, 0, 12) else UDim2.new(1, -22, 0, 88)
	guiObject.Size = if on then UDim2.fromOffset(170, 48) else UDim2.fromOffset(360, 48)
	if on then
		guiObject.Text = guiObject.Text:gsub(" TITLES UNLOCKED", "")
	elseif guiObject.Text ~= "" and not guiObject.Text:find("TITLES", 1, true) then
		guiObject.Text = guiObject.Text .. " TITLES UNLOCKED"
	else
		guiObject.Text = guiObject.Text
	end

	local yOffset = if on then 83 else 150
	frame3.Position = UDim2.fromOffset(if on then 12 else 18, yOffset)
	frame3.Size = UDim2.new(1, if on then -24 else -36, 1, -yOffset - (on and 11 or 18))
	for _, value in pairs(valuesByKey) do
		v3.place(value)
	end
	for _, v in pairs(dict) do
		v.frame.Size = UDim2.new(1, 0, 0, if on then 36 else 42)
	end
end
local function fit()
	xOffset = UIKit.P(900, 780)
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local height = GuiService.TopbarInset.Height
	local value, value2 = hudGap(viewportSize.X)
	local x = viewportSize.X - 24
	local y = math.max(160, viewportSize.Y - height - 12)
	local v = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	local v6 = if v then 0.6 else 0.58
	local v7 = if UIKit.OnPhone() then y + 4 else y * (y < 520 and 0.95 or MenuMotion.DesktopFrac(y, 0.78, 1))
	if y < 520 then x *= 0.96 end
	v3.set(y < 520)
	local scale = math.min(1.25, x / xOffset, v7 / 640)
	if y < 520 then scale = math.max(scale, math.min(x / xOffset, v7 / 420, 0.8)) end
	if v or y < 520 then v6 *= 0.85 end
	if scale < v6 then scale = math.min(math.max(scale, v6), x / xOffset) end
	local yOffset = math.clamp(v7 / scale, 420, 640)
	uiScale.Scale = scale
	frame.Size = UDim2.fromOffset(xOffset, yOffset)
	v4.h = if v3.on then yOffset - 74 - 40 else yOffset - 150 - 18 - 20
	local xOffset2 = viewportSize.X / 2
	if value2 - value - 16 >= xOffset * scale then xOffset2 = (value + value2) / 2 end
	frame.Position = UDim2.new(0, xOffset2, 0, height + 6 + math.max(y, yOffset * scale) / 2)
end
fit()
Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	fit()
	task.delay(0.4, fit)
end)
GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit)

local count2 = 0
local lastTime2 = 0
local lastTime3 = 0
local function open()
	if debounce then return end
	if LocalPlayer:GetAttribute("IsThrowing") == true then return end
	if not v3.built then
		if v3.building then return end
		v3.building = true
		v3.rows0()
		v3.cards0()
		v3.secs0()
		v3.built, v3.on = true, nil
		if debounce or LocalPlayer:GetAttribute("IsThrowing") == true then return end
	end
	debounce = true
	lastTime2 = os.clock()
	MenuMotion.Opened("Titles")
	count2 += 1
	pcall(UIFeedback.Open, "IndexOpen")
	fit()
	decode()

	table.clear(set2)
	for k, value in pairs(v.a) do
		local result = TitleConfig.Get(k)
		if result and value.n then set2[result.Title] = true end
	end
	for k in pairs(titleSet) do
		if set[k] then set2[k] = true end
	end
	table.clear(titleSet)
	v5 = nil
	gui.Enabled = true
	callback()
	MenuMotion.PlayOpen(uiScale2, canvasGroup)
	pcall(UIFeedback.Focus, true)
	pcall(UIFeedback.PopText, gui, 0.32)
	scrollingFrame.CanvasPosition = Vector2.zero
	scrollingFrame2.CanvasPosition = Vector2.zero
	setPage(text)
	if next(set2) ~= nil then
		task.spawn(function() pcall(function() Achievements:InvokeServer("Seen") end) end)
	end
	task.delay(0.3, updateActive)
end
local function close(flag: boolean?)
	if not debounce then
		if gui.Enabled and os.clock() - lastTime3 > 0.5 then
			gui.Enabled = false
			pcall(UIFeedback.Focus, false)
		end
		return
	end

	if not flag and os.clock() - lastTime2 < 0.45 then return end
	debounce = false
	lastTime3 = os.clock()
	count2 += 1
	count += 1
	local thisCount = count2
	pcall(UIFeedback.Close)
	pcall(UIFeedback.Focus, false)
	pcall(updateActive)
	MenuMotion.Closed("Titles")
	MenuMotion.PlayClose(uiScale2, canvasGroup, function()
		if debounce or count2 ~= thisCount then return end
		gui.Enabled = false
	end)
end
function v4.closeMenu()
	close()
end
result.hit.Activated:Connect(function() close() end)
MenuMotion.Register("Titles", { gui = gui, close = function() close(true) end })
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") == true then close(true) end
end)
do
	local bindableFunction = new("BindableFunction", { Name = "TitlesApi" }, script)

	local lastTime4 = 0
	function bindableFunction.OnInvoke(kind: string)
		if kind == "Open" then
			open()
		elseif kind == "Close" then
			close()
		elseif kind == "ForceClose" then
			close(true)
		elseif kind == "Toggle" then
			if os.clock() - lastTime4 < 0.4 then return debounce end
			lastTime4 = os.clock()
			if debounce then
				close()
			else
				open()
			end
		end
		return debounce
	end
end

task.delay(15, function()
	if debounce or not v3.built then return end
	pcall(fit)
	pcall(decode)
	pcall(callback)
	task.spawn(function()
		pcall(function() game:GetService("ContentProvider"):PreloadAsync({ gui }) end)
	end)
end)
updateActive()

local NotificationQueue = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("NotificationQueue"))

local screenGui = new("ScreenGui", {
	Name = "TitleUnlockToast",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 10,
	Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)
local frame9 = new("Frame", {
	Name = "Area",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 60),
	Size = UDim2.fromOffset(620, 196),
	BackgroundTransparency = 1,
}, screenGui)
local uiScale3 = new("UIScale", {}, frame9)
local canvasGroup2 = new("CanvasGroup", {
	Name = "Toast",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	GroupTransparency = 1,
}, frame9)
local uiScale4 = new("UIScale", {}, canvasGroup2)
do
	local frame10 = new("Frame", {
		Name = "Backdrop",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 0, 0.94, 0),
		BackgroundColor3 = rgb(16, 10, 34),
		BorderSizePixel = 0,
		ZIndex = 1,
	}, canvasGroup2)
	corner(frame10, 40)
	new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.22, 0.32),
			NumberSequenceKeypoint.new(0.78, 0.32),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, frame10)
end
do
	local parent = label(canvasGroup2, "TITLE UNLOCKED", 28, {
		Size = UDim2.new(1, 0, 0, 34),
		Position = UDim2.fromOffset(0, 12),
		ZIndex = 4,
	})
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 246, 190), rgb(255, 190, 40)) }, parent)
end
local result2 = TitleStyle.Build(canvasGroup2, nil, {
	textSize = 70,
	stroke = 3.6,
	size = UDim2.new(1, -40, 0, 80),
	position = UDim2.new(0.5, 0, 0, 46),
	anchor = Vector2.new(0.5, 0),
	z = 5,
})
local sound = new("Sound", {
	Name = "TitleUnlockSfx",
	SoundId = "rbxassetid://9126073001",
	Volume = 0.7,
}, SoundService)
do
	local sfx = SoundService:FindFirstChild("SFX")
	if sfx and sfx:IsA("SoundGroup") then sound.SoundGroup = sfx end
end

local function openAt(currentTitle: string)
	if LocalPlayer:GetAttribute("IsThrowing") == true then return end
	if not debounce then open() end
	if not debounce then return end
	text = "Titles"
	setPage("Titles")
	if valuesByKey2[currentTitle] then v5 = currentTitle end
	fn()
	local value = valuesByKey2[currentTitle]
	if not value then return end
	task.spawn(function()
		RunService.RenderStepped:Wait()
		RunService.RenderStepped:Wait()
		RunService.RenderStepped:Wait()
		if not debounce or currentKind ~= "Titles" or not value.card.Parent then return end

		local unlockHighlight = value.card:FindFirstChild("UnlockHighlight")
		if unlockHighlight then unlockHighlight:Destroy() end
		local frame = new("Frame", {
			Name = "UnlockHighlight",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 17,
		}, value.card)
		corner(frame, 10)
		local uiStroke = new("UIStroke", {
			Thickness = 3,
			Color = rgb(255, 222, 92),
			Transparency = 0,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, frame)
		TweenService:Create(uiStroke, TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 5, true), {
			Thickness = 6,
			Transparency = 0.4,
		}):Play()
		task.delay(2.5, function()
			if frame.Parent then
				tween(uiStroke, 0.3, { Transparency = 1 })
				task.delay(0.32, function() frame:Destroy() end)
			end
		end)
	end)
end

local count3 = 0
local lastTime4 = 0
local currentTitle
local fn3
UIKit.Button(canvasGroup2, {
	name = "EquipInTitles", size = UDim2.fromOffset(236, 44), position = UDim2.new(0.5, 0, 1, -16), anchor = Vector2.new(0.5, 1),
	colors = UIKit.C.Purple, text = "EQUIP IN TITLES", textSize = 22, z = 6,
	onClick = function()
		local currentTitle2 = currentTitle
		if fn3 then fn3(true, true) end
		if currentTitle2 then openAt(currentTitle2) end
	end,
})

local function toastFitScale(): number
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local v = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	return math.max(math.clamp(math.min(viewportSize.X / 700, viewportSize.Y / 560), 0.55, 1), if v then 0.78 else 0)
		* 0.8
end
do
	local function toastTargetY()
		local globalRankHUD = PlayerGui:FindFirstChild("GlobalRankHUD")
		local v = (globalRankHUD and tonumber(globalRankHUD:GetAttribute("PopupY")) or 44) + 4
		local levelUpPops = PlayerGui:FindFirstChild("LevelUpPops")
		local levelUpPopsFrame = levelUpPops and levelUpPops:FindFirstChildOfClass("Frame")
		local levelUp = levelUpPopsFrame and levelUpPopsFrame:FindFirstChild("LevelUp")

		if levelUp and levelUp:IsA("GuiObject") and levelUp.Visible then
			v = math.max(v, levelUp.AbsolutePosition.Y + GuiService:GetGuiInset().Y + levelUp.AbsoluteSize.Y + 4)
		end
		return v
	end
	local flag = false
	RunService.RenderStepped:Connect(function(dt)
		if not screenGui.Enabled then return end
		if not flag then
			screenGui.Enabled = false
			return
		end
		uiScale3.Scale = toastFitScale()
		local offset = frame9.Position.Y.Offset
		local toastTargetY2 = toastTargetY()
		local yOffset = offset + (toastTargetY2 - offset) * (1 - math.exp(-dt * 14))
		if yOffset < toastTargetY2 then yOffset = toastTargetY2 end
		frame9.Position = UDim2.new(0.5, 0, 0, yOffset)
	end)

	local function showTitle(title: string, callback2)
		count3 += 1
		local thisCount = count3
		local done = false
		currentTitle = title
		result2:SetTitle(title)
		result2:SetActive(true)
		uiScale3.Scale = toastFitScale()
		frame9.Position = UDim2.new(0.5, 0, 0, toastTargetY())
		flag = true
		screenGui.Enabled = true
		uiScale4.Scale = 0.82
		canvasGroup2.GroupTransparency = 1
		tween(canvasGroup2, 0.18, { GroupTransparency = 0 })
		tween(uiScale4, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)
		if os.clock() - lastTime4 > 1 then
			lastTime4 = os.clock()
			sound.TimePosition = 0
			sound:Play()
		end
		local function hide(flag2: boolean?, flag3: boolean?)
			if done then return end
			done = true
			fn3 = nil
			if flag2 then
				if count3 == thisCount then
					flag = false
					screenGui.Enabled = false
					result2:SetActive(false)
				end
				callback2(flag3 == true)
				return
			end
			tween(canvasGroup2, 0.35, { GroupTransparency = 1 })
			task.delay(0.36, function()
				if count3 == thisCount then
					flag = false
					screenGui.Enabled = false
					result2:SetActive(false)
				end
				callback2(flag3 == true)
			end)
		end
		fn3 = hide
		task.delay(3.4, function()
			hide(false, false)
		end)
		return { Hide = hide }
	end

	local titleUnlocked = Remotes:WaitForChild("TitleUnlocked", 30)
	if titleUnlocked then
		titleUnlocked.OnClientEvent:Connect(function(list)
			if type(list) ~= "table" then return end
			for _, title in ipairs(list) do
				if type(title) == "string" and TitleConfig.Titles[title] then
					titleSet[title] = true

					NotificationQueue.Push({
						key = "title:" .. title,
						isValid = function(): boolean return true end,
						show = function(callback2) return showTitle(title, callback2) end,
					})
				end
			end
		end)
	end

	if RunService:IsStudio() then
		local count4 = 0
		LocalPlayer:GetAttributeChangedSignal("DebugTitleToast"):Connect(function()
			local debugTitleToast = LocalPlayer:GetAttribute("DebugTitleToast")
			if type(debugTitleToast) ~= "string" or debugTitleToast == "" then return end
			LocalPlayer:SetAttribute("DebugTitleToast", nil)
			for match in debugTitleToast:gmatch("[^,]+") do
				if TitleConfig.Titles[match] then
					count4 += 1
					NotificationQueue.Push({
						key = "titlepreview:" .. count4, isValid = function(): boolean return true end,
						show = function(callback2) return showTitle(match, callback2) end,
					})
				end
			end
		end)
	end
end

local BoardZone = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BoardZone"))
local GraphicsTier = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("GraphicsTier"))

local statesByPlayer = {}

local newColorSequenceKeypoint = ColorSequenceKeypoint.new
local byLbRank = {
	[1] = {
		seq = ColorSequence.new({
			newColorSequenceKeypoint(0, rgb(255, 246, 190)),
			newColorSequenceKeypoint(0.45, rgb(255, 214, 72)),
			newColorSequenceKeypoint(1, rgb(232, 150, 20)),
		}),
		rot = 90,
		stroke = rgb(86, 46, 0),
	},
	[2] = {
		seq = ColorSequence.new({
			newColorSequenceKeypoint(0, rgb(250, 252, 255)),
			newColorSequenceKeypoint(0.55, rgb(214, 222, 236)),
			newColorSequenceKeypoint(1, rgb(160, 172, 196)),
		}),
		rot = 90,
		stroke = rgb(30, 36, 56),
	},
	[3] = {
		seq = ColorSequence.new({
			newColorSequenceKeypoint(0, rgb(250, 190, 128)),
			newColorSequenceKeypoint(0.55, rgb(214, 132, 70)),
			newColorSequenceKeypoint(1, rgb(160, 84, 36)),
		}),
		rot = 90,
		stroke = rgb(56, 24, 6),
	},
}
local function lbRankOf(instance): number?
	local globalLBRank = instance:GetAttribute("GlobalLBRank")
	if type(globalLBRank) == "number" and globalLBRank >= 1 and globalLBRank <= 3 then
		return math.floor(globalLBRank)
	end
	return nil
end
local function applyLB(state, lbRank: number?)
	if state.lbRank == lbRank then return end
	state.lbRank = lbRank
	if state.lbShine then
		state.lbShine:Cancel()
		state.lbShine = nil
	end
	if not lbRank then return end
	local entry2 = byLbRank[lbRank]
	state.lb.Text = "#" .. lbRank .. " Global Leaderboard"
	state.lbGrad.Color = entry2.seq
	state.lbGrad.Rotation = entry2.rot
	state.lbGrad.Offset = Vector2.new(0, 0)
	state.lbStroke.Color = entry2.stroke
end

v3.l2 = {
	H = 0.42,
	style = {
		[1] = {
			seq = ColorSequence.new({
				newColorSequenceKeypoint(0, rgb(250, 232, 255)),
				newColorSequenceKeypoint(0.4, rgb(214, 132, 255)),
				newColorSequenceKeypoint(1, rgb(132, 50, 240)),
			}),
			stroke = rgb(38, 4, 78),
		},
		[2] = {
			seq = ColorSequence.new({
				newColorSequenceKeypoint(0, rgb(246, 244, 255)),
				newColorSequenceKeypoint(0.5, rgb(190, 184, 246)),
				newColorSequenceKeypoint(1, rgb(128, 116, 214)),
			}),
			stroke = rgb(28, 22, 70),
		},
		[3] = {
			seq = ColorSequence.new({
				newColorSequenceKeypoint(0, rgb(255, 214, 236)),
				newColorSequenceKeypoint(0.5, rgb(226, 118, 176)),
				newColorSequenceKeypoint(1, rgb(150, 50, 112)),
			}),
			stroke = rgb(58, 8, 40),
		},
	},
}
function v3.l2:apply()
	local realm2LBRank = self.owner:GetAttribute("Realm2LBRank")
	if type(realm2LBRank) == "number" and realm2LBRank >= 1 and realm2LBRank <= 3 then
		self.l2Rank = math.floor(realm2LBRank)
	else
		self.l2Rank = nil
	end
	if not self.l2Rank then return end
	if not self.l2 then
		self.l2 = new("TextLabel", {
			Name = "Realm2LB",
			BackgroundTransparency = 1,
			Font = Enum.Font.FredokaOne,
			TextScaled = true,
			TextColor3 = white,
			Text = "",
			ZIndex = 10,
			Visible = false,
		}, self.bb)
		self.l2Stroke = new(
			"UIStroke",
			{ Color = ink, Thickness = 1.5, LineJoinMode = Enum.LineJoinMode.Round },
			self.l2
		)
		self.l2Grad = new("UIGradient", { Rotation = 90 }, self.l2)
	end
	local entry2 = v3.l2.style[self.l2Rank]
	self.l2.Text = "#" .. self.l2Rank .. " Realm II Leaderboard"
	self.l2Grad.Color, self.l2Stroke.Color = entry2.seq, entry2.stroke
end

local bySpRank = {
	[1] = {
		text = "Top Supporter",
		seq = ColorSequence.new({
			newColorSequenceKeypoint(0, rgb(226, 255, 255)),
			newColorSequenceKeypoint(0.5, rgb(110, 236, 255)),
			newColorSequenceKeypoint(1, rgb(40, 176, 230)),
		}),
		stroke = rgb(6, 48, 72),
	},
	[2] = {
		text = "Royal Supporter",
		seq = ColorSequence.new({
			newColorSequenceKeypoint(0, rgb(255, 246, 190)),
			newColorSequenceKeypoint(0.5, rgb(255, 210, 70)),
			newColorSequenceKeypoint(1, rgb(226, 146, 20)),
		}),
		stroke = rgb(86, 46, 0),
	},
	[3] = {
		text = "Elite Supporter",
		seq = ColorSequence.new({
			newColorSequenceKeypoint(0, rgb(240, 214, 255)),
			newColorSequenceKeypoint(0.5, rgb(190, 128, 255)),
			newColorSequenceKeypoint(1, rgb(132, 70, 220)),
		}),
		stroke = rgb(40, 12, 70),
	},
}
local function spRankOf(owner): number?
	local lbTop_Support = owner:GetAttribute("LBTop_Support")
	if type(lbTop_Support) == "number" and lbTop_Support >= 1 and lbTop_Support <= 3 then
		return math.floor(lbTop_Support)
	end
	return nil
end
local function applySP(state, spRank: number?)
	state.spRank = spRank
	if not spRank or not state.sp then return end
	local entry2 = bySpRank[spRank]
	state.sp.Text = entry2.text
	state.spGrad.Color = entry2.seq
	state.spGrad.Rotation = 90
	state.spStroke.Color = entry2.stroke
end

local byTpRank = {
	[1] = {
		seq = ColorSequence.new({
			newColorSequenceKeypoint(0, rgb(232, 255, 214)),
			newColorSequenceKeypoint(0.5, rgb(126, 246, 118)),
			newColorSequenceKeypoint(1, rgb(38, 186, 96)),
		}),
		stroke = rgb(6, 58, 30),
	},
	[2] = {
		seq = ColorSequence.new({
			newColorSequenceKeypoint(0, rgb(222, 255, 240)),
			newColorSequenceKeypoint(0.5, rgb(126, 232, 192)),
			newColorSequenceKeypoint(1, rgb(44, 160, 134)),
		}),
		stroke = rgb(6, 50, 46),
	},
	[3] = {
		seq = ColorSequence.new({
			newColorSequenceKeypoint(0, rgb(246, 255, 206)),
			newColorSequenceKeypoint(0.5, rgb(204, 226, 104)),
			newColorSequenceKeypoint(1, rgb(132, 162, 40)),
		}),
		stroke = rgb(42, 52, 8),
	},
}
local function tpRankOf(owner): number?
	local lbTop_Time = owner:GetAttribute("LBTop_Time")
	return if type(lbTop_Time) == "number" and lbTop_Time >= 1 and lbTop_Time <= 3 then math.floor(lbTop_Time) else nil
end
local function applyTP(state, tpRank: number?)
	state.tpRank = tpRank
	if not tpRank or not state.tp then return end
	local entry2 = byTpRank[tpRank]
	state.tp.Text = "#" .. tpRank .. " Total Playtime"
	state.tpGrad.Color = entry2.seq
	state.tpGrad.Rotation = 90
	state.tpStroke.Color = entry2.stroke
end

local kind
local function titleOf(instance)
	if instance == LocalPlayer and kind then return kind end
	local title = instance:GetAttribute("Title")
	return if type(title) == "string" and TitleConfig.Titles[title] then title else nil
end
local function modelOf(player)
	if player:IsA("Player") then return player.Character end
	return player
end

local function headTop(auraModel, head)
	local halfY = head.Size.Y / 2
	for _, accessory in ipairs(auraModel:GetChildren()) do
		if accessory:IsA("Accessory") then
			local handle = accessory:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") then
				local found = false
				for _, attachment in ipairs(handle:GetChildren()) do
					if attachment:IsA("Attachment") and head:FindFirstChild(attachment.Name) then
						found = true
						break
					end
				end

				if found then
					local cframe, size = handle.CFrame, handle.Size
					local midpoint = 0.5
						* (
							math.abs(cframe.RightVector.Y) * size.X
							+ math.abs(cframe.UpVector.Y) * size.Y
							+ math.abs(cframe.LookVector.Y) * size.Z
						)
					local y = handle.Position.Y + midpoint - head.Position.Y
					halfY = math.max(halfY, math.min(y, head.Size.Y / 2 + 2.2))
				end
			end
		end
	end
	return halfY
end
local function layoutTag(data)
	local roleHeight = if data.badge then 0.64 else 0
	local v = roleHeight + (if data.hasTitle then 0.84 else 0)
	local v6 = if data.lbRank then 0.42 else 0
	local sum = v6 + (if data.l2Rank then v3.l2.H else 0)
	local v7 = if data.spRank then 0.32 else 0
	local v8 = if data.showName then 0.48 else 0
	local v9 = if data.tpRank then 0.32 else 0
	local clamped = math.max(v + sum + v7 + v9 + v8, 0.01)
	local grow = data.grow or 1
	data.bb.Size = UDim2.fromScale(7.2 * grow, clamped * grow)
	data.bb.StudsOffsetWorldSpace = Vector3.new(0, 0.3 + clamped * grow / 2, 0)
	data.bb.StudsOffset = Vector3.new(0, 0, 0.6)
	data.h.root.Visible = data.hasTitle == true
	data.h.root.Size = UDim2.fromScale(1, (v - roleHeight) / clamped)
	data.h.root.Position = UDim2.fromScale(0, roleHeight / clamped)
	if data.badge then data.badge.Size = UDim2.fromScale(1, roleHeight / clamped) end
	data.lb.Visible = data.lbRank ~= nil
	data.lb.Size = UDim2.fromScale(1, v6 / clamped * 0.9)
	data.lb.Position = UDim2.fromScale(0, (v + v6 * 0.04) / clamped)
	if data.l2 then
		local l2 = data.l2
		l2.Visible = data.l2Rank ~= nil
		l2.Size = UDim2.fromScale(1, v3.l2.H / clamped * 0.9)
		l2.Position = UDim2.fromScale(0, (v + v6 + v3.l2.H * 0.04) / clamped)
	end
	if data.sp then
		local sp = data.sp
		sp.Visible = data.spRank ~= nil
		sp.Size = UDim2.fromScale(1, v7 / clamped * 0.88)
		sp.Position = UDim2.fromScale(0, (v + sum + v7 * 0.06) / clamped)
	end
	if data.tp then
		local tp = data.tp
		tp.Visible = data.tpRank ~= nil
		tp.Size = UDim2.fromScale(1, v9 / clamped * 0.88)
		tp.Position = UDim2.fromScale(0, (v + sum + v7 + v9 * 0.06) / clamped)
	end
	data.name.Visible = data.showName
	data.name.Size = UDim2.fromScale(1, 0.48 / clamped * 0.92)
	data.name.Position = UDim2.fromScale(0, (v + sum + v7 + v9) / clamped)
end
local function restoreName(state)
	if state.hum and state.oldDisplay ~= nil and state.hum.Parent then
		state.hum.DisplayDistanceType = state.oldDisplay
	end
	state.oldDisplay = nil
end
local function syncTag(state)
	local title = titleOf(state.owner)
	local role = state.owner:GetAttribute("StilleRole")
	if role ~= state.role then
		if state.badge then state.badge:Destroy() end
		state.role = role
		state.badge = require(Shared:WaitForChild("RoleBadge"))(state.bb, role)
	end
	if title == "Owner" or title == "Admin" then title = nil end
	local auraModel = modelOf(state.owner)
	local head = auraModel and auraModel:FindFirstChild("Head")
	local humanoid = auraModel and auraModel:FindFirstChildOfClass("Humanoid")
	if state.hum ~= humanoid then
		restoreName(state)
		state.hum = humanoid
		if humanoid then
			table.insert(state.conns, humanoid.Died:Connect(function()
				if state.aura then
					state.aura:Destroy(true)
					state.aura = nil
				end
			end))
		end
	end
	if head and head:IsA("BasePart") then
		local humanoidRootPart = auraModel:FindFirstChild("HumanoidRootPart")
		local parent = if humanoidRootPart and humanoidRootPart:IsA("BasePart") then humanoidRootPart else head
		local att = state.att
		if not att or att.Parent ~= parent then
			if att then att:Destroy() end
			att = new("Attachment", { Name = "TitleAnchor" }, parent)
			state.att = att
		end
		local baseY = headTop(auraModel, head)
		if parent ~= head then baseY += parent.CFrame:PointToObjectSpace(head.Position).Y end
		att.Position = Vector3.new(0, baseY, 0)
		state.baseY = baseY
	end
	state.bb.Adornee = state.att
	if state.h.titleId ~= title then state.h:SetTitle(title) end
	state.hasTitle = title ~= nil
	applyLB(state, lbRankOf(state.owner))
	v3.l2.apply(state)
	applySP(state, spRankOf(state.owner))
	applyTP(state, tpRankOf(state.owner))
	local flag = title ~= nil or state.badge ~= nil
		or state.lbRank ~= nil
		or state.l2Rank ~= nil
		or state.spRank ~= nil
		or state.tpRank ~= nil
	local flag2 = state.owner == LocalPlayer
	state.showName = flag and not flag2 and humanoid ~= nil
	if humanoid then state.name.Text = humanoid.DisplayName end

	if state.showName and humanoid then
		if state.oldDisplay == nil then state.oldDisplay = humanoid.DisplayDistanceType end
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	else
		restoreName(state)
	end

	layoutTag(state)

	local flag3 = state.owner == LocalPlayer and (LocalPlayer:GetAttribute("ThrowMode") or "idle") ~= "idle"
	state.bb.Enabled = flag and not flag3 and state.att ~= nil and state.att.Parent ~= nil

	local title2 = title and TitleConfig.Title(title)
	state.bb.Brightness = if title2 and title2.Style == "Owner" then 1.9 else 1

	local auraTitle = title == "VIP" and state.owner == LocalPlayer and kind == "VIP" and "VIPShow"
		or TitleConfig.LookOf(state.owner, title)
	local v = auraTitle ~= nil
		and TitleAuras.Has(auraTitle)
		and auraModel ~= nil
		and head ~= nil
		and humanoid ~= nil
		and humanoid.Health > 0
	if state.aura and (not v or state.auraModel ~= auraModel or state.auraTitle ~= auraTitle) then
		state.aura:Destroy(state.auraModel == auraModel)
		state.aura = nil
	end
	if v and not state.aura then
		state.aura = TitleAuras.Attach(auraModel, auraTitle)
		state.auraModel = auraModel
		state.auraTitle = auraTitle
	end
end
local function removeTag(instance)
	local state = statesByPlayer[instance]
	if not state then return end
	for _, conn in ipairs(state.conns) do
		conn:Disconnect()
	end
	if state.aura then
		state.aura:Destroy(false)
		state.aura = nil
	end
	if state.lbShine then
		state.lbShine:Cancel()
		state.lbShine = nil
	end
	restoreName(state)
	if state.att then state.att:Destroy() end
	state.h:Destroy()
	state.bb:Destroy()
	statesByPlayer[instance] = nil
end
local function addTag(player)
	if statesByPlayer[player] then return end
	local v = if player:IsA("Player") then tostring(player.UserId) else player:GetFullName():gsub("%W", "")
	local bb = new(
		"BillboardGui",
		{
			Name = "TitleTag_" .. v,
			Size = UDim2.fromScale(7.2, 0.84),
			MaxDistance = 100,
			LightInfluence = 0,
			AlwaysOnTop = false,
			ResetOnSpawn = false,
			Enabled = false,
			ClipsDescendants = false,
		},
		PlayerGui
	)
	local h = TitleStyle.Build(bb, nil, { textSize = 400, stroke = 2, brackets = true })
	local name = new("TextLabel", {
		Name = "PlayerName",
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextScaled = true,
		TextColor3 = white,
		Text = "",
		ZIndex = 10,
		Visible = false,
	}, bb)
	local nameStroke = new(
		"UIStroke",
		{ Color = rgb(20, 20, 26), Thickness = 1.5, LineJoinMode = Enum.LineJoinMode.Round },
		name
	)
	local lb = new("TextLabel", {
		Name = "GlobalLB",
		BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne,
		TextScaled = true,
		TextColor3 = white,
		Text = "",
		ZIndex = 10,
		Visible = false,
	}, bb)
	local lbStroke = new("UIStroke", { Color = ink, Thickness = 1.5, LineJoinMode = Enum.LineJoinMode.Round }, lb)
	local lbGrad = new("UIGradient", {}, lb)
	local sp = new("TextLabel", {
		Name = "Supporter",
		BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne,
		TextScaled = true,
		TextColor3 = white,
		Text = "",
		ZIndex = 10,
		Visible = false,
	}, bb)
	local spStroke = new("UIStroke", { Color = ink, Thickness = 1.3, LineJoinMode = Enum.LineJoinMode.Round }, sp)
	local spGrad = new("UIGradient", {}, sp)
	local tp = new("TextLabel", {
		Name = "Playtime",
		BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne,
		TextScaled = true,
		TextColor3 = white,
		Text = "",
		ZIndex = 10,
		Visible = false,
	}, bb)
	local tpStroke = new("UIStroke", { Color = ink, Thickness = 1.3, LineJoinMode = Enum.LineJoinMode.Round }, tp)
	local tpGrad = new("UIGradient", {}, tp)
	local state = {
		bb = bb, h = h, name = name, nameStroke = nameStroke, owner = player, att = nil, hum = nil, conns = {}, showName = false, oldDisplay = nil,
		lb = lb, lbStroke = lbStroke, lbGrad = lbGrad, lbRank = nil, lbShine = nil, hasTitle = false, sp = sp, spStroke = spStroke, spGrad = spGrad,
		spRank = nil, tp = tp, tpStroke = tpStroke, tpGrad = tpGrad, tpRank = nil,
	}
	statesByPlayer[player] = state
	table.insert(state.conns, player:GetAttributeChangedSignal("StilleRole"):Connect(function()
		syncTag(state)
	end))
	table.insert(state.conns, player:GetAttributeChangedSignal("Title"):Connect(function()
		syncTag(state)
	end))
	table.insert(state.conns, player:GetAttributeChangedSignal("TitleLook"):Connect(function()
		syncTag(state)
	end))
	table.insert(state.conns, player:GetAttributeChangedSignal("GlobalLBRank"):Connect(function()
		syncTag(state)
	end))
	table.insert(state.conns, player:GetAttributeChangedSignal("Realm2LBRank"):Connect(function()
		syncTag(state)
	end))
	table.insert(state.conns, player:GetAttributeChangedSignal("LBTop_Support"):Connect(function()
		syncTag(state)
	end))
	table.insert(state.conns, player:GetAttributeChangedSignal("LBTop_Time"):Connect(function()
		syncTag(state)
	end))
	if player:IsA("Player") then
		table.insert(state.conns, player.CharacterRemoving:Connect(function()
			if state.aura then
				state.aura:Destroy(false)
				state.aura = nil
			end
		end))
		table.insert(state.conns, player.CharacterAdded:Connect(function(character)
			character:WaitForChild("Head", 10)
			syncTag(state)
			task.delay(1.5, function()
				if statesByPlayer[player] == state then syncTag(state) end
			end)
		end))
	else
		table.insert(state.conns, player.AncestryChanged:Connect(function()
			if not player:IsDescendantOf(Workspace) then removeTag(player) end
		end))
	end
	local model = modelOf(player)
	if model then
		table.insert(state.conns, model.ChildAdded:Connect(function(accessory)
			if accessory:IsA("Accessory") then
				task.delay(0.2, function()
					if statesByPlayer[player] == state then syncTag(state) end
				end)
			end
		end))
	end
	syncTag(state)
end
do
	local byName = {
		RightElbow = { "RightLowerArm", 0.02, -0.012 },
		LeftElbow = { "LeftLowerArm", -0.02, -0.012 },
		RightKnee = { "RightLowerLeg", 0.018, -0.012 },
		LeftKnee = { "LeftLowerLeg", -0.018, -0.012 },
		Waist = { "UpperTorso", 0.014, 0 },
	}
	local object = setmetatable({}, { __mode = "k" })
	local function seam(instance)
		local entry2 = byName[instance.Name]
		if not (entry2 and (instance:IsA("AnimationConstraint") or instance:IsA("Motor6D"))) then
			return
		end
		local vector3 = Vector3.new(entry2[2], 0, entry2[3])
		if instance:IsA("Motor6D") then
			if instance:GetAttribute("Seam") then return end
			instance:SetAttribute("Seam", true)
			instance.C1 += vector3
			return
		end
		local attachment1 = instance.Attachment1
		if not attachment1 or object[attachment1] then return end
		object[attachment1] = attachment1.Position + vector3
		attachment1.Position = object[attachment1]
		attachment1:GetPropertyChangedSignal("Position"):Connect(function()
			if
				attachment1.Position ~= object[attachment1]
				and (attachment1.Position - object[attachment1]).Magnitude > 0.0001
			then
				object[attachment1] = attachment1.Position + vector3
				attachment1.Position = object[attachment1]
			end
		end)
	end
	local function body(instance)
		for _, descendant in ipairs(instance:GetDescendants()) do
			seam(descendant)
		end
		instance.DescendantAdded:Connect(function(descendant)
			if byName[descendant.Name] then task.delay(0.1, seam, descendant) end
		end)
	end
	local function who(player)
		player.CharacterAdded:Connect(function(character) task.delay(0.5, body, character) end)
		if player.Character then task.spawn(body, player.Character) end
	end
	for _, player in ipairs(Players:GetPlayers()) do
		who(player)
	end
	Players.PlayerAdded:Connect(who)
end
Players.PlayerAdded:Connect(addTag)
Players.PlayerRemoving:Connect(removeTag)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(addTag, player)
end
if RunService:IsStudio() then
	CollectionService:GetInstanceAddedSignal("TitleDummy"):Connect(addTag)
	CollectionService:GetInstanceRemovedSignal("TitleDummy"):Connect(removeTag)
	for _, titleDummy in ipairs(CollectionService:GetTagged("TitleDummy")) do
		task.spawn(addTag, titleDummy)
	end
end
do
	local elapsed = 0
	RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		if elapsed < 1 / 15 then return end
		elapsed = 0
		local currentCamera = Workspace.CurrentCamera
		if not currentCamera then return end
		local position = currentCamera.CFrame.Position
		local ratio = currentCamera.ViewportSize.Y / (math.tan(math.rad(currentCamera.FieldOfView) / 2) * 2)
		local list = {}
		local graphicsTier = GraphicsTier.Get()

		local isThrowing = LocalPlayer:GetAttribute("IsThrowing") == true
			or LocalPlayer:GetAttribute("InThrowCinematic") == true
			or LocalPlayer:GetAttribute("InRealmShow") == true
			or LocalPlayer:GetAttribute("InEncounter") ~= nil
			or LocalPlayer:GetAttribute("EncounterFirst") ~= nil
			or LocalPlayer:GetAttribute("CrossingArrival") ~= nil
		for player, tag in pairs(statesByPlayer) do
			local att = tag.att

			local quiet = not isThrowing
				and att ~= nil
				and att.Parent ~= nil
				and tag.owner:IsA("Player")
				and BoardZone.Covers(att.WorldPosition)
			if quiet ~= (tag.quiet == true) then
				tag.quiet = quiet
				if not quiet then syncTag(tag) end
			end
			if quiet then
				if tag.bb.Enabled then tag.bb.Enabled = false end
				if tag.aura then tag.aura:SetVisible(false) end
			elseif isThrowing then
				if tag.aura then
					local visible = false
					if
						player == LocalPlayer
						and (
							LocalPlayer:GetAttribute("IsThrowing") == true
							or LocalPlayer:GetAttribute("ThrowMode") == "aiming"
						)
						and LocalPlayer:GetAttribute("InRealmShow") ~= true
						and LocalPlayer:GetAttribute("InEncounter") == nil
						and LocalPlayer:GetAttribute("EncounterFirst") == nil
					then
						local character = LocalPlayer.Character
						local head = character and character:FindFirstChild("Head")
						visible = head ~= nil
							and head.LocalTransparencyModifier < 0.5
							and (head.Position - position).Magnitude < 45
					end
					tag.aura:SetVisible(visible)
				end
			elseif not att or not att.Parent then
				if tag.bb.Enabled or tag.badge or titleOf(player) or lbRankOf(player) then
					syncTag(tag)
				end
			elseif tag.bb.Enabled then
				local distance = (att.WorldPosition - position).Magnitude
				local ratio2 = ratio * 0.84 / math.max(distance, 0.5)
				local grow = math.clamp(20 / ratio2, 1, 1)
				if math.abs(grow - (tag.grow or 1)) > 0.02 then
					tag.grow = grow
					layoutTag(tag)
				end
				local product = ratio2 * grow
				tag.h:SetStroke(math.clamp(product * 0.05, 0.8, 4))
				tag.nameStroke.Thickness = math.clamp(product * 0.03, 0.6, 2.2)
				if tag.lbRank then
					tag.lbStroke.Thickness = math.clamp(product * 0.035, 0.7, 2.6)
				end
				if tag.l2Rank then
					tag.l2Stroke.Thickness = math.clamp(product * 0.035, 0.7, 2.6)
				end
				tag.h:SetActive(distance < 60 * (graphicsTier.letters or 1))
				if tag.aura then
					local isThrowing2 = player:IsA("Player")
						and (
							player:GetAttribute("IsThrowing") == true
							or player:GetAttribute("InThrowCinematic") == true
							or player:GetAttribute("InRealmShow") == true
						)
					if not isThrowing2 and distance < 140 then
						table.insert(list, { tag = tag, d = distance })
					else
						tag.aura:SetVisible(false)
					end
				end
			elseif tag.aura and player:IsA("Player") then
				tag.aura:SetVisible(
					player == LocalPlayer
						and player:GetAttribute("IsThrowing") ~= true
						and player:GetAttribute("InThrowCinematic") ~= true
						and player:GetAttribute("InRealmShow") ~= true
				)
			end
		end
		table.sort(list, function(a, b) return a.d < b.d end)
		local auras
		if RunService:IsStudio() and ReplicatedStorage:GetAttribute("TitleAuraShowcase") == true then
			auras = 32
		else
			auras = math.min(8, graphicsTier.auras or 8)
		end
		for i, item in ipairs(list) do
			item.tag.aura:SetVisible(i <= auras)
			item.tag.aura:SetLod(if i <= 3 and item.d < 70 then 1 elseif item.d < 90 then 0.6 else 0.35)
		end
	end)
end
RunService.RenderStepped:Connect(function()
	for _, state in pairs(statesByPlayer) do
		local aura = state.aura
		if aura and state.att and state.baseY then
			local liftNow = aura:Lift()
			if math.abs(liftNow - (state.liftNow or 0)) > 0.002 then
				state.liftNow = liftNow
				state.att.Position = Vector3.new(0, state.baseY + liftNow, 0)
			end
		end

		local parent = state.att and state.att.Parent
		if state.auraModel and parent and parent:IsA("BasePart") and state.baseY then
			local shift = TitlePresence.Shift(state.auraModel)
			if shift ~= Vector3.zero or state.shifted then
				state.shifted = shift ~= Vector3.zero
				state.att.Position = Vector3.new(0, state.baseY + (state.liftNow or 0), 0)
					+ parent.CFrame:VectorToObjectSpace(shift)
			end
		end
	end
end)

local screenGui2 = new("ScreenGui", {
	Name = "TitleTryOn",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 11,
	Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)
local frame10 = new("Frame", {
	Name = "Bar",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -24),
	Size = UDim2.fromOffset(786, 96),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
}, screenGui2)
corner(frame10, 14)
vgrad(frame10, rgb(56, 46, 96), rgb(24, 20, 44))
stroke(frame10, 4)
local uiScale5 = new("UIScale", {}, frame10)
local result3 = TitleStyle.Build(frame10, nil, {
	textSize = 48,
	stroke = 3,
	size = UDim2.new(0, 272, 1, -20),
	position = UDim2.fromOffset(22, 10),
	z = 3,
})
local button5 = UIKit.Button(frame10, {
	name = "Equip",
	size = UDim2.fromOffset(150, 54),
	position = UDim2.new(1, -156, 0.5, -3),
	anchor = Vector2.new(1, 0.5),
	colors = UIKit.C.Green,
	text = "EQUIP",
	textSize = 24,
	z = 5,
})
local button6 = UIKit.Button(frame10, {
	name = "Back",
	size = UDim2.fromOffset(124, 54),
	position = UDim2.new(1, -16, 0.5, -3),
	anchor = Vector2.new(1, 0.5),
	colors = UIKit.C.Grey,
	text = "BACK",
	textSize = 24,
	z = 5,
})

local SpearHandlingBridge = require(Shared:WaitForChild("SpearHandlingBridge"))
local button7 = UIKit.Button(frame10, {
	name = "Spear",
	size = UDim2.fromOffset(150, 54),
	position = UDim2.new(1, -322, 0.5, -3),
	anchor = Vector2.new(1, 0.5),
	colors = UIKit.C.Blue,
	text = "HIDE SPEAR",
	textSize = 21,
	z = 5,
})
local function spearOut()
	local success, result = pcall(function() return SpearHandlingBridge.IsOut() end)
	return success and result == true
end
local function refreshSpear()
	button7.setText(spearOut() and "HIDE SPEAR" or "SHOW SPEAR")
end
button7.hit.Activated:Connect(function()
	pcall(function() SpearHandlingBridge.Toggle() end)
	refreshSpear()
	task.delay(1.6, refreshSpear)
end)

local button8 = UIKit.Button(frame10, {
	name = "Prev",
	size = UDim2.fromOffset(62, 62),
	position = UDim2.new(0, -14, 0.5, -3),
	anchor = Vector2.new(1, 0.5),
	colors = UIKit.C.Purple,
	text = "<",
	textSize = 34,
	z = 5,
})
local button9 = UIKit.Button(frame10, {
	name = "Next",
	size = UDim2.fromOffset(62, 62),
	position = UDim2.new(1, 14, 0.5, -3),
	anchor = Vector2.new(0, 0.5),
	colors = UIKit.C.Purple,
	text = ">",
	textSize = 34,
	z = 5,
})
local childNames = {
	"TutorialHUD",
	"TutorialHudPointer",
	"MainHUD",
	"QuickInventory",
	"CurrencyHUD",
	"Realm2Seals",
	"EngagementNotice",
	"ComboHUD",
	"GlobalRankHUD",
	"LevelHUD",
	"LiveEventHUD",
	"SettingsTopbar",
	"LiveEventAdmin",
	"TouchGui",
}
local screenGuis = {}
local function stageHud(flag: boolean)
	if flag then
		for _, item in ipairs(screenGuis) do
			if item.Parent then item.Enabled = true end
		end
		table.clear(screenGuis)
	elseif #screenGuis == 0 then
		for _, childName in ipairs(childNames) do
			local screenGui = PlayerGui:FindFirstChild(childName)
			if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then
				screenGui.Enabled = false
				table.insert(screenGuis, screenGui)
			end
		end
	end
end
local renderSteppedConnection

local localTransparencyModifiers = {}
local v6 = 0.9
local function showOthers()
	for k, localTransparencyModifier in pairs(localTransparencyModifiers) do
		if k.Parent then k.LocalTransparencyModifier = localTransparencyModifier end
	end
	table.clear(localTransparencyModifiers)
end
local function hideOthers(position: Vector3)
	local modelSet = {}
	for _, instance in ipairs(Workspace:GetPartBoundsInRadius(position, 18)) do
		local model = instance:FindFirstAncestorOfClass("Model")
		while model and not model:FindFirstChildOfClass("Humanoid") do
			model = model:FindFirstAncestorOfClass("Model")
		end
		if model and model ~= LocalPlayer.Character and not modelSet[model] then
			modelSet[model] = true
			for _, part in ipairs(model:GetDescendants()) do
				if part:IsA("BasePart") and localTransparencyModifiers[part] == nil then
					localTransparencyModifiers[part] = part.LocalTransparencyModifier
					part.LocalTransparencyModifier = 1
				end
			end
		end
	end
end

local function clearFront(p)
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	overlapParams.FilterDescendantsInstances = { LocalPlayer.Character }
	for _, instance in ipairs(Workspace:GetPartBoundsInBox(
		p.CFrame * CFrame.new(0, 1.6, -6.6),
		Vector3.new(15, 7.6, 14.5),
		overlapParams
	)) do
		local max = math.max(instance.Size.X, instance.Size.Y, instance.Size.Z)
		if instance.Name == "FenceBody" and instance.Parent then
			for _, part in ipairs(instance.Parent:GetChildren()) do
				if part:IsA("BasePart") and part.Transparency < 1 and localTransparencyModifiers[part] == nil then
					localTransparencyModifiers[part] = part.LocalTransparencyModifier
					part.LocalTransparencyModifier = 1
				end
			end
		end
		if max < 34 and instance.Transparency < 1 and localTransparencyModifiers[instance] == nil then
			localTransparencyModifiers[instance] = instance.LocalTransparencyModifier
			instance.LocalTransparencyModifier = 1
			for _, decal in ipairs(instance:GetChildren()) do
				if decal:IsA("Decal") and localTransparencyModifiers[decal] == nil then
					localTransparencyModifiers[decal] = decal.LocalTransparencyModifier
					decal.LocalTransparencyModifier = 1
				end
			end
		end
	end
end

local function bestFacing(instance)
	local position = instance.Position
	local list = {}
	local function add(position2: Vector3, r: number)
		if Vector3.new(position2.X - position.X, 0, position2.Z - position.Z).Magnitude > r then
			table.insert(list, { p = position2, r = r })
		end
	end
	for _, model in ipairs(game:GetService("CollectionService"):GetTagged("TrainingStation")) do
		if model:IsA("Model") and model:IsDescendantOf(Workspace) then
			local visual = model:FindFirstChild("Visual")
			if visual and visual:IsA("Model") then
				local r2Trainer = visual:GetAttribute("R2Trainer") == true
				local extentsSize = visual:GetExtentsSize()
				add(visual:GetPivot().Position, if r2Trainer then 11.5 else math.max(extentsSize.X, extentsSize.Z) / 2)
			end
			local parent = model.Parent
			for _, childName in ipairs({ "UpgradeSign", "MachineUpgradeSign" }) do
				local model2 = parent and parent:FindFirstChild(childName)
				if model2 and model2:IsA("Model") then
					add(model2:GetPivot().Position, 3.8)
				end
			end
		end
	end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { LocalPlayer.Character }
	raycastParams.RespectCanCollide = true
	local lookVector = instance.CFrame.LookVector
	local v = math.atan2(-lookVector.X, -lookVector.Z)
	local v7, minValue, v8 = v, math.huge, 0.9
	for _, v9 in ipairs({ 0.9, 0.62, 0.36 }) do
		for i = 0, 23 do
			local sum = v + math.rad(i * 15)
			local sum2 = 0
			for j = -2, 2 do
				local v10 = v9 * j / 2
				local vector3 = Vector3.new(-math.sin(sum + v10), 0, -math.cos(sum + v10))
				for _, item in ipairs(list) do
					local vector3_2 = Vector3.new(item.p.X - position.X, 0, item.p.Z - position.Z)
					local difference = (vector3_2 - vector3 * math.clamp(vector3_2:Dot(vector3), 0, 13)).Magnitude
						- item.r
					if difference < 1 then sum2 += 4 + (1 - difference) * 2 end
				end
				local raycastResult = Workspace:Raycast(position + Vector3.yAxis, vector3 * 13.5, raycastParams)
				if
					raycastResult
					and not raycastResult.Instance:FindFirstAncestorWhichIsA("Model"):FindFirstChildOfClass("Humanoid")
				then
					sum2 += 3 + (13.5 - raycastResult.Distance)
				end
			end
			local sum3 = sum2 + math.abs((sum - v + math.pi) % (2 * math.pi) - math.pi) * 0.4 + (0.9 - v9) * 3
			if sum3 < minValue then
				v7 = sum
				minValue = sum3
				v8 = v9
			end
		end
		if minValue < 2 then
			break
		end
	end
	return v7, v8
end
local function refreshBar()
	local currentKind = kind
	if not currentKind then return end
	local status = statusOf(currentKind)
	button5.holder.Visible = status == "owned" or status == "equipped"
	if status == "equipped" then
		button5.setColors(UIKit.C.Red)
		button5.setText("UNEQUIP")
	else
		button5.setColors(UIKit.C.Green)
		button5.setText("EQUIP")
	end
end
local function syncSelf()
	local state = statesByPlayer[LocalPlayer]
	if state then syncTag(state) end
end
LocalPlayer:GetAttributeChangedSignal("ThrowMode"):Connect(syncSelf)
local function endTryOn(flag: boolean)
	if not kind then return end
	kind = nil
	screenGui2.Enabled = false
	stageHud(true)
	result3:SetActive(false)
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
	showOthers()
	local currentCamera = Workspace.CurrentCamera
	currentCamera.CameraType = Enum.CameraType.Custom
	syncSelf()
	if flag then
		open()
		setPage("Titles")
	end
end
fn2 = function(title: string?)
	if not title or LocalPlayer:GetAttribute("IsThrowing") == true then return end
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end
	kind = title
	close()
	syncSelf()
	result3:SetTitle(title)
	result3:SetActive(true)
	refreshBar()
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	uiScale5.Scale = math.clamp(math.min(viewportSize.X / 980, viewportSize.Y / 600), 0.55, 1)
	refreshSpear()
	stageHud(false)
	screenGui2.Enabled = true
	local currentCamera = Workspace.CurrentCamera

	local success, result, v = pcall(bestFacing, humanoidRootPart)
	if success and type(v) == "number" then v6 = v end
	if success and type(result) == "number" then
		humanoidRootPart.CFrame = CFrame.new(humanoidRootPart.Position) * CFrame.Angles(0, result, 0)
	end
	pcall(hideOthers, humanoidRootPart.Position)
	pcall(clearFront, humanoidRootPart)

	local startTime = os.clock()
	if renderSteppedConnection then renderSteppedConnection:Disconnect() end
	local duration = 1.5
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if not humanoidRootPart.Parent then
			endTryOn(false)
			return
		end

		if os.clock() - startTime > duration then
			duration += 6.5
			pcall(TitlePresence.Fire, humanoidRootPart.Parent, "show")
		end
		local v = 1 - math.clamp((os.clock() - startTime) / 1.8, 0, 1)
		v = v * v * (3 - v * 2)
		local angle = (os.clock() - startTime) * 0.35
		local lookVector = humanoidRootPart.CFrame.LookVector
		local angle2 = math.atan2(-lookVector.X, -lookVector.Z) + math.sin(angle) * v6
		local flag = Workspace.CurrentCamera.ViewportSize.Y < 520
		local position = humanoidRootPart.Position + Vector3.new(0, if flag then 0.35 else -0.9, 0)
		currentCamera.CameraType = Enum.CameraType.Scriptable
		local viewportSize = Workspace.CurrentCamera.ViewportSize
		local sum = (flag and 13.6 or 11.6)
			- v * 4.6
			+ (viewportSize.X < viewportSize.Y * 1.5 and 1.3 or 0)
			+ (if kind == "VIP" then 5.4 * (((TitlePoses.View.VIPShow or 1.3) - 1.3) / 0.32) + 1.6 else 0)
		if kind == "VIP" then
			position += Vector3.new(0, 2.5 * (((TitlePoses.View.VIPShow or 1.3) - 1.3) / 0.32) + 0.5, 0)
		end
		currentCamera.CFrame = CFrame.lookAt(
			position + Vector3.new(-math.sin(angle2) * sum, 2.2 - v * 2.6, -math.cos(angle2) * sum),
			position + Vector3.new(0, v * 0.9, 0)
		)
	end)
end
do
	local text2
	function v4.fromMenu()
		text2 = nil
	end
	button6.hit.Activated:Connect(function()
		UIFeedback.Play("Click")
		local currentText = text2
		endTryOn(currentText == nil)
		if currentText == "shop" then
			local robuxShopController = script.Parent:FindFirstChild("RobuxShopController")
			local robuxShopApi = robuxShopController and robuxShopController:FindFirstChild("RobuxShopApi")
			if robuxShopApi then
				task.spawn(function() pcall(function() robuxShopApi:Invoke("Open") end) end)
			end
		end
	end)

	local tryOn = Instance.new("BindableEvent")
	tryOn.Name = "TryOn"
	tryOn.Parent = script
	tryOn.Event:Connect(function(value, p)
		if type(value) == "string" and TitleConfig.Title(value) then
			fn2(value)
			text2 = if kind then tostring(p) else nil
		end
	end)
end
local function walk(x: number)
	local currentKind = kind
	if not currentKind then return end

	local buttons = {}
	local titlesGui = PlayerGui:FindFirstChild("TitlesGui")
	local grid = titlesGui and titlesGui:FindFirstChild("Grid", true)
	for _, button in ipairs(grid and grid:GetDescendants() or {}) do
		if
			button:IsA("TextButton")
			and button.Visible
			and button.Parent
			and button.Parent.Visible
			and TitleAuras.Has(button.Name)
		then
			table.insert(buttons, button)
		end
	end
	local function place(guiObject)
		return guiObject.Parent.LayoutOrder * 100_000 + guiObject.LayoutOrder
	end
	table.sort(buttons, function(a, b): boolean
		if place(a) ~= place(b) then
			return place(a) < place(b)
		end

		return a.Name < b.Name
	end)
	if #buttons == 0 then return end
	local foundIndex = 1
	for i, button in ipairs(buttons) do
		if button.Name == currentKind then foundIndex = i end
	end
	local name = buttons[(foundIndex - 1 + x) % #buttons + 1].Name
	kind = name
	syncSelf()
	result3:SetTitle(name)
	refreshBar()
	local character = LocalPlayer.Character
	task.delay(1.1, function()
		if kind == name and character and character.Parent then
			pcall(TitlePresence.Fire, character, "show")
		end
	end)
end
button8.hit.Activated:Connect(function() walk(-1) end)
button9.hit.Activated:Connect(function() walk(1) end)
button5.hit.Activated:Connect(function()
	local currentKind = kind
	if not currentKind then return end
	local status = statusOf(currentKind)
	if status == "equipped" then
		request("Unequip")
	elseif status == "owned" then
		request("Equip", currentKind)
	end
	task.delay(0.5, refreshBar)
end)
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") == true then
		endTryOn(false)
	end
end)
LocalPlayer.CharacterRemoving:Connect(function()
	endTryOn(false)
end)