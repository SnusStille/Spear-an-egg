local RunService = game:GetService("RunService")
local FxClock = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("FxClock"))
local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local _Batch3Engine = require(script.Parent:WaitForChild("_Batch3Engine"))
local rgb = SpearVFXKit.rgb

local AuraOverlay = {}

AuraOverlay.Specs = {
	Wooden_Spear = { rgb(90, 55, 20), rgb(225, 160, 80), rgb(255, 230, 180), rgb(240, 190, 110), 0.32 },
	Bamboo_Lantern_Spear = { rgb(70, 90, 20), rgb(255, 170, 60), rgb(255, 235, 170), rgb(150, 220, 90), 0.36 },
	Copper_Reed_Spear = { rgb(110, 45, 15), rgb(240, 130, 60), rgb(255, 215, 170), rgb(80, 200, 170), 0.4 },
	Iron_Spear = { rgb(40, 60, 90), rgb(170, 200, 235), rgb(240, 248, 255), rgb(200, 220, 245), 0.44 },
	Bone_Hunter_Spear = { rgb(90, 20, 15), rgb(235, 215, 170), rgb(255, 245, 225), rgb(220, 60, 40), 0.5 },
	Iron_Sentinel_Spear = { rgb(20, 50, 110), rgb(110, 170, 255), rgb(225, 240, 255), rgb(160, 200, 255), 0.54 },
	Crystal_Fang_Spear = { rgb(40, 40, 140), rgb(140, 190, 255), rgb(235, 245, 255), rgb(200, 140, 255), 0.58 },
	Beast_Piercer_Spear = { rgb(110, 30, 0), rgb(255, 110, 30), rgb(255, 220, 160), rgb(255, 60, 40), 0.62 },
	Royal_Lance_Spear = { rgb(60, 10, 110), rgb(170, 80, 255), rgb(255, 235, 180), rgb(255, 200, 70), 0.65 },
	Venomthorn_Spear = { rgb(30, 60, 0), rgb(140, 230, 40), rgb(230, 255, 170), rgb(170, 60, 220), 0.68 },
	Abyssal_Trident_Spear = { rgb(0, 50, 80), rgb(40, 200, 220), rgb(210, 255, 250), rgb(90, 160, 255), 0.72 },
	Clockwork_Piercer_Spear = { rgb(90, 50, 10), rgb(240, 170, 60), rgb(255, 240, 200), rgb(200, 120, 60), 0.75 },
	Meteor_Breaker_Spear = { rgb(110, 15, 0), rgb(255, 80, 20), rgb(255, 210, 140), rgb(255, 150, 40), 0.78 },
	Lunar_Eclipse_Celestial_Spear = {
		rgb(40, 30, 110),
		rgb(170, 150, 255),
		rgb(245, 240, 255),
		rgb(255, 170, 230),
		0.82,
	},
}

function AuraOverlay.Id(instance)
	return instance:GetAttribute("SpearId") or instance:GetAttribute("SpearVFXProfile") or instance.Name
end
function AuraOverlay.Has(instance): boolean
	return AuraOverlay.Specs[AuraOverlay.Id(instance)] ~= nil
end

function AuraOverlay.Start(instance)
	local spec = AuraOverlay.Specs[AuraOverlay.Id(instance)]
	if not spec then return nil end
	local g = _Batch3Engine.geom(instance)
	if not g then return nil end
	local bag = SpearVFXKit.bag()
	local v = { g = g, handle = g.handle, bag = bag, C = { deep = spec[1], main = spec[2], hot = spec[3] } }
	local success, result = pcall(_Batch3Engine.aura, v, { EdgeColor = spec[4], Intensity = spec[5] })
	if not success then
		bag:destroy()
		warn("[SpearVFX] aura overlay failed:", result)
		return nil
	end
	local startTime = os.clock()
	local count = 0
	local handle = g.handle
	bag:add(FxClock.Connect(function()
		count += 1
		local currentCamera = workspace.CurrentCamera
		if
			currentCamera
			and FxClock.Skip3(count)
			and (currentCamera.CFrame.Position - handle.Position).Magnitude > 40
		then
			return
		end
		_Batch3Engine.animateAura(result, os.clock() - startTime, 1.6 + (1 - spec[5]) * 0.8)
	end))
	_Batch3Engine.animateAura(result, 0, 1.6)
	return { Update = function() end, Destroy = function() bag:destroy() end }
end

return AuraOverlay