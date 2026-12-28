// Crew Defense & Expedition Armory Vendor:
// - Dispenses lethal weapons inside foam-lined gun cases containing the firearm (fitted with a non-removable, non-emaggable expedition alert-level firing pin) + 2 full lethal spare magazines.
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
	custom_price = PAYCHECK_CREW * 4
	var/armory_slot = CREW_ARMORY_SLOT_PRIMARY
	var/obj/item/gun/ballistic/gun_type
	var/obj/item/ammo_box/override_ammo_type

/obj/item/storage/toolbox/guncase/crew_armory/Initialize(mapload)
	. = ..()
	atom_storage.max_total_storage = 14
	atom_storage.max_slots = 4

/obj/item/storage/toolbox/guncase/crew_armory/PopulateContents()
	if(!gun_type)
		return
	var/obj/item/gun/ballistic/spawned_gun = new gun_type(src)
	QDEL_NULL(spawned_gun.pin)
	spawned_gun.pin = new /obj/item/firing_pin/alert_level/expedition(spawned_gun)
	spawned_gun.instant_reload()

	var/mag_path = override_ammo_type
	if(!mag_path && !spawned_gun.internal_magazine)
		mag_path = spawned_gun.spawn_magazine_type || spawned_gun.accepted_magazine_type
	if(mag_path)
		new mag_path(src)
		new mag_path(src)

// Sidearm cases (small pistol case, 1st free per character)
/obj/item/storage/toolbox/guncase/crew_armory/sidearm
	name = "expedition sidearm case"
	icon_state = "guncase_s"
	slot_flags = NONE
	w_class = WEIGHT_CLASS_BULKY
	armory_slot = CREW_ARMORY_SLOT_SIDEARM
	custom_price = PAYCHECK_CREW * 4

/obj/item/storage/toolbox/guncase/crew_armory/sidearm/Initialize(mapload)
	. = ..()
	atom_storage.max_specific_storage = WEIGHT_CLASS_NORMAL

/obj/item/storage/toolbox/guncase/crew_armory/sidearm/revolver_c38
	name = ".38 special revolver case"
	gun_type = /obj/item/gun/ballistic/revolver/c38
	override_ammo_type = /obj/item/ammo_box/speedloader/c38
	custom_price = PAYCHECK_CREW * 3

/obj/item/storage/toolbox/guncase/crew_armory/sidearm/pistol_10mm
	name = "NT 10mm pistol case"
	gun_type = /obj/item/gun/ballistic/automatic/pistol
	custom_price = PAYCHECK_CREW * 4

/obj/item/storage/toolbox/guncase/crew_armory/sidearm/m1911
	name = "M1911 .45 pistol case"
	gun_type = /obj/item/gun/ballistic/automatic/pistol/m1911
	custom_price = PAYCHECK_CREW * 4

/obj/item/storage/toolbox/guncase/crew_armory/sidearm/sol_pistol
	name = "Sol .35 pistol case"
	gun_type = /obj/item/gun/ballistic/automatic/pistol/sol
	custom_price = PAYCHECK_CREW * 4

/obj/item/storage/toolbox/guncase/crew_armory/sidearm/aps
	name = "Stechkin APS 9mm pistol case"
	gun_type = /obj/item/gun/ballistic/automatic/pistol/aps
	custom_price = PAYCHECK_CREW * 5

/obj/item/storage/toolbox/guncase/crew_armory/sidearm/trappiste
	name = "Trappiste .585 pistol case"
	gun_type = /obj/item/gun/ballistic/automatic/pistol/trappiste
	custom_price = PAYCHECK_CREW * 5

// Primary weapon cases (full guncase, 1st free per character)
/obj/item/storage/toolbox/guncase/crew_armory/primary
	name = "expedition primary firearm case"
	armory_slot = CREW_ARMORY_SLOT_PRIMARY
	custom_price = PAYCHECK_CREW * 7

/obj/item/storage/toolbox/guncase/crew_armory/primary/wt550
	name = "WT-550 SMG case"
	gun_type = /obj/item/gun/ballistic/automatic/wt550
	custom_price = PAYCHECK_CREW * 7

