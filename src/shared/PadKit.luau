local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local HapticService = game:GetService("HapticService")
local Players = game:GetService("Players")

local PadKit = {}

PadKit.Live = true
PadKit.Actions = {}
PadKit.Worlds = {}
PadKit.Autos = {}
PadKit.Closers = {}

PadKit.OWN = {
	"OfflineCashGui", "CreatureGiftGui", "GiftPickerGui", "GiftSpinsGui", "GiftConfirmGui", "GiftReceivedGui",
	"PurchaseOddsGui", "CreatureViewer", "TitleTryOn", "RiftOpeningGui", "RiftResultsGui",
}
PadKit.OwnClosed = 0

local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })
function PadKit.Pass(key)
	object2[key] = true
end
local function draws(instance): boolean
	if instance:IsA("GuiButton") then return true end
	if instance:IsA("TextLabel") then
		return instance.Text ~= "" and instance.TextTransparency < 0.95
	end
	if instance:IsA("ImageLabel") then
		return instance.Image ~= "" and instance.ImageTransparency < 0.95
	end
	return (instance:IsA("Frame") or instance:IsA("CanvasGroup")) and instance.BackgroundTransparency < 0.95
end
local function onScreen(screenGui)
	local currentCamera = workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	local function look(instance): boolean
		for _, child in ipairs(instance:GetChildren()) do
			if child:IsA("GuiObject") then
				if child.Visible and not (child:IsA("CanvasGroup") and child.GroupTransparency > 0.95) then
					local absolutePosition, absoluteSize = child.AbsolutePosition, child.AbsoluteSize
					if
						absoluteSize.X >= 20
						and absoluteSize.Y >= 14
						and absolutePosition.X < vector.X
						and absolutePosition.Y < vector.Y
						and absolutePosition.X + absoluteSize.X > 0
						and absolutePosition.Y + absoluteSize.Y > -60
						and draws(child)
					then
						return true
					end
					if look(child) then return true end
				end
			elseif child:IsA("Folder") and look(child) then
				return true
			end
		end
		return false
	end
	return look(screenGui)
end
local function counts(screenGui): boolean
	if object2[screenGui] then return false end
	if onScreen(screenGui) then
		object[screenGui] = nil
		return true
	end
	object[screenGui] = object[screenGui] or os.clock()
	return os.clock() - object[screenGui] < 1.2
end
function PadKit.Own()
	local playerGui = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local foundScreenGui
	if playerGui then
		for _, childName in ipairs(PadKit.OWN) do
			local screenGui = playerGui:FindFirstChild(childName)
			if screenGui and screenGui:IsA("ScreenGui") and not screenGui.Enabled then
				object2[screenGui] = nil
			end
			if
				screenGui
				and screenGui:IsA("ScreenGui")
				and screenGui.Enabled
				and (not foundScreenGui or screenGui.DisplayOrder > foundScreenGui.DisplayOrder)
				and counts(screenGui)
			then
				foundScreenGui = screenGui
			end
		end
	end
	return foundScreenGui
end
function PadKit.OwnBusy(): boolean
	return PadKit.Own() ~= nil or os.clock() - PadKit.OwnClosed < 0.3
end

local bindableEvent = Instance.new("BindableEvent")
PadKit.Changed = bindableEvent.Event
local lastValue = false
function PadKit.TenFoot()
	local success, result = pcall(function() return GuiService:IsTenFootInterface() end)
	return success and result == true
end
local function isPad(inputType): boolean
	return inputType.Name:sub(1, 7) == "Gamepad"
end

function PadKit.IsPadInput(input): boolean
	if isPad(input.UserInputType) then
		return true
	end
	local name = input.KeyCode.Name
	return name:sub(1, 6) == "Button" or name:sub(1, 4) == "DPad" or name:sub(1, 10) == "Thumbstick"
end
local isStudio = game:GetService("RunService"):IsStudio()

local function set(flag: boolean)
	if isStudio and workspace:GetAttribute("PadForce") == true then flag = true end
	if flag ~= lastValue then
		lastValue = flag
		bindableEvent:Fire(flag)
	end
end
function PadKit.On()
	return lastValue and (PadKit.Live or isStudio)
end

local success, result = pcall(function() return UserInputService.PreferredInput end)
lastValue = PadKit.TenFoot()
	or success and result == Enum.PreferredInput.Gamepad
	or isPad(UserInputService:GetLastInputType())
