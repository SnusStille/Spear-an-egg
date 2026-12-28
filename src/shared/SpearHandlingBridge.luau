local SpearHandlingBridge = {}

local dict = {}
local bindableEvent = Instance.new("BindableEvent")
SpearHandlingBridge.Changed = bindableEvent.Event

function SpearHandlingBridge._set(key: string, value)
	dict[key] = value
end
function SpearHandlingBridge._fire(p: string)
	bindableEvent:Fire(p)
end

function SpearHandlingBridge.ActivityStart(p: string)
	local activityStart = dict.ActivityStart
	if activityStart then pcall(activityStart, p) end
end

function SpearHandlingBridge.WantsHand(instance): boolean
	if not instance then return false end
	if instance:GetAttribute("SpearDrawn") == true then return true end
	if instance:GetAttribute("SpearResume") ~= true then return false end

	local player = game:GetService("Players"):GetPlayerFromCharacter(instance)
	if not player or player:GetAttribute("IsThrowing") == true then return false end
	if player == game:GetService("Players").LocalPlayer and player:GetAttribute("InThrowCinematic") == true then
		return false
	end
	return true
end

function SpearHandlingBridge.NextGrip(p, flag: boolean?)
	local nextGrip = dict.NextGrip
	if not nextGrip or not p then return nil end
	local success, result = pcall(nextGrip, p, flag == true)
	return if success then result else nil
end

function SpearHandlingBridge.Toggle(): boolean
	local toggle = dict.Toggle
	return if toggle then toggle() == true else false
end

function SpearHandlingBridge.IsOut(): boolean
	local isOut = dict.IsOut
	return if isOut then isOut() == true else false
end

function SpearHandlingBridge.State()
	local state = dict.State
	return if state then state() else "Holstered"
end

function SpearHandlingBridge.Supported(): boolean
	local supported = dict.Supported
	return if supported then supported() == true else false
end

function SpearHandlingBridge.BeforeCarry(callback)
	local beforeCarry = dict.BeforeCarry
	if beforeCarry then
		beforeCarry(callback)
	else
		callback()
	end
end

function SpearHandlingBridge.RegisterExtension(p: string, p2)
	local registerExtension = dict.RegisterExtension
	if registerExtension then registerExtension(p, p2) end
end

return SpearHandlingBridge