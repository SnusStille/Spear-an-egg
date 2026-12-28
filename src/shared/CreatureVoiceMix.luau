local RunService = game:GetService("RunService")
local CreatureVoiceMix = {}
CreatureVoiceMix.Enabled = true
CreatureVoiceMix.Gain = 0.45
CreatureVoiceMix.TargetPeak = 220
CreatureVoiceMix.MaxVoices = 2
CreatureVoiceMix.RollOffMin, CreatureVoiceMix.RollOffMax = 10, 75
local sounds = {}

function CreatureVoiceMix.Apply(sound): boolean
	if not CreatureVoiceMix.Enabled then return true end
	for i = #sounds, 1, -1 do
		local sound2 = sounds[i]
		if not sound2.Parent or not sound2.IsPlaying then table.remove(sounds, i) end
	end
	local v = #sounds - CreatureVoiceMix.MaxVoices + 1
	if v > 1 then return false end
	sound.Volume = sound.Volume * CreatureVoiceMix.Gain * (v == 1 and 0.5 or 1)
	local parent = sound.Parent
	if parent and (parent:IsA("BasePart") or parent:IsA("Attachment")) then
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = math.min(sound.RollOffMinDistance, CreatureVoiceMix.RollOffMin)
		sound.RollOffMaxDistance = math.min(
			math.max(sound.RollOffMaxDistance, CreatureVoiceMix.RollOffMin + 1),
			CreatureVoiceMix.RollOffMax
		)
	end
	table.insert(sounds, sound)
	task.spawn(function()
		local startTime = os.clock()
		while sound.Parent and os.clock() - startTime < 4 do
			if sound.IsPlaying then
				local playbackLoudness = sound.PlaybackLoudness
				if playbackLoudness > CreatureVoiceMix.TargetPeak and sound.Volume > 0.02 then
					sound.Volume *= math.max(0.6, CreatureVoiceMix.TargetPeak / playbackLoudness)
				end
			end
			RunService.Heartbeat:Wait()
		end
	end)
	return true
end

return CreatureVoiceMix