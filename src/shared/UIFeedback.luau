local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local UIFeedback = {}
UIFeedback.Enabled = true
UIFeedback.Volume = 1

local eq = {
	LowGain = 0,
	MidGain = -1.5,
	HighGain = -6,
}

local sounds = {
	-- Short harvest effects from the supplied EggGame.Trees sound list.
	FruitHit = { id = "rbxassetid://9120809954", at = 0.13, len = 0.4, vol = 0.47, pitch = 1.07, gap = 0.15 },
	FruitThud = { id = "rbxassetid://9113805612", at = 0, len = 0.32, vol = 0.24, pitch = 1.6, gap = 0.12 },
	FruitPop = { id = "rbxassetid://106984966606682", at = 0, len = 0.5, vol = 0.50, pitch = 1.04, gap = 0.09 },
	FruitBonus = { id = "rbxassetid://4612374393", at = 0, len = 0.65, vol = 0.27, pitch = 1.12, gap = 0.2 },
	Hover = { id = "rbxassetid://15675032796", at = 0, len = 0.45, vol = 0.5, pitch = 1.15, gap = 0 },
	Click = { id = "rbxassetid://3359534883", at = 0.925, len = 0.17, vol = 0.9, pitch = 1, gap = 0.05, eq = eq },

	ShopOpen = { id = "rbxassetid://3359534883", at = 0.925, len = 0.17, vol = 0.9, pitch = 1, gap = 0.08, eq = eq },
	ShopClose = { id = "rbxassetid://3359534883", at = 0.925, len = 0.17, vol = 0.9, pitch = 1, gap = 0.08, eq = eq },
	Open = { id = "rbxassetid://3359534883", at = 0.925, len = 0.17, vol = 0.9, pitch = 1, gap = 0.08, eq = eq },
	IndexOpen = { id = "rbxassetid://3359534883", at = 0.925, len = 0.17, vol = 0.9, pitch = 1, gap = 0.08, eq = eq },
	Close = { id = "rbxassetid://3359534883", at = 0.925, len = 0.17, vol = 0.9, pitch = 1, gap = 0.08, eq = eq },
	Purchase = { id = "rbxassetid://111773238101465", at = 0, len = 1, vol = 0.6, pitch = 1, gap = 0.3 },
	LevelUp = { id = "rbxassetid://128062463831151", at = 0, len = 2.5, vol = 0.9, pitch = 1, gap = 0.3 },
	Upgrade = { id = "rbxassetid://135996502799215", at = 0, len = 2, vol = 0.65, pitch = 1, gap = 0.04 },
	Popup = { id = "rbxassetid://134383970285022", at = 0, len = 1.2, vol = 0.65, pitch = 1, gap = 0.2 },

	Error = { id = "rbxassetid://87519554692663", at = 0, len = 0.4, vol = 0.38, pitch = 0.96, gap = 0.35 },
	Place = { id = "rbxassetid://77543837868993", at = 0, len = 0.48, vol = 0.18, pitch = 1, gap = 0.35 },

	InnerClick = {
		id = "rbxassetid://124993589864467",
		at = 0,
		len = 0.21,
		vol = 0.36,
		pitch = 1,
		gap = 0.05,
		eq = { LowGain = 0, MidGain = 0, HighGain = -3 },
	},
	PadOpen = { id = "rbxassetid://85240253037283", at = 0, len = 0.73, vol = 0.55, pitch = 1, gap = 0.2 },
	PadClose = { id = "rbxassetid://85240253037283", at = 0, len = 0.73, vol = 0.5, pitch = 0.88, gap = 0.2 },
	PlaceBest = { id = "rbxassetid://95879842146732", at = 0, len = 0.48, vol = 0.18, pitch = 1, gap = 0.6 },
}
UIFeedback.Sounds = sounds

local soundGroup = SoundService:FindFirstChild("UISounds")
if not soundGroup then
	local uiSounds = Instance.new("SoundGroup")
	uiSounds.Name = "UISounds"
	uiSounds.Volume = 1
	uiSounds.Parent = SoundService
	soundGroup = uiSounds
