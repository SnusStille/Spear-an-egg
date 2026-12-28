local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local studioShowcase = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("StudioShowcase", 15)
if not studioShowcase then return end
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Controllers = script.Parent:WaitForChild("Controllers")
local ThrowModules = Controllers:WaitForChild("ThrowModules")
local PowerMeter = require(ThrowModules:WaitForChild("PowerMeter"))
local ClaimPrompt = require(ThrowModules:WaitForChild("ClaimPrompt"))
local CineHud = require(ThrowModules:WaitForChild("CineHud"))
local function ask(p: string, p2, p3)
	return studioShowcase:InvokeServer(p, p2, p3)
end

local debounce = false
local flag = false
local function wait(duration: number): boolean
	local startTime = os.clock()
	while os.clock() - startTime < duration do
		if flag then return false end
		task.wait()
	end
	return not flag
end
local function untilTrue(predicate, duration: number): boolean
	local startTime = os.clock()
	while not predicate() do
		if os.clock() - startTime > duration then return false end
		if flag and duration < 60 then return false end
		task.wait()
	end
	return true
end

local function throw(data)
	ask("spear", data.spear)
	if not wait(0.5) then return end
	if not ask("throw", data) then
		warn("[Showcase] this throw was not prepared, so it is not thrown:", data.name)
	elseif not untilTrue(PowerMeter.IsActive, 12) then
		warn("[Showcase] no power meter:", data.name)
		ask("off")
	elseif not wait(data.meter or 1.1) then
		ask("off")
	elseif LocalPlayer:GetAttribute("DebugPreviewPet") ~= data.pet then
		warn("[Showcase] the preview is gone, no throw")
	else
		LocalPlayer:SetAttribute("DebugThrowNow", true)
		untilTrue(function() return LocalPlayer:GetAttribute("IsThrowing") == true end, 5)
		untilTrue(function()
			return ClaimPrompt.IsOpen() or LocalPlayer:GetAttribute("IsThrowing") ~= true
		end, 90)
		wait(data.hold or 1.6)
		ClaimPrompt.ForceAll()
		untilTrue(function() return LocalPlayer:GetAttribute("IsThrowing") ~= true end, 15)
		ask("off")
		wait(0.7)
	end
end
local function giantEgg(data)
	ask("spear", data.spear)
	if not wait(0.5) then return end
	local function phase()
		local giantEgg2 = ReplicatedStorage:GetAttribute("GiantEgg")
		return type(giantEgg2) == "string" and giantEgg2:match('"phase":"(%w+)"') or nil
	end
	ask("egg", data.world)
	if not untilTrue(function()
		return phase() == "fight"
	end, 8) then
		return
	end
	wait(0.9)
	LocalPlayer:SetAttribute("DebugEgg", nil)
	LocalPlayer:SetAttribute("DebugEgg", "join")
	wait(2.2)
	LocalPlayer:SetAttribute("DebugEgg", "hold")
	wait(data.fight or 9)
	ask("egghp", 2500)
	untilTrue(function()
		return phase() ~= "fight"
	end, 12)
	LocalPlayer:SetAttribute("DebugEgg", "free")
	untilTrue(function()
		return phase() == nil
	end, 14)
	wait(0.6)
end

local function glide(callback, time: number, fieldOfView: number)
	local currentCamera = Workspace.CurrentCamera
	local cameraType, currentCameraFieldOfView = currentCamera.CameraType, currentCamera.FieldOfView
	local startTime = os.clock()
	pcall(CineHud.HideAll)
	RunService:BindToRenderStep("ShowcaseCamera", Enum.RenderPriority.Camera.Value + 5, function()
		local progress = math.clamp((os.clock() - startTime) / time, 0, 1)
		currentCamera.CameraType = Enum.CameraType.Scriptable
		currentCamera.CFrame, currentCamera.FieldOfView = callback(progress), fieldOfView
	end)
	wait(time)
	RunService:UnbindFromRenderStep("ShowcaseCamera")
	currentCamera.CameraType = cameraType
	currentCamera.FieldOfView = currentCameraFieldOfView
	pcall(CineHud.Show)
