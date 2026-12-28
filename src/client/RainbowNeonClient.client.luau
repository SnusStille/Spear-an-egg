local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local hueOffsets = {}
local function add(part)
	if part:IsA("BasePart") then
		hueOffsets[part] = tonumber(part:GetAttribute("HueOffset")) or 0
	end
end
for _, rainbowNeon in ipairs(CollectionService:GetTagged("RainbowNeon")) do
	add(rainbowNeon)
end
CollectionService:GetInstanceAddedSignal("RainbowNeon"):Connect(add)
CollectionService:GetInstanceRemovedSignal("RainbowNeon"):Connect(function(instance)
	hueOffsets[instance] = nil
end)
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 1 / 30 then return end
	elapsed = 0
	local v = os.clock() * 0.18
	for k, hueOffset in pairs(hueOffsets) do
		if k.Parent then
			k.Color = Color3.fromHSV((v + hueOffset) % 1, 0.75, 1)
		else
			hueOffsets[k] = nil
		end
	end
end)