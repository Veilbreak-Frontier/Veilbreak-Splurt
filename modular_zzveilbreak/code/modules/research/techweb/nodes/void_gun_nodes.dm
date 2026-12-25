/// Void gun research tree

/datum/techweb_node/void_guns
	display_name = "Void Guns"
	description = "Advanced void-tuned directed-energy firearms."
	prerequisite_nodes = list(/datum/techweb_node/electric_weapons, /datum/techweb_node/exotic_ammo)
	unlocked_designs = list(
		/datum/design/void_piercer,
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = 80)
	announce_channels = list(RADIO_CHANNEL_SECURITY, RADIO_CHANNEL_SCIENCE)
