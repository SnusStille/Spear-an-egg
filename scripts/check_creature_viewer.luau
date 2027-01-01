-- Simulate the controller with the actual Crystal geometry and viewport math.
local fs, luau, r = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox")
local source = fs.readFile("src/shared/CreatureViewer.luau")
local crystal = r.deserializeModel(fs.readFile("src/assets/ForgeRelics.rbxm"))[1].Crystal
local v, cf = r.Vector3, r.CFrame
local function ignore() end
local function signal()
	local s = {}
	function s:Connect(fn)
		s.fire = fn
		return {
			Disconnect = function()
				s.fire = nil
			end,
		}
	end
	return s
end
local seen, buttons, owned, bag, copy = {}, {}, false, false
local function new(kind, props, parent)
	seen[props.Name or kind] = props
	props.Parent = parent
	props.AbsoluteSize = r.Vector2.new(1200, 680)
	props.Destroy = function()
		props.destroyed = true
	end
	props.SetAttribute = ignore
	props.FindFirstChildOfClass = ignore
	props.InputBegan = signal()
	return props
end
local model = {
	IsA = function(_, kind)
		return kind == "Model"
	end,
}
function model:Clone()
	local rig = crystal:Clone()
	local parts = rig:GetDescendants()
	local lo, hi = v.one * 1e4, v.one * -1e4
	for _, p in parts do
		local mat = p.CFrame
		local ext = (mat.RightVector:Abs() * p.Size.X + mat.UpVector:Abs() * p.Size.Y + mat.LookVector:Abs() * p.Size.Z)
			* 0.5
		lo = lo:Min(mat.Position - ext)
		hi = hi:Max(mat.Position + ext)
	end
	copy = {
		PrimaryPart = rig.PrimaryPart,
		GetDescendants = function()
			return parts
		end,
		GetPivot = function()
			return cf.identity
		end,
		GetBoundingBox = function()
			return cf.new((lo + hi) * 0.5), hi - lo
		end,
		PivotTo = function(self, at)
			self.pivot = at
		end,
	}
	return copy
end
local function folder(children)
	return {
		FindFirstChild = function(_, key)
			return children[key]
		end,
		WaitForChild = function(_, key)
			return assert(children[key], key)
		end,
	}
end
local assets = folder({ Pets = folder({ SantaCrystalDragon = model }) })
local localPlayer = folder({
	PlayerGui = {},
	DiscoveredPets = {
		FindFirstChild = function()
			return if owned
				then {
					IsA = function()
						return true
					end,
					Value = true,
				}
				else nil
		end,
	},
	PetInventory = {
		GetChildren = function()
			return if bag
				then { {
					IsA = function()
						return true
					end,
					Value = "SantaCrystalDragon",
				} }
				else {}
		end,
	},
})
localPlayer.CharacterAdded = signal()
localPlayer.GetAttributeChangedSignal = signal
local input = { InputChanged = signal(), InputEnded = signal(), InputBegan = signal(), TouchPinch = signal() }
local render = signal()
local services = {
	Players = { LocalPlayer = localPlayer },
	ReplicatedStorage = folder({ Assets = assets }),
	UserInputService = input,
	RunService = { RenderStepped = render },
	GuiService = { ReducedMotionEnabled = true },
	TweenService = {
		Create = function()
			return { Play = ignore }
		end,
	},
}
local mods = {
	UIKit = {
		new = new,
		C = {},
		Button = function(_, opts)
			buttons[opts.name] = opts
		end,
		Close = ignore,
	},
	UIFeedback = { Play = ignore },
	ShopFxAssets = {},
	LivePrice = {},
	PetAnimator = {
		New = ignore,
		IsAnimated = function()
			return false
		end,
	},
	PadKit = {
		On = function()
			return false
		end,
	},
}
local env = {
	game = {
		GetService = function(_, k)
			return assert(services[k], k)
		end,
	},
	script = { Parent = folder(mods) },
	require = function(m)
		return m
	end,
	TweenInfo = { new = ignore },
}
for _, k in
	{
		"Enum",
		"Vector3",
		"Vector2",
		"CFrame",
		"Color3",
		"UDim",
		"UDim2",
		"NumberSequence",
		"NumberSequenceKeypoint",
		"ColorSequence",
		"ColorSequenceKeypoint",
	}
do
	env[k] = r[k]
end
local viewer = luau.load(source, { environment = env })()
for i = 1, 3 do
	owned, bag = i == 2, i == 3
	assert(viewer.Open({ preview = true, petId = "SantaCrystalDragon", rarity = "Divine", name = "Crystal Dragon" }))
	assert(viewer.IsOpen() and copy.Parent == seen.WorldModel and seen.Turntable.CurrentCamera == seen.Camera)
	local colored = false
	for _, p in copy:GetDescendants() do
		if math.abs(p.Color.R - p.Color.B) > 0.04 then
			colored = true
		end
	end
	assert(colored == (owned or bag))
	for _, size in { { 1280, 720 }, { 393, 852 }, { 667, 360 } } do
		seen.CreatureViewer.AbsoluteSize = r.Vector2.new(unpack(size))
		render.fire(0.016)
		local cam = seen.Camera.CFrame
		local view = seen.Turntable.Size
		local aspect = view.X.Offset / view.Y.Offset
		assert(cam.LookVector:Dot(-cam.Position.Unit) > 0.99)
		for _, p in copy:GetDescendants() do
			local center = cam:PointToObjectSpace(copy.pivot:PointToWorldSpace(p.CFrame.Position))
			local bound = -center.Z * math.tan(math.rad(18))
			assert(math.abs(center.Y) < bound and math.abs(center.X) < bound * aspect)
		end
	end
	local initial = seen.Camera.CFrame
	local drag = { UserInputType = r.Enum.UserInputType.MouseButton1, Position = v.zero }
	seen.Turn.InputBegan.fire(drag)
	input.InputChanged.fire({ UserInputType = r.Enum.UserInputType.MouseMovement, Position = v.new(80, 0, 0) })
	render.fire(0.016)
	assert(seen.Camera.CFrame ~= initial)
	input.InputEnded.fire(drag)
	buttons.Move.onClick()
	render.fire(0.016)
	assert(seen.Camera.CFrame == initial)
	buttons.Back.onClick()
	assert(not viewer.IsOpen() and not render.fire and seen.CreatureViewer.destroyed)
end
print(
	"PASS Crystal Dragon framing on three screens, undiscovered grey, collection and bag colour, rotation, reset, close"
)
