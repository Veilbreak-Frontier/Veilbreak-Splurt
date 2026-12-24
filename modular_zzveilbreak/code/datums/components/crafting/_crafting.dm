// Veilbreak crafting overrides to expose item pile contents as crafting ingredients.
/datum/component/personal_crafting/get_environment(atom/a, list/blacklist = null, radius_range = 1)
	. = ..()
	for(var/obj/structure/item_pile/pile in .)
		for(var/obj/item/item in pile.contents)
			if((item.flags_1 & HOLOGRAM_1) || (item.item_flags & ABSTRACT) || (blacklist && (item.type in blacklist)))
				continue
			. += item

/datum/component/personal_crafting/machine/get_environment(atom/crafter, list/blacklist = null, radius_range = 1)
	. = ..()
	for(var/obj/structure/item_pile/pile in .)
		for(var/obj/item/item in pile.contents)
			if((item.flags_1 & HOLOGRAM_1) || (item.item_flags & ABSTRACT) || (blacklist && (item.type in blacklist)))
				continue
			. += item
