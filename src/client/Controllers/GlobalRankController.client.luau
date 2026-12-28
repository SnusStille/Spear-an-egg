local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

local globalRankHUD = Instance.new("ScreenGui")
globalRankHUD.Name = "GlobalRankHUD"
globalRankHUD.ResetOnSpawn = false
globalRankHUD.IgnoreGuiInset = true
globalRankHUD.DisplayOrder = 6
globalRankHUD.Parent = LocalPlayer:WaitForChild("PlayerGui")

local rank = Instance.new("TextLabel")
rank.Name = "Rank"
rank.AnchorPoint = Vector2.new(0.5, 0)
rank.BackgroundTransparency = 1
rank.AutomaticSize = Enum.AutomaticSize.X
rank.Size = UDim2.fromOffset(0, 30)
rank.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium)
rank.RichText = true
rank.TextColor3 = Color3.new(1, 1, 1)
rank.TextSize = 22
rank.Text = ""
rank.Visible = false
rank.Parent = globalRankHUD
local uiStroke = Instance.new("UIStroke")
uiStroke.Thickness = 1.6
uiStroke.Color = Color3.fromRGB(18, 18, 26)
uiStroke.LineJoinMode = Enum.LineJoinMode.Round
uiStroke.Parent = rank
local uiScale = Instance.new("UIScale")
uiScale.Parent = rank

local function layout()
	local viewportSize = Workspace.CurrentCamera.ViewportSize

	rank.TextSize = math.floor(math.clamp(viewportSize.Y * 0.036, 18, 27))
	uiStroke.Thickness = if rank.TextSize >= 24 then 2.2 else 1.8
	rank.Size = UDim2.fromOffset(0, rank.TextSize + 4)

	local xOffset = viewportSize.X / 2
	local halfX = rank.AbsoluteSize.X / 2
	local settingsTopbar = LocalPlayer.PlayerGui:FindFirstChild("SettingsTopbar")
	local bar = settingsTopbar and settingsTopbar:FindFirstChild("Bar")
	if bar and bar:IsA("GuiObject") and halfX > 0 then
		local x = bar.AbsolutePosition.X
		local x2 = bar.AbsolutePosition.X + bar.AbsoluteSize.X
		if xOffset - halfX < x2 + 8 and xOffset + halfX > x - 8 then
			xOffset = math.min(x2 + 10 + halfX, viewportSize.X - halfX - 8)
		end
	end
	rank.Position = UDim2.new(0, xOffset, 0, 2)

	local popupBaseY = 2 + rank.TextSize + 4 + 14
	globalRankHUD:SetAttribute("PopupBaseY", popupBaseY)
	globalRankHUD:SetAttribute(
		"PopupY",
		popupBaseY + math.max(0, tonumber(globalRankHUD:GetAttribute("TutorialReserve")) or 0)
	)
end
layout()
globalRankHUD:GetAttributeChangedSignal("TutorialReserve"):Connect(layout)
rank:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
task.spawn(function()
	local settingsTopbar = LocalPlayer.PlayerGui:WaitForChild("SettingsTopbar", 30)
	local bar = settingsTopbar and settingsTopbar:WaitForChild("Bar", 10)
	if bar and bar:IsA("GuiObject") then
		bar:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
		bar:GetPropertyChangedSignal("AbsolutePosition"):Connect(layout)
	end
	layout()
end)
Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(layout)
GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(layout)

local function commas(x: number): string
	local text = tostring(math.floor(x))
	local text2 = text:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (text2:gsub("^,", ""))
end

local function rounded(x: number): number
	if x < 1000 then return math.floor(x) end
	local v = 10 ^ (math.floor(math.log10(x)) - 2)
	return math.floor(x / v + 0.5) * v
end

local v
local currentGlobalRankExact = true
local text = "#FFD23C"
local numberValue = Instance.new("NumberValue")

local function render(p: number?, flag: boolean)
	local v = not p and "..." or (flag and "#" or "~#") .. commas(if flag then p else rounded(p))
	rank.Text = ('Global Power Rank: <font color="%s">%s</font>'):format(text, v)
end

numberValue.Changed:Connect(function(p)
	v = p
	render(p, currentGlobalRankExact)
end)

local function update()
	local globalRankState = LocalPlayer:GetAttribute("GlobalRankState")
	if globalRankState == "unavailable" or globalRankState == nil then
		rank.Visible = false
		return
	end

	rank.Visible = false
	local globalRank = tonumber(LocalPlayer:GetAttribute("GlobalRank"))
	local globalRankExact = LocalPlayer:GetAttribute("GlobalRankExact") == true
	if globalRankState ~= "ok" or not globalRank then
		render()
		return
	end
	local v2 = v
	currentGlobalRankExact = globalRankExact
	if not v2 then
		numberValue.Value = globalRank
		render(globalRank, globalRankExact)
		return
	end
	if globalRank == v2 then
		render(globalRank, globalRankExact)
		return
	end

	TweenService:Create(numberValue, TweenInfo.new(1.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Value = globalRank,
	}):Play()
	if globalRank < v2 then
		text = "#FFF4B0"
		uiScale.Scale = 1.12
		TweenService:Create(uiScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1,
		}):Play()
		task.delay(0.9, function()
			text = "#FFD23C"
			render(v, currentGlobalRankExact)
		end)
	end
end

local debounce = false
local lastGlobalRank
local function schedule()
	if debounce then return end
	debounce = true
	task.defer(function()
		debounce = false
		local globalRank = tonumber(LocalPlayer:GetAttribute("GlobalRank"))
		if
			globalRank ~= nil
			and globalRank == lastGlobalRank
			and LocalPlayer:GetAttribute("GlobalRankState") == "ok"
		then
			return
		end
		lastGlobalRank = globalRank
		update()
	end)
end
for _, attributeName in ipairs({ "GlobalRank", "GlobalRankExact", "GlobalRankState" }) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(schedule)
end
update()