local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local FxKit = require(Shared:WaitForChild("FxKit"))
local TrainCombat = require(script.Parent:WaitForChild("TrainCombat"))
local T, newCFrame, newVector3 = FxKit.T, CFrame.new, Vector3.new
local newVector2 = Vector2.new
local white = Color3.new(1, 1, 1)
local colors = { Color3.fromRGB(190, 214, 255), Color3.fromRGB(96, 206, 255), Color3.fromRGB(255, 206, 104) }
local HuntReady = {}

local function weaponOf(instance)
	local success, result = pcall(TrainCombat.Weapon, instance)
	return if success then result else nil
end

function HuntReady.Start(instance)
	local huntReady = Instance.new("Folder")
	huntReady.Name = "HuntReady"
	huntReady.Parent = Workspace:FindFirstChild("Effects") or Workspace
	local done = false
	local renderSteppedConnection
	local emitters = {}
	local v = {}
	function v.stop()
		if done then return end
		done = true
		if renderSteppedConnection then renderSteppedConnection:Disconnect() end
		pcall(function() require(script.Parent.HatchCine.HuntStream).Rest() end)
		local double = v.double
		if double then task.delay(2, function() pcall(v.stage.Drop, double) end) end
		for _, emitter in ipairs(emitters) do
			emitter.Rate = 0
		end
		for _, flat in ipairs(v.flats or {}) do
			flat:Destroy()
		end
		if v.light then v.light:Destroy() end
		task.delay(1.4, function() huntReady:Destroy() end)
	end

	task.delay(0.3, function()
		local hatchCine = script.Parent:FindFirstChild("HatchCine")
		if done or not hatchCine then return end
		pcall(function()
			v.stage = require(hatchCine.HuntStage)
			v.double = v.stage.Prepare(instance)
		end)
		task.wait(0.15)
		if not done then pcall(function() require(hatchCine.HuntStream).Aim() end) end
	end)
	task.spawn(function()
		local startTime = os.clock()
		local result = weaponOf(instance)
		while not result and os.clock() - startTime < 4 do
			task.wait(0.05)
			if done then return end
			result = weaponOf(instance)
		end
		if done or not result then return end
		task.wait(0.12)
		if done then return end
		local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
		local humanoid = instance:FindFirstChildOfClass("Humanoid")
		if not humanoidRootPart or not humanoid then return end
		local reachOrder = 1
		pcall(function()
			reachOrder = require(Shared:WaitForChild("ThrowTargeting")).ReachOrder(
				tonumber(Players.LocalPlayer:GetAttribute("Power")) or 0
			)
		end)
		local v2 = if reachOrder <= 6 then 1 elseif reachOrder <= 12 then 2 else 3
		local color = FxKit.Vivid(result.color or colors[v2], 0.55)
		local lerpedColor = color:Lerp(white, 0.6)
		local reducedMotionEnabled = GuiService.ReducedMotionEnabled
		local result2 = FxKit.Q()
		local list = { result.r }
		if result.l then table.insert(list, result.l) end
		local function at(sp, p: number): Vector3
			return sp.handle.CFrame:PointToWorldSpace(sp.tip - sp.axis * sp.total * (1 - p))
		end
		local function floorCF(): CFrame
			local _, ry = humanoidRootPart.CFrame:ToOrientation()
			return newCFrame(
				humanoidRootPart.Position - newVector3(0, humanoidRootPart.Size.Y / 2 + humanoid.HipHeight - 0.14, 0)
			)
				* CFrame.Angles(0, ry, 0)
		end

		local v3 = if result.class == "heavy" then 0.62 else 0.42
		local list2 = {}
		for i, sp in ipairs(list) do
			if not sp.handle.Parent then return end
			local host = FxKit.Host(huntReady, newCFrame(at(sp, 0)))
			local e1 = FxKit.Emit(host, "spark", { c = color, l = lerpedColor, s = 0.55, sp = 0.18, life = 0.8 })
			local e2 = FxKit.Emit(host, "mist", { c = color, s = 0.09, sp = 0.2 })
			e1.Rate, e2.Rate = 90 * result2, 40 * result2
			table.insert(emitters, e1)
			table.insert(emitters, e2)
			list2[i] = { sp = sp, host = host, e1 = e1, e2 = e2, d = (i - 1) * 0.12 }
		end
		local startTime2 = os.clock()
		while os.clock() - startTime2 < v3 + (#list2 - 1) * 0.12 do
			for _, item in ipairs(list2) do
				local clamped = math.clamp((os.clock() - startTime2 - item.d) / v3, 0, 1)
				item.host.CFrame = newCFrame(at(item.sp, clamped * clamped * (3 - clamped * 2)))
			end
			RunService.RenderStepped:Wait()
			if done or not result.r.handle.Parent then
				if not done then v.stop() end
				return
			end
		end
		for _, item in ipairs(list2) do
			item.e1.Rate, item.e2.Rate = 0, 0
			FxKit.Burst(huntReady, newCFrame(at(item.sp, 1)), {
				{ "spike", 1, { s = v2 * 0.03 + 0.1, life = 1.6 } },
				{ "spark", v2 * 4 + 6, { s = 0.5, sp = 0.45 } },
			}, { c = color, l = lerpedColor, life = 1.5 })
		end
		FxKit.Shock(huntReady, floorCF(), {
			r0 = 0.6,
			r = v2 * 0.9 + 2.6,
			dur = 0.5,
			c = lerpedColor,
			a = 0.5,
			b = 1.8,
		})
		if result.class == "heavy" then
			FxKit.Burst(huntReady, floorCF(), {
				{ "rock", 6, { s = 0.4, spread = newVector2(60, 60), sp = 0.4 } },
				{ "smoke", 4, { s = 0.09, spread = newVector2(86, 86) } },
			}, { c = Color3.fromRGB(110, 104, 128), life = 2 })
		end
		pcall(function() require(Shared.TitlePresence).Fire(instance, "prepare") end)

		local list3 = {}
		for i, sp in ipairs(list) do
			local host = list2[i].host
			local emitter = FxKit.Emit(host, "mote", {
				c = color,
				l = lerpedColor,
				s = 0.8,
				shape = "Sphere",
				surface = true,
				inward = true,
				sp = 1.3,
				life = 0.5,
			})
			host.Size = Vector3.new(2.2, 2.2, 2.2)
			local b = FxKit.Host(huntReady, host.CFrame)
			local emitter2 = FxKit.Emit(b, "mist", { c = color, s = v2 * 0.012 + 0.055, sp = 0.16 })
			emitter.Rate, emitter2.Rate = (v2 * 5 + 8) * result2, (v2 * 2 + 4) * result2
			table.insert(emitters, emitter)
			table.insert(emitters, emitter2)
			if v2 >= 2 then
				local emitter3 = FxKit.Emit(b, "bolt", { c = color, s = v2 * 0.05 + 0.2 })
				emitter3.Rate = (reducedMotionEnabled and 0.6 or (v2 - 1) * 2.2) * result2
				table.insert(emitters, emitter3)
			end
			list3[i] = { sp = sp, a = host, b = b }
		end
		v.flats = { FxKit.Flat(huntReady, {
				tex = T.swirl,
				size = v2 * 0.7 + 3.6,
				c = color,
				b = 1.3,
				cf = floorCF(),
				a = 0,
			}) }
		if v2 == 3 then
			table.insert(v.flats, FxKit.Flat(huntReady, {
				tex = T.sigil,
				size = 6,
				c = lerpedColor,
				b = 1.2,
				cf = floorCF(),
				a = 0,
			}))
			local host = FxKit.Host(huntReady, floorCF(), Vector3.new(3.4, 0.1, 3.4))
			local emitter = FxKit.Emit(host, "mote", {
				c = color,
				l = lerpedColor,
				s = 0.8,
				shape = "Box",
				spread = newVector2(5, 5),
				sp = 1,
			})
			emitter.Rate = 10 * result2
			table.insert(emitters, emitter)
		end
		if result2 >= 0.6 then
			v.light = Instance.new("PointLight")
			local light = v.light
			local light2 = v.light
			local light3 = v.light
			local light4 = v.light
			light.Color = color
			light2.Brightness = 0
			light3.Range = 7
			light4.Shadows = false
			v.light.Parent = list3[1].b
		end
		local startTime3 = os.clock()
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if not result.r.handle.Parent then
				v.stop()
				return
			end
			local elapsed = os.clock() - startTime3
			for _, item in ipairs(list3) do
				if item.sp.handle.Parent then
					local cframe = newCFrame(at(item.sp, 0.97))
					local a = item.a
					local b = item.b
					a.CFrame = cframe
					b.CFrame = cframe
				end
			end
			local product = math.min(1, elapsed / 0.6) * (math.sin(elapsed * 2.6) * 0.15 + 0.85)
			local floorCF2 = floorCF()
			for i, flat in ipairs(v.flats) do
				flat:Set({
					cf = floorCF2 * newCFrame(0, 0.02 * i, 0),
					spin = elapsed * (if i == 1 then reducedMotionEnabled and 0.3 or 1.1 else -0.2),
					a = (if i == 1 then v2 * 0.05 + 0.16 else 0.22) * product,
				})
			end
			if v.light then v.light.Brightness = product * 1.1 end
		end)
		if done and renderSteppedConnection then renderSteppedConnection:Disconnect() end
	end)
	return v
end
return HuntReady