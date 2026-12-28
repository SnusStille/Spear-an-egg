local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local NoticeBanner = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("NoticeBanner"))
local ComingSoon = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ComingSoon", 60)
if not ComingSoon then return end

local done = false
ComingSoon.OnClientEvent:Connect(function(kind)
	if kind ~= "Show" or done then return end
	done = true
	repeat
		task.wait(0.5)
	until LocalPlayer:GetAttribute("IsThrowing") ~= true
	task.wait(2)
	while LocalPlayer:GetAttribute("IsThrowing") == true do
		task.wait(0.5)
	end
	pcall(NoticeBanner.Show, "MORE WORLDS COMING SOON!", "You've reached the edge of the map... for now!", "ok", 5)
	ComingSoon:FireServer("Seen")
end)