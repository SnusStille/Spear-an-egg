local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local SkyCycle = {}

local function rgb(red: number, green: number, blue: number): Color3
	return Color3.fromRGB(red, green, blue)
end

local list = {
	{ d = 0, clock = 9.4, bright = 2.9, exposure = -0.12 },
	{ d = 75, clock = 11.1, bright = 2.7, exposure = -0.15 },
	{
		d = 250,
		clock = 10.6,
		bright = 2.6,
		exposure = -0.1,
		amb = rgb(84, 100, 96),
		out = rgb(112, 134, 126),
		tint = rgb(244, 255, 240),
		atm = rgb(188, 222, 200),
		decay = rgb(120, 180, 150),
	},
	{
		d = 475,
		clock = 12.6,
		bright = 3.2,
		exposure = -0.12,
		amb = rgb(120, 104, 88),
		out = rgb(160, 144, 120),
		tint = rgb(255, 244, 222),
		atm = rgb(255, 226, 170),
		decay = rgb(255, 196, 130),
	},
	{
		d = 762,
		clock = 17.2,
		bright = 1.9,
		exposure = 0.02,
		amb = rgb(108, 76, 76),
		out = rgb(140, 98, 90),
		tint = rgb(255, 216, 198),
		atm = rgb(255, 150, 110),
		decay = rgb(220, 90, 50),
	},
	{
		d = 1125,
		clock = 16.6,
		bright = 2.6,
		exposure = -0.05,
		amb = rgb(128, 104, 84),
		out = rgb(176, 140, 108),
		tint = rgb(255, 232, 200),
		atm = rgb(255, 206, 150),
		decay = rgb(255, 170, 100),
	},
	{
		d = 1562,
		clock = 14.4,
		bright = 2.4,
		exposure = -0.05,
		amb = rgb(76, 104, 88),
		out = rgb(104, 140, 116),
		tint = rgb(248, 255, 244),
		atm = rgb(190, 226, 180),
		decay = rgb(90, 170, 110),
	},
	{
		d = 2075,
		clock = 12.2,
		bright = 3,
		exposure = -0.12,
		amb = rgb(96, 120, 134),
		out = rgb(132, 164, 184),
		tint = rgb(240, 252, 255),
		atm = rgb(170, 236, 255),
		decay = rgb(90, 190, 235),
	},
	{
		d = 2650,
		clock = 9.2,
		bright = 2.6,
		exposure = -0.2,
		amb = rgb(112, 124, 150),
		out = rgb(150, 166, 196),
		tint = rgb(232, 244, 255),
		atm = rgb(226, 240, 255),
		decay = rgb(170, 200, 240),
	},
	{
		d = 3275,
		clock = 7.3,
		bright = 2.1,
		exposure = -0.02,
		amb = rgb(104, 104, 84),
		out = rgb(140, 140, 108),
		tint = rgb(255, 246, 220),
		atm = rgb(214, 216, 160),
		decay = rgb(190, 170, 100),
	},
	{
		d = 3962,
		clock = 3.4,
		bright = 1.2,
		exposure = 0.28,
		amb = rgb(56, 80, 138),
		out = rgb(78, 110, 180),
		tint = rgb(204, 226, 255),
		atm = rgb(64, 124, 222),
		decay = rgb(30, 60, 140),
	},
	{
		d = 4712,
		clock = 6.5,
		bright = 2,
		exposure = 0,
		amb = rgb(84, 116, 104),
		out = rgb(114, 156, 138),
		tint = rgb(232, 255, 244),
		atm = rgb(150, 236, 190),
		decay = rgb(80, 170, 130),
	},
	{
		d = 5512,
		clock = 17.8,
		bright = 2.5,
		exposure = -0.05,
		amb = rgb(132, 104, 124),
		out = rgb(184, 140, 166),
		tint = rgb(255, 232, 244),
		atm = rgb(255, 192, 230),
		decay = rgb(240, 130, 180),
	},
	{
		d = 6362,
		clock = 22.2,
		bright = 1,
		exposure = 0.3,
		amb = rgb(80, 60, 124),
		out = rgb(104, 80, 164),
		tint = rgb(226, 206, 255),
		atm = rgb(144, 84, 204),
		decay = rgb(60, 30, 100),
	},
	{
		d = 7262,
		clock = 19.3,
		bright = 1.5,
		exposure = 0.12,
		amb = rgb(104, 112, 68),
		out = rgb(138, 148, 86),
		tint = rgb(240, 255, 204),
		atm = rgb(182, 202, 92),
		decay = rgb(110, 120, 40),
	},
	{
		d = 8050,
		clock = 30.2,
		bright = 2.6,
		exposure = -0.05,
		amb = rgb(124, 112, 152),
		out = rgb(168, 152, 204),
		tint = rgb(250, 240, 255),
		atm = rgb(232, 212, 255),
		decay = rgb(200, 170, 255),
	},
	{
		d = 8375,
		clock = 30.2,
		bright = 2.6,
		exposure = -0.05,
		amb = rgb(124, 112, 152),
		out = rgb(168, 152, 204),
		tint = rgb(250, 240, 255),
		atm = rgb(232, 212, 255),
		decay = rgb(200, 170, 255),
	},

	{
		d = 8737,
		clock = 20.4,
		bright = 1.4,
		exposure = 0.2,
		amb = rgb(100, 78, 128),
		out = rgb(128, 100, 164),
		tint = rgb(246, 228, 255),
		atm = rgb(150, 72, 140),
		decay = rgb(60, 28, 92),
	},
	{
		d = 9100,
		clock = 20.4,
		bright = 1.4,
		exposure = 0.2,
		amb = rgb(100, 78, 128),
		out = rgb(128, 100, 164),
		tint = rgb(246, 228, 255),
		atm = rgb(150, 72, 140),
		decay = rgb(60, 28, 92),
	},
}

local ZoneConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("ZoneConfig"))

local byId = {
	Meadow = { c = rgb(200, 230, 255), haze = 0, dens = 0, mix = 0.25 },
	Forest = { c = rgb(172, 216, 170), haze = 0.6, dens = 0.03, mix = 0.45 },
	Desert = { c = rgb(255, 222, 160), decay = rgb(255, 190, 120), haze = 1.2, dens = 0.04, mix = 0.5 },
	Volcano = { c = rgb(255, 128, 80), decay = rgb(200, 64, 30), haze = 1.6, dens = 0.08, mix = 0.6 },
	Savanna = { c = rgb(255, 204, 136), decay = rgb(255, 170, 100), haze = 0.8, dens = 0.03, mix = 0.5 },
	Jungle = { c = rgb(150, 222, 140), haze = 1, dens = 0.05, mix = 0.5 },
	Lagoon = { c = rgb(150, 236, 255), haze = 0.4, dens = 0.02, mix = 0.45 },
	Frostpeak = { c = rgb(226, 240, 255), haze = 1.4, dens = 0.06, mix = 0.55 },
	Primeval = { c = rgb(182, 212, 140), haze = 1, dens = 0.05, mix = 0.5 },
	Abyss = { c = rgb(64, 124, 222), decay = rgb(30, 60, 140), haze = 1.6, dens = 0.1, mix = 0.65 },
	JadeRuins = { c = rgb(150, 236, 190), haze = 0.8, dens = 0.04, mix = 0.5 },
	Paradise = { c = rgb(255, 192, 230), haze = 0.8, dens = 0.03, mix = 0.5 },
	Umbral = { c = rgb(144, 84, 204), decay = rgb(60, 30, 100), haze = 1.4, dens = 0.08, mix = 0.6 },
	Wasteland = { c = rgb(182, 202, 92), decay = rgb(110, 120, 40), haze = 1.4, dens = 0.07, mix = 0.6 },
	Celestial = { c = rgb(232, 212, 255), haze = 0.6, dens = 0.03, mix = 0.5 },
	ShatteredReality = { c = rgb(150, 72, 140), decay = rgb(50, 24, 80), haze = 1.2, dens = 0.06, mix = 0.55 },
}

local function hazeAt(sum: number)
	local zoneAtDistance = ZoneConfig.GetZoneAtDistance(math.max(0, sum))
	local v = zoneAtDistance and byId[zoneAtDistance.Id]
	if not v then return nil, nil, 0, 0, 0 end
	local entry
	if zoneAtDistance.Order and zoneAtDistance.Order > 1 then
		for _, zone in ipairs(ZoneConfig.Zones) do
			if zone.Order == zoneAtDistance.Order - 1 then entry = byId[zone.Id] end
		end
	end
	local alpha = math.clamp((sum - zoneAtDistance.StartDistance) / 140, 0, 1)
	if not entry or alpha >= 1 then return v.c, v.decay, v.haze, v.dens, v.mix end
	alpha = alpha * alpha * (3 - alpha * 2)
	local decay = entry.decay or entry.c
	local decay2 = v.decay or v.c
	return
		entry.c:Lerp(v.c, alpha),
		decay:Lerp(decay2, alpha),
		entry.haze + (v.haze - entry.haze) * alpha,
		entry.dens + (v.dens - entry.dens) * alpha,
		entry.mix + (v.mix - entry.mix) * alpha
end

local v
local sum = 0
local v2 = 0
local flag = false
local v3 = 0
local renderSteppedConnection

local function smooth(clamped: number): number
	return clamped * clamped * (3 - clamped * 2)
end

local function atmosphere(): Instance?
	return Lighting:FindFirstChildOfClass("Atmosphere")
end
local function grade(): Instance?
	local colorGrade = Lighting:FindFirstChild("ColorGrade")
	if colorGrade and colorGrade:IsA("ColorCorrectionEffect") then
		return colorGrade
	end
	return (Lighting:FindFirstChildOfClass("ColorCorrectionEffect"))
