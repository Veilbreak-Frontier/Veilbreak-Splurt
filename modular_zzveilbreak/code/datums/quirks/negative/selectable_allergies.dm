/datum/quirk_constant_data/allergic
	associated_typepath = /datum/quirk/item_quirk/allergic
	customization_options = list(
		/datum/preference/choiced/medical_allergy/slot_1,
		/datum/preference/choiced/medical_allergy/slot_2,
		/datum/preference/choiced/medical_allergy/slot_3,
		/datum/preference/choiced/medical_allergy/slot_4,
		/datum/preference/choiced/medical_allergy/slot_5,
		/datum/preference/choiced/medical_allergy/slot_6,
	)

/datum/quirk/item_quirk/allergic/add(client/client_source)
	var/list/chem_pool = valid_subtypesof(/datum/reagent/medicine) - GLOB.allergy_reagent_blacklist
	var/list/chosen_types = list()
	var/random_needed = 0

	var/list/pref_slots = list(
		/datum/preference/choiced/medical_allergy/slot_1,
		/datum/preference/choiced/medical_allergy/slot_2,
		/datum/preference/choiced/medical_allergy/slot_3,
		/datum/preference/choiced/medical_allergy/slot_4,
		/datum/preference/choiced/medical_allergy/slot_5,
		/datum/preference/choiced/medical_allergy/slot_6,
	)

	for(var/pref_type in pref_slots)
		var/choice = client_source?.prefs?.read_preference(pref_type) || "Random"
		if(choice == "Random")
			random_needed++
			continue
		var/datum/reagent/medicine/picked_type = GLOB.possible_medical_allergies[choice]
		if(picked_type && !(picked_type in chosen_types))
			chosen_types += picked_type
			chem_pool -= picked_type
		else
			random_needed++

	for(var/i in 1 to random_needed)
		if(!length(chem_pool))
			break
		chosen_types += pick_n_take(chem_pool)

	var/list/allergy_chem_names = list()
	for(var/datum/reagent/medicine/chem_type as anything in chosen_types)
		allergies += chem_type
		allergy_chem_names += initial(chem_type.name)

	allergy_string = allergy_chem_names.Join(", ")
	name = "Extreme [allergy_string] Allergies"
	medical_record_text = "Patient's immune system responds violently to [allergy_string]"
	RegisterSignal(quirk_holder, COMSIG_MOB_REAGENT_TICK, PROC_REF(block_metab))
	quirk_holder?.update_dnr_hud()

/datum/quirk_constant_data/food_allergy
	associated_typepath = /datum/quirk/item_quirk/food_allergic
	customization_options = list(
		/datum/preference/choiced/food_allergy,
		/datum/preference/choiced/food_allergy_extra/slot_2,
		/datum/preference/choiced/food_allergy_extra/slot_3,
	)

/datum/quirk/item_quirk/food_allergic/add(client/client_source)
	if(target_foodtypes != NONE)
		return

	var/list/food_pool = assoc_to_values(GLOB.possible_food_allergies)
	var/random_needed = 0

	var/primary_choice = client_source?.prefs?.read_preference(/datum/preference/choiced/food_allergy) || "Random"
	if(primary_choice == "Random")
		random_needed++
	else
		var/flag = GLOB.possible_food_allergies[primary_choice]
		if(flag)
			target_foodtypes |= flag
			food_pool -= flag
		else
			random_needed++

	for(var/extra_pref in list(/datum/preference/choiced/food_allergy_extra/slot_2, /datum/preference/choiced/food_allergy_extra/slot_3))
		var/extra_choice = client_source?.prefs?.read_preference(extra_pref) || "None"
		if(extra_choice == "None")
			continue
		if(extra_choice == "Random")
			random_needed++
			continue
		var/extra_flag = GLOB.possible_food_allergies[extra_choice]
		if(extra_flag && !(target_foodtypes & extra_flag))
			target_foodtypes |= extra_flag
			food_pool -= extra_flag
		else if(extra_flag)
			random_needed++

	for(var/i in 1 to random_needed)
		if(!length(food_pool))
			break
		target_foodtypes |= pick_n_take(food_pool)

	if(target_foodtypes == NONE)
		target_foodtypes = pick(assoc_to_values(GLOB.possible_food_allergies))
