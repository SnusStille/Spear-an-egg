local Players = game:GetService("Players")

local CineHud = {}

CineHud.LIST = {
	"GlobalRankHUD", "LevelHUD", "MainHUD", "CurrencyHUD", "QuickInventory", "MachineUpgrade", "TrainingPopups",
	"TutorialHUD", "CreatureTestMenu_StudioOnly", "SplitDevPanel", "TouchGui",
}

local screenGuis = {}

function CineHud.Hide()
	Players.LocalPlayer:SetAttribute("CineHudOn", true)
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end
	for _, childName in ipairs(CineHud.LIST) do
		local screenGui = playerGui:FindFirstChild(childName)
		if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled and not table.find(screenGuis, screenGui) then
			screenGui.Enabled = false
			table.insert(screenGuis, screenGui)
		end
	end
end

CineHud.KEEP = {
	PowerMeterGui = true,
	ThrowHUD = true,
	ScreenFade = true,
	CinematicBars = true,
	TrainingFade = true,
	VoidSpearMeter = true,
	VoidSpearFx = true,
	TouchGui = true,
	Freecam = true,
	EggHuntAnnounce = true,
	WorldAnnouncer = true,
	GiantEggNumbers = true,
}

function CineHud.IsWindow(screenGui): boolean
	local currentCamera = workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1_000_000_000, 1_000_000_000)
	for _, guiObject in ipairs(screenGui:GetChildren()) do
		if
			guiObject:IsA("GuiObject")
			and guiObject.Visible
			and (guiObject:IsA("GuiButton") or guiObject.BackgroundTransparency < 0.95)
			and guiObject.AbsoluteSize.X >= vector.X * 0.95
			and guiObject.AbsoluteSize.Y >= vector.Y * 0.85
		then
			return true
		end
	end
	return false
end
function CineHud.HideAll()
	Players.LocalPlayer:SetAttribute("CineHudOn", true)
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end
	for _, screenGui in ipairs(playerGui:GetChildren()) do
		if
			screenGui:IsA("ScreenGui")
			and screenGui.Enabled
			and not CineHud.KEEP[screenGui.Name]
			and not table.find(screenGuis, screenGui)
		then
			screenGui.Enabled = false

			if screenGui.Name:sub(-3) ~= "Dim" and not CineHud.IsWindow(screenGui) then
				table.insert(screenGuis, screenGui)
			end
		end
	end
end

function CineHud.Show()
	Players.LocalPlayer:SetAttribute("CineHudOn", nil)
	for _, item in ipairs(screenGuis) do
		if item.Parent and item.Enabled == false then item.Enabled = true end
	end
	table.clear(screenGuis)
end

function CineHud.IsHidden(): boolean
	return #screenGuis > 0
end

return CineHud