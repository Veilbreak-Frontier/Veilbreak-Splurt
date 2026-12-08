/// BeeStation reproductive extract behavior: low item layer, bio/xeno bag support, and 1-cube-per-click feeding
/obj/item/slimecross/reproductive
	layer = LOW_ITEM_LAYER

/obj/item/slimecross/reproductive/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	var/datum/storage/extract_inventory/slime_storage = atom_storage
	if(!istype(slime_storage))
		return NONE

	if((last_produce + cooldown) > world.time)
		to_chat(user, span_warning("[src] is still digesting!"))
		return ITEM_INTERACT_BLOCKING

	if(length(contents) >= feedAmount)
		to_chat(user, span_warning("[src] appears to be full but is not digesting! Maybe poking it stimulated it to digest."))
		slime_storage?.processCubes(user)
		return ITEM_INTERACT_BLOCKING

	if(istype(tool, /obj/item/storage/bag/bio) || istype(tool, /obj/item/storage/bag/xeno))
		var/list/inserted = list()
		tool.atom_storage.remove_type(/obj/item/food/monkeycube, src, 1, TRUE, FALSE, user, inserted)
		if(!inserted.len)
			to_chat(user, span_warning("There are no monkey cubes in [tool]!"))
			return ITEM_INTERACT_BLOCKING
		to_chat(user, span_notice("You feed a monkey cube to [src], and it pulses gently."))
		playsound(src, 'sound/items/eatfood.ogg', 20, TRUE)
		slime_storage?.processCubes(user)
		return ITEM_INTERACT_SUCCESS

	if(!istype(tool, /obj/item/food/monkeycube))
		return NONE

	if(!atom_storage?.attempt_insert(tool, user, override = TRUE, force = STORAGE_FULLY_LOCKED))
		to_chat(user, span_notice("The [src] rejects [tool]!"))
		return ITEM_INTERACT_BLOCKING

	to_chat(user, span_notice("You feed [tool] to [src], and it pulses gently."))
	slime_storage?.processCubes(user)
	playsound(src, 'sound/items/eatfood.ogg', 20, TRUE)
	return ITEM_INTERACT_SUCCESS
