local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local parent = script.Parent
local CombatFx = require(parent.Parent:WaitForChild("CombatFx"))
local StrikeFx = require(parent:WaitForChild("StrikeFx"))
local NS = StrikeFx.NS
local newVector3, newCFrame, newColor3 = Vector3.new, CFrame.new, Color3.new
local color3 = newColor3(1, 1, 1)
local color3_2 = newColor3(0, 0, 0)
local TEX = CombatFx.TEX
local random = Random.new()
local clamp, sin, cos = math.clamp, math.sin, math.cos
local rad = math.rad

local function seg(p, p2, p3): number
	return (clamp((p - p2) / (p3 - p2), 0, 1))
end
local function smooth(value)
	value = clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function outc(value: number): number
	return 1 - (1 - clamp(value, 0, 1)) ^ 3
end
local function backOut(value)
	value = clamp(value, 0, 1)
	return 1 + 2.7 * (value - 1) ^ 3 + 1.7 * (value - 1) ^ 2
end
local function part(parent, size, options)
	local part2 = Instance.new("Part")
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.CastShadow = false
	local surfaceTypeSmooth, smooth2 = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part2.TopSurface = surfaceTypeSmooth
	part2.BottomSurface = smooth2
	part2.Size = size
	for k, option in pairs(options or {}) do
		part2[k] = option
	end
	part2.Parent = parent
	return part2
end

local HuntHole = require(script.Parent:WaitForChild("HuntHole"))
local kinds = {
	Meadow = "thorn",
	Forest = "thorn",
	Jungle = "thorn",
	Desert = "bone",
	Savanna = "bone",
	Primeval = "bone",
	JadeRuins = "bone",
	Volcano = "fire",
	Wasteland = "fire",
	Lagoon = "spout",
	Abyss = "spout",
	Frostpeak = "ice",
	Umbral = "ice",
	ShatteredReality = "ice",
	Paradise = "light",
	Celestial = "light",
}

