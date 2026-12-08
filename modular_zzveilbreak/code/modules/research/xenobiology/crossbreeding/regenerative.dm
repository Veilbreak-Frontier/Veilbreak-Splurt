/// BeeStation regenerative extract behavior: 5s application channel & partial 50/50/50/50 heal instead of full revive()
/obj/item/slimecross/regenerative
	effect_desc = "Heals your injuries, with no extra effects."

/obj/item/slimecross/regenerative/proc/apply_regeneration(mob/living/target)
	target.heal_overall_damage(50, 50)
	target.adjust_stamina_loss(-50)
	target.adjust_tox_loss(-50, forced = TRUE)

/obj/item/slimecross/regenerative/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(!isliving(interacting_with))
		return NONE
	var/mob/living/H = interacting_with
	if(H.stat == DEAD)
		to_chat(user, span_warning("[src] will not work on the dead!"))
		return ITEM_INTERACT_BLOCKING
	if(!do_after(user, 5 SECONDS, target = H))
		to_chat(user, span_notice("You need to hold still to apply [src]!"))
		return ITEM_INTERACT_BLOCKING
	if(H.stat == DEAD)
		to_chat(user, span_warning("[src] will not work on the dead!"))
		return ITEM_INTERACT_BLOCKING
	if(H != user)
		user.visible_message(span_notice("[user] crushes [src] over [H], the milky goo quickly regenerating all of [H.p_their()] injuries!"),
			span_notice("You squeeze [src], and it bursts over [H], the milky goo regenerating [H.p_their()] injuries."))
	else
		user.visible_message(span_notice("[user] crushes [src] over [user.p_them()]self, the milky goo quickly regenerating all of [user.p_their()] injuries!"),
			span_notice("You squeeze [src], and it bursts in your hand, splashing you with milky goo which quickly regenerates your injuries!"))
	core_effect_before(H, user)
	user.do_attack_animation(interacting_with)
	apply_regeneration(H)
	core_effect(H, user)
	playsound(H, 'sound/effects/splat.ogg', 40, TRUE)
	qdel(src)
	return ITEM_INTERACT_SUCCESS

/obj/item/slimecross/regenerative/grey
	effect_desc = "Heals the target and does nothing else."

/obj/item/slimecross/regenerative/blue
	effect_desc = "Heals the target and makes the floor wet."

/obj/item/slimecross/regenerative/metal
	effect_desc = "Heals the target and encases the target in a locker."

/obj/item/slimecross/regenerative/yellow
	effect_desc = "Heals the target and fully recharges a single item on the target."

/obj/item/slimecross/regenerative/darkpurple
	effect_desc = "Heals the target and gives them purple clothing if they are naked."

/obj/item/slimecross/regenerative/darkblue
	effect_desc = "Heals the target and fireproofs their clothes."

/obj/item/slimecross/regenerative/silver
	effect_desc = "Heals the target and makes their belly feel round and full."

/obj/item/slimecross/regenerative/bluespace
	effect_desc = "Heals the target and teleports them to where this core was created."

/obj/item/slimecross/regenerative/sepia
	effect_desc = "Heals the target. After 10 seconds, relocate the target to the initial position the core was used with their previous health status."

/obj/item/slimecross/regenerative/cerulean
	effect_desc = "Heals the target and makes a second regenerative core with no special effects."

/obj/item/slimecross/regenerative/pyrite
	effect_desc = "Heals and randomly colors the target."

/obj/item/slimecross/regenerative/red
	effect_desc = "Heals the target and injects them with some ephedrine."

/obj/item/slimecross/regenerative/green
	effect_desc = "Heals the target and changes the species or color of a slime or jellyperson."

/obj/item/slimecross/regenerative/pink
	effect_desc = "Heals the target and injects them with some krokodil."

/obj/item/slimecross/regenerative/gold
	effect_desc = "Heals the target and produces a random coin."

/obj/item/slimecross/regenerative/oil
	effect_desc = "Heals the target and flashes everyone in sight."

/obj/item/slimecross/regenerative/black
	effect_desc = "Heals the target and creates an imperfect duplicate of them made of slime, that fakes their death."

/obj/item/slimecross/regenerative/lightpink
	effect_desc = "Heals the target and also heals the user."

/obj/item/slimecross/regenerative/lightpink/core_effect(mob/living/target, mob/user)
	if(!isliving(user))
		return
	if(target == user)
		return
	var/mob/living/U = user
	apply_regeneration(U)
	to_chat(U, span_notice("Some of the milky goo sprays onto you, as well!"))

/obj/item/slimecross/regenerative/adamantine
	effect_desc = "Heals the target and boosts their armor."

/obj/item/slimecross/regenerative/rainbow
	effect_desc = "Heals the target and temporarily makes them immortal, but pacifistic."
