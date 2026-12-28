local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local Players = game:GetService("Players")
local success, result = pcall(function() return TeleportService:GetLocalPlayerTeleportData() end)
if not success or type(result) ~= "table" or result.DimensionCrossing ~= true then return end
local LocalPlayer = Players.LocalPlayer
LocalPlayer:SetAttribute("TripFirst", DateTime.now().UnixTimestampMillis)
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local color = Color3.fromRGB(8, 6, 18)
local color2 = Color3.fromRGB(226, 216, 255)
local crossingArrivalCard
pcall(function() crossingArrivalCard = TeleportService:GetArrivingTeleportGui() end)
LocalPlayer:SetAttribute(
	"CrossingCard",
	crossingArrivalCard and crossingArrivalCard:FindFirstChild("Card") and "same card" or "new card"
)
if not crossingArrivalCard or not crossingArrivalCard:FindFirstChild("Card") then
	if crossingArrivalCard then crossingArrivalCard:Destroy() end
	crossingArrivalCard = Instance.new("ScreenGui")
	local function new(className, items, parent)
		local instance = Instance.new(className)
		for k, item in pairs(items) do
			instance[k] = item
		end
		instance.Parent = parent
		return instance
	end
	local frame = new("Frame", {
		Name = "Card",
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = color,
		ClipsDescendants = true,
		Active = true,
	}, crossingArrivalCard)
	new("ImageLabel", {
		Name = "Art",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.08, 1.08),
		BackgroundTransparency = 1,
		Image = "rbxassetid://119019035195371",
		ScaleType = Enum.ScaleType.Crop,
	}, frame)
	local textLabel = new("TextLabel", {
		Name = "Caption", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.86), Size = UDim2.fromScale(0.8, 0.045), BackgroundTransparency = 1,
		Text = "CROSSING BETWEEN REALMS",
		Font = Enum.Font.FredokaOne, TextColor3 = color2,
		TextScaled = true,
		TextTransparency = 0.12,
	}, frame)
	new("UITextSizeConstraint", { MaxTextSize = 26, MinTextSize = 10 }, textLabel)
	for i = 1, 3 do
		local frame2 = new("Frame", {
			Name = "Dot" .. i,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, (i - 2) * 18, 0.915, 0),
			Size = UDim2.fromOffset(4, 4),
			BackgroundColor3 = color2,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
		}, frame)
		new("UICorner", { CornerRadius = UDim.new(1, 0) }, frame2)
	end
end

local StarterGui = game:GetService("StarterGui")
local Chat = Enum.CoreGuiType.Chat
local success2, result2 = pcall(function() return StarterGui:GetCoreGuiEnabled(Chat) end)
if success2 and result2 then
	LocalPlayer:SetAttribute("CrossingChat", true)
	task.spawn(function()
		while LocalPlayer:GetAttribute("CrossingChat") do
			pcall(function()
				if StarterGui:GetCoreGuiEnabled(Chat) then
					StarterGui:SetCoreGuiEnabled(Chat, false)
				end
			end)
			task.wait(0.1)
		end
	end)
end
crossingArrivalCard.Name = "CrossingArrivalCard"
crossingArrivalCard.DisplayOrder = 9500
crossingArrivalCard.Enabled = true
crossingArrivalCard.ResetOnSpawn = false
crossingArrivalCard.IgnoreGuiInset = true
crossingArrivalCard.ScreenInsets = Enum.ScreenInsets.None
crossingArrivalCard:SetAttribute("CrossingGui", true)
crossingArrivalCard.Parent = PlayerGui
pcall(function() ReplicatedFirst:RemoveDefaultLoadingScreen() end)

local function loop(childName, duration, goal, value: number?)
	local child = crossingArrivalCard:FindFirstChild(childName, true)
	if child then
		TweenService:Create(
			child,
			TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, value or 0),
			goal
		):Play()
	end
end
loop("Art", 9, { Position = UDim2.fromScale(0.512, 0.49) })
loop("Seam", 2.2, { Size = UDim2.fromScale(1, 1) })
for i = 1, 3 do
	loop("Dot" .. i, 0.7, { Size = UDim2.fromOffset(8, 8) }, (i - 1) * 0.23)
end
task.delay(150, function()
	if crossingArrivalCard.Parent and not crossingArrivalCard:GetAttribute("Taken") then
		crossingArrivalCard:Destroy()
	end
	if LocalPlayer:GetAttribute("CrossingChat") then
		LocalPlayer:SetAttribute("CrossingChat", nil)
		pcall(function() StarterGui:SetCoreGuiEnabled(Chat, true) end)
	end
end)