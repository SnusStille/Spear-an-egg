local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PadKit = require(Shared:WaitForChild("PadKit"))
if not PadKit.Live and not game:GetService("RunService"):IsStudio() then return end
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local KeyCode = Enum.KeyCode
local new = UIKit.new
local newVector2, fromRGB = Vector2.new, Color3.fromRGB

local result = fromRGB(18, 18, 22)
local white = Color3.new(1, 1, 1)
local color = fromRGB(255, 222, 92)
pcall(function() GuiService.AutoSelectGuiEnabled = false end)

local selectionImageObject = new("Frame", {
	Name = "PadFocus",
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 12, 1, 12),
	Position = UDim2.fromOffset(-6, -6),
	ZIndex = 100,
})
new("UICorner", { CornerRadius = UDim.new(0, 14) }, selectionImageObject)
local object = new("UIStroke", {
	Thickness = 5,
	Color = color,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	LineJoinMode = Enum.LineJoinMode.Round,
}, selectionImageObject)
local object2 = new("Frame", {
	BackgroundTransparency = 1,
	Size = UDim2.new(1, -2, 1, -2),
	Position = UDim2.fromOffset(1, 1),
	ZIndex = 100,
}, selectionImageObject)
new("UICorner", { CornerRadius = UDim.new(0, 13) }, object2)
new("UIStroke", { Thickness = 2, Color = result, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object2)
PlayerGui.SelectionImageObject = selectionImageObject
local selectionImageObject2 = new("Frame", {
	Name = "PadNoFocus",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(0, 0),
})

local function shownIn(p, guiObject)
	local instance = p
	while instance and instance ~= guiObject do
		if instance:IsA("GuiObject") and not instance.Visible then return false end
		if instance:IsA("LayerCollector") then return instance.Enabled end
		instance = instance.Parent
	end
	if guiObject:IsA("GuiObject") and not guiObject.Visible then return false end
	return true
end
local function screen()
	local currentCamera = Workspace.CurrentCamera
	return if currentCamera then currentCamera.ViewportSize else newVector2(1280, 720)
end
local function big(guiObject): boolean
	local vector = screen()
	return guiObject.AbsoluteSize.X >= vector.X * 0.9 and guiObject.AbsoluteSize.Y >= vector.Y * 0.82
end
local function clipped(guiObject, p): boolean
	local position = guiObject.AbsolutePosition + guiObject.AbsoluteSize / 2
	local parent = guiObject.Parent
	while parent and parent ~= p do
		if parent:IsA("ScrollingFrame") then
			local absolutePosition, absoluteSize = parent.AbsolutePosition, parent.AbsoluteSize
			if
				position.X < absolutePosition.X
				or position.Y < absolutePosition.Y
				or position.X > absolutePosition.X + absoluteSize.X
				or position.Y > absolutePosition.Y + absoluteSize.Y
			then
				return true
			end
		end
		parent = parent.Parent
	end
	return false
end
local function isClose(instance): boolean
	local name = instance.Name:lower()
	local name2 = instance.Parent and instance.Parent.Name:lower() or ""
	return name:find("close") ~= nil or name2:find("close") ~= nil or name == "x"
end
local function usable(instance, guiObject)
	return (instance:IsA("GuiButton") or instance:IsA("TextBox"))
		and instance.Selectable
		and instance.AbsoluteSize.X >= 16
		and instance.AbsoluteSize.Y >= 14
		and not big(instance)
		and shownIn(instance, guiObject)
end

local object3 = setmetatable({}, { __mode = "k" })
local function clean(instance)
	local guiObjects = {}
	for instance2, v in pairs(object3) do
		if instance2:IsDescendantOf(instance) and (not v.Parent or not shownIn(v, instance)) then
			instance2.Selectable = true
			object3[instance2] = nil
		end
	end
	for _, guiObject in ipairs(instance:GetDescendants()) do
		if guiObject:IsA("GuiButton") and usable(guiObject, instance) then
			local position = guiObject.AbsolutePosition + guiObject.AbsoluteSize / 2
			local absoluteSize = guiObject.AbsoluteSize
			local text = math.round(position.X / 8) .. ":" .. math.round(position.Y / 8)
			local guiObject2 = guiObjects[text]
			if
				guiObject2
				and math.abs(guiObject2.AbsoluteSize.X - absoluteSize.X) < absoluteSize.X * 0.25
				and math.abs(guiObject2.AbsoluteSize.Y - absoluteSize.Y) < absoluteSize.Y * 0.25
			then
				local isDescendant = guiObject:IsDescendantOf(guiObject2)
					or not guiObject2:IsDescendantOf(guiObject) and guiObject.ZIndex >= guiObject2.ZIndex
				local guiObject3 = if isDescendant then guiObject2 else guiObject
				local guiObject4 = if isDescendant then guiObject else guiObject2
				guiObject3.Selectable = false
				object3[guiObject3] = guiObject4
				guiObjects[text] = guiObject4
			else
				guiObjects[text] = guiObject
			end
		end
		if guiObject:IsA("GuiButton") and guiObject.Selectable and big(guiObject) then
			guiObject.Selectable = false
		end
		if
			guiObject:IsA("GuiButton")
			and guiObject.Selectable
			and guiObject.AbsoluteSize.X < 26
			and guiObject.AbsoluteSize.Y > guiObject.AbsoluteSize.X * 2.2
		then
			guiObject.Selectable = false
		end
		if guiObject:IsA("ScrollingFrame") then guiObject.Selectable = false end
	end
end
local function pick(guiObject, vector2: Vector2?)
	local foundTextBox
	local minValue = math.huge
	local v
	local vector = if guiObject:IsA("GuiObject") then guiObject.AbsolutePosition else newVector2(0, 0)
	for _, textBox in ipairs(guiObject:GetDescendants()) do
		if usable(textBox, guiObject) and not clipped(textBox, guiObject) then
			if textBox:GetAttribute("PadFirst") == true and not vector2 then return textBox end
			if isClose(textBox) then
				v = v or textBox
			else
				local position = textBox.AbsolutePosition + textBox.AbsoluteSize / 2
				local v2
				if vector2 then
					v2 = (position - vector2).Magnitude
				else
					v2 = (position.Y - vector.Y) * 1.6 + (position.X - vector.X)
				end
				if not vector2 then
					if textBox:IsA("TextBox") then v2 += 4000 end
					if math.min(textBox.AbsoluteSize.X, textBox.AbsoluteSize.Y) < screen().Y * 0.045 then
						v2 += 700
					end
				end
				if v2 < minValue then
					foundTextBox = textBox
					minValue = v2
				end
			end
		end
	end
	return foundTextBox or v
end

local function solid(guiObject): boolean
	if guiObject:IsA("GuiButton") and guiObject.Active then return true end
	if guiObject.BackgroundTransparency < 0.85 then return true end
	return (guiObject:IsA("ImageLabel") or guiObject:IsA("ImageButton"))
		and guiObject.Image ~= ""
		and guiObject.ImageTransparency < 0.7
end
local function hits(vector: Vector2)
	local success, result = pcall(function()
		return PlayerGui:GetGuiObjectsAtPosition(vector.X, vector.Y)
	end)
	return if success then result else {}
end
local function area(guiObject)
	return guiObject.AbsoluteSize.X * guiObject.AbsoluteSize.Y
end
local function around(guiObject, vector: Vector2): boolean
	local absolutePosition, absoluteSize = guiObject.AbsolutePosition, guiObject.AbsoluteSize
	return vector.X >= absolutePosition.X
		and vector.Y >= absolutePosition.Y
		and vector.X <= absolutePosition.X + absoluteSize.X
		and vector.Y <= absolutePosition.Y + absoluteSize.Y
end
local function branch(instance, selectedObject)
	local v = instance
	while v.Parent and not selectedObject:IsDescendantOf(v.Parent) do
		v = v.Parent
	end
	return v
end
local v = {}

local function layer(ancestor, w, selectedObject)
	local position = w.AbsolutePosition + w.AbsoluteSize / 2
	local vector = screen()
	local function card(guiObject)
		if not guiObject:IsA("GuiObject") or not guiObject:IsDescendantOf(ancestor) then
			return nil
		end
		if not around(guiObject, position) or area(guiObject) < area(w) * 0.12 then
			return nil
		end
		if pick(guiObject) then return guiObject end
		if area(guiObject) < area(w) * 0.7 then
			return nil
		end
		local foundGuiObject
		local flag = false
		for _, guiObject2 in ipairs(guiObject.Parent:GetChildren()) do
			if guiObject2 == guiObject then
				flag = true
			elseif
				guiObject2:IsA("GuiObject")
				and guiObject2.Visible
				and (guiObject2.ZIndex > guiObject.ZIndex or flag and guiObject2.ZIndex == guiObject.ZIndex)
				and not selectedObject:IsDescendantOf(guiObject2)
				and around(guiObject2, position)
				and (not foundGuiObject or guiObject2.ZIndex >= foundGuiObject.ZIndex)
				and pick(guiObject2)
			then
				foundGuiObject = guiObject2
			end
		end
		return foundGuiObject
	end
	for _, instance in ipairs(hits(selectedObject.AbsolutePosition + selectedObject.AbsoluteSize / 2)) do
		if instance == selectedObject or instance:IsDescendantOf(selectedObject) then
			break
		end
		if
			instance:IsDescendantOf(ancestor)
			and not selectedObject:IsDescendantOf(instance)
			and solid(instance)
			and area(instance) >= area(selectedObject) * 2
			and area(instance) >= vector.X * vector.Y * 0.05
		then
			local card2 = card(branch(instance, selectedObject))
			if card2 then return card2 end
		end
	end

	local guiObject
	for _, instance in ipairs(hits(position)) do
		if instance:IsDescendantOf(ancestor) and not selectedObject:IsDescendantOf(instance) and solid(instance) then
			guiObject = branch(instance, selectedObject)
			break
		end
	end

	if not guiObject then return nil end
	if guiObject == v.front and w == v.w then
		return if v.over and v.over.Parent then v.over else nil
	end
	local v2, v3, v4 = v, v, v
	v2.front = guiObject
	v3.w = w
	v4.over = nil
	if not guiObject:IsA("GuiObject") or area(guiObject) < area(w) * 0.05 then
		return nil
	end
	for _, button in ipairs(w:GetDescendants()) do
		if
			button:IsA("GuiButton")
			and button.Selectable
			and not button:IsDescendantOf(guiObject)
			and not guiObject:IsDescendantOf(button)
			and usable(button, ancestor)
			and area(button) < vector.X * vector.Y * 0.12
		then
			local position2 = button.AbsolutePosition + button.AbsoluteSize / 2
			if around(guiObject, position2) and not clipped(button, ancestor) then
				for _, instance in ipairs(hits(position2)) do
					if instance == button or instance:IsDescendantOf(button) then
						break
					end
					if instance:IsDescendantOf(guiObject) and solid(instance) then
						v.over = card(guiObject)
						return v.over
					end
				end
			end
		end
	end
	return nil
end

local object4 = setmetatable({}, { __mode = "k" })
local function own(guiObject, instance, p)
	local position = instance.AbsolutePosition + instance.AbsoluteSize / 2
	local vector = screen()

	local foundParent
	local parent = p.Parent
	while parent and parent ~= instance and parent ~= guiObject do
		if
			parent:IsA("GuiObject")
			and solid(parent)
			and around(parent, position)
			and area(parent) >= area(instance) * 0.12
		then
			local v = object4[parent]
			if not v or not v.yes and os.clock() - v.at > 1.5 then
				v = { yes = false, at = os.clock() }
				object4[parent] = v
				for _, button in ipairs(instance:GetDescendants()) do
					if
						button:IsA("GuiButton")
						and button.Selectable
						and not button:IsDescendantOf(parent)
						and not parent:IsDescendantOf(button)
						and usable(button, guiObject)
						and area(button) < vector.X * vector.Y * 0.12
					then
						local position2 = button.AbsolutePosition + button.AbsoluteSize / 2
						if around(parent, position2) and not clipped(button, guiObject) then
							for _, instance2 in ipairs(hits(position2)) do
								if instance2 == button or instance2:IsDescendantOf(button) then
									break
								end
								if instance2 == parent or instance2:IsDescendantOf(parent) and solid(instance2) then
									v.yes = true
									break
								end
							end

							if v.yes then
								break
							end
						end
					end
				end
			end

			if v.yes then foundParent = parent end
		end
		parent = parent.Parent
	end
	return foundParent
end
local function windowOf(spec)
	if spec.window and spec.window:IsA("GuiObject") then return spec.window end
	local gui = spec.gui
	if not gui then return nil end
	local foundGuiObject
	local maxValue = 0
	for _, guiObject in ipairs(gui:GetChildren()) do
		if
			guiObject:IsA("GuiObject")
			and guiObject.Visible
			and (not guiObject:IsA("GuiButton") or not big(guiObject))
			and guiObject.Name ~= "MenuCatcher"
		then
			local product = guiObject.AbsoluteSize.X * guiObject.AbsoluteSize.Y
			if product > maxValue then
				foundGuiObject = guiObject
				maxValue = product
			end
		end
	end
	return foundGuiObject
end
local function lock(state)
	if not state then return end
	state.SelectionGroup = true
	state.SelectionBehaviorUp, state.SelectionBehaviorDown = Enum.SelectionBehavior.Stop, Enum.SelectionBehavior.Stop
	state.SelectionBehaviorLeft, state.SelectionBehaviorRight = Enum.SelectionBehavior.Stop, Enum.SelectionBehavior.Stop
end

local v2
local position
local function sel(selectedObject)
	GuiService.SelectedObject = selectedObject
end
local function attr(attributeName: string): boolean
	return LocalPlayer:GetAttribute(attributeName) == true
end
local function busy()
	return attr("IsThrowing") or attr("InThrowCinematic") or attr("IsTraining") or attr("ThrowMeterActive")
end
local function freeze(value: boolean)
	if value then
		ContextActionService:BindActionAtPriority(
			"PadFocusHold",
			function() return Enum.ContextActionResult.Sink end,
			false,
			2600,
			KeyCode.Thumbstick1
		)
		return
	end
	ContextActionService:UnbindAction("PadFocusHold")
end
local function leave()
	if not v2 then return end
	local v = v2
	v2 = nil
	freeze(false)
	if v.watch then
		v.watch:Disconnect()
		v.watch = nil
	end
	if v.sub and v.sub.Parent then v.sub.SelectionGroup = false end
	local selectedObject = GuiService.SelectedObject
	if selectedObject and (v.kind ~= "auto" or selectedObject == v.root) then
		sel(nil)
	end

	if v.kind == "auto" and v.root.Parent then
		v.root.Selectable = false
		v.root.SelectionImageObject = nil
	end
end
local lastTime = 0
local function keep(selectedObject)
	local ancestryChangedConnection = selectedObject.AncestryChanged:Connect(function()
		if not v2 or not selectedObject:IsDescendantOf(PlayerGui) then return end
		local now = os.clock()
		task.defer(function()
			for _ = 1, 3 do
				if
					v2
					and GuiService.SelectedObject ~= selectedObject
					and os.clock() - lastTime < 0.1
					and lastTime > now - 0.008
					and selectedObject:IsDescendantOf(PlayerGui)
					and selectedObject.Selectable
				then
					sel(selectedObject)
					break
				end

				RunService.Heartbeat:Wait()
			end
		end)
	end)
	task.spawn(function()
		while GuiService.SelectedObject == selectedObject do
			task.wait(0.25)
		end
		task.wait(0.25)
		ancestryChangedConnection:Disconnect()
	end)
end
GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
	local selectedObject = GuiService.SelectedObject
	lastTime = os.clock()
	if selectedObject and v2 and v2.kind == "menu" then keep(selectedObject) end
	if selectedObject and selectedObject:IsA("ScrollingFrame") then
		selectedObject.Selectable = false
		sel(if v2 and PadKit.On() then pick(selectedObject, position) else nil)
		return
	end
	if selectedObject then
		position = selectedObject.AbsolutePosition + selectedObject.AbsoluteSize / 2
	end
	if v2 and v2.kind == "menu" and selectedObject then v2.last = selectedObject end
end)

