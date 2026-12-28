local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local AdminEventConfig = require(Shared:WaitForChild("AdminEventConfig"))
if not game:GetService("RunService"):IsStudio() and LocalPlayer.UserId ~= game.CreatorId and LocalPlayer.UserId ~= AdminEventConfig.OwnerUserId then return end
local UIKit = require(Shared:WaitForChild("UIKit"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local LiveEventAdmin = Remotes:WaitForChild("LiveEventAdmin", 30)
local OwnerAdmin = Remotes:WaitForChild("OwnerAdmin", 30)
if not LiveEventAdmin then return end
local isStudio = RunService:IsStudio()

local color = Color3.fromRGB(28, 28, 30)
local color2 = Color3.fromRGB(18, 18, 20)
local color3 = Color3.fromRGB(44, 44, 48)
local color4 = Color3.fromRGB(88, 30, 40)
local color5 = Color3.fromRGB(62, 62, 68)
local color6 = Color3.fromRGB(240, 240, 242)
local color7 = Color3.fromRGB(170, 170, 178)
local color8 = Color3.fromRGB(238, 92, 92)
local color9 = Color3.fromRGB(110, 214, 126)
local color10 = Color3.fromRGB(255, 196, 90)
local font = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
local font2 = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium)
local FredokaOne = Enum.Font.FredokaOne

local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function corner(parent, offset)
	new("UICorner", { CornerRadius = UDim.new(0, offset) }, parent)
end
local function stroke(parent, color, thickness)
	return new(
		"UIStroke",
		{ Color = color, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		parent
	)
end
local function text(frame, items)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1, FontFace = font2, TextSize = 15, TextColor3 = color6,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
	}, frame)
	for k, item in pairs(items) do
		textLabel[k] = item
	end
	return textLabel
end

local screenGui = new("ScreenGui", {
	Name = "AdminEventPanel",
	ResetOnSpawn = false,
	DisplayOrder = 1100,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, LocalPlayer:WaitForChild("PlayerGui"))

local frame = new("Frame", {
	Name = "Window", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0), Size = UDim2.fromOffset(420, 10),
	AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = color,
	Visible = false,
}, screenGui)
corner(frame, 14)
stroke(frame, color5)
local uiScale = new("UIScale", {}, frame)
new("UIPadding", {
	PaddingLeft = UDim.new(0, 16),
	PaddingRight = UDim.new(0, 16),
	PaddingTop = UDim.new(0, 14),
	PaddingBottom = UDim.new(0, 14),
}, frame)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, frame)
local count = 0
local function nextOrder()
	count += 1
	return count
end

local frame2 = new(
	"Frame",
	{ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = nextOrder() },
	frame
)
text(frame2, { Text = "Celestial Raid Control", FontFace = font, TextSize = 20, Size = UDim2.new(1, -40, 1, 0) })
local textButton = new("TextButton", {
	Text = "X", FontFace = font, TextSize = 16, TextColor3 = color7, BackgroundColor3 = color3, AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(30, 30),
	AutoButtonColor = true,
}, frame2)
corner(textButton, 8)
text(frame, {
	Text = "Global control: every server follows these buttons.",
	TextColor3 = color7,
	TextSize = 13,
	Size = UDim2.new(1, 0, 0, 16),
	LayoutOrder = nextOrder(),
})
local function divider()
	new(
		"Frame",
		{ BackgroundColor3 = color5, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 1), LayoutOrder = nextOrder() },
		frame
	)
end
divider()

local frame3 = new(
	"Frame",
	{ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), LayoutOrder = nextOrder() },
	frame
)
text(frame3, { Text = "Event status", FontFace = font, Size = UDim2.new(0.5, 0, 1, 0) })
local textLabel = text(frame3, {
	Text = "-",
	TextXAlignment = Enum.TextXAlignment.Right,
	TextColor3 = color7,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 0),
	Size = UDim2.new(0.6, 0, 1, 0),
})

