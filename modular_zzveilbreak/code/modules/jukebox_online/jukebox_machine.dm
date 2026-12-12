// Defines the /obj/machinery/jukebox/online physical machine, context prompts, wrenching, power state, and UI hooks.
/obj/machinery/jukebox/online
	name = "online jukebox"
	desc = "A network-linked music player capable of streaming tracks from the station audio library."
	icon_state = "jukebox"
	base_icon_state = "jukebox"
	var/datum/online_jukebox/online_component

/obj/machinery/jukebox/online/Initialize(mapload)
	. = ..()
	online_component = new(src)

/obj/machinery/jukebox/online/Destroy()
	QDEL_NULL(online_component)
	return ..()

/obj/machinery/jukebox/online/examine(mob/user)
	. = ..()
	if(online_component?.playing_online)
		. += span_notice("Now playing (Online): [online_component.online_track_name]")

/obj/machinery/jukebox/online/update_icon_state()
	. = ..()
	if(online_component?.playing_online)
		icon_state = "[base_icon_state]-active"

/obj/machinery/jukebox/online/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	if(held_item?.tool_behaviour == TOOL_WRENCH)
		context[SCREENTIP_CONTEXT_LMB] = anchored ? "Unsecure" : "Secure"
		return CONTEXTUAL_SCREENTIP_SET
	context[SCREENTIP_CONTEXT_LMB] = "Open Interface"
	context[SCREENTIP_CONTEXT_RMB] = "Stop Playback"
	return CONTEXTUAL_SCREENTIP_SET

/obj/machinery/jukebox/online/attack_hand_secondary(mob/user, list/modifiers)
	if(!allowed(user))
		balloon_alert(user, "access denied!")
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	if(online_component?.playing_online)
		online_component.stop_music()
		balloon_alert(user, "playback stopped")
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	return ..()

/obj/machinery/jukebox/online/wrench_act(mob/living/user, obj/item/tool)
	if(online_component?.playing_online || !isnull(music_player?.active_song_sound))
		balloon_alert(user, "stop music first!")
		return ITEM_INTERACT_BLOCKING
	if(default_unfasten_wrench(user, tool) == SUCCESSFUL_UNFASTEN)
		return ITEM_INTERACT_SUCCESS
	return ITEM_INTERACT_BLOCKING

/obj/machinery/jukebox/online/on_set_is_operational(old_value)
	. = ..()
	if(!is_operational)
		online_component?.stop_music()

/obj/machinery/jukebox/online/power_change()
	. = ..()
	if(machine_stat & NOPOWER)
		online_component?.stop_music()
		stop_music()

/obj/machinery/jukebox/online/ui_status(mob/user, datum/ui_state/state)
	if(isobserver(user))
		return GLOB.default_state.can_use_topic(src, user)
	if(!anchored)
		balloon_alert(user, "must be anchored!")
		return UI_CLOSE
	if(!allowed(user))
		balloon_alert(user, "access denied!")
		user.playsound_local(src, 'sound/machines/compiler/compiler-failure.ogg', 20, TRUE)
		return UI_CLOSE
	return GLOB.physical_state.can_use_topic(src, user)

/obj/machinery/jukebox/online/ui_state(mob/user)
	return isobserver(user) ? GLOB.default_state : GLOB.physical_state

/obj/machinery/jukebox/online/ui_interact(mob/user, datum/tgui/ui)
	return online_component?.ui?.ui_interact(user, ui)

/obj/machinery/jukebox/online/ui_data(mob/user)
	return online_component?.ui?.ui_data(user) || list()

/obj/machinery/jukebox/online/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	return online_component?.ui?.ui_act(action, params, ui, state) || FALSE
