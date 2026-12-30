-- Only active in Realm II. Server owns travel, encounter timing, drops and progress.
local Players = game:GetService("Players")
local Storage = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Gui = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local me = Players.LocalPlayer
local remote = Storage:WaitForChild("Remotes"):WaitForChild("VoidRealm")
local assets = Storage:WaitForChild("Assets")
local notice = require(Storage.Shared:WaitForChild("NoticeBanner"))
local rgb, pos = Color3.fromRGB, UDim2.fromOffset
local white, violet, mint, gold = rgb(255, 255, 255), rgb(167, 125, 255), rgb(93, 247, 234), rgb(255, 210, 82)
local function new(kind, parent, props)
	local obj = Instance.new(kind)
	for k, v in props do
		obj[k] = v
	end
	obj.Parent = parent
	return obj
end
local gui = new("ScreenGui", me:WaitForChild("PlayerGui"), {
	Name = "VoidedForest",
	Enabled = false,
	ResetOnSpawn = false,
	DisplayOrder = 12,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local function panel(parent, x, y, w, h, tint, clickable)
	local f = new(if clickable then "TextButton" else "Frame", parent, {
		Position = pos(x, y),
		Size = pos(w, h),
		BackgroundColor3 = rgb(24, 16, 50),
		BorderSizePixel = 0,
	})
	if clickable then
		f.Text = ""
	end
	new("UICorner", f, { CornerRadius = UDim.new(0, 12) })
	new("UIStroke", f, { Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = tint })
	return f
end
local function label(parent, x, y, w, h, size, tint, words)
	local t = new("TextLabel", parent, {
		Size = pos(w, h),
		Position = pos(x, y),
		Font = Enum.Font.FredokaOne,
		TextScaled = true,
		TextColor3 = tint,
		BackgroundTransparency = 1,
		Text = words,
		TextWrapped = true,
	})
	new("UITextSizeConstraint", t, { MaxTextSize = size })
	new("UIStroke", t, { Thickness = 1.6, Color = rgb(13, 9, 30) })
	return t
end
local function button(parent, x, y, w, h, tint, words)
	local b = panel(parent, x, y, w, h, rgb(20, 14, 39), true)
	b.BackgroundColor3 = white
	new("UIGradient", b, { Rotation = 90, Color = ColorSequence.new(tint, tint:Lerp(rgb(38, 23, 111), 0.60)) })
	return b, label(b, 5, 1, w - 10, h - 2, 19, white, words)
end
local bar = panel(gui, 0, 6, 472, 88, violet)
bar.AnchorPoint = Vector2.new(0.5, 0)
bar.Position = UDim2.new(0.5, 0, 0, 6)
local scale = new("UIScale", bar, {})
local title = label(bar, 10, 3, 452, 25, 22, mint, "VOIDED FOREST")
local hint = label(bar, 10, 29, 452, 18, 16, white, "Follow the crystal marker")
local health =
	new("Frame", bar, { BackgroundColor3 = violet, Size = pos(450, 4), Position = pos(11, 49), BorderSizePixel = 0 })
local track, trackText = button(bar, 8, 56, 141, 26, rgb(124, 133, 250), "JOURNAL")
local hatch, hatchText = button(bar, 156, 56, 159, 26, rgb(38, 197, 178), "VOID EGGS  0")
local wins = label(bar, 321, 57, 141, 24, 17, gold, "WINS  0")
local action, actionText = button(gui, 0, 0, 212, 48, violet, "THROW SPEAR")
action.AnchorPoint = Vector2.new(0.5, 1)
action.Position = UDim2.new(0.5, 0, 1, -82)
local actionScale = new("UIScale", action, {})
action.Visible = false
local marker = panel(gui, 0, 0, 148, 34, mint)
marker.AnchorPoint = Vector2.new(0.5, 0.5)
local markerText = label(marker, 4, 0, 140, 34, 16, mint, "")
local markerScale = new("UIScale", marker, {})
local journal = panel(gui, 0, 0, 455, 284, gold)
journal.AnchorPoint = Vector2.new(0.5, 0.5)
journal.Position = UDim2.fromScale(0.5, 0.5)
journal.Visible = false
journal.ZIndex = 4
local pageScale = new("UIScale", journal, {})
local pageTitle = label(journal, 18, 9, 419, 34, 24, gold, "RESEARCH LOG")
local body = label(journal, 23, 50, 409, 165, 18, white, "")
body.Font = Enum.Font.GothamMedium
local close = button(journal, 143, 229, 169, 40, violet, "CLOSE")
close.Activated:Connect(function()
	journal.Visible = false
end)
local function fit()
	local size = gui.AbsoluteSize
	scale.Scale = math.clamp(math.min((size.X - 18) / 472, size.Y / 410), 0.62, 1)
	pageScale.Scale = math.clamp(math.min((size.X - 20) / 455, (size.Y - 16) / 284), 0.45, 1)
	actionScale.Scale = math.clamp(size.Y / 420, 0.72, 1)
	markerScale.Scale = math.clamp(size.X / 530, 0.72, 1)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()
local progress, fx, king, ring, render
local trackNotes, nextThrow, stunned, pulseAt, nextHatch = false, 0, 0, 0, 0
local function now()
	return workspace:GetServerTimeNow()
end
local function tell(header, detail)
	notice.Show(header, detail, "info", 3)
end
local function decorate(model)
	for _, obj in model:GetDescendants() do
		if obj:IsA("BasePart") then
			obj.Anchored = true
			obj.CanCollide, obj.CanTouch, obj.CanQuery = false, false, false
		elseif obj:IsA("LuaSourceContainer") then
			obj:Destroy()
		end
	end
end
local function spark(at, tint, diameter)
	if not fx or Gui.ReducedMotionEnabled then
		return
	end
	local orb = new("Part", fx, {
		Name = "RiftFlash",
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		CastShadow = false,
		Color = tint,
		Material = Enum.Material.Neon,
		Shape = Enum.PartType.Ball,
		CFrame = CFrame.new(at),
		Size = Vector3.one,
		Transparency = 0.25,
	})
	Tween:Create(orb, TweenInfo.new(0.38), { Transparency = 1, Size = Vector3.one * diameter }):Play()
	Debris:AddItem(orb, 0.5)
end
local function fly(shooter, origin, damage)
	local center = remote:GetAttribute("Arena")
	if not center or not shooter or not fx then
		return
	end
	local spears = assets:FindFirstChild("Spears")
	local source = spears
		and (
			spears:FindFirstChild(shooter:GetAttribute("EquippedSpearId") or "") or spears:FindFirstChild(
				"Master_Spear"
			)
		)
	if not source then
		return
	end
	local spear = source:Clone()
	decorate(spear)
	local from = origin + Vector3.new(0.8, 1, 0)
	local target = center + Vector3.yAxis * 11
	local distance = (target - from).Magnitude
	local seconds = math.clamp(distance / 125, 0.12, 0.48)
	local elapsed = 0
	local start = fx
	spear:PivotTo(CFrame.lookAt(from, target))
	spear.Parent = start
	Debris:AddItem(spear, 1)
	while elapsed < seconds and fx == start do
		elapsed += Run.RenderStepped:Wait()
		if not spear.Parent then
			return
		end
		local t = math.min(1, elapsed / seconds)
		local point = from:Lerp(target, t) + Vector3.yAxis * (12 * t * (1 - t))
		spear:PivotTo(CFrame.lookAt(point, point + target - from + Vector3.yAxis * (12 - 24 * t)))
	end
	spear:Destroy()
	if fx == start then
		spark(target, if damage > 10 then gold else mint, if damage > 10 then 15 else 8)
	end
end
local function showKing(center)
	local source = assets.Pets:FindFirstChild("ShatteredReality_4")
	if not source then
		return
	end
	king = source:Clone()
	king.Name = "The Fractured King"
	decorate(king)
	local _, size = king:GetBoundingBox()
	king:ScaleTo(king:GetScale() * 19 / math.max(size.Y, 1))
	king:PivotTo(CFrame.new(center))
	local cf = king:GetBoundingBox()
	king:SetAttribute("BodyOffset", cf.Position - center)
	new(
		"Highlight",
		king,
		{
			FillColor = violet,
			OutlineColor = mint,
			OutlineTransparency = 0.14,
			FillTransparency = 0.85,
			DepthMode = Enum.HighlightDepthMode.Occluded,
		}
	)
	king.Parent = fx
	ring = new("Folder", fx, { Name = "PulseRadius" })
	for i = 1, 32 do
		local angle = i * math.pi / 16
		new("Part", ring, {
			Anchored = true,
			CanCollide = false,
			CanTouch = false,
			CanQuery = false,
			CastShadow = false,
			Material = Enum.Material.Neon,
			Size = Vector3.new(9.15, 0.22, 0.48),
			Color = violet,
			CFrame = CFrame.new(center) * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0.48, 46),
		})
	end
end
local function waypoint(target, words, root)
	local cam = workspace.CurrentCamera
	if not target or not cam then
		marker.Visible = false
		return
	end
	local vp, visible = cam:WorldToViewportPoint(target + Vector3.yAxis * 4)
	local s = gui.AbsoluteSize
	local pad = 80 * markerScale.Scale
	local x, y = vp.X - gui.AbsolutePosition.X, vp.Y - gui.AbsolutePosition.Y
	if vp.Z <= 0 then
		x = if vp.X < cam.ViewportSize.X / 2 then s.X else 0
		y = s.Y / 2
	end
	local arrow = if visible then "" elseif x < s.X / 2 then "‹  " else "  ›"
	local distance = math.floor((target - root.Position).Magnitude)
	marker.Visible = distance > 13 and not journal.Visible
	local top = 29 + 88 * scale.Scale
	if s.X - 472 * scale.Scale < 268 and x > s.X - 126 - pad then
		top += 46
	end
	marker.Position = pos(math.clamp(x, pad, math.max(pad, s.X - pad)), math.clamp(y, top, math.max(top, s.Y - 54)))
	markerText.Text = (if not visible and x < s.X / 2 then arrow else "")
		.. words
		.. "  "
		.. distance
		.. " studs"
		.. (if not visible and x >= s.X / 2 then arrow else "")
end
local function useAction()
	if
		not gui.Enabled
		or not progress
		or not action.Visible
		or journal.Visible
		or now() < nextThrow
		or now() < stunned
	then
		return
	end
	nextThrow = now() + 0.89
	remote:FireServer(if (remote:GetAttribute("HP") or 0) > 0 then "Strike" else "Summon")
end
action.Activated:Connect(useAction)
Input.InputBegan:Connect(function(input, used)
	if not used and input.KeyCode == Enum.KeyCode.F then
		useAction()
	end
end)
track.Activated:Connect(function()
	trackNotes = not trackNotes
	if progress and progress.notes == 6 then
		trackNotes = false
		tell("JOURNAL COMPLETE", "All six entries recovered.")
	end
end)
hatch.Activated:Connect(function()
	if not progress or now() < nextHatch then
		return
	end
	if progress.eggs == 0 then
		tell("VOID EGG", "Attune three crystals or defeat the King.")
		return
	end
	nextHatch = now() + 1
	remote:FireServer("Hatch")
end)
local function update()
	local center = remote:GetAttribute("Arena")
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if not center or not root or not progress then
		return
	end
	local hp = remote:GetAttribute("HP") or 0
	local clock = now()
	local distance = (root.Position - center).Magnitude
	local ready = (remote:GetAttribute("Cooldown") or 0) - clock
	local pulse = (remote:GetAttribute("Pulse") or 0) - clock
	local target, words
	local cap = math.max(1, remote:GetAttribute("MaxHP") or 0)
	if hp > 0 then
		local warning = pulse < 1.6
		if not king then
			showKing(center)
		end
		if king then
			local float = if Gui.ReducedMotionEnabled then 0 else math.sin(clock * 1.7) * 0.7
			local at = center + Vector3.yAxis * (11 + float)
			local look = Vector3.new(root.Position.X, at.Y, root.Position.Z)
			if (look - at).Magnitude > 0.1 then
				king:PivotTo(CFrame.lookAt(at, look) * CFrame.new(-king:GetAttribute("BodyOffset")))
			end
			if ring:GetAttribute("Warning") ~= warning then
				ring:SetAttribute("Warning", warning)
				for _, part in ring:GetChildren() do
					part.Color = if warning then gold else violet
				end
				if not warning and pulseAt > 0 then
					spark(center + Vector3.yAxis * 2, violet, 30)
				end
			end
			pulseAt = clock
		end
		health.Size = pos(450 * hp / cap, 4)
		health.BackgroundColor3 = if warning then gold else violet
		title.Text = ("FRACTURED KING   %d / %d     %ds"):format(
			hp,
			cap,
			math.max(0, math.ceil((remote:GetAttribute("Ends") or 0) - clock))
		)
		hint.Text = if distance > 70
			then "Move closer to throw your spear"
			elseif clock < stunned then "Pulse hit! Recovering…"
			elseif warning and pulse > 0.4 then "Double damage now! Jump before the pulse."
			elseif warning then "JUMP!"
			else ("Jump at zero or retreat outside the ring   •   %.1fs"):format(pulse)
		action.Visible = distance <= 70 and not journal.Visible
		actionText.Text = if clock < stunned
			then "STUNNED"
			elseif clock < nextThrow then "RELOADING"
			else "THROW SPEAR" .. (if Input.KeyboardEnabled then "  [F]" else "")
		if distance > 70 then
			target, words = center, "KING"
		end
	else
		if king then
			king:Destroy()
			king = nil
			ring:Destroy()
			ring = nil
			pulseAt = 0
		end
		title.Text = ("CRYSTAL HUNT    %d / 3"):format(progress.crystals)
		health.Size = pos(450 * progress.crystals / 3, 4)
		health.BackgroundColor3 = mint
		hint.Text = if trackNotes
			then "Recover six research notes for three Void Eggs"
			elseif progress.ready then "Return to the landing pad to awaken the King"
			else "Attune three crystals to earn a Void Egg"
		action.Visible = progress.ready and distance <= 64 and ready <= 0 and not journal.Visible
		actionText.Text = "SUMMON KING" .. (if Input.KeyboardEnabled then "  [F]" else "")
		if progress.ready and ready > 0 then
			hint.Text = ("The King returns in %ds"):format(math.ceil(ready))
		end
		if trackNotes and progress.page then
			target, words = remote:GetAttribute("Note" .. progress.page), "NOTE"
		elseif progress.target then
			target, words = remote:GetAttribute("Crystal" .. progress.target), "CRYSTAL"
		elseif distance > 64 then
			target, words = center, "SUMMON"
		end
	end
	if target then
		waypoint(target, words, root)
	else
		marker.Visible = false
	end
	trackText.Text = if trackNotes then "TRACK HUNT" else ("NOTES  %d/6"):format(progress.notes)
	hatchText.Text = if progress.eggs > 0 then "HATCH  •  " .. progress.eggs else "VOID EGGS  0"
	wins.Text = "WINS  " .. progress.wins
end
remote.OnClientEvent:Connect(function(kind, a, b, c)
	if not gui.Enabled then
		return
	end
	if kind == "Progress" then
		progress = a
		if a.notes == 6 then
			trackNotes = false
		end
	elseif kind == "Note" then
		journal.Visible = true
		pageTitle.Text = if b then "ARCHIVE COMPLETE   +3 VOID EGGS" else "RESEARCH LOG"
		body.Text = a
	elseif kind == "Notice" then
		tell("VOIDED FOREST", a)
	elseif kind == "Spear" then
		task.spawn(fly, a, b, c)
	elseif kind == "Stun" then
		stunned = a
	elseif kind == "Hatched" then
		tell(if c == "Void" then "VOID MUTATION!" else "VOID EGG", a .. " added to Pets")
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if root then
			spark(root.Position, if c == "Void" then violet else mint, 12)
		end
	end
end)
local function sync()
	if render then
		render:Disconnect()
		render = nil
	end
	if fx then
		fx:Destroy()
		fx = nil
	end
	king, ring, progress = nil, nil, nil
	journal.Visible, marker.Visible, action.Visible, trackNotes = false, false, false, false
	stunned, nextThrow, pulseAt = 0, 0, 0
	gui.Enabled = me:GetAttribute("RealmPreview") == true
	if not gui.Enabled then
		return
	end
	fit()
	fx = new("Folder", workspace, { Name = "LocalVoidEffects" })
	local thisVisit = fx
	local elapsed = 0
	render = Run.RenderStepped:Connect(function(dt)
		elapsed += dt
		if elapsed >= 1 / 30 then
			elapsed = 0
			update()
		end
	end)
	task.spawn(function()
		while fx == thisVisit and not progress do
			if remote:GetAttribute("Arena") then
				remote:FireServer("Sync")
			end
			task.wait(1)
		end
	end)
end
me:GetAttributeChangedSignal("RealmPreview"):Connect(sync)
sync()
