local ProximityPromptService = game:GetService("ProximityPromptService")
local set = {}
local PromptHold = {}
function PromptHold.On()
	local key = {}
	set[key] = true
	ProximityPromptService.Enabled = false
	return function()
		if not set[key] then return end
		set[key] = nil
		if next(set) == nil then ProximityPromptService.Enabled = true end
	end
end
return PromptHold