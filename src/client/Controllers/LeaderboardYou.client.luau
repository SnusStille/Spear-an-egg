local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local NumberFormat = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("NumberFormat"))

local LocalPlayer = Players.LocalPlayer

local byName = {
	TopSupporters = { { key = "Support", gui = "BoardGui", banner = "BannerGui" } },
	TopMoney = { { key = "Money", gui = "BoardGui", banner = "BannerGui" } },
	TopEssence = { { key = "Essence", gui = "BoardGui", banner = "BannerGui" } },
	MostCaught = { { key = "Caught", gui = "BoardGui", banner = "BannerGui" } },
	TimePlayed = { { key = "Time", gui = "BoardGui", banner = "BannerGui" } },
	LuckiestCatch = { { key = "Luck", gui = "BoardGui", banner = "BannerGui" } },
}

local function rankText(key: string)
	local attribute = LocalPlayer:GetAttribute("LB_" .. key .. "Rank")
	if type(attribute) ~= "number" then return "--" end
	local flag = LocalPlayer:GetAttribute("LB_" .. key .. "Exact") ~= false
	local v = if attribute < 1000 then tostring(attribute) else NumberFormat.Abbreviate(attribute)
	return (flag and "#" or "~#") .. v
end

local function guiOf(child, childName: string, childName2: string): Instance?
	local child2 = child:FindFirstChild(childName)
	return child2 and child2:FindFirstChild(childName2)
end

local function fill(child)
	for _, v in ipairs(byName[child.Name] or {}) do
		local key = v.key
		local instance = guiOf(child, "Screen", v.gui)
		local panel = instance and instance:FindFirstChild("Panel")
		local you = panel and panel:FindFirstChild("You")
		if you then
			local isNumber = type(LocalPlayer:GetAttribute("LB_" .. key .. "Rank")) == "number"
			you.Rank.Text = rankText(key)
			you.PlayerName.Text = LocalPlayer.DisplayName
			you.PlayerName.Position = UDim2.fromOffset(120, 3)
			you.Sub.Visible = true
			you.Sub.Text = isNumber and "Your rank" or "Not ranked yet"
			you.Sub.TextColor3 = Color3.fromRGB(255, 236, 120)
			you.Avatar.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", LocalPlayer.UserId)
			local attribute = LocalPlayer:GetAttribute("LB_" .. key .. "Value")
			you.Value.Text = if type(attribute) == "string" then attribute else ""
			you.ValueIcon.Visible = type(attribute) == "string"
		end
	end
end

local function folder(): Instance?
	local map = workspace:FindFirstChild("Map")
	local lobby = map and map:FindFirstChild("Lobby")
	return lobby and lobby:FindFirstChild("Leaderboards")
end

local function fillAll()
	local instance = folder()
	if not instance then return end
	for _, child in ipairs(instance:GetChildren()) do
		fill(child)
	end
end

LocalPlayer.AttributeChanged:Connect(function(attribute)
	if attribute:sub(1, 3) == "LB_" then fillAll() end
end)

task.spawn(function()
	local lobby = workspace:WaitForChild("Map"):WaitForChild("Lobby")
	lobby.DescendantAdded:Connect(function(frame)
		if frame.Name == "You" and frame:IsA("Frame") then task.defer(fillAll) end
	end)
end)
fillAll()
task.delay(5, fillAll)

local byChild = {}
local udim = UDim2.new()
local function turn(child, now: number)
	local list = byName[child.Name]
	if not list or #list < 2 then return end
	local instance = guiOf(child, "Screen", list[1].gui)
	local instance2 = guiOf(child, "Screen", list[2].gui)
	if not (instance and instance2 and instance:FindFirstChild("Panel") and instance2:FindFirstChild("Panel")) then
		return
	end
	local v = math.floor(now / 12) % 2 + 1
	local entry = byChild[child]
	if entry == v then return end
	byChild[child] = v
	local instance3 = if v == 1 then instance else instance2
	local instance4 = if v == 1 then instance2 else instance
	for i, item in ipairs(list) do
		local banner = guiOf(child, "Banner", item.banner)
		if banner then banner.Enabled = i == v end
	end
	local currentCamera = workspace.CurrentCamera
	local screen = child:FindFirstChild("Screen")
	if
		entry == nil
		or not currentCamera
		or (currentCamera.CFrame.Position - screen.Position).Magnitude > 160
		or game:GetService("GuiService").ReducedMotionEnabled
	then
		instance3.Panel.Position, instance4.Panel.Position = udim, udim
		instance3.Enabled, instance4.Enabled = true, false
		return
	end
	local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	instance3.Panel.Position = UDim2.fromScale(1, 0)
	instance3.Enabled = true
	TweenService:Create(instance3.Panel, tweenInfo, { Position = udim }):Play()
	TweenService:Create(instance4.Panel, tweenInfo, { Position = UDim2.fromScale(-1, 0) }):Play()
	task.delay(0.55, function()
		if byChild[child] == v and instance4.Parent then
			instance4.Enabled = false
			instance4.Panel.Position = udim
		end
	end)
end

while true do
	local leaderboardCycle = game:GetService("ReplicatedStorage"):GetAttribute("LeaderboardCycle")
	local leaderboardCycle2
	if type(leaderboardCycle) == "number" and leaderboardCycle > 0 then
		leaderboardCycle2 = leaderboardCycle
	else
		leaderboardCycle2 = 60
	end
	local now = workspace:GetServerTimeNow()
	local nextAt = game:GetService("ReplicatedStorage"):GetAttribute("LeaderboardNextUpdate")
	local timeLeft = math.max(0, math.ceil((nextAt or now + leaderboardCycle2) - now))
	local v
	if leaderboardCycle2 % 60 == 0 then
		v = leaderboardCycle2 == 60 and "minute" or leaderboardCycle2 // 60 .. " minutes"
	else
		v = leaderboardCycle2 .. " seconds"
	end
	local text = string.format("This server  •  Every %s  •  %d:%02d", v, timeLeft // 60, timeLeft % 60)
	local instance = folder()

	if instance then
		for _, child in ipairs(instance:GetChildren()) do
			for _, v2 in ipairs(byName[child.Name] or {
				{
					key = "",
					gui = "BoardGui",
					banner = "BannerGui",
				},
			}) do
				local instance2 = guiOf(child, "Screen", v2.gui)
				local panel = instance2 and instance2:FindFirstChild("Panel")
				local footer = panel and panel:FindFirstChild("Footer")
				if footer and footer:IsA("TextLabel") then footer.Text = text end
			end
			turn(child, now)
		end
	end
	task.wait(1 - now % 1 + 0.02)
end