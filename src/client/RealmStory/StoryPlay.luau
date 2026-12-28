local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ContentProvider = game:GetService("ContentProvider")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local isStudio = RunService:IsStudio()
local byKind = {
	land = 0.6,
	launch = 0.4,
	clash = 1.4,
	slam = 1.25,
	blast = 1.4,
	sweep = 0.35,
	lunge = 0.5,
	dash = 0.25,
	shut = 0.3,
	leap = 0.35,
	leap2 = 0.7,
	zip = 0.25,
	crater = 1.2,
	burst = 1.2,
	final = 1.5,
	save = 0.3,
}
local byKind2 = { clash = 0.14, slam = 0.1, blast = 0.12, crater = 0.08, burst = 0.1, final = 0.15 }
local list = { 0.7, 0.35, 0.45, 0.6, 0.95, 0.6, 0.6, 0.6, 1, 0.7, 0.75, 0.85, 1, 0.8, 0.6, 0.6, 0.95 }

return function(data, instance)
	local u, world = data.U, data.World
	local v
	local function modules()
		if v then return v end
		local modules2 = data.modules()
		local duelClash = require(instance:WaitForChild("DuelClash"))(modules2.B)
		local stage = require(instance:WaitForChild("StoryStage"))(modules2.B, duelClash, modules2.S)
		stage._cloth = modules2.Stage._cloth
		v = {
			L = modules2,
			B = modules2.B,
			Stage = stage,
			Scenes = require(instance:WaitForChild("StoryScenes"))(modules2.B, modules2.S),
			UI = require(instance:WaitForChild("StoryUI")),
			Fx = require(instance:WaitForChild("StoryFx")),
			Music = require(instance:WaitForChild("StoryMusic"))(modules2.Music),
		}
		return v
	end
	return function(cast)
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or not (humanoid.Health > 0) or humanoid.RigType ~= Enum.HumanoidRigType.R15 then
			return "no character", false
		end
		local maid = u.Maid.new()
		local kind = "finished"
		local text
		local flag = false
		local done = false
		local texts = {}
		local function stop(p)
			if not done then
				done = true
				kind = p
			end
		end
		local success, result = pcall(function()
			local modules2 = modules()
			local l = modules2.L
			local scene = cast:GetAttribute("Scene")
			local scene2 = assert(modules2.Scenes[scene], "no scene " .. tostring(scene))()
			local AvatarActor = require(
				LocalPlayer.PlayerScripts
					:WaitForChild("Controllers")
					:WaitForChild("ThrowModules")
					:WaitForChild("HatchCine")
					:WaitForChild("AvatarActor")
			)
			maid:Add(humanoid.Died:Connect(function()
				stop("died")
			end))
			maid:Add(LocalPlayer.CharacterRemoving:Connect(function()
				stop("left body")
			end))

			local startTime = os.clock()
			local descendants = {}
			for _, descendant in ipairs(cast:GetDescendants()) do
				if
					descendant:IsA("MeshPart")
					or descendant:IsA("SpecialMesh")
					or descendant:IsA("SurfaceAppearance")
				then
					table.insert(descendants, descendant)
				end
			end
			local sum = 0
			for i = 1, #descendants, 12 do
				local contentIds = table.move(descendants, i, math.min(#descendants, i + 11), 1, {})
				task.spawn(function()
					pcall(function() ContentProvider:PreloadAsync(contentIds) end)
					sum += #contentIds
				end)
			end
			while #descendants > sum and os.clock() - startTime < 14 and not done do
				task.wait(0.05)
			end
			texts.cast = os.clock() - startTime
			while cast.Parent and not done and data.wait and not data.wait() do
				task.wait(0.05)
			end
			if done or not cast.Parent then
				stop("cancelled")
				return
			end
			local cover = u.cover(maid, 8500)
			local musicHold = u.musicHold(0.9)
			maid:Add(function() musicHold(if kind == "finished" then 3 else 1.5) end)
			for i = 1, 16 do
				cover.set(i / 16, Color3.fromRGB(6, 4, 12))
				task.wait()
			end
			if done then return end
			LocalPlayer:SetAttribute("InEncounter", true)
			world.hold(maid)
			maid:Add(function() world.view(nil) end)
			maid:Add(function()
				task.delay(0.6, function() LocalPlayer:SetAttribute("InEncounter", nil) end)
			end)
			u.lockPlayer(maid)
			local eternalEncounterFx = Instance.new("Folder")
			eternalEncounterFx.Name = "EternalEncounterFx"
			eternalEncounterFx.Parent = Workspace:FindFirstChild("Effects") or Workspace
			maid:Add(eternalEncounterFx)
			if scene2.build then scene2.set = scene2.build(eternalEncounterFx, cast, maid) end
			local stage = scene2.stage
			texts.far = scene2.far
			local eternalClone = cast:FindFirstChild("Eternal"):Clone()
			local heroClone = cast:FindFirstChild("Fyo"):Clone()
			if scene2.grow then eternalClone:ScaleTo(eternalClone:GetScale() * scene2.grow) end
			local v = data.takeSword(eternalClone, maid, eternalEncounterFx)
			local result = data.takeSword(heroClone, maid, eternalEncounterFx)
			assert(result, "the golden sword is missing")
			if not v then
				local noSword = Instance.new("Model")
				noSword.Name = "NoSword"
				for _, name in ipairs({ "Handle", "Energy" }) do
					local part = Instance.new("Part")
					part.Name = name
					part.Anchored = true
					part.CanCollide = false
					part.CanQuery = false
					part.CanTouch = false
					part.Transparency = 1
					part.Size = Vector3.new(0.1, 0.1, 0.1)
					part.CFrame = CFrame.new(0, -400, 0)
					part.Parent = noSword
				end
				noSword.Parent = eternalEncounterFx
				v = { model = noSword, set = function() end, show = function() end }
			end
			local actor, v2 = data.makeActor(AvatarActor, eternalClone, eternalEncounterFx)
			assert(actor, "Eternal: " .. tostring(v2))
			maid:Add(actor)
			local second = cast:FindFirstChild("Second")
			local actor2, v3 = data.makeActor(
				AvatarActor,
				if second then second:Clone() else heroClone,
				eternalEncounterFx
			)
			assert(actor2, "second: " .. tostring(v3))
			maid:Add(actor2)
			eternalClone:Destroy()
			heroClone:Destroy()
			local instance, v4 = data.sizedCharacter(character, maid)
			local actor3, v5 = data.makeActor(AvatarActor, instance, eternalEncounterFx)
			instance:Destroy()
			if not actor3 then
				local success, result2 = pcall(data.standIn, character)
				if success and result2 then
					pcall(data.plainJoints, result2)
					actor3 = data.makeActor(AvatarActor, result2, eternalEncounterFx)
					result2:Destroy()
					texts.body = "standard body (" .. tostring(v5) .. ")"
				end
			end
			assert(actor3, "player: " .. tostring(v5))
			maid:Add(actor3)
			pcall(data.trueGrip, actor3)
			local wardrobe = data.wardrobe(actor3)
			actor3.rigName, actor.rigName, actor2.rigName = "Player", "Eternal", "Second"
			data.quietWorld(maid)
			local fn = data.hideOthers(maid)
			local result2 = u.hideCharacter(maid, character)

			local foundExtra
			for _, extra in ipairs(actor.extras) do
				local accessory = extra.part:FindFirstAncestorOfClass("Accessory")
				if
					accessory
					and (accessory.Name:lower():find("cloak") or accessory:GetAttribute("Cloak"))
					and not extra.part:FindFirstChildWhichIsA("WrapLayer")
				then
					foundExtra = extra
				end
			end
			local v6 = (scene2.sE or 1.27) / 1.27 * 1.15
			local cframe = CFrame.new(0, 1 * v6, 0.62 * v6)
			local v7 = foundExtra and cframe:Inverse() * foundExtra.off

			local descendants2 = {}
			for _, list2 in ipairs(scene2.hide or {}) do
				local instance2 = Workspace
				for _, childName in ipairs(list2) do
					instance2 = instance2 and instance2:FindFirstChild(childName)
				end
				if instance2 then
					for _, descendant in ipairs(instance2:GetDescendants()) do
						if descendant:IsA("BasePart") or descendant:IsA("Decal") then
							table.insert(descendants2, descendant)
						end
					end
				end
			end
			maid:Add(function()
				for _, descendant in ipairs(descendants2) do
					descendant.LocalTransparencyModifier = 0
				end
			end)

			local list2 = {}
			for _, v8 in ipairs({ actor, actor2 }) do
				for _, emitter in ipairs(v8.model:GetDescendants()) do
					if emitter:IsA("ParticleEmitter") and emitter.Enabled then
						emitter.Enabled = false
						table.insert(list2, { v8, emitter })
					end
				end
			end
			local instance2, v8 = u.takeCamera(maid)
			local fn2 = data.clearLens(maid)
			fn2()
			local ui = modules2.UI(maid)
			local stage2, fx, sound, music, fx2
			local calm = if GuiService.ReducedMotionEnabled then 0.3 else 1
			local function cue(kind: string, value, p, p2)
				if not stage2 or not fx or not fx2 then return end
				if kind == "done" then
					stop("finished")
					return
				end
				if byKind[kind] then stage2.cam:shake(byKind[kind]) end
				if byKind2[kind] then stage2.cam:punch(byKind2[kind] * calm) end
				if kind == "tap" then
					stage2.cam:shake(0.1 + 0.13 * p)
				elseif kind == "hit" then
					stage2.cam:shake(list[value] or 0.4)
					stage2.cam:punch(calm * 0.03)
				elseif kind == "thud" then
					stage2.cam:shake(0.55 * p)
				end
				if not fx2:cue(kind, value, p, p2) then
					fx:cue(kind, value, p, p2)
					sound:cue(kind, value, p, p2)
				end
				music:cue(kind, value, p)
				if isStudio and kind ~= "foot" and kind ~= "tap" then
					table.insert(
						texts,
						("%.2f/%.2f %s"):format(stage2.real, stage2.t, kind)
							.. (if type(value) == "string" or type(value) == "number" then " " .. value else "")
					)
				end
			end
			local viewportSize = instance2.ViewportSize
			stage2 = modules2.Stage.new({
				E = actor,
				F = actor2,
				P = actor3,
				scene = scene2,
				aspect = viewportSize.X / math.max(1, viewportSize.Y),
				cue = cue,
			})
			stage2.calm = calm
			fx = l.Fx.new(eternalEncounterFx, stage2, {
				shake = function(self) stage2.cam:shake(self) end,
			})
			maid:Add(function() fx:destroy() end)
			for k, key in pairs(scene2.keys or {}) do
				local entry = fx.keys[k][1]
				if key[1] then entry.l.Color = key[1] end
				if key[2] then entry.b = key[2] end
				entry.l.Range += 2
				local entry2 = fx.keys[k][2]
				if key[3] then entry2.l.Color = key[3] end
				if key[4] then entry2.b = key[4] end
				entry2.l.Range += 2
			end
			fx.roofed = stage.Position.Y > 20 and stage.Position.Y < 60
			fx.stone = scene2.stone
			fx.riftAt = stage * (scene2.rift or Vector3.zero)
			fx:sword("E", v.model)
			fx:sword("G", result.model)
			sound = l.Sound.new(eternalEncounterFx, stage2)
			maid:Add(function() sound:destroy() end)
			music = modules2.Music.new(scene2.music or {})
			maid:Add(function() music:stop(if kind == "finished" then 3 else 0.5) end)
			fx2 = modules2.Fx.new({
				folder = eternalEncounterFx,
				m = stage2,
				fx = fx,
				snd = sound,
				music = music,
				ui = ui,
				scenes = modules2.Scenes,
				group = world.group,
				cast = cast,
				set = scene2.set,
			})
			maid:Add(function() fx2:destroy() end)
			maid:Add(
				instance2:GetPropertyChangedSignal("ViewportSize")
					:Connect(function()
						stage2.aspect = instance2.ViewportSize.X / math.max(1, instance2.ViewportSize.Y)
					end)
			)

			local startTime2 = os.clock()
			local count = 0
			task.spawn(function()
				music:preload()
				count += 1
			end)
			task.spawn(function()
				sound:preload()
				count += 1
			end)
			task.spawn(function()
				pcall(function() ContentProvider:PreloadAsync(fx2:sounds()) end)
				count += 1
			end)
			task.spawn(function()
				pcall(function()
					ContentProvider:PreloadAsync({ actor.model, actor2.model, v.model, result.model })
				end)
				count += 1
			end)
			task.spawn(function()
				for _, v in ipairs(scene2.stream or { Vector3.new(0, 12, 50) }) do
					pcall(function() LocalPlayer:RequestStreamAroundAsync(v, 6) end)
				end
				count += 1
			end)
			while count < 5 and os.clock() - startTime2 < 10 and not done do
				task.wait()
			end
			texts.load = os.clock() - startTime2
			local keys = {}
			for key, v9 in pairs(fx2.voice) do
				if not v9.IsLoaded then table.insert(keys, key) end
			end
			if #keys > 0 then texts.silent = table.concat(keys, " ") end
			if done then return end

			local keyCodeSet = {
				[Enum.KeyCode.ButtonR2] = true,
				[Enum.KeyCode.ButtonA] = true,
				[Enum.KeyCode.Space] = true,
			}
			local function mine2(input)
				local userInputType = input.UserInputType
				return userInputType == Enum.UserInputType.MouseButton1
					or userInputType == Enum.UserInputType.Touch
					or keyCodeSet[input.KeyCode]
			end
			maid:Add(UserInputService.InputBegan:Connect(function(input)
				if mine2(input) then
					stage2:press(true)
					stage2:tap()
				end
			end))
			maid:Add(UserInputService.InputEnded:Connect(function(input)
				if mine2(input) then
					stage2:press(false)
				end
			end))
			if isStudio then
				local sum2 = 0
				maid:Add(RunService.Heartbeat:Connect(function(dt)
					local duelAutoTap = LocalPlayer:GetAttribute("DuelAutoTap")
					local gate = stage2.gate
					if type(duelAutoTap) ~= "number" or duelAutoTap <= 0 or not gate then
						sum2 = 0
						return
					end
					if gate.kind == "tap" then
						sum2 += dt * duelAutoTap
						while sum2 >= 1 do
							sum2 -= 1
							stage2:tap()
						end
					elseif gate.kind == "hold" then
						stage2:press(true)
					elseif
						gate.kind == "time" and gate.u > 0.8 and not gate.q
						or gate.kind == "throw" and gate.age > 0.7
					then
						stage2:tap()
					end
					if gate.kind ~= "hold" then stage2:press(false) end
				end))
			end
			if cast:GetAttribute("CanSkip") and data.skip then
				data.skip(maid, ui.gui, function()
					stop("skipped")
				end)
			end
			local v9 = 1
			local result3 = 1
			local frames = 0
			local slow = 0
			local elapsed = 0
			local worst = 0
			local message

			local e, f
			RunService:BindToRenderStep("EternalStory", Enum.RenderPriority.Camera.Value + 2, function(dt)
				if done then return end
				frames += 1
				elapsed += dt
				if dt > 1 / 30 then slow += 1 end
				if frames > 20 then worst = math.max(worst, dt) end
				local v10 = math.min(dt, 1 / 15) * result3
				local duelHold = isStudio and LocalPlayer:GetAttribute("DuelHold")
				if type(duelHold) == "number" and duelHold < stage2.t + v10 and not stage2.gate then
					v10 = math.max(0, duelHold - stage2.t)
				end
				local success, result4 = pcall(function()
					if v10 > 0 then stage2:step(v10) end
					result3 = music:step(dt, stage2.real)
					if foundExtra then
						foundExtra.off = cframe
							* CFrame.Angles(-stage2.cloth.x, 0, 0)
							* CFrame.Angles(0, 0, stage2.cloth.r)
							* v7
					end
					actor:Vis(stage2.vis.E)
					actor2:Vis(stage2.vis.F)
					actor3:Vis(stage2.vis.P)
					if e ~= stage2.vis.E or f ~= stage2.vis.F then
						e, f = stage2.vis.E, stage2.vis.F
						for _, item in ipairs(list2) do
							item[2].Enabled = if item[1] == actor then stage2.vis.E else stage2.vis.F
						end
					end
					v.show(stage2.vis.swE)
					result.show(stage2.vis.swG)
					actor:Commit()
					if stage2.vis.F then actor2:Commit() end
					actor3:Commit()
					if stage2.vis.swE then v.set(stage2.E.sword) end
					result.set(stage2.gold)
					if v10 > 0 then
						fx:step(v10, v10 * stage2.warp)
						fx2:step(v10, v10 * stage2.warp)
					end
					if scene2.frame then scene2.frame(scene2, stage2, v10 * stage2.warp) end
					instance2.CFrame, instance2.FieldOfView = stage2.camOut, stage2.fov
					instance2.Focus = stage2.camOut * CFrame.new(0, 0, -12)
					world.view(stage2.camOut, stage2.fov)
					if stage2.P.F then
						wardrobe(stage2.vis.P, stage2.camOut, stage2.fov, stage2.P.F, dt)
					end
					result2.step()
					fn()
					fn2()
					if frames % 5 == 1 then
						for _, descendant in ipairs(descendants2) do
							descendant.LocalTransparencyModifier = 1
						end
					end
					ui.step(dt, stage2.real, stage2.gate)
					if stage2.dark then
						v9 = math.min(1, v9 + dt / stage2.dark)
					else
						v9 = math.max(0, v9 - dt / 0.8)
					end
					cover.set(v9, Color3.fromRGB(6, 4, 12))
				end)
				if not success then
					message = result4
					stop("error")
					return
				end
				flag = true
			end)
			maid:Add(function() RunService:UnbindFromRenderStep("EternalStory") end)
			music:begin()
			local startTime3 = os.clock()
			while not done and stage2.real < scene2.dur + 60 and os.clock() - startTime3 < 260 do
				task.wait()
			end
			if not done then
				stop("timeout")
			end

			if message then error(message, 0) end
			texts.dark = stage2.dark ~= nil
			local avg = elapsed / math.max(1, frames)
			local real = stage2.real
			local perfect = stage2.score.perfect
			local good = stage2.score.good
			texts.frames = frames
			texts.avg = avg
			texts.slow = slow
			texts.worst = worst
			texts.real = real
			texts.perfect = perfect
			texts.good = good
			if
				character.Parent
				and character:FindFirstChild("HumanoidRootPart")
				and kind == "finished"
				and scene2.hub
			then
				local position = actor3.cf.HumanoidRootPart.Position
				local lookVector = actor3.cf.HumanoidRootPart.LookVector
				local vector3 = Vector3.new(position.X, stage.Position.Y + v4 + 0.05, position.Z)
				character:PivotTo(CFrame.lookAlong(vector3, Vector3.new(lookVector.X, 0, lookVector.Z)))
				v8.exit = CFrame.lookAt(
					vector3 - lookVector * 13 + Vector3.new(0, 5.5, 0),
					vector3 + Vector3.new(0, 1.5, 0)
				)
			end
		end)
		if not success then
			kind = "error"
			text = tostring(result)
			warn("[Story] " .. text)
		end
		done = true
		local maid2 = if kind == "finished" and texts.dark then u.Maid.new() else nil
		local cover = maid2 and u.cover(maid2, 8600)
		if cover then cover.set(1, Color3.fromRGB(6, 4, 12)) end

		if texts.far and data.home then
			pcall(data.home)
			local humanoidRootPart = character.Parent and character:FindFirstChild("HumanoidRootPart")
			if humanoidRootPart then
				local raycastParams = RaycastParams.new()
				raycastParams.FilterType = Enum.RaycastFilterType.Exclude
				raycastParams.FilterDescendantsInstances = { character }
				local startTime = os.clock()
				task.spawn(function()
					pcall(function()
						LocalPlayer:RequestStreamAroundAsync(humanoidRootPart.Position, 8)
					end)
				end)
				while
					os.clock() - startTime < 10
					and humanoidRootPart.Parent
					and not Workspace:Raycast(humanoidRootPart.Position, Vector3.new(0, -12, 0), raycastParams)
				do
					task.wait(0.05)
				end
				texts.back = os.clock() - startTime
			end
		end
		maid:Clean()
		if cover then
			task.spawn(function()
				local elapsed = 0
				task.wait(0.1)
				while elapsed < 0.7 do
					elapsed += task.wait()
					cover.set(1 - elapsed / 0.7)
				end
				maid2:Clean()
			end)
		end
		if isStudio then
			local texts2 = {}
			for k, text2 in pairs(texts) do
				if type(k) == "string" then
					table.insert(
						texts2,
						k .. "=" .. (if type(text2) == "number" then ("%.3f"):format(text2) else tostring(text2))
					)
				end
			end
			LocalPlayer:SetAttribute(
				"DuelReport",
				kind .. " " .. (text or "") .. " | " .. table.concat(texts2, " ") .. " | " .. table.concat(texts, "; ")
			)
		end
		return kind, flag
	end
end