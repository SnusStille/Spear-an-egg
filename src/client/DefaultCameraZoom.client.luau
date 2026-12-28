local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local function widen()
	if LocalPlayer.CameraMaxZoomDistance < 18 then return end
	local cameraMinZoomDistance = LocalPlayer.CameraMinZoomDistance
	if cameraMinZoomDistance >= 18 then return end
	RunService.RenderStepped:Wait()
	RunService.RenderStepped:Wait()
	RunService.RenderStepped:Wait()
	LocalPlayer.CameraMinZoomDistance = 18
	local startTime = os.clock()
	local currentCamera = workspace.CurrentCamera
	while
		os.clock() - startTime < 1.5
		and currentCamera
		and (currentCamera.CFrame.Position - currentCamera.Focus.Position).Magnitude < 17.5
	do
		RunService.RenderStepped:Wait()
	end
	if LocalPlayer.CameraMinZoomDistance == 18 then
		LocalPlayer.CameraMinZoomDistance = cameraMinZoomDistance
	end
end

(LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart", 10)
task.wait(0.3)
widen()