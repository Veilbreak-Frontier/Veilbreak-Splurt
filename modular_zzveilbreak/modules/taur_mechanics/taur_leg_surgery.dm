// Ensures taur legs match the owner's organic or synthetic bodytype and removes BODYPART_UNREMOVABLE.
// Allows taur legs to be amputated or treated for infections and hides the taur sprite when a leg is missing.
/obj/item/bodypart/leg/right/taur
	bodypart_flags = NONE
	can_be_surgically_removed = TRUE

/obj/item/bodypart/leg/left/taur
	bodypart_flags = NONE
	can_be_surgically_removed = TRUE

/obj/item/bodypart/leg/right/synth/taur
	bodypart_flags = BODYPART_UNHUSKABLE
	can_be_surgically_removed = TRUE

/obj/item/bodypart/leg/left/synth/taur
	bodypart_flags = BODYPART_UNHUSKABLE
	can_be_surgically_removed = TRUE

/obj/item/organ/taur_body/on_mob_insert(mob/living/carbon/receiver, special, movement_flags)
	var/datum/preferences/prefs = receiver.client?.prefs
	var/use_synthetic_taur = prefs ? prefs.read_preference(/datum/preference/toggle/synthetic_taur) : FALSE
	if((organ_flags & ORGAN_ROBOTIC) || use_synthetic_taur || issynthetic(receiver) || (receiver.mob_biotypes & MOB_ROBOTIC))
		organ_flags &= ~ORGAN_ORGANIC
		organ_flags |= ORGAN_ROBOTIC
	else
		organ_flags &= ~ORGAN_ROBOTIC
		organ_flags |= ORGAN_ORGANIC
	. = ..()
	RegisterSignal(receiver, COMSIG_CARBON_REMOVE_LIMB, PROC_REF(veil_on_limb_changed), override = TRUE)
	RegisterSignal(receiver, COMSIG_CARBON_ATTACH_LIMB, PROC_REF(veil_on_limb_changed), override = TRUE)
	veil_update_taur_leg_visibility(receiver)

/obj/item/organ/taur_body/on_mob_remove(mob/living/carbon/organ_owner, special, movement_flags)
	UnregisterSignal(organ_owner, list(COMSIG_CARBON_REMOVE_LIMB, COMSIG_CARBON_ATTACH_LIMB))
	hide_self = FALSE
	return ..()

/obj/item/organ/taur_body/proc/veil_on_limb_changed(mob/living/carbon/source, obj/item/bodypart/limb, special)
	SIGNAL_HANDLER
	if(limb.body_zone != BODY_ZONE_L_LEG && limb.body_zone != BODY_ZONE_R_LEG)
		return
	veil_update_taur_leg_visibility(source)

/obj/item/organ/taur_body/proc/veil_update_taur_leg_visibility(mob/living/carbon/source)
	var/obj/item/bodypart/left_leg = source.get_bodypart(BODY_ZONE_L_LEG)
	var/obj/item/bodypart/right_leg = source.get_bodypart(BODY_ZONE_R_LEG)
	var/should_hide = !(left_leg && right_leg && (left_leg.bodytype & BODYTYPE_TAUR) && (right_leg.bodytype & BODYTYPE_TAUR))
	if(hide_self == should_hide)
		return
	hide_self = should_hide
	source.update_body_parts()
