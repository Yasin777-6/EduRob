local ArenaConfig = {
	UnlockCompletedLessons = 5,
	MaxAttemptsPerChallenge = 5,
	DefaultRating = 0,
	RankTiers = {
		{ min = 0, title = "Newbie", color = Color3.fromRGB(148, 163, 184) },
		{ min = 200, title = "Apprentice", color = Color3.fromRGB(96, 165, 250) },
		{ min = 400, title = "Solver", color = Color3.fromRGB(87, 214, 144) },
		{ min = 700, title = "Script Coder", color = Color3.fromRGB(250, 204, 21) },
		{ min = 1000, title = "Logic Master", color = Color3.fromRGB(251, 146, 60) },
		{ min = 1400, title = "Arena Engineer", color = Color3.fromRGB(248, 113, 113) },
		{ min = 1800, title = "Lua Expert", color = Color3.fromRGB(192, 132, 252) },
		{ min = 2200, title = "Roblox Architect", color = Color3.fromRGB(45, 212, 191) },
	},
}

return ArenaConfig
