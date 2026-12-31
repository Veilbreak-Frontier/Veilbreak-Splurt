// Grants the original Split Body and Swap Body abilities to roundstart-selectable
// Jellypeople (/datum/species/jelly) without duplicating TGUI or body-spawning code.
// Also overrides the slimperson on_life handler so a full blood volume no longer spams
// "You feel very bloated!" - the split threshold is still enforced by Split Body itself.

#define JELLY_BLOOD_VOLUME_LOSE_NUTRITION 550

/datum/species/jelly
	var/datum/action/innate/split_body/jelly_split
	var/list/mob/living/carbon/jelly_bodies
	var/datum/action/innate/swap_body/jelly_swap_body

/datum/species/jelly/on_species_gain(mob/living/carbon/new_jellyperson, datum/species/old_species, pref_load, regenerate_icons)
	. = ..()
	if(ishuman(new_jellyperson) && !istype(src, /datum/species/jelly/slime))
		jelly_split = new
		jelly_split.Grant(new_jellyperson)
		jelly_swap_body = new
		jelly_swap_body.Grant(new_jellyperson)

		if(!length(jelly_bodies))
			jelly_bodies = list(new_jellyperson)
		else
			jelly_bodies |= new_jellyperson

		RegisterSignal(new_jellyperson, COMSIG_LIVING_DEATH, PROC_REF(jelly_on_death_move_body))
		RegisterSignal(new_jellyperson, COMSIG_LIVING_LIFE, PROC_REF(jelly_on_life))

/datum/species/jelly/on_species_loss(mob/living/carbon/former_jellyperson, datum/species/new_species, pref_load)
	if(!istype(src, /datum/species/jelly/slime))
		if(jelly_split)
			jelly_split.Remove(former_jellyperson)
			QDEL_NULL(jelly_split)
		if(jelly_swap_body)
			jelly_swap_body.Remove(former_jellyperson)
			QDEL_NULL(jelly_swap_body)
		jelly_bodies -= former_jellyperson
		jelly_bodies = null
		former_jellyperson.set_blood_volume(former_jellyperson.get_blood_volume(), maximum = BLOOD_VOLUME_NORMAL)
		UnregisterSignal(former_jellyperson, list(
			COMSIG_LIVING_DEATH,
			COMSIG_LIVING_LIFE,
		))
	return ..()

/datum/species/jelly/copy_properties_from(datum/species/jelly/old_species)
	. = ..()
	if(istype(old_species) && !istype(src, /datum/species/jelly/slime))
		jelly_bodies = old_species.jelly_bodies

/datum/species/jelly/proc/get_split_bodies()
	return jelly_bodies

/datum/species/jelly/proc/set_split_bodies(list/new_bodies)
	jelly_bodies = new_bodies

/datum/species/jelly/slime/get_split_bodies()
	return bodies

/datum/species/jelly/slime/set_split_bodies(list/new_bodies)
	bodies = new_bodies

/datum/species/jelly/proc/jelly_on_death_move_body(mob/living/carbon/human/source, gibbed)
	SIGNAL_HANDLER

	if(!jelly_split || !jelly_swap_body || !source.mind?.active)
		return

	var/list/available_bodies = jelly_bodies - source
	for(var/mob/living/other_body as anything in available_bodies)
		if(!jelly_swap_body.can_swap(other_body))
			available_bodies -= other_body

	if(length(available_bodies))
		jelly_swap_body.swap_to_dupe(source.mind, pick(available_bodies))

/datum/species/jelly/proc/jelly_on_life(mob/living/carbon/human/source, seconds_per_tick)
	SIGNAL_HANDLER

	if(source.nutrition >= NUTRITION_LEVEL_WELL_FED)
		source.adjust_blood_volume(1.5 * seconds_per_tick)
		if(source.get_blood_volume() <= JELLY_BLOOD_VOLUME_LOSE_NUTRITION)
			source.adjust_nutrition(-1.25 * seconds_per_tick)

// Extend the original Split Body / Swap Body actions to accept any /datum/species/jelly
/datum/action/innate/split_body/Activate()
	var/mob/living/carbon/human/H = owner
	if(!isjellyperson(H))
		return
	CHECK_DNA_AND_SPECIES(H)
	H.visible_message(
		span_notice("[owner] gains a look of concentration while standing perfectly still."),
		span_notice("You focus intently on moving your body while standing perfectly still..."),
	)

	ADD_TRAIT(src, TRAIT_NO_TRANSFORM, REF(src))

	if(do_after(owner, delay = 6 SECONDS, target = owner, timed_action_flags = IGNORE_HELD_ITEM))
		if(H.get_blood_volume() >= BLOOD_VOLUME_SLIME_SPLIT)
			make_dupe()
		else
			to_chat(H, span_warning("...but there is not enough of you to go around! You must attain more mass to split!"))
	else
		to_chat(H, span_warning("...but fail to stand perfectly still!"))

	REMOVE_TRAIT(src, TRAIT_NO_TRANSFORM, REF(src))

