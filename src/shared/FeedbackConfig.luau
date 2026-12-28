return {
	MaxChars = 1000,
	MinChars = 5,
	Cooldown = 60,
	DailyLimit = 8,
	SpamPerDay = 3,
	Icons = {
		Bugs = "rbxassetid://137642692280125",
		Reports = "rbxassetid://83839867934931",
		Feedback = "rbxassetid://100089221472139",
		Envelope = "rbxassetid://79916373788992",
	},
	Order = { "Bugs", "Reports", "Feedback" },
	Categories = {
		Bugs = {
			Label = "Bugs", Hint = "Glitches & broken features", Prompt = "Describe the bug", Placeholder = "What happened? Where were you and what were you doing when it happened?",

			Top = Color3.fromRGB(255, 122, 110), Bot = Color3.fromRGB(214, 52, 44),
		},
		Reports = {
			Label = "Reports", Hint = "Exploiters & bad behaviour", Prompt = "Describe what happened", Placeholder = "What did they do? When and where did it happen?",

			Top = Color3.fromRGB(255, 206, 96), Bot = Color3.fromRGB(236, 136, 24),
		},
		Feedback = {
			Label = "Feedback", Hint = "Ideas & opinions", Prompt = "Share your idea or opinion", Placeholder = "What would make Spear an Egg! even better?",

			Top = Color3.fromRGB(150, 236, 104), Bot = Color3.fromRGB(56, 172, 52),
		},
	},
	Reasons = {
		cooldown = "Please wait a moment before sending another message.",
		daily = "You've reached today's limit. Thank you for all the feedback!",
		duplicate = "You already sent this message.",
		short = "Please write a little more.",
		words = "Please tell us in words, so we can understand it.",
		blocked = "Roblox hid your whole message. Please try other words.",
		long = "Your message is too long (1,000 characters max).",
		category = "Please choose a category.",
		target = "That username doesn't look right.",
		target_missing = "We couldn't find a player with that username.",
		target_self = "You can't report yourself.",
		filter = "Your message couldn't be checked right now. Please try again.",
		save = "Your message couldn't be saved. Please try again in a moment.",
		busy = "Still sending your last message...",
		loading = "Still loading, try again in a moment.",
		bad = "Something went wrong. Please try again.",
	},
}