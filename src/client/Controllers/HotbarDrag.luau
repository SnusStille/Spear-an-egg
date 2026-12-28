local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))

local LocalPlayer = Players.LocalPlayer
local HotbarDrag = {}

HotbarDrag.Sfx = {
	Pickup = { id = "rbxassetid://15675032796", vol = 0.09, pitch = 1.4 },
	Drop = {
		id = "rbxassetid://93086205051206",
		vol = 0.11,
		pitch = 0.92,
	},
}

local v
function HotbarDrag.Bind(p)
	v = p
end

HotbarDrag.BarList = {}
local bindableEvent = Instance.new("BindableEvent")
HotbarDrag.BarChanged = bindableEvent.Event
function HotbarDrag.SetBarList(barList)
	local flag = #barList == #HotbarDrag.BarList
	if flag then
		for i, bar in ipairs(barList) do
			if HotbarDrag.BarList[i] ~= bar then
				flag = false
				break
			end
		end
	end

	if flag then return end
	HotbarDrag.BarList = table.clone(barList)
	bindableEvent:Fire(HotbarDrag.BarList)
end

local endTimesByUid = {}

local object = setmetatable({}, { __mode = "k" })
function HotbarDrag.Suppressed(key: string, key2): boolean
	return key2 ~= nil and object[key2] == true or os.clock() < (endTimesByUid[key] or 0)
end

local v2
function HotbarDrag.IsDragging(): boolean
	return v2 ~= nil
end

local function inside(guiObject, vector: Vector2, y: number): boolean
	if not guiObject or not guiObject.Visible then return false end
	local absolutePosition, absoluteSize = guiObject.AbsolutePosition, guiObject.AbsoluteSize
	return vector.X >= absolutePosition.X - y
		and vector.X <= absolutePosition.X + absoluteSize.X + y
		and vector.Y >= absolutePosition.Y - y
		and vector.Y <= absolutePosition.Y + absoluteSize.Y + y
end
local function bagWindow(): Instance?
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	local animalsGui = playerGui and playerGui:FindFirstChild("AnimalsGui")
	if not animalsGui or not animalsGui.Enabled then return nil end
	return (animalsGui:FindFirstChild("Window", true))
end

local sounds = {}
for k, v3 in pairs(HotbarDrag.Sfx) do
	local sound = Instance.new("Sound")
	sound.Name = "Drag" .. k
	sound.SoundId = v3.id
	sound.Volume = v3.vol
	sound.PlaybackSpeed = v3.pitch
	sound.SoundGroup = SoundService:FindFirstChild("UISounds")
	sound.Parent = SoundService
	sounds[k] = sound
end
task.spawn(function()
	local sounds2 = {}
	for _, sound in pairs(sounds) do
		table.insert(sounds2, sound)
	end
	pcall(function() ContentProvider:PreloadAsync(sounds2) end)
end)
local lastTime = 0
local function sfx(key: string)
	local sound = sounds[key]
	if not sound or UIFeedback.Enabled == false or (tonumber(UIFeedback.Volume) or 1) <= 0 then
		return
	end
	if os.clock() - lastTime < 0.05 then return end
	lastTime = os.clock()
	local entry = HotbarDrag.Sfx[key]
	sound.Volume = entry.vol * (tonumber(UIFeedback.Volume) or 1)
	for _, sound2 in pairs(sounds) do
		if sound2.IsPlaying then sound2:Stop() end
	end
	sound.TimePosition = 0
	sound:Play()
end

local hotbarDrag = Instance.new("ScreenGui")
hotbarDrag.Name = "HotbarDrag"
hotbarDrag.ResetOnSpawn = false
hotbarDrag.IgnoreGuiInset = true
hotbarDrag.DisplayOrder = 60
hotbarDrag.Parent = LocalPlayer:WaitForChild("PlayerGui")

local function toLocal(vector: Vector2): UDim2
	local absolutePosition = hotbarDrag.AbsolutePosition
	return UDim2.fromOffset(vector.X - absolutePosition.X, vector.Y - absolutePosition.Y)
end

local function corner(parent, offset: number)
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, offset)
	uiCorner.Parent = parent
end

