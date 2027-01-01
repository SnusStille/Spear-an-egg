-- Simulate the real reel code with a deterministic clock and scene graph.
-- No connection to Roblox and no RemoteFunction calls.
local r, fs, L = require("@lune/roblox"), require("@lune/fs"), require("@lune/luau")
local function noop() end
local function signal()
	return {
		Connect = function(self, f)
			self.fire = f
		end,
	}
end
local images, nodes, buttons, titles, texts, now, sped, speedButton
local clones = {}
local function node(kind)
	local o = {
		ClassName = kind,
		Activated = signal(),
		Destroying = signal(),
		signals = {},
		IsDescendantOf = function()
			return false
		end,
		GetChildren = function()
			return {}
		end,
		GetDescendants = function()
			return {}
		end,
		GetAttribute = function(self, key)
			return self[key]
		end,
		FindFirstChild = function(self, key)
			return self[key]
		end,
		WaitForChild = function(self, key)
			return self[key] or key
		end,
		FindFirstChildOfClass = function()
			return {}
		end,
		GetPropertyChangedSignal = function(self, key)
			self.signals[key] = self.signals[key] or signal()
			return self.signals[key]
		end,
		Destroy = function(self)
			if self.Destroying.fire then
				self.Destroying.fire()
			end
			self.Parent = nil
		end,
		IsA = function(self, k)
			return self.ClassName == k
		end,
		GetBoundingBox = function()
			return r.CFrame.identity, r.Vector3.one * 6
		end,
		GetPivot = function()
			return r.CFrame.identity
		end,
		PivotTo = noop,
		Clone = function(self)
			local obj = node("Model")
			obj.Name = self.Name
			table.insert(clones, obj)
			return obj
		end,
	}
	if kind == "ViewportFrame" then
		table.insert(nodes, o)
	end
	if kind == "ImageLabel" then
		table.insert(images, o)
	end
	if kind == "TextButton" then
		speedButton = o
	end
	return o
end
local rs = node("Storage")
rs.Shared, rs.Assets, rs.WorldEggsV3 = node("Shared"), node("Assets"), node("Eggs")
rs.WorldEggsV3.Meadow_Egg = node("Model")
rs.Assets.Pets = node("Pets")
local services = {
	ReplicatedStorage = rs,
	TweenService = {
		Create = function(_, obj, _, props)
			return {
				Play = function()
					for k, v in props do
						obj[k] = v
					end
				end,
			}
		end,
	},
}
local mods = {
	ShopFxAssets = {},
	PadKit = { AutoSelect = noop },
	VisualMutation = { ApplyAsync = noop },
	HudStyle = {
		Ramps = {},
		Text = function(_, p)
			table.insert(texts, p.text)
		end,
	},
	UIKit = {
		C = {},
		Label = function(_, txt)
			table.insert(texts, txt)
			return { Text = txt }
		end,
		Button = function(_, params)
			local btn = { holder = {}, hit = {}, face = {}, click = params.onClick }
			buttons[params.name] = btn
			return btn
		end,
	},
	CardGlam = {
		New = function()
			return {
				calm = true,
				Plate = function()
					return { tint = noop }
				end,
				Rim = function()
					return { color = noop }
				end,
				Title = function(_, _, s)
					table.insert(titles, s)
					return { Destroy = noop }
				end,
				Rays = function()
					return {}
				end,
				Sheen = noop,
				Enter = noop,
				Float = noop,
				Burst = noop,
				add = function(_, fn)
					if sped then
						speedButton.Activated.fire()
					end
					for i = 1, 200 do
						now += 1 / 30
						if fn(1 / 30) == false then
							break
						end
					end
				end,
			}
		end,
	},
}
local env = {
	game = {
		GetService = function(_, k)
			return services[k]
		end,
	},
	workspace = { CurrentCamera = { ViewportSize = r.Vector2.new(1280, 720) }, GetAttribute = noop },
	script = { Parent = rs.Shared },
	Instance = { new = node },
	TweenInfo = { new = noop },
	os = {
		clock = function()
			return now
		end,
	},
	task = {
		spawn = function(fn, ...)
			fn(...)
		end,
		wait = function()
			now += 1 / 30
		end,
		delay = noop,
	},
	Random = {
		new = function()
			return {
				NextNumber = function()
					return 0.1
				end,
				NextInteger = function(_, lo)
					return lo
				end,
			}
		end,
	},
}
for _, k in
	{
		"Color3",
		"CFrame",
		"Vector2",
		"Vector3",
		"UDim",
		"UDim2",
		"NumberSequence",
		"NumberSequenceKeypoint",
		"ColorSequence",
		"ColorSequenceKeypoint",
		"Enum",
	}
