// Prevents MODsuit deployment, retraction, activation, or module usage while:
// 1) Anyone is actively stripping, retracting, or deactivating the MODsuit (blocks both wearer and installed pAI).
// 2) The wearer is handcuffed or incapacitated (blocks wearer HUD actions, hotkeys, and TGUI).

/obj/item/mod/control
	/// Number of active strip/unequip/retract/deactivate attempts currently targeting this MODsuit.
	var/active_strip_attempts = 0
	/// Temporary bypass flag set strictly when Security's own strip do_after succeeds and calls quick_deploy/toggle_activate.
	var/stripper_authorized = FALSE

/obj/item/mod/control/clean_up()
	active_strip_attempts = 0
	stripper_authorized = FALSE
	return ..()

/obj/item/mod/control/proc/is_being_stripped()
	return active_strip_attempts > 0

/obj/item/mod/control/proc/can_control_suit(mob/user, force_override = FALSE)
	if(force_override || stripper_authorized)
		return TRUE
	if(is_being_stripped())
		if(user)
			balloon_alert(user, "suit being removed!")
			playsound(src, 'sound/machines/scanner/scanbuzz.ogg', 25, TRUE, SILENCED_SOUND_EXTRARANGE)
		return FALSE
	if(user && user == wearer && (HAS_TRAIT(wearer, TRAIT_HANDS_BLOCKED) || wearer.incapacitated))
		balloon_alert(user, "hands blocked!")
		playsound(src, 'sound/machines/scanner/scanbuzz.ogg', 25, TRUE, SILENCED_SOUND_EXTRARANGE)
		return FALSE
	return TRUE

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

/datum/strippable_item/mob_item_slot/start_unequip(atom/source, mob/user)
	var/obj/item/mod/control/control = resolve_mod_control_for_item(get_item(source), source)
	if(control)
		control.active_strip_attempts++
	. = ..()
	if(control && !QDELETED(control))
		control.active_strip_attempts = max(0, control.active_strip_attempts - 1)

/obj/item/mod/control/attempt_strip_deploy(atom/owner, mob/user, message)
	active_strip_attempts++
	if(!do_after(user, strip_delay, owner))
		if(!QDELETED(src))
			active_strip_attempts = max(0, active_strip_attempts - 1)
		return
	owner.visible_message(
		span_warning("[user] [message]s [owner]'s [src]."),
		span_userdanger("[user] [message]s your [src]!"),
		ignored_mobs = user,
	)
	stripper_authorized = TRUE
	quick_deploy(user)
	if(!QDELETED(src))
		stripper_authorized = FALSE
		active_strip_attempts = max(0, active_strip_attempts - 1)

/obj/item/mod/control/attempt_strip_activate(atom/owner, mob/user)
	active_strip_attempts++
	if(!do_after(user, strip_delay, owner))
		if(!QDELETED(src))
			active_strip_attempts = max(0, active_strip_attempts - 1)
		return
	owner.visible_message(
		span_warning("[user] presses [owner]'s [src]'s power button."),
		span_userdanger("[user] presses your [src]'s power button!"),
		ignored_mobs = user,
	)
	stripper_authorized = TRUE
	toggle_activate(user)
	if(!QDELETED(src))
		stripper_authorized = FALSE
		active_strip_attempts = max(0, active_strip_attempts - 1)

/obj/item/mod/control/choose_deploy(mob/user)
	if(!can_control_suit(user))
		return
	return ..()

/obj/item/mod/control/quick_deploy(mob/user)
	if(!can_control_suit(user))
		return FALSE
	return ..()

/obj/item/mod/control/deploy(mob/user, obj/item/part, instant = FALSE)
	if(!can_control_suit(user))
		return FALSE
	return ..()

/obj/item/mod/control/retract(mob/user, obj/item/part, instant = FALSE)
	if(!can_control_suit(user))
		return FALSE
	return ..()

/obj/item/mod/control/toggle_activate(mob/user, force_deactivate = FALSE)
	if(!can_control_suit(user, force_deactivate))
		return FALSE
	return ..()

/obj/item/mod/module/on_select(mob/activator)
	if(mod && !mod.can_control_suit(activator || usr))
		return
	return ..()

/obj/item/mod/module/activate(mob/activator)
	if(mod && !mod.can_control_suit(activator || usr))
		return FALSE
	return ..()

/obj/item/mod/control/quick_module(mob/user, anchor_override = null)
	if(!can_control_suit(user))
		return
	return ..()

/obj/item/mod/control/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(!can_control_suit(ui?.user))
		return TRUE
	return ..()
