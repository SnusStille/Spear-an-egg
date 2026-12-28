local ReplicatedStorage = game:GetService("ReplicatedStorage")
local parent = script.Parent
local HuntUI = require(parent:WaitForChild("HuntUI"))
local HS, Word = HuntUI.HS, HuntUI.Word
local Shared = ReplicatedStorage:WaitForChild("Shared")
local RarityRatingConfig = require(Shared:WaitForChild("RarityRatingConfig"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local HuntNum = require(parent:WaitForChild("HuntNum"))
local color = Color3.fromRGB(18, 18, 22)
local white = Color3.new(1, 1, 1)
local _ = Color3.fromRGB(255, 206, 96)
local function seg(p, p2, p3): number
	return math.clamp((p - p2) / (p3 - p2), 0, 1)
end
local function smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function outc(value: number): number
	return 1 - (1 - math.clamp(value, 0, 1)) ^ 3
end
local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end

local HuntUI3 = setmetatable({}, { __index = HuntUI })
HuntUI3.__index = HuntUI3
function HuntUI3.new(p)
	return setmetatable(HuntUI.new(p), HuntUI3)
end

function HuntUI3:_strip()
	if self.st then return self.st end
	local ui, ctx = self.ui, self.show.ctx
	local root = new("CanvasGroup", {
		Name = "WorldStrip",
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14 * ui),
		Size = UDim2.fromOffset(460 * ui, 88 * ui),
		ZIndex = 18,
	}, ctx.gui)
	local st = { root = root, u = 0, to = 0, a = 0, want = 1, pop = 0 }
	st.scale = new("UIScale", {}, root)
	local frame = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44 * ui) }, root)
	st.name = HS.Text(frame, { text = "", size = 28 * ui, ramp = HS.Ramps.White, sizeU = UDim2.new(1, 0, 1, 0), z = 3 })
	st.grad = st.name:FindFirstChildWhichIsA("UIGradient")
	local frame2 = new("Frame", {
		BackgroundColor3 = Color3.fromRGB(30, 28, 44),
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 54 * ui),
		Size = UDim2.fromOffset(330 * ui, 7 * ui),
		ZIndex = 2,
	}, root)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame2)
	new("UIStroke", { Color = color, Thickness = 2.6 * ui }, frame2)
	st.fill = new(
		"Frame",
		{ BackgroundColor3 = white, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), ZIndex = 3 },
		frame2
	)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, st.fill)
	st.fg = new("UIGradient", { Color = ColorSequence.new(white, white) }, st.fill)
	local order = ctx.order or 1
	for i = 1, order - 1 do
		new("Frame", {
			BackgroundColor3 = color,
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(i / order, 0.5),
			Size = UDim2.new(0, 2 * ui, 1, 0),
			ZIndex = 4,
		}, frame2)
	end
	st.dot = new("Frame", {
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(15 * ui, 15 * ui),
		Rotation = 45,
		ZIndex = 5,
	}, frame2)
	new("UIStroke", { Color = color, Thickness = 2.6 * ui }, st.dot)
	new("UICorner", { CornerRadius = UDim.new(0, 3 * ui) }, st.dot)

	local sealHeld = ctx.data and ctx.data.SealHeld
	if sealHeld then
		st.lock = new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = sealHeld.icon,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 192 * ui, 0, 48 * ui),
			Size = UDim2.fromOffset(44 * ui, 44 * ui),
			ZIndex = 6,
		}, root)
		st.lockScale = new("UIScale", {}, st.lock)
		st.lockName = HS.Text(root, {
			text = string.upper(sealHeld.name) .. " IS SEALED",
			size = 14 * ui,
			ramp = HS.Ramps.White,
			sizeU = UDim2.new(1, 0, 0, 18 * ui),
			z = 3,
		})
		st.lockName.Position, st.lockName.AnchorPoint, st.lockName.Visible = UDim2.new(0.5, 0, 0, 74 * ui), Vector2.new(0.5, 0.5), false
	end
	self.st = st
	return st
end
local function nameOf(name: string, luck: number?)
	return string.upper(name) .. (if luck and luck > 1 then "   " .. HuntNum.Text(luck) else "")
