local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local studioPurchaseTest = Remotes:WaitForChild("StudioPurchaseTest", 30)
if not studioPurchaseTest then return end
local ProductCatalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ProductCatalog"))

local FredokaOne = Enum.Font.FredokaOne
local function mk(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end

local screenGui = mk("ScreenGui", {
	Name = "StudioPurchaseTestGui",
	ResetOnSpawn = false,
	DisplayOrder = 200,
	IgnoreGuiInset = true,
})

local Height = game:GetService("GuiService").TopbarInset.Height
local textButton = mk("TextButton", {
	Text = "PURCHASE TESTS (STUDIO)", Font = FredokaOne, TextSize = 12, TextColor3 = Color3.new(1, 1, 1),
	BackgroundColor3 = Color3.fromRGB(150, 30, 160), Size = UDim2.fromOffset(170, 22), Position = UDim2.fromOffset(8, Height + 2),
}, screenGui)
mk("UICorner", { CornerRadius = UDim.new(0, 8) }, textButton)
local frame = mk("Frame", {
	Visible = false, BackgroundColor3 = Color3.fromRGB(20, 20, 30), BackgroundTransparency = 0.05,
	Size = UDim2.fromOffset(620, 520), Position = UDim2.fromOffset(8, Height + 28),
}, screenGui)
local CurrentCamera = workspace.CurrentCamera
local vector = if CurrentCamera then CurrentCamera.ViewportSize else Vector2.new(1280, 720)
mk("UIScale", { Scale = math.clamp(math.min((vector.X - 16) / 620, (vector.Y - Height - 36) / 520), 0.4, 1) }, frame)

mk("UICorner", { CornerRadius = UDim.new(0, 10) }, frame)
mk("TextLabel", {
	BackgroundTransparency = 1, Font = FredokaOne, TextSize = 14, TextColor3 = Color3.fromRGB(255, 200, 80), TextWrapped = true, Text = "SIMULATED PURCHASES - no Robux, no Roblox transaction. Tests the server reward handlers only. Use an isolated test profile (ServerStorage attribute StudioTestProfile).",

	Size = UDim2.new(1, -16, 0, 34), Position = UDim2.fromOffset(8, 4), TextXAlignment = Enum.TextXAlignment.Left,
}, frame)
local textLabel = mk("TextLabel", {
	BackgroundColor3 = Color3.fromRGB(8, 8, 12), Font = Enum.Font.Code, TextSize = 13, TextColor3 = Color3.fromRGB(180, 255, 180), TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Text = "",
	Size = UDim2.new(1, -16, 0, 120), Position = UDim2.new(0, 8, 1, -128),
}, frame)
local scrollingFrame = mk("ScrollingFrame", {
	BackgroundTransparency = 1, Size = UDim2.new(1, -16, 1, -240), Position = UDim2.fromOffset(8, 100),
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 6,
}, frame)
mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, scrollingFrame)

local function say(text: string)
	textLabel.Text = os.date("%H:%M:%S") .. "  " .. text
end
local function call(p: string, value, p2)
	local success, result = pcall(function() return studioPurchaseTest:InvokeServer(p, value, p2) end)
	if not success then
		say("ERROR " .. tostring(result))
		return nil
	end
	say(
		p .. " " .. tostring(value or "") .. " -> "
			.. (
				pcall(HttpService.JSONEncode, HttpService, result) and HttpService:JSONEncode(result)
				or tostring(result)
			)
	)
	return result
end
local function btn(frame, text: string, xOffset: number, backgroundColor: Color3, onActivated)
	local textButton = mk("TextButton", {
		Text = text,
		Font = FredokaOne,
		TextSize = 12,
		TextColor3 = Color3.new(1, 1, 1),
		BackgroundColor3 = backgroundColor,
		Size = UDim2.fromOffset(xOffset, 22),
	}, frame)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, textButton)
	textButton.Activated:Connect(onActivated)
	return textButton
end

