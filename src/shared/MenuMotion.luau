local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local MenuMotion = {}
local WindowGlass = require(script.Parent:WaitForChild("WindowGlass"))

MenuMotion.OPEN_TIME = 0.28
MenuMotion.OPEN_FROM = 0.35
MenuMotion.OPEN_INFO = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
MenuMotion.CLOSE_TIME = 0.13
MenuMotion.CLOSE_TO = 0.72
MenuMotion.CLOSE_INFO = TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
MenuMotion.BLUR_IN, MenuMotion.BLUR_OUT = 0.25, 0.13

local function reduced()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end
MenuMotion.Reduced = reduced

local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })
local object3 = setmetatable({}, { __mode = "k" })
local object4 = setmetatable({}, { __mode = "k" })

local function cancel(key)
	local entry = object[key]
	if entry then
		entry:Cancel()
		object[key] = nil
	end
	object2[key] = (object2[key] or 0) + 1
	return object2[key]
end

function MenuMotion.PlayOpen(instance, canvasGroup)
	cancel(instance)
	pcall(WindowGlass.Apply, instance.Parent)
	if canvasGroup and canvasGroup:IsA("CanvasGroup") then
		local entry = object[canvasGroup]
		if entry then
			entry:Cancel()
			object[canvasGroup] = nil
		end
		canvasGroup.GroupTransparency = 0
	end
	if reduced() then
		instance.Scale = 1
		object3[instance] = true
	else
		if not object3[instance] or instance.Scale >= 0.995 or instance.Scale < 0.3 then
			instance.Scale = MenuMotion.OPEN_FROM
		end
		object3[instance] = true
		local tween = TweenService:Create(instance, MenuMotion.OPEN_INFO, { Scale = 1 })
		object[instance] = tween
		tween:Play()
	end
end

function MenuMotion.PlayClose(instance, _, callback)
	local result = cancel(instance)
	object4[instance] = callback
	if reduced() then
		object3[instance] = false
		object4[instance] = nil
		if callback then callback() end
		return
	end
	local tween = TweenService:Create(instance, MenuMotion.CLOSE_INFO, {
		Scale = math.min(instance.Scale, 1) * MenuMotion.CLOSE_TO,
	})
	object[instance] = tween
	local done = false
	local function finish()
		if done or object2[instance] ~= result then return end
		done = true
		object[instance] = nil
		object3[instance] = false
		object4[instance] = nil
		if callback then callback() end
	end
	tween.Completed:Connect(function(playbackState)
		if playbackState == Enum.PlaybackState.Completed then
			finish()
		end
	end)
	tween:Play()
	task.delay(MenuMotion.CLOSE_TIME + 0.35, finish)
end

function MenuMotion.DesktopFrac(p: number, p2: number, value: number?)
	local v = value or 1

	local success, result = pcall(function() return GuiService:IsTenFootInterface() end)
	if success and result then return math.max(p2, 0.92) end
	local v2 = math.clamp((p - 560) / 340, 0, 1)
	v2 = v2 * v2 * (3 - v2 * 2)
	return v + (p2 - v) * v2
end

local RunService = game:GetService("RunService")
MenuMotion.CASCADE = true
MenuMotion.CASCADE_FROM = 0.42
MenuMotion.CASCADE_INFO = TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
MenuMotion.CASCADE_STEP = 0.032
MenuMotion.CASCADE_MAX_DELAY = 0.34
MenuMotion.CascadeStats = { popped = 0, skipped = 0, restored = 0, passes = 0 }

local dict = {}
local lastTime = 0
UserInputService.InputBegan:Connect(function(input)
	if
		input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
		or input.KeyCode == Enum.KeyCode.ButtonA
	then
		lastTime = os.clock()
	end
end)

local function ancestorScale(p): number
	local v = 1
	local parent = p.Parent
	while parent and (parent:IsA("GuiObject") or parent:IsA("LayerCollector")) do
		local uiScale = parent:FindFirstChildOfClass("UIScale")
		if uiScale then v *= uiScale.Scale end
		parent = parent.Parent
	end
	return math.max(v, 0.01)
end

local function guiKids(instance)
	local guiObjects = {}
	for _, guiObject in ipairs(instance:GetChildren()) do
		if guiObject:IsA("GuiObject") and guiObject.Visible then
			table.insert(guiObjects, guiObject)
		end
	end
	return guiObjects
end

local function layoutOf(instance): Instance?
	return (instance:FindFirstChildWhichIsA("UIGridStyleLayout"))
end

