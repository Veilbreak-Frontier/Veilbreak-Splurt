// Crew Defense & Expedition Armory Vendor:
// - Lists the actual weapons in the vendor UI so players see each firearm's sprite, then dispenses them inside a foam-lined gun case with 2 spare lethal magazines and a tamper-proof expedition alert-level firing pin.
// - Each crewmember gets their FIRST sidearm and FIRST primary weapon for free, after which additional purchases require payment.

#define CREW_ARMORY_SLOT_SIDEARM "sidearm"
#define CREW_ARMORY_SLOT_PRIMARY "primary"

/obj/item/storage/toolbox/guncase/crew_armory
	name = "expedition firearm case"
	desc = "A foam-lined Nanotrasen defense case containing a loaded lethal firearm fitted with a tamper-proof expedition alert-level firing pin and two spare magazines."
	icon = 'modular_skyrat/modules/modular_weapons/icons/obj/gunsets.dmi'
	icon_state = "guncase"
	worn_icon = 'modular_skyrat/modules/modular_weapons/icons/mob/worn/cases.dmi'
	worn_icon_state = "darkcase"
	slot_flags = ITEM_SLOT_BACK
	material_flags = NONE

/obj/item/storage/toolbox/guncase/crew_armory/Initialize(mapload)
	. = ..()
	atom_storage.max_total_storage = 14
	atom_storage.max_slots = 4

/obj/item/storage/toolbox/guncase/crew_armory/sidearm
	name = "expedition sidearm case"
	icon_state = "guncase_s"
	slot_flags = NONE
	w_class = WEIGHT_CLASS_BULKY

/obj/item/storage/toolbox/guncase/crew_armory/sidearm/Initialize(mapload)
	. = ..()
	atom_storage.max_specific_storage = WEIGHT_CLASS_NORMAL

/obj/item/storage/toolbox/guncase/crew_armory/proc/pack_firearm(obj/item/gun/ballistic/spawned_gun, obj/item/ammo_box/override_ammo_type)
	if(!istype(spawned_gun))
		return
	name = "[spawned_gun.name] case"
	spawned_gun.forceMove(src)
	if(!istype(spawned_gun.pin, /obj/item/firing_pin/alert_level/expedition))
		if(isobj(spawned_gun.pin))
			QDEL_NULL(spawned_gun.pin)
		var/obj/item/firing_pin/alert_level/expedition/new_pin = new
		new_pin.gun_insert(new_gun = spawned_gun, starting = TRUE)
	spawned_gun.instant_reload()

	var/mag_path = override_ammo_type
	if(!mag_path && !spawned_gun.internal_magazine)
		mag_path = spawned_gun.spawn_magazine_type || spawned_gun.accepted_magazine_type
	if(mag_path)
		new mag_path(src)
		new mag_path(src)

GLOBAL_LIST_EMPTY(crew_armory_free_sidearm_claimed)
GLOBAL_LIST_EMPTY(crew_armory_free_primary_claimed)

