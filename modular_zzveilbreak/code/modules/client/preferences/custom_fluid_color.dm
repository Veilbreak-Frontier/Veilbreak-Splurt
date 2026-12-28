// Adds Character Visuals preferences for custom fluid color and emissive glow,
// propagating both through genital fluids, containers, splatters, puddles, and dripping.

/datum/preference/toggle/custom_fluid_color
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "custom_fluid_color"
	default_value = FALSE

/datum/preference/toggle/custom_fluid_color/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	if(!value)
		LAZYREMOVE(target.dna?.features, "custom_fluid_color")
		LAZYREMOVE(target.dna?.features, "custom_fluid_glow")
	return TRUE

/datum/preference/color/fluid_color
	priority = PREFERENCE_PRIORITY_SPECIES
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "fluid_color"

/datum/preference/color/fluid_color/apply_to_human(mob/living/carbon/human/target, value)
	if(target.dna)
		LAZYSET(target.dna.features, "custom_fluid_color", value)
	return TRUE

/datum/preference/color/fluid_color/is_accessible(datum/preferences/preferences)
	if(!..(preferences))
		return FALSE
	return preferences.read_preference(/datum/preference/toggle/custom_fluid_color)

/datum/preference/color/fluid_color/create_default_value()
	return "#ffffff"

/datum/preference/toggle/custom_fluid_glow
	priority = PREFERENCE_PRIORITY_SPECIES
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "custom_fluid_glow"
	default_value = FALSE

/datum/preference/toggle/custom_fluid_glow/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	if(target.dna)
		if(value && preferences.read_preference(/datum/preference/toggle/custom_fluid_color))
			LAZYSET(target.dna.features, "custom_fluid_glow", TRUE)
		else
			LAZYREMOVE(target.dna.features, "custom_fluid_glow")
	return TRUE

/datum/preference/toggle/custom_fluid_glow/is_accessible(datum/preferences/preferences)
	if(!..(preferences))
		return FALSE
	return preferences.read_preference(/datum/preference/toggle/custom_fluid_color)

/mob/living/carbon/human/proc/get_custom_fluid_color()
	var/feat_color = dna?.features?["custom_fluid_color"]
	if(feat_color)
		return feat_color
	if(client?.prefs?.read_preference(/datum/preference/toggle/custom_fluid_color))
		return client.prefs.read_preference(/datum/preference/color/fluid_color)
	return null

/mob/living/carbon/human/proc/has_custom_fluid_glow()
	if(!get_custom_fluid_color())
		return FALSE
	if(dna?.features?["custom_fluid_glow"])
		return TRUE
	if(client?.prefs?.read_preference(/datum/preference/toggle/custom_fluid_glow))
		return TRUE
	return FALSE

// Preserve custom fluid color and glow on reagent instances inside containers, syringes, and puddles.
/datum/reagent/on_new(data)
	. = ..()
	if(islist(src.data))
		if(src.data["custom_fluid_color"])
			color = src.data["custom_fluid_color"]

/datum/reagent/on_merge(list/mix_data, amount)
	. = ..()
	if(islist(mix_data))
		if(mix_data["custom_fluid_color"])
			LAZYSET(data, "custom_fluid_color", mix_data["custom_fluid_color"])
			color = mix_data["custom_fluid_color"]
		if(mix_data["custom_fluid_glow"])
			LAZYSET(data, "custom_fluid_glow", TRUE)

// Stamp a human donor's custom fluid color & glow onto an organ's internal reagent holder.
/obj/item/organ/genital/proc/apply_owner_custom_fluid_traits()
	var/mob/living/carbon/human/human_owner = owner
	if(!istype(human_owner) || !reagents)
		return
	var/fluid_col = human_owner.get_custom_fluid_color()
	var/fluid_glow = human_owner.has_custom_fluid_glow()
	if(!fluid_col && !fluid_glow)
		return
	for(var/datum/reagent/R as anything in reagents.reagent_list)
		if(fluid_col)
			R.color = fluid_col
			LAZYSET(R.data, "custom_fluid_color", fluid_col)
		if(fluid_glow)
			LAZYSET(R.data, "custom_fluid_glow", TRUE)