end

local dict = { Hover = 8 }
local valuesByKey = {}
local dict2 = {}
local dict3 = {}
local nows = {}
for k, sound in pairs(sounds) do
	valuesByKey[k] = {}
	dict2[k] = 0
	for i = 1, dict[k] or 3 do
		local sound2 = Instance.new("Sound")
		sound2.Name = "UI" .. k
		sound2.SoundId = sound.id
		sound2.Volume = 0
		sound2.SoundGroup = soundGroup
		if sound.eq then
			local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
			for k2, v in pairs(sound.eq) do
				pcall(function() equalizerSoundEffect[k2] = v end)
			end
			equalizerSoundEffect.Parent = sound2
		end
		sound2.Parent = SoundService
		valuesByKey[k][i] = sound2
	end
end
task.spawn(function()
	local list = {}
	for _, value in pairs(valuesByKey) do
		table.insert(list, value[1])
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
end)

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local function solid(guiObject): boolean
	if not guiObject.Visible then return false end
	if guiObject.BackgroundTransparency < 0.6 then return true end
	if
		(guiObject:IsA("ImageLabel") or guiObject:IsA("ImageButton"))
		and guiObject.Image ~= ""
		and guiObject.ImageTransparency < 0.6
	then
		return true
	end
	return false
end
function UIFeedback.HoverBlocked(): boolean
	local localPlayer = Players.LocalPlayer
	local playerGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return false end
	local success, result = pcall(function()
		local vector = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
		return playerGui:GetGuiObjectsAtPosition(vector.X, vector.Y)
	end)
	if not success or not result or #result == 0 then return false end
	local vector = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
	for i, button in ipairs(result) do
		if button:IsA("GuiButton") then
			local absoluteSize = button.AbsoluteSize
			if absoluteSize.X * absoluteSize.Y > vector.X * vector.Y * 0.45 then return true end
			local guiObject = button.Parent
			if guiObject and guiObject:IsA("GuiObject") then
				local guiObjectAbsoluteSize = guiObject.AbsoluteSize
				if guiObjectAbsoluteSize.X * guiObjectAbsoluteSize.Y > math.max(1, absoluteSize.X * absoluteSize.Y) * 4 then
					guiObject = button
				end
			elseif guiObject and not guiObject:IsA("GuiObject") then
				guiObject = button
			end
			for j = 1, i - 1 do
				local button2 = result[j]
				if
					not solid(button2)
					or guiObject and button2:IsDescendantOf(guiObject)
					or button2:IsDescendantOf(button)
				then
					continue
				end

				local buttonAbsoluteSize = button2.AbsoluteSize
				if button2:IsA("GuiButton") or button2.Active then return true end
				if
					buttonAbsoluteSize.X * buttonAbsoluteSize.Y >= math.max(1, absoluteSize.X * absoluteSize.Y) * 6
					and button2:FindFirstChildWhichIsA("GuiButton", true)
				then
					return true
				end
			end

			return false
		end
	end
	return false
end

local state = { t = -10, inside = false, touch = false, sounded = false }
local object = setmetatable({}, { __mode = "k" })
local onActivated
local input
UserInputService.InputEnded:Connect(function(input2)
	if input2 == input then
		input = nil
		state.t = os.clock()
	end
end)
local lastTime = -10
local dict4 = {}
local function solidPanel(instance): boolean
	if not instance.Visible then return false end
	if instance:IsA("CanvasGroup") then return true end
	if instance.BackgroundTransparency < 0.6 then return true end
	if
		(instance:IsA("ImageLabel") or instance:IsA("ImageButton"))
		and instance.Image ~= ""
		and instance.ImageTransparency < 0.6
	then
		return true
	end
	return false
end
local function shownChain(guiObject): boolean
	local instance = guiObject
	while instance and not instance:IsA("LayerCollector") do
		if instance:IsA("GuiObject") and not instance.Visible then return false end
		instance = instance.Parent
	end
	return true
