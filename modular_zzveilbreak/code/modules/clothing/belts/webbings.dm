// Expands capacity on basic, colonial, drop pouch, and vest webbings to 7 slots up to WEIGHT_CLASS_NORMAL.
// Allows advanced engineering tools and paramedic jaws of recovery while blocking oversized weapons and containers.
/datum/storage/belt/webbing/veilbreak
	max_slots = 7
	max_specific_storage = WEIGHT_CLASS_NORMAL
	max_total_storage = 21
	exception_max = 1
	silent = TRUE

/datum/storage/belt/webbing/veilbreak/New(atom/parent, max_slots, max_specific_storage, max_total_storage, rustle_sound, remove_rustle_sound)
	. = ..()
	set_holdable(
		cant_hold_list = list(
			/obj/item/gun,
			/obj/item/ammo_box,
			/obj/item/ammo_casing,
			/obj/item/suppressor,
			/obj/item/firing_pin,
			/obj/item/grenade,
			/obj/item/bombcore,
			/obj/item/syndicatedetonator,
			/obj/item/collar_bomb_button,
			/obj/item/orion_ship,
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
			/obj/item/organ,
			/obj/item/bodypart,
			/obj/item/bodybag,
			/obj/item/clothing/suit/space,
			/obj/item/clothing/head/helmet/space,
			/obj/item/clothing/suit/caution,
			/obj/item/clipboard,
			/obj/item/wallframe,
			/obj/item/shell,
			/obj/item/defibrillator,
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
		),
		exception_hold_list = list(
			/obj/item/crowbar/power/paramedic,
		),
	)

/obj/item/storage/belt/webbing
	storage_type = /datum/storage/belt/webbing/veilbreak

/obj/item/storage/belt/webbing_vest
	storage_type = /datum/storage/belt/webbing/veilbreak

/obj/item/storage/belt/webbing_pouch
	storage_type = /datum/storage/belt/webbing/veilbreak
