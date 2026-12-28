local RaidTerraceLayout = {}

local function nearestDist(x: number, z: number, min: number, min2: number, cell: number): number
	local clamped = math.clamp(x, min, min + cell)
	local clamped2 = math.clamp(z, min2, min2 + cell)
	return math.sqrt((clamped - x) ^ 2 + (clamped2 - z) ^ 2)
end

function RaidTerraceLayout.Build(vector: Vector3, data)
	local cell = data.Cell or 2
	local inner, outer = data.Inner, data.Outer
	local rounded = math.ceil((outer + cell) / cell)
	local x, z = vector.X - rounded * cell, vector.Z - rounded * cell
	local sets = {}
	local function inside(a: number, b: number): boolean
		local set = sets[b]
		return set ~= nil and set[a] == true
	end
	for i = 0, rounded * 2 - 1 do
		local sets2 = {}
		for j = 0, rounded * 2 - 1 do
			local min, min2 = x + j * cell, z + i * cell
			local sum, sum2 = min + cell / 2, min2 + cell / 2
			local length = math.sqrt((sum - vector.X) ^ 2 + (sum2 - vector.Z) ^ 2)
			if length <= outer and nearestDist(vector.X, vector.Z, min, min2, cell) >= inner then
				sets2[j] = true
			end
		end
		sets[i] = sets2
	end
	local runs = {}
	for i = 0, rounded * 2 - 1 do
		local count = 0
		while count <= rounded * 2 - 1 do
			if inside(count, i) then
				local v = count
				while inside(count + 1, i) do
					count += 1
				end
				table.insert(runs, {
					x0 = x + v * cell,
					x1 = x + (count + 1) * cell,
					z0 = z + i * cell,
					z1 = z + (i + 1) * cell,
					i = #runs + 1,
				})
			end
			count += 1
		end
	end

	local inner2 = {}
	local outer2 = {}
	local list = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
	for i = 0, rounded * 2 - 1 do
		for j = 0, rounded * 2 - 1 do
			if not inside(j, i) then
				continue
			end
			local x2, z2 = x + j * cell, z + i * cell
			for _, item in ipairs(list) do
				if not inside(j + item[1], i + item[2]) then
					local vector3, vector3_2

					if item[1] == 1 then
						vector3 = Vector3.new(x2 + cell, 0, z2)
						vector3_2 = Vector3.new(x2 + cell, 0, z2 + cell)
					elseif item[1] == -1 then
						vector3 = Vector3.new(x2, 0, z2)
						vector3_2 = Vector3.new(x2, 0, z2 + cell)
					elseif item[2] == 1 then
						vector3 = Vector3.new(x2, 0, z2 + cell)
						vector3_2 = Vector3.new(x2 + cell, 0, z2 + cell)
					else
						vector3 = Vector3.new(x2, 0, z2)
						vector3_2 = Vector3.new(x2 + cell, 0, z2)
					end
					local sum = x2 + cell / 2 + item[1] * cell
					local sum2 = z2 + cell / 2 + item[2] * cell
					local length = math.sqrt((sum - vector.X) ^ 2 + (sum2 - vector.Z) ^ 2)
					local vectors = { a = vector3, b = vector3_2, n = Vector3.new(item[1], 0, item[2]) }
					if length < (inner + outer) / 2 then
						table.insert(inner2, vectors)
					else
						table.insert(outer2, vectors)
					end
				end
			end
		end
	end

	return { runs = runs, inner = inner2, outer = outer2, cell = cell }
end

function RaidTerraceLayout.Merge(list)
	local result = {}
	local set = {}
	for i, item in ipairs(list) do
		if not set[i] then
			set[i] = true
			local a, b = item.a, item.b
			local changed = true
			while changed do
				changed = false
				for j, item2 in ipairs(list) do
					if not set[j] and item2.n == item.n then
						if (item2.a - b).Magnitude < 0.001 then
							b = item2.b
							set[j] = true
							changed = true
						elseif (item2.b - a).Magnitude < 0.001 then
							a = item2.a
							set[j] = true
							changed = true
						end
					end
				end
			end
			table.insert(result, { a = a, b = b, n = item.n })
		end
	end
	return result
end

return RaidTerraceLayout