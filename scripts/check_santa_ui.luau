-- Run the actual shop builder with a lightweight local GUI and commerce harness.
local fs, luau, r = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox")
local source = fs.readFile("src/client/Controllers/RobuxShopController.client.luau")
local function cut(code, start, stop)
	local i = assert(code:find(start, 1, true))
	return code:sub(i, assert(code:find(stop, i, true)) - 1)
end
local mutations = luau.load(fs.readFile("src/shared/MutationConfig.luau"))()
local catalog = {}
local productSource = fs.readFile("src/shared/ProductCatalog.luau")
luau.load(cut(productSource, "ProductCatalog.SantaPets = ", "-- Deterministic rewards"), {
	environment = { ProductCatalog = catalog, ShopBindings = { Products = {} }, add = function() end },
})()
local code = cut(source, "local function mountSanta()", "local ok, err = pcall(mountSanta)") .. "return mountSanta"
local function exercise(studio, permitted, sale)
	local labels, targets, frames, order = {}, {}, {}, {}
	local motion
	local function signal()
		return {
			Connect = function(self, callback)
				self.callback = callback
			end,
		}
	end
	local function new(class, props, parent)
		props.class = class
		props.GetPropertyChangedSignal = signal
		props.FindFirstChild = function(self, name)
			for _, child in order do
				if child.parent == self and child.Name == name then return child end
			end
		end
		props.parent = parent
        if class == "ImageButton" then props.Activated = signal() end
		if class == "TextButton" then
			props.Activated = signal()
			table.insert(targets, props)
		elseif class == "Frame" then
			function props:FindFirstChildOfClass()
				return {}
			end
			table.insert(frames, props)
		elseif class == "ViewportFrame" then
			table.insert(order, props)
		end
		return props
	end
	local function noop() end
	local function text(parent, title, size, tint, weight, props)
		props.Text = title
		labels[title] = props
		return new("TextLabel", props, parent)
	end
	local function remote(_, action)
		if action == "SantaAccess" then
			return { ok = permitted }
		end
		assert(action == "OpenSanta" and permitted)
		return { ok = true, id = "SantaCrystalDragon", size = "Huge", visual = "Golden", remaining = 0 }
	end
	local function obj()
		return {
            GetAttribute = noop,
			WaitForChild = function(self)
				return self
			end,
			FindFirstChild = function(self)
				return self
			end,
			InvokeServer = remote,
			IsA = function()
				return true
			end,
			GetBoundingBox = function()
				return r.CFrame.identity, r.Vector3.one
			end,
			GetPivot = function()
				return r.CFrame.identity
			end,
			PivotTo = noop,
			Clone = function(self)
				return self
			end,
			Fit = noop, BindPortrait = noop,
		}
	end
	local changed, eggs = signal(), signal()
	local bought, granted = {}, ""
	local env = {
		UIKit = {studs = noop},
		ReplicatedStorage = obj(),
		Shared = {
			WaitForChild = function(_, key)
				return key
			end,
		},
		require = function(key)
			return if key == "MutationConfig" then mutations else obj()
		end,
		game = {
			GetService = function()
				return { ReducedMotionEnabled = true }
			end,
		},
		card = function(_, size)
			return new("Frame", { Size = size })
		end,
		color = r.Color3.new(0, 0, 0),
		glossyButton = function(parent, _, _, _, size, position)
			return new("TextButton", { Size = size, Position = position }, parent), {}
		end,
		RunService = {
			IsStudio = function()
				return studio
			end,
		},
		UDim2 = r.UDim2,
		Color3 = r.Color3,
		white = r.Color3.new(1, 1, 1),
		fromRGB = r.Color3.fromRGB,
		nextOrder = function()
			return 1
		end,
		Vector3 = r.Vector3,
		CFrame = r.CFrame,
		Enum = r.Enum,
		ProductCatalog = catalog,
		new = new,
		text = text,
		stroke = noop,
		corner = noop,
		vgrad = noop,
		grad = noop,
		sweep = noop,
		glintRim = noop,
		sparkle = noop, animate=function(fn) motion=fn end,
		tween = noop,
		ShopFxAssets = { Robux = "icon" },
        PetConfig={Get=function(id)
				return {
					Rarity = if id == "SantaCrystalDragon"
						then "Divine"
						elseif id == "SantaLobo" then "Epic"
						elseif id == "SantaCervoclop" or id == "SantaKrampus" then "Mythic"
						else "Legendary",
				}
        end},
		LocalPlayer = {
			GetAttribute = function()
				return 1
			end,
			GetAttributeChangedSignal = function()
				return eggs
			end,
		},
		NoticeBanner = {
			Show = function(title)
				granted = title
			end,
		},
		gui = {
			Enabled = true,
			GetPropertyChangedSignal = function()
				return changed
			end,
		},
		task = {
			spawn = function(fn)
				fn()
			end,
			wait = coroutine.yield,
		},
		warn = error,
		LivePrice = {
			Verified = function(key)
				if studio or sale then
					return tonumber(key:match("%d+"))
				end
			end,
		},
		purchase = function(key)
			bought[key] = true
		end,
	}
	luau.load(code, { environment = env })()()
	local function refresh()
		local ok, err = coroutine.resume(coroutine.create(changed.callback))
		assert(ok, tostring(err))
	end
	refresh()
	refresh()
	motion(0)
	assert(order[1].CurrentCamera.CFrame and order[1].Position.Y.Offset == 49)
	assert(#targets == 6 and #order == 7, "one egg and six portraits, no duplicates")
	assert(frames[1].Name == "SantaShop")
	assert(frames[1].Size.X.Offset == 740 and frames[1].Size.Y.Offset == 361)
	for _, value in
		{
			"39%",
			"24%",
			"18%",
			"12%",
			"6.5%",
			"0.5%",
			"EPIC","LEGENDARY","MYTHIC","DIVINE",
			"Crystal Dragon",
			"Golden 2.8%",
			"Titan 0.0224%",
			"Universe 0.02%",
		}
	do
		assert(labels[value], value)
	end
	local toggle = table.remove(targets, 1)
	assert(toggle.Name == "SantaOdds")
	local odds = labels["Golden 2.8%"].parent
	assert(not odds.Visible and labels["0.5%"].parent == odds)
	toggle.Activated.callback()
	assert(odds.Visible)
	toggle.Activated.callback()
	assert(not odds.Visible)
	local last = 0
	for i, t in targets do
		if i == 1 then
			assert(t.Active == permitted)
			t.Activated.callback()
			assert((granted == "DIVINE!") == permitted)
			if permitted then
				assert(labels["Checking availability…"].Text:find("Huge Golden Crystal Dragon"))
			end
		else
			assert(t.Position.X.Offset > last and t.Position.Y.Offset + t.Size.Y.Offset < targets[1].Position.Y.Offset)
			last = t.Position.X.Offset + t.Size.X.Offset
			assert(last < frames[1].Size.X.Offset)
			assert(t.Active == (permitted and (studio or sale)))
			t.Activated.callback()
			assert((bought[t.Name] == true) == t.Active)
		end
	end
	for _, card in frames do
		if card.Name and card.Name ~= "SantaShop" then
			assert(
				card.Position.X.Offset + card.Size.X.Offset <= 736
					and card.Position.Y.Offset + card.Size.Y.Offset <= 232
			)
		end
	end
	print("PASS Santa layout, prices, hatch action, studio/allowed/sale", studio, permitted, sale)
end
exercise(true, true, false)
exercise(false, true, false)
exercise(false, true, true)
exercise(false, false, true)
