// Tiered purchasable Multiple Arms quirks with scaling quirk point costs (4 / 6 / 8).
// Moths automatically receive 1 extra pair for free unless they purchase a higher tier.
/datum/quirk/multiple_arms
	abstract_type = /datum/quirk/multiple_arms
	name = "Multiple Arms"
	desc = "Grants extra pairs of usable limbs."
	icon = FA_ICON_HAND_LIZARD
	var/extra_pairs = 1
	var/list/veil_limb_refs = list()
	var/veil_species_granted = FALSE

/datum/quirk/multiple_arms/add_to_holder(mob/living/new_holder, quirk_transfer = FALSE, client/client_source, announce = TRUE)
	if(ishuman(new_holder))
		var/mob/living/carbon/human/human_holder = new_holder
		for(var/datum/quirk/multiple_arms/existing in human_holder.quirks)
			if(existing == src)
				continue
			if(existing.extra_pairs >= extra_pairs)
				qdel(src)
				return FALSE
			human_holder.remove_quirk(existing.type)
	return ..()

/datum/quirk/multiple_arms/add_unique(client/client_source)
	var/mob/living/carbon/human/human_holder = quirk_holder
	if(!istype(human_holder))
		return

	var/total_hands = 2 + (extra_pairs * 2)
	if(human_holder.hand_bodyparts.len < total_hands)
		human_holder.hand_bodyparts.len = total_hands

	var/obj/item/bodypart/arm/left_arm_type = human_holder.dna?.species?.bodypart_overrides?[BODY_ZONE_L_ARM] || /obj/item/bodypart/arm/left
	var/obj/item/bodypart/arm/right_arm_type = human_holder.dna?.species?.bodypart_overrides?[BODY_ZONE_R_ARM] || /obj/item/bodypart/arm/right

	for(var/pair_idx in 1 to extra_pairs)
		var/obj/item/bodypart/arm/extra_left = new left_arm_type()
		extra_left.held_index = initial(extra_left.held_index) + (pair_idx * 2)
		extra_left.body_zone = null
		extra_left.try_attach_limb(human_holder, TRUE)
		human_holder.hand_bodyparts[extra_left.held_index] = extra_left
		veil_limb_refs += WEAKREF(extra_left)

		var/obj/item/bodypart/arm/extra_right = new right_arm_type()
		extra_right.held_index = initial(extra_right.held_index) + (pair_idx * 2)
		extra_right.body_zone = null
		extra_right.try_attach_limb(human_holder, TRUE)
		human_holder.hand_bodyparts[extra_right.held_index] = extra_right
		veil_limb_refs += WEAKREF(extra_right)

	veil_sync_hands()

/datum/quirk/multiple_arms/post_add()
	. = ..()
	veil_sync_hands()

/datum/quirk/multiple_arms/proc/veil_sync_hands()
	var/mob/living/carbon/human/human_holder = quirk_holder
	if(!istype(human_holder))
		return

	var/total_hands = 2 + (extra_pairs * 2)
	if(human_holder.hand_bodyparts.len < total_hands)
		human_holder.hand_bodyparts.len = total_hands
	for(var/datum/weakref/arm_ref as anything in veil_limb_refs)
		var/obj/item/bodypart/arm/extra_arm = arm_ref.resolve()
		if(extra_arm && extra_arm.held_index >= 1 && extra_arm.held_index <= human_holder.hand_bodyparts.len)
			human_holder.hand_bodyparts[extra_arm.held_index] = extra_arm

	human_holder.set_num_hands(total_hands)
	human_holder.set_usable_hands(total_hands)
	human_holder.change_number_of_hands(total_hands)
	if(human_holder.hud_used)
		human_holder.hud_used.build_hand_slots(update_hud = TRUE)
		human_holder.hud_used.update_locked_slots()
		human_holder.hud_used.show_hud(human_holder.hud_used.hud_version)
	human_holder.regenerate_icons()

/datum/quirk/multiple_arms/remove()
	var/mob/living/carbon/human/human_holder = quirk_holder
	for(var/datum/weakref/arm_ref as anything in veil_limb_refs)
		var/obj/item/bodypart/arm/extra_arm = arm_ref.resolve()
		if(extra_arm)
			if(istype(human_holder) && extra_arm.held_index >= 1 && extra_arm.held_index <= human_holder.hand_bodyparts.len)
				human_holder.hand_bodyparts[extra_arm.held_index] = null
			extra_arm.drop_limb(special = TRUE, move_to_floor = FALSE)
			qdel(extra_arm)
	veil_limb_refs.Cut()

	if(istype(human_holder))
		human_holder.hand_bodyparts.len = 2
		human_holder.set_num_hands(2)
		human_holder.set_usable_hands(2)
		human_holder.change_number_of_hands(2)
		if(human_holder.hud_used)
			human_holder.hud_used.build_hand_slots(update_hud = TRUE)
			human_holder.hud_used.update_locked_slots()
			human_holder.hud_used.show_hud(human_holder.hud_used.hud_version)
		human_holder.regenerate_icons()

/datum/quirk/multiple_arms/one_pair
	name = "Multiple Arms (1 Pair)"
	desc = "Grants one extra pair of usable arms (4 hands total)."
	value = 4
	extra_pairs = 1

/datum/quirk/multiple_arms/two_pairs
	name = "Multiple Arms (2 Pairs)"
	desc = "Grants two extra pairs of usable arms (6 hands total)."
	value = 6
	extra_pairs = 2

/datum/quirk/multiple_arms/three_pairs
	name = "Multiple Arms (3 Pairs)"
	desc = "Grants three extra pairs of usable arms (8 hands total)."
	value = 8
	extra_pairs = 3

/datum/species/moth/on_species_gain(mob/living/carbon/human/human_who_gained_species, datum/species/old_species, pref_load, regenerate_icons = TRUE, replace_missing = TRUE)
	. = ..()
	for(var/datum/quirk/multiple_arms/existing in human_who_gained_species.quirks)
		return
	var/datum/quirk/multiple_arms/one_pair/quirk = new()
	quirk.veil_species_granted = TRUE
	quirk.add_to_holder(human_who_gained_species, announce = FALSE)

/datum/species/moth/on_species_loss(mob/living/carbon/human/human, datum/species/new_species, pref_load)
	for(var/datum/quirk/multiple_arms/existing in human.quirks)
		if(existing.veil_species_granted)
			human.remove_quirk(existing.type)
			break
	return ..()
