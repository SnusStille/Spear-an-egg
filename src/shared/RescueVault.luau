-- Local scenery for the giant egg, owned by exactly one event. No physical
-- walls or server debris. A streamed-out area never strands a character.
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local Vault = {}
local vec, cf, rgb = Vector3.new, CFrame.new, Color3.fromRGB

function Vault.Build(parent, center, tint, lite)
	local root = Instance.new("Folder")
	root.Name, root.Parent = "RescueVault", parent
	local pillars, cores = {}, {}
	local slate, bronze = rgb(47, 42, 84), rgb(231, 154, 68)
	local function beam(frame, size, color, glow, index)
		local part = Instance.new("Part")
		part.Name = if glow then "Runestone" else "Masonry"
		part.Anchored, part.CanTouch, part.CanQuery, part.CanCollide = true, false, false, false
		part.CastShadow = false
		part.Size, part.CFrame, part.Color = size, frame, color
		part.Material = if glow then Enum.Material.Neon else Enum.Material.Slate
		part.Parent = root
		table.insert(pillars, { part, index })
		return part
	end
	-- An open front keeps the join prompt and the egg visible from spawn.
	for i, degrees in ipairs({ -112, -156, 156, 112 }) do
		local base = cf(center) * CFrame.Angles(0, math.rad(degrees), 0) * cf(0, 0, 20)
		local h = if i == 2 or i == 3 then 19 else 13
		beam(base * cf(0, h/2, 0), vec(2.1, h, 2.1), slate, false, i)
		beam(base * cf(0, h, 0), vec(3.35, 1.15, 3.35), bronze, false, i)
		local core = beam(base * cf(0, h + 2, 0) * CFrame.Angles(0, 0, math.pi/4), vec(1.7, 1.7, 1.7), tint, true, i)
		table.insert(cores, core)
		if not lite then
			beam(base * cf(0, 0.6, 0), vec(3.55, 1.5, 3.55), bronze, false, i)
			beam(base * cf(0, h/2, -1.08), vec(0.35, h-3, 0.1), tint, true, i)
			beam(base * cf(0, h-1.8, 0), vec(2.4, 0.45, 2.4), bronze, false, i)
		end
	end
	beam(cf(center + vec(0, 19.8, -18.3)), vec(18.9, 1.4, 2.6), slate, false, 2)
	beam(cf(center + vec(0, 20.6, -18.3)), vec(18.9, 0.28, 2.8), tint, true, 3)
	local dim = lite or GuiService.ReducedMotionEnabled
	local light
	if not dim then
		light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Parent = tint, 21, 1.5, cores[2]
	end
	local warned, finished = false, false
	local vault = {}
	function vault.Warn()
		if warned or finished then return end
		warned = true
		for i, core in ipairs(cores) do
			core.Color = rgb(255, 104, 49)
			if not dim and (i == 2 or i == 3) then
				local fire, smoke = Instance.new("Fire"), Instance.new("Smoke")
				fire.Size, fire.Heat, fire.Parent = 6, 7, core
				smoke.Opacity, smoke.RiseVelocity, smoke.Size = 0.19, 6, 5
				smoke.Color, smoke.Parent = rgb(77, 66, 94), core
			end
		end
		if light then light.Color = rgb(255, 126, 58) end
	end
	function vault.Finish(won)
		if finished then return end
		finished = true
		if dim then root:Destroy() return end
		Debris:AddItem(root, 2)
		if light then light.Enabled = false end
		for _, obj in ipairs(root:GetDescendants()) do
			if obj:IsA("Fire") or obj:IsA("Smoke") then obj.Enabled = false end
		end
		for _, entry in ipairs(pillars) do
			local part, order = entry[1], entry[2]
			local edge = if order <= 2 then -1 else 1
			local motion = if won then vec(2*edge, 9 + order, 0) else vec(4*edge, -17, -4)
			local goal = (part.CFrame + motion) * CFrame.Angles(0.3*edge, 0, -0.75*edge)
			local info = TweenInfo.new(0.95, Enum.EasingStyle.Quad, if won then Enum.EasingDirection.Out else Enum.EasingDirection.In, 0, false, order * 0.085)
			TweenService:Create(part, info, { CFrame = goal, Transparency = 1 }):Play()
		end
	end
	function vault.Destroy()
		root:Destroy()
	end
	return vault
end
return Vault
