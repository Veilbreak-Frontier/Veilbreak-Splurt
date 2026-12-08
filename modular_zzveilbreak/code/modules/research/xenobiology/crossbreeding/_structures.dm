/// Cerulean slimic pylon crystal: proper icon_state and stack duplication interaction
/obj/item/cerulean_slime_crystal
	name = "cerulean slime poly-crystal"
	desc = "Translucent and irregular, it can duplicate matter on a whim."
	icon = 'icons/obj/science/slimecrossing.dmi'
	icon_state = "cerulean_item_crystal"

/obj/item/cerulean_slime_crystal/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(!istype(interacting_with, /obj/item/stack) || !iscarbon(user) || !user.Adjacent(interacting_with))
		return NONE

	var/obj/item/stack/stack_item = interacting_with
	if(istype(stack_item, /obj/item/stack/telecrystal))
		to_chat(user, span_notice("The crystal resonates strangely and disappears!"))
		qdel(src)
		return ITEM_INTERACT_SUCCESS

	if(stack_item.amount >= stack_item.max_amount)
		to_chat(user, span_warning("[stack_item] cannot hold any more material!"))
		return ITEM_INTERACT_BLOCKING

	stack_item.add(amt)
	to_chat(user, span_notice("[src] merges into [stack_item], duplicating its matter!"))
	qdel(src)
	return ITEM_INTERACT_SUCCESS

/// Fix purple slimic pylon double-weighting brute healing where BeeStation had clone damage
/obj/structure/slime_crystal/purple/on_mob_effect(mob/living/affected_mob)
	if(!iscarbon(affected_mob) || affected_mob.stat == DEAD)
		return

	var/mob/living/carbon/carbon_mob = affected_mob
	switch(rand(0, 9))
		if(0)
			carbon_mob.adjust_brute_loss(-heal_amt)
		if(1)
			carbon_mob.adjust_fire_loss(-heal_amt)
		if(2)
			carbon_mob.adjust_oxy_loss(-heal_amt)
		if(3)
			carbon_mob.adjust_tox_loss(-heal_amt, forced = TRUE)
		if(4)
			carbon_mob.adjust_stamina_loss(-heal_amt)
		if(5 to 9)
			carbon_mob.adjust_organ_loss(pick(ORGAN_SLOT_BRAIN, ORGAN_SLOT_HEART, ORGAN_SLOT_LIVER, ORGAN_SLOT_LUNGS), -heal_amt)

/// Lightpink slimic pylon spirit name parity
/obj/structure/slime_crystal/lightpink/attack_ghost(mob/user)
	var/mob/living/basic/lightgeist/spirit = new(get_turf(src))
	spirit.name = "crystalline lightgeist"
	spirit.real_name = "crystalline lightgeist"
	spirit.ckey = user.ckey
	affected_mobs[spirit] = 0
	ADD_TRAIT(spirit, TRAIT_MUTE, type)
	ADD_TRAIT(spirit, TRAIT_EMOTEMUTE, type)
