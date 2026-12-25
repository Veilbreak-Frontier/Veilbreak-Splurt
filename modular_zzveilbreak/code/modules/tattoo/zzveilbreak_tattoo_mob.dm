// Mob helpers for storing applied tattoos and per-zone UI data.

/proc/cmp_custom_tattoo_layer_asc(datum/custom_tattoo/A, datum/custom_tattoo/B)
	if(!istype(A) || !istype(B))
		return 0
	return A.layer - B.layer

/mob/living/carbon/human
	var/list/custom_body_tattoos = list()
	var/tattoos_signal_registered = FALSE
	var/list/tattoo_ui_data = list()
	var/tattoo_character_slot = null

/mob/living/carbon/human/proc/add_custom_tattoo(datum/custom_tattoo/new_tattoo, skip_save = FALSE)
	if(!istype(new_tattoo) || QDELETED(new_tattoo))
		return FALSE

	var/actual_zone = istext(new_tattoo.body_part) ? string_to_zone(new_tattoo.body_part) : new_tattoo.body_part

	if(!is_custom_tattoo_bodypart_valid(actual_zone))
		return FALSE

	if(!custom_body_tattoos)
		custom_body_tattoos = list()

	var/list/current_tattoos = get_custom_tattoos(actual_zone)
	if(new_tattoo.is_temporary)
		var/temp_count = 0
		for(var/datum/custom_tattoo/existing_tattoo in current_tattoos)
			if(existing_tattoo.is_temporary)
				temp_count++
		if(temp_count >= 5)
			return FALSE
	else
		var/perm_count = 0
		for(var/datum/custom_tattoo/existing_tattoo in current_tattoos)
			if(existing_tattoo.is_temporary)
				continue
			if(existing_tattoo.layer == new_tattoo.layer)
				return FALSE
			perm_count++
		if(perm_count >= CUSTOM_MAX_TATTOOS_PER_PART)
			return FALSE

	new_tattoo.body_part = actual_zone

	LAZYADD(custom_body_tattoos, new_tattoo)
	sortTim(custom_body_tattoos, GLOBAL_PROC_REF(cmp_custom_tattoo_layer_asc))

	if(!skip_save && !new_tattoo.is_temporary && client?.prefs)
		if(isnull(tattoo_character_slot) || client.prefs.default_slot == tattoo_character_slot)
			client.prefs.update_tattoo_cache_from_mob(src)
			client.prefs.save_character()

	if(!tattoos_signal_registered)
		RegisterSignal(src, COMSIG_CARBON_REMOVE_LIMB, PROC_REF(_tattoo_on_limb_removed))
		tattoos_signal_registered = TRUE

	regenerate_icons()
	return TRUE

/mob/living/carbon/human/proc/remove_custom_tattoo(datum/custom_tattoo/tattoo, skip_save = FALSE)
	if(!tattoo || !custom_body_tattoos || !(tattoo in custom_body_tattoos))
		return FALSE

	var/was_temp = tattoo.is_temporary
	custom_body_tattoos -= tattoo
	qdel(tattoo)

	if(!skip_save && !was_temp && client?.prefs)
		if(isnull(tattoo_character_slot) || client.prefs.default_slot == tattoo_character_slot)
			client.prefs.update_tattoo_cache_from_mob(src)
			client.prefs.save_character()

	regenerate_icons()
	return TRUE

/mob/living/carbon/human/proc/get_custom_tattoos(body_zone)
	. = list()
	if(!body_zone || !custom_body_tattoos)
		return .

	var/search_zone = istext(body_zone) ? string_to_zone(body_zone) : body_zone
	var/search_zone_string = zone_to_string(search_zone)
	for(var/datum/custom_tattoo/T as anything in custom_body_tattoos)
		if(QDELETED(T))
			continue
		var/tattoo_zone_string = zone_to_string(T.body_part)
		if(tattoo_zone_string == search_zone_string)
			. += T
	sortTim(., GLOBAL_PROC_REF(cmp_custom_tattoo_layer_asc))
	return .