local function orderSafe(instance): boolean
	local uiListLayout = layoutOf(instance)
	if not uiListLayout then return true end
	if
		uiListLayout:IsA("UIListLayout")
		and (
			uiListLayout.HorizontalFlex ~= Enum.UIFlexAlignment.None
			or uiListLayout.VerticalFlex ~= Enum.UIFlexAlignment.None
		)
	then
		return false
	end
	local guiObjects = {}
	local set = {}
	local flag = false
	for _, guiObject in ipairs(instance:GetChildren()) do
		if guiObject:IsA("GuiObject") then
			table.insert(guiObjects, guiObject)
			local key
			if uiListLayout.SortOrder == Enum.SortOrder.LayoutOrder then
				key = guiObject.LayoutOrder
			else
				key = guiObject.Name
			end
			if set[key] then flag = true end
			set[key] = true
		end
	end
	if not flag then return true end
	if uiListLayout.SortOrder ~= Enum.SortOrder.LayoutOrder then return false end

	local dict = {}
	for i, guiObject in ipairs(guiObjects) do
		dict[guiObject] = i
	end
	table.sort(guiObjects, function(a, b): boolean
		if a.LayoutOrder ~= b.LayoutOrder then return a.LayoutOrder < b.LayoutOrder end
		return dict[a] < dict[b]
	end)
	for layoutOrder, guiObject in ipairs(guiObjects) do
		guiObject.LayoutOrder = layoutOrder
	end
	if not instance:GetAttribute("MM_Ordered") then
		instance:SetAttribute("MM_Ordered", true)
		instance.ChildAdded:Connect(function(guiObject)
			if guiObject:IsA("GuiObject") and not guiObject:GetAttribute("MM_Slot") and guiObject.LayoutOrder == 0 then
				local maxLayoutOrder = 0
				for _, guiObject2 in ipairs(instance:GetChildren()) do
					if guiObject2:IsA("GuiObject") and guiObject2 ~= guiObject then
						maxLayoutOrder = math.max(maxLayoutOrder, guiObject2.LayoutOrder)
					end
				end
				guiObject.LayoutOrder = maxLayoutOrder + 1
			end
		end)
	end
	return true
end

local function isShown(p): boolean
	local instance = p
	while instance do
		if instance:IsA("GuiObject") and not instance.Visible then return false end
		if instance:IsA("LayerCollector") then return instance.Enabled ~= false end
		instance = instance.Parent
	end
	return false
end

local function cardHolder(instance)
	local function ok(instance): boolean
		if not layoutOf(instance) then
			return false
		end
		local guiObjects = guiKids(instance)
		if #guiObjects < 2 then return false end
		local ancestorScale2 = ancestorScale(guiObjects[1])
		for _, guiObject in ipairs(guiObjects) do
			if guiObject.AbsoluteSize.X / ancestorScale2 < 56 or guiObject.AbsoluteSize.Y / ancestorScale2 < 56 then
				return false
			end
		end
		return true
	end
	if ok(instance) then return instance end
	for _, guiObject in ipairs(instance:GetChildren()) do
		if
			guiObject:IsA("GuiObject")
			and guiObject.Visible
			and guiObject.AbsoluteSize.X * guiObject.AbsoluteSize.Y >= 0.5 * instance.AbsoluteSize.X * instance.AbsoluteSize.Y
			and ok(guiObject)
		then
			return guiObject
		end
	end
	return nil
end

local function gather(state, scroll)
	local currentScroll = scroll
	if not layoutOf(scroll) then
		local guiObjects = guiKids(scroll)
		if #guiObjects == 1 and layoutOf(guiObjects[1]) then
			currentScroll = guiObjects[1]
		end
	end
	local result = {}
	local product = scroll.AbsoluteSize.X * scroll.AbsoluteSize.Y

	local function classify(guiObject, depth: number)
		local entry = state.holder[guiObject]
		if entry ~= nil then return entry end
		local v = false
		if not state.seen[guiObject] then
			local cardHolder2 = cardHolder(guiObject)
			if cardHolder2 then
				v = cardHolder2
			elseif depth < 3 then
				local absoluteSize = guiObject.AbsoluteSize
				if absoluteSize.X * absoluteSize.Y > 0.45 * product then
					local ancestorScale2 = ancestorScale(guiObject)
					local count = 0
					for _, guiObject2 in ipairs(guiKids(guiObject)) do
						local absoluteSize2 = guiObject2.AbsoluteSize
						if
							absoluteSize2.X * absoluteSize2.Y < 0.92 * absoluteSize.X * absoluteSize.Y
							and absoluteSize2.X >= ancestorScale2 * 40
							and absoluteSize2.Y >= ancestorScale2 * 20
						then
							count += 1
						end
					end
					if count >= 2 then v = guiObject end
				end
			end
		end
		state.holder[guiObject] = v
		return v
	end
	local function collect(guiObject, depth: number)
		local absoluteSize = if guiObject:IsA("GuiObject") then guiObject.AbsoluteSize else nil
		for _, guiObject2 in ipairs(guiKids(guiObject)) do
			if
				not (
					guiObject2:GetAttribute("MM_Slot")
					or absoluteSize ~= nil
						and depth > 0
						and guiObject2.AbsoluteSize.X * guiObject2.AbsoluteSize.Y >= 0.92 * absoluteSize.X * absoluteSize.Y
				)
			then
				local instance = classify(guiObject2, depth)
				if instance == false then
					table.insert(result, guiObject2)
				elseif instance == guiObject2 then
					collect(guiObject2, depth + 1)
				elseif instance.Parent then
					for _, instance2 in ipairs(guiKids(instance)) do
						if not instance2:GetAttribute("MM_Slot") then
							table.insert(result, instance2)
						end
					end
				end
			end
		end
	end
	collect(currentScroll, 0)
	return result
