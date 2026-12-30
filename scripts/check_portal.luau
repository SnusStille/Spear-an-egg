-- Run with Lune from the repository root. Actual service handlers, simulated
-- Roblox services. Check the transforms separately against the released place.
local r, fs, luau = require("@lune/roblox"), require("@lune/fs"), require("@lune/luau")
local V, C = r.Vector3, r.CFrame
local checked = 0
local function check(name, condition)
	assert(condition, name)
	checked += 1
	print("PASS", name)
end
local function node(t)
	t = t or {}
	t.FindFirstChild = function(self, k)
		return self[k]
	end
	t.WaitForChild = function(self, k)
		return self[k] or k
	end
	t.GetAttribute = function(self, k)
		return self[k]
	end
	t.SetAttribute = function(self, k, v)
		self[k] = v
	end
	return t
end
local function signal()
	local s = { listeners = {} }
	function s:Connect(fn)
		table.insert(self.listeners, fn)
	end
	function s:fire(...)
		for _, f in self.listeners do
			f(...)
		end
	end
	return s
end
local now, serial = 0, 0
local jobs = {}
local task = {
	spawn = function(fn)
		table.insert(jobs, coroutine.create(fn))
	end,
	wait = coroutine.yield,
}
local function step()
	now += 1
	for _, thread in jobs do
		if coroutine.status(thread) ~= "dead" then
			local ok, why = coroutine.resume(thread)
			assert(ok, why)
		end
	end
end
local function person(staff)
	local p = node({ staff = staff, profile = { TutorialStep = 0, UnlockedWorlds = {} } })
	local body = node({ HumanoidRootPart = { Parent = true, Position = V.new(-86, 12, 32.5) }, hum = { Health = 100 } })
	body.FindFirstChildOfClass = function(self)
		return self.hum
	end
	body.PivotTo = function(self, cf)
		self.HumanoidRootPart.Position = cf.Position
	end
	p.Character = body
	return p
end
local guest, admin = person(false), person(true)
local CFrameGate = C.new(-91.756, 8.06, 32.5, 0, 0, -1, 0, 1, 0, 1, 0, 0)
local map = node({ Lobby = node({ CorruptionPortal = {
	GetPivot = function()
		return CFrameGate
	end,
} }) })
local world = node({ Map = map })
local islandCount, door, top, interact = 0
local function part()
	return {
		IsA = function(_, cls)
			return cls == "BasePart"
		end,
	}
end
local asset = node({ IslandTop = part(), PortalCore = part() })
function asset:Clone()
	islandCount += 1
	top, door = part(), part()
	return {
		IslandTop = top,
		PortalCore = door,
		GetDescendants = function()
			return { top, door }
		end,
		GetScale = function()
			return 1
		end,
		ScaleTo = function(self, v)
			self.scale = v
		end,
		PivotTo = function(self, cf)
			top.CFrame = cf * C.new(0, 6.5 * self.scale, 0)
			top.Position = top.CFrame.Position
			top.Size = V.new(31, 3, 31) * self.scale
			door.Position = cf.Position + V.new(0, 17, -4) * self.scale
		end,
	}
end
local re = node({ Request = {}, Commit = {}, Cancel = { OnServerEvent = signal() } })
local rs = node({
	Shared = node(),
	Assets = node({ WorldDioramas = node({ ShatteredReality = asset }) }),
	Remotes = node({ RealmLaunchAdmin = {
		IsA = function(_, kind)
			return kind == "RemoteFunction"
		end,
	} }),
	DimensionCrossing = node({ Remotes = re, TravelOpen = true }),
})
local services = {
	Workspace = world,
	ReplicatedStorage = rs,
	Players = {
		LocalPlayer = guest,
		PlayerRemoving = signal(),
		GetPlayers = function()
			return { guest, admin }
		end,
	},
	HttpService = {
		GenerateGUID = function()
			serial += 1
			return tostring(serial)
		end,
		JSONEncode = function()
			return "{}"
		end,
	},
	RunService = {
		IsStudio = function()
			return false
		end,
	},
}
local mods = {
	OwnerAuth = {
		IsAdmin = function(p)
			return p.staff
		end,
	},
	DataService = {
		Get = function(p)
			return p.profile
		end,
		Allow = function(p)
			return p.profile ~= nil
		end,
		EventBoosts = {},
	},
	LiveEventConfig = {
		BoostsAt = function()
			return {}
		end,
	},
	GiantEggConfig = {
		On = function()
			return false
		end,
	},
	ZoneConfig = luau.load(fs.readFile("src/shared/ZoneConfig.luau"), { environment = { Color3 = r.Color3 } })(),
}
local env = {
	game = {
		GetService = function(_, k)
			return services[k]
		end,
	},
	script = { Parent = node() },
	Enum = r.Enum,
	CFrame = C,
	Vector3 = V,
	os = {
		clock = function()
			return now
		end,
		time = function()
			return now
		end,
	},
	task = task,
	Instance = {
		new = function(cls)
			if cls == "ProximityPrompt" then
				interact = signal()
				return { Triggered = interact }
			end
			assert(cls == "Attachment")
			return {}
		end,
	},
	require = function(name)
		return mods[name] or {}
	end,
}
local function module(path)
	return luau.load(fs.readFile("src/" .. path .. ".luau"), { environment = env })()
