// Modern /tg/ typepath-based techweb integration for MCR Microstar Microfusion

/datum/techweb_node/parts/New()
	unlocked_designs += list(
		/datum/design/microfusion/cell/basic,
	)
	return ..()

/datum/techweb_node/parts_upg/New()
	unlocked_designs += list(
		/datum/design/microfusion/cell/enhanced,
	)
	return ..()

/datum/techweb_node/energy_manipulation/New()
	unlocked_designs += list(
		/datum/design/microfusion/phase_emitter/enhanced,
		/datum/design/microfusion/attachment/unique/camo_black,
		/datum/design/microfusion/attachment/unique/camo_nanotrasen,
		/datum/design/microfusion/attachment/underbarrel/heatsink,
		/datum/design/microfusion/attachment/unique/rgb,
	)
	return ..()

/datum/techweb_node/parts_adv/New()
	unlocked_designs += list(
		/datum/design/microfusion/cell/advanced,
	)
	return ..()

/datum/techweb_node/improved_microfusion
	display_name = "Improved Microfusion Technology"
	description = "Improvements to part manufacturing methods allow us to manufacture additional attachments for the MCR."
	prerequisite_nodes = list(
		/datum/techweb_node/parts_adv,
	)
	unlocked_designs = list(
		/datum/design/microfusion/cell_attachment/overcapacity,
		/datum/design/microfusion/cell_attachment/stabilising,
		/datum/design/microfusion/attachment/barrel/scatter,
		/datum/design/microfusion/attachment/barrel/hellfire,
		/datum/design/microfusion/phase_emitter/advanced,
		/datum/design/microfusion/attachment/barrel/lance,
		/datum/design/microfusion/attachment/underbarrel/grip,
		/datum/design/microfusion/attachment/rail_slot/rail,
		/datum/design/microfusion/attachment/rail_slot/scope,
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_1_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE, RADIO_CHANNEL_SECURITY)

/datum/techweb_node/bluespace_microfusion
	display_name = "Bluespace Microfusion Technology"
	description = "Bluespace tinkering plus microfusion technology!"
	prerequisite_nodes = list(
		/datum/techweb_node/improved_microfusion,
		/datum/techweb_node/parts_bluespace,
		/datum/techweb_node/beam_weapons,
		/datum/techweb_node/electric_weapons,
		/datum/techweb_node/fusion,
	)
	unlocked_designs = list(
		/datum/design/microfusion/cell/bluespace,
		/datum/design/microfusion/attachment/barrel/repeater,
		/datum/design/microfusion/phase_emitter/bluespace,
		/datum/design/microfusion/cell_attachment/selfcharging,
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_2_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE, RADIO_CHANNEL_SECURITY)

/datum/techweb_node/quantum_microfusion
	display_name = "Quantum Microfusion Technology"
	description = "Bleeding edge microfusion tech, making use of the latest in materials and components, bluespace or otherwise."
	prerequisite_nodes = list(
		/datum/techweb_node/bluespace_microfusion,
		/datum/techweb_node/alien/base,
	)
	unlocked_designs = list(
		/datum/design/microfusion/attachment/barrel/xray,
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_3_POINTS)
	announce_channels = list(RADIO_CHANNEL_SCIENCE, RADIO_CHANNEL_SECURITY)

/datum/techweb_node/illegal_microfusion
	display_name = "Illegal Microfusion Technology"
	description = "Microfusion tech that has previously been banned by TerraGov. I love the smell of plasma in the mornings."
	prerequisite_nodes = list(
		/datum/techweb_node/improved_microfusion,
		/datum/techweb_node/syndicate_basic,
	)
	unlocked_designs = list(
		/datum/design/microfusion/attachment/barrel/superheat,
		/datum/design/microfusion/attachment/barrel/scatter/max,
		/datum/design/microfusion/attachment/barrel/repeater/penetrator,
		/datum/design/microfusion/attachment/unique/camo_syndicate,
		/datum/design/microfusion/attachment/barrel/suppressor,
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_4_POINTS)

/datum/techweb_node/clown_microfusion
	display_name = "Honkicron Clownery Systems Technology"
	description = "Microfusion tech that is proprietary tech of Honkicron Clownery Systems. HONK!!"
	prerequisite_nodes = list(
		/datum/techweb_node/improved_microfusion,
	)
	unlocked_designs = list(
		/datum/design/microfusion/attachment/barrel/honk,
		/datum/design/microfusion/attachment/unique/camo_bananium,
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_1_POINTS)
