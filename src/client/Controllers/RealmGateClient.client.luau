local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local list = { 11.3, 14.9, 17.3, 23.1, 9.7, 19.9, 13.1 }

local currentState

local RealmGate = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RealmGate"))
local GateChains = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GateChains"))
local player = game:GetService("Players").LocalPlayer
local function open()
	if player:GetAttribute("RealmPreview") then return true end
	return RealmGate.CanEnter() and workspace:GetAttribute("GateHeld") ~= true
end

local _ = { disc = 0.28, beam = 0.32, aurora = 0.3, light = 0.45 }

local list2 = { { 0, 0.7 }, { 1.5, 0.8 }, { 3, 0.95 }, { 4.35, 1.1 }, { 5.35, 1.25 }, { 6.15, 1.4 } }

local function knock(p: number, p2: number): number
	return if p <= 0 then 0 else p / p2 * math.exp(1 - p / p2)
end
local function pulseAt(elapsed: number)
	local sum = 0
	for _, item in list2 do
		local difference = elapsed - item[1]
		if difference > 0 and difference < 1.4 then
			sum += item[2] * (knock(difference, 0.075) + knock(difference - 0.29, 0.09) * 0.6)
		end
	end
	local v = 0
	if elapsed > 6.95 and elapsed < 8.5 then
		local v2 = (elapsed - 6.95) / 1.5499999999999998
		local remaining = 1 - (1 - math.min(1, v2 * 1.5)) ^ 3
		v = remaining * (math.sin(elapsed * 41) * 0.1 * v2 + 0.9)
	elseif elapsed >= 8.5 then
		v = math.max(0, 1 - (elapsed - 8.5) / 0.09)
	end
	return sum, v, if elapsed >= 8.5 then math.exp(-(elapsed - 8.5) / 0.28) else 0
end

local function lowGraphics()
	local success, result = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
	end)
	return success and result >= 1 and result <= 3
end

local function hash(text)
	local v = 7
	for i = 1, #text do
		v = (v * 31 + string.byte(text, i)) % 100003
	end
	return v
end

local function smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end

local function unbind()
	local previousState = currentState
	if not previousState then
		return
	end
	currentState = nil
	for _, conn in previousState.conns do
		conn:Disconnect()
	end
	for _, instance in { previousState.heart, previousState.shut } do
		instance:Destroy()
	end
	if previousState.seal and previousState.sealBase then
		previousState.seal.CFrame = previousState.sealBase
	end
	for _, frag in previousState.frags do
		if frag.model.Parent then
			frag.model:PivotTo(frag.base)
		end
	end
	for _, v in previousState.aurora do
		if v.beam.Parent then
			v.a0.CFrame, v.a1.CFrame = v.c0, v.c1
			v.beam.CurveSize0, v.beam.CurveSize1, v.beam.Width0, v.beam.Width1 = v.k0, v.k1, v.w0, v.w1
		end
	end
end

local function applyTier(data)
	local tier, low = data.tier, data.low
	local fxOff = data.model:GetAttribute("FxOff") == true
	for _, tier2Beam in data.tier2Beams do
		tier2Beam.Enabled = not fxOff and tier == 0 and not low
	end
	for i, tier1Beam in data.tier1Beams do
		tier1Beam.Enabled = not fxOff
			and tier <= 1
			and (data.open or tier1Beam:GetAttribute("Aurora") ~= true or i % 3 == 0)
	end

	for _, lowCutBeam in data.lowCutBeams do
		lowCutBeam.Enabled = not fxOff and tier <= 1 and not low
	end
	for _, emitter in data.emitters do
		local enabled = not fxOff and tier == 0 and not (low and emitter.tier2)
		emitter.inst.Enabled = enabled
		emitter.inst.Rate = emitter.base * (low and 0.6 or 1) * (data.open and 1 or 0.4)
	end
	for _, v in data.guis do
		v.Enabled = not fxOff
	end
	for _, tendril in data.tendrils do
		tendril.beam.Enabled = not fxOff and tier == 0 and not low
	end
	for _, light in data.lights do
		light.inst.Enabled = not fxOff and tier <= 1
	end
	if tier ~= 0 or fxOff then
		for _, frag in data.frags do
			frag.model:PivotTo(frag.base)
		end
	end
