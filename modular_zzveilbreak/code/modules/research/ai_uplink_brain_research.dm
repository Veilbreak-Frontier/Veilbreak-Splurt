// Modular addition: AI-uplink brain research experiment & dual Exofab / Sci Protolathe design

/datum/experiment/scanning/points/ai_uplink_brain
	name = "AI-Uplink Neural Interface Analysis"
	description = "Scan a salvaged AI-uplink brain to reverse-engineer its neural mainframe interface for advanced AI applications."
	required_points = 1
	required_atoms = list(
		/obj/item/organ/brain/cybernetic/ai = 1,
	)

/datum/design/ai_uplink_brain
	name = "AI-Uplink Brain"
	desc = "A specialized cybernetic neural interface allowing a mainframe AI to remotely pilot a fully synthetic humanoid shell."
	id = "ai_uplink_brain"
	build_type = PROTOLATHE | MECHFAB
	construction_time = 10 SECONDS
	materials = list(
		/datum/material/iron = SHEET_MATERIAL_AMOUNT * 2,
		/datum/material/glass = SHEET_MATERIAL_AMOUNT * 2,
		/datum/material/gold = SHEET_MATERIAL_AMOUNT,
		/datum/material/silver = SHEET_MATERIAL_AMOUNT,
		/datum/material/diamond = HALF_SHEET_MATERIAL_AMOUNT,
	)
	build_path = /obj/item/organ/brain/cybernetic/ai
	category = list(
		RND_CATEGORY_CYBERNETICS + RND_SUBCATEGORY_CYBERNETICS_IMPLANTS_UTILITY,
		RND_CATEGORY_MECHFAB_CYBORG + RND_SUBCATEGORY_MECHFAB_CYBORG_CONTROL_INTERFACES,
	)
	departmental_flags = DEPARTMENT_BITFLAG_SCIENCE | DEPARTMENT_BITFLAG_MEDICAL

/datum/techweb_node/ai/New()
	. = ..()
	if(!experiments_to_unlock)
		experiments_to_unlock = list()
	experiments_to_unlock |= /datum/experiment/scanning/points/ai_uplink_brain

/datum/techweb_node/ai_laws/New()
	. = ..()
	design_ids |= "ai_uplink_brain"
	if(!discount_experiments)
		discount_experiments = list()
	discount_experiments[/datum/experiment/scanning/points/ai_uplink_brain] = TECHWEB_TIER_3_POINTS
