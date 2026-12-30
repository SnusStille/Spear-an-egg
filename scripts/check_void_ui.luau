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
		Destroy = nop,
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
services.GuiService = { ReducedMotionEnabled = true }
services.ProximityPromptService = { PromptShown = signal() }
local applied
services.ReplicatedStorage.Assets = {
	Pets = {
		FindFirstChild = function(_, name)
			assert(name == "Duskmaw")
			return {
				Clone = function()
					return {
						GetBoundingBox = function()
							return r.CFrame.identity, r.Vector3.one
						end,
					}
				end,
			}
		end,
	},
}
local modules = {
	VisualMutation = {
		ApplyAsync = function(model, id, value)
			assert(model.Parent)
			applied = id .. value
		end,
	},
	NumberFormat = luau.load(fs.readFile("src/shared/NumberFormat.luau"))(),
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
for _, k in { "CFrame", "Color3", "Vector3", "Vector2", "UDim", "UDim2", "ColorSequence", "Enum" } do
	env[k] = r[k]
end
local ui = luau.load(source .. [[
return {gui=gui,shop=shop,primary=primary,opts=petCards,scale=shopScale,bar=bar,hint=hint,
  barScale=barScale,fit=fit,update=update,close=dismiss,balances=balances,story=story,
	logs=logs,prev=prev,nextLog=nextLog,back=close,page=body,recap=recap,reward=resultReward,detail=hatchValue,
	panel=reveal,revealScale=revealScale}
]], { environment = env })()
ui.gui.Enabled = true
remote.Arena = r.Vector3.zero
remote.Merchant = r.Vector3.zero
local msg = remote.OnClientEvent.fire
local p = { crystals = 0, pearls = 0, notes = 0, eggs = 0, pickaxe = false }
msg("Progress", p)
msg("Shop", 1, {})
assert(ui.shop.Visible)
ui.primary.Activated.fire()
assert(actions[1] == "Pickaxe")
p.pickaxe = true
clock += 1
ui.primary.Activated.fire()
assert(not ui.shop.Visible)
p.crystals = 6
p.pearls = 5
local pages = {}
for i = 1, 6 do
	pages[i] = { day = tostring(i), text = "log " .. i }
end
msg("Shop", 2, pages)
ui.logs.Activated.fire()
assert(ui.page.Text == "log 1")
for i = 1, 6 do
	ui.nextLog.Activated.fire()
end
assert(ui.page.Text:find("sewn into my coat", 1, true))
ui.prev.Activated.fire()
assert(ui.page.Text == "log 6")
ui.back.Activated.fire()
assert(ui.shop.Visible)
local vein = { Name = "VoidCrystal2", Parent = true }
services.ProximityPromptService.PromptShown.fire(vein)
assert(vein.ActionText == "Pouch full")
p.mined = { ["2"] = true }
msg("Progress", p)
assert(vein.ActionText == "Already mined")
ui.opts[2][2].Activated.fire()
assert(actions[#actions] == "Close")
ui.opts[1][2].Activated.fire()
assert(actions[#actions] == "Golden")
local clicks = #actions
clock += 1
ui.primary.Activated.fire()
assert(#actions == clicks)
p.mined = {}
p.crystals = 0
p.pearls = 0
msg("Progress", p)
assert(vein.ActionText == "Mine crystal")
msg("Hatched", "Golden Duskmaw", "Duskmaw", "Golden", { size = "Normal", price = 5, income = 20, stored = false })
assert(ui.panel.Visible and not ui.shop.Visible and applied == "DuskmawGolden" and ui.detail.Text:find("20"))
ui.close()
ui.update()
assert(not ui.bar.Visible)
for _, size in { { 320, 560 }, { 667, 295 }, { 812, 330 }, { 1366, 668 }, { 1920, 970 } } do
	ui.gui.AbsoluteSize = r.Vector2.new(size[1], size[2])
	ui.fit()
	assert(884 * ui.scale.Scale <= size[1] and 524 * ui.scale.Scale <= size[2])
	assert(466 * ui.barScale.Scale <= size[1])
	assert(430 * ui.revealScale.Scale <= size[1] and 426 * ui.revealScale.Scale <= size[2])
end
remote.HP, remote.MaxHP, remote.Pulse, remote.Ends = 13000, 13000, clock + 7, clock + 600
ui.update()
assert(ui.bar.Visible and ui.hint.Text:find("10:00"))
local beforeF = #actions
input.InputBegan.fire({ KeyCode = r.Enum.KeyCode.F }, false)
assert(#actions == beforeF)
input.InputBegan.fire({ UserInputType = r.Enum.UserInputType.MouseButton1 }, false)
assert(actions[#actions] == "Strike")
local n = #actions
input.TouchTapInWorld.fire(nil, false)
assert(#actions == n)
clock += 1
input.TouchTapInWorld.fire(nil, false)
assert(#actions == n + 1)
remote.HP = 0
msg("Result", { damage = 7000, hits = 30, crits = 5, won = true, earned = true, inRange = true, pearls = 10 })
ui.update()
assert(ui.recap.Visible and ui.reward.Text:find("10 held"))
clock += 6
ui.update()
assert(not ui.recap.Visible)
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
print(
	"PASS merchant UI, pickaxe, forge, reveal, log archive, 5 layouts, local mining prompts, boss HUD and results, mouse, touch, F disabled, cooldown and 83 tracks"
)