end
local function hasWindow(layerCollector, p: number)
	local entry = dict4[layerCollector]
	local now = os.clock()
	if entry and now - entry.t < 0.5 then return entry.v end
	local found = false
	for _, guiObject in ipairs(layerCollector:GetDescendants()) do
		if guiObject:IsA("GuiObject") and not guiObject:IsA("GuiButton") and solidPanel(guiObject) then
			local absoluteSize = guiObject.AbsoluteSize
			local ratio = absoluteSize.X * absoluteSize.Y / p
			if ratio >= 0.04 and ratio < 0.9 and shownChain(guiObject) then
				found = true
				break
			end
		end
	end

	dict4[layerCollector] = { t = now, v = found }
	return found
end
local function classifyPress(vector: Vector2)
	local localPlayer = Players.LocalPlayer
	local playerGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return false end
	local success, result = pcall(function()
		return playerGui:GetGuiObjectsAtPosition(vector.X, vector.Y)
	end)
	if not success or not result then return false end
	local currentCameraVector = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
		or Vector2.new(1920, 1080)
	local clamped = math.max(1, currentCameraVector.X * currentCameraVector.Y)
	for _, button in ipairs(result) do
		if button:IsA("GuiButton") and button.Visible then
			local absoluteSize = button.AbsoluteSize
			if absoluteSize.X * absoluteSize.Y > clamped * 0.45 then return false end
			local layerCollector = button:FindFirstAncestorWhichIsA("LayerCollector")
			return layerCollector ~= nil and hasWindow(layerCollector, clamped)
		end
	end
	return false
end

local set = {}
for _, key in ipairs({
	"W", "A", "S", "D", "Up", "Down", "Left", "Right", "Space", "LeftShift", "RightShift", "LeftControl",
	"Thumbstick1", "Thumbstick2", "ButtonA", "ButtonL2", "ButtonR2",
}) do
	local success, result = pcall(function() return Enum.KeyCode[key] end)
	if success and result then set[result] = true end
end
local function buttonAt(vector: Vector2)
	local localPlayer = Players.LocalPlayer
	local playerGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return nil end
	local success, result = pcall(function()
		return playerGui:GetGuiObjectsAtPosition(vector.X, vector.Y)
	end)
	if not success or not result then return nil end
	for _, button in ipairs(result) do
		if button:IsA("GuiButton") and button.Visible then
			local layerCollector = button:FindFirstAncestorWhichIsA("LayerCollector")
			if layerCollector and layerCollector.Name == "TouchGui" then return nil end
			if button:FindFirstAncestor("TouchControlFrame") then return nil end
			return button
		end
	end
	return nil
end
UserInputService.InputBegan:Connect(function(input2)
	local userInputType = input2.UserInputType
	if userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch then
		local vector2 = Vector2.new(input2.Position.X, input2.Position.Y)
		local button = buttonAt(vector2)
		if not button then return end
		state.t = os.clock()
		state.touch = userInputType == Enum.UserInputType.Touch
		input = if state.touch then input2 else nil
		state.sounded = false
		state.inside = state.touch or classifyPress(vector2)

		if state.touch and not object[button] then
			local viewportSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
			local absoluteSize = button.AbsoluteSize
			if not viewportSize or absoluteSize.X * absoluteSize.Y <= viewportSize.X * viewportSize.Y * 0.45 then
				object[button] = true
				button.Activated:Connect(onActivated)
			end
		end
	elseif
		(userInputType == Enum.UserInputType.Keyboard or userInputType.Name:find("Gamepad"))
		and not set[input2.KeyCode]
	then
		state.touch = false
		input = nil
		lastTime = os.clock()
	end
end)
local kindSet = { Click = true, Open = true, IndexOpen = true, Close = true, ShopOpen = true, ShopClose = true }
local kindSet2 = { Open = true, IndexOpen = true, ShopOpen = true }
local function route(kind: string)
	if not kindSet[kind] then return kind end
	local now = os.clock()
	if state.touch and (input or now - state.t < 0.6) then return "InnerClick" end
	if now - state.t < 0.6 then return state.inside and "InnerClick" or kind end
	if now - lastTime < 0.6 or kind == "Click" then return kind end
	return kindSet2[kind] and "PadOpen" or "PadClose"
