// Less-Than-Lethal Energy Defense Vendor:
// - Lists the energy stunners and disablers directly in the vendor UI so players see each weapon's sprite, then dispenses them inside a foam-lined gun case with a tamper-proof expedition alert-level firing pin.
// - Every crewmember gets their FIRST non-lethal energy weapon for free, after which additional purchases require payment.

/obj/item/storage/toolbox/guncase/crew_nonlethal
	name = "less-than-lethal energy defense case"
	desc = "A foam-lined Nanotrasen civil defense case containing a non-lethal energy firearm for personal self-defense."
	icon = 'modular_skyrat/modules/modular_weapons/icons/obj/gunsets.dmi'
	icon_state = "guncase_s"
	worn_icon = 'modular_skyrat/modules/modular_weapons/icons/mob/worn/cases.dmi'
	worn_icon_state = "darkcase"
	w_class = WEIGHT_CLASS_BULKY
	material_flags = NONE

/obj/item/storage/toolbox/guncase/crew_nonlethal/Initialize(mapload)
	. = ..()
	atom_storage.max_total_storage = 14
	atom_storage.max_slots = 4
	atom_storage.max_specific_storage = WEIGHT_CLASS_NORMAL

/obj/item/storage/toolbox/guncase/crew_nonlethal/large
	icon_state = "guncase"
	slot_flags = ITEM_SLOT_BACK

/obj/item/storage/toolbox/guncase/crew_nonlethal/proc/pack_energy_gun(obj/item/gun/energy/spawned_gun)
	if(!istype(spawned_gun))
		return
	name = "[spawned_gun.name] case"
	spawned_gun.forceMove(src)

GLOBAL_LIST_EMPTY(crew_nonlethal_free_claimed)

/obj/machinery/vending/crew_nonlethal
	name = "\improper Nanotrasen Less-Than-Lethal Defense Vendor"
	desc = "A civil defense dispenser stocked exclusively with non-lethal energy tasers and disablers. Every crewmember receives their first unit free of charge."
	icon = 'icons/obj/machines/vending.dmi'
	icon_state = "sec"
	icon_deny = "sec-deny"
	icon_vend = "sec-vend"
	light_color = COLOR_BRIGHT_BLUE
	product_ads = "First non-lethal stunner free for every crewmember!;Tasers and disablers available.;Unlocks off-station or on Yellow Alert and higher!"
	vend_reply = "Non-lethal energy weapon dispensed. Stay safe out there!"
	default_price = PAYCHECK_CREW * 2
	extra_price = PAYCHECK_CREW * 4
	products = list(
		/obj/item/gun/energy/disabler = 10,
		/obj/item/gun/energy/disabler/smoothbore = 8,
		/obj/item/gun/energy/taser = 8,
		/obj/item/gun/energy/e_gun/stun = 6,
		/obj/item/gun/energy/disabler/smg = 4,
	)
	var/list/custom_weapon_prices = list(
		/obj/item/gun/energy/disabler = PAYCHECK_CREW * 2,
		/obj/item/gun/energy/disabler/smoothbore = PAYCHECK_CREW * 2,
		/obj/item/gun/energy/taser = PAYCHECK_CREW * 2,
		/obj/item/gun/energy/e_gun/stun = PAYCHECK_CREW * 3,
		/obj/item/gun/energy/disabler/smg = PAYCHECK_CREW * 4,
	)

/obj/machinery/vending/crew_nonlethal/build_inventory(list/productlist, hidden = FALSE, req_coin = FALSE)
	. = ..()
	for(var/datum/data/vending_product/record as anything in product_records)
		if(custom_weapon_prices[record.product_path])
			record.price = custom_weapon_prices[record.product_path]

/obj/machinery/vending/crew_nonlethal/proc/get_character_claim_key(mob/living/user)
	if(!istype(user))
		return null
	if(user.mind)
		return "[REF(user.mind)]"
	return "[user.ckey || "npc"]_[user.real_name]"

/obj/machinery/vending/crew_nonlethal/examine(mob/user)
	. = ..()
	var/claim_key = get_character_claim_key(user)
	if(claim_key)
		var/voucher_status = GLOB.crew_nonlethal_free_claimed[claim_key] ? "Claimed (paid replacements available)" : "<b>Available (FREE)</b>"
		. += span_notice("Your Free Non-Lethal Voucher: [voucher_status]")

/obj/machinery/vending/crew_nonlethal/proceed_payment(obj/item/card/id/paying_id_card, mob/living/mob_paying, datum/data/vending_product/product_to_vend, price_to_use, premium)
	var/using_free_voucher = FALSE
	var/claim_key = get_character_claim_key(mob_paying)

	if(claim_key && istype(product_to_vend) && ispath(product_to_vend.product_path, /obj/item/gun/energy))
		if(!GLOB.crew_nonlethal_free_claimed[claim_key])
			using_free_voucher = TRUE
			price_to_use = 0

	. = ..()
	if(. && using_free_voucher && claim_key)
		GLOB.crew_nonlethal_free_claimed[claim_key] = TRUE
		to_chat(mob_paying, span_notice("Your free non-lethal defense allowance has been redeemed. Additional units from this vendor will now cost credits."))

/obj/machinery/vending/crew_nonlethal/vend(list/params, mob/user, list/greyscale_colors)
	var/datum/data/vending_product/item_record = locate(params["ref"])
	var/turf/drop_turf = get_turf(src)
	var/list/existing_guns = list()
	if(drop_turf)
		for(var/obj/item/gun/energy/G in drop_turf)
			existing_guns[G] = TRUE
	if(isliving(user))
		var/mob/living/living_user = user
		for(var/obj/item/gun/energy/G in living_user.held_items)
			existing_guns[G] = TRUE

	. = ..()

	if(drop_turf && istype(item_record) && ispath(item_record.product_path, /obj/item/gun/energy))
		var/gun_path = item_record.product_path
		var/obj/item/gun/energy/spawned_gun
		if(isliving(user))
			var/mob/living/living_user = user
			for(var/obj/item/gun/energy/held_gun in living_user.held_items)
				if(!existing_guns[held_gun] && istype(held_gun, gun_path))
					spawned_gun = held_gun
					break
		if(!spawned_gun)
			for(var/obj/item/gun/energy/turf_gun in drop_turf)
				if(!existing_guns[turf_gun] && istype(turf_gun, gun_path))
					spawned_gun = turf_gun
					break
		if(spawned_gun)
			var/obj/item/storage/toolbox/guncase/crew_nonlethal/guncase = (gun_path == /obj/item/gun/energy/disabler/smg) \
				? new /obj/item/storage/toolbox/guncase/crew_nonlethal/large(drop_turf) \
				: new /obj/item/storage/toolbox/guncase/crew_nonlethal(drop_turf)
			guncase.pack_energy_gun(spawned_gun)
			if(isliving(user) && IsReachableBy(user))
				var/mob/living/living_user = user
				living_user.put_in_hands(guncase)

/obj/item/circuitboard/machine/vending/crew_nonlethal
	name = "Less-Than-Lethal Defense Vendor (Machine Board)"
	build_path = /obj/machinery/vending/crew_nonlethal

/datum/area_spawn/crew_nonlethal_arrivals
	target_areas = list(/area/station/hallway/secondary/entry, /area/station/terminal/interlink)
	desired_atom = /obj/machinery/vending/crew_nonlethal
	mode = AREA_SPAWN_MODE_HUG_WALL
