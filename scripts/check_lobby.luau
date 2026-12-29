-- Run with Lune and a full local export. Only execute the reviewed repository sources.
local r = require("@lune/roblox")
local fs = require("@lune/fs")
local L = require("@lune/luau")
local g = r.deserializePlace(fs.readFile(assert(require("@lune/process").args[1])))
local world = g:GetService("Workspace")
local lobby = world.Map.Lobby
local root = lobby.HunterGuild.HumanoidRootPart
local prompts = 0
for _, child in root:GetChildren() do
	if child:IsA("ProximityPrompt") then
		prompts += 1
		assert(child.Name == "HunterGuildPrompt")
	end
end
assert(prompts == 1)
local players = {}
local modules = {
	DataService = {
		Get = function(p)
			return p.data
		end,
	},
	NumberFormat = L.load(fs.readFile("src/shared/NumberFormat.luau"))(),
}
local mock = {
	WaitForChild = function(self, name)
		return if name == "Shared" or name == "Remotes" then self else name
	end,
}
local env = {
	game = {
		GetService = function(_, key)
			if key == "Workspace" then
				return world
			end
			if key == "Players" then
				return {
					GetPlayers = function()
						return players
					end,
				}
			end
			return mock
		end,
	},
	script = { Parent = mock },
	require = function(key)
		return modules[key] or {}
	end,
}
local service = L.load(fs.readFile("src/server/Modules/EventsAndWorldService.luau"), { environment = env })()
local lists = lobby.Leaderboards
local function list(name)
	return lists[name].Screen.BoardGui.Panel.List
end
local function player(id)
	return {
		UserId = id,
		DisplayName = "Name" .. id,
		Name = "User" .. id,
		GetAttribute = function(_, key)
			return key == "DataLoaded"
		end,
		SetAttribute = function(self, k, v)
			self[k] = v
		end,
		data = { Money = id, TotalHatches = 0, BestLuck = 1, TotalRobuxSpent = 0, PlaytimeSeconds = id * 60 },
	}
end
players[1] = player(1)
service.UpdateLeaderboards()
assert(list("TopMoney").Row1.PlayerName.Text == "Name1" and list("TopMoney").Row1.Visible)
assert(not list("LuckiestCatch").Row1.Visible and not list("TopSupporters").Row1.Visible)
for i = 2, 12 do
	local p = player(i)
	players[i] = p
	p.data.TotalHatches = i
	p.data.BestLuck = 100 * i
	p.data.TotalRobuxSpent = i
end
service.UpdateLeaderboards()
for _, name in { "TopMoney", "TimePlayed", "LuckiestCatch", "MostCaught", "TopSupporters" } do
	local rows = list(name)
	local you = rows.Parent.You
	for _, key in { "PlayerName", "Sub", "Value", "ValueIcon", "Avatar", "Rank" } do
		assert(you:FindFirstChild(key), name .. " missing " .. key)
	end
	assert(rows.Row1.PlayerName.Text == "Name12" and rows.Row1.Sub.Text == "@User12", name)
	assert(rows.Row10.PlayerName.Text == "Name3" and rows.Row10.Visible, name)
	assert(rows.Row1.Value.Text ~= "" and rows.Row1.Avatar.Image ~= "", name)
end
assert(players[1].LB_MoneyRank == 12 and players[1].LB_SupportRank == nil)
service.UpdateLeaderboards(players[12])
assert(list("TopMoney").Row1.PlayerName.Text == "Name11")
players = {}
service.UpdateLeaderboards()
assert(not list("TopMoney").Row1.Visible and list("TopMoney").Row1.PlayerName.Text == "")
print("Checked one guild prompt, five real boards, 1/12 players, personal rank, departure and empty server")
