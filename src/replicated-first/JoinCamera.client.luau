local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

-- A quiet progress strip only on a slow first join. The platform loading
-- screen and the dimension transfer screen retain control of the camera.
task.delay(1.25, function()
	if LocalPlayer:GetAttribute("DataLoaded") or LocalPlayer:GetAttribute("TripFirst") then return end
	local playerGui = LocalPlayer:WaitForChild("PlayerGui", 8)
	if not playerGui or LocalPlayer:GetAttribute("DataLoaded") then return end
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "CollectionLoading", false, 50
	local strip = Instance.new("TextLabel")
	strip.AnchorPoint, strip.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -28)
	strip.Size = UDim2.new(0.85, 0, 0, 46)
	strip.Text, strip.Font, strip.TextSize = "Loading your collection…", Enum.Font.FredokaOne, 17
	strip.TextColor3, strip.BackgroundColor3 = Color3.fromRGB(255, 242, 188), Color3.fromRGB(28, 25, 55)
	strip.BorderSizePixel, strip.Parent = 0, gui
	Instance.new("UICorner", strip).CornerRadius = UDim.new(0, 14)
	Instance.new("UISizeConstraint", strip).MaxSize = Vector2.new(340, 46)
	local edge = Instance.new("UIStroke", strip)
	edge.ApplyStrokeMode, edge.Thickness, edge.Color = Enum.ApplyStrokeMode.Border, 2, Color3.fromRGB(239, 170, 53)
	gui.Parent = playerGui
	local start = os.clock()
	while gui.Parent and not LocalPlayer:GetAttribute("DataLoaded") and os.clock() - start < 58 do
		if os.clock() - start > 8 then strip.Text = "Waiting for your saved progress…" end
		task.wait(0.25)
	end
	if gui.Parent and LocalPlayer:GetAttribute("DataLoaded") then
		strip.Text = "Collection ready!"
		task.wait(0.6)
	end
	gui:Destroy()
end)

local CameraMinZoomDistance = LocalPlayer.CameraMinZoomDistance
local CameraMaxZoomDistance = LocalPlayer.CameraMaxZoomDistance
local flag = false
if CameraMaxZoomDistance >= 15 and CameraMinZoomDistance < 15 then
	LocalPlayer.CameraMaxZoomDistance = 15
	LocalPlayer.CameraMinZoomDistance = 15
	flag = true
end
local function releaseZoom()
	if not flag then return end
	flag = false

	if LocalPlayer.CameraMaxZoomDistance == 15 then
		LocalPlayer.CameraMaxZoomDistance = CameraMaxZoomDistance
	end
	if LocalPlayer.CameraMinZoomDistance == 15 then
		LocalPlayer.CameraMinZoomDistance = CameraMinZoomDistance
	end
end

local function alignBehind(humanoidRootPart)
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera or currentCamera.CameraType ~= Enum.CameraType.Custom then return end
	local distance = math.clamp((currentCamera.CFrame.Position - currentCamera.Focus.Position).Magnitude, 6, 60)
	local vector3 = Vector3.new(humanoidRootPart.CFrame.LookVector.X, 0, humanoidRootPart.CFrame.LookVector.Z)
	if vector3.Magnitude < 0.1 then return end
	vector3 = vector3.Unit
	local target = humanoidRootPart.Position + Vector3.new(0, 1.5, 0)

	currentCamera.CFrame = CFrame.lookAt(
		target - vector3 * distance * 0.94 + Vector3.new(0, distance * 0.34, 0),
		target
	)
end

local flag2 = true
local function onCharacter(character)
	local v = flag2
	flag2 = false
	local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 10)
	if not humanoidRootPart then
		if v then
			releaseZoom()
		end
		return
	end

	if v then
		local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
		local currentCamera = Workspace.CurrentCamera
		if humanoid and currentCamera then
			currentCamera.CameraSubject = nil
			currentCamera.CameraSubject = humanoid
		end
	end
	local position = humanoidRootPart.Position
	local startTime = os.clock()
	while os.clock() - startTime < 3 and character.Parent and (humanoidRootPart.Position - position).Magnitude < 8 do
		RunService.Heartbeat:Wait()
	end
	if character.Parent and (humanoidRootPart.Position - position).Magnitude >= 8 then
		RunService.RenderStepped:Wait()
		alignBehind(humanoidRootPart)
	end
	if v then
		RunService.RenderStepped:Wait()
		RunService.RenderStepped:Wait()
		RunService.RenderStepped:Wait()
		releaseZoom()
	end
end

if LocalPlayer.Character then task.spawn(onCharacter, LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(onCharacter)