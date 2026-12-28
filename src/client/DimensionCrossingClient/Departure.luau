local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Departure = {}
local rad = math.rad

local function portalFx(data, crossingFx)
	local u = data.U
	local frame = data.frame
	local look = data.look
	local images = data.Config.Images
	local low = data.low
	local random = Random.new(11)
	local adornee = u.fxPart(crossingFx, CFrame.lookAt(frame.C, frame.C + frame.out))
	local fxPart = u.fxPart(
		crossingFx,
		CFrame.lookAt(frame.C, frame.C + frame.out),
		Vector3.new(frame.radius * 2.3, frame.radius * 2.3, 0.05)
	)
	local surfaceGui = u.new("SurfaceGui", {
		Face = Enum.NormalId.Front, LightInfluence = 0, Brightness = 1.5, CanvasSize = Vector2.new(512, 512),
		SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
	}, fxPart)
	local imageLabel = u.new("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = images.Opening,
		ImageColor3 = look.tint,
		ImageTransparency = 1,
	}, surfaceGui)
	local pointLight = u.new("PointLight", { Color = look.main, Range = 48, Brightness = 0, Shadows = false }, adornee)
	local list = {}
	for i = 1, if low then 6 else 12 do
		local position = frame.W(random:NextNumber(7, 24), random:NextNumber(-15, 15), random:NextNumber(0.8, 15))
		local vector = position - frame.C
		vector = (vector - frame.out * vector:Dot(frame.out)).Unit
		local cross = vector:Cross(frame.out)
		local attachment = Instance.new("Attachment")
		attachment.Parent = adornee
		attachment.WorldCFrame = CFrame.fromMatrix(position, (-frame.out * 0.5 + cross * 0.9).Unit, frame.up)
		local attachment2 = Instance.new("Attachment")
		attachment2.Parent = adornee
		attachment2.WorldCFrame = CFrame.fromMatrix(frame.C - frame.out * 1.2, -frame.out, frame.up)
		local distance = (position - frame.C).Magnitude
		local beam = u.new("Beam", {
			Attachment0 = attachment, Attachment1 = attachment2, FaceCamera = true, LightEmission = 1, LightInfluence = 0, Segments = 24,
			Texture = if i % 3 == 0 then images.FlowFine else images.FlowWisp, TextureLength = 13, TextureSpeed = i
				% 3 * 0.5
				+ 1.5,
			TextureMode = Enum.TextureMode.Wrap,
			CurveSize0 = distance * 0.45, CurveSize1 = distance * 0.25, Width0 = 0.12, Width1 = random:NextNumber(0.8, 1.6),
			Color = ColorSequence.new(if i % 2 == 0 then look.main else look.accent, look.pale), Transparency = NumberSequence.new(1),
		}, adornee)
		table.insert(list, { b = beam, at = i / 12 * 0.5 + 0.08 })
	end
	local fxPart2 = u.fxPart(
		crossingFx,
		CFrame.fromMatrix(frame.W(15, 0, 0.6), frame.side, frame.up),
		Vector3.new(30, 1, 24)
	)
	local particleEmitter = u.new("ParticleEmitter", {
		Texture = images.Dot, Rate = 0, Lifetime = NumberRange.new(0.9, 1.6), Speed = NumberRange.new(0, 1.5),
		Acceleration = -frame.out * 34 + frame.up * 11, Size = u.seq({ 0, 0.1 }, { 0.4, 0.3 }, { 1, 0.04 }), Transparency = u.seq({
			0,
			1,
		}, { 0.2, 0.3 }, { 0.8, 0.4 }, { 1, 1 }),
		LightEmission = 0.8, LightInfluence = 0,
		Color = ColorSequence.new(look.pale), Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
	}, fxPart2)
	local fxPart3 = u.fxPart(crossingFx, CFrame.new(frame.P))
	local particleEmitter2 = u.new("ParticleEmitter", {
		Texture = images.Mist, Rate = 0, Lifetime = NumberRange.new(0.45, 0.9), Speed = NumberRange.new(2, 5), SpreadAngle = Vector2.new(50, 50),
		Acceleration = -frame.out * 22 + frame.up * 3, Size = u.seq({ 0, 0.5 }, { 1, 2.1 }), Transparency = u.seq({
			0,
			0.55,
		}, { 1, 1 }),
		LightEmission = 0, LightInfluence = 1,
		Color = ColorSequence.new(Color3.fromRGB(186, 178, 200)), Rotation = NumberRange.new(0, 360), EmissionDirection = Enum.NormalId.Top,
	}, fxPart3)
	local particleEmitter3 = u.new("ParticleEmitter", {
		Texture = images.Dot, Rate = 0, Lifetime = NumberRange.new(0.4, 0.9), Speed = NumberRange.new(24, 70), SpreadAngle = Vector2.new(75, 75),
		Drag = 2.2,
		Size = u.seq({ 0, 0.55 }, { 1, 0 }), Transparency = u.seq({ 0, 0 }, { 0.7, 0.3 }, { 1, 1 }), LightEmission = 1, LightInfluence = 0,
		Color = ColorSequence.new(look.pale, look.main), EmissionDirection = Enum.NormalId.Front,
	}, adornee)
	local billboardGui = u.new("BillboardGui", {
		Size = UDim2.fromScale(0, 0),
		LightInfluence = 0,
		Brightness = 3,
		Adornee = adornee,
		AlwaysOnTop = false,
	}, adornee)
	local imageLabel2 = u.new("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = images.CoreGlow,
		ImageColor3 = look.pale,
		ImageTransparency = 1,
	}, billboardGui)

	local v = { angle = 0 }
	function v.update(p, dt)
		v.angle = (v.angle + dt * (18 + p * p * 420)) % 360
		imageLabel.Rotation = v.angle
		imageLabel.ImageTransparency = 1 - math.clamp(p * 1.15, 0, 1) * 0.62
		surfaceGui.Brightness = 1.5 + p * 3
		pointLight.Brightness = p * 5.5
		particleEmitter.Rate = (low and 26 or 64) * p
		for _, item in ipairs(list) do
			local clamped = math.clamp((p - item.at) / 0.25, 0, 1)
			local remaining = 1 - clamped * (0.35 + 0.45 * p)
			item.b.Transparency = u.seq({ 0, 1 }, { 0.3, remaining }, { 0.85, remaining }, { 1, 1 })
			item.b.Width1 = 0.8 + p * 1.6
		end
	end
	function v.scuff(position, count)
		fxPart3.CFrame = CFrame.new(position)
		particleEmitter2:Emit(count)
	end
	function v.burst()
		particleEmitter3:Emit(if low then 30 else 70)
		imageLabel2.ImageTransparency = 0
		TweenService:Create(billboardGui, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromScale(70, 70),
		}):Play()
		TweenService:Create(imageLabel2, TweenInfo.new(0.4), { ImageTransparency = 1 }):Play()
	end
	return v
