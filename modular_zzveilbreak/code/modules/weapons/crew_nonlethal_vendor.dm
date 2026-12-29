// Crew Non-Lethal Self-Defense Vendor: dispenses standard stunners/disablers for personal self-defense on or off station.

/obj/item/storage/guncase/crew_nonlethal
	name = "non-lethal self-defense case"
	desc = "A compact protective case issued by the Crew Self-Defense Vendor."
	icon_state = "guncase"
	inhand_icon_state = "guncase"
	w_class = WEIGHT_CLASS_NORMAL

/obj/machinery/vending/crew_nonlethal/proc/pack_energy_gun(obj/item/gun/energy/spawned_gun, atom/drop_turf)
	var/obj/item/storage/guncase/crew_nonlethal/guncase = new(drop_turf)
	guncase.name = "[spawned_gun.name] case"
	spawned_gun.forceMove(guncase)
	return guncase

/obj/machinery/vending/crew_nonlethal
	name = "\improper Crew Self-Defense Dispenser"
	desc = "An automated personal defense vendor dispensing non-lethal disablers, stunners, and defensive gear."
	icon = 'icons/obj/machines/vending.dmi'
	icon_state = "sec"
	icon_deny = "sec-deny"
	product_slogans = "Non-lethal personal protection!;De-escalate safely!;Approved for station self-defense!"
	product_ads = "Stay safe without lethal force.;Personal disablers and stun gear available now."
	vend_reply = "Stay safe! Use non-lethal self-defense responsibly."
	req_access = list()
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF

	products = list(
		/obj/item/gun/energy/disabler = 6,
		/obj/item/gun/energy/taser = 3,
		/obj/item/reagent_containers/spray/pepper = 6,
		/obj/item/melee/baton/telescopic = 4,
		/obj/item/flash = 6,
	)

	prices = list(
		/obj/item/gun/energy/disabler = PAYCHECK_CREW * 2,
		/obj/item/gun/energy/taser = PAYCHECK_CREW * 3,
		/obj/item/reagent_containers/spray/pepper = PAYCHECK_CREW,
		/obj/item/melee/baton/telescopic = PAYCHECK_CREW * 1.5,
		/obj/item/flash = PAYCHECK_CREW,
	)

	contraband = list(
		/obj/item/gun/energy/e_gun/mini = 1,
	)

	premium = list(
		/obj/item/gun/energy/disabler/hos = 1,
	)

/obj/machinery/vending/crew_nonlethal/vend(list/params, mob/user, list/greyscale_colors)
	var/datum/data/vending_product/item_record = locate(params["ref"])
	var/is_gun_purchase = (item_record && istype(item_record) && ispath(item_record.product_path, /obj/item/gun/energy))
	. = ..()
	if(!is_gun_purchase)
		return
	var/turf/drop_turf = get_turf(src)
	var/obj/item/gun/energy/spawned_gun
	if(isliving(user))
		var/mob/living/living_user = user
		for(var/obj/item/gun/energy/held_gun in living_user.held_items)
			if(held_gun.type == item_record.product_path)
				spawned_gun = held_gun
				break
	if(!spawned_gun && drop_turf)
		for(var/obj/item/gun/energy/turf_gun in drop_turf)
			if(turf_gun.type == item_record.product_path)
				spawned_gun = turf_gun
				break
	if(spawned_gun)
		var/obj/item/storage/guncase/crew_nonlethal/guncase = pack_energy_gun(spawned_gun, drop_turf)
		if(isliving(user) && IsReachableBy(user))
			var/mob/living/living_user = user
			living_user.put_in_hands(guncase)
