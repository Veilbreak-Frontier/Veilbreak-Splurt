// Modular fallback for custom/modular tanks (such as nitrogen tanks) attached to a TTV
// whose icon_state does not exist in icons/obj/devices/assemblies.dmi.

/obj/item/transfer_valve/proc/get_tank_overlay_state(obj/item/tank/target_tank)
	if(!target_tank)
		return null
	if(icon_exists(icon, target_tank.icon_state))
		return target_tank.icon_state
	switch(target_tank.icon_state)
		if("nitrogen")
			return "oxygen"
		if("nitrogen_emergency", "nitrogen_emergency_ext")
			return "emergency"
	return "generic"

/obj/item/transfer_valve/update_overlays()
	. = ..()
	if(tank_one)
		var/tank_one_state = get_tank_overlay_state(tank_one)
		. -= "[tank_one.icon_state]"
		. += tank_one_state

	if(tank_two)
		var/tank_two_state = get_tank_overlay_state(tank_two)
		var/mutable_appearance/left_tank = mutable_appearance(icon, icon_state = tank_two_state)
		var/matrix/shift = matrix()
		shift.Translate(-13, 0)
		left_tank.transform = shift
		underlays = list(left_tank)
