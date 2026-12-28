local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local rad = math.rad
local function clamp01(p: number)
	return if p < 0 then 0 elseif p > 1 then 1 else p
end
local function sstep(p, p2, p3)
	local clamp01_2 = clamp01((p3 - p) / (p2 - p))
	return clamp01_2 * clamp01_2 * (3 - 2 * clamp01_2)
end
local function bump(p, p2, p3): number
	if p >= p3 or p2 <= p3 then return 0 end
	return math.sin(math.pi * (p3 - p) / (p2 - p)) ^ 2
end
local function outCubic(p)
	p = clamp01(p)
	return 1 - (1 - p) ^ 3
end
local function inCubic(p)
	p = clamp01(p)
	return p * p * p
end
local function inQuad(p)
	p = clamp01(p)
	return p * p
end
local function outBack(p, value: number?)
	p = clamp01(p)
	value = value or 1.4
	local v = p - 1
	return 1 + (value + 1) * v ^ 3 + value * v ^ 2
end

local result

local function build(model)
	local vault = model:FindFirstChild("Vault")
	local vaultRoot = vault and vault:FindFirstChild("VaultRoot")
	local lidAssembly = vault and vault:FindFirstChild("LidAssembly")
	local lockAssembly = vault and vault:FindFirstChild("LockAssembly")
	local lidHinge = lidAssembly and lidAssembly:FindFirstChild("LidHinge")
	local lockPivot = lockAssembly and lockAssembly:FindFirstChild("LockPivot")
	if not vaultRoot or not lidHinge or not lockPivot then return nil end
	local cframe = vaultRoot.CFrame
	local state = {
		model = model,
		rootRest = cframe,
		rootInv = cframe:Inverse(),
		body = {},
		bodyOff = {},
		lid = {},
		lidOff = {},
		lock = {},
		lockOff = {},
		col = {},
		all = {},
		cfs = {},
		atRest = true,
	}
	state.hingeRel = state.rootInv * lidHinge.CFrame
	state.lockRel = state.rootInv * lockPivot.CFrame
	for _, part in ipairs(vault:GetDescendants()) do
		if part:IsA("BasePart") then
			if part:IsDescendantOf(lidAssembly) then
				table.insert(state.lid, part)
				table.insert(state.lidOff, lidHinge.CFrame:Inverse() * part.CFrame)
			elseif part:IsDescendantOf(lockAssembly) then
				table.insert(state.lock, part)
				table.insert(state.lockOff, lockPivot.CFrame:Inverse() * part.CFrame)
			else
				table.insert(state.body, part)
				table.insert(state.bodyOff, state.rootInv * part.CFrame)
			end
		end
	end
	for _, list in ipairs({ state.body, state.lid, state.lock }) do
		for _, item in ipairs(list) do
			table.insert(state.all, item)
		end
	end

	state.glow = { crystal = {}, seams = {}, gems = {}, runes = {}, inner = {} }
	local function addGlow(part, glow: string)
		if part and part:IsA("BasePart") and state.glow[glow] and not state.col[part] then
			table.insert(state.glow[glow], part)
			state.col[part] = part.Color
		end
	end
	local pedestal = model:FindFirstChild("Pedestal")
	for _, descendant in ipairs(model:GetDescendants()) do
		local glow = descendant:GetAttribute("Glow")
		if typeof(glow) == "string" then
			addGlow(descendant, glow)
		end
	end

	addGlow(lockAssembly:FindFirstChild("CrystalCore"), "crystal")
	addGlow(vault:FindFirstChild("MainBody_Seams"), "seams")
	addGlow(vault:FindFirstChild("Reinforcements_Gems"), "gems")
	addGlow(vault:FindFirstChild("MainBody_Inner"), "inner")
	addGlow(pedestal and pedestal:FindFirstChild("DecorativeBase_Runes"), "runes")
	state.lockLight = vault:FindFirstChild("LockLight", true)
	state.innerLight = vault:FindFirstChild("InnerLight", true)
	state.rise = vault:FindFirstChild("InnerRise", true)
	state.sparks = vault:FindFirstChild("SeamSparks", true)
	state.dust = pedestal and pedestal:FindFirstChild("LandDust", true)
	return state
