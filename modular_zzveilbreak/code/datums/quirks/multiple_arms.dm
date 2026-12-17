// Implements the Multiple Arms quirk and auto-applies 1 extra pair (4 hands total) to Moths for free.
// Uses hidden_quirk = TRUE so it never appears in the Character Setup quirk list while keeping Oculis options ready.
/datum/quirk/multiple_arms
	name = "Multiple Arms"
	desc = "Grants extra pairs of usable limbs."
	hidden_quirk = TRUE
	value = 0
	icon = FA_ICON_HAND_LIZARD
	var/list/veil_limb_refs = list()

/datum/quirk/multiple_arms/add_unique(client/client_source)
	var/mob/living/carbon/human/human_holder = quirk_holder
	if(!istype(human_holder))
		return

	var/extra_pairs = 1
	//Oculis - Uncomment below (and set hidden_quirk = FALSE) if enabling player-selectable extra arm pairs
	/*
	if(client_source?.prefs)
		switch(client_source.prefs.read_preference(/datum/preference/choiced/multiple_arms))
			if("Two Pairs")
				extra_pairs = 2
			if("Three Pairs")
				extra_pairs = 3
	*/

	var/obj/item/bodypart/arm/left_arm_type = human_holder.dna?.species?.bodypart_overrides?[BODY_ZONE_L_ARM] || /obj/item/bodypart/arm/left
	var/obj/item/bodypart/arm/right_arm_type = human_holder.dna?.species?.bodypart_overrides?[BODY_ZONE_R_ARM] || /obj/item/bodypart/arm/right

	for(var/pair_idx in 1 to extra_pairs)
		var/obj/item/bodypart/arm/extra_left = new left_arm_type()
		extra_left.held_index = initial(extra_left.held_index) + (pair_idx * 2)
		extra_left.body_zone = null
		extra_left.try_attach_limb(human_holder, TRUE)
		veil_limb_refs += WEAKREF(extra_left)

		var/obj/item/bodypart/arm/extra_right = new right_arm_type()
		extra_right.held_index = initial(extra_right.held_index) + (pair_idx * 2)
		extra_right.body_zone = null
		extra_right.try_attach_limb(human_holder, TRUE)
		veil_limb_refs += WEAKREF(extra_right)

	var/total_hands = 2 + (extra_pairs * 2)
	human_holder.change_number_of_hands(total_hands)
	human_holder.set_num_hands(total_hands)
	human_holder.set_usable_hands(total_hands)

/datum/quirk/multiple_arms/remove()
	var/mob/living/carbon/human/human_holder = quirk_holder
	for(var/datum/weakref/arm_ref as anything in veil_limb_refs)
		var/obj/item/bodypart/arm/extra_arm = arm_ref.resolve()
		extra_arm?.drop_limb(special = TRUE, move_to_floor = FALSE)
		qdel(extra_arm)
	veil_limb_refs.Cut()

	if(istype(human_holder))
		human_holder.change_number_of_hands(2)
		human_holder.set_num_hands(2)
		human_holder.set_usable_hands(2)

//Oculis - Uncomment below (and set hidden_quirk = FALSE above) to expose Multiple Arms in Character Setup
/*
/datum/quirk_constant_data/multiple_arms
	associated_typepath = /datum/quirk/multiple_arms
	customization_options = list(/datum/preference/choiced/multiple_arms)
*/

/datum/preference/choiced/multiple_arms
	category = PREFERENCE_CATEGORY_MANUALLY_RENDERED
	savefile_key = "veil_extra_limbs"
	savefile_identifier = PREFERENCE_CHARACTER

/datum/preference/choiced/multiple_arms/init_possible_values()
	return list("One Pair", "Two Pairs", "Three Pairs")

/datum/preference/choiced/multiple_arms/create_default_value()
	return "One Pair"

/datum/species/moth/on_species_gain(mob/living/carbon/human/human_who_gained_species, datum/species/old_species, pref_load, regenerate_icons = TRUE, replace_missing = TRUE)
	. = ..()
	if(human_who_gained_species.has_quirk(/datum/quirk/multiple_arms))
		return
	var/datum/quirk/multiple_arms/quirk = new()
	quirk.add_to_holder(human_who_gained_species, announce = FALSE)

/datum/species/moth/on_species_loss(mob/living/carbon/human/human, datum/species/new_species, pref_load)
	human.remove_quirk(/datum/quirk/multiple_arms)
	return ..()
