// Veilbreak big manipulator overrides to pick single items from item piles.
/datum/manipulator_task/cargo/pickup/can_run(obj/machinery/big_manipulator/manipulator)
	. = ..()
	if(.)
		return TRUE
	if(!is_valid() || manipulator.held_object)
		return FALSE
	for(var/obj/structure/item_pile/pile in interaction_turf.contents)
		if(!pile.contents.len)
			continue
		var/obj/item/top_item = pile.contents[pile.contents.len]
		if(!check_filters_for_atom(top_item))
			continue
		if(pickup_eagerness == PICKUP_EAGER)
			return TRUE
		for(var/datum/manipulator_task/cargo/dropoff_base/dest in manipulator.tasks)
			if(dest.can_accept(top_item))
				return TRUE
	return FALSE

/datum/manipulator_task/cargo/pickup/find_pickup_candidate(obj/machinery/big_manipulator/manipulator)
	. = ..()
	if(.)
		return .
	var/list/pile_candidates = list()
	for(var/obj/structure/item_pile/pile in interaction_turf.contents)
		if(!pile.contents.len)
			continue
		var/obj/item/top_item = pile.contents[pile.contents.len]
		if(!check_filters_for_atom(top_item))
			continue
		if(pickup_eagerness == PICKUP_EAGER)
			pile_candidates += pile
			continue
		for(var/datum/manipulator_task/cargo/dropoff_base/dest in manipulator.tasks)
			if(dest.can_accept(top_item))
				pile_candidates += pile
				break
	if(!length(pile_candidates))
		return null
	var/obj/structure/item_pile/chosen_pile = manipulator.master_tasking.get_next_candidate(pile_candidates)
	if(!chosen_pile || !chosen_pile.contents.len)
		return null
	var/obj/item/extracted = chosen_pile.contents[chosen_pile.contents.len]
	extracted.forceMove(interaction_turf)
	return extracted

/datum/manipulator_task/cargo/dropoff_base/drop/can_accept(atom/movable/target)
	. = ..()
	if(!.)
		return FALSE
	switch(overflow_status)
		if(POINT_OVERFLOW_HELD)
			for(var/obj/structure/item_pile/pile in interaction_turf.contents)
				if(ispath(pile.stored_type, target?.type))
					return FALSE
		if(POINT_OVERFLOW_FORBIDDEN)
			if(locate(/obj/structure/item_pile) in interaction_turf.contents)
				return FALSE
	return TRUE
