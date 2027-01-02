-- Simulate both rails at representative safe viewport heights.
local fs = require("@lune/fs")
local hud = require("@lune/luau").load(fs.readFile("src/shared/HudAssets.luau"))()
local source = fs.readFile("src/client/Controllers/MainHUD.client.luau")
local tutorial = fs.readFile("src/client/Controllers/TutorialController.client.luau")
assert(not tutorial:find('remember(shop, "Visible", false)', 1, true))
for i, key in { "Shop", "Index", "Animals", "Trophy" } do
	local rail = if i < 3 then 2 else 3
	local row = (i - 1) % 2 + 1
	assert(source:find(('tile(instance%d, %d, "%s"'):format(rail, row, key), 1, true))
end
assert(not source:find("spearsTile") and not source:find('tile(instance3, 1, "Spears"', 1, true))
assert(source:find("RailRow(row, 2)", 1, true))
assert(source:find('circle("Admin", 4)', 1, true))
assert(source:find('toggleShop("RobuxShopController", "RobuxShopApi")', 1, true))
assert(source:find('"ShopBasket", "Shop", options4', 1, true))
assert(not source:find('result3.holder:SetAttribute("AlwaysWiggle"', 1, true))
assert(source:find("staff.frame.Parent = safeHUD", 1, true))
assert(source:find("staff.frame.Position = UDim2.new(1, -12, 0, y)", 1, true))
assert(source:find('chip("Quests","<"', 1, true))
assert(source:find('chip("Base"', 1, true))
assert(source:find('handler:Invoke("Preview")', 1, true))
assert(not source:find('circle("Backpack"', 1, true))
local quick = fs.readFile("src/client/Controllers/QuickInventory.client.luau")
assert(quick:find('Name = "Inventory", LayoutOrder = 999', 1, true))
print("PASS Base, quick inventory, quest drawer and staff")
for _, h in { 320, 360, 390, 430, 480, 540, 720, 826, 1080, 1440, 2160 } do
	for _, touch in { true, false } do
		local s = hud.RailScale(h, touch)
		local x, y = hud.RailRow(1, 2), hud.RailRow(2, 2)
		assert(x + y == hud.DESIGN_H and y - x == hud.Rail.Step and (y - x - hud.Rail.Tile) * s > 5)
		local a, b, c = hud.RailRow(1, 3), hud.RailRow(2, 3), hud.RailRow(3, 3)
		assert(a + c == 2 * b and b == hud.DESIGN_H / 2 and b - a > hud.Rail.Tile)
		assert((c - a + hud.Rail.Tile) * s <= h * 0.561 and hud.Rail.Tile * s >= 44)
	end
end
print("PASS four HUD targets, admin shortcut, tutorial and 22 sizing cases")

-- Exercise the real top controls at the same topbar insets as the orchard.
local r, luau = require("@lune/roblox"), require("@lune/luau")
local function ignore() end
local function event()
	return {
		Connect = function(self, f)
			self.fire = f
		end,
	}
end
local seen = {}
local function make(class, props, parent)
	props.Activated = event()
	if props.Name then
		seen[props.Name] = props
	end
	if props.Name == "InnerRing" then
		parent.ring = props
	end
	if class == "UIStroke" and parent.Name == "InnerRing" then
		parent.stroke = props
	end
	return props
end
local options = { bg = r.Color3.fromRGB(8, 12, 18), bgT = 0.5, ring = r.Color3.new(1, 1, 1), ringT = 0.58 }
local resize = event()
local canvas = {
	GetPropertyChangedSignal = function()
		return resize
	end,
	GetAttributeChangedSignal = event,
}
local service = { TopbarInset = { Height = 58 }, GetPropertyChangedSignal = event, ReducedMotionEnabled = true }
local plr = {
	GetAttributeChangedSignal = event,
	GetAttribute = function(self, k)
		return self[k]
	end,
	QuestsOn = true,
	QuestsClaimable = 2,
}
local env = {
	game = {
		GetService = function()
			return service
		end,
	},
	options4 = options,
	instance = canvas,
	LocalPlayer = plr,
	HudStyle = { FONT = r.Enum.Font.FredokaOne, INK = options.bg, WHITE = options.ring, corner = ignore, stroke = ignore },
	UIFeedback = { Bind = ignore },
	HudAssets = { Icons = { Paw = "paw" } },
	new = make,
	task = { spawn = ignore },
}
for _, k in { "Color3", "ColorSequence", "Enum", "Vector2", "UDim2" } do
	env[k] = r[k]
end
canvas.AbsoluteSize = r.Vector2.new(1600, 900)
local start = source:find("local function shortcuts()", 1, true)
local stop = source:find("result4 = tile(instance3", start, true)
luau.load(source:sub(start, stop - 1) .. "\nshortcuts()", { environment = env })()
for _, size in
	{ { 320, 568 }, { 360, 640 }, { 390, 844 }, { 568, 320 }, { 844, 390 }, { 920, 500 }, { 1024, 768 }, { 1320, 720 }, {
		1920,
		1080,
	} }
do
	local w, h = unpack(size)
	canvas.AbsoluteSize = r.Vector2.new(w, h)
	resize.fire()
	local home, farm = seen.Base, seen.Farm
	local width = home.Size.X.Offset
	for _, b in { home, farm } do
		assert(b.Visible and b.Size == home.Size and b.TextSize == home.TextSize and b.Size.Y.Offset >= 44)
		assert(b.BackgroundColor3 == options.bg and b.BackgroundTransparency == options.bgT)
		assert(b.ring.stroke.Color == options.ring and b.ring.stroke.Transparency == options.ringT)
	end
	if w >= 590 and h >= 460 then
		assert(width == 146 and home.Size.Y.Offset == 54)
	end
	assert(home.Position.X.Offset == -5 and farm.Position.X.Offset == 5)
	assert(w / 2 + 5 + width <= w - 68)
	seen.Quests.Activated.fire()
	assert(seen.QuestPreview.Visible and home.Visible == (w >= 920) and farm.Visible == home.Visible)
	seen.Quests.Activated.fire()
	plr.RealmPreview = true
	resize.fire()
	assert(not home.Visible and not farm.Visible)
	plr.RealmPreview = nil
end
print("PASS Base and Farm matching tile, symmetry, clear quest arrow and realm visibility on nine screens")
