local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

pcall(function() PlayerGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor end)

local function noZoneFade(guiObject)
	if
		guiObject.Name == "DynamicThumbstickFrame"
		and guiObject:IsA("GuiObject")
		and not guiObject:FindFirstChild("NoZoneFade")
	then
		local noZoneFade2 = Instance.new("UIGradient")
		noZoneFade2.Name = "NoZoneFade"
		noZoneFade2.Transparency = NumberSequence.new(1)
		noZoneFade2.Parent = guiObject
		guiObject.BackgroundTransparency = 1
		guiObject:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
			if guiObject.BackgroundTransparency < 1 then guiObject.BackgroundTransparency = 1 end
		end)
	end
end
local function watchTouchGui(child)
	if child.Name ~= "TouchGui" then return end
	for _, descendant in ipairs(child:GetDescendants()) do
		noZoneFade(descendant)
	end
	child.DescendantAdded:Connect(noZoneFade)
end

local nameSet = {
	ScreenFade = true,
	CinematicBars = true,
	WorldAnnouncer = true,
	StrikeBanner = true,
	SplitScreenFX = true,
	PerfectFlash = true,
	ClaimPrompt = true,
	HatchCineGui = true,
	HatchCineBars = true,
	EggHatchGui = true,
	EggShowcaseGui = true,
	RareHatchCinematic = true,
	RareHatchFadeOut = true,
	RiftOpeningGui = true,
	RiftResultsGui = true,
	TrainingFade = true,
	OfflineCashGui = true,
	TutorialComplete = true,
}

local function fullBleed(screenGui)
	if not screenGui:IsA("ScreenGui") or not nameSet[screenGui.Name] then return end
	screenGui.ScreenInsets = Enum.ScreenInsets.None
	screenGui.ClipToDeviceSafeArea = false
end

for _, child in ipairs(PlayerGui:GetChildren()) do
	watchTouchGui(child)
	fullBleed(child)
end
PlayerGui.ChildAdded:Connect(function(child)
	watchTouchGui(child)
	fullBleed(child)
end)