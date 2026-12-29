-- SECURITY: Only called by AdminService after the OwnerAuth check. Never load offline profiles.
local Players = game:GetService("Players")
local PetConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("PetConfig"))
local DataService = require(script.Parent:WaitForChild("DataService"))

local rewards = {
	{ Id = "money", Name = "Money", Kind = "Cash", Qty = { 1, 1e15, 1000 } },
	{ Id = "power", Name = "Power", Kind = "Power", Qty = { 1, 1e15, 100 } },
	{ Id = "void", Name = "Void Spears", Kind = "Charges", Qty = { 1, 10, 1 } },
	{ Id = "spins", Name = "Lucky Spins", Kind = "Tickets", Qty = { 1, 10, 1 } },
}
local history, byId = {}, {}
for _, pet in ipairs(PetConfig.List) do
	if not pet.Placeholder then
		table.insert(
			rewards,
			{
				Id = "pet:" .. pet.Id,
				Name = pet.DisplayName,
				Kind = "Pet",
				PetId = pet.Id,
				Rarity = pet.Rarity,
				Group = "Animals",
			}
		)
	end
end
for _, reward in ipairs(rewards) do
	reward.Realm = 1
	reward.Group = reward.Group or "Currency"
	byId[reward.Id] = reward
end

local function loaded(player)
	local meta = DataService.Meta[player]
	if meta and meta.loadedOK and not meta.poisoned and not meta.closing then
		return DataService.Get(player)
	end
	return nil
end

local function award(player, reward, n)
	local data = loaded(player)
	if not data then
		return false
	end
	if reward.PetId then
		return DataService.AddPet(player, reward.PetId, "Normal", "Normal") ~= nil
	elseif reward.Id == "money" then
		DataService.AddMoney(player, n)
	elseif reward.Id == "power" then
		DataService.AddPower(player, n)
	elseif reward.Id == "void" then
		data.LuckCharges = (data.LuckCharges or 0) + n
	elseif reward.Id == "spins" then
		data.SpinTickets = (data.SpinTickets or 0) + n
	else
		return false
	end
	DataService.SyncAttributes(player)
	return true
end

return function(command, opts)
	if command == "catalog" then
		return { ok = true, rewards = rewards }
	end
	if command == "history" then
		return { ok = true, log = history }
	end
	if command == "lookup" then
		local query = tostring(opts.query or ""):lower():match("^%s*@?(.-)%s*$")
		for _, player in ipairs(Players:GetPlayers()) do
			local data = loaded(player)
			if data and (player.Name:lower() == query or tostring(player.UserId) == query) then
				local count = 0
				for _ in pairs(data.Pets) do
					count += 1
				end
				return {
					ok = true,
					UserId = player.UserId,
					Name = player.Name,
					here = true,
					stats = {
						Realm = 1,
						Money = data.Money,
						MoneyPerSecond = DataService.ComputeMoneyPerSecond(player),
						Power = data.Power,
						MachineLevel = data.MachineLevel,
						Pets = count,
					},
				}
			end
		end
		return { ok = false, reason = "Enter the username or ID of a player in this server" }
	end
	if command ~= "grant" then
		return { ok = false, reason = "Unavailable on this server" }
	end
	local reward = byId[opts.reward]
	local n = tonumber(opts.qty)
	if not reward or not n or n % 1 ~= 0 or n < 1 or n > (reward.Qty and reward.Qty[2] or 1) then
		return { ok = false, reason = "Invalid reward or amount" }
	end
	if opts.scope ~= "player" and opts.scope ~= "server" then
		return { ok = false, reason = "Choose one player or this server" }
	end
	local sent, target = 0, "Server"
	for _, player in ipairs(Players:GetPlayers()) do
		if opts.scope == "server" or player.UserId == opts.userId then
			if opts.scope == "player" then
				target = player.Name
			end
			if award(player, reward, n) then
				sent += 1
			end
		end
	end
	if sent == 0 then
		return { ok = false, reason = "No eligible players here" }
	end
	local result = ("Delivered to %d"):format(sent)
	table.insert(history, 1, { at = os.time(), act = "grant", tn = target, d = reward.Id .. " x" .. n, res = result })
	if #history > 40 then
		table.remove(history)
	end
	return { ok = true, result = result }
end
