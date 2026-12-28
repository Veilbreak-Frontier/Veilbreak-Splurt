// Static fluid capacities (testicles/vagina = 50u, breasts = 400u) with organ size
// scaling replenishment rate rather than maximum volume.

/obj/item/organ/genital/breasts
	internal_fluid_maximum = 400

/obj/item/organ/genital/breasts/build_from_dna(datum/dna/DNA, associated_key)
	. = ..()
	internal_fluid_maximum = 400
	reagents?.maximum_volume = 400

/obj/item/organ/genital/testicles
	internal_fluid_maximum = 50

/obj/item/organ/genital/testicles/build_from_dna(datum/dna/DNA, associated_key)
	. = ..()
	internal_fluid_maximum = 50
	reagents?.maximum_volume = 50
	reagents?.clear_reagents()
	reagents?.add_reagent(internal_fluid_datum, 50)

/obj/item/organ/genital/vagina
	internal_fluid_maximum = 50

/obj/item/organ/genital/vagina/build_from_dna(datum/dna/DNA, associated_key)
	. = ..()
	internal_fluid_maximum = 50
	reagents?.maximum_volume = 50

/datum/status_effect/body_fluid_regen/breasts/tick(seconds_between_ticks)
	var/mob/living/carbon/human/affected_human = owner
	if(owner.stat >= DEAD || !owner.client?.prefs?.read_preference(/datum/preference/toggle/erp) || !istype(affected_human))
		return FALSE

	var/obj/item/organ/genital/breasts/breasts = owner.get_organ_slot(ORGAN_SLOT_BREASTS)
	if(!istype(breasts) || !breasts.lactates)
		owner.remove_status_effect(/datum/status_effect/body_fluid_regen/breasts)
		return FALSE

	if(breasts.reagents.total_volume < breasts.reagents.maximum_volume)
		var/size_mult = max(affected_human.dna?.features?["breasts_size"] || 1, 0.5)
		var/regen = (breasts.reagents.maximum_volume / 600) * 5 * size_mult
		var/free_space = breasts.reagents.maximum_volume - breasts.reagents.total_volume
		if(regen > free_space)
			regen = free_space
		breasts.reagents.add_reagent(breasts.internal_fluid_datum, regen)
		breasts.apply_owner_custom_fluid_traits()

/datum/status_effect/body_fluid_regen/testes/tick(seconds_between_ticks)
	var/mob/living/carbon/human/affected_human = owner
	if(owner.stat >= DEAD || !owner.client?.prefs?.read_preference(/datum/preference/toggle/erp) || !istype(affected_human))
		return FALSE

	var/obj/item/organ/genital/testicles/testes = owner.get_organ_slot(ORGAN_SLOT_TESTICLES)
	if(!istype(testes))
		owner.remove_status_effect(/datum/status_effect/body_fluid_regen/testes)
		return FALSE

	if(testes.reagents.total_volume < testes.reagents.maximum_volume)
		var/size_mult = max(affected_human.dna?.features?["balls_size"] || 1, 0.5)
		var/regen = (testes.reagents.maximum_volume / 600) * 5 * size_mult
		testes.reagents.add_reagent(testes.internal_fluid_datum, regen)
		testes.apply_owner_custom_fluid_traits()

/datum/status_effect/body_fluid_regen/vagina/tick(seconds_between_ticks)
	var/mob/living/carbon/human/affected_human = owner
	if(owner.stat >= DEAD || !owner.client?.prefs?.read_preference(/datum/preference/toggle/erp) || !istype(affected_human))
		return FALSE

	var/obj/item/organ/genital/vagina/vagina = owner.get_organ_slot(ORGAN_SLOT_VAGINA)
	if(!istype(vagina))
		owner.remove_status_effect(/datum/status_effect/body_fluid_regen/vagina)
		return FALSE

	if(affected_human.arousal > AROUSAL_LOW)
		var/size_mult = max(affected_human.dna?.features?["vagina_size"] || affected_human.dna?.features?["clit_size"] || 1, 0.5)
		var/regen = (vagina.reagents.maximum_volume / 600) * 5 * size_mult
		vagina.reagents.add_reagent(vagina.internal_fluid_datum, regen)
		vagina.apply_owner_custom_fluid_traits()
	else
		vagina.reagents.remove_reagent(vagina.internal_fluid_datum, -0.05)
