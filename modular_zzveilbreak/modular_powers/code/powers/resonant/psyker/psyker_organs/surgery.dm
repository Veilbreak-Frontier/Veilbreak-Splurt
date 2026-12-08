/*
	Mends damaged and destroyed psyker organs through the power of unstable mutagen. A lil bit toxic.
*/
/datum/surgery_operation/organ/repair/psyker_organ
	name = "mend psychic organ"
	desc = "Attempts to restore functionality to a damaged or destroyed Psyker's organ. Requires 5u of unstable mutagen."
	implements = list(/obj/item/reagent_containers = 100)
	time = 6.4 SECONDS
	required_organ_flag = ALL
	repeatable = TRUE
	preop_sound = 'sound/effects/chemistry/catalyst.ogg'
	success_sound = 'sound/effects/chemistry/saturnx_fade.ogg'
	failure_sound = 'sound/effects/chemistry/saturnx_fade.ogg'

/datum/surgery_operation/organ/repair/psyker_organ/state_check(obj/item/organ/organ)
	if(!istype(organ, /obj/item/organ/resonant/psyker))
		return FALSE
	return organ.damage > 0

/datum/surgery_operation/organ/repair/psyker_organ/tool_check(obj/item/tool)
	return tool.reagents?.has_reagent(/datum/reagent/toxin/mutagen, 5)

/datum/surgery_operation/organ/repair/psyker_organ/on_preop(obj/item/organ/organ, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/mob/living/carbon/patient = organ.owner
	display_results(
		surgeon,
		patient,
		span_notice("You begin to bathe [patient]'s psyker organ in unstable mutagen..."),
		span_notice("[surgeon] begins applying unstable mutagen to [patient]'s exposed psyker organ."),
		span_notice("[surgeon] begins treating something deep inside [patient]'s chest."),
	)
	display_pain(patient, "You feel something swell and push against your organs!")

/datum/surgery_operation/organ/repair/psyker_organ/on_success(obj/item/organ/organ, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/mob/living/carbon/patient = organ.owner
	if(!tool.reagents?.remove_reagent(/datum/reagent/toxin/mutagen, 5))
		to_chat(surgeon, span_warning("[tool] does not have enough unstable mutagen left!"))
		return FALSE

	organ.set_organ_damage(0)
	patient?.apply_damage(10, TOX)

	display_results(
		surgeon,
		patient,
		span_notice("You restore [patient]'s psyker organ with the mutagen treatment."),
		span_notice("[surgeon] restores [patient]'s psyker organ with a measured mutagen treatment."),
		span_notice("[surgeon] finishes treating an exposed organ in [patient]'s chest."),
	)
	display_pain(patient, "A sharp pain spikes in your chest, before receding into nothingness.")
	return TRUE

/datum/surgery_operation/organ/repair/psyker_organ/on_failure(obj/item/organ/organ, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/mob/living/carbon/patient = organ.owner
	organ.apply_organ_damage(10)

	if(patient)
		var/list/chest_organs = patient.get_organs_for_zone(BODY_ZONE_CHEST)
		for(var/obj/item/organ/chest_organ as anything in chest_organs)
			if(chest_organ == organ)
				continue
			chest_organ.apply_organ_damage(rand(1, 30))
		patient.apply_damage(25, TOX)
		tool.reagents?.trans_to(patient, 5, target_id = /datum/reagent/toxin/mutagen, transferred_by = surgeon, methods = INJECT)

	display_results(
		surgeon,
		patient,
		span_warning("You misapply the mutagen, causing [patient]'s chest organs to twist and mutate!"),
		span_warning("[surgeon] misapplies the mutagen, causing [patient]'s chest organs to twist and mutate!"),
		span_warning("[surgeon] botches a delicate treatment inside [patient]'s chest!"),
	)
	display_pain(patient, "You feel your organs writhe and mutate inside your chest!")
	return FALSE
