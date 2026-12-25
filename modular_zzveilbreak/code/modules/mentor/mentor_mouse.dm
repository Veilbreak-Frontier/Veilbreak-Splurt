#define MENTOR_MOUSE_COLOR "#ff9ed2"

GAME_VERB_PROC_DESC(/client, cmd_mentor_mouse, "Become Mentor Mouse", "Spawn as a pink mentor mouse where you are observing, so you can guide players in person.", "Mentor")
	if(!is_mentor())
		return
	var/mob/dead/observer/ghost = mob
	if(!isobserver(ghost))
		to_chat(src, span_warning("You must be observing to become a mentor mouse."))
		return
	if(tgui_alert(src, "Become a mentor mouse at your current location? You can return to observing at any time with the \"Stop Being Mentor Mouse\" verb.", "Mentor Mouse", list("Yes", "No")) != "Yes")
		return
	if(QDELETED(ghost) || mob != ghost)
		return
	var/turf/spawn_turf = get_turf(ghost)
	if(!spawn_turf)
		to_chat(src, span_warning("You can't spawn a mentor mouse here."))
		return
	if(ghost.orbiting)
		ghost.stop_orbit()
	var/mob/living/basic/mouse/mentor/mentor_mouse = new(spawn_turf)
	mentor_mouse.stored_ghost = ghost
	var/ghost_key = ghost.key
	SStgui.on_transfer(ghost, mentor_mouse)
	mentor_mouse.PossessByPlayer(ghost_key)
	ghost.moveToNullspace()
	mentor_mouse.client?.init_verbs()
	to_chat(mentor_mouse, span_notice("You are now a mentor mouse! Players can see, hear, pick up and kill you. Use \"Stop Being Mentor Mouse\" to return to observing."))
	log_mentor("[key_name(mentor_mouse)] became a mentor mouse at [AREACOORD(spawn_turf)].")
	message_admins("[key_name_admin(mentor_mouse)] became a mentor mouse at [ADMIN_VERBOSEJMP(spawn_turf)].")

/mob/living/basic/mouse/mentor
	name = "mentor mouse"
	desc = "A small pink mouse with a knowing look. It seems eager to help."
	body_color = "white"
	icon_state = "mouse_white"
	icon_living = "mouse_white"
	icon_dead = "mouse_white_dead"
	held_state = "mouse_white"
	gold_core_spawnable = NO_SPAWN
	contributes_to_ratcap = FALSE
	ai_controller = null
	initial_language_holder = /datum/language_holder/universal
	/// The original observer of the mentor, restored when they leave or die.
	var/mob/dead/observer/stored_ghost

/mob/living/basic/mouse/mentor/Initialize(mapload, tame = FALSE, new_body_color)
	. = ..(mapload, FALSE, "white")
	add_atom_colour(MENTOR_MOUSE_COLOR, FIXED_COLOUR_PRIORITY)

/mob/living/basic/mouse/mentor/Destroy()
	if(key && !IS_FAKE_KEY(key))
		ghostize(FALSE)
	if(stored_ghost && !stored_ghost.key)
		QDEL_NULL(stored_ghost)
	stored_ghost = null
	return ..()

/mob/living/basic/mouse/mentor/examine(mob/user)
	. = ..()
	. += span_notice("This mouse is a mentor. Feel free to ask it for help!")

// Return the mentor to their original observer instead of creating a fresh one.
/mob/living/basic/mouse/mentor/ghostize(can_reenter_corpse = TRUE, forced = FALSE)
	if(!key || IS_FAKE_KEY(key))
		return ..()
	var/mob/dead/observer/ghost = stored_ghost
	stored_ghost = null
	if(QDELETED(ghost))
		return ..(FALSE, TRUE)
	var/turf/here = get_turf(src)
	if(here)
		ghost.abstract_move(here)
	SStgui.on_transfer(src, ghost)
	ghost.PossessByPlayer(key)
	ghost.client?.init_verbs()
	SEND_SIGNAL(src, COMSIG_MOB_GHOSTIZED)
	return ghost

/mob/living/basic/mouse/mentor/death(gibbed)
	. = ..()
	if(QDELETED(src) || !key)
		return
	log_mentor("[key_name(src)]'s mentor mouse died at [AREACOORD(src)].")
	var/mob/ghost = ghostize(FALSE)
	if(ghost)
		to_chat(ghost, span_warning("Your mentor mouse has died. You return to observing."))

GAME_VERB_DESC(/mob/living/basic/mouse/mentor, leave_mentor_mouse, "Stop Being Mentor Mouse", "Despawn your mentor mouse and return to observing.", "Mentor")
	log_mentor("[key_name(src)] stopped being a mentor mouse at [AREACOORD(src)].")
	ghostize(FALSE)
	qdel(src)

// No taming components, no regal rat minion conversion. Always friendly.
/mob/living/basic/mouse/mentor/make_tameable()
	add_faction(FACTION_NEUTRAL)

/mob/living/basic/mouse/mentor/try_consume_cheese(obj/item/food/cheese/cheese)
	visible_message(
		span_notice("[src] nibbles [cheese]."),
		span_notice("You nibble [cheese][health < maxHealth ? ", restoring your health" : ""]."),
	)
	heal_overall_damage(maxHealth, maxHealth)
	qdel(cheese)

/mob/living/basic/mouse/mentor/try_bite_cable(obj/structure/cable/cable)
	to_chat(src, span_notice("You decide chewing on [cable] would set a bad example."))

/mob/living/basic/mouse/mentor/create_a_new_rat()
	return

/mob/living/basic/mouse/mentor/evolve_into_regal_rat()
	return

#undef MENTOR_MOUSE_COLOR
