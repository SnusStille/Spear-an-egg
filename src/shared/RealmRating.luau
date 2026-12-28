local RealmRating = {}
RealmRating.Scale = { Wasteland = 1000, Celestial = 10000, ShatteredReality = 100_000 }
function RealmRating.Here(): number
	return if workspace:GetAttribute("Dimension") == "Corruption" then 2 else 1
end
function RealmRating.Of(key: string?, p: number?)
	if (p or RealmRating.Here()) ~= 2 or not key then return 1 end
	return RealmRating.Scale[key] or 1
end
return RealmRating