local RunService = game:GetService("RunService")
local FredokaOne = Enum.Font.FredokaOne
local color = Color3.fromRGB(18, 18, 22)
local white = Color3.new(1, 1, 1)
local function rgb(red, green, blue): Color3
	return Color3.fromRGB(red, green, blue)
end
local hits = {
	hit = { size = 38, a = rgb(255, 255, 255), b = rgb(255, 226, 128), life = 0.72, up = 104 },
	accent = { size = 54, a = rgb(255, 226, 120), b = rgb(255, 104, 34), life = 0.95, up = 122 },
	crit = { size = 66, a = rgb(255, 255, 190), b = rgb(255, 176, 16), life = 1.2, up = 134, tag = "CRITICAL" },
	rush = { size = 44, a = white, b = rgb(120, 220, 255), life = 0.62, up = 96 },
	finish = { size = 84, a = rgb(255, 240, 170), b = rgb(255, 74, 62), life = 1.35, up = 120, tag = "FINISHER" },
	throw = { size = 72, a = white, b = rgb(110, 196, 255), life = 1.35, up = 90, tag = "THROW" },
	perfect = {
		size = 94,
		a = rgb(255, 255, 200),
		b = rgb(255, 160, 20),
		life = 1.7,
		up = 80,
		tag = "PERFECT THROW",
		rainbow = true,
	},
	other = { size = 21, a = rgb(236, 240, 255), b = rgb(196, 206, 232), life = 0.55, up = 62 },
}
local Numbers = {}
Numbers.__index = Numbers
local function comma(x: number)
	local v = tostring(math.floor(x + 0.5))

	while true do
		local count
		v, count = v:gsub("^(%d+)(%d%d%d)", "%1,%2")
		if count == 0 then return v end
	end
end
Numbers.Comma = comma
local function label(parent, zIndex)
	local textLabel = Instance.new("TextLabel")
	local udim = UDim2.fromOffset(600, 120)
	local vector2 = Vector2.new(0.5, 0.5)
	textLabel.BackgroundTransparency = 1
	textLabel.Font = FredokaOne
	textLabel.TextColor3 = white
	textLabel.Size = udim
	textLabel.AnchorPoint = vector2
	textLabel.ZIndex = zIndex
	local uiStroke = Instance.new("UIStroke")
	local round = Enum.LineJoinMode.Round
	uiStroke.Color = color
	uiStroke.LineJoinMode = round
	uiStroke.Parent = textLabel
	textLabel.Parent = parent
	return textLabel, uiStroke
end
function Numbers.new(gui)
	local self = setmetatable({ gui = gui, live = {}, free = {}, col = 0, others = 0 }, Numbers)
	self.conn = RunService.RenderStepped:Connect(function(dt) self:_step(dt) end)
	return self
end
function Numbers:_take()
	local v = table.remove(self.free)
	if v then return v end
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency, frame.Size, frame.AnchorPoint = 1, UDim2.fromOffset(4, 4), Vector2.new(0.5, 0.5)
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = frame
	local state = { f = frame, sc = uiScale }
	state.sh, state.shs = label(frame, 1)
	state.sh.TextColor3 = color
	state.l, state.s = label(frame, 2)
	state.g = Instance.new("UIGradient")
	state.g.Rotation = 90
	state.g.Parent = state.l
	state.t, state.ts = label(frame, 2)
	frame.Parent = self.gui
	return state
end

