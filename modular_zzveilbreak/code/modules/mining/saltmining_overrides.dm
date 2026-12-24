// Modular overrides for OculisStation Salt Mining port (keeps upstream code/ clean)

/datum/status_effect/crusher_damage
	total_damage = 100000

/datum/storage/mining_belt/New(atom/parent, max_slots, max_specific_storage, max_total_storage, rustle_sound, remove_rustle_sound, list/holdables)
	. = ..()
	if(!length(holdables))
		var/list/saltmining_items = list(
			/obj/item/storage/box/kinetic,
			/obj/item/ammo_box/magazine/pksmgmag,
			/obj/item/storage/box/kinetic/shotgun,
			/obj/item/storage/box/kinetic/shotgun/sniperslug,
			/obj/item/storage/box/kinetic/shotgun/rockbreaker,
			/obj/item/ammo_box/magazine/ammo_stack/kineticmagnum,
			/obj/item/ammo_casing/shotgun/kinetic,
			/obj/item/ammo_casing/shotgun/kinetic/sniperslug,
			/obj/item/ammo_casing/shotgun/kinetic/rockbreaker,
			/obj/item/gun/ballistic/revolver/govmining,
			/obj/item/ammo_casing/govmining,
			/obj/item/ammo_box/govmining,
			/obj/item/storage/box/kinetic/govmining,
			/obj/item/storage/box/kinetic/govmining/smallcase,
			/obj/item/ammo_casing/shotgun/hydrakinetic,
			/obj/item/storage/box/kinetic/autoshotgun,
			/obj/item/ammo_box/magazine/autoshotgun,
			/obj/item/ammo_casing/a762kinetic,
			/obj/item/ammo_box/a762kinetic,
			/obj/item/storage/box/kinetic/kineticlmg,
			/obj/item/ammo_casing/minerjdj,
			/obj/item/ammo_box/magazine/ammo_stack/govmining,
			/obj/item/ammo_box/magazine/ammo_stack/autoshotgun,
		)
		can_hold |= typecacheof(saltmining_items)

/obj/machinery/computer/order_console/mining
	order_categories = list(
		CATEGORY_MINING,
		CATEGORY_CONSUMABLES,
		CATEGORY_TOYS_DRONE,
		CATEGORY_PKA,
		CATEGORY_WASTELAND_GUNS,
	)

/obj/machinery/computer/order_console/mining/golem
	order_categories = list(
		CATEGORY_GOLEM,
		CATEGORY_MINING,
		CATEGORY_CONSUMABLES,
		CATEGORY_TOYS_DRONE,
		CATEGORY_PKA,
		CATEGORY_WASTELAND_GUNS,
	)

/obj/machinery/computer/order_console/mining/interdyne
	order_categories = list(
		CATEGORY_MINING,
		CATEGORY_CONSUMABLES,
		CATEGORY_TOYS_DRONE,
		CATEGORY_PKA,
		CATEGORY_WASTELAND_GUNS,
	)

/obj/machinery/computer/order_console/mining/ui_static_data(mob/user)
	var/list/data = ..()
	if(!forced_express || !islist(data) || !islist(data["order_datums"]))
		return data
	var/static/list/express_discount_categories = list(CATEGORY_WASTELAND_GUNS = TRUE)
	var/static/list/express_category_multipliers = list(CATEGORY_WASTELAND_GUNS = 0.8)
	for(var/list/entry as anything in data["order_datums"])
		var/cat = entry["cat"]
		if(express_discount_categories[cat])
			entry["cost"] = round(entry["cost"] * express_category_multipliers[cat])
	return data

/obj/machinery/computer/order_console/mining/purchase_items(obj/item/card/id/card, express = FALSE)
	if(!express)
		return ..()
	var/static/list/express_category_multipliers = list(CATEGORY_WASTELAND_GUNS = 0.8)
	var/discounted_total = 0
	for(var/datum/orderable_item/item as anything in grocery_list)
		var/multiplier = express_category_multipliers[item.category_index] || 1
		var/unit_cost = round(item.cost_per_order * multiplier)
		discounted_total += grocery_list[item] * unit_cost
	var/final_cost = round(discounted_total * express_cost_multiplier)
	if(subtract_points(final_cost, card))
		return TRUE
	say("Sorry, but you do not have enough [credit_type].")
	return FALSE

/obj/effect/spawner/random/mining_loot/Initialize(mapload)
	if(loot[/obj/item/guardian_creator/miner])
		loot[/obj/item/clothing/neck/cloak/wolf_coat] = loot[/obj/item/guardian_creator/miner]
		loot -= /obj/item/guardian_creator/miner
	return ..()

/obj/projectile
	var/lavafauna_mod = 1
	var/pre_lavafauna_damage

/obj/projectile/Initialize(mapload)
	. = ..()
	if(lavafauna_mod != 1)
		RegisterSignal(src, COMSIG_PROJECTILE_SELF_PREHIT, PROC_REF(apply_lavafauna_mod))
		RegisterSignal(src, COMSIG_PROJECTILE_SELF_ON_HIT, PROC_REF(restore_lavafauna_mod))

/obj/projectile/proc/apply_lavafauna_mod(datum/source, atom/target)
	SIGNAL_HANDLER
	if(!isliving(target))
		return
	var/mob/living/living_target = target
	if(faction_check(living_target.get_faction(), list(FACTION_MINING, FACTION_BOSS)))
		pre_lavafauna_damage = damage
		damage *= lavafauna_mod

/obj/projectile/proc/restore_lavafauna_mod(datum/source, mob/firer, atom/target, angle, hit_limb_zone, blocked, pierce_hit)
	SIGNAL_HANDLER
	if(!isnull(pre_lavafauna_damage))
		damage = pre_lavafauna_damage
		pre_lavafauna_damage = null

// 6. Keep skillbasedweapon var defined on /obj/projectile/kinetic (upstream already skips reload when kinetic_gun is null)
/obj/projectile/kinetic
	var/skillbasedweapon = TRUE

// Reduce .950 JDJ 'Thor' Mining Rifle projectile damage by 20% (2500 -> 2000)
/obj/projectile/plasma/minerjdj
	damage = 2000
