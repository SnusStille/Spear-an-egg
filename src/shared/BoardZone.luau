local Workspace = game:GetService("Workspace")
local BoardZone = {}

local list = {}
local lastTime = -1_000_000_000
local lastTime2 = -1_000_000_000
local found = false
local function read()
	table.clear(list)
	local map = Workspace:FindFirstChild("Map")
	local lobby = map and map:FindFirstChild("Lobby")
	local leaderboards = lobby and lobby:FindFirstChild("Leaderboards")
	for _, model in ipairs(if leaderboards then leaderboards:GetChildren() else {}) do
		local screen = model:FindFirstChild("Screen", true)
		if model:IsA("Model") and screen and screen:IsA("BasePart") then
			local surfaceGui = screen:FindFirstChildWhichIsA("SurfaceGui", true)
			local vector3 = Vector3.FromNormalId(if surfaceGui then surfaceGui.Face else Enum.NormalId.Front)
			local vector = screen.CFrame:VectorToWorldSpace(vector3)
			vector = Vector3.new(vector.X, 0, vector.Z)
			if vector.Magnitude > 0.1 then
				vector = vector.Unit
				local extentsSize = model:GetExtentsSize()
				table.insert(list, {
					p = screen.Position,
					n = vector,
					r = vector:Cross(Vector3.yAxis),
					w = math.max(math.min(extentsSize.X, extentsSize.Z), math.max(extentsSize.X, extentsSize.Z)) / 2 + 5,
				})
			end
		end
	end
end
function BoardZone.Near()
	local now = os.clock()
	if now - lastTime2 < 0.2 then return found end
	lastTime2 = now
	if now - lastTime > 20 or #list == 0 and now - lastTime > 3 then
		lastTime = now
		read()
	end
	local currentCamera = Workspace.CurrentCamera
	found = false
	if currentCamera then
		local position = currentCamera.CFrame.Position
		for _, item in ipairs(list) do
			if (item.p - position).Magnitude < 85 and (position - item.p):Dot(item.n) > 0 then
				found = true
				break
			end
		end
	end

	return found
end
function BoardZone.Covers(vector3: Vector3): boolean
	if not BoardZone.Near() then return false end
	for _, item in ipairs(list) do
		local vector = vector3 - item.p
		local dot = vector:Dot(item.n)
		if dot > -3 and dot < 26 and math.abs(vector:Dot(item.r)) < item.w then return true end
	end
	return false
end
return BoardZone