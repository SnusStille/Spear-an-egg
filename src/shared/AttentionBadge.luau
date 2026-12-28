local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local AttentionBadge = {}

local states = {}
local connection

local function reduced()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end

local function easeOutBack(progress: number): number
	return (progress - 1) ^ 3 * 2.9 + 1 + (progress - 1) ^ 2 * 1.9
end

local function step()
	local now = os.clock()
	local renderStepped = false
	local reduced2 = reduced()
	for i = #states, 1, -1 do
		local state = states[i]
		if not state.holder.Parent then
			table.remove(states, i)
		elseif state.on and state.holder.Visible then
			renderStepped = true
			local easeOutBack2 = easeOutBack(math.clamp((now - state.shown) / 0.4, 0, 1))
			local endTime = now + state.phase

			local v = if reduced2 then 0 else 0.5 - math.cos(endTime * 2 * math.pi / 1.4) * 0.5
			local product = easeOutBack2 * (v * 0.07 + 1)
			state.face.Size = UDim2.fromScale(product, product)

			local remainder = endTime % 2.6
			state.face.Rotation = if reduced2 or remainder > 0.7
				then 0
				else math.sin(remainder / 0.7 * math.pi * 3) * 11 * (1 - remainder / 0.7) ^ 2

			local v2 = endTime % 1.4 / 1.4
			local remaining = 1 - (1 - v2) ^ 2
			local product2 = easeOutBack2 * (1 + 0.75 * remaining)
			state.ring.Size = UDim2.fromScale(product2, product2)
			state.ring.ImageTransparency = if reduced2 then 1 else 0.15 + 0.85 * remaining

			local product3 = easeOutBack2 * (v * 0.15 + 1.7)
			state.glow.Size = UDim2.fromScale(product3, product3)
			state.glow.ImageTransparency = 0.55 - v * 0.15
		end
	end
	if not renderStepped and connection then
		connection:Disconnect()
		connection = nil
	end
end

local function ensureLoop()
	connection = connection or RunService.RenderStepped:Connect(step)
end

local function image(name: string, image2: string, zIndex: number, parent)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = name
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = image2
	imageLabel.ZIndex = zIndex
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.ResampleMode = Enum.ResamplerMode.Default
	imageLabel.Parent = parent
	return imageLabel
end

function AttentionBadge.Attach(parent, options)
	local options2 = options or {}
	local size = options2.size or 30
	local z = options2.z or 20
	local attentionBadge = Instance.new("Frame")
	attentionBadge.Name = "AttentionBadge"
	attentionBadge.AnchorPoint = options2.anchor or Vector2.new(0.5, 0.5)
	attentionBadge.Position = options2.position or UDim2.new(1, -4, 0, 4)
	attentionBadge.Size = UDim2.fromOffset(size, size)
	attentionBadge.BackgroundTransparency = 1
	attentionBadge.Visible = false
	attentionBadge.ZIndex = z
	attentionBadge.Active = false
	attentionBadge:SetAttribute("AttentionBadge", true)
	pcall(function() attentionBadge.Interactable = false end)
	local glow = image("Glow", "rbxassetid://112127736032554", z, attentionBadge)
	glow.ImageColor3 = Color3.fromRGB(255, 96, 60)
	glow.ScaleType = Enum.ScaleType.Stretch
	local ring = image("Ring", "rbxassetid://122277840616831", z, attentionBadge)
	local face = image("Face", "rbxassetid://102346866956850", z + 1, attentionBadge)
	attentionBadge.Parent = parent
	local state = {
		holder = attentionBadge,
		face = face,
		ring = ring,
		glow = glow,
		on = false,
		phase = math.random() * 3,
		shown = 0,
	}
	table.insert(states, state)
	local v = {}
	function v.Set(on: boolean)
		if on == state.on then return end
		state.on = on
		attentionBadge.Visible = on
		if on then
			state.shown = os.clock()
			face.Size = UDim2.fromScale(0, 0)
			ring.Size = UDim2.fromScale(0, 0)
			glow.Size = UDim2.fromScale(0, 0)
			ensureLoop()
		end
	end
	function v.Destroy()
		state.on = false
		attentionBadge:Destroy()
	end
	v.holder = attentionBadge
	return v
end

return AttentionBadge