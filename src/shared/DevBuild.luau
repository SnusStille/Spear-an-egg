--[[
	DevBuild — development-build detection.

	Migration note (Stilledev): previously this keyed "dev" off the former
	owner's public universe GameId (10775920583) and a hardcoded user
	whitelist. Under a newly published experience that logic would have
	treated EVERY public server as a dev build. It is now explicit:

	  * Studio is always a dev build.
	  * Live places are dev builds only when their GameId is listed in
	    DevGameIds below (Stilledev development places).

	Access checks delegate to OwnerConfig (owner UserId / CreatorId).
]]

local RunService = game:GetService("RunService")
local OwnerConfig = require(script.Parent:WaitForChild("OwnerConfig"))

local DevBuild = {}

-- GameIds of Stilledev development places (set of GameId -> true).
-- TODO(Stille): add your development place GameId(s) here once created.
-- Leave empty for production builds.
DevBuild.DevGameIds = {}

-- Deprecated: kept for compatibility with older callers; unused by IsDev().
DevBuild.PublicGameId = 0

function DevBuild.IsDev(): boolean
	if RunService:IsStudio() then
		return true
	end
	return DevBuild.DevGameIds[game.GameId] == true
end

function DevBuild.IsAllowed(key: number): boolean
	return OwnerConfig.IsOwnerUserId(key)
end

return DevBuild