/obj/item/storage/toolbox/guncase/crew_armory/primary/xhihao_smg
	name = "Xhihao light SMG case"
	gun_type = /obj/item/gun/ballistic/automatic/xhihao_smg
	custom_price = PAYCHECK_CREW * 7

/obj/item/storage/toolbox/guncase/crew_armory/primary/rom_smg
	name = "Romulus SMG case"
	gun_type = /obj/item/gun/ballistic/automatic/rom_smg
	custom_price = PAYCHECK_CREW * 7

/obj/item/storage/toolbox/guncase/crew_armory/primary/sol_smg
	name = "Sol .35 SMG case"
	gun_type = /obj/item/gun/ballistic/automatic/sol_smg
	custom_price = PAYCHECK_CREW * 8

/obj/item/storage/toolbox/guncase/crew_armory/primary/sol_rifle
	name = "Sol .40 assault rifle case"
	gun_type = /obj/item/gun/ballistic/automatic/sol_rifle
	custom_price = PAYCHECK_CREW * 10

/obj/item/storage/toolbox/guncase/crew_armory/primary/ar
	name = "standard assault rifle case"
	gun_type = /obj/item/gun/ballistic/automatic/ar
	custom_price = PAYCHECK_CREW * 10

// Global per-character tracking so each character gets 1 free sidearm and 1 free primary before paying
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
	product_ads = "First sidearm and first primary free for every crewmember!;Weapons unlock off-station or on Yellow Alert and higher!;All firearms ship loaded with lethal rounds and two spare magazines."
	vend_reply = "Firearm case dispensed. Remember: weapons unlock off-station or during Yellow Alert and higher."
	default_price = PAYCHECK_CREW * 4
	extra_price = PAYCHECK_CREW * 8
	products = list(
		/obj/item/storage/toolbox/guncase/crew_armory/sidearm/revolver_c38 = 8,
		/obj/item/storage/toolbox/guncase/crew_armory/sidearm/pistol_10mm = 8,
		/obj/item/storage/toolbox/guncase/crew_armory/sidearm/m1911 = 8,
		/obj/item/storage/toolbox/guncase/crew_armory/sidearm/sol_pistol = 8,
		/obj/item/storage/toolbox/guncase/crew_armory/sidearm/aps = 6,
		/obj/item/storage/toolbox/guncase/crew_armory/sidearm/trappiste = 6,
		/obj/item/storage/toolbox/guncase/crew_armory/primary/wt550 = 6,
		/obj/item/storage/toolbox/guncase/crew_armory/primary/xhihao_smg = 6,
		/obj/item/storage/toolbox/guncase/crew_armory/primary/rom_smg = 6,
		/obj/item/storage/toolbox/guncase/crew_armory/primary/sol_smg = 6,
		/obj/item/storage/toolbox/guncase/crew_armory/primary/sol_rifle = 4,
		/obj/item/storage/toolbox/guncase/crew_armory/primary/ar = 4,
	)

/obj/machinery/vending/crew_armory/proc/get_character_claim_key(mob/living/user)
	if(!istype(user))
		return null
	if(user.mind)
		return "[REF(user.mind)]"
	return "[user.ckey || "npc"]_[user.real_name]"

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

	if(claim_key && istype(product_to_vend) && ispath(product_to_vend.product_path, /obj/item/storage/toolbox/guncase/crew_armory))
		var/obj/item/storage/toolbox/guncase/crew_armory/case_path = product_to_vend.product_path
		slot_type = initial(case_path.armory_slot)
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

/obj/item/circuitboard/machine/vending/crew_armory
	name = "Crew Defense & Expedition Vendor (Machine Board)"
	build_path = /obj/machinery/vending/crew_armory

#undef CREW_ARMORY_SLOT_SIDEARM
#undef CREW_ARMORY_SLOT_PRIMARY

// Automatically spawn against a wall in Arrivals on every station map
/datum/area_spawn/crew_armory_arrivals
	target_areas = list(/area/station/hallway/secondary/entry, /area/station/terminal/interlink)
	desired_atom = /obj/machinery/vending/crew_armory
	mode = AREA_SPAWN_MODE_HUG_WALL
