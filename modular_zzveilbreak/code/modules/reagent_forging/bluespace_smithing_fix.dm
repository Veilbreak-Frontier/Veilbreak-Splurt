// Prevents smithed bluespace items from randomly teleporting the blacksmith or bench on placement/use.
// Returns ITEM_INTERACT_SUCCESS on reagent_crafting_bench and blocks self-teleport on forged items.
/obj/structure/reagent_crafting_bench/item_interaction(mob/living/user, obj/item/attacking_item, params)
	if(istype(attacking_item, /obj/item/forging/complete) && !user.combat_mode)
		var/obj/item/forging/complete/complete_item = attacking_item
		if(!isnull(complete_item.spawning_item))
			attempt_place(attacking_item, user)
			return ITEM_INTERACT_SUCCESS

	if(istype(attacking_item, /obj/item/stack/sheet))
		attempt_stack_storage(attacking_item, user)
		return ITEM_INTERACT_SUCCESS

	if(!isnull(forging_complete_container[attacking_item.type]))
		attempt_complete_item_storage(attacking_item, user)
		return ITEM_INTERACT_SUCCESS

	return ..()

/datum/material_property/teleporting/on_contact(datum/material/source, atom/object, atom/target, mob/living/user, def_zone, skin_contact)
	if(istype(object, /obj/item/forging) || istype(target, /obj/item/forging))
		return
	if(target == user && isitem(object))
		var/obj/item/held_item = object
		if(istype(held_item, /obj/item/melee/forged_reagent_weapon) || held_item.GetComponent(/datum/component/forge_smithable) || held_item.GetComponent(/datum/component/reagent_imbued))
			return
	return ..()
