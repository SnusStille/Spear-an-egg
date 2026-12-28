local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local MutationConfig = require(script.Parent:WaitForChild("MutationConfig"))

local CreatureScale = {}

CreatureScale.Plot = {
	Base = 0.7,
	HeightWeight = 0.7,
	TitanK = 14.5,
	TitanPow = 0.55,
	TitanMin = 1.6,
	CoreFrac = 0.3,

	Oversize = { Span = 45, Height = 70, Cut = 0.4, Width = 0.6 },
}
CreatureScale.Carry = {
	ComfortSpan = 10,
	Compress = 0.35,
	MaxSpan = 30,
	MinTierStep = 0.05,
}
CreatureScale.Reduce = { Keep = 0.35 }
function CreatureScale.SizeOf(value)
	local v
	if type(value) == "string" then
		v = value
	elseif typeof(value) == "Instance" then
		v = value:GetAttribute("Size")
	elseif type(value) == "table" then
		if type(value.Mutation) == "table" then
			v = value.Mutation.Size
		elseif type(value.M) == "table" then
			v = value.M.S
		elseif type(value.S) == "string" then
			v = value.S
		elseif type(value.Size) == "string" then
			v = value.Size
		end
	end
	return if MutationConfig.IsSize(v) then v else "Normal"
end

function CreatureScale.Intended(p: string?)
	return MutationConfig.GetSize(p).Scale
end

local function measureRaw(instance)
	local _, size = instance:GetBoundingBox()
	local footprintRadius = instance:GetAttribute("FootprintRadius")
	local r
	if type(footprintRadius) == "number" and footprintRadius > 0 then
		r = footprintRadius
	else
		r = (math.max(size.X, size.Z) * 0.65 + math.min(size.X, size.Z) * 0.35) * 0.5
	end
	return { r = r, h = size.Y, span = math.max(size.X, size.Z) }
end

CreatureScale.MeasureRaw = measureRaw
local function measure(instance)
	local CS_FootR = instance:GetAttribute("CS_FootR")
	local CS_H = instance:GetAttribute("CS_H")
	local CS_Span = instance:GetAttribute("CS_Span")
	if type(CS_FootR) == "number" and type(CS_H) == "number" and type(CS_Span) == "number" then
		return { r = CS_FootR, h = CS_H, span = CS_Span }
	end
	local _, size = instance:GetBoundingBox()
	local footprintRadius = instance:GetAttribute("FootprintRadius")
	local r
	if type(footprintRadius) == "number" and footprintRadius > 0 then
		r = footprintRadius
	else
		r = (math.max(size.X, size.Z) * 0.65 + math.min(size.X, size.Z) * 0.35) * 0.5
	end
	local v = { r = r, h = size.Y, span = math.max(size.X, size.Z) }
	instance:SetAttribute("CS_FootR", v.r)
	instance:SetAttribute("CS_H", v.h)
	instance:SetAttribute("CS_Span", v.span)
	return v
end
CreatureScale.Measure = measure

local function compress(scale: number, p: number, compress2: number): number
	if scale <= p then return scale end
	local clamped = math.max(1, p)
	if clamped >= scale then return scale end
	return clamped * (scale / clamped) ^ compress2
end

local v = math.log(MutationConfig.Sizes[#MutationConfig.Sizes].Scale)

local function oversize(p, p2: number)
	local plotOversize = CreatureScale.Plot.Oversize
	if not plotOversize then return p2 end
	local max = math.max(p.span * p2 / plotOversize.Span, p.h * p2 / plotOversize.Height)
	if max <= 1 then return p2 end
	return p2 * (1 - plotOversize.Cut * (1 - math.exp(-(max - 1) / plotOversize.Width)))
end
CreatureScale.OversizeCut = oversize

function CreatureScale.FactorFrom(p, p2: string?, kind: string)
	local size = MutationConfig.GetSize(p2)
	local scale = size.Scale
	local flag = kind ~= "Reveal" and kind ~= "Carry"
	local base = if flag then CreatureScale.Plot.Base else 1
	if scale <= 1 then
		if flag then
			return oversize(p, base)
		end
		return base
	end
	if kind == "Reveal" then return scale end
	if flag then
		return oversize(p, base * math.clamp(CreatureScale.PlotTitan(p) ^ (math.log(scale) / v), 1, scale))
	end
	local v2 = #MutationConfig.Sizes - 1
	local carry = CreatureScale.Carry
	local compressed = compress(scale, carry.ComfortSpan / math.max(p.span, 0.1), carry.Compress)
	local v3 = math.max(carry.MaxSpan / math.max(p.span, 0.1), 1 + carry.MinTierStep * v2) ^ (math.log(scale) / v)
	return math.clamp(math.min(compressed, v3), 1, scale)
end

function CreatureScale.PlotTitan(p): number
	local plot = CreatureScale.Plot
	local max = math.exp(v)
	local product = math.max(p.h, 0.1) ^ plot.HeightWeight * math.max(p.span, 0.1) ^ (1 - plot.HeightWeight)
	return math.clamp(1 + plot.TitanK / product ^ plot.TitanPow, math.min(plot.TitanMin, max), max)
end

function CreatureScale.PlotRadius(p: number, p2: number, p3: number): number
	return math.min(p, math.max(2, math.min(p2, p3) * CreatureScale.Plot.CoreFrac))
end

function CreatureScale.FactorFor(instance, p: string?, p2: string)
	return CreatureScale.FactorFrom(measure(instance), p, p2)
end

function CreatureScale.LocalAdjust(factorFor: number, kind: string)
	local base = if kind ~= "Reveal" and kind ~= "Carry" then CreatureScale.Plot.Base else 1
	if base >= factorFor or kind == "Reveal" or not RunService:IsClient() then return factorFor end
	local localPlayer = Players.LocalPlayer
	if
		localPlayer
		and (
			localPlayer:GetAttribute("FullCreatureSize") == false
			or localPlayer:GetAttribute("ReduceCreatureSize") == true
		)
	then
		return base * (1 + (factorFor / base - 1) * CreatureScale.Reduce.Keep)
	end
	return factorFor
end

function CreatureScale.Apply(instance, value: number)
	if type(value) ~= "number" or value ~= value or value <= 0 or value == math.huge then
		value = 1
	end
	local displayScale = instance:GetAttribute("CS_Base")
	if type(displayScale) ~= "number" then
		displayScale = instance:GetScale()
		instance:SetAttribute("CS_Base", displayScale)
		measure(instance)
	end
	local CS_Factor = instance:GetAttribute("CS_Factor")
	if CS_Factor == value then return value end
	if value == 1 and CS_Factor == nil then return 1 end

	if instance:GetAttribute("DisplayScale") == nil then
		instance:SetAttribute("DisplayScale", displayScale)
	end
	instance:ScaleTo(displayScale * value)
	local CS_FootR = instance:GetAttribute("CS_FootR")
	if type(CS_FootR) == "number" and instance:GetAttribute("FootprintRadius") ~= nil then
		instance:SetAttribute("FootprintRadius", CS_FootR * value)
	end
	instance:SetAttribute("CS_Factor", value)
	return value
end

function CreatureScale.ApplySize(instance, p: string?, p2: string)
	local localAdjust = CreatureScale.LocalAdjust(CreatureScale.FactorFor(instance, p, p2), p2)
	if localAdjust == 1 and instance:GetAttribute("CS_Factor") == nil then return 1 end
	return CreatureScale.Apply(instance, localAdjust)
end

return CreatureScale