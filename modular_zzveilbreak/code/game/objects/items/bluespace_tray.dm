// Restores the Bluespace Serving Tray (30 slots) and unlocks it under Applied Bluespace Research.

/datum/storage/bag/tray/bluespace
	max_slots = 30
	max_total_storage = 60

/obj/item/storage/bag/tray/bluespace
	name = "bluespace tray"
	desc = "A tray created using bluespace technology to fit far more food and drinks on it."
	icon = 'modular_zzveilbreak/icons/obj/food/bluespace_tray.dmi'
	icon_state = "bluespace_tray"
	worn_icon_state = "tray"
	storage_type = /datum/storage/bag/tray/bluespace
	custom_materials = list(
		/datum/material/iron = SHEET_MATERIAL_AMOUNT,
		/datum/material/bluespace = (SHEET_MATERIAL_AMOUNT * 0.25),
	)

/datum/design/bluespace_tray
	name = "Bluespace Tray"
	desc = "A tray created using bluespace technology to fit far more food and drinks on it."
	build_type = PROTOLATHE
	materials = list(
		/datum/material/iron = SHEET_MATERIAL_AMOUNT,
		/datum/material/bluespace = (SHEET_MATERIAL_AMOUNT * 0.25),
	)
	build_path = /obj/item/storage/bag/tray/bluespace
	category = list(
		RND_CATEGORY_EQUIPMENT + RND_SUBCATEGORY_EQUIPMENT_KITCHEN,
	)
	departmental_flags = DEPARTMENT_BITFLAG_SERVICE

/datum/techweb_node/applied_bluespace/New()
	unlocked_designs += list(
		/datum/design/bluespace_tray,
	)
	return ..()
