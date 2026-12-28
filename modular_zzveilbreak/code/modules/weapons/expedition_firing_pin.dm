// Tamper-proof firing pin that functions freely off-station, or on-station at Yellow/Violet alert or higher.

/obj/item/firing_pin/alert_level/expedition
	name = "expedition alert-level firing pin"
	desc = "A tamper-proof dual-mode authentication firing pin. Allows operation freely off-station, or on-station during Yellow (Violet/Amber) alert or higher. Cannot be removed or emagged."
	icon_state = "firing_pin_explorer"
	desired_minimium_alert = SEC_LEVEL_VIOLET
	fail_message = "off-station clearance or yellow alert required!"
	pin_removable = FALSE
	force_replace = FALSE
	pin_hot_swappable = FALSE

/obj/item/firing_pin/alert_level/expedition/emag_act(mob/user, obj/item/card/emag/emag_card)
	balloon_alert(user, "tamper-proof authentication lock!")
	return FALSE

/obj/item/firing_pin/alert_level/expedition/pin_auth(mob/living/user)
	var/turf/user_turf = get_turf(user)
	if(user_turf && !is_station_level(user_turf.z))
		return TRUE
	if(SSsecurity_level.current_security_level.number_level >= desired_minimium_alert)
		return TRUE
	return FALSE
