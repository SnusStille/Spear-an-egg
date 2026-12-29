--[[
	OwnerConfig — Stilledev ownership configuration.

	Central, single source of truth for "who owns this experience".
	This module lives in ReplicatedStorage/Shared because client UI needs a
	cosmetic owner check (e.g. showing admin panels). The UserId is not a
	secret; AUTHORIZATION is always enforced server-side — see
	ServerScriptService/Modules/OwnerAuth.luau, which is the authority.

	Ownership resolution order:
	  1. OWNER_USER_ID below (Stille's verified Roblox UserId).
	  2. game.CreatorId when the experience is owned by a User account
	     (correct automatically when published under Stille's account).

	History: this game previously embedded a former owner's hardcoded UserId
	(2915984049) in several client-visible config modules. Those grants were
	removed during the Stilledev ownership migration; this module replaces
	them. Do NOT hardcode personal UserIds in feature code — use this module.
]]

local RunService = game:GetService("RunService")

local OwnerConfig = {}

-- Stille's verified Roblox UserId (owner account).
-- https://www.roblox.com/users/8955443726/profile
OwnerConfig.OWNER_USER_ID = 8955443726

-- Additional administrators (the rank directly below Owner). This list
-- is the single source of truth: OwnerAuth enforces it server-side;
-- LiveEventConfig.AdminUserIds mirrors it client-side for UI visibility.
-- https://www.roblox.com/users/1361211403/profile (prinsenEmil)
OwnerConfig.ADMIN_USER_IDS = {
	[1361211403] = true, -- prinsenEmil
}

OwnerConfig.BRAND = {
	Studio = "Stilledev",
	GameTitle = "Spear an Egg!",
	Website = "https://stilledev.se",
	Contact = "info@stilledev.se",
}

local function creatorUserId(): number
	if game.CreatorType == Enum.CreatorType.User and game.CreatorId ~= 0 then
		return game.CreatorId
	end
	return 0
end

--- The owner's UserId, or 0 when it cannot be determined yet
--- (e.g. group-owned experience without OWNER_USER_ID set, or Studio).
function OwnerConfig.GetOwnerUserId(): number
	if OwnerConfig.OWNER_USER_ID then
		return OwnerConfig.OWNER_USER_ID
	end
	return creatorUserId()
end

--- Cosmetic ownership check for UI gating.
--- Returns true in Studio (local development), otherwise compares against
--- OWNER_USER_ID / CreatorId. Never use this alone for authorization —
--- server handlers must use OwnerAuth (ServerScriptService).
function OwnerConfig.IsOwnerUserId(userId: number): boolean
	if type(userId) ~= "number" then
		return false
	end
	if RunService:IsStudio() then
		return true
	end
	if OwnerConfig.OWNER_USER_ID and userId == OwnerConfig.OWNER_USER_ID then
		return true
	end
	local creatorId = creatorUserId()
	return creatorId ~= 0 and userId == creatorId
end

return OwnerConfig