/obj/machinery/vending/crew_armory
	name = "\improper Nanotrasen Crew Defense & Expedition Vendor"
	desc = "An automated Nanotrasen civil defense dispenser. Every crewmember receives their first cased sidearm and first cased primary firearm free of charge; additional replacements may be purchased with credits."
	icon = 'icons/obj/machines/vending.dmi'
	icon_state = "sec"
	icon_deny = "sec-deny"
	icon_vend = "sec-vend"
	light_color = COLOR_SOFT_RED
	product_ads = "First sidearm and first primary free for every crewmember!;Weapons unlock off-station or on Yellow Alert and higher!;All firearms ship cased with lethal rounds and two spare magazines."
	vend_reply = "Firearm case dispensed. Remember: weapons unlock off-station or during Yellow Alert and higher."
	default_price = PAYCHECK_CREW * 4
	extra_price = PAYCHECK_CREW * 8
	products = list(
		/obj/item/gun/ballistic/revolver/c38 = 8,
		/obj/item/gun/ballistic/automatic/pistol = 8,
		/obj/item/gun/ballistic/automatic/pistol/m1911 = 8,
		/obj/item/gun/ballistic/automatic/pistol/sol = 8,
		/obj/item/gun/ballistic/automatic/pistol/aps = 6,
		/obj/item/gun/ballistic/automatic/pistol/trappiste = 6,
		/obj/item/gun/ballistic/automatic/wt550 = 6,
		/obj/item/gun/ballistic/automatic/xhihao_smg = 6,
		/obj/item/gun/ballistic/automatic/rom_smg = 6,
		/obj/item/gun/ballistic/automatic/sol_smg = 6,
		/obj/item/gun/ballistic/automatic/sol_rifle = 4,
		/obj/item/gun/ballistic/automatic/ar = 4,
	)
	var/list/sidearm_types = list(
		/obj/item/gun/ballistic/revolver/c38 = /obj/item/ammo_box/speedloader/c38,
		/obj/item/gun/ballistic/automatic/pistol = null,
		/obj/item/gun/ballistic/automatic/pistol/m1911 = null,
		/obj/item/gun/ballistic/automatic/pistol/sol = null,
		/obj/item/gun/ballistic/automatic/pistol/aps = null,
		/obj/item/gun/ballistic/automatic/pistol/trappiste = null,
	)
	var/list/custom_weapon_prices = list(
		/obj/item/gun/ballistic/revolver/c38 = PAYCHECK_CREW * 3,
		/obj/item/gun/ballistic/automatic/pistol = PAYCHECK_CREW * 4,
		/obj/item/gun/ballistic/automatic/pistol/m1911 = PAYCHECK_CREW * 4,
		/obj/item/gun/ballistic/automatic/pistol/sol = PAYCHECK_CREW * 4,
		/obj/item/gun/ballistic/automatic/pistol/aps = PAYCHECK_CREW * 5,
		/obj/item/gun/ballistic/automatic/pistol/trappiste = PAYCHECK_CREW * 5,
		/obj/item/gun/ballistic/automatic/wt550 = PAYCHECK_CREW * 7,
		/obj/item/gun/ballistic/automatic/xhihao_smg = PAYCHECK_CREW * 7,
		/obj/item/gun/ballistic/automatic/rom_smg = PAYCHECK_CREW * 7,
		/obj/item/gun/ballistic/automatic/sol_smg = PAYCHECK_CREW * 8,
		/obj/item/gun/ballistic/automatic/sol_rifle = PAYCHECK_CREW * 10,
		/obj/item/gun/ballistic/automatic/ar = PAYCHECK_CREW * 10,
	)

/obj/machinery/vending/crew_armory/build_inventory(list/productlist, hidden = FALSE, req_coin = FALSE)
	. = ..()
	for(var/datum/data/vending_product/record as anything in product_records)
		if(custom_weapon_prices[record.product_path])
			record.price = custom_weapon_prices[record.product_path]

/obj/machinery/vending/crew_armory/proc/get_character_claim_key(mob/living/user)
	if(!istype(user))
		return null
	if(user.mind)
		return "[REF(user.mind)]"
	return "[user.ckey || "npc"]_[user.real_name]"

/obj/machinery/vending/crew_armory/proc/get_weapon_slot(gun_path)
	return (gun_path in sidearm_types) ? CREW_ARMORY_SLOT_SIDEARM : CREW_ARMORY_SLOT_PRIMARY

/obj/machinery/vending/crew_armory/examine(mob/user)
	. = ..()
	var/claim_key = get_character_claim_key(user)
	if(claim_key)
		var/sidearm_status = GLOB.crew_armory_free_sidearm_claimed[claim_key] ? "Claimed (paid replacements available)" : "<b>Available (FREE)</b>"
		var/primary_status = GLOB.crew_armory_free_primary_claimed[claim_key] ? "Claimed (paid replacements available)" : "<b>Available (FREE)</b>"
		. += span_notice("Your Free Sidearm Voucher: [sidearm_status]")
		. += span_notice("Your Free Primary Voucher: [primary_status]")

