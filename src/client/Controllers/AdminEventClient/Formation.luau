local Formation = {}

function Formation.Line(count: number, value: number, data)
	local halfWidth = math.clamp(value, 0.9, 2.4)
	local spacing = math.max(data.Spacing, halfWidth * 2 + data.Pad)
	local perLine = data.PerLine
	local slots = {}
	for i = 1, count do
		local rounded = math.floor((i - 1) / perLine)
		local remainder = (i - 1) % perLine
		local min = math.min(perLine, count - rounded * perLine)
		local x = (remainder - (min - 1) / 2) * spacing + (if rounded % 2 == 1 then spacing / 2 else 0)
		table.insert(slots, { i = i, line = rounded + 1, x = x, z = rounded * data.LineGap })
	end
	local minX, maxX, zMax = 0, 0, 0
	for _, slot in ipairs(slots) do
		minX = math.min(minX, slot.x)
		maxX = math.max(maxX, slot.x)
		zMax = math.max(zMax, slot.z)
	end
	return {
		slots = slots,
		spacing = spacing,
		halfWidth = halfWidth,
		xMin = minX - halfWidth,
		xMax = maxX + halfWidth,
		zMax = zMax,
		lines = math.ceil(count / perLine),
	}
end

return Formation