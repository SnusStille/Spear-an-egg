local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local parent = script.Parent
local parent2 = parent.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")
local FxKit = require(Shared:WaitForChild("FxKit"))
local newVector3, newCFrame = Vector3.new, CFrame.new
local white = Color3.new(1, 1, 1)
local black = Color3.new()
local sin, cos = math.sin, math.cos
local rad, max, min = math.rad, math.max, math.min
local fromRGB = Color3.fromRGB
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
local HuntSky = {}
HuntSky.MIN_INCOME = 1_000_000

HuntSky.BOX = {
	"rbxassetid://88106901550598",
	"rbxassetid://132185203179846",
	"rbxassetid://128134922394605",
	"rbxassetid://100183084603764",
	"rbxassetid://85701142270660",
	"rbxassetid://112677988091427",
}
local done = false
function HuntSky.Warm()
	if done then return end
	done = true
	task.spawn(function()
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(HuntSky.BOX) end)
	end)
end

local dict = { Common = 0.16, Rare = 0.17, Epic = 0.2, Legendary = 0.3 }
function HuntSky.Rare(data, value: string?)
	local mutation = type(data) == "table" and type(data.Mutation) == "table" and data.Mutation or nil
	if not mutation then return false end
	local size, visual = mutation.Size or "Normal", mutation.Visual or "Normal"
	if size == "Normal" and visual == "Normal" then return false end

	if type(mutation.Income) ~= "number" or not (mutation.Income >= HuntSky.MIN_INCOME) then
		return false
	end
	local success, result = pcall(function()
		local MutationConfig = require(Shared:WaitForChild("MutationConfig"))
		local luck = if type(mutation.Luck) == "number" and mutation.Luck >= 1 then mutation.Luck else 1
		local function atLeast(list, chances, id)
			local sum, flag = 0, false
			for _, item in ipairs(list) do
				if item.Id == id then flag = true end
				if flag then sum += chances[item.Id] or 0 end
			end
			return sum
		end
		local sizeChances = MutationConfig.SizeChances(luck)
		local visualChances = MutationConfig.VisualChances(luck)
		local product = atLeast(MutationConfig.Sizes, sizeChances, size)
			* atLeast(MutationConfig.Visuals, visualChances, visual)
		local sum, sum2 = 0, 0
		for _, size2 in ipairs(MutationConfig.Sizes) do
			for _, visual2 in ipairs(MutationConfig.Visuals) do
				if size2.Id ~= "Normal" or visual2.Id ~= "Normal" then
					local product2 = atLeast(MutationConfig.Sizes, sizeChances, size2.Id)
						* atLeast(MutationConfig.Visuals, visualChances, visual2.Id)
					local product3 = (sizeChances[size2.Id] or 0) * (visualChances[visual2.Id] or 0)
					if product2 < product - 1e-12 then
						sum += product3
					elseif product2 <= product + 1e-12 then
						sum2 += product3
					end
				end
			end
		end
		local hatchId = tostring(data.HatchId or data.PetId)
		local v = 7
		for i = 1, #hatchId do
			v = (v * 33 + hatchId:byte(i)) % 1000003
		end
		return sum + sum2 * (v % 1000) / 1000
	end)
	return success and result <= (dict[value or "Common"] or 0.16)
end

local v = {
	Golden = { fromRGB(255, 206, 60), fromRGB(255, 140, 30), fromRGB(255, 238, 150), fromRGB(255, 96, 50) },
	Chrome = { fromRGB(196, 226, 255), fromRGB(120, 180, 255), fromRGB(190, 150, 255), fromRGB(140, 255, 240) },
	Void = { fromRGB(150, 60, 255), fromRGB(255, 70, 230), fromRGB(90, 90, 255), fromRGB(200, 130, 255) },
	Rainbow = {
		fromRGB(255, 70, 80),
		fromRGB(255, 160, 40),
		fromRGB(255, 236, 70),
		fromRGB(80, 240, 110),
		fromRGB(60, 200, 255),
		fromRGB(110, 100, 255),
		fromRGB(240, 80, 255),
	},
	Astral = {
		fromRGB(120, 90, 255),
		fromRGB(60, 226, 255),
		fromRGB(255, 70, 214),
		fromRGB(110, 255, 220),
		fromRGB(190, 90, 255),
	},
}
local function paletteOf(hatch)
	local visual = hatch and type(hatch.Mutation) == "table" and hatch.Mutation.Visual or "Normal"
	return v[visual] or v.Rainbow
end

