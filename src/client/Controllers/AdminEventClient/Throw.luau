local Throw = {}

local Rig = require(script.Parent:WaitForChild("Rig"))
local smooth = Rig.smooth
local smoother = Rig.smoother
local lerp = Rig.lerp
local clamp01 = Rig.clamp01

local rad = math.rad

local function E(value: number?, value2: number?, value3: number?): CFrame
	return CFrame.Angles(rad(value or 0), rad(value2 or 0), rad(value3 or 0))
end
local function outCubic(p)
	p = clamp01(p)
	return 1 - (1 - p) ^ 3
end

local function dirAt(cframe: CFrame, degrees: number): Vector3
	return (cframe.LookVector * math.cos(rad(degrees)) + cframe.UpVector * math.sin(rad(degrees))).Unit
end

local function readyKey(data, p, p2, p3, data2)
	local v = {}
	Rig.Armed(data, p, p2, p3, -1_000_000, data2.phase, rad(data2.pitch), v, data2.armedOpts)
	return {
		root = v.root, pose = v.pose, fL = v.fL, fwdL = v.fwdL, fR = v.fR, fwdR = v.fwdR,
		spear = v.spear, gripD = p2.len * 0.47, poleR = v.poleR, hL = v.hL, wL = v.wL or 0, poleL = v.poleL,
		look = v.look, lookW = v.lookW,
	}
end
local function windKey(data, data2, p, p2, data3, p3)
	local hipWidth, shoulderHalf = data.hipWidth, data.shoulderHalf
	local v = 0.42 + 0.04 * p3
	local v2 = 0.5 + 0.08 * p3
	local product = p3 * 0.013 * math.sin(p2 * 47 + data3.phase * 3)
	local product2 = data2
		* Vector3.new(shoulderHalf + 0.22, data.shoulderY - v + 0.38 * data.armLen + product, v2 * data.armLen)
	local spear = Rig.SpearFrame(product2, p.len * 0.47, dirAt(data2, 28 + 2 * p3), data2.RightVector)
	return {
		root = data2 * CFrame.new(0, data.standOffset - v, 0.22),
		pose = {
			Root = CFrame.Angles(0, math.rad(-18), 0),
			Waist = CFrame.Angles(math.rad(-6), math.rad(-14), 0),
			Neck = CFrame.Angles(math.rad(3), math.rad(22), 0),
			LeftElbow = CFrame.Angles(math.rad(6), 0, 0),
		},
		fL = data2 * Vector3.new(-hipWidth * 1.2, 0, -1.05), fwdL = (data2.LookVector - data2.RightVector * 0.15).Unit,
		fR = data2 * Vector3.new(hipWidth * 1.45, 0, 0.8), fwdR = (data2.LookVector + data2.RightVector * 1).Unit,
		spear = spear, gripD = p.len * 0.47, poleR = data2.RightVector * 0.8
			- data2.UpVector * 0.5
			+ data2.LookVector * 0.2,
		hL = data2 * Vector3.new(-shoulderHalf * 0.1, data.shoulderY - v + 0.12 * data.armLen, -0.95 * data.armLen), wL = 1,
		poleL = -data2.RightVector * 0.6 - data2.UpVector * 0.6,
		look = data2.Position + data2.LookVector * 300 + Vector3.new(0, 70, 0),
		lookW = 0.85,
	}
end
local function releaseKey(data, data2, p, _)
	local hipWidth, shoulderHalf = data.hipWidth, data.shoulderHalf

	local hR = data2 * Vector3.new(shoulderHalf * 0.55, data.shoulderY - 0.3 + 0.55 * data.armLen, -0.6 * data.armLen)
	local spear = Rig.SpearFrame(
		hR,
		p.len * 0.47,
		(data2.LookVector * 0.8910065241883679 + data2.UpVector * 0.45399049973954675).Unit,
		data2.RightVector
	)
	return {
		root = data2 * CFrame.new(0, data.standOffset - 0.3, -0.35),
		pose = {
			Root = CFrame.Angles(0, math.rad(16), 0),
			Waist = CFrame.Angles(math.rad(-12), math.rad(14), 0),
			Neck = CFrame.Angles(math.rad(4), math.rad(-14), 0),
		},
		fL = data2 * Vector3.new(-hipWidth * 1.2, 0, -1.05), fwdL = (data2.LookVector - data2.RightVector * 0.15).Unit,
		fR = data2 * Vector3.new(hipWidth * 1.4, 0, 0.72), fwdR = (data2.LookVector + data2.RightVector * 0.25).Unit,
		spear = spear, gripD = p.len * 0.47, hR = hR, poleR = data2.RightVector * 0.7 - data2.UpVector * 0.6,
		hL = data2 * Vector3.new(-shoulderHalf - 0.35, data.hipY + 0.35, 0.25), wL = 1, poleL = -data2.RightVector * 0.8
			+ data2.LookVector * 0.3,
		look = data2.Position + data2.LookVector * 300 + Vector3.new(0, 90, 0),
		lookW = 0.85,
	}
