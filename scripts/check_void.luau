local r = require("@lune/roblox")
local fs = require("@lune/fs")
local L = require("@lune/luau")
local modules = {}
local mock = {
	WaitForChild = function(self, name)
		if name == "Shared" then
			return self
		else
			return name
		end
	end,
	GetAttribute = function()
		return nil
	end,
}
local function load(name)
	if not modules[name] then
		modules[name] = L.load(fs.readFile("src/shared/" .. name .. ".luau"), {
			debugName = name,
			environment = {
				Color3 = r.Color3,
				CFrame = r.CFrame,
				Vector3 = r.Vector3,
				Vector2 = r.Vector2,
				workspace = mock,
				script = { Parent = mock },
				game = {
					GetService = function()
						return mock
					end,
				},
				require = load,
			},
		})()
	end
	return modules[name]
end
local E, P, R, M, C =
	load("EconomyConfig"), load("PowerConfig"), load("RarityRatingConfig"), load("MutationConfig"), load("PetConfig")
-- Load the exact service with a controlled clock, network and profile store.
local passed=0
local function check(name,good)
	assert(good,name)
	print("PASS",name)
	passed+=1
end
local function signal()
	return { Connect=function(self,f) self.fire=f end }
end
local v = r.Vector3
local forest = r.deserializeModel(fs.readFile("src/assets/VoidedForest.rbxm"))[1]
local entry=forest:FindFirstChild("VoidEntry",true)
local origin=entry.CFrame.Position
local people, profiles={}, {}
local Data={Meta={}, Get=function(p) return profiles[p] end, Allow=function() return true end}
local function user()
	local p={active=true,Character={}}
	p.Character.root={Position=origin}
	p.Character.FindFirstChild=function(self) return self.root end
	p.Character.FindFirstChildOfClass=function() return {Health=100} end
	p.GetAttribute=function() return false end
	profiles[p]={VoidResearch={Crystals={}, Notes={}, Eggs=0, Wins=0, Hunts=0}}
	Data.Meta[p]={loadedOK=true}
	table.insert(people,p)
	return p, profiles[p].VoidResearch
end
local a,ra=user()
local b,rb=user()
local c,rc=user()
local players={PlayerRemoving=signal(),GetPlayers=function() return people end}
local remote={OnServerEvent=signal(), SetAttribute=function(self,k,x) self[k]=x end,
	FireClient=function(self,p,k,x) p[k]=x end}
local prompts,clock={},100
local function make(class)
	if class=="RemoteEvent" then return remote end
	assert(class=="ProximityPrompt")
	local prompt={Triggered=signal()}
	table.insert(prompts,prompt)
	return prompt
end
local ticket=1
local random={NextInteger=function() return ticket end,NextNumber=function() return 0.5 end}
local task={spawn=function() end}
local fake={Shared=mock,WaitForChild=function(self) return self end,FindFirstChild=function() return nil end}
modules.DataService=Data
local service=L.load(fs.readFile("src/server/Modules/VoidRealmService.luau"),{
	debugName="VoidRealmService",
	environment={
		game={GetService=function(_,k) return if k=="Players" then players else fake end},
		workspace={GetServerTimeNow=function() return clock end},
		require=load,Vector3=v,script={Parent=mock},task=task,
		Instance={new=make},Random={new=function()return random end},
	}
})()
local crystals,pages=service.Landmarks(forest,origin)
check("three distinct reachable crystal targets",#crystals==3 and crystals[1]~=crystals[2] and crystals[2]~=crystals[3])
check("six original journal texts",#pages==6 and pages[6].text:find("Day ???",1,true))
local crossing={IsVisiting=function(p) return p.active end}
service.Init(crossing)
-- Lune exposes CFrame rather than Studio's derived Position property.
for i,part in crystals do crystals[i]={Position=part.CFrame.Position} end
for i,page in pages do page.part={Position=page.part.CFrame.Position} end
service.Landmarks=function() return crystals,pages end
crossing.OnForestReady(forest,{Position=origin})
check("nine prompts on original objects",#prompts==9)
local function touch(p,id,move)
	for _,obj in prompts do
		if obj.Name=="Void"..id then
			if move then p.Character.root.Position=obj.Parent.Position end
			obj.Triggered.fire(p)
			return
		end
	end
	error("missing prompt "..id)
end
local function send(p,action)
	remote.OnServerEvent.fire(p,action,999999,"FakePetId")
end
touch(a,"Crystal1")
check("far prompt ignored",next(ra.Crystals)==nil)
a.active=false
touch(a,"Crystal1",true)
check("outside forest ignored",next(ra.Crystals)==nil)
a.active=true
Data.Meta[a].poisoned=true
touch(a,"Crystal1",true)
check("poisoned profile ignored",next(ra.Crystals)==nil)
Data.Meta[a].poisoned=false
send(a,"Summon")
check("no premature summon",remote.HP==nil)
for i=1,3 do
	touch(a,"Crystal"..i,true)
	touch(a,"Crystal"..i,true)
end
check("three unique crystals award one egg",ra.Hunts==1 and ra.Eggs==1 and ra.Ready and rb.Eggs==0)
send(a,"Summon")
check("summon requires proximity",remote.HP==nil)
for i=1,6 do
	touch(a,"Note"..i,true)
	touch(a,"Note"..i,true)
end
check("journal reward only once",ra.Eggs==4 and ra.Rewarded and a.Note==pages[6].text)
a.Character.root.Position=origin
b.Character.root.Position=origin
c.Character.root.Position=origin
send(a,"Summon")
check("co-op health scales",remote.HP==320)
send(a,"Strike")
send(a,"Strike")
check("server damage and cooldown",remote.HP==310 and a.Spear==a)
b.Character.root.Position=origin+v.new(300,0,0)
send(b,"Strike")
check("out of range hit ignored",remote.HP==310)
b.Character.root.Position=origin
send(b,"Strike")
for _=1,20 do
	clock+=1
	send(a,"Strike")
	send(b,"Strike")
end
check("two players one victory each",remote.HP==0 and ra.Wins==1 and rb.Wins==1 and rc.Wins==0)
check("new hunt resets crystals after win",not ra.Ready and next(ra.Crystals)==nil)
check("no idle or duplicate rewards",ra.Eggs==5 and rb.Eggs==1 and rc.Eggs==0)
local round = service.NewFight(0,1)
check("critical window",service.Strike(round,a,5.5)==20)
check("jump evades pulse",not service.Pulse(round,b,7,6))
check("pulse stuns grounded player",service.Pulse(round,a,7,3) and not service.Strike(round,a,8))
check("expired fight rejects hit",not service.Strike(round,b,90))
function Data.AddPet() return nil end
send(b,"Hatch")
check("failed grant keeps egg",rb.Eggs==1)
local total=0
function Data.AddPet(p,id,s,vis,opts)
	assert(C.Get(id).Limited and s=="Normal" and vis=="Normal" and opts.Locked)
	total+=1
	return {}
end
ticket=100
send(b,"Hatch")
send(b,"Hatch")
check("one hatch, actual rare reward",total==1 and rb.Eggs==0 and b.Hatched=="The Crowned Rift")
local dist={}
for i=1,100 do
	ticket=i
	local _,id=service.Hatch(a,{Eggs=1},random)
	dist[id]=(dist[id] or 0)+1
end
check("forest species 65/30/5",dist.Duskmaw==65 and dist.PrismNautilus==30 and dist.CrownedRift==5)
print("TOTAL",passed)
