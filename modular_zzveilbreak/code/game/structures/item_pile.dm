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
	if(ispath(stored_type, /obj/item/grown/log) && held_item.get_sharpness())
		context[SCREENTIP_CONTEXT_LMB] = "Chop 1"
		context[SCREENTIP_CONTEXT_RMB] = "Chop all"
		return CONTEXTUAL_SCREENTIP_SET
	if(held_item.tool_behaviour && contents.len)
		var/obj/item/sample = contents[contents.len]
		var/list/recipes = list()
		SEND_SIGNAL(sample, COMSIG_ATOM_TOOL_ACT(held_item.tool_behaviour), user, held_item, recipes)
		if(length(recipes))
			context[SCREENTIP_CONTEXT_LMB] = "Process 1"
			context[SCREENTIP_CONTEXT_RMB] = "Process all"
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

/obj/structure/item_pile/mouse_drop_dragged(atom/over_object, mob/user, src_location, over_location, params)
	if(!over_object || over_object == src || !Adjacent(user) || !over_object.Adjacent(user))
		return ..()

	if(isturf(over_object))
		forceMove(over_object)
		return

	if(istype(over_object, /obj/structure/table) || istype(over_object, /obj/structure/rack))
		forceMove(get_turf(over_object))
		return

	if(istype(over_object, /obj/machinery/disposal))
		var/obj/machinery/disposal/disposal = over_object
		var/count = contents.len
		forceMove(disposal)
		to_chat(user, span_notice("You load the pile of [count] [stored_name]\s into [disposal]."))
		return

	if(istype(over_object, /obj/machinery/reagentgrinder))
		return

	if(over_object.atom_storage)
		var/moved = 0
		for(var/i = contents.len to 1 step -1)
			var/obj/item/I = contents[i]
			if(!over_object.atom_storage.attempt_insert(I, user, override = FALSE, messages = FALSE))
				break
			moved++
		if(moved)
			to_chat(user, span_notice("You load [moved] [stored_name]\s into [over_object]."))
			check_dissolve()
		return

	if(isobj(over_object))
		var/obj/target_obj = over_object
		var/moved = 0
		for(var/i = contents.len to 1 step -1)
			var/obj/item/I = contents[i]
			var/res = target_obj.item_interaction(user, I)
			if(!(res & ITEM_INTERACT_SUCCESS))
				break
			moved++
		if(moved)
			to_chat(user, span_notice("You load [moved] [stored_name]\s into [target_obj]."))
			check_dissolve()
		return

	return ..()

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
	. += span_info("Left-click empty-handed to take one, use a bag/RPED to scoop, or use a knife/hatchet (left-click for 1, right-click for all).")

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

/obj/structure/item_pile/proc/chop_logs(mob/living/user, obj/item/tool, bulk = FALSE)
	if(!contents.len)
		return ITEM_INTERACT_BLOCKING
	var/turf/drop_turf = drop_location()
	if(!bulk)
		var/obj/item/grown/log/single_log = contents[contents.len]
		single_log.forceMove(drop_turf)
		single_log.item_interaction(user, tool)
		check_dissolve()
		return ITEM_INTERACT_SUCCESS

	var/delay = clamp(contents.len * 0.15 SECONDS, 0.4 SECONDS, 3 SECONDS)
	balloon_alert(user, "chopping [contents.len] logs...")
	if(!do_after(user, delay, target = src))
		return ITEM_INTERACT_BLOCKING
	if(!contents.len)
		return ITEM_INTERACT_BLOCKING

	var/total_logs = contents.len
	var/total_planks = 0
	var/plank_type
	var/plank_name
	for(var/i = contents.len to 1 step -1)
		var/obj/item/grown/log/log_item = contents[i]
		plank_type = log_item.plank_type
		plank_name = log_item.plank_name
		total_planks += log_item.plank_count
		qdel(log_item)

	if(plank_type && total_planks > 0)
		var/obj/item/stack/proto = new plank_type(drop_turf, 1)
		var/max_amt = proto.max_amount
		qdel(proto)
		while(total_planks > 0)
			var/spawn_amt = min(total_planks, max_amt)
			new plank_type(drop_turf, spawn_amt)
			total_planks -= spawn_amt
		user.balloon_alert(user, "chopped [total_logs] logs into [plank_name]")

	check_dissolve()
	return ITEM_INTERACT_SUCCESS

