local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local RealmMoments = {}
local attributeNames = {
	"IsThrowing",
	"IsTraining",
	"AdminEventLocked",
	"AdminRaidSpectator",
	"GiantEggFight",
	"WelcomeBackBusy",
	"CommunityPromptOpen",
	"EngagementPromptOpen",
	"SpearShopOpen",
	"InEncounter",
	"CrossingArrival",
	"InRealmShow",
	"RealmStoryOn",
}
local result, v
local endTime = 0
function RealmMoments.Buying(value: number?)
	endTime = os.clock() + (value or 60)
end
pcall(function()
	MarketplaceService.PromptProductPurchaseFinished:Connect(function() endTime = 0 end)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function() endTime = 0 end)
end)
function RealmMoments.Why()
	for _, attributeName in ipairs(attributeNames) do
		local attribute = LocalPlayer:GetAttribute(attributeName)
		if attribute ~= nil and attribute ~= false and attribute ~= "" then return attributeName end
	end
	if os.clock() < endTime then return "purchase" end
	if (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) ~= 0 then return "tutorial" end
	if GuiService.MenuIsOpen then return "menu" end
	if result == nil then
		local menuMotion = script.Parent:FindFirstChild("MenuMotion")
		local success, result2 = pcall(function() return require(menuMotion) end)
		result = if success then result2 else false
	end
	if result and result.AnyOpen then
		local success, result2 = pcall(result.AnyOpen)
		if success and result2 then return "window" end
	end
	v = v or require(script.Parent:WaitForChild("RealmGate"))
	if not v.Loaded() then return "loading" end
	if Workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable then return "camera" end
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if not (humanoid and humanoid.Health > 0) then return "no body" end
	return nil
end
function RealmMoments.Free(): boolean
	return RealmMoments.Why() == nil
end
return RealmMoments