// Adds a Character Slot option at the top of pAI holochassis selection sorted alphabetically by character name.
// Prompts for outfit mode (Job + Loadout, Loadout Only, Underwear, or Naked) and hologram color, applying translucent hologram color matrix, scanlines, and emissive glow.
/mob/living/silicon/pai
	var/mutable_appearance/custom_holochassis
	var/custom_holochassis_name
	var/custom_holochassis_color
	var/holochassis_fx_active = FALSE
	var/list/holochassis_fx_overlays

/mob/living/silicon/pai/Destroy()
	if(holochassis_fx_active)
		clear_custom_holochassis_fx()
		custom_holochassis = null
	return ..()

/mob/living/silicon/pai/choose_chassis()
	var/list/skins = list()
	var/mob/user = usr || src
	if(user.client?.prefs)
		skins["Character Slot"] = image(icon = 'icons/hud/radial.dmi', icon_state = "radial_examine")

	var/list/default_skins = list()
	for(var/holochassis_option in possible_chassis)
		var/image/item_image = image(icon = initial(icon), icon_state = holochassis_option)
		default_skins[holochassis_option] = item_image
	skins += sort_list(default_skins)

	var/atom/anchor = get_atom_on_turf(src)
	var/choice = show_radial_menu(src, anchor, skins, custom_check = CALLBACK(src, PROC_REF(check_menu), anchor), radius = 40, require_near = TRUE)
	if(!choice)
		return FALSE

	if(choice == "Character Slot")
		return choose_character_slot_chassis()

	var/picked_color = prompt_holochassis_color()
	if(QDELETED(src))
		return FALSE

	set_holochassis(choice)
	if(picked_color)
		custom_holochassis_color = picked_color
		apply_holochassis_shader(opacity = 0.85)
	balloon_alert(src, "[choice] composite engaged")
	update_resting()
	return TRUE

/mob/living/silicon/pai/proc/prompt_holochassis_color()
	var/picked_color = tgui_color_picker(src, "Choose a color for your hologram (Cancel for default blue)", "Hologram Color")
	if(!picked_color)
		return null
	var/holo_hsv = rgb2hsv(picked_color)
	var/default_hsv = rgb2hsv(COLOR_AI_HOLOGRAM_BLUE)
	default_hsv[1] = holo_hsv[1]
	return hsv2rgb(default_hsv)

/mob/living/silicon/pai/proc/choose_character_slot_chassis()
	var/mob/user = usr || src
	var/datum/preferences/prefs = user.client?.prefs
	if(!prefs)
		return FALSE

	var/list/profiles = prefs.create_character_profiles()
	var/list/slot_choices = list()
	var/list/slot_names = list()
	for(var/slot_index in 1 to length(profiles))
		var/char_name = profiles[slot_index]
		if(!char_name)
			continue
		var/label = "[char_name] (Slot [slot_index])"
		slot_choices[label] = slot_index
		slot_names[label] = char_name

	if(!length(slot_choices))
		tgui_alert(src, "No saved character slots found. Aborting.")
		return FALSE

	var/selected_label = tgui_input_list(src, "Select a character slot", "Character Slots", sort_list(slot_choices))
	if(isnull(selected_label) || QDELETED(src))
		return FALSE

	var/static/list/outfit_modes = list(
		"Job + Loadout" = PREVIEW_PREF_JOB,
		"Loadout Only" = PREVIEW_PREF_LOADOUT,
		"Underwear" = PREVIEW_PREF_UNDERWEAR,
		"Naked" = PREVIEW_PREF_NAKED,
	)
	var/outfit_choice = tgui_input_list(src, "Select clothing display mode", "Outfit Mode", outfit_modes)
	if(isnull(outfit_choice) || QDELETED(src))
		return FALSE

	var/picked_color = prompt_holochassis_color()
	if(QDELETED(src))
		return FALSE

	var/chosen_slot = slot_choices[selected_label]
	var/mutable_appearance/dummy_appearance = prefs.render_slot_appearance(chosen_slot, outfit_modes[outfit_choice])
	if(!dummy_appearance)
		return FALSE

	custom_holochassis = dummy_appearance
	custom_holochassis_name = slot_names[selected_label]
	custom_holochassis_color = picked_color
	chassis = "human"
	apply_custom_holochassis()
	balloon_alert(src, "[custom_holochassis_name] composite engaged")
	update_resting()
	return TRUE

