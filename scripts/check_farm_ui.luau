-- Simulate travel, responsive sizing and choosing between two pets of one species.
local fs, r, luau = require("@lune/fs"), require("@lune/roblox"), require("@lune/luau")
local function ignore() end
local function event()
	return {
		Connect = function(self, f)
			self.fire = f
		end,
	}
end
local seen, buttons, events = {}, {}, {}
local function find(self, name)
	for _, child in self.children do
		if child.Name == name then
			return child
		end
	end
end
local function new(kind, t, parent)
	t.children = {}
	t.Parent = parent
	if parent then
		table.insert(parent.children, t)
	end
	t.FindFirstChild = find
	t.GetChildren = function(self)
		return self.children
	end
	t.IsA = function(_, k)
		return k == kind
	end
	t.Destroy = function(self)
		self.Parent = nil
	end
	t.Activated = event()
	if kind == "ScreenGui" then
		t.AbsoluteSize = r.Vector2.new(390, 844)
		t.GetPropertyChangedSignal = function(self, key)
			assert(key == "AbsoluteSize")
			self.resized = event()
			return self.resized
		end
	end
	if t.Name then
		seen[t.Name] = t
	end
	if kind == "TextButton" then
		setmetatable(t, { __index = find })
	end
	return t
end
local function bind()
	local v = { Event = event() }
	v.Fire = function(_, ...)
		v.Event.fire(...)
	end
	table.insert(events, v)
	return v
end
local kit = {
	C = { Green = {}, Grey = {}, Blue = {} },
	WHITE = r.Color3.new(1, 1, 1),
	INK = r.Color3.new(),
	new = new,
	Close = function(_, t)
		buttons.Close = t
	end,
}
function kit.Label(p, s, _, opt)
	opt.Text = s
	return new("TextLabel", opt, p)
end
function kit.Button(_, o)
	buttons[o.name] = o
	return {
		holder = {},
		setColors = ignore,
		setText = function(s)
			o.text = s
		end,
	}
end
local function attr(t, key)
	return t[key]
end
local inv = new("Folder", {})
for _, uid in { "sameA", "sameB" } do
	new("StringValue", { Name = uid, Value = "VoidDragon", GetAttribute = attr }, inv)
end
local plr = {
	PlayerGui = new("PlayerGui", {}),
	PetInventory = inv,
	GetAttribute = attr,
	FindFirstChild = attr,
	WaitForChild = attr,
	GetAttributeChangedSignal = event,
	CharacterAdded = event(),
	CharacterRemoving = event(),
	CarriedPetUid = "sameA",
	Fruit1 = 1,
}
local mods = {
	NumberFormat = { Abbreviate = tostring },
	Farm = luau.load(fs.readFile("src/shared/Farm.luau"), { environment = { Vector3 = r.Vector3 } })(),
	MenuMotion = { AnyOpen = ignore },
	ViewportModelCache = { Figurine = ignore },
	UIKit = kit,
	UIFeedback = { Open = ignore, Close = ignore, Play = ignore },
	NoticeBanner = { Show = ignore },
	PetConfig = {
		Get = function()
			return { Rarity = "Cosmic", DisplayName = "Void Dragon" }
		end,
	},
}
local actions = {}
local function invoke(_, action, id, index, qty)
	table.insert(actions, { action, id, index, qty })
	if action == "Travel" or action == "Circuit" then
		return { ok = true, zone = 1 }
	end
	if action == "Bloom" then
		return { ok = true, income = 135 }
	end
	return { ok = true, xp = 12, left = 0, gain = 12 }
end
local rs = {
	FindFirstChild = attr,
	Shared = {
		WaitForChild = function(_, name)
			return name
		end,
	},
	Remotes = { Orchard = { InvokeServer = invoke }, WaitForChild = attr },
	WaitForChild = attr,
	FruitModels = { FindFirstChild = ignore },
	Assets = { Pets = { FindFirstChild = ignore } },
}
local services = {
	ReplicatedStorage = rs,
	Players = { LocalPlayer = plr },
	GuiService = { TopbarInset = { Height = 58 } },
	UserInputService = { InputBegan = event(), TouchTap = event() },
	RunService = {},
	Debris = { AddItem = ignore },
	TweenService = {
		Create = function()
			return { Play = ignore }
		end,
	},
}
local env = {
	game = {
		GetService = function(_, k)
			return assert(services[k], k)
		end,
	},
	script = {},
	workspace = {},
	require = function(k)
		return assert(mods[k], k)
	end,
	task = { spawn = ignore, wait = ignore },
	Instance = { new = bind },
	TweenInfo = { new = ignore },
}
for _, k in { "Vector2", "Vector3", "CFrame", "Color3", "ColorSequence", "UDim", "UDim2", "Enum" } do
	env[k] = r[k]
