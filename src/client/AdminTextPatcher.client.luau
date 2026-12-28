local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local function patchLabel(lbl, name)
	if not lbl:IsA("TextLabel") then return end
	local t = lbl.Text
	-- "Stille"/"STILLE" are template tokens replaced with the announcing
	-- admin's name (ReplicatedStorage attribute LastAdminName).
	if t:find("Stille", 1, true) then
		lbl.Text = t:gsub("Stille", name)
	elseif t:find("STILLE", 1, true) then
		lbl.Text = t:gsub("STILLE", string.upper(name))
	end
end

local function patchGui(gui)
	local name = tostring(ReplicatedStorage:GetAttribute("LastAdminName") or LocalPlayer.DisplayName or LocalPlayer.Name)
	for _, d in ipairs(gui:GetDescendants()) do
		patchLabel(d, name)
	end
end

local function watchGui(gui)
	if gui.Name == "LiveEventAdmin" or gui.Name == "OwnerBanner" or gui.Name == "OwnerShow" or gui.Name == "LiveEventHUD" then
		patchGui(gui)
		gui.DescendantAdded:Connect(function(d)
			local name = tostring(ReplicatedStorage:GetAttribute("LastAdminName") or LocalPlayer.DisplayName or LocalPlayer.Name)
			patchLabel(d, name)
		end)
	end
end

for _, g in ipairs(PlayerGui:GetChildren()) do
	watchGui(g)
end
PlayerGui.ChildAdded:Connect(watchGui)
ReplicatedStorage:GetAttributeChangedSignal("LastAdminName"):Connect(function()
	for _, g in ipairs(PlayerGui:GetChildren()) do
		if g.Name == "LiveEventAdmin" or g.Name == "OwnerBanner" or g.Name == "OwnerShow" then
			patchGui(g)
		end
	end
end)