/datum/action/innate/split_body/make_dupe()
	if(isslimeperson(owner))
		return ..()
	var/mob/living/carbon/human/H = owner
	CHECK_DNA_AND_SPECIES(H)

	var/mob/living/carbon/human/spare = new /mob/living/carbon/human(H.loc)
	spare.underwear = "Nude"
	H.dna.copy_dna(spare.dna, COPY_DNA_SE|COPY_DNA_SPECIES|COPY_DNA_MUTATIONS)
	spare.dna.features[FEATURE_MUTANT_COLOR] = "#[pick("7F", "FF")][pick("7F", "FF")][pick("7F", "FF")]"
	spare.dna.update_uf_block(/datum/dna_block/feature/mutant_color)
	spare.real_name = spare.dna.real_name
	spare.name = spare.dna.real_name
	spare.updateappearance(mutcolor_update = TRUE)
	spare.Move(get_step(H.loc, pick(NORTH, SOUTH, EAST, WEST)))

	var/datum/component/nanites/owner_nanites = H.GetComponent(/datum/component/nanites)
	if(owner_nanites)
		owner_nanites.nanite_volume *= 0.5
		var/datum/component/nanites/spare_nanites = spare.AddComponent(/datum/component/nanites, owner_nanites.nanite_volume)
		spare_nanites.sync(spare, owner_nanites, TRUE, TRUE)

	H.set_blood_volume(H.get_blood_volume() * 0.45)
	REMOVE_TRAIT(H, TRAIT_NO_TRANSFORM, REF(src))

	var/datum/species/jelly/origin_datum = H.dna.species
	var/list/shared_bodies = origin_datum.get_split_bodies()
	shared_bodies |= spare
	origin_datum.set_split_bodies(shared_bodies)

	var/datum/species/jelly/spare_datum = spare.dna.species
	spare_datum.set_split_bodies(shared_bodies)

	H.transfer_quirk_datums(spare)
	H.mind.transfer_to(spare)
	spare.visible_message(
		span_warning("[H] distorts as a new body \"steps out\" of [H.p_them()]."),
		span_notice("...and after a moment of disorientation, you're beside yourself!"),
	)

/datum/action/innate/swap_body/Activate()
	if(!isjellyperson(owner))
		to_chat(owner, span_warning("You are not a jellyperson."))
		Remove(owner)
	else
		ui_interact(owner)

/datum/action/innate/swap_body/ui_data(mob/user)
	var/list/data = list()
	if(isslimeperson(owner))
		data = ..()
		return data
	var/mob/living/carbon/human/H = owner
	if(isjellyperson(H))
		var/datum/species/jelly/JS = H.dna.species
		var/list/shared_bodies = JS.get_split_bodies()
		data["bodies"] = list()

		for(var/mob/living/carbon/human/body as anything in shared_bodies)
			if(!body || QDELETED(body) || !isjellyperson(body))
				shared_bodies -= body
				continue

			var/occupied = (body == H) ? "owner" : ((body.mind?.active) ? "stranger" : "available")
			var/stat = "error"
			switch(body.stat)
				if(STABLE)
					stat = "Stable"
				if(SOFT_CRIT, HARD_CRIT)
					stat = "Critical"
				if(DEAD)
					stat = "Dead"

			var/button = "disabled"
			if(occupied == "owner")
				button = "selected"
			else if(occupied == "stranger")
				button = "danger"
			else if(can_swap(body))
				button = null

			data["bodies"] += list(list(
				"htmlcolor" = body.dna.features[FEATURE_MUTANT_COLOR],
				"area" = get_area_name(body, TRUE),
				"status" = stat,
				"exoticblood" = body.get_blood_volume(),
				"name" = body.name,
				"ref" = "[REF(body)]",
				"occupied" = occupied,
				"swap_button_state" = button,
				"swappable" = (occupied == "available") && can_swap(body),
			))

	return data

/datum/action/innate/swap_body/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(isslimeperson(owner))
		return ..()
	. = ..()
	if(.)
		return
	var/mob/living/carbon/human/H = owner
	if(!isjellyperson(H) || !H.mind?.active)
		return
	if(action == "swap")
		var/datum/species/jelly/JS = H.dna.species
		var/mob/living/carbon/human/selected = locate(params["ref"]) in JS.get_split_bodies()
		if(!can_swap(selected))
			return
		SStgui.close_uis(src)
		swap_to_dupe(H.mind, selected)

/datum/action/innate/swap_body/can_swap(mob/living/carbon/human/dupe)
	if(isslimeperson(owner))
		return ..()
	var/mob/living/carbon/human/H = owner
	if(!isjellyperson(H))
		return FALSE
	var/datum/species/jelly/JS = H.dna.species
	var/list/shared_bodies = JS.get_split_bodies()

	if(QDELETED(dupe) || !isjellyperson(dupe))
		shared_bodies -= dupe
		return FALSE
	if(dupe.stat == DEAD || IS_UNCONSCIOUS_OR_CRIT(dupe) || dupe.mind?.active || !(dupe in shared_bodies))
		return FALSE
	return TRUE

#undef JELLY_BLOOD_VOLUME_LOSE_NUTRITION
