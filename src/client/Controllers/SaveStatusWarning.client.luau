local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local NoticeBanner = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("NoticeBanner"))

local lastTime = -math.huge

local function problem(): string?
	if LocalPlayer:GetAttribute("DataLoaded") ~= true then return nil end
	if LocalPlayer:GetAttribute("DataSaving") == "off" then
		return "Your progress is NOT being saved this session. Please rejoin."
	end
	if LocalPlayer:GetAttribute("SaveWarning") == true then
		return "Saving is failing right now (Roblox data issue). Still retrying - recent progress may not be kept yet."
	end
	return nil
end

local function check(flag: boolean?)
	local problem2 = problem()
	if not problem2 then return end
	if not flag and os.clock() - lastTime < 60 then return end
	lastTime = os.clock()
	pcall(NoticeBanner.Show, "SAVING UNAVAILABLE", problem2, "warn", 8)
end

for _, attributeName in ipairs({ "DataLoaded", "DataSaving", "SaveWarning" }) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(function()
		check(true)
	end)
end
task.spawn(function()
	while true do
		task.wait(60)
		check(false)
	end
end)
check(true)