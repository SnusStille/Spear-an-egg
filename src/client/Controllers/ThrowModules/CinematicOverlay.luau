local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CineHud = require(script.Parent:WaitForChild("CineHud"))

local CinematicOverlay = {}

CinematicOverlay.BAR_FRACTION = 0.06
CinematicOverlay.BLACK = Color3.new(0, 0, 0)
CinematicOverlay.WHITE = Color3.fromRGB(13, 13, 21)

local LocalPlayer = Players.LocalPlayer
local screenFade
local fade
local cinematicBars
local top
local bottom
local tween
local count = 0
local v = false
local tweens = {}

local function tweenBar(instance, tweenInfo, size: UDim2)
	local tween = tweens[instance]
	if tween then
		tween:Cancel()
		tweens[instance] = nil
	end
	if not tweenInfo then
		instance.Size = size
		return
	end
	local tween2 = TweenService:Create(instance, tweenInfo, { Size = size })
	tweens[instance] = tween2
	tween2:Play()
end

local function make()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	for _, childName in ipairs({ "ScreenFade", "CinematicBars" }) do
		local child = playerGui:FindFirstChild(childName)
		if child then child:Destroy() end
	end
	screenFade = Instance.new("ScreenGui")
	screenFade.Name = "ScreenFade"
	screenFade.ResetOnSpawn = false
	screenFade.IgnoreGuiInset = true
	screenFade.DisplayOrder = 1000
	fade = Instance.new("Frame")
	fade.Name = "Fade"
	fade.Size = UDim2.fromScale(1, 1)
	fade.BorderSizePixel = 0
	fade.BackgroundColor3 = CinematicOverlay.BLACK
	fade.BackgroundTransparency = 1
	fade.Visible = false
	fade.Active = false
	fade.Parent = screenFade
	screenFade.Parent = playerGui

	cinematicBars = Instance.new("ScreenGui")
	cinematicBars.Name = "CinematicBars"
	cinematicBars.ResetOnSpawn = false
	cinematicBars.IgnoreGuiInset = true
	cinematicBars.DisplayOrder = 4
	local function bar(name: string, y: number)
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.AnchorPoint = Vector2.new(0, y)
		frame.Position = UDim2.fromScale(0, y)
		frame.Size = UDim2.fromScale(1, 0)
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = Color3.new(0, 0, 0)
		frame.Visible = false
		frame.Parent = cinematicBars
		return frame
	end
	top = bar("Top", 0)
	bottom = bar("Bottom", 1)
	cinematicBars.Parent = playerGui
end

function CinematicOverlay.Init()
	make()
end

function CinematicOverlay.Fade(backgroundColor: Color3?, value: number, duration: number, flag: boolean?)
	count += 1
	local thisCount = count
	if tween then
		tween:Cancel()
		tween = nil
	end
	if backgroundColor then fade.BackgroundColor3 = backgroundColor end
	fade.Visible = true
	local backgroundTransparency = 1 - math.clamp(value, 0, 1)
	if value > 0.5 then
		task.delay(if fade.BackgroundColor3 == CinematicOverlay.BLACK then 3.5 else 8, function()
			if thisCount ~= count then return end
			warn("[CinematicOverlay] the cover was left on: taken away")
			CinematicOverlay.Fade(nil, 0, 0.3, true)
		end)
	end
	if duration <= 0 then
		fade.BackgroundTransparency = backgroundTransparency
	else
		local easingDirection = if value > 0.5 then Enum.EasingDirection.In else Enum.EasingDirection.Out
		tween = TweenService:Create(fade, TweenInfo.new(duration, Enum.EasingStyle.Quad, easingDirection), {
			BackgroundTransparency = backgroundTransparency,
		})
		tween:Play()
	end
	local function settle()
		if thisCount == count and fade.BackgroundTransparency >= 0.999 then fade.Visible = false end
	end
	if flag then
		task.delay(duration + 0.02, settle)
	else
		task.wait(duration)
		settle()
	end
end

function CinematicOverlay.IsCovered()
	return fade.Visible and fade.BackgroundTransparency < 0.02
end

function CinematicOverlay.Bars(flag: boolean, value: number?)
	v = flag
	local duration = value or 0.35
	local udim = UDim2.fromScale(1, if flag then CinematicOverlay.BAR_FRACTION else 0)
	for _, guiObject in ipairs({ top, bottom }) do
		if flag then guiObject.Visible = true end
		if duration <= 0 then
			tweenBar(guiObject, nil, udim)
			if not flag then guiObject.Visible = false end
		else
			tweenBar(guiObject, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), udim)
			if not flag then
				task.delay(duration + 0.02, function()
					if not v then guiObject.Visible = false end
				end)
			end
		end
	end
end

function CinematicOverlay.BarsTo(p: number, duration: number)
	v = p > 0
	local udim = UDim2.fromScale(1, math.max(0, p))
	for _, guiObject in ipairs({ top, bottom }) do
		if p > 0 then guiObject.Visible = true end
		tweenBar(guiObject, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), udim)
		if p <= 0 then
			task.delay(duration + 0.02, function()
				if not v then guiObject.Visible = false end
			end)
		end
	end
end

function CinematicOverlay.BarsShown()
	return v
end

function CinematicOverlay.EndThrowBars(value: number?)
	if v then CinematicOverlay.BarsTo(0, value or 0.35) end
end

function CinematicOverlay.SetHudHidden(inThrowCinematic: boolean)
	LocalPlayer:SetAttribute("InThrowCinematic", inThrowCinematic)
	if not inThrowCinematic then CineHud.Show() end
end

function CinematicOverlay.Reset()
	count += 1
	if tween then
		tween:Cancel()
		tween = nil
	end
	fade.BackgroundTransparency = 1
	fade.Visible = false
	CinematicOverlay.Bars(false, 0)
	CinematicOverlay.SetHudHidden(false)
end

return CinematicOverlay