end

local function restPose()
	return {
		body = CFrame.identity,
		lid = 0,
		lock = CFrame.identity,
		crystal = 0,
		seams = 0,
		gems = 0,
		runes = 0,
		inner = 0,
		rise = 0,
	}
end

local function tilt(degrees: number, degrees2: number): CFrame
	if degrees == 0 and degrees2 == 0 then return CFrame.identity end
	local x = if degrees2 > 0 then -8.6 else 8.6
	local z = if degrees > 0 then 4.95 else -4.95
	return CFrame.new(x, 0, z) * CFrame.Angles(rad(degrees), 0, rad(degrees2)) * CFrame.new(-x, 0, -z)
end

local function hopPose(p: number, state)
	local y, sum, sum2, x = 0, 0, 0, 0
	local product = sstep(0.3, 0.6, p) * (1 - sstep(0.85, 0.97, p))

	if product > 0 then
		sum2 += 1.3 * product * math.sin(p * math.pi * 2 * 9)
		sum += 0.7 * product * math.sin(p * math.pi * 2 * 7 + 1)
		x += 0.04 * product * math.sin(p * math.pi * 2 * 11)
		y += 0.035 * product * math.abs(math.sin(p * math.pi * 2 * 6))
	end

	sum += -1.6 * sstep(0.95, 1.12, p) * (1 - sstep(1.12, 1.3, p))

	if p >= 1.12 and p < 1.6 then
		local v = (p - 1.12) / 0.48
		y += v * 4.6 * (1 - v)
		sum2 += math.sin(math.pi * v) * 2.6
		sum += math.sin(math.pi * v) * 1.1
	elseif p >= 1.6 and p < 1.82 then
		local v = (p - 1.6) / 0.22
		y += v * 0.64 * (1 - v)
		sum2 += math.sin(math.pi * v) * -0.7
	elseif p >= 1.82 and p < 2.25 then
		local v = (p - 1.82) / 0.43
		sum += math.sin(v * math.pi * 3) * 0.45 * (1 - v) ^ 2
	end
	state.body = CFrame.new(x, y, 0) * tilt(sum, sum2)
	state.lid = 3.2 * bump(1.6, 1.84, p) + 1.2 * bump(1.84, 2, p)
	state.crystal = math.max(sstep(0, 0.3, p) * (1 - sstep(1.9, 2.7, p)), 0.9 * bump(2, 2.5, p))
	state.seams = math.max(0.25 * product, 1 - sstep(1.6, 2.5, p)) * (p >= 1.58 and 1 or 0.3)
	state.gems = 0.6 * bump(1.55, 2.3, p)
	state.runes = 0.8 * bump(1.6, 2.4, p)
end

local function rattlePose(p: number, state)
	local y = 0
	y += 0.07 * bump(0.15, 0.32, p)
	local degrees = 0 + -0.5 * bump(0.15, 0.35, p)
	local product = (1 - sstep(0.3, 0.95, p)) * (p > 0.15 and 1 or 0)
	local lid = 3.4 * bump(0.15, 0.34, p)
		+ math.abs(math.sin(p * math.pi * 2 * 6.5)) * 2 * product * (p > 0.32 and 1 or 0)
	local product2 = sstep(1, 1.35, p) * (1 - sstep(1.52, 1.72, p))

	lid += 6 * product2 + 0.45 * product2 * math.sin(p * math.pi * 2 * 14)
	lid += 1.3 * bump(1.72, 1.9, p)
	y += 0.03 * bump(1.7, 1.85, p)
	state.body = CFrame.new(0, y, 0) * tilt(degrees, 0)
	state.lid = lid
	local product3 = (1 - sstep(0.25, 0.95, p)) * (p > 0.17 and 1 or 0)
	state.lock = CFrame.new(0.05 * product3 * math.sin(p * math.pi * 2 * 13), 0.06 * product2, 0)
		* CFrame.Angles(0, 0, rad(3.2 * product3 * math.sin(p * math.pi * 2 * 11)))

	state.crystal = math.max(bump(0.15, 0.7, p), 0.7 * product2)
	state.seams = bump(0.3, 0.85, p)
	state.gems = bump(0.42, 0.95, p)
	state.runes = bump(0.55, 1.15, p)
