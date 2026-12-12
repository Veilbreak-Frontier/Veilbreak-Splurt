// Resets Veilbreak custom character data (tattoos, powers, augments, and markings) when loading a character slot.
// Adds render_slot_appearance() to snapshot any character slot's mutable_appearance in a chosen outfit mode without modifying default_slot.
/datum/preferences/load_character(slot, mob/living/carbon/human/explicit_target_mob)
	value_cache = list()
	all_quirks = list()
	job_preferences = list()
	randomise = list()
	custom_emote_panel = list()
	all_powers = list()
	augments = list()
	augment_limb_styles = list()
	mutant_bodyparts = list()
	body_markings = list()
	mismatched_customization = FALSE
	allow_advanced_colors = FALSE
	alt_job_titles = list()
	general_record = ""
	security_record = ""
	medical_record = ""
	background_info = ""
	exploitable_info = ""
	languages = list()
	food_preferences = list()

	if(islist(features))
		features["custom_tattoos"] = list()
		features["custom_tattoos_loaded"] = null
	features = list()

	if(islist(H_custom_tattoos_loaded))
		for(var/datum/custom_tattoo/T in H_custom_tattoos_loaded)
			qdel(T)
	H_custom_tattoos_loaded = list()

	return ..()

/datum/preferences/proc/render_slot_appearance(slot, chosen_preview_mode = PREVIEW_PREF_JOB)
	var/original_slot = sanitize_integer(default_slot, 1, max_save_slots, 1)
	slot = sanitize_integer(slot, 1, max_save_slots, original_slot)
	var/needs_restore = (slot != original_slot)

	if(needs_restore && !load_character(slot))
		load_character(original_slot)
		savefile?.set_entry("default_slot", original_slot)
		return null

	var/list/prior_tattoos = islist(H_custom_tattoos_loaded) ? H_custom_tattoos_loaded.Copy() : list()
	var/datum/job/top_job = get_highest_priority_job()
	var/effective_mode = chosen_preview_mode
	if(effective_mode == PREVIEW_PREF_JOB && (!top_job || istype(top_job, /datum/job/ai) || istype(top_job, /datum/job/cyborg)))
		effective_mode = PREVIEW_PREF_LOADOUT

	var/mob/living/carbon/human/dummy/holo_dummy = new()
	holo_dummy.dna.mutant_bodyparts = list()
	apply_prefs_to(holo_dummy, TRUE, visuals_only = TRUE)

	switch(effective_mode)
		if(PREVIEW_PREF_JOB)
			holo_dummy.underwear_visibility = NONE
			if(top_job)
				holo_dummy.job = top_job.title
				holo_dummy.equip_outfit_and_loadout(top_job.outfit, src, TRUE)
		if(PREVIEW_PREF_LOADOUT)
			holo_dummy.underwear_visibility = NONE
			var/datum/outfit/blank_outfit = new()
			holo_dummy.equip_outfit_and_loadout(blank_outfit, src, TRUE)
		if(PREVIEW_PREF_UNDERWEAR)
			holo_dummy.underwear_visibility = NONE
		if(PREVIEW_PREF_NAKED)
			holo_dummy.underwear_visibility = UNDERWEAR_HIDE_UNDIES | UNDERWEAR_HIDE_SHIRT | UNDERWEAR_HIDE_SOCKS | UNDERWEAR_HIDE_BRA
			for(var/organ_key in list(ORGAN_SLOT_VAGINA, ORGAN_SLOT_PENIS, ORGAN_SLOT_BREASTS, ORGAN_SLOT_ANUS))
				var/obj/item/organ/genital/gent = holo_dummy.get_organ_slot(organ_key)
				if(gent)
					gent.aroused = AROUSAL_NONE
					gent.update_sprite_suffix()

	if(SSquirks?.initialized && parent)
		holo_dummy.cleanse_quirk_datums()
		for(var/quirk_name in all_quirks)
			var/datum/quirk/quirk_type = SSquirks.quirks[quirk_name]
			if(!quirk_type || !(initial(quirk_type.quirk_flags) & QUIRK_CHANGES_APPEARANCE))
				continue
			holo_dummy.add_quirk(quirk_type, parent)

	holo_dummy.update_underwear_on_bodytype_change()
	holo_dummy.update_body()
	holo_dummy.update_appearance(ALL)

	var/mutable_appearance/result = new(holo_dummy.appearance)
	qdel(holo_dummy)

	if(needs_restore)
		load_character(original_slot)
		savefile?.set_entry("default_slot", original_slot)
	else if(islist(H_custom_tattoos_loaded))
		for(var/datum/custom_tattoo/T in H_custom_tattoos_loaded - prior_tattoos)
			H_custom_tattoos_loaded -= T
			qdel(T)

	return result