local childNames = {
	"GiantEggHUD", "MainHUD", "CurrencyHUD", "Realm2Seals", "VoidSpearHud", "SettingsTopbar", "LuckChargesHUD",
}
local instance
local nameSet = {
	LiveEventAdmin = true,
	CrossingPreviewPanel = true,
	StudioPurchaseTestGui = true,
	SplitDevPanel = true,
	AdminEventPanel = true,
	EggHuntAdminPanel = true,
}
local function eggButton(childName: string)
	local giantEggHUD = PlayerGui:FindFirstChild("GiantEggHUD")
	local child = giantEggHUD and giantEggHUD.Enabled and giantEggHUD:FindFirstChild(childName, true)
	local hit = child and child:FindFirstChild("Hit")
	return if hit and usable(hit, giantEggHUD) then hit else nil
end
local function hudPick()
	local v = eggButton("Leave") or eggButton("Join")
	if v then return v end
	if instance and instance:IsDescendantOf(PlayerGui) then
		local layerCollector = instance:FindFirstAncestorWhichIsA("LayerCollector")
		if layerCollector and usable(instance, layerCollector) then return instance end
	end
	for _, childName in ipairs(childNames) do
		local screenGui = PlayerGui:FindFirstChild(childName)
		if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then
			local result = pick(screenGui)
			if result then return result end
		end
	end
	return nil
