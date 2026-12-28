local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local ThrowConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ThrowConfig"))

local LocalPlayer = Players.LocalPlayer
local set = {
	[Enum.HumanoidStateType.Seated] = true, [Enum.HumanoidStateType.Climbing] = true, [Enum.HumanoidStateType.Swimming] = true,
	[Enum.HumanoidStateType.Dead] = true, [Enum.HumanoidStateType.Ragdoll] = true, [Enum.HumanoidStateType.FallingDown] = true,
	[Enum.HumanoidStateType.PlatformStanding] = true,
}

local valuesByKey = {}

local function ss(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * value * (value * (value * 6 - 15) + 10)
end

local function eligible(character, humanoid, spearGrip, upperTorso): boolean
	if character:GetAttribute("SpearId") ~= "Celestial_Spear" or character:GetAttribute("SpearInHand") == true then
		return false
	end

	if character:GetAttribute("SpearDrawn") == true then return false end
	if spearGrip.Part0 ~= upperTorso or humanoid.Health <= 0 or set[humanoid:GetState()] then
		return false
	end
	local player = Players:GetPlayerFromCharacter(character)
	if player then
		if player:GetAttribute("IsThrowing") == true or player:GetAttribute("IsTraining") == true then
			return false
		end
		local carriedPetUid = player:GetAttribute("CarriedPetUid")
		if type(carriedPetUid) == "string" and carriedPetUid ~= "" then return false end

		if player == LocalPlayer and player:GetAttribute("InThrowCinematic") == true then
			return false
		end
		if player == LocalPlayer then
			local currentCamera = Workspace.CurrentCamera
			local head = character:FindFirstChild("Head")
			if currentCamera and head and (currentCamera.CFrame.Position - head.Position).Magnitude < 4.5 then
				return false
			end
		end
	end
	return true
end

local function orbitLocal(p: number, t0: number, seed: number): CFrame
	local clamped = math.clamp((p - 0.1) / 0.8, 0, 1)
	local angle = 2 * math.pi * ss(clamped)
	local sin = math.sin(math.pi * clamped)

	local v = math.sin(seed * 1.7) * 0.22
	local v2 = math.sin(seed * 2.3 + 1) * 0.35 + 0.8
	local sign = if math.sin(seed * 3.1) >= 0 then 1 else -1
	local vector3 = Vector3.new(
		math.sin(angle) * 2.5,
		v + 1.85 + math.sin(t0 * 1.9) * 0.16 + math.sin(angle * 2 + seed) * 0.2,
		math.cos(angle) * 2.5
	)
	local vector3_2 = Vector3.new(math.cos(angle), 0, -math.sin(angle))
	local vector3_3 = Vector3.new(math.sin(angle), 0, math.cos(angle))

	return CFrame.fromMatrix(vector3, vector3_2, vector3_3)
		* CFrame.Angles(
			math.rad(math.sin(angle * 2 + 0.6) * 10 + 9) * sin * v2,
			sin * math.rad(-14) * v2,
			sign * 0.5 * math.sin(t0 * 0.75)
		)
end

local function step(character, state, t0: number)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	local upperTorso = character:FindFirstChild("UpperTorso")
	local rightHand = character:FindFirstChild("RightHand")
	local spearGrip = rightHand and rightHand:FindFirstChild("SpearGrip")
	if not (humanoid and humanoidRootPart and upperTorso and spearGrip and spearGrip.Part1) then
		valuesByKey[character] = nil
		return
	end
	local backOffset = ThrowConfig.BackOffset
	if spearGrip.Part0 ~= upperTorso then
		state.phase = "rest"
		state.t0 = t0
		return
	end
	local eligible2 = eligible(character, humanoid, spearGrip, upperTorso)
	if not eligible2 then
		if state.phase == "orbit" then
			state.phase = "return"
			state.t0 = t0
			state.from = upperTorso.CFrame:Inverse() * spearGrip.Part1.CFrame

			state.quick = if character:GetAttribute("SpearDrawn") == true then 0.22 else nil
		elseif state.phase == "rest" then
			state.t0 = t0
			return
		end
	end
	if state.phase == "rest" then
		if t0 - state.t0 >= 0.7 then
			state.phase = "orbit"
			state.t0 = t0
			state.seed += 1
		end
		return
	end
	local lerped

	if state.phase == "orbit" then
		local v = (t0 - state.t0) / 5.6
		if v >= 1 then
			spearGrip.C0 = backOffset
			state.phase = "rest"
			state.t0 = t0
			return
		end

		local alpha = ss(v / 0.1) * (1 - ss((v - 0.9) / 0.1))
		lerped = (upperTorso.CFrame * backOffset):Lerp(humanoidRootPart.CFrame * orbitLocal(v, t0, state.seed), alpha)
	else
		local value = (t0 - state.t0) / (state.quick or 0.45)
		if value >= 1 then
			spearGrip.C0 = backOffset
			state.phase = "rest"
			state.t0 = t0
			return
		end
		lerped = (upperTorso.CFrame * state.from):Lerp(upperTorso.CFrame * backOffset, ss(value))
	end
	spearGrip.C0 = upperTorso.CFrame:Inverse() * lerped * spearGrip.Transform:Inverse()
end

RunService.RenderStepped:Connect(function()
	local now = os.clock()
	local currentCamera = Workspace.CurrentCamera
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character and character:GetAttribute("SpearId") == "Celestial_Spear" then
			local value = valuesByKey[character]
			if not value then
				value = { phase = "rest", t0 = now, seed = math.random(1, 1000) }
				valuesByKey[character] = value
			end
			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
			if
				currentCamera
				and humanoidRootPart
				and (currentCamera.CFrame.Position - humanoidRootPart.Position).Magnitude <= 120
			then
				step(character, value, now)
			elseif value.phase ~= "rest" then
				local rightHand = character:FindFirstChild("RightHand")
				local spearGrip = rightHand and rightHand:FindFirstChild("SpearGrip")
				local upperTorso = character:FindFirstChild("UpperTorso")
				if spearGrip and spearGrip.Part0 == upperTorso then
					spearGrip.C0 = ThrowConfig.BackOffset
				end
				value.phase = "rest"
				value.t0 = now
			end
		end
	end
	for k in valuesByKey do
		if not k.Parent then valuesByKey[k] = nil end
	end
end)