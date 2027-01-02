// Overrides get_lips_overlays to offset the lipstick overlay by the owner's
// height so it tracks where the average-height lips would be on scaled mobs.

/obj/item/bodypart/head/get_lips_overlays(dropped)
	. = ..()
	var/mob/living/carbon/human/owner_human = owner
	if(istype(owner_human) && !dropped)
		for(var/image/lip_overlay as anything in .)
			owner_human.apply_height(lip_overlay, UPPER_BODY)
	return .