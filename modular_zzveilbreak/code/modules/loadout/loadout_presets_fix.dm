// Fixes multi-preset loadout persistence, empty preset deletion during sanitize/save,
// and stale list references when adding or replacing items in a named loadout preset.

/datum/preference/loadout/normalize_loadout_presets(list/input, datum/preferences/preferences)
	var/datum/preference/loadout/loadout_pref = GLOB.preference_entries[/datum/preference/loadout]
	if(!islist(input) || !length(input))
		return list("Default" = list())

	if(is_flat_loadout_structure(input))
		var/list/sanitized_flat = loadout_pref.sanitize_loadout_list(input, preferences?.parent?.mob, preferences?.parent)
		return list("Default" = islist(sanitized_flat) ? sanitized_flat : list())

	var/list/orphaned_items = list()
	var/list/output = list()

	for(var/key in input)
		if(!istext(key))
			continue
		var/preset_items = input[key]
		var/path = text2path(key)
		if(ispath(path, /obj/item))
			if(islist(preset_items))
				orphaned_items[path] = preset_items
			continue
		if(!is_loadout_preset_name(key))
			continue
		if(!isnull(preset_items) && !islist(preset_items))
			continue
		// sanitize_loadout_list() returns null when empty; coerce back to list() so empty presets survive save/load.
		var/list/sanitized_preset = islist(preset_items) ? loadout_pref.sanitize_loadout_list(preset_items, preferences?.parent?.mob, preferences?.parent) : null
		output[key] = islist(sanitized_preset) ? sanitized_preset : list()

	if(length(orphaned_items))
		var/list/default_items = islist(output["Default"]) ? output["Default"] : list()
		for(var/item_path in orphaned_items)
			default_items[item_path] = orphaned_items[item_path]
		var/list/sanitized_default = loadout_pref.sanitize_loadout_list(default_items, preferences?.parent?.mob, preferences?.parent)
		output["Default"] = islist(sanitized_default) ? sanitized_default : list()

	if(!islist(output["Default"]))
		output["Default"] = list()

	if(!length(output))
		return list("Default" = list())

	return output

/datum/preference/loadout/loadout_needs_normalization(list/input)
	if(!islist(input) || !length(input))
		return TRUE
	if(is_flat_loadout_structure(input))
		return TRUE
	if(!("Default" in input))
		return TRUE
	for(var/name in input)
		var/path = istext(name) ? text2path(name) : name
		if(ispath(path, /obj/item))
			return TRUE
		if(!islist(input[name]))
			return TRUE
	return FALSE

/datum/preference_middleware/loadout/save_current_loadout(list/loadout)
	ensure_loadout_preset_structure()
	var/datum/preference/loadout/loadout_pref = GLOB.preference_entries[/datum/preference/loadout]
	var/list/loadout_entries = loadout_pref.copy_loadout_presets(preferences.read_preference(/datum/preference/loadout))
	var/active_name = preferences.get_active_loadout_preset_name()
	var/list/sanitized = loadout_pref.sanitize_loadout_list(loadout, preferences.parent?.mob, preferences.parent)
	loadout_entries[active_name] = islist(sanitized) ? sanitized : list()
	var/datum/preference/loadout_index/index_pref = GLOB.preference_entries[/datum/preference/loadout_index]
	if(preferences.read_preference(/datum/preference/loadout_index) != active_name)
		preferences.update_preference(index_pref, active_name)
	else
		preferences.recently_updated_keys |= /datum/preference/loadout_index
	preferences.update_preference(loadout_pref, loadout_entries)

/datum/preference_middleware/loadout/select_item(datum/loadout_item/selected_item)
	var/list/loadout = get_current_loadout()
	var/list/datum/loadout_item/loadout_datums = loadout_list_to_datums(loadout)
	for(var/datum/loadout_item/item as anything in loadout_datums)
		if(item.category != selected_item.category)
			continue
		if(!item.category.handle_duplicate_entires(src, item, selected_item, loadout_datums))
			return
	if(!isnull(selected_item.ckeywhitelist) && !(preferences?.parent?.ckey in selected_item.ckeywhitelist))
		to_chat(preferences.parent, span_warning("You cannot select this item!"))
		return

	// Re-fetch active preset after handle_duplicate_entires() in case a conflicting item was deselected.
	loadout = get_current_loadout()
	LAZYSET(loadout, selected_item.item_path, list())
	save_current_loadout(loadout)
