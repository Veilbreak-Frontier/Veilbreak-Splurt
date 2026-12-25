/datum/techweb_node/engines_of_old
	display_name = "Engines of Old"
	description = "Legacy engineering marvels from the past: Antimatter Engines, Particle Accelerators, and Radiation Collectors."
	prerequisite_nodes = list(/datum/techweb_node/parts_upg)
	unlocked_designs = list(
		/datum/design/board/am_control_unit,
		/datum/design/board/particle_control,
		/datum/design/board/rad_collector,
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_2_POINTS)
	announce_channels = list(RADIO_CHANNEL_ENGINEERING)
