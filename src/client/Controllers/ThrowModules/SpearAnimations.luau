local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local AnimationClipProvider = game:GetService("AnimationClipProvider")

local AnimationIds = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AnimationIds"))
local Animations = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Animations")

local SpearAnimations = {}
local texts = {}

local function resolve(childName: string, flag: boolean?)
	if texts[childName] then return texts[childName] end
	if RunService:IsStudio() then
		local animation = Animations:FindFirstChild(childName) or Animations:FindFirstChild("AnimationIds_" .. childName)
		if animation then
			local success, result = pcall(function()
				return AnimationClipProvider:RegisterAnimationClip(animation)
			end)
			if success and result then
				texts[childName] = tostring(result)
				return texts[childName]
			end
		end
		return nil
	end
	local animationId = AnimationIds[childName]
	if type(animationId) == "string" and animationId ~= "" then return animationId end
	if not flag then
		warn("[SpearAnimations] No published AnimationId for", childName)
	end
	return nil
end

function SpearAnimations.LoadOne(instance, name: string, priority, looped: boolean)
	local animator = instance:FindFirstChildOfClass("Animator") or instance:WaitForChild("Animator", 5)
	local animationId = animator and resolve(name)
	if not animationId then return nil end
	local animation = Instance.new("Animation")
	animation.Name = name
	animation.AnimationId = animationId
	local success, result = pcall(function() return animator:LoadAnimation(animation) end)
	if not success or not result then return nil end
	result.Priority = priority
	result.Looped = looped
	return result
end

function SpearAnimations.IdOf(childName: string)
	return resolve(childName, true)
end

function SpearAnimations.Load(instance)
	local animator = instance:FindFirstChildOfClass("Animator") or instance:WaitForChild("Animator", 5)
	local result = {}
	if not animator then return result end
	for _, name in ipairs({ "SpearHold", "SpearDraw", "SpearThrow" }) do
		local animationId
		if name == "SpearHold" then
			animationId = resolve(name)
		else
			animationId = resolve(name .. "V3", true) or resolve(name .. "V2", true) or resolve(name)
		end
		if animationId then
			local animation = Instance.new("Animation")
			animation.Name = name
			animation.AnimationId = animationId
			local success, result2 = pcall(function() return animator:LoadAnimation(animation) end)
			if success and result2 then
				if name == "SpearHold" then
					result2.Priority = Enum.AnimationPriority.Action
					result2.Looped = true
					result.Hold = result2
				elseif name == "SpearDraw" then
					result2.Priority = Enum.AnimationPriority.Action2
					result2.Looped = false
					result.Draw = result2
				else
					result2.Priority = Enum.AnimationPriority.Action2
					result2.Looped = false
					result.Throw = result2
				end
			end
		end
	end

	local animationId = resolve("SpearThrowVoid", true)
	if animationId then
		local spearThrowVoid = Instance.new("Animation")
		spearThrowVoid.Name = "SpearThrowVoid"
		spearThrowVoid.AnimationId = animationId
		local success, result2 = pcall(function() return animator:LoadAnimation(spearThrowVoid) end)
		if success and result2 then
			result2.Priority = Enum.AnimationPriority.Action2
			result2.Looped = false
			result.Void = result2
		end
	end

	local animationId2 = resolve("SpearThrowPerfect", true)
	if animationId2 then
		local spearThrowPerfect = Instance.new("Animation")
		spearThrowPerfect.Name = "SpearThrowPerfect"
		spearThrowPerfect.AnimationId = animationId2
		local success, result2 = pcall(function() return animator:LoadAnimation(spearThrowPerfect) end)
		if success and result2 then
			result2.Priority = Enum.AnimationPriority.Action2
			result2.Looped = false
			result.Perfect = result2
		end
	end

	local animationId3 = resolve("SpearThrowCelestial", true)
	if animationId3 then
		local spearThrowCelestial = Instance.new("Animation")
		spearThrowCelestial.Name = "SpearThrowCelestial"
		spearThrowCelestial.AnimationId = animationId3
		local success, result2 = pcall(function()
			return animator:LoadAnimation(spearThrowCelestial)
		end)
		if success and result2 then
			result2.Priority = Enum.AnimationPriority.Action2
			result2.Looped = false
			result.Celestial = result2
		end
	end

	local id = resolve("SpearReady", true) or resolve("SpearHold", true)
	local id2 = resolve("SpearThrowReady", true) or resolve("SpearThrow", true)
	if id and id2 then
		local list = {
			{ name = "SpearReady", id = id, key = "Ready", prio = Enum.AnimationPriority.Action, loop = true },
			{
				name = "SpearThrowReady",
				id = id2,
				key = "ThrowReady",
				prio = Enum.AnimationPriority.Action2,
				loop = false,
			},
		}
		for _, item in ipairs(list) do
			local animation = Instance.new("Animation")
			animation.Name = item.name
			animation.AnimationId = item.id
			local success, result2 = pcall(function() return animator:LoadAnimation(animation) end)
			if success and result2 then
				result2.Priority = item.prio
				result2.Looped = item.loop

				result[item.key] = result2
			end
		end
	end

	local list = {
		{ name = "SpearReadyTwins", key = "TwinsReady", prio = Enum.AnimationPriority.Action, loop = true },
		{ name = "SpearThrowTwins", key = "TwinsThrow", prio = Enum.AnimationPriority.Action2, loop = false },
		{ name = "SpearFlourishTwins", key = "TwinsFlourish", prio = Enum.AnimationPriority.Action2, loop = false },
	}
	for _, item in ipairs(list) do
		local animationId4 = resolve(item.name, true)
		if animationId4 then
			local animation = Instance.new("Animation")
			animation.Name = item.name
			animation.AnimationId = animationId4
			local success, result2 = pcall(function() return animator:LoadAnimation(animation) end)
			if success and result2 then
				result2.Priority = item.prio
				result2.Looped = item.loop

				result[item.key] = result2
			end
		end
	end

	local list2 = {
		{ name = "SpearDrawFlourish", key = "Prep", prio = Enum.AnimationPriority.Action2, loop = false },
		{ name = "SpearChargeTension", key = "Charge", prio = Enum.AnimationPriority.Action, loop = true },
		{ name = "SpearThrowSignature", key = "Signature", prio = Enum.AnimationPriority.Action2, loop = false },
	}
	if result.Ready and result.ThrowReady then
		for _, item in ipairs(list2) do
			local animationId4 = resolve(item.name, true)
			if animationId4 then
				local animation = Instance.new("Animation")
				animation.Name = item.name
				animation.AnimationId = animationId4
				local success, result2 = pcall(function() return animator:LoadAnimation(animation) end)
				if success and result2 then
					result2.Priority = item.prio
					result2.Looped = item.loop

					result[item.key] = result2
				end
			end
		end
	end
	return result
end

return SpearAnimations