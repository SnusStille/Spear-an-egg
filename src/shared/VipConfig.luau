local ShopBindings = require(script.Parent:WaitForChild("ShopBindings"))
local VipConfig = {}
VipConfig.PassId = ShopBindings.Passes.VIP
VipConfig.Robux = 199
VipConfig.LaunchRobux = 149
VipConfig.LaunchEnds = 1798894800
VipConfig.TrainingBonus = 0.25
VipConfig.FreeX50PerDay = 1
VipConfig.TitleId = "VIP"
VipConfig.Perks = {
	{ Id = "Spear", Text = "Kingmaker spear: +25% Luck, +15% Power" },
	{ Id = "Power", Text = "+25% Training Power" },
	{ Id = "x50", Text = "1 free x50 Training Power every day" },
	{ Id = "Title", Text = "VIP title: throne, crown, gold effects" },
	{ Id = "Chat", Text = "Gold chat text + [VIP] tag" },
}
local RunService = game:GetService("RunService")

function VipConfig.OnSale(): boolean
	if VipConfig.PassId ~= 0 then return true end
	return require(script.Parent:WaitForChild("DevBuild")).IsDev() == true
end

function VipConfig.Day(p: number?): number
	return math.floor((p or os.time()) / 86400)
end

function VipConfig.Fallback()
	return if os.time() < VipConfig.LaunchEnds then VipConfig.LaunchRobux else VipConfig.Robux
end

function VipConfig.Offer(value: number?, p: number)
	local difference = VipConfig.LaunchEnds - p
	if type(value) ~= "number" or value <= 0 or value >= VipConfig.Robux or difference <= 0 then
		return nil, nil
	end
	return if value == VipConfig.LaunchRobux then VipConfig.Robux else nil, difference
end
return VipConfig