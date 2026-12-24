// Veilbreak PKA overrides: keep 75 mod capacity on the shotgun PKA and keep pistol dual-wield firing,
// while leaving offensive AoE explosion modkits disabled.
/obj/item/gun/energy/recharge/kinetic_accelerator/shotgun
	max_mod_capacity = 75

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
