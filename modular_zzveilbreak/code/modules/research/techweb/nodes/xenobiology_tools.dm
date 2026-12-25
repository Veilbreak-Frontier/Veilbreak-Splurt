/datum/techweb_node/xenobiology_tools
	display_name = "Xenobiology Tools"
	description = "Bluespace-accelerated containment for xenobiological cores and crossbred extracts."
	prerequisite_nodes = list(/datum/techweb_node/parts_bluespace, /datum/techweb_node/xenobiology)
	unlocked_designs = list(
		/datum/design/bluespace_science_bag,
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_2_POINTS)
	discount_experiments = list(/datum/experiment/scanning/points/slime/crossbreed = TECHWEB_TIER_1_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE)
