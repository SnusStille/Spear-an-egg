local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local SocialService = game:GetService("SocialService")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer

local debounce = false
local lastTime = 0

local function notify(text: string)
	pcall(function()
		StarterGui:SetCore("SendNotification", { Title = "Invite friends", Text = text, Duration = 4 })
	end)
end

local function isInvitePrompt(prompt): boolean
	if prompt.Name ~= "InvitePrompt" then return false end
	local invitePad = prompt:FindFirstAncestor("InvitePad")
	return invitePad ~= nil and invitePad:IsDescendantOf(workspace)
end

local function openInvite()
	if debounce or os.clock() - lastTime < 1 then return end
	debounce = true
	local success, result = pcall(function()
		return SocialService:CanSendGameInviteAsync(LocalPlayer)
	end)
	if success and result then
		local success2 = pcall(function() SocialService:PromptGameInvite(LocalPlayer) end)
		if success2 then
			lastTime = os.clock()
		else
			notify("Couldn't open the invite menu. Try again in a moment.")
		end
	else
		notify("Invites aren't available on this device right now.")
	end
	debounce = false
end

ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	if player ~= LocalPlayer or not isInvitePrompt(prompt) then
		return
	end
	openInvite()
end)