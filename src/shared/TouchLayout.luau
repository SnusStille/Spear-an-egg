local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local TouchLayout = {}

TouchLayout.HOME_LIFT = 14
TouchLayout.TOP_GAP = 8

function TouchLayout.IsTouch()
	if
		game:GetService("RunService"):IsStudio()
		and game:GetService("ReplicatedStorage"):GetAttribute("ForceTouchLayout") == true
	then
		return true
	end
	return UserInputService.TouchEnabled and not UserInputService.MouseEnabled
end

function TouchLayout.BelowTopbar(guiObject)
	local success, result = pcall(function()
		return GuiService:GetInsetArea(Enum.ScreenInsets.CoreUISafeInsets)
	end)
	if success and result then
		return math.max(0, result.Min.Y - guiObject.AbsolutePosition.Y)
	end
	return GuiService.TopbarInset.Max.Y
end

function TouchLayout.OnChanged(callback)
	UserInputService:GetPropertyChangedSignal("MouseEnabled"):Connect(callback)
	UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(callback)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(callback)
end

return TouchLayout