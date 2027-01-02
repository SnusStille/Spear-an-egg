"""Run from the root of Spear-an-egg. No connections to Roblox or actual accounts."""
from pathlib import Path
import shutil,subprocess,sys,tempfile
live_snapshot = '--shop-live' in sys.argv[1:]
linked_shop = live_snapshot or '--shop' in sys.argv[1:]
src=Path(next((a for a in sys.argv[1:] if a not in ('--shop','--shop-live')), 'src'))
p="""
local now = 1800000000
local os = {time=function() return now end,clock=function() return now end}
local task={wait=function(t) now+=t end,spawn=function() end,defer=function() end}
local function copy(t)
 if type(t)~="table" then return t end
 local r={} for k,v in pairs(t) do r[k]=copy(v) end return r
end
local function warn(...) end
local function nop() end
local workspace={FindFirstChild=nop,GetAttribute=nop,GetServerTimeNow=function() return now end}
local roll=1000
local sequence={}
local Random={new=function() return {NextNumber=function() return table.remove(sequence,1) or 0.5 end,NextInteger=function(_,lo,hi) assert(lo==1 and hi==1000) return roll end} end}
local remote={}
for _,name in {"RedeemCode","IndexClaim","Feedback","SpearShop","DailyReward","Quests","HunterGuild","Achievements","LiveEventAdmin","OwnerAdmin","RealmLaunchAdmin","FeedbackAdmin","Purchase","PetInventory","ThrowSlot","EggEncounterPick","TutorialEggPick"} do
 remote[name]={IsA=function(_,kind) return kind=="RemoteFunction" end}
end
local config={SnowGate=true,WinterReady=true}
local node={FindFirstChild=nop,SetAttribute=function(self,k,v) self[k]=v end,GetAttribute=function(self,k) return self[k] or config[k] end}
local remotes={WaitForChild=function(_,key) return assert(remote[key]) end,FindFirstChild=function(_,key) return remote[key] end}
function node:WaitForChild(k) if k=="Remotes" then return remotes elseif k=="Shared" then return self else return k end end
node.Shared={ThrowConfig="ThrowConfig"}
local vectorMetatable={__unm=function(v) return v end,__add=function(v) return v end,__index={Cross=nop}}
local Vector3={new=function() return setmetatable({},vectorMetatable) end}
local Vector2=Vector3
local CFrame={new=Vector3.new,fromMatrix=Vector3.new}
local script={Parent=node}
local Instance={new=function() return table.clone(node) end}
local Enum={CreatorType={User="User"},ProductPurchaseDecision={NotProcessedYet="pending",PurchaseGranted="granted"}}
local Color3={fromRGB=function(...) return {...} end}
local db,market,players={},{},{}
local live=true
local function signal()
 local listeners={}
 return {Connect=function(self,f) table.insert(listeners,f) end,fire=function(...) for _,fn in listeners do fn(...) end end}
end
remote.GiantEggJoin={IsA=function(_,kind) return kind=="RemoteFunction" end}
remote.GiantEggAct={IsA=function(_,kind) return kind=="RemoteEvent" end,OnServerEvent=signal()}
local plr
remote.SetSetting={IsA=function() return true end,OnServerEvent=signal()}
local toast
remote.TitleUnlocked={FireClient=function(_,_,list) toast=list end}
local ids={}
function db:GetDataStore(name)
 if not ids[name] then
  local t={rows={},writes=0,reads=0}
  function t:GetAsync(k) self.reads+=1 assert(not self.failRead) return copy(self.rows[k]) end
  function t:SetAsync(k,v) assert(not self.failWrite) self.writes+=1 self.rows[k]=copy(v) end
  function t:UpdateAsync(k,cb)
   local v=cb(copy(self.rows[k]))
   if self.conflict then self.rows[k]=copy(self.conflict) v=cb(copy(self.conflict)) end
   assert(not self.failWrite)
   if v~=nil then self:SetAsync(k,v) end
   return copy(v)
  end
  ids[name]=t
 end
 return ids[name]
end
function players:GetPlayers() return {plr} end
function players:GetPlayerByUserId(id) if plr and plr.UserId==id then return plr end end
local game={CreatorType="User",CreatorId=0,GameId=10796398333}
local services={Workspace=workspace,HttpService={GenerateGUID=function() return "offline" end},ReplicatedStorage=node,DataStoreService=db,Players=players,MarketplaceService=market,RunService={IsStudio=function() return not live end}}
function game:GetService(k) return services[k] end
function game:BindToClose(f) self.close=f end
local mods={
 PowerConfig={DirectPower=true,PerHitAt=function() return 1 end},
 PlotRoam={Area=nop},PlotConfig={Tier=function() return {Slots=2} end,ReleasedMax=function() return 6 end},
 ZoneConfig={Zones={{Id="Meadow"},{Id="Forest"},{Id="Future"}}},
 PetConfig={WorldHasRealPets=function(id) return id~="Future" end,
  Get=function(id) return if id=="EmberFang" then {Id=id,WorldId="VoidedForest",Goal=1,Income=210} else {Id=id} end,GetMoneyPerSecond=function(cfg) return if cfg.Id=="Meadow_2" then 30 else 0 end,
  RiftIncome=function(_,base,bonus) return base*(1+bonus/100) end},
 MutationConfig={IsSize=nop,IsVisual=nop,Apply=function(income) return income end,ShouldAutoLock=nop},
 EconomyConfig={PlotIncomeMultiplier=function() return 1 end,Machine={MaxLevel=18},XPToNext=function() return 10 end,
  WorldUnlockPower=function(id) return if id=="Meadow" then 0 else 100 end},
 IndexConfig={LuckMultiplier=function() return 1 end,IsClaimableWorld=nop,DiscoveryCashFor=function() return 0 end},
}
local function require(k) return mods[k] or {} end
local factories={}
"""
winter=(src/'shared/PetConfig.luau').read_text()
p+='do local dict={} local PetConfig=mods.PetConfig\n'+winter[winter.index('PetConfig.WinterPets = {}'):winter.index('-- Separate collection IDs')]+"""
local oldGet,oldMoney=PetConfig.Get,PetConfig.GetMoneyPerSecond
PetConfig.Get=function(id) return dict[id] or oldGet(id) end
PetConfig.GetMoneyPerSecond=function(cfg) return cfg.MoneyPerSecond or oldMoney(cfg) end
end
"""
for name in 'Farm MutationConfig GiantEggConfig ThrowConfig ThrowMath ThrowTargeting NumberFormat SpearCatalog TitleConfig DailyRewardConfig QuestConfig HunterGuildConfig FeedbackConfig OwnerConfig ShopBindings RobuxShopConfig LuckySpinConfig VoidSpearConfig OfflineIncomeConfig TrainingBubbleConfig VipConfig ProductCatalog OwnerAuth LiveEventConfig FeedbackService AchievementService DataService ShopService AdminRewards ProgressionService AdminService PlotService TrainingService ThrowService EventsAndWorldService'.split():
 path=next(src.glob('**/'+name+'.luau'))
 p+='factories.'+name+'=function()\n'+path.read_text()+'\nend\n'
 if name=="ShopBindings":
  p+="""
game.CreatorId=mods.OwnerConfig.GetOwnerUserId()
local unlinked=factories.ShopBindings()
assert(not unlinked.PassCheckout)
for _,group in {unlinked.Products,unlinked.Passes} do
 for _,id in pairs(group) do assert(id==0) end
end
print("PASS default config all IDs unlinked, checkout disabled")
"""
  if linked_shop:
   from stilledev_shop import CATALOG, VERIFIED_IDS, NEW_ITEMS
   if live_snapshot:
    import csv
    with Path("releases/TEST-12/Shop-live.csv").open(encoding="utf-8-sig") as file:
     rows=list(csv.DictReader(file))
    snapshot={r["Nyckel"]:r for r in rows}
    assert len(rows)==len(snapshot)==len(CATALOG)
   import json
   p+="local santaIds={}\n"
   for key,uid in json.loads(Path("releases/TEST-18/Santa-IDs.json").read_text()).items():
    assert key in ("SantaEgg1","SantaEgg3","SantaEgg10","SantaEgg50") and isinstance(uid,int)
    p+=f"config.StilleProduct_{key}={uid} santaIds.{key}={uid}\n"
   p+="local catalogSnapshot={}\n"
   for kind,key,_,price,_ in CATALOG:
    identifier=VERIFIED_IDS[key]
    if live_snapshot:
     row=snapshot[key]
     assert int(row['ID'])==identifier and int(row['Grundpris i Robux'])==price
     assert row['Status vid kontroll']=='Till salu'
     assert row['Attribut i ReplicatedStorage']==f'Stille{kind}_{key}'
    p+=f"config.Stille{kind}_{key}={identifier}\n"
    p+=f"catalogSnapshot.{key}={{id={identifier}, price={price}, sale={str(live_snapshot or key not in NEW_ITEMS).lower()}}}\n"
  else:
   test=path.read_text()
   import re,itertools
   # Local-only fake IDs exercise both current handlers and retired receipt paths.
   count=itertools.count(100)
   test=re.sub(r'(\w+) = 0,',lambda m:m.group(1)+' = '+str(next(count))+',',test)
   p+="factories.ShopBindings=function()\n"+test+"\nend\n"
  p+="""
config.StilleCheckout=true
live=false
assert(not factories.ShopBindings().PassCheckout)
live=true
game.GameId=0
assert(not factories.ShopBindings().PassCheckout and factories.ShopBindings().Passes.x2Cash==0)
game.GameId=10796398333
game.CreatorId=0
assert(not factories.ShopBindings().PassCheckout and factories.ShopBindings().Products.AutoTrain==0)
game.CreatorId=mods.OwnerConfig.GetOwnerUserId()
print("PASS wrong creator, wrong universe and studio gate")
market.PromptGamePassPurchaseFinished=signal()
Enum.InfoType={GamePass="pass",Product="product"}
function market:GetDeveloperProductsAsync()
 return {GetCurrentPage=function() return {{ProductId=mods.ShopBindings.Products.Cash1}} end,IsFinished=true}
end
function market:PromptProductPurchase(user, id) self.promptedProduct=id end
local lastSim
remote.PurchaseResult={FireClient=function(_,p,kind,info) if kind=="SimPrompt" then lastSim=info.Token end end}
remote.CommunityChest={IsA=function() return true end}
remote.OfflineIncome={IsA=function() return true end}
remote.LuckySpin={IsA=function() return true end}
local owner=game.CreatorId
local prompted,paid={},{}
function market:UserOwnsGamePassAsync(uid,id) return id==mods.ShopBindings.Passes.VIP or paid[id]==true end
function market:PromptGamePassPurchase(player,id) table.insert(prompted,id) end
function market:GetProductInfoAsync(id,kind) return {IsForSale=not self.offSale,PriceInRobux=if self.missingPrice then nil else 25,Creator={CreatorTargetId=owner}} end
"""
 if name not in ('FeedbackService','AchievementService','DataService' ,'ShopService','AdminRewards','ProgressionService','AdminService','PlotService','ThrowService','EventsAndWorldService'): p+='mods.'+name+'=factories.'+name+'()\n'