end
local function enterHud(p)
	if busy() then
		return
	end
	local instance = p or hudPick()
	if not instance then return end
	v2 = {
		kind = "hud",
		root = instance:FindFirstAncestorWhichIsA("LayerCollector"),
		fight = eggButton("Leave") ~= nil,
	}
	freeze(true)
	sel(instance)
end

local lasts = {}
local nameSet2 = {
	ClaimPrompt = true,
	PowerMeterGui = true,
	VoidSpearMeter = true,
	LiveEventHUD = true,
	TutorialHUD = true,
	TutorialHudPointer = true,
	PetPlacementGui = true,
	QuickInventory = true,
	LevelHUD = true,
	TrainingBubbles = true,
	PadHints = true,
	GlobalRankHUD = true,
	OwnerShow = true,
	TouchGui = true,
}

local function isWindow(screenGui)
	return screenGui ~= nil
		and screenGui:IsA("ScreenGui")
		and screenGui.Enabled
		and not nameSet[screenGui.Name]
		and not nameSet2[screenGui.Name]
		and not table.find(childNames, screenGui.Name)
end
local function menuGui(layerCollector): boolean
	local anyOpen = MenuMotion.AnyOpen()
	local spec = anyOpen and MenuMotion.Spec(anyOpen)
	return spec ~= nil and spec.gui == layerCollector
