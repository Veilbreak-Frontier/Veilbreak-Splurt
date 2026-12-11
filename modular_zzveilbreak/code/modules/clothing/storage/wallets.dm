/**
 * Veilbreak modular override for tailbags.
 *
 * Expands tailbag capacity to 6 slots supporting WEIGHT_CLASS_SMALL items, removes items we all think are silly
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
		/obj/item/tongue_spike,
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
