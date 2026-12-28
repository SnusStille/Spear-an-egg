local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local TrainAudio = {}
local Sounds = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Sounds")
local random = Random.new()

local dict = {
	Hit = { "Hit1", "Hit2", "Hit3" }, HeavyHit = { "HeavyHit1", "HeavyHit2" }, TwinHit = { "TwinHit1", "TwinHit2" },
	Dash = { "Dash1", "Dash2" }, Heavy = { "Heavy1", "Heavy2" }, PowerUp = { "PowerUp" },
	Finish = { "Finish1", "Finish2" }, Mega = { "Mega1", "Mega2" },
	Crystal = { "Crystal1", "Crystal2" }, Bell = { "Bell" }, Wood = { "Wood" }, Void = { "Void" }, Magma = { "Magma" },
}
local dict2 = {}

local dict3 = {}
local dict4 = {}
local dict5 = {}

local function voice(key: string)
	local v = dict3[key]
	if not v then
		local sound = Sounds:FindFirstChild("Strike_" .. key)
		if not sound or not sound:IsA("Sound") or sound.SoundId == "" then return nil end
		v = {}
		for i = 1, 3 do
			local soundClone = sound:Clone()
			soundClone.Parent = SoundService
			v[i] = soundClone
		end
		dict3[key] = v
	end
	local v2 = (dict5[key] or 0) % 3 + 1
	dict5[key] = v2
	return v[v2]
end
local function play(key: string, value: number?, value2: number?): boolean
	local entry = dict[key]
	local v = 1
	if #entry > 1 then
		v = random:NextInteger(1, #entry)
		if v == dict4[key] then v = v % #entry + 1 end
		dict4[key] = v
	end
	local voice2 = voice(entry[v])
	if not voice2 then return false end
	local sound = Sounds:FindFirstChild("Strike_" .. entry[v])
	voice2.PlaybackSpeed = (value or 1) * random:NextNumber(0.97, 1.03)
	voice2.Volume = sound.Volume * (value2 or 1) * random:NextNumber(0.92, 1.04)
	voice2.TimePosition = 0
	voice2:Play()
	return true
end

function TrainAudio.Ready(): boolean
	return Sounds:FindFirstChild("Strike_Hit1") ~= nil
end
function TrainAudio.Answer(instance, flag: boolean?, value: number?)
	local v = instance
		and dict2[instance:GetAttribute("TrainerName") or instance:GetAttribute("AssetName") or instance.Name]
	if not v then return end
	local v2 = if flag then 1 else v[3]
	if v2 > 0 then play(v[1], v[2], v2 * (value or 1)) end
end
function TrainAudio.Swing(kind: string?, p)
	if kind == "heavy" then
		play("Heavy", if p and p.accent then 0.86 else 1, if p and p.accent then 1.1 else 0.9)
		return
	end
	if kind == "dual" then
		play("Dash", 1.1, 0.85)
		return
	end
	play("Dash", if p and p.accent then 0.92 else 1, 1)
end
function TrainAudio.Hit(kind: string?, instance, options)
	options = options or {}
	local value = (options.pitch or 1) * (options.accent and 0.94 or 1)
	local value2 = (options.vol or 1) * (options.accent and 1.18 or 1)
	play(kind == "heavy" and "HeavyHit" or kind == "dual" and "TwinHit" or "Hit", value, value2)
	if not options.noAnswer then TrainAudio.Answer(instance, options.accent, options.vol) end
end
function TrainAudio.Extra()
	play("TwinHit", 1.12, 0.6)
end
function TrainAudio.Dash(kind: string?, p: number, p2: number)
	local value = (p - 1) * 0.25 / math.max(1, p2) + 1
	if kind == "heavy" then
		play("Heavy", value * 1.1, 0.62)
	else
		play("Dash", value, 0.8)
	end
end
local list = { [2] = { 1.08, 0.85 }, [3] = { 1.02, 0.95 }, [4] = { 0.96, 1.08 } }
function TrainAudio.Finish(key: number, instance)
	if key >= 50 then
		play("Mega", 1, 1)
	else
		local item = list[key] or list[4]
		play("Finish", item[1], item[2])
	end
	TrainAudio.Answer(instance, true, 1)
end
function TrainAudio.PowerUp(p: number)
	play(
		"PowerUp",
		if p >= 50 then 0.88 elseif p >= 4 then 0.95 elseif p == 3 then 1 else 1.06,
		if p >= 50 then 1.2 elseif p >= 4 then 1.1 else 1
	)
end

task.spawn(function()
	local children = {}
	for _, child in ipairs(Sounds:GetChildren()) do
		if child.Name:sub(1, 7) == "Strike_" then table.insert(children, child) end
	end
	pcall(function() ContentProvider:PreloadAsync(children) end)
end)

return TrainAudio