end

local function inView(scroll, instance): boolean
	local absolutePosition = scroll.AbsolutePosition
	local absoluteSize = scroll.AbsoluteSize
	local absolutePosition2 = instance.AbsolutePosition
	local absoluteSize2 = instance.AbsoluteSize
	if absoluteSize2.X < 8 or absoluteSize2.Y < 8 then return false end
	return absolutePosition2.Y + absoluteSize2.Y > absolutePosition.Y + 6
		and absolutePosition2.Y < absolutePosition.Y + absoluteSize.Y - 6
		and absolutePosition2.X + absoluteSize2.X > absolutePosition.X + 6
		and absolutePosition2.X < absolutePosition.X + absoluteSize.X - 6
end

local function unwrap(state, guiObject)
	local wrap = state.wraps[guiObject]
	if not wrap then return end
	state.wraps[guiObject] = nil
	if wrap.moved then wrap.moved:Disconnect() end
	if wrap.tween then wrap.tween:Cancel() end
	state.busy = true
	if guiObject.Parent == wrap.mid and wrap.parent and wrap.parent.Parent then
		guiObject.Size = wrap.size
		guiObject.Position = wrap.pos
		guiObject.AnchorPoint = wrap.anchor
		guiObject.Parent = wrap.parent
		MenuMotion.CascadeStats.restored += 1
	end
	if wrap.slot then wrap.slot:Destroy() end
	state.busy = false
end

local function wrap(state, props)
	local parent = props.Parent
	layoutOf(parent)
	local frame = Instance.new("Frame")
	frame.Name = props.Name
	frame:SetAttribute("MM_Slot", true)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.LayoutOrder = props.LayoutOrder
	frame.ZIndex = props.ZIndex
	frame.AnchorPoint = props.AnchorPoint
	frame.Position = props.Position
	frame.SizeConstraint = props.SizeConstraint
	local flag = props.AutomaticSize ~= Enum.AutomaticSize.None or props:FindFirstChildWhichIsA("UIConstraint") ~= nil
	if flag then
		local ancestorScale2 = ancestorScale(props)
		frame.Size = UDim2.fromOffset(props.AbsoluteSize.X / ancestorScale2, props.AbsoluteSize.Y / ancestorScale2)
	else
		frame.Size = props.Size
	end
	local pop = Instance.new("Frame")
	pop.Name = "Pop"
	pop.BackgroundTransparency = 1
	pop.BorderSizePixel = 0
	pop.AnchorPoint = Vector2.new(0.5, 0.5)
	pop.Position = UDim2.fromScale(0.5, 0.5)
	pop.Size = UDim2.fromScale(1, 1)
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0.001
	uiScale.Parent = pop
	pop.Parent = frame
	local wrap2 = {
		slot = frame,
		mid = pop,
		scale = uiScale,
		parent = parent,
		size = props.Size,
		pos = props.Position,
		anchor = props.AnchorPoint,
	}
	state.wraps[props] = wrap2
	state.busy = true
	frame.Parent = parent
	props.Parent = pop
	props.AnchorPoint = Vector2.new(0.5, 0.5)
	props.Position = UDim2.fromScale(0.5, 0.5)
	if props.AutomaticSize == Enum.AutomaticSize.None then props.Size = UDim2.fromScale(1, 1) end
	state.busy = false

	wrap2.moved = props:GetPropertyChangedSignal("Position"):Connect(function()
		if state.busy or state.wraps[props] ~= wrap2 then return end
		local position = props.Position
		if position == UDim2.fromScale(0.5, 0.5) then return end
		unwrap(state, props)
		props.Position = position
	end)

	return wrap2