end
UIFeedback.Route = route

function UIFeedback.Play(kind: string, value: number?)
	if not UIFeedback.Enabled or UIFeedback.Volume <= 0 then return end
	if kind == "Hover" and UIFeedback.DragQuiet then return end
	kind = route(kind)
	if kind == "Hover" and UIFeedback.HoverBlocked() then return end
	local sound = sounds[kind]
	if not sound or sound.vol <= 0 then return end
	local now = os.clock()
	if state.touch and kind == "InnerClick" and (input or now - state.t < 0.6) then
		if state.sounded then return end
		state.sounded = true
	else
		if now - (nows[kind] or -1) < sound.gap then return end
		if kind ~= "Hover" and now - (nows["id:" .. sound.id] or -1) < 0.06 then return end
	end
	nows[kind] = now
	nows["id:" .. sound.id] = now
	dict2[kind] = dict2[kind] % #valuesByKey[kind] + 1
	local instance = valuesByKey[kind][dict2[kind]]
	local v = (dict3[instance] or 0) + 1
	dict3[instance] = v
	instance:Stop()
	local product = sound.pitch * (value or 1)
	instance.PlaybackSpeed = product * (value and 1 or 1 + (math.random() - 0.5) * 0.04)
	instance.Volume = sound.vol * UIFeedback.Volume
	instance.TimePosition = sound.at
	instance:Play()
	task.delay(sound.len / product, function()
		if dict3[instance] == v then
			TweenService:Create(instance, TweenInfo.new(0.04), { Volume = 0 }):Play()
			task.delay(0.05, function()
				if dict3[instance] == v then instance:Stop() end
			end)
		end
	end)
end

function UIFeedback.Error()
	UIFeedback.Play("Error")
end

local v = 0
local lastTime2 = -10
function UIFeedback.PlayUpgrade()
	local now = os.clock()
	v = if now - lastTime2 <= 2 then v + 1 else 0
	lastTime2 = now
	UIFeedback.Play("Upgrade", math.min(v, 12) * 0.06 + 1)
end

local count = 0
local lastTime3 = -1
onActivated = function(inputObject)
	if
		not inputObject
		or inputObject.UserInputType ~= Enum.UserInputType.Touch
		or not state.touch
		or UIFeedback.DragQuiet
	then
		return
	end
	state.t = os.clock()
	UIFeedback.Play("InnerClick")
end
local function clickSoon(inputObject)
	if inputObject and inputObject.UserInputType == Enum.UserInputType.Touch and state.touch then
		onActivated(inputObject)
		return
	end
	count += 1
	local thisCount = count
	task.delay(0.03, function()
		if count == thisCount and os.clock() - lastTime3 > 0.1 then UIFeedback.Play("Click") end
	end)
end

function UIFeedback.Open(value: string?)
	count += 1
	lastTime3 = os.clock()
	UIFeedback.Play(value or "Open")
end
function UIFeedback.Close(value: string?)
	count += 1
	lastTime3 = os.clock()
	UIFeedback.Play(value or "Close")
end

local Lighting = game:GetService("Lighting")
local v2 = 0

local tween

function UIFeedback.Focus(flag: boolean)
	v2 = math.max(0, v2 + (flag and 1 or -1))
	local flag2 = v2 > 0
	local menuBlur = Lighting:FindFirstChild("MenuBlur")
	if not menuBlur then
		local menuBlur2 = Instance.new("BlurEffect")
		menuBlur2.Name = "MenuBlur"
		menuBlur2.Size = 0
		menuBlur2.Parent = Lighting
		menuBlur = menuBlur2
	end
	if tween then tween:Cancel() end

	tween = TweenService:Create(
		menuBlur,
		if flag2 then TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) else TweenInfo.new(
			0.13,
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.In
		),
		{ Size = if flag2 then 14 else 0 }
	)
	tween:Play()

	local _ = { false, nil, nil, 7 }