end
local function pen(p)
	local instance = ask("home")
	if not instance then return end
	local petRoamArea = instance:WaitForChild("PetRoamArea", 5)
	local ownerSpawn = instance:WaitForChild("OwnerSpawn", 5)
	if not petRoamArea or not ownerSpawn then return end
	if not wait(1.2) then return end
	local position = petRoamArea.Position
	local offset = ownerSpawn.Position - position
	local v = math.atan2(offset.X, offset.Z)
	local max = math.max(petRoamArea.Size.X, petRoamArea.Size.Z)
	glide(function(x): CFrame
		local angle = v + math.rad(96 - 50 * x)
		local product = max * (1.06 - 0.1 * x)
		local vector3 = Vector3.new(
			position.X + math.sin(angle) * product,
			ownerSpawn.Position.Y + max * (0.36 - 0.08 * x),
			position.Z + math.cos(angle) * product
		)
		return CFrame.lookAt(vector3, Vector3.new(position.X, ownerSpawn.Position.Y + 8, position.Z))
	end, p.time or 7, 60)
end
local function machines(data)
	ask("spear", data.spear)
	ask("machine", data.tiers[1])
	if not wait(0.5) then return end
	ask("train")
	untilTrue(function() return LocalPlayer:GetAttribute("IsTraining") == true end, 5)
	wait(data.each + 1)
	for i = 2, #data.tiers do
		ask("machine", data.tiers[i])
		if not wait(data.each) then
			break
		end
	end
	local trainingStop = ReplicatedStorage.Remotes:FindFirstChild("TrainingStop")
	if trainingStop then trainingStop:FireServer() end
	wait(1.2)
	ask("machine", "Riftbreaker")
end
local function shop(p)
	local spearShopApi = Controllers:WaitForChild("SpearShopController"):WaitForChild("SpearShopApi", 5)
	if not spearShopApi then return end
	spearShopApi:Invoke("Open")
	wait(1.1)
	for _, id in ipairs(p.ids) do
		spearShopApi:Invoke("Scroll", id)
		if not wait(0.75) then
			break
		end
	end
	wait(0.8)
	spearShopApi:Invoke("Close")
	wait(0.5)
end

local list = {
	{
		label = "Golden cut",
		run = throw,
		name = "Golden cut",
		spear = "Genesis_Twins",
		pet = "Celestial_5",
		distance = 8050,
	},
	{
		label = "Galaxy T-Rex",
		run = throw,
		name = "Galaxy T-Rex",
		spear = "Godslayer_Spear",
		pet = "Primeval_4",
		mutation = "Huge:Astral",
		distance = 3300,
	},
	{ label = "Giant egg", run = giantEgg, spear = "Genesis_Twins", world = "Volcano" },
	{
		label = "Dragon",
		run = throw,
		name = "Dragon",
		spear = "Celestial_Spear",
		pet = "Volcano_6",
		mutation = "Big:Golden",
		distance = 760,
	},
	{
		label = "Cosmic",
		run = throw,
		name = "Cosmic",
		spear = "Genesis_Twins",
		pet = "ShatteredReality_6",
		distance = 8800,
	},
	{ label = "Full pen", run = pen },
	{
		label = "Trainers",
		run = machines,
		spear = "Godslayer_Spear",
		tiers = { "Gold", "Cosmic", "Andromeda", "Omniverse", "Riftbreaker" },
		each = 2.6,
	},
	{ label = "Spear shop", run = shop, ids = {} },
}

local success, result = pcall(function() return require(ReplicatedStorage.Shared.SpearCatalog) end)
if success and result and type(result.List) == "table" then
	local len = #result.List
	for i = math.max(1, len - 9), len - 1, 3 do
		table.insert(list[8].ids, result.List[i].Id)
	end
	for _, id in ipairs({ "Celestial_Spear", "Genesis_Twins", "Godslayer_Spear" }) do
		table.insert(list[8].ids, id)
	end
end

