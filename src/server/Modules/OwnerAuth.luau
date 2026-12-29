--[[
	OwnerAuth — server-side authority for owner / administrator checks.

	Lives in ServerScriptService and is NEVER replicated to clients.
	All privileged RemoteFunctions/RemoteEvents must authorize through this
	module (directly, or via AdminService) before acting.

	Policy:
	  * Owner  = OwnerConfig.OWNER_USER_ID, else the experience CreatorId
	    (User-owned experiences). See ReplicatedStorage/Shared/OwnerConfig.
	  * Admin  = owner, or a UserId in ADMIN_USER_IDS below.
	  * Studio = every local developer is trusted (unchanged legacy
	    behaviour; anyone with Studio edit access is already trusted).

	Authentication is always by numeric UserId — never by username or
	display name.
]]

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OwnerConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("OwnerConfig"))

local OwnerAuth = {}

-- Additional trusted administrator UserIds (Admin rank below Owner).
-- Single source of truth lives in OwnerConfig.ADMIN_USER_IDS (shared so
-- client UI can mirror visibility); authorization is enforced here,
-- server-side, by numeric UserId.
OwnerAuth.ADMIN_USER_IDS = OwnerConfig.ADMIN_USER_IDS

function OwnerAuth.IsOwner(player): boolean
	if not player then
		return false
	end
	local ownerId = OwnerConfig.GetOwnerUserId()
	return ownerId ~= 0 and player.UserId == ownerId
end

function OwnerAuth.IsAdmin(player): boolean
	if not player then
		return false
	end
	if RunService:IsStudio() then
		return true
	end
	if OwnerAuth.IsOwner(player) then
		return true
	end
	return OwnerAuth.ADMIN_USER_IDS[player.UserId] == true
end

return OwnerAuth