end

task.spawn(function()
	local success, result = pcall(function()
		return require(script.Parent:WaitForChild("MenuMotion", 30))
	end)
	if not success or type(result) ~= "table" then return end
	local sum = 0
	while true do
		task.wait(0.5)
		local menuBlur = Lighting:FindFirstChild("MenuBlur")
		if menuBlur and (menuBlur.Size > 0.5 or v2 > 0) and result.AnyOpen() == nil then
			sum += 0.5
			if sum >= 1.5 then
				v2 = 0
				if tween then tween:Cancel() end
				tween = TweenService:Create(menuBlur, TweenInfo.new(0.13), { Size = 0 })
				tween:Play()
				sum = 0
			end
		else
			sum = 0
		end
	end
end)

local object2 = setmetatable({}, { __mode = "k" })
local object3 = setmetatable({}, { __mode = "k" })
local object4 = setmetatable({}, { __mode = "k" })
local function uiScaleOf(item)
	local v = 1
	local layerCollector = item
	while layerCollector and not layerCollector:IsA("LayerCollector") do
		local uiScale = layerCollector:FindFirstChildOfClass("UIScale")
		if uiScale then v *= uiScale.Scale end
		layerCollector = layerCollector.Parent
	end
	return v
end
local function shownIn(guiObject, instance): boolean
	local guiObject2 = guiObject
	while guiObject2 and guiObject2 ~= instance do
		if guiObject2:IsA("GuiObject") and not guiObject2.Visible then return false end
		guiObject2 = guiObject2.Parent
	end
	return guiObject2 == instance
end
local function calibrate(instance)
	if object4[instance] then return end
	object4[instance] = true
	task.spawn(function()
		local guiObjects = {}
		for _, guiObject in ipairs(instance:GetDescendants()) do
			if (guiObject:IsA("TextLabel") or guiObject:IsA("TextButton")) and guiObject.TextScaled then
				table.insert(guiObjects, guiObject)
			end
		end
		object2[instance] = guiObjects
		local lastTime = os.clock()
		for _, guiObject in ipairs(guiObjects) do
			if not instance.Enabled then
				break
			end
			local entry = object3[guiObject]

			if
				guiObject.Parent
				and guiObject.TextScaled
				and guiObject.Text ~= ""
				and (entry == nil or entry and entry.text ~= guiObject.Text)
				and guiObject.AbsoluteSize.X > 2
				and shownIn(guiObject, instance)
			then
				local uiScale = uiScaleOf(guiObject)
				local textBounds = guiObject.TextBounds
				local textSize = guiObject.TextSize
				local _, count = string.gsub(guiObject.Text, "\n", "")
				local ratio = textBounds.Y / (count + 1) / uiScale
				local flag = false
				if ratio > 1 and ratio < 100 then
					guiObject.TextScaled = false
					guiObject.TextSize = ratio
					local guiObjectTextBounds = guiObject.TextBounds
					if guiObjectTextBounds.Y > 0 then
						ratio = ratio * textBounds.Y / guiObjectTextBounds.Y
						if ratio < 100 then
							guiObject.TextSize = ratio
							local textBounds2 = guiObject.TextBounds
							flag = math.abs(textBounds2.X - textBounds.X) <= 1.5
								and math.abs(textBounds2.Y - textBounds.Y) <= 1.5
						end
					end
					guiObject.TextSize = textSize
					guiObject.TextScaled = true
				end
				object3[guiObject] = if flag
					then {
						text = guiObject.Text,
						w = guiObject.AbsoluteSize.X / uiScale,
						h = guiObject.AbsoluteSize.Y / uiScale,
						size = ratio,
					}
					else false
			end
			if os.clock() - lastTime > 0.0015 then
				task.wait()
				lastTime = os.clock()
			end
		end
		object4[instance] = nil
	end)
