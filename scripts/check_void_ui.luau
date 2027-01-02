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
        SetAttribute = function(self, key, value) self[key]=value end, GetChildren = function() return {} end,
		Play=nop, Destroy = nop,
		FindFirstChildOfClass = function()
			return { Destroy = nop }
		end,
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
local carried = {}
me.FindFirstChild = function(self, name)
	if name == "PetInventory" then
		return {
			GetChildren = function()
				return carried
			end,
		}
	end
end
local pickaxe = true
me.Character = {
	FindFirstChildOfClass = function()
		return { Health = 85, MaxHealth = 100 }
	end,
	FindFirstChild = function(_, name)
		if name == "Rift Pickaxe" then return pickaxe end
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
services.ProximityPromptService = { PromptButtonHoldBegan=signal(),PromptButtonHoldEnded=signal(),PromptShown = signal(), PromptHidden = signal() }
local applied
services.ReplicatedStorage.Assets = {
	Pets = {
		FindFirstChild = function(_, name)
			assert(name == "Duskmaw" or name == "CrownedRift" or name == "PrismNautilus" or name=="GlacierWing" or name=="JadeRex" or name=="VoidDragon")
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
local motionGui
local viewed
local controls = {}
local modules = {
	ViewportModelCache = { Clone = function(source) return source:Clone() end, BindPortrait = nop },
	CreatureViewer = { Open = function(data) viewed = data end },
    RealmGate={Total=16,CanEnter=function() 						return false
end,Count=function() 						return 1
end},HudAssets={Icons={Trophy="icon"}}, FxKit={T={crystal="crystal"}},
	VisualMutation = {
		ApplyAsync = function(model, id, value)
			assert(model.Parent)
			applied = id .. value
		end,
	},
	NumberFormat = luau.load(fs.readFile("src/shared/NumberFormat.luau"))(),
	NoticeBanner = { Show = nop },
	ShopFxAssets = { Glow = "glow" },
	PetConfig = {
		DragonGoal=30,Get=function() return {Rarity="Mythic"} end,
  PickaxePrice=3e36,GetMoneyPerSecond=function() 			return 1e33
end,
		VoidOdds = {45,28,16,8,3},
		ForestPets = {
            { Id="GlacierWing", DisplayName="Frost Eclipse", Rarity="Secret", Tint=r.Color3.new() },
            { Id="JadeRex", DisplayName="Jade Oracle", Rarity="Divine",Tint=r.Color3.new() },
			{ Id = "Duskmaw", DisplayName = "Duskmaw", Rarity = "Mythic", Tint = r.Color3.new() },
			{ Id = "PrismNautilus", DisplayName = "Prism Nautilus", Rarity = "Mythic", Tint = r.Color3.new() },
			{ Id = "CrownedRift", DisplayName = "The Crowned Rift", Rarity = "Secret", Tint = r.Color3.new() },
		},
	},
	UIKit = {studs=nop,
		Close = nop,Starheart=nop,
		C = {},
		Button = function(_, opts)
			local l = node()
			l.Text = opts.text
			local b = { hit = node(), label = l, holder = node(), setColors = nop }
			controls[opts.text]=b
			return b
		end,
	},
	MenuMotion = {
		Opened = nop,
		Closed = nop,
		Register = function(_, props)
			motionGui = props.gui
		end,
		PlayOpen = nop,
	},
	UIFeedback = { Open = nop, Close = nop, Focus = nop, Play = nop },
}
services.TweenService={Create=function() return {Play=nop} end}
services.RunService = { RenderStepped = {
	Wait = function()
		return 1 / 60
	end,
} }
services.SoundService={FindFirstChild=nop}
services.Debris = { AddItem = nop }
local clock = 10
local env = {
	TweenInfo={new=nop},
	script={Parent={ThrowModules={}}},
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
	task = { delay = nop, spawn = nop },
}
for _, k in { "CFrame", "Color3", "Vector3", "Vector2", "UDim", "UDim2", "ColorSequence","NumberSequence","NumberSequenceKeypoint","Enum" } do
	env[k] = r[k]
end
local ui = luau.load(source .. [[
return {sim=function(k) kit=k fx=if k then {} else nil end,path=orbPath,main=main,enter=sync,mirror=mirrorMerchant,rig=function(model,zone,animation) king,ring,tracks=model,zone,animation end,boss=bossTab,extra=extra,heart=heartTab,health=health,gui=gui,shop=shop,primary=primary,opts=petCards,scale=shopScale,bar=bar,timer=timer,collapse=collapse,meter=meter,
  barScale=barScale,fit=fit,update=update,close=dismiss,balances=balances,story=story,
	logs=logs,prev=prev,nextLog=nextLog,back=close,page=body,recap=recap,reward=resultReward,detail=hatchValue,
	panel=reveal,revealScale=revealScale,milestone=milestone,eggsTab=eggsTab,throw=function() fx={} fly(me,Vector3.zero,400,true) fx=nil end}
]], { environment = env })()
local launch = r.Vector3.new(10, 6, 0)
local impact = r.Vector3.new(80, 0, 20)
assert(
	ui.path(launch, impact, 0) == launch
		and (ui.path(launch, impact, 1) - impact).Magnitude < 0.001
		and ui.path(launch, impact, 0.5).Y > 10
)
local f = r.CFrame.new(7, 32, 1)
assert(
	ui.collapse(f, 0, 0) == f
		and math.abs(ui.collapse(f, 0, 1.09).Position.Y) < 0.001
		and ui.collapse(f, 0, 2).Position.Y < 0
)
remote.DragonUntil = clock + 300
ui.extra.refreshAlert()
assert(ui.extra.alert.Enabled)
remote.DragonUntil = 0
ui.extra.refreshAlert()
assert(not ui.extra.alert.Enabled)
print("PASS Realm I alert while locked, dragon fall and dissolve")
assert(motionGui ~= ui.gui and motionGui.Name == "VoidShop")
ui.gui.Enabled = true
clock += 12
motionGui.Enabled = false
assert(ui.gui.Enabled)
remote.Arena = r.Vector3.zero
remote.Merchant = r.Vector3.zero
local msg = remote.OnClientEvent.fire
local p = { crystals = 0, notes = 0, eggs = 0, pickaxe = false }
msg("Progress", p)
msg("Shop", 1, {})
assert(ui.shop.Visible and motionGui.Enabled)
ui.primary.Activated.fire()
assert(actions[1] == "Pickaxe")
p.pickaxe = true
clock += 1
msg("Progress", p)
msg("Notice", "Pickaxe acquired! Hold E at any crystal.")
assert(not ui.shop.Visible)
p.crystals = 20
p.wins = 4
local pages = {}
for i = 1, 6 do
	pages[i] = { day = tostring(i), text = "log " .. i }
end
msg("Shop", 2, pages)
services.GuiService.ReducedMotionEnabled = false
ui.update()
assert(ui.opts[1].portrait and ui.opts[5].portrait)
for i, option in ui.opts do
	option.inspect.Activated.fire()
	assert(viewed.preview and viewed.petId == modules.PetConfig.ForestPets[i].Id and viewed.now == modules.PetConfig.VoidOdds[i] .. "%")
end
services.GuiService.ReducedMotionEnabled = true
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
assert(ui.milestone.Text:find("4 / 30"))
for i, w in { 45, 28, 16, 8, 3 } do
	assert(ui.opts[i].chance.Text == w .. "%")
end
local vein = { Name = "VoidCrystal2", Parent = true }
services.ProximityPromptService.PromptShown.fire(vein)
assert(vein.ActionText == "Pouch full")
p.crystals = 19
p.readyAt = { ["2"] = clock + 9 }
msg("Progress", p)
assert(vein.ActionText:find("9s"))
p.crystals = 20
ui.primary.Activated.fire()
assert(actions[#actions] == "Hatch")
local clicks = #actions
clock += 1
ui.primary.Activated.fire()
assert(#actions == clicks)
p.readyAt = {}
p.crystals = 0

msg("Progress", p)
assert(vein.ActionText == "Mine crystal")
pickaxe = false
msg("Progress", p)
assert(vein.ActionText == "Equip pickaxe")
msg("Hatched", "Golden Duskmaw", "Duskmaw", "Golden", { size = "Normal", price = 0, income = 20, stored = false })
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
remote.NextSpawn = clock + 1340
ui.update()
assert(ui.bar.Visible and ui.timer.Text == "22:20" and not ui.meter.Visible)
remote.HP, remote.MaxHP, remote.Pulse, remote.Ends = 16500, 16500, clock + 7, clock + 300
ui.update()
assert(ui.bar.Visible and ui.timer.Text=="05:00" and ui.meter.Visible)
remote.Arena = r.Vector3.new(0, 0, 350)
ui.update()
assert(ui.bar.Visible and ui.health.Text:find("16500 / 16500 HP"))
remote.Arena = r.Vector3.zero
print("PASS modal cleanup preserves HP, even at landing and after idle")
-- Simulate remotes racing ahead of the attribute replication channel.
remote.BossSerial=0
msg("Spear",me,r.Vector3.zero,200,false,false,{hp=16300,max=16500,ends=remote.Ends,serial=1})
assert(ui.health.Text=="16300 / 16500 HP")
ui.update()
assert(ui.health.Text=="16300 / 16500 HP")
remote.HP,remote.BossSerial=16100,2
ui.update()
assert(ui.health.Text=="16100 / 16500 HP")
ui.extra.snapshot=nil
remote.HP=16500
print("PASS server hit paints HP immediately and older attributes cannot undo it")
local positions = {}
local spear = node()
spear.FindFirstChild = function()
	return {}
end
spear.GetDescendants = function()
	return {}
end
spear.ScaleTo = function(_, scale)
	assert(scale > 1)
end
spear.PivotTo = function(_, cf)
	table.insert(positions, cf.Position)
end
services.ReplicatedStorage.Assets.FindFirstChild = function()
	return {
		FindFirstChild = function()
			return {
				Clone = function()
					return spear
				end,
			}
		end,
	}
end
ui.throw()
assert(#positions >= 8 and #positions <= 18 and (positions[#positions] - r.Vector3.new(0, 31, 0)).Magnitude < 0.01)
assert(source:find("numberBurst(",1,true))
print("PASS visible spear trajectory, dragon target and critical damage readout")

msg("Stun", 0, 15)
ui.update()
assert(not source:find("Move closer",1,true))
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
msg("Result", { damage = 7000, hits = 30, crits = 5, won = true, earned=true,inRange=true,wins=4 })
ui.update()
assert(ui.recap.Visible and ui.reward.Text:find("4 total") and ui.reward.Text:find("+1 Dragon Win",1,true))
local item = {
	Name = "uuid",
	Value = "Duskmaw",
	IsA = function()
		return true
	end,
	GetAttribute = function()
		return nil
	end,
}
table.insert(carried, item)

p.dragon = true
p.wins=5
msg("Shop", 3, {})
assert(ui.milestone.Text:find("5 / 30"))
assert(not source:find("forgeTab", 1, true))
ui.close()
clock += 7
ui.update()
assert(not ui.recap.Visible and ui.bar.Visible and not ui.meter.Visible)
modules.PetConfig.DragonRewards = {}
modules.PetConfig.GetMoneyPerSecond = function(p)
	return p.Income
end
for i = 1, 5 do
	table.insert(
		modules.PetConfig.DragonRewards,
		{ Id = "Duskmaw", DisplayName = "Boss " .. i, Goal=({1,5,10,20,30})[i],Hearts=if i%2==0 then 1 else nil,Rarity="Divine", Tint = r.Color3.new(0.3, 0.4, 0.7), Income = i * 10 }
	)
end
modules.PetConfig.Get = function()
	return modules.PetConfig.ForestPets[1]
end
msg("Shop", 4, {})
ui.boss.Activated.fire()
assert(not ui.main.Visible and ui.extra.content.Visible and ui.extra.mode == "Rewards")
ui.heart.Activated.fire()
assert(ui.extra.content.Visible and ui.extra.mode == "Hearts")
ui.eggsTab.Activated.fire()
assert(ui.main.Visible and not ui.extra.content.Visible)
ui.close()
assert(ui.gui.Enabled and not motionGui.Enabled)
print("PASS 5 boss cards, Starheart page and restored egg page")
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
local boss, zone = node(), node()
local loc = r.CFrame.new(12, 0.21, -26)
function boss:GetPivot()
	return loc
end
function boss:PivotTo(v)
	loc = v
end
function zone:SetAttribute(k, v)
	self[k] = v
end
function zone:GetChildren()
	return {}
end
local wing = { Name = "WingUpper_L" }
ui.rig(boss, zone, { [wing] = table.create(101, r.CFrame.identity) })
services.GuiService.ReducedMotionEnabled = false
remote.HP, remote.MaxHP, remote.Pulse = 5000, 13000, clock + 20
for _ = 1, 10 do
	clock += 0.033
	ui.update()
end
assert(math.abs(loc.Position.Y - 0.21) < 0.01)
remote.HP = 4000
for _ = 1, 60 do
	clock += 0.033
	ui.update()
end
assert(loc.Position.Y > 25 and wing.Transform ~= nil and wing.Transform ~= r.CFrame.identity)
remote.Heart=r.Vector3.new(12,4,-15)
remote.LandsAt=clock+1.65
remote.HP=1560
for _=1,61 do
	clock+=.033
	ui.update()
end
assert(math.abs(loc.Position.Y-.21)<.04)
local char=me.Character
local saved=char.FindFirstChild
char.FindFirstChild=function(_,name) if name=="Rift Pickaxe" then return nil end return {Position=remote.Heart+r.Vector3.zAxis*6,Size=r.Vector3.new(2,2,1)} end
local module={Moves="Moves"}
env.script.Parent.ThrowModules.TrainCombat=module
modules.Moves=luau.load(fs.readFile("src/client/Controllers/ThrowModules/TrainCombat/Moves.luau"))()
local count=0
local set="standard"
modules[module]={
	Weapon=function() return {class=if set=="wyrm" then "standard" else set, set=set,unit=6} end,
	Attack=function(_,state)
		assert(state.follow and state.tip(0,0))
		count+=1
		state.onContact()
		state.onContact()
		return true
	end,
    Surging=function() return false end,
    Surge=function(_,state)
        local plan=state.plan()
        assert(#plan==6 and plan[1].a>0 and plan[2].a<0 and plan[6].a==0 and plan[6].hop==6.5)
        for i,step in plan do
            local side=state.side(step.a)
            assert(modules.Moves.List[step.move] and side.tip(0,0))
            assert(side.ang==math.rad(step.a))
            state.onHit(side.tip(0,0),nil,{index=i,final=i==#plan})
        end
        count+=1
        state.onDone("done")
        return true
    end,
	Kill=nop,
}
local hits=#actions
for _,id in {"standard","dual","heavy","wyrm"} do
	set=id
	for _,combo in {0,2,4} do
		clock+=3
		ui.extra.combo=combo
		input.InputBegan.fire({UserInputType=r.Enum.UserInputType.MouseButton1},false)
		assert(actions[#actions]=="Clash")
	end
end
assert(count==12 and #actions-hits==12)
ui.extra.clearCore()
char.FindFirstChild=saved
remote.LandsAt=0
print("PASS descent, Giant Egg stances, finisher moves and only one action per contact")
print("PASS grounded above 1/3 HP, takeoff and wing motion in Skyfall")
print(
	"PASS merchant UI, pickaxe, fireball arc, reveal, log archive, 5 layouts, local mining prompts, boss HUD and results, mouse, touch, F disabled, cooldown and 83 tracks"
)

-- Simulate both input modes, a failed dodge, a counter, a true six-step
-- finisher and a live round taking priority over a rehearsal.
do
	local before=#actions
	local point=r.Vector3.new(0,3,28)
	local original = char.FindFirstChild
	local mining = false
	char.FindFirstChild=function(_,name)
		if name == "Rift Pickaxe" then return mining end
		return {Position=point,Size=r.Vector3.new(2,2,1)} end
	boss.ScaleTo=nop
	boss.GetDescendants=function() return {} end
	boss.FindFirstChild=nop
	local empty={GetChildren=function() return {} end}
	local data={Void_Dragon={Clone=function() return boss end},Shards=empty,Runes=empty}
	ui.sim(data)
	local function tap()
		clock+=1
		input.TouchTapInWorld.fire(nil,false)
		ui.update()
	end
	local function advance(seconds)
		clock+=seconds
		ui.update()
	end
	remote.HP,remote.Ends,remote.NextSpawn,remote.DragonUntil=0,0,clock+800,0
	ui.update()
	ui.update()
	assert(controls["DRAGON PRACTICE"].holder.Visible)
	for _,reduce in {false,true} do
		services.GuiService.ReducedMotionEnabled=reduce
		controls["DRAGON PRACTICE"].hit.Activated.fire()
		ui.update()
		local trial=assert(ui.extra.trial)
		assert(trial.hp==1200 and ui.bar.Visible and ui.meter.Visible and not ui.timer.Visible and ui.health.Text=="1200 / 1200 HP")
		mining=true
		tap()
		assert(trial.hp==1200 and #actions==before)
		mining=false
		tap() tap() tap()
		assert(trial.hp==600 and trial.step==2 and ui.health.Text=="600 / 1200 HP")
		advance(2)
		assert(trial.mark==point)
		advance(2.2)
		assert(trial.retry and not trial.counter)
		advance(1.7)
		point=point+r.Vector3.xAxis*22
		advance(2.01)
		assert(trial.counter)
		tap()
		assert(trial.lands>clock and trial.hp==200)
		point=remote.Heart+r.Vector3.zAxis*6
		advance(1.9)
		local calls=count
		tap()
		assert(count==calls+1 and not ui.extra.trial and ui.recap.Visible)
		assert(ui.reward.Text:find("Practice only") and #actions==before)
		advance(5)
		ui.update()
	end
	controls["DRAGON PRACTICE"].hit.Activated.fire()
	ui.update()
	controls.EXIT.hit.Activated.fire()
	assert(not ui.extra.trial)
	remote.NextSpawn=clock+15
	ui.update()
	assert(not controls["DRAGON PRACTICE"].holder.Visible)
	controls["DRAGON PRACTICE"].hit.Activated.fire()
	assert(not ui.extra.trial)
	remote.NextSpawn=clock+30
	ui.update()
	controls["DRAGON PRACTICE"].hit.Activated.fire()
	ui.update()
	assert(ui.extra.trial)
	advance(28)
	assert(not ui.extra.trial and not controls["DRAGON PRACTICE"].holder.Visible and ui.timer.Visible)
	remote.NextSpawn=clock+800
	ui.update()
	controls["DRAGON PRACTICE"].hit.Activated.fire()
	ui.update()
	local near=point
	point=remote.Arena+r.Vector3.xAxis*96
	ui.update()
	assert(not ui.extra.trial)
	point=near
	ui.update()
	controls["DRAGON PRACTICE"].hit.Activated.fire()
	ui.update()
	assert(ui.extra.trial)
	remote.HP,remote.MaxHP,remote.Ends,remote.DragonUntil=16500,16500,clock+300,clock+300
	ui.update()
	assert(not ui.extra.trial and not controls["DRAGON PRACTICE"].holder.Visible and ui.timer.Text=="05:00")
	assert(ui.bar.Visible and ui.timer.Visible and ui.health.Text=="16500 / 16500 HP")
	assert(#actions==before)
	char.FindFirstChild=original
	ui.sim(nil)
	print("PASS private Dragon Echo, missed dodge, counter, rush, reduced motion, exit and real hunt priority with no remotes")
end

-- Entry queues the avatar exactly once, even before a dragon is present.
local mirrored = 0
services.RunService.RenderStepped.Connect = function()
	return { Disconnect = nop }
end
env.task.spawn = function(fn, visit)
	assert(type(fn) == "function")
	if fn == ui.mirror then
		assert(visit and visit.Name == "LocalVoidEffects")
		mirrored += 1
	end
end
remote.HP = 0
for visit = 1, 2 do
	me.RealmPreview = true
	ui.enter()
	assert(mirrored == visit and ui.gui.Enabled)
	me.RealmPreview = false
	ui.enter()
	assert(not ui.gui.Enabled and not motionGui.Enabled)
end
print("PASS avatar queued once per visit before first attack")

-- Exercise the indexed heart mesh with the same Roblox vector and matrix math.
do
	local kitSource = fs.readFile("src/shared/UIKit.luau")
	local mesh = kitSource:sub((assert(kitSource:find("local heartPoints =", 1, true))))
	local wedges = {}
	local function create(class)
		local part = {}
		if class == "WedgePart" then
			table.insert(wedges, part)
		end
		return part
	end
	local uiKit = luau.load("local UIKit = {}\n" .. mesh, {
		environment = {
			Instance = { new = create },
			CFrame = r.CFrame,
			Vector3 = r.Vector3,
			Color3 = r.Color3,
			Enum = r.Enum,
		},
	})()
	local view = uiKit.Starheart({}, r.UDim2.new(), r.UDim2.fromOffset(148, 123), 2)
	assert(view.CurrentCamera and #wedges == 100)
	for _, part in wedges do
		assert(part.Parent == view and part.Size.X > 0 and part.Size.Y > 0 and part.Size.Z > 0)
		assert(part.CFrame.Position.Magnitude < 4 and part.CFrame.RightVector.Magnitude > 0.99)
	end
	assert(source:find("UIKit.Starheart(", 1, true))
	assert(
		fs.readFile("src/client/Controllers/AnimalsInventoryController.client.luau")
			:find(".Starheart(heartCard", 1, true)
	)
	print("PASS Starheart geometry in inventory and shop", #wedges)
end
