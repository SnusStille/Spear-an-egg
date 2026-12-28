local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

local color = Color3.fromRGB(24, 18, 30)

local dict = { full = 8, lite = 4 }

local selectiveOutlines = Instance.new("Folder")
selectiveOutlines.Name = "SelectiveOutlines"
selectiveOutlines.Parent = Workspace

local highlightsByAdornee = {}

local function mode(): string
	if LocalPlayer:GetAttribute("OutlinesEnabled") == false then return "off" end
	local savedQualityLevel = 0
	pcall(function()
		savedQualityLevel = UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
	end)
	if savedQualityLevel >= 1 and savedQualityLevel <= 3 then return "off" end
	if
		UserInputService.TouchEnabled
		and not UserInputService.KeyboardEnabled
		and not UserInputService.GamepadEnabled
	then
		return "lite"
	end
	return "full"
end

local function tintOf(adornee): Color3
	local sum, sum2, sum3, sum4 = 0, 0, 0, 0
	local count = 0
	for _, part in adornee:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 0.5 then
			local sum5 = part.Size.X * part.Size.Y + part.Size.Y * part.Size.Z + part.Size.X * part.Size.Z
			sum += part.Color.R * sum5
			sum2 += part.Color.G * sum5
			sum3 += part.Color.B * sum5
			sum4 += sum5
			count += 1
			if count >= 60 then
				break
			end
		end
	end

	if sum4 <= 0 then return color end
	return Color3.new(sum / sum4, sum2 / sum4, sum3 / sum4):Lerp(color, 0.68)
end

local function wanted()
	local result = {}
	local mode2 = mode()
	local currentCamera = Workspace.CurrentCamera
	if mode2 == "off" or not currentCamera then return result end
	if currentCamera.CameraType == Enum.CameraType.Scriptable then return result end
	local position = currentCamera.CFrame.Position
	if (position - Vector3.new(0, 8, 60)).Magnitude > 320 then return result end

	local placedPetsLocal = Workspace:FindFirstChild("PlacedPetsLocal")
	if placedPetsLocal then
		local list = {}
		for _, model in placedPetsLocal:GetChildren() do
			if model:IsA("Model") then
				table.insert(list, { model, (model:GetPivot().Position - position).Magnitude })
			end
		end
		table.sort(list, function(a, b) return a[2] < b[2] end)
		for i = 1, math.min(#list, dict[mode2]) do
			result[list[i][1]] = true
		end
	end

	if mode2 == "full" then
		local petPlots = Workspace:FindFirstChild("PetPlots")
		if petPlots then
			for _, child in petPlots:GetChildren() do
				if child:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
					local contents = child:FindFirstChild("Contents")
					for _, childName in { "UpgradeSign", "MachineUpgradeSign" } do
						local model = contents and contents:FindFirstChild(childName)
						if model and model:IsA("Model") then result[model] = true end
					end
				end
			end
		end
	end
	return result
end

local function sync()
	local result = wanted()
	for instance, highlight in highlightsByAdornee do
		if not result[instance] or not instance:IsDescendantOf(Workspace) then
			highlight:Destroy()
			highlightsByAdornee[instance] = nil
		end
	end
	for adornee in result do
		if not highlightsByAdornee[adornee] then
			local highlight = Instance.new("Highlight")
			highlight.Name = "Outline_" .. adornee.Name
			highlight.Adornee = adornee
			highlight.FillTransparency = 1
			highlight.OutlineColor = tintOf(adornee)
			highlight.OutlineTransparency = 0.35
			highlight.DepthMode = Enum.HighlightDepthMode.Occluded
			highlight.Parent = selectiveOutlines
			highlightsByAdornee[adornee] = highlight
		end
	end
end

task.spawn(function()
	while true do
		sync()
		task.wait(1)
	end
end)