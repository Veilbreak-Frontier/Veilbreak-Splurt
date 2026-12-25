/datum/preference/toggle/erp/allow_size_alteration
	savefile_key = "allow_size_alteration"
	default_value = FALSE

/datum/preference/toggle/erp/allow_size_alteration/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return TRUE