local frame4 = new(
	"Frame",
	{ BackgroundColor3 = color2, Size = UDim2.new(1, 0, 0, 104), LayoutOrder = nextOrder() },
	frame
)
corner(frame4, 10)
stroke(frame4, color5)
text(frame4, {
	Text = "LIVE EVENT BEGINS IN",
	TextXAlignment = Enum.TextXAlignment.Center,
	TextSize = 13,
	TextColor3 = color7,
	Position = UDim2.fromOffset(0, 12),
	Size = UDim2.new(1, 0, 0, 16),
})
local textLabel2 = text(frame4, {
	Text = "--:--",
	TextXAlignment = Enum.TextXAlignment.Center,
	Font = FredokaOne,
	TextSize = 34,
	Position = UDim2.fromOffset(0, 32),
	Size = UDim2.new(1, 0, 0, 38),
})
local textLabel3 = text(frame4, {
	Text = "",
	TextXAlignment = Enum.TextXAlignment.Center,
	TextSize = 13,
	TextColor3 = color7,
	Position = UDim2.fromOffset(0, 74),
	Size = UDim2.new(1, 0, 0, 18),
})

local frame5 = new(
	"Frame",
	{ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = nextOrder() },
	frame
)
new(
	"UIListLayout",
	{ FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder },
	frame5
)
local minutes = 3
local textButtons = {}
local function renderChips()
	for k, textButton in pairs(textButtons) do
		textButton.BackgroundColor3 = if k == minutes then color4 else color3
		textButton.TextColor3 = if k == minutes then color6 else color7
	end
end
for i = 1, 5 do
	local textButton2 = new("TextButton", {
		Text = i .. "m",
		FontFace = font,
		TextSize = 15,
		Size = UDim2.new(0.2, -5, 1, 0),
		LayoutOrder = i,
		AutoButtonColor = true,
	}, frame5)
	corner(textButton2, 8)
	stroke(textButton2, color5)
	textButton2.Activated:Connect(function()
		minutes = i
		renderChips()
	end)
	textButtons[i] = textButton2
end
renderChips()

local function bigButton(text2, textColor, backgroundColor)
	local textButton = new("TextButton", {
		Text = text2, FontFace = font, TextSize = 16, TextColor3 = textColor or color6, BackgroundColor3 = backgroundColor
			or Color3.new(0, 0, 0),
		Size = UDim2.new(1, 0, 0, 46), LayoutOrder = nextOrder(),
		AutoButtonColor = true,
	}, frame)
	corner(textButton, 10)
	stroke(textButton, color5)
	return textButton
end
local textButton2 = bigButton("Close throwing area & start countdown")
local frame6 = new(
	"Frame",
	{ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = nextOrder() },
	frame
)
local textButton3 = new("TextButton", {
	Text = "Set countdown to 3m",
	FontFace = font,
	TextSize = 14,
	TextColor3 = color6,
	BackgroundColor3 = color3,
	Size = UDim2.new(0.62, -4, 1, 0),
	AutoButtonColor = true,
}, frame6)
corner(textButton3, 8)
local textButton4 = new("TextButton", {
	Text = "+1 min",
	FontFace = font,
	TextSize = 14,
	TextColor3 = color6,
	BackgroundColor3 = color3,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 0),
	Size = UDim2.new(0.38, -4, 1, 0),
	AutoButtonColor = true,
}, frame6)
corner(textButton4, 8)
local textButton5 = bigButton("Start Celestial Raid")
local textButton6 = bigButton("Cancel event & restore gameplay", color8, color)
local textButton7 = bigButton("EMERGENCY STOP", color6, Color3.fromRGB(150, 28, 36))

local textLabel4 = text(frame, {
	Text = "",
	TextSize = 13,
	TextColor3 = color7,
	TextWrapped = true,
	Size = UDim2.new(1, 0, 0, 34),
	LayoutOrder = nextOrder(),
})
divider()
text(frame, {
	Text = "Global server health",
	TextSize = 13,
	TextColor3 = color7,
	Size = UDim2.new(1, 0, 0, 16),
	LayoutOrder = nextOrder(),
})
local function statRow(text2)
	local frame7 = new(
		"Frame",
		{ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = nextOrder() },
		frame
	)
	text(frame7, { Text = text2, FontFace = font, TextSize = 14, Size = UDim2.new(0.6, 0, 1, 0) })
	return text(frame7, {
		Text = "-",
		TextSize = 14,
		TextColor3 = color7,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0.6, 0, 1, 0),
	})
