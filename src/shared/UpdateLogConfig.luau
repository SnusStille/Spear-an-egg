return {
	Version = 8,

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

	Entries = {
		{
			Id = "community_1",
			Title = "The Community Update",
			Date = "28 December 2026",
			Realm = "Both realms",
			Summary = "A lot of this update started with your messages. Thank you for every idea and bug report!",
			Codes = {
				{
					Code = "update6.5",
					Gives = "1 Void Spear  +  x2 Luck and x2 Cash for 15 minutes",
					Gives2 = "1 Void Spear  +  x2 Luck and x2 Essence for 15 minutes",
				},
			},
			OpenOnce = true,
			Sections = {
				{
					Kind = "Community",
					Items = {
						{
							Text = "Both realms run smoother. If the game is still slow on your phone or PC, Performance Mode turns on by itself. You can change it in Settings.",
						},
						{ Text = "Offline earnings work in Realm II. You get Void Essence for the time you were away." },
						{ Text = "You can send and open gifts in Realm II." },
						{
							Text = "When you throw back into an older world, your spear lands in the good spots again. That makes filling your Index much easier.",
						},
						{
							Text = "On phones, big windows fit your screen: everything is bigger and nothing is in the way.",
						},
						{ Text = "Chat works on Xbox and PlayStation, when your account can use it." },
						{ Text = "The Blizzard has a beautiful winter sky now. No more plain gray!" },
						{ Text = "Your place on a Realm II leaderboard now shows above your head." },
					},
				},
				{
					Kind = "Fixed",
					Items = {
						{ Text = "Your spear no longer disappears while you hit an egg." },
						{ Text = "Legs and wings of Realm II animals stay where they belong." },
						{ Text = "Titles for giant eggs count every egg you help break." },
						{ Text = "Hidden animals stay hidden, also during throws and hatches." },
						{
							Text = "Safer saving: if a save ever goes wrong, the game brings your progress back the next time you join.",
						},
						{ Text = "Void Spears no longer fail when you press USE, even with slow internet." },
						{ Text = "The Fusion machine always answers now. You no longer have to rejoin to use it." },
						{
							Text = "Void Essence from the shop counts for your next world and the leaderboard, also what you got before.",
						},
						{ Text = "Some VIP owners were missing benefits. Now everyone gets all of them." },
						{
							Text = "Controllers: menus no longer press buttons behind a window, and you can walk and look around right after closing one.",
						},
						{
							Text = "No more long black screen when a throw starts. If a hatch scene ever stops early, the game tells you which animal you got.",
						},
						{ Text = "The plot upgrade sign works from everywhere you can press it." },
						{
							Text = "Every title says exactly what you have to do, and being #1 on any leaderboard gives you the Champion title.",
						},
						{
							Text = "Animals with the Riftglitch look no longer turn into a white square.",
						},
					},
				},
				{
					Kind = "New",
					Items = {
						{
							Text = "Dreadwyrm, the new top weapon of the Hunter Guild: a living dragon that sleeps on your back and wakes up in your hand. Every throw with it is PERFECT.",
						},
						{
							Text = "New Hunter Guild quests, like PERFECT throws in a row, giant eggs and new Index finds. They fit how far you are in the game.",
						},
						{
							Text = "Eight new titles for the time you have played, from 1 hour all the way to 500 hours.",
							Community = true,
						},
						{ Text = "Three new titles for filling the Mutation Index of Realm I, Realm II or both." },
						{
							Text = "Some titles have their own way of walking now, and some give you a glowing face. You can turn both off in the Titles menu.",
						},
						{ Text = "x2 Training Speed: a new permanent pass that works in both realms." },
						{
							Text = "Giant Eggs are a race against the clock now: break the egg before the time runs out, or it gets away and nobody gets an animal.",
						},
						{
							Text = "The Animal Index has a picture for every world, and you can see right away what an animal earns and how rare it is.",
						},
						{
							Text = "The new Achievements list shows every title with its picture, what you have to do and how close you are.",
						},
						{ Text = "When you pick an egg, the rarest one stands in front and is the biggest." },
						{ Text = 'The Fusion machine lights up and shows a "!" when you can fuse.' },
						{ Text = "In Realm II, a soft yellow line on the ground shows you the way to your next goal." },
						{
							Text = "Limited spears in the Spear Shop have clearer cards and go from weakest to strongest.",
						},
						{ Text = "Leaderboards are easy to read: titles and spear effects no longer cover them." },
						{ Text = "Menus are a little see-through now, while words and buttons stay clear." },
						{ Text = "This Update Log! You can always look up here what is new." },
					},
				},
			},
		},
		{
			Id = "realm2",
			NewFirst = true,
			Title = "Realm II: The Corruption",
			Date = "26 December 2026",
			Realm = "Realm II",
			Summary = "The gate opened, and a whole second realm was waiting behind it.",
			Sections = {
				{
					Kind = "New",
					Items = {
						{ Text = "A new dimension with 16 worlds and 96 corrupted animals.", Community = true },
						{ Text = "Fusion: turn 3 of the same animal into 1 powerful Eclipse animal.", Community = true },
						{ Text = "A story in chapters, with big fights against Veyroth and his own blade as a reward." },
						{ Text = "Void Essence, corrupted training machines and eight new spears, only in Realm II." },
						{ Text = "Three new weapons in the Hunter Guild: Thunder Fang, Frost Monarch and Phoenix." },
						{
							Text = "Giant Eggs in both realms: every 20 minutes one lands in front of the throw line. Break it together and everyone who hits it gets an animal.",
						},
						{
							Text = "New leaderboards for Time Played, Top Essence and the rarest animal of Realm II.",
						},
					},
				},
				{
					Kind = "Better",
					Items = {
						{ Text = "You can play with a controller in both realms." },
						{ Text = "The Spear Shop has clear tabs and a button that equips your best spear." },
						{ Text = "Gifts and messages wait until your cinematic is over, so you never miss them." },
						{
							Text = "You can walk through machines, plots and other players, so nobody gets stuck.",
						},
					},
				},
			},
		},
		{
			Id = "cinematics",
			NewFirst = true,
			Title = "New Throws, New Hatches",
			Date = "23 December 2026",
			Summary = "Every throw became a show, and the gate to Realm II appeared at the spawn.",
			Sections = {
				{
					Kind = "New",
					Items = {
						{
							Text = "All-new throw and hatch scenes. The better the world and the egg, the bigger the show.",
						},
						{ Text = "Before your spear flies, you can see how your total Luck comes together." },
						{ Text = "Titles got new effects and their own poses." },
						{ Text = "The locked gate to Realm II, with a countdown above it." },
					},
				},
				{
					Kind = "Fixed",
					Items = {
						{
							Text = "Secret animals are no longer locked, so you can sell the ones you do not need.",
							Community = true,
						},
						{
							Text = "THROW AGAIN is faster: you can skip the flight when you already know every animal in the row.",
							Community = true,
						},
						{ Text = "Two boosts of the same kind now add up their time." },
					},
				},
			},
		},
		{
			Id = "world16",
			Title = "World 16: Shattered Reality",
			Date = "18 December 2026",
			Sections = {
				{
					Kind = "New",
					Items = {
						{ Text = "Shattered Reality, the last world of Realm I, with six new animals." },
						{ Text = "A new training machine: the Riftbreaker Trainer." },
						{
							Text = "The Feedback mailbox at the spawn. Tell us your ideas and report bugs right in the game.",
						},
					},
				},
			},
		},
		{
			Id = "raid1",
			Title = "Celestial Raid",
			Date = "17 December 2026",
			Sections = {
				{
					Kind = "New",
					Items = {
						{
							Text = "Our first raid: everyone in the server fought one giant Celestial Egg together with Stille.",
						},
						{
							Text = "Everyone who fought got the Starpiercer spear and the Astral Regent.",
						},
					},
				},
			},
		},
		{
			Id = "worlds13_15",
			Title = "Three New Worlds",
			Date = "11 December 2026",
			Sections = {
				{
					Kind = "New",
					Items = {
						{ Text = "Umbral, Wasteland and Celestial: three new worlds with 18 new animals." },
						{
							Text = "The Hunter Guild. Finish quests, earn Hunter Tokens and trade them for special spears.",
						},
						{
							Text = "World Egg Hunts: a special egg appears in one of the worlds, and the whole server goes after it.",
						},
						{ Text = "Two new training machines: Andromeda and Omniverse." },
					},
				},
				{
					Kind = "Better",
					Items = {
						{
							Text = "Performance Mode in Settings, for phones and PCs that need a lighter game.",
						},
					},
				},
			},
		},
		{
			Id = "awakening",
			Title = "Awakening",
			Date = "3 December 2026",
			Summary = "The first big update. Animals started to mutate!",
			Sections = {
				{
					Kind = "New",
					Items = {
						{ Text = "Size mutations: your animal can hatch Big, Huge, Giant, Colossal or even Titan." },
						{ Text = "Five special looks to find: Golden, Chrome, Void, Rainbow and Universe." },
						{ Text = "Hatch scenes that show your animal grow and change." },
						{
							Text = "Lucky Snowfall: while it snows, everyone gets x2 Luck. Today it is called the Blizzard.",
						},
					},
				},
				{
					Kind = "Better",
					Items = {
						{
							Text = "A much quicker tutorial: the training part only takes a few seconds.",
							Community = true,
						},
						{ Text = "Big animals no longer block your view while you train." },
					},
				},
			},
		},
		{
			Id = "launch",
			Title = "Official Launch",
			Date = "27 November 2026",
			Summary = "The day it all began.",
			Sections = {
				{
					Kind = "New",
					Items = {
						{ Text = "Spear an Egg! opened with 12 worlds and 72 animals." },
						{ Text = "Train your Power, throw your spear further and hatch the egg you hit." },
						{
							Text = "Fill the Animal Index, collect titles, send gifts to friends and earn money while you are away.",
						},
					},
				},
			},
		},
	},
}