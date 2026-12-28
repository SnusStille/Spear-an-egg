local ShopBindings = require(script.Parent:WaitForChild("ShopBindings"))
local VoidSpearConfig = {}

VoidSpearConfig.SpearId = "Void_Spear"
VoidSpearConfig.Multiplier = 100

VoidSpearConfig.Products = {
	{ Tier = 1, Robux = 9, ProductId = ShopBindings.Products.VoidIntro1 },
}

VoidSpearConfig.LegacyProductIds = {}

VoidSpearConfig.PaidEnabled = false

function VoidSpearConfig.ProductFor(x: number)
	local clamped = math.clamp(math.floor(x) + 1, 1, #VoidSpearConfig.Products)
	local product = VoidSpearConfig.Products[clamped]
	if not product or product.ProductId == 0 or product.Robux <= 0 then return nil end
	return product
end

VoidSpearConfig.Bundles = {
	{ Id = "VoidBundle3", Count = 3, Robux = 25, ProductId = ShopBindings.Products.VoidBundle3, Tag = "Good Value" },
	{ Id = "VoidBundle8", Count = 8, Robux = 65, ProductId = ShopBindings.Products.VoidBundle8, Tag = "Better Value" },
	{ Id = "VoidBundle30", Count = 30, Robux = 239, ProductId = ShopBindings.Products.VoidBundle30, Tag = "Great Value" },
	{ Id = "VoidBundle50", Count = 50, Robux = 389, ProductId = ShopBindings.Products.VoidBundle50, Tag = "Most Value" },
}
function VoidSpearConfig.BundleById(id)
	for _, bundle in ipairs(VoidSpearConfig.Bundles) do
		if bundle.Id == id then return bundle end
	end
	return nil
end
function VoidSpearConfig.BundleForProduct(legacyProductId: number)
	for _, bundle in ipairs(VoidSpearConfig.Bundles) do
		if bundle.ProductId ~= 0 and bundle.ProductId == legacyProductId then return bundle end
	end
	return nil
end

function VoidSpearConfig.IsProduct(legacyProductId: number): boolean
	for _, product in ipairs(VoidSpearConfig.Products) do
		if product.ProductId ~= 0 and product.ProductId == legacyProductId then return true end
	end
	if table.find(VoidSpearConfig.LegacyProductIds, legacyProductId) then return true end
	return VoidSpearConfig.BundleForProduct(legacyProductId) ~= nil
end

return VoidSpearConfig