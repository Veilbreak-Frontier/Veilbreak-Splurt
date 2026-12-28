/// Oxygen-independent bonfire spawned by orangespace warped runes
/obj/structure/bonfire/bluespace
	name = "bluespace bonfire"
	desc = "A self-sustaining bluespace bonfire that burns even in vacuum."

/obj/structure/bonfire/bluespace/check_oxygen()
	return TRUE

/obj/effect/warped_rune/orangespace/do_effect(mob/user)
	var/obj/structure/bonfire/bluespace/fire = new(rune_turf)
	fire.start_burning()
	return ..()

/// Bluespace warped rune: open the shared pocket storage UI for the user (BeeStation #14918)
/obj/effect/warped_rune/bluespace/do_effect(mob/user)
	if(!GLOB.blue_storage)
		GLOB.blue_storage = new(null)
	GLOB.blue_storage.forceMove(loc)
	GLOB.blue_storage.atom_storage?.show_contents(user)
	playsound(rune_turf, dir_sound, 20, TRUE)
	return ..()

/// Blackspace warped rune: prevent infinite re-enchanting and apply a random starborne enchantment
/obj/effect/warped_rune/blackspace/attack_hand(mob/living/user, list/modifiers)
	to_chat(user, span_brass("[src] demands a weapon to enhance."))

/obj/effect/warped_rune/blackspace/attackby(obj/item/attacking_item, mob/living/user, list/modifiers, list/attack_modifiers)
	if(!isliving(user))
		return ..()
	if(HAS_TRAIT(attacking_item, TRAIT_WARPED_ENHANCED))
		to_chat(user, span_brass("[attacking_item] has already been enhanced!"))
		return
	to_chat(user, span_brass("You begin placing [attacking_item] onto [src]."))
	if(do_after(user, 6 SECONDS, target = attacking_item))
		if(HAS_TRAIT(attacking_item, TRAIT_WARPED_ENHANCED))
			to_chat(user, span_brass("[attacking_item] has already been enhanced!"))
			return
		if(isitem(attacking_item) && !isclothing(attacking_item) && attacking_item.force)
			upgrade_weapon(attacking_item, user)
			do_effect(user)
			return
		to_chat(user, span_brass("You cannot upgrade [attacking_item]."))

/obj/effect/warped_rune/blackspace/upgrade_weapon(obj/item/I, mob/living/user)
	ADD_TRAIT(I, TRAIT_WARPED_ENHANCED, WARPED_RUNE_TRAIT)
	I.add_atom_colour(rgb(243, 227, 183), ADMIN_COLOUR_PRIORITY)
	var/static/list/possible_components = subtypesof(/datum/component/enchantment)
	I.AddComponent(pick(possible_components))
	to_chat(user, span_notice("[I] glows with a brilliant starborne light!"))
