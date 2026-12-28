local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local ThunderBolt = {}

local white = Color3.new(1, 1, 1)

local function basis(vector: Vector3): (Vector3, Vector3)
	local v = if math.abs(vector.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis
	local unit = vector:Cross(v).Unit
	return unit, vector:Cross(unit).Unit
end

local function fractal(vector3: Vector3, vector3_2: Vector3, random, p: number, count: number)
	local difference = vector3_2 - vector3
	local magnitude = difference.Magnitude
	if magnitude < 0.001 then return { vector3, vector3_2 } end
	local unit, unit2 = basis(difference.Unit)
	local v = { vector3, vector3_2 }
	local v2 = magnitude * p
	for _ = 1, count do
		local list = { v[1] }
		for i = 1, #v - 1 do
			local entry, entry2 = v[i], v[i + 1]
			local sum = (entry + entry2) * 0.5
				+ unit * random:NextNumber(-1, 1) * v2
				+ unit2 * random:NextNumber(-1, 1) * v2 * 0.8
			table.insert(list, sum)
			table.insert(list, entry2)
		end
		v = list
		v2 *= 0.52
	end
	return v
end

local function alphaAt(p: number, p2: number): number
	if p < 0 then return 0 end
	if p < 0.045 then return 1 end
	if p < 0.08 then return 0.42 end
	if p < 0.115 then return 1 end
	return math.clamp(1 - (p - 0.115) / math.max(0.05, p2 - 0.115), 0, 1) ^ 1.4
end

function ThunderBolt.Strike(parent, vector3: Vector3, vector3_2: Vector3, options)
	options = options or {}
	local w = math.clamp(options.w or 0.5, 0, 1)
	local lite = options.lite == true
	local dur = options.dur or w * 0.12 + 0.36
	local color = options.color or Color3.fromRGB(190, 220, 255)
	local core = options.core or white
	local random = Random.new(options.seed or math.random(1, 1_000_000))
	local thunderBolt = Instance.new("Part")
	thunderBolt.Name = "ThunderBolt"
	thunderBolt.Anchored = true
	thunderBolt.CanCollide = false
	thunderBolt.CanQuery = false
	thunderBolt.CanTouch = false
	thunderBolt.CastShadow = false
	thunderBolt.Transparency = 1
	thunderBolt.Size = Vector3.new(0.2, 0.2, 0.2)
	thunderBolt.CFrame = CFrame.new()
	thunderBolt.Parent = parent

	local currentCamera = Workspace.CurrentCamera
	if currentCamera then
		local _distance = ((vector3 + vector3_2) * 0.5 - currentCamera.CFrame.Position).Magnitude
	end
	local distance = if currentCamera then (vector3_2 - currentCamera.CFrame.Position).Magnitude else 40
	local product = math.clamp(distance * 0.0058, 0.05, 4) * (w * 0.7 + 0.9)
	local distance2 = (vector3_2 - vector3).Magnitude

	local chains = {}
	local function addChain(pts, p: number, p2: number, layers, delay: number, fade: number, crawl: number)
		local chain = { pts = pts, atts = {}, beams = {}, delay = delay, fade = fade, crawl = crawl, n = #pts }
		for i, worldPosition in ipairs(pts) do
			local attachment = Instance.new("Attachment")
			attachment.WorldPosition = worldPosition
			attachment.Parent = thunderBolt
			chain.atts[i] = attachment
		end
		for _, layer in ipairs(layers) do
			local v, currentCore, lightEmission, zOffset = 1, core, 1, 0.2
			if layer == "glow" then
				v = 3.2
				currentCore = color
				lightEmission = 1
				zOffset = 0.1
			elseif layer == "haze" then
				v = 9
				currentCore = color
				lightEmission = 0.9
				zOffset = 0
			end
			local v2 = if layer == "haze" then 4 else 1
			local v3 = 1
			while v3 < #pts do
				local min = math.min(v3 + v2, #pts)
				local ratio, ratio2 = (v3 - 1) / (#pts - 1), (min - 1) / (#pts - 1)
				local beam = Instance.new("Beam")
				beam.Attachment0, beam.Attachment1 = chain.atts[v3], chain.atts[min]
				beam.FaceCamera = true
				beam.Segments = 1
				beam.LightInfluence = 0
				beam.LightEmission = lightEmission
				beam.Width0 = product * v * (p + (p2 - p) * ratio)
				beam.Width1 = product * v * (p + (p2 - p) * ratio2)
				beam.Color = ColorSequence.new(currentCore)
				beam.Transparency = NumberSequence.new(1)
				beam.ZOffset = zOffset
				beam.Enabled = false
				beam.Parent = thunderBolt
				table.insert(chain.beams, { b = beam, layer = layer })
				v3 = min
			end
		end
		table.insert(chains, chain)
		return chain
	end

	local pts = fractal(vector3, vector3_2, random, 0.11, if lite then 4 else 5)
	addChain(pts, 0.55, 1, if lite then { "core", "glow" } else { "core", "glow", "haze" }, 0, 1, distance2 * 0.006)

	local direction = (vector3_2 - vector3).Unit
	local unit, unit2 = basis(direction)
	local count = if lite then math.floor(w + 1) else math.floor(w * 3 + 2)
	for i = 1, count do
		local value = math.floor(#pts * random:NextNumber(0.12, 0.72)) + 1
		local pt = pts[math.clamp(value, 2, #pts - 1)]
		local distance3 = (vector3_2 - pt).Magnitude
		local sum = unit * random:NextNumber(-1, 1) + unit2 * random:NextNumber(-1, 1)
		local unit3 = if sum.Magnitude > 0.05 then sum.Unit else unit
		local unit4 = (direction * random:NextNumber(0.55, 0.85) + unit3 * random:NextNumber(0.5, 0.9)).Unit
		local product2 = distance3 * random:NextNumber(0.22, 0.42)
		local pts2 = fractal(pt, pt + unit4 * product2, random, 0.16, if lite then 3 else 4)
		local number = random:NextNumber(0.32, 0.48)
		addChain(pts2, number, 0.02, { "core", "glow" }, i * 0.01 + 0.012, 0.75, product2 * 0.008)

		if not lite and w > 0.45 and random:NextNumber() < 0.6 then
			local value2 = math.floor(#pts2 * random:NextNumber(0.3, 0.6)) + 1
			local pt2 = pts2[math.clamp(value2, 2, #pts2 - 1)]
			local unit5 = (unit4 + unit3 * random:NextNumber(-0.6, 0.6) + direction * 0.3).Unit
			local pts3 = fractal(pt2, pt2 + unit5 * product2 * 0.45, random, 0.18, 3)
			addChain(pts3, number * 0.55, 0.01, { "core", "glow" }, i * 0.01 + 0.03, 0.6, product2 * 0.006)
		end
	end

	for i, ground in ipairs(options.grounds or {}) do
		local pt = pts[math.floor(#pts * random:NextNumber(0.5, 0.75)) + 1]
		local pts2 = fractal(pt, ground, random, 0.14, if lite then 3 else 4)
		addChain(pts2, 0.45, 0.22, { "core", "glow" }, 0.02 * i, 0.85, (ground - pt).Magnitude * 0.008)
	end

	local now = os.clock()
	local v = -1
	local v2 = {}
	local renderSteppedConnection
	local function destroy()
		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
		if thunderBolt.Parent then thunderBolt:Destroy() end
	end
	v2.Destroy = destroy
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		if not thunderBolt.Parent then
			destroy()
			return
		end
		if ThunderBolt.Hold then now += dt end
		local v3 = os.clock() - now
		if ThunderBolt.Hold then v3 = math.max(v3, 0.03) end
		if v3 > dur + 0.1 then
			destroy()
			return
		end

		local flag = v3 < 0.22 and math.floor(v3 / 0.055) ~= v
		if flag then v = math.floor(v3 / 0.055) end
		for _, chain in ipairs(chains) do
			local al = alphaAt(v3 - chain.delay, dur * chain.fade)
			if flag and chain.crawl > 0 then
				for i = 2, chain.n - 1 do
					local pt = chain.pts[i]
					chain.atts[i].WorldPosition = pt
						+ Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1), random:NextNumber(-1, 1))
							* chain.crawl
				end
			end
			if al ~= chain.al then
				chain.al = al
				local enabled = al > 0.01
				local numberSequence = NumberSequence.new(1 - al)
				local numberSequence2 = NumberSequence.new(1 - al * 0.55)
				local numberSequence3 = NumberSequence.new(1 - al * 0.2)
				for _, beam in ipairs(chain.beams) do
					beam.b.Enabled = enabled
					if enabled then
						beam.b.Transparency = if beam.layer == "core" then numberSequence
							elseif beam.layer == "glow" then numberSequence2
							else numberSequence3
					end
				end
			end
		end
	end)
	return v2
end

return ThunderBolt