// Crew Armory Vendor: stocks lethal expedition firearms fitted with expedition alert-level firing pins,
// packaged into labeled guncases with matching ammunition and a clear station policy warning.

/obj/item/storage/guncase/crew_armory
	name = "crew armory firearm case"
	desc = "A protective hard-shell firearm case issued by the Crew Armory Vendor. Contains a lethal firearm fitted with an expedition alert-level firing pin."
	icon_state = "guncase"
	inhand_icon_state = "guncase"
	w_class = WEIGHT_CLASS_BULKY

/obj/item/paper/fluff/crew_armory_warning
	name = "NOTICE: Crew Armory Firearm Policy"
	default_raw_text = {"<h3>CREW ARMORY FIREARM NOTICE</h3>
<p><b>WARNING:</b> All firearms dispensed from the Crew Armory Vendor are fitted with a tamper-proof <b>Expedition Alert-Level Firing Pin</b>.</p>
<ul>
<li><b>OFF-STATION:</b> Operates normally on expeditions, mining z-levels, and off-station away sites.</li>
<li><b>ON-STATION:</b> Locked on Green and Blue alert. Only unlocks when the station alert level is raised to <b>Yellow (Violet/Amber) or higher</b>.</li>
<li><b>TAMPER-PROOF:</b> The firing pin cannot be removed, replaced, or emagged.</li>
</ul>
<p><i>Unauthorized discharge of lethal weaponry on station remains a violation of Space Law.</i></p>"}

/obj/machinery/vending/crew_armory/proc/install_expedition_pin(obj/item/gun/target_gun)
	if(!istype(target_gun) || target_gun.pinless)
		return
	if(isobj(target_gun.pin))
		QDEL_NULL(target_gun.pin)
	var/obj/item/firing_pin/alert_level/expedition/new_pin = new
	new_pin.gun_insert(new_gun = target_gun, starting = TRUE)

/obj/machinery/vending/crew_armory/proc/pack_firearm(obj/item/gun/spawned_gun, atom/drop_turf)
	install_expedition_pin(spawned_gun)

	var/obj/item/storage/guncase/crew_armory/guncase = new(drop_turf)
	guncase.name = "[spawned_gun.name] case"
	spawned_gun.forceMove(guncase)
	new /obj/item/paper/fluff/crew_armory_warning(guncase)

	if(isballisticgun(spawned_gun))
		var/obj/item/gun/ballistic/ballistic_gun = spawned_gun
		if(ballistic_gun.mag_type)
			new ballistic_gun.mag_type(guncase)
			new ballistic_gun.mag_type(guncase)

	return guncase

/obj/machinery/vending/crew_armory
	name = "\improper Crew Armory"
	desc = "A secure automated firearm dispenser for expeditionary and emergency crew defense. All lethal firearms are fitted with expedition alert-level firing pins."
	icon = 'icons/obj/machines/vending.dmi'
	icon_state = "sec"
	icon_deny = "sec-deny"
	product_slogans = "Expedition-ready firepower!;Lethal force authorized off-station or on Yellow Alert!;Stay safe out on the frontier!"
	product_ads = "Fitted with tamper-proof Expedition Alert-Level Firing Pins.;Protect yourself off-station!"
	vend_reply = "Remember: Lethal firearms are locked on-station below Yellow Alert."
	req_access = list()
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF

	products = list(
		/obj/item/gun/ballistic/automatic/pistol/m1911 = 4,
		/obj/item/gun/ballistic/automatic/pistol/deagle = 2,
		/obj/item/gun/ballistic/revolver/mateba = 2,
		/obj/item/gun/ballistic/revolver/nagant = 3,
		/obj/item/gun/ballistic/shotgun/riot = 2,
		/obj/item/gun/ballistic/shotgun/automatic/combat = 2,
		/obj/item/gun/ballistic/automatic/wt550 = 2,
		/obj/item/gun/ballistic/automatic/c20r/unrestricted = 1,
		/obj/item/ammo_box/magazine/m45 = 6,
		/obj/item/ammo_box/magazine/m50 = 4,
		/obj/item/ammo_box/a357 = 4,
		/obj/item/ammo_box/c10mm = 4,
		/obj/item/ammo_box/magazine/wt550m9 = 4,
		/obj/item/ammo_box/magazine/smgm45 = 3,
		/obj/item/ammo_box/rubbershot = 4,
		/obj/item/ammo_box/buckshot = 4,
		/obj/item/ammo_box/lethalshot = 4,
	)

	prices = list(
		/obj/item/gun/ballistic/automatic/pistol/m1911 = PAYCHECK_CREW * 3,
		/obj/item/gun/ballistic/automatic/pistol/deagle = PAYCHECK_CREW * 5,
		/obj/item/gun/ballistic/revolver/mateba = PAYCHECK_CREW * 5,
		/obj/item/gun/ballistic/revolver/nagant = PAYCHECK_CREW * 3,
		/obj/item/gun/ballistic/shotgun/riot = PAYCHECK_CREW * 5,
		/obj/item/gun/ballistic/shotgun/automatic/combat = PAYCHECK_CREW * 7,
		/obj/item/gun/ballistic/automatic/wt550 = PAYCHECK_CREW * 6,
		/obj/item/gun/ballistic/automatic/c20r/unrestricted = PAYCHECK_CREW * 8,
		/obj/item/ammo_box/magazine/m45 = PAYCHECK_CREW,
		/obj/item/ammo_box/magazine/m50 = PAYCHECK_CREW * 1.5,
		/obj/item/ammo_box/a357 = PAYCHECK_CREW * 1.5,
		/obj/item/ammo_box/c10mm = PAYCHECK_CREW,
		/obj/item/ammo_box/magazine/wt550m9 = PAYCHECK_CREW * 1.5,
		/obj/item/ammo_box/magazine/smgm45 = PAYCHECK_CREW * 2,
		/obj/item/ammo_box/rubbershot = PAYCHECK_CREW,
		/obj/item/ammo_box/buckshot = PAYCHECK_CREW * 1.5,
		/obj/item/ammo_box/lethalshot = PAYCHECK_CREW * 1.5,
	)

	contraband = list(
		/obj/item/gun/ballistic/automatic/tommygun = 1,
		/obj/item/ammo_box/magazine/tommygunm45 = 2,
	)

	premium = list(
		/obj/item/gun/ballistic/automatic/sniper_rifle = 1,
		/obj/item/ammo_box/magazine/sniper_rounds = 2,
	)

/obj/machinery/vending/crew_armory/on_dispense(obj/item/vended_item, dispense_returned)
	. = ..()
	if(isgun(vended_item) && !dispense_returned)
		install_expedition_pin(vended_item)

/obj/machinery/vending/crew_armory/vend(list/params, mob/user, list/greyscale_colors)
	var/datum/data/vending_product/item_record = locate(params["ref"])
	var/is_gun_purchase = (item_record && istype(item_record) && ispath(item_record.product_path, /obj/item/gun))
	. = ..()
	if(!is_gun_purchase)
		return
	var/turf/drop_turf = get_turf(src)
	var/obj/item/gun/spawned_gun
	if(isliving(user))
		var/mob/living/living_user = user
		for(var/obj/item/gun/held_gun in living_user.held_items)
			if(held_gun.type == item_record.product_path && istype(held_gun.pin, /obj/item/firing_pin/alert_level/expedition))
				spawned_gun = held_gun
				break
	if(!spawned_gun && drop_turf)
		for(var/obj/item/gun/turf_gun in drop_turf)
			if(turf_gun.type == item_record.product_path && istype(turf_gun.pin, /obj/item/firing_pin/alert_level/expedition))
				spawned_gun = turf_gun
				break
	if(spawned_gun)
		var/obj/item/storage/guncase/crew_armory/guncase = pack_firearm(spawned_gun, drop_turf)
		if(isliving(user) && IsReachableBy(user))
			var/mob/living/living_user = user
			living_user.put_in_hands(guncase)