end
function HuntUI3:at(name: string, color: Color3, luck: number?, p: number, flag: boolean?)
	local strip = self:_strip()
	local to = math.max(strip.to, p)
	strip.want = 1
	strip.to = to
	strip.pop = if flag then 1.5 else 1
	strip.color = color
	strip.name.Text = nameOf(name, luck)
	local ramp = HuntUI.ramp(color)
	if strip.grad then strip.grad.Color = ColorSequence.new(ramp[1], ramp[2]) end
	strip.fg.Color = ColorSequence.new(color:Lerp(white, 0.35), color)
	strip.dot.BackgroundColor3 = color:Lerp(white, 0.55)
end
function HuntUI3:release()
	local zone = (self.show.ctx.zones or {})[1]
	if zone then
		self:at(zone.DisplayName, zone.Accent, RarityRatingConfig.WorldLuckOf(zone.Id), 0.02)
	end
end
function HuntUI3:cross(p)
	local world = p.world
	self:at(world.name, world.color, world.luck, (world.order - 0.35) / (self.show.ctx.order or 1))
end
function HuntUI3:smash(p)
	self:cross(p)
end
function HuntUI3:arrive()
	for _, word in ipairs(self.words) do
		word:destroy()
	end
	self.words = {}
end

local function chances(data)
	local zoneId = data and data.ZoneId
	local rollLuck = data and tonumber(data.RollLuck)
	if type(zoneId) ~= "string" or not rollLuck then return {} end
	local PetConfig = require(Shared:WaitForChild("PetConfig"))
	local valuesByKey = {}
	local success, result = pcall(function()
		if data.Void then
			return (RarityRatingConfig.VoidChances(RarityRatingConfig.VoidWorld(zoneId), rollLuck))
		end
		return (RarityRatingConfig.Chances(zoneId, rollLuck))
	end)
	if not success or type(result) ~= "table" then return {} end
	for k, v in pairs(result) do
		local result2 = PetConfig.Get(k)
		if result2 and v > 0 then
			valuesByKey[result2.Rarity] = (valuesByKey[result2.Rarity] or 0) + v
		end
	end
	local list = {}
	for k, value in pairs(valuesByKey) do
		local rarity = PetConfig.GetRarity(k)
		table.insert(list, { k, 1 / value, rarity and rarity.Order or 0, rarity and rarity.Color or white })
	end
	table.sort(list, function(a, b) return a[3] > b[3] end)
	local result2 = {}
	for i = math.min(3, #list), 1, -1 do
		table.insert(result2, list[i])
	end
	return result2
end
function HuntUI3:odds()
	local strip = self:_strip()
	local ui = self.ui
	if strip.oddsRow then return end
	local list = chances(self.show.ctx.data)
	if #list == 0 then return end
	local v = if strip.lock then 98 else 78
	strip.root.Size = UDim2.fromOffset(460 * ui, (v + 16) * ui)
	strip.oddsRow = new("Frame", {
		Name = "RealOdds",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, v * ui),
		Size = UDim2.new(1, 0, 0, 26 * ui),
	}, strip.root)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 16 * ui),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, strip.oddsRow)
	for layoutOrder, item in ipairs(list) do
		local textLabel = new("TextLabel", {
			LayoutOrder = layoutOrder, BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 24 * ui), AutomaticSize = Enum.AutomaticSize.X,
			Font = Enum.Font.FredokaOne, TextSize = math.max(13, 18 * ui), TextColor3 = item[4]:Lerp(white, 0.3),
			Text = string.upper(item[1]) .. "  "
				.. NumberFormat.OddsShort(
					if item[2] < 10 then math.max(1, math.floor(item[2] * 10 + 0.5) / 10) else item[2],
					"1 IN "
				),
		}, strip.oddsRow)
		new("UIStroke", { Color = color, Thickness = 2.4 * ui, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
	end
end
function HuntUI3:catch()
	local ctx = self.show.ctx
	self:at(ctx.dest.name, ctx.dest.color, ctx.data.WorldLuck, 1, true)
	self:odds()
	self.stOut = 2.6
	local st = self.st
	if st and st.lock then
		st.lockName.Visible = true
		task.spawn(function()
			for i = 1, 16 do
				if not st.lock.Parent then return end
				local remaining = 1 - i / 16
				st.lockScale.Scale, st.lock.Rotation = remaining * 0.45 + 1, remaining * 18 * math.sin(i * 1.9)
				task.wait(0.03)
			end
			st.lockScale.Scale, st.lock.Rotation = 1, 0
		end)
	end
end
function HuntUI3:skip()
	HuntUI.skip(self)
	if self.st then self.st.want = 0 end
	if self.dimRow then self:sightEnd() end
end

function HuntUI3:sight(p)
	local _ = self.show.scope.eggs[p.i]
	local hatch = self.show.ctx.hatchOf(p.i)
	local rating = HuntNum.Rating(hatch)
	if rating then
		local _ = "1 IN "
			.. (if rating >= 1_000_000 then NumberFormat.Abbreviate(rating) else NumberFormat.Commas(math.floor(rating + 0.5)))
	end
	if self.st then self.st.want = 0 end
end
function HuntUI3:sightDim()
	self.dimRow = true
end

function HuntUI3:comboHit(p)
	if not p.mult then return end
	local entry, entry2, entry3 = p.mult[1], p.mult[2], p.mult[3]
	local color
	if entry3 then
		color = (HuntUI.mutationRamp(entry3) or { white, Color3.fromRGB(255, 206, 96) })[2]
	else
		color = Color3.fromRGB(255, 206, 96)
	end
	local small = entry
	if entry3 then
		pcall(function()
			small = require(game:GetService("ReplicatedStorage").Shared.EggMutationLooks).DisplayName(entry3, "Normal")
				or entry
		end)
	end
	local x = if p.i % 2 == 0 then 0.7 else 0.3
	table.insert(self.words, Word.new(self.show.ctx.folder, {
		text = HuntNum.Text(entry2),
		small = string.upper(small),
		color = color,
		x = x,
		y = 0.3,
		h = 0.24,
		wmax = 0.34,
		tilt = if x > 0.5 then -8 else 8,
		life = 0.95,
		depth = function(): number return 5 end,
	}))
end
function HuntUI3:sightEnd()
	self.dimRow = nil
end
function HuntUI3:phase(p)
	HuntUI.phase(self, p)
	if p.name == "aim" then
		self.hl = new("Highlight", {
			FillTransparency = 1,
			OutlineTransparency = 0,
			OutlineColor = Color3.fromRGB(255, 190, 40),
			DepthMode = Enum.HighlightDepthMode.Occluded,
		}, self.show.ctx.folder)
	elseif self.hl then
		self.hl:Destroy()
		self.hl = nil
	end
	if
		(p.name == "rite" or p.name == "burst" or p.name == "rush" or p.name == "dive" or p.name == "judge")
		and self.st
	then
		self.st.want = 0
	end
end
function HuntUI3:step(dt: number)
	HuntUI.step(self, dt)
	local st = self.st
	if st then
		if self.stOut then
			self.stOut -= dt
			if self.stOut <= 0 then
				self.stOut = nil
				st.want = 0
			end
		end
		st.a += (st.want - st.a) * (1 - math.exp(-dt / 0.09))
		st.u += (st.to - st.u) * (1 - math.exp(-dt / 0.16))
		st.pop *= math.exp(-dt / 0.12)
		st.root.GroupTransparency = 1 - st.a
		st.root.Visible = st.a > 0.01
		st.fill.Size = UDim2.fromScale(math.clamp(st.u, 0, 1), 1)
		st.dot.Position = UDim2.fromScale(math.clamp(st.u, 0, 1), 0.5)
		st.scale.Scale = 1 + 0.1 * st.pop
	end

	local scope = self.show.scope
	if self.hl and scope then
		local egg = scope.eggs[scope.index]
		if egg and self.hl.Adornee ~= egg.model then
			self.hl.Adornee = egg.model
			local _, saturation = egg.color:ToHSV()
			self.hl.OutlineColor = if saturation < 0.3 then Color3.fromRGB(255, 190, 40) else egg.color
		end
	end
end
function HuntUI3:destroy()
	HuntUI.destroy(self)
	if self.hl then self.hl:Destroy() end
	if self.st then
		self.st.root:Destroy()
		self.st = nil
	end
end
return HuntUI3