end

local function muffle(state)
	state.U.hushWorld(state.maid, 0.3, 1.8)
end

local function first(state)
	local u = state.U
	local p = state.P
	local config = state.Config
	local maid = state.maid
	local frame = state.frame
	local look = state.look
	local t = config.T
	local low = state.low
	local character = state.character
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	local currentCamera = Workspace.CurrentCamera
	local crossingFx = Instance.new("Folder")
	crossingFx.Name = "CrossingFx"
	crossingFx.Parent = currentCamera
	maid:Add(crossingFx)
	local actor, v = u.makeActor(character, crossingFx)
	if not actor then
		warn("[Crossing] full sequence unavailable (" .. tostring(v) .. "); using the short one")
		return "noactor"
	end
	maid:Add(function() actor:Destroy() end)

	local rayParams = u.rayParams({ crossingFx, frame.model:FindFirstChild("VFX") })
	local y = frame.P.Y - 0.06
	local function G(a, b): Vector3
		local vector = frame.W(a, b, 0)
		return Vector3.new(vector.X, u.groundY(vector + u.UP * 2, rayParams, y), vector.Z)
	end

	local v2, v3 = u.takeCamera(maid)
	local result = u.hideCharacter(maid, character)
	local portalFx2 = portalFx(state, crossingFx)
	local sounds = state.sounds
	local v4
	task.spawn(function()
		local success, result = pcall(state.Void.build, {
			U = u,
			Config = config,
			maid = maid,
			low = low,
			kit = state.kit,
		})
		if success then
			v4 = result
		else
			warn("[Crossing] void build failed: " .. tostring(result))
		end
	end)

	local v5, v6 = frame.fs(humanoidRootPart.Position)
	v5 = math.max(v5, 3.4)
	local flat = u.flat(humanoidRootPart.CFrame.LookVector)
	local v7 = -frame.out
	local clamped = math.clamp(v5 - 4.4, 0, 1.5)

	local clamped2 = math.max(v5 - clamped - 3, 0.3)
	local standOffset = actor.standOffset
	local hipWidth = math.max(actor.hipWidth, 0.45)
	local camSide = state.camSide or 1
	local cf, fov = v3.cf, v3.fov
	actor:Show()

	state.releaseMusic = u.musicHold(0.3)
	local flag = false
	local currentDt
	local cues = u.cues({
		{ 0, function() sounds.play("Journey", 1) end },
		{ 0.25, function()
				muffle(state)
			end },
		{ t.Enter, function() portalFx2.burst() end },
	})
	local list = { 2.56, 2.88, 3.12, 3.48, 3.62 }
	local i = 1
	local v8
	local v9

	local function ground(p2, _)
		local vector = u.slerpDir(flat, v7, u.ease(p2, 0.05, 0.65))
		local cross = vector:Cross(u.UP)
		local seg = u.seg(p2, t.Slide, t.Fail)
		local value = seg * 0.55 + seg * seg * 0.45 + math.sin(seg * math.pi * 5) * 0.05 * (1 - seg)
		local product = clamped2 * math.clamp(value, 0, 1)
		local product2 = clamped * u.ease(p2, 0.7, 1.6)
		local product3 = v6 * (1 - 0.8 * u.smooth(seg))
		local ease = u.ease(p2, t.Pull, t.Slide)
		local ease2 = u.ease(p2, t.Slide, t.Fail)
		local difference = v5 - product2 - product

		local difference2 = v5
			- (clamped + 0.4) * u.ease(p2, 0.7, 1.15)
			+ 1.25 * u.ease(p2, t.Pull + 0.15, t.Slide - 0.05)
			- product
		local difference3 = v5 - (clamped - 0.4) * u.ease(p2, 1.2, 1.65) - 0.25 * ease - product
		local sum = math.sin(math.pi * u.seg(p2, 0.7, 1.15)) * 0.4
			+ math.sin(math.pi * u.seg(p2, t.Pull + 0.15, t.Slide - 0.05)) * 0.35
		local sum2 = math.sin(math.pi * u.seg(p2, 1.2, 1.65)) * 0.25 + math.sin(math.pi * u.seg(p2, 3.24, 3.5)) * 0.3
		local sum3 = G(difference2, product3) + cross * hipWidth + u.UP * sum
		local sum4 = G(difference3, product3) - cross * hipWidth + u.UP * sum2

		local sum5 = ease * 13 + ease2 * 12
		local sum6 = ease * 0.55 + ease2 * 0.6
		local result = G(difference + sum6, product3)
		local v = math.sin(math.pi * u.seg(p2, 0.7, 1.6)) * 0.12
		local position = result + u.UP * (standOffset - v - ease * 0.4 - ease2 * 0.4)
		local product4 = ease2 * 0.03 * math.sin(p2 * 43)
		local cframe = CFrame.lookAt(position, position + vector)
			* CFrame.Angles(rad(-4 * u.ease(p2, 0.5, 1.4) * (1 - ease) + sum5), 0, rad(product4 * 30))
		local mixed = p.mix(p.Idle, p.Curious, u.ease(p2, 0.45, 1.4))
		mixed = p.mix(mixed, p.add(p.Resist, p.windmill(p2, 0.35 + 0.65 * ease2), 1), ease)
		return cframe, mixed, sum4, sum3, vector, difference, product3
	end

	local function step(dt, p2)
		cues(dt)
		if result then result.step() end
		local flag2 = currentDt ~= nil
		if state.skip.fired and not flag2 then
			currentDt = dt
			flag2 = true
			sounds.stopAll(0.35)
		end

		local _position = v2.CFrame.Position
		local position
		local _ = v2.CFrame.Position + v2.CFrame.LookVector
		local target
		local v = u.UP
		local _fieldOfView = v2.FieldOfView
		local fieldOfView
		local sum = u.ease(dt, 0.2, t.Pull) * 0.32 + u.ease(dt, t.Pull, t.Enter - 0.05) * 0.68

		if dt < t.Void then
			if dt < t.Fail then
				local cframe, mixed, v10, v11, vector = ground(dt, p2)
				p.apply(actor, cframe, mixed)
				actor:Look(frame.C, u.ease(dt, 0.1, 0.9) * (1 - 0.4 * u.ease(dt, t.Pull, t.Slide)), 0.3)
				actor:LegIK("Left", v10, vector, 1)
				actor:LegIK("Right", v11, vector, 1)
				v8 = cframe.Position
				v9 = cframe
				while i <= #list and list[i] <= dt do
					portalFx2.scuff((v10 + v11) / 2 + u.UP * 0.2, if i % 2 == 0 then 4 else 7)
					i += 1
				end
			else
				local cframe, mixed, v10, v11, vector = ground(t.Fail, p2)
				v8 = v8 or cframe.Position
				local v12 = u.seg(dt, t.Fail + 0.08, t.Enter + 0.02) ^ 1.9
				local v13, v14 = frame.fs(v8)
				local result2 = frame.W(v13 * 0.45, v14 * 0.3, 6.2)
				local position2 = u.bezier2(v8, result2, frame.C - frame.out * 2.6, v12)
				local lerped = u.lerp(25, 92, u.ease(dt, t.Fail, t.Fail + 0.5))
				local degrees = 190 * u.ease(dt, t.Fail + 0.3, t.Enter - 0.15)
				local cframe2 = CFrame.lookAt(position2, position2 + v7)
					* CFrame.Angles(rad(lerped), 0, 0)
					* CFrame.Angles(0, rad(degrees), 0)
				local ease = u.ease(dt, t.Fail, t.Fail + 0.4)
				local mixed2 = p.mix(mixed, p.add(p.Drag, p.claw(dt, 1), 1), ease)
				p.apply(actor, cframe2, mixed2)
				local remaining = 1 - u.ease(dt, t.Fail, t.Fail + 0.2)
				if remaining > 0 then
					actor:LegIK("Left", v10, vector, remaining)
					actor:LegIK("Right", v11, vector, remaining)
				end
				v9 = cframe2
				local ease2 = u.ease(dt, t.Enter - 0.09, t.Enter)
				if ease2 > 0 then u.fadeActor(actor, ease2) end
			end
			actor:Commit()
			portalFx2.update(sum, p2)

			local position2 = actor:PartCF("UpperTorso").Position
			if dt < t.Pull then
				local ease = u.ease(dt, 0, t.Pull)
				local position3 = frame.W(v5 + 14 - ease * 1.2, v6 + camSide * 4.6, 2.7)
				local cframe = CFrame.lookAt(position3, position2:Lerp(frame.C, 0.45))
				local alpha = u.ease(dt, 0, 0.95)
				local lerped = cf:Lerp(cframe, alpha)
				position = lerped.Position
				target = lerped.Position + lerped.LookVector
				fieldOfView = u.lerp(fov, 60 - ease * 3, alpha)
			elseif dt < t.Fail + 0.15 then
				local seg = u.seg(dt, t.Pull, t.Fail + 0.15)
				position = frame.W(7.6 - seg * 0.6, camSide * (14 - seg), 2.2 + seg * 0.25)
					+ u.shake(dt, 0.02 + 0.05 * seg)
				target = position2 + u.UP * 0.2 - frame.out * 0.6
				fieldOfView = 49 - seg * 3
			else
				local seg = u.seg(dt, t.Fail + 0.15, t.Enter)
				local result2 = frame.fs(v8)
				position = frame.W(result2 + 8.5 - seg * 3.2, -camSide * (3.2 - seg * 1.6), 3 + seg * 2.4)
					+ u.shake(dt, 0.05 + 0.12 * seg)
				target = position2:Lerp(frame.C, 0.25 + 0.5 * seg)
				fieldOfView = 52 + seg * 13
			end
			state.cover.set(u.ease(dt, t.Enter - 0.07, t.Enter + 0.02), look.pale)
		else
			if not flag then
				flag = true
				if v4 and v4.ready then v4.lightsOn() end
				for _, child in ipairs(crossingFx:GetChildren()) do
					if child ~= actor.model then child:Destroy() end
				end
				u.fadeActor(actor, 0)
			end
			if not v4 or not v4.ready then
				state.cover.set(1, look.pale)
				v2.CFrame = v2.CFrame
				return
			end
			local v10 = v4
			local difference = dt - t.Void
			local dist = v10.dist(difference)
			local pos = v10.pos(dist)
			local frame2, v11, v12 = v10.frame(dist)
			local ease = u.ease(dt, t.Build - 0.2, t.Burst - 0.1)

			local rootFrom = p.rootFrom(pos, v12, frame2)
			local rootFrom2 = p.rootFrom(pos, (frame2 * 0.8 + v12 * 0.6).Unit, -v12)
			local v13 = math.rad(560) * (1 - u.seg(difference, 0, 3.3)) ^ 2
			local alpha = u.ease(dt, t.Forward + 0.5, t.Build + 0.4)
			local lerped = (rootFrom * CFrame.fromAxisAngle(Vector3.new(0.8, 0.2, 0.55).Unit, v13)):Lerp(
				rootFrom2,
				alpha
			)
			local mixed = p.mix(p.tumble(dt), p.add(p.Skydive, p.breathe(dt, 1), 1), u.ease(difference, 2.1, 3.4))
			mixed = p.mix(mixed, p.add(p.Dive, p.breathe(dt * 2.2, 0.5), 1), alpha)
			p.apply(actor, lerped, mixed)
			actor:Look(v10.D, u.ease(dt, t.Forward, t.Forward + 0.9) * 0.8, 0.2)
			actor:Commit()

			local ease2 = u.ease(difference, 1.2, 2.9)
			if dt < t.Close then
				local direction = (-frame2 * 0.55 + v11 * 0.75 - v12 * 0.35).Unit
				local sum2 = u.lerp(9, 13, u.ease(difference, 0, 1.2)) + 150 * ease2
				position = pos + direction * sum2
				target = pos + frame2 * (ease2 * 70)
				fieldOfView = 55 + 7 * ease2
			else
				local alpha2 = u.ease(dt, t.Forward, t.Build)
				local sum2 = v11 * 10 - frame2 * 2.5 + v12 * 1.5
				local sum3 = -frame2 * (15 - 5 * ease) + v12 * 4.5
				local v14 = sum2:Lerp(sum3, alpha2)
				v14 = v14.Unit * u.lerp(sum2.Magnitude, sum3.Magnitude, alpha2)
				position = pos + v14 + u.shake(dt, 0.03 + 0.22 * ease)
				target = (pos + frame2):Lerp(pos:Lerp(v10.D, 0.35), alpha2)
				v = (-frame2):Lerp(v12, alpha2).Unit
				fieldOfView = 46 + 12 * alpha2 + 22 * ease
			end
			local cframe = CFrame.lookAt(position, target, v)
			v10.tagGlow.ImageTransparency = if dt < t.Close then 1 - 0.85 * ease2 else 1
			v10.update(difference, p2, pos, frame2, cframe, ease)
			local max = math.max(1 - u.ease(difference, 0.04, 0.6), u.ease(dt, t.Burst - 0.2, t.Burst + 0.04))
			state.cover.set(max, look.pale:Lerp(Color3.new(1, 1, 1), u.ease(dt, t.Burst - 0.2, t.Burst)))
			if dt >= t.Burst + 0.06 then state.ask() end
		end

		if flag2 then
			state.cover.set(
				math.max(state.cover.alpha, u.seg(dt, currentDt, currentDt + 0.35)),
				Color3.fromRGB(18, 12, 38)
			)
		end
		v2.CFrame = CFrame.lookAt(position, target, v)
		v2.FieldOfView = fieldOfView
	end

	u.timeline("CrossingDeparture", step, function(x)
		return state.aborted() or currentDt and x >= currentDt + 0.4 or t.Card <= x
	end)
	state.cover.set(1)
	if v4 then v4.lightsOff() end
	if state.aborted() then return "aborted" end
	return currentDt and "skipped" or "done"