/mob/living/carbon/human/proc/get_tattoo_ui_data(zone)
	LAZYINITLIST(tattoo_ui_data)
	return tattoo_ui_data[zone]

/mob/living/carbon/human/proc/set_tattoo_ui_data(zone, datum/custom_tattoo_ui_data/data)
	if(!istype(data))
		return FALSE
	LAZYINITLIST(tattoo_ui_data)
	tattoo_ui_data[zone] = data
	return TRUE

/mob/living/carbon/human/proc/clear_tattoo_ui_data(zone)
	if(tattoo_ui_data)
		tattoo_ui_data -= zone

/mob/living/carbon/human/proc/clear_all_tattoo_ui_data()
	tattoo_ui_data = null

/mob/living/carbon/human/proc/get_visible_custom_tattoos(mob/viewer)
	. = list()
	for(var/datum/custom_tattoo/T as anything in custom_body_tattoos)
		if(QDELETED(T))
			continue
		if(T.is_custom_tattoo_visible(viewer, src))
			. += T
	sortTim(., GLOBAL_PROC_REF(cmp_custom_tattoo_layer_asc))
	return .

/mob/living/carbon/human/proc/get_tattoo_examine_text(mob/viewer, temporary_only = FALSE)
	var/list/visible_tattoos = get_visible_custom_tattoos(viewer)
	if(!length(visible_tattoos))
		return list()

	var/list/tattoo_text = list()
	for(var/datum/custom_tattoo/tattoo as anything in visible_tattoos)
		if(!!tattoo.is_temporary != temporary_only)
			continue
		var/examine_text = tattoo.get_examine_text(viewer, src)
		if(examine_text)
			tattoo_text += examine_text

	return tattoo_text

/mob/living/carbon/human/examine(mob/user)
	. = ..()

	var/list/tattoo_examines = get_tattoo_examine_text(user, temporary_only = FALSE)
	if(length(tattoo_examines))
		if(length(.) > 0 && .[length(.)])
			. += ""
		. += span_notice("[p_they(TRUE)] [p_have()] visible tattoos:")
		. += tattoo_examines

	var/list/writing_examines = get_tattoo_examine_text(user, temporary_only = TRUE)
	if(length(writing_examines))
		if(length(.) > 0 && .[length(.)])
			. += ""
		. += span_notice("[p_they(TRUE)] [p_have()] writing on [p_their()] body:")
		. += writing_examines

/mob/living/carbon/human/proc/_tattoo_on_limb_removed(datum/source, obj/item/bodypart/removed_limb, special, dismembered)
	SIGNAL_HANDLER

	if(!custom_body_tattoos || !removed_limb)
		return

	var/removed_zone = removed_limb.body_zone
	var/list/child_zones = GLOB.coverage_relationships[removed_zone]
	var/list/to_remove = list()
	for(var/datum/custom_tattoo/T as anything in custom_body_tattoos)
		if(QDELETED(T))
			continue
		if(T.body_part == removed_zone || (islist(child_zones) && (T.body_part in child_zones)))
			to_remove += T

	if(!length(to_remove))
		return

	for(var/datum/custom_tattoo/T as anything in to_remove)
		remove_custom_tattoo(T, skip_save = TRUE)

	if(client?.prefs)
		if(isnull(tattoo_character_slot) || client.prefs.default_slot == tattoo_character_slot)
			client.prefs.update_tattoo_cache_from_mob(src)
			client.prefs.save_character()

// Wash off all temporary body writings (e.g., in a shower) without affecting permanent tattoos.
/mob/living/carbon/human/proc/clear_temporary_tattoos()
	if(!length(custom_body_tattoos))
		return 0
	var/removed = 0
	for(var/datum/custom_tattoo/T as anything in custom_body_tattoos.Copy())
		if(!istype(T) || QDELETED(T))
			continue
		if(T.is_temporary)
			remove_custom_tattoo(T, skip_save = TRUE)
			removed++
	return removed
