/// BeeStation stabilized extract behavior for Gold (non-ghost-polled pacifist pet), Sepia (random speed), and Rainbow (direct regen compatibility)
/obj/item/slimecross/stabilized/gold
	effect_desc = "Creates a pet when held."

/datum/status_effect/stabilized/gold/tick(seconds_between_ticks)
	var/obj/item/slimecross/stabilized/gold/linked = linked_extract
	if(QDELETED(familiar))
		familiar = new linked.mob_type(get_turf(owner.loc))
		familiar.set_combat_mode(FALSE)
		ADD_TRAIT(familiar, TRAIT_PACIFISM, "stabilizedgold")
		familiar.melee_damage_lower = 0
		familiar.melee_damage_upper = 0
		familiar.name = linked.mob_name
		if(isanimal(familiar))
			var/mob/living/simple_animal/simple_familiar = familiar
			simple_familiar.del_on_death = TRUE
		else
			var/mob/living/basic/basic_familiar = familiar
			basic_familiar.basic_mob_flags |= DEL_ON_DEATH
		familiar.befriend(owner)
		familiar.copy_languages(owner, LANGUAGE_MASTER)
		if(linked.saved_mind)
			linked.saved_mind.transfer_to(familiar)
			familiar.ckey = linked.saved_mind.key
	else if(familiar.mind)
		linked.saved_mind = familiar.mind
	return ..()

/datum/status_effect/stabilized/sepia/tick(seconds_between_ticks)
	if(prob(50) && mod > -1)
		mod--
		owner.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/status_effect/sepia, multiplicative_slowdown = -0.5)
	else if(mod < 1)
		mod++
		owner.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/status_effect/sepia, multiplicative_slowdown = 0.5)
	return ..()

/datum/status_effect/stabilized/rainbow/tick(seconds_between_ticks)
	if(owner.health <= 0)
		var/obj/item/slimecross/stabilized/rainbow/X = linked_extract
		if(istype(X) && X.regencore)
			owner.visible_message(span_warning("[owner] flashes a rainbow of colors, and [owner.p_their()] skin is coated in a milky regenerative goo!"))
			X.regencore.core_effect_before(owner, owner)
			X.regencore.apply_regeneration(owner)
			X.regencore.core_effect(owner, owner)
			QDEL_NULL(X.regencore)
			qdel(src)
			qdel(linked_extract)
			return
	return ..()