end
local function inFront()
	if busy() or attr("InEncounter") or attr("CinematicHold") then
		return nil
	end
	local vector = screen() / 2 - GuiService:GetGuiInset()
	for _, instance in ipairs(hits(vector)) do
		if solid(instance) then
			local layerCollector = instance:FindFirstAncestorWhichIsA("LayerCollector")
			if layerCollector and menuGui(layerCollector) then
				return nil
			end
			if isWindow(layerCollector) then
				local v = instance
				while v.Parent ~= layerCollector and v.Parent do
					v = v.Parent
				end
				if pick(v) then return layerCollector end
				for _, guiObject in ipairs(layerCollector:GetChildren()) do
					if
						guiObject ~= v
						and guiObject:IsA("GuiObject")
						and guiObject.Visible
						and around(guiObject, vector)
						and pick(guiObject)
					then
						return layerCollector
					end
				end
			end
		end
	end

	local selectedObject = GuiService.SelectedObject
	local layerCollector = selectedObject and selectedObject:FindFirstAncestorWhichIsA("LayerCollector")
	if
		layerCollector
		and isWindow(layerCollector)
		and not menuGui(layerCollector)
		and usable(selectedObject, layerCollector)
	then
		return layerCollector
	end
	return nil
end
local nameSet3 = { Decline = true, CancelGift = true, Cancel = true, Back = true, Continue = true, Skip = true }
local function toBack(instance, flag: boolean?): string?
	for _, descendant in ipairs(instance:GetDescendants()) do
		if PadKit.Closers[descendant] and usable(descendant, instance) then
			if not flag then
				PadKit.OwnClosed = os.clock()
				UIFeedback.Play("Close")
				task.spawn(PadKit.Closers[descendant])
			end
			return "Close"
		end
	end
	for _, descendant in ipairs(instance:GetDescendants()) do
		if usable(descendant, instance) then
			local currentDescendant = descendant
			for _ = 1, 4 do
				if not currentDescendant or currentDescendant == instance then
					break
				end
				if nameSet3[currentDescendant.Name] or currentDescendant.Name:lower():find("close") then
					if not flag then
						sel(descendant)
					end
					return "Back"
				end
				currentDescendant = currentDescendant.Parent
			end
		end
	end
	return nil
end

local function onto(gui)
	if not gui then return end
	local foundDescendant
	local zIndex = -math.huge
	for _, descendant in ipairs(gui:GetDescendants()) do
		if usable(descendant, gui) and not isClose(descendant) then
			local currentDescendant = descendant
			for _ = 1, 3 do
				if not currentDescendant or currentDescendant == gui then
					break
				end
				if
					nameSet3[currentDescendant.Name]
					or currentDescendant.Name == "No"
					or currentDescendant.Name == "Keep"
				then
					if not (zIndex < descendant.ZIndex) then
						break
					end
					foundDescendant = descendant
					zIndex = descendant.ZIndex
					break
				end

				currentDescendant = currentDescendant.Parent
			end
		end
	end
	if foundDescendant then
		sel(foundDescendant)
	end
end
local function force(p)
	if v2 ~= p then return end
	if typeof(p.key) == "Instance" then
		PadKit.Pass(p.key)
	else
		MenuMotion.Force(p.key)
	end
	UIFeedback.Play("Close")
end
local lastTime2 = 0
local function back()
	local thisValue = v2
	local selectedObject = GuiService.SelectedObject
	lastTime2 = os.clock()
	local thisTime = lastTime2
	if thisValue.sub and thisValue.sub.Parent then
		toBack(thisValue.sub)
	elseif typeof(thisValue.key) == "Instance" then
		toBack(thisValue.key)
	elseif not MenuMotion.Back(thisValue.key) then
		onto(thisValue.spec.gui)
	end
	task.delay(1.1, function()
		if lastTime2 == thisTime then
			force(thisValue)
		end
	end)
	task.delay(0.6, function()
		if v2 ~= thisValue then return end
		if GuiService.SelectedObject ~= selectedObject then
			thisValue.stuck, thisValue.stuckAt = 0, nil
			return
		end
		thisValue.stuck = (thisValue.stuck or 0) + 1
		thisValue.stuckAt = thisValue.stuckAt or os.clock()
		if thisValue.stuck >= 3 and os.clock() - thisValue.stuckAt > 4 then
			thisValue.stuck, thisValue.stuckAt = 0, nil
			force(thisValue)
		end
	end)
end
UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == KeyCode.ButtonB then lastTime2 = 0 end
end)

