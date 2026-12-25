/mob/living/carbon/proc/has_functional_tail()
	if(iscyborg(src))
		return TRUE

	if(get_organ_slot(ORGAN_SLOT_EXTERNAL_TAIL) || get_organ_slot(ORGAN_SLOT_TAIL) || get_organ_slot(ORGAN_SLOT_EXTERNAL_TAUR))
		return TRUE

	if(get_organ_by_type(/obj/item/organ/tail))
		return TRUE

	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		if(H.get_taur_mode())
			return TRUE
		var/static/list/tail_feature_keys = list(
			FEATURE_TAIL_GENERIC,
			FEATURE_TAIL_CAT,
			FEATURE_TAIL_LIZARD,
			FEATURE_TAIL_FISH,
			FEATURE_TAIL_MONKEY,
			FEATURE_TAIL_XENO,
			"tail",
		)
		for(var/key in tail_feature_keys)
			var/list/entry = H.dna?.mutant_bodyparts?[key] || H.dna?.species?.mutant_bodyparts?[key]
			if(islist(entry) && entry[MUTANT_INDEX_NAME] && entry[MUTANT_INDEX_NAME] != SPRITE_ACCESSORY_NONE && entry[MUTANT_INDEX_NAME] != "None")
				return TRUE
			else if(istext(entry) && entry != SPRITE_ACCESSORY_NONE && entry != "None")
				return TRUE

	return FALSE
