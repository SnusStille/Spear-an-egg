-- Exercise the real Draw handler and carry cleanup without waiting for animation.
local fs, loader = require("@lune/fs"), require("@lune/luau")
local function part(path, first, last)
	local source = fs.readFile("src/server/Modules/" .. path .. ".luau")
	local a = assert(source:find(first, 1, true))
	return source:sub(a, assert(source:find(last, a + 1, true)) - 1)
end
local cleanup = part("PlotService", "function PlotService.ClearCarriedPet", "function PlotService.EquipCarriedPet")
local handler = part("ThrowService", "local spearHandling = Remotes", "local meterStart = Remotes")
local listener
local remote = {
	IsA = function()
		return true
	end,
	OnServerEvent = {
		Connect = function(_, f)
			listener = f
		end,
	},
}
local env = {
	PlotService = {},
	DataService = {
		Allow = function()
			return true
		end,
	},
	Remotes = {
		FindFirstChild = function()
			return remote
		end,
	},
}
loader.load(cleanup .. handler, { environment = env })()
local function set(self, key, value)
	self[key] = value
end
local char = {
	SetAttribute = set,
	CarriedPetId = "Duskmaw",
	CarriedPetUid = "pet",
	EquippedSpear = {},
	FindFirstChild = function(self, k)
		return self[k]
	end,
}
char.CarriedPet = {
	Destroy = function()
		char.CarriedPet = nil
	end,
}
local player = { Character = char, SetAttribute = set, CarriedPetUid = "pet", CarryFreshCatch = true }
listener(player, "Draw")
assert(not char.CarriedPet and not char.CarriedPetId and not char.CarriedPetUid)
assert(char.SpearDrawn and player.CarriedPetUid == "" and not player.CarryFreshCatch)
listener(player, "Held")
assert(player.SpearHandlingState == "Held")
listener(player, "Holster")
assert(not char.SpearDrawn and player.SpearHandlingState == "Back")
print("PASS carrying a pet, drawing the spear twice, and holstering")