local v3
local function follow()
	if not PadKit.On() then
		leave()
	else
		local gui = inFront() or PadKit.Own() or MenuMotion.AnyOpen()
		if gui then
			local isInstance = typeof(gui) == "Instance"
			if not v2 or v2.kind ~= "menu" or v2.key ~= gui then
				if isInstance and v2 and v2.kind == "menu" and typeof(v2.key) == "string" then
					lasts[v2.key] = v2.last
				end
				local from
				if v2 and v2.kind == "hud" then
					from = instance or GuiService.SelectedObject
				elseif v2 and v2.kind == "menu" then
					from = v2.from
				end
				leave()
				local spec = if isInstance then { gui = gui } else MenuMotion.Spec(gui)
				if not spec then return end
				v2 = { kind = "menu", key = gui, spec = spec, from = from, root = nil, t = os.clock() }
				freeze(true)
				if not isInstance then
					v2.back = lasts[gui]
					lasts[gui] = nil
				end
			end
			local v4 = v2
			if (if isInstance then os.clock() - v4.t else MenuMotion.OpenFor(gui)) < 0.42 then
				return
			end
			if not v4.root or not v4.root.Parent then
				v4.root = windowOf(v4.spec)
				if not v4.root then return end
				lock(v4.root)
				clean(v4.spec.gui or v4.root)
				v4.cleaned = os.clock()
				if v4.watch then v4.watch:Disconnect() end
				v4.watch = (v4.spec.gui or v4.root).DescendantAdded:Connect(function(guiObject)
					if guiObject:IsA("GuiButton") or guiObject:IsA("ScrollingFrame") then
						v4.dirty = true
					end
				end)
			end
			local specGui = v4.spec.gui or v4.root
			if v4.dirty and os.clock() - v4.cleaned > 0.4 then
				v4.dirty, v4.cleaned = false, os.clock()
				clean(specGui)
			end

			if
				v4.sub
				and (not v4.sub:IsDescendantOf(PlayerGui) or not shownIn(v4.sub, specGui) or not pick(v4.sub))
			then
				if v4.sub.Parent then v4.sub.SelectionGroup = false end
				v4.sub = nil
				v = {}
				v4.back = v4.before
				if v4.before and v4.before.Parent and usable(v4.before, specGui) then
					sel(v4.before)
				end
			end
			local sub = v4.sub or specGui
			local selectedObject = GuiService.SelectedObject
			if not selectedObject or not selectedObject:IsDescendantOf(sub) or not shownIn(selectedObject, sub) then
				local back2 = v4.back
				v4.back = nil
				sel(if back2 and back2.Parent and back2:IsDescendantOf(sub) and usable(back2, specGui) then back2 else (if v4.sub then nil else pick(v4.root, if v4.last then position else nil)) or pick(sub))
				selectedObject = GuiService.SelectedObject
			end
			if selectedObject and selectedObject:IsDescendantOf(specGui) then
				if not v4.sub then
					local instance2 = isInstance(specGui, v4.root, selectedObject)
					if instance2 then
						v4.sub = instance2
						v4.before = nil
						lock(instance2)
						clean(instance2)
					end
				end
				local sub2 = layer(specGui, v4.sub or v4.root, selectedObject)
				if
					sub2
					and sub2 ~= v4.sub
					and not (v4.sub and (sub2:IsDescendantOf(v4.sub) or v4.sub:IsDescendantOf(sub2)))
				then
					if not v4.sub then v4.before = selectedObject end
					v4.sub = sub2
					lock(sub2)
					clean(sub2)
					sel(pick(sub2))
				end
			end
			return
		end
		if v2 and v2.kind == "menu" then
			local from = v2.from
			leave()
			if from and from:IsDescendantOf(PlayerGui) then instance = from end
			return
		end
		if v2 and v2.kind == "hud" then
			local selectedObject = GuiService.SelectedObject
			if busy() or not selectedObject then
				leave()
			else
				local layerCollector = selectedObject:FindFirstAncestorWhichIsA("LayerCollector")
				if
					not v2.fight and eggButton("Leave")
					or not layerCollector
					or not layerCollector.Enabled
					or not shownIn(selectedObject, layerCollector)
				then
					leave()
				elseif layerCollector and nameSet[layerCollector.Name] then
					sel(if instance and not instance:IsDescendantOf(layerCollector) then instance else hudPick())
				else
					instance = selectedObject
				end
			end

			return
		end

		for root in pairs(PadKit.Autos) do
			local layerCollector = root:FindFirstAncestorWhichIsA("LayerCollector")
			if layerCollector and layerCollector.Enabled and shownIn(root, layerCollector) then
				if not v2 or v2.root ~= root then
					leave()
					root.Selectable = true
					root.SelectionImageObject = selectionImageObject2
					v2 = { kind = "auto", root = root }
				end
				if GuiService.SelectedObject ~= root then
					sel(root)
				end

				return
			end
		end
		if v2 then leave() end

		local selectedObject = GuiService.SelectedObject
		if selectedObject and not UserInputService:GetFocusedTextBox() then
			v3 = v3 or os.clock()
			if os.clock() - v3 > 0.3 then
				v3 = nil
				sel(nil)
			end
		else
			v3 = nil
		end
	end
end

local currentFoundWorld
local function findSign()
	local foundWorld
	local minDistance = 15
	if PadKit.On() and not busy() and not v2 then
		local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if humanoidRootPart then
			for layerCollector, world in pairs(PadKit.Worlds) do
				if
					layerCollector.Parent
					and (not layerCollector:IsA("LayerCollector") or layerCollector.Enabled)
					and world.face
					and world.face.Parent
					and world.face.LocalTransparencyModifier < 0.9
					and (not world.ready or world.ready())
				then
					local distance = (world.face.Position - humanoidRootPart.Position).Magnitude
					if distance < minDistance then
						foundWorld = world
						minDistance = distance
					end
				end
			end
		end
	end
	currentFoundWorld = foundWorld
end

local object5 = new("ScreenGui", {
	Name = "PadHints",
	ResetOnSpawn = false,
	DisplayOrder = 40,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
	Enabled = false,
}, PlayerGui)
local guiObject = new("Frame", {
	Name = "Bar",
	AnchorPoint = newVector2(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -14),
	Size = UDim2.fromOffset(0, 40),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundTransparency = 1,
}, object5)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, guiObject)
local object6 = new("UIScale", {}, guiObject)
local entriesByLayoutOrder = {}
local function pill(layoutOrder: number)
	local entry = entriesByLayoutOrder[layoutOrder]
	if entry then return entry end
	local object = new("Frame", {
		Name = "Hint",
		LayoutOrder = layoutOrder,
		Size = UDim2.fromOffset(0, 40),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = result,
		BackgroundTransparency = 0.28,
	}, guiObject)
	new("UICorner", { CornerRadius = UDim.new(0, 12) }, object)
	new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 12) }, object)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, object)
	local g = {}
	for i = 1, 2 do
		g[i] = new("ImageLabel", {
			Name = "Glyph" .. i,
			LayoutOrder = i,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(32, 32),
			ScaleType = Enum.ScaleType.Fit,
		}, object)
	end
	local t = UIKit.Label(object, "", 20, {
		Name = "Text",
		LayoutOrder = 3,
		Size = UDim2.fromOffset(0, 40),
		AutomaticSize = Enum.AutomaticSize.X,
	})
	local entry2 = { f = object, g = g, t = t }
	entriesByLayoutOrder[layoutOrder] = entry2
	return entry2