function Numbers:Pop(at, p: number, kind: string, own: boolean, flag: boolean?, value: number?)
	local hit = hits[not own and kind ~= "throw" and kind ~= "perfect" and "other" or flag and kind ~= "perfect" and kind ~= "finish" and "crit" or kind]
		or hits.hit
	if hit == hits.other then
		if self.others >= 6 then return end
		self.others += 1
	end
	while #self.live > 16 do
		self:_drop(1)
	end
	local viewportSize = workspace.CurrentCamera.ViewportSize
	local ui = math.clamp(viewportSize.Y / 760, 0.68, 1.15)
	local result = self:_take()
	local product = hit.size
		* (if kind == "rush" then 1 + 0.07 * (value or 1) else 1)
		* (not own and hit ~= hits.other and 0.62 or 1)
	local textSize = math.min(96, product)
	result.k = product / textSize * ui
	local text = comma(p) .. ((hit == hits.crit or hit == hits.finish or hit == hits.perfect) and "!" or "")
	for _, guiObject in ipairs({ result.l, result.sh }) do
		guiObject.Text = text
		guiObject.TextSize = textSize
	end
	result.sh.Position, result.l.Position = UDim2.new(0.5, 0, 0.5, textSize * 0.075), UDim2.fromScale(0.5, 0.5)
	local thickness = math.max(2, textSize * 0.095)
	local s, shs = result.s, result.shs
	s.Thickness = thickness
	shs.Thickness = thickness
	local v = if kind == "rush" then Color3.fromHSV((0.52 + 0.11 * (value or 1)) % 1, 0.62, 1) else hit.b
	result.g.Color = ColorSequence.new(hit.a, v)
	result.t.Text = if hit.tag and (own or hit ~= hits.crit) then hit.tag else ""
	result.t.TextSize = math.max(14, textSize * 0.3)
	result.t.Position = UDim2.new(0.5, 0, 0.5, -textSize * 0.66)
	result.t.TextColor3 = v:Lerp(white, 0.45)
	result.ts.Thickness = math.max(1.6, result.t.TextSize * 0.12)
	self.col = (self.col + 1) % 4
	local side = (self.col % 2 == 0 and 1 or -1) * (self.col < 2 and 1 or 0.5)
	result.at = at
	result.st = hit
	result.time = 0
	result.ui = ui
	result.side = side
	result.kind = kind
	result.own = own
	result.dx = side * (hit == hits.other and 26 or 58) * (0.8 + 0.4 * math.random())
	result.rot = side * ((hit == hits.crit or hit == hits.finish) and 7 or 4)
	local f, f2 = result.f, result.f
	f.Visible = true
	f2.ZIndex = if own then 5 else 1
	table.insert(self.live, result)
end
function Numbers:_drop(index: number)
	local v = table.remove(self.live, index)
	if v.st == hits.other then self.others -= 1 end
	v.f.Visible = false
	table.insert(self.free, v)
end
local function out(x)
	return 1 - (1 - x) ^ 3
end
function Numbers:_step(dt: number)
	local currentCamera = workspace.CurrentCamera
	local viewportSize = currentCamera.ViewportSize
	for i = #self.live, 1, -1 do
		local entry = self.live[i]
		entry.time += dt
		local st, time = entry.st, entry.time
		if time >= st.life then
			self:_drop(i)
		else
			local xOffset, yOffset, visible

			if typeof(entry.at) == "Vector2" then
				xOffset = entry.at.X * viewportSize.X
				yOffset = entry.at.Y * viewportSize.Y
				visible = true
			else
				local viewportPoint, onScreen = currentCamera:WorldToViewportPoint(entry.at)
				xOffset = viewportPoint.X
				yOffset = viewportPoint.Y
				visible = onScreen and viewportPoint.Z > 0
			end
			entry.f.Visible = visible
			if visible then
				local ratio = time / st.life
				local result = out(math.min(1, time / 0.42))
				xOffset += entry.dx * entry.ui * result
				yOffset += (-st.up * result + 46 * ratio * ratio) * entry.ui

				xOffset = math.clamp(xOffset, viewportSize.X * 0.06, viewportSize.X * 0.94)
				yOffset = math.clamp(yOffset, viewportSize.Y * 0.14, viewportSize.Y * 0.8)
				entry.f.Position = UDim2.fromOffset(xOffset, yOffset)
				local v
				if time < 0.07 then
					v = 0.35 + 1 * (time / 0.07)
				elseif time < 0.17 then
					v = 1.35 - 0.35 * out((time - 0.07) / 0.1)
				else
					v = 1
				end
				entry.sc.Scale = entry.k * v * (1 - 0.18 * ratio * ratio)
				entry.f.Rotation = entry.rot * (1 - 0.6 * result)
					+ (if (st == hits.crit or st == hits.finish or st == hits.perfect) and time < 0.3 then math.sin(time * 70) * 5 * (1 - time / 0.3) else 0)
				local clamped = math.clamp((time - st.life * 0.7) / (st.life * 0.3), 0, 1)
				if st == hits.other then clamped = math.max(clamped, 0.25) end
				local l, sh, t = entry.l, entry.sh, entry.t
				l.TextTransparency = clamped
				sh.TextTransparency = clamped
				t.TextTransparency = clamped
				local s, shs, ts = entry.s, entry.shs, entry.ts
				s.Transparency = clamped
				shs.Transparency = clamped
				ts.Transparency = clamped
				if st.rainbow then
					entry.g.Color = ColorSequence.new(
						Color3.fromHSV(time * 0.9 % 1, 0.3, 1),
						Color3.fromHSV((time * 0.9 + 0.18) % 1, 0.85, 1)
					)
				end
			end
		end
	end
end
function Numbers:Clear()
	while #self.live > 0 do
		self:_drop(1)
	end
end
return Numbers