/obj/machinery/vending/crew_armory/proceed_payment(obj/item/card/id/paying_id_card, mob/living/mob_paying, datum/data/vending_product/product_to_vend, price_to_use, premium)
	var/using_free_voucher = FALSE
	var/slot_type = null
	var/claim_key = get_character_claim_key(mob_paying)

	if(claim_key && istype(product_to_vend) && ispath(product_to_vend.product_path, /obj/item/gun/ballistic))
		slot_type = get_weapon_slot(product_to_vend.product_path)
		if(slot_type == CREW_ARMORY_SLOT_SIDEARM && !GLOB.crew_armory_free_sidearm_claimed[claim_key])
			using_free_voucher = TRUE
			price_to_use = 0
		else if(slot_type == CREW_ARMORY_SLOT_PRIMARY && !GLOB.crew_armory_free_primary_claimed[claim_key])
			using_free_voucher = TRUE
			price_to_use = 0

	. = ..()
	if(. && using_free_voucher && claim_key)
		if(slot_type == CREW_ARMORY_SLOT_SIDEARM)
			GLOB.crew_armory_free_sidearm_claimed[claim_key] = TRUE
			to_chat(mob_paying, span_notice("Your free sidearm allowance has been redeemed. Additional sidearms from this vendor will now cost credits."))
		else if(slot_type == CREW_ARMORY_SLOT_PRIMARY)
			GLOB.crew_armory_free_primary_claimed[claim_key] = TRUE
			to_chat(mob_paying, span_notice("Your free primary weapon allowance has been redeemed. Additional primary weapons from this vendor will now cost credits."))

/obj/machinery/vending/crew_armory/on_dispense(obj/item/vended_item, dispense_returned)
	. = ..()
	if(isgun(vended_item) && !dispense_returned)
		var/obj/item/gun/target_gun = vended_item
		if(!target_gun.pinless && !istype(target_gun.pin, /obj/item/firing_pin/alert_level/expedition))
			if(isobj(target_gun.pin))
				QDEL_NULL(target_gun.pin)
			var/obj/item/firing_pin/alert_level/expedition/new_pin = new
			new_pin.gun_insert(new_gun = target_gun, starting = TRUE)

/obj/machinery/vending/crew_armory/vend(list/params, mob/user, list/greyscale_colors)
	var/datum/data/vending_product/item_record = locate(params["ref"])
	var/turf/drop_turf = get_turf(src)
	var/list/existing_guns = list()
	if(drop_turf)
		for(var/obj/item/gun/ballistic/G in drop_turf)
			existing_guns[G] = TRUE
	if(isliving(user))
		var/mob/living/living_user = user
		for(var/obj/item/gun/ballistic/G in living_user.held_items)
			existing_guns[G] = TRUE

	. = ..()

	if(drop_turf && istype(item_record) && ispath(item_record.product_path, /obj/item/gun/ballistic))
		var/gun_path = item_record.product_path
		var/obj/item/gun/ballistic/spawned_gun
		if(isliving(user))
			var/mob/living/living_user = user
			for(var/obj/item/gun/ballistic/held_gun in living_user.held_items)
				if(!existing_guns[held_gun] && istype(held_gun, gun_path))
					spawned_gun = held_gun
					break
		if(!spawned_gun)
			for(var/obj/item/gun/ballistic/turf_gun in drop_turf)
				if(!existing_guns[turf_gun] && istype(turf_gun, gun_path))
					spawned_gun = turf_gun
					break
		if(spawned_gun)
			var/obj/item/storage/toolbox/guncase/crew_armory/guncase = (gun_path in sidearm_types) \
				? new /obj/item/storage/toolbox/guncase/crew_armory/sidearm(drop_turf) \
				: new /obj/item/storage/toolbox/guncase/crew_armory(drop_turf)
			guncase.pack_firearm(spawned_gun, sidearm_types[gun_path])
			if(isliving(user) && IsReachableBy(user))
				var/mob/living/living_user = user
				living_user.put_in_hands(guncase)

/obj/item/circuitboard/machine/vending/crew_armory
	name = "Crew Defense & Expedition Vendor (Machine Board)"
	build_path = /obj/machinery/vending/crew_armory

/datum/area_spawn/crew_armory_arrivals
	target_areas = list(/area/station/hallway/secondary/entry, /area/station/terminal/interlink)
	desired_atom = /obj/machinery/vending/crew_armory
	mode = AREA_SPAWN_MODE_HUG_WALL

#undef CREW_ARMORY_SLOT_SIDEARM
#undef CREW_ARMORY_SLOT_PRIMARY
