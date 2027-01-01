-- Run from the repository root with Lune. Test the actual card builder with a mock UI.
local r = require("@lune/roblox")
local source = require("@lune/fs").readFile("src/client/Controllers/PetIndexController.client.luau")
local function cut(a, b)
	local start = assert(source:find(a, 1, true))
	return source:sub(start, assert(source:find(b, start, true)) - 1)
end
local seen, texts, art = {}, {}, {}
local model = {}
function model:FindFirstChild()
	return self
end
function model:IsA(kind)
	return kind == "Model"
end
local function new(kind, parent, props)
	props.Destroy = function() end
	props.Activated = { Connect = function(_, fn) props.click = fn end }
	seen[kind] = props
	if props.Name == "Art" then
		art = props
	end
	return props
end
local function noop() end
local code = cut("local function portrait(", "local function claimSet(")
	.. cut("local function petCard(", "local columns,")
	.. "return petCard"
local env = { ShopFxAssets={Rays="rays"},
	warn = print,
	ReplicatedStorage = model,
	new = new,
	white = r.Color3.new(1, 1, 1),
	rgb = r.Color3.fromRGB,
	ink = r.Color3.new(),
	Vector3 = r.Vector3,
	UDim2 = r.UDim2,
	CFrame = r.CFrame,
	Enum = r.Enum,
	IndexArt = { Fit = noop },
	box = function()
		return {}
	end,
	round = noop,
	gradient = noop,
	label = function(_, text)
		texts[text] = true
		return {}
	end,
	PetConfig = {
		GetRarity = function()
			return { Id = "Rare", Color = r.Color3.new() }
		end,
	},
	ViewportModelCache = {
		BindPortrait = function() end,
		Clone = function()
			return {
				GetBoundingBox = function()
					return r.CFrame.new(), r.Vector3.one
				end,
				GetPivot = function()
					return r.CFrame.new()
				end,
				PivotTo = noop,
			}
		end,
	},
}
local card = require("@lune/luau").load(code, { environment = env })()
for _, found in { false, true } do
	table.clear(seen)
	table.clear(texts)
	card({}, { Id = "Test", DisplayName = "Squirrel" }, 0, 0, 120, 145, found, false)
	assert(seen.ViewportFrame and (not seen.ImageLabel or seen.ImageLabel.Name=="Rays"))
	assert(seen.ViewportFrame.ImageColor3 == (if found then env.white else env.ink))
	assert(texts.Squirrel == found or (not found and texts.Undiscovered and not texts.Squirrel))
	assert(
		if found
			then texts.RARE and texts["✓  COLLECTED"]
			else texts["???"] and texts.RARE and art.BackgroundTransparency == 0
	)
	print("PASS", if found then "discovered portrait" else "black silhouette and hidden name")
end

local wins, discovered, portraits = 0, {}, {}
assert(not source:find("GiantEggRescues") and not source:find("GiantEggsBroken"))
env.scroll = { AbsoluteSize = r.Vector2.new(294, 440) }
env.mint, env.gold = env.white, env.white
env.player = {
	GetAttribute = function()
		return wins
	end,
	FindFirstChild = function()
		return {
			FindFirstChild = function(_, name)
				return discovered[name]
			end,
		}
	end,
}
env.portrait = function(_, pet, visible)
	portraits[pet.Id] = visible
	return true
end
-- The Limited tab reuses the same cards but has no ordinary reward buttons.
env.gap = 7
env.total, env.fill = {}, {}
env.PetConfig.VoidOdds = { 65, 30, 5 }
env.PetConfig.DragonGoal = 30
env.limitedRows = {}
env.PetConfig.WinterPets = {{Id="SantaLobo"},{Id="SantaGolem"},{Id="SantaTree"},{Id="SantaCervoclop"},{Id="SantaKrampus"},{Id="SantaCrystalDragon"}}
env.PetConfig.VoidCollection = {
	{ Id = "Duskmaw" },
	{ Id = "PrismNautilus" },
	{ Id = "CrownedRift" },
	{ Id = "EmberFang" },
	{ Id = "GlacierWing" },
	{ Id = "EclipseFox" },
	{ Id = "JadeRex" },
	{ Id = "VoidDragon" },
}
env.box = function()
	return { Destroy = noop }
end
local rendered = {}
env.petCard = function(_, pet, x, y, w, h, found, ready)
	assert(not ready and w > 75 and h > 80 and x >= 0 and x + w <= env.scroll.AbsoluteSize.X)
	rendered[pet.Id] = found
end
local show = require("@lune/luau").load(
	cut("local function clearLimited()", "local function updateVisible()") .. "return showLimited",
	{ environment = env }
)()
for _, width in { 288, 376, 580, 600, 900 } do
	env.scroll.AbsoluteSize = r.Vector2.new(width, 400)
	wins = 29
	discovered.Duskmaw = true
	discovered.VoidDragon = nil
	show()
	assert(env.total.Text == "1 / 14 discovered" and rendered.Duskmaw and not rendered.VoidDragon)
	assert(not texts["Void Egg   •   65%"])
	assert(not texts["Dragon   •   29 / 30 wins"])
	wins = 30
	discovered.VoidDragon = true
	show()
	assert(rendered.VoidDragon and env.total.Text == "2 / 14 discovered" and not texts["Dragon   •   30 / 30 wins"])
end
print("PASS fourteen limited cards, silhouettes, simple progress at five widths")
