// Resets Veilbreak custom character data (tattoos, powers, augments, and markings) when loading a character slot.
// Adds render_slot_appearance() to render any character slot's appearance in a chosen outfit mode without modifying default_slot.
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
	slot = sanitize_integer(slot, 1, max_save_slots, default_slot)
	var/original_slot = default_slot
	var/needs_restore = (slot != original_slot)

	if(needs_restore && !load_character(slot))
		load_character(original_slot)
		savefile.set_entry("default_slot", original_slot)
		return null

	var/original_preview_pref = preview_pref
	var/datum/job/top_job = get_highest_priority_job()

	if(chosen_preview_mode == PREVIEW_PREF_JOB && (!top_job || istype(top_job, /datum/job/ai) || istype(top_job, /datum/job/cyborg)))
		preview_pref = PREVIEW_PREF_LOADOUT
	else
		preview_pref = chosen_preview_mode

	var/mob/living/carbon/human/dummy/holo_dummy = new()
	var/mutable_appearance/dummy_appearance = render_new_preview_appearance(holo_dummy)
	qdel(holo_dummy)

	preview_pref = original_preview_pref

	if(needs_restore)
		load_character(original_slot)
		savefile.set_entry("default_slot", original_slot)

	if(!istype(dummy_appearance) || dummy_appearance.icon == 'icons/mob/silicon/ai.dmi' || dummy_appearance.icon == 'icons/mob/silicon/robots.dmi')
		return null

	return dummy_appearance
