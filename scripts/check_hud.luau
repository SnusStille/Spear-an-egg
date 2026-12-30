-- Simulate both rails at representative safe viewport heights.
local fs = require("@lune/fs")
local hud = require("@lune/luau").load(fs.readFile("src/shared/HudAssets.luau"))()
local source = fs.readFile("src/client/Controllers/MainHUD.client.luau")
local tutorial = fs.readFile("src/client/Controllers/TutorialController.client.luau")
assert(not tutorial:find('remember(shop, "Visible", false)', 1, true))
for i, key in { "Shop", "Index", "Quests", "Animals", "Trophy" } do
	local rail = if i < 4 then 2 else 3
	local row = (i - 1) % 3 + 1
	assert(source:find(('tile(instance%d, %d, "%s"'):format(rail, row, key), 1, true))
end
assert(not source:find("spearsTile") and not source:find('tile(instance3, 1, "Spears"', 1, true))
assert(source:find('RailRow(row, if rail == instance3 then 2 else 3)', 1, true))
assert(source:find('circle("Admin", 4)', 1, true))
assert(source:find('toggleShop("RobuxShopController", "RobuxShopApi")', 1, true))
assert(source:find('"ShopBasket", "Shop", options4', 1, true))
assert(not source:find('result3.holder:SetAttribute("AlwaysWiggle"', 1, true))
assert(source:find('staff.frame.Parent = if below then safeHUD else gui', 1, true))
assert(source:find('staff.frame.Position = UDim2.new(1, -12, 0, y)', 1, true))
for _, width in {120, 160, 200, 239, 248, 260, 320, 349, 350, 390, 768, 1150, 1920} do
	for _, height in {0, 28, 36, 46, 58, 64} do
		local below, y, size = hud.AdminLayout(width, height)
		local diameter = if height < 30 then 44 else math.min(44, height - 4)
		local right = (if height < 30 then 12 else 8) + 3 * diameter + 16 + (if width >= 350 then 74 else 0)
		if below then
			assert(y >= math.max(56, height) + 6 and size == 44)
		else
			assert(width - 84 >= right + 8 and size == diameter and y + size <= math.max(height, 56))
		end
	end
end
print("PASS matching Shop style and 78 top-right layouts")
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
print("PASS five HUD targets, admin shortcut, tutorial and 22 sizing cases")