end
local function followKey(data, data2, _, _)
	local hipWidth, shoulderHalf = data.hipWidth, data.shoulderHalf
	return {
		root = data2 * CFrame.new(0, data.standOffset - 0.38, -0.75),
		pose = {
			Root = CFrame.Angles(0, math.rad(22), 0),
			Waist = CFrame.Angles(math.rad(-20), math.rad(18), 0),
			Neck = CFrame.Angles(math.rad(14), math.rad(-16), 0),
		},
		fL = data2 * Vector3.new(-hipWidth * 1.2, 0, -1.05), fwdL = (data2.LookVector - data2.RightVector * 0.15).Unit,
		fR = data2 * Vector3.new(hipWidth * 1.15, 0, -0.55), fwdR = data2.LookVector,
		hR = data2 * Vector3.new(-shoulderHalf * 0.2, data.hipY + 0.45, -0.72 * data.armLen), wR = 1, poleR = data2.RightVector
			* 0.6
			- data2.UpVector * 0.5,
		hL = data2 * Vector3.new(-shoulderHalf - 0.3, data.hipY + 0.2, 0.45), wL = 1, poleL = -data2.RightVector * 0.8
			+ data2.LookVector * 0.3,
		look = data2.Position + data2.LookVector * 200 + Vector3.new(0, 120, 0),
		lookW = 0.8,
	}
end
local function watchKey(data, data2, _, p, data3)
	local hipWidth = data.hipWidth
	local sin = math.sin(p * 1.4 + data3.phase)
	return {
		root = data2 * CFrame.new(0, data.standOffset - 0.06, -0.62),
		pose = {
			Waist = CFrame.Angles(rad(sin * 0.4 + 4 or 0), 0, 0), Neck = CFrame.Angles(math.rad(-3), 0, 0), RightShoulder = CFrame.Angles(math.rad(2), 0, math.rad(6)),
			LeftShoulder = CFrame.Angles(math.rad(2), 0, math.rad(-6)),
			RightElbow = CFrame.Angles(math.rad(10), 0, 0),
			LeftElbow = CFrame.Angles(math.rad(10), 0, 0),
		},
		fL = data2 * Vector3.new(-hipWidth * 1.2, 0, -1.05), fwdL = (data2.LookVector - data2.RightVector * 0.15).Unit,
		fR = data2 * Vector3.new(hipWidth * 1.15, 0, -0.55), fwdR = data2.LookVector, wR = 0, wL = 0,

		look = data2.Position + data2.LookVector * 260 + Vector3.new(0, 160, 0),
		lookW = 0.7,
	}
end

local function signalKey(data, data2, p, p2, data3)
	local shoulderHalf = data.shoulderHalf
	local product = data2 * Vector3.new(shoulderHalf * 0.3, data.shoulderY + 0.92 * data.armLen, -0.15)
	local spear = Rig.SpearFrame(
		product,
		p.len * 0.42,
		(Vector3.yAxis + data2.LookVector * 0.12).Unit,
		data2.RightVector
	)
	local readyKey2 = readyKey(data, data2, p, p2, data3)
	readyKey2.pose = {
		Root = CFrame.Angles(0, math.rad(6), 0),
		Waist = CFrame.Angles(math.rad(5), math.rad(8), 0),
		Neck = CFrame.Angles(math.rad(2), math.rad(6), 0),
		LeftShoulder = CFrame.Angles(math.rad(8), 0, math.rad(-14)),
		LeftElbow = CFrame.Angles(math.rad(20), 0, 0),
	}
	local gripD = p.len * 0.42
	readyKey2.spear = spear
	readyKey2.gripD = gripD
	readyKey2.poleR = data2.RightVector * 0.9 + data2.LookVector * 0.2
	readyKey2.wL = 0
	readyKey2.look = data3.lookLine or data2.Position + data2.LookVector * 30
	readyKey2.lookW = 0.5
	return readyKey2
end

local function pointKey(data, data2, p, p2, data3)
	local shoulderHalf = data.shoulderHalf
	local product = data2 * Vector3.new(shoulderHalf * 0.45, data.shoulderY + 0.3 * data.armLen, -0.6 * data.armLen)
	local spear = Rig.SpearFrame(
		product,
		p.len * 0.47,
		(data2.LookVector * 0.984807753012208 + data2.UpVector * 0.17364817766693033).Unit,
		data2.RightVector
	)
	local readyKey2 = readyKey(data, data2, p, p2, data3)
	readyKey2.pose = {
		Waist = CFrame.Angles(math.rad(2), math.rad(2), 0),
		Neck = CFrame.Angles(math.rad(2), 0, 0),
		LeftShoulder = CFrame.Angles(math.rad(8), 0, math.rad(-14)),
		LeftElbow = CFrame.Angles(math.rad(20), 0, 0),
	}
	local gripD = p.len * 0.47
	readyKey2.spear = spear
	readyKey2.gripD = gripD
	readyKey2.poleR = data2.RightVector * 0.8 - data2.UpVector * 0.4
	readyKey2.wL = 0
	readyKey2.look, readyKey2.lookW = data2.Position + data2.LookVector * 300 + Vector3.new(0, 40, 0), 0.85
	return readyKey2
