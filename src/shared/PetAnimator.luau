local PetAnimator = {}
PetAnimator.__index = PetAnimator

function PetAnimator.IsAnimated(model): boolean
	return model ~= nil
		and model:GetAttribute("AnimatedPet") == true
		and model:FindFirstChildOfClass("AnimationController") ~= nil
end

local priorities = {
	Idle = Enum.AnimationPriority.Idle,
	Walk = Enum.AnimationPriority.Movement,
	Special = Enum.AnimationPriority.Action,
	Hatch = Enum.AnimationPriority.Action2,
}

local object = setmetatable({}, { __mode = "k" })
function PetAnimator.New(model)
	if not PetAnimator.IsAnimated(model) then return nil end
	local entry = object[model]
	if entry then
		object[model] = nil
		pcall(PetAnimator.Destroy, entry)
	end
	local animationController = model:FindFirstChildOfClass("AnimationController")
	local animator = animationController:FindFirstChildOfClass("Animator")
		or Instance.new("Animator", animationController)
	local self = setmetatable({
		model = model, animator = animator, tracks = {},
		walkWeight = 0,
		paused = false,
		gaitBase = (tonumber(model:GetAttribute("GaitSpeed")) or 3)
			/ math.max(tonumber(model:GetAttribute("DisplayScale")) or model:GetScale(), 0.001),
		gait = 3,
	}, PetAnimator)
	self.gait = self.gaitBase * model:GetScale()
	for k, priority in pairs(priorities) do
		local attribute = model:GetAttribute("Anim" .. k)
		if type(attribute) == "number" and attribute > 0 then
			local animation = Instance.new("Animation")
			animation.AnimationId = "rbxassetid://" .. string.format("%.0f", attribute)
			local success, result = pcall(function() return animator:LoadAnimation(animation) end)
			if success and result then
				result.Priority = priority
				result.Looped = k == "Idle" or k == "Walk"
				self.tracks[k] = result
			end
		end
	end
	if self.tracks.Idle then self.tracks.Idle:Play(0.2) end
	object[model] = self
	return self
end

function PetAnimator:Gait()
	self.gait = self.gaitBase * self.model:GetScale()
	return self.gait
end

function PetAnimator:Length(key: string)
	local track = self.tracks[key]
	return if track then track.Length else 0
end

function PetAnimator:Play(key: string, value: number?, value2: number?)
	local track = self.tracks[key]
	if not track then return nil end
	track:Play(value or 0.15, 1, value2 or 1)
	return track
end

function PetAnimator:Stop(key: string, value: number?)
	local track = self.tracks[key]
	if track and track.IsPlaying then track:Stop(value or 0.3) end
end

function PetAnimator:WalkInPlace(value: number?, value2: number?)
	local walk = self.tracks.Walk
	if not walk then return end
	if walk.IsPlaying then
		walk:AdjustWeight(1, value or 0.35)
		walk:AdjustSpeed(value2 or 1)
	else
		walk:Play(value or 0.35, 1, value2 or 1)
	end
	self.walkWeight = 1
end

function PetAnimator:Locomotion(value: number, p: number, flag: boolean)
	local idle = self.tracks.Idle
	local walk = self.tracks.Walk
	if not flag then
		if not self.paused then
			self.paused = true
			if idle then idle:AdjustSpeed(0) end
			if walk then walk:AdjustSpeed(0) end
		end
		return
	end
	if self.paused then
		self.paused = false
		if idle then idle:AdjustSpeed(1) end
	end
	if not walk then return end
	local walkWeight = math.clamp(value, 0, 1)
	if walkWeight > 0.02 then
		if not walk.IsPlaying then walk:Play(0.25, 0.01, 1) end

		local value2 = if p > 0.05 then p / math.max(self:Gait(), 0.1) else 0.55
		walk:AdjustSpeed(math.clamp(value2, 0.3, 1.5))
	end
	if math.abs(walkWeight - self.walkWeight) > 0.01 or walkWeight <= 0.02 and self.walkWeight > 0 then
		self.walkWeight = walkWeight
		if walkWeight <= 0.02 then
			if walk.IsPlaying then walk:Stop(0.3) end
			self.walkWeight = 0
		else
			walk:AdjustWeight(math.max(walkWeight, 0.01), 0.1)
		end
	end
end

function PetAnimator:Destroy()
	if object[self.model] == self then object[self.model] = nil end
	for _, track in pairs(self.tracks) do
		pcall(function()
			track:Stop(0)
			track:Destroy()
		end)
	end
	table.clear(self.tracks)
end

return PetAnimator