/datum/map_template/shuttle/arrival
	mappath = "_maps/shuttle/arrival_frontier"

/obj/machinery/light/afterShuttleMove(turf/oldT, list/movement_force, shuttle_dir, shuttle_preferred_direction, move_dir, rotation)
	. = ..()
	var/area/local_area = get_room_area()
	if(local_area && status == LIGHT_OK && !on)
		on = (local_area.lightswitch && local_area.power_light)
	update(trigger = FALSE, play_sound = FALSE)
	if(on && status == LIGHT_OK)
		update_light()
