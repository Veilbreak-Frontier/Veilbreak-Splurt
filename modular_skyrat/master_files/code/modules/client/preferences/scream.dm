/datum/preference/choiced/scream
	category = PREFERENCE_CATEGORY_NON_CONTEXTUAL
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "character_scream"

/datum/preference/choiced/scream/init_possible_values()
	return assoc_to_keys(GLOB.scream_types)

/datum/preference/choiced/scream/apply_to_human(mob/living/carbon/human/target, value)
	var/scream_id = GLOB.scream_types[value]
	if(scream_id)
		var/datum/scream_type/scream_type = new scream_id
		target.selected_scream = scream_type

/datum/preference_middleware/scream
	COOLDOWN_DECLARE(scream_test_cooldown)

	action_delegations = list(
		"play_scream" = PROC_REF(play_scream),
	)

/datum/preference_middleware/scream/proc/play_scream(list/params, mob/user)
	if(!COOLDOWN_FINISHED(src, scream_test_cooldown))
		return TRUE
	var/scream_name = preferences.read_preference(/datum/preference/choiced/scream)
	var/scream_type_path = GLOB.scream_types[scream_name]
	if(!scream_type_path)
		return TRUE
	var/datum/scream_type/scream_datum = new scream_type_path()
	var/gender = preferences.read_preference(/datum/preference/choiced/gender)
	var/chosen_sound
	if(gender == FEMALE && LAZYLEN(scream_datum.female_screamsounds))
		chosen_sound = pick(scream_datum.female_screamsounds)
	else if(LAZYLEN(scream_datum.male_screamsounds))
		chosen_sound = pick(scream_datum.male_screamsounds)
	qdel(scream_datum)
	if(chosen_sound)
		COOLDOWN_START(src, scream_test_cooldown, 0.5 SECONDS)
		user.playsound_local(null, chosen_sound, 50, vary = TRUE, pressure_affected = FALSE)
	return TRUE
