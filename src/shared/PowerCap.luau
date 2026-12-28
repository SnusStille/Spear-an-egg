local parent = script.Parent
local PowerCap = {}
PowerCap.Enabled = true
PowerCap.SigDigits = 3

local v
local function T()
	return require(parent:WaitForChild("ThrowTargeting"))
end
local function perfect()
	return require(parent:WaitForChild("ThrowConfig")).MeterMax
end

function PowerCap.Max()
	if not PowerCap.Enabled then return math.huge end
	if v then return v end
	local result = T()
	local meterMax = perfect()
	local distance = result.Resolve(1e300, meterMax, 0, 0).distance
	local function reaches(p: number): boolean
		return result.Resolve(p, meterMax, 0, 0).distance >= distance - 0.01
	end
	local v2, v3 = 1, 1e300
	for _ = 1, 220 do
		local v4 = math.sqrt(v2 * v3)
		if reaches(v4) then
			v3 = v4
		else
			v2 = v4
		end
		if v3 / v2 < 1.000000000001 then
			break
		end
	end
	local v4 = 10 ^ (math.floor(math.log10(v3)) - PowerCap.SigDigits + 1)
	local v5 = math.ceil(v3 * 0.999999999999 / v4) * v4
	if v3 > v5 or not reaches(v5) then
		v5 = v3
	end
	if v5 < 1000000000000000 then v5 = math.ceil(v5) end
	v = v5
	return v5
end

function PowerCap._Reset()
	v = nil
end

function PowerCap.IsCapped(p: number?)
	local v = tonumber(p) or 0
	return PowerCap.Enabled and PowerCap.Max() * 0.999999999 <= v
end
function PowerCap.Room(p: number?): number
	return math.max(0, PowerCap.Max() - (tonumber(p) or 0))
end

local function bank(p, p2: number)
	if p2 <= 0 then return end
	if type(p.Flags) ~= "table" then p.Flags = {} end
	p.Flags.PowerBank = math.min(1e300, (tonumber(p.Flags.PowerBank) or 0) + p2)
end

local function hold(p, p2: number)
	if p2 <= 0 then return end
	if type(p.Flags) ~= "table" then p.Flags = {} end
	p.Flags.PowerHeld = math.min(1e300, (tonumber(p.Flags.PowerHeld) or 0) + p2)
end

function PowerCap.RestoreHeld(self, value: number?): number
	if type(self) ~= "table" or type(self.Flags) ~= "table" then return 0 end
	local powerHeld = tonumber(self.Flags.PowerHeld) or 0
	local value2 = math.min(powerHeld, if type(value) == "number" and value > 0 then value else powerHeld)
	if value2 <= 0 then return 0 end
	self.Flags.PowerHeld = if powerHeld - value2 > 0 then powerHeld - value2 else nil
	PowerCap.Add(self, value2, true)
	return value2
end

function PowerCap.Add(self, value: number, kind): (number, number)
	local power = tonumber(self.Power) or 0
	if type(value) ~= "number" or value ~= value or value <= 0 then return 0, 0 end
	local max = PowerCap.Max()
	local clamped = math.max(0, math.min(value, max - power))
	if clamped > 0 then self.Power = math.min(1e300, math.min(max, power + clamped)) end
	local difference = value - clamped
	if kind == "hold" and difference > 0 then
		hold(self, difference)
		return clamped, difference
	end
	if kind == true and difference > 0 then
		bank(self, difference)
		return clamped, difference
	end
	return clamped, 0
end

function PowerCap.PaidPower(self): number
	local purchases = type(self) == "table" and type(self.Flags) == "table" and self.Flags.Purchases
	local r = type(purchases) == "table" and purchases.R
	if type(r) ~= "table" then return 0 end
	local success, result = pcall(function() return require(parent:WaitForChild("ProductCatalog")) end)
	local sum = 0
	for _, v in pairs(r) do
		if
			type(v) == "table"
			and type(v.A) == "number"
			and v.A == v.A
			and v.A > 0
			and type(v.K) == "string"
			and v.K:sub(1, 6) ~= "Admin_"
		then
			local v2 = success and result.Get(v.K) or nil
			local kind = v2 and v2.Kind
			if kind == "Gift" and v2.Base then
				local result2 = result.Get(v2.Base)
				kind = result2 and result2.Kind
			end
			if kind == "Power" or kind == "TrainBubble" then sum += v.A end
		end
	end
	return math.min(sum, 1e300)
end

function PowerCap.Migrate(self, value: number?)
	if not PowerCap.Enabled or type(self) ~= "table" then return nil end
	local max = PowerCap.Max()
	local power = tonumber(self.Power) or 0
	if type(value) == "number" and value == value and power > max and power <= value * 1.000000001 then
		return nil
	end
	if max < power then
		if type(self.Flags) ~= "table" then self.Flags = {} end
		local clamped = power - max
		local clamped2 = math.max(0, PowerCap.PaidPower(self) - (tonumber(self.Flags.PowerBank) or 0))
		local kept = math.min(clamped, clamped2)
		bank(self, kept)

		hold(self, clamped - kept)
		self.Power = max
		local powerCapMig = self.Flags.PowerCapMig
		self.Flags.PowerCapMig = {
			At = os.time(), From = power, Cap = max, Kept = kept, Held = clamped - kept,
			Prev = if type(powerCapMig) == "table" then powerCapMig else nil,
		}
		return { clamped = clamped, kept = kept, held = clamped - kept }
	end
	local powerBank = type(self.Flags) == "table" and tonumber(self.Flags.PowerBank) or 0
	if powerBank > 0 and max > power then
		local released = math.min(powerBank, max - power)
		self.Power = power + released
		self.Flags.PowerBank = if powerBank - released > 0 then powerBank - released else nil
		return { released = released }
	end
	return nil
end

return PowerCap