p+="""
local D,P,L,realSync
local function boot(job)
 game.JobId=job
 players.PlayerAdded=signal() players.PlayerRemoving=signal()
 plr=table.clone(node) plr.UserId=101 plr.Name="Test"
 function plr:Kick() self.kicked=true end
 D=factories.DataService()
 mods.DataService=D
 realSync=D.SyncAttributes
 D.SyncAttributes=nop
 D.Init(factories.AchievementService())
 factories.ShopService().Init()
 P=D.Store L=D.SessionStore
end
local fails=0
local function check(name,good)
 print(if good then "PASS" else "FAIL",name)
 if not good then fails+=1 end
end
local function receipt(id,key,spent)
 return market.ProcessReceipt({PlayerId=101,ProductId=id,PurchaseId=key,CurrencySpent=spent})
end
local function reset() ids={} boot("A") end
reset()
local m,c=mods.ThrowMath,mods.ThrowConfig
check("meter endpoints",m.MeterValue(0)==0 and m.MeterValue(c.MeterHalfPeriod)==c.MeterMax and m.MeterValue(c.MeterHalfPeriod*2)==0)
local bounded=true
for i=0,10000 do
 local v=m.MeterValue(i/1000)
 if not (v>=0 and v<=c.MeterMax) then print("outside",i/1000,m.MeterPosition(i/1000),v) end
 bounded=bounded and v>=0 and v<=c.MeterMax
end
check("10001 meter samples",bounded)
"""
if linked_shop:
 p+=Path("scripts/shop_scenarios.luau").read_text()
