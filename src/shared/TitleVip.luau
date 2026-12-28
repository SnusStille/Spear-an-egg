local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TitleVip = {}
local newVector3, newCFrame, Angles = Vector3.new, CFrame.new, CFrame.Angles
local sin = math.sin
local cos = math.cos
local max = math.max
local min = math.min
local abs = math.abs
local rad = math.rad
local floor = math.floor
local white = Color3.new(1, 1, 1)
local function C(red, green, blue): Color3
	return Color3.fromRGB(red, green, blue)
end
local function s(p, p2, value: number?): number
	return sin(p * 2 * math.pi / p2 + (value or 0))
end
local function sm(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function win(p, p2, p3, p4, p5, p6)
	local remainder = p % p2
	return sm((remainder - p3) / (p4 - p3)) * (1 - sm((remainder - p5) / (p6 - p5)))
end
local function back(value, value2: number?)
	value = math.clamp(value, 0, 1)
	value2 = value2 or 1.5
	return 1 + (value2 + 1) * (value - 1) ^ 3 + value2 * (value - 1) ^ 2
end
local function mixl(list, list2, p)
	local result = {}
	for i = 1, 6 do
		result[i] = (list[i] or 0) + ((list2[i] or 0) - (list[i] or 0)) * p
	end

	return result
end
local c = C(255, 178, 28)
local c2 = C(255, 214, 96)
local c0 = C(255, 240, 184)
local result = C(120, 210, 255)

function TitleVip.Mode(kind: string, p: number)
	if kind == "VIPStand" then return 1, 0, p, 0 end
	if kind ~= "VIPShow" then return 0, p, 0, 0 end
	local rounded = floor(p / 19)
	local difference = p - rounded * 19
	if difference < 10.6 then
		local result = sm((difference - 10.25) / 0.7)
		if rounded > 0 then
			result = max(result, 1 - sm((difference + 0.35) / 0.7))
		end
		return result, difference, 0, sm((difference - 10.2) / 0.4)
	end
	local v = difference - 10.6
	return max(0, min(sm((v + 0.35) / 0.7), 1 - sm((v - 8.05) / 0.7))), if v > 4.2 then 0 else 10.6, v, 1
end
local function yaw(x: number)
	local v = (x % 11 - 6.5) / 2
	if v <= 0 or v >= 1 then return 0 end
	if v < 0.2 then
		return -16 * sm(v / 0.2)
	end
	if v < 0.84 then
		return -16 + 388 * sm((v - 0.2) / 0.64)
	end

	return 372 - 12 * sm((v - 0.84) / 0.16)
end

local la = { -8, 38, 24, 74 }
local function chair(p, flag)
	local result = win(p, 11, 3.3, 3.8, 4.6, 5.2)
	local result2 = win(p, 11, 4, 4.06, 4.14, 4.3)
	local result3 = win(p, 11, 6.25, 6.7, 8.2, 8.75)
	local result4 = s(p, 4.6)
	local remaining = 1 - max(result, result3)
	local remaining2 = 1 - sm(p / 0.75)
	return {
		float = 0.9, seat = true,
		root = { 0, sin(math.pi * math.clamp(p / 0.8, 0, 1)) * 0.85, -0.8 * remaining2, 0, yaw(p), 0 },
		W = { remaining * 5 + 5 + result4 - 14 * remaining2, remaining * -5 + 6 * result, remaining * 7 },
		N = { -3 + 6 * result - 2 * result3 + 0.8 * result4, remaining * 9 * s(p, 9.2) - 10 * result, remaining * -9 },
		RA = mixl(mixl({ 24, 15, -4, 62, 4 }, { 100, 34, 6, 72 - 34 * result2, -8 }, if flag then 0 else result), {
			30, 22, 0, 62, 4,
		}, result3),
		LA = mixl(mixl({ 34, 24, 16, 122, 8 }, if flag then { 100, 34, 6, 72 - 34 * result2, -8 } else {
			26, 17, -4, 62, 4,
		}, result), { 26, 17, -4, 62, 4 }, result3),
		RL = mixl({ 86, 8, 84 }, { 104, 5, 104 }, result3), LL = mixl(
			{ 98, -10, 42 + 5 * s(p, 1.7) },
			{ 104, 5, 104 },
			result3
		),
	}
end

local function stand(p)
	local result = win(p, 8.4, 0.9, 1.45, 1.75, 2.25)
	local result2 = win(p, 8.4, 1.75, 2.25, 4.9, 5.1)
	local result3 = win(p, 8.4, 4.75, 4.98, 5, 5.12)
	local result4 = win(p, 8.4, 5, 5.16, 5.4, 5.8)
	local result5 = win(p, 8.4, 5.5, 6, 7.3, 8)
	local result6 = win(p, 8.4, 6.3, 6.37, 6.3999999999999995, 6.75)
	local result7 = s(p, 4.2)
	local result8 = mixl(mixl(mixl({ 4, 12, 4, 20 }, { 152, 20, 0, 62, 0 }, result), {
		66 - 14 * result3,
		30,
		-6,
		76 + 8 * result3,
		14,
	}, result2), { 118, 24, 0, 34, 10 }, result4)
	local list = { 26, 64, -16, 26, 18 }
	return {
		root = { 0, 0.86, 0 }, W = { 3 + result7 + 5 * result5 - 5 * result6, 8 * result2 - 4 * result5, 2 * result2 },
		N = {
			2 + 12 * result * 0.6 + 11 * result4 + 5 * result5 - 11 * result6,
			20 * result2,
			5 * result2 + 2 * result7,
		},
		RA = mixl(la, list, result5), LA = mixl(result8, list, result5), RL = { -4, 10, 4 + 5 * result6, 16 },
		LL = { 14, 9, 18 + 5 * result6, 8 },
	}
end
function TitleVip.Poses(self)
	self.Up = self.Up or {}
	self.View.VIP, self.View.VIPStand, self.View.VIPShow = 1.62, 1.3, 1.62
	self.Up.VIP, self.Up.VIPStand, self.Up.VIPShow = 1, 0.45, 1
	self.Float.VIP, self.Float.VIPStand, self.Float.VIPShow = 0.9, 0.86, 0.86
	self.List.VIP, self.List.VIPStand = chair, stand
	function self.List.VIPShow(p, p2)
		local mode, v, v2 = TitleVip.Mode("VIPShow", p)
		self.View.VIPShow, self.Up.VIPShow = 1.62 - 0.32 * mode, 1 - 0.55 * mode
		if mode <= 0.001 then return chair(v, p2) end
		if mode >= 0.999 then return stand(v2) end
		return { a = chair(v, p2), b = stand(v2), u = mode, hop = sin(math.pi * mode) * 0.75 }
	end
end

function TitleVip.Still(p: number): CFrame
	local mode = TitleVip.Mode("VIPShow", p)
	return newCFrame(0, sin(math.pi * mode) * 0.5 + 0.86, -1.72 * (1 - mode))
end
function TitleVip.Stances(self, p, callback)
	local function throne()
		return { 1.36, -0.8, -0.9, 0.02, 1, 0.02, lead = 3.8, up = true, pole = { 0.9, -0.6, 0.3 } }
	end
	local function up(p2)
		return p.mix({ 0, -0.52, -0.98, 0.03, 0.74, 0.68, lead = 4.5, pole = { 0.8, -0.6, 0.1 } }, {
			0.7,
			0.5,
			-0.7,
			0.12,
			1,
			0.02,
			lead = 3.4,
			pole = { 0.8, -0.6, 0.1 },
		}, win(p2, 8.4, 5.5, 6, 7.3, 8))
	end
	function self.VIP(_)
		return throne()
	end
	function self.VIPStand(p)
		return up(p)
	end
	function self.VIPShow(p2)
		local mode, _, v = TitleVip.Mode("VIPShow", p2)
		return p.mix(throne(), up(v), mode)
	end
	callback({ "VIP", "VIPStand", "VIPShow" }, { W = { 6, 0, 0 }, N = { 4, 0, 0 }, LA = la, e = "spin", k = 2 })
end

local function store(): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets") or ReplicatedStorage:WaitForChild("Assets", 10)
	return assets and assets:WaitForChild("VipThrone", 10)
end
if RunService:IsClient() and RunService:IsRunning() then
	task.delay(4, function()
		local instance = store()
		if instance then
			pcall(function()
				game:GetService("ContentProvider"):PreloadAsync(instance:GetChildren())
			end)
		end
	end)
end

local list = {
	{ "Seat", 0.12, 0.34, Vector3.new(0, -4.5, 0), Vector3.new(0, 2.4, 0) },
	{ "ArmL", 0.3, 0.3, Vector3.new(5, 1.2, 0), Vector3.new(0, 0, -1.6) },
	{ "ArmR", 0.36, 0.3, Vector3.new(-5, 1.2, 0), Vector3.new(0, 0, 1.6) },
	{ "Back", 0.4, 0.32, Vector3.new(0, 1.5, 6), Vector3.new(1.5, 0, 0) },
	{ "Crest", 0.62, 0.28, Vector3.new(0, 6.5, 0), Vector3.new(0, 1.4, 0) },
}

function TitleVip.Looks(_, callback, data)
	local k = data.K
	local t = data.K.T
	local face = data.FACE
	local function coins(p, cframe, p2, value: number?)
		data.burst(p, cframe, {
			{
				"motifLoop",
				p2,
				{
					tex = t.coin,
					s = 0.6 * (value or 1),
					c = c,
					l = C(255, 244, 190),
					spread = Vector2.new(64, 64),
					sp = 6.4 * (value or 1),
					life = 0.5,
					set = { Acceleration = Vector3.new(0, -30, 0) },
				},
			},
			{ "spark", p2, { s = 0.7 * (value or 1), spread = Vector2.new(80, 80), sp = 0.6 } },
		}, { life = 3 })
	end
	local function ribbon(object, data)
		local host = k.Host(object.folder, newCFrame(0, -500, 0))
		local attachment = Instance.new("Attachment")
		local attachment2 = Instance.new("Attachment")
		attachment.Parent = host
		attachment2.Parent = host
		attachment.Position, attachment2.Position = data.a, data.b
		local trail = Instance.new("Trail")
		local cam = data.cam == true
		local life = data.life
		trail.Attachment0 = attachment
		trail.Attachment1 = attachment2
		trail.FaceCamera = cam
		trail.Lifetime = life
		trail.MinLength = 0.12
		local tex = data.tex or ""
		local textureMode = if data.len then Enum.TextureMode.Wrap else Enum.TextureMode.Stretch
		local len = data.len or 1
		trail.Texture = tex
		trail.TextureMode = textureMode
		trail.TextureLength = len
		trail.LightEmission, trail.LightInfluence, trail.Brightness = data.le or 0.6, 0, data.br or 1.6
		trail.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, data.c0 or c0),
			ColorSequenceKeypoint.new(0.22, data.c1 or c2),
			ColorSequenceKeypoint.new(1, data.c2 or C(255, 132, 12)),
		})
		local tr = data.tr or 0.1
		if data.soft then
			trail.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.05, 0.75),
				NumberSequenceKeypoint.new(0.2, tr),
				NumberSequenceKeypoint.new(0.55, 1 - (1 - tr) * 0.6),
				NumberSequenceKeypoint.new(1, 1),
			})
			trail.WidthScale = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.06, 0.38),
				NumberSequenceKeypoint.new(0.14, 0.78),
				NumberSequenceKeypoint.new(0.24, 1),
				NumberSequenceKeypoint.new(1, data.w1 or 0.1),
			})
		else
			trail.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, tr),
				NumberSequenceKeypoint.new(0.5, 1 - (1 - tr) * 0.6),
				NumberSequenceKeypoint.new(1, 1),
			})
			trail.WidthScale = NumberSequence.new(1, data.w1 or 0.1)
		end
		trail.Enabled = false
		trail.Parent = host
		return { host = host, trail = trail }
	end

	local function build(object)
		local result = store()
		assert(result, "VipThrone is missing")
		local preview = object.src.preview == true
		local function mesh(key: string, value: number?)
			local titleProp = result[key]:Clone()
			titleProp.Name, titleProp.LocalTransparencyModifier, titleProp.Archivable = "TitleProp", 1, false
			if value then titleProp.Size *= value end
			titleProp.CFrame, titleProp.Parent = newCFrame(0, -500, 0), object.folder
			table.insert(object.props, titleProp)
			return titleProp, newCFrame(result[key]:GetAttribute("C") * (value or 1))
		end

		local function clock(object)
			return if preview and object.src.now then object.src.now else object.pt
		end
		local function weight(object)
			return if preview then object.g else object:W("idle")
		end
		local titleProp, v = mesh("Dais")
		local list2 = {}
		local titleProps = {}
		for i, item in ipairs(list) do
			local titleProp2, at = mesh(item[1])
			list2[i] = { m = titleProp2, at = at, t0 = item[2], d = item[3], from = item[4], turn = item[5] }
			titleProps[i] = titleProp2
		end
		local y
		local flag = false
		local currentWeight = 0
		local list3 = {}
		if not preview then
			for i = -1, 1, 2 do
				list3[#list3 + 1] = ribbon(object, {
					a = newVector3(i * 2.7, 4.75, 0.95),
					b = newVector3(i * 2.7, 3.85, 0.95),
					life = 0.4,
					tex = t.fine,
					len = 5,
					tr = 0.1,
					w1 = 0.1,
					le = 1,
					br = 2,
				})
			end
		end

		object:tick(function(object, _, p)
			local weight2 = weight(object)
			local clock2 = clock(object)
			local mode, v2, v3, v4 = TitleVip.Mode(object.id, clock2)

			if not preview and currentWeight > 0.9 and weight2 < 0.9 and flag then
				coins(object, object.feetCF * newCFrame(0, 2.4, 0), 9)
				flag = false
			end
			currentWeight = weight2
			object:alpha({ titleProp }, weight2)
			if weight2 < 0.01 then
				object:alpha(titleProps, 0)
				y = nil
				flag = false
				for _, item in ipairs(list3) do
					item.trail.Enabled = false
				end
				return
			end
			local v5 = if object.id == "VIPStand" or object.id == "VIPShow" and mode > 0.5 then v3 else v2
			if object.id == "VIPShow" and clock2 > 1 then v5 = 9 end

			titleProp.CFrame = object.feetCF * newCFrame(0, -0.86 * (1 - back(v5 / 0.32, 1.1)) - 0.02, 0) * v
			local product = (1 - v4) * weight2
			if product < 0.01 or mode > 0.9 then
				object:alpha(titleProps, 0)
				y = nil
				for _, item in ipairs(list3) do
					item.trail.Enabled = false
				end
				return
			end

			local y2 = object.src.cf("LowerTorso").Position.Y
				- object.feetCF.Position.Y
				- (object.src.still and 0.85 or 0)
			if y == nil then
				y = y2
			elseif v4 > 0 or mode > 0 then
				y = y
			else
				y += (y2 - y) * min(1, p * (v2 < 1.3 and 16 or 4))
			end
			local cframe = object.feetCF * newCFrame(0, y, 0) * Angles(0, rad(yaw(v2)), 0)
			for _, item in ipairs(list2) do
				local back2 = back((v2 - item.t0) / item.d, 1.25)
				local sum = max(1 - back2, v4 * 0.55) + (preview and 0 or 0.12 * (1 - weight2))
				local sum2 = max(0, 1 - math.clamp((v2 - item.t0) / item.d, 0, 1)) + v4 * 0.3
				item.m.CFrame = cframe
					* newCFrame(item.from * sum)
					* item.at
					* Angles(item.turn.X * sum2, item.turn.Y * sum2, item.turn.Z * sum2)
				object:alpha({ item.m }, product * sm((v2 - item.t0) / 0.12))
			end
			if not flag and v2 >= 0.9 and v2 < 1.9 then
				flag = true
				if not preview then
					data.shock(object, 6.2, c2, 0.75)
					data.burst(object, cframe * newCFrame(0, 5, 0.8), {
						{ "glint", 7, { s = 1.2, l = white } },
						{ "spark", 18, { s = 0.9, sp = 0.8 } },
					}, { size = Vector3.new(5, 1.6, 0.6), life = 1.6 })
				end
			end
			local enabled = abs(yaw(v2)) > 20 and yaw(v2) < 366
			for _, item in ipairs(list3) do
				item.host.CFrame = cframe
				if item.trail.Enabled ~= enabled then item.trail.Enabled = enabled end
			end
		end)

		local titleProp2, v2 = mesh("Crown", 0.88)
		local v3 = 0.86
		local lastValue = -9
		local sum = 0
		local ry = 0
		local v4
		local function overHats(p)
			local char = p.src.char or p.src.actor and p.src.actor.model
			local head = char and char:FindFirstChild("Head")
			if not head then return end
			local halfY = head.Size.Y / 2
			for _, accessory in ipairs(char:GetChildren()) do
				local handle = accessory:IsA("Accessory") and accessory:FindFirstChild("Handle")
				if handle and handle:IsA("BasePart") then
					local localPoint = head.CFrame:PointToObjectSpace(handle.Position)
					if abs(localPoint.X) < 0.9 and abs(localPoint.Z) < 0.9 and localPoint.Y > 0.1 then
						halfY = max(halfY, min(2.2, localPoint.Y + handle.Size.Y / 2 - 0.12))
					end
				end
			end
			v3 = halfY + 0.26
		end
		object:tick(function(object, p, p2)
			local hidden = object.src.scene and object.src.actor.hidden
			object:alpha({ titleProp2 }, if hidden then 0 else min(1, object.g * 5))
			if object.g < 0.01 or object.src.scene then return end
			if p - lastValue > 2 then
				lastValue = p
				pcall(overHats, object)
			end
			sum += ((object.hot or 0) - sum) * min(1, p2 * 8)
			local result = object.src.cf("Head")
			local cframe = result * newCFrame(0, v3 + sum * 0.22, 0.02) * Angles(-0.05, sum * 2.4, 0.09)
			local currentCFrame = cframe
			local alpha = weight(object)
			local mode, _, v = TitleVip.Mode(object.id, clock(object))
			if mode > 0.5 and alpha > 0.01 and not object.src.still then
				local remainder = v % 8.4
				local result2 = win(v, 8.4, 1.9, 2.6, 5, 5.2)
				ry += p2 * (15 * result2)
				local result3 = object.src.cf("LeftHand")
				local cframe2 = newCFrame(result3.Position + Vector3.new(0, 0.62, 0))
					* Angles(sin(p * 9) * 0.12 * result2, ry, 0.14 * result2)
				if remainder >= 5.1 then
					v4 = v4 or cframe2
					if remainder < 6.3 then
						local value = (remainder - 5.1) / 1.2000000000000002
						currentCFrame = newCFrame(
							v4.Position:Lerp(cframe.Position, sm(value)) + newVector3(0, 6.6 * value * (1 - value), 0)
						)
							* v4.Rotation:Lerp(cframe.Rotation, sm(value))
							* Angles(-4 * math.pi * sm(value), 0, 0)
					else
						local v5 = remainder - 6.3
						currentCFrame = cframe
							* newCFrame(0, math.exp(-v5 * 9) * -0.14 * cos(v5 * 26), 0)
							* Angles(0, 0, math.exp(-v5 * 5) * 0.16 * sin(v5 * 22))
						ry = 0
					end
				else
					v4 = nil
					currentCFrame = cframe:Lerp(cframe2, sm((remainder - 1.45) / 0.25))
				end
				currentCFrame = cframe:Lerp(currentCFrame, alpha)
			else
				v4 = nil
			end
			titleProp2.CFrame = currentCFrame * v2
		end)
		if object.src.scene then
			pcall(overHats, object)
			local actor = object.src.actor
			local commit = actor.Commit
			function actor.Commit(p, ...)
				commit(p, ...)
				if not object.dead and p.cf and p.cf.Head then
					titleProp2.CFrame = p.cf.Head
						* newCFrame(0, v3 + sum * 0.22, 0.02)
						* Angles(-0.05, sum * 2.4, 0.09)
						* v2
				end
			end
		end

		local list4 = ({})
		local sum2 = 1.9
		local sum3 = 2.7
		for i = 1, 3 do
			list4[i] = mesh("Gem", 0.86)
		end
		object:tick(function(object, p, p2)
			object:alpha(
				list4,
				if object.src.scene and (object.src.actor.hidden or object.mv > 0.6) then 0 else min(1, object.g * 2)
			)
			if object.g < 0.01 then return end
			local weight2 = weight(object)
			local mode, v = TitleVip.Mode(object.id, clock(object))
			local product = weight2 * (1 - mode)

			local v5
			if object.charge then
				v5 = sm((1.1 - (p - object.charge)) / 0.5) * sm((p - object.charge) / 0.2)
			else
				v5 = 0
			end
			local product2 = win(v, 11, 4, 4.15, 4.5, 5.4) * product
			sum2 += (1.9 + 0.5 * weight2 * mode + 1.75 * product - 0.9 * v5 + 0.7 * product2 - sum2) * min(1, p2 * 6)
			sum3 += (2.7 + (object.lift or 0) * 0.6 + 1.6 * product + 1.2 * product2 - sum3) * min(1, p2 * 6)
			object.gemA = (object.gemA or 0) + p2 * (0.95 + 6 * v5 + 3.4 * product2)
			for i, item in ipairs(list4) do
				local angle = object.gemA + i / 3 * 2 * math.pi
				item.CFrame = newCFrame(
					object.feetCF.Position
						+ newVector3(cos(angle) * sum2, sum3 + sin(p * 1.4 + i * 2.1) * 0.42, sin(angle) * sum2)
				)
					* Angles(0.14, p * 1.5 + i, 0.08)
			end
		end)
		if preview then return end

		object:layer("base", "over", "glint", 1.2, { s = 0.5, l = C(255, 246, 210), shape = "Box" })
		object:layer("idle", "above", "spark", 6, {
			s = 0.4,
			shape = "Box",
			spread = Vector2.new(180, 180),
			sp = 0.05,
			life = 3.2,
			set = { Acceleration = Vector3.new(0, -1.5, 0) },
		})
		object:layer("idle", "round", "glint", 1.6, { s = 0.6, l = white, shape = "Box" })
		object:light("idle", "above", C(255, 224, 156), 0.9, 13)
		object:flat("idle", { tex = t.rays, size = 11, c = c, b = 1.2 }, function(data, p)
			local mode = TitleVip.Mode(data.id, data.pt)
			return {
				cf = newCFrame(data.feetCF.Position)
					* data.feetCF.Rotation
					* newCFrame(0, 4.2 + 1.6 * (1 - mode), 2.2)
					* face,
				spin = p * 0.14,
				a = 0.3,
				size = 9 + 5 * (1 - mode),
			}
		end)
		if object.id ~= "VIPStand" then
			local function at(p, fn)
				if object.id == "VIP" then
					object:cyc(11, p, fn)
				else
					object:cyc(19, p, fn)
				end
			end
			at(4.06, function()
				local result = object.src.cf(
					object.src.char and object.src.char:GetAttribute("SpearDrawn") == true and "LeftHand" or "RightHand"
				)
				data.burst(object, newCFrame(result.Position + Vector3.new(0, 0.5, 0)), {
					{ "spike", 1, { s = 0.2, c = c2, l = white } },
					{ "spark", 10, { s = 0.5 } },
				})
				data.shock(object, 7.5, c2, 0.7)
				coins(object, object.feetCF * newCFrame(0, 1, -0.4), 16)
			end)
		end
	end

	local function lands(object)
		if object.id == "VIP" or object.src.preview then return end
		local function go()
			local position = object.src.cf("Head").Position + Vector3.new(0, 1.1, 0)
			data.burst(object, newCFrame(position), {
				{ "spike", 1, { s = 0.24, c = c2, l = white } },
				{ "glint", 5, { s = 1, l = white } },
				{ "spark", 14, { s = 0.7 } },
			}, { size = Vector3.new(1.8, 0.4, 1.8), life = 1.4 })
			data.shock(object, 5.4, c2, 0.7)
			coins(object, object.feetCF * newCFrame(0, 1, 0), 10)
		end
		if object.id == "VIPStand" then
			object:cyc(8.4, 6.3, go)
		else
			object:cyc(19, 16.9, go)
		end
	end

	local function trail(object)
		if object.src.preview then return end
		local v = if object.src.scene then 1.7 else 1
		local ribbon2 = ribbon(object, {
			soft = true,
			a = newVector3(v * -1.75, 0.1, -2.9),
			b = newVector3(v * 1.75, 0.1, -2.9),
			life = 0.95,
			tex = t.smokey,
			len = 9,
			tr = 0,
			w1 = 0.45,
			le = if workspace:GetAttribute("Dimension") == "Corruption" then 1 else 0.35,
			br = 2,
			c0 = c2,
			c1 = c,
			c2 = C(255, 140, 16),
		})
		local ribbon3 = ribbon(object, {
			soft = true,
			a = newVector3(v * -1.15, 0.14, -2.4),
			b = newVector3(v * 1.15, 0.14, -2.4),
			life = 0.8,
			tex = t.flow,
			len = 7,
			tr = 0,
			w1 = 0.2,
			le = 0.9,
			br = 2.6,
			c0 = c0,
			c1 = c2,
			c2 = c,
		})
		local list = {}
		if not object.low then
			for i = -1, 1, if object.src.scene then 1 else 2 do
				list[#list + 1] = {
					i = i,
					r = ribbon(object, {
						soft = true,
						a = newVector3(0, v * 0.25, 0),
						b = newVector3(0, v * -0.25, 0),
						cam = true,
						life = if object.src.scene then 0.6 else 0.45,
						tr = 0.05,
						w1 = 0,
						le = 0.75,
						br = 1.6,
						c0 = c2,
						c1 = c,
						c2 = C(255, 150, 20),
					}),
				}
			end
		end
		local position
		object:tick(function(data, p)
			local feetCF = data.feetCF
			local flag = position ~= nil and (feetCF.Position - position).Magnitude > 16
			position = feetCF.Position
			local enabled = data.vis and data.g > 0.25 and data.mv > 0.3 and data.lod > 0.4 and not flag
			local host = ribbon2.host
			local host2 = ribbon3.host
			host.CFrame = feetCF
			host2.CFrame = feetCF
			local enabled2 = enabled and not data.src.scene and not data.air
			if ribbon2.trail.Enabled ~= enabled2 then
				local trail2 = ribbon2.trail
				local trail3 = ribbon3.trail
				trail2.Enabled = enabled2
				trail3.Enabled = enabled2
			end
			local result = data.src.cf("UpperTorso")
			for _, item in ipairs(list) do
				item.r.host.CFrame = newCFrame(result.Position)
					* feetCF.Rotation
					* newCFrame(item.i * (sin(p * 6) * 0.4 + 0.8) * v, sin(p * 8 + item.i * 1.6) * 0.5 + -0.35, 0.55)
				if item.r.trail.Enabled ~= enabled then item.r.trail.Enabled = enabled end
			end
			if flag then
				ribbon2.trail:Clear()
				ribbon3.trail:Clear()
				for _, item in ipairs(list) do
					item.r.trail:Clear()
				end
			end
		end)
		object:layer("move", "feet", "spark", 14, { s = 0.5, sp = 0.25, spread = Vector2.new(60, 60), life = 1.3 })
		object:layer("move", "body", "glint", 4, { s = 0.7, l = white, shape = "Box" })
	end

	local function giant(p, cframe: CFrame, p2: number, data)
		local result = store()
		if not result or p.dead then return end
		local titleProp = result.Big:Clone()
		titleProp.Name, titleProp.Archivable, titleProp.LocalTransparencyModifier = "TitleProp", false, 1
		local size = titleProp.Size
		local c = result.Big:GetAttribute("C")
		titleProp.Parent = p.folder
		local v = math.random() * 6
		k.Run(data.dur, function(x)
			if not titleProp.Parent then return false end
			local product = x * data.dur
			local clamped = math.clamp(product / data.inn, 0, 1)
			local result = sm((product - (data.dur - data.out)) / data.out)
			local product2 = p2
				* (1 + (data.grow or 0) * result)
				* (if data.rise then 0.6 + 0.4 * back(clamped, 1.8) else 1)
			titleProp.Size = size * product2
			local y = (if data.drop then data.drop * (1 - clamped) ^ 1.6 elseif data.rise then -data.rise * (1 - back(clamped, 1.6)) else 0)
				- (data.sink or 0) * result
				+ (data.lift or 0) * result
				+ 0.21 * product2
			titleProp.CFrame = cframe
				* newCFrame(0, y, 0)
				* Angles(0, v + product * (data.spin or 1.6), 0)
				* newCFrame(c * product2)
			titleProp.LocalTransparencyModifier = 1 - min(1, clamped * 3) * (1 - result) * (p.dead and 0 or 1)
		end, function() titleProp:Destroy() end)
	end
	local on = {
		ready = function(p)
			giant(p, p.feetCF, 2.5, { dur = 1.05, inn = 0.28, out = 0.35, rise = 3.4, sink = 3.4, spin = 1.6 })
			data.shock(p, 6.4, c2, 0.8)
			coins(p, p.feetCF * newCFrame(0, 0.4, 0), 14)
			data.burst(p, p.feetCF * newCFrame(0, 1, 0), {
				{ "glint", 6, { s = 1, l = white } },
				{ "spark", 16, { s = 0.8, spread = Vector2.new(70, 70) } },
			}, { size = Vector3.new(4.4, 2, 4.4), life = 1.6 })
		end,
		prepare = function(object)
			object.charge = object.t
			data.burst(object, object:host("body").CFrame, {
				{ "streak", 22, { s = 0.6, shape = "Sphere", surface = true, inward = true, sp = 0.13, life = 1.4 } },
				{
					"motifLoop",
					8,
					{
						tex = t.coin,
						s = 0.5,
						c = c,
						l = c0,
						shape = "Sphere",
						surface = true,
						inward = true,
						sp = 5,
						life = 0.22,
					},
				},
			}, { size = Vector3.new(8, 8, 8), life = 2 })
			local sigil = k.Sigil(object.folder, object.feetCF, { tex = "mandala", c = c, r = 4.6, b = 2.4 })
			k.Run(1.1, function(x)
				sigil.Set(min(1, x * 3), x * 2.4, 0.85 * (1 - sm((x - 0.6) / 0.4)))
			end, function() sigil.Destroy() end)
		end,
		swing = function(data2)
			local feetCF = data2.feetCF
			local position = data2.src.cf("RightHand").Position
			local cframe = CFrame.lookAt(position, position + feetCF.LookVector) * Angles(math.rad(-90), 0, 0)
			k.Shock(data2.folder, cframe * newCFrame(0, 1.4, 0), {
				r0 = 0.6,
				r = 5.4,
				dur = 0.42,
				c = c2,
				a = 0.95,
				b = 3,
			})
			task.delay(0.06, function()
				if not data2.dead then
					k.Shock(data2.folder, cframe * newCFrame(0, 4.4, 0), {
						r0 = 0.5,
						r = 3.8,
						dur = 0.42,
						c = c,
						a = 0.9,
						b = 3,
					})
				end
			end)
			k.Slash(data2.folder, data2.src.cf("UpperTorso") * Angles(0.2, 0, -0.75), {
				r = 4.6,
				c = c,
				l = c2,
				from = 1.2,
				sweep = 2.9,
				dur = 0.24,
			})
			data.burst(data2, newCFrame(position) * feetCF.Rotation * Angles(math.rad(-90), 0, 0), {
				{ "streak", 16, { s = 0.7, spread = Vector2.new(14, 14), sp = 0.9 } },
				{
					"motifLoop",
					12,
					{
						tex = t.coin,
						s = 0.55,
						c = c,
						l = c0,
						spread = Vector2.new(26, 26),
						sp = 11,
						life = 0.4,
						set = { Acceleration = Vector3.new(0, -26, 0) },
					},
				},
			}, { life = 2 })
		end,
		jump = function(data2)
			if data2.src.scene then
				k.Pillar(data2.folder, data2.feetCF.Position, { c = c, l = c0, h = 34, w = 3.2, dur = 0.55 })
				data.shock(data2, 8, c2, 0.9)
				coins(data2, data2.feetCF * newCFrame(0, 0.4, 0), 16, 1.2)
			else
				data.shock(data2, 4, c2, 0.6)
				coins(data2, data2.feetCF * newCFrame(0, 0.4, 0), 6)
			end
		end,
		land = function(p)
			data.shock(p, 6, c2, 0.7)
			coins(p, p.feetCF * newCFrame(0, 0.4, 0), 8)
		end,
		impact = function(p, p2)
			local cframe = newCFrame(p2 and p2.at or p.src.cf("RightHand").Position)

			k.Slash(p.folder, cframe * Angles(math.random() * 6, math.random() * 6, 0), {
				r = 2.6,
				c = c,
				l = c0,
				sweep = 2.6,
				dur = 0.18,
			})
			coins(p, cframe, 5, 0.8)
		end,
	}
	local cues = {
		impact = function(data2, p)
			local egg = p.egg
			local position
			if egg and typeof(egg.ground) == "Vector3" then
				position = egg.ground
			elseif p.at then
				position = p.at
			else
				position = data2.feetCF.Position
			end
			local cframe = newCFrame(position) * data2.feetCF.Rotation
			giant(data2, cframe, 5.4, {
				dur = 0.9,
				inn = 0.13,
				out = 0.34,
				drop = 14,
				grow = 0.4,
				lift = 2,
				spin = 1.4,
			})
			task.delay(0.12, function()
				if data2.dead then return end
				k.Shock(data2.folder, cframe * newCFrame(0, 0.2, 0), {
					r0 = 2,
					r = 14,
					dur = 0.55,
					c = c2,
					a = 0.95,
					b = 3,
				})
				k.Shock(data2.folder, cframe * newCFrame(0, 0.25, 0), {
					r0 = 1,
					r = 9,
					dur = 0.7,
					c = c,
					a = 0.8,
					b = 2.6,
				})
				coins(data2, cframe * newCFrame(0, 1, 0), 28, 1.8)
				data.burst(data2, cframe * newCFrame(0, 2.5, 0), {
					{ "glint", 9, { s = 1.7, l = white } },
					{ "shard", 10, { s = 1.1, c = result, l = white, set = { LightEmission = 0.6 } } },
				}, { size = Vector3.new(8, 4, 8), life = 2 })
			end)
		end,
		stab = function(p, _)
			local cframe = newCFrame(p.feetCF.Position)
			giant(p, cframe * p.feetCF.Rotation, 3.4, {
				dur = 1,
				inn = 0.2,
				out = 0.36,
				rise = 4.6,
				sink = 4.6,
				spin = 1.6,
			})
			data.shock(p, 11, c2, 0.9)
			data.shock(p, 6.5, c, 0.8)
			coins(p, cframe * newCFrame(0, 0.6, 0), 20, 1.4)
		end,
	}
	local function tag(p)
		local mode = TitleVip.Mode(p.id, p.pt)
		return 1.35 * (1 - mode) + 0.45 * mode
	end
	for _, v in ipairs({ "VIP", "VIPStand", "VIPShow" }) do
		callback(v, c, C(255, 244, 206), { "spark", 1 }, function(object)
			build(object)
			lands(object)
			trail(object)
		end, { tag = tag, tagAll = 1.5, trail = { "mote", 0.8 }, on = on, cues = cues })
	end
end
function TitleVip.Motifs(self, callback, _)
	function self.VIP(p, p2)
		callback(p, "crystal", "motif", 0.62, { c = C(150, 224, 255), l = white, le = 0.5 })
		p2.drift(p, "glint", 2.2, 0.62, { mode = "motifOnce", c = C(255, 236, 170) })
	end
	self.VIPStand, self.VIPShow = self.VIP, self.VIP
end
return TitleVip