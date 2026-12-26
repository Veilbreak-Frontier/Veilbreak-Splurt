/*
 * Fixes cycling airlocks bolting open to space when shuttles depart or power flickers:
 * - Passes `forced` instead of invalid `force_crush` to `/obj/machinery/door/proc/close()` in `secure_close()`.
 * - Waits on active door animations and prevents opening opposite airlock doors simultaneously unless shuttledocked.
 * - Deduplicates multi-tile shuttle dock/undock calls, seals external doors before reopening internals on power restore,
 *   and routes `door_buttons/airlock_controller` actions through `cycle_pump` when linked.
 */

/obj/machinery/door/airlock/secure_open()
	if(cycle_pump?.cycling_set_up && !cycle_pump.can_safely_open_airlock(src))
		return FALSE

	var/wait_ticks = 0
	while(operating && wait_ticks < 20)
		stoplag(0.1 SECONDS)
		wait_ticks++

	if(cycle_pump?.cycling_set_up && !cycle_pump.can_safely_open_airlock(src))
		return FALSE

	locked = FALSE
	update_appearance()

	stoplag(0.2 SECONDS)
	if(!density)
		locked = TRUE
		update_appearance()
		return TRUE

	if(!open(FORCING_DOOR_CHECKS))
		return FALSE

	if(!density)
		locked = TRUE
		update_appearance()
		return TRUE
	return FALSE

/obj/machinery/door/airlock/secure_close(force_crush = FALSE)
	var/wait_ticks = 0
	while(operating && wait_ticks < 20)
		stoplag(0.1 SECONDS)
		wait_ticks++

	locked = FALSE
	update_appearance()

	if(density)
		locked = TRUE
		update_appearance()
		return TRUE

	var/close_mode = force_crush ? FORCING_DOOR_CHECKS : DEFAULT_DOOR_CHECKS
	if(!close(forced = close_mode))
		if(!force_crush || !close(forced = FORCING_DOOR_CHECKS))
			update_appearance()
			return FALSE

	if(density)
		locked = TRUE
		stoplag(0.2 SECONDS)
		update_appearance()
		return TRUE
	return FALSE

/obj/machinery/atmospherics/components/unary/airlock_pump/proc/can_safely_open_airlock(obj/machinery/door/airlock/target)
	if(!cycling_set_up)
		return TRUE
	if(target in internal_airlocks)
		for(var/obj/machinery/door/airlock/ext_lock as anything in external_airlocks)
			if(!ext_lock.density && (!ext_lock.shuttledocked || isnull(docked_side_pressure)))
				return FALSE
		return TRUE
	if(target in external_airlocks)
		for(var/obj/machinery/door/airlock/int_lock as anything in internal_airlocks)
			if(!int_lock.density && (!target.shuttledocked || isnull(docked_side_pressure)))
				return FALSE
		return TRUE
	return TRUE

/obj/machinery/atmospherics/components/unary/airlock_pump/on_dock_request(requester_pressure = 0)
	if(!isnull(docked_side_pressure))
		if(requester_pressure > docked_side_pressure)
			docked_side_pressure = requester_pressure
		return

	var/verified_pressure = requester_pressure
	for(var/obj/machinery/door/airlock/ext_lock as anything in external_airlocks)
		var/turf/outside_turf = get_step(ext_lock, REVERSE_DIR(dir))
		if(outside_turf && !is_space_or_openspace(outside_turf))
			var/outside_pressure = max(0, outside_turf.return_air().return_pressure())
			verified_pressure = max(verified_pressure, outside_pressure)
		var/turf/collar_turf = outside_turf ? get_step(outside_turf, REVERSE_DIR(dir)) : null
		if(collar_turf && !is_space_or_openspace(collar_turf))
			var/collar_pressure = max(0, collar_turf.return_air().return_pressure())
			verified_pressure = max(verified_pressure, collar_pressure)

	return ..(verified_pressure)