else:
 p+="""
local d=D.Load(plr)
local buy=remote.Purchase.OnServerInvoke
check("catalog allowlist",#buy(plr,"Catalog").products==16)
check("unsupported purchases",not buy(plr,"Buy","VIP").ok and not buy(plr,"Buy",100).ok and not buy(plr,"Buy","Gift_AutoTrain").ok and not buy(plr,"Buy","x2Luck").ok)
check("zero receipt cannot grant",receipt(0,"pidzero")=="pending")
local cash=mods.ShopBindings.Passes.x2Cash
owner=0
check("reject foreign creator",not buy(plr,"Buy","x2Cash").ok and #prompted==0)
owner=game.CreatorId now+=4
market.offSale=true
check("refuse delisted pass",not buy(plr,"Buy","x2Cash").ok and #prompted==0)
market.offSale=false now+=4 market.missingPrice=true
check("refuse price lookup failure",not buy(plr,"Buy","x2Cash").ok and #prompted==0)
market.missingPrice=false now+=4
check("only valid prompt",buy(plr,"Buy","x2Cash").ok and prompted[1]==cash and not d.OwnedPasses["2xMoney"])
check("cooldown",not buy(plr,"Buy","x2Cash").ok and #prompted==1)
market.PromptGamePassPurchaseFinished.fire(plr,cash,true)
check("unverified event no benefit",not d.OwnedPasses["2xMoney"])
paid[cash]=true
market.PromptGamePassPurchaseFinished.fire(plr,cash,true)
check("verified pass delivered",d.OwnedPasses["2xMoney"])
now+=4
check("owned no repeat",not buy(plr,"Buy","x2Cash").ok and #prompted==1)
check("owner+nonadmins",mods.OwnerAuth.IsAdmin({UserId=mods.OwnerConfig.OWNER_USER_ID}) and not mods.OwnerAuth.IsAdmin({UserId=2}) and not mods.OwnerAuth.IsAdmin(plr))
check("pass mapping simulated",d.OwnedPasses.VIP and not d.OwnedPasses.AutoSkip)
now+=4
check("product foreign universe",not buy(plr,"Buy","Power1").ok)
now+=4
check("product prompt no grant",buy(plr,"Buy","Cash1").ok and market.promptedProduct==mods.ShopBindings.Products.Cash1 and d.Money==0)
check("real mode rejects simulation",not buy(plr,"SimConfirm","offline",true).ok)
P.failWrite=true
check("cash save pending",receipt(market.promptedProduct,"cash1")=="pending" and d.Money==200)
P.failWrite=false
check("cash saved once",receipt(market.promptedProduct,"cash1")=="granted" and P.rows["101"].Money==200)
now+=95 boot("B") d=D.Load(plr)
check("cash duplicate on restart",receipt(market.promptedProduct,"cash1")=="granted" and d.Money==200)
D.IsStudio=true
local sim=remote.Purchase.OnServerInvoke
check("studio cancel",sim(plr,"Buy","Cash1").simulated and not sim(plr,"SimConfirm",lastSim,false).ok and d.Money==200)
check("studio confirm once",sim(plr,"Buy","Cash1").simulated and sim(plr,"SimConfirm",lastSim,true).ok and not sim(plr,"SimConfirm",lastSim,true).ok and d.Money==400)
D.IsStudio=false
reset() d=D.Load(plr)
d.Money=1742 d.Power=123 d.TotalHatches=11 d.GiantEggsBroken=3 d.Level=9 d.XP=17 d.TutorialStep=6
d.Pets.u={PetId="Meadow_1",Locked=true} d.Hotbar="u" d.PlacedPets.v={x=1,z=1}
d.Quests={day=1,claimed=true} d.HunterGuild={day=1,rr=2}
players.PlayerRemoving.fire(plr)
boot("B")
d=D.Load(plr)
check("immediate reconnect other job",not plr.kicked and d.Money==1742)
now+=95 boot("C") d=D.Load(plr)
check("money/power/level/XP/tutorial",d.Money==1742 and d.Power==123 and d.Level==9 and d.XP==17 and d.TutorialStep==6)
check("pets+inventory+placed",d.Pets.u and d.Pets.u.Locked and d.Hotbar=="u" and d.PlacedPets.v.x==1)
check("egg counters",d.TotalHatches==11 and d.GiantEggsBroken==3)
check("quests+guild",d.Quests and d.Quests.claimed and d.HunterGuild and d.HunterGuild.rr==2)
d.Money=201 game.close() boot("D") d=D.Load(plr)
check("restart after BindToClose",not plr.kicked and d.Money==201)
reset() P.rows["101"]={_schema=4,Money=51,SantaEggs={"Frostpeak_1"},ProcessedPurchases={paid13=true}}
d=D.Load(plr)
check("TEST 13 profile upgrades without rerolling or losing receipts",d._schema==12 and d.Money==51
 and d.ProcessedPurchases.paid13 and #d.SantaEggs==1 and d.SantaEggs[1]=="Frostpeak_1" and not d.VoidResearch.Pickaxe and d.VoidResearch.Pearls==nil)
reset() P.rows["101"]={_schema=5,VoidResearch={Crystals={["1"]=true,["2"]=true,["3"]=true},Ready=true,Eggs=3,Wins=1,Notes={["1"]=true}}}
d=D.Load(plr)
check("TEST 14 keeps earned eggs without paying twice",d._schema==12 and d.VoidResearch.Eggs==3 and d.VoidResearch.Notes["1"] and next(d.VoidResearch.Crystals)==nil and d.VoidResearch.Wins==1)
reset() P.rows["101"]={_schema=5,VoidResearch={Crystals={["2"]=true},Ready=false}}
d=D.Load(plr)
check("TEST 14 partial hunt survives",d.VoidResearch.Crystals["2"] and d.VoidResearch.Pearls==nil)
reset() P.rows["101"]={_schema=7,Pets={dragon={PetId="EmberFang",Income=40,Size="Normal",Visual="Normal",Starheart=true},high={PetId="EmberFang",Income=999}},VoidResearch={Wins=4,Starhearts=1,Pearls=13,DragonMilestones={EmberFang=true}}}
d=D.Load(plr)
check("TEST 19 Pearl conversion preserves wins and rounds up",d.VoidResearch.Wins==4 and d.VoidResearch.Pearls==nil and d.VoidResearch.Starhearts==3 and d.VoidResearch.DragonMilestones.EmberFang)
check("retired companion baseline updated, preserves higher income",d.Pets.dragon.Income==315 and d.Pets.high.Income==999)
game.close() boot("Pearls") d=D.Load(plr)
check("no repeat conversion",d.VoidResearch.Starhearts==3 and d.Pets.dragon.Income==315)
reset() P.rows["101"]={_schema=9,Pets={bird={PetId="CinderKite",Income=12}},ProcessedPurchases={paid24=true}}
D.Load(plr) d=D.Get(plr)
check("TEST 24 pets and receipts retained with an empty fruit bag",d._schema==12 and d.Farm.Zone==1 and next(d.Farm.Fruit)==nil and d.Pets.bird.Income==12 and d.ProcessedPurchases.paid24)
reset() P.rows["101"]={_schema=10,Power=320,Pets={bird={PetId="CinderKite",Income=12,GrowthXP=800}},Farm={Zone=6,Progress=2,Fruit={["1"]=7,["3"]=4}}}
D.Load(plr) d=D.Get(plr)
check("growth and farm inventory rejoin",d.Farm.Zone==6 and d.Farm.Progress==2 and d.Farm.Fruit["1"]==7 and d.Farm.Fruit["3"]==4 and d.Pets.bird.GrowthXP==math.ceil(math.sqrt(800*8000)))
check("completed gates become mastery", d.Farm.Harvests["1"]==3 and d.Farm.Harvests["6"]==2)
reset() P.rows["101"]={_schema=12,Farm={Shell="Basic",Times={["1"]=2356},Harvests={["1"]=3}},Pets={normal={PetId="CinderKite",Income=12,GrowthXP=800}}}
d=D.Load(plr)
check("v12 retains records and does not apply growth migration twice",d.Farm.Times["1"]==2356 and d.Farm.Shell=="Basic" and d.Pets.normal.GrowthXP==800)
reset() P.rows["101"]={_schema=11,Power=48,Farm={Blooms=2,Dry=44,Harvests={["1"]=15},Giant={["1"]=50},Fruit={["1"]=5}},Pets={bob={PetId="SantaGolem",Income=100,Sunbloom=true,GrowthXP=8000}}}
d=D.Load(plr)
check("Sunbloom, mastery and giant subset survive save",d.Farm.Zone==3 and d.Farm.Blooms==2 and d.Farm.Dry==44 and d.Farm.Harvests["1"]==15 and d.Farm.Giant["1"]==5 and d.Pets.bob.Sunbloom and d.Pets.bob.Income==100)
reset() P.rows["101"]={_schema=10,Pets={old={PetId="SantaGolem",Visual="Golden",Size="Huge",Income=1,Starheart=true,GrowthXP=673},regular={PetId="Frostpeak_2",Income=99},better={PetId="SantaLobo",Income=9e18}}}
d=D.Load(plr)
check("Winter migration fixes base while preserving upgrades",d.Pets.old.Income==mods.MutationConfig.Apply(3.2e11,"Huge","Golden")*1.5 and d.Pets.old.GrowthXP==math.ceil(math.sqrt(673*8000)) and d.Pets.regular.PetId=="Frostpeak_2" and d.Pets.better.Income==9e18)
reset() P.rows["101"]={_schema=500,Money=30} D.Load(plr) D.Save(plr)
check("future data version protected",plr.kicked and P.writes==0)
reset() P.rows["101"]={ProcessedPurchases=false} D.Load(plr) D.Save(plr)
check("malformed receipt ledger protected",plr.kicked and P.writes==0)
reset() P.GetAsync=function() players.PlayerRemoving.fire(plr) return {Money=99} end
check("disconnect during load",D.Load(plr)==nil and D.Profiles[plr]==nil and not D.Meta[plr] and P.writes==0 and L.rows["101"].ts==0)
reset() d=D.Load(plr)
do
 local other=table.clone(node) other.Name="Rejoin" other.UserId=101 function other:Kick() self.kicked=true end
 services.HttpService.GenerateGUID=function() return "rejoin" end
 D.Load(other)
 check("same server connection cannot steal active lock",other.kicked and P.reads==1 and not D.Get(other))
 services.HttpService.GenerateGUID=function() return "offline" end
 check("independent limiters",D.Allow(plr,"A",1,1) and not D.Allow(plr,"A",1,1) and D.Allow(plr,"B",1,1))
 now+=1 check("limiter replenishes",D.Allow(plr,"A",1,1))
end
reset() P.failRead=true D.Load(plr) D.Save(plr)
check("failed read never overwrites",plr.kicked and P.reads==4 and P.writes==0)
reset() L.rows["101"]={job="busy",ts=now} D.Load(plr) D.Save(plr)
check("busy session",plr.kicked and P.writes==0 and P.reads==0)
reset() L.failWrite=true D.Load(plr)
check("uncommitted lock not accepted",plr.kicked and P.reads==0)
reset() L.conflict={job="busy",ts=now} D.Load(plr)
check("lock retry conflict",plr.kicked and P.reads==0)
reset() d=D.Load(plr) L.rows["101"]={job="other",ts=now}
D.Save(plr)
check("lost session stops save",P.writes==0)
reset() P.rows["101"]="invalid" D.Load(plr) D.Save(plr)
check("reject invalid stored data",plr.kicked and P.writes==0)
reset() d=D.Load(plr)
check("unknown product",receipt(-1,"unknown")=="pending")
local bubble=mods.ProductCatalog.Get("TrainX50").Id
check("duplicate receipt memory",receipt(bubble,"a",19)=="granted" and receipt(bubble,"a",19)=="granted" and d.TrainBubbleCredit==1)
now+=95 boot("B") d=D.Load(plr)
check("duplicate receipt after reload",receipt(bubble,"a")=="granted" and d.TrainBubbleCredit==1)
check("confirmed support counted once across reconnect",d.TotalRobuxSpent==19)
P.failWrite=true
check("failed receipt save returns pending",receipt(bubble,"b")=="pending")
check("retry during outage returns pending",receipt(bubble,"b")=="pending")
P.failWrite=false
check("retry after recovery persists once",receipt(bubble,"b")=="granted" and d.TrainBubbleCredit==2 and P.rows["101"].TrainBubbleCredit==2)
reset() P.failRead=true D.Load(plr)
check("receipt during poisoned profile",receipt(bubble,"bad")=="pending" and P.writes==0)
reset() d=D.Load(plr)
local n=0
local oldGuid=services.HttpService.GenerateGUID
local issued=0
services.HttpService.GenerateGUID=function() issued+=1 return "test"..issued end
for _,i in mods.ProductCatalog.Items do
 local decision="n/a"
 if not i.Pass and i.Id>0 then
  n+=1
  local beforeGrant={d.SpinTickets,d.TrainBubbleCredit,d.LuckCharges,d.Money,d.Power,d.Boosts.Power,issued,#d.SantaEggs}
  local id="order"..n
  decision=receipt(i.Id,id)
  if decision=="granted" then
   local before={d.SpinTickets,d.TrainBubbleCredit,d.LuckCharges,d.VoidPaid}
   local r=receipt(i.Id,id)
   local same=r=="granted" and P.rows["101"].ProcessedPurchases[id]
   if i.Kind=="Cash" then same=same and d.Money==beforeGrant[4]+math.max(beforeGrant[4],2500)*i.Pct
   elseif i.Kind=="Power" then same=same and d.Power==beforeGrant[5]+math.floor(math.max(beforeGrant[5],25)*i.Pct)
   elseif i.Kind=="Exclusive" then
    local pet=d.Pets["test"..issued]
    same=same and issued==beforeGrant[7]+1 and pet.PetId==i.PetId and pet.Locked and pet.Bonus==i.Bonus and pet.Income==4*(1+i.Bonus/100)
   elseif i.Key=="TrainingPotion" then same=same and d.Boosts.Power==beforeGrant[6]+900
   elseif i.Kind=="SantaEgg" then same=same and #d.SantaEggs==beforeGrant[8]+i.Count
   elseif i.Kind=="Spin" then same=same and d.SpinTickets==beforeGrant[1]+i.Spins
   elseif i.Kind=="TrainBubble" then same=same and d.TrainBubbleCredit==beforeGrant[2]+1
   elseif i.Kind=="AutoTrain" then same=same and d.OwnedPasses.AutoTrain==true
   else same=same and d.LuckCharges==beforeGrant[3]+i.Count end
   for j,v in {d.SpinTickets,d.TrainBubbleCredit,d.LuckCharges,d.VoidPaid} do same=same and v==before[j] end
   check("receipt persisted + repeat "..i.Key,same)
  end
 end
 print("ITEM",i.Key,i.Kind,i.Id,i.Robux,i.Random==true,i.Retired==true,decision)
end
do
 local exclusive=mods.ProductCatalog.Get("Exclusive_Rift_6")
 local pet=d.Pets.test4
 check("four separate exclusives delivered",pet and issued==4 and pet.PetId==exclusive.PetId and pet.Income==52)
 local regular=D.AddPet(plr,"Meadow_2","Normal","Normal")
 check("best non-exclusive updates exclusives",pet.Income==390 and d.Pets.test1.Income==75 and plr.RiftRefIncome==30)
 D.RemovePet(plr,regular.Uid)
 check("selling the reference pet recomputes income",pet.Income==52 and plr.RiftRefIncome==4)
 now+=95 boot("B") d=D.Load(plr)
 check("exclusive rejoin",d.Pets.test4 and d.Pets.test4.Income==52 and d.Pets.test4.Locked)
 local purchase=remote.Purchase.OnServerInvoke
 for _,key in {"AutoTrain","AutoSkip"} do
  local id=mods.ProductCatalog.Get(key).Id
  now+=5
  check("verified prompt "..key,purchase(plr,"Buy",key).ok and prompted[#prompted]==id)
  paid[id]=true
  market.PromptGamePassPurchaseFinished.fire(plr,id,true)
  check("pass benefit "..key,d.OwnedPasses[key]==true)
  paid[id]=nil
 end
 D.IsStudio=true
 check("training boost once",purchase(plr,"Buy","TrainingPotion").ok and purchase(plr,"SimConfirm",lastSim,true).ok and d.Boosts.Power==1800)
 d.Boosts.Power=86000
 check("reject full potion timer",not purchase(plr,"Buy","TrainingPotion").ok)
 D.IsStudio=false
end
services.HttpService.GenerateGUID=oldGuid
reset() d=D.Load(plr)
mods.PetConfig={WorldHasRealPets=mods.PetConfig.WorldHasRealPets,List={{Id="Meadow_1",DisplayName="Mouse"}},Get=function() return {DisplayName="Mouse"} end,GetMoneyPerSecond=function() return 4 end}
mods.MutationConfig={IsSize=nop,IsVisual=nop,Apply=function(income) return income end,ShouldAutoLock=nop}
reset() d=D.Load(plr)
mods.PlotSpot={Return=function(plot) return plot.Spawn end}
mods.PlotService=factories.PlotService()
mods.ThrowService=factories.ThrowService()
mods.PlotService.Init() mods.ThrowService.Init()
mods.AdminRewards=factories.AdminRewards()
mods.CommunityChestConfig={GroupId=5,Cash=5000,PetPool={"Meadow_1"}}
services.GroupService={GetGroupsAsync=function() return {} end}
local progression=factories.ProgressionService()
progression.Init()
local panel=factories.AdminService()
panel.Init(mods.AdminRewards)
services.TextService={}
factories.FeedbackService().Init()
for _,key in {"LiveEventAdmin","OwnerAdmin","RealmLaunchAdmin","FeedbackAdmin"} do
 check("non-admin denied "..key,remote[key].OnServerInvoke(plr,"state").reason=="Not authorized")
end
local emil={UserId=assert(next(mods.OwnerAuth.ADMIN_USER_IDS)),Name="prinsenEmil"}
check("one explicit administrator",next(mods.OwnerAuth.ADMIN_USER_IDS,emil.UserId)==nil)
check("Emil has admin only",mods.OwnerAuth.IsAdmin(emil) and not mods.OwnerAuth.IsOwner(emil))
check("admin panel open for Emil",remote.LiveEventAdmin.OnServerInvoke(emil,"servers").ok)
check("name cannot grant admin",not mods.OwnerAuth.IsAdmin({UserId=2,Name="prinsenEmil"}))
check("admin status",remote.LiveEventAdmin.OnServerInvoke({UserId=mods.OwnerConfig.OWNER_USER_ID},"servers").ok)
do
 local reply,kind
 remote.TrainingBubble={IsA=function(_,t) return t=="RemoteEvent" end,OnServerEvent=signal(),
  FireClient=function(_,p,k,payload) assert(p==plr) kind,reply=k,payload end}
 local train=factories.TrainingService()
 train.Init()
 local function bubble(expires)
  train.Bubbles[plr]={id="bubble",mult=3,duration=15,tier="X3",expires=expires}
 end
 local event=remote.TrainingBubble.OnServerEvent
 plr.IsTraining=true
 bubble(now-1)
 event.fire(plr,"claim","bubble")
 check("expired training boost",not train.ActiveMult[plr] and kind=="rejected")
 bubble(now+3)
 event.fire(plr,"claim","other")
 check("wrong training id ignored",not train.ActiveMult[plr])
 event.fire(plr,"claim","bubble")
 check("timed training payload",kind=="claimed" and reply.Id=="bubble" and reply.Mult==3 and reply.Duration==15 and reply.Tier=="X3")
 local first=train.ActiveMult[plr]
 event.fire(plr,"claim","bubble")
 check("training replay refused",first.mult==3 and train.ActiveMult[plr]==first)
 plr.IsTraining=false
 bubble(now+3)
 event.fire(plr,"claim","bubble")
 check("no training boost after leaving",kind=="rejected" and train.ActiveMult[plr]==first)
end
local claim=remote.ThrowSlot.OnServerInvoke
local a=claim(plr,"Claim",0)
local second=table.clone(node) second.UserId=102 second.Name="Second"
D.Load(second)
local b=claim(second,"Claim",0)
check("slot rejects nonfinite input",claim(plr,"Claim",0/0)==nil and claim(plr,"Claim",math.huge)==nil)
check("slot rejects unloaded user",claim({},"Claim",0)==nil)
check("two simulated players get separate slots",math.abs(a-b)>=6)
local opt={HatchId="h1",PetId="Meadow_1",Mutation={Size="Normal",Visual="Normal"}}
mods.ThrowService.PendingThrows[plr]={token="test",options={opt},defaultIndex=1}
check("invalid hatch input preserves pending token",not remote.EggEncounterPick.OnServerInvoke(plr,"test",0/0).ok and not remote.EggEncounterPick.OnServerInvoke(plr,"test",2).ok)
check("hatch + tutorial",remote.EggEncounterPick.OnServerInvoke(plr,"test",1).ok and d.Pets.h1 and d.TutorialStep==2)
check("one hatch per pick",not remote.TutorialEggPick.OnServerInvoke(plr,"test",1).ok and d.TotalHatches==1)
local inv=remote.PetInventory.OnServerInvoke
do
 local prior=plr.RealmPreview
 plr.RealmPreview=true
 check("base cannot bypass return gate",inv(plr,"Base",999).reason=="busy")
 plr.RealmPreview=prior
 local previous,original=plr.Character,mods.PlotService.Assigned[plr]
 local landed
 plr.Character={FindFirstChild=function() return {} end,FindFirstChildOfClass=function() return {Health=100} end,PivotTo=function(_,cf) landed=cf end}
 local plot=table.clone(node)
 plot.Spawn="home"
 plot.OwnerUserId=plr.UserId+1
 mods.PlotService.Assigned[plr]=plot
 check("base rejects another plot",not inv(plr,"Base","elsewhere").ok and not landed)
 plot.OwnerUserId=plr.UserId
 check("base server-owned destination",inv(plr,"Base","elsewhere").ok and landed=="home")
 check("base cooldown",not inv(plr,"Base").ok)
 plr.Character,mods.PlotService.Assigned[plr]=previous,original
end
check("unowned hotbar tool",inv(plr,"SetHotbar",{"@pickaxe","h1","h1"}).ok and d.Hotbar=="h1")
d.VoidResearch.Pickaxe=true
check("hotbar tool between pets",inv(plr,"SetHotbar",{"h1","@pickaxe","@pickaxe"}).ok and d.Hotbar=="h1,@pickaxe" and plr.HotbarCustom)
check("drag tool back to bag",inv(plr,"SetHotbar",{"h1","h1"}).ok and d.Hotbar=="h1")
check("locked pet retained",inv(plr,"Lock","h1",true).ok and not inv(plr,"Sell","h1").ok and d.Money==0)
inv(plr,"Lock","h1",false)
local sold=inv(plr,"SellMany",{"h1","h1"},true)
check("single payout",sold.count==1 and d.Money==100 and not d.Pets.h1)
do
 check("sold pet removed from hotbar",d.Hotbar=="")
 mods.PlotService.Assigned[plr]=table.clone(node)
 local money=d.Money
 for i=1,3 do d.Pets["test"..i]={PetId="Meadow_1",Income=i,Locked=false} end
 check("reject NaN plot coordinates",not mods.PlotService.PlacePetAt(plr,"test1",0/0,0,0))
 check("best two fill two slots",inv(plr,"EquipBest").placed==2 and d.PlacedPets.test2 and d.PlacedPets.test3 and not d.PlacedPets.test1)
 check("arrange stable",inv(plr,"EquipBest").placed==0)
 check("inventory PickUp spelling",inv(plr,"PickUp","test2").ok and not d.PlacedPets.test2)
 check("unequip all",inv(plr,"UnequipAll").ok and not next(d.PlacedPets))
 check("confirm sale",inv(plr,"Sell","test3",false).needConfirm and d.Pets.test3~=nil)
 check("sale reply matches payout",inv(plr,"Sell","test3",true).price==75 and d.Money==money+75 and not inv(plr,"Sell","test3",true).ok)
 for i=1,200 do d.Pets["batch"..i]={PetId="Meadow_1",Income=1} end
 local syncs=0 D.SyncAttributes=function() syncs+=1 end
 local sell=inv(plr,"SellAll",true)
 check("202 pet batch single recompute",sell.count==202 and sell.total==5075 and syncs<=2 and not next(d.Pets))
 D.SyncAttributes=nop d.Money=money
 mods.PlotService.Assigned[plr]=nil
end
do
 local fallback={HatchId="fresh",PetId="Meadow_1",Mutation={Size="Normal",Visual="Normal"}}
 mods.ThrowService.PendingThrows[plr]={token="again",options={fallback},defaultIndex=1}
 mods.ThrowService.Settle(plr)
 mods.ThrowService.Settle(plr)
 check("respawn settles once and frees slot",d.TotalHatches==2 and d.Pets.fresh and mods.ThrowService.Slots[plr]==nil)
end
local admin={UserId=mods.OwnerConfig.OWNER_USER_ID}
local liveAdmin=remote.LiveEventAdmin.OnServerInvoke
local a=liveAdmin(admin,"boosts",{seconds=3,luck=7,money=3,xp=4})
check("live boost confirmed",a.ok and a.servers[1].v==a.v and a.servers[1].at==now and D.ComputeLuck(plr)==7 and D.EventBoosts.Money==3 and D.EventBoosts.XP==4)
now+=4
check("blizzard",liveAdmin(admin,"snow",{op="start"}).ok and D.ComputeLuck(plr)==2 and D.EventBoosts.XP==1)
check("blizzard off",liveAdmin(admin,"snow",{op="disable"}).ok and D.ComputeLuck(plr)==1)
check("event delay",liveAdmin(admin,"start",{delayMinutes=3}).state.startAt==now+180)
check("event stop",liveAdmin(admin,"stop").ok)
local old=d.SpinTickets
check("server reward",liveAdmin(admin,"reward",{spins=2,minutes=1}).ok and d.SpinTickets==old+2)
panel.OnLoaded(plr)
check("server reward once",d.SpinTickets==old+2 and not liveAdmin(admin,"reward",{spins=2,minutes=1}).ok)
local grant=remote.OwnerAdmin.OnServerInvoke
check("gift catalog",#grant(admin,"catalog").rewards==5)
check("lookup",grant(admin,"lookup",{query="@Test"}).UserId==plr.UserId)
check("unknown action denied",not grant(admin,"missing").ok and not liveAdmin(admin,"other").ok)
check("no global",not grant(admin,"grant",{scope="global",reward="money",qty=1}).ok)
check("cap spins",not grant(admin,"grant",{scope="server",reward="spins",qty=11}).ok)
local pre=d.Money
check("grant money",grant(admin,"grant",{scope="player",userId=plr.UserId,reward="money",qty=17}).ok and d.Money==pre+17)
check("grant power",grant(admin,"grant",{scope="server",reward="power",qty=33}).ok and d.Power>=33)
check("pet gift",grant(admin,"grant",{scope="server",reward="pet:Meadow_1",qty=1}).ok and d.Pets.offline)
check("duplicate server UID cannot replace pet",not D.AddPet(plr,"Meadow_1","Normal","Normal",{Uid="offline"}))
services.HttpService.GenerateGUID=function() issued+=1 return "other"..issued end
local realm=remote.RealmLaunchAdmin.OnServerInvoke
check("pause resume",realm(admin,"pause",{on=true}).s.paused and realm(admin,"pause",{on=false}).open)
check("realm server",realm(admin,"check").ping==realm(admin,"servers").list.new[1].ping and not realm(plr,"trip").ok)
local chest=remote.CommunityChest.OnServerInvoke
do
 local prev=workspace.FindFirstChild
 local ticket=d.SpinTickets or 0
 mods.CommunityChestConfig.GroupId=0
 local distance=35
 workspace.FindFirstChild=function(self,name) if name=="ChestPad" then return {Position=0} end return self end
 plr.Character={FindFirstChild=function()return {Position=setmetatable({},{__sub=function() return {Magnitude=distance} end})} end,FindFirstChildOfClass=function() return {Health=100} end}
 check("FREE rejects distant player",not chest(plr,"Dispatch").ok and not d.VoidResearch.ExpeditionGift)
 distance=3
 check("FREE gives exactly one spin",chest(plr,"Dispatch").ok and not chest(plr,"Dispatch").ok and d.SpinTickets==ticket+1 and d.VoidResearch.ExpeditionGift)
 plr.Character=nil
 workspace.FindFirstChild=prev
 mods.CommunityChestConfig.GroupId=5
 now+=2
end
check("non-member",chest(plr,"Claim").reason=="notMember" and d.Money==pre+17)
services.GroupService.GetGroupsAsync=function() return {{Id=5}} end
now+=2
check("community reward once",chest(plr,"State").member and chest(plr,"Claim").ok and not chest(plr,"Claim").ok and d.Money==pre+5017)
local purchase=remote.Purchase.OnServerInvoke
print("OBS","Purchase.Buy",purchase(plr,"Buy","AutoTrain").reason)
print("OBS","Purchase.Catalog size",#purchase(plr,"Catalog").products)
reset() d=D.Load(plr)
do
 factories.ProgressionService().Init()
 local spin=remote.LuckySpin.OnServerInvoke
 mods.PowerConfig.ForTrainingSeconds=function(level,seconds) return level*seconds end
 local state=spin(plr,"State")
 check("Free Spin matches UI",state.SpinsEnabled and not state.PaidEnabled and state.FreeAt==0)
 d.SpinTickets=1
 local result=spin(plr,"Spin")
 check("free first and 24 hour timer",result.ok and result.UsedFree and d.SpinFreeAt==now+86400 and d.SpinTickets>=1)
 d.SpinTickets=0
 check("no repeat within 24 hours",not spin(plr,"Spin").ok)
 local claim=remote.OfflineIncome.OnServerInvoke
 check("no free cash on a fresh save",not claim(plr,"State").pending and not claim(plr,"Claim").ok)
 reset()
 P.rows["101"]={LastLeaveAt=now-120,PlacedPets={u=true},Pets={u={PetId="Meadow_2",Income=100}},Boosts={Money=300}}
 d=D.Load(plr)
 factories.ProgressionService().Init()
 claim=remote.OfflineIncome.OnServerInvoke
 local pending=claim(plr,"State").pending
 -- The fixture owns permanent double cash. The temporary money boost must not stack here.
 check("offline uses permanent rate and server time",pending and pending.amount==960 and plr.OfflinePending==pending.id)
 check("invalid claims never pay",not claim(plr,"Claim","x").ok and not claim(plr,"Double",pending.id).ok and d.Money==0)
 check("cash pays once",claim(plr,"Claim",pending.id).ok and not claim(plr,"Claim",pending.id).ok and d.Money==960 and d.OfflineBank==0 and not plr.OfflinePending)
 check("saved claimed balance",D.Save(plr) and P.rows["101"].OfflineBank==0 and P.rows["101"].Money==960)
 reset()
 P.rows["101"]={LastLeaveAt=now-999999,OfflineBank=75,PlacedPets={u=true},Pets={u={PetId="Meadow_2",Income=100}}}
 d=D.Load(plr)
 check("48 hour cap plus unclaimed balance",d.OfflineBank==75+8*172800)
 reset() d=D.Load(plr)
end
local delayed={}
task.delay=function(t,f) delayed[t]=f end
workspace.GetServerTimeNow=os.time
services.HttpService.JSONEncode=function(_,t) return t end
vectorMetatable.__sub=function() return {Magnitude=5} end
local health={Health=100}
plr.Character={FindFirstChild=function() return {Position=Vector3.new()} end,FindFirstChildOfClass=function() return health end}
CFrame.lookAt=Vector3.new
local cfg=mods.GiantEggConfig
check("synchronized 5min clock",cfg.Next(301)==299 and cfg.Next(300)==300 and cfg.WorldOf(1)~=cfg.WorldOf(2))
check("gold at tenth",cfg.Roll(.02,9)==3 and cfg.Roll(.9999,9)==4 and cfg.Roll(.01,8)==1)
local strikes={last=-100,tokens=5,refill=0,since=0,charge=0}
check("forged finisher denied",not cfg.Strike(strikes,"finish",0) and not cfg.Strike(strikes,"f",0) and not cfg.Strike(strikes,"perfect",0))
for i=1,12 do assert(cfg.Strike(strikes,"a",i)==(if i%3==0 then "accent" else "hit")) end
check("rush consumes 12 charges",not cfg.Strike(strikes,"rush",12.1) and strikes.charge==0 and not cfg.Strike(strikes,"f",12.2))
for i=1,5 do assert(cfg.Strike(strikes,"r",12+i*.2)=="rush") end
check("one finisher per rush",cfg.Strike(strikes,"f",13.5)=="finish" and not cfg.Strike(strikes,"f",14))
local realMaxHP=cfg.MaxHP
cfg.Damage=function() return 1,false end cfg.MaxHP=function() return 100 end
cfg.Fall=3
mods.ProgressionService={TrackProgress=nop}
mods.PetConfig.GetWorldPets=function(world) return {{Id=world.."_1",DisplayName="Mouse"}} end
mods.PetConfig.Rescues={{Id="CinderKite",DisplayName="Cinder Kite",Goal=3},{Id="AuroraFawn",DisplayName="Aurora Fawn",Goal=8}}
mods.RarityRatingConfig={Chances=function(world) return {[world.."_1"]=1} end}
services.HttpService.GenerateGUID=function() issued+=1 return "pet"..issued end
local world=factories.EventsAndWorldService()
world.Init()
do
 local count={Standard=0,Ember=0,Aurora=0}
 for i=1,1000 do count[cfg.FormOf(i)]+=1 end
 check("form schedule over 1000 cycles",count.Standard==600 and count.Ember==300 and count.Aurora==100)
end
check("clock starts enabled",world.Scheduled and node.GiantEggSchedule)
world.SetEggSchedule(false)
check("admin disables clock",not world.Scheduled and not node.GiantEggSchedule)
local egg=world.SpawnGiantEgg("Celestial")
check("giant egg fall",type(egg.id)=="number" and node.GiantEgg.phase=="fall" and node.GiantEgg.landAt==now+3 and not remote.GiantEggJoin.OnServerInvoke(plr).ok)
now+=3 delayed[3]()
local joined=remote.GiantEggJoin.OnServerInvoke(plr)
check("giant egg joined",joined.ok and joined.at and joined.n==0 and plr.GiantEggFight==egg.id and node.GiantEgg.phase=="fight")
health.Health=0
remote.GiantEggAct.OnServerEvent.fire(plr,"hit","hit")
check("dead player cannot deal damage",egg.hp==100)
health.Health=100
d.GiantEggGoldIn=1
remote.GiantEggAct.OnServerEvent.fire(plr,"hit","hit")
remote.GiantEggAct.OnServerEvent.fire(plr,"hit","hit")
check("giant egg hit cooldown",world.EggState.hp==99)
check("giant egg hp",node.GiantEggHP==99 and not world.SpawnGiantEgg())
now+=1
egg.hp=1
local broken=d.GiantEggsBroken
remote.GiantEggAct.OnServerEvent.fire(plr,"hit","hit")
check("giant egg burst",node.GiantEgg.phase=="burst" and d.GiantEggsBroken==broken+1)
remote.GiantEggAct.OnServerEvent.fire(plr,"hit","hit")
check("gold resets and no world bypass",d.GiantEggsBroken==1 and d.GiantEggGoldIn==10 and d.DiscoveredPets.Meadow_1 and not d.DiscoveredPets.Celestial_1)
delayed[6]()
check("giant egg cleanup",node.GiantEgg==nil and plr.GiantEggFight==nil)
local escaping=world.SpawnGiantEgg()
now+=3 delayed[3]()
remote.GiantEggJoin.OnServerInvoke(plr)
local limit=escaping.endAt-escaping.landAt
now+=limit delayed[3+limit]()
check("timeout no reward",node.GiantEgg.phase=="gone" and d.GiantEggsBroken==broken+1)
delayed[cfg.Gone]()
-- Share the same event state across twelve simulated profiles. Advance the
-- test clock explicitly, including the stale timeout from the previous egg.
do
 cfg.MaxHP=realMaxHP
 local team={plr}
 for id=102,112 do
  local p=table.clone(node)
  p.UserId=id p.Name="Guest"..id p.Character=table.clone(plr.Character)
  assert(D.Load(p))
  table.insert(team,p)
 end
 D.Get(team[2]).UnlockedWorlds.Forest=true
 local join=remote.GiantEggJoin.OnServerInvoke
 local act=remote.GiantEggAct.OnServerEvent.fire
 local clean=true
 for iteration=1,9 do
  now+=300
  local current=world.SpawnGiantEgg("Celestial")
  local expire=delayed[current.endAt-current.landAt+3]
  now+=3 delayed[3]()
  local slots={}
  for i=1,#cfg.Slots do
   local p=team[i]
   assert(join(p).ok)
   local slot=current.players[p].slot
   assert(not slots[slot]) slots[slot]=true
  end
  assert(not join(team[12]).ok)
  act(team[11],"leave")
  assert(join(team[12]).ok)
  act(team[1],"hit","s")
  assert(current.maxHp==68000)
  act(team[2],"hit","s")
  assert(current.maxHp==97000)
  act(team[3],"hit","s")
  team[3].Character=table.clone(team[3].Character)
  act(team[4],"hit","s")
  act(team[4],"leave")
  act(team[5],"hit","s")
  vectorMetatable.__sub=function() return {Magnitude=99} end
  local savedHP=current.hp
  now+=1 act(team[5],"hit","s")
  assert(current.hp==savedHP)
  team[5].Character=nil
  vectorMetatable.__sub=function() return {Magnitude=5} end
  current.hp=1
  act(plr,"hit","s")
  act(team[2],"hit","s")
  expire()
  assert(current.phase=="burst")
  team[5].Character=table.clone(plr.Character)
  now+=cfg.After delayed[cfg.After]()
  clean=clean and next(current.players)==nil and not node.GiantEgg and not node.GiantEggHP
  for _,p in team do clean=clean and not p.GiantEggFight end
 end
 check("9 rescues with 12 profiles, unique slots and cleanup",clean)
 local partner=D.Get(team[2])
 check("two participants earn once each in their own biome",d.GiantEggsBroken==10 and partner.GiantEggsBroken==9 and partner.DiscoveredPets.Forest_1 and not d.DiscoveredPets.Forest_1)
 local excluded=true
 for i=3,#team do excluded=excluded and D.Get(team[i]).GiantEggsBroken==0 end
 check("no event payout to spectators, leavers or replaced characters",excluded)
 for _,profile in {d,partner} do
  local count={CinderKite=0,AuroraFawn=0}
  for _,pet in profile.Pets do
   if count[pet.PetId] then
    assert(pet.Locked)
    count[pet.PetId]+=1
   end
  end
  check("each milestone pet is locked and unique after repeat wins",count.CinderKite==1 and count.AuroraFawn==1)
 end
 now+=300
 local current=world.SpawnGiantEgg()
 now+=3 delayed[3]()
 assert(join(plr).ok and current.players[plr])
end
players.PlayerRemoving.fire(plr)
check("giant egg clears player on disconnect",world.EggState.players[plr]==nil)
-- End-to-end remote checks with the UI argument order and in-memory profile store.
do
 reset()
 P.rows["101"]={_schema=2,Power=100,Settings={ShowMyPets=0,ShowOtherPets=1,ThrowTarget=3,
  AutoSkipOn=1,SfxVolume=3,MusicVolume="bad",StilleRole="Owner"},TotalHatches=10,TotalThrows=99,
  EquippedSpearId="Starpiercer_Owner",OwnedSpears={Master_Spear=true,Starpiercer_Owner=true},
  AchState={eq="Hatch10",a={Hatch10={s="ready",p=10,g=10},Owner={s="claimed",p=1,g=1}}}}
 D.SyncAttributes=realSync
 d=D.Load(plr)
 local function initProgression()
  mods.ThrowService=factories.ThrowService()
  progression=factories.ProgressionService()
  progression.Init()
 end
 initProgression()
 check("schema 12 initializes research and sealed eggs",d._schema==12 and d.VoidResearch.Eggs==0 and next(d.VoidResearch.Notes)==nil and #d.SantaEggs==0 and plr.ShowMyPets==false and plr.ShowOtherPets==true)
 check("bad audio and target restored to safe defaults",plr.MusicVolume==1 and plr.SfxVolume==1 and plr.ThrowTarget==0)
 check("private attributes cannot be set by old preferences",plr.StilleRole==nil and plr.AutoSkipOn==false)
 check("old exclusive spear cannot stay equipped",plr.EquippedSpearId=="Master_Spear")
 local set=remote.SetSetting.OnServerEvent.fire
 set(plr,"ThrowTarget",2)
 check("valid world accepted",plr.ThrowTarget==2)
 for _,value in {1.5,0/0,math.huge,"1",-1,3,false} do set(plr,"ThrowTarget",value) end
 check("invalid target ignored",plr.ThrowTarget==2 and d.Settings.ThrowTarget==2)
 set(plr,"Music",0.35) set(plr,"Sound",0)
 set(plr,"Music",0/0) set(plr,"Sound","1")
 set(plr,"ShowOtherPets",0) set(plr,"PadVibration",0)
 set(plr,"PerfAuto",0.5) set(plr,"PerformanceMode",0) set(plr,"PerfAuto",1)
 check("audio slider aliases and malformed values",plr.MusicVolume==0.35 and plr.SfxVolume==0)
 check("mobile hint and explicit override",plr.PerfAuto=="M" and plr.PerfSet and plr.PerformanceMode==false)
 set(plr,"AutoSkip",1) set(plr,"AutoSkipOn",1) set(plr,"AutoTrainOn",1) set(plr,"StilleRole","Owner")
 check("settings cannot bypass pass or role gates",not plr.AutoSkipOn and not plr.AutoTrainOn and not plr.StilleRole)
 local ach=remote.Achievements.OnServerInvoke
 check("legacy achievement becomes equippable without notification",plr.Title=="Collector" and table.find(plr.AchState.t,"Collector") and not toast)
 check("unearned and staff titles denied",not ach(plr,"Equip","Thrower").ok and not ach(plr,"Equip","Owner").ok and not plr.AchState.a.Owner)
 d.TotalThrows+=1
 progression.TrackProgress(plr,"throw")
 check("title unlocked exactly at goal",plr.AchievementsClaimable==1 and toast and toast[1]=="Thrower")
 toast=nil
 check("equip using title name",ach(plr,"Equip","Thrower").ok and plr.Title=="Thrower" and plr.AchState.eq=="Thrower")
 check("seen clears notification",ach(plr,"Seen").ok and plr.AchievementsClaimable==0 and not toast)
 check("look and walk",ach(plr,"Look","Classic").ok and ach(plr,"Walk","Off").ok and not ach(plr,"Face","unknown").ok)
 d.VoidResearch.ExpeditionGift=true
 d.TotalPerfectThrows=25
 D.SyncAttributes(plr)
 check("FREE attribute synced",plr.ExpeditionGift)
 check("Farm title progression starts locked",plr.AchState.a.Farm5.s=="locked" and plr.AchState.a.Farm29.s=="locked" and plr.AchState.a.Growth8K.s=="locked")
 d.Farm.Zone=5
 D.SyncAttributes(plr)
 check("Farm title milestone 5",plr.AchState.a.Farm5.s=="claimed" and plr.AchState.a.Farm29.s=="locked")
 d.Farm.Zone=29
 for i in mods.Farm.Crops do d.Farm.Harvests[tostring(i)]=mods.Farm.Need(i) end
 D.Achievements.Sync(plr,d)
 check("all 29 mastered grant Sunkeeper",table.find(plr.AchState.t,"Sunkeeper")~=nil)
 d.Pets.farmFixture={GrowthXP=8000}
 D.Achievements.Sync(plr,d)
 d.Pets.farmFixture=nil
 D.Achievements.Sync(plr,d)
 check("Farm awards retained after pet leaves",plr.AchState.a.Farm29.s=="claimed" and plr.AchState.a.Growth8K.s=="claimed" and table.find(plr.AchState.t,"GentleGiant"))
 check("perfect throw title",plr.AchState.a.Perfect25.s=="claimed")
 D.AddBoost(plr,"Power",60)
 check("boost end matches HUD",plr.BoostEnd_Power==now+60 and plr.BoostPowerLeft==60)
 players.PlayerRemoving.fire(plr)
 boot("B") D.SyncAttributes=realSync d=D.Load(plr)
 initProgression()
 check("FREE gift survives reconnect",plr.ExpeditionGift and d.VoidResearch.ExpeditionGift)
 check("new server retains title and settings",plr.Title=="Thrower" and not plr.TitleWalk and plr.TitleLook=="Classic" and not plr.ShowOtherPets and not plr.PadVibration and plr.ThrowTarget==2 and plr.MusicVolume==0.35 and plr.SfxVolume==0)
 check("unequip",remote.Achievements.OnServerInvoke(plr,"Unequip").ok and plr.Title=="")
 set(plr,"ThrowTarget",0)
 check("back to max range",plr.ThrowTarget==0)
 local shop=remote.SpearShop.OnServerInvoke
 check("owner equip denied for old grant",not shop(plr,"Equip","Starpiercer_Owner").ok and not shop(plr,"Buy","Starpiercer_Owner").ok)
 for _,limited in mods.SpearCatalog.LimitedList do
  check("no cash purchase of "..limited.Id,not shop(plr,"Buy",limited.Id).ok)
 end
 shop(plr,"Seen","not_an_item")
 check("no arbitrary Seen keys",not d.PurchasedSpearsSeen.not_an_item)
 now+=4 -- allow the per-player limiter to recover after the full limited catalog
 local sp=mods.SpearCatalog.List[2]
 d.Money=sp.Price
 check("cash spear charged once",shop(plr,"Buy",sp.Id).ok and d.Money==0 and shop(plr,"Buy",sp.Id).ok and d.Money==0)
 local guild=remote.HunterGuild.OnServerInvoke
 local initial=guild(plr,"State")
 local seq=initial.contracts[1].s
 check("guild incomplete rejected",not guild(plr,"Claim","Easy",seq).ok)
 for i=1,24 do progression.TrackProgress(plr,"throw") end
 local result=guild(plr,"Claim","Easy",seq)
 check("claim by contract and sequence",result.ok and result.reward==10 and result.tokens==10)
 check("claim once",not guild(plr,"Claim","Easy",seq).ok and d.HunterTokens==10)
 local mid=initial.contracts[2].s
 local replace=guild(plr,"Replace","Medium",mid)
 check("replace actually updates contract",replace.ok and replace.rr==initial.rr-1 and replace.contracts[2].k=="Throws" and replace.contracts[2].s~=mid)
 check("stale replacement rejected",not guild(plr,"Replace","Medium",mid).ok and d.HunterGuild.rr==replace.rr)
 local nextSpear=mods.HunterGuildConfig.Current()[1]
 d.HunterTokens=nextSpear.Price
 local mult=D.ComputeTrainMult(plr)
 check("token purchase once",guild(plr,"Buy",nextSpear.Key).ok and not guild(plr,"Buy",nextSpear.Key).ok and d.HunterTokens==0)
 check("guild equipment uses real bonuses",shop(plr,"Equip",nextSpear.SpearId).ok and D.ComputeLuck(plr)>sp.Luck and D.ComputeTrainMult(plr)>mult)
 local quests=remote.Quests.OnServerInvoke
 local q=quests(plr,"State")
 check("reject stale day",not quests(plr,"Claim",3,q.day-1).ok)
 local q3=quests(plr,"Claim",3,q.day)
 check("quest UI receives items and new state",q3.ok and q3.state.quests[3].claimed and q3.items[1].Amount==25000)
 check("quest pays once",not quests(plr,"Claim",3,q.day).ok and d.Money==25000)
 progression.TrackProgress(plr,"hatch",{})
 check("unknown rarity is not rare",d.Quests.items[2].progress==0)
 for i=1,3 do progression.TrackProgress(plr,"hatch",{rarity="Divine"}) end
 check("first hatch title for Divine",plr.AchState.a.FirstDivine.s=="claimed" and plr.AchState.a.FirstSecret.s=="locked")
 check("claim 2 remaining quests",quests(plr,"Claim",1,q.day).ok and quests(plr,"Claim",2,q.day).state.bonus.ready)
 local bonus=quests(plr,"ClaimBonus",q.day)
 check("bonus once",bonus.ok and bonus.state.bonus.claimed and #bonus.items==2 and not quests(plr,"ClaimBonus",q.day).ok)
 local daily=remote.DailyReward.OnServerInvoke
 local before=d.Money
 check("wrong day blocked",not daily(plr,"Claim",2).ok)
 local award=daily(plr,"Claim",1)
 check("daily UI matches amount paid",award.ok and award.items[1].Amount==d.Money-before and d.Money>before and not mods.DailyRewardConfig.Get(1).Items[1].Amount)
 check("daily cannot be replayed",not daily(plr,"Claim",1).ok and not daily(plr,"Claim",2).ok)
 d.OwnedSpears.Elemental_Twins=true d.DailyNextAt=0 d.DailyClaimed=7
 local charges=d.LuckCharges
 check("day 8 owned spear substitute",daily(plr,"Claim",8).items[1].Amount>0 and d.LuckCharges==charges+5)
end
do
 local inbox=remote.FeedbackAdmin.OnServerInvoke
 local feedback=remote.Feedback.OnServerInvoke
 local body={cat="Bugs",msg="Original player message"}
 check("closed when filter unavailable",feedback(plr,"Submit",body).reason=="filter" and inbox(admin,"View").found==0)
 now+=3
 services.TextService.FilterStringAsync=function(_,text,uid)
  assert(uid==plr.UserId)
  return {GetNonChatStringForBroadcastAsync=function() return if text==body.msg then "Filtered result" else "##### " end}
 end
 function workspace:GetAttribute() return nil end
 local sent=feedback(plr,"Submit",body)
 check("feedback gives receipt id",sent.ok and type(sent.id)=="string" and feedback(plr,"Status").wait==60)
 check("inbox not public",not inbox(plr,"View").ok and not inbox(plr,"SetState",{id=sent.id,st="resolved"}).ok)
 local view=inbox(admin,"View",{tab="r1",cat="Bugs",st="new",q="RESULT"})
 check("filtered inbox matches UI",view.loaded and view.found==1 and view.counts.all[1]==1 and view.items[1].msg=="Filtered result")
 check("counts only",#inbox(admin,"View",{n=0}).items==0)
 check("read, resolve, filter",inbox(admin,"ReadAll",{}).n==1 and inbox(admin,"SetState",{id=sent.id,st="resolved"}).item.st=="resolved" and inbox(admin,"SetSpam",{id=sent.id,spam=true}).counts.spam[2]==1)
 check("restore filtered message",inbox(admin,"View").found==0 and inbox(admin,"SetSpam",{id=sent.id,spam=false}).counts.all[2]==1)
 check("reject rapid feedback",feedback(plr,"Submit",body).reason=="cooldown")
 now+=61
 check("reject repeat",feedback(plr,"Submit",body).reason=="duplicate")
 now+=3
 check("fully censored message blocked",feedback(plr,"Submit",{cat="Feedback",msg="Another message"}).reason=="blocked" and inbox(admin,"View").found==1)
end
print("TOTAL_FAILED",fails)
assert(fails==0,"see failed tests")
"""
with tempfile.TemporaryDirectory() as td:
 path=Path(td)/'audit.luau';path.write_text(p)
 r=subprocess.run([shutil.which('luau') or '.tools/bin/luau',str(path)],stdout=subprocess.PIPE,text=True)
 print(r.stdout,end='')
 sys.exit(r.returncode)