end
function UIFeedback.PopText(instance, value: number?)
	local duration = value or 0.32
	task.defer(function()
		local textSizes = {}
		local list = object2[instance]
		if list then
			for _, item in ipairs(list) do
				local entry = object3[item]

				if entry and item.Parent and item.TextScaled and item.Text == entry.text then
					local uiScale = uiScaleOf(item)
					if
						uiScale > 0
						and math.abs(item.AbsoluteSize.X / uiScale - entry.w) <= 1
						and math.abs(item.AbsoluteSize.Y / uiScale - entry.h) <= 1
					then
						textSizes[item] = item.TextSize
						item.TextScaled = false
						item.TextSize = entry.size
					end
				end
			end
		end
		task.delay(duration, function()
			for k, textSize in pairs(textSizes) do
				if k.Parent and not k.TextScaled then
					k.TextSize = textSize
					k.TextScaled = true
				end
			end

			if instance.Enabled then
				calibrate(instance)
			end
		end)
	end)
end

local function mouseActive(): boolean
	if not UserInputService.MouseEnabled then return false end
	local lastInputType = UserInputService:GetLastInputType()
	return lastInputType ~= Enum.UserInputType.Touch and lastInputType ~= Enum.UserInputType.Gamepad1
end

local object5 = setmetatable({}, { __mode = "k" })

local function wantsHoverSound(instance): boolean
	local hoverSound = instance:GetAttribute("HoverSound")
	if hoverSound ~= nil then return hoverSound == true end
	return true
end
local v3
local lastTime4 = 0
local function hoverSound(instance)
	local instance2 = v3
	local now = os.clock()
	v3 = instance
	if not wantsHoverSound(instance) then
		return
	end

	if
		instance2
		and instance2.Parent
		and (instance2 == instance or instance2:IsDescendantOf(instance) or instance:IsDescendantOf(instance2))
		and now - lastTime4 < 0.12
	then
		return
	end
	lastTime4 = now
	UIFeedback.Play("Hover")
end

local function makeShade(parent): Instance?
	if parent.BackgroundTransparency > 0.5 or parent:GetAttribute("NoPressShade") == true then
		return nil
	end
	local pressShade = Instance.new("Frame")
	pressShade.Name = "PressShade"
	pressShade.BackgroundColor3 = Color3.new(0, 0, 0)
	pressShade.BackgroundTransparency = 1
	pressShade.BorderSizePixel = 0
	pressShade.Size = UDim2.fromScale(1, 1)
	pressShade.ZIndex = parent.ZIndex + 30
	pressShade.Active = false
	local uiCorner = parent:FindFirstChildOfClass("UICorner")
	if uiCorner then
		local uiCorner2 = Instance.new("UICorner")
		uiCorner2.CornerRadius = uiCorner.CornerRadius
		uiCorner2.Parent = pressShade
	end
	pressShade.Parent = parent
	return pressShade
end

function UIFeedback.IsBound(key): boolean
	return object5[key] == true
end

