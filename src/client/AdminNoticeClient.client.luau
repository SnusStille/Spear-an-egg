local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local OwnerShow = require(Shared:WaitForChild("OwnerShow"))
local AdminNotice = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("AdminNotice", 60)
if not AdminNotice then return end
local count = 0
AdminNotice.OnClientEvent:Connect(function(p)
	if type(p) ~= "table" then return end
	count += 1
	OwnerShow.Gift(p)
end)