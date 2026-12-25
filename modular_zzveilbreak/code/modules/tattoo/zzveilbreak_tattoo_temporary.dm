// Temporary body writing applied via pens, pencils, crayons, markers, spraycans, lipstick, etc.
// Persists until washed off (shower, soap, space cleaner, wet rags/wipes, paper) or round end; never saved to player preferences.

#define TEMP_BODYWRITING_TIME (2 SECONDS)
#define TEMP_BODYWRITING_MAX_PER_PART 5

/obj/item/proc/can_apply_temp_bodywriting(mob/living/carbon/human/target, mob/living/user)
	if(!istype(target) || !istype(user) || user.combat_mode)
		return FALSE
	var/list/details = get_writing_implement_details()
	if(!islist(details))
		return FALSE
	return TRUE

/obj/item/proc/get_temp_bodywriting_color(list/details)
	if(istype(src, /obj/item/lipstick))
		var/obj/item/lipstick/lip = src
		return lip.lipstick_color || "#cc0033"
	return details["color"] || details["stamp_color"] || color || "#404040"

/obj/item/proc/get_temp_bodywriting_font(list/details)
	var/f = details["font"]
	return (f in GLOB.custom_tattoo_fonts) ? f : PEN_FONT

/obj/item/proc/consume_temp_bodywriting_charge(mob/living/user)
	if(istype(src, /obj/item/toy/crayon))
		var/obj/item/toy/crayon/crayon = src
		return crayon.use_charges(user, 1)
	return TRUE

