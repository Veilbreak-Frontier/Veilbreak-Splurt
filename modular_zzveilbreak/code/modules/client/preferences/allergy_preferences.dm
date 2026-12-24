GLOBAL_LIST_INIT(possible_medical_allergies, init_possible_medical_allergies())

/proc/init_possible_medical_allergies()
	var/list/by_name = list()
	for(var/datum/reagent/medicine/med_type as anything in (valid_subtypesof(/datum/reagent/medicine) - GLOB.allergy_reagent_blacklist))
		var/med_name = initial(med_type.name)
		if(med_name && !(med_name in by_name))
			by_name[med_name] = med_type
	return sort_list(by_name)

/datum/preference/choiced/medical_allergy
	abstract_type = /datum/preference/choiced/medical_allergy
	category = PREFERENCE_CATEGORY_MANUALLY_RENDERED
	savefile_identifier = PREFERENCE_CHARACTER
	can_randomize = FALSE
	should_update_preview = FALSE

/datum/preference/choiced/medical_allergy/init_possible_values()
	return list("Random") + assoc_to_keys(GLOB.possible_medical_allergies)

/datum/preference/choiced/medical_allergy/create_default_value()
	return "Random"

/datum/preference/choiced/medical_allergy/is_accessible(datum/preferences/preferences)
	if(!..())
		return FALSE
	return /datum/quirk/item_quirk/allergic::name in preferences.all_quirks

/datum/preference/choiced/medical_allergy/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return

/datum/preference/choiced/medical_allergy/slot_1
	savefile_key = "medical_allergy_1"

/datum/preference/choiced/medical_allergy/slot_2
	savefile_key = "medical_allergy_2"

/datum/preference/choiced/medical_allergy/slot_3
	savefile_key = "medical_allergy_3"

/datum/preference/choiced/medical_allergy/slot_4
	savefile_key = "medical_allergy_4"

/datum/preference/choiced/medical_allergy/slot_5
	savefile_key = "medical_allergy_5"

/datum/preference/choiced/medical_allergy/slot_6
	savefile_key = "medical_allergy_6"

// Optional extra food allergy slots (Food Allergy 1 already exists in code/modules/client/preferences/food_allergy.dm)
/datum/preference/choiced/food_allergy_extra
	abstract_type = /datum/preference/choiced/food_allergy_extra
	category = PREFERENCE_CATEGORY_MANUALLY_RENDERED
	savefile_identifier = PREFERENCE_CHARACTER
	can_randomize = FALSE
	should_update_preview = FALSE

/datum/preference/choiced/food_allergy_extra/init_possible_values()
	return list("None", "Random") + assoc_to_keys(GLOB.possible_food_allergies)

/datum/preference/choiced/food_allergy_extra/create_default_value()
	return "None"

/datum/preference/choiced/food_allergy_extra/is_accessible(datum/preferences/preferences)
	if(!..())
		return FALSE
	return /datum/quirk/item_quirk/food_allergic::name in preferences.all_quirks

/datum/preference/choiced/food_allergy_extra/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return

/datum/preference/choiced/food_allergy_extra/slot_2
	savefile_key = "food_allergy_2"

/datum/preference/choiced/food_allergy_extra/slot_3
	savefile_key = "food_allergy_3"
