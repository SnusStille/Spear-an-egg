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
