local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end

if game:GetService("ReplicatedStorage"):GetAttribute("StudioAsNewPlayer") == true then return end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DevSplitTest = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("DevSplitTest", 15)
if not DevSplitTest then return end

local splitDevPanel = Instance.new("ScreenGui")
splitDevPanel.Name = "SplitDevPanel"
splitDevPanel.ResetOnSpawn = false
splitDevPanel.DisplayOrder = 5

local frame = Instance.new("Frame")
frame.AnchorPoint = Vector2.new(1, 0)
frame.Position = UDim2.new(1, -8, 0, 6)
frame.Size = UDim2.fromOffset(156, 0)
frame.AutomaticSize = Enum.AutomaticSize.Y
frame.BackgroundColor3 = Color3.fromRGB(20, 22, 34)
frame.BackgroundTransparency = 0.25
frame.Parent = splitDevPanel
local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 10)
uiCorner.Parent = frame
local uiPadding = Instance.new("UIPadding")
uiPadding.PaddingTop = UDim.new(0, 6)
uiPadding.PaddingBottom = UDim.new(0, 6)
uiPadding.PaddingLeft = UDim.new(0, 6)
uiPadding.PaddingRight = UDim.new(0, 6)
uiPadding.Parent = frame
local uiListLayout = Instance.new("UIListLayout")
uiListLayout.Padding = UDim.new(0, 3)
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.Parent = frame

local guiObject
local guiObjects = {}
local texts = { Secret = "-", Rarity = "random", Perfect = "-", Divine = "-", Awakening = "-" }
local function refresh()
	local v = texts.Awakening ~= "-" and "AWAKENING (not awarded)"
		or texts.Divine ~= "-" and "DIVINE (not awarded)"
		or texts.Secret ~= "-" and "SECRET (void)"
		or texts.Rarity
	guiObject.Text = "next: " .. v .. (texts.Perfect ~= "-" and " / PERFECT" or "")
end

local layoutOrder = 0
local function header(text: string)
	layoutOrder += 1
	local textLabel = Instance.new("TextLabel")
	textLabel.LayoutOrder = layoutOrder
	textLabel.Size = UDim2.new(1, 0, 0, 14)
	textLabel.BackgroundTransparency = 1
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextSize = 10
	textLabel.TextWrapped = true
	textLabel.TextColor3 = Color3.fromRGB(255, 220, 120)
	textLabel.Text = text
	textLabel.Parent = frame
	return textLabel
end
local function button(text: string, backgroundColor: Color3, key: string, p)
	layoutOrder += 1
	local textButton = Instance.new("TextButton")
	textButton.LayoutOrder = layoutOrder
	textButton.Size = UDim2.new(1, 0, 0, 18)
	textButton.BackgroundColor3 = backgroundColor
	textButton.Font = Enum.Font.GothamBold
	textButton.TextSize = 11
	textButton.TextColor3 = Color3.new(1, 1, 1)
	textButton.Text = text
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 6)
	uiCorner.Parent = textButton
	textButton.Parent = frame
	table.insert(guiObjects, textButton)
	textButton.Activated:Connect(function()
		DevSplitTest:FireServer(key, p)
		texts[key] = text
		refresh()
	end)
end

layoutOrder += 1
local textButton = Instance.new("TextButton")
textButton.LayoutOrder = layoutOrder
textButton.Size = UDim2.new(1, 0, 0, 16)
textButton.BackgroundTransparency = 1
textButton.Font = Enum.Font.GothamBold
textButton.TextSize = 10
textButton.TextColor3 = Color3.fromRGB(255, 220, 120)
textButton.Text = "STUDIO TEST  -"
textButton.Parent = frame
local visible = true
textButton.Activated:Connect(function()
	visible = not visible
	textButton.Text = visible and "STUDIO TEST  -" or "STUDIO TEST  +"
	for _, guiObject in ipairs(guiObjects) do
		guiObject.Visible = visible
	end
end)

local LocalPlayer = Players.LocalPlayer
local function grid(list, p: string, p2: number, callback)
	layoutOrder += 1
	local frame2 = Instance.new("Frame")
	frame2.LayoutOrder = layoutOrder
	frame2.BackgroundTransparency = 1
	frame2.Size = UDim2.new(1, 0, 0, 0)
	frame2.AutomaticSize = Enum.AutomaticSize.Y
	local uiGridLayout = Instance.new("UIGridLayout")
	uiGridLayout.CellPadding = UDim2.fromOffset(2, 2)
	uiGridLayout.CellSize = UDim2.new(1 / p2, -2, 0, 16)
	uiGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiGridLayout.Parent = frame2
	for layoutOrder2, item in ipairs(list) do
		local textButton = Instance.new("TextButton")
		textButton.LayoutOrder = layoutOrder2
		textButton.BackgroundColor3 = item[3]
		textButton.Font = Enum.Font.GothamBold
		textButton.TextSize = 9
		textButton.TextColor3 = Color3.new(1, 1, 1)
		textButton.Text = item[1]
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0, 5)
		uiCorner.Parent = textButton
		textButton.Parent = frame2
		textButton.Activated:Connect(function()
			DevSplitTest:FireServer(p, item[2])
			callback(item[2])
		end)
	end
	frame2.Parent = frame
	table.insert(guiObjects, frame2)