/obj/structure/item_pile/proc/process_pile(mob/living/user, obj/item/tool, bulk = FALSE)
	if(!contents.len || !tool.tool_behaviour)
		return NONE

	var/turf/drop_turf = drop_location()
	var/obj/item/sample = contents[contents.len]
	var/list/recipes = list()
	sample.forceMove(drop_turf)
	SEND_SIGNAL(sample, COMSIG_ATOM_TOOL_ACT(tool.tool_behaviour), user, tool, recipes)
	if(!length(recipes))
		if(sample.loc == drop_turf && !QDELETED(sample))
			sample.forceMove(src)
		return NONE

	if(!bulk)
		tool.melee_attack_chain(user, sample)
		check_dissolve()
		return ITEM_INTERACT_SUCCESS

	// Put sample back into pile before running the bulk progress bar
	sample.forceMove(src)
	var/list/recipe = recipes[1]
	var/result_type = recipe[TOOL_PROCESSING_RESULT]
	var/amount_created = recipe[TOOL_PROCESSING_AMOUNT] || 1
	var/sound_to_play = recipe[TOOL_PROCESSING_SOUND]
	if(!result_type)
		return NONE

	if(sound_to_play)
		playsound(drop_turf, sound_to_play, 50, TRUE)

	var/delay = clamp(contents.len * 0.2 SECONDS, 0.5 SECONDS, 4 SECONDS)
	balloon_alert(user, "processing [contents.len] [stored_name]\s...")
	if(!do_after(user, delay, target = src))
		return ITEM_INTERACT_BLOCKING
	if(!contents.len)
		return ITEM_INTERACT_BLOCKING

	var/processed = contents.len
	var/obj/item/last_spawned
	for(var/i = contents.len to 1 step -1)
		var/obj/item/item_to_process = contents[i]
		for(var/j in 1 to amount_created)
			last_spawned = new result_type(drop_turf)
		qdel(item_to_process)

	if(last_spawned && !QDELETED(last_spawned) && last_spawned.loc == drop_turf)
		try_consolidate_pile(drop_turf, last_spawned)

	user.balloon_alert(user, "processed [processed] [stored_name]\s")
	check_dissolve()
	return ITEM_INTERACT_SUCCESS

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

	if(ispath(stored_type, /obj/item/grown/log) && tool.get_sharpness())
		return chop_logs(user, tool, bulk = FALSE)

	if(tool.tool_behaviour)
		var/proc_res = process_pile(user, tool, bulk = FALSE)
		if(proc_res != NONE)
			return proc_res

	if(tool.atom_storage)
		var/limit = (tool.atom_storage.allow_quick_gather && tool.atom_storage.collection_mode == COLLECT_ONE) ? 1 : contents.len
		var/collected = 0
		for(var/i = contents.len to 1 step -1)
			if(collected >= limit)
				break
			var/obj/item/I = contents[i]
			if(!tool.atom_storage.attempt_insert(I, user, override = FALSE, messages = FALSE))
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
	if(ispath(stored_type, /obj/item/grown/log) && tool.get_sharpness())
		return chop_logs(user, tool, bulk = TRUE)

	if(tool.tool_behaviour)
		var/proc_res = process_pile(user, tool, bulk = TRUE)
		if(proc_res != NONE)
			return proc_res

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

// Hook storage quick-gather so clicking loose items on a turf with an RPED/bag also scoops matching piles on that turf
/datum/storage/collect_on_turf(obj/item/thing, mob/user)
	var/atom/holder = thing.loc
	if(isturf(holder))
		for(var/obj/structure/item_pile/pile in holder.contents)
			if(collection_mode == COLLECT_SAME && pile.stored_type != thing.type)
				continue
			for(var/i = pile.contents.len to 1 step -1)
				var/obj/item/I = pile.contents[i]
				if(!attempt_insert(I, user, override = FALSE, messages = FALSE))
					break
			pile.check_dissolve()
	return ..()