function HuntSky.Story(self)
	require(parent:WaitForChild("HuntBody"))
	local HuntClips = require(parent:WaitForChild("HuntClips"))
	local HuntCombo = require(parent:WaitForChild("HuntCombo"))
	local TrainCombat = require(parent2:WaitForChild("TrainCombat"))
	local CombatFx = require(parent2:WaitForChild("CombatFx"))

	local list = {
		{ Vector3.new(0, 0, -1), Vector3.yAxis },
		{ Vector3.xAxis, Vector3.yAxis },
		{ Vector3.zAxis, Vector3.yAxis },
		{ Vector3.new(-1, 0, 0), Vector3.yAxis },
		{ Vector3.yAxis, Vector3.zAxis },
		{ -Vector3.yAxis, Vector3.new(0, 0, -1) },
	}

	function self:_heaven(hvK: number)
		local fx = self.fx
		if not fx then return end
		if not self.hv then
			self.hv, self.box = {}, {}
			local pal = self.pal
			local imageColor = white:Lerp(pal[1], 0.14)
			for i, item in ipairs(list) do
				local sky = self:keep(FxKit.Host(fx.folder, newCFrame(0, -900, 0), Vector3.new(300, 300, 0.05)))
				sky.Name = "Sky"
				local surfaceGui = Instance.new("SurfaceGui")
				local front = Enum.NormalId.Front
				local fixedSize = Enum.SurfaceGuiSizingMode.FixedSize
				local vector2 = Vector2.new(1024, 1024)
				surfaceGui.Face = front
				surfaceGui.SizingMode = fixedSize
				surfaceGui.CanvasSize = vector2
				surfaceGui.LightInfluence = 0
				surfaceGui.Brightness = 1.15
				surfaceGui.MaxDistance = 0
				surfaceGui.ZOffset = -1000
				surfaceGui.ClipsDescendants, surfaceGui.ResetOnSpawn = true, false
				local imageLabel = Instance.new("ImageLabel")
				imageLabel.BorderSizePixel, imageLabel.BackgroundColor3 = 0, fromRGB(8, 5, 26)
				local udim = UDim2.fromScale(1, 1)
				local image = HuntSky.BOX[i]
				imageLabel.BackgroundTransparency = 1
				imageLabel.Size = udim
				imageLabel.Image = image
				imageLabel.ImageColor3 = imageColor
				imageLabel.ImageTransparency = 1
				imageLabel.Parent = surfaceGui
				surfaceGui.Parent = sky
				self.box[i] = {
					p = sky,
					im = imageLabel,
					at = CFrame.fromMatrix(item[1] * 150, item[2]:Cross(item[1]), item[2], item[1]),
				}
			end

			local vector = self.rv.spotCam and self.rv.ground - self.rv.spotCam or self.S1.LookVector
			self.skyCF = CFrame.lookAt(Vector3.zero, newVector3(vector.X, 0, vector.Z).Unit)
				* CFrame.Angles(0, math.rad(16), 0)
			for _, v in ipairs({
				{ 62, 40, 52, white:Lerp(pal[2], 0.35), 0.75, 0.05 },
				{ -118, 22, 40, white:Lerp(pal[#pal], 0.35), 0.7, -0.06 },
			}) do
				local angle = rad(v[1])
				local angle2 = rad(v[2])
				local keep = self:keep(FxKit.Flat(fx.folder, {
					cf = newCFrame(0, -900, 0),
					tex = FxKit.T.galaxy,
					c = v[4],
					size = v[3],
					a = 0,
					b = 1.7,
					le = 1,
				}))
				table.insert(self.hv, {
					f = keep,
					d = newVector3(cos(angle) * cos(angle2), sin(angle2), sin(angle) * cos(angle2)),
					a = v[5],
					w = v[6],
					z = v[3],
				})
			end
			fx:void(130)
			fx.vd.p.Transparency = 1
		end
		local position = Workspace.CurrentCamera.CFrame.Position
		self.skyCF *= CFrame.Angles(0, math.rad(0.5) * (self.dt or 0), 0)
		local cframe = self.skyCF + position
		for _, v in ipairs(self.box) do
			v.p.CFrame = cframe * v.at
			if hvK ~= self.hvK then
				local remaining = 1 - smooth(hvK)
				v.im.BackgroundTransparency = remaining
				v.im.ImageTransparency = remaining
			end
		end
		for _, v in ipairs(self.hv) do
			local worldVector = cframe:VectorToWorldSpace(v.d)
			local vector = -worldVector
			local unit = vector:Cross(if math.abs(vector.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis).Unit
			v.f.spin += v.w * (self.dt or 0)
			v.f:Set({ a = v.a * smooth(hvK * 1.3 - 0.3), size = v.z * (0.6 + 0.4 * outc(hvK)) })
			v.f.part.CFrame = CFrame.fromMatrix(position + worldVector * 128, unit, vector)
		end
		self.hvK = hvK
	end

	function self:_phantom(p: number, hits: number)
		local pup = self.pup
		local target = self:center()
		local humanoidRootPart = pup and pup:FindFirstChild("HumanoidRootPart")
		if not humanoidRootPart then return end
		local angle = random:NextNumber(0, 2 * math.pi)
		local randomAngle = random:NextNumber(-0.9, 1.1)
		local vector = newVector3(cos(angle) * cos(randomAngle), sin(randomAngle), sin(angle) * cos(randomAngle))
		local position = target + vector * (self.Rr + random:NextNumber(3.5, 7))
		local entry = self.pal[p * 3 % #self.pal + 1]
		CombatFx.BodyGhost(
			pup,
			entry,
			0.34,
			0.8,
			nil,
			CFrame.lookAt(position, target)
				* CFrame.Angles(math.rad(-50), 0, random:NextNumber(-1.6, 1.6))
				* humanoidRootPart.CFrame:Inverse()
		)
		local fx = self.fx
		if fx then
			local cross = vector:Cross((newVector3(
				random:NextNumber(-1, 1),
				random:NextNumber(-1, 1),
				random:NextNumber(-1, 1)
			)))
			local unit = cross.Unit
			FxKit.Cut(fx.folder, CFrame.fromMatrix(target, vector, unit), {
				r = self.Rr + 5 + p / hits * 7,
				c = entry,
				l = white,
			})
		end
	end
	function self:_storm(p: number)
		local show = self.show
		local fx = self.fx
		local s = self.S
		local h = self.H
		local v = self.Rr * 0.9
		local pal = self.pal
		local pup = self.pup
		if not pup then return end
		local humanoid = pup:FindFirstChildOfClass("Humanoid")
		local humanoidRootPart = pup:FindFirstChild("HumanoidRootPart")
		if not humanoid or not humanoidRootPart then return end
		local position = s.Position
		local lookVector = s.LookVector
		local y = humanoid.HipHeight + humanoidRootPart.Size.Y / 2
		local position2 = position - lookVector * (v + 5) + Vector3.yAxis * y
		humanoidRootPart.CFrame = CFrame.lookAt(position2, position2 + lookVector)
		local clamped = math.clamp(h * 0.46, 2, 4.8)
		local function contact(ry: number, a: number, b: number)
			local worldVector = CFrame.Angles(0, ry, 0):VectorToWorldSpace(-lookVector)
			local clamped2 = math.clamp(clamped + (a or 0), 1, h * 0.86)
			local remaining = math.sqrt(max(0.12, 1 - ((clamped2 - h * 0.48) / (h * 0.55)) ^ 2))
			return position
				+ worldVector * v * remaining
				+ worldVector:Cross(Vector3.yAxis) * (b or 0) * 0.6
				+ Vector3.yAxis * clamped2
		end
		local weapon = TrainCombat.Weapon(pup)
		local class = weapon and weapon.class or "standard"
		local set = weapon and weapon.set and HuntCombo.SETS[weapon.set]
			or HuntCombo.SETS[class]
			or HuntCombo.SETS.standard
		local hits = if class == "heavy" then 13 elseif FxKit.Q() < 0.6 then 16 else 21
		self.hits = hits
		local result = {}
		local sum = 0
		for i = 1, hits do
			local ratio = (i - 1) / (hits - 1)
			local t = lerp(0.34, 0.13, ratio ^ 0.7) * (class == "heavy" and 1.6 or 1)
			sum += t
			result[i] = {
				a = (i % 2 == 1 and 1 or -1) * (i * 0.618 % 1 * 74 + 52),
				t = t,
				move = set[(i - 1) % #set + 1],
				hop = i * 0.382 % 1 * 1.9 + 0.5,
			}
		end
		for _, v2 in ipairs(result) do
			v2.t = max(0.1, v2.t * p / sum)
		end
		local function col(x: number)
			return pal[(x - 1) % #pal + 1]
		end
		pcall(TrainCombat.Surge, pup, {
			tip = function(a, b) return contact(0, a or 0, b or 0) end, out = -lookVector, interval = 0.4, color = col(1), light = col(1):Lerp(white, 0.6),
			center = newVector3(position.X, 0, position.Z),
			side = function(degrees: number)
				local ang = rad(degrees)
				return { ang = ang, tip = function(a, b) return contact(ang, a or 0, b or 0) end }
			end,
			plan = function() return result end, colorOf = function(p: number)
				return col(p), col(p):Lerp(white, 0.5)
			end,
			onDash = function(p: number)
				if p % 2 == 1 or p > hits - 5 then show:cue("comboDash", { i = p, n = hits }) end
			end,
			onHit = function(tip, dir, p)
				if show.dead or self.done or self.stormOff then return end
				local hitN = p.index
				local ratio = hitN / hits
				local t = self.t
				self.hitN = hitN
				self.hitT = t
				self.spinV = (self.spinV or 0) + (hitN % 2 == 0 and 1 or -1) * (2.4 + 3 * ratio)
				self.jolt = newVector3(random:NextNumber(-1, 1), 0, random:NextNumber(-1, 1)) * (0.3 + 0.3 * ratio)
				show:cue("comboHit", {
					tip = tip,
					dir = dir,
					i = min(hitN, hits - 1),
					n = hits,
					final = false,
					class = class,
				})
				show:cue("skySlash", { i = hitN, n = hits, u = ratio })
				if self.lampE then
					self.lampE.l.Color = col(hitN)
				end
				if fx then
					local center = self:center()
					FxKit.Burst(fx.folder, newCFrame(tip), {
						{ "hit", 1, { s = 0.5 + 0.35 * ratio } },
						{ "streak", 12, { s = 1.7, sp = 1.4 } },
						{ "spark", 10, { s = 1.5, sp = 1.4 } },
						{ "shard", 4, { s = 1, sp = 1.2, c = fx:shell() } },
					}, { c = col(hitN), life = 1.4 })
					if hitN % 3 == 0 then
						local unit = newVector3(random:NextNumber(-0.6, 0.6), 1, random:NextNumber(-0.6, 0.6)).Unit
						FxKit.Shock(fx.folder, CFrame.fromMatrix(center, unit:Cross(lookVector).Unit, unit), {
							r0 = self.Rr,
							r = self.Rr + 9 + 8 * ratio,
							dur = 0.4,
							c = col(hitN),
							a = 0.85,
							b = 3,
						})
						fx:flash(center, col(hitN), 40, 3 + 3 * ratio, 0.3)
					end
					if hitN % 7 == 0 then fx:pop(0.1) end
				end
				self:_phantom(hitN, hits)
				if ratio > 0.45 and FxKit.Q() > 0.6 then self:_phantom(hitN + 40, hits) end
				self.tl:kick(0.45 + 0.75 * ratio, 0.2, dir)
				if hitN % 5 == 0 then self.tl:stop(0.035) end
			end,
			onDone = function() end,
		})
	end

	function self:_Sky(p: number, p2: number)
		local fx = self.fx
		local tl = self.tl
		local h = self.H
		local d = self.d
		local m = self.M
		local rv = self.rv
		local show = self.show

		local v = (show.odds and 2.7 or 1.8) + 9.2
		local v2 = v + 2.6
		self.needAt = 9.35
		if not self.S1 then
			self.S0, self.pal = self.S, paletteOf(show.hatch)
			local ground = self.egg.ground
			local unit = newVector3(self.S.LookVector.X, 0, self.S.LookVector.Z).Unit
			self.S1 = CFrame.lookAt(ground + Vector3.new(0, 230, 0), ground + Vector3.new(0, 230, 0) + unit)
		end
		local s0, s1, pal = self.S0, self.S1, self.pal
		local entry, entry2 = pal[1], pal[2]
		local z0 = self.z0
		if not self.k then
			local zh = self:reach(function(p) return HuntClips.Lunge(z0, p, 0.2) end, 0.4, -self.Rr * 0.9)
			local z1 = -(self.Rr + 13)
			local list = { 0, h * 0.74 + 0.9, -(self.Rr * 0.72 + 2.4) }
			self.k = {
				past = HuntClips.Past(z0),
				lunge = HuntClips.Lunge(z0, zh, 0.2),
				zh = zh,
				z1 = z1,
				gather = HuntClips.Gather(z1),
				smite = HuntClips.Smite(z1, list),
				beside = nil,
			}
		end
		local k = self.k

		if p2 < 0.25 then
			self:pose(k.past, 1.6)
		elseif p2 < 0.72 then
			self:pose(k.lunge, 0, { blend = 0.4 })
		elseif p2 < 1.8399999999999999 then
			self:pose(k.lunge, min(p2 - 0.72, 0.4), {
				blend = 0.08,
				tweak = function(data)
					local t = outc(seg(p2, 1.1099999999999999, 1.2999999999999998))
					local result = inc(seg(p2, 1.5399999999999998, 1.8399999999999999))
					data.root[2] += 0.7 * t - 1.1 * seg(p2, 1.39, 1.6199999999999999) + 9 * result
					data.root[5] += 44 * t
					data.W[1] += 24 * t
					data.N[1] += 14 * t
					data.RS[1] = lerp(data.RS[1], 172, t)
					data.RE[1] = lerp(data.RE[1], 6, t)
					data.LS[1] = lerp(data.LS[1], 30, t)
					data.sp[2] = lerp(data.sp[2], 84, t)
					if result > 0 then data.fL[6], data.fR[6] = 0, 0 end
				end,
			})
		elseif p2 >= 7.39 and p2 < 8.54 then
			self:pose(k.gather, (p2 - 7.39) * 1.25, {
				blend = 0,
				tweak = function(p)
					local v = 0.6 * seg(p2, 7.89, 8.54)
					p.root[1] += sin(p2 * 61) * 0.03 * v
					p.RS[1] += sin(p2 * 57) * 1.6 * v
				end,
			})
		elseif p2 >= 8.54 and p2 < 9.26 then
			self:pose(k.smite, p2 - 8.54, { blend = 0.05 })
		elseif p2 >= 9.26 then
			if not k.beside then
				k.beside = HuntClips.Beside(self.lx, self.lz, self:yawTo(self.lx, self.lz), true)
			end
			self:pose(k.beside, max(0, p2 - 9.2 - 0.75), {
				blend = 0.5,
				eye = true,
				tweak = function(data)
					local result = seg(p2, 9.26, 9.76)
					data.root[2] += sin(math.pi * result) * 3.2 * (1 - result * 0.4)
					data.root[5] += sin(math.pi * result) * 16
					if result < 0.94 then data.fL[6], data.fR[6] = 0, 0 end
				end,
			})
		end

		self:once("in", true, function()
			show:cue("skyRefuse", {})
			if fx then
				fx.tip.to = 1.4
				fx:grade(white:Lerp(entry, 0.12), 0.1, 0.18, -0.06, 4)
				local position = self:center()
				for i = 1, 2 do
					FxKit.Shock(fx.folder, newCFrame(self.egg.ground + Vector3.new(0, 0.4, 0)), {
						r0 = self.Rr,
						r = self.Rr + 9 + i * 5,
						dur = i * 0.2 + 0.5,
						c = pal[i],
						a = 0.8,
						b = 3,
					})
				end
				FxKit.Burst(fx.folder, newCFrame(position), {
					{ "flash", 1, { s = h * 0.2 } },
					{ "streak", 26, { s = 1.8, sp = 1.2 } },
				}, { c = entry })
				fx:flash(position, entry, 34, 4, 0.4)
			end
			tl:kick(1.4, 0.4, -s0.LookVector)
		end)
		if show.E then
			show.E.swell = if p2 < 1.14
				then 0.16 * h / 5 * math.exp(p2 * -6) + 0.03 * h / 5 * sin(p2 * 30) * seg(p2, 0.2, 1.14)
				else 0.1 * h / 5 * math.exp(-9 * (p2 - (self.hitT or -9)))
		end
		self:once("pup", p2 >= 0.2, function()
			show.puppet = nil
			local success, result = pcall(HuntCombo.prepare, show)
			self.pup = success and result or nil
			if self.pup then
				self:keep({
					Destroy = function()
						local pup = self.pup
						self.pup = nil
						if pup then
							pcall(TrainCombat.Kill, pup)
							pup:Destroy()
						end
						show.puppet = false
					end,
				})
			end
		end)
		self:once("lunge", p2 >= 0.86, function()
			show:cue("rushGo", { at = self:chest(), dir = -s0.LookVector })
			if fx then fx.bladeOn = true end
		end)

		self:once("up", p2 >= 1.14, function()
			show:cue("skyLaunch", {})
			show.auraOff = true
			local ground = self.egg.ground
			if fx then
				fx:ink(self:center(), 0.13, entry)
				fx:groundHit(ground, 2.8, entry, {
					ripple = true,
					hold = 6,
					stay = true,
					up = s0.UpVector,
					smoke = 0.7,
				})
				FxKit.Burst(
					fx.folder,
					CFrame.fromMatrix(ground + Vector3.new(0, 0.6, 0), s0.RightVector, s0.UpVector),
					{
						{ "hit", 1, { s = h * 0.24 } },
						{ "puff", 14, { s = 0.9, sp = 2.4, c = fx:dust(), spread = Vector2.new(86, 86) } },
						{ "rock", 20, { s = 1.2, sp = 1.6, c = fx:dust(), spread = Vector2.new(38, 38) } },
						{ "streak", 50, { s = 2.6, sp = 2, spread = Vector2.new(14, 14) } },
						{ "spark", 30, { s = 1.6, sp = 2, spread = Vector2.new(24, 24) } },
					},
					{ c = entry }
				)
				fx:slabs(ground, s0.UpVector, if fx.high then 16 else 8, self.Rr + 2, self.Rr + 11, 6, 1.8, 1.5)
				fx:flash(self:center(), entry, 50, 7, 0.6)
				fx:pop(0.2)
				FxKit.Cut(fx.folder, CFrame.fromMatrix(self:center(), -Vector3.yAxis, s0.RightVector), {
					r = h * 1.5,
					c = entry,
				})

				local h2 = self:keep(FxKit.Host(
					fx.folder,
					newCFrame(self:center()),
					(newVector3(self.Rr * 1.4, 1, self.Rr * 1.4))
				))
				self.tail = {
					h = h2,
					e = {
						FxKit.Emit(h2, "wispUp", { c = entry, s = 1.6, shape = "Box", rate = 60, sp = 0.2, life = 1.2 }),
						FxKit.Emit(h2, "streak", {
							c = entry2,
							s = 2,
							shape = "Box",
							rate = 120,
							sp = 0.6,
							spread = Vector2.new(10, 10),
							dir = Enum.NormalId.Bottom,
						}),
						FxKit.Emit(h2, "glint", { c = entry2, s = 1.6, shape = "Box", rate = 40, sp = 0.4 }),
					},
				}
				fx:grade(fromRGB(228, 218, 255), 0.18, 0.2, -0.02, 3)
				if fx.leak then
					fx.leak.p:Destroy()
					fx.leak = nil
				end
			end
			show:dark(0.5, 1)
			tl:kick(3.4, 0.9, Vector3.yAxis)
			tl:stop(0.15)
		end)
		self:once("open", p2 >= 1.4899999999999998, function() show:cue("galaxyOpen", {}) end)
		self:once("jump", p2 >= 1.64, function()
			show:cue("skyJump", {})
			local chest = self:chest()
			if fx then
				fx.bladeOn = false
				FxKit.Burst(fx.folder, newCFrame(chest - Vector3.new(0, 2, 0)), {
					{ "puff", 12, { s = 0.9, sp = 2, c = fx:dust() } },
					{ "streak", 26, { s = 2, sp = 2, spread = Vector2.new(8, 8) } },
				}, { c = entry2 })
				FxKit.Pillar(fx.folder, chest - Vector3.new(0, 3, 0), { c = entry2, w = 2, h = 150, dur = 0.4 })
				for i = 1, 5 do
					task.delay(i * 0.03, function()
						if not self.done then
							CombatFx.BodyGhost(
								show.ctx.actor.model,
								pal[(i - 1) % #pal + 1],
								0.4,
								0.75,
								nil,
								newCFrame(0, i * i * 0.5, 0)
							)
						end
					end)
				end
			end
			tl:kick(1.6, 0.4, Vector3.yAxis)
		end)
		self:once("gone", p2 >= 1.8399999999999999, function()
			show.ctx.actor:Hide()
			self:spear(newCFrame(0, -900, 0))
			if show.ctx.setShaft2 then show.ctx.setShaft2(newCFrame(0, -900, 0)) end
		end)

		local v3 = 230 * (1 - (1 - seg(p2, 1.17, 2.7899999999999996)) ^ 2.4)
		if show.E then
			show.E.lift = v3 + (if p2 > 2.8899999999999997 then sin(p2 * 1.7) * 0.5 else 0)
			self.spinV = (self.spinV or 0) * math.exp(p * -1.6)
			self.spinA = (self.spinA or 0)
				+ (self.spinV + (p2 > 1.14 and p2 < 2.8899999999999997 and 9 or p2 < 7.39 and 0.8 or 0.15)) * p
			self.jolt = (self.jolt or newVector3()) * math.exp(p * -7)
			local v4 = if p2 >= 7.39 then 0.02 * seg(p2, 7.39, 8.54) else 0
			show.E.tilt = if p2 < 1.14
				then CFrame.identity
				else CFrame.Angles(self.jolt.X + v4 * sin(p2 * 47), self.spinA, self.jolt.Z + v4 * sin(p2 * 53 + 1))
		end
		if p2 < 1.14 then
			tl.crackU = 0.6
		elseif p2 < 2.8899999999999997 then
			tl.crackU = 0.62
		elseif p2 < 9.2 then
			tl.crackU = 0.62 + 0.3 * ((self.hitN or 0) / (self.hits or 20)) + 0.06 * seg(p2, 7.39, 8.54)
		else
			tl.crackU = 1
		end
		if self.tail then
			self.tail.h.CFrame = newCFrame(self:center() - Vector3.yAxis * h * 0.4)
			if p2 > 2.6899999999999995 then
				for _, v4 in ipairs(self.tail.e) do
					v4.Enabled = false
				end
				self.tail = nil
			end
		end

		if p2 >= 1.3399999999999999 then
			self:_heaven(seg(p2, 1.3399999999999999, 2.3899999999999997))
		end
		self:once("there", p2 >= 2.4399999999999995, function()
			self.S = s1
			rv:HideEggs(60)
			self.lampE = self:lamp(46, entry)
			if fx then
				local keep = self:keep(FxKit.Host(
					fx.folder,
					newCFrame(s1.Position + Vector3.yAxis * h * 0.5),
					Vector3.new(80, 80, 80)
				))
				self.air = {
					FxKit.Emit(keep, "mote", { c = entry2, l = white, s = 2, shape = "Box", rate = 40, sp = 0.6 }),
					FxKit.Emit(keep, "glint", { c = entry, l = white, s = 1.5, shape = "Box", rate = 14 }),
				}
				self.air[1]:Emit(40)
				self.air[2]:Emit(8)
			end
		end)
		if self.lampE then
			self.lampE.p.CFrame = newCFrame(self:center() + newVector3(0, h * 0.4, 0))
			self.lampE.l.Brightness = if p2 < 9.2 then math.exp(-7 * (p2 - (self.hitT or p2))) * 3 + 1.6 else 0
		end
		self:once("storm", p2 >= 2.8899999999999997, function()
			show:cue("skyStorm", { sec = 4.4 })
			self:_storm(4.4)
		end)

		self:once("breath", p2 >= 7.39, function()
			self.stormOff = true
			if self.pup then
				pcall(TrainCombat.Kill, self.pup)
				self.pup.Parent = nil
			end
			show.ctx.actor:Show()
			show:cue("skyBreath", {})
			if fx then
				FxKit.Freeze(fx.folder, 0.25)
				fx:grade(fromRGB(206, 200, 255), -0.25, 0.24, -0.1, 5)
				fx:aura(1.8, 99, entry)
				fx.tip.to = 2.4
				local keep = self:keep(FxKit.Host(fx.folder, newCFrame(self:P(0, 3, k.z1)), Vector3.new(18, 9, 18)))
				self.sk = {
					FxKit.Emit(keep, "wisp", {
						c = entry,
						s = 0.45,
						shape = "Sphere",
						surface = true,
						inward = true,
						sp = 2.2,
						rate = 50,
					}),
					FxKit.Emit(keep, "streak", {
						c = entry2,
						s = 1.4,
						shape = "Sphere",
						surface = true,
						inward = true,
						sp = 0.5,
						life = 2,
						rate = 70,
					}),
				}
				for _, v in ipairs(self.sk) do
					v.TimeScale = 1
				end
				self.step = self:keep(FxKit.Flat(fx.folder, {
					cf = newCFrame(self:P(0, 0.05, k.z1)),
					tex = FxKit.T.mandala,
					c = entry,
					size = 1,
					a = 0,
					b = 2.4,
				}))
			end
			show:dark(0.3, 0.4)
		end)
		if self.step then
			self.step:Set({
				size = 13 * outc(seg(p2, 7.39, 7.739999999999999)),
				a = 0.9 * smooth(seg(p2, 7.39, 7.6899999999999995)) * (1 - seg(p2, 8.54, 8.739999999999998)),
				spin = p2 * 1.6,
			})
		end
		self:once("dive", p2 >= 8.54, function()
			if self.sk then
				for _, v in ipairs(self.sk) do
					v.Enabled = false
				end
			end
			if fx then
				FxKit.Freeze(fx.folder, 1)
				fx.bladeOn = true
				FxKit.Shock(fx.folder, newCFrame(self:P(0, 0.2, k.z1)), {
					r0 = 2,
					r = 15,
					dur = 0.4,
					c = entry,
					a = 0.9,
					b = 3,
				})
			end
			show:cue("rushGo", { at = self:chest(), dir = Vector3.yAxis })
			tl:kick(1.4, 0.35, Vector3.yAxis)
		end)

		self:once("nova", p2 >= 9.2, function()
			show:cue("skyNova", {})
			local at = self:center()
			show:cue("riteHit", { n = 2, at = at })
			self:breakEgg(2)
			if fx then
				fx.bladeOn = false
				fx.tip.to = 0
				fx:aura(0)
				fx:ink(at, 0.17, entry)
				FxKit.Cut(fx.folder, CFrame.fromMatrix(at, s1.LookVector, s1.RightVector), { r = 26, c = entry })
				FxKit.Cut(fx.folder, CFrame.fromMatrix(at, Vector3.yAxis, s1.RightVector), { r = 34, c = entry2 })
				FxKit.Burst(fx.folder, newCFrame(at), {
					{ "hit", 1, { s = h * 0.4 } },
					{ "streak", 80, { s = 3, sp = 2.2 } },
					{ "shard", 34, { s = 1.5, sp = 1.6, c = fx:shell(), g = 0.25 } },
					{ "glass", 30, { s = 1.3, sp = 1.6, g = 0.2 } },
					{ "spark", 50, { s = 1.8, sp = 2 } },
				}, { c = entry })
				for i = 1, min(4, #pal) do
					local unit = newVector3(random:NextNumber(-0.7, 0.7), 1, random:NextNumber(-0.7, 0.7)).Unit
					FxKit.Shock(fx.folder, CFrame.fromMatrix(at, unit:Cross(s1.LookVector).Unit, unit), {
						r0 = 2,
						r = i * 14 + 24,
						dur = i * 0.16 + 0.55,
						c = pal[i],
						a = 1,
						b = 3.4,
					})
				end
				fx:flash(at, entry, 60, 8, 0.8)
				fx:pop(0.26)

				local keep = self:keep(FxKit.Host(
					fx.folder,
					newCFrame(s1.Position + Vector3.yAxis * self.cH * 0.4),
					(newVector3(self.cW * 2 + 6, self.cH * 0.7, self.cW * 2 + 6))
				))
				self.neb = {}
				for i = 1, 3 do
					local result = FxKit.Emit(keep, "mist", {
						c = pal[(i - 1) % #pal + 1]:Lerp(black, 0.25),
						s = 2 + self.cH * 0.05,
						shape = "Box",
						rate = 9,
						sp = 0.5,
						life = 2.2,
					})
					result:Emit(math.floor(9 * FxKit.Q()))
					self.neb[i] = result
				end
			end
			tl:kick(4, 1.1, -Vector3.yAxis)
			tl:stop(0.22)
		end)
		self:once("quiet", p2 >= 9.559999999999999, function()
			rv:Stand(s1.Position, s1.LookVector)
			m.hide, m.shape, m.line = false, 1, 0.5
			show:cue("storySwing", {})
			show:cue("mystery", { v = 0.36, s = 0.88, oct = 1.12, cut = v - 9.2 - 0.45 })
			show:dark(0.4, 0.4)
			self:back(entry, max(self.cH * 0.6, 7), self.cW + 18)
			if fx then
				fx:grade(fromRGB(220, 212, 255), 0.05, 0.22, -0.05, 5)
				self.plat = {
					self:keep(FxKit.Flat(fx.folder, {
						cf = newCFrame(s1.Position),
						tex = FxKit.T.mandala,
						c = entry,
						size = 1,
						a = 0,
						b = 2,
					})),
					self:keep(FxKit.Flat(fx.folder, {
						cf = newCFrame(s1.Position - Vector3.new(0, 0.15, 0)),
						tex = FxKit.T.ring,
						c = entry2,
						size = 1,
						a = 0,
						b = 2.6,
					})),
				}
			end
		end)
		if self.plat then
			local outc2 = outc(seg(p2, 9.559999999999999, 10.299999999999999))
			local v4 = max(self.cW + 9, newVector3(self.lx, 0, self.lz).Magnitude + 4.5) * 2
			self.plat[1]:Set({ size = v4 * outc2, a = 0.55 * outc2, spin = p2 * 0.22 })
			self.plat[2]:Set({ size = v4 * 1.22 * outc2, a = 0.7 * outc2, spin = -p2 * 0.3 })
		end
		self:once("roll", p2 >= 9.799999999999999, function() self:odds(v - 9.2 - 0.6) end)
		self:once("out", v <= p2, function()
			rv:Special(1)
			show:cue("storyOut", { big = true, dragon = rv.roars, cosmic = true })
			self:boom()
			show:dark(0.82, 0.3)
			if self.neb then
				for _, emitter in ipairs(self.neb) do
					emitter.Rate = 0
					emitter.TimeScale = 2.6
				end
			end
			if fx then
				local position = s1.Position + Vector3.yAxis * self.cH * 0.5
				for i = 1, 3 do
					FxKit.Shock(fx.folder, newCFrame(s1.Position + Vector3.new(0, 0.3, 0) * i), {
						r0 = self.cW,
						r = self.cW + 16 + i * 10,
						dur = i * 0.2 + 0.6,
						c = pal[(i - 1) % #pal + 1],
						a = 0.9,
						b = 3,
					})
				end
				FxKit.Burst(fx.folder, newCFrame(position), {
					{ "hit", 1, { s = self.cH * 0.09, set = { ZOffset = -6 } } },
					{ "streak", 56, { s = 2.6, sp = 2 } },
					{ "spark", 40, { s = 1.8, sp = 2 } },
					{ "glint", 16, { s = 1.6, sp = 20 } },
				}, { c = entry })
				fx:pop(0.15)
				local visual = show.hatch.Mutation and show.hatch.Mutation.Visual
				local v = if visual == "Rainbow" or visual == "Golden" or visual == "Chrome" then 0.3 else 1
				fx:grade(white:Lerp(entry, 0.06), v * 0.14, v * 0.08 + 0.06, 0, 5)
			end
			tl:kick(3, 0.9, s1.LookVector)
			tl:stop(0.1)
		end)

		m.shape = 1 - smooth(seg(p2, v + 0.02, v + 0.4))
		if not m.hide then
			local outc2 = outc(seg(p2, 9.559999999999999, 10.25))
			m.s = (0.25 + 0.75 * outc2) * (sin(math.pi * seg(p2, v, v + 0.3)) * 0.06 + 1)
			m.cf = CFrame.lookAt(rv.ground, rv.ground + rv.mface) + Vector3.yAxis * (sin(p2 * 1.1) * 0.3 + 0.35)
			local smoothed = smooth(seg(p2, v, v + 0.4))
			m.key, m.fill, m.glow, m.embers = 1.2 * smoothed, 0.7 * smoothed, lerp(3, 1.1, seg(p2, v, v + 1)), 36
			if fx and fx.ecl and v <= p2 then
				fx.ecl.dark = 0.6 * smooth(seg(p2, v + 0.2, v + 1.1))
			end
		end
		self:once("fin", v2 <= p2, function()
			rv:Present(0, 0.95)
			self.ended = true
		end)

		local product = s0 * newVector3(8.6, 1.1, k.zh - 3.4)
		if p2 < 0.62 then
			self:glide("a", 0.45, self:P(0, 2, 0))
			local t = smooth(p2 / 0.72)
			return
				s0 * newVector3(lerp(6.4, 7.6, t), lerp(1.9, 1.4, t), z0 - lerp(6.4, 4.6, t)),
				s0 * newVector3(0, lerp(2.6, 3.2, t), z0 * lerp(0.7, 0.4, t)),
				lerp(48, 50, t),
				lerp(0, -3, t),
				16
		elseif p2 < 2.8899999999999997 then
			self:glide("b", 0.4)
			local alpha = smoother(seg(p2, 1.64, 2.8899999999999997))
			local v4 = 15 + h
			local angle = math.atan2(k.zh - 3.4, 8.6)
			local product2 = s1 * newVector3(cos(angle) * v4, h * 0.5 + 2.5, sin(angle) * v4)
			local center = self:center()
			local lerped = center:Lerp(
				s0 * newVector3(0, h * 0.6 + 1, 0),
				1 - seg(p2, 1.0899999999999999, 1.3399999999999999)
			)
			return
				product:Lerp(product2, alpha),
				lerped,
				lerp(56, 62, seg(p2, 1.14, 1.44)) + sin(math.pi * alpha) * 16,
				lerp(-3, 6, seg(p2, 1.14, 2.8899999999999997)),
				40
		elseif p2 < 7.39 then
			self:glide("c", 0.3)

			local v4 = p2 - 2.8899999999999997
			local v5 = v4 / 4.4
			local sum = lerp(15, 11, smooth(v5)) + h

			local angle = math.atan2(k.zh - 3.4, 8.6) - (v4 * 0.8 + v4 * 1.5 * v4 / 8.8)
			return
				s1 * newVector3(cos(angle) * sum, h * 0.5 + 2.5 + sin(v4 * 1.15) * 5.5, sin(angle) * sum),
				self:center(),
				lerp(56, 50, v5),
				sin(v4 * 1.6) * 8,
				60
		elseif p2 < 8.62 then
			self:glide("d", 0.5, self:center())
			local t = smooth(seg(p2, 7.39, 8.54))

			return
				self:P(lerp(6.8, 5.6, t), lerp(1.9, 1.2, t), k.z1 - lerp(9, 7.4, t)),
				self:P(0.3, lerp(3, 3.6, t), k.z1 * 0.55),
				lerp(50, 42, t) + 12 * seg(p2, 8.54, 8.62),
				lerp(4, -5, t),
				22
		elseif p2 < 9.6 then
			self:glide("e", 0.3, self:center())
			local result = seg(p2, 8.62, 9.2)
			return
				self:P(d + 10, h * 0.5 + 2.4, lerp(k.z1 * 0.9, -d * 0.8, result)),
				self:P(0, h * 0.9 + 1.2, lerp(k.z1 * 0.5, -2, smooth(result))),
				54 + 12 * seg(p2, 9.2, 9.26),
				lerp(-4, 4, result),
				30
		elseif p2 < v + 0.06 then
			self:glide("f", 1, s1.Position + Vector3.yAxis * self.cH * 0.4)
			local t = smooth(seg(p2, 9.6, v))
			local over, v4 = self:over(
				self:P(self.lx, 3.2, self.lz),
				lerp(9.6, 8.4, t),
				0,
				1.2,
				0.5,
				rv.ground + Vector3.yAxis * self.cH * 0.55
			)
			return over, v4, lerp(58, 52, t), lerp(-2, -4, t), 14
		end
		self:glide("g", 0.4, rv.ground)
		local portrait, v4 = self:portrait(self:faceSide(-0.45), -0.4, 1.1 + 0.25 * outc(seg(p2, v, v + 0.9)))
		return self:hero({ portrait, v4, 50, 5 }, v + 0.85, v2 - 0.15)
	end
end

HuntSky.ID = {
	skyLaunch = 83644589903988,
	skyOpenG = 113069409913058,
	skyOpenG2 = 85696632283305,
	skyStorm = 121496373261054,
	skyStorm2 = 70493474467028,
	skyBreath = 101373571281833,
	skyBreath2 = 82232879712743,
	skyNova = 75780327132437,
	skyNova2 = 105020290584440,
	smokeRise = 77725569480383,
	smokeRise2 = 93629358160319,
	skyBed = 126288814046969,
}

function HuntSky.Sound(self, state, _, _, _)
	for k, v in pairs(HuntSky.ID) do
		state[k] = v
	end
	local function own(object, key: string, p: number, p2: number?, p3): boolean
		if state[key] then
			object:play(key, p, p2, p3)
			return true
		end
		return false
	end
	local values = {}
	local function turn(key: string)
		values[key] = 1 - (values[key] or math.random(0, 1))
		return values[key]
	end
	function self:skyRefuse()
		self.quiet = false
		self:play("refuse2", 0.9)
		self:play("esCrack", 0.6, 0.8)
	end
	function self.skyLaunch(object)
		object:play("stomp", 1, 0.7)
		object:play("strike", 0.9, 0.72)
		if not own(object, "skyLaunch", 1) then
			object:play("smite", 0.8, 1.05)
			object:play("launch", 1, 0.8)
			object:play("rethrow", 0.9, 0.9)
		end
	end
	function self.galaxyOpen(object)
		if state.skyOpenG then
			object:play(turn("open") == 0 and "skyOpenG" or "skyOpenG2", 0.62)
			object:bed("sky", "skyBed", 0.34)
		else
			object:play("divineRise", 0.8, 0.9)
			object:play("reveal", 0.7, 0.8)
			object:hole(0.55, true)
		end
	end
	function self.skyJump(object)
		object:play("dive", 0.8, 0.95)
		object:play("ascend", 0.7)
	end
	function self.skyStorm(object, p)
		object:off("hole", 0.4)

		if state.skyStorm then
			local storm = turn("storm")
			object:play(storm == 0 and "skyStorm" or "skyStorm2", 0.72, 0.96)
			task.delay(p.sec * 0.52, function()
				if object.beds.sky then
					object:play(storm == 0 and "skyStorm2" or "skyStorm", 0.85, 1.12)
				end
			end)
		end
	end
	function self.skySlash(object, p)
		object:play("flip", 0.2 + 0.16 * p.u, 1.05 + 0.5 * p.u)
	end
	function self:skyBreath()
		self:hush(0.14)
		if state.skyBreath then
			self:play(turn("breath") == 0 and "skyBreath" or "skyBreath2", 1.15)
		else
			self:play("timeSlow", 0.7, 0.85)
			self.ch = self:play("charge", 0.6, 1.1)
		end
	end
	function self.skyNova(object)
		object:hush(0.03)
		if state.skyNova then
			if turn("nova") == 0 then
				object:play("skyNova", 1)
			else
				object:play("skyNova2", 1.25)
			end
			object:play("choirBoom", 0.4, 0.9)
		else
			object:play("giantBlade", 0.9, 1.1)
			object:play("choirBoom", 0.7, 0.9)
			object:play("fuseFinal", 0.7, 0.85)
		end
	end

	function self.storySwing(object)
		if state.smokeRise then
			if turn("smoke") == 0 then
				object:play("smokeRise", 1, 0.8)
			else
				object:play("smokeRise2", 1.05, 0.95)
			end
		else
			object:play("dive", 0.62, 0.72)
			object:play("emerge2", 0.75, 0.72)
			object:play("wind", 0.4, 0.8, { cut = 1.5 })
		end
	end

	state.mystery = 1846887865
	function self.mystery(object, options)
		local parent = object:play("mystery", options.v or 0.4, options.s or 0.8, {
			at = options.at or 0,
			cut = options.cut,
		})
		if not parent then return end
		local pitchShiftSoundEffect = Instance.new("PitchShiftSoundEffect")
		pitchShiftSoundEffect.Octave = options.oct or 1
		pitchShiftSoundEffect.Parent = parent
		local reverbSoundEffect = Instance.new("ReverbSoundEffect")
		reverbSoundEffect.DecayTime = 2.6
		reverbSoundEffect.WetLevel = -7
		reverbSoundEffect.DryLevel = 0
		reverbSoundEffect.Parent = parent
	end
	state.dvGather, state.dvHymn = 9042217497, 1848113588
	function self.divineGather(object)
		object:play("dvGather", 0.95, 1, { at = 0.08 })
	end
	function self.divineRaise(object, p)
		object:play("dvHymn", 1.5, 1, { at = 7.5, cut = 6.5 })
		object:play("choirDivine", 0.8)
		object:play("strike", 1, 0.62)
		object:play("gate", 1, 0.7)
		object:play("esImpact", 0.9, 0.8)
		if p.dragon then
			object:play("roar", 1, 0.92)
		else
			object:play("emerge", 1, 0.85)
		end
	end
end
return HuntSky