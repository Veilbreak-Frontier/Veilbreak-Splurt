// Expands Paramedic default (minimal_access) ID trim permissions so Paramedics can traverse
// Cargo -> Station Mining -> Mining Shuttle -> Mining Outpost -> Lavaland external airlocks by default.

/datum/id_trim/job/paramedic/New()
	. = ..()
	minimal_access |= list(
		ACCESS_CARGO,
		ACCESS_SHIPPING,
		ACCESS_MINING,
		ACCESS_MINING_STATION,
		ACCESS_MINERAL_STOREROOM,
		ACCESS_MECH_MINING,
	)
