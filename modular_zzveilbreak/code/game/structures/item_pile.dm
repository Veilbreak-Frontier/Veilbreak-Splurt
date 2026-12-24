// Veilbreak item pile structure for consolidating high-count identical items on turfs.
/obj/structure/item_pile
	name = "pile of items"
	desc = "A large pile of identical items."
	icon = 'icons/obj/mining.dmi'
	icon_state = "sheet-metal"
	density = FALSE
	anchored = FALSE
	layer = BELOW_OBJ_LAYER
	var/stored_type
	var/stored_name
	var/dissolving = FALSE
	var/var_id_shift_pad = FALSE

/obj/structure/item_pile/Initialize(mapload, obj/item/first_item)
	. = ..()
	if(!istype(first_item))
		return INITIALIZE_HINT_QDEL
	stored_type = first_item.type
	stored_name = first_item.name
	icon = first_item.icon
	icon_state = first_item.icon_state
	color = first_item.color
	add_item(first_item)
	register_context()

/obj/structure/item_pile/add_context(atom/source, list/context, obj/item/held_item, mob/living/user)
	if(!held_item)
		context[SCREENTIP_CONTEXT_LMB] = "Take 1"
		return CONTEXTUAL_SCREENTIP_SET
	if(held_item.type == stored_type && held_item.name == stored_name && can_be_piled(held_item))
		context[SCREENTIP_CONTEXT_LMB] = "Add to pile"
		return CONTEXTUAL_SCREENTIP_SET
	if(held_item.atom_storage)
		context[SCREENTIP_CONTEXT_LMB] = "Scoop into [held_item.name]"
		context[SCREENTIP_CONTEXT_RMB] = "Empty matching into pile"
		return CONTEXTUAL_SCREENTIP_SET
	return NONE

/obj/structure/item_pile/Destroy(force)
	dissolving = TRUE
	if(!force)
		var/dropped = 0
		for(var/obj/item/I in contents)
			if(dropped >= ITEM_PILE_THRESHOLD - 1)
				break
			I.forceMove(drop_location())
			dropped++
	for(var/obj/item/I in contents)
		qdel(I)
	return ..()

/obj/structure/item_pile/Exited(atom/movable/gone, direction)
	. = ..()
	if(!dissolving && !QDELETED(src))
		check_dissolve()

/obj/structure/item_pile/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change = TRUE)
	. = ..()
	if(!isturf(loc) || QDELETED(src))
		return
	for(var/obj/structure/item_pile/other in loc.contents)
		if(other == src || QDELETED(other))
			continue
		if(other.stored_type == stored_type && other.stored_name == stored_name)
			while(contents.len && other.contents.len < ITEM_PILE_MAX)
				other.add_item(contents[contents.len])
			if(!contents.len)
				qdel(src)
				return
			check_dissolve()
			break

/obj/structure/item_pile/can_be_pulled(user, force)
	return FALSE

/obj/structure/item_pile/expose_reagents(list/reagents, datum/reagents/source, methods = TOUCH, show_message = TRUE)
	. = ..()
	if(!ispath(stored_type, /obj/item/food/monkeycube) || QDELETED(src))
		return
	if(!(locate(/datum/reagent/water) in reagents))
		return
	var/turf/T = drop_location()
	var/cap = CONFIG_GET(number/monkeycap)
	var/allowed = max(0, cap - LAZYLEN(SSmobs.cubemonkeys))
	var/spawned = 0
	for(var/i = contents.len to 1 step -1)
		if(spawned >= allowed)
			break
		var/obj/item/food/monkeycube/cube = contents[i]
		cube.forceMove(T)
		cube.Expand()
		spawned++
	if(contents.len)
		visible_message(span_warning("The remaining [contents.len] [stored_name]\s dissolve into useless mush!"))
	dissolving = TRUE
	for(var/obj/item/I in contents)
		qdel(I)
	qdel(src)

/obj/structure/item_pile/examine(mob/user)
	. = ..()
	. += span_notice("It contains <b>[contents.len]</b> [stored_name]\s.")
	. += span_info("Left-click with an empty hand to take one, left-click with a storage bag to scoop, or right-click with a bag to empty matching items into the pile.")

/obj/structure/item_pile/proc/update_appearance_from_contents()
	var/count = contents.len
	name = "pile of [stored_name]\s ([count])"
	var/matrix/M = matrix()
	var/scale_boost = min(1 + (count / 200), 1.35)
	M.Scale(scale_boost, scale_boost)
	transform = M

/obj/structure/item_pile/proc/add_item(obj/item/I)
	if(contents.len >= ITEM_PILE_MAX)
		return FALSE
	I.forceMove(src)
	update_appearance_from_contents()
	return TRUE

/obj/structure/item_pile/proc/take_one(mob/user)
	if(!contents.len)
		qdel(src)
		return
	var/obj/item/I = contents[contents.len]
	I.forceMove(drop_location())
	if(user)
		user.put_in_hands(I)
	check_dissolve()

