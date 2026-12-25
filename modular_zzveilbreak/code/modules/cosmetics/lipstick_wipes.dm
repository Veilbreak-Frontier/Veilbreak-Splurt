// Allows serviettes, damp rags (wet wipes), and wet towels to wipe off lipstick when targeting the mouth.

/proc/try_wipe_lipstick_with_item(obj/item/wiper, atom/interacting_with, mob/living/user)
	if(!ishuman(interacting_with) || !istype(user))
		return FALSE
	if(user.combat_mode || user.zone_selected != BODY_ZONE_PRECISE_MOUTH)
		return FALSE

	var/mob/living/carbon/human/target = interacting_with
	if(!target.lip_style)
		return FALSE

	if(target == user)
		to_chat(user, span_notice("You wipe off your lipstick with [wiper]."))
		target.update_lips(null)
		return TRUE

	user.visible_message(
		span_warning("[user] begins to wipe [target]'s lipstick off with \the [wiper]."),
		span_notice("You begin to wipe off [target]'s lipstick..."),
	)
	if(!do_after(user, 1 SECONDS, target = target))
		return TRUE
	if(!target.lip_style)
		return TRUE

	user.visible_message(
		span_notice("[user] wipes [target]'s lipstick off with \the [wiper]."),
		span_notice("You wipe off [target]'s lipstick."),
	)
	target.update_lips(null)
	return TRUE

/obj/item/serviette/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(try_wipe_lipstick_with_item(src, interacting_with, user))
		var/mob/living/carbon/human/target = interacting_with
		if(istype(target) && !target.lip_style && !QDELETED(src))
			var/obj/item/serviette_used/used_cloth = new used_serviette
			remove_item_from_storage(user)
			qdel(src)
			user.put_in_hands(used_cloth)
		return ITEM_INTERACT_SUCCESS
	return ..()

/obj/item/rag/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(try_wipe_lipstick_with_item(src, interacting_with, user))
		return ITEM_INTERACT_SUCCESS
	return ..()

/obj/item/towel/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(wet && try_wipe_lipstick_with_item(src, interacting_with, user))
		return ITEM_INTERACT_SUCCESS
	return ..()

/mob/living/carbon/human/examine(mob/user)
	. = ..()
	if(!lip_style || is_mouth_covered())
		return
	var/obj/item/bodypart/head/head = get_bodypart(BODY_ZONE_HEAD)
	if(!head || !(head.head_flags & HEAD_LIPS))
		return
	var/shown_color = get_safe_ink_color(lip_color)
	. += span_notice("[p_they(TRUE)] [p_are()] wearing <font color='[shown_color]'><b>lipstick</b></font>.")