end

local function openPose(p: number, state)
	state.crystal = math.max(sstep(0, 0.8, p) * (1 - sstep(6.9, 7.8, p)), 0)
	state.seams = sstep(0.4, 1.2, p) * (1 - sstep(5.6, 7.2, p))
	state.runes = sstep(0.6, 1.4, p) * (1 - sstep(5.8, 7.4, p))
	state.gems = sstep(0.5, 1.3, p) * (1 - sstep(5.8, 7.4, p))

	local product = outBack((p - 1.3) / 0.32, 1.2) * (1 - sstep(6.9, 7.4, p))
	local v = 0.05 * bump(1.18, 1.3, p)
	state.lock = CFrame.new(0, v - 0.6 * product, -0.28 * product) * CFrame.Angles(rad(-8 * product), 0, 0)

	local lid = 0
	if p >= 1.6 and p < 2.3 then
		lid = 10 * inQuad((p - 1.6) / 0.7)
	elseif p >= 2.3 and p < 3.4 then
		lid = 10 + 83 * outCubic((p - 2.3) / 1.1)
	elseif p >= 3.4 and p < 5.6 then
		lid = 93 - 3 * sstep(3.4, 3.8, p)
	elseif p >= 5.6 and p < 6.7 then
		lid = 90 * (1 - inCubic((p - 5.6) / 1.1))
	end

	lid += 2.2 * bump(6.7, 6.92, p)
	state.lid = lid
	state.body = tilt(0.5 * bump(6.68, 6.9, p), 0)
	state.inner = sstep(1.8, 2.6, p) * (1 - sstep(5.5, 6.5, p))
	state.rise = if p >= 2.2 and p < 5.6 then 1 else 0
end

local function slotEvent(x: number): (number, number)
	local random = Random.new(x * 7919 + 1301)
	local sum = x * 12.5 + random:NextNumber(0, 2.5)

	local v = (x + (random:NextNumber() < 0.3 and 1 or 0)) % 2 + 1
	return sum, v
end

local function activeSpecial(now: number)
	local start = math.floor(now / 12.5)
	for i = start, start - 1, -1 do
		local v, v2 = slotEvent(i)

		local v3 = if v2 == 1 then 2.7 else 2.4
		if now >= v and now < v + v3 then return v, v2 end
	end
	return nil, nil
end

local color = Color3.fromRGB(205, 255, 215)
local color2 = Color3.fromRGB(170, 255, 185)
local color3 = Color3.fromRGB(255, 236, 160)
local function tint(state, list, color: Color3, alpha: number)
	for _, item in ipairs(list) do
		item.Color = state.col[item]:Lerp(color, alpha)
	end
end
local function apply(state, data, p: number)
	local v = math.sin(p * 1.3) * 0.5 + 0.5
	local v2 = math.max(0, math.sin(p * 0.42)) ^ 8
	local max = math.max(data.crystal, v * 0.18)
	tint(state, state.glow.crystal, color, max * 0.75)
	if state.lockLight then
		state.lockLight.Brightness = v * 0.4 + 0.9 + data.crystal * 2.6
		state.lockLight.Range = data.crystal * 3 + 5
	end
	tint(state, state.glow.seams, color2, math.max(data.seams, v2 * 0.45))
	tint(state, state.glow.gems, color, math.max(data.gems * 0.7, v * 0.12))
	tint(state, state.glow.runes, color2, math.max(data.runes, v2 * 0.3))
	tint(state, state.glow.inner, color3, data.inner)
	if state.innerLight then state.innerLight.Brightness = data.inner * 2 end
	if state.rise then state.rise.Rate = data.rise * 16 end

	local flag = data.body ~= CFrame.identity or data.lid ~= 0 or data.lock ~= CFrame.identity
	if not flag and state.atRest then return end
	local product = state.rootRest * data.body
	local i = 0
	for j, _ in ipairs(state.body) do
		i += 1
		state.cfs[i] = product * state.bodyOff[j]
	end
	local cframe = product * state.hingeRel * CFrame.Angles(rad(data.lid), 0, 0)
	for j in ipairs(state.lid) do
		i += 1
		state.cfs[i] = cframe * state.lidOff[j]
	end
	local product2 = product * state.lockRel * data.lock
	for j in ipairs(state.lock) do
		i += 1
		state.cfs[i] = product2 * state.lockOff[j]
	end
	workspace:BulkMoveTo(state.all, state.cfs, Enum.BulkMoveMode.FireCFrameChanged)
	state.atRest = not flag