end

local function vlerp(p, p2, alpha)
	if p and p2 then return p:Lerp(p2, alpha) end
	return p or p2
end
local function blend(data, data2, alpha, alpha2)
	alpha2 = alpha2 or alpha
	local state = {
		root = data.root:Lerp(data2.root, alpha), pose = Rig.BlendPose(data.pose, data2.pose, alpha),
		fL = vlerp(data.fL, data2.fL, alpha), fR = vlerp(data.fR, data2.fR, alpha),
		fwdL = vlerp(data.fwdL, data2.fwdL, alpha), fwdR = vlerp(data.fwdR, data2.fwdR, alpha),
		look = vlerp(data.look, data2.look, alpha), lookW = lerp(data.lookW or 0, data2.lookW or 0, alpha),
		poleR = vlerp(data.poleR, data2.poleR, alpha), poleL = vlerp(data.poleL, data2.poleL, alpha),
		hL = vlerp(data.hL, data2.hL, alpha), wL = lerp(data.wL or 0, data2.wL or 0, alpha),
		gripD = lerp(data.gripD or 0, data2.gripD or data.gripD or 0, alpha),
	}
	if data.spear and data2.spear then
		state.spear = data.spear:Lerp(data2.spear, alpha2)
	else
		state.spear = nil
	end
	if not state.spear then
		state.hR = vlerp(data.hR, data2.hR, alpha2)
		state.wR = lerp(data.wR or 1, data2.wR or 1, alpha)
	end
	return state
end

local function lift(vector3: Vector3?, p: number, p2: number)
	if not vector3 then return vector3 end
	return vector3 + Vector3.yAxis * (math.sin(math.pi * clamp01(p)) * p2)
end

function Throw.Pose(data, cframe: CFrame, p, p2: number, data2, data3, state)
	local r = data2.R
	local v
	local data4 = readyKey(data, cframe, p, p2, data3)
	local sum = data2.Stance + (data3.jit or 0)
	if sum > p2 then
		v = data4
		if data3.owner then
			local signal, point = data2.Signal, data2.Point
			if signal <= p2 then
				local data5 = signalKey(data, cframe, p, p2, data3)
				v = blend(data4, data5, smoother((p2 - signal) / 0.55))
				if point <= p2 then
					v = blend(data5, pointKey(data, cframe, p, p2, data3), smoother((p2 - point) / 0.4))
				end
			end
		end
	elseif r > p2 then
		local smoothed = smooth((p2 - data2.Charge) / (r - data2.Charge))
		local data5 = windKey(data, cframe, p, p2, data3, smoothed)
		local data6 = if data3.owner then pointKey(data, cframe, p, p2, data3) else data4
		if p2 < sum + 0.55 then
			local v2 = (p2 - sum) / 0.55
			v = blend(data6, data5, smoother(v2))

			v.fL = lift(v.fL, (v2 - 0.05) / 0.6, 0.28)
			v.fR = lift(v.fR, (v2 - 0.3) / 0.6, 0.12)
		else
			v = data5
		end
		if data2.Drive <= p2 then
			local ratio = (p2 - data2.Drive) / (r - data2.Drive)

			v = blend(data5, releaseKey(data, cframe, p, data3), smooth(ratio * 1.15), clamp01(ratio) ^ 1.9)
		end
	else
		local data5 = releaseKey(data, cframe, p, data3)
		data5.spear = nil
		if p2 < r + 0.45 then
			local v2 = (p2 - r) / 0.45
			v = blend(data5, followKey(data, cframe, p, data3), outCubic(v2))
			v.fR = lift(v.fR, (p2 - r - 0.08) / 0.34, 0.35)
		elseif p2 < r + 1.6 then
			v = blend(
				followKey(data, cframe, p, data3),
				watchKey(data, cframe, p, p2, data3),
				smoother((p2 - r - 0.45) / 1.15)
			)
		else
			v = watchKey(data, cframe, p, p2, data3)
		end
	end
	state.root, state.pose = v.root, v.pose
	state.fL, state.fwdL, state.fR, state.fwdR = v.fL, v.fwdL, v.fR, v.fwdR
	state.look, state.lookW = v.look, v.lookW
	state.hL, state.wL, state.poleL = v.hL, v.wL, v.poleL
	state.poleR = v.poleR
	if v.spear then
		state.hR, state.wR = Rig.ShaftPoint(v.spear, v.gripD), 1
	else
		state.hR, state.wR = v.hR, v.wR or 0
	end
	state.spear = v.spear
	return v.spear
end

function Throw.ReleaseFrame(data, cframe: CFrame, p)
	return releaseKey(data, cframe, p, {}).spear
end

return Throw