local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local DevBuild = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DevBuild"))
if not DevBuild.IsDev() then return end
local LocalPlayer = Players.LocalPlayer
local devBuildBadge = Instance.new("ScreenGui")
devBuildBadge.Name = "DevBuildBadge"
devBuildBadge.ResetOnSpawn = false
devBuildBadge.DisplayOrder = 1000
devBuildBadge.IgnoreGuiInset = false
local textLabel = Instance.new("TextLabel")
textLabel.AnchorPoint = Vector2.new(0.5, 1)
textLabel.Position = UDim2.new(0.5, 0, 1, -4)
textLabel.Size = UDim2.fromOffset(240, 18)
textLabel.BackgroundColor3 = Color3.fromRGB(200, 40, 60)
textLabel.BackgroundTransparency = 0.25
textLabel.TextColor3 = Color3.new(1, 1, 1)
textLabel.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
textLabel.TextSize = 12
textLabel.Text = "DEV BUILD · private · /devhelp"
local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 6)
uiCorner.Parent = textLabel
textLabel.Parent = devBuildBadge
local textLabelClone = textLabel:Clone()
textLabelClone.Size = UDim2.fromOffset(420, 22)
textLabelClone.Position = UDim2.new(0.5, 0, 1, -26)
textLabelClone.Visible = false
textLabelClone.Parent = devBuildBadge
devBuildBadge.Parent = LocalPlayer:WaitForChild("PlayerGui")
local count = 0
LocalPlayer:GetAttributeChangedSignal("DevNotice"):Connect(function()
	local text = tostring(LocalPlayer:GetAttribute("DevNotice") or ""):gsub("%s*%[[%d%.]+%]$", "")
	count += 1
	local thisCount = count
	textLabelClone.Text = text
	textLabelClone.Visible = true
	task.delay(5, function()
		if count == thisCount then textLabelClone.Visible = false end
	end)
end)