UserInputService.InputBegan:Connect(function(input)
	local userInputType = input.UserInputType
	if PadKit.IsPadInput(input) then
		set(true)
	elseif
		userInputType == Enum.UserInputType.MouseButton1
		or userInputType == Enum.UserInputType.Touch
		or userInputType == Enum.UserInputType.Keyboard
	then
		set(false)
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if not lastValue and isPad(input.UserInputType) and input.Position.Magnitude > 0.5 then
		set(true)
	end
end)

local dict = {
	ButtonCross = "CROSS",
	ButtonCircle = "CIRCLE",
	ButtonSquare = "SQUARE",
	ButtonTriangle = "TRIANGLE",
	ButtonRT = "RT",
	ButtonLT = "LT",
	ButtonRB = "RB",
	ButtonLB = "LB",
	DPadUp = "D-PAD UP",
	DPadDown = "D-PAD DOWN",
	DPadLeft = "D-PAD LEFT",
	DPadRight = "D-PAD RIGHT",
}

local byName = { ButtonR2 = "RT", ButtonL2 = "LT", ButtonR1 = "RB", ButtonL1 = "LB" }
local function raw(p)
	local success, result = pcall(function() return UserInputService:GetStringForKeyCode(p) end)
	return if success and type(result) == "string" and result ~= "" then result else p.Name
end

function PadKit.PlayStation(): boolean
	return raw(Enum.KeyCode.ButtonA) == "ButtonCross"
end
function PadKit.Name(p)
	local result = raw(p)
	if dict[result] then return dict[result] end
	if not PadKit.PlayStation() and byName[p.Name] then return byName[p.Name] end
	return (result:gsub("^Button", ""))
end
function PadKit.Glyph(p)
	local success, result = pcall(function() return UserInputService:GetImageForKeyCode(p) end)
	return if success and type(result) == "string" then result else ""
end

local dict2 = { tick = { 0, 0.35, 0.05 }, hit = { 0.35, 0.5, 0.09 }, big = { 0.7, 0.6, 0.16 }, boom = { 1, 1, 0.32 } }
local count = 0
PadKit.RumbleLog = {}
function PadKit.Rumble(key: string, value: number?)
	local entry = dict2[key]
	local localPlayer = Players.LocalPlayer
	if not entry or not lastValue or localPlayer and localPlayer:GetAttribute("PadVibration") == false then
		return
	end
	if #PadKit.RumbleLog < 400 then table.insert(PadKit.RumbleLog, key) end
	local gamepad1 = Enum.UserInputType.Gamepad1
	count += 1
	local thisCount = count
	pcall(function()
		if not HapticService:IsVibrationSupported(gamepad1) then return end
		HapticService:SetMotor(gamepad1, Enum.VibrationMotor.Large, math.min(1, entry[1] * (value or 1)))
		HapticService:SetMotor(gamepad1, Enum.VibrationMotor.Small, math.min(1, entry[2] * (value or 1)))
	end)
	task.delay(entry[3], function()
		if count ~= thisCount then return end
		pcall(function()
			HapticService:SetMotor(gamepad1, Enum.VibrationMotor.Large, 0)
			HapticService:SetMotor(gamepad1, Enum.VibrationMotor.Small, 0)
		end)
	end)
end

PadKit.Steps = setmetatable({}, { __mode = "k" })
function PadKit.Step(state, step)
	PadKit.Steps[state] = step
	state.NextSelectionLeft = state
	state.NextSelectionRight = state
end
function PadKit.Action(key: string, action)
	PadKit.Actions[key] = action
end
function PadKit.Do(key: string, ...)
	local action = PadKit.Actions[key]
	if not action then return false, nil end
	local success, result = pcall(action, ...)
	if not success and isStudio then warn("[PadKit] " .. key .. ": " .. tostring(result)) end
	return success, result
end
function PadKit.World(instance, world)
	PadKit.Worlds[instance] = world
	instance.Destroying:Once(function() PadKit.Worlds[instance] = nil end)
end
function PadKit.AutoSelect(instance, label: string?)
	if PadKit.Autos[instance] then return end
	PadKit.Autos[instance] = { label = label or "Skip" }
	instance.Destroying:Once(function() PadKit.Autos[instance] = nil end)
end
return PadKit