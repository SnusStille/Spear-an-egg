-- Read-only offline checks. The production mapping must remain off for TEST 03.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local source = fs.readFile("src/shared/ShopBindings.luau")
local owner = 1
local studio = false
local game = { GameId = 10796398333, CreatorId = owner, CreatorType = "User" }
function game:GetService(key)
	assert(key == "RunService")
	return {
		IsStudio = function()
			return studio
		end,
	}
end
local function run(code)
	return luau.load(
		code,
		{
			environment = {
				game = game,
				Enum = { CreatorType = { User = "User" } },
				script = { Parent = {
					WaitForChild = function(_, k)
						return k
					end,
				} },
				require = function(name)
					assert(name == "OwnerConfig")
					return {
						GetOwnerUserId = function()
							return owner
						end,
					}
				end,
			},
		}
	)()
end
local default = run(source)
assert(not default.PassCheckout)
local count = 0
for _, group in { default.Products, default.Passes } do
	for _, id in group do
		assert(id == 0)
		count += 1
	end
end
assert(count == 61)
local test = source:gsub("checkoutApproved = false", "checkoutApproved = true"):gsub("x2Cash = 0", "x2Cash = 1")
assert(run(test).PassCheckout and run(test).Passes.x2Cash == 1)
local duplicate = run((test:gsub("x2Power = 0", "x2Power = 1")))
assert(duplicate.Passes.x2Cash == 0 and duplicate.Passes.x2Power == 0)
studio = true
assert(not run(test).PassCheckout)
studio = false
game.CreatorId = 0
assert(not run(test).PassCheckout and run(test).Passes.x2Cash == 0)
game.CreatorId = owner
game.GameId = 0
assert(not run(test).PassCheckout and run(test).Passes.x2Cash == 0)
print("PASS 61 disabled bindings, synthetic checkout, duplicate IDs, wrong universe, wrong creator, Studio")
