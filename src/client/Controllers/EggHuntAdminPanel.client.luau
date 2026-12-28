local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local LiveEventConfig = require(Shared:WaitForChild("LiveEventConfig"))
if not LiveEventConfig.AdminUserIds or not LiveEventConfig.AdminUserIds[LocalPlayer.UserId] then
	return
end

local UIKit = require(Shared:WaitForChild("UIKit"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
require(Shared:WaitForChild("PetConfig"))
local EggHuntConfig = require(Shared:WaitForChild("EggHuntConfig"))
local MutationConfig = require(Shared:WaitForChild("MutationConfig"))
local OwnerAdmin = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("OwnerAdmin", 30)
if not OwnerAdmin then return end

local color = Color3.fromRGB(18, 18, 22)
local white = Color3.new(1, 1, 1)

local list = { "Random" }
local flag = false
local function worldName(world: string)
	local v = ZoneConfig.Get and ZoneConfig.Get(world)
	return if v and v.DisplayName then v.DisplayName else world
end
local list2 = { { label = "Random" } }
for _, combo in ipairs(EggHuntConfig.Combos) do
	table.insert(list2, {
		label = combo.Size .. " " .. MutationConfig.VisualName(combo.Visual),
		size = combo.Size,
		visual = combo.Visual,
	})
end
local v = 1
local v2 = 1

local eggHuntAdminPanel = Instance.new("ScreenGui")
eggHuntAdminPanel.Name = "EggHuntAdminPanel"
eggHuntAdminPanel.ResetOnSpawn = false
eggHuntAdminPanel.DisplayOrder = 60
eggHuntAdminPanel.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
eggHuntAdminPanel.Parent = LocalPlayer:WaitForChild("PlayerGui")

local function label(parent, text: string, textSize: number, position: UDim2, xOffset: number, yOffset: number)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Font = Enum.Font.FredokaOne
	textLabel.TextSize = textSize
	textLabel.TextColor3 = white
	textLabel.Text = text
	textLabel.Size = UDim2.fromOffset(xOffset, yOffset)
	textLabel.Position = position
	textLabel.AnchorPoint = Vector2.new(0.5, 0)
	textLabel.TextWrapped = true
	textLabel.ZIndex = 5
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.Thickness = 2
	uiStroke.Parent = textLabel
	textLabel.Parent = parent
	return textLabel
end

local window = Instance.new("Frame")
window.Name = "Window"
window.AnchorPoint = Vector2.new(0, 0.5)
window.Position = UDim2.new(0, 20, 0.5, 0)
window.Size = UDim2.fromOffset(380, 410)
window.BackgroundColor3 = white
window.Visible = false
window.Parent = eggHuntAdminPanel

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 16)
uiCorner.Parent = window
local uiStroke = Instance.new("UIStroke")
uiStroke.Thickness = 4
uiStroke.Color = color
uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
uiStroke.Parent = window
local uiGradient = Instance.new("UIGradient")
uiGradient.Rotation = 90
uiGradient.Color = ColorSequence.new(Color3.fromRGB(70, 36, 120), Color3.fromRGB(28, 14, 52))
uiGradient.Parent = window

label(window, "EGG HUNT TEST", 30, UDim2.new(0.5, 0, 0, 12), 340, 34)
UIKit.Close(window, {
	px = 44,
	position = UDim2.new(1, -10, 0, 10),
	anchor = Vector2.new(1, 0),
	z = 8,
	onClick = function() window.Visible = false end,
})

local textLabel = label(window, "", 22, UDim2.new(0.5, 0, 0, 62), 220, 40)
local textLabel2 = label(window, "", 22, UDim2.new(0.5, 0, 0, 112), 220, 40)
local textLabel3 = label(window, "", 22, UDim2.new(0.5, 0, 0, 162), 220, 40)
local list3 = { "Random", "Mythic", "Secret", "Divine", "Cosmic" }
local v3 = 1
local textLabel4 = label(window, "", 16, UDim2.new(0.5, 0, 0, 286), 350, 110)
textLabel4.TextYAlignment = Enum.TextYAlignment.Top
local function show()
	textLabel.Text = "World: " .. string.upper(v == 1 and "Random" or worldName(list[v]))
	textLabel2.Text = list2[v2].label
	textLabel3.Text = "Rarity: " .. string.upper(list3[v3])
end
local function arrow(from: number, to: number, onClick)
	UIKit.Button(window, {
		name = (from < 100 and "World" or from < 150 and "Combo" or "Rarity") .. (to < 0 and "Prev" or "Next"), text = to < 0
			and "<"
			or ">",
		textSize = 26, colors = UIKit.C.Blue,
		size = UDim2.fromOffset(46, 40), position = UDim2.new(0.5, to * 140, 0, from + 20), anchor = Vector2.new(0.5, 0.5), z = 6, onClick = onClick,
	})
end
arrow(62, -1, function()
	v = (v - 2) % #list + 1
	show()
end)
arrow(62, 1, function()
	v = v % #list + 1
	show()
end)
arrow(112, -1, function()
	v2 = (v2 - 2) % #list2 + 1
	show()
end)
arrow(112, 1, function()
	v2 = v2 % #list2 + 1
	show()
end)
arrow(162, -1, function()
	v3 = (v3 - 2) % #list3 + 1
	show()
end)
arrow(162, 1, function()
	v3 = v3 % #list3 + 1
	show()
end)
show()

local debounce = false
local text = ""
local endTime = 0
local function render(data, flag2: boolean?)
	local state = type(data) == "table" and data.state or nil
	if not flag2 and type(data) == "table" and data.ok == false and not state then return end
	if type(data) == "table" and type(data.worlds) == "table" then
		list = { "Random" }
		for _, world in ipairs(data.worlds) do
			table.insert(list, tostring(world))
		end
		flag = true
		if v > #list then v = 1 end
		show()
	end
	local texts = {}
	if flag2 and type(data) == "table" and data.ok == false and data.reason then
		text, endTime = "! " .. tostring(data.reason), os.clock() + 5
	elseif type(data) == "table" and data.id then
		text, endTime = "Started!", os.clock() + 3
	end
	if os.clock() < endTime then table.insert(texts, text) end
	if type(state) == "table" then
		if state.State == "None" then
			table.insert(texts, "No hunt. Next chance in " .. math.floor(tonumber(state.NextIn) or 0) .. " s")
		else
			table.insert(
				texts,
				("%s: %s %s (%s) in %s"):format(
					string.upper(tostring(state.State)),
					tostring(state.Size),
					MutationConfig.VisualName(tostring(state.Visual)),
					tostring(state.Rarity or "?"),
					worldName(tostring(state.World))
				)
			)
			if state.Holder then table.insert(texts, "Reserved by " .. tostring(state.Holder)) end
			if state.Winner then table.insert(texts, "Won by " .. tostring(state.Winner)) end
			if tonumber(state.ExpiresIn) and state.State ~= "Claimed" and state.State ~= "Expired" then
				table.insert(texts, "Expires in " .. math.max(0, math.floor(state.ExpiresIn)) .. " s")
			end
			table.insert(texts, "Hunters who landed there: " .. tostring(state.Participants or 0))
			table.insert(texts, "Next scheduled chance in " .. math.floor(tonumber(state.NextIn) or 0) .. " s")
		end
	end
	textLabel4.Text = table.concat(texts, "\n")
end

local lastTime = 0
local function call(p)
	local flag = p.op ~= "state"
	if debounce then
		if not flag then return end
		local startTime = os.clock()
		while debounce and os.clock() - startTime < 3 do
			task.wait()
		end
		if debounce then return end
	end
	debounce = true
	local duration = 0.36 - (os.clock() - lastTime)
	if duration > 0 then task.wait(duration) end
	lastTime = os.clock()
	local success, result = pcall(function() return OwnerAdmin:InvokeServer("egghunt", p) end)
	debounce = false
	if success then
		render(result, flag)
	elseif flag then
		textLabel4.Text = "! no answer"
	end
end
UIKit.Button(window, {
	name = "Start", text = "START NOW", textSize = 24, colors = UIKit.C.Green, size = UDim2.fromOffset(170, 50),
	position = UDim2.new(0.5, -90, 0, 236), anchor = Vector2.new(0.5, 0.5), z = 6,
	onClick = function()
		local item = list2[v2]
		task.spawn(call, {
			op = "start",
			world = if v > 1 then list[v] else nil,
			size = item.size,
			visual = item.visual,
			rarity = if v3 > 1 then list3[v3] else nil,
		})
	end,
})
UIKit.Button(window, {
	name = "Expire", text = "EXPIRE", textSize = 24, colors = UIKit.C.Red, size = UDim2.fromOffset(150, 50),
	position = UDim2.new(0.5, 90, 0, 236), anchor = Vector2.new(0.5, 0.5), z = 6, onClick = function()
		task.spawn(call, { op = "expire" })
	end,
})

local function toggle()
	window.Visible = not window.Visible
	if window.Visible then call({ op = "state", worlds = not flag or nil }) end
end
UIKit.Button(eggHuntAdminPanel, {
	name = "EggHuntToggle", text = "EGG HUNT", textSize = 18, colors = UIKit.C.Purple, size = UDim2.fromOffset(104, 34),
	position = UDim2.new(1, -10, 0.3, 0), anchor = Vector2.new(1, 0.5), z = 6, onClick = toggle,
})
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.F7 then
		toggle()
	end
end)

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local eggHuntToggle = eggHuntAdminPanel:FindFirstChild("EggHuntToggle")
local function sync()
	if eggHuntToggle then
		eggHuntToggle.Visible = PlayerGui:GetAttribute("EggHuntAnnouncing") ~= true
	end
end
PlayerGui:GetAttributeChangedSignal("EggHuntAnnouncing"):Connect(sync)
sync()

task.spawn(function()
	while eggHuntAdminPanel.Parent do
		task.wait(1)
		if window.Visible and not debounce and os.clock() - lastTime > 0.9 then
			call({ op = "state", worlds = not flag or nil })
		end
	end
end)