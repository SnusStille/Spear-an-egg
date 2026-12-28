local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local DivineFx = require(script.Parent:WaitForChild("DivineFx"))
local parent = script.Parent.Parent
local RewardCard = require(parent:WaitForChild("RewardCard"))
local RarityReveal = require(parent:WaitForChild("RarityReveal"))

local DivineShots = {}

local smooth, seg, lerp = DivineFx.smooth, DivineFx.seg, DivineFx.lerp

local function flat(vector: Vector3)
	local vector3 = Vector3.new(vector.X, 0, vector.Z)
	return if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, -1)
end

function DivineShots:build()
	local ctx = self.ctx
	local cfg, g, fwd, right = ctx.cfg, ctx.G, ctx.fwd, ctx.right
	local faceIn, sideR, gy = self.faceIn, self.sideR, self.gy
	local eggGround = self.eggGround
	local vector3 = Vector3.new(eggGround.X, gy, eggGround.Z)
	local actor = ctx.actor
	local h = if self.egg then self.egg.h else 22
	local w = if self.egg then self.egg.w else 18
	local vector = self.eggRest - Vector3.new(0, 0.9, 0)
	local lerped = self.H0.Position:Lerp(g, 0.35)
	local beats = cfg.Beats
	local function around(vector3: Vector3, p: number, p2: number, p3: number)
		return vector3 + CFrame.fromAxisAngle(Vector3.yAxis, p) * -fwd * p2 + Vector3.yAxis * p3
	end
	local function u(p, p2, p3)
		return smooth(seg(p, p2, p3))
	end
	local function chest()
		if actor and actor.cf and actor.cf.UpperTorso and not actor.hidden then
			return actor.cf.UpperTorso.Position
		end
		return Vector3.new(self.Pp.X, gy + 3.2, self.Pp.Z)
	end
	local function head()
		if actor and actor.cf and actor.cf.Head and not actor.hidden then
			return actor.cf.Head.Position
		end
		return chest() + Vector3.new(0, 1.5, 0)
	end
	local function eggC()
		return self.eggCenter or self.eggRest
	end
	local cframe = CFrame.fromAxisAngle(Vector3.yAxis, -0.38) * fwd

	self.shotList = {
		{
			at = 0,
			blend = 0.5,
			fn = function(p)
				local result = u(p, 0, cfg.JumpStart + 0.35)
				local lerped2 = lerped:Lerp(lerped + right * 2.5, result * 0.6)
				return
					around(lerped2, lerp(-0.45, -0.05, result), lerp(7.4, 6.2, result), lerp(2.4, 1.8, result)),
					lerped2,
					62
			end,
		},
		{
			at = cfg.JumpStart + 0.1,
			blend = 0.45,
			fn = function(p): (Vector3, Vector3, number)
				local result = u(p, cfg.JumpStart, cfg.GlanceLeft)
				local lerped2 = Vector3.new(self.Pl.X, gy + 2.5, self.Pl.Z):Lerp(chest(), 0.45):Lerp(lerped, 0.25)
				local lerped3 = lerp(-0.5, -0.36, result)
				local lerped4 = lerp(13.5, 10.8, result)
				local vector = lerped2 + CFrame.fromAxisAngle(Vector3.yAxis, lerped3) * -fwd * lerped4 + Vector3.zero

				return Vector3.new(vector.X, gy + lerp(1.5, 2.3, result), vector.Z), lerped2, 60
			end,
		},
		{
			at = cfg.GlanceLeft,
			cut = true,
			fn = function(p)
				local result = u(p, cfg.GlanceLeft, cfg.Distort)
				local vector = head()
				local result2 = u(p, cfg.LookUp, cfg.LookUp + 0.6)
				return
					around(vector, lerp(-1.3, -1.12, result), lerp(6.4, 5.4, result), lerp(0.7, 3, result2)),
					vector - Vector3.new(0, 0.25, 0),
					44
			end,
		},
		{
			at = cfg.Distort + 0.05,
			blend = 1,
			fn = function(_)
				local head2 = head()
				local difference = head2 - faceIn * 3.1 + sideR * 1.15 - Vector3.new(0, 1.3, 0)
				local unit = ((self.skyTop - difference).Unit * 0.8 + faceIn * 0.4).Unit
				return difference, difference + unit * 30, 64
			end,
		},
		{
			at = cfg.SkyOpen,
			cut = true,
			fn = function(p)
				local result = u(p, cfg.SkyOpen, cfg.Realize)
				local result2 = u(p, cfg.EggReveal - 0.6, cfg.Realize)
				local sum = vector3 - fwd * lerp(72, 60, result) + right * lerp(9, 6, result) + Vector3.new(0, 2.4, 0)
				local sum2 = vector3 + Vector3.yAxis * lerp(46, cfg.SkyHeight * 0.86, result2 * 0.9 + result * 0.1)
				return sum, sum2, lerp(68, 50, result2)
			end,
		},
		{
			at = cfg.Realize,
			cut = true,
			fn = function(_)
				return eggC() + Vector3.yAxis * h * 0.9 - fwd * 13 + right * 5, vector3 + Vector3.new(0, 2, 0), 70
			end,
		},
		{
			at = cfg.Realize + 0.72,
			cut = true,
			fn = function(p)
				local result = u(p, cfg.Realize + 0.72, cfg.Impact)
				local direction = (faceIn * 0.75 - fwd * 0.66).Unit
				local sum = vector3 + direction * lerp(11.5, 12.5, result) + Vector3.new(0, 0.9, 0)
				return sum, chest() + Vector3.yAxis * lerp(5.5, 4.5, result), lerp(70, 80, result)
			end,
		},
		{
			at = cfg.Impact,
			blend = 1.15,
			ease = "out",
			fn = function(p)
				local result = u(p, cfg.Impact, cfg.Peek)
				return
					around(vector, lerp(-0.5, -0.38, result), lerp(46, 35, result), lerp(-6, -5, result)),
					vector + Vector3.yAxis,
					62
			end,
		},
		{
			at = cfg.Peek,
			blend = 1.3,
			fn = function(p)
				local result = u(p, cfg.Peek, beats[1] - 0.25)
				local result2 = u(p, beats[1], beats[1] + 0.3)
				local result3 = u(p, beats[2], beats[2] + 0.5)
				local lerped = vector:Lerp(vector3 + Vector3.new(0, 1.2, 0) + cframe * 6, 0.72 * result * (1 - result3))
				return
					around(
						vector3,
						lerp(-0.38, -1.85, result),
						lerp(33, 25, result) + 1.4 * result2 + 3 * result3,
						lerp(5, 2.8, result) + 0.6 * result3
					),
					lerped,
					58
			end,
		},
		{
			at = beats[3] - 0.7,
			blend = 0.9,
			fn = function(p)
				local result = u(p, beats[3] - 0.7, beats[4])
				local lerped = lerp(-1.85, -1.55, result)
				local lerped2 = lerp(27, 24, result)
				return
					vector + CFrame.fromAxisAngle(Vector3.yAxis, lerped) * -fwd * lerped2 + -Vector3.new(0, 4, 0),
					vector + Vector3.yAxis,
					58
			end,
		},
		{
			at = beats[4] - 0.2,
			cut = true,
			fn = function(p)
				local result = u(p, beats[4] - 0.2, beats[5])
				local cframe = CFrame.fromAxisAngle(Vector3.yAxis, lerp(-1.4, -1.28, result)) * -fwd
				return
					vector + cframe * (w / 2 + lerp(9.5, 8, result)) + Vector3.new(0, 1.5, 0),
					vector + Vector3.new(0, 2, 0),
					56
			end,
		},
		{
			at = beats[5] - 0.15,
			cut = true,
			fn = function(x)
				local result = u(math.min(x, cfg.Silence), beats[5] - 0.15, cfg.Silence)
				return
					around(vector, lerp(-1.22, -1, result), lerp(38, 31, result), lerp(-3, -4, result)),
					vector + Vector3.new(0, 3, 0),
					60
			end,
		},
		{
			at = cfg.Hatch,
			cut = true,
			fn = function(p)
				local result = u(p, cfg.Hatch, cfg.Sovereign)
				local sum = vector3
					+ CFrame.fromAxisAngle(Vector3.yAxis, lerp(-0.95, -0.7, result)) * -fwd * lerp(19, 23, result)
					+ Vector3.yAxis * lerp(1.6, 15, result)
				local vector = self.creature:BodyPoint(lerp(30, 12, result))
				local y = gy + 4 + 6 * result
				if y > vector.Y then vector = Vector3.new(vector.X, y, vector.Z) end
				return sum, vector, lerp(72, 62, result)
			end,
		},
		{
			at = cfg.Sovereign,
			blend = 1.1,
			fn = function(p)
				local revealCam = self.cre.RevealCam
				local position = self.creature:HeadCF().Position
				local result = u(p, cfg.Sovereign, cfg.RiderOn)
				local result2 = u(p, cfg.Sovereign + 0.7, cfg.Chosen)
				return
					self:_rel(
						position,
						0.3,
						lerp(revealCam.FrontDist, revealCam.PushDist, result2),
						-revealCam.FrontDrop * lerp(0.5, 1, result)
					),
					position + Vector3.new(0, 0.8, 0),
					lerp(60, 52, result2)
			end,
		},
		{
			at = cfg.Chosen,
			blend = 0.5,
			fn = function(p)
				local revealCam = self.cre.RevealCam
				local creature = self.creature
				local headCF = creature:HeadCF()
				local position = headCF.Position
				local position2 = creature:SeatCF().Position + Vector3.new(0, 2.6, 0)
				local alpha = u(p, cfg.Chosen, cfg.SpearRaise)
				local remaining = 1 - (1 - seg(p, cfg.Drop, cfg.Drop + 0.6)) ^ 3
				local lerpedPosition = position:Lerp(position2, alpha)
				local lerped = lerp(revealCam.PushDist, revealCam.OrbitDist, alpha)
				local lerped2 = lerp(0.3, self:_seatYaw(revealCam.OrbitYaw, revealCam), alpha)
				local lerped3 = lerp(-revealCam.FrontDrop, revealCam.OrbitRise, alpha)
				local currentLerpedPosition = lerpedPosition
				local lerped4 = 56

				local actor = ctx.actor
				local alpha2 = u(p, cfg.SpearRaise - 0.3, cfg.Drop)
				if alpha2 > 0 and self.riderShown and actor and actor.cf and actor.cf.Head then
					local headPosition = actor.cf.Head.Position
					local v
					if actor.cf.LowerTorso then
						v = actor.cf.LowerTorso.Position
					else
						v = headPosition - Vector3.new(0, 2, 0)
					end
					local spearTip = self.spearTip or headPosition + Vector3.new(0, 4, 0)
					local lerped5 = headPosition:Lerp(spearTip, 0.3):Lerp(v, 0.15)
					local maxDistance = math.max((spearTip - v).Magnitude, (headPosition - v).Magnitude)
					local product = math.max(revealCam.RiderDist or 11, maxDistance * 1.6)
						* lerp(1, revealCam.RiderPull or 1.15, remaining)
					lerpedPosition = lerpedPosition:Lerp(lerped5, alpha2)
					lerped = lerp(lerped, product, alpha2)
					lerped2 = lerp(lerped2, self:_seatYaw(revealCam.RiderYaw or revealCam.OrbitYaw, revealCam), alpha2)
					lerped3 = lerp(lerped3, revealCam.RiderRise or 1.2, alpha2)
					currentLerpedPosition = lerpedPosition
					lerped4 = lerp(56, revealCam.RiderFov or 50, alpha2)
				end
				local rel = self:_rel(lerpedPosition, lerped2, lerped, lerped3)
				local v = if self.punchT then math.exp(-(p - self.punchT) * 4) * 9 else 0
				self.lastOrbit = flat(rel - lerpedPosition)
				return rel, currentLerpedPosition, lerped4 + v
			end,
		},
		{ at = cfg.HeroStart, blend = 1.4, fn = function(_) return self:_heroFit() end },
	}

	local beast = self.cre.Beast
	if beast then
		local creature = self.creature
		local function bone(bone2: string)
			return if creature.BonePoint then creature:BonePoint(bone2) else nil
		end
		local frontBones = beast.FrontBones or { "paw_L", "paw_R" }
		local function pawMid(): Vector3
			local bone2 = bone(frontBones[1])
			local bone3 = bone(frontBones[2])
			local vector = if bone2 and bone3 then bone2:Lerp(bone3, 0.5) else creature:SeatCF().Position
			return Vector3.new(vector.X, gy, vector.Z)
		end
		local shots = beast.Shots or {}
		local sum = cfg.Hatch + (beast.Roar or 2.93)
		local at = cfg.Hatch + (shots.FaceFrom or 2)
		local shotList = {}
		for _, shot in ipairs(self.shotList) do
			if shot.at ~= cfg.Hatch and shot.at ~= cfg.Sovereign then
				table.insert(shotList, shot)
			end
		end
		table.insert(shotList, {
			at = cfg.Hatch,
			cut = true,
			fn = function(p)
				local result = u(p, cfg.Hatch, at)
				local result2 = u(p, cfg.Hatch + 0.9, at)
				local vector = pawMid()

				local v = bone(shots.BodyBone or "chest") or vector + Vector3.new(0, 16, 0)
				local lerped = (vector + Vector3.new(0, 3.5, 0)):Lerp(v, 0.8 * result2)
				return
					self:_rel(
						vector,
						lerp(shots.PawYaw or 0.62, (shots.PawYaw or 0.62) - 0.07, result),
						lerp(shots.PawDist or 34, (shots.PawDist or 34) - 3, result),
						lerp(2.2, 5, result)
					),
					lerped,
					lerp(62, 58, result)
			end,
		})
		table.insert(shotList, {
			at = at,
			blend = 0.9,
			fn = function(p)
				local alpha = u(p, at, sum - 0.15)
				local result = u(p, sum, sum + 1.4)
				local sum2 = pawMid() + Vector3.new(0, 2.5, 0)
				local position = creature:HeadCF().Position
				local lerped = sum2:Lerp(position, alpha)
				local faceDist = shots.FaceDist or 22
				return
					self:_rel(
						lerped,
						lerp(0.5, shots.FaceYaw or 0.42, alpha),
						lerp(shots.PawNear or 24, faceDist, alpha) - 3 * result,
						lerp(0.6, shots.FaceRise or -1, alpha)
					),
					lerped,
					lerp(60, 52, alpha)
			end,
		})
		table.sort(shotList, function(a, b) return a.at < b.at end)
		self.shotList = shotList
	end
