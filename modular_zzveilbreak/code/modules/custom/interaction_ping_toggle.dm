// Modular toggle for the subtle-emote glockenspiel ping triggered by Mob Interaction actions.
// Keeps normal typed subtle/subtler pings intact while letting players mute interaction-menu pings.

GLOBAL_VAR_INIT(in_interaction_emote, 0)

/datum/preference/toggle/interaction_subtle_sound
	category = PREFERENCE_CATEGORY_GAME_PREFERENCES
	savefile_key = "interaction_subtle_sound"
	savefile_identifier = PREFERENCE_PLAYER
	default_value = FALSE

/datum/interaction/act(mob/living/user, mob/living/target, obj/lewd_portal_relay/body_relay)
	GLOB.in_interaction_emote++
	. = ..()
	GLOB.in_interaction_emote--

/mob/playsound_local(turf/turf_source, soundin, vol, vary, frequency, falloff_exponent, channel, pressure_affected, sound/sound_to_use, max_distance, falloff_distance, distance_multiplier, use_reverb)
	if(GLOB.in_interaction_emote > 0 && soundin == 'sound/effects/achievement/glockenspiel_ping.ogg')
		if(!client?.prefs?.read_preference(/datum/preference/toggle/interaction_subtle_sound))
			return
	return ..()

/datum/component/interactable/Initialize(...)
	. = ..()
	if(.)
		return
	LAZYSET(preference_paths, "interaction_subtle_sound", /datum/preference/toggle/interaction_subtle_sound)

/datum/component/interactable/ui_data(mob/living/user)
	. = ..()
	.["interaction_subtle_sound"] = !!user.client?.prefs?.read_preference(/datum/preference/toggle/interaction_subtle_sound)
