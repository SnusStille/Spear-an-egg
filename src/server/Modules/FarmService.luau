-- Orchard trees come from the supplied TreeZones and the 56-stud
-- OrchardExtension. Positions are fixed by the server, fruit is per player.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Data = require(script.Parent.DataService)
local Plot = require(script.Parent.PlotService)
local Farm = require(RS.Shared.Farm)
local Service = {}
local trees, states = {}, {}
local ready = false
local function syncBasket(player, farm)
	local count = Farm.Basket(farm, workspace:GetServerTimeNow())
	player:SetAttribute("BasketCount", count)
	player:SetAttribute("BasketMask", farm.Basket.Mask)
end
local function sync(player, farm, index)
	syncBasket(player, farm)
	player:SetAttribute("FarmZone", farm.Zone)
	player:SetAttribute("FarmProgress", farm.Progress)
	player:SetAttribute("OrchardShell", farm.Shell or "")
	player:SetAttribute("FarmCount", Farm.Count(farm.Fruit))
	player:SetAttribute("Sunblooms", farm.Blooms or 0)
	player:SetAttribute("BloomDry", farm.Dry or 0)
	local function stamp(i)
		player:SetAttribute("GiantFruit" .. i, (farm.Giant or {})[tostring(i)] or 0)
		player:SetAttribute("LapBest" .. i, (farm.Times or {})[tostring(i)] or 0)
		player:SetAttribute("Harvests" .. i, (farm.Harvests or {})[tostring(i)] or 0)
	end
	if index then
		stamp(index)
		player:SetAttribute("Fruit" .. index, farm.Fruit[tostring(index)] or 0)
	else
		for i in Farm.Crops do
			stamp(i)
			player:SetAttribute("Fruit" .. i, farm.Fruit[tostring(i)] or 0)
		end
	end
end

local function updatePower(player, data)
	local level = Farm.Unlocked(data.Power)
	local farm = data.Farm
	if level ~= farm.Zone then
		farm.Zone = level
		farm.Progress = math.min((farm.Harvests or {})[tostring(level)] or 0, Farm.Need(level))
		player:SetAttribute("FarmZone", level)
		player:SetAttribute("FarmProgress", farm.Progress)
		Data.Achievements.Sync(player, data)
	end
end

function Service.Join(player, data)
	updatePower(player, data)
	states[player] = { nodes = {}, nextHit = 0 }
	sync(player, data.Farm)
end

local function reject(why)
	return { ok = false, why = why }
end

local function inside(pos)
	return pos.X >= Farm.Start - 4
		and pos.X <= Farm.End + 4
		and math.abs(pos.Z - Farm.Axis) <= 66
		and pos.Y > 3
		and pos.Y < 90
end

local function endLap(player, state)
	state.race = nil
	player:SetAttribute("Circuit", nil)
	player:SetAttribute("CircuitHits", nil)
	player:SetAttribute("CircuitStart", nil)
end