end

function DivineShots:_rel(vector3: Vector3, p: number, p2: number, p3: number)
	local heading = self.heading or -self.ctx.fwd
	return vector3 + CFrame.fromAxisAngle(Vector3.yAxis, p * (self.revealSign or 1)) * heading * p2 + Vector3.yAxis * p3
end

function DivineShots:_seatYaw(yaw: number, revealCam)
	local heading, seatHeading = self.heading, self.seatHeading
	if not revealCam or revealCam.HeadingFrom ~= "Seat" or not heading or not seatHeading then
		return yaw
	end
	return yaw + math.atan2(heading:Cross(seatHeading).Y, heading:Dot(seatHeading)) * (self.revealSign or 1)
end

function DivineShots:track(p: number)
	local creature = self.creature
	if not creature or not self.hatchT then return end
	local heading = flat(creature:BodyPoint(1) - creature:BodyPoint(9))
	local seatHeading = flat(creature:SeatCF().LookVector)
	if self.heading then
		self.heading = flat(self.heading:Lerp(heading, 1 - math.exp(-p * 3)))
		self.seatHeading = flat((self.seatHeading or seatHeading):Lerp(seatHeading, 1 - math.exp(-p * 3)))
	else
		self.heading = heading
		self.seatHeading = seatHeading
	end

	if not self.revealSign then
		local revealCam = self.cre.RevealCam
		local v = -self.ctx.fwd
		local dot = (CFrame.fromAxisAngle(Vector3.yAxis, revealCam.OrbitYaw) * heading):Dot(v)
		local dot2 = (CFrame.fromAxisAngle(Vector3.yAxis, -revealCam.OrbitYaw) * heading):Dot(v)
		self.revealSign = if dot >= dot2 then 1 else -1
	end
