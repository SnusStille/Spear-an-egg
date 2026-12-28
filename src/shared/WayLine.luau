local GuiService = game:GetService("GuiService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local newVector3 = Vector3.new

local class = {}
local v
class.__index = class

local function smooth(list)
	local list2 = { list[1] }
	for i = 2, #list - 1 do
		local difference = list[i] - list2[#list2]
		local difference2 = list[i + 1] - list[i]
		if
			difference.Magnitude > 0.5
			and difference2.Magnitude > 0.05
			and difference.Unit:Dot(difference2.Unit) < 0.999
		then
			table.insert(list2, list[i])
		end
	end
	table.insert(list2, list[#list])
	for _ = 1, 3 do
		if #list2 < 3 or #list2 > 60 then
			break
		end
		local list3 = { list2[1] }
		for i = 1, #list2 - 1 do
			if i > 1 then table.insert(list3, list2[i]:Lerp(list2[i + 1], 0.25)) end
			if i < #list2 - 1 then table.insert(list3, list2[i]:Lerp(list2[i + 1], 0.75)) end
		end
		table.insert(list3, list2[#list2])
		list2 = list3
	end
	local result = { list2[1] }
	for i = 2, #list2 do
		local distance = (list2[i] - result[#result]).Magnitude
		if distance > 0.6 or i == #list2 then
			local entry = result[#result]
			local count = math.ceil(distance / 14)
			for j = 1, count do
				table.insert(result, entry:Lerp(list2[i], j / count))
			end
		end
	end
	return result
end

function class:_feet()
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoidRootPart then return nil end
	return humanoidRootPart.Position
		- newVector3(0, humanoidRootPart.Size.Y / 2 + (if humanoid then humanoid.HipHeight else 2), 0)
end

function class:_build(pts)
	for _, beam in ipairs(self.beams) do
		beam.beam.Enabled = false
	end
	local at = {}
	local len = 0

	for i = 1, #pts do
		if i > 1 then len += (pts[i] - pts[i - 1]).Magnitude end
		at[i] = len
	end
	self.pts = pts
	self.at = at
	self.len = len
	local count = math.min(#pts - 1, 40)
	local function side(x)
		local pt = pts[math.max(x - 1, 1)]
		local pt2 = pts[math.min(x + 1, #pts)]
		local vector3 = newVector3(pt2.X - pt.X, 0, pt2.Z - pt.Z)
		return if vector3.Magnitude > 0.01 then vector3.Unit else Vector3.zAxis
	end
	for i = 1, count do
		local beam = self.beams[i]
		if not beam then
			local attachment = Instance.new("Attachment")
			local attachment2 = Instance.new("Attachment")
			attachment.Parent, attachment2.Parent = self.host, self.host
			local beam2 = Instance.new("Beam")
			local wrap = Enum.TextureMode.Wrap
			beam2.Texture = "rbxassetid://129557056852125"
			beam2.TextureMode = wrap
			beam2.TextureLength = 9
			beam2.TextureSpeed = 0
			beam2.FaceCamera = false
			beam2.Segments = 6
			beam2.LightEmission = 0.55
			beam2.LightInfluence = 0
			beam2.Brightness = 1.7
			beam2.Width0 = 7
			beam2.Width1 = 7
			beam2.CurveSize0 = 0
			beam2.CurveSize1 = 0
			beam2.Color = ColorSequence.new(self.color)
			beam2.Attachment0 = attachment
			beam2.Attachment1 = attachment2
			beam2.Enabled = false
			beam2.Parent = self.host
			beam = { beam = beam2, a0 = attachment, a1 = attachment2 }
			self.beams[i] = beam
		end
		local side2 = side(i)
		local side3 = side(i + 1)
		beam.a0.WorldCFrame = CFrame.fromMatrix(
			pts[i + 1] + Vector3.new(0, 0.2, 0),
			-side3,
			(-side3):Cross(Vector3.yAxis)
		)
		beam.a1.WorldCFrame = CFrame.fromMatrix(pts[i] + Vector3.new(0, 0.2, 0), -side2, (-side2):Cross(Vector3.yAxis))
		beam.s0, beam.s1, beam.k0, beam.k1 = at[i], at[i + 1], -1, -1
	end
	self.n = count
end

function class:_ask(feet: Vector3)
	if self.asking then return end
	self.asking = true
	self.askedAt = os.clock()
	task.spawn(function()
		local list
		local success, result = pcall(function()
			local path = PathfindingService:CreatePath({
				AgentRadius = 2.6,
				AgentHeight = 5.5,
				AgentCanJump = true,
				WaypointSpacing = 5,
			})
			path:ComputeAsync(feet + Vector3.yAxis, self.goal + Vector3.yAxis)
			return path
		end)
		if success and result.Status == Enum.PathStatus.Success then
			list = {}
			for _, waypoint in ipairs(result:GetWaypoints()) do
				table.insert(list, waypoint.Position)
			end
		end
		if self.dead then return end
		if not list or #list < 2 then
			list = { feet, newVector3(self.goal.X, feet.Y, self.goal.Z) }
		end
		if (list[1] - list[#list]).Magnitude > 1 then self:_build(smooth(list)) end
		self.asking = false
	end)
end

function class:_where(feet: Vector3)
	local minMagnitude, v = math.huge, 0
	for i = 1, self.n do
		local pt, pt2 = self.pts[i], self.pts[i + 1]
		local vector = newVector3(pt2.X - pt.X, 0, pt2.Z - pt.Z)
		local dot = vector:Dot(vector)
		local clamped
		if dot > 0 then
			clamped = math.clamp(newVector3(feet.X - pt.X, 0, feet.Z - pt.Z):Dot(vector) / dot, 0, 1)
		else
			clamped = 0
		end
		local vector3 = newVector3(feet.X - pt.X - vector.X * clamped, 0, feet.Z - pt.Z - vector.Z * clamped)
		local magnitude = vector3.Magnitude
		if magnitude < minMagnitude then
			minMagnitude = magnitude
			v = self.at[i] + (self.at[i + 1] - self.at[i]) * clamped
		end
	end
	return v, minMagnitude
end

function class:_step(dt: number)
	local feet = self:_feet()
	if not feet then return end
	local now = os.clock()
	local want = if v and v ~= self and not v.dead then 0 else self.want
	self.show += math.clamp(want - self.show, -dt * 1.6, dt * 1.6)
	if self.show <= 0.01 and want <= 0 then
		if self.on then
			self.on = false
			for _, beam in ipairs(self.beams) do
				beam.beam.Enabled = false
			end
		end
		return
	end
	self.on = true
	if self.n == 0 then
		self:_ask(feet)
		return
	end
	local v2, minValue = self:_where(feet)
	if (minValue > 7 or (self.pts[1] - feet).Magnitude > 400) and now - (self.askedAt or 0) > 0.7 then
		self:_ask(feet)
	end
	local reducedMotionEnabled = GuiService.ReducedMotionEnabled
	local v3 = if reducedMotionEnabled then 0 else now * 0.8
	local v4 = v2 + 2.5
	local difference = self.len - (self.stop or 4)
	local function vis(x)
		return math.clamp((x - v4) / 6, 0, 1) * math.clamp((difference - x) / 6, 0, 1) * self.show
	end
	for i = 1, self.n do
		local beam = self.beams[i]
		local midpoint = (beam.s0 + beam.s1) / 2
		local k0 = vis(beam.s0)
		local result = vis(midpoint)
		local k1 = vis(beam.s1)
		local enabled = k0 > 0.01 or result > 0.01 or k1 > 0.01
		if beam.beam.Enabled ~= enabled then beam.beam.Enabled = enabled end
		if enabled then
			if math.abs(k0 - beam.k0) > 0.01 or math.abs(k1 - beam.k1) > 0.01 then
				beam.k0 = k0
				beam.k1 = k1
				beam.beam.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1 - k1),
					NumberSequenceKeypoint.new(0.5, 1 - result),
					NumberSequenceKeypoint.new(1, 1 - k0),
				})
			end
			beam.beam:SetTextureOffset((v3 - beam.s1 / 9) % 1)
		end
	end
end

function class:Strength(want: number)
	self.want = math.clamp(want, 0, 1)
end
function class:Left(): number
	local feet = self:_feet()
	if not feet then return math.huge end
	return newVector3(self.goal.X - feet.X, 0, self.goal.Z - feet.Z).Magnitude
end
function class:Destroy()
	if self.dead then return end
	self.dead = true
	self.conn:Disconnect()
	self.host:Destroy()
end

local WayLine = {}
function WayLine.New(goal: Vector3, options)
	local options2 = options or {}
	local wayLine = Instance.new("Part")
	local cframe = CFrame.new(goal)
	wayLine.Name = "WayLine"
	wayLine.Anchored = true
	wayLine.CanCollide = false
	wayLine.CanQuery = false
	wayLine.CanTouch = false
	wayLine.CastShadow = false
	wayLine.Transparency = 1
	wayLine.Size = Vector3.new(0.2, 0.2, 0.2)
	wayLine.CFrame = cframe
	wayLine.Parent = Workspace:FindFirstChild("Effects") or Workspace
	local self = setmetatable({
		goal = goal,
		host = wayLine,
		beams = {},
		n = 0,
		show = 0,
		want = options2.strength or 1,
		color = options2.color or Color3.fromRGB(255, 214, 104),
		stop = options2.stop,
	}, class)
	v = if options2.quiet and v and not v.dead then v else self
	self.conn = RunService.Heartbeat:Connect(function(dt) self:_step(dt) end)
	return self
end
return WayLine