local function buildGhost(origin, instance)
	local clamped = math.clamp(math.min(origin.AbsoluteSize.X, origin.AbsoluteSize.Y), 36, 88)
	local ghost = Instance.new("Frame")
	ghost.Name = "Ghost"
	ghost.AnchorPoint = Vector2.new(0.5, 0.5)
	ghost.Size = UDim2.fromOffset(clamped, clamped)
	ghost.BackgroundColor3 = Color3.fromRGB(16, 23, 23)
	ghost.BackgroundTransparency = 0.13
	ghost.BorderSizePixel = 0
	corner(ghost, 9)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Thickness = 1
	uiStroke.Color = Color3.fromRGB(196, 255, 193)
	uiStroke.Transparency = 0.3
	uiStroke.Parent = ghost
	if instance then
		local clone = instance:Clone()
		clone.AnchorPoint = Vector2.new(0.5, 0.5)
		clone.Position = UDim2.fromScale(0.5, 0.5)
		clone.Size = UDim2.fromScale(0.96, 0.96)
		clone.ImageTransparency = 0
		clone.BackgroundTransparency = 1
		clone.ZIndex = 3
		local camera = clone:FindFirstChildOfClass("Camera")
		if camera then clone.CurrentCamera = camera end
		clone.Parent = ghost
	end
	ghost.Parent = hotbarDrag
	return ghost
end

local function fadeOut(ghost, duration: number)
	TweenService:Create(ghost, TweenInfo.new(duration), { BackgroundTransparency = 1 }):Play()
	for _, descendant in ipairs(ghost:GetDescendants()) do
		if descendant:IsA("ViewportFrame") then
			TweenService:Create(descendant, TweenInfo.new(duration), { ImageTransparency = 1 }):Play()
		elseif descendant:IsA("Frame") then
			TweenService:Create(descendant, TweenInfo.new(duration), { BackgroundTransparency = 1 }):Play()
		elseif descendant:IsA("UIStroke") then
			TweenService:Create(descendant, TweenInfo.new(duration), { Transparency = 1 }):Play()
		end
	end
	task.delay(duration + 0.02, function() ghost:Destroy() end)
end

local function resolve(list, uid: string, target: string)
	local clone = table.clone(list)
	local index = table.find(clone, uid)
	if target == "bag" then
		if not index then return nil end
		table.remove(clone, index)
		return clone
	elseif target == "+" then
		if index then table.remove(clone, index) end
		if #clone >= 9 then return nil end
		table.insert(clone, uid)
		return clone
	end
	local index2 = table.find(clone, target)
	if not index2 then return nil end
	if index == index2 then return nil end
	if index then
		clone[index], clone[index2] = clone[index2], clone[index]
	else
		clone[index2] = uid
	end
	return clone
end

local function targetAt(vector: Vector2)
	local v3 = v
	if not v3 or not v2 then return nil end
	local touch = v2.touch
	local v4 = if touch then 12 else 4

	if v2.fromBar and inside(bagWindow(), vector, 0) then
		return "bag"
	end

	local list = {}
	for _, uid in ipairs(v3.getList()) do
		local g = v3.slotBody(uid)
		if uid ~= v2.uid and g and g.Visible then
			if inside(g, vector, v4) then return uid end
			table.insert(list, { key = uid, g = g })
		end
	end
	local g = v3.placeholder()
	if g and g.Visible then
		if inside(g, vector, v4) then return "+" end
		table.insert(list, { key = "+", g = g })
	end

	if #list > 0 then
		local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
		for _, item in ipairs(list) do
			local absolutePosition = item.g.AbsolutePosition
			local absoluteSize = item.g.AbsoluteSize
			minX = math.min(minX, absolutePosition.X)
			minY = math.min(minY, absolutePosition.Y)
			maxX = math.max(maxX, absolutePosition.X + absoluteSize.X)
			maxY = math.max(maxY, absolutePosition.Y + absoluteSize.Y)
		end

		local v5 = if touch then 30 else 12
		if vector.X >= minX - v5 and vector.X <= maxX + v5 and vector.Y >= minY - v5 and vector.Y <= maxY + v5 then
			local key
			local minValue = math.huge
			for _, item in ipairs(list) do
				local position = item.g.AbsolutePosition + item.g.AbsoluteSize / 2
				local sum = math.abs(vector.X - position.X) + math.abs(vector.Y - position.Y) * 0.25
				if sum < minValue then
					key = item.key
					minValue = sum
				end
			end
			if key then return key end
		end
	end
	if v2.fromBar and inside(bagWindow(), vector, if touch then 10 else 0) then
		return "bag"
	end
	return nil
