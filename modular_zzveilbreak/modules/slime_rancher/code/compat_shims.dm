// Compatibility shims for porting Monkes-Paw#7 Slime Rancher onto Veilbreak-Splurt's TG base

#ifndef ismonkeybasic
#define ismonkeybasic(M) (ismonkey(M))
#endif

#ifndef IS_DEAD_OR_INCAP
#define IS_DEAD_OR_INCAP(M) ((M).stat == DEAD || (M).incapacitated)
#endif

#ifndef GAME_PLANE_UPPER
#define GAME_PLANE_UPPER ABOVE_GAME_PLANE
#endif

#ifndef TRAIT_TRASH_ITEM
#define TRAIT_TRASH_ITEM "trash_item"
#endif

#ifndef TRAIT_CAREFUL_STEPS
#define TRAIT_CAREFUL_STEPS "careful_steps"
#endif

#ifndef TRAIT_LIGHTWEIGHT
#define TRAIT_LIGHTWEIGHT "lightweight"
#endif

#ifndef ISTATE_SECONDARY
#define ISTATE_SECONDARY (1<<0)
#endif

#ifndef ISTATE_HARM
#define ISTATE_HARM (1<<1)
#endif

// Keep legacy Veilbreak flags on base datums so other modular files stay compatible
/datum/slime_type
	/// If TRUE, this slime colour can only be obtained via special mutation conditions
	var/special_only = FALSE
	/// Alias matching TG core files that read initial(slime_type.colour)
	var/colour
	/// Alias matching TG core files that read slime_type.mutations
	var/list/mutations

/obj/item/slime_extract
	/// TRUE if harvested from a gold-transformed slime for 2x cargo export price
	var/gold_transformed = FALSE

// Legacy TG AI mood/behaviour setters expected by core xenobiology & crossbreed files
/mob/living/basic/slime/proc/set_default_behaviour()
	ai_controller?.set_blackboard_key(BB_SLIME_RABID, FALSE)
	ai_controller?.set_blackboard_key(BB_SLIME_HUNGER_DISABLED, FALSE)
	set_mood(SLIME_MOOD_NONE)

/mob/living/basic/slime/proc/set_pacified_behaviour()
	ai_controller?.set_blackboard_key(BB_SLIME_RABID, FALSE)
	ai_controller?.set_blackboard_key(BB_SLIME_HUNGER_DISABLED, TRUE)
	set_mood(SLIME_MOOD_SMILE)

/mob/living/basic/slime/proc/set_enraged_behaviour()
	ai_controller?.set_blackboard_key(BB_SLIME_HUNGER_DISABLED, FALSE)
	ai_controller?.set_blackboard_key(BB_SLIME_RABID, TRUE)
	set_mood(SLIME_MOOD_ANGRY)

/mob/living/basic/slime/proc/handle_slime_upkeep()
	return

// AI control shims bridging Monkestation's older AI helpers to TG's Behavior Tree AI
/mob/living/proc/pause_ai(source)
	ADD_TRAIT(src, TRAIT_AI_PAUSED, source)
	ai_controller?.cancel_current_plan()

/mob/living/proc/unpause_ai(source)
	REMOVE_TRAIT(src, TRAIT_AI_PAUSED, source)

/mob/living/proc/reset_stuck_ai()
	ai_controller?.cancel_current_plan()

/datum/ai_controller/proc/CancelActions()
	cancel_current_plan()

/datum/ai_controller/proc/ignore_target(atom/target, duration = 0)
	return

/datum/ai_controller/proc/forget(atom/target)
	return

// Safe helper replacing Monkestation's are_zs_connected()
/proc/are_zs_connected(atom/a, atom/b)
	var/turf/ta = get_turf(a)
	var/turf/tb = get_turf(b)
	return ta && tb && ta.z == tb.z

// Safe helper replacing Monkestation's /datum/ai_movement/basic_avoidance/adaptive
/datum/ai_movement/basic_avoidance/adaptive

// Safe placeholder for Monkestation's /datum/pet_command/point_targeting/attack/slime
/datum/pet_command/point_targeting/attack/slime

// Safe fallback for warped_room window helper
/obj/effect/warped_rune/proc/open_window(turf/source_turf)
	return null
