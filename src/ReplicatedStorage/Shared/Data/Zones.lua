local Zones = {
	{
		id = "basics",
		title = "Basics",
		order = 1,
		description = "Start with the simplest Lua values: booleans, strings, and numbers.",
		lessonIds = {
			"open_the_door",
			"name_the_bot",
			"lift_the_platform",
		},
	},
	{
		id = "logic",
		title = "Logic",
		order = 2,
		description = "Use operators and conditions to make systems react the right way.",
		lessonIds = {
			"power_calculator",
			"key_check",
			"safe_or_alarm",
			"compare_values",
		},
	},
	{
		id = "loops",
		title = "Loops",
		order = 3,
		description = "Repeat actions using for and while loops.",
		lessonIds = {
			"blink_the_lights",
			"count_to_launch",
		},
	},
	{
		id = "functions",
		title = "Functions",
		order = 4,
		description = "Group reusable actions with functions, parameters, and return values.",
		lessonIds = {
			"repair_the_bridge_function",
			"speed_booster",
			"reward_machine",
		},
	},
	{
		id = "projects",
		title = "Mini Projects",
		order = 5,
		description = "Small playable coding projects that combine multiple basics.",
		lessonIds = {
			"robot_dialogue_project",
			"guess_number_project",
			"security_gate_project",
		},
	},
}

return Zones
