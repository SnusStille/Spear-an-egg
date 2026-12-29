local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local FredokaOne = Enum.Font.FredokaOne
local function rgb(red: number, green: number, blue: number): Color3
	return Color3.fromRGB(red, green, blue)
end
local newVector2 = Vector2.new
local color = rgb(18, 18, 22)
local result = rgb(122, 74, 42)
local result2 = rgb(66, 36, 22)
local result3 = rgb(254, 245, 220)
local result4 = rgb(243, 225, 186)
local backgroundColor = rgb(206, 176, 126)
local result5 = rgb(247, 232, 197)
local result6 = rgb(254, 243, 214)
local result7 = rgb(255, 250, 233)
local color2 = rgb(104, 64, 32)
local backgroundColor2 = rgb(190, 152, 98)
local result8 = rgb(120, 78, 36)
local textColor = rgb(62, 36, 18)
local textColor2 = rgb(112, 74, 40)
local color3 = rgb(222, 164, 48)
local result9 = rgb(255, 222, 122)
local result10 = rgb(238, 174, 60)
local color4 = rgb(92, 50, 10)
local backgroundColor3 = rgb(255, 226, 146)

local _ = { title = 36, old = 27, date = 18, summary = 21, head = 23, item = 22, tag = 16, foot = 19 }
local tweenInfo = TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local tweenInfo3 = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local tweenInfo4 = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function box(guiObject, parent)
	guiObject.BorderSizePixel = 0
	return new("Frame", guiObject, parent)
end

local function round(parent, offset: number)
	return new("UICorner", { CornerRadius = UDim.new(0, offset) }, parent)