end
local guiObject = statRow("Acknowledged servers")
local guiObject2 = statRow("Players finishing existing throws")
local guiObject3 = statRow("Event-ready players")
local guiObject4 = statRow("Global state")
local textLabel5 = text(frame, {
	Text = "", TextSize = 12, TextColor3 = color7, TextWrapped = true, Size = UDim2.new(1, 0, 0, 10), AutomaticSize = Enum.AutomaticSize.Y,
	FontFace = Font.new("rbxasset://fonts/families/RobotoMono.json"), TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = nextOrder(),
})
local textButton8, textButton9
if isStudio and OwnerAdmin then
	divider()
	local frame7 = new(
		"Frame",
		{ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), LayoutOrder = nextOrder() },
		frame
	)
	textButton8 = new("TextButton", {
		Text = "STUDIO: local Phase 1 (me as hunter)",
		FontFace = font,
		TextSize = 13,
		TextColor3 = color6,
		BackgroundColor3 = Color3.fromRGB(60, 40, 90),
		Size = UDim2.new(0.66, -4, 1, 0),
		AutoButtonColor = true,
	}, frame7)

	corner(textButton8, 8)
	textButton9 = new("TextButton", {
		Text = "local reset",
		FontFace = font,
		TextSize = 13,
		TextColor3 = color6,
		BackgroundColor3 = color3,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0.34, -4, 1, 0),
		AutoButtonColor = true,
	}, frame7)

	corner(textButton9, 8)
end
local v
local v2 = 0
local state
local debounce = false

local function serverNow()
	return os.clock() + v2
end
local function raidRec()
	local state = v and v.state
	return state and state.raid
