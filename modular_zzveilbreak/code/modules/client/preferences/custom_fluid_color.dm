// Adds Character Visuals preferences for enabling and selecting a custom fluid color,
// mirroring custom_blood_color and storing the hex color on dna.features["custom_fluid_color"].

/datum/preference/toggle/custom_fluid_color
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "custom_fluid_color"
	default_value = FALSE

/datum/preference/toggle/custom_fluid_color/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	if(!value)
		LAZYREMOVE(target.dna?.features, "custom_fluid_color")
	return TRUE

/datum/preference/color/fluid_color
	priority = PREFERENCE_PRIORITY_SPECIES
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "fluid_color"

/datum/preference/color/fluid_color/apply_to_human(mob/living/carbon/human/target, value)
	if(target.dna)
		LAZYSET(target.dna.features, "custom_fluid_color", value)
	return TRUE

/datum/preference/color/fluid_color/is_accessible(datum/preferences/preferences)
	if(!..(preferences))
		return FALSE
	return preferences.read_preference(/datum/preference/toggle/custom_fluid_color)

/datum/preference/color/fluid_color/create_default_value()
	return "#ffffff"
