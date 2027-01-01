local NumberFormat = {}

local suffixes = {
	"", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No",
	"Dc", "UDc", "DDc", "TDc", "QaD", "QiD", "SxD", "SpD", "OcD", "NoD",
	"Vg", "UVg", "DVg", "TVg", "QaVg", "QiVg", "SxVg", "SpVg", "OcVg", "NoVg",
	"Tg", "UTg", "DTg", "TTg", "QaTg", "QiTg", "SxTg", "SpTg", "OcTg", "NoTg",
}
NumberFormat.Suffixes = suffixes

local function trim(text: string)
	if text:find("%.") then
		text = text:gsub("0+$", ""):gsub("%.$", "")
	end
	return text
end

function NumberFormat.Abbreviate(value: number)
	if value ~= value then return "0" end
	if value == math.huge then return "inf" end
	local flag = value < 0
	value = math.abs(value)
	if value < 1000 then
		local v = if value == math.floor(value) then tostring(math.floor(value)) else trim(string.format("%.2f", value))
		return (flag and "-" or "") .. v
	end
	local rounded = math.floor(math.log10(value) / 3)
	local suffix = suffixes[rounded + 1]
	if not suffix then
		return (flag and "-" or "") .. string.format("%.2e", value)
	end
	local ratio = value / 10 ^ (rounded * 3)
	local v = if ratio >= 100 then 0 elseif ratio >= 10 then 1 else 2
	-- A whole training threshold can be a few ulps below its decimal
	-- representation after division (e.g. 8.2Qi). Keep truncation for
	-- actual fractional progress, but snap floating point noise.
	local digits = ratio * 10 ^ v
	local nearest = math.round(digits)
	if math.abs(digits - nearest) < 1e-10 then digits = nearest end
	local trimmed = trim(string.format("%." .. v .. "f", math.floor(digits) / 10 ^ v))
	return (flag and "-" or "") .. trimmed .. suffix
end

function NumberFormat.Money(p: number)
	return "$" .. NumberFormat.Abbreviate(p)
end

function NumberFormat.Multiplier(p: number)
	if p < 1000 then
		return "x" .. trim(string.format(p < 10 and "%.2f" or p < 100 and "%.1f" or "%.0f", p))
	end
	return "x" .. NumberFormat.Abbreviate(p)
end

function NumberFormat.RoundSig(value: number, x: number): number
	if value == 0 then return 0 end
	local v = math.floor(math.log10(math.abs(value))) - x + 1
	local v2 = 10 ^ v
	return math.floor(value / v2 + 0.5) * v2
end

function NumberFormat.OddsValue(value: number)
	if type(value) ~= "number" or value ~= value or value < 1 then return 1 end
	if value == math.huge then return 1e300 end
	if value < 10 then
		local v = math.floor(value * 10 + 0.5) / 10

		if v <= 1 and value > 1.000000000001 then
			v = math.ceil(value * 10000 - 1e-9) / 10000
			if v <= 1 then v = 1.0001 end
		end
		return v
	end
	if value < 1000 then return math.floor(value + 0.5) end
	local v = math.floor(math.log10(value))
	local v2 = math.floor(value / 10 ^ (v - 2) + 0.5)
	if v2 >= 1000 then
		v2 = 100
		v += 1
	end
	return v2 * 10 ^ (v - 2)
end

function NumberFormat.Digits(value: number): string
	if type(value) ~= "number" or value ~= value or value < 0 then return "0" end
	if value == math.huge then value = 1e300 end
	value = math.floor(value + 0.5)
	if value < 1000000000000000 then return string.format("%.0f", value) end
	local v = math.floor(math.log10(value))
	local v2 = math.floor(value / 10 ^ (v - 2) + 0.5)
	if v2 >= 1000 then
		v2 = 100
		v += 1
	end
	return tostring(v2) .. string.rep("0", v - 2)
end

function NumberFormat.Commas(value: number): string
	local digits = NumberFormat.Digits(value)
	local text = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (text:gsub("^,", ""))
end

function NumberFormat.OddsExact(value: number)
	if type(value) ~= "number" or value ~= value or value < 1 then return 1 end
	if value == math.huge then return 1e300 end
	if value < 10 then return NumberFormat.OddsValue(value) end
	if value < 1000000000000000 then return math.floor(value + 0.5) end
	return value
end
function NumberFormat.DigitsExact(value: number): string
	if type(value) ~= "number" or value ~= value or value < 0 then return "0" end
	if value == math.huge then value = 1e300 end
	if value < 1000000000000000 then return string.format("%.0f", math.floor(value + 0.5)) end
	local match, match2 = string.format("%.14e", value):match("^(%d%.%d+)e%+?(%d+)$")
	local text = (match or ""):gsub("%.", "")
	return text .. string.rep("0", math.max(0, (tonumber(match2) or 0) - (#text - 1)))
end
function NumberFormat.OddsFull(value: number, value2: string?)
	local oddsExact = NumberFormat.OddsExact(value)
	if oddsExact < 10 and oddsExact ~= math.floor(oddsExact) then
		return (value2 or "1 in ") .. trim(string.format("%.4f", oddsExact))
	end
	local text = NumberFormat.DigitsExact(oddsExact):reverse():gsub("(%d%d%d)", "%1,"):reverse()
	text = text:gsub("^,", "")
	return (value2 or "1 in ") .. (oddsExact >= 1000000000000000 and "~" or "") .. text
end
function NumberFormat.OddsShort(value: number, value2: string?)
	local oddsValue = NumberFormat.OddsValue(value)
	local v

	if oddsValue < 10 and oddsValue ~= math.floor(oddsValue) then
		v = trim(string.format("%.4f", oddsValue))
	elseif oddsValue < 1000 then
		v = tostring(math.floor(oddsValue))
	else
		local rounded = math.floor(math.floor(math.log10(oddsValue) + 1e-9) / 3)
		local suffix = suffixes[rounded + 1]
		if suffix then
			local ratio = oddsValue / 10 ^ (rounded * 3)
			local v2 = if ratio >= 99.95 then 0 elseif ratio >= 9.995 then 1 else 2
			v = trim(string.format("%." .. v2 .. "f", ratio)) .. suffix
		else
			v = string.format("%.2e", oddsValue)
		end
	end

	return (value2 or "1 in ") .. v
end

return NumberFormat