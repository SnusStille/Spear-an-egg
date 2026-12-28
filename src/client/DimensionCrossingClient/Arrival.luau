local Workspace = game:GetService("Workspace")

local Arrival = {}
local rad = math.rad

local function first(data)
	local u = data.U
	local p = data.P
	local config = data.Config
	local maid = data.maid
	local frame = data.frame
	local look = data.look
	local a = config.A
	local images = config.Images
	local character = data.character
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	local currentCamera = Workspace.CurrentCamera
	local crossingFx = Instance.new("Folder")
	crossingFx.Name = "CrossingFx"
	crossingFx.Parent = currentCamera
	maid:Add(crossingFx)
	local actor, v = u.makeActor(character, crossingFx)
	if not actor then
		warn("[Crossing] full arrival unavailable (" .. tostring(v) .. "); using the short one")
		return "noactor"
	end
	maid:Add(function() actor:Destroy() end)
	local v2, v3 = u.takeCamera(maid)
	local result = u.hideCharacter(maid, character)
	local sounds = data.sounds
	local rayParams = u.rayParams({ crossingFx, frame.model:FindFirstChild("VFX") })
	local standOffset = actor.standOffset
	local hipWidth = math.max(actor.hipWidth, 0.45)

	local vector3 = Vector3.new(
		humanoidRootPart.Position.X,
		u.groundY(humanoidRootPart.Position, rayParams, humanoidRootPart.Position.Y - standOffset),
		humanoidRootPart.Position.Z
	)
	local position = vector3 + u.UP * standOffset
	local flat = u.flat(humanoidRootPart.CFrame.LookVector)
	local unit = (data.riftDir or flat + u.UP * 0.75).Unit
	local vector = u.flat(unit)
	local v4, v5 = frame.fs(humanoidRootPart.Position)
	local sign = if (-vector):Dot(frame.side) >= 0 then 1 else -1
	local result2 = frame.W(v4 + 45, -sign * 8, 7)
	local position2 = position + unit * 600

	local fxPart = u.fxPart(crossingFx, CFrame.lookAt(frame.C, frame.C + frame.out))
	local particleEmitter = u.new("ParticleEmitter", {
		Texture = images.Dot, Rate = 0, Lifetime = NumberRange.new(0.7, 1.6), Speed = NumberRange.new(8, 30), SpreadAngle = Vector2.new(60, 60),
		Drag = 1.6, Acceleration = Vector3.new(0, 3, 0),
		Size = u.seq({ 0, 0.45 }, { 1, 0 }), Transparency = u.seq({ 0, 0.1 }, { 0.6, 0.4 }, { 1, 1 }), LightEmission = 1, LightInfluence = 0,
		Color = ColorSequence.new(look.pale, look.main), EmissionDirection = Enum.NormalId.Front,
	}, fxPart)
	local pointLight = u.new("PointLight", { Color = look.pale, Range = 40, Brightness = 4, Shadows = false }, fxPart)
	local fxPart2 = u.fxPart(crossingFx, CFrame.new(position))
	local particleEmitter2 = u.new("ParticleEmitter", {
		Texture = images.Wisp, Rate = 0, Lifetime = NumberRange.new(0.5, 1.1), Speed = NumberRange.new(1, 4), SpreadAngle = Vector2.new(180, 180),
		Size = u.seq({ 0, 1.2 }, { 1, 0.2 }), Transparency = u.seq({ 0, 0.5 }, { 1, 1 }), LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(look.pale, look.accent),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60),
	}, fxPart2)
	local vector_2 = frame.W(v4 + 9.5, v5 + sign * 4.5, 2.3)
	local cross = vector:Cross(u.UP)
	local vector_3 = vector3 - vector * 16 + u.UP * 2.7 + cross * (sign * -1)
	local sum = vector3 + vector * 40 + cross * (sign * 9) + u.UP * 21
	local flat2 = u.flat(vector_2 - vector3)
	local flat3 = u.flat(vector_3 - vector3)
	local distance = (Vector3.new(vector_2.X, 0, vector_2.Z) - Vector3.new(vector3.X, 0, vector3.Z)).Magnitude
	local distance2 = (Vector3.new(vector_3.X, 0, vector_3.Z) - Vector3.new(vector3.X, 0, vector3.Z)).Magnitude
	local zoom = math.clamp(v3.zoom, 8, 18)

	local release = data.release
	local currentDt
	local cues = u.cues({
		{
			0,
			function()
				sounds.play("Arrival", 1)
				particleEmitter:Emit(if data.low then 25 else 60)
			end,
		},
		{ a.Land, function() particleEmitter:Emit(8) end },
		{
			a.Turn,
			function()
				if release then release(4.5) end
			end,
		},
		{
			a.TitleIn,
			function()
				if data.title then data.title.show(a.TitleOut - a.TitleIn) end
			end,
		},
	})
	actor:Show()
	u.fadeActor(actor, 1)

	local function step(dt, _)
		cues(dt)
		result.step()
		if data.skip.fired and not currentDt then
			currentDt = dt
			sounds.stopAll(0.4)
			if data.title then data.title.hide() end
		end

		local remaining = 1 - (1 - u.seg(dt, 0, a.Land)) ^ 2
		local bezier2 = u.bezier2(frame.C - frame.out * 1.5, frame.W(v4 * 0.5, v5 * 0.5, 9.6), position, remaining)
		local vector = u.slerpDir(frame.out, flat, u.ease(dt, a.Turn, a.Rift - 0.1))
		local cross = vector:Cross(u.UP)
		local v = math.sin(math.pi * u.seg(dt, a.Land - 0.02, a.Calm + 0.45)) ^ 1.3 * 0.85
		local product = math.sin(dt * 5) * 0.12 * (1 - u.seg(dt, 0.6, a.Land))
		local position3 = bezier2 + u.UP * (product - v)
		local v6 = 14 * (1 - u.ease(dt, 0.5, a.Land + 0.2))
		local cframe = CFrame.lookAt(position3, position3 + vector) * CFrame.Angles(rad(-v6), 0, 0)
		local mixed = p.mix(p.add(p.Float, p.breathe(dt * 1.6, 1), 1), p.Land, u.ease(dt, a.Land - 0.08, a.Land + 0.14))
		mixed = p.mix(mixed, p.add(p.Idle, p.breathe(dt, 0.5), 1), u.ease(dt, a.Land + 0.25, a.Calm + 0.6))
		mixed = p.mix(mixed, p.add(p.Awe, p.breathe(dt, 0.5), 1), u.ease(dt, a.Rift - 0.5, a.Rift + 0.6))
		mixed = p.mix(mixed, p.Idle, u.ease(dt, a.Handover, a.End))
		p.apply(actor, cframe, mixed)
		local product2 = u.ease(dt, a.Calm, a.Calm + 0.6) * (1 - u.ease(dt, a.Handover, a.End))
		local lerped = result2:Lerp(position2, u.ease(dt, a.Turn + 0.1, a.Rift))
		actor:Look(lerped, product2, 0.3)
		local ease = u.ease(dt, a.Land - 0.22, a.Land)
		if ease > 0 then
			local seg = u.seg(dt, a.Turn, a.Rift - 0.1)
			local v7 = math.sin(math.pi * u.seg(seg, 0.05, 0.5)) * 0.22
			local v8 = math.sin(math.pi * u.seg(seg, 0.5, 0.95)) * 0.22
			actor:LegIK("Left", vector3 - cross * hipWidth + u.UP * v7, vector, ease)
			actor:LegIK("Right", vector3 + cross * hipWidth + u.UP * v8, vector, ease)
		end
		actor:Commit()
		local ease2 = u.ease(dt, 0.12, 0.55)
		if dt < 0.7 then u.fadeActor(actor, 1 - ease2) end
		fxPart2.CFrame = CFrame.new(position3)
		particleEmitter2.Rate = (data.low and 10 or 22) * (1 - u.ease(dt, 0.4, a.Calm + 0.5))
		pointLight.Brightness = 4 * (1 - u.ease(dt, 0.2, 1.6))

		local position4 = actor:PartCF("UpperTorso").Position
		local ease3 = u.ease(dt, a.Turn - 0.2, a.Rift + 0.5)
		local slerpDir = u.slerpDir(flat2, flat3, ease3)
		local ease4 = u.ease(dt, a.Rift, a.Handover)
		local position5 = Vector3.new(vector3.X, 0, vector3.Z)
			+ slerpDir * (u.lerp(distance, distance2, ease3) - ease4 * 1.3)
			+ u.UP * u.lerp(vector_2.Y, vector_3.Y, ease3)
		local target = frame.C
			:Lerp(position4, u.ease(dt, 0.15, 1.2))
			:Lerp(sum, u.ease(dt, a.Turn + 0.15, a.Rift + 0.55))
		local fieldOfView = u.lerp(50, 66, ease3) - ease4 * 2
		local cframe2 = CFrame.lookAt(position5, target)

		local alpha = u.ease(dt, a.Handover, a.End)
		if alpha > 0 then
			local target2 = position + u.UP * 1.5
			local unit = (flat * 0.9781476007338057 + u.UP * -0.20791169081775934).Unit
			local cframe3 = CFrame.lookAt(target2 - unit * zoom, target2)
			cframe2 = cframe2:Lerp(cframe3, alpha)
			v3.exit = cframe3
			fieldOfView = u.lerp(fieldOfView, v3.fov, alpha)
		end
		v2.CFrame = cframe2
		v2.FieldOfView = fieldOfView

		local remaining2 = 1 - u.ease(dt, 0.1, 1)
		if currentDt then
			remaining2 = math.max(remaining2, math.sin(math.pi * u.seg(dt, currentDt, currentDt + 0.5)))
		end
		data.cover.set(remaining2, if currentDt then Color3.fromRGB(18, 12, 38) else look.pale)
	end

	u.timeline("CrossingArrival", step, function(x)
		return data.aborted() or currentDt and x >= currentDt + 0.25 or a.End <= x
	end)
	if data.title then data.title.hide() end
	return data.aborted() and "aborted" or currentDt and "skipped" or "done"
end

local function quick(data, flag): string
	local u, config, look = data.U, data.Config, data.look
	local arrive = config.Quick.Arrive
	if not flag then data.sounds.play("Quick", 0.5, { at = 0.72 }) end
	u.timeline("CrossingArrival", function(p)
		data.cover.set(1 - u.ease(p, 0.1, arrive), if flag then Color3.fromRGB(18, 12, 38) else look.pale)
	end, function(x) return data.aborted() or x >= arrive end)
	data.cover.set(0)
	return "done"
end

function Arrival.play(data)
	if data.mode == "first" then
		local first2 = first(data)
		if first2 ~= "noactor" then return first2 end
		return quick(data, false)
	end
	return quick(data, data.mode == "reduced")
end

return Arrival