end
local fromRGB = Color3.fromRGB
table.insert(guiObjects, header("Preview animal (not awarded)"))
grid({
	{ "Common", "Common", fromRGB(120, 120, 120) }, { "Rare", "Rare", fromRGB(60, 130, 230) },
	{ "Epic", "Epic", fromRGB(150, 70, 220) },
	{ "Legend", "Legendary", fromRGB(230, 150, 30) }, { "Mythic", "Mythic", fromRGB(220, 60, 120) },
	{ "Secret", "Secret", fromRGB(16, 16, 20) },
	{ "Off", "Off", fromRGB(70, 40, 40) },
}, "PreviewRarity", 3, function() end)
local list = {
	"Any", "Meadow", "Forest", "Desert", "Volcano", "Savanna", "Jungle", "Lagoon", "Frostpeak", "Primeval",
	"Abyss", "JadeRuins", "Paradise", "Umbral", "Wasteland", "Celestial", "ShatteredReality",
}
local v = 1
layoutOrder += 1
local textButton2 = Instance.new("TextButton")
textButton2.LayoutOrder = layoutOrder
textButton2.Size = UDim2.new(1, 0, 0, 16)
textButton2.BackgroundColor3 = fromRGB(40, 90, 70)
textButton2.Font = Enum.Font.GothamBold
textButton2.TextSize = 9
textButton2.TextColor3 = Color3.new(1, 1, 1)
textButton2.Text = "World: Any  >"
local uiCorner2 = Instance.new("UICorner")
uiCorner2.CornerRadius = UDim.new(0, 5)
uiCorner2.Parent = textButton2
textButton2.Parent = frame
table.insert(guiObjects, textButton2)
textButton2.Activated:Connect(function()
	v = v % #list + 1
	textButton2.Text = "World: " .. list[v] .. "  >"
	DevSplitTest:FireServer("PreviewWorld", list[v])
end)
table.insert(guiObjects, header("Size"))
grid({
	{ "Normal", "Normal", fromRGB(90, 90, 100) }, { "Big", "Big", fromRGB(70, 150, 90) },
	{ "Huge", "Huge", fromRGB(60, 140, 170) },
	{ "Giant", "Giant", fromRGB(150, 110, 40) }, { "Colossal", "Colossal", fromRGB(170, 70, 60) },
	{ "Titan", "Titan", fromRGB(200, 160, 40) },
}, "PreviewSize", 3, function() end)
table.insert(guiObjects, header("Mutation"))
grid({
	{ "Normal", "Normal", fromRGB(90, 90, 100) }, { "Golden", "Golden", fromRGB(210, 160, 40) },
	{ "Chrome", "Chrome", fromRGB(150, 160, 175) },
	{ "Void", "Void", fromRGB(70, 30, 120) }, { "Rainbow", "Rainbow", fromRGB(200, 70, 160) },
	{ "Universe", "Astral", fromRGB(40, 60, 170) },
}, "PreviewVisual", 3, function() end)
local textLabel = header("")
textLabel.TextColor3 = fromRGB(170, 230, 190)
textLabel.TextSize = 9
textLabel.Size = UDim2.new(1, 0, 0, 26)
table.insert(guiObjects, textLabel)
local function prefresh()
	local devPrevRarity = LocalPlayer:GetAttribute("DevPrevRarity")
	local devPrevNote = LocalPlayer:GetAttribute("DevPrevNote")
	if not devPrevRarity then
		textLabel.Text = "preview: off"
		return
	end
	local devPrevSize = LocalPlayer:GetAttribute("DevPrevSize") or "Normal"
	local devPrevVisual = LocalPlayer:GetAttribute("DevPrevVisual") or "Normal"
	if devPrevVisual == "Astral" then devPrevVisual = "Universe" end
	if devPrevNote then
		textLabel.Text = tostring(devPrevNote)
	else
		textLabel.Text = "next: " .. tostring(LocalPlayer:GetAttribute("DebugPreviewPet") or "?") .. "\n"
			.. devPrevSize .. " / " .. devPrevVisual
	end
end
for _, attributeName in ipairs({ "DevPrevRarity", "DevPrevSize", "DevPrevVisual", "DevPrevNote", "DebugPreviewPet" }) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(prefresh)
end
prefresh()

table.insert(guiObjects, header("Secret (next throw)"))
button("Secret: Void Anomaly", Color3.fromRGB(16, 16, 20), "Secret", true)

table.insert(guiObjects, header("Awakening (next throw)"))
button("Titan Universe Sovereign", Color3.fromRGB(96, 60, 200), "Awakening", true)
table.insert(guiObjects, header("Divine (next throw)"))
button("Divine: Ocean Sovereign", Color3.fromRGB(214, 160, 40), "Divine", true)
table.insert(guiObjects, header("Throw (next)"))
button("Perfect", Color3.fromRGB(70, 160, 255), "Perfect", true)
table.insert(guiObjects, header("Rarity (next throw)"))
button("Common", Color3.fromRGB(120, 120, 120), "Rarity", "Common")
button("Legendary", Color3.fromRGB(230, 150, 30), "Rarity", "Legendary")
button("Mythic", Color3.fromRGB(220, 60, 120), "Rarity", "Mythic")
guiObject = header("")
guiObject.TextColor3 = Color3.fromRGB(200, 210, 230)
guiObject.TextSize = 9
guiObject.Size = UDim2.new(1, 0, 0, 24)
table.insert(guiObjects, guiObject)
refresh()

visible = false
textButton.Text = "STUDIO TEST  +"
for _, guiObject2 in ipairs(guiObjects) do
	guiObject2.Visible = false
end

local localPlayer = Players.LocalPlayer
localPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if localPlayer:GetAttribute("IsThrowing") == true then
		texts.Secret = "-"
		texts.Rarity = "random"
		texts.Perfect = "-"
		texts.Divine = "-"
		texts.Awakening = "-"
		refresh()
	end
end)

splitDevPanel.Parent = localPlayer:WaitForChild("PlayerGui")