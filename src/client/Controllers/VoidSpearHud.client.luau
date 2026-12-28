local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local TutorialGuideAssets = require(Shared:WaitForChild("TutorialGuideAssets"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local VoidSpear = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("VoidSpear")
local fromRGB, newVector2 = Color3.fromRGB, Vector2.new

local white = Color3.new(1, 1, 1)
local color = fromRGB(12, 6, 22)

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end
local function words(frame, text: string, textSize: number, position: UDim2, size: UDim2, thickness: number)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1, Font = Enum.Font.FredokaOne, Text = text, TextSize = textSize, TextColor3 = white, Position = position, Size = size,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
	}, frame)
	new("UIStroke", { Thickness = thickness, Color = color, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
	return textLabel
end

local frame = new("Frame", {
	Name = "VoidSpearHud",
	BackgroundTransparency = 1,
	AnchorPoint = newVector2(0, 1),
	Position = UDim2.new(0, 4, 0, -14),
	Size = UDim2.fromOffset(100, 54),
	Visible = false,
	ZIndex = 4,
})
local frame2 = new("Frame", {
	Name = "Body",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 4,
}, frame)
new("UICorner", { CornerRadius = UDim.new(0, 16) }, frame2)
new("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, fromRGB(74, 44, 122)),
		ColorSequenceKeypoint.new(0.55, fromRGB(34, 19, 60)),
		ColorSequenceKeypoint.new(1, fromRGB(17, 9, 32)),
	}),
}, frame2)
local uiStroke = new(
	"UIStroke",
	{ Thickness = 2.6, Color = white, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	frame2
)
local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, fromRGB(196, 150, 255)),
	ColorSequenceKeypoint.new(0.5, fromRGB(104, 56, 214)),
	ColorSequenceKeypoint.new(1, fromRGB(196, 150, 255)),
})
local colorSequence2 = ColorSequence.new({
	ColorSequenceKeypoint.new(0, fromRGB(255, 240, 170)),
	ColorSequenceKeypoint.new(0.5, fromRGB(236, 160, 40)),
	ColorSequenceKeypoint.new(1, fromRGB(255, 240, 170)),
})
local uiGradient = new("UIGradient", { Color = colorSequence }, uiStroke)
local frame3 = new("Frame", {
	Name = "Clip",
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	Position = UDim2.fromOffset(3, 0),
	Size = UDim2.new(1, -6, 1, 0),
	ZIndex = 5,
}, frame2)
local textLabel = words(frame3, "x0", 25, UDim2.fromOffset(52, 0), UDim2.new(0, 60, 1, 0), 2.4)
local textLabel2 = words(frame3, "×100 LUCK", 23, UDim2.fromOffset(98, 7), UDim2.fromOffset(190, 23), 2.4)
local uiGradient2 = new("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new(fromRGB(196, 255, 150), fromRGB(76, 224, 92)),
}, textLabel2)
local textLabel3 = words(frame3, "TAP TO USE", 14, UDim2.fromOffset(98, 30), UDim2.fromOffset(190, 16), 1.8)
textLabel3.TextColor3 = fromRGB(222, 210, 255)
local frame4 = new("Frame", {
	Name = "Light",
	BackgroundColor3 = white,
	BackgroundTransparency = 0.72,
	BorderSizePixel = 0,
	AnchorPoint = newVector2(0.5, 0.5),
	Position = UDim2.fromScale(-0.4, 0.5),
	Size = UDim2.new(0, 26, 2.2, 0),
	Rotation = 20,
	ZIndex = 5,
}, frame3)
new("UIGradient", {
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, frame4)

local imageLabel = new("ImageLabel", {
	Name = "Glow",
	BackgroundTransparency = 1,
	Image = "rbxassetid://90975140206299",
	ImageColor3 = fromRGB(190, 130, 255),
	ImageTransparency = 0.1,
	AnchorPoint = newVector2(0.5, 0.5),
	Position = UDim2.fromOffset(28, 27),
	Size = UDim2.fromOffset(52, 52),
	ZIndex = 5,
}, frame2)
local imageLabel2 = new("ImageLabel", {
	Name = "Icon",
	BackgroundTransparency = 1,
	Image = "rbxassetid://117669271733962",
	ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = newVector2(0.5, 0.5),
	Position = UDim2.fromOffset(28, 27),
	Size = UDim2.fromOffset(48, 48),
	ZIndex = 7,
}, frame2)
local textButton = new("TextButton", {
	Name = "Hit",
	Text = "",
	BackgroundTransparency = 1,
	AutoButtonColor = false,
	Position = UDim2.fromOffset(-8, -12),
	Size = UDim2.new(1, 16, 1, 22),
	ZIndex = 9,
}, frame)
textButton:SetAttribute("NoUIFeedback", true)

local lastReady = false
local endTime = 0
local flag = false
local flag2 = false
local currentCharges = -1
local v = 0
local function charges(): number
	return math.max(0, math.floor(tonumber(LocalPlayer:GetAttribute("LuckCharges")) or 0))
end
local function allowed(): boolean
	local animalsGui = PlayerGui:FindFirstChild("AnimalsGui")
	if animalsGui and animalsGui.Enabled then return false end
	return charges() > 0
		and (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) <= 0
		and LocalPlayer:GetAttribute("DataLoaded") == true
end
local function say(text: string, text2: string, flag: boolean)
	textLabel2.Text = text
	textLabel3.Text = text2
	if flag then
		uiGradient2.Color = ColorSequence.new(fromRGB(255, 244, 178), fromRGB(255, 190, 62))
	else
		uiGradient2.Color = ColorSequence.new(fromRGB(196, 255, 150), fromRGB(76, 224, 92))
	end
	uiGradient.Color = if flag then colorSequence2 else colorSequence
end
local function speak()
	if lastReady then
		say("GO TO THE THROW LINE", "×100 LUCK NEXT THROW", true)
		textLabel2.TextSize = 17
		textLabel2.Position = UDim2.fromOffset(98, 9)
		return
	end
	say("×100 LUCK", "TAP TO USE", false)
	textLabel2.TextSize = 23
	textLabel2.Position = UDim2.fromOffset(98, 7)
end
speak()

local v2
local function lineSpot(): (Vector3?, Vector3?)
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local map = workspace:FindFirstChild("Map")
	local field = map and map:FindFirstChild("Field")
	local throwLine = field and field:FindFirstChild("ThrowLine")
	local throwZone = throwLine and throwLine:FindFirstChild("ThrowZone")
	if not humanoidRootPart or not throwZone then return nil, nil end
	local localPoint = throwZone.CFrame:PointToObjectSpace(humanoidRootPart.Position)
	local y = humanoidRootPart.Position.Y - 2.8
	local worldPoint = throwZone.CFrame:PointToWorldSpace(Vector3.new(
		math.clamp(localPoint.X, -throwZone.Size.X / 2 + 4, throwZone.Size.X / 2 - 4),
		0,
		math.clamp(localPoint.Z, -throwZone.Size.Z / 2 + 1, throwZone.Size.Z / 2 - 1)
	))
	return
		Vector3.new(humanoidRootPart.Position.X, y, humanoidRootPart.Position.Z),
		Vector3.new(worldPoint.X, y, worldPoint.Z)
end
local function dropTrail()
	if v2 then
		v2.part:Destroy()
		v2 = nil
	end
end
local function stepTrail()
	local position, vector = lineSpot()
	if not position or not vector or (vector - position).Magnitude < 5 then
		dropTrail()
		return
	end
	if not v2 then
		local part = new("Part", {
			Name = "VoidGuide",
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
			Transparency = 1,
			Size = Vector3.one,
		}, workspace:FindFirstChild("Effects") or workspace)
		local attachment = new("Attachment", {}, part)
		local attachment2 = new("Attachment", {}, part)
		local beam = new("Beam", {
			Attachment0 = attachment2, Attachment1 = attachment, Texture = TutorialGuideAssets.Trail, TextureMode = Enum.TextureMode.Static, TextureLength = 3.4,
			TextureSpeed = -1.5, Width0 = 2.5, Width1 = 2.5, FaceCamera = false, Segments = 12, LightEmission = 0.35, LightInfluence = 0, Brightness = 1.6,

			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.12, 0.1),
				NumberSequenceKeypoint.new(0.88, 0.1),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, part)
		v2 = { part = part, a0 = attachment, a1 = attachment2, beam = beam }
	end
	local direction = (vector - position).Unit
	local unit = direction:Cross(Vector3.yAxis).Unit
	v2.part.CFrame = CFrame.new(position)

	v2.a0.WorldCFrame = CFrame.fromMatrix(position + direction * 2 + Vector3.new(0, 0.12, 0), direction, unit)
	v2.a1.WorldCFrame = CFrame.fromMatrix(vector + Vector3.new(0, 0.12, 0), direction, unit)
end

local xOffset = 100
local v3 = 0
local v4 = 1
local v5 = 0
local v6 = 1
local v7 = 0
local startTime = os.clock()
local lastTime = -10
local renderSteppedConnection
local function spring(p: number, p2: number, p3: number, p4: number, p5: number, p6: number): (number, number)
	local product = p4 * math.sqrt(math.max(1e-6, 1 - p5 * p5))
	local v = math.exp(-p5 * p4 * p6)
	local cos = math.cos(product * p6)
	local sin = math.sin(product * p6)
	local difference = p - p3
	local ratio = (p2 + p5 * p4 * difference) / product
	return p3 + v * (difference * cos + ratio * sin), v * (p2 * cos - (p5 * p4 * ratio + product * difference) * sin)
end
local function step(dt: number)
	local now = os.clock()
	local allowed2 = allowed()
	if not allowed2 and v4 > 0.985 then
		frame.Visible = false
		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
		dropTrail()
		return
	end
	dt = math.min(dt, 0.05)
	local reducedMotionEnabled = GuiService.ReducedMotionEnabled
	local v8 = lastReady or flag or now < endTime
	local currentXOffset, v9 = xOffset, v3
	local sum = (v8 and 276 or 100) + v
	local v10 = math.exp(dt * -12.299999999999999)
	local cos = math.cos(dt * 8.585452812752512)
	local sin = math.sin(dt * 8.585452812752512)
	local difference = currentXOffset - sum
	local v11 = (v9 + difference * 12.299999999999999) / 8.585452812752512
	local sum2 = sum + v10 * (difference * cos + v11 * sin)
	local product = v10 * (v9 * cos - (v11 * 12.299999999999999 + difference * 8.585452812752512) * sin)

	xOffset = sum2
	v3 = product
	local v12 = v4
	local v13 = v5
	local v14 = if allowed2 then 0 else 1
	local v15 = math.exp(dt * -8.64)
	local cos2 = math.cos(dt * 8.327688754990787)
	local sin2 = math.sin(dt * 8.327688754990787)
	local difference2 = v12 - v14
	local v16 = (v13 + difference2 * 8.64) / 8.327688754990787
	local sum3 = v14 + v15 * (difference2 * cos2 + v16 * sin2)
	local product2 = v15 * (v13 * cos2 - (v16 * 8.64 + difference2 * 8.327688754990787) * sin2)

	v4 = sum3
	v5 = product2
	local v17 = v6
	local v18 = v7
	local v19 = if flag2 then 0.94 elseif flag then 1.03 else 1
	local v20 = math.exp(dt * -18.2)
	local cos3 = math.cos(dt * 18.56771391421141)
	local sin3 = math.sin(dt * 18.56771391421141)
	local difference3 = v17 - v19
	local v21 = (v18 + difference3 * 18.2) / 18.56771391421141
	local sum4 = v19 + v20 * (difference3 * cos3 + v21 * sin3)
	local product3 = v20 * (v18 * cos3 - (v21 * 18.2 + difference3 * 18.56771391421141) * sin3)

	v6 = sum4
	v7 = product3
	frame.Size = UDim2.fromOffset(xOffset, 54)
	local elapsed = now - startTime

	local elapsed2 = now - lastTime
	local v22
	if reducedMotionEnabled or elapsed2 > 1.3 then
		v22 = 0
	else
		v22 = math.sin(elapsed2 * 2 * math.pi * 2.3) * math.exp(-elapsed2 * 4)
	end
	frame.Position = UDim2.new(0, 4, 0, v4 * 96 + -14)
	imageLabel2.Rotation = (reducedMotionEnabled and 0 or math.sin(elapsed * 1.5) * 4) - v22 * 18
	imageLabel.ImageTransparency = 0.18 - math.sin(elapsed * 2.4) * 0.16 - math.abs(v22) * 0.1
	local rounded = math.round(v6 * 48)
	imageLabel2.Size = UDim2.fromOffset(rounded, rounded)
	uiGradient.Rotation = elapsed * (lastReady and 150 or 60) % 360
	local v23 = elapsed % 4.6 / 0.85
	frame4.Position = UDim2.fromScale(if v23 < 1 and not reducedMotionEnabled then -0.25 + 1.5 * v23 else -0.5, 0.5)
	if elapsed2 > (if lastReady then 2.4 else 6) then lastTime = now end
	if
		lastReady
		and LocalPlayer:GetAttribute("InThrowCinematic") ~= true
		and LocalPlayer:GetAttribute("IsThrowing") ~= true
	then
		stepTrail()
		return
	end
	dropTrail()
end
local function wake(kind: string)
	if allowed() and not renderSteppedConnection then
		frame.Visible = true
		v4, v5 = 1, 0
		if kind ~= "quiet" then endTime = math.max(endTime, os.clock() + 7) end
		renderSteppedConnection = RunService.RenderStepped:Connect(step)
	end
end
local function setReady(ready: boolean)
	if ready == lastReady then return end
	lastReady = ready
	LocalPlayer:SetAttribute("VoidWanted", if ready then true else nil)
	speak()
	lastTime = os.clock()
	if not ready then
		dropTrail()
	end
end
local function refresh()
	local charges2 = charges()
	textLabel.Text = "x" .. (charges2 > 999 and "999+" or tostring(charges2))
	v = if charges2 > 999 then 32 elseif charges2 > 99 then 17 else 0
	textLabel.Size = UDim2.new(0, v + 60, 1, 0)
	textLabel2.Position, textLabel3.Position = UDim2.fromOffset(v + 98, 7), UDim2.fromOffset(v + 98, 30)
	if math.max(currentCharges, 0) < charges2 or currentCharges < 0 and charges2 > 0 then
		endTime = os.clock() + 7
		lastTime = os.clock()
	end
	if LocalPlayer:GetAttribute("DataLoaded") == true then currentCharges = charges2 end
	if charges2 <= 0 then
		setReady(false)
	end
	wake(nil)
end
textButton.MouseEnter:Connect(function()
	if game:GetService("UserInputService"):GetLastInputType() ~= Enum.UserInputType.Touch then
		flag = true
		UIFeedback.Play("Hover")
	end
end)
textButton.MouseLeave:Connect(function()
	flag = false
	flag2 = false
end)
textButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		flag2 = true
	end
end)
textButton.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		flag2 = false
		if input.UserInputType == Enum.UserInputType.Touch then flag = false end
	end
end)
textButton.Activated:Connect(function()
	if not allowed() then return end
	UIFeedback.Play("Click")
	endTime = 0
	setReady(not lastReady)
end)

LocalPlayer:GetAttributeChangedSignal("VoidWanted"):Connect(function()
	local voidWanted = LocalPlayer:GetAttribute("VoidWanted") == true
	if voidWanted ~= lastReady then
		setReady(voidWanted)
	end
end)
for _, attributeName in ipairs({ "LuckCharges", "TutorialStep", "DataLoaded" }) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(refresh)
end
LocalPlayer.CharacterAdded:Connect(function()
	dropTrail()
end)
local QuickInventory = PlayerGui:WaitForChild("QuickInventory", 120)
local quickInventoryHolder = QuickInventory and QuickInventory:WaitForChild("Holder", 30)
if not quickInventoryHolder then return end
frame.Parent = quickInventoryHolder
task.spawn(function()
	local animalsGui = PlayerGui:WaitForChild("AnimalsGui", 120)
	if animalsGui then
		animalsGui:GetPropertyChangedSignal("Enabled"):Connect(function()
			wake("quiet")
		end)
	end
end)
refresh()