local frame2 = mk("Frame", {
	BackgroundTransparency = 1,
	Size = UDim2.new(1, -16, 0, 26),
	Position = UDim2.fromOffset(8, 42),
}, frame)
mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4) }, frame2)
btn(frame2, "STATE", 60, Color3.fromRGB(60, 90, 160), function() call("State") end)
btn(frame2, "POLICY: RESTRICT", 120, Color3.fromRGB(170, 70, 40), function() call("Policy", false) end)
btn(frame2, "POLICY: ALLOW", 100, Color3.fromRGB(40, 140, 70), function() call("Policy", true) end)
btn(frame2, "POLICY: REAL", 90, Color3.fromRGB(80, 80, 100), function() call("Policy", nil) end)
btn(frame2, "FAIL NEXT 2 SAVES", 120, Color3.fromRGB(170, 40, 40), function() call("FailSaves", 2) end)
btn(frame2, "CLEAR PASSES", 100, Color3.fromRGB(90, 60, 120), function()
	for _, value in ipairs({ "x2Cash", "x2Power", "x2Luck" }) do
		call("RemovePass", value)
	end
end)

local frame3 = mk("Frame", {
	BackgroundTransparency = 1,
	Size = UDim2.new(1, -16, 0, 24),
	Position = UDim2.fromOffset(8, 70),
}, frame)
mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4) }, frame3)
local simMode = false
local guiObject
guiObject = btn(frame3, "SHOP SIMULATION: ?", 200, Color3.fromRGB(40, 120, 170), function()
	local result = call("SimMode", not simMode)
	if result then
		simMode = result.SimMode == true
		guiObject.Text = "SHOP SIMULATION: " .. (simMode and "ON" or "OFF")
	end
end)
btn(frame3, "RESET TEST PROFILE (kicks)", 200, Color3.fromRGB(190, 50, 50), function()
	local result = call("ResetProfile")
	if result and not result.ok then
		say("Reset refused: only works on an isolated test profile (ServerStorage StudioTestProfile)")
	end
end)
task.spawn(function()
	local result = call("SimState")
	if result then
		simMode = result.SimMode == true
		guiObject.Text = "SHOP SIMULATION: " .. (simMode and "ON" or "OFF")
	end
end)

local purchaseIds = {}
for layoutOrder, item in ipairs(ProductCatalog.Items) do
	local frame4 = mk("Frame", {
		BackgroundColor3 = Color3.fromRGB(36, 36, 52),
		Size = UDim2.new(1, -8, 0, 26),
		LayoutOrder = layoutOrder,
	}, scrollingFrame)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, frame4)
	local v = item.Kind == "Blocked" and "BLOCKED" or item.Id == 0 and "no id" or "id " .. item.Id
	mk("TextLabel", {
		BackgroundTransparency = 1, Font = FredokaOne, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left,
		Text = ("%s  [%s, %d R$, %s]"):format(item.Key, item.Kind, item.Robux, v), Size = UDim2.new(1, -330, 1, 0), Position = UDim2.fromOffset(6, 0),
	}, frame4)
	local frame5 = mk("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(320, 22),
		Position = UDim2.new(1, -324, 0, 2),
	}, frame4)
	mk(
		"UIListLayout",
		{
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 3),
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
		},
		frame5
	)
	btn(frame5, "SIMULATE BUY", 92, Color3.fromRGB(40, 150, 70), function()
		local result = call("Receipt", item.Key)
		if result and result.PurchaseId then purchaseIds[item.Key] = result.PurchaseId end
	end)
	btn(frame5, "REPEAT RECEIPT", 96, Color3.fromRGB(150, 120, 30), function()
		if purchaseIds[item.Key] then
			call("Receipt", item.Key, purchaseIds[item.Key])
			return
		end
		say("simulate a buy first")
	end)
	btn(frame5, "CANCEL", 54, Color3.fromRGB(110, 60, 60), function() call("Cancel", item.Key) end)
	btn(frame5, "CHECK", 50, Color3.fromRGB(60, 90, 160), function()
		call("Prompt", item.Key)
		if item.Random and item.Kind ~= "Spin" then call("Odds", item.Key) end
	end)
end

textButton.Activated:Connect(function() frame.Visible = not frame.Visible end)
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")