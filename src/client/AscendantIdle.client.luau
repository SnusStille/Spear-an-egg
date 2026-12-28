local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local HunterGuild = workspace:WaitForChild("Map"):WaitForChild("Lobby"):WaitForChild("HunterGuild", 30)
if not HunterGuild then return end
local HumanoidRootPart = HunterGuild:WaitForChild("HumanoidRootPart")
local UpperTorso = HunterGuild:WaitForChild("UpperTorso")
local function j(childName): Instance?
	return HunterGuild:FindFirstChild(childName, true)
end
local neck = j("Neck")
local waist = j("Waist")
local rightShoulder = j("RightShoulder")
local leftShoulder = j("LeftShoulder")
local rightElbow = j("RightElbow")
local leftElbow = j("LeftElbow")

if not (neck and waist and rightShoulder and leftShoulder) then return end

local random = Random.new()
local Angles = CFrame.Angles
local rad = math.rad

local function spring(w)
	return { x = 0, v = 0, t = 0, w = w }
end
local function step(state, dt)
	local w = state.w
	state.v += (w * w * (state.t - state.x) - 2 * w * state.v) * dt
	state.x += state.v * dt
end
local spring2 = spring(2.1)
local spring3 = spring(2.1)
local spring4 = spring(1.6)
local spring5 = spring(0.9)
local spring6 = spring(0.9)
local spring7 = spring(1.1)
local spring8 = spring(1)
local spring9 = spring(1)
local spring10 = spring(1)
local spring11 = spring(1)

local clock = os.clock
local v = clock() + random:NextNumber(3, 6)
local endTime = 0
local endTime2 = clock() + random:NextNumber(14, 22)
local _ = clock() + random:NextNumber(20, 32)
local endTime3 = 0
local currentFoundHumanoidRootPart
local endTime4 = 0
local v2 = 0
local sum = 0
local number = 5
local flag = true

local function reset()
	for _, v in ipairs({ neck, waist, rightShoulder, leftShoulder, rightElbow, leftElbow }) do
		if v then v.Transform = CFrame.new() end
	end
end

local function nearestPlayer()
	local foundHumanoidRootPart
	local minDistance = 17
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		if humanoidRootPart then
			local distance = (humanoidRootPart.Position - HumanoidRootPart.Position).Magnitude
			if distance < minDistance then
				minDistance = distance
				foundHumanoidRootPart = humanoidRootPart
			end
		end
	end
	return foundHumanoidRootPart
end

local function aimAt(position)
	local head = HunterGuild:FindFirstChild("Head")
	local localVector = UpperTorso.CFrame:VectorToObjectSpace((
		position
		- (head and head.Position or UpperTorso.Position)
	).Unit)
	local value = math.atan2(-localVector.X, -localVector.Z)
	local v = math.asin(math.clamp(localVector.Y, -1, 1))
	if math.abs(value) > math.rad(80) then return nil end
	return math.clamp(value, math.rad(-38), math.rad(38)), math.clamp(v + math.rad(8), math.rad(-9), math.rad(9))
end

RunService.RenderStepped:Connect(function(dt)
	dt = math.min(dt, 0.05)
	local currentCamera = workspace.CurrentCamera
	if not (currentCamera and (currentCamera.CFrame.Position - HumanoidRootPart.Position).Magnitude < 110) then
		if flag then
			reset()
			flag = false
		end
		return
	end
	flag = true
	local now = clock()

	sum += dt / number
	if sum >= 1 then
		sum -= 1
		number = random:NextNumber(4.6, 5.4)
	end
	local v3 = (1 - math.cos(sum * 2 * math.pi)) * 0.5

	local renderStepped = false
	if currentFoundHumanoidRootPart and now < endTime4 and currentFoundHumanoidRootPart.Parent then
		local t, t2 = aimAt(currentFoundHumanoidRootPart.Position)
		if t then
			local t3 = -t * 0.12
			spring2.t = t
			spring3.t = t2
			spring4.t = t3
			renderStepped = true
		end
	elseif now > v2 then
		local foundHumanoidRootPart = nearestPlayer()
		if foundHumanoidRootPart and aimAt(foundHumanoidRootPart.Position) then
			currentFoundHumanoidRootPart = foundHumanoidRootPart
			endTime4 = now + random:NextNumber(2.5, 4)
			v2 = endTime4 + random:NextNumber(9, 15)
			endTime = 0
			v = endTime4 + random:NextNumber(5, 8)
			local t, t2 = aimAt(foundHumanoidRootPart.Position)
			local t3 = -t * 0.12
			spring2.t = t
			spring3.t = t2
			spring4.t = t3
			renderStepped = true
		end
	end
	if not renderStepped then
		currentFoundHumanoidRootPart = nil
		if endTime == 0 then spring2.t, spring3.t, spring4.t = 0, 0, 0 end
		if v <= now and endTime == 0 then
			local integer = random:NextInteger(1, 10)
			if integer <= 5 then
				spring2.t = rad((random:NextNumber(28, 38)))
				spring3.t = rad((random:NextNumber(-2, 3)))
			elseif integer <= 8 then
				spring2.t = -rad((random:NextNumber(22, 32)))
				spring3.t = rad((random:NextNumber(0, 4)))
			else
				spring2.t = rad((random:NextNumber(-12, 12)))
				spring3.t = rad((random:NextNumber(3, 6)))
			end
			spring4.t = -spring2.t * 0.12
			endTime = now + random:NextNumber(1.8, 2.8)
		elseif endTime > 0 and now >= endTime then
			spring2.t, spring3.t, spring4.t = 0, 0, 0
			endTime = 0
			v = now + random:NextNumber(4, 8)
		end
	end

	if endTime2 <= now then
		local integer = random:NextInteger(1, 3)
		if integer == 1 then
			local sign = if spring5.t >= 0 then -1 else 1
			spring5.t = sign * rad((random:NextNumber(1.2, 1.8)))
			spring6.t = sign * rad((random:NextNumber(1.8, 2.8)))
		elseif integer == 2 then
			spring7.t = 1
			endTime3 = now + random:NextNumber(1.4, 2)
		else
			spring8.t = rad((random:NextNumber(-2.5, 2.5)))
			spring9.t = rad((random:NextNumber(-2.5, 2.5)))
			spring10.t = rad((random:NextNumber(0, 5)))
			spring11.t = rad((random:NextNumber(0, 5)))
		end
		endTime2 = now + random:NextNumber(6, 10)
	end

	if endTime3 > 0 and now >= endTime3 then
		spring7.t = 0
		endTime3 = 0
	end

	for _, state in ipairs({
		spring2,
		spring3,
		spring4,
		spring5,
		spring6,
		spring7,
		spring8,
		spring9,
		spring10,
		spring11,
	}) do
		step(state, dt)
	end

	waist.Transform = Angles(v3 * -0.019198621771937627 + 0.020943951023931952 * spring7.x, spring6.x, spring5.x)
	neck.Transform = Angles(spring3.x + v3 * 0.010471975511965976, spring2.x, spring4.x - spring5.x * 0.6)
	rightShoulder.Transform = Angles(spring8.x - 0.024434609527920613 * spring7.x, 0, v3 * (math.pi / 180))
	leftShoulder.Transform = Angles(spring9.x - 0.024434609527920613 * spring7.x, 0, v3 * math.rad(-1))
	if rightElbow then
		rightElbow.Transform = Angles(spring10.x + v3 * 0.010471975511965976, 0, 0)
	end
	if leftElbow then leftElbow.Transform = Angles(spring11.x + v3 * 0.010471975511965976, 0, 0) end
end)