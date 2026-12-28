// VEILBREAK OVERRIDES - FOREIGN SEMEN DRIPPING (>10u), CONTENT PREFS TOGGLE, AND POST-CLIMAX LEAKAGE
// Only drips when the wearer has >10u of someone else's semen inside their vagina/anus and has Cum Dripping enabled in Content Prefs.

/datum/preference/toggle/erp/cum_dripping
	savefile_key = "cum_dripping_pref"
	default_value = TRUE

/datum/preference/toggle/erp/cum_dripping/apply_to_client(client/client, value)
	return TRUE

/datum/preference/toggle/erp/cum_dripping/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return

/datum/component/interactable/New(...)
	. = ..()
	preference_paths["cum_dripping_pref"] = /datum/preference/toggle/erp/cum_dripping

/proc/veilbreak_has_loose_lower_garments(mob/living/carbon/human/H)
	if(!istype(H))
		return FALSE
	if(H.is_bottomless())
		return TRUE
	var/obj/item/clothing/under/U = H.w_uniform
	var/obj/item/clothing/suit/S = H.wear_suit
	if(U && !istype(U, /obj/item/clothing/sextoy))
		if(!(U.body_parts_covered & LEGS))
			return TRUE
		if(findtext(U.name, "skirt") || findtext(U.name, "dress") || findtext(U.name, "kilt") || findtext(U.name, "gown") || findtext(U.name, "kimono") || findtext(U.name, "qipao"))
			return TRUE
	if(S && !istype(S, /obj/item/clothing/sextoy))
		if(!(S.body_parts_covered & LEGS))
			return TRUE
		if(findtext(S.name, "skirt") || findtext(S.name, "dress") || findtext(S.name, "cloak") || findtext(S.name, "gown") || findtext(S.name, "kimono"))
			return TRUE
	return FALSE

/proc/veilbreak_allows_cum_dripping(mob/living/carbon/human/H)
	if(!istype(H))
		return FALSE
	if(H.client?.prefs)
		return !!H.client.prefs.read_preference(/datum/preference/toggle/erp/cum_dripping)
	return TRUE

/obj/item/organ/genital
	var/foreign_cum_volume = 0
	var/foreign_cum_type = /datum/reagent/consumable/cum
	var/foreign_cum_color = null
	var/foreign_cum_glow = FALSE

/obj/item/organ/genital/proc/record_foreign_cum(mob/living/carbon/human/donor, amount)
	if(!istype(donor) || amount <= 0)
		return
	var/obj/item/organ/genital/testicles/donor_testes = donor.get_organ_slot(ORGAN_SLOT_TESTICLES)
	var/datum/reagent/donor_reagent = donor_testes?.reagents?.get_master_reagent()
	foreign_cum_type = donor_reagent ? donor_reagent.type : (donor_testes?.internal_fluid_datum || /datum/reagent/consumable/cum)
	var/custom_color = donor.get_custom_fluid_color()
	if(custom_color)
		foreign_cum_color = custom_color
	else if(donor_reagent?.color && donor_reagent.color != initial(donor_reagent.color))
		foreign_cum_color = donor_reagent.color
	else
		foreign_cum_color = null
	foreign_cum_glow = donor.has_custom_fluid_glow()
	foreign_cum_volume = min(foreign_cum_volume + amount, internal_fluid_maximum || 100)
	if(reagents && reagents.total_volume < foreign_cum_volume)
		reagents.add_reagent(foreign_cum_type, foreign_cum_volume - reagents.total_volume)
	if(foreign_cum_volume > 10 && ishuman(owner))
		START_PROCESSING(SSprocessing, src)

/datum/interaction/lewd/post_climax(mob/living/cumming, mob/living/came_in, position)
	. = ..()
	if(!ishuman(cumming) || !ishuman(came_in) || cumming == came_in)
		return
	var/mob/living/carbon/human/donor = cumming
	var/mob/living/carbon/human/recipient = came_in
	var/obj/item/organ/genital/testicles/donor_testes = donor.get_organ_slot(ORGAN_SLOT_TESTICLES)
	var/amount = donor_testes?.cumshot_size || 0
	if(amount <= 0)
		return
	var/target_slot = cum_target?[position]
	if(target_slot == ORGAN_SLOT_VAGINA || target_slot == ORGAN_SLOT_ANUS)
		var/obj/item/organ/genital/target_organ = recipient.get_organ_slot(target_slot)
		target_organ?.record_foreign_cum(donor, amount)

