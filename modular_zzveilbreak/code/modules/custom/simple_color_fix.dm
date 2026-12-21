// Ensures LOADOUT_FLAG_ALLOW_SIMPLE_COLOR items (such as the silk shawl) register their
// custom color in atom_colours[FIXED_COLOUR_PRIORITY] instead of raw `color`, so subsequent
// update_atom_colour() / wash() / recolor calls do not wipe `color = null` back to default.

/datum/loadout_item/on_equip_item(obj/item/equipped_item, list/item_details, mob/living/carbon/human/equipper, datum/outfit/outfit, visuals_only = FALSE)
	. = ..()
	if(isnull(equipped_item))
		return
	if((loadout_flags & LOADOUT_FLAG_ALLOW_SIMPLE_COLOR) && item_details?[INFO_COLOR])
		equipped_item.add_atom_colour(item_details[INFO_COLOR], FIXED_COLOUR_PRIORITY)
		. |= equipped_item.slot_flags