end

local function quick(state, flag)
	local u = state.U
	local config = state.Config
	local maid = state.maid
	local frame = state.frame
	local look = state.look
	local depart = config.Quick.Depart
	local currentCamera = Workspace.CurrentCamera
	local crossingFx = Instance.new("Folder")
	crossingFx.Name = "CrossingFx"
	crossingFx.Parent = currentCamera
	maid:Add(crossingFx)
	local v = if flag then nil else portalFx(state, crossingFx)
	local v2, v3
	if not flag then v2, v3 = u.takeCamera(maid) end
	state.releaseMusic = u.musicHold(0.3)
	state.sounds.play("Quick", if flag then 0.35 else 0.6)
	local flag2 = false
	u.timeline("CrossingDeparture", function(p, p2)
		if flag then
			state.cover.set(u.ease(p, 0.15, depart * 0.8), Color3.fromRGB(18, 12, 38))
			if p >= 0.4 then state.ask() end
			return
		end
		local smoothed = u.smooth(p / depart)
		local cframe = CFrame.lookAt(v3.cf.Position:Lerp(frame.C, 0.24), frame.C)
		v2.CFrame = v3.cf:Lerp(cframe, smoothed)
		v2.FieldOfView = v3.fov - 9 * smoothed
		v.update(u.ease(p, 0, 0.75), p2)
		if p >= 0.4 then state.ask() end
		if p >= 0.78 and not flag2 then
			flag2 = true
			v.burst()
		end
		state.cover.set(u.ease(p, 0.66, 0.98), look.pale)
	end, function(x) return state.aborted() or x >= depart end)
	state.cover.set(1)
	return state.aborted() and "aborted" or "done"
end

function Departure.play(state)
	if state.mode == "first" then
		local first2 = first(state)
		if first2 ~= "noactor" then return first2 end
		return quick(state, false)
	end
	return quick(state, state.mode == "reduced")
end

return Departure