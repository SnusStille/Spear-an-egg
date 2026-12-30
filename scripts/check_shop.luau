-- Read-only offline checks. The production mapping must remain off for TEST 05.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local source = fs.readFile("src/shared/ShopBindings.luau")
local owner = 1
local studio = false
local game = { GameId = 10796398333, CreatorId = owner, CreatorType = "User" }
local attributes = {}
function game:GetService(key)
	if key == "ReplicatedStorage" then return { GetAttribute = function(_, k) return attributes[k] end } end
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
assert(count == 66)
attributes.StillePass_x2Cash = 1
attributes.StilleProduct_Cash1 = 2
attributes.StilleProduct_Gift_Cash1 = 3
assert(not run(source).PassCheckout)
attributes.StilleCheckout = true
local test = source
assert(run(test).PassCheckout and run(test).Passes.x2Cash == 1)
assert(run(test).Products.Cash1 == 2 and run(test).Products.Gift_Cash1 == 0)
attributes.StillePass_x2Power = 1
local duplicate = run(test)
assert(duplicate.Passes.x2Cash == 0 and duplicate.Passes.x2Power == 0)
attributes.StillePass_x2Power = nil
studio = true
assert(not run(test).PassCheckout)
studio = false
game.CreatorId = 0
assert(not run(test).PassCheckout and run(test).Passes.x2Cash == 0)
game.CreatorId = owner
game.GameId = 0
assert(not run(test).PassCheckout and run(test).Passes.x2Cash == 0)
print("PASS 66 disabled bindings, synthetic checkout, duplicate IDs, wrong universe, wrong creator, Studio")
