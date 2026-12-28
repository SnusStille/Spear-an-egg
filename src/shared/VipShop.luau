local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local parent = script.Parent
local VipConfig = require(parent:WaitForChild("VipConfig"))
local TitleStyle = require(parent:WaitForChild("TitleStyle"))
local TitlePoses = require(parent:WaitForChild("TitlePoses"))
local TitlePresence = require(parent:WaitForChild("TitlePresence"))
local TitleVip = require(parent:WaitForChild("TitleVip"))
local LivePrice = require(parent:WaitForChild("LivePrice"))
local FxKit = require(parent:WaitForChild("FxKit"))
local UIFeedback = require(parent:WaitForChild("UIFeedback"))
local LocalPlayer = Players.LocalPlayer
local fromRGB = Color3.fromRGB
local white = Color3.new(1, 1, 1)
local VipShop = {}
VipShop.HEIGHT = 360

local function left(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	local days, hours, minutes = seconds // 86400, seconds % 86400 // 3600, seconds % 3600 // 60
	if days > 0 then return ("%dd %dh"):format(days, hours) end
	if hours > 0 then return ("%dh %dm"):format(hours, minutes) end
	return ("%dm %ds"):format(minutes, seconds % 60)
end

local function stage(data, instance)
	local frame = data.new("Frame", {
		Name = "Stage",
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.new(0, 276, 1, -24),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 3,
	}, instance)
	data.corner(frame, 14)
	data.grad(frame, { { 0, fromRGB(92, 14, 34) }, { 0.55, fromRGB(48, 6, 22) }, { 1, fromRGB(18, 3, 12) } })
	data.stroke(frame, 3, fromRGB(255, 206, 84), true)
	local imageLabel = data.new("ImageLabel", {
		Name = "Rays",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.46),
		Size = UDim2.fromOffset(470, 470),
		BackgroundTransparency = 1,
		Image = FxKit.T.rays,
		ImageColor3 = fromRGB(255, 196, 70),
		ImageTransparency = 0.62,
		ZIndex = 3,
	}, frame)
	data.new("ImageLabel", {
		Name = "Glow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(330, 330),
		BackgroundTransparency = 1,
		Image = FxKit.T.glow,
		ImageColor3 = fromRGB(255, 170, 60),
		ImageTransparency = 0.45,
		ZIndex = 3,
	}, frame)
	local viewportFrame = data.new("ViewportFrame", {
		Name = "Avatar",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = fromRGB(190, 176, 190),
		LightColor = fromRGB(255, 244, 226),
		LightDirection = Vector3.new(-0.4, -0.7, 0.9),
		ZIndex = 4,
	}, frame)
	local worldModel = data.new("WorldModel", {}, viewportFrame)
	local camera = data.new("Camera", { FieldOfView = 30 }, viewportFrame)
	viewportFrame.CurrentCamera = camera

	local list = {}
	for i = 1, 3 do
		list[i] = {
			g = data.new("ImageLabel", {
				Name = "Flash",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(80, 80),
				BackgroundTransparency = 1,
				Image = data.Sparkle,
				ImageTransparency = 1,
				ZIndex = 5,
			}, frame),
			at = i * 0.45,
			n = -1,
		}
	end
	local result = TitleStyle.Build(frame, "VIP", {
		textSize = 32,
		stroke = 2.6,
		size = UDim2.new(1, 0, 0, 38),
		position = UDim2.new(0.5, 0, 0, 7),
		anchor = Vector2.new(0.5, 0),
		z = 6,
		brackets = true,
	})
	local v = { t = 0, last = nil }
	function v.clear()
		if v.pres then
			v.pres:Destroy()
			v.pres = nil
		end
		if v.actor then
			v.actor:Destroy()
			v.actor = nil
		end
		v.ch, v.last = nil, nil
		result:SetActive(false)
	end
	local lastTime = 0
	local function build()
		local character = LocalPlayer.Character
		if v.actor and v.ch == character then return end
		if os.clock() - lastTime < 0.5 then return end
		lastTime = os.clock()
		v.clear()
		local controllers = LocalPlayer:FindFirstChild("PlayerScripts")
			and LocalPlayer.PlayerScripts:FindFirstChild("Controllers")
		local throwModules = controllers and controllers:FindFirstChild("ThrowModules")
		local hatchCine = throwModules and throwModules:FindFirstChild("HatchCine")
		local avatarActor = hatchCine and hatchCine:FindFirstChild("AvatarActor")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		if not avatarActor or not humanoid or not humanoidRootPart then return end
		local success, result2 = pcall(function()
			return require(avatarActor).new(character, worldModel)
		end)
		if not success or not result2 then return end
		v.actor = result2
		v.ch = character
		v.t = 0
		result2.world = worldModel
		result2:Show()
		v.rootY = humanoidRootPart.Size.Y / 2 + humanoid.HipHeight
		local character2 = TitlePresence.Character(character)
		v.legs = character2 and character2.legs or { 1.2, 1.2 }

		local parents = {}
		for _, wrapLayer in ipairs(result2.model and result2.model:GetDescendants() or {}) do
			if wrapLayer:IsA("WrapLayer") and wrapLayer.Parent and wrapLayer.Parent:IsA("BasePart") then
				table.insert(parents, wrapLayer.Parent)
			end
		end
		v.still = #parents > 0
		if #parents == 1 and parents[1].Size.Y <= 1.45 then
			parents[1].Transparency = 1
			v.still = false
		end
		v.pose()
		v.pres = TitlePresence.new(TitlePresence.Preview(result2, worldModel), "VIPShow")
		if v.pres then v.pres.src.now, v.pres.src.still = v.t, v.still end
		result:SetActive(true)
	end
	function v.pose()
		if not v.actor then return end
		v.actor:SetPose(
			if v.still then CFrame.new(0, v.rootY, 0) * TitleVip.Still(v.t) else CFrame.new(0, v.rootY, 0),
			if v.still then {} else TitlePoses.Joints(TitlePoses.List.VIPShow(v.t, false), v.legs)
		)
		v.actor:Commit()
	end
	function v.step()
		build()
		local now = os.clock()
		local elapsed = math.min(0.1, now - (v.last or now))
		v.last = now
		v.t += elapsed
		imageLabel.Rotation = v.t * 7
		v.pose()
		if v.pres then v.pres.src.now = v.t end
		local angle = math.sin(v.t * 0.5) * 0.4 + 0.1
		local rootY = v.rootY or 3

		local mode = TitleVip.Mode("VIPShow", v.t)
		local v2, y = 27.5 - 6.5 * mode, rootY + 2.15 - 1 * mode
		camera.CFrame = CFrame.lookAt(
			Vector3.new(math.sin(angle) * v2, y + 2.4, -math.cos(angle) * v2),
			Vector3.new(0, y, 0)
		)
		for i, item in ipairs(list) do
			local ratio = (v.t + item.at) / (2.1 + i * 0.5)
			local rounded = math.floor(ratio)
			if rounded ~= item.n then
				item.n = rounded
				item.g.Position = UDim2.fromScale(math.random(8, 92) / 100, math.random(24, 88) / 100)
				item.g.Rotation = math.random(0, 45)
			end
			local v3 = (ratio - rounded) * (2.1 + i * 0.5) / 0.5
			item.g.ImageTransparency = if v3 < 1 then v3 * v3 else 1
			local v4 = math.min(1, v3 * 2.4) * 40 + 26
			item.g.Size = UDim2.fromOffset(v4, v4)
		end
	end
	return v, frame
