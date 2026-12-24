// Veilbreak sorter override to evaluate item piles by their stored item.
/obj/machinery/power/manufacturing/sorter/launch_everything()
	delay_timerid = null
	if(!anchored)
		return
	var/turf/where_we_at = get_turf(src)
	for(var/atom/movable/mover as anything in where_we_at.contents)
		if(!can_be_launched(mover))
			continue
		var/atom/movable/checked = mover
		if(istype(mover, /obj/structure/item_pile))
			var/obj/structure/item_pile/pile = mover
			if(pile.contents.len)
				checked = pile.contents[pile.contents.len]
		var/matched = FALSE
		for(var/datum/sortrouter_filter/sorting as anything in sort_filters)
			if(sorting.meets_conditions(checked) == sorting.inverted)
				continue
			send_nomobs(mover, sorting.dir_target)
			matched = TRUE
			break
		if(matched)
			return
		send_nomobs(mover, dir_if_not_met)