end
local function sky(): Instance?
	return Lighting:FindFirstChildOfClass("Sky")
end

local list2 = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }

local function apply(sum: number)
	if not v then return end
	local item, item2 = list[1], list[#list]
	for i = 1, #list - 1 do
		if sum >= list[i].d and sum <= list[i + 1].d then
			item = list[i]
			item2 = list[i + 1]
			break
		end
	end

	if list[#list].d <= sum then
		item = list[#list]
		item2 = item
	end
	local alpha = if item2.d > item.d then smooth(math.clamp((sum - item.d) / (item2.d - item.d), 0, 1)) else 0
	local function col(color: Color3?, color2: Color3?, color3: Color3): Color3
		return (color or color3):Lerp(color2 or color3, alpha)
	end
	Lighting.ClockTime = (item.clock + (item2.clock - item.clock) * alpha) % 24
	Lighting.Brightness = item.bright + (item2.bright - item.bright) * alpha
	Lighting.ExposureCompensation = item.exposure + (item2.exposure - item.exposure) * alpha
	Lighting.Ambient = col(item.amb, item2.amb, v.amb)
	Lighting.OutdoorAmbient = col(item.out, item2.out, v.out)
	local atmosphere2 = atmosphere()
	if atmosphere2 and v.atm then
		local v4, v5, v6, v7, alpha2 = hazeAt(sum)
		local result = col(item.atm, item2.atm, v.atm)
		local result2 = col(item.decay, item2.decay, v.decay)
		atmosphere2.Color = if v4 then result:Lerp(v4, alpha2) else result
		atmosphere2.Decay = if v5 then result2:Lerp(v5, alpha2 * 0.6) else result2
		atmosphere2.Haze = v.haze + v3 + v6
		atmosphere2.Density = math.clamp(v.density + v7, 0, 0.6)
	end
	local grade2 = grade()
	if grade2 and v.tint then
		grade2.TintColor = col(item.tint, item2.tint, v.tint)
	end
end

function SkyCycle.Begin()
	if v then return end
	local atmosphere2 = atmosphere()
	local grade2 = grade()
	local result = sky()
	v = {
		clock = Lighting.ClockTime, bright = Lighting.Brightness, exposure = Lighting.ExposureCompensation,
		amb = Lighting.Ambient, out = Lighting.OutdoorAmbient,
		atm = atmosphere2 and atmosphere2.Color, decay = atmosphere2 and atmosphere2.Decay, haze = atmosphere2
			and atmosphere2.Haze
			or 0,
		density = atmosphere2 and atmosphere2.Density or 0,
		tint = grade2 and grade2.TintColor,
		sky = {},
	}
	if result then
		for _, item in ipairs(list2) do
			v.sky[item] = result[item]
		end
	end
	sum, v2, flag, v3 = 0, 0, false, 0
	list[1].clock, list[1].bright, list[1].exposure = v.clock, v.bright, v.exposure

	if (v.sky.SkyboxBk or "") == "" then flag = true end
	if renderSteppedConnection then renderSteppedConnection:Disconnect() end
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		sum += (v2 - sum) * (1 - math.exp(-dt * 4))
		if not flag and sum >= 314 then
			flag = true
			task.spawn(function()
				local startTime = os.clock()
				while v and os.clock() - startTime < 0.35 do
					v3 = 3 * ((os.clock() - startTime) / 0.35)
					task.wait()
				end
				local result = sky()
				if v and result then
					for _, item in ipairs(list2) do
						result[item] = ""
					end
				end
				local startTime2 = os.clock()
				while v and os.clock() - startTime2 < 0.6 do
					v3 = 3 * (1 - (os.clock() - startTime2) / 0.6)
					task.wait()
				end
				v3 = 0
			end)
		end
		apply(sum)
	end)
end

function SkyCycle.Update(x: number)
	if v then v2 = math.max(0, x) end
end

function SkyCycle.IsActive(): boolean
	return v ~= nil
end

function SkyCycle.Stop()
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
	local v4 = v
	if not v4 then return end
	v = nil
	v3 = 0
	Lighting.ClockTime = v4.clock
	Lighting.Brightness = v4.bright
	Lighting.ExposureCompensation = v4.exposure
	Lighting.Ambient = v4.amb
	Lighting.OutdoorAmbient = v4.out
	local atmosphere2 = atmosphere()
	if atmosphere2 and v4.atm then
		atmosphere2.Color = v4.atm
		atmosphere2.Decay = v4.decay
		atmosphere2.Haze = v4.haze
		atmosphere2.Density = v4.density
	end
	local grade2 = grade()
	if grade2 and v4.tint then grade2.TintColor = v4.tint end
	local result = sky()
	if result then
		for k, v5 in pairs(v4.sky) do
			result[k] = v5
		end
	end
end

return SkyCycle