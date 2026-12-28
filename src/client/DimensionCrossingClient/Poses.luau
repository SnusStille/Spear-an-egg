local Poses = {}
local rad, sin = math.rad, math.sin

function Poses.mix(items, items2, p: number)
	if p <= 0 then return items end
	if p >= 1 then return items2 end
	local result = {}
	for k, item in pairs(items) do
		local item2 = items2[k] or { 0, 0, 0 }
		result[k] = {
			item[1] + (item2[1] - item[1]) * p,
			item[2] + (item2[2] - item[2]) * p,
			item[3] + (item2[3] - item[3]) * p,
		}
	end
	for k, item in pairs(items2) do
		if not items[k] then result[k] = { item[1] * p, item[2] * p, item[3] * p } end
	end
	return result
end

function Poses.add(items, items2, p)
	local result = {}
	for k, item in pairs(items) do
		result[k] = { item[1], item[2], item[3] }
	end
	for k, item in pairs(items2) do
		local v = result[k] or { 0, 0, 0 }
		result[k] = { v[1] + item[1] * p, v[2] + item[2] * p, v[3] + item[3] * p }
	end
	return result
end

function Poses.apply(object, p, items)
	local cframes = {}
	for k, item in pairs(items) do
		cframes[k] = CFrame.Angles(rad(item[1]), rad(item[2]), (rad(item[3])))
	end
	object:SetPose(p, cframes)
end

Poses.Idle = {
	RightShoulder = { 2, 0, 7 }, LeftShoulder = { 2, 0, -7 }, RightElbow = { 9, 0, 0 }, LeftElbow = { 9, 0, 0 },
}

Poses.Curious = {
	Waist = { -5, 0, 0 }, Neck = { 3, 0, 7 },
	RightShoulder = { 26, 0, 12 }, RightElbow = { 48, 0, 0 }, RightWrist = { -10, 0, 0 },
	LeftShoulder = { -8, 0, -9 }, LeftElbow = { 14, 0, 0 },
}

Poses.Resist = {
	Waist = { 16, 0, 0 }, Neck = { -22, 0, 0 },
	RightShoulder = { 38, 0, 66 }, RightElbow = { 30, 0, 0 },
	LeftShoulder = { 24, 0, -74 }, LeftElbow = { 44, 0, 0 },
}

Poses.Drag = {
	Waist = { 8, 0, 0 }, Neck = { 24, 0, 0 },
	RightShoulder = { 168, 0, 14 }, RightElbow = { 16, 0, 0 }, RightWrist = { 18, 0, 0 },
	LeftShoulder = { 158, 0, -18 }, LeftElbow = { 26, 0, 0 }, LeftWrist = { 18, 0, 0 },
	RightHip = { 6, 0, 6 }, LeftHip = { -4, 0, -6 }, RightKnee = { -14, 0, 0 }, LeftKnee = { -26, 0, 0 },
}

Poses.Skydive = {
	Waist = { 12, 0, 0 }, Neck = { 26, 0, 0 },
	RightShoulder = { 28, 0, 82 }, RightElbow = { 62, 0, 0 }, LeftShoulder = { 28, 0, -82 }, LeftElbow = { 62, 0, 0 },
	RightHip = { -18, 0, 20 }, LeftHip = { -18, 0, -20 }, RightKnee = { -48, 0, 0 }, LeftKnee = { -48, 0, 0 },
	RightAnkle = { -20, 0, 0 }, LeftAnkle = { -20, 0, 0 },
}

Poses.Dive = {
	Waist = { 4, 0, 0 }, Neck = { 30, 0, 0 },
	RightShoulder = { -32, 0, 16 }, RightElbow = { 8, 0, 0 }, LeftShoulder = { -32, 0, -16 }, LeftElbow = { 8, 0, 0 },
	RightHip = { -6, 0, 4 }, LeftHip = { -6, 0, -4 }, RightKnee = { -8, 0, 0 }, LeftKnee = { -8, 0, 0 },
	RightAnkle = { -35, 0, 0 }, LeftAnkle = { -35, 0, 0 },
}

Poses.Float = {
	Waist = { -8, 0, 0 }, Neck = { -6, 0, 0 },
	RightShoulder = { 14, 0, 34 }, RightElbow = { 26, 0, 0 }, LeftShoulder = { 14, 0, -34 }, LeftElbow = { 26, 0, 0 },
	RightHip = { 14, 0, 5 }, LeftHip = { -6, 0, -5 }, RightKnee = { -34, 0, 0 }, LeftKnee = { -16, 0, 0 },
	RightAnkle = { -24, 0, 0 }, LeftAnkle = { -24, 0, 0 },
}
Poses.Land = {
	Waist = { -20, 0, 0 }, Neck = { 12, 0, 0 },
	RightShoulder = { -14, 0, 30 }, RightElbow = { 34, 0, 0 }, LeftShoulder = { -14, 0, -30 }, LeftElbow = { 34, 0, 0 },
}

