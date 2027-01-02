// Lipstick/lips overlay fixes:
// - get_lips_overlays() offsets the lipstick overlay by the owner's height so it
//   tracks where average-height lips would be on scaled mobs.
// - apply_height_filter() seeds an empty filter list before deferring upstream,
//   preventing "cannot execute .remove filter()" when appearance.filters is null.

/obj/item/bodypart/head/get_lips_overlays(dropped)
	. = ..()
	var/mob/living/carbon/human/owner_human = owner
	if(istype(owner_human) && !dropped)
		for(var/image/lip_overlay as anything in .)
			owner_human.apply_height(lip_overlay, UPPER_BODY)
	return .

/mob/living/carbon/human/apply_height_filter(image/appearance)
	if(!length(appearance.filters))
		appearance.filters = list()
	return ..()