end
local function modeOf(target: string?): string?
	if target == nil then return nil end
	if target == "bag" then return "bag" end
	if target == "+" then return "place" end
	return "swap"
end

local function dropPoint(p)
	return if p.touch then p.pos - Vector2.new(0, 36) else p.pos
end

local function targetFor(p)
	if p.touch then
		return targetAt(p.pos) or targetAt(dropPoint(p))
	end
	return targetAt(p.pos)
end

local function finish(flag: boolean)
	local v3 = v2
	if not v3 then return end
	v2 = nil
	UIFeedback.DragQuiet = false
	if v3.conn then v3.conn:Disconnect() end
	if v3.scroller then v3.scroller.ScrollingEnabled = v3.scrollWas end
	endTimesByUid[v3.uid] = os.clock() + 0.45
	local v4 = v
	local target = v3.target
	local v5
	if flag and v4 and target and not v4.hidden() and (not v3.canStart or v3.canStart()) and v4.eligible(v3.uid) then
		v5 = resolve(v4.getList(), v3.uid, target)
	end
	if v4 then v4.highlight(nil, nil) end
	local ghost = v3.ghost
	if v3.dim then pcall(v3.dim, false) end
	if v5 and v4 then
		local success, result = pcall(v4.commit, v5, v3.uid)
		ghost:Destroy()
		if success then
			pcall(sfx, "Drop")
		else
			warn("[HotbarDrag] commit failed:", result)
		end
	else
		fadeOut(ghost, 0.08)
	end
	if v4 then pcall(v4.setDragging, false, v3.fromBag, v3.uid) end

	task.delay(0.5, function()
		if ghost and ghost.Parent then ghost:Destroy() end
	end)
end

local function begin(data, pos: Vector2)
	local v3 = v
	if not v3 or v2 or v3.hidden() or not v3.eligible(data.uid) or data.canStart and not data.canStart() then
		return
	end
	if hotbarDrag then
		for _, child in ipairs(hotbarDrag:GetChildren()) do
			if child.Name == "Ghost" then child:Destroy() end
		end
	end
	local ghost = buildGhost(data.origin, data.thumb and data.thumb())
	v2 = {
		uid = data.uid, fromBar = data.kind == "hotbar", fromBag = data.kind == "bag", ghost = ghost, canStart = data.canStart,
		io = data.io, touch = data.touch, pos = pos, target = nil, dim = data.dim,
		scroller = data.scroller, scrollWas = if data.scroller then data.scroller.ScrollingEnabled else nil,
	}
	local thisValue = v2
	ghost.Position = toLocal(dropPoint(thisValue))
	UIFeedback.DragQuiet = true
	if data.scroller then data.scroller.ScrollingEnabled = false end
	if data.dim then pcall(data.dim, true) end
	v3.setDragging(true, data.kind == "bag", data.uid)
	sfx("Pickup")
	local function update()
		local target = targetFor(thisValue)
		if target ~= thisValue.target then
			thisValue.target = target
			v3.highlight(target, modeOf(target))
		end
	end

	update()

	thisValue.conn = RunService.RenderStepped:Connect(function()
		if v2 ~= thisValue then return end

		if not v3.eligible(thisValue.uid) or v3.hidden() or thisValue.canStart and not thisValue.canStart() then
			finish(false)
			return
		end
		update()
	end)
end

local function moved(pos: Vector2)
	local v3 = v2
	if not v3 then return end
	v3.pos = pos
	v3.ghost.Position = toLocal(dropPoint(v3))
	local target = targetFor(v3)
	if target ~= v3.target then
		v3.target = target
		local v4 = v
		if v4 then
			v4.highlight(target, modeOf(target))
		end
	end
end

local currentData

local dict = {}
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
function HotbarDrag.Track(instance, p)
	dict[instance] = p
	instance.Destroying:Connect(function() dict[instance] = nil end)
end
local function canScroll(scroller): boolean
	if not scroller then return false end
	return scroller.AbsoluteCanvasSize.Y > scroller.AbsoluteWindowSize.Y + 2
		or scroller.AbsoluteCanvasSize.X > scroller.AbsoluteWindowSize.X + 2
