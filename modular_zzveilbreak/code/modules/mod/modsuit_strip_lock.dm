// Prevents wearers from deploying, retracting, or toggling a MODsuit while someone is actively stripping it.

/obj/item/mod/control
	/// Number of active strip/unequip attempts currently targeting this MODsuit or its deployed parts.
	var/active_strip_attempts = 0

/obj/item/mod/control/clean_up()
	active_strip_attempts = 0
	return ..()

/obj/item/mod/control/proc/is_being_stripped()
	return active_strip_attempts > 0

/proc/resolve_mod_control_for_item(obj/item/item, mob/wearer_mob)
	if(istype(item, /obj/item/mod/control))
		return item
	if(!is_mod_part_or_control(item) || !ismob(wearer_mob))
		return null
	var/obj/item/mod/control/back_control = wearer_mob.get_item_by_slot(ITEM_SLOT_BACK)
	if(istype(back_control) && (item in back_control.get_parts()))
		return back_control
	for(var/obj/item/mod/control/control in wearer_mob.contents)
		if(item in control.get_parts())
			return control
	return null

/start_unequip_mob(obj/item/item, mob/source, mob/user, strip_delay, hidden = FALSE)
	var/obj/item/mod/control/control = resolve_mod_control_for_item(item, source)
	if(control)
		control.active_strip_attempts++
	. = ..()
	if(control && !QDELETED(control))
		control.active_strip_attempts = max(0, control.active_strip_attempts - 1)

/obj/item/mod/control/attempt_strip_deploy(atom/owner, mob/user, message)
	active_strip_attempts++
	. = ..()
	if(!QDELETED(src))
		active_strip_attempts = max(0, active_strip_attempts - 1)

/obj/item/mod/control/attempt_strip_activate(atom/owner, mob/user)
	active_strip_attempts++
	. = ..()
	if(!QDELETED(src))
		active_strip_attempts = max(0, active_strip_attempts - 1)

/obj/item/mod/control/choose_deploy(mob/user)
	if(is_being_stripped())
		if(user)
			balloon_alert(user, "suit being removed!")
			playsound(src, 'sound/machines/scanner/scanbuzz.ogg', 25, TRUE, SILENCED_SOUND_EXTRARANGE)
		return
	return ..()

/obj/item/mod/control/quick_deploy(mob/user)
	if(is_being_stripped())
		if(user)
			balloon_alert(user, "suit being removed!")
			playsound(src, 'sound/machines/scanner/scanbuzz.ogg', 25, TRUE, SILENCED_SOUND_EXTRARANGE)
		return FALSE
	return ..()

/obj/item/mod/control/deploy(mob/user, obj/item/part, instant = FALSE)
	if(is_being_stripped())
		if(user)
			balloon_alert(user, "suit being removed!")
			playsound(src, 'sound/machines/scanner/scanbuzz.ogg', 25, TRUE, SILENCED_SOUND_EXTRARANGE)
		return FALSE
	return ..()

/obj/item/mod/control/retract(mob/user, obj/item/part, instant = FALSE)
	if(is_being_stripped())
		if(user)
			balloon_alert(user, "suit being removed!")
			playsound(src, 'sound/machines/scanner/scanbuzz.ogg', 25, TRUE, SILENCED_SOUND_EXTRARANGE)
		return FALSE
	return ..()

/obj/item/mod/control/toggle_activate(mob/user, force_deactivate = FALSE)
	if(is_being_stripped() && !force_deactivate)
		if(user)
			balloon_alert(user, "suit being removed!")
			playsound(src, 'sound/machines/scanner/scanbuzz.ogg', 25, TRUE, SILENCED_SOUND_EXTRARANGE)
		return FALSE
	return ..()
