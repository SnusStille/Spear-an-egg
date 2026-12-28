local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")

if script:GetAttribute("Enabled") == nil then script:SetAttribute("Enabled", true) end

local list = {}
local function isBed(sound): boolean
	if sound.Looped then return true end
	local soundGroup = sound.SoundGroup
	if soundGroup and string.find(string.lower(soundGroup.Name), "music") then return true end
	local name = string.lower(sound.Name)
	return string.find(name, "music") ~= nil or string.find(name, "score") ~= nil or string.find(name, "ambien") ~= nil
end
SoundService.DescendantAdded:Connect(function(sound)
	if not sound:IsA("Sound") then return end
	task.defer(function()
		if script:GetAttribute("Enabled") == false then return end

		if not sound.Parent or not sound.IsPlaying or isBed(sound) then return end
		local now = os.clock()
		for i = #list, 1, -1 do
			if now - list[i].t > 0.07 then table.remove(list, i) end
		end
		table.insert(list, { s = sound, t = now, v = sound.Volume, done = false })
		if #list <= 4 then return end
		local clone = table.clone(list)
		table.sort(clone, function(a, b) return a.v > b.v end)
		for i, v in ipairs(clone) do
			if i > 4 and not v.done and v.s.Parent then
				v.done = true
				v.s.Volume = v.v * (i > 6 and 0.35 or 0.55)
			end
		end
	end)
end)