end

local function fireArc(state, arc)
	task.spawn(function()
		local attachment0 = arc.Attachment0
		local attachment1 = arc.Attachment1
		if not attachment0 or not attachment1 then
			return
		end
		local distance = (attachment0.WorldPosition - attachment1.WorldPosition).Magnitude
		arc.CurveSize0 = (math.random() - 0.5) * distance * 0.6
		arc.CurveSize1 = (math.random() - 0.5) * distance * 0.6
		arc.Transparency = NumberSequence.new(0.15)
		arc.Enabled = true
		if state.sparks then
			state.sparks.Parent.Position = attachment0.WorldPosition:Lerp(
				attachment1.WorldPosition,
				0.3 + math.random() * 0.4
			)
			state.sparks:Emit(if state.low then 4 else 9)
		end
		task.wait(0.07)
		arc.Enabled = false
		task.wait(0.05)
		arc.CurveSize0 = -arc.CurveSize0 * 0.6
		arc.Enabled = true
		for i = 1, 6 do
			arc.Transparency = NumberSequence.new(math.min(i * 0.14 + 0.15, 1))
			task.wait(0.03)
		end
		arc.Enabled = false
	end)
end

local function fn(model)
	local vfx = model:WaitForChild("VFX", 10)
	if not vfx or currentState then
		return
	end
	local now = os.clock()
	local state = {
		model = model, conns = {}, discs = {}, guis = {}, tendrils = {}, aurora = {}, rotors = {}, frags = {},
		pulses = {}, bright = {}, emitters = {}, lights = {},
		tier1Beams = {}, tier2Beams = {}, lowCutBeams = {}, arcs = {}, sparks = nil, core = nil,
		open = open(), rest = 0.6, tier = -1, low = false, nextLod = 0, nextSlow = 0, nextArc = now
			+ 5
			+ math.random() * 5,
		surgeStart = now + (open() and 16 or 2) + math.random() * (open() and 10 or 1), beatN = 0, surgeArcs = 0, center = model:GetPivot().Position
			+ Vector3.new(0, 12, 0),
	}
	local count = 0
	local count2 = 0
	local function breath()
		count += 1
		return list[(count - 1) % #list + 1], count * 2.399 % (2 * math.pi)
	end
	for _, descendant in vfx:GetDescendants() do
		if
			(descendant:IsA("SurfaceGui") or descendant:IsA("BillboardGui"))
			and descendant:GetAttribute("BaseBrightness")
		then
			local period, phase = breath()
			table.insert(state.bright, {
				inst = descendant,
				dim = if descendant.Name == "TitleGui" then 1 else 0.28,
				base = descendant:GetAttribute("BaseBrightness"),
				amp = 0.14,
				period = period,
				phase = phase,
				surge = 0.35,
			})
			table.insert(state.guis, descendant)
			for _, image in descendant:GetChildren() do
				if image:IsA("ImageLabel") then
					if image:GetAttribute("SpinPeriod") then
						local result = hash(descendant.Parent.Name .. image.Name)
						table.insert(state.discs, {
							img = image, period = image:GetAttribute("SpinPeriod") * (state.open and 1 or 2.6), phase = image:GetAttribute("SpinPhase")
								or 0,
							size = image:GetAttribute("BaseSize") or 1, wp = 5.3 + result % 50 / 10, wph = result
								% 628 / 100,
							px = image:GetAttribute("BaseX") or 0.5, py = image:GetAttribute("BaseY") or 0.5,
						})
					elseif descendant.Parent.Name == "Core_Glow" then
						state.core = image
					end
				end
			end
		elseif descendant:IsA("Beam") then
			-- Keep the rotating core and mist. Drop only the external links
			-- between floating fragments, which can stretch across realms.
			if descendant.Parent.Name == "Static_Anchors" then
				descendant.Enabled = false
			elseif descendant:GetAttribute("IsArc") then
				table.insert(state.arcs, descendant)
			elseif descendant:GetAttribute("Tendril") then
				table.insert(state.tendrils, {
					beam = descendant,
					period = descendant:GetAttribute("Tendril"),
					phase = descendant:GetAttribute("TendrilPhase") or 0,
				})
			else
				local period, phase = breath()
				local aurora = descendant:GetAttribute("Aurora") == true
				if aurora and descendant.Attachment0 and descendant.Attachment1 then
					local attachment0, attachment1 = descendant.Attachment0, descendant.Attachment1
					local seed = descendant:GetAttribute("Seed") or 1
					local base = attachment0:GetAttribute("Base")
					local attachment1Base = attachment1:GetAttribute("Base")
					table.insert(state.aurora, {
						beam = descendant, a0 = attachment0, a1 = attachment1, c0 = typeof(base) == "CFrame" and base
							or attachment0.CFrame,
						c1 = typeof(attachment1Base) == "CFrame" and attachment1Base or attachment1.CFrame,
						k0 = descendant.CurveSize0, k1 = descendant.CurveSize1, w0 = descendant.Width0, w1 = descendant.Width1,
						dr = descendant:GetAttribute("SwayRoot") or 0.2, dt = descendant:GetAttribute("SwayTip") or 1, dn = descendant:GetAttribute("SwayDepth")
							or 1,
						roll = descendant:GetAttribute("Roll") or 0.2, yaw = descendant:GetAttribute("Yaw") or 0.12,
						ph = seed * 1.618 % (2 * math.pi), p1 = 6.1 + seed * 37 % 50 / 10, p2 = 8.9
							+ seed * 53 % 60 / 10,
						p3 = 12.7 + seed * 29 % 70 / 10, p4 = 17.3 + seed * 41 % 80 / 10,
					})
				end
				table.insert(state.bright, {
					inst = descendant,
					dim = if aurora then 0.3 else 0.32,
					base = descendant:GetAttribute("BaseBrightness") or descendant.Brightness,
					amp = if aurora then 0.1 else 0.18,
					period = period,
					phase = phase,
					surge = if aurora then 0.22 else 0.5,
				})
				local beams = descendant:GetAttribute("Tier") == 2 and state.tier2Beams or state.tier1Beams
				if
					beams == state.tier1Beams
					and (descendant.Parent.Name == "Static_Anchors" or descendant.Parent.Name == "Fracture_Paths")
				then
					count2 += 1
					if count2 % 2 == 0 then
						beams = state.lowCutBeams
					end
				end
				table.insert(beams, descendant)
			end
		elseif descendant:IsA("PointLight") then
			local period, phase = breath()
			local v = {
				inst = descendant,
				dim = 0.45,
				base = descendant:GetAttribute("BaseBrightness") or descendant.Brightness,
				amp = 0.1,
				period = period,
				phase = phase,
				surge = 0.8,
			}
			table.insert(state.bright, v)
			table.insert(state.lights, v)
		elseif descendant:IsA("ParticleEmitter") then
			if descendant.Name == "Sparks" then
				state.sparks = descendant
			else
				table.insert(state.emitters, {
					inst = descendant,
					base = descendant:GetAttribute("BaseRate") or descendant.Rate,
					tier2 = descendant:GetAttribute("Tier") == 2,
				})
			end
		elseif descendant:IsA("BasePart") and descendant:GetAttribute("BaseCFrame") then
			table.insert(state.rotors, {
				part = descendant,
				base = descendant:GetAttribute("BaseCFrame"),
				period = descendant:GetAttribute("SpinPeriod") * (state.open and 1 or 2.6),
			})
		end
	end
	local fragments = model:FindFirstChild("Fragments")
	if fragments then
		for _, model2 in fragments:GetChildren() do
			if model2:IsA("Model") then
				local result = hash(model2.Name)
				local pivot = model2:GetAttribute("BasePivot")
				if typeof(pivot) ~= "CFrame" or (pivot.Position - state.center).Magnitude > 60 then
					pivot = model2:GetPivot()
					model2:SetAttribute("BasePivot", pivot)
				end
				local frags = state.frags
				local offset = pivot.Position - (model:GetPivot().Position + Vector3.new(0, 12, 0))
				offset = Vector3.new(offset.X * 0.3 + 0.5, offset.Y, offset.Z)
				table.insert(frags, {
					model = model2, base = pivot, out = if offset.Magnitude > 0.1 then offset.Unit else Vector3.yAxis, amp = 0.1
						+ result % 13 / 100,
					period = 5.5 + result % 41 / 10, phase = result % 628 / 100,
					rot = math.rad(0.7 + result % 9 / 10), rperiod = 7.3 + result % 37 / 10,
				})
			end
		end
	end
	local function pulse(childName, childName2, amp, period)
		local child = model:FindFirstChild(childName)
		local child2 = child and child:FindFirstChild(childName2)
		if child2 then
			table.insert(state.pulses, {
				part = child2,
				amp = amp,
				period = period,
				phase = hash(childName2) % 628 / 100,
				base = child2.Transparency,
			})
		end
	end
	state.neon = {}
	for _, childName in { "Glow", "Interior", "Fragments" } do
		for _, part in model:FindFirstChild(childName) and model[childName]:GetDescendants() or {} do
			if part:IsA("BasePart") and part.Material == Enum.Material.Neon then
				local color = part:GetAttribute("BaseColor")
				if typeof(color) ~= "Color3" then
					color = part.Color
					part:SetAttribute("BaseColor", color)
				end
				part.Color = state.open and color or color:Lerp(Color3.new(), 0.62)
				if not state.open then table.insert(state.neon, { p = part, c = color }) end
			end
		end
	end
	state.seal = vfx:FindFirstChild("Seal")
	if state.seal then
		local cframe = state.seal:GetAttribute("BaseCFrame0")
		if typeof(cframe) ~= "CFrame" then
			cframe = state.seal.CFrame
			state.seal:SetAttribute("BaseCFrame0", cframe)
		end
		state.sealBase = cframe
		if not state.open then
			local function snd(p, rollOffMinDistance, rollOffMaxDistance)
				local gateHeart = Instance.new("Sound")
				gateHeart.Name, gateHeart.SoundId, gateHeart.Volume = "GateHeart", "rbxassetid://" .. p, 0
				gateHeart.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
				gateHeart.RollOffMode = Enum.RollOffMode.InverseTapered
				gateHeart.RollOffMinDistance = rollOffMinDistance
				gateHeart.RollOffMaxDistance = rollOffMaxDistance
				gateHeart.Parent = state.seal
				return gateHeart
			end
			state.heart, state.shut = snd(9043365727, 14, 58), snd(125441732868720, 16, 66)
			state.heart.PlaybackRegionsEnabled, state.heart.PlaybackRegion = true, NumberRange.new(0.94, 1.5)
		end
		state.sealImg = {}
		for _, image in state.seal:GetDescendants() do
			if image:IsA("ImageLabel") then
				table.insert(state.sealImg, {
					i = image,
					sz = image.Size.X.Scale,
					t = image:GetAttribute("BaseT") or image.ImageTransparency,
					w = image:GetAttribute("Turn") or 6,
				})
				image.Visible = not state.open
			end
		end
	end
	pulse("Glow", "Glow_Glyphs_L", 0.42, 6.1)
	pulse("Glow", "Glow_Glyphs_Monolith", 0.4, 8.3)
	pulse("Glow", "Glow_Crown_Dial", 0.45, 4.7)
	pulse("Glow", "Glow_Glyphs_R", 0.6, 3.9)
	pulse("Glow", "Glow_Seam_L", 0.3, 12.7)
	pulse("Glow", "Glow_Seam_R", 0.3, 10.9)

	local function update()
		local now = os.clock()
		if now >= state.nextLod then
			state.nextLod = now + 0.5
			local currentCamera = workspace.CurrentCamera
			local distance = currentCamera and (currentCamera.CFrame.Position - state.center).Magnitude or 0
			local forceTier = model:GetAttribute("ForceTier")
			local forceTier2 = typeof(forceTier) == "number" and forceTier
				or (if distance < 170 then 0 elseif distance < 330 then 1 else 2)
			local forceLow = model:GetAttribute("ForceLow") == true or lowGraphics()
			local fxOff = model:GetAttribute("FxOff") == true
			if forceTier2 ~= state.tier or forceLow ~= state.low or fxOff ~= state.off then
				state.tier = forceTier2
				state.low = forceLow
				state.off = fxOff
				applyTier(state)
			end
		end
		if state.tier == 2 or state.off then
			return
		end

		if now < (state.nextDraw or 0) then return end

		local currentCamera = workspace.CurrentCamera
		local viewportPoint = currentCamera and currentCamera:WorldToViewportPoint(state.center)
		local distance, onScreen = 0, true
		if viewportPoint then
			distance = (state.center - currentCamera.CFrame.Position).Magnitude
			if distance > 34 then
				local viewportSize = currentCamera.ViewportSize
				local v
				if viewportPoint.Z > 1 then
					v = 32
						/ (viewportPoint.Z * math.tan(math.rad(currentCamera.FieldOfView) / 2))
						* viewportSize.Y
						* 0.5
				else
					v = 0
				end
				onScreen = viewportPoint.Z > 1
					and viewportPoint.X > -v
					and viewportPoint.X < viewportSize.X + v
					and viewportPoint.Y > -v
					and viewportPoint.Y < viewportSize.Y + v
			end
		end
		state.onScreen = onScreen
		state.nextDraw = now + (not onScreen and 0.0625 or distance < 48 and 1 / 75 or 1 / 31)

		local hb, push, slam = 0, 0, 0
		if not state.open then
			local elapsed = now - state.surgeStart
			if elapsed > 10.9 + state.rest then
				local rest = math.random() * 1.2
				state.surgeStart = now
				state.rest = rest
				state.beatN = 0
				state.surgeArcs = 0
				state.slammed = false
				elapsed = 0
			end
			hb, push, slam = pulseAt(elapsed)

			local force = model:GetAttribute("Force")
			local blast = model:GetAttribute("Blast")
			if type(force) == "number" and force > 0 then push = math.max(push, force * 1.35) end
			if type(blast) == "number" and now - blast < 1.6 then
				slam = math.max(slam, math.exp(-(now - blast) / 0.3) * 1.7)
			end
			if state.tier == 0 then
				local item = list2[state.beatN + 1]
				if item and elapsed >= item[1] and elapsed < item[1] + 0.3 then
					state.beatN += 1
					if state.heart then
						state.heart.Volume = 0.42 * item[2]
						state.heart.PlaybackSpeed = 0.84 + 0.05 * state.beatN
						state.heart.TimePosition = 0.94
						state.heart:Play()
					end
				elseif item and elapsed >= item[1] + 0.3 then
					state.beatN += 1
				end
				if elapsed >= 8.5 and not state.slammed then
					state.slammed = true
					if elapsed < 8.8 then
						if state.shut then
							state.shut.Volume, state.shut.PlaybackSpeed, state.shut.TimePosition = 0.5, 0.66, 0
							state.shut:Play()
						end
						if #state.arcs > 0 and not state.low then
							fireArc(state, state.arcs[math.random(1, #state.arcs)])
						end
					end
				end
			end
			if state.seal and state.sealBase and state.onScreen then
				local scaledPush = push * 0.055
				local x = hb * 0.16 + push * 0.75 - slam * 0.12
				state.seal.CFrame = state.sealBase
					* CFrame.Angles(math.noise(now * 9, 1) * scaledPush, math.noise(now * 9, 5) * scaledPush, 0)
					+ Vector3.new(
						x,
						math.noise(now * 14, 3) * scaledPush * 1.6,
						math.noise(now * 14, 7) * scaledPush * 1.6
					)
				for i, v in state.sealImg do
					local product = v.sz * (hb * 0.035 + 1 + (0.1 + 0.05 * i) * push + slam * 0.16)
					v.i.Size = UDim2.fromScale(product, product)
					v.i.Rotation = (now * v.w + (i % 2 == 0 and -1 or 1) * push * 9) % 360
					v.i.ImageTransparency = math.clamp(v.t - hb * 0.28 - push * 0.34 - slam * 0.6, 0, 1)
				end
			end
		end
		state.hb = hb
		state.push = push
		state.slam = slam

		if now >= (state.nextChain or 0) then
			state.nextChain = now + 0.25
			local state2 = RealmGate.State()
			GateChains.Ensure(model, {
				big = state2 == "sealed" or state2 == "awakening" or state2 == "show",
				last = not state.open,
			})
		end
		if state.tier == 0 then GateChains.Step(now - (state.chainT or now), hb, push, slam) end
		state.chainT = now

		if now >= (state.nextSeen or 0) then
			state.nextSeen = now + 0.1
			local currentCamera2 = workspace.CurrentCamera
			local difference = state.center - currentCamera2.CFrame.Position
			local magnitude = difference.Magnitude
			state.seen = magnitude < 60
				or currentCamera2.CFrame.LookVector:Dot(difference / magnitude) > math.cos(math.rad(math.min(
					170,
					currentCamera2.FieldOfView
						* 0.5
						* math.max(1, currentCamera2.ViewportSize.X / math.max(1, currentCamera2.ViewportSize.Y))
						+ math.deg(math.asin(math.min(1, 40 / magnitude)))
						+ 6
				)))
		end
		if not state.seen or not state.onScreen then return end
		if state.tier == 1 then
			state.odd = not state.odd
			if state.odd then return end
		end
		local difference = hb * 0.11 + 1 + push * 0.19 - slam * 0.03

		for _, disc in state.discs do
			disc.img.Rotation = now / disc.period % 1 * 360 + disc.phase

			local product = disc.size * difference * (math.sin(now * (2 * math.pi) / disc.wp + disc.wph) * 0.04 + 1)
			disc.img.Size = UDim2.fromScale(product, product)
			disc.img.Position = UDim2.fromScale(
				disc.px + math.sin(now * (2 * math.pi) / (disc.wp * 1.7) + disc.wph) * 0.014,
				disc.py + math.cos(now * (2 * math.pi) / (disc.wp * 1.3) + disc.wph) * 0.014
			)
		end
		for _, rotor in state.rotors do
			rotor.part.CFrame = rotor.base * CFrame.Angles(0, 0, -(now / rotor.period % 1) * (2 * math.pi))
		end
		for _, v in state.aurora do
			local beam = v.beam
			if beam.Enabled then
				local sin = math.sin(now * (2 * math.pi) / v.p1 + v.ph)
				local sin2 = math.sin(now * (2 * math.pi) / v.p2 + v.ph * 1.7)
				local sin3 = math.sin(now * (2 * math.pi) / v.p3 + v.ph * 2.3)
				local cos = math.cos(now * (2 * math.pi) / v.p4 + v.ph * 0.6)
				local sum = sin * 0.6 + sin3 * 0.4
				local sum2 = sin2 * 0.6 + cos * 0.4
				local sum3 = sin3 * 0.5 + sin2 * 0.5
				local sum4 = cos * 0.55 + sin * 0.45

				v.a0.CFrame = v.c0
					* CFrame.new(0, v.dr * sum2, v.dr * sum)
					* CFrame.Angles(v.roll * 0.4 * sum3, v.yaw * 0.6 * sum4, 0)
				v.a1.CFrame = v.c1
					* CFrame.new(v.dt * 0.4 * sum4, v.dt * sum3, v.dn * sum)
					* CFrame.Angles(v.roll * sum2, v.yaw * sum, v.yaw * 0.6 * sum3)
				beam.CurveSize0 = v.k0 * (sum3 * 0.2 + 1)
				beam.CurveSize1 = v.k1 * (sum4 * 0.22 + 1)
				beam.Width0 = v.w0 * (sum2 * 0.12 + 1)
				beam.Width1 = v.w1 * (sum * 0.16 + 1)
			end
		end
		if state.tier == 0 then
			for _, frag in state.frags do
				local y = math.sin(now * (2 * math.pi) / frag.period + frag.phase) * frag.amp
				local product = math.sin(now * (2 * math.pi) / frag.rperiod + frag.phase * 1.7) * frag.rot
				frag.model:PivotTo(
					(frag.base + frag.out * (hb * 0.14 + push * 0.55 + push * 0.05 * math.sin(now * 47 + frag.phase)))
						* CFrame.new(0, y, 0)
						* CFrame.Angles(
							product + push * 0.03 * math.sin(now * 39 + frag.phase),
							product * 0.6,
							-product * 0.8
						)
				)
			end
		end
		if now < state.nextSlow then
			return
		end
		state.nextSlow = now + (hb + push + slam > 0.02 and 0.025 or 1 / 12)

		local v = 0
		local elapsed = now - state.surgeStart
		if not state.open then
			v = math.min(1.35, hb * 0.8 + push * 1.25 + slam * 0.6)
		elseif elapsed >= 0 then
			if elapsed < 3.4 then
				v = smooth(elapsed / 3.4)
			elseif elapsed < 4.6 then
				v = 1
			elseif elapsed < 10.4 then
				v = 1 - smooth((elapsed - 4.6) / 5.8)
			else
				state.surgeStart = now + 26 + math.random() * 20
				state.surgeArcs = 0
			end
		end
		for _, v2 in state.bright do
			local dim = if state.open then 1 else v2.dim or 1
			v2.inst.Brightness = v2.base
				* (
					dim * (1 + v2.amp * math.sin(now * (2 * math.pi) / v2.period + v2.phase))
					+ (state.open and v * v2.surge or v * (1 - dim) * 0.8)
				)
		end
		if not state.open and (v > 0.02 or state.lit) then
			state.lit = v > 0.02
			for _, v2 in state.neon do
				v2.p.Color = v2.c:Lerp(Color3.new(), 0.62 - math.min(v, 1) * 0.5)
			end
		end

		for _, pulse2 in state.pulses do
			local v2 = math.sin(now * (2 * math.pi) / pulse2.period + pulse2.phase) * 0.5 + 0.5
			pulse2.part.Transparency = pulse2.base + pulse2.amp * v2 * (1 - math.min(v, 1) * 0.85)
		end
		for _, tendril in state.tendrils do
			local remainder = (now + tendril.phase) / tendril.period % 1
			local v2 = remainder < 0.5 and math.sin(math.pi * remainder / 0.5) ^ 1.5 or 0
			tendril.beam.Brightness = state.tier == 0 and not state.low and 2.3 * v2 * (v * 0.6 + 1) or 0
		end
		if state.core then
			local sum = math.sin(now * (2 * math.pi) / 7) * 0.06 + 0.88 + v * 0.12
			state.core.Size = UDim2.fromScale(sum, sum)
		end
		if state.tier == 0 then
			if v > 0.05 and not state.low then
				for _, emitter in state.emitters do
					emitter.inst.Rate = emitter.base * (state.open and v * 1.4 + 1 or v * 0.8 + 0.4)
				end
				state.boosted = true
			elseif state.boosted then
				state.boosted = false
				for _, emitter in state.emitters do
					emitter.inst.Rate = emitter.base * (state.open and 1 or 0.4)
				end
			end
			if #state.arcs > 0 then
				if
					(if state.open then v > 0.7 else push > 0.5)
					and state.surgeArcs < 3
					and (now >= state.nextArc - 4 or not state.open)
				then
					state.surgeArcs += 1
					state.nextArc = now + 0.7 + math.random() * 0.8 + 4
					fireArc(state, state.arcs[math.random(1, #state.arcs)])
				elseif now >= state.nextArc then
					state.nextArc = now + 5.5 + math.random() * 7
					fireArc(state, state.arcs[math.random(1, #state.arcs)])
				end
			end
		end
	end

	currentState = state
	table.insert(state.conns, RunService.Heartbeat:Connect(update))

	local lockedMouth = vfx:FindFirstChild("Collision") and vfx.Collision:FindFirstChild("LockedMouth")
	local function door()
		if lockedMouth and lockedMouth.CanCollide == state.open then
			lockedMouth.CanCollide = not state.open
			lockedMouth.Transparency = if state.open then 1 else state.mouthT
		end
	end
	state.mouthT = lockedMouth and (lockedMouth:GetAttribute("BaseT") or lockedMouth.Transparency) or 0
	if lockedMouth then lockedMouth:SetAttribute("BaseT", state.mouthT) end
	door()
	local interior = model:FindFirstChild("Interior")
	local interior_RiftWall = interior and interior:FindFirstChild("Interior_RiftWall")
	local surfaceAppearance = interior_RiftWall and interior_RiftWall:FindFirstChildOfClass("SurfaceAppearance")
	if surfaceAppearance then
		pcall(function()
			local baseGlow = surfaceAppearance:GetAttribute("BaseGlow")
			if type(baseGlow) ~= "number" then
				baseGlow = surfaceAppearance.EmissiveStrength
				surfaceAppearance:SetAttribute("BaseGlow", baseGlow)
			end
			surfaceAppearance.EmissiveStrength = if state.open then 1.6 else baseGlow
		end)
	end
	local function again()
		if open() == state.open then
			return
		end
		for _, v in state.neon do
			v.p.Color = v.c
		end
		unbind()
		fn(model)
	end
	table.insert(state.conns, ReplicatedStorage:GetAttributeChangedSignal("Realm2Open"):Connect(again))
	table.insert(state.conns, game:GetService("Players").LocalPlayer:GetAttributeChangedSignal("StilleRole"):Connect(again))
	table.insert(state.conns, workspace:GetAttributeChangedSignal("GateHeld"):Connect(again))
	table.insert(
		state.conns,
		game:GetService("Players").LocalPlayer:GetAttributeChangedSignal("UnlockedWorlds"):Connect(again)
	)
	task.spawn(function()
		if model.Name == "ForestReturnGate" then return end
		local titleGui = vfx:FindFirstChild("Title") and vfx.Title:FindFirstChild("TitleGui")
		local count = titleGui and titleGui:FindFirstChild("Count")
		local soon = titleGui and titleGui:FindFirstChild("Soon")
		local day = titleGui and titleGui:FindFirstChild("Day")
		if not count or not soon or not day then return end
		local nums = { count.D.Num, count.H.Num, count.M.Num, count.S.Num }
		while currentState == state do
			door()
			local realm2At = ReplicatedStorage:GetAttribute("Realm2At")
			local state2 = RealmGate.State()
			local timeLeft = typeof(realm2At) == "number"
				and math.max(0, math.ceil(realm2At - workspace:GetServerTimeNow()))
				or nil
			local isSealed = timeLeft ~= nil and timeLeft > 0 and state2 == "sealed"
			local mine = RealmGate.Mine()
			local count3 = RealmGate.Count()
			local flag = math.floor(os.clock() / 4) % 2 == 0
			local text
			local text2
			if isSealed then
				if flag and RealmGate.Loaded() then
					text = mine and "YOU ARE READY!" or ("YOUR WORLDS  %d / %d"):format(count3, RealmGate.Total)
				else
					text = "OPENS SATURDAY"
				end
			elseif state2 == "paused" then
				text = "REALM II"
				text2 = "BACK IN A MOMENT"
			elseif state2 == "open" and state.open then
				text = "ALL 16 WORLDS UNLOCKED"
				text2 = "VOIDED FOREST"
			elseif state2 == "open" then
				text = "UNLOCK ALL 16 TO ENTER"
				text2 = ("%d / %d WORLDS"):format(count3, RealmGate.Total)
			else
				text = mine and "YOU ARE READY!" or ("YOUR WORLDS  %d / %d"):format(count3, RealmGate.Total)
				text2 = "THE REALM IS AWAKENING..."
			end
			if state2 == "open" and workspace:GetAttribute("GateHeld") == true then
				text = ""
				text2 = ""
			end
			count.Visible = isSealed
			day.Visible = text ~= ""
			soon.Visible = not isSealed and text2 ~= ""
			if day.Text ~= text then day.Text = text end
			if text2 and soon.Text ~= text2 then soon.Text = text2 end
			if isSealed then
				local list = { timeLeft // 86400, timeLeft // 3600 % 24, timeLeft // 60 % 60, timeLeft % 60 }
				for i = 1, 4 do
					local text3 = string.format("%02d", list[i])
					if nums[i].Text ~= text3 then nums[i].Text = text3 end
				end
			end
			task.wait(if state.tier == 2 then 1 else 0.2)
		end
	end)
	table.insert(state.conns, model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(workspace) then
			unbind()
		end
	end))
	table.insert(state.conns, vfx.AncestryChanged:Connect(function()
		if not vfx:IsDescendantOf(model) then
			unbind()
		end
	end))
end

local function find(): Instance?
	if player:GetAttribute("RealmPreview") then return workspace:FindFirstChild("ForestReturnGate") end
	local map = workspace:FindFirstChild("Map")
	local lobby = map and map:FindFirstChild("Lobby")
	local corruptionPortal = lobby and lobby:FindFirstChild("CorruptionPortal")
	return corruptionPortal and corruptionPortal:IsA("Model") and corruptionPortal or nil
end

player:GetAttributeChangedSignal("RealmPreview"):Connect(unbind)
while true do
	if currentState and currentState.model ~= find() then unbind() end
	if not currentState then
		local model = find()
		if model then
			fn(model)
		end
	end
	task.wait(0.4)
end