do
	env[k] = r[k]
end
function env.require(name)
	if not mods[name] then
		mods[name] = L.load(fs.readFile("src/shared/" .. name .. ".luau"), { debugName = name, environment = env })()
	end
	return mods[name]
end
local catalog = {}
local product = fs.readFile("src/shared/ProductCatalog.luau")
local first = assert(product:find("ProductCatalog.SantaPets = ", 1, true))
local last = assert(product:find("-- Deterministic rewards", first, true))
L.load(
	product:sub(first, last - 1),
	{ environment = { ProductCatalog = catalog, ShopBindings = { Products = {} }, add = noop } }
)()
mods.ProductCatalog = catalog
local cache = env.require("ViewportModelCache")
local reel = L.load(
	fs.readFile("src/client/Controllers/GiantEggClient/Reward.luau"),
	{ debugName = "Reward", environment = env }
)()
local pets = mods.PetConfig
for _, pool in { catalog.SantaPets, pets.ForestPets } do
	for _, spec in pool do
		local m = node("Model")
		m.Name, m.Portrait = spec.Id, "art"
		rs.Assets.Pets[spec.Id] = m
	end
end

-- Failed or pending 2D assets keep the live viewport, and all portrait
-- transitions must retain the locked card's silhouette.
images, nodes = {}, {}
local view = node("ViewportFrame")
view.ImageColor3 = r.Color3.new()
view.Parent = {}
cache.BindPortrait(view, rs.Assets.Pets.SantaLobo)
local portrait = cache.GetPortrait(view)
assert(portrait and portrait.ImageColor3 == r.Color3.new() and view.ImageTransparency == 0)
portrait.IsLoaded = true
portrait.signals.IsLoaded.fire()
assert(view.ImageTransparency == 1)
view.Visible = true
view.signals.Visible.fire()
assert(portrait.Visible)
portrait.IsLoaded = false
portrait.signals.IsLoaded.fire()
assert(view.ImageTransparency == 0)
view:Destroy()
assert(not portrait.Parent and cache.GetPortrait(view) == nil)
print("PASS pending, loaded and failed portrait, silhouette, visibility, cleanup")

local function play(kind, i, spec, fast)
	table.clear(clones)
	images, nodes, buttons, titles, texts, now, sped = {}, {}, {}, {}, {}, 0, fast
	local data = reel.ShopData(kind, spec.Id, "Huge", if fast then "Golden" else "Normal", 1250, true)
	assert(data.tier == i and data.shopDrops[i].spec.Id == spec.Id and data.pet.value == 1250)
	local sum = 0
	for _, drop in data.shopDrops do
		sum += drop.chance
	end
	assert(math.abs(sum - 1) < 1e-8)
	data.eggImage = "egg"
	if kind == "Santa" then
		data.eggModel = node("Model")
		data.eggModel.Name = "RibbonEgg"
		data.remaining = 2
		data.nextEgg = noop
	end
	reel.Show({}, data, noop, noop)
	assert(buttons.Ok.holder.Visible and #titles == 2 and titles[2] == data.shopDrops[i].name)
	assert(texts[#texts]:find("NEW DISCOVERY", 1, true))
	local winner
	for _, frame in nodes do
		if frame.Visible and frame.ZIndex == 33 then
			winner = frame
		end
	end
	assert(winner and winner.Position.X.Offset == 454 and winner.CurrentCamera)
	local shown = {}
	for _, model in clones do
		shown[model.Parent] = model.Name
	end
	assert(shown[winner] == spec.Id and shown[nodes[#nodes]] == spec.Id)
	if kind == "Santa" then
		assert(shown[nodes[#nodes - 1]] == "RibbonEgg")
	end
	assert(nodes[1].CurrentCamera and nodes[#nodes].CurrentCamera)
	assert(texts[#texts - 2]:find(data.pet.name, 1, true))
	if kind == "Santa" then
		assert(buttons.NextEgg.holder.Visible)
		buttons.NextEgg.click()
		assert(data.chained)
	else
		assert(not buttons.NextEgg)
	end
	return now
end
for kind, pool in { Santa = catalog.SantaPets, Void = pets.ForestPets } do
	for i, spec in pool do
		local normal = play(kind, i, spec, false)
		assert(play(kind, i, spec, true) < normal)
	end
	print("PASS normal and accelerated reel, odds, reveal, next button", kind, #pool)
end
assert(not reel.ShopData("Santa", "Abyss_6", "Normal", "Normal"))