end

local set = {}
local function once(text: string, callback)
	if set[text] then return end
	set[text] = true
	callback()
end

local currentCamera = workspace.CurrentCamera
local lastTime = 0
local function findModel(): Instance?
	local map = workspace:FindFirstChild("Map")
	local lobby = map and map:FindFirstChild("Lobby")
	return lobby and lobby:FindFirstChild("CommunityVault")
end

RunService.RenderStepped:Connect(function()
	local now = os.clock()
	if not result or not result.model.Parent then
		result = nil
		if now - lastTime < 1 then return end
		lastTime = now
		local model = findModel()
		if not model then return end
		result = build(model)
		if not result then return end
	end
	local state = result
	currentCamera = workspace.CurrentCamera
	local v = currentCamera and (currentCamera.CFrame.Position - state.rootRest.Position).Magnitude > 170
	local restPose2 = restPose()
	if v then
		if not state.atRest then apply(state, restPose2, 0) end
		if state.rise then state.rise.Rate = 0 end
		return
	end
	local now2 = workspace:GetServerTimeNow()

	local debugPose = RunService:IsStudio() and state.model:GetAttribute("DebugPose")
	if typeof(debugPose) == "string" and debugPose ~= "" then
		local match, match2 = string.match(debugPose, "^(%a+):([%d%.]+)$")
		local v2 = tonumber(match2) or 0
		if match == "hop" then
			hopPose(v2, restPose2)
		elseif match == "rattle" then
			rattlePose(v2, restPose2)
		elseif match == "open" then
			openPose(v2, restPose2)
		end
		apply(state, restPose2, now2)
		return
	end
	local openAt = state.model:GetAttribute("OpenAt")
	local elapsed = if typeof(openAt) == "number" then now2 - openAt else math.huge
	local v2, v3 = activeSpecial(now2)
	if elapsed >= 0 and elapsed < 7.8 then
		openPose(elapsed, restPose2)

		if v2 and openAt > v2 then
			local state2 = restPose()
			if v3 == 1 then
				hopPose(now2 - v2, state2)
			else
				rattlePose(now2 - v2, state2)
			end
			local remaining = 1 - sstep(0, 0.35, elapsed)
			restPose2.body = state2.body:Lerp(restPose2.body, 1 - remaining)
			restPose2.lid += state2.lid * remaining
		end
		local text = "open" .. tostring(openAt)
		if elapsed > 6.68 and elapsed < 7.2 then
			once(text .. "thud", function()
				if state.dust then state.dust:Emit(14) end
			end)
		end
	elseif v2 and (typeof(openAt) ~= "number" or not (v2 < openAt + 7.8) or not (openAt < v2 + 2.7)) then
		local elapsed2 = now2 - v2
		local text = "sp" .. string.format("%.2f", v2)
		if v3 == 1 then
			hopPose(elapsed2, restPose2)
			if elapsed2 > 1.6 and elapsed2 < 2 then
				once(text .. "land", function()
					if state.dust then state.dust:Emit(22) end
					if state.sparks then state.sparks:Emit(14) end
				end)
			end
		else
			rattlePose(elapsed2, restPose2)
			if elapsed2 > 0.15 and elapsed2 < 0.6 then
				once(text .. "hit", function()
					if state.sparks then state.sparks:Emit(6) end
				end)
			end
			if elapsed2 > 1.72 and elapsed2 < 2.1 then
				once(text .. "drop", function()
					if state.sparks then state.sparks:Emit(8) end
				end)
			end
		end
	end
	apply(state, restPose2, now2)
end)

task.spawn(function()
	while true do
		task.wait(60)
		table.clear(set)
	end
end)