function UIFeedback.Bind(parent, p)
	if object5[parent] or parent:GetAttribute("NoUIFeedback") == true then return end

	if parent:FindFirstAncestor("TouchGui") or parent:FindFirstAncestor("TouchControlFrame") then
		return
	end
	object5[parent] = true

	local instance = p and p.scale or nil
	local flag = false
	if
		not instance
		and (not p or not p.noScale)
		and parent:GetAttribute("NoUIScale") ~= true
		and not parent:FindFirstChildOfClass("UIScale")
	then
		local uiFeedbackScale = Instance.new("UIScale")
		uiFeedbackScale.Name = "UIFeedbackScale"
		uiFeedbackScale.Parent = parent
		instance = uiFeedbackScale
		flag = true
	end
	local debounce = false
	local flag2 = false
	local tween
	local shade
	local shadeTween
	local function to(scale: number, duration: number, p, p2)
		if not instance then return end
		if tween then tween:Cancel() end
		tween = TweenService:Create(
			instance,
			TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
			{ Scale = scale }
		)
		tween:Play()
	end
	local function dark(backgroundTransparency: number, duration: number)
		if not shade and backgroundTransparency < 1 then shade = makeShade(parent) end
		if not shade then return end
		if shadeTween then shadeTween:Cancel() end
		shadeTween = TweenService:Create(shade, TweenInfo.new(duration, Enum.EasingStyle.Quad), {
			BackgroundTransparency = backgroundTransparency,
		})
		shadeTween:Play()
	end
	local count = 0
	parent.MouseEnter:Connect(function()
		if debounce or not mouseActive() then
			return
		end
		debounce = true
		hoverSound(parent)
		if flag2 then return end
		dark(0.8, 0.12)
		if not (flag or p and p.scale) then return end
		count += 1
		to(1.03, 0.13, Enum.EasingStyle.Quad)
	end)
	parent.MouseLeave:Connect(function()
		debounce = false
		if not flag2 then
			to(1, 0.15, Enum.EasingStyle.Quad)
			dark(1, 0.15)
		end
	end)
	parent.MouseButton1Down:Connect(function()
		flag2 = true
		count += 1
		to(0.96, 0.06)
		dark(0.68, 0.06)
	end)
	local function release()
		if not flag2 then return end
		flag2 = false
		to(if debounce then 1.03 else 1, 0.15, Enum.EasingStyle.Quad)
		dark(if debounce and mouseActive() then 0.8 else 1, 0.15)
	end
	parent.MouseButton1Up:Connect(release)
	parent.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			release()
		end
	end)
	parent.Activated:Connect(clickSoon)
end

UIFeedback.Pop = {
	Up = 1.03,
	Press = 0.96,
	In = 0.12,
	Out = 0.13,
	Down = 0.06,
	Release = 0.13,
	Dark = 0.22,
	PressDark = 0.34,
}

UIFeedback.Pop.HoverLight = 0.1
UIFeedback.Pop.PressDark = 0.16
function UIFeedback.PopColors(color: Color3, color2: Color3, kind): ColorSequence
	if not kind then return ColorSequence.new(color, color2) end
	if kind == "press" then
		local pressDark = UIFeedback.Pop.PressDark
		return ColorSequence.new(color:Lerp(Color3.new(), pressDark), color2:Lerp(Color3.new(), pressDark))
	end
	local hoverLight = UIFeedback.Pop.HoverLight
	return ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), hoverLight), color2:Lerp(Color3.new(1, 1, 1), hoverLight))
end
function UIFeedback.BindPop(button, data)
	if object5[button] then return end
	object5[button] = true
	local pop = UIFeedback.Pop
	local scale = data and data.scale or nil
	local darken = data and data.darken or nil
	if data and data.sound ~= nil then button:SetAttribute("HoverSound", data.sound) end
	local debounce = false
	local flag = false
	local tween
	local function to(scale2: number, duration: number)
		if not scale then return end
		if tween then tween:Cancel() end
		tween = TweenService:Create(scale, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Scale = scale2,
		})
		tween:Play()
	end
	local function dark(flag: boolean)
		if darken then darken(flag) end
	end
	button.MouseEnter:Connect(function()
		if debounce or not mouseActive() then
			return
		end
		debounce = true
		hoverSound(button)
		if flag then return end
		dark(true)
		to(pop.Up, pop.In)
	end)
	button.MouseLeave:Connect(function()
		debounce = false
		if not flag then
			dark(false)
			to(1, pop.Out)
		end
	end)
	button.MouseButton1Down:Connect(function()
		flag = true
		dark("press")
		to(pop.Press, pop.Down)
	end)
	local function release()
		if not flag then return end
		flag = false
		if debounce and mouseActive() then
			dark(true)
			to(pop.Up, pop.Release)
		else
			dark(false)
			to(1, pop.Release)
		end
	end
	button.MouseButton1Up:Connect(release)
	button.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			release()
		end
	end)
	if not data or data.click ~= false then button.Activated:Connect(clickSoon) end
end

return UIFeedback