local ProfileSchema = {
	Stats = {
		Hunger = {
			Max = 100,
			Current = 100,
		},
	},
	Skills = {
		Planting = {
			Experience = 0,
		},
		Harvesting = {
			Experience = 0,
		},
	},
	Heartiness = 0,
	Starving = false,
	StartedStarvingAt = nil,
}

return ProfileSchema
