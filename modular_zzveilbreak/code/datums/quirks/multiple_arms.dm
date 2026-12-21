// Tiered purchasable Multiple Arms quirks with scaling quirk point costs (4 / 6 / 8)
// + Meridian-Rift physical inner moth chest-arms (left_arm / right_arm)
// + Universal color-matched extra arms overlay on any species' chest.

/datum/quirk/multiple_arms
	abstract_type = /datum/quirk/multiple_arms
	name = "Multiple Arms"
	desc = "Grants extra pairs of usable limbs."
	icon = FA_ICON_HAND_LIZARD
	var/extra_pairs = 1
	var/veil_species_granted = FALSE

/datum/quirk/multiple_arms/add_unique(client/client_source)
	var/mob/living/carbon/human/human_holder = quirk_holder
	if(!istype(human_holder))
		return

	for(var/datum/quirk/multiple_arms/existing in human_holder.quirks)
		if(existing == src)
			continue
		if(existing.extra_pairs >= extra_pairs && !existing.veil_species_granted)
			existing.apply_extra_arms()
			qdel(src)
			return
		human_holder.remove_quirk(existing.type)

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

	var/obj/item/bodypart/chest/chest = human_holder.get_bodypart(BODY_ZONE_CHEST)
	if(istype(chest))
		chest.ensure_extra_arms_overlay()
		var/obj/item/bodypart/chest/moth/M = chest
		if(istype(M))
			M.sync_inner_arms(TRUE)

	if(human_holder.hud_used)
		human_holder.hud_used.build_hand_slots(update_hud = TRUE)
		human_holder.hud_used.update_locked_slots()
	human_holder.update_body_parts()

/datum/quirk/multiple_arms/remove()
	var/mob/living/carbon/human/human_holder = quirk_holder
	if(istype(human_holder))
		UnregisterSignal(human_holder, COMSIG_MOB_HUD_CREATED)
		for(var/datum/quirk/multiple_arms/other in human_holder.quirks)
			if(other != src)
				return
		var/obj/item/bodypart/chest/moth/chest = human_holder.get_bodypart(BODY_ZONE_CHEST)
		if(istype(chest))
			chest.sync_inner_arms(FALSE)
		for(var/i in human_holder.hand_bodyparts.len to 3 step -1)
			var/obj/item/bodypart/arm = human_holder.hand_bodyparts[i]
			human_holder.hand_bodyparts[i] = null
			if(istype(arm, /obj/item/bodypart/arm/left/moth/inner) || istype(arm, /obj/item/bodypart/arm/right/moth/inner))
				arm.drop_limb(special = TRUE, dismembered = FALSE, move_to_floor = FALSE)
			else
				arm?.drop_limb(special = TRUE, move_to_floor = FALSE)
				qdel(arm)
		human_holder.hand_bodyparts.len = 2
		human_holder.held_items.len = 2
		human_holder.set_num_hands(2)
		human_holder.set_usable_hands(2)
		if(human_holder.hud_used)
			human_holder.hud_used.build_hand_slots(update_hud = TRUE)
			human_holder.hud_used.update_locked_slots()
		human_holder.update_body_parts()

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
	desc = "Grants three extra pairs of usable arms (8 hands total). Unavailable to Moths, who already start with an extra pair."
	value = 8
	extra_pairs = 3

/datum/quirk/multiple_arms/three_pairs/is_species_appropriate(datum/species/mob_species)
	if(ispath(mob_species, /datum/species/moth))
		return FALSE
	return ..()

/datum/quirk/multiple_arms/three_pairs/add_unique(client/client_source)
	var/mob/living/carbon/human/human_holder = quirk_holder
	if(istype(human_holder) && ismoth(human_holder))
		var/mob/living/carbon/human/target = human_holder
		qdel(src)
		target.add_quirk(/datum/quirk/multiple_arms/two_pairs, announce = FALSE)
		return
	return ..()

