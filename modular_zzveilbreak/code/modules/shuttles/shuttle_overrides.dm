/*
 * Fixes shuttle lights appearing turned on while casting no actual light on roundstart, launch, or dock:
 * - Rebuilds `datum/light_source` on `/obj/machinery/light/LateInitialize()` so roundstart lights do not stall on
 *   `LIGHTING_CHECK_UPDATE` in `refresh_values()`.
 * - Clears orphaned `lighting_object`s left behind on vacated space turfs in `/turf/afterShuttleMove()`.
 * - Rebuilds shuttle static lighting overlays and `light_source`s at the end of `initiate_docking()` after
 *   `SSlighting.setup_static_lighting_if_needed()` creates destination turf lighting objects.
 */

/datum/map_template/shuttle/arrival
	mappath = "_maps/shuttle/arrival_frontier"

/obj/machinery/light/LateInitialize()
	. = ..()
	var/area/local_area = get_room_area()
	if(local_area && status == LIGHT_OK && !on)
		on = (local_area.lightswitch && local_area.power_light)
	if(on && status == LIGHT_OK)
		update(trigger = FALSE, play_sound = FALSE)
		QDEL_NULL(light)
		update_light()

/turf/afterShuttleMove(turf/oldT, rotation)
	. = ..()
	var/area/old_area = oldT?.loc
	if(oldT && (!old_area?.static_lighting || oldT.space_lit))
		oldT.lighting_clear_overlay()

/obj/docking_port/mobile/initiate_docking(obj/docking_port/stationary/new_dock, movement_direction, force = FALSE)
	. = ..()
	if(. != DOCKING_SUCCESS || !SSlighting?.initialized)
		return
	var/list/shuttle_turfs = return_turfs()
	SSlighting.setup_static_lighting_if_needed(shuttle_turfs)
	for(var/turf/shuttle_turf as anything in shuttle_turfs)
		for(var/obj/machinery/light/fixture in shuttle_turf)
			var/area/local_area = fixture.get_room_area()
			if(local_area && fixture.status == LIGHT_OK && !fixture.on)
				fixture.on = (local_area.lightswitch && local_area.power_light)
			fixture.update(trigger = FALSE, play_sound = FALSE)
			if(fixture.on && fixture.status == LIGHT_OK)
				QDEL_NULL(fixture.light)
				fixture.update_light()
		for(var/atom/movable/lit_atom as anything in shuttle_turf)
			if(lit_atom.light && !istype(lit_atom, /obj/machinery/light))
				lit_atom.light.force_update()
		shuttle_turf.reconsider_lights()
