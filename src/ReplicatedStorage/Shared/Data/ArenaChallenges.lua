local ArenaChallenges = {
	{
		id = "arena_bool_gate",
		title = "Bug Fix Race: Gate Power",
		objective = "Fix the broken boolean so the security gate opens.",
		hint = "The gate only opens when gateOpen is true.",
		starterCode = "local gateOpen = false",
		expectedAnswer = {
			type = "exact_match",
			value = "local gateOpen = true",
		},
	},
	{
		id = "arena_if_key",
		title = "Bug Fix Race: Key Check",
		objective = "Repair the condition so the key check passes.",
		hint = "Use hasKey in the if statement.",
		starterCode = "local hasKey = true\n\nif _____ then\n\t-- unlock\nend",
		expectedAnswer = {
			type = "contains",
			value = "if hasKey then",
		},
	},
	{
		id = "arena_function_reward",
		title = "Bug Fix Race: Reward Value",
		objective = "Return the correct reward before the timer runs out.",
		hint = "The reward amount is 25.",
		starterCode = "local function getReward()\n\treturn 0\nend",
		expectedAnswer = {
			type = "contains",
			value = "return 25",
		},
	},
}

return ArenaChallenges