/datum/species/moth/on_species_gain(mob/living/carbon/human/human_who_gained_species, datum/species/old_species, pref_load, regenerate_icons = TRUE, replace_missing = TRUE)
	. = ..()
	for(var/datum/quirk/multiple_arms/existing in human_who_gained_species.quirks)
		if(istype(existing, /datum/quirk/multiple_arms/three_pairs))
			human_who_gained_species.remove_quirk(existing.type)
			human_who_gained_species.add_quirk(/datum/quirk/multiple_arms/two_pairs, announce = FALSE)
		else
			existing.apply_extra_arms()
		return
	if(human_who_gained_species.add_quirk(/datum/quirk/multiple_arms/one_pair, announce = FALSE))
		for(var/datum/quirk/multiple_arms/one_pair/added in human_who_gained_species.quirks)
			added.veil_species_granted = TRUE
			added.apply_extra_arms()
			break

/datum/species/moth/on_species_loss(mob/living/carbon/human/human, datum/species/new_species, pref_load)
	for(var/datum/quirk/multiple_arms/existing in human.quirks)
		if(existing.veil_species_granted)
			human.remove_quirk(existing.type)
			break
	return ..()

// Universal chest helper for attaching the color-matched extra-arms overlay to any species
/obj/item/bodypart/chest/proc/ensure_extra_arms_overlay()
	if(locate(/datum/bodypart_overlay/simple/moth_arms) in bodypart_overlays)
		return
	add_bodypart_overlay(new /datum/bodypart_overlay/simple/moth_arms(), update = FALSE)

/obj/item/bodypart/chest/proc/has_extra_arms(mob/living/carbon/human/target = owner)
	if(!istype(target))
		return FALSE
	if(ismoth(target))
		return TRUE
	if(target.held_items.len >= 4)
		return TRUE
	return locate(/datum/quirk/multiple_arms) in target.quirks

/obj/item/bodypart/chest/try_attach_limb(mob/living/carbon/new_owner, special, lazy)
	. = ..()
	if(!.)
		return
	if(has_extra_arms(new_owner))
		ensure_extra_arms_overlay()

// Meridian-Rift inner moth chest-arms
/obj/item/bodypart/chest/moth
	can_be_disabled = TRUE
	var/obj/item/bodypart/arm/left/moth/inner/left_arm
	var/obj/item/bodypart/arm/right/moth/inner/right_arm

/obj/item/bodypart/chest/moth/Initialize(mapload)
	. = ..()
	left_arm = new(src)
	right_arm = new(src)
	ensure_extra_arms_overlay()
	if(loc)
		update_icon_dropped()
	RegisterSignal(left_arm, COMSIG_BODYPART_REMOVED, PROC_REF(slurp_up_limbs))
	RegisterSignal(right_arm, COMSIG_BODYPART_REMOVED, PROC_REF(slurp_up_limbs))

/obj/item/bodypart/chest/moth/Destroy()
	QDEL_NULL(left_arm)
	QDEL_NULL(right_arm)
	return ..()

/obj/item/bodypart/chest/moth/proc/slurp_up_limbs(datum/source, mob/living/carbon/owner, special, dismembered)
	SIGNAL_HANDLER
	var/obj/item/bodypart/arm/arm = source
	if(istype(arm))
		arm.forceMove(src)

/obj/item/bodypart/chest/moth/set_disabled(new_disabled, update_limbs)
	. = ..()
	left_arm?.set_disabled(new_disabled, update_limbs)
	right_arm?.set_disabled(new_disabled, update_limbs)

/obj/item/bodypart/chest/moth/proc/sync_inner_arms(enable)
	if(!owner || !left_arm || !right_arm)
		return
	if(enable)
		if(owner.held_items.len < 4)
			owner.change_number_of_hands(4)
		if(!left_arm.owner)
			if(owner.hand_bodyparts.len >= 3)
				var/obj/item/bodypart/arm = owner.hand_bodyparts[3]
				if(arm && arm != left_arm)
					owner.hand_bodyparts[3] = null
					arm.drop_limb(special = TRUE, move_to_floor = FALSE)
					qdel(arm)
			if(left_arm.try_attach_limb(owner, special = TRUE) && owner.hand_bodyparts.len >= 3)
				owner.hand_bodyparts[3] = left_arm
		if(!right_arm.owner)
			if(owner.hand_bodyparts.len >= 4)
				var/obj/item/bodypart/arm = owner.hand_bodyparts[4]
				if(arm && arm != right_arm)
					owner.hand_bodyparts[4] = null
					arm.drop_limb(special = TRUE, move_to_floor = FALSE)
					qdel(arm)
			if(right_arm.try_attach_limb(owner, special = TRUE) && owner.hand_bodyparts.len >= 4)
				owner.hand_bodyparts[4] = right_arm
	else
		if(left_arm.owner)
			if(owner.hand_bodyparts.len >= 3 && owner.hand_bodyparts[3] == left_arm)
				owner.hand_bodyparts[3] = null
			left_arm.drop_limb(special = TRUE, dismembered = FALSE, move_to_floor = FALSE)
		if(right_arm.owner)
			if(owner.hand_bodyparts.len >= 4 && owner.hand_bodyparts[4] == right_arm)
				owner.hand_bodyparts[4] = null
			right_arm.drop_limb(special = TRUE, dismembered = FALSE, move_to_floor = FALSE)

