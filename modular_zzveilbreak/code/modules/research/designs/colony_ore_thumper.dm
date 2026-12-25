// Adds the flat-packed ore thumper (/obj/item/flatpacked_machine/ore_thumper)
// to both the Colony Fabricator (always unlocked) and the main station's
// Advanced Mining Technology research node (PROTOLATHE | AWAY_LATHE).

/datum/design/flatpack_ore_thumper
	name = "Flat-Packed Ore Thumper"
	desc = "A deployable frame with a heavy block of metal suspended atop a pipe. Must be deployed outdoors on suitable terrain and given a wired power connection to bring up buried resources."
	id = "flatpack_ore_thumper"
	build_type = COLONY_FABRICATOR | PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = SHEET_MATERIAL_AMOUNT * 15,
		/datum/material/glass = SHEET_MATERIAL_AMOUNT * 5,
		/datum/material/titanium = SHEET_MATERIAL_AMOUNT * 5,
		/datum/material/silver = SHEET_MATERIAL_AMOUNT,
		/datum/material/gold = HALF_SHEET_MATERIAL_AMOUNT,
	)
	build_path = /obj/item/flatpacked_machine/ore_thumper
	category = list(
		"/Flatpacked Machines/Materials",
		RND_CATEGORY_MACHINE + RND_SUBCATEGORY_MACHINE_CARGO,
	)
	departmental_flags = DEPARTMENT_BITFLAG_CARGO | DEPARTMENT_BITFLAG_ENGINEERING | DEPARTMENT_BITFLAG_SCIENCE
	construction_time = 8 SECONDS

/datum/techweb_node/mining_adv/New()
	design_ids += list(
		"flatpack_ore_thumper",
	)
	return ..()