local function request(player, action, a, b, quantity, preview, shownXP)
	if not Data.Allow(player, "farm", 6, 9) then
		return reject("Slow down.")
	end
	local data, state = Data.Get(player), states[player]
	if not ready or not data or not state then
		return reject("Orchard is loading.")
	end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or root.Anchored or not hum or hum.Health <= 0 or hum.SeatPart then
		return reject("Stand up first.")
	end
	for _, key in { "RealmPreview", "RealmReturning", "GiantEggFight", "IsThrowing", "IsTraining", "InEncounter" } do
		if player:GetAttribute(key) then
			return reject("Finish your current action first.")
		end
	end
	local farm = data.Farm
	updatePower(player, data)
	if action == "Travel" then
		-- SECURITY: accept only an unlocked grove number, never a world position.
		local zone = farm.Zone
		if a == "Start" then
			zone = 1
		elseif a ~= "Latest" and a ~= nil then
			if type(a) ~= "number" or a % 1 ~= 0 or a < 1 or a > farm.Zone or not Farm.Crops[a] then
				return reject("Unlock this grove first.")
			end
			zone = a
		end
		if not Data.Allow(player, "orchardTravel", 0.5, 1) then
			return reject("Wait a moment.")
		end
		endLap(player, state)
		local at = Vector3.new(Farm.Left(zone) + 6, Farm.Y + 4, Farm.Axis)
		if char:FindFirstChild("Rift Pickaxe") then
			hum:UnequipTools()
		end
		Plot.ClearCarriedPet(player)
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
		char:PivotTo(CFrame.lookAt(at, at + Vector3.xAxis))
		player:SetAttribute("InFarm", true)
		return { ok = true, zone = zone, at = at }
	end
	if action == "Bloom" then
		-- SECURITY: require a specific owned pet, a matching confirmation
		-- and a real item. The server alone sets income, lock and multiplier.
		if type(a) ~= "string" or #a > 128 or b ~= "Apply" then
			return reject("Choose a pet.")
		end
		local pet = Farm.ApplyBloom(data, a)
		if not pet then
			return reject("No Sunbloom left, or this pet already has one.")
		end
		player:SetAttribute("Sunblooms", farm.Blooms)
		local inv = player:FindFirstChild("PetInventory")
		local item = inv and inv:FindFirstChild(a)
		if item then
			item:SetAttribute("Sunbloom", true)
			item:SetAttribute("Income", pet.Income)
			item:SetAttribute("Locked", true)
		end
		local ok, err = pcall(Plot.RefreshGrowth, player, a)
		if not ok then
			warn("[Farm] Sunbloom refresh", err)
		end
		return { ok = true, left = farm.Blooms, income = pet.Income }
	end
	if action == "Feed" then
		if type(a) ~= "string" or #a > 128 or type(b) ~= "number" or b % 1 ~= 0 or not Farm.Crops[b] then
			return reject("Invalid selection.")
		end
		local gain, why, used = Farm.Feed(data, a, b, quantity, preview, shownXP)
		if not gain then
			return reject(why)
		end
		local xp = data.Pets[a].GrowthXP
		sync(player, farm, b)
		local inv = player:FindFirstChild("PetInventory")
		local item = inv and inv:FindFirstChild(a)
		if item then
			item:SetAttribute("GrowthXP", xp)
		end
		local updated, err = pcall(Plot.RefreshGrowth, player, a)
		if not updated then
			warn("[Farm] pet refresh", err)
		end
		Data.Achievements.Sync(player, data)
		return { ok = true, xp = xp, gain = gain, used = used, left = farm.Fruit[tostring(b)] }
	end
	if not player:GetAttribute("InFarm") or not inside(root.Position) then
		return reject("Visit Farm first.")
	end
	local now = workspace:GetServerTimeNow()
	if action == "Shell" then
		if type(a) ~= "string" or not Farm.CanWear(farm, a) then
			return reject("Master more groves to unlock this shell.")
		end
		farm.Shell = a
		player:SetAttribute("OrchardShell", a)
		return { ok = true }
	end
	if action == "Circuit" then
		if state.race then
			endLap(player, state)
			return { ok = true, stopped = true }
		end
		local z = Farm.Zone(root.Position.X)
		if z > farm.Zone then
			return reject("Train to unlock this grove.")
		end
		if Farm.Count(farm.Fruit) > Farm.Capacity - Farm.PerZone - 1 then
			return reject("Make room for six fruit first.")
		end
		for id = (z - 1) * Farm.PerZone + 1, z * Farm.PerZone do
			local node = state.nodes[id]
			if node and node.ready > now then
				return reject("Wait for the trees to regrow.")
			end
		end
		farm.Times = farm.Times or {}
		state.race = { zone = z, start = now, seen = {}, count = 0 }
		player:SetAttribute("CircuitStart", now)
		player:SetAttribute("CircuitHits", 0)
		player:SetAttribute("Circuit", z)
		return { ok = true, zone = z }
	end
	if action == "Status" then
		local nodes = {}
		for key, value in state.nodes do
			nodes[tostring(key)] = value
		end
		return { ok = true, nodes = nodes }
	end
	if action ~= "Throw" or type(a) ~= "number" or a % 1 ~= 0 or not trees[a] then
		return reject("Choose a tree.")
	end
	if now < state.nextHit then
		return reject("Cooldown")
	end
	if
		(player:GetAttribute("CarriedPetUid") or "") ~= ""
		or player:GetAttribute("SpearHandlingState") == "Back"
		or char:FindFirstChild("Rift Pickaxe")
		or not char:FindFirstChild("EquippedSpear")
	then
		return reject("Select your spear in slot 1.")
	end
	-- SECURITY: a client can request a tree but never supplies damage, a
	-- harvest count, a hit point, growth XP, or the fruit granted.
	local tree = trees[a]
	local target = tree.PrimaryPart.Position + Vector3.new(0, 8, 0)
	if not ((target - root.Position).Magnitude <= Farm.Reach) then
		return reject("Move closer to the tree.")
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.Orchard }
	local origin = root.Position + Vector3.yAxis * 1.5
	local function blocked(point)
		local ray = workspace:Raycast(origin, point - origin, params)
		return ray and not ray.Instance:IsDescendantOf(tree)
	end
	-- A neighbouring canopy can hide the trunk while the fruit is in clear sight.
	if blocked(target) and blocked(Farm.FruitPoint(target)) then
		return reject("Find a clear shot.")
	end
	local chain = if now <= (state.chainUntil or 0) then (state.chain or 0) + 1 else 1
	local result, why = Farm.Hit(data, state.nodes, a, now, chain % 4 == 0 or math.random() < 0.1, math.random())
	if not result then
		return reject(why)
	end
	state.chain, state.chainUntil = chain, now + Farm.ChainTime
	result.chain = chain
	if state.race then
		local ms, best, record = Farm.Lap(state.race, a, now, farm)
		if ms then
			result.lap, result.best, result.record = ms, best, record
			player:SetAttribute("LapBest" .. state.race.zone, best)
			endLap(player, state)
		else
			local mask = 0
			for id in state.race.seen do
				mask = bit32.bor(mask, bit32.lshift(1, (id - 1) % Farm.PerZone))
			end
			player:SetAttribute("CircuitHits", mask)
		end
	end
	state.nextHit = now + Farm.Cooldown
	if result.ready then
		sync(player, farm, result.zone)
		if result.mastered then
			Data.Achievements.Sync(player, data)
		end
	end
	return result