local studioShowcaseGui = Instance.new("ScreenGui")
studioShowcaseGui.Name, studioShowcaseGui.ResetOnSpawn, studioShowcaseGui.DisplayOrder, studioShowcaseGui.IgnoreGuiInset = "StudioShowcaseGui", false, 400, true
local frame = Instance.new("Frame")
frame.AnchorPoint, frame.Position, frame.Size = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -150), UDim2.fromOffset(620, 148)
frame.BackgroundColor3 = Color3.fromRGB(20, 22, 34)
frame.BackgroundTransparency = 0.1
frame.Parent = studioShowcaseGui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)
local function button(
	text: string,
	xOffset: number,
	yOffset: number,
	xOffset2: number,
	yOffset2: number,
	textSize: number,
	backgroundColor: Color3
)
	local textButton = Instance.new("TextButton")
	local fredokaOne = Enum.Font.FredokaOne
	local white = Color3.new(1, 1, 1)
	textButton.Text = text
	textButton.Font = fredokaOne
	textButton.TextSize = textSize
	textButton.TextColor3 = white
	local udim = UDim2.fromOffset(xOffset, yOffset)
	local udim_2 = UDim2.fromOffset(xOffset2, yOffset2)
	textButton.Position = udim
	textButton.Size = udim_2
	textButton.BackgroundColor3 = backgroundColor
	textButton.Parent = frame
	Instance.new("UICorner", textButton).CornerRadius = UDim.new(0, 9)
	return textButton
end
local textButton = button("SHOWCASE", 12, 12, 596, 56, 30, Color3.fromRGB(76, 176, 60))
local function hideTools()
	for _, childName in ipairs({ "SplitDevPanel", "StudioPurchaseTestGui", "DevBuildBadge" }) do
		local screenGui = PlayerGui:FindFirstChild(childName)
		if screenGui and screenGui:IsA("ScreenGui") then screenGui.Enabled = false end
	end
end
local childNames = {
	"MainHUD", "QuickInventory", "SettingsTopbar", "LiveEventHUD", "LiveEventAdmin", "TitleUnlockToast",
}
local screenGuiSet = {}
local function clean()
	hideTools()
	for _, childName in ipairs(childNames) do
		local screenGui = PlayerGui:FindFirstChild(childName)
		if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then
			screenGuiSet[screenGui] = true
			screenGui.Enabled = false
		end
	end
	local huntGui = PlayerGui:FindFirstChild("HuntGui")
	if huntGui then
		for _, label in ipairs(huntGui:GetDescendants()) do
			if label:IsA("TextLabel") and label.Text:find("DEV PREVIEW", 1, true) then
				label.Visible = false
			end
		end
	end
end
local function play(list)
	if debounce then return end
	debounce, flag = true, false
	studioShowcaseGui.Enabled = false
	local heartbeatConnection = RunService.Heartbeat:Connect(clean)
	wait(1.5)
	for _, item in ipairs(list) do
		if flag then
			break
		end
		LocalPlayer:SetAttribute("ShowcaseScene", item.label)
		local success, result = pcall(item.run, item)
		if not success then warn("[Showcase]", item.label, result) end
	end
	LocalPlayer:SetAttribute("ShowcaseScene", nil)
	pcall(ask, "off")
	heartbeatConnection:Disconnect()
	for k in pairs(screenGuiSet) do
		if k.Parent then k.Enabled = true end
	end
	table.clear(screenGuiSet)
	debounce = false
	studioShowcaseGui.Enabled = true
end
for i, item in ipairs(list) do
	local textButton2 = button(
		i .. "  " .. item.label,
		12 + (i - 1) % 4 * 150,
		math.floor((i - 1) / 4) * 34 + 76,
		146,
		30,
		15,
		Color3.fromRGB(58, 64, 92)
	)
	textButton2.Activated:Connect(function() play({ item }) end)
end
textButton.Activated:Connect(function() play(list) end)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or input.KeyCode ~= Enum.KeyCode.K then return end
	if debounce then
		flag = true
	else
		play(list)
	end
end)
textButton.Text = "GETTING READY..."
studioShowcaseGui.Parent = PlayerGui
task.spawn(function()
	local prepare = ask("prepare")
	hideTools()
	studioShowcaseGui.Enabled = false
	pcall(shop, list[8])
	studioShowcaseGui.Enabled = true
	textButton.Text = prepare == "ok" and "SHOWCASE  (K)" or "NOT READY: " .. tostring(prepare)
end)
LocalPlayer:GetAttributeChangedSignal("ShowcasePlay"):Connect(function()
	local showcasePlay = LocalPlayer:GetAttribute("ShowcasePlay")
	if type(showcasePlay) ~= "number" then return end
	LocalPlayer:SetAttribute("ShowcasePlay", nil)
	task.spawn(play, if list[showcasePlay] then { list[showcasePlay] } else list)
end)