end
local lastText = ""
local function show(list)
	local texts = {}
	for _, item in ipairs(list) do
		table.insert(texts, item[1].Name .. (item[3] and item[3].Name or "") .. item[2])
	end
	local text = table.concat(texts, "|") .. tostring(PadKit.PlayStation())
	object5.Enabled = #list > 0
	if text == lastText then return end
	lastText = text
	for i = 1, math.max(#entriesByLayoutOrder, #list) do
		local texts2 = list[i]
		if texts2 then
			local pill2 = pill(i)
			pill2.f.Visible = true
			pill2.g[1].Image = PadKit.Glyph(texts2[1])
			pill2.g[2].Visible = texts2[3] ~= nil
			if texts2[3] then pill2.g[2].Image = PadKit.Glyph(texts2[3]) end
			pill2.t.Text = texts2[2]
		elseif entriesByLayoutOrder[i] then
			entriesByLayoutOrder[i].f.Visible = false
		end
	end
end
local function has(p: string)
	local success, result = PadKit.Do(p)
	return success and result == true
end
local function hints()
	if not PadKit.On() then
		show({})
	elseif v2 and v2.kind == "menu" and typeof(v2.key) == "Instance" then
		if not v2.root then return end
		local back2 = toBack(v2.key, true)
		show(if back2 then { { KeyCode.ButtonA, "Select" }, { KeyCode.ButtonB, back2 } } else {
			{ KeyCode.ButtonA, "Select" },
		})
	elseif v2 and v2.kind == "menu" then
		show(if v2.tabs then {
			{ KeyCode.ButtonA, "Select" },
			{ KeyCode.ButtonL1, "Tabs", KeyCode.ButtonR1 },
			{ KeyCode.ButtonB, "Close" },
		} else { { KeyCode.ButtonA, "Select" }, { KeyCode.ButtonB, "Close" } })
	elseif v2 and v2.kind == "hud" then
		show({ { KeyCode.ButtonA, "Open" }, { KeyCode.ButtonB, "Back" } })
	elseif attr("ThrowMeterActive") then
		local list = { { KeyCode.ButtonR2, "Throw" }, { KeyCode.ButtonB, "Cancel" } }
		if has("voidReady") then
			table.insert(list, 2, { KeyCode.ButtonL2, "Void Spear" })
		end
		show(list)
	elseif attr("IsThrowing") or attr("InThrowCinematic") or LocalPlayer:GetAttribute("CinematicHold") == true then
		show({})
	elseif attr("IsTraining") then
		show(if has("bubbleReady") then { { KeyCode.ButtonX, "Collect bonus" }, { KeyCode.ButtonB, "Stop" } } else {
			{ KeyCode.ButtonB, "Stop" },
		})
	elseif eggButton("Leave") then
		show({ { KeyCode.ButtonR2, "Hold to strike" }, { KeyCode.DPadUp, "Leave" } })
	elseif has("placing") then
		show({ { KeyCode.ButtonR2, "Place" }, { KeyCode.ButtonB, "Put away" } })
	else
		local list = {}
		if currentFoundWorld then
			table.insert(list, { KeyCode.ButtonX, currentFoundWorld.label })
			if currentFoundWorld.robux and (not currentFoundWorld.robuxShown or currentFoundWorld.robuxShown()) then
				table.insert(list, { KeyCode.DPadDown, "Robux upgrade" })
			end
		end
		table.insert(list, { KeyCode.ButtonL1, "Inventory", KeyCode.ButtonR1 })
		table.insert(list, { KeyCode.DPadUp, "Menu" })
		table.insert(list, { KeyCode.ButtonSelect, "Controls" })
		show(list)
	end
end

local list = {
	{ KeyCode.Thumbstick1, "Walk" }, { KeyCode.Thumbstick2, "Look around, scroll in menus" },
	{ KeyCode.ButtonA, "Jump, select" }, { KeyCode.ButtonB, "Back, stop training, cancel a throw" },
	{ KeyCode.ButtonR2, "Throw at the right moment, place an animal" },
	{ KeyCode.ButtonL2, "Use a Void Spear while aiming" },
	{ KeyCode.ButtonX, "Sign or person next to you, training bonus" },
	{ KeyCode.ButtonY, "Take your spear in the hand" },
	{ KeyCode.ButtonL1, "Previous animal" }, { KeyCode.ButtonR1, "Next animal" },
	{ KeyCode.DPadUp, "Buttons on the screen: shop, animals, index" },
	{ KeyCode.DPadLeft, "Choose an egg (with left and right)" },
}
local gui, object7, object8, flag
local function setControls(controls: boolean)
	if controls then
		if not flag then
			flag = true
			gui = new("ScreenGui", {
				Name = "PadControls",
				ResetOnSpawn = false,
				DisplayOrder = 30,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
				Enabled = false,
			}, PlayerGui)
			new("TextButton", {
				Name = "Dim",
				Text = "",
				AutoButtonColor = false,
				Selectable = false,
				BackgroundColor3 = Color3.new(),
				BackgroundTransparency = 0.5,
				Size = UDim2.new(1, 600, 1, 600),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = newVector2(0.5, 0.5),
			}, gui)
			object8 = new("Frame", {
				Name = "Holder",
				AnchorPoint = newVector2(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(860, 560),
				BackgroundTransparency = 1,
				ZIndex = 2,
			}, gui)
			local object = new("UIScale", { Name = "Fit" }, object8)
			local window = new("Frame", {
				Name = "Window",
				AnchorPoint = newVector2(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = white,
				ZIndex = 2,
			}, object8)
			object7 = new("UIScale", { Name = "Pop" }, window)
			new("UICorner", { CornerRadius = UDim.new(0, 16) }, window)
			new("UIGradient", { Rotation = 90, Color = ColorSequence.new(UIKit.C.Panel[1], UIKit.C.Panel[2]) }, window)
			new("UIStroke", { Thickness = 4, Color = result, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, window)
			local object9 = new("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ClipsDescendants = true,
				ZIndex = 2,
			}, window)
			new("UICorner", { CornerRadius = UDim.new(0, 16) }, object9)
			UIKit.Header(object9, { colors = UIKit.C.Blue, height = 68, title = "CONTROLS", z = 3 })
			UIKit.Close(window, {
				position = UDim2.new(1, -14, 0, 34),
				z = 8,
				px = 48,
				onClick = function() setControls(false) end,
			})
			for i, item in ipairs(list) do
				local remainder = (i - 1) % 2
				local rounded = math.floor((i - 1) / 2)
				local object10 = new("Frame", {
					Name = "Row" .. i,
					Size = UDim2.fromOffset(406, 58),
					Position = UDim2.fromOffset(16 + remainder * 422, rounded * 64 + 84),
					BackgroundColor3 = white,
					ZIndex = 3,
				}, window)
				new("UICorner", { CornerRadius = UDim.new(0, 10) }, object10)
				new(
					"UIGradient",
					{ Rotation = 90, Color = ColorSequence.new(UIKit.C.Row[1], UIKit.C.Row[2]) },
					object10
				)
				local instance = new("ImageLabel", {
					Name = "Glyph",
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(44, 44),
					Position = UDim2.new(0, 8, 0.5, 0),
					AnchorPoint = newVector2(0, 0.5),
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 4,
				}, object10)
				instance:SetAttribute("Key", item[1].Name)
				local label = UIKit.Label(object10, item[2], 18, {
					Size = UDim2.new(1, -66, 1, 0),
					Position = UDim2.fromOffset(60, 0),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextWrapped = true,
					ZIndex = 4,
				})
				label.TextTruncate = Enum.TextTruncate.None
			end
			local function word(): string
				return LocalPlayer:GetAttribute("PadVibration") == false and "VIBRATION: OFF" or "VIBRATION: ON"
			end
			local button
			button = UIKit.Button(window, {
				name = "Vibration",
				size = UDim2.fromOffset(280, 56),
				anchor = newVector2(0.5, 1),
				position = UDim2.new(0.5, 0, 1, -20),
				colors = UIKit.C.Green,
				text = word(),
				textSize = 24,
				z = 5,
				onClick = function()
					local padVibration = LocalPlayer:GetAttribute("PadVibration") == false
					LocalPlayer:SetAttribute("PadVibration", padVibration)
					local setSetting = ReplicatedStorage:FindFirstChild("Remotes")
						and ReplicatedStorage.Remotes:FindFirstChild("SetSetting")
					if setSetting then
						setSetting:FireServer("PadVibration", if padVibration then 1 else 0)
					end
					button.setText(word())
					button.setColors(if padVibration then UIKit.C.Green else UIKit.C.Grey)
					if padVibration then PadKit.Rumble("big") end
				end,
			})
			button.hit:SetAttribute("PadFirst", true)
			if LocalPlayer:GetAttribute("PadVibration") == false then
				button.setColors(UIKit.C.Grey)
			end
			local function size()
				local absoluteSize = gui.AbsoluteSize
				object.Scale = math.clamp(
					math.min(
						absoluteSize.X * 0.94 / 860,
						absoluteSize.Y * MenuMotion.DesktopFrac(absoluteSize.Y, 0.74, 0.96) / 560
					),
					0.45,
					2.2
				)
			end
			gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
			size()
			MenuMotion.Register("PadControls", {
				gui = gui,
				window = window,
				cascade = false,
				close = function() setControls(false) end,
			})
		end
		for _, image in ipairs(gui:GetDescendants()) do
			local key = image:IsA("ImageLabel") and image:GetAttribute("Key")
			if key then image.Image = PadKit.Glyph(KeyCode[key]) end
		end
		MenuMotion.Opened("PadControls")
		gui.Enabled = true
		MenuMotion.PlayOpen(object7)
		UIFeedback.Play("Open")
	elseif flag and gui.Enabled then
		MenuMotion.Closed("PadControls")
		MenuMotion.PlayClose(object7, nil, function() gui.Enabled = false end)
	end
end
PadKit.Action("controls", function() setControls(not (flag and MenuMotion.IsOpen("PadControls"))) end)

local function tabs(x: number)
	local v = v2
	if not v or not v.root then return end
	local buttons = {}
	for _, button in ipairs(v.root:GetDescendants()) do
		if button:IsA("GuiButton") and usable(button, v.root) then
			local root = button
			local found = false
			for _ = 1, 4 do
				if not root or root == v.root then
					break
				end
				if root.Name:lower():find("tab") then
					found = true
					break
				end

				root = root.Parent
			end
			if found then table.insert(buttons, button) end
		end
	end
	if #buttons == 0 then return end
	table.sort(
		buttons,
		function(a, b)
			if math.abs(a.AbsolutePosition.Y - b.AbsolutePosition.Y) > 12 then
				return a.AbsolutePosition.Y < b.AbsolutePosition.Y
			end
			return a.AbsolutePosition.X < b.AbsolutePosition.X
		end
	)
	local index = table.find(buttons, GuiService.SelectedObject) or v.tabAt or (if x > 0 then 0 else 2)
	local clampedIndex = math.clamp(index, 0, #buttons + 1)
	local tabAt = (clampedIndex - 1 + x) % #buttons + 1
	v.tabAt = tabAt
	v.tabs = true
	sel(buttons[tabAt])
end
local lastTime3 = 0
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not PadKit.IsPadInput(input) then return end
	local keyCode = input.KeyCode
	local selectedObject = GuiService.SelectedObject
	if
		v2
		and selectedObject
		and (keyCode == KeyCode.DPadLeft or keyCode == KeyCode.DPadRight)
		and PadKit.Steps[selectedObject]
	then
		PadKit.Steps[selectedObject](if keyCode == KeyCode.DPadRight then 1 else -1)
	elseif v2 and v2.kind == "menu" then
		if keyCode == KeyCode.ButtonB then
			back()
		elseif keyCode == KeyCode.ButtonL1 then
			tabs(-1)
		elseif keyCode == KeyCode.ButtonR1 then
			tabs(1)
		elseif keyCode == KeyCode.ButtonSelect and v2.key == "PadControls" then
			setControls(false)
		end
	elseif v2 and v2.kind == "hud" then
		if keyCode == KeyCode.ButtonB or keyCode == KeyCode.ButtonSelect then
			leave()
			UIFeedback.Play("Close")
		end
	elseif LocalPlayer:GetAttribute("CinematicHold") == true then
		return
	elseif attr("ThrowMeterActive") then
		if keyCode == KeyCode.ButtonB then
			PadKit.Do("cancelThrow")
		elseif keyCode == KeyCode.ButtonL2 then
			PadKit.Do("voidUse")
		end
	elseif attr("IsTraining") and keyCode == KeyCode.ButtonB then
		local trainingStop = ReplicatedStorage:FindFirstChild("Remotes")
			and ReplicatedStorage.Remotes:FindFirstChild("TrainingStop")
		if trainingStop then
			UIFeedback.Play("Click")
			trainingStop:FireServer()
		end
	elseif attr("IsTraining") and keyCode == KeyCode.ButtonX then
		if PadKit.Do("bubble") then PadKit.Rumble("hit") end
	elseif busy() then
		return
	elseif keyCode == KeyCode.ButtonSelect then
		setControls(true)
	elseif gameProcessed then
		return
	elseif keyCode == KeyCode.DPadUp then
		enterHud()
		UIFeedback.Play("Open")
	elseif
		keyCode == KeyCode.ButtonL1
		or keyCode == KeyCode.ButtonR1
		or keyCode == KeyCode.DPadLeft
		or keyCode == KeyCode.DPadRight
	then
		if os.clock() - lastTime3 < 0.16 then return end
		lastTime3 = os.clock()
		has("placing")
		PadKit.Do("hotbar", if keyCode == KeyCode.ButtonR1 or keyCode == KeyCode.DPadRight then 1 else -1)
	elseif keyCode == KeyCode.ButtonR2 then
		PadKit.Do("place")
	elseif keyCode == KeyCode.ButtonB then
		PadKit.Do("putAway")
	elseif keyCode == KeyCode.ButtonX and currentFoundWorld then
		currentFoundWorld.use()
		PadKit.Rumble("tick")
	elseif
		keyCode == KeyCode.DPadDown
		and currentFoundWorld
		and currentFoundWorld.robux
		and (not currentFoundWorld.robuxShown or currentFoundWorld.robuxShown())
	then
		currentFoundWorld.robux()
	end
end)

local y = 0
local lastTime4 = 0
UserInputService.InputChanged:Connect(function(input)
	if input.KeyCode == KeyCode.Thumbstick2 and v2 and v2.kind == "hud" and input.Position.Magnitude > 0.6 then
		leave()
	end
	if input.KeyCode == KeyCode.Thumbstick2 then
		y = if math.abs(input.Position.Y) > 0.18 then input.Position.Y else 0
		return
	end
	if
		input.KeyCode == KeyCode.Thumbstick1
		and v2
		and math.abs(input.Position.X) > 0.6
		and os.clock() - lastTime4 > 0.16
	then
		local selectedObject = GuiService.SelectedObject
		if selectedObject and PadKit.Steps[selectedObject] then
			lastTime4 = os.clock()
			PadKit.Steps[selectedObject](if input.Position.X > 0 then 1 else -1)
		end
	end
end)

if PadKit.TenFoot() then
	local function margin(screenGui)
		if not screenGui:IsA("ScreenGui") or not table.find({
			"MainHUD", "CurrencyHUD", "QuickInventory", "Realm2Seals",
			"LevelHUD", "PadHints", "VoidSpearHud", "GlobalRankHUD",
		}, screenGui.Name) or screenGui:FindFirstChild("TvMargin") then
			return
		end

		new("UIPadding", {
			Name = "TvMargin",
			PaddingLeft = UDim.new(0.03, 0),
			PaddingRight = UDim.new(0.03, 0),
			PaddingTop = UDim.new(0.03, 0),
			PaddingBottom = UDim.new(0.03, 0),
		}, screenGui)
	end
	for _, child in ipairs(PlayerGui:GetChildren()) do
		margin(child)
	end
	PlayerGui.ChildAdded:Connect(margin)
end
local function barFit()
	local screen2 = screen()
	object6.Scale = math.clamp(screen2.Y / 900, 0.7, 1.5) * (PadKit.TenFoot() and 1.2 or 1)

	local quickInventory = PlayerGui:FindFirstChild("QuickInventory")
	local value = if attr("IsTraining") then screen2.Y * 0.135 else 14
	local voidSpearHud = PlayerGui:FindFirstChild("VoidSpearHud", true)
	if
		voidSpearHud
		and voidSpearHud:IsA("GuiObject")
		and voidSpearHud.AbsoluteSize.Y > 16
		and shownIn(voidSpearHud, PlayerGui)
	then
		value = math.max(
			value,
			object5.AbsolutePosition.Y + object5.AbsoluteSize.Y - voidSpearHud.AbsolutePosition.Y + 12
		)
	end
	if
		quickInventory
		and quickInventory:IsA("ScreenGui")
		and quickInventory.Enabled
		and quickInventory:GetAttribute("Away") ~= true
	then
		for _, guiObject2 in ipairs(quickInventory:GetChildren()) do
			if
				guiObject2:IsA("GuiObject")
				and guiObject2.Visible
				and guiObject2.AbsoluteSize.Y > 20
				and guiObject2.AbsoluteSize.Y < screen2.Y * 0.4
			then
				value = math.max(
					value,
					object5.AbsolutePosition.Y + object5.AbsoluteSize.Y - guiObject2.AbsolutePosition.Y + 10
				)
			end
		end
	end
	local isInstance = v2 and v2.kind == "menu" and typeof(v2.key) == "Instance"
	object5.DisplayOrder = if isInstance then 90 else 40
	if isInstance then
		guiObject.AnchorPoint = newVector2(1, 1)
		guiObject.Position = UDim2.new(1, -18, 1, -14)
		return
	end
	if v2 and v2.kind == "menu" then
		guiObject.AnchorPoint = newVector2(1, 0)
		guiObject.Position = UDim2.new(1, -18, 0, 12)
		return
	end
	guiObject.AnchorPoint = newVector2(0.5, 1)
	guiObject.Position = UDim2.new(0.5, 0, 1, -math.clamp(value, 14, screen2.Y * 0.4))
end
local elapsed = 0
local elapsed2 = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if v2 and v2.kind ~= "auto" then
		elapsed2 += dt
		object.Transparency = math.sin(elapsed2 * 5) * 0.12 + 0.12
		if y ~= 0 then
			local scrollingFrame = GuiService.SelectedObject
			while
				scrollingFrame
				and not (
					scrollingFrame:IsA("ScrollingFrame")
					and scrollingFrame.AbsoluteCanvasSize.Y > scrollingFrame.AbsoluteWindowSize.Y + 4
				)
			do
				scrollingFrame = scrollingFrame.Parent
			end
			if not scrollingFrame and v2.root then
				if not v2.long or not v2.long.Parent then
					local v = 0
					for _, scrollingFrame2 in ipairs(v2.root:GetDescendants()) do
						if
							scrollingFrame2:IsA("ScrollingFrame")
							and shownIn(scrollingFrame2, v2.root)
							and scrollingFrame2.AbsoluteCanvasSize.Y > scrollingFrame2.AbsoluteWindowSize.Y + 4
							and v < scrollingFrame2.AbsoluteSize.X * scrollingFrame2.AbsoluteSize.Y
						then
							v = scrollingFrame2.AbsoluteSize.X * scrollingFrame2.AbsoluteSize.Y
							v2.long = scrollingFrame2
						end
					end
				end
				scrollingFrame = v2.long
			end
			if scrollingFrame and scrollingFrame:IsA("ScrollingFrame") then
				scrollingFrame.CanvasPosition -= Vector2.new(0, y * 1100 * dt)
			end
		end
	end
	if elapsed < 0.1 then return end
	elapsed = 0
	if not PadKit.On() and not v2 then
		if object5.Enabled then show({}) end
		return
	end
	findSign()
	follow()
	barFit()
	hints()
end)
PadKit.Changed:Connect(function(flag)
	if not flag then
		leave()
		show({})
	end
end)
if script:GetAttribute("Test") then
	function _G.PadCtx()
		return v2
	end
end