end
local function sourceAt(vector: Vector2)
	for k, v in pairs(dict) do
		local origin = v.origin
		if k.Parent and origin and origin.Parent and origin.Visible and inside(origin, vector, 0) then
			local screenGui = origin:FindFirstAncestorOfClass("ScreenGui")
			local scroller = v.scroller
			if (not screenGui or screenGui.Enabled) and (not scroller or inside(scroller, vector, 0)) then
				local success, result = pcall(function()
					return PlayerGui:GetGuiObjectsAtPosition(vector.X, vector.Y)
				end)
				local flag = false
				if success then
					for _, instance in ipairs(result) do
						if instance:IsA("GuiButton") or instance:IsA("TextBox") then
							flag = not (instance == k or instance:IsDescendantOf(origin) or instance == origin)
							break
						end
					end
				end
				if not flag then return k, v end
			end
		end
	end
	return nil, nil
end
UserInputService.InputBegan:Connect(function(input)
	if v2 or currentData then return end
	local userInputType = input.UserInputType
	if userInputType ~= Enum.UserInputType.MouseButton1 and userInputType ~= Enum.UserInputType.Touch then
		return
	end
	local v3 = v
	if not v3 or v3.hidden() then return end
	local vector2 = Vector2.new(input.Position.X, input.Position.Y)
	local _, v4 = sourceAt(vector2)
	if not v4 or not v3.eligible(v4.uid) or v4.canStart and not v4.canStart() then return end
	local data = {
		uid = v4.uid, kind = v4.kind, origin = v4.origin, thumb = v4.thumb, scroller = v4.scroller, dim = v4.dim, canStart = v4.canStart,
		io = input, touch = userInputType == Enum.UserInputType.Touch, start = vector2, t0 = os.clock(),
		canvas0 = v4.scroller and v4.scroller.CanvasPosition,
	}
	currentData = data
	if data.touch then
		local duration = if v4.kind == "bag" then 0.2 else 0.18
		task.delay(duration, function()
			if currentData == data then
				currentData = nil
				if
					input.UserInputState == Enum.UserInputState.Cancel
					or input.UserInputState == Enum.UserInputState.End
				then
					return
				end
				local vector2 = Vector2.new(input.Position.X, input.Position.Y)
				if
					data.kind == "bag"
					and (
						(vector2 - data.start).Magnitude > 10
						or data.canvas0 and (v4.scroller.CanvasPosition - data.canvas0).Magnitude > 5
					)
				then
					object[input] = true
					return
				end
				begin(data, vector2)
			end
		end)
	end
end)
HotbarDrag._sourceAt = sourceAt

UserInputService.InputChanged:Connect(function(input)
	local userInputType = input.UserInputType
	local vector2 = Vector2.new(input.Position.X, input.Position.Y)
	if v2 then
		if v2.touch and input == v2.io or not v2.touch and userInputType == Enum.UserInputType.MouseMovement then
			moved(vector2)
		end
		return
	end
	local currentData2 = currentData
	if not currentData2 then return end
	if currentData2.touch and input ~= currentData2.io then return end
	if not currentData2.touch and userInputType ~= Enum.UserInputType.MouseMovement then return end
	local distance = (vector2 - currentData2.start).Magnitude
	if currentData2.touch then
		if currentData2.kind == "bag" then
			if distance > 10 then
				local vector = vector2 - currentData2.start
				currentData = nil
				if math.abs(vector.X) > math.abs(vector.Y) * 1.1 or not canScroll(currentData2.scroller) then
					if currentData2.scroller and currentData2.canvas0 then
						currentData2.scroller.CanvasPosition = currentData2.canvas0
					end
					begin(currentData2, vector2)
				else
					object[input] = true
				end
			end
		elseif distance > 8 then
			currentData = nil
			begin(currentData2, vector2)
		end
	elseif distance > 6 then
		currentData = nil
		begin(currentData2, vector2)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	local userInputType = input.UserInputType
	if
		currentData
		and (
			currentData.touch and input == currentData.io
			or not currentData.touch and userInputType == Enum.UserInputType.MouseButton1
		)
	then
		currentData = nil
	end
	local v = v2
	if v and (v.touch and input == v.io or not v.touch and userInputType == Enum.UserInputType.MouseButton1) then
		moved(Vector2.new(input.Position.X, input.Position.Y))
		finish(input.UserInputState ~= Enum.UserInputState.Cancel and v.target ~= nil)
	end
end)

HotbarDrag._resolve = resolve
HotbarDrag._toLocal = toLocal
return HotbarDrag