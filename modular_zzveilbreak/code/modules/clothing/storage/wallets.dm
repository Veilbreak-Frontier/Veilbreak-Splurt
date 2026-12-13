/**
 * Veilbreak modular override for tailbags.
 *
 * Expands tailbag capacity to 6 slots supporting WEIGHT_CLASS_SMALL items, removes items we all think are silly,
 * and restores front_id + PDA stored_id detection so doors and vendors recognize IDs anywhere in a tailbag or its PDA.
 */
/obj/item/storage/wallet/tailbag/Initialize(mapload)
	. = ..()
	atom_storage.max_slots = 6
	atom_storage.max_specific_storage = WEIGHT_CLASS_SMALL
	atom_storage.max_total_storage = WEIGHT_CLASS_SMALL * 6
	atom_storage.allow_big_nesting = TRUE
	atom_storage.set_holdable(cant_hold_list = list(
		// Firearms, magic wands, ammo, and gun parts
		/obj/item/gun,
		/obj/item/ammo_box,
		/obj/item/ammo_casing,
		/obj/item/suppressor,
		/obj/item/firing_pin,
		// Explosives, grenades, and detonators
		/obj/item/grenade,
		/obj/item/bombcore,
		/obj/item/syndicatedetonator,
		/obj/item/collar_bomb_button,
		/obj/item/orion_ship,
		// Blades, melee weapons, shields, and sharp/thrown hazards
		/obj/item/knife,
		/obj/item/melee,
		/obj/item/dualsaber,
		/obj/item/shield,
		/obj/item/throwing_star,
		/obj/item/razor/straightrazor,
		/obj/item/straight_razor,
		/obj/item/spess_knife,
		/obj/item/shard,
		/obj/item/plate_shard,
		/obj/item/shrapnel,
		/obj/item/hatchet,
		/obj/item/cane,
		// Organs, severed limbs, and bodybags
		/obj/item/organ,
		/obj/item/bodypart,
		/obj/item/bodybag,
		// Oversized/rigid items that happen to have WEIGHT_CLASS_SMALL
		/obj/item/clothing/suit/space,
		/obj/item/clothing/head/helmet/space,
		/obj/item/clothing/suit/caution,
		/obj/item/clipboard,
		/obj/item/wallframe,
		/obj/item/shell,
		/obj/item/defibrillator,
		// Nested storage containers (excluding pill bottles)
		/obj/item/storage/wallet,
		/obj/item/storage/backpack,
		/obj/item/storage/belt,
		/obj/item/storage/box,
		/obj/item/storage/bag,
		/obj/item/storage/medkit,
		/obj/item/storage/briefcase,
		/obj/item/storage/toolbox,
		/obj/item/storage/crayons,
		/obj/item/storage/dice,
		/obj/item/storage/fish_case,
		/obj/item/storage/photo_album,
		/obj/item/storage/ration_ticket_book,
		/obj/item/storage/fancy/ringbox,
	))

/obj/item/storage/wallet/tailbag/proc/collect_contained_ids()
	var/list/obj/item/card/id/found_ids = list()
	for(var/obj/item/item in contents)
		if(isidcard(item))
			found_ids += item
		else if(istype(item, /obj/item/modular_computer))
			var/obj/item/modular_computer/pda = item
			if(isidcard(pda.stored_id))
				found_ids += pda.stored_id
	return found_ids

/obj/item/storage/wallet/tailbag/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(istype(arrived, /obj/item/modular_computer))
		refreshID()

/obj/item/storage/wallet/tailbag/Exited(atom/movable/gone, direction)
	. = ..()
	if(istype(gone, /obj/item/modular_computer))
		refreshID()

/obj/item/storage/wallet/tailbag/refreshID()
	LAZYCLEARLIST(combined_access)

	front_id = null
	var/winning_tally = 0
	var/is_magnetic_found = FALSE
	var/list/obj/item/card/id/contained_ids = collect_contained_ids()

	for(var/obj/item/card/id/id_card as anything in contained_ids)
		if(!is_magnetic_found && HAS_TRAIT(id_card, TRAIT_MAGNETIC_ID_CARD))
			front_id = id_card
			is_magnetic_found = TRUE

		if(!is_magnetic_found)
			var/card_tally = SSid_access.tally_access(id_card, ACCESS_FLAG_PRV_COMMAND)
			if(card_tally > winning_tally)
				winning_tally = card_tally
				front_id = id_card

		LAZYINITLIST(combined_access)
		combined_access |= id_card.GetAccess()

	if(!front_id && length(contained_ids))
		front_id = contained_ids[1]

	if(ishuman(loc))
		var/mob/living/carbon/human/wearing_human = loc
		if(wearing_human.wear_id == src)
			wearing_human.update_ID_card()

	update_label()
	update_appearance(UPDATE_ICON)
	update_slot_icon()

/obj/item/storage/wallet/tailbag/GetID()
	if(front_id && ((front_id in contents) || (istype(front_id.loc, /obj/item/modular_computer) && (front_id.loc in contents))))
		return front_id
	var/list/obj/item/card/id/contained_ids = collect_contained_ids()
	if(length(contained_ids))
		refreshID()
		return front_id
	return null

/obj/item/storage/wallet/tailbag/GetAccess()
	var/list/obj/item/card/id/contained_ids = collect_contained_ids()
	if(length(contained_ids))
		var/list/access_list = list()
		for(var/obj/item/card/id/id_card as anything in contained_ids)
			access_list |= id_card.GetAccess()
		return access_list
	return ..()
