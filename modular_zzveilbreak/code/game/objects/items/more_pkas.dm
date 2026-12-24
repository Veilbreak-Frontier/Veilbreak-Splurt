// Veilbreak PKA overrides to restore AoE modkit compatibility and pistol dual-wield firing.
/obj/item/gun/energy/recharge/kinetic_accelerator/shotgun
	max_mod_capacity = 75
	disabled_modkits = null

/obj/item/gun/energy/recharge/kinetic_accelerator/shockwave
	disabled_modkits = null

/obj/item/borg/upgrade/modkit/cooldown/aoe/mobs/andturfs/shockwave/install(obj/item/gun/energy/recharge/kinetic_accelerator/KA, mob/user)
	if(istype(KA, /obj/item/gun/energy/recharge/kinetic_accelerator/variant/shockwave) || istype(KA, /obj/item/gun/energy/recharge/kinetic_accelerator/shockwave))
		return ..()
	to_chat(user, span_warning("[src] does not fit in [KA]. It will only fit in a Shockwave!"))
	return FALSE

/obj/item/gun/energy/recharge/kinetic_accelerator/glock/try_fire_gun(atom/target, mob/living/user, params)
	if(!user.combat_mode && !HAS_TRAIT(user, TRAIT_NO_GUN_AKIMBO))
		var/bonus_spread = 0
		var/loop_counter = 0
		for(var/obj/item/gun/energy/recharge/kinetic_accelerator/offhand in user.held_items)
			if(offhand == src || offhand.weapon_weight >= WEAPON_MEDIUM)
				continue
			if(offhand.can_trigger_gun(user, akimbo_usage = TRUE))
				bonus_spread += dual_wield_spread
				loop_counter++
				addtimer(CALLBACK(offhand, TYPE_PROC_REF(/obj/item/gun, process_fire), target, user, TRUE, params, null, bonus_spread), loop_counter)
		return process_fire(target, user, user.Adjacent(target) && !isturf(target), params, null, bonus_spread)
	return ..()

/obj/item/gun/energy/recharge/kinetic_accelerator/bdm
	icon = 'icons/obj/weapons/guns/energy.dmi'
	icon_state = "kineticgun_evil"
	base_icon_state = "kineticgun_evil"
	inhand_icon_state = "kineticgun_evil"
	lefthand_file = 'icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/guns_righthand.dmi'

/obj/item/gun/energy/recharge/kinetic_accelerator/bdm/update_icon_state()
	. = ..()
	icon_state = "kineticgun_evil"
