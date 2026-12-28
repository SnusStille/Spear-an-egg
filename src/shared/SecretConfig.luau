local SecretConfig = {}

SecretConfig.RarityId = "Secret"

SecretConfig.Style = {
	Title = "SECRET",
	Banner = "SECRET ANIMAL DISCOVERED!",
	Primary = Color3.fromRGB(255, 255, 255),
	Dark = Color3.fromRGB(12, 12, 16),
	Shell = Color3.fromRGB(20, 20, 24),
	Crack = Color3.fromRGB(255, 255, 255),
	Stroke = Color3.fromRGB(0, 0, 0),
}

SecretConfig.Pets = { Frostpeak = { "Frostpeak_6" } }

function SecretConfig.PoolFor(key: string?)
	return key and SecretConfig.Pets[key] or {}
end

function SecretConfig.HasSecret(p: string?): boolean
	return #SecretConfig.PoolFor(p) > 0
end

return SecretConfig