end

local function publish()
	local cascadeStats = MenuMotion.CascadeStats
	script:SetAttribute(
		"Cascade",
		string.format(
			"popped %d skipped %d restored %d passes %d",
			cascadeStats.popped,
			cascadeStats.skipped,
			cascadeStats.restored,
			cascadeStats.passes
		)
	)
end

local function cascadeOn()
	return MenuMotion.CASCADE and workspace:GetAttribute("MenuCascadeOff") ~= true and not reduced()
end
local function pass(_: string, state, kind: string)
	if not state.alive or not cascadeOn() then
		return
	end
	local spec = state.spec
	local gui = spec.gui
	if not gui or not gui.Parent then return end
	MenuMotion.CascadeStats.passes += 1
	local list = {}

	local flag = state.old == nil
	if flag then
		state.old = setmetatable({}, { __mode = "k" })
		for _, guiObject in ipairs(gui:GetDescendants()) do
			if guiObject:IsA("GuiObject") then state.old[guiObject] = true end
		end
		state.t0 = os.clock()
	end
	local flag2 = os.clock() - lastTime <= 0.45
	local function elig(key): boolean
		if flag or kind == "scroll" or flag2 then return true end
		return not state.old[key] and os.clock() - state.t0 < 0.9
	end
	if kind ~= "scroll" or not state.scrolls then
		state.scrolls, state.fixed = {}, {}
		table.clear(state.placed)
		for _, descendant in ipairs(gui:GetDescendants()) do
			if descendant:IsA("ScrollingFrame") then
				table.insert(state.scrolls, descendant)
			elseif
				descendant:IsA("UIGridStyleLayout")
				and descendant.Parent
				and descendant.Parent:IsA("GuiObject")
				and not descendant.Parent:IsA("ScrollingFrame")
				and not descendant:FindFirstAncestorWhichIsA("ScrollingFrame")
			then
				table.insert(state.fixed, descendant.Parent)
			elseif
				descendant:IsA("GuiObject")
				and not descendant:FindFirstChildWhichIsA("UIGridStyleLayout")
				and not descendant:FindFirstAncestorWhichIsA("ScrollingFrame")
			then
				local absoluteSize
				local maxValue = 0
				local foundGuiObject
				local dict = {}
				for _, guiObject in ipairs(descendant:GetChildren()) do
					if
						guiObject:IsA("GuiObject")
						and guiObject.Visible
						and guiObject.AbsoluteSize.X >= 16
						and guiObject.AbsoluteSize.Y >= 16
					then
						local text = math.floor(guiObject.AbsoluteSize.X / 2 + 0.5) .. "|"
							.. math.floor(guiObject.AbsoluteSize.Y / 2 + 0.5)
						local v = (dict[text] or 0) + 1
						dict[text] = v
						if v > maxValue then
							maxValue = v
							absoluteSize = guiObject.AbsoluteSize
							foundGuiObject = guiObject
						end
					end
				end
				if maxValue >= 3 then
					local ancestorScale2 = ancestorScale(foundGuiObject)
					if absoluteSize.X / ancestorScale2 >= 56 and absoluteSize.Y / ancestorScale2 >= 56 then
						table.insert(state.fixed, descendant)
						state.placed[descendant] = absoluteSize
					end
				end
			end
		end
	end
	if kind ~= "scroll" then
		local dict = {}
		for _, instance in ipairs(state.fixed) do
			if
				instance.Parent
				and not state.seen[instance]
				and not instance:GetAttribute("MM_Slot")
				and isShown(instance)
			then
				local list2 = guiKids(instance)
				local ancestorScale2 = ancestorScale(instance)
				local flag3 = true
				local vector = state.placed[instance]
				if vector then
					local guiObjects = {}
					for _, guiObject in ipairs(list2) do
						if
							guiObject:GetAttribute("MM_Slot")
							or math.abs(guiObject.AbsoluteSize.X - vector.X) <= 2
								and math.abs(guiObject.AbsoluteSize.Y - vector.Y) <= 2
						then
							table.insert(guiObjects, guiObject)
						end
					end
					list2 = guiObjects
					for i = 1, #list2 do
						for j = i + 1, #list2 do
							local guiObject, guiObject2 = list2[i], list2[j]
							local difference = math.min(
								guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X,
								guiObject2.AbsolutePosition.X + guiObject2.AbsoluteSize.X
							)
								- math.max(guiObject.AbsolutePosition.X, guiObject2.AbsolutePosition.X)
							local difference2 = math.min(
								guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y,
								guiObject2.AbsolutePosition.Y + guiObject2.AbsoluteSize.Y
							)
								- math.max(guiObject.AbsolutePosition.Y, guiObject2.AbsolutePosition.Y)
							if difference > 4 and difference2 > 4 then flag3 = false end
						end
					end
				end
				local minValue, maxValue = math.huge, 0
				for _, guiObject in ipairs(list2) do
					if not guiObject:GetAttribute("MM_Slot") then
						if
							guiObject.AbsoluteSize.X / ancestorScale2 < 56
							or guiObject.AbsoluteSize.Y / ancestorScale2 < 56
						then
							flag3 = false
						end
						local product = guiObject.AbsoluteSize.X * guiObject.AbsoluteSize.Y
						minValue = math.min(minValue, product)
						maxValue = math.max(maxValue, product)
					end
				end
				if maxValue > minValue * 2.5 then flag3 = false end
				if flag3 and #list2 >= 3 then
					for _, instance2 in ipairs(list2) do
						if
							not instance2:GetAttribute("MM_Slot")
							and not state.seen[instance2]
							and not state.wraps[instance2]
						then
							state.seen[instance2] = true
							if dict[instance] == nil then dict[instance] = orderSafe(instance) end
							if elig(instance2) then
								if dict[instance] and not instance2:FindFirstChildWhichIsA("UIFlexItem") then
									table.insert(list, instance2)
								else
									MenuMotion.CascadeStats.skipped += 1
								end
							end
						end
					end
				end
			end
		end
	end

	for _, scroll in ipairs(state.scrolls) do
		if scroll.Parent and scroll.AbsoluteSize.X > 80 and scroll.AbsoluteSize.Y > 60 and isShown(scroll) then
			if not state.hooked[scroll] then
				state.hooked[scroll] = true
				table.insert(
					state.conns,
					scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
						state.request("scroll")
					end)
				)
				table.insert(state.conns, scroll.DescendantAdded:Connect(function(guiObject)
					if not state.busy and guiObject:IsA("GuiObject") then state.request("added") end
				end))
			end
			local byParent = {}
			for _, instance in ipairs(gather(state, scroll)) do
				if not state.seen[instance] and not state.wraps[instance] and inView(scroll, instance) then
					state.seen[instance] = true
					local parent = instance.Parent
					if byParent[parent] == nil then byParent[parent] = orderSafe(parent) end
					if elig(instance) then
						if byParent[parent] and not instance:FindFirstChildWhichIsA("UIFlexItem") then
							table.insert(list, instance)
						else
							MenuMotion.CascadeStats.skipped += 1
						end
					end
				end
			end
		end
	end

	publish()

	if #list == 0 then return end
	table.sort(list, function(a, b): boolean
		local y = a.AbsolutePosition.Y
		local y2 = b.AbsolutePosition.Y
		if math.abs(y - y2) > 12 then return y < y2 end
		return a.AbsolutePosition.X < b.AbsolutePosition.X
	end)
	local menuCascadeSlow = tonumber(workspace:GetAttribute("MenuCascadeSlow")) or 1
	local product = math.min(MenuMotion.CASCADE_STEP, MenuMotion.CASCADE_MAX_DELAY / math.max(1, #list - 1))
		* menuCascadeSlow
	local info = if menuCascadeSlow == 1
		then MenuMotion.CASCADE_INFO
		else TweenInfo.new(0.26 * menuCascadeSlow, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	for i, guiObject in ipairs(list) do
		local success, result = pcall(wrap, state, guiObject)
		if success and result then
			MenuMotion.CascadeStats.popped += 1
			task.delay((i - 1) * product, function()
				if state.wraps[guiObject] ~= result then return end
				if guiObject.Parent ~= result.mid then
					unwrap(state, guiObject)
					return
				end
				result.scale.Scale = MenuMotion.CASCADE_FROM
				local tween = TweenService:Create(result.scale, info, { Scale = 1 })
				result.tween = tween
				tween.Completed:Connect(function()
					if state.wraps[guiObject] == result then unwrap(state, guiObject) end
				end)
				tween:Play()
			end)
		else
			unwrap(state, guiObject)
			MenuMotion.CascadeStats.skipped += 1
		end
	end
end

function MenuMotion.CascadeStop(key: string)
	local entry = dict[key]
	if not entry then return end
	dict[key] = nil
	entry.alive = false
	for _, conn in ipairs(entry.conns) do
		conn:Disconnect()
	end
	for k in pairs(table.clone(entry.wraps)) do
		pcall(unwrap, entry, k)
	end
end

function MenuMotion.CascadeStart(key: string, spec)
	MenuMotion.CascadeStop(key)
	if not cascadeOn() or spec.cascade == false or not spec.gui then
		return
	end
	local v = {
		alive = true,
		spec = spec,
		conns = {},
		wraps = {},
		seen = setmetatable({}, { __mode = "k" }),
		hooked = setmetatable({}, { __mode = "k" }),
		holder = setmetatable({}, { __mode = "k" }),
		placed = setmetatable({}, { __mode = "k" }),
		queued = false,
		busy = false,
	}
	dict[key] = v
	function v.request(p: string)
		if v.queued or not v.alive then return end
		v.queued = true
		task.spawn(function()
			RunService.Heartbeat:Wait()
			v.queued = false
			if v.alive then
				local success, result = pcall(pass, key, v, p)
				if not success then warn("[MenuMotion] cascade:", result) end
			end
		end)
	end
	task.spawn(function()
		local startTime = os.clock()
		while v.alive and not spec.gui.Enabled and os.clock() - startTime < 1 do
			RunService.Heartbeat:Wait()
		end
		RunService.Heartbeat:Wait()
		if v.alive then
			local success, result = pcall(pass, key, v, "open")
			if not success then warn("[MenuMotion] cascade:", result) end
		end
	end)
end

local valuesByKey = {}
local nows = {}
local dict2 = {}
local object5 = setmetatable({}, { __mode = "k" })
local object6 = setmetatable({}, { __mode = "k" })

local function drawn(instance): boolean
	if instance:IsA("CanvasGroup") or instance:IsA("ScrollingFrame") then return true end
	if instance.BackgroundTransparency < 0.98 then return true end
	if
		(instance:IsA("ImageLabel") or instance:IsA("ImageButton"))
		and instance.Image ~= ""
		and instance.ImageTransparency < 0.98
	then
		return true
	end
	if
		(instance:IsA("TextLabel") or instance:IsA("TextButton"))
		and instance.Text ~= ""
		and instance.TextTransparency < 0.98
	then
		return true
	end
	return false
end
local function pressInside(ancestor, p, vector: Vector2)
	local parent = ancestor.Parent
	if not parent or not parent:IsA("PlayerGui") then return false end
	local currentCameraVector = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
		or Vector2.new(1920, 1080)
	local function test(vector: Vector2): boolean
		local success, result = pcall(function()
			return parent:GetGuiObjectsAtPosition(vector.X, vector.Y)
		end)
		if not success or not result then return false end
		for _, guiObject in ipairs(result) do
			if guiObject ~= p and guiObject:IsDescendantOf(ancestor) then
				local absoluteSize = guiObject.AbsoluteSize
				if
					absoluteSize.X * absoluteSize.Y < currentCameraVector.X * currentCameraVector.Y * 0.85
					and drawn(guiObject)
				then
					return true
				end
			end
		end
		return false
	end
	if test(vector) then return true end

	local success, result = pcall(function()
		return UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
	end)
	return success and UserInputService.MouseEnabled and test(result) or false
end

local function isPointer(input): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function catcherFor(key: string, p)
	if dict2[key] and dict2[key].Parent then return dict2[key] end
	local gui = p.gui
	if not gui then return nil end
	local v
	for _, button in ipairs(gui:GetChildren()) do
		if
			button:IsA("GuiButton")
			and button.Size.X.Scale >= 0.99
			and button.Size.Y.Scale >= 0.99
			and not button:FindFirstChildWhichIsA("GuiObject")
		then
			v = button
			break
		end
	end

	if not v then
		local outsideClose = Instance.new("TextButton")
		outsideClose.Name = "OutsideClose"
		outsideClose.AnchorPoint = Vector2.new(0.5, 0.5)
		outsideClose.Position = UDim2.fromScale(0.5, 0.5)
		outsideClose.Size = UDim2.new(1, 600, 1, 600)
		outsideClose.BackgroundTransparency = 1
		outsideClose.Text = ""
		outsideClose.AutoButtonColor = false
		outsideClose.Selectable = false
		outsideClose.ZIndex = -100
		outsideClose:SetAttribute("NoUIFeedback", true)
		outsideClose.Parent = gui
		v = outsideClose
	end
	local v2 = v
	dict2[key] = v2
	v2.InputBegan:Connect(function(input)
		if not isPointer(input) then
			return
		end
		object5[v2] = os.clock()
		local value = valuesByKey[key]
		object6[v2] = value ~= nil
			and value.gui ~= nil
			and pressInside(value.gui, v2, Vector2.new(input.Position.X, input.Position.Y))
	end)
	v2.Activated:Connect(function()
		local value = valuesByKey[key]
		local now = nows[key]
		if not value or not now or value.dismissible == false then return end
		local entry = object5[v2]
		if not entry or entry < now + 0.05 then return end
		if object6[v2] then return end
		if value.canDismiss and not value.canDismiss() then return end

		pcall(function() require(script.Parent:WaitForChild("UIFeedback")).Play("Click") end)
		pcall(value.close)
	end)
	return v2
end

local function extendBackdrops(instance)
	if not instance then return end
	for _, button in ipairs(instance:GetChildren()) do
		if
			button:IsA("GuiButton")
			and button.Size.X.Scale >= 0.99
			and button.Size.Y.Scale >= 0.99
			and button.Size.X.Offset == 0
			and button.Size.Y.Offset == 0
			and button.FindFirstChildWhichIsA
			and not button:FindFirstChildWhichIsA("GuiObject")
		then
			button.AnchorPoint = Vector2.new(0.5, 0.5)
			button.Position = UDim2.fromScale(0.5, 0.5)
			button.Size = UDim2.new(1, 600, 1, 600)
		end
	end
end
MenuMotion.ExtendBackdrops = extendBackdrops

function MenuMotion.Register(key: string, p)
	valuesByKey[key] = p
	task.defer(function()
		if p.dismissible ~= false then catcherFor(key, p) end
		pcall(extendBackdrops, p.gui)
	end)
end

local set = { CreaturePanel = true, Animals = true, ThrowPower = true, PadControls = true }
local childNames = {
	"MainHUD", "CurrencyHUD", "LevelHUD", "GlobalRankHUD", "LiveEventHUD", "GiantEggHUD", "QuickInventory", "SettingsTopbar", "TouchGui", "OwnerFlingTouch",
	"PrivateToolsOpen", "LuckChargesHUD", "MachineUpgrade", "TrainingPopups",
	"TrainingBubbles", "EngagementNotice", "HunterGuildToast", "ComboHUD", "PlotFullNotice", "LiveEventAdmin", "StudioPurchaseTestGui", "CrossingPreviewPanel",
	"DevBuildBadge", "SplitDevPanel", "R2ProgressHUD", "WayLineHUD", "PowerMeterGui", "Realm2Seals", "VoidSpearHud",
}
local nameSet = { PowerMeterGui = true, TouchGui = true }
local list = {}
local lastValue = false
local function owners()
	local guiSet = {}
	for k in pairs(nows) do
		local value = valuesByKey[k]
		if value then
			if typeof(value.gui) == "Instance" then guiSet[value.gui] = true end
			local window = value.window
			local screenGui = typeof(window) == "Instance" and window:FindFirstAncestorWhichIsA("ScreenGui")
			if screenGui then guiSet[screenGui] = true end
		end
	end
	return guiSet
end
local function hush()
	local flag = false
	local success, result = pcall(function()
		return require(script.Parent:WaitForChild("UIKit")).OnPhone()
	end)
	if success and result then
		for k in pairs(nows) do
			if not set[k] then flag = true end
		end
	end
	local guiSet = owners()
	if flag and lastValue then
		for i = #list, 1, -1 do
			local item = list[i]
			if guiSet[item] then
				if item.Parent then item.Enabled = true end
				table.remove(list, i)
			end
		end
	end
	if flag == lastValue then return end
	lastValue = flag
	if flag then
		local playerGui = game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
		for _, childName in ipairs(childNames) do
			local screenGui = playerGui and playerGui:FindFirstChild(childName)
			local window = screenGui and screenGui:FindFirstChild("Window")
			if
				screenGui
				and screenGui:IsA("ScreenGui")
				and screenGui.Enabled
				and not (guiSet[screenGui] or window and window:IsA("GuiObject") and window.Visible)
			then
				screenGui.Enabled = false
				table.insert(list, screenGui)
			end
		end
		task.spawn(function()
			while lastValue do
				task.wait(0.5)
				hush()
			end
		end)
	else
		local list2 = list
		list = {}
		for i = #list2, 1, -1 do
			if nameSet[list2[i].Name] then
				if list2[i].Parent then list2[i].Enabled = true end
				table.remove(list2, i)
			end
		end
		task.spawn(function()
			local localPlayer = game:GetService("Players").LocalPlayer
			while localPlayer:GetAttribute("CineHudOn") == true do
				task.wait(0.1)
			end
			for _, item in ipairs(list2) do
				if lastValue then
					table.insert(list, item)
				elseif item.Parent and not item.Enabled then
					item.Enabled = true
				end
			end
		end)
	end
end

function MenuMotion.Opened(key: string)
	if valuesByKey[key] and valuesByKey[key].gui then
		pcall(WindowGlass.Apply, valuesByKey[key].window or valuesByKey[key].gui)
	end
	for k in pairs(nows) do
		if k ~= key then
			nows[k] = nil
			local value = valuesByKey[k]
			if value then pcall(value.leave or value.close) end
		end
	end
	nows[key] = os.clock()
	local spec = valuesByKey[key]
	if spec and spec.dismissible ~= false then catcherFor(key, spec) end
	if spec then MenuMotion.CascadeStart(key, spec) end
	hush()
end

function MenuMotion.Closed(key: string)
	nows[key] = nil
	MenuMotion.CascadeStop(key)
	hush()
end

function MenuMotion.IsOpen(key: string): boolean
	return nows[key] ~= nil
end

function MenuMotion.Spec(key: string)
	return valuesByKey[key]
end
function MenuMotion.OpenFor(key: string)
	return if nows[key] then os.clock() - nows[key] else -1
end
function MenuMotion.Back(key: string): boolean
	local value = valuesByKey[key]
	if not value or not nows[key] then return false end
	if value.canDismiss and not value.canDismiss() then return false end
	pcall(function() require(script.Parent:WaitForChild("UIFeedback")).Play("Click") end)
	pcall(value.close)
	return true
end

function MenuMotion.Force(key: string)
	local value = valuesByKey[key]
	for _ = 1, 5 do
		if not value or not nows[key] then
			break
		end
		pcall(value.leave or value.close)
	end
	nows[key] = nil
	MenuMotion.CascadeStop(key)
	local gui = value and value.gui
	if not gui then return end
	for instance, callback in pairs(table.clone(object4)) do
		if instance:IsDescendantOf(gui) then
			object4[instance] = nil
			object3[instance] = false
			pcall(callback)
		end
	end
	if value.isShown then
		pcall(value.forceHide)
	elseif gui:IsA("ScreenGui") and gui.Enabled then
		gui.Enabled = false
	end
end

function MenuMotion.CloseAll()
	for k in pairs(nows) do
		nows[k] = nil
		local value = valuesByKey[k]
		if value then pcall(value.leave or value.close) end
	end
end

MenuMotion.Rescued = 0
task.spawn(function()
	local nows2 = {}
	local nows3 = {}
	local nows4 = {}
	while true do
		task.wait(0.5)

		local playerGui = game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if playerGui then
			for _, screenGui in ipairs(playerGui:GetChildren()) do
				local match = screenGui:IsA("ScreenGui") and screenGui.Enabled and screenGui.Name:match("^(.+)Dim$")
				local playerGuiScreenGui = match and playerGui:FindFirstChild(match .. "Gui")
				if playerGuiScreenGui and playerGuiScreenGui:IsA("ScreenGui") and not playerGuiScreenGui.Enabled then
					nows4[screenGui] = nows4[screenGui] or os.clock()
					if os.clock() - nows4[screenGui] > 0.45 then
						nows4[screenGui] = nil
						screenGui.Enabled = false
						MenuMotion.Rescued += 1
					end
				else
					nows4[screenGui] = nil
				end
			end
		end

		for k, value in pairs(valuesByKey) do
			local gui = value.gui
			local isShown2 = value.isShown

			if
				nows[k]
				and gui
				and gui.Parent
				and gui:IsA("ScreenGui")
				and (not gui.Enabled or isShown2 ~= nil and isShown2() == false)
			then
				local localPlayer = game:GetService("Players").LocalPlayer
				if
					localPlayer:GetAttribute("IsThrowing") == true
					or localPlayer:GetAttribute("InThrowCinematic") == true
					or localPlayer:GetAttribute("InEncounter") == true
					or localPlayer:GetAttribute("CinematicHold") == true
				then
					nows3[k] = nil
				else
					nows3[k] = nows3[k] or os.clock()
					if os.clock() - nows3[k] > 1.2 then
						nows3[k] = nil
						MenuMotion.Rescued += 1
						MenuMotion.Force(k)
					end
				end
			else
				nows3[k] = nil
			end
			if gui and gui.Parent and gui:IsA("ScreenGui") and gui.Enabled and not nows[k] then
				nows2[k] = nows2[k] or os.clock()
				local elapsed = os.clock() - nows2[k]
				if elapsed > 0.4 and elapsed < 1.5 then pcall(value.close) end
				if elapsed > 1.5 then
					nows2[k] = nil
					MenuMotion.Rescued += 1
					for instance, callback in pairs(table.clone(object4)) do
						if instance:IsDescendantOf(gui) then
							object4[instance] = nil
							object3[instance] = false
							pcall(callback)
						end
					end
					if gui.Enabled then gui.Enabled = false end
				end
			else
				nows2[k] = nil
			end
		end
	end
end)

function MenuMotion.AnyOpen()
	for k in pairs(nows) do
		return k
	end
	return nil
end

return MenuMotion