/obj/item/organ/ears
	bodypart_overlay = /datum/bodypart_overlay/mutant/ears
	overrides_sprite_datum_organ_type = TRUE

/obj/item/organ/ears/cybernetic
	bodypart_overlay = /datum/bodypart_overlay/mutant/ears
	sprite_accessory_override = null
	overrides_sprite_datum_organ_type = TRUE

/obj/item/organ/ears/cat/cybernetic
	bodypart_overlay = /datum/bodypart_overlay/mutant/ears
	sprite_accessory_override = null
	overrides_sprite_datum_organ_type = TRUE

/obj/item/organ/ears/cat/cybernetic/whisper
	bodypart_overlay = /datum/bodypart_overlay/mutant/ears

/obj/item/organ/ears/cat/cybernetic/xray
	bodypart_overlay = /datum/bodypart_overlay/mutant/ears

/datum/bodypart_overlay/mutant/ears/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	var/mob/living/carbon/human/ear_owner = owner || bodypart_owner?.owner
	if(ismonkey(ear_owner) || ear_owner?.dna?.species?.remove_features)
		return FALSE
	return ..()
