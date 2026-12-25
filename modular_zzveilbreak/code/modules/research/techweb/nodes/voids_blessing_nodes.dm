/// Void's Blessing Tech Tree
/// Research nodes related to harnessing the power of the void

/datum/techweb_node/voids_blessing
	display_name = "Void's Blessing"
	description = "Harness the power of the void to extract materials from nothingness."
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_4_POINTS)
	prerequisite_nodes = list(/datum/techweb_node/mining)
	unlocked_designs = list(
		/datum/design/board/void_miner,
		/datum/design/board/entropic_converter,
		/datum/design/board/void_infuser,
		/datum/design/board/portal_machine,
		/datum/design/board/portal_control,
	)

/* Temporarily disabled: Void's Influence node uses WIP machines

/datum/techweb_node/voids_influence
    id = "voids_influence"
    display_name = "Void's Influence"
    description = "Further harness the void to manipulate radiation and space."
    research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 5000)
    prereq_ids = list("voids_blessing")
    design_ids = list(
        "void_radiation_collector",
        "void_bluespace_sender"
    )

*/
/// Tier 5 (void) stock parts. Requires Bluespace Parts and completing Voidshard Analysis.
/datum/techweb_node/parts_void
	display_name = "Void Parts"
	description = "Components touched by the void—cold, precise, and hungry. Requires voidshard analysis and tier 4 parts research."
	prerequisite_nodes = list(/datum/techweb_node/parts_bluespace)
	required_experiments = list(/datum/experiment/scanning/voidshard_analysis)
	unlocked_designs = list(
		/datum/design/void_capacitor,
		/datum/design/void_scanning_module,
		/datum/design/void_servo,
		/datum/design/void_micro_laser,
		/datum/design/void_matter_bin,
		/datum/design/void_cell,
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_5_POINTS)
	announce_channels = list(RADIO_CHANNEL_ENGINEERING, RADIO_CHANNEL_SCIENCE)

