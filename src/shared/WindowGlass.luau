local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local WindowGlass = {}
WindowGlass.BODY, WindowGlass.WELL, WindowGlass.SHADOW = 0.22, 0.5, 0.86
local object = setmetatable({}, { __mode = "k" })

local function plain(instance): boolean
	local uiGradient = instance:FindFirstChildOfClass("UIGradient")
	if not uiGradient then return true end
	for _, keypoint in ipairs(uiGradient.Transparency.Keypoints) do
		if keypoint.Value > 0.02 then return false end
	end
	return true
end
local function luma(color: Color3)
	return color.R * 0.3 + color.G * 0.59 + color.B * 0.11
end

function WindowGlass.Apply(instance)
	if
		not instance
		or not instance:IsA("GuiObject") and not instance:IsA("ScreenGui")
		or instance:GetAttribute("Solid") == true
	then
		return
	end
	if os.clock() - (object[instance] or -9) < 0.4 then return end
	object[instance] = os.clock()
	task.spawn(function()
		local list = {}
		local maxValue = 0
		for _ = 1, 30 do
			RunService.Heartbeat:Wait()
			table.clear(list)
			maxValue = 0
			local currentCamera = workspace.CurrentCamera
			local v =
				if currentCamera then currentCamera.ViewportSize.X * currentCamera.ViewportSize.Y * 0.95 else math.huge
			local function walk(instance, depth: number)
				if not instance:IsA("GuiObject") or not instance.Visible then return end
				local product = instance.AbsoluteSize.X * instance.AbsoluteSize.Y
				if product > 0 and product < v and (instance:IsA("Frame") or instance:IsA("CanvasGroup")) then
					table.insert(list, { o = instance, a = product })
					if
						instance.BackgroundTransparency < 0.5
						and plain(instance)
						and not instance.Name:find("Shadow")
					then
						maxValue = math.max(maxValue, product)
					end
				end
				if depth < 6 and not instance:IsA("ScrollingFrame") then
					for _, child in ipairs(instance:GetChildren()) do
						walk(child, depth + 1)
					end
				end
			end
			if instance:IsA("ScreenGui") then
				for _, child in ipairs(instance:GetChildren()) do
					walk(child, 0)
				end
			else
				walk(instance, 0)
			end
			if maxValue > 0 then
				break
			end
		end
		if maxValue <= 0 then return end
		local performanceMode = Players.LocalPlayer:GetAttribute("PerformanceMode") == true

		local foundO
		for _, item in ipairs(list) do
			local o = item.o
			if
				item.a >= maxValue * 0.9
				and o.BackgroundTransparency < 0.3
				and plain(o)
				and not o.Name:find("Shadow")
				and o:GetAttribute("Solid") ~= true
			then
				foundO = o
			end
		end
		local flag = false
		for _, item in ipairs(list) do
			local o = item.o
			local backgroundTransparency = o.BackgroundTransparency
			if o:GetAttribute("Solid") == true or backgroundTransparency >= 1 then
				continue
			end
			if o.Name:find("Shadow") then
				if item.a > maxValue * 0.85 and backgroundTransparency < WindowGlass.SHADOW then
					o.BackgroundTransparency = WindowGlass.SHADOW
				end
			elseif o == foundO then
				flag = true
				o.BackgroundTransparency = math.max(
					backgroundTransparency,
					if performanceMode then 0.08 else WindowGlass.BODY
				)
			elseif plain(o) then
				if item.a >= maxValue * 0.9 and backgroundTransparency < 0.3 and not flag then
					o.BackgroundTransparency = 1
				elseif
					item.a >= maxValue * 0.28
					and item.a < maxValue * 0.9
					and luma(o.BackgroundColor3) < 0.24
					and backgroundTransparency < WindowGlass.WELL
				then
					if performanceMode then
						o.BackgroundTransparency = math.max(backgroundTransparency, 0.25)
					else
						o.BackgroundTransparency = WindowGlass.WELL
					end
				end
			end
		end
	end)
end
return WindowGlass