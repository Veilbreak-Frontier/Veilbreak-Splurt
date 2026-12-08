/// Weapon enchantments applied by the Black Warped Rune (ported from BeeStation)
/datum/component/enchantment
	/// Examine text shown on enchanted items
	var/examine_description
	/// Maximum enchantment level
	var/max_level = 1
	/// Current enchantment level
	var/level = 1

/datum/component/enchantment/Initialize(...)
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE

	var/obj/item/item = parent
	level = rand(1, max_level)
	apply_effect(item)
	RegisterSignal(item, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))

/datum/component/enchantment/Destroy(force)
	UnregisterSignal(parent, COMSIG_ATOM_EXAMINE)
	return ..()

/datum/component/enchantment/proc/apply_effect(obj/item/target)
	return

/datum/component/enchantment/proc/on_examine(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER

	if(!examine_description)
		return

	if(isobserver(user))
		examine_list += span_brass("[examine_description] (Power [level])")
		return

	examine_list += span_notice("It is glowing slightly!")
	if(isliving(user))
		var/mob/living/living_user = user
		if(istype(living_user.get_item_by_slot(ITEM_SLOT_EYES), /obj/item/clothing/glasses/science))
			examine_list += span_notice("[examine_description] It emits a readable EMF factor of [level].")

/datum/component/enchantment/anti_magic
	max_level = 1

/datum/component/enchantment/anti_magic/apply_effect(obj/item/target)
	examine_description = "It has been blessed with magic protection, shielding the wielder from magical and holy forces."
	target.AddComponent(/datum/component/anti_magic, MAGIC_RESISTANCE | MAGIC_RESISTANCE_HOLY)

/datum/component/enchantment/blocking
	max_level = 3

/datum/component/enchantment/blocking/apply_effect(obj/item/target)
	examine_description = "It has been blessed with the gift of blocking."
	target.block_chance = max(target.block_chance, level * 15)

/datum/component/enchantment/burn
	max_level = 3

/datum/component/enchantment/burn/apply_effect(obj/item/target)
	examine_description = "It has been blessed with the power of fire and will ignite struck targets."
	target.update_weight_class(WEIGHT_CLASS_TINY)
	target.damtype = BURN
	RegisterSignal(target, COMSIG_ITEM_ATTACK, PROC_REF(burn_target))

/datum/component/enchantment/burn/proc/burn_target(datum/source, mob/living/target, mob/living/user)
	SIGNAL_HANDLER
	if(!isliving(target))
		return
	target.adjust_fire_stacks(level)
	target.ignite_mob()

/datum/component/enchantment/electrocution
	max_level = 3
	var/zap_range = 1
	var/power = 10000

/datum/component/enchantment/electrocution/apply_effect(obj/item/target)
	examine_description = "It has been blessed with the power of electricity and will discharge arcs into nearby targets."
	zap_range = level
	power = level * 10000
	target.obj_flags &= ~CONDUCTS_ELECTRICITY
	RegisterSignal(target, COMSIG_ITEM_ATTACK, PROC_REF(shock_target))

/datum/component/enchantment/electrocution/proc/shock_target(datum/source, mob/living/target, mob/living/user)
	SIGNAL_HANDLER
	if(!isliving(target))
		return
	INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(tesla_zap), target, zap_range, power, 1e3, ZAP_MOB_DAMAGE | ZAP_OBJ_DAMAGE)

/datum/component/enchantment/penetration
	max_level = 5

/datum/component/enchantment/penetration/apply_effect(obj/item/target)
	examine_description = "It has been blessed with armour penetration, allowing it to cut through defenses."
	target.armour_penetration = max(target.armour_penetration, 15 * level)

/datum/component/enchantment/sharpness
	max_level = 5

/datum/component/enchantment/sharpness/apply_effect(obj/item/target)
	examine_description = "It has been blessed with supernatural sharpness."
	target.force += 2 * level

/datum/component/enchantment/soul_tap
	max_level = 3

/datum/component/enchantment/soul_tap/apply_effect(obj/item/target)
	examine_description = "It has been blessed to siphon life energy from conscious foes and heal the wielder on hit."
	RegisterSignal(target, COMSIG_ITEM_ATTACK, PROC_REF(tap_soul))

/datum/component/enchantment/soul_tap/proc/tap_soul(datum/source, mob/living/target, mob/living/user)
	SIGNAL_HANDLER
	if(!isliving(target) || !isliving(user) || IS_UNCONSCIOUS_OR_CRIT(target))
		return
	var/obj/item/parent_item = parent
	var/health_back = ceil(level * parent_item.force * 0.1)
	user.heal_overall_damage(health_back, health_back)
	new /obj/effect/temp_visual/heal(get_turf(user), "#eeba6b")

/datum/component/enchantment/tiny
	max_level = 1

/datum/component/enchantment/tiny/apply_effect(obj/item/target)
	examine_description = "It has been blessed to distort space into a tiny pocket profile around itself."
	target.update_weight_class(WEIGHT_CLASS_TINY)
