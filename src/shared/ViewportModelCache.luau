local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ViewportModelCache = {}

local classNameSet = {
	CFrameValue = true,
	Animation = true,
	AnimationController = true,
	Animator = true,
	PointLight = true,
	SpotLight = true,
	SurfaceLight = true,
	ParticleEmitter = true,
	Trail = true,
	Beam = true,
	Sound = true,
}

local object = setmetatable({}, { __mode = "k" })

local function lean(instance)
	local clone = instance:Clone()
	for _, descendant in ipairs(clone:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
		elseif descendant:IsA("BaseScript") or classNameSet[descendant.ClassName] then
			descendant:Destroy()
		end
	end
	for _, folder in ipairs(clone:GetDescendants()) do
		if folder:IsA("Folder") and #folder:GetChildren() == 0 then folder:Destroy() end
	end
	return clone
end

local ContentProvider = game:GetService("ContentProvider")
local function settle(instance)
	local parts = {}
	for _, part in ipairs(instance:GetChildren()) do
		if part:IsA("MeshPart") and part.MeshId ~= "" then
			local success, assetFetchStatus = pcall(ContentProvider.GetAssetFetchStatus, ContentProvider, part.MeshId)
			if not success or assetFetchStatus ~= Enum.AssetFetchStatus.Success then
				table.insert(parts, part)
			end
		end
	end
	if #parts == 0 then return end
	task.spawn(function()
		pcall(function() ContentProvider:PreloadAsync(parts) end)
		for i = 1, 2 do
			task.wait(if i == 1 then 0.15 else 1.5)
			for _, part in ipairs(parts) do
				local parent = part.Parent
				if parent and parent:FindFirstAncestorWhichIsA("ViewportFrame") then
					part.Parent = nil
					part.Parent = parent
				end
			end
		end
	end)
end

function ViewportModelCache.Clone(instance)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if not assets or not instance:IsDescendantOf(assets) then return instance:Clone() end
	local instance2 = object[instance]
	if not instance2 then
		instance2 = lean(instance)
		object[instance] = instance2
	end
	local clone = instance2:Clone()
	settle(clone)
	return clone
end

return ViewportModelCache