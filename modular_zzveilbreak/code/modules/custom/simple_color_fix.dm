// Ensures LOADOUT_FLAG_ALLOW_SIMPLE_COLOR items (such as the silk shawl) register their
// custom color in atom_colours[FIXED_COLOUR_PRIORITY] without double-tinting raw `color`,
// and preserves atom_colours across taur worn-icon cropping for all items.

/datum/loadout_item/on_equip_item(obj/item/equipped_item, list/item_details, mob/living/carbon/human/equipper, datum/outfit/outfit, visuals_only = FALSE)
	. = ..()
	if(isnull(equipped_item))
		return
	if((loadout_flags & LOADOUT_FLAG_ALLOW_SIMPLE_COLOR) && item_details?[INFO_COLOR])
		equipped_item.color = null
		equipped_item.add_atom_colour(item_details[INFO_COLOR], FIXED_COLOUR_PRIORITY)
		. |= equipped_item.slot_flags

/obj/item/build_worn_icon(
	default_layer = 0,
	default_icon_file = null,
	isinhands = FALSE,
	female_uniform = NO_FEMALE_UNIFORM,
	override_state = null,
	override_file = null,
	bodyshape = NONE,
	mutant_styles = NONE,
)
	. = ..()
	if(!isinhands && length(atom_colours) && istype(., /mutable_appearance))
		var/mutable_appearance/worn = .
		if(!worn.color)
			. = color_atom_overlay(worn)
