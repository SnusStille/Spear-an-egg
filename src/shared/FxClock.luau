local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local FxClock = { Current = nil, InTick = false }
local list = {}
local connection
local LocalPlayer = Players.LocalPlayer

local function look(state, seen, currentCamera, position)
	local m = state.m
	if not m.Parent then
		state.gap = 0.2
	else
		local position2 = m:GetPivot().Position
		local v = state.pos and (position2 - state.pos).Magnitude / math.max(0.001, seen - state.seen) or 0
		state.pos = position2
		state.seen = seen
		local character = LocalPlayer and LocalPlayer.Character
		local distance = (position2 - position).Magnitude
		if character and m:IsDescendantOf(character) then
			if
				distance < 14
				or character:GetAttribute("SpearInHand") == true
				or LocalPlayer:GetAttribute("IsThrowing") == true
			then
				state.gap = 1 / 75
			else
				state.gap = 1 / 45
			end
		else
			if distance > 12 then
				local viewportPoint = currentCamera:WorldToViewportPoint(position2)
				local viewportSize = currentCamera.ViewportSize
				local v2, v3 = viewportSize.X * 0.3, viewportSize.Y * 0.35
				if
					viewportPoint.Z < -6
					or viewportPoint.X < -v2
					or viewportPoint.X > viewportSize.X + v2
					or viewportPoint.Y < -v3
					or viewportPoint.Y > viewportSize.Y + v3
				then
					state.gap = 0.2
					return
				end
			end
			if distance < 18 or v > 1 and distance < 60 then
				state.gap = 1 / 62
			elseif distance < 45 then
				state.gap = 1 / 31
			else
				state.gap = 1 / 21
			end
		end
	end
end
local function tick(dt)
	local currentCamera = workspace.CurrentCamera
	if not currentCamera then return end
	local now = os.clock()
	local position = currentCamera.CFrame.Position
	FxClock.InTick = true
	for i = #list, 1, -1 do
		local state = list[i]
		if state.dead then
			list[i] = list[#list]
			list[#list] = nil
		else
			if now >= state.next then
				state.next = now + 0.1 + math.random() * 0.05
				look(state, now, currentCamera, position)
			end
			state.acc += dt
			if state.acc >= state.gap - 0.001 then
				state.acc = math.clamp(state.acc - state.gap, 0, state.gap)
				local elapsed = math.min(now - state.last, 0.25)
				state.last = now
				local success, result = pcall(state.fn, elapsed)
				if not success then
					state.dead = true
					warn("[FxClock]", result)
				end
			end
		end
	end
	FxClock.InTick = false
	if #list == 0 and connection then
		connection:Disconnect()
		connection = nil
	end
end
function FxClock.Connect(onRenderStepped)
	local current = FxClock.Current
	if not current then return RunService.RenderStepped:Connect(onRenderStepped) end
	local state = {
		fn = onRenderStepped,
		m = current,
		acc = math.random() * 0.03,
		gap = 1 / 62,
		next = 0,
		last = os.clock(),
		dead = false,
	}
	table.insert(list, state)
	connection = connection or RunService.RenderStepped:Connect(tick)
	return function() state.dead = true end
end
function FxClock.With(current, callback, ...)
	local fxClockCurrent = FxClock.Current
	FxClock.Current = current
	local list = table.pack(pcall(callback, ...))
	FxClock.Current = fxClockCurrent
	if not list[1] then error(list[2], 0) end
	return table.unpack(list, 2, list.n)
end

function FxClock.Skip3(x: number): boolean
	return not FxClock.InTick and x % 3 ~= 0
end
function FxClock.Count()
	return #list
end
return FxClock