end

local function block(parent, name, at, size, color, solid)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = CFrame.new(at)
	p.Color = color
	p.Anchored = true
	p.CanCollide = solid
	p.CanQuery = solid
	p.CanTouch = false
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local function decorate(grove, i)
	local rgb = Color3.fromRGB
	local left = Farm.Left(i)
	local width = if i == 1 then 66 else 56
	local hue = Color3.fromHSV((i * 0.103 + 0.22) % 1, 0.54, 1)
	-- A walkable aisle, with the original five tree positions kept clear.
	for n = 1, 7 do
		local p = block(
			grove,
			"Path",
			Vector3.new(left + (n - 0.5) * width / 7, 8.05, 800),
			Vector3.new(width / 7 - 0.24, 0.13, 7.6),
			if n % 2 == 1 then rgb(243, 192, 128) else rgb(255, 209, 139),
			false
		)
		p.TopSurface = Enum.SurfaceType.Studs
	end
	for _, side in { -1, 1 } do
		local post = block(
			grove,
			"Arch",
			Vector3.new(left, 14, 800 + side * 7),
			Vector3.new(1.5, 12, 1.5),
			rgb(118, 68, 43),
			true
		)
		block(grove, "Cap", post.Position + Vector3.yAxis * 5.9, Vector3.new(2.5, 1.3, 2.5), hue, false)
		block(
			grove,
			"Foot",
			post.Position - Vector3.yAxis * 5.2,
			Vector3.new(2.25, 1.65, 2.25),
			rgb(250, 193, 85),
			true
		)
	end
	local sign =
		block(grove, "Nameplate", Vector3.new(left, 19, 800), Vector3.new(1.4, 3.8, 14), rgb(54, 34, 61), false)
	block(grove, "Cornice", sign.Position + Vector3.yAxis * 2, Vector3.new(1.8, 0.48, 15), hue, false)
	for _, face in { Enum.NormalId.Left, Enum.NormalId.Right } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.CanvasSize = Vector2.new(700, 190)
		gui.LightInfluence = 0
		gui.MaxDistance = 130
		gui.Parent = sign
		local txt = Instance.new("TextLabel")
		txt.Size = UDim2.fromScale(0.94, 0.88)
		txt.Position = UDim2.fromScale(0.03, 0.06)
		txt.BackgroundTransparency = 1
		txt.Text = string.format("%02d   %s", i, string.upper(Farm.Crops[i].Name))
		txt.Font = Enum.Font.FredokaOne
		txt.TextColor3 = hue
		txt.TextScaled = true
		txt.TextStrokeTransparency = 0.1
		txt.Parent = gui
	end
