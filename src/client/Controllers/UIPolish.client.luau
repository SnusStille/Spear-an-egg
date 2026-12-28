local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIFeedback = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UIFeedback"))

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local nameSet = { Freecam = true }

local function isCatcher(button): boolean
	local size = button.Size
	if
		size.X.Scale >= 0.95
		and size.Y.Scale >= 0.95
		and button.BackgroundTransparency > 0.2
		and (not button:IsA("TextButton") or button.Text == "")
	then
		return true
	end
	return button.Name == "Dim" or button.Name == "Inspect"
end

local function consider(button)
	if not button:IsA("GuiButton") then return end
	local screenGui = button:FindFirstAncestorWhichIsA("ScreenGui")
	if screenGui and nameSet[screenGui.Name] then return end

	task.defer(function()
		if button.Parent and not isCatcher(button) then
			UIFeedback.Bind(button)
		end
	end)
end

for _, descendant in ipairs(PlayerGui:GetDescendants()) do
	consider(descendant)
end
PlayerGui.DescendantAdded:Connect(consider)