end
local function clockText(p: number): string
	p = math.max(0, math.ceil(p))
	return string.format("%02d:%02d", p // 60, p % 60)
end

local function invoke(cmd, p)
	local success, result = pcall(function() return LiveEventAdmin:InvokeServer(cmd, p) end)
	if not success then return nil, tostring(result) end
	return result, nil
end

local function waitingAck(): boolean
	return state ~= nil and state.v ~= nil and os.clock() - state.sentAt < 25
end

local function poll()
	local now = os.clock()
	local result = invoke("servers", { fresh = waitingAck() })
	local now2 = os.clock()
	if type(result) == "table" then
		v = result
		if tonumber(result.now) then v2 = result.now - (now + now2) / 2 end
	end
end

local function send(cmd, options)
	if debounce then return end
	debounce = true
	options = options or {}
	options.cmdId = HttpService:GenerateGUID(false)
	state = { cmd = cmd, cmdId = options.cmdId, sentAt = os.clock() }
	textLabel4.Text = ("%s: sending..."):format(cmd)
	textLabel4.TextColor3 = color7
	local result, v = invoke(cmd, options)
	if not result then
		task.wait(1)
		result, v = invoke(cmd, options)
	end

	debounce = false
	if not result then
		state.refused, state.reason = true, "no answer: " .. tostring(v)
	elseif result.ok == false then
		state.refused, state.reason = true, tostring(result.reason)
	else
		state.v = tonumber(result.v)
		state.rev = result.rev
	end
	task.spawn(poll)
end

local nowsByState = {}
local function confirmTap(textButton, text2, callback)
	textButton.Activated:Connect(function()
		if debounce or not textButton.Active then return end
		local now = os.clock()
		if nowsByState[textButton] and now - nowsByState[textButton] < 3 then
			nowsByState[textButton] = nil
			textButton.Text = text2
			callback()
		else
			nowsByState[textButton] = now
			textButton.Text = "Tap again to confirm"
			task.delay(3, function()
				if nowsByState[textButton] == now then
					nowsByState[textButton] = nil
					textButton.Text = text2
				end
			end)
		end
	end)
end

textButton2.Activated:Connect(function()
	if textButton2.Active then task.spawn(send, "raid_prepare", { minutes = minutes }) end
end)
textButton3.Activated:Connect(function() task.spawn(send, "raid_adjust", { minutes = minutes }) end)
textButton4.Activated:Connect(function() task.spawn(send, "raid_adjust", { addMinutes = 1 }) end)
confirmTap(textButton5, "Start Celestial Raid", function() task.spawn(send, "raid_start", {}) end)
confirmTap(textButton6, "Cancel event & restore gameplay", function()
	task.spawn(send, "raid_cancel", {})
end)
confirmTap(textButton7, "EMERGENCY STOP", function() task.spawn(send, "raid_stop", {}) end)
if textButton8 then
	textButton8.Activated:Connect(function()
		task.spawn(function()
			pcall(function()
				OwnerAdmin:InvokeServer("adminevent", { op = "start", asHunter = true })
			end)
		end)
	end)
	textButton9.Activated:Connect(function()
		task.spawn(function()
			pcall(function() OwnerAdmin:InvokeServer("adminevent", { op = "cancel" }) end)
		end)
	end)
end

local function setEnabled(textButton, enabled)
	textButton.Active = enabled
	textButton.AutoButtonColor = enabled
	textButton.TextTransparency = if enabled then 0 else 0.6
end

local function render()
	local v3 = raidRec() or { stage = "idle" }
	local serverNow2 = serverNow()
	local stage = v3.stage or "idle"
	local enabled = stage == "raid" and serverNow2 < (tonumber(v3.startAt) or 0) + 240
	local flag = stage == "raid" and not enabled
	if stage == "prep" then
		local difference = (tonumber(v3.deadline) or serverNow2) - serverNow2
		textLabel.Text = difference > 0 and "Preparing - throwing closed" or "Ready - waiting for you"
		textLabel.TextColor3 = if difference > 0 then color10 else color9
		textLabel2.Text = if difference > 0 then clockText(difference) else "READY"
		textLabel3.Text = difference > 0 and "Players see this countdown on the barrier"
			or "Players see STARTING SOON. Start when ready."
	elseif enabled then
		local difference = (tonumber(v3.startAt) or serverNow2) - serverNow2
		textLabel.Text = "Raid running"
		textLabel.TextColor3 = color8
		textLabel2.Text = if difference > 0 then ("STARTS IN %d"):format(math.ceil(difference)) else "LIVE"
		textLabel3.Text = "Use EMERGENCY STOP only if something breaks"
	else
		textLabel.Text = (flag or stage == "done") and "Completed - normal gameplay"
			or stage == "stopped" and "Stopped - normal gameplay"
			or "Idle - normal gameplay"
		textLabel.TextColor3 = color7
		textLabel2.Text = clockText(minutes * 60)
		textLabel3.Text = "Pick the countdown, then close the throwing area"
	end
	textButton3.Text = ("Set countdown to %dm"):format(minutes)
	setEnabled(textButton2, stage ~= "prep" and not enabled)
	setEnabled(textButton3, stage == "prep")
	setEnabled(textButton4, stage == "prep")
	setEnabled(textButton5, stage == "prep")
	setEnabled(textButton6, stage == "prep")
	setEnabled(textButton7, enabled)
	frame6.Visible = stage == "prep"
	local servers = v and v.servers or {}
	local servers2 = {}
	for _, server in ipairs(servers) do
		if type(server) == "table" and serverNow2 - (tonumber(server.at) or 0) < 50 then
			table.insert(servers2, server)
		end
	end
	table.sort(servers2, function(a, b) return (a.players or 0) > (b.players or 0) end)
	local v4 = state and state.v or v and v.state and v.state.v or 0
	local count, text2, sum, sum2 = 0, 0, 0, 0
	local list = {}
	for i, server in ipairs(servers2) do
		local flag2 = v4 <= (tonumber(server.v) or 0)
		if flag2 then count += 1 end
		text2 += tonumber(server.throwing) or 0
		sum += tonumber(server.ready) or 0
		sum2 += tonumber(server.players) or 0
		if i <= 8 then
			table.insert(list, ("%s %s  %2dp  %s  v%s  pv%s%s"):format(
				flag2 and "[OK]" or "[..]",
				tostring(server.job):sub(1, 8),
				tonumber(server.players) or 0,
				tostring(server.stage),
				tostring(server.v),
				tostring(server.pv),
				server.sub == false and "  no-sub" or ""
			))
		end
	end
	if #servers2 > 8 then table.insert(list, ("... and %d more"):format(#servers2 - 8)) end
	if v and v.err then table.insert(list, "registry read failed: " .. tostring(v.err)) end
	if v and v.shared == false then
		table.insert(list, "(Studio session: local store only, not the live servers)")
	end

	local adminEventAudioDiag = ReplicatedStorage:GetAttribute("AdminEventAudioDiag")
	local success, result = pcall(function() return HttpService:JSONDecode(adminEventAudioDiag) end)
	if type(adminEventAudioDiag) == "string" and success and type(result) == "table" then
		local preload = result.preload or {}
		table.insert(
			list,
			("last event audio (%s): preloaded %s/%s, played %s, audible %s, late %s, dropped %s, failed %d%s"):format(
				tostring(result.device),
				tostring(preload.ok or "?"),
				tostring(preload.n or "?"),
				tostring(result.played),
				tostring(result.audible),
				tostring(result.late),
				tostring(result.dropped),
				type(result.failed) == "table" and #result.failed or 0,
				if (result.fallback or 0) > 0 then ", fallbacks " .. result.fallback else ""
			)
		)
	end
	textLabel5.Text = table.concat(list, "\n")
	guiObject.Text = #servers2 == 0 and "no server reporting" or ("%d / %d reporting"):format(count, #servers2)
	guiObject.TextColor3 = if #servers2 > 0 and count == #servers2 then color9 else color10
	guiObject2.Text = tostring(text2)
	guiObject3.Text = ("%d of %d players"):format(sum, sum2)
	local state2 = v and v.state
	guiObject4.Text = ("v%s  raid rev %s  %s"):format(
		tostring(state2 and state2.v or "-"),
		tostring(v3.rev or 0),
		tostring(stage)
	)
	if state then
		if state.refused then
			textLabel4.Text = ("%s FAILED: %s"):format(state.cmd, state.reason or "?")
			textLabel4.TextColor3 = color8
		elseif state.v then
			local elapsed = os.clock() - state.sentAt
			if #servers2 > 0 and count == #servers2 then
				textLabel4.Text = ("DELIVERED: %s applied by all %d servers (%.1f s)"):format(
					state.cmd,
					#servers2,
					elapsed
				)
				textLabel4.TextColor3 = color9
			elseif elapsed < 20 then
				textLabel4.Text = ("SENT: %s stored (v%d) - waiting for servers: %d / %d applied"):format(
					state.cmd,
					state.v,
					count,
					#servers2
				)
				textLabel4.TextColor3 = color10
			else
				textLabel4.Text = ("PARTLY DELIVERED: %s applied by %d / %d servers (the rest re-check within ~6 s; older servers can't report)"):format(
					state.cmd,
					count,
					#servers2
				)
				textLabel4.TextColor3 = color10
			end
		end
	end
end

local function fit()
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	uiScale.Scale = math.clamp(math.min((viewportSize.Y - 12) / 860, viewportSize.X / 520), 0.4, 1)
end
fit()
Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)

