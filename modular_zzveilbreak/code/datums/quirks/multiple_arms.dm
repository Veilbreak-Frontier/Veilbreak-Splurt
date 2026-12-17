// Tiered purchasable Multiple Arms quirks with scaling quirk point costs (4 / 6 / 8).
// Hooks COMSIG_MOB_HUD_CREATED so extra hands and HUD slots always build once the client HUD initializes.
/datum/quirk/multiple_arms
	abstract_type = /datum/quirk/multiple_arms
	name = "Multiple Arms"
	desc = "Grants extra pairs of usable limbs."
	icon = FA_ICON_HAND_LIZARD
	var/extra_pairs = 1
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
	RegisterSignal(human_holder, COMSIG_MOB_HUD_CREATED, PROC_REF(on_hud_created))
	apply_extra_arms()

/datum/quirk/multiple_arms/post_add()
	. = ..()
	apply_extra_arms()

/datum/quirk/multiple_arms/proc/on_hud_created(datum/source)
	SIGNAL_HANDLER
	apply_extra_arms()

/datum/quirk/multiple_arms/proc/apply_extra_arms()
	var/mob/living/carbon/human/human_holder = quirk_holder
	if(!istype(human_holder))
		return

	var/total_hands = 2 + (extra_pairs * 2)
	if(human_holder.held_items.len != total_hands)
		human_holder.change_number_of_hands(total_hands)
	human_holder.set_num_hands(total_hands)
	human_holder.set_usable_hands(total_hands)
	if(human_holder.hud_used)
		human_holder.hud_used.build_hand_slots(update_hud = TRUE)
		human_holder.hud_used.update_locked_slots()

/datum/quirk/multiple_arms/remove()
	var/mob/living/carbon/human/human_holder = quirk_holder
	if(istype(human_holder))
		UnregisterSignal(human_holder, COMSIG_MOB_HUD_CREATED)
		for(var/i in human_holder.hand_bodyparts.len to 3 step -1)
			var/obj/item/bodypart/extra_arm = human_holder.hand_bodyparts[i]
			if(extra_arm)
				human_holder.dropItemToGround(human_holder.get_item_for_held_index(i), TRUE)
				extra_arm.drop_limb(special = TRUE, move_to_floor = FALSE)
				qdel(extra_arm)
			human_holder.hand_bodyparts[i] = null
		human_holder.hand_bodyparts.len = 2
		human_holder.held_items.len = 2
		human_holder.set_num_hands(2)
		human_holder.set_usable_hands(2)
		if(human_holder.hud_used)
			human_holder.hud_used.build_hand_slots(update_hud = TRUE)
			human_holder.hud_used.update_locked_slots()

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
