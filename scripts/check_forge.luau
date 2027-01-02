-- Lune exercises the exact functions dispatched by PetInventory.
local fs, luau, r = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox")
local source = fs.readFile("src/server/Modules/PlotService.luau")
local function cut(a, b)
	local start = assert(source:find(a, 1, true))
	return source:sub(start, assert(source:find(b, start, true)) - 1)
end
local v = r.Vector3
local socket = {
	WorldPosition = v.zero,
	IsDescendantOf = function()
		return true
	end,
}
local root = { Position = v.new(0, 0, 9) }
local hum = { Health = 100 }
local attrs = {}
local player = {
	Character = {
		FindFirstChild = function()
			return root
		end,
		FindFirstChildOfClass = function()
			return hum
		end,
	},
	GetAttribute = function(_, key)
		return attrs[key]
	end,
}
local data = { Pets = {}, PlacedPets = {} }
local cfg = { Regular = { base = 100 }, Other = { base = 500 }, Exclusive = { locked = true, base = 5000 } }
local mutations = luau.load(fs.readFile("src/shared/MutationConfig.luau"))()
local grants, fail, throttled = 0, false, false
local env = {
	forgeSocket = socket,
	Workspace = {},
	MutationConfig = mutations,
	PetConfig = {
		Get = function(id)
			return cfg[id]
		end,
		IsLimited = function(spec)
			return spec.locked
		end,
		GetMoneyPerSecond = function(spec)
			return spec.base
		end,
	},
	DataService = {
		Allow = function()
			return not throttled
		end,
		AddPet = function(who, id, s, vis, opts)
			assert(who == player and s == "Big" and vis == "Rainbow" and opts.Locked)
			if fail then
				return nil
			end
			grants += 1
			local out =
				{ PetId = id, Size = s, Visual = vis, Locked = true, Income = mutations.Apply(cfg[id].base, s, vis) }
			data.Pets.new = out
			return out
		end,
		RemovePets = function(who, ids)
			assert(who == player and #ids == 3)
			for _, id in ids do
				assert(data.Pets[id])
				data.Pets[id] = nil
			end
		end,
	},
}
local invoke = luau.load(
	cut("local function forgeEligible", "function PlotService.Init") .. "return forgeRequest",
	{ environment = env }
)()
for _, key in { "a", "b", "c", "d", "e", "f", "g" } do
	data.Pets[key] = { PetId = "Regular" }
end
data.Pets.d.Locked = true
data.Pets.e.Starheart = true
data.Pets.f.PetId = "Exclusive"
data.PlacedPets.g = {}
local list = invoke(player, data, "ForgeList")
assert(list.ok and #list.choices == 1 and list.choices[1].count == 3)
local recipe = list.choices[1]
assert(recipe.income == 264.5 and table.concat(recipe.ids) == "abc")
assert(recipe.inputIncome == 300 and list.suggestion == nil)
data.Pets.a.Income = 120
data.Pets.h = { PetId = "Regular", Income = 9999 }
local quote = invoke(player, data, "ForgeList").choices[1]
assert(quote.count == 4 and quote.inputIncome == 320 and table.concat(quote.ids) == "abc")
data.Pets.a.Income, data.Pets.h = nil, nil
data.Pets.c.Locked = true
local closest = invoke(player, data, "ForgeList")
assert(#closest.choices == 0 and closest.suggestion.count == 2 and closest.suggestion.id == "Regular")
data.Pets.c.Locked = nil
print("PASS exact combined income, fourth duplicate ignored, closest eligible pair")
local function deny(ids)
	assert(not invoke(player, data, "Fuse", "Regular", ids or recipe.ids).ok)
	assert(grants == 0 and data.Pets.a and data.Pets.b and data.Pets.c)
end
for _, id in { "a", "d", "e", "f", "g", "missing", false, 12 } do
	deny({ "a", "b", id })
end
deny({ "a", "b" })
deny({ "a", "b", "c", "d" })
for k, value in
	{
		Size = "Huge",
		Visual = "Rainbow",
		Starheart = true,
		Sunbloom = true,
		GrowthXP = 1,
		Locked = true,
		Bonus = 1,
		PetId = "Other",
	}
do
	local prev = data.Pets.b[k]
	data.Pets.b[k] = value
	deny()
	data.Pets.b[k] = prev
end
attrs.CarriedPetUid = "a"
deny()
attrs.CarriedPetUid = nil
attrs.RealmPreview = true
deny()
attrs.RealmPreview = nil
root.Position = v.new(0, 0, 14)
deny()
root.Position = v.zero
hum.Health = 0
deny()
hum.Health = 100
throttled = true
deny()
throttled = false
fail = true
deny()
fail = false
local reply = invoke(player, data, "Fuse", recipe.id, recipe.ids)
assert(reply.ok and reply.income == recipe.income and data.Pets.new.Locked)
assert(not data.Pets.a and not data.Pets.b and not data.Pets.c)
assert(not invoke(player, data, "Fuse", recipe.id, recipe.ids).ok and grants == 1)
local empty = invoke(player, data, "ForgeList")
assert(#empty.choices == 0 and empty.suggestion == nil)
for _, id in { "d", "e", "f", "g" } do
	assert(data.Pets[id])
end
print("PASS altar recipe, exact input checks, protected pets, distance, busy state, failed grant, replay")

-- Drive the station UI with the real replies captured above. Check that viewing
-- a near-match, reviewing or cancelling can never send the destructive request.
local ui = fs.readFile("src/client/Controllers/PetIndexController.client.luau")
local function noop() end
local function signal()
	return {
		Connect = function(self, callback)
			self.fire = callback
		end,
	}
end
local prompt = signal()
local uiPlayer = { CharacterAdded = signal(), WaitForChild = noop }
local current, submitted = closest, 0
local buttons, labels = {}, {}
local remote = {}
function remote:WaitForChild()
	return self
end
function remote:InvokeServer(action, species, ids)
	if action == "ForgeList" then
		return current
	end
	assert(action == "Fuse" and species == "Regular" and table.concat(ids) == "abc")
	submitted += 1
	return reply
end
local function widget()
	return {
		Activated = signal(),
		ClearAllChildren = noop,
		GetPropertyChangedSignal = signal,
		AbsoluteSize = r.Vector2.new(390, 844),
		FindFirstChild = noop,
	}
end
local function control(_, props)
	buttons[props.name] = props
	return {
		holder = {},
		setText = function(text)
			props.text = text
		end,
		setColors = noop,
	}
end
local mock = {
	require = function(mod)
		return mod
	end,
	Shared = {
		WaitForChild = function(_, name)
			if name == "UIKit" then
				return { Button = control, C = {}, Close = noop }
			end
			return { IsOpen = noop }
		end,
	},
	game = {
		GetService = function()
			return { PromptTriggered = prompt, ReducedMotionEnabled = true }
		end,
	},
	ReplicatedStorage = remote,
	player = uiPlayer,
	close = noop,
	UDim2 = r.UDim2,
	Vector2 = r.Vector2,
	Enum = r.Enum,
	rgb = r.Color3.fromRGB,
	ShopFxAssets = { Rays = "" },
	new = widget,
	box = widget,
	gradient = noop,
	portrait = noop,
	label = function(_, text)
		local item = { Text = text }
		table.insert(labels, item)
		return item
	end,
	UIFeedback = { Play = noop },
	NumberFormat = { Abbreviate = tostring },
	PetConfig = {
		Get = function(id)
			assert(id == "Regular")
			return { Id = id, DisplayName = "Robin", Rarity = "Rare" }
		end,
		GetRarity = function()
			return {}
		end,
	},
}
luau.load(ui:sub((assert(ui:find("-- Bind once even", 1, true)))), { environment = mock })()
local function shown(text)
	for _, item in labels do
		if item.Text:find(text, 1, true) then
			return true
		end
	end
	return false
end
local station = { Name = "PrimalForge" }
prompt.fire(station, uiPlayer)
assert(shown("2 / 3 READY") and shown("Bring 1 more"))
buttons.FUSE.onClick()
current = list
prompt.fire(station, uiPlayer)
assert(shown("$300/s") and shown("$264.5/s") and shown("Lower total"))
buttons.FUSE.onClick()
assert(shown("Permanently") and shown("Lower total"))
buttons.CANCEL.onClick()
assert(buttons.FUSE.text == "REVIEW FUSION" and submitted == 0)
buttons.FUSE.onClick()
buttons.FUSE.onClick()
assert(submitted == 1 and shown("FUSED!") and buttons.FUSE.text == "DONE")
buttons.FUSE.onClick()
assert(submitted == 1)
print("PASS station UI near-match, comparison, review, cancellation and single confirmation")
