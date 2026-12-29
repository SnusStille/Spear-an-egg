-- Cosmetic only. Keep the existing poses, interactive parts, signs and animation joints.
local Players = game:GetService("Players")
local OwnerConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("OwnerConfig"))
local SpawnAvatars = {}

-- Stille at Blizzard and Spear Shop, prinsenEmil at TiredDev and Hunter Guild.
local groups = {
	{
		userId = OwnerConfig.GetOwnerUserId,
		paths = { "Lobby/AstralHost/Host", "SpearShop/ShopKeeper" },
	},
	{
		userId = function()
			return Players:GetUserIdFromNameAsync("prinsenEmil")
		end,
		paths = { "Lobby/TiredDev/Fyo", "Lobby/HunterGuild" },
	},
}

local function findRig(path)
	local rig = workspace:FindFirstChild("Map")
	for name in path:gmatch("[^/]+") do
		rig = rig and rig:FindFirstChild(name)
	end
	return rig
end

local function fitSkin(skin, rig)
	local humanoid = skin:FindFirstChildOfClass("Humanoid")
	humanoid.RequiresNeck = false
	humanoid.BreakJointsOnDeath = false
	humanoid.AutomaticScalingEnabled = false
	humanoid.EvaluateStateMachine = false
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

	-- The developer is anchored limb by limb. The host holds a welded event sign.
	-- Rebuilding those rigs with ApplyDescription can reset poses and detach props.
	local torso = if rig:FindFirstChild("UpperTorso") then "UpperTorso" else "Torso"
	skin:ScaleTo(skin:GetScale() * rig[torso].Size.Y / skin[torso].Size.Y)
	for _, item in skin:GetDescendants() do
		if item:IsA("BaseScript") or item:IsA("Motor6D") or item:IsA("Animator") then
			item:Destroy()
		elseif item:IsA("BasePart") then
			item.Anchored = false
			item.CanCollide = false
			item.CanTouch = false
			item.CanQuery = false
			item.Massless = true
		end
	end

	local hidden = {}
	for _, part in skin:GetChildren() do
		if part:IsA("BasePart") then
			local original = rig:FindFirstChild(part.Name)
			assert(original and original:IsA("BasePart"), "Missing rig part " .. part.Name)
			part.Size = original.Size
			part.CFrame = original.CFrame
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1 = original, part
			weld.Parent = part
			hidden[original] = true
		end
	end
	assert(hidden[rig.Head] and hidden[rig[torso]], "Incomplete avatar")
	-- Hide only the original body and clothing, never the sign, labels or prompt.
	for _, item in rig:GetDescendants() do
		if item:IsA("BasePart") and (item.Name == "Handle" or item:FindFirstAncestorWhichIsA("Accessory")) then
			hidden[item] = true
		elseif item:IsA("Decal") and hidden[item.Parent] then
			hidden[item] = true
		end
	end
	skin.Name = "StilledevSkin"
	skin.Parent = rig
	for part in hidden do
		part.Transparency = 1
	end
end

local function dress(path, description, userId)
	local rig = findRig(path)
	if not rig or rig:FindFirstChild("StilledevSkin") then
		return
	end
	local npc = rig:FindFirstChildOfClass("Humanoid")
	assert(npc, "Missing Humanoid")
	local skin = Players:CreateHumanoidModelFromDescriptionAsync(description, npc.RigType)
	local ok, err = pcall(fitSkin, skin, rig)
	if not ok then
		skin:Destroy()
		error(err)
	end
	rig:SetAttribute("SpawnAvatarUserId", userId)
end

local function loadGroup(group)
	for attempt = 1, 3 do
		local ok, userId, description = pcall(function()
			local id = group.userId()
			assert(id > 0, "Avatar account unavailable")
			return id, Players:GetHumanoidDescriptionFromUserIdAsync(id)
		end)
		if ok then
			for _, path in group.paths do
				local dressed, err = pcall(dress, path, description, userId)
				if not dressed then
					warn("[SpawnAvatars]", path, err)
				end
			end
			description:Destroy()
			return
		end
		if attempt < 3 then
			task.wait(attempt * 2)
		else
			warn("[SpawnAvatars]", group.paths[1], userId)
		end
	end
end

function SpawnAvatars.Init()
	for _, group in groups do
		task.spawn(loadGroup, group)
	end
end

return SpawnAvatars
