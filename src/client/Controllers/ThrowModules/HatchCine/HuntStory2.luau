local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local parent = script.Parent
local FxKit = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FxKit"))
local HuntBody = require(parent:WaitForChild("HuntBody"))
local HuntClips = require(parent:WaitForChild("HuntClips"))
local newVector3, newCFrame = Vector3.new, CFrame.new
local white = Color3.new(1, 1, 1)
local black = Color3.new()
local sin, cos = math.sin, math.cos
local rad = math.rad
local max, min = math.max, math.min
local color = Color3.fromRGB(255, 208, 112)
local color2 = Color3.fromRGB(255, 246, 222)
local random = Random.new()
local function seg(p, p2, p3): number
	return math.clamp((p - p2) / (p3 - p2), 0, 1)
end
local function smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function smoother(value)
	value = math.clamp(value, 0, 1)
	return value * value * value * (value * (6 * value - 15) + 10)
end
local function outc(value: number): number
	return 1 - (1 - math.clamp(value, 0, 1)) ^ 3
end
local function inc(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * value
end
local function lerp(a, b, t)
	return a + (b - a) * t
end
local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end

return function(state)
	local list = { "crown", "neck1", "neck", "chest", "spine", "body", "core", "head" }
	function state:seat()
		local model = self.rv.model
		if not model then return nil end
		local bonesByName = {}
		for _, bone in ipairs(model:GetDescendants()) do
			if bone:IsA("Bone") then bonesByName[bone.Name:lower()] = bone end
		end
		local tall = self.cH > 1.7 * (self.rv.hi.Z - self.rv.lo.Z)
		local bone = if tall and bonesByName.head then bonesByName.head else nil
		if not bone then
			for _, item in ipairs(list) do
				if bonesByName[item] then
					bone = bonesByName[item]
					break
				end
			end
		end

		if not bone then return nil end
		local scale = model:GetScale()
		local lookVector = model:GetPivot().LookVector
		local canQueries = {}
		for _, part in ipairs(model:GetDescendants()) do
			if part:IsA("BasePart") and part.Transparency < 0.9 then
				canQueries[part] = part.CanQuery
				part.CanQuery = true
			end
		end
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		raycastParams.FilterDescendantsInstances = { model }
		local position = bone.WorldCFrame.Position

		local p
		local list2 = {}
		local cross = lookVector:Cross(Vector3.yAxis)
		local v = if tall then 0.045 * self.cH else max(self.cH, self.cD) * 0.05
		for i = -2, 2 do
			for j = -1, 3 do
				local sum = position - lookVector * v * j * 0.6 + cross * v * i * 0.5
				local raycastResult = Workspace:Raycast(
					sum + Vector3.yAxis * self.cH * 0.8,
					-Vector3.yAxis * self.cH * 1.3,
					raycastParams
				)
				if raycastResult and raycastResult.Normal.Y > 0.35 then
					table.insert(list2, { p = raycastResult.Position, c = math.abs(i) + math.abs(j - 1) })
				end
			end
		end
		if #list2 > 0 then
			table.sort(list2, function(a, b) return a.p.Y < b.p.Y end)
			local y = list2[max(1, math.ceil(#list2 * 0.35))].p.Y
			local c = 99
			for _, item in ipairs(list2) do
				if math.abs(item.p.Y - y) < 0.5 and c > item.c then
					p = item.p
					c = item.c
				end
			end
		end
		for part, canQuery in pairs(canQueries) do
			part.CanQuery = canQuery
		end

		if p and bone == bonesByName.head then
			local sum = Vector3.zero
			local count = 0
			local descendantPosition
			for _, descendant in ipairs(model:GetDescendants()) do
				if descendant:IsA("Bone") and (descendant.Name == "EyeGlow_L" or descendant.Name == "EyeGlow_R") then
					sum += descendant.WorldCFrame.Position
					count += 1
				elseif descendant:IsA("BasePart") and descendant.Name:find("Eyes") then
					descendantPosition = descendant.Position
				end
			end
			if count > 0 and descendantPosition then p += sum / count - descendantPosition end
		end
		local position2 = p or position + Vector3.yAxis * self.cH * 0.05
		return {
			bone = bone,
			s = scale,
			tall = tall,
			rel = bone.WorldCFrame:ToObjectSpace(CFrame.lookAt(position2, position2 + lookVector)),
		}
	end
	function state:seatCF(value: number?): CFrame?
		local st = self.st
		if not st then return nil end
		local ratio = self.rv.model:GetScale() / st.s
		local transformedWorldCFrame = st.bone.TransformedWorldCFrame
		local position = transformedWorldCFrame * (st.rel.Position * ratio)
		local product = transformedWorldCFrame.Rotation * st.rel.Rotation

		local lerped = product.UpVector:Lerp(Vector3.yAxis, value or 0.55)
		local unit = lerped.Unit
		local vector = product.LookVector
		vector = (vector - unit * vector:Dot(unit)).Unit
		return CFrame.fromMatrix(position, vector:Cross(unit), unit, -vector)
	end

	function state:_Divine(p: number, p2: number)
		local fx = self.fx
		local tl = self.tl
		local s = self.S
		local h = self.H
		local _d = self.d
		local m = self.M
		local rv = self.rv
		local show = self.show

		local v = (self.show.odds and 1.95 or 1.2) + 6.949999999999999
		local v2 = v + 2.5
		local v3 = v2 + 0.4
		local v4, v5 = v3 + 2.1, v3 + 3.75
		local v6 = v3 + 5.4
		local v7 = v6 + 1.05
		local v8 = v7 + 0.85
		local v9 = v8 + 2.5
		self.needAt = 5.3999999999999995
		local z0 = self.z0
		if not self.k then
			local zh = self:reach(function(p) return HuntClips.Lunge(z0, p, 0.9) end, 0.4, -(self.Rr + 1.5))
			local zk = zh - 13
			self.k = {
				past = HuntClips.Past(z0),
				lunge = HuntClips.Lunge(z0, zh, 0.9),
				tumble = HuntClips.Tumble({ 0, 0.2, zh }, zk),
				zh = zh,
				zk = zk,
				awe = HuntClips.Awe(0, zk, -180),
			}
			self.st = self:seat()

			self.back0 = max(0, 12 + 1.45 * self.cD - math.abs(zk))
		end
		local k = self.k

		if p2 < 0.55 then
			self:pose(k.past, 1.6)
		elseif p2 < 1.15 then
			self:pose(k.lunge, 0, { blend = 0.5 })
		elseif p2 < 2.8 then
			local value = seg(p2, 1.5499999999999998, 2.8)
			self:pose(k.lunge, min(p2 - 1.15, 0.4), {
				blend = 0.08,
				tweak = function(data)
					if p2 > 1.5499999999999998 then
						data.root[3] -= 1 * smooth(value)
						data.root[1] += sin(p2 * 71) * 0.05 * (0.4 + value)
						data.root[2] += sin(p2 * 63) * 0.04 * (0.4 + value)
						data.RS[1] += sin(p2 * 67) * 2.4 * (0.4 + value)
						data.RE[1] += 34 * smooth(value)
						data.N[1] += 10 * value
					end
				end,
			})
		elseif p2 < 5.329999999999999 then
			self:pose(k.tumble, p2 - 2.8, { blend = 0.05, free = true })
		elseif v3 > p2 then
			self:pose(k.awe, (p2 - 5.449999999999999 + 0.12) * 0.8, { blend = 0.4, free = true })
		end

		if p2 >= 2.8 and p2 < v3 then
			local spot = self.spot or self:stand(2.3, k.zk + 0.5, 7)
			self.spot = spot
			local alpha = seg(p2, 2.8, 3.75)
			if not self.from then self.from = tl.out.shaft or spot end
			if alpha < 1 then
				local position = self.from.Position:Lerp(spot.Position, alpha)
					+ Vector3.new(0, 15, 0) * sin(math.pi * alpha) * (1 - 0.25 * alpha)
				self:spear(
					newCFrame(position)
						* self.from.Rotation:Lerp(spot.Rotation, alpha)
						* CFrame.Angles((1 - alpha) * 21, 0, 0),
					true
				)
			else
				local v10 = p2 - 2.8 - 0.95
				self:spear(
					spot
						* newCFrame(0, 0, -self.L / 2)
						* CFrame.Angles(
							sin(v10 * 46) * 0.09 * math.exp(v10 * -6),
							sin(v10 * 41) * 0.05 * math.exp(v10 * -6),
							0
						)
						* newCFrame(0, 0, self.L / 2)
				)
				self:once(
					"stuck",
					true,
					function()
						show:cue("stab", { at = HuntBody.shaftAt(spot, self.L * 0.36), dir = -Vector3.yAxis })
					end
				)
			end
		end

		self:once("in", true, function()
			show:cue("riteStop", { soft = true })
			if not fx then return end
			fx:aura(0)
			fx.tip.to = 0.3
			fx:grade(Color3.fromRGB(255, 240, 208), -0.05, 0.12, -0.03, 2.2)
			self.dust = FxKit.Emit(
				self:keep(FxKit.Host(fx.folder, newCFrame(self:floor(0, -4) + Vector3.yAxis), Vector3.new(26, 1, 26))),
				"spark",
				{ c = color, s = 0.8, shape = "Box", spread = Vector2.new(5, 5), sp = 0.34, life = 3.4, rate = 34 }
			)
			self.rings = {}
			for i = 1, 3 do
				self.rings[i] = self:keep(FxKit.Flat(fx.folder, {
					cf = newCFrame(0, -500, 0),
					tex = if i == 2 then FxKit.T.mandala else FxKit.T.ring,
					c = color:Lerp(white, 0.2),
					size = 1,
					a = 0,
					b = 2.2,
				}))
			end
			self.lampE = self:lamp(30, color)
		end)
		if self.lampE then
			self.lampE.p.CFrame = newCFrame(self:center())
			self.lampE.l.Brightness = if p2 < 2.8
				then 0.8 + 2.4 * smooth(seg(p2, 0, 1.5499999999999998)) + 2 * seg(p2, 1.5499999999999998, 2.8)
				else 0
		end
		if p2 < 1.5499999999999998 then
			tl.crackU = lerp(0.6, 0.3, smooth(seg(p2, 0, 1)))
		elseif p2 < 2.8 then
			tl.crackU = 0.3 + 0.7 * seg(p2, 1.5499999999999998, 2.8)
		else
			tl.crackU = 1
		end
		self:once(
			"lunge",
			p2 >= 1.3099999999999998,
			function() show:cue("rushGo", { at = self:chest(), dir = -s.LookVector }) end
		)
		local at = self:P(0, h * 0.46 + 0.8, -(self.Rr + 1.4))
		self:once("stop", p2 >= 1.5499999999999998, function()
			show:cue("storyBarrier", {})
			if fx then
				local cframe = CFrame.fromMatrix(at, s.RightVector, s.LookVector)
				self.wallF = self:keep(FxKit.Flat(fx.folder, {
					cf = cframe,
					tex = FxKit.T.mandala,
					c = color,
					size = 2,
					a = 0,
					b = 3,
				}))
				self.wallR = self:keep(FxKit.Flat(fx.folder, {
					cf = cframe * newCFrame(0, -0.1, 0),
					tex = FxKit.T.ring,
					c = color2,
					size = 2,
					a = 0,
					b = 2.6,
				}))
				FxKit.Burst(fx.folder, newCFrame(at), { { "hit", 1, { s = 0.9 } }, { "spark", 24, { s = 1.2 } } }, {
					c = color,
				})
				FxKit.Shock(fx.folder, cframe, { r0 = 1, r = 11, dur = 0.4, c = color, a = 0.9, b = 3 })
				local keep = self:keep(FxKit.Host(fx.folder, cframe))
				self.grind = {
					FxKit.Emit(keep, "spark", {
						c = color,
						s = 1.1,
						sp = 1.4,
						spread = Vector2.new(80, 80),
						rate = 110,
					}),
					FxKit.Emit(keep, "streak", {
						c = color,
						s = 1.2,
						sp = 0.7,
						spread = Vector2.new(76, 76),
						rate = 60,
					}),
					FxKit.Emit(keep, "bolt", { c = color, s = 0.8, rate = 16 }),
				}
				fx.tip.to = 2
			end
			tl:kick(1.4, 0.4, s.LookVector)
			tl:stop(0.07)
		end)
		if self.wallF and p2 < 3 then
			local outc2 = outc(seg(p2, 1.5499999999999998, 1.7999999999999998))
			local remaining = 1 - seg(p2, 2.8, 2.9499999999999997)
			self.wallF:Set({
				size = (6.5 + 4 * seg(p2, 1.5499999999999998, 2.8)) * outc2,
				a = 0.95 * remaining,
				spin = p2 * 1.4,
			})
			self.wallR:Set({
				size = (8 + 5 * seg(p2, 1.5499999999999998, 2.8)) * outc2 * (sin(p2 * 30) * 0.04 + 1),
				a = 0.7 * remaining,
				spin = -p2 * 2,
			})
		end
		if p2 > 1.5499999999999998 and p2 < 2.8 then
			self.q = (self.q or 0) - p
			if self.q <= 0 then
				self.q = 0.13
				tl:kick(0.35 + 0.8 * seg(p2, 1.5499999999999998, 2.8), 0.2)
			end
		end

		self:once("out", p2 >= 2.8, function()
			show:cue("riteHit", { n = 2, at = at })
			show:cue("ascendEgg", {})
			self:breakEgg(1.5)
			if self.grind then
				for _, v in ipairs(self.grind) do
					v.Enabled = false
				end
			end
			if fx then
				fx.tip.to = 0
				fx:ink(self:center(), 0.12, color)
				FxKit.Burst(fx.folder, newCFrame(self:center()), {
					{ "hit", 1, { s = h * 0.3 } },
					{ "streak", 60, { s = 2.6, sp = 1.8 } },
					{ "shard", 26, { s = 1.3, sp = 1.5, c = fx:shell() } },
					{ "feather", 26, { s = 1.1, sp = 8 } },
					{ "spark", 40, { s = 1.6, sp = 1.8 } },
				}, { c = color })
				fx:groundHit(self.egg.ground, 2.6, color, {
					ripple = true,
					hold = 14,
					stay = true,
					up = s.UpVector,
					smoke = 0.5,
				})
				fx:flash(self:center(), color, 50, 6, 0.7)
				fx:pop(0.2)
				local ground = self.egg.ground
				self.cl = self:keep(FxKit.Column(
					fx.folder,
					ground - Vector3.new(0, 2, 0),
					ground + Vector3.new(0, 130, 0),
					{ c = color, l = color2, tile = 24 }
				))
				local keep = self:keep(FxKit.Host(
					fx.folder,
					newCFrame(self:floor(0, k.zk * 0.5) + Vector3.new(0, 13, 0)),
					Vector3.new(30, 18, 34)
				))
				self.fe = FxKit.Emit(keep, "feather", { c = color, s = 1.2, shape = "Box", rate = 13 })
				self.fe:Emit(12)
				local keep2 = self:keep(FxKit.Host(
					fx.folder,
					newCFrame(self:floor(0, self.back0 * 0.6) + Vector3.new(0, 3, 0)),
					(newVector3(self.cW * 2 + 14, 5, 12))
				))
				self.mist = FxKit.Emit(keep2, "mist", {
					c = color:Lerp(Color3.fromRGB(120, 90, 60), 0.35),
					s = 1.7,
					shape = "Box",
					rate = 16,
					life = 2,
					sp = 0.5,
				})
				self.mist:Emit(10)
			end
			tl:kick(3.4, 1, -s.LookVector)
			tl:stop(0.14)
		end)
		for i, v10 in ipairs({ 0.74, 1.16 }) do
			self:once("bump" .. i, p2 >= 2.8 + v10, function()
				show:cue("land", { at = self:chest(), to = self:chest() })
				if fx then
					FxKit.Burst(fx.folder, newCFrame(self:chest() - Vector3.new(0, 2, 0)), {
						{ "puff", 7, { s = 0.9, c = fx:dust() } },
						{ "rock", 6, { s = 0.7, c = fx:dust() } },
					}, {})
				end
				tl:kick(1.3 - 0.4 * i, 0.3, -Vector3.yAxis)
			end)
		end
		local flag = self.back0 > 3
		local v10 = if v2 > p2 then 0.72 else 0.72 * (1 - seg(p2, v2, v2 + 0.3))
		if self.cl2 then
			self.cl2.Set(
				if v > p2 then 8 * smooth(seg(p2, 5.449999999999999, 6.949999999999999)) else 8 * (1 - smooth(seg(p2, v, v + 1.4))),
				if v3 > p2 then v10 else 0,
				1.7
			)
		end
		if self.cl and flag and p2 >= 4.3 then
			self.cl.Set(
				5 * (1 - smooth(seg(p2, 4.3, 5.6499999999999995))),
				0.72 * (1 - smooth(seg(p2, 4.3, 5.6499999999999995))),
				1.7
			)
		elseif self.cl then
			self.cl.Set(
				if v > p2 then lerp(12, 5, smooth(seg(p2, 2.8, 4))) * outc(seg(p2, 2.8, 2.92)) + 3 * smooth(seg(p2, 5.449999999999999, 6.949999999999999)) else 8 * (1 - smooth(seg(p2, v, v + 1.4))),
				v10,
				1.7
			)
		end

		self:once("hush", p2 >= 4.2, function()
			show:cue("riteHush", { soft = true })
			if fx then fx:grade(Color3.fromRGB(255, 236, 200), -0.16, 0.16, -0.08, 2) end
			if self.fe then self.fe.TimeScale = 0.45 end
		end)

		self:once(
			"glow",
			p2 >= 4.949999999999999,
			function() self.lampF = self:lamp(34, Color3.fromRGB(255, 214, 128)) end
		)
		if self.lampF then
			self.lampF.p.CFrame = newCFrame(self:P(0.6, 4.2, k.zk + 6.5))
			self.lampF.l.Brightness = 5.5
				* smooth(seg(p2, 4.949999999999999, 5.749999999999999))
				* (1 - 0.75 * smooth(seg(p2, 6.35, 7.1499999999999995)))
				* (1 - seg(p2, v, v + 0.4))
		end
		self:once("swing", p2 >= 5.43, function() show:cue("storySwing", {}) end)
		self:once(
			"choir",
			p2 >= 4.38,
			function() show:cue("mystery", { v = 0.5, s = 0.8, oct = 1.08, cut = v - 4.3 - 0.25 }) end
		)
		self:once("shape", p2 >= 5.449999999999999, function()
			rv:Stand(self:floor(0, self.back0), s.LookVector)
			if self.back0 > 3 and fx then
				local ground = rv.ground
				self.cl2 = self:keep(FxKit.Column(
					fx.folder,
					ground - Vector3.new(0, 2, 0),
					ground + Vector3.new(0, 130, 0),
					{ c = color, l = color2, tile = 24 }
				))
			end
			rv:HideEggs(80)
			m.hide, m.shape, m.line = false, 1, 0.1
			m.s = 1.45
			show:dark(0.3, 0.8)
			self:back(color, max(self.cH * 0.8, 8), self.cW * 1.5 + 18, 0.8)
			if fx then
				self.ry = self:keep(FxKit.Flat(fx.folder, {
					cf = newCFrame(0, -500, 0),
					tex = FxKit.T.rays,
					c = color,
					size = 10,
					a = 0,
					b = 2,
				}))
			end
		end)

		m.eyes = smooth(seg(p2, 6.949999999999999, 7.299999999999999)) * (1 - smooth(seg(p2, v2, v2 + 0.3)))
		self:once("eyes", p2 >= 6.949999999999999, function()
			show:cue("storyEyes", { soft = true })
		end)
		if self.ry then
			self.ry:Set({
				cf = self:face(rv.ground + Vector3.yAxis * self.cH * 0.62, self.cW + 9),
				size = self.cH * 4.2,
				a = 0.5 * smooth(seg(p2, 5.6499999999999995, 6.949999999999999)) * (1 - seg(p2, v2, v2 + 0.3)),
				spin = p2 * 0.14,
			})
		end
		if self.rings then
			for i, ring in ipairs(self.rings) do
				local product = smooth(seg(p2, 5.449999999999999 + 0.3 * i, 6.049999999999999 + 0.3 * i))
					* (1 - seg(p2, v2, v2 + 0.3))
				ring:Set({
					cf = newCFrame(
						rv.ground + Vector3.yAxis * self.cH * 1.45 * (0.86 + 0.14 * i + sin(p2 * 1.4 + i) * 0.01)
					)
						* CFrame.Angles(sin(p2 * 0.7 + i) * 0.1, 0, cos(p2 * 0.6 + i) * 0.1),
					size = max((self.cW * 3 + 6) * (1.1 - 0.26 * i) * (0.7 + 0.3 * product), 0.1),
					a = 0.8 * product,
					spin = p2 * (i == 2 and -0.4 or 0.3),
				})
			end
		end
		self:once("roll", p2 >= 6.499999999999999, function()
			self:odds(v - 5.449999999999999 - 1.05)
		end)
		self:once("lit", v <= p2, function()
			show:cue("divineLight", {})
			self:boom()
			if self.mist then
				self.mist.Rate = 0
				self.mist.TimeScale = 2.4
			end
		end)
		if not m.hide and v3 > p2 then
			local t = smooth(seg(p2, v, v + 1.9))
			m.shape = 1 - smooth(seg(p2, v, v + 0.5))
			m.cf = CFrame.lookAt(rv.ground, rv.ground + rv.mface)
				- Vector3.yAxis * self.cH * 1.45 * 0.8 * (1 - smooth(seg(p2, 5.549999999999999, 7.199999999999999)))
			local face = rv.face
			m.keyAt = rv.ground
				+ face * (self.cD * 1.4 + self.cW * 0.5 + 10)
				+ face:Cross(Vector3.yAxis) * -(self.cW * 0.6 + 4)
				+ Vector3.yAxis * lerp(0.5, self.cH * 1.5, t)
			m.keyTo = rv.ground + Vector3.yAxis * self.cH * lerp(0.02, 1.05, t)
			m.keyAngle = lerp(38, 74, t)
			m.key = 2.4 * smooth(seg(p2, v, v + 0.35))
			m.fill, m.glow, m.embers = 0.5 * t, 1.6 + t, 44
		end

		self:once("go", v2 <= p2, function()
			show:cue("storyRise", {})
			if show.odds then show.odds:Hide(true) end
			rv:Special(1.25)
			tl:kick(1.6, 0.5, s.LookVector)
		end)
		if v2 <= p2 and v3 > p2 then
			local result = inc(seg(p2, v2, v3))
			m.cf = CFrame.lookAt(rv.ground, rv.ground + rv.mface) * CFrame.Angles(math.rad(-10) * result, 0, 0)
				+ s.LookVector * (math.abs(k.zk) * 0.75 * result)
				+ Vector3.new(0, 1.5, 0) * result
			if result > 0.35 then
				self:once("wipe", true, function() self:wipe(color2, 0.16, 0.4) end)
			end
		end

		self:once("fly", v3 <= p2, function()
			show:dark(1, 0.01)
			show:cue("storyFly", {})
			m.keyAt, m.keyTo, m.keyAngle = nil, nil, nil
			if self.cl then self.cl.Set(0, 0) end
			if fx then
				if fx.ecl then
					fx.ecl.p:Destroy()
					fx.ecl = nil
					if fx.hole then
						fx.hole:Destroy()
						fx.hole = nil
					end
				end
				fx:grade(Color3.fromRGB(255, 246, 228), 0.14, 0.1, 0.02, 30)
				local h = self:keep(FxKit.Host(
					fx.folder,
					newCFrame(0, -500, 0),
					(newVector3(self.cW * 1.6, self.cH * 0.5, self.cW * 1.6))
				))
				self.tr = {
					h = h,
					e = {
						FxKit.Emit(h, "feather", {
							c = color,
							s = 1.6,
							shape = "Box",
							rate = 34,
							life = 0.9,
							set = { Acceleration = Vector3.new(0, -3, 0) },
						}),
						FxKit.Emit(h, "spark", { c = color, s = 1.8, shape = "Box", rate = 90, sp = 0.3, life = 2 }),
						FxKit.Emit(h, "mist", {
							c = color:Lerp(white, 0.4),
							s = 1.5,
							shape = "Box",
							rate = 20,
							life = 0.9,
							sp = 0.2,
						}),
					},
				}
			end

			if fx then
				self.clH = self:keep(FxKit.Host(fx.folder, newCFrame(0, -500, 0), Vector3.new(70, 34, 6)))
				self.clouds = {
					FxKit.Emit(self.clH, "mist", {
						c = Color3.fromRGB(255, 246, 232),
						s = 5,
						shape = "Box",
						rate = 26,
						life = 0.9,
						dir = Enum.NormalId.Back,
						spread = Vector2.new(4, 4),
						set = { Speed = NumberRange.new(90, 130), Drag = 0, Acceleration = newVector3() },
					}),
					FxKit.Emit(self.clH, "streak", {
						c = color2,
						s = 1.6,
						shape = "Box",
						rate = 60,
						life = 2,
						dir = Enum.NormalId.Back,
						spread = Vector2.new(2, 2),
						set = { Speed = NumberRange.new(120, 170), Drag = 0 },
					}),
				}
				self.sunF = {
					self:keep(FxKit.Flat(fx.folder, {
						cf = newCFrame(0, -500, 0),
						tex = FxKit.T.glow,
						c = Color3.fromRGB(255, 226, 150),
						size = 10,
						a = 0,
						b = 5,
					})),
					self:keep(FxKit.Flat(fx.folder, {
						cf = newCFrame(0, -500, 0),
						tex = FxKit.T.rays,
						c = color,
						size = 10,
						a = 0,
						b = 2.4,
					})),
				}
			end
			if self.fe then
				self.fe.TimeScale = 1
				self.fe.Rate = 0
			end
			if self.dust then self.dust.Rate = 0 end
			self.scl = 1.45
		end)
		local vector3 = Vector3.new(s.LookVector.X, 0, s.LookVector.Z)
		local unit = vector3.Unit
		local cross = unit:Cross(Vector3.yAxis)
		local function path(value: number)
			local ground = rv.ground
			local remaining = 1 - (1 - math.clamp(value, 0, 1.08))
			local product = (1 - remaining) * 430 * ((1 - remaining) * 0.14 + 0.86)
			local product2 = lerp(74, 96, smooth(seg(value, 0, 0.45))) * (1 - smoother(seg(value, 0.56, 1)))
			return ground
				- unit * product
				+ Vector3.yAxis * (product2 - product * 0.16326 * (unit.Z < 0 and 1 or -1))
				+ cross * 15 * sin(value * 7.4) * (1 - smooth(seg(value, 0.72, 1)))
		end
		local value = seg(p2, v3, v6)
		if v3 <= p2 and v6 > p2 then
			m.s = self.scl
			local position = path(value)
			local path2 = path(value + 0.012)
			local direction = (path2 - position).Unit
			local clamped = math.clamp((path(value + 0.05) - position):Dot(cross) * 0.035, -0.5, 0.5)
			local product = (self.st and self.st.tall and math.rad(-36) or math.rad(-7))
				* (1 - smooth(seg(value, 0.86, 1)))
			local unit2 = newVector3(direction.X, direction.Y * 0.55, direction.Z).Unit
			m.cf = CFrame.lookAt(position, position + unit2)
				* CFrame.Angles(0, 0, -clamped)
				* CFrame.Angles(product + sin(p2 * 2.6 + 1.1) * math.rad(3.5), 0, sin(p2 * 1.7) * math.rad(2.5))
				* newCFrame(0, sin(p2 * 2.6) * 1.4, 0)
			local flag2 = v4 <= p2 and v5 > p2
			m.shape = if flag2 then 1 else 0
			m.line = if flag2 then 0.7 else 0.25
			if self.clH then
				self.clH.CFrame = CFrame.lookAt(position + direction * 60, position + direction * 120)
				for _, cloud in ipairs(self.clouds) do
					cloud.Enabled = not flag2 and value < 0.93
				end
			end
			if self.sunF then
				local position2 = m.cf.Position + Vector3.yAxis * self.cH * 0.4
				local v11 = max(self.cH, self.cW) * 2.5 + 26
				self.sunF[1]:Set({ cf = self:face(position2, 60), size = v11 * 1.7, a = if flag2 then 1 else 0 })
				self.sunF[2]:Set({
					cf = self:face(position2, 58),
					size = v11 * 3,
					a = if flag2 then 0.8 else 0,
					spin = p2 * 0.2,
				})
			end

			local cframePosition = Workspace.CurrentCamera.CFrame.Position
			m.keyTo = m.cf * newVector3(0, self.cH * 0.5, 0)
			m.keyAt = cframePosition
				+ (m.keyTo - cframePosition).Unit * max(0, (m.keyTo - cframePosition).Magnitude - 26)
				+ Vector3.new(0, 5, 0)
			m.keyAngle = 100
			m.key = if flag2 then 0 else 1.5
			m.fill = 0
			m.glow = 0
			m.embers = 0
			if self.tr then self.tr.h.CFrame = m.cf * newCFrame(0, self.cH * 0.4, self.cW * 0.6) end
		end

		if v3 <= p2 then
			if rv.model then
				local scale = rv.base * m.s
				if math.abs(rv.model:GetScale() - scale) > 0.0001 then rv.model:ScaleTo(scale) end
				rv.model:PivotTo(m.cf)
			end
			local seatCF = self:seatCF(if v6 > p2 then 0.45 else 0.7)
			if seatCF then
				self.seatNow = seatCF
				local difference = p2 - v3

				self:pose(
					HuntClips.Ride,
					if v6 > p2 then min(difference * 0.4, 0.95) elseif v7 > p2 then lerp(0.2, 1, smooth(seg(p2, v6, v6 + 0.6))) elseif p2 < v8 - 0.03 then lerp(1, 0.55, smooth(seg(p2, v7, v7 + 0.5))) else lerp(0.55, 1.7, outc(seg(p2, v8 - 0.03, v8 + 0.12))) + max(0, p2 - v8 - 0.12) * 0.5,
					{
						stage = seatCF,
						blend = if difference < 0.2 then 0 else 0.3,
						tweak = function(p)
							local v = if p2 < v6 then 1 else 0.25
							p.root[5] += sin(p2 * 5.1) * 2.4 * v
							p.root[6] += sin(p2 * 3.7) * 3 * v
							p.LS[1] += sin(p2 * 6.3) * 3 * v
						end,
					}
				)
			end
		end
		self:once("sky", v4 <= p2, function()
			show:cue("storyRoar", { dragon = rv.roars, big = true })
			self:wipe(color2, 0.05, 0.3)
			show:dark(0.62, 0)
		end)
		self:once("sun2", v5 <= p2, function()
			self:wipe(color2, 0.05, 0.4)
			show:dark(1, 0)
		end)

		self:once("landed", v6 <= p2, function()
			show:cue("storyLand", {})

			show:dark(0.8, 0.2)
			rv:Special()
			if rv.idle and rv.idle.tracks.Walk then rv.idle.tracks.Walk:Stop(0.3) end
			if self.tr then
				for _, emitter in ipairs(self.tr.e) do
					emitter.Rate = 0
				end
			end
			self:back(color, max(self.cH * 0.6, 7), self.cW + 16)
			if fx then
				fx:groundHit(rv.ground, 3, color, {
					ripple = true,
					hold = 40,
					stay = true,
					up = s.UpVector,
					smoke = 0.7,
				})
				FxKit.Burst(
					fx.folder,
					CFrame.fromMatrix(rv.ground + Vector3.new(0, 0.5, 0), s.RightVector, s.UpVector),
					{
						{
							"puff",
							24,
							{ s = 0.8, sp = 3.6, c = fx:dust():Lerp(white, 0.3), spread = Vector2.new(86, 86) },
						},
						{ "feather", 30, { s = 1.3, sp = 9 } },
						{ "spark", 40, { s = 1.6, sp = 1.5 } },
					},
					{ c = color }
				)
				fx:crater(rv.ground, self.cW * 1.5)
				fx:pop(0.14)
				fx:grade(white:Lerp(color, 0.14), 0.12, 0.14, -0.05, 5)
			end
			tl:kick(3.4, 1, -Vector3.yAxis)
			tl:stop(0.12)
		end)

		self:once("gather", v7 <= p2, function()
			show:cue("divineGather", {})
			show:dark(0.5, 0.6)
			if fx then
				fx.tip.to = 2.2
				fx:grade(Color3.fromRGB(255, 226, 180), -0.08, 0.2, -0.08, 4)
				self.gH = self:keep(FxKit.Host(fx.folder, newCFrame(0, -500, 0), Vector3.new(17, 17, 17)))
				self.gE = {
					FxKit.Emit(self.gH, "streak", {
						c = color,
						s = 1.4,
						shape = "Sphere",
						surface = true,
						inward = true,
						sp = 0.45,
						life = 1.8,
						rate = 110,
					}),
					FxKit.Emit(self.gH, "wisp", {
						c = color,
						s = 0.35,
						shape = "Sphere",
						surface = true,
						inward = true,
						sp = 2,
						rate = 40,
					}),
					FxKit.Emit(self.gH, "feather", { c = color, s = 1.1, shape = "Sphere", rate = 14 }),
				}
			end
		end)
		local position
		if v7 <= p2 and tl.out.shaft then
			position = HuntBody.shaftAt(tl.out.shaft, self.L * 0.47)
		end
		if self.gH and position then
			self.gH.CFrame = newCFrame(position)
			if v8 <= p2 and self.gE[1].Enabled then
				for i, v11 in ipairs(self.gE) do
					if i < 3 then v11.Enabled = false end
				end
			end
		end
		self:once("raise", p2 >= v8 + 0.05, function()
			local position2 = position or rv:Head()
			show:cue("divineRaise", { dragon = rv.roars })
			show:dark(0.95, 0.12)
			rv:Special(1.05)
			if fx then
				fx.tip.to = 3
				fx:ink(position2, 0.14, color)
				self.beam = self:keep(FxKit.Column(fx.folder, position2, position2 + Vector3.new(0, 240, 0), {
					c = color,
					l = color2,
					tile = 22,
				}))
				FxKit.Burst(fx.folder, newCFrame(position2), {
					{ "hit", 1, { s = 1.6 } },
					{ "streak", 70, { s = 2.8, sp = 2 } },
					{ "spark", 50, { s = 1.9, sp = 2 } },
					{ "feather", 40, { s = 1.5, sp = 11 } },
					{ "glint", 14, { s = 1.8, sp = 16 } },
				}, { c = color })
				for i = 1, 4 do
					FxKit.Shock(fx.folder, newCFrame(position2 + Vector3.yAxis * (i - 1) * 9), {
						r0 = 1,
						r = i * 9 + 20,
						dur = i * 0.14 + 0.6,
						c = if i % 2 == 0 then color2 else color,
						a = 1,
						b = 3.4,
					})
				end
				FxKit.Shock(fx.folder, newCFrame(rv.ground + Vector3.new(0, 0.5, 0)), {
					r0 = self.cW,
					r = self.cW + 34,
					dur = 0.9,
					c = color,
					a = 0.9,
					b = 3,
				})
				fx:groundHit(rv.ground, 2.2, color, {
					ripple = true,
					hold = 20,
					stay = true,
					up = s.UpVector,
					smoke = 0.3,
				})
				for i = 1, 5 do
					task.delay(i * 0.13 + 0.05, function()
						if not self.done then
							local angle = random:NextNumber(0, 2 * math.pi)
							fx:bolt(
								position2 + newVector3(cos(angle) * 34, random:NextNumber(24, 60), sin(angle) * 34),
								position2,
								{ col = color, w = 0.5, n = 9, amp = 0.12, life = 0.2 }
							)
						end
					end)
				end
				fx:flash(position2, color, 60, 8, 0.9)
				fx:pop(0.24)
				fx:grade(Color3.fromRGB(255, 244, 220), 0.16, 0.16, 0, 4)
			end
			tl:kick(3.8, 1.2, Vector3.yAxis)
			tl:stop(0.14)
		end)

		self:once("pillar", p2 >= v8 + 0.16, function()
			if fx and position then
				FxKit.Pillar(fx.folder, position, { c = color, l = color2, w = 9, h = 240, dur = 2 })
			end
		end)
		if self.beam then
			local v11 = p2 - v8 - 0.05
			self.beam.part.CFrame = newCFrame(position or self.beam.part.Position)
			self.beam.a1.WorldPosition = self.beam.part.Position + Vector3.new(0, 240, 0)
			self.beam.Set((sin(p2 * 30) * 0.6 + 5.5) * outc(v11 / 0.1), 0.95 * (1 - smooth((v11 - 1.5) / 0.9)), 1.6)
		end
		if v6 <= p2 then
			m.s = 1.12

			if fx and fx.ecl then
				fx.ecl.dark = 0.72 * smooth(seg(p2, v6 + 0.25, v6 + 1.3))
			end
			m.cf = CFrame.lookAt(rv.ground, rv.ground + rv.mface)
			m.shape, m.line = 0, 0.25
			m.keyAt, m.keyTo, m.keyAngle = nil, nil, nil
			m.key, m.fill, m.glow, m.embers = 1.15, 0.65, 1.3, 46

			local y
			if self.seatNow then
				y = self.seatNow.Position.Y + 6.4 - rv.ground.Y - rv.hi.Y * (rv.stand or 1)
			else
				y = 4
			end
			self.exS = (self.exS or 4) + (max(4, y) - (self.exS or 4)) * (1 - math.exp(-3 * p))
			rv.extra = self.exS
		end
		self:once("fin", v9 <= p2, function()
			rv:Present(0, 1)
			self.ended = true
		end)

		if p2 < 1.2 then
			self:cut("a")
			local t = smooth(p2 / 1.15)
			return
				self:P(lerp(-4.4, -5, t), lerp(1.3, 1.6, t), z0 - lerp(6.4, 5.6, t)),
				self:P(0, lerp(2.6, 3, t), z0 * lerp(0.7, 0.5, t)),
				lerp(46, 43, t),
				lerp(0, 3, t),
				18
		elseif p2 < 2.84 then
			self:cut("b")
			local t = smooth(seg(p2, 1.15, 2.8))

			return
				self:P(lerp(12, 9.4, t), lerp(2.2, 2.8, t), k.zh - lerp(3, 0.6, t)),
				at:Lerp(self:chest(), 0.56),
				lerp(50, 43, t) + 14 * seg(p2, 2.8, 2.84),
				lerp(-3, 4, t),
				26
		elseif p2 < 4.18 then
			self:cut("c")
			local chest = self:chest()
			local z = s:PointToObjectSpace(chest).Z
			return self:P(9.5, 2.6, lerp(z, k.zk, 0.35) - 3), chest:Lerp(self:P(0, 2, z + 5), 0.2), 56, -5, 12
		elseif p2 < 5.569999999999999 then
			self:cut("d")
			local t = seg(p2, 4.3, 5.569999999999999)

			return
				self:P(lerp(-4, -3.3, t), 1.5, k.zk + lerp(8.8, 7.8, t)),
				self:P(0.7, 2.5, k.zk),
				lerp(42, 39, t),
				0,
				20
		elseif v > p2 then
			self:glide("e", 1.55, self:P(0, 2, k.zk), 3)
			local t = smooth(seg(p2, 5.569999999999999, v))
			local over, v11 = self:over(self:P(0, 2.2, k.zk), lerp(8.2, 6.6, t), 1, 0.8, 0.26)
			return over, v11, lerp(62, 56, t), lerp(-2, 2, t), 14
		elseif p2 < v + 1.05 then
			self:glide("g", 0.6, rv.ground, 4)
			local t = smooth(seg(p2, v, v + 1.05))
			local face = rv.face
			local faceCross = face:Cross(Vector3.yAxis)
			local v11 = self.cW * 0.55 + 7
			v11 += 3
			return
				rv.ground + face * (self.cD * 1.45 + v11 * 0.62) - faceCross * v11 * 0.75 + Vector3.yAxis * lerp(1.4, self.cH * 0.75, t),
				rv.ground + Vector3.yAxis * lerp(self.cH * 0.15, self.cH * 0.9, t),
				50,
				lerp(-6, 2, t),
				30
		elseif v3 > p2 then
			self:glide("h", 0.7, rv.ground, 3)
			local portrait, v11 = self:portrait(-0.4 + 0.1 * seg(p2, v + 1, v2), -0.4, 1.5 - 0.16 * seg(p2, v + 1, v2))
			return portrait, v11, 44, lerp(4, 0, seg(p2, v + 1, v2)), 24
		elseif v6 > p2 then
			local seatNow = self.seatNow or m.cf
			local difference = p2 - v3
			if v4 > p2 then
				self:cut("i")
				local t = smooth(difference / (v4 - v3))

				return
					seatNow * newVector3(lerp(-8.2, -6.6, t), lerp(2.6, 1.6, t), lerp(2.6, -0.4, t)),
					seatNow * newVector3(0, lerp(1.2, 1.7, t), -2.2),
					lerp(60, 54, t),
					lerp(-8, 6, t),
					90
			elseif v5 > p2 then
				if not self.f.cutj then
					self.jp = path(seg(p2 + 0.75, v3, v6))
						+ cross * (62 + max(self.cD, self.cW) * 1.5)
						- Vector3.new(0, 9, 0)
				end
				self:cut("j")

				return
					self.jp,
					m.cf * newVector3(0, self.cH * 0.5, 0),
					lerp(46, 41, smooth(seg(p2, v4, v5))),
					lerp(4, -3, seg(p2, v4, v5)),
					60
			end
			self:cut("k")

			local cframe = CFrame.lookAt(
				seatNow.Position,
				seatNow.Position + newVector3(seatNow.LookVector.X, seatNow.LookVector.Y * 0.4, seatNow.LookVector.Z)
			)
			return
				cframe * Vector3.new(3.4, 5.6, 11),
				cframe * Vector3.new(0, 1.5, -16),
				lerp(62, 74, seg(p2, v5, v6)),
				lerp(6, 0, seg(p2, v5, v6)),
				60
		end
		local t = outc(seg(p2, v6, v6 + 1.2))
		local seatNow = self.seatNow
		local seatNowPosition = seatNow and seatNow.Position or rv:Head()
		local face = rv.face
		if p2 < v7 + 0.1 or not seatNow then
			self:glide("l", 0.55, rv.ground, 6)
			local vector = rv.ground
				+ face * (self.cD + self.cW * 0.6 + lerp(10, 12, t))
				+ face:Cross(Vector3.yAxis) * -(self.cW * 0.4 + 3)
				+ Vector3.new(0, 1.6, 0)
			if fx then
				vector = newVector3(vector.X, max(vector.Y, fx:floor(vector + Vector3.new(0, 4, 0)).Y + 1.9), vector.Z)
			end
			return vector, rv.ground:Lerp(seatNowPosition, 0.62), 62, -5, 20
		elseif p2 < v8 + 1.15 then
			self:glide("r", 0.7, rv.ground, 2)
			local cframe = CFrame.lookAt(seatNowPosition, seatNowPosition + newVector3(face.X, 0, face.Z))
			local t2 = smooth(seg(p2, v7, v8))
			local outc2 = outc(seg(p2, v8 + 0.05, v8 + 0.5))

			return
				cframe * newVector3(
					lerp(-9.4, -7.8, t2) - 8.5 * outc2,
					lerp(1.4, 0.4, t2) - 3.6 * outc2,
					lerp(1.6, -1.2, t2) - 3.5 * outc2
				),
				cframe * newVector3(0, lerp(2, 2.8, t2) + 3.6 * outc2, lerp(-1.6, -0.6, t2)),
				lerp(52, 45, t2) + 17 * outc2,
				lerp(-3, 4, t2) - 6 * outc2,
				30
		end
		if show.odds and not self.f.oddsBack then
			self.f.oddsBack = true
			show.odds:Hide(false)
		end
		self:glide("m", 1.15, rv.ground, 3)
		local hero, v11, v12 = rv:Hero()
		return hero, v11, v12, 0, 60
	end

	function state:_Cosmic(p: number, p2: number)
		local fx = self.fx
		local tl = self.tl
		local s = self.S
		local h = self.H
		local d = self.d
		local m = self.M
		local rv = self.rv
		local show = self.show
		local col = self.col

		local v = (self.show.odds and 2.1 or 1.15) + 14.719999999999999
		local v2 = v + 3.1
		self.needAt = 13.319999999999999
		local z0 = self.z0
		if not self.k then
			local zh = self:reach(function(p) return HuntClips.Lunge(z0, p, 0) end, 0.4, -self.Rr * 0.98)
			local zd = zh - 1.35
			self.k = {
				past = HuntClips.Past(z0),
				lunge = HuntClips.Lunge(z0, zh, 0),
				doubt = HuntClips.Doubt(zh),
				zh = zh,
				zd = zd,
				zc = zd - 1.2,
				awe = nil,
			}
			self.k.plant = self:stand(0.9, self.k.zc, 0)
		end
		local k = self.k
		local v3 = -(self.cD + 13)
		if p2 < 0.75 then
			self:pose(k.past, 1.6)
		elseif p2 < 1.5 then
			self:pose(k.lunge, 0, { blend = 0.6 })
		elseif p2 < 2.65 then
			self:pose(k.lunge, min(p2 - 1.5, (p2 - 1.9) * 0.5 + 0.4), { blend = 0.08 })
		elseif p2 < 8.419999999999998 then
			self:pose(
				k.doubt,
				if p2 < 7.099999999999999 then min(p2 - 2.65, 1.4) else p2 - 6.799999999999999 - 0.3 + 1.4,
				{
					blend = 0.2,
					tweak = function(data)
						local smoothed = smooth(seg(p2, 7.149999999999999, 7.899999999999999))
						data.root[3] -= 0.7 * smoothed
						data.root[5] += 5 * smoothed
						data.N[1] += 6 * smoothed
						data.LS[1] += 26 * smoothed
					end,
				}
			)
		elseif p2 < 13.37 then
			local result = seg(p2, 8.299999999999999, 11.799999999999999)
			local cframe = k.plant
				* CFrame.Angles(rad(7 * result + sin(p2 * 31) * 2.5 * result), 0, rad(sin(p2 * 27) * 2 * result))
			self:spear(cframe)
			local shaftAt = HuntBody.shaftAt(cframe, -self.L * 0.06)
			local localPoint = s:PointToObjectSpace(shaftAt)
			local t = smooth(seg(p2, 8.399999999999999, 9.2))
			self:pose(HuntClips.Cling, 0, {
				free = true,
				blend = 0.35,
				tweak = function(data)
					local sum = sin(p2 * 9) * 0.5 + sin(p2 * 23) * 0.35
					data.root[1], data.root[2], data.root[3] = localPoint.X - 0.45 + sum * 0.25 * t, localPoint.Y - self.A.standOffset + sin(p2 * 13) * 0.25 * t - 0.35 * (1 - t), localPoint.Z + lerp(1.2, 2.7, t)
					data.root[5] = lerp(-20, -80, t) + sum * 5 * t
					data.root[6] = sin(p2 * 7) * 8 * t
					data.LH[1] += sin(p2 * 17) * 16 * t
					data.RH[1] += sin(p2 * 15 + 2) * 16 * t
					data.LK[1] -= sin(p2 * 19) * 14 * t
					data.RK[1] -= sin(p2 * 21 + 1) * 14 * t
				end,
			})
			self:hand("Right", cframe, self.L * 0)
			self:hand("Left", cframe, -self.L * 0.13)
		else
			if not k.awe then
				k.awe = HuntClips.Awe(self.lx * 0.55, v3, self:yawTo(self.lx * 0.55, v3))
				self.spot = self:stand(self.lx * 0.55 + 2, v3 + 0.6, 6)
			end
			self:pose(k.awe, max(0, p2 - 13.37 - 0.5) * 0.75, { blend = 0, free = true, eye = true })
			self:spear(self.spot)
		end
		self:once("in", true, function()
			show:cue("riteStop", { soft = true })
			if fx then
				fx:aura(0)
				fx.tip.to = 0.15
				fx:grade(Color3.fromRGB(214, 206, 244), -0.3, 0.16, -0.06, 2.4)
				if fx.ecl then fx.ecl.amt = 0.1 end

				local keep = self:keep(FxKit.Host(fx.folder, newCFrame(self:center()), Vector3.new(34, 34, 34)))
				self.drift = FxKit.Emit(keep, "mote", {
					c = col,
					l = white,
					s = 1.3,
					shape = "Sphere",
					surface = true,
					inward = true,
					sp = 3,
					life = 1.6,
					rate = 26,
				})
			end
		end)

		if p2 < 1.9 then
			tl.crackU = lerp(0.62, 0.02, smooth(seg(p2, 0.25, 1.35)))
		elseif p2 < 8.299999999999999 then
			tl.crackU = 0.02
		else
			tl.crackU = 0.02 + 0.98 * seg(p2, 8.299999999999999, 11.799999999999999)
		end
		if show.E and p2 < 1.4 then show.E.swell = sin(p2 * 9) * 0.02 * (1 - p2 / 1.4) end
		self:once("lunge", p2 >= 1.66, function()
			show:cue("rushGo", { at = self:chest(), dir = -s.LookVector })
		end)
		self:once("nothing", p2 >= 1.9, function()
			show:cue("riteHush", {})
			if fx then
				FxKit.Shock(fx.folder, self:face(self:P(0, h * 0.5, -self.Rr)), {
					r0 = 0.5,
					r = 9,
					dur = 1.1,
					c = Color3.fromRGB(150, 130, 220),
					a = 0.35,
					b = 1.4,
				})
				fx:grade(Color3.fromRGB(190, 184, 230), -0.6, 0.22, -0.12, 4)
			end
		end)

		for i, v4 in ipairs({
			{ 0.55, 0.6 },
			{ 0.95, 0.4 },
			{ 1.05, 0.62 },
			{ 1.4, 0.24 },
			{ 1.5, 0.4 },
			{ 1.72, 0.12 },
		}) do
			self:once("fl" .. i, p2 >= 1.9 + v4[1], function()
				show:dark(v4[2], 0.03)
				show:cue("flicker", { i = i })
				if self.putOut then self.putOut(i) end
			end)
		end
		self:once("lights", p2 > 0.4, function() self.putOut = self:worldLights(6) end)
		self:once("off", p2 >= 3.9, function()
			self.black = self:keep(new("Frame", {
				BackgroundColor3 = black,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(-300, -200),
				Size = UDim2.new(1, 600, 1, 400),
				ZIndex = 80,
			}, show.ctx.gui))
			show:dark(0, 0)
			show:cue("blackout", {})
			if show.E and show.E.lookFx then
				pcall(show.E.lookFx.Destroy, show.E.lookFx)
				show.E.lookFx = nil
			end
		end)

		if self.black and p2 > 4.2 and p2 < 5.449999999999999 then
			if not self.lbl then
				self.lbl = new("TextLabel", {
					BackgroundTransparency = 1,
					Font = Enum.Font.FredokaOne,
					Text = "",
					TextColor3 = Color3.fromRGB(226, 220, 240),
					TextSize = 46 * show.ctx.uiScale,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Size = UDim2.fromOffset(700, 60),
					ZIndex = 81,
				}, self.black)
			end
			local rounded = math.floor(21 * seg(p2, 4.2, 4.95))
			if rounded ~= self.n then
				self.n = rounded
				self.lbl.Text = ("What have you done..."):sub(1, rounded)
				if rounded > 0 and ("What have you done..."):sub(rounded, rounded) ~= " " then
					show:cue("key", { i = rounded })
				end
			end
			self.lbl.TextTransparency = seg(p2, 5.2299999999999995, 5.43)
		end

		self:once("void", p2 >= 5.35, function()
			if self.lbl then self.lbl.Visible = false end
			self.lampS, self.lampE = self:lamp(17, Color3.fromRGB(214, 204, 255)), self:lamp(15, col)
			if fx then
				fx.mode = "hole"
				fx:void(150)
				if fx.ecl then
					fx.ecl.p:Destroy()
					fx.ecl = nil
					if fx.hole then
						fx.hole:Destroy()
						fx.hole = nil
					end
				end
				fx.tip.to = 0.7
				fx:grade(Color3.fromRGB(214, 200, 255), 0.05, 0.2, 0, 30)
			end
		end)
		if self.black and p2 >= 5.449999999999999 and p2 < 12.02 then
			local backgroundTransparency = seg(p2, 5.449999999999999, 6.249999999999999)
			self.black.BackgroundTransparency = backgroundTransparency
			self.black.Visible = backgroundTransparency < 1
		end
		if self.lampS then
			local shaft = tl.out.shaft
			if shaft then
				self.lampS.p.CFrame = newCFrame(HuntBody.shaftAt(shaft, self.L * 0.42))
			end
			self.lampE.p.CFrame = newCFrame(self:P(0, h * 0.5, -(self.Rr + 1.6)))
			self.lampS.l.Brightness = if p2 < 12.02 then sin(p2 * 5) * 0.2 + 2.1 else 0
			self.lampE.l.Brightness = if p2 < 8.299999999999999
				then sin(p2 * 2.1) * 0.35 + 0.5 + 1.6 * smooth(seg(p2, 6.799999999999999, 7.199999999999999))
				elseif p2 < 12.02 then 2.4
				else 0
		end

		self:once("eye", p2 >= 6.799999999999999, function()
			show:cue("storyEye", {})
			local keep = self:keep(FxKit.Host(show.ctx.folder, newCFrame(self:center())))
			local g = self:keep(new("BillboardGui", {
				Adornee = keep,
				Size = UDim2.fromScale(1, 0),
				LightInfluence = 0,
				Brightness = 1.7,
				StudsOffset = newVector3(0, 0, self.Rr * 1.12),
				MaxDistance = 500,
			}, show.ctx.folder))
			new("ImageLabel", {
				BackgroundTransparency = 1,
				Image = FxKit.T.eye,
				Size = UDim2.fromScale(1, 1),
				ImageColor3 = col:Lerp(white, 0.55),
			}, g)
			self.eg = { h = keep, g = g }
			tl:kick(0.9, 0.5)
		end)
		if self.eg then
			self.eg.h.CFrame = newCFrame(self:center())
			local product = outc(seg(p2, 6.799999999999999, 7.019999999999999))
				* (
					1
					- 0.86
						* smooth(seg(p2, 7.299999999999999, 7.379999999999999))
						* (1 - smooth(seg(p2, 7.399999999999999, 7.519999999999999)))
				)
				* (1 - inc(seg(p2, 8.249999999999998, 8.419999999999998)))
			local xScale = self.Rr * 2.5
			self.eg.g.Size = UDim2.fromScale(xScale, xScale * product)
			self.eg.g.Enabled = product > 0.02
		end

		self:once("hole", p2 >= 8.299999999999999, function()
			if self.drift then self.drift.Rate = 0 end
			if fx then
				if fx.ecl then
					fx.ecl.p:Destroy()
					fx.ecl = nil
				end
				fx:halo(function() return self:center() + Vector3.yAxis * h * 0.35 end, 0.3, col, 34)
				fx.eggHalo = true
				fx.ecl.t = 1
				local keep = self:keep(FxKit.Host(fx.folder, newCFrame(self:center()), Vector3.new(38, 38, 38)))
				self.suck = {
					FxKit.Emit(keep, "wisp", {
						c = col,
						s = 0.5,
						shape = "Sphere",
						surface = true,
						inward = true,
						sp = 2.4,
						life = 1.2,
					}),
					FxKit.Emit(keep, "rock", {
						c = fx:dust():Lerp(col, 0.25),
						s = 1.3,
						shape = "Sphere",
						surface = true,
						inward = true,
						sp = 0.95,
						g = 0,
						life = 1,
					}),
					FxKit.Emit(keep, "streak", {
						c = col,
						s = 1.3,
						shape = "Sphere",
						surface = true,
						inward = true,
						sp = 0.5,
						life = 3,
					}),
				}
				local keep2 = self:keep(FxKit.Host(
					fx.folder,
					newCFrame(self:floor(0, k.zc) + Vector3.new(0, 1.5, 0))
						* CFrame.lookAt(newVector3(), s.VectorToWorldSpace(s, Vector3.new(0, 0.12, 1))).Rotation,
					Vector3.new(16, 5, 1)
				))
				self.wind = FxKit.Emit(keep2, "streak", {
					c = col,
					l = white,
					s = 1.1,
					shape = "Box",
					dir = Enum.NormalId.Front,
					spread = Vector2.new(6, 6),
					sp = 0.9,
					life = 2,
				})
				fx:grade(Color3.fromRGB(206, 190, 255), 0.18, 0.26, 0, 30)
			end
			show:cue("holeOpens", {})
			tl:kick(1.6, 0.6)
		end)
		self:once("plant", p2 >= 8.44, function()
			show:cue("stab", { at = HuntBody.shaftAt(k.plant, self.L * 0.36), dir = -Vector3.yAxis })
			tl:kick(1.2, 0.3, -Vector3.yAxis)
		end)
		local result = seg(p2, 8.299999999999999, 11.799999999999999)
		if self.suck then
			local v4 = if p2 < 11.799999999999999 then 1 else 0
			self.suck[1].Rate, self.suck[2].Rate, self.suck[3].Rate = (14 + 46 * result) * FxKit.Q() * v4, (10 + 50 * result) * FxKit.Q() * v4, (20 + 130 * result) * FxKit.Q() * v4
			self.wind.Rate = (20 + 110 * result) * FxKit.Q() * v4
			local ecl = fx.ecl
			if ecl and p2 < 13.37 then
				if p2 < 11.799999999999999 then
					ecl.r = lerp(0.3, max(h * 0.9, 4.4), outc(seg(p2, 8.299999999999999, 9.2))) * (1 + 0.45 * result)
				else
					ecl.r = lerp(ecl.r, 0.05, 1 - math.exp(-p * 26))
				end
				ecl.behind = lerp(34, 18, result)
			end
		end
		if show.E and p2 >= 8.299999999999999 then
			show.E.lift = 3.2 * smoother(result) * (h / 5)
			local v4 = result * result * 0.1
			show.E.tilt = CFrame.Angles(sin(p2 * 47) * v4, p2 * 0.4 * result, sin(p2 * 53 + 1) * v4)
		end
		if p2 > 8.299999999999999 and p2 < 11.799999999999999 then
			self.q = (self.q or 0) - p
			if self.q <= 0 and fx then
				self.q = lerp(0.3, 0.07, result)
				tl:kick(0.25 + 0.7 * result, 0.2)
				local angle = random:NextNumber(0, 2 * math.pi)
				local center = self:center()
				fx:bolt(center + newVector3(cos(angle) * 16, random:NextNumber(-2, 14), sin(angle) * 6), center, {
					col = col,
					w = 0.2,
					n = 7,
					amp = 0.1,
					life = 0.13,
				})
			end
		end
		self:once("fall", p2 >= 11.799999999999999, function()
			show:cue("collapse", {})
			if fx then
				fx:pop(0.12)
				for _, v in ipairs(self.suck) do
					v.Enabled = false
				end
				self.wind.Enabled = false
			end
		end)
		self:once("none", p2 >= 12.02, function()
			if self.black then self.black.Visible, self.black.BackgroundTransparency = true, 0 end
			show:cue("nothing", {})
			self:noEgg()
			if self.eg then self.eg.g.Enabled = false end
			self.pt = new("ImageLabel", {
				BackgroundTransparency = 1,
				Image = FxKit.T.glow,
				ImageColor3 = white,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.42),
				Size = UDim2.fromOffset(26, 26),
				ZIndex = 82,
			}, self.black)
		end)
		if self.pt then
			local value = seg(p2, 12.02, 13.37)
			local sum = lerp(30, 9, smooth(value)) + 260 * inc(seg(value, 0.86, 1))
			self.pt.Size = UDim2.fromOffset(sum, sum)
			self.pt.ImageTransparency = sin(p2 * 40) ^ 2 * 0.12
		end

		self:once("birth", p2 >= 13.37, function()
			show:cue("storyBirth", {})
			show:cue("mystery", { v = 0.42, s = 0.7, oct = 0.94, cut = v - 13.37 - 0.15 })
			rv:Stand(self:floor(0, 0), s.LookVector)
			rv:HideEggs(90)
			m.hide, m.shape, m.line = false, 1, 0
			show:dark(0.05, 0)
			if fx then
				self:back(col, 1, self.cW + 20, 0.6)
				fx.ecl.litK = 1.6
				self.gal = self:keep(FxKit.Flat(fx.folder, {
					cf = newCFrame(0, -500, 0),
					tex = FxKit.T.galaxy,
					c = white,
					size = 10,
					a = 0,
					b = 1.7,
				}))
				fx:grade(Color3.fromRGB(226, 216, 255), 0.12, 0.2, 0, 30)
				local keep = self:keep(FxKit.Host(
					fx.folder,
					newCFrame(rv.ground + Vector3.yAxis * self.cH * 0.5),
					(newVector3(self.cW * 2 + 16, self.cH, self.cW * 2 + 16))
				))
				FxKit.Emit(keep, "mote", { c = col, l = white, s = 1.6, shape = "Box", sp = 0.5, rate = 30 })
				FxKit.Emit(keep, "glint", { c = col, l = white, s = 1, shape = "Box", rate = 9 })
			end
			tl:kick(1.2, 0.8)
		end)
		if self.black and p2 >= 13.37 then
			local result2 = seg(p2, 13.37, 13.87)
			self.black.BackgroundTransparency = result2
			if self.pt then self.pt.ImageTransparency = result2 end
			if result2 >= 1 then self.black.Visible = false end
		end
		if not m.hide then
			if fx and fx.ecl then
				local outc2 = outc(seg(p2, 13.37, 14.87))
				fx.ecl.r = max(1, max(self.cH * 0.66, 9) * outc2)
			end
			if self.gal then
				self.gal:Set({
					cf = self:face(rv.ground + Vector3.yAxis * self.cH * 0.62, self.cW + 60),
					size = self.cH * 6.5,
					a = 0.95 * smooth(seg(p2, 14.719999999999999, v + 1.6)),
					spin = p2 * 0.05,
				})
			end
			m.cf = CFrame.lookAt(rv.ground, rv.ground + rv.mface) + Vector3.yAxis * (sin(p2 * 0.9) * 0.35 + 0.5)
			local t = smooth(seg(p2, v, v + 1.9))
			m.shape = 1 - smooth(seg(p2, v, v + 0.7))
			m.line = 0.4 * t
			m.s = 1.18

			if fx and fx.ecl then
				fx.ecl.litTo = if v > p2 then 1 else 0.06
				fx.ecl.litK = if v > p2 then 1.6 else 2.2
				fx.ecl.amt = 1
			end
			local face = rv.face
			if v2 > p2 then
				m.keyAt = rv.ground
					+ face * (self.cD + self.cW * 0.5 + 10)
					+ face:Cross(Vector3.yAxis) * lerp(self.cW + 8, -(self.cW + 4), t)
					+ Vector3.yAxis * self.cH * lerp(0.95, 0.8, t)
				m.keyTo = rv.ground + Vector3.yAxis * self.cH * lerp(0.75, 0.46, t)
				m.keyAngle = lerp(44, 80, t)
			else
				m.keyAt, m.keyTo, m.keyAngle = nil, nil, nil
			end

			m.key, m.fill, m.glow, m.embers = 2.2 * smooth(seg(p2, v, v + 0.5)), 0.9 * t, 1 + 1.4 * t, 40 * t
		end

		m.eyes = smooth(seg(p2, 14.719999999999999, 15.02)) * (1 - smooth(seg(p2, v + 1, v + 2)))
		self:once("eyes", p2 >= 14.719999999999999, function() show:cue("storyEyes", {}) end)
		self:once("roll", p2 >= 13.87, function() self:odds(v - 13.37 - 0.5) end)
		self:once("lit", v <= p2, function()
			show:cue("storyStars", {})
			self:boom()
			rv:Special(0.9)
		end)
		self:once("full", p2 >= v + 1.3, function()
			show:cue("storyOut", { big = true, dragon = rv.roars, cosmic = true })
			if fx then
				FxKit.Shock(fx.folder, newCFrame(rv.ground + Vector3.new(0, 0.6, 0)), {
					r0 = self.cW,
					r = self.cW + 30,
					dur = 1.1,
					c = col,
					a = 0.7,
					b = 2.4,
				})
				fx:pop(0.08)
			end
			tl:kick(1.8, 0.9)
		end)
		self:once("fin", v2 <= p2, function()
			rv:Present(0, 1.1)
			self.ended = true
		end)

		if p2 < 1.55 then
			self:cut("a")
			local t = smooth(p2 / 1.5)
			return
				self:P(lerp(4.6, 5.4, t), lerp(1.5, 1.8, t), z0 - lerp(6.6, 5.4, t)),
				self:P(0, lerp(2.4, 3.2, t), z0 * lerp(0.75, 0.42, t)),
				lerp(48, 45, t),
				lerp(0, -3, t),
				16
		elseif p2 < 2.65 then
			self:cut("b")
			local result2 = seg(p2, 1.5, 2.65)
			return
				self:P(-(d * 0.8 + 4.6), lerp(2.2, 2.6, result2), -self.Rr - 4.4),
				self:P(0, h * 0.4 + 0.5, -self.Rr - 2.6),
				lerp(50, 44, smooth(result2)),
				2,
				20
		elseif p2 < 5.3999999999999995 then
			self:cut("c")
			local t = smooth(seg(p2, 2.65, 3.9))

			return
				self:P(lerp(10, 8.6, t), lerp(6.2, 5.2, t), k.zd - lerp(12, 10.6, t)),
				self:P(0, h * 0.32 + 1, k.zd * 0.45),
				46,
				lerp(0, 3, t),
				16
		elseif p2 < 6.8199999999999985 then
			self:cut("d")
			local t = seg(p2, 5.449999999999999, 6.799999999999999)

			return
				self:P(lerp(15, 13.4, t), lerp(2.6, 2.4, t), k.zd - 2 - lerp(7, 6.2, t)),
				self:P(0, h * 0.4 + 0.4, k.zd * 0.52),
				42,
				0,
				20
		elseif p2 < 8.319999999999999 then
			self:cut("e")
			local t = smooth(seg(p2, 6.799999999999999, 8.299999999999999))
			local over = self:over(self:P(0, 3.6, k.zd), lerp(7.4, 6.2, t), 1, 3.1, 0.42, self:center())
			return over, self:P(-0.5, h * 0.5, 0), lerp(46, 34, t), lerp(0, 5, t), 24
		elseif p2 < 12.02 then
			if p2 < 10.049999999999999 then
				self:cut("f")
				local t = smooth(seg(p2, 8.299999999999999, 10.049999999999999))

				return
					self:P(lerp(-6.4, -5.2, t), lerp(1.2, 1.6, t), k.zc - lerp(5.8, 4.6, t)),
					self:P(0.2, lerp(2.4, 3.2, t), k.zc + 2.2),
					lerp(52, 60, t),
					lerp(-6, 7, t),
					22
			end
			self:cut("g")
			local t = smooth(seg(p2, 10.049999999999999, 11.799999999999999))

			local result2 = inc(seg(p2, 11.799999999999999, 12.02))

			return
				self:P(lerp(9, 6.4, t), lerp(2.2, 3.2, t), k.zc - lerp(12.5, 9, t) + 6 * result2),
				self:center() + Vector3.yAxis * lerp(1.2, 0.4, t),
				lerp(56, 68, t) - 26 * result2,
				lerp(8, -9, t),
				16
		elseif p2 < v + 0.35 then
			self:cut("h")
			local t = smooth(seg(p2, 13.37, v + 0.35))
			local over, v4 = self:over(self:P(self.lx * 0.55, 2.2, v3), lerp(9, 7.4, t), -1, lerp(0.8, 1.1, t), 0.28)
			return over, v4, lerp(64, 58, t), lerp(2, -2, t), 14
		end
		self:glide("m", 0.6, rv.ground)
		local portrait, v4 = self:portrait(-0.5 + 0.25 * seg(p2, v, v + 1.4), -0.4, 1.12)
		local hero, v5, v6, v7, v8 = self:hero({ portrait, v4, 48, -5 }, v + 1.35, v2 - 0.2, 1.02)
		return hero, v5, v6, v7, v8
	end
end