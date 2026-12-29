// Adds Silicon Art Reference and Silicon Art Reference (NSFW) URL preferences to the Silicon tab.

/datum/preferences
	var/art_ref_silicon = ""
	var/art_ref_silicon_nsfw = ""

/datum/preference/text/headshot/art_ref/silicon
	category = PREFERENCE_CATEGORY_SILICON_PREFS
	savefile_key = "art_ref_silicon"

/datum/preference/text/headshot/art_ref/silicon/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return FALSE

/datum/preference/text/headshot/art_ref/silicon/apply_headshot(value)
	if(stored_link[usr.ckey] != value)
		log_game("[usr] has set their Silicon art reference image to '[value]'.")
	stored_link[usr?.ckey] = value
	usr?.client?.prefs.art_ref_silicon = value

/datum/preference/text/headshot/art_ref/silicon/nsfw
	category = PREFERENCE_CATEGORY_SILICON_PREFS
	savefile_key = "art_ref_silicon_nsfw"

/datum/preference/text/headshot/art_ref/silicon/nsfw/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return FALSE

/datum/preference/text/headshot/art_ref/silicon/nsfw/apply_headshot(value)
	if(stored_link[usr.ckey] != value)
		log_game("[usr] has set their NSFW Silicon art reference image to '[value]'.")
	stored_link[usr?.ckey] = value
	usr?.client?.prefs.art_ref_silicon_nsfw = value

// Hide legacy dead Silicon Headshot fields from the Silicon preferences tab.
/datum/preference/text/headshot/silicon
	category = PREFERENCE_CATEGORY_NON_CONTEXTUAL

/datum/preference/text/headshot/silicon/nsfw
	category = PREFERENCE_CATEGORY_NON_CONTEXTUAL
