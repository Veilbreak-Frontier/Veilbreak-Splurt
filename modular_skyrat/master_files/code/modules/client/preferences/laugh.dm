/datum/preference/choiced/laugh
	category = PREFERENCE_CATEGORY_NON_CONTEXTUAL
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "character_laugh"

/datum/preference/choiced/laugh/init_possible_values()
	return assoc_to_keys(GLOB.laugh_types)

/datum/preference/choiced/laugh/apply_to_human(mob/living/carbon/human/target, value)
	var/laugh_id = GLOB.laugh_types[value]
	if(laugh_id)
		var/datum/laugh_type/laugh_type = new laugh_id
		target.selected_laugh = laugh_type

/datum/preference_middleware/laugh
	COOLDOWN_DECLARE(laugh_test_cooldown)

	action_delegations = list(
		"play_laugh" = PROC_REF(play_laugh),
	)

/datum/preference_middleware/laugh/proc/play_laugh(list/params, mob/user)
	if(!COOLDOWN_FINISHED(src, laugh_test_cooldown))
		return TRUE
	var/laugh_name = preferences.read_preference(/datum/preference/choiced/laugh)
	var/laugh_type_path = GLOB.laugh_types[laugh_name]
	if(!laugh_type_path)
		return TRUE
	var/datum/laugh_type/laugh_datum = new laugh_type_path()
	var/gender = preferences.read_preference(/datum/preference/choiced/gender)
	var/chosen_sound
	if(gender == MALE || !LAZYLEN(laugh_datum.female_laughsounds))
		if(LAZYLEN(laugh_datum.male_laughsounds))
			chosen_sound = pick(laugh_datum.male_laughsounds)
	else if(LAZYLEN(laugh_datum.female_laughsounds))
		chosen_sound = pick(laugh_datum.female_laughsounds)
	qdel(laugh_datum)
	if(chosen_sound)
		COOLDOWN_START(src, laugh_test_cooldown, 0.5 SECONDS)
		user.playsound_local(null, chosen_sound, 50, vary = TRUE, pressure_affected = FALSE)
	return TRUE