end

function Service.Init()
	local kit = game:GetService("ServerStorage"):WaitForChild("Orchard", 5)
	local map = kit.Orchard
	for _, grove in map:GetChildren() do
		grove.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		decorate(grove, grove:GetAttribute("Zone"))
		for _, tree in grove:GetChildren() do
			local id = tree:GetAttribute("TreeId")
			if id then
				trees[id] = tree
				local p = tree.PrimaryPart.Position
				local offset = Vector3.new(-7, 0, if p.Z > Farm.Axis then -6 else 6)
				local stem = block(
					tree,
					"Twig",
					p + offset + Vector3.yAxis * 16,
					Vector3.new(0.42, 6, 0.42),
					Color3.fromRGB(105, 65, 41),
					false
				)
				local branch = block(
					tree,
					"Branch",
					p + offset * 0.5 + Vector3.yAxis * 12,
					Vector3.new(1.05, 1.05, 12),
					stem.Color,
					false
				)
				branch.CFrame = CFrame.lookAt(branch.Position, p + offset + Vector3.yAxis * 15)
			end
		end
	end
	-- Retain solid boundaries even on low graphics settings.
	local base = Color3.fromRGB(100, 166, 63)
	local foundation = Instance.new("Model")
	foundation.Name = "TravelFloor"
	foundation.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	foundation.Parent = map
	local floor = block(
		foundation,
		"Floor",
		Vector3.new((Farm.Start + Farm.End) / 2, Farm.Y - 0.56, Farm.Axis),
		Vector3.new(Farm.End - Farm.Start, 1, 124),
		base,
		true
	)
	floor.Transparency = 1
	for _, x in { Farm.Start - 1, Farm.End + 1 } do
		block(map, "Hedge", Vector3.new(x, 14, 800), Vector3.new(2, 18, 124), base, true)
	end
	for _, z in { 737, 863 } do
		local p = block(
			map,
			"Edge",
			Vector3.new((Farm.Start + Farm.End) / 2, 36, z),
			Vector3.new(Farm.End - Farm.Start, 70, 2),
			base,
			true
		)
		p.Transparency = 1
	end
	kit.FruitModels.Parent = RS
	map.Parent = workspace
	local rpc = Instance.new("RemoteFunction")
	rpc.Name = "Orchard"
	rpc.OnServerInvoke = request
	rpc.Parent = RS.Remotes
	table.insert(Data.Callbacks.OnPowerChanged, function(player)
		local data = Data.Get(player)
		if data and states[player] then
			updatePower(player, data)
		end
	end)
	ready = true
	Players.PlayerRemoving:Connect(function(player)
		states[player] = nil
	end)
	task.spawn(function()
		while task.wait(0.5) do
			local today = math.floor(workspace:GetServerTimeNow() / 86400)
			for player in states do
				local data = Data.Get(player)
				if data and data.Farm.Basket.Day < today then
					syncBasket(player, data.Farm)
				end
				if
					states[player]
					and states[player].race
					and (
						not player:GetAttribute("InFarm")
						or not player.Character
						or not player.Character:FindFirstChild("HumanoidRootPart")
						or Farm.Zone(player.Character.HumanoidRootPart.Position.X) ~= states[player].race.zone
					)
				then
					endLap(player, states[player])
				end
				if player:GetAttribute("InFarm") then
					local char = player.Character
					local root = char and char:FindFirstChild("HumanoidRootPart")
					if not root or not inside(root.Position) then
						player:SetAttribute("InFarm", nil)
					end
				end
			end
		end
	end)
end
return Service