/datum/interaction/lewd/portal/post_climax(mob/living/carbon/human/cumming, mob/living/carbon/human/came_in, position)
	..()
	if(!istype(came_in) || !veilbreak_allows_cum_dripping(came_in))
		return
	var/obj/item/organ/genital/vagina/target_vag = came_in.get_organ_slot(ORGAN_SLOT_VAGINA)
	var/obj/item/organ/genital/anus/target_anus = came_in.get_organ_slot(ORGAN_SLOT_ANUS)
	var/obj/item/organ/genital/filled_organ = null
	if(target_vag?.foreign_cum_volume > 10 && target_vag?.reagents?.total_volume > 10)
		filled_organ = target_vag
	else if(target_anus?.foreign_cum_volume > 10 && target_anus?.reagents?.total_volume > 10)
		filled_organ = target_anus

	if(filled_organ && veilbreak_has_loose_lower_garments(came_in))
		var/turf/recipient_turf = get_turf(came_in)
		if(recipient_turf)
			var/reagent_type = filled_organ.foreign_cum_type || /datum/reagent/consumable/cum
			came_in.add_cum_splatter_floor(recipient_turf, cum_reagent = reagent_type)
			var/obj/effect/decal/cleanable/cum/stain = locate(/obj/effect/decal/cleanable/cum) in recipient_turf
			if(stain)
				if(filled_organ.foreign_cum_color)
					stain.color = filled_organ.foreign_cum_color
				if(filled_organ.foreign_cum_glow)
					stain.emissive_alpha = 200
					stain.update_appearance()

/obj/item/organ/genital/process(seconds_per_tick)
	if(!ishuman(owner) || !reagents || reagents.total_volume <= 10 || foreign_cum_volume <= 10)
		if(reagents && reagents.total_volume < foreign_cum_volume)
			foreign_cum_volume = reagents.total_volume
		STOP_PROCESSING(SSprocessing, src)
		return
	if(!istype(src, /obj/item/organ/genital/vagina) && !istype(src, /obj/item/organ/genital/anus))
		STOP_PROCESSING(SSprocessing, src)
		return
	var/mob/living/carbon/human/human_owner = owner
	if(!veilbreak_allows_cum_dripping(human_owner))
		return
	if(veilbreak_has_loose_lower_garments(human_owner))
		var/excess_foreign = min(foreign_cum_volume - 10, reagents.total_volume - 10)
		var/drip_volume = min(0.2 * (seconds_per_tick / 2), excess_foreign)
		var/turf/T = get_turf(human_owner)
		if(T && drip_volume > 0)
			var/reagent_type = foreign_cum_type || /datum/reagent/consumable/cum
			if(!(locate(/obj/effect/decal/cleanable/cum) in T))
				human_owner.add_cum_splatter_floor(T, female = istype(src, /obj/item/organ/genital/vagina), cum_reagent = reagent_type)
				var/obj/effect/decal/cleanable/cum/stain = locate(/obj/effect/decal/cleanable/cum) in T
				if(stain)
					if(foreign_cum_color)
						stain.color = foreign_cum_color
					if(foreign_cum_glow)
						stain.emissive_alpha = 200
						stain.update_appearance()
			var/datum/reagents/LeakR = new(drip_volume)
			reagents.trans_to(LeakR, drip_volume)
			foreign_cum_volume = max(0, foreign_cum_volume - drip_volume)
			T.add_liquid_from_reagents(LeakR, FALSE, 1)
			if(T.liquids)
				if(foreign_cum_color)
					T.liquids.custom_fluid_color = foreign_cum_color
					T.liquids.set_reagent_color_for_liquid()
				if(foreign_cum_glow)
					T.liquids.custom_fluid_glow = TRUE
					T.liquids.update_appearance()
			qdel(LeakR)
	if(reagents.total_volume <= 10 || foreign_cum_volume <= 10)
		STOP_PROCESSING(SSprocessing, src)