/obj/item/bodypart/chest/moth/try_attach_limb(mob/living/carbon/new_owner, special, lazy)
	. = ..()
	if(!.)
		return
	if(has_extra_arms(new_owner))
		sync_inner_arms(TRUE)

/obj/item/bodypart/chest/moth/on_removal(mob/living/carbon/old_owner)
	sync_inner_arms(FALSE)
	if(old_owner && !(locate(/datum/quirk/multiple_arms) in old_owner.quirks))
		for(var/i in old_owner.held_items.len to 3 step -1)
			if(i <= 2)
				break
			old_owner.dropItemToGround(old_owner.held_items[i])
		for(var/i in old_owner.hand_bodyparts.len to 3 step -1)
			if(i <= 2)
				break
			var/obj/item/bodypart/arm = old_owner.hand_bodyparts[i]
			old_owner.hand_bodyparts[i] = null
			arm?.drop_limb(special = TRUE, move_to_floor = FALSE)
			qdel(arm)
		if(old_owner.hand_bodyparts.len > 2)
			old_owner.hand_bodyparts.len = 2
		if(old_owner.held_items.len > 2)
			old_owner.held_items.len = 2
	. = ..()

/obj/item/bodypart/arm/left/moth/inner
	body_zone = null
	held_index = 3
	bodypart_flags = BODYPART_UNREMOVABLE | BODYPART_VIRGIN
	plaintext_zone = "left chest-arm"

/obj/item/bodypart/arm/left/moth/inner/Initialize(mapload)
	held_hand_offset = new(
		attached_part = src,
		feature_key = OFFSET_HELD,
		offset_x = list("north" = 2, "south" = -2, "east" = 2, "west" = -8),
		offset_y = list("south" = -12),
	)
	. = ..()
	name = "left chest-arm"

/obj/item/bodypart/arm/left/moth/inner/drop_limb(special, dismembered, move_to_floor)
	if(special)
		return ..()
	return FALSE

/obj/item/bodypart/arm/left/moth/inner/generate_icon_key()
	return list()

/obj/item/bodypart/arm/right/moth/inner
	body_zone = null
	held_index = 4
	bodypart_flags = BODYPART_UNREMOVABLE | BODYPART_VIRGIN
	plaintext_zone = "right chest-arm"

/obj/item/bodypart/arm/right/moth/inner/Initialize(mapload)
	held_hand_offset = new(
		attached_part = src,
		feature_key = OFFSET_HELD,
		offset_x = list("north" = -2, "south" = 2, "east" = 8, "west" = -2),
		offset_y = list("south" = -12),
	)
	. = ..()
	name = "right chest-arm"

/obj/item/bodypart/arm/right/moth/inner/drop_limb(special, dismembered, move_to_floor)
	if(special)
		return ..()
	return FALSE

/obj/item/bodypart/arm/right/moth/inner/generate_icon_key()
	return list()

/datum/bodypart_overlay/simple/moth_arms
	layers = list(
		EXTERNAL_FRONT = BODY_FRONT_LAYER,
	)
	offset_location = UPPER_BODY
	icon = 'modular_zzveilbreak/icons/mob/human/species/moth/moth_arms_greyscale.dmi'
	icon_state = "m_moth_arms_generic"