// Hook recycler so piles entering an active recycler unpack into its single-pass salvage loop
/obj/machinery/recycler/eat(atom/movable/morsel, sound = TRUE)
	if(istype(morsel, /obj/structure/item_pile))
		if(machine_stat & (BROKEN|NOPOWER) || safety_mode)
			return
		var/obj/structure/item_pile/pile = morsel
		pile.dissolving = TRUE
		var/turf/T = pile.loc
		var/list/unpacked = list()
		for(var/i = pile.contents.len to 1 step -1)
			var/obj/item/I = pile.contents[i]
			I.forceMove(T)
			unpacked += I
		qdel(pile)
		for(var/obj/item/I as anything in unpacked)
			if(!QDELETED(I))
				.(I, sound)
				sound = FALSE
		return
	return ..()

// Default FALSE so engineering assemblies, construction frames, kits, electronics, tools, and equipment never pile.
/obj/item
	var/can_pile = FALSE

// Botany, Forestry, Fishing & Food Commodities
/obj/item/food
	can_pile = TRUE

/obj/item/grown
	can_pile = TRUE

/obj/item/seeds
	can_pile = TRUE

/obj/item/honey_frame
	can_pile = TRUE

/obj/item/fish
	can_pile = TRUE

// Mining, Xenobiology & Research Commodities
/obj/item/boulder
	can_pile = TRUE

/obj/item/gibtonite
	can_pile = TRUE

/obj/item/slime_extract
	can_pile = TRUE

/obj/item/slime_cookie
	can_pile = TRUE

/obj/item/research_scrap
	can_pile = TRUE

/obj/item/research_notes
	can_pile = TRUE

/obj/item/raw_anomaly_core
	can_pile = TRUE

/obj/item/xenoarch
	can_pile = TRUE

// Spent Casings, Currency, Paperwork, Trash & Small Collectibles
/obj/item/ammo_casing
	can_pile = TRUE

/obj/item/coin
	can_pile = TRUE

/obj/item/holochip
	can_pile = TRUE

/obj/item/poker_chip
	can_pile = TRUE

/obj/item/rupee
	can_pile = TRUE

/obj/item/paper
	can_pile = TRUE

/obj/item/photo
	can_pile = TRUE

/obj/item/tcgcard
	can_pile = TRUE

/obj/item/coupon
	can_pile = TRUE

/obj/item/ticket_machine_ticket
	can_pile = TRUE

/obj/item/cigarette
	can_pile = TRUE

/obj/item/cigbutt
	can_pile = TRUE

/obj/item/match
	can_pile = TRUE

/obj/item/trash
	can_pile = TRUE

/obj/item/shard
	can_pile = TRUE

/obj/item/plate_shard
	can_pile = TRUE

/obj/item/shrapnel
	can_pile = TRUE

/obj/item/serviette
	can_pile = TRUE

/obj/item/serviette_used
	can_pile = TRUE

/obj/item/toy
	can_pile = TRUE

/obj/item/yarn_ball
	can_pile = TRUE

// Kitchen, Medical, Pest & Party Clutter
/obj/item/plate
	can_pile = TRUE

/obj/item/swab
	can_pile = TRUE

/obj/item/petri_dish
	can_pile = TRUE

/obj/item/feather
	can_pile = TRUE

/obj/item/spider_egg
	can_pile = TRUE

/obj/item/latexballoon
	can_pile = TRUE

/obj/item/reagent_containers
	can_pile = TRUE

/proc/can_be_piled(obj/item/I)
	if(!istype(I) || QDELETED(I) || !I.can_pile)
		return FALSE
	if(I.anchored || I.pulledby || (I.item_flags & ABSTRACT))
		return FALSE
	if(I.w_class >= WEIGHT_CLASS_BULKY && !istype(I, /obj/item/grown/log) && !istype(I, /obj/item/boulder))
		return FALSE
	if(istype(I, /obj/item/stack))
		return FALSE
	if(I.contents.len > 0 || I.atom_storage)
		return FALSE
	if(istype(I, /obj/item/reagent_containers) && !istype(I, /obj/item/food) && !istype(I, /obj/item/reagent_containers/applicator))
		if(I.reagents && I.reagents.total_volume > 0)
			return FALSE
	if(istype(I, /obj/item/slime_extract))
		var/obj/item/slime_extract/S = I
		if(S.extract_uses != 1 || S.qdel_timer || (S.reagents && S.reagents.total_volume > 0))
			return FALSE
	if(istype(I, /obj/item/food/monkeycube))
		var/obj/item/food/monkeycube/M = I
		if(M.expanding)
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
