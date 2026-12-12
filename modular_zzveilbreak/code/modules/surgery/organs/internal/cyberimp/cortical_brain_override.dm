// Fixes Cortically-Augmented Brain across Organics, Holosynths, Proteans, and Synthetics.
// Adds missing ID unequip handling and preserves Protean, Holosynth, and Synth primary cores via a non-displacing cortical module.

#define ORGAN_SLOT_BRAIN_PDA "brain_pda"

/datum/augment_item/organ/brain/cortical
	allowed_biotypes = MOB_ORGANIC | MOB_ROBOTIC

/datum/augment_item/organ/brain/cortical/apply(mob/living/carbon/human/human_holder, character_setup = FALSE, datum/preferences/prefs)
	if(character_setup)
		return
	var/obj/item/organ/brain/old_brain = human_holder.get_organ_slot(ORGAN_SLOT_BRAIN)
	if(isprotean(human_holder) || HAS_TRAIT(human_holder, TRAIT_HOLOSYNTH) || istype(old_brain, /obj/item/organ/brain/protean) || istype(old_brain, /obj/item/organ/brain/synth))
		if(istype(old_brain, /obj/item/organ/brain/synth))
			var/obj/item/organ/brain/synth/synth_brain = old_brain
			if(synth_brain.internal_computer)
				return
		var/obj/item/organ/brain/cybernetic/cortical/module/persocom_module = new()
		if(isprotean(human_holder))
			persocom_module.organ_flags |= ORGAN_NANOMACHINE
		persocom_module.Insert(human_holder, special = TRUE, movement_flags = DELETE_IF_REPLACED)
		return
	return ..()

/obj/item/organ/brain/cybernetic/cortical/on_mob_insert(mob/living/carbon/human/brain_owner, special, movement_flags)
	. = ..()
	if(istype(brain_owner))
		RegisterSignal(brain_owner, COMSIG_HUMAN_UNEQUIPPED_ITEM, PROC_REF(on_unequip_signal))

/obj/item/organ/brain/cybernetic/cortical/on_mob_remove(mob/living/carbon/human/brain_owner, special)
	. = ..()
	if(istype(brain_owner))
		UnregisterSignal(brain_owner, COMSIG_HUMAN_UNEQUIPPED_ITEM)

/obj/item/organ/brain/cybernetic/cortical/proc/on_unequip_signal(datum/source, obj/item/dropped_item, force, new_location)
	SIGNAL_HANDLER
	if(!isnull(internal_computer) && isnull(owner?.get_item_by_slot(ITEM_SLOT_ID)))
		internal_computer.handle_id_slot(owner)

/obj/item/organ/brain/cybernetic/cortical/module
	name = "cortical persocom module"
	desc = "A miniaturized persocom transceiver integrated alongside a synthetic or nanite core, providing an internal PDA without displacing the primary core."
	zone = BODY_ZONE_CHEST
	slot = ORGAN_SLOT_BRAIN_PDA
	organ_flags = ORGAN_ROBOTIC | ORGAN_PROMINENT

/obj/item/organ/brain/cybernetic/cortical/module/on_mob_insert(mob/living/carbon/human/brain_owner, special, movement_flags)
	if(istype(brain_owner))
		suicided = brain_owner.suicided
	return ..()

/obj/item/organ/brain/cybernetic/cortical/module/emp_act(severity)
	if(emp_proof)
		return EMP_PROTECT_SELF
	if(owner && owner.stat != DEAD)
		to_chat(owner, span_warning("Your cortical persocom module glitches briefly from the electromagnetic pulse!"))
	return EMP_PROTECT_SELF

#undef ORGAN_SLOT_BRAIN_PDA
