local settings = game:GetService("ReplicatedStorage")
local groupId = settings:GetAttribute("StilleCommunityId")
return {
	GroupId = if type(groupId) == "number" and groupId > 0 and groupId % 1 == 0 then groupId else 0,
	GroupName = settings:GetAttribute("StilleCommunityName") or "Stilledev",
	Cash = 5000,
	PetPool = { "Forest_5", "Desert_4", "Desert_5" },
}