end

function DivineShots:_heroFit()
	local ctx, creature = self.ctx, self.creature
	local hero = self.cre.Hero or {}

	local localPlayer = game:GetService("Players").LocalPlayer
	local claimPrompt = localPlayer
		and localPlayer:FindFirstChildOfClass("PlayerGui")
		and localPlayer:FindFirstChildOfClass("PlayerGui"):FindFirstChild("ClaimPrompt")
	local continueButton = claimPrompt and claimPrompt:FindFirstChild("ContinueButton")
	local visible = claimPrompt ~= nil
		and claimPrompt:IsA("ScreenGui")
		and claimPrompt.Enabled
		and continueButton ~= nil
		and continueButton:IsA("GuiObject")
		and continueButton.Visible

	local now = os.clock()
	local elapsed = math.clamp(now - (self.cardClock or now), 0, 0.1)
	self.cardClock = now
	self.cardK = math.clamp((self.cardK or 0) + (if visible then elapsed / 0.9 else -elapsed / 0.5), 0, 1)
	local product = self.cardK * self.cardK * (3 - 2 * self.cardK)
	local focus = hero.Focus or 1
	local clone = table.clone(creature:HeroPoints(focus + (1 - focus) * product))
	local actor = ctx.actor
	if self.riderShown and actor and actor.cf and actor.cf.Head then
		table.insert(clone, actor.cf.Head.Position + Vector3.yAxis)
		if self.spearTip then table.insert(clone, self.spearTip) end
	end
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local v = RewardCard.Band(viewportSize)
	if product > 0 and RewardCard.LiveBand then
		local success, result = pcall(RewardCard.LiveBand, v)
		if success and type(result) == "table" then
			v = { v[1] + (result[1] - v[1]) * product, v[2] + (result[2] - v[2]) * product }
		end
	end
	local fov = hero.Fov or 54
	local v2 = math.tan(math.rad(fov) / 2)
	local ratio = v2 * viewportSize.X / math.max(viewportSize.Y, 1)
	if not self.heroDir then
		local heading = self.heading or -ctx.fwd
		self.heroDir = flat(
			CFrame.fromAxisAngle(
				Vector3.yAxis,
				self:_seatYaw(hero.Yaw or 1.75, self.cre.RevealCam) * (self.revealSign or 1)
			)
				* heading
		)
	end
	local cframe = CFrame.fromAxisAngle(Vector3.yAxis, math.sin((self.heroClock or 0) * 0.5) * 0.05) * self.heroDir
	local remaining, remaining2 = 1 - 2 * (v[1] + 0.02), 1 - 2 * (v[2] - 0.02)
	local midpoint, v3 = (remaining + remaining2) / 2, (remaining - remaining2) / 2

	local sum = (hero.Margin or 0.88) + ((hero.CardMargin or hero.Margin or 0.88) - (hero.Margin or 0.88)) * product

	local function fit(angle: number)
		local unit = (cframe * math.cos(angle) + Vector3.yAxis * math.sin(angle)).Unit
		local vector = -unit
		local unit2 = vector:Cross(Vector3.yAxis).Unit
		local unit3 = unit2:Cross(vector).Unit
		local minDot = math.huge
		local maxDot = -math.huge
		local minDot2 = math.huge
		local maxDot2 = -math.huge
		local maxDot3 = -math.huge
		local sum2 = 0
		for _, vector_2 in ipairs(clone) do
			local dot = vector_2:Dot(unit2)
			local vectorDot = vector_2:Dot(unit3)
			local dot2 = vector_2:Dot(unit)
			minDot = math.min(minDot, dot)
			maxDot = math.max(maxDot, dot)
			minDot2 = math.min(minDot2, vectorDot)
			maxDot2 = math.max(maxDot2, vectorDot)
			maxDot3 = math.max(maxDot3, dot2)
			sum2 += dot2
		end
		local midpoint2 = (minDot + maxDot) / 2
		local midpoint3 = (minDot2 + maxDot2) / 2
		local ratio2 = sum2 / math.max(#clone, 1)
		local max = math.max((maxDot2 - minDot2) / 2 / (v2 * v3 * sum), (maxDot - minDot) / 2 / (ratio * 0.86 * sum))
		local clamped = math.clamp(
			max + (maxDot3 - ratio2),
			hero.MinDist or 30,
			(hero.MaxDist or 78) * (1 + 3 * product)
		)
		return
			unit2 * midpoint2 + unit3 * (midpoint3 - midpoint * clamped * v2) + unit * (ratio2 + clamped),
			vector,
			unit3,
			clamped,
			unit2 * midpoint2 + unit3 * midpoint3 + unit * ratio2
	end
	local pitch = hero.Pitch or 0.08
	local v4, v5, _, _, origin = fit(pitch)
	if not self.viewParams then
		local filterDescendantsInstances = { ctx.folder }
		for _, childName in ipairs({ "Effects", "Projectiles" }) do
			local child = Workspace:FindFirstChild(childName)
			if child then table.insert(filterDescendantsInstances, child) end
		end
		for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
			if player.Character then table.insert(filterDescendantsInstances, player.Character) end
		end
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances
		self.viewParams = raycastParams
	end

	if not self.heroPitch then
		self.heroPitch = pitch
		for _, v6 in ipairs({ 0, 0.12, 0.24, 0.36 }) do
			local origin2, vector, unit, clamped = fit(pitch + v6)
			local direction = (vector - unit * v2 * 0.85).Unit
			local raycastResult = Workspace:Raycast(origin2, direction * clamped * 0.75, self.viewParams)
			local raycastResult2 = Workspace:Raycast(origin2, -Vector3.new(0, 3, 0), self.viewParams)
			self.heroPitch = pitch + v6
			if not raycastResult and not raycastResult2 then
				break
			end
		end
	end

	if self.heroPitch ~= pitch then
		local v6, vector, _, _, v7 = fit(self.heroPitch)
		v4 = v6
		v5 = vector
		origin = v7
	end
	local raycastResult = Workspace:Raycast(origin, v4 - origin, self.viewParams)
	if raycastResult then
		local clamped = math.max((raycastResult.Position - origin).Magnitude - 2.5, 12)
		v4 = origin + (v4 - origin).Unit * clamped
	end
	return v4, v4 + v5 * 20, fov
end

function DivineShots:shot(p: number)
	local shotList = self.shotList
	local cutDone = 1
	for i, shot in ipairs(shotList) do
		if shot.at <= p then cutDone = i end
	end
	local shot = shotList[cutDone]
	local v, v2, v3 = shot.fn(p)
	local flag = false
	if shot.cut then
		if self.cutDone ~= cutDone then
			self.cutDone = cutDone
			flag = true
		end
	elseif shot.blend then
		local value = (p - shot.at) / shot.blend
		if value < 1 then
			local alpha = if shot.ease == "out" then 1 - (1 - math.clamp(value, 0, 1)) ^ 3 else smooth(value)
			local v4, v5, v6

			if cutDone > 1 then
				v4, v5, v6 = shotList[cutDone - 1].fn(p)
			else
				v4 = self.entryPos
				v5 = self.entryLook
				v6 = self.entryFov
			end
			if v4 then
				v = v4:Lerp(v, alpha)
				v2 = v5:Lerp(v2, alpha)
				v3 = lerp(v6, v3, alpha)
			end
		end
	end
	return v, v2, v3, flag
end

function DivineShots:showCard()
	if self.card or self.cardTried then return end
	self.cardTried = true
	local ctx = self.ctx
	local success, result = pcall(RewardCard.Atmosphere, {
		gui = ctx.gui, folder = ctx.folder, model = self.creature and self.creature.model,
		rarity = ctx.hatch and ctx.hatch.Rarity, dof = false,
	})
	if success and result then self.atmo = result end
	local success2, result2 = pcall(RewardCard.New, ctx.gui, ctx.hatch, {
		uiScale = ctx.uiScale or 1,
		oddsDelay = 0.45,
		atmo = self.atmo,
	})
	if not success2 or not result2 then
		warn("[HatchCine.Divine] reward card failed:", result2)
		return
	end
	self.card = result2
	pcall(function()
		local uiScale = ctx.uiScale or 1
		local divineHalo = Instance.new("Frame")
		divineHalo.Name = "DivineHalo"
		divineHalo.AnchorPoint = Vector2.new(0.5, 0.5)
		divineHalo.Position = UDim2.fromScale(0.5, RewardCard.TITLE_Y)
		divineHalo.Size = UDim2.fromOffset(0, 0)
		divineHalo.BackgroundTransparency = 1
		divineHalo.ZIndex = 2
		for i = 1, 9 do
			local frame = Instance.new("Frame")
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			frame.Position = UDim2.fromScale(0.5, 0.5)
			frame.Size = UDim2.fromOffset((i % 2 == 0 and 300 or 420) * uiScale, 3 * uiScale)
			frame.Rotation = i * 20
			frame.BorderSizePixel = 0
			frame.BackgroundColor3 = Color3.fromRGB(255, 226, 130)
			frame.BackgroundTransparency = 1
			local uiGradient = Instance.new("UIGradient")
			uiGradient.Transparency = DivineFx.nseq({ 0, 1, 0.5, 0.25, 1, 1 })
			uiGradient.Parent = frame
			frame.Parent = divineHalo
			DivineFx.tween(frame, 0.7, { BackgroundTransparency = 0.4 })
		end
		divineHalo.Parent = ctx.gui
		self.halo = divineHalo
		local rarityTitle = result2.root:FindFirstChild("RarityTitle", true)
		local titleLabel
		local textSize = 0
		for _, label in ipairs(rarityTitle and rarityTitle:GetDescendants() or {}) do
			if label:IsA("TextLabel") and textSize < label.TextSize then
				titleLabel = label
				textSize = label.TextSize
			end
		end
		self.titleLabel = titleLabel

		if self.creature and self.creature.isStandIn and RunService:IsStudio() then
			local standInNote = Instance.new("TextLabel")
			standInNote.Name = "StandInNote"
			standInNote.BackgroundTransparency = 1
			standInNote.AnchorPoint = Vector2.new(0, 0)
			standInNote.Position = UDim2.new(0, 12, 0.13, 0)
			standInNote.Size = UDim2.fromOffset(360, 18)
			standInNote.Font = Enum.Font.GothamBold
			standInNote.TextSize = 13
			standInNote.TextXAlignment = Enum.TextXAlignment.Left
			standInNote.TextColor3 = Color3.fromRGB(255, 120, 120)
			standInNote.TextStrokeTransparency = 0.4
			standInNote.Text = "DEV: TEMPORARY STAND-IN CREATURE (not the real model)"
			standInNote.Parent = ctx.gui
		end
	end)
end

function DivineShots:heroUI(_: number, p: number)
	self.heroClock = (self.heroClock or 0) + p
	if self.heroClock >= 0.1 then self:showCard() end
	if self.atmo then pcall(self.atmo.Step, Workspace.CurrentCamera) end
	if self.halo then self.halo.Rotation += p * 9 end
	if self.titleLabel and self.heroClock >= (self.nextSweep or 1.2) then
		self.nextSweep = self.heroClock + 1.9
		pcall(RarityReveal.Sweep, self.titleLabel, Color3.fromRGB(255, 250, 220), 0.55)
	end

	local card = self.card
	if card and not self.finalChime and (card.odds and card.odds.done or not card.odds and card.shown) then
		self.finalChime = true
		self:_sfx("dvFinal")

		if not self.finalDucked and self.loop and self.loop.music then
			self.finalDucked = true
			self.ctx.sfx:Ramp(self.loop.music, self.Bank.dvHymn.hero, 0.8)
		end
	end
end

return DivineShots