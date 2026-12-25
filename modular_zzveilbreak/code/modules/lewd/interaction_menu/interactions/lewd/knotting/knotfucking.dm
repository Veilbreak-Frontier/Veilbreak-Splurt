// VEILBREAK OVERRIDES - CORRECTED ANAL KNOTFUCK DIRECTIONS
/datum/interaction/lewd/knotting/knotfucking/knotfuck_anus
	cum_target = list(CLIMAX_POSITION_USER = ORGAN_SLOT_ANUS, CLIMAX_POSITION_TARGET = ORGAN_SLOT_PENIS)

/datum/interaction/lewd/knotting/knotfucking/knotfuck_nipple/knot_try(mob/living/user, mob/living/target, position, knotfucking)
	if(istype(target) && custom_slot && !(custom_slot in target.knotted_parts))
		LAZYSET(target.knotted_parts, custom_slot, null)
	return ..()
