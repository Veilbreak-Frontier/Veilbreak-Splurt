/// BeeStation prismatic extract behavior: turf-only painting (overrides modular_zubbers clothing painting)
/obj/item/slimecross/prismatic/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(!isturf(interacting_with) || isspaceturf(interacting_with))
		return NONE
	user.do_attack_animation(interacting_with)
	interacting_with.add_atom_colour(paintcolor, WASHABLE_COLOUR_PRIORITY)
	playsound(interacting_with, 'sound/effects/slosh.ogg', 20, TRUE)
	return ITEM_INTERACT_SUCCESS

/obj/item/slimecross/prismatic/grey
	effect_desc = "When used it removes paint from painted turfs."

/obj/item/slimecross/prismatic/grey/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(!isturf(interacting_with) || isspaceturf(interacting_with))
		return NONE
	if(interacting_with.color != initial(interacting_with.color))
		user.do_attack_animation(interacting_with)
		interacting_with.remove_atom_colour(WASHABLE_COLOUR_PRIORITY)
		playsound(interacting_with, 'sound/effects/slosh.ogg', 20, TRUE)
		return ITEM_INTERACT_SUCCESS
	return ..()