/obj/item/proc/apply_temp_bodywriting(mob/living/carbon/human/target, mob/living/user)
	if(!can_apply_temp_bodywriting(target, user))
		return FALSE

	if(target.client && !target.client.prefs?.read_preference(CUSTOM_TATTOO_PREFERENCE_PATH))
		to_chat(user, span_warning("[target] doesn't allow body modifications!"))
		return TRUE

	var/list/available_parts = get_all_custom_tattoo_body_parts(target)
	var/list/choices = list()
	for(var/zone_key in available_parts)
		var/list/info = available_parts[zone_key]
		if(info["covered"])
			continue
		var/temp_count = 0
		for(var/datum/custom_tattoo/existing_item as anything in target.get_custom_tattoos(zone_key))
			if(existing_item.is_temporary)
				temp_count++
		if(temp_count >= TEMP_BODYWRITING_MAX_PER_PART)
			continue
		choices[info["name"]] = zone_key

	if(!length(choices))
		to_chat(user, span_warning("[target == user ? "You have" : "[target] has"] no exposed body parts with space to write on!"))
		return TRUE

	var/default_choice = null
	var/selected_zone_str = zone_to_string(user.zone_selected)
	for(var/part_name in choices)
		if(choices[part_name] == selected_zone_str)
			default_choice = part_name
			break

	var/picked_name = tgui_input_list(user, "Where do you want to write?", "Body Writing", choices, default_choice)
	if(!picked_name || QDELETED(target) || QDELETED(user) || QDELETED(src))
		return TRUE

	var/zone_key = choices[picked_name]
	if(!zone_key || !get_custom_tattoo_location_accessible(target, zone_key))
		to_chat(user, span_warning("That body part is no longer accessible!"))
		return TRUE

	var/writing = tgui_input_text(user, "What do you want to write on [target == user ? "your" : "[target]'s"] [picked_name]?", "Body Writing", max_length = TATTOO_MAX_DESIGN_LENGTH)
	writing = trim(writing)
	if(!writing || QDELETED(target) || QDELETED(user) || QDELETED(src))
		return TRUE

	if(!user.Adjacent(target))
		to_chat(user, span_warning("You need to stay next to [target]!"))
		return TRUE

	if(!get_custom_tattoo_location_accessible(target, zone_key))
		to_chat(user, span_warning("That body part is covered!"))
		return TRUE

	var/list/existing = target.get_custom_tattoos(zone_key)
	var/existing_temp_count = 0
	for(var/datum/custom_tattoo/T as anything in existing)
		if(T.is_temporary)
			existing_temp_count++
	if(existing_temp_count >= TEMP_BODYWRITING_MAX_PER_PART)
		to_chat(user, span_warning("There is no room left to write on [target == user ? "your" : "[target]'s"] [picked_name]!"))
		return TRUE

	var/list/used_layers = list()
	for(var/datum/custom_tattoo/T as anything in existing)
		used_layers += T.layer

	var/chosen_layer = CUSTOM_TATTOO_LAYER_NORMAL
	for(var/candidate_layer in list(CUSTOM_TATTOO_LAYER_NORMAL, CUSTOM_TATTOO_LAYER_OVER, CUSTOM_TATTOO_LAYER_UNDER))
		if(!(candidate_layer in used_layers))
			chosen_layer = candidate_layer
			break

	if(target != user)
		user.visible_message(
			span_notice("[user] begins writing on [target]'s [picked_name] with \the [src]..."),
			span_notice("You begin writing on [target]'s [picked_name] with \the [src]..."),
		)
	else
		to_chat(user, span_notice("You begin writing on your [picked_name] with \the [src]..."))

	if(!do_after(user, TEMP_BODYWRITING_TIME, target = target))
		return TRUE

	if(!can_apply_temp_bodywriting(target, user) || !get_custom_tattoo_location_accessible(target, zone_key))
		return TRUE

	if(!consume_temp_bodywriting_charge(user))
		return TRUE

	var/list/details = get_writing_implement_details()
	if(!islist(details))
		return TRUE

	var/datum/custom_tattoo/temp_tattoo = new(
		user.name,
		writing,
		zone_key,
		get_temp_bodywriting_color(details),
		chosen_layer,
		FALSE,
		get_temp_bodywriting_font(details),
		null
	)
	temp_tattoo.is_temporary = TRUE

	if(target.add_custom_tattoo(temp_tattoo, skip_save = TRUE))
		user.visible_message(
			span_notice("[user] writes on [target == user ? "[user.p_their()]" : "[target]'s"] [picked_name] with \the [src]."),
			span_notice("You write \"[writing]\" on [target == user ? "your" : "[target]'s"] [picked_name]."),
		)
	else
		qdel(temp_tattoo)
		to_chat(user, span_warning("You couldn't write on that spot."))

	return TRUE

// Route /obj/item/pen and all subtypes (pens, pencils, fountain pens, charcoal, etc.)
/obj/item/pen/write_on_bodypart(mob/living/M, mob/living/user, params)
	if(ishuman(M))
		apply_temp_bodywriting(M, user)

// Route crayons, markers, spraycans, and chalk when used on a living human in non-combat mode
/obj/item/toy/crayon/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	var/mob/living/carbon/human/target_human = interacting_with
	if(istype(target_human) && !user.combat_mode && !IS_DEAD_OR_FAKING(target_human))
		if(!istype(src, /obj/item/toy/crayon/spraycan) || user.zone_selected != BODY_ZONE_HEAD)
			INVOKE_ASYNC(src, PROC_REF(apply_temp_bodywriting), interacting_with, user)
			return ITEM_INTERACT_SUCCESS
	return ..()

// Route lipstick when open and targeting any body part other than the mouth
/obj/item/lipstick/attack(mob/M, mob/living/user)
	if(open && ishuman(M) && istype(user) && !user.combat_mode && user.zone_selected != BODY_ZONE_PRECISE_MOUTH)
		INVOKE_ASYNC(src, PROC_REF(apply_temp_bodywriting), M, user)
		return TRUE
	return ..()

// Wash off all temporary body writing via showers, soap, space cleaner, wet rags/wipes, etc.
/mob/living/carbon/human/wash(clean_types)
	. = ..()
	if((clean_types & CLEAN_WASH) && clear_temporary_tattoos() > 0)
		to_chat(src, span_notice("The temporary ink and markings on your skin wash away."))

#undef TEMP_BODYWRITING_TIME
#undef TEMP_BODYWRITING_MAX_PER_PART