/obj/machinery/atmospherics/components/unary/airlock_pump/safe_dock(unbolt_only = FALSE)
	if(isnull(docked_side_pressure))
		return FALSE

	var/any_docked = FALSE
	for(var/obj/machinery/door/airlock/ext_lock as anything in external_airlocks)
		if(ext_lock.shuttledocked)
			any_docked = TRUE
			break
	if(!any_docked)
		docked_side_pressure = null
		return FALSE

	return ..()

/obj/machinery/atmospherics/components/unary/airlock_pump/undock()
	var/was_docked = !isnull(docked_side_pressure)
	docked_side_pressure = null

	for(var/obj/machinery/door/airlock/airlock as anything in (external_airlocks + internal_airlocks))
		airlock.shuttledocked = FALSE

	if(!was_docked && cycling_set_up)
		for(var/obj/machinery/door/airlock/airlock as anything in external_airlocks)
			if(!airlock.density)
				INVOKE_ASYNC(airlock, TYPE_PROC_REF(/obj/machinery/door/airlock, secure_close), TRUE)
		return

	if(on)
		set_on(FALSE)
		if(emergency_stop_timer)
			deltimer(emergency_stop_timer)
			emergency_stop_timer = null

	if(!powered())
		return

	for(var/obj/machinery/door/airlock/airlock as anything in external_airlocks)
		INVOKE_ASYNC(airlock, TYPE_PROC_REF(/obj/machinery/door/airlock, secure_close), TRUE)

	say("Docking connection terminated.")
	airlocks_animating = TRUE
	stoplag(1.2 SECONDS)
	airlocks_animating = FALSE

	var/external_sealed = TRUE
	for(var/obj/machinery/door/airlock/airlock as anything in external_airlocks)
		if(!airlock.density)
			external_sealed = FALSE
			INVOKE_ASYNC(airlock, TYPE_PROC_REF(/obj/machinery/door/airlock, secure_close), TRUE)

	if(!external_sealed)
		for(var/obj/machinery/door/airlock/airlock as anything in internal_airlocks)
			INVOKE_ASYNC(airlock, TYPE_PROC_REF(/obj/machinery/door/airlock, secure_close), TRUE)

	update_appearance(UPDATE_ICON)

/obj/machinery/atmospherics/components/unary/airlock_pump/on_set_is_operational(was_operational)
	if(was_operational && !is_operational)
		return ..()

	if(!was_operational && is_operational)
		for(var/obj/machinery/door/airlock/airlock as anything in external_airlocks)
			INVOKE_ASYNC(airlock, TYPE_PROC_REF(/obj/machinery/door/airlock, secure_close), TRUE)

		stoplag(1.2 SECONDS)

		var/external_sealed = TRUE
		for(var/obj/machinery/door/airlock/airlock as anything in external_airlocks)
			if(!airlock.density)
				external_sealed = FALSE
				break

		if(external_sealed && open_airlock_on_cycle)
			for(var/obj/machinery/door/airlock/airlock as anything in internal_airlocks)
				INVOKE_ASYNC(airlock, TYPE_PROC_REF(/obj/machinery/door/airlock, secure_open))
		else
			for(var/obj/machinery/door/airlock/airlock as anything in internal_airlocks)
				INVOKE_ASYNC(airlock, TYPE_PROC_REF(/obj/machinery/door/airlock, secure_close), TRUE)

		audible_message(span_notice("[src] whirrs as [p_they()] regain[p_s()] power, re-engaging airlock bolts."))

/obj/machinery/door_buttons/airlock_controller/only_open(obj/machinery/door/airlock/target_door)
	if(target_door?.cycle_pump)
		target_door.cycle_pump.airlock_act(target_door)
		return
	return ..()

/obj/machinery/door_buttons/airlock_controller/cycle_close(obj/machinery/door/airlock/target_door)
	if(target_door?.cycle_pump)
		target_door.cycle_pump.airlock_act(target_door)
		return
	return ..()
