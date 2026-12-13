// VEILBREAK OVERRIDES - SMART CLOTHING AIRFLOW, PASSIVE DRIPPING, AND FLUID LEAKAGE REGISTRY
// Ensures genital organs start SSprocessing when filled so passive dripping ticks until empty,
// and evaluates loose garments / bottomless leakage on both the climaxing actor and recipient.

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

/obj/item/organ/genital/Initialize(mapload)
	. = ..()
	if(reagents && (istype(src, /obj/item/organ/genital/vagina) || istype(src, /obj/item/organ/genital/anus)))
		RegisterSignal(reagents, COMSIG_REAGENTS_HOLDER_UPDATED, PROC_REF(veilbreak_on_genital_reagents_updated))

/obj/item/organ/genital/proc/veilbreak_on_genital_reagents_updated(datum/reagents/holder)
	SIGNAL_HANDLER
	if(holder?.total_volume > 0 && ishuman(owner))
		START_PROCESSING(SSprocessing, src)

/datum/interaction/lewd/portal/post_climax(mob/living/carbon/human/cumming, mob/living/carbon/human/came_in, position)
	..()

	if(istype(cumming) && veilbreak_has_loose_lower_garments(cumming))
		var/turf/cumming_turf = get_turf(cumming)
		if(cumming_turf)
			var/obj/item/organ/genital/vagina/cumming_vag = cumming.get_organ_slot(ORGAN_SLOT_VAGINA)
			if(cumming_vag?.reagents)
				if(HAS_TRAIT(cumming, TRAIT_MESSY))
					var/datum/reagents/R = new(cumming_vag.internal_fluid_maximum)
					R.add_reagent(initial(cumming_vag.internal_fluid_datum), cumming_vag.reagents.total_volume)
					cumming_turf.add_liquid_from_reagents(R, FALSE, 1)
					qdel(R)
				else
					cumming.add_cum_splatter_floor(cumming_turf, female = TRUE, cum_reagent = cumming_vag.internal_fluid_datum)

	if(istype(came_in))
		var/obj/item/organ/genital/vagina/target_vag = came_in.get_organ_slot(ORGAN_SLOT_VAGINA)
		if(target_vag?.reagents?.total_volume > 0)
			START_PROCESSING(SSprocessing, target_vag)
		var/obj/item/organ/genital/anus/target_anus = came_in.get_organ_slot(ORGAN_SLOT_ANUS)
		if(target_anus?.reagents?.total_volume > 0)
			START_PROCESSING(SSprocessing, target_anus)

		if(veilbreak_has_loose_lower_garments(came_in))
			var/turf/recipient_turf = get_turf(came_in)
			if(recipient_turf)
				var/obj/item/organ/genital/filled_organ = (target_vag?.reagents?.total_volume > 0) ? target_vag : target_anus
				if(filled_organ)
					var/datum/reagent/top_reagent = filled_organ.reagents.get_master_reagent()
					var/reagent_type = top_reagent ? top_reagent.type : /datum/reagent/consumable/cum
					came_in.add_cum_splatter_floor(recipient_turf, cum_reagent = reagent_type)

/obj/item/organ/genital/process(seconds_per_tick)
	if(!ishuman(owner) || !reagents || !reagents.total_volume)
		STOP_PROCESSING(SSprocessing, src)
		return
	if(!istype(src, /obj/item/organ/genital/vagina) && !istype(src, /obj/item/organ/genital/anus))
		STOP_PROCESSING(SSprocessing, src)
		return
	var/mob/living/carbon/human/human_owner = owner
	if(veilbreak_has_loose_lower_garments(human_owner))
		var/drip_volume = min(0.2 * (seconds_per_tick / 2), reagents.total_volume)
		var/turf/T = get_turf(human_owner)
		if(T && drip_volume > 0)
			var/datum/reagent/top_reagent = reagents.get_master_reagent()
			var/reagent_type = top_reagent ? top_reagent.type : src.internal_fluid_datum
			if(!(locate(/obj/effect/decal/cleanable/cum) in T))
				human_owner.add_cum_splatter_floor(T, female = istype(src, /obj/item/organ/genital/vagina), cum_reagent = reagent_type)
				var/obj/effect/decal/cleanable/cum/stain = locate(/obj/effect/decal/cleanable/cum) in T
				if(stain && top_reagent?.color && top_reagent.color != initial(top_reagent.color))
					stain.color = top_reagent.color
			var/datum/reagents/LeakR = new(drip_volume)
			reagents.trans_to(LeakR, drip_volume)
			T.add_liquid_from_reagents(LeakR, FALSE, 1)
			qdel(LeakR)
	if(!reagents.total_volume)
		STOP_PROCESSING(SSprocessing, src)