return function(state)
	local new = state.new
	local step = state.step
	local destroy = state.destroy
	local world = state.world
	local arrive = state.arrive
	local catch = state.catch
	local diveGo = state.diveGo
	local stomp = state.stomp
	local crackStart = state.crackStart
	local refuse = state.refuse
	local tension = state.tension
	local eclipse = state.eclipse

	function state.new(p)
		local object = new(p)
		object.lessMotion = GuiService.ReducedMotionEnabled
		local huntGrade = Instance.new("ColorCorrectionEffect")
		huntGrade.Name = "HuntGrade"
		huntGrade.Parent = Workspace.CurrentCamera
		object.cc = huntGrade
		object.g = { color3, 0.08, 0.06, 0, 6 }

		object.wake.t.Texture, object.wake.t.LightEmission = TEX.Taper, 0.8
		object.wake.t.WidthScale = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.18, 1),
			NumberSequenceKeypoint.new(1, 0.1),
		})
		object.wake.t.Brightness, object.wakeCore.t.Brightness, object.blade.t.Brightness = 2, 3, 2.5

		object.helix = {}
		for i = 1, 3 do
			local part2 = part(object.folder, Vector3.new(0.1, 0.1, 0.1), { Transparency = 1, Name = "Helix" })
			local attachment = Instance.new("Attachment")
			local attachment2 = Instance.new("Attachment")
			attachment.Position = Vector3.new(0, 0.26, 0)
			attachment2.Position = Vector3.new(0, -0.26, 0)
			attachment.Parent = part2
			attachment2.Parent = part2
			local trail = Instance.new("Trail")
			trail.Attachment0 = attachment
			trail.Attachment1 = attachment2
			trail.FaceCamera = true
			trail.LightEmission = 1
			trail.LightInfluence = 0
			trail.Lifetime = 0.32
			trail.MinLength = 0.05
			trail.WidthScale, trail.Transparency, trail.Enabled = NumberSequence.new(1, 0), NS({
				{ 0, 0 },
				{ 0.6, 0.4 },
				{ 1, 1 },
			}), false
			trail.Brightness = 2.5
			trail.Parent = part2
			object.helix[i] = { p = part2, t = trail }
		end

		local windP = part(object.folder, Vector3.new(16, 14, 1), { Transparency = 1, Name = "Wind" })
		local particleEmitter = Instance.new("ParticleEmitter")
		local streak = TEX.Streak
		local rate = if object.high then 80 else 36
		particleEmitter.Texture = streak
		particleEmitter.LightEmission = 0.8
		particleEmitter.LightInfluence = 0
		particleEmitter.Rate = rate
		particleEmitter.Enabled = false
		particleEmitter.EmissionDirection, particleEmitter.Shape, particleEmitter.ShapeStyle = Enum.NormalId.Front, Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
		particleEmitter.Speed, particleEmitter.Lifetime, particleEmitter.Orientation = NumberRange.new(95, 140), NumberRange.new(0.2, 0.3), Enum.ParticleOrientation.VelocityParallel
		particleEmitter.Size, particleEmitter.Squash = NS({ { 0, 0.5 }, { 0.5, 0.9 }, { 1, 0.4 } }), NumberSequence.new(1.6)
		particleEmitter.Transparency = NS({ { 0, 1 }, { 0.25, 0.45 }, { 0.8, 0.6 }, { 1, 1 } })
		particleEmitter.Parent = windP
		object.windP = windP
		object.windE = particleEmitter
		object.bolts = {}

		local spearLine = Instance.new("Highlight")
		local occluded = Enum.HighlightDepthMode.Occluded
		local model = p.ctx.spear.model
		spearLine.Name = "SpearLine"
		spearLine.FillTransparency = 1
		spearLine.OutlineTransparency = 1
		spearLine.DepthMode = occluded
		spearLine.Adornee = model
		spearLine.OutlineColor = color3
		spearLine.Parent = object.folder
		object.spearLine = spearLine

		object.hole = HuntHole.new(object.folder, object.high)
		local cframe = Workspace.CurrentCamera.CFrame
		object.hole:Step(0, {
			at = cframe.Position + Vector3.new(0, -4000, -60),
			r = 10,
			cam = cframe + Vector3.new(0, -4000, 0),
			col = object.col,
		})
		object.hole:Hide()
		return object
	end
	function state:destroy()
		if self.cc then self.cc:Destroy() end
		destroy(self)
	end

	local slabs = state.slabs
	function state:slabs(p, vector, p2, p3, p4, p5, p6, value, p7)
		if self.ctx.class == "heavy" then
			p5 *= 1.25
			value = (value or 1) * 1.22
			p4 *= 1.12
		end
		return slabs(self, p, vector, p2, p3, p4, p5, p6, value, p7)
	end
	function state:grade(color: Color3, p: number, p2: number, p3: number, value: number?)
		self.g = { color, p, p2, p3, value or 7 }
	end
	function state:pop(brightness: number)
		if self.lessMotion then brightness *= 0.3 end
		self.cc.Brightness = brightness
		self.cc.Contrast = math.max(self.cc.Contrast, brightness * 1.4)
	end
	function state:speed(lineA: number, lineHold: number?)
		if self.lessMotion then lineA *= 0.4 end
		self.lineA = lineA
		self.lineHold = lineHold or 0
	end
	function state:gust(windT: number, windD: Vector3)
		self.windT = windT
		self.windD = windD
	end
	function state:wind3(hxT: number, hxR: number, hxOf: string)
		self.hxT = hxT
		self.hxR = hxR
		self.hxOf = hxOf
	end

	function state:ring(
		position: Vector3,
		vector3: Vector3,
		p: number,
		p2: number,
		p3: number,
		color: Color3?,
		value: number?,
		p4: number?
	)
		self.ringPool = self.ringPool or {}
		local v = table.remove(self.ringPool)
		if not v then
			v = {
				p = part(self.folder, Vector3.new(1, 1, 0.05), {
					Transparency = 1,
					Name = "Shock",
					CFrame = newCFrame(0, -500, 0),
				}),
				st = {},
				sg = {},
			}
			for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
				local surfaceGui = Instance.new("SurfaceGui")
				local fixedSize = Enum.SurfaceGuiSizingMode.FixedSize
				local vector2 = Vector2.new(500, 500)
				surfaceGui.Face = face
				surfaceGui.SizingMode = fixedSize
				surfaceGui.CanvasSize = vector2
				surfaceGui.LightInfluence = 0
				surfaceGui.Brightness = 2
				surfaceGui.Parent = v.p
				local frame = Instance.new("Frame")
				frame.BackgroundTransparency, frame.AnchorPoint, frame.Position, frame.Size = 1, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.86, 0.86)
				local uiCorner = Instance.new("UICorner")
				uiCorner.CornerRadius = UDim.new(0.5, 0)
				uiCorner.Parent = frame
				local uiStroke = Instance.new("UIStroke")
				uiStroke.Thickness = 0
				uiStroke.Transparency = 1
				uiStroke.Parent = frame
				frame.Parent = surfaceGui
				table.insert(v.st, uiStroke)
				table.insert(v.sg, surfaceGui)
			end
		end
		local cframe = CFrame.lookAt(
			position,
			position + vector3,
			if math.abs(vector3.Unit.Y) > 0.95 then Vector3.xAxis else Vector3.yAxis
		)
		for _, v2 in ipairs(v.st) do
			v2.Color = color or color3
		end
		local v2 = value or 0.9
		CombatFx.Run(p3, function(_, p5)
			local remaining = 1 - (1 - p5) ^ 3
			local sum = p + (p2 - p) * remaining
			v.p.Size = newVector3(sum / 0.43, sum / 0.43, 0.05)
			v.p.CFrame = cframe
			local thickness = 34 * (1 - p5) ^ 1.35 * math.min(1, 2.4 / math.max(0.6, sum) + 0.35)
			for _, v3 in ipairs(v.st) do
				v3.Thickness = thickness
				v3.Transparency = 1 - v2 * math.min(1, (1 - p5) * 2.2)
			end
		end, function()
			v.p.CFrame = newCFrame(0, -500, 0)
			table.insert(self.ringPool, v)
		end, p4)
	end

	function state:ink(at: Vector3, dur: number, col: Color3, back: number?)
		if self.lessMotion then
			self:pop(0.25)
			return
		end
		local i = self.I
		if not i then
			i = { rays = {}, hl = {} }
			i.p = part(self.folder, Vector3.new(1, 1, 0.1), {
				Material = Enum.Material.Neon,
				Color = color3,
				Name = "Ink",
				CFrame = newCFrame(0, -600, 0),
			})
			for j = 1, 26 do
				i.rays[j] = {
					p = part(self.folder, Vector3.new(1, 1, 0.1), {
						Material = Enum.Material.Neon,
						Color = color3_2,
						Name = "InkRay",
						CFrame = newCFrame(0, -600, 0),
					}),
				}
			end
			for _, adornee in ipairs({ self.ctx.actor.model, self.ctx.spear.model }) do
				local highlight = Instance.new("Highlight")
				highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				highlight.FillTransparency = 0
				highlight.OutlineTransparency = 0
				highlight.Enabled = false
				highlight.Adornee = adornee
				highlight.Parent = self.folder
				table.insert(i.hl, highlight)
			end
			self.I = i
		end
		i.t = 0
		i.dur = dur
		i.at = at
		i.col = col
		i.back = back or 9
		i.on = true
		for j, ray in ipairs(i.rays) do
			ray.a = j / 26 * math.pi * 2 + random:NextNumber(-0.11, 0.11)
			ray.r = random:NextNumber(0.16, 0.34)
			ray.w = random:NextNumber(0.003, 0.016) * (j % 4 == 0 and 1.8 or 1)
		end
		self.spearLine.Enabled = false
		for _, v in ipairs(i.hl) do
			v.Enabled = true
		end
	end
	function state:_ink(amount: number)
		local i = self.I
		if not i or not i.on then return end
		i.t += amount
		local ratio = i.t / i.dur
		if ratio >= 1 then
			i.on = false
			i.p.CFrame = newCFrame(0, -600, 0)
			for _, ray in ipairs(i.rays) do
				ray.p.CFrame = newCFrame(0, -600, 0)
			end
			for _, v in ipairs(i.hl) do
				v.Enabled = false
			end
			self.spearLine.Enabled = true
			self.cc.Saturation, self.cc.Contrast = self.g[2], self.g[3] + 0.25
			return
		end
		local flag = ratio > 0.45
		local color = if flag then i.col:Lerp(color3, 0.35) else color3_2
		i.p.Color = if flag then i.col:Lerp(color3_2, 0.9) else color3
		for _, v in ipairs(i.hl) do
			local outlineColor = if flag then i.col else color3_2
			v.FillColor = if flag then color3 else color3_2
			v.OutlineColor = outlineColor
		end
		local cc, cc2, cc3 = self.cc, self.cc, self.cc
		cc.Saturation = if flag then 0 else -1
		cc2.Contrast = 0.5
		cc3.Brightness = 0
		local currentCamera = Workspace.CurrentCamera
		local position = currentCamera.CFrame.Position
		local difference = i.at - position
		local sum = difference.Magnitude + i.back
		local position2 = position + difference.Unit * sum
		local product = 3.8
			* sum
			* math.tan(rad(currentCamera.FieldOfView) / 2)
			* math.max(1, currentCamera.ViewportSize.X / currentCamera.ViewportSize.Y)
		local cframe = CFrame.lookAt(position2, position)
		local p, p2 = i.p, i.p
		p.Size = newVector3(product, product, 0.1)
		p2.CFrame = cframe
		for _, ray in ipairs(i.rays) do
			local v, v2 = product * ray.r * 0.36, product * 0.7
			ray.p.Color = color
			ray.p.Size = newVector3(v2 - v, product * ray.w * 0.7, 0.1)
			ray.p.CFrame = cframe * CFrame.Angles(0, 0, ray.a) * newCFrame((v + v2) / 2, 0, -0.35)
		end
	end

	function state:bolt(vector3: Vector3, vector3_2: Vector3, options)
		options = options or {}
		local n = options.n or 7
		local distance = (vector3_2 - vector3).Magnitude
		local product, w = distance * (options.amp or 0.08), options.w or 0.2
		local col = options.col or self.col
		local bolts = {}
		for i = 1, n do
			local bolt = table.remove(self.bolts) or part(self.folder, Vector3.new(0.1, 0.1, 0.1), {
				Material = Enum.Material.Neon,
				Name = "Bolt",
			})
			bolt.Color = CombatFx.Toned(col, 0.9):Lerp(color3, if i % 3 == 0 then 0.55 else 0.25)
			bolts[i] = bolt
		end
		local function shape(x: number)
			local currentVector3 = vector3
			for i = 1, n do
				local vector
				if i == n then
					vector = vector3_2
				else
					vector = vector3:Lerp(vector3_2, i / n)
						+ random:NextUnitVector() * product * random:NextNumber(0.4, 1)
				end
				local distance = (vector - currentVector3).Magnitude
				local product2 = w * x * (1.15 - i * 0.5 / n)
				bolts[i].Size = newVector3(product2, product2, distance + product2 * 0.4)
				bolts[i].CFrame = CFrame.lookAt((currentVector3 + vector) / 2, vector + Vector3.new(0, 0.001, 0))
				bolts[i].Transparency = 0
				currentVector3 = vector
			end
		end
		local lastValue = -1
		local life = options.life or 0.2
		CombatFx.Run(life, function(p, p2)
			local rounded = math.floor(p / 0.055)
			if rounded ~= lastValue then
				lastValue = rounded
				shape((1 - 0.65 * p2) * random:NextNumber(0.75, 1.25))
			end
		end, function()
			for _, bolt in ipairs(bolts) do
				bolt.CFrame = newCFrame(0, -400, 0)
				bolt.Transparency = 1
				table.insert(self.bolts, bolt)
			end
		end, options.delay)
	end

	function state:trench(position: Vector3, count: number)
		for i = 1, count do
			local z = position.Z - 4 - i * 8.5
			local y = math.max(0, -z - 9) * 0.16326 + 8
			local v = i * 0.026 + 0.02
			for _, v2 in ipairs({ -1, 1 }) do
				if self.high or (i + v2) % 2 == 0 then
					self:slabs(
						newVector3(position.X + v2 * random:NextNumber(4, 6), y, z),
						Vector3.yAxis,
						3,
						0.4,
						3.4,
						i * 0.25 + 3.6,
						1.6,
						i * 0.12 + 2.5,
						v
					)
				end
			end
			local part2 = part(self.folder, Vector3.new(1, 0.2, 9), {
				Material = Enum.Material.Neon,
				Color = CombatFx.Toned(self.col, 0.9),
				Transparency = 1,
				CFrame = newCFrame(0, -400, 0),
			})
			local position2 = newVector3(position.X + random:NextNumber(-0.8, 0.8), y + 0.15, z + 4.5)
			local cframe = CFrame.lookAt(
				position2,
				position2 + newVector3(random:NextNumber(-0.12, 0.12), if z < -14 then 0.16326 else 0, -1)
			)
			CombatFx.Run(1.5, function(a, b)
				local outc2 = outc(seg(a, 0, 0.05))
				part2.Transparency = 0
				part2.Size = newVector3(
					math.max(0.05, (i * 0.1 + 1.9) * (1 - smooth(seg(b, 0.25, 1)))),
					0.2,
					9.6 * outc2
				)
				part2.CFrame = cframe * newCFrame(0, 0, -4.8 * outc2)
			end, function() part2:Destroy() end, v)
		end
	end

	function state:pillar(
		vector3: Vector3,
		vector: Vector3,
		p: number,
		p2: number,
		color: Color3,
		p3: number,
		p4: number?
	)
		local instances = {
			part(self.folder, Vector3.new(0.1, 0.1, 0.1), {
				Material = Enum.Material.Neon,
				Color = color3,
				Transparency = 1,
			}),
			part(self.folder, Vector3.new(0.1, 0.1, 0.1), {
				Material = Enum.Material.Neon,
				Color = CombatFx.Toned(color, 0.9),
				Transparency = 1,
			}),
			part(self.folder, Vector3.new(0.1, 0.1, 0.1), {
				Material = Enum.Material.Neon,
				Color = CombatFx.Toned(color, 0.8),
				Transparency = 1,
			}),
		}
		local list = { 0.42, 0.75, 1.15 }
		local list2 = { 0, 0.5, 0.78 }
		local cframe = CFrame.fromMatrix(vector3, vector:Cross(Vector3.zAxis).Unit, vector)
		CombatFx.Run(p3, function(_, p5)
			local y = p2 * outc(p5 / 0.12)
			local product = backOut(p5 / 0.14) * (1 - smooth(seg(p5, 0.4, 1)) ^ 0.8)
			for i, instance in ipairs(instances) do
				local clamped = math.max(0.03, p * list[i] * product * (sin(p5 * 90 + i) * 0.05 + 1))
				instance.Transparency = list2[i] + (1 - list2[i]) * smooth(seg(p5, 0.7, 1))
				instance.Size = newVector3(clamped, y, clamped)
				instance.CFrame = cframe * CFrame.Angles(0, rad(20 + i * 15 + p5 * 60), 0) * newCFrame(0, y / 2, 0)
			end
		end, function()
			for _, instance in ipairs(instances) do
				instance:Destroy()
			end
		end, p4)
	end

	function state:erupt(world, z: number)
		local kind = kinds[world.id or ""] or "bone"
		local color = world.color
		local count = if self.high then 16 else 8
		for i = 1, count do
			local v
			if i % 5 ~= 0 then
				v = -random:NextNumber(5, 18)
			elseif i > 6 then
				v = random:NextNumber(8, 15)
			else
				v = -random:NextNumber(18, 27)
			end
			local z2 = z - 2 - i * 5 + random:NextNumber(-1.6, 1.6)
			local position = newVector3(world.cf.X + v, world.cf.Y + (world.cf.Z - z2) * 0.16326, z2)
			local product = random:NextNumber(6, 11) * (i * 0.9 / count + 0.85)
			local v2 = i * 0.03 + 0.02
			if kind == "fire" or kind == "spout" or kind == "light" then
				self:pillar(
					position - Vector3.yAxis,
					Vector3.yAxis,
					product * (kind == "light" and 0.13 or 0.24),
					product * (kind == "light" and 3.4 or 1.7),
					color,
					random:NextNumber(0.6, 0.95),
					v2
				)
				if i % 2 == 0 then
					task.delay(i * 0.03, function()
						if self.show.dead then return end
						CombatFx.Shards(position, Vector3.yAxis, if self.high then 4 else 2, {
							size = Vector3.one * (product * 0.08),
							speed = { 26, 54 },
							spread = 0.35,
							colors = { color, color:Lerp(color3, 0.5), color:Lerp(color3_2, 0.4) },
							neon = 0.7,
							life = { 0.6, 1 },
						})
					end)
				end
			else
				local product2 = product * (kind == "thorn" and 0.16 or 0.23)
				local color2
				if kind == "ice" then
					color2 = color:Lerp(color3, 0.45)
				elseif kind == "bone" then
					color2 = color:Lerp(Color3.fromRGB(206, 196, 170), 0.6)
				else
					color2 = color:Lerp(color3_2, 0.5)
				end
				local part2 = part(self.folder, newVector3(product2, product * 0.66, product2), {
					Color = color2:Lerp(color3_2, 0.18),
					Transparency = if kind == "ice" then 0.12 else 0,
					CastShadow = true,
				})
				local part3 = part(self.folder, newVector3(product2 * 0.64, product * 0.46, product2 * 0.64), {
					Color = color2,
					Transparency = if kind == "ice" then 0.12 else 0,
				})
				local part4 = part(self.folder, newVector3(product2 * 0.34, product * 0.24, product2 * 0.34), {
					Color = CombatFx.Toned(color, 0.85),
					Material = Enum.Material.Neon,
				})
				local cframe = newCFrame(position)
					* CFrame.Angles(
						rad(-random:NextNumber(8, 34)),
						random:NextNumber(0, 1.5),
						rad((v < 0 and 1 or -1) * random:NextNumber(2, 26))
					)
				for _, v3 in ipairs({ part2, part3, part4 }) do
					v3.CFrame = newCFrame(0, -400, 0)
				end
				CombatFx.Run(1.25 + random:NextNumber(0, 0.3), function(a, b)
					local v = product * (backOut(seg(a, 0, 0.17)) - 1 - 1.15 * smooth(seg(b, 0.6, 1))) - 0.4
					part2.CFrame = cframe * newCFrame(0, product * 0.33 + v, 0)
					part3.CFrame = cframe * newCFrame(0, product * 0.72 + v, 0) * CFrame.Angles(0, 0.4, 0)
					part4.CFrame = cframe * newCFrame(0, product * 1 + v, 0) * CFrame.Angles(0, 0.8, 0)
				end, function()
					part2:Destroy()
					part3:Destroy()
					part4:Destroy()
				end, v2)
			end
		end
	end

	function state:hit(pos: Vector3, out: Vector3, dir: Vector3, color: Color3, p: number, flag: boolean?)
		CombatFx.Impact({
			pos = pos,
			out = out,
			dir = dir,
			color = color,
			light = color3,
			k = p,
			class = "heavy",
			quiet = true,
		})
		if not flag then
			CombatFx.Shards(pos, out, math.floor(p * 6 + 8), {
				size = Vector3.one * (p * 0.09 + 0.26),
				speed = { 16, p * 8 + 34 },
				spread = 0.75,
				colors = { color, color3, color:Lerp(color3, 0.4) },
				neon = 0.7,
				life = { 0.45, 1 },
			})
		end
		self:flash(pos + out * 1.5, color:Lerp(color3, 0.3), p * 6 + 26, p * 2 + 5, 0.45)
	end

	function state:eclipse(vector3: Vector3, vector3_2: Vector3, p: number, col0: Color3, p2: number)
		local eclipse2 = eclipse(self, vector3, vector3_2, p, col0, p2)
		eclipse2.col0 = col0
		eclipse2.disc.BackgroundColor3 = color3_2
		eclipse2.stroke.Transparency = 1
		eclipse2.star.Visible = false
		eclipse2.g1.ImageTransparency, eclipse2.g2.ImageTransparency = 0.82, 1
		for _, ray in ipairs(eclipse2.rays) do
			ray.Visible = false
		end
		if not self.hole then self.hole = HuntHole.new(self.folder, self.high) end
		self.hole.N, self.hole.key, self.hole.age = nil, nil, 0
		return eclipse2
	end

	function state:halo(track, r: number, col0: Color3, behind: number?)
		local eclipse = self:eclipse(track(), Workspace.CurrentCamera.CFrame.Position, r, col0, behind or 60)
		eclipse.track = track
		eclipse.r = r
		eclipse.behind = behind or 60

		local imageLabel = Instance.new("ImageLabel")
		local glow = TEX.Glow
		local vector2 = Vector2.new(0.5, 0.5)
		local udim = UDim2.fromScale(0.5, 0.52)
		local udim_2 = UDim2.fromScale(1.1, 1.1)
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = glow
		imageLabel.ImageTransparency = 1
		imageLabel.AnchorPoint = vector2
		imageLabel.Position = udim
		imageLabel.Size = udim_2
		imageLabel.Parent = eclipse.disc
		eclipse.inner = imageLabel
		return eclipse
	end

	function state:crater(vector3: Vector3, p: number)
		local upVector = self.show.tl.SS.UpVector
		local v = p * 0.62 + 2.5
		for i = 1, 2 do
			local count = if self.high then i * 5 + 13 else i * 2 + 9
			for j = 1, count do
				local angle = (j + random:NextNumber(-0.3, 0.3)) / count * math.pi * 2
				local target = newVector3(cos(angle), 0, (sin(angle)))
				target = (target - upVector * target:Dot(upVector)).Unit
				local sum = v * ((i - 1) * 0.42 + 0.85) + random:NextNumber(-0.8, 0.8)

				local position = self.ctx.actor.cf.LowerTorso.Position
				local dot = target:Dot(self.show.tl.SS.LookVector)
				local distance = (vector3 + target * sum - newVector3(position.X, vector3.Y, position.Z)).Magnitude
				if distance < 5 then
					continue
				end
				local product = (p / 14) ^ 0.5 * (i == 1 and 1.5 or 1) * (1 - math.max(0, dot) * 0.5)
				local size = newVector3(
					random:NextNumber(1.6, 3),
					random:NextNumber(0.9, 1.6),
					random:NextNumber(1.4, 2.6)
				)
					* product
				local _, v2, materialVariant = self:floor(vector3 + target * sum)
				local part2 = part(self.folder, size, {
					Color = v2:Lerp(if j % 2 == 0 then color3_2 else color3, 0.08),
					Material = Enum.Material.Plastic,
					MaterialVariant = materialVariant,
					CastShadow = true,
					CFrame = newCFrame(0, -400, 0),
				})
				local cframe = CFrame.lookAt(Vector3.zero, target, upVector)
					* CFrame.Angles(
						rad((random:NextNumber(20, 46))),
						random:NextNumber(-0.3, 0.3),
						random:NextNumber(-0.2, 0.2)
					)
				CombatFx.Run(0.4, function(_, value)
					part2.CFrame = cframe + vector3 + target * sum + upVector * (size.Y * (-0.8 + 1 * backOut(value)))
				end, nil, random:NextNumber(0, 0.12))
				if j % 3 == 0 then
					local part3 = part(self.folder, newVector3(0.35, 0.12, v * 0.5), {
						Material = Enum.Material.Neon,
						Color = CombatFx.Toned(self.ecl and self.ecl.col or self.col, 0.9),
						CFrame = newCFrame(0, -400, 0),
					})
					CombatFx.Run(0.5, function(_, value)
						part3.Size = newVector3(0.4 * value, 0.12, v * 0.6 * outc(value))
						part3.CFrame = CFrame.lookAt(vector3 + target * (v * 0.55), vector3 + target * v * 2, upVector)
							+ upVector * 0.1
					end, nil, 0.05)
				end
			end
		end
	end

	function state:tension()
		tension(self)
		self:grade(Color3.fromRGB(226, 214, 255), 0.12, 0.14, -0.05, 4)
		self.arc = { t = 0.4, every = 0.09, kind = "floor" }
	end
	function state:leap(p)
		self.arc = nil
		self.pull.Enabled = false
		self:dropFloat(Vector3.yAxis)
		self:slabs(p.at, Vector3.yAxis, 18, 1.6, 6.5, 2.4, 1.3, 1.3)
		self:slabs(p.at, Vector3.yAxis, 10, 6, 10, 1.1, 1.1, 0.9, 0.05)
		self:ring(p.at + Vector3.new(0, 0.15, 0), Vector3.yAxis, 0.6, 15, 0.6, color3, 1)
		self:ring(p.at + Vector3.new(0, 0.3, 0), Vector3.yAxis, 0.4, 9, 0.5, self.col, 0.95, 0.05)
		self:pillar(p.at, Vector3.yAxis, 1.7, 30, self.col, 0.34)
		for i = 1, 6 do
			local angle = i / 6 * math.pi * 2 + random:NextNumber(-0.3, 0.3)
			self:bolt(
				p.at + Vector3.new(0, 0.3, 0),
				p.at + newVector3(cos(angle), 0.05, (sin(angle))) * random:NextNumber(8, 13),
				{ col = self.col, w = 0.24, life = 0.24 }
			)
		end
		self.sf:Landing(p.at, select(2, self:floor(p.at)), 2.6)
		self:flash(p.at + Vector3.new(0, 2, 0), self.col, 34, 8, 0.4)
		self:wind3(0.5, 1.7, "body")
		self:ghosts(0.34, 0.045)
		self:speed(0.7, 0.12)
		self:pop(0.16)
	end
	function state:apex(p)
		self:eclipse(p.hold, p.cam, 17, Color3.fromRGB(196, 130, 255):Lerp(self.ctx.dest.color, 0.55), 80)
		self:grade(Color3.fromRGB(238, 224, 255), 0.16, 0.14, 0, 8)
	end
	function state:bow()
		self.pull.Enabled = true
		self.pull.Rate = if self.high then 110 else 50
		self.pull.Color = ColorSequence.new(self.col, color3)
		self.arc = { t = 0.72, every = 0.075, kind = "sky" }
		self:grade(Color3.fromRGB(214, 200, 255), 0.05, 0.22, -0.1, 5)
	end
	function state:release(data)
		self.pull.Enabled, self.arc = false, nil
		local dir = data.dir
		local position = data.shaft.Position + dir * 3
		self:dropFloat(dir)
		self.wakeOn, self.wakeWide = true, true
		self:ink(position, 0.13, self.col)
		self:hit(position, dir, -dir, self.col, 1.6, true)
		for i = 0, 5 do
			self:ring(
				position + dir * (i * 7),
				dir,
				0.8,
				6.4 - i * 0.55,
				i * 0.05 + 0.46,
				if i % 2 == 0 then color3 else self.col,
				0.95 - i * 0.08,
				i * 0.035 + 0.1
			)
		end
		self:wind3(0.45, 0.6, "spear")
		self:grade(color3, 0.14, 0.1, 0.02, 9)
		self:speed(1, 0.3)
		if not data.air then
			local floor, v = self:floor((self.ctx.S0 * newCFrame(0, 1, -4)).Position)
			self.sf:groundPuffs(floor, 1.2, 9, v:Lerp(color3, 0.4), 1.6, { v0 = 8, v1 = 13, s1 = 2.4 })
			self:trench(self.ctx.S0.Position, 16)
		end
	end
	function state:laneShot()
		self:trench(self.ctx.S0.Position, if self.high then 18 else 10)
		self:gust(0.8, -Vector3.zAxis)
	end
	function state:launch(data)
		if data.air then
			for i = 0, 2 do
				self:ring(
					data.at - data.dir * (i * 1.4),
					data.dir,
					0.6,
					8 - i * 1.5,
					0.45,
					if i == 1 then self.col else color3,
					1,
					i * 0.04
				)
			end
			self:hit(data.at, -data.dir, data.dir, self.col, 1.6)
		else
			local floor, v = self:floor(data.at)
			self:slabs(floor, Vector3.yAxis, 14, 1.5, 5.2, 1.7, 1.2, 1.15)
			self:ring(floor + Vector3.new(0, 0.15, 0), Vector3.yAxis, 0.6, 10, 0.5, color3, 0.95)
			self.sf:Landing(floor, v, 2)
			self:flash(floor + Vector3.new(0, 2, 0), self.col, 24, 5, 0.35)
		end
		self:ghosts(0.2, 0.03)
		self:wind3(0.4, 1.6, "body")
		self:speed(1, 0.2)
	end

	function state:world(world2)
		self.wakeWide = false
		if self.ecl then
			self.ecl.p:Destroy()
			self.ecl = nil
		end
		world(self, world2)
		local color = world2.world.color
		self:grade(color3:Lerp(color, 0.2), 0.3, 0.2, 0.03, 30)
		self:pop(0.3)
		self:speed(0.8, 0.12)
		self:gust(1.6, -Vector3.zAxis)
		self:wind3(0.5, 1.5, "body")
	end
	function state:smash(data)
		self.bladeOn, self.wakeOn, self.wakeWide = false, true, true
		local dir, at, color = data.dir, data.at, data.world.color
		local v = 1.9 + 0.5 * data.k
		self:ink(at, math.max(0.1, data.stop or 0.13), color)
		self:hit(at, -dir, dir, color, v)
		self:ring(at + dir * 0.6, dir, 1.2, 6 + 1.4 * data.k, 0.62, color3, 1)
		for i = 1, 5 do
			self:ring(
				at + dir * (i * 6.5 + 3),
				dir,
				0.8,
				6.4 - i * 0.5 + data.k,
				0.45,
				if i % 2 == 0 then color3 else color,
				0.9,
				(data.stop or 0.1) + i * 0.03
			)
		end
		CombatFx.Crescent({
			at = at,
			dir = dir,
			side = Vector3.yAxis,
			roll = 14,
			radius = 5,
			span = 150,
			width = 1.9 + 0.4 * data.k,
			color = color,
			light = color3,
			dur = 0.06,
			fade = 0.32,
		})
		CombatFx.Crescent({
			at = at,
			dir = dir,
			side = Vector3.yAxis,
			roll = -52,
			radius = 4.2,
			span = 130,
			width = 1.5,
			color = color,
			light = color3,
			dur = 0.06,
			fade = 0.28,
			delay = 0.03,
		})
		for _ = 1, 3 + data.k do
			self:bolt(at, at + dir * random:NextNumber(10, 20) + random:NextUnitVector() * random:NextNumber(4, 8), {
				col = color,
				w = 0.22 + 0.05 * data.k,
				life = 0.28,
				delay = (data.stop or 0.1) * 0.8,
			})
		end
		self:erupt(data.world, at.Z)
		self:wind3(0.45, 0.9, "spear")
		self:speed(1, 0.3)
		self:pop(0.2 + 0.05 * data.k)
	end

	function state:arrive(p)
		arrive(self, p)
		self.wakeWide = false
		self:grade(Color3.fromRGB(255, 240, 222), 0.16, 0.16, -0.03, 20)
		self:pop(0.35)
		self:speed(0.7, 0.2)
	end
	function state:catch(p)
		catch(self, p)
		self:hit(p.at, Vector3.yAxis, -Vector3.yAxis, self.col, 1.5)
		if self.ecl then
			local position = self.ecl.p.Position
			for i = 1, 5 do
				self:bolt(p.at, p.at + (position - p.at).Unit * 12 + random:NextUnitVector() * 9, {
					col = self.col,
					w = 0.26,
					life = 0.3,
					delay = i * 0.02,
				})
			end
		end
		self:pop(0.18)
	end
	function state:slow()
		self:grade(color3, 0.12, 0.1, 0.02, 4)
	end

	function state:commit()
		self.bladeOn = false
		self.pull.Enabled = true
		self.pull.Rate = if self.high then 110 else 50
		self.pull.Color = ColorSequence.new(self.col, color3)
		self.arc = { t = 0.5, every = 0.07, kind = "sky" }
		self:grade(Color3.fromRGB(255, 226, 196), 0.06, 0.24, -0.08, 8)
	end
	function state:diveGo(p)
		self.arc = nil
		diveGo(self, p)
		self:wind3(0.5, 1.9, "body")
		self:gust(0.5, self.show.tl.hitD)
		self:speed(1, 0.4)
		self:grade(color3, 0.16, 0.16, 0.02, 14)
	end
	function state:impact(p)
		local dir, at = p.dir, p.at
		self.wakeOn, self.wakeWide, self.hxT, self.windT = false, false, nil, nil
		self:ink(at, 0.17, self.col, 14)
		self:hit(at, -dir, dir, self.col, 3)
		self:ring(at - dir * 0.5, dir, 1.5, 13, 0.8, color3, 1)
		self:ring(at - dir * 3, dir, 0.8, 8, 0.7, self.col, 0.9, 0.05)
		CombatFx.Crescent({
			at = at,
			dir = dir,
			side = Vector3.yAxis,
			roll = 30,
			radius = 6,
			span = 160,
			width = 3,
			color = self.col,
			light = color3,
			dur = 0.07,
			fade = 0.4,
		})
		CombatFx.Crescent({
			at = at,
			dir = dir,
			side = Vector3.yAxis,
			roll = -34,
			radius = 5.4,
			span = 150,
			width = 2.4,
			color = self.col,
			light = color3,
			dur = 0.07,
			fade = 0.36,
			delay = 0.04,
		})
		for _ = 1, 6 do
			self:bolt(at, at - dir * random:NextNumber(6, 13) + random:NextUnitVector() * 8, {
				col = self.col,
				w = 0.3,
				life = 0.34,
				delay = 0.14,
			})
		end
		self:speed(0.8, 0.15)
		self:pop(0.3)
	end

	function state:_eggHalo(col0: Color3, p: number, value: number?)
		local egg = self.show.tl.egg
		local ss = self.show.tl.SS
		local halo = self:halo(
			function() return egg.ground + ss.UpVector * egg.H * 0.62 end,
			egg.H * p,
			col0,
			value or 30
		)

		halo.inner.ImageColor3, halo.inner.ImageTransparency = col0:Lerp(color3_2, 0.3), 0.6

		local egg2 = self.show.scope and self.show.picked and self.show.scope.eggs[self.show.picked]
		local v = egg2 and egg2.d and egg2.d.look and egg2.d.look ~= "Normal"
		local product = math.min(1, 8.5 / math.max(1, egg.H)) * (v and 0.55 or 1)
		halo.amt = product * 0.8
		halo.inner.ImageTransparency = 1 - product * 0.4
		return halo
	end
	function state:groundShot()
		self:_eggHalo(self.ctx.dest.color, 0.85)
	end
	function state:stomp(p)
		stomp(self, p)
		if p.n == 1 then task.spawn(self.web, self) end
		local egg = self.show.tl.egg
		local upVector = self.show.tl.SS.UpVector
		if p.n > 1 then
			self:ink(p.at + upVector * 2, 0.15, self.col, 3)
			self:pillar(p.at, upVector, 1.5, 40, self.col, 0.4)
			for i = 1, 6 do
				self:bolt(p.at + upVector * 0.4, egg.ground + random:NextUnitVector() * egg.R * 1.3, {
					col = self.col,
					w = 0.3,
					life = 0.34,
					delay = i * 0.03,
				})
			end
			self:speed(0.8, 0.12)
		else
			for i = 1, 3 do
				self:bolt(p.at + upVector * 0.3, egg.ground + random:NextUnitVector() * egg.R, {
					col = self.col,
					w = 0.18,
					life = 0.26,
					delay = i * 0.03,
				})
			end
		end
		self:pop(if p.n > 1 then 0.25 else 0.12)
	end
	function state:web()
		local e = self.show.E
		if not e or self.webP or self.webMaking then return end
		local profiles = require(parent:WaitForChild("StrikeEgg")).Profiles
		if not profiles then return end
		local color = CombatFx.Toned(self.show:hint(), 1):Lerp(color3, 0.45)
		self.webMaking = true
		local lastTime = os.clock()
		local webP = { ps = {}, loc = {}, size = {}, at = {}, w = {} }
		local hs = e.Hs
		local function R(x)
			return profiles.Radius(e.prof, x / e.s) * e.s
		end
		local function pt(angle, y): Vector3
			local result = R(y)
			return (newVector3(cos(angle) * result, y, sin(angle) * result))
		end
		local localPoint = e.pivot:PointToObjectSpace(self.show.tl.SS * Vector3.new(0, 0, -20))
		local v = math.atan2(localPoint.Z, localPoint.X)
		local v2 = hs * 0.062
		local maxValue = 0
		local function grow(p, p2, angle, p3: number, count, p4, depth)
			local lastValue = pt(p, p2)
			for i = 1, count do
				angle = clamp(angle + random:NextNumber(-0.62, 0.62), -1.5, 1.5)
				local max = math.max(0.12 * hs, R(p2))
				local product = v2 * random:NextNumber(0.75, 1.3)
				p += product * sin(angle) / max
				p2 = clamp(p2 + product * cos(angle), 0.03 * hs, 0.95 * hs)
				local result = pt(p, p2)
				local distance = (result - lastValue).Magnitude
				if distance < 0.02 then
					break
				end
				local midpoint = (lastValue + result) / 2
				local normal = profiles.Normal(e.prof, midpoint / e.s)
				p3 += product
				table.insert(webP.ps, part(self.folder, newVector3(0.05, 0.05, distance), {
					Material = Enum.Material.Neon,
					Color = color,
					Transparency = 1,
					Name = "Crack",
					CFrame = newCFrame(0, -400, 0),
				}))
				if os.clock() - lastTime > 0.002 then
					task.wait()
					lastTime = os.clock()
					if self.dead or self.show.dead or e.burst then error("gone") end
				end
				table.insert(
					webP.loc,
					CFrame.lookAt(midpoint + normal * 0.05 * e.s, result + normal * 0.05 * e.s, normal)
				)
				table.insert(webP.size, distance * 1.12)
				table.insert(webP.at, p3)
				table.insert(webP.w, p4 * (1 - i * 0.55 / count))
				maxValue = math.max(maxValue, p3)
				if depth < 2 and random:NextNumber() < (if self.high then 0.36 else 0.2) then
					grow(
						p,
						p2,
						angle + (random:NextNumber() < 0.5 and -1 or 1) * random:NextNumber(0.7, 1.1),
						p3,
						math.floor(count * 0.42) + 1,
						p4 * 0.62,
						depth + 1
					)
				end
				lastValue = result
			end
		end
		local count = if self.high then 7 else 5
		local success = pcall(function()
			for i = 1, count do
				local ratio = (i - (count + 1) / 2) / ((count - 1) / 2)
				grow(v + ratio * 0.5, 0.05 * hs, ratio * 0.85, 0, 15, 1, 0)
			end
		end)
		self.webMaking = nil
		if not success then
			for _, instance in ipairs(webP.ps) do
				instance:Destroy()
			end
			return
		end
		for i, v3 in ipairs(webP.at) do
			webP.at[i] = v3 / maxValue
		end
		self.webP = webP

		local corePart = e.core and e.core.part
		if corePart then
			corePart.Material = Enum.Material.Neon
			corePart.Color = color
			pcall(function() corePart.TextureID = "" end)
		end
	end
	function state:_web()
		local webP, e = self.webP, self.show.E
		if not webP then return end
		if not e or e.burst then
			for _, instance in ipairs(webP.ps) do
				instance:Destroy()
			end
			self.webP = nil
			return
		end
		local crackU = self.show.tl.crackU or 0
		if self.held then crackU = math.max(crackU, 0.55) end
		local eggCF = e:EggCF()
		local cframes = {}
		local real = self.show.real
		local remaining = if self.breathT then 1 - 0.6 * smooth(self.breathT / 0.2) else 1
		for i, v in ipairs(webP.ps) do
			local smoothed = smooth(seg(crackU, webP.at[i] * 0.86, webP.at[i] * 0.86 + 0.045))
			local product = (0.07 + 0.15 * crackU + sin(real * 19 + i) * 0.03) * e.s * smoothed * remaining * webP.w[i]
			v.Transparency = if smoothed > 0.02 then 0 else 1
			v.Size = newVector3(math.max(0.01, product), 0.06, math.max(0.02, webP.size[i] * smoothed))
			cframes[i] = eggCF * (webP.loc[i] + webP.loc[i].UpVector * e.swell)
		end
		Workspace:BulkMoveTo(webP.ps, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
	function state:crackStart(p)
		crackStart(self, p)
		task.spawn(self.web, self)

		self:_eggHalo(self.show:hint(), 0.7, 24).amt *= 0.45
		self:grade(Color3.fromRGB(214, 206, 240), -0.05, 0.2, if p.more then -0.07 else -0.11, 2)
		self.eggArc = { every = if p.more then 0.22 else 0.15, n = 0 }
	end
	function state:backShot()
		self:_eggHalo(self.show:hint(), 0.85)
	end
	function state:refuse()
		self.eggArc = nil
		self.held = true
		refuse(self)
		self:grade(color3:Lerp(self.show:hint(), 0.18), 0.1, 0.18, -0.05, 6)
		self:stopShafts()
	end
	function state:burst(p)
		local egg = self.show.tl.egg
		local ss = self.show.tl.SS
		local upVector = ss.UpVector
		local col = self.show:hint()
		self.eggArc = nil
		self:stopShafts()
		local sum = egg.ground + upVector * egg.H * 0.5
		local v = if p.big then 1.5 else 1
		if not self.ecl or not self.ecl.track then self:_eggHalo(col, 1) end
		local ecl, ecl2 = self.ecl, self.ecl
		ecl.litTo = 1
		ecl2.col = col
		self:grade(color3, 0.14, 0.1, 0.02, 3)
		self.sf:groundPuffs(egg.ground, 2, 10, color3, v * 2, { v0 = 14, v1 = 22, s1 = 2.6 })
		if p.skip then
			self:pop(0.6)
			return
		end
		self:ink(sum, if p.big then 0.24 else 0.16, col, 4)
		pcall(function()
			self.sf:Burst(sum, egg.ground, egg.H, col, select(2, self:floor(egg.ground)), v * 1.5)
		end)
		self:slabs(egg.ground, upVector, 18, egg.R * 0.9, egg.R * 2.6, v * 2.2, 1.5, v * 1.2)
		self:pillar(egg.ground, upVector, egg.R * 1.7 * v, 110, col, v * 1.3)
		self:ring(sum, (Workspace.CurrentCamera.CFrame.Position - sum).Unit, egg.R, egg.H * 3.4 * v, 0.7, color3, 1)
		for i = 0, 2 do
			self:ring(
				egg.ground + upVector * (i * 0.12 + 0.2),
				upVector,
				egg.R,
				egg.R * (i * 4 + 6) * v,
				i * 0.15 + 0.7,
				if i == 1 then color3 else col,
				1,
				i * 0.07
			)
		end
		for i = 1, if p.big then 9 else 5 do
			self:bolt(sum, sum + (random:NextUnitVector() + upVector * 0.7).Unit * random:NextNumber(12, 24), {
				col = col,
				w = 0.34,
				life = 0.4,
				delay = i * 0.03 + 0.1,
			})
		end
		CombatFx.Shards(sum, Vector3.yAxis, 30, {
			size = Vector3.new(0.6, 0.6, 0.6),
			speed = { 20, 58 },
			spread = 0.9,
			colors = { col, color3, self.col },
			neon = 0.65,
			life = { 0.8, 1.6 },
			jitter = 1.5,
		})
		self:flash(sum, col, 60, 14, 1)
		self:speed(1, 0.35)
		self:pop(0.45)
	end

	function state:step(amount: number)
		step(self, amount)
		local actor = self.ctx.actor
		local tl = self.show.tl
		local currentCamera = Workspace.CurrentCamera

		local g, cc = self.g, self.cc
		local alpha = 1 - math.exp(-g[5] * amount)
		cc.TintColor = cc.TintColor:Lerp(g[1], alpha)
		cc.Saturation += (g[2] - cc.Saturation) * alpha
		cc.Contrast += (g[3] - cc.Contrast) * math.max(alpha, 1 - math.exp(amount * -9))
		cc.Brightness += (g[4] - cc.Brightness) * math.max(alpha, 1 - math.exp(amount * -9))
		self:_ink(amount)
		self:_web()

		if (self.lineA or 0) > 0.01 then
			if not self.lines then
				self.lines = {}
				local speedLines = Instance.new("Frame")
				speedLines.Name, speedLines.BackgroundTransparency, speedLines.Size, speedLines.ZIndex = "SpeedLines", 1, UDim2.fromScale(1, 1), 1
				speedLines.Parent = self.ctx.gui
				self.linesH = speedLines
				for i = 1, 30 do
					local frame = Instance.new("Frame")
					frame.BorderSizePixel, frame.AnchorPoint, frame.ZIndex, frame.BackgroundColor3 = 0, Vector2.new(0.5, 0.5), 1, color3
					local uiGradient = Instance.new("UIGradient")
					uiGradient.Transparency = NS({ { 0, 1 }, { 0.45, 0.35 }, { 1, 0 } })
					uiGradient.Parent = frame
					frame.Parent = speedLines
					self.lines[i] = frame
				end
			end
			self.linesH.Visible = true
			self.lineN = (self.lineN or 0) - amount
			if self.lineN <= 0 then
				self.lineN = 0.045
				local viewportSize = currentCamera.ViewportSize
				local x, y = viewportSize.X, viewportSize.Y
				for i, line in ipairs(self.lines) do
					local v = (i + random:NextNumber(-0.4, 0.4)) / 30 * math.pi * 2
					local cos2 = cos(v)
					local sin2 = sin(v)

					local min = math.min(
						x / 2 / math.max(0.001, math.abs(cos2)),
						y / 2 / math.max(0.001, math.abs(sin2))
					)
					local xOffset = min * random:NextNumber(0.22, 0.5)
					local difference = min * 1.04 - xOffset / 2
					line.Position = UDim2.fromOffset(x / 2 + cos2 * difference, y / 2 + sin2 * difference)
					line.Size = UDim2.fromOffset(xOffset, math.max(1.5, y * random:NextNumber(0.002, 0.008)))
					line.Rotation = math.deg(v)
				end
			end
			for _, line in ipairs(self.lines) do
				line.BackgroundTransparency = 1 - math.min(1, self.lineA) * 0.55
			end
			if (self.lineHold or 0) > 0 then
				self.lineHold -= amount
			else
				self.lineA *= math.exp(amount * -7)
			end
		elseif self.linesH then
			self.linesH.Visible = false
		end

		local flag = (self.hxT or 0) > 0
		if flag then
			self.hxT -= amount
			self.hxA = (self.hxA or 0) + amount * 26
			local cframe

			if self.hxOf == "spear" and tl.out.shaft then
				cframe = tl.out.shaft * newCFrame(0, 0, tl.L * 0.4)
			else
				local position = actor.cf.LowerTorso.Position
				local difference = position - (self.hxP or position)
				self.hxP = position
				local unit = if difference.Magnitude > 0.05 then difference.Unit else Vector3.yAxis
				cframe = CFrame.lookAt(
					position,
					position + unit,
					if math.abs(unit.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis
				)
			end
			for i, v in ipairs(self.helix) do
				local angle = self.hxA + i * math.pi * 2 / 3
				v.p.CFrame = newCFrame((cframe * newCFrame(cos(angle) * self.hxR, sin(angle) * self.hxR, 0)).Position)
				v.t.Color = ColorSequence.new(color3, self.col)
			end
		else
			self.hxP = nil
		end
		for _, v in ipairs(self.helix) do
			v.t.Enabled = flag and (self.hxP ~= nil or self.hxOf == "spear")
		end

		if (self.windT or 0) > 0 then
			self.windT -= amount
			local position = actor.cf.UpperTorso.Position
			local unit = self.windD.Unit
			self.windP.CFrame = CFrame.lookAt(
				position + unit * 18,
				position,
				if math.abs(unit.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis
			)
			self.windE.Color = ColorSequence.new(color3, self.col)
			self.windE.Enabled = true
		else
			self.windE.Enabled = false
		end
		local arc = self.arc
		if arc and tl.out.shaft then
			arc.t -= amount
			arc.n = (arc.n or 0) - amount
			if arc.n <= 0 then
				arc.n = arc.every
				local position = tl.out.shaft.Position + tl.out.shaft.LookVector * tl.L * 0.42
				if arc.kind == "sky" and self.ecl then
					local p = self.ecl.p
					local angle = random:NextNumber(0, 2 * math.pi)
					local position2 = (
						p.CFrame
						* newCFrame(cos(angle) * self.ecl.r, sin(angle) * self.ecl.r, 0)
					).Position
					self:bolt(position + (position2 - position) * random:NextNumber(0.25, 0.45), position, {
						col = self.col,
						w = 0.26,
						n = 9,
						amp = 0.05,
						life = 0.16,
					})
					self:bolt(
						position,
						tl.out.shaft.Position
							- tl.out.shaft.LookVector * tl.L * random:NextNumber(-0.1, 0.4)
							+ random:NextUnitVector() * 0.5,
						{ col = self.col, w = 0.12, n = 5, amp = 0.12, life = 0.12 }
					)
				else
					local s0Position = self.ctx.S0.Position
					local angle = random:NextNumber(0, 2 * math.pi)
					self:bolt(
						s0Position + newVector3(cos(angle), 0, (sin(angle))) * random:NextNumber(3, 6),
						position,
						{ col = self.col, w = 0.14, n = 7, amp = 0.1, life = 0.14 }
					)
				end
			end
			if arc.t <= 0 then self.arc = nil end
		end

		local eggArc = self.eggArc
		if eggArc and self.show.E and not self.breathT then
			eggArc.n -= amount
			if eggArc.n <= 0 then
				eggArc.n = eggArc.every * (1.3 - 0.8 * (tl.crackU or 0))
				local e = self.show.E
				local seamWorld = e:SeamWorld(e.seams[random:NextInteger(1, #e.seams)])
				local eSeamWorld = e:SeamWorld(e.seams[random:NextInteger(1, #e.seams)])
				self:bolt(seamWorld, eSeamWorld, { col = self.show:hint(), w = 0.13, n = 5, amp = 0.16, life = 0.14 })
			end
		end

		local ecl = self.ecl
		if ecl then
			local position = currentCamera.CFrame.Position
			if ecl.track then
				local track = ecl.track()
				local difference = track - position
				local magnitude = math.max(4, difference.Magnitude)
				local position2 = position + difference.Unit * (magnitude + ecl.behind)
				local v = ecl.r * ((magnitude + ecl.behind) / magnitude) * 7
				ecl.p.Size = newVector3(v, v, 0.2)
				ecl.p.CFrame = CFrame.lookAt(position2, position)
			else
				ecl.p.CFrame = CFrame.lookAt(ecl.p.Position, position)
			end

			local product = 0.13 * outc(ecl.t / 0.7) * (sin(ecl.t * 5) * 0.1 + 1)
			ecl.star.Size = UDim2.fromScale(product, product)
			if ecl.litTo then
				ecl.lit = (ecl.lit or 0) + (ecl.litTo - (ecl.lit or 0)) * (1 - math.exp(-(ecl.litK or 9) * amount))
				local col = ecl.col

				ecl.disc.BackgroundColor3 = color3_2:Lerp(col:Lerp(color3, 0.82), ecl.lit)
					:Lerp(col:Lerp(color3_2, 0.93), ecl.dark or 0)
				if ecl.inner then
					ecl.inner.ImageColor3 = col:Lerp(color3_2, 0.12)
					ecl.inner.ImageTransparency = math.max(1 - 0.8 * (ecl.dark or 0), if ecl.lit < 0.5 then 0.6 else 0)
				end
				local g1 = ecl.g1
				local g2 = ecl.g2
				local stroke = ecl.stroke
				local imageColor = col:Lerp(color3, 0.45)
				g1.ImageColor3 = col
				g2.ImageColor3 = imageColor
				stroke.Color = color3
				local product2 = ecl.lit * (1 - 0.5 * (ecl.dark or 0))
				ecl.g1.ImageTransparency, ecl.g2.ImageTransparency = 0.82 - 0.35 * product2, 1 - 0.55 * product2
				ecl.star.ImageTransparency = 0.05 + 0.95 * ecl.lit
				for _, ray in ipairs(ecl.rays) do
					ray.Visible = ecl.lit > 0.03
					ray.BackgroundColor3 = col:Lerp(color3, 0.5)
				end
			end
			local hole = self.hole
			if hole then
				local lit = ecl.lit or 0
				hole:Step(amount, {
					at = ecl.p.Position,
					r = ecl.p.Size.X / 7,
					cam = currentCamera.CFrame,
					col = if lit > 0 then ecl.col0:Lerp(ecl.col, lit) else ecl.col0,
					open = outc(ecl.t / 0.7),
					lit = lit * (1 - 0.6 * (ecl.dark or 0)),
					amt = (ecl.amt or 1) + (1 - (ecl.amt or 1)) * lit,
					room = ecl.room or (if ecl.track then ecl.behind * 0.55 else 34),
				})
			end
		elseif self.hole and not self.hole.hidden then
			self.hole:Hide()
		end
	end
	local destroy2 = state.destroy
	function state:destroy()
		if self.hole then
			self.hole:Destroy()
			self.hole = nil
		end
		destroy2(self)
	end
	return state
end