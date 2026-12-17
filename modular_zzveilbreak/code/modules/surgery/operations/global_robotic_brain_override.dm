// Veilbreak Implement Start
/datum/surgery_operation/New()
	. = ..()

	if(istype(src, /datum/surgery_operation/organ))
		var/datum/surgery_operation/organ/O = src
		if(O.target_type == /obj/item/organ/brain)
			if(findtext("[O.type]", "mechanic"))
				if("target_zone" in O.vars)
					O.vars["target_zone"] = BODY_ZONE_CHEST
// Veilbreak Implement End
