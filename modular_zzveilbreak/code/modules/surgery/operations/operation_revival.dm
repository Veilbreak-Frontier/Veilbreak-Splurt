// Veilbreak Implement Start
// Superseded by /datum/surgery_operation/basic/revive_synth so there is no duplicate reboot surgery
/datum/surgery_operation/basic/revival/mechanic
	required_bodytype = NONE

/datum/surgery_operation/basic/revive_synth
	operation_flags = OPERATION_MORBID | OPERATION_NOTABLE | OPERATION_MECHANIC
	target_zone = BODY_ZONE_CHEST
	required_biotype = MOB_ROBOTIC
	required_bodytype = BODYTYPE_ROBOTIC | BODYTYPE_SYNTHETIC | BODYTYPE_NANO

/datum/surgery_operation/basic/revive_synth/brain_check(obj/item/organ/brain/brain)
	return IS_ROBOTIC_ORGAN(brain) || istype(brain, /obj/item/organ/brain/synth)

/datum/surgery_operation/basic/revive_synth/mob_check(mob/living/patient)
	return !!(patient.mob_biotypes & MOB_ROBOTIC)

/datum/surgery_operation/basic/revive_synth/on_preop(mob/living/patient, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/obj/item/organ/brain/synth_brain = patient.get_organ_slot(ORGAN_SLOT_BRAIN)
	var/brain_type = synth_brain?.name || "posibrain"
	display_results(
		surgeon,
		patient,
		span_notice("You begin to force a reboot in [patient]'s [brain_type]..."),
		span_notice("[surgeon] begins to force a reboot in [patient]'s [brain_type]."),
		span_notice("[surgeon] begins to force a reboot in [patient]'s [brain_type]."),
	)
	patient.notify_revival("Someone is trying to reboot your [brain_type].", source = patient)

/datum/surgery_operation/basic/revive_synth/on_success(mob/living/patient, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/obj/item/organ/brain/synth_brain = patient.get_organ_slot(ORGAN_SLOT_BRAIN)
	var/brain_type = synth_brain?.name || "posibrain"
	display_results(
		surgeon,
		patient,
		span_notice("You successfully shock [patient]'s [brain_type] with [tool]..."),
		span_notice("[surgeon] sends a powerful shock to [patient]'s [brain_type] with [tool]..."),
		span_notice("[surgeon] sends a powerful shock to [patient]'s [brain_type]..."),
	)
	patient.grab_ghost()
	if(iscarbon(patient))
		var/mob/living/carbon/carbon_patient = patient
		carbon_patient.set_heartattack(FALSE)
	if(!patient.revive())
		on_no_revive(surgeon, patient)
		return

	on_revived(surgeon, patient)

/datum/surgery_operation/basic/revive_synth/on_failure(mob/living/patient, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/obj/item/organ/brain/synth_brain = patient.get_organ_slot(ORGAN_SLOT_BRAIN)
	var/brain_type = synth_brain?.name || "posibrain"
	display_results(
		surgeon,
		patient,
		span_warning("You shock [patient]'s [brain_type] with [tool], but [patient.p_they()] don't react."),
		span_warning("[surgeon] shocks [patient]'s [brain_type] with [tool], but [patient.p_they()] don't react."),
		span_warning("[surgeon] shocks [patient]'s [brain_type] with [tool], but [patient.p_they()] don't react."),
	)
// Veilbreak Implement End
