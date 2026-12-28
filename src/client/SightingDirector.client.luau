local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
if workspace:GetAttribute("Dimension") == "Corruption" then return end
local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local v = RunService:IsStudio()
if not v then
	pcall(function()
		local DevBuild = require(Shared:WaitForChild("DevBuild"))
		v = DevBuild.IsDev() and DevBuild.IsAllowed(LocalPlayer.UserId)
	end)
end
if not v then return end
local Sightings = require(Shared:WaitForChild("Sightings"))
local list = { { "Meadow", -72 }, { "Jungle", -1478 }, { "Paradise", -5452 } }
LocalPlayer:GetAttributeChangedSignal("SightTest"):Connect(function()
	local sightTest = tonumber(LocalPlayer:GetAttribute("SightTest"))
	if not sightTest or not list[sightTest] or Sightings.Playing then return end
	LocalPlayer:SetAttribute("SightTest", nil)
	LocalPlayer:SetAttribute("SightOut", "running")
	Sightings.Prepare()
	local startTime = os.clock()
	while not Sightings.Ready() and os.clock() - startTime < 25 do
		task.wait(0.1)
	end
	local currentCamera = workspace.CurrentCamera
	local cframe, z = currentCamera.CFrame, list[sightTest][2]
	local MapConfig = require(Shared:WaitForChild("MapConfig"))
	local vector3 = Vector3.new(5, MapConfig.GroundY(z) + 11, z)
	pcall(function() LocalPlayer:RequestStreamAroundAsync(vector3, 8) end)
	task.spawn(function()
		while LocalPlayer:GetAttribute("SightOut") == "running" do
			pcall(function() LocalPlayer:RequestStreamAroundAsync(vector3, 4) end)
			task.wait(0.5)
		end
	end)
	local v, v2 = Sightings.Play(sightTest, {
		zone = list[sightTest][1],
		base = CFrame.lookAt(vector3, Vector3.new(0, MapConfig.GroundY(z - 40) + 5, z - 40)),
		test = true,
	})
	currentCamera.CFrame = cframe
	LocalPlayer:SetAttribute("SightOut", tostring(v) .. " " .. tostring(v2))
end)