/obj/item/organ/genital/testicles/build_from_dna(datum/dna/DNA, associated_key)
	. = ..()
	apply_owner_custom_fluid_traits()

/obj/item/organ/genital/vagina/build_from_dna(datum/dna/DNA, associated_key)
	. = ..()
	apply_owner_custom_fluid_traits()

/obj/item/organ/genital/breasts/build_from_dna(datum/dna/DNA, associated_key)
	. = ..()
	apply_owner_custom_fluid_traits()

// Add emissive glow to reagent containers (cups, beakers, bottles) holding glowing custom fluids.
/obj/item/reagent_containers/update_overlays()
	. = ..()
	if(!fill_icon_thresholds || !reagents?.total_volume)
		return
	var/has_glowing_fluid = FALSE
	for(var/datum/reagent/R as anything in reagents.reagent_list)
		if(islist(R.data) && R.data["custom_fluid_glow"])
			has_glowing_fluid = TRUE
			break
	if(!has_glowing_fluid)
		return

	var/fill_name = fill_icon_state ? fill_icon_state : icon_state
	var/chosen_state = "[fill_name][fill_icon_thresholds[1]]"
	var/percent = round((reagents.total_volume / volume) * 100)
	for(var/i in 1 to fill_icon_thresholds.len)
		var/threshold = fill_icon_thresholds[i]
		var/threshold_end = (i == fill_icon_thresholds.len) ? INFINITY : fill_icon_thresholds[i + 1]
		if(threshold <= percent && percent < threshold_end)
			chosen_state = "[fill_name][fill_icon_thresholds[i]]"
	. += emissive_appearance(fill_icon, chosen_state, src, alpha = 200, effect_type = EMISSIVE_NO_BLOOM)

// Floor cum decals: support custom color and emissive glow.
/obj/effect/decal/cleanable/cum
	var/emissive_alpha = 0

/obj/effect/decal/cleanable/cum/update_overlays()
	. = ..()
	if(icon_state && emissive_alpha > 0)
		. += emissive_appearance(icon, icon_state, src, alpha = emissive_alpha, effect_type = EMISSIVE_NO_BLOOM)

/mob/living/add_cum_splatter_floor(turf/the_turf, female = FALSE, datum/reagent/cum_reagent)
	. = ..()
	if(!the_turf)
		the_turf = get_turf(src)
	if(ishuman(src))
		var/mob/living/carbon/human/human_src = src
		var/custom_col = human_src.get_custom_fluid_color()
		var/has_glow = human_src.has_custom_fluid_glow()
		if(custom_col || has_glow)
			for(var/obj/effect/decal/cleanable/cum/C in the_turf)
				if(custom_col)
					C.color = custom_col
				if(has_glow)
					C.emissive_alpha = 200
					C.update_appearance()
// Turf liquid puddles: support custom color and emissive glow from dripping, overflow, or spills.
/obj/effect/abstract/liquid_turf
	var/custom_fluid_color = null
	var/custom_fluid_glow = FALSE

/obj/effect/abstract/liquid_turf/set_reagent_color_for_liquid()
	if(custom_fluid_color)
		color = custom_fluid_color
		return
	return ..()

/obj/effect/abstract/liquid_turf/update_overlays()
	. = ..()
	if(no_effects || !custom_fluid_glow)
		return
	switch(liquid_state)
		if(LIQUID_STATE_ANKLES)
			. += emissive_appearance(icon, "1", src, alpha = 180, effect_type = EMISSIVE_NO_BLOOM)
		if(LIQUID_STATE_WAIST)
			. += emissive_appearance(icon, "2", src, alpha = 180, effect_type = EMISSIVE_NO_BLOOM)
		if(LIQUID_STATE_SHOULDERS)
			. += emissive_appearance(icon, "3", src, alpha = 180, effect_type = EMISSIVE_NO_BLOOM)
		if(LIQUID_STATE_FULLTILE)
			. += emissive_appearance(icon, "4", src, alpha = 180, effect_type = EMISSIVE_NO_BLOOM)