end

function VipShop.Card(data)
	local instance = data.card(
		data.list,
		UDim2.fromOffset(data.W, VipShop.HEIGHT),
		fromRGB(214, 34, 62),
		fromRGB(138, 10, 38),
		fromRGB(52, 4, 20)
	)
	instance.Parent.Name = "VipCard"
	data.glintRim(instance, 16, data.GOLD, 46, 4, 0.25, 6)
	data.sweep(instance, 16, 6.5, 2, 0.62, data.GOLD, 0.08, 4)
	local stage2 = stage(data, instance)
	data.animate(function() stage2.step() end)
	data.gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not data.gui.Enabled then stage2.clear() end
	end)
	LocalPlayer.CharacterRemoving:Connect(function() stage2.clear() end)

	local result = TitleStyle.Build(instance, "VIP", {
		textSize = 56,
		stroke = 4,
		size = UDim2.fromOffset(170, 66),
		position = UDim2.fromOffset(298, 13),
		z = 6,
	})
	result:SetActive(true)
	data.text(instance, "Works in both realms, forever", 18, fromRGB(255, 226, 170), 2, {
		Position = UDim2.fromOffset(468, 32),
		Size = UDim2.new(1, -480, 0, 24),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
	})
	for i, perk in ipairs(VipConfig.Perks) do
		local yOffset = 88 + (i - 1) * 36
		local frame = data.new("Frame", {
			Name = "Perk",
			Position = UDim2.fromOffset(304, yOffset),
			Size = UDim2.new(1, -320, 0, 31),
			BackgroundColor3 = fromRGB(20, 2, 10),
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, instance)
		data.corner(frame, 9)
		local frame2 = data.new("Frame", {
			Name = "Gem",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 17, 0.5, 0),
			Size = UDim2.fromOffset(12, 12),
			Rotation = 45,
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, frame)
		data.grad(frame2, { { 0, fromRGB(236, 252, 255) }, { 1, fromRGB(96, 206, 255) } })
		data.stroke(frame2, 2, fromRGB(24, 12, 24), true)
		data.text(frame, perk.Text, 20, white, 2.4, {
			Position = UDim2.fromOffset(34, 0),
			Size = UDim2.new(1, -40, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 6,
		})
	end

	local priceButton = data.priceButton(
		instance, VipConfig.Fallback(), UDim2.fromOffset(190, 58), UDim2.new(1, -16, 1, -16), Vector2.new(1, 1), "VIP"
	)

	local frame = data.new("Frame", {
		Name = "Offer",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 304, 1, -12),
		Size = UDim2.new(1, -526, 0, 66),
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, instance)
	data.text(frame, "LAUNCH PRICE", 21, fromRGB(255, 224, 110), 2.6, {
		Size = UDim2.new(1, 0, 0, 24),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
	})
	local frame2 = data.new("Frame", {
		Name = "Was",
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.fromOffset(74, 32),
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, frame)
	data.new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = data.Robux,
		ImageColor3 = fromRGB(200, 190, 200),
		Size = UDim2.fromOffset(24, 24),
		Position = UDim2.fromOffset(0, 4),
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 6,
	}, frame2)
	data.text(frame2, tostring(VipConfig.Robux), 26, fromRGB(214, 204, 214), 2.6, {
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.fromOffset(46, 32),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
	})
	data.new("Frame", {
		Name = "Cross",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(78, 4),
		Rotation = -9,
		BackgroundColor3 = fromRGB(255, 70, 80),
		BorderSizePixel = 0,
		ZIndex = 8,
	}, frame2)
	local guiObject = data.text(frame, "", 18, white, 2.2, {
		Position = UDim2.fromOffset(82, 28),
		Size = UDim2.new(1, -82, 0, 32),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
	})
	local lastTime = -1
	data.animate(function()
		if os.clock() - lastTime < 0.25 then return end
		lastTime = os.clock()
		local pass_VIP = LocalPlayer:GetAttribute("Pass_VIP") == true
		local v = if VipConfig.PassId ~= 0 then LivePrice.Get("VIP") else VipConfig.Fallback()
		local offer, seconds = VipConfig.Offer(v, Workspace:GetServerTimeNow())
		frame.Visible = seconds ~= nil and not pass_VIP
		if seconds then
			frame2.Visible = offer ~= nil
			guiObject.Position = UDim2.fromOffset(if offer then 82 else 0, 28)
			guiObject.Text = "Ends in " .. left(seconds)
		end
	end)

	local textButton = data.new("TextButton", {
		Name = "SeeIt",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.fromOffset(150, 32),
		BackgroundColor3 = white,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
	}, instance:FindFirstChild("Stage"))
	data.corner(textButton, 9)
	data.grad(textButton, { { 0, fromRGB(110, 190, 255) }, { 1, fromRGB(36, 104, 224) } })
	data.stroke(textButton, 2.5, fromRGB(18, 14, 28), true)
	data.text(textButton, "SEE IT ON YOU", 17, white, 2, { Size = UDim2.fromScale(1, 1), ZIndex = 8 })
	pcall(function() UIFeedback.Bind(textButton) end)
	textButton.Activated:Connect(function()
		local controllers = LocalPlayer.PlayerScripts:FindFirstChild("Controllers")
		local titlesController = controllers and controllers:FindFirstChild("TitlesController")
		local tryOn = titlesController and titlesController:FindFirstChild("TryOn")
		if tryOn then
			data.close()
			tryOn:Fire("VIP", "shop")
		end
	end)
	return priceButton
end
return VipShop