end
local function line(parent, thickness: number, color: Color3, transparency: number?)
	return new("UIStroke", {
		Thickness = thickness,
		Color = color,
		Transparency = transparency or 0,
		LineJoinMode = Enum.LineJoinMode.Round,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end
local function fade(parent, color: Color3, color5: Color3)
	return new("UIGradient", { Rotation = 90, Color = ColorSequence.new(color, color5) }, parent)
end
local function calm()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end

local function bar(
	parent,
	xOffset: number,
	yOffset: number,
	xOffset2: number,
	yOffset2: number,
	rotation: number,
	backgroundColor: Color3
)
	local parent2 = box({
		Name = "Bar",
		AnchorPoint = newVector2(0.5, 0.5),
		Position = UDim2.new(0.5, xOffset, 0.5, yOffset),
		Size = UDim2.fromOffset(xOffset2, yOffset2),
		Rotation = rotation,
		BackgroundColor3 = backgroundColor,
		ZIndex = 2,
	}, parent)
	round(parent2, math.floor(yOffset2 / 2))
	return parent2
end
local functions = {
	plus = function(p, backgroundColor)
		bar(p, 0, 0, 16, 4, 0, backgroundColor)
		bar(p, 0, 0, 4, 16, 0, backgroundColor)
	end,
	up = function(p, backgroundColor)
		bar(p, 0, 1, 4, 15, 0, backgroundColor)
		bar(p, -4, -4, 11, 4, -45, backgroundColor)
		bar(p, 4, -4, 11, 4, 45, backgroundColor)
	end,
	heart = function(parent, backgroundColor)
		for _, xOffset in ipairs({ -4, 4 }) do
			bar(parent, xOffset, -3, 10, 10, 0, backgroundColor)
		end
		box({
			Name = "Tip",
			AnchorPoint = newVector2(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 1),
			Size = UDim2.fromOffset(11.5, 11.5),
			Rotation = 45,
			BackgroundColor3 = backgroundColor,
			ZIndex = 2,
		}, parent)
	end,
	bug = function(p, backgroundColor)
		bar(p, 0, 2, 10, 14, 0, backgroundColor)
		bar(p, 0, -7, 7, 6, 0, backgroundColor)
		for _, v in ipairs({ -1, 1 }) do
			bar(p, v * 7, -3, 8, 2.5, v * -32, backgroundColor)
			bar(p, v * 8, 2, 8, 2.5, 0, backgroundColor)
			bar(p, v * 7, 7, 8, 2.5, v * 32, backgroundColor)
		end
	end,
	check = function(p, backgroundColor)
		bar(p, -5, 2, 9, 4, 45, backgroundColor)
		bar(p, 3, 0, 15, 4, -48, backgroundColor)
	end,
}
local function diamond(parent, xOffset: number, yOffset: number, p: number, backgroundColor: Color3, zIndex: number?)
	return box({
		Name = "Diamond",
		AnchorPoint = newVector2(0.5, 0.5),
		Position = UDim2.fromOffset(xOffset, yOffset),
		Size = UDim2.fromOffset(p, p),
		Rotation = 45,
		BackgroundColor3 = backgroundColor,
		ZIndex = zIndex or 2,
	}, parent)
end

return function(data)
	local player, uiKit, uiFeedback = data.player, data.UIKit, data.UIFeedback
	local config = data.Config
	local functions2 = {}
	if type(config) ~= "table" then config = {} end
	local debounce = false
	local flag = false
	local count = 0
	local count2 = 0
	local instance, v
	local connections = {}
	local tweens = {}
	local fn

	local function guard(callback)
		return function(...)
			local success, result = pcall(callback, ...)
			if not success then fn(tostring(result)) end
		end
	end
	local function hook(key: string, ...)
		local callback = data[key]
		if type(callback) ~= "function" then return nil end
		local success, result = pcall(callback, ...)
		if not success then warn("[UpdateLog] " .. key .. ": " .. tostring(result)) end
		return if success then result else nil
	end
	local function giveBack()
		if not flag then return end
		flag = false
		hook("closeMenu")
	end
	local function listen(object, fn2)
		table.insert(connections, object:Connect(guard(fn2)))
	end
	local function silence()
		for _, connection in ipairs(connections) do
			pcall(function() connection:Disconnect() end)
		end
		table.clear(connections)
	end
	local function still()
		for _, tween in pairs(tweens) do
			pcall(function() tween:Cancel() end)
		end
		table.clear(tweens)
		if v and v.lifting then
			pcall(function() v.lifting:Cancel() end)
			v.lifting = nil
		end
	end
	local function dropSelection()
		pcall(function()
			local selectedObject = GuiService.SelectedObject
			if selectedObject and instance and selectedObject:IsDescendantOf(instance) then
				GuiService.SelectedObject = nil
			end
		end)
	end
	fn = function(text: string)
		count += 1
		count2 += 1
		warn("[UpdateLog] closed itself: " .. text)
		debounce = false
		silence()
		still()
		dropSelection()
		v = nil
		pcall(function()
			if instance then
				instance.Enabled = false
				instance:ClearAllChildren()
			end
		end)
		giveBack()
	end
	local function move(instance, tweenInfo, goal, flag: boolean?)
		local tween = tweens[instance]
		if tween then
			tweens[instance] = nil
			tween:Cancel()
		end
		if flag or calm() then
			for k, v in pairs(goal) do
				instance[k] = v
			end
			return
		end
		local tween2 = TweenService:Create(instance, tweenInfo, goal)
		tweens[instance] = tween2
		tween2:Play()
	end

	local scale = 1
	local list = {}
	local function room(p)
		return if p.extra == 0 then 2 elseif p.extra == 1 then 6 else (p.extra - 1) * math.ceil(p.size * 1.25)
	end
	local function words(parent, name: string, text: string, textSize: number, textColor: Color3, zIndex: number?)
		return new("TextLabel", {
			Name = name,
			BackgroundTransparency = 1,
			Font = FredokaOne,
			Text = text,
			TextSize = textSize,
			TextColor3 = textColor,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = zIndex or 2,
		}, parent)
	end
	local function shown(l)
		local success, result = pcall(function() return l.LocalizedText end)
		return if success and type(result) == "string" and result ~= "" then result else l.Text
	end
	local function boundsOf(text: string, fontSize: number, xOffset: number)
		return TextService:GetTextSize(text, fontSize, FredokaOne, newVector2(math.max(20, xOffset * 0.985), 100_000))
	end

	local function write(p, xOffset: number, yOffset: number, xOffset2: number)
		local yOffset2 = math.ceil(boundsOf(shown(p.l), p.size, xOffset2).Y) + room(p)
		p.l.Position, p.l.Size = UDim2.fromOffset(xOffset, yOffset), UDim2.fromOffset(xOffset2, yOffset2)
		return yOffset2
	end
	local function text(row, p, size: number)
		local v = { l = p, size = size, extra = 0, row = row }
		table.insert(list, v)
		return v
	end

	local window = if type(config.Window) == "table" then config.Window else {}

	local function pill(parent, text2: string, flag: boolean)
		local parent2 = box({ Name = "Pill", BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3 }, parent)
		round(parent2, 8)
		fade(parent2, result9, result10)
		line(parent2, 1.5, color4, 0.35)
		local w = math.ceil(TextService:GetTextSize(text2, 16, FredokaOne, newVector2(591, 100_000)).X)
			+ (flag and 40 or 22)
		parent2.Size = UDim2.fromOffset(w, 26)
		if flag then
			local parent3 = box({
				Name = "Heart",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(9, 5),
				Size = UDim2.fromOffset(16, 16),
				ZIndex = 4,
			}, parent2)
			local backgroundColor = rgb(200, 44, 40)
			for _, xOffset in ipairs({ 5, 11 }) do
				round(box({
					AnchorPoint = newVector2(0.5, 0.5),
					Position = UDim2.fromOffset(xOffset, 5.5),
					Size = UDim2.fromOffset(8, 8),
					BackgroundColor3 = backgroundColor,
					ZIndex = 4,
				}, parent3), 4)
			end
			box({
				AnchorPoint = newVector2(0.5, 0.5),
				Position = UDim2.fromOffset(8, 8.5),
				Size = UDim2.fromOffset(8, 8),
				Rotation = 45,
				BackgroundColor3 = backgroundColor,
				ZIndex = 4,
			}, parent3)
		end
		new("TextLabel", {
			Name = "Word",
			BackgroundTransparency = 1,
			Font = FredokaOne,
			Text = text2,
			TextSize = 16,
			TextColor3 = color4,
			Position = UDim2.fromOffset(if flag then 30 else 0, 0),
			Size = UDim2.new(1, if flag then -38 else 0, 1, 0),
			ZIndex = 4,
		}, parent2)
		return { f = parent2, w = w }
	end

	local function ticket(row, body, p)
		local parent = box({ Name = "Code", BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2 }, body)
		round(parent, 12)
		fade(parent, rgb(255, 240, 190), rgb(248, 208, 122))
		line(parent, 2, color4, 0.3)
		local keyboardEnabled = UserInputService.MouseEnabled and UserInputService.KeyboardEnabled
		local textLabel = new("TextLabel", {
			Name = "Word",
			BackgroundTransparency = 1,
			Font = FredokaOne,
			Text = tostring(window.Code or "FREE CODE"),
			TextSize = 16,
			TextColor3 = color4,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(18, 9),
			Size = UDim2.fromOffset(200, 20),
			ZIndex = 3,
		}, parent)

		local textBox = new("TextBox", {
			Name = "Text",
			BackgroundTransparency = 1,
			Font = FredokaOne,
			Text = p.Code,
			TextSize = 36,
			TextColor3 = textColor,
			TextEditable = false,
			ClearTextOnFocus = false,
			Interactable = keyboardEnabled,
			Selectable = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(18, 27),
			Size = UDim2.fromOffset(
				math.ceil(TextService:GetTextSize(p.Code, 36, FredokaOne, newVector2(886.5, 100_000)).X) + 12,
				42
			),
			ZIndex = 3,
		}, parent)
		textBox.Focused:Connect(guard(function()
			textBox.SelectionStart, textBox.CursorPosition = 1, #textBox.Text + 1
			textLabel.Text = "PRESS CTRL + C TO COPY"
		end))
		textBox.FocusLost:Connect(guard(function()
			textLabel.Text = tostring(window.Code or "FREE CODE")
		end))
		local v2 = {
			kind = "code",
			f = parent,
			t = text(row, words(parent, "Gives", tostring(p.Gives or ""), 18, textColor2, 3), 18),
		}
		v2.cut = box({
			Name = "Cut",
			BackgroundTransparency = 1,
			AnchorPoint = newVector2(0, 0.5),
			Position = UDim2.new(1, -212, 0.5, 0),
			Size = UDim2.new(0, 3, 1, -20),
			ClipsDescendants = true,
			ZIndex = 3,
		}, parent)
		for i = 0, 9 do
			box({
				Position = UDim2.fromOffset(0, i * 13),
				Size = UDim2.fromOffset(3, 7),
				BackgroundColor3 = color4,
				BackgroundTransparency = 0.6,
				ZIndex = 3,
			}, v2.cut)
		end
		local flag = false
		function v2.refresh()
			if flag then return end
			local used = hook("codeUsed", p.Code) == true
			v2.b.setText(used and "USED" or "USE CODE")
			v2.b.setColors(if used then uiKit.C.Grey else uiKit.C.Green)
			v2.used = used
		end
		v2.b = uiKit.Button(parent, {
			name = "Use",
			size = UDim2.fromOffset(176, 50),
			anchor = newVector2(1, 0.5),
			position = UDim2.new(1, -18, 0.5, -2),
			colors = uiKit.C.Green,
			text = "USE CODE",
			textSize = 24,
			z = 4,
			onClick = function()
				if flag or v2.used or not debounce then return end
				flag = true
				v2.b.setText("...")
				task.spawn(function()
					hook("useCode", p.Code)
					flag = false
					pcall(v2.refresh)
				end)
			end,
		})
		pcall(function() v2.b.hit.SelectionImageObject = v.pick end)
		v2.refresh()
		return v2
	end

	local function buildBody(row)
		if row.made then return end
		row.made = true
		local entry, body = row.entry, row.body
		row.parts = {}
		if type(entry.Summary) == "string" and entry.Summary ~= "" then
			table.insert(row.parts, {
				kind = "summary",
				t = text(row, words(body, "Summary", entry.Summary, 21, textColor2), 21),
			})
		end
		if row.latest then
			for _, v2 in ipairs(if type(entry.Codes) == "table" then entry.Codes else {}) do
				if type(v2) == "table" and type(v2.Code) == "string" and v2.Code ~= "" then
					table.insert(row.parts, ticket(row, body, v2))
				end
			end
		end
		local dict = {}
		for _, v2 in ipairs(if type(entry.Sections) == "table" then entry.Sections else {}) do
			if
				type(v2) == "table"
				and type(v2.Items) == "table"
				and #v2.Items > 0
				and v2.Kind ~= nil
				and config.Kinds[v2.Kind]
			then
				dict[v2.Kind] = dict[v2.Kind] or v2
			end
		end
		local v2
		if entry.NewFirst == true and type(config.OrderNewFirst) == "table" then
			v2 = config.OrderNewFirst
		else
			v2 = config.Order
		end
		for _, v3 in ipairs(if type(v2) == "table" then v2 else { "Community", "Fixed", "New", "Better" }) do
			local entry2, kind = dict[v3], config.Kinds[v3]
			if entry2 then
				local parent = box({ Name = "Head_" .. v3, BackgroundTransparency = 1, ZIndex = 2 }, body)
				local parent2 = box({
					Name = "Sign",
					Size = UDim2.fromOffset(30, 30),
					BackgroundColor3 = kind.Color,
					ZIndex = 2,
				}, parent)
				round(parent2, 9);
				(functions[kind.Icon] or functions.plus)(parent2, result3)
				local label = kind.Label
				local textSize = TextService:GetTextSize(label, 23, FredokaOne, newVector2(591, 100_000))

				local v4 = math.ceil(textSize.X) + 6
				new("TextLabel", {
					Name = "Label",
					BackgroundTransparency = 1,
					Font = FredokaOne,
					Text = kind.Label,
					TextSize = 23,
					TextColor3 = kind.Color,
					TextXAlignment = Enum.TextXAlignment.Left,
					Position = UDim2.fromOffset(40, 0),
					Size = UDim2.new(1, -40, 1, 0),
					ZIndex = 2,
				}, parent)
				box({
					Name = "Rule",
					AnchorPoint = newVector2(0, 0.5),
					Position = UDim2.new(0, v4 + 40 + 8, 0.5, 1),
					Size = UDim2.new(1, -(v4 + 40 + 8), 0, 2),
					BackgroundColor3 = kind.Color,
					BackgroundTransparency = 0.76,
					ZIndex = 2,
				}, parent)
				table.insert(row.parts, { kind = "head", f = parent })
				for _, item in ipairs(entry2.Items) do
					if type(item) == "table" and type(item.Text) == "string" and item.Text ~= "" then
						local parent3 = box({
							Name = "Item",
							BackgroundColor3 = backgroundColor3,
							BackgroundTransparency = if item.Community == true then 0.5 else 1,
							ZIndex = 2,
							Selectable = true,
							SelectionImageObject = v.pick,
						}, body)
						round(parent3, 9)
						local dot = diamond(parent3, 15, 0, 9, kind.Color, 3)
						local part = {
							kind = "item",
							f = parent3,
							dot = dot,
							t = text(row, words(parent3, "Text", item.Text, 22, textColor, 3), 22),
						}
						if item.Community == true then
							part.pill = pill(parent3, tostring(window.Community or "COMMUNITY REQUESTED"), true)
						end
						table.insert(row.parts, part)
					end
				end
			end
		end
	end

	local function fn2(state)
		local difference = v.listW - v.rail

		local yOffset = 14
		if state.pill then
			local w = state.pill.w
			state.pill.f.Position = UDim2.fromOffset(20, yOffset)
			state.date.l.Position, state.date.l.Size = UDim2.fromOffset(20 + w + 12, yOffset), UDim2.fromOffset(difference - 20 - w - 12 - 14, 26)
			yOffset += 34
			yOffset += write(state.title, 20, yOffset, difference - 20 - 62)
		else
			yOffset += write(state.title, 20, yOffset, difference - 20 - 62) + 2
			state.date.l.Position, state.date.l.Size = UDim2.fromOffset(20, yOffset), UDim2.fromOffset(difference - 20 - 62, 22)
			yOffset += state.date.l.Text ~= "" and 22 or 0
		end
		state.headH = yOffset + 14
		state.head.Size = UDim2.new(1, 0, 0, state.headH)
		state.arrow.Position = UDim2.new(1, -34, 0, state.headH / 2)
		state.node.Position = UDim2.fromOffset(v.rail / 2 - 4, state.headH / 2)
		state.thread.Position = UDim2.fromOffset(v.rail / 2 - 4, if state.first then state.headH / 2 else 0)
		state.thread.Size = if state.last
			then UDim2.fromOffset(3, if state.first then 0 else state.headH / 2)
			else UDim2.new(0, 3, 1, 12 - (if state.first then state.headH / 2 else 0))
		state.clip.Position = UDim2.fromOffset(0, state.headH)
		state.bodyH = 0
		if not state.made then return end
		local xOffset = difference - 40
		local yOffset2 = 0
		for i, part in ipairs(state.parts) do
			if part.kind == "summary" then
				yOffset2 += write(part.t, 0, yOffset2, xOffset) + 4
			elseif part.kind == "code" then
				yOffset2 += 6
				local visible = xOffset >= 390
				local xOffset2 = if xOffset >= 560 then 176 else 142
				part.b.holder.Size = UDim2.fromOffset(xOffset2, 50)
				part.cut.Position = UDim2.new(1, -(xOffset2 + 36), 0.5, 0)
				local yOffset3 = write(part.t, 18, 66, xOffset - 36 - (if visible then xOffset2 + 30 else 0)) + 68
				part.cut.Visible = visible
				part.b.holder.AnchorPoint = if visible then newVector2(1, 0.5) else newVector2(0.5, 1)
				part.b.holder.Position = if visible then UDim2.new(1, -18, 0.5, -2) else UDim2.new(0.5, 0, 1, -16)
				yOffset3 += visible and 10 or 76
				part.f.Position, part.f.Size = UDim2.fromOffset(0, yOffset2), UDim2.fromOffset(xOffset, yOffset3)
				yOffset2 += yOffset3 + 6
			elseif part.kind == "head" then
				yOffset2 += i == 1 and 2 or 14
				part.f.Position, part.f.Size = UDim2.fromOffset(0, yOffset2), UDim2.fromOffset(xOffset, 30)
				yOffset2 += 36
			else
				local flag = part.pill ~= nil and xOffset >= 700
				local yOffset3 = write(part.t, 32, 6, xOffset - 32 - 12 - (if flag then part.pill.w + 10 else 0))
				part.dot.Position = UDim2.fromOffset(15, 17)
				local yOffset4 = yOffset3 + 12
				if part.pill then
					if flag then
						yOffset4 = math.max(yOffset4, 38)
						part.pill.f.Position = UDim2.new(1, -(part.pill.w + 8), 0.5, -13)
					else
						part.pill.f.Position = UDim2.fromOffset(32, yOffset3 + 6 + 4)
						yOffset4 += 32
					end
				end
				part.f.Position, part.f.Size = UDim2.fromOffset(0, yOffset2), UDim2.fromOffset(xOffset, yOffset4)
				yOffset2 += yOffset4 + (part.pill and 4 or 1)
			end
		end
		state.bodyH = yOffset2 + 16
		state.body.Position, state.body.Size = UDim2.fromOffset(20, 0), UDim2.fromOffset(xOffset, state.bodyH)
	end
	local function heightOf(data)
		return data.headH + (if data.open then data.bodyH else 0)
	end

	local function fn3(flag: boolean?)
		local sum = 0
		for _, row in ipairs(v.rows) do
			local was = heightOf(row)
			sum += was + 12
			if flag or row.was ~= was then
				row.was = was
				move(row.f, tweenInfo, { Size = UDim2.new(1, 0, 0, was) }, flag)
				move(row.clip, tweenInfo, { Size = UDim2.new(1, 0, 0, if row.open then row.bodyH else 0) }, flag)
				move(row.arrow, tweenInfo, { Rotation = if row.open then 180 else 0 }, flag)
			end
		end
		sum += v.footH
		move(v.scroll, tweenInfo, { CanvasSize = UDim2.fromOffset(0, sum + 6) }, flag)
	end
	local function layoutAll(flag: boolean?)
		for _, row in ipairs(v.rows) do
			fn2(row)
		end
		v.footH = write(v.foot, 20, 26, v.listW - 40) + 34
		v.footF.Size = UDim2.new(1, 0, 0, v.footH)
		fn3(flag)
	end

	local function fn4(n: number)
		local thisCount = count2
		task.delay(0.12, guard(function()
			if thisCount ~= count2 or not v then return end
			local flag = false
			for _, item in ipairs(list) do
				if item.extra < 3 and item.l.Parent and (item.row == nil or item.row.open) then
					local success, result = pcall(function() return item.l.TextFits end)
					if success and result == false then
						item.extra += 1
						flag = true
					end
				end
			end
			if flag then
				layoutAll(false)
				if n > 1 then fn4(n - 1) end
			end
		end))
	end

	local function wake(data)
		data.body.Visible = data.open
		for _, part in ipairs(data.parts or {}) do
			if part.kind == "item" then
				part.f.Selectable = data.open
			elseif part.kind == "code" then
				part.b.hit.Selectable = data.open
				part.refresh()
			end
		end
	end
	local function toggleRow(row)
		row.open = not row.open
		hook("sound", "page")
		if row.open then
			buildBody(row)
			fn2(row)
			wake(row)

			local dy = row.f.AbsolutePosition.Y - v.scroll.AbsolutePosition.Y
			local y = v.scroll.AbsoluteSize.Y
			if y < dy + heightOf(row) * scale and dy > scale * 24 then
				local min = math.min(dy - scale * 8, dy + heightOf(row) * scale - y + scale * 12)
				v.lift(min)
			end
		else
			for _, part in ipairs(row.parts or {}) do
				if part.kind == "item" then part.f.Selectable = false end
			end
			task.delay(if calm() then 0 else tweenInfo.Time, guard(function()
				if v and not row.open then wake(row) end
			end))
		end
		fn3(false)
		if row.open then fn4(2) end
	end

	local function buildRow(entry, layoutOrder: number, len: number)
		local row = {
			entry = entry,
			latest = layoutOrder == 1,
			first = layoutOrder == 1,
			last = layoutOrder == len,
			open = layoutOrder == 1,
			made = false,
			headH = 0,
			bodyH = 0,
		}
		row.f = box({
			Name = "Update_" .. tostring(entry.Id),
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
			ZIndex = 1,
		}, v.scroll)
		row.thread = box({
			Name = "Thread",
			AnchorPoint = newVector2(0.5, 0),
			BackgroundColor3 = backgroundColor2,
			ZIndex = 1,
		}, row.f)
		row.node = box({
			Name = "Node",
			AnchorPoint = newVector2(0.5, 0.5),
			Size = UDim2.fromOffset(if row.latest then 20 else 14, if row.latest then 20 else 14),
			Rotation = 45,
			BackgroundColor3 = if row.latest then color3 else result3,
			ZIndex = 2,
		}, row.f)
		round(row.node, 3)
		line(row.node, 2.5, color2)
		local card = box({
			Name = "Card",
			Position = UDim2.fromOffset(v.rail, 0),
			Size = UDim2.new(1, -v.rail, 1, 0),
			BackgroundColor3 = if row.latest then result7 else result5,
			ZIndex = 2,
		}, row.f)
		round(card, 14)
		line(card, if row.latest then 2.5 else 1.5, if row.latest then color3 else backgroundColor2)
		row.card = card
		row.clip = box({
			Name = "Clip",
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Size = UDim2.new(1, 0, 0, 0),
			ZIndex = 2,
		}, card)
		row.body = box({ Name = "Body", BackgroundTransparency = 1, ZIndex = 2 }, row.clip)
		local head = new("TextButton", {
			Name = "Open",
			Text = "",
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Selectable = true,
			SelectionImageObject = v.pick,
			ZIndex = 3,
		}, card)
		head:SetAttribute("NoUIFeedback", true)
		row.head = head
		row.title = text(
			nil,
			words(head, "Title", tostring(entry.Title), if row.latest then 36 else 27, textColor, 3),
			if row.latest then 36 else 27
		)
		local date = if type(entry.Date) == "string" and string.find(entry.Date, "%d") then entry.Date else ""
		local realm = if type(entry.Realm) == "string" and entry.Realm ~= "" then entry.Realm else nil
		local date2 = words(
			head,
			"Date",
			if date ~= "" and realm then date .. "  •  " .. realm elseif date ~= "" then date else realm or "",
			18,
			textColor2,
			3
		)
		date2.TextWrapped, date2.TextYAlignment, date2.TextTruncate = false, Enum.TextYAlignment.Center, Enum.TextTruncate.AtEnd
		row.date = { l = date2 }
		if row.latest and window.Latest ~= "" then row.pill = pill(head, tostring(window.Latest or "LATEST"), false) end
		row.arrow = box({
			Name = "Arrow",
			AnchorPoint = newVector2(0.5, 0.5),
			Size = UDim2.fromOffset(30, 30),
			BackgroundTransparency = 1,
			Rotation = if row.open then 180 else 0,
			ZIndex = 3,
		}, head)
		bar(row.arrow, -5, 0, 15, 4.5, 42, color2)
		bar(row.arrow, 5, 0, 15, 4.5, -42, color2)

		local backgroundColor3 = card.BackgroundColor3
		local function light(flag: boolean)
			move(card, tweenInfo4, {
				BackgroundColor3 = if flag
					then (if row.latest then Color3.new(1, 1, 1):Lerp(result7, 0.4) else result6)
					else backgroundColor3,
			})
		end
		head.MouseEnter:Connect(guard(function()
			if not debounce or not uiKit.mouseHover() then return end
			light(true)
			pcall(uiFeedback.Play, "Hover")
		end))
		head.MouseLeave:Connect(guard(function()
			if v then light(false) end
		end))
		head.SelectionGained:Connect(guard(function() light(true) end))
		head.SelectionLost:Connect(guard(function()
			if v then light(false) end
		end))
		local hasDetails = (entry.Summary or "") ~= "" or #(entry.Sections or {}) > 0 or #(entry.Codes or {}) > 0
		if not hasDetails then
			row.arrow.Visible = false
			row.open = false
			head.Selectable = false
			head.Active = false
		end
		head.Activated:Connect(guard(function()
			if hasDetails and debounce then toggleRow(row) end
		end))
		if row.open then buildBody(row) end
		return row
	end

	local function shade(page, name: string, position: UDim2, size: UDim2, rotation: number, p: number, zIndex: number?)
		local parent = box(
			{ Name = name, Position = position, Size = size, BackgroundColor3 = result8, ZIndex = zIndex or 2 },
			page
		)
		new("UIGradient", { Rotation = rotation, Transparency = NumberSequence.new(p, 1) }, parent)
	end
	local function build()
		table.clear(list)
		if not instance then
			instance = new("ScreenGui", {
				Name = "UpdateLogGui",
				Enabled = false,
				ResetOnSpawn = false,
				IgnoreGuiInset = true,
				DisplayOrder = 9,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			})
			instance:SetAttribute("Solid", true)
			instance.Parent = player:WaitForChild("PlayerGui", 10)
			assert(instance.Parent, "no PlayerGui")
		end
		v = { rows = {}, rail = 38, listW = 600, footH = 0 }

		local back = new("TextButton", {
			Name = "Backdrop",
			Text = "",
			AutoButtonColor = false,
			Selectable = false,
			AnchorPoint = newVector2(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 600, 1, 600),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			ZIndex = 0,
		}, instance)
		back:SetAttribute("NoUIFeedback", true)
		v.back = back
		local holder = box(
			{ Name = "Holder", AnchorPoint = newVector2(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 1 },
			instance
		)
		v.holder = holder
		v.fit = new("UIScale", { Name = "Fit" }, holder)

		v.pick = box({ Name = "Pick", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0) })
		round(v.pick, 12)
		line(v.pick, 4, color3)

		local shell = box({
			Name = "Window",
			AnchorPoint = newVector2(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 1,
		}, holder)
		shell:SetAttribute("Solid", true)
		v.shell = shell
		round(box({
			Name = "Shadow",
			Position = UDim2.fromOffset(-4, 6),
			Size = UDim2.new(1, 8, 1, 6),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.66,
			ZIndex = 1,
		}, shell), 26)
		local parent = box({
			Name = "Cover",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			Active = true,
			ZIndex = 2,
		}, shell)
		round(parent, 22)
		fade(parent, result, result2)
		line(parent, 4, color)
		round(uiKit.studs(parent, 26, 0.93, 1), 22)
		local parent2 = box({
			Name = "Seam",
			Position = UDim2.fromOffset(6, 6),
			Size = UDim2.new(1, -12, 1, -12),
			BackgroundTransparency = 1,
			ZIndex = 2,
		}, parent)
		round(parent2, 17)
		line(parent2, 2, color3, 0.42)

		local head = box({ Name = "Cover", BackgroundTransparency = 1, ZIndex = 5 }, parent)
		v.head = head
		local parent3 = box({
			Name = "Icon",
			AnchorPoint = newVector2(0, 0.5),
			Position = UDim2.new(0, 26, 0.5, 0),
			Size = UDim2.fromOffset(38, 46),
			BackgroundTransparency = 1,
			Rotation = -7,
			ZIndex = 5,
		}, head)
		if data.Art and type(data.Art.Icon) == "string" and data.Art.Icon ~= "" then
			parent3.Size, parent3.Position, parent3.Rotation = UDim2.fromOffset(56, 56), UDim2.new(0, 16, 0.5, 0), 0
			new("ImageLabel", {
				Name = "Art",
				BackgroundTransparency = 1,
				Image = data.Art.Icon,
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 5,
			}, parent3)
		else
			local parent4 = box({
				Name = "Leaf",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				ZIndex = 5,
			}, parent3)
			round(parent4, 6)
			fade(parent4, result3, result4)
			line(parent4, 3, color)
			for i, xOffset in ipairs({ 22, 16, 22, 12 }) do
				box({
					Name = "Line",
					Position = UDim2.fromOffset(8, 1 + i * 8),
					Size = UDim2.fromOffset(xOffset, 3),
					BackgroundColor3 = if i == 1 then color3 else backgroundColor2,
					ZIndex = 6,
				}, parent4)
			end
		end
		local title, v2 = uiKit.Label(head, tostring(window.Title or "UPDATE LOG"), 44, {
			Name = "Title",
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(80, 0),
			Size = UDim2.new(1, -170, 1, 0),
			ZIndex = 5,
		})
		fade(title, rgb(255, 246, 214), rgb(255, 206, 104))
		if v2 then v2.Thickness = 4 end
		v.title = title
		v.x = uiKit.Close(head, {
			px = 54,
			anchor = newVector2(1, 0.5),
			position = UDim2.new(1, -20, 0.5, 0),
			z = 8,
			click = false,
			onClick = function() functions2.Close() end,
		})
		pcall(function() v.x.hit.SelectionImageObject = v.pick end)

		local under = box({ Name = "Leaves", BackgroundColor3 = backgroundColor, ZIndex = 3 }, parent)
		round(under, 14)
		line(under, 2, color2)
		v.under = under
		local page = box(
			{ Name = "Page", BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true, ZIndex = 4 },
			parent
		)
		round(page, 14)
		fade(page, result3, result4)
		line(page, 2, color2)
		v.page = page
		if data.Art and type(data.Art.Paper) == "string" and data.Art.Paper ~= "" then
			round(new("ImageLabel", {
				Name = "Paper",
				BackgroundTransparency = 1,
				Image = data.Art.Paper,
				ImageTransparency = 0.35,
				ScaleType = Enum.ScaleType.Tile,
				TileSize = UDim2.fromOffset(512, 512),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 1,
			}, page), 14)
		else
			for i = 1, 18 do
				local remainder = i * 0.618034 % 1
				local remainder2 = (i * 0.381966 + i * i * 0.0713) % 1
				box({
					Name = "Fibre",
					Position = UDim2.fromScale(remainder * 0.92 + 0.03, remainder2 * 0.92 + 0.03),
					Size = UDim2.fromOffset(i * 17 % 34 + 14, 2),
					Rotation = i * 47 % 70 - 35,
					BackgroundColor3 = backgroundColor2,
					BackgroundTransparency = 0.8,
					ZIndex = 1,
				}, page)
			end
		end
		shade(page, "BurnTop", UDim2.new(), UDim2.new(1, 0, 0, 16), 90, 0.8)
		shade(page, "BurnLeft", UDim2.new(), UDim2.new(0, 16, 1, 0), 0, 0.86)
		shade(page, "BurnRight", UDim2.new(1, -16, 0, 0), UDim2.new(0, 16, 1, 0), 180, 0.86)

		local scroll = new("ScrollingFrame", {
			Name = "List",
			Position = UDim2.fromOffset(16, 4),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			CanvasSize = UDim2.new(),
			ScrollBarThickness = 8,
			ScrollBarImageColor3 = result8,
			ScrollBarImageTransparency = 0.1,
			Selectable = false,
			ZIndex = 3,
		}, page)
		pcall(function()
			scroll.TopImage, scroll.BottomImage = scroll.MidImage, scroll.MidImage
			scroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
		end)
		v.scroll = scroll
		new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
		new(
			"UIPadding",
			{ PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) },
			scroll
		)
		shade(page, "More", UDim2.new(0, 0, 1, -26), UDim2.new(1, 0, 0, 26), -90, 0.72, 5)
		function v.lift(x: number)
			local y = math.max(0, scroll.CanvasPosition.Y + x)

			if v.lifting then v.lifting:Cancel() end
			if calm() then
				scroll.CanvasSize = UDim2.fromOffset(0, 100_000)
				scroll.CanvasPosition = newVector2(0, y)
				return
			end
			local tween = TweenService:Create(scroll, tweenInfo, { CanvasPosition = newVector2(0, y) })
			v.lifting = tween
			tween:Play()
		end

		local list2 = {}
		for _, v3 in ipairs(if type(config.Entries) == "table" then config.Entries else {}) do
			if type(v3) == "table" and type(v3.Title) == "string" then table.insert(list2, v3) end
		end
		for i, entry in ipairs(list2) do
			table.insert(v.rows, buildRow(entry, i, #list2))
		end
		v.footF = box({
			Name = "Footer",
			BackgroundTransparency = 1,
			LayoutOrder = 100_000,
			ZIndex = 1,
		}, scroll)
		local parent4 = box({
			Name = "Mark",
			AnchorPoint = newVector2(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 6),
			Size = UDim2.fromOffset(220, 12),
			BackgroundTransparency = 1,
			ZIndex = 1,
		}, v.footF)
		box({
			AnchorPoint = newVector2(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(94, 2),
			BackgroundColor3 = backgroundColor2,
			ZIndex = 1,
		}, parent4)
		box({
			AnchorPoint = newVector2(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(94, 2),
			BackgroundColor3 = backgroundColor2,
			ZIndex = 1,
		}, parent4)
		diamond(parent4, 110, 6, 10, color3, 1)
		local words2 = words(v.footF, "Words", tostring(window.Footer or ""), 19, textColor2, 1)
		words2.TextXAlignment = Enum.TextXAlignment.Center
		v.foot = text(nil, words2, 19)
	end

	local function fit(flag: boolean?)
		local absoluteSize = instance.AbsoluteSize
		if absoluteSize.X < 50 or absoluteSize.Y < 50 then return end
		local height = 0
		pcall(function() height = GuiService.TopbarInset.Height end)
		local x = absoluteSize.X - 24
		local y = math.max(160, absoluteSize.Y - height - 14)
		local isTenFootInterface = false
		pcall(function() isTenFootInterface = GuiService:IsTenFootInterface() end)
		local v2 = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
		scale = math.clamp(y / (isTenFootInterface and 820 or 950), if v2 then 0.75 else 0.58, 1.6)
		local xOffset = math.min(960, x / scale)
		local h = math.min(760, y / scale)

		local flag2 = false
		pcall(function() flag2 = uiKit.OnPhone() == true end)
		if flag2 then
			scale = 0.62
			xOffset = math.min(x, math.clamp(y * 1.4, 380, 470)) / scale
			h = math.min(760, y / scale)
		end
		xOffset = math.floor(xOffset)
		h = math.floor(h)
		local flag3 = h < 560
		v.fit.Scale = scale
		v.H = h
		v.holder.Position = UDim2.new(0.5, 0, 0, height + 6 + y / 2)
		v.holder.Size = UDim2.fromOffset(xOffset, h)
		local headH = if flag3 then 60 else 78
		v.headH = headH
		v.head.Position, v.head.Size = UDim2.fromOffset(0, 2), UDim2.new(1, 0, 0, headH)
		v.title.TextSize = if xOffset < 520 then 32 elseif flag3 then 36 else 44
		v.page.Position, v.page.Size = UDim2.fromOffset(16, headH), UDim2.new(1, -32, 1, -headH - 20)
		v.under.Position, v.under.Size = UDim2.fromOffset(18, headH + 6), UDim2.new(1, -36, 1, -headH - 20)
		v.rail = if xOffset < 640 then 30 else 38
		v.scroll.Size = UDim2.fromOffset(xOffset - 32 - 16 - 8, h - headH - 20 - 8)
		v.listW = xOffset - 32 - 16 - 8 - 8 - 14
		for _, row in ipairs(v.rows) do
			row.card.Position, row.card.Size = UDim2.fromOffset(v.rail, 0), UDim2.new(0, v.listW - v.rail, 1, 0)
		end
		layoutAll(flag)
	end

	local function throwing(): boolean
		return player:GetAttribute("IsThrowing") == true or player:GetAttribute("InThrowCinematic") == true
	end
	local function version(): number
		return tonumber(config.Version) or 0
	end
	local function seen(): number
		return tonumber(hook("getSeen")) or 0
	end

	local function show(p: number)
		if not v then
			build()
			task.wait()
			if p ~= count2 or not debounce then return end
		end
		flag = true
		if hook("openMenu", instance, v.shell, functions2.Close) == false then
			flag = false
			if p == count2 then debounce = false end
			return
		end
		if p ~= count2 or not debounce then return end
		still()
		for _, row in ipairs(v.rows) do
			row.open = row.latest
			wake(row)
		end

		v.holder.Visible = false
		instance.Enabled = true
		task.wait()
		if not v then return end
		v.holder.Visible = true
		if p ~= count2 or not debounce then return end
		fit(true)
		v.scroll.CanvasPosition = Vector2.zero
		listen(instance:GetPropertyChangedSignal("AbsoluteSize"), function()
			if v and debounce then
				v.shell.Size = UDim2.fromScale(1, 1)
				fit(true)
				fn4(2)
			end
		end)
		for _, attributeName in ipairs({ "IsThrowing", "InThrowCinematic" }) do
			listen(player:GetAttributeChangedSignal(attributeName), function()
				if throwing() then
					functions2.Close()
				end
			end)
		end
		if data.padHandled ~= true then
			listen(UserInputService.InputBegan, function(input)
				if input.KeyCode == Enum.KeyCode.ButtonB then functions2.Close() end
			end)
		end

		v.shell.Size = UDim2.new(1, 0, 0, v.headH + 70)
		move(v.shell, tweenInfo2, { Size = UDim2.new(1, 0, 0, v.H) })
		if
			data.padHandled ~= true
			and v.rows[1]
			and string.find(UserInputService:GetLastInputType().Name, "Gamepad", 1, true)
		then
			GuiService.SelectedObject = v.rows[1].head
		end
		hook("sound", "open")
		if version() > seen() then
			hook("setSeen", version())
		end
		fn4(3)
	end

	function functions2.Open()
		local success, result = pcall(function()
			if debounce then return true end
			if count >= 3 or throwing() then
				return false
			end
			debounce = true
			count2 += 1
			local v = count2
			task.spawn(guard(function() show(v) end))
			return debounce
		end)
		if not success then fn(tostring(result)) end
		return success and result == true
	end
	function functions2.Close()
		if not debounce then return end
		debounce = false
		count2 += 1
		local thisCount = count2
		silence()
		dropSelection()
		giveBack()
		local success, result = pcall(function()
			if not instance or not v or not instance.Enabled then return end
			hook("sound", "close")
			local done = false
			local function off()
				if done or thisCount ~= count2 then return end
				done = true
				still()
				instance.Enabled = false
			end

			if calm() then
				off()

				return
			end
			move(v.shell, tweenInfo3, { Size = UDim2.new(1, 0, 0, v.headH + 70) })
			task.delay(tweenInfo3.Time + 0.02, guard(off))
		end)
		if not success then fn(tostring(result)) end
	end
	function functions2.Toggle()
		if debounce then
			functions2.Close()
		else
			functions2.Open()
		end
	end
	function functions2.IsOpen()
		return debounce
	end
	function functions2.Unread(): boolean
		return count < 3 and version() > seen()
	end
	function functions2.Gui()
		return instance
	end
	function functions2.Destroy()
		functions2.Close()
		count2 += 1
		silence()
		still()
		v = nil
		pcall(function()
			if instance then instance:Destroy() end
		end)
		instance = nil
	end
	return functions2
end