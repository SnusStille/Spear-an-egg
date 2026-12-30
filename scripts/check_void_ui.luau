-- Run the real UI handlers with fake input, the release kit and a controlled clock.
local fs, luau, r = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox")
local source = fs.readFile("src/client/Controllers/VoidRealmController.client.luau")
local function signal()
	return {
		Connect = function(self, f)
			self.fire = f
			return { Disconnect = function() end }
		end,
	}
end
local function nop() end
local function node()
	return {
		Activated = signal(),
		GetPropertyChangedSignal = signal,
		GetAttributeChangedSignal = signal,
		WaitForChild = function(self, key)
			return self[key] or key
		end,
		GetAttribute = function(self, key)
			return self[key]
		end,
		AbsoluteSize = r.Vector2.new(1280, 720),
	}
end
local services = {}
local actions = {}
local remote = node()
remote.OnClientEvent = signal()
remote.FireServer = function(_, key)
	table.insert(actions, key)
end
local me = node()
me.Character = {
	FindFirstChild = function()
		return { Position = r.Vector3.zero }
	end,
}
services.Players = { LocalPlayer = me }
services.ReplicatedStorage = {
	Shared = node(),
	WaitForChild = function(self, k)
		return self[k]
	end,
	Remotes = {
		WaitForChild = function()
			return remote
		end,
	},
}
local input = { InputBegan = signal(), TouchTapInWorld = signal(), GetFocusedTextBox = nop }
services.UserInputService = input
services.GuiService = {}
local modules = {
	NoticeBanner = { Show = nop },
	UIKit = { Close = nop },
	MenuMotion = { Opened = nop, Closed = nop },
	UIFeedback = { Open = nop, Close = nop },
}
local clock = 10
local env = {
	game = {
		GetService = function(_, k)
			return services[k]
		end,
	},
	Instance = { new = node },
	require = function(key)
		return modules[key]
	end,
	workspace = {
		GetServerTimeNow = function()
			return clock
		end,
	},
	task = { delay = nop },
}
for _, k in { "Color3", "Vector3", "Vector2", "UDim", "UDim2", "ColorSequence", "Enum" } do
	env[k] = r[k]
end
local ui = luau.load(source .. [[
return {gui=gui,shop=shop,primary=primary,opts=petCards,scale=shopScale,bar=bar,hint=hint,
  barScale=barScale,fit=fit,update=update,close=dismiss,balances=balances,story=story}
]], { environment = env })()
ui.gui.Enabled = true
remote.Arena = r.Vector3.zero
remote.Merchant = r.Vector3.zero
local msg = remote.OnClientEvent.fire
local p = { crystals = 0, pearls = 0, notes = 0, eggs = 0, pickaxe = false }
msg("Progress", p)
msg("Shop")
assert(ui.shop.Visible)
ui.primary.Activated.fire()
assert(actions[1] == "Pickaxe")
p.pickaxe = true
clock += 1
ui.primary.Activated.fire()
assert(not ui.shop.Visible)
p.crystals = 6
p.pearls = 5
msg("Shop")
ui.opts[2][2].Activated.fire()
assert(actions[#actions] == "Close")
ui.opts[1][2].Activated.fire()
assert(actions[#actions] == "Golden")
ui.close()
ui.update()
assert(not ui.bar.Visible)
for _, size in { { 320, 560 }, { 667, 295 }, { 812, 330 }, { 1366, 668 }, { 1920, 970 } } do
	ui.gui.AbsoluteSize = r.Vector2.new(size[1], size[2])
	ui.fit()
	assert(884 * ui.scale.Scale <= size[1] and 524 * ui.scale.Scale <= size[2])
	assert(466 * ui.barScale.Scale <= size[1])
end
remote.HP, remote.MaxHP, remote.Pulse, remote.Ends = 13000, 13000, clock + 7, clock + 600
ui.update()
assert(ui.bar.Visible and ui.hint.Text:find("10:00"))
input.InputBegan.fire({ KeyCode = r.Enum.KeyCode.F }, false)
assert(actions[#actions] == "Close")
input.InputBegan.fire({ UserInputType = r.Enum.UserInputType.MouseButton1 }, false)
assert(actions[#actions] == "Strike")
local n = #actions
input.TouchTapInWorld.fire(nil, false)
assert(#actions == n)
clock += 1
input.TouchTapInWorld.fire(nil, false)
assert(#actions == n + 1)
local kit = r.deserializeModel(fs.readFile("src/assets/VoidRelics.rbxm"))[1]
local curves = 0
for _, o in kit.Idle:GetChildren() do
	for name, list in require("@lune/serde").decode("json", o.Value) do
		assert(kit.Void_Dragon:FindFirstChild(name, true):IsA("Bone"))
		assert(#list == 101 and #list[1] == 12)
		curves += 1
	end
end
assert(curves == 83)
print("PASS merchant UI, pickaxe, forge, 5 layouts, boss HUD, mouse, touch, F disabled, cooldown and 83 tracks")
