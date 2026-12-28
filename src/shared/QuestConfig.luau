local QuestConfig = {
	Version = 1,
	Enabled = true,
	RewardsEnabled = true,
	ResetHourUTC = 0,
	Slots = 3,
	TierNames = { "EASY", "MEDIUM", "HARD" },

	Rewards = {
		{ { Kind = "Money", Minutes = 20, MinAmount = 5000 } },
		{ { Kind = "Money", Minutes = 30, MinAmount = 10000 }, { Kind = "Boost", Boost = "Luck", Minutes = 10 } },
		{ { Kind = "Money", Minutes = 45, MinAmount = 25000 }, { Kind = "VoidCharge", Count = 1 } },
	},
	Bonus = { { Kind = "Money", Minutes = 60, MinAmount = 50000 }, { Kind = "Boost", Boost = "Power", Minutes = 15 } },

	Templates = {
		{ Id = "Throw", Kind = "throw", Text = "Throw your spear %d times", Need = { 5, 12, 25 }, Icon = "Spear" },
		{ Id = "Hatch", Kind = "hatch", Text = "Hatch %d animals", Need = { 3, 8, 15 }, Icon = "Paw" },
		{
			Id = "HatchRare",
			Kind = "hatch",
			Text = "Hatch %d Rare or better animals",
			Need = { 1, 3, 6 },
			Icon = "Paw",
			MinRarity = "Rare",
		},
		{
			Id = "Train",
			Kind = "train",
			Text = "Land %d training hits",
			Need = { 100, 250, 500 },
			Icon = "Power",
			MinMachine = 1,
		},
		{ Id = "Play", Kind = "minutes", Text = "Play for %d minutes", Need = { 10, 20, 40 }, Icon = "Trophy" },
	},

	RarityOrder = { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Mythic = 5, Secret = 6, Divine = 7, Cosmic = 8 },
}
function QuestConfig.Get(id: string)
	for _, template in ipairs(QuestConfig.Templates) do
		if template.Id == id then return template end
	end
	return nil
end

function QuestConfig.Active(): boolean
	if QuestConfig.Enabled == true then return true end
	return game:GetService("RunService"):IsStudio()
		and game:GetService("ReplicatedStorage"):GetAttribute("DebugQuests") == true
end
function QuestConfig.RewardsActive(): boolean
	if QuestConfig.RewardsEnabled == true then return true end
	return game:GetService("RunService"):IsStudio()
		and game:GetService("ReplicatedStorage"):GetAttribute("DebugQuestRewards") == true
end

function QuestConfig.Describe(id: string, p: number): string
	local template = QuestConfig.Get(id)
	if not template then return "Quest" end
	return string.format(template.Text, p)
end

return QuestConfig