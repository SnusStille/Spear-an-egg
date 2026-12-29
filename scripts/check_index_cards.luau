-- Run from the repository root with Lune. Test the actual card builder with a mock UI.
local r = require("@lune/roblox")
local source = require("@lune/fs").readFile("src/client/Controllers/PetIndexController.client.luau")
local function cut(a, b)
	local start = assert(source:find(a, 1, true))
	return source:sub(start, assert(source:find(b, start, true)) - 1)
end
local seen, texts, art = {}, {}, {}
local model = {}
function model:FindFirstChild()
	return self
end
function model:IsA(kind)
	return kind == "Model"
end
local function new(kind, parent, props)
	props.Destroy = function() end
	seen[kind] = props
	if props.Name == "Art" then
		art = props
	end
	return props
end
local function noop() end
local code = cut("local function portrait(", "local function claimSet(")
	.. cut("local function petCard(", "local columns,")
	.. "return petCard"
local env = {
	warn = print,
	ReplicatedStorage = model,
	new = new,
	white = r.Color3.new(1, 1, 1),
	rgb = r.Color3.fromRGB,
	ink = r.Color3.new(),
	Vector3 = r.Vector3,
	UDim2 = r.UDim2,
	CFrame = r.CFrame,
	Enum = r.Enum,
	IndexArt = { Fit = noop },
	box = function()
		return {}
	end,
	round = noop,
	gradient = noop,
	label = function(_, text)
		texts[text] = true
		return {}
	end,
	PetConfig = {
		GetRarity = function()
			return { Id = "Rare", Color = r.Color3.new() }
		end,
	},
	ViewportModelCache = {
		Clone = function()
			return {
				GetBoundingBox = function()
					return r.CFrame.new(), r.Vector3.one
				end,
				GetPivot = function()
					return r.CFrame.new()
				end,
				PivotTo = noop,
			}
		end,
	},
}
local card = require("@lune/luau").load(code, { environment = env })()
for _, found in { false, true } do
	table.clear(seen)
	table.clear(texts)
	card({}, { Id = "Test", DisplayName = "Squirrel" }, 0, 0, 120, 145, found, false)
	assert(seen.ViewportFrame and not seen.ImageLabel)
	assert(seen.ViewportFrame.ImageColor3 == (if found then env.white else env.ink))
	assert(texts.Squirrel == found or (not found and texts.Unknown and not texts.Squirrel))
	assert(
		if found
			then texts.RARE and texts.COLLECTED
			else texts["???"] and texts.LOCKED and art.BackgroundTransparency == 0
	)
	print("PASS", if found then "discovered portrait" else "black silhouette and hidden name")
end