/mob/living/silicon/pai/proc/apply_holochassis_shader(opacity = 0.55)
	clear_custom_holochassis_fx()
	appearance_flags |= KEEP_TOGETHER
	holochassis_fx_active = TRUE

	var/r = 0.45
	var/g = 0.78
	var/b = 1.0
	if(custom_holochassis_color)
		var/list/rgb_list = rgb2num(custom_holochassis_color)
		r = rgb_list[1] / 255
		g = rgb_list[2] / 255
		b = rgb_list[3] / 255

	var/list/holo_matrix = list(
		0.30 * r, 0.30 * g, 0.30 * b, 0,
		0.59 * r, 0.59 * g, 0.59 * b, 0,
		0.11 * r, 0.11 * g, 0.11 * b, 0,
		0,        0,        0,        opacity,
		0.08 * r, 0.08 * g, 0.08 * b, 0,
	)

	var/list/prior_overlays = overlays.Copy()
	makeHologram(opacity = opacity, color_override = holo_matrix)
	holochassis_fx_overlays = overlays - prior_overlays

/mob/living/silicon/pai/proc/apply_custom_holochassis()
	if(!custom_holochassis)
		return
	clear_custom_holochassis_fx()
	underlays = custom_holochassis.underlays
	color = custom_holochassis.color
	alpha = custom_holochassis.alpha || initial(alpha)
	base_pixel_x = custom_holochassis.pixel_x
	base_pixel_y = custom_holochassis.pixel_y
	pixel_x = base_pixel_x
	pixel_y = base_pixel_y
	pixel_w = custom_holochassis.pixel_w
	pixel_z = custom_holochassis.pixel_z
	update_appearance(UPDATE_DESC | UPDATE_ICON | UPDATE_OVERLAYS)
	apply_holochassis_shader(opacity = 0.55)

/mob/living/silicon/pai/proc/clear_custom_holochassis_fx()
	remove_filter(list("HOLO: Color and Transparent", "HOLO: Scanline"))
	if(LAZYLEN(holochassis_fx_overlays))
		cut_overlay(holochassis_fx_overlays)
		holochassis_fx_overlays = null
	if(holochassis_fx_active)
		appearance_flags = initial(appearance_flags)
		holochassis_fx_active = FALSE
	underlays.Cut()

/mob/living/silicon/pai/fold_out(force = FALSE)
	. = ..()
	if(. && custom_holochassis)
		apply_custom_holochassis()
		update_resting()
	else if(. && custom_holochassis_color)
		apply_holochassis_shader(opacity = 0.85)

/mob/living/silicon/pai/set_holochassis(choice)
	if(!choice || !(choice in possible_chassis))
		return FALSE
	clear_custom_holochassis_fx()
	if(custom_holochassis)
		transform = initial(transform)
		color = initial(color)
		alpha = initial(alpha)
		base_pixel_x = initial(base_pixel_x)
		base_pixel_y = initial(base_pixel_y)
		pixel_x = base_pixel_x
		pixel_y = base_pixel_y
		pixel_w = initial(pixel_w)
		pixel_z = initial(pixel_z)
	custom_holochassis = null
	custom_holochassis_name = null
	custom_holochassis_color = null
	icon = initial(icon)
	. = ..()
	update_appearance(UPDATE_DESC | UPDATE_ICON | UPDATE_OVERLAYS)
	return .

/mob/living/silicon/pai/update_desc(updates)
	. = ..()
	if(custom_holochassis)
		desc = "A hard-light holographic avatar representing a pAI. This one appears in the form of [custom_holochassis_name]."
	return .

/mob/living/silicon/pai/update_icon_state()
	if(custom_holochassis)
		icon = custom_holochassis.icon || 'icons/blanks/32x32.dmi'
		icon_state = custom_holochassis.icon_state || "nothing"
		held_state = "repairbot"
		return
	icon = initial(icon)
	return ..()

/mob/living/silicon/pai/update_overlays()
	. = ..()
	if(custom_holochassis)
		. += custom_holochassis.overlays
	if(LAZYLEN(holochassis_fx_overlays))
		. += holochassis_fx_overlays

/mob/living/silicon/pai/update_transform()
	. = ..()
	if(custom_holochassis)
		var/matrix/M = custom_holochassis.transform ? matrix(custom_holochassis.transform) : matrix()
		if(resting || body_position == LYING_DOWN)
			M.Turn(90)
			M.Translate(0, -6)
		transform = M

/mob/living/silicon/pai/update_resting()
	. = ..()
	if(custom_holochassis)
		update_transform()
