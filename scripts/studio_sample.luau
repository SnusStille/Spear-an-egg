-- Run once in Studio's Command Bar in the client or server during a Play test.
-- This is a local read-only 60 second sample. No instances, settings or network writes.
do
	local run = game:GetService("RunService")
	assert(run:IsStudio() and run:IsRunning(), "Run in Play mode in Studio")
	local stats = game:GetService("Stats")
	local players = game:GetService("Players")
	local storage = game:GetService("ReplicatedStorage")
	local client = run:IsClient()
	local signal = if client then run.RenderStepped else run.Heartbeat
	local label = if client then "client fps" else "server heartbeat Hz"
	local frames, started = {}, os.clock()
	local memStart = stats:GetTotalMemoryUsageMb()
	local memMax, nextCheck, slow = memStart, 0, 0
	local conn
	conn = signal:Connect(function(dt)
		local elapsed = os.clock() - started
		table.insert(frames, dt * 1000)
		if dt > 0.05 then
			slow += 1
		end
		if elapsed >= 60 then
			conn:Disconnect()
			local ending = stats:GetTotalMemoryUsageMb()
			table.sort(frames)
			print(
				string.format(
					"[TEST 10] %s mean %.1f | p95 %.1f ms | over 50 ms %d/%d | memory MB start %.1f peak sample %.1f end %.1f",
					label,
					#frames / elapsed,
					frames[math.ceil(#frames * 0.95)],
					slow,
					#frames,
					memStart,
					math.max(memMax, ending),
					ending
				)
			)
		elseif elapsed >= nextCheck then
			nextCheck += 5
			local mem = stats:GetTotalMemoryUsageMb()
			memMax = math.max(mem, memMax)
			print(
				string.format(
					"[TEST 10] %s +%.1fs | %d players | %.1f MB | egg HP %s",
					label,
					elapsed,
					#players:GetPlayers(),
					mem,
					tostring(storage:GetAttribute("GiantEggHP") or "-")
				)
			)
		end
	end)
end
