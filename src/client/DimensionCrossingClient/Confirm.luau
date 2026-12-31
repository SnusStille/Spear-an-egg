local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Confirm = {}

local function shared(childName)
	local Shared = ReplicatedStorage:FindFirstChild("Shared")
	local child = Shared and Shared:FindFirstChild(childName)
	local success, result = pcall(function() return require(child) end)
	return if success then result else nil
end

function Confirm.open(p, p2, data, data2, callback)
	local Shared = shared("UIKit")
	local Shared2 = shared("UIFeedback")
	if not Shared then
		task.defer(callback, false)
		return nil
	end
	local maid = p.Maid.new()
	local v = {}
	local function finish(p)
		if v.gone then return end
		v.gone = true
		maid:Clean()
		if p ~= nil then task.spawn(callback, p) end
	end
	function v.close()
		finish(nil)
	end

	pcall(function()
		local controls = require(LocalPlayer.PlayerScripts.PlayerModule):GetControls()
		controls:Disable()
		maid:Add(function() controls:Enable() end)
	end)
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoidRootPart then
		humanoid:MoveTo(humanoidRootPart.Position)
		humanoid:Move(Vector3.zero)
		humanoidRootPart.AssemblyLinearVelocity = Vector3.new(0, humanoidRootPart.AssemblyLinearVelocity.Y, 0)
		maid:Add(humanoid.Died:Connect(function()
			finish(nil)
		end))
	end
	maid:Add(LocalPlayer.CharacterRemoving:Connect(function()
		finish(nil)
	end))

	local new, main, pale = Shared.new, data.main, data.pale
	local gui = new("ScreenGui", {
		Name = "CrossingConfirm",
		ResetOnSpawn = false,
		DisplayOrder = 80,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, LocalPlayer.PlayerGui)
	local object = new("Frame", {
		Name = "Holder",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 16),
		Size = UDim2.fromOffset(400, 204),
		BackgroundTransparency = 1,
	}, gui)
	local object2 = new("UIScale", { Name = "Fit" }, object)
	local object3 = new("Frame", {
		Name = "Pop",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, object)
	local instance = new("UIScale", { Name = "Scale" }, object3)
	local flag = LocalPlayer:GetAttribute("RealmFinale") == "seen"
		and Workspace:GetAttribute("Dimension") ~= "Corruption"
	local function refit()
		local absoluteSize = gui.AbsoluteSize
		object2.Scale = math.min(
			math.clamp(absoluteSize.Y / 760, 0.9, 1.4),
			absoluteSize.X * 0.92 / 400,
			absoluteSize.Y * 0.8 / ((flag and 112 or 50) + 204)
		)
	end
	refit()
	maid:Add(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit))

	local guiObject = new("ImageLabel", {
		Name = "Glow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromScale(1.5, 1.9),
		BackgroundTransparency = 1,
		Image = "rbxassetid://82545537948804",
		ImageColor3 = main,
		ImageTransparency = 0.55,
		ZIndex = 1,
	}, object3)
	local object4 = new("Frame", {
		Name = "Shadow",
		Position = UDim2.fromOffset(4, 9),
		Size = UDim2.new(1, -8, 1, 0),
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 0.68,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, object3)
	new("UICorner", { CornerRadius = UDim.new(0, 20) }, object4)
	local object5 = new("Frame", {
		Name = "Rim",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, object3)
	new("UICorner", { CornerRadius = UDim.new(0, 18) }, object5)
	Shared.ink(object5, 3.5)
	local object6 = new("UIGradient", {
		Rotation = 25,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, main),
			ColorSequenceKeypoint.new(0.5, pale),
			ColorSequenceKeypoint.new(1, data.accent),
		}),
	}, object5)
	local object7 = new("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.new(1, -8, 1, -8),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, object3)
	new("UICorner", { CornerRadius = UDim.new(0, 14) }, object7)
	local panel = Shared.C.Panel
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(panel[1]:Lerp(main, 0.3), panel[2]:Lerp(Color3.fromRGB(16, 12, 30), 0.35)),
	}, object7)
	local studs = Shared.studs(object7, 22, 0.9, 3)
	new("UICorner", { CornerRadius = UDim.new(0, 14) }, studs)
	local Shared3 = shared("CardGlam")
	local v2 = Shared3 and Shared3.New(gui)
	if v2 then
		v2:Plate(object7, {
			r = 14,
			z = 3,
			top = main:Lerp(Color3.fromRGB(70, 36, 150), 0.45),
			mid = main:Lerp(Color3.fromRGB(34, 18, 80), 0.72),
			bot = Color3.fromRGB(16, 10, 36),
			blobs = { main, data.accent },
			blobAlpha = 0.42,
			motes = 12,
			every = 3.2,
			delay = 0.4,
		})
	end

	local object8 = new("Frame", {
		Name = "Crest",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 4),
		Size = UDim2.fromOffset(88, 88),
		BackgroundColor3 = main:Lerp(Color3.fromRGB(10, 8, 22), 0.55),
		BorderSizePixel = 0,
		ZIndex = 5,
	}, object3)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, object8)
	Shared.ink(object8, 4)
	local object9 = new("Frame", {
		Name = "Ring",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -5, 1, -5),
		BackgroundTransparency = 1,
		ZIndex = 7,
	}, object8)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, object9)
	local object10 = new(
		"UIStroke",
		{ Thickness = 3, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		object9
	)
	local object11 = new("UIGradient", { Color = object6.Color }, object10)
	local layer_1_Veil = p2.model:FindFirstChild("Layer_1_Veil", true)
	local surfaceGui = layer_1_Veil and layer_1_Veil:FindFirstChildWhichIsA("SurfaceGui")
	local list = {}
	for i, childName in ipairs({ "Swirl1", "Swirl2" }) do
		local child = surfaceGui and surfaceGui:FindFirstChild(childName)
		local object12 = new("ImageLabel", {
			Name = childName, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -8, 1, -8), BackgroundTransparency = 1,
			Image = if child
				then child.Image
				else i == 1 and "rbxassetid://139684211006477" or "rbxassetid://118439135624166",
			ImageColor3 = if child then child.ImageColor3 else main, ZIndex = 5 + (i - 1),
		}, object8)
		new("UICorner", { CornerRadius = UDim.new(1, 0) }, object12)
		list[i] = object12
	end
	local object12 = new("ImageLabel", {
		Name = "Heart",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.75, 0.75),
		BackgroundTransparency = 1,
		Image = "rbxassetid://82545537948804",
		ImageColor3 = pale,
		ImageTransparency = 0.08,
		ZIndex = 6,
	}, object8)

	if v2 then
		v2:Title(object3, data2.title, {
			size = 31,
			x = 16,
			y = 46,
			width = 368,
			z = 6,
			delay = 0.12,
			step = 0.018,
			wave = 2.8,
			ramp = { Color3.new(1, 1, 1), pale },
		})
	else
		Shared.Label(object3, data2.title, 31, {
			Name = "Title",
			Position = UDim2.fromOffset(16, 48),
			Size = UDim2.new(1, -32, 0, 36),
			ZIndex = 6,
		})
	end
	local _, v3 = Shared.Label(object3, data2.text, 18, {
		Name = "Text",
		Position = UDim2.fromOffset(16, 86),
		Size = UDim2.new(1, -32, 0, 24),
		ZIndex = 6,
		TextColor3 = pale,
	})
	v3.Thickness = 1.6
	local button = Shared.Button(object3, {
		name = "Stay",
		text = "STAY",
		textSize = 23,
		size = UDim2.fromOffset(148, 52),
		position = UDim2.new(0, 20, 1, -78),
		colors = Shared.C.Grey,
		z = 6,
		onClick = function()
			finish(false)
		end,
	})
	local button2 = Shared.Button(object3, {
		name = "Enter",
		text = data2.yes,
		textSize = 25,
		size = UDim2.fromOffset(198, 52),
		position = UDim2.new(1, -218, 1, -78),
		colors = { main:Lerp(Color3.new(1, 1, 1), 0.28), main:Lerp(Color3.fromRGB(20, 8, 60), 0.12) },
		z = 6,
		onClick = function()
			finish(true)
		end,
	})

	if flag then
		Shared.Button(object3, {
			name = "Story", text = "WATCH THE STORY AGAIN", textSize = 16, size = UDim2.fromOffset(236, 36), position = UDim2.new(0.5, -118, 1, 12),
			colors = Shared.C.Purple, z = 6,
			onClick = function()
				finish(false)
				task.delay(0.3, function() LocalPlayer:SetAttribute("RealmReplay", true) end)
			end,
		})
	end
	if v2 then
		v2:Sheen(button2.face, 10, { every = 2, dur = 0.75, delay = 0.7, alpha = 0.45, z = 12 })
	end

	local _lastInputType = UserInputService:GetLastInputType()
	if require(game:GetService("ReplicatedStorage").Shared.PadKit).On() then
		GuiService.SelectedObject = button2.hit
		maid:Add(function()
			if GuiService.SelectedObject == button2.hit or GuiService.SelectedObject == button.hit then
				GuiService.SelectedObject = nil
			end
		end)
	end
	maid:Add(UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonB then
			finish(false)
		end
	end))

	local reducedMotionEnabled = GuiService.ReducedMotionEnabled
	if reducedMotionEnabled then
		instance.Scale = 1
	else
		instance.Scale = 0.62
		TweenService:Create(instance, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1,
		}):Play()
	end
	if Shared2 then pcall(Shared2.Play, "Popup") end
	local elapsed = 0
	if not reducedMotionEnabled then
		maid:Add(RunService.RenderStepped:Connect(function(dt)
			elapsed += dt
			list[1].Rotation = elapsed * 46 % 360
			list[2].Rotation = -elapsed * 74 % 360
			object6.Rotation = elapsed * 40 % 360 + 25
			object11.Rotation = elapsed * 90 % 360
			guiObject.ImageTransparency = math.sin(elapsed * 2.4) * 0.08 + 0.56
			object12.Size = UDim2.fromScale(
				math.sin(elapsed * 3.1) * 0.06 + 0.75,
				math.sin(elapsed * 3.1) * 0.06 + 0.75
			)
		end))
	end
	maid:Add(function()
		button.hit.Active, button2.hit.Active = false, false
		if reducedMotionEnabled then
			gui:Destroy()
			return
		end
		TweenService:Create(instance, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Scale = 0.6,
		}):Play()
		task.delay(0.12, function() gui:Destroy() end)
	end)
	v.gui = gui
	return v
end

function Confirm.stepBack(p, p2)
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not humanoidRootPart then return end
	local _, value = p.fs(humanoidRootPart.Position)
	local vector = p.W(p2, math.clamp(value, -4, 4), 0)
	humanoid:MoveTo(Vector3.new(vector.X, humanoidRootPart.Position.Y, vector.Z))
end
return Confirm