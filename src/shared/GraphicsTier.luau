local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local GraphicsTier = {}
GraphicsTier.Settings = {
	full = {
		particles = 1,
		sceneryParticles = true,
		idleSpears = nil,
		cullK = 1,
		petStep = false,
		machineK = 1,
		shadows = true,
		bloom = true,
		sunRays = true,
		dof = true,
		blur = true,
		decorLights = true,
		decorBeams = true,
		auras = 8,
		titleGap = 1,
		letters = 1,
		glowAnim = 10,
		glowHalo = 1,
		glowGap = 1 / 31,
		boneGap = 1,
		petGap = 1 / 95,
	},

	mobile = {
		particles = 0.6,
		sceneryParticles = true,
		idleSpears = 3,
		cullK = 0.65,
		petStep = true,
		machineK = 0.6,
		shadows = true,
		bloom = true,
		sunRays = false,
		dof = false,
		blur = true,
		decorLights = true,
		decorBeams = true,
		auras = 6,
		titleGap = 1,
		letters = 1,
		glowAnim = 8,
		glowHalo = 1,
		glowGap = 1 / 31,
		boneGap = 1,
		petGap = 1 / 62,
	},

	perf = {
		particles = 0.25,
		sceneryParticles = false,
		idleSpears = 1,
		cullK = 0.45,
		petStep = true,
		machineK = 0.35,
		shadows = false,
		bloom = false,
		sunRays = false,
		dof = false,
		blur = false,
		decorLights = false,
		decorBeams = false,
		auras = 2,
		titleGap = 2.4,
		letters = 0.45,
		glowAnim = 3,
		glowHalo = 0.5,
		glowGap = 0.0625,
		boneGap = 2.2,
		petGap = 1 / 31,
	},
}

function GraphicsTier.IsMobileDevice()
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

function GraphicsTier.Tier()
	local localPlayer = Players.LocalPlayer
	if not localPlayer then return "full" end
	if RunService:IsStudio() then
		local gfxTierTest = localPlayer:GetAttribute("GfxTierTest")
		if gfxTierTest == "full" or gfxTierTest == "mobile" or gfxTierTest == "perf" then
			return gfxTierTest
		end
	end
	if localPlayer:GetAttribute("PerformanceMode") == true then return "perf" end
	if GraphicsTier.IsMobileDevice() then return "mobile" end
	return "full"
end

function GraphicsTier.Get()
	return GraphicsTier.Settings[GraphicsTier.Tier()]
end

local bindableEvent = Instance.new("BindableEvent")
GraphicsTier.Changed = bindableEvent.Event
local LocalPlayer = Players.LocalPlayer
if LocalPlayer then
	local lastValue = GraphicsTier.Tier()
	local function check()
		local tier = GraphicsTier.Tier()
		if tier ~= lastValue then
			lastValue = tier
			bindableEvent:Fire(tier)
		end
	end
	LocalPlayer:GetAttributeChangedSignal("PerformanceMode"):Connect(check)
	LocalPlayer:GetAttributeChangedSignal("GfxTierTest"):Connect(check)
	UserInputService.LastInputTypeChanged:Connect(check)
end

return GraphicsTier