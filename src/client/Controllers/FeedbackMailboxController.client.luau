local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local success, result = pcall(function() return require(Shared:WaitForChild("NoticeBanner")) end)
pcall(function() return require(Shared:WaitForChild("UIFeedback")) end)

local debounce = false
local lastTime = -1_000_000_000

local function notice(p: string)
	if success and result and result.Show then
		pcall(result.Show, "FEEDBACK", p, "warn", 3)
	end
end

local function openFeedback()
	if debounce or os.clock() - lastTime < 0.4 then return end
	if LocalPlayer:GetAttribute("IsThrowing") == true then return end
	debounce = true
	lastTime = os.clock()
	local feedbackController = script.Parent:FindFirstChild("FeedbackController")
	local feedbackApi = feedbackController and feedbackController:FindFirstChild("FeedbackApi")
	local success = feedbackApi ~= nil and pcall(function() return feedbackApi:Invoke("Open") end)
	debounce = false
	if not success then
		notice("Feedback is still loading. Try again in a moment!")
	end
end

local function reducedMotion()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end

local set = {}
local currentInstance
local function hook(instance)
	if set[instance] then return end
	set[instance] = true
	currentInstance = instance
	local feedbackPrompt = instance:FindFirstChild("FeedbackPrompt", true)
	if feedbackPrompt and feedbackPrompt:IsA("ProximityPrompt") then
		feedbackPrompt.Triggered:Connect(function(player)
			if player == LocalPlayer then task.spawn(openFeedback) end
		end)
	end
	instance.AncestryChanged:Connect(function()
		if not instance:IsDescendantOf(workspace) then
			set[instance] = nil
			if currentInstance == instance then currentInstance = nil end
		end
	end)
end
local function find(): Instance?
	local map = workspace:FindFirstChild("Map")
	local lobby = map and map:FindFirstChild("Lobby")
	local feedbackMailbox = lobby and lobby:FindFirstChild("FeedbackMailbox")
	return if feedbackMailbox and feedbackMailbox:IsA("Model") then feedbackMailbox else nil
end
task.spawn(function()
	while true do
		local instance = find()
		if instance and not set[instance] and instance:FindFirstChild("FeedbackPrompt", true) then
			hook(instance)
		end
		task.wait(1)
	end
end)

local cframesByEnvelope = {}
local startTime = os.clock()
RunService.RenderStepped:Connect(function()
	local currentInstance2 = currentInstance
	if not currentInstance2 or not currentInstance2.Parent then return end
	local envelope = currentInstance2:FindFirstChild("Envelope")
	local feedbackLabel = currentInstance2:FindFirstChild("FeedbackLabel", true)
	local currentCamera = workspace.CurrentCamera
	local primaryPart = currentInstance2.PrimaryPart
	if not currentCamera or not primaryPart then return end
	if (currentCamera.CFrame.Position - primaryPart.Position).Magnitude > 90 then return end
	local elapsed = os.clock() - startTime
	local reducedMotion2 = reducedMotion()
	if envelope and envelope:IsA("BasePart") then
		local cframe = cframesByEnvelope[envelope]
		if not cframe then
			cframe = envelope.CFrame
			cframesByEnvelope[envelope] = cframe
		end
		if reducedMotion2 then
			envelope.CFrame = cframe
		else
			local v = elapsed % 2.6 / 2.6
			local y = math.max(0, math.sin(v * math.pi * 2)) ^ 2 * 0.22
			envelope.CFrame = cframe * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.rad(math.sin(elapsed * 1.7) * 3))
		end
	end
	if feedbackLabel and feedbackLabel:IsA("BillboardGui") then
		feedbackLabel.StudsOffset = Vector3.new(0, if reducedMotion2 then 0 else math.sin(elapsed * 1.6) * 0.12, 0)
	end
end)