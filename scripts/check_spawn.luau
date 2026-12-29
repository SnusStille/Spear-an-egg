-- Run from repository root with Lune. Simulates NPCs and avatar APIs without a Roblox session.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local methods = {}
function methods:GetChildren()
	local out = {}
	for _, v in self.children do
		if not v.deleted then
			table.insert(out, v)
		end
	end
	return out
end
function methods:GetDescendants()
	local out = {}
	for _, v in self:GetChildren() do
		table.insert(out, v)
		for _, child in v:GetDescendants() do
			table.insert(out, child)
		end
	end
	return out
end
function methods:GetScale()
	return 1
end
function methods:ScaleTo(n)
	self.appliedScale = n
end
function methods:IsA(s)
	return self.kind == s
end
function methods:FindFirstChild(name)
	return self[name]
end
function methods:FindFirstChildOfClass(c)
	for _, item in self:GetChildren() do
		if item:IsA(c) then
			return item
		end
	end
end
function methods:FindFirstAncestorWhichIsA(c)
	if self.Parent then
		return if self.Parent:IsA(c) then self.Parent else self.Parent:FindFirstAncestorWhichIsA(c)
	end
end
function methods:SetAttribute(k, v)
	self[k] = v
end
function methods:Destroy()
	self.deleted = true
end
local function node(kind, name, parent)
	local o = setmetatable(
		{ kind = kind, Name = name, children = {}, Transparency = 0, Size = { Y = 1 }, CFrame = name },
		{
			__index = methods,
			__newindex = function(self, k, v)
				if k == "Parent" then
					table.insert(v.children, self)
					rawset(v, self.Name, self)
				end
				rawset(self, k, v)
			end,
		}
	)
	if parent then
		o.Parent = parent
	end
	return o
end
local function rig(name, kind, parent)
	local r = node("Model", name, parent)
	node("Humanoid", "Humanoid", r).RigType = kind
	for _, p in { "Head", "HumanoidRootPart", if kind == 6 then "Torso" else "UpperTorso", "LeftHand" } do
		node("BasePart", p, r)
	end
	node("Decal", "face", r.Head)
	node("BasePart", "Handle", node("Accessory", "Old", r))
	node("Motor6D", "Motor", r.Head)
	return r
end
local world = node("Folder", "Workspace")
local map = node("Folder", "Map", world)
local lobby = node("Folder", "Lobby", map)
local shop = rig("ShopKeeper", 6, node("Folder", "SpearShop", map))
local tired = rig("Fyo", 15, node("Folder", "TiredDev", lobby))
local guild = rig("HunterGuild", 15, lobby)
local host = rig("Host", 15, node("Folder", "AstralHost", lobby))
local sign = node("BasePart", "SignBoard", node("Model", "Sign", host))
local prompt = node("ProximityPrompt", "HunterGuildPrompt", guild.HumanoidRootPart)
local players = {}
local n = 0
function players:GetUserIdFromNameAsync(name)
	assert(name == "prinsenEmil")
	n += 1
	if n == 1 then
		error("temporary")
	end
	return 2
end
function players:GetHumanoidDescriptionFromUserIdAsync(id)
	return node("Description", tostring(id))
end
function players:CreateHumanoidModelFromDescriptionAsync(desc, kind)
	local body = rig("Body", kind)
	body.sourced = desc.Name
	body.Head.Size = { Y = 1.25 }
	node("BaseScript", "Animate", body)
	return body
end
local stub = {
	WaitForChild = function(s, k)
		return s
	end,
}
local module = luau.load(
	fs.readFile("src/server/Modules/SpawnAvatars.luau"),
	{
		environment = {
			game = {
				GetService = function(_, k)
					return if k == "Players" then players else stub
				end,
			},
			require = function()
				return {
					GetOwnerUserId = function()
						return 1
					end,
				}
			end,
			workspace = world,
			task = {
				spawn = function(f, g)
					f(g)
				end,
				wait = function() end,
			},
			Instance = {
				new = function(k)
					return node(k, k)
				end,
			},
			Enum = { HumanoidDisplayDistanceType = { None = 0 } },
			warn = print,
		},
	}
)()
module.Init()
for _, r in { tired, shop, guild, host } do
	local id = if r == tired or r == shop then 1 else 2
	assert(r.SpawnAvatarUserId == id and r.StilledevSkin.sourced == tostring(id))
	assert(r.Head.Transparency == 1 and r.Head.face.Transparency == 1 and r.Old.Handle.Transparency == 1)
	assert(r.StilledevSkin.Head.Size.Y == 1.25 and r.StilledevSkin.appliedScale == 0.8)
	assert(r.StilledevSkin.Head.CanCollide == false and r.StilledevSkin.Head.Massless)
	assert(r.StilledevSkin.Head.Motor.deleted and r.StilledevSkin.Animate.deleted)
	assert(not r.Head.Motor.deleted and r.StilledevSkin.Humanoid.RigType == r.Humanoid.RigType)
	print("PASS", r.Name, r.Humanoid.RigType, id)
end
assert(host.Sign.SignBoard == sign and sign.Transparency == 0 and guild.HumanoidRootPart.HunterGuildPrompt == prompt)
assert(n == 2)
print("PASS sign, prompt, retry")
