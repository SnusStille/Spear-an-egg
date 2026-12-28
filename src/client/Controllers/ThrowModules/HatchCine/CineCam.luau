local Workspace = game:GetService("Workspace")

local CineCam = {}
CineCam.__index = CineCam

function CineCam.new(baseFov: number?)
	local currentCamera = Workspace.CurrentCamera
	local self = setmetatable({}, CineCam)
	self.cam = currentCamera
	self.baseFov = baseFov or 70
	self.pos = currentCamera.CFrame.Position
	self.look = currentCamera.CFrame.Position + currentCamera.CFrame.LookVector * 10
	self.fov = currentCamera.FieldOfView
	self.shakeA, self.shakeUntil, self.shakeDur = 0, 0, 0.3
	self.reduced = false
	pcall(function() self.reduced = UserSettings():GetService("UserGameSettings").ReducedMotion end)
	return self
end

function CineCam:Shake(p: number, shakeDur: number?)
	if p >= 0.25 then
		pcall(function()
			require(game:GetService("ReplicatedStorage").Shared.PadKit).Rumble(
				p >= 0.9 and "boom" or p >= 0.45 and "big" or "hit"
			)
		end)
	end
	local now = os.clock()
	self.shakeA = math.max(if now < self.shakeUntil then self.shakeA else 0, p * (self.reduced and 0.3 or 1))
	self.shakeDur = shakeDur or 0.3
	self.shakeUntil = now + self.shakeDur
end

function CineCam.Corridor(vector: Vector3, vector_2: Vector3): Vector3
	if not (vector_2.Z < 4) or not (math.abs(vector_2.X) < 60) or math.abs(vector.X) <= 33 then
		return vector
	end
	local vector_3 = vector - vector_2
	local magnitude = Vector3.new(vector_3.X, 0, vector_3.Z).Magnitude
	local x = math.clamp(vector.X, -33, 33)
	local x2 = x - vector_2.X
	local z = if vector_3.Z ~= 0 then math.sign(vector_3.Z) else 1
	return Vector3.new(x, vector.Y, vector_2.Z + z * math.sqrt(math.max(magnitude * magnitude - x2 * x2, 0)))
end

function CineCam:Apply(vector3: Vector3, vector: Vector3, p: number?, p2: number, value: number?, y: number?)
	vector3 = CineCam.Corridor(vector3, vector)
	local alpha = 1 - math.exp(-p2 * (value or 7))
	self.pos = self.pos:Lerp(vector3, alpha)
	self.look = self.look:Lerp(vector, alpha)
	self.fov += ((p or self.baseFov) - self.fov) * alpha
	local pos = self.pos
	if y and pos.Y < y then
		pos = Vector3.new(pos.X, y, pos.Z)
		self.pos = pos
	end
	local cframe = CFrame.lookAt(pos, self.look)
	local now = os.clock()
	if now < self.shakeUntil then
		local ratio = (self.shakeUntil - now) / self.shakeDur
		local product = self.shakeA * ratio
		local angle = now * 47
		cframe = cframe
			* CFrame.new(math.sin(angle) * product, math.cos(angle * 1.37) * product, 0)
			* CFrame.Angles(0, 0, math.sin(angle * 0.9) * product * 0.02)
	end
	self.cam.CameraType = Enum.CameraType.Scriptable
	self.cam.CFrame = cframe
	self.cam.FieldOfView = math.clamp(self.fov, 30, 100)
end

function CineCam:Snap(vector: Vector3, look: Vector3, fov: number?)
	self.pos = CineCam.Corridor(vector, look)
	self.look = look
	if fov then self.fov = fov end
end

return CineCam