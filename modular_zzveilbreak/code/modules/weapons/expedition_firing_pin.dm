// Expedition alert-level firing pin: works freely off-station, or on-station during Yellow (Violet/Orange/Amber) alert or higher.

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
	var/turf/check_turf = get_turf(user) || get_turf(src)
	if(!check_turf)
		return FALSE
	if(!is_station_level(check_turf.z))
		return TRUE
	if(SSsecurity_level.get_current_level_as_number() >= desired_minimium_alert)
		return TRUE
	return FALSE
