/// Prevent bypassing gentle extract cooldowns on extracts whose activate() sleeps in do_after
/obj/item/slimecross/gentle/preactivate_core(mob/living/carbon/user)
	. = ..()
	if(.)
		COOLDOWN_START(src, use_cooldown, 10 SECONDS)

/// Ensure slime extract activate() branches return proper cooldown durations for gentle extracts
/obj/item/slime_extract/yellow/activate(mob/living/carbon/human/user, datum/species/jelly/luminescent/species, activation_type)
	if(activation_type == SLIME_ACTIVATE_MINOR && !istype(species, /datum/species/jelly/luminescent))
		var/datum/light_source/glow
		QDEL_NULL(glow)
		user.set_light(2.5, 2.5, user.dna.features[FEATURE_MUTANT_COLOR])
		addtimer(CALLBACK(user, TYPE_PROC_REF(/atom, set_light), 0), 60 SECONDS)
		to_chat(user, span_notice("You start glowing softly."))
		return 60 SECONDS
	. = ..()
	if(activation_type == SLIME_ACTIVATE_MINOR && !.)
		return 60 SECONDS

/obj/item/slime_extract/green/activate(mob/living/carbon/human/user, datum/species/jelly/luminescent/species, activation_type)
	. = ..()
	if(!.)
		return 60 SECONDS

/obj/item/slime_extract/black/activate(mob/living/carbon/human/user, datum/species/jelly/luminescent/species, activation_type)
	. = ..()
	if(activation_type == SLIME_ACTIVATE_MAJOR && !.)
		return 60 SECONDS

/obj/item/slime_extract/oil/activate(mob/living/carbon/human/user, datum/species/jelly/luminescent/species, activation_type)
	. = ..()
	if(activation_type == SLIME_ACTIVATE_MAJOR && !.)
		return 60 SECONDS

/obj/item/slime_extract/adamantine/activate(mob/living/carbon/human/user, datum/species/jelly/luminescent/species, activation_type)
	. = ..()
	if(activation_type == SLIME_ACTIVATE_MAJOR && !.)
		return 60 SECONDS

/obj/item/slime_extract/bluespace/activate(mob/living/carbon/human/user, datum/species/jelly/luminescent/species, activation_type)
	switch(activation_type)
		if(SLIME_ACTIVATE_MINOR)
			to_chat(user, span_notice("You feel your body vibrating..."))
			if(!do_after(user, 2.5 SECONDS, target = user))
				to_chat(user, span_warning("You need to hold still to teleport!"))
				return 5 SECONDS
			to_chat(user, span_warning("You teleport!"))
			do_teleport(user, get_turf(user), 6, asoundin = 'sound/items/weapons/emitter2.ogg', channel = TELEPORT_CHANNEL_BLUESPACE)
			return 10 SECONDS

		if(SLIME_ACTIVATE_MAJOR)
			if(!teleport_ready)
				to_chat(user, span_notice("You feel yourself anchoring to this point..."))
				if(!do_after(user, 2.5 SECONDS, target = user))
					to_chat(user, span_notice("You need to hold still to finish anchoring yourself!"))
					return 5 SECONDS
				var/turf/anchor_turf = get_turf(user)
				teleport_x = anchor_turf.x
				teleport_y = anchor_turf.y
				teleport_z = anchor_turf.z
				teleport_ready = TRUE
				to_chat(user, span_notice("You anchor yourself to this point!"))
				return 5 SECONDS
			else
				to_chat(user, span_notice("You feel yourself being pulled back to your anchor point..."))
				if(!do_after(user, 2.5 SECONDS, target = user))
					to_chat(user, span_warning("Your teleport was interrupted!"))
					return 5 SECONDS
				teleport_ready = FALSE
				if(teleport_x && teleport_y && teleport_z)
					var/turf/target_turf = locate(teleport_x, teleport_y, teleport_z)
					to_chat(user, span_notice("You snap back to your anchor point!"))
					do_teleport(user, target_turf, asoundin = 'sound/items/weapons/emitter2.ogg', channel = TELEPORT_CHANNEL_BLUESPACE)
					return 45 SECONDS
	return 5 SECONDS