/obj/structure/item_pile/proc/check_dissolve()
	if(dissolving)
		return
	if(contents.len < ITEM_PILE_THRESHOLD)
		dissolving = TRUE
		for(var/obj/item/I in contents)
			I.forceMove(drop_location())
		qdel(src)
	else
		update_appearance_from_contents()

/obj/structure/item_pile/attack_hand(mob/user, list/modifiers)
	. = ..()
	if(.)
		return
	take_one(user)
	to_chat(user, span_notice("You take [stored_name] from the pile."))

/obj/structure/item_pile/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/stack/package_wrap))
		balloon_alert(user, "can't wrap!")
		return ITEM_INTERACT_BLOCKING

	if(tool.type == stored_type && tool.name == stored_name && can_be_piled(tool))
		if(contents.len >= ITEM_PILE_MAX)
			to_chat(user, span_warning("The pile is too massive to add any more!"))
			return ITEM_INTERACT_BLOCKING
		if(user.transferItemToLoc(tool, src))
			update_appearance_from_contents()
			to_chat(user, span_notice("You add [tool] to the pile."))
		return ITEM_INTERACT_SUCCESS

	if(tool.atom_storage)
		var/limit = (tool.atom_storage.allow_quick_gather && tool.atom_storage.collection_mode == COLLECT_ONE) ? 1 : contents.len
		var/collected = 0
		for(var/i = contents.len to 1 step -1)
			if(collected >= limit)
				break
			var/obj/item/I = contents[i]
			if(!tool.atom_storage.attempt_insert(I, user, override = TRUE, messages = FALSE))
				break
			collected++
		if(collected > 0)
			to_chat(user, span_notice("You scoop [collected] [stored_name]\s into [tool]."))
			check_dissolve()
			return ITEM_INTERACT_SUCCESS
		to_chat(user, span_warning("[tool] cannot hold any more [stored_name]\s!"))
		return ITEM_INTERACT_BLOCKING

	return NONE

/obj/structure/item_pile/item_interaction_secondary(mob/living/user, obj/item/tool, list/modifiers)
	if(!tool.atom_storage)
		return NONE

	var/deposited = 0
	for(var/obj/item/I in tool.contents)
		if(contents.len >= ITEM_PILE_MAX)
			break
		if(I.type == stored_type && I.name == stored_name && can_be_piled(I))
			if(tool.atom_storage.attempt_remove(I, src, silent = TRUE))
				deposited++
	if(deposited > 0)
		update_appearance_from_contents()
		to_chat(user, span_notice("You empty [deposited] [stored_name]\s from [tool] into the pile."))
		return ITEM_INTERACT_SUCCESS

	to_chat(user, span_warning("[tool] has no matching [stored_name]\s to add (or the pile is full)!"))
	return ITEM_INTERACT_BLOCKING

/proc/can_be_piled(obj/item/I)
	if(!istype(I) || QDELETED(I))
		return FALSE
	if(I.anchored || I.pulledby || (I.item_flags & ABSTRACT))
		return FALSE
	if(istype(I, /obj/item/stack))
		return FALSE
	if(I.contents.len > 0)
		return FALSE
	if(istype(I, /obj/item/reagent_containers) && !istype(I, /obj/item/food) && !istype(I, /obj/item/reagent_containers/applicator))
		return FALSE
	if(istype(I, /obj/item/slime_extract))
		var/obj/item/slime_extract/S = I
		if(S.extract_uses != 1 || S.qdel_timer || (S.reagents && S.reagents.total_volume > 0))
			return FALSE
	if(istype(I, /obj/item/food/monkeycube))
		var/obj/item/food/monkeycube/M = I
		if(M.expanding)
			return FALSE
	if(istype(I, /obj/item/grenade))
		var/obj/item/grenade/G = I
		if(G.active)
			return FALSE
	if(istype(I, /obj/item/cigarette))
		var/obj/item/cigarette/C = I
		if(C.lit)
			return FALSE
	return TRUE

/proc/try_consolidate_pile(turf/T, obj/item/trigger_item)
	if(!isturf(T) || !can_be_piled(trigger_item) || trigger_item.loc != T)
		return

	for(var/obj/structure/item_pile/existing_pile in T.contents)
		if(existing_pile.stored_type == trigger_item.type && existing_pile.stored_name == trigger_item.name)
			if(existing_pile.add_item(trigger_item))
				return

	if(T.contents.len < ITEM_PILE_THRESHOLD)
		return

	var/list/matching_items = list()
	for(var/obj/item/I in T.contents)
		if(I.type == trigger_item.type && I.name == trigger_item.name && can_be_piled(I))
			matching_items += I

	if(matching_items.len >= ITEM_PILE_THRESHOLD)
		var/obj/structure/item_pile/new_pile = new(T, matching_items[1])
		for(var/i = 2 to matching_items.len)
			new_pile.add_item(matching_items[i])