end
luau.load(fs.readFile("src/client/Controllers/Orchard.client.luau"), { environment = env })()
assert(events[1].Name == "Travel" and events[2].Name == "Feed")
events[1].Event.fire()
assert(actions[1][1] == "Travel" and actions[1][2] == "Latest")
events[2].Event.fire(1)
assert(seen.FeedPet.Enabled and buttons.Give.text:find("12 XP"))
for _, size in { { 320, 568 }, { 844, 390 }, { 1280, 720 }, { 1920, 1080 } } do
	for _, gui in { seen.FeedPet, seen.FarmHUD, seen.GroveMap } do
		gui.AbsoluteSize = r.Vector2.new(unpack(size))
		gui.resized.fire()
	end
	local factor = seen.Feeding.children[4].Scale
	local dims = seen.Feeding.Size
	assert(
		dims.X.Offset * factor <= size[1]
			and dims.Y.Offset * factor <= size[2]
			and seen.Grove.children[4].Scale * 428 <= size[1]
	)
	local scale = seen.OrchardGuide.children[4].Scale
	local book = seen.OrchardGuide.Size
	assert(book.X.Offset * scale <= size[1] and book.Y.Offset * scale <= size[2])
end
seen.sameB.Activated.fire()
buttons.Give.onClick()
assert(
	actions[2][1] == "Feed" and actions[2][2] == "sameB" and actions[2][3] == 1 and buttons.Give.text == "MORE FRUIT"
)
buttons.Close.onClick()
assert(not seen.FeedPet.Enabled)
print("PASS Farm travel, HUD and feeding window sizing on four screens, selected UID, depleted item and close")

plr.InFarm, plr.FarmZone, plr.Power = true, 7, 630
plr.LapBest7 = 5600
events[1].Event.fire()
assert(seen.Medal7 and not seen.Medal8)
assert(seen.GroveMap.Enabled and buttons.Travel7 and not buttons.Travel8)
buttons.Next.onClick()
assert(seen.Grove13 and seen.Grove18 and not buttons.Travel13)
buttons.Next.onClick()
buttons.Next.onClick()
assert(seen.Finale)
buttons.Next.onClick()
buttons.Travel3.onClick()
assert(actions[3][1] == "Travel" and actions[3][2] == 3 and not seen.GroveMap.Enabled)
plr.Fruit1, plr.Fruit2 = 6, 5
events[2].Event.fire(1, "sameB")
buttons.Portion10.onClick()
assert(buttons.Give.text:find("72 XP"))
buttons.SwitchFruit.onClick()
assert(buttons.Give.text:find("×1"))
buttons.Portion5.onClick()
buttons.Give.onClick()
assert(actions[4][1] == "Feed" and actions[4][2] == "sameB" and actions[4][3] == 2 and actions[4][4] == 5)
print("PASS grove browser pagination and travel, preferred pet, switch fruit and batch feed")

buttons.Close.onClick()
plr.Sunblooms = 1
events[2].Event.fire("Bloom", "sameB")
assert(buttons.Give.text == "APPLY   1.35×")
buttons.Give.onClick()
assert(buttons.Give.text:find("CONFIRM") and #actions == 4)
seen.sameA.Activated.fire()
assert(buttons.Give.text == "APPLY   1.35×")
buttons.Give.onClick()
buttons.Give.onClick()
assert(actions[5][1] == "Bloom" and actions[5][2] == "sameA" and actions[5][3] == "Apply" and not seen.FeedPet.Enabled)
print("PASS Sunbloom confirmation resets on pet change")

events[1].Event.fire()
buttons.Shells.onClick()
assert(seen.Basic and seen.Hyper)
buttons.Next.onClick()
assert(seen.BoneDragon)
buttons.Shells.onClick()
assert(seen.Grove1)
buttons.Circuit.onClick()
assert(actions[6][1] == "Circuit" and not seen.GroveMap.Enabled)
print("PASS shells pagination, return to map and circuit launch")

local favorite = mods.Farm.Favorite("VoidDragon")
plr.FarmZone = 1
plr["Fruit" .. favorite] = 0
events[2].Event.fire(1, "sameB")
seen.ServeFavorite.Activated.fire()
assert(buttons.Give.text == "LOCKED")
buttons.Give.onClick()
assert(#actions == 6 and seen.FeedPet.Enabled)
plr.FarmZone = favorite
plr.Circuit = 1
seen.ServeFavorite.Activated.fire()
buttons.Give.onClick()
assert(#actions == 6 and buttons.Give.text == "IN CIRCUIT")
plr.Circuit = nil
seen.ServeFavorite.Activated.fire()
assert(buttons.Give.text == "VISIT GROVE" and #actions == 6)
buttons.Give.onClick()
assert(actions[7][1] == "Travel" and actions[7][2] == favorite and not seen.FeedPet.Enabled)
plr["Fruit" .. favorite] = 1
buttons.Basket.onClick()
assert(seen.FeedPet.Enabled and #actions == 7)
buttons.Give.onClick()
assert(actions[8][1] == "Feed" and actions[8][2] == "sameB" and actions[8][3] == favorite and actions[8][4] == 1)
print("PASS favorite route respects power, ongoing circuits and duplicate UIDs, with explicit feeding")