/datum/bodypart_overlay/simple/moth_arms/proc/resolve_arm_appearance(obj/item/bodypart/limb)
	var/mob/living/carbon/human/human_owner = limb?.owner
	var/obj/item/bodypart/arm
	if(istype(human_owner))
		arm = human_owner.get_bodypart(BODY_ZONE_L_ARM) || human_owner.get_bodypart(BODY_ZONE_R_ARM)
	if(arm && !arm.draw_color)
		arm.update_draw_color()
	if(limb && !limb.draw_color)
		limb.update_draw_color()

	var/new_color = arm?.draw_color || limb?.draw_color
	if(new_color)
		icon = 'modular_zzveilbreak/icons/mob/human/species/moth/moth_arms_greyscale.dmi'
		draw_color = new_color
	else if(istype(limb, /obj/item/bodypart/chest/moth) || istype(arm, /obj/item/bodypart/arm/left/moth) || istype(arm, /obj/item/bodypart/arm/right/moth))
		icon = 'modular_zzveilbreak/icons/mob/human/species/moth/moth_arms.dmi'
		draw_color = null
	else
		icon = 'modular_zzveilbreak/icons/mob/human/species/moth/moth_arms_greyscale.dmi'
		draw_color = (limb?.skin_tone ? skintone2hex(limb.skin_tone) : (limb?.species_color || "#FFFFFF"))

/datum/bodypart_overlay/simple/moth_arms/get_image(obj/item/bodypart/limb, layer_index, layer_real)
	resolve_arm_appearance(limb)
	return ..()

/datum/bodypart_overlay/simple/moth_arms/color_image(image/overlay, obj/item/bodypart/limb, layer_index)
	resolve_arm_appearance(limb)
	overlay.color = draw_color

/datum/bodypart_overlay/simple/moth_arms/icon_render_key(obj/item/bodypart/limb)
	resolve_arm_appearance(limb)
	. = ..()
	. += "[icon]_[draw_color || "static"]"

/datum/bodypart_overlay/simple/moth_arms/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	. = ..()
	if(!.)
		return FALSE
	var/obj/item/bodypart/chest/chest = bodypart_owner
	if(istype(chest))
		return chest.has_extra_arms(owner)
	return TRUE


/mob/living/carbon/on_lost_hand(obj/item/bodypart/arm/lost_hand)
	if(!lost_hand?.held_index || lost_hand.held_index > hand_bodyparts.len)
		return
	if(hand_bodyparts[lost_hand.held_index] == lost_hand)
		hand_bodyparts[lost_hand.held_index] = null

/mob/living/carbon/human/proc/sync_primary_hand_bodyparts()
	if(hand_bodyparts.len < 2)
		hand_bodyparts.len = 2
	if(!get_bodypart(BODY_ZONE_L_ARM))
		regenerate_limb(BODY_ZONE_L_ARM)
	if(!get_bodypart(BODY_ZONE_R_ARM))
		regenerate_limb(BODY_ZONE_R_ARM)
	var/obj/item/bodypart/arm/left_arm = get_bodypart(BODY_ZONE_L_ARM)
	if(istype(left_arm))
		left_arm.held_index = LEFT_HANDS
		hand_bodyparts[LEFT_HANDS] = left_arm
		if(left_arm.bodypart_disabled)
			left_arm.set_disabled(FALSE)
	var/obj/item/bodypart/arm/right_arm = get_bodypart(BODY_ZONE_R_ARM)
	if(istype(right_arm))
		right_arm.held_index = RIGHT_HANDS
		hand_bodyparts[RIGHT_HANDS] = right_arm
		if(right_arm.bodypart_disabled)
			right_arm.set_disabled(FALSE)
	var/active_count = 0
	for(var/obj/item/bodypart/arm/hand in hand_bodyparts)
		if(istype(hand) && !hand.bodypart_disabled)
			active_count++
	set_num_hands(hand_bodyparts.len)
	set_usable_hands(active_count)
	if(hud_used)
		hud_used.build_hand_slots(update_hud = TRUE)
		hud_used.update_locked_slots()

/obj/machinery/self_actualization_device/eject_new_you()
	var/mob/living/carbon/human/patient = occupant
	. = ..()
	if(!istype(patient) || QDELETED(patient) || occupant == patient)
		return
	patient.sync_primary_hand_bodyparts()
	if(ismoth(patient) && !(locate(/datum/quirk/multiple_arms) in patient.quirks))
		if(patient.add_quirk(/datum/quirk/multiple_arms/one_pair, announce = FALSE))
			for(var/datum/quirk/multiple_arms/one_pair/added in patient.quirks)
				added.veil_species_granted = TRUE
				break
	for(var/datum/quirk/multiple_arms/arms_quirk in patient.quirks)
		arms_quirk.apply_extra_arms()
	patient.sync_primary_hand_bodyparts()
