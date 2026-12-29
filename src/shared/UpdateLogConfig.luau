return {
	Version = 9,

	Order = { "Community", "Fixed", "New", "Better" },
	OrderNewFirst = { "New", "Better", "Community", "Fixed" },
	Kinds = {
		Community = { Label = "Thanks to Your Feedback", Icon = "heart", Color = Color3.fromRGB(178, 40, 58) },
		Fixed = { Label = "Bug Fixes", Icon = "bug", Color = Color3.fromRGB(164, 78, 20) },
		New = { Label = "New Content", Icon = "plus", Color = Color3.fromRGB(28, 108, 70) },
		Better = { Label = "Improvements", Icon = "up", Color = Color3.fromRGB(34, 84, 148) },
	},

	Window = {
		Title = "UPDATE LOG",
		Latest = "LATEST",
		Community = "COMMUNITY REQUESTED",
		Code = "FREE CODE",
		Footer = "Got an idea or found a bug? Use the Feedback mailbox at the spawn!",
	},

	-- Cleared per owner request (2026-12-28): all previous entries removed.
	-- Version bumped 8 -> 9 so players see the new log once. (Promo codes
	-- from old entries remain redeemable server-side; they are simply no
	-- longer displayed here.)
	Entries = {
		{
			Id = "soon",
			Title = "Update soon!",
			Date = "28 December 2026",
			Realm = "Both realms",
			Summary = "Update soon!",
			Sections = {
				{
					Kind = "New",
					Items = {
						{ Text = "Update soon!" },
					},
				},
			},
		},
	},
}
