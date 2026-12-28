// Less-Than-Lethal Energy Defense Vendor:
// - Dispenses strictly non-lethal energy tasers and disablers inside foam-lined gun cases.
// - All firearms are fitted with the tamper-proof expedition alert-level firing pin (unlocked off-station or on Yellow Alert and higher).
// - Every crewmember gets their FIRST non-lethal energy weapon for free, after which additional purchases require payment.

/obj/item/storage/toolbox/guncase/crew_nonlethal
	name = "less-than-lethal energy defense case"
	desc = "A foam-lined Nanotrasen civil defense case containing a non-lethal energy firearm fitted with a tamper-proof expedition alert-level firing pin."
	icon = 'modular_skyrat/modules/modular_weapons/icons/obj/gunsets.dmi'
	icon_state = "guncase_s"
	worn_icon = 'modular_skyrat/modules/modular_weapons/icons/mob/worn/cases.dmi'
	worn_icon_state = "darkcase"
	w_class = WEIGHT_CLASS_BULKY
	material_flags = NONE
	custom_price = PAYCHECK_CREW * 2
	var/obj/item/gun/energy/gun_type

/obj/item/storage/toolbox/guncase/crew_nonlethal/Initialize(mapload)
	. = ..()
	atom_storage.max_total_storage = 14
	atom_storage.max_slots = 4
	atom_storage.max_specific_storage = WEIGHT_CLASS_NORMAL

/obj/item/storage/toolbox/guncase/crew_nonlethal/PopulateContents()
	if(!gun_type)
		return
	var/obj/item/gun/energy/spawned_gun = new gun_type(src)
	QDEL_NULL(spawned_gun.pin)
	spawned_gun.pin = new /obj/item/firing_pin/alert_level/expedition(spawned_gun)

/obj/item/storage/toolbox/guncase/crew_nonlethal/disabler
	name = "disabler defense case"
	gun_type = /obj/item/gun/energy/disabler
	custom_price = PAYCHECK_CREW * 2

/obj/item/storage/toolbox/guncase/crew_nonlethal/smoothbore_disabler
	name = "crank disabler defense case"
	gun_type = /obj/item/gun/energy/disabler/smoothbore
	custom_price = PAYCHECK_CREW * 2

/obj/item/storage/toolbox/guncase/crew_nonlethal/taser
	name = "taser defense case"
	gun_type = /obj/item/gun/energy/taser
	custom_price = PAYCHECK_CREW * 2

/obj/item/storage/toolbox/guncase/crew_nonlethal/stun_egun
	name = "stun energy gun case"
	gun_type = /obj/item/gun/energy/e_gun/stun
	custom_price = PAYCHECK_CREW * 3

/obj/item/storage/toolbox/guncase/crew_nonlethal/disabler_smg
	name = "disabler SMG case"
	icon_state = "guncase"
	slot_flags = ITEM_SLOT_BACK
	gun_type = /obj/item/gun/energy/disabler/smg
	custom_price = PAYCHECK_CREW * 4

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
		/obj/item/storage/toolbox/guncase/crew_nonlethal/disabler = 10,
		/obj/item/storage/toolbox/guncase/crew_nonlethal/smoothbore_disabler = 8,
		/obj/item/storage/toolbox/guncase/crew_nonlethal/taser = 8,
		/obj/item/storage/toolbox/guncase/crew_nonlethal/stun_egun = 6,
		/obj/item/storage/toolbox/guncase/crew_nonlethal/disabler_smg = 4,
	)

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

	if(claim_key && istype(product_to_vend) && ispath(product_to_vend.product_path, /obj/item/storage/toolbox/guncase/crew_nonlethal))
		if(!GLOB.crew_nonlethal_free_claimed[claim_key])
			using_free_voucher = TRUE
			price_to_use = 0

	. = ..()
	if(. && using_free_voucher && claim_key)
		GLOB.crew_nonlethal_free_claimed[claim_key] = TRUE
		to_chat(mob_paying, span_notice("Your free non-lethal defense allowance has been redeemed. Additional units from this vendor will now cost credits."))

/obj/item/circuitboard/machine/vending/crew_nonlethal
	name = "Less-Than-Lethal Defense Vendor (Machine Board)"
	build_path = /obj/machinery/vending/crew_nonlethal

// Automatically spawn against a wall in Arrivals on every station map
/datum/area_spawn/crew_nonlethal_arrivals
	target_areas = list(/area/station/hallway/secondary/entry, /area/station/terminal/interlink)
	desired_atom = /obj/machinery/vending/crew_nonlethal
	mode = AREA_SPAWN_MODE_HUG_WALL
