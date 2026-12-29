-- Cosmetic only. Keep the existing poses, interactive parts, signs and animation joints.
local Players = game:GetService("Players")
local OwnerConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("OwnerConfig"))
local SpawnAvatars = {}

-- Cosmetic account supplied by Stille. A username change must not change the skin.
local EMIL_USER_ID = 1361211403
local groups = {
	{
		userId = OwnerConfig.GetOwnerUserId,
		paths = { "Lobby/AstralHost/Host", "Lobby/HunterGuild" },
	},
	{
		userId = function()
			return EMIL_USER_ID
		end,
		paths = { "Lobby/TiredDev/Fyo", "SpearShop/ShopKeeper" },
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
	-- Keep the avatar's proportions and accessory offsets. Only scale the whole model.
	skin:ScaleTo(skin:GetScale() * rig.Head.Size.Y / skin.Head.Size.Y)
	local joints = {}
	for _, item in skin:GetDescendants() do
		if item:IsA("Motor6D") and item.Part0 and item.Part1 then
			table.insert(joints, { item.Part0, item.Part1, item.C0, item.C1 })
		end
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
			part.CFrame = original.CFrame
			hidden[original] = true
		end
	end
	assert(hidden[rig.Head] and hidden[rig[torso]], "Incomplete avatar")
	-- Reconnect joints at their real offsets, retaining the station pose.
	-- The old poses used different body packages. Stretching individual limbs
	-- to fit them distorted heads, clothing and layered accessories.
	local placed = { [skin.HumanoidRootPart] = true }
	for _ = 1, #joints do
		local progress = false
		for _, joint in joints do
			local a, b, c0, c1 = table.unpack(joint)
			if placed[a] and not placed[b] then
				b.CFrame += (a.CFrame * c0).Position - (b.CFrame * c1).Position
				placed[b] = true
				progress = true
			end
		end
		if not progress then break end
	end
	for original in hidden do
		local part = skin[original.Name]
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = original, part
		weld.Parent = part
	end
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
	assert(rig, "Missing spawn character " .. path)
	if rig:FindFirstChild("StilledevSkin") then
		return
	end
	local npc = rig:FindFirstChildOfClass("Humanoid")
	assert(npc, "Missing Humanoid")
	local skin = Players:CreateHumanoidModelFromDescriptionAsync(description, npc.RigType)
	if not rig.Parent then skin:Destroy() return end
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
			local complete = true
			for _, path in group.paths do
				local dressed, err = pcall(dress, path, description, userId)
				if not dressed then
					complete = false
					warn("[SpawnAvatars]", path, err)
				end
			end
			description:Destroy()
			if complete then return end
		end
		if attempt < 3 then
			task.wait(attempt * 2)
		elseif not ok then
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