local function toggle()
	frame.Visible = not frame.Visible
	if frame.Visible then
		task.spawn(function()
			poll()
			pcall(render)
		end)
	end
end
textButton.Activated:Connect(function() frame.Visible = false end)
UIKit.Button(screenGui, {
	name = "AdminEventToggle", text = "EVENT", textSize = 18, colors = UIKit.C.Red, size = UDim2.fromOffset(104, 34),
	position = UDim2.new(1, -10, 0.3, 42), anchor = Vector2.new(1, 0.5), z = 6, onClick = toggle,
})
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.F8 and frame.Visible then
		frame.Visible = false
	end
end)

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local adminEventToggle = screenGui:FindFirstChild("AdminEventToggle")

local textButton10 = new("TextButton", {
	Name = "AdminRaidMini", Text = "RAID CONTROL", FontFace = font, TextSize = 12, TextColor3 = color6,
	BackgroundColor3 = Color3.fromRGB(120, 24, 32), BackgroundTransparency = 0.4, AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -10, 0, 8), Size = UDim2.fromOffset(98, 24),
	AutoButtonColor = true,
	Visible = false,
	ZIndex = 20,
}, screenGui)
corner(textButton10, 12)
textButton10.Activated:Connect(function()
	frame.Visible = not frame.Visible
	if frame.Visible then
		task.spawn(function()
			poll()
			pcall(render)
		end)
	end
end)
local flag = false
local function sync()
	local adminEventActive = PlayerGui:GetAttribute("AdminEventActive") == true
	if adminEventToggle then adminEventToggle.Visible = not adminEventActive end
	textButton10.Visible = adminEventActive
	if adminEventActive and frame.Visible and not flag then
		flag = true
		frame.Visible = false
	elseif not adminEventActive and flag then
		flag = false
		frame.Visible = true
		task.spawn(function()
			poll()
			pcall(render)
		end)
	end
end
PlayerGui:GetAttributeChangedSignal("AdminEventActive"):Connect(sync)
sync()

task.spawn(function()
	local lastTime = 0
	while screenGui.Parent do
		if frame.Visible then
			if os.clock() - lastTime > (if waitingAck() then 1.5 else 3) and not debounce then
				lastTime = os.clock()
				task.spawn(poll)
			end
			local success, result = pcall(render)
			if not success then textLabel4.Text = "panel error: " .. tostring(result) end
		end
		task.wait(0.2)
	end
end)