/atom/add_liquid_from_reagents(datum/reagents/giver, no_react = FALSE, reagent_multiplier = 1, atom/thrown_from = null, atom/thrown_to = null)
	var/detected_color = null
	var/detected_glow = FALSE
	if(giver)
		for(var/datum/reagent/R as anything in giver.reagent_list)
			if(islist(R.data))
				if(!detected_color && R.data["custom_fluid_color"])
					detected_color = R.data["custom_fluid_color"]
				if(R.data["custom_fluid_glow"])
					detected_glow = TRUE
	. = ..()
	if(detected_color || detected_glow)
		var/turf/add_location = isturf(src) ? src : loc
		if(isturf(add_location) && add_location.liquids)
			if(detected_color)
				add_location.liquids.custom_fluid_color = detected_color
				add_location.liquids.set_reagent_color_for_liquid()
			if(detected_glow)
				add_location.liquids.custom_fluid_glow = TRUE
				add_location.liquids.update_appearance()

// Re-stamp custom fluid color & glow continuously as internal reagent holders regenerate.
/obj/item/organ/genital/on_life(seconds_per_tick, times_fired)
	. = ..()
	apply_owner_custom_fluid_traits()

// Pooled liquid groups: preserve custom color and emissive glow when puddles merge or spread.
/datum/liquid_group
	var/custom_fluid_color = null
	var/custom_fluid_glow = FALSE

/datum/liquid_group/proc/apply_custom_fluid_visuals()
	if(!custom_fluid_color && !custom_fluid_glow)
		return
	if(custom_fluid_color)
		color = custom_fluid_color
		cached_color = custom_fluid_color
	for(var/turf/liquid_turf as anything in members)
		var/obj/effect/abstract/liquid_turf/liq = liquid_turf.liquids
		if(!liq)
			continue
		if(custom_fluid_color)
			liq.custom_fluid_color = custom_fluid_color
			liq.color = custom_fluid_color
		if(custom_fluid_glow && !liq.custom_fluid_glow)
			liq.custom_fluid_glow = TRUE
			liq.update_appearance()

/datum/liquid_group/add_to_group(turf/T)
	. = ..()
	if(T?.liquids)
		if(T.liquids.custom_fluid_color && !custom_fluid_color)
			custom_fluid_color = T.liquids.custom_fluid_color
		if(T.liquids.custom_fluid_glow)
			custom_fluid_glow = TRUE
		apply_custom_fluid_visuals()

/datum/liquid_group/merge_group(datum/liquid_group/otherg)
	if(otherg)
		if(otherg.custom_fluid_color && !custom_fluid_color)
			custom_fluid_color = otherg.custom_fluid_color
		if(otherg.custom_fluid_glow)
			custom_fluid_glow = TRUE
	. = ..()
	apply_custom_fluid_visuals()

/datum/liquid_group/share(use_liquids_color = FALSE)
	. = ..()
	apply_custom_fluid_visuals()

/datum/liquid_group/break_group()
	var/saved_col = custom_fluid_color
	var/saved_glow = custom_fluid_glow
	var/list/saved_members = members?.Copy()
	. = ..()
	if((saved_col || saved_glow) && islist(saved_members))
		for(var/turf/liquid_turf as anything in saved_members)
			var/obj/effect/abstract/liquid_turf/liq = liquid_turf.liquids
			if(!liq)
				continue
			if(saved_col)
				liq.custom_fluid_color = saved_col
				liq.color = saved_col
			if(saved_glow)
				liq.custom_fluid_glow = TRUE
				liq.update_appearance()
