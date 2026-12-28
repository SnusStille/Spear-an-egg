local result = require(script.Parent:WaitForChild("_HunterGuildEngine")).Make("Astral")
local StarpiercerOwner = {}
for k, v in pairs(result) do
	StarpiercerOwner[k] = v
end

local color = Color3.fromRGB(132, 46, 246)
local color2 = Color3.fromRGB(70, 18, 170)

local function lum(color: Color3)
	return 0.3 * color.R + 0.59 * color.G + 0.11 * color.B
end

function StarpiercerOwner.StartIdle(instance, ...)
	local descendantSet = {}
	for _, descendant in ipairs(instance:GetDescendants()) do
		descendantSet[descendant] = true
	end
	local instance2 = result.StartIdle(instance, ...)
	if not instance2 then return instance2 end
	local list = {}
	for _, effect in ipairs(instance:GetDescendants()) do
		if
			not descendantSet[effect]
			and (effect:IsA("ParticleEmitter") or effect:IsA("Beam"))
			and not effect.Name:find("Dark")
			and not effect.Name:find("Smoke")
		then
			local keypoints = effect.Color.Keypoints
			local maxValue = 0
			for _, keypoint in ipairs(keypoints) do
				maxValue = math.max(maxValue, lum(keypoint.Value))
			end
			if maxValue > 0.18 then
				table.insert(list, { inst = effect, beam = effect:IsA("Beam"), off = #list * 0.137 % 1 })
			end
		end
	end
	local lastTime = -1
	local function recolor(now)
		if now - lastTime < 1 / 15 then return end
		lastTime = now
		local v = now * 0.11
		for _, item in ipairs(list) do
			local hue = (v + item.off) % 1
			local color3 = Color3.fromHSV(hue, 0.38, 1)
			local color4 = Color3.fromHSV(hue, 0.82, 1)
			local color5 = Color3.fromHSV((hue + 0.12) % 1, 0.7, 1)
			if item.beam then
				item.inst.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, color),
					ColorSequenceKeypoint.new(0.5, color4),
					ColorSequenceKeypoint.new(1, color5),
				})
			else
				item.inst.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, color3),
					ColorSequenceKeypoint.new(0.45, color4),
					ColorSequenceKeypoint.new(0.8, color),
					ColorSequenceKeypoint.new(1, color2),
				})
			end
		end
	end
	recolor(os.clock())
	local functions = {}
	function functions:Update(p)
		instance2:Update(p)
		recolor(os.clock())
	end
	function functions:Destroy()
		instance2:Destroy()
	end
	return functions
end

return StarpiercerOwner