Poses.Awe = {
	Waist = { 7, 0, 0 }, Neck = { 6, 0, 0 },
	RightShoulder = { 4, 0, 9 }, RightElbow = { 14, 0, 0 }, LeftShoulder = { 4, 0, -9 }, LeftElbow = { 14, 0, 0 },
}

function Poses.windmill(a, b)
	return {
		RightShoulder = { sin(a * 9.2) * 42 * b, 0, sin(a * 6.1 + 1) * 14 * b },
		LeftShoulder = { sin(a * 8.4 + 2.3) * 46 * b, 0, sin(a * 5.7) * -12 * b },
		RightElbow = { sin(a * 10.5 + 0.6) * 22 * b, 0, 0 }, LeftElbow = { sin(a * 9.7 + 1.9) * 20 * b, 0, 0 },
		Waist = { sin(a * 7.3) * 4 * b, sin(a * 4.6) * 9 * b, 0 }, Neck = { 0, sin(a * 5.2 + 0.4) * 6 * b, 0 },
	}
end

function Poses.claw(a, b)
	return {
		RightShoulder = { sin(a * 11) * 14 * b, 0, 0 }, LeftShoulder = { sin(a * 11 + 3.1) * 14 * b, 0, 0 },
		RightElbow = { (sin(a * 11 + 0.8) * 0.5 + 0.5) * 22 * b, 0, 0 },
		LeftElbow = { (sin(a * 11 + 3.9) * 0.5 + 0.5) * 22 * b, 0, 0 },
		RightHip = { sin(a * 8.3) * 20 * b, 0, 0 }, LeftHip = { sin(a * 8.3 + 3.1) * 20 * b, 0, 0 },
		RightKnee = { (sin(a * 8.3 + 1.2) * 0.5 + 0.5) * -18 * b, 0, 0 },
		LeftKnee = { (sin(a * 8.3 + 4.3) * 0.5 + 0.5) * -18 * b, 0, 0 },
	}
end

function Poses.tumble(x)
	return {
		Waist = { sin(x * 1.9) * 14 + -8, sin(x * 1.3 + 1) * 10, 0 },
		Neck = { sin(x * 2.2 + 0.5) * 12, sin(x * 1.7) * 8, 0 },
		RightShoulder = { sin(x * 3.1) * 52 + 96, 0, sin(x * 2.3 + 1) * 24 + 44 },
		LeftShoulder = { sin(x * 2.7 + 1.7) * 56 + 84, 0, -(sin(x * 2.9 + 0.4) * 26 + 40) },
		RightElbow = { sin(x * 4.2) * 34 + 42, 0, 0 }, LeftElbow = { sin(x * 3.8 + 2.2) * 32 + 46, 0, 0 },
		RightHip = { sin(x * 2.7) * 44 + 22, 0, 12 }, LeftHip = { sin(x * 2.7 + 2.6) * 46 + 18, 0, -12 },
		RightKnee = { -(sin(x * 3.6 + 0.9) * 34 + 46), 0, 0 }, LeftKnee = { -(sin(x * 3.3 + 3) * 36 + 42), 0, 0 },
	}
end

function Poses.breathe(a, b)
	return {
		RightShoulder = { sin(a * 2.1) * 3 * b, 0, sin(a * 1.7) * 4 * b },
		LeftShoulder = { sin(a * 2.1 + 1) * 3 * b, 0, sin(a * 1.7 + 0.6) * -4 * b },
		RightElbow = { sin(a * 2.6) * 5 * b, 0, 0 }, LeftElbow = { sin(a * 2.6 + 1.3) * 5 * b, 0, 0 },
		RightHip = { sin(a * 2.3) * 4 * b, 0, 0 }, LeftHip = { sin(a * 2.3 + 2) * 4 * b, 0, 0 },
		RightKnee = { (sin(a * 2.9) * 0.5 + 0.5) * -5 * b, 0, 0 },
		LeftKnee = { (sin(a * 2.9 + 2) * 0.5 + 0.5) * -5 * b, 0, 0 },
	}
end

function Poses.rootFrom(p: Vector3, p2, vector): CFrame
	local unit = p2.Unit
	local v = -(vector - unit * vector:Dot(unit))
	if v.Magnitude < 0.001 then v = unit:Cross(Vector3.xAxis) end
	v = v.Unit
	return CFrame.fromMatrix(p, unit:Cross(v), unit, v)
end

return Poses