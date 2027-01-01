local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local HudStyle = require(Shared:WaitForChild("HudStyle"))
local UIKit = require(Shared:WaitForChild("UIKit"))
local GiantEggConfig = require(Shared:WaitForChild("GiantEggConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local MutationConfig = require(Shared:WaitForChild("MutationConfig"))
local ViewportModelCache = require(Shared:WaitForChild("ViewportModelCache"))
local VisualMutation = require(Shared:WaitForChild("VisualMutation"))
local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local CardGlam = require(Shared:WaitForChild("CardGlam"))
local color = Color3.fromRGB(18, 18, 22)
local white = Color3.new(1, 1, 1)
local function rgb(red, green, blue): Color3
	return Color3.fromRGB(red, green, blue)
end
local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end
local function tween(instance, duration, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end
local function corner(parent, offset)
	new("UICorner", { CornerRadius = UDim.new(0, offset) }, parent)
end
local function look(parent, instance, degrees, p)
	local cframe, size = instance:GetBoundingBox()
	instance:PivotTo(instance:GetPivot() - cframe.Position)
	instance.Parent = parent
	local currentCamera = new("Camera", { FieldOfView = 30 }, parent)
	parent.CurrentCamera = currentCamera
	local product = size.Magnitude / 2 / 0.2679491924311227 * p
	local function aim(degrees)
		local lookVector = (CFrame.Angles(0, math.rad(degrees), 0) * CFrame.Angles(math.rad(-12), 0, 0)).LookVector
		currentCamera.CFrame = CFrame.lookAt(-lookVector * product, Vector3.new(0, -size.Y * 0.03, 0))
	end
	aim(degrees)
	return aim
end
local function pet(parent, childName, kind: string?, value: number?)
	local pets = ReplicatedStorage:WaitForChild("Assets"):FindFirstChild("Pets")
	local model = pets and pets:FindFirstChild(childName)
	if not model or not model:IsA("Model") then return nil end
	local clone = ViewportModelCache.Clone(model)
	local _, size = clone:GetBoundingBox()
	local max = math.max(size.X, size.Y, size.Z)
	if max <= 0 then clone:Destroy() return nil end
	if max < 4 then
		pcall(function() clone:ScaleTo(clone:GetScale() * (6 / max)) end)
	end
	local aim = look(parent, clone, 215, value or 0.7)
	if kind and kind ~= "Normal" then
		task.spawn(pcall, VisualMutation.ApplyAsync, clone, childName, kind)
	end
	return aim
end
local function deep(c, value): Color3
	local hue, saturation = c:ToHSV()
	if hue > 0.08 and hue < 0.2 then hue = math.max(0.045, hue - 0.075 * (1 - value)) end
	return Color3.fromHSV(hue, math.clamp(saturation * 1.05 + 0.12, 0, 0.92), value)
end
local function tones(drop)
	local c = drop.g[1]:Lerp(drop.c, 0.6)
	return deep(c, 0.86), deep(drop.c, 0.46), deep(drop.c, 0.17)
end

local v = { Ambient = rgb(180, 180, 190), LightColor = white, LightDirection = Vector3.new(-1, -1.4, -0.6) }

local Reward = {}

function Reward.Show(parent, data, callback, callback2)
	local viewportSize = workspace.CurrentCamera.ViewportSize
	local scale = math.clamp(math.min((viewportSize.X - 40) / 920, viewportSize.Y / 560), 0.24, 1.02)
	local frame = new("Frame", {
		Name = "Reward",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.45),
		Size = UDim2.fromOffset(880, 470),
		BackgroundTransparency = 1,
		ZIndex = 20,
	}, parent)
	local uiScale = new("UIScale", { Scale = scale * 0.5 }, frame)
	tween(uiScale, 0.3, { Scale = scale }, Enum.EasingStyle.Back)
	local drops = data.shopDrops or GiantEggConfig.Drops
	local tier = math.clamp(data.tier or 1, 1, #drops)
	local drop = drops[tier]
	local cardGlam = CardGlam.New(frame)
	local frame2 = new("Frame", {
		Name = "RewardShade",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 600, 1, 600),
		BackgroundColor3 = rgb(6, 4, 16),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 18,
	}, parent)
	tween(frame2, 0.25, { BackgroundTransparency = 0.42 })
	frame.Destroying:Connect(function()
		if frame2.Parent then frame2:Destroy() end
	end)
	local done = false
	local function close()
		if done then return end
		done = true
		tween(uiScale, 0.16, { Scale = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(frame2, 0.2, { BackgroundTransparency = 1 })
		task.delay(0.18, function()
			frame:Destroy()
			if callback2 then callback2() end
		end)
	end

	local frame3 = new("Frame", {
		Name = "Card",
		Position = UDim2.fromOffset(-18, -16),
		Size = UDim2.fromOffset(916, 502),
		BackgroundColor3 = rgb(18, 16, 30),
		BorderSizePixel = 0,
		ZIndex = 19,
	}, frame)
	corner(frame3, 28)
	new("UIStroke", { Color = color, Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame3)
	local plate = cardGlam:Plate(frame3, {
		r = 28,
		z = 19,
		top = rgb(92, 70, 176),
		mid = rgb(44, 32, 98),
		bot = rgb(16, 12, 40),
		blobs = { rgb(146, 104, 255), rgb(70, 60, 200) },
		motes = 14,
		every = 4.2,
	})
	local rim = cardGlam:Rim(frame3, 28, 3.5, rgb(206, 184, 255), rgb(70, 50, 140), 20)
	local instance = cardGlam:Title(frame, data.title or "WHAT IS INSIDE?", {
		size = 38,
		width = 880,
		y = 4,
		z = 40,
		step = 0.02,
		delay = 0.1,
		wave = 2.2,
		ramp = { white, rgb(206, 190, 255) },
	})

	local frame4 = new("Frame", {
		Name = "Reel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(440, 185),
		Size = UDim2.fromOffset(908, 0),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 21,
	}, frame)
	corner(frame4, 16)
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(10, 8, 22)),
			ColorSequenceKeypoint.new(0.5, rgb(26, 20, 50)),
			ColorSequenceKeypoint.new(1, rgb(10, 8, 22)),
		}),
	}, frame4)
	local uiStroke = new("UIStroke", {
		Color = color,
		Thickness = 4,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Enabled = false,
	}, frame4)
	local function edge(xScale, p: number)
		local frame = new("Frame", {
			Position = UDim2.fromScale(xScale, 0),
			Size = UDim2.fromScale(0.17, 1),
			BackgroundColor3 = rgb(12, 9, 26),
			BorderSizePixel = 0,
			ZIndex = 32,
		}, frame4)
		new("UIGradient", { Transparency = NumberSequence.new(p, 1 - p) }, frame)
	end
	edge(0, 0)
	edge(0.83, 1)

	local list = {}

	local success, worldPets = pcall(PetConfig.GetWorldPets, data.world or "")
	if data.shopDrops then
		-- Match each cell's model to its actual odds, including rare drops.
		for _, option in drops do table.insert(list, option.spec) end
		worldPets = {}
	end
	for _, v2 in ipairs(success and type(worldPets) == "table" and worldPets or {}) do
		if PetConfig.IsReal(v2) and ReplicatedStorage.Assets.Pets:FindFirstChild(v2.Id) then
			table.insert(list, v2)
		end
	end
	if not data.shopDrops then table.sort(
		list,
		function(a, b)
			return (PetConfig.GetMoneyPerSecond(a) or 0) < (PetConfig.GetMoneyPerSecond(b) or 0)
		end
	) end

	local random = Random.new()
	local function kindFor(tier)
		local max = #list
		if data.shopDrops then return tier end
		if max == 0 then return nil end
		if tier >= 4 then return max end
		local value = if tier == 1 then 1 elseif tier == 2 then 2 else max - 2
		local value2 = if tier == 1 then max - 2 else max - 1
		local min = math.clamp(value, 1, max)
		local max2 = math.clamp(value2, min, max)
		return random:NextInteger(min, max2)
	end
	local v2 = 44 + random:NextInteger(0, 3)
	local list2 = {}

	for i = 0, v2 + 6 do
		if i == v2 then
			list2[i] = { tier = tier, win = true }
		else
			local number = random:NextNumber()
			local tier2 = #drops
			for j, drop2 in ipairs(drops) do
				number -= drop2.chance
				if number < 0 then
					tier2 = j
					break
				end
			end

			local kind
			if data.shopDrops then
				-- Keep the reel legible without scheduling any near misses.
				local used = {}
				for offset = 1, 8 do
					local previous = list2[i-offset]
					if previous and previous.kind then
						used[previous.kind] = (used[previous.kind] or 0) + 1
					end
				end
				for offset = 0, #drops-1 do
					local k = (tier2 + offset - 1) % #drops + 1
					if (used[k] or 0) < 3 and (not list2[i-1] or list2[i-1].kind ~= k) then
						tier2 = k
						break
					end
				end
			end
			for _ = 1, (if data.shopDrops then 1 else 24) do
				kind = kindFor(tier2)
				if kind == nil then
					break
				end
				local count = 0
				for j = 1, 8 do
					local item = list2[i - j]
					if item and item.kind == kind then count += 1 end
				end
				if count < 3 and (not list2[i - 1] or list2[i - 1].kind ~= kind) then
					break
				end
			end
			list2[i] = { tier = tier2, kind = kind }
		end
	end
	local colorSequences = {}
	local colors = {}
	for i, drop2 in ipairs(drops) do
		local color2, color3, v3 = tones(drop2)
		colorSequences[i] = ColorSequence.new({
			ColorSequenceKeypoint.new(0, v3:Lerp(rgb(16, 14, 26), 0.35)),
			ColorSequenceKeypoint.new(0.55, color3),
			ColorSequenceKeypoint.new(1, color2),
		})
		colors[i] = GiantEggConfig.Colors(drop2)
	end
	local list3 = {}
	for i = 1, 9 do
		local frame5 = new("Frame", {
			Name = "Cell",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(152, 212),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 23,
		}, frame4)
		corner(frame5, 13)
		local fg = new("UIGradient", { Rotation = 90 }, frame5)
		local st = new(
			"UIStroke",
			{ Color = color, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
			frame5
		)
		local frame6 = new("Frame", {
			Position = UDim2.new(0, 7, 1, -13),
			Size = UDim2.new(1, -14, 0, 7),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = 25,
		}, frame5)
		corner(frame6, 4)
		local bg = new("UIGradient", {}, frame6)
		local nm = UIKit.Label(frame5, "", 15, {
			Position = UDim2.new(0, 6, 1, -36),
			Size = UDim2.new(1, -12, 0, 20),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 27,
		})
		list3[i] = {
			f = frame5,
			fg = fg,
			st = st,
			bg = bg,
			nm = nm,
			sc = new("UIScale", {}, frame5),
			n = nil,
			pic = nil,
		}
	end

	local dict = {}
	local picture2
	local function picture(id, p)
		local viewportFrame = new("ViewportFrame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(156, 176),
			Ambient = v.Ambient,
			LightColor = v.LightColor,
			LightDirection = v.LightDirection,
			Visible = false,
			ZIndex = 26,
		}, frame4)
		pcall(pet, viewportFrame, id, p, 0.72)
		if data.shopDrops and (not p or p == "Normal") then
			local source = ReplicatedStorage.Assets.Pets:FindFirstChild(id)
			if source then ViewportModelCache.BindPortrait(viewportFrame, source) end
		end
		return viewportFrame
	end
	task.spawn(function()
		picture2 = picture(data.pet.id, if data.shopDrops then data.pet.visual else nil)
		for i = 1, 3 do
			for j, item in ipairs(list) do
				if done or not frame.Parent then return end
				if data.shopDrops or j < #list or i == 1 then
					dict[j] = dict[j] or {}
					-- Cache a small set of reusable cells.
					table.insert(dict[j], { v = picture(item.Id), free = true })
				end
				if (j + i) % 2 == 0 then task.wait() end
			end
		end
	end)
	local function give(state)
		if state.pic then return end
		local item = list2[state.n]
		if item and item.win then
			state.pic = picture2 and { v = picture2, free = true } or nil
		elseif item and item.kind and dict[item.kind] then
			for _, pic in ipairs(dict[item.kind]) do
				if pic.free then
					state.pic = pic
					break
				end
			end
		end

		if state.pic then
			state.pic.free = false
			state.pic.v.Visible = true
		end
	end
	local function lay(x)
		local start = math.floor(x) - 4
		for i = start, start + 8 do
			local state = list3[i % 9 + 1]
			if state.n ~= i then
				if state.pic then
					state.pic.v.Visible = false
					state.pic.free = true
					state.pic = nil
				end
				state.n = i
				local item = list2[i]
				state.f.Visible = item ~= nil
				if item then
					state.fg.Color = colorSequences[item.tier]
					state.bg.Color = colors[item.tier]
					state.st.Color = if item.tier >= 3 then drops[item.tier].g[1] else color
					state.nm.Text = if item.win then data.pet.name
						elseif item.kind then list[item.kind].DisplayName
						else "?"
				end
			end
			if list2[i] then
				give(state)
				local xOffset = 454 + (i - x) * 162
				state.f.Position = UDim2.new(0, xOffset, 0.5, 0)
				if state.pic then state.pic.v.Position = UDim2.new(0, xOffset, 0.5, -14) end
			end
		end
	end

	local frame5 = new("Frame", {
		Name = "Pointer",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(440, 185),
		Size = UDim2.fromOffset(6, 244),
		BackgroundColor3 = rgb(255, 222, 92),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 34,
	}, frame)
	new("UIStroke", { Color = color, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame5)
	local list4 = {}
	for i, yScale in ipairs({ 0, 1 }) do
		list4[i] = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, yScale),
			Size = UDim2.fromOffset(26, 26),
			Rotation = 45,
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = 35,
		}, frame5)
		corner(list4[i], 5)
		new("UIStroke", { Color = color, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, list4[i])
		new("UIGradient", { Rotation = 45, Color = ColorSequence.new(rgb(255, 248, 176), rgb(255, 170, 24)) }, list4[i])
	end

	local list5 = {}
	for i, drop2 in ipairs(drops) do
		local r = new("Frame", {
			Name = "Chance",
			Position = UDim2.fromOffset((i - 1) * (888 / #drops), 332),
			Size = UDim2.fromOffset(888 / #drops - 8, 64),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = 22,
		}, frame)
		corner(r, 15)
		local color2, color3 = tones(drop2)
		new("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, color2), ColorSequenceKeypoint.new(1, color3) }),
		}, r)
		new("UIStroke", { Color = color, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, r)
		local w
		if data.shopDrops then
			w = UIKit.Label(r, drop2.what, 15, {
				Position = UDim2.fromOffset(3, 5), Size = UDim2.new(1, -6, 0, 25),
				TextScaled = true, TextWrapped = true, ZIndex = 24,
			})
			UIKit.Label(r, GiantEggConfig.Percent(drop2), 23, {
				Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 29), ZIndex = 24,
			})
		else
		w = UIKit.Label(r, drop2.what, 17, {
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -88, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			ZIndex = 24,
		})
		UIKit.Label(r, GiantEggConfig.Percent(drop2), 24, {
			Position = UDim2.new(1, -80, 0, 0),
			Size = UDim2.new(0, 70, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 24,
		})
		end
		list5[i] = { r = r, w = w, sc = new("UIScale", {}, r) }
		cardGlam:Enter(r, { dy = 40, from = 0.7, delay = 0.15 + 0.05 * i })
	end
	local guiObject = UIKit.Label(frame, "TAP TO GO FASTER", 17, {
		Position = UDim2.fromOffset(0, 420),
		Size = UDim2.fromOffset(880, 24),
		TextColor3 = rgb(206, 194, 240),
		TextTransparency = 0.25,
		ZIndex = 22,
	})

	local viewportFrame = new("ViewportFrame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(440, 185),
		Size = UDim2.fromOffset(230, 250),
		Ambient = v.Ambient,
		LightColor = v.LightColor,
		LightDirection = v.LightDirection,
		ZIndex = 30,
	}, frame)
	local instance2 = data.eggModel
		or ReplicatedStorage.WorldEggsV3:FindFirstChild((data.egg or data.world or "Meadow") .. "_Egg")
		or ReplicatedStorage.WorldEggsV3.Meadow_Egg
	local clone = instance2:Clone()
	for _, descendant in ipairs(clone:GetDescendants()) do
		if descendant:IsA("LuaSourceContainer") or descendant:IsA("ParticleEmitter") then
			descendant:Destroy()
		end
	end
	look(viewportFrame, clone, if instance2.Name == "RibbonEgg" then 9 else 200, 0.62)
	if data.eggImage then
		ViewportModelCache.BindPortrait(viewportFrame, instance2, data.eggImage)
	end

	local udim = UDim2.fromOffset(440, 185)
	local imageLabel = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Glow,
		ImageTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = udim,
		Size = UDim2.fromOffset(760, 560),
		ZIndex = 38,
	}, frame)
	local function blink(imageColor, duration, imageTransparency)
		imageLabel.ImageColor3 = imageColor
		imageLabel.ImageTransparency = imageTransparency or 0
		tween(imageLabel, duration, { ImageTransparency = 1 })
	end

	local activated = false
	local textButton = new("TextButton", {
		Name = "Faster",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(-18, -16),
		Size = UDim2.fromOffset(916, 502),
		ZIndex = 45,
	}, frame)
	textButton.Activated:Connect(function() activated = true end)
	local button = UIKit.Button(frame, {
		name = "Ok",
		size = UDim2.fromOffset(240, 58),
		position = UDim2.fromOffset(320, 408),
		colors = UIKit.C.Green,
		text = "NICE!",
		textSize = 30,
		z = 41,
		onClick = close,
	})
	pcall(function() require(Shared:WaitForChild("PadKit")).AutoSelect(button.hit, "Nice!") end)
	cardGlam:Sheen(button.face, 12, { every = 2, dur = 0.75, delay = 8, alpha = 0.55, z = 44 })
	button.holder.Visible = false

	local again
	if data.nextEgg then
		button.holder.Position = UDim2.fromOffset(136,408)
		again = UIKit.Button(frame, {
			name = "NextEgg", size = UDim2.fromOffset(350,58), position = UDim2.fromOffset(394,408),
			text = "OPEN NEXT  •  " .. data.remaining .. " LEFT", colors = UIKit.C.Purple, textSize = 25,
			z = 41, onClick = function()
				if done then return end
				data.chained = true
				close()
			end,
		})
		again.holder.Visible = false
	end
	local function name()
		if instance then instance:Destroy() end
		instance = cardGlam:Title(frame, drop.name, {
			size = 42,
			width = 880,
			y = 0,
			z = 40,
			step = 0.022,
			delay = 0,
			wave = 2.6,
			ramp = { drop.g[1]:Lerp(white, 0.45), drop.g[#drop.g]:Lerp(white, 0.12) },
		})
	end
	local function reveal()
		local pet2 = data.pet
		tween(frame4, 0.2, { Size = UDim2.fromOffset(908, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		uiStroke.Enabled = false
		frame5.Visible = false
		guiObject.Visible = false
		textButton:Destroy()
		for i, item in ipairs(list5) do
			tween(item.sc, 0.18, { Scale = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			if i then task.delay(0.2, function() item.r.Visible = false end) end
		end
		task.wait(0.16)
		if done then return end
		blink(white, 0.5)
		if tier < 3 then callback("CineStingLegendary", 0.5, 1) end
		local rays = cardGlam:Rays(frame, UDim2.fromOffset(440, 186), 560, drop.c, 20)
		rays.speed = tier * 0.6 + 0.6
		local frame6 = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(440, 186),
			Size = UDim2.fromOffset(340, 270),
			BackgroundTransparency = 1,
			ZIndex = 30,
		}, frame)
		tween(new("UIScale", { Scale = 0.3 }, frame6), 0.36, { Scale = 1 }, Enum.EasingStyle.Back)
		local viewportFrame = new("ViewportFrame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			Ambient = rgb(190, 190, 200),
			LightColor = white,
			LightDirection = v.LightDirection,
			ZIndex = 30,
		}, frame6)
		task.spawn(function()
			local success, result = pcall(pet, viewportFrame, pet2.id, pet2.visual, 0.68)
			if data.shopDrops and (not success or not result) then
				local model = ReplicatedStorage.Assets.Pets:WaitForChild(pet2.id, 4)
				if model and viewportFrame.Parent then
					success, result = pcall(pet, viewportFrame, pet2.id, pet2.visual, 0.68)
					if not success or not result then ViewportModelCache.BindPortrait(viewportFrame, model) end
				end
			end
			if success and result and not cardGlam.calm then
				local t = cardGlam.t
				cardGlam:add(function(_, p)
					if not viewportFrame.Parent then return false end
					result(math.sin((p - t) * 0.9) * 30 + 215)
				end)
			end
		end)
		cardGlam:Float(frame6, { y = 5, r = 0, speed = 1.9, mouse = 7 })
		cardGlam:Burst(frame, UDim2.fromOffset(440, 186), { white, drop.g[1], drop.c }, tier * 8 + 26, 330, 39)
		local function line(text, p, ramp, yOffset, yOffset2)
			local text2 = HudStyle.Text(frame, {
				text = text,
				size = p,
				ramp = ramp,
				sizeU = UDim2.fromOffset(820, yOffset2),
				position = UDim2.fromOffset(30, yOffset),
				z = 40,
			})
			for _, label in ipairs(frame:GetChildren()) do
				if
					label:IsA("TextLabel")
					and label.Text == text
					and not label:FindFirstChildOfClass("UITextSizeConstraint")
				then
					label.TextScaled = true
					new("UITextSizeConstraint", { MaxTextSize = p, MinTextSize = 12 }, label)
				end
			end
			return text2
		end
		line(MutationConfig.FullName(pet2.name, pet2.size, pet2.visual), 34, HudStyle.Ramps.White, 312, 38)
		line(
			string.upper(pet2.rarity or "") .. (GiantEggConfig.Realm2 and "   ◆" or "   $")
				.. NumberFormat.Abbreviate(pet2.value or 0) .. "/s",
			25,
			if GiantEggConfig.Realm2 then HudStyle.Ramps.Essence or HudStyle.Ramps.Green else HudStyle.Ramps.Green,
			350,
			28
		)
		local label = UIKit.Label(
			frame,
			data.caption or data.late and "You were still owed this one"
				or data.new and "NEW ANIMAL! It is in your backpack"
				or tier >= 3 and "It is in your backpack"
				or "Gold or better within " .. tostring(data.goldIn or GiantEggConfig.GoldEvery)
					.. (data.goldIn == 1 and " rescue" or " rescues"),
			17,
			{
				Position = UDim2.fromOffset(0, 380),
				Size = UDim2.fromOffset(880, 22),
				TextColor3 = rgb(255, 226, 120),
				ZIndex = 40,
			}
		)
		button.holder.Visible = true
		if again then again.holder.Visible = true end
		cardGlam:Enter(label, { dy = 20, from = 0.7, delay = 0.1 })
		cardGlam:Enter(button.holder, { dy = 50, from = 0.5, delay = 0.2 })
		task.delay(9, close)
	end

	task.spawn(function()
		callback("EggSand", 0.7, 1.1)
		local startTime = os.clock()
		local sum = 0
		while os.clock() - startTime < 0.95 and not done do
			local progress = (os.clock() - startTime) / 0.95
			viewportFrame.Rotation = math.sin(os.clock() * (38 + 20 * progress)) * (3 + 9 * progress)
			if progress >= sum then
				callback("EggCrack" .. math.floor(sum * 3) % 3 + 1, 0.7, 1 + 0.25 * progress)
				sum += 0.34
			end
			task.wait()
		end
		if done then return end

		viewportFrame:Destroy()
		blink(rgb(226, 206, 255), 0.4)
		cardGlam:Burst(frame, udim, { white, rgb(214, 186, 255), rgb(255, 214, 110) }, 26, 360, 39)
		callback("Reel_Spin", 0.75)
		callback("EggWhoosh", 0.5, 1.05)
		uiStroke.Enabled = true
		frame5.Visible = true
		tween(frame4, 0.24, { Size = UDim2.fromOffset(908, 238) }, Enum.EasingStyle.Back)
		local sum2 = v2 + random:NextNumber(-0.4, 0.4)
		local v = if cardGlam.calm then 1.3 elseif data.shopDrops then 3.65 else 5.7

		local sum3 = 0
		local lastValue = 3
		local v3 = 0
		local done2 = false
		lay(3)
		cardGlam:add(function(x)
			if done or done2 or not frame4.Parent then return false end
			sum3 += x * (activated and 4.5 or 1)
			local clamped = math.clamp(sum3 / v, 0, 1)
			local v4 = (if clamped < 0.05 then clamped * clamped / 0.1 else clamped - 0.025) / 0.975
			local v5 = 3 + (sum2 - 3) * (1 - (1 - v4) ^ 3.6)
			lay(v5)
			local rounded = math.floor(v5 + 0.5)
			if rounded ~= lastValue then
				lastValue = rounded
				v3 = 1
				callback("Reel_Tick", clamped * 0.25 + 0.5, clamped * 0.34 * clamped + 0.92)
			end
			v3 *= math.exp(-x * 16)
			frame5.Rotation = v3 * -4
			list4[1].Size = UDim2.fromOffset(v3 * 8 + 26, v3 * 8 + 26)
			list4[2].Size = list4[1].Size
			if clamped >= 1 then done2 = true end
		end)
		local startTime2 = os.clock()
		while not done2 and not done and os.clock() - startTime2 < v + 3 do
			task.wait()
		end
		if done then return end

		done2 = true
		local startTime3 = os.clock()
		frame5.Rotation = 0
		frame5.BackgroundTransparency = 1
		frame5:FindFirstChildOfClass("UIStroke").Enabled = false
		guiObject.Visible = false
		name()
		callback("Reel_Lock", 0.75)
		blink(drop.c:Lerp(white, 0.45), 0.45, 0.1)
		if tier >= 3 then
			callback("Reel_Win", 0.6)
			callback(tier >= 4 and "CineStingMythic" or "CineStingLegendary", 0.45)
		end
		local v4, v5, v6 = tones(drop)
		plate.tint(v4, v5, v6, { drop.g[1], drop.g[math.min(#drop.g, 2)] }, 0.35)
		rim.color(drop.g[1], drop.c:Lerp(color, 0.5))
		cardGlam:Burst(frame, udim, { white, drop.g[1], drop.c }, tier * 10 + 22, 380, 39)
		local item = list3[v2 % 9 + 1]
		for _, item2 in ipairs(list3) do
			if item2 ~= item then
				local frame6 = new("Frame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = rgb(8, 6, 18),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 29,
				}, item2.f)
				corner(frame6, 13)
				tween(frame6, 0.2, { BackgroundTransparency = 0.35 })
				if item2.pic then
					local cell = item2.pic.v
					local portrait = ViewportModelCache.GetPortrait(cell)
					tween(if portrait and portrait.IsLoaded then portrait else cell, 0.2, { ImageTransparency = 0.6 })
				end
			end
		end

		for _, guiObject2 in ipairs(item.f:GetDescendants()) do
			if guiObject2:IsA("GuiObject") then guiObject2.ZIndex += 7 end
		end
		item.f.ZIndex += 7
		if item.pic then item.pic.v.ZIndex += 7 end
		item.st.Color = white
		for i, item2 in ipairs(list5) do
			tween(item2.sc, 0.25, { Scale = if i == tier then 1.09 else 0.92 }, Enum.EasingStyle.Back)
			if i ~= tier then
				local frame6 = new("Frame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = rgb(8, 6, 18),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 26,
				}, item2.r)
				corner(frame6, 15)
				tween(frame6, 0.2, { BackgroundTransparency = 0.4 })
			end
		end
		local duration = if tier >= 3 then 1.25 else 0.95
		while os.clock() - startTime3 < duration and not done do
			local progress = math.clamp((os.clock() - startTime3) / 0.22, 0, 1)
			local remaining = 1 - (1 - progress) ^ 3
			lay(sum2 + (v2 - sum2) * remaining)
			local scale = remaining * 0.12 + 1 + math.sin((os.clock() - startTime3) * 12) * 0.02 * remaining
			item.sc.Scale = scale
			if item.pic then item.pic.v.Size = UDim2.fromOffset(scale * 156, scale * 176) end
			task.wait()
		end
		if done then return end
		reveal()
	end)
	return close
end
-- Pure presentation data. Only the server result supplies the winning ID.
function Reward.ShopData(kind, id, size, visual, income, first)
	local winter = kind == "Santa"
	local catalog = if winter then require(Shared:WaitForChild("ProductCatalog")).SantaPets else PetConfig.ForestPets
	local entries, winner = {}, nil
	local palette = { rgb(62,183,240), rgb(73,228,190), rgb(173,112,251), rgb(255,109,91), rgb(255,99,188), rgb(255,191,40) }
	for i, item in catalog do
		local spec = PetConfig.Get(item.Id)
		local hue = spec.Tint or palette[i]
		entries[i] = {
			spec = spec, c = hue, g = { hue:Lerp(white,0.42), hue, hue:Lerp(color,0.35) },
			name = string.upper(spec.Rarity) .. "!", what = spec.DisplayName,
			chance = if winter then item.Weight / 1000 else PetConfig.VoidOdds[i] / 100,
		}
		if id == item.Id then winner = i end
	end
	-- Older Santa eggs have different rewards. Their existing receipt
	-- message is more accurate than showing the new pool for those eggs.
	if not winner then return nil end
	local spec = entries[winner].spec
	local description = if first then "NEW DISCOVERY  •  Added to Limited" else "Saved to Inventory"
	return {
		title = if winter then "CHRISTMAS EGG" else "VOID EGG",
		shopDrops = entries, tier = winner, caption = description,
		pet = { id = id, name = spec.DisplayName, size = size, visual = visual,
			rarity = spec.Rarity, value = income or MutationConfig.Apply(PetConfig.GetMoneyPerSecond(spec),size,visual) },
	}
end

function Reward.Shop(kind, id, size, visual, income, first, remaining, openNext, presentModel)
	local player = game:GetService("Players").LocalPlayer
	local ui = player:FindFirstChildOfClass("PlayerGui")
	if not ui or ui:FindFirstChild("ShopHatch") or player:GetAttribute("RewardCardOpen") then return false end
	local data = Reward.ShopData(kind, id, size, visual, income, first)
	if not data then return false end
	local kit = ReplicatedStorage:FindFirstChild("VoidRelics")
	data.eggModel = if kind == "Void" and kit then kit:FindFirstChild("VoidEgg") else presentModel
	data.eggImage = ReplicatedStorage:GetAttribute(if kind == "Void" then "VoidEggArt" else "WinterEggArt")
	if remaining and remaining > 0 then data.remaining, data.nextEgg = remaining, openNext end
	local sounds = ReplicatedStorage.Assets:FindFirstChild("Sounds")
	local audio = game:GetService("SoundService")
	local function play(key, volume, rate)
		local source = sounds and sounds:FindFirstChild(key)
		if not source or not source:IsA("Sound") then return end
		local sound = source:Clone()
		local group = audio:FindFirstChild("SFX", true)
		if group and group:IsA("SoundGroup") then sound.SoundGroup = group end
		sound.Volume *= volume or 1
		sound.PlaybackSpeed *= rate or 1
		sound.Parent = audio
		sound:Play()
		game:GetService("Debris"):AddItem(sound, 6)
	end
	local overlay = new("ScreenGui", {
		Name = "ShopHatch", ResetOnSpawn = false, DisplayOrder = 520,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true,
	}, ui)
	new("TextButton", {Name="BlockInput", Text="", BackgroundTransparency=1, Size=UDim2.fromScale(1,1)},overlay)
	local cleaned = false
	local function cleanup()
		if cleaned then return end
		cleaned = true
		overlay:Destroy()
		if data.chained and data.nextEgg then task.defer(data.nextEgg) end
	end
	-- A missing asset can never leave an input blocker over the player's screen.
	task.delay(21, cleanup)
	local ok, err = pcall(Reward.Show, overlay, data, play, cleanup)
	if not ok then
		cleanup()
		warn("[ShopHatch]",err)
	end
	return ok
end
return Reward