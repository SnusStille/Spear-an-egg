local SpearOwnershipConfig = {
	Store = "SpearOwnership_v1",
	StudioSuffix = "_STUDIO",
	RefreshSeconds = 60,
	Topic = "SpearOwnership",
	FolderName = "SpearOwnership",
	FlagKey = "SO",
	PlayerStore = "SpearSim_PlayerData_v1",

	Scan = { Enabled = true, ReadsPerMinute = 40, Reserve = 30 },

	NoScan = {
		Hunter_ThunderFang = true,
		Hunter_FrostMonarch = true,
		Hunter_Phoenix = true,
		Hunter_Dreadwyrm = true,
		Supernova_Celestial = true,
		Eclipse_Devourer = true,
		Veyroth_Greatsword = true,
		VIP_Kingmaker = true,
	},
}
local SpearCatalog = require(script.Parent:WaitForChild("SpearCatalog"))

function SpearOwnershipConfig.KindOf(id: string): string?
	local result = SpearCatalog.Get(id)
	if not result then return nil end
	if type(result.Supply) == "number" and result.Supply > 0 then return "supply" end

	if result.Limited == true then return "owners" end
	return nil
end
function SpearOwnershipConfig.SupplyOf(p: string): number?
	local result = SpearCatalog.Get(p)
	return if result and type(result.Supply) == "number" and result.Supply > 0 then math.floor(result.Supply) else nil
end

function SpearOwnershipConfig.Tracked()
	local result = {}
	local idSet = {}
	for _, list in ipairs({ SpearCatalog.List or {}, SpearCatalog.LimitedList or {} }) do
		for _, item in ipairs(list) do
			if not idSet[item.Id] and SpearOwnershipConfig.KindOf(item.Id) then
				idSet[item.Id] = true
				table.insert(result, item.Id)
			end
		end
	end
	return result
end

local function comma(x: number): string
	local text = tostring(math.floor(x)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (text:gsub("^,", ""))
end
SpearOwnershipConfig.Comma = comma
function SpearOwnershipConfig.Text(kind: string, p: number, p2: number?): string
	if kind == "supply" and p2 then
		if p >= p2 then
			return ("%s / %s — SOLD OUT"):format(comma(p2), comma(p2))
		end
		return ("%s / %s OBTAINED"):format(comma(p), comma(p2))
	elseif kind == "retired" then
		return ("%s / %s OBTAINED"):format(comma(p), comma(p))
	end
	return ("%s %s WORLDWIDE"):format(comma(p), p == 1 and "OWNER" or "OWNERS")
end
return SpearOwnershipConfig