end
local events = module("server/Modules/EventsAndWorldService")
mods.EventsAndWorldService = events
events.Init()
module("server/Modules/AdminService").Init()
local gate = module("shared/RealmGate")
local ask, commit, staff =
	re.Request.OnServerInvoke, re.Commit.OnServerInvoke, rs.Remotes.RealmLaunchAdmin.OnServerInvoke
local root = guest.Character.HumanoidRootPart
local near = root.Position
local function enter(p)
	return ask(p, "Corruption")
end
check("normal account cannot use staff trip", not staff(guest, "trip").ok)
check("cannot return from outside", not ask(guest, "return").ok)
guest.UnlockedWorlds = "Meadow,ShatteredReality"
guest.profile.UnlockedWorlds.ShatteredReality = true
check("last zone alone is insufficient", not gate.CanEnter() and enter(guest).reason == "last world")
guest.StilleRole = "Admin"
check("local cosmetics grant no trip", gate.CanEnter() and not enter(guest).ok)
guest.StilleRole = nil
local ids = {}
for _, zone in mods.ZoneConfig.Zones do
	guest.profile.UnlockedWorlds[zone.Id] = true
	table.insert(ids, zone.Id)
end
guest.UnlockedWorlds = table.concat(ids, ",")
check("all sixteen worlds", gate.Count() == 16 and gate.CanEnter())
guest.profile.TutorialStep = 4
check("unfinished tutorial rejected", enter(guest).reason == "finish the tutorial first")
guest.profile.TutorialStep = 0
check("unknown route rejected", not ask(guest, "DimensionI").ok)
root.Position = V.zero
check("distant player rejected", not enter(guest).ok)
root.Position = near
local first = enter(guest)
check("first departure prepared", first.ok and first.mode == "first" and top.CanCollide and not door.CanCollide)
check("single pending request", not enter(guest).ok)
check("token bound to player", not commit(admin, first.ticket).ok and not commit(guest, "invalid").ok)
re.Cancel.OnServerEvent:fire(guest, first.ticket)
check("cancel invalidates ticket", not commit(guest, first.ticket).ok)
local id = enter(guest).ticket
now += 46
check("expired ticket rejected", not commit(guest, id).ok)
id = enter(guest).ticket
root.Position = V.zero
check("position rechecked on commit", not commit(guest, id).ok)
root.Position = near
id = enter(guest).ticket
staff(admin, "pause", { on = true })
check("pause blocks pending commit", not commit(guest, id).ok and not gate.CanEnter())
staff(admin, "pause", { on = false })
local old = guest.Character
id = enter(guest).ticket
guest.Character = person(false).Character
check("respawn invalidates ticket", not commit(guest, id).ok)
guest.Character = old
id = enter(guest).ticket
local wallet = guest.profile
check("enter island", commit(guest, id).ok and guest.RealmPreview and root.Position.Y > 490)
check("replay refused", not commit(guest, id).ok and not enter(guest).ok)
check(
	"landing within solid floor",
	math.abs(root.Position.Z - top.Position.Z) < top.Size.Z / 2
		and math.abs(root.Position.Y - top.Position.Y - top.Size.Y / 2 - 4) < 0.001
)
staff(admin, "pause", { on = true })
check("exit allowed while paused", ask(guest, "return").ok)
step()
step()
check(
	"back outside mouth",
	not guest.RealmPreview and (root.Position - CFrameGate.Position).Magnitude > 12 and guest.profile == wallet
)
check("staff-only visit while paused", staff(admin, "trip").ok and admin.RealmPreview and not guest.RealmPreview)
check("staff return", staff(admin, "trip").ok)
step()
step()
check("staff back without unlock", not admin.RealmPreview and next(admin.profile.UnlockedWorlds) == nil)
staff(admin, "pause", { on = false })
check("return does not retrigger", not enter(guest).ok)
root.Position = near
local second = enter(guest)
check("repeat visit uses quick journey", second.mode == "quick" and commit(guest, second.ticket).ok)
root.Position = V.new(door.Position.X, top.Position.Y + 6, door.Position.Z + 6)
interact:fire(guest)
step()
step()
check("prompt returns player", not guest.RealmPreview)
root.Position = near
assert(commit(guest, enter(guest).ticket).ok)
root.Position = V.new(door.Position.X, top.Position.Y + 6, door.Position.Z)
step()
step()
check("walk through ring returns player", not guest.RealmPreview)
root.Position = near
assert(commit(guest, enter(guest).ticket).ok)
root.Position -= V.new(0, 19, 0)
step()
step()
check("fall recovery", not guest.RealmPreview)
admin.IsTraining = true
check("busy staff cannot interrupt training", not staff(admin, "trip").ok)
admin.IsTraining = false
check("one shared model", islandCount == 1)
root.Position = near
id = enter(guest).ticket
services.Players.PlayerRemoving:fire(guest)
check("disconnect invalidates ticket", not commit(guest, id).ok)
print("TOTAL", checked)
