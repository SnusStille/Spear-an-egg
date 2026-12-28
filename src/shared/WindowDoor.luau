local RunService = game:GetService("RunService")
local WindowDoor = { Built = {} }
local set = {
	Close = true,
	ForceClose = true,
	State = true,
	Locate = true,
	CardText = true,
	FormatOdds = true,
	BaseChance = true,
	Fit = true,
	CloseInspect = true,
}

local lastTime = 0

local function pill()
	local playerGui = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
	local windowLoading = Instance.new("ScreenGui")
	windowLoading.Name, windowLoading.ResetOnSpawn, windowLoading.IgnoreGuiInset, windowLoading.DisplayOrder = "WindowLoading", false, true, 60
	local textLabel = Instance.new("TextLabel")
	textLabel.AnchorPoint, textLabel.Position, textLabel.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(190, 52)
	textLabel.BackgroundColor3, textLabel.BackgroundTransparency, textLabel.BorderSizePixel = Color3.fromRGB(28, 26, 38), 0.12, 0
	textLabel.Font, textLabel.Text, textLabel.TextSize, textLabel.TextColor3 = Enum.Font.FredokaOne, "Loading...", 26, Color3.new(1, 1, 1)
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 14)
	uiCorner.Parent = textLabel
	local uiStroke = Instance.new("UIStroke")
	local color = Color3.fromRGB(18, 18, 22)
	local border = Enum.ApplyStrokeMode.Border
	uiStroke.Color = color
	uiStroke.Thickness = 3
	uiStroke.ApplyStrokeMode = border
	uiStroke.Parent = textLabel
	textLabel.Parent = windowLoading
	windowLoading.Parent = playerGui
	return function() windowLoading:Destroy() end
end
function WindowDoor.Wait(parent, name: string, callback)
	local done = false
	local bindableFunction = Instance.new("BindableFunction")
	bindableFunction.Name = name
	bindableFunction:SetAttribute("StandIn", true)
	local function real()
		for _, bindableFunction2 in ipairs(parent:GetChildren()) do
			if
				bindableFunction2 ~= bindableFunction
				and bindableFunction2.Name == name
				and bindableFunction2:IsA("BindableFunction")
			then
				return bindableFunction2
			end
		end
		return nil
	end
	function bindableFunction.OnInvoke(key: string, ...)
		local result = real()
		if not result then
			if set[key] then return nil end
			if done and key == "Toggle" then return nil end
			done = true
			local startTime = os.clock()
			local fn
			repeat
				RunService.Heartbeat:Wait()
				if not fn and os.clock() - startTime > 0.6 then fn = pill() end
				result = real()
			until result or os.clock() - startTime > 20
			if fn then fn() end
			if not result then return nil end
			RunService.Heartbeat:Wait()
		end
		return result:Invoke(key, ...)
	end
	bindableFunction.Parent = parent
	while not done do
		task.wait(0.15)
		if callback and not done then
			local success, result = pcall(callback)
			if success and result then done = true end
		end
	end
	lastTime = os.clock()
	WindowDoor.Built[name] = lastTime
end
function WindowDoor.Breathe()
	if os.clock() - lastTime > 0.03 then
		RunService.Heartbeat:Wait()
